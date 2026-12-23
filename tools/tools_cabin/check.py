"""measurements on the real geometry: nothing closer than 0.6 to the eye, the view ahead free, no holes, sizes"""
import sys; sys.path[:0]=['/home/claude/view_cabin']
import numpy as np, look, rt, math, donors
from kit3d import unit
cars=sys.argv[1].split(',') if len(sys.argv)>1 else list(look.bodies.BODY)
for car in cars:
    D=look.load(car); E=np.array(D['meta']['eye']); T=D['T']; n=D['ncab']; g=np.random.default_rng(1); d=unit(g.normal(size=(60000,3))); S=rt.Scene(T,None); i,t,_=S.trace(E,d); near=t[i>=0].min(); who=D['M'][i[t.argmin()]]
    # rows of rays ahead: share free of the cabin between -8 and +8 degrees sideways, -8..+6 up
    X,Y=np.meshgrid(np.linspace(-.35,.35,60),np.linspace(-.13,.12,30)); r=unit(np.stack([X.ravel(),Y.ravel(),-np.ones(X.size)],1)); C=rt.Scene(T,np.r_[np.ones(n),np.ones(len(T)-n)]); k,_,_=C.trace(E,r); free=(k<0).mean()
    # holes: rays into the lower half in front of the driver must meet the cabin first
    X,Y=np.meshgrid(np.linspace(-1.2,1.2,160),np.linspace(-.75,-.36,50)); r=unit(np.stack([X.ravel(),Y.ravel(),-np.ones(X.size)],1)); k,_,_=C.trace(E,r); hole=((k<0)).mean(); poke=((k>=n)&(Y.ravel()<-.42)).mean()
    print('%-11s nearest %.2f (%s) | view ahead free %.0f%% | holes %.2f%% body showing low %.2f%%'%(car,near,who,free*100,hole*100,poke*100))
