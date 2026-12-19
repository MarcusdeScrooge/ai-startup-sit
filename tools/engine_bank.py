import numpy as np,wave,sys,json
sys.path.insert(0,'/home/claude/tools')
from pitch import load
SR=44100
def f0track(a,hop=0.01,win=0.12,lo=60,hi=420):
    n=int(win*SR); h=int(hop*SR); ts=[];fs=[]
    for s in range(0,len(a)-n,h):
        x=a[s:s+n]*np.hanning(n)
        X=np.abs(np.fft.rfft(x,16*n)); f=np.fft.rfftfreq(16*n,1/SR)
        hps=X.copy()
        for k in (2,3): hps[:len(X)//k]*=X[::k][:len(X)//k]
        band=(f>lo)&(f<hi); i=np.argmax(hps*band)
        ts.append((s+n/2)/SR); fs.append(f[i])
    return np.array(ts),np.array(fs)
def flatten(a,t0,t1,target,lo,hi):
    seg=a[int((t0-0.15)*SR):int((t1+0.15)*SR)]
    ts,fs=f0track(seg,lo=lo,hi=hi)
    # smooth and keep monotone-ish
    from numpy import convolve
    k=np.ones(9)/9; fs=np.convolve(np.pad(fs,4,mode='edge'),k,'valid')
    t=np.arange(len(seg))/SR
    f=np.interp(t,ts,fs)
    phase=np.cumsum(f)/SR             # cycles elapsed at each input sample
    i0=int(0.15*SR); i1=len(seg)-int(0.15*SR)
    p0,p1=phase[i0],phase[i1]
    ncyc=int(p1-p0)
    out_len=int(ncyc/target*SR)
    tau=np.arange(out_len)/SR
    want=p0+target*tau                # constant-rate phase
    src=np.interp(want,phase,np.arange(len(seg)))
    y=np.interp(src,np.arange(len(seg)),seg)
    # loop seam: crossfade last 40 ms into the start
    xf=int(0.04*SR); w=np.sin(np.linspace(0,np.pi/2,xf))**2
    y[:xf]=y[:xf]*w+y[-xf:]*(1-w); y=y[:-xf]
    return y/np.abs(y).max()*0.85, float(np.median(f[i0:i1]))
def save(path,y):
    w=wave.open(path,'wb'); w.setnchannels(1); w.setsampwidth(2); w.setframerate(SR)
    w.writeframes((np.clip(y,-1,1)*32767).astype(np.int16).tobytes()); w.close()
if __name__=='__main__':
    aston=load('0600.wav'); revs=load('0291.wav'); cobra=load('0534.wav')
    loops=[]
    for name,src,t0,t1,target,lo,hi in [
        ('low',revs,0.75,1.35,95,60,160),
        ('mid',revs,2.85,3.55,135,80,200),
        ('high',aston,1.45,2.05,185,120,260),
        ('top',aston,2.05,2.6,232,170,300)]:
        y,med=flatten(src,t0,t1,target,lo,hi); loops.append((name,y,target)); print(name,'len',round(len(y)/SR,2),'median src f0',round(med,1))
        save(f'loop_{name}.wav',y)
    # idle: Cobra steady idle rumble, seamless by crossfade
    seg=cobra[int(16.0*SR):int(18.2*SR)].copy(); xf=int(0.08*SR); w=np.sin(np.linspace(0,np.pi/2,xf))**2
    seg[:xf]=seg[:xf]*w+seg[-xf:]*(1-w); seg=seg[:-xf]; seg=seg/np.abs(seg).max()*0.85
    save('loop_idle.wav',seg); print('idle len',round(len(seg)/SR,2))
