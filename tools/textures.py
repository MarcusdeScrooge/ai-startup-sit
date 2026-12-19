import numpy as np,cv2,os
rng=np.random.default_rng(7)
OUT='/home/claude/tex'
def fbm(n,octaves=6,seed=0,base=4):
    r=np.random.default_rng(seed); acc=np.zeros((n,n),np.float32); amp=1; tot=0
    for o in range(octaves):
        s=base*2**o; g=r.random((s,s)).astype(np.float32)
        g=np.pad(g,1,mode='wrap')
        up=cv2.resize(g,(n+2*n//s,n+2*n//s),interpolation=cv2.INTER_CUBIC)[n//s:n//s+n,n//s:n//s+n]
        acc+=up*amp; tot+=amp; amp*=0.5
    return acc/tot
def save(name,img): cv2.imwrite(os.path.join(OUT,name),img)
# ---------- wet asphalt ----------
N=1024
grain=rng.random((N,N)).astype(np.float32)
grain=cv2.GaussianBlur(grain,(0,0),0.7)
big=fbm(N,6,1,4); mid=fbm(N,5,2,16)
stones=(rng.random((N,N))>0.985).astype(np.float32); stones=cv2.GaussianBlur(stones,(0,0),1.2)*3
col=0.13+0.05*(grain-0.5)+0.05*(mid-0.5)+0.04*stones-0.03*(big-0.5)
puddle=np.clip((big-0.53)*9,0,1); puddle=cv2.GaussianBlur(puddle,(0,0),6)
col=col*(1-0.35*puddle)
c=np.stack([col*0.96,col*0.98,col*1.04],-1)
save('wet_asphalt_color.png',np.clip(c*255,0,255).astype(np.uint8))
h=0.6*grain+0.25*mid+0.4*stones
h=cv2.GaussianBlur(h,(0,0),0.8)*(1-puddle)
gx=cv2.Sobel(h,cv2.CV_32F,1,0,ksize=3); gy=cv2.Sobel(h,cv2.CV_32F,0,1,ksize=3)
s=2.2; n=np.stack([-gx*s,-gy*s,np.ones_like(h)],-1); n/=np.linalg.norm(n,axis=-1,keepdims=True)
nm=((n*0.5+0.5)*255).astype(np.uint8)
save('wet_asphalt_normal.png',cv2.cvtColor(nm,cv2.COLOR_RGB2BGR))
rough=0.42+0.18*(grain-0.5)+0.1*(mid-0.5)
rough=rough*(1-puddle)+0.04*puddle
save('wet_asphalt_rough.png',np.clip(rough*255,0,255).astype(np.uint8))
# ---------- night windows (8x8 cells, RGBA) ----------
def windows(seed,lit=0.38):
    r=np.random.default_rng(seed); S=512; cell=S//8
    img=np.zeros((S,S,4),np.float32)
    warm=[(255,196,128),(255,214,160),(255,232,190),(250,180,110)]
    cool=[(190,214,255),(214,228,255),(160,200,255)]
    yy,xx=np.mgrid[0:cell,0:cell].astype(np.float32)
    for i in range(8):
        for j in range(8):
            x0=j*cell; y0=i*cell
            mx=int(cell*0.12); my=int(cell*0.16)
            win=np.zeros((cell,cell,4),np.float32)
            inside=(xx>=mx)&(xx<cell-mx)&(yy>=my)&(yy<cell-my)
            if r.random()<lit:
                base=np.array((warm if r.random()<0.78 else cool)[r.integers(0,3)],np.float32)/255
                v=(yy-my)/(cell-2*my)
                shade=0.75+0.35*v+0.08*r.random()
                if r.random()<0.35:  # blinds
                    shade=shade*(0.7+0.3*((yy//3)%2))
                if r.random()<0.3:   # silhouette / furniture
                    fx=r.integers(mx,cell-mx-12); shade=np.where((xx>fx)&(xx<fx+10)&(yy>cell*0.55),shade*0.35,shade)
                rgb=base[None,None,:]*shade[...,None]
                win[...,:3]=rgb; win[...,3]=np.where(inside,1.0,0)
            else:
                v=(yy-my)/(cell-2*my)
                t=0.05+0.05*r.random()
                win[...,0]=t*0.8; win[...,1]=t*0.9; win[...,2]=t*1.3+0.04*v
                win[...,3]=np.where(inside,0.82,0)
            img[y0:y0+cell,x0:x0+cell]=win
    o=np.clip(img*255,0,255).astype(np.uint8)
    return cv2.cvtColor(o,cv2.COLOR_RGBA2BGRA)
for k,l in enumerate([0.22,0.34,0.46,0.6]): save(f'night_windows_{k}.png',windows(100+k,l))
# ---------- street reflection streaks (RGBA, white, tinted in game) ----------
S=512; img=np.zeros((S,S),np.float32)
yy,xx=np.mgrid[0:S,0:S].astype(np.float32)
for cx in (S*0.16,S*0.84):          # lamp rows along both kerbs
    for cy in (S*0.25,S*0.75):
        img+=np.exp(-(((xx-cx)/(S*0.05))**2+((yy-cy)/(S*0.2))**2))
img=np.clip(img,0,1)
rgba=np.dstack([np.full((S,S),255,np.uint8)]*3+[(img*255).astype(np.uint8)])
save('road_glow.png',rgba)
# neon smear: colourful soft blobs
img=np.zeros((S,S,3),np.float32); a=np.zeros((S,S),np.float32)
r=np.random.default_rng(5); pal=[(255,60,170),(60,220,255),(255,150,40),(150,90,255),(80,255,170)]
for _ in range(14):
    cx=r.random()*S; cy=r.random()*S; sx=S*(0.02+0.03*r.random()); sy=S*(0.1+0.15*r.random())
    g=np.exp(-(((xx-cx)/sx)**2+((yy-cy)/sy)**2))*(0.5+0.5*r.random())
    c=np.array(pal[r.integers(0,len(pal))],np.float32)/255
    img+=g[...,None]*c; a+=g
a=np.clip(a,0,1); img=np.clip(img/np.maximum(a[...,None],1e-3),0,1)
rgba=np.dstack([(img*255).astype(np.uint8),(a*0.9*255).astype(np.uint8)])
save('neon_smear.png',cv2.cvtColor(rgba,cv2.COLOR_RGBA2BGRA))
print(sorted(os.listdir(OUT)))
