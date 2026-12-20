import numpy as np
def split(v,f,n,axis,val,region=None):
    """Split triangles crossing the plane coord[axis]=val (optionally only those whose centroid passes region(c)).
    Returns new v,f,n with straight edges along the plane."""
    a=v[f][:,:,axis]-val
    cross=(a.min(1)<-1e-6)&(a.max(1)>1e-6)
    if region is not None: cross&=region(v[f].mean(1))
    if not cross.any(): return v,f,n
    V=list(v); N=None if n is None else list(n); keep=f[~cross].tolist(); out=[]
    def lerp(i,j):
        t=(val-v[i][axis])/(v[j][axis]-v[i][axis])
        p=v[i]+(v[j]-v[i])*t; V.append(p)
        if N is not None:
            q=n[i]+(n[j]-n[i])*t; q=q/(np.linalg.norm(q)+1e-12); N.append(q)
        return len(V)-1
    for tri in f[cross]:
        poly=list(tri); side=[v[k][axis]-val for k in poly]
        pos=[];neg=[]
        for k in range(3):
            i,j=poly[k],poly[(k+1)%3]; si,sj=side[k],side[(k+1)%3]
            (pos if si>=0 else neg).append(i)
            if (si>0 and sj<0) or (si<0 and sj>0):
                m=lerp(i,j); pos.append(m); neg.append(m)
        for pg in (pos,neg):
            for k in range(1,len(pg)-1): out.append([pg[0],pg[k],pg[k+1]])
    V=np.array(V); F=np.array(keep+out,np.int64)
    return V,F,(None if N is None else np.array(N))
