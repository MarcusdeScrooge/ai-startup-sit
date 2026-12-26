# which single parts carry a back sheet right under their own or a neighbour's front: leave exactly those one-sided
import holes,glob,os,numpy as np
from scipy.spatial import cKDTree
def cats(n):
    P,_=holes.prep('cars/%s.glb'%n);painted=any(p['cat']=='P' for p in P)
    P=[p for p in P if p['cat'] not in 'GJV' and not(painted and p['cat']=='N')]
    C=[];Nn=[];I=[];A=[]
    for i,p in enumerate(P):
        t=p['T'];c=t.mean(1);n_=np.cross(t[:,1]-t[:,0],t[:,2]-t[:,0]);a=np.linalg.norm(n_,axis=1);ok=a>1e-5
        C.append(c[ok]);Nn.append(n_[ok]/a[ok,None]);I.append(np.full(ok.sum(),i));A.append(a[ok]/2)
    C,Nn,I,A=map(np.concatenate,(C,Nn,I,A));T=cKDTree(C)
    d,j=T.query(C,k=8,distance_upper_bound=.12)
    # twin: neighbour triangle facing the other way, lying within .03 along the normal
    tw=np.zeros(len(C),bool);
    for k in range(1,8):
        o=np.isfinite(d[:,k]);q=j[o,k];dn=np.abs(((C[q]-C[o])*Nn[o]).sum(1));w=((Nn[q]*Nn[o]).sum(1)<-.9)&(dn<.03);tw[np.where(o)[0][w]]=True
    out=[]
    for i,p in enumerate(P):
        m=I==i;s=A[m].sum()
        if s>0:out.append((A[m&tw].sum()/s,s,p['name']))
    return sorted(out,reverse=True)
if __name__=='__main__':
    for n in ('wraith_v3','torvane_v3','kaveria_v3','challenger_v3','maywald_v3','gclass_v3'):
        print(n,[(round(a,2),round(s),q) for a,s,q in cats(n) if a>.25 and s>.5][:14])
