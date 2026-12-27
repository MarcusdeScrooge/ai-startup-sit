"""Smooth curves of the greenhouse for the cabin builder: belt, window tops, window ends, side surface, roof."""
import sys; sys.path[:0]=['/home/claude/view_cabin']
import numpy as np, cv2, outline, functools
from outline import fit, smooth, ST
class Shell: pass
# car: eye behind the windscreen header (z), slope of the sight line over the dash, lateral seat position, distance eye-wheel
EYE=dict(kanzo=(1.05,.235,1.28),ironvale=(1.35,.215,1.33),braunhof=(1.05,.22,1.24),rampart=(1.3,.22,1.38),miravo=(1.05,.215,1.35),zuffen=(1.1,.225,1.24),gelande=(1.85,.235,1.4),sovereign=(1.15,.225,1.4),
 vantor=(1.1,.24,1.42),regent=(1.15,.23,1.36),serafina=(1.1,.215,1.1),valor=(1.05,.21,1.22),torvane=(1.1,.23,1.4),kaveria=(1.1,.22,1.28),aervelto=(1.05,.22,1.3),spectra=(1.0,.215,1.36))
# outside meshes of the body that would stand inside the cabin (kind+category), on top of the general rule of kept()
HIDE=dict(miravo=['SP','OP'],ironvale=['OP'],kaveria=['OP'],serafina=['QHDK'],torvane=['QHDK'],spectra=['QHDK'])
def kept(car,name):
    """does this mesh of the body stay visible in the cockpit view? painted skin, lamps, and the bumper and bonnet panels"""
    k=name[0]; c=name[{'S':1,'Q':3,'O':2,'W':3,'H':1}.get(k,0)]
    if k=='W': return True
    if k=='H' or c in 'INGEU': return False
    if k+(name[1:3] if k=='Q' else '')+c in HIDE.get(car,()): return False
    return c in 'PLJARV' or k=='Q'
def eye(s):
    O=s.O; a,k,ex=EYE[s.car]; ez=O.z1+a; zc=O.zlo(ex); yc=O.ws(ex,zc); roof=s.roof(np.array(ex),np.array(ez))-.18; ey=yc+(k+.022)*(ez-zc); lim=roof-.36; return np.array([-ex,min(ey,lim),ez]),yc,zc,roof
HIDE_STREET={}
def lower(s,xr):
    """R82: the ceiling must lie under the sheet one would see from below, light bars and gutters do not count"""
    import rt,bodies
    P=[p for p in bodies.load(s.car) if p['kind'] not in 'WH' and p['cat'] not in 'INGEUK']; hide=HIDE_STREET.get(s.car,())
    P=[p for p in P if p['kind']+(p['name'][1:3] if p['kind']=='Q' else '')+p['cat'] not in hide]
    if not P: return
    S=rt.Scene(np.concatenate([p['v'][p['f']] for p in P])); O=s.O; y0=float(O.ws(0,O.z1))-.45; z=np.arange(O.z1+.10,O.z1+3.9,.08); x=np.arange(-xr+.15,xr-.14,.08); X,Z=np.meshgrid(x,z)
    i,t,_=S.trace(np.stack([X.ravel(),np.full(X.size,y0),Z.ravel()],1),np.tile([0,1.,0],(X.size,1))); ok=(i>=0)&(t<4); T=np.where(ok,y0+t,9.); old=s.roof(X.ravel(),Z.ravel()); e=(old-.15)-(T-.035); e=e[ok]
    if len(e)>50:
        d=float(np.quantile(e,.985))
        if d>0: r=s.roof; s.roof=lambda x,z:r(x,z)-min(d,.5); s.lowered=d
@functools.lru_cache(None)
def get(car):
    O=outline.get(car); m=O.m; s=Shell(); s.O=O; s.car=car; s.info=O.info; zs,ys,xs=m['zs'],m['ys'],m['xs']; side=m['side']; H=O.info['height']
    # side glass without the windscreen seen through it: the pixel must lie near the outermost glass of its height
    M=np.zeros(side.shape,bool)
    for w in O.raw: M|=w['mask']
    for j in range(len(ys)):
        r=np.where(M[j])[0]
        if len(r)<4: M[j]=False; continue
        ref=np.percentile(side[j,r[zs[r]>O.z0+.4]] if (zs[r]>O.z0+.4).any() else side[j,r],12); M[j,r[side[j,r]>ref+.42]]=False
    # what is on the windscreen's own surface is windscreen
    Zs,Ys=O.Zs,O.Ys; near=np.abs(O.ws(side,Zs)-Ys)<.07; M&=~(near&(Zs<O.z1+.35)&(np.abs(side)<O.ws_hw+.05))
    M=cv2.morphologyEx(M.astype(np.uint8),cv2.MORPH_OPEN,np.ones((3,3),np.uint8))>0
    n,lab,st,_=cv2.connectedComponentsWithStats(M.astype(np.uint8),connectivity=4); W=[]
    for k in range(1,n):
        q=lab==k
        if q.sum()*ST*ST<.25: continue
        jz=np.where(q.any(0))[0]; top=np.array([ys[np.where(q[:,i])[0][-1]] for i in jz]); bot=np.array([ys[np.where(q[:,i])[0][0]] for i in jz]); jy=np.where(q.any(1))[0]; fr=np.array([zs[np.where(q[j])[0][0]] for j in jy]); re=np.array([zs[np.where(q[j])[0][-1]] for j in jy])
        W.append(dict(q=q,z=zs[jz],top=top,bot=bot,y=ys[jy],fr=fr,re=re,z0=zs[jz[0]],z1=zs[jz[-1]],area=q.sum()*ST*ST))
    big=max(W,key=lambda w:w['area']); W=[w for w in W if w['bot'].min()<np.median(big['top'])-.35]
    W.sort(key=lambda w:w['z0']); s.wins=W
    allq=np.zeros_like(M)
    for w in W: allq|=w['q']
    if car=='serafina' and False:   # its door glass was not in the body before R70: the opening itself, found as what one sees through
        q=(np.isin(m['sc'],[0,ord('I'),ord('N')]))&(Ys>2.9)&(Zs>-2.2)&(Zs<1.6); n_,lb=cv2.connectedComponents(q.astype(np.uint8),connectivity=4); q=lb==lb[int(3.6/ST),int((0+6)/ST)]; jz=np.where(q.any(0))[0]; jy=np.where(q.any(1))[0]
        w0=dict(q=q,z=zs[jz],top=np.array([ys[np.where(q[:,i])[0][-1]] for i in jz]),bot=np.array([ys[np.where(q[:,i])[0][0]] for i in jz]),y=ys[jy],fr=np.array([zs[np.where(q[j])[0][0]] for j in jy]),re=np.array([zs[np.where(q[j])[0][-1]] for j in jy]),z0=zs[jz[0]],z1=zs[jz[-1]],area=q.sum()*ST*ST); W=[w0]+[w for w in W if w['z0']>.9]; s.wins=W
    Z,Y,X=Zs[allq],Ys[allq],-side[allq]; ym=np.median(Y); zm=np.median(Z); s.ym,s.zm=ym,zm
    B=lambda z,y:np.stack([np.ones_like(z),z-zm,(z-zm)**2,(z-zm)**3,y-ym,(y-ym)**2,(y-ym)*(z-zm)],-1); k=np.random.default_rng(1).permutation(len(Z))[:6000]; px=fit(B(Z[k],Y[k]),X[k],c=.02)
    zlo_,zhi_=Z.min(),Z.max(); ylo_,yhi_=Y.min(),Y.max()
    s.side=lambda z,y:B(np.clip(np.asarray(z,float),zlo_-.6,zhi_+.3),np.clip(np.asarray(y,float),ylo_-.4,yhi_+.3))@px
    # belt and top as functions of z over all windows
    zz=np.concatenate([w['z'][3:-3] for w in W]); bb=np.concatenate([w['bot'][3:-3] for w in W]); tt=np.concatenate([w['top'][3:-3] for w in W]); g=np.arange(zz.min(),zz.max(),.05)
    pb=fit(np.stack([zz**0,zz,zz**2,zz**3],1),bb,c=.02); bz0,bz1=zz.min(),zz.max(); s.belt=lambda z:np.stack([np.clip(z,bz0,bz1)**i for i in range(4)],-1)@pb
    o=np.argsort(zz); tz,ty=zz[o],tt[o]; gt=np.interp(g,tz,ty); gt=smooth(gt,3); 
    # the door mirror hides the front corner of the glass: carry its rising front line on, down to the belt
    w=W[0]; j=(w['z']>w['z0']+.08)&(w['z']<w['z0']+.70); a,b=np.polyfit(w['z'][j],w['top'][j],1) if j.sum()>5 else (0,0)
    k=(w['z']>w['z0']+.05)&(w['z']<w['z0']+.35); a2,b2=np.polyfit(w['z'][k],w['top'][k],1) if k.sum()>4 else (a,b); a,b=(a2,b2) if a2>a else (a,b); s.rise=a
    if a>.25:
        zz_=np.arange(w['z0']+.10,w['z0']-1.6,-.03); yy_=a*zz_+b; e=np.where(yy_<=s.belt(zz_)+.02)[0]
        if len(e): z0n=zz_[e[0]]; ext=np.arange(z0n,w['z0']+.10,.04); keep=g>w['z0']+.10; g=np.r_[ext,g[keep]]; gt=np.r_[a*ext+b,gt[keep]]; w['z0']=min(float(z0n),w['z0'])
    s.top_z,s.top_y=g,gt; s.top=lambda z:np.interp(z,g,gt)
    # roof
    T=m['top']; Zt,Xt=np.meshgrid(zs,xs); xr=np.abs(s.side(O.z1+1.2,yhi_-.1)); q=(Zt>O.z1+.12)&(Zt<4.6)&(np.abs(Xt)<xr-.25)&(T>yhi_-.75); C=lambda x,z:np.stack([np.ones_like(z),z,z*z,z**3,x*x,x**4,x*x*z],-1); k=np.random.default_rng(2).permutation(q.sum())[:9000]; pr=fit(C(Xt[q][k],Zt[q][k]),T[q][k],c=.03); s.roof=lambda x,z:C(np.asarray(x,float),np.asarray(z,float))@pr
    s.yhi=yhi_
    if car in outline.sect.bodies.STREET or car=='serafina': lower(s,xr)
    # half width of the windscreen glass by z
    e=O.ws_ext; s.wsw=lambda z:np.interp(z,e[:,0],smooth(e[:,1],2)); s.wz0,s.wz1=e[0,0],e[-1,0]
    return s
if __name__=='__main__':
    for car in outline.sect.bodies.BODY:
        s=get(car); O=s.O; E,yc,zc,roof=eye(s); hy=O.ws(E[0],O.zhi(E[0])); print('%-9s eye %.2f %.2f %.2f'%(car,*E),'room %.2f'%(roof-E[1]),'over cowl -%.1f deg, header +%.1f deg'%(np.degrees(np.arctan2(E[1]-yc,E[2]-zc)),np.degrees(np.arctan2(hy-.08-E[1],E[2]-O.zhi(E[0])))),'dash depth %.2f'%(E[2]-1.75-.46-zc),'wins',' '.join('[%.2f..%.2f]'%(w['z0'],w['z1']) for w in s.wins)); continue
        print('%-9s'%car,'H %.2f'%O.info['height'],'cowl z%.2f y%.2f | hdr z%.2f y%.2f'%(O.z0,O.ws(0,O.z0),O.z1,O.ws(0,O.z1)),'| roof(0) %.2f'%s.roof(np.array(0.),np.array(O.z1+1.)),'| wins',' '.join('[%.2f..%.2f y%.2f-%.2f]'%(w['z0'],w['z1'],w['bot'].min(),w['top'].max()) for w in s.wins),'| x belt %.2f top %.2f'%(s.side(np.array(0.3),s.belt(np.array(.3))),s.side(np.array(.3),s.top(.3))))
