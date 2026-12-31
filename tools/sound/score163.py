"""R163: the music of the big jobs, computed: 'heist' (a pulse of the basses, a clock, slow strings), 'sky' (the flight), and single blows and sweeps for the cuts.
score163.py OUT.ogg   prints the table for Voice.AMB / Voice.HITS"""
import sys,subprocess,numpy as np
SR=48000; g=np.random.default_rng(163); S=32; N=S*SR; T=np.arange(N)/SR
def fil(x,lo,hi,s=.25):
    n=len(x); f=np.maximum(np.fft.rfftfreq(n,1/SR),1); a=1/(1+(f/hi)**(1/s)); a=a/(1+(lo/f)**(1/s)) if lo else a; return np.fft.irfft(np.fft.rfft(x,axis=0)*(a[:,None] if x.ndim>1 else a),n,axis=0)
def lvl(x,db): return x*10**(db/20)/np.sqrt((x**2).mean())
def hall(x,sec,lo=140,hi=5200): # wrapped round: the loop stays whole
    n=int(sec*SR); ir=np.stack([g.standard_normal(n)*np.exp(-np.arange(n)/SR*5.5/sec) for _ in(0,1)],1); ir=fil(ir,lo,hi); return np.fft.irfft(np.fft.rfft(x,axis=0)*np.fft.rfft(np.pad(ir,((0,len(x)-n),(0,0))),axis=0),len(x),axis=0)
def put(x,at,y,pan=0.): i=(int(at*SR)+np.arange(len(y)))%len(x); l,r=np.cos((pan+1)*np.pi/4),np.sin((pan+1)*np.pi/4); np.add.at(x[:,0],i,y*l); np.add.at(x[:,1],i,y*r)
def saw(f,n,det=0.): t=np.arange(n)/SR; k=np.arange(1,max(2,int(min(40,5200/f)))); return sum(np.sin(2*np.pi*f*(1+det)*h*t+h*.7)/h for h in k)
def env(n,a,d,p=1.): t=np.arange(n)/SR; return np.minimum(1,t/a)*np.exp(-np.maximum(0,t-a)/d)**p
def strings(seq,step,bright,vib=.0035):
    x=np.zeros((N,2)); n=int(step*1.55*SR); t=np.arange(n)/SR; e=np.sin(np.pi*np.arange(n)/n)**.8
    for i,ch in enumerate(seq):
        for f in ch:
            for v in range(3):
                d=g.normal()*.0016; ph=2*np.pi*f*(1+d)*t+vib*f/5*np.sin(2*np.pi*(4.7+g.random())*t+g.random()*6); y=sum(np.sin(ph*h+g.random()*6)*bright**(h-1)/h for h in range(1,9))*e/len(ch)*(140/f)**.3; put(x,i*step-step*.27,y,g.random()*1.6-.8)
    return x
nt=lambda m:440*2**((m-69)/12)
# ---- heist: A minor, two seconds a bar
bars=[45,45,41,41,38,38,40,40]*2; H=np.zeros((N,2)); P=np.zeros((N,2)); C=np.zeros((N,2)); D=np.zeros((N,2))
for b,m in enumerate(bars):
    for k in range(8):
        n=int(.24*SR); a=1. if k in(0,3,6) else .55; y=fil(saw(nt(m),n)*env(n,.004,.09),30,420+260*a)*a; put(P,b*2+k*.25,y,0)
    n=int(2.4*SR); t=np.arange(n)/SR; put(H,b*2,np.sin(2*np.pi*(nt(m-12)*t))*env(n,.02,.9),0)
    for k in range(16):
        n=int(.05*SR); y=fil(g.standard_normal(n)*env(n,.0008,.010 if k%4 else .02),5200,15000)*(.9 if k%4==0 else .45 if k%2==0 else .25); put(C,b*2+k*.125,y,.35 if k%2 else -.35)
    if b%2==0: n=int(1.6*SR); t=np.arange(n)/SR; put(D,b*2,np.sin(2*np.pi*(46*t+7*(1-np.exp(-t*22))/3))*env(n,.002,.34)+.25*fil(g.standard_normal(n)*env(n,.002,.05),80,900),0)
    if b%4==3: 
        for k,v in((3.0,.5),(3.25,.6),(3.5,.8)): n=int(.7*SR); t=np.arange(n)/SR; put(D,b*2-2+k,v*np.sin(2*np.pi*(62*t+6*(1-np.exp(-t*26))/3))*env(n,.002,.16),.2)
M=np.zeros((N,2))
for i,(b,m) in enumerate([(4,76),(4.75,72),(5.5,71),(6,69),(8,76),(8.75,77),(9.5,76),(10,72),(12,74),(13,71),(14,68)]): n=int(1.5*SR); t=np.arange(n)/SR; put(M,b*2,sum(np.sin(2*np.pi*nt(m)*h*t)*a*np.exp(-t*(2.2+h*1.4)) for h,a in((1,1),(2,.42),(3,.16),(5.02,.06)))*np.minimum(1,t/.004),(-.3,.3)[i%2])
seq=[(57,64,69,72),(53,60,69,72),(50,57,65,69),(52,59,64,68)]*2
heist=lvl(P,-21)+lvl(H,-24)+lvl(C,-37)+lvl(D,-25)+lvl(strings([[nt(m) for m in c] for c in seq],4.,.62),-28)+lvl(M+hall(M,2.4)*.02*40,-32); heist=heist+lvl(hall(heist,1.8),-33)
# ---- sky: D major with a wide top, running notes
sq=[(50,57,62,66,74),(47,54,62,66,71),(43,55,59,62,74),(45,57,61,64,69)]*2; A_=np.zeros((N,2)); L=np.zeros((N,2)); K=np.zeros((N,2))
for i,c in enumerate(sq):
    for k in range(16): m=c[1:][[0,1,2,3,2,1,3,2][k%8]]+12; n=int(.9*SR); t=np.arange(n)/SR; put(A_,i*4+k*.25,sum(np.sin(2*np.pi*nt(m)*h*t)*a*np.exp(-t*(4+h*2.)) for h,a in((1,1),(2,.3),(3,.1)))*np.minimum(1,t/.005)*(1 if k%4==0 else .6),np.sin(k*1.1)*.7)
    n=int(4.4*SR); put(L,i*4,fil(saw(nt(c[0]-12),n)*env(n,.25,2.6),25,240),0)
    for k in range(4): n=int(.5*SR); t=np.arange(n)/SR; put(K,i*4+k,np.sin(2*np.pi*(50*t+8*(1-np.exp(-t*30))/3))*env(n,.002,.13),0)
sky=lvl(strings([[nt(m) for m in c] for c in sq],4.,.7),-21)+lvl(A_+0,-29)+lvl(L,-24)+lvl(K,-31); sky=sky+lvl(hall(sky,3.),-29)
# ---- single ones
def one(sec): return np.zeros((int(sec*SR),2))
boom=one(3.4); n=len(boom); t=np.arange(n)/SR
for c in(0,1): boom[:,c]=(np.sin(2*np.pi*(38*t+16*(1-np.exp(-t*9))/9)))*np.exp(-t*1.5)+.55*fil(sum(saw(f*(1+(c-.5)*.004),n) for f in(55,82.4,110,164.8))/4,50,1500)*np.minimum(1,t/.02)*np.exp(-t*1.25)+.3*fil(g.standard_normal(n),60,1800)*np.exp(-t*7)
def sweep(sec,up,lo,hi):
    n=int(sec*SR); t=np.arange(n)/n; x=np.zeros((n,2)); k=12; w=g.standard_normal((n,2))
    for i in range(k): c=lo*(hi/lo)**((i+.5)/k); pos=(i+.5)/k if up else 1-(i+.5)/k; x+=fil(w,c*.7,c*1.4)*np.exp(-((t-pos*.86-.05)/.13)**2)[:,None]*(c/lo)**-.12
    return x*(np.sin(np.pi*t)**.5)[:,None]
whoosh=sweep(1.1,True,160,3800); fall=sweep(1.6,False,120,2600)
tick=one(.12); n=len(tick); tick[:,0]=tick[:,1]=fil(g.standard_normal(n)*env(n,.0006,.006),1800,9000)+.4*np.sin(2*np.pi*2100*np.arange(n)/SR)*env(n,.0006,.012)
P_={'heist':(heist,-19,.46),'sky':(sky,-19,.46),'boom':(boom,-15,.8),'whoosh':(whoosh,-20,.55),'fall':(fall,-21,.55),'tick':(tick,-24,.5)}; parts=[]; at=0.
for k,(x,db,v) in P_.items():
    x=lvl(x-x.mean(0),db); m=np.abs(x).max(); x=np.tanh(x/.9)*.9 if m>.9 else x; n=int(.004*SR)
    if k not in('heist','sky'): x[:n]*=np.linspace(0,1,n)[:,None]; x[-n*4:]*=np.linspace(1,0,n*4)[:,None]
    y=np.concatenate([x,x[:int(.3*SR)]]) if k in('heist','sky') else x; gap=np.zeros((int(.2*SR),2)); print('    %s={%.3f,%.3f,%.2f,2}, -- peak %.2f'%(k,at,len(x)/SR,v,np.abs(x).max())); parts+= [y,gap]; at+=(len(y)+len(gap))/SR
A=np.concatenate(parts); subprocess.run(['ffmpeg','-v','error','-y','-f','f32le','-ar',str(SR),'-ac','2','-i','-','-c:a','libvorbis','-q:a','5',sys.argv[1]],input=np.clip(A,-.98,.98).astype('<f4').tobytes(),check=True); print('%.1f s'%at)
