"""Which outside meshes of the body get into the cabin? For each car and mesh kind: share of the driver's view covered by faces that lie inside the cabin."""
import sys; sys.path[:0]=['/home/claude/view_cabin']
import numpy as np, bodies, shell, rt
from kit3d import unit
for car in bodies.BODY:
    s=shell.get(car); E,*_=shell.eye(s); P=[p for p in bodies.load(car) if p['kind'] not in 'WH' and p['cat'] not in 'INGEU']; T=np.concatenate([p['v'][p['f']] for p in P]); L=np.concatenate([np.full(len(p['f']),i) for i,p in enumerate(P)]); S=rt.Scene(T,np.ones(len(T)))
    y,x=np.meshgrid(np.linspace(-.75,.75,160),np.linspace(-1.9,1.9,400)); d=unit(np.stack([x.ravel(),y.ravel(),-np.ones(x.size)],1)); i,t,_=S.trace(E,d); ok=i>=0; p=E+d*t[:,None]; O=s.O; r={}
    q=np.abs(p[:,0])<O.ws_hw; inn=ok&(p[:,2]>O.zlo(np.clip(p[:,0],-O.ws_hw,O.ws_hw))+.1)&(np.abs(p[:,0])<s.side(p[:,2],np.clip(p[:,1],0,9))-.10); 
    # above the windscreen surface = outside
    inn&=~((p[:,2]<O.z1)&q&(p[:,1]>O.ws(p[:,0],p[:,2])-.03))
    for k,pp in enumerate(P):
        a=(ok&(L[np.maximum(i,0)]==k)); b=(a&inn).sum(); nm=pp['kind']+(pp['name'][1:3] if pp['kind']=='Q' else '')+pp['cat']; r.setdefault(nm,[0,0]); r[nm][0]+=a.sum(); r[nm][1]+=b
    print('%-9s'%car,{k:(round(v[0]/640,1),round(v[1]/640,1)) for k,v in r.items() if v[0]>60})
