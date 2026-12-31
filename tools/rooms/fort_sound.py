"""R162. Our own sounds of the fortress, one file: 0..1.2 warning tone (loop), 1.5..2.1 lock tone, fast (loop), 2.5..5.5 a rocket leaves its tube, 6..10 siren (loop), 10.5..10.9 the gun of a sentry. python3 fort_sound.py out.ogg"""
import sys,numpy as np,subprocess,wave
R=44100; q=np.random.default_rng(162); out=np.zeros(int(R*11.2))
def put(t,x): i=int(t*R); out[i:i+len(x)]+=x
def tt(d): return np.arange(int(R*d))/R
def beep(d,f,g=.32): t=tt(d); e=np.minimum(1,np.minimum(t/.006,(d-t)/.02)); return g*e*(np.sin(2*np.pi*f*t)+.35*np.sin(4*np.pi*f*t)+.12*np.sin(6*np.pi*f*t))
def lp(x,a): # one pole, coefficient may move
    y=np.empty_like(x); s=0.
    for i in range(len(x)): s+=a[i]*(x[i]-s); y[i]=s
    return y
put(0,beep(.16,980)); put(.3,beep(.16,980)); put(.6,beep(.16,980)); put(.9,beep(.16,980))
for k in range(6): put(1.5+k*.1,beep(.055,1480,.34))
t=tt(3.); n=q.normal(size=len(t)); low=lp(n,.02+.05*np.exp(-t*1.2)); mid=lp(n,np.full(len(t),.35)); env=np.minimum(1,t/.02)*(np.exp(-t*1.35)); crack=lp(q.normal(size=len(t)),np.full(len(t),.5))*np.exp(-t*26); put(2.5,.9*crack+env*(2.6*low+.34*(mid-low)*(.6+.4*np.sin(2*np.pi*31*t))))
t=tt(4.); f=520+180*np.sin(2*np.pi*t/4.-np.pi/2); ph=2*np.pi*np.cumsum(f)/R; ph*=np.round(ph[-1]/(2*np.pi))*2*np.pi/ph[-1]; put(6.,.22*(np.sin(ph)+.4*np.sin(2*ph)+.2*np.sin(3*ph)))
t=tt(.4)
for k in range(3): m=tt(.12); put(10.5+k*.085,(.8*lp(q.normal(size=len(m)),np.full(len(m),.42))*np.exp(-m*38)+.7*np.sin(2*np.pi*(92-180*m)*m)*np.exp(-m*30)))
out/=max(1.,np.abs(out).max()/.92); w=wave.open('/tmp/fs.wav','wb'); w.setnchannels(1); w.setsampwidth(2); w.setframerate(R); w.writeframes((out*32767).astype('<i2').tobytes()); w.close()
subprocess.run(['ffmpeg','-y','-loglevel','error','-i','/tmp/fs.wav','-c:a','libvorbis','-q:a','5',sys.argv[1]],check=True); print('ok',[round(float(np.sqrt((out[int(a*R):int(b*R)]**2).mean())),3) for a,b in((0,1.2),(1.5,2.1),(2.5,5.5),(6,10),(10.5,10.9))])
