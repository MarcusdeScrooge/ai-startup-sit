"""R122: the sounds of speed, computed (no recordings): r122_air.ogg = wind loop 0-6 s, tyres on asphalt 6.5-12.5 s, four cars passing by at 13, 14.6, 16.2, 17.8 s (1.4 s each).
Both loops are periodic by construction (spectrum with random phases), so they have no seam. usage: air.py out.ogg"""
import sys,subprocess,numpy as np
SR=48000; g=np.random.default_rng(122)
def loop(sec,curve,ch=2):
    n=int(sec*SR); f=np.fft.rfftfreq(n,1/SR); out=[]
    for _ in range(ch): out.append(np.fft.irfft(curve(np.maximum(f,1))*np.exp(2j*np.pi*g.random(len(f))),n))
    return np.stack(out,1)
def bump(f,c,w): return np.exp(-(np.log2(f/c)/w)**2)
def level(x,db): return x*10**(db/20)/np.sqrt((x**2).mean())
def sway(sec,parts,depth): # slow gusts, whole periods only
    t=np.arange(int(sec*SR))/SR; s=sum(np.sin(2*np.pi*k*t/sec+g.random()*6.28)/len(parts) for k in parts); return (1+depth*s)[:,None]
wind=loop(6,lambda f:(bump(f,330,1.25)+.35*bump(f,1300,1.0)+.05*bump(f,5200,.9))*(f>45))*sway(6,(1,2,3,5),.42)
tread=loop(6,lambda f:(.9*bump(f,950,.62)+.55*bump(f,150,.8)+.12*bump(f,3000,.8))*(f>40))*sway(6,(2,3,7),.12)
t=np.arange(6*SR)/SR; tread*=(1+.10*np.sin(2*np.pi*31*t))[:,None] # the blocks of the tread, 31 whole periods a second
def passing(tau,ratio,seed):
    n=int(1.4*SR); t=np.arange(n)/SR-.55; r=np.random.default_rng(seed); src=loop(4,lambda f:bump(f,700,1.0)+.5*bump(f,170,.8)+.22*bump(f,2600,1.0),1)[:,0]
    sp=1+(ratio-1)*(-np.tanh(t/tau*1.1)); pos=np.cumsum(sp); x=np.interp(pos%(len(src)-1),np.arange(len(src)),src)
    e=1/(1+(t/tau)**2)**1.1; e*=np.where(t>0,1,np.clip(1+t*.4,0,1)); fade=np.clip(np.minimum((t+.55)/.12,(.85-t)/.25),0,1); fade=fade*fade*(3-2*fade)
    hum=np.sin(np.cumsum(sp)*2*np.pi*(92+8*r.random())/SR)*.35+np.sin(np.cumsum(sp)*2*np.pi*(184+16*r.random())/SR)*.2
    x=(x/np.sqrt((x**2).mean())+hum)*e*fade; return np.repeat((x/np.abs(x).max()*.62)[:,None],2,1)
bank=np.zeros((int(19.6*SR),2))
def put(at,x): i=int(at*SR); bank[i:i+len(x)]+=x
def wrap(x): return np.concatenate([x,x[:int(.25*SR)]]) # the loop goes on a little behind its end: an encoder needs that
put(0,wrap(level(wind,-19))); put(6.5,wrap(level(tread,-20)))
for i,(tau,r) in enumerate(((.13,1.16),(.17,1.13),(.10,1.20),(.22,1.11))): put(13+1.6*i,passing(tau,r,i))
print('peak',round(float(np.abs(bank).max()),3)); pcm=(np.clip(bank,-.98,.98)*32767).astype('<i2')
subprocess.run(['ffmpeg','-v','error','-y','-f','s16le','-ar',str(SR),'-ac','2','-i','-','-c:a','libvorbis','-q:a','6',sys.argv[1]],input=pcm.tobytes(),check=True)
