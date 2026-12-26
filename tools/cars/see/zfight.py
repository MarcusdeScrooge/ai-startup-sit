import holes,glob,os,cv2,numpy as np,subprocess,struct,sys
def view(parts,tex,yaw,pitch,W,H,mode,bias):
    a,b=np.radians(yaw),np.radians(pitch);R=np.array([[1,0,0],[0,np.cos(b),-np.sin(b)],[0,np.sin(b),np.cos(b)]])@np.array([[np.cos(a),0,np.sin(a)],[0,1,0],[-np.sin(a),0,np.cos(a)]])
    A=np.concatenate([p['T'].reshape(-1,3) for p in parts])@R.T;mn,mx=A.min(0),A.max(0);ce=(mn+mx)/2;sc=.94*min(W/(mx-mn)[0],H/(mx-mn)[1]);rows=[]
    for p in parts:
        t=p['T']@R.T;n=len(t);c=np.array(p['c'],np.float32);c[:3]=c[:3]**(1/2.2)
        rows.append(np.concatenate([np.stack([(t[:,:,0]-ce[0])*sc+W/2,H/2-(t[:,:,1]-ce[1])*sc,t[:,:,2]],-1).reshape(n,9),p['U'].reshape(n,6),(p['N']@R.T).reshape(n,9),np.tile(np.append(c,p['tex']),(n,1))],1).astype(np.float32))
    M=np.concatenate(rows);blob=b''.join(struct.pack('<ii',x.shape[1],x.shape[0])+x.tobytes() for x in tex)+M.tobytes()
    o=subprocess.run(['/tmp/see/ztc',str(W),str(H),str(len(M)),str(len(tex)),str(mode),str(bias)],input=blob,capture_output=True).stdout
    return np.frombuffer(o,np.uint8).reshape(H,W,3)[:,:,::-1].copy()
pink=lambda im:(im==[255,0,255]).all(2)
W,H=360,200;res=[];tiles=[]
for f in sorted(glob.glob('cars/*_[tv]3.glb')):
    n=os.path.basename(f)[:-4];P,tex=holes.prep(f)
    noN=[p for p in P if p['cat']!='N'] if any(p['cat']=='P' for p in P) else P
    r=[]
    for S in (P,noN):
        k=0
        for yaw,pi in ((35,14),(215,14),(90,4)):
            a=pink(view(S,tex,yaw,pi,W,H,1,-.03));b=pink(view(S,tex,yaw,pi,W,H,1,.03));k+=int((a&~b).sum())
        r.append(k)
    res.append((r[1],r[0],n))
    if r[1]>250:tiles.append((r[1],n,np.hstack([view(noN,tex,y,14,W,H,1,-.03) for y in (35,215)])))
for r in sorted(res,reverse=True):print('%s %d->%d'%(r[2],r[1],r[0]),end='  ')
tiles.sort(key=lambda t:-t[0]);tiles=tiles[:10]
if tiles:
    for k,n,t in tiles:cv2.putText(t,'%s %d'%(n,k),(4,14),0,.5,(0,0,0),1)
    T=[t[2] for t in tiles]
    if len(T)%2:T.append(np.zeros_like(T[0]))
    cv2.imwrite('/tmp/zf.png',np.vstack([np.hstack(T[i:i+2]) for i in range(0,len(T),2)]))
