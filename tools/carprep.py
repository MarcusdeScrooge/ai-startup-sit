"""Turn a downloaded car glTF into a Roblox-ready glb: game axes (Y up, nose -Z), studs, ground at y=0,
axle midpoint at z=0, body split into small named chunks (so crashes can move them), wheels tagged by corner.
Node names: <cat>_<corner or cell>_<rrggbb>; cat P paint, G glass, C chrome, T tyre, K black, L headlamp,
R rear lamp, A amber lamp, M metal/rim, I interior, X other. A small REF octahedron marks the origin."""
import sys,re,json,struct,numpy as np,cv2
sys.path.insert(0,'/home/claude/tools'); import gltf
STUD=0.28
def tex_mean(j,b,m):
    mat=j['materials'][m]; pbr=mat.get('pbrMetallicRoughness',{}); sg=mat.get('extensions',{}).get('KHR_materials_pbrSpecularGlossiness',{})
    fac=np.array((pbr.get('baseColorFactor') or sg.get('diffuseFactor') or [1,1,1,1])[:3],float)
    t=pbr.get('baseColorTexture') or sg.get('diffuseTexture')
    if t:
        img=j['images'][j['textures'][t['index']]['source']]
        if 'bufferView' in img:
            bv=j['bufferViews'][img['bufferView']]; raw=np.frombuffer(b,np.uint8,bv['byteLength'],bv.get('byteOffset',0))
            im=cv2.imdecode(raw,cv2.IMREAD_COLOR)
            if im is not None:
                lin=(im[...,::-1].astype(float)/255)**2.2
                fac=fac*(lin.reshape(-1,3).mean(0)**(1/2.2))
    return np.clip(fac,0,1)
def tex_image(j,b,m):
    mat=j['materials'][m]; pbr=mat.get('pbrMetallicRoughness',{}); sg=mat.get('extensions',{}).get('KHR_materials_pbrSpecularGlossiness',{})
    t=pbr.get('baseColorTexture') or sg.get('diffuseTexture')
    if not t: return None
    img=j['images'][j['textures'][t['index']]['source']]
    if 'bufferView' not in img: return None
    bv=j['bufferViews'][img['bufferView']]; raw=np.frombuffer(b,np.uint8,bv['byteLength'],bv.get('byteOffset',0))
    im=cv2.imdecode(raw,cv2.IMREAD_COLOR)
    return None if im is None else im[...,::-1]
def normals_of(j,b,p,M):
    a=p['p']['attributes'].get('NORMAL')
    if a is None: return None
    n=gltf.acc(j,b,a).astype(np.float64); N=np.linalg.inv(M[:3,:3]).T
    n=n@N.T; n/=np.linalg.norm(n,axis=1,keepdims=True)+1e-12; return n
LAST={}
def prep(src,out,cfg):
    j,b,P=gltf.prims(src)
    items=[]
    for p in P:
        mname=p['matname']; node=' '.join(p['names'])
        cat=cfg['classify'](mname,node,p)
        if cat and cfg.get('steer') and re.search(cfg['steer'],(mname or '')+' '+node): cat='H'   # steering wheel: its own rigid part
        if cat in ('L','R','A') and p['mat'] is not None and j['materials'][p['mat']].get('alphaMode')=='BLEND':
            cat='J'   # the clear outer lens of a lamp (clear glass, not tinted like windows): the reflector behind lights up
        if cat is None: continue
        n=normals_of(j,b,p,p['M'])
        col=tex_mean(j,b,p['mat']) if p['mat'] is not None else np.array([.5,.5,.5])
        if cat in cfg.get('texsplit',()) and 'TEXCOORD_0' in p['p']['attributes']:
            # Split a textured paint shell by what the texture shows under each triangle (trim, lamps, grilles).
            img=tex_image(j,b,p['mat'])
            if img is not None:
                uv=gltf.acc(j,b,p['p']['attributes']['TEXCOORD_0']).astype(float)
                tuv=uv[p['f']].mean(1)
                h,w=img.shape[:2]
                px=img[np.clip((tuv[:,1]%1)*h,0,h-1).astype(int),np.clip((tuv[:,0]%1)*w,0,w-1).astype(int)].astype(float)/255
                lum=px.mean(1); sat=px.max(1)-px.min(1)
                front=p['v'][p['f']].mean(1)[:,2]<cfg.get('front_split',0)
                tc=np.full(len(px),'K')
                pl=cfg.get('paint_lum')
                if pl: tc[lum<pl]='P'
                else: tc[lum>=cfg.get('dark',.13)]='P'
                tc[(lum>.72)&(sat<.18)]='C'
                tc[(lum>.8)&(sat<.12)&front]='L'
                tc[(px[:,0]>.45)&(px[:,0]>px[:,1]*1.8)&(px[:,0]>px[:,2]*1.8)]='R'
                for c in np.unique(tc):
                    sel=tc==c
                    cc=px[sel].mean(0) if c!='P' else col
                    items.append([c,p['v'].copy(),p['f'][sel].copy(),n,np.clip(cc,0,1),mname,node])
                continue
        items.append([cat,p['v'].copy(),p['f'].copy(),n,col,mname,node])
    # orientation: cfg['rot'] is a 3x3 matrix mapping source axes to game axes
    R=np.array(cfg.get('rot',np.eye(3)),float)
    for it in items:
        it[1]=it[1]@R.T
        if it[3] is not None: it[3]=it[3]@R.T
        if np.linalg.det(R)<0: it[2]=it[2][:,::-1]
    allv=np.concatenate([it[1] for it in items])
    lo,hi=allv.min(0),allv.max(0)
    s=cfg['length']/(hi[2]-lo[2])
    for it in items: it[1]=it[1]*s
    # wheels: tyre triangles split by corner give centres and radius
    wv=[it[1][it[2]].mean(1) for it in items if it[0]=='T']
    tyre=np.concatenate([it[1][it[2].reshape(-1)] for it in items if it[0]=='T'])
    ground=tyre[:,1].min()
    cx=(tyre[:,0].min()+tyre[:,0].max())/2
    zs=np.concatenate([it[1][it[2]].mean(1)[:,2] for it in items if it[0]=='T'])
    zmid=(zs.min()+zs.max())/2
    for it in items: it[1]=it[1]-np.array([cx,ground,zmid])
    LAST.update(src=src,R=R,s=s,t=np.array([cx,ground,zmid]),cfg=cfg)
    tyre=tyre-np.array([cx,ground,zmid])
    corners={}
    for key,(sx,sz) in {'FR':(1,-1),'FL':(-1,-1),'RR':(1,1),'RL':(-1,1)}.items():
        t=tyre[(np.sign(tyre[:,0])==sx)&(np.sign(tyre[:,2])==sz)]
        corners[key]=dict(center=(t.min(0)+t.max(0))/2,radius=(t[:,1].max()-t[:,1].min())/2,width=t[:,0].max()-t[:,0].min())
    rad=np.mean([c['radius'] for c in corners.values()])
    track=np.mean([abs(c['center'][0]) for c in corners.values()])
    axle=np.mean([abs(c['center'][2]) for c in corners.values()])
    wheelcats={'T','M'} | set(cfg.get('wheelcats',[]))
    nodes=[]
    def add(name,v,f,n,col):
        if len(f)==0: return
        used=np.unique(f); remap=-np.ones(len(v),np.int64); remap[used]=np.arange(len(used))
        nodes.append((name,v[used],remap[f],None if n is None else n[used],col))
    for it in items:
        cat,v,f,n,col,mname,node=it
        cen=v[f].mean(1)
        hexcol='%02x%02x%02x'%tuple((col*255).astype(int))
        is_wheel=cfg['is_wheel'](cat,mname,node,cen,rad,track,axle)
        if is_wheel:
            for key,(sx,sz) in {'FR':(1,-1),'FL':(-1,-1),'RR':(1,1),'RL':(-1,1)}.items():
                sel=(np.sign(cen[:,0])==sx)&(np.sign(cen[:,2])==sz)
                add(f"W{key}{cat}_{hexcol}",v,f[sel],n,col)
            continue
        # body chunks: side, upper/lower, 2.6-stud slices along the car
        ix=(cen[:,0]>0).astype(int); iy=(cen[:,1]>cfg.get('waist',2.6)).astype(int)
        iz=np.clip(((cen[:,2]+cfg['length']/2)/2.6).astype(int),0,9)
        cell=ix*100+iy*10+iz
        for c in np.unique(cell):
            sel=np.where(cell==c)[0]
            for k in range(0,len(sel),19000):
                add(f"{cat}{c:03d}{k//19000}_{hexcol}",v,f[sel[k:k+19000]],n,col)
    # merge nodes with identical name (same cat/cell/colour from different source meshes)
    merged={}
    for name,v,f,n,col in nodes:
        if name in merged:
            mv,mf,mn,mc=merged[name]
            if len(mf)+len(f)>19500: name=name+'b'; merged.setdefault(name,(v,f,n,col)); continue
            merged[name]=(np.concatenate([mv,v]),np.concatenate([mf,f+len(mv)]),None if (mn is None or n is None) else np.concatenate([mn,n]),mc)
        else: merged[name]=(v,f,n,col)
    # reference octahedron at origin
    o=0.1; rv=np.array([[o,0,0],[-o,0,0],[0,o,0],[0,-o,0],[0,0,o],[0,0,-o]])
    rf=np.array([[0,2,4],[2,1,4],[1,3,4],[3,0,4],[2,0,5],[1,2,5],[3,1,5],[0,3,5]])
    merged['REF']=(rv,rf,rv/o,(1,1,1))
    write(out,merged)
    allv=np.concatenate([m[0] for m in merged.values()])
    info=dict(rad=round(float(rad),3),track=round(float(track),3),axle=round(float(axle),3),
              length=round(float(allv[:,2].max()-allv[:,2].min()),2),width=round(float(allv[:,0].max()-allv[:,0].min()),2),
              height=round(float(allv[:,1].max()),2),nodes=len(merged),tris=int(sum(len(m[1]) for m in merged.values())),
              front=round(float(allv[:,2].min()),2),rear=round(float(allv[:,2].max()),2))
    return info,merged
def write(path,merged):
    gl={'asset':{'version':'2.0','generator':'NYD carprep'},'scene':0,'scenes':[{'nodes':[]}],'nodes':[],'meshes':[],
        'materials':[],'accessors':[],'bufferViews':[],'buffers':[]}
    blob=bytearray(); matidx={}
    def addacc(arr,target,comp,typ,mm=False):
        while len(blob)%4: blob.append(0)
        off=len(blob); bb=arr.tobytes(); blob.extend(bb)
        gl['bufferViews'].append({'buffer':0,'byteOffset':off,'byteLength':len(bb),'target':target})
        a={'bufferView':len(gl['bufferViews'])-1,'componentType':comp,'count':len(arr),'type':typ}
        if mm: a['min']=arr.min(0).tolist(); a['max']=arr.max(0).tolist()
        gl['accessors'].append(a); return len(gl['accessors'])-1
    for name,(v,f,n,col) in merged.items():
        key=tuple(np.round(col,3))
        if key not in matidx:
            matidx[key]=len(gl['materials']); gl['materials'].append({'name':'m%d'%len(gl['materials']),'pbrMetallicRoughness':{'baseColorFactor':[*map(float,col),1],'metallicFactor':0,'roughnessFactor':.5}})
        attrs={'POSITION':addacc(v.astype(np.float32),34962,5126,'VEC3',True)}
        if n is not None: attrs['NORMAL']=addacc(n.astype(np.float32),34962,5126,'VEC3')
        ia=addacc(f.astype(np.uint32).reshape(-1),34963,5125,'SCALAR')
        gl['meshes'].append({'name':name,'primitives':[{'attributes':attrs,'indices':ia,'material':matidx[key]}]})
        gl['nodes'].append({'name':name,'mesh':len(gl['meshes'])-1}); gl['scenes'][0]['nodes'].append(len(gl['nodes'])-1)
    while len(blob)%4: blob.append(0)
    gl['buffers'].append({'byteLength':len(blob)})
    js=json.dumps(gl,separators=(',',':')).encode()
    while len(js)%4: js+=b' '
    open(path,'wb').write(struct.pack('<III',0x46546C67,2,12+8+len(js)+8+len(blob))+struct.pack('<II',len(js),0x4E4F534A)+js+struct.pack('<II',len(blob),0x004E4942)+bytes(blob))
