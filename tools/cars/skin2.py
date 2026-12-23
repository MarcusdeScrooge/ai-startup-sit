"""Game car v3: skinned shell + skinned detachable panels (hood, boot, bumpers) on one joint lattice, rigid doors
with hinges, rigid wheels, interior kept. Node names:
  S<cat><nn>_<hex>      skinned shell            Q<code><cat><n>_<hex>  skinned panel (HD TK BF BR)
  O<L|R><cat><n>_<hex>  rigid door piece         W<corner><cat>_<hex>   wheel     REF origin marker"""
import numpy as np, json, struct, sys
sys.path.insert(0,'/home/claude/tools'); import skinprep
GRID=(5,4,12)
PLAIN=set()   # parts that keep their own flat colour and material (tyres, emblems)
PLAIN_WHEELS=False   # wheels borrowed from another car keep their own flat colours
def lattice(allv):
    lo=allv.min(0)-np.array([.05,0,.05]); hi=allv.max(0)+np.array([.05,.05,.05]); lo[1]=0
    return [np.linspace(lo[i],hi[i],GRID[i]) for i in range(3)]
def tri_info(v,f):
    c=v[f].mean(1); n=np.cross(v[f[:,1]]-v[f[:,0]],v[f[:,2]]-v[f[:,0]]); n/=np.linalg.norm(n,axis=1,keepdims=True)+1e-12
    return c,n
def cat_of(nm):
    if nm.startswith('REF'): return None
    return {'S':1,'Q':3,'O':2,'W':3,'H':1}.get(nm[0]) and nm[{'S':1,'Q':3,'O':2,'W':3,'H':1}[nm[0]]]
def build(merged,info,out,door=None,maxtri=9000,inner=True,fixed=(),tex=None):
    L=info['length']; H=info['height']; axle=info['axle']; rad=info['rad']; zf=info['front']; zr=info['rear']; W=info['width']/2
    body={k:v for k,v in merged.items() if not k.startswith(('W','REF'))}
    wheels={k:v for k,v in merged.items() if k.startswith('W')}
    allv=np.concatenate([m[0] for m in body.values()])
    xs,ys,zs=lattice(allv)
    # door window (car space): z0 front edge (hinge), z1 rear edge, y range, inner x cut
    d=dict(z0=-axle+rad*1.3,z1=-axle+rad*1.3+L*(.30 if info.get('doors',2)==2 else .245),ybot=rad*.55,ytop=H*.93,xin=W*.62)
    if door: d.update(door)
    groups={}   # key -> [vs,fs,ns,hex]
    REAL={n.split('_')[-1] for n in body}&{'c0b0a1','c0b0a2'}
    def add(key,v,f,n,hexc):
        g=groups.setdefault(key,[[],[],[],hexc,[]]); off=sum(len(x) for x in g[0])
        g[0].append(v); g[1].append(f+off); g[2].append(n); g[4].append(np.full(len(f),hexc,dtype=object))
    hinge={'L':[],'R':[]}
    import clip
    near=lambda c:(np.abs(c[:,0])>d['xin']-1.2)&(c[:,2]>d['z0']-1.5)&(c[:,2]<d['z1']+1.5)&(c[:,1]>d['ybot']-1)&(c[:,1]<d['ytop']+1)
    helm=[]
    for name,(v,f,n,col) in body.items():
        cat=name[0]; hexc=name.split('_')[-1]
        if cat=='H':
            # steering wheel: rigid, turned by the game about its own column
            add(('H','I'),v,f,n,hexc); helm.append(v[np.unique(f)]); continue
        if name in PLAIN:
            # an emblem belongs to the panel it sits on (it flies off together with the bonnet or the bumper)
            c,nn=tri_info(v,f); m_=c.mean(0); up_=np.average(nn[:,1],weights=np.linalg.norm(np.cross(v[f[:,1]]-v[f[:,0]],v[f[:,2]]-v[f[:,0]]),axis=1))
            code='BF' if m_[2]<zf+1.15 and m_[1]<H*.52 else 'BR' if m_[2]>zr-1.15 and m_[1]<H*.52 else 'HD' if up_>.3 and zf+.8<m_[2]<-axle+rad*1.5 and m_[1]>H*.42 else 'TK' if up_>.3 and axle-rad*1.3<m_[2]<zr-.8 and m_[1]>H*.42 else None
            add(('Q',code,cat,'e'+hexc) if code else ('S',cat,'e'+hexc),v,f,n,hexc); continue
        if name in fixed:
            add(('S',cat),v,f,n,hexc); continue
        if cat not in ('T','M'):
            for ax,val in ((2,d['z0']),(2,d['z1']),(1,d['ybot']),(1,d['ytop']),(0,d['xin']),(0,-d['xin'])):
                v,f,n=clip.split(v,f,n,ax,val,near)
            # straight seams around bumpers, bonnet and boot lid
            for ax,val in ((2,zf+1.15),(2,zr-1.15),(2,-axle+rad*1.5),(2,axle-rad*1.3),(0,W*.82),(0,-W*.82),(1,H*.52)):
                v,f,n=clip.split(v,f,n,ax,val)
        c,nn=tri_info(v,f)
        lab=np.full(len(f),'',dtype=object)
        if cat not in ('I',):
            lab[(c[:,2]<zf+1.15)&(c[:,1]<H*.52)]='BF'
            lab[(c[:,2]>zr-1.15)&(c[:,1]<H*.52)]='BR'
            if cat in ('P','K','C','X','N'):
                up=nn[:,1]>.5 if cat!='N' else nn[:,1]<-.5
                lab[(lab=='')&up&(c[:,2]<-axle+rad*1.5)&(c[:,2]>zf+.8)&(np.abs(c[:,0])<W*.82)&(c[:,1]>H*.42)]='HD'
                lab[(lab=='')&up&(c[:,2]>axle-rad*1.3)&(c[:,2]<zr-.8)&(np.abs(c[:,0])<W*.82)&(c[:,1]>H*.42)]='TK'
        if cat=='P' and REAL:       # R57: bonnet and boot lid cut along their real shut lines (build4 marks them by colour)
            for hx,cd in (('c0b0a1','HD'),('c0b0a2','TK')):
                if hx in REAL:
                    if hexc==hx: lab[:]=cd
                    else: lab[lab==cd]=''
        dm=(np.abs(c[:,0])>d['xin'])&(c[:,2]>d['z0'])&(c[:,2]<d['z1'])&(c[:,1]>d['ybot'])&(c[:,1]<d['ytop'])
        if cat in ('T','M'): dm[:]=False
        if cat=='P' and hexc in ('c0b0a1','c0b0a2'): dm[:]=False
        lab[dm&(c[:,0]<0)]='DL'; lab[dm&(c[:,0]>0)]='DR'
        for code in np.unique(lab):
            sel=lab==code; ff=f[sel]
            if code in ('DL','DR'):
                side=code[1]; add(('O',side,cat),v,ff,n,hexc)
                hinge[side].append(v[np.unique(ff)])
                if inner and cat=='P':
                    # door card: reversed copy of the outward skin, pushed inside, dark trim colour
                    sgn=-1 if side=='L' else 1
                    out_=nn[sel][:,0]*sgn>.3
                    if out_.any():
                        nv=v.copy(); nv[:,0]-=sgn*.09
                        add(('O',side,'I'),nv,ff[out_][:,::-1],None if n is None else -n,'2b2d31')
            elif code in ('HD','TK','BF','BR'):
                if sel.sum()<20: add(('S',cat),v,ff,n,hexc)
                else: add(('Q',code,cat),v,ff,n,hexc)
            elif cat=='G':
                # each pane its own part (windscreen, back light, side glass): it cracks and breaks on its own and the
                # crack image maps over just that pane
                cc=c[sel]; nz=nn[sel]
                pane=np.where((cc[:,2]<0)&(nz[:,2]<-.3),'W',np.where((cc[:,2]>0)&(nz[:,2]>.3),'B',np.where(cc[:,0]<0,'L','R')))
                for pn in np.unique(pane): add(('S','G',pn),v,ff[pane==pn],n,hexc)
            else: add(('S',cat),v,ff,n,hexc)
    meshes=[]
    for key,(vs,fs,ns,hexc,hs) in groups.items():
        v=np.concatenate(vs); f=np.concatenate(fs); n=np.concatenate(ns) if all(x is not None for x in ns) else None
        if len(f)==0: continue
        fh=np.concatenate(hs)
        order=np.argsort(v[f].mean(1)[:,2]); f=f[order]; fh=fh[order]
        for k in range(0,len(f),maxtri):
            ff=f[k:k+maxtri]; used=np.unique(ff); remap=-np.ones(len(v),np.int64); remap[used]=np.arange(len(used))
            if key[0]=='S':
                nm=f"S{key[1]}{len(meshes):02d}_{hexc}"; sk=True
                if len(key)>2 and key[2][0]=='e': PLAIN.add(nm)
            elif key[0]=='H': nm=f"H{key[1]}{k//maxtri}_{hexc}"; sk=False
            elif key[0]=='Q':
                nm=f"Q{key[1]}{key[2]}{k//maxtri}_{hexc}"; sk=True
                if len(key)>3: nm=f"Q{key[1]}{key[2]}{90+len(meshes)}_{hexc}"; PLAIN.add(nm)
            else: nm=f"O{key[1]}{key[2]}{k//maxtri}_{hexc}"; sk=False
            meshes.append((nm,v[used],remap[ff],None if n is None else n[used],hexc,sk,fh[k:k+maxtri]))
    for name,(v,f,n,col) in wheels.items(): meshes.append((name,v,f,n,name.split('_')[-1],False,None))
    o=.1; rv=np.array([[o,0,0],[-o,0,0],[0,o,0],[0,-o,0],[0,0,o],[0,0,-o]],float)
    rf=np.array([[0,2,4],[2,1,4],[1,3,4],[3,0,4],[2,0,5],[1,2,5],[3,1,5],[0,3,5]])
    meshes.append(('REF',rv,rf,rv/o,'ffffff',False,None))
    atlas=None; tst=None
    if tex is not None:
        import texbake
        meshes,atlas,tst=texbake.apply(meshes,tex[0],tex[1],textured=lambda nm: cat_of(nm) in texbake.TEXCATS and nm not in PLAIN and not (PLAIN_WHEELS and nm[0]=='W'))
    else:
        import texbake
        meshes=[texbake.planar(m) for m in meshes]
    if tex is not None:
        import normals
        meshes=normals.apply(meshes,tex[0],tex[2])
    write(out,meshes,xs,ys,zs,atlas)
    doors={}
    for side,vv in hinge.items():
        if not vv: continue
        p=np.concatenate(vv)
        front=p[p[:,2]<d['z0']+.6]
        hx=float(front[:,0].min() if side=='L' else front[:,0].max()) if len(front) else float(p[:,0].min() if side=='L' else p[:,0].max())
        doors[side]=dict(x=round(hx,3),z=round(float(d['z0']),3),z1=round(float(d['z1']),3),y0=round(float(d['ybot']),3),y1=round(float(d['ytop']),3))
    grid={'x':[round(float(a),3) for a in xs],'y':[round(float(a),3) for a in ys],'z':[round(float(a),3) for a in zs]}
    steer=None
    if helm:
        p=np.concatenate(helm); c=(p.min(0)+p.max(0))/2
        w,vec=np.linalg.eigh(np.cov((p-c).T)); ax=vec[:,0]
        if ax[2]<0: ax=-ax                                   # column axis points back at the driver (nose is -Z)
        flat=(p-c)-np.outer((p-c)@ax,ax); r=float(np.percentile(np.linalg.norm(flat,axis=1),97))
        steer=dict(c=[round(float(t),3) for t in c],n=[round(float(t),4) for t in ax],r=round(r,3))
    return dict(steer=steer,meshes=len(meshes),skinned=sum(1 for m in meshes if m[5]),tris=int(sum(len(m[2]) for m in meshes)),grid=grid,doors=doors,tex=tst)
def write(out,meshes,xs,ys,zs,atlas=None):
    gl={'asset':{'version':'2.0','generator':'NYD skin2'},'scene':0,'scenes':[{'nodes':[]}],'nodes':[],'meshes':[],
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
    joints=[];jpos=[]
    for ix,x in enumerate(xs):
        for iy,y in enumerate(ys):
            for iz,z in enumerate(zs): jpos.append((x,y,z)); joints.append(f"J{ix:02d}{iy:02d}{iz:02d}")
    arm=len(gl['nodes']); gl['nodes'].append({'name':'Armature','children':[]}); jn=[]
    for name,(x,y,z) in zip(joints,jpos):
        gl['nodes'][arm]['children'].append(len(gl['nodes'])); jn.append(len(gl['nodes']))
        gl['nodes'].append({'name':name,'translation':[float(x),float(y),float(z)]})
    ibm=np.zeros((len(jpos),16),np.float32)
    for i,(x,y,z) in enumerate(jpos):
        m=np.eye(4,dtype=np.float32); m[:3,3]=[-x,-y,-z]; ibm[i]=m.T.reshape(-1)
    gl['skins'].append({'joints':jn,'inverseBindMatrices':acc(ibm,None,5126,'MAT4'),'skeleton':arm})
    gl['scenes'][0]['nodes'].append(arm)
    if atlas is not None:
        import cv2
        png=cv2.imencode('.png',atlas[...,::-1])[1].tobytes()
        while len(blob)%4: blob.append(0)
        off=len(blob); blob.extend(png); gl['bufferViews'].append({'buffer':0,'byteOffset':off,'byteLength':len(png)})
        gl['images']=[{'name':'atlas','mimeType':'image/png','bufferView':len(gl['bufferViews'])-1}]
        gl['samplers']=[{'magFilter':9729,'minFilter':9987,'wrapS':33071,'wrapT':33071}]
        gl['textures']=[{'source':0,'sampler':0}]
        matidx['atlas']=0; gl['materials'].append({'name':'atlas','pbrMetallicRoughness':{'baseColorTexture':{'index':0},'baseColorFactor':[1,1,1,1],'metallicFactor':0,'roughnessFactor':.5}})
    for name,v,f,n,hexc,sk,uv,isatlas in meshes:
        col=[int(hexc[i:i+2],16)/255 for i in (0,2,4)] if len(hexc)==6 else [1,1,1]
        key='atlas' if isatlas else tuple(np.round(col,3))
        if key not in matidx:
            matidx[key]=len(gl['materials']); gl['materials'].append({'name':'m%d'%len(gl['materials']),'pbrMetallicRoughness':{'baseColorFactor':[*col,1],'metallicFactor':0,'roughnessFactor':.5}})
        attrs={'POSITION':acc(v.astype(np.float32),34962,5126,'VEC3',True)}
        if uv is not None: attrs['TEXCOORD_0']=acc(uv.astype(np.float32),34962,5126,'VEC2')
        if n is not None: attrs['NORMAL']=acc(n.astype(np.float32),34962,5126,'VEC3')
        if sk:
            J,Wt=skinprep.weights(v,xs,ys,zs); attrs['JOINTS_0']=acc(J,34962,5123,'VEC4'); attrs['WEIGHTS_0']=acc(Wt,34962,5126,'VEC4')
        ia=acc(f.astype(np.uint32).reshape(-1),34963,5125,'SCALAR')
        gl['meshes'].append({'name':name,'primitives':[{'attributes':attrs,'indices':ia,'material':matidx[key]}]})
        node={'name':name,'mesh':len(gl['meshes'])-1}
        if sk: node['skin']=0
        gl['nodes'].append(node); gl['scenes'][0]['nodes'].append(len(gl['nodes'])-1)
    while len(blob)%4: blob.append(0)
    gl['buffers'].append({'byteLength':len(blob)})
    js=json.dumps(gl,separators=(',',':')).encode()
    while len(js)%4: js+=b' '
    open(out,'wb').write(struct.pack('<III',0x46546C67,2,12+8+len(js)+8+len(blob))+struct.pack('<II',len(js),0x4E4F534A)+js+struct.pack('<II',len(blob),0x004E4942)+bytes(blob))
