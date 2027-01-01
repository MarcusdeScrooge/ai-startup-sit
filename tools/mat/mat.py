"""Seamless materials of the city, computed (no photographs): colour (neutral, about .8 bright: the colour of a part tints it), normal (OpenGL: green looks up), roughness.
usage: mat.py name[,name..] ; all: mat.py all ; sheet: mat.py sheet"""
import numpy as np,cv2,sys,os
OUT=os.path.join(os.path.dirname(os.path.abspath(__file__)),'out'); N=1024; F=np.float32
def rs(s): return np.random.default_rng(s)
def noise(cells,seed,n=N): # smooth periodic noise 0..1
    cx,cy=cells if isinstance(cells,tuple) else (cells,cells); g=rs(seed).random((cy,cx)).astype(F); g=np.pad(g,2,mode='wrap'); sx,sy=-(-n//cx),-(-n//cy)
    q=cv2.resize(g,((cx+4)*sx,(cy+4)*sy),interpolation=cv2.INTER_CUBIC)[2*sy:(2+cy)*sy,2*sx:(2+cx)*sx]
    return np.clip(q if q.shape==(n,n) else cv2.resize(q,(n,n),interpolation=cv2.INTER_AREA),0,1)
def fbm(cells,oct,seed,gain=.5):
    a=np.zeros((N,N),F); k=1.;t=0.
    for o in range(oct):
        c=cells*2**o
        if c>N//2: break
        a+=noise(c,seed+o)*k; t+=k; k*=gain
    return a/t
def blur(a,s): p=int(s*4)+2; return cv2.GaussianBlur(np.pad(a,p,mode='wrap'),(0,0),s)[p:-p,p:-p]
def grain(seed,s=.6): g=rs(seed).standard_normal((N,N)).astype(F); g=blur(g,s); return g/g.std()
def worley(count,seed): # distance to the nearest and the second point, index of the nearest; periodic
    p=rs(seed).random((count,2))*N; P=np.concatenate([p+[dx*N,dy*N] for dx in(-1,0,1) for dy in(-1,0,1)]); idx=np.tile(np.arange(count),9)
    k=(P[:,0]>-160)&(P[:,0]<N+160)&(P[:,1]>-160)&(P[:,1]<N+160); P,idx=P[k],idx[k]
    from scipy.spatial import cKDTree
    y,x=np.mgrid[0:N,0:N]; d,i=cKDTree(P).query(np.stack([x.ravel(),y.ravel()],1),k=2,workers=2); return d[:,0].reshape(N,N).astype(F),d[:,1].reshape(N,N).astype(F),idx[i[:,0]].reshape(N,N)
def normal(h,k): # h in texels
    gx=(np.roll(h,-1,1)-np.roll(h,1,1))*.5*k; gy=(np.roll(h,-1,0)-np.roll(h,1,0))*.5*k; n=np.stack([-gx,gy,np.ones_like(h)],-1); return n/np.linalg.norm(n,axis=-1,keepdims=True)
def ao(h,s,k): return np.clip(1-np.maximum(blur(h,s)-h,0)*k,.35,1)
def crack(seed,count,width=1.2,wild=1.): # thin wandering lines, periodic
    im=np.zeros((N,N),np.uint8); r=rs(seed)
    for _ in range(count):
        x,y=r.random(2)*N; a=r.random()*6.283
        for _ in range(int(r.integers(60,240))):
            a+=r.normal(0,.28*wild); x2,y2=x+np.cos(a)*5,y+np.sin(a)*5
            for dx in(-N,0,N):
                for dy in(-N,0,N):
                    if -9<x+dx<N+9 and -9<y+dy<N+9: cv2.line(im,(int((x+dx)*16),int((y+dy)*16)),(int((x2+dx)*16),int((y2+dy)*16)),255,1,cv2.LINE_AA,4)
            x,y=x2%N,y2%N
    return np.clip(blur(im.astype(F)/255,width*.6)*1.6,0,1)
def save(name,col,nor,rou):
    if col.ndim==2: col=np.repeat(col[...,None],3,2)
    cv2.imwrite(f'{OUT}/{name}_c.png',(np.clip(col[...,::-1],0,1)*255+.5).astype(np.uint8)); cv2.imwrite(f'{OUT}/{name}_n.png',((nor[...,::-1]*.5+.5)*255+.5).astype(np.uint8)); cv2.imwrite(f'{OUT}/{name}_r.png',cv2.resize((np.clip(rou,0,1)*255+.5).astype(np.uint8),(512,512),interpolation=cv2.INTER_AREA))
    print(name,'mean',col.mean((0,1)).round(3),'rough',round(float(rou.mean()),2))
def level(c,mean): return np.clip(c*(mean/c.mean()),0,1)
def tint(g,a): return g[...,None]*(np.array(a,F)[None,None])
# ------------------------------------------------------------------ the ground
def asphalt(): # stones of 4..12 texels in dark binder, worn; patches, fine cracks, drops of oil
    d,e,i=worley(26000,1); size=rs(2).random(26000).astype(F); tone=rs(3).random(26000).astype(F)[i]; edge=np.clip((e-d)/2.6,0,1); stone=edge*np.clip(size[i]*1.5-.15,0,1)
    wear=fbm(4,5,11); patch=np.clip((fbm(3,4,21)-.52)*7,0,1); c=.60+.30*stone*(.35+tone*.95)+.05*grain(4,.7)*.5+.10*(wear-.5)-.04*patch
    cr=crack(31,4,.9,.55); c*=1-.34*cr; oil=np.clip((fbm(6,4,41)-.62)*6,0,1); c*=1-.10*oil
    h=2.2*stone*(.5+.8*tone)+.35*grain(5,.8)-1.6*cr+1.2*wear; save('asphalt',tint(level(c*ao(h,3,.10),.72),(1.0,1.0,1.0)),normal(h,.75),np.clip(.50+.17*(wear-.5)+.12*stone*tone-.16*np.clip((fbm(3,5,47)-.5)*3,0,1)-.10*oil+.025*grain(6,1.),.24,.8)) # R124: damp winter asphalt: the low sun and the lamps lie on it
def street(): # R176: the same stones on a wider tile, dry and dull: no lamp and no low sun may lie on a road. Pale and dark fields, grit; cracks would repeat, they lie on top (road.py)
    d,e,i=worley(38000,1); size=rs(2).random(38000).astype(F); tone=rs(3).random(38000).astype(F)[i]; edge=np.clip((e-d)/2.2,0,1); stone=edge*np.clip(size[i]*1.5-.15,0,1)
    wear=fbm(4,5,11); mid=fbm(11,4,13); c=.60+.26*stone*(.35+tone*.95)+.05*grain(4,.7)*.5+.13*(wear-.5)+.08*(mid-.5); grit=blur((rs(9).random((N,N))>.9982).astype(F),.7)*3; c+=.16*np.clip(grit,0,1)
    h=2.4*stone*(.5+.8*tone)+.35*grain(5,.8)+1.2*wear
    save('street',tint(level(c*ao(h,3,.10),.72),(1.0,.995,.985)),normal(h,.80),np.clip(.93+.05*(wear-.5)-.05*stone*tone+.02*grain(6,1.),.84,1))
def slabs(): # a New York sidewalk: poured squares with tooled joints, trowel marks, stains, gum. Four squares a tile
    y,x=np.mgrid[0:N,0:N].astype(F); s=N//2; fx,fy=np.minimum(x%s,s-x%s),np.minimum(y%s,s-y%s); wob=(fbm(8,3,5)-.5)*3; d=np.minimum(fx,fy)+wob; joint=np.clip((6.5-d)/3,0,1); lip=np.clip((22-d)/13,0,1)*(1-joint)
    cell=((x//s)+2*(y//s)).astype(int); tone=np.array([.03,-.045,-.01,.035],F)[cell]; big=fbm(3,5,7); fine=fbm(32,4,9); g=grain(3,.6)
    c=.80+tone+.13*(big-.5)+.10*(fine-.5)+.018*g+.035*lip; pores=(rs(8).random((N,N))>.9965).astype(F); pores=blur(pores,1.)*5; c-=.10*np.clip(pores,0,1)
    gum=np.zeros((N,N),F); r=rs(12)
    for _ in range(26): cv2.ellipse(gum,(int(r.integers(20,N-20)),int(r.integers(20,N-20))),(int(r.integers(5,11)),int(r.integers(4,9))),int(r.integers(0,180)),0,360,float(r.uniform(.35,1)),-1,cv2.LINE_AA)
    c-=.26*blur(gum,1.2); drip=np.clip((fbm(5,5,17)-.60)*5,0,1); c-=.10*drip; c*=1-.46*joint
    h=-7*joint-1.6*np.clip((26-d)/20,0,1)**2+.9*fine+.28*g-1.2*np.clip(pores,0,1)+.5*blur(gum,1.5); save('slabs',tint(level(c*ao(h,5,.05),.80),(1.0,.992,.975)),normal(h,.8),np.clip(.83-.06*lip+.05*(fine-.5)+.10*joint-.12*gum,0,1))
def concrete(): # cast wall: shutter lines, bubbles, streaks of rain
    big=fbm(3,6,51); fine=fbm(24,4,52); st=noise((32,2),53)*.6+noise((64,4),54)*.4; g=grain(55,.6); c=.80+.15*(big-.5)+.07*(fine-.5)+.09*(st-.5)+.015*g
    r=rs(56); hole=np.zeros((N,N),F)
    for _ in range(260): cv2.circle(hole,(int(r.integers(6,N-6)),int(r.integers(6,N-6))),int(r.choice([1,1,2,2,3,4])),float(r.uniform(.4,1)),-1,cv2.LINE_AA)
    hole=blur(hole,.8); y=np.arange(N)[:,None]; line=np.clip((3-np.abs((y%512)-256))/2,0,1)*np.ones((1,N)); line=line.astype(F)*(.6+.4*noise(16,57)); c*=(1-.42*hole); h=.9*fine+1.2*big+.25*g-3*hole
    save('concrete',tint(level(c,.80),(1.,.995,.985)),normal(h,.75),np.clip(.80+.08*(fine-.5)+.08*hole,0,1))
def bricks(): # running bond, twelve courses of four; lime mortar set back, every brick its own burn
    H,W=N/12,N/4; y,x=np.mgrid[0:N,0:N].astype(F); wx=x+(fbm(16,3,61)-.5)*3; wy=y+(fbm(16,3,62)-.5)*3; sh=((wy//H).astype(int)%2)*(W/2); u=(wx+sh)%W; v=wy%H; col=(((wx+sh)//W).astype(int))%4; row=((wy//H).astype(int))%12
    d=np.minimum(np.minimum(u,W-u),np.minimum(v,H-v)); m=np.clip((6.2-d)/2.2,0,1); idx=row*4+col; r=rs(63); tone=r.normal(0,.085,64).astype(F)[idx]; warm=r.normal(0,.03,64).astype(F)[idx]; dark=(r.random(64)>.88)[idx]
    fine=fbm(48,3,64); g=grain(65,.7); pit=np.clip(blur((rs(66).random((N,N))>.994).astype(F),1.3)*7,0,1); c=.78+tone-.17*dark+.12*(fine-.5)+.03*g-.16*pit; tilt=(r.normal(0,1,64).astype(F)[idx]*(u/W-.5)+r.normal(0,1,64).astype(F)[idx]*(v/H-.5))*1.6
    rgb=np.stack([c*(1+warm),c,c*(1-warm)],-1); mc=.86+.10*(fbm(40,3,67)-.5)+.03*grain(68,.7); rgb=rgb*(1-m[...,None])+(mc*np.ones(1))[...,None]*np.array([1.,.985,.95],F)*m[...,None]; soot=fbm(3,5,69); rgb*=(1-.16*np.clip(soot-.45,0,1)*2)[...,None]
    h=(1-m)*(5+tilt+1.1*fine+.4*g-2.2*pit)+m*(.8*fbm(64,2,70)); a=ao(h,4,.06); rgb*=a[...,None]; rgb*=.78/rgb.mean(); save('bricks',np.clip(rgb,0,1),normal(h,.62),np.clip(.84+.08*m-.05*dark+.04*(fine-.5),0,1))
def ashlar(name='ashlar',seed=80,mean=.82): # sawn limestone, courses of three heights, hairline joints
    y,x=np.mgrid[0:N,0:N].astype(F); hs=[0,300,512,812,1024]; W=[2,3,2,3]; c=np.zeros((N,N),F); m=np.zeros((N,N),F); r=rs(seed); t=np.zeros((N,N),F)
    for k in range(4):
        a,b=hs[k],hs[k+1]; w=N/W[k]; u=(x[a:b]+(w/2 if k%2 else 0))%w; v=y[a:b]-a; d=np.minimum(np.minimum(u,w-u),np.minimum(v,(b-a)-v)); m[a:b]=np.clip((3.4-d)/1.8,0,1); t[a:b]=r.normal(0,.030,W[k]).astype(F)[(((x[a:b]+(w/2 if k%2 else 0))//w).astype(int))%W[k]]
    vein=np.abs(fbm(3,6,seed+1)-.5)*2; bed=noise((3,48),seed+2)*.5+noise((5,96),seed+3)*.5; fine=fbm(40,4,seed+4); g=grain(seed+5,.6); fos=np.clip(blur((rs(seed+6).random((N,N))>.9975).astype(F),1.6)*12,0,1)
    c=.84+t+.07*(bed-.5)+.06*(fine-.5)-.05*np.clip(.25-vein,0,1)*3+.012*g-.07*fos; rain=np.clip((noise((48,3),seed+7)-.6)*2.2,0,1); c-=.06*rain; c*=1-.50*m; h=-4.5*m+.7*fine+.5*bed+.22*g-1.2*fos
    save(name,tint(level(c,mean),(1.,.988,.955)),normal(h,.7),np.clip(.72+.08*(fine-.5)+.16*m+.06*rain,0,1))
def granite(): # polished: grains of three minerals
    d,e,i=worley(9000,91); r=rs(92).random(9000); pal=np.where(r<.52,.86,np.where(r<.82,.68,.40)).astype(F); c=pal[i]*np.clip(.86+.5*np.clip((e-d)/5,0,1)*.28,0,1); c=blur(c,.7)+.05*(fbm(32,3,93)-.5)+.015*grain(94,.6); h=.35*blur(pal[i],.8)+.08*grain(95,.8); save('granite',tint(level(c,.78),(1.,.995,.985)),normal(h,.5),np.clip(.34+.10*(1-pal[i])+.05*fbm(16,3,96),0,1))
def setts(): # granite setts: rows of worn blocks
    r=rs(101); y,x=np.mgrid[0:N,0:N].astype(F); R=12; H=N/R; h=np.zeros((N,N),F); c=np.zeros((N,N),F); m=np.ones((N,N),F); wx=x+(fbm(10,3,102)-.5)*14; wy=y+(fbm(10,3,103)-.5)*12; row=((wy//H).astype(int))%R; v=wy%H
    for k in range(R):
        n=8; cut=np.sort(((np.arange(n)+.3+r.uniform(-.17,.17,n))*N/n+(k%2)*N/n/2)%N); M=row==k; q=wx[M]%N; j=np.searchsorted(cut,q)%n; a=cut[(j-1)%n]; b=cut[j]; w=(b-a)%N; u=(q-a)%N; dx=np.minimum(u,w-u); dy=np.minimum(v[M],H-v[M]); d=np.minimum(dx,dy); s=np.clip((d-4)/17,0,1); s=1-(1-s)**2; top=r.uniform(-1.8,1.8,n)[j]; h[M]=s*(9+top); c[M]=r.uniform(.62,.95,n)[j]; m[M]=np.clip((5.5-d)/2.5,0,1)
    fine=fbm(48,3,104); d,e,i=worley(14000,105); sp=rs(106).random(14000).astype(F)[i]; c=c*(.84+.22*sp)+.08*(fine-.5); c=c*(1-m)+m*(.42+.2*fbm(64,2,107)); h=h+.8*fine+.5*sp; save('setts',tint(level(c*ao(h,6,.035),.74),(1.,.995,.98)),normal(h,.6),np.clip(.62+.26*m+.1*(fine-.5),0,1))
def plaster(): fine=fbm(20,5,111); tr=noise((6,28),112)*.6+noise((12,56),113)*.4; g=grain(114,.7); c=.90+.05*(fbm(3,5,115)-.5)+.03*(fine-.5)+.008*g; h=1.1*fine+.8*tr+.18*g; save('plaster',tint(level(c,.90),(1.,.998,.99)),normal(h,.42),np.clip(.80+.06*(fine-.5),0,1))
def planks(): # floor and wall boards
    B=6; W=N/B; y,x=np.mgrid[0:N,0:N].astype(F); b=(x//W).astype(int); r=rs(121); u=x%W; off=(r.random(B)*N).astype(int); yy=(y+off[b])%N; cut=np.clip((2.6-np.minimum(yy,N-yy))/1.4,0,1); edge=np.clip((3.2-np.minimum(u,W-u))/1.7,0,1); m=np.maximum(cut,edge)
    base=noise((96,3),122)*.45+noise((192,5),123)*.35+noise((48,2),124)*.2; wave=fbm(4,3,125); ring=.5+.5*np.sin((u/W*7+wave*4+r.random(B)[b]*9)*2.2); tone=r.normal(0,.055,B).astype(F)[b]; c=.76+tone+.26*(base-.5)+.10*(ring-.5)+.012*grain(126,.6); knot=np.zeros((N,N),F)
    for _ in range(7): cv2.ellipse(knot,(int(r.integers(40,N-40)),int(r.integers(40,N-40))),(int(r.integers(6,11)),int(r.integers(11,22))),0,0,360,1.,-1,cv2.LINE_AA)
    c-=.24*blur(knot,3); c*=1-.6*m; h=1.3*base-5*m; rgb=c[...,None]*np.array([1.,.985,.96],F); rgb*=.76/rgb.mean(); save('planks',np.clip(rgb,0,1),normal(h,.6),np.clip(.50+.14*(base-.5)+.3*m,0,1))
def wood(): # one board: quiet grain
    base=noise((160,3),131)*.45+noise((256,6),132)*.3+noise((64,2),133)*.25; wave=fbm(3,4,134); x=np.arange(N)[None,:]/N; ring=.5+.5*np.sin((x*2*np.pi*9)+wave*7); c=.78+.22*(base-.5)+.07*(ring-.5)+.01*grain(135,.6); h=.9*base; save('wood',tint(level(c,.78),(1.,.985,.96)),normal(h,.45),np.clip(.46+.12*(base-.5),0,1))
def grass(): # a mown lawn seen from above: thousands of blades
    r=rs(141); col=np.full((N,N),.34,F); h=np.zeros((N,N),F); clump=fbm(6,4,142)
    for z in range(4):
        for _ in range(5200):
            x,y=r.random(2)*N; a=r.random()*6.283; L=r.uniform(12,30); w=int(r.choice([1,2,2,3])); s=.40+.13*z+r.uniform(-.08,.15)+.25*(clump[int(y),int(x)]-.5); p=(x,y); q=(x+np.cos(a)*L,y+np.sin(a)*L)
            for dx in(-N,0,N):
                for dy in(-N,0,N):
                    if -32<x+dx<N+32 and -32<y+dy<N+32: P=(int((p[0]+dx)*8),int((p[1]+dy)*8)); Q=(int((q[0]+dx)*8),int((q[1]+dy)*8)); cv2.line(col,P,Q,float(s),w,cv2.LINE_AA,3); cv2.line(h,P,Q,float(z+1+s),w,cv2.LINE_AA,3)
    col=blur(col,.6); warm=fbm(12,3,143)-.5; dry=np.clip((fbm(24,3,144)-.62)*5,0,1); rgb=np.stack([col*(1+.35*warm+.25*dry),col*(1.02+.05*warm),col*(.82-.3*warm)],-1); rgb*=.72/rgb.mean(); save('grass',np.clip(rgb,0,1),normal(blur(h,.9),.55),np.clip(.88-.1*(col-.5),0,1))
def slate(): # split stone flags of different size
    d,e,i=worley(26,151); r=rs(152); tone=r.normal(0,.07,26).astype(F)[i]; w=(fbm(16,3,153)-.5)*8; m=np.clip((7-(e-d)-w)/4,0,1); lay=fbm(5,6,154); fine=fbm(40,3,155); c=.76+tone+.20*(lay-.5)+.08*(fine-.5)+.012*grain(156,.6); c*=1-.5*m; step=np.floor(lay*9)/9; h=6*(1-m)+5*step+1.0*fine; save('slate',tint(level(c*ao(h,5,.04),.76),(.985,1.,1.01)),normal(blur(h,.8),.5),np.clip(.62+.2*m+.1*(fine-.5),0,1))
def tiles(): # square ceramic tiles, eight by eight
    s=N//8; y,x=np.mgrid[0:N,0:N].astype(F); u,v=x%s,y%s; d=np.minimum(np.minimum(u,s-u),np.minimum(v,s-v)); m=np.clip((4-d)/2,0,1); r=rs(161); idx=((x//s)+8*(y//s)).astype(int); tone=r.normal(0,.018,64).astype(F)[idx]; c=.92+tone+.03*(fbm(10,3,162)-.5); c=c*(1-m)+m*.62; dome=np.clip(d/14,0,1); h=3*(1-(1-dome)**2)-3*m; save('tiles',tint(level(c,.88),(1.,.998,.99)),normal(h,.6),np.clip(.16+.62*m+.05*fbm(16,3,163),0,1))
ALL=['asphalt','slabs','concrete','bricks','ashlar','granite','setts','plaster','planks','wood','grass','slate','tiles']
def sheet(names=ALL,out='/tmp/mats.jpg'): # every material two by two, lit low from the left, in a usual colour of the city
    C=dict(asphalt=(.30,.31,.33),slabs=(.66,.65,.62),concrete=(.62,.61,.59),bricks=(.62,.30,.23),ashlar=(.84,.79,.68),granite=(.62,.60,.58),setts=(.52,.50,.47),plaster=(.88,.85,.78),planks=(.58,.40,.26),wood=(.52,.33,.2),grass=(.34,.50,.20),slate=(.50,.52,.55),tiles=(.85,.88,.88)); T=[]
    L=np.array([-.55,.35,.62]); L/=np.linalg.norm(L); H=L+np.array([0,-.35,.94]); H/=np.linalg.norm(H)
    for n in names:
        c=cv2.imread(f'{OUT}/{n}_c.png')[...,::-1]/255.; nn=cv2.imread(f'{OUT}/{n}_n.png')[...,::-1]/127.5-1; r=cv2.resize(cv2.imread(f'{OUT}/{n}_r.png',0),(N,N))/255.; a=(c*np.array(C[n]))**2.2; k=np.clip(nn@L,0,1)[...,None]; p=2/np.maximum(r,.08)**4; s=(np.clip(nn@H,0,1)**p*(p+2)/8*.04)[...,None]; o=a*(1.9*k+.42)+s*k*1.6; o=np.clip(o,0,1)**(1/2.2)
        t=cv2.resize(np.tile(o,(2,2,1)).astype(F),(512,512),interpolation=cv2.INTER_AREA); t=(t[...,::-1]*255).astype(np.uint8); cv2.putText(t,n,(10,30),0,.9,(0,0,0),4,cv2.LINE_AA); cv2.putText(t,n,(10,30),0,.9,(255,255,255),2,cv2.LINE_AA); T.append(t)
    while len(T)%4: T.append(np.zeros_like(T[0]))
    cv2.imwrite(out,np.vstack([np.hstack(T[i:i+4]) for i in range(0,len(T),4)]),[cv2.IMWRITE_JPEG_QUALITY,90])
if __name__=='__main__':
    a=sys.argv[1]
    if a!='sheet':
        for n in (ALL if a=='all' else a.split(',')): globals()[n]()
    sheet()
