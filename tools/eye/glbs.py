"""Meshes with their real shape for tools/eye: the trees and the things of the kerb. add(line, T,U,C,M) answers True when it drew the part."""
import json,struct,numpy as np,cv2,os
D=os.path.dirname(os.path.abspath(__file__))+'/'
def load(f):
    b=open(f,'rb').read();n=struct.unpack('<I',b[12:16])[0];j=json.loads(b[20:20+n]);b=b[28+n:]
    def acc(i):
        a=j['accessors'][i];v=j['bufferViews'][a['bufferView']];dt={5126:np.float32,5125:np.uint32,5123:np.uint16}[a['componentType']];k={'SCALAR':1,'VEC3':3,'VEC2':2}[a['type']];o=v.get('byteOffset',0)+a.get('byteOffset',0);return np.frombuffer(b,dt,a['count']*k,o).reshape(-1,k)
    o={}
    for m in j['meshes']:
        p=m['primitives'][0];P=acc(p['attributes']['POSITION']).astype(float);o[m['name']]=(P,acc(p['attributes']['TEXCOORD_0']).astype(float),acc(p['indices']).ravel().reshape(-1,3).astype(int))
    v=j['bufferViews'][j['images'][0]['bufferView']];im=cv2.imdecode(np.frombuffer(b[v.get('byteOffset',0):v.get('byteOffset',0)+v['byteLength']],np.uint8),-1)
    if im.shape[2]==3:im=np.dstack([im,np.full(im.shape[:2],255,np.uint8)])
    return o,im
TREES={};PIC={}
for i,k in enumerate(('linden','plane','ash','fir')):
    o,im=load(D+k+'_snow.glb');cv2.imwrite(D+k+'.png',im);PIC[20+i]=D+k+'.png'
    for n,g in o.items():
        if n!='REF':TREES[(k,'far' in n)]=(g,20+i)
KERB,im=load(D+'street.glb');cv2.imwrite(D+'street.png',im);PIC[10]=D+'street.png'
SIZE={k:np.ptp(g[0],axis=0) for k,g in KERB.items() if k!='REF'}
def add(name,R,p,s,T,U,C,M):
    if name=='Kerb':
        k=min(SIZE,key=lambda k:np.abs(SIZE[k]-s).sum());g=KERB[k];m=10;c=[1,1,1,.55,.02,1,1]
    elif name=='Tree':
        q=s/s[1];best=None
        for k,(g,m) in TREES.items():
            z=np.ptp(g[0],axis=0);e=np.abs(z/z[1]-q).sum()
            if best is None or e<best[0]:best=(e,g,m)
        _,g,m=best;c=[1,1,1,.9,0,1,1]
    else:return False
    P,uv,F=g;lo,hi=P.min(0),P.max(0);W=((P-(lo+hi)/2)*s/(hi-lo)*[-1,1,-1])@R.T+p
    T.extend(W[F].reshape(-1,9));U.extend(uv[F].reshape(-1,6));C.extend([c]*len(F));M.extend([m]*len(F));return True
