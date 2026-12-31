"""R163. The set of the big jobs (module Caper): the back room where they are planned, the golden sun of the museum, the crate with gold, the cargo plane one drives into,
a parachute. python3 caper.py [--quick] kind ...   den and cargo keep only a part of their light in the picture: the lamps of the game do the rest."""
import sys; FAST_='--quick' in sys.argv; TODO_=[a for a in sys.argv[1:] if not a.startswith('-')]; sys.argv=['x']+(['--quick'] if FAST_ else [])
sys.path[:0]=['/home/claude/ai-startup-sit/tools/rooms','/home/claude/rooms']
import boroughs as BO; from boroughs import *
from fort import cylx,cyly,bolts
OUT='/home/claude/rooms/out/'; rs=np.random.RandomState(163)
def canvas(w,h,bg): im=np.ones((h,w,3),np.float32)*hexc(bg); return im
def ln(im,a,b,c,t=2): cv2.line(im,tuple(int(v) for v in a),tuple(int(v) for v in b),[float(v) for v in hexc(c)],t,cv2.LINE_AA)
def rc(im,a,b,c,t=-1): cv2.rectangle(im,tuple(int(v) for v in a),tuple(int(v) for v in b),[float(v) for v in hexc(c)],t,cv2.LINE_AA)
def ci(im,a,q,c,t=-1): cv2.circle(im,tuple(int(v) for v in a),int(q),[float(v) for v in hexc(c)],t,cv2.LINE_AA)
def blueprint(): # the halls of the museum as an architect draws them
    W,H=1100,640; im=canvas(W,H,'1d4a7a'); 
    for x in range(0,W,22): ln(im,(x,0),(x,H),'2a588a',1)
    for y in range(0,H,22): ln(im,(0,y),(W,y),'2a588a',1)
    P=lambda x,z:(550+x*4.4,360+z*4.4)
    def wall(x0,z0,x1,z1,t=6): ln(im,P(x0,z0),P(x1,z1),'eef4fa',t)
    wall(-112,-62,112,-62,8); wall(-112,42,-8,42,8); wall(8,42,112,42,8); wall(-112,-62,-112,42,8); wall(112,-62,112,42,8)
    for a in((-35,-60,-35,-45),(-35,-35,-35,14),(-35,26,-35,42),(35,-60,35,14),(35,26,35,42),(-34,-15,34,-15),(-110,-10,-96,-10),(-84,-10,-36,-10),(36,-10,84,-10),(96,-10,110,-10)): wall(*a,5)
    for x in(-24,24):
        for z in(-4,12,28): ci(im,P(x,z),6,'eef4fa',2)
    ci(im,P(92,-36),16,'ffcf4a',4); [ln(im,P(92+7*math.cos(a),-36+7*math.sin(a)),P(92+11*math.cos(a),-36+11*math.sin(a)),'ffcf4a',3) for a in np.arange(12)*pi/6]
    way=[(73,18),(73,2),(90,-2),(90,-18),(92,-28)]; [ln(im,P(*way[i]),P(*way[i+1]),'ff5a4a',5) for i in range(4)]; ci(im,P(73,18),11,'ff5a4a',5)
    way=[(90,-6),(60,20),(20,20),(-20,20),(-60,20),(-90,6),(-90,-20),(-60,-40),(-20,-40),(0,-58)]
    for i in range(9):
        a,b=np.array(P(*way[i])),np.array(P(*way[i+1])); n=int(np.hypot(*(b-a))/22); [ln(im,a+(b-a)*k/n,a+(b-a)*(k+.55)/n,'8fd0ff',4) for k in range(n)]
    rc(im,(20,20),(300,84),'1d4a7a'); rc(im,(20,20),(300,84),'eef4fa',2); im[:]=np.where((words(W,H,'000000',[('UPTOWN MUSEUM',160,40,24,'ffffff','Oswald:bold'),('LEVEL 1   SCALE 1:200',160,68,15,'ffffff','Oswald')])>.35),.94,im); return im
def pic_sun(w=260,h=200):
    im=canvas(w,h,'14161c'); c=(w/2,h/2)
    for i in range(24): a=i*2*pi/24; ln(im,(c[0]+50*math.cos(a),c[1]+50*math.sin(a)),(c[0]+(78 if i%2 else 66)*math.cos(a),c[1]+(78 if i%2 else 66)*math.sin(a)),'e0a32c',5)
    ci(im,c,52,'d99a26'); ci(im,c,44,'f3c44e'); ci(im,(c[0]-15,c[1]-10),6,'7a4a10'); ci(im,(c[0]+15,c[1]-10),6,'7a4a10'); ln(im,(c[0]-14,c[1]+18),(c[0]+14,c[1]+18),'7a4a10',5); return im
def pic_front(w=260,h=170):
    im=canvas(w,h,'8fb0c8'); rc(im,(0,130),(w,h),'7a7770'); rc(im,(20,60),(240,132),'cfc4ae'); cv2.fillPoly(im,[np.array([(70,56),(190,56),(130,28)],np.int32)],[float(v) for v in hexc('d9cfba')],cv2.LINE_AA); [rc(im,(76+i*15,58),(83+i*15,130),'efe6d2') for i in range(8)]; return im
def pic_map(w=420,h=300):
    im=canvas(w,h,'e9e4d6'); rc(im,(150,20),(250,280),'a9c48a'); [ln(im,(x,0),(x,h),'ffffff',9) for x in(20,80,138,262,320,380)]; [ln(im,(0,y),(w,y),'ffffff',6) for y in(30,75,120,165,210,255)]; ln(im,(0,290),(w,240),'7fb2cf',30); ci(im,(290,140),13,'d8392c',4); ln(im,(290,140),(262,140),'d8392c',4); ln(im,(262,140),(262,255),'d8392c',4); ln(im,(262,255),(60,262),'d8392c',4); return im
def pic_face(k,w=120,h=150): # nobody in particular: a dark head on grey
    im=canvas(w,h,('6f7680','7d7468','5f6a72')[k%3]); cv2.ellipse(im,(60,132),(46,40),0,0,360,[float(v) for v in hexc('1a1c20')],-1,cv2.LINE_AA); cv2.ellipse(im,(60,68),(24,31),0,0,360,[float(v) for v in hexc('24262b')],-1,cv2.LINE_AA); rc(im,(34,34),(86,52),'15171a'); return im
def pic_cam(k,w=260,h=190): # what a watch camera sees
    im=canvas(w,h,'12181a'); c=np.array((w*.5+k*12-18,h*.45)); 
    for p in((0,0),(w,0),(0,h),(w,h)): ln(im,p,c+(np.array(p)-c)*.32,'5f7a78',2)
    q=[c+(np.array(p)-c)*.32 for p in((0,0),(w,0),(w,h),(0,h))]; [ln(im,q[i],q[(i+1)%4],'5f7a78',2) for i in range(4)]; [rc(im,c+(np.array(p)-c)*t-[9,12],c+(np.array(p)-c)*t+[9,12],'8aa8a4',2) for p in((0,h*.45),(w,h*.45)) for t in(.5,.8)]
    im[::4]*=.7; im[:]=np.clip(im*1.5+.05,0,1)*np.array([.75,1.05,1.]); im[:]=np.where(words(w,h,'000000',[(f'CAM {k+1:02d}',44,16,15,'ffffff','Oswald')])>.4,.95,im); return im
def paper(r,F,w,h,im,dens=2.6,pin='c0392b'): r.block(F.at(0,0,.012),w+.16,h+.16,.02,'poly','f2efe6',skip='kbtlr',dens=.6); r.flat(F.at(0,0,.026),w,h,'poly','ffffff',tex=image(np.clip(im,0,1)),dens=dens); r.lathe(F.at(0,h/2-.02,.03),[(.07,0),(.07,.05),(.04,.12),(0,.13)],'poly',pin,n=8,dens=1.) if pin else None
def lamp_(r,p,R=1.15,col='1f3a30'): # a lamp of the factory on its cable, open downwards
    x,y,z=p; r.tube([(x,y+1.3,z),(x,15.4,z)],.05,'poly','0c0d0e',n=6,dens=.3); r.lathe(UPZ(O.at(x,y,z)),[(R,0),(R*.92,.28),(R*.42,.72),(.24,.92),(.2,1.35),(0,1.4)],'steel',col,n=26,crease=40,dens=1.); r.lathe(UPZ(O.at(x,y,z)),[(R*.97,.02),(R*.88,.27),(R*.38,.68),(0,.72)],'poly','f4efe0',n=26,dens=.8); r.lathe(UPZ(O.at(x,y-.02,z)),[(0,-.02),(.2,.1),(.24,.3),(.12,.55)],'poly','fff4d8',n=12,dens=1.); r.P[-1]['em']=np.array([9.,7.6,5.2]); r.P[-1]['cast']=False
def bag_(r,F,col='23262b',s=1.): # a duffel bag
    q=[(-1.5,.0),(-1.5,.62),(-1.2,1.),(1.2,1.),(1.5,.62),(1.5,.0)]; G=Frame(F.p,F.R@RY(pi/2)); r.lathe(Frame(F([0,.72*s,-1.45*s]),F.R),[(0,0),(.66*s,.04*s),(.76*s,.3*s),(.78*s,1.45*s),(.76*s,2.6*s),(.66*s,2.86*s),(0,2.9*s)],'poly',col,n=18,crease=50,tex=lambda X,Y,c,a,b,s_=col:np.ones((b,a,3))*hexc(s_)*(.8+.3*np.random.RandomState(4).rand(b,a,1)),dens=1.2)
    [r.tube([F([sx*.5*s,1.2*s,-.7*s]),F([sx*.42*s,1.75*s,-.35*s]),F([sx*.42*s,1.75*s,.35*s]),F([sx*.5*s,1.2*s,.7*s])],.05*s,'poly','0e0f11',n=6,dens=.8) for sx in(-1,1)]; r.block(Frame(F([0,1.5*s,0]),F.R),.07,.03,2.2*s,'steel','b08a3c',dens=1.)
def stack(r,F,n,seed=0): # notes with their bands
    q=np.random.RandomState(seed)
    for i in range(n): G=Frame(F([q.randn()*.02,.09+i*.17,q.randn()*.02]),F.R@RY(q.randn()*.09)); r.block(G,.95,.165,.42,'poly','7fa07a',dens=1.4,tex=lambda X,Y,c,a,b:np.ones((b,a,3))*hexc('8fae88')*(.72+.36*((Y*10)%1>.4))[...,None]); r.block(G,.2,.172,.43,'poly','e9e2cf',dens=1.)
def den(): # the back room of a workshop: table with the plan under one lamp, the wall with the pictures, screens, lockers, a roller door
    r=Room('cp_den',eye=(6,5.4,9)); X,Z,H=23.,15.,15.
    r.flat(UP(O.at(0,0,0)),2*X,2*Z,'poly','6d6b67',tex='ph:Concrete034:14:0:.35',dens=.9); r.flat(Frame((0,H,0),RX(pi/2)),2*X,2*Z,'poly','4a443c',tex=WOD,dens=.35)
    for F,w in sides(-X,X,-Z,Z): G=Frame(F([0,0,0]),F.R@RY(pi)); r.flat(G.at(0,H/2,0),w,H,'poly','8a5a48',tex=BRK,dens=.75); r.block(G.at(0,.45,.08),w,.9,.16,'poly','2f3134',skip='kb',dens=.4)
    for x in np.arange(-18,19,9.): r.box(O.at(x,H-.6,0),.7,1.2,2*Z,.05,'steel','33363a',dens=.4)
    r.tube([(-X,13.2,-13.6),(X,13.2,-13.6)],.3,'steel','6b6f72',n=10,dens=.4); r.tube([(-X,12.4,-13.9),(9,12.4,-13.9),(9,0,-13.9)],.18,'steel','8a4a36',n=8,dens=.4)
    # ---- the table: two trestles, a thick top, the plan, what lies on it
    T=O.at(0,0,1.5); r.box(T.at(0,3.05,0),11.4,.3,6.2,.05,'wood','6a4a30',tex=WOD,dens=1.4); [r.box(T.at(sx*4.6,1.5,sz*2.3),.4,2.9,.4,.04,'wood','4c3524',dens=.8) for sx in(-1,1) for sz in(-1,1)]; [r.box(T.at(sx*4.6,1.,0),.3,.3,4.4,.04,'wood','4c3524',dens=.6) for sx in(-1,1)]
    top=T.at(0,3.21,0); U=lambda x,z,a=0.:Frame(top([x,.0,z]),RY(a)@RX(-pi/2))
    r.flat(U(0,0).at(0,0,.015),7.7,4.48,'poly','ffffff',tex=image(blueprint()),dens=2.9); [r.lathe(Frame(top([sx*3.9,.1,-2.3]),RX(0)),[(0,0),(.1,0),(.1,4.6),(0,4.6)],'poly','dfe8f0',n=10,dens=1.) for sx in(-1,1)]
    paper(r,U(-4.7,.9,.25),1.5,1.15,pic_sun(),3.2,None); paper(r,U(4.75,-.9,-.3),1.7,1.1,pic_front(),3.,None); paper(r,U(4.6,1.5,.15),1.0,1.25,pic_face(1),2.6,None)
    r.lathe(UPZ(Frame(top([-4.9,0,-1.7]),RY(0))),[(.3,0),(.34,.06),(.34,.86),(.3,.86),(.28,.12),(0,.1)],'poly','e4ded2',n=18,dens=1.4); r.lathe(UPZ(Frame(top([-4.9,.72,-1.7]),RY(0))),[(.29,0),(0,.01)],'poly','2a1a10',n=14,dens=1.); r.lathe(UPZ(Frame(top([3.4,0,2.35]),RY(0))),[(.3,0),(.34,.06),(.34,.86),(.3,.86),(.28,.12),(0,.1)],'poly','2f5a78',n=18,dens=1.4)
    r.box(Frame(top([-2.9,.34,2.45]),RY(.5)),.62,.68,.34,.05,'poly','17191c',dens=1.6); r.tube([top([-2.68,.6,2.33]),top([-2.62,1.5,2.3])],.035,'poly','0c0d0e',n=6,dens=1.); r.lathe(Frame(top([2.2,.17,2.55]),RY(1.9)),[(0,0),(.16,0),(.17,.9),(.25,1.1),(.25,1.32),(.2,1.34),(0,1.3)],'steel','202327',n=16,dens=1.4)
    stack(r,Frame(top([-4.1,0,2.35]),RY(.3)),4,1); stack(r,Frame(top([-5.05,0,2.2]),RY(-.2)),3,2)
    # two small cars on the plan
    for x,z,a,c in((1.9,1.7,.5,'14171b'),(-1.4,-1.75,2.7,'c9c4b6')): G=Frame(top([x,0,z]),RY(a)); r.box(G.at(0,.17,0),.38,.18,.86,.05,'steel',c,dens=2.); r.box(G.at(0,.31,.05),.33,.14,.46,.05,'poly','10161c',dens=2.); [cylx(r,tuple(G([sx*.17,.09,sz*.27])),.085,.06,'0b0c0d',n=10,dens=1.) for sx in(-1,1) for sz in(-1,1)]
    for x,z,a in((-6.8,3.6,.4),(6.9,-.4,-.3),(2.4,6.,.1)): # stools
        G=O.at(x,0,z,RY(a)); r.lathe(UPZ(G.at(0,2.05,0)),[(.95,0),(.95,.2),(.8,.3),(0,.3)],'poly','7a2f2a',n=22,crease=30,dens=1.); [r.tube([tuple(G([.62*math.cos(k),2.05,.62*math.sin(k)])),tuple(G([.95*math.cos(k),0,.95*math.sin(k)]))],.06,'steel','8b9298',n=6,dens=.6) for k in np.arange(4)*pi/2+pi/4]
    # ---- the wall with the pictures (at the back, z-)
    B0=O.at(-2.,0,-Z+.02); r.box(B0.at(0,7.3,.12),15.4,7.4,.24,.06,'wood','5a3d28',dens=.8); r.flat(B0.at(0,7.3,.26),14.7,6.7,'poly','b98a58',tex=lambda X,Y,c,w,h:np.ones((h,w,3))*hexc('b98a58')*(.8+.35*np.random.RandomState(9).rand(h,w,1)),dens=1.1); b=lambda x,y,a=0.:Frame(B0([x,y,.27]),RZ(a))
    paper(r,b(-4.6,8.3,.02),4.2,3.,pic_map(),2.2); paper(r,b(.3,8.2,-.02),3.4,2.62,pic_sun(),2.4); paper(r,b(4.7,8.7,.03),3.1,2.03,pic_front(),2.2); [paper(r,b(3.4+i*1.65,6.1,(-.04,.05,-.02)[i]),1.24,1.55,pic_face(i),2.) for i in range(3)]; paper(r,b(-.2,5.3,.03),2.5,1.46,blueprint(),2.2); paper(r,b(-3.4,5.5,-.05),2.1,1.53,pic_cam(2),2.2); paper(r,b(-6.1,5.6,.04),1.7,1.24,pic_cam(4),2.)
    S=[(-4.0,8.4),(.3,9.5),(4.7,9.7),(3.4,6.9),(.3,9.5),(5.05,6.9),(-.2,6.),(-4.0,8.4),(-3.4,6.2)]; [r.tube([tuple(B0([*S[i],.36])),tuple(B0([*S[i+1],.36]))],.028,'poly','c0281f',n=5,dens=.5) for i in range(len(S)-1)]
    [r.spot(B0([x,12.6,3.2]),B0([x,7.,.2]),'ffe2b4',190,34) for x in(-4.8,0,4.8)]; r.tube([tuple(B0([-6.5,12.6,3.])),tuple(B0([6.5,12.6,3.]))],.07,'steel','202327',n=6,dens=.4); [r.lathe(Frame(B0([x,12.55,3.05]),RX(.95+pi/2)),[(0,0),(.26,.05),(.36,.7),(.3,.7),(0,.3)],'steel','202327',n=14,dens=.8) for x in(-4.8,0,4.8)]
    # ---- the desk with the screens (right of it)
    D=O.at(14.6,0,-11.4,RY(-.35)); r.box(D.at(0,3.,0),9.4,.26,3.8,.05,'steel','3a3d41',dens=.8); [r.box(D.at(sx*4.3,1.5,0),.26,3.,3.6,.04,'steel','2a2d31',dens=.6) for sx in(-1,1)]
    for i,(x,y,w,h) in enumerate(((-3.,4.6,2.7,2.),(0,4.6,2.7,2.),(3.,4.6,2.7,2.),(-1.5,6.8,2.7,2.),(1.5,6.8,2.7,2.))):
        G=D.at(x,y,-.7,RY(-x*.05)); r.box(G.at(0,0,-.3),w+.2,h+.2,.7,.08,'poly','15171a',dens=.9); r.flat(G.at(0,0,.07),w,h,'poly','ffffff',tex=image(pic_cam(i)),dens=1.7); r.P[-1]['emt']=2.6; r.panel(G.at(0,0,.5),w*.8,h*.8,'9ff0e6',.35,show=False)
    r.box(D.at(0,3.18,.7),2.6,.1,.9,.04,'poly','101214',dens=1.2); r.box(D.at(3.2,3.3,.9),.5,.34,.9,.05,'poly','17191c',dens=1.); r.box(D.at(0,2.6,3.2,RY(.3)),2.,.3,2.,.1,'poly','1c1e22',dens=.8); r.box(D.at(.2,4.,4.1,RY(.3)),1.9,2.4,.3,.1,'poly','1c1e22',dens=.8); r.tube([tuple(D([0,2.5,3.2])),tuple(D([0,.3,3.2]))],.12,'steel','6b7075',n=8,dens=.6); r.lathe(UPZ(D.at(0,0,3.2)),[(1.1,0),(1.1,.2),(.2,.4),(0,.4)],'steel','2a2d31',n=5,dens=.6)
    # ---- lockers, bags on the bench, shelves (left)
    for i in range(5): F=Frame((-X+1.1,0,-9.5+i*2.4),RY(pi/2)); r.box(F.at(0,4.2,0),2.3,8.4,2.1,.05,'steel',('3f5a63','3f5a63','6a7378','3f5a63','6a7378')[i],dens=.8); [r.block(F.at(0,7.2-k*.35,1.07),1.3,.1,.04,'steel','1b2428',dens=.5) for k in range(3)]; r.box(F.at(.85,4.,1.1),.14,.6,.12,.03,'steel','b9bfc2',dens=1.)
    W=O.at(-X+3.4,0,6.8,RY(pi/2)); r.box(W.at(0,2.,0),9.,.3,2.4,.05,'wood','5a4230',tex=WOD,dens=.9); [r.box(W.at(sx*4,1.,0),.3,2.,2.,.04,'steel','2a2d31',dens=.5) for sx in(-1,1)]; bag_(r,W.at(-2.6,2.15,0,RY(pi/2)),'22252a'); bag_(r,W.at(1.2,2.15,.1,RY(pi/2+.2)),'2c332c'); r.box(W.at(3.7,2.9,0),1.5,1.4,1.5,.08,'poly','8c2f2a',dens=1.)
    # ---- the roller door (front, z+): slats, a stripe of the street under it; one window with the light of a sign
    F=Frame((-3.,0,Z-.03),RY(pi)); r.flat(F.at(0,5.6,.05),13.,10.4,'steel','8d949a',tex=lambda X_,Y,c,w,h:np.ones((h,w,3))*hexc('7d858b')*(.62+.42*np.abs(np.sin(Y*pi*13)))[...,None],dens=.7); [r.box(F.at(s*6.8,5.7,.2),.7,11.4,.6,.05,'steel','33363a',dens=.5) for s in(-1,1)]; r.box(F.at(0,11.4,.4),14.4,1.6,1.4,.1,'steel','44484d',dens=.5); r.panel(F.at(0,.16,.1),12.8,.26,'6fa8ff',5.)
    G=Frame((13.,9.2,Z-.05),RY(pi)); r.box(G.at(0,0,.0),7.4,4.2,.3,.06,'steel','202327',dens=.6); [r.panel(G.at(-2.4+i*2.4,-1.+j*2.,.18),2.2,1.8,('ff5a9a','4a9bff','4a9bff')[(i+j)%3],(1.6,1.2)[j]) for i in range(3) for j in range(2)]
    # an old car lift with an engine on a stand, tyres, a red cabinet with drawers
    K=O.at(17.,0,9.4,RY(-pi/2-.3)); r.box(K.at(0,2.3,0),6.4,4.6,2.4,.1,'steel','a32a22',dens=.8); [r.block(K.at(0,.8+k*.72,1.24),5.8,.56,.08,'steel','b8332a',dens=.7) for k in range(5)]; [r.box(K.at(0,.98+k*.72,1.32),3.6,.08,.08,.02,'steel','d5d8da',dens=.8) for k in range(5)]; r.box(K.at(-1.4,5.,0),1.8,.8,1.,.08,'steel','2f6b8a',dens=.9); r.lathe(UPZ(K.at(1.6,4.6,0)),[(.4,0),(.4,1.),(.3,1.2),(0,1.2)],'steel','d9a62c',n=14,dens=.9)
    for i in range(4): r.lathe(UPZ(O.at(19.6,.0+i*.86,2.6)),[(.8,.05),(1.35,.0),(1.5,.2),(1.5,.62),(1.35,.82),(.8,.78),(.8,.05)],'poly','15161a',n=26,crease=50,dens=.8)
    # light: the lamp over the plan, the blue of the street, the screens
    lamp_(r,(0,9.4,1.5),1.35); r.spot((0,9.6,1.5),(0,3,1.5),'ffd9a0',430,56,.5,.3); r.globe((0,9.2,1.5),'ffd9a0',16,.3); lamp_(r,(15.,11.,9.),.9,'8a2f28'); r.spot((15.,11.,9.),(16,2,9.5),'ffcf9a',240,46); r.panel(O.at(0,H-.3,0,RX(pi/2)),30,18,'6a86b8',.55,show=False); r.panel(Frame((13.,9.,Z-.6),RY(pi)),6,4,'c05ad0',.9,show=False)
    r.bake(dens=9 if FAST_ else 15,pages=3 if FAST_ else 6,rays=36 if FAST_ else 121,bounces=1 if FAST_ else 3,expo=1.9); r.out(); V=[r.view(a,b,f,960,540) for a,b,f in(((8,6,11),(-3,4,-12),62),((-9,5.4,8),(4,3.4,-3),54),((-2,8.4,2.4),(0,3,1.2),60),((5,4.6,-6),(-6,3.6,10),62))]; cv2.imwrite(OUT+'cp_den.png',np.concatenate([np.concatenate(V[:2],1),np.concatenate(V[2:],1)])[...,::-1]) ; return r
def sun(): # the golden sun: a face in relief, forty rays, on a stem. zero: its middle, it looks to +z
    r=Room('cp_sun',eye=(0,1,9)); B=Far(); GO='b87a1a'; G2='dca640'; F=O
    r.lathe(F,[(0,-.16),(1.5,-.14),(1.56,-.02),(1.56,.08),(1.44,.16),(1.36,.1),(1.24,.12),(1.18,.2),(.9,.34),(.5,.44),(0,.47)],'steel',GO,n=64,crease=30,dens=3.)
    r.lathe(F,[(1.36,.13),(1.33,.19),(1.28,.13)],'steel',G2,n=64,dens=2.)
    for i in range(20): # rays: straight ones and waving ones by turns
        a=i*2*pi/20; R=RZ(a); w=.15 if i%2 else .12; L=(2.55,2.9)[i%2]; n=7 if i%2 else 2; t=np.linspace(0,1,n)
        c=[np.array([1.5+(L-1.5)*k,(math.sin(k*pi*2.2)*.1 if i%2 else 0.),0]) for k in t]; wd=[w*(1-k)+.012 for k in t]
        up=np.array([[R@(c[j]+np.array([0,s*wd[j],(.02 if s else .1)*(1-t[j]*.6)])) for s in(-1,0,1)] for j in range(n)]); r.add(up,'steel',GO if i%2 else G2,out=(0,0,90),dens=3.); dn=np.array([[R@(c[j]+np.array([0,s*wd[j],-.03])) for s in(-1,1)] for j in range(n)]); r.add(dn,'steel',GO,out=(0,0,-90),dens=1.)
        if not i%2: r.lathe(Frame(tuple(R@np.array([L+.08,0,.02])),R),[(0,-.09),(.09,0),(0,.09)],'steel',G2,n=10,dens=2.)
    # the face
    for s in(-1,1):
        r.lathe(Frame((s*.42,.2,.36),RZ(s*.12)),[(0,.1),(.12,.09),(.2,.03),(.22,-.05)],'steel',G2,n=22,crease=60,dens=3.); r.lathe(Frame((s*.42,.2,.44)),[(0,.05),(.06,.04),(.08,0)],'steel','7a4310',n=12,dens=3.)
        r.tube([(s*.16,.5,.4),(s*.42,.6,.36),(s*.68,.46,.28)],.05,'steel',G2,n=8,dens=2.); r.lathe(Frame((s*.72,-.2,.2),RY(s*.5)),[(0,.12),(.16,.09),(.24,0)],'steel',GO,n=18,crease=60,dens=2.)
        r.lathe(Frame((s*1.02,-.02,.12),RY(s*.9)),[(.14,0),(.14,.06),(.08,.08),(0,.05)],'steel','2f8f86',n=14,dens=3.)
    r.tube([(0,.5,.42),(0,.2,.52),(0,-.12,.56)],.075,'steel',G2,n=10,dens=2.); r.lathe(Frame((0,-.14,.5)),[(0,.12),(.12,.08),(.16,0)],'steel',G2,n=14,crease=60,dens=2.); r.tube([(-.3,-.5,.34),(-.1,-.46,.44),(.1,-.46,.44),(.3,-.5,.34)],.06,'steel',G2,n=8,dens=2.); r.tube([(-.26,-.56,.35),(0,-.66,.42),(.26,-.56,.35)],.055,'steel',G2,n=8,dens=2.)
    r.lathe(Frame((0,1.0,.24)),[(0,.14),(.12,.1),(.17,0)],'steel','c02a2a',n=8,crease=10,dens=3.)
    r.panel(Frame((3,5,7),RY(pi)@RX(.5)),4,3,'fff4dc',16,show=False); r.panel(Frame((-5,1,5),RY(2.4)),3,5,'ffe2b0',7,show=False); r.sky=(.8,.78,.75); r.bake(dens=70 if FAST_ else 110,pages=1,rays=36 if FAST_ else 121,bounces=2,expo=.95); r.out(); V=[r.view(a,b,f,720,540) for a,b,f in(((0,.4,8),(0,0,0),44),((4,1.6,6),(0,0,0),44))]; cv2.imwrite(OUT+'cp_sun.png',np.concatenate(V,1)[...,::-1]); return r
def stand(): # its stand: black stone, a glass box over it is made of parts in the game
    r=Room('cp_stand',eye=(0,5,14)); B=Far(); MB='ph:Marble006:22:0:.12'
    r.block(O.at(0,.3,0),6.4,.6,6.4,'poly','16181c',skip='b',tex=MB,dens=1.2); r.block(O.at(0,2.1,0),5.,3.,5.,'poly','1d2026',skip='b',tex=MB,dens=1.2); r.block(O.at(0,3.72,0),5.7,.26,5.7,'poly','b8893a',skip='b',dens=1.); r.block(O.at(0,3.87,0),5.3,.06,5.3,'poly','5a1420',skip='b',dens=1.); r.lathe(UPZ(O.at(0,3.9,0)),[(.9,0),(.9,.14),(.2,.3),(.14,1.1),(0,1.1)],'steel','c9a052',n=20,dens=1.6)
    F=O.at(0,2.3,2.51); r.block(F.at(0,0,.03),3.4,1.3,.06,'steel','c9a052',skip='k',dens=1.); r.flat(F.at(0,0,.07),3.2,1.1,'poly','ffffff',tex=image(words(320,110,'c9a052',[('СОЛНЦЕ ИНКОВ',160,42,38,'2a1a08','Oswald:bold'),('ЗОЛОТО, XV ВЕК',160,82,22,'2a1a08','Oswald')])),dens=2.); r.solid(O.at(0,1.95,0),5.2,3.9,5.2)
    B.box(-2.5,2.5,-2.5,2.5,0,3.9); end(r,[((8,6,11),(0,2.4,0),46),((-7,5,10),(0,2.4,0),46)],B,16.,1); return r
def crate(): # a crate of steel with a yellow stripe, open, bars in it
    r=Room('cp_crate',eye=(0,6,10)); B=Far(); r.box(O.at(0,.9,0),4.2,1.8,2.6,.08,'steel','4a5148',dens=1.); r.box(O.at(0,.95,0),4.3,.36,2.7,.05,'steel','e0b020',dens=1.); [r.box(O.at(sx*1.9,.9,sz*1.15),.4,1.9,.4,.06,'steel','2f332e',dens=.8) for sx in(-1,1) for sz in(-1,1)]
    r.flat(UP(O.at(0,1.82,0)),3.8,2.2,'poly','14161a',dens=.8); L=Frame((0,1.86,-1.3),RX(-1.9)); r.box(L.at(0,1.25,0),4.2,2.5,.16,.05,'steel','4a5148',dens=1.)
    for j in range(2):
        for i in range(4):
            for k in range(2 if j else 3): G=O.at(-1.35+i*.9,1.92+j*.24,(-.62+k*.62) if not j else(-.31+k*.62)); q=.09; P=[(-.38,-.12),(.38,-.12),(.38-q,.12),(-.38+q,.12)]; r.solidpoly(Frame(G([0,0,-.24]),RY(0)),np.array(earcut(P)),[np.array(P)],.48,'steel','f0b838',back=True,dens=2.)
    r.solid(O.at(0,.95,0),4.3,1.9,2.7); B.box(-2.1,2.1,-1.3,1.3,0,1.9); end(r,[((6,6,8),(0,1.4,0),46),((-5,6,7),(0,1.4,0),46)],B,18.,1); return r
# ---- the cargo plane. nose to -z, floor of the hold at y=6, zero on the ground under the middle of the hold; the ramp is a piece of its own, its hinge at (0,6,50)
HR,HY,FL=13.2,15.6,6.   # radius, height of the axis, floor
SEC=[(-92,.6,13.6),(-90.5,3.2,13.8),(-87,6.2,14.2),(-81,9.2,14.8),(-73,11.6,15.3),(-64,12.9,15.6),(-54,HR,HY),(-46,HR,HY),(50,HR,HY),(60,12.2,16.8),(72,9.8,19.2),(84,6.6,22.),(94,3.4,24.4),(98,1.4,25.4)]
def ring(z,R_,y,a): return np.stack([R_*np.cos(a),y+R_*np.sin(a)*(1. if True else 1),np.full(len(a),z)],1)
def cargo():
    r=Room('cp_cargo',eye=(0,30,150)); GR='8d959b'; G2='747d84'; DKG='4c545b'; n=40
    paint_=lambda X,Y,c,w,h:np.ones((h,w,3))*hexc(GR)*(.93+.09*np.random.RandomState(7).rand(h,w,1))*np.where((((X*c['W']/7.5)%1<.012)|((Y*c['H']/6.)%1<.012))[...,None],.72,1.)
    # skin: whole rings to the ramp, behind it only the upper part
    for i in range(len(SEC)-1):
        (z0,R0,y0),(z1,R1,y1)=SEC[i],SEC[i+1]; full=z1<=50; k=lambda z:0. if z<=50 else min(1.,(z-50)/44.)
        lo0,lo1=(-pi/2,-pi/2) if full else (-.62+.9*k(z0)*.0,-.62+.9*k(z1)*.0); m=max(1,int((z1-z0)/16)); zs=np.linspace(0,1,m+1)
        for s in(-1,1):
            g=[]
            for t in zs:
                a=np.linspace(lo0+(lo1-lo0)*t,pi/2,n//2+1); a=a if s>0 else pi-a; g.append(ring(z0+(z1-z0)*t,R0+(R1-R0)*t,y0+(y1-y0)*t,a))
            r.add(np.array(g),'steel',GR,out=lambda P,s_=s:None if False else None,tex=paint_,dens=.42) if False else r.add(np.array(g),'steel',GR,out=(s*900,20,0),tex=paint_,dens=.42)
        if not full: # the inner side of the tail
            for s in(-1,1):
                g=[]
                for t in zs: a=np.linspace(lo0,pi/2,13); a=a if s>0 else pi-a; g.append(ring(z0+(z1-z0)*t,(R0+(R1-R0)*t)*.955,y0+(y1-y0)*t,a))
                r.add(np.array(g),'steel',DKG,out=(-s*900,-400,0),dens=.3)
    for s in(-1,1): # the edge of the opening
        L=[(s*R*math.cos(.62),y-R*math.sin(.62),z) for z,R,y in SEC if z>=50]; r.tube(L,.35,'steel','5d666d',n=8,dens=.4)
    # windows of the cockpit, a stripe, the number, a door
    f=lambda z,o=0.:next(((SEC[i][1]+(SEC[i+1][1]-SEC[i][1])*(z-SEC[i][0])/(SEC[i+1][0]-SEC[i][0])+o,SEC[i][2]+(SEC[i+1][2]-SEC[i][2])*(z-SEC[i][0])/(SEC[i+1][0]-SEC[i][0])) for i in range(len(SEC)-1) if SEC[i][0]<=z<=SEC[i+1][0]))
    for a0_,a1_ in((66,88),(43,63),(19,40)):
        for s in(-1,1): a=np.radians(np.linspace(a0_,a1_,4)); a=a if s>0 else pi-a; r.add(np.array([ring(z,f(z,o)[0],f(z)[1],a) for z,o in((-84.6,.12),(-81.6,.12),(-79.8,.12))]),'poly','0c1319',out=(s*300 if a0_<60 else 0,400,-600),dens=1.)
    for s in(-1,1):
        F=Frame((s*(HR+.05),HY+1.2,-14),RY(s*pi/2)); r.flat(F.at(0,-.3,0),62,1.1,'poly','c8502a',dens=.5); r.letters(F.at(0,1.2,.0),'NY  CARGO','Oswald:bold',4.4,.05,'poly','2a3137',dens=.7); r.letters(F.at(38,1.4,-.0),'407','Oswald:bold',4.,.05,'poly','2a3137',dens=.7); r.flat(F.at(-26.,-4.6,-.5),5.,9.6,'steel','6d767c',dens=.5)
        r.block(Frame((s*13.4,7.4,2)),4.6,6.4,26,'steel',G2,tex=paint_,dens=.4); [cylx(r,(s*13.6,2.5,2+z),2.5,2.6,'17191c',mat='poly',n=22,dens=.7) for z in(-8,-2,4,10)]; [cylx(r,(s*14.95,2.5,2+z),1.1,.12,'b9bec2',n=14,dens=.7) for z in(-8,-2,4,10)]
    [cylx(r,(s*1.5,1.9,-70),1.9,1.4,'17191c',mat='poly',n=20,dens=.7) for s in(-1,1)]; r.tube([(0,1.9,-70),(0,8,-71)],.5,'steel','aab0b5',n=10,dens=.5)
    # wings on top, engines, tail
    def wing(P,th,col=GR,up=False): # P: four corners (root front, root back, tip back, tip front) in xz (or yz) at heights
        A_=[np.array(p,float) for p in P]; N=np.array([0,1,0]) if not up else np.array([1,0,0]); c=sum(A_)/4; q=lambda a,b,k:a+(b-a)*k
        for sg in(-1,1): 
            rows=[]
            for k,h in((0,.0),(.02,.36),(.06,.58),(.14,.82),(.26,.97),(.38,1.),(.55,.84),(.75,.5),(1,.0)): rows.append([q(A_[0],A_[1],k)+N*sg*h*th[0]/2,q(A_[3],A_[2],k)+N*sg*h*th[1]/2])
            r.add(np.array(rows),'steel',col,out=tuple(c+N*sg*900),tex=paint_,dens=.4)
            if up: r.P[-1]['cast']=False
        r.add(np.array([[q(A_[3],A_[2],k)+N*h*th[1]/2 for k,h in((0,0),(.12,.75),(.38,1),(1,0))],[q(A_[3],A_[2],k)-N*h*th[1]/2 for k,h in((0,0),(.12,.75),(.38,1),(1,0))]]),'steel',col,out=tuple(A_[3]*3),dens=.3)
    r.box(O.at(0,HY+HR+1.3,-10),20,3.2,30,1.2,'steel',GR,tex=paint_,dens=.4)
    for s in(-1,1):
        wing([(s*6,28.4,-23),(s*6,28.4,3),(s*92,31.4,-3),(s*92,31.4,-14)],(3.6,1.3)); wing([(0,51,84),(0,51,99),(s*31,51.6,99),(s*31,51.6,90)],(1.5,.7))
        for x in(29,57): # nacelles
            y=28.8+(x-6)/86*3-1.7; r.lathe(Frame((s*x,y,-34),RY(pi)),[(0,3.6),(.7,3.2),(1.35,2.),(1.5,.6),(1.5,0)],'steel','2a3036',n=20,crease=50,dens=.6); r.lathe(Frame((s*x,y,-34)),[(1.6,0),(2.6,.6),(2.9,4.),(2.9,16.),(2.2,24.),(.8,30.),(0,30.4)],'steel',G2,n=22,crease=50,dens=.45); r.block(Frame((s*x,y-2.6,-31)),2.6,1.3,4,'steel','20262b',dens=.5)
            r.mark(f'prop{"lr"[(s+1)//2]}{x}',(s*x,y,-35.4))
    wing([(0,24.5,62),(0,24.5,96),(0,51,99),(0,51,82)],(2.4,1.5),up=True); r.lathe(Frame((0,51.2,80)),[(0,0),(1.1,1.6),(1.2,16),(0,21)],'steel',GR,n=14,crease=60,dens=.4); r.flat(Frame((1.02,38,86),RY(pi/2)),10,7,'poly','c8502a',dens=.5); r.flat(Frame((-1.02,38,86),RY(-pi/2)),10,7,'poly','c8502a',dens=.5)
    # ---- the hold: a tunnel with ribs, nets along the walls, rails in the floor, benches, the wall of the cockpit with a door
    IR=12.35; IN='7f8a7c'; a0=math.asin((FL-HY)/IR); r.flat(UP(O.at(0,FL,2)),2*IR*math.cos(a0),96,'steel','5f676b',tex=lambda X,Y,c,w,h:np.ones((h,w,3))*hexc('62696d')*(.82+.2*(((X*c['W']*1.1)%1<.5)^((Y*c['H']*1.1)%1<.5)))[...,None],dens=.85)
    for i in range(8):
        z0,z1=-46+i*12.,-34+i*12.
        for s in(-1,1): a=np.linspace(a0,pi/2,11); a=a if s>0 else pi-a; r.add(np.array([ring(z,IR,HY,a) for z in(z0,z1)]),'steel',IN,out=(-s*900,-200,0),tex=lambda X,Y,c,w,h:np.ones((h,w,3))*hexc(IN)*(.86+.1*np.random.RandomState(3).rand(h,w,1)),dens=.55)
        a=np.linspace(a0,pi-a0,23); r.tube([(IR*.985*math.cos(t),HY+IR*.985*math.sin(t),z0+.4) for t in a],.34,'steel','8f9a8b',n=6,dens=.4)
    for s in(-1,1):
        for y in(9.6,14.,18.): x=math.sqrt(IR**2-(y-HY)**2)*.965; r.tube([(s*x,y,-45.4),(s*x,y,49)],.2,'steel','a3ab9f',n=6,dens=.35)
        for i in range(6): # red nets with seats
            z=-36+i*13.; r.flat(Frame((s*10.7,9.6,z),RY(-s*pi/2)),8.6,5.4,'poly','a8322a',tex=lambda X,Y,c,w,h:np.where(((((X+Y)*9)%1<.24)|(((X-Y)*9)%1<.24))[...,None],hexc('c4392e'),hexc('4a1512')),dens=1.); r.box(O.at(s*9.7,7.5,z),2.,.24,8.4,.06,'poly','c4392e',dens=.6); [r.tube([(s*9.,7.4,z+k*3.8),(s*9.,6.,z+k*3.8)],.1,'steel','a3ab9f',n=6,dens=.4) for k in(-1,1)]
        r.flat(UP(O.at(s*5.4,FL+.02,2)),.4,95,'poly','e0b020',dens=.5); r.box(O.at(s*2.6,FL+.07,2),.5,.12,95,.03,'steel','30363a',dens=.4)
    r.flat(O.at(0,HY,-45.9),24.6,24.6,'steel','78826f',dens=.55); D_=O.at(0,FL,-45.8); r.box(D_.at(0,4.3,.1),4.6,8.6,.3,.1,'steel','545e55',dens=.8); r.box(D_.at(1.6,4.2,.35),.3,1.,.3,.06,'steel','d5d8da',dens=.8); r.box(D_.at(0,10.4,.2),6.4,1.2,.4,.08,'poly','151a1c',dens=.8); r.letters(D_.at(0,10.1,.42),'BORT 407','Oswald:bold',.8,.03,'poly','ffb52e',dens=1.); [r.box(D_.at(s*6.,5.4,.4),3.,3.4,.7,.08,'steel','3f484c',dens=.8) for s in(-1,1)]; [r.lathe(D_.at(s*6.+(i%3-1)*.8,6.2-(i//3)*1.,.76),[(.28,0),(.28,.06),(0,.07)],'poly',('9fe3a0','ffb52e','dfe6e8')[i%3],n=12,dens=1.) for s in(-1,1) for i in range(6)]
    for i in range(6): z=-37+i*15.; r.panel(Frame((0,HY+IR-.5,z),RX(pi/2)),5.,1.,'fff0d2',(44. if i<5 else 26.)); [r.panel(Frame((s*11.1,20.2,z+6),RY(-s*pi/2)@RX(.5)),.5,.9,'ff4a3a',30) for s in(-1,1)]
    # solids
    r.solid(O.at(0,FL-.6,2),24,1.2,96); [r.solid(O.at(s*11.8,14,2),1.6,16,96) for s in(-1,1)]; r.solid(O.at(0,16,-46.6),24,22,1.6); r.solid(O.at(0,28.4,2),24,1.2,96)
    r.sky=(1.15,1.25,1.4); r.bake(dens=4.6 if FAST_ else 10,pages=2 if FAST_ else 4,rays=36 if FAST_ else 100,bounces=1 if FAST_ else 2,mul=1,expo=1.05); r.out(); V=[r.view(a,b,f,960,540) for a,b,f in(((120,46,150),(0,16,0),52),((0,13,96),(0,12,0),64),((5,12,40),(-1,10,-46),72),((-110,20,-130),(0,18,-10),50))]; cv2.imwrite(OUT+'cp_cargo.png',np.concatenate([np.concatenate(V[:2],1),np.concatenate(V[2:],1)])[...,::-1]); return r
def ramp(): # zero: the hinge; it reaches to +z
    r=Room('cp_ramp',eye=(0,14,30)); r.box(O.at(0,-.35,13),20.4,.7,26.4,.15,'steel','6b7377',tex=lambda X,Y,c,w,h:np.ones((h,w,3))*hexc('6b7377')*(.8+.24*((Y*c['H']*.9)%1>.3))[...,None],dens=.8); [r.box(O.at(s*8.6,.06,13),1.,.16,26,.04,'poly','e0b020',dens=.6) for s in(-1,1)]; [r.box(O.at(0,.1,2+i*4),14,.2,.3,.04,'steel','3a4044',dens=.6) for i in range(6)]; r.solid(O.at(0,-.35,13),20.4,.7,26.4); r.panel(O.at(0,14,6,RX(pi/2)),10,10,'fff0dc',2.4,show=False); r.sky=(.9,.95,1.05); r.bake(dens=8 if FAST_ else 14,pages=1,rays=36 if FAST_ else 100,bounces=1,expo=1.); r.out(); cv2.imwrite(OUT+'cp_ramp.png',r.view((18,16,34),(0,0,12),50,960,540)[...,::-1]); return r
def chute(): # a wing of cloth, nine cells, its lines run together at the zero point (the shoulders)
    r=Room('cp_chute',eye=(0,8,40)); n=18; W,Dp=26.,8.4; H0=19.; cols=('e2562c','f1ece0')
    a=np.linspace(-.72,.72,n+1); Rr=W/1.44; pt=lambda t,z,o:np.array([(Rr+o)*math.sin(t),H0-Rr+(Rr+o)*math.cos(t),z])
    for i in range(n):
        c=cols[(i//2)%2]; b=.22 if i%2 else 0.
        prof=[(-Dp/2,.1),(-Dp/2+.5,1.15),(-1.,1.5),(2.,1.),(Dp/2,.1)]
        for up in(1,0):
            g=np.array([[pt(a[i],z,(h if up else .0)),pt((a[i]+a[i+1])/2,z,(h+.22 if up else -.1)),pt(a[i+1],z,(h if up else .0))] for z,h in prof]); r.add(g,'poly',c,out=(0,900,0) if up else (0,-900,0),dens=1.2)
    for s in(-1,1): t=a[0] if s<0 else a[-1]; r.add(np.array([[pt(t,z,0) for z in(-4.2,-3.7,-1,2,4.2)],[pt(t,z,h) for z,h in((-4.2,.1),(-3.7,1.15),(-1,1.5),(2,1.),(4.2,.1))]]),'poly',cols[0],out=(s*900,0,0),dens=1.)
    for i in range(0,n+1,3):
        for z in(-3.2,.4,3.4): p=pt(a[i],z,0.); r.tube([tuple(p),(np.sign(a[i])*1.1 if i!=n//2 else 0,1.6,0)],.035,'poly','e8e4da',n=4,dens=.15)
    r.sky=(1.2,1.25,1.3); r.panel(Frame((10,60,-10),RX(pi/2)),30,30,'fff2dc',6,show=False); r.bake(dens=12 if FAST_ else 18,pages=1,rays=36 if FAST_ else 100,bounces=1,expo=1.); r.out(); cv2.imwrite(OUT+'cp_chute.png',r.view((20,2,34),(0,10,0),54,960,540)[...,::-1]); return r
ALLC=dict(den=den,sun=sun,stand=stand,crate=crate,cargo=cargo,ramp=ramp,chute=chute)
if __name__=='__main__':
    for k in TODO_: ALLC[k]()
