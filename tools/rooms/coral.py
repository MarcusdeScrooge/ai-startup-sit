"""CORAL BAY (R106): the hotels of OCEAN DRIVE, things of the beach, the marina. Even sky, front to +z, y=0 is the pavement.
python3 coral.py pelican|flamingo|seabreeze|guard|tiki|shade|ski|yacht|buoy|cabana [--quick]"""
import sys; quick='--quick' in sys.argv; WHAT=[a for a in sys.argv[1:] if not a.startswith('-')]; sys.argv=['x']+(['--quick'] if quick else [])
sys.path[:0]=['/home/claude/rooms','/home/claude/ai-startup-sit/tools/cars','/home/claude/tools','/home/claude/ai-startup-sit/tools/guns']
from houses import *
PLS='ph:Plaster001:9:0:.10'; TER='ph:Terrazzo018:6:0:.35'; plain=lambda x:np.clip(np.maximum(x,0)**(1/2.2),0,1); O=Frame()
def done(r,cam,dens=12,pages=6,rays=110,tris=None):
    r.sky=(1.08,1.09,1.13); r.bake(dens=7 if quick else dens,pages=3 if quick else pages,rays=36 if quick else rays,bounces=1 if quick else 2,expo=1.08,tone=plain); r.out(); v=[r.view(a,b,f,960,540) for a,b,f in cam]
    while len(v)%2: v.append(np.zeros_like(v[0]))
    cv2.imwrite(f'/home/claude/rooms/out/{r.name}.png',np.vstack([np.hstack(v[i:i+2]) for i in range(0,len(v),2)])[...,::-1])
def glasspic(seed,w=300,h=200,night=.35): # the sky, a palm and curtains in a window
    q=np.random.default_rng(seed); y=np.linspace(0,1,h)[:,None,None]; im=np.ones((h,w,3))*(hexc('8fc3d6')*(1-y)+hexc('3f6f86')*y)
    for _ in range(3): x=int(q.integers(0,w)); cv2.line(im,(x,h),(x+int(q.integers(-14,14)),int(h*.45)),tuple(float(c) for c in hexc('2f4a44')),3,cv2.LINE_AA); [cv2.line(im,(x,int(h*.45)),(int(x+46*math.cos(a)),int(h*.45+30*math.sin(a)+10)),tuple(float(c) for c in hexc('35584c')),3,cv2.LINE_AA) for a in np.linspace(-3.4,.3,7)]
    cw=int(w*q.uniform(.12,.3)); im[:,:cw]=hexc('f1ebdd')*(.86+.1*np.sin(np.arange(cw)*.6))[None,:,None]; im[:,w-cw:]=hexc('f1ebdd')*(.86+.1*np.sin(np.arange(cw)*.6))[None,:,None]
    return np.clip(im,0,1)
def window(r,F,w,h,seed,fr='f7f4ec',nx=2,ny=1,em=.10,d=.42):
    r.flat(F.at(0,0,-d+.02),w,h,'poly','ffffff',tex=image(glasspic(seed)),dens=1.); r.P[-1]['emt']=em
    for s in (-1,1): r.flat(Frame(F([s*w/2,0,-d/2]),(F.R@RY(-s*pi/2))),d,h,'poly','d9d4c8',dens=.4)
    r.flat(Frame(F([0,h/2,-d/2]),F.R@RX(pi/2)),w,d,'poly','cfcabe',dens=.4); r.flat(Frame(F([0,-h/2,-d/2]),F.R@RX(-pi/2)),w,d,'poly','e6e1d5',dens=.4)
    for i in range(nx+1): r.block(F.at(-w/2+w*i/nx,0,-d+.12),.22,h,.2,'poly',fr,skip='kbt',dens=.5)
    for i in range(ny+1): r.block(F.at(0,-h/2+h*i/ny,-d+.12),w,.22,.2,'poly',fr,skip='klr',dens=.5)
def curve(r,c,R,a0,a1,y0,y1,col,tex=PLS,n=10,d=.7,mat='poly',**k): # a round wall
    t=np.linspace(a0,a1,n+1); r.add(np.array([np.stack([c[0]+R*np.sin(t),0*t+y0,c[1]+R*np.cos(t)],1),np.stack([c[0]+R*np.sin(t),0*t+y1,c[1]+R*np.cos(t)],1)]),mat,col,out=(c[0]+9*R*math.sin((a0+a1)/2),(y0+y1)/2,c[1]+9*R*math.cos((a0+a1)/2)),crease=70,tex=tex,dens=d,**k)
def ledge(r,x0,x1,z,D,R,y,out,th,col): # an eyebrow that runs along the front and round both corners
    for a,b,c in ((x0+R,x1-R,0),): r.block(O.at((a+b)/2,y,z+out/2),b-a,th,out,'poly',col,skip='kr l',dens=.45)
    for s,cx in ((-1,x0+R),(1,x1-R)):
        t=np.linspace(0,s*pi/2,9); P0=np.stack([cx+(R+out)*np.sin(t),0*t,z-R+(R+out)*np.cos(t)],1); Q0=np.stack([cx+R*np.sin(t),0*t,z-R+R*np.cos(t)],1); up=np.array([0,1.,0])*th/2; yy=np.array([0,y,0.])
        r.add(np.array([P0+yy-up,P0+yy+up]),'poly',col,out=(cx+s*200,y,z+200),dens=.45); r.add(np.array([Q0+yy+up,P0+yy+up]),'poly',col,out=(cx,y+900,z),dens=.35); r.add(np.array([Q0+yy-up,P0+yy-up]),'poly',col,out=(cx,y-900,z),dens=.35)
        S=Frame((cx+s*(R+out/2),y,z-R-(D-R)/2),RY(s*pi/2)); r.block(S,D-R,th,out,'poly',col,skip='k',dens=.35)
def deco(name,sign,w,D,n,A,B,Cc,seed,neon,awn,vertical=True): # n storeys above a high ground floor. A wall, B bands, Cc accents
    r=Room('deco_'+name,eye=(0,20,120)); q=np.random.default_rng(seed); G0,FH,R=15.,11.5,8.; H=G0+n*FH; z=D/2; x0,x1=-w/2,w/2
    r.block(O.at(0,.25,2),w+4,.5,D+12,'poly','cfc6b6',tex=TER,skip='b',dens=.6)
    # the body: flat front, round corners, plain sides and back
    r.flat(O.at(0,(H+.5)/2,z),w-2*R,H+.5,'poly',A,tex=PLS,dens=.55)
    for s,cx in ((-1,x0+R),(1,x1-R)): curve(r,(cx,z-R),R,0,s*pi/2,.5,H+.5,A)
    for s in (-1,1): r.flat(Frame((s*w/2,(H+.5)/2,-R/2),RY(s*pi/2)),D-R,H+.5,'poly',A,tex=PLS,dens=.4)
    r.flat(Frame((0,(H+.5)/2,-z),RY(pi)),w,H+.5,'poly',A,tex=PLS,dens=.35); r.flat(UP(O.at(0,H+.5,-R/2)),w,D-R,'poly','b9b2a4',dens=.3); r.flat(UP(O.at(0,H+.5,z-R/2)),w-2*R,R,'poly','b9b2a4',dens=.3)
    # storeys: a band of colour under the windows, an eyebrow over them
    for k in range(n):
        y=G0+k*FH; ledge(r,x0,x1,z,D,R,y+9.9,2.0,.55,'fbf8f0'); ledge(r,x0,x1,z,D,R,y+1.1,.35,1.7,B)
        for i,x in enumerate(np.linspace(-w/2+R+5.2,w/2-R-5.2,3 if w<60 else 4)):
            if vertical and abs(x)<4.5 and (3 if w<60 else 4)%2: continue
            window(r,O.at(x,y+5.7,z+.44),7.6,6.2,seed*31+k*7+i,nx=3)
        for s in (-1,1): # corner windows wrap round
            t=np.linspace(s*.35,s*1.22,7); cx=x0+R if s<0 else x1-R; P=lambda rr,yy:np.stack([cx+rr*np.sin(t),0*t+yy,z-R+rr*np.cos(t)],1); r.add(np.array([P(R+.06,y+2.6),P(R+.06,y+8.8)]),'poly','ffffff',out=(cx+s*200,y,z+200),tex=image(glasspic(seed+k*3+s)),dens=1.); r.P[-1]['emt']=.10; [r.tube(np.array([P(R+.1,y+2.6)[j],P(R+.1,y+8.8)[j]]),.12,'poly','f7f4ec',n=6,dens=.4) for j in (0,3,6)]
            Sd=Frame((s*(w/2+.44),y+5.7,-6),RY(s*pi/2)); window(r,Sd,6.6,5.6,seed*17+k+s,nx=2)
    # the tower with the name
    if vertical:
        T=O.at(0,0,z); r.box(T.at(0,G0+n*FH/2+4,1.1),8.6,n*FH+14,2.6,.5,'poly',B,tex=PLS,skip='b',dens=.6); [r.box(T.at(sx*2.9,G0+n*FH/2+5,2.6),.8,n*FH+18,1.1,.2,'poly','fbf8f0',skip='b',dens=.5) for sx in (-1,1)]; r.box(T.at(0,H+13.2,1.6),6.2,3.,3.6,.4,'poly',Cc,dens=.6); r.lathe(UPZ(T.at(0,H+14.7,1.6)),[(.35,0),(.3,4),(.7,4.2),(.7,5),(0,5.4)],'poly','fbf8f0',n=14,dens=.5)
        L=(n*FH+8)/len(sign)
        for i,c in enumerate(sign): r.letters(T.at(0,H+7.4-(i+.5)*L,2.45),c,'Oswald:bold',min(L*.74,4.6),.3,'poly','fff8ea',side=('poly',Cc),dens=.9)
        for sx in (-1,1): r.neon.append(dict(p=[round(sx*4.0,3),round(G0+n*FH/2+5,3),round(z+2.45,3)],r=np.eye(3).ravel().tolist(),s=[.16,n*FH+14,.16],c=neon))
    # parapet in steps
    r.box(O.at(0,H+1.4,z-.6),w*.62,2.8,2.2,.2,'poly',A,skip='b',dens=.45); r.box(O.at(0,H+3.,z-.5),w*.4,2.,2.4,.2,'poly',B,skip='b',dens=.45); [r.block(O.at(s*w*.24,H+1.6,z+.55),.5,3.2,.3,'poly','fbf8f0',dens=.4) for s in (-1,1)]
    for x,zz in ((-w*.24,-6),(w*.22,-10)): r.box(O.at(x,H+2.4,zz),7,3.8,6,.2,'steel','a9aeb2',dens=.35)
    # the ground floor: shop glass with warm light behind, a door between two round columns, an awning
    gw=(w-2*R-13)/2
    for s in (-1,1):
        Fg=O.at(s*(6.5+gw/2),6.2,z+.1); im=lit(seed+s+5,480,240); r.flat(Fg,gw-1,8.6,'poly','ffffff',tex=image(im),dens=1.3); r.P[-1]['emt']=.42; [r.block(Fg.at(x,0,.2),.35,9.2,.5,'poly','fbf8f0',skip='k',dens=.5) for x in np.linspace(-(gw-1)/2,(gw-1)/2,4)]; r.block(Fg.at(0,-4.9,.35),gw-.6,1.4,.8,'poly',B,skip='k',dens=.5)
        aw=np.array([[[Fg([x,5.4,.3]),Fg([x,3.7,5.2])] for x in np.linspace(-(gw)/2,gw/2,2)]])[0]; stripes=lambda X,Y,c,ww,hh:np.where(((np.floor(X*gw/1.5)%2)[...,None])>0,np.array(hexc(awn)),np.array(hexc('fbf8f0')))
        r.add(np.array([aw[:,0],aw[:,1]]),'poly',awn,out=Fg([0,99,60]),tex=stripes,dens=.8); r.add(np.array([aw[:,0]-[0,.06,0],aw[:,1]-[0,.06,0]]),'poly','d9d2c4',out=Fg([0,-99,-60]),dens=.5); r.add(np.array([aw[:,1],aw[:,1]-[0,1.,0]]),'poly',awn,out=Fg([0,0,99]),tex=stripes,dens=.8); r.add(np.array([aw[:,1]-[0,0,.05],aw[:,1]-[0,1.,.05]]),'poly','d9d2c4',out=Fg([0,0,-99]),dens=.4)
    DR=O.at(0,0,z+.05); im=lit(seed+50,300,300); r.flat(DR.at(0,5.6,0),9.6,10.2,'poly','ffffff',tex=image(im),dens=1.3); r.P[-1]['emt']=.5; [r.block(DR.at(x,5.6,.2),.3,10.2,.4,'steel','c9a24a',skip='k',dens=.7) for x in (-4.8,-1.8,1.8,4.8)]; r.block(DR.at(0,10.9,.2),10,.4,.4,'steel','c9a24a',dens=.6); [r.tube(np.array([DR([x,4.4,.5]),DR([x,6.6,.5])]),.12,'steel','c9a24a',n=8) for x in (-1.2,1.2)]
    [r.lathe(UPZ(O.at(s*7.4,.5,z+3.4)),[(1.35,0),(1.35,.5),(1.05,.7),(1.05,11.2),(1.4,11.6),(1.4,12)],'poly','fbf8f0',n=20,dens=.7) for s in (-1,1)]
    r.box(O.at(0,12.9,z+3.2),20,1.,8.,.4,'poly','fbf8f0',dens=.6); r.block(O.at(0,12.9,z+7.3),17,.5,.2,'poly',Cc,skip='k',dens=.6); r.letters(O.at(0,13.6,z+6.6),sign,'Oswald:bold',2.2,.4,'poly','fff8ea',side=('poly',Cc),dens=1.); r.neon.append(dict(p=[0,12.28,round(z+7.0,3)],r=np.eye(3).ravel().tolist(),s=[18,.14,.14],c=neon))
    r.panel(DN(O.at(0,12.3,z+3.2)),14,4,'ffe6bd',2.,show=False); r.bulb((0,10.5,z+5),'ffdfae',24,1.1,night=True); r.bulb((-w*.3,9,z+7),'ffd8a0',22,.9,night=True); r.bulb((w*.3,9,z+7),'ffd8a0',22,.9,night=True)
    if vertical: r.bulb((0,H-6,z+7),neon,26,1.,night=True)
    # planters and little tables under the awnings
    for s in (-1,1):
        P=O.at(s*(6.5+gw+1.5),.5,z+6.2); r.box(P.at(0,1.,0),4.4,2.,2.4,.2,'poly','fbf8f0',dens=.7); [bush(r,P([x,2.2,0]),1.1,'4f7a4a',int(seed+x*3)) for x in (-1.3,0,1.3)]
        for i in range(2): TT=O.at(s*(9+i*6.2),.5,z+4.2); r.lathe(UPZ(TT),[(.9,0),(.9,.14),(.12,.3),(.12,2.4),(1.35,2.5),(1.35,2.66),(0,2.66)],'poly','f4f1e8',n=18,dens=.7); [(r.lathe(UPZ(TT.at(1.9*math.cos(a),0,1.9*math.sin(a))),[(.5,1.4),(.62,1.5),(.62,1.66),(0,1.7)],'poly',Cc,n=14,dens=.6),[r.tube(np.array([TT([1.9*math.cos(a)+.4*math.cos(b),0,1.9*math.sin(a)+.4*math.sin(b)]),TT([1.9*math.cos(a)+.3*math.cos(b),1.5,1.9*math.sin(a)+.3*math.sin(b)])]),.05,'steel','8a8f94',n=5,dens=.4) for b in (0,2.1,4.2)]) for a in (.4,2.6)]
    r.solid(O.at(0,(H+6)/2,0),w,H+6,D+.4); r.solid(O.at(0,.2,2),w+4,.6,D+12); r.mark('door',(0,4.4,z+1.2)); r.mark('sign',(-w*.32,.6,z+9)); r.mark('gate',(w/2-9,.6,z),0)
    done(r,[((-54,26,110),(0,28,0),62),((30,9,62),(0,14,z),70),((0,7,50),(0,9,z),70),((70,40,60),(0,30,0),62)]); return r
if 'pelican' in WHAT: deco('pelican','PELICAN',66,46,4,'bfe3d6','f4a08c','2f8f9a',3,'ff7fb0','ef7f72')
if 'pelican' in WHAT: # the top floor is hollow: PELICAN SUITE lies there
    import json; p_='/home/claude/rooms/out/deco_pelican.json'; d_=json.load(open(p_)); I_=[1,0,0,0,1,0,0,0,1]; d_['solids']=[dict(p=p,r=I_,s=s_) for p,s_ in (([0,22.6,0],[66,45.2,46.4]),([0,.2,2],[70,.6,58]),([0,53.6,-17.4],[66,16.4,11.6]),([-28.4,53.6,5.8],[9.2,16.4,34.8]),([28.4,53.6,5.8],[9.2,16.4,34.8]))]; json.dump(d_,open(p_,'w'))
if 'flamingo' in WHAT: deco('flamingo','FLAMINGO',56,42,3,'f7c3c4','fbf0e2','d94f7c',7,'ff5fa2','d94f7c')
if 'seabreeze' in WHAT: deco('seabreeze','SEABREEZE',60,42,3,'fbe6b2','8fc7d2','2f7f9a',11,'5fe0ff','3f8fae',vertical=False)
if 'coralie' in WHAT: deco('coralie','CORALIE',58,42,3,'c3def2','fdf6ea','ef7f72',17,'ffb27f','ef7f72')
if 'palmetto' in WHAT: deco('palmetto','PALMETTO',64,44,4,'f7d6a8','fff4e2','2f9a7a',23,'7fffc0','2f9a7a')
if 'moonlight' in WHAT: deco('moonlight','MOONLIGHT',54,42,3,'d3c4ec','fbf6ff','6a4fb0',31,'b08aff','6a4fb0',vertical=False)
# ------------------------------------------------------------------------------------------------ things of the beach and the marina
def plank(r,F,L,w,col='c9a77c',t=.3,**k): r.box(F,L,t,w,.05,'wood',col,tex='ph:Planks037A:5:0:.3',dens=.8,**k)
def guard(): # the tower of the lifeguards on its legs, a ramp to the sand
    r=Room('bay_guard',eye=(0,8,40)); col,wh,co='ef7f72','fbf6ea','2f8f9a'
    for x in (-5,5):
        for z in (-4.4,4.4): r.box(O.at(x,2.6,z),.7,7.4,.7,.06,'wood',wh,dens=.8)
    [r.tube(np.array([O([-5,0,z]),O([5,5.6,z])]),.16,'wood',wh,n=6,dens=.5) for z in (-4.4,4.4)]
    plank(r,O.at(0,6.2,0),14,12.4,'d9bf98',.5); r.solid(O.at(0,6.,0),14,.8,12.4)
    for i in range(9): plank(r,Frame((0,6.1-i*.72,6.7+i*1.5),RX(.445)),4.4,1.5,'d9bf98',.24)
    r.solid(Frame((0,2.9,12.9),RX(.445)),4.4,.5,14.6)
    C_=O.at(0,10.6,-1.2); r.box(C_,9.4,8.4,8.2,.1,'poly',col,tex=boards_(col),dens=1.); r.solid(C_,9.4,8.4,8.2)
    r.flat(O.at(0,11.4,2.92),6.4,4.4,'poly','ffffff',tex=image(glasspic(5)),dens=1.2); [r.block(O.at(x,11.4,3.),.3,4.8,.2,'poly',wh,skip='k',dens=.6) for x in (-3.2,0,3.2)]; [r.block(O.at(0,y,3.),6.8,.3,.2,'poly',wh,skip='k',dens=.6) for y in (9.1,13.7)]
    r.box(O.at(0,16.9,3.1),6.4,1.5,.2,.05,'poly',wh,dens=1.); r.letters(O.at(0,16.45,3.22),'СПАСАТЕЛИ','Oswald:bold',.95,.06,'poly',co,dens=1.6)
    for s in (-1,1): r.add(np.array([[[s*6.4,15.6,-7],[s*6.4,15.6,5.6]],[[0,18.4,-7],[0,18.4,5.6]]]),'poly',co,out=(s*30,90,0),tex=boards_(co),dens=.7); r.add(np.array([[[s*6.4,15.3,-7],[s*6.4,15.3,5.6]],[[0,18.1,-7],[0,18.1,5.6]]]),'poly',wh,out=(-s*30,-90,0),dens=.5)
    [r.add(np.array([[[-6.4,15.45,z],[0,18.25,z]],[[6.4,15.45,z],[0,18.25,z]]]),'poly',col,out=(0,16,z*99),dens=.6) for z in (-5.3,2.9)]
    for x in (-6.7,6.7): [r.tube(np.array([O([x,6.4,z]),O([x,9.4,z])]),.1,'wood',wh,n=6,dens=.5) for z in (-6,-2,2,6)]; r.tube(np.array([O([x,9.4,-6]),O([x,9.4,6])]),.13,'wood',wh,n=6,dens=.5)
    r.lathe(Frame(O([4.9,9.6,3.3]),RY(.0)),[(.9,-.18),(1.25,0),(.9,.18),(.62,0),(.9,-.18)],'poly','e2453a',n=22,dens=1.1); r.tube(np.array([O([-5.4,14.6,4.2]),O([-5.4,24,4.2])]),.14,'steel','dfe4e8',n=7); r.add(np.array([[O([-5.4,23.8,4.2]),O([-1.2,23.2,4.6])],[O([-5.4,21.2,4.2]),O([-1.4,20.8,4.4])]]),'poly','f2b233',out=(0,22,60),both=True,dens=.8) if False else r.block(O.at(-3.3,22.4,4.2),4.2,2.6,.06,'poly','f2b233',dens=.8)
    done(r,[((22,10,30),(0,8,0),50),((-26,14,-20),(0,9,0),50)],14,3)
def boards_(col,w=.9):
    c0=hexc(col)
    def t(X,Y,c,ww,hh): x=X*c['W']; k=np.floor(x/w); u=x/w-k; return np.ones((hh,ww,3))*c0*(1+.05*np.modf(np.sin(k*12.9)*437.5)[0])[...,None]*np.where((u<.05)|(u>.95),.72,1.)[...,None]
    return t
def tiki(): # the bar on the sand: thatch, counter, stools
    r=Room('bay_tiki',eye=(0,8,40)); q=np.random.default_rng(3); plank(r,O.at(0,.2,0),22,17,'b98d5c',.5); r.solid(O.at(0,.2,0),22,.5,17)
    for a in np.linspace(0,2*pi,7)[:-1]: r.tube(np.array([O([8.6*math.cos(a),0,6.6*math.sin(a)]),O([8.2*math.cos(a),10.4,6.2*math.sin(a)])]),.34,'wood','8a6238',n=9,tex='ph:Wood067:3:0:.4',dens=.8)
    for k,(R0,R1,y0,y1) in enumerate(((13.2,8.6,9.2,13.0),(10.2,4.8,12.2,16.6),(6.4,.6,15.6,20.6))):
        n=26; t=np.linspace(0,2*pi,n+1); th=lambda X,Y,c,w,h:np.clip(np.ones((h,w,3))*hexc('c9a565')*(.72+.5*nsample(X*90,Y*3,1.,4+k,.6))[...,None],0,1); r.add(np.array([np.stack([R0*np.cos(t),y0+.5*np.sin(t*13),R0*.82*np.sin(t)],1),np.stack([R1*np.cos(t),0*t+y1,R1*.82*np.sin(t)],1)]),'wood','c9a565',out=(0,999,0),tex=th,crease=80,dens=.8); r.add(np.array([np.stack([R0*np.cos(t),y0-.2+.5*np.sin(t*13),R0*.82*np.sin(t)],1),np.stack([R1*np.cos(t),0*t+y1-.3,R1*.82*np.sin(t)],1)]),'wood','6b4f2c',out=(0,-999,0),crease=80,dens=.4)
    for F,L in ((O.at(0,0,4.6),12),(Frame((-6.2,0,0),RY(-pi/2)),8.6),(Frame((6.2,0,0),RY(pi/2)),8.6)): r.box(F.at(0,2.,0),L,3.2,1.1,.05,'wood','a8794a',tex=boards_('a8794a',.55),skip='b',dens=1.); r.box(F.at(0,3.74,.2),L+1.4,.26,2.1,.08,'wood','7a5230',tex='ph:Wood067:4:0:.3',dens=1.1); r.solid(F.at(0,2.,.1),L+.6,3.8,1.9)
    K=O.at(0,0,-4.6); r.box(K.at(0,2.4,0),11,4.4,1.6,.05,'wood','8a6238',tex=boards_('8a6238',.6),dens=.9); r.solid(K.at(0,2.4,0),11,4.6,1.6); [r.block(K.at(0,y,.2),10.6,.16,1.4,'wood','7a5230',dens=.7) for y in (5.6,7.2)]
    for i in range(22): c=['3fa36a','e8b23a','e2604a','3f8fc0','f2ede0'][int(q.integers(5))]; r.lathe(UPZ(K.at(-4.9+(i%11)*.98,5.7 if i<11 else 7.3,.2)),[(.18,0),(.2,.1),(.2,.62),(.08,.86),(.08,1.1),(0,1.1)],'glass' if False else 'poly',c,n=10,dens=.9)
    for i in range(5): S=O.at(-4.8+i*2.4,.45,7.6); r.lathe(UPZ(S),[(.75,2.5),(.85,2.62),(.8,2.8),(0,2.84)],'wood','c98f5a',n=14,dens=.8); [r.tube(np.array([S([.62*math.cos(a),0,.62*math.sin(a)]),S([.4*math.cos(a),2.5,.4*math.sin(a)])]),.08,'wood','7a5230',n=6,dens=.5) for a in (.8,2.4,3.9,5.5)]; r.mark(f'stool{i+1}',S([0,2.9,0]),0)
    SG=O.at(0,11.6,10.9); r.box(SG,9.,2.,.3,.1,'wood','7a5230',tex='ph:Wood067:4:0:.3',dens=1.); r.letters(SG.at(0,-.62,.16),'TIKI','Oswald:bold',1.3,.12,'poly','ffd98a',dens=1.4); r.bulb((0,8.6,2),'ffcf8a',24,1.2,night=True); r.mark('bar',(0,3.4,9.6),0)
    done(r,[((20,9,28),(0,7,0),50),((-4,6,20),(0,6,0),70)],14,4)
def shade(): # an umbrella with two loungers
    r=Room('bay_shade',eye=(0,6,30)); r.tube(np.array([O([0,0,0]),O([0,9.2,0])]),.12,'wood','f2ead8',n=8); n=16; t=np.linspace(0,2*pi,n+1); wedge=lambda X,Y,c,w,h:np.where((np.floor(X*8)%2)[...,None]>0,np.array(hexc('ef7f72')),np.array(hexc('fbf6ea')))
    r.add(np.array([np.stack([5.4*np.cos(t),0*t+7.4,5.4*np.sin(t)],1),np.stack([2.9*np.cos(t),0*t+8.7,2.9*np.sin(t)],1),np.stack([.05*np.cos(t),0*t+9.3,.05*np.sin(t)],1)]),'poly','ef7f72',out=(0,999,0),crease=70,tex=wedge,dens=1.); r.add(np.array([np.stack([5.4*np.cos(t),0*t+7.36,5.4*np.sin(t)],1),np.stack([2.9*np.cos(t),0*t+8.62,2.9*np.sin(t)],1),np.stack([.05*np.cos(t),0*t+9.2,.05*np.sin(t)],1)]),'poly','d9c9ba',out=(0,-999,0),crease=70,dens=.6)
    for s in (-1,1): lounger(r,O.at(s*3.1,-.35,.4,RY(s*.06)),['fbf6ea','8fc7d2'][s>0]); r.mark(f'seat{(s+3)//2}',(s*3.1,1.5,1.),0)
    r.box(O.at(0,.8,2.6),1.1,1.6,1.1,.08,'wood','c98f5a',dens=.9); done(r,[((14,9,18),(0,4,0),50),((-10,6,-16),(0,4,0),50)],14,2)
def ski(): # a jet ski: hull, seat, bars, its nose to -z, water line at y=0
    r=Room('bay_ski',eye=(0,4,20)); Z=np.linspace(-5.2,4.4,19); f=lambda z:np.clip((z+5.2)/9.6,0,1)
    w=np.where(Z<-1.5,1.72*np.sin(np.clip((Z+5.2)/3.7,0,1)*pi/2)**.75,1.72+.06*np.sin((Z+1.5)*.5)); keel=-.95+1.25*np.clip((-2.2-Z)/3.,0,1)**1.8; deck=.62+.55*np.clip((-1.-Z)/4.2,0,1)
    def skin_(P,col,out,**k): r.add(P,'paint' if False else 'poly',col,out=out,crease=55,dens=1.3,**k)
    rows=[]
    for i,z in enumerate(Z): rows.append([[0,keel[i],z],[w[i]*.72,keel[i]*.55,z],[w[i],0.05+.25*(1-f(z)),z],[w[i]*1.04,deck[i]*.62,z],[w[i]*.94,deck[i],z]])
    R_=np.array(rows); skin_(R_[:,:3],'f4f6f8',(40,-60,0)); skin_(R_[:,2:],'ff5a4a',(60,10,0)); L_=R_*[-1,1,1]; skin_(L_[:,:3],'f4f6f8',(-40,-60,0)); skin_(L_[:,2:],'ff5a4a',(-60,10,0))
    top=np.array([[[-w[i]*.94,deck[i],z],[-w[i]*.5,deck[i]+.16,z],[w[i]*.5,deck[i]+.16,z],[w[i]*.94,deck[i],z]] for i,z in enumerate(Z)]); skin_(top,'20262e',(0,90,0)); b=len(Z)-1; r.add(np.array([L_[b],R_[b]]),'poly','20262e',out=(0,0,90),dens=.9)
    # the hood that rises to the bars, the long seat
    h=np.linspace(-4.2,-.6,10); P=[]
    for z in h: k=np.clip((z+4.2)/3.6,0,1); hw=.95*math.sin(min(1,k*1.5+.25)*pi/2); hy=.95+1.25*k**1.2; P.append([[-hw*1.15,.72,z],[-hw,hy*.72+.2,z],[-hw*.5,hy+.05,z],[hw*.5,hy+.05,z],[hw,hy*.72+.2,z],[hw*1.15,.72,z]])
    skin_(np.array(P),'ff5a4a',(0,60,-30)); r.add(np.array([P[-1][:3],P[-1][5:2:-1]]),'poly','20262e',out=(0,0,60),dens=.9); r.add(np.array([P[0][:3],P[0][5:2:-1]]),'poly','ff5a4a',out=(0,0,-60),dens=.9)
    r.box(O.at(0,1.25,2.),1.35,1.1,4.6,.3,'poly','20262e',q=4,dens=1.2); r.box(O.at(0,1.85,2.5),1.25,.42,3.2,.18,'poly','2c333c',q=4,dens=1.2); r.box(O.at(0,2.0,.6),1.2,.5,1.4,.2,'poly','ff5a4a',q=4,dens=1.2)
    r.tube(np.array([O([0,1.9,-.9]),O([0,2.75,-.55])]),.17,'poly','20262e',n=9); r.tube(np.array([O([-1.25,2.86,-.2]),O([-.5,2.84,-.55]),O([.5,2.84,-.55]),O([1.25,2.86,-.2])]),.09,'steel','15181c',n=8); [r.lathe(Frame(O([s*1.25,2.86,-.2]),RY(s*1.1)),[(0,-.4),(.13,-.4),(.13,.4),(0,.4)],'poly','2c333c',n=9) for s in (-1,1)]
    r.pane(O.at(0,2.75,-1.25,RX(-.7)),1.5,.9,.05,'20303c',.45); [r.block(O.at(s*1.42,.78,2.),.62,.12,4.4,'poly','2c333c',dens=1.) for s in (-1,1)]; [r.letters(Frame((s*1.83,.24,1.6),RY(s*pi/2)),'BAY 9','Oswald:bold',.4,.02,'poly','ffffff',dens=1.6) for s in (-1,1)]
    r.lathe(Frame(O([0,-.1,4.4])),[(.42,0),(.42,.35),(.3,.36),(.28,.1),(0,.1)],'steel','30363d',n=16); r.mark('seat',(0,2.4,2.0),0); r.mark('jet',(0,-.1,4.9),0); done(r,[((9,5,-10),(0,.6,0),46),((-8,4,11),(0,.8,0),46)],22,3)
def buoy(): # a gate of the slalom is two of these
    r=Room('bay_buoy',eye=(0,4,20)); r.lathe(UPZ(O),[(0,-1.4),(1.5,-1.2),(2.1,-.3),(2.1,.3),(1.5,.9),(1.0,3.4),(.5,5.6),(.0,6.0)],'poly','ff7a2f',n=22,dens=1.,tex=lambda X,Y,c,w,h:np.where(((Y*7.8)%2.2<1.1)[...,None],np.array(hexc('ff7a2f')),np.array(hexc('fbf6ea')))); r.lathe(UPZ(O.at(0,5.9,0)),[(.34,0),(.34,.5),(0,.7)],'poly','fff2c0',n=12); r.P[-1]['em']=lin(hexc('ffe08a'))*2.; r.tube(np.array([O([0,5.6,0]),O([0,10.4,0])]),.07,'steel','dfe4e8',n=6); r.block(O.at(1.5,9.4,0),3.,1.9,.05,'poly','ffd23a',dens=1.); done(r,[((8,6,14),(0,4,0),46),((-8,5,12),(0,4,0),46)],14,1)
def yacht(): # white, 46 long, two decks; the water line at y=0, bow to -z
    r=Room('bay_yacht',eye=(0,12,80)); Z=np.linspace(-23,21,25); u=np.clip((Z+23)/20.,0,1); W_=6.3*np.sin(u*pi/2)**.72; bow=np.clip((-3.-Z)/20.,0,1); dk=5.2+2.4*bow**1.5; kl=-2.4+1.9*bow**2.2
    rows=np.array([[[0,kl[i],z+1.6*bow[i]],[W_[i]*.62,kl[i]*.45,z+1.2*bow[i]],[W_[i]*.92,1.1,z+.6*bow[i]],[W_[i]*1.02,dk[i]*.6,z],[W_[i],dk[i],z-1.2*bow[i]]] for i,z in enumerate(Z)])
    for s in (1,-1): Q=rows*[s,1,1]; r.add(Q[:,:3],'poly','1f3550',out=(s*60,-90,0),crease=60,dens=.5); r.add(Q[:,2:],'poly','f7f8f8',out=(s*90,20,-10),crease=60,dens=.6)
    dkp=np.array([[[-W_[i],dk[i]-.5,z-1.2*bow[i]],[W_[i],dk[i]-.5,z-1.2*bow[i]]] for i,z in enumerate(Z)]); r.add(dkp,'wood','c9a77c',out=(0,99,0),tex='ph:Planks037A:5:1.57:.3',dens=.7); b=24; r.add(np.array([rows[b]*[-1,1,1],rows[b]]),'poly','f7f8f8',out=(0,0,99),dens=.6)
    def cabin(y,h,z0,z1,wd,rake,col='f7f8f8'):
        P=np.array([[[-wd,y,z0],[wd,y,z0]],[[-wd*.9,y+h,z0+rake],[wd*.9,y+h,z0+rake]]]); r.add(P,'poly','20303c',out=(0,y,z0-99),tex=image(glasspic(9)),dens=.9)
        for s in (-1,1): r.add(np.array([[[s*wd,y,z0],[s*wd,y,z1]],[[s*wd*.9,y+h,z0+rake],[s*wd*.9,y+h,z1]]]),'poly',col,out=(s*99,y,0),dens=.6); r.add(np.array([[[s*(wd*.965+.04),y+h*.32,z0+rake*.5+1.2],[s*(wd*.965+.04),y+h*.32,z1-1.2]],[[s*(wd*.925+.05),y+h*.78,z0+rake*.8+1.2],[s*(wd*.925+.05),y+h*.78,z1-1.2]]]),'poly','1c2a36',out=(s*99,y,0),dens=.6)
        r.add(np.array([[[-wd,y,z1],[wd,y,z1]],[[-wd*.9,y+h,z1],[wd*.9,y+h,z1]]]),'poly','20303c',out=(0,y,z1+99),tex=image(lit(12,300,160)),dens=.9); r.P[-1]['emt']=.3; r.box(O.at(0,y+h+.2,(z0+rake+z1)/2+.6),wd*1.95,.4,z1-z0-rake+2.4,.12,'poly',col,dens=.5)
    cabin(5.,4.6,-9,10,4.7,3.); cabin(10.,3.6,-4,7,3.7,2.4); r.tube(np.array([O([0,13.8,3]),O([0,19,4.4])]),.16,'steel','dfe4e8',n=7); r.lathe(UPZ(O.at(0,16.4,3.6)),[(1.2,0),(1.2,.5),(0,.8)],'poly','f7f8f8',n=14)
    for i in range(0,14): z=Z[i]; [r.tube(np.array([O([s*W_[i]*.94,dk[i]-.4,z-1.2*bow[i]]),O([s*W_[i]*.94,dk[i]+1.9,z-1.2*bow[i]])]),.06,'steel','dfe4e8',n=5,dens=.3) for s in (-1,1)]
    for s in (-1,1): r.tube(np.array([[s*W_[i]*.94,dk[i]+1.9,Z[i]-1.2*bow[i]] for i in range(1,14)]),.07,'steel','dfe4e8',n=5,dens=.3)
    for s in (-1,1): lounger(r,O.at(s*2.6,4.4,15.4),'f3e6cf')
    r.letters(Frame((0,2.4,21.05)),'CORAL QUEEN','Oswald:bold',1.1,.06,'poly','c9a24a',dens=1.2); r.solid(O.at(0,2.2,2),12,6.4,38); r.solid(O.at(0,2.8,-19),6,6.4,8); r.bulb((0,9,13),'ffe0b0',22,1.,night=True); done(r,[((34,16,-34),(0,5,0),50),((-30,14,40),(0,5,0),50)],9,4)
for n_ in WHAT:
    if n_ in ('guard','tiki','shade','ski','buoy','yacht'): globals()[n_]()
