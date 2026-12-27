import numpy as np,cv2
rng=np.random.default_rng(7)
def grid(N): y,x=(np.mgrid[0:N,0:N]+.5)/N*2-1; return x,y,np.hypot(x,y),np.arctan2(y,x)
def noise(N,f,seed,wrap=False):
    r=np.random.default_rng(seed); o=np.zeros((N,N),np.float32); a=1.;t=0
    while f<N//3:
        g=r.random((f+1,f+1)).astype(np.float32); o+=a*cv2.resize(g,(N,N),interpolation=cv2.INTER_CUBIC); t+=a; a*=.55; f*=2
    return o/t
def save(n,rgb,a): cv2.imwrite(n+'.png',(np.dstack([rgb[...,2],rgb[...,1],rgb[...,0],a]).clip(0,1)*255).astype(np.uint8))
def heat(v): # white, straw, orange, red
    v=np.clip(v,0,1)[...,None]; k=[(0,(.85,.20,.04)),(.35,(1,.48,.12)),(.62,(1,.80,.36)),(.85,(1,.96,.80)),(1,(1,1,1))]
    o=np.zeros(v.shape[:2]+(3,))
    for (a,ca),(b,cb) in zip(k,k[1:]): m=(v>=a)&(v<=b); t=(v-a)/(b-a); o=np.where(m,np.array(ca)*(1-t)+np.array(cb)*t,o)
    return o
# the flash of a shot seen from the front or the side: four different ones on one picture
N=256; tiles=[]
for s in range(4):
    x,y,r,t=grid(N); n=noise(N,6,20+s); v=np.exp(-(r/.17)**2)*1.2
    k=[5,6,4,7][s]; ph=rng.uniform(0,6.28,k)
    for i in range(k):
        a=2*np.pi*i/k+rng.normal(0,.22); L=rng.uniform(.45,.92); w=rng.uniform(.050,.085)
        u=x*np.cos(a)+y*np.sin(a); q=-x*np.sin(a)+y*np.cos(a); q=q+ .05*np.sin(u*9+ph[i])*u
        v+=np.where(u>0,np.exp(-(q/(w*(1.15-u/L*.9).clip(.05,2)))**2)*np.clip(1-u/L,0,1)**.8,0)*.95
    v*=(.30+1.35*noise(N,11,80+s)*(.6+.8*n)); v*=np.clip((1-r)/.12,0,1); tiles.append(np.clip(v,0,1.25))
V=np.vstack([np.hstack(tiles[:2]),np.hstack(tiles[2:])]); save('r96_muzzle',heat(V*1.02),np.clip(V*1.5,0,1)**1.15)
# a snow edge lying along the kerb and a patch of trodden snow: tile to the left and right
# soft round smoke with light from above for dust, tyre smoke and wrecks
N=256; tiles=[]
for s in range(4):
    x,y,r,t=grid(N); n=noise(N,4,40+s); m=noise(N,9,60+s); d=np.clip(1.05-(r*1.08+.62*(n-.5)+.30*(m-.5)),0,1); a=np.clip(d*1.55,0,1)**1.7*np.clip((1-r)/.16,0,1)
    g=cv2.GaussianBlur((n*.7+m*.3).astype(np.float32),(0,0),3); lit=np.clip(.80+1.5*(g-np.roll(g,-7,0))*2.2-.10*y,.45,1.12); tiles.append((lit,a*.9))
L=np.vstack([np.hstack([tiles[0][0],tiles[1][0]]),np.hstack([tiles[2][0],tiles[3][0]])]); A=np.vstack([np.hstack([tiles[0][1],tiles[1][1]]),np.hstack([tiles[2][1],tiles[3][1]])])
save('r96_puff',np.dstack([L,L,L]),A)
# a spark: hot head, thin tail (the long side is the way it flies)
N=128; x,y,r,t=grid(N); v=np.exp(-(x/.085)**2)*np.clip(1-((y+.55)/1.45),0,1)*np.clip((y+.95)/.14,0,1); v+=np.exp(-((x/.12)**2+((y+.72)/.13)**2)); save('r96_spark',heat(np.clip(v*1.15,0,1)),np.clip(v*1.4,0,1))
B=[]
for f in ('r96_muzzle','r96_puff','r96_spark'):
    i=cv2.imread(f+'.png',-1).astype(float); a=i[...,3:]/255; o=i[...,:3]*a+np.array([60,46,40])*(1-a); B.append(cv2.resize(o.astype(np.uint8),(420,420)))
cv2.imwrite('see.jpg',np.hstack(B))
