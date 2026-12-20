"""Python twin of the in-game crush field (Geometry.crushField) for offline previews."""
import numpy as np
def dent_from_hit(power,x,f,side,kind,dims):
    W,front,rear,H=dims['W'],dims['front'],dims['rear'],dims['H']
    pole=kind=='pole'
    depth=np.clip((power-8)/42,0,3.2)*(1.25 if pole else 1)
    r=1.5 if pole else np.clip(2.3+power/70,2.3,4.4)
    if side:
        s=-1 if x<0 else 1
        p=np.array([s*W,H*.42,f*(rear-front)*.5]); n=np.array([-s,0,0.]); depth*=.8
    elif f>0:
        p=np.array([x*W*.85,H*.38,front]); n=np.array([-x*.25,0,1.]); n/=np.linalg.norm(n)
    else:
        p=np.array([x*W*.85,H*.38,rear]); n=np.array([-x*.25,0,-1.]); n/=np.linalg.norm(n)
    return dict(p=p,n=n,depth=depth,r=r)
def field(rest,dents,dims,roof=0.0):
    W,H=dims['W'],dims['H']
    disp=np.zeros_like(rest)
    for d in dents:
        q=rest-d['p']; along=q@d['n']; lat2=(q*q).sum(1)-along**2
        reach=d['r']*.9+d['depth']*.5
        w=np.exp(-lat2/(d['r']**2))*np.exp(-np.maximum(along,0)/reach)*(along>-1.0)
        push=d['n'][None,:]*(d['depth']*w)[:,None]
        # sheet metal folds: a crease up/down that grows with the push
        crease=np.sin(along*2.3+rest[:,0]*1.7)*d['depth']*w*.22
        push[:,1]+=crease*np.clip((rest[:,1]-.4)/1.5,0,1)
        disp+=push
    if roof>0:
        top=np.clip((rest[:,1]-H*.62)/(H*.38),0,1)
        disp[:,1]-=roof*1.7*top*(1-.25*np.abs(rest[:,0])/W)
    m=np.linalg.norm(disp,axis=1)
    cabin=(np.abs(rest[:,2])<2.4)&(rest[:,1]<H*.7)
    lim=np.where(cabin,1.0,3.4)
    k=np.minimum(1,lim/np.maximum(m,1e-6))
    disp*=k[:,None]
    disp[:,1]=np.maximum(disp[:,1],-rest[:,1]+.12)
    return disp
def rotations(disp,shape,spacing,limit=.55):
    """Per-joint small rotation vector from the curl of the displacement field on the lattice."""
    D=disp.reshape(*shape,3)
    g=[np.gradient(D[...,k],*spacing,axis=(0,1,2)) for k in range(3)]  # g[k][a] = d disp_k / d axis_a
    wx=g[2][1]-g[1][2]; wy=g[0][2]-g[2][0]; wz=g[1][0]-g[0][1]
    w=.5*np.stack([wx,wy,wz],-1).reshape(-1,3)
    m=np.linalg.norm(w,axis=1); k=np.minimum(1,limit/np.maximum(m,1e-9)); return w*k[:,None]
def rodrigues(w):
    th=np.linalg.norm(w,axis=1)[:,None,None]; k=w/np.maximum(np.linalg.norm(w,axis=1,keepdims=True),1e-9)
    K=np.zeros((len(w),3,3)); K[:,0,1]=-k[:,2];K[:,0,2]=k[:,1];K[:,1,0]=k[:,2];K[:,1,2]=-k[:,0];K[:,2,0]=-k[:,1];K[:,2,1]=k[:,0]
    I=np.eye(3)[None]; return I+np.sin(th)*K+(1-np.cos(th))*(K@K)
