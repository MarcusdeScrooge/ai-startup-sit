import numpy as np,wave,sys
def load(f):
    w=wave.open(f); return np.frombuffer(w.readframes(w.getnframes()),np.int16).astype(np.float32)/32768
def track(a,sr=44100,hop=0.05,win=0.2,lo=25,hi=600):
    n=int(win*sr); h=int(hop*sr); out=[]
    for s in range(0,len(a)-n,h):
        x=a[s:s+n]*np.hanning(n); rms=np.sqrt((x**2).mean())
        X=np.abs(np.fft.rfft(x,8*n)); f=np.fft.rfftfreq(8*n,1/sr)
        # harmonic product spectrum
        hps=X.copy()
        for k in (2,3,4): hps[:len(X)//k]*=X[::k][:len(X)//k]
        band=(f>lo)&(f<hi); i=np.argmax(hps*band)
        out.append((s/sr,f[i],rms))
    return np.array(out)
if __name__=='__main__':
    for f in sys.argv[1:]:
        t=track(load(f)); print('==',f)
        for k in range(0,len(t),5):
            r=t[k]; print(f'{r[0]:5.2f}s f0={r[1]:6.1f}Hz rms={r[2]:.3f}')
