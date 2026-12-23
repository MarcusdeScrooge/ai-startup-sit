"""R57: forged and woven carbon as seamless colour maps, and the sound of the air suspension. All drawn/synthesised here."""
import numpy as np, cv2
rng=np.random.default_rng(7); N=1024
# forged: chopped strands pressed at random angles; each chip has its own sheen and fine fibres along it
S=2; W=N*S; img=np.full((W,W),34,np.float32); 
yy,xx=np.mgrid[0:360,0:360].astype(np.float32)-180
for k in range(2600):
    big=1-k/2600; L=rng.uniform(70,170)*(.75+.35*big); w=rng.uniform(26,62)*(.75+.35*big); a=rng.uniform(0,np.pi); c,s=np.cos(a),np.sin(a)
    u=xx*c+yy*s; v=-xx*s+yy*c; ragged=6*np.sin(v*.21+k)+4*np.sin(v*.53+2*k); m=(np.abs(u)+ragged<L/2)&(np.abs(v)+2*np.sin(u*.09+k)<w/2)
    base=rng.choice([20,28,38,52,72,98],p=[.2,.24,.22,.17,.11,.06])*rng.uniform(.85,1.15); fib=np.sin(v*1.9+rng.uniform(0,6))*.10+np.sin(v*.83+rng.uniform(0,6))*.10+.12*np.sin(u*.02+rng.uniform(0,6)); edge=np.clip((w/2-np.abs(v))/3,0,1)*np.clip((L/2-np.abs(u)-ragged)/4,0,1)
    t=base*(1+fib); cy,cx=rng.integers(0,W,2); iy=(np.arange(360)+cy)%W; ix=(np.arange(360)+cx)%W; q=np.ix_(iy,ix); al=m*(.55+.45*edge); img[q]=img[q]*(1-al)+(t*(.72+.28*edge))*al
f=cv2.resize(np.clip(img,0,255),(N,N),interpolation=cv2.INTER_AREA); out=np.stack([f*1.04,f*1.0,f*.97],-1); cv2.imwrite('/home/claude/works/carbon_forged.png',np.clip(out,8,150).astype(np.uint8))
# woven 2x2 twill
n=16; c=N//n; y,x=np.mgrid[0:N,0:N]; i,j=x//c,y//c; warp=((i+j)%4<2); u=(x%c)/c-.5; v=(y%c)/c-.5
a=np.where(warp,34+40*np.cos(u*np.pi)**1.5,20+22*np.cos(v*np.pi)**1.5); fib=np.where(warp,np.sin(x*2*np.pi*8/c),np.sin(y*2*np.pi*8/c))*3; w=np.clip(a+fib,8,120); out=np.stack([w*1.04,w,w*.97],-1); cv2.imwrite('/home/claude/works/carbon_twill.png',cv2.GaussianBlur(out.astype(np.uint8),(0,0),.7))
# sound: air rushes in, body rises, soft stop
from scipy.io import wavfile
sr=44100; t=np.arange(int(sr*.62))/sr; nz=rng.normal(size=len(t)); F=np.fft.rfft(nz); fr=np.fft.rfftfreq(len(t),1/sr); F*=np.exp(-((fr-2300)/1700)**2)+.35*np.exp(-((fr-600)/420)**2); h=np.fft.irfft(F,len(t)); h/=np.abs(h).max()
env=np.minimum(t/.03,1)*np.exp(-t*7.5); th=np.sin(2*np.pi*(62*t-18*t*t))*np.exp(-((t-.05)/.09)**2)*.8; s=h*env*.55+th; s=s/np.abs(s).max()*.8; s[-2000:]*=np.linspace(1,0,2000); wavfile.write("/home/claude/works/nyd_air.wav",sr,(s*32000).astype(np.int16))
