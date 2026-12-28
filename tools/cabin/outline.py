"""Cabin outline of a body: smooth surfaces fitted to its glass and roof, edges of the windscreen and of the side windows."""
import sys; sys.path[:0]=['/home/claude/view_cabin']
import numpy as np, cv2, sect, functools
ST=.03
def smooth(a,n):
    k=np.ones(2*n+1)/(2*n+1); p=np.r_[2*a[0]-a[n:0:-1],a,2*a[-1]-a[-2:-n-2:-1]]; return np.convolve(p,k,'valid')
def fit(A,b,it=8,c=.03):
    w=np.ones(len(b))
    for _ in range(it): x,*_=np.linalg.lstsq(A*w[:,None],b*w,rcond=None); r=A@x-b; w=1/np.sqrt(1+(r/c)**2)**2
    return x
class Outline: pass
@functools.lru_cache(None)
def get(car):
    m=sect.maps(car,ST); xs,ys,zs=m['xs'],m['ys'],m['zs']; O=Outline(); O.info=m['info']; O.car=car
    if car=='rod':   # R82: the roof hangs over its upright pane: the pane alone, seen from above
        import rt; T=[p['v'][p['f']] for p in sect.bodies.load(car) if p['name'].startswith('SG27')]; S=rt.Scene(np.concatenate(T)); X_,Z_=np.meshgrid(xs,zs,indexing='ij'); i_,t_,_=S.trace(np.stack([X_.ravel(),np.full(X_.size,9.),Z_.ravel()],1),np.tile([0,-1.,0],(X_.size,1))); ok_=(i_>=0).reshape(X_.shape); m=dict(m); m['top']=np.where(ok_,(9.-t_).reshape(X_.shape),m['top']); m['tc']=np.where(ok_,ord('G'),m['tc'])
    G=(m['tc']==ord('G')).astype(np.uint8); top=m['top']
    if car=='serafina':   # R82: its side glass touches the windscreen: only the pane itself counts
        import rt; T=[p['v'][p['f']] for p in sect.bodies.load(car) if p['name'].startswith('SG36')]; S=rt.Scene(np.concatenate(T)); X_,Z_=np.meshgrid(xs,zs,indexing='ij'); i_,t_,_=S.trace(np.stack([X_.ravel(),np.full(X_.size,9.),Z_.ravel()],1),np.tile([0,-1.,0],(X_.size,1))); G&=((i_>=0).reshape(X_.shape)&(np.abs((9.-t_).reshape(X_.shape)-top)<.06)).astype(np.uint8)
    if car=='agerra': G=cv2.morphologyEx(G,cv2.MORPH_CLOSE,np.ones((9,1),np.uint8)) # R101: one wiper stands in the middle
    if car=='kyber': X_,Z_=np.meshgrid(xs,zs,indexing='ij'); G&=((Z_>-5.7)&(Z_<-2.85)&(np.abs(X_)<2.0+(-2.85-Z_)*.17)).astype(np.uint8) # one pane from the nose to the roof: the part in front of the driver
    if car in ('bastion','bars'): G=cv2.morphologyEx(G,cv2.MORPH_CLOSE,np.ones((61,1),np.uint8)) # R89: a screen of two panes
    # windscreen: the glass blob crossing x=0 nearest to the front
    c0=np.argmin(np.abs(xs)); n,lab=cv2.connectedComponents(cv2.morphologyEx(G,cv2.MORPH_OPEN,np.ones((3,3),np.uint8)),connectivity=4)
    best=None
    for k in range(1,n):
        q=lab==k
        if q.sum()*ST*ST<(1.2 if car!='rod' else .6): continue
        rows=np.where(q.any(1))[0]
        if xs[rows[0]]<-.9 and xs[rows[-1]]>.9:
            z=zs[np.where(q)[1]].min()
            if best is None or z<best[0]: best=(z,q)
    q=best[1]; X=[];ZL=[];ZH=[]
    # wipers and the mirror foot make holes: per column of x take the outer ends of the longest run, bridging short gaps
    for i in range(len(xs)):
        j=np.where(q[i])[0]
        if len(j)*ST<(.35 if car!='rod' else .1): continue
        cut=np.where(np.diff(j)*ST>.5)[0]; seg=np.split(j,cut+1); s=max(seg,key=len); X.append(xs[i]);ZL.append(zs[s[0]]);ZH.append(zs[s[-1]])
    X,ZL,ZH=map(np.array,(X,ZL,ZH)); hw=min(-X.min(),X.max()); O.ws_hw=hw
    # the lower edge falls back towards the sides; symmetric polynomial in x^2
    ax=np.abs(X); keep=ax<hw*.93
    pl=fit(np.stack([X[keep]**0,X[keep]**2,X[keep]**4],1),ZL[keep]); ph=fit(np.stack([X[keep]**0,X[keep]**2,X[keep]**4],1),ZH[keep])
    O.zlo=lambda x:pl[0]+pl[1]*x**2+pl[2]*x**4; O.zhi=lambda x:ph[0]+ph[1]*x**2+ph[2]*x**4
    # corners of the glass: half width at the lower and at the upper edge
    ext=[]
    for j in range(len(zs)):
        r=np.where(q[:,j])[0]
        if len(r): ext.append((zs[j],(xs[r[-1]]-xs[r[0]])/2))
    ext=np.array(ext); O.ws_ext=ext
    z0,z1=ZL[np.argmin(ax)],ZH[np.argmin(ax)]
    # glass surface y(x,z)
    Zg,Xg=np.meshgrid(zs,xs); s=q; A=lambda x,z:np.stack([x**0,z,z*z,x*x,x*x*z,x**4],-1); pw=fit(A(Xg[s],Zg[s]),top[s]); O.ws=lambda x,z:A(np.asarray(x,float),np.asarray(z,float))@pw
    O.z0,O.z1=float(O.zlo(0)),float(O.zhi(0))
    # side glass
    SG=(m['sc']==ord('G')).astype(np.uint8); side=m['side']; Zs,Ys=np.meshgrid(zs,ys)
    SG=cv2.morphologyEx(cv2.morphologyEx(SG,cv2.MORPH_OPEN,np.ones((3,3),np.uint8)),cv2.MORPH_CLOSE,np.ones((5,5),np.uint8))
    SG[(Zs<O.z0-.2)|(Ys<1.8)]=0
    if car in ('kyber','agerra'): SG[Zs<dict(kyber=-5.,agerra=-1.45)[car]]=0 # R101: the side ends of the windscreen are not windows
    # the windscreen itself is seen from the side as well: glass that is far inside of the body side is not a side window
    n,lab,st,_=cv2.connectedComponentsWithStats(SG,connectivity=4); wins=[]
    for k in range(1,n):
        q2=lab==k; a=q2.sum()*ST*ST
        if a<.12: continue
        sl=np.median(side[q2]); wins.append(dict(mask=q2,area=a,x=sl,z=(Zs[q2].min(),Zs[q2].max()),y=(Ys[q2].min(),Ys[q2].max())))
    O.raw=wins; O.m=m; O.Zs,O.Ys=Zs,Ys
    return O
if __name__=='__main__':
    for car in sect.bodies.BODY:
        O=get(car); print(car,'ws z %.2f..%.2f y %.2f..%.2f hw %.2f'%(O.z0,O.z1,O.ws(0,O.z0),O.ws(0,O.z1),O.ws_hw),'corner zlo(hw) %.2f zhi %.2f'%(O.zlo(O.ws_hw),O.zhi(O.ws_hw)),'H',O.info['height'])
        for w in sorted(O.raw,key=lambda w:-w['area'])[:5]: print('    side a%.2f x%.2f z%.2f..%.2f y%.2f..%.2f'%(w['area'],w['x'],*w['z'],*w['y']))
