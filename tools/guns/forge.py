import sys; sys.path.insert(0,__import__('os').path.dirname(__import__('os').path.abspath(__file__))); sys.path.insert(0,'/home/claude/tools')
import gv,numpy as np,cv2,json,zrender
from scipy.sparse import coo_matrix
from scipy.sparse.csgraph import connected_components
S='/home/claude/gsrc/'; G='/home/claude/guns/gun_'
X,Y,Z=np.eye(3)
# src, forward, up, length in studs
GUN={
 'pistol':(G+'glock2.glb',-Z,Y,1.12),'makarov':(G+'makarov.glb',-Z,Y,.98),'m1911':(G+'m1911b.glb',-Z,Y,1.22),'snub':(S+'w_python.glb',Z,Y,1.42),
 'taser':(G+'taser.glb',-Z,Y,.95),'smg':(G+'mp5.glb',-Z,Y,2.45),'thompson':(G+'thompson.glb',-Z,Y,2.85),'shotgun':(G+'remington.glb',-Z,Y,3.45),
 'saiga':(G+'saiga_lp.glb',-Z,Y,3.3),'rifle':(G+'m4.glb',-Z,Y,2.95),'ak':(G+'ak.glb',-Z,Y,3.2),'tigr':(G+'svd.glb',-Z,Y,4.1),
 'polar':(S+'w_awm.glb',-X,Y,4.1),'belt':(S+'w_pkm2.glb',X,Y,4.0),'six':(S+'w_mgl2.glb',Z,Y,2.75),'rocket':(S+'w_rpg.glb',Z,Y,3.35),'grenade':(S+'w_f1.glb',X,Y,.42),
}
def comps(T):
    v=T.reshape(-1,3); q=np.round(v/ (np.ptp(v,0).max()*2e-5)).astype(np.int64)
    _,inv=np.unique(q,axis=0,return_inverse=True); inv=inv.ravel(); f=inv.reshape(-1,3); n=inv.max()+1
    A=coo_matrix((np.ones(len(f)*2),(np.r_[f[:,0],f[:,1]],np.r_[f[:,1],f[:,2]])),shape=(n,n))
    return connected_components(A,directed=False)[1][f[:,0]]
def oriented(name):
    src,fw,up,L=GUN[name]; T,C,N=gv.load(src)
    keep=np.ones(len(T),bool); part=np.empty(len(T),object); i=0
    for names,n,m in N:
        part[i:i+n]=names[-1]+'|'+str(m)
        if names[-1]=='REF': keep[i:i+n]=False
        i+=n
    T,C,part=T[keep],C[keep],part[keep]
    R=np.stack([np.cross(up,-fw),up,-fw]) # x right, y up, z back
    T=T@R.T
    ok=np.ones(len(T),bool)
    lo,hi=T.reshape(-1,3).min(0),T.reshape(-1,3).max(0)
    T=(T-(lo+hi)/2)*L/(hi-lo)[2 if name not in('grenade','molotov') else 1]
    return T,C,part
def side(T,C,path,title='',scale=None,hl=None):
    W,H=1500,760
    lo,hi=T.reshape(-1,3).min(0),T.reshape(-1,3).max(0)
    s=scale or min((W-60)/(hi[2]-lo[2]),(H-60)/(hi[1]-lo[1]))
    # own painter: seen from the right side (+X), forward is left
    order=np.argsort(T[:,:,0].mean(1)); im=np.full((H,W,3),(214,218,222),np.uint8)
    n=np.cross(T[:,1]-T[:,0],T[:,2]-T[:,0]); l=np.linalg.norm(n,axis=1)+1e-12; n/=l[:,None]
    sh=.45+.55*np.clip(np.abs(n@np.array([.75,.6,-.25])),0,1)
    z0,y1=(lo[2]+hi[2])/2,(lo[1]+hi[1])/2
    P=np.stack([W/2+(T[:,:,2]-z0)*s,H/2-(T[:,:,1]-y1)*s],-1).astype(np.int32)
    col=np.clip(C*1.7+.1,0,1)*sh[:,None]*255
    for i in order: cv2.fillConvexPoly(im,P[i],tuple(float(x) for x in col[i][::-1]))
    st=.1 if hi[2]-lo[2]<1.8 else .2
    for z in np.arange(np.ceil(lo[2]/st)*st,hi[2]+.001,st):
        x=int(W/2+(z-z0)*s); cv2.line(im,(x,0),(x,H),(0,140,255),1); cv2.putText(im,f'{z:.1f}',(x+2,12),0,.4,(200,0,0),1)
    for y in np.arange(np.ceil(lo[1]/st)*st,hi[1]+.001,st):
        q=int(H/2-(y-y1)*s); cv2.line(im,(0,q),(W,q),(0,140,255),1); cv2.putText(im,f'{y:.1f}',(2,q-2),0,.4,(0,0,200),1)
    cv2.putText(im,title,(10,H-10),0,.7,(0,0,0),2); return im
if __name__=='__main__':
    ims=[]
    for n in sys.argv[2:]:
        T,C,part=oriented(n); c=comps(T); ims.append(cv2.resize(side(T,C,None,f'{n} {len(T)} comps {c.max()+1}'),(1000,507),interpolation=cv2.INTER_AREA))
    if len(ims)%2: ims.append(np.zeros_like(ims[0]))
    cv2.imwrite(sys.argv[1],np.vstack([np.hstack(ims[i:i+2]) for i in range(0,len(ims),2)]))
