"""A gloved hand closed round a rim: signed distance of palm, fingers and thumb, meshed with surface nets."""
import numpy as np, functools
def seg(P,a,b,r0,r1,sq=(1,1,1)):
    a,b=np.array(a,float),np.array(b,float); d=b-a; t=np.clip(((P-a)@d)/(d@d),0,1); q=(P-a-t[...,None]*d); return np.linalg.norm(q*sq,axis=-1)-(r0+(r1-r0)*t)
def smin(a,b,k): h=np.clip(.5+.5*(b-a)/k,0,1); return b*(1-h)+a*h-k*h*(1-h)
def field(P,t):
    d=None; ys=[.135,.052,-.030,-.105]; ln=[.95,1.04,1.0,.84]; k0=t+.070
    for i,(y,l) in enumerate(zip(ys,ln)):
        K=(k0+.012*(i in(1,2)),y,-.012); q=seg(P,(.155,.02-.035*i,.27),K,.050,.047); d=q if d is None else smin(d,q,.035)
    d=smin(d,seg(P,(.165,-.035,.27),(.195,-.09,.42),.088,.080,(1.12,1,1)),.05); d=smin(d,seg(P,(.09,-.10,.10),(.15,-.05,.24),.052,.058),.04)   # heel of the hand
    F=None
    for i,(y,l) in enumerate(zip(ys,ln)):
        K=(k0+.012*(i in(1,2)),y,-.012); a=(t+.038*l,y+.004,-(t+.058)*l); b=(-t*.72,y+.002,-(t+.066)*l); c=(-(t+.050),y-.004,-.012)
        f=np.minimum(np.minimum(seg(P,K,a,.0455,.0415),seg(P,a,b,.0415,.0385)),seg(P,b,c,.0385,.0345)); f=smin(seg(P,K,a,.0455,.0415),smin(seg(P,a,b,.0415,.0385),seg(P,b,c,.0385,.0345),.012),.012); F=f if F is None else smin(F,f,.007)
    d=smin(d,F,.022); T=smin(seg(P,(.125,-.005,.185),(.070,.085,.125),.054,.046),seg(P,(.070,.085,.125),(.012,.205,t+.052),.045,.0365),.02); return smin(d,T,.026)
@functools.lru_cache(4)
def mesh(t,h=.029):
    lo=np.array([-.17,-.21,-.19]); n=((np.array([.33,.30,.44])-lo)/h).astype(int); ax=[lo[i]+np.arange(n[i]+1)*h for i in range(3)]; G=np.stack(np.meshgrid(*ax,indexing='ij'),-1); D=field(G,t); S=D<0; idx=-np.ones(n,int); vs=[]
    c=np.array([[i,j,k] for i in(0,1) for j in(0,1) for k in(0,1)]); E=[(a,b) for a in range(8) for b in range(a+1,8) if np.abs(c[a]-c[b]).sum()==1]
    occ=sum(S[tuple(slice(o,o+m) for o,m in zip(q,n))].astype(int) for q in c); cells=np.argwhere((occ>0)&(occ<8))
    for m,(i,j,k) in enumerate(cells):
        p=np.array([i,j,k])+c; dv=D[p[:,0],p[:,1],p[:,2]]; o=[]
        for a,b in E:
            if (dv[a]<0)!=(dv[b]<0): u=dv[a]/(dv[a]-dv[b]); o.append(p[a]+(p[b]-p[a])*u)
        idx[i,j,k]=m; vs.append(lo+np.mean(o,0)*h)
    v=np.array(vs); f=[]
    for a in range(3):
        b,c_=(a+1)%3,(a+2)%3; s0=S.take(range(n[a]),a); s1=S.take(range(1,n[a]+1),a)
        for p in np.argwhere(s0!=s1):
            if min(p[b],p[c_])<1 or p[b]>=n[b] or p[c_]>=n[c_]: continue
            q=[]; 
            for db,dc in((0,0),(1,0),(1,1),(0,1)): r=p.copy(); r[b]-=db; r[c_]-=dc; q.append(idx[tuple(r)])
            if min(q)<0: continue
            if s0[tuple(p)]: q=q[::-1]
            f+=[(q[0],q[1],q[2]),(q[0],q[2],q[3])]
    f=np.array(f); g=lambda P:np.stack([field(P+e,t)-field(P-e,t) for e in np.eye(3)*.004],-1); 
    for _ in range(2): nn=g(v); nn/=np.linalg.norm(nn,axis=1,keepdims=True)+1e-9; v=v-nn*field(v,t)[:,None]*.8
    nn=g(v); nn/=np.linalg.norm(nn,axis=1,keepdims=True)+1e-9; fn=np.cross(v[f[:,1]]-v[f[:,0]],v[f[:,2]]-v[f[:,0]])
    if (fn*nn[f].mean(1)).sum()<0: f=f[:,::-1]
    return v,f,nn,np.array([.192,-.083,.40])
