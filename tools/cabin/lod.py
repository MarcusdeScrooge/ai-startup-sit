"""R82: what one sees of a car's inside from the street. The same cabin as from behind the wheel, with few faces and one small picture:
seats, dash, console, floor, ceiling in one skinned piece (SI), the steering wheel (HI, turned by the game), an inner panel for either front door (OLI, ORI).
usage: lod.py car[,car]|all   -> /home/claude/out_lod/<car>.npz + a picture"""
import sys; sys.path[:0]=['/home/claude/view_cabin']
import os,json,math,numpy as np,cv2,time
import kit3d as k3,cabgen,shell,bodies,rt,street
from cabgen import V,Frame,lerp,smooth01
from kit3d import unit
OUT='/home/claude/out_lod/'; os.makedirs(OUT,exist_ok=True)
def thin(P,tol):
    """leave out rows and columns of a patch which stand on the straight line between their neighbours"""
    P=np.asarray(P,float)
    for ax in (0,1):
        while P.shape[ax]>2:
            Q=np.moveaxis(P,ax,0); n=len(Q); s=np.r_[0,np.cumsum(np.linalg.norm(np.diff(Q,axis=0),axis=2).mean(1)+1e-9)]; best=None
            for i in range(1,n-1):
                t=(s[i]-s[i-1])/(s[i+1]-s[i-1]); e=np.linalg.norm(Q[i]-(Q[i-1]*(1-t)+Q[i+1]*t),axis=1).max()
                if best is None or e<best[0]: best=(e,i)
            if best[0]>tol: break
            P=np.delete(P,best[1],ax)
    return P
STEPS=('colors','shellwork','dash','cluster','centre','console','doors','wheel','hands','seats','overhead','floorwork')
class Full(cabgen.Cabin):
    def build(c):
        c.rear=False
        for f in STEPS+tuple(c.S.get('extra',())):
            a=len(c.K.P); getattr(c,f)()
            for i,p in enumerate(c.K.P[a:]): p['src']=f; p['nr']=i
        return c
def room(car,c):
    """how far the inside goes on behind the driver: to the back window or to the wall behind the seats"""
    P=[p for p in bodies.load(car) if p['kind'] not in 'WH' and p['cat'] in 'PG' and p['kind']!='O']; S=rt.Scene(np.concatenate([p['v'][p['f']] for p in P])); r=[]
    for x in (-1.2,-.6,.6,1.2):
        for y in (c.ey-.35,c.ey-.8,c.ey-1.3): r.append((x,y,c.ez+.9))
    i,t,_=S.trace(np.array(r),np.tile([0,0,1.],(len(r),1))); z=np.where(i>=0,c.ez+.9+t,99); return float(np.median(z)),float(np.min(z[[2,5,8,11]]))
def scene_of(c,size,group):
    T,U,G=[],[],[]
    for p in c.K.P:
        if (p['group']=='W')!=(group=='W') or p['group'] not in ('C','W'): continue
        v,f,n,uv=k3.finish(p,size); T.append(v[f]); U.append(uv[f]); G.append(np.full(len(f),p['page']))
    T,U,G=map(np.concatenate,(T,U,G)); return rt.Scene(T),T,U,G
def lookup(sc,pages,P,N,h=.17,back=.07):
    """colour of the full cabin where a face of the simple one lies"""
    S,T,U,G=sc; o=P+N*h; i,t,b=S.trace(o,-N,np.full(len(P),h+back,np.float32)); ok=i>=0; col=np.zeros((len(P),3)); k=i[ok]; b=b[ok]; q=U[k,0]*(1-b[:,:1]-b[:,1:])+U[k,1]*b[:,:1]+U[k,2]*b[:,1:]
    for pg,im in pages.items():
        m=G[k]==pg
        if m.any():
            s=im.shape[0]; X_,Y_=((q[m,k]*s-.5).astype(np.float32) for k in (0,1)); c=np.concatenate([cv2.remap(im.astype(np.float32),X_[a_:a_+30000].reshape(1,-1),Y_[a_:a_+30000].reshape(1,-1),cv2.INTER_LINEAR,borderMode=cv2.BORDER_REPLICATE)[0] for a_ in range(0,len(X_),30000)]); w=np.where(ok)[0][m]; col[w]=c/255
    return col,ok
AREA=lambda P:(np.linalg.norm(np.cross(P[1:,1:]-P[:-1,:-1],P[1:,:-1]-P[:-1,1:]),axis=2)/2).sum()
DIAG=lambda P:np.linalg.norm(P.reshape(-1,3).max(0)-P.reshape(-1,3).min(0))
VAN=('sprinter','eurovan','ambul','lct'); PICKUP=('lb85','cq89','alamo','rod'); RACE=('braunhof','kirir'); TWO=('serafina','spectra','valor','saba','suprema')
def simple(c,car,door):
    """the patches worth keeping: (P, flip, what, colour, density)"""
    K=c.K; keep=[]; zd=door['z1'] if door else c.ez+.4; ds=bodies.meta(car)
    def put(P,flip,what,tol=.03,dens=1.): keep.append(dict(P=thin(P,tol),flip=flip,what=what,dens=dens))
    for p in K.P:
        if 'raw' in p or p['group'] not in ('C','W'): continue
        P=np.asarray(p['P'],float); s=p['src']; a,d=AREA(P),DIAG(P); z=P[...,2]
        if p['group']=='W':
            if d>.30 and a>.012: put(P,p['flip'],'H',.010 if d>1 else .02,1.5)
        elif s=='shellwork' and not c.S.get('open'):
            if p['nr'] in (0,1): # the lining of the pillars from above the dash on: its foot would stand outside of the glass
                j=[i for i in range(len(P)) if P[i,:,1].min()>c.yd+.30]
                if len(j)>1: put(P[j[0]:],p['flip'],'I',.03,.5)
            elif p['nr']==2: put(P,p['flip'],'I',.06,.4)
        elif s=='dash':
            if p['nr']==0: P=P[2:].copy(); P[...,1]-=.09*np.clip(1-(P[...,2]-P[...,2].min(0))/.7,0,1) # its front edge under the trim at the glass
            if p['nr']<3: put(P,p['flip'],'I',.022,1.35)
        elif s in ('cluster','centre'):
            if d>.55 and a>.05 and P.shape[0]*P.shape[1]<900: put(P,p['flip'],'I',.025,1.2)
        elif s=='console':
            if a>.12: put(P,p['flip'],'I',.03,.9)
        elif s=='seats':
            if a>.10 and p['mat']!='metal' and p['tex']!='web': put(P,p['flip'],'I',.035,.8)
        elif s=='floorwork':
            if p['nr']<0: put(P,p['flip'],'I',.05,.35)
        elif s=='doors':
            if a>.10: put(P,p['flip'],'D',.03,.9)
    # behind the front seats
    zb,zlow=room(car,c); K2=k3.Kit(c.E); old=c.K; c.K=K2; info=dict(back=zb)
    f=c.floor; zf=c.zf-.72; W=lambda z:c.W(z)-.05; ar=c.arches(); xi=min(ar[0]-.10,W(zf)) if ar else W(zf)
    K2.add(np.array([[V(-x,f,z),V(0,f,z),V(x,f,z)] for x,z in ((xi,zf),(W(c.zf+.3),c.zf+.3),(W(c.ez),c.zr))]),'fabric',c.CARP,out='eye')
    K2.add(np.array([[V(-W(zf),y,zf),V(0,y,zf),V(W(zf),y,zf)] for y in (f-.05,c.yd-.35)]),'fabric',c.CARP,out='eye')
    y=c.ey-2.12; bench=None
    if car in RACE: info['bench']=None
    elif car not in VAN+PICKUP+TWO and zb>c.ez+3.6:
        bench=min(c.ez+2.05,zb-2.35); c.seat(0,bench,y-.05,2*min(c.W(c.ez+1.2),2.45)*.93,rear=True); hr=[q for q in K2.P]
    else: # a wall behind the seats
        zw=min(zlow-.12,c.ez+(2.1 if car in VAN else 1.75 if car in TWO else 2.4)); w=c.W(c.ez)-.12; yt=float(c.sh.top(c.ez+.5))+.10 if car in VAN else c.belt(c.ez+.6)-.12; K2.add(np.array([[V(-w,h,zw),V(0,h,zw),V(w,h,zw)] for h in ((c.floor,c.belt(c.ez+.6),yt) if car in VAN else (c.floor,yt))]),'soft',c.S.get('pillar',c.HEAD) if car in VAN else c.SOFT,out='eye'); info['wall']=zw
    if bench is None and car in TWO: # a shelf over the engine or the luggage
        zs=info['wall']; ys=c.belt(c.ez+.6)-.14; W=c.W(c.ez)-.14; ze=zs
        for z in np.arange(zs+.1,min(zb,zs+3.),.1):
            i,t,_=c.shellmap().trace(np.array([[x,9.,z] for x in (-1.03,-.41,.37,1.01)]),np.tile([0,-1.,0],(4,1))); h=float(np.median(np.where(i>=0,9.-t,-9)))
            if h-.20<ys: break
            ze=z
        if ze>zs+.3: K2.add(np.array([[V(x*W,ys,z) for x in (-1,0,1)] for z in (zs-.02,ze)]),'soft',c.SOFT,out='eye')
    if bench is not None: # shelf under the back window, floor in front of the bench
        top=max(q['P'][...,1].max() for q in K2.P[2:]); zs=max(q['P'][...,2].max() for q in K2.P[2:])-.1; W=c.W(c.ez+1.2)-.05
        if zb>zs+.3:   # it follows the back window down and ends where the boot lid begins
            ys=min(top,c.belt(c.ez+1.2)+.1); ze=zs+.2
            for z in np.arange(zs+.2,zs+4.2,.1):
                i,t,_=c.shellmap().trace(np.array([[x,9.,z] for x in (-1.03,-.41,.37,1.01)]),np.tile([0,-1.,0],(4,1))); h=float(np.median(np.where(i>=0,9.-t,-9)))
                if h-.20<ys: break
                ze=z
            line=[(zs-.15,ys,1.),(lerp(zs,ze,.5),ys,.95),(ze,ys,.90)]; z=ze+.15; y0=ys
            while z<zs+4.5: # on under the glass down to the boot lid
                i,t,_=c.shellmap().trace(np.array([[x,9.,z] for x in (-1.03,-.41,.37,1.01)]),np.tile([0,-1.,0],(4,1))); h=float(np.median(np.where(i>=0,9.-t,-9)))-.22
                if h>y0-.012 or h<c.floor+1.: break
                line.append((z,h,.88)); y0=h; z+=.15
            K2.add(np.array([[V(x*W*(q if i<3 else .80),y-(.16*x*x if i>=3 else 0),z) for x in (-1,-.5,0,.5,1)] for i,(z,y,q) in enumerate(line)]),'soft',c.SOFT,out='eye'); info['shelf']=[float(line[0][0]),float(line[-1][0]),float(ys)]
        zr=ds['rear']-(2.5 if car=='bars' else .75); yf=c.floor+.55 # the floor of the boot, where one looks past the shelf
        K2.add(np.array([[V(-W*.92,yf,bench+1.9),V(W*.92,yf,bench+1.9)],[V(-W*.86,yf,zr),V(W*.86,yf,zr)]]),'fabric','2A2C30',out='eye')
        f=c.floor+.01; K2.add(np.array([[V(-W,f,c.zr-.1),V(W,f,c.zr-.1)],[V(-W,f,bench+.2),V(W,f,bench+.2)]]),'fabric',c.CARP,out='eye')
    for p in K2.P: keep.append(dict(wall=info.get('wall') and np.ptp(p['P'][...,2])<.01 and p['P'][...,2].min()>c.ez,P=thin(p['P'],.035),flip=p['flip'],what='I',dens=.6 if bench is not None else .4,own=p))
    for k in keep:
        if k['what']=='I':
            if info.get('wall') and car not in RACE and k['P'][...,2].min()<info['wall']: k['P'][...,2]=np.minimum(k['P'][...,2],info['wall']+.01)
            k['P']=c.tuck(k['P'])
            if k.get('wall'): k['P'][...,1]=np.minimum(k['P'][...,1],k['P'][:,::-1,1])
    for k in keep:
        if k['what']=='D': k['P']=c.tuck(k['P'],.12)
        if k['what']=='D' and car=='bars': k['P']=k['P']*[.975,1,1] # its door leans in over the belt
    c.K=old; info['bench']=bench
    if car in RACE: info['wall']=min(zb-.4,c.ez+4.6)
    return keep,info
def door_cut(m,door):
    """the panel which goes with the front door, and the rest of the wall behind it"""
    sys.path[:0]=['/home/claude/tools']; import clip
    return m
def build(car,size=512,verbose=True):
    t0=time.time(); c=Full(car).build(); K=c.K; K.bake(1024,rays=36,quick=True); fullpages=K.pages; SC,SW=scene_of(c,1024,'C'),scene_of(c,1024,'W'); d=bodies.door(car)
    keep,info=simple(c,car,d); own=k3.Kit(c.E); own.P=[k['own'] for k in keep if 'own' in k]
    if own.P: own.bake(512,rays=36,quick=True,extra=np.concatenate([k3.gridtri(p)[0][k3.gridtri(p)[1]] for p in K.P if 'raw' not in p and p['group']=='C' and p['src'] in ('seats','dash','console')]))
    OW=scene_of(type('o',(),dict(K=own))(),512,'C') if own.P else None
    charts=[]
    for k in keep:
        p=dict(P=np.asarray(k['P'],float),flip=k['flip'],mat='soft',col=np.ones(3),tex=None,crease=48,dens=k['dens'],page=0,group=k['what'],st=[],ao=1.); k['p']=p; charts+=k3.chartsof(p)
    lo,hi=5.,160.
    for _ in range(14):
        m=(lo+hi)/2
        if k3.pack(charts,m,size,False): lo=m
        else: hi=m
    k3.pack(charts,lo,size,True); img=np.full((size,size,3),.25); miss=0; tot=0
    for k,ch in zip(keep,charts):
        X,Y,w,h=ch['rect']; P,N=k3.samplechart(ch,w,h); P,N=P.reshape(-1,3),N.reshape(-1,3); sc,pg=(OW,own.pages) if 'own' in k else (SW if k['what']=='H' else SC,fullpages)
        col,ok=lookup(sc,pg,P,N)
        for hh,bb in ((.05,.12),(.02,.4)):
            if ok.all(): break
            c2,o2=lookup(sc,pg,P[~ok],N[~ok],hh,bb); j=np.where(~ok)[0][o2]; col[j]=c2[o2]; ok[j]=True
        tot+=len(ok); miss+=(~ok).sum(); rgb=col.reshape(h,w,3).astype(np.float32); M=ok.reshape(h,w)
        if not M.all():
            if M.any(): _,lab=cv2.distanceTransformWithLabels((~M).astype(np.uint8),cv2.DIST_L2,5,labelType=cv2.DIST_LABEL_PIXEL); yy,xx=np.where(M); lut=np.zeros(lab.max()+1,int); lut[lab[yy,xx]]=np.arange(len(yy)); q=lut[lab]; rgb=rgb[yy[q],xx[q]]
            else: rgb[:]=.2
        img[Y:Y+h,X:X+w]=rgb; img[Y:Y+h,X+w]=rgb[:,-1]; img[Y+h,X:X+w]=rgb[-1]; img[Y+h,X+w]=rgb[-1,-1]
        if X: img[Y:Y+h,X-1]=rgb[:,0]
        if Y: img[Y-1,X:X+w]=rgb[0]
    out={}
    for k in keep:
        v,f,n,uv=k3.finish(k['p'],size); g=out.setdefault(k['what'],[[],[],[],[],0]); g[0].append(v); g[1].append(f+g[4]); g[2].append(n); g[3].append(uv); g[4]+=len(v)
    M={w:[np.concatenate(g[i]) for i in range(4)] for w,g in out.items()}
    if 'D' in M: # cut the walls along the edges of the front doors
        import clip
        v,f,n,uv=M.pop('D'); A=np.c_[v,uv]; 
        zc=max(d['z0']+.10,float(c.O.zlo(c.O.ws_hw*.97))+.06)
        for ax,val in ((2,zc),(2,d['z1']-.05)): A,f,n=clip.split(A,f,n,ax,val)
        v,uv=A[:,:3],A[:,3:]; cz=v[f][:,:,2].mean(1); inside=(cz>zc)&(cz<d['z1']-.05); cx=v[f][:,:,0].mean(1)
        def take(m):
            ff=f[m]; u=np.unique(ff); r=np.zeros(len(v),int); r[u]=np.arange(len(u)); return [v[u],r[ff],n[u],uv[u]]
        if (inside&(cx<0)).any(): M['L']=take(inside&(cx<0))
        if (inside&(cx>0)).any(): M['R']=take(inside&(cx>0))
        rest=cz>=d['z1']-.05
        if rest.any(): q=take(rest); a=M['I']; o=len(a[0]); M['I']=[np.r_[a[0],q[0]],np.r_[a[1],q[1]+o],np.r_[a[2],q[2]],np.r_[a[3],q[3]]]
    if car in bodies.R150+bodies.R161: # R150: nothing of the cabin may look out through a blunt nose or the end of the bonnet
        S=rt.Scene(np.concatenate([p['v'][p['f']] for p in bodies.load(car) if p['kind'] not in 'WH' and p['cat'] in 'PGX'])); v=M['I'][0]; m=np.where(v[:,2]<c.zf+.7)[0]; q=v[m].copy(); n0=len(m)
        for dx in (0,.05,-.05):
            o=np.c_[q[:,0]*(1+dx),q[:,1],np.full(n0,-20.)]; i,t,_=S.trace(o,np.tile([0,0,1.],(n0,1))); f_=np.where(i>=0,t-20.,-99.); q[:,2]=np.maximum(q[:,2],np.minimum(f_+.12,c.zf+.6))
            o=np.c_[q[:,0]*(1+dx),np.full(n0,20.),q[:,2]]; i,t,_=S.trace(o,np.tile([0,-1.,0],(n0,1))); u_=np.where(i>=0,20.-t,99.); q[:,1]=np.where(u_>c.floor+.6,np.minimum(q[:,1],u_-.09),q[:,1])
        print('   pulled in',int((np.abs(q-v[m]).max(1)>.01).sum())); v=v.copy(); v[m]=q; M['I'][0]=v
    im=(np.clip(img,0,1)*255+.5).astype(np.uint8); info.update(eye=[round(float(x),3) for x in c.E],hub=[round(float(x),4) for x in c.hub],axis=[round(float(x),4) for x in c.n],r=round(float(c.rimr),3),tris={w:int(len(m[1])) for w,m in M.items()},px=round(lo,1),missed=round(miss/max(tot,1),4))
    np.savez_compressed(OUT+car+'.npz',img=im,info=json.dumps(info),**{w+'_'+k:a for w,m in M.items() for k,a in zip(('v','f','n','uv'),m)})
    if verbose: print(car,info['tris'],'sum',sum(info['tris'].values()),'px/stud',info['px'],'missed %.3f'%info['missed'],'back %.1f bench %s wall %s'%(info['back']-c.ez,info['bench'] and round(info['bench']-c.ez,2),info.get('wall') and round(info['wall']-c.ez,2)),'%.0f s'%(time.time()-t0))
    return M,im,info
if __name__=='__main__':
    for car in (list(bodies.BODY) if sys.argv[1]=='all' else sys.argv[1].split(',')):
        try: build(car)
        except Exception as e:
            import traceback; print('FAILED',car,repr(e)[:200]); print(traceback.format_exc()[-700:])
