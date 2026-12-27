import sys,os,re,glob,numpy as np,cv2,struct,subprocess
sys.path.insert(0,'/home/claude/work')
import glbv
H0='/home/claude/work'
def cat(n):
    for r in (r'^S(\w)\d+_',r'^Q\w\w(\w)\d+_',r'^O[LR](\w)\d+_',r'^W[FR][RL](\w)_',r'^H(\w)\d+_'):
        m=re.match(r,n)
        if m:return m.group(1)
    return '?'
def prep(path,double=()):
    parts,tex=glbv.load(path)
    for p in parts:
        k=cat(p['name']);p['cat']=k;m=re.search(r'_([0-9a-f]{6})',p['name'])
        col=[int(m.group(1)[i:i+2],16)/255 for i in (0,2,4)] if m else [.5,.5,.5]
        if k=='P':col=[.16,.30,.55]
        if k in 'KI' and sum(col)>.94: col=[.1,.11,.13]
        if k=='N':col=[.09,.16,.30]
        if k=='T':col=[.08]*3
        a=1
        if k=='G':col=[.1,.13,.16];a=.45;
        p['c']=[c**2.2 for c in col]+[a]
        if k in 'PKN' or k=='G':p['tex']=-1
    return parts,tex
def clip(t,N,U,near=-.08):
    """cut the triangles which pass the eye instead of dropping them"""
    d=near-t[:,:,2]; k=(d>0).sum(1); keep=k==3; T=[t[keep]];n=[N[keep]];u=[U[keep]]
    for c in (1,2):
        m=k==c
        if not m.any(): continue
        tt,nn,uu,dd=t[m],N[m],U[m],d[m]; lone=np.argmax(dd>0,1) if c==1 else np.argmax(dd<=0,1); o=np.stack([lone,(lone+1)%3,(lone+2)%3],1); r=np.arange(len(tt))[:,None]; tt,nn,uu,dd=tt[r,o],nn[r,o],uu[r,o],dd[r,o]
        f1=(dd[:,0]/(dd[:,0]-dd[:,1]))[:,None]; f2=(dd[:,0]/(dd[:,0]-dd[:,2]))[:,None]; L=lambda x,j,f:x[:,0]+(x[:,j]-x[:,0])*f
        for lst,x in ((T,tt),(n,nn),(u,uu)):
            a_,b_=L(x,1,f1),L(x,2,f2)
            if c==1: lst.append(np.stack([x[:,0],a_,b_],1))
            else: lst.append(np.stack([a_,x[:,1],x[:,2]],1)); lst.append(np.stack([a_,x[:,2],b_],1))
    return np.concatenate(T),np.concatenate(n),np.concatenate(u)
def view(parts,tex,yaw,pitch,W,H,mode,persp=None,box=None):
    a,b=np.radians(yaw),np.radians(pitch);R=np.array([[1,0,0],[0,np.cos(b),-np.sin(b)],[0,np.sin(b),np.cos(b)]])@np.array([[np.cos(a),0,np.sin(a)],[0,1,0],[-np.sin(a),0,np.cos(a)]])
    rows=[]
    if not persp:
        A=np.concatenate([p['T'].reshape(-1,3) for p in parts])@R.T;mn,mx=A.min(0),A.max(0);ce=(mn+mx)/2;sc=.94*min(W/(mx-mn)[0],H/(mx-mn)[1])
    for p in parts:
        if persp:
            eye,f=persp;t,N,U=clip((p['T']-eye)@R.T,p['N'],p['U']);w=-t[:,:,2];sx=t[:,:,0]/w*f+W/2;sy=H/2-t[:,:,1]/w*f;sz=1/w
        else:
            t=p['T']@R.T;sx=(t[:,:,0]-ce[0])*sc+W/2;sy=H/2-(t[:,:,1]-ce[1])*sc;sz=t[:,:,2];N=p['N'];U=p['U']
        n=len(t)
        if n==0:continue
        c=np.array(p['c'],np.float32);c[:3]=c[:3]**(1/2.2)
        rows.append(np.concatenate([np.stack([sx,sy,sz],-1).reshape(n,9),U.reshape(n,6),(N@R.T).reshape(n,9),np.tile(np.append(c,p['tex']),(n,1))],1).astype(np.float32))
    M=np.concatenate(rows);blob=b''.join(struct.pack('<ii',x.shape[1],x.shape[0])+x.tobytes() for x in tex)+M.tobytes()
    o=subprocess.run([H0+'/ztc',str(W),str(H),str(len(M)),str(len(tex)),str(mode),str(.03 if not persp else .0008)],input=blob,capture_output=True).stdout
    return np.frombuffer(o,np.uint8).reshape(H,W,3)[:,:,::-1].copy()
if __name__=='__main__':
    names=sys.argv[2:] or sorted(os.path.basename(f)[:-4] for f in glob.glob(H0+'/cars/*_[tv]3.glb'))
    W,H=300,170;tiles=[]
    for n in names:
        parts,tex=prep(H0+'/cars/%s.glb'%n)
        row=[];tot=0
        for yaw,pitch in ((35,14),(215,14),(90,4)):
            im=view(parts,tex,yaw,pitch,W,H,1);m=((im==[255,0,255]).all(2)).sum();bg=view(parts,tex,yaw,pitch,W,H,0)
            row.append(im);tot+=m
        cats={}
        for p in parts:cats[p['cat']]=cats.get(p['cat'],0)+len(p['T'])
        t=np.concatenate(row,1);cv2.putText(t,'%s hole %d'%(n,tot),(4,12),0,.42,(0,0,0),1,cv2.LINE_AA);tiles.append(t)
        print(n,tot,cats)
    if len(tiles)%2:tiles.append(np.full_like(tiles[0],255))
    cv2.imwrite(sys.argv[1],np.concatenate([np.concatenate(tiles[i:i+2],1) for i in range(0,len(tiles),2)],0))
