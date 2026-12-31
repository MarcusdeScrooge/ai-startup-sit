"""R149: an elevated train passing: our own synthesis. A seamless loop of 4.8 s: rumble of the steel deck, wheels over the joints of the rails, a thin squeal."""
import numpy as np,wave,sys,subprocess
sr=44100; T=4.8; n=int(sr*T); q=np.random.default_rng(3); f=np.fft.rfftfreq(n,1/sr)
def noise(shape): s=np.fft.rfft(q.normal(0,1,n)); x=np.fft.irfft(s*shape(np.maximum(f,1)),n); return x/np.abs(x).max()
low=noise(lambda f:np.exp(-((np.log(f)-np.log(62))/.55)**2)); mid=noise(lambda f:np.exp(-((np.log(f)-np.log(310))/.7)**2)); hi=noise(lambda f:np.exp(-((np.log(f)-np.log(2600))/.5)**2))
t=np.arange(n)/sr; out=.62*low+.22*mid*(1+.4*np.sin(2*np.pi*t*5/T))+.05*hi
def hit(at,g): # a wheel over a joint: a knock of steel and wood, wraps round the loop
    m=int(.32*sr); u=np.arange(m)/sr; s=np.sin(2*np.pi*88*u)*np.exp(-u*22)+.6*np.sin(2*np.pi*212*u+.4)*np.exp(-u*34)+.35*np.sin(2*np.pi*1340*u)*np.exp(-u*70)+.25*q.normal(0,1,m)*np.exp(-u*90); i=(int(at*sr)+np.arange(m))%n; out[i]+=g*s
for k in range(4):
    for d,g in((0,.62),(.11,.55),(.42,.5),(.53,.46)): hit(k*1.2+.06+d,g*(1+.1*q.normal()))
sq=np.sin(2*np.pi*(1180*t+18/ (2*np.pi)*np.sin(2*np.pi*3*t/T)))*np.maximum(0,np.sin(2*np.pi*t/T))**6*.05; out+=sq
out=np.tanh(out*1.1); out=out/np.abs(out).max()*.86
w=wave.open('/tmp/r149_el.wav','wb'); w.setnchannels(1); w.setsampwidth(2); w.setframerate(sr); w.writeframes((out*32767).astype('<i2').tobytes()); w.close(); subprocess.run(['ffmpeg','-y','-loglevel','error','-i','/tmp/r149_el.wav','-c:a','libvorbis','-q:a','4',sys.argv[1]])
