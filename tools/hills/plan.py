import sys; sys.path.insert(0,'/home/claude/ai-startup-sit/tools/hills')
from land import *; import subprocess
xs=np.arange(-2300,2301,10.); zs=np.arange(-4500,-1499,10.); X,Z=np.meshgrid(xs,zs); H=raw(X,Z).astype(np.float32)
with open('land.bin','wb') as f: f.write(np.array([len(xs),len(zs)],np.int32).tobytes()); f.write(np.array([xs[0],zs[0],10.],np.float32).tobytes()); f.write(H.tobytes())
WP=eval(sys.argv[2]) if len(sys.argv)>2 else [(1000,-2160),(950,-3040),(300,-3420),(-140,-3330),(-523,-3300),(-1242,-3340),(-1000,-2160)]
o=subprocess.run(['./route',sys.argv[1] if len(sys.argv)>1 else '.10']+[str(v) for p in WP for v in p],capture_output=True,text=True); print(o.stderr); P=np.array([list(map(float,l.split())) for l in o.stdout.split('\n') if l]); np.save('path.npy',P)
import cv2; gz,gx=np.gradient(H,10.,10.); L=np.array([-.5,.75,.45]); L/=np.linalg.norm(L); nn=np.stack([-gx,np.ones_like(H),-gz],-1); nn/=np.linalg.norm(nn,axis=-1,keepdims=True); sh=np.clip((nn*L).sum(-1),0,1); im=np.stack([sh*150+40]*3,-1); lev=(np.floor(H/20)!=np.floor(np.roll(H,1,0)/20))|(np.floor(H/20)!=np.floor(np.roll(H,1,1)/20)); im[lev]*=.75; im[H<-6]=(120,90,40); S=3.; im=cv2.resize(im.astype(np.uint8),None,fx=S,fy=S)
q=lambda x,z:(int((x+2300)/10*S),int((z+4500)/10*S)); cv2.polylines(im,[np.array([q(*p) for p in P])],False,(60,60,240),4,cv2.LINE_AA); [cv2.circle(im,q(*p),8,(40,200,255),-1) for p in WP]; cv2.imwrite('/tmp/plan.png',im)
from scipy.ndimage import map_coordinates; Y=map_coordinates(H,[(P[:,1]+4500)/10,(P[:,0]+2300)/10],order=1); d=np.hypot(*np.diff(P,axis=0).T); print('length',d.sum(),'max y',Y.max(),'grade>.12',(np.abs(np.diff(Y))/d>.12).mean(),'max',(np.abs(np.diff(Y))/d).max())
# ---- smooth it: a spline through every second point, a profile without steep places
from scipy.interpolate import splprep,splev; from scipy.ndimage import gaussian_filter1d
tck,u=splprep(P.T,s=len(P)*90,k=3); t=np.linspace(0,1,4000); C_=np.array(splev(t,tck)).T; s=np.r_[0,np.cumsum(np.hypot(*np.diff(C_,axis=0).T))]; n=int(s[-1]//12); ss=np.linspace(0,s[-1],n+1); Q=np.stack([np.interp(ss,s,C_[:,i]) for i in (0,1)],1); st=ss[1]
y0=raw(Q[:,0],Q[:,1]); y=gaussian_filter1d(y0,9); G=.125
y[0]=0;y[-1]=0
for _ in range(6000): # pull the profile to the land, but never steeper than G
    y+= .04*(y0-y); d=np.diff(y); e=np.clip(d,-G*st,G*st)-d; y[1:]+=e*.5; y[:-1]-=e*.5; y[0]=0; y[-1]=0
y=gaussian_filter1d(y,4); y[:3]=0; y[-3:]=0
ang=np.unwrap(np.arctan2(*np.diff(Q,axis=0).T[::-1])); R_=st/np.maximum(np.abs(np.diff(ang)),1e-6); print('n',n,'step',st,'len',ss[-1],'min radius',R_.min(),'max grade',np.abs(np.diff(y)).max()/st,'cut',(y0-y).max(),'fill',(y-y0).max(),'top',y.max())
np.save('road.npy',np.c_[Q,y]); im2=im.copy()
for i in range(n): cv2.line(im2,q(*Q[i]),q(*Q[i+1]),(40,220,90) if abs(y[i]-y0[i])<10 else (0,160,255),3,cv2.LINE_AA)
cv2.imwrite('/tmp/plan.png',im2)
