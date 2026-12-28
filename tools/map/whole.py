import json,cv2,numpy as np,math
j=json.load(open('city.json')); g=np.random.default_rng(4)
X0,Z0,WW,HH=-4800,-4600,12000,9250; S=1.0; W,H=int(WW*S),int(HH*S)
def P(x,z): return ((x-X0)*S,(z-Z0)*S)
def bgr(h): return (h&255,(h>>8)&255,(h>>16)&255)
SH=4; K=1<<SH
def ip(p): return (int(round(p[0]*K)),int(round(p[1]*K)))
def rect(im,x0,z0,x1,z1,c): cv2.rectangle(im,ip(P(x0,z0)),ip(P(x1,z1)),c,-1,cv2.LINE_AA,SH)
def poly(im,pts,c): cv2.fillPoly(im,[np.array([ip(P(*p)) for p in pts],np.int32)],c,cv2.LINE_AA,SH)
def rrect(im,x0,z0,x1,z1,r,c):
    rect(im,x0+r,z0,x1-r,z1,c); rect(im,x0,z0+r,x1,z1-r,c)
    for x,z in((x0+r,z0+r),(x1-r,z0+r),(x0+r,z1-r),(x1-r,z1-r)): cv2.circle(im,ip(P(x,z)),int(r*S*K),c,-1,cv2.LINE_AA,SH)
def line(im,a,b,w,c): cv2.line(im,ip(P(*a)),ip(P(*b)),c,max(1,int(round(w*S))),cv2.LINE_AA,SH)
def blend(im,mask,c,a=1.):
    c=np.array(c,np.float32)
    for y0 in range(0,H,1024):
        m=mask[y0:y0+1024]; w=m>0
        if w.any(): q=im[y0:y0+1024]; k=m[w][:,None].astype(np.float32)/255*a; q[w]=(q[w]*(1-k)+c*k+.5).astype(np.uint8)
    return im
def blend_old(im,mask,c,a=1.):
    m=cv2.merge([mask]*3).astype(np.uint16); q=np.empty_like(im); q[:]=c
    k=(m*int(a*256))>>8
    return ((im.astype(np.uint16)*(255-k)+q.astype(np.uint16)*k)//255).astype(np.uint8)
def tint(mask,k):
    ys,xs=np.where(mask>0) if False else (None,None)
    for y0 in range(0,H,1024):
        m=mask[y0:y0+1024]>0
        if m.any(): q=im[y0:y0+1024]; q[m]=np.clip(q[m]+n[y0:y0+1024][m][:,None]*np.array(k,np.float32),0,255).astype(np.uint8)
def noise(sig,amp,seed):
    s=max(1,int(sig/4)); r=np.random.default_rng(seed).normal(size=(H//s//2+2,W//s//2+2)).astype(np.float32); r=cv2.GaussianBlur(r,(0,0),2); r/=r.std()
    return cv2.resize(r,(W,H),interpolation=cv2.INTER_CUBIC)*amp
WATER=0x173A52
im=np.empty((H,W,3),np.uint8); im[:]=bgr(WATER)
# land and shore
land=np.zeros((H,W),np.uint8)
def L(f,*a): f(land,*a,255)
L(rrect,-2940,-1570,2936,4520,46)
for p in j['piers']: L(rect,2930,p[0]-p[2]/2,2936+p[1],p[0]+p[2]/2)
b=j['beach']; L(rrect,b[0]-8,b[1],b[2],b[3],24)
L(rrect,4300,1500,6900,3700,60)
D=j['decks']; far=np.zeros((H,W),np.uint8)
def F(f,*a): f(far,*a,255)
F(rrect,-4560,820,-3370,3160,130); F(rrect,3440,515,5600,1200,90); F(rrect,-4500,20,-3960,490,90)
isle=[(-4060+(v+34)*math.cos(i*math.pi/36),4270+(v+34)*math.sin(i*math.pi/36)) for i,v in enumerate(j['isle'])]; F(poly,isle)
wob=cv2.resize(cv2.GaussianBlur(np.random.default_rng(9).normal(size=(H//40+2,W//40+2)).astype(np.float32),(0,0),1.6),(W,H),interpolation=cv2.INTER_CUBIC); wob/=wob.std()
soft=cv2.GaussianBlur(far,(0,0),22).astype(np.float32)/255+wob*.10; far=np.where((soft>.5)&(cv2.dilate(far,np.ones((61,61)))>0),255,0).astype(np.uint8); far=cv2.GaussianBlur(far,(0,0),1.2); del soft,wob
land=np.maximum(land,far)
# the hills: the picture of tools/map/hills.py laid under the plan
HL=cv2.imread('hills_full.png'); HM=cv2.imread('hills_mask.png',0); hx,hy=int(-2320-X0),int(-4460-Z0); sub=land[hy:hy+HM.shape[0],hx:hx+HM.shape[1]]; np.maximum(sub,HM,out=sub)
q=cv2.resize(land,(W//4,H//4),interpolation=cv2.INTER_AREA)
d=cv2.distanceTransform(255-(q>127).astype(np.uint8)*255,cv2.DIST_L2,5)*4
d=cv2.resize(d,(W,H)); near=np.exp(-d/70.)
glow=np.exp(-d/16.)
for y0 in range(0,H,1024): im[y0:y0+1024]=np.clip(im[y0:y0+1024]+near[y0:y0+1024,:,None]*np.array([34,36,20],np.float32)+glow[y0:y0+1024,:,None]*np.array([26,30,24],np.float32),0,255).astype(np.uint8)
del d,near,glow
im=blend(im,land,bgr(0x38424E))
v=im[hy:hy+HM.shape[0],hx:hx+HM.shape[1]]; hm=(HM.astype(np.float32)/255)[...,None]; v[:]=(v*(1-hm)+HL*hm).astype(np.uint8)
# pavement blocks
for x0,z0,x1,z1 in [q[:4] for q in j['blocks']]: rect(im,x0,z0,x1,z1,bgr(0x4A5665))
for xa in(-640,900): line(im,(xa,-1640),(xa,-1284),46,bgr(0x26303A)); line(im,(xa,-1640),(xa,-1284),36,bgr(0x93A0AD))
# parks
PARK=0x3F6A4B
pm=np.zeros((H,W),np.uint8); rect(pm,-1500,-1360,1290,-34,255)
for q in j['greens']:
    if q[4]=='park': rrect(pm,*q[:4],8,255)
im=blend(im,pm,bgr(PARK))
n=noise(60,7,1); tint(pm,(.7,1,.6))
for q in j['greens']:
    x0,z0,x1,z1,u=q
    if u=='court':
        rect(im,x0,z0,x1,z1,bgr(0x4B5C6B)); rrect(im,x0+22,z0+22,x1-22,z1-22,4,bgr(0x5B8A8C)); 
        for r in((x0+34,z0+34,x1-34,z1-34),): cv2.rectangle(im,ip(P(r[0],r[1])),ip(P(r[2],r[3])),bgr(0xD5DEE0),2,cv2.LINE_AA,SH)
        line(im,((x0+x1)/2,z0+34),((x0+x1)/2,z1-34),2,bgr(0xD5DEE0)); cv2.circle(im,ip(P((x0+x1)/2,(z0+z1)/2)),int(18*S*K),bgr(0xD5DEE0),2,cv2.LINE_AA,SH)
    elif u in('parking','dealer'):
        rect(im,x0,z0,x1,z1,bgr(0x525C69 if u=='parking' else 0x6A5A3E))
        for i in range(int((x1-x0)//16)): 
            for zz in(z0+18,z1-50): line(im,(x0+10+i*16,zz),(x0+10+i*16,zz+32),1.6,bgr(0x9AA5B0 if u=='parking' else 0xC9AE78))
# park paths, ponds
pts=lambda f:np.array([ip(P(*f(t))) for t in np.linspace(0,1,80)],np.int32)
for a,bz,am,ph in((-300,0,70,0),(-640,1,60,1.2),(-980,0,85,2.1)):
    cv2.polylines(im,[pts(lambda t:(-1490+t*2770,a+am*math.sin(t*9+ph)))],False,bgr(0x8F9C82),8,cv2.LINE_AA,SH)
for x,ph in((-1050,0),(-420,1.5),(150,.6),(1080,2.4)):
    cv2.polylines(im,[pts(lambda t:(x+46*math.sin(t*7+ph),-1350+t*1310))],False,bgr(0x8F9C82),7,cv2.LINE_AA,SH)
for x,z,a,bb in((772,-490,330,230),(538,-627,250,240)):
    cv2.ellipse(im,ip(P(x,z)),(int((a+10)*S*K),int((bb+10)*S*K)),0,0,360,bgr(0x87927A),-1,cv2.LINE_AA,SH)
for x,z,a,bb in((772,-490,330,230),(538,-627,250,240)):
    cv2.ellipse(im,ip(P(x,z)),(int(a*S*K),int(bb*S*K)),0,0,360,bgr(0x2B5F7E),-1,cv2.LINE_AA,SH)
# beach
rect(im,b[0],b[1],b[0]+290,b[3],bgr(0x4A7350)); rrect(im,b[0]+280,b[1],b[2],b[3],16,bgr(0xD6C08B))
# piers
for p in j['piers']:
    rect(im,2930,p[0]-p[2]/2,2936+p[1],p[0]+p[2]/2,bgr(0x6E6255))
    for k in range(int(p[1]//10)): line(im,(2940+k*10,p[0]-p[2]/2+1),(2940+k*10,p[0]+p[2]/2-1),1,bgr(0x5C5146))
# airport from its own drawing
apt=np.zeros((H,W),np.uint8); rrect(apt,4300,1500,6900,3700,60,255); im=blend(im,apt,bgr(0x4C6F55)); tint(apt,(.6,.9,.5))
flat=[f for f in j['field'] if f[4]<1.2 and max(f[2],f[3])>4]
def quad(f):
    x,z,w,dd,_,a=f[:6]; c,s=math.cos(a),math.sin(a)
    return [(x+c*u-s*v,z+s*u+c*v) for u,v in((-w/2,-dd/2),(w/2,-dd/2),(w/2,dd/2),(-w/2,dd/2))]
def tone(c,k=1.): 
    r,gg,bb=(c>>16)&255,(c>>8)&255,c&255; return tuple(int(min(255,v*k)) for v in(bb,gg,r))
for f in sorted(flat,key=lambda f:f[4]):
    if f[6] in (0x547C64,0x66704A,0x566238) or f[0]<4300: continue
    poly(im,quad(f),tone(f[6],1.25 if (f[6]&255)<120 else 1))
GR,SA=0x4C6F55,0xC9B586
im=blend(im,far,bgr(GR)); tint(far,(.6,.9,.5))
def deck(name,kinds,c,grow=0):
    for k,x,z,w,dd,top,a,up in D[name]:
        if k in kinds and up>.93: poly(im,quad((x,z,w+grow,dd+grow,0,a)),bgr(c))
rrect(im,-3655,2010,-3400,3110,60,bgr(SA)); rrect(im,3470,945,5570,1130,50,bgr(SA)); rrect(im,3480,535,5560,948,30,bgr(0x56606B))
sand=np.zeros((H,W),np.uint8); poly(sand,isle,255); inner=np.zeros((H,W),np.uint8); poly(inner,[(-4060+v*math.cos(i*math.pi/36),4270+v*math.sin(i*math.pi/36)) for i,v in enumerate(j['isle'])],255); im=blend(im,cv2.min(sand,far),bgr(SA)); im=blend(im,inner,bgr(GR)); tint(inner,(.6,.9,.5))
for a_,b_,c_,d_ in((3540,556,5520,664),(3664,716,4444,800),(4870,716,5278,864),(5322,935,5450,1064)): rrect(im,a_,b_,c_,d_,10,bgr(PARK))
rrect(im,4510,720,4850,860,8,bgr(0x3C444E))
for i in range(20): line(im,(4526+i*16,734),(4526+i*16,764),1.6,bgr(0x9AA5B0)); line(im,(4526+i*16,816),(4526+i*16,846),1.6,bgr(0x9AA5B0))
rrect(im,-4330,2050,-3690,2970,26,bgr(0x59636F)) # the arena
rrect(im,-4405,88,-4055,392,14,bgr(0x59636F)); rrect(im,-4373,120,-4087,360,6,bgr(0x6B7580))
def way(pts,wd,c,edge=0x26303A):
    q=np.array([ip(P(*p)) for p in pts],np.int32); cv2.polylines(im,[q],False,bgr(edge),int(wd+10),cv2.LINE_AA,SH); return q
W1=[]
def road(pts,wd,c=0xAEB9C5): W1.append((way(pts,wd,c),wd,c))
road([(-2800,1850),(-4395,1850)],46); road([(2800,900),(5500,900)],46); road([(3620,690),(5320,690)],40)
for x in(3640,4470,5300): road([(x,690),(x,900)],38)
road([(-4386,2990),(-4386,240)],26); road([(-4440,2985),(-4440,890)],40,0x8E99A5); road([(-3985,1850),(-3985,1735)],44)
lp=np.array([ip(P(*p)) for p in j['lap']],np.int32); cv2.polylines(im,[lp],True,bgr(0x26303A),48,cv2.LINE_AA,SH)
for q,wd,c in W1: cv2.polylines(im,[q],False,bgr(c),int(wd),cv2.LINE_AA,SH)
cv2.polylines(im,[lp],True,bgr(0xE9ECEF),40,cv2.LINE_AA,SH); cv2.polylines(im,[lp],True,bgr(0x3A424C),33,cv2.LINE_AA,SH); line(im,(-3711,1660),(-3669,1660),8,bgr(0xF4F6F8))
line(im,(-4440,2960),(-4440,1524),3,bgr(0xF6DDAE)); 
for z in(2960,1524): line(im,(-4460,z),(-4420,z),8,bgr(0xF4F6F8))
for x_,z_,w_,l_ in((-4010,2569,34,62),(-4010,2386,40,74),(-4200,2685,28,30),(-4200,2593,30,34),(-3830,2617,34,46),(-3830,2493,34,46)): rect(im,x_-w_/2,z_-l_/2,x_+w_/2,z_+l_/2,bgr(0xE0A23C))
# roads: dark edge first, then the surface
E=j['edges']; 
def cls(e): return 'ring' if e['k']==3 else 'main' if e['curb']>30 else 'st'
COL={'ring':0xE0B26A,'main':0xC4CDD6,'st':0xAEB9C5}
air=[e for e in E if e['bridge']]
for e in air: # the bridge throws a shadow
    if e['x1']>2900: 
        line(im,(2850,2618),(4410,2618),88,bgr(0x123044)); line(im,(2850,2600),(4410,2600),84,bgr(0x2A3540))
for pas in(0,1):
    for c in('st','main','ring'):
        for e in E:
            if cls(e)!=c: continue
            wd=min(e['curb'],e['w'])*2 if c!='ring' else 58 if e['curb']>30 else 44
            wd=min(wd,64)
            a,bb=(e['x0'],e['z0']),(e['x1'],e['z1'])
            line(im,a,bb,wd+(10 if pas==0 else 0),bgr(0x26303A if pas==0 else COL[c]))
for e in E: # middle line of the wide ones
    if cls(e)=='ring': line(im,(e['x0'],e['z0']),(e['x1'],e['z1']),3,bgr(0xF6DDAE))
# trees
tm=np.zeros((H,W),np.uint8)
rmask=np.zeros((H,W),np.uint8)
for e in E: line(rmask,(e['x0'],e['z0']),(e['x1'],e['z1']),90,255)
for x,z,a,bb in((772,-490,330,230),(538,-627,250,240)): cv2.ellipse(rmask,ip(P(x,z)),(int((a+16)*K),int((bb+16)*K)),0,0,360,255,-1,cv2.LINE_AA,SH)
trees=[]
def grow(x0,z0,x1,z1,n,mask):
    for _ in range(n):
        x,z=g.uniform(x0,x1),g.uniform(z0,z1); u,v=P(x,z)
        if 0<=int(u)<W and 0<=int(v)<H and rmask[int(v),int(u)]==0 and mask[int(v),int(u)]>0: trees.append((x,z,g.uniform(9,19)))
grow(-1500,-1360,1290,-34,2300,pm)
for q in j['greens']:
    if q[4]=='park': grow(q[0]+8,q[1]+8,q[2]-8,q[3]-8,34,pm)
edge=np.zeros((H,W),np.uint8); cv2.rectangle(edge,ip(P(4330,1530)),ip(P(6870,3670)),255,-1,8,SH)
for q in((4320,1520,4560,3680),(6640,1520,6880,2600),(4700,3420,6100,3680)): grow(*q,70,edge)
sh=np.zeros((H,W),np.uint8)
for x,z,r in trees: cv2.circle(sh,ip(P(x+r*.35,z+r*.5)),int(r*K),255,-1,cv2.LINE_AA,SH)
im=blend(im,cv2.GaussianBlur(sh,(0,0),3),bgr(0x17301F),.45)
for x,z,r in sorted(trees,key=lambda t:t[1]):
    k=g.uniform(.86,1.14); c=tone(0x4F8257,k); cv2.circle(im,ip(P(x,z)),int(r*K),c,-1,cv2.LINE_AA,SH); cv2.circle(im,ip(P(x-r*.25,z-r*.3)),int(r*.55*K),tone(0x679A68,k),-1,cv2.LINE_AA,SH)
# buildings: long soft shadow, body, lighter roof with a rim
walls=[w for w in j['walls'] if w[4]<4 and w[2]>14 and w[3]>14]
tops=[(f[0],f[1],f[2],f[3],0,f[4],f[5]) for f in j['field'] if f[4]>9 and f[2]>24 and f[3]>24 and f[0]>4300 and f[7] in('base','hall','plaza')]
walls+=[[-3500,1640,96,96,0,300],[-3530,2064,92,48,0,60],[-3468,930,40,28,0,20],[-4060,4270,84,48,0,40],[5384,1010,72,46,0,30]]+[[x,836,60,44,0,50+i%3*16] for i,x in enumerate((3724,3856,3990,4122,4254,4386))]+[[-4230,240,240,200,0,34],[-4230,166,84,36,0,60]]
sh=np.zeros((H,W),np.uint8)
def corners(w):
    x,z,a,bb=w[0],w[1],w[2]/2,w[3]/2; return [(x-a,z-bb),(x+a,z-bb),(x+a,z+bb),(x-a,z+bb)]
for w in walls+[t[:6] for t in tops]:
    h=min(w[5]-w[4],620)*.12+6; c=corners(w); o=[(x+h*.75,z+h) for x,z in c]
    hull=cv2.convexHull(np.array([ip(P(*p)) for p in c+o],np.int32)); cv2.fillPoly(sh,[hull],255,cv2.LINE_AA,SH)
im=blend(im,cv2.GaussianBlur(sh,(0,0),4),bgr(0x0E151D),.5)
def mix(a,b,t): return tuple(int(x+(y-x)*t) for x,y in zip(bgr(a),bgr(b)))
for w in sorted(walls,key=lambda w:w[5]-w[4]):
    h=w[5]-w[4]; t=min(1,(h/520)**.6); k=g.uniform(-.05,.05); roof=mix(0x5B6876,0x93A3B4,max(0,min(1,t+k))); x0,z0,x1,z1=w[0]-w[2]/2,w[1]-w[3]/2,w[0]+w[2]/2,w[1]+w[3]/2
    rect(im,x0,z0,x1,z1,tuple(int(v*.72) for v in roof)); rect(im,x0+3,z0+3,x1-3,z1-3,roof)
    line(im,(x0+3,z0+3),(x1-3,z0+3),2.4,tuple(min(255,int(v*1.28)) for v in roof)); line(im,(x0+3,z0+3),(x0+3,z1-3),2.4,tuple(min(255,int(v*1.2)) for v in roof))
    if min(w[2],w[3])>50:
        for _ in range(g.integers(2,5)):
            a,bb=g.uniform(8,20),g.uniform(8,20); x,z=g.uniform(x0+14,x1-34),g.uniform(z0+14,z1-34); rect(im,x+2,z+3,x+a+2,z+bb+3,tuple(int(v*.7) for v in roof)); rect(im,x,z,x+a,z+bb,tuple(min(255,int(v*1.14)) for v in roof))
for t in sorted(tops,key=lambda t:t[5]):
    c=0xB9C6CF; poly(im,quad((t[0],t[1],t[2],t[3],0,t[6])),bgr(0x7F8E9A)); poly(im,quad((t[0],t[1],max(4,t[2]-8),max(4,t[3]-8),0,t[6])),bgr(c))
from PIL import Image,ImageDraw,ImageFont
F=ImageFont.truetype('/usr/share/fonts/truetype/google-fonts/ofl/montserrat/Montserrat[wght].ttf',25)
try: F.set_variation_by_axes([700])
except Exception as e: print(e)
lab=[]
for n,x in(('WEST SIDE',-2010),('SIXTH AVENUE',-640),('FIFTH AVENUE',170),('MADISON AVENUE',810),('PARK AVENUE',1200),('THIRD AVENUE',1840)):
    for z in(760,1475,2225,3000,3820): lab.append((n,x,z,90))
for z in(1475,2225,3820): lab.append(('BROADWAY',-1380,z,90))
for n,z in(('ROCKEFELLER PLAZA',1100),('42 STREET',1850),('45 STREET',2600),('34 STREET',4250)):
    for x in(-1690,-1010,-240,490,1520): lab.append((n,x,z,0))
lab+=[('OCEAN DRIVE',3900,900,0),('OCEAN DRIVE',4900,900,0),('LAGOON DRIVE',4000,690,0),('42 STREET',-3150,1850,0),('42 STREET',-3780,1850,0)]
for n,x,z,a in(('CENTRAL PARK SOUTH',-240,0,0),('57 STREET',1000,445,0),('38 STREET',-240,3370,0),('38 STREET',1500,3370,0),('WEST SIDE HWY',-2770,1720,90),('FDR DRIVE',2750,1720,90)): lab.append((n,x,z,a))
for n,x,z,a in lab:
    b_=F.getbbox(n); t=Image.new('L',(b_[2]+8,40),0); ImageDraw.Draw(t).text((4,3),n,font=F,fill=255)
    m=np.array(t.rotate(a,expand=True)); u,v=P(x,z); y0,x0=int(v-m.shape[0]/2),int(u-m.shape[1]/2)
    r=im[y0:y0+m.shape[0],x0:x0+m.shape[1]]; k=m[...,None]/255*.72; r[:]=(r*(1-k)+np.array(bgr(0x2A3440))*k).astype(np.uint8)

cv2.imwrite('full.png',im)
NX,NY=6,5; keep=[]; import os; os.makedirs('out',exist_ok=True)
for b1 in range(NY):
    for a1 in range(NX):
        y0,y1,x0,x1=int(b1*H/NY),int((b1+1)*H/NY),int(a1*W/NX),int((a1+1)*W/NX); q=im[y0:y1,x0:x1]
        if land[y0:y1,x0:x1].any() or (np.abs(q.astype(np.int16)-np.array(bgr(WATER))).max()>14): cv2.imwrite(f'out/r120_map_{a1+1}{b1+1}.png',cv2.resize(q,(1024,1024),interpolation=cv2.INTER_AREA)); keep.append((a1+1,b1+1))
print(len(keep),keep)
cv2.imwrite('out/r120_map_all.png',cv2.resize(im,(1024,round(1024*H/W)),interpolation=cv2.INTER_AREA))
cv2.imwrite('small.png',cv2.resize(im,(1800,int(1800*H/W)),interpolation=cv2.INTER_AREA))
