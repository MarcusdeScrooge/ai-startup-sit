"""pick.py kit.glb cx cy cz span yaw pitch px py [W H]: which part is drawn at a pixel of a texview close-up"""
import sys;sys.path.insert(0,'/home/claude/tools');import gltf,numpy as np,zrender,subprocess,collections
a=sys.argv; G=a[1]; cx,cy,cz,span,yaw,pitch=map(float,a[2:8]); pts=[tuple(map(int,s.split(','))) for s in a[8:]]
W,H=960,720
j,b,P=gltf.prims(G); T=[];own=[];names=[]
for p in P:
    n=p['names'][-1]
    if n=='REF': continue
    T.append(p['v'][p['f']]); own+=[len(names)]*len(p['f']); names.append(n)
T=np.concatenate(T); own=np.array(own)
R=zrender.rot(yaw,pitch); t=T@R.T; nrm=np.cross(t[:,1]-t[:,0],t[:,2]-t[:,0]); keep=np.where(nrm[:,2]<0)[0]; t=t[keep]
c=np.array([cx,cy,cz])@R.T; scale=min(W,H)/span
sx=-(t[...,0]-c[0])*scale+W/2; sy=-(t[...,1]-c[1])*scale+H/2
rec=np.zeros(len(t),dtype=[('v','<f4',(9,)),('id','<i4')]); rec['v']=np.stack([sx,sy,t[...,2]],-1).reshape(-1,9); rec['id']=np.arange(len(t))
out=subprocess.run(['/home/claude/tools/idr',str(W),str(H)],input=rec.tobytes(),capture_output=True).stdout
ib=np.frombuffer(out[:W*H*4],np.int32).reshape(H,W)
for px,py in pts:
    i=ib[py,px]
    if i<0: print(px,py,'-'); continue
    tri=T[keep[i]]; print(px,py,names[own[keep[i]]],tri.mean(0).round(2))
