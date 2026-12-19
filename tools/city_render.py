import numpy as np,pickle,subprocess,cv2,sys
import os; D=os.environ.get('PARTS','/home/claude/lunework'); A=np.load(D+'/parts.npy'); meta=pickle.load(open(D+'/meta.pkl','rb'))
shape=np.array([m[1] for m in meta]); mat=np.array([m[2] for m in meta]); trans=np.array([m[3] for m in meta],float)
keep=trans<0.85
box_v=np.array([[x,y,z] for x in(-.5,.5) for y in(-.5,.5) for z in(-.5,.5)])
def idx(x,y,z): return x*4+y*2+z
F=[]
for a,b,c,d in [(0,1,3,2),(4,6,7,5),(0,4,5,1),(2,3,7,6),(0,2,6,4),(1,5,7,3)]: F+= [(a,b,c),(a,c,d)]
box_f=np.array(F)
# wedge: bottom 4 corners + top at back (+z)
wv=np.array([[-.5,-.5,-.5],[.5,-.5,-.5],[.5,-.5,.5],[-.5,-.5,.5],[-.5,.5,.5],[.5,.5,.5]])
wf=np.array([(0,2,1),(0,3,2),(0,1,5),(0,5,4),(3,4,5),(3,5,2),(0,4,3),(1,2,5)])
def prism(n=10):
    ang=np.linspace(0,2*np.pi,n,endpoint=False); v=[]
    for x in(-.5,.5):
        for a in ang: v.append([x,.5*np.cos(a),.5*np.sin(a)])
    f=[]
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
        for j in range(n):
            a=i*n+j;b=i*n+(j+1)%n;c=(i+1)*n+(j+1)%n;d=(i+1)*n+j; f+=[(a,b,c),(a,c,d)]
    return np.array(v),np.array(f)
sv,sf=sphere()
def tris_for(sel,v,f):
    P=A[sel]; pos=P[:,0:3]; R=P[:,3:12].reshape(-1,3,3); S=P[:,12:15]
    local=v[None]*S[:,None,:]
    world=np.einsum('nij,nkj->nki',R,local)+pos[:,None,:]
    T=world[:,f]  # n,F,3,3
    col=np.repeat(P[:,15:18],len(f),0)
    return T.reshape(-1,3,3),col,np.repeat(mat[sel],len(f))
parts=[]
for sel,(v,f) in [((shape=='Block')&keep,(box_v,box_f)),((shape=='WedgePart')&keep,(wv,wf)),((shape=='Cylinder')&keep,(cv_,cf_)),((shape=='Ball')&keep,(sv,sf))]:
    parts.append(tris_for(sel,v,f))
T=np.concatenate([p[0] for p in parts]); COL=np.concatenate([p[1] for p in parts]); MAT=np.concatenate([p[2] for p in parts])
def subdiv(T,C,M,lim=40.0):
    outT=[];outC=[];outM=[]
    while len(T):
        e=np.max([np.linalg.norm(T[:,1]-T[:,0],axis=1),np.linalg.norm(T[:,2]-T[:,1],axis=1),np.linalg.norm(T[:,0]-T[:,2],axis=1)],0)
        small=e<=lim
        outT.append(T[small]);outC.append(C[small]);outM.append(M[small])
        B=T[~small];BC=C[~small];BM=M[~small]
        if not len(B): break
        a,b,c=B[:,0],B[:,1],B[:,2]; ab=(a+b)/2; bc=(b+c)/2; ca=(c+a)/2
        T=np.concatenate([np.stack(x,1) for x in [(a,ab,ca),(ab,b,bc),(ca,bc,c),(ab,bc,ca)]])
        C=np.tile(BC,(4,1)); M=np.tile(BM,4)
    return np.concatenate(outT),np.concatenate(outC),np.concatenate(outM)
SKY=np.array([0.62,0.74,0.88])
def shade(Tw):
    n=np.cross(Tw[:,1]-Tw[:,0],Tw[:,2]-Tw[:,0]); n/=np.linalg.norm(n,axis=1)[:,None]+1e-9
    L=np.array([0.35,0.8,0.45]); L/=np.linalg.norm(L)
    lam=np.clip(np.abs(n@L),0,1)
    c=COL*(0.45+0.6*lam[:,None])
    c[MAT=='Neon']=np.clip(COL[MAT=='Neon']*1.3,0,1)
    return c
C0=shade(T)
def raster(sx,sy,z,c,W,H):
    buf=np.concatenate([np.stack([sx,sy,z],-1).reshape(-1,9),c],1).astype(np.float32)
    out=subprocess.run(['/home/claude/tools/zr',str(W),str(H)],input=buf.tobytes(),capture_output=True).stdout
    return np.frombuffer(out[out.index(b'255\n')+4:],np.uint8).reshape(H,W,3)
def persp(eye,target,fov=70,W=1280,H=720,fog=2500):
    eye=np.array(eye,float); f=np.array(target,float)-eye; f/=np.linalg.norm(f)
    r=np.cross(f,[0,1,0]); r/=np.linalg.norm(r); u=np.cross(r,f)
    rel=T-eye; x=rel@r; y=rel@u; z=rel@f
    NEAR=0.5
    ok=(z>NEAR).all(1)
    X=np.stack([x,y,z],-1)
    cross=np.where((z>NEAR).any(1)&~ok)[0]
    extra=[];ecol=[]
    for i in cross:
        poly=[];P=X[i]
        for a in range(3):
            p,q=P[a],P[(a+1)%3]
            if p[2]>NEAR: poly.append(p)
            if (p[2]>NEAR)!=(q[2]>NEAR):
                t=(NEAR-p[2])/(q[2]-p[2]); poly.append(p+(q-p)*t)
        for k2 in range(1,len(poly)-1): extra.append([poly[0],poly[k2],poly[k2+1]]); ecol.append(C0[i])
    Xs=X[ok]; Cs=C0[ok]
    if extra: Xs=np.concatenate([Xs,np.array(extra)]); Cs=np.concatenate([Cs,np.array(ecol)])
    fl=(W/2)/np.tan(np.radians(fov/2))
    sx=W/2+Xs[:,:,0]/Xs[:,:,2]*fl; sy=H/2-Xs[:,:,1]/Xs[:,:,2]*fl
    inview=((sx>-W*4)&(sx<W*5)).any(1)&((sy>-H*4)&(sy<H*5)).any(1)
    sx=np.clip(sx,-1e5,1e5); sy=np.clip(sy,-1e5,1e5)
    zz=Xs[:,:,2][inview]; d=zz.mean(1)
    k=np.clip(d/fog,0,1)[:,None]**1.3
    c=np.clip(Cs[inview],0,1)*(1-k)+SKY*k
    img=raster(sx[inview],sy[inview],zz,c,W,H)
    # sky gradient for background
    bg=(img==np.array([209,214,221],np.uint8)).all(2)
    grad=np.linspace(0,1,H)[:,None,None]*np.array([0.25,0.2,0.1])
    sky=((SKY-grad)*255).clip(0,255).astype(np.uint8); sky=np.broadcast_to(sky,(H,W,3))
    img=img.copy(); img[bg]=sky[bg]
    return img
def top(W=1600,H=1600,box=None):
    xs=T[:,:,0]; zs=T[:,:,2]
    if box is None: box=(xs.min(),xs.max(),zs.min(),zs.max())
    x0,x1,z0,z1=box; s=min(W/(x1-x0),H/(z1-z0))
    sx=(xs-x0)*s; sy=(zs-z0)*s; z=-T[:,:,1]
    return raster(sx,sy,z,C0,W,H)
