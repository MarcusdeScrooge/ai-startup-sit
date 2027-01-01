"""R174: the picture of CAYO SOLARA for the maps (Atlas.ISLE), from the same formulas as src_r55/Solara.lua. python3 tools/map/solara.py out.png"""
import numpy as np,cv2,sys,math
W,H,S=2560,1600,1.0; X0,Z0=-1280,-760 # studs; Atlas.ISLE has the same box
bgr=lambda h:np.array([h&255,(h>>8)&255,(h>>16)&255],np.float32)
x,z=np.meshgrid(np.arange(W)+X0+.5,np.arange(H)+Z0+.5)
def depth(x,z):
    q=(np.abs(x)/1260)**2.7+(np.abs(z)/480)**2.7; r=np.maximum(q,1e-6)**(1/2.7); l=np.sqrt(x*x+z*z); d=np.where(q<1e-6,400,(1/r-1)*l)
    b=np.sqrt((x+790)**2+((z-470)*1.15)**2)-215; d=np.where(z>0,np.minimum(d,b+6),d)
    return d+11*np.sin(x*.0131+1.4*np.sin(z*.0097+1))+7*np.sin(z*.0213+1.2*np.sin(x*.0171))
soft=lambda u:(lambda u:u*u*(3-2*u))(np.clip(u,0,1))
def hill(x,z):
    g=lambda cx,cz,a,b,h:h*np.exp(-((x-cx)**2/(2*a*a)+(z-cz)**2/(2*b*b))); a,b,c=g(820,175,135,92,124),g(1000,90,80,70,70),g(610,210,70,60,46); m=np.maximum(np.maximum(a,b),c)
    return np.maximum(0,(m+.35*(a+b+c-m))*soft((z+95)/95)-2.5)
d=depth(x,z); h=hill(x,z)
rng=np.random.default_rng(7); n=cv2.resize(rng.normal(size=(50,80)).astype(np.float32),(W,H),interpolation=cv2.INTER_CUBIC)
WATER=bgr(0x173A52); im=np.empty((H,W,3),np.float32); im[:]=WATER
t=np.clip((d+190)/190,0,1)[...,None]**1.6; im=im*(1-t)+bgr(0x2C7F92)*t                       # the shallows
foam=np.exp(-((d+7)/5)**2)[...,None]*.5; im=im*(1-foam)+bgr(0xCFE6EA)*foam
def over(mask,c,a=1.): 
    global im; m=(np.clip(mask,0,1)*a)[...,None]; im=im*(1-m)+bgr(c)*m
over(np.clip(d/2+.5,0,1),0xD6C08B); over(np.clip((d-96+n*9)/5,0,1),0x4C7F50)
gy,gx=np.gradient(cv2.GaussianBlur(h.astype(np.float32),(0,0),5)); light=np.clip(-(gx*.7+gy*.7)*.55,-.42,.42); im*=(1+light*(h>0))[...,None]
over(np.clip((h-95)/20,0,1),0x8A8F7C,.5)
im=np.clip(im,0,255).astype(np.uint8); K=1<<4; c8=lambda q:tuple(int(v) for v in bgr(q)); p=lambda a,b:(int((a-X0)*K),int((b-Z0)*K))
def rect(cx,cz,w,dp,c): cv2.rectangle(im,p(cx-w/2,cz-dp/2),p(cx+w/2,cz+dp/2),c8(c),-1,cv2.LINE_AA,4)
rect(0,-250,2012,122,0x26303A); rect(0,-250,2000,110,0x56606B); rect(60,-140,452,118,0x26303A); rect(60,-140,440,112,0x6E7A86)
for a in(-60,180): rect(a,-192,46,30,0x56606B)
for a in range(-870,871,56): rect(a,-250,28,4,0xF2F5F7)
for s in(-1,1):
    rect(0,-250+s*52,2000,2.5,0xF2F5F7)
    for k in range(8): rect(s*960,-250+(k-3.5)*11,44,5,0xF2F5F7)
for a in(-70,70,210): rect(a,-130,26,8,0xF4F6F8); rect(a,-130,7,34,0xF4F6F8); rect(a,-146,14,5,0xF4F6F8)
rect(40,152,14,338,0xC9A97A); rect(185,326,290,12,0xC9A97A); rect(330,499,13,340,0xA98658); rect(330,660,42,20,0xA98658)
def roof(cx,cz,w,dp,c): rect(cx+3,cz+4,w+4,dp+4,0x26303A); rect(cx,cz,w,dp,c)
roof(40,-48,84,46,0xE8E2D4); rect(40,-48,62,26,0xC7B893)
for a,b in((-520,318),(-430,326),(-340,330),(-250,332),(-160,332),(-70,332),(301,520),(359,520),(301,600),(359,600)): roof(a,b,30,26,0xC58B52); rect(a,b,26,3,0x8A5B32)
cv2.circle(im,p(118,262),int(17*K),c8(0xC58B52),-1,cv2.LINE_AA,4); cv2.circle(im,p(118,262),int(5*K),c8(0x8A5B32),-1,cv2.LINE_AA,4)
busy=lambda a,b:(b<-170 and abs(a)<1040) or (abs(a-60)<250 and -215<b<-20) or (abs(a-40)<16 and b<330) or (abs(a-330)<14 and b>300) or any(abs(a-q)<26 and abs(b-328)<22 for q in(-520,-430,-340,-250,-160,-70)) or (a-118)**2+(b-262)**2<26**2
k=0
while k<620:
    a,b=rng.uniform(-1250,1250),rng.uniform(-470,480); i,j=int(a-X0),int(b-Z0)
    if d[j,i]<62 or busy(a,b): continue
    k+=1; r=rng.uniform(6.5,10.5); cv2.circle(im,p(a+2.5,b+3),int(r*K),c8(0x2F5A3B),-1,cv2.LINE_AA,4); cv2.circle(im,p(a,b),int(r*K),c8([0x5E9A56,0x6BA65C,0x548C50][k%3]),-1,cv2.LINE_AA,4)
# the rim runs out into the water of the map
e=np.minimum(np.minimum(x-X0,W-(x-X0)),np.minimum(z-Z0,H-(z-Z0))); m=np.clip(e/70,0,1)[...,None]; im=(im*m+WATER*(1-m)).astype(np.uint8)
cv2.imwrite(sys.argv[1],cv2.resize(im,(1024,1024),interpolation=cv2.INTER_AREA)); cv2.imwrite('/tmp/isle_see.png',cv2.resize(im,(1280,800),interpolation=cv2.INTER_AREA))
