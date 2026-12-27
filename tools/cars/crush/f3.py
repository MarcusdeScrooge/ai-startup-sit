# R81 final shape: like f2, but blows on the same end do not add up without limit, the lining behind the paint retreats a little
# more than the paint, doors keep their size. This is what module Dents does in Lua (compared number by number: same.py).
import sys; sys.path[:0]=['/home/claude/work','/home/claude/work/crash80','/home/claude/work/crash81']
import numpy as np,cv2,holes,lab,fit,eng,f2
sm=f2.sm; hash3=f2.hash3
def depth(power,most=2.75): return most*(1-np.exp(-max(0,power-6)/46))
def crush(R,dents,dm,roof=0,deep=0,block=False): # block: boxes behind the paint with few corners move back as one piece
    W,H,F,B=dm['width']/2,dm['height'],dm['front'],dm['rear']; x,y,z=R[:,0],R[:,1],R[:,2]; n=len(R); D=np.zeros_like(R)
    ids=np.arange(n); jit=np.stack([hash3(ids*3+k) for k in (0,1,2)],1)
    e={k:np.zeros(n) for k in ('nose','tail','L','R')}
    def join(a,b): return np.maximum(a,b)+.3*np.minimum(a,b)
    for t in dents:
        d=t['depth']
        if t['kind'] in('nose','tail'):
            u=(x/W-t['x'])*W
            w=np.exp(-(u/1.35)**2)+.30*np.exp(-(u/3.1)**2) if t.get('pole') else 1-sm((np.abs(u)/W-t['half'])/.9)*.86
            e[t['kind']]=join(e[t['kind']],d*w)
        else:
            k='L' if t['x']<0 else 'R'; e[k]=join(e[k],d*np.exp(-((z-t['z'])/(4.0 if block else 2.5))**2))
    if block:
        for k in ('nose','tail'): e[k]=np.full(n,e[k].max())
    for k,f,end,L in (('nose',-1,F,5.9),('tail',1,B,6.0)):
        a=np.minimum(e[k],3.3); s=np.maximum(0,(z-end)*-f); g=np.clip(1-s/L,0,1)**1.2
        hy=1-.22*sm((y-.62*H)/(.3*H))-.10*sm((.2*H-y)/(.2*H)); top=sm((y-.40*H)/(.22*H)); q=np.sin(np.pi*np.clip(s/(L*.92),0,1))
        D[:,2]+=-f*(a*g*hy+deep*np.clip(a,0,1)*g)
        bend=np.clip(sum(-t['x']*t['depth']*(.34 if k=='nose' else .30) for t in dents if t['kind']==k),-(.75 if k=='nose' else .65),.75 if k=='nose' else .65); D[:,0]+=bend*g; tilt=np.clip(sum(t['depth']*(-t['x']*.5 if t['x'] else (.16 if int(t['depth']*97)%2 else -.16)) for t in dents if t['kind']==k),-.6,.6); D[:,1]+=tilt*x/W*g
        D[:,1]+=a*q**1.5*top*.66*(1-.45*(x/W)**2)-a*g*(1-top)*.20-deep*np.clip(a,0,1)*top*(q+g)*.8
        D[:,0]+=np.sign(x)*a*q*.20*sm((np.abs(x)/W-.5)/.4)*(1-.5*top)
        m=a*np.clip(g*2,0,1)*(s<L); D+=jit*np.array([.17,.22,.24])*m[:,None]; D[:,1]+=jit[:,0]*top*q*.20*m
    for k,sd in (('L',-1),('R',1)):
        a=np.minimum(e[k],2.4); i=np.clip((sd*x/W+.35)/1.35,0,1)**1.3; wy=.72+.28*np.exp(-((y-.42*H)/(.3*H))**2)-.55*sm((y-.66*H)/(.3*H))
        m=a*i*wy; D[:,0]-=sd*(m+deep*np.clip(a,0,1)*i); D[:,1]+=.16*m*sm((y-.5*H)/(.4*H)); D+=jit*np.array([.05,.09,.12])*m[:,None]
    if roof>0:
        top=np.clip((y-H*.60)/(H*.40),0,1); D[:,1]-=roof*1.55*top*(1-.22*np.abs(x)/W)+deep*top*min(1,roof*3); D[:,0]+=jit[:,0]*.25*roof*top; D[:,1]+=jit[:,1]*.22*roof*top
    m=np.linalg.norm(D,axis=1); lim=np.where((np.abs(z)<2.6)&(y<H*.7),1.05+deep,3.3+deep); D*=np.where(m>lim,lim/np.maximum(m,1e-9),1)[:,None]
    D[:,1]=np.maximum(D[:,1],.10-y); return D
INNER=set('INUE')
class Car(f2.Car):
    def field(s,dents,roof,deep=0):
        old=f2.crush; f2.crush=lambda R,d,dm,r=0:crush(R,d,dm,r,deep,deep>0)
        try: return f2.Car.field(s,dents,roof)
        finally: f2.crush=old
    def wreck(s,dents,roof=0,hide=(),size=False,push=.55):
        R=s.bind; at2=s.field(dents,roof,.14); Rm2,D2=s.rot(),s.D; at=s.field(dents,roof); Rm,D1=s.rot(),s.D; out=[]; seen={}; D=fit.doors(s.name); F={}
        if D: F={k:fit.fit(lambda p:at(p)[0],D[k]) for k in D}
        hub={}
        for p in s.parts:
            if p['name'][0]=='W': hub.setdefault(p['name'][1:3],[]).append(p['T'].reshape(-1,3))
        hub={c:(np.concatenate(v).min(0)+np.concatenate(v).max(0))/2 for c,v in hub.items()}
        for p in s.parts:
            n=p['name']
            if any(n.startswith(h) for h in hide): continue
            q=dict(p); L=s.skin.get(n)
            if n[0]=='W':
                d=at(hub[n[1:3]])[0]; q['T']=p['T']+np.array([d[0]*.8,0,np.clip(d[2],-1.5,1.5)])
            elif n[0]=='O' and n[1] in F:
                Rr,c1,c0,sz,sy=F[n[1]]; k=np.array([1,sy,sz]) if size else np.ones(3); q['T']=((p['T']-c0)*k)@Rr.T+c1; q['N']=p['N']@Rr.T
            elif L:
                i=seen.get(n,0); seen[n]=i+1; V,Jn,Wt=L[min(i,len(L)-1)]
                if len(V)==len(p['T']):
                    inner=p.get('cat') in INNER; rm,dd=(Rm2,D2) if inner else (Rm,D1)
                    c=R[Jn]; v=V[:,:,None,:]-c; v2=np.einsum('abcij,abcj->abci',rm[Jn],v)+c+dd[Jn]; q['T']=(v2*Wt[...,None]).sum(2)/np.maximum(Wt.sum(2),1e-6)[...,None]
                    e=np.cross(q['T'][:,1]-q['T'][:,0],q['T'][:,2]-q['T'][:,0]); q['N']=np.repeat((e/np.maximum(np.linalg.norm(e,axis=1,keepdims=True),1e-9))[:,None],3,1)
            out.append(q)
        return out
def nose(power,x=0,half=.9,**k): return dict(kind='nose',depth=depth(power)*(1.12 if k.get('pole') else 1),x=x,half=half,**k)
def tail(power,x=0,half=.9,**k): return dict(kind='tail',depth=depth(power,2.1),x=x,half=half,**k)
def side(power,sd,z,**k): return dict(kind='side',depth=depth(power,2.4),x=sd,z=z,**k)
CASES=[('nose 60',[nose(60)],0,205),('nose 160',[nose(160)],0,150),('corner 120',[nose(120,-.65,.35)],0,212),('pole 90',[nose(90,.1,pole=True)],0,195),('side 120',[side(120,-1,-.6)],0,245),('tail 140',[tail(140)],0,-30),('roof .45',[],.45,205),('all',[nose(130),tail(80),side(90,1,1.5)],.2,140)]
def sheet(names,out,W=430,H=290,cases=CASES,pitch=14,engine=True):
    rows=[]
    for n in names:
        c=Car(n); ims=[]
        for t,d,roof,yaw in cases:
            P=eng.engine(n,c.wreck(d,roof)); im=holes.view(P,c.tex,yaw,pitch,W,H,2).copy(); m=(holes.view(P,c.tex,yaw,pitch,W,H,1)==[255,0,255]).all(2)
            cv2.putText(im,f'{n} {t}  {int(m.sum())}',(6,14),0,.42,(0,0,255),1,cv2.LINE_AA); ims.append(im)
        rows.append(np.hstack(ims))
    cv2.imwrite(out,np.vstack(rows))
if __name__=='__main__': sheet(sys.argv[2:],sys.argv[1])
