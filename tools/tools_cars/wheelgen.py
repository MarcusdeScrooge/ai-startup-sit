"""Generated road wheels: real spokes with depth, barrel, drilled look disc and caliper. Everything in studs around the wheel's middle:
x outward, returned as [(class, hex, triangles)] for one side (side=+1/-1), centre added by the caller."""
import numpy as np
def quadstrip(A,B,closed=True):
    n=len(A); T=[]
    for i in range(n if closed else n-1): j=(i+1)%n; T+=[(A[i],A[j],B[j]),(A[i],B[j],B[i])]
    return np.array(T)
def ring(r,x,n=48): a=np.linspace(0,2*np.pi,n,endpoint=False); return np.stack([np.full(n,x),r*np.sin(a),r*np.cos(a)],1)
def face(T,want):
    """wind every triangle so that it looks along want(centre)"""
    T=np.array(T,float); n=np.cross(T[:,1]-T[:,0],T[:,2]-T[:,0]); w=want(T.mean(1)); f=(n*w).sum(1)<0; T[f]=T[f][:,::-1]; return T
def lathe(P,want,n=48): return np.concatenate([face(quadstrip(ring(*a,n),ring(*b,n)),want) for a,b in zip(P,P[1:])])
out=lambda c:np.c_[np.ones(len(c)),np.zeros((len(c),2))]; rad=lambda s:(lambda c:np.c_[np.zeros(len(c)),s*c[:,1:]])
def make(rin,xo,xi,n=10,twin=.0,dish=.10,w0=.115,w1=.075,hub=.17,col='a9adb2',dark='4d5156',cal='8e1118',seg=48,lod=False,concave=.10,disc='6c6f73'):
    """rin = rim radius, xo/xi = outer and inner side; twin = half angle between a pair of spokes (rad)"""
    R=rin; L=[]; xf=xo-.05
    L.append(('M',col,lathe([(R+.012,xf-.06),(R-.004,xf),(R*.965,xf+.004),(R*.945,xf-.035)],out,seg)))
    L.append(('M',dark,lathe([(R*.945,xf-.035),(R*.93,xf-.16),(R*.90,xi+.1)],rad(-1),seg if not lod else 24)))
    # spokes: from the hub to the rim, a ridge along the middle
    T=[]; xh=xf-concave-.02
    for k in range(n):
        for tw in ((-twin,twin) if twin else (0,)):
            a0=2*np.pi*k/n+tw*.35; a1=2*np.pi*k/n+tw; st=[]
            for t in (0,.18,.55,1.):
                r=hub*.8+(R*.95-hub*.8)*t; a=a0+(a1-a0)*t; w=(w0+(w1-w0)*t)*(1.25 if t in(0,1.) else 1)/2; x=xh+(xf-.03-xh)*t**1.6; dp=dish*(1.1-.35*t)
                c=np.array([0,np.sin(a),np.cos(a)]); s=np.array([0,np.cos(a),-np.sin(a)]); X=np.array([1.,0,0]); p=c*r
                st.append([p-s*w-X*0+X*(x-dp),p-s*w+X*(x-.022),p-s*w*.45+X*x,p+s*w*.45+X*x,p+s*w+X*(x-.022),p+s*w+X*(x-dp)])
            for A,B in zip(st,st[1:]):
                m=(np.mean(A,0)+np.mean(B,0))/2; 
                for i in range(5):
                    q=[(A[i],A[i+1],B[i+1]),(A[i],B[i+1],B[i])]; T.append(face(q,lambda c:c-m))
    L.append(('M',col,np.concatenate(T)))
    L.append(('M',col,np.concatenate([lathe([(hub*1.12,xh-.12),(hub*1.10,xh+.006),(hub*.72,xh+.016),(hub*.70,xh-.004)],lambda c:out(c)+rad(1)(c),24),face([(np.array([xh-.004,0,0]),a,b) for a,b in zip(ring(hub*.7,xh-.004,24),np.roll(ring(hub*.7,xh-.004,24),-1,0))],out)])))
    b=[]
    for k in range(5):      # wheel bolts
        a=2*np.pi*(k+.5)/5; c=np.array([xh+.012,hub*.92*np.sin(a),hub*.92*np.cos(a)]); g=ring(.017,0,6)+c; g2=g+[.014,0,0]; b+=[face(quadstrip(g,g2),lambda q:q-c),face([(c+[.014,0,0],p,q) for p,q in zip(g2,np.roll(g2,-1,0))],out)]
    if not lod: L.append(('M','3a3d41',np.concatenate(b)))
    # brake
    xd=xh-dish-.10; L.append(('M',disc,face(quadstrip(ring(R*.70,xd,36),ring(R*.30,xd,36)),out))); L.append(('M','2a2c2f',lathe([(R*.70,xd),(R*.70,xd-.06)],rad(1),36)))
    if cal:
        a=np.linspace(-.42,.42,7); A=np.stack([np.zeros(7),np.sin(a),np.cos(a)],1); x0,x1=xd-.10,xd+.055; I,O=A*R*.50,A*R*.80; X=np.array([1.,0,0]); c=A[3]*R*.65+X*(x0+x1)/2
        q=[quadstrip(I+X*x1,O*.97+X*x1,False),quadstrip(O*.97+X*x1,O+X*(x1-.03),False),quadstrip(O+X*(x1-.03),O+X*x0,False),quadstrip(I+X*x0,I+X*x1,False)]+[np.array([(P+X*x0,Q+X*x0,Q+X*x1),(P+X*x0,Q+X*x1,P+X*x1)]) for P,Q in ((I[0],O[0]),(I[-1],O[-1]))]
        L.append(('M',cal,face(np.concatenate(q),lambda p:p-c)))
    return L
def side(L,s):
    return [(c,h,T if s>0 else (T*[-1,1,1])[:,::-1]) for c,h,T in L]
