import json,sys,numpy as np
sys.path.insert(0,'/home/claude/tools'); import gltf
def rows(path,flip):
    j,b,P=gltf.prims(path)
    by={}
    for p in P:
        nm=p['names'][-1]
        if nm.startswith('J') or nm=='Armature': continue
        by.setdefault(nm,[]).append(p['v'])
    ref=np.concatenate(by['REF']); rc=(ref.min(0)+ref.max(0))/2; rs=(ref.max(0)-ref.min(0)).max()
    k=.2/rs; out=[]
    for nm,vs in by.items():
        v=np.concatenate(vs); c=(v.min(0)+v.max(0))/2; s=(v.max(0)-v.min(0))*k; d=(c-rc)*k
        if flip: d=d*np.array([-1,1,-1])
        out.append([nm,d[0],d[1],d[2],*s])
    out.sort(key=lambda r:r[0]!='REF'); return out
if __name__=='__main__':
    r=rows(sys.argv[1],True); print(r[:3])
