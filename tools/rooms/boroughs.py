"""R155: houses of the boroughs. RIVERDALE: tudor, manor, manor2, stone, stone2, carriage (the garage house with one open bay). The port: crane, ship. QUEENS: fam_a, fam_b, fam_c, garden, deli, auto.
Front to +z, y=0 is the lawn. python3 boroughs.py tudor manor ... together [--quick]"""
import sys; FAST_='--quick' in sys.argv; TODO=[a for a in sys.argv[1:] if not a.startswith('-')]; sys.argv=['x']+(['--quick'] if FAST_ else [])
sys.path[:0]=['/home/claude/ai-startup-sit/tools/rooms','/home/claude/rooms']
import redwater as RW, parkrow as PK
from redwater import *
from parkrow import fin_, front, mass, base, tilephoto, PAL
PK.quick=FAST_; RW.quick=FAST_; quick=FAST_; PRE='bo_'
SLT='ph:RoofingTiles012A:9:0:.3'; FST='ph:Bricks075A:11:0:.6'; BRK='ph:Bricks076A:8:0:.4'; BR2='ph:Bricks059:8:0:.4'; STU='ph:Plaster001:9:0:.08'; WOD='ph:Planks023A:6:0:.4'; AS='ph:Asphalt025C:12:0:.1'
def boards_(col,w=.95,turn=True):
    c0=hexc(col)
    def t(X,Y,c,W_,H_): x,y=X*c['W'],Y*c['H']; a=(y if turn else x); k=np.floor(a/w); u=a/w-k; im=np.ones((H_,W_,3))*c0; im*=(1+.05*(np.modf(np.sin(k*12.9)*437.5)[0]))[...,None]; im*=np.where(u<.14,.66,1.)[...,None]; return np.clip(im,0,1)
    return t
def shingles(col,sx=1.4,sy=.85):
    c0=hexc(col)
    def t(X,Y,c,w,h): x,y=X*c['W'],Y*c['H']; row=np.floor(y/sy); u=x+(row%2)*sx/2; im=np.ones((h,w,3))*c0; im*=(1+.24*(np.modf(np.sin(row*12.9+np.floor(u/sx)*78.2)*437.5)[0]))[...,None]; v=y/sy-row; g=np.minimum(u/sx%1,1-u/sx%1); im*=np.where((v<.12)|(g<.03),.62,1.)[...,None]; return np.clip(im,0,1)
    return t
class Far: # the body from afar: flat polygons with pictures of the finished house
    def __init__(s): s.q=[]
    def poly(s,*p): s.q.append(np.array(p,float))
    def box(s,x0,x1,z0,z1,y0,y1,top=True):
        s.poly((x0,y0,z1),(x1,y0,z1),(x1,y1,z1),(x0,y1,z1)); s.poly((x1,y0,z0),(x0,y0,z0),(x0,y1,z0),(x1,y1,z0)); s.poly((x1,y0,z1),(x1,y0,z0),(x1,y1,z0),(x1,y1,z1)); s.poly((x0,y0,z0),(x0,y0,z1),(x0,y1,z1),(x0,y1,z0)); top and s.poly((x0,y1,z1),(x1,y1,z1),(x1,y1,z0),(x0,y1,z0))
    def gable(s,x0,x1,z0,z1,y,rise,axis='x'):
        if axis=='x': m=(z0+z1)/2; s.poly((x0,y,z1),(x1,y,z1),(x1,y+rise,m),(x0,y+rise,m)); s.poly((x1,y,z0),(x0,y,z0),(x0,y+rise,m),(x1,y+rise,m)); s.poly((x1,y,z1),(x1,y,z0),(x1,y+rise,m)); s.poly((x0,y,z0),(x0,y,z1),(x0,y+rise,m))
        else: m=(x0+x1)/2; s.poly((x1,y,z1),(x1,y,z0),(m,y+rise,z0),(m,y+rise,z1)); s.poly((x0,y,z0),(x0,y,z1),(m,y+rise,z1),(m,y+rise,z0)); s.poly((x0,y,z1),(x1,y,z1),(m,y+rise,z1)); s.poly((x1,y,z0),(x0,y,z0),(m,y+rise,z0))
    def hip(s,x0,x1,z0,z1,y,rise):
        m=(z0+z1)/2; d=(z1-z0)/2; a,b=x0+d,x1-d; s.poly((x0,y,z1),(x1,y,z1),(b,y+rise,m),(a,y+rise,m)); s.poly((x1,y,z0),(x0,y,z0),(a,y+rise,m),(b,y+rise,m)); s.poly((x1,y,z1),(x1,y,z0),(b,y+rise,m)); s.poly((x0,y,z0),(x0,y,z1),(a,y+rise,m))
    def write(s,r,size=512):
        F=[]
        for p in s.q:
            n=np.cross(p[1]-p[0],p[2]-p[0]); n/=np.linalg.norm(n); U=np.cross([0,1.,0],n); U=np.array([1.,0,0]) if np.linalg.norm(U)<.05 else U/np.linalg.norm(U); W_=np.cross(n,U); u,v=p@U,p@W_; c=U*(u.min()+u.max())/2+W_*(v.min()+v.max())/2+n*(p[0]@n); F.append((p,n,U,W_,c,np.ptp(u),np.ptp(v)))
        px=8.
        while True:
            sh=sorted(range(len(F)),key=lambda i:-F[i][6]); x=y=row=0; at={}; ok=True
            for i in sh:
                nx,ny=max(4,int(F[i][5]*px)),max(4,int(F[i][6]*px))
                if x+nx+4>size: x=0; y+=row+4; row=0
                if y+ny+4>size or nx+4>size: ok=False; break
                at[i]=(x+2,y+2,nx,ny); x+=nx+4; row=max(row,ny)
            if ok: break
            px*=.95
        page=np.zeros((size,size,3),np.uint8); V_,F_,N_,T_=[],[],[],[]
        for i,(p,n,U,W_,c,a,b) in enumerate(F):
            x,y,nx,ny=at[i]; im=shoot(r,c,U,W_,n,a,b,px); page[y:y+ny,x:x+nx]=im; page[y-2:y,x:x+nx]=im[:1]; page[y+ny:y+ny+2,x:x+nx]=im[-1:]; page[y:y+ny,x-2:x]=im[:,:1]; page[y:y+ny,x+nx:x+nx+2]=im[:,-1:]
            o=len(V_); [(V_.append(q),N_.append(n),T_.append(((x+nx*((q-c)@U/a+.5))/size,(y+ny*(.5-(q-c)@W_/b))/size))) for q in p]; F_+=[(o,o+k,o+k+1) for k in range(1,len(p)-1)]
        V_,F_,N_,T_=np.array(V_,float),np.array(F_),np.array(N_,float),np.array(T_,float); K3.write(f'/home/claude/rooms/out/{r.name}_far.glb',[('F0',V_,F_,N_,T_,0)],{0:page},q=90); cv2.imwrite(f'/home/claude/rooms/out/{r.name}_far.jpg',page[...,::-1])
        q=np.random.default_rng(len(r.name)*7+len(getattr(r,'wins',[]))); W2=[x for x in getattr(r,'wins',[]) if q.random()<.38]
        lv=np.array([G([sx*(w_/2-.1),sy*(h_/2-.1),.3]) for G,w_,h_ in W2 for sx,sy in((-1,-1),(1,-1),(1,1),(-1,1))]).reshape(-1,3); ln=np.array([G.R[:,2] for G,_,_ in W2 for _ in range(4)]).reshape(-1,3); lf=np.array([(4*i+a,4*i+b,4*i+c) for i in range(len(W2)) for a,b,c in((0,1,2),(0,2,3))],int).reshape(-1,3)
        np.savez(f'/home/claude/rooms/out/{r.name}_far.npz',v=V_,f=F_,n=N_,t=T_,page=page,lv=lv,ln=ln,lf=lf); print('  far',len(F_),'triangles',round(px,2),'px/stud',len(W2),'lit')
def end(r,cams,B,dens=6.5,pages=2):
    PK.farbox=lambda r_:B.write(r_); fin_(r,cams,dens,pages)
def sides(x0,x1,z0,z1): cx,cz=(x0+x1)/2,(z0+z1)/2; return (Frame((cx,0,z1)),x1-x0),(Frame((x1,0,cz),RY(pi/2)),z1-z0),(Frame((cx,0,z0),RY(pi)),x1-x0),(Frame((x0,0,cz),RY(-pi/2)),z1-z0)
def walls(r,x0,x1,z0,z1,y0,y1,col,tex,only=(0,1,2,3),solid=True,dens=.6):
    for i,(F,w) in enumerate(sides(x0,x1,z0,z1)):
        if i in only: r.flat(F.at(0,(y0+y1)/2,0),w,y1-y0,'poly',col,tex=tex,dens=dens)
    if solid: r.solid(O.at((x0+x1)/2,(y0+y1)/2,(z0+z1)/2),x1-x0,y1-y0,z1-z0)
def gable(r,x0,x1,z0,z1,y,rise,over,col,tex,trim='f4f1ea',wall=None,axis='x',soffit='cfc7b8',dens=.6):
    cx,cz=(x0+x1)/2,(z0+z1)/2; G=O.at(cx,y,cz) if axis=='x' else O.at(cx,y,cz,RY(pi/2)); L,D=((x1-x0),(z1-z0)) if axis=='x' else ((z1-z0),(x1-x0)); h=D/2+over; dy=rise*h/(D/2); L2=L+2*over; y0=rise-dy; an=math.atan2(dy,h); sl=math.hypot(dy,h)
    for s in(-1,1):
        P=lambda x,k,up=0.:G([x,y0+dy*k+up,s*h*(1-k)]); r.add(np.array([[P(-L2/2,0,.5),P(L2/2,0,.5)],[P(-L2/2,1,.5),P(L2/2,1,.5)]]),'poly',col,out=G([0,900,s*900]),tex=tex,dens=dens); r.add(np.array([[P(-L2/2,0),P(L2/2,0)],[P(-L2/2,1),P(L2/2,1)]]),'poly',soffit,out=G([0,-900,0]),dens=.2)
        r.add(np.array([[P(-L2/2,0,-.3),P(L2/2,0,-.3)],[P(-L2/2,0,.55),P(L2/2,0,.55)]]),'poly',trim,out=G([0,0,s*900]),dens=.35); r.solid(Frame(G([0,y0+dy/2+.25,s*h/2]),G.R@RX(s*an)),L2,.8,sl)
    for e in(-1,1):
        for s in(-1,1): P=lambda k,up:G([e*L2/2,y0+dy*k+up,s*h*(1-k)]); r.add(np.array([[P(0,-.55),P(1,-.55)],[P(0,.55),P(1,.55)]]),'poly',trim,out=G([e*900,0,0]),dens=.4)
        if wall: r.add(np.array([[G([e*L/2,0,-D/2]),G([e*L/2,0,D/2])],[G([e*L/2,rise,0]),G([e*L/2,rise,0])]]),'poly',wall[0],out=G([e*900,0,0]),tex=wall[1],dens=.6)
def hip(r,x0,x1,z0,z1,y,rise,over,col,tex,trim='f4f1ea'):
    X0,X1,Z0,Z1=x0-over,x1+over,z0-over,z1+over; m=(z0+z1)/2; d=(z1-z0)/2; a,b=x0+d,x1-d; Y=y-.2
    for q,o in((((X0,Y,Z1),(X1,Y,Z1),(b,y+rise,m),(a,y+rise,m)),(0,900,900)),(((X1,Y,Z0),(X0,Y,Z0),(a,y+rise,m),(b,y+rise,m)),(0,900,-900)),(((X1,Y,Z1),(X1,Y,Z0),(b,y+rise,m),(b,y+rise,m)),(900,900,0)),(((X0,Y,Z0),(X0,Y,Z1),(a,y+rise,m),(a,y+rise,m)),(-900,900,0))): q=np.array(q,float); r.add(np.array([[q[0],q[1]],[q[3],q[2]]]),'poly',col,out=np.array(o,float),tex=tex,dens=.6)
    for F,w in sides(X0,X1,Z0,Z1): r.block(F.at(0,y-.6,-.5),w,1.1,1.,'poly',trim,skip='k',dens=.4)
    r.flat(Frame(((X0+X1)/2,y-1.1,(Z0+Z1)/2),RX(pi/2)),X1-X0,Z1-Z0,'poly','cfc7b8',dens=.15); r.solid(O.at((x0+x1)/2,y+rise*.3,m),x1-x0-6,rise*.6,(z1-z0)*.6)
def row(r,F,xs,y,w,h,seed,shut=None,sill='d8d0c0',fr='f1ede4',grid=True,arch=False):
    for i,x in enumerate(xs):
        win(r,F.at(x,y,.04),w,h,seed*31+i*7,fr=fr,lin_=sill)
        if grid: [r.block(F.at(x+t*w/3,y,.2),.1,h,.08,'poly',fr,skip='kbt',dens=.3) for t in(-.5,.5)]; [r.block(F.at(x,y+t*h/4,.2),w,.1,.08,'poly',fr,skip='kb',dens=.3) for t in(-1,1)]
        if shut: [r.block(F.at(x+s*(w/2+.95),y,.12),1.5,h+.2,.24,'wood',shut,tex=lambda X,Y,c,a,b,s_=shut:np.ones((b,a,3))*hexc(s_)*(.72+.34*((Y*14)%1>.4))[...,None],skip='k',dens=.6) for s in(-1,1)]
def chimney(r,x,z,y0,y1,w=4.6,d=3.4,col='8a5a48',tex=BRK,B=None):
    r.block(O.at(x,(y0+y1)/2,z),w,y1-y0,d,'poly',col,tex=tex,skip='b',dens=.5); r.block(O.at(x,y1+.3,z),w+1,.8,d+1,'poly','b8ad9a',dens=.4); [r.lathe(UPZ(O.at(x+s*w*.22,y1+.7,z)),[(.55,0),(.45,1.9),(0,1.9)],'poly','a5573c',n=10,dens=.4) for s in(-1,1)]; r.solid(O.at(x,(y0+y1)/2,z),w,y1-y0,d); B and B.box(x-w/2,x+w/2,z-d/2,z+d/2,y0,y1+1)
def door(r,F,w,h,col,fr='e9e2d2',lights=True,arch=False,stone=None):
    if stone: [r.block(F.at(s*(w/2+1.1),h/2,.35),1.9,h+.6,.9,'poly',stone,skip='k',dens=.5) for s in(-1,1)]; r.block(F.at(0,h+1.1,.35),w+4.1,2.,.9,'poly',stone,skip='k',dens=.5)
    r.block(F.at(0,h/2,.16),w,h,.3,'wood',col,tex=WOD,skip='kb',dens=.9); [r.block(F.at(x,y,.34),w*.32,h*.3,.08,'wood',col,skip='k',dens=.7) for x in(-w*.22,w*.22) for y in(h*.27,h*.66)]; [r.block(F.at(s*(w/2+.25),h/2,.2),.5,h+.4,.5,'poly',fr,skip='kb',dens=.5) for s in(-1,1)]; r.block(F.at(0,h+.3,.2),w+1,.6,.5,'poly',fr,skip='k',dens=.5); r.block(F.at(w*.32,h*.46,.44),.3,.3,.3,'steel','c9a052',dens=.6)
    if lights: [(r.block(F.at(s*(w/2+2.6),h*.78,.5),.7,1.5,.7,'poly','ffe2ae',dens=.6),r.bulb(tuple(F([s*(w/2+2.6),h*.78,2.2])),'ffd9a0',22,1.,night=True)) for s in(-1,1)]
def steps_(r,F,w,n=3,d=1.3,col='a7a096',rise=.5): [r.block(F.at(0,rise*(n-i)/2-.1,d*(i+.5)),w+i*.8,rise*(n-i)+.2,d,'poly',col,tex=CON,skip='kb',dens=.45) for i in range(n)]; r.solid(F.at(0,rise*n/2,d*n/2),w+1,rise*n,d*n)
def beds(r,x0,x1,z,seed): # bushes along the foot of a wall
    q=np.random.default_rng(seed); x=x0
    while x<x1: s=q.uniform(1.,1.7); bush_(r,(x,s*.7,z+q.uniform(-.3,.5)),s,['3f6236','4a6d3a','35582f','5b7a42'][q.integers(4)]); x+=s*1.7
def foot(r,x0,x1,z0,z1,h=1.4,col='8f8a80',tex=FST):
    for F,w in sides(x0,x1,z0,z1): r.block(F.at(0,h/2-.2,.15),w+.5,h+.4,.4,'poly',col,tex=tex,skip='kb',dens=.45)
def CAM(w,h,d): return [((-w*.95,h*.8,d/2+w*.95),(0,h*.4,0),50),((w*.18,6.,d/2+w*.6),(0,h*.45,0),62),((w*.95,h*1.5,-d-w*.4),(0,h*.4,0),50),((w*.9,h*2.6,d/2+w*.7),(0,h*.3,0),46)]
# ------------------------------------------------------------------ RIVERDALE
def tudor(): # brick below, timber frame above, steep slate roofs
    r=Room(PRE+'tudor',eye=(0,40,120)); B=Far(); h=20.6; a=('9a5b45',BRK); b=('e4d9c2',STU); T='3b2a20'; roof='4a4d52'; tx=shingles(roof)
    X0,X1,Z0,Z1=-34,34,-21,15; foot(r,X0,X1,Z0,Z1); walls(r,X0,X1,Z0,Z1,0,10.4,*a); walls(r,X0,X1,Z0,Z1,10.4,h,*b); gable(r,X0,X1,Z0,Z1,h,18,1.8,roof,tx,T,b); B.box(X0,X1,Z0,Z1,0,h,False); B.gable(X0,X1,Z0,Z1,h,18)
    def timber(F,w,y0,y1,peak=0):
        r.block(F.at(0,y0,.2),w+.4,.9,.5,'wood',T,tex=WOD,skip='k',dens=.5); r.block(F.at(0,y1-.3,.2),w+.4,.8,.5,'wood',T,tex=WOD,skip='k',dens=.5); n=max(2,int(round(w/4.6))); H=y1-y0
        for i in range(n+1): r.block(F.at(-w/2+w*i/n,(y0+y1)/2,.16),.7,H,.4,'wood',T,skip='ktb',dens=.45)
        for i in range(n):
            if i%3!=1: x=-w/2+w*(i+.5)/n; s=1 if i%2 else -1; L=math.hypot(w/n,H*.36); r.block(Frame(F([x,y0+H*.19,.14]),F.R@RZ(s*math.atan2(H*.36,w/n))),L,.6,.34,'wood',T,skip='k',dens=.4)
        if peak: [r.block(F.at(w*t,y1+peak*(1-abs(t)*2)/2,.14),.7,peak*(1-abs(t)*2),.36,'wood',T,skip='ktb',dens=.4) for t in(-.25,0,.25)]; r.block(F.at(0,y1+peak*.42,.16),w*.56,.7,.4,'wood',T,skip='k',dens=.4)
    S=sides(X0,X1,Z0,Z1)
    for k in(1,2,3): timber(*S[k],11,h,18 if k!=2 else 0)
    timber(S[0][0],68,11,h)
    for x0,x1,z1,ri in((-31,-9,20.4,15.5),(9.5,23.5,18.4,11.)):
        w=x1-x0; F=Frame(((x0+x1)/2,0,z1)); walls(r,x0,x1,0,z1,0,10.4,*a,only=(0,1,3)); walls(r,x0,x1,0,z1,10.4,h,*b,only=(0,1,3)); gable(r,x0,x1,-3,z1,h,ri,1.5,roof,tx,T,b,axis='z'); timber(F,w,11,h,ri*.92); B.box(x0,x1,0,z1,0,h,False); B.gable(x0,x1,-3,z1,h,ri,'z')
        row(r,F,[-3.4,0,3.4] if w>16 else [-1.8,1.8],15.4,3.,5.2,int(x0)+90,fr='2c2622',sill='8b8371'); row(r,F,[-3.4,0,3.4] if w>16 else [-1.8,1.8],5.6,3.,6.,int(x0)+70,fr='2c2622',sill='b9ad98')
        if w>16: row(r,F,[0],h+5.6,2.4,3.6,5,fr='2c2622',sill='3b2a20')
    D=Frame((0,0,Z1)); door(r,D.at(0,1.2,0),4.4,8.4,'5a3524',stone='c9bda4'); steps_(r,D,8.,3,1.3,'b7ab96',.42); row(r,D,[-5.8,5.8],15.4,3.,5.,3,fr='2c2622',sill='8b8371'); row(r,D,[28.4],5.6,4.,6.,8,fr='2c2622'); row(r,D,[28.4],15.4,3.4,5.,9,fr='2c2622',sill='8b8371')
    for k in(1,3): row(r,S[k][0],[-10,0,10],5.6,3.4,6.,40+k,fr='2c2622'); row(r,S[k][0],[-9,9],15.4,3.2,5.,44+k,fr='2c2622',sill='8b8371')
    row(r,S[2][0],[-27,-18,18,27],5.6,4.,6.,51,fr='2c2622'); row(r,S[2][0],[-6.6,-2.2,2.2,6.6],5.,4.,8.,57,fr='2c2622'); row(r,S[2][0],[-26,-13,0,13,26],15.4,3.4,5.,53,fr='2c2622',sill='8b8371')
    chimney(r,27.8,Z1+1.2,0,46,5.4,3.4,'8a4f3c',BRK,B); chimney(r,-20,-14,h+4,44,5,3.6,'8a4f3c',BRK,B); beds(r,-32,-8,22.4,3); beds(r,8,22,20.4,5); end(r,CAM(68,28,40),B); return r
def manor_(name,wall,roof,shut,trim,col): # five bays, a portico, hipped roof, wings
    r=Room(PRE+name,eye=(0,40,130)); B=Far(); h=23.; tx=shingles(roof); X0,X1,Z0,Z1=-32,32,-22,18; foot(r,X0,X1,Z0,Z1,2.,'b9b0a0'); walls(r,X0,X1,Z0,Z1,0,h,*wall); hip(r,X0,X1,Z0,Z1,h+1.6,14,1.6,roof,tx,trim); B.box(X0,X1,Z0,Z1,0,h+1.4,False); B.hip(X0-1.6,X1+1.6,Z0-1.6,Z1+1.6,h+1.4,14.2)
    S=sides(X0,X1,Z0,Z1); [(r.block(F.at(0,h+.4,.4),w+1.,1.6,1.,'poly',trim,skip='k',dens=.4),r.block(F.at(0,12.,.2),w+.4,.7,.5,'poly',trim,skip='k',dens=.35)) for F,w in S]
    for x in(X0,X1):
        for z in(Z0,Z1): [r.block(O.at(x,1.6+i*2.3,z),2.2 if i%2 else 3.,1.9,3. if i%2 else 2.2,'poly',trim,dens=.35) for i in range(10)]
    F=S[0][0]; row(r,F,[-26,-16,16,26],7.4,4.2,7.4,3,shut); row(r,F,[-26,-16,0,16,26],17.6,4.2,6.6,4,shut); row(r,S[2][0],[-26,-17,17,26],7.4,4.2,7.4,5,shut); row(r,S[2][0],[-26,-13,0,13,26],17.6,4.2,6.6,6,shut); row(r,S[2][0],[-7,0,7],6.6,5.4,9.4,8)
    for k in(1,3): row(r,S[k][0],[-11,0,11],17.6,4.,6.6,9+k,shut)
    # the portico
    P=O.at(0,0,Z1); r.block(P.at(0,.75,5.2),24,1.5,10.4,'poly','bdb5a6',tex=CON,skip='kb',dens=.5); r.solid(P.at(0,.75,5.2),24,1.5,10.4); steps_(r,P.at(0,0,10.4),14,3,1.3,'bdb5a6',.45)
    for x in(-10.4,-4.6,4.6,10.4): r.lathe(UPZ(P.at(x,1.5,8.6)),[(1.5,0),(1.5,.6),(1.12,.9),(1.05,9),(.92,19.4),(1.35,19.9),(1.5,20.6),(0,20.6)],'poly',trim,n=20,dens=.6); r.solid(P.at(x,11,8.6),2.2,20,2.2)
    r.block(P.at(0,23.2,5),24.6,2.4,10.6,'poly',trim,skip='k',dens=.45); gable(r,-12.6,12.6,Z1-10,Z1+10.2,24.4,6.4,.9,roof,tx,trim,(trim,None),axis='z'); r.lathe(Frame((0,27.3,Z1+10.3)),[(1.7,0),(1.7,.14),(0,.14)],'poly','3a4650',n=24,dens=.7); B.box(-12,12,Z1,Z1+9.6,20.6,24.4,False); B.gable(-13,13,Z1-10,Z1+10.6,24.4,6.4,'z'); [B.box(x-1,x+1,Z1+7.6,Z1+9.6,0,20.6,False) for x in(-10.4,-4.6,4.6,10.4)]
    door(r,P.at(0,1.5,0),5.4,9.4,col,stone=trim); [r.bulb(tuple(P([0,17,5])),'ffdca8',34,1.2,night=True)]; row(r,P.at(0,0,0),[-7.6,7.6],7.8,3.,7.,12)
    for x in(-18,0,18): # dormers
        gable(r,x-3.2,x+3.2,3,Z1-4.4,h+7.4,3.2,.7,roof,tx,trim,(trim,None),axis='z'); walls(r,x-3.,x+3.,4,Z1-4.6,h+3,h+7.6,trim,None,only=(0,1,3),solid=False); row(r,Frame((x,0,Z1-4.6)),[0],h+5.6,3.2,3.6,20+int(x)); B.box(x-3,x+3,4,Z1-4.6,h+3,h+7.6,False); B.gable(x-3.4,x+3.4,3,Z1-4,h+7.4,3.2,'z')
    for s in(-1,1): # the wings
        x0,x1=(X1,X1+17) if s>0 else (X0-17,X0); foot(r,x0,x1,-15,9,2.,'b9b0a0'); walls(r,x0,x1,-15,9,0,12.4,*wall,only=(0,2,1 if s>0 else 3)); r.flat(UP(O.at((x0+x1)/2,12.5,-3)),17,24,'poly','6b6862',tex=AS,dens=.2)
        for F,w in sides(x0,x1,-15,9): r.block(F.at(0,13.,.1),w+.8,1.6,.8,'poly',trim,skip='',dens=.35); r.block(F.at(0,14.6,-.2),w,.4,.5,'poly',trim,skip='',dens=.3); [r.block(F.at(t*w/7,14.1,-.2),.3,1.2,.3,'poly',trim,skip='tb',dens=.3) for t in np.arange(-3,3.1,.5)]
        row(r,Frame(((x0+x1)/2,0,9)),[-4.6,0,4.6],6.6,3.6,8.,60+s); B.box(x0,x1,-15,9,0,14.4); beds(r,x0+1,x1-1,10.8,8+s)
    [chimney(r,x,-4,h+4,h+20,4.4,5.,wall[0],wall[1],B) for x in(-27,27)]; beds(r,-31,-13,Z1+1.8,4); beds(r,13,31,Z1+1.8,6); end(r,CAM(98,26,44),B); return r
def manor(): return manor_('manor',('9c5844',BRK),'4b4f55','2a3a34','efeae0','1d2a26')
def manor2(): return manor_('manor2',('ece7dc',BRK),'3f464c','26333c','f8f5ee','7a2320')
def stone_(name,col,roof,shut,dcol): # fieldstone, two chimneys, a long porch
    r=Room(PRE+name,eye=(0,40,110)); B=Far(); h=19.6; w=(col,FST); tx=shingles(roof); trim='ece6d8'; X0,X1,Z0,Z1=-30,22,-18,16; foot(r,X0,X1,Z0,Z1); walls(r,X0,X1,Z0,Z1,0,h,*w); gable(r,X0,X1,Z0,Z1,h,14,1.6,roof,tx,trim,w); B.box(X0,X1,Z0,Z1,0,h,False); B.gable(X0,X1,Z0,Z1,h,14)
    walls(r,22,43,-13,11,0,12,*w,only=(0,1,2)); foot(r,22,43,-13,11); gable(r,22,43,-13,11,12,9,1.4,roof,tx,trim,w); B.box(22,43,-13,11,0,12,False); B.gable(22,43,-13,11,12,9); S=sides(X0,X1,Z0,Z1); F=O.at(0,0,Z1)
    row(r,F,[-24.6,-14.6,6.8,16.4],7.,4.2,7.,3,shut); row(r,F,[-24.6,-14.6,-4,6.8,16.4],15.4,4.,5.4,4,shut); door(r,F.at(-4,1.4,0),4.8,8.6,dcol,trim); row(r,O.at(0,0,11),[28,36.6],6.4,4.2,6.6,5,shut); row(r,S[2][0],[-15,-5,5,15,24],7.,4.2,7.,6); row(r,S[2][0],[-15,-5,5,15,24],15.4,4.,5.4,7); row(r,S[3][0],[-9,9],7.,4.,7.,8,shut); row(r,S[3][0],[-9,9],15.4,4.,5.4,9,shut); row(r,sides(22,43,-13,11)[1][0],[-5,5],6.4,4.2,6.6,10,shut)
    G=O.at(-4,0,Z1); r.block(G.at(0,.7,4.6),50,1.4,9.2,'poly','a59c8c',tex=CON,skip='kb',dens=.45); r.solid(G.at(0,.7,4.6),50,1.4,9.2); steps_(r,G.at(0,0,9.2),10,3,1.2,'a59c8c',.45)
    for x in np.linspace(-23.6,23.6,7): r.box(G.at(x,6.1,8.2),.9,9.4,.9,.06,'poly',trim,dens=.5); r.solid(G.at(x,6,8.2),1.1,9.6,1.1)
    r.block(G.at(0,11.1,8.2),50,.9,1.,'poly',trim,dens=.4); r.add(np.array([[G([-26,11.4,10.2]),G([26,11.4,10.2])],[G([-26,14.6,0]),G([26,14.6,0])]]),'poly',roof,out=G([0,900,300]),tex=tx,dens=.6); r.add(np.array([[G([-26,11.2,10.2]),G([26,11.2,10.2])],[G([-26,14.3,0]),G([26,14.3,0])]]),'poly','d9d2c4',out=G([0,-900,0]),dens=.3); B.poly((-30,11.4,Z1+10.2),(22,11.4,Z1+10.2),(22,14.6,Z1),(-30,14.6,Z1))
    for x in(-20,-4,12): walls(r,x-3.2,x+3.2,2,12.6,h+1.6,h+7,'d9d2c4',boards_('d9d2c4'),only=(0,1,3),solid=False); gable(r,x-3.4,x+3.4,0,12.6,h+7,3.6,.8,roof,tx,trim,('d9d2c4',boards_('d9d2c4')),axis='z'); row(r,Frame((x,0,12.6)),[0],h+4.4,3.2,4.,30+int(x)); B.box(x-3.2,x+3.2,2,12.6,h+1.6,h+7,False); B.gable(x-3.8,x+3.8,0,13,h+7,3.6,'z')
    chimney(r,X0-1.4,-1,0,42,3.4,7.,col,FST,B); chimney(r,19.6,-4,h+8,42,4.4,4.4,col,FST,B); beds(r,-32,-14,27,4); beds(r,8,20,27,6); beds(r,24,42,12.8,7); end(r,CAM(78,22,40),B); return r
def stone(): return stone_('stone','9a948a','565047','2f4a3a','5a2a22')
def stone2(): return stone_('stone2','b0a48e','3f4a50','6b2f2a','22384a')
def carriage(): # the garage of a collector: three bays, the middle one is open and one sees the car
    r=Room(PRE+'carriage',eye=(0,6.,2)); B=Far(); h=13.6; w=('948d82',FST); roof='4a4d50'; tx=shingles(roof); trim='e9e3d5'; X,Z0,Z1=24,-17,17; foot(r,-X,X,Z0,Z1,1.); walls(r,-X,X,Z0,Z1,0,h,*w,only=(1,2,3),solid=False); gable(r,-X,X,Z0,Z1,h,12,1.6,roof,tx,trim,w); B.box(-X,X,Z0,Z1,0,h,False); B.gable(-X,X,Z0,Z1,h,12)
    F=O.at(0,0,Z1); op=12.4; oh=10.6
    for a,b in((-X,-15.6-op/2),(-15.6+op/2,-op/2),(op/2,15.6-op/2),(15.6+op/2,X)): r.block(F.at((a+b)/2,oh/2,-.6),b-a,oh,1.2,'poly',*w[:1],tex=FST,skip='tb',dens=.6); r.solid(F.at((a+b)/2,h/2,-.6),b-a,h,1.2)
    r.block(F.at(0,(oh+h)/2,-.6),2*X,h-oh,1.2,'poly',w[0],tex=FST,skip='t',dens=.55); r.solid(F.at(0,(oh+h)/2,-.6),2*X,h-oh,1.2)
    for s in(-15.6,15.6): r.block(F.at(s,oh/2,-.9),op,oh,.4,'wood','3a4a42',tex=boards_('3a4a42',1.55,False),skip='kb',dens=.8); [r.block(F.at(s+x,oh-2.2,-.66),2.3,2.2,.1,'steel','1f2a30',dens=.8) for x in(-4.4,-1.5,1.5,4.4)]; r.block(F.at(s,oh*.52,-.64),op,.5,.12,'wood','2e3b35',dens=.5); r.solid(F.at(s,oh/2,-.9),op,oh,.5)
    for s in(-15.6,0,15.6): r.block(F.at(s,oh+.6,.2),op+1.6,1.3,.5,'poly',trim,skip='k',dens=.5); [r.block(F.at(s+e*(op/2+.4),oh/2,.1),.8,oh,.4,'poly',trim,skip='kb',dens=.45) for e in(-1,1)]
    for s in(-7.8,7.8): r.box(F.at(s,8.6,.9),.8,1.7,.8,.08,'poly','ffe2ae',dens=.7); r.bulb(tuple(F([s,8,2.6])),'ffd9a0',26,1.1,night=True)
    # inside: light boards, a dark smooth floor, tools, a bench, posters, a row of lamps
    r.flat(UP(O.at(0,.12,0)),2*X-1.6,Z1-Z0-1.6,'poly','6f7376',tex='ph:Concrete034:16:0:.12',dens=1.); r.flat(Frame((0,h-.4,0),RX(pi/2)),2*X-1.6,32,'poly','e8e4da',dens=.4)
    for G,wd in((Frame((0,0,Z0+.8)),2*X-1.6),(Frame((-X+.8,0,0),RY(pi/2)),32),(Frame((X-.8,0,0),RY(-pi/2)),32),(Frame((0,0,Z1-1.25),RY(pi)),2*X-1.6)):
        if wd==2*X-1.6 and G.p[2]>0: r.flat(G.at(0,(oh+h)/2,0),wd,h-oh,'poly','dcd6c8',dens=.4); [r.flat(G.at(x,oh/2,0),q,oh,'poly','dcd6c8',dens=.4) for x,q in((-15.6,op+3),(15.6,op+3))]; continue
        r.flat(G.at(0,h/2,0),wd,h,'poly','dcd6c8',tex=boards_('dcd6c8',1.2,False),dens=.7); r.flat(G.at(0,1.6,.05),wd,3.2,'poly','4a5560',dens=.5)
    for z in(-11,0,11): r.panel(Frame((0,h-.5,z),RX(pi/2)),30,.9,'fff3dc',26)
    K=O.at(0,0,Z0+2.4); r.box(K.at(0,3.1,0),26,.4,3.,.06,'wood','8a5f3a',tex=WOD,dens=.9); r.block(K.at(0,1.5,-.2),25,3.,2.4,'steel','8c1f1f',skip='kb',dens=.7); [r.block(K.at(x,1.5,1.05),.1,3.,.06,'steel','4a1010',skip='kb',dens=.5) for x in np.arange(-10,10.1,2.5)]; r.solid(K.at(0,1.7,0),26,3.4,3.); r.flat(K.at(0,7.4,-1.4),25,5.4,'poly','c9b48a',tex=boards_('c9b48a',.7),dens=.7)
    q=np.random.default_rng(5); [r.block(K.at(x,7.4+q.uniform(-1.6,1.6),-1.2),.3,q.uniform(1.,2.6),.16,'steel',['c9ccd0','8f9498','b33a2a','2f3f55'][q.integers(4)],dens=.7) for x in np.arange(-11.6,11.7,.95)]; [r.lathe(UPZ(O.at(x,.2,z)),[(1.6,0),(1.6,1.),(.9,1.),(.9,.2)],'poly','1b1c1e',n=18,dens=.7) for x,z in((-20.5,-12),(-20.5,-8.2),(20.6,-12))]; [r.lathe(UPZ(O.at(-20.5,.2+k*1.05,-12)),[(1.6,0),(1.6,1.),(.9,1.)],'poly','1b1c1e',n=18,dens=.6) for k in(1,2)]
    for s in(-1,1): r.flat(Frame((s*(X-.9),7.4,3),RY(-s*pi/2)),6.4,4.4,'poly','ffffff',tex=image(pic(77 if s>0 else 78)*0+np.linspace(.2,.7,210)[:,None,None]*np.array([1.,.5,.25] if s>0 else [.3,.6,.9])),dens=1.)
    r.block(O.at(-7.9,1.6,3),.5,3.2,18,'poly','8f8a80',dens=.5) if False else None; row(r,sides(-X,X,Z0,Z1)[1][0],[-8,8],7.,4.,5.,3); row(r,sides(-X,X,Z0,Z1)[3][0],[-8,8],7.,4.,5.,4); r.solid(O.at(0,h/2,Z0),2*X,h,1.6); [r.solid(O.at(s*X,h/2,0),1.6,h,34) for s in(-1,1)]
    r.bulb((0,9,2),'ffeccc',34,1.4); r.mark('car',(0,.12,1.5)); r.mark('pad',(8.2,5.2,17.6)); r.mark('door',(0,oh/2,16.4)); end(r,[((-46,16,60),(0,8,0),50),((3,6,40),(0,5,0),60),((0,7,13),(0,4,-14),86),((50,40,-50),(0,8,0),48)],B,9.,2); return r
# ------------------------------------------------------------------ the port
def crane(): # ship to shore: the boom looks to +z over the water
    r=Room(PRE+'crane',eye=(0,60,200)); B=Far(); Y='d9992a'; G_='4a5158'; H=88.
    def bar(a,b,w,col=Y,d=None):
        a,b=np.array(a,float),np.array(b,float); L=np.linalg.norm(b-a); z=(b-a)/L; x=np.cross([0,1.,0],z); x=np.array([1.,0,0]) if np.linalg.norm(x)<.05 else x/np.linalg.norm(x); y=np.cross(z,x); r.block(Frame((a+b)/2,np.stack([x,y,z],1)),w,d or w,L,'steel',col,dens=.3)
    for x in(-26,26):
        for z in(-24,24): bar((x,3,z),(x,H,z),4.2); r.solid(O.at(x,H/2,z),4.6,H,4.6); r.block(O.at(x,2.4,z),5.,3.4,16,'steel',G_,dens=.4); [r.lathe(Frame((x+1.6,1.3,z+k)),[(1.3,-.6),(1.3,.6)],'steel','2a2d30',n=14,dens=.4) for k in(-6,-2,2,6)]; r.solid(O.at(x,2.2,z),5.4,4.4,16); B.box(x-2.1,x+2.1,z-2.1,z+2.1,0,H,False)
        bar((x,36,-24),(x,36,24),3.4); bar((x,H-3,-24),(x,H-3,24),3.4); bar((x,36,-22),(x,H-4,22),2.); B.box(x-1.7,x+1.7,-24,24,34.3,37.7)
    for z in(-24,24): bar((-26,36,z),(26,36,z),3.6); bar((-26,H-2,z),(26,H-2,z),4.); B.box(-26,26,z-1.8,z+1.8,34.2,37.8); B.box(-26,26,z-2,z+2,H-4,H)
    for x in(-7,7): bar((x,H+3,-66),(x,H+3,142),3.,Y,5.); [bar((x-1.4,H+8.2,z),(x-1.4,H+8.2,z+11.6),.24,G_) for z in range(-66,140,12)]; [bar((x-1.4,H+5.6,z),(x-1.4,H+8.2,z),.2,G_) for z in range(-66,142,12)]
    [bar((-7,H+3,z),(7,H+3,z),2.,Y) for z in range(-66,143,26)]; B.box(-8.6,8.6,-66,142,H+.6,H+5.6)
    top=(0,H+44,26); [bar((x,H,24),(x*.25,H+44,26),2.8) for x in(-26,26)]; bar((-7,H+44,26),(7,H+44,26),3.); [bar((x*.8,H+43,26),(x,H+6,z),.8,G_) for x in(-7,7) for z in(82,134,-58)]; B.poly((-26,H,24.),(26,H,24.),(6.5,H+45,26),(-6.5,H+45,26)); B.poly((26,H,23.9),(-26,H,23.9),(-6.5,H+45,25.9),(6.5,H+45,25.9))
    r.block(O.at(0,H+13,-44),24,14,30,'poly','e4e6e4',tex=boards_('e4e6e4',2.4,False),dens=.35); r.block(O.at(0,H+20.4,-44),26,.8,32,'steel',G_,dens=.3); B.box(-12,12,-59,-29,H+6,H+20.8); [r.flat(Frame((s*12.05,H+13.6,-44),RY(s*pi/2)),22,5.4,'poly','ffffff',tex=image(np.ones((60,240,3))*hexc('1f4a6a')),dens=.6) for s in(-1,1)]; [r.letters(Frame((s*12.2,H+12.2,-44),RY(s*pi/2)),'REDWATER 3','Oswald:bold',3.2,.12,'poly','f2f2ee',dens=.6) for s in(-1,1)]
    for i in range(8): y=4+i*10.2; s=1 if i%2 else -1; bar((29.6,y,-24-s*7),(29.6,y+10.2,-24+s*7),.9,G_); r.block(O.at(30.4,y+10.2,-24+s*8.6),4,.3,4,'steel',G_,skip='',dens=.4)
    r.bulb((0,H-2,60),'fff0d0',70,1.6,night=True); r.bulb((0,34,0),'fff0d0',60,1.4,night=True); r.bulb((0,H+48,26),'ff5040',40,2.,night=True); end(r,[((-150,40,190),(0,60,30),58),((90,14,90),(0,50,10),66),((120,130,-120),(0,70,20),56),((10,5,-90),(0,60,0),70)],B,5.,2); return r
def ship(): # along x, bow to +x; y=0 is the water line
    r=Room(PRE+'ship',eye=(0,60,200)); B=Far(); L=270.; Bm=46.; n=28; xs=np.linspace(-L/2,L/2,n); half=lambda x,t:Bm/2*np.clip(1-np.clip((x-L*.26)/(L*.24+t*9),0,1)**2.2,0,1)*np.clip(.72+.28*np.clip((x+L/2)/16,0,1),0,1)
    rows=[(-7,.0,'7a2c26'),(1.6,.35,'7a2c26'),(1.61,.35,'22384a'),(17,1.,'22384a')]
    for s in(-1,1):
        for (y0,t0,c0),(y1,t1,c1) in((rows[0],rows[1]),(rows[2],rows[3])):
            P=np.array([[[x+(t*9 if x>L*.3 else 0)*((x-L*.3)/(L*.2)),y,s*half(x,t)] for x in xs] for y,t in((y0,t0),(y1,t1))]); r.add(P,'poly',c1,out=np.array([0,0,s*900.]),dens=.3)
    r.add(np.array([[[-L/2,-7,-Bm*.36],[-L/2,-7,Bm*.36]],[[-L/2,17,-Bm*.36],[-L/2,17,Bm*.36]]]),'poly','22384a',out=np.array([-900.,0,0]),dens=.3); dk=np.array([[[x+(9 if x>L*.3 else 0)*((x-L*.3)/(L*.2)),14,s*half(x,1.)] for x in xs] for s in(-1,1)]); r.add(dk,'poly','6b3a30',out=np.array([0,900.,0]),dens=.2)
    for s in(-1,1): r.letters(Frame((52,6.4,s*23.1),RY(0 if s>0 else pi)),'HARBOR QUEEN','Oswald:bold',6.,.16,'poly','e9e6de',dens=.45)
    col=['8c3a2c','2f5a78','c2862e','3f6b4a','7b7f84','a54a3a','2c3f58','d8d2c4']; q=np.random.default_rng(9)
    for i in range(8):
        x=-58+i*21.6
        for k in range(5):
            z=(k-2)*8.4
            if abs(z)+4>half(x+10,1.)-1: continue
            t=int(q.integers(2,5)) if i!=3 else 1
            for j in range(t): r.block(O.at(x,18.4+j*8.7,z),20.4,8.5,8.,'steel',col[q.integers(8)],tex=(lambda c_:lambda X,Y,c,a,b:np.ones((b,a,3))*c_*(.78+.3*((X*c['W']*.8)%1>.5))[...,None])(hexc(col[q.integers(8)])),skip='b' if j else '',dens=.3)
    B.box(-70,104,-21,21,14,40); X=-104; r.block(O.at(X,34,0),34,40,40,'poly','e9e8e2',skip='b',dens=.4); r.block(O.at(X+2,56,0),30,8,46,'poly','e9e8e2',dens=.4); r.block(O.at(X+17.2,56.4,0),.4,3.6,44,'poly','1c2a33',dens=.5); [r.block(O.at(X+17.1,24+k*8,z),.3,2.6,3.4,'poly','1c2a33',dens=.5) for k in range(4) for z in range(-16,17,8)]; r.block(O.at(X-10,66,0),12,16,12,'steel','c2862e',dens=.4); r.block(O.at(X-10,70,0),12.4,4,12.4,'steel','22384a',dens=.4); r.block(O.at(X+6,66,0),.8,14,.8,'steel','d9d9d4',dens=.4); r.solid(O.at(X,34,0),34,40,40); r.solid(O.at(0,4,0),L-40,22,Bm)
    B.box(X-17,X+17,-20,20,14,60); B.box(X-16,X-4,-6,6,60,74); x_=L*.3; B.poly((-L/2,-7,23),(x_,-7,23),(x_,17,23),(-L/2,17,23)); B.poly((x_,-7,-23),(-L/2,-7,-23),(-L/2,17,-23),(x_,17,-23)); B.poly((x_,-7,23),(L/2,-7,0),(L/2+9,17,0),(x_,17,23)); B.poly((L/2,-7,0),(x_,-7,-23),(x_,17,-23),(L/2+9,17,0)); B.poly((-L/2,-7,-18),(-L/2,-7,18),(-L/2,17,18),(-L/2,17,-18)); B.poly((-L/2,14,23),(x_,14,23),(L/2+5,14,0),(x_,14,-23),(-L/2,14,-23))
    r.bulb((X+20,50,0),'ffe2b0',50,1.2,night=True); end(r,[((-190,50,170),(0,16,0),56),((190,24,110),(0,20,0),56),((60,140,150),(0,10,0),56),((-60,8,120),(-60,20,0),70)],B,4.,2); return r
RIB=lambda c_:(lambda X,Y,c,a,b:np.ones((b,a,3))*hexc(c_)*(.76+.32*((X*c['W']*.9)%1>.5))[...,None])
def box_(r,F,L,H_,W_,col,words='',dens=.8): # one container, its length along x of F
    r.block(F.at(0,H_/2,0),L,H_,W_,'steel',col,tex=RIB(col),dens=dens); [r.block(F.at(x,H_/2,z),.5,H_+.1,.5,'steel',col,dens=.4) for x in(-L/2+.2,L/2-.2) for z in(-W_/2+.2,W_/2-.2)]; [r.block(F.at(0,y,z),L,.45,.4,'steel',col,skip='',dens=.4) for y in(.25,H_-.2) for z in(-W_/2+.1,W_/2-.1)]
    for x in(-1.6,-.6,.6,1.6): r.block(Frame(F([-L/2-.12,H_/2,x*W_*.22]),F.R),.14,H_-.8,.14,'steel','c9ccce',dens=.4)
    if words: [r.letters(Frame(F([-L*.02,H_*.62,s*(W_/2+.06)]),F.R@RY(0 if s>0 else pi)),words,'Oswald:bold',1.9,.08,'poly','f0eee6',dens=.9) for s in(-1,1)]
def stack_(name,seed,hs):
    r=Room(PRE+name,eye=(0,30,70)); B=Far(); q=np.random.default_rng(seed); col=['8c3a2c','2f5a78','b87a2a','3f6b4a','7b7f84','a54a3a','2c3f58','cfc9ba']; W2=['HARBOR LINE','NORDSEE','EASTWIND','TRIDENT','ATLAS CARGO']
    for i in range(2):
        for k in range(3):
            t=hs[i*3+k]
            for j in range(t): box_(r,O.at((i-.5)*21.4,j*8.6,(k-1)*8.4),20.6,8.5,8.,col[q.integers(8)],W2[q.integers(5)] if k!=1 else '',.55)
            if t: r.solid(O.at((i-.5)*21.4,t*4.3,(k-1)*8.4),20.8,t*8.6,8.2); B.box((i-.5)*21.4-10.3,(i-.5)*21.4+10.3,(k-1)*8.4-4,(k-1)*8.4+4,0,t*8.6)
    end(r,CAM(48,26,28),B,6.,1); return r
def stack_a(): return stack_('stack_a',3,(3,4,2,2,3,3))
def stack_b(): return stack_('stack_b',8,(2,1,2,3,2,1))
def can(): # the container a stolen car goes to sea in
    r=Room(PRE+'can',eye=(0,20,50)); B=Far(); box_(r,O,24.,9.6,9.4,'7d2f26','NYD 1031',1.); B.box(-12,12,-4.7,4.7,0,9.6); r.solid(O.at(0,4.8,0),24,9.6,9.4); end(r,CAM(26,10,10),B,10.,1); return r
def can_open(): # the same one, its doors stand open to -x
    r=Room(PRE+'can_open',eye=(0,5,0)); B=Far(); c='7d2f26'; L,H_,W_=24.,9.6,9.4
    for s in(-1,1): r.block(O.at(0,H_/2,s*(W_/2-.12)),L,H_,.24,'steel',c,tex=RIB(c),dens=1.); r.letters(Frame((0,H_*.62,s*(W_/2+.04)),RY(0 if s>0 else pi)),'NYD 1031','Oswald:bold',1.9,.08,'poly','f0eee6',dens=.9); r.solid(O.at(0,H_/2,s*(W_/2-.12)),L,H_,.4)
    r.block(O.at(0,H_-.1,0),L,.24,W_,'steel',c,tex=RIB(c),dens=.8); r.block(O.at(L/2-.1,H_/2,0),.24,H_,W_,'steel',c,tex=RIB(c),dens=.8); r.solid(O.at(L/2-.1,H_/2,0),.4,H_,W_); r.solid(O.at(0,H_-.1,0),L,.4,W_); r.flat(UP(O.at(0,.14,0)),L,W_,'wood','6d5238',tex=WOD,dens=.9)
    for s in(-1,1): # the leaves
        G=Frame((-L/2-.1,0,s*(W_/2)),RY(s*-1.95 if s>0 else 1.95)); r.block(G.at(2.35 if s<0 else 2.35,H_/2,0) if False else Frame((-L/2-1.7,H_/2,s*(W_/2+1.5)),RY(s*.72)),4.6,H_-.3,.24,'steel',c,tex=RIB(c),dens=.8); r.solid(Frame((-L/2-1.7,H_/2,s*(W_/2+1.5)),RY(s*.72)),4.6,H_,.4)
    r.bulb((2,8.4,0),'fff0d0',18,.9); B.box(-12,12,-4.7,4.7,0,9.6); end(r,[((-34,9,16),(0,4,0),50),((-26,6,0),(0,4.6,0),50),((20,16,24),(0,4,0),50),((-10,5,0),(8,4,0),80)],B,10.,1); return r
# ------------------------------------------------------------------ QUEENS
def fam_(name,brick,side,roof,dcol,awn,seed): # a two-family house: brick below, boards above, a stoop, metal awnings
    r=Room(PRE+name,eye=(0,30,80)); B=Far(); W,h=30.,21.4; X0,X1,Z0,Z1=-15,15,-27,17; tx=shingles(roof); a=(brick,BRK); b=(side,boards_(side)); trim='ece8de'; foot(r,X0,X1,Z0,Z1,1.6,'9b958a',CON); walls(r,X0,X1,Z0,Z1,0,11.6,*a); walls(r,X0,X1,Z0,Z1,11.6,h,*b); gable(r,X0,X1,Z0,Z1,h,9.5,1.2,roof,tx,trim,b,axis='z'); B.box(X0,X1,Z0,Z1,0,h,False); B.gable(X0-1.2,X1+1.2,Z0-1.2,Z1+1.2,h-.6,10.2,'z'); S=sides(X0,X1,Z0,Z1); F=S[0][0]
    [r.block(G.at(0,11.7,.2),w+.6,.7,.5,'poly',trim,skip='k',dens=.4) for G,w in S]; row(r,F,[-8,-3.6],7.2,3.8,5.8,seed); row(r,F,[-8.6,0,8.6],16.6,3.8,5.4,seed+1); row(r,F,[0],h+4.,3.,3.6,seed+2); door(r,F.at(7.6,2.4,0),3.8,7.6,dcol,trim); r.block(F.at(7.6,1.2,3.),9.,2.4,6.,'poly','a49b8c',tex=CON,skip='kb',dens=.5); r.solid(F.at(7.6,1.2,3.),9,2.4,6.); steps_(r,F.at(7.6,0,6.),7.6,4,1.2,'a49b8c',.5)
    for s in(-1,1): [r.block(F.at(7.6+s*4.2,3.9,z),.16,3.,.16,'steel','2a2d30',skip='tb',dens=.3) for z in np.arange(.6,10.4,1.2)]; r.block(F.at(7.6+s*4.2,5.3,5.4),.24,.24,9.8,'steel','2a2d30',dens=.3)
    for x,y,w in((7.6,11.,8.),(-5.8,10.9,10.)): r.add(np.array([[F([x-w/2,y-1.6,4.]),F([x+w/2,y-1.6,4.])],[F([x-w/2,y+.4,.2]),F([x+w/2,y+.4,.2])]]),'poly',awn,out=F([0,900,300]),tex=lambda X,Y,c,p,q:np.where((((X*c['W']/1.1)%2)<1)[...,None],hexc(awn),hexc('f0ece2')),dens=.8); r.add(np.array([[F([x-w/2,y-2.4,4.]),F([x+w/2,y-2.4,4.])],[F([x-w/2,y-1.6,4.]),F([x+w/2,y-1.6,4.])]]),'poly',awn,out=F([0,0,900]),dens=.6)
    for k in(1,3): row(r,S[k][0],[-14,-3,9],7.,3.4,5.6,seed+4+k); row(r,S[k][0],[-14,-3,9],16.6,3.4,5.2,seed+8+k)
    row(r,S[2][0],[-8,8],7.,3.8,5.6,seed+20); row(r,S[2][0],[-8,8],16.6,3.8,5.2,seed+21); r.block(S[1][0].at(2,5.4,1.),2.6,1.8,2.,'poly','c8ccca',dens=.6); [r.block(O.at(X0-.3,10,z),.4,20,.4,'steel','d9d6cc',dens=.3) for z in(Z1-1,)]; beds(r,-14,2,Z1+2,seed); r.block(O.at(-14.4,1.7,Z1+10),.3,3.4,.3,'steel','2a2d30',dens=.3) if False else None; chimney(r,9,-8,h+3,h+13.6,3.,3.,brick,BRK,B); end(r,CAM(40,20,44),B,7.,1); return r
def fam_a(): return fam_('fam_a','8f4f3d','d8d2c2','4a4643','7a2a24','2f6b4f',3)
def fam_b(): return fam_('fam_b','a8815c','a9bcc6','3f4448','2a4258','8c2f2a',5)
def fam_c(): return fam_('fam_c','7a4a40','cdb98f','5a4a40','1f3a30','2a4a6a',9)
def garden(): # garden flats: three floors of red brick round a court
    r=Room(PRE+'garden',eye=(0,40,120)); B=Far(); kw=dict(first=4.,first0=3.6,FH=10.8,bay=9.,ww=4.6,wh=6.,cor=1.2,parapet=2.6); B_=[]
    for cx,cz,w,d,s in((0,-14,120,34,3),(-44,18,32,30,4),(44,18,32,30,5)): mass(r,cx,cz,w,d,0,36.,'red',s,belts=((1.4,.9),(33.4,1.2)),**kw); B.box(cx-w/2,cx+w/2,cz-d/2,cz+d/2,0,38.4)
    for x,z,a in((0,3,0),(-28,18,pi/2),(28,18,-pi/2)): G=Frame((x,0,z),RY(a)); door(r,G,5.4,9.,'1f3a30','efe9da',stone='d8ceb8'); r.block(G.at(0,10.8,3.),9.,.6,6.,'poly','d8ceb8',dens=.5); steps_(r,G,9.,2,1.4,'b5ab9a',.4); r.bulb(tuple(G([0,9,4])),'ffd9a0',28,1.1,night=True); r.letters(G.at(0,11.6,6.02),['ASTOR COURT','A','B'][0 if a==0 else 1 if a>0 else 2],'Oswald:bold',1.2,.1,'poly','2a2d30',dens=1.)
    r.flat(UP(O.at(0,.1,18)),10,30,'poly','a49b8c',tex='ph:PavingStones128:5:0:.3',dens=.5); beds(r,-24,-8,8,3); beds(r,8,24,8,4); end(r,CAM(124,36,66),B,5.5,2); return r
def deli(): # the shop at the corner, flats above
    r=Room(PRE+'deli',eye=(0,30,90)); B=Far(); w,D,H=44.,44.,34.; mass(r,0,0,w,D,0,H,'tan',7,first0=16.4,first=4.,FH=10.6,bay=9.,ww=4.2,wh=6.2,cor=1.8,belts=((14.4,1.),),parapet=2.6); B.box(-22,22,-22,22,0,H+2.4); S=sides(-22,22,-22,22); GN='1f5a3c'
    for k,n in((0,3),(1,3)):
        F=S[k][0]; r.block(F.at(0,13.2,.5),43.4,2.6,1.,'poly',GN,skip='k',dens=.6); r.letters(F.at(0,12.4,1.06),'JUNCTION DELI' if k==0 else 'GROCERY  •  FLOWERS','Oswald:bold',1.7,.1,'poly','f4e6b8',dens=1.)
        for i in range(n): x=(i-1)*13.6; (r.flat(F.at(x,5.8,.1),12.2,9.6,'poly','ffffff',tex=image(scene(5+i+k*3,12.2,9.6,'store' if False else ['food','food','flowers'][i%3]) if False else pic(50+i+k*5,240,190)),dens=1.),r.block(F.at(x,.6,.3),12.6,1.2,.6,'poly','5a5f62',skip='kb',dens=.5),[r.block(F.at(x+s*6.2,6.,.24),.5,10.6,.5,'steel','2a2d30',skip='kb',dens=.5) for s in(-1,1)],r.wins.append((F.at(x,6,0),12,9)))
        r.add(np.array([[F([-21.4,8.8,5.6]),F([21.4,8.8,5.6])],[F([-21.4,11.8,.4]),F([21.4,11.8,.4])]]),'poly',GN,out=F([0,900,300]),tex=lambda X,Y,c,p,q:np.where((((X*c['W']/1.6)%2)<1)[...,None],hexc(GN),hexc('f0ece2')),dens=.8); r.add(np.array([[F([-21.4,7.9,5.6]),F([21.4,7.9,5.6])],[F([-21.4,8.8,5.6]),F([21.4,8.8,5.6])]]),'poly',GN,out=F([0,0,900]),dens=.6); r.bulb(tuple(F([0,8,4])),'ffe2b0',30,1.2,night=True)
    F=S[0][0]; q=np.random.default_rng(3)
    for i in range(5): x=-18+i*3.4; r.block(F.at(x,1.6,2.),3.,.4,2.4,'wood','8a5f3a',dens=.5); [r.lathe(UPZ(F.at(x+q.uniform(-1.1,1.1),1.8,2+q.uniform(-.8,.8))),[(0,0),(.4,.3),(.3,.6),(0,.7)],'poly',['d8402a','e8a52a','6fa03a','d9c23a'][q.integers(4)],n=7,dens=.5) for _ in range(9)]
    escape(r,S[1][0],-8,[17.,27.6],11.); tank(r,(6,H,-8),.9); end(r,CAM(48,34,46),B,7.,2); return r
def auto(): # tyres and brakes: one floor, three roller doors, one of them open
    r=Room(PRE+'auto',eye=(0,8,60)); B=Far(); W,D,H=76.,44.,17.; X0,X1,Z0,Z1=-38,38,-24,20; a=('b9b2a4',CON); walls(r,X0,X1,Z0,Z1,0,H,*a,only=(1,2,3),solid=False); r.flat(UP(O.at(0,H,-2)),W,D,'poly','5f5d59',tex=AS,dens=.2); B.box(X0,X1,Z0,Z1,0,H+2); F=O.at(0,0,Z1); [r.block(G.at(0,H+.9,-.3),w,2.2,.9,'poly','8f3a2c',dens=.4) for G,w in sides(X0,X1,Z0,Z1)]
    xs=(-26,-8,10); op=14.; oh=11.4; cut=[-38]+[v for x in xs for v in(x-op/2,x+op/2)]+[38]
    for i in range(0,len(cut),2): p,q=cut[i],cut[i+1]; r.block(F.at((p+q)/2,H/2,-.5),q-p,H,1.,'poly',*a[:1],tex=CON,skip='tb',dens=.6); r.solid(F.at((p+q)/2,H/2,-.5),q-p,H,1.)
    [r.block(F.at(x,(oh+H)/2,-.5),op,H-oh,1.,'poly',a[0],tex=CON,skip='t',dens=.5) for x in xs]; r.solid(F.at(-8,(oh+H)/2,-.5),58,H-oh,1.); rib=lambda c_:(lambda X,Y,c,p,q:np.ones((q,p,3))*hexc(c_)*(.7+.36*((Y*c['H']*1.6)%1>.4))[...,None])
    for x,c_ in((-26,'8a9196'),(10,'b5662c')): r.flat(F.at(x,oh/2,-.7),op,oh,'steel',c_,tex=rib(c_),dens=.8); r.solid(F.at(x,oh/2,-.7),op,oh,.6); tags(r,F.at(x,0,-.6),op-1,8.,int(x)+60,3)
    r.block(F.at(29,6,-.1),12,8,.3,'poly','ffffff',tex=image(pic(91,240,160)),dens=.8); r.wins=getattr(r,'wins',[])+[(F.at(29,6,0),11,7)]; r.block(F.at(0,14.6,.3),70,4.2,.6,'poly','8f3a2c',skip='k',dens=.6); r.letters(F.at(-6,13.6,.62),'TIRES  •  BRAKES  •  MUFFLERS','Oswald:bold',2.2,.12,'poly','f6ecd0',dens=.9); r.letters(F.at(29,13.6,.62),'FLAT FIX','Oswald:bold',2.2,.12,'poly','ffd35a',dens=.9)
    r.flat(UP(O.at(-8,.1,-2)),34,42,'poly','55575a',tex=CON,dens=.6); [r.flat(G.at(0,H/2,0),w,H,'poly','9aa09a',tex=CON,dens=.4) for G,w in((Frame((-8,0,-22)),34),(Frame((-25,0,-2),RY(pi/2)),42),(Frame((9,0,-2),RY(-pi/2)),42))]; r.flat(Frame((-8,H-.6,-2),RX(pi/2)),34,42,'poly','7f8280',dens=.2); [r.block(O.at(-8+s*5.4,7,-4),1.4,14,1.4,'steel','c2362a',dens=.5) for s in(-1,1)]; r.block(O.at(-8,8.2,-4),10,.5,12,'steel','2f3337',dens=.5); r.panel(Frame((-8,H-.7,-4),RX(pi/2)),18,1.4,'fff3dc',30); r.bulb((-8,12,4),'fff0d6',32,1.2)
    q=np.random.default_rng(4); [[r.lathe(UPZ(O.at(x,k*1.2,z)),[(1.9,0),(1.9,1.1),(1.05,1.1)],'poly','1b1c1e',n=16,dens=.5) for k in range(int(q.integers(3,7)))] for x,z in((21.5,22.6),(34,22.8),(-36,23))]; [r.solid(O.at(*p),*s) for p,s in(((0,H/2,Z0),(W,H,1.4)),((X0,H/2,-2),(1.4,H,D)),((X1,H/2,-2),(1.4,H,D)),((0,H,-2),(W,1.,D)))]; r.bulb(tuple(F([0,12,6])),'ffd9a0',40,1.2,night=True); end(r,[((-60,22,70),(0,7,0),52),((-6,6,50),(-8,6,0),60),((60,50,60),(0,6,0),50),((26,6,50),(22,8,10),60)],B,7.,2); return r
# ------------------------------------------------------------------ the scrapyard of WILLETS POINT
NZ_=np.random.default_rng(77).normal(size=(128,128)).astype(F32)
def vn(u,v): # smooth noise from a table, about -1..1
    u,v=np.mod(u,128),np.mod(v,128); return cv2.remap(np.pad(NZ_,((0,2),(0,2)),'wrap'),u.astype(F32),v.astype(F32),cv2.INTER_LINEAR)*.8
def fbm(u,v): return .55*vn(u,v)+.28*vn(u*2.1+7,v*2.1+3)+.17*vn(u*4.3+1,v*4.3+9)
def rusty(col,k,much=.0): # paint that comes off: at the edges and in a few large patches
    c0=hexc(col)
    def t(X,Y,c,a,b):
        x,y=X*c['W'],Y*c['H']; e=np.minimum(np.minimum(x,c['W']-x),np.minimum(y,c['H']-y)); n=fbm(x*.16+k*3.1,y*.16+k*1.7)+.12*vn(x*1.4,y*1.4+k); m=np.clip((n-.42+much+.42*np.exp(-np.abs(e)/.35))*4.5,0,1)[...,None]
        r=np.array([.36,.19,.10])*(.72+.5*(fbm(x*.9,y*.9)+.5))[...,None]; paint=c0*(.86+.12*fbm(x*.3+5,y*.3+k))[...,None]; return np.clip(paint*(1-m)+r*m,0,1)
    return t
def wreck_(r,F,col,k,sq=1.): # an old body without wheels, more or less flat
    L,W_=15.5,6.4; t=rusty(col,k); h=2.9*sq; g=.3; dk='101315'
    r.block(F.at(0,g+h/2,0),L,h,W_,'steel',col,tex=t,dens=.8); r.block(F.at(5.3,g+h+.12,0),4.3,.3,W_-.9,'steel',col,tex=t,skip='b',dens=.7); r.block(F.at(-6.,g+h+.1,0),2.8,.26,W_-.9,'steel',col,tex=t,skip='b',dens=.6)
    c=2.2*sq; P=lambda x,y,z:F([x,g+h+y,z]); w=W_/2-.3; w2=W_/2-.95; a,b,a2,b2=-4.7,3.2,-3.1,1.1
    for s in(-1,1): r.add(np.array([[P(a,0,s*w),P(b,0,s*w)],[P(a2,c,s*w2),P(b2,c,s*w2)]]),'steel',dk,out=F([0,2,s*900]),dens=.5)
    r.add(np.array([[P(b,0,-w),P(b,0,w)],[P(b2,c,-w2),P(b2,c,w2)]]),'steel',dk,out=F([900,300,0]),dens=.5); r.add(np.array([[P(a,0,-w),P(a,0,w)],[P(a2,c,-w2),P(a2,c,w2)]]),'steel',dk,out=F([-900,300,0]),dens=.5); r.block(F.at((a2+b2)/2,g+h+c+.08,0),b2-a2+.5,.24,2*w2+.3,'steel',col,tex=t,dens=.7)
    for s in(-1,1):
        for x0,x1 in((a,a2),(b,b2),(-.9,-.9)): p,q=np.array(P(x0,0,s*w)),np.array(P(x1,c,s*w2)); r.tube(np.array([p,q]),.2,'steel',col,n=3)
    for x in(-5.,4.9): [r.lathe(Frame(F([x,g+h*.34,s*(W_/2+.02)]),F.R@RY(0 if s>0 else pi)),[(1.55*min(1,sq+.15),0),(0,.02)],'steel','0b0d0e',n=9,dens=.4) for s in(-1,1)]
    for x,cc in((L/2+.03,'b9bcb8'),(-L/2-.03,'7a2a20')): r.block(F.at(x,g+h*.3,0),.4,h*.22,W_*.96,'steel','8d9193',dens=.5); [r.block(F.at(x,g+h*.66,s*2.35),.14,h*.26,1.1,'steel',cc,dens=.6) for s in(-1,1)]; r.block(F.at(x,g+h*.66,0),.1,h*.24,3.2,'steel','1c1f21',dens=.5)
WC=['8a3b2a','3f5f78','b08a3a','6b7a5a','8f8f8a','5a3a30','c2b9a2','35506a','7a2f36','4a6a62']
def pile_(name,seed,rows):
    r=Room(PRE+name,eye=(0,30,60)); B=Far(); q=np.random.default_rng(seed)
    for (x,z,n) in rows:
        y=0.
        for j in range(n): sq=q.uniform(.45,.8) if j<n-1 else q.uniform(.75,1.); wreck_(r,O.at(x+q.uniform(-.7,.7),y,z+q.uniform(-.3,.3),RY(q.uniform(-.09,.09)+(pi if q.random()<.4 else 0))),WC[q.integers(10)],q.integers(1,60),sq); y+=2.9*sq+2.2*sq+.4
        r.solid(O.at(x,y/2,z),15.8,y,6.8); B.box(x-7.9,x+7.9,z-3.3,z+3.3,0,y)
    end(r,CAM(46,18,24),B,7.,1); return r
def pile_a(): return pile_('pile_a',5,((-17,-3.7,4),(0,-3.7,5),(17,-3.7,3),(-17,3.9,3),(0,3.9,2),(17,3.9,4)))
def pile_b(): return pile_('pile_b',11,((-9,-3.7,3),(9,-3.7,2),(-9,3.9,1),(9,3.9,4)))
def cube_tex(k): # sheets pressed into one another
    def t(X,Y,c,a,b):
        x,y=X*c['W'],Y*c['H']; w=1.1*fbm(x*.35+k*5.,y*.5+k*2.); u=y*1.5+w*2.2+.25*vn(x*1.3+k,y*.4); l=np.floor(u); f=u-l; pal=np.array([hexc(v) for v in(WC[k%10],WC[k%10],'7b8082',WC[(k*3+1)%10],'5a4a40','9a9d9a')]); q=(np.mod(l*7+k*3+np.floor(x*.35+l*1.7),6)).astype(int); im=pal[q]*(.45+.75*np.sin(np.clip(f,0,1)*pi)**.6)[...,None]*(.85+.3*fbm(x*1.1,y*2.+k))[...,None]; return np.clip(im,0,1)
    return t
def cubes(): # what is left of cars
    r=Room(PRE+'cubes',eye=(0,20,40)); B=Far(); q=np.random.default_rng(7); n=0
    for z in(-5.6,0,5.6):
        for x in(-11,-5.4,.2,5.8,11.4):
            for j in range(int(q.integers(1,4)) if z<5 else int(q.integers(0,3))): n+=1; r.box(O.at(x+q.uniform(-.2,.2),2.5+j*5.05,z+q.uniform(-.2,.2),RY(q.uniform(-.06,.06))),5.1,5.,5.1,.3,'steel','8a8d8a',tex=cube_tex(n),dens=.8)
    r.solid(O.at(0,5,-2.8),28.4,10,11.4); r.solid(O.at(0,2.5,5.6),28.4,5,5.4); B.box(-14,14,-8.4,2.8,0,10); B.box(-14,14,2.8,8.4,0,5); end(r,CAM(32,14,18),B,8.,1); return r
def press(): # the crusher: a box open to the top and to the front, its plate and its lid move (module Scrap)
    r=Room(PRE+'press',eye=(0,8,0)); B=Far(); Y='c98a1f'; G_='3f464b'; W,D,H=26.,14.,11.
    for z in(-D/2,D/2): r.block(O.at(0,H/2,z),W+3,H,1.4,'steel',Y,tex=rusty(Y,3),dens=.7); [r.block(O.at(x,H/2,z*1.12),1.2,H+.6,1.2,'steel',G_,dens=.5) for x in np.linspace(-W/2,W/2,6)]; r.solid(O.at(0,H/2,z),W+3,H,2.4)
    r.block(O.at(0,.3,0),W+2,.6,D,'steel','2e3336',dens=.5); r.block(O.at(W/2+1,H/2,0),2.,H,D+1.4,'steel',Y,tex=rusty(Y,5),dens=.6); r.solid(O.at(W/2+1,H/2,0),2,H,D+1.4)
    r.block(O.at(W/2+9,4.4,0),13,8.8,11,'steel','56616a',tex=RIB('56616a'),dens=.6); r.solid(O.at(W/2+9,4.4,0),13,8.8,11); r.block(O.at(W/2+9,9.2,0),13.6,.8,11.6,'steel',G_,dens=.4); [r.lathe(UPZ(O.at(W/2+6+i*2.4,9.5,-3)),[(.7,0),(.7,4.4),(.5,4.4)],'steel','2a2d2f',n=12,dens=.5) for i in range(2)]
    for z in(-3.4,3.4): r.lathe(Frame((W/2+2.4,6,z),RY(pi/2)),[(1.1,-1),(1.1,2.6)],'steel','b9bec1',n=14,dens=.5)
    r.block(O.at(0,6.4,D/2+1.9),22,3.6,.4,'poly','2a2f33',dens=.7); r.letters(O.at(0,5.3,D/2+2.12),'WILLETS POINT AUTO','Oswald:bold',2.2,.1,'poly','f2c24a',dens=1.); r.block(O.at(-W/2-1.6,H+1.2,0),1.2,1.2,D+3,'steel',G_,dens=.4); r.bulb((0,H+3,0),'ffd9a0',34,1.2,night=True); B.box(-W/2-1.5,W/2+2,-D/2-1,D/2+1,0,H); B.box(W/2+2.5,W/2+15.5,-5.5,5.5,0,9.6); end(r,[((-30,20,34),(2,4,0),50),((0,26,18),(0,2,0),60),((34,16,34),(8,4,0),50),((0,6,38),(0,5,0),50)],B,9.,1); return r
def mag(): # the crane that carries cars: a bridge on four legs, the trolley and the magnet move
    r=Room(PRE+'mag',eye=(0,30,60)); B=Far(); Y='b8452c'; G_='3f464b'; H=38.; L=96.
    def bar(a,b,w,col=Y,d=None): a,b=np.array(a,float),np.array(b,float); l=np.linalg.norm(b-a); z=(b-a)/l; x=np.cross([0,1.,0],z); x=np.array([1.,0,0]) if np.linalg.norm(x)<.05 else x/np.linalg.norm(x); r.block(Frame((a+b)/2,np.stack([x,np.cross(z,x),z],1)),w,d or w,l,'steel',col,tex=rusty(col,4),dens=.4)
    for x in(-L/2,L/2):
        for z in(-11,11): bar((x,0,z),(x,H,z*.45),1.8); r.solid(O.at(x,H/2,z*.8),2.2,H,3.); r.block(O.at(x,.8,z),3.,1.6,3.6,'steel',G_,dens=.4)
        bar((x,14,-9.4),(x,14,9.4),1.2); B.box(x-1,x+1,-9,9,0,H)
    for z in(-4.6,4.6): bar((-L/2-3,H+1.4,z),(L/2+3,H+1.4,z),1.4,Y,2.8)
    for i in range(17): x=-L/2+i*L/16; bar((x,H+2.4,-4.6),(min(x+L/16,L/2),H+2.4,4.6),.4,G_)
    B.box(-L/2-3,L/2+3,-5.3,5.3,H,H+2.8); r.bulb((-20,H-1,0),'fff0d0',46,1.4,night=True); end(r,[((-70,24,70),(0,18,0),56),((60,60,60),(0,20,0),56),((0,6,60),(0,26,0),70),((-48,8,30),(20,20,0),66)],B,6.,1); return r
# ------------------------------------------------------------------ R157: the inner streets of QUEENS
def terr_(name,cols,corn,doors,awns,seed): # five attached houses of brick under one cornice line, bays, stoops, awnings; the ends are bare walls
    r=Room(PRE+name,eye=(0,30,100)); B=Far(); n,w,h=5,21.,23.; W=n*w; X0,X1,Z0,Z1=-W/2,W/2,-22,16; q=np.random.default_rng(seed); S=sides(X0,X1,Z0,Z1); foot(r,X0,X1,Z0,Z1,1.5,'9b958a',CON); r.solid(O.at(0,h/2,(Z0+Z1)/2),W,h,Z1-Z0); r.solid(O.at(0,h/2,Z1+1.1),W-6,h,2.2)
    for k in(1,3): r.flat(S[k][0].at(0,h/2,0),Z1-Z0,h,'poly',cols[0 if k==3 else (n-1)%len(cols)],tex=BRK,dens=.6); r.block(S[k][0].at(0,h+.3,-.4),Z1-Z0,1.8,.9,'poly','8a8276',skip='b',dens=.3)
    r.flat(UP(O.at(0,h-.1,(Z0+Z1)/2)),W,Z1-Z0,'poly','5b5a57',tex=AS,dens=.14); B.box(X0,X1,Z0,Z1,0,h+1.2)
    for i in range(n):
        xc=X0+w*(i+.5); c=cols[i%len(cols)]; F=O.at(xc,0,Z1); K=O.at(xc,0,Z0,RY(pi)); r.flat(F.at(0,h/2,0),w,h,'poly',c,tex=BRK,dens=.6); r.flat(K.at(0,h/2,0),w,h,'poly','8d7a68',tex=BRK,dens=.4)
        G=O.at(xc-4.6,0,Z1+2.4) # the bay, two storeys
        r.flat(G.at(0,h/2,0),9.6,h,'poly',c,tex=BRK,dens=.6); [r.flat(Frame(G([e*4.8,h/2,-1.2]),RY(e*pi/2)),2.4,h,'poly',c,tex=BRK,dens=.5) for e in(-1,1)]; r.block(G.at(0,.7,.1),10.,1.4,.5,'poly','9b958a',tex=CON,skip='kb',dens=.4); r.block(G.at(0,12.4,.12),9.8,.7,.4,'poly','d9d0bd',skip='k',dens=.4)
        for y in(7.4,17.6): [win(r,G.at(x,y,.04),3.5,6.,seed*31+i*7+int(y)+int(x),fr='f1ede4',lin_='d8d0c0') for x in(-2.3,2.3)]
        win(r,F.at(5.6,17.6,.04),3.5,6.,seed*17+i,fr='f1ede4',lin_='d8d0c0',ac=q.random()<.4); door(r,F.at(5.6,2.4,0),3.8,7.6,doors[i%len(doors)],'ece8de',lights=False); r.block(F.at(5.6,1.2,2.4),6.6,2.4,4.8,'poly','a49b8c',tex=CON,skip='kb',dens=.5); r.solid(F.at(5.6,1.2,2.4),7,2.4,4.8); steps_(r,F.at(5.6,0,4.8),5.6,4,1.2,'a49b8c',.5); r.solids.pop()
        for e in(-1,1): [r.block(F.at(5.6+e*3.1,3.9,z),.16,3.,.16,'steel','2a2d30',skip='tb',dens=.3) for z in np.arange(.8,9.6,1.7)]; r.block(F.at(5.6+e*3.1,5.3,4.8),.24,.24,9.2,'steel','2a2d30',dens=.3)
        a=awns[i%len(awns)]
        if a: x,y,ww=5.6,11.2,6.4; r.add(np.array([[F([x-ww/2,y-1.6,3.6]),F([x+ww/2,y-1.6,3.6])],[F([x-ww/2,y+.4,.2]),F([x+ww/2,y+.4,.2])]]),'poly',a,out=F([0,900,300]),tex=lambda X,Y,c_,p,k,a=a:np.where((((X*c_['W']/1.1)%2)<1)[...,None],hexc(a),hexc('f0ece2')),dens=.8); r.add(np.array([[F([x-ww/2,y-2.3,3.6]),F([x+ww/2,y-2.3,3.6])],[F([x-ww/2,y-1.6,3.6]),F([x+ww/2,y-1.6,3.6])]]),'poly',a,out=F([0,0,900]),dens=.6)
        r.block(F.at(0,h+.2,1.3),w,1.5,3.4,'poly',corn[i%len(corn)],skip='k',dens=.5); r.block(F.at(0,h-1.,.7),w,.9,1.8,'poly',corn[i%len(corn)],skip='k',dens=.4); [r.block(F.at(-w/2+1.5+j*3.,h-1.1,1.4),.7,1.4,1.5,'poly',corn[i%len(corn)],skip='k',dens=.3) for j in range(7)]; r.block(F.at(-w/2,h+.7,-19),.8,2.2,38,'poly','8a8276',skip='b',dens=.2) if i else None
        for y in(7.,17.): [win(r,K.at(x,y,.04),3.4,5.6,seed*13+i*3+int(x)+int(y),fr='d9d4c8',lin_='b9b2a4') for x in(-5.4,4.6)]
        if q.random()<.6: r.block(O.at(xc+q.uniform(-5,5),h+1.4,q.uniform(-14,4)),3.,3.,3.,'poly',['8f3f30','9aa09d'][q.integers(2)],tex=BRK if q.random()<.5 else None,dens=.4)
    r.bulb(tuple(O.at(-W/4,9,Z1+7)([0,0,0])),'ffd9a0',30,1.,night=True); r.bulb(tuple(O.at(W/4,9,Z1+7)([0,0,0])),'ffd9a0',30,1.,night=True); B.box(X0,X1,Z1,Z1+1.5,0,h,False); end(r,CAM(104,26,40),B,5.5,2); return r
def terr_a(): return terr_('terr_a',['b08a5e','a87f55'],['e2d9c6','6d7f78','e2d9c6','8a4a38','e2d9c6'],['7a2a24','2a4258','1f3a30','4a3526'],['2f6b4f',None,'8c2f2a'],41)
def terr_b(): return terr_('terr_b',['8a4436','7b4a3c','93523f'],['4a6158','d9d0bd','7f6a4c','d9d0bd','3f4a52'],['1f3a30','7a2a24','3b3f44'],[None,'2a4a6a','2f6b4f'],57)
def garages(): # a row of seven one-car garages in the alley behind the houses
    r=Room(PRE+'garages',eye=(0,20,60)); B=Far(); n,w,h=7,12.,10.; W=n*w; X0,X1,Z0,Z1=-W/2,W/2,-10,10; S=sides(X0,X1,Z0,Z1); walls(r,X0,X1,Z0,Z1,0,h,'94695a',BRK,only=(1,2,3)); r.flat(UP(O.at(0,h,0)),W,20,'poly','5f5d59',tex=AS,dens=.14); B.box(X0,X1,Z0,Z1,0,h+.8); F=S[0][0]; C_=['6f7f86','8a3b2f','d6d0c2','3f5a48','6f7f86','b98a3a','4a5560']; rib=lambda c_:(lambda X,Y,c,p,q:np.ones((q,p,3))*hexc(c_)*(.72+.34*((Y*c['H']*1.1)%1>.3))[...,None])
    [r.block(G.at(0,h+.3,-.3),ww,1.2,.8,'poly','a8a294',dens=.3) for G,ww in S]; r.block(F.at(0,h-1.1,-.3),W,2.2,.7,'poly','94695a',tex=BRK,skip='t',dens=.5)
    for i in range(n+1): r.block(F.at(-W/2+i*w,h/2,-.3),1.6 if 0<i<n else 2.,h,.7,'poly','94695a',tex=BRK,skip='tb',dens=.5)
    for i in range(n):
        G=F.at(-W/2+(i+.5)*w,0,-.55); r.flat(G.at(0,4.,0),w-1.4,7.9,'steel',C_[i],tex=rib(C_[i]),dens=.8)
        if i in(1,4,5): tags(r,G.at(0,0,.08),w-2.4,7.,60+i*3,2)
    tags(r,S[1][0],18,8,91,3); tags(r,S[3][0],18,8,97,3); r.block(F.at(0,h+1.,.3),1.2,.5,1.6,'steel','2a2d30',dens=.4); r.bulb(tuple(F([0,h-.4,3.])),'ffe0b0',34,1.1,night=True); end(r,CAM(84,14,22),B,6.,1); return r
def yards(): # what lies between the backs of two rows: fences, washing on the line, a shed, a table
    r=Room(PRE+'yards',eye=(0,20,50)); B=Far(); W=105.; q=np.random.default_rng(12); FC=['8a6a48','7a5f45','96907f']
    def fence(F,L,c): r.block(F.at(0,2.6,0),L,5.2,.3,'wood',c,tex=lambda X,Y,k,p,q_:np.ones((q_,p,3))*hexc(c)*(.62+.42*((X*k['W']*1.4)%1>.12)*(.9+.1*np.sin(np.floor(X*k['W']*1.4)*7.7)))[...,None],skip='b',dens=.6)
    fence(O.at(0,0,0),W,FC[0]); r.solid(O.at(0,2.6,0),W,5.2,.8); B.box(-W/2,W/2,-.2,.2,0,5.2)
    for i in range(6):
        x=-W/2+i*21.
        for s in(-1,1): fence(O.at(x,0,s*7.,RY(pi/2)),13.4,FC[(i+(s>0))%3]); B.box(x-.2,x+.2,min(0,s*13.6),max(0,s*13.6),0,5.2)
    for x,z in((-42,5),(0,-6),(21,6)): # washing
        [r.block(O.at(x+e*7,4.,z),.22,8,.22,'steel','8a8f92',skip='b',dens=.3) for e in(-1,1)]; r.block(O.at(x,7.6,z),14,.07,.07,'steel','e8e4da',dens=.2); a=-5.6
        while a<4.6: b=q.uniform(1.8,4.2); H_=q.uniform(2.4,4.6); r.block(O.at(x+a+b/2,7.5-H_/2,z),b,H_,.08,'poly',['f1ede4','a9c1d6','d98a7a','f1ede4','e0c46a','8fb08a'][q.integers(6)],dens=.5); a+=b+.5
    for x,z,c in((-22,-7,'6f7f6a'),(42,-7,'8a5a48')): r.block(O.at(x,3.4,z),8,6.8,7,'wood',c,tex=boards_(c,.8,False),skip='b',dens=.6); r.block(O.at(x,7.1,z),9,.5,8,'poly','4a4a48',dens=.4); r.block(O.at(x,2.8,z+3.6),3,5.6,.2,'wood','e4dfd2',skip='b',dens=.5); B.box(x-4,x+4,z-3.5,z+3.5,0,7.2); r.solid(O.at(x,3.4,z),8,6.8,7)
    for x,z in((-21,7),(42,7)): r.block(O.at(x,2.6,z),6,.3,3,'wood','8a6a48',dens=.6); [r.block(O.at(x,1.5,z+e*2.6),6,.25,1.1,'wood','8a6a48',dens=.5) for e in(-1,1)]; [r.block(O.at(x+e*2.2,1.3,z),.3,2.6,4.4,'wood','6a4f36',dens=.4) for e in(-1,1)]
    r.lathe(UPZ(O.at(2,0,7)),[(5.4,0),(5.6,2.6),(5.2,2.6),(5.1,2.1),(0,2.1)],'poly','4f8fb8',n=20,dens=.5); beds(r,-50,-34,-11.6,5); beds(r,24,38,11.4,8); end(r,[((-60,30,50),(0,2,0),52),((20,6,30),(0,3,0),62),((60,44,-50),(0,2,0),50),((0,60,40),(0,0,0),56)],B,6.,1); return r
def school(): # P.S. 118: three floors of brick and limestone with a flag over the door
    r=Room(PRE+'school',eye=(0,40,140)); B=Far(); kw=dict(first=4.,first0=4.6,FH=12.4,bay=11.,ww=7.2,wh=7.6,cor=1.4,parapet=3.); [mass(r,cx,cz,w,d,0,H,'red',sd,belts=((2.2,1.4),(H-3.,1.4)),**kw) for cx,cz,w,d,H,sd in((-44,-6,54,44,41,3),(44,-6,54,44,41,4),(0,-2,34,52,45,5))]; [B.box(cx-w/2,cx+w/2,cz-d/2,cz+d/2,0,H+3) for cx,cz,w,d,H in((-44,-6,54,44,41),(44,-6,54,44,41),(0,-2,34,52,45))]
    F=O.at(0,0,24); r.block(F.at(0,8.,.8),18,16,1.8,'poly','d8ceb8',tex='ph:Bricks075A:11:0:.4',skip='kb',dens=.5); r.block(F.at(0,16.6,1.2),20,1.4,2.8,'poly','d8ceb8',skip='k',dens=.5); [door(r,F.at(x,2.,1.7),4.2,9.,'2f5a48','efe9da',lights=False) for x in(-4.6,0,4.6)]; r.block(F.at(0,1.,5.),20,2.,8.,'poly','b5ab9a',tex=CON,skip='kb',dens=.5); r.solid(F.at(0,1.,5.),20,2.,8.); steps_(r,F.at(0,0,9.),18,4,1.4,'b5ab9a',.42)
    r.letters(F.at(0,13.4,1.76),'PUBLIC SCHOOL 118','Oswald:bold',1.7,.12,'poly','2a2d30',dens=1.); r.lathe(UPZ(O.at(-14,0,34)),[(.34,0),(.2,38),(0,38.4)],'steel','c9ccce',n=8,dens=.3); r.block(O.at(-9.4,34.6,34),9,5.,.1,'poly','ffffff',tex=lambda X,Y,c,p,q_:np.where((Y>.46)[...,None]&(X<.42)[...,None],hexc('2a3f73'),np.where(((Y*13)%2<1)[...,None],hexc('b8302e'),hexc('f1ede4'))),dens=.9)
    beds(r,-68,-24,18.4,3); beds(r,24,68,18.4,4); [r.bulb(tuple(F([e*7,11,4])),'ffd9a0',34,1.2,night=True) for e in(-1,1)]; end(r,CAM(142,46,60),B,5.,2); return r
ALL=dict(tudor=tudor,manor=manor,manor2=manor2,stone=stone,stone2=stone2,carriage=carriage,crane=crane,ship=ship,fam_a=fam_a,fam_b=fam_b,fam_c=fam_c,garden=garden,deli=deli,auto=auto,stack_a=stack_a,stack_b=stack_b,can=can,can_open=can_open,pile_a=pile_a,pile_b=pile_b,cubes=cubes,press=press,mag=mag,terr_a=terr_a,terr_b=terr_b,garages=garages,yards=yards,school=school); FAR=list(ALL)
def together(names,out):
    M,P=[],{}
    for i,n in enumerate(names):
        z=np.load(f'/home/claude/rooms/out/{PRE}{n}_far.npz'); M.append((f'F{i+1:02d}',z['v']+np.array([200.*(i+1),0,0]),z['f'],z['n'],z['t'],i)); P[i]=z['page']
        if len(z['lf']): M.append((f'L{i+1:02d}',z['lv']+np.array([200.*(i+1),0,0]),z['lf'],z['ln'],np.zeros((len(z['lv']),2)),None))
    K3.write(out,M,P,q=88); import os; print('together',len(M),os.path.getsize(out)//1024,'KB')
if __name__=='__main__':
    if TODO and TODO[0]=='together': together(TODO[2:],TODO[1])
    else: [ALL[n]() for n in TODO]
