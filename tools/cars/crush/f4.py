# R103: the ends of a car come apart like real ones: the bonnet folds and springs open, bumpers hang by one side and fall, the boot pops.
# What module Panels does in Lua. python3 f4.py out.png name ...
import sys; sys.path[:0]=['/home/claude/work','/home/claude/work/crash80','/home/claude/work/crash81',__import__('os').path.dirname(__import__('os').path.abspath(__file__))]
import numpy as np,cv2,holes,eng,f3
def rot(ax,a):
    c,s=np.cos(a),np.sin(a); return {'x':np.array([[1,0,0],[0,c,-s],[0,s,c]]),'y':np.array([[c,0,s],[0,1,0],[-s,0,c]]),'z':np.array([[c,-s,0],[s,c,0],[0,0,1.]])}[ax]
class Car(f3.Car):
    def box(s,code):
        P=[p['T'].reshape(-1,3) for p in s.parts if p['name'].startswith('Q'+code)]
        if not P: return None
        P=np.concatenate(P); return P.min(0),P.max(0)
    def bones(s,name,i,f): # skin one piece by its joints: f(rest)->(R,shift)
        V,Jn,Wt=s.skin[name][min(i,len(s.skin[name])-1)]; c=s.bind[Jn]; u=np.unique(Jn); M=np.zeros((s.bind.shape[0],3,3)); D=np.zeros((s.bind.shape[0],3))
        for k in u: M[k],D[k]=f(s.bind[k])
        v=V[:,:,None,:]-c; v2=np.einsum('abcij,abcj->abci',M[Jn],v)+c+D[Jn]; return (v2*Wt[...,None]).sum(2)/np.maximum(Wt.sum(2),1e-6)[...,None]
    def split(s,dents,state,roof=0,rnd=0):
        P=s.wreck(dents,roof); at=s.field(dents,roof); W,H,F,B=s.dims['width']/2,s.dims['height'],s.dims['front'],s.dims['rear']; out=[]; cnt={}
        dn=max([t['depth'] for t in dents if t['kind']=='nose'] or [0]); dt=max([t['depth'] for t in dents if t['kind']=='tail'] or [0])
        tx=next((t['x'] for t in dents if t['kind']!='side'),0); sg=-1 if tx<0 else 1
        H_={}
        for code,(st,a) in state.items():
            b=s.box(code)
            if b is None: continue
            lo,hi=b
            if code=='HD':
                L=hi[2]-lo[2]; piv=np.array([0,hi[1]-.05,hi[2]-.1]); q=at(np.array([[0,hi[1]-.1,hi[2]]]))[0]; sh=min(dn*.8,L*.30); ph=np.arccos(1-sh/L); zc=lo[2]+L*.46
                R0=rot('x',a)@rot('z',.03*sg)@rot('y',-.035*sg)
                def fold(c,ph=ph,zc=zc,piv=piv):
                    Rr,Rf=rot('x',ph),rot('x',-ph); 
                    if c[2]>=zc: T=Rr@(c-piv)+piv; return Rr,T-c
                    k=np.array([piv[0],piv[1],zc]); kk=Rr@(k-piv)+piv; T=Rf@(c-k)+kk; return Rf,T-c
                H_[code]=(st,R0,piv,q,fold)
            elif code in('BF','BR'):
                f=-1 if code=='BF' else 1; piv=np.array([-sg*W*.8,(lo[1]+hi[1])/2,(lo[2]+hi[2])/2-f*.3]); q=at(piv[None])[0]; drop=max(0,lo[1]+q[1]-.08); ang=min(a,np.arcsin(min(.5,drop/(W*1.7))))
                R0=rot('y',f*sg*a*.75)@rot('z',-sg*ang)
                H_[code]=(st,R0,piv,np.zeros(3),None)
            else:
                piv=np.array([0,hi[1]-.05,lo[2]+.1]); q=at(np.array([[0,hi[1]-.1,lo[2]]]))[0]; R0=rot('x',-a)@rot('z',.03*sg)
                H_[code]=(st,R0,piv,q,lambda c:(np.eye(3),.25*at(c[None])[0]))
        for p in P:
            n=p['name']; i=cnt.get(n,0); cnt[n]=i+1; code=n[1:3] if n[0]=='Q' else 'HD' if n[:2]=='HI' else None
            if code in H_:
                st,R0,piv,q,f=H_[code]
                if st=='off': continue
                if n[:2]=='HI' : 
                    if st!='fold0': continue
                p=dict(p)
                if f and n in s.skin: p['T']=s.bones(n,i,f)
                p['T']=(p['T']-piv)@R0.T+piv+q; e=np.cross(p['T'][:,1]-p['T'][:,0],p['T'][:,2]-p['T'][:,0]); p['N']=np.repeat((e/np.maximum(np.linalg.norm(e,axis=1,keepdims=True),1e-9))[:,None],3,1)
            out.append(p)
        if 'BF' in state or 'HD' in state: out+=s.nosekit(at,dn)
        if 'BR' in state or 'TK' in state: out+=s.tailkit(at,dt)
        return out
    def slab(s,c,size,col,R=None):
        x,y,z=np.array(size)/2; V=np.array([[a,b,d] for a in(-x,x) for b in(-y,y) for d in(-z,z)]); F=[(0,1,3),(0,3,2),(4,6,7),(4,7,5),(0,4,5),(0,5,1),(2,3,7),(2,7,6),(0,2,6),(0,6,4),(1,5,7),(1,7,3)]
        V=(V@(np.eye(3) if R is None else R).T)+np.array(c); T=V[np.array(F)]; e=np.cross(T[:,1]-T[:,0],T[:,2]-T[:,0]); N=np.repeat((e/np.linalg.norm(e,axis=1,keepdims=True))[:,None],3,1)
        return dict(name='KIT',cat='K',T=T,N=N,U=np.zeros((len(T),3,2)),c=[int(col[i:i+2],16)/255 for i in(0,2,4)]+[1],tex=-1)
    def nosekit(s,at,dn):
        W,H,F=s.dims['width']/2,s.dims['height'],s.dims['front']; o=[]; b=s.box('HD'); hy=min(b[1][1],H*.72) if b else H*.55; zr=(b[1][2] if b else F+4.6)
        def g(x,y,z): p=np.array([x,y,z],float); return p+at(p[None])[0]
        top=min(hy*.92,3.4) # radiators keep to the height of a car, however tall the van
        for sd in(-1,1):
            a,b_=g(sd*W*.70,top*.38,F+1.05),g(0,top*.38,F+.85); m=(a+b_)/2; d=a-b_; l=np.linalg.norm(d); R=rot('y',-np.arctan2(d[2],d[0])); o.append(s.slab(m,(l+.1,.36,.26),'9AA0A6',R)); o.append(s.slab(g(sd*W*.52,top*.38,F+1.5),(.34,.34,1.0),'6B7076'))
        for k in range(2):
            sd=-1 if k==0 else 1; c=g(sd*W*.27,top*.62,F+1.35); R=rot('y',sd*.12*min(1,dn))@rot('x',-.18*min(1,dn)); o.append(s.slab(c,(W*.53,top*.42,.14),'1E2226',R))
            for i in range(5): o.append(s.slab(c+R@np.array([0,(i-2)*top*.082,-.09]),(W*.50,.05,.05),'8D949B',R))
        o.append(s.slab(g(0,top*.86,F+1.25),(W*1.24,.14,.26),'34383E'))
        # the bay: a wall behind the radiators, one before the cabin, two sides, a floor
        K='16181B'; z0=F+1.62
        c0=g(0,top*.56,z0); o.append(s.slab(c0,(W*1.52,top*.62,.1),K))
        c1=g(0,hy*.5,zr-.35); o.append(s.slab(c1,(W*1.62,hy*.86,.1),K))
        for sd in(-1,1):
            for u in range(2):
                za,zb=z0+(zr-.35-z0)*u/2,z0+(zr-.35-z0)*(u+1)/2; a,b_=g(sd*W*.70,hy*.47,za),g(sd*W*.74,hy*.47,zb); d=b_-a; l=np.linalg.norm(d); o.append(s.slab((a+b_)/2,(.1,hy*.80,l+.14),K,rot('y',np.arctan2(d[0],d[2]))))
        a,b_=g(0,hy*.13,z0),g(0,hy*.13,zr-.35); d=b_-a; o.append(s.slab((a+b_)/2,(W*1.46,.1,np.linalg.norm(d)),K,rot('x',-np.arctan2(d[1],d[2]))))
        return o
    def tailkit(s,at,dt):
        W,H,B=s.dims['width']/2,s.dims['height'],s.dims['rear']; o=[]; b=s.box('TK'); r=s.box('BR'); ty=min((b[1][1] if b is not None else H*.6),H*.66); zf=max(b[0][2] if b is not None else B-3.6,B-5)
        def g(x,y,z): p=np.array([x,y,z],float); return p+at(p[None])[0]
        for sd in(-1,1):
            a,b_=g(sd*W*.70,H*.26,B-1.0),g(0,H*.26,B-.85); m=(a+b_)/2; d=a-b_; l=np.linalg.norm(d); o.append(s.slab(m,(l+.1,.36,.26),'9AA0A6',rot('y',-np.arctan2(d[2],d[0])))); o.append(s.slab(g(sd*W*.52,H*.26,B-1.5),(.34,.34,.9),'6B7076'))
        K='1A1B1E'; z1=B-1.32
        o.append(s.slab(g(0,H*.32,z1),(W*1.62,H*.40,.1),K)); o.append(s.slab(g(0,ty*.56,zf+.3),(W*1.56,ty*.78,.1),K))
        for sd in(-1,1):
            a,b_=g(sd*W*.74,ty*.52,zf+.3),g(sd*W*.70,ty*.52,z1); d=b_-a; l=np.linalg.norm(d); o.append(s.slab((a+b_)/2,(.1,ty*.76,l+.1),K,rot('y',np.arctan2(d[0],d[2]))))
        a,b_=g(0,H*.30,zf+.3),g(0,H*.28,z1); d=b_-a; o.append(s.slab((a+b_)/2,(W*1.44,.1,np.linalg.norm(d)),K,rot('x',-np.arctan2(d[1],d[2]))))
        return o
if __name__=='__main__':
    N,T=f3.nose,f3.tail
    C=[('nose 45',[N(45)],dict(HD=('fold',.10),BF=('hang',.22)),0,205,16),('nose 75',[N(75)],dict(HD=('fold',.42),BF=('off',0)),0,205,18),('corner 90',[N(90,-.65,.35)],dict(HD=('fold',.62),BF=('hang',.3)),0,212,16),('nose 130',[N(130)],dict(HD=('off',0),BF=('off',0)),0,200,22),
       ('tail 60',[T(60)],dict(TK=('open',.30),BR=('hang',.24)),0,25,16),('tail 110',[T(110)],dict(TK=('open',.75),BR=('off',0)),0,22,18)]
    rows=[]
    for n in sys.argv[2:]:
        c=Car(n); ims=[]
        for t,d,st,roof,yaw,pitch in C:
            im=holes.view(eng.engine(n,c.split(d,st,roof)),c.tex,yaw,pitch,460,300,2).copy(); cv2.putText(im,f'{n} {t}',(6,14),0,.42,(0,0,255),1,cv2.LINE_AA); ims.append(im)
        rows.append(np.hstack(ims))
    cv2.imwrite(sys.argv[1],np.vstack(rows))
