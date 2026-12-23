import numpy as np, json
from eng import SR,shape,save,circ
rng=np.random.default_rng(11)
def noise(n): return rng.standard_normal(n)
def pop(deep,crack,dec,echo=.32,length=.62):
    n=int(length*SR); t=np.arange(n)/SR
    x=np.zeros(n)
    x+=1.3*np.sin(2*np.pi*(deep*t+deep*.9*.022*(1-np.exp(-t/.022))))*np.exp(-t/dec) # the thump falls in pitch
    x+=.7*np.sin(2*np.pi*deep*2.7*t+.4)*np.exp(-t/(dec*.45))
    c=shape(noise(n),[(40,-30),(300,-8),(crack,0),(crack*2.6,-5),(9000,-14),(16000,-40)]); c/=np.std(c)
    x+=.62*c*np.exp(-t/.011)+.20*c*np.exp(-t/.045)
    m=int(.0012*SR); x[:m]*=np.linspace(0,1,m)
    # the street answers
    y=x.copy()
    for d,a in ((.047,.42),(.083,.3),(.131,.24),(.192,.17),(.27,.1)):
        k=int(d*(1+rng.normal(0,.05))*SR)
        r=np.convolve(x,np.exp(-np.arange(60)/(8+90*d))/ (np.exp(-np.arange(60)/(8+90*d)).sum()))[:n]
        if k>=n: continue
        y[k:]+=echo*a/.42*r[:n-k]
    y*=np.minimum(1,(n-np.arange(n))/(.06*SR))
    y=np.tanh(y*1.5); return y/np.max(np.abs(y))*.95
def crackle(deep,crack,k,length=.75):
    n=int(length*SR); y=np.zeros(n); at=0.0
    for i in range(k):
        p=pop(deep*rng.uniform(.85,1.35),crack*rng.uniform(.8,1.3),.014,.18,.2)*rng.uniform(.35,1)*(1-.5*i/k)
        s=int(at*SR); e=min(n,s+len(p)); y[s:e]+=p[:e-s]; at+=rng.uniform(.035,.11)
        if at>length-.12: break
    y=np.tanh(y*1.2); return y/np.max(np.abs(y))*.9
def bov(length=.55):
    n=int(length*SR); t=np.arange(n)/SR
    a=shape(noise(n),[(100,-50),(1200,-16),(3000,0),(6500,-3),(11000,-14),(18000,-40)]); a/=np.std(a)
    y=a*np.minimum(1,t/.012)*np.exp(-t/.13)*(1+.25*np.sin(2*np.pi*31*t)*np.exp(-t/.2)); return y/np.max(np.abs(y))*.8
def spool(n=SR): # turbine: a thin tone in a stream of air, one second without a seam
    t=np.arange(n)/SR; y=np.sin(2*np.pi*2200*t)+.5*np.sin(2*np.pi*2213*t+1)+.25*np.sin(2*np.pi*4400*t)
    a=shape(noise(n),[(100,-60),(1500,-16),(2600,0),(5200,-8),(12000,-30)]); a/=np.std(a); y=y*.5+a*.55; return y/np.max(np.abs(y))*.7
def whine(n=SR): # screw compressor on the belt
    t=np.arange(n)/SR; y=sum(np.sin(2*np.pi*880*k*t+k)*[1,.75,.5,.22,.12][k-1] for k in range(1,6)); y*=1+.22*np.sin(2*np.pi*88*t); return y/np.max(np.abs(y))*.7
parts=[('deep1',pop(68,1300,.075)),('deep2',pop(82,1600,.06)),('deep3',pop(58,1100,.09)),('hard1',pop(120,2400,.04)),('hard2',pop(140,3000,.032)),('hard3',pop(105,2000,.05)),
 ('crack1',crackle(110,2200,7)),('crack2',crackle(90,1700,6)),('crack3',crackle(150,3000,8)),('bov',bov())]
out=[];pos=0;M={}
for name,y in parts+[('spool',spool()),('whine',whine())]:
    pad=int(.1*SR) if name in('spool','whine') else 0
    seg=np.concatenate([y[-pad:],y,y[:pad]]) if pad else y
    M[name]=[round((pos+pad)/SR,4),round(len(y)/SR,4)]; g=np.zeros(int(.09*SR)); out+=[seg,g]; pos+=len(seg)+len(g)
w=np.concatenate(out); save('nyd_pops.wav',w); json.dump(M,open('pops.json','w')); print(M,len(w)/SR)
