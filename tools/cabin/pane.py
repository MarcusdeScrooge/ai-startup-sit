"""The windscreen as the driver sees it, for a cabin of its own: a pane, a black border and a sun band in six steps (R80 made them for the first cabins).
The pane is a smooth symmetric patch laid through the glass of the body, in the frame meta['ws'] of the cabin."""
import sys; sys.path[:0]=['/home/claude/view_cabin']
import numpy as np,cv2,bodies
ONLY={'serafina':'SG36','rod':'SG27'}; NARROW={'serafina':.46}; # its glass runs on past the pillars
MORE={'miravo':.24}; NOTCH=('urban','ace','kaveria') # their glass is cut out for a sensor in the middle of the upper edge
def irls(A,b,side,n=40,low=.06,eps=.02): # +1: upper envelope, -1: lower, 0: middle
    w=np.ones(len(b)); c=None
    for _ in range(n):
        c=np.linalg.lstsq(A*w[:,None],b*w,rcond=None)[0]; r=b-A@c; w=1/np.sqrt(np.abs(r)+eps)
        if side: w=w*np.where(r*side<-.02,low**.5,1)
    return c
def patch(car,ws,nu=29,nv=15):
    p,ax,ay,az=(np.array(ws[k],float) for k in 'pxyz'); wid,h=ws['w'],ws['h']; L=[]; best=None
    for q in bodies.load(car):
        if q['cat']!='G' or q['kind']=='O': continue
        if car in ONLY and not q['name'].startswith(ONLY[car]): continue
        T=q['v'][q['f']]; r=T-p; t=np.stack([r@ax,r@ay,r@az],-1); m=t.mean(1); n=np.cross(t[:,1]-t[:,0],t[:,2]-t[:,0]); a=np.linalg.norm(n,axis=1); n/=np.maximum(a[:,None],1e-9); ok=(np.abs(m[:,2])<.5)&(np.abs(m[:,1])<h/2*1.32)&(np.abs(m[:,0])<wid/2*1.25); L.append([t,ok,np.abs(n[:,2]),(a*ok*(np.abs(n[:,2])>.7)).sum()])
    top=max(range(len(L)),key=lambda i:L[i][3]); T=np.concatenate([t[ok&((nz>.62) if i!=top else True)] for i,(t,ok,nz,_) in enumerate(L)])
    k=60; x1=np.abs(T[...,0]).max()+.6; y0,y1=T[...,1].min()-.6,T[...,1].max()+.6; M=np.zeros((int((y1-y0)*k),int(2*x1*k)),np.uint8); px=lambda q:np.stack([(q[...,0]+x1)*k,(q[...,1]-y0)*k],-1)
    for t in T: cv2.fillConvexPoly(M,np.round(px(t)).astype(np.int32),255)
    M|=M[:,::-1]; M=cv2.morphologyEx(M,cv2.MORPH_CLOSE,np.ones((21,21),np.uint8)); c=max(cv2.findContours(M,cv2.RETR_EXTERNAL,cv2.CHAIN_APPROX_NONE)[0],key=cv2.contourArea); M[:]=0; cv2.drawContours(M,[c],-1,255,-1); M=M>0
    yy=np.arange(M.shape[0])/k+y0; xx=np.arange(M.shape[1])/k-x1; rows=np.where(M.any(1))[0]; hw=np.array([np.abs(xx[M[r]]).max() for r in rows]); ry=yy[rows]; H=ry[-1]-ry[0]
    mid=(ry>ry[0]+.16*H)&(ry<ry[0]+.80*H); S=np.stack([np.ones(mid.sum()),ry[mid],ry[mid]**2],1); cs=irls(S,hw[mid],0); nar=NARROW.get(car,0); side=lambda y:cs[0]+cs[1]*y+cs[2]*y*y-nar*np.clip((y-ry[0])/H,0,1)
    def edge(up):
        lim=(side(ry[-1]) if up else side(ry[0]))*.9; cols=[i for i in range(M.shape[1]) if abs(xx[i])<lim and M[:,i].any()]; x=xx[cols]; y=np.array([yy[np.where(M[:,i])[0][-1 if up else 0]] for i in cols]); 
        if up and car in NOTCH: o=np.abs(x)>1.05; x,y=x[o],y[o]; A=np.stack([np.ones(len(x)),x**2],1); c=np.r_[irls(A,y,1,low=.04),0.]
        else: A=np.stack([np.ones(len(x)),x**2,x**4],1); c=irls(A,y,1 if up else -1,low=.04)
        return lambda q:c[0]+c[1]*q**2+c[2]*q**4
    top_,bot=edge(True),edge(False); more=MORE.get(car,0)
    if more: t0=top_; top_=lambda q:t0(q)+more; ry=np.append(ry,ry[-1]+more)
    u=np.linspace(-1,1,nu)[None,:]*np.ones((nv,1)); v=np.linspace(0,1,nv)[:,None]*np.ones((1,nu)); x=u*side(0)
    for _ in range(30): y=(1-v)*top_(x)+v*bot(x); x=.5*x+.5*u*side(np.clip(y,ry[0],ry[-1]))
    P=T.reshape(-1,3); a,b=P[:,0],P[:,1]; B=lambda a,b:np.stack([a**(2*i)*b**j for i in range(3) for j in range(3) if 2*i+j<5],1); cz=irls(B(a,b),P[:,2],0); z=(B(x.ravel(),y.ravel())@cz).reshape(x.shape); res=np.abs(P[:,2]-B(a,b)@cz)
    return dict(G=np.dstack([x,y,z]),T=T,res=float(np.median(res)),big=float(np.quantile(res,.95)))
def tris(nu,nv): i=np.arange(nu*nv).reshape(nv,nu); a,b,c,d=i[:-1,:-1],i[:-1,1:],i[1:,:-1],i[1:,1:]; return np.concatenate([np.stack([a,c,b],-1).reshape(-1,3),np.stack([b,c,d],-1).reshape(-1,3)])
def sample(G,u0,u1,v0,v1,nu,nv):
    H,W=G.shape[:2]; u=np.linspace(u0,u1,nu)*(W-1); v=np.linspace(v0,v1,nv)*(H-1); a=np.clip(np.floor(u).astype(int),0,W-2); b=np.clip(np.floor(v).astype(int),0,H-2); s=(u-a)[None,:,None]; t=(v-b)[:,None,None]
    return ((1-t)*((1-s)*G[b][:,a]+s*G[b][:,a+1])+t*((1-s)*G[b+1][:,a]+s*G[b+1][:,a+1])).reshape(-1,3),tris(nu,nv)
def meshes(car,ws):
    """[(name, vertices, faces, normals, uv, page None)] in car space"""
    G=patch(car,ws)['G']; w=np.abs(G[G.shape[0]//2,:,0]).max()*2; h=np.abs(G[0,G.shape[1]//2,1]-G[-1,G.shape[1]//2,1]); fx,ft,fb=.15/w,.10/h,.20/h
    B=[sample(G,0,fx,0,1,3,15),sample(G,1-fx,1,0,1,3,15),sample(G,fx,1-fx,0,ft,27,3),sample(G,fx,1-fx,1-fb,1,27,3)]
    P=np.concatenate([b[0] for b in B]); I=np.concatenate([b[1]+o for b,o in zip(B,np.cumsum([0]+[len(b[0]) for b in B[:-1]]))]); o=[('ws',sample(G,0,1,0,1,29,15),'b7c9cc',.012),('frit',(P,I),'08090b',.030)]; d=.36/h/6
    for k,n in enumerate(('banda','bandb','bandc','bandd','bande','bandf')): o.append((n,sample(G,fx,1-fx,ft+k*d,ft+(k+1)*d,27,2),'16242c',.021))
    p,x,y,z=(np.array(ws[k],float) for k in 'pxyz'); out=[]
    for n,(P,I),col,off in o:
        W=p+P[:,:1]*x+P[:,1:2]*y+(P[:,2:]+off)*z; N=np.zeros_like(W); t=np.cross(W[I[:,1]]-W[I[:,0]],W[I[:,2]]-W[I[:,0]]); [np.add.at(N,I[:,c],t) for c in range(3)]; N/=np.maximum(np.linalg.norm(N,axis=1,keepdims=True),1e-9)
        if (N@z).mean()<0: I=I[:,[0,2,1]]; N=-N
        out.append((f'C_{n}_1_{col}',W,I,N,np.zeros((len(W),2)),None))
    return out
if __name__=='__main__':
    import json; ims=[]
    for n in (sys.argv[1:] or list(bodies.BODY)):
        try: ws=json.load(open(f'/home/claude/out_cabin/cab_{n}.json'))['ws']; p=patch(n,ws)
        except Exception as e: print('FAILED',n,repr(e)[:150]); continue
        k=62; im=np.full((300,440,3),255,np.uint8); f=lambda q:tuple(int(a) for a in (220+q[0]*k,150-q[1]*k))
        for t in p['T']: cv2.polylines(im,[np.array([f(a) for a in t])],True,(225,215,205),1,cv2.LINE_AA)
        g=p['G']
        for r in range(0,g.shape[0],2): cv2.polylines(im,[np.array([f(a) for a in g[r]])],False,(200,90,30),1,cv2.LINE_AA)
        for r in range(0,g.shape[1],4): cv2.polylines(im,[np.array([f(a) for a in g[:,r]])],False,(200,90,30),1,cv2.LINE_AA)
        z=g[...,2]; cv2.putText(im,f"{n} z {z.min():.2f}..{z.max():.2f} off {p['res']:.3f}/{p['big']:.2f}",(6,18),0,.46,(0,0,0),1,cv2.LINE_AA); ims.append(im)
    while len(ims)%6: ims.append(np.full_like(ims[0],255))
    cv2.imwrite('/home/claude/work/shell81/panes.png',np.vstack([np.hstack(ims[i:i+6]) for i in range(0,len(ims),6)]))
