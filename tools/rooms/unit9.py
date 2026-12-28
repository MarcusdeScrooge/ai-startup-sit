"""UNIT 9 (R104, module Swat): the base of the special squad on a green lot: a hall behind glass (arms wall, table with the map of the city, lockers, screens, front
desk), an open garage with two bays, a roof with a helipad. One walks in from the street, so only colour and shade are baked, lamps of the game do the rest.
z+ looks at the street. python3 unit9.py [--quick]"""
import sys; quick='--quick' in sys.argv; sys.argv=['x']; sys.path[:0]=['/home/claude/rooms','/home/claude/ai-startup-sit/tools/cars','/home/claude/tools','/home/claude/ai-startup-sit/tools/guns']
from props import *
r=Room('hq_unit9',eye=(0,10,60)); O=Frame(); rs=np.random.RandomState(3)
CON='ph:Concrete034:14:0:.35'; PAN='ph:Concrete031:12:0:.3'; EPX='ph:Concrete012:16:0:.25'; STL='ph:Metal009:5:0:.25'
BLK,GRA,DRK,BLU,WHI,YEL='17191d','3a3f47','24282e','2f7bff','eef1f5','f2b233'
X0,X1,X2,Z,H=-46.,12.,56.,21.,15.   # hall X0..X1, garage X1..X2, depth +-Z
UPZ=lambda F:Frame(F.p,F.R@RX(-pi/2))
# ---- floors: slab, epoxy, lines, the badge in the floor
r.flat(UP(O.at((X0+X2)/2,.30,0)),X2-X0+6,2*Z+6,'poly','8b8f94',tex=CON,dens=.4)
for F,L in ((O.at((X0+X2)/2,.0,Z+3),X2-X0+6),(O.at((X0+X2)/2,.0,-Z-3,RY(pi)),X2-X0+6),(O.at(X0-3,0,0,RY(-pi/2)),2*Z+6),(O.at(X2+3,0,0,RY(pi/2)),2*Z+6)): r.flat(F,L,.6,'poly','6c7076',tex=CON,dens=.3)
r.flat(UP(O.at((X0+X1)/2,.33,0)),X1-X0-1,2*Z-1,'poly','6b737d',tex=EPX,dens=.95); r.flat(UP(O.at((X1+X2)/2,.33,0)),X2-X1-1,2*Z-1,'poly','6a6f75',tex=EPX,dens=.6)
def ringline(cx,cz,a,b,col,y,n=48):
    t=np.linspace(0,2*pi,n+1); r.add(np.array([np.stack([cx+a*np.cos(t),0*t+y,cz+a*np.sin(t)],1),np.stack([cx+b*np.cos(t),0*t+y,cz+b*np.sin(t)],1)]),'poly',col,out=(cx,99,cz),dens=.9)
SH=np.array([(0,-2.3),(1.75,-.9),(1.9,1.35),(1.05,1.55),(0,2.05),(-1.05,1.55),(-1.9,1.35),(-1.75,-.9)])
def shield(F,s,d,col,edge=None):
    if edge: r.solidpoly(F,np.array(earcut([tuple(p) for p in SH*s*1.12])),[SH*s*1.12],d*.6,'steel',edge,dens=1.2)
    r.solidpoly(F.at(0,0,.01),np.array(earcut([tuple(p) for p in SH*s])),[SH*s],d,'poly',col,dens=1.2)
ringline(-17,4,6.2,6.6,BLU,.345); ringline(-17,4,5.4,5.55,WHI,.345); B=UP(O.at(-17,.34,4)); shield(B,1.55,.02,'1a2330'); r.letters(B.at(0,-.1,.03),'9','Oswald:bold',3.1,.012,'poly',WHI,dens=1.2)
for x in np.linspace(X1+2.5,X2-2.5,3): r.flat(UP(O.at(x,.345,1)),.35,34,'poly',YEL,dens=.5)
r.flat(UP(O.at((X1+X2)/2,.345,Z-1.6)),X2-X1-2,.35,'poly',YEL,dens=.5)
for i in range(2): r.letters(UP(O.at(X1+11.6+i*20,.35,14.4)),('01','02')[i],'Oswald:bold',3.4,.012,'poly',YEL,dens=.8)
# ---- walls: outside panels with joints, inside plaster; roof
def wall(F,w,h,col,tex=PAN,dens=.45,step=7.):
    r.flat(F.at(0,h/2,0),w,h,'poly',col,tex=tex,dens=dens); n=int(w/step)
    for i in range(1,n): r.block(F.at(-w/2+w*i/n,h/2,.03),.12,h,.08,'poly','0e0f11',skip='kbt',dens=.4)
back=Frame((( X0+X2)/2,.3,-Z-.5),RY(pi)); wall(back,X2-X0+1,H+1.4,GRA); wall(Frame((X0-.5,.3,0),RY(-pi/2)),2*Z+1,H+1.4,GRA); wall(Frame((X2+.5,.3,0),RY(pi/2)),2*Z+1,H+1.4,GRA)
INB=O.at(0,.3,-Z+.2); r.flat(INB.at((X0+X1)/2,H/2,0),X1-X0,H,'poly','6d7681',tex=PAN,dens=.6); r.flat(INB.at((X1+X2)/2,H/2,0),X2-X1,H,'poly','8a9097',tex=PAN,dens=.5)
r.flat(Frame((X0+.2,.3+H/2,0),RY(pi/2)),2*Z,H,'poly','8f959c',tex=PAN,dens=.55); r.flat(Frame((X2-.2,.3+H/2,0),RY(-pi/2)),2*Z,H,'poly','8a9097',tex=PAN,dens=.4)
for s,c in ((-1,'6d7681'),(1,'a3a9b0')): # wall between hall and garage with an opening 9 wide at the back
    F=Frame((X1+s*.3,.3,0),RY(s*pi/2)); a=lambda z:-s*z
    r.flat(F.at(a(6.),H/2,0),30,H,'poly',c,tex=PAN,dens=.55); r.flat(F.at(a(-19.5),H/2,0),3,H,'poly',c,tex=PAN,dens=.5); r.flat(F.at(a(-13.5),H/2+4.6,0),9,H-9.2,'poly',c,tex=PAN,dens=.5)
for z in (-9.,-18.): r.block(O.at(X1,.3+4.6,z),.9,9.2,.35,'steel',BLK,dens=.7)
r.block(O.at(X1,.3+9.3,-13.5),.9,.4,9.4,'steel',BLK,dens=.7)
r.flat(DN(O.at((X0+X2)/2,.3+H,0)),X2-X0,2*Z,'poly','8d949c',dens=.25); r.flat(UP(O.at((X0+X2)/2,H+1.55,0)),X2-X0+2,2*Z+2,'poly','5d6268',tex=CON,dens=.4)
for F,L in ((O.at((X0+X2)/2,H+1.7,Z+.9),X2-X0+3),(O.at((X0+X2)/2,H+1.7,-Z-.9,RY(pi)),X2-X0+3),(O.at(X0-.9,H+1.7,0,RY(-pi/2)),2*Z+3),(O.at(X2+.9,H+1.7,0,RY(pi/2)),2*Z+3)): r.block(F,L,1.9,.7,'poly',BLK,dens=.45,tex=STL)
# helipad on the roof
ringline(-17,0,10.4,11.2,YEL,H+1.58,56); P=UP(O.at(-17,H+1.57,0)); [r.flat(P.at(x,0,.01),1.3,9.4,'poly',WHI,dens=.6) for x in (-2.9,2.9)]; r.flat(P.at(0,0,.012),4.6,1.3,'poly',WHI,dens=.6)
for a in np.linspace(0,2*pi,13)[:-1]: r.lathe(UPZ(O.at(-17+12*math.cos(a),H+1.56,12*math.sin(a))),[(.32,0),(.32,.2),(0,.3)],'poly','6fd0ff',n=8)
for x,z,w,d,h in ((26,-12,9,6,3.6),(40,-10,6,8,2.8),(48,8,5,5,2.4)): r.box(O.at(x,H+1.5+h/2,z),w,h,d,.15,'steel','8f959b',tex=STL,dens=.5); [r.block(O.at(x,H+1.7+k*.5,z+d/2+.05),w*.8,.12,.1,'steel','3a3e44',dens=.4) for k in range(1,int(h/.5)-1)]
# ---- front: fins and glass before the hall, portal of the garage
for x in np.arange(X0,X1+.1,(X1-X0)/8): r.block(O.at(x,.3+H/2,Z+.35),.5,H,1.3,'steel',BLK,skip='bt',dens=.5,tex=STL)
for y in (.55,10.6,H): r.block(O.at((X0+X1)/2,.3+y-.2,Z+.1),X1-X0,.42,.7,'steel',BLK,dens=.5)
g=(X1-X0)/8
for i in range(8):
    x=X0+g*(i+.5); door=i in (3,4)
    r.pane(O.at(x,.3+(12.8 if door else H/2),Z),g-.5,4. if door else H-1,.12,'9fc4dc',.72)
r.block(O.at(X0+g*4,.3+10.9,Z+2.6),2*g+1,.5,5,'steel',BLK,dens=.7); r.panel(DN(O.at(X0+g*4,.3+10.6,Z+2.6)),2*g-2,.5,'dbe9ff',1.6)
for x in (X1,X2): r.block(O.at(x,.3+H/2,Z+.4),1.2,H,1.6,'poly',YEL,skip='bt',dens=.8,tex=lambda X,Y,c,w,h:np.where((((X+Y)/1.4)%1<.5)[...,None],np.array(hexc('15171a')),np.array(hexc(YEL))))
r.block(O.at((X1+X2)/2,.3+H-1.3,Z+.3),X2-X1,2.8,1.2,'steel',BLK,dens=.6,tex=STL); r.letters(O.at((X1+X2)/2,.3+H-2.1,Z+.92),'ГАРАЖ','Oswald:bold',1.5,.12,'poly',WHI,dens=1.)
r.block(O.at(-17,H+4.1,Z+1.2),36,6.2,.5,'steel',BLK,dens=.45,tex=STL); [r.block(O.at(-17+x,H+2.,Z+.9),.5,2.6,.6,'steel',BLK) for x in (-15,-5,5,15)]
r.letters(O.at(-12.6,H+2.2,Z+1.46),'SWAT','Oswald:bold',4.3,.35,'poly',WHI,side=('poly','c8ccd2'),dens=1.); shield(O.at(-29.2,H+4.1,Z+1.46),1.15,.3,'1f4fae','d8dce2'); r.letters(O.at(-29.2,H+3.05,Z+1.79),'9','Oswald:bold',2.2,.1,'poly',WHI,dens=1.2)
for y in (H+1.2,H+7.0): r.neon.append(dict(p=[-17,round(y,3),round(Z+1.5,3)],r=np.eye(3).ravel().tolist(),s=[36,.14,.12],c='3f8cff'))
r.neon.append(dict(p=[round((X1+X2)/2,3),round(H-2.5,3),round(Z+1.,3)],r=np.eye(3).ravel().tolist(),s=[X2-X1-3,.12,.12],c='3f8cff'))
# ---- the arms wall: dark panel, lit rows, everything the squad carries
W=O.at(-17,.33,-Z+.32); r.block(W.at(0,6.6,.12),40,11.2,.24,'poly','505a66',skip='kb',dens=.7); [r.block(W.at(x,6.6,.3),.18,11.2,.16,'steel','4b525b',dens=.6) for x in (-20,-10,0,10,20)]
for y in (4.0,7.4,10.8): r.block(W.at(0,y-1.35,.55),39.4,.1,.5,'steel','2f7bff' if False else '3a4149',dens=.7); r.neon.append(dict(p=[-17,round(.33+y+1.62,3),round(-Z+.32+.42,3)],r=np.eye(3).ravel().tolist(),s=[39,.08,.08],c='9cc4ff'))
row=[['rifle','rifle','smg','rifle','rifle','smg','rifle'],['shotgun','polar','shotgun','tigr','shotgun'],['netgun','pistol','netgun','pistol','netgun','pistol','netgun','pistol','netgun','pistol']]
for names,y,k in ((row[1],10.8,1.15),(row[0],7.4,1.1),(row[2],4.0,1.25)):
    xs=np.linspace(-17.6,17.6,len(names))
    for n,x in zip(names,xs): puthung(r,n,x,y,W.at(0,0,.24),1,900,scale=k,dens=1.5)
r.letters(W.at(0,12.7,.3),'UNIT 9  •  ОРУЖЕЙНАЯ' if False else 'ОРУЖЕЙНАЯ','Oswald:bold',1.1,.08,'poly',WHI,dens=1.)
CT=O.at(-17,.33,-Z+4.4); r.box(CT.at(0,1.5,0),34,3.,2.2,.08,'poly','1d2126',tex=STL,dens=.7); r.box(CT.at(0,3.1,0),34.6,.22,2.6,.05,'steel','6e757d',tex=STL,dens=.9); r.solid(CT.at(0,1.6,0),34,3.2,2.2)
for i,x in enumerate((-13,-8,-2,4,9.5,14)): (lay(r,('rifle','netgun','smg','pistol','shotgun','netgun')[i],CT.at(x,3.22,0),0,700,scale=1.05,dens=1.8) if i%2==0 or i==1 else r.box(CT.at(x,3.5,0),1.7,.6,1.1,.05,'poly','4b5236',dens=1.2))
# helmets and vests on the counter's end
def helmet(F,col='1b1e22'): r.lathe(UPZ(F),[(.62,0),(.66,.25),(.6,.62),(.38,.9),(0,.98)],'poly',col,n=20,dens=1.3); r.block(F.at(0,.34,.62),.9,.34,.12,'steel','2f6fd8' if False else '35404c',dens=1.2)
# ---- lockers along the left wall
L=Frame((X0+.25,.33,-3.),RY(pi/2))
for i in range(9):
    F=L.at(-14+i*3.1,0,1.1); r.box(F.at(0,4.,0),2.95,8.,2.1,.05,'steel','33506e' if i%2 else '2c4560',tex=STL,dens=.8); r.flat(F.at(0,4.1,1.07),2.5,7.4,'poly','3d5f82' if i%2 else '365474',dens=.9); r.block(F.at(.95,4.2,1.12),.14,.8,.12,'steel','c9cfd6',dens=1.2); [r.block(F.at(0,6.9-k*.22,1.09),1.5,.07,.04,'poly','0f1317',dens=.9) for k in range(4)]; card(r,F.at(-.5,5.6,1.09),1.1,.42,('МОРС','ВЕГА','РОУЗ','КЕЙН','ДЖОНС','ГРАНТ','ХАН','ЛИ','ФОКС')[i]); helmet(F.at(0,8.05,0))
r.solid(L.at(-1.6,4.,1.1),27.9,8.,2.1); BN=L.at(-1.6,0,5.4); r.box(BN.at(0,1.5,0),22,.3,1.7,.06,'wood','7a5638',tex='ph:Wood067:5:0:.4',dens=1.); [r.block(BN.at(x,.7,0),.3,1.4,1.4,'steel',BLK) for x in (-9,0,9)]; r.solid(BN.at(0,.8,0),22,1.6,1.7)
# ---- table with the city: a dark slab, streets of light
T=O.at(-17,.33,4.); r.box(T.at(0,1.5,0),9.6,3.,5.6,.1,'poly','15181c',tex=STL,dens=.9); r.box(T.at(0,3.05,0),10.4,.22,6.4,.06,'steel','2a2f36',dens=1.)
im=np.zeros((300,520,3)); im[:]=hexc('07131f'); q=np.random.default_rng(2)
for gx in range(8,520,46): cv2.line(im,(gx,0),(gx,300),hexc('1e6fd0').tolist() if hasattr(hexc('1e6fd0'),'tolist') else hexc('1e6fd0'),2)
for gy in range(6,300,24): cv2.line(im,(0,gy),(520,gy),tuple(float(v) for v in hexc('15507f')),1)
for _ in range(150): a,b=int(q.integers(0,510)),int(q.integers(0,290)); cv2.rectangle(im,(a,b),(a+int(q.integers(4,14)),b+int(q.integers(4,10))),tuple(float(v) for v in hexc(['1f5f94','2b86c9','0f3c60'][int(q.integers(0,3))])),-1)
cv2.rectangle(im,(236,60),(292,190),tuple(float(v) for v in hexc('1c7a4a')),-1); [cv2.circle(im,p,9,tuple(float(v) for v in hexc('ff4a3a')),-1,cv2.LINE_AA) for p in ((120,210),(390,90))]; cv2.circle(im,(120,210),20,tuple(float(v) for v in hexc('ff4a3a')),2,cv2.LINE_AA)
r.flat(UP(T.at(0,3.18,0)),9.4,5.4,'poly','ffffff',tex=image(im),dens=2.4); r.P[-1]['emt']=1.6; r.solid(T.at(0,1.6,0),9.8,3.2,5.8); r.mark('table',(-17,3.4,8.2),pi)
# ---- the wall of screens beside the door to the garage
S=Frame((X1-.32,.33,3.),RY(-pi/2)); r.block(S.at(0,7.4,.1),17,8.4,.2,'poly','101317',skip='k',dens=.6)
for i in range(3):
    for j in range(2):
        a=np.zeros((180,300,3)); a[:]=hexc(('0b1a2a','13202b','0d1b16')[(i+j)%3]); q=np.random.default_rng(i*3+j)
        if (i+j)%3==0: pts=np.stack([np.linspace(8,292,24),110-60*np.abs(np.sin(np.linspace(0,5,24)+i))-q.uniform(0,20,24)],1).astype(int); cv2.polylines(a,[pts],False,(.25,.7,1.),3,cv2.LINE_AA); [cv2.line(a,(0,y),(300,y),(.12,.2,.28),1) for y in range(20,180,30)]
        elif (i+j)%3==1: a[:]=.16; cv2.rectangle(a,(0,95),(300,180),(.28,.29,.31),-1); [cv2.rectangle(a,(x,20+int(q.integers(0,30))),(x+38,96),(.2+.1*q.random(),)*3,-1) for x in range(4,300,46)]; cv2.rectangle(a,(130,110),(190,138),(.8,.2,.16),-1); cv2.rectangle(a,(118,98),(202,150),(1,.3,.2),2)
        else: [cv2.line(a,(x,0),(x,180),(.1,.4,.25),1) for x in range(0,300,25)]; [cv2.line(a,(0,y),(300,y),(.1,.4,.25),1) for y in range(0,180,25)]; cv2.circle(a,(150,90),64,(.2,.9,.5),2,cv2.LINE_AA); cv2.circle(a,(186,64),6,(1,.4,.3),-1,cv2.LINE_AA); cv2.line(a,(150,90),(196,44),(.4,1,.6),2,cv2.LINE_AA)
        F=S.at(-5.5+i*5.5,9.4-j*4.,.24); r.box(F,5.3,3.7,.2,.03,'steel','0b0c0e',dens=.7); r.flat(F.at(0,0,.12),5.05,3.45,'poly','ffffff',tex=image(a[::-1]) if False else image(a),dens=1.7); r.P[-1]['emt']=1.5
DS=S.at(0,0,3.); r.box(DS.at(0,2.85,0),16,.24,2.8,.05,'steel','2a2f36',tex=STL,dens=.8); [r.block(DS.at(x,1.4,0),.3,2.8,2.4,'steel',BLK) for x in (-7.6,0,7.6)]; r.solid(DS.at(0,1.5,0),16,3,2.8)
for x in (-5,0,5): r.box(DS.at(x,3.06,.5),1.9,.12,.7,.03,'poly','1a1c20',dens=1.2); G_=DS.at(x,0,3.); r.box(G_.at(0,1.9,0),1.9,.35,1.8,.08,'poly','1b1f25',tex='ph:Leather026:2:0:.1',dens=1.); r.box(G_.at(0,3.3,.85),1.8,2.4,.3,.08,'poly','1b1f25',tex='ph:Leather026:2:0:.1',dens=1.); r.lathe(UPZ(G_),[(.9,0),(.9,.12),(.12,.3),(.12,1.7)],'steel','55595f',n=14,dens=.7)
# ---- front desk
D=O.at(-31.5,.33,12.5); r.box(D.at(0,1.75,0),12,3.5,2.6,.1,'poly','1b2027',tex=STL,dens=.9); r.box(D.at(0,3.62,0),12.8,.26,3.3,.06,'wood','6b4a30',tex='ph:Wood067:6:0:.35',dens=1.1); r.neon.append(dict(p=[-31.5,round(.33+.35,3),round(12.5+1.36,3)],r=np.eye(3).ravel().tolist(),s=[11.6,.1,.06],c='3f8cff')); r.letters(D.at(0,1.5,1.31),'UNIT 9','Oswald:bold',1.25,.06,'poly',WHI,dens=1.2); r.solid(D.at(0,1.9,0),12.6,3.8,2.9)
r.box(D.at(-3.6,4.2,-.2,RY(.3)),2.,1.3,.14,.03,'steel','0e0f11',dens=1.); r.box(D.at(3.8,3.9,.2),1.2,.4,.9,.05,'poly','2a2d32',dens=1.2); r.mark('desk',(-31.5,.33,9.6),0); r.mark('join',(-31.5,3.4,15.4),pi)
r.mark('arms',(-17,3.4,-13.6),0); r.mark('locker',(-39.6,3.4,-4),pi/2); r.mark('spawn',(-17,3.4,13),0); r.mark('bay1',(X1+12,.4,-2),pi); r.mark('bay2',(X1+32,.4,-2),pi); r.mark('garage',(X1+22,3.4,8),0); r.mark('pad',(-17,H+1.7,0),0); r.mark('jail',(4,3.4,-13),pi)
# ranks on the back wall of the hall, right of the arms
RK=O.at(6.6,.33,-Z+.32); r.block(RK.at(0,7.,.1),9.4,10.,.2,'poly','161a1f',skip='k',dens=.6)
for i,(n,c) in enumerate((('КОМАНДИР','f2c14a'),('КАПИТАН','d9dde2'),('ЛЕЙТЕНАНТ','d9dde2'),('СЕРЖАНТ','9fb4c8'),('СТАРШИЙ БОЕЦ','9fb4c8'),('БОЕЦ','7d8c9c'),('СТАЖЁР','7d8c9c'))): shield(RK.at(-3.6,11.0-i*1.33,.22),.2,.05,c); r.letters(RK.at(-2.7,10.75-i*1.33,.21),n,'Oswald:bold',.62,.03,'poly',c,centre=False,dens=1.)
# ---- garage: tool wall, cabinets, tyres, hose, light bars
GW=O.at((X1+X2)/2,.33,-Z+.3)
for x,c in ((-14,'8a2a22'),(-9.6,'8a2a22'),(10,'2c4560')): r.box(GW.at(x,2.4,1.2),4.,4.8,2.2,.08,'steel',c,tex=STL,dens=.9); [r.block(GW.at(x,.9+k*.95,2.34),3.4,.1,.08,'steel','c9cfd6',dens=.9) for k in range(4)]; r.solid(GW.at(x,2.4,1.2),4,4.8,2.2)
for x in (0,3.): [r.lathe(Frame(GW.at(x,1.0+k*1.02,1.8).p,RX(-pi/2)),[(.7,-.45),(1.28,-.45),(1.42,-.3),(1.42,.3),(1.28,.45),(.7,.45),(.7,-.45)],'poly','17181a',n=22,dens=.8) for k in range(3)]; r.solid(GW.at(x,1.6,1.8),2.8,3.2,2.8)
r.block(GW.at(-12,8.2,.1),13,4.,.16,'poly','2a2e34',skip='k',dens=.6); [r.block(GW.at(-17+i*1.25,8.2+.6*math.sin(i*2.1),.26),.22,1.7+.7*math.sin(i*1.3),.14,'steel','b9bfc6',dens=.8) for i in range(9)]
for x in (X1+11.6,X1+31.6):
    for z in (-9,9): r.panel(DN(O.at(x,.3+H-.6,z)),1.2,9,'f2f6ff',7.5)
for i in range(5): r.panel(DN(O.at(X0+6+i*11.2,.3+H-.4,0)),1.,32,'eef4ff',6.5)
for x in np.linspace(-33,-1,5): r.spot((x,.3+H-1.2,-Z+8.),(x,6.4,-Z+.3),'fff4e2',420,34,.7)
for z in (-14,-6,2): r.spot((X0+9,.3+H-1.2,z),(X0+.4,4.6,z),'fff4e2',260,34,.7)
for p,rg,b in (((-34,12,8),30,.8),((-17,12,-6),32,.9),((0,12,6),30,.8),((24,12,0),30,.7),((44,12,0),30,.7)): r.bulb(p,'e6efff',rg,b)
r.bulb((-17,14,27),'bcd4ff',30,.9,night=True); r.bulb((34,13,27),'bcd4ff',30,.8,night=True)
# plants by the door, solids of the shell
for x in (X0+g*3-1.2,X0+g*5+1.2): r.box(O.at(x,1.2,Z+3.4),2.6,1.8,2.6,.1,'poly','2a2e34',dens=.8); plant(r,O.at(x,1.9,Z+3.4),4.,int(x)%7,pot='2a2e34')
r.solid(O.at((X0+X2)/2,-.05,0),X2-X0+6,.7,2*Z+6); r.solid(O.at((X0+X2)/2,.3+H/2,-Z-.15),X2-X0+1,H,.8); r.solid(O.at(X0-.15,.3+H/2,0),.8,H,2*Z); r.solid(O.at(X2+.15,.3+H/2,0),.8,H,2*Z); r.solid(O.at((X0+X2)/2,H+.9,0),X2-X0+2,1.3,2*Z+2)
r.solid(O.at(X1,.3+H/2,6),.8,H,30); r.solid(O.at(X1,.3+H/2,-19.5),.8,H,3); r.solid(O.at(X1,.3+12.1,-13.5),.8,5.8,9); r.solid(O.at(X0+g*1.5,.3+H/2,Z+.1),g*3,H,.8); r.solid(O.at(X0+g*6.5,.3+H/2,Z+.1),g*3,H,.8); r.solid(O.at(X2,.3+H/2,Z+.3),1.2,H,1.6); r.solid(O.at((X1+X2)/2,.3+H-1.3,Z+.3),X2-X1,2.8,1.2)
r.sky=(1.05,1.06,1.10); plain=lambda x:np.clip(np.maximum(x,0)**(1/2.2),0,1)
r.bake(dens=7 if quick else 12,pages=5 if quick else 8,rays=36 if quick else 140,bounces=1 if quick else 2,expo=1.15,tone=plain); r.out()
V=[r.view(a,b,f,960,540) for a,b,f in (((10,16,78),(0,6,0),60),((-36,7,17),(-6,6,-14),84),((8,7,14),(-34,5,-8),84),((34,9,40),(34,5,-6),62))]
cv2.imwrite('/home/claude/work/unit9.jpg',np.vstack([np.hstack(V[:2]),np.hstack(V[2:])])[...,::-1])
