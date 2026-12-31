"""Wall paintings of REDWATER, all of our own invention: letters, a heron, two carps, a boombox; and the floor of the ball court. python3 murals.py OUT"""
import sys,math,numpy as np,cv2; from PIL import Image,ImageDraw,ImageFont,ImageFilter
OUT=sys.argv[1] if len(sys.argv)>1 else '/tmp/murals'; import os; os.makedirs(OUT,exist_ok=True); FT='/home/claude/rooms/tex/'; SS=2
h=lambda c:tuple(int(c[i:i+2],16) for i in(0,2,4)); pi=math.pi
def canvas(w,hh,c): return Image.new('RGB',(w*SS,hh*SS),h(c))
def poly(d,P,c): d.polygon([(float(x)*SS,float(y)*SS) for x,y in P],fill=h(c))
def disc(d,x,y,r,c,r2=None): r2=r2 or r; d.ellipse([(x-r)*SS,(y-r2)*SS,(x+r)*SS,(y+r2)*SS],fill=h(c))
def line(d,P,c,w): d.line([(float(x)*SS,float(y)*SS) for x,y in P],fill=h(c),width=int(w*SS),joint='curve'); [disc(d,x,y,w/2,c) for x,y in(P[0],P[-1])]
def spline(P,n=24,closed=False):
    P=np.array(P,float); N=len(P); o=[]; R=range(N) if closed else range(N-1)
    for i in R:
        a,b,c,e=(P[(i-1)%N],P[i],P[(i+1)%N],P[(i+2)%N]) if closed else (P[max(0,i-1)],P[i],P[i+1],P[min(N-1,i+2)])
        t=np.linspace(0,1,n,endpoint=False)[:,None]; o.append(.5*(2*b+(c-a)*t+(2*a-5*b+4*c-e)*t**2+(3*b-a-3*c+e)*t**3))
    o=np.concatenate(o); return o if closed else np.vstack([o,P[-1:]])
def finish(im,name,wear=.10,brick=True,seed=1): # paint on a brick wall: joints show through, a little is worn
    im=im.resize((im.width//SS,im.height//SS),Image.LANCZOS); a=np.asarray(im)/255.; H,W=a.shape[:2]; q=np.random.default_rng(seed)
    if brick:
        y,x=np.mgrid[0:H,0:W]; bh,bw=11,30; row=y//bh; jx=((x+(row%2)*bw/2)%bw)<1.3; jy=(y%bh)<1.3; a=a*np.where(jx|jy,.80,1.)[...,None]; t=np.modf(np.sin(row*12.9+((x+(row%2)*bw/2)//bw)*78.2)*437.5)[0]; a=a*(1+.045*t)[...,None]
    n=cv2.resize(q.normal(0,1,(H//6+1,W//6+1)).astype(np.float32),(W,H),interpolation=cv2.INTER_CUBIC)+cv2.resize(q.normal(0,1,(H//40+1,W//40+1)).astype(np.float32),(W,H),interpolation=cv2.INTER_CUBIC)
    m=np.clip((n-2.35)*1.5,0,1)[...,None]*min(1,wear*8); a=a*(1-m)+np.array([.44,.29,.23])*m; a*=(1+.03*n)[...,None]
    Image.fromarray((np.clip(a,0,1)*255).astype(np.uint8)).save(f'{OUT}/{name}.png'); print(name,W,H)
def letters(): # REDWATER in blocks with a shadow, a sun and drops
    W,H=1024,512; im=canvas(W,H,'f2b84b'); d=ImageDraw.Draw(im)
    for i in range(24): a=i*pi/12; poly(d,[(512,360),(512+1100*math.cos(a),360+1100*math.sin(a)),(512+1100*math.cos(a+pi/24),360+1100*math.sin(a+pi/24))],'ee9a3a')
    for r,c in((210,'e8562f'),(170,'f07a3a'),(126,'f8a94a')): disc(d,512,300,r,c)
    for k,(c,y,a) in enumerate((('1f6f7a',372,16),('19525f',402,13),('123b49',436,11))): poly(d,[(0,H)]+[(x,y+a*math.sin(x/54+k*1.9)) for x in range(0,W+8,8)]+[(W,H)],c)
    f=ImageFont.truetype(FT+'Bungee-Regular.ttf',150*SS); t='REDWATER'; bb=d.textbbox((0,0),t,font=f); w=(bb[2]-bb[0]); x0=(W*SS-w)//2-bb[0]
    L=Image.new('RGBA',im.size,(0,0,0,0)); e=ImageDraw.Draw(L); X=x0
    for i,ch in enumerate(t):
        cw=d.textlength(ch,font=f); g=Image.new('RGBA',(int(cw+80*SS),300*SS),(0,0,0,0)); G=ImageDraw.Draw(g); O=(40*SS,40*SS)
        for k in range(22*SS,0,-2): G.text((O[0]+k,O[1]+k),ch,font=f,fill=h('2a1430')+(255,),stroke_width=7*SS,stroke_fill=h('2a1430')+(255,))
        G.text(O,ch,font=f,fill=h('fff4dc')+(255,),stroke_width=7*SS,stroke_fill=h('2a1430')+(255,)); M=Image.new('L',g.size,0); ImageDraw.Draw(M).text(O,ch,font=f,fill=255); gr=np.zeros((g.size[1],g.size[0],3),np.uint8); yy=np.linspace(0,1,g.size[1])[:,None]; A=np.array(h('ff5a7a'));B=np.array(h('ffe08a')); T=np.clip((yy-.24)/.42,0,1); gr[:]=(B*(1-T)+A*T)[:,None,:]; gi=Image.fromarray(gr); g.paste(gi,(0,0),M)
        hl=Image.new('L',g.size,0); hd=ImageDraw.Draw(hl); hd.rectangle([0,O[1]+42*SS,g.size[0],O[1]+58*SS],fill=130); g.paste(Image.new('RGB',g.size,(255,255,255)),(0,0),Image.fromarray((np.asarray(M)/255.*np.asarray(hl)).astype(np.uint8)))
        g=g.rotate([5,-4,3,-3,4,-5,3,-4][i],resample=Image.BICUBIC); L.alpha_composite(g,(int(X-40*SS),int((118+[0,14,-6,10,-8,12,-2,8][i])*SS))); X+=cw
    im.paste(L,(0,0),L); d=ImageDraw.Draw(im); q=np.random.default_rng(4)
    for _ in range(16): x,y,r=q.uniform(30,W-30),q.uniform(24,110),q.uniform(4,13); disc(d,x,y,r,'fff0c8'); disc(d,x-r*.25,y-r*.25,r*.35,'ffffff')
    for x in(116,310,498,690,872): l=q.uniform(30,74); line(d,[(x,330),(x,330+l)],'ff5a7a',7); disc(d,x,332+l,6.5,'ff5a7a')
    finish(im,'mural_letters',.09)
def heron(): # a heron before the moon
    W,H=768,1024; im=canvas(W,H,'16304a'); d=ImageDraw.Draw(im)
    for i in range(9): c=np.array(h('16304a'))*(1-i/9)+np.array(h('e8784a'))*(i/9); d.rectangle([0,(520+i*44)*SS,W*SS,H*SS],fill=tuple(int(v) for v in c))
    disc(d,470,330,236,'f6d58a'); disc(d,470,330,196,'fbe6b0')
    q=np.random.default_rng(2); [disc(d,q.uniform(0,W),q.uniform(0,420),q.uniform(1.2,3.2),'f6e6c0') for _ in range(40)]
    for k,(c,y) in enumerate((('2f7f86',800),('22626e',860),('184856',925))): poly(d,[(0,H)]+[(x,y+18*math.sin(x/62+k*2.1)+6*math.sin(x/21+k)) for x in range(0,W+8,8)]+[(W,H)],c)
    for x,y,l in((70,790,300),(110,800,360),(46,810,240),(660,800,330),(704,812,260),(620,806,220)): line(d,spline([(x,y+90),(x+8,y-l*.5),(x+22,y-l)]),'0f2f33',7); disc(d,x+22,y-l-6,9,'7a4a2a',34)
    body=spline([(300,560),(372,498),(470,520),(560,600),(640,700),(560,690),(480,706),(380,690),(312,640)],closed=True); poly(d,body,'dfe8ec'); 
    neck=spline([(330,600),(300,500),(352,420),(392,350),(350,280),(290,262)]); line(d,neck,'dfe8ec',46); line(d,spline([(344,600),(318,500),(368,424),(406,350),(364,290)]),'b9c9d2',12)
    disc(d,286,262,40,'dfe8ec',32); poly(d,[(262,246),(262,280),(90,300)],'f2a83a'); poly(d,[(262,264),(262,280),(90,300)],'d9822a'); disc(d,276,254,7,'14202c'); line(d,spline([(300,240),(360,226),(440,262)]),'22384c',12); line(d,spline([(300,246),(352,246),(410,286)]),'22384c',8)
    for i in range(6): poly(d,spline([(400+i*14,560+i*18),(520+i*12,590+i*20),(668-i*4,716+i*10),(500+i*8,664+i*10)],closed=True),['8fb0c2','7a9db2','668aa2','537790','40647e','2f526c'][i])
    line(d,[(430,690),(436,800),(424,930)],'e0923a',11); line(d,[(490,694),(520,790),(470,860)],'e0923a',11); line(d,[(424,930),(396,944)],'e0923a',8); line(d,[(424,930),(456,944)],'e0923a',8)
    for x,y,r in((160,905,62),(610,950,74),(310,985,52)): disc(d,x,y,r,'2f8f5a',r*.26); disc(d,x-4,y-3,r*.8,'46a86a',r*.18); poly(d,[(x+r*.2+math.cos(t)*r*.32*(1 if j%2 else .5),y-r*.22+math.sin(t)*r*.3*(1 if j%2 else .5)) for j,t in enumerate(np.linspace(0,2*pi,17)[:-1])],'f27a9a')
    finish(im,'mural_heron',.08,seed=3)
def koi(): # two carps in a ring of water
    W=H=1024; im=canvas(W,H,'e9dcc0'); d=ImageDraw.Draw(im); disc(d,512,512,470,'1d5560'); disc(d,512,512,438,'2a7480'); disc(d,512,512,300,'338894'); disc(d,512,512,170,'44a0a8')
    q=np.random.default_rng(5)
    for r in(420,360,250,205,120): 
        for k in range(5): a=q.uniform(0,2*pi); line(d,[(512+r*math.cos(a+t),512+r*math.sin(a+t)) for t in np.linspace(0,.34,14)],'8fd0d0',5)
    for f,(c1,c2,c3) in enumerate((('f4efe2','e4502f','c43a22'),('f2a93a','f7efe0','d97f22'))):
        A=f*pi; R=292; P=lambda t,o:(512+(R+o)*math.cos(A+t),512+(R+o)*math.sin(A+t)); T=np.linspace(-.95,.95,40); wd=lambda t:84*max(0,1-((t+.12)/1.02)**2)**.62*(1-.32*max(0,t))
        tail=[P(t,o) for t,o in((.86,0),(1.18,86),(1.50,120),(1.34,30),(1.52,-60),(1.42,-132),(1.12,-74))]; poly(d,spline(tail,closed=True),c2); [line(d,[P(.95,0),P(1.4,o)],c3,4) for o in(80,40,-30,-80)]
        for s in(-1,1): fin=[P(t,s*o) for t,o in((-.42,62),(-.16,150),(.04,164),(-.06,70))]; poly(d,spline(fin,closed=True),c2); [line(d,[P(-.28,s*70),P(t,s*146)],c3,3) for t in(-.14,-.05,.02)]
        poly(d,[P(t,wd(t)) for t in T]+[P(t,-wd(t)) for t in T[::-1]],c1)
        for t0,o0,rr in((-.5,18,58),(-.08,-24,64),(.34,14,48)): poly(d,spline([P(t0+math.cos(a)*rr/300*(1+.2*math.sin(3*a+f)),o0+math.sin(a)*rr*.8) for a in np.linspace(0,2*pi,9)[:-1]],closed=True),c2)
        for i,t in enumerate(np.linspace(-.45,.72,14)):
            for o in np.arange(-.78,.79,.26): r=11; x,y=P(t+(.04 if int(round(o/.26))%2 else 0),o*wd(t)); d.arc([(x-r)*SS,(y-r)*SS,(x+r)*SS,(y+r)*SS],math.degrees(A+t)+100,math.degrees(A+t)+260,fill=h('2a2a2a'),width=2*SS)
        for s in(-1,1): x,y=P(-.80,s*34); disc(d,x,y,11,'fff6e0'); disc(d,x,y,6,'101418'); line(d,[P(-.93,s*16),P(-1.10,s*46)],c3,5)
    finish(im,'mural_koi',.07,seed=7)
def boombox(): # music out of a big box
    W,H=1024,768; im=canvas(W,H,'5a2a7a'); d=ImageDraw.Draw(im); C=['f2578a','ff8a4a','ffc94a','4ac6b0','3f8fd8']
    for i in range(30): a=i*2*pi/30; poly(d,[(512,430),(512+1300*math.cos(a),430+1300*math.sin(a)),(512+1300*math.cos(a+pi/30),430+1300*math.sin(a+pi/30))],'6c3490')
    for i in range(5): line(d,spline([(-20,250-i*30),(180,170-i*34),(360,240-i*30),(560,140-i*26),(760,214-i*30),(1050,110-i*26)]),C[i],25)
    d.rounded_rectangle([150*SS,300*SS,874*SS,690*SS],34*SS,fill=h('14161c')); d.rounded_rectangle([170*SS,320*SS,854*SS,670*SS],26*SS,fill=h('2c3240')); line(d,[(250,300),(250,236),(774,236),(774,300)],'14161c',26)
    for x in(308,716):
        for r,c in((124,'0e1014'),(112,'c9ced6'),(100,'1a1d24'),(66,'2f3542'),(34,'c9ced6'),(24,'f2578a')): disc(d,x,520,r,c)
        for i in range(24): a=i*pi/12; line(d,[(x+72*math.cos(a),520+72*math.sin(a)),(x+94*math.cos(a),520+94*math.sin(a))],'3f4656',4)
    d.rounded_rectangle([430*SS,470*SS,594*SS,600*SS],10*SS,fill=h('0e1014')); d.rounded_rectangle([442*SS,482*SS,582*SS,560*SS],8*SS,fill=h('ffc94a')); [disc(d,x,520,17,'14161c') or disc(d,x,520,8,'f4efe2') for x in(482,542)]
    [d.rounded_rectangle([(440+i*30)*SS,612*SS,(464+i*30)*SS,632*SS],4*SS,fill=h(C[i])) for i in range(5)]; d.rectangle([420*SS,346*SS,604*SS,404*SS],fill=h('0e1014'))
    for i in range(14): v=[.4,.7,.9,.6,.8,1,.5,.75,.95,.65,.85,.55,.7,.4][i]; d.rectangle([(428+i*12.4)*SS,(400-48*v)*SS,(436+i*12.4)*SS,400*SS],fill=h('4ac6b0' if v<.8 else 'f2578a'))
    for x in(210,250,774,814): disc(d,x,366,14,'c9ced6'); disc(d,x,366,6,'2c3240')
    for x,y,r,c in((90,640,64,0),(150,720,48,2),(60,540,40,3),(944,640,66,1),(890,724,50,4),(976,540,42,2),(500,730,40,0),(560,744,32,3)):
        for k in range(7): a=k*2*pi/7; disc(d,x+r*.62*math.cos(a),y+r*.62*math.sin(a),r*.42,C[c])
        disc(d,x,y,r*.34,'fff0c8')
    for x,y,s in((120,120,1.),(900,330,.9),(70,330,.8)): line(d,[(x,y),(x,y-70*s)],'fff4dc',8*s); disc(d,x-12*s,y,17*s,'fff4dc',13*s); line(d,[(x,y-70*s),(x+34*s,y-52*s)],'fff4dc',9*s)
    finish(im,'mural_boombox',.08,seed=9)
def court(): # the floor of the ball court: painted by the quarter; 100 x 56 studs
    W,H=1024,574; im=canvas(W,H,'2f6f86'); d=ImageDraw.Draw(im); k=W/100
    d.rectangle([4*k*SS,3*k*SS,96*k*SS,53*k*SS],fill=h('d9643a')); poly(d,spline([(4*k,40*k),(24*k,22*k),(46*k,34*k),(70*k,14*k),(96*k,24*k)]).tolist()+[(96*k,53*k),(4*k,53*k)],'e88a3c'); poly(d,spline([(4*k,49*k),(26*k,36*k),(50*k,46*k),(74*k,28*k),(96*k,38*k)]).tolist()+[(96*k,53*k),(4*k,53*k)],'f2b84b')
    w='fbf6ea'; R=lambda a,b,c,e,t=3.4:[line(d,p,w,t) for p in([(a*k,b*k),(c*k,b*k)],[(c*k,b*k),(c*k,e*k)],[(c*k,e*k),(a*k,e*k)],[(a*k,e*k),(a*k,b*k)])]
    disc(d,50*k,28*k,8*k,'2f6f86'); R(4,3,96,53); line(d,[(50*k,3*k),(50*k,53*k)],w,3.4); d.arc([42*k*SS,20*k*SS,58*k*SS,36*k*SS],0,360,fill=h(w),width=int(3.4*SS))
    for s in(-1,1):
        X=lambda x:(50+s*(x-50))*k; a,b=sorted((X(96),X(77))); d.rectangle([a*SS,20*k*SS,b*SS,36*k*SS],fill=h('2f6f86')); [line(d,p,w,3.4) for p in([(X(96),20*k),(X(77),20*k)],[(X(77),20*k),(X(77),36*k)],[(X(77),36*k),(X(96),36*k)])]
        d.arc([(X(77)-6*k)*SS,22*k*SS,(X(77)+6*k)*SS,34*k*SS],90 if s>0 else -90,270 if s>0 else 90,fill=h(w),width=int(3.4*SS)); cx=X(90.5); r=23*k; d.arc([(cx-r)*SS,28*k*SS-r*SS,(cx+r)*SS,28*k*SS+r*SS],(98 if s>0 else -82),(262 if s>0 else 82),fill=h(w),width=int(3.4*SS)); 
    f=ImageFont.truetype(FT+'Bungee-Regular.ttf',int(5*k*SS)); d.text((50*k*SS,28*k*SS),'RW',font=f,fill=h('f2b84b'),anchor='mm'); finish(im,'court_floor',.07,brick=False,seed=11)
letters();heron();koi();boombox();court()
