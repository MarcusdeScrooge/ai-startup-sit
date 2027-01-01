"""R175: the moving light of a pool, two pictures that tile: the net of light on its floor (caustics) and the glints on its surface. Rays through a wavy surface fall on a plane. python3 caustics.py outdir"""
import numpy as np,cv2,sys
N=512; O=sys.argv[1]; rng=np.random.default_rng(4)
def field(kmin,kmax,n,seed):
    r=np.random.default_rng(seed); y,x=np.mgrid[0:N,0:N]/N*2*np.pi; h=np.zeros((N,N))
    for _ in range(n):
        k=r.uniform(kmin,kmax); a=r.uniform(0,2*np.pi); kx,ky=round(k*np.cos(a)),round(k*np.sin(a))
        if kx==0 and ky==0: continue
        h+=np.cos(kx*x+ky*y+r.uniform(0,6.3))/np.hypot(kx,ky)**1.15
    return h/h.std()
def caustic(seed,depth):
    h=field(4,10,30,seed); S=6; H=cv2.resize(np.tile(h,(3,3)),None,fx=1,fy=1)[N-8:2*N+8,N-8:2*N+8]; gy,gx=np.gradient(H); gx,gy=gx[8:-8,8:-8],gy[8:-8,8:-8]
    up=lambda a:cv2.resize(np.pad(a,2,mode='wrap'),((N+4)*S,(N+4)*S),interpolation=cv2.INTER_CUBIC)[2*S:-2*S,2*S:-2*S]
    gx,gy=up(gx),up(gy); y,x=np.mgrid[0:N*S,0:N*S]/S; px=((x+depth*gx)%N); py=((y+depth*gy)%N); im=np.histogram2d(py.ravel(),px.ravel(),bins=N,range=[[0,N],[0,N]])[0]/(S*S)
    im=cv2.GaussianBlur(np.tile(im,(3,3)),(0,0),1.15)[N:2*N,N:2*N]; return im
c=caustic(11,118.); a=np.clip((c-.7)/3.4,0,1)**.72
cv2.imwrite(O+'/r175_caustic.png',np.dstack([np.full((N,N),240),np.full((N,N),255),np.full((N,N),250),(a*235).astype(np.uint8)]).astype(np.uint8))
h=field(7,24,70,23); gy,gx=np.gradient(h); s=gx*.6-gy*.8; s=s/s.std(); g=np.clip((s-1.0)/1.6,0,1)**1.2; d=np.clip((-s-1.2)/2.2,0,1)
rgb=np.where((g>d)[...,None],np.array([255,255,255.]),np.array([120,70,10.])); al=np.maximum(g*.85,d*.30); al=cv2.GaussianBlur(al,(0,0),.8)
cv2.imwrite(O+'/r175_ripple.png',np.dstack([rgb,al*255]).astype(np.uint8))
b=np.full((N,N*2,3),(150,140,60),np.uint8).astype(float)
for i,f in enumerate(('caustic','ripple')): q=cv2.imread(O+f'/r175_{f}.png',-1).astype(float); k=q[...,3:]/255; b[:,i*N:(i+1)*N]=b[:,i*N:(i+1)*N]*(1-k)+q[...,:3]*k
cv2.imwrite('/tmp/ca.jpg',b)
