"""Minimal glTF-binary reader: world-space triangles per primitive with node names and materials."""
import json,struct,numpy as np
CT={5120:np.int8,5121:np.uint8,5122:np.int16,5123:np.uint16,5125:np.uint32,5126:np.float32}
NC={'SCALAR':1,'VEC2':2,'VEC3':3,'VEC4':4,'MAT4':16}
def load(path):
    d=open(path,'rb').read()
    jl=struct.unpack('<I',d[12:16])[0]; j=json.loads(d[20:20+jl]); off=20+jl
    bl=struct.unpack('<I',d[off:off+4])[0]; bin_=d[off+8:off+8+bl]
    return j,bin_
def acc(j,b,i):
    a=j['accessors'][i]; bv=j['bufferViews'][a['bufferView']]
    n=NC[a['type']]; dt=np.dtype(CT[a['componentType']])
    start=bv.get('byteOffset',0)+a.get('byteOffset',0); stride=bv.get('byteStride',0)
    if stride and stride!=dt.itemsize*n:
        raw=np.frombuffer(b,np.uint8,count=stride*(a['count']-1)+dt.itemsize*n,offset=start)
        out=np.lib.stride_tricks.as_strided(raw,(a['count'],dt.itemsize*n),(stride,1)).copy().view(dt).reshape(a['count'],n)
    else:
        out=np.frombuffer(b,dt,count=a['count']*n,offset=start).reshape(a['count'],n)
    if a.get('normalized'):
        out=out.astype(np.float32)/np.iinfo(dt).max
    return out
def mat4(node):
    if 'matrix' in node: return np.array(node['matrix']).reshape(4,4).T
    t=np.array(node.get('translation',[0,0,0])); r=node.get('rotation',[0,0,0,1]); s=np.array(node.get('scale',[1,1,1]))
    x,y,z,w=r
    R=np.array([[1-2*(y*y+z*z),2*(x*y-z*w),2*(x*z+y*w)],[2*(x*y+z*w),1-2*(x*x+z*z),2*(y*z-x*w)],[2*(x*z-y*w),2*(y*z+x*w),1-2*(x*x+y*y)]])
    M=np.eye(4); M[:3,:3]=R*s; M[:3,3]=t; return M
def walk(j):
    """yield (node_index, path_names, world_matrix) for every node with a mesh"""
    scene=j['scenes'][j.get('scene',0)]
    stack=[(n,np.eye(4),[]) for n in scene['nodes']]
    while stack:
        n,P,names=stack.pop()
        node=j['nodes'][n]; M=P@mat4(node); nm=names+[node.get('name','')]
        if 'mesh' in node: yield n,nm,M
        for c in node.get('children',[]): stack.append((c,M,nm))
def prims(path):
    j,b=load(path); out=[]
    for n,names,M in walk(j):
        mesh=j['meshes'][j['nodes'][n]['mesh']]
        for pi,p in enumerate(mesh['primitives']):
            if p.get('mode',4)!=4: continue
            v=acc(j,b,p['attributes']['POSITION']).astype(np.float64)
            v=(np.c_[v,np.ones(len(v))]@M.T)[:,:3]
            f=acc(j,b,p['indices']).reshape(-1,3).astype(np.int64) if 'indices' in p else np.arange(len(v)).reshape(-1,3)
            f=f[(f[:,0]!=f[:,1])&(f[:,1]!=f[:,2])&(f[:,0]!=f[:,2])]
            if len(f)==0: continue      # a part emptied by tools/debadge.py
            m=p.get('material'); mname=j['materials'][m].get('name','') if m is not None else ''
            out.append({'node':n,'names':names,'mesh':mesh.get('name',''),'prim':pi,'v':v,'f':f,'mat':m,'matname':mname,'M':M,'p':p})
    return j,b,out
