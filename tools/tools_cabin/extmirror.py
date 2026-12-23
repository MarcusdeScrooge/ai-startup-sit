"""Reflecting faces of the body's own door mirrors: the outermost part beside the front of the side glass, its side towards the driver."""
import sys; sys.path[:0]=['/home/claude/view_cabin']
import numpy as np, bodies, shell, rt, functools
from kit3d import look, unit
def placed(car):
    """cars whose own mirrors cannot be found or do not fit: a mirror on the door beside the foot of the pillar"""
    s=shell.get(car); E,*_=shell.eye(s); z0=s.wins[0]['z0']; dx,dy,dz,w,h=dict(aervelto=(.62,.20,.55,.50,.26),valor=(.46,.24,.45,.42,.34),serafina=(.62,.26,.62,.50,.28))[car]; out=[]
    for q in (-1,1): c=np.array([q*(float(s.side(np.array(z0+dz),s.belt(np.array(z0+dz))))+dx),float(s.belt(np.array(z0+dz)))+dy,z0+dz]); n=unit(E-c); out.append(('L' if q<0 else 'R',look(c,unit(np.array([n[0]*.45,n[1]*.3,1.]))),w,h,1.))
    return out
@functools.lru_cache(None)
def find(car):
    if car in ('aervelto','valor','serafina'): return placed(car)
    s=shell.get(car); E,*_=shell.eye(s); P=[p for p in bodies.load(car) if p['kind']!='W']; T=np.concatenate([p['v'][p['f']] for p in P]); KP=np.concatenate([np.full(len(p['f']),shell.kept(car,p['name'])) for p in P]);  S=rt.Scene(T); out=[]; z0=s.wins[0]['z0']; bx=float(s.side(np.array(z0+.3),s.belt(np.array(z0+.3)))); by=float(s.belt(np.array(z0+.3)))
    for q in (-1,1):
        g=np.arange(-.05,2.1,.03); h=np.arange(by-.7,by+1.1,.03); X,Y=np.meshgrid(q*(bx+.12+g),h); o=np.stack([X.ravel(),Y.ravel(),np.full(X.size,z0+2.2)],1); i,t,_=S.trace(o,np.tile([0,0,-1.],(X.size,1)),tmax=np.full(X.size,4.2)); ok=i>=0; ok&=(z0+2.2-t)<z0+1.3
        if ok.sum()<30: continue
        own=1-KP[i[ok]].mean(); p=np.stack([o[ok,0],o[ok,1],z0+2.2-t[ok]],1); f=T[i[ok]]; n=unit(np.cross(f[:,1]-f[:,0],f[:,2]-f[:,0])); n*=np.sign(n[:,2:3]+1e-9); zm=np.median(p[:,2]); k=(n[:,2]>.6)&(np.abs(p[:,2]-zm)<.5)
        if k.sum()<20: k=np.abs(p[:,2]-zm)<.5
        p=p[k]; lo,hi=np.percentile(p,4,axis=0),np.percentile(p,96,axis=0); c=(lo+hi)/2; w,hh=(hi-lo)[0]*.86,(hi-lo)[1]*.80; w=min(w,1.15); hh=min(hh,.72)
        if w<.18 or hh<.12: continue
        nrm=unit(unit(E-c)+np.array([0,0.05,1.])*.9); x=p[:,0]; zf=np.percentile(p[(np.abs(p[:,0]-c[0])<w/2)&(np.abs(p[:,1]-c[1])<hh/2)][:,2],97) if len(p) else c[2]; c=np.array([c[0],c[1],zf+.02]); nrm=unit(np.array([nrm[0]*.45,nrm[1]*.3,1.])); out.append(('L' if q<0 else 'R',look(c+nrm*.03,nrm),w,hh,own))
    return out
if __name__=='__main__':
    for car in bodies.BODY: print(car,[(a,F.p.round(2).tolist(),round(w,2),round(h,2)) for a,F,w,h,k in find(car)])
