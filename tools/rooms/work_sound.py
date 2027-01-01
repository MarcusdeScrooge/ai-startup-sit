"""R169/R170. Our own sounds of work done with one's hands, one file. python3 work_sound.py OUT.ogg   Regions (seconds, length) stand in module Hands (Hands.CLIP)."""
import sys, numpy as np, subprocess, wave
R = 44100; q = np.random.default_rng(169); out = np.zeros(int(R*16.5))
def put(t, x, g=1.): i = int(t*R); out[i:i+len(x)] += x*g
def tt(d): return np.arange(int(R*d))/R
def lp(x, a):
    a = np.broadcast_to(a, x.shape); y = np.empty_like(x); s = 0.
    for i in range(len(x)): s += a[i]*(x[i]-s); y[i] = s
    return y
def hp(x, a): return x-lp(x, a)
def noise(d): return q.normal(size=int(R*d))
def ring(d, fs, dec, amp=None): t = tt(d); return sum((amp[i] if amp else 1/(i+1))*np.sin(2*np.pi*f*t+i)*np.exp(-t*dec*(1+.25*i)) for i, f in enumerate(fs))
def thump(d, f, dec, drop=40): t = tt(d); return np.sin(2*np.pi*(f*t-drop*t*t))*np.exp(-t*dec)*np.minimum(1, t/.002)
def click(d=.03, a=.5, dec=180): t = tt(d); return lp(noise(d), a)*np.exp(-t*dec)
def loop(x, n=3000): w = np.linspace(0, 1, n); x[:n] = x[:n]*w+x[-n:]*(1-w); return x[:-n]
# 0 pump: motor, liquid in the hose
t = tt(3.+3000/R); flow = lp(hp(noise(len(t)/R), .05), .16)*(1+.25*np.sin(2*np.pi*7*t)+.15*np.sin(2*np.pi*11.3*t)); motor = .5*np.sin(2*np.pi*118*t)+.25*np.sin(2*np.pi*236*t+.4)+.12*np.sin(2*np.pi*59*t)+.06*np.sin(2*np.pi*708*t); put(0, loop(.55*flow+.20*motor*(1+.1*np.sin(2*np.pi*3*t))))
t = tt(.11); put(3.3, .34*np.minimum(1, np.minimum(t/.004, (.11-t)/.02))*(np.sin(2*np.pi*1760*t)+.3*np.sin(2*np.pi*3520*t)))                       # key of the pump
put(3.6, .5*ring(.34, [410, 1130, 1890, 2740], 16)); put(3.6, click(.05, .5), .9); put(3.72, click(.04, .35), .5)                                    # nozzle out of the cradle
for k in range(9): put(4.2+k*.095+q.uniform(-.008, .008), click(.035, .32, 150), .55+.2*(k % 2)); 
t = tt(.9); put(4.2, lp(hp(noise(.9), .2), .5)*.06*(1+np.sin(2*np.pi*10.5*t))*np.minimum(1, t/.05)*np.minimum(1, (.9-t)/.1))                         # the cap
put(5.5, .7*ring(.2, [620, 1480, 2300], 34)); put(5.5, click(.05, .6, 120), 1.2); put(5.5, thump(.12, 150, 40), .5)                                   # the trigger jumps out
put(6.0, click(.04, .45), .9); put(6.05, thump(.3, 120, 16, 20), .45); t = tt(.42); put(6.08, lp(noise(.42), .05)*np.sin(np.pi*t/.42)*.5)                 # a door of a car opens
put(6.8, thump(.5, 92, 11, 30), 1.25); put(6.8, lp(noise(.3), .12)*np.exp(-tt(.3)*22), 1.1); put(6.845, click(.05, .45, 110), .7); put(6.80, ring(.3, [240, 530, 910], 26), .22)   # and falls shut
t = tt(2.0); put(7.6, .55*ring(.5, [230, 610, 1270, 2210], 9)); put(7.6, click(.06, .5, 80), 1.1)                                                        # the bolt of a truck, its doors
g = np.sin(2*np.pi*(95+60*np.sin(2*np.pi*.6*t)+20*np.sin(2*np.pi*2.3*t))*t*.9); put(7.95, lp(np.sign(g)*(.5+.5*noise(2.)*.4), .06)*.5*np.sin(np.pi*t/2.)**1.5); put(9.75, thump(.45, 74, 9, 20), .9); put(9.75, ring(.45, [150, 390, 820], 12), .3)
t = tt(.62); f = 60+190*t/.62; ph = np.cumsum(f)/R; z = (np.abs((ph % 1)-.5) < .16)*1.; put(10.5, hp(lp(noise(.62)*z, .6), .25)*.75*np.minimum(1, t/.03)*np.minimum(1, (.62-t)/.06))   # a zip
put(11.4, thump(.5, 68, 10, 20), 1.15); t = tt(.5); put(11.4, lp(noise(.5), .18)*np.exp(-t*12)*.9); put(11.46, lp(hp(noise(.35), .2), .5)*np.exp(-tt(.35)*9)*.16)                       # a bag falls into the boot
t = tt(.55); put(12.2, hp(lp(noise(.55), .45), .12)*(np.exp(-((t-.08)/.05)**2)+.7*np.exp(-((t-.27)/.07)**2)+.4*np.exp(-((t-.44)/.04)**2))*.55); put(12.24, thump(.2, 130, 24), .3)         # a box is taken
put(13.1, click(.05, .5, 120), .9); put(13.1, ring(.25, [330, 870, 1610], 20), .25); t = tt(.7); put(13.16, lp(noise(.7), .03)*np.sin(np.pi*t/.7)*1.2)                              # the boot opens
put(14.1, thump(.55, 80, 10, 25), 1.25); put(14.1, lp(noise(.35), .14)*np.exp(-tt(.35)*17), 1.2); put(14.14, click(.05, .45, 110), .8)                                              # the boot shuts
t = tt(1.1); put(15.0, sum(.28*ring(.5, [1900+300*k, 3100+170*k, 4700], 14)[:int(R*.5)] if 0 else 0 for k in range(1)) if 0 else .25*ring(.9, [2093, 3136, 4186], 6))                         # something dear was found
pk = np.abs(out).max(); out *= .93/pk; out = np.tanh(out*1.5)/np.tanh(1.5)*.93
w = wave.open('/tmp/ws.wav', 'wb'); w.setnchannels(1); w.setsampwidth(2); w.setframerate(R); w.writeframes((out*32767).astype('<i2').tobytes()); w.close()
subprocess.run(['ffmpeg', '-y', '-loglevel', 'error', '-i', '/tmp/ws.wav', '-c:a', 'libvorbis', '-q:a', '5', sys.argv[1]], check=True)
CL = dict(pump=(0, 3), key=(3.3, .12), lift=(3.6, .36), cap=(4.2, .95), clack=(5.5, .25), open=(6, .55), shut=(6.8, .6), bolt=(7.6, 2.7), zip=(10.5, .65), bag=(11.4, .55), box=(12.2, .6), boot=(13.1, .75), lid=(14.1, .6), find=(15, .95))
print({k: round(float(np.sqrt((out[int(a*R):int((a+d)*R)]**2).mean())), 3) for k, (a, d) in CL.items()})
