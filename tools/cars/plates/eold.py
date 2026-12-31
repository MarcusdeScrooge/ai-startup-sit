import sys,glob,os,numpy as np,json,cv2
sys.path.insert(0,'/tmp/see'); import holes
from spot import load
from plates import depth,CATS,S
out={}
for f in sorted(glob.glob('/tmp/see/cars/*_[vt]3.glb')):
    n=os.path.basename(f)[:-4]
    if n.startswith('cab_'): continue
    P,tex,o,s=load(n); T=np.concatenate([p['T'] for p in P]).astype(float); ids=np.concatenate([np.full(len(p['T']),1. if holes.cat(p['name'])=='X' and p['tex']>=0 else 0.) for p in P]).astype(np.float32)
    r={}
    for side in 'RF':
        t=T.copy()
        if side=='F': t[:,:,2]*=-1
        d,c=depth(t,ids,-2,2,.3,5); m=(c==1).astype(np.uint8); m=cv2.morphologyEx(m,cv2.MORPH_CLOSE,np.ones((3,3),np.uint8)); k,lab,st,ce=cv2.connectedComponentsWithStats(m)
        for i in range(1,k):
            x,y,w,h,a=st[i]; X=-2+(x+w/2)*S; Y=.3+(y+h/2)*S
            if abs(X)<.25 and .95<w*S<2.6 and .24<h*S<1.05 and a>.8*w*h:
                q=(lab==i)&(d>-1e8); yy,xx=np.nonzero(q); z=d[q]; sol=np.polyfit(yy*S,z,1); rr=z-np.polyval(sol,yy*S); r.setdefault(side,[]).append([round(float(v),3) for v in (X,Y,(np.median(z)),w*S,h*S,np.degrees(np.arctan(sol[0])),rr.std())])
    if r: out[n]=r
    if r: print(n,r)
json.dump(out,open('/tmp/see/eold.json','w'))
