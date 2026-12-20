import numpy as np
def islands(v,f,tol=1e-4):
    """Connected components of triangles sharing (welded) vertex positions. Returns label per triangle."""
    key=np.round(v/tol).astype(np.int64)
    _,weld=np.unique(key,axis=0,return_inverse=True); weld=weld.reshape(-1)
    fw=weld[f]
    parent=np.arange(fw.max()+1)
    def find(a):
        while parent[a]!=a:
            parent[a]=parent[parent[a]]; a=parent[a]
        return a
    for t in fw:
        r0=find(t[0])
        for x in t[1:]:
            r=find(x)
            if r!=r0: parent[r]=r0
    roots=np.array([find(t[0]) for t in fw])
    _,lab=np.unique(roots,return_inverse=True)
    return lab
