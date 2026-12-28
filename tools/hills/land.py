"""The hills north of the city (R107): the same formula as src_r55/Hills.lua, for pictures and for planning the roads. python3 land.py"""
import numpy as np, cv2, math
sin=np.sin; cos=np.cos; exp=np.exp
def sm(a,b,x): t=np.clip((x-a)/(b-a),0,1); return t*t*(3-2*t)
# ridges: x, z, height, half length along its axis, half width, turn of the axis (0 = north-south)
R=[(-1500,-3150,92,520,190,.25),(-1050,-2850,70,420,150,-.15),(-560,-3050,86,480,170,.18),(-60,-2900,62,430,150,-.1),(420,-3080,92,500,175,-.22),(930,-2880,74,430,160,.2),(1450,-3120,88,500,190,-.2),
   (0,-3620,70,300,900,0),(-1200,-3650,60,260,560,0),(1200,-3700,66,280,560,0),(120,-3560,34,260,300,0),(-880,-3990,150,205,470,0),(260,-4010,215,215,520,0),(1330,-3960,120,200,330,0)]
def raw(x,z):
    base=sm(-2230,-3380,z)*168*(1-.45*sm(-3700,-4350,z))
    h=base
    for a,b,hh,rl,rw,t in R: dx,dz=x-a,z-b; u=dx*sin(t)-dz*cos(t); v=dx*cos(t)+dz*sin(t); h=h+hh*exp(-(u/rl)**2-(v/rw)**2)*sm(-2200,-2650,z)
    n=.55*sin(x*.0083+1.4*sin(z*.0051+.7))+.45*sin(z*.0094+1.6*sin(x*.0063+2.1)); g=1-np.abs(n)
    m=.6*sin(x*.021+1.1*sin(z*.017))+.4*sin(z*.026+1.3*sin(x*.019+1.))
    k=sm(-2260,-2900,z); h=h+k*(26*(g-.55)+7*m)
    e=sm(1720,2130,np.abs(x+60*sin(z*.004))) ; h=h*(1-e)-26*e
    s=sm(-4180,-4420,z); h=h*(1-s)-26*s
    return h
if __name__=='__main__':
    xs=np.arange(-2300,2301,10.); zs=np.arange(-1500,-4501,-10.); X,Z=np.meshgrid(xs,zs); H=raw(X,Z); print(H.shape,H.min(),H.max())
    gz,gx=np.gradient(H,-10.,10.); L=np.array([-.5,.75,.45]); L/=np.linalg.norm(L); nn=np.stack([-gx,np.ones_like(H),-gz],-1); nn/=np.linalg.norm(nn,axis=-1,keepdims=True); sh=np.clip((nn*L).sum(-1),0,1)
    im=np.stack([sh*150+40]*3,-1); lev=(np.floor(H/20)!=np.floor(np.roll(H,1,0)/20))|(np.floor(H/20)!=np.floor(np.roll(H,1,1)/20)); im[lev]*=.75; im[H<-6]=(120,90,40); im=im[::-1]; cv2.imwrite('/tmp/land.png',cv2.resize(im.astype(np.uint8),None,fx=2.6,fy=2.6,interpolation=cv2.INTER_LINEAR))
    print('steep share',(np.hypot(gx,gz)>.7).mean())
