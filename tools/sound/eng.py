# Engine loops from first principles: exhaust pulses of every cylinder at its crank angle, two pipes of different length,
# muffler, intake and gear noise; every loop is a whole number of engine cycles (circular filters), so it has no seam.
import numpy as np, wave, json, sys
SR=44100
rng=np.random.default_rng(7)
def circ(x,h):
    n=len(x); H=np.fft.rfft(np.pad(h,(0,max(0,n-len(h))))[:n]); return np.fft.irfft(np.fft.rfft(x)*H,n)
def shape(x,pts): # circular equaliser: list of (Hz, dB)
    n=len(x); f=np.fft.rfftfreq(n,1/SR); p=np.array(pts,float)
    g=np.interp(np.log10(np.maximum(f,10)),np.log10(p[:,0]),p[:,1]); return np.fft.irfft(np.fft.rfft(x)*10**(g/20),n)
def peak(x,f0,q,db):
    n=len(x); f=np.fft.rfftfreq(n,1/SR); r=(f/f0); g=1+(10**(db/20)-1)/(1+(q*(r-1/np.maximum(r,1e-6)))**2)
    return np.fft.irfft(np.fft.rfft(x)*g,n)
def pipe(d,refl,lp,n=9000): # reflections of an open tail pipe: alternating sign, duller each time
    h=np.zeros(n); k=0; t=0; a=1.0; imp=np.array([1.0])
    while t<n-600 and k<40:
        h[int(t):int(t)+len(imp)]+=a*imp
        t+=d*SR; a*=-refl; k+=1
        ker=np.exp(-np.arange(24)/lp); ker/=ker.sum(); imp=np.convolve(imp,ker)[:500]
    return h
def loop(v,rpm,load=1.0,sec=1.7):
    r=rpm/v['red']
    cyc=120/rpm; N=max(8,int(round(sec/cyc))); n=int(round(N*cyc*SR))
    per=n/N
    pipes=[np.zeros(n),np.zeros(n)]; air=np.zeros(n)
    width=(.0011+.0016*(1-r))*v.get('soft',1)
    L=int(.03*SR); t=np.arange(L)/SR
    noise=rng.standard_normal(n)
    var=np.array(v['uneven'])
    env=[np.zeros(n),np.zeros(n)]
    for c in range(N):
        for i,(deg,bank) in enumerate(v['fire']):
            at=(c+deg/720)*per+rng.normal(0,v['jit']*per*.004*(1.6-r))
            a=var[i%len(var)]*(1+rng.normal(0,.07+.16*(1-r)*v['lope']))
            s=int(np.floor(at)); fr=at-s
            tt=np.maximum(t-fr/SR,0)
            pulse=(tt/width)*np.exp(1-tt/width)-.33*(tt/(width*3.4))*np.exp(1-tt/(width*3.4)) # blow-down, then suction
            idx=(s+np.arange(L))%n
            pipes[bank][idx]+=a*pulse
            env[bank][idx]+=a*np.exp(-tt/(width*2.2))*(tt>0)
            j=(s+int(per*.31/len(v['fire'])))
            air[(j+np.arange(L))%n]+=a*np.exp(-tt*420)*np.sin(2*np.pi*v['intake']*tt)
    out=np.zeros(n)
    for b in (0,1):
        x=pipes[b]+env[b]*np.roll(noise,b*997)*v['rasp']*(.10+.30*r)
        x=x-x.mean()
        y=circ(x,pipe(v['pipe'][b],v['refl'],v['dull']))
        out+=y*(1 if b==0 else v.get('mix',.92))
    out/=np.sqrt(np.mean(out**2))+1e-9
    air=air-air.mean(); air/=np.sqrt(np.mean(air**2))+1e-9
    out+=air*v['suck']*(.25+.75*r)
    hiss=shape(noise,[(40,-60),(600,-24),(2500,-8),(6000,-10),(12000,-30),(20000,-50)]); hiss/=np.sqrt(np.mean(hiss**2))
    out+=hiss*(.012+.035*r)
    for f0,q,db in v['reson']: out=peak(out,f0,q,db)
    tilt=v['bright']+7*(r-.6)
    out=shape(out,[(20,-24),(38,-6),(60,0),(180,0),(500,-1+tilt*.2),(1500,-4+tilt*.6),(4000,-11+tilt),(9000,-22+tilt),(16000,-40)])
    out/=np.sqrt(np.mean(out**2))
    d=v['drive']*(.55+.75*r)*(.6+.4*load)
    out=np.tanh(out*d)/d if d>.05 else out
    out=shape(out,[(20,-30),(34,-6),(50,0),(7000,0),(12000,-8),(18000,-30)])
    return out/np.max(np.abs(out)),n
def cross(L='LRLLRLRR'): return [(i*90,0 if c=='L' else 1) for i,c in enumerate(L)]
V={
 # big American V8: uneven beat between the pipes, long dull pipes, lopes at idle
 'us8':dict(red=6200,fire=cross(),uneven=[1,.82,.95,1.12,.86,1.05,.9,.98],jit=1.6,lope=1.3,pipe=(.0094,.0107),refl=.62,dull=2.6,rasp=.55,intake=310,suck=.22,reson=[(82,1.6,6),(165,1.8,4),(410,1.4,2)],bright=-1,drive=1.25,soft=1.25,mix=.8),
 # modern biturbo V8: tight, hard, deep bark
 'de8':dict(red=6800,fire=cross('LRRLRLLR'),uneven=[1,.9,1,.94,1.04,.9,.98,1.02],jit=.8,lope=.6,pipe=(.0068,.0077),refl=.55,dull=2.0,rasp=.7,intake=420,suck=.18,reson=[(110,1.6,5),(240,1.7,5),(620,1.5,3)],bright=1.5,drive=1.6,soft=1.0,mix=.9),
 # race V8 with a flat rattle: M-46 GTR
 'race8':dict(red=8300,fire=cross('LRLRLRLR'),uneven=[1,.96,1.02,.98,1,.95,1.03,.99],jit=.5,lope=.4,pipe=(.0049,.0052),refl=.6,dull=1.5,rasp=.9,intake=520,suck=.42,reson=[(190,1.5,3),(480,1.6,5),(1150,1.5,4)],bright=5,drive=1.8,soft=.8,mix=1),
 # flat / V six: hollow rasp of two groups of three
 'six':dict(red=7600,fire=[(0,0),(120,1),(240,0),(360,1),(480,0),(600,1)],uneven=[1,.8,.97,.84,1.03,.78],jit=.8,lope=.5,pipe=(.0062,.0074),refl=.6,dull=1.8,rasp=.75,intake=560,suck=.35,reson=[(150,1.6,4),(360,1.8,5),(900,1.6,4)],bright=3,drive=1.45,soft=.95,mix=.86),
 # straight six: smooth howl, one pipe
 'i6':dict(red=7600,fire=[(i*120,0) for i in range(6)],uneven=[1,.95,1.03,.97,1.01,.94],jit=.6,lope=.4,pipe=(.0071,.0071),refl=.64,dull=1.7,rasp=.6,intake=640,suck=.4,reson=[(130,1.5,3),(395,2.2,7),(1180,1.8,5)],bright=3.5,drive=1.35,soft=.9),
 # four in line: buzz with a boxy middle
 'i4':dict(red=8000,fire=[(i*180,0) for i in range(4)],uneven=[1,.93,1.05,.96],jit=.9,lope=.6,pipe=(.0057,.0057),refl=.66,dull=1.6,rasp=.8,intake=720,suck=.5,reson=[(120,1.4,3),(300,1.8,5),(760,1.7,6),(1900,2,3)],bright=4,drive=1.5,soft=.95),
 # twelve cylinders: a clean scream
 'v12':dict(red=8400,fire=[(i*60,i%2) for i in range(12)],uneven=[1,.97,1.02,.98,1.01,.96,1.03,.99,1,.97,1.02,.98],jit=.4,lope=.25,pipe=(.0046,.0050),refl=.62,dull=1.4,rasp=.55,intake=800,suck=.45,reson=[(210,1.6,3),(640,2,6),(1500,1.8,5)],bright=5,drive=1.4,soft=.75),
 # twelve cylinders of a limousine: a far, velvet pressure
 'lux12':dict(red=5800,fire=[(i*60,i%2) for i in range(12)],uneven=[1,.97,1.02,.98,1.01,.96,1.03,.99,1,.97,1.02,.98],jit=.5,lope=.3,pipe=(.0088,.0094),refl=.4,dull=3.4,rasp=.3,intake=300,suck=.14,reson=[(70,1.4,5),(150,1.6,4)],bright=-6,drive=.8,soft=1.3),
}
R=[.13,.30,.50,.72,.95]
def save(p,y):
    w=wave.open(p,'wb'); w.setnchannels(1); w.setsampwidth(2); w.setframerate(SR); w.writeframes((np.clip(y,-1,1)*32000).astype(np.int16).tobytes()); w.close()
if __name__=='__main__':
    bank={}
    for name,v in V.items():
        out=[]; pos=0; rows=[]
        for k,r in enumerate(R):
            rpm=max(v['red']*r,780)
            y,n=loop(v,rpm)
            y=y/np.sqrt(np.mean(y**2)); y*=.3
            m=np.max(np.abs(y)); 
            if m>.97: y=np.tanh(y/m*1.4)/np.tanh(1.4)*.97
            pad=int(.12*SR) # the loop goes on on both sides, so a player that is a few samples late hears no gap
            seg=np.concatenate([y[-pad:],y,y[:pad]])
            rows.append([round((pos+pad)/SR,4),round(n/SR,5),round(rpm)])
            gap=np.zeros(int(.1*SR)); out+= [seg,gap]; pos+=len(seg)+len(gap)
        w=np.concatenate(out); save(f'nyd_eng_{name}.wav',w); bank[name]=rows
        print(name,round(len(w)/SR,2),'s peak',round(np.max(np.abs(w)),2),rows)
    json.dump(bank,open('eng.json','w'))
