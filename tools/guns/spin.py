# The barrels of the minigun become a group of their own (S), so that they can turn: python3 spin.py
import numpy as np,cv2,build,forge
out,A=build.make('minigun'); T0=np.concatenate([t for _,t in out])
f=T0[T0[:,:,2].max(1)<-3.6].reshape(-1,3); ax=((f.min(0)+f.max(0))/2)[:2]; r0=np.abs(f[:,:2]-ax).max(); print('axis',ax,'radius',r0)
res=[]
for n,t in out:
    c=forge.comps(t); s=np.zeros(len(t),bool)
    for k in np.unique(c):
        m=c==k; q=t[m].reshape(-1,3); r=np.hypot(q[:,0]-ax[0],q[:,1]-ax[1]).max()
        if q[:,2].min()<-1.75 and r<r0*1.25: s|=m
    print(n,len(t),'turning',s.sum(), 'z', t[s].reshape(-1,3)[:,2].min() if s.any() else 0, t[s].reshape(-1,3)[:,2].max() if s.any() else 0)
    if s.any(): res.append(('S'+n[1:],t[s]))
    if (~s).any(): res.append((n,t[~s]))
build.write('glb/r91_minigun.glb',res+[build.ref()])
T,C=[],[]
for n,t in res: T.append(t); C.append(np.tile([.8,.3,.2] if n[0]=='S' else [.35,.35,.4],(len(t),1)))
cv2.imwrite('/tmp/spin.jpg',cv2.resize(forge.side(np.concatenate(T),np.concatenate(C),None,'spin'),(1000,507)))
