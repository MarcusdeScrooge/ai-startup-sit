"""R73: the cash truck and the tactical truck. Textures, badges, plates and lettering are dropped; every surface gets a role.
Game space: studs, Y up, nose to -Z, wheels on y=0, middle of the axles at z=0. python3 build.py SRC_DIR OUT_DIR"""
import sys,os,collections,json,numpy as np
sys.path.insert(0,os.path.join(os.path.dirname(os.path.abspath(__file__)),'..','copter'));sys.path.insert(0,'/home/claude/work')
from build import comps,sample
import importlib.util
from glbv import load,view
import struct
def cat(L):return np.concatenate([a for a,_ in L]),np.concatenate([b for _,b in L])
def cash():
    p,t=load(sys.argv[1]+'/r73_cash.glb');G=collections.defaultdict(list)
    for x in p:
        n,m,T,N=x['name'],x['mat'],x['T'],x['N'];r=None
        if 'Numberplate' in n or 'Badge' in n:continue
        if 'Wheel' in n:
            c=sample(x,t);l=comps(T);ce=(T.reshape(-1,3).min(0)+T.reshape(-1,3).max(0))/2
            corner=('F' if ce[0]<0 else 'R');side=ce[2]
            m=T.mean(1);R_=T.reshape(-1,3);y0=R_[:,1].min();big=m[:,1]<y0+1.02;cx=(m[big][:,0].min()+m[big][:,0].max())/2;off=np.hypot(m[:,0]-np.median(m[:,0]),m[:,1]-(y0+.48))>.56;G['Dark'].append((T[off],N[off]));T,N,c=T[~off],N[~off],c[~off]
            g=c.max(1)>.22;G['W',corner,np.sign(side),'Tire'].append((T[~g],N[~g]));G['W',corner,np.sign(side),'Rim'].append((T[g],N[g]));continue
        if 'Headlights' in n:r='Lamp'
        elif 'Taillights' in n or 'Brakelight' in n:r='Tail'
        elif 'Blinkers' in n:r='Blink'
        elif 'Reverse' in n:r='Lamp'
        elif 'Glass' in n or 'Windshield' in n:r='Glass'
        elif 'Interior' in n or 'Steering' in n or 'Suspension' in n or 'Hood_inner' in n:r='Dark'
        elif 'Bodyma' in m:r='Bumper' if 'bumper' in n else 'Paint'
        elif 'Bottom' in n:
            c=sample(x,t);g=c.max(1)>.42;G['Chrome'].append((T[g],N[g]));G['Dark'].append((T[~g],N[~g]));continue
        else:r='Dark'
        G[r].append((T,N))
    return {k:cat(v) for k,v in G.items()},np.array([[0,0,1],[0,1,0],[1,0,0.]])@np.diag([1,1,1]),3.45
def swat():
    p,t=load(sys.argv[1]+'/r73_swat.glb');x=p[0];T,N=x['T'],x['N'];c=sample(x,t);l=comps(T);G=collections.defaultdict(list);info=[]
    for q in set(l):
        k=l==q;V=T[k].reshape(-1,3);lo,hi=V.min(0),V.max(0);n=k.sum();s=hi-lo;ce=(lo+hi)/2;m=np.median(c[k],0);info.append((int(n),lo.round(1).tolist(),hi.round(1).tolist(),m.round(2).tolist()))
        if hi[1]<5.2 and abs(ce[0])>4 and s[1]>1 and abs(s[1]-s[2])<.6 and lo[1]<2.2:
            g=np.zeros(n,bool) if s[1]>3.6 else np.ones(n,bool);d=np.hypot(T[k].mean(1)[:,1]-ce[1],T[k].mean(1)[:,2]-ce[2]);g=d<1.45
            for a,r in((g,'Rim'),(~g,'Tire')):
                if a.any():G['W','F' if ce[2]>0 else 'R',np.sign(ce[0]),r].append((T[k][a],N[k][a]))
            continue
        if lo[1]>=11.9 and abs(ce[0])<2.8 and -1.2<ce[2]<9 and hi[1]>12.7:continue # the turret: a police truck has a hatch there
        k_=np.where(k)[0];cc=c[k];side=(np.abs(T[k].mean(1)[:,0])>5.2)&(T[k].mean(1)[:,1]<8.9)&(n==834);blue=(cc[:,2]>.5)&(cc.min(1)>.36)&~side;warm=(cc[:,0]>.6)&(cc[:,2]<.35)&~side;red=(cc[:,0]>.35)&(cc[:,1]<.2)&(cc[:,2]<.25);white=(cc.min(1)>.8)&~side
        small=s.max()<3.2
        for a,r in((blue&(~white),'Glass'),(warm,'Blink'),(red,'Tail'),(white&small,'Lamp')):
            if a.any():G[r].append((T[k_[a]],N[k_[a]]))
        z=~(blue&~white)&~warm&~red&~(white&small)
        if z.any():
            dark=cc.max(1)<.16;gun=lo[1]>11.5
            G['Gun' if gun else 'Dark' if np.median(cc[z].max(1))<.2 else 'Paint'].append((T[k_[z]],N[k_[z]]))
    info.sort(reverse=True)
    if '-v' in sys.argv:print(info[:40])
    return {k:cat(v) for k,v in G.items() if v},np.diag([-1.,1,-1]),.82
def finish(G,M,k):
    G={r:(T@M.T*k,N@M.T) for r,(T,N) in G.items()}
    if np.linalg.det(M)<0:G={r:(T[:,::-1],N[:,::-1]) for r,(T,N) in G.items()}
    W={r:v for r,v in G.items() if isinstance(r,tuple)};lo=min(T[:,:,1].min() for r,(T,_) in W.items())
    f=[T.reshape(-1,3) for r,(T,_) in W.items()];zs=[(v[:,2].min()+v[:,2].max())/2 for v in f];z0=(min(zs)+max(zs))/2;xs=np.concatenate([v[:,0] for v in f]);x0=(xs.min()+xs.max())/2
    out={}
    for r,(T,N) in G.items():
        T=T-[x0,lo,z0];name=r
        if isinstance(r,tuple):ce=T.reshape(-1,3).mean(0);name='%s_%s%s'%(r[3],'F' if ce[2]<0 else 'R','L' if ce[0]<0 else 'R')
        out[name]=(T,N) if name not in out else cat([out[name],(T,N)])
    add=lambda r,q:out.__setitem__(r,q if r not in out else cat([out[r],q]))
    for c in('FL','FR','RL','RR'):
        V=out['Rim_'+c][0].reshape(-1,3);m=(V.min(0)+V.max(0))/2;T,N=out['Tire_'+c];q=T.mean(1);far=(np.hypot(q[:,1]-m[1],q[:,2]-m[2])>2.05)|(np.abs(q[:,0]-m[0])>1.5)
        if far.any():add('Dark',(T[far],N[far]));out['Tire_'+c]=(T[~far],N[~far])
    if 'Blink' in out:
        T,N=out['Blink'];b=T.mean(1)[:,2]>4
        if b.any() and (~b).any():add('Tail',(T[b],N[b]));out['Blink']=(T[~b],N[~b])
    return out
COL=dict(Paint=(.25,.28,.3),Bumper=(.1,.1,.11),Dark=(.02,.02,.02),Glass=(.03,.06,.09),Lamp=(.9,.9,.8),Tail=(.6,.02,.02),Blink=(.8,.3,.02),Chrome=(.5,.5,.5),Tire=(.015,.015,.015),Rim=(.35,.35,.36),Gun=(.05,.05,.05))
if __name__=='__main__':
    import cv2
    s=importlib.util.spec_from_file_location('cb',os.path.join(os.path.dirname(os.path.abspath(__file__)),'..','copter','build.py'));cb=importlib.util.module_from_spec(s);s.loader.exec_module(cb)
    rows=[]
    for n,f in (('cash',cash),('swat',swat)):
        G=finish(*f());cb.export(G,'%s/r73_%s.glb'%(sys.argv[2],n));A=np.concatenate([T.reshape(-1,3) for T,_ in G.values()])
        print(n,{r:len(T) for r,(T,_) in G.items()},A.min(0).round(1),A.max(0).round(1),{r:(T.reshape(-1,3).min(0).round(1).tolist(),T.reshape(-1,3).max(0).round(1).tolist()) for r,(T,_) in G.items() if r[:4] in('Tire',)})
        P=[dict(T=T,N=N,U=np.zeros((len(T),3,2)),c=[*COL[r.split('_')[0]],1],tex=-1) for r,(T,N) in G.items()]
        rows.append(np.hstack([view(P,[],y,q,480,300) for y,q in((35,14),(90,0),(215,14),(180,4))]))
    cv2.imwrite(sys.argv[2]+'/trucks.png',np.vstack(rows))
