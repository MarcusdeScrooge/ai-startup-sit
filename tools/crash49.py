"""Preview of the in-game crush (same formulas as Geometry.lua R49) on a finished kit. usage: crash49.py out.png kit power x f side ..."""
import sys,json,numpy as np,cv2; sys.path.insert(0,'/home/claude/tools'); import shadeview as sv, gltf
def field(info,dents):
    d=info; g=d['v3']['grid']; X,Y,Z=[np.array(g[a]) for a in 'xyz']; W,H=d['width']/2,d['height']
    gx,gy,gz=np.meshgrid(X,Y,Z,indexing='ij'); D=np.zeros(gx.shape+(3,))
    for t in dents:
        q=np.stack([gx,gy,gz],-1)-t['p']; al=q@t['n']; l2=(q**2).sum(-1)-al**2
        w=np.exp(-l2/t['r']**2)*np.exp(-np.maximum(al,0)/(t['r']*.9+t['depth']*.5)); w[(al<=-1)|(w<=.002)]=0; s=t['depth']*w
        D+=t['n']*s[...,None]; D[...,1]+=np.sin(al*2.3+gx*1.7)*s*.2*np.clip((gy-.4)/1.5,0,1); D[...,0]+=np.sin(al*1.9+gz*1.3)*s*.07
    m=np.linalg.norm(D,axis=-1); lim=np.where((np.abs(gz)<2.4)&(gy<H*.7),1.15,4); k=np.where(m>lim,lim/np.maximum(m,1e-9),1); D*=k[...,None]
    D[...,1]=np.maximum(D[...,1],.12-gy); return X,Y,Z,D
def dent(info,h):
    W,H,fr,re=info['width']/2,info['height'],info['front'],info['rear']; depth=np.clip((h['power']-8)/42,0,3.2); r=np.clip(2.3+h['power']/70,2.3,4.4)
    if len(info['v3']['grid']['x'])>3: depth=min(depth*1.45,4.2); r*=1.42
    x,f=h['x'],h['f']
    if h['side']: s=-1 if x<0 else 1; return dict(p=np.array([s*W,H*.42,f*(re-fr)*.5]),n=np.array([-s,0,0.]),depth=depth*.8,r=r)
    n=np.array([-x*.25,0,1. if f>0 else -1.]); n/=np.linalg.norm(n); return dict(p=np.array([x*W*.85,H*.38,fr if f>0 else re]),n=n,depth=depth,r=r)
def warp(V,F):
    X,Y,Z,D=F; P=V.reshape(-1,3); idx=[];fr=[]
    for a,G in enumerate((X,Y,Z)):
        i=np.clip(np.searchsorted(G,P[:,a])-1,0,len(G)-2); idx.append(i); fr.append(np.clip((P[:,a]-G[i])/(G[i+1]-G[i]),0,1))
    o=np.zeros_like(P)
    for dx in (0,1):
        for dy in (0,1):
            for dz in (0,1):
                w=(fr[0] if dx else 1-fr[0])*(fr[1] if dy else 1-fr[1])*(fr[2] if dz else 1-fr[2]); o+=w[:,None]*D[idx[0]+dx,idx[1]+dy,idx[2]+dz]
    return (P+o).reshape(V.shape)
if __name__=='__main__':
    rows=[]
    for kit in sys.argv[2].split(','):
        info=json.load(open(f'/home/claude/cars3/{kit}_info.json')); T,N,C=sv.load(f'/home/claude/cars3/{kit}_v3.glb',(.62,.06,.05)); ims=[]
        c=(T.reshape(-1,3).min(0)+T.reshape(-1,3).max(0))/2; sp=info['length']*.66
        for h,yaw in ((dict(power=60,x=-.5,f=1,side=False),.65),(dict(power=120,x=-.5,f=1,side=False),.65),(dict(power=120,x=1,f=.1,side=True),1.2)):
            Tw=warp(T,field(info,[dent(info,h)])); fn=np.cross(T[:,1]-T[:,0],T[:,2]-T[:,0]); fw=np.cross(Tw[:,1]-Tw[:,0],Tw[:,2]-Tw[:,0])
            # normals follow the bones: rotate by the change of the face normal
            a=fn/(np.linalg.norm(fn,axis=1,keepdims=True)+1e-9); b=fw/(np.linalg.norm(fw,axis=1,keepdims=True)+1e-9); Nw=N+(b-a)[:,None]*.8; Nw/=np.linalg.norm(Nw,axis=2,keepdims=True)+1e-9
            ims.append(sv.render(Tw,Nw,C,yaw,-.3,640,400,c,sp))
        r=np.hstack(ims).copy(); cv2.putText(r,kit,(8,24),0,.8,(0,0,0),2); rows.append(r)
    cv2.imwrite(sys.argv[1],np.vstack(rows)[...,::-1])
