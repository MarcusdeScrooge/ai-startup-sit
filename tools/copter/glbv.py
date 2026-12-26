import json,struct,subprocess,numpy as np,cv2,os
HERE=os.path.dirname(os.path.abspath(__file__))
def load(path,skip=lambda n:n=='REF'):
    d=open(path,'rb').read();n=struct.unpack('<I',d[12:16])[0];j=json.loads(d[20:20+n]);b=d[20+n+8:]
    def acc(i):
        a=j['accessors'][i];v=j['bufferViews'][a['bufferView']];o=v.get('byteOffset',0)+a.get('byteOffset',0);t={5126:'<f4',5125:'<u4',5123:'<u2',5121:'u1',5122:'<i2'}[a['componentType']];k={'VEC4':4,'VEC3':3,'VEC2':2,'SCALAR':1}[a['type']]
        s=v.get('byteStride');sz=np.dtype(t).itemsize*k
        if s and s!=sz: r=np.stack([np.frombuffer(b,t,k,o+s*q) for q in range(a['count'])])
        else: r=np.frombuffer(b,t,a['count']*k,o).reshape(-1,k)
        r=r.astype(np.float32) if t!='<u4' and a['type']!='SCALAR' else r
        if a.get('normalized'): r=r/{5121:255,5123:65535,5122:32767}[a['componentType']]
        return r
    tex=[]
    for im in j.get('images',[]):
        v=j['bufferViews'][im['bufferView']];a=cv2.imdecode(np.frombuffer(b,np.uint8,v['byteLength'],v.get('byteOffset',0)),cv2.IMREAD_UNCHANGED)
        if a.ndim==2:a=cv2.cvtColor(a,cv2.COLOR_GRAY2BGR)
        if a.shape[2]==3:a=cv2.cvtColor(a,cv2.COLOR_BGR2BGRA)
        tex.append(cv2.cvtColor(a.astype(np.uint8),cv2.COLOR_BGRA2RGBA))
    out=[]
    def mat(nd):
        if 'matrix' in nd:return np.array(nd['matrix']).reshape(4,4).T
        M=np.eye(4);
        if 'rotation' in nd:
            x,y,z,w=nd['rotation'];M[:3,:3]=[[1-2*(y*y+z*z),2*(x*y-z*w),2*(x*z+y*w)],[2*(x*y+z*w),1-2*(x*x+z*z),2*(y*z-x*w)],[2*(x*z-y*w),2*(y*z+x*w),1-2*(x*x+y*y)]]
        if 'scale' in nd:M[:3,:3]=M[:3,:3]*np.array(nd['scale'])
        if 'translation' in nd:M[:3,3]=nd['translation']
        return M
    def walk(i,P):
        nd=j['nodes'][i];M=P@mat(nd)
        if 'mesh' in nd:
            me=j['meshes'][nd['mesh']];name=nd.get('name') or me.get('name') or '?'
            if not skip(name):
                for p in me['primitives']:
                    if p.get('mode',4)!=4: continue
                    V=acc(p['attributes']['POSITION'])@M[:3,:3].T+M[:3,3];F=acc(p['indices']).astype(int).reshape(-1,3) if 'indices' in p else np.arange(len(V)).reshape(-1,3)
                    Nn=acc(p['attributes']['NORMAL'])@M[:3,:3].T if 'NORMAL' in p['attributes'] else None
                    if Nn is None:
                        fn=np.cross(V[F[:,1]]-V[F[:,0]],V[F[:,2]]-V[F[:,0]]);Nt=np.repeat(fn[:,None],3,1)
                    else: Nt=Nn[F]
                    U=acc(p['attributes']['TEXCOORD_0']) if 'TEXCOORD_0' in p['attributes'] else np.zeros((len(V),2))
                    m=j['materials'][p['material']] if 'material' in p else {};pb=m.get('pbrMetallicRoughness',{});c=pb.get('baseColorFactor',[1,1,1,1]);t=pb.get('baseColorTexture');ti=j['textures'][t['index']]['source'] if t else -1
                    if m.get('alphaMode','OPAQUE')=='OPAQUE':c=list(c[:3])+[1]
                    out.append(dict(name=name,T=V[F],N=Nt,U=U[F],c=c,tex=ti,mat=m.get('name','')))
        for q in nd.get('children',[]):walk(q,M)
    for r in j['scenes'][j.get('scene',0)]['nodes']:walk(r,np.eye(4))
    return out,tex
def view(parts,tex,yaw,pitch,W=900,H=520,center=None,scale=None,persp=None):
    a,b=np.radians(yaw),np.radians(pitch);R=np.array([[1,0,0],[0,np.cos(b),-np.sin(b)],[0,np.sin(b),np.cos(b)]])@np.array([[np.cos(a),0,np.sin(a)],[0,1,0],[-np.sin(a),0,np.cos(a)]])
    A=np.concatenate([p['T'].reshape(-1,3) for p in parts])
    if persp is not None: # eye, fov scale
        eye,f=persp
    else:
        q=A@R.T;mn,mx=q.min(0),q.max(0);center=(mn+mx)/2 if center is None else center;scale=.92*min(W/(mx-mn)[0],H/(mx-mn)[1]) if scale is None else scale
    rows=[]
    for p in parts:
        if persp is not None:
            t=(p['T']-eye)@R.T;ok=(t[:,:,2]<-.05).all(1);t=t[ok];w=-t[:,:,2];sx=t[:,:,0]/w*f+W/2;sy=H/2-t[:,:,1]/w*f;sz=1/w;NN=p['N'][ok];UU=p['U'][ok]
        else:
            t=p['T']@R.T;sx=(t[:,:,0]-center[0])*scale+W/2;sy=H/2-(t[:,:,1]-center[1])*scale;sz=t[:,:,2];NN=p['N'];UU=p['U']
        n=len(t)
        if n==0:continue
        c=np.array(p['c'],np.float32);c[:3]=c[:3]**(1/2.2)
        rows.append(np.concatenate([np.stack([sx,sy,sz],-1).reshape(n,9),UU.reshape(n,6),(NN@R.T).reshape(n,9),np.tile(np.append(c,p['tex']),(n,1))],1).astype(np.float32))
    M=np.concatenate(rows);blob=b''.join(struct.pack('<ii',x.shape[1],x.shape[0])+x.tobytes() for x in tex)+M.tobytes()
    o=subprocess.run([HERE+'/zt',str(W),str(H),str(len(M)),str(len(tex))],input=blob,capture_output=True).stdout
    return cv2.cvtColor(np.frombuffer(o,np.uint8).reshape(H,W,3),cv2.COLOR_RGB2BGR).copy()
