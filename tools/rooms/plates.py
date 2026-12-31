"""NEW YORK PLATE OFFICE (R147, module Tags): the police office where a car gets its number plates, on a green lot of its own. Left a hall behind glass: a counter of
three windows, benches, a queue board, a wall of plates. Right a drive-in bay with the press that stamps them, open to the street. One walks and drives in from the
street, so only colour and shade are baked, lamps of the game do the rest. z+ looks at the street. python3 plates.py [--quick]"""
import sys; quick='--quick' in sys.argv; sys.argv=['x']; sys.path[:0]=['/home/claude/rooms','/home/claude/ai-startup-sit/tools/cars','/home/claude/tools','/home/claude/ai-startup-sit/tools/guns']
from props import *
r=Room('hq_plates',eye=(0,9,54)); O=Frame(); rs=np.random.RandomState(11); pi=math.pi
CON='ph:Concrete034:14:0:.35'; STL='ph:Metal046B:5:0:.25'; WOD='ph:Wood067:5:0:.35'; MAR='ph:Marble014:9:0:.35'; LEA='ph:Leather026:2:0:.1'
BLK,GRA,NAV,BLU,WHI,YEL,GLD='17191d','3b424c','15233b','2f6fd8','eef1f5','f2b233','d9b25a'
X0,X1,X2,Z,H=-40.,4.,40.,22.,15.  # hall X0..X1, bay X1..X2, depth +-Z
FY=.33; UPZ=lambda F:Frame(F.p,F.R@RX(-pi/2))
SH=np.array([(0,-2.3),(1.75,-.9),(1.9,1.35),(1.05,1.55),(0,2.05),(-1.05,1.55),(-1.9,1.35),(-1.75,-.9)])
def shield(F,s,d,col,edge=None):
    if edge: r.solidpoly(F,np.array(earcut([tuple(p) for p in SH*s*1.12])),[SH*s*1.12],d*.6,'steel',edge,dens=1.2)
    r.solidpoly(F.at(0,0,.01),np.array(earcut([tuple(p) for p in SH*s])),[SH*s],d,'poly',col,dens=1.2)
def star(F,s,d,col): t=np.array([(math.sin(k*pi/5)*(s if k%2==0 else s*.42),math.cos(k*pi/5)*(s if k%2==0 else s*.42)) for k in range(10)]); r.solidpoly(F,np.array(earcut([tuple(p) for p in t[::-1]])),[t[::-1]],d,'steel',col,dens=1.4)
def tag(F,w,text,kind='us',dens=3.): # a plate on a wall: its own drawing, no real state
    h=w/2 if kind=='us' else w/4.64; W_,H_=(400,200) if kind=='us' else (464,100)
    bg,ink={'us':('f3c64a','15305e'),'ru':('f4f5f2','15161a'),'blue':('dfe9f6','1b3f86'),'dark':('15161a','e8c050')}.get(kind,('f4f5f2','15161a')); it=[]
    fs=min(104,int(620/max(1,len(text)))); it=[]
    if kind!='ru' : fs=min(fs,96)
    if kind=='us': it=[(text,200,148,fs,ink,'Oswald:bold'),('NEW YORK',200,42,30,ink,'Oswald:bold')]
    elif kind=='ru': it=[(text[:-2],194,76,72,ink,'Oswald:bold'),(text[-2:],424,54,44,ink,'Oswald:bold'),('RUS',424,88,20,ink,'Oswald:bold')]
    else: it=[(text,232,76,min(80,int(620/len(text))),ink,'Oswald:bold')]
    im=words(W_,H_,bg,it); im=np.asarray(im).copy(); cv2.rectangle(im,(4,4),(W_-5,H_-5),tuple(float(v) for v in hexc(ink)),3)
    if kind=='ru': cv2.line(im,(386,6),(386,94),tuple(float(v) for v in hexc(ink)),3)
    r.box(F.at(0,0,.03),w,h,.06,.02,'steel',bg,dens=.8); r.flat(F.at(0,0,.065),w*.985,h*.97,'poly','ffffff',tex=image(im),dens=dens)
# ---- floors
r.flat(UP(O.at((X0+X2)/2,.30,0)),X2-X0+6,2*Z+6,'poly','8d9196',tex=CON,dens=.4)
for F,L in ((O.at((X0+X2)/2,0,Z+3),X2-X0+6),(O.at((X0+X2)/2,0,-Z-3,RY(pi)),X2-X0+6),(O.at(X0-3,0,0,RY(-pi/2)),2*Z+6),(O.at(X2+3,0,0,RY(pi/2)),2*Z+6)): r.flat(F,L,.6,'poly','6c7076',tex=CON,dens=.3)
def tiles(X,Y,c,w,h): # large porcelain slabs with a darker band
    x,y=X*(X1-X0-1)/3.,Y*(2*Z-1)/3.; e=np.minimum(np.minimum(x%1,1-x%1),np.minimum(y%1,1-y%1)); a=np.floor(x)*12.99+np.floor(y)*78.2; t=(np.sin(a)*43758.5)%1; im=np.ones((h,w,3))*np.array(hexc('c9cdd2')); im*=(.93+.09*t)[...,None]; im[e<.012]=hexc('7f858c')
    b=(np.floor(y)==9)|(np.floor(x)==2); im[b&(e>=.012)]=np.array(hexc('27436f'))*.95; return np.clip(im,0,1).astype(np.float32)
r.flat(UP(O.at((X0+X1)/2,FY,0)),X1-X0-1,2*Z-1,'poly','c9cdd2',tex=tiles,dens=1.05); r.flat(UP(O.at((X1+X2)/2,FY,0)),X2-X1-1,2*Z-1,'poly','656c74',tex=CON,dens=.9)
BX=(X1+X2)/2+1. # the bay: stripes, a box for the car, an arrow, wheel stops
for sx in (-1,1): r.flat(UP(O.at(BX+sx*6.4,FY+.015,1)),.4,34,'poly',YEL,dens=.6)
r.flat(UP(O.at(BX,FY+.015,-11.6)),13.2,.4,'poly',YEL,dens=.6)
haz=lambda X,Y,c,w,h:np.where((((X*w+Y*h)/max(8.,h*.9))%1<.5)[...,None],np.array(hexc('15171a')),np.array(hexc(YEL)))
r.flat(UP(O.at(BX,FY+.016,17.6)),13.2,1.1,'poly',YEL,tex=haz,dens=1.); r.flat(UP(O.at(BX,FY+.016,-12.6)),13.2,1.1,'poly',YEL,tex=haz,dens=1.)
r.letters(UP(O.at(BX,FY+.02,13.2)),'POLICE','Oswald:bold',2.3,.012,'poly',WHI,dens=.8); r.box(O.at(BX,FY+.22,-10.4),10.5,.5,.7,.1,'poly',YEL,dens=.8)
# ---- the shell
def wall(F,w,h,col,dens=.45,step=7.):
    r.flat(F.at(0,h/2,0),w,h,'poly',col,tex=CON,dens=dens); n=int(w/step)
    for i in range(1,n): r.block(F.at(-w/2+w*i/n,h/2,.03),.12,h,.08,'poly','0e0f11',skip='kbt',dens=.4)
wall(Frame(((X0+X2)/2,.3,-Z-.5),RY(pi)),X2-X0+1,H+1.4,GRA); wall(Frame((X0-.5,.3,0),RY(-pi/2)),2*Z+1,H+1.4,GRA); wall(Frame((X2+.5,.3,0),RY(pi/2)),2*Z+1,H+1.4,GRA)
def inner(F,w,low,high,line=BLU,dens=.7): # inside: dark blue below, a line, light above
    r.flat(F.at(0,2.1,0),w,4.2,'poly',low,tex='ph:Plaster001:8:0:.2',dens=dens); r.block(F.at(0,4.3,.05),w,.28,.12,'poly',line,skip='k',dens=dens); r.block(F.at(0,.25,.06),w,.5,.14,'poly','101318',skip='kb',dens=dens); r.flat(F.at(0,(4.44+H)/2,0),w,H-4.44,'poly',high,tex='ph:Plaster001:9:0:.2',dens=dens)
HB=O.at((X0+X1)/2,.3,-Z+.2); BB=O.at((X1+X2)/2,.3,-Z+.2); LW=Frame((X0+.2,.3,0),RY(pi/2)); RW=Frame((X2-.2,.3,0),RY(-pi/2))
inner(HB,X1-X0,NAV,'cfd6df'); inner(BB,X2-X1,NAV,'c4cbd4',dens=.6); inner(LW,2*Z,NAV,'cfd6df'); inner(RW,2*Z,NAV,'c4cbd4',dens=.6)
for s,c in ((-1,'cfd6df'),(1,'c4cbd4')): # the wall between hall and bay: glass in the middle, a way through at the back
    F=Frame((X1+s*.3,.3,0),RY(s*pi/2)); a=lambda z:-s*z
    for z,w in ((17.5,9.),(-20.,4.)): F2=F.at(a(z),0,0); r.flat(F2.at(0,2.1,0),w,4.2,'poly',NAV,dens=.6); r.block(F2.at(0,4.3,.05),w,.28,.12,'poly',BLU,skip='k'); r.flat(F2.at(0,(4.44+H)/2,0),w,H-4.44,'poly',c,tex='ph:Plaster001:9:0:.2',dens=.6)
    F2=F.at(a(2.5),0,0); r.flat(F2.at(0,1.6,0),21,3.2,'poly',NAV,dens=.6); r.flat(F2.at(0,(11.6+H)/2,0),21,H-11.6,'poly',c,dens=.6); r.flat(F.at(a(-13),(9.6+H)/2,0),10,H-9.6,'poly',c,dens=.6)
r.pane(O.at(X1,.3+7.4,2.5,RY(pi/2)),21,8.4,.12,'a9c9de',.78); [r.block(O.at(X1,.3+7.4,z),.7,8.4,.35,'steel',BLK,dens=.7) for z in (13,6,-1,-8)]; [r.block(O.at(X1,.3+y,2.5),.8,.35,21.4,'steel',BLK,dens=.6) for y in (3.2,11.6)]
for z in (-8,-18): r.block(O.at(X1,.3+4.8,z),.9,9.6,.4,'steel',BLK,dens=.7)
r.block(O.at(X1,.3+9.7,-13),.9,.4,10.4,'steel',BLK,dens=.7)
r.flat(DN(O.at((X0+X2)/2,.3+H,0)),X2-X0,2*Z,'poly','b9c0c8',dens=.3); r.flat(UP(O.at((X0+X2)/2,H+1.55,0)),X2-X0+2,2*Z+2,'poly','5d6268',tex=CON,dens=.35)
for F,L in ((O.at((X0+X2)/2,H+1.7,Z+.9),X2-X0+3),(O.at((X0+X2)/2,H+1.7,-Z-.9,RY(pi)),X2-X0+3),(O.at(X0-.9,H+1.7,0,RY(-pi/2)),2*Z+3),(O.at(X2+.9,H+1.7,0,RY(pi/2)),2*Z+3)): r.block(F,L,1.9,.7,'poly',NAV,dens=.5); r.block(F.at(0,-.35,.37),L,.16,.06,'steel','8fb4ff',skip='k',dens=.5)
for x,z,w,d,h in ((22,-10,9,6,3.2),(-24,-12,6,8,2.6)): r.box(O.at(x,H+1.5+h/2,z),w,h,d,.15,'steel','8f959b',tex=STL,dens=.4)
# ---- the front: glass between dark fins, the way in, the portal of the bay, the names
g=(X1-X0)/7
for i in range(8): r.block(O.at(X0+g*i,.3+H/2,Z+.35),.5,H,1.3,'steel',BLK,skip='bt',dens=.5)
for y in (.55,10.6,H): r.block(O.at((X0+X1)/2,.3+y-.2,Z+.1),X1-X0,.42,.7,'steel',BLK,dens=.5)
for i in range(7): x=X0+g*(i+.5); door=i==3; r.pane(O.at(x,.3+(12.8 if door else H/2),Z),g-.5,4. if door else H-1,.12,'a9c9de',.76)
r.block(O.at(X0+g*3.5,.3+10.9,Z+2.6),g+3,.5,5,'steel',NAV,dens=.7); r.panel(DN(O.at(X0+g*3.5,.3+10.6,Z+2.6)),g+1,.5,'dbe9ff',1.6)
for x in (X1,X2): r.block(O.at(x,.3+H/2,Z+.4),1.2,H,1.6,'poly',YEL,skip='bt',dens=.9,tex=haz)
r.block(O.at((X1+X2)/2,.3+H-1.3,Z+.3),X2-X1,2.8,1.2,'steel',NAV,dens=.6); r.letters(O.at((X1+X2)/2,.3+H-2.05,Z+.92),'ВЪЕЗД  •  УСТАНОВКА НОМЕРОВ','Oswald:bold',1.25,.12,'poly',WHI,dens=1.)
r.block(O.at(-18,H+4.0,Z+1.2),40,5.6,.5,'steel',NAV,dens=.45); [r.block(O.at(-18+x,H+2.,Z+.9),.5,2.6,.6,'steel',BLK) for x in (-16,-5,5,16)]
r.letters(O.at(-14.6,H+3.1,Z+1.46),'PLATE OFFICE','Oswald:bold',2.6,.3,'poly',WHI,side=('poly','c8ccd2'),dens=1.); r.letters(O.at(-14.6,H+1.75,Z+1.46),'РЕГИСТРАЦИЯ  •  НОМЕРА','Oswald:bold',.85,.12,'poly','bcd0f5',dens=1.2); shield(O.at(-32.6,H+4.1,Z+1.46),1.05,.3,'1f4fae',GLD); star(O.at(-32.6,H+4.2,Z+1.8),.95,.14,GLD)
for y in (H+1.2,H+6.8): r.neon.append(dict(p=[-18,round(y,3),round(Z+1.5,3)],r=np.eye(3).ravel().tolist(),s=[40,.14,.12],c='3f8cff'))
r.neon.append(dict(p=[round((X1+X2)/2,3),round(H-2.5,3),round(Z+1.,3)],r=np.eye(3).ravel().tolist(),s=[X2-X1-3,.12,.12],c='3f8cff'))
# ---- the counter: marble, walnut slats, three windows of glass, screens, lamps
CT=O.at((X0+X1)/2-3,FY,-Z+8.6); CW=30.
r.box(CT.at(0,1.7,0),CW,3.4,2.4,.08,'poly',NAV,dens=.8); r.box(CT.at(0,3.52,.1),CW+.8,.24,3.2,.06,'poly','e4e6ea',tex=MAR,dens=1.1); r.solid(CT.at(0,1.8,0),CW+.4,3.6,3.)
for i in range(60): r.block(CT.at(-CW/2+.25+i*.5,1.75,1.24),.26,3.1,.14,'wood','7d5637',tex=WOD,skip='kb',dens=.9)
r.neon.append(dict(p=[round(float(CT.p[0]),3),round(FY+.2,3),round(float(CT.p[2])+1.36,3)],r=np.eye(3).ravel().tolist(),s=[CW-.4,.1,.06],c='3f8cff'))
for i,x in enumerate((-10,0,10)):
    r.pane(CT.at(x,5.6,.5),7.2,3.8,.1,'cfe4f0',.8); [r.block(CT.at(x+s*3.7,5.6,.5),.16,4.,.2,'steel','c4cad1',dens=.9) for s in (-1,1)]; r.block(CT.at(x,7.6,.5),7.6,.22,.24,'steel','c4cad1',dens=.8)
    r.box(CT.at(x,8.22,.5),3.4,.95,.3,.06,'steel',BLK,dens=.8); r.flat(CT.at(x,8.22,.66),3.2,.8,'poly','ffffff',tex=image(words(430,125,'0f2a55',[('ОКНО %d'%(i+1),215,86,74,'ffffff','Oswald:bold')])),dens=2.); r.P[-1]['emt']=1.2
    r.box(CT.at(x-1.9,4.5,-.5,RY(.25)),1.9,1.25,.12,.03,'steel','0e0f11',dens=1.); r.lathe(UPZ(CT.at(x-1.9,3.64,-.5)),[(0,0),(.45,0),(.45,.06),(.07,.1),(.07,.6)],'steel','2a2d32',n=14); r.box(CT.at(x+1.6,3.7,.2,RY(-.1)),1.3,.06,.9,.02,'poly','f4f2ea',dens=1.6); r.box(CT.at(x+2.8,3.85,.3),.5,.4,.5,.1,'poly','2f6fd8',dens=1.3)
    tag(Frame(CT.at(x+.2,3.98,.8).p,CT.R@RX(-.5)),1.15,('NYC 2027','LIB 0701','BRK 4410')[i],'us',dens=4.)
r.mark('clerk1',tuple(CT([-10,0,-2.6])),0); r.mark('clerk2',tuple(CT([0,0,-2.6])),0); r.mark('clerk3',tuple(CT([10,0,-2.6])),0); r.mark('desk',tuple(CT([0,3.3,4.2])),pi)
# the wall behind it: the badge, the name, files
W=HB.at(-3,0,0); r.block(W.at(0,9.6,.1),30,8.4,.2,'poly','0f1c31',skip='k',dens=.8); r.ring(W.at(0,9.6,.2),29.4,7.8,.02,[(.07,0),(.07,.1),(-.07,.1),(-.07,0)],'steel',GLD,q=1,crease=20)
shield(W.at(0,10.4,.22),1.5,.3,'1f4fae',GLD); star(W.at(0,10.6,.56),1.35,.16,GLD); r.letters(W.at(-9.0,10.4,.24),'NEW YORK','Oswald:bold',1.3,.12,'steel','e6c777',dens=1.6); r.letters(W.at(9.0,10.4,.24),'PLATE OFFICE','Oswald:bold',1.3,.12,'steel','e6c777',dens=1.6)
r.letters(W.at(-9.0,8.9,.24),'ДЕПАРТАМЕНТ ТРАНСПОРТА','Oswald:bold',.55,.05,'poly','c3d2ec',dens=1.8); r.letters(W.at(9.0,8.9,.24),'ОТДЕЛ РЕГИСТРАЦИИ','Oswald:bold',.55,.05,'poly','c3d2ec',dens=1.8); [r.letters(W.at(x,7.3,.24),t,'Oswald:bold',.5,.05,'poly','8fa6cc',dens=1.8) for x,t in ((-9,'РОССИЙСКИЙ ОБРАЗЕЦ'),(9,'АМЕРИКАНСКИЙ ОБРАЗЕЦ'))]
tag(W.at(-10,6.3-.0,.24),0.01,'NY 0000','us',dens=.1) if False else None
for i in range(7): F=HB.at(-19.5+i*2.55 if i<2 else 9.0+(i-2)*2.5,0,.95); r.box(F.at(0,2.6,0),2.4,5.2,1.7,.04,'steel','5d6874',tex=STL,dens=.7); [(r.block(F.at(0,.75+k*1.28,.87),2.1,1.12,.05,'steel','6e7a87',skip='k',dens=.8),r.block(F.at(0,.95+k*1.28,.93),.7,.12,.08,'steel','c9cfd6',dens=.8)) for k in range(4)]
r.solid(HB.at(-18.2,2.6,.95),5,5.2,1.8); r.solid(HB.at(14.,2.6,.95),12.6,5.2,1.8)
# ---- the wall of plates on the left: the history of the office
r.block(LW.at(-2,8.6,.1),30,8.6,.2,'wood','4d3626',tex=WOD,skip='k',dens=.7); r.letters(LW.at(-2,12.0,.22),'СОБЕРИТЕ СВОЙ НОМЕР','Oswald:bold',.95,.06,'poly',WHI,dens=1.3)
T=(('NYD 0','us'),('NYC 1','blue'),('BIG APL','us'),('А777АА77','ru'),('TAXI 88','dark'),('М001ММ99','ru'),('BRNX 47','us'),('К555КХ78','ru'),('GOLD','dark'),('QNS 211','blue'),('В010ВВ50','ru'),('HARLEM','us'),('О123ОО77','ru'),('SOHO 9','dark'),('E 42 ST','blue'),('Т999ТТ97','ru'),('BWAY','us'),('LONG IS','blue'),('Н007НН77','ru'),('RIVER 3','us'))
x,y,q=-13.4,10.6,0
for i,(t,k) in enumerate(T):
    w=2.5 if k!='ru' else 4.0
    if x+w>13.6: x=-13.4+(.7 if q%2==0 else 0); y-=1.62; q+=1
    tag(LW.at(-2+x+w/2,y,.22,RZ(float(rs.uniform(-.03,.03))) if 'RZ' in globals() else np.eye(3)),w,t,k,dens=3.2); x+=w+.45
# benches, the queue board, a machine for tickets, plants
for z in (3.,9.):
    B=O.at(-24,FY,z)
    for i in range(6): G=B.at(-7.5+i*3.0,0,0); r.box(G.at(0,1.55,0),2.6,.3,2.1,.1,'poly','2f5fae',tex=LEA,dens=1.); r.box(G.at(0,2.9,1.0,RX(.14)),2.6,2.3,.28,.1,'poly','2f5fae',tex=LEA,dens=1.)
    r.block(B.at(0,1.25,0),17.6,.24,.5,'steel','b9bfc6',dens=.8); [r.block(B.at(x,.6,0),.3,1.2,1.9,'steel','b9bfc6',dens=.8) for x in (-7.5,0,7.5)]; r.solid(B.at(0,1.4,.2),17.8,2.8,2.6)
Q=O.at(-24,.3+H-3.4,-6.4); r.box(Q,11,3.6,.5,.08,'steel',BLK,dens=.7); r.flat(Q.at(0,0,.27),10.6,3.2,'poly','ffffff',tex=image(words(660,200,'071425',[('А 104   >   ОКНО 1',330,64,52,'8fd0ff','Oswald:bold'),('Б 031   >   ОКНО 2',330,122,52,'ffffff','Oswald:bold'),('В 009   >   БОКС',330,180,52,'ffd36a','Oswald:bold')])),dens=2.2); r.P[-1]['emt']=1.7; [r.block(Q.at(s*4,2.6,0),.14,1.8,.14,'steel',BLK) for s in (-1,1)]
K=O.at(-6.4,FY,13.6,RY(pi+.5)); r.box(K.at(0,2.4,0),1.9,4.8,1.3,.12,'poly','e9ecef',dens=1.); r.flat(K.at(0,3.6,.66),1.4,1.3,'poly','ffffff',tex=image(words(140,130,'123a7a',[('ТАЛОН',70,58,34,'ffffff','Oswald:bold'),('НАЖМИТЕ',70,100,22,'bcd4ff','Oswald:bold')])),dens=3.); r.P[-1]['emt']=1.4; r.solid(K.at(0,2.4,0),1.9,4.8,1.3)
for x,z,s in ((-37.2,18.6,2),(1.2,18.6,5),(-37.2,-8.6,3)): r.box(O.at(x,FY+.9,z),2.4,1.8,2.4,.1,'poly','2a2e34',dens=.8); plant(r,O.at(x,FY+1.6,z),4.4,s,pot='2a2e34'); r.solid(O.at(x,2.4,z),2.4,4.8,2.4)
# ---- the bay: the press, a bench, blanks on hooks, tyres, a lit frame over the car, screens
P_=O.at(X2-6.4,FY,-13.4,RY(-pi/2)); r.box(P_.at(0,1.6,0),6.,3.2,4.,.1,'steel','2c4c80',tex=STL,dens=.9); r.box(P_.at(0,3.35,0),6.4,.3,4.4,.05,'steel','8d949c',tex=STL,dens=.9); [r.lathe(UPZ(P_.at(sx*2.3,3.5,-.6)),[(.28,0),(.28,4.),(0,4.)],'steel','c9cfd6',n=16) for sx in (-1,1)]; r.box(P_.at(0,7.6,-.6),6.,1.5,2.2,.1,'steel','2c4c80',tex=STL,dens=.9); r.box(P_.at(0,5.6,-.6),4.,1.1,1.7,.06,'steel','d8a62e',dens=1.); r.lathe(UPZ(P_.at(0,6.1,-.6)),[(.45,0),(.45,1.2)],'steel','e3e6ea',n=18)
r.letters(P_.at(0,7.25,.52),'ПРЕСС','Oswald:bold',.75,.05,'poly',WHI,dens=1.4); tag(UP(P_.at(0,3.55,.2)),2.9,'А777АА77','ru',dens=4.); r.solid(P_.at(0,4.,-.2),6.4,8.2,4.4); r.mark('press',tuple(P_([0,3.3,4.4])),pi/2)
BN=RW.at(-2.,0,0) if False else Frame((X2-1.9,.33,3.),RY(-pi/2)); r.box(BN.at(0,3.1,0),14,.35,3.,.05,'wood','8a6240',tex=WOD,dens=1.); [r.block(BN.at(x,1.5,0),.4,3.,2.6,'steel','3a4149',dens=.7) for x in (-6.4,0,6.4)]; r.solid(BN.at(0,1.6,0),14,3.2,3.)
for k in range(5): tag(UP(BN.at(-5.+k*.05,3.32+k*.07,0,RY(.02*k))),2.4,'NYC 000','us',dens=2.)
for k in range(4): tag(UP(BN.at(-1.2,3.32+k*.07,.1,RY(-.03*k))),3.4,'В010ВВ50','ru',dens=2.2)
r.box(BN.at(3.4,3.9,-.2),1.8,1.2,1.4,.06,'steel','9a2f26',dens=1.); r.lathe(UPZ(BN.at(5.6,3.3,.2)),[(0,0),(.4,0),(.4,.9),(.34,.95),(.34,.1),(0,.1)],'steel','c9cfd6',n=16)
r.block(BN.at(0,8.2,-1.45),14.6,6.,.16,'poly','2a2f36',skip='k',dens=.7)
for i in range(4):
    for j in range(2): tag(BN.at(-5.3+i*3.5,9.7-j*2.0,-1.34),2.7,(('QNS 777','LIB 1886','WALL ST','HUD 220'),('BRK 101','NYD 147','PARK 5','ELLIS 1'))[j][i],('us','blue','dark','us')[(i+j)%4],dens=2.8)
[r.block(BN.at(-6.+i*1.35,6.3+.2*math.sin(i*2.),-1.3),.2,1.5+.5*math.sin(i*1.4),.14,'steel','b9bfc6',dens=.8) for i in range(10)]
for i in range(3): [r.lathe(Frame(BB.at(-14+i*3.2,1.0+k*1.02,1.9).p,RX(-pi/2)),[(.7,-.45),(1.28,-.45),(1.42,-.3),(1.42,.3),(1.28,.45),(.7,.45),(.7,-.45)],'poly','17181a',n=22,dens=.7) for k in range(3 if i<2 else 2)]
r.solid(BB.at(-10.8,1.6,1.9),9.4,3.2,2.8); S=BB.at(1,0,0); r.block(S.at(0,9.2,.1),20,7.6,.2,'poly','0f1c31',skip='k',dens=.8); r.ring(S.at(0,9.2,.2),19.4,7.,.02,[(.07,0),(.07,.1),(-.07,.1),(-.07,0)],'steel',GLD,q=1,crease=20)
shield(S.at(-6.8,9.9,.22),1.1,.25,'1f4fae',GLD); star(S.at(-6.8,10.05,.5),1.,.14,GLD); r.letters(S.at(2.6,9.9,.24),'БОКС ОСМОТРА','Oswald:bold',1.25,.12,'poly',WHI,dens=1.4); r.letters(S.at(2.6,8.4,.24),'ОСТАНОВИТЕСЬ НА РАЗМЕТКЕ','Oswald:bold',.6,.05,'poly','ffd36a',dens=1.6); r.letters(S.at(2.6,7.1,.24),'НОМЕР ВЫБИВАЮТ ПРИ ВАС','Oswald:bold',.52,.05,'poly','c3d2ec',dens=1.6)
for sx in (-1,1): # the lit frame
    for z in (-7.,0.,7.): r.panel(DN(O.at(BX+sx*4.4,.3+H-.5,z)),.8,5.6,'f2f6ff',10.)
    for z in (15.4,-9.2): C_=O.at(BX+sx*7.6,FY,z); r.lathe(UPZ(C_),[(.62,0),(.62,.08),(.42,.1),(.08,1.7),(0,1.72)],'poly','f06a1f',n=16,dens=1.); r.lathe(UPZ(C_.at(0,.75,0)),[(.31,0),(.24,.34)],'poly','f4f4f2',n=16,dens=1.)
r.mark('bay',(BX,.4,1.),pi); r.mark('cam',(BX+5.4,6.6,17.),0); r.mark('street',(BX,.4,34.),0); r.mark('spawn',(-24,3.4,15.6),0); r.mark('out',(X0+g*3.5,3.4,Z+7),0)
# ---- light
for i in range(4): r.panel(DN(O.at(X0+6+i*10.6,.3+H-.4,0)),1.,34,'eef4ff',7.5)
for x in (-31,-21,-11): r.spot((x,.3+H-1.2,-Z+9.),(x,8.4,-Z+.4),'fff0d8',320,36,.7)
for z in (-8,2,12): r.spot((X0+9,.3+H-1.2,z),(X0+.4,7.6,z),'fff0d8',260,36,.7)
r.spot((X2-9,.3+H-1.2,3),(X2-.6,7.,3),'fff0d8',260,40,.7); r.spot((X2-14,.3+H-1.2,-12),(X2-6,5,-13),'fff0d8',220,36,.7); r.spot((23,.3+H-1.2,-10),(23,9,-Z+.4),'fff0d8',280,42,.7)
for p,rg,b in (((-30,12,8),30,.8),((-18,12,-6),32,.9),((-4,12,6),30,.7),((BX,12.6,6),32,.9),((BX,12.6,-10),30,.8)): r.bulb(p,'e6efff',rg,b)
r.bulb((-18,14,27),'bcd4ff',30,.9,night=True); r.bulb((22,13,27),'bcd4ff',30,.8,night=True)
# ---- solids of the shell
r.solid(O.at((X0+X2)/2,-.05,0),X2-X0+6,.7,2*Z+6); r.solid(O.at((X0+X2)/2,.3+H/2,-Z-.15),X2-X0+1,H,.8); r.solid(O.at(X0-.15,.3+H/2,0),.8,H,2*Z); r.solid(O.at(X2+.15,.3+H/2,0),.8,H,2*Z); r.solid(O.at((X0+X2)/2,H+.9,0),X2-X0+2,1.3,2*Z+2)
r.solid(O.at(X1,.3+H/2,7.),.8,H,30); r.solid(O.at(X1,.3+H/2,-20),.8,H,4); r.solid(O.at(X1,.3+12.3,-13),.8,5.4,10); r.solid(O.at(X0+g*1.5,.3+H/2,Z+.1),g*3,H,.8); r.solid(O.at(X0+g*5.5,.3+H/2,Z+.1),g*3,H,.8); r.solid(O.at(X2,.3+H/2,Z+.3),1.2,H,1.6); r.solid(O.at((X1+X2)/2,.3+H-1.3,Z+.3),X2-X1,2.8,1.2)
r.sky=(1.05,1.06,1.10); plain=lambda x:np.clip(np.maximum(x,0)**(1/2.2),0,1)
r.bake(dens=7 if quick else 13,pages=4 if quick else 8,rays=36 if quick else 130,bounces=1 if quick else 2,expo=1.32,tone=plain); r.out()
V=[r.view(a,b,f,960,540) for a,b,f in (((8,17,78),(0,6,0),62),((-34,8,18),(-10,6,-18),84),((-4,7,8),(-38,6,-6),84),((BX-3,8,20),(BX+4,5,-16),78),((X2-3,7,-17),(8,4,12),84),((-10,6,2),(-22,8,-20),80))]
cv2.imwrite('/home/claude/work/plates.jpg',np.vstack([np.hstack(V[:2]),np.hstack(V[2:4]),np.hstack(V[4:])])[...,::-1])
