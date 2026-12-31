"""R153: the houses round Central Park, the stone railway viaduct between the city and the suburb, the water tower on the hill.
Front to +z, y=0 is the pavement. python3 parkrow.py twin mans slab brick glass deco modern span gate watertower together [--quick]"""
import sys; quick='--quick' in sys.argv; MINE=[a for a in sys.argv[1:] if not a.startswith('-')]; FAST=quick; sys.argv=['x']+(['--quick'] if quick else [])
sys.path[:0]=['/home/claude/ai-startup-sit/tools/rooms','/home/claude/rooms']
import redwater as RW
from redwater import *
quick=FAST; RW.quick=quick; PRE='pk_'
LIME='ph:Travertine009:16:0:.25'; GRAN='ph:Bricks075A:13:0:.55'
PAL={'lime':('d8ccb2',LIME,'c9bb9c'),'tan':('c2a57c','ph:Bricks076A:9:0:.3','d8ccb2'),'red':('8f5442','ph:Bricks076A:9:0:.5','d3c5a8'),'brown':('7d5a47','ph:Bricks076A:9:0:.4','c9b795'),'cream':('cdbb98','ph:Bricks076A:9:0:.25','e0d6bf'),'gray':('8f8b84','ph:Bricks076A:9:0:.2','cfc8ba')}
S_=7. # pixels a stud of a painted front
def pane(seed,w,h): return cv2.resize(pic(seed,60,84).astype(F32),(w,h),interpolation=cv2.INTER_AREA)
def front(r,F,w,h,wall,y0=0.,FH=11.4,first=6.,bay=9.4,ww=4.2,wh=6.4,seed=1,glass=None,piers=False,belts=(),lit_=True):
    """one side of a house: F is the middle of its foot. The windows are painted, the light on them is counted"""
    col,tx,lin_=PAL[wall] if wall in PAL else (wall,CON,'b9b3a8'); q=np.random.default_rng(int(seed)); W,H=int(w*S_),int(h*S_); X,Y=np.meshgrid((np.arange(W)+.5)/S_,(np.arange(H)+.5)/S_); a=tx.split(':'); im=tilephoto(a[1],X+q.uniform(0,9),Y+q.uniform(0,9),float(a[2]),1/S_); im=(im/np.maximum(photo(a[1])[2],.02)*hexc(col)).astype(F32)
    n=max(1,int(round((w-3)/bay))); st=(w-3)/n; m=int((h-first-1.5)//FH)
    P=lambda v:int(round(v*S_)); L=np.array(hexc(lin_),F32); D=np.array([.16,.17,.19],F32)
    def rect(x0,x1,yb,yt,c,k=1.): im[max(0,H-P(yt)):max(0,H-P(yb)),max(0,P(x0)):P(x1)]=np.array(c,F32)*k
    if glass:
        im[:]=np.array(hexc(glass),F32)*(.8+.2*np.sin(X*.05+Y*.013))[...,None]
        for k in range(int(h//FH)+1):
            for i in range(n):
                g=.9+.17*q.random(); x0=1.5+i*st; yb=k*FH; rect(x0+.2,x0+st-.2,yb+1.6,yb+FH-.2,np.clip(np.array(hexc(glass))*g+(.05 if q.random()<.16 else 0),0,1)); r.wins=getattr(r,'wins',[])
                if lit_ and q.random()<.55: r.wins.append((F.at(-w/2+x0+st/2,yb+FH/2+.6,0),st*.8,FH*.62))
            rect(0,w,k*FH,k*FH+1.3,hexc('5d666c'),1.)
        for i in range(n+1): rect(1.5+i*st-.22,1.5+i*st+.22,0,h,hexc('c3cacd'))
        rect(0,1.4,0,h,hexc('9aa3a8')); rect(w-1.4,w,0,h,hexc('9aa3a8'))
    else:
        for yb,t in belts: rect(0,w,yb,yb+t,L*1.02); rect(0,w,yb-.35,yb,L*.55)
        for i in range(n):
            tr=(i%4==1 and n>5); wd=ww*(1.55 if tr else 1.); x=1.5+(i+.5)*st
            if piers: rect(x-st/2-.9,x-st/2+.9,first,h,np.array(hexc(col),F32)*1.18); rect(x-st/2+.9,x-st/2+1.25,first,h,np.array(hexc(col),F32)*.62)
            for k in range(m):
                yb=first+k*FH; xx0,xx1=x-wd/2,x+wd/2
                if xx0<.6 or xx1>w-.6: continue
                rect(xx0-.5,xx1+.5,yb-.7,yb,L); rect(xx0-.5,xx1+.5,yb-1.05,yb-.7,np.array(hexc(col),F32)*.55); rect(xx0-.35,xx1+.35,yb+wh,yb+wh+.8,L*.96)
                a0,a1,b0,b1=P(xx0),P(xx1),H-P(yb+wh),H-P(yb)
                if b0<0: continue
                g=pane(seed*131+i*17+k*5,a1-a0,b1-b0); im[b0:b1,a0:a1]=g*.92; im[b0:b0+max(1,P(.35)),a0:a1]*=.45; im[b0:b1,a0:a0+max(1,P(.2))]*=.5
                for t in ([.5] if not tr else [.27,.73]): c=int(a0+(a1-a0)*t); im[b0:b1,c-1:c+1]=[.85,.83,.78]
                if q.random()<.12: rect(x-1.2,x+1.2,yb-.1,yb+1.3,[.74,.76,.75]); rect(x-1.2,x+1.2,yb-.5,yb-.1,[.25,.25,.25])
                if lit_: r.wins=getattr(r,'wins',[]); r.wins.append((F.at(-w/2+x,yb+wh/2,0),wd,wh))
        im*=(1-.10*np.clip(1-Y[::1]/18.,0,1))[...,None]
    r.flat(F.at(0,h/2,0),w,h,'poly','ffffff',tex=image(np.clip(im,0,1)),dens=DN)
DN=.62
def mass(r,cx,cz,w,d,y0,y1,wall,seed,cor=2.2,parapet=2.4,roof='66645f',**k):
    for a,(x,z,ww_) in enumerate(((cx,cz+d/2,w),(cx+w/2,cz,d),(cx,cz-d/2,w),(cx-w/2,cz,d))): front(r,Frame((x,y0,z),RY(a*pi/2)),ww_,y1-y0,wall,seed=seed*10+a,first=k.get('first',4.) if y0>0 else k.get('first0',17.),**{q:v for q,v in k.items() if q not in('first','first0')})
    r.flat(UP(O.at(cx,y1,cz)),w,d,'poly',roof,tex='ph:Asphalt025C:12:0:.1',dens=.14); col=PAL[wall][2] if wall in PAL else '8f979b'
    for a,(x,z,ww_) in enumerate(((cx,cz+d/2,w),(cx+w/2,cz,d),(cx,cz-d/2,w),(cx-w/2,cz,d))):
        G=Frame((x,y1,z),RY(a*pi/2)); r.block(G.at(0,parapet/2-.3,-.4),ww_,parapet,.9,'poly',col,skip='b',dens=.3)
        if cor: r.block(G.at(0,-.7,cor/2-.1),ww_+cor*2,1.2,cor,'poly',col,skip='k',dens=.35); r.block(G.at(0,-1.9,cor*.28),ww_+cor,1.3,cor*.6,'poly',col,skip='k',dens=.35)
    r.boxes=getattr(r,'boxes',[]); r.boxes.append((cx-w/2,cx+w/2,y1+parapet,cz-d/2,cz+d/2,y0)); r.solid(O.at(cx,(y0+y1)/2,cz),w,y1-y0,d)
def base(r,w,d,h=15.6,col='d3c8b0',tx=LIME,awn='1f4a36',words='',two=True): # the stone foot: rusticated, tall windows, a door with an awning to the kerb
    z=d/2
    for a,(x,zz,ww_) in enumerate(((0,z,w),(w/2,0,d),(0,-z,w),(-w/2,0,d))):
        F=Frame((x,0,zz),RY(a*pi/2)); r.block(F.at(0,h/2,.3),ww_+1.2,h,.8,'poly',col,tex=tx,skip='kb',dens=.45); [r.block(F.at(0,y,.74),ww_+1.3,.16,.1,'poly','8b8371',skip='kb',dens=.3) for y in np.arange(2.6,h-1,2.6)]; r.block(F.at(0,h,.7),ww_+2.6,1.1,1.8,'poly',col,skip='k',dens=.4)
        n=int(ww_//13)
        for i in range(n):
            x_=(i-(n-1)/2)*ww_/n
            if a in(0,) and abs(x_)<8: continue
            if a==2 and i%2: continue
            r.flat(F.at(x_,7.4,.8),6.2,8.6,'poly','ffffff',tex=image(pic(a*31+i,100,140)),dens=.75); r.wins=getattr(r,'wins',[]); r.wins.append((F.at(x_,7.4,.8),6.2,8.6)); [r.block(F.at(x_+s*3.3,7.4,.95),.4,9.2,.4,'poly','2d3034',skip='kb',dens=.4) for s in(-1,1)]; r.block(F.at(x_,2.7,1.),7.6,.6,.9,'poly','b9ad93',skip='k',dens=.4)
            if a==0: hedge_(r,F.at(x_,0,2.2),7.)
    F=O.at(0,0,z+.7); r.flat(F.at(0,5.2,.12),7.4,10.4,'poly','ffffff',tex=image(scene(3,120,170,'')),dens=1.); r.P[-1]['emt']=.5; [r.block(F.at(s*4.4,5.8,.3),1.4,11.6,.8,'poly',col,tex=tx,skip='kb',dens=.5) for s in(-1,1)]; r.block(F.at(0,11.9,.5),11.4,1.6,1.3,'poly',col,skip='k',dens=.5); [r.block(F.at(x_,5.2,.2),.22,10.2,.25,'steel','b08d3f',skip='kb',dens=.5) for x_ in(-3.7,0,3.7)]
    aw=lambda p,q_:np.array(p); A=np.array([[F([-4.4,9.6,.4]),F([-4.4,9.2,13.6])],[F([0,11.4,.4]),F([0,11.,13.6])],[F([4.4,9.6,.4]),F([4.4,9.2,13.6])]])
    for i in(0,1): r.add(np.array([A[i],A[i+1]]),'poly',awn,out=F([(-1,1)[i]*300,900,0]),dens=.7)
    r.add(np.array([[F([-4.4,8.2,13.62]),F([4.4,8.2,13.62])],[F([-4.4,9.6,13.62]),F([4.4,9.6,13.62])]]),'poly',awn,out=F([0,0,900]),dens=.8); [r.add(np.array([[F([s*4.42,8.2,.4]),F([s*4.42,8.2,13.6])],[F([s*4.42,9.6,.4]),F([s*4.42,9.6,13.6])]]),'poly',awn,out=F([s*900,0,0]),dens=.7) for s in(-1,1)]
    if words: r.letters(F.at(0,8.5,13.7),words,'Oswald:bold',.9,.06,'poly','f0e2b8',dens=1.3)
    [r.lathe(UPZ(F.at(s*4.1,0,12.9)),[(.16,0),(.16,9.),(0,9.)],'steel','b08d3f',n=8,dens=.4) for s in(-1,1)]; r.block(F.at(0,.06,7),5.4,.12,13,'poly','6d2326',skip='b',dens=.5); r.bulb((0,9.4,z+4),'ffdca8',26,1.1,night=True); r.bulb((-w*.32,12,z+6),'ffdca8',30,.8,night=True); r.bulb((w*.32,12,z+6),'ffdca8',30,.8,night=True)
def hedge_(r,F,L): r.box(F.at(0,1.3,0),L,2.2,2.,.4,'poly','3f5f34',q=2,skip='b',dens=.5,tex=leaf('3f5f34',3)); r.block(F.at(0,.25,0),L+.8,.5,2.8,'poly','8b8371',skip='b',dens=.4)
def crown(r,cx,cz,y,s,col,roof='5f7f74'): # a stepped lantern with a copper cap
    for w,h in((26*s,7),(18*s,12)): r.block(O.at(cx,y+h/2,cz),w,h,w,'poly',col,skip='b',dens=.45); r.block(O.at(cx,y+h,cz),w+1.6,1.,w+1.6,'poly','d8ccb2',dens=.3); [r.flat(Frame((cx+math.sin(a)*(w/2+.06),y+h*.52,cz+math.cos(a)*(w/2+.06)),RY(a)),w*.34,h*.62,'poly','2b3238',dens=.4) for a in(0,pi/2,pi,-pi/2)]; y+=h+.5
    r.lathe(UPZ(O.at(cx,y,cz)),[(7.6*s,0),(7.8*s,1.2),(6.*s,5.),(3.*s,9.),(.5*s,11.),(.3,17.),(0,17.)],'steel',roof,n=20,dens=.5); r.tops=getattr(r,'tops',[]); r.tops.append((cx,cz,y-20,y+15,14*s))
def fin_(r,cam,dens=6.,pages=2):
    r.sky=(1.08,1.09,1.13); r.bake(dens=4. if quick else dens,pages=pages,rays=24 if quick else 70,bounces=1 if quick else 2,expo=1.08,tone=plain); r.out(); v=[r.view(a,b,f,900,640) for a,b,f in cam]
    if len(v)%2: v.append(np.zeros_like(v[0]))
    cv2.imwrite(f'/home/claude/rooms/out/{r.name}.png',np.vstack([np.hstack(v[i:i+2]) for i in range(0,len(v),2)])[...,::-1]); farbox(r)
def farbox(r,size=1024): # like far() of REDWATER, for bodies that stand on one another
    faces=[]; ex,ey,ez=np.eye(3)
    for x0,x1,y1,z0,z1,y0 in r.boxes:
        X,Z,Y=(x0+x1)/2,(z0+z1)/2,(y0+y1)/2; w,d,h=x1-x0,z1-z0,y1-y0
        for P,U,W_,N,a,b in(((X,Y,z1),ex,ey,ez,w,h),((X,Y,z0),-ex,ey,-ez,w,h),((x1,Y,Z),-ez,ey,ex,d,h),((x0,Y,Z),ez,ey,-ex,d,h),((X,y1,Z),ex,-ez,ey,w,d)): faces.append((np.array(P,float),U,W_,N,a,b))
    for cx,cz,y0,y1,s in getattr(r,'tops',[]):
        for N,U in((ez,ex),(-ez,-ex),(ex,-ez),(-ex,ez)): faces.append((np.array([cx,(y0+y1)/2,cz])+N*s*.7,U,ey,N,s*1.4,y1-y0))
    px=6.
    while True:
        sh=sorted(range(len(faces)),key=lambda i:-faces[i][5]); x=y=row=0; at={}; ok=True
        for i in sh:
            nx,ny=max(4,int(faces[i][4]*px)),max(4,int(faces[i][5]*px))
            if x+nx+4>size: x=0; y+=row+4; row=0
            if y+ny+4>size or nx+4>size: ok=False; break
            at[i]=(x+2,y+2,nx,ny); x+=nx+4; row=max(row,ny)
        if ok: break
        px*=.95
    page=np.zeros((size,size,3),np.uint8); V_,F_,N_,T_=[],[],[],[]
    for i,(P,U,W_,N,a,b) in enumerate(faces):
        x,y,nx,ny=at[i]; im=shoot(r,P,U,W_,N,a,b,px); page[y:y+ny,x:x+nx]=im; page[y-2:y,x:x+nx]=im[:1]; page[y+ny:y+ny+2,x:x+nx]=im[-1:]; page[y:y+ny,x-2:x]=im[:,:1]; page[y:y+ny,x+nx:x+nx+2]=im[:,-1:]
        c=lambda s_,t_:P+U*a/2*s_+W_*b/2*t_; uv=lambda s_,t_:((x+nx*(s_+1)/2)/size,(y+ny*(1-t_)/2)/size); g=len(V_); V_.extend([c(-1,-1),c(1,-1),c(1,1),c(-1,1)]); N_.extend([N]*4); T_.extend([uv(-1,-1),uv(1,-1),uv(1,1),uv(-1,1)]); F_.extend([(g,g+1,g+2),(g,g+2,g+3)])
    V_=np.array(V_,float);F_=np.array(F_);N_=np.array(N_,float);T_=np.array(T_,float); t=np.cross(V_[F_[:,1]]-V_[F_[:,0]],V_[F_[:,2]]-V_[F_[:,0]]); bad=(t*N_[F_[:,0]]).sum(1)<0; F_[bad]=F_[bad][:,::-1]
    q=np.random.default_rng(5); W2=[x for x in getattr(r,'wins',[]) if q.random()<.24]; W2=W2[:900]
    lv=np.array([F([sx*(w_/2-.1),sy*(h_/2-.1),.12]) for F,w_,h_ in W2 for sx,sy in((-1,-1),(1,-1),(1,1),(-1,1))]).reshape(-1,3); ln=np.array([F.R[:,2] for F,_,_ in W2 for _ in range(4)]).reshape(-1,3); lf=np.array([(4*i+a,4*i+b,4*i+c) for i in range(len(W2)) for a,b,c in((0,1,2),(0,2,3))],int).reshape(-1,3)
    cv2.imwrite(f'/home/claude/rooms/out/{r.name}_far.jpg',page[...,::-1]); np.savez(f'/home/claude/rooms/out/{r.name}_far.npz',v=V_,f=F_,n=N_,t=T_,page=page,lv=lv,ln=ln,lf=lf); print(r.name,'triangles',sum(len(p.get('fin',[0,[]])[1]) for p in r.P if 'fin' in p),'far',len(F_),'lit',len(lf),round(px,2),'px/stud')
def cam(w,h,d): return [((-w*1.1,h*.35,d+h*.75),(0,h*.45,0),52),((w*.42,7,d/2+44),(0,13,d/2),70),((w*.9,h*1.25,d+h*.7),(0,h*.6,0),48),((0,6.4,d/2+66),(0,18,d/2),68)]
def twin():
    r=Room(PRE+'twin',eye=(0,60,200)); w,d,h=150.,100.,198.; base(r,w,d,words='THE BELVOIR'); mass(r,0,0,w,d,0,h,'cream',1,belts=((15.6,1.2),(50,1.),(h-24,1.2))); mass(r,0,-8,w-30,d-34,h,h+24,'cream',2,cor=1.4)
    for s in(-1,1): mass(r,s*44,2,40,40,h,h+92,'cream',3+s,cor=1.6,bay=8.4); crown(r,s*44,2,h+92,1.1,'cdbb98')
    tank(r,(0,h+24,-12),1.1); fin_(r,cam(w,h+110,d)); return r
def mans():
    r=Room(PRE+'mans',eye=(0,60,200)); w,d,h=138.,96.,118.; base(r,w,d,col='b7a184',awn='5a1f26',words='ALTHORP HOUSE'); mass(r,0,0,w,d,0,h,'tan',11,belts=((15.6,1.2),(38,1.),(72,1.),(h-13,1.4)),cor=3.); SL='4a5058'
    y0,y1=h+1.2,h+34; a=7.5
    for x0,x1,z0,z1,Y0,Y1 in((-w/2,w/2,-d/2,d/2,y0,y1),):
        lo=[(x0,z1),(x1,z1),(x1,z0),(x0,z0)]; hi=[(x0+a,z1-a),(x1-a,z1-a),(x1-a,z0+a),(x0+a,z0+a)]
        for i in range(4):
            j=(i+1)%4; p=np.array([[(lo[i][0],Y0,lo[i][1]),(lo[j][0],Y0,lo[j][1])],[(hi[i][0],Y1,hi[i][1]),(hi[j][0],Y1,hi[j][1])]],float); r.add(p,'poly',SL,out=p.mean((0,1))*np.array([99,1,99]),tex=slates_(SL),dens=.5)
        r.flat(UP(O.at(0,Y1,0)),w-2*a,d-2*a,'poly','5b5a57',dens=.12)
    for ai,(L,D_) in enumerate(((w,d),(d,w),(w,d),(d,w))):
        n=int((L-20)//13)
        for i in range(n):
            x=(i-(n-1)/2)*(L-20)/n; G=Frame((0,0,0),RY(ai*pi/2)).at(x,h+9.,D_/2-1.6); r.block(G.at(0,2,-2.6),6.4,10.,7.,'poly','c9b795',skip='kb',dens=.45); r.flat(G.at(0,1.6,.95),4.,7.,'poly','ffffff',tex=image(pic(i+ai*9,60,90)),dens=.7); r.wins.append((G.at(0,1.6,.95),4.,7.)); A=np.array([[G([-3.9,7,1.2]),G([3.9,7,1.2])],[G([0,10.6,1.2]),G([0,10.6,1.2])]]); r.add(A,'poly','d8ccb2',out=G([0,8,900]),dens=.5); [r.add(np.array([[G([s*3.9,7,1.4]),G([s*3.9,7,-7])],[G([0,10.6,1.4]),G([0,10.6,-7])]]),'poly',SL,out=G([s*300,400,0]),dens=.35) for s in(-1,1)]
    for sx in(-1,1): # round corner turrets with a cone
        T=UPZ(O.at(sx*(w/2-4),0,d/2-4)); r.lathe(T,[(11,16),(11,h+4),(11.8,h+5),(11.8,h+7)],'poly','c2a57c',tex='ph:Bricks076A:9:0:.3',n=24,dens=.4); r.lathe(T,[(12.4,h+7),(6.,h+27),(.4,h+45),(0,h+45)],'poly',SL,n=24,dens=.4)
        for k in range(8):
            for t in(-.7,0,.7):
                an=t+(.78 if sx>0 else -.78); q_=O.at(sx*(w/2-4)+math.sin(an)*11.08,24+k*11.4,d/2-4+math.cos(an)*11.08); G=Frame(q_.p,RY(an)); r.flat(G,3.2,6.2,'poly','ffffff',tex=image(pic(k*3+int(t*9)+40,50,90)),dens=.5); r.wins.append((G,3.2,6.2))
        r.tops=getattr(r,'tops',[]); r.tops.append((sx*(w/2-4),d/2-4,h+2,h+45,10))
    r.boxes.append((-w/2+a*.6,w/2-a*.6,y1,-d/2+a*.6,d/2-a*.6,h)); fin_(r,cam(w,h+45,d)); return r
def slates_(col):
    def t(X,Y,c,w,h): x,y=X*c['W'],Y*c['H']; row=np.floor(y/1.3); u=x+(row%2)*.8; im=np.ones((h,w,3))*hexc(col); im*=(1+.22*(np.modf(np.abs(np.sin(row*12.9+np.floor(u/1.6)*78.2)*437.5))[0]-.5))[...,None]; im*=np.where((y/1.3-row)<.14,.6,1.)[...,None]; return np.clip(im,0,1)
    return t
def slab():
    r=Room(PRE+'slab',eye=(0,60,200)); w,d,h=118.,90.,184.; base(r,w,d,awn='23324f',words='940 PARKSIDE'); mass(r,0,0,w,d,0,h,'lime',21,belts=((15.6,1.2),(39,1.),(h-13,1.2))); mass(r,0,-6,w-26,d-26,h,h+25,'lime',22,cor=1.4); mass(r,8,-10,56,42,h+25,h+48,'lime',23,cor=1.4); tank(r,(-26,h+25,-14),1.2); fin_(r,cam(w,h+50,d)); return r
def brick():
    r=Room(PRE+'brick',eye=(0,60,200)); w,d,h=100.,86.,164.; base(r,w,d,h=27.,awn='3a2a5a',words='THE LANSING'); mass(r,0,0,w,d,0,h,'red',31,belts=((27,1.2),(h-25,1.2)),cor=4.,first0=29.); [r.block(O.at(s*24,h+5,-8),16,10,14,'poly','8f5442',tex='ph:Bricks076A:9:0:.4',skip='b',dens=.3) for s in(-1,1)]; tank(r,(0,h,-18),1.35); fin_(r,cam(w,h+20,d)); return r
def glass():
    r=Room(PRE+'glass',eye=(0,60,300)); w=92.; base(r,w,w,h=22.,col='b9bcbd',tx=CON,awn='202428',words='ONE PARK CREST'); mass(r,0,0,w,w,0,250,'7e9bb0',41,glass='6f90a8',cor=0,FH=12.5,bay=11.5); mass(r,0,-6,76,76,250,430,'7e9bb0',42,glass='7696ab',cor=0,FH=12.5,bay=11.); mass(r,-6,-10,56,56,430,590,'7e9bb0',43,glass='7f9eb2',cor=0,FH=12.5,bay=9.4)
    r.block(O.at(-6,600,-10),50,20,50,'steel','aab4b9',skip='b',dens=.2); r.boxes.append((-31,19,610,-35,15,590)); [r.block(O.at(sx*w/2,125,sz*w/2),1.6,250,1.6,'steel','d5dbde',skip='tb',dens=.2) for sx in(-1,1) for sz in(-1,1)]; fin_(r,[((-190,120,420),(0,300,0),60),((40,7,96),(0,16,46),72),((260,480,420),(0,430,0),46),((0,6.4,120),(0,20,46),68)],4.2,3); return r
def deco():
    r=Room(PRE+'deco',eye=(0,60,300)); w,d=128.,98.; base(r,w,d,h=22.,col='a8987f',awn='1b1d22',words='HALCYON'); mass(r,0,0,w,d,0,208,'brown',51,piers=True,belts=((22,1.4),),bay=8.6); mass(r,0,-2,w-32,d-26,208,300,'brown',52,piers=True,bay=8.2); mass(r,0,-2,62,50,300,372,'brown',53,piers=True,bay=7.8)
    for k,(a,h) in enumerate(((46,16),(34,16),(22,18))): y=372+sum((16,16,18)[:k]); r.block(O.at(0,y+h/2,-2),a,h,a*.84,'poly','c9b795',tex=LIME,skip='b',dens=.4); [r.block(O.at(math.sin(q)*a/2+math.cos(q)*o,y+h/2+2,-2+math.cos(q)*a*.42-math.sin(q)*o),1.6,h+4,1.6,'steel','c8a24a',skip='b',dens=.3) for q in(0,pi) for o in(-a*.3,0,a*.3)]
    r.lathe(UPZ(O.at(0,422,-2)),[(3.,0),(2.,12),(.4,40),(0,40)],'steel','c9cdd0',n=10,dens=.3); r.tops=[(0,-2,372,424,24)]; tank(r,(-44,208,-30),1.2); fin_(r,[((-190,110,360),(0,200,0),60),((52,7,98),(0,14,49),72),((200,330,330),(0,300,0),48),((0,6.4,118),(0,20,49),68)],5.,3); return r
def modern(): # white frames and long balconies
    r=Room(PRE+'modern',eye=(0,60,300)); w,d,h=112.,80.,322.; base(r,w,d,h=20.,col='d9d6cf',tx=CON,awn='3f4549',words='RIVERPARK'); mass(r,0,0,w,d,0,h,'d9d6cf',61,glass='54707f',cor=0,FH=11.6,bay=10.)
    for k in range(2,27):
        y=k*11.6+.6; r.block(O.at(0,y,d/2+1.4),w+2,.9,3.4,'poly','e6e3dc',skip='',dens=.25)
        if k%3!=1: [r.flat(O.at(s*28,y+2.2,d/2+3.),40,3.2,'poly','a9c4cf',dens=.3) for s in(-1,1)]
    for x in(-w/2,-w/6,w/6,w/2): r.block(O.at(x,h/2+6,d/2+1.2),2.2,h-12,3.2,'poly','efece5',skip='kb',dens=.3)
    r.block(O.at(0,h+8,-6),60,16,40,'poly','d9d6cf',skip='b',dens=.25); r.boxes.append((-30,30,h+16,-26,14,h)); fin_(r,cam(w,h,d),5.,3); return r
def rail_(r,L,y): # two tracks in ballast, parapets of stone
    r.flat(UP(O.at(0,y,0)),L,30,'poly','77716a',tex='ph:Gravel022:7:0:.3' if __import__('os').path.exists('/home/claude/rooms/tex/Gravel022_Color.jpg') else CON,dens=.45)
    for s in(-1,1):
        for g in(-2.4,2.4): r.block(O.at(0,y+.62,s*7+g),L,.55,.4,'steel','8d7565',skip='b',dens=.3)
        for x in np.arange(-L/2+1.5,L/2,3.): r.block(O.at(x,y+.2,s*7),1.2,.4,8.4,'wood','4b3b30',skip='b',dens=.25)
        r.block(O.at(0,y+1.8,s*16.2),L,3.6,2.2,'poly','a39a8a',tex=GRAN,skip='',dens=.4); r.block(O.at(0,y+3.9,s*16.2),L,.8,3.,'poly','c2b8a4',dens=.35)
def archline(x0,x1,ys,ry,n=26): t=np.linspace(pi,0,n+1); return np.stack([(x0+x1)/2+(x1-x0)/2*np.cos(t),ys+ry*np.sin(t)],1)
def arches(r,L,H,ops): # ops: (x0,x1,height of the springing, rise). Walls on both sides with the openings cut out, soffits, rings of cut stone
    T=17.
    for s in(1,-1):
        F=Frame((0,0,s*T),RY(0 if s>0 else pi)); e=sorted([(a if s>0 else -b,b if s>0 else -a,ys,ry) for a,b,ys,ry in ops]); x=-L/2
        for a,b,ys,ry in e+[(L/2,L/2,0,0)]:
            if a>x+.01: r.flat(F.at((x+a)/2,H/2,0),a-x,H,'poly','9d9484',tex=GRAN,dens=.5)
            if b>a:
                P=archline(a,b,ys,ry); top=np.stack([P[:,0],np.full(len(P),H)],1); r.add(np.array([[F([u,v,0]) for u,v in P],[F([u,v,0]) for u,v in top]]),'poly','9d9484',out=F([0,0,900]),tex=GRAN,dens=.5)
                for i in range(len(P)-1): m=(P[i]+P[i+1])/2; t=P[i+1]-P[i]; an=math.atan2(t[1],t[0]); r.block(Frame(F([m[0],m[1],.25]),F.R@RZ(an)).at(0,.9,0),np.hypot(*t)*(1.02 if i%2 else .96),1.8+(i%2)*.5,.7,'poly','c4baa5' if i%2 else 'b3a993',skip='k',dens=.45)
            x=b
    for a,b,ys,ry in ops:
        P=archline(a,b,ys,ry); r.add(np.array([[(u,v,-T) for u,v in P],[(u,v,T) for u,v in P]],float),'poly','8b8374',out=np.array([(a+b)/2,-99,0.]),tex=GRAN,dens=.35); [r.add(np.array([[(u,0,-T),(u,0,T)],[(u,ys,-T),(u,ys,T)]],float),'poly','8b8374',out=np.array([(a+b)/2,ys/2,0.]),tex=GRAN,dens=.35) for u in(a,b)]
    for s in(-1,1): r.block(O.at(0,H-.4,s*(T+.5)),L,1.4,1.8,'poly','c2b8a4',skip='',dens=.35)
def span(): # 120 studs with three arches
    r=Room(PRE+'span',eye=(0,20,120)); L,H=120.,36.; ops=[(-52,-22,14,12),(-15,15,14,12),(22,52,14,12)]; arches(r,L,H,ops); rail_(r,L,H); [r.solid(O.at(x,H/2,0),w_,H,34) for x,w_ in((-56,8),(-18.5,7),(18.5,7),(56,8))]; [r.block(O.at(x,H/2,s*18.),3.6,H,2.4,'poly','a89e8c',tex=GRAN,skip='b',dens=.4) for x in(-59,59) for s in(-1,1)]
    r.solid(O.at(0,H+.5,0),L,1.,34); r.boxes=[(-L/2,L/2,H+4,-17,17,0)]; [r.bulb((x,12,0),'ffcf96',24,.8,night=True) for x in(-37,0,37)]; r.view and None; fin_(r,[((-70,16,90),(0,18,0),56),((20,6,60),(0,14,0),70),((60,80,90),(0,30,0),50),((-70,5,8),(20,14,0),70)],8.,2); return r
def half(): # 60 studs with one arch, where the spans do not come out even
    r=Room(PRE+'half',eye=(0,20,120)); L,H=60.,36.; arches(r,L,H,[(-15,15,14,12)]); rail_(r,L,H); [r.solid(O.at(x,H/2,0),15,H,34) for x in(-22.5,22.5)]; [r.block(O.at(x,H/2,s*18.),3.6,H,2.4,'poly','a89e8c',tex=GRAN,skip='b',dens=.4) for x in(-29,29) for s in(-1,1)]; r.solid(O.at(0,H+.5,0),L,1.,34); r.boxes=[(-L/2,L/2,H+4,-17,17,0)]; r.bulb((0,12,0),'ffcf96',24,.8,night=True); fin_(r,[((-50,16,70),(0,18,0),56),((20,6,60),(0,14,0),70)],8.,1); return r
def gate(): # 160 studs with the wide arch over the street, a plaque and two iron lanterns
    r=Room(PRE+'gate',eye=(0,20,120)); L,H=160.,42.; ops=[(-33,33,15,20),(-68,-46,14,10),(46,68,14,10)]; arches(r,L,H,ops); rail_(r,L,H)
    for s in(-1,1):
        F=Frame((0,0,s*17.2),RY(0 if s>0 else pi)); [r.block(F.at(x,(H+9)/2,.9),8.5,H+9,3.4,'poly','b1a793',tex=GRAN,skip='b',dens=.45) for x in(-39.5,39.5)]; [r.block(F.at(x,H+9.6,.9),10.4,1.4,5.2,'poly','cfc5b0',dens=.4) for x in(-39.5,39.5)]; [r.lathe(UPZ(F.at(x,H+10.3,.9)),[(2.4,0),(2.8,2.2),(1.2,4.6),(.4,6.),(0,6.)],'poly','cfc5b0',n=16,dens=.5) for x in(-39.5,39.5)]
        r.block(F.at(0,H-1.6,.8),50,5.2,1.,'poly','c9bfa9',skip='k',dens=.6); r.letters(F.at(0,H-2.7,1.36),'MAPLE HILLS' if s<0 or True else '','Oswald:bold',2.3,.18,'poly','3a3530',dens=1.1)
        for x in(-34.6,34.6): r.block(F.at(x,17,3.4),.35,.35,3.,'steel','1d1f22',dens=.4); r.box(F.at(x,15.4,4.6),1.5,2.6,1.5,.15,'poly','ffe2ae',dens=.6); r.P[-1]['emt']=.8 if 'emt' in r.P[-1] else r.P[-1].get('emt',0); r.bulb(tuple(F([x,15,6.2])),'ffd9a0',30,1.2,night=True)
    [r.solid(O.at(x,H/2,0),w_,H,34) for x,w_ in((-39.5,13),(39.5,13),(-74,12),(74,12))]; r.solid(O.at(0,H+.5,0),L,1.,34); r.boxes=[(-L/2,L/2,H+4,-17,17,0)]; fin_(r,[((-60,14,110),(0,20,0),58),((8,5.6,64),(0,20,0),72),((80,90,120),(0,30,0),50),((6,5,-70),(0,20,0),72)],8.,2); return r
def watertower(): # a steel ball on six legs with the name of the place
    r=Room(PRE+'watertower',eye=(0,50,160)); H=86.; WH='dfe6e6'; prof=[(0,H-3),(6,H-1.5),(14,H+3),(19.5,H+9),(21,H+15),(21,H+21),(18.5,H+28),(12,H+34),(5,H+37),(0,H+38)]; r.lathe(UPZ(O),[(3.2,0),(3.2,H-1)],'steel',WH,n=16,dens=.35); band=lambda X,Y,c,w,h:np.where(((Y>.38)&(Y<.42)|(Y>.6)&(Y<.64))[...,None],np.array(hexc('2f6b4f')),np.array(hexc(WH)))
    r.lathe(UPZ(O),prof,'steel',WH,n=48,dens=.6,tex=band)
    for i in range(6): a=i*pi/3; p0=np.array([math.sin(a)*25,0,math.cos(a)*25]); p1=np.array([math.sin(a)*18.8,H+8,math.cos(a)*18.8]); r.tube(np.array([p0,p1]),.85,'steel',WH,n=10); r.solid(O.at(*(p0*.94+np.array([0,8,0]))),2.4,18,2.4)
    for y,R_ in((26,23.2),(52,21.3)): P_=[np.array([math.sin(i*pi/3)*R_,y,math.cos(i*pi/3)*R_]) for i in range(7)]; [r.tube(np.array([P_[i],P_[i+1]]),.4,'steel',WH,n=8) for i in range(6)]
    for i in range(6):
        for (ya,Ra),(yb,Rb) in(((0,25),(26,23.2)),((26,23.2),(52,21.3)),((52,21.3),(80,19.4))): r.tube(np.array([[math.sin(i*pi/3)*Ra,ya,math.cos(i*pi/3)*Ra],[math.sin((i+1)*pi/3)*Rb,yb,math.cos((i+1)*pi/3)*Rb]]),.16,'steel','b9c4c4',n=5)
    r.lathe(UPZ(O.at(0,H+6,0)),[(20.5,0),(24.6,0),(24.6,.5),(20.5,.5)],'steel','9aa5a5',n=40,dens=.35); [r.lathe(UPZ(O.at(0,H+6+y,0)),[(24.5,0),(24.6,.18),(24.4,.18)],'steel','9aa5a5',n=40,dens=.3) for y in(1.6,3.2)]
    for k in(0,pi/2,pi,-pi/2): # letters bent round the ball
        w='MAPLE HILLS'; wd=[{'M':3.5,'I':1.45,' ':1.5,'L':2.25,'E':2.35}.get(c,2.75) for c in w]; at=-sum(wd)/2
        for i,ch in enumerate(w):
            a=k+(at+wd[i]/2)/21.6; at+=wd[i]
            if ch!=' ': r.letters(Frame((math.sin(a)*21.1,H+16.2,math.cos(a)*21.1),RY(a)),ch,'Oswald:bold',4.,.16,'poly','2f6b4f',dens=.9)
    r.boxes=[(-19,19,H+36,-19,19,H-1),(-3,3,H,-3,3,0)]; r.bulb((0,H+42,0),'ff5040',40,2.,night=True); fin_(r,[((-60,30,150),(0,60,0),60),((50,100,90),(0,H+12,0),50),((0,6,70),(0,60,0),80),((70,60,-60),(0,60,0),60)],8.,1); return r
ALL=dict(twin=twin,mans=mans,slab=slab,brick=brick,glass=glass,deco=deco,modern=modern,span=span,gate=gate,watertower=watertower,half=half); FAR=list(ALL)
def together():
    M,P=[],{}
    for i,n in enumerate(FAR):
        z=np.load(f'/home/claude/rooms/out/{PRE}{n}_far.npz'); M.append((f'F{i+1:02d}',z['v']+np.array([200.*(i+1),0,0]),z['f'],z['n'],z['t'],i)); P[i]=z['page']
        if len(z['lf']): M.append((f'L{i+1:02d}',z['lv']+np.array([200.*(i+1),0,0]),z['lf'],z['ln'],np.zeros((len(z['lv']),2)),None))
    K3.write('/home/claude/rooms/out/pk_far.glb',M,P,q=88); import os; print('together',len(M),os.path.getsize('/home/claude/rooms/out/pk_far.glb')//1024,'KB')
if __name__=='__main__':
    for n in MINE: together() if n=='together' else ALL[n]()
