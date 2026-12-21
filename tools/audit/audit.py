import numpy as np, collections, sys
D='/home/claude/audit/'
def load(f):
    rows=[l.rstrip('\n').split('\t') for l in open(D+f)]
    pos=np.array([[float(x) for x in r[0].split()] for r in rows]); R=np.array([[float(x) for x in r[1].split()] for r in rows]).reshape(-1,3,3)
    S=np.array([[float(x) for x in r[2].split()] for r in rows]); col=np.array([[float(x) for x in r[3].split()] for r in rows])
    return dict(pos=pos,R=R,S=S,col=col,mat=np.array([r[4] for r in rows]),shape=np.array([r[5] for r in rows]),tr=np.array([float(r[6]) for r in rows]),line=np.array([r[7] for r in rows]),cell=np.array([r[8] for r in rows]),name=np.array([r[9] for r in rows]))
import os
b=load('base.tsv'); c=load('cells.tsv')
if os.environ.get('FLATS'):
    f_=load('flats.tsv'); c={k:np.concatenate([c[k],f_[k]]) for k in c}
A={k:np.concatenate([b[k],c[k]]) for k in b}
half=np.einsum('nij,nj->ni',np.abs(A['R']),A['S']/2)
lo=A['pos']-half; hi=A['pos']+half
A['lo'],A['hi']=lo,hi
X=float(open(D+'lots.txt').readline())
E=np.array([[float(x) for x in l.split()[:5]] for l in open(D+'edges.txt')])
def roaddist(x,z):
    x=np.atleast_1d(x);z=np.atleast_1d(z)
    out=np.full(len(x),1e9)
    d=E[:,2:4]-E[:,0:2]; L=np.linalg.norm(d,axis=1); d=d/L[:,None]
    for i in range(0,len(x),4000):
        px=x[i:i+4000,None]-E[None,:,0]; pz=z[i:i+4000,None]-E[None,:,1]
        t=np.clip(px*d[:,0]+pz*d[:,1],0,L); dist=np.hypot(px-t*d[:,0],pz-t*d[:,1])-E[None,:,4]
        out[i:i+4000]=dist.min(1)
    return out
S=A['S']
upright=np.abs(A['R'][:,1,1])>.99
mass=(A['shape']=='Block')&upright&(S[:,1]>12)&(np.minimum(S[:,0],S[:,2])>20)&(lo[:,1]<20)&(A['tr']<.9)
M=np.where(mass)[0]
if __name__=='__main__':
    print('parts',len(S),'masses',len(M),'from cells',sum(M>=len(b['S'])))
    print(collections.Counter(A['line'][M]).most_common(40))
