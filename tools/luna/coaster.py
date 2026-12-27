# the roller coaster LUNA EXPRESS: path, speeds, track, train. python3 coaster.py OUTDIR  -> r97_track*.glb, r97_train.glb, coaster.json
import sys,json,numpy as np
from mesh import *
out=sys.argv[1] if len(sys.argv)>1 else '.'
K=[(-70,7,300),(0,7,300),(70,7,300),(150,7,293),(212,8,255),(236,15,185),(238,38,110),(238,64,30),(238,90,-55),(236,101,-108),(215,102.5,-158),(163,97,-186),(98,62,-184),(42,18,-172),(0,7,-164)]
x0,z0,H,W,S=-55,-156,60,25,17
for i in range(1,12): f=2*pi*i/12; K.append((x0-W*np.sin(f)*(1 if .5*pi<f<1.5*pi else 1.12),7+H/2*(1-np.cos(f)),z0+S*f/(2*pi)))
K+=[(-120,7,-136),(-185,16,-126),(-242,36,-88),(-262,46,-22),(-236,42,42),(-172,26,66),(-104,10,48),(-36,28,26),(34,11,14),(100,27,26),(142,24,78),(112,14,136),(44,26,156),(-30,11,170),(-106,22,172),(-180,17,192),(-222,11,240),(-190,7.4,288),(-128,7,300)]
K=np.array(K,float);n=len(K)
def cr(a,b,c,d,t): return .5*((2*b)+(-a+c)*t+(2*a-5*b+4*c-d)*t*t+(-a+3*b-3*c+d)*t**3)
P=np.concatenate([[cr(K[i-1],K[i],K[(i+1)%n],K[(i+2)%n],t) for t in np.linspace(0,1,40,endpoint=False)] for i in range(n)])
def resample(P,ds):
    Q=np.vstack([P,P[:1]]);s=np.r_[0,np.cumsum(np.linalg.norm(np.diff(Q,axis=0),axis=1))];m=int(round(s[-1]/ds));u=np.arange(m)*s[-1]/m;return np.c_[[np.interp(u,s,Q[:,k]) for k in range(3)]].T,s[-1]
def smooth(P,w,k):
    for _ in range(k): P=(np.roll(P,1,0)+w*P+np.roll(P,-1,0))/(w+2)
    return P
P,L=resample(P,2.0);P=smooth(P,1,14);P,L=resample(P,4.0);N=len(P);ds=L/N;s=np.arange(N)*ds
near=lambda q:int(np.argmin(np.linalg.norm(P-np.array(q),axis=1)))
i0,i1=near((0,7,300)),near((235,101,-108));P=np.roll(P,-i0,0);i1=(i1-i0)%N;i2=near((-190,7.4,288)) # starts in the middle of the station
G=38.;v=np.zeros(N);v[0]=0
for i in range(1,N):
    if i<=i1: v[i]=min(15.,np.sqrt(v[i-1]**2+2*7*ds)) if P[i][1]<9 else 17.
    else: v[i]=np.sqrt(max(v[i-1]**2+2*G*(P[i-1][1]-P[i][1])-.0011*v[i-1]**2*ds,196))
for i in range(N-1,i2-1,-1): v[i]=min(v[i],np.sqrt(2*17*max((N-i)*ds,0)+.2))
T=np.zeros(N+1)
for i in range(1,N+1): T[i]=T[i-1]+ds/max(.5*(v[i-1]+v[i%N]),1.2)
t=unit(np.roll(P,-1,0)-np.roll(P,1,0));cur=(np.roll(t,-1,0)-np.roll(t,1,0))/(2*ds)
acc=cur*(v**2)[:,None]+np.array([0,G,0])*1.0;acc[(P[:,1]<9)&(v<18)]=[0,1,0];acc[:i1-6]=cur[:i1-6]*(v[:i1-6]**2)[:,None]*1.5+[0,G,0]
U=unit(acc-t*(acc*t).sum(1,keepdims=True))
for i in range(N): # airtime hills: the track does not turn over on a crest, only in the loop
    if U[i][1]<0 and P[i][1]<34 and not(abs(P[i][0]-x0)<40 and abs(P[i][2]-z0-8)<22): U[i]=-U[i]
U=smooth(U,1,12);U=unit(U-t*(U*t).sum(1,keepdims=True));B=np.cross(t,U) # B: to the right
g=(cur*(v**2)[:,None]+[0,G,0]);g=(g*U).sum(1)/G
d=min(np.linalg.norm(P[i]-P[j]) for i in range(0,N,2) for j in range(i+14,N,2) if (i-j)%N>14)
print('length %.0f, samples %d, ride %.1f s, top speed %.0f, g %.1f..%.1f, closest tracks %.1f, low %.1f'%(L,N,T[N],v.max(),g.min(),g.max(),d,P[:,1].min()))
json.dump(dict(p=[[round(float(q),2) for q in r] for r in P],u=[[round(float(q),3) for q in r] for r in U],t=[round(float(q),2) for q in T]),open(f'{out}/coaster.json','w'))
rails=[M() for _ in range(4)];spine=[M() for _ in range(4)];sup=M();q=N//4+1
for k in range(4):
    ix=np.arange(k*q,min((k+1)*q,N)+1)%N;p,u,b=P[ix],U[ix],B[ix]
    for sg in(-1,1): tube(rails[k],p+b*sg*1.75-u*.4,.3,6,False,u,False)
    tube(spine[k],p-u*2.7,.72,8,False,u,False)
    for i in range(0,len(ix)-1,2):
        for sg in(-1,1): cyl(rails[k],p[i]+b[i]*sg*1.75-u[i]*.5,p[i]-u[i]*2.5,.16,4)
        cyl(rails[k],p[i]-b[i]*1.75-u[i]*.5,p[i]+b[i]*1.75-u[i]*.5,.13,4)
posts=[];step=11
for i in range(5,N,step):
    a=P[i]-U[i]*2.7
    if a[1]<3 or U[i][1]<.25: continue
    foot=np.array([a[0],0,a[2]])
    if any(np.hypot(*(P[j]-foot)[[0,2]])<4.6 and P[j][1]<a[1]-4 for j in range(N)):
        side=B[i]*[1,0,1];side=unit(side)*8
        for sg in(1,-1):
            f2=foot+side*sg
            if not any(np.hypot(*(P[j]-f2)[[0,2]])<4.6 and P[j][1]<a[1]-4 for j in range(N)): foot=f2;break
        else: continue
    cyl(sup,a,foot,.62,8,.8);cyl(sup,foot,foot+[0,1,0],1.7,10);posts.append([round(float(foot[0]),1),round(float(foot[2]),1)])
    if a[1]>46:
        for sg in(-1,1): f=foot+unit(B[i]*[1,0,1])*sg*a[1]*.24;cyl(sup,a*[1,.7,1]+foot*[0,.3,0]*0,f,.42,7);posts.append([round(float(f[0]),1),round(float(f[2]),1)])
print('posts',len(posts));json.dump(posts,open(f'{out}/posts.json','w'))
for k in range(4): print(k,save(f'{out}/r97_track{k+1}.glb',{'rails__F4F6F8__metal':rails[k],'spine__E8486B__metal':spine[k],**({'posts__8FA3C8__metal':sup} if k==0 else {})}))
# the train: one car, 4 seats, runs towards -z, origin on the rails; the nose belongs to the first one
def loft(m,secs): # secs: list of (z, [(x,y)..]) closed outlines
    R=[np.c_[np.array(o,float),np.full(len(o),z)] for z,o in secs];k=len(R[0])
    for a,b in zip(R,R[1:]):
        for i in range(k):
            j=(i+1)%k;q=[a[i],a[j],b[j],b[i]];nn=np.cross(q[1]-q[0],q[3]-q[0])+np.cross(q[2]-q[1],q[0]-q[1])
            c=(a.mean(0)+b.mean(0))/2;mid=np.mean(q,0);nn=nn if nn@(mid-c)>=0 else -nn
            if np.linalg.norm(nn)>1e-9: m.add(q,np.tile(unit(nn),(4,1)),[[0,1,2],[0,2,3]])
    return m
body,dark,seat,bar,nose,lampm=M(),M(),M(),M(),M(),M()
def hull(w,h,b=.25): return [(-w,b+.5),(-w*.86,b),(w*.86,b),(w,b+.5),(w,h*.75),(w*.93,h),(-w*.93,h),(-w,h*.75)]
loft(body,[(-4.3,hull(2.1,1.5)),(-3.6,hull(2.35,1.9)),(3.6,hull(2.35,2.0)),(4.3,hull(2.1,1.7))]);box(body,(0,1.7,-3.9),(4,1.2,.5));box(body,(0,2.1,3.8),(4.2,2.0,.5))
for sg in(-1,1): box(body,(sg*2.2,2.15,-1.9),(.3,.8,3.6));box(body,(sg*2.2,2.15,2.1),(.3,.8,3.0))
box(dark,(0,2.02,0),(4.1,.1,7.4))
for zz in(-1.0,2.6):
    for sg in(-1,1):
        box(seat,(sg*1.02,2.25,zz-.9),(1.8,.5,1.9));box(seat,(sg*1.02,3.6,zz+.15),(1.8,3.0,.45),rot((1,0,0),.12));box(seat,(sg*1.02,5.2,zz+.34),(1.1,.9,.45))
        for q in(-.5,.5): cyl(bar,(sg*1.02+q,4.9,zz-.2),(sg*1.02+q,3.9,zz-1.0),.15,6);cyl(bar,(sg*1.02+q,3.9,zz-1.0),(sg*1.02+q,2.9,zz-1.1),.15,6)
        cyl(bar,(sg*1.02-.5,2.95,zz-1.1),(sg*1.02+.5,2.95,zz-1.1),.17,6)
for zz in(-2.7,2.7):
    for sg in(-1,1): cyl(dark,(sg*1.55,.15,zz),(sg*1.95,.15,zz),.5,12);cyl(dark,(sg*1.5,-1.0,zz),(sg*1.9,-1.0,zz),.32,10);box(dark,(sg*2.0,-.35,zz),(.2,1.6,1))
loft(nose,[(-4.3,hull(2.1,1.5)),(-6.2,hull(1.8,1.5,.35)),(-7.6,hull(1.1,1.3,.55)),(-8.2,hull(.25,1.05,.8))])
for sg in(-1,1): lathe(lampm,[(0,-.3),(.42,-.2),(.5,0),(.42,.2),(0,.3)],10);lampm.P[-4:]=[p@rot((1,0,0),pi/2).T+V(sg*1.15,1.55,-6.4) for p in lampm.P[-4:]]
print('train',save(f'{out}/r97_train.glb',{'body__E2B65A__metal':body,'dark__2B2F48__smooth':dark,'seat__E8486B__smooth':seat,'bar__F4F6F8__smooth':bar,'nose__E8486B__metal':nose,'lamp__FFF3D0__neon':lampm}))
