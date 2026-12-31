"""R162. SOLITUDE as a fortress: launcher, radar, sentry guns, watch tower, fence, gate, searchlight, buoy, the board of the guard. Whatever turns is a piece of its own;
its zero point is the pivot, -z is where it looks. python3 fort.py [--quick] kind ..."""
import sys; FAST_='--quick' in sys.argv; TODO_=[a for a in sys.argv[1:] if not a.startswith('-')]; sys.argv=['x']+(['--quick'] if FAST_ else [])
sys.path[:0]=['/home/claude/ai-startup-sit/tools/rooms','/home/claude/rooms']
import boroughs as BO; from boroughs import *
OL='5b6350'; OD='474e40'; ST='2c3035'; DK='1b1e22'; LG='8b9298'; SAND='a89a78'; YE='d8a21e'; WH='dfe2e0'; OUT='/home/claude/rooms/out/'; PANEL=lambda c,g=2.2: boards_(c,g,False)
end_=end
def end(r,cams,B,dens=6.5,pages=2): end_(r,cams,B,dens*1.75 if r.name not in('ft_tower','ft_missile') else dens*1.3,1) # the empty rest of the page is cut off afterwards (crop.py)
def haz(X,Y,c,w,h): # yellow and black stripes
    s=((X*w/1.1+Y*h/1.1)%1)<.5; return np.where(s[...,None],hexc(YE),hexc('1a1b1c'))
def cylx(r,p,rad,L,col,mat='steel',n=18,**k): r.lathe(Frame(p,RY(pi/2)),[(0,-L/2),(rad*.9,-L/2),(rad,-L/2+rad*.1),(rad,L/2-rad*.1),(rad*.9,L/2),(0,L/2)],mat,col,n=n,**k)
def cyly(r,p,rad,h,col,mat='steel',n=20,**k): r.lathe(UPZ(O.at(*p)),[(rad,0),(rad,h-min(.08,h*.3)),(rad-min(.08,rad*.3),h),(0,h)],mat,col,n=n,**k)
def bolts(r,F,rad,n,col=LG,s=.16): [r.lathe(UPZ(F.at(rad*math.cos(a),0,rad*math.sin(a))),[(s,0),(s,.12),(0,.14)],'steel',col,n=6,dens=.8) for a in np.arange(n)*2*pi/n]
def fin_box(r): b=Far(); return b
def aa_base(): # a round apron of concrete, four outriggers, the pedestal, a generator with cables
    r=Room('ft_aa_base',eye=(0,14,26)); B=Far(); r.lathe(UPZ(O),[(9.4,0),(9.4,.42),(9.1,.55),(0,.55)],'poly','8b8c88',n=40,tex=CON,dens=.6); a=np.linspace(0,2*pi,49)
    for i in range(0,48,2): t0,t1=a[i],a[i+1]; r.add(np.array([[(rr*math.cos(t),.57,rr*math.sin(t)) for t in(t0,(t0+t1)/2,t1)] for rr in(8.2,8.9)]),'poly',YE if i%4 else '1a1b1c',out=(0,60,0),dens=.7)
    r.solid(O.at(0,.27,0),17,.55,17)
    for s in(-1,1):
        for z in(-1,1): F=O.at(0,0,0,RY(math.atan2(s*1.,z*1.))); r.box(F.at(0,1.35,3.7),1.05,.95,5.4,.1,'steel',OL,dens=.9); r.box(F.at(0,1.35,6.55),.8,.75,1.1,.08,'steel',ST,dens=.9); cyly(r,tuple(F([0,.95,6.5])),.32,1.2,LG,dens=1.); cyly(r,tuple(F([0,.55,6.5])),1.0,.42,ST,dens=1.)
    r.lathe(UPZ(O.at(0,.55,0)),[(2.9,0),(2.9,.5),(2.4,.8),(2.1,1.9),(2.35,2.1),(2.35,2.45),(0,2.45)],'steel',OL,n=32,dens=.9); bolts(r,O.at(0,1.05,0),2.65,14); r.lathe(UPZ(O.at(0,2.75,0)),[(2.5,0),(2.5,.24),(0,.25)],'steel',ST,n=32,dens=.9)
    G_=O.at(5.6,.55,5.2,RY(-.8)); r.box(G_.at(0,1.35,0),4.2,2.5,2.5,.12,'steel',OD,dens=.9); [r.box(G_.at(-1.2+i*.42,1.5,1.26),.16,1.5,.08,.03,'steel',DK,dens=.8) for i in range(6)]; r.box(G_.at(1.4,1.7,1.28),.9,.9,.08,.04,'poly','15191c',dens=1.2); r.tube([G_([.9,2.6,-.4]),G_([.9,3.5,-.4]),G_([1.25,3.7,-.4])],.14,'steel','3a3c3e',n=8,dens=.8); r.solid(G_.at(0,1.35,0),4.2,2.7,2.6)
    r.tube([G_([-2.1,.5,0]),(2.2,.62,4.6),(1.2,.62,3.0),(.6,.9,2.2)],.13,'poly','141517',n=8,dens=.6); r.solid(O.at(0,1.7,0),5,3.,5); B.box(-3,3,-3,3,0,3); end(r,[((13,9,17),(0,1.4,0),48),((-9,5,12),(0,1.2,0),50)],B,14.,1); return r
def aa_head(): # what turns on the pedestal: a deck, two cheeks, the cabin of the sight, a mast with eyes
    r=Room('ft_aa_head',eye=(0,8,20)); B=Far(); r.lathe(UPZ(O),[(2.45,0),(2.45,.35),(2.2,.5),(0,.5)],'steel',OL,n=28,dens=.9)
    r.box(O.at(0,.85,.5),4.6,.9,5.6,.12,'steel',OL,dens=.9)
    for s in(-1,1):
        P=[(-1.5,1.2),(1.9,1.2),(1.5,3.0),(.55,4.35),(-.55,4.35),(-1.1,3.2)]; M=np.array([[(s*x,y,z) for z,y in P+[P[0]]] for x in(2.15,2.65)]); r.add(M,'steel',OL,out=None,dens=.9); [r.solidpoly(Frame((s*x,0,0),RY(sg*pi/2)),[(0,1,2),(0,2,3),(0,3,4),(0,4,5)],[],0,'steel',OL) if False else None for x,sg in((2.65,s),)]
        c=(sum(p[0] for p in P)/6,sum(p[1] for p in P)/6)
        for x,o in((2.65,1),(2.15,-1)): r.add(np.array([[(s*x,y,z) for z,y in P+[P[0]]],[(s*x,c[1],c[0])]*7]),'steel',OL,out=(s*o*90,c[1],0),dens=.9)
        cylx(r,(s*2.75,3.75,0),.62,.35,ST,dens=1.); cylx(r,(s*2.98,3.75,0),.3,.2,LG,dens=1.)
        r.tube([(s*1.5,1.4,-1.7),(s*1.5,2.5,-1.05)],.2,'steel',LG,n=10,dens=.9)
    r.box(O.at(-1.1,2.0,2.35),1.9,2.1,1.7,.12,'steel',OD,dens=.9); r.box(O.at(-1.1,2.25,3.22),1.3,.8,.06,.03,'poly','0e2a33',dens=1.); r.box(O.at(1.2,1.75,2.5),1.7,1.5,1.4,.1,'steel',ST,dens=.9); r.tube([(1.5,2.4,2.6),(1.5,6.2,2.6)],.11,'steel',LG,n=8,dens=.8); r.box(O.at(1.5,6.4,2.6),.9,.55,.7,.1,'steel',ST,dens=1.); cylx(r,(1.5,6.4,2.2),.01,.01,ST); r.lathe(Frame((1.5,6.4,2.24),RY(pi)),[(.2,0),(.2,.1),(0,.11)],'poly','7a1010',n=12,dens=1.2)
    B.box(-2.6,2.6,-2,3.2,0,4.3); end(r,[((9,7,12),(0,2.4,0),46),((-9,5,-10),(0,2.4,0),46)],B,16.,1); return r
def aa_tubes(): # six canisters in a frame. zero: the axis they rise about
    r=Room('ft_aa_tubes',eye=(0,3,16)); B=Far()
    for i in range(3):
        for j in range(2):
            c=(-1.28+i*1.28,-.62+j*1.28,-1.0); r.box(O.at(*c),1.18,1.18,10.6,.1,'steel',OL if (i+j)%2 else '616955',q=1,dens=.8); [r.box(O.at(c[0],c[1],z),1.26,1.26,.28,.06,'steel',OD,q=1,dens=.7) for z in(-5.6,-2.4,1.2,4.1)]
            r.box(O.at(c[0],c[1],-6.34),1.0,1.0,.1,.05,'poly','9b3a2a',dens=1.); r.box(O.at(c[0],c[1],4.36),1.0,1.0,.1,.05,'steel',DK,dens=.8)
    for z in(-3.9,0,2.8): r.box(O.at(0,-1.42,z),4.1,.3,.5,.06,'steel',ST,dens=.8); r.box(O.at(0,1.42,z),4.1,.2,.4,.06,'steel',ST,dens=.8); [r.box(O.at(s*2.02,0,z),.22,2.9,.45,.06,'steel',ST,dens=.8) for s in(-1,1)]
    [cylx(r,(s*2.1,0,0),.42,.3,LG,dens=1.) for s in(-1,1)]; [r.flat(Frame((s*1.95,.0,-1.6),RY(s*pi/2)),1.5,.9,'poly','ffffff',tex=image(words(150,90,OL,[('AA-6',75,45,44,'d8d2b4','Oswald:bold')])),dens=1.6) for s in(-1,1)]
    B.box(-2,2,-6.4,4.4,-1.4,1.5); end(r,[((9,5,-11),(0,0,-1),46),((-9,4,10),(0,0,-1),46)],B,14.,1); return r
def missile():
    r=Room('ft_missile',eye=(0,2,8)); B=Far(); F=Frame((0,0,0),RY(pi)); r.lathe(F,[(0,3.4),(.16,3.05),(.3,2.4),(.34,1.8),(.34,-2.6),(.28,-2.75),(.2,-2.8),(0,-2.7)],'poly',WH,n=20,dens=2.); r.lathe(F,[(.352,1.4),(.352,1.75)],'poly','9b3a2a',n=20,dens=2.); r.lathe(F,[(.352,-1.2),(.352,-.95)],'poly',DK,n=20,dens=2.)
    for a in(pi/4,3*pi/4,5*pi/4,7*pi/4):
        R=RZ(a)
        for z0,z1,h in((1.5,2.7,.62),(-.6,.5,.4)):
            for o in(-1,1): p=[R@np.array(v) for v in((.32,o*.03,z0),(.32,o*.03,z1),(.32+h,o*.03,z1),(.32+h,o*.03,z0+.45))]; r.add(np.array([[p[0],p[1]],[p[3],p[2]]]),'poly','6d747a',out=tuple(R@np.array([.5,o*60,z0])),dens=2.)
    B.box(-.3,.3,-3,2.8,-.3,.3); end(r,[((4,2,-5),(0,0,0),46),((-3,2,5),(0,0,0),46)],B,40.,1); return r
def radar(): # a container with steps, a mast; zero of the aerial is at its top
    r=Room('ft_radar',eye=(0,10,24)); B=Far(); r.block(O.at(0,.25,0),13,.5,9,'poly','8b8c88',tex=CON,skip='b',dens=.5); r.box(O.at(-.6,3.1,0),9.6,5.2,6.,.12,'steel',OL,tex=PANEL(OL,1.2),dens=.6); r.solid(O.at(-.6,3.,0),9.8,6,6.2); r.solid(O.at(0,.25,0),13,.5,9)
    r.box(O.at(-3.2,3.0,3.04),2.6,4.6,.12,.05,'steel',OD,dens=.8); r.box(O.at(-2.3,3.0,3.14),.16,.5,.12,.03,'steel',LG,dens=1.); r.box(O.at(1.2,3.6,3.04),2.8,1.6,.1,.05,'poly','0e2a33',dens=.9); [r.box(O.at(1.2,3.6+k*.8,3.12),3.,.14,.1,.03,'steel',ST,dens=.8) for k in(-1,0,1)]
    r.flat(O.at(1.2,5.1,3.07),3.4,.8,'poly','ffffff',tex=image(words(340,80,OL,[('РАДАР',170,40,56,'e6dfc0','Oswald:bold')])),dens=1.6)
    for i in range(3): r.block(O.at(4.9,.9+i*.0,0) if False else O.at(-3.2,.5-.0+(.42-i*.16),3.9+i*.55),2.8,.2,.5,'steel',ST,dens=.6)
    r.box(O.at(-.6,5.95,0),4.2,.5,4.2,.1,'steel',ST,dens=.7); r.lathe(UPZ(O.at(-.6,6.2,0)),[(1.5,0),(1.5,.3),(.8,.6),(.62,5.2),(.95,5.4),(.95,5.8),(0,5.8)],'steel',OL,n=24,dens=.8); [r.tube([(-.6+1.9*math.cos(a),6.1,1.9*math.sin(a)),(-.6+.62*math.cos(a),9.4,.62*math.sin(a))],.12,'steel',ST,n=8,dens=.7) for a in(pi/4,3*pi/4,5*pi/4,7*pi/4)]
    r.box(O.at(3.0,6.2,-1.4),1.8,1.,1.6,.1,'steel',LG,dens=.8); r.tube([(4.1,.5,-2.6),(5.6,.6,-3.2),(6.4,.6,-3.6)],.12,'poly','141517',n=8,dens=.6); r.bulb((1.2,6.4,5),'fff0d0',16,.8,night=True); B.box(-5.4,4.2,-3,3,.5,5.7); B.box(-1.5,.3,-.9,.9,5.7,12); end(r,[((14,9,18),(0,4.6,0),46),((-12,7,14),(0,4.6,0),48)],B,12.,1); return r
def dish(): # the aerial: a curved lattice, its horn, a counterweight. zero: the axis
    r=Room('ft_dish',eye=(0,3,18)); B=Far(); w,h=11.,4.6; f=lambda x,y:-.9+.030*x*x+.05*(y-2.6)**2-.9
    xs=np.linspace(-w/2,w/2,13); ys=np.linspace(.6,.6+h,6)
    for o in(-1,1): r.add(np.array([[(x,y,-f(x,y)*-1+o*.05) for x in xs] for y in ys]),'poly','b9beb8' if o<0 else '8f958f',out=(0,2.6,o*90),dens=.8)
    for y in(ys[0],ys[-1]): r.tube([(x,y,f(x,y)) for x in xs],.13,'steel',ST,n=8,dens=.8)
    for x in(xs[0],xs[-1]): r.tube([(x,y,f(x,y)) for y in ys],.13,'steel',ST,n=8,dens=.8)
    for x in xs[2:-1:2]: r.tube([(x,y,f(x,y)+.16) for y in ys],.09,'steel',ST,n=6,dens=.7)
    r.box(O.at(0,.35,0),2.2,.7,2.,.1,'steel',OL,dens=.9); r.tube([(0,.5,.4),(0,2.6,.0)],.3,'steel',OL,n=10,dens=.8); r.tube([(0,.6,-.6),(0,1.4,-3.6),(0,2.4,-4.4)],.12,'steel',LG,n=8,dens=.8); r.box(O.at(0,2.6,-4.3),.9,.9,.8,.08,'steel',ST,dens=1.); r.box(O.at(0,1.4,1.9),2.6,1.2,1.2,.1,'steel',OD,dens=.8); B.box(-5.5,5.5,-1.2,.2,.6,5.2); end(r,[((9,5,-13),(0,2.6,0),46),((-10,5,12),(0,2.6,0),46)],B,13.,1); return r
def gun_base(): # sandbags in a ring with a gap at the back, the column
    r=Room('ft_gun_base',eye=(0,8,16)); B=Far(); q=np.random.default_rng(5); r.lathe(UPZ(O),[(5.2,0),(5.2,.2),(5.,.28),(0,.28)],'poly','8b8c88',n=32,tex=CON,dens=.5)
    for lay in range(4):
        n=17
        for i in range(n):
            a=(i+.5*(lay%2))/n*2*pi
            if abs(math.atan2(math.sin(a-pi/2),math.cos(a-pi/2)))<.42: continue
            g_=q.uniform(.84,1.08); c='%02x%02x%02x'%tuple(int(v*g_) for v in(0xa4,0x96,0x76)); r.box(Frame((4.1*math.cos(a),.62+lay*.62,4.1*math.sin(a)),RY(pi/2-a)),1.62,.66,1.0,.3,'fabric',c,q=1,dens=.8)
    for k in range(8): a=pi/2+pi/4*(k+.0); r.solid(Frame((4.1*math.cos(a),1.4,4.1*math.sin(a)),RY(pi/2-a)),3.2,2.8,1.) if abs(math.atan2(math.sin(a-pi/2),math.cos(a-pi/2)))>.3 else None
    r.lathe(UPZ(O.at(0,.28,0)),[(1.5,0),(1.5,.3),(.75,.6),(.6,2.2),(.95,2.5),(.95,2.9),(0,2.9)],'steel',OL,n=24,dens=.9); bolts(r,O.at(0,.58,0),1.25,8); r.solid(O.at(0,1.6,0),1.6,3,1.6); r.box(O.at(1.9,.9,1.6),1.8,1.2,1.,.08,'steel',OD,dens=.9); r.box(O.at(1.9,1.0,2.12),1.2,.4,.04,.02,'poly',YE,dens=1.); B.box(-4.5,4.5,-4.5,4.5,0,2.9); end(r,[((9,8,12),(0,1.4,0),46),((-8,5,-10),(0,1.4,0),46)],B,13.,1); return r
def gun_head(): # the sentry: two barrels, a drum, an eye. zero: its axis
    r=Room('ft_gun_head',eye=(0,3,12)); B=Far(); r.lathe(UPZ(O),[(1.,0),(1.,.3),(.7,.42),(0,.42)],'steel',ST,n=20,dens=1.); r.box(O.at(0,1.25,.3),2.,1.7,3.4,.22,'steel',OL,dens=1.); r.box(O.at(0,2.25,.5),1.5,.5,2.2,.12,'steel',OD,dens=1.); r.box(O.at(0,1.1,-1.55),1.3,1.1,.6,.1,'steel',ST,dens=1.)
    for s in(-1,1): F=Frame((s*.36,1.15,0),RY(pi)); r.lathe(F,[(.26,1.8),(.26,2.9),(.17,2.95),(.17,5.3),(.25,5.35),(.25,6.1),(.15,6.12),(.12,5.8),(0,5.7)],'steel',DK,n=14,dens=1.2); [r.lathe(F,[(.29,z),(.29,z+.1)],'steel',LG,n=14,dens=1.) for z in(2.0,2.3,2.6)]
    cylx(r,(1.45,1.1,.4),.85,.95,OD,n=20,dens=1.); cylx(r,(1.95,1.1,.4),.5,.08,ST,n=16,dens=1.); r.tube([(1.2,1.6,-.3),(.9,1.7,-.9),(.45,1.5,-1.3)],.16,'steel',LG,n=8,dens=1.)
    r.box(O.at(-1.35,1.6,-.2),.75,.9,1.7,.1,'steel',ST,dens=1.); r.lathe(Frame((-1.35,1.75,-1.04),RY(pi)),[(.26,0),(.26,.1),(.2,.12),(0,.06)],'poly','0c2a36',n=16,dens=1.6); r.lathe(Frame((-1.35,1.28,-1.04),RY(pi)),[(.12,0),(.12,.08),(0,.09)],'poly','c02018',n=12,dens=1.6)
    r.tube([(.5,2.4,1.3),(.5,3.7,1.3)],.05,'steel',LG,n=6,dens=.8); r.box(O.at(0,1.2,2.06),1.4,1.,.12,.05,'steel',OD,dens=1.); B.box(-1,1,-1.6,2,.3,2.4); end(r,[((6,4,-8),(0,1.2,-1),46),((-6,4,7),(0,1.2,-1),46)],B,22.,1); return r
def tower(): # a watch tower: four legs with braces, a cabin with a parapet, a roof, a ladder at the back (+z)
    r=Room('ft_tower',eye=(0,16,40)); B=Far(); H=17.; a=4.6; b=3.6
    def leg(p,q,w,c=OL): r.tube([p,q],w,'steel',c,n=8,dens=.6)
    for sx in(-1,1):
        for sz in(-1,1): leg((sx*a,0,sz*a),(sx*b,H,sz*b),.34); r.block(O.at(sx*a,.3,sz*a),2.,.6,2.,'poly','8b8c88',tex=CON,skip='b',dens=.6); r.solid(O.at(sx*4.1,H/2,sz*4.1),1.2,H,1.2)
    for i in range(3):
        y0,y1=1.+i*5.4,1.+(i+1)*5.2; k0,k1=a+(b-a)*y0/H,a+(b-a)*y1/H
        for s in(-1,1): leg((-k0,y0,s*k0),(k1,y1,s*k1),.14,ST); leg((k0,y0,s*k0),(-k1,y1,s*k1),.14,ST); leg((s*k0,y0,-k0),(s*k1,y1,k1),.14,ST); leg((s*k0,y0,k0),(s*k1,y1,-k1),.14,ST); leg((-k1,y1,s*k1),(k1,y1,s*k1),.18,OL); leg((s*k1,y1,-k1),(s*k1,y1,k1),.18,OL)
    r.block(O.at(0,H+.2,0),11.,.5,11.,'wood','7a6246',tex=WOD,dens=.5); r.solid(O.at(0,H+.2,0),11.,.5,11.)
    for F,w in((O.at(0,H+.45,5.4),11.),(O.at(0,H+.45,-5.4,RY(pi)),11.),(O.at(5.4,H+.45,0,RY(pi/2)),11.),(O.at(-5.4,H+.45,0,RY(-pi/2)),11.)):
        r.block(F.at(0,1.7,0),w,3.4,.24,'steel',OL,tex=PANEL(OL,1.6),dens=.6); r.box(F.at(0,3.5,0),w+.2,.24,.5,.05,'steel',ST,dens=.6); r.solid(F.at(0,1.7,0),w,3.6,.4)
    for sx in(-1,1):
        for sz in(-1,1): leg((sx*5.2,H+.4,sz*5.2),(sx*5.2,H+9.,sz*5.2),.2,ST)
    for F in(O,O.at(0,0,0,RY(pi/2)),O.at(0,0,0,RY(pi)),O.at(0,0,0,RY(-pi/2))): r.add(np.array([[F([-6.6,H+8.8,6.6]),F([6.6,H+8.8,6.6])],[F([-.6,H+11.4,.6]),F([.6,H+11.4,.6])]]),'steel','3d4438',tex=PANEL('3d4438',1.1),out=tuple(F([0,H+80,60])),dens=.6); r.add(np.array([[F([-6.6,H+8.7,6.6]),F([6.6,H+8.7,6.6])],[F([-.6,H+11.2,.6]),F([.6,H+11.2,.6])]]),'poly','5a5046',out=tuple(F([0,-90,0])),dens=.4)
    for s in(-1,1): leg((s*.9,.3,5.9),(s*.9,H+4.,5.9),.12,LG)
    for i in range(15): leg((-.9,1.2+i*1.15,5.9),(.9,1.2+i*1.15,5.9),.08,LG)
    r.box(O.at(3.6,H+5.,-5.6),1.6,1.3,1.4,.15,'steel',ST,dens=.8); r.lathe(Frame((3.6,H+5.,-6.32),RY(pi)),[(.55,0),(.55,.16),(0,.1)],'poly','fff4d8',n=16,dens=1.); r.bulb((0,H+7.6,0),'ffe2b0',18,.9,night=True); B.box(-5.5,5.5,-5.5,5.5,H,H+3.8); B.box(-6,6,-6,6,H+8.8,H+10.2); [B.box(sx*4-.4,sx*4+.4,sz*4-.4,sz*4+.4,0,H,False) for sx in(-1,1) for sz in(-1,1)]
    end(r,[((26,16,30),(0,13,0),52),((-16,26,-22),(0,18,0),50)],B,8.,2); return r
def fence(): # one field of twelve studs along x; the street side is -z
    r=Room('ft_fence',eye=(0,6,16)); B=Far(); w=12.; r.block(O.at(0,.8,0),w,1.6,1.3,'poly','96978f',tex=CON,skip='b',dens=.6); r.block(O.at(0,1.7,0),w,.2,1.5,'poly','a9aaa2',skip='b',dens=.5)
    r.block(O.at(-w/2+.35,4.6,0),.6,6.,.6,'steel',ST,skip='tb',dens=.7); r.block(O.at(-w/2+.35,7.75,0),.8,.3,.8,'steel',LG,dens=.7)
    for y in(2.4,7.1): r.block(O.at(0,y,0),w-.5,.26,.26,'steel',ST,skip='lr',dens=.5)
    for i in range(15): r.block(O.at(-w/2+1.05+i*.75,4.7,0),.16,4.9,.16,'steel','343a40',skip='tb',dens=.5)
    for k in range(3): r.tube([(-w/2+.35,8.1+k*.32,-.1-k*.25),(0,8.02+k*.32,-.1-k*.25),(w/2+.35,8.1+k*.32,-.1-k*.25)],.045,'steel',LG,n=5,dens=.5)
    r.block(O.at(-w/2+.35,8.3,-.3),.18,1.3,.18,'steel',LG,skip='b',dens=.6); r.flat(O.at(1.4,4.9,-.14,RY(pi)),2.2,1.5,'poly','ffffff',tex=image(words(220,150,YE,[('СТОЙ',110,48,58,'16181a','Oswald:bold'),('СТРЕЛЯЮТ',110,108,36,'16181a','Oswald:bold')])),dens=1.6); r.flat(O.at(1.4,4.9,.02),2.2,1.5,'steel','3a3f44',dens=.6)
    r.solid(O.at(0,4.,0),w,8.,.9); B.box(-6,6,-.6,.6,0,1.8); B.poly((-6,1.8,0),(6,1.8,0),(6,7.4,0),(-6,7.4,0)); end(r,[((9,6,-15),(0,4,0),46),((-8,5,13),(0,4,0),46)],B,12.,1); return r
def gate(): # two posts of concrete, two wings of steel, the board over them; 22 across
    r=Room('ft_gate',eye=(0,8,30)); B=Far()
    for s in(-1,1):
        r.block(O.at(s*9.6,5.,0),2.8,10.,2.8,'poly','96978f',tex=CON,skip='b',dens=.5); r.block(O.at(s*9.6,10.2,0),3.3,.5,3.3,'poly','a9aaa2',dens=.5); r.solid(O.at(s*9.6,5.,0),2.8,10.4,2.8); [r.box(O.at(s*9.6,1.6,zz*1.43),2.8,2.2,.05,.02,'poly','ffffff',tex=haz,dens=.9) for zz in(-1,1)]
        r.box(O.at(s*4.15,4.3,0),8.,7.8,.36,.08,'steel',OL,tex=PANEL(OL,1.),dens=.6); [r.box(O.at(s*4.15,y,0),8.1,.4,.6,.06,'steel',ST,dens=.6) for y in(.6,4.3,8.)]; r.box(O.at(s*.35,4.3,0),.5,7.8,.6,.06,'steel',ST,dens=.6)
        r.box(O.at(s*9.6,11.2,0),.9,1.4,.9,.2,'poly','e8b23a',dens=1.); r.bulb((s*9.6,11.4,0),'ffb050',18,1.,night=True)
    r.solid(O.at(0,4.3,0),16.6,8.6,.8); r.box(O.at(0,11.3,0),16.6,2.4,.7,.08,'steel',DK,dens=.6)
    for F in(O.at(0,11.3,.37),O.at(0,11.3,-.37,RY(pi))): r.flat(F,15.6,1.9,'poly','ffffff',tex=image(words(936,114,'14171b',[('SOLITUDE  •  ЧАСТНАЯ ТЕРРИТОРИЯ',468,57,62,'ffd98a','Oswald:bold')])),dens=1.6)
    B.box(-11,-8.2,-1.4,1.4,0,10.4); B.box(8.2,11,-1.4,1.4,0,10.4); B.box(-8.2,8.2,-.3,.3,.3,8.2); B.box(-8.3,8.3,-.4,.4,10.1,12.5); end(r,[((14,8,24),(0,6,0),50),((-10,6,-22),(0,6,0),50)],B,10.,1); return r
def lamp(): # a searchlight on its stand; the glass is a neon part of the game. zero: the axis of the drum at y=4.4
    r=Room('ft_lamp',eye=(0,5,14)); B=Far(); r.lathe(UPZ(O),[(1.6,0),(1.6,.3),(.5,.6),(.36,2.6),(0,2.6)],'steel',OL,n=20,dens=.9)
    for s in(-1,1): r.box(O.at(s*1.75,3.7,0),.24,2.4,.7,.06,'steel',ST,dens=.9); cylx(r,(s*1.9,4.4,0),.3,.2,LG,dens=1.)
    r.box(O.at(0,2.65,0),3.7,.26,.7,.06,'steel',ST,dens=.9); r.solid(O.at(0,2.4,0),3,4.8,3); B.box(-1.7,1.7,-1,1,0,4.8); end(r,[((6,5,8),(0,2.6,0),46),((-5,4,-8),(0,2.6,0),46)],B,18.,1); return r
def lamp_head():
    r=Room('ft_lamp_head',eye=(0,2,8)); B=Far(); r.lathe(Frame((0,0,0),RY(pi)),[(0,-1.5),(.7,-1.4),(1.2,-.9),(1.4,-.2),(1.4,1.1),(1.52,1.12),(1.52,1.35),(1.36,1.36),(1.3,1.0),(0,1.0)],'steel',OL,n=26,dens=1.); r.lathe(Frame((0,0,-.98),RY(pi)),[(1.3,0.02),(0,.04)],'poly','fff6df',n=26,dens=1.); [r.box(O.at(x,0,-1.32),.07,2.7*math.sqrt(max(.05,1-(x/1.45)**2)),.07,.02,'steel',ST,dens=.8) for x in(-.9,-.3,.3,.9)]; B.box(-1.4,1.4,-1.3,1.4,-1.4,1.4); end(r,[((4,2,-6),(0,0,0),46),((-4,2,5),(0,0,0),46)],B,22.,1); return r
def buoy(): # the ring of the forbidden zone: y=0 is the water
    r=Room('ft_buoy',eye=(0,6,16)); B=Far(); r.lathe(UPZ(O.at(0,-1.6,0)),[(1.2,0),(2.5,.6),(2.7,1.6),(2.7,2.3),(2.3,2.9),(0,3.)],'steel','c23a24',n=24,dens=.7); r.lathe(UPZ(O.at(0,-1.6,0)),[(2.72,1.7),(2.72,2.2)],'poly',WH,n=24,dens=.7)
    for a in(pi/4,3*pi/4,5*pi/4,7*pi/4): r.tube([(1.7*math.cos(a),1.2,1.7*math.sin(a)),(.5*math.cos(a),6.4,.5*math.sin(a))],.13,'steel',ST,n=8,dens=.7)
    for y,k in((3.,1.28),(4.7,.9)): r.tube([(k*math.cos(a),y,k*math.sin(a)) for a in np.linspace(pi/4,2*pi+pi/4,5)],.09,'steel',ST,n=6,dens=.6)
    for F in(O.at(0,3.9,1.15),O.at(0,3.9,-1.15,RY(pi))): r.flat(F,2.8,1.7,'poly','ffffff',tex=image(words(280,170,YE,[('ЗАПРЕТНАЯ',140,56,46,'16181a','Oswald:bold'),('ЗОНА',140,116,56,'16181a','Oswald:bold')])),dens=1.6)
    r.lathe(UPZ(O.at(0,6.4,0)),[(.6,0),(.6,.2),(.42,.3),(.42,1.),(.2,1.25),(0,1.3)],'poly','ff5a3a',n=16,dens=1.); B.box(-2.4,2.4,-2.4,2.4,-1,1.3); B.box(-1.2,1.2,-1.2,1.2,1.3,6.4); end(r,[((8,5,12),(0,2.6,0),46),((-6,4,-9),(0,2.6,0),46)],B,14.,1); return r
def chart(X,Y,c,w,h): # the island on the screen: rings of the radar, the land, marks
    im=np.ones(X.shape+(3,))*hexc('06161a'); u,v=(X-.5)*w/h,Y-.5; d=np.hypot(u,v); a=np.arctan2(v,u)
    for k in(.14,.27,.40): im=np.where((np.abs(d-k)<.004)[...,None],hexc('1f6b5a'),im)
    im=np.where(((np.abs(u)<.0025)|(np.abs(v)<.0025))[...,None],hexc('1a4f45'),im); im=np.where((d<.085+.012*np.sin(3*a)+.008*np.sin(5*a+1))[...,None],hexc('2f8f6a'),im); sw=np.mod(a+.6,2*pi)/(2*pi); im=im+((d<.44)*np.clip(1-sw*3.2,0,1)*.35)[...,None]*hexc('49d6a0')
    for x,y,k in((.24,.12,'ff5a3a'),(-.3,-.16,'ff5a3a'),(.10,-.22,'ffd24a')): im=np.where((np.hypot(u-x,v-y)<.014)[...,None],hexc(k),im)
    return im
def console(): # the board of the guard: a desk in a frame with two screens
    r=Room('ft_console',eye=(0,6,12)); B=Far(); r.box(O.at(0,.3,0),6.,.6,3.4,.1,'steel',ST,dens=.8); r.box(O.at(0,1.9,.2),5.6,2.8,2.4,.14,'steel',OL,dens=.8); D_=O.at(0,3.55,.75,RX(-.38)); r.box(D_,5.6,.24,2.2,.06,'steel',OD,dens=.9)
    q=np.random.default_rng(8)
    for i in range(11):
        for j in range(3): r.block(D_.at(-2.4+i*.48,.18,-.6+j*.5),.26,.14,.26,'poly',['c02018','d8a21e','3a8f5a','8b9298','2b4f7a'][q.integers(5)],skip='b',dens=1.2)
    S_=O.at(0,5.35,-.35,RX(-.10)); r.box(S_,5.6,3.,.4,.12,'steel',ST,dens=.8); r.flat(S_.at(-1.15,0,.21),3.,2.5,'poly','ffffff',tex=chart,dens=2.4); r.flat(S_.at(1.62,.35,.21),1.9,1.8,'poly','ffffff',tex=image(words(190,180,'0a1418',[('ОХРАНА',95,30,34,'ffd98a','Oswald:bold'),('ПВО',95,74,30,'7fe3b0','Oswald:bold'),('ТУРЕЛИ',95,110,30,'7fe3b0','Oswald:bold'),('ПОСТЫ',95,146,30,'7fe3b0','Oswald:bold')])),dens=2.4); r.box(S_.at(1.62,-1.05,.24),1.9,.5,.08,.03,'steel',DK,dens=1.)
    r.box(O.at(0,7.35,-.6),6.6,.3,3.2,.08,'steel',OL,dens=.7); [r.box(O.at(s*3.,4.,-1.),.3,7.,.4,.05,'steel',ST,dens=.7) for s in(-1,1)]; r.bulb((0,6.9,1.2),'dff4ff',12,.8,night=True); r.solid(O.at(0,2.4,0),6.,4.8,3.); B.box(-2.8,2.8,-1,1.4,0,7); end(r,[((6,7,11),(0,3.9,0),46),((0,6,8),(0,4.4,0),46)],B,20.,1); return r
ALLF=dict(aa_base=aa_base,aa_head=aa_head,aa_tubes=aa_tubes,missile=missile,radar=radar,dish=dish,gun_base=gun_base,gun_head=gun_head,tower=tower,fence=fence,gate=gate,lamp=lamp,lamp_head=lamp_head,buoy=buoy,console=console)
if __name__=='__main__':
    for n in TODO_ or ALLF: ALLF[n]()
