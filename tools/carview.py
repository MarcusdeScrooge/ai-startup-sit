"""Preview a game-ready car glb like Roblox draws it: one flat colour per node (category letter + _rrggbb),
back faces culled, four views on one sheet. usage: carview.py in.glb out.png [paint_hex]"""
import sys,numpy as np,cv2,re
sys.path.insert(0,'/home/claude/tools'); import gltf, zrender
CAT={'G':(0.25,0.32,0.4),'T':(0.08,0.08,0.09),'L':(1,1,.95),'R':(.8,.05,.05),'A':(1,.6,.2),'I':(.15,.15,.15)}
def load(path,paint):
    j,b,P=gltf.prims(path)
    T=[];C=[];names=[]
    for p in P:
        n=p['names'][-1]
        if n=='REF' or len(p['f'])==0: continue
        m=re.match(r'^(?:W[FR][RL])?S?D?([A-Z])',n)
        cat=m.group(1) if m else 'X'
        if n.startswith('D') and n[1:3] in ('HD','TK','BF','BR','DL','DR'): cat='P'
        hx=n.split('_')[-1]
        base=tuple(int(hx[i:i+2],16)/255 for i in (0,2,4)) if re.fullmatch(r'[0-9a-f]{6}',hx) else (.5,.5,.5)
        col=paint if cat=='P' else CAT.get(cat,base)
        t=p['v'][p['f']]; T.append(t); C.append(np.tile(np.array(col,float),(len(t),1)))
    return np.concatenate(T),np.concatenate(C)
def view(T,C,yaw,pitch,W=640,H=360,cull=True):
    R=zrender.rot(yaw,pitch); t=T@R.T
    n=np.cross(t[:,1]-t[:,0],t[:,2]-t[:,0])
    keep=n[:,2]<0 if cull else np.ones(len(t),bool)   # camera looks along +z after rotation; front faces have n.z<0
    t2=T[keep]; c2=C[keep]
    return zrender.render(t2,c2,yaw,pitch,W,H)
if __name__=='__main__':
    T,C=load(sys.argv[1],tuple(int(sys.argv[3][i:i+2],16)/255 for i in (0,2,4)) if len(sys.argv)>3 else (.85,.2,.1))
    ims=[view(T,C,y,p) for y,p in ((0.6,-0.4),(2.5,-0.4),(3.14159,-0.35),(-1.5708,-0.05))]
    cv2.imwrite(sys.argv[2],np.vstack([np.hstack(ims[:2]),np.hstack(ims[2:])])[...,::-1])
def load_v3(path,paint,door_open=0.0,doors=None,disp=None,grid=None,rot=None,hide=()):
    """Render-ready triangles of a skin2 glb: doors swung open by door_open radians, skinned nodes bent by
    disp (joint displacement array, same order as the lattice) with trilinear weights."""
    import skinprep
    j,b,P=gltf.prims(path)
    T=[];C=[]
    for p in P:
        n=p['names'][-1]
        if n=='REF' or len(p['f'])==0 or n.startswith(tuple(hide)): continue
        v=p['v'].copy()
        if n[0] in 'SQ' and disp is not None:
            xs,ys,zs=[np.array(grid[k]) for k in 'xyz']
            J,Wt=skinprep.weights(v,xs,ys,zs)
            if rot is None: v=v+(disp[J]*Wt[...,None]).sum(1)
            else:
                rest=np.array([(x,y,z) for x in xs for y in ys for z in zs])
                b=rest[J]; Rm=rot[J]
                moved=np.einsum('nkij,nkj->nki',Rm,v[:,None,:]-b)+b+disp[J]
                v=(moved*Wt[...,None]).sum(1)
        if n[0]=='O' and doors and door_open:
            s=n[1]; h=doors[s]; a=-door_open if s=='L' else door_open
            ca,sa=np.cos(a),np.sin(a); dx=v[:,0]-h['x']; dz=v[:,2]-h['z']
            v[:,0]=h['x']+dx*ca+dz*sa; v[:,2]=h['z']-dx*sa+dz*ca
        if n[0]=='S': cat=n[1]
        elif n[0]=='Q': cat=n[3]
        elif n[0]=='O': cat=n[2]
        elif n[0]=='W': cat=n[3]
        else: cat='X'
        hx=n.split('_')[-1]
        base=tuple(int(hx[i:i+2],16)/255 for i in (0,2,4)) if re.fullmatch(r'[0-9a-f]{6}',hx) else (.5,.5,.5)
        col=paint if cat=='P' else (tuple(c*.5 for c in paint) if cat=='N' else CAT.get(cat,base))
        t=v[p['f']]
        uva=p['p']['attributes'].get('TEXCOORD_0')
        mi=p['p'].get('material')
        if uva is not None and mi is not None and 'baseColorTexture' in j['materials'][mi].get('pbrMetallicRoughness',{}):
            if 'atlas' not in _cache:
                import texbake
                _cache['atlas']=texbake.decode(j,b,0)[0]
            A=_cache['atlas']; S=A.shape[0]; uv=gltf.acc(j,b,uva).astype(float)[p['f']]
            q=np.concatenate([uv,uv.mean(1,keepdims=True)],1)
            px=A[np.clip((q[...,1]*S).astype(int),0,S-1),np.clip((q[...,0]*S).astype(int),0,S-1)].astype(float)/255
            C.append(px.mean(1)); T.append(t); continue
        T.append(t); C.append(np.tile(np.array(col,float),(len(t),1)))
    _cache.clear()
    return np.concatenate(T),np.concatenate(C)
_cache={}
def sheet(T,C,out,views=((0.6,-0.4),(2.5,-0.4),(3.14159,-0.35),(-1.5708,-0.05))):
    ims=[view(T,C,y,p) for y,p in views]
    cv2.imwrite(out,np.vstack([np.hstack(ims[:2]),np.hstack(ims[2:])])[...,::-1])
