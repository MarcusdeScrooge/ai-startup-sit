"""R150: the blocks of a big tyre and a white wall. Places in studs from the middle of the wheel, x outward for side=+1 (mirrored for -1)."""
import numpy as np
def make(n,ro,xo,xi,side):
    """n pairs of slanted bars: from the middle of the tread over the shoulder and a little down the wall"""
    V=[]; F=[]; mid,half=(xo+xi)/2,(xo-xi)/2
    for s in (-1,1):
        for k in range(n):
            a0=2*np.pi*(k+(.5 if s>0 else 0))/n; w=2*np.pi/n*.23
            #        x of the station, radius of the top, radius of the foot, angle ahead, half width
            st=[(mid+s*half*.03,ro*.995,ro*.925,0.,w*.75),(mid+s*half*.52,ro,ro*.925,w*1.25,w),(mid+s*half*.97,ro*.962,ro*.88,w*2.3,w*1.15),(mid+s*half*1.05,ro*.80,ro*.78,w*2.6,w*.9)]
            b=len(V)
            for x,r,q,d,h in st:
                for rr,e in ((q,-h),(r,-h*.82),(r,h*.82),(q,h)): a=a0+d+e; V.append((x,rr*np.sin(a),rr*np.cos(a)))
            L=[]
            for i in range(3):
                for j in range(3): p=b+i*4+j; L+=[(p,p+1,p+5),(p,p+5,p+4)]
            L+=[(b,b+1,b+2),(b,b+2,b+3)]
            c=np.array(V[b:b+16]).mean(0); c[1:]*=.93
            for t in L:
                P=np.array([V[i] for i in t]); m=np.cross(P[1]-P[0],P[2]-P[0])@(P.mean(0)-c); F.append(t if m>0 else (t[0],t[2],t[1]))
    V=np.array(V); F=np.array(F)
    if side<0: V=V*[-1,1,1]; F=F[:,::-1]
    return V,F
def wall(r0,r1,xo,side,n):
    a=np.linspace(0,2*np.pi,n,endpoint=False); g=lambda r,x:np.c_[np.full(n,x),r*np.sin(a),r*np.cos(a)]; V=np.r_[g(r0,xo-.005),g((r0+r1)/2,xo+.022),g(r1,xo-.012)]; F=[]
    for k in range(2):
        for i in range(n): j=(i+1)%n; q=k*n; F+=[(q+i,q+j,q+n+j),(q+i,q+n+j,q+n+i)]
    F=np.array(F); m=np.cross(V[F[0,1]]-V[F[0,0]],V[F[0,2]]-V[F[0,0]])[0]; F=F if m>0 else F[:,::-1]
    if side<0: V=V*[-1,1,1]; F=F[:,::-1]
    return V,F
