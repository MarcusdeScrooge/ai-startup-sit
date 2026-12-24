"""Normalise a downloaded weapon glTF for Roblox without touching its materials/textures:
a new root node rotates/scales/moves the original scene so that the grip sits at the origin, the muzzle
points to -Z and the top to +Y; a small REF octahedron (0.2 studs) marks the origin and the scale."""
import json, struct, sys, numpy as np
sys.path.insert(0,'/home/claude/tools')
import gltf

def read_glb(path):
    b=open(path,'rb').read()
    _,_,_=struct.unpack('<III',b[:12])
    off=12; js=None; bin_=b''
    while off<len(b):
        ln,typ=struct.unpack('<II',b[off:off+8]); chunk=b[off+8:off+8+ln]; off+=8+ln
        if typ==0x4E4F534A: js=json.loads(chunk)
        elif typ==0x004E4942: bin_=chunk
    return js,bytearray(bin_)

def write_glb(path,js,bin_):
    while len(bin_)%4: bin_+=b'\0'
    jb=json.dumps(js,separators=(',',':')).encode()
    while len(jb)%4: jb+=b' '
    out=struct.pack('<III',0x46546C67,2,12+8+len(jb)+8+len(bin_))+struct.pack('<II',len(jb),0x4E4F534A)+jb+struct.pack('<II',len(bin_),0x004E4942)+bytes(bin_)
    open(path,'wb').write(out)

def frame(points,flip_len=None,flip_up=None,melee=False):
    lo,hi=points.min(0),points.max(0); ext=hi-lo
    order=np.argsort(-ext)          # length, height, width axes
    L,Hx,Wx=order
    p=points-(lo+hi)/2
    length=ext[L]
    # muzzle end: the end slice whose vertical extent is smaller (no grip / stock below it)
    s=p[:,L]
    a=p[s>length*.35]; b=p[s<-length*.35]
    ha=(a[:,Hx].max()-a[:,Hx].min()) if len(a) else 0
    hb=(b[:,Hx].max()-b[:,Hx].min()) if len(b) else 0
    muzzle=1 if ha<hb else -1
    if flip_len: muzzle=-muzzle
    end=a if muzzle==1 else b
    up=1 if (end[:,Hx].mean() if len(end) else 0)>0 else -1
    if flip_up: up=-up
    R=np.zeros((3,3))
    R[2,L]=-muzzle        # muzzle -> -Z
    R[1,Hx]=up            # top -> +Y
    x=np.cross(R[1],R[2]) # right-handed: X = Y x Z
    R[0]=x
    return R,(lo+hi)/2,length

def main(src,dst,target,flip_len=False,flip_up=False,melee=False,grip_frac=None,drop=()):
    js,bin_=read_glb(src)
    P=gltf.prims(src)[2]
    keep=[p for p in P if not any(k in p['names'][-1] for k in drop)]
    pts=np.concatenate([p['v'] for p in keep])
    if drop:
        for node in js['nodes']:
            nm=node.get('name','')
            if 'mesh' in node and any(k in nm for k in drop): del node['mesh']
        for m in js['meshes']:
            if any(k in m.get('name','') for k in drop): m['primitives']=m['primitives'][:0] or m['primitives']
    R,center,length=frame(pts,flip_len,flip_up,melee)
    k=target/length
    q=(pts-center)@R.T*k
    lo,hi=q.min(0),q.max(0)
    H=hi[1]-lo[1]
    if melee:
        grip=np.array([0,(lo[1]+hi[1])/2,hi[2]-(hi[2]-lo[2])*(grip_frac or .15)])
    else:
        low=q[q[:,1]<lo[1]+H*.45]
        rear=low[low[:,2]>lo[2]+(hi[2]-lo[2])*.25] if len(low) else q
        gz=np.median(rear[:,2]) if len(rear) else 0
        if grip_frac is not None: gz=hi[2]-(hi[2]-lo[2])*grip_frac
        grip=np.array([0,lo[1]+H*.62,gz])
    # matrix: x' = k*R*(x-center) - grip   (column-major for glTF)
    M=np.eye(4); M[:3,:3]=k*R; M[:3,3]=-k*R@center-grip
    roots=js['scenes'][js.get('scene',0)]['nodes']
    js['nodes'].append({'name':'NYDRoot','matrix':[float(v) for v in M.T.flatten()],'children':roots})
    rootIndex=len(js['nodes'])-1
    # REF octahedron (0.2 studs) at the origin
    v=np.array([[.1,0,0],[-.1,0,0],[0,.1,0],[0,-.1,0],[0,0,.1],[0,0,-.1]],np.float32)
    f=np.array([[0,2,4],[2,1,4],[1,3,4],[3,0,4],[2,0,5],[1,2,5],[3,1,5],[0,3,5]],np.uint16).flatten()
    while len(bin_)%4: bin_+=b'\0'
    vo=len(bin_); bin_+=v.tobytes(); io=len(bin_); bin_+=f.tobytes()
    js['buffers'][0]['byteLength']=len(bin_)
    bv=len(js['bufferViews'])
    js['bufferViews']+= [{'buffer':0,'byteOffset':vo,'byteLength':v.nbytes,'target':34962},{'buffer':0,'byteOffset':io,'byteLength':f.nbytes,'target':34963}]
    ac=len(js['accessors'])
    js['accessors']+= [{'bufferView':bv,'componentType':5126,'count':6,'type':'VEC3','min':[-.1,-.1,-.1],'max':[.1,.1,.1]},
                       {'bufferView':bv+1,'componentType':5123,'count':len(f),'type':'SCALAR'}]
    js.setdefault('materials',[]).append({'name':'REF','pbrMetallicRoughness':{'baseColorFactor':[1,0,1,1]}})
    js['meshes'].append({'name':'REF','primitives':[{'attributes':{'POSITION':ac},'indices':ac+1,'material':len(js['materials'])-1}]})
    js['nodes'].append({'name':'REF','mesh':len(js['meshes'])-1})
    js['scenes'][js.get('scene',0)]['nodes']=[rootIndex,len(js['nodes'])-1]
    write_glb(dst,js,bin_)
    final=(pts-center)@R.T*k-grip
    np.save(dst+'.npy',final[::max(1,len(final)//6000)])
    return final

if __name__=='__main__':
    main(sys.argv[1],sys.argv[2],float(sys.argv[3]))
