"""What the driver sees: cabin GLB + the kept outside parts of the body, lit about as the engine does (flat ambient, sun with shadow, point lights).
usage: look.py car[,car] [day|night] [view] [W H] ; view: drive, right, left"""
import sys; sys.path[:0]=['/home/claude/view_cabin','/home/claude/tools','/home/claude/view']
import numpy as np, cv2, json, os, gltf, rt, bodies, shell
from kit3d import hexc, unit
lin=lambda c:np.power(np.clip(c,0,1),2.2)
CARC={'spectra':'C39A45','regent':'1B2130','vantor':'D9DAD6','gelande':'2B2E33','torvane':'1F5A41','sovereign':'B9BEC6','serafina':'C4161C','valor':'F08A12','aervelto':'D8B213','zuffen':'E9E9E6','kaveria':'2A5BC0','ironvale':'5E1226','braunhof':'3C6FB0','rampart':'D8481C','miravo':'9A1B22','kanzo':'C9CDD2'}
KEEP=set('PKCXLJA')
SHEEN={'metal':(.30,1),'gloss':(.07,0),'wood':(.07,0),'carbon':(.09,0),'mirror':(.80,0),'screen':(.05,0),'crystal':(.4,0),'leather':(.012,0),'dark':(.02,0)}
def load(car,steer=0.,drop=()):
    T=[];U=[];N=[];C=[];M=[];TI=[];tex=[]; body=car; q_=None
    if car.startswith('st_'): import donors; q_=donors.table()[car[3:]]; bodies.BODY[car]=donors.FILE[car[3:]]; car=q_['use']; shell.HIDE[body]=q_.get('hide',['OP'])
    j,b,P=gltf.prims('/home/claude/out_cabin/cab_%s.glb'%car); meta=json.load(open('/home/claude/out_cabin/cab_%s.json'%car)); im=[]
    for i in range(len(j['images'])): bv=j['bufferViews'][j['images'][i]['bufferView']]; o=bv.get('byteOffset',0); im.append(cv2.imdecode(np.frombuffer(b[o:o+bv['byteLength']],np.uint8),1)[...,::-1])
    hub=np.array(meta['hub']); ax=np.array(meta['axis'])
    from kit3d import rot
    Rw=rot(ax,-steer*3.17)
    for p in P:
        n=p['names'][-1]
        if n=='REF': continue
        g,mat,pg,hx=n.split('_'); v=p['v']; nn=gltf.acc(j,b,p['p']['attributes']['NORMAL']).astype(float); uv=gltf.acc(j,b,p['p']['attributes']['TEXCOORD_0']).astype(float)
        if g=='W' and steer: v=(v-hub)@Rw.T+hub; nn=nn@Rw.T
        if g in 'LR' and steer:
            a=[a for a in meta['arms'] if a['side']==g][0]; w0,e=np.array(a['wrist']),np.array(a['elbow']); w1=(w0-hub)@Rw.T+hub
            from kit3d import look as lk
            A,B=lk(w0,e-w0),lk(w1,e-w1); q=lambda x:x@A.R@B.R.T; v=(v-w0)@A.R@B.R.T+w1; nn=nn@A.R@B.R.T
        pc=mat=='paint'; T.append(v[p['f']]);N.append(nn[p['f']]);U.append(uv[p['f']]);C.append(np.tile(hexc(CARC.get(car,'B0B0B0') if pc else hx),(len(p['f']),1)));M+=['bodyP' if pc else mat]*len(p['f']);TI.append(np.full(len(p['f']),-1 if pc else int(pg[0])))
    if q_:
        g=lambda v:np.asarray(v)*q_['s']+np.array(q_['o']); T=[g(t) for t in T]; meta['eye']=g(meta['eye']); [f.update(p=g(f['p']),w=f['w']*q_['s'],h=f['h']*q_['s']) for f in meta['faces'].values()]; car=body
    k=len(np.concatenate(T))
    paint=hexc(CARC.get(car,'B0B0B0'))
    for p in bodies.load(car):
        if p['kind']=='W' or not shell.kept(car,p['name']): continue
        t=p['v'][p['f']]; hx=p['name'].split('_')[-1]; col=paint if p['cat']=='P' else (hexc(hx) if len(hx)==6 else np.array([.1,.1,.1])); col=np.array([.06,.065,.07]) if p['cat']=='K' else np.array([.75,.77,.8]) if p['cat']=='C' else col
        if 'NORMAL' in p['p']['attributes']: nn=gltf.acc(p['j'],p['b'],p['p']['attributes']['NORMAL']).astype(float)[p['f']]
        else: nn=np.repeat(unit(np.cross(t[:,1]-t[:,0],t[:,2]-t[:,0]))[:,None],3,1)
        T.append(t);N.append(nn);U.append(np.zeros((len(t),3,2)));C.append(np.tile(col,(len(t),1)));M+=['body'+p['cat']]*len(t);TI.append(np.full(len(t),-1))
    return dict(T=np.concatenate(T),N=np.concatenate(N),U=np.concatenate(U),C=np.concatenate(C),M=np.array(M),TI=np.concatenate(TI),im=im,meta=meta,ncab=k)
def boxes(seed=3):
    g=np.random.default_rng(seed); o=[]
    for s in (-1,1):
        z=60
        while z>-900: w=g.uniform(45,90); d=g.uniform(34,60); h=g.uniform(40,150); o.append((np.array([s*(46+d/2),h/2,z-w/2]),np.array([d,h,w-4])/2)); z-=w
    for x,z in ((-7,-75),(-8,-150),(7,-120),(7.5,-46),(-6.5,-34)): o.append((np.array([x*1.,1.9,z]),np.array([3.2,1.5,7.5])))
    return o
BX=boxes()
def env(o,d,L):
    """sky, street and houses for rays that left the car"""
    n=len(d); t=np.full(n,1e9); col=np.empty((n,3)); k=np.clip(d[:,1]*1.6+.12,0,1)[:,None]; col[:]=L['sky0']+(L['sky1']-L['sky0'])*k; g=d[:,1]<-1e-4; tg=np.where(g,-o[:,1]/np.where(g,d[:,1],-1),1e9)
    p=o+d*np.minimum(tg,3e3)[:,None]; road=np.abs(p[:,0])<30; base=np.where(road[:,None],np.array([.13,.135,.145]),np.array([.36,.35,.33])); ln=road&((np.abs(np.abs(p[:,0])-.35)<.16)|((np.abs(np.abs(p[:,0])-14)<.2)&((p[:,2]/16)%1<.45))); base=np.where(ln[:,None],np.array([.7,.62,.3]),base); fog=np.clip(np.minimum(tg,3e3)/1400,0,1)[:,None]; q=tg<1e8; col[q]=((base*L['ground'])*(1-fog)+L['sky0']*fog)[q]; t[q]=tg[q]
    for i,(c,h) in enumerate(BX):
        inv=1/np.where(np.abs(d)<1e-7,1e-7,d); a=(c-h-o)*inv; b=(c+h-o)*inv; lo=np.minimum(a,b); hi=np.maximum(a,b); t0=lo.max(1); t1=hi.min(1); q=(t0<t1)&(t0>0)&(t0<t)
        if not q.any(): continue
        ax=lo[q].argmax(1); pp=o[q]+d[q]*t0[q][:,None]; r=np.random.default_rng(i)
        if h[1]<3: cc=np.tile(np.array([r.uniform(.05,.6),r.uniform(.05,.4),r.uniform(.05,.5)]),(q.sum(),1))*np.where(pp[:,1:2]>2.2,.3,1); lit=(d[q][:,2]<0)&(np.abs(pp[:,1]-1.9)<.25)&(np.abs(np.abs(pp[:,0]-c[0])-2.4)<.5); cc[lit]=[.9,.05,.04]
        else:
            u=np.where(ax==0,pp[:,2],pp[:,0]); v=pp[:,1]; w=((u/7)%1>.3)&((v/9)%1>.35)&(v>9); base=np.array([[.42,.27,.2],[.5,.47,.42],[.33,.35,.38],[.55,.42,.3]][i%4]); cc=np.where(w[:,None],np.array([.12,.18,.25]) if not L['night'] else np.where((np.sin(np.floor(u/7)*12.9+np.floor(v/9)*78.2+i)*43758%1>.55)[:,None],np.array([1.6,1.1,.55]),.03),base)
        f=np.clip(t0[q]/1500,0,1)[:,None]; sh=np.where(ax==0,.55,.85)[:,None]; wl=(cc>1).any(1)[:,None]; col[q]=(np.where(wl,cc,cc*sh*L['ground']))*(1-f)+L['sky0']*f; t[q]=t0[q]
    return col
DAY=dict(night=False,sun=unit(np.array([-.45,.75,-.5])),sunc=np.array([1.7,1.6,1.4]),amb=np.array([.165,.175,.21]),ground=np.array([1.25,1.2,1.15]),sky1=np.array([.16,.36,.80]),sky0=np.array([.62,.78,.93]),pts=[((0,.10,-1.1),(.80,.90,1.),.62,8.),((0,.42,.35),(1.,.95,.88),.50,8.)])
NIGHT=dict(night=True,sun=unit(np.array([.3,.8,-.3])),sunc=np.array([.02,.025,.04]),amb=np.array([.030,.028,.055]),ground=np.array([.28,.26,.30]),sky1=np.array([.006,.010,.035]),sky0=np.array([.05,.04,.08]),pts=[((0,.05,-1.2),(1.,.80,.58),.20,7.),((0,.42,.35),(1.,.86,.70),.12,7.)])
def tex(im,uv): h,w=im.shape[:2]; return cv2.remap(im,((uv[:,0]*w-.5) % 65536).astype(np.float32).reshape(-1,1),(uv[:,1]*h-.5).astype(np.float32).reshape(-1,1),cv2.INTER_LINEAR,borderMode=cv2.BORDER_REPLICATE).reshape(-1,3)/255. if len(uv)<32000 else np.concatenate([tex(im,uv[i:i+31000]) for i in range(0,len(uv),31000)])
FACE='/home/claude/view_cabin/gui/%s_%s_%s.png'
def view(D,L,eye,yaw,pitch,fov,W,H,ss=2,body=True,car='',faces=True):
    n=D['ncab']; n1=len(D['T']) if body else n; F=[]
    for nm,f in (D['meta'].get('faces') or {}).items():
        q=[np.array(f['p'])+np.array(f['x'])*a*f['w']/2+np.array(f['y'])*b*f['h']/2 for a,b in((-1,-1),(1,-1),(1,1),(-1,1))]; F.append((nm,np.array([[q[0],q[1],q[2]],[q[0],q[2],q[3]]])))
    if not faces: F=[]
    T=np.concatenate([D['T'][:n1]]+[t for _,t in F]); S=rt.Scene(T,np.r_[np.ones(n1),np.ones(2*len(F))]); sun=rt.Scene(D['T'][n:]) if body else None
    w,h=W*ss,H*ss; X,Y=np.meshgrid((np.arange(w)+.5)/w*2-1,1-(np.arange(h)+.5)/h*2); k=np.tan(np.radians(fov/2)); d=np.stack([X*k*W/H,Y*k,-np.ones_like(X)],-1).reshape(-1,3); cp,sp=np.cos(pitch),np.sin(pitch); d=d@np.array([[1,0,0],[0,cp,sp],[0,-sp,cp]]); cy,sy=np.cos(yaw),np.sin(yaw); d=d@np.array([[cy,0,sy],[0,1,0],[-sy,0,cy]]); d=unit(d); o=np.tile(np.asarray(eye,float),(len(d),1)); fimg={}
    for nm,_ in F:
        for tag in (('night' if L['night'] else 'day'),'day'):
            p=FACE%(car,nm,tag)
            if os.path.exists(p): fimg[nm]=cv2.imread(p,cv2.IMREAD_UNCHANGED); break
    def shade(o,d,depth):
        i,t,uv=S.trace(o,d); out=np.empty((len(d),3)); m=i<0
        if m.any(): out[m]=env(o[m],d[m],L)
        q=np.where((i>=0)&(i<n1))[0]
        if len(q):
            ii=i[q]; a=np.c_[1-uv[q].sum(1),uv[q]]; nn=unit((D['N'][ii]*a[...,None]).sum(1)); p=o[q]+d[q]*t[q][:,None]; al=D['C'][ii].copy(); ti=D['TI'][ii]; u=(D['U'][ii]*a[...,None]).sum(1)
            for g in range(len(D['im'])):
                s=ti==g
                if s.any(): al[s]=tex(D['im'][g],u[s])
            mt=D['M'][ii]; isb=np.char.startswith(mt.astype(str),'body'); al=lin(al); li=np.where(isb[:,None],L['amb']*2.2,L['amb'])
            c=np.clip(nn@L['sun'],0,None); 
            if sun is not None:
                s=np.where(c>0)[0]
                if len(s): hh,_,_=sun.trace(p[s]+nn[s]*.03,np.tile(L['sun'],(len(s),1)),any=True); c[s[hh>=0]]=0
            li=li+c[:,None]*L['sunc']
            for (pos,cl,br,rg) in L['pts']:
                v=D['E']+np.array(pos)*[1,1,1]; v=np.array([0,v[1],v[2]])-p; r=np.linalg.norm(v,axis=1); f=np.clip(1-(r/rg)**2,0,1)**2*br*np.clip((nn*v).sum(1)/r*.6+.4,0,1); li=li+np.where(isb,0,f)[:,None]*np.array(cl)
            col=al*li; nd=np.clip(-(nn*d[q]).sum(1),0,1); re=np.full(len(q),.01)
            for k_,(r0,_) in SHEEN.items(): re[mt==k_]=r0
            re[mt=='bodyP']=.13; re[mt=='bodyC']=.4; fr=re+(1-re)*np.minimum(re*2,.35)*(1-nd)**5; lt=np.isin(mt,['light','star']); 
            if L['night']: col[lt]=al[lt]*1.3
            else: col[lt]=al[lt]*.75
            s=np.where((re>.03)&~lt)[0]
            if len(s) and depth<1: rd=d[q[s]]-2*(d[q[s]]*nn[s]).sum(1)[:,None]*nn[s]; rc=shade(p[s]+nn[s]*.01,unit(rd),depth+1); mm=mt[s]; tint=np.where((mm=='metal')[:,None],al[s]**.5,1.); col[s]=col[s]*(1-fr[s])[:,None]+rc*tint*fr[s][:,None]
            out[q]=col
        q=np.where(i>=n1)[0]
        for fi in np.unique((i[q]-n1)//2) if len(q) else ():
            s=q[(i[q]-n1)//2==fi]; nm=F[fi][0]; tri=(i[s]-n1)%2; a=uv[s]; uu=np.where(tri==0,a[:,0]+a[:,1],a[:,0]); vv=np.where(tri==0,a[:,1],a[:,0]+a[:,1]); im=fimg.get(nm)
            p=o[s]+d[s]*t[s][:,None]; back=shade(p+d[s]*.002,d[s],depth) if depth<3 else np.zeros((len(s),3))
            if im is None: out[s]=back if 'mirror' in nm else np.array([.02,.03,.04]); continue
            mx,my=(uu*im.shape[1]-.5).astype(np.float32),((1-vv)*im.shape[0]-.5).astype(np.float32); c=np.concatenate([cv2.remap(im,mx[a_:a_+30000,None],my[a_:a_+30000,None],cv2.INTER_LINEAR,borderMode=cv2.BORDER_REPLICATE).reshape(-1,4) for a_ in range(0,len(mx),30000)])/255.; al=c[:,3:]; out[s]=back*(1-al)+lin(c[:,2::-1])*al
        return out
    im=np.concatenate([shade(o[a:a+400000],d[a:a+400000],0) for a in range(0,len(d),400000)]).reshape(h,w,3); im=np.clip(im*1.12,0,1); im=(np.power(im,1/2.2)*255).astype(np.uint8); return cv2.resize(im,(W,H),interpolation=cv2.INTER_AREA)[...,::-1].copy()
def shot(car,light='day',what='drive',W=960,H=540,ss=2,steer=0.):
    D=load(car,steer); m=D['meta']; E=np.array(m['eye']); D['E']=E; y,p,f={'drive':(0,-3,74),'right':(52,-9,74),'left':(-46,-12,74),'down':(-8,-38,80)}[what]; return view(D,NIGHT if light=='night' else DAY,E,np.radians(y),np.radians(p),f,W,H,ss,car=__import__('donors').USE[car[3:]] if car[:3]=='st_' else car)
if __name__=='__main__':
    a=sys.argv; W,H=(int(a[4]),int(a[5])) if len(a)>5 else (960,540); r=[]
    for car in a[1].split(','):
        for l in (a[2] if len(a)>2 else 'day').split(','):
            for w in (a[3] if len(a)>3 else 'drive').split(','): im=shot(car,l,w,W,H); cv2.putText(im,car,(8,18),0,.5,(255,255,255),1); r.append(im)
    c=1 if len(r)==1 else 2 if len(r)<=6 else 4
    while len(r)%c: r.append(r[0]*0)
    cv2.imwrite('/home/claude/view_cabin/look.png',np.vstack([np.hstack(r[i:i+c]) for i in range(0,len(r),c)]))
