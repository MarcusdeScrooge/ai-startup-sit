# the rides and small houses of LUNA SHORE: python3 rides.py OUTDIR
import sys,numpy as np
from mesh import *
out=sys.argv[1] if len(sys.argv)>1 else '.'
A=lambda n:np.arange(n)*2*pi/n
def wheel():
    H,R=84,70;legs,rim,led,led2=M(),M(),M(),M()
    for s in(-1,1):
        for z in(-1,1):
            cyl(legs,(s*8.2,H,0),(s*15,0,z*36),1.5,10,2.0)
            box(legs,(s*15,1.1,z*36),(8,2.2,8))
        cyl(legs,(s*11.6,H*.5,-18),(s*11.6,H*.5,18),.9,8);cyl(legs,(s*13.4,H*.24,-27.4),(s*13.4,H*.24,27.4),.9,8)
        lathe(legs,[(0,0),(3.4,0),(3.4,2.2),(2.2,3),(0,3)],20) if False else None
        cyl(legs,(s*7.2,H,0),(s*11,H,0),3.2,20)
    for s in(-1,1):
        tube(rim,circle(R,s*5.2),.55,7,True);tube(rim,circle(R-7,s*5.2),.38,6,True)
        n=48
        for i in range(n):
            a,b=2*pi*i/n,2*pi*(i+.5)/n;p=lambda r,q:V(s*5.2,r*np.sin(q),r*np.cos(q));cyl(rim,p(R,a),p(R-7,b),.17,4);cyl(rim,p(R-7,b),p(R,a+2*pi/n),.17,4)
        for i in range(24):
            a=2*pi*i/24;cyl(rim,(s*5.6,3*np.sin(a+.5),3*np.cos(a+.5)),(s*5.2,(R-7)*np.sin(a),(R-7)*np.cos(a)),.15,4)
        tube(led,circle(R+.9,s*5.6),.33,6,True)
        for i in range(8):
            a=2*pi*(i+.5)/8;cyl(led2,(s*6,9*np.sin(a),9*np.cos(a)),(s*5.9,(R-10)*np.sin(a),(R-10)*np.cos(a)),.26,5)
        tube(led2,circle(34,s*5.9,64),.26,5,True)
    for i in range(16):
        a=2*pi*i/16;cyl(rim,(-5.2,R*np.sin(a),R*np.cos(a)),(5.2,R*np.sin(a),R*np.cos(a)),.42,6)
    for i in range(48):
        a=2*pi*(i+.5)/48;cyl(rim,(-5.2,(R-7)*np.sin(a),(R-7)*np.cos(a)),(5.2,(R-7)*np.sin(a),(R-7)*np.cos(a)),.2,4)
    cyl(rim,(-7,0,0),(7,0,0),4,24)
    tub,trim,roof,frame,seat=M(),M(),M(),M(),M()
    lathe(tub,[(0,-8.75),(2.3,-8.75),(3.5,-7.9),(3.85,-6.5),(3.85,-6.3),(3.6,-6.3),(3.4,-7.9),(3.4,-8.35),(0,-8.35)],28)
    tube(trim,circle(3.78,0,28)[:,[1,0,2]]+V(0,-6.25,0),.17,6,True)
    lathe(seat,[(2.2,-8.35),(2.2,-7.3),(3.42,-7.3)],28);lathe(seat,[(3.1,-7.3),(3.36,-6.2),(3.5,-6.2)],28)
    lathe(roof,[(4.35,-2.75),(4.35,-2.55),(2.4,-1.55),(.5,-.9),(0,-.9)],28);lathe(roof,[(0,-1.7),(4.3,-2.75)],28)
    for i in range(14):
        a=2*pi*i/14;lathe(trim,[(4.36,-3.05),(4.4,-2.6)],2,a,a+pi/14)
    for a in(pi/4,3*pi/4,5*pi/4,7*pi/4): cyl(frame,(3.72*np.cos(a),-6.3,3.72*np.sin(a)),(3.72*np.cos(a),-2.6,3.72*np.sin(a)),.13,6)
    cyl(frame,(-5.1,0,0),(5.1,0,0),.34,8);cyl(frame,(0,0,0),(0,-1.2,0),.4,8);cyl(frame,(0,-8.4,0),(0,-6.6,0),.25,8);lathe(frame,[(0,-6.6),(1.3,-6.6),(1.3,-6.45),(0,-6.45)],16)
    return {'legs__E9EDF2__metal':legs,'rim__F4F6F8__metal':rim,'led__FF4FA3__neon':led,'ledb__5FD8FF__neon':led2,'tub__F2F4F6__smooth':tub,'trim__FFC24A__smooth':trim,'roof__E8486B__smooth':roof,'frame__C9D0D8__metal':frame,'seat__8A4B2E__smooth':seat}
def tower():
    H=140;mast,ring,seat,pad,neon=M(),M(),M(),M(),M();w=3.4
    for x in(-w,w):
        for z in(-w,w): cyl(mast,(x,0,z),(x,H,z),.55,8)
    n=20
    for i in range(n):
        y,y2=H*i/n,H*(i+1)/n
        for a,b in(((-w,-w),(w,-w)),((w,-w),(w,w)),((w,w),(-w,w)),((-w,w),(-w,-w))):
            cyl(mast,(a[0],y,a[1]),(b[0],y2,b[1]),.2,4);cyl(mast,(a[0],y2,a[1]),(b[0],y2,b[1]),.24,4)
    lathe(mast,[(0,0),(9,0),(9,1.4),(6,2.6),(0,2.6)],24)
    lathe(mast,[(0,H),(7.5,H),(8.6,H+1),(8.6,H+4),(5,H+7),(1,H+14),(0,H+20)],20)
    for k in range(3): tube(neon,circle(8.75,0,32)[:,[1,0,2]]+V(0,H+1.1+k*1.3,0),.26,5,True)
    for x in(-w,w):
        for z in(-w,w): cyl(neon,(x*1.14,3,z*1.14),(x*1.14,H-1,z*1.14),.16,4)
    # the ring: origin at the height of the seats
    lathe(ring,[(5.2,-1.6),(7.4,-1.6),(7.9,-1),(7.9,1.6),(7.3,2.2),(5.2,2.2),(5.2,-1.6)],24)
    tube(ring,circle(8.05,0,32)[:,[1,0,2]]+V(0,1.9,0),.22,5,True)
    for i in range(12):
        a=2*pi*i/12;R=rot((0,1,0),-a) # the seat looks outwards, +x
        s=M();box(s,(9.2,-.25,0),(2.3,.5,2.2));box(s,(8.25,1.5,0),(.5,3.6,2.2),rot((0,0,1),.08));box(s,(8.4,3.5,0),(.6,1.1,1.5))
        for q in(-1,1): box(s,(9.1,.35,q*1.15),(2,.9,.28))
        seat.join(s,R);p=M()
        for q in(-.62,.62): cyl(p,(8.5,2.7,q),(9.6,1.6,q),.22,6);cyl(p,(9.6,1.6,q),(9.7,.45,q),.22,6)
        cyl(p,(9.7,.45,-.62),(9.7,.45,.62),.22,6);pad.join(p,R)
    return {'mast__EEF1F5__metal':mast,'neon__7A5CFF__neon':neon,'ring__2B2F48__metal':ring,'seat__E8486B__smooth':seat,'pad__FFC24A__smooth':pad}
def swing():
    mast,canA,canB,gold,chair,chain,bulb=M(),M(),M(),M(),M(),M(),M();H=44
    lathe(mast,[(0,0),(9,0),(9,1.6),(6.5,2.2),(4.2,4),(3.4,8),(2.9,22),(2.4,H-6),(0,H-6)],24)
    for i in range(12):
        a=2*pi*i/12;cyl(gold,(3.9*np.cos(a),5,3.9*np.sin(a)),(2.75*np.cos(a),H-8,2.75*np.sin(a)),.2,5)
    n=24 # canopy: origin at its hub, above the mast
    for i in range(n):
        c=canA if i%2 else canB;a,b=2*pi*i/n,2*pi*(i+1)/n
        lathe(c,[(0,6.5),(3,6.2),(12,2.6),(21,0)][::-1],3,a,b);lathe(c,[(21,-3),(21.3,0)],3,a,b);lathe(c,[(3,-2.2),(20.8,-.4)],3,a,b)
        m_=(a+b)/2;lathe(bulb,[(0,-.42),(.3,-.3),(.42,0),(.3,.3),(0,.42)],8);bulb.P[-4:]=[p+V(21.7*np.cos(m_),-3.2,21.7*np.sin(m_)) for p in bulb.P[-4:]]
    lathe(gold,[(0,9),(.6,9),(.9,10),(.4,11),(0,13)],12);gold.P[-4:]=[p+V(0,H-4,0) for p in gold.P[-4:]]
    lathe(gold,[(0,6.4),(1.6,6.4),(1.2,8.6),(0,8.8)],16);gold.P[-3:]=[p+V(0,H-4,0) for p in gold.P[-3:]]
    L=20 # the chair hangs from the origin
    for x in(-.95,.95):
        for z in(-.8,.8): cyl(chain,(x*.55,0,z*.4),(x,-L+3.2,z),.055,4)
        cyl(chain,(x,-L+3.2,-.8),(x,-L+3.2,.8),.09,5)
        for z in(-.8,.8): cyl(chain,(x,-L+3.2,z),(x,-L,z),.09,5)
    box(chair,(0,-L,0),(2.1,.3,1.9));box(chair,(0,-L+1.3,.95),(2.1,2.5,.24),rot((1,0,0),.12));cyl(chain,(-.95,-L+1.7,-.8),(.95,-L+1.7,-.8),.1,6)
    return {'mast__F6E9D2__smooth':mast,'canA__E8486B__smooth':canA,'canB__FFF4E2__smooth':canB,'gold__E2B65A__metal':gold,'bulb__FFE3A8__neon':bulb,'chair__3FA7D6__smooth':chair,'chain__C9D0D8__metal':chain}
def gate():
    py,moon,star,trim=M(),M(),M(),M();W=38
    for s in(-1,1):
        o=M();lathe(o,[(0,0),(7,0),(7,2),(5.6,3),(5,6),(4.6,26),(5.6,28),(5.6,30),(4,31),(3.4,38),(4.2,39),(0,47)],20);py.join(o,None,(s*W,0,0))
        for y in(8,14,20): t=circle(4.95-(y-6)*.02,0,24)[:,[1,0,2]]+V(s*W,y,0);tube(trim,t,.24,5,True)
        lathe(trim,[(0,-1.3),(1,-.8),(1.3,0),(1,.8),(0,1.3)],14);trim.P[-4:]=[p+V(s*W,48,0) for p in trim.P[-4:]]
    t=np.linspace(0,pi,41);a1=np.c_[-W*np.cos(t),30+16*np.sin(t),np.zeros(41)];a2=np.c_[-(W-1)*np.cos(t),24+13*np.sin(t),np.zeros(41)]
    for z in(-1.6,1.6): tube(py,a1+V(0,0,z),.42,6);tube(py,a2+V(0,0,z),.42,6)
    for i in range(1,40):
        for z in(-1.6,1.6): cyl(py,a1[i]+V(0,0,z),a2[i+(1 if i%2 else -1)]+V(0,0,z),.16,4)
    th=np.linspace(.62,2*pi-.62,40);oc=[(9*np.cos(q),9*np.sin(q)) for q in th];x0=9*np.cos(.62);r2=7.3;c=x0-np.sqrt(max(r2*r2-(9*np.sin(.62))**2,0))
    al=np.arctan2(9*np.sin(.62),x0-c);ic=[(c+r2*np.cos(q),r2*np.sin(q)) for q in np.linspace(2*pi-al,al,36)][1:-1];prism(moon,oc+ic,-.7,.7,rot((0,0,1),.5),(0,56,0))
    for x,y,r in((9,58,2.1),(13,51,1.3),(-12,52,1.5),(5,66,1.2),(-9,64,1.0)):
        prism(star,[((r if k%2==0 else r*.42)*np.sin(k*pi/5),(r if k%2==0 else r*.42)*np.cos(k*pi/5)) for k in range(10)],-.4,.4,None,(x,y,0))
    return {'pylon__F3E7D3__smooth':py,'moon__FFE08A__neon':moon,'star__FFFFFF__neon':star,'trim__FF4FA3__neon':trim}
def kiosk():
    b,a1,a2,wood,dark,led=M(),M(),M(),M(),M(),M() # 16 wide, 10 deep, opens to +z
    box(b,(0,6,-4.7),(16,12,.6));[box(b,(s*7.7,6,0),(.6,12,10)) for s in(-1,1)];box(b,(0,2,4.6),(16,4,.6));box(b,(0,11.9,0),(16.4,.5,10.4))
    box(wood,(0,4.15,4.9),(16.6,.34,2.2));box(wood,(0,.35,5.1),(16,.7,.2));[box(wood,(0,y,-4),(14.6,.2,1.3)) for y in(5.4,7.6,9.8)]
    box(dark,(0,.12,0),(15.4,.24,9.4))
    n=10;w=17.2/n
    for i in range(n):
        m=a1 if i%2 else a2;x=-8.6+w*i;pr=[(4.6,12.2),(6.4,11.9),(8.2,11.1),(9.4,9.9)]
        for(z0,y0),(z1,y1) in zip(pr,pr[1:]):
            N=unit(V(0,z1-z0,y0-y1));m.add([[x,y0,z0],[x+w,y0,z0],[x+w,y1,z1],[x,y1,z1]],np.tile(N,(4,1)),[[0,1,2],[0,2,3]]);m.add([[x,y0-.12,z0],[x+w,y0-.12,z0],[x+w,y1-.12,z1],[x,y1-.12,z1]],np.tile(-N,(4,1)),[[0,1,2],[0,2,3]])
        t=np.linspace(0,pi,7);P=[[x+w/2-w/2*np.cos(q),9.9-.95*np.sin(q),9.42] for q in t]+[[x+w/2,9.9,9.42]];P=np.array(P)
        for sg in(1,-1): m.add(P+V(0,0,sg*.05),np.tile(V(0,0,sg),(8,1)),[[7,k,k+1] for k in range(6)])
    for s in(-1,1): cyl(b,(s*7.6,4.2,5),(s*7.6,12,5),.2,6)
    tube(led,[(-8,12.4,5),(8,12.4,5)],.16,5)
    for y in(6.2,8.4,10.4):
        for i in range(9): lathe(dark if i%3==0 else wood if i%3==1 else led,[(0,0),(.42,0),(.42,1.1),(.2,1.3),(0,1.3)],8);tgt=(dark if i%3==0 else wood if i%3==1 else led);tgt.P[-4:]=[p+V(-6.4+i*1.6,y-.7,-3.9) for p in tgt.P[-4:]]
    return {'body__F7EFE2__smooth':b,'aw1__E8486B__fabric':a1,'aw2__FFFFFF__fabric':a2,'wood__9A6236__wood':wood,'dark__3A3F4A__smooth':dark,'led__FFD98A__neon':led}
def lamp():
    p,b=M(),M();lathe(p,[(0,0),(1.2,0),(1.2,.6),(.6,1.2),(.34,2),(.26,13),(.5,13.4),(0,13.6)],12)
    for i in range(3):
        a=2*pi*i/3;d=V(np.cos(a),0,np.sin(a));t=np.linspace(0,1,7)[:,None];tube(p,V(0,13,0)+d*2.1*t+V(0,1,0)*(np.sin(t*pi*.9)*1.2),.13,5)
        lathe(b,[(0,-.75),(.5,-.55),(.78,0),(.5,.55),(0,.75)],12);b.P[-4:]=[q+d*2.1+V(0,14.2,0) for q in b.P[-4:]]
    lathe(b,[(0,-.9),(.6,-.65),(.92,0),(.6,.65),(0,.9)],12);b.P[-4:]=[q+V(0,15,0) for q in b.P[-4:]]
    return {'post__2B2F48__metal':p,'globe__FFE9BE__neon':b}
def garland(): # 40 studs along x, hung from both ends
    w,b1,b2,b3=M(),M(),M(),M();t=np.linspace(-1,1,25);sag=lambda q:-(1-q*q)*3.2;tube(w,np.c_[t*20,sag(t),0*t],.05,4)
    for i in range(16):
        q=-1+2*(i+.5)/16;m=(b1,b2,b3)[i%3];lathe(m,[(0,-.62),(.24,-.45),(.33,-.2),(.16,.05),(0,.05)],7);m.P[-4:]=[p+V(q*20,sag(q),0) for p in m.P[-4:]]
    return {'wire__20242C__smooth':w,'b1__FFD98A__neon':b1,'b2__FF7FB0__neon':b2,'b3__7FE0FF__neon':b3}
def duck():
    y,o,k=M(),M(),M();body=[(-2,.2),(-2.3,.9),(-1.6,.75),(-.4,.8),(.2,1.1),(.35,1.7),(.8,2.15),(1.4,2.1),(1.75,1.7),(1.7,1.2),(1.5,.9),(1.75,.3),(1.5,-.3),(.7,-.7),(-.8,-.7),(-1.6,-.4)]
    prism(y,body,-.22,.22);prism(o,[(1.72,1.62),(2.5,1.4),(1.7,1.2)],-.18,.18);prism(k,[(.95+.17*np.cos(q),1.65+.17*np.sin(q)) for q in A(8)],-.27,.27);prism(o,[(-1.1,.4),(-.2,.45),(.5,.2),(-.1,-.25),(-.9,-.1)],-.3,.3);cyl(k,(0,-.6,0),(0,-2.4,0),.12,6)
    return {'body__FFD23F__smooth':y,'beak__FF8A2B__smooth':o,'eye__20242C__smooth':k}
def ring(): # a hoop for cars, 26 across, stands on the ground
    r,n,l=M(),M(),M();tube(r,circle(13.6,0,48)[:,[2,1,0]]+V(0,15.5,0),1.0,10,True)
    for s in(-1,1): tube(n,circle(12.5,s*.7,48)[:,[2,1,0]]+V(0,15.5,0),.22,5,True)
    for s in(-1,1): cyl(l,(s*9,5,0),(s*13,0,0),.8,8);box(l,(s*13,.4,0),(4,.8,6))
    return {'hoop__2B2F48__metal':r,'neon__FF7A2F__neon':n,'legs__8A909C__metal':l}
ALL=dict(wheel=wheel,tower=tower,swing=swing,gate=gate,kiosk=kiosk,lamp=lamp,garland=garland,duck=duck,ring=ring)
if __name__=='__main__':
    for k,f in ALL.items(): print(k,save(f'{out}/r97_{k}.glb',f()))
