# R137: the crash bank without bells. The takes of R80 (assets/upload/audio/r80_crash.ogg on nyd/assets, recordings CC0) rang: rolling over at a
# clean 2110 Hz, falling pieces, and the scrape was nothing but tones. Lines that stand still in the spectrum are taken down to the noise around
# them, what crunches and thumps stays. The scrape is made anew: rough, broad noise that catches and slips. Same times as before.
# usage: python3 tools/sound/crash_bank.py old.ogg new.ogg
import sys,subprocess,numpy as np,scipy.signal as sg
R=44100
def load(p): return np.frombuffer(subprocess.run(['ffmpeg','-v','error','-i',p,'-ac','1','-ar',str(R),'-f','f32le','-'],capture_output=True).stdout,np.float32).astype(float)
T=dict(l=[[.1,.666],[.986,.291],[1.497,.366],[2.084,.577]],m=[[2.881,1.024],[4.125,1.175],[5.519,1.162],[6.901,1.114],[8.235,1.108]],
 h=[[9.563,2.203],[11.986,2.332],[14.539,1.9],[16.658,2.077],[18.956,2.163]],r=[[21.338,1.344],[22.903,1.269],[24.392,1.506]],
 g=[[26.118,.919],[27.257,1.036],[28.513,1.041]],d=[[29.774,1.334],[31.328,1.273],[32.821,1.614]],s=[[34.655,2.4]])
rng=np.random.default_rng(137)
def calm(x,cap,low):
    pad=np.concatenate([np.zeros(2048),x,np.zeros(4096)])
    for n in (4096,2048):
        f,t,S=sg.stft(pad,R,nperseg=n,noverlap=n*3//4); P=np.abs(S)
        w=61 if n==4096 else 31
        base=np.zeros_like(P)
        for j in range(P.shape[1]): # the quiet part of the neighbourhood, so that a cluster of lines does not hide itself
            c=np.pad(P[:,j],w//2,mode='reflect'); v=np.lib.stride_tricks.sliding_window_view(c,w); base[:,j]=np.percentile(v,40,axis=1)
        hold=sg.convolve2d(np.minimum(P/(base+1e-9),50),np.ones((1,5))/5,mode='same') # only what stays for some frames is a tone
        lim=base*cap; k=(f>low)[:,None]&(hold>cap*1.05)&(P>lim); G=np.where(k,lim/(P+1e-12),1)
        S=S*G; S[k]*=np.exp(1j*rng.uniform(-1,1,k.sum())); pad=sg.istft(S,R,nperseg=n,noverlap=n*3//4)[1]
    return pad[2048:2048+len(x)]
def scrape(n):
    m=n+R//4; x=rng.normal(size=m)
    def band(a,b,g): return g*sg.sosfilt(sg.butter(2,[a,b],'band',fs=R,output='sos'),x)
    y=band(160,520,1.2)+band(560,1700,.8)+band(1700,3800,.32)+band(4000,8000,.09)
    def slow(hz,lo,hi): z=sg.sosfiltfilt(sg.butter(2,hz,'low',fs=R,output='sos'),rng.normal(size=m)); z=(z-z.min())/(z.max()-z.min()); return lo+(hi-lo)*z
    grit=np.abs(sg.sosfilt(sg.butter(2,[25,140],'band',fs=R,output='sos'),rng.normal(size=m))); grit/=grit.std()
    y=y*slow(9,.35,1)*(.45+.4*np.clip(grit,0,2.4)); y=np.tanh(y/y.std()*.8)
    f=R//4; w=np.linspace(0,1,f); out=y[:n].copy(); out[:f]=y[:f]*np.sqrt(w)+y[n:n+f]*np.sqrt(1-w); return out # the end runs into the beginning
if __name__=='__main__':
    x=load(sys.argv[1]); out=x.copy()
    for k,l in T.items():
        for i,(a,d) in enumerate(l):
            p,q=int(a*R),int((a+d)*R); c=x[p:q]; rms=np.sqrt((c**2).mean())
            if k=='s': y=scrape(q-p)
            else:
                y=calm(c,dict(g=3.2,r=1.7,d=1.8).get(k,2.4),dict(g=700).get(k,500))
                if k in 'rd': # the crunch of a body under it, so that nothing thin is left
                    s,e=T['m'][(i+(1 if k=='d' else 0))%5]; b=calm(x[int(s*R):int((s+e)*R)],2.4,500); b=np.pad(b,(0,max(0,len(y)-len(b))))[:len(y)]
                    y=y/np.sqrt((y**2).mean())+(.55 if k=='r' else .3)*b/np.sqrt((b**2).mean())
                    n=int(.03*R); y[-n:]*=np.linspace(1,0,n)
            y=y*rms*(.7 if k=='s' else 1)/np.sqrt((y**2).mean()); y=np.where(np.abs(y)<.7,y,np.sign(y)*(.7+.28*np.tanh((np.abs(y)-.7)/.28)))
            out[p:q]=y
    subprocess.run(['ffmpeg','-v','error','-y','-f','f32le','-ar',str(R),'-ac','1','-i','-','-c:a','libvorbis','-q:a','6',sys.argv[2]],input=out.astype(np.float32).tobytes(),check=True)
