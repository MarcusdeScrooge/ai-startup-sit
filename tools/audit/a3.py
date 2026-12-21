from audit import *
E7=np.array([[float(x) for x in l.split()] for l in open(D+'edges.txt')])
def rd(x,z,col=6,k=None):
    ed=E7 if k is None else E7[E7[:,5]==k]
    d=ed[:,2:4]-ed[:,0:2]; L=np.linalg.norm(d,axis=1); d=d/L[:,None]; out=np.empty(len(x))
    for i in range(0,len(x),20000):
        px=x[i:i+20000,None]-ed[None,:,0]; pz=z[i:i+20000,None]-ed[None,:,1]
        t=np.clip(px*d[:,0]+pz*d[:,1],0,L); out[i:i+20000]=(np.hypot(px-t*d[:,0],pz-t*d[:,1])-ed[None,:,col]).min(1)
    return out
C_=A['pos']; near=np.abs(C_[:,0]-X)<2800
# 1. solid things standing in the carriageway
low=near&(hi[:,1]>.75)&(lo[:,1]<9)&(A['tr']<.95)
s=np.where(low)[0]
# nearest point of the footprint to the road: sample 4 corners and centre
best=np.full(len(s),1e9)
for fx,fz in ((0,0),(1,1),(1,-1),(-1,1),(-1,-1)):
    best=np.minimum(best,rd(C_[s,0]+fx*half[s,0]*.98,C_[s,2]+fz*half[s,2]*.98))
bad=s[best<-.8]; c=collections.Counter(A['line'][bad]); print('IN ROAD',len(bad))
for k,n in c.most_common(22):
    i=[q for q in bad if A['line'][q]==k][0]; print(' ',k,n,(C_[i]-[X,0,0]).round(1),S[i].round(1),'depth %.1f'%best[list(s).index(i)],A['cell'][i])
# 2. props swallowed by buildings
Mi=[i for i in M if abs(C_[i][0]-X)<2800]
small=near&(lo[:,1]<8)&(hi[:,1]>.5)&(hi[:,1]<40)&(np.maximum(half[:,0],half[:,2])<8)&(A['tr']<.95)
sm=np.where(small)[0]; cnt=collections.Counter(); ex={}
for i in Mi:
    ins=sm[(C_[sm,0]-half[sm,0]*.6>lo[i][0]+1.5)&(C_[sm,0]+half[sm,0]*.6<hi[i][0]-1.5)&(C_[sm,2]-half[sm,2]*.6>lo[i][2]+1.5)&(C_[sm,2]+half[sm,2]*.6<hi[i][2]-1.5)&(C_[sm,1]>lo[i][1])]
    for q in ins:
        if A['line'][q][0]!='V': cnt[A['line'][q]]+=1; ex.setdefault(A['line'][q],(C_[q]-[X,0,0]).round(1))
print('INSIDE BUILDINGS',sum(cnt.values()))
for k,n in cnt.most_common(22): print(' ',k,n,ex[k])
# 3. overlapping buildings of the playable part
n=0
for a in range(len(Mi)):
    for b_ in range(a+1,len(Mi)):
        i,j=Mi[a],Mi[b_]
        if C_[i][2]<-40 or C_[j][2]<-40 or 'V' in A['line'][i]+A['line'][j]: continue
        ox=min(hi[i][0],hi[j][0])-max(lo[i][0],lo[j][0]); oz=min(hi[i][2],hi[j][2])-max(lo[i][2],lo[j][2])
        if ox>1 and oz>1 and not (np.hypot(*(C_[i]-C_[j])[[0,2]])<25 and A['line'][i]==A['line'][j]): n+=1; print('OVERLAP',A['line'][i],A['line'][j],round(ox),round(oz),(C_[i]-[X,0,0]).round(),(C_[j]-[X,0,0]).round())
