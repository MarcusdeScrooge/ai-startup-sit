"""The pictures of speed (R119): two rings of radial streaks and the dark corners. usage: rush.py  -> r119_rush1.png r119_rush2.png r119_vignette.png"""
import numpy as np,cv2
def streaks(seed,n,wide,N=1024):
    g=np.random.default_rng(seed); y,x=np.mgrid[0:N,0:N].astype(np.float32); x=(x-N/2+.5)/(N/2); y=(y-N/2+.5)/(N/2); r=np.hypot(x,y); a=(np.arctan2(y,x)/(2*np.pi))%1
    out=np.zeros((N,N),np.float32)
    for i in range(n):
        c=g.random(); w=(.0011+.0030*g.random()**2)*wide; r0=.60+.40*g.random(); L=.25+.5*g.random(); k=.25+.75*g.random()**1.6
        d=(a-c+.5)%1-.5; m=np.abs(d)<w*3.2; t=np.clip((r[m]-r0)/L,0,1); env=np.maximum(np.sin(np.pi*t),0)**1.2; out[m]=np.maximum(out[m],np.maximum(np.exp(-(d[m]/w)**2)-.0001,0)*env*k)
    e=np.clip((r-.52)/.42,0,1); return cv2.GaussianBlur(out*e*e*(3-2*e),(0,0),.8)
def save(n,a,v): cv2.imwrite(n,np.dstack([np.full(a.shape,v,np.uint8)]*3+[np.clip(a*255,0,255).astype(np.uint8)]))
save('r119_rush1.png',streaks(3,150,1),255); save('r119_rush2.png',streaks(11,120,1.25),255)
N=512; y,x=np.mgrid[0:N,0:N]; r=np.hypot((x-N/2+.5)/(N/2),(y-N/2+.5)/(N/2)); t=np.clip((r-.62)/.8,0,1); save('r119_vignette.png',t*t*(3-2*t)+np.random.default_rng(1).normal(0,.004,(N,N))*(t>0),0)
