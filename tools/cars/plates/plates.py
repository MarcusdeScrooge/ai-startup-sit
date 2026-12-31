import sys,re,os,glob,json,subprocess,numpy as np,cv2
sys.path.insert(0,'/tmp/see'); import glbv,holes
from spot import load
S=.04
def depth(T,ids,x0,x1,y0,y1):
    W,H=int((x1-x0)/S)+1,int((y1-y0)/S)+1
    A=np.concatenate([T.reshape(-1,9),ids[:,None]],1).astype(np.float32)
    o=subprocess.run(['/tmp/see/dep',str(W),str(H),str(len(A)),str(x0),str(y0),str(S)],input=A.tobytes(),capture_output=True).stdout
    a=np.frombuffer(o,'<f4').reshape(2,H,W); return a[0],a[1]
CATS='CEGIJKLMNPRTUVXA?'
def find(P,side,ymax=None):
    T=np.concatenate([p['T'] for p in P]).astype(np.float64); ids=np.concatenate([np.full(len(p['T']),CATS.index(holes.cat(p['name'])) if holes.cat(p['name']) in CATS else 16) for p in P]).astype(np.float32)
    allv=T.reshape(-1,3); cx=(allv[:,0].min()+allv[:,0].max())/2; h=allv[:,1].max()
    T=T.copy()
    if side=='F': T[:,:,2]*=-1
    x0,x1=cx-1.6,cx+1.6; y0,y1=.3,min(h,4.6)
    d,c=depth(T,ids,x0,x1,y0,y1); zmax=d.max(); H,W=d.shape
    best=None; cand=[]
    pw,ph=1.96,.6; nx=int(pw/2/S); ny=int(ph/2/S); mx=W//2
    bad=[CATS.index(k) for k in 'GLRAJV']
    for my in range(ny,H-ny):
        w=d[my-ny:my+ny+1,mx-nx:mx+nx+1]; k=c[my-ny:my+ny+1,mx-nx:mx+nx+1]
        if (w<-1e8).any(): continue
        yy,xx=np.mgrid[-ny:ny+1,-nx:nx+1]*S
        q=np.stack([np.ones(w.size),yy.ravel()],1); sol,*_=np.linalg.lstsq(q,w.ravel(),rcond=None); r=w.ravel()-q@sol
        # a second, robust pass: the plane that most points share
        ok=np.abs(r-np.median(r))<max(.03,np.percentile(np.abs(r-np.median(r)),70)); sol,*_=np.linalg.lstsq(q[ok],w.ravel()[ok],rcond=None); r=w.ravel()-q@sol
        out=np.percentile(r,97); rms=np.sqrt((np.clip(r,-.4,.4)**2).mean()); tilt=np.degrees(np.arctan(sol[1])); frac=np.isin(k,bad).mean(); y=y0+my*S
        behind=zmax-sol[0]
        want=(.40*h if side=='R' else .27*h)
        score=rms*9+max(0,out-.05)*6+max(0,abs(tilt)-8)*.03+frac*3+max(0,behind-1.2)*1.4+abs(y-want)*.35
        if tilt>38 or tilt<-45: score+=4
        cand.append((score,y,sol[0]+max(0,min(out,.25)),tilt,rms,frac,out))
    cand.sort(); return cand[0] if cand else None,cx,h
def plate_tris(cx,y,z,tilt,side,w,h):
    a=np.radians(tilt); up=np.array([0,np.cos(a),np.sin(a)]); rt=np.array([1.,0,0]); n=np.array([0,-np.sin(a),np.cos(a)]); c=np.array([cx,y,z])+n*.05
    q=[c+rt*sx*w/2+up*sy*h/2 for sx,sy in ((-1,-1),(1,-1),(1,1),(-1,1))]; T=np.array([[q[0],q[1],q[2]],[q[0],q[2],q[3]]]); N=np.tile(n,(2,3,1))
    if side=='F': T=T*np.array([1,1,-1]); T=T[:,::-1]; N=N*np.array([1,1,-1])
    return T,N
if __name__=='__main__':
    names=sys.argv[2:] ; out={}; tiles=[]
    for n in names:
        P,tex,o,s=load(n); row=[]; Q,tx=holes.prep('/tmp/see/cars/%s.glb'%n)
        Q=[p for p in Q if not p['name'].startswith('REF')]
        res={}
        for side in 'RF':
            b,cx,h=find(P,side)
            if not b: continue
            res[side]=[round(float(x),3) for x in (cx,b[1],b[2] if side=='R' else -b[2],b[3])]
            for (w,hh,col) in ((1.95,.42,[1,1,1,1]),):
                T,N=plate_tris(cx,b[1],b[2],b[3],side,w,hh); Q.append(dict(name='plate',cat='K',T=T.astype(np.float32),N=N.astype(np.float32),U=np.zeros((2,3,2),np.float32),c=col,tex=-1,mat=''))
            res[side].append(round(float(b[0]),2))
        out[n]=res
        for yaw,pitch in ((180,8),(0,8)):
            im=holes.view(Q,tx,yaw,pitch,330,190,0); row.append(im)
        t=np.concatenate(row,1); cv2.putText(t,'%s R %.2f F %.2f'%(n,res.get('R',[0]*5)[4],res.get('F',[0]*5)[4]),(4,12),0,.42,(0,0,255),1,cv2.LINE_AA); tiles.append(t)
    while len(tiles)%2: tiles.append(np.full_like(tiles[0],255))
    cv2.imwrite(sys.argv[1],np.concatenate([np.concatenate(tiles[i:i+2],1) for i in range(0,len(tiles),2)],0)); json.dump(out,open(sys.argv[1]+'.json','w'))
    for k,v in out.items(): print(k,v)
