"""Loopable rotor wash and breech clunk, generated without recordings."""
import numpy as np
from scipy import signal
from scipy.io.wavfile import write
rng=np.random.default_rng(68)
def noise(t,f):
 return signal.sosfilt(signal.butter(2,f,fs=24000,output="sos"),rng.standard_normal(len(t)))
def save(name,v):
 write('.tools/r68_'+name+'.wav',24000,(v*(28000/np.max(np.abs(v)))).astype('int16'))
t=np.arange(72000)/24000
phase=2*np.pi*19*t+.18*np.sin(2*np.pi*t)
rotor=(.38*np.sin(phase*3)+.22*np.sin(phase*6)+noise(t,760)*2.8)*(.36+.64*(.5+.5*np.cos(phase))**3)
save('rotor',rotor+.10*np.sin(2*np.pi*437*t+np.sin(phase)))
t=np.arange(16800)/24000
y=noise(t,5600)*.26*np.sin(np.pi*t/.7)**2
for at,hz in [(0,490),(.21,225),(.39,142)]:
 u=np.maximum(t-at,0)
 y+=(u>0)*(noise(t,3700)+np.sin(2*np.pi*hz*u)+.33*np.sin(2*np.pi*hz*3.1*u))*np.exp(-u*30)
save('load',y)
