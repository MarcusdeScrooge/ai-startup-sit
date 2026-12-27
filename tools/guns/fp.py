import sys; sys.path.insert(0,__import__('os').path.dirname(__import__('os').path.abspath(__file__))); import gv,forge,numpy as np,cv2,json
def nodes(path):
    j,b,P=gv.gltf.prims(path); out=[]
    for p in P:
        n=p['names'][-1]
        if n=='REF': continue
        out.append((n,p['v'][p['f']]))
    return out
KIT=nodes('glb/g59_kit.glb'); INFO=json.load(open('info.json')); KI=json.load(open('kit.json'))
def eul(x,y,z): # same order as CFrame.Angles
    cx,sx,cy,sy,cz,sz=np.cos(x),np.sin(x),np.cos(y),np.sin(y),np.cos(z),np.sin(z)
    return np.array([[1,0,0],[0,cx,-sx],[0,sx,cx]])@np.array([[cy,0,sy],[0,1,0],[-sy,0,cy]])@np.array([[cz,-sz,0],[sz,cz,0],[0,0,1]])
def att(n,pos,R=np.eye(3),s=1): return [(m,(t*s)@R.T+np.array(pos)) for m,t in KIT if m.split('_')[0]==n]
def hexc(n): h=n.split('_')[-1]; return np.array([int(h[i:i+2],16)/255 for i in(0,2,4)])
def persp(parts,cam=(0,0,0),fov=70,W=960,H=540,bg=(196,188,178),pitch=0):
    T=np.concatenate([t for _,t in parts]); C=np.concatenate([np.tile(hexc(n),(len(t),1)) for n,t in parts]); T=T-np.array(cam)
    f=H/2/np.tan(np.radians(fov/2)); k=(T[:,:,2]<-.05).all(1); T,C=T[k],C[k]; n=np.cross(T[:,1]-T[:,0],T[:,2]-T[:,0]); n/=np.linalg.norm(n,axis=1,keepdims=True)+1e-12
    vis=(n*T.mean(1)).sum(1)<0; T,C,n=T[vis],C[vis],n[vis]
    L=np.array([.4,.8,.45]); L/=np.linalg.norm(L); sh=.42+.62*np.clip(n@L,0,1)+.10*np.clip(n@np.array([-.8,0,.4]),0,1)
    P=np.stack([W/2+T[:,:,0]/-T[:,:,2]*f,H/2-T[:,:,1]/-T[:,:,2]*f],-1); d=T[:,:,2].mean(1); im=np.full((H,W,3),bg,np.uint8)
    zb=np.full((H,W),-1e9); 
    for i in np.argsort(d):
        cv2.fillConvexPoly(im,np.round(P[i]*16).astype(np.int32),tuple(float(x) for x in np.clip(C[i]*sh[i]*1.25,0,1)[::-1]*255),cv2.LINE_8,4)
    return im
def gun(kind,on={},hidemag=False):
    A=INFO[kind]; out=[(n,t) for n,t in nodes(f'glb/g59_{kind}.glb')]
    if on.get('mag'): out=[(n,t) for n,t in out if n[0]!='M']
    for a,(pt,off) in on.items():
        if a=='mag': continue
        out+=att(a,np.array(A[pt])+np.array(off))
    return out
def move(parts,R,p): return [(n,t@R.T+np.array(p)) for n,t in parts]
