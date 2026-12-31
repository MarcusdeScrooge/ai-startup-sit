"""R150: FALKE GT (carvalhoyan, CC BY). The source stands askew with its front wheels turned: straightened here. python3 gt150.py -> clean/falke.glb"""
import sys; sys.path[:0]=['/home/claude/tools','/home/claude/tools/cars']
import numpy as np,prep6,prep88,gltf
G=[]; keep=prep6.write; prep88.prep6.write=lambda path,out,node='car': G.append(out)
J,B,P=gltf.prims(prep88.C150%'amggt'); V=np.concatenate([p['v'][p['f']].reshape(-1,3) for p in P if p['matname']=='Material.001']); w=np.linalg.svd((V-V.mean(0))[::7][:,[0,2]],full_matrices=False)[2][0]
w=w if w[0]<0 else -w                      # the nose looks along -x
z=np.array([w[0],0,w[1]]); x=np.cross([0,1,0],z); R=np.array([x,[0,1,0],z])
g=prep88.geo
@g
def shine(v,f): # rims, the bar of the grille; the maker's stars go
    lo,hi,m=prep88.lots(v,f); d=hi-lo; c=(lo+hi)/2; return np.where((d[:,1]>.9)&(d[:,2]>.9),'M',np.where(d[:,0]>2.2,'C','Z'))
@g
def panes(v,f): lo,hi,m=prep88.lots(v,f); return np.where(lo[:,1]>2.25,'G',np.where(m[:,2]>0,'J','R'))
prep88.CAR['falke']=dict(src=prep88.C150%'amggt',turnall=R.tolist(),rules=[(r'Material\.(035|004|008|020|016|025|022)$',None),(r'Material\.001$','P'),(r'Material\.006$|Material\.018$','K','15161a'),(r'Material\.012$','M','9c1512'),(r'Material\.023$','T'),(r'Material\.028$',shine,'b4b8bd'),(r'Material\.009$','M','3a3d41'),
  (r'Material\.005$','U','0c0d0f'),(r'Material\.032$','K','101114'),(r'Material\.0(19|26|27)$','L',prep88.LMP),(r'Material\.003$','X','6c7076'),(r'Material\.0(21|13)$','X','8c1518'),(r'Material\.014$','R'),(r'Material\.034$','R'),(r'Material\.033$','K','1b1c1f'),(r'Material\.015$','C'),(r'Material\.029$','C'),(r'Material\.010$','A'),(r'Material\.011$','C'),(r'Material$',panes)])
prep88.run('falke'); out=G.pop()
A=np.concatenate([o[2][o[3]].reshape(-1,3) for o in out if o[0]=='P']); mid=np.r_[(A.min(0)+A.max(0))[0]/2,0,(A.min(0)+A.max(0))[2]/2]; out=[(c,h,np.array(v,float)-mid,f,n,k) for c,h,v,f,n,k in out]
for i,(c,h,v,f,n,k) in enumerate(out): # the star and the oval on the nose
    if c!='K': continue
    lo,hi,m=prep88.lots(v,f); d=hi-lo; o=(lo+hi)/2; bad=(np.abs(o[:,0])<.12)&(d[:,0]<1.7)&(o[:,2]>5.2)&(d[:,1]<1.7); print('nose',int(bad.sum()),np.unique(np.c_[lo[bad],hi[bad]].round(2),axis=0).tolist()[:12]) if bad.any() else None; out[i]=(c,h,v,f[~bad],n,k)
T=np.concatenate([o[2][o[3]] for o in out if o[0]=='T']); C=T.mean(1); new=[]
W={}
for s in (-1,1):
    q=T[(C[:,2]>0)&(np.sign(C[:,0])==s)].reshape(-1,3); c=(q.min(0)+q.max(0))/2; n=np.linalg.eigh(np.cov((q-c).T))[1][:,0]; n=n if n[0]>0 else -n; a=np.arctan2(n[2],n[0]); W[s]=(c,a); print('wheel',s,c.round(2),'turned',np.degrees(a).round(1))
for c,h,v,f,n,k in out:
    if c not in 'TM': new.append((c,h,v,f,n,k)); continue
    t=v[f].reshape(-1,3); nn=(n[f].reshape(-1,3) if n is not None else None); m=np.repeat(v[f].mean(1),3,0)
    for s,(o,a) in W.items():
        i=(m[:,2]>0)&(np.sign(m[:,0])==s); ca,sa=np.cos(a),np.sin(a); Q=np.array([[ca,0,sa],[0,1,0],[-sa,0,ca]]); t[i]=(t[i]-o)@Q.T+o
        if nn is not None: nn[i]=nn[i]@Q.T
    new.append((c,h,t,np.arange(len(t)).reshape(-1,3),nn,k))
for s in W:
    q=np.concatenate([o[2] for o in new if o[0]=='T']); q=q[(q[:,2]>0)&(np.sign(q[:,0])==s)]; print('  now',np.ptp(q,axis=0).round(2))
keep(prep88.OUT%'falke',new)
