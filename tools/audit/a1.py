from audit import *
lots=[l.split() for l in open(D+'lots.txt').read().split('\n')[1:]]
P=[[float(v) for v in l[2:]] for l in lots if l[0]=='P']
def inlot(x,z,m=0):
    for p in P:
        ang=p[2]*np.pi/2; dx=x-(X+p[0]); dz=z-p[1]
        # CFrame.Angles(0,ang,0): right=(cos,0,-sin), back(+z)=(sin,0,cos)
        u=dx*np.cos(ang)-dz*np.sin(ang); v=dx*np.sin(ang)+dz*np.cos(ang)
        if abs(u)<=p[3]/2+m and -m<=v<=p[4]+m: return True
    return False
# 1. masses: does any on-foot wall exist there?
miss=collections.Counter(); ex={}
for i in M:
    x,z=A['pos'][i][0],A['pos'][i][2]
    if abs(x-X)>3000: continue
    if not inlot(x,z,2): miss[A['line'][i]]+=1; ex.setdefault(A['line'][i],[]).append((round(x-X),round(z),*[round(v) for v in S[i]]))
print('buildings WITHOUT any on-foot wall:',sum(miss.values()),miss)
for k,v in ex.items(): print(k,v[:4])
# 2. masses on roads
n=0
for i in M:
    r=A['R'][i]; w,d=S[i][0]/2,S[i][2]/2
    us=np.linspace(-w,w,9); vs=np.linspace(-d,d,9)
    g=np.array([[u,0,v] for u in us for v in vs])@r.T+A['pos'][i]
    dist=roaddist(g[:,0],g[:,2]); f=(dist<-1).mean()
    if f>0 and abs(A['pos'][i][0]-X)<3000:
        n+=1; print('ON ROAD',A['line'][i],[round(v) for v in A['pos'][i]-[X,0,0]],[round(v) for v in S[i]],'frac %.2f'%f,'deepest %.1f'%dist.min(),'base',round(lo[i][1]))
print('masses on road',n)
