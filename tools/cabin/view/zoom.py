import sys; A=sys.argv; sys.argv=['x']; sys.path[:0]=['/home/claude/work/shell81','/home/claude/work']
import view3 as v,numpy as np,cv2,holes
car,yaw,pitch,fov,out=A[1],float(A[2]),float(A[3]),float(A[4]),A[5]
Q,tex,eye,m=v.scene(car); W,H=900,640; f=H/2/np.tan(np.radians(fov/2))
im=holes.view(Q,tex,yaw,pitch,W,H,2,persp=(eye,f)).copy()
# name of what one sees at chosen points: colour every piece differently
P=[]; names=[]
for i,p in enumerate(Q):
    q=dict(p); q['tex']=-1; k=i//1; r=np.random.default_rng(hash(p['name'])%1000+7); q['c']=[*r.random(3),1] if p['c'][3]>=.95 else [0,0,0,0.0]; P.append(q)
im2=holes.view(P,tex,yaw,pitch,W,H,2,persp=(eye,f)).copy()
# exact: per piece mask by painting it alone against the depth of the rest is slow; use a ray instead
def ray(px,py):
    a,b=np.radians(yaw),np.radians(pitch); R=np.array([[1,0,0],[0,np.cos(b),-np.sin(b)],[0,np.sin(b),np.cos(b)]])@np.array([[np.cos(a),0,np.sin(a)],[0,1,0],[-np.sin(a),0,np.cos(a)]])
    d=np.array([(px-W/2)/f,(H/2-py)/f,-1])@R; best=[]
    for p in Q:
        T=p['T']; e1=T[:,1]-T[:,0]; e2=T[:,2]-T[:,0]; h=np.cross(d,e2); g=(e1*h).sum(1); ok=np.abs(g)>1e-12; s=eye-T[:,0]; u=(s*h).sum(1)/np.where(ok,g,1); q=np.cross(s,e1); w=(d*q).sum(1)/np.where(ok,g,1); t=(e2*q).sum(1)/np.where(ok,g,1); m_=ok&(u>=0)&(w>=0)&(u+w<=1)&(t>.05)
        if m_.any(): k=np.where(m_)[0]; j=k[np.argmin(t[k])]; best.append((t[j],p['name'],np.round(eye+d*t[j],2)))
    return sorted(best,key=lambda x:x[0])[:5]
for a in A[6:]:
    x,y=map(int,a.split(',')); print(a); [print('   %.2f %s %s'%b) for b in ray(x,y)]; cv2.circle(im,(x,y),5,(0,0,255),1)
cv2.imwrite('/home/claude/work/shell81/'+out,np.hstack([im,im2]),[1,88])
