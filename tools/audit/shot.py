# usage: shot.py out.png eyeX eyeY eyeZ tx ty tz [fov]   (X relative to the city origin) | top x0 x1 z0 z1
import sys, numpy as np, subprocess, cv2
from audit import *
box_v=np.array([[x,y,z] for x in(-.5,.5) for y in(-.5,.5) for z in(-.5,.5)])
F=[]
for a,b_,c_,d in [(0,1,3,2),(4,6,7,5),(0,4,5,1),(2,3,7,6),(0,2,6,4),(1,5,7,3)]: F+=[(a,b_,c_),(a,c_,d)]
box_f=np.array(F)
wv=np.array([[-.5,-.5,-.5],[.5,-.5,-.5],[.5,-.5,.5],[-.5,-.5,.5],[-.5,.5,.5],[.5,.5,.5]]); wf=np.array([(0,2,1),(0,3,2),(0,1,5),(0,5,4),(3,4,5),(3,5,2),(0,4,3),(1,2,5)])
def prism(n=10):
    ang=np.linspace(0,2*np.pi,n,endpoint=False); v=[[x,.5*np.cos(a),.5*np.sin(a)] for x in(-.5,.5) for a in ang]; f=[]
    for i in range(n):
        j=(i+1)%n; f+=[(i,j,n+j),(i,n+j,n+i)]
        if 0<i<n-1: f+=[(0,i,j),(n,n+j,n+i)]
    return np.array(v),np.array(f)
cv_,cf_=prism()
def sphere(n=8,m=5):
    v=[];f=[]
    for i in range(m+1):
        t=np.pi*i/m
        for j in range(n): p=2*np.pi*j/n; v.append([.5*np.sin(t)*np.cos(p),.5*np.cos(t),.5*np.sin(t)*np.sin(p)])
    for i in range(m):
        for j in range(n): a=i*n+j;b_=i*n+(j+1)%n;c_=(i+1)*n+(j+1)%n;d=(i+1)*n+j; f+=[(a,b_,c_),(a,c_,d)]
    return np.array(v),np.array(f)
sv,sf=sphere()
def tris(near,rad,only=None):
    keep=(A['tr']<.8)&(np.abs(A['pos'][:,0]-near[0])<rad+half[:,0])&(np.abs(A['pos'][:,2]-near[1])<rad+half[:,2])
    if only is not None: keep&=only
    T=[];C=[];I=[]
    for sh,(v,f) in {'Block':(box_v,box_f),'Wedge':(wv,wf),'Cylinder':(cv_,cf_),'Ball':(sv,sf)}.items():
        s=np.where(keep&(A['shape']==sh))[0]
        if not len(s): continue
        w=np.einsum('nij,nkj->nki',A['R'][s],v[None]*S[s][:,None])+A['pos'][s][:,None]
        T.append(w[:,f].reshape(-1,3,3)); C.append(np.repeat(A['col'][s],len(f),0)); I.append(np.repeat(s,len(f)))
    return np.concatenate(T),np.concatenate(C),np.concatenate(I)
def shade(T,C,I):
    n=np.cross(T[:,1]-T[:,0],T[:,2]-T[:,0]); n/=np.linalg.norm(n,axis=1)[:,None]+1e-9
    L=np.array([.35,.8,.45]);L/=np.linalg.norm(L); lam=np.abs(n@L)
    c=C*(.45+.6*lam[:,None]); neon=A['mat'][I]=='Neon'; c[neon]=np.clip(C[neon]*1.3,0,1); return c
def raster(sx,sy,z,c,W,H):
    buf=np.concatenate([np.stack([sx,sy,z],-1).reshape(-1,9),c],1).astype(np.float32)
    out=subprocess.run(['/home/claude/tools/zr',str(W),str(H)],input=buf.tobytes(),capture_output=True).stdout
    return np.frombuffer(out[out.index(b'255\n')+4:],np.uint8).reshape(H,W,3)
def subdiv(T,C,lim=30.):
    oT=[];oC=[]
    while len(T):
        e=np.max([np.linalg.norm(T[:,1]-T[:,0],axis=1),np.linalg.norm(T[:,2]-T[:,1],axis=1),np.linalg.norm(T[:,0]-T[:,2],axis=1)],0); s=e<=lim
        oT.append(T[s]);oC.append(C[s]);B=T[~s];BC=C[~s]
        if not len(B): break
        a,b_,c_=B[:,0],B[:,1],B[:,2];ab=(a+b_)/2;bc=(b_+c_)/2;ca=(c_+a)/2
        T=np.concatenate([np.stack(x,1) for x in [(a,ab,ca),(ab,b_,bc),(ca,bc,c_),(ab,bc,ca)]]);C=np.tile(BC,(4,1))
    return np.concatenate(oT),np.concatenate(oC)
def persp(eye,tgt,fov=75,W=1280,H=720,rad=420):
    eye=np.array(eye,float);eye[0]+=X;tgt=np.array(tgt,float);tgt[0]+=X
    T,C,I=tris((eye[0],eye[2]),rad); C=shade(T,C,I); T,C=subdiv(T,C)
    f=tgt-eye;f/=np.linalg.norm(f);r=np.cross(f,[0,1,0]);r/=np.linalg.norm(r);u=np.cross(r,f)
    rel=T-eye;x=rel@r;y=rel@u;z=rel@f; ok=(z>.4).all(1); x,y,z,C=x[ok],y[ok],z[ok],C[ok]
    fl=(W/2)/np.tan(np.radians(fov/2)); sx=W/2+x/z*fl; sy=H/2-y/z*fl
    iv=(sx.max(1)>0)&(sx.min(1)<W)&(sy.max(1)>0)&(sy.min(1)<H)
    img=raster(np.clip(sx[iv],-1e5,1e5),np.clip(sy[iv],-1e5,1e5),z[iv],np.clip(C[iv],0,1),W,H); return cv2.cvtColor(img,cv2.COLOR_RGB2BGR)
def topv(x0,x1,z0,z1,W=1400,ymax=None):
    s=W/(x1-x0);H=int((z1-z0)*s)
    only=None if ymax is None else (lo[:,1]<ymax)
    T,C,I=tris(((x0+x1)/2+X,(z0+z1)/2),max(x1-x0,z1-z0)/2+20,only)
    if ymax is not None: T=T.copy(); T[:,:,1]=np.minimum(T[:,:,1],1e9)
    C=shade(T,C,I); return cv2.cvtColor(raster((T[:,:,0]-X-x0)*s,(T[:,:,2]-z0)*s,1000-T[:,:,1],np.clip(C,0,1),W,H),cv2.COLOR_RGB2BGR)
if __name__=='__main__':
    a=sys.argv
    if a[2]=='top': cv2.imwrite(a[1],topv(*map(float,a[3:7]),ymax=float(a[7]) if len(a)>7 else None))
    else:
        v=list(map(float,a[2:])); cv2.imwrite(a[1],persp(v[:3],v[3:6],*(v[6:7] or [75])))
