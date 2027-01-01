"""R176. The picture of HARBOR EXPRESSWAY: 64 studs across, 128 along, repeats along the road. 0..49.4 half a carriageway from the middle wall to the edge, 49.4..54 cast wall,
54..58.5 concrete of the deck and the pillars, 58.5..61 painted steel, 61..64 dark steel. python3 page.py STREET_COLOUR.png STREET_NORMAL.png OUT"""
import sys,os,numpy as np,cv2; sys.path.insert(0,os.path.join(os.path.dirname(os.path.abspath(__file__)),'../mat')); import mat
F=np.float32; N=1024; S=N/64; c=cv2.imread(sys.argv[1])[...,::-1].astype(F)/255; n=cv2.imread(sys.argv[2])[...,::-1].astype(F)/127.5-1
L=128; t=lambda a,k=4: np.tile(cv2.resize(a,(N//k,N//k//2),interpolation=cv2.INTER_AREA),(2*k,k,1))
x=((np.arange(N)+.5)/S)[None,:]; y=((np.arange(N)+.5)/N*L)[:,None]; g=lambda d,s: np.exp(-(d/s)**2*.5)
big=mat.fbm(3,4,901); mid=mat.fbm(11,4,902); col=t(c)*.355*(1+.20*(big-.5)+.14*(mid-.5))[...,None]; col=col*np.array([1.,1.,1.03],F); rough=np.full((N,N),.93,F); nor=t(n); nor[...,:2]*=.6
def over(rgb,a,r=None):
    global col,rough
    a=np.clip(np.broadcast_to(a,(N,N)),0,1).astype(F); col=col*(1-a[...,None])+np.asarray(rgb,F)*a[...,None]
    if r is not None: rough=rough*(1-a)+r*a
def rect(x0,x1,y0=-9,y1=199,soft=.07): f=lambda a,lo,hi: np.clip((a-lo)/soft+.5,0,1)*np.clip((hi-a)/soft+.5,0,1); return f(x,x0,x1)*f(y,y0,y1)
road=(x<49.4); M=1.6; slow=.72+mat.noise((2,5),903)*.56
for lane in (9.8,20.2,30.6,41.): # oil, pale wheel tracks
    d=x-(lane-M); over((.075,.077,.082),road*.42*g(d+.5*(mat.noise((1,4),int(lane))-.5),1.15)*slow); [over((.47,.465,.45),road*.10*g(d-w,.8)*(1.6-slow)) for w in (-2.55,2.55)]
for e in (15.,25.4,35.8): over((.05,.05,.055),rect(e-M-.36,e-M-.22)*.5) # seams beside the dashes
mark=np.clip((mat.fbm(30,4,904)-.25)*8,0,1)
over((.86,.58,.13),rect(3.0,3.55)*.92*mark,.72) # the yellow line at the wall
over((.84,.84,.81),rect(45.0,45.6)*.92*mark,.72)
for e in (15.,25.4,35.8):
    for k in (8,40,72,104): over((.86,.86,.83),rect(e-M-.27,e-M+.27,k,k+12)*.95*mark,.72)
for k in range(0,128,2): over((.10,.10,.105),rect(46.5,47.9,k+.5,k+1.3,.2)*.5) # the strip that hums under the wheels
over((.30,.295,.28),road*.28*g(x-48.6,.9)*np.clip(mat.fbm(9,4,905)*2-.5,0,1)) # grit at the edge
over((.035,.036,.04),road*(np.abs(y-64)<.75)*.96,.6); over((.42,.43,.44),road*(np.abs(np.abs(y-64)-.45)<.13)*.9,.45) # a joint of the bridge
r=np.random.default_rng(7)
for a,b,l,w in ((17,8,34,2.6),(33,84,26,-1.8)): # tyre marks
    for o in (-2.5,2.5):
        q=np.clip((y-b)/l,0,1); over((.04,.04,.045),road*g(x-(a+o+w*q*q),.42)*((y>b)&(y<b+l))*np.sin(np.clip((y-b)/l,0,1)*np.pi)**.5*.42)
over((.30,.30,.295),rect(36.5,43.0,14,31,.1)*.10)
for i,(a,b,w,k) in enumerate(((12,70,1.5,30),(28,16,1.6,24),(39,96,1.4,18),(22,110,.15,12),(7,30,.1,9))): # cracks closed with tar
    q=np.random.default_rng(50+i); P=[(a,b)]; u=w
    for _ in range(k): u+=q.normal(0,.35); u+=(w-u)*.25; P.append((P[-1][0]+np.cos(u)*1.2,P[-1][1]+np.sin(u)*1.2))
    im=np.zeros((N,N),np.uint8); [cv2.polylines(im,[np.round(np.array([[p*S*8,(v+d)*N/L*8] for p,v in P])).astype(np.int32)],False,255,1,cv2.LINE_AA,3) for d in (-L,0,L)]; over((.04,.041,.045),road*mat.blur(im.astype(F)/255,.5)*.8,.75)
# ---- cast concrete: the wall, the deck, the pillars
cc=.56+.16*(mat.fbm(5,5,911)-.5)+.07*(mat.fbm(30,3,912)-.5)+.015*mat.grain(913,.7); st=mat.noise((120,3),914); wall=(x>=49.4)&(x<58.5)
k=np.where(wall,1.,0.); tone=np.dstack([cc*1.,cc*.985,cc*.95]); col=np.where(k[...,None]>0,tone,col); rough=np.where(k>0,.90,rough); nor=np.where(k[...,None]>0,np.array([0,0,1],F),nor)
over((.20,.19,.18),wall*.34*np.clip((st-.55)*3,0,1)) # rain has run down it
over((.16,.155,.15),((x>=49.4)&(x<50.2))*.5*(1-np.clip((x-49.4)/.8,0,1))); over((.10,.10,.10),wall*(np.abs(y%16-8)<.07)*.7)
for k in range(0,128,8): over((.95,.62,.10),rect(52.0,52.35,k+3.4,k+4.3)*.95,.35) # reflectors
steel=(x>=58.5)&(x<61); col=np.where(steel[...,None],np.array([.50,.535,.53],F)*(1+.10*(mid-.5))[...,None],col); dark=(x>=61); col=np.where(dark[...,None],np.array([.135,.145,.155],F)*(1+.2*(mid-.5))[...,None],col); m=steel|dark; rough=np.where(m,.55,rough); nor=np.where(m[...,None],np.array([0,0,1],F),nor)
nor/=np.linalg.norm(nor,axis=-1,keepdims=True); o=sys.argv[3]; w=lambda f,a: cv2.imwrite(f,(np.clip(a,0,1)*255+.5).astype(np.uint8))
w(o+'_c.png',col[...,::-1]); w(o+'_r.png',rough); w(o+'_n.png',nor[...,::-1]*.5+.5); print('mean of the road',col[:,:780].mean((0,1)).round(3))
