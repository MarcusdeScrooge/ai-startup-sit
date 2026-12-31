"""R157: the sound of a spray can: the ball rattles twice, then the paint hisses in strokes. python3 hiss.py out.ogg"""
import sys, numpy as np, subprocess, tempfile
from scipy.signal import butter, sosfilt
sr = 44100; n = int(4.4*sr); r = np.random.default_rng(5); t = np.arange(n)/sr; o = np.zeros(n)
for a in (.02, .13, .25, .36): # the ball in the can
    k = int(a*sr); m = int(.06*sr); u = np.arange(m)/sr; o[k:k+m] += (np.sin(2*np.pi*2350*u)*.5+np.sin(2*np.pi*3980*u)*.35+r.normal(size=m)*.35)*np.exp(-u*90)*.55
w = r.normal(size=n); h = sosfilt(butter(3, [2600, 11500], 'band', fs=sr, output='sos'), w); b = sosfilt(butter(2, [500, 1800], 'band', fs=sr, output='sos'), w); e = np.zeros(n)
for a, z in ((.55, 1.45), (1.58, 2.3), (2.42, 3.35), (3.46, 4.25)): e += np.clip((t-a)/.035, 0, 1)*np.clip((z-t)/.07, 0, 1)*(.86+.14*np.sin(2*np.pi*(1.7*t+a)))
o += (h*.55+b*.12)*np.clip(e, 0, 1); o = o/np.abs(o).max()*.72; f = tempfile.mktemp('.wav')
from scipy.io import wavfile; wavfile.write(f, sr, (o*32767).astype(np.int16)); subprocess.run(['ffmpeg', '-v', 'error', '-y', '-i', f, '-c:a', 'libvorbis', '-q:a', '5', sys.argv[1]], check=True)
