"""R167: a bumper goes into a drift: a soft low blow, then the crumbs falling back. python3 snowthump.py OUT.ogg"""
import numpy as np, sys, subprocess
from scipy.signal import butter, sosfilt
sr = 44100; n = int(sr*.95); t = np.arange(n)/sr; g = np.random.default_rng(4); w = g.normal(size=n); bp = lambda x, a, b: sosfilt(butter(2, [a, b], 'band', fs=sr, output='sos'), x)
thud = np.sin(2*np.pi*(62*t+18*(1-np.exp(-t*22))/22*1.6))*np.exp(-t*17)*.9; push = bp(w, 180, 1500)*(1-np.exp(-t*260))*np.exp(-t*10)*2.2; hiss = bp(w, 1600, 6200)*(1-np.exp(-t*90))*np.exp(-t*6.5)*.55
grain = np.zeros(n)
for k in range(150): s = int(sr*(.03+.75*g.random()**1.7)); L = int(sr*(.002+.006*g.random())); e = min(n, s+L); grain[s:e] += g.normal(size=e-s)*np.hanning(L)[:e-s]*(.55*np.exp(-s/sr*2.4))*(.3+.7*g.random())
y = thud+push+hiss+bp(grain, 900, 7000)*1.3; y *= np.minimum(1, (n-np.arange(n))/(sr*.12)); y = np.tanh(y/np.abs(y).max()*1.6); y = y/np.abs(y).max()*.82
import wave; f = wave.open('/tmp/s.wav', 'w'); f.setnchannels(1); f.setsampwidth(2); f.setframerate(sr); f.writeframes((y*32767).astype('<i2').tobytes()); f.close(); subprocess.run(['ffmpeg', '-y', '-loglevel', 'error', '-i', '/tmp/s.wav', '-c:a', 'libvorbis', '-q:a', '5', sys.argv[1]], check=True)
