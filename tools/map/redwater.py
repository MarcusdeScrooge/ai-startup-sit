"""R149: draws REDWATER over the western column of the map (tiles 13, 14, 15 and the small whole one). plan.json comes from Redwater.lua (see tools/map/redwater.luau).
python3 redwater.py PLAN TILES_DIR OUT_DIR"""
import json,cv2,numpy as np,math,sys
from PIL import Image,ImageDraw,ImageFont
d=json.load(open(sys.argv[1])); T,O=sys.argv[2],sys.argv[3]; X0,Z0,W,H=-4800,-900,2000,5550; SH=4; K=1<<SH
im=np.vstack([cv2.resize(cv2.imread(f'{T}/r120_map_1{r}.png'),(2000,1850),interpolation=cv2.INTER_CUBIC) for r in(3,4,5)])
bgr=lambda h:(h&255,(h>>8)&255,(h>>16)&255); ip=lambda x,z:(int(round((x-X0)*K)),int(round((z-Z0)*K)))
def rect(x0,z0,x1,z1,c,m=None): cv2.rectangle(im if m is None else m,ip(x0,z0),ip(x1,z1),c,-1,cv2.LINE_AA,SH)
def rr(x0,z0,x1,z1,r,c): rect(x0+r,z0,x1-r,z1,c); rect(x0,z0+r,x1,z1-r,c); [cv2.circle(im,ip(x,z),int(r*K),c,-1,cv2.LINE_AA,SH) for x,z in((x0+r,z0+r),(x1-r,z0+r),(x0+r,z1-r),(x1-r,z1-r))]
def quad(x,z,a,w,h): c,s=math.cos(a),math.sin(a); return np.array([ip(x+u*c+v*s,z-u*s+v*c) for u,v in((-w/2,-h/2),(w/2,-h/2),(w/2,h/2),(-w/2,h/2))],np.int32)
q=np.random.default_rng(6); PAVE,PARK,EDGE,ROAD=0x4A5665,0x3F6A4B,0x26303A,0xAEB9C5
# the land: from the quay to the docks; the old circuit disappears
rr(-3420,984,-2930,1968,6,bgr(PAVE)); rect(-4372,1090,-2940,1836,bgr(PAVE)); rect(-4372,1864,-3400,1960,bgr(PAVE)); 
g=im[int(868-Z0):int(1084-Z0),int(-4372-X0):int(-3452-X0)]; n=cv2.resize(q.normal(size=(12,40)).astype(np.float32),(g.shape[1],g.shape[0]),interpolation=cv2.INTER_CUBIC); g[:]=np.clip(np.array(bgr(0x4C6F55),np.float32)+n[...,None]*np.array([5,7,4]),0,255); rect(-3398,1010,-2950,1070,bgr(0x4C6F55))
rect(-4372,862,-3452,880,bgr(0x6E6255)); rect(-3398,990,-2944,1008,bgr(0x6E6255)); rect(-3398,1936,-2944,1960,bgr(0x6E6255))
C={'Yard':0x414B58,'Plaza':0x6A5349,'Dock':0x535D69}
for k in d['deck']:
    if k[0] in C and k[3]<1840: rect(k[1]-k[5]/2,k[3]-k[7]/2,k[1]+k[5]/2,k[3]+k[7]/2,bgr(C[k[0]]))
rect(-3644,1344,-3544,1400,bgr(0x4B5C6B)); rect(-3640,1347,-3548,1397,bgr(0x5B8A8C)); cv2.rectangle(im,ip(-3636,1350),ip(-3552,1394),bgr(0xD5DEE0),2,cv2.LINE_AA,SH); cv2.line(im,ip(-3594,1350),ip(-3594,1394),bgr(0xD5DEE0),2,cv2.LINE_AA,SH); cv2.circle(im,ip(-3594,1372),int(9*K),bgr(0xD5DEE0),2,cv2.LINE_AA,SH)
def trees(x0,z0,x1,z1,n):
    for _ in range(n): x,z,r=q.uniform(x0,x1),q.uniform(z0,z1),q.uniform(7,14); cv2.circle(im,ip(x+3,z+4),int(r*K),bgr(0x2C4A38),-1,cv2.LINE_AA,SH); cv2.circle(im,ip(x,z),int(r*K),bgr([0x4F8F5C,0x5FA06A,0x458252][q.integers(3)]),-1,cv2.LINE_AA,SH); cv2.circle(im,ip(x-r*.25,z-r*.3),int(r*.5*K),bgr(0x6FB07A),-1,cv2.LINE_AA,SH)
# streets
S=[((-2760,1850),(-4395,1850),44),((-2760,1100),(-4386,1100),35),((-3110,1475),(-4386,1475),28),((-3110,1100),(-3110,1850),28),((-3428,905),(-3428,1850),26),((-3760,1100),(-3760,1850),28),((-4090,1100),(-4090,1850),28),((-4386,240),(-4386,2990),26)]
for a,b,w in S: cv2.line(im,ip(*a),ip(*b),bgr(EDGE),int(w+10),cv2.LINE_AA,SH)
for a,b,w in S: cv2.line(im,ip(*a),ip(*b),bgr(ROAD),int(w),cv2.LINE_AA,SH)
v=im[:,int(-2800-X0)-0:]; # the highway of the city stays on top: put back from the old tiles
old=np.vstack([cv2.resize(cv2.imread(f'{T}/r120_map_1{r}.png'),(2000,1850),interpolation=cv2.INTER_CUBIC) for r in(3,4,5)]); x=int(-2812-X0); im[:,x:]=old[:,x:]
for z,w in((1100,35),(1850,44)): cv2.line(im,ip(-2830,z),ip(-2790,z),bgr(ROAD),int(w),cv2.LINE_AA,SH)
# houses with their shadows, then the railway over the street
HS=[(k,x,z,t*math.pi/2,w,h) for k,x,z,t,w,h in d['houses']]+[('tide',-3500,1640,0,96,96),('salt',-3530,2064,0,92,48),('terminal',-3468,930,0,40,28)]
tall={'tower':30,'store':8,'store2':8,'diner':5,'taco':3,'tide':34,'salt':9,'terminal':4}
sh=np.zeros((H,W),np.uint8)
for k,x_,z_,a,w,h in HS:
    s=tall.get(k,13)
    for i in range(0,s,2): cv2.fillPoly(sh,[quad(x_+i,z_+i,a,w,h)],255,cv2.LINE_AA,SH)
sh=cv2.GaussianBlur(sh,(0,0),2.5)[...,None]/255*.42; im[:]=(im*(1-sh)+np.array(bgr(0x141C26))*sh).astype(np.uint8)
TONE={'walk':0x8A6A62,'brown':0x94725E,'block':0x9A8570,'corner':0xA08F76,'tower':0x7E8FA2,'royale':0xB08A5A,'store':0x6E7B89,'diner':0xC0564A,'taco':0xE8662F,'tide':0x8FA2B6,'salt':0xD8DDE0,'terminal':0x7E8B99}
for k,x_,z_,a,w,h in HS:
    c=TONE[k.split('_')[0].rstrip('2')]; j=1+q.uniform(-.06,.06); c=tuple(min(255,int(v*j)) for v in bgr(c)); cv2.fillPoly(im,[quad(x_,z_,a,w-1,h-1)],tuple(int(v*.72) for v in c),cv2.LINE_AA,SH); cv2.fillPoly(im,[quad(x_-1,z_-1,a,w-5,h-5)],c,cv2.LINE_AA,SH)
    if w>30:
        for _ in range(3): u,v=q.uniform(-.3,.3)*w,q.uniform(-.3,.3)*h; c_,s_=math.cos(a),math.sin(a); cv2.fillPoly(im,[quad(x_+u*c_+v*s_,z_-u*s_+v*c_,a,9,8)],tuple(min(255,int(b*1.16)) for b in c),cv2.LINE_AA,SH)
trees(-4350,890,-3480,1070,70); trees(-3390,1014,-3300,1066,9); trees(-3200,1014,-2960,1066,16); trees(-3690,1190,-3500,1230,9); trees(-3556,1700,-3500,1780,6); trees(-3990,1210,-3860,1380,16); trees(-3990,1580,-3860,1730,14)
for k,x_,z_,a,w,h in HS:
    if k=='tower': c=bgr(TONE['tower']); cv2.fillPoly(im,[quad(x_,z_,a,84,30)],c,cv2.LINE_AA,SH); cv2.fillPoly(im,[quad(x_,z_,a,30,66)],c,cv2.LINE_AA,SH)
y=1475; cv2.line(im,ip(-4339,y),ip(-2953,y),bgr(0x2E4A40),24,cv2.LINE_AA,SH); [cv2.line(im,ip(x_,y-9),ip(x_,y+9),bgr(0x6E8F80),2,cv2.LINE_AA,SH) for x_ in range(-4334,-2953,10)]; [cv2.line(im,ip(-4339,y+o),ip(-2953,y+o),bgr(0xC9D6CF),2,cv2.LINE_AA,SH) for o in(-5,5)]
for x_ in(-3019,-3613,-4273): cv2.rectangle(im,ip(x_-66,y-22),ip(x_+66,y-11),bgr(0x7FD69A),-1,cv2.LINE_AA,SH); cv2.rectangle(im,ip(x_-66,y+11),ip(x_+66,y+22),bgr(0x7FD69A),-1,cv2.LINE_AA,SH)
F=ImageFont.truetype('/usr/share/fonts/truetype/google-fonts/ofl/montserrat/Montserrat[wght].ttf',25); F.set_variation_by_axes([700]); G=ImageFont.truetype('/usr/share/fonts/truetype/google-fonts/ofl/montserrat/Montserrat[wght].ttf',19); G.set_variation_by_axes([700])
for t,x_,z_,a,f in(('REDWATER AVENUE',-3270,1850,0,F),('REDWATER AVENUE',-3930,1850,0,F),('BRIDGE STREET',-3260,1100,0,F),('BRIDGE STREET',-3920,1100,0,F),('KEAP STREET',-3110,1290,90,G),('TIDE STREET',-3428,1300,90,G),('HOOPER STREET',-3760,1660,90,G),('LORIMER STREET',-4090,1290,90,G)):
    b=f.getbbox(t); p=Image.new('L',(b[2]+8,40),0); ImageDraw.Draw(p).text((4,3),t,font=f,fill=255); m=np.array(p.rotate(a,expand=True)); u,v=int(x_-X0-m.shape[1]/2),int(z_-Z0-m.shape[0]/2); r=im[v:v+m.shape[0],u:u+m.shape[1]]; k=m[...,None]/255*.72; r[:]=(r*(1-k)+np.array(bgr(0x2A3440))*k).astype(np.uint8)
for i,r in enumerate((3,4,5)): cv2.imwrite(f'{O}/r149_map_1{r}.png',cv2.resize(im[i*1850:(i+1)*1850],(1024,1024),interpolation=cv2.INTER_AREA))
a=cv2.imread(f'{T}/r120_map_all.png'); s=1024/12000; y0,y1=round((Z0+4600)*s),round((Z0+H+4600)*s); w=round(2000*s); a[y0:y1,0:w]=cv2.resize(im,(w,y1-y0),interpolation=cv2.INTER_AREA); cv2.imwrite(f'{O}/r149_map_all.png',a); print(a.shape)
