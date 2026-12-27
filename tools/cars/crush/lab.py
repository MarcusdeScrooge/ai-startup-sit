# a crashed car exactly as the engine bends it: the lattice of bones, the field of Geometry.crushField, real skin weights
import sys; sys.path[:0]=['/home/claude/work']
import numpy as np,json,struct,cv2,holes,glbv,re
def raw(path):
    d=open(path,'rb').read(); n=struct.unpack('<I',d[12:16])[0]; return json.loads(d[20:20+n]),d[20+n+8:]
T={5126:'<f4',5125:'<u4',5123:'<u2',5121:'u1',5122:'<i2',5120:'i1'}; K={'SCALAR':1,'VEC2':2,'VEC3':3,'VEC4':4,'MAT4':16}
def acc(j,b,i):
    a=j['accessors'][i]; v=j['bufferViews'][a['bufferView']]; o=v.get('byteOffset',0)+a.get('byteOffset',0); t=T[a['componentType']]; k=K[a['type']]; s=v.get('byteStride') or np.dtype(t).itemsize*k
    r=np.ndarray((a['count'],k),t,b,o,(s,np.dtype(t).itemsize)).copy(); return r/{5121:255,5123:65535}.get(a['componentType'],1) if a.get('normalized') else r
def crush(rest,dents,W,H,roof=0):
    D=np.zeros_like(rest)
    for t in dents:
        q=rest-t['p']; al=q@t['n']; lat=(q*q).sum(1)-al*al; w=np.exp(-lat/t['r']**2)*np.exp(-np.maximum(al,0)/(t['r']*.9+t['depth']*.5)); w[(al<=-1)|(w<=.002)]=0; s=t['depth']*w
        D+=t['n']*s[:,None]; D[:,1]+=np.sin(al*2.3+rest[:,0]*1.7)*s*.2*np.clip((rest[:,1]-.4)/1.5,0,1); D[:,0]+=np.sin(al*1.9+rest[:,2]*1.3)*s*.07
    if roof>0: D[:,1]-=roof*1.7*np.clip((rest[:,1]-H*.62)/(H*.38),0,1)*(1-.25*abs(rest[:,0])/W)
    m=np.linalg.norm(D,axis=1); lim=np.where((abs(rest[:,2])<2.4)&(rest[:,1]<H*.7),1.15,4); k=np.where(m>lim,lim/np.maximum(m,1e-9),1); D*=k[:,None]; D[:,1]=np.maximum(D[:,1],.12-rest[:,1]); return D
def dent(dims,power,x,f,side=False,pole=False,fine=True):
    W,H,fr,re_=dims['width']/2,dims['height'],dims['front'],dims['rear']; depth=np.clip((power-6)/34,0,3.2)*(1.25 if pole else 1); r=1.5 if pole else np.clip(2.3+power/70,2.3,4.4)
    if fine: depth=min(depth*1.45,4.2); r=2.1 if pole else r*1.42
    else: depth=min(depth*1.2,3.8); r*=1.35
    if side: s=-1 if x<0 else 1; return dict(p=np.array([s*W,H*.42,f*(re_-fr)*.5]),n=np.array([-s,0,0.]),depth=depth*.8,r=r)
    n=np.array([-x*.25,0,1. if f>0 else -1.]); return dict(p=np.array([x*W*.85,H*.38,fr if f>0 else re_]),n=n/np.linalg.norm(n),depth=depth,r=r)
class Car:
    def __init__(s,name):
        s.name=name; p='/home/claude/work/cars/%s.glb'%name; s.parts,s.tex=holes.prep(p); s.j,s.b=raw(p); j,b=s.j,s.b
        P=np.concatenate([q['T'].reshape(-1,3) for q in s.parts]); lo,hi=P.min(0),P.max(0); s.dims=dict(width=hi[0]-lo[0],height=hi[1],front=lo[2],rear=hi[2])
        N=j['nodes']; J=j['skins'][0]['joints']; pos=np.array([N[k].get('translation',[0,0,0]) for k in J]); s.rest=pos; ib=acc(j,b,j['skins'][0]['inverseBindMatrices']).reshape(-1,4,4).transpose(0,2,1)
        s.bind=np.linalg.inv(ib)[:,:3,3]
        s.skin={}
        for nd in N:
            if 'mesh' in nd:
                for pr in j['meshes'][nd['mesh']]['primitives']:
                    a=pr['attributes']
                    if 'JOINTS_0' in a: I=acc(j,b,pr['indices']).reshape(-1,3).astype(int); s.skin.setdefault(nd['name'],[]).append((acc(j,b,a['POSITION'])[I],acc(j,b,a['JOINTS_0']).astype(int)[I],acc(j,b,a['WEIGHTS_0'])[I]))
    def bent(s,dents,roof=0,hide=(),noglass=()):
        R=s.bind; W,H=s.dims['width']/2,s.dims['height']; D=crush(R,dents,W,H,roof)
        xs,ys,zs=[np.unique(np.round(R[:,k],3)) for k in range(3)]; ix=[np.argmin(abs(R[:,k][:,None]-v[None]),1) for k,v in enumerate((xs,ys,zs))]; G=np.zeros((len(xs),len(ys),len(zs),3)); G[ix[0],ix[1],ix[2]]=D
        def g(c,ax): 
            v=(xs,ys,zs)[ax]; n=len(v); a=np.clip(np.arange(n)-1,0,n-1); e=np.clip(np.arange(n)+1,0,n-1); h=v[e]-v[a]; q=(np.take(G[...,c],e,ax)-np.take(G[...,c],a,ax)); sh=[1,1,1]; sh[ax]=n; return q/np.where(abs(h)<1e-6,1,h).reshape(sh)
        w=.5*np.stack([g(2,1)-g(1,2),g(0,2)-g(2,0),g(1,0)-g(0,1)],-1)[ix[0],ix[1],ix[2]]; m=np.linalg.norm(w,axis=1); w=w*np.where(m>.55,.55/np.maximum(m,1e-9),1)[:,None]
        th=np.linalg.norm(w,axis=1)[:,None,None]; k=w/np.maximum(np.linalg.norm(w,axis=1,keepdims=True),1e-9); Q=np.zeros((len(w),3,3)); Q[:,0,1]=-k[:,2];Q[:,0,2]=k[:,1];Q[:,1,0]=k[:,2];Q[:,1,2]=-k[:,0];Q[:,2,0]=-k[:,1];Q[:,2,1]=k[:,0]; Rm=np.eye(3)[None]+np.sin(th)*Q+(1-np.cos(th))*(Q@Q)
        out=[]; seen={}
        for p in s.parts:
            n=p['name']; 
            if any(n.startswith(h) for h in hide) or n in noglass: continue
            q=dict(p); L=s.skin.get(n)
            if L:
                i=seen.get(n,0); seen[n]=i+1; V,Jn,Wt=L[min(i,len(L)-1)]
                if len(V)==len(p['T']):
                    c=R[Jn]; v=V[:,:,None,:]-c; v2=np.einsum('abcij,abcj->abci',Rm[Jn],v)+c+D[Jn]; q['T']=(v2*Wt[...,None]).sum(2)/np.maximum(Wt.sum(2),1e-6)[...,None]
                    e=np.cross(q['T'][:,1]-q['T'][:,0],q['T'][:,2]-q['T'][:,0]); q['N']=np.repeat((e/np.maximum(np.linalg.norm(e,axis=1,keepdims=True),1e-9))[:,None],3,1)
            out.append(q)
        return out
if __name__=='__main__':
    names=sys.argv[2:]; rows=[]
    for n in names:
        c=Car(n); print(n,c.dims,len(c.rest),'skinned',len(c.skin),'of',len(c.parts))
        cases=[('front 110',[dent(c.dims,110,-.4,1)],0,('QBF',)),('side 120',[dent(c.dims,120,-1,.1,True)],0,()),('rear 100',[dent(c.dims,100,.3,-1)],0,()),('roof',[dent(c.dims,50,1,.1,True)],.7,())]
        for t,d,roof,hide in cases:
            P=c.bent(d,roof,hide); yaw={'front 110':150,'side 120':110,'rear 100':-30,'roof':215}[t]; ims=[]
            for mode in (0,1,2):
                im=holes.view(P,c.tex,yaw,14,460,300,mode); ims.append(im.copy())
            pink=int((ims[1]==[255,0,255]).all(2).sum()); cv2.putText(ims[0],f'{n} {t}: not drawn {pink}',(6,16),0,.45,(0,0,255),1,cv2.LINE_AA); rows.append(np.hstack(ims))
    cv2.imwrite(sys.argv[1],np.vstack([np.hstack(rows[i:i+2]) for i in range(0,len(rows)-1,2)]))
