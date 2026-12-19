import numpy as np,sys,json
sys.path.insert(0,'/home/claude/tools')
from pitch import load
from engine_bank import save,SR
def env(a,win=0.01):
    n=int(win*SR); e=np.sqrt(np.convolve(a*a,np.ones(n)/n,'same')); return e
def hits(a,k=4,min_gap=0.25):
    e=env(a,0.005); d=np.diff(e,prepend=0); idx=[]
    order=np.argsort(-d)
    for i in order:
        if all(abs(i-j)>min_gap*SR for j in idx): idx.append(i)
        if len(idx)>=k: break
    return sorted(idx)
def cut(a,start,dur,pre=0.01,fade=0.08):
    s=max(0,int(start-pre*SR)); y=a[s:s+int(dur*SR)].copy()
    f=int(fade*SR); y[-f:]*=np.linspace(1,0,f); return y
def strongest(a,dur,pre=0.01): 
    i=hits(a,1)[0]; return cut(a,i,dur,pre)
def shift(y,r):  # resample: r<1 lowers pitch and lengthens
    idx=np.arange(0,len(y)-1,r); return np.interp(idx,np.arange(len(y)),y)
def mix(parts,length):
    out=np.zeros(int(length*SR))
    for y,delay,gain in parts:
        s=int(delay*SR); n=min(len(y),len(out)-s)
        if n>0: out[s:s+n]+=y[:n]*gain
    return out
def master(y,drive=1.6):
    y=np.tanh(y*drive)/np.tanh(drive); return y/np.abs(y).max()*0.9
def loopify(y,xf=0.06):
    n=int(xf*SR); w=np.sin(np.linspace(0,np.pi/2,n))**2; y=y.copy(); y[:n]=y[:n]*w+y[-n:]*(1-w); return y[:-n]/np.abs(y).max()*0.85
L={k:load(f'{k}.wav') for k in ['1526','1524','1774','1776','1771','0773','0148','0387','0359','0235','0543','0771','0683','2371','0675','1571','0673','0677','0303']}
n=lambda y:y/np.abs(y).max()
fx={}
fx['crash_heavy']=master(mix([(shift(n(strongest(L['1526'],1.0)),.72),0,1.0),(n(strongest(L['1774'],1.8)),.01,.8),(shift(n(strongest(L['0773'],1.2)),.85),.0,.9),
    (n(strongest(L['0148'],1.6)),.035,.55),(n(strongest(L['0387'],1.4)),.06,.45),(n(cut(L['0359'],int(0.3*SR),1.6)),.22,.25),(n(strongest(L['0235'],1.1)),.4,.3)],2.6))
fx['crash_mid']=master(mix([(shift(n(strongest(L['1524'],.9)),.8),0,1.0),(n(strongest(L['1776'],1.5)),.01,.75),(n(strongest(L['0235'],1.1)),.03,.5),(n(cut(L['0771'],hits(L['0771'],1)[0],1.0)),.05,.3)],1.9),1.4)
fx['crash_light']=master(mix([(n(strongest(L['0543'],.7)),0,1.0),(n(strongest(L['1771'],.9)),.015,.6),(shift(n(strongest(L['1524'],.5)),.9),0,.5)],1.0),1.2)
fx['glass']=master(mix([(n(strongest(L['0148'],1.6)),0,1.0),(n(cut(L['0771'],hits(L['0771'],1)[0],1.6)),.05,.6)],1.7),1.1)
i=hits(L['0683'],1)[0]; fx['scrape_loop']=loopify(L['0683'][i+int(.3*SR):i+int(2.4*SR)])
fx['tires_loop']=loopify(L['2371'][int(1.5*SR):int(3.6*SR)])
pops=[]
for k in ['0675','1571','0673','0677']:
    a=L[k]; e=env(a,0.003); 
    for i in hits(a,6,0.4):
        y=cut(a,i,0.28,0.004,0.06)
        crest=np.abs(y).max()/(np.sqrt((y**2).mean())+1e-9)
        pops.append((crest,k,i,y))
pops.sort(key=lambda p:-p[0])
for j,(c,k,i,y) in enumerate(pops[:4]): fx[f'pop{j+1}']=n(y)*0.9; print('pop',j+1,k,round(i/SR,2),'crest',round(c,1))
order=['crash_heavy','crash_mid','crash_light','glass','scrape_loop','tires_loop','pop1','pop2','pop3','pop4']
bank=[];offs={};t=0.0
gap=np.zeros(int(0.3*SR))
for k in order:
    y=fx[k]; offs[k]=[round(t,4),round(len(y)/SR,4)]; bank+=[y,gap]; t+=len(y)/SR+0.3
save('fx_bank.wav',np.concatenate(bank)); json.dump(offs,open('fx_bank.json','w'),indent=1); print(offs)
# engine bank
E=[];eo={};t=0.0
for k in ['idle','low','mid','high','top']:
    y=load(f'loop_{k}.wav'); eo[k]=[round(t,4),round(len(y)/SR,4)]; E+=[y,np.zeros(int(0.3*SR))]; t+=len(y)/SR+0.3
save('engine_bank.wav',np.concatenate(E)); json.dump(eo,open('engine_bank.json','w'),indent=1); print(eo)
