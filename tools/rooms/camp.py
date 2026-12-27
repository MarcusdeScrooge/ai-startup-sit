"""The camp of a district (R90, module Gang): container, old sofa, safe, crates, sandbags, a barrel with fire. Stands outdoors: only the colour and the
shade of an even sky are baked, sun and lamps of the game do the rest. python3 camp.py [--quick]"""
import sys; quick='--quick' in sys.argv; sys.argv=['x']; sys.path[:0]=['/home/claude/rooms','/home/claude/ai-startup-sit/tools/cars','/home/claude/tools','/home/claude/ai-startup-sit/tools/guns']
from props import *
CAND='/home/claude/work/camp90/cand/'
r=Room('camp',eye=(0,6,-20)); O=Frame(); rs=np.random.RandomState(5)
WOOD='ph:Planks033B:7:0:.5'; PINE='ph:Wood094:5:0:.5'; IRON='ph:Metal046B:4:0:.3'
# ---- the slab: poured concrete with an edge and three joints
r.flat(UP(O.at(0,.1,-1)),31,28,'poly','8d8a84',tex='ph:Concrete036:15:0:.45',dens=.62)
for sx,w,z,rot_ in ((0,31,-15,pi),(0,31,13,0)): r.flat(O.at(0,-.25,z,RY(rot_)),w,.7,'poly','6f6c67',tex='ph:Concrete012:6',dens=.5)
for sx in (-1,1): r.flat(O.at(sx*15.5,-.25,-1,RY(sx*pi/2)),28,.7,'poly','6f6c67',tex='ph:Concrete012:6',dens=.5)
for x in (-7.8,7.8): r.flat(UP(O.at(x,.108,-1)),.12,28,'poly','3c3a37',dens=.5)
r.flat(UP(O.at(0,.107,-6.4)),31,.12,'poly','3c3a37',dens=.5)
# ---- container: corrugated walls between posts and rails
B=O.at(0,0,11.2); RED='7c3a2c'; DARK='4a241c'; L,H,D=22.,8.5,8.
def rust(X,Y,c,w,h): # paint that went, more at the bottom
    base=photopaint_('ph:Metal055A:9:0:0',RED,X,Y); n=photoat('Metal046B',X,Y,7.,2).mean(-1); m=np.clip((n-.22)*5+.9*np.clip(1-Y/2.2,0,1)**2,0,1)[...,None]; m2=photoat('Metal048C',X*1.0,Y,11.,2)[...,2]; m=np.clip(m+np.clip((.45-m2)*4,0,1)[...,None]*.6,0,1); return base*(1-m*.75)+np.array(hexc('4b2413'))*(m*.75)
def photopaint_(t,col,X,Y): q=t.split(':'); a=photoat(q[1],X,Y,float(q[2]),2); g=a.mean(-1,keepdims=True); return np.clip(np.array(hexc(col))*g/g.mean(),0,1)
def wall(F,w,h,step=1.1,dep=.24,dens=1.25):
    n=int(round(w/step)); p=[]
    for i in range(n):
        x=-w/2+w*i/n; s=w/n
        for t,z in ((0,0),(.30,0),(.42,-dep),(.88,-dep)): p.append((x+s*t,z))
    p.append((w/2,0)); p=np.array(p); rows=[F(np.stack([p[:,0],np.full(len(p),y),p[:,1]],1)) for y in np.linspace(0,h,6)]
    r.add(np.array(rows),'poly',RED,tex=rust,out=F([0,h/2,99]),crease=20,dens=dens)
wall(B.at(0,.55,-D/2+.02,RY(pi)),L-.9,H-1.1,dens=1.6); wall(B.at(0,.55,D/2-.02),L-.9,H-1.1,dens=.7); wall(B.at(-L/2+.02,.55,0,RY(-pi/2)),D-.9,H-1.1,dens=1.)
r.flat(UP(B.at(0,H-.12,0)),L-.6,D-.6,'poly',RED,tex=rust,dens=.7)
for x in (-1,1):
    for z in (-1,1):
        r.block(B.at(x*(L/2-.22),H/2,z*(D/2-.22)),.5,H-.6,.5,'poly',DARK,skip='tb',tex=rust,dens=.9)
        for y in (.32,H-.32): r.box(B.at(x*(L/2-.24),y,z*(D/2-.24)),.72,.62,.72,.06,'steel','3a2620',tex=IRON,dens=1.2); r.flat(B.at(x*(L/2-.24),y,z*(D/2+.13),RY(0 if z>0 else pi)),.26,.36,'poly','0c0908',dens=1)
for z in (-1,1):
    for y,h in ((.35,.5),(H-.3,.42)): r.block(B.at(0,y,z*(D/2-.18)),L-1.2,h,.42,'poly',DARK,skip='lr',tex=rust,dens=.8)
for x in (-1,1):
    for y,h in ((.35,.5),(H-.3,.42)): r.block(B.at(x*(L/2-.18),y,0),.42,h,D-1.2,'poly',DARK,skip='kf',tex=rust,dens=.8)
# doors with four locking rods
G=B.at(L/2-.06,0,0,RY(pi/2))
for s in (-1,1):
    r.flat(G.at(s*1.78,H/2,0),3.46,H-1.3,'poly',RED,tex=rust,dens=1.2)
    for y in np.linspace(1.3,H-1.3,5): r.block(G.at(s*1.78,y,.05),3.2,.5,.1,'poly',RED,tex=rust,skip='k',dens=1)
    for x in (.62,2.5):
        r.tube([G([s*x,.7,.24]),G([s*x,H-.7,.24])],.07,'steel','8f8b84',n=8); 
        for y in (1.1,3.2,5.4,7.4): r.block(G.at(s*x,y,.2),.34,.2,.2,'steel','55504a',dens=1.2)
        r.block(G.at(s*(x+.45),3.0,.3),.95,.14,.1,'steel','8f8b84',dens=1.2)
r.solid(B.at(0,H/2,0),L,H,D)
# ---- lamps on a wire from the roof to the pole
P=O.at(-12.4,0,8); 
def bulbs(a,b,n,sag):
    t=np.linspace(0,1,n*2+1); q=np.array([a*(1-u)+b*u-np.array([0,sag*4*u*(1-u),0]) for u in t]); r.tube(list(q),.035,'poly','1a1a1a',n=5)
    for i in range(1,n*2,2): r.lathe(Frame(q[i]-[0,.05,0],RX(pi/2)),[(0,0),(.09,0),(.09,.16),(0,.17)],'poly','1a1a1a',n=8); r.neon.append(dict(p=[round(float(v),3) for v in q[i]-[0,.3,0]],r=np.eye(3).ravel().tolist(),s=[.2,.26,.2],c='ffd58a'))
bulbs(np.array([11,8.9,7.3]),np.array([13.8,7.4,-9]),6,1.4); bulbs(np.array([-10.5,8.9,7.3]),np.array([-13.8,7.4,-9]),6,1.4)
for x in (-13.8,13.8): r.block(O.at(x,3.7,-9),.36,7.4,.36,'poly','6b5236',tex=PINE,skip='b',solid=True,dens=1.2); r.lathe(Frame((x,0.1,-9),RX(-pi/2)),[(.0,.5),(.62,.5),(.7,.42),(.72,0)],'poly','8d8a84',n=16,tex='ph:Concrete012:4')
r.bulb((0,7.2,-2),'ffca82',34,.9,night=True)
# ---- flag pole
r.lathe(Frame(P([0,0,0]),RX(-pi/2)),[(1.1,0),(1.1,.5),(.95,.62),(.34,.62),(.3,.9),(0,.9)],'steel','8d9298',n=16,dens=1.2); r.lathe(Frame(P([0,0,0]),RX(-pi/2)),[(.22,.6),(.17,12),(.13,22.4),(0,22.4)],'steel','b9bec4',n=14,dens=.8); r.solid(P.at(0,11,0),.4,22,.4)
ballp=[(.42*math.sin(a),22.75-.42*math.cos(a)) for a in np.linspace(0,pi,8)]; r.lathe(Frame(P([0,0,0]),RX(-pi/2)),ballp,'gold','c99b3a',n=12)
r.tube([P([.2,21.6,0]),P([.24,3,-.02])],.03,'poly','d8d4c8',n=5)
# ---- the safe on a pallet
def pallet(F,w=4.6,d=3.8):
    for z in np.linspace(-d/2+.25,d/2-.25,3): r.block(F.at(0,.18,z),w,.3,.34,'wood','8a6a45',tex=PINE,skip='b',dens=1.1)
    for x in np.linspace(-w/2+.27,w/2-.27,7): r.box(F.at(x,.4,0),.5,.13,d,.03,'wood',('9c7a50','8a6843','a5835a')[rs.randint(3)],q=1,tex=PINE,dens=1.3)
S=O.at(-6.4,.1,5.4); pallet(S); K=S.at(0,.47,0); GREEN='2f4038'
r.box(K.at(0,1.55,0),2.9,3.05,2.5,.12,'poly',GREEN,q=2,tex='ph:Metal055A:5:0:.1',dens=2.2)
N=K.at(0,1.55,-1.26,RY(pi)); r.plate(N.at(0,0,0),2.5,2.6,.12,.08,'poly','384c42',bevel=.04,tex='ph:Metal055A:5:0:.1',dens=2.4); r.ring(N.at(0,0,.12),2.2,2.3,.06,[(0,0),(.05,.04),(.1,0)],'steel','b8903c')
W=N.at(.45,-.1,.12); tor=lambda R,a,n=8:[(R+a*math.cos(t),a+a*math.sin(t)) for t in np.linspace(-pi,pi,n)]
r.lathe(W,tor(.42,.06),'steel','c9ccd0',n=22,dens=2); r.lathe(W,[(.12,0),(.12,.2),(.07,.26),(0,.26)],'steel','c9ccd0',n=14)
for i in range(3): a=i*2*pi/3; r.tube([W([0,0,.1]),W([.42*math.cos(a),.42*math.sin(a),.07])],.035,'steel','c9ccd0',n=6)
r.lathe(N.at(.45,.72,.12),[(.26,0),(.26,.05),(.19,.09),(.19,.2),(0,.2)],'steel','202225',n=20,dens=2.4)
for y in (-.85,.85): r.lathe(Frame(N([-1.28,y-.2,.1]),N.R@RX(-pi/2)),[(0,0),(.09,0),(.09,.4),(0,.4)],'steel','b8bcc0',n=10)
r.solid(S.at(0,1.75,0),4.6,3.5,3.8)
# ---- wooden crates
def crate(F,s,solid=True):
    n=5; 
    for ang,ax in ((0,'y'),(pi/2,'y'),(pi,'y'),(-pi/2,'y'),(0,'t')):
        Q=F.at(0,s/2,0,RY(ang)) if ax=='y' else F.at(0,s/2,0,RX(-pi/2)); e=s/2
        for i in range(n): w=(s-.1)/n; c=('a87f50','9a7347','b38b5a','8f6b42')[rs.randint(4)]; r.flat(Q.at(-s/2+.05+w*(i+.5),0,e-.12),w-.03,s-.1,'wood',c,tex=PINE,dens=1.3)
        r.flat(Q.at(0,0,e-.16),s,s,'wood','2a1d12',dens=.5)
        for x,y,w,h in ((0,s/2-.22,s,.44),(0,-s/2+.22,s,.44),(-s/2+.22,0,.44,s-.88),(s/2-.22,0,.44,s-.88)): r.block(Q.at(x,y,e-.06),w,h,.12,'wood','8a653c',tex=PINE,skip='k',dens=1.4)
        if ax=='y': d=math.hypot(s-.88,s-.88); r.block(Q.at(0,0,e-.075,RZ(pi/4)),d-.1,.36,.09,'wood','946e43',tex=PINE,skip='k',dens=1.2)
    if solid: r.solid(F.at(0,s/2,0),s,s,s)
crate(O.at(9.6,.1,-6.6,RY(.3)),3.3); crate(O.at(12.5,.1,-4.6,RY(-.35)),2.6); crate(O.at(9.9,3.4,-6.4,RY(.95)),2.1); crate(O.at(-11.6,.1,-3.4,RY(.55)),3.)
# ---- tyres
def tyre(F,R=1.25,w=.72,col='1d1e20'):
    p=[(R*.60,.06),(R*.72,0),(R*.93,.03),(R,.14),(R,w-.14),(R*.93,w-.03),(R*.72,w),(R*.60,w-.06),(R*.57,w/2),(R*.60,.06)]; r.lathe(F,p,'rubber',col,n=26,dens=1.3)
    for i in range(18): a=i*2*pi/18; r.block(Frame(F([math.cos(a)*(R+.01),math.sin(a)*(R+.01),w/2]),F.R@RZ(a)),.06,.16,w*.62,'rubber','141517',dens=.8,skip='l')
for i,(x,z) in enumerate(((0,0),(.12,-.08),(-.08,.1))): tyre(Frame((12.6+x,.1+i*.73,.6+z),RX(-pi/2)))
tyre(Frame((13.9,1.2,-1.5),RY(-pi/2+.2)@RX(.22))); r.solid(O.at(12.6,1.2,.6),2.4,2.3,2.4)
# ---- sandbags: two walls in front
bag=Skin(CAND+'camp_bags2.glb',length=8.6); fab=lambda c:np.clip(np.array(hexc('a8946c'))*(.55+.45*c.mean(1,keepdims=True)),0,1)
for F,sc,s_ in ((O.at(-1.2,.0,-11.6),1.,1),(O.at(6.4,.0,-10.6,RY(.5)),.74,1),(O.at(-9.,.0,-10.6,RY(-.45)),.8,1)): r.thing(bag,F,99999,scale=sc,dens=1.35,crease=55,tint=lambda c:np.broadcast_to(hexc('a08a60'),c.shape)); r.solid(F.at(0,bag.size[1]*sc/2,0),bag.size[0]*sc*.94,bag.size[1]*sc,bag.size[2]*sc*.8)
# ---- the barrel, the sofa, a table from a cable drum
bar=Skin(CAND+'camp_barrel.glb',height=3.3); r.thing(bar,O.at(5.4,.1,-.6),2600,dens=1.8); r.solid(O.at(5.4,1.7,-.6),2.,3.3,2.); r.mark('fire',(5.4,3.1,-.6))
C=O.at(2.6,.1,5.2,RY(pi)); chesterfield(r,C,8.2,'5d3a26',3.5)
T=O.at(1.6,.1,.6); r.lathe(Frame(T([0,0,0]),RX(-pi/2)),[(0,0),(1.5,0),(1.5,.18),(.62,.18),(.62,1.5),(1.5,1.5),(1.5,1.7),(0,1.7)],'wood','8a6a45',n=26,tex=PINE,dens=1.6); r.lathe(Frame(T([0,1.7,0]),RX(-pi/2)),[(.26,0),(.26,.02),(0,.02)],'poly','1c130b',n=14); r.solid(T.at(0,.85,0),2.4,1.7,2.4)
# a loudspeaker box on the table
Q=T.at(.1,1.7,.1,RY(pi+.35)); r.box(Q.at(0,.5,0),1.9,.95,.6,.08,'poly','24262a',dens=2.4)
for x in (-.55,.55): r.lathe(Q.at(x,.46,.3),[(.36,0),(.36,.05),(.31,.06),(.27,.01),(.1,-.02),(.09,.03),(0,.05)],'steel','9aa0a6',n=20,dens=2.6)
r.plate(Q.at(0,.62,.3),.42,.3,.03,.03,'poly','0e4a63',bevel=.01); r.tube([Q([-.8,.95,0]),Q([-.75,1.2,0]),Q([.75,1.2,0]),Q([.8,.95,0])],.05,'steel','9aa0a6',n=6)
r.mark('radio',(1.6,2.6,.6))
# ---- light of an even sky, stronger from above
r.sky=(1.,1.,1.)
plain=lambda x:np.clip(np.maximum(x,0)**(1/2.2),0,1)
r.bake(dens=14 if quick else 26,pages=2 if quick else 4,rays=49 if quick else 196,bounces=1 if quick else 2,expo=1.05,tone=plain); r.out()
V=[r.view(a,b,f,960,540) for a,b,f in (((-20,9,-34),(0,4,3),52),((22,9,-20),(2,3,3),55),((-4,6,-17),(-1,4,8),66),((4,5,-6),(-4,3,7),64))]
cv2.imwrite('/home/claude/work/camp_bake.jpg',np.vstack([np.hstack(V[:2]),np.hstack(V[2:])])[...,::-1])
