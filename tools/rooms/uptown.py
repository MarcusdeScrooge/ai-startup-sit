"""R158. The streets beside Central Park: rows of rich town houses, the UPTOWN MUSEUM with real halls behind its columns.
python3 uptown.py [--quick] kind ...   |   python3 uptown.py together OUT kind ...  (far bodies of new and of older houses in one file)"""
import sys; FAST_='--quick' in sys.argv; TODO_=[a for a in sys.argv[1:] if not a.startswith('-')]; sys.argv=['x']+(['--quick'] if FAST_ else [])
sys.path[:0]=['/home/claude/ai-startup-sit/tools/rooms','/home/claude/rooms']
import os, boroughs as BO; from boroughs import *
LIM='ph:Bricks075A:13:0:.35'; MAR='ph:Marble006:22:0:.12'; MA2='ph:Marble014:20:0:.1'; PAR='ph:Wood066:7:0:.25'; OUT='/home/claude/rooms/out/'
def townrow(name,spec,seed): # five houses of the rich, wall to wall: stone below, tall windows on the first floor, a cornice each, doors with lamps
    r=Room('up_'+name,eye=(0,40,110)); B=Far(); n,w=5,20.; W=n*w; Z0,Z1=-24,18; q=np.random.default_rng(seed); X0=-W/2
    for i,(col,tex,trim,floors,door_c,bow) in enumerate(spec):
        x=X0+w*(i+.5); FH=11.4; h=13.6+FH*(floors-1)+2.; F=O.at(x,0,Z1); K=O.at(x,0,Z0,RY(pi))
        r.flat(F.at(0,h/2,0),w,h,'poly',col,tex=tex,dens=.6); r.flat(K.at(0,h/2,0),w,h,'poly','8d7f70',tex=BRK,dens=.35); r.flat(UP(O.at(x,h,(Z0+Z1)/2)),w,Z1-Z0,'poly','5b5a57',tex=AS,dens=.14); B.box(x-w/2,x+w/2,Z0,Z1,0,h+2.4)
        for s in(-1,1): # the party walls where they stand out
            o=spec[i+s] if 0<=i+s<n else None; ho=13.6+FH*(o[3]-1)+2. if o else 0
            if ho<h: r.flat(Frame((x+s*w/2,(h+ho)/2,(Z0+Z1)/2),RY(s*pi/2)),Z1-Z0,h-ho,'poly',col if ho<1 else '8d7f70',tex=tex if ho<1 else BRK,dens=.45)
        r.block(F.at(0,6.3,.25),w,12.6,.7,'poly',trim,tex=LIM,skip='kb',dens=.55); r.block(F.at(0,12.9,.6),w,.9,1.5,'poly',trim,skip='k',dens=.5); d=-5.4 if i%2 else 5.4
        door(r,F.at(d,1.2,.6),4.4,9.,door_c,trim,lights=False,arch=False); r.block(F.at(d,.6,2.2),7.,1.2,3.,'poly','b5ab9a',tex=CON,skip='kb',dens=.5); r.block(F.at(d,.3,4.2),7.8,.6,1.2,'poly','b5ab9a',tex=CON,skip='kb',dens=.4); r.solid(F.at(d,.6,2.6),7.4,1.2,3.6); [r.block(F.at(d+s*3.1,8.,1.2),.7,1.5,.7,'poly','ffe2ae',dens=.6) for s in(-1,1)]
        [win(r,F.at(-d*.9+a,6.4,.62),3.4,7.4,seed*7+i*11+int(a),fr='2a2d30',lin_=trim) for a in(-2.3,2.3)]; r.bulb(tuple(F([d,8,3.4])),'ffd9a0',24,1.,night=True) if i%2==0 else None
        if bow: r.block(F.at(0,13.4+(h-16)/2-2,1.1),11.,h-20,2.2,'poly',col,tex=tex,skip='kb',dens=.5); r.block(F.at(0,h-6.2,1.2),11.8,.8,2.8,'poly',trim,skip='k',dens=.4)
        zf=2.24 if bow else .04
        for k in range(floors-1):
            y=13.6+FH*k+5.6; hh=8. if k==0 else 6.8 if k<floors-2 else 5.6
            for a in((-2.7,2.7) if bow and k<floors-2 else (-6.,0.,6.)): win(r,F.at(a,y,zf if (bow and k<floors-2) else .04),3.8,hh,seed*31+i*17+k*5+int(a),fr='2a2d30' if i%3==0 else 'f1ede4',lin_=trim,ac=q.random()<.08)
            if k==0 and not bow: r.block(F.at(0,14.4,1.5),16.,.5,3.,'poly',trim,skip='k',dens=.5); [r.block(F.at(a,16.2,2.9),.14,3.2,.14,'steel','22262a',skip='tb',dens=.3) for a in np.arange(-7.8,7.9,1.3)]; r.block(F.at(0,17.8,2.9),16.,.24,.24,'steel','22262a',dens=.3)
            for a in(-5.,4.6): win(r,K.at(a,y,.04),3.6,6.,seed*13+i*3+k+int(a),fr='d9d4c8',lin_='b9b2a4')
        r.block(F.at(0,h+.6,1.1),w,2.2,3.,'poly',trim,skip='k',dens=.5); r.block(F.at(0,h-.9,.6),w,1.,1.6,'poly',trim,skip='k',dens=.4); [r.block(F.at(-w/2+1.4+j*2.45,h-.7,1.5),.6,1.,1.6,'poly',trim,skip='k',dens=.3) for j in range(8)]; r.block(K.at(0,h+.8,-.3),w,1.6,.7,'poly','8a8276',skip='b',dens=.3)
        r.block(O.at(x+q.uniform(-4,4),h+4.,q.uniform(-14,-4)),7.,8.,9.,'poly','7d6f60',tex=BRK,skip='b',dens=.4) if i%2 else r.block(O.at(x,h+1.6,-8),9,3.,6,'poly','8fa3a8',skip='b',dens=.4)
        for a in(-w/2+.4,): r.block(F.at(a,2.2,5.6),.3,4.4,.3,'steel','22262a',skip='b',dens=.3)
        if i%2: beds(r,x+2.2,x+8.6,Z1+2.4,seed+i)
    H=max(13.6+11.4*(s[3]-1)+2. for s in spec); r.solid(O.at(0,H/2,(Z0+Z1)/2),W,H,Z1-Z0); end(r,CAM(100,60,42),B,5.5,2); return r
def town_a(): return townrow('town_a',[('d8cbb0',LIM,'e6dcc6',5,'1f3a30',True),('8f4f3d',BRK,'e0d6c0',4,'1c1f24',False),('cfc6b4',LIM,'e6e0d2',5,'5a1f24',False),('7d4638',BRK,'d8ceb8',4,'1c1f24',True),('d2c09c',LIM,'e6dcc6',5,'22364e',False)],41)
def town_b(): return townrow('town_b',[('6f4a3c',BR2,'8a6a56',4,'3a2418',False),('d9d0bd',LIM,'ece4d2',5,'1c1f24',True),('9a5a44',BRK,'e6dcc6',5,'1f3a30',False),('5f4438',BR2,'7f6352',4,'5a1f24',True),('c8b48e',LIM,'e6dcc6',4,'1c1f24',False)],77)
# R172: the same rows, but the house in the middle is hollow: a real way in, rooms behind it (stoop.py makes them and out/town_X_in.json with their boxes and marks).
# town_r: Upper East Side. town_s: Upper West Side, brown stone; its five houses are of one height, and one lives on their roofs: a hatch, a loft for pigeons, a shed, washing
shell_=lambda v: abs(v['p'][0])>9.5 or v['p'][2]>17.5 or v['p'][2]<-23.5 or v['p'][1]>24
def walkrow(name,key,spec,seed,roof):
    import json
    r=Room('up_'+name,eye=(0,40,110)); B=Far(); n,w=5,20.; W=n*w; Z0,Z1=-24,18; q=np.random.default_rng(seed); X0=-W/2; I=json.load(open(OUT+f'town_{key}_in.json'))
    for i,(col,tex,trim,floors,door_c,bow) in enumerate(spec):
        x=X0+w*(i+.5); FH=11.4; h=13.6+FH*(floors-1)+2.; F=O.at(x,0,Z1); K=O.at(x,0,Z0,RY(pi)); way=i==2; d=-5.4 if i%2 else 5.4
        if way: # the front round the opening: x 3.2..7.6, y 1.2..10
            [r.flat(F.at((a+b)/2,(y0+y1)/2,0),b-a,y1-y0,'poly',col,tex=tex,dens=.6) for a,b,y0,y1 in((-10,3.2,0,h),(7.6,10,0,h),(3.2,7.6,10.,h),(3.2,7.6,0,1.2))]; [r.block(F.at((a+b)/2,(y0+y1)/2,.25),b-a,y1-y0,.7,'poly',trim,tex=LIM,skip='k',dens=.55) for a,b,y0,y1 in((-10,3.2,0,12.6),(7.6,10,0,12.6),(3.2,7.6,10.,12.6),(3.2,7.6,0,1.2))]
            [r.block(F.at(d+s*2.55,5.8,.75),.7,9.2,.5,'poly','f4efe4',skip='k',dens=.6) for s in(-1,1)]; r.block(F.at(d,10.5,.8),6.,.9,.6,'poly','f4efe4',skip='k',dens=.6); [r.block(F.at(d+s*3.3,11.5,1.2),.8,1.,1.6,'poly',trim,skip='k',dens=.5) for s in(-1,1)]; r.block(F.at(d,12.2,1.5),8.4,.5,2.4,'poly',trim,skip='k',dens=.5)
        else: r.flat(F.at(0,h/2,0),w,h,'poly',col,tex=tex,dens=.6); r.block(F.at(0,6.3,.25),w,12.6,.7,'poly',trim,tex=LIM,skip='kb',dens=.55); door(r,F.at(d,1.2,.6),4.4,9.,door_c,trim,lights=False,arch=False)
        r.flat(K.at(0,h/2,0),w,h,'poly','8d7f70',tex=BRK,dens=.35); r.flat(UP(O.at(x,h,(Z0+Z1)/2)),w,Z1-Z0,'poly','5b5a57',tex=AS,dens=.3 if roof else .14); B.box(x-w/2,x+w/2,Z0,Z1,0,h+2.4)
        for s in(-1,1):
            o=spec[i+s] if 0<=i+s<n else None; ho=13.6+FH*(o[3]-1)+2. if o else 0
            if ho<h: r.flat(Frame((x+s*w/2,(h+ho)/2,(Z0+Z1)/2),RY(s*pi/2)),Z1-Z0,h-ho,'poly',col if ho<1 else '8d7f70',tex=tex if ho<1 else BRK,dens=.45)
        r.block(F.at(0,12.9,.6),w,.9,1.5,'poly',trim,skip='k',dens=.5); r.block(F.at(d,.6,2.2),7.,1.2,3.,'poly','b5ab9a',tex=CON,skip='kb',dens=.5); r.block(F.at(d,.3,4.2),7.8,.6,1.2,'poly','b5ab9a',tex=CON,skip='kb',dens=.4); r.solid(F.at(d,.6,2.6),7.4,1.2,3.6); [r.block(F.at(d+s*3.1+(s*.5 if way else 0),8.,1.2),.7,1.5,.7,'poly','ffe2ae',dens=.6) for s in(-1,1)]
        [win(r,F.at(a,6.4 if not way else 7.2,.62),3.4,7.4 if not way else 6.4,seed*7+i*11+int(a),fr='2a2d30',lin_=trim) for a in((-d*.9-2.3,-d*.9+2.3) if not way else (-6.2,-1.))]; r.bulb(tuple(F([d,8,3.4])),'ffd9a0',24,1.,night=True) if i%2==0 else None
        if bow: r.block(F.at(0,13.4+(h-16)/2-2,1.1),11.,h-20,2.2,'poly',col,tex=tex,skip='kb',dens=.5); r.block(F.at(0,h-6.2,1.2),11.8,.8,2.8,'poly',trim,skip='k',dens=.4)
        zf=2.24 if bow else .04
        for k in range(floors-1):
            y=13.6+FH*k+5.6; hh=8. if k==0 else 6.8 if k<floors-2 else 5.6
            for a in((-2.7,2.7) if bow and k<floors-2 else (-6.,0.,6.)): win(r,F.at(a,y,zf if (bow and k<floors-2) else .04),3.8,hh,seed*31+i*17+k*5+int(a),fr='2a2d30' if i%3==0 else 'f1ede4',lin_=trim,ac=q.random()<.08)
            if k==0 and not bow and not(roof and i==3): r.block(F.at(0,14.4,1.5),16.,.5,3.,'poly',trim,skip='k',dens=.5); [r.block(F.at(a,16.2,2.9),.14,3.2,.14,'steel','22262a',skip='tb',dens=.3) for a in np.arange(-7.8,7.9,1.3)]; r.block(F.at(0,17.8,2.9),16.,.24,.24,'steel','22262a',dens=.3)
            for a in(-5.,4.6): win(r,K.at(a,y,.04),3.6,6.,seed*13+i*3+k+int(a),fr='d9d4c8',lin_='b9b2a4')
        if roof and i==3: RW.escape(r,F,0,[13.6+FH*k+1.6 for k in range(floors-1)],w=12.)
        r.block(F.at(0,h+.6,1.1),w,2.2,3.,'poly',trim,skip='k' if not roof else '',dens=.5); r.block(F.at(0,h-.9,.6),w,1.,1.6,'poly',trim,skip='k',dens=.4); [r.block(F.at(-w/2+1.4+j*2.45,h-.7,1.5),.6,1.,1.6,'poly',trim,skip='k',dens=.3) for j in range(8)]; r.block(K.at(0,h+.8,-.3),w,1.6,.7,'poly','8a8276',skip='b',dens=.3)
        if not roof: r.block(O.at(x+q.uniform(-4,4),h+4.,q.uniform(-14,-4)),7.,8.,9.,'poly','7d6f60',tex=BRK,skip='b',dens=.4) if i%2 else r.block(O.at(x,h+1.6,-8),9,3.,6,'poly','8fa3a8',skip='b',dens=.4)
        for a in(-w/2+.4,): r.block(F.at(a,2.2,5.6),.3,4.4,.3,'steel','22262a',skip='b',dens=.3)
        if i%2: beds(r,x+2.2,x+8.6,Z1+2.4,seed+i)
    H=13.6+11.4*(max(s[3] for s in spec)-1)+2.; M=(Z0+Z1)/2
    if roof:
        h=H; r.solid(O.at(0,h+.8,Z1+1.1),W,1.8,3.); r.solid(O.at(0,h+.8,Z0+.3),W,1.6,.8); RW.tank(r,(-41,h,-11),.95); r.solid(O.at(-41,h+7,-11),7.4,14,7.4)
        P=O.at(-20,h,-13); r.block(P.at(0,.5,0),9.,1.,6.6,'wood','6a4a30',skip='b',dens=.8); r.block(P.at(0,3.6,-1.4),9.,5.2,3.8,'wood','8a6a46',tex=WOD,dens=.9); r.block(P.at(0,3.4,.55),8.6,4.8,.1,'poly','2a2420',dens=.6) # the loft: boards behind, wire before, perches, a roof that slopes
        [r.block(P.at(a,3.5,2.6),.12,5.,.12,'steel','8d9398',skip='tb',dens=.4) for a in np.arange(-4.4,4.5,.55)]; [r.block(P.at(0,y,2.6),9.,.12,.12,'steel','8d9398',dens=.4) for y in(1.1,2.7,4.3,5.9)]; [r.block(Frame(P([0,y,1.5]),P.R),8.6,.16,.16,'wood','b08a58',dens=.5) for y in(2.2,3.8)]; r.block(Frame(P([0,6.7,-.3]),RX(.16)),10.2,.3,7.6,'steel','4f6a5a',tex='ph:CorrugatedSteel005:5:1.57:.3',dens=.7)
        for a,y in((-3.2,2.5),(-1.1,4.1),(.9,2.5),(2.9,4.1),(3.6,2.5)): [r.lathe(Frame(P([a,y+.28,1.5]),RY(a*2)),[(0,-.5),(.22,-.25),(.28,.05),(.16,.32),(0,.4)],'poly','8f98a4',n=10,dens=1.)]; r.lathe(UPZ(P.at(a,y+.5,1.72)),[(0,-.1),(.15,.05),(.13,.2),(0,.28)],'poly','5d6a78',n=8,dens=1.)
        r.solid(P.at(0,3.4,0),9.2,6.8,6.6); r.mark('loft',(-20,h+3.,-8.4)); r.letters(Frame(P([0,7.4,2.9]),P.R),'PIGEON POST','Oswald:bold',1.3,.1,'poly','f2e8cf',dens=1.)
        G=O.at(4,h,-6); r.block(G.at(0,.6,0),4.6,1.2,4.6,'poly','8d9398',tex=CON,skip='b',dens=.8); r.block(Frame(G([0,1.34,0]),G.R),5.,.3,5.,'steel','3a4048',dens=.9); r.block(G.at(1.6,1.6,0),.3,.4,1.4,'steel','c9a052',dens=.6); r.solid(G.at(0,.75,0),4.8,1.5,4.8); r.mark('hatch',(4,h+2.4,-6))
        r.block(O.at(20,h+4.,-15),8.,8.,8.,'poly','7d6f60',tex=BRK,skip='b',dens=.5); r.block(O.at(20,h+8.2,-15),9.,.4,9.,'poly','5b5a57',dens=.4); r.block(O.at(20,h+3.6,-10.94),3.6,7.2,.16,'steel','4a5560',skip='k',dens=.8); r.solid(O.at(20,h+4.1,-15),8.,8.4,8.)
        [r.block(O.at(a,h+3.2,2),.24,6.4,.24,'steel','3a4048',skip='b',dens=.4) for a in(13,31)]; r.block(O.at(22,h+6.2,2),18,.06,.06,'steel','d9d4c8',dens=.4); [r.block(O.at(14.6+j*2.6,h+4.7+.2*(j%2),2),1.9,2.7-.5*(j%2),.06,'poly',c,dens=.8) for j,c in enumerate(('f4f1ea','7f9fb0','c8553d','f4f1ea','e8b85a','4f6a5a'))]
        [r.box(O.at(38+j*6.4,h+1.7,-12),4.4,3.4,4.6,.2,'steel','a3a8aa',skip='b',dens=.5) for j in range(2)]; r.solid(O.at(41.2,h+1.7,-12),11,3.4,4.8); [r.block(O.at(50.1+.25,h/2+.6,z),.16,h+1.2,.16,'steel','2a2d30',skip='b',dens=.3) for z in(8.9,11.1)]; [r.block(O.at(50.35,1.+j*1.05,10),.12,.12,2.2,'steel','2a2d30',dens=.3) for j in range(int(h/1.05))]; r.mark('ladder',(50.6,0,10)); r.mark('top',(0,h,0))
    for a,b in((-50,-10),(10,50)): r.solid(O.at((a+b)/2,H/2,M),b-a,H,Z1-Z0)
    r.solid(O.at(0,(25.+H)/2,M),20,H-25.,Z1-Z0)
    for v in I['solids']: shell_(v) and r.solids.append(v) # the rest belongs to the rooms: there only while the house is open
    for k_,v in I['marks'].items(): r.marks[k_]=v
    end(r,CAM(100,60,42)+[((60,H+26,60),(0,H,-4),50),((14,7,44),(5,6,10),60)],B,5.5 if not roof else 6.5,2 if not roof else 3); return r
def town_r(): return walkrow('town_r','r',[('cfc6b4',LIM,'e6e0d2',5,'1f3a30',False),('8f4f3d',BRK,'e0d6c0',4,'1c1f24',True),('ddd0b4',LIM,'efe6d2',5,'1f3a30',False),('7d4638',BRK,'d8ceb8',4,'5a1f24',True),('c8bfa9',LIM,'e6dcc6',5,'22364e',False)],53,False)
def town_s(): return walkrow('town_s','s',[('7a4c3a',BR2,'9c6e58',4,'1f3a30',True),('5f3b32',BR2,'87604f',4,'3a2418',False),('8a5a44',BRK,'b58a6c',4,'5a1f24',False),('6f4a3c',BR2,'8a6a56',4,'1c1f24',False),('93644a',BRK,'b58a6c',4,'22364e',True)],91,True)
# ------------------------------------------------------------------ the museum. x to the right, the steps look to +z
GX,GZ0,GZ1,MH=112.,-62.,44.,46.
def art(k,w=256,h=192): # our own pictures for its walls
    q=np.random.default_rng(900+k); Y,X=np.mgrid[0:h,0:w].astype(np.float32); X/=w; Y/=h; n=cv2.resize(cv2.GaussianBlur(q.normal(size=(h//4,w//4)).astype(np.float32),(0,0),3),(w,h)); n/=n.std(); P_=[['1d3b53','e8b04b','c8553d','f2e8cf','6b8f71'],['2b2d42','8d99ae','edf2f4','ef8354','bfc0c0'],['264653','2a9d8f','e9c46a','f4a261','e76f51'],['3d2b3d','a26769','d5b9b2','ece2d0','6d2e46'],['0b3954','bfd7ea','ff6663','e0ff4f','fefffe']][q.integers(5)]; C_=[hexc(c) for c in P_]; m=k%6
    if m==0: # hills and a low sun
        im=C_[3]*(1-Y[...,None])+C_[1]*Y[...,None]; d=np.hypot((X-q.uniform(.3,.7))*w/h,Y-.42); im=np.where((d<.13)[...,None],C_[2],im)
        for i in range(4): y=.5+i*.12+.07*np.sin(X*q.uniform(3,9)+q.uniform(0,6))+.02*n; im=np.where((Y>y)[...,None],(C_[4]*(1-.2*i)+C_[0]*.2*i),im)
    elif m==1: # three fields of colour
        im=np.ones((h,w,3),np.float32)*C_[0]
        for y0,y1,c in((.06,.38,1),(.42,.62,2),(.66,.94,4)): a=np.clip(np.minimum(Y-y0,y1-Y)*22+n*.35,0,1)*np.clip(np.minimum(X-.06,.94-X)*24+n*.3,0,1); im=im*(1-a[...,None])+C_[c]*a[...,None]
    elif m==2: # houses at night
        im=C_[0]*.5*(1+.3*Y[...,None])
        for i in range(16): x0=q.uniform(-.05,.95); ww=q.uniform(.05,.12); t=q.uniform(.25,.7); z=(X>x0)&(X<x0+ww)&(Y>t); im=np.where(z[...,None],C_[0]*(.55+.5*q.random()),im); im=np.where((z&((X*46)%1>.45)&((Y*34)%1>.5)&(np.sin(np.floor(X*46)*12.9+np.floor(Y*34)*78.2)*43758%1>.55))[...,None],C_[1]*1.05,im)
    elif m==3: # circles
        im=np.ones((h,w,3),np.float32)*C_[3]
        for i in range(9): c=q.uniform([.1,.1],[.9,.9]); d=np.hypot((X-c[0])*w/h,Y-c[1]); R_=q.uniform(.08,.3); im=np.where((d<R_)[...,None],im*.35+C_[i%5]*.65,im); im=np.where((np.abs(d-R_*.6)<.008)[...,None],C_[0],im)
    elif m==4: # strokes
        im=np.ones((h,w,3),np.float32)*C_[3]
        for i in range(60): p0=q.uniform(0,1,2)*[w,h]; a=q.normal(.4,.5); L=q.uniform(20,90); im=cv2.line(im.astype(np.float32).copy(),tuple(p0.astype(int).tolist()),tuple((p0+L*np.array([math.cos(a),math.sin(a)])).astype(int).tolist()),tuple(float(v) for v in C_[q.integers(5)]),int(q.uniform(3,14)),cv2.LINE_AA)
    else: # sea and a sail
        im=np.where((Y<.55)[...,None],C_[1]*(1-.3*Y[...,None]),C_[0]*(1+.25*np.sin(Y*90+n)[...,None]*.4)); s=np.abs(X-.55)<(Y-.18)*.34; im=np.where((s&(Y>.18)&(Y<.6))[...,None],C_[3],im); im=np.where(((np.abs(X-.56)<.16-(Y-.6)*1.4)&(Y>.6)&(Y<.66))[...,None],C_[2]*.6,im)
    return np.clip(im*(1+.05*n[...,None]),0,1)
def frame_(r,F,w,h,k,gold='b58a3c',empty=False): # a picture in its frame
    for s in(-1,1): r.block(F.at(s*(w/2+.35),0,.2),.7,h+1.4,.4,'poly',gold,skip='k',dens=.7); r.block(F.at(0,s*(h/2+.35),.2),w,.7,.4,'poly',gold,skip='k',dens=.7)
    r.flat(F.at(0,0,.08),w,h,'poly','ffffff' if not empty else '2c2a28',tex=None if empty else image(art(k,int(w*28),int(h*28))),dens=1.6); r.block(F.at(w/2+1.6,-h/2+.6,.05),1.3,.8,.1,'poly','f4f1ea',skip='k',dens=.6)
def museum(): # what the street sees: a wide house of limestone, eight columns, a gable, steps, banners
    r=Room('up_museum',eye=(0,40,140)); B=Far(); X,Z0,Z1,H=GX,GZ0,GZ1,MH; c='d9cfba'; t='ece4d2'
    for F,w in sides(-X,X,Z0,Z1):
        fr=F.p[2]>Z1-1
        if fr: [r.flat(F.at(s*(w/4+4.),H/2,0),w/2-8.,H,'poly',c,tex=LIM,dens=.5) for s in(-1,1)]; r.flat(F.at(0,(H+20)/2,0),16.,H-20,'poly',c,tex=LIM,dens=.5)
        elif F.p[2]<Z0+1: [r.flat(F.at(s*(w/4+2.5),H/2,0),w/2-5.,H,'poly',c,tex=LIM,dens=.4) for s in(-1,1)]; r.flat(F.at(0,(H+11)/2,0),10.,H-11,'poly',c,tex=LIM,dens=.4)
        else: r.flat(F.at(0,H/2,0),w,H,'poly',c,tex=LIM,dens=.45)
        for a,b in(((-w/2,-8),(8,w/2)) if fr else ((-w/2,-5),(5,w/2)) if F.p[2]<Z0+1 else ((-w/2,w/2),)): r.block(F.at((a+b)/2,2.6,.35),b-a,5.2,.8,'poly','c9bea6',tex=LIM,skip='kb',dens=.45); 
        r.block(F.at(0,H-7.,.3),w+.6,.8,.7,'poly',t,skip='k',dens=.35); r.block(F.at(0,H-.8,1.1),w+4.,1.6,2.8,'poly',t,skip='k',dens=.4); r.block(F.at(0,H-2.2,.7),w+2.4,1.3,1.6,'poly',t,skip='k',dens=.35); r.block(F.at(0,H+1.8,-.6),w,3.6,1.2,'poly',c,skip='b',dens=.35)
        n=int(w//18)
        for i in range(n):
            x=(i-(n-1)/2)*18.
            if fr and abs(x)<46 or F.p[2]<Z0+1 and abs(x)<9: continue
            r.block(F.at(x,19.,.1),9.,20.,.4,'poly','b9ae96',tex=LIM,skip='k',dens=.5); [r.block(F.at(x+s*5.,19.,.5),1.4,22.,1.,'poly',t,skip='k',dens=.4) for s in(-1,1)]; r.block(F.at(x,30.6,.8),13.,1.4,1.8,'poly',t,skip='k',dens=.45); r.block(F.at(x,8.2,.6),12.,1.,1.4,'poly',t,skip='k',dens=.4)
            if not fr or i%2: continue
    r.flat(UP(O.at(0,H,(Z0+Z1)/2)),2*X,Z1-Z0,'poly','6a6864',tex=AS,dens=.1); B.box(-X,X,Z0,Z1,0,H+3.6)
    for x0,x1,z0,z1 in((-34,34,-14,40),(-104,-42,-4,38),(42,104,-4,38)): # glass roofs over the halls
        r.block(O.at((x0+x1)/2,H+2.,(z0+z1)/2),x1-x0,4.,z1-z0,'poly','cfc6b2',skip='tb',dens=.3); G=np.array([(x0,H+4.,z0),(x1,H+4.,z0),(x1,H+4.,z1),(x0,H+4.,z1)],float); m=(z0+z1)/2
        for z,o in((z1,1),(z0,-1)): r.add(np.array([[(x0,H+4.,z),(x1,H+4.,z)],[(x0,H+9.,m),(x1,H+9.,m)]]),'steel','7f98a4',out=(0,900,o*900),tex=lambda X_,Y_,k,p,q_:np.where((((X_*k['W']/6)%1<.06)|((Y_*k['H']/8)%1<.05))[...,None],hexc('d8dcdc'),hexc('6f8b99')),dens=.5)
        [r.add(np.array([[(x,H+4.,z0),(x,H+4.,z1)],[(x,H+9.,m),(x,H+9.,m)]]),'poly','cfc6b2',out=(s*900,0,0),dens=.3) for x,s in((x0,-1),(x1,1))]; B.gable(x0,x1,z0,z1,H+3.6,5.6)
    # the portico
    PZ=62.; r.block(O.at(0,1.7,(Z1+PZ)/2+.6),92,3.4,PZ-Z1+1.2,'poly','c9bea6',tex=LIM,skip='kb',dens=.5); r.solid(O.at(0,1.7,(Z1+PZ)/2+.6),92,3.4,PZ-Z1+1.2); n=7
    for i in range(n): d=(i+.5)*2.; r.block(O.at(0,(3.4-(i+1)*.46)/2,PZ+1.2+d),84,3.4-(i+1)*.46,2.,'poly','d2c7b0',tex=CON,skip='kb',dens=.5)
    A_=math.atan2(3.4,16.); r.solid(Frame((0,1.45,PZ+8.6),RX(A_)),84,.7,16.6); [r.block(O.at(s*45.6,2.7,PZ+8.),7.,5.4,15.,'poly','c9bea6',tex=LIM,skip='b',dens=.45) for s in(-1,1)]; [r.solid(O.at(s*45.6,2.7,PZ+8.),7.,5.4,15.) for s in(-1,1)]
    th=np.linspace(0,2*pi,15)
    for i in range(8):
        x=(i-3.5)*11.6; z=PZ-3.; r.block(O.at(x,4.2,z),6.4,1.6,6.4,'poly',t,skip='b',dens=.4); r.lathe(UPZ(O.at(x,5.,z)),[(2.9,0),(2.95,.5),(2.45,1.),(2.45,9.),(2.3,17.),(2.05,25.),(2.4,25.4),(2.9,26.4)],'poly',t,n=16,crease=40,tex=lambda X_,Y_,k,p,q_:np.ones((q_,p,3))*hexc(t)*(.80+.24*np.abs(np.sin(X_*pi*16)))[...,None],dens=.6); r.block(O.at(x,32.2,z),6.4,1.6,6.4,'poly',t,dens=.4); r.solid(O.at(x,18,z),4.6,29,4.6)
    r.block(O.at(0,35.4,(Z1+PZ)/2),94,4.8,PZ-Z1+1.,'poly',t,skip='k',dens=.5); r.letters(O.at(0,34.3,PZ+.55),'UPTOWN  MUSEUM','Oswald:bold',2.6,.2,'poly','3a342a',dens=1.); r.block(O.at(0,38.4,(Z1+PZ)/2+.4),97,1.2,PZ-Z1+2.6,'poly',t,skip='',dens=.45)
    r.add(np.array([[(-47,39.,PZ-.4),(47,39.,PZ-.4)],[(0,52.,PZ-.4),(0,52.,PZ-.4)]]),'poly',c,out=(0,0,900),tex=LIM,dens=.6)
    for s in(-1,1): r.add(np.array([[(s*48.6,38.8,PZ+1.),(s*48.6,38.8,Z1-6)],[(0,53.2,PZ+1.),(0,53.2,Z1-6)]]),'poly','8f8a7c',out=(s*300,900,0),dens=.3); ln=math.hypot(48.6,14.4); r.block(Frame((s*24.3,45.7,PZ+.2),RZ(-s*math.atan2(14.4,48.6))),ln,1.2,2.4,'poly',t,dens=.4)
    r.lathe(Frame((0,44.6,PZ-.3)),[(4.2,0),(4.2,.5),(3.4,.7),(0,.7)],'poly','b58a3c',n=24,dens=.8)
    B.box(-47,47,Z1,PZ,33,39); B.gable(-48,48,Z1-6,PZ+1,38.6,14.4,'z'); B.box(-46,46,Z1,PZ+1,0,3.4); [B.box((i-3.5)*11.6-2.4,(i-3.5)*11.6+2.4,PZ-5.4,PZ-.6,3.4,33,False) for i in range(8)]
    # walls of the doorway, banners, lamps
    for s in(-1,1): r.block(O.at(s*8.6,10.2,Z1+.3),1.2,20.4,1.,'poly',t,skip='kb',dens=.5); r.flat(Frame((s*8.,10.,Z1-1.),RY(-s*pi/2)),2.,20.,'poly',t,dens=.4); BN=[('8c2f2a','ART'),('1f3f5a','LIGHT')][(s+1)//2]; F=O.at(s*64,0,Z1+1.6); r.block(F.at(0,21,0),13,25,.3,'poly',BN[0],dens=.6); r.letters(F.at(0,25,.2),BN[1],'Oswald:bold',4.,.1,'poly','f4ecd8',dens=1.); r.letters(F.at(0,14,.2),'NOW OPEN','Oswald:bold',1.5,.1,'poly','f4ecd8',dens=1.); [r.bulb((s*26,30,PZ-10),'ffe0b0',46,1.5,night=True)]
    r.block(O.at(0,20.8,Z1+.4),19.,1.6,1.2,'poly',t,skip='k',dens=.5); r.flat(Frame((0,20.,Z1-1.),RX(pi/2)),16,2.,'poly',t,dens=.4)
    # solids of the shell
    r.solid(O.at(-60,H/2,Z1-1),104,H,2); r.solid(O.at(60,H/2,Z1-1),104,H,2); r.solid(O.at(0,(H+20)/2,Z1-1),16,H-20,2); r.solid(O.at(-58.5,H/2,Z0+1),107,H,2); r.solid(O.at(58.5,H/2,Z0+1),107,H,2); r.solid(O.at(0,(H+11)/2,Z0+1),10,H-11,2); [r.solid(O.at(s*(X-1),H/2,(Z0+Z1)/2),2,H,Z1-Z0) for s in(-1,1)]; r.solid(O.at(0,H+.5,(Z0+Z1)/2),2*X,1,Z1-Z0)
    beds(r,-108,-52,Z1+4,3); beds(r,52,108,Z1+4,5); r.bulb((-52,10,PZ+10),'ffe0b0',34,1.2,night=True); r.bulb((52,10,PZ+10),'ffe0b0',34,1.2,night=True); end(r,[((-150,46,170),(0,20,0),52),((20,7,125),(0,24,40),66),((150,90,-150),(0,14,0),52),((130,150,150),(0,10,0),50)],B,5.5,3); return r
# the halls. floor at 3.4 (the height of the portico)
FY=3.4; HH=34.
WALLS=[ # inner walls: along ('x' at z, 'z' at x), from, to, doors [(middle, width, height)]
    ('z',-35,-60,42,[(20,11,13),(-40,10,12)]),('z',35,-60,42,[(20,11,13)]),('x',-15,-34,34,[]),('x',-10,-110,-36,[(-90,11,12)]),('x',-10,36,110,[(90,11,12)])]
def museum_in():
    r=Room('up_museum_in',eye=(0,FY+6,20)); B=Far(); X,Z0,Z1=GX-2,GZ0+2,GZ1-2; T=1.6
    rooms=dict(lobby=(-34.2,34.2,-14.2,Z1,'ece6da',MA2,HH),westA=(-X,-35.8,-9.2,Z1,'8a3b34',PAR,24),westB=(-X,-35.8,Z0,-10.8,'2f4a44',PAR,24),north=(-34.2,34.2,Z0,-15.8,'26324a',MA2,24),eastA=(35.8,X,-9.2,Z1,'e4ddcf',PAR,24),eastB=(35.8,X,Z0,-10.8,'c9b48a',PAR,24))
    for nm,(x0,x1,z0,z1,col,fl,h) in rooms.items():
        cx,cz=(x0+x1)/2,(z0+z1)/2; r.flat(UP(O.at(cx,FY+.02,cz)),x1-x0,z1-z0,'poly','c9a274' if fl==PAR else '7b8496' if nm=='north' else 'ffffff',tex=fl,dens=.75); r.flat(Frame((cx,FY+h,cz),RX(pi/2)),x1-x0,z1-z0,'poly','f1ede4',dens=.3)
        for F,w in((Frame((cx,FY,z0)),x1-x0),(Frame((cx,FY,z1),RY(pi)),x1-x0),(Frame((x0,FY,cz),RY(pi/2)),z1-z0),(Frame((x1,FY,cz),RY(-pi/2)),z1-z0)):
            D=[] # doors on this side, in the coordinates of the wall
            for ax,at,a,b,ds in WALLS:
                for m,wd,hd in ds:
                    p=np.array([at,0,m]) if ax=='z' else np.array([m,0,at]); l=F.R.T@(p-F.p)
                    if abs(l[2])<1.7 and abs(l[0])<w/2 and (abs(F.R[2,0])>.5)==(ax=='z'): D.append((l[0],wd,hd))
            if nm=='lobby' and F.p[2]>Z1-.1: D.append((0,16,16.6))
            if nm=='north' and F.p[2]<Z0+.1: D.append((0,10,7.6))
            xs=[-w/2]+[v for m,wd,_ in sorted(D) for v in(m-wd/2,m+wd/2)]+[w/2]
            for i in range(0,len(xs),2):
                a,b=xs[i],xs[i+1]; r.flat(F.at((a+b)/2,h/2,0),b-a,h,'poly',col,tex='ph:Plaster001:9:0:.06',dens=.55); r.block(F.at((a+b)/2,.7,.12),b-a,1.4,.24,'poly','efe9dc' if nm!='north' else '4a3a24',skip='kb',dens=.5)
            for m,wd,hd in D: r.flat(F.at(m,(h+hd)/2,0),wd,h-hd,'poly',col,tex='ph:Plaster001:9:0:.06',dens=.5); [r.block(F.at(m+s*(wd/2+.5),hd/2,.2),1.,hd,.5,'poly','efe9dc',skip='kb',dens=.5) for s in(-1,1)]; r.block(F.at(m,hd+.6,.25),wd+2.4,1.2,.7,'poly','efe9dc',skip='k',dens=.5)
            r.block(F.at(0,h-1.,.4),w,1.2,.9,'poly','efe9dc',skip='k',dens=.35)
    for ax,at,a,b,ds in WALLS: # the thickness of the walls in the doorways, and the solids
        xs=[a]+[v for m,wd,_ in sorted(ds) for v in(m-wd/2,m+wd/2)]+[b]; H_=MH-FY
        for i in range(0,len(xs),2): m,L=(xs[i]+xs[i+1])/2,xs[i+1]-xs[i]; r.solid(O.at(at,FY+H_/2,m) if ax=='z' else O.at(m,FY+H_/2,at),T if ax=='z' else L,H_,L if ax=='z' else T)
        for m,wd,hd in ds:
            G=Frame((at,FY,m),RY(pi/2)) if ax=='z' else Frame((m,FY,at)); r.solid(G.at(0,(hd+H_)/2,0),wd,H_-hd,T); [r.flat(Frame(G([s*wd/2,hd/2,0]),G.R@RY(-s*pi/2)),T,hd,'poly','efe9dc',dens=.5) for s in(-1,1)]; r.flat(Frame(G([0,hd,0]),G.R@RX(pi/2)),wd,T,'poly','efe9dc',dens=.4); r.flat(UP(G.at(0,.03,0)),wd,T,'poly','c9bea6',dens=.4)
    r.solid(O.at(0,FY/2,(Z0+Z1)/2),2*X,FY,Z1-Z0+3.8); r.flat(UP(O.at(0,FY+.03,Z1+1)),16,2.2,'poly','c9bea6',dens=.4); r.flat(UP(O.at(0,FY+.03,Z0-1)),10,2.2,'poly','c9bea6',dens=.4)
    # ---- the lobby: columns, a round bench, a desk, a banner, a great vase
    for x in(-24,24):
        for z in(-4,12,28): r.block(O.at(x,FY+.6,z),4.6,1.2,4.6,'poly','efe9dc',skip='b',dens=.5); r.lathe(UPZ(O.at(x,FY+1.2,z)),[(1.8,0),(1.5,.5),(1.45,12),(1.25,24.5),(1.9,25.6)],'poly','e3d9c4',n=16,crease=40,tex=MAR,dens=.6); r.block(O.at(x,FY+27.6,z),4.4,1.6,4.4,'poly','efe9dc',dens=.4); r.solid(O.at(x,FY+14,z),3.4,28,3.4)
    r.lathe(UPZ(O.at(0,FY,14)),[(7.,0),(7.,1.6),(6.8,2.),(4.4,2.),(4.4,1.4),(0,1.4)],'poly','7a2f2a',n=28,crease=30,dens=.8); r.solid(O.at(0,FY+1,14),10,2,10); r.lathe(UPZ(O.at(0,FY+1.4,14)),[(1.6,0),(1.8,.4),(1.,1.),(2.6,3.4),(3.1,5.6),(2.2,7.6),(1.5,8.4),(2.1,9.2),(1.7,9.1),(0,8.6)],'poly','2f5a78',n=26,crease=40,tex=lambda X_,Y_,k,p,q_:np.where((np.abs(np.sin(X_*pi*12)*.05+Y_-.5)<.05)[...,None],hexc('e8d9a8'),hexc('24506e'))*(.9+.1*np.sin(Y_*60))[...,None],dens=1.)
    D=O.at(-13,FY,-9,RY(0)); r.box(D.at(0,2.,0),13,4.,3.,.12,'wood','6a4a30',tex=WOD,dens=.8); r.box(D.at(0,4.1,.1),14,.3,3.6,.06,'poly','efe9dc',tex=MAR,dens=.8); r.solid(D.at(0,2,0),13,4,3); r.letters(D.at(0,1.6,1.52),'TICKETS','Oswald:bold',1.1,.06,'poly','d9b45c',dens=1.)
    F=Frame((0,FY+14,-14.1)); frame_(r,F,26,15,2); r.letters(O.at(0,FY+25,-14.),'UPTOWN  MUSEUM','Oswald:bold',2.2,.14,'poly','8a6a34',dens=1.)
    for z in(-6,8,22,36): r.panel(Frame((0,FY+HH-.4,z),RX(pi/2)),40,2.6,'fff6e6',7.)
    # ---- the pictures; the three that can be taken have only their frames here (marks)
    k=0
    def hang(F,w,h): nonlocal_[0]+=1; frame_(r,F,w,h,nonlocal_[0]); r.spot(F([0,9.5,7.]),F([0,-1,0]),'fff1d8',240,30)
    nonlocal_=[10]; yy=FY+8.4
    for x in(-62,-46): hang(Frame((x,yy,Z1-.05),RY(pi)),11,8)
    for x in(-100,-84): hang(Frame((x,yy,Z1-.05),RY(pi)),9,9)
    for x in(-70,-52): hang(Frame((x,yy,-9.15)),12,8)
    for x in(-98,-80,-62): hang(Frame((x,yy,Z0+.05)),11,8.4)
    for x in(-72,-50): hang(Frame((x,yy,-10.85),RY(pi)),10,8)
    for x in(-24,24): hang(Frame((x,yy,Z0+.05)),9,8.4)
    for x in(48,66,84,102): hang(Frame((x,yy,Z1-.05),RY(pi)),11,8)
    for z in(0,18,34): hang(Frame((X-.05,yy,z),RY(-pi/2)),11,8)
    for x in(50,70): hang(Frame((x,yy,-9.15)),12,8)
    for x in(46,64,82,100): hang(Frame((x,yy,Z0+.05)),11,8.4)
    for z in(-48,-28): hang(Frame((X-.05,yy,z),RY(-pi/2)),11,8)
    for x in(48,68): hang(Frame((x,yy,-10.85),RY(pi)),11,8)
    F=Frame((-X+.05,yy+.4,18),RY(pi/2)); frame_(r,F,12,9,0,'d4a84a',True); r.spot(F([0,10,8]),F([0,-1,0]),'fff1d8',420,28); r.mark('a',F([0,0,.12]),pi/2)
    F=Frame((-X+.05,yy+.4,-36),RY(pi/2)); frame_(r,F,13,9.5,0,'d4a84a',True); r.spot(F([0,10,8]),F([0,-1,0]),'fff1d8',420,28); r.mark('b',F([0,0,.12]),pi/2)
    # the stone of the treasury on its pillar
    G=O.at(0,FY,-38); r.lathe(UPZ(G),[(4.6,0),(4.6,.8),(2.2,1.2),(1.7,2.),(1.6,3.8),(2.4,4.3),(2.4,4.6),(0,4.6)],'poly','1c1f26',n=8,crease=20,tex=MAR,dens=.8); r.lathe(UPZ(G.at(0,4.6,0)),[(1.7,0),(1.7,.25),(1.2,.5),(0,.5)],'poly','8c1f2a',n=20,dens=.9); r.solid(G.at(0,2.4,0),4.4,4.8,4.4); r.spot(G([0,20,0]),G([0,4,0]),'eaf2ff',900,16); [r.spot(G([s*12,19,8]),G([0,4,0]),'dfe8ff',300,20) for s in(-1,1)]; r.mark('c',G([0,6.2,0]))
    [(r.lathe(UPZ(G.at(9*math.cos(a),0,9*math.sin(a))),[(.8,0),(.8,.2),(.16,.4),(.14,3.4),(.34,3.6),(0,3.9)],'steel','c9a052',n=10,dens=.6)) for a in np.arange(8)*pi/4+pi/8]
    # ---- benches, pedestals with vases and heads of stone, the light of the halls
    for x,z,a in((-73,18,0),(-73,-34,0),(73,18,0),(73,-34,0)): r.box(O.at(x,FY+1.7,z,RY(a)),14,.8,4,.2,'poly','2c2a28',dens=.7); [r.block(O.at(x+s*5.6,FY+.7,z),.6,1.4,3.4,'steel','8a8f92',dens=.4) for s in(-1,1)]; r.solid(O.at(x,FY+1,z),14,2.1,4)
    for x,z,kc in((52,2,'a85a3a'),(92,2,'3f6b5a'),(52,-52,'4a5f8a'),(98,-20,'b58a3c'),(-52,-52,'8a6a9a'),(28,-22,'c9bea6'),(-28,-22,'c9bea6')):
        G=O.at(x,FY,z); r.block(G.at(0,2.1,0),3.2,4.2,3.2,'poly','efe9dc',skip='b',dens=.6); r.solid(G.at(0,3.4,0),3.2,6.8,3.2); s_=.9; r.lathe(UPZ(G.at(0,4.2,0)),[(.7*s_,0),(.8*s_,.2),(.45*s_,.5),(1.3*s_,1.9),(1.45*s_,2.8),(1.*s_,3.7),(.6*s_,4.1),(.95*s_,4.6),(.7*s_,4.5),(0,4.3)],'poly',kc,n=20,crease=40,dens=1.); r.spot(G([0,18,3]),G([0,4,0]),'fff1d8',200,18)
    for x0,x1,z0,z1,p in((-X,-36,-9,Z1,3.4),(-X,-36,Z0,-11,2.4),(36,X,-9,Z1,5.),(36,X,Z0,-11,5.),(-34,34,Z0,-16,1.4)):
        for f in(.27,.73): r.panel(Frame(((x0+x1)/2,FY+23.6,z0+(z1-z0)*f),RX(pi/2)),(x1-x0)*.72,1.6,'fff3e0',p)
    [r.bulb(p,'fff0d8',44,.9) for p in((0,FY+18,16),(-73,FY+14,18),(73,FY+14,18),(-73,FY+14,-34),(73,FY+14,-34))]; r.bulb((0,FY+14,-38),'dfe8ff',34,1.1)
    B.box(-1,1,-1,1,1,2); end(r,[((0,FY+6,38),(0,FY+9,-14),70),((-42,FY+6,36),(-105,FY+7,4),70),((-100,FY+6.5,-16),(-40,FY+5,-52),70),((-26,FY+7,-22),(8,FY+4,-46),70),((44,FY+6,36),(104,FY+7,4),70),((0,FY+7,-54),(0,FY+5,-20),66)],B,6. if not FAST_ else 3.,4); return r
def gem(): # the STAR OF THE HUDSON: a cut stone, two studs across
    r=Room('up_gem',eye=(0,3,8)); B=Far(); th=8; cut=[(0,-1.25),(1.45,.25),(1.45,.4),(.95,.85),(0,.85)]
    for i in range(th):
        for j in range(len(cut)-1):
            a0,a1=(i*2*pi/th,(i+1)*2*pi/th); (ra,ya),(rb,yb)=cut[j],cut[j+1]; v=lambda R_,y,a:(R_*math.cos(a),y,R_*math.sin(a)); m=(a0+a1)/2; k=.62+.5*((i*5+j*3)%7)/6; col='%02x%02x%02x'%tuple(int(min(255,c*k*1.25)) for c in (150,196,235)); r.add(np.array([[v(ra,ya,a0),v(ra,ya,a1)],[v(rb,yb,a0),v(rb,yb,a1)]]),'poly',col,out=(90*math.cos(m),900*(yb-.1) if j>1 else -40,90*math.sin(m)),dens=6.)
    B.box(-1,1,-1,1,-1,1); end(r,[((3,2,4),(0,0,0),50),((0,5,3),(0,0,0),50)],B,30.,1); return r
ALLU=dict(gem=gem,town_a=town_a,town_b=town_b,town_r=town_r,town_s=town_s,museum=museum,museum_in=museum_in)
def together(names,out): # names: file names in out/ without _far
    M,P=[],{}
    for i,n in enumerate(names):
        z=np.load(f'{OUT}{n}_far.npz'); M.append((f'F{i+1:02d}',z['v']+np.array([200.*(i+1),0,0]),z['f'],z['n'],z['t'],i)); P[i]=z['page']
        if len(z['lf']): M.append((f'L{i+1:02d}',z['lv']+np.array([200.*(i+1),0,0]),z['lf'],z['ln'],np.zeros((len(z['lv']),2)),None))
    K3.write(out,M,P,q=86); print('together',len(M),os.path.getsize(out)//1024,'KB')
if __name__=='__main__':
    if TODO_ and TODO_[0]=='together': together(TODO_[2:],TODO_[1])
    else: [ALLU[n]() for n in TODO_]
