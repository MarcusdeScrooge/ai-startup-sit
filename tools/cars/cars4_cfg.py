"""R55: what build4 changes per car on top of cars3_cfg/cars2_cfg (full-resolution originals)."""
import numpy as np
G='/home/claude/cand4/glb/'; C='/home/claude/cand/'; D='/home/claude/cand2/'; O='/home/claude/src/'
ORIG=dict(ghostk=G+'ghostk.glb',rr_wraith=C+'rr_wraith.glb',gclass_c=D+'gclass_c.glb',rrs23=G+'rrs23.glb',urusk=G+'urusk.glb',demon=D+'demon.glb',kaveria=G+'kaveria.glb',aervelto=G+'aervelto.glb',
 valore=G+'valore.glb',six6c=G+'six6c.glb',civic=O+'civic.glb',bmw_e46gtr=C+'bmw_e46gtr.glb',porsche911=O+'porsche911.glb',sportcoupe=C+'sportcoupe.glb',ironvale69=C+'ironvale69.glb')
SATIN=(.52,.54,.565)
def drop(S,rx,box=None):
    import re
    m=np.array([bool(re.search(rx,n)) for n in S.names])[S.NAME]
    if box: c=S.T.mean(1); m&=((c>np.array(box[::2]))&(c<np.array(box[1::2]))).all(1)
    return m
def vanes(n,x0,x1,y0,y1,zf,w=.042,d=.075,lean=0.):
    """upright grille bars, mirrored left and right: zf(x,y) = front of the bars"""
    T=[]
    for i in range(n):
        x=x0+(x1-x0)*(i+.5)/n
        sec=[(-w/2,d),(-w/2,.03),(-w*.2,0),(w*.2,0),(w/2,.03),(w/2,d)]
        for a,b in zip(sec,sec[1:]):
            p=[np.array([x+q[0],y,zf(x,y)+q[1]]) for q,y in ((a,y0),(b,y0),(b,y1),(a,y1))]
            T+=[(p[0],p[2],p[1]),(p[0],p[3],p[2])]
    T=np.array(T); n_=np.cross(T[:,1]-T[:,0],T[:,2]-T[:,0]); c=T.mean(1)
    return T if n_[np.argsort(c[:,2])[:n],2].mean()<0 else T[:,::-1]
GR={}
def ghost_edit(S):
    m=drop(S,'ext_chrome',(-1.29,1.24,1.77,2.70,-8.77,-8.2)); lab=m
    # the author turned every bar the same way: one half of the grille looked closed
    import cmesh; V,F=cmesh.weld(S.T[m]); from build4 import comps
    l=comps(F,len(V)); t=S.T[m]; lo=np.full((l.max()+1,3),1e9); hi=-lo; np.minimum.at(lo,l,t.min(1)); np.maximum.at(hi,l,t.max(1)); bar=((hi-lo)[:,0]<.12)&((hi-lo)[:,1]>.5); p=t[bar[l]].reshape(-1,3); bar|=(lo[:,0]>-1.27)&(hi[:,0]<1.25)&(lo[:,1]>1.77)&(hi[:,1]<2.69)
    zs=[(x,y,p[(abs(p[:,0]-x)<.08)&(abs(p[:,1]-y)<.12),2].min()) for x in np.linspace(-1.1,1.1,9) for y in (1.85,2.6)]; zs=np.array(zs)
    A=np.c_[np.ones(len(zs)),zs[:,0]**2,zs[:,1]]; GR['f']=np.linalg.lstsq(A,zs[:,2],rcond=None)[0]; GR['b']=(p[:,0].min(),p[:,0].max(),p[:,1].min(),p[:,1].max()); print('  grille bars',bar.sum(),GR)
    k=np.ones(len(S),bool); k[np.where(m)[0][bar[l]]]=0; k&=~drop(S,'ext_matte',(-.8,.8,1.2,1.78,-8.95,-8.7)); return S.take(k)
def ghost_add(S,info):
    a,b,c=GR['f']; x=max(abs(GR['b'][0]),abs(GR['b'][1])); return [('C','c3c8cc',vanes(21,-x,x,GR['b'][2],GR['b'][3],lambda x,y:a+b*x*x+c*y))]
def gob_edit(S):
    # everything but the glass and the tyres is one picture: the gloss map says where paint is (green), the colour map where lamps are
    import cv2; from build4 import comps,fnormal; import cmesh
    body=np.isin(S.CAT,['K','M']); u=S.UV.mean(1); a=cv2.imread('/home/claude/tools/goblin_col.jpg').astype(float); g=cv2.imread('/home/claude/tools/goblin_gloss.jpg').astype(float); H,W=a.shape[:2]; x=np.clip((u[:,0]%1)*W,0,W-1).astype(int); y=np.clip((u[:,1]%1)*H,0,H-1).astype(int); px=a[y,x]; sg=g[y,x]; k=S.CAT=='K'; c=S.T.mean(1)
    box=lambda x0,x1,y0,y1:(x>=x0)&(x<=x1)&(y>=y0)&(y<=y1)
    plate=body&box(150,236,72,124)&(np.abs(c[:,0])<1)&(c[:,2]>6); print('  plate',S.T[plate].reshape(-1,3).min(0).round(2),S.T[plate].reshape(-1,3).max(0).round(2),plate.sum()); badge=k&(box(186,210,252,268)); print('  badge',badge.sum(),S.T[badge].reshape(-1,3).min(0).round(2) if badge.any() else '')
    S.CAT[k&(sg[:,1]>sg[:,2]*1.5)&(sg[:,1]>60)]='P'; pass
    S.CAT[k&box(612,842,305,334)]='R'; S.CAT[k&box(612,846,334,372)&(px.sum(1)>60)]='A'
    lab=S.CAT; print('  classes',{q:int((S.CAT==q).sum()) for q in np.unique(S.CAT)}); S.MAT[body&~np.isin(S.CAT,['R','A'])&(S.CAT=='P')]=-1
    return S.take(~plate&~badge)
def gob_cls(m,nd,p): return {'car_shadow':None,'clearcoat':None,'car_tire':'T','car_glass':'G'}.get(m,'M' if 'wheel' in nd or 'brake' in nd else 'K')
def civic_edit(S): m=drop(S,'Glass_02_MAT',(-3.2,3.2,2.1,2.3,-3.7,-3.1)); S.CAT[m]='A'; S.HEX[m]='e07a1c'; return S
def iron_edit(S):
    # green is the author's paint, also on sills and the tail panel; chrome and black parts share that picture
    w=S.T.mean(1); q=np.isin(S.CAT,['J','L','R','A','G'])&(np.abs(w[:,0])>2.9)&(w[:,2]<-6.4)&(w[:,1]<2.2); S.CAT[q]='A'; S.MAT[q]=-2; S.HEX[q]='e0751a'; print('  markers',q.sum())
    import carprep,gltf; m=np.array(['MI_IV_Body' in n for n in S.names])[S.NAME]&np.isin(S.CAT,['K','U','X','C']); j,b=gltf.load(ORIG['ironvale69']); mt=int(S.MAT[m][0]); im=carprep.tex_image(j,b,mt); H,W=im.shape[:2]; u=S.UV[m].mean(1)%1
    p=im[(u[:,1]*H).astype(int)%H,(u[:,0]*W).astype(int)%W].astype(float); g=(p[:,1]>p[:,0]*1.4)&(p[:,1]>p[:,2]*1.1); i=np.where(m)[0][g]; S.CAT[i]='P'; print('  green',len(i),m.sum()); return S
def pane(T,y0,y1,z0,z1,side,gap=.25,step=.05):
    """a side window the author left open: a skin stretched over the opening seen from the side"""
    import cmesh; from scipy.ndimage import label,binary_dilation,binary_erosion
    ys=np.arange(y0,y1,step); zs=np.arange(z0,z1,step); X=np.full((len(ys),len(zs)),-9.); t=T*[side,1,1]
    a,b,c=t[:,0],t[:,1],t[:,2]; d=(b[:,2]-c[:,2])*(a[:,1]-c[:,1])+(c[:,1]-b[:,1])*(a[:,2]-c[:,2]); k=(np.abs(d)>1e-9)&(t[...,1].max(1)>y0)&(t[...,2].max(1)>z0)&(t[...,2].min(1)<z1)&(t[...,0].max(1)>1.2); a,b,c,d=a[k],b[k],c[k],d[k]
    for i,(p,q,r,e) in enumerate(zip(a,b,c,d)):
        lo=np.min([p,q,r],0); hi=np.max([p,q,r],0); I=np.where((ys>=lo[1])&(ys<=hi[1]))[0]; J=np.where((zs>=lo[2])&(zs<=hi[2]))[0]
        if not len(I) or not len(J): continue
        Y,Z=np.meshgrid(ys[I],zs[J],indexing='ij'); l1=((q[2]-r[2])*(Y-r[1])+(r[1]-q[1])*(Z-r[2]))/e; l2=((r[2]-p[2])*(Y-r[1])+(p[1]-r[1])*(Z-r[2]))/e; l3=1-l1-l2; m=(l1>=-1e-6)&(l2>=-1e-6)&(l3>=-1e-6); x=l1*p[0]+l2*q[0]+l3*r[0]; s=X[np.ix_(I,J)]; X[np.ix_(I,J)]=np.where(m,np.maximum(s,x),s)
    return ys,zs,X
def sera_add(S,info):
    import cmesh; from scipy.ndimage import label,binary_dilation
    R=[]
    for side in (-1,1):
        m=np.isin(S.CAT,['P','K']); ys,zs,X=pane(S.T[m],2.7,4.45,-2.6,2.6,side); Z,Y=np.meshgrid(zs,ys)
        want=3.0-(Y-3.0)*.62          # roughly where the flank stands
        hole=X<want-.42; l,n=label(hole); sz=np.bincount(l.ravel()); sz[0]=0; g=[i for i in range(1,n+1) if sz[i]>90 and not (l[-1]==i).any()]; h=np.isin(l,g); print('  side window',side,[int(sz[i]) for i in g])
        G_=np.where(h,want,X); rim=binary_dilation(h,iterations=1)
        for _ in range(900): A=(np.roll(G_,1,0)+np.roll(G_,-1,0)+np.roll(G_,1,1)+np.roll(G_,-1,1))/4; G_[h]=A[h]
        T=[]
        for i,j in zip(*np.where(rim[:-1,:-1]&rim[1:,:-1]&rim[:-1,1:]&rim[1:,1:])):
            p=[np.array([side*(G_[a,b]-.015),ys[a],zs[b]]) for a,b in ((i,j),(i,j+1),(i+1,j+1),(i+1,j))]; T+=[(p[0],p[1],p[2]),(p[0],p[2],p[3])]
        T=np.array(T); n=np.cross(T[:,1]-T[:,0],T[:,2]-T[:,0]); f=n[:,0]*side<0; T[f]=T[f][:,::-1]; V,F=cmesh.weld(T); V,F,al=cmesh.qem(V,F,np.zeros(len(F)),1.,.02,220); R.append(('G','0e131a',V[F[al]]))
    return R
CARS=dict(
 ghostk=dict(cfg=dict(rhd=True,edit=ghost_edit),add=ghost_add,badge=dict(num='DD 0777',untex={'^rim_shad':(.27,.28,.295,1),'^brake_shad':(.2,.2,.21,1),'^ext_gloss':(.01,.01,.011,1)},recolor={'ext_chrome':(.80,.82,.84),'secondary_paint':SATIN})),
 rr_wraith=dict(badge=dict(num='DD 1200')),
 gclass_c=dict(badge=dict(num='MZ 6300')), rrs23=dict(cls=[('(?i)tires','T')],badge=dict(num='GR 5000')), urusk=dict(badge=dict(num='LB 0650')), demon=dict(cls=[('^grill1','K'),('^Body_Paint_hood','K'),('^Body_Paint_Sec','X')],badge=dict(num='DF 6262')),
 kaveria=dict(make=dict(rin=.74,n=10,twin=.12,w0=.085,w1=.055,col='8d9196',cal='1d3f8f'),badge=dict(plate=[(1,(0,1.67,2.05,.78),.09)])), aervelto=dict(rubber='Soft_compound|Sidewall'), valore=dict(badge=dict(num='LM 0451')), six6c=dict(wheel=2300,wscale=.7,add=sera_add,cls=[(r'^metal .*Object_98$','C')],badge=dict(boxes=())), civic=dict(twosided=True,cfg=dict(edit=civic_edit),badge=dict(num='HZ 1601')), bmw_e46gtr=dict(wheel=2300,wscale=.6,cls=[('^Material.008 .*TIRE','M')],badge=dict(num='BV 0460')), porsche911=dict(badge=dict(num='PC 3000')), sportcoupe={}, ironvale69=dict(cfg=dict(edit=iron_edit,**{'raise':'RA'})),
)

EM=dict(ghostk=('dd',(0,2.82,.30),(0,3.16,.27),.42),rr_wraith=('dd',(0,3.2,.30),(0,3.6,.25),.42),gclass_c=('merzen',(0,3.19,.54,dict(plane=-7.56)),(-.675,3.97,.5),.36),rrs23=('roven',(0,3.62,.26),(0,3.97,.24),.34),
 urusk=('lamberti',(0,2.88,.34),(0,3.79,.27),.32),demon=('dodson',(0,2.52,.30,dict(ring=1.6)),(0,3.08,.30),.38),kaveria=('kaveria',(0,2.62,.30),(0,2.34,.30),.28),aervelto=('aervelto',(0,2.62,.30),(0,2.68,.30),.30),
 valore=('lamberti',(0,2.4,.32),(0,2.62,.28),None),six6c=('serafina',(0,1.665,.26,dict(plane=-8.10)),(0,2.81,.27,dict(base='disc',plane=7.775,lean=.10)),.30),civic=('honza',(0,2.33,.28),(0,3.2,.28),.28),bmw_e46gtr=('bavaro',(0,2.5,.28),(0,2.88,.27),None),
 porsche911=('porstner',(0,2.27,.28),(0,2.52,.26),.28),sportcoupe=('miravo',(0,2.2,.30),(0,2.62,.30),.28),ironvale69=('ironvale',(0,2.2,.28),(0,2.72,.22),.28))
for k,(m,f,r,cap) in EM.items(): CARS[k]['emblem']=dict(mark=m,front=f,rear=r,caps=cap)
def aer_edit(S):
    m=drop(S,'Closeout_glass'); c=S.T.mean(1); S.CAT[m&(np.abs(c[:,0])<1.85)]='K'; S.HEX[m&(np.abs(c[:,0])<1.85)]='0b0c0f'; r=np.hypot(c[:,1]-1.259,np.abs(c[:,2])-5.091); return S.take(~(drop(S,'Void__gasket')&(r<1.32)&(np.abs(c[:,0])>2.4)))
CARS['aervelto']['cfg']=dict(edit=aer_edit)
CARS['valore']['cfg']=dict(edit=lambda S:S.take(~((S.CAT=='C')&(drop(S,'box00_',(-.88,.88,2.15,2.6,-7.1,-6.15))))&~drop(S,'box(21|03|36|08)_')))
CARS['gclass_c']['badge'].update(plate=[(-1,(0,2.0,2.4,.95),.07),(1,(0,1.9,2.33,.95))])

ORIG['goblin12']=G+'goblin12.glb'
import cars3_cfg
cars3_cfg.CARS['goblin12']=dict(length=17.2,rot=np.eye(3),classify=gob_cls,waist=2.4,auto_trim=False)
CARS['goblin12']=dict(cfg=dict(edit=gob_edit),emblem=dict(mark='arivelle',front=(0,2.2,.30),rear=(0,2.8,.30),caps=.30),badge=dict(num='ARV 0012',plate=[(1,(0,1.60,2.06,.78))]),doors=2)
for n,h in dict(ghostk=(-2.25,-.7,2.55,3.97,-1.37,-.74),rrs23=(-2.32,-1.05,3.6,4.8,-1.2,-.4),aervelto=(-2.1,-.58,2.1,3.2,-.95,-.4),valore=(-1.75,-.45,1.7,2.66,-2.1,-1.5),civic=(-1.85,-.5,2.35,3.58,-1.66,-.88)).items(): CARS[n]['helm']=h
# real brand names and marks in small print
import cv2, debadge_cfg
from debadge import fill
def _blur(x0,y0,x1,y1):
    def fn(a): a[y0:y1,x0:x1]=cv2.GaussianBlur(a[y0:y1,x0:x1],(0,0),6); return a
    return fn
CARS['kaveria']['badge']['images']={10:fill((72,188,184,208,(26,26,26)),(84,227,132,251,(22,16,190)))}
_b=dict(debadge_cfg.SPEC['bmw_e46gtr']['images']); _f=_b[2]; _b[2]=lambda a:_blur(735,278,880,330)(_f(a)); CARS['bmw_e46gtr']['badge']['images']=_b
CARS['goblin12']['badge']['images']={3:fill((42,72,68,103,(60,60,60)))}

# street bodies whose wheels were torn (R55, job B); everything else on the street keeps its old kit
N='/home/claude/nb/'
STEEL=dict(rin=.62,n=8,w0=.16,w1=.20,dish=.05,concave=.12,col='c9ccd0',cal=None)
CARS['lightbody85']=dict(src=N+'lightbody85_lod.glb',tris=22000)
CARS['lct95']=dict(src=N+'lct95_lod.glb',tris=14000)
CARS['rod33']=dict(src=N+'rod33_full.glb',tris=20000,wheel=1500)
CARS['zhiga07']=dict(src=N+'zhiga07_full.glb' if __import__('os').path.exists(N+'zhiga07_full.glb') else C+'zhiga07.glb',tris=26000,make=dict(STEEL,rin=.60))
CARS['eurovan']=dict(src=N+'eurovan_lod.glb',tris=20000,make=STEEL)
CARS['gclass_c']['lod']=dict(tris=22000,wheel=1300)
ORIG['sprinter']=C+'sprinter.glb'
CARS['sprinter']=dict(cls=[('^Vitre','G'),('^Autre','K'),('^Interrieur','I'),('^Chassis','K')],tris=24000,make=STEEL,badge=dict(num='MZ 3500'),emblem=dict(mark='merzen',front=(0,2.8,.5,dict(ring=1.3)),rear=(0,4.25,.4),caps=None))

# R57: executive cars (tools/prep6.py cleans the sources; all made to the same plan)
def _keep(m,node,p): return m[4] if m.startswith('NYD_') else 'X'
for n,L in dict(maywald=18.3,hai=17.9,sonder=18.6,kaban=18.2,suprema=15.8).items():
    ORIG[n]='/home/claude/new6/clean/%s.glb'%n; cars3_cfg.CARS[n]=dict(length=L,classify=_keep,auto_trim=False,waist=2.9)
CARS['maywald']=dict(doors=4,tris=36000,wheel=2600,emblem=dict(mark='merzen',front=(0,3.86,.42),rear=(0,4.02,.46),caps=.36),badge=dict(num='MZ 6000',plate=[(-1,(0,1.36,1.80,.95),.07),(1,(0,2.75,3.19,.95))]))
CARS['hai']=dict(doors=4,tris=36000,wheel=2600,emblem=dict(mark='merzen',front=(0,2.13,.95,dict(plane=-8.42)),rear=(0,3.36,.42),caps=.34),badge=dict(num='MZ 0063',plate=[(-1,(0,1.22,1.66,.95),.07),(1,(0,2.0,2.44,.95))]))
CARS['sonder']=dict(doors=4,tris=36000,wheel=2600,emblem=dict(mark='merzen',front=(0,3.12,.36),rear=(0,3.40,.34),caps=.34),badge=dict(num='MZ 0065',plate=[(1,(0,2.72,3.16,.95))]))
CARS['kaban']=dict(doors=4,tris=34000,wheel=2300,emblem=dict(mark='merzen',front=(0,3.10,.34),rear=(0,3.62,.38),caps=.34),badge=dict(num='MZ 0600',plate=[(-1,(0,1.42,1.86,.95),.07),(1,(0,2.62,3.06,.95))]))
CARS['suprema']=dict(cfg=dict(rhd=True),make=dict(rin=.735,n=5,twin=.26,w0=.11,w1=.08,col='2a2d32',cal='a01412'),tris=36000,wheel=2600,doors=2,emblem=dict(mark='toyama',front=(0,2.44,.36),rear=(0,3.02,.40),caps=.32),badge=dict(num='TY 0030',plate=[(1,(0,2.18,2.62,.95))]))

# R57: panels that can be made of carbon: a part of the source by name, or loose sheets inside a box (x0,x1,y0,y1,z0,z1)
_B=lambda w,y0,y1,z0,z1:(-w/2,w/2,y0,y1,z0,z1)
for n,q in dict(maywald=dict(hood=['gls_hood'],boot=['gls_tailgate']),hai=dict(hood=['p084_'],boot=['p023_','p033_']),sonder=dict(hood=['sw222_hood'],boot=['sw222_trunk']),
  suprema=dict(hood=[_B(6.6,2.1,3.3,-7.2,-1.5)],boot=[_B(4.4,2.6,3.5,5.6,7.7)]),gclass_c=dict(hood=['AMG_hood']),rrs23=dict(hood=[_B(6.7,3.5,4.5,-8.0,-2.5)],boot=[_B(5.6,2.7,4.6,7.8,9.0)]),
  urusk=dict(hood=[_B(6.0,2.9,4.1,-8.4,-3.4)],boot=[_B(4.8,2.4,4.4,6.9,8.6)]),kaveria=dict(hood=['Bonnet']),civic=dict(hood=[_B(5.3,2.0,3.2,-7.4,-3.1)]),sportcoupe=dict(hood=['hood_car-body'],boot=['trunk_car-body'])).items(): CARS[n]['carbon']=q

# R88: old cheap cars (prep88.py cleans the sources). length in studs = 3.57 per metre
OLD='/home/claude/work/cars88/clean/%s.glb'
ALLOY=dict(rin=.66,n=8,w0=.15,w1=.13,dish=.05,concave=.10,col='b9bdc3',cal=None)
for n,L,w in (('w124',16.9,2.75),('w126',17.8,2.7),('v240',17.3,2.8),('taxi',17.0,2.75),('golf',14.6,2.75),('e46',16.2,2.7),('e34',17.0,2.7),('e30',15.6,2.7)):
    cars3_cfg.CARS[n]=dict(length=L,classify=_keep,auto_trim=False,waist=w); CARS[n]=dict(src=OLD%n,tris=26000,wheel=1700)
CARS['w124'].update(doors=2,make=dict(rin=.68,n=5,w0=.20,w1=.26,dish=.04,concave=.10,col='b4b9bf',cal=None),emblem=dict(mark='merzen',front=(0,2.35,.50),rear=(0,2.75,.34),caps=.30),badge=dict(num='MZ 0300'))
CARS['w126'].update(doors=2,emblem=dict(mark='merzen',front=(0,2.62,.56),rear=(0,2.75,.30),caps=.30))
CARS['v240'].update(doors=4,emblem=dict(mark='nordvall',front=(0,2.3,.46),rear=(0,3.05,.26),caps=.28))
CARS['taxi'].update(doors=4,emblem=dict(mark='merzen',front=(0,3.0,.26),rear=(0,3.0,.32),caps=None))
for n in ('w124','w126','v240','taxi','golf','e46','e34','e30'): CARS[n]['tips']='hidden'
CARS['w124'].update(exhaust_src=r'Exhaust')
CARS['golf'].update(doors=2,make=dict(STEEL,rin=.64),emblem=dict(mark='volken',front=(0,2.1,.46),rear=(0,2.6,.34),caps=.30))
CARS['e34'].update(doors=4,make=dict(rin=.70,n=10,w0=.10,w1=.09,dish=.05,concave=.12,col='a7abb1',cal=None),exhaust_src=None,emblem=dict(mark='bavaro',front=(-.04,2.65,.26,dict(z=-7.49)),rear=(-.04,3.145,.27),caps=.28))
CARS['e46'].update(doors=4,emblem=dict(mark='bavaro',front=(0,2.66,.24,dict(z=-6.975)),rear=(0,3.44,.23),caps=.28))
CARS['e30'].update(doors=2,emblem=dict(mark='bavaro',front=(0,2.75,.23,dict(z=-6.865)),rear=(0,2.985,.22),caps=.26))
CARS['w126']['emblem'].update(front=(0,2.62,.78,dict(plane=-7.92,base=True)))
for n in ('w124','w126','v240','taxi','golf','e46','e34','e30'): CARS[n]['lod']=dict(tris=9500,wheel=560)
# R89: the armoured car
cars3_cfg.CARS['bastion']=dict(length=20.4,classify=_keep,auto_trim=False,waist=5.4); CARS['bastion']=dict(src=OLD%'bastion',tris=26000,wheel=1700,doors=4,tips='hidden',lod=dict(tris=11000,wheel=700))
for n,L,w in (('btr',22.9,5.6),('btrt',22.9*24.4/22.9,5.6)):
    cars3_cfg.CARS[n]=dict(length=L,classify=_keep,auto_trim=False,waist=w); CARS[n]=dict(src=OLD%n,tris=16000,wheel=900,tips='hidden',noproc=True,doors=2,lod=dict(tris=8000,wheel=400))
# R91: the hypercar and the ramp
for n,L,w in (('bolide',17.0,2.5),('ramp',16.4,2.2)):
    cars3_cfg.CARS[n]=dict(length=L,classify=_keep,auto_trim=False,waist=w); CARS[n]=dict(src=OLD%n,tris=30000 if n=='bolide' else 20000,wheel=1700,doors=2,tips='hidden',lod=dict(tris=11000,wheel=700))
CARS['ramp']['noproc']=True
# R101: seven cars of different classes (prep88.py cleans the sources)
for n,L,w,dr,tr in (('haul85',17.4,4.0,2,28000),('carib',19.0,2.75,2,32000),('skyr',16.4,2.75,2,32000),('flugel',16.1,2.7,2,32000),('bars',19.6,5.2,4,28000),('kyber',21.0,3.8,4,26000),('agerra',16.2,2.6,2,34000)):
    cars3_cfg.CARS[n]=dict(length=L,classify=_keep,auto_trim=False,waist=w); CARS[n]=dict(src=OLD%n,tris=tr,wheel=1900,doors=dr,tips='hidden',lod=dict(tris=11000,wheel=640))
CARS['flugel'].update(emblem=dict(mark='merzen',front=(0,1.57,.76),rear=(0,2.45,.28),caps=.80),exhaust_src=r'Material\.007')
CARS['skyr']['exhaust_src']=None
cars3_cfg.CARS['caribtop']=dict(cars3_cfg.CARS['carib']); CARS['caribtop']=dict(CARS['carib'],src=OLD%'caribtop',tris=20000)
cars3_cfg.CARS['agerralod']=dict(cars3_cfg.CARS['agerra']); CARS['agerralod']=dict(CARS['agerra'],src=OLD%'agerralod')
CARS['haul85']['lift']=1.0; CARS['bars']['lift']=.7; CARS['kyber']['lift']=.3
# R150: six cars more. length in studs = 3.57 per metre
for n,L,w,dr,tr in (('spirit',15.3,2.6,2,32000),('impera',19.0,2.75,2,34000),('wagon71',16.2,4.0,4,26000),('pico',11.9,2.75,2,26000),('falke',16.3,2.6,2,42000),('titan',18.6,7.0,2,34000)):
    cars3_cfg.CARS[n]=dict(length=L,classify=_keep,auto_trim=False,waist=w); CARS[n]=dict(src=OLD%n,tris=tr,wheel=1900,doors=dr,tips='hidden',lod=dict(tris=11000,wheel=640))
CARS['impera'].update(lod=dict(tris=6500,wheel=560,scale=3.4),make=dict(rin=.665,n=30,w0=.030,w1=.022,dish=.05,concave=.16,hub=.20,col='d4b05a',dark='6b5626',cal=None),wall=(.70,.86,'ece8dc'))
CARS['titan'].update(lift=3.4,lugs=17,make=dict(rin=.47,n=8,w0=.42,w1=.50,dish=.10,concave=.32,hub=.42,col='c4c8cd',dark='3c3f44',cal=None))
CARS['wagon71'].update(door=dict(z0=-6.5,z1=-2.78,ybot=2.7),noproc=True,emblem=dict(mark='volken',front=(0,3.05,.95),caps=.30)); CARS['titan'].update(noproc=True,info=dict(width=10.3),door=dict(z0=-3.05,z1=.45,ybot=4.95,xin=2.1)); CARS['falke'].update(weight=lambda B:np.where(B.CAT=='P',4.,np.where(B.CAT=='K',.5,1.)),emblem=dict(mark='merzen',front=(0,1.62,.92),rear=(0,2.95,.34),caps=.32))
CARS['pico'].update(noproc=True,make=dict(STEEL,rin=.66))
# R161: four dear cars (cars161.py)
for n,L,w,tr in (('roadster',16.4,2.6,40000),('nevara',16.9,2.6,34000),('rivolto',17.3,2.55,42000),('uno',16.5,2.55,34000)):
    cars3_cfg.CARS[n]=dict(length=L,classify=_keep,auto_trim=False,waist=w); CARS[n]=dict(src=OLD%n,tris=tr,wheel=1900,doors=2,tips='hidden',lod=dict(tris=11000,wheel=640))
# R177: a wedge with a great wing and a big SUV (cars177.py)
for n,L,w,dr,tr in (('tempesta',17.6,2.55,2,40000),('kohinoor',19.0,3.9,4,38000)):
    cars3_cfg.CARS[n]=dict(length=L,classify=_keep,auto_trim=False,waist=w); CARS[n]=dict(src=OLD%n,tris=tr,wheel=1900,doors=dr,tips='hidden',lod=dict(tris=11000,wheel=640))
CARS['tempesta']['noproc']=True; CARS['kohinoor'].update(noproc=True,make=dict(rin=.73,n=11,w0=.15,w1=.13,dish=.04,concave=.06,hub=.24,col='c6cace',dark='2b2d31',cal=None))
CARS['nevara']['noproc']=True # no engine shows through the slots of its bonnet
CARS['roadster'].update(noproc=True,make=dict(rin=.70,n=10,w0=.13,w1=.09,dish=.05,concave=.13,col='2b2d31',cal=None))
