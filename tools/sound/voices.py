"""R140: the sound of the scenes.  voices.py <dir with voice/ and amb/ of branch nyd/voice> <out dir>
Makes r140_words.ogg (every line, one behind the other, equally loud; radio and telephone lines through a narrow band), r140_places.ogg
(loops of places without a seam: recordings of BigSoundBank, CC0, and computed ones) and data.lua for src_r55/Voice.lua (block DATA).
The lines are spoken by .github/voice.py of branch nyd/voice-job (Qwen3-TTS, Apache 2.0, own voices made from descriptions)."""
import sys,json,subprocess,re,numpy as np
from pathlib import Path
src,out=Path(sys.argv[1]),Path(sys.argv[2]); out.mkdir(parents=True,exist_ok=True); SR=48000; g=np.random.default_rng(140)
def read(p,ch): return np.frombuffer(subprocess.run(['ffmpeg','-v','error','-i',str(p),'-f','f32le','-ac',str(ch),'-ar',str(SR),'-'],capture_output=True,check=True).stdout,'<f4').reshape(-1,ch).astype(float)
def write(p,x,q): subprocess.run(['ffmpeg','-v','error','-y','-f','f32le','-ar',str(SR),'-ac',str(x.shape[1]),'-i','-','-c:a','libvorbis','-q:a',str(q),str(p)],input=np.clip(x,-.98,.98).astype('<f4').tobytes(),check=True)
def band(x,lo,hi,soft=.25): # smooth edges in octaves
    n=len(x); f=np.maximum(np.fft.rfftfreq(n,1/SR),1); a=1/(1+(lo/f)**(1/soft))*1/(1+(f/hi)**(1/soft)) if lo else 1/(1+(f/hi)**(1/soft)); return np.fft.irfft(np.fft.rfft(x,axis=0)*a[:,None],n,axis=0)
def loud(x,db): # by the louder parts only, so that pauses do not count
    e=np.sqrt(np.convolve((x**2).mean(1),np.ones(2400)/2400,'same')); r=np.sqrt((e[e>e.max()*.2]**2).mean()); return x*10**(db/20)/r
def limit(x,top=.9): # a soft ceiling: quick down, slow up
    e=np.abs(x).max(1); n=240; pad=np.pad(e,(n,n)); m=np.max(np.lib.stride_tricks.sliding_window_view(pad,2*n+1)[::1],1)[:len(e)]; k=np.minimum(1,top/np.maximum(m,1e-9)); k=np.convolve(np.pad(k,(n,n),'edge'),np.ones(2*n+1)/(2*n+1),'valid'); return x*k[:,None]
# ---------------------------------------------------------------- words
lines=json.load(open(src/'lines.json',encoding='utf8'))['lines']; parts=[]; at=0.0; T={}
def put(x,gap=.18):
    global at
    t=at; parts.append(x); parts.append(np.zeros((int(gap*SR),x.shape[1]))); at+=len(x)/SR+int(gap*SR)/SR; return t
for q in lines:
    x=read(src/'voice'/(q['id']+'.wav'),1); x=band(x,70,15000)
    if q['fx'] in('radio','phone'): x=band(x,380,3000,.12); x=np.tanh(loud(x,-14)*1.7)/1.7+g.standard_normal(x.shape)*.0016
    x=limit(loud(x,-16.5)); n=int(.008*SR); x[:n]*=np.linspace(0,1,n)[:,None]; x[-n*4:]*=np.linspace(1,0,n*4)[:,None]; t=put(x); T[q['text']]=(1,round(t,3),round(len(x)/SR,3))
words=np.concatenate(parts); write(out/'r140_words.ogg',words,6); print('words %.1f s'%(len(words)/SR))
# ---------------------------------------------------------------- places
def loop(x,sec,cross=1.6): # the steadiest piece, its end laid over its beginning
    n,c=int(sec*SR),int(cross*SR); best=None
    for s in range(int(.5*SR),max(int(.5*SR)+1,len(x)-n-c),int(1.5*SR)):
        p=x[s:s+n+c]; e=np.sqrt((p.reshape(-1,p.shape[1])[:len(p)//4800*4800].reshape(-1,4800,p.shape[1])**2).mean((1,2)))+1e-9; k=np.log(e).std()+.35*np.log(e.max()/np.median(e))
        if best is None or k<best[0]: best=(k,s)
    p=x[best[1]:best[1]+n+c].copy(); w=np.sin(np.linspace(0,np.pi/2,c))[:,None]; p[:c]=p[:c]*w+p[n:n+c]*w[::-1]; return p[:n]
def noise(sec,curve):
    n=int(sec*SR); f=np.maximum(np.fft.rfftfreq(n,1/SR),1); return np.stack([np.fft.irfft(curve(f)*np.exp(2j*np.pi*g.random(len(f))),n) for _ in range(2)],1)
def bump(f,c,w): return np.exp(-(np.log2(f/c)/w)**2)
def sway(sec,ks,d): t=np.arange(int(sec*SR))/SR; return (1+d*sum(np.sin(2*np.pi*k*t/sec+g.random()*6.28)/len(ks) for k in ks))[:,None]
def amb(n): return read(src/'amb'/(n+'.mp3'),2)
def tone(sec,freqs,depth=.3): # whole periods: no seam
    t=np.arange(int(sec*SR))/SR; x=np.zeros((len(t),2))
    for f,a in freqs:
        k=round(f*sec); 
        for c in(0,1): d=g.integers(1,4); x[:,c]+=a*np.sin(2*np.pi*k*t/sec+g.random()*6.28)*(1+depth*np.sin(2*np.pi*d*t/sec+g.random()*6.28))
    return x
def hall(x,sec=1.6): # a big room, wrapped round so that the loop stays whole
    n=int(sec*SR); ir=np.stack([g.standard_normal(n)*np.exp(-np.arange(n)/SR*4.2/sec) for _ in(0,1)],1); ir=band(ir,120,3800); m=len(x); return np.fft.irfft(np.fft.rfft(x,axis=0)*np.fft.rfft(np.pad(ir,((0,m-n),(0,0))),axis=0),m,axis=0)
def lvl(x,db): return x*10**(db/20)/np.sqrt((x**2).mean())
def chords(sec,seq,bright): # slow soft chords; each fades over the next, the last over the first
    n=int(sec*SR); x=np.zeros((n,2)); step=n/len(seq); t=np.arange(int(step*1.9))/SR; e=np.sin(np.pi*np.minimum(1,np.arange(len(t))/len(t)))**1.2
    for i,ch in enumerate(seq):
        for f in ch:
            for h,a in((1,1),(2,.32*bright),(3,.14*bright),(4,.05*bright)):
                for c in(0,1):
                    det=1+(c-.5)*.0032*g.random(); y=np.sin(2*np.pi*f*h*det*t+g.random()*6.28)*e*a/len(ch); idx=(int(i*step)+np.arange(len(t)))%n; np.add.at(x[:,c],idx,y*(150/f)**.35)
    return x
def cry(sec,at_,a): # a police siren streets away
    n=int(sec*SR); t=np.arange(n)/SR; x=np.zeros(n); k=(t>at_)&(t<at_+7); u=t[k]-at_; f=690+330*np.sin(2*np.pi*u/3.5-1.4); x[k]=np.sign(np.sin(2*np.pi*np.cumsum(f)/SR))*np.sin(np.pi*u/7)**1.5; return lvl(hall(band(np.stack([x,x*.8],1),350,1500),2.2),a)
S=20; night,street,cab,sea,wind=amb('0680'),amb('0608'),amb('3099'),amb('2573'),amb('0595')
airy=noise(S,lambda f:(bump(f,300,1.3)+.3*bump(f,1200,1))*(f>45))*sway(S,(1,2,3,5,7),.6); turb=noise(S,lambda f:bump(f,150,1.2)+.5*bump(f,900,1.3)+.16*bump(f,3500,.8))*sway(S,(1,2,3),.12)
whine=tone(S,[(1180,.05),(1185,.04),(2360,.02),(96,.3),(143,.2)],.15)
P={'jet':(lvl(turb,-18)+whine*.18,.5),'field':(lvl(turb,-21)*sway(S,(1,),.75)+lvl(airy,-26)+whine*.07,.5),'front':(lvl(loop(street,S),-21)+lvl(band(turb,60,600),-29),.5),
 'road':(lvl(airy,-22)+lvl(loop(band(cab,60,900),S),-22),.5),'cabin':(lvl(loop(cab,S),-20),.5),'street':(lvl(loop(street,S),-19),.5),'block':(lvl(loop(band(street,60,1500),S),-23)+lvl(loop(night,S),-25),.5),
 'night':(lvl(loop(night,S),-21)+cry(S,8,-37),.5),'roof':(lvl(loop(night,S),-24)+lvl(airy,-23)+cry(S,5,-36),.5),'gust':(lvl(airy*sway(S,(2,3,5),.5),-17)+lvl(loop(wind,S),-24),.55),
 'dawn':(lvl(loop(band(night,200,9000),S),-24)+lvl(band(airy,200,2500),-32),.5),'hall':(lvl(hall(loop(band(street,150,1600),S)),-30)+lvl(noise(S,lambda f:bump(f,120,1.1)+.12*bump(f,900,1)),-29)+tone(S,[(100,.006),(200,.003)],.1),.5),
 'sea':(lvl(loop(sea,S),-20),.5),
 'dread':(lvl(chords(32,[(55,82.4,110,164.8),(55,82.4,130.8,164.8),(43.65,87.3,130.8,174.6),(41.2,82.4,123.5,164.8)],.8),-20)+lvl(tone(32,[(36.7,.6),(55,.4)],.8),-27),.42),
 'warm':(lvl(chords(32,[(65.4,130.8,196,329.6),(55,130.8,220,329.6),(43.65,130.8,220,349.2),(49,146.8,196,293.7)],.7),-21),.42),
 'road_':(lvl(chords(32,[(55,110,164.8,261.6),(43.65,130.8,174.6,261.6),(65.4,130.8,196,246.9),(49,123.5,196,293.7)],.75),-22),.36)}
parts=[]; at=0.0; AMB={}
for k,(x,v) in P.items():
    x=limit(x-x.mean(0)); t=put(np.concatenate([x,x[:int(.3*SR)]]),.2); name={'road_':'ride'}.get(k,k); AMB[name]=(round(t,3),round(len(x)/SR,3),v); print('%-7s %6.1f s peak %.2f level %.1f dB, seam %.4f'%(name,t,np.abs(x).max(),20*np.log10(np.sqrt((x**2).mean())),np.abs(x[0]-x[-1]).max()))
places=np.concatenate(parts); write(out/'r140_places.ogg',places,5); print('places %.1f s'%(len(places)/SR))
def lua(s): return '"'+s.replace('\\','\\\\').replace('"','\\"')+'"'
open(out/'data.lua','w',encoding='utf8').write('Voice.T={ -- bank, begin, length\n'+''.join('    [%s]={%d,%.3f,%.3f},\n'%((lua(k),)+v) for k,v in T.items())+'}\nVoice.AMB={ -- begin, length, loudness\n'+''.join('    %s={%.3f,%.3f,%.2f},\n'%((k,)+v) for k,v in AMB.items())+'}\n')
