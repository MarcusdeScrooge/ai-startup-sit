"""Light traffic versions of the prepared cars: vertex-clustered to a few thousand triangles, merged into
paint zones (side x front/middle/rear), glass, dark trim, lamps and four static wheels. Same naming as carprep."""
import sys,numpy as np; sys.path.insert(0,'/home/claude/tools'); import gltf,carprep
def cluster(v,f,cell):
    q=np.round(v/cell).astype(np.int64)
    key,inv=np.unique(q,axis=0,return_inverse=True)
    inv=inv.reshape(-1)
    nv=np.zeros((len(key),3)); cnt=np.zeros(len(key))
    np.add.at(nv,inv,v); np.add.at(cnt,inv,1); nv/=cnt[:,None]
    nf=inv[f]
    ok=(nf[:,0]!=nf[:,1])&(nf[:,1]!=nf[:,2])&(nf[:,0]!=nf[:,2])
    nf=nf[ok]
    nf=np.unique(np.sort(nf,axis=1),axis=0,return_index=True)[1]
    return nv,inv[f][ok][np.sort(nf)]
def normals(v,f):
    n=np.zeros_like(v); fn=np.cross(v[f[:,1]]-v[f[:,0]],v[f[:,2]]-v[f[:,0]])
    for k in range(3): np.add.at(n,f[:,k],fn)
    return n/(np.linalg.norm(n,axis=1,keepdims=True)+1e-9)
def lod(src,out,cell=0.3):
    j,b,P=gltf.prims(src); groups={}
    for p in P:
        name=p['names'][-1]
        if name=='REF': continue
        hexc=name.split('_')[-1]
        if name.startswith('W'):
            key=name[:4]+'_'+hexc        # WFRT_xxxxxx
        else:
            cat=name[0]
            cen=p['v'][p['f']].reshape(-1,3).mean(0)
            if cat=='P':
                ix=int(cen[0]>0); iz=0 if cen[2]<-3 else 2 if cen[2]>3 else 1
                key=f"P{ix}{iz}00_{hexc}"
            elif cat=='I': continue     # interiors are invisible at traffic distance
            else: key=f"{cat}0000_{hexc}"
        g=groups.setdefault(key,[[],[]]); off=sum(len(x) for x in g[0])
        g[0].append(p['v']); g[1].append(p['f']+off)
    merged={}; tris=0
    for key,(vs,fs) in groups.items():
        v=np.concatenate(vs); f=np.concatenate(fs)
        c=cell*(0.6 if key[0] in 'LRAG' else 1)
        v2,f2=cluster(v,f,c)
        if len(f2)<4: continue
        used=np.unique(f2); remap=-np.ones(len(v2),np.int64); remap[used]=np.arange(len(used))
        v3=v2[used]; f3=remap[f2]
        hexc=key.split('_')[-1]; col=np.array([int(hexc[i:i+2],16)/255 for i in (0,2,4)])
        merged[key]=(v3,f3,normals(v3,f3),col); tris+=len(f3)
    o=0.1; rv=np.array([[o,0,0],[-o,0,0],[0,o,0],[0,-o,0],[0,0,o],[0,0,-o]])
    rf=np.array([[0,2,4],[2,1,4],[1,3,4],[3,0,4],[2,0,5],[1,2,5],[3,1,5],[0,3,5]])
    merged['REF']=(rv,rf,rv/o,(1,1,1))
    carprep.write(out,merged)
    return len(merged),tris
if __name__=='__main__':
    for n in sys.argv[1:]: print(n,lod(f'/home/claude/cars/{n}.glb',f'/home/claude/cars/{n}_lod.glb'))
