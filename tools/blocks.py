"""Pavement blocks, kerbs, building walls and courtyard greens, computed from the dumped city (audit/dump.luau) and written
into Region.lua between its markers. Run after any change to roads or buildings."""
import sys, re, numpy as np
sys.path.insert(0,'/home/claude/audit')
from audit import *
E7=np.array([[float(x) for x in l.split()] for l in open(D+'edges.txt')])
E7[:,[0,2]]-=X
links=E7[E7[:,5]==4]; loop=E7[E7[:,5]==3]
def dist(x,z,ed,col):
    d=ed[:,2:4]-ed[:,0:2]; L=np.linalg.norm(d,axis=1); d=d/L[:,None]
    out=np.empty(len(x))
    for i in range(0,len(x),20000):
        px=x[i:i+20000,None]-ed[None,:,0]; pz=z[i:i+20000,None]-ed[None,:,1]
        t=np.clip(px*d[:,0]+pz*d[:,1],0,L); out[i:i+20000]=(np.hypot(px-t*d[:,0],pz-t*d[:,1])-(ed[None,:,col] if col is not None else 0)).min(1)
    return out
x0,x1,z0,z1=-2790,2790,-1500,4500
cx=set(np.arange(x0,x1+1,8.0)); cz=set(np.arange(z0,z1+1,8.0))
kx=set();kz=set()
for e in links:
    if abs(e[0]-e[2])<1: kx|={e[0]-e[6],e[0]+e[6]}
    else: kz|={e[1]-e[6],e[1]+e[6]}
# straight horizontal runs of the loop
for z,w in ((0,32),(445,32),(3370,32)): kz|={z-w-.9,z+w+.9}
def snap(c,k):
    c=sorted(v for v in c if all(abs(v-q)>3.5 for q in k)); return np.array(sorted(set(c)|k))
gx=snap(cx,kx); gz=snap(cz,kz)
nx,nz=len(gx)-1,len(gz)-1
ox,oz=np.meshgrid(gx,gz,indexing='ij')
def cells(fn): # value at the centre and the worst of the corners (slightly inside)
    c=[]
    for fx,fz in ((.5,.5),(.02,.02),(.98,.02),(.02,.98),(.98,.98)):
        px=(gx[:-1]+(gx[1:]-gx[:-1])*fx)[:,None]*np.ones((1,nz)); pz=(gz[:-1]+(gz[1:]-gz[:-1])*fz)[None,:]*np.ones((nx,1))
        c.append(fn(px.ravel(),pz.ravel()).reshape(nx,nz))
    return np.min(c,0)
lk=cells(lambda a,b:dist(a,b,links,6)); lp=cells(lambda a,b:dist(a,b,loop,4))
mx=((gx[:-1]+gx[1:])/2)[:,None]*np.ones((1,nz)); mz=((gz[:-1]+gz[1:])/2)[None,:]*np.ones((nx,1))
# where the loop runs straight along an axis the slab may start at the kerb; on curves it starts under the loop's own pavement
straight=((np.abs(mz-0)<60)|(np.abs(mz-445)<60)|(np.abs(mz-3370)<60))&(np.abs(mx)<1700)&~((np.abs(mz-445)<60)&(mx<-900))&~((np.abs(mz)<60)&((mx<-1420)|(mx>1000)))
free=(lk>-.35)&(lp>np.where(straight,.3,4.0))
park=(mz<-28)&(mx>-1440)&(mx<1290); free&=~park
def greedy(mask):
    m=mask.copy(); out=[]
    for i in range(m.shape[0]):
        for j in range(m.shape[1]):
            if not m[i,j]: continue
            best=None; jmax=m.shape[1]; k=i
            while k<m.shape[0] and m[k,j]:
                e=j
                while e<jmax and m[k,e]: e+=1
                jmax=e; a=(gx[k+1]-gx[i])*(gz[jmax]-gz[j])
                if best is None or a>best[0]: best=(a,k,jmax)
                k+=1
            _,k,e=best; m[i:k+1,j:e]=False; out.append((gx[i],gz[j],gx[k+1],gz[e]))
    return out
rects=[r for r in greedy(free) if (r[2]-r[0])*(r[3]-r[1])>30]
print('blocks',len(rects))
# kerbs: sides of free cells that face a link carriageway
ker=[]
def runs(along,fixed,flag,vert):
    s=None
    for i,f in enumerate(list(flag)+[False]):
        if f and s is None: s=i
        if not f and s is not None:
            a,b=along[s],along[i]
            if b-a>3: ker.append((fixed,a,fixed,b) if vert else (a,fixed,b,fixed))
            s=None
road=lk<-1
for i in range(1,nx):
    runs(gz,gx[i],free[i]&road[i-1],True); runs(gz,gx[i],free[i-1]&road[i],True)
for j in range(1,nz):
    runs(gx,gz[j],free[:,j]&road[:,j-1],False); runs(gx,gz[j],free[:,j-1]&road[:,j],False)
print('kerbs',len(ker))
# walls: every building mass of the playable city (axis aligned), contained boxes dropped
W=[]
for i in M:
    c=A['pos'][i]-[X,0,0]
    if abs(c[0])>2800 or c[2]<-1500: continue
    W.append([lo[i][0]-X,lo[i][2],hi[i][0]-X,hi[i][2],max(0,lo[i][1]) if lo[i][1]>3 else 0,hi[i][1]])
W.sort(key=lambda w:-(w[2]-w[0])*(w[3]-w[1])*(w[5]-w[4])); keep=[]
for w in W:
    if any(k[0]-.6<=w[0] and k[1]-.6<=w[1] and k[2]+.6>=w[2] and k[3]+.6>=w[3] and k[4]-.6<=w[4] and k[5]+.6>=w[5] for k in keep): continue
    keep.append(w)
print('walls',len(keep),'of',len(W))
# greens: empty courts behind the buildings -> lawns, parking and ball courts
busy=np.zeros((nx,nz),bool)
big=(S[:,1]>3)&(np.minimum(half[:,0],half[:,2])>4)&(lo[:,1]<6)&(hi[:,1]>2)&(np.abs(A['pos'][:,0]-X)<2800)
flatf=np.isin(A['mat'],['Asphalt'])&(hi[:,1]>.02)&(hi[:,1]<1)&(S[:,0]*S[:,2]>9000)&(S[:,0]*S[:,2]<200000)&(dist(A["pos"][:,0]-X,A["pos"][:,2],E7,6)>5)&(A['shape']=='Block')
for i in np.where(big|flatf)[0]:
    a,b_=np.searchsorted(gx,[lo[i][0]-X-7,hi[i][0]-X+7]); c_,d_=np.searchsorted(gz,[lo[i][2]-7,hi[i][2]+7]); busy[max(a-1,0):b_,max(c_-1,0):d_]=True
doors=[(-1037,1127),(-427,1127),(-122,1127),(-2370,4003),(1369,663),(1640,2959),(-71,3919),(-985,188),(-887,1127),(-856,1126),(-86,1127)]
g=free&~busy&(lk>20)&(lp>18)&(mz>480)&(mz<4470)&(np.abs(mx)<2560)
for x,z in doors: g&=~((np.abs(mx-x)<30)&(np.abs(mz-z)<40))
greens=[]
m=g.copy()
for _ in range(90):
    # largest empty rectangle by histogram
    h=np.zeros(nz); best=(0,)
    for i in range(nx):
        h=np.where(m[i],h+(gx[i+1]-gx[i]),0)
        st=[]
        for j in range(nz+1):
            cur=h[j] if j<nz else 0; s=j
            while st and st[-1][1]>=cur:
                s,hh=st.pop(); wz=gz[j]-gz[s]
                wx=hh
                if min(wx,wz)>=60:
                    a=min(wx,190)*min(wz,190)
                    if a>best[0]: best=(a,i,s,j,hh)
            st.append((s,cur))
    if best[0]==0: break
    _,i,s,j,hh=best; xb=gx[i+1]; xa=max(xb-hh,xb-190); za=gz[s]; zb=min(gz[j],za+190)
    ia=np.searchsorted(gx,xa); ja,jb=s,np.searchsorted(gz,zb)
    m[max(ia-2,0):i+3,max(ja-2,0):jb+2]=False
    greens.append((xa+4,za+4,xb-4,zb-4))
print('greens',len(greens),greens[:3])
def fmt(rows,nd=1): 
    f=lambda v:('%.*f'%(nd,v)).rstrip('0').rstrip('.') if '.' in '%.*f'%(nd,v) else '%.*f'%(nd,v)
    return ','.join('{'+','.join(f(v) for v in r)+'}' for r in rows)
P_='/home/claude/r41/Region.lua'; src=open(P_).read()
def put(name,rows):
    global src
    src,n=re.subn(r'(?m)^R\.%s=\{.*\}$'%name,lambda _:'R.%s={%s}'%(name,fmt(rows)),src); assert n==1,name
if '--write' in sys.argv:
    put('blocks',rects); put('kerbs',ker)
    put('walls',[[(w[0]+w[2])/2,(w[1]+w[3])/2,w[2]-w[0],w[3]-w[1],w[4],w[5]] for w in keep]); put('greens',greens)
    open(P_,'w').write(src); print('written',len(src))
