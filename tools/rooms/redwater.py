"""REDWATER (R149): the houses of the new quarter. Even sky, front to +z, y=0 is the pavement.
python3 redwater.py walk_red walk_tan ... [--quick]"""
import sys; quick='--quick' in sys.argv; WHAT=[a for a in sys.argv[1:] if not a.startswith('-')]; sys.argv=['x']+(['--quick'] if quick else [])
sys.path[:0]=['/home/claude/rooms','/home/claude/ai-startup-sit/tools/rooms']
from houses import *
O=Frame(); plain=lambda x:np.clip(np.maximum(x,0)**(1/2.2),0,1)
BR={'red':('ph:Bricks076A:9:0:.55','8a4a38'),'tan':('ph:Bricks076A:9:0:.35','b08d68'),'dark':('ph:Bricks076A:9:0:.4','5d3f38'),'cream':('ph:Bricks076A:9:0:.25','c9b795'),'brown':('ph:Bricks075A:9:0:.5','6e4636'),'plum':('ph:Bricks076A:9:0:.35','6b4048')}
CON='ph:Concrete034:14:0:.3'; COR='ph:CorrugatedSteel005:7:0:.4'; RST='ph:Rust004:6:0:.6'; PL='ph:PaintedPlaster017:12:0:.4'
def shoot(r,P,U,W_,N,w,h,px): # a picture of the finished model through the window P (middle), U right, W_ up, looking along -N; what lies deeper than 14 studs counts as nothing
    nx,ny=max(4,int(w*px)),max(4,int(h*px)); u,v=np.meshgrid(((np.arange(nx*2)+.5)/(nx*2)-.5)*w,(.5-(np.arange(ny*2)+.5)/(ny*2))*h); o=c32((P+u[...,None]*U+v[...,None]*W_+N*20).reshape(-1,3)); d=c32(np.broadcast_to(-N,o.shape))
    if not hasattr(r,'vs'): r.view((0,20,120),(0,20,0),60,8,8)
    i=np.empty(len(o),np.int32); tt=np.empty(len(o),F32); uv=np.empty((len(o),2),F32); L_.rt_trace(r.vs,o.ctypes.data,d.ctypes.data,None,len(o),0,i.ctypes.data,tt.ctypes.data,uv.ctypes.data)
    ok=(i>=0)&(tt<34); im=np.zeros((len(o),3)); j=i[ok]; ww=uv[ok]; q=r.vu[j]; m=q[:,0]*(1-ww[:,:1]-ww[:,1:])+q[:,1]*ww[:,:1]+q[:,2]*ww[:,1:]; pg=np.stack([r.pages[k] for k in sorted(r.pages)]); S=pg.shape[1]; k=np.searchsorted(sorted(r.pages),r.vp[j]); im[ok]=pg[k,np.clip((m[:,1]*S).astype(int),0,S-1),np.clip((m[:,0]*S).astype(int),0,S-1)]
    if (~ok).any() and ok.any(): im[~ok]=np.median(im[ok],0)
    return cv2.resize(im.reshape(ny*2,nx*2,3).astype(np.uint8),(nx,ny),interpolation=cv2.INTER_AREA)
def far(r,boxes,size=512): # boxes: (x0,x1,y1,z0,z1)
    faces=[]
    for x0,x1,y1,z0,z1 in boxes:
        X,Z=(x0+x1)/2,(z0+z1)/2; w,d=x1-x0,z1-z0; ex,ey,ez=np.eye(3)
        for P,U,W_,N,a,b in (((X,y1/2,z1),ex,ey,ez,w,y1),((X,y1/2,z0),-ex,ey,-ez,w,y1),((x1,y1/2,Z),-ez,ey,ex,d,y1),((x0,y1/2,Z),ez,ey,-ex,d,y1),((X,y1,Z),ex,-ez,ey,w,d)): faces.append((np.array(P,float),U,W_,N,a,b))
    px=8.
    while True: # the largest scale at which all pictures find room, on shelves
        sh=sorted(range(len(faces)),key=lambda i:-faces[i][5]); x=y=row=0; at={}; ok=True
        for i in sh:
            nx,ny=max(4,int(faces[i][4]*px)),max(4,int(faces[i][5]*px))
            if x+nx+4>size: x=0; y+=row+4; row=0
            if y+ny+4>size-10 or nx+4>size: ok=False; break
            at[i]=(x+2,y+2,nx,ny); x+=nx+4; row=max(row,ny)
        if ok: break
        px*=.95
    page=np.zeros((size,size,3),np.uint8); page[size-10:,:64]=[122,96,68]; page[size-10:,64:128]=[70,62,54]; V_,F_,N_,T_=[],[],[],[]
    def quad(q,n,uv): b=len(V_); V_.extend(q); N_.extend([n]*len(q)); T_.extend(uv); F_.extend([(b,b+1,b+2),(b,b+2,b+3)] if len(q)==4 else [(b,b+1,b+2)])
    for i,(P,U,W_,N,a,b) in enumerate(faces):
        x,y,nx,ny=at[i]; im=shoot(r,P,U,W_,N,a,b,px); page[y:y+ny,x:x+nx]=im; page[y-2:y,x:x+nx]=im[:1]; page[y+ny:y+ny+2,x:x+nx]=im[-1:]; page[y:y+ny,x-2:x]=im[:,:1]; page[y:y+ny,x+nx:x+nx+2]=im[:,-1:]
        c=lambda s_,t_:P+U*a/2*s_+W_*b/2*t_; uv=lambda s_,t_:((x+nx*(s_+1)/2)/size,(y+ny*(1-t_)/2)/size); quad([c(-1,-1),c(1,-1),c(1,1),c(-1,1)],N,[uv(-1,-1),uv(1,-1),uv(1,1),uv(-1,1)])
    for (p,s_) in getattr(r,'tanks',[]): # the water towers make the skyline
        n=7; a=np.linspace(0,2*pi,n+1); R=3.7*s_; y0,y1,y2=p[1]+7*s_,p[1]+14.5*s_,p[1]+18*s_; g=lambda t,y,R=R:np.array([p[0]+R*math.cos(t),y,p[2]+R*math.sin(t)]); k=(32/size,(size-5)/size); k2=(96/size,(size-5)/size)
        for i in range(n): m=(a[i]+a[i+1])/2; N=np.array([math.cos(m),0,math.sin(m)]); quad([g(a[i+1],y0),g(a[i],y0),g(a[i],y1),g(a[i+1],y1)],N,[k]*4); quad([g(a[i+1],y1,4.1*s_),g(a[i],y1,4.1*s_),np.array([p[0],y2,p[2]])],unit(N+np.array([0,.8,0])),[k2]*3)
        for sx in(-1,1):
            for zz in(-1,1): c=np.array([p[0]+sx*2.4*s_,0,p[2]+zz*2.4*s_]); quad([c+[-.25,p[1],0],c+[.25,p[1],0],c+[.25,y0,0],c+[-.25,y0,0]],np.array([0,0,1.]),[k2]*4); quad([c+[.25,p[1],0],c+[-.25,p[1],0],c+[-.25,y0,0],c+[.25,y0,0]],np.array([0,0,-1.]),[k2]*4)
    V_=np.array(V_,float);F_=np.array(F_);N_=np.array(N_,float);T_=np.array(T_,float); t=np.cross(V_[F_[:,1]]-V_[F_[:,0]],V_[F_[:,2]]-V_[F_[:,0]]); bad=(t*N_[F_[:,0]]).sum(1)<0; F_[bad]=F_[bad][:,::-1]
    K3.write(f'/home/claude/rooms/out/{r.name}_far.glb',[('F0',V_,F_,N_,T_,0)],{0:page},q=90); cv2.imwrite(f'/home/claude/rooms/out/{r.name}_far.jpg',page[...,::-1]); q=np.random.default_rng(len(r.name)*7+len(getattr(r,'wins',[]))); W2=[x for x in getattr(r,'wins',[]) if q.random()<.3] # the windows that are lit at night
    lv=np.array([F([sx*(w_/2-.1),sy*(h_/2-.1),.1]) for F,w_,h_ in W2 for sx,sy in((-1,-1),(1,-1),(1,1),(-1,1))]).reshape(-1,3); ln=np.array([F.R[:,2] for F,_,_ in W2 for _ in range(4)]).reshape(-1,3); lf=np.array([(4*i+a,4*i+b,4*i+c) for i in range(len(W2)) for a,b,c in((0,1,2),(0,2,3))],int).reshape(-1,3)
    np.savez(f'/home/claude/rooms/out/{r.name}_far.npz',v=V_,f=F_,n=N_,t=T_,page=page,lv=lv,ln=ln,lf=lf); print('  far',len(F_),'triangles',round(px,2),'px/stud')
def done(r,cam,dens=10.,pages=2,rays=90):
    r.sky=(1.08,1.09,1.13); r.bake(dens=6 if quick else dens,pages=pages,rays=30 if quick else rays,bounces=1 if quick else 2,expo=1.08,tone=plain); r.out(); v=[r.view(a,b,f,900,560) for a,b,f in cam]
    while len(v)%2: v.append(np.zeros_like(v[0]))
    cv2.imwrite(f'/home/claude/rooms/out/{r.name}.png',np.vstack([np.hstack(v[i:i+2]) for i in range(0,len(v),2)])[...,::-1]); far(r,r.boxes)
def pic(seed,w=150,h=210): # a window from the street: sky in the glass, curtain, blind, a plant, sometimes a lamp
    seed=abs(int(seed))
    q=np.random.default_rng(seed); y=np.linspace(0,1,h)[:,None,None]; x=np.linspace(0,1,w)[None,:,None]; im=np.ones((h,w,3))*(hexc('7f98a6')*(1-y)+hexc('2c3942')*y)*(.75+.35*np.clip(1-np.abs(x-y*.6-.15)*3,0,1)); k=q.integers(0,6)
    if k in(0,1): c=hexc(['e8dfcc','c9b48f','b9c4c9','d8c0b0'][q.integers(4)]); cw=int(w*q.uniform(.18,.34)); f=(.78+.16*np.sin(np.arange(cw)*.55))[None,:,None]; im[:,:cw]=c*f; im[:,w-cw:]=c*f
    if k==2: hh=int(h*q.uniform(.3,.75)); im[:hh]=hexc('ded6c4')*(.8+.16*((np.arange(hh)//6)%2))[:,None,None]
    if k==3: im=im*.45+np.array([1.,.72,.42])*.55*(.6+.4*(1-y))
    if k==4: cv2.rectangle(im,(int(w*.2),int(h*.72)),(int(w*.5),h),tuple(float(v) for v in hexc('5a3a28')),-1); [cv2.ellipse(im,(int(w*(.35+q.uniform(-.14,.14))),int(h*(.62+q.uniform(-.1,.08)))),(int(w*.09),int(h*.07)),0,0,360,tuple(float(v) for v in hexc('4c7a44')),-1,cv2.LINE_AA) for _ in range(7)]
    m=int(h*.5); im[m-3:m+3]=hexc('d8d2c4')*.8; return np.clip(im,0,1)
def win(r,F,w,h,seed,fr='d9d3c6',lin_='b9ab92',sill=True,ac=False,arch=False):
    r.wins=getattr(r,'wins',[])+[(F,w,h)]; r.flat(F.at(0,0,.05),w,h,'poly','ffffff',tex=image(pic(seed)),dens=.95)
    for s in (-1,1): r.block(F.at(s*(w/2+.12),0,.16),.24,h+.3,.32,'poly',fr,skip='kbt',dens=.45)
    r.block(F.at(0,h/2+.12,.16),w+.48,.24,.32,'poly',fr,skip='klr',dens=.45); r.block(F.at(0,.0,.14),w,.2,.22,'poly',fr,skip='klr',dens=.45)
    if sill: r.block(F.at(0,-h/2-.22,.35),w+1.,.42,.7,'poly',lin_,skip='k',dens=.5)
    r.block(F.at(0,h/2+.72,.22),w+1.1,.95,.44,'poly',lin_,skip='k',dens=.5)
    if ac: r.block(F.at(0,-h/2+.75,.95),w*.72,1.35,1.8,'poly','c8ccca',skip='k',dens=.7); r.flat(F.at(0,-h/2+.75,1.87),w*.62,1.0,'poly','8f9694',dens=.7,tex=lambda X,Y,c,a,b:np.ones((b,a,3))*hexc('9aa09d')*(.62+.38*((Y*9)%1>.5))[...,None])
def cornice(r,F,w,y,col,d=2.2,h=2.6): # bracketed
    r.block(F.at(0,y+h*.2,d*.32),w+.6,h*.4,d*.64,'poly',col,skip='k',dens=.5); r.block(F.at(0,y+h*.62,d*.5),w+1.4,h*.36,d,'poly',col,skip='k',dens=.5); r.block(F.at(0,y+h*.9,d*.56),w+1.8,h*.22,d*1.12,'poly',col,skip='k',dens=.5)
    n=int(w/3.2); [r.block(F.at(-w/2+w*(i+.5)/n,y+h*.2,d*.42),.7,h*.62,d*.8,'poly',col,skip='kt',dens=.4) for i in range(n)]
def escape(r,F,x,ys,w=11.,col='23262a',ladder=True): # the iron stairs on the front: a landing at every storey
    D=3.4
    for k,y in enumerate(ys):
        r.block(F.at(x,y,D/2+.1),w,.18,D,'steel',col,dens=.45,tex=lambda X,Y,c,a,b:np.ones((b,a,3))*hexc(col)*(.55+.6*((X*c['W']*2.2)%1>.45))[...,None])
        for h in (1.5,3.):
            r.block(F.at(x,y+h,D),w,.12,.12,'steel',col,skip='',dens=.3); [r.block(F.at(x+s*w/2,y+h,D/2),.12,.12,D,'steel',col,dens=.3) for s in (-1,1)]
        for i in range(9): r.block(F.at(x-w/2+w*i/8,y+1.5,D),.09,3.,.09,'steel',col,skip='tb',dens=.25)
        if k+1<len(ys): # the flight up to the next landing
            H=ys[k+1]-y; s=1 if k%2 else -1; a=np.array([x-s*w*.32,y+.1,D*.62]); b=np.array([x+s*w*.32,y+H,D*.62]); L=np.linalg.norm(b-a); t=math.atan2(b[1]-a[1],b[0]-a[0]); G=Frame(F((a+b)/2),F.R@RZ(t))
            for z in (-.75,.75): r.block(G.at(0,0,z),L,.42,.1,'steel',col,dens=.35)
            n=9; [r.block(F.at(*(a+(b-a)*(i+.5)/n)),.7,.08,1.5,'steel',col,skip='',dens=.3) for i in range(n)]
            r.block(G.at(0,2.4,.75),L,.1,.1,'steel',col,dens=.3)
    if ladder: y=ys[0]; [r.block(F.at(x+w*.36+s*.55,y-2.6,D-.1),.1,5.4,.1,'steel',col,dens=.3) for s in (-1,1)]; [r.block(F.at(x+w*.36,y-5+i*.8,D-.1),1.1,.09,.09,'steel',col,dens=.3) for i in range(7)]
def tank(r,p,s=1.,col='7a5a3f'): # a water tower of timber on its legs
    r.tanks=getattr(r,'tanks',[])+[(p,s)]
    x,y,z=p; [r.block(Frame((x+a*2.6*s,y+3.4*s,z+b*2.6*s)),.4*s,6.8*s,.4*s,'steel','3a342f',skip='tb',dens=.35) for a in (-1,1) for b in (-1,1)]; r.block(Frame((x,y+6.8*s,z)),7.4*s,.4*s,7.4*s,'wood','4a3a2c',dens=.35)
    r.lathe(UPZ(Frame((x,y+7.*s,z))),[(3.6*s,0),(3.7*s,7.6*s),(0,7.6*s)],'wood',col,tex='ph:Planks037A:5:0:.4',n=22,dens=.55); r.lathe(UPZ(Frame((x,y+14.4*s,z))),[(4.1*s,0),(.2,3.4*s)],'wood','4c4038',n=22,dens=.5); [r.lathe(UPZ(Frame((x,y+(8+i*2)*s,z))),[(3.78*s,0),(3.78*s,.2*s)],'steel','2a2623',n=22,dens=.3) for i in range(4)]
def scene(seed,w,h,kind): # behind the glass of a shop
    seed=abs(int(seed))
    q=np.random.default_rng(seed); im=np.ones((h,w,3))*np.array([1.,.86,.62])*(.42+.5*np.exp(-((np.mgrid[0:h,0:w][0]-h*.2)/(h*.55))**2))[...,None]; C=['c4402f','e0a83a','3f8f5a','3f7fb0','e8e2d2','8a4a8a','d9774a']
    if kind in('deli','liquor','pawn','records'):
        for j in range(4):
            y=int(h*(.3+j*.18)); cv2.rectangle(im,(0,y),(w,y+3),(.25,.17,.1),-1); x=4
            while x<w-8: a=int(q.integers(5,14)); b=int(q.integers(int(h*.07),int(h*.14))); cv2.rectangle(im,(x,y-b),(x+a,y-1),tuple(float(v)*.95 for v in hexc(C[q.integers(7)])),-1); x+=a+int(q.integers(1,5))
    elif kind=='wash':
        im[:]=np.array([.86,.94,.96])*(.62+.3*(1-np.mgrid[0:h,0:w][0]/h))[...,None]; n=max(2,w//70); [(cv2.rectangle(im,(int(w*(i+.08)/n),int(h*(.3+j*.34))),(int(w*(i+.92)/n),int(h*(.6+j*.34))),(.93,.94,.93),-1),cv2.circle(im,(int(w*(i+.5)/n),int(h*(.46+j*.34))),int(h*.105),(.3,.38,.44),-1,cv2.LINE_AA),cv2.circle(im,(int(w*(i+.5)/n),int(h*(.46+j*.34))),int(h*.105),(.6,.64,.66),3,cv2.LINE_AA)) for i in range(n) for j in range(2)]
    elif kind=='barber':
        im[:]=np.array([1,.9,.72])*(.55+.35*(1-np.mgrid[0:h,0:w][0]/h))[...,None]; n=max(2,w//110); [(cv2.rectangle(im,(int(w*(i+.2)/n),int(h*.18)),(int(w*(i+.8)/n),int(h*.58)),(.62,.74,.78),-1),cv2.rectangle(im,(int(w*(i+.33)/n),int(h*.6)),(int(w*(i+.67)/n),int(h*.86)),tuple(float(v) for v in hexc('8f1f22')),-1),cv2.rectangle(im,(int(w*(i+.36)/n),int(h*.46)),(int(w*(i+.64)/n),int(h*.66)),tuple(float(v) for v in hexc('a52a2c')),-1)) for i in range(n)]
    else: [cv2.circle(im,(int(q.uniform(0,w)),int(h*q.uniform(.12,.3))),int(h*.05),(1.,.95,.75),-1,cv2.LINE_AA) for _ in range(5)]; [cv2.rectangle(im,(int(w*(i+.15)/5),int(h*.62)),(int(w*(i+.85)/5),int(h*.7)),tuple(float(v) for v in hexc('7a2a22')),-1) for i in range(5)]
    return np.clip(cv2.GaussianBlur(im,(0,0),.9),0,1)
SH={'deli':('VERNON DELI & GROCERY','Oswald:bold','1f5b3a','ffe9b0','c93a2c'),'wash':('SUDS  COIN LAUNDRY','Bungee','1d4f7a','f2fbff','2f8fc0'),'barber':('KINGS OF KEAP  BARBERS','Oswald:bold','16181c','f4e2b0','a3262a'),'pizza':('NONNA ROSA  PIZZA','Lobster','8e1f1b','fff3d6','2f7a45'),
    'records':('LOW END RECORDS','Bungee','2a1f3d','ffd35c','d9437a'),'pawn':('REDWATER PAWN  •  LOANS','Oswald:bold','c9a21f','17181b','c9a21f'),'liquor':('HOOPER ST HARDWARE','Oswald:bold','3a3f45','ffd9a0','d9772f')}
def shop(r,F,w,h,kind,seed): # glass, a door at the right, the board over it, an awning
    name,fam,bg,fg,aw=SH[kind]; gw=w-6.2; r.block(F.at(-w/2+gw/2,1.1,.25),gw,2.2,.5,'poly',bg,skip='kb',dens=.7); r.flat(F.at(-w/2+gw/2,(h-2.6)/2+1.1,.06),gw,h-5.0,'poly','ffffff',tex=image(scene(seed,int(gw*14),int((h-5)*14),kind)),dens=1.15); r.P[-1]['emt']=.3
    for i in range(4): r.block(F.at(-w/2+gw*i/3,(h-2.6)/2+1.1,.28),.28,h-4.8,.5,'steel','1d1f22',skip='kbt',dens=.5)
    r.flat(F.at(w/2-2.9,3.9,.06),4.6,7.8,'poly','ffffff',tex=image(scene(seed+9,64,110,'')),dens=1.); [r.block(F.at(w/2-2.9+s*2.4,4.1,.22),.4,8.2,.44,'poly',bg,skip='kb',dens=.5) for s in (-1,1)]; r.block(F.at(w/2-2.9,8.1,.22),5.2,.4,.44,'poly',bg,skip='k',dens=.5)
    r.block(F.at(0,h-1.0,.45),w,2.8,.9,'poly',bg,skip='k',dens=.8); r.letters(F.at(0,h-1.72,.92),name,fam,1.62 if len(name)<18 else 1.36,.14,'poly',fg,dens=1.25)
    st=lambda X,Y,c,a,b:np.where(((np.floor(X*w/1.6)%2)[...,None])>0,np.array(hexc(aw)),np.array(hexc('f3ecdc'))); a=np.array([[F([x,h-2.5,.6]),F([x,h-4.4,4.4])] for x in (-w/2+.2,w/2-.2)]); r.add(np.array([a[:,0],a[:,1]]),'poly',aw,out=F([0,99,60]),tex=st,dens=.75); r.add(np.array([a[:,0]-[0,.05,0],a[:,1]-[0,.05,0]]),'poly','8a8272',out=F([0,-99,-60]),dens=.35)
    v=np.array([[F([x,h-4.4,4.4]),F([x,h-5.2,4.42])] for x in (-w/2+.2,w/2-.2)]); r.add(np.array([v[:,0],v[:,1]]),'poly',aw,out=F([0,0,99]),tex=st,dens=.75)
def tags(r,F,w,h,seed,n=5): # paint on the walls: our own words
    q=np.random.default_rng(seed); W_=['REDWATER','VERNON','KEAP ST','EL TRAIN','5 AM','LOW END','NO SLEEP','HOOPER']; P=int(w*16),int(h*16); im=Image.new('RGBA',P,(0,0,0,0)); d=ImageDraw.Draw(im)
    return im
def body(r,w,D,H,b,roof='6c6a66',parapet=2.4,front=True,back=True):
    r.boxes=[(-w/2,w/2,H+parapet,-D/2,D/2)]
    t,c=BR[b]; z=D/2
    if front: r.flat(O.at(0,H/2,z),w,H,'poly',c,tex=t,dens=.62)
    for s in (-1,1): r.flat(Frame((s*w/2,(H+parapet)/2,0),RY(s*pi/2)),D,H+parapet,'poly',c,tex=t,dens=.42)
    if back: r.flat(Frame((0,(H+parapet)/2,-z),RY(pi)),w,H+parapet,'poly',c,tex=t,dens=.42)
    r.flat(UP(O.at(0,H,0)),w,D,'poly',roof,tex='ph:Asphalt025C:10:0:.1',dens=.25)
    for s in (-1,1): r.block(O.at(s*(w/2-.4),H+parapet/2,0),.8,parapet,D,'poly',c,skip='b'+('r' if s>0 else 'l'),dens=.3); r.block(O.at(s*(w/2-.4),H+parapet+.15,0),1.1,.3,D+.2,'poly','a59a88',skip='b',dens=.3)
    r.block(O.at(0,H+parapet/2,-z+.4),w,parapet,.8,'poly',c,skip='bk',dens=.3); r.block(O.at(0,H+parapet+.15,-z+.4),w,.3,1.1,'poly','a59a88',skip='b',dens=.3); r.solid(O.at(0,(H+parapet)/2,0),w,H+parapet,D)
def backs(r,w,D,G0,n,seed,xs,FH=11.): # plain windows behind
    for k in range(n):
        for i,x in enumerate(xs): win(r,Frame((x,G0+k*FH+5.6,-D/2),RY(pi)),3.4,5.6,seed*91+k*13+i,sill=True,ac=(k*7+i*3+seed)%5==0)
def lamps(r,w,z,h=10): r.bulb((0,h,z+6),'ffd9a0',24,1.,night=True)
def walk(name,b,kind,seed,n=4,w=48.,lin_='c2b49a',cor='4f3b30',esc=True): # a walk-up: a shop below, flats above, iron stairs
    D,G0,FH=46.,14.,11.; r=Room('rw_'+name,eye=(0,20,90)); H=G0+n*FH; z=D/2; body(r,w,D,H,b)
    shop(r,O.at(-3.2,0,z),w-8.4,G0-1.2,kind,seed) # and the door to the stairs beside it
    Dd=O.at(w/2-3.9,0,z); r.flat(Dd.at(0,4.1,.06),4.4,8.2,'wood','3c2a20',tex='ph:Wood067:5:1.57:.3',dens=.9); r.flat(Dd.at(0,6.2,.09),2.6,2.4,'poly','ffe3b0',dens=.6); r.P[-1]['emt']=.4; [r.block(Dd.at(s*2.5,4.4,.3),.6,8.8,.6,'poly',lin_,skip='kb',dens=.5) for s in (-1,1)]; r.block(Dd.at(0,9.2,.4),6.4,1.,.9,'poly',lin_,skip='k',dens=.5); r.block(Dd.at(0,.25,1.2),6,.5,2.4,'poly','a8a39a',skip='bk',dens=.5)
    r.block(O.at(0,G0,z+.3),w,.7,.7,'poly',lin_,skip='k',dens=.45)
    xs=np.linspace(-w/2+5.4,w/2-5.4,5); q=np.random.default_rng(seed)
    for k in range(n):
        for i,x in enumerate(xs): win(r,O.at(x,G0+k*FH+5.8,z),3.9,6.2,seed*31+k*7+i,lin_=lin_,ac=q.random()<.22 and not(esc and i in(1,2)))
    if esc: escape(r,O.at(0,0,z),(xs[1]+xs[2])/2,[G0+k*FH+1.6 for k in range(n)])
    cornice(r,O.at(0,0,z),w,H-1.,cor); backs(r,w,D,G0,n,seed,xs[[0,1,3,4]])
    r.block(O.at(-9,H+4.5,-6),9,9,10,'poly',BR[b][1],tex=BR[b][0],skip='b',dens=.4); r.block(O.at(-9,H+9.2,-6),10,.4,11,'poly','5b5852',dens=.3)
    if seed%2: tank(r,(10,H,-8),.95)
    else: [r.box(O.at(8+i*7,H+1.8,-8),4.6,3.6,5,.2,'steel','a3a8aa',skip='b',dens=.4) for i in range(2)]
    [r.block(O.at(x,H+5.5,-14),.12,11,.12,'steel','2a2c2f',dens=.25) for x in (-20,)]; [r.block(O.at(-20,H+8+i*1.1,-14),5-i*.9,.1,.1,'steel','2a2c2f',dens=.25) for i in range(3)]
    lamps(r,w,z); r.mark('door',(w/2-3.9,1,z+4)); done(r,[((-46,14,74),(0,26,0),62),((34,7,56),(-2,16,z),66),((40,70,-80),(0,30,0),52),((0,6,44),(-2,9,z),72)]); return r
def brown(name,seed,n=3): # four brownstones in one row: stoops, bays, cornices
    W,D,G0,FH=100.,42.,12.,11.; r=Room('rw_'+name,eye=(0,20,90)); z=D/2; u=W/4; r.boxes=[(-W/2+u*i,-W/2+u*(i+1),G0+(n+(i==2))*FH,-z,z) for i in range(4)]; cols=[('7a4c3a','9c6e58'),('93644a','b58a6c'),('5f3b32','87604f'),('a07a5c','c39f7e')]; hs=[n,n,n+1,n]
    for i in range(4):
        x=-W/2+u*(i+.5); c,c2=cols[(i+seed)%4]; H=G0+hs[i]*FH; F=O.at(x,0,z); T='ph:Plaster001:9:0:.15'
        r.flat(F.at(0,H/2,0),u,H,'poly',c,tex=T,dens=.65); r.flat(Frame((x,H/2,-z),RY(pi)),u,H,'poly',BR['dark'][1],tex=BR['dark'][0],dens=.4); r.flat(UP(O.at(x,H,0)),u,D,'poly','6c6a66',dens=.25); r.solid(O.at(x,H/2,0),u,H,D)
        for s in (-1,1): r.flat(Frame((x+s*u/2,H/2,0),RY(s*pi/2)),D,H,'poly',c,tex=T,dens=.3)
        # the stoop to the parlour floor
        sx=-6.4; m=9; [r.block(F.at(sx,.33+j*.66,1.0+(m-j)*1.15-.55),6.4,.66 if j<m-1 else .66,1.2,'poly',c2,skip='kb',dens=.5) for j in range(m)]; r.block(F.at(sx,2.9,.9),6.4,5.9,1.9,'poly',c2,skip='kb',dens=.45)
        for s in (-1,1):
            P0,P1=np.array([sx+s*3.5,1.2,11.6]),np.array([sx+s*3.5,7.2,1.2]); a=math.atan2(P1[1]-P0[1],P0[2]-P1[2]); r.block(Frame(F((P0+P1)/2),F.R@RX(a)),.9,2.2,np.linalg.norm(P1-P0),'poly',c2,skip='',dens=.45); r.block(F.at(sx+s*3.5,1.7,12.),1.5,3.4,1.5,'poly',c2,skip='b',dens=.5); r.lathe(UPZ(F.at(sx+s*3.5,3.4,12.)),[(.2,0),(.62,.4),(.62,.9),(0,1.3)],'poly',c2,n=12,dens=.5)
        r.solid(Frame(F([sx,2.6,6.5]),F.R@RX(math.atan2(5.9,10.4))),7.4,1.2,12.6); r.solid(F.at(sx,2.9,.9),6.4,5.9,2.)
        Dd=F.at(sx,5.9,0); [r.block(Dd.at(s*2.6,4.6,.45),1.,9.2,.9,'poly',c2,skip='kb',dens=.5) for s in (-1,1)]; r.block(Dd.at(0,9.7,.8),7.4,1.2,1.6,'poly',c2,skip='k',dens=.5); col=['7a1f22','1f3f36','20304f','3a2a1c'][i]; [r.box(Dd.at(s*1.05,4.2,.15),2.,8.2,.3,.05,'wood',col,skip='kb',dens=.9) for s in (-1,1)]; [r.flat(Dd.at(s*1.05,5.4,.32),1.2,4.2,'poly','ffdfa8',dens=.6) or r.P[-1].update(emt=.35) for s in (-1,1)]
        r.flat(F.at(4.6,2.9,.06),4.,3.4,'poly','ffffff',tex=image(pic(seed+i,150,120)),dens=.8); r.ring(F.at(4.6,2.9,0),4.4,3.8,.02,[(.3,0),(.3,.35),(-.1,.35),(-.1,0)],'poly',c2,q=1,crease=20)
        # a bay over two storeys on the right, windows elsewhere
        by=G0-4.4; [win(r,F.at(4.6,by+1.8+k_*FH+4.6,1.86),4.4,7.2,seed*17+i*5+k_,lin_=c2) for k_ in range(2)]; r.block(F.at(4.6,by+FH+1.2,.9),7.8,2*FH+1.6,1.8,'poly',c,tex=T,skip='k',dens=.5); r.block(F.at(4.6,by+2*FH+2.3,1.1),8.6,.7,2.4,'poly',c2,skip='k',dens=.45)
        for k in range(hs[i]):
            y=G0+k*FH+5.6
            for wx in (-7.6,-2.2)+((2.4,7.) if k>=1 or True else ()):
                if wx>0 and y<by+2*FH+2.: continue
                win(r,F.at(wx,y,0),3.2,6.4,seed*53+i*17+k*3+int(wx),lin_=c2,ac=(k+i+seed)%4==1 and wx<-5)
        cornice(r,F,u-.8,H-2.2,['3b2c26','4a3a2c','2f2926','54412f'][i],1.9,2.4); backs(r,u,D,G0,hs[i],seed+i,[x-6,x,x+6]) if False else [win(r,Frame((x+q_,G0+k*FH+5.4,-z),RY(pi)),3.2,5.4,seed*7+i*3+k+int(q_)) for k in range(hs[i]) for q_ in (-7,0,7)]
        r.block(O.at(x+4,H+1.6,-4),4,3.2,4,'poly',BR['dark'][1],tex=BR['dark'][0],skip='b',dens=.4); [r.lathe(UPZ(O.at(x+3+j*2,H+3.2,-4)),[(.45,0),(.35,1.3),(0,1.3)],'poly','a3553a',n=10,dens=.4) for j in range(2)]
        # iron fence and bins of the front yard
        for s_,L,cx in ((0,13.4,4.6),): r.block(F.at(cx,2.8,11.4),L,.12,.12,'steel','17181b',dens=.3); r.block(F.at(cx,.6,11.4),L,.12,.12,'steel','17181b',dens=.3); [r.block(F.at(cx-L/2+L*j/16,1.6,11.4),.1,3.2,.1,'steel','17181b',skip='b',dens=.25) for j in range(17)]
        bush(r,F([1.4,.7,8.6]),1.,'4f7a44',seed+i); bush(r,F([7.6,.7,9.2]),1.2,'44703f',seed+i+9)
    r.bulb((0,9,z+12),'ffd9a0',30,1.,night=True); done(r,[((-62,16,78),(0,22,0),62),((24,8,46),(8,12,z),66),((70,60,-60),(0,20,0),60),((-30,6,40),(-14,12,z),66)],9.5,3); return r
def block6(name,b,seed,lin_='b7aa92'): # a long tenement: six storeys, two iron stairs, an arched way into the yard, no shops
    w,D,G0,FH,n=74.,50.,13.,11.,5; r=Room('rw_'+name,eye=(0,20,90)); H=G0+n*FH; z=D/2; body(r,w,D,H,b); q=np.random.default_rng(seed); F=O.at(0,0,z)
    r.block(F.at(0,1.8,.2),w,3.6,.4,'poly','8d8579',tex=CON,skip='kb',dens=.5); r.block(F.at(0,G0,.3),w,.8,.7,'poly',lin_,skip='k',dens=.45)
    # the entrance: steps, columns, a lamp each side
    r.block(F.at(0,6.4,.6),12,12.8,1.2,'poly',lin_,skip='kb',dens=.5); r.flat(F.at(0,5.6,1.24),6.,9.6,'poly','ffffff',tex=image(scene(seed,90,140,'')),dens=1.); r.P[-1]['emt']=.3; [r.block(F.at(x,5.6,1.35),.3,9.8,.3,'steel','1c1d20',skip='k',dens=.5) for x in (-3,0,3)]; r.block(F.at(0,13.,1.6),14,1.2,3.2,'poly',lin_,skip='k',dens=.5); r.letters(F.at(0,11.,1.22),str(410+seed*12),'Oswald:bold',1.3,.1,'poly','3a332a',dens=1.); [r.block(F.at(0,.3+j*.5,3.2-j*1.),10-j*.4,.6,2.,'poly','9d978b',skip='kb',dens=.45) for j in range(2)]
    [r.lathe(UPZ(F.at(s*5.2,8.2,1.6)),[(.3,0),(.45,.3),(.45,1.4),(0,1.7)],'poly','ffe7b8',n=10,dens=.5) for s in (-1,1)]
    xs=[x for x in np.linspace(-w/2+5,w/2-5,9)]
    for i,x in enumerate(xs):
        if abs(x)>8: r.flat(F.at(x,8.2,.05),3.6,5.2,'poly','ffffff',tex=image(pic(seed+i)),dens=.8); [r.block(F.at(x-1.7+j*.68,8.2,.4),.1,5.4,.1,'steel','1c1d20',dens=.3) for j in range(6)]; r.block(F.at(x,5.4,.4),4.4,.4,.8,'poly',lin_,skip='k',dens=.45)
    for k in range(n):
        for i,x in enumerate(xs): win(r,F.at(x,G0+k*FH+5.8,0),3.8,6.2,seed*37+k*11+i,lin_=lin_,ac=q.random()<.25 and i not in(1,2,6,7))
    for a,b_ in ((1,2),(6,7)): escape(r,F,(xs[a]+xs[b_])/2,[G0+k*FH+1.6 for k in range(n)])
    cornice(r,F,w,H-1.,'5a4a3c'); backs(r,w,D,G0,n,seed,xs[::2]); tank(r,(-18,H,-8),1.05); r.block(O.at(16,H+4.5,-4),12,9,12,'poly',BR[b][1],tex=BR[b][0],skip='b',dens=.4); [r.box(O.at(2+i*6,H+1.6,-14),4,3.2,4,.2,'steel','a3a8aa',skip='b',dens=.4) for i in range(2)]
    # washing on a line at the back
    for y in (24,35): r.block(O.at(4,y,-z-3.4),40,.06,.06,'poly','d8d4c8',dens=.2); [r.block(O.at(-14+i*4.2,y-1.7,-z-3.4),2.6+.5*(i%3),3.2,.06,'poly',['d9d4c6','b0433a','4a7aa0','e0b24a','7f9a6a','ece6d8'][(i+y)%6],skip='',dens=.4) for i in range(9)]
    r.bulb((0,11,z+7),'ffdca8',26,1.1,night=True); r.mark('door',(0,1,z+5)); done(r,[((-58,16,86),(0,30,0),62),((30,7,52),(4,14,z),66),((50,60,-80),(0,34,0),56),((0,5,40),(0,12,z),74)],9.,3); return r
def tower(name,b,seed,n=13): # public housing: a cross of brick with coloured balconies
    r=Room('rw_'+name,eye=(0,60,160)); G0,FH=13.,10.; H=G0+n*FH; t,c=BR[b]; q=np.random.default_rng(seed)
    P=[(0,0,84,30),(0,0,30,66)]; r.boxes=[(-42,42,H+2.4,-15,15),(-15,15,H+2.4,-33,33)]
    for x,zz,w,d in P: r.solid(O.at(x,H/2,zz),w,H,d)
    faces=[(0,33,30,0),(0,-33,30,pi),(-28.5,15,27,0),(28.5,15,27,0),(-28.5,-15,27,pi),(28.5,-15,27,pi),(42,0,30,pi/2),(-42,0,30,-pi/2),(15,24,18,pi/2),(-15,24,18,-pi/2),(15,-24,18,pi/2),(-15,-24,18,-pi/2)]
    for j,(x,zz,w,a) in enumerate(faces):
        F=Frame((x,0,zz),RY(a)); r.flat(F.at(0,(H+2.4)/2,0),w,H+2.4,'poly',c,tex=t,dens=.34); m=3 if w>20 else 2
        for k in range(n):
            y=G0+k*FH+5.
            for i in range(m):
                xx=(i-(m-1)/2)*w/m*.92
                r.wins=getattr(r,'wins',[])+[(F.at(xx,y,0),4.4,4.8)]; r.flat(F.at(xx,y,.05),4.4,4.8,'poly','ffffff',tex=image(pic(seed*19+j*7+k*5+i,70,80)),dens=.55); r.block(F.at(xx,y-2.7,.3),5.,.4,.6,'poly','b9b2a2',skip='k',dens=.3)
                if q.random()<.3: r.block(F.at(xx-1,y-1.8,.8),2.2,1.2,1.6,'poly','c8ccca',skip='k',dens=.4)
            if j<2: r.block(F.at(0,y-4.6,2.4),20,.5,4.8,'poly','a9a296',skip='k',dens=.35); r.block(F.at(0,y-2.8,4.7),20,3.,.2,'poly',['c4643a','3f7f8f','d9a83a'][(k//2+seed)%3],dens=.4); [r.block(F.at(s*10,y-2.8,2.4),.2,3.,4.6,'poly',['c4643a','3f7f8f','d9a83a'][(k//2+seed)%3],dens=.3) for s in (-1,1)]
        r.block(F.at(0,H+1.2,-.4),w,2.4,.8,'poly','8f887b',skip='bf',dens=.25)
        if j==0: r.flat(F.at(0,5.6,.06),12,9.4,'poly','ffffff',tex=image(scene(seed,150,120,'')),dens=.9); r.P[-1]['emt']=.3; r.block(F.at(0,11.2,3.),16,1.,6.,'poly','8f887b',skip='k',dens=.4); r.letters(F.at(0,12.1,5.4),'VERNON HOUSES  '+str(seed),'Oswald:bold',1.7,.2,'poly','e8dfc8',dens=1.)
    for x,zz,w,d in P: r.flat(UP(O.at(x,H,zz)),w,d,'poly','66645f',tex='ph:Asphalt025C:12:0:.1',dens=.14)
    r.block(O.at(0,H+6,0),20,12,18,'poly',c,tex=t,skip='b',dens=.3); tank(r,(-26,H,0),1.2) ; [r.box(O.at(26+i*6,H+2,2),4,4,5,.2,'steel','a3a8aa',skip='b',dens=.3) for i in range(2)]
    r.bulb((0,10,40),'ffdca8',36,1.2,night=True); r.mark('door',(0,1,38)); done(r,[((-110,30,170),(0,64,0),56),((60,8,96),(0,40,20),72),((120,150,-140),(0,70,0),50),((0,6,74),(0,14,33),70)],8.,3); return r
def corner(name,b,seed): # the corner of two streets: fronts to +z and +x, the corner cut, a big board that glows
    w,D,G0,FH,n=56.,56.,14.,11.,4; r=Room('rw_'+name,eye=(20,20,90)); H=G0+n*FH; z=D/2; t,c=BR[b]; K=9.; r.boxes=[(-w/2,w/2,H+2.4,-z,z)]; q=np.random.default_rng(seed); lin_='cbbd9f'
    r.solid(O.at(-K/2,H/2,0),w-K,H,D); r.solid(O.at(w/2-K/2,H/2,-K/2),K,H,D-K); r.solid(Frame((w/2-K/2,H/2,z-K/2),RY(pi/4)),K*1.38,H,K*.2)
    A_=O.at(-K/2,0,z); B_=Frame((w/2,0,-K/2),RY(pi/2)); Cc=Frame((w/2-K/2,0,z-K/2),RY(pi/4)); cw=K*1.4142
    for F,L in ((A_,w-K),(B_,D-K),(Cc,cw)): r.flat(F.at(0,H/2,0),L,H,'poly',c,tex=t,dens=.6)
    r.flat(Frame((-w/2,(H+2.4)/2,0),RY(-pi/2)),D,H+2.4,'poly',c,tex=t,dens=.4); r.flat(Frame((0,(H+2.4)/2,-z),RY(pi)),w,H+2.4,'poly',c,tex=t,dens=.4); r.flat(UP(O.at(0,H,0)),w,D,'poly','6c6a66',tex='ph:Asphalt025C:10:0:.1',dens=.2)
    shop(r,A_,w-K-3,G0-1.2,'deli',seed); shop(r,B_,D-K-3,G0-1.2,'wash' if seed%2 else 'records',seed+3)
    r.flat(Cc.at(0,4.6,.06),7.,8.8,'poly','ffffff',tex=image(scene(seed+7,110,140,'')),dens=1.1); r.P[-1]['emt']=.4; r.block(Cc.at(0,4.6,.2),.25,8.8,.3,'steel','1d1f22',skip='k',dens=.5); r.block(Cc.at(0,10.4,.9),cw+1.6,2.6,1.8,'poly','1f5b3a',skip='k',dens=.7); r.letters(Cc.at(0,9.7,1.82),'OPEN 24','Bungee',1.7,.14,'poly','ffe9b0',dens=1.2)
    for F,L,m in ((A_,w-K,4),(B_,D-K,4),(Cc,cw,1)):
        r.block(F.at(0,G0,.3),L+.4,.7,.7,'poly',lin_,skip='k',dens=.45)
        for k in range(n):
            for i in range(m): win(r,F.at((i-(m-1)/2)*L/m,G0+k*FH+5.8,0),4.,6.2,seed*41+k*9+i+int(L),lin_=lin_,ac=q.random()<.2)
        cornice(r,F,L,H-1.,'3f4a3f',2.2,2.6)
    escape(r,B_,0,[G0+k*FH+1.6 for k in range(n)]); [win(r,Frame((x,G0+k*FH+5.6,-z),RY(pi)),3.4,5.6,seed+k*5+int(x)) for k in range(n) for x in (-18,-6,6,18)]
    # the blade sign over the corner
    S_=Cc.at(0,30,3.2); r.box(S_,.9,20,4.6,.2,'steel','191b20',dens=.6); [r.letters(Frame(S_.p,S_.R@RY(s*pi/2)).at(0,6.9-i*3.5,.48),ch,'Bungee',2.7,.12,'poly','ffd35c',dens=1.2) for s in (-1,1) for i,ch in enumerate('DELI')]; [r.block(S_.at(0,y,-2.6),.3,.3,1.6,'steel','191b20',dens=.3) for y in (-7,7)]
    [r.neon.append(dict(p=[round(float(v),3) for v in S_([0,0,zz])],r=S_.R.ravel().tolist(),s=[.24,20.4,.24],c='ff5a4a')) for zz in (-2.45,2.45)]
    tank(r,(-14,H,-10),1.); r.block(O.at(8,H+4,-8),10,8,10,'poly',c,tex=t,skip='b',dens=.4); r.bulb((w/2+1,10,z+1),'ffd9a0',28,1.2,night=True); r.bulb((w/2,30,z),'ff8a6a',22,.8,night=True)
    r.mark('door',(w/2-2,1,z-2)); done(r,[((70,20,86),(6,26,0),58),((-30,8,64),(4,14,z),66),((66,9,52),(20,14,20),66),((-60,60,-70),(0,28,0),56)],9.,3); return r
def royale(): # the picture palace: a marquee with bulbs, a tall sign
    w,D,H=84.,90.,58.; r=Room('rw_royale',eye=(0,20,90)); z=D/2; F=O.at(0,0,z); t,c=BR['cream']; body(r,w,D,H,'cream',front=False); [r.flat(F.at(s*w*.36,H/2,0),w*.28,H,'poly',c,tex=t,dens=.5) for s in (-1,1)]; r.flat(F.at(0,H*.62,0),w*.44,H*.76,'poly','d8c7a2',tex='ph:Plaster001:9:0:.1',dens=.5)
    gold='caa14a'; plum='5a1f2f'
    for i in range(5): x=(i-2)*7.2; r.block(F.at(x,H*.62,.7),1.5,H*.56,1.4,'poly','eadcb9',skip='k',dens=.5); r.box(F.at(x,H*.62+H*.28+.8,.9),2.6,1.8,1.9,.2,'poly',gold,skip='k',dens=.6)
    for i in range(4): x=(i-1.5)*7.2; r.flat(F.at(x,H*.62,.1),4.6,H*.46,'poly','ffffff',tex=image(pic(200+i,80,260)),dens=.7); [r.block(F.at(x,H*.62-H*.2+j*5,.25),4.8,.3,.3,'steel','2a2420',skip='k',dens=.4) for j in range(6)]
    [win(r,F.at(s*w*.36+x,y,0),4.4,7.2,int(300+y+x*3+s),lin_='d8c7a2') for s in (-1,1) for x in (-5.2,5.2) for y in (24,37,49)]
    r.box(F.at(0,H+3.4,.4),w*.5,8,2.6,.3,'poly','eadcb9',skip='b',dens=.5); r.box(F.at(0,H+8.6,.4),w*.28,4.4,2.4,.3,'poly',gold,skip='b',dens=.5); cornice(r,F,w,H-1.,'cbb98f',2.4,3.)
    # the lobby
    r.block(F.at(0,12.7,.3),w*.44+.4,3.,.6,'poly','cbb98f',skip='k',dens=.4)
    r.flat(F.at(0,5.8,.05),44,11.2,'poly','ffffff',tex=image(scene(77,560,150,'')),dens=1.); r.P[-1]['emt']=.45; [r.block(F.at(x,5.8,.3),.5,11.2,.6,'poly',gold,skip='kb',dens=.5) for x in np.linspace(-22,22,9)]; r.block(F.at(0,5,4.),8,8,5,'poly',plum,skip='bk',dens=.7); r.flat(F.at(0,5.8,6.54),5.4,3.6,'poly','ffe6b8',dens=.7); r.P[-1]['emt']=.5
    for s in (-1,1):
        for i in range(2):
            G=F.at(s*(27+i*9.),7.,.15); im=np.ones((180,120,3))*hexc(['1d2b4a','7a2030','20483f','b5762a'][i+(s>0)*2]); im=np.asarray(words(120,180,'%s'%['1d2b4a','7a2030','20483f','b5762a'][i+(s>0)*2],[(['NIGHT','HARBOR','LAST','COPPER'][i+(s>0)*2],60,120,22,'f6e7c4','Limelight'),(['TRAIN','LIGHTS','DANCE','MOON'][i+(s>0)*2],60,146,22,'f6e7c4','Limelight')])).copy(); cv2.circle(im,(60,58),30,tuple(float(v) for v in hexc(['ffcf5a','ff8a5a','8fe0c0','f2e2b0'][i+(s>0)*2])),-1,cv2.LINE_AA); cv2.rectangle(im,(20,62),(100,92),tuple(float(v) for v in hexc(['0f1730','4a1220','12302a','7a4a18'][i+(s>0)*2])),-1)
            r.flat(G,6.,9.,'poly','ffffff',tex=image(im),dens=1.6); r.ring(G,6.6,9.6,.02,[(.2,0),(.2,.5),(-.3,.5),(-.3,0)],'poly',gold,q=1,crease=20)
    M_=F.at(0,16.,8.); r.box(M_,58,6.4,16,.4,'poly',plum,skip='k',dens=.7); [r.block(M_.at(0,y,.2),58.6,.5,16.4,'poly',gold,skip='k',dens=.5) for y in (-3.2,3.2)]
    b=words(1160,96,'f7efd6',[('TONIGHT: LOW END LIVE   •   DOORS 9 PM',580,50,60,'1b1c20','Oswald:bold')]); r.flat(M_.at(0,0,8.06),52,4.3,'poly','ffffff',tex=image(b),dens=1.6); r.P[-1]['emt']=.55; b2=words(280,96,'f7efd6',[('LOW END',140,50,56,'b0262c','Oswald:bold')]); [r.flat(Frame(M_([s*29.06,0,0]),M_.R@RY(s*pi/2)),13,4.3,'poly','ffffff',tex=image(b2),dens=1.4) or r.P[-1].update(emt=.55) for s in (-1,1)]
    r.flat(DN(M_.at(0,-3.5,0)),56,15,'poly','fff0c8',dens=.9,tex=lambda X,Y,cc,a,b_:np.ones((b_,a,3))*hexc('7a5a2a')+np.exp(-(((X*28)%1-.5)**2+((Y*7)%1-.5)**2)*26)[...,None]*np.array([1.,.86,.5])); r.P[-1]['emt']=.6
    S_=F.at(0,H*.72+4,6.4); r.box(S_,5.4,40,2.6,.5,'steel','3a1420',dens=.6); [r.letters(Frame(S_.p,S_.R@RY(a)).at(0,14.4-i*6.,1.34),ch,'Limelight',4.6,.2,'poly','ffe6a8',dens=1.2) for a in (0,) for i,ch in enumerate('ROYALE')]; [r.block(S_.at(0,y,-3.),.5,.5,4.,'steel','2a2420',dens=.3) for y in (-14,14)]; r.lathe(UPZ(S_.at(0,20,0)),[(2.4,0),(1.2,2.4),(.3,6.),(0,6.)],'poly',gold,n=16,dens=.6)
    [r.neon.append(dict(p=[round(float(v),3) for v in S_([sx*2.9,0,1.]) ],r=np.eye(3).ravel().tolist(),s=[.22,40,.22],c='ff3f6a')) for sx in (-1,1)]; [r.neon.append(dict(p=[round(float(v),3) for v in M_([0,y,8.4])],r=np.eye(3).ravel().tolist(),s=[58,.2,.2],c='ffd27a')) for y in (-3.5,3.5)]
    r.bulb((0,11,z+9),'ffdc9a',34,1.6,night=True); r.bulb((-20,11,z+9),'ffdc9a',28,1.2,night=True); r.bulb((20,11,z+9),'ffdc9a',28,1.2,night=True); r.bulb((0,46,z+12),'ff7a8a',34,1.1,night=True); r.mark('door',(0,1,z+16)); r.solid(M_,58,6.4,16)
    done(r,[((-60,14,120),(0,28,0),60),((26,6,84),(0,18,z),68),((70,80,-90),(0,30,0),56),((0,6,78),(0,14,z),70)],9.,3); return r
def store(name,b,seed): # a warehouse of the docks: big arched windows, loading ramp, a saw-tooth roof
    w,D,H=112.,72.,34.; r=Room('rw_'+name,eye=(0,20,120)); z=D/2; F=O.at(0,0,z); body(r,w,D,H,b,parapet=1.6); r.boxes=[(-w/2,w/2,H+5.,-z,z)]; q=np.random.default_rng(seed)
    r.block(F.at(0,2,.3),w,4,.6,'poly','8d8579',tex=CON,skip='kb',dens=.4)
    for i in range(7):
        x=(i-3)*15.4
        if i in(1,3,5): # gates
            r.flat(F.at(x,7.,.08),12,14,'poly',['3f5a5f','7a3a2c','3f5a5f'][i//2],tex=COR,dens=.8); [r.block(F.at(x+s*6.3,7.2,.4),.8,14.4,.8,'steel','2a2c2f',skip='kb',dens=.4) for s in (-1,1)]; r.block(F.at(x,14.7,.5),13.4,1.,1.,'steel','2a2c2f',skip='k',dens=.4); r.block(F.at(x,15.6,3.),13.6,.4,6.,'steel','3a3d40',tex=COR,dens=.4)
        else: r.flat(F.at(x,9.6,.06),10,11,'poly','ffffff',tex=image(np.concatenate([np.concatenate([pic(seed*7+i*5+a+b_*3,40,44)*.9 for a in range(4)],1) for b_ in range(3)],0)),dens=.8); [r.block(F.at(x-5+j*2.5,9.6,.2),.22,11,.3,'steel','2a2c2f',skip='k',dens=.35) for j in range(5)]; r.block(F.at(x,3.8,.4),11,.5,.8,'poly','b7aa92',skip='k',dens=.4)
        r.flat(F.at(x,26,.06),10,8,'poly','ffffff',tex=image(np.concatenate([np.concatenate([pic(seed*3+i*7+a+b_*5,40,44)*.9 for a in range(4)],1) for b_ in range(2)],0)),dens=.7); [r.block(F.at(x-5+j*2.5,26,.2),.22,8,.3,'steel','2a2c2f',skip='k',dens=.3) for j in range(5)]
    [r.block(F.at((i-3.5)*15.4,H/2,.5),1.8,H,1.,'poly',BR[b][1],tex=BR[b][0],skip='kb',dens=.4) for i in range(8)]
    r.block(F.at(0,19.6,1.1),w*.86,3.4,.3,'poly','e2d6ba',skip='k',dens=.6); r.letters(F.at(0,18.5,1.28),['REDWATER COLD STORAGE CO.','HARBOR CARGO  •  PIER 9','VERNON IRON WORKS'][seed%3],'Oswald:bold',2.3,.06,'poly','6a2a22',dens=1.)
    for i in range(6):
        x0=-w/2+w*i/6+.6; x1=-w/2+w*(i+1)/6-.2; r.add(np.array([[[x0,H,-z+2],[x0,H,z-3]],[[x1,H+9,-z+2],[x1,H+9,z-3]]]),'steel','7c8286',out=(x0-50,H+300,0),tex=COR,dens=.3); r.add(np.array([[[x1,H,-z+2],[x1,H,z-3]],[[x1,H+9,-z+2],[x1,H+9,z-3]]]),'poly','5f7f8c',out=(x1+99,H+4,0),dens=.3)
        for zz,o in ((-z+2,-1),(z-3,1)): r.add(np.array([[[x0,H,zz],[x1,H,zz]],[[x0+.01,H,zz],[x1,H+9,zz]]]),'poly',BR[b][1],out=(x0,H,zz+o*99),dens=.3)
    r.bulb((0,16,z+8),'ffd9a0',34,1.2,night=True); r.mark('gate',(0,0,z+8)); done(r,[((-90,20,120),(0,16,0),58),((40,7,80),(8,14,z),66),((90,70,-100),(0,20,0),56),((0,6,60),(0,14,z),74)],7.5,3); return r
def diner(): # LOU'S: a chrome diner, one storey
    w,D,H=64.,30.,14.; r=Room('rw_diner',eye=(0,8,60)); r.boxes=[(-w/2,w/2,H,-D/2,D/2)]; z=D/2; F=O.at(0,0,z); red='b3262a'; ch='c9d0d4'
    r.solid(O.at(0,H/2,0),w,H,D); r.box(O.at(0,2.2,0),w,4.4,D,1.4,'steel',ch,tex=lambda X,Y,c,a,b:np.ones((b,a,3))*hexc('c9d0d4')*(.7+.3*np.sin(Y*c['H']*9))[...,None],skip='b',dens=.8); r.box(O.at(0,11.8,0),w+1,3.4,D+1,1.5,'steel',red,dens=.7); r.box(O.at(0,13.9,0),w-2,1.,D-2,.4,'steel',ch,dens=.4); [r.block(O.at(0,y,0),w+1.3,.3,D+1.3,'steel',ch,skip='tb',dens=.5) for y in (10.4,13.2)]
    r.box(O.at(0,7.4,0),w-.3,7.,D-.3,1.2,'steel',ch,skip='tb',dens=.4)
    for i in range(7):
        x=(i-3)*8.6
        if i==3: r.flat(F.at(0,5.6,.6),5.4,9.4,'poly','ffffff',tex=image(scene(5,80,130,'')),dens=1.2); r.P[-1]['emt']=.5; [r.block(F.at(s*2.9,5.6,.6),.5,9.6,.9,'steel',ch,skip='kb',dens=.6) for s in (-1,1)]
        else: r.flat(F.at(x,7.4,.12),7.6,5.4,'poly','ffffff',tex=image(scene(20+i,130,95,'')),dens=1.2); r.P[-1]['emt']=.5; r.ring(F.at(x,7.4,0),8.2,6.,.3,[(.1,0),(.1,.6),(-.3,.6),(-.3,0)],'steel',ch,q=2)
    for s in (-1,1): [r.flat(Frame((s*(w/2+.06),7.4,x),RY(s*pi/2)),8,5.4,'poly','ffffff',tex=image(scene(40+s+int(x),130,95,'')),dens=1.) or r.P[-1].update(emt=.5) for x in (-6,6)]
    r.flat(Frame((0,7,-z),RY(pi)),w,8,'steel',ch,dens=.3); S_=O.at(0,18.6,6); r.box(S_,40,7,1.4,.6,'steel','15171b',dens=.7); r.letters(S_.at(0,-1.9,.74),"LOU'S DINER",'Lobster',5.2,.24,'poly','fff0c8',dens=1.4); [r.block(O.at(x,14.8,6),.5,2.,.5,'steel',ch,dens=.4) for x in (-15,15)]
    [r.neon.append(dict(p=[0,y,z_],r=np.eye(3).ravel().tolist(),s=[s_,.22,.22],c=c)) for y,z_,s_,c in ((22.3,6.8,40,'ff4a5a'),(14.9,6.8,40,'5fe0ff'),(10.6,z+.8,w,'ff4a5a'))]
    r.block(F.at(0,.3,2.),12,.6,4,'poly','a8a39a',skip='kb',dens=.5); r.bulb((-16,9,z+5),'ffdca8',26,1.3,night=True); r.bulb((16,9,z+5),'ffdca8',26,1.3,night=True); r.bulb((0,19,z),'ff8a8a',26,1.,night=True); r.mark('door',(0,1,z+5)); done(r,[((-34,9,50),(0,8,0),66),((24,6,34),(4,8,z),70),((50,40,-40),(0,8,0),50),((0,5,40),(0,11,z),66)],14.,2); return r
GR='4d7565'; IR='34463f' # the paint of the elevated railway
def track(r,L,y): # sleepers, two rails for each way, a walk on both sides
    for z in(-6.6,6.6):
        n=int(L/3.1); [r.block(O.at(-L/2+L*(i+.5)/n,y-.55,z),1.,.7,9.6,'wood','4a3a2e',skip='b',dens=.4) for i in range(n)]
        for q in(-2.4,2.4): r.block(O.at(0,y+.05,z+q),L,.5,.35,'steel','8f8479',skip='b',dens=.4)
    r.block(O.at(0,y-.5,0),L,.3,2.6,'steel',IR,skip='',dens=.35)
    for s in(-1,1): r.block(O.at(0,y-.3,s*13.2),L,.35,3.,'wood','6d5a47',tex='ph:Planks037A:5:0:.3',dens=.5)
def span(): # one field of the viaduct: columns in the kerbs, girders, a walk with a railing
    L,y=66.,26.; r=Room('rw_el_span',eye=(0,10,60)); track(r,L,y)
    for z in(-9.,-4.2,4.2,9.): r.block(O.at(0,y-2.4,z),L,3.,.35,'steel',GR,dens=.45); r.block(O.at(0,y-1.,z),L,.25,1.2,'steel',GR,dens=.35); r.block(O.at(0,y-3.9,z),L,.25,1.2,'steel',GR,dens=.35)
    for s in(-1,1):
        r.block(O.at(0,y-1.9,s*14.6),L,2.,.3,'steel',GR,dens=.45); [r.block(O.at(-L/2+L*(i+.5)/10,y+1.4,s*14.6),.2,3.4,.2,'steel',IR,skip='b',dens=.25) for i in range(10)]; [r.block(O.at(0,y+h,s*14.6),L,.16,.16,'steel',IR,dens=.25) for h in(1.6,3.1)]
        X=O.at(-L/2+3,0,s*14.8); r.block(X.at(0,(y-4)/2,0),1.,y-4,.3,'steel',GR,skip='tb',dens=.5); [r.block(X.at(q*.55,(y-4)/2,0),.25,y-4,1.5,'steel',GR,skip='tb',dens=.5) for q in(-1,1)]; r.block(X.at(0,.9,0),2.6,1.8,2.6,'poly','8d8579',tex=CON,skip='b',dens=.6); r.solid(X.at(0,(y-4)/2,0),1.8,y-4,1.8)
        for i in range(5): t=i/4; r.block(Frame(X([0,y-9.6+5.2*(1-(1-t)**2),-s*(1.+5.4*t)])),.5,.5,1.7,'steel',GR,dens=.35)
        [r.lathe(UPZ(X.at(0,3+i*5,.9 if s>0 else -.9)),[(.14,0),(.1,.1),(0,.12)],'steel',GR,n=8,dens=.4) for i in range(3)]
    r.block(O.at(-L/2+3,y-4.6,0),1.2,2.,31.,'steel',GR,dens=.45); [r.block(O.at(-L/2+3,y-4.6+h,0),2.,.25,31.,'steel',GR,dens=.35) for h in(-1.,1.)]; r.block(O.at(L/2-13,y-3.4,0),.5,1.,29.,'steel',GR,dens=.35); r.block(O.at(4,y-3.4,0),.5,1.,29.,'steel',GR,dens=.35)
    r.solid(O.at(0,y-1.2,0),L,2.2,29.6); r.boxes=[(-L/2,L/2,y+.4,-14.7,14.7)]; done(r,[((-50,9,40),(0,20,0),66),((0,6,4),(-20,24,-6),80),((-40,44,44),(0,24,0),60),((10,5,30),(-20,16,0),76)],9.,2)
def station(name='el_station',ends=(-1,1)): # ends: where the stairs of the two platforms go; platforms on both sides under a roof, stairs down to the pavement
    L,y=132.,26.; r=Room('rw_'+name,eye=(0,20,90)); track(r,L,y)
    for z in(-9.,-4.2,4.2,9.): r.block(O.at(0,y-2.4,z),L,3.,.35,'steel',GR,dens=.35); r.block(O.at(0,y-3.9,z),L,.25,1.2,'steel',GR,dens=.3)
    for s in(-1,1):
        P=O.at(0,y+2.9,s*19.4); r.box(P,L,.7,14.,.05,'poly','a09a8e',tex=CON,dens=.6); r.block(P.at(0,.37,-s*6.6),L,.04,.8,'poly','e0b43a',skip='blr',dens=.6); r.block(P.at(0,-1.6,s*6.8),L,2.6,.4,'steel',GR,dens=.4); r.solid(P,L,.8,14.)
        for i in range(5): x=-L/2+6+i*(L-12)/4; r.block(O.at(x,(y+2.5)/2,s*24.4),1.3,y+2.5,1.3,'steel',GR,skip='tb',dens=.45); r.block(O.at(x,1.,s*24.4),3,2,3,'poly','8d8579',tex=CON,skip='b',dens=.5); r.solid(O.at(x,(y+2.5)/2,s*24.4),1.6,y+2.5,1.6); r.block(O.at(x,y-1.,s*12),.8,2.4,26.,'steel',GR,dens=.35); r.block(P.at(x,5.2,s*4.6),.7,10,.7,'steel',GR,skip='tb',dens=.45); r.block(Frame(P([x,10.4,s*1.]),RX(s*.12)),.5,.7,13.6,'steel',GR,dens=.35)
        R_=Frame(P([0,11.1,s*1.]),RX(s*.12)); r.block(R_,L+2,.35,14.6,'steel','6f8078',tex=COR,dens=.4); r.block(P.at(0,9.4,-s*6.1),L+2,1.2,.3,'steel',GR,dens=.4)
        W_=P.at(0,3.6,s*6.4); r.block(W_,L,6.6,.4,'steel',GR,dens=.45); [r.flat(Frame(W_([x,.4,-s*.24]),RY(0 if s<0 else pi)),11,3.6,'poly','16181c',dens=.6) for x in(-40,0,40)]; r.mark('board'+('a' if s<0 else 'b'),tuple(W_([0,.4,-s*.3])),0 if s<0 else pi)
        [r.box(P.at(x,1.6,s*4.4),9,.35,2.,.08,'wood','7a5a3c',dens=.8) for x in(-26,26)]; [r.block(P.at(x+q,.9,s*4.4),.3,1.2,1.6,'steel',IR,skip='tb',dens=.4) for x in(-26,26) for q in(-3.6,3.6)]; [r.panel(DN(P.at(x,9.3,s*.4)),7,.6,'fff0cc',3.,show=True) for x in(-44,-16,16,44)]
        # the stairs: from the outer end of the platform down along the street
        for e in((ends[0],) if s<0 else (ends[1],)):
            n=22; H=y+3.2; x0=e*(L/2-2); run=30.; Z=s*22.6
            for i in range(n): r.block(O.at(x0+e*(run*(i+.5)/n),H-(i+.5)*H/n-.2,Z),run/n+.05,.4,6.,'poly','8d8579',skip='b',dens=.45)
            a=math.atan2(H,run); Lr=math.hypot(H,run)
            for q in(-3.,3.): G=Frame((x0+e*run/2,H/2-.4,Z+q),RZ(-e*a)); r.block(G,Lr,1.,.3,'steel',GR,dens=.4); r.block(G.at(0,3.6,0),Lr,.2,.2,'steel',IR,dens=.3); [r.block(O.at(x0+e*run*(i+.5)/8,H-(i+.5)*H/8+1.6,Z+q),.16,3.4,.16,'steel',IR,skip='',dens=.25) for i in range(8)]
            r.solid(Frame((x0+e*run/2,H/2-.6,Z),RZ(-e*a)),Lr,.8,6.); r.block(O.at(x0+e*(run+1.4),9.,Z),.6,3.,7.4,'poly','16181c',dens=.6); r.letters(Frame((x0+e*(run+1.75),8.2,Z),RY(e*pi/2)),'REDWATER LINE','Oswald:bold',1.05,.1,'poly','f4f6f8',dens=1.2); [r.block(O.at(x0+e*(run+1.4),5.2,Z+q),.5,10.4,.5,'steel',GR,skip='tb',dens=.4) for q in(-3.4,3.4)]; [r.globe_ if False else r.lathe(UPZ(O.at(x0+e*(run+1.4),10.6,Z+q)),[(.2,0),(.8,.5),(.8,1.2),(0,1.8)],'poly','7fd69a',n=12,dens=.6) for q in(-3.4,3.4)]; [r.P[-1-k].update(emt=.5) for k in range(2)]; r.bulb((x0+e*(run+1.4),12,Z),'9affc0',22,1.,night=True)
        r.mark('p'+('a' if s<0 else 'b'),(0,y+3.4,s*19.4))
    r.solid(O.at(0,y-1.2,0),L,2.2,26.); [r.bulb((x,y+10,s*17),'ffe6b8',30,1.1,night=True) for x in(-30,30) for s in(-1,1)]; r.boxes=[(-L/2,L/2,y+3.2,-26,26),(-L/2,L/2,y+14.4,-26,-13),(-L/2,L/2,y+14.4,13,26)]; done(r,[((-110,20,90),(0,24,0),60),((20,34,6),(-30,31,20),76),((100,8,70),(40,20,20),66),((0,36,-4),(50,31,18),76)],7.,3)
def elcar(): # a carriage of the line, both ends alike
    L,h=54.,10.6; r=Room('rw_el_car',eye=(0,10,60)); sil='b9c0c3'; rib=lambda X,Y,c,a,b:np.ones((b,a,3))*hexc(sil)*(.8+.2*(((Y*c['H']*1.6)%1)>.5))[...,None]
    r.box(O.at(0,2.4+1.7,0),L,3.4,9.4,.25,'steel',sil,tex=rib,skip='b',dens=.8); r.box(O.at(0,2.4+h-1.,0),L,2.2,9.4,.9,'steel',sil,dens=.6); r.block(O.at(0,2.4+5.6,0),L-.2,4.8,9.2,'steel',sil,dens=.7); r.block(O.at(0,2.4+3.3,0),L+.06,.5,9.5,'steel','c43a2f',skip='tb',dens=.7); r.block(O.at(0,2.4+h+.2,0),L-6,.4,5,'steel','8b9396',dens=.4)
    r.block(O.at(0,1.9,0),L-4,1.2,7.6,'steel','2a2d30',skip='t',dens=.35)
    for e in(-1,1):
        for q in(-1.6,1.6):
            for z in(-2.4,2.4): r.lathe(Frame((e*(L/2-9)+q*2.,1.3,z)),[(1.3,-.25),(1.3,.25),(0,.25)],'steel','3a3d40',n=14,dens=.4)
        r.block(O.at(e*(L/2-9),1.6,0),9,1.,6,'steel','232528',dens=.35)
        E_=Frame((e*L/2,2.4,0),RY(e*pi/2)); r.flat(E_.at(0,5.6,.04),2.6,6.6,'poly','49545a',dens=.7); [r.flat(E_.at(s*2.9,6.6,.05),2.2,3.4,'poly','26323a',dens=.7) for s in(-1,1)]; r.flat(E_.at(0,7.4,.07),1.8,2.6,'poly','26323a',dens=.7); r.flat(E_.at(0,9.7,.06),4.4,1.1,'poly','ffb347',dens=.9,tex=image(words(176,44,'16181c',[('V  VERNON',88,22,30,'ffb347','Oswald:bold')]))); r.P[-1]['emt']=.8; [r.lathe(E_.at(s*3.4,3.2,0),[(.55,.05),(.55,.12),(0,.14)],'poly','fff2cc',n=12,dens=.8) for s in(-1,1)]; [r.P[-1-k].update(emt=1.) for k in range(2)]
    for s in(-1,1):
        S_=Frame((0,2.4+6.2,s*4.62),RY(0 if s>0 else pi))
        for i in range(8):
            x=(i-3.5)*6.5
            if i in(1,4,6): [r.flat(S_.at(x+q*1.15,-.9,.05),2.2,7.4,'steel','a9b1b4',dens=.8) for q in(-1,1)]; [r.flat(S_.at(x+q*1.15,.6,.08),1.5,3.,'poly','ffe8bd',dens=.8) for q in(-1,1)]; [r.P[-1-k].update(emt=.5) for k in range(2)]; r.block(S_.at(x,-.9,.08),.12,7.4,.1,'steel','4a5154',dens=.4)
            else: r.flat(S_.at(x,.6,.06),5.2,3.2,'poly','ffffff',tex=image(np.concatenate([np.ones((14,120,3))*np.array([1,.93,.76]),np.where((np.mgrid[0:50,0:120][1][...,None]//17)%2==0,np.array([1,.88,.66]),np.array([.86,.7,.5]))*(1-.3*np.mgrid[0:50,0:120][0][...,None]/50)],0)),dens=.9); r.P[-1]['emt']=.5; r.ring(S_.at(x,.6,0),5.5,3.5,.3,[(.08,0),(.08,.12),(-.1,.12),(-.1,0)],'steel','6d7578',q=2)
        r.letters(S_.at(-16,-3.3,.12),'V','Oswald:bold',1.4,.04,'poly','c43a2f',dens=1.4)
        for t_,x,f_,c_,k in(('5 AM',4,'Rubik Wet Paint','2fb7c4',3.2),('KEAP',-9.6,'Rubik Spray Paint','f2c23a',3.0),('low end',15,'Permanent Marker','e0508a',2.6)):
            if (s>0)==(t_!='KEAP'): r.letters(S_.at(x,-4.6 if s>0 else -4.4,.1),t_,f_,k,.03,'poly',c_,dens=1.4)
    r.boxes=[(-L/2,L/2,2.4+h,-4.7,4.7)]; done(r,[((-40,12,34),(0,7,0),58),((30,8,20),(6,8,0),66),((44,10,-14),(10,7,0),60),((0,7,30),(0,7,0),70)],15.,2)
def hoop(): # the basket of the yard: pole, board, ring with a chain net
    r=Room('rw_hoop',eye=(0,8,30)); r.tube(np.array([[0,0,-4.],[0,11.,-4.],[0,13.4,-1.2]]),.32,'steel','3a3f44',n=10,dens=.8); r.solid(O.at(0,6,-4),.8,12,.8); im=np.ones((140,200,3))*hexc('f2efe6'); cv2.rectangle(im,(3,3),(197,137),tuple(float(v) for v in hexc('c4402f')),5); cv2.rectangle(im,(68,60),(132,118),tuple(float(v) for v in hexc('c4402f')),5); r.box(O.at(0,13.4,-.9),7.6,5.2,.3,.05,'poly','f2efe6',dens=1.,skip='f'); r.flat(O.at(0,13.4,-.74),7.4,5.,'poly','ffffff',tex=image(im),dens=1.4)
    t=np.linspace(0,2*pi,19); c=np.array([0,11.5,.85]); r.tube(np.stack([c[0]+.98*np.cos(t),np.full(19,c[1]),c[2]+.98*np.sin(t)],1),.09,'steel','e2572b',n=6,round=False,dens=.9); r.block(O.at(0,11.5,-.4),.5,.3,.7,'steel','e2572b',dens=.7)
    for i in range(12): a,b=2*pi*i/12,2*pi*(i+.6)/12; r.tube(np.array([[c[0]+.95*math.cos(a),c[1],c[2]+.95*math.sin(a)],[c[0]+.66*math.cos(b),c[1]-.9,c[2]+.66*math.sin(b)],[c[0]+.6*math.cos(a+.2),c[1]-1.8,c[2]+.6*math.sin(a+.2)]]),.03,'steel','c9cfd2',n=5,round=False,dens=.4)
    r.mark('ring',(0,11.5,.85)); r.sky=(1.08,1.09,1.13); r.bake(dens=20,pages=1,rays=60,bounces=1,expo=1.08,tone=plain); r.out(); cv2.imwrite('/home/claude/rooms/out/rw_hoop.png',r.view((8,9,14),(0,9,0),60,900,560)[...,::-1])
def foodtruck(): # tacos by the kerb
    r=Room('rw_taco',eye=(0,8,40)); c1,c2='e8662f','f6ead2'; r.box(O.at(0,5.6,0),22,8.4,8.2,.5,'poly',c1,skip='b',dens=.9); r.box(O.at(0,8.6,0),22.1,2.6,8.3,.4,'poly',c2,skip='tb',dens=.8); r.box(O.at(12.6,4.6,0),4.6,6.,7.8,.8,'poly',c1,skip='b',dens=.9); r.flat(Frame((14.95,6.,0),RY(pi/2)),6.6,2.8,'poly','2c3a42',dens=.8); r.solid(O.at(1.4,5.,0),27,10,8.4)
    r.flat(O.at(-1.5,6.6,4.13),12,4.,'poly','ffffff',tex=image(scene(3,300,100,'')),dens=1.3); r.P[-1]['emt']=.5; r.ring(O.at(-1.5,6.6,4.05),12.4,4.4,.05,[(.2,0),(.2,.2),(-.2,.2),(-.2,0)],'steel','c9d0d4',q=1,crease=20); r.block(O.at(-1.5,4.3,5.),12.6,.3,2.,'steel','c9d0d4',dens=.8); r.block(Frame((-1.5,9.7,6.2),RX(-.35)),13,.25,4.6,'poly',c2,dens=.8); r.letters(O.at(-1.5,10.6,4.3),'TACOS EL FARO','Bungee',1.7,.25,'poly','fff0d0',side=('poly','7a2a14'),dens=1.4)
    for x in(-7.5,9.5):
        for z in(-3.6,3.6): r.lathe(Frame((x,1.6,z)),[(1.6,-.5),(1.6,.5),(.8,.52),(0,.4)],'poly','17181a',n=18,dens=.6)
    r.block(O.at(1,1.6,0),24,1.2,6,'steel','232528',skip='t',dens=.4); im=words(130,190,'23262a',[('ТАКО  $12',65,40,20,'ffd27a','Oswald:bold'),('НАЧОС  $10',65,74,20,'f4f0e6','Oswald:bold'),('ЛИМОНАД  $8',65,108,20,'f4f0e6','Oswald:bold')]); r.flat(O.at(6.8,6.2,4.14),2.8,4.1,'poly','ffffff',tex=image(im),dens=1.6)
    r.neon.append(dict(p=[-1.5,12.2,4.3],r=np.eye(3).ravel().tolist(),s=[14,.2,.2],c='ffb347')); r.bulb((-1.5,8.6,6.5),'ffdca8',20,1.3,night=True); r.mark('window',(-1.5,3.4,8)); r.boxes=[(-11,15,9.8,-4.1,4.1)]; done(r,[((-14,8,24),(0,6,0),60),((16,8,18),(2,6,0),62)],16.,2)
ALL={'el_span':span,'el_station':station,'el_end':lambda:station('el_end',(1,1)),'el_west':lambda:station('el_west',(-1,-1)),'el_car':elcar,'hoop':hoop,'taco':foodtruck,'walk_red':lambda:walk('walk_red','red','pizza',1),'walk_tan':lambda:walk('walk_tan','tan','barber',2,lin_='8d6b52',cor='3f4a44'),'walk_dark':lambda:walk('walk_dark','dark','records',3,n=5,cor='2c2a2c'),'walk_plum':lambda:walk('walk_plum','plum','pawn',4,lin_='d8cbb0',cor='5a4a3c'),
    'brown':lambda:brown('brown',1),'block_red':lambda:block6('block_red','brown',2),'block_tan':lambda:block6('block_tan','tan',3,'8f7a62'),'tower':lambda:tower('tower','brown',1),'corner':lambda:corner('corner','red',1),'corner2':lambda:corner('corner2','cream',2),'royale':royale,'store':lambda:store('store','red',0),'store2':lambda:store('store2','dark',1),'diner':diner}
FAR=['walk_red','walk_tan','walk_dark','walk_plum','brown','block_red','block_tan','tower','corner','corner2','royale','store','store2','diner','el_span','el_station','el_end','el_west','el_car','taco']
def together(): # all far bodies in one file, 200 studs apart
    M,P=[],{}
    for i,n in enumerate(FAR): z=np.load(f'/home/claude/rooms/out/rw_{n}_far.npz'); M.append((f'F{i+1:02d}',z['v']+np.array([200.*(i+1),0,0]),z['f'],z['n'],z['t'],i)); P[i]=z['page']; [M.append((f'L{i+1:02d}',z['lv']+np.array([200.*(i+1),0,0]),z['lf'],z['ln'],np.zeros((len(z['lv']),2)),None)) for _ in range(1) if len(z['lf'])]
    K3.write('/home/claude/rooms/out/rw_far.glb',M,P,q=90); print('together',len(M),os.path.getsize('/home/claude/rooms/out/rw_far.glb')//1024,'KB')
if __name__=='__main__':
    for n in WHAT:
        if n=='together': together()
        else: ALL[n]()
