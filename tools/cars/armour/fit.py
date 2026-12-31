# R148: where the armour lies on a body: planes fitted to the doors, the windows, the bonnet, the rear glass and the bumper of every car.
# python3 fit.py out.png name...   (needs /tmp/see of tools/cars/see and tools/cars/plates; meta.json: doors and dims out of Bodies.lua)
import sys,json,os,numpy as np,cv2,subprocess
sys.path[:0]=['/tmp/see',os.path.dirname(os.path.abspath(__file__))]; import holes,kit; from spot import load
META=json.load(open('/tmp/see/meta.json')); S=.04; KIT={k:v for k,v in kit.pieces().items()}
CATS='CEGIJKLMNPRTUVXA?'
def dep(T,ids,x0,x1,y0,y1):
    W,H=int((x1-x0)/S)+1,int((y1-y0)/S)+1; A=np.concatenate([T.reshape(-1,9),ids[:,None]],1).astype(np.float32)
    o=subprocess.run(['/tmp/see/dep',str(W),str(H),str(len(A)),str(x0),str(y0),str(S)],input=A.tobytes(),capture_output=True).stdout
    a=np.frombuffer(o,'<f4').reshape(2,H,W); return a[0],a[1]
def plane(d,x0,y0,u0,u1,v0,v1,top=97,keep=.5): # d over (u,v): d=a+b*(v-vc)+c*(u-uc), pushed out until (almost) nothing sticks through
    i0,i1=int((u0-x0)/S),int((u1-x0)/S); j0,j1=int((v0-y0)/S),int((v1-y0)/S); q=d[max(0,j0):j1+1,max(0,i0):i1+1]; 
    if q.size<20: return None
    vv,uu=np.mgrid[0:q.shape[0],0:q.shape[1]]*S; vv=vv+max(0,j0)*S+y0-(v0+v1)/2; uu=uu+max(0,i0)*S+x0-(u0+u1)/2
    ok=q>np.percentile(q[q>-1e8],60)-keep if (q>-1e8).any() else np.zeros_like(q,bool)
    if ok.sum()<20: return None
    for _ in range(4):
        A=np.stack([np.ones(ok.sum()),vv[ok],uu[ok]],1); s,*_=np.linalg.lstsq(A,q[ok],rcond=None); r=q-(s[0]+s[1]*vv+s[2]*uu); ok=ok&(np.abs(r)<max(.05,1.8*np.std(r[ok])))
        if ok.sum()<20: break
    r=r[(q>-1e8)&(r<.5)]; out=float(np.percentile(r,top)); return dict(u=(u0+u1)/2,v=(v0+v1)/2,a=float(s[0])+max(0,out),b=float(s[1]),c=float(s[2]),w=u1-u0,h=v1-v0,rough=float(np.std(r)),out=out)
def fit(n,side_only=False):
    P,tex,o,sz=load(n); m=META[n]; T=np.concatenate([p['T'] for p in P]).astype(float); cat=np.concatenate([np.full(len(p['T']),CATS.index(holes.cat(p['name'])) if holes.cat(p['name']) in CATS else 16) for p in P]).astype(np.float32)
    front,rear,width,height,axle,rad=m['dims']; R={}
    # --- side (z across, y up, |x| out); wheels and mirrors out of the way
    wheel=cat==CATS.index('T'); X=T.copy(); U=np.stack([X[:,:,2],X[:,:,1],X[:,:,0]],-1); d,c=dep(U[~wheel],cat[~wheel],front-.5,rear+.5,.2,height+.3)
    U2=U.copy(); U2[:,:,2]*=-1; d2,c2=dep(U2[~wheel],cat[~wheel],front-.5,rear+.5,.2,height+.3); x0=front-.5; y0=.2; d=np.maximum(d,d2)
    glass=(c==CATS.index('G'))|(c2==CATS.index('G')); door=m['door']
    def belt(z0,z1): # the lower edge of the window over a stretch
        i0,i1=int((z0-x0)/S),int((z1-x0)/S); g=glass[:,i0:i1]; col=[np.nonzero(g[int((height*.45-y0)/S):,i])[0] for i in range(g.shape[1])]; v=[q[0]*S+height*.45 for q in col if len(q)>4]
        return float(np.median(v)) if len(v)>.3*g.shape[1] else None
    def head(z0,z1):
        i0,i1=int((z0-x0)/S),int((z1-x0)/S); g=glass[:,i0:i1]; v=[np.nonzero(g[:,i])[0].max()*S+y0 for i in range(g.shape[1]) if g[:,i].sum()>4]; return float(np.percentile(v,35)) if v else None
    L=[]
    if door:
        dz0,dz1=door[1],door[2]; sill=max(door[3]+.18,rad*.62); b=belt(dz0+.5,dz1-.2) or height*.62
        lo,hi=sill,b-.2; q=plane(d,x0,y0,dz0+.22,dz1-.2,lo+.06,hi); 
        if q: L.append(('Slab',1,q))
        z1=axle-rad*1.22; 
        if z1-(dz1+.2)>1.05:
            b2=belt(dz1+.3,z1) or b; q=plane(d,x0,y0,dz1+.16,z1,lo+.06,b2-.2)
            if q: L.append(('Slab',0,q))
        # windows: the front one half shut, the rear one with a slit
        t=head(dz0+.9,dz1-.2)
        if t and t-b>.5: 
            q=plane(d,x0,y0,dz0+1.05,dz1-.22,b+.02,b+.02+(t-b)*.42); 
            if q: L.append(('Half',1,q))
        zz=np.nonzero((glass[int((b+.35-y0)/S)]))[0]*S+x0 if 0<=int((b+.35-y0)/S)<glass.shape[0] else np.array([]); zz=zz[(zz>dz1+.12)]
        if len(zz)>10:
            za,zb=float(zz.min()),float(min(zz.max(),zz.min()+3.2)); t2=head(za+.05,zb-.2)
            if zb-za>.9 and t2 and t2-b>.45:
                q=plane(d,x0,y0,za+.04,zb-.06,b+.03,t2-.03)
                if q: L.append(('Slit',0,q))
    R['side']=L
    # --- top: bonnet
    V=np.stack([T[:,:,0],T[:,:,2],T[:,:,1]],-1); d3,c3=dep(V,cat,-width/2,width/2,front-.5,rear+.5); x3=-width/2; mid=int(width/2/S)
    colg=np.nonzero((c3[:,mid-8:mid+8]==CATS.index('G')).mean(1)>.5)[0]*S+front-.5
    ws=[z for z in colg if z<1.5]; hood=None
    if len(ws)>4:
        base=min(ws); a=front+.55
        if base-a>1.7: hood=plane(d3,x3,front-.5,-width*.29,width*.29,a+(base-a)*.16,base-.42,top=98)
    R['hood']=hood
    # the tail: the last edge of the boot (or of the roof of a hatchback) and the slope before it
    band=d3[:,mid-int(width*.2/S):mid+int(width*.2/S)]; prof=np.median(np.where(band>-1e8,band,0),axis=1); zs=np.arange(len(prof))*S+front-.5; hi=[z for z,y in zip(zs,prof) if y>height*.52 and z>axle*.3]
    roof=[z for z,y in zip(zs,prof) if y>height*.84]
    if hi:
        z1=(max(roof) if roof and max(roof)>rear-3.0 else max(hi))-.12; i=int((z1-.45-front+.5)/S); y=float(np.median(prof[i-3:i+4])); j=int((z1-1.0-front+.5)/S); y2=float(np.median(prof[j-3:j+4])); R['tail']=[y,z1,(y-y2)/.55]
    back=[z for z in colg if z>max(1.2,(door[2] if door else 1))]; rg=None
    # --- rear glass, seen from behind (x across, y up, z out)
    Wb=np.stack([T[:,:,0],T[:,:,1],T[:,:,2]],-1); d4,c4=dep(Wb,cat,-width/2,width/2,.2,height+.3); g=(c4[:,mid-10:mid+10]==CATS.index('G')).mean(1)>.5; ys=np.nonzero(g)[0]*S+.2; ys=ys[ys>height*.5]
    if len(ys)>8:
        ya,yb=ys.min(),ys.max(); row=c4[int((ya+(yb-ya)*.5-.2)/S)]==CATS.index('G'); wd=row.sum()*S
        rg=plane(d4,x3,.2,-wd*.42,wd*.42,ya+.04,yb-.04,top=97,keep=1.4)
    R['rear']=rg
    # --- nose: how far the bumper reaches at every height
    Wf=np.stack([T[:,:,0],T[:,:,1],-T[:,:,2]],-1); d5,c5=dep(Wf[~wheel],cat[~wheel],-width/2,width/2,.2,height+.3)
    prof=[float(np.percentile(d5[j,mid-int(width*.3/S):mid+int(width*.3/S)],96)) for j in range(d5.shape[0])]; R['nose']=prof; R['dims']=m['dims']; return P,tex,R
def rot(q,kind,s=1): # frame of a piece: columns right, up, back (the front face looks along -back = outwards)
    if kind=='side': out=np.array([1,-q['b'],-q['c']]); up=np.array([q['b'],1,0]); at=np.array([q['a'],q['v'],q['u']])
    elif kind=='top': out=np.array([-q['c'],1,-q['b']]); up=np.array([0,q['b'],1.]); at=np.array([q['u'],q['a'],q['v']]) # up of the piece: towards the glass
    elif kind=='rear': out=np.array([-q['c'],-q['b'],1]); up=np.array([0,1,q['b']]); at=np.array([q['u'],q['v'],q['a']])
    out=out/np.linalg.norm(out); up=up-out*(up@out); up/=np.linalg.norm(up); right=np.cross(up,-out); return at,right,up,-out
def piece(name,at,r,u,b,w,h,t=1,mirror=False):
    K,s=KIT[name]; k=np.array([w/s[0],h/s[1],t]); V=K*k; V=V@np.stack([r,u,b]); V=V+at-b*(s[2]*t/2+.015)
    if mirror: V=(V*np.array([-1,1,1]))[:,::-1]
    N=np.cross(V[:,1]-V[:,0],V[:,2]-V[:,0]); N/=np.linalg.norm(N,axis=1,keepdims=True)+1e-9; N=np.repeat(N[:,None],3,1)
    return dict(name=name,cat='K',T=V.astype(np.float32),N=N.astype(np.float32),U=np.zeros((len(V),3,2),np.float32),c=[.045,.05,.055,1],tex=-1,mat='')
def dress(R,level=4,skip=()):
    out=[]
    if level<0: # the wings: -1 lip, -2 sport, -3 GT
        y,z,sl=R['tail']; ex,ey,ez=np.eye(3); w=R['dims'][2]
        def raw(name,at,sx,sy,sz):
            K,s=KIT[name]; V=K*np.array([sx/s[0],sy/s[1],sz/s[2]])+at; N=np.cross(V[:,1]-V[:,0],V[:,2]-V[:,0]); N/=np.linalg.norm(N,axis=1,keepdims=True)+1e-9; out.append(dict(name=name,cat='K',T=V.astype(np.float32),N=np.repeat(N[:,None],3,1).astype(np.float32),U=np.zeros((len(V),3,2),np.float32),c=[.03,.03,.034,1],tex=-1,mat=''))
        if level==-1: raw('Lip',np.array([0,y+.0,z-.12]),w*.74,.42,.93)
        else:
            up,wd=(.62,.80) if level==-2 else (1.12,.92)
            for s in (-1,1): raw('Foot',np.array([s*w*.24,y+up/2-.05,z-.5]),.08,up+.1,.66)
            raw('Wing',np.array([0,y+up,z-.42]),w*wd,.47,1.02 if level==-2 else 1.15)
        return out
    def slope(q,kind): return (1+q['b']**2)**.5
    for name,on,q in R['side']:
        if name=='Slab' and level>=3 or name in('Slit','Half') and level>=4:
            at,r,u,b=rot(q,'side'); h=q['h']*slope(q,'side'); nm='Slab' if name=='Half' else name
            for m in (False,True): out.append(piece(nm,at,r,u,b,q['w'],h,1,m))
    if R['hood'] and level>=3: q=R['hood']; at,r,u,b=rot(q,'top'); out.append(piece('Hood',at,r,u,b,q['w'],q['h']*slope(q,'top')))
    if R['rear'] and level>=4:
        q=R['rear']; at,r,u,b=rot(q,'rear'); h=q['h']*slope(q,'rear'); n=max(3,int(round(h/.5)))
        for i in range(n):
            y=(i+.5)/n-.5; c=np.cos(.45); s=np.sin(.45); u2=u*c-b*s; b2=b*c+u*s; out.append(piece('Louvre',at+u*y*h-b*.1,r,u2,b2,q['w']*1.02,.36))
    if level>=4:
        front,rear,width,height,axle,rad=R['dims']; f=lambda y:R['nose'][min(len(R['nose'])-1,max(0,int((y-.2)/S)))]
        ex,ey,ez=np.eye(3); y0=height*.2; z=max(f(y0-.25),f(y0),f(y0+.25))+.02; out.append(piece('Beam',np.array([0,y0,-z]),ex,ey,ez,width*.68,.55)); top=height*.47; z2=max(f(top-.3),f(top))+.06
        for s in (-1,1):
            a=np.array([s*width*.21,y0+.1,-z-.12]); b=np.array([s*width*.21,top,-min(z,z2+.35)-.12]); d=b-a; L=np.linalg.norm(d); d/=L; out.append(piece('Tube',(a+b)/2,d,np.cross(ex,d)*1.0,ex,L,.22))
        for y,k in ((top,1.0),):
            zz=min(z,z2+.35)+.12; out.append(piece('Tube',np.array([0,y,-zz]),ex,ey,ez,width*.52,.22))
    return out
if __name__=='__main__':
    tiles=[];out={}
    for n in sys.argv[2:]:
        P,tex,R=fit(n); out[n]={k:(v if k!='nose' else [round(x,2) for x in v]) for k,v in R.items()}; Q,tx=holes.prep('/tmp/see/cars/%s.glb'%n); Q=[p for p in Q if not p['name'].startswith('REF')]; A=dress(R,int(os.environ.get('LV','4')))
        t=np.concatenate([holes.view(Q+A,tx,yw,pt,300,170,0) for yw,pt in ((145,14),(38,16))],1); cv2.putText(t,n,(5,16),0,.5,(0,0,255),1,cv2.LINE_AA); tiles.append(t)
        print(n,[(a,round(q['w'],2),round(q['h'],2),round(q['rough'],3),round(q['out'],2)) for a,_,q in R['side']],'hood',R['hood'] and round(R['hood']['rough'],3),'rear',R['rear'] and round(R['rear']['rough'],3))
    while len(tiles)%3: tiles.append(np.full_like(tiles[0],255))
    cv2.imwrite(sys.argv[1],np.concatenate([np.concatenate(tiles[i:i+3],1) for i in range(0,len(tiles),3)],0)); json.dump(out,open(sys.argv[1]+'.json','w'))
