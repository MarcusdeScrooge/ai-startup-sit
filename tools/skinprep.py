"""Skinned car bodies: the whole shell is bound to a lattice of joints (J ix iy iz) with trilinear weights,
so moving joints bends the body smoothly with no gaps (BeamNG-style node grid, Roblox Bones at runtime).
Input: the carprep glb (game axes, studs). Output nodes: SP<n>_hex / SK<n>_hex ... skinned meshes,
W<corner><cat>_hex wheels (unskinned), REF origin marker, Armature with joints."""
import sys,json,struct,numpy as np; sys.path.insert(0,'/home/claude/tools'); import gltf
GRID=(5,3,13)
def lattice(v):
    lo=v.min(0)-np.array([.05,0,.05]); hi=v.max(0)+np.array([.05,.05,.05]); lo[1]=0
    nx,ny,nz=GRID
    xs=np.linspace(lo[0],hi[0],nx); ys=np.linspace(lo[1],hi[1],ny); zs=np.linspace(lo[2],hi[2],nz)
    return xs,ys,zs
def weights(v,xs,ys,zs):
    def axis(c,g):
        t=np.clip((c-g[0])/(g[-1]-g[0])*(len(g)-1),0,len(g)-1-1e-6); i=np.floor(t).astype(int); return i,t-i
    ix,fx=axis(v[:,0],xs); iy,fy=axis(v[:,1],ys); iz,fz=axis(v[:,2],zs)
    J=[];W=[]
    for dx in (0,1):
        for dy in (0,1):
            for dz in (0,1):
                w=(fx if dx else 1-fx)*(fy if dy else 1-fy)*(fz if dz else 1-fz)
                j=((ix+dx)*len(ys)+(iy+dy))*len(zs)+(iz+dz)
                J.append(j);W.append(w)
    J=np.stack(J,1);W=np.stack(W,1)
    o=np.argsort(-W,1)[:,:4]; J=np.take_along_axis(J,o,1); W=np.take_along_axis(W,o,1)
    W/=W.sum(1,keepdims=True)
    return J.astype(np.uint16),W.astype(np.float32)
def build(src,out,maxtri=9500):
    j,b,P=gltf.prims(src)
    body=[p for p in P if not p['names'][-1].startswith(('W','REF'))]
    wheels=[p for p in P if p['names'][-1].startswith('W')]
    allv=np.concatenate([p['v'] for p in body])
    xs,ys,zs=lattice(allv)
    # merge body by category and colour, then split into <=maxtri chunks along z for the importer limit
    groups={}
    for p in body:
        n=p['names'][-1]; cat=n[0]; hexc=n.split('_')[-1]
        if cat=='I': continue
        key=(cat,hexc); g=groups.setdefault(key,[[],[],[]])
        off=sum(len(x) for x in g[0]); g[0].append(p['v']); g[1].append(p['f']+off)
        nrm=gltf.acc(j,b,p['p']['attributes']['NORMAL']) if 'NORMAL' in p['p']['attributes'] else None
        g[2].append(nrm)
    meshes=[]
    for (cat,hexc),(vs,fs,ns) in groups.items():
        v=np.concatenate(vs); f=np.concatenate(fs)
        n=np.concatenate(ns) if all(x is not None for x in ns) else None
        order=np.argsort(v[f].mean(1)[:,2]); f=f[order]
        for k in range(0,len(f),maxtri):
            ff=f[k:k+maxtri]; used=np.unique(ff); remap=-np.ones(len(v),np.int64); remap[used]=np.arange(len(used))
            meshes.append((f"S{cat}{len(meshes):02d}_{hexc}",v[used],remap[ff],None if n is None else n[used],hexc,True))
    for p in wheels:
        n=p['names'][-1]; nrm=gltf.acc(j,b,p['p']['attributes']['NORMAL']) if 'NORMAL' in p['p']['attributes'] else None
        meshes.append((n,p['v'],p['f'],nrm,n.split('_')[-1],False))
    o=.1; rv=np.array([[o,0,0],[-o,0,0],[0,o,0],[0,-o,0],[0,0,o],[0,0,-o]],float)
    rf=np.array([[0,2,4],[2,1,4],[1,3,4],[3,0,4],[2,0,5],[1,2,5],[3,1,5],[0,3,5]])
    meshes.append(('REF',rv,rf,rv/o,'ffffff',False))
    # ---- glTF with one shared skin
    gl={'asset':{'version':'2.0','generator':'NYD skinprep'},'scene':0,'scenes':[{'nodes':[]}],'nodes':[],'meshes':[],
        'materials':[],'accessors':[],'bufferViews':[],'buffers':[],'skins':[]}
    blob=bytearray(); matidx={}
    def acc(arr,target,comp,typ,mm=False):
        while len(blob)%4: blob.append(0)
        off=len(blob); bb=np.ascontiguousarray(arr).tobytes(); blob.extend(bb)
        bv={'buffer':0,'byteOffset':off,'byteLength':len(bb)}
        if target: bv['target']=target
        gl['bufferViews'].append(bv)
        a={'bufferView':len(gl['bufferViews'])-1,'componentType':comp,'count':len(arr),'type':typ}
        if mm: a['min']=arr.min(0).tolist(); a['max']=arr.max(0).tolist()
        gl['accessors'].append(a); return len(gl['accessors'])-1
    joints=[]; jpos=[]
    for ix,x in enumerate(xs):
        for iy,y in enumerate(ys):
            for iz,z in enumerate(zs):
                jpos.append((x,y,z)); joints.append(f"J{ix:02d}{iy:02d}{iz:02d}")
    arm=len(gl['nodes']); gl['nodes'].append({'name':'Armature','children':[]})
    jnodes=[]
    for name,(x,y,z) in zip(joints,jpos):
        gl['nodes'][arm]['children'].append(len(gl['nodes'])); jnodes.append(len(gl['nodes']))
        gl['nodes'].append({'name':name,'translation':[float(x),float(y),float(z)]})
    ibm=np.zeros((len(jpos),16),np.float32)
    for i,(x,y,z) in enumerate(jpos):
        m=np.eye(4,dtype=np.float32); m[:3,3]=[-x,-y,-z]; ibm[i]=m.T.reshape(-1)   # column-major
    gl['skins'].append({'joints':jnodes,'inverseBindMatrices':acc(ibm,None,5126,'MAT4'),'skeleton':arm})
    gl['scenes'][0]['nodes'].append(arm)
    tris=0
    for name,v,f,n,hexc,skinned in meshes:
        col=[int(hexc[i:i+2],16)/255 for i in (0,2,4)] if len(hexc)==6 else [1,1,1]
        key=tuple(np.round(col,3))
        if key not in matidx:
            matidx[key]=len(gl['materials']); gl['materials'].append({'name':'m%d'%len(gl['materials']),'pbrMetallicRoughness':{'baseColorFactor':[*col,1],'metallicFactor':0,'roughnessFactor':.5}})
        attrs={'POSITION':acc(v.astype(np.float32),34962,5126,'VEC3',True)}
        if n is not None: attrs['NORMAL']=acc(n.astype(np.float32),34962,5126,'VEC3')
        if skinned:
            J,W=weights(v,xs,ys,zs); attrs['JOINTS_0']=acc(J,34962,5123,'VEC4'); attrs['WEIGHTS_0']=acc(W,34962,5126,'VEC4')
        ia=acc(f.astype(np.uint32).reshape(-1),34963,5125,'SCALAR')
        gl['meshes'].append({'name':name,'primitives':[{'attributes':attrs,'indices':ia,'material':matidx[key]}]})
        node={'name':name,'mesh':len(gl['meshes'])-1}
        if skinned: node['skin']=0
        gl['nodes'].append(node); gl['scenes'][0]['nodes'].append(len(gl['nodes'])-1); tris+=len(f)
    while len(blob)%4: blob.append(0)
    gl['buffers'].append({'byteLength':len(blob)})
    js=json.dumps(gl,separators=(',',':')).encode()
    while len(js)%4: js+=b' '
    open(out,'wb').write(struct.pack('<III',0x46546C67,2,12+8+len(js)+8+len(blob))+struct.pack('<II',len(js),0x4E4F534A)+js+struct.pack('<II',len(blob),0x004E4942)+bytes(blob))
    grid={'x':[round(float(a),3) for a in xs],'y':[round(float(a),3) for a in ys],'z':[round(float(a),3) for a in zs]}
    return dict(meshes=len(meshes),skinned=sum(1 for m in meshes if m[5]),tris=tris,joints=len(joints),grid=grid)
if __name__=='__main__':
    res={}
    for n in sys.argv[1:]:
        res[n]=build(f'/home/claude/cars/{n}.glb',f'/home/claude/cars/{n}_skin.glb'); print(n,{k:v for k,v in res[n].items() if k!='grid'})
    json.dump(res,open('/home/claude/cars/skin_info.json','w'),indent=1)
