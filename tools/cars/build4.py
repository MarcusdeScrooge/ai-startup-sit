"""R55 car build: python3 build4.py name[:lod] ...      (configs: cars4_cfg.py; sources without makers' marks: /home/claude/nb4)
 full-resolution source -> classes (carprep3.prep) -> one winding per sheet, hidden parts out (cmesh.visib)
 -> quadric edge collapse over the whole car at once (cmesh.qem, no cracks) -> round tyres, rims, emblems -> skin2 (joints, doors, atlas)."""
import sys,os,re,json,time,pickle,traceback; sys.path[:0]=['/home/claude/tools']
import numpy as np,carprep3,cars3_cfg,cars2_cfg,cmesh,texbake,normals,proc,skin2,gltf
from scipy.spatial import cKDTree
OUT=os.environ.get('CARS_OUT','/home/claude/cars3')+'/'
CO={'FR':(1,-1),'FL':(-1,-1),'RR':(1,1),'RL':(-1,1)}
WC=dict(P=1.3,G=1.,C=.8,K=.6,X=1.,J=.5,L=.6,R=.6,A=.6,M=1.2,I=.05,H=.2,E=.08,U=.05,T=.5)      # how much each class counts
LIM=dict(P=.014,G=.012,C=.02,K=.03,X=.02,J=.02,L=.015,R=.015,A=.015,M=.02,I=.07,H=.025,E=.08,U=.10,T=.03)   # studs a part may move at most (mean)
MINSIZE=dict(I=.16,E=.2,U=.3,K=.07,C=.05,X=.05,M=.05,L=.05,R=.05)      # loose crumbs smaller than this go
hexof=lambda c:'%02x%02x%02x'%tuple((np.clip(np.asarray(c,float),0,1)*255+.5).astype(int))
CARBON={}
class Soup:
    F=('T','N','UV','MAT','CAT','HEX','NAME')
    def __init__(s,**k): s.__dict__.update(k)
    def take(s,m): return Soup(names=s.names,**{k:getattr(s,k)[m] for k in s.F})
    def __len__(s): return len(s.T)
def cat_soups(L): return Soup(names=L[0].names,**{k:np.concatenate([getattr(x,k) for x in L]) for k in Soup.F})
def collect(name,src,cfg,frame):
    items,meta=carprep3.prep(src,cfg); L=carprep3.LAST; s0,t0=L['s'],L['t']
    if frame: R,s,t=np.array(frame[0]),frame[1],np.array(frame[2]); assert np.allclose(R,L['R'])
    else: s,t=s0,t0
    names=[];T=[];N=[];UV=[];M=[];C=[];H=[];NM=[]
    for it in items:
        cat,v,f,n,col,mn,node,uv,mat=it
        if not len(f): continue
        v=((v+t0)/s0)*s-t; q=v[f]; nn=n[f].copy() if n is not None else np.full(q.shape,np.nan); u=uv[f] if uv is not None else np.full((len(f),3,2),np.nan)
        if cat in 'IH' and cfg.get('rhd'): q=q[:,::-1]*[-1,1,1]; nn=nn[:,::-1]*[-1,1,1]; u=u[:,::-1]
        if cat in 'IH' and cfg.get('swap'): pass
        nm=mn+' | '+node
        if nm not in names: names.append(nm)
        T.append(q);N.append(nn);UV.append(u);M.append(np.full(len(f),mat));C.append(np.full(len(f),cat));H.append(np.full(len(f),hexof(col)));NM.append(np.full(len(f),names.index(nm)))
    S=Soup(names=names,T=np.concatenate(T),N=np.concatenate(N),UV=np.concatenate(UV),MAT=np.concatenate(M),CAT=np.concatenate(C).astype('<U1'),HEX=np.concatenate(H),NAME=np.concatenate(NM)); L.update(s=s,t=t)
    a=np.linalg.norm(np.cross(S.T[:,1]-S.T[:,0],S.T[:,2]-S.T[:,0]),axis=1); S=S.take(a>1e-9)
    if cfg.get('edit'): S=cfg['edit'](S) or S
    if CARBON:      # R57: bonnet and boot lid along their real shut lines get their own meshes (carbon in the workshop)
        P_=S.CAT=='P'; V_,F_=cmesh.weld(S.T[P_],1e-4); l_=np.unique(comps(F_,len(V_)),return_inverse=True)[1]; lo_=np.full((l_.max()+1,3),1e9); hi_=-lo_; np.minimum.at(lo_,l_,S.T[P_].min(1)); np.maximum.at(hi_,l_,S.T[P_].max(1)); idx=np.where(P_)[0]; HX=np.array(S.HEX)
        for rules,hx in ((CARBON.get('hood',()),'c0b0a1'),(CARBON.get('boot',()),'c0b0a2')):
            for q in rules:
                if isinstance(q,str): m_=np.array([bool(re.search(q,n)) for n in S.names])[S.NAME[idx]]
                else: q=np.array(q); m_=((lo_>=q[::2]-.06).all(1)&(hi_<=q[1::2]+.06).all(1))[l_]
                HX[idx[m_]]=hx; print('  carbon',name,hx,int(m_.sum()))
        S.HEX=HX
    if cfg.get('raise'):      # lenses that lie a hair above their plate
        m=np.isin(S.CAT,list(cfg['raise'])); S.T[m]+=fnormal(S.T[m])[:,None]*.012
    return S
def area(T): return np.linalg.norm(np.cross(T[:,1]-T[:,0],T[:,2]-T[:,0]),axis=1)/2
def fnormal(T): n=np.cross(T[:,1]-T[:,0],T[:,2]-T[:,0]); return n/(np.linalg.norm(n,axis=1,keepdims=True)+1e-15)
def flip(S,m):
    for k in ('T','N','UV'): a=getattr(S,k); a[m]=a[m][:,::-1]
def comps(F,nv):
    from scipy.sparse import coo_matrix; from scipy.sparse.csgraph import connected_components
    g=coo_matrix((np.ones(len(F)*2),(np.r_[F[:,0],F[:,1]],np.r_[F[:,1],F[:,2]])),shape=(nv,nv)); _,l=connected_components(g,directed=False); return l[F[:,0]]
def perlab(lab,val,fn=np.add,init=0.): o=np.full(lab.max()+1,init,float); fn.at(o,lab,val); return o
def prepare(S,info,log):
    """duplicates out, one winding per sheet, glass faces outwards, what is seen and from where"""
    V,F=cmesh.weld(S.T); k=np.sort(F,1); k=np.c_[k,S.CAT.view(np.int32).reshape(len(S),-1)[:,0]]
    _,first=np.unique(k,axis=0,return_index=True); m=np.zeros(len(S),bool); m[first]=1; m&=(F[:,0]!=F[:,1])&(F[:,1]!=F[:,2])&(F[:,0]!=F[:,2]); S=S.take(m); F=F[m]
    code=np.unique(S.CAT,return_inverse=True)[1]; F2,patch,n=cmesh.orient(F,code); fl=~(F2==F).all(1)
    # keep the corner order of attributes: a flipped face is stored reversed
    flip(S,fl); a=area(S.T); clear=np.isin(S.CAT,['G','J'])
    fr,bk,fu,bu=cmesh.visib(S.T,clear)
    vote=perlab(patch,np.where(clear,0,fr-bk.astype(float)))
    H=info['height']; c=S.T.mean(1); nn=fnormal(S.T); ctr=np.c_[np.zeros(len(c)),np.full(len(c),H*.45),np.clip(c[:,2],info['front']*.45,info['rear']*.45)]; out=((c-ctr)*nn).sum(1)
    vote=np.where(perlab(patch,clear)>0,perlab(patch,out*a),vote)
    f2=vote[patch]<0; flip(S,f2); fr,bk=np.where(f2,bk,fr),np.where(f2,fr,bk); fu,bu=np.where(f2,bu,fu),np.where(f2,fu,bu); out=np.where(f2,-out,out)
    # glass: only the outer skin of every pane
    pa=perlab(patch,a); pin=perlab(patch,np.where(out<0,a,0)); box=(pin/pa)[patch]>.2; drop=clear&box&(out<0)
    lone=(fr==0)&(bk>=3)&~clear; flip(S,lone); fr,bk=np.where(lone,bk,fr),np.where(lone,fr,bk); fu,bu=np.where(lone,bu,fu),np.where(lone,fu,bu)
    S.fr,S.bk,S.fu,S.bu=fr,bk,fu,bu; 
    # layers right under the skin show only through shut lines: a big triangle seen in less than 3 % of its size counts as hidden
    q=S.T.reshape(-1,3); Rr=np.linalg.norm(q.max(0)-q.min(0))/2*1.01; exp_=a*((1200-2)/(2*Rr))**2*96/4; thin=np.isin(S.CAT,['P','K','X','C','U'])&((fr+bk)<.03*exp_)&(a>.0015)
    seen=((fr+bk)>0)&~thin; low=(fu+bu)==0
    log.append('thin %d'%thin.sum()); log.append('dup/flip %d/%d patches %d hidden %.0f%%'%((~m).sum(),fl.sum()+f2.sum(),n,100*(1-seen.mean())))
    keep=~drop; S2=S.take(keep); S2.seen=seen[keep]|clear[keep]; S2.low=low[keep]&~clear[keep]; return S2
def labels(S,src):
    """triangles that may be merged with one another: same class, material and picture island"""
    lab=np.unique(np.c_[np.unique(S.CAT,return_inverse=True)[1],S.MAT,np.unique(S.HEX,return_inverse=True)[1]],axis=0,return_inverse=True)[1].reshape(-1).astype(np.int64)
    ex=np.zeros(len(S),np.int64); m=src.vary[S.src_id]; ex[m]=src.ISL[S.src_id][m]+1
    return np.unique(np.c_[lab,ex],axis=0,return_inverse=True)[1].reshape(-1).astype(np.int32)
class Src(texbake.Source):
    """texbake.Source from our own triangles"""
    def __init__(s,path,S):
        j,b=gltf.load(path); s.mats={-2:dict(img=None,flat=np.array([.88,.46,.10]),tc=0,name='')}; s.T=S.T.copy(); s.MAT=S.MAT.copy(); s.UV=S.UV.copy(); s.SN=S.N.copy(); s.CAT=S.CAT.copy()
        for m in np.unique(s.MAT): s.material(j,b,int(m)); 
        for md in s.mats.values(): md['flat']=np.minimum(np.asarray(md['flat'],float),.835)      # no blown-out white
        has=np.array([s.mats[m]['img'] is not None for m in s.MAT]); has&=np.isfinite(s.UV).all((1,2)); s.UV[~has]=np.nan
        s.ISL=np.full(len(S),-1); s.vary=np.zeros(len(S),bool); base=0
        for m in np.unique(s.MAT[has]):
            i=np.where(has&(s.MAT==m))[0]; q=np.c_[np.round(s.T[i].reshape(-1,3)*2e4),np.round(s.UV[i].reshape(-1,2)*2e5)].astype(np.int64)
            w=np.unique(q,axis=0,return_inverse=True)[1].reshape(-1,3); l=np.unique(comps(w,w.max()+1),return_inverse=True)[1]; s.ISL[i]=base+l; base+=l.max()+1
            img=s.mats[m]['img']; Hh,W=img.shape[:2]; c=s.UV[i]; g=np.concatenate([c.mean(1)[:,None],c],1); px=img[np.clip((np.mod(g[...,1],1)*Hh).astype(int),0,Hh-1),np.clip((np.mod(g[...,0],1)*W).astype(int),0,W-1)].astype(float).mean(-1)
            n=l.max()+1; sm=np.zeros(n);sq=np.zeros(n);k=np.zeros(n)
            np.add.at(sm,l,px.sum(1));np.add.at(sq,l,(px**2).sum(1));np.add.at(k,l,4.); sd=np.sqrt(np.maximum(sq/k-(sm/k)**2,0)); s.vary[i]=(sd>7)[l]
        n=np.cross(s.T[:,1]-s.T[:,0],s.T[:,2]-s.T[:,0]); s.area=np.linalg.norm(n,axis=1)/2; s.N=n/(2*s.area[:,None]+1e-15)
        c=s.T.mean(1); pts=[c]+[(2*c+s.T[:,k])/3 for k in range(3)]; own=[np.arange(len(c))]*4; e=np.linalg.norm(s.T-np.roll(s.T,1,1),axis=2).max(1)
        for i in np.where(e>.25)[0]:
            ns=int(min(40,np.ceil(e[i]/.18))); ii,jj=np.mgrid[0:ns+1,0:ns+1]; z=ii+jj<=ns; A=ii[z]/ns; B=jj[z]/ns; q=s.T[i,0]*(1-A-B)[:,None]+s.T[i,1]*A[:,None]+s.T[i,2]*B[:,None]; pts.append(q); own.append(np.full(len(q),i))
        s.pts=np.concatenate(pts); s.own=np.concatenate(own); s.tree=cKDTree(s.pts)
        bad=~np.isfinite(s.SN).all((1,2)); 
        if bad.any(): s.SN[bad]=normals.crease(s.T[bad].reshape(-1,3),np.arange(bad.sum()*3).reshape(-1,3))
def simplify(S,src,target,log,scale=1.,wx=None):
    lab=labels(S,src); V,F=cmesh.weld(S.T); a=area(S.T)
    w=np.array([WC.get(c,.5) for c in S.CAT]); w=np.where(S.low,w*.12,w); w=np.where(S.seen,w,w*.15); w=w if wx is None else w*wx
    lm=np.array([LIM.get(c,.03) for c in S.CAT])*scale; lm=np.where(S.low,lm*3,lm); lm=np.where(S.seen,lm,lm*3)
    # crumbs
    l=comps(F,len(V)); lo=np.full((l.max()+1,3),1e9); hi=-lo; np.minimum.at(lo,l,S.T.min(1)); np.maximum.at(hi,l,S.T.max(1)); size=np.linalg.norm(hi-lo,axis=1)[l]
    crumb=size<np.array([MINSIZE.get(c,0) for c in S.CAT])*scale; hid=perlab(l,S.seen.astype(float))[l]==0; near_=dilate(F,S.seen.copy(),3); k=~(crumb|hid)&near_
    n0=len(S); S=S.take_all(k); F=F[k]; lab=lab[k]; w=w[k]; lm=lm[k]
    V2,F2,al=cmesh.qem(V,F,lab,w,lm,target)
    log.append('simplify %d -> %d'%(n0,al.sum())); T=V2[F2]; return S.take_all(al),T[al],F2[al]
def take_all(s,m):
    o=s.take(m)
    for k in ('seen','low','src_id'):
        if hasattr(s,k): setattr(o,k,getattr(s,k)[m])
    return o
Soup.take_all=take_all
def dilate(F,mark,rounds=2):
    nv=F.max()+1
    for _ in range(rounds): p=np.zeros(nv,bool); p[F[mark]]=1; mark=p[F].any(1)
    return mark
def tyre(prof,cx,cy,cz,side,seg=56):
    """round tyre from a profile [(radius, outward x from the wheel's middle)], from the outer bead over the tread to the inner bead"""
    p=np.array(prof,float); a=np.linspace(0,2*np.pi,seg,endpoint=False); n=len(p)
    v=np.stack([np.repeat(cx+side*p[:,1],seg),cy+(p[:,0][:,None]*np.sin(a)).ravel(),cz+(p[:,0][:,None]*np.cos(a)).ravel()],1); f=[]
    for i in range(n-1):
        for k in range(seg): j=(k+1)%seg; f+=[(i*seg+k,i*seg+j,(i+1)*seg+j),(i*seg+k,(i+1)*seg+j,(i+1)*seg+k)]
    f=np.array(f); t=v[f]; c=t.mean(1); nn=np.cross(t[:,1]-t[:,0],t[:,2]-t[:,0]); ref=np.array([cx,cy,cz]); 
    rr=c-ref; rad=np.c_[np.zeros(len(c)),rr[:,1:]]; rad/=np.linalg.norm(rad,axis=1,keepdims=True); mid=ref+rad*(p[:,0].min()*.55+p[:,0].max()*.45)
    if ((c-mid)*nn).sum()<0: f=f[:,::-1]
    return v,f
def tyre_profile(rin,ro,xo,xi,bulge=.05,groove=.028):
    """rin/ro: bead and outer radius, xo/xi: outer and inner side of the rubber seen from the wheel's middle (outward +)"""
    h=ro-rin; w=xo-xi; sh=min(.26*h+.05,.16*w,.17); P=[(rin-.012,xo-.10*h-.05),(rin+.04*h,xo-.045),(rin+.22*h,xo-.01),(rin+.5*h,xo),(rin+.70*h,xo-.012)]
    # shoulder arc
    for t in (0,45,90): P.append((ro-sh+sh*np.sin(np.radians(t))*1.,xo-.022-sh*(1-np.cos(np.radians(t)))-.018*(t/90)))
    x0=P[-1][1]; x1=-(-xi-.022-sh-.018) ; g=.045*w
    for q in (.3,.7):
        m=x0+(x1-x0)*q; P+=[(ro+.004,m+g),(ro-groove,m+g*.6),(ro-groove,m-g*.6),(ro+.004,m-g)]
    for t in (90,45,0): P.append((ro-sh+sh*np.sin(np.radians(t)),xi+.022+sh*(1-np.cos(np.radians(t)))+.018*(t/90)))
    P+=[(rin+.45*h,xi),(rin-.012,xi+.10*h+.05)]
    return P
def smooth(v,f,ang=40):
    """vertices split by smoothing angle: v,f,n"""
    cn=normals.crease(v,f,ang); return normals.rebuild(v,f,None,cn)[0:1]+(normals.rebuild(v,f,None,cn)[1],normals.rebuild(v,f,None,cn)[3])
def build(name,lod=False):
    import cars4_cfg as C4
    t0=time.time(); log=[]; X=C4.CARS[name]; X=dict(X,**X.get('lod',{})) if lod else X; tag='_lod' if lod else ''; base=cars3_cfg.CARS.get(name) or __import__('build_all').CFG2[name]
    cfg=dict(base); 
    if name not in cars3_cfg.CARS: cfg.setdefault('auto_trim',False)
    cfg.setdefault('rot',np.eye(3) if name not in cars3_cfg.CARS else carprep3.FLIP); cfg.update(split_rims=False,drop_under_skin=False); cfg.update(X.get('cfg',{})); inner_cls=cfg['classify']
    def classify(m,nd,p):
        for rx,c_ in X.get('cls',()):
            if re.search(rx,m+' | '+nd): return c_
        return inner_cls(m,nd,p)
    cfg['classify']=classify
    src_file=X.get('src') or f'/home/claude/nb4/{name}.glb'; frames=json.load(open('/home/claude/tools/frames.json'))
    global CARBON; CARBON=X.get('carbon',{}) if not lod else {}
    S=collect(name,src_file,cfg,frames.get(name+tag) or frames.get(name))
    if X.get('rubber'): S=S.take(~((S.CAT!='T')&np.array([bool(re.search(X['rubber'],n)) for n in S.names])[S.NAME]))   # tread blocks and seals of the old tyres
    if lod:      # street bodies: no cabin, no engine
        rx=cfg.get('lod_drop'); m=~np.isin(S.CAT,['I','H','E'])
        if rx: m&=~np.array([bool(re.search(rx,n)) for n in S.names])[S.NAME]
        S=S.take(m)
    if X.get('helm'):       # the car's own steering wheel turns: loose parts that lie wholly inside this box
        V_,F_=cmesh.weld(S.T); l=np.unique(comps(F_,len(V_)),return_inverse=True)[1]; lo=np.full((l.max()+1,3),1e9); hi=-lo; np.minimum.at(lo,l,S.T.min(1)); np.maximum.at(hi,l,S.T.max(1)); bx=np.array(X['helm']); ok=(lo>bx[::2]).all(1)&(hi<bx[1::2]).all(1); S.CAT[ok[l]&~np.isin(S.CAT,['P','G'])]='H'; log.append('helm %d'%(S.CAT=='H').sum())
    # ---- wheels
    oi=f'/home/claude/cars3_v54/{name}{tag}_info.json'; old=json.load(open(oi)) if os.path.exists(oi) else None
    ty=S.T[S.CAT=='T'].reshape(-1,3); cor={}
    if old: ty=ty[(np.abs(np.abs(ty[:,2])-old['axle'])<old['rad']*1.12)&(np.abs(np.abs(ty[:,0])-old['track'])<old['rad']*.75)&(ty[:,1]<old['rad']*2.12)]
    for k,(sx,sz) in CO.items():
        q=ty[(np.sign(ty[:,0])==sx)&(np.sign(ty[:,2])==sz)]; lo,hi=q.min(0),q.max(0); cor[k]=dict(c=(lo+hi)/2,r=(hi[2]-lo[2])/2,x0=lo[0],x1=hi[0])
    rad=np.mean([c['r'] for c in cor.values()])
    Vw,Fw=cmesh.weld(S.T); grp=np.unique(S.CAT,return_inverse=True)[1]; lab=comps(Fw+(grp*len(Vw))[:,None],len(Vw)*(grp.max()+1)); lab=np.unique(lab,return_inverse=True)[1]
    lo=np.full((lab.max()+1,3),1e9); hi=-lo; np.minimum.at(lo,lab,S.T.min(1)); np.maximum.at(hi,lab,S.T.max(1)); wheel=np.full(len(S),'',dtype='<U2')
    for k,c in cor.items():
        # inside a wheel: the whole loose part lies in the wheel's cylinder
        cc=c['c']; far=np.zeros(lab.max()+1); nearr=np.full(lab.max()+1,1e9); np.minimum.at(nearr,lab,np.hypot(S.T[...,1]-cc[1],S.T[...,2]-cc[2]).min(1)); r=np.hypot(S.T[...,1]-cc[1],S.T[...,2]-cc[2]).max(1); np.maximum.at(far,lab,r)
        ins=(far<c['r']*1.04)&(lo[:,0]>min(c['x0'],c['x1'])-.22)&(hi[:,0]<max(c['x0'],c['x1'])+.22); isw=np.isin(S.CAT,['T','M']); 
        near=(np.abs(S.T.mean(1)[:,0]-cc[0])<rad*1.1)&(r<rad*1.15)&(np.sign(S.T.mean(1)[:,2])==np.sign(cc[2]))&(np.sign(S.T.mean(1)[:,0])==np.sign(cc[0]))
        rT=np.percentile(np.hypot(S.T[(S.CAT=='T')&near][...,1]-cc[1],S.T[(S.CAT=='T')&near][...,2]-cc[2]),2); tread=(ins&(nearr>max(c['r']*.78,rT+.02)))[lab]&~np.isin(S.CAT,['P','G']); S.CAT[tread]='T'     # loose tread blocks
        S.CAT[isw&near&(S.CAT=='T')&((far<c['r']*.93)&(nearr<c['r']*.6))[lab]]='M'      # a rim filed under rubber
        wheel[(ins[lab]&~np.isin(S.CAT,['P','G','U','N']))|(isw&near)]=k
    Wh={k:S.take(wheel==k) for k in CO}; loose=(wheel=='')&(S.CAT!='T'); S=S.take(loose); S.CAT[S.CAT=='M']='K'
    # ---- the body
    allp=S.T.reshape(-1,3); info=dict(rad=round(float(rad),3),track=round(float(np.mean([abs(c['c'][0]) for c in cor.values()])),3),axle=round(float(np.mean([abs(c['c'][2]) for c in cor.values()])),3),length=round(float(np.ptp(allp[:,2])),2),width=round(float(np.ptp(allp[:,0])),2),height=round(float(allp[:,1].max()),2),front=round(float(allp[:,2].min()),2),rear=round(float(allp[:,2].max()),2))
    if old: 
        d={k:(old[k],info[k]) for k in ('rad','track','axle','length','width','height','front','rear') if abs(old[k]-info[k])>.06}
        if d: log.append('DIMS CHANGED '+str(d))
    for k,v in X.get('info',{}).items(): info[k]=v
    pz=S.T[np.isin(S.CAT,['P','X'])].reshape(-1,3)[:,2]
    if info['rear']>np.percentile(pz,99.8)+.6: info['rear']=round(float(np.percentile(pz,99.8))+.15,3)
    B=prepare(S,info,log); srcS=Soup(names=S.names,**{k:np.concatenate([getattr(B,k)]+[getattr(w,k) for w in Wh.values()]) for k in Soup.F}); src=Src(src_file,srcS)
    B.src_id=np.arange(len(B)); budget=X.get('tris',30000 if not lod else 16000)
    wx=X['weight'](B) if 'weight' in X else None
    D,T,F=simplify(B,src,budget,log,X.get('scale',1.6 if lod else 1.),wx)
    # sides: opaque sheets that are seen from behind get a back, whole neighbourhoods at a time
    fr,bk,fu,bu=cmesh.visib(T,np.isin(D.CAT,['G','J'])); wr=(D.CAT=='P')&(bk>8)&(bk>12*fr); T[wr]=T[wr][:,::-1]; fr,bk=np.where(wr,bk,fr),np.where(wr,fr,bk); bu=np.where(wr,0,bu); log.append('turned %d'%wr.sum()); V_,F_=cmesh.weld(T,1e-5); both=(bk>2)&~np.isin(D.CAT,['P','G','J'])
    if lod: both&=np.isin(D.CAT,['K','C','X'])
    tw=(D.CAT=='P')&(bk>40)&(bk>.5*fr)&bool(X.get('twosided'))
    both=dilate(F_,both,1)&~np.isin(D.CAT,['P','G','J'])|tw; lost=(fr+bk==0)&~np.isin(D.CAT,['P','G','J']); lost=~dilate(F_,~lost,1)
    merged={}
    def put(cat,hx,t):
        if len(t): merged.setdefault((cat,hx),[]).append(t)
    for c,h in np.unique(np.c_[D.CAT,D.HEX],axis=0):
        m=(D.CAT==c)&(D.HEX==h); put(c,h,T[m&~lost]); put(c,h,T[m&both&~lost][:,::-1])
    # inner side of painted panels, coarser
    m=(D.CAT=='P'); 
    if m.any() and not X.get('noinner'):
        # a body with two skins has its own inside: a second dark copy there would poke through the outer skin
        tp=T[m]; np_=fnormal(tp); c_=np.concatenate([tp.mean(1)]+[(2*tp.mean(1)+tp[:,i])/3 for i in range(3)]+[tp[:,i]*.9+tp.mean(1)*.1 for i in range(3)]); ow=np.tile(np.arange(len(tp)),7); dd,ii=cKDTree(c_).query(tp.mean(1),k=24,distance_upper_bound=.35)
        ok_=ii<len(c_); jj=np.where(ok_,ow[np.minimum(ii,len(c_)-1)],0); dv=c_[np.minimum(ii,len(c_)-1)]-tp.mean(1)[:,None]; dep=-(dv*np_[:,None]).sum(2); two=(ok_&((np_[jj]*np_[:,None]).sum(2)<-.6)&(dep>-.02)&(dep<.3)&(np.linalg.norm(dv+dep[...,None]*np_[:,None],axis=2)<.16)).any(1)
        q=T[np.where(m)[0][(bu[m]<40)&~two]]; v,f=cmesh.weld(q,1e-5); v2,f2,al=cmesh.qem(v,f,np.zeros(len(f)),1.,.03,int(len(f)*.33)); put('N','808080',v2[f2][al][:,::-1])
    out={}
    for i,((c,h),L) in enumerate(sorted(merged.items())):
        t=np.concatenate(L); v,f=cmesh.weld(t,1e-6); ok=(f[:,0]!=f[:,1])&(f[:,1]!=f[:,2])&(f[:,0]!=f[:,2]); out['%s%03d0_%s'%(c,i,h)]=(v,f[ok].astype(int),None,(.5,.5,.5))
    for c,h,t in (X['add'](S,info) if X.get('add') else ()): v,f=cmesh.weld(t,1e-6); out['%s7%02d0_%s'%(c,len(out)%100,h)]=(v,f.astype(int),None,(.5,.5,.5))
    # ---- wheels: rim from the source, tyre rebuilt
    wt=0; budgetW=X.get('wheel',2100 if not lod else 700); plain=set()
    for k,W in Wh.items():
        c=cor[k]; side=CO[k][0]; cc=c['c'].copy(); tyr=W.T[W.CAT=='T']; cat=W.CAT.copy(); W.CAT[:]=np.where(cat=='T','T','M')
        # the wheel stands on the road: centre height = radius
        ro=c['r']; r=np.hypot(tyr[...,1]-cc[1],tyr[...,2]-cc[2]); xo=(tyr[...,0]-cc[0])*side
        if X.get('make'):
            import wheelgen; mk=dict(X['make']); rin=mk.pop('rin')*ro; parts=[(a,b,t+cc) for a,b,t in wheelgen.side(wheelgen.make(rin,float(np.percentile(xo,99.6)),float(np.percentile(xo,.4)),lod=lod,**mk),side)]
        else:
            R=W.take(cat!='T'); rr=np.hypot(R.T[...,1]-cc[1],R.T[...,2]-cc[2]); rx=(R.T[...,0]-cc[0])*side
            outer=rx.max(1)>0; rimr=float(np.percentile(rr[outer],99.7)) if outer.any() else ro*.7
            rin=X.get('bead') and X['bead']*ro or min(max(rimr-.012,ro*.45),ro*.93); R.src_id=None
            fr,bk,fu,bu=cmesh.visib(R.T,np.zeros(len(R),bool),W=560,D=np.array([(side*np.cos(a),np.sin(a)*np.sin(b),np.sin(a)*np.cos(b)) for a in np.radians((0,22,44,64,78)) for b in np.linspace(0,2*np.pi,10,endpoint=False)]))
            vv,ff=cmesh.weld(R.T); ff2,patch,_=cmesh.orient(ff,np.zeros(len(ff))); fl=~(ff2==ff).all(1); flip(R,fl); fr,bk=np.where(fl,bk,fr),np.where(fl,fr,bk)
            vt=perlab(patch,(fr-bk.astype(float)))[patch]<0; flip(R,vt); fr,bk=np.where(vt,bk,fr),np.where(vt,fr,bk)
            R.seen=(fr+bk)>0; R.low=np.zeros(len(R),bool); off=len(B)+sum(len(Wh[q]) for q in list(CO)[:list(CO).index(k)]); R.src_id=off+np.where(cat!='T')[0]
            Dw,Tw,Fq=simplify(R,src,budgetW,[],X.get('wscale',.5 if not lod else 1.6),wx=np.where((perlab(comps(ff,len(vv)),rx.max(1),np.maximum,-9.)>float(np.percentile(rx[rr>rimr*.9],95))-.22)[comps(ff,len(vv))],X.get('rimw',2.),.10)); rb=cmesh.visib(Tw,np.zeros(len(Tw),bool),W=560,D=np.array([(side*np.cos(a),np.sin(a)*np.sin(b),np.sin(a)*np.cos(b)) for a in np.radians((0,30,60,78)) for b in np.linspace(0,2*np.pi,10,endpoint=False)]))[1]
            _,f_=cmesh.weld(Tw,1e-5); bo=dilate(f_,rb>2,1); parts=[]
            if X.get('lip',True):
                q=(rr>rimr*.93)&(rx>0); xl=float(np.percentile(rx[q],98))+.004; sec=[(rimr*.945,xl-.06),(rimr*.957,xl),(rimr*.985,xl+.004),(rimr+.014,xl-.07)]
                lv,lf=tyre(sec,cc[0],cc[1],cc[2],side,52 if not lod else 28); n_=np.cross(lv[lf[:,1]]-lv[lf[:,0]],lv[lf[:,2]]-lv[lf[:,0]]); lf=lf if (n_[:,0]*side).sum()>0 else lf[:,::-1]
                mh=R.HEX[(rr.max(1)>rimr*.85)&(rx.max(1)>xl-.15)&(R.seen)]; hs,ct=np.unique(mh,return_counts=True); hh=X.get('lip_hex') or str(hs[ct.argmax()]); parts.append(('M',hh,lv[lf]))
            for h in np.unique(Dw.HEX): m=Dw.HEX==h; parts.append(('M',h,np.concatenate([Tw[m],Tw[m&bo][:,::-1]])))
        pp={}
        for cat_,h,t in parts: pp.setdefault((cat_,h),[]).append(t)
        for (cat_,h),L_ in pp.items():
            t=np.concatenate(L_)
            if len(t)==0: continue
            v,f=cmesh.weld(t,1e-6); ok=(f[:,0]!=f[:,1])&(f[:,1]!=f[:,2])&(f[:,0]!=f[:,2]); out['W%s%s_%s'%(k,cat_,h)]=(v,f[ok].astype(int),None,(.5,.5,.5)); (plain.add('W%s%s_%s'%(k,cat_,h)) if X.get('make') else None); wt+=ok.sum()
        if rin:
            pr=tyre_profile(rin,ro*(.935 if X.get('lugs') else 1.),float(np.percentile(xo,99.6)),float(np.percentile(xo,.4))); v,f=tyre(pr,cc[0],cc[1],cc[2],side,52 if not lod else 28)
            if X.get('lugs'): import lugs; lv,lf=lugs.make(X['lugs'] if not lod else X['lugs']*2//3,ro,float(np.percentile(xo,99.6)),float(np.percentile(xo,.4)),side); f=np.r_[f,lf+len(v)]; v=np.r_[v,lv+cc] # R150: the blocks of a big tyre
            if X.get('wall'): import lugs; wv,wf=lugs.wall(X['wall'][0]*ro,X['wall'][1]*ro,float(np.percentile(xo,99.6)),side,44 if not lod else 26); out['W%sM_%s'%(k,X['wall'][2])]=(wv+cc,wf,None,(.9,.88,.84)); plain.add('W%sM_%s'%(k,X['wall'][2])); wt+=len(wf) # R150: a white wall
            out['W%sT_15171a'%k]=(v,f,None,(.08,.08,.09)); plain.add('W%sT_15171a'%k); wt+=len(f)
            if X.get('drum',True): # dark well behind the spokes
                xi=float(np.percentile(xo,.4)); a=np.linspace(0,2*np.pi,33)[:-1]; rd=rin*.97; ring=np.c_[np.zeros(32),rd*np.sin(a),rd*np.cos(a)]; o=np.array([cc[0]+side*(xi+.04),cc[1],cc[2]]); v=np.r_[ring+o,[o]]; f=np.array([(32,i,(i+1)%32) for i in range(32)]); n=np.cross(v[f[0,1]]-v[f[0,0]],v[f[0,2]]-v[f[0,0]]); f=f if n[0]*side>0 else f[:,::-1]; v2=np.r_[v,v]; f=np.r_[f,f[:,::-1]+len(v)]; out['W%sK_0c0d0f'%k]=(v2,f,None,(.05,.05,.05)); plain.add('W%sK_0c0d0f'%k); wt+=len(f)
    info.update(cor={k:[round(float(x),4) for x in c['c']]+[round(float(c['r']),4)] for k,c in cor.items()})
    # ---- emblems, lamps, engine bay, floor
    fixed=set()
    if X.get('emblem'):
        import emblem; X=dict(X,emblem=dict(X['emblem'],W={k:np.concatenate([v[f] for n,(v,f,_,_) in out.items() if n.startswith('W'+k+'M')]) for k in CO}))
        for i,(nm,v,f) in enumerate(emblem.place(X['emblem'],np.concatenate([T[np.isin(D.CAT,list('PXKCMN'))]]+[v[f] for n,(v,f,_,_) in out.items() if n[0]=='C' and n[1:3].isdigit()]),info,cor,lod)): out[nm]=(v,f,None,(.5,.5,.5)); plain.add(nm); (fixed.add(nm) if not nm.startswith('W') else None); wt+=len(f) if nm.startswith('W') else 0
    keep={k:v for k,v in out.items() if k in fixed}; rest={k:v for k,v in out.items() if k not in fixed}
    rest=normals.lamps(rest,info,cfg.get('lampbox') or ()); out={**rest,**keep}
    if X.get('lift'): info['lift']=X['lift']
    ba=__import__('build_all'); ex=cfg.get('exhaust_src'); pn,tips=proc.build(info,{k:v for k,v in out.items() if k not in fixed},engine=ba.ENGINE.get(name,'front'),exhaust=False if ex else X.get('tips',ba.TIPS.get(name,True))) if not X.get('noproc') else ({},[])
    if ex:
        tips=[]; pts=S.T[np.array([bool(re.search(ex,n)) for n in S.names])[S.NAME]].reshape(-1,3)
        for q in (-1,1):
            s=pts[np.sign(pts[:,0])==q]
            if len(s): o=s[np.argsort(-np.abs(s[:,0]))[:max(3,len(s)//20)]].mean(0); tips.append([round(float(o[0]),3),round(float(o[1]),3),round(float(o[2]),3),round(q*1.5708,4)])
    out.update(pn); info['exhaust']=tips; info['doors']=X.get('doors') or ba.DOORS.get(name,2)
    o=.1; out['REF']=(np.array([[o,0,0],[-o,0,0],[0,o,0],[0,-o,0],[0,0,o],[0,0,-o]]),np.array([[0,2,4],[2,1,4],[1,3,4],[3,0,4],[2,0,5],[1,2,5],[3,1,5],[0,3,5]]),None,(1,1,1))
    skin2.GRID=(3,3,7) if lod else (5,4,12); skin2.PLAIN=plain
    sk=skin2.build(out,info,f'{OUT}{name}{tag}_v3.glb',door=X.get('door'),fixed=set(pn)|fixed,tex=(src,1024,src.SN)); skin2.GRID=(5,4,12); skin2.PLAIN=set()
    info['v3']=sk; json.dump(info,open(f'{OUT}{name}{tag}_info.json','w'),indent=1)
    print(name+tag,'tris',sk['tris'],'wheels',wt,'meshes',sk['meshes'],'|',' | '.join(log),'| %.0fs'%(time.time()-t0),flush=True)
if __name__=='__main__':
    for a in sys.argv[1:]:
        n,*l=a.split(':')
        try: build(n,bool(l))
        except Exception: traceback.print_exc()
