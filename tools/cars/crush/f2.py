# R81: a new way a body gives in. The end is pressed flat against what it met, the bonnet rises in a fold, the wings go out a
# little, the wheels move back with the body, the cabin keeps its shape. Same formulas as Geometry.crushField (to be ported 1:1).
import sys; sys.path[:0]=['/home/claude/work','/home/claude/work/crash80']
import numpy as np,cv2,holes,lab,fit,eng
sm=lambda x:np.clip(x,0,1)**2*(3-2*np.clip(x,0,1))
def depth(power,most=2.75): return most*(1-np.exp(-max(0,power-8)/60))
def hash3(i): return np.modf(np.sin(i*12.9898+4.1)*43758.5453)[0]
def crush(R,dents,dm,roof=0):
    W,H,F,B=dm['width']/2,dm['height'],dm['front'],dm['rear']; D=np.zeros_like(R); x,y,z=R[:,0],R[:,1],R[:,2]
    ids=np.arange(len(R)); jit=np.stack([hash3(ids*3+k) for k in (0,1,2)],1) # the same small disorder for the same node
    for t in dents:
        d=t['depth']; k=t['kind']
        if k in('nose','tail'):
            f=-1 if k=='nose' else 1; end=F if k=='nose' else B
            s=np.maximum(0,(z-end)*-f)                      # behind the face that was hit
            L=t.get('L') or (5.9 if k=='nose' else 5.2)
            g=np.clip(1-s/L,0,1)**1.2
            u=x/W-t['x']
            if t.get('pole'): w=np.exp(-(u*W/1.35)**2)+.30*np.exp(-(u*W/3.1)**2)
            else: w=1-sm((np.abs(u)-t.get('half',.9))/.9)*.86
            hy=1-.22*sm((y-.62*H)/(.3*H))-.10*sm((.2*H-y)/(.2*H))
            m=d*w*g*hy
            top=sm((y-.40*H)/(.22*H)); q=np.sin(np.pi*np.clip(s/(L*.92),0,1))
            D[:,2]+=-f*m
            D[:,1]+=d*w*q*top*.36*(1-.45*(x/W)**2)
            D[:,0]+=np.sign(x)*d*w*q*.085*sm((np.abs(x)/W-.5)/.4)*(1-.5*top)
            D+=(jit-.0)*np.array([.10,.13,.10])*(d*w*np.clip(g*2,0,1)*(s<L))[:,None]
        else: # side
            sd=-1 if t['x']<0 else 1; r=t.get('r',3.3)
            w=np.exp(-((z-t['z'])/r)**2); a=np.clip((sd*x/W+.35)/1.35,0,1)**1.3
            wy=.72+.28*np.exp(-((y-.42*H)/(.3*H))**2)-.55*sm((y-.66*H)/(.3*H))
            m=d*w*a*wy; D[:,0]-=sd*m; D[:,1]+=.16*m*sm((y-.5*H)/(.4*H))
            D+=jit*np.array([.05,.09,.12])*m[:,None]
    if roof>0:
        top=np.clip((y-H*.60)/(H*.40),0,1); D[:,1]-=roof*1.55*top*(1-.22*np.abs(x)/W); D[:,0]+=jit[:,0]*.25*roof*top; D[:,1]+=jit[:,1]*.22*roof*top
    # the cell the people sit in keeps its shape
    m=np.linalg.norm(D,axis=1); lim=np.where((np.abs(z)<2.6)&(y<H*.7),1.05,3.3); D*=np.where(m>lim,lim/np.maximum(m,1e-9),1)[:,None]
    D[:,1]=np.maximum(D[:,1],.10-y); return D
class Car(lab.Car):
    def field(s,dents,roof):
        R=s.bind; D=crush(R,dents,s.dims,roof); ax=[np.unique(np.round(R[:,k],3)) for k in range(3)]; ix=[np.argmin(np.abs(R[:,k][:,None]-v[None]),1) for k,v in enumerate(ax)]
        F=np.zeros((*[len(a) for a in ax],3)); F[ix[0],ix[1],ix[2]]=D; s.ax,s.F,s.ix,s.D=ax,F,ix,D
        def at(P):
            P=np.atleast_2d(P); o=[]
            for k,a in enumerate(ax): i=np.clip(np.searchsorted(a,P[:,k])-1,0,len(a)-2); o.append((i,np.clip((P[:,k]-a[i])/(a[i+1]-a[i]),0,1)))
            d=np.zeros((len(P),3))
            for a in(0,1):
                for b in(0,1):
                    for e in(0,1): d+=F[o[0][0]+a,o[1][0]+b,o[2][0]+e]*((o[0][1] if a else 1-o[0][1])*(o[1][1] if b else 1-o[1][1])*(o[2][1] if e else 1-o[2][1]))[:,None]
            return d
        return at
    def rot(s):
        G=s.F; ax=s.ax
        def g(c,a):
            v=ax[a]; n=len(v); p=np.clip(np.arange(n)-1,0,n-1); e=np.clip(np.arange(n)+1,0,n-1); h=v[e]-v[p]; sh=[1,1,1]; sh[a]=n; return (np.take(G[...,c],e,a)-np.take(G[...,c],p,a))/h.reshape(sh)
        w=.5*np.stack([g(2,1)-g(1,2),g(0,2)-g(2,0),g(1,0)-g(0,1)],-1)[s.ix[0],s.ix[1],s.ix[2]]; m=np.linalg.norm(w,axis=1); w=w*np.where(m>.55,.55/np.maximum(m,1e-9),1)[:,None]
        th=np.linalg.norm(w,axis=1)[:,None,None]; k=w/np.maximum(np.linalg.norm(w,axis=1,keepdims=True),1e-9); Q=np.zeros((len(w),3,3)); Q[:,0,1]=-k[:,2];Q[:,0,2]=k[:,1];Q[:,1,0]=k[:,2];Q[:,1,2]=-k[:,0];Q[:,2,0]=-k[:,1];Q[:,2,1]=k[:,0]
        return np.eye(3)+np.sin(th)*Q+(1-np.cos(th))*(Q@Q)
    def wreck(s,dents,roof=0,hide=(),own=None,wheels=True):
        at=s.field(dents,roof); Rm=s.rot(); R=s.bind; out=[]; seen={}; D=fit.doors(s.name); F={}
        if D: F={k:fit.fit(lambda p:at(p)[0],D[k]) for k in D}
        hub={}
        for p in s.parts:
            if p['name'][0]=='W': c=p['name'][1:3]; hub.setdefault(c,[]).append(p['T'].reshape(-1,3))
        hub={c:(np.concatenate(v).min(0)+np.concatenate(v).max(0))/2 for c,v in hub.items()}
        for p in s.parts:
            n=p['name']
            if any(n.startswith(h) for h in hide): continue
            q=dict(p); L=s.skin.get(n)
            if n[0]=='W' and wheels:
                d=at(hub[n[1:3]])[0]; q['T']=p['T']+np.array([d[0]*.8,0,np.clip(d[2],-1.5,1.5)])
            elif n[0]=='O' and n[1] in F:
                Rr,c1,c0,sz,sy=F[n[1]]; q['T']=((p['T']-c0)*np.array([1,sy,sz]))@Rr.T+c1; q['N']=p['N']@Rr.T
            elif L:
                i=seen.get(n,0); seen[n]=i+1; V,Jn,Wt=L[min(i,len(L)-1)]
                if len(V)==len(p['T']):
                    c=R[Jn]; v=V[:,:,None,:]-c; v2=np.einsum('abcij,abcj->abci',Rm[Jn],v)+c+s.D[Jn]; q['T']=(v2*Wt[...,None]).sum(2)/np.maximum(Wt.sum(2),1e-6)[...,None]
                    e=np.cross(q['T'][:,1]-q['T'][:,0],q['T'][:,2]-q['T'][:,0]); q['N']=np.repeat((e/np.maximum(np.linalg.norm(e,axis=1,keepdims=True),1e-9))[:,None],3,1)
            out.append(q)
        return out
def nose(power,x=0,half=.9,**k): return dict(kind='nose',depth=depth(power)*(1.12 if k.get('pole') else 1),x=x,half=half,**k)
def tail(power,x=0,half=.9,**k): return dict(kind='tail',depth=depth(power,2.5),x=x,half=half,**k)
def side(power,sd,z,**k): return dict(kind='side',depth=depth(power,1.35),x=sd,z=z,**k)
CASES=[('nose 60',[nose(60)],0,(205,)),('nose 160',[nose(160)],0,(150,)),('corner 120',[nose(120,-.75,.35)],0,(212,)),('pole 90',[nose(90,.1,pole=True)],0,(195,)),('side 120',[side(120,-1,-.6)],0,(245,)),('tail 140',[tail(140)],0,(-30,)),('roof',[side(50,1,.5)],.75,(215,))]
def sheet(names,out,W=430,H=290,draw='both',cases=CASES,pitch=14):
    rows=[]
    for n in names:
        c=Car(n); ims=[]
        for t,d,roof,yaws in cases:
            P=c.wreck(d,roof); Q=fit.both(P) if draw=='both' else eng.engine(n,P)
            im=holes.view(Q,c.tex,yaws[0],pitch,W,H,0).copy(); m=(holes.view(eng.engine(n,P),c.tex,yaws[0],pitch,W,H,1)==[255,0,255]).all(2)
            if draw!='both': im[m]=(255,0,255)
            cv2.putText(im,f'{n} {t}  {int(m.sum())}',(6,14),0,.42,(0,0,255),1,cv2.LINE_AA); ims.append(im)
        rows.append(np.hstack(ims))
    cv2.imwrite(out,np.vstack(rows))
if __name__=='__main__': sheet(sys.argv[2:],sys.argv[1])
