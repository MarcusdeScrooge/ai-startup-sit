"""R153: a picture of a quarter from its plan (tools/map/plan.luau) and the baked models, with a sun and shadows, to see it before it is in the game.
python3 city.py out.jpg "eye x,y,z" "to x,y,z" fov plan.json [plan.json ...]"""
import sys,json,math,os,struct,io; A=sys.argv[1:]; sys.argv=['x']; sys.path[:0]=['/home/claude/rooms']
import numpy as np,cv2
from room import L_,c32,F32,unit
D='/home/claude/rooms/out/'; COL=dict(Walk='9a958c',Belt='5c6b36',End='8d8579',Road='45474b',Lawn='66763f',Yard='66655f',Sand='cdb98c',Dock='77746e',Land='66763f',Water='38586a',Plaza='8b8882',Wood='8f6b47',Rail='8d8579',Dirt='7a6a50',Quay='8a857a',Path='9a948a',Court='4f6e62',Alley='55575a',Lot='6a6d70',Asph='45474b')
def glb(path):
    b=open(path,'rb').read(); n=struct.unpack('<I',b[12:16])[0]; j=json.loads(b[20:20+n]); bn=b[28+n:]; out=[]
    def acc(i): a=j['accessors'][i]; v=j['bufferViews'][a['bufferView']]; o=v.get('byteOffset',0)+a.get('byteOffset',0); t={5123:np.uint16,5125:np.uint32,5126:np.float32,5121:np.uint8}[a['componentType']]; k={'SCALAR':1,'VEC2':2,'VEC3':3,'VEC4':4}[a['type']]; return np.frombuffer(bn,t,a['count']*k,o).reshape(a['count'],k)
    pic=[]
    for im in j.get('images',[]): v=j['bufferViews'][im['bufferView']]; pic.append(cv2.imdecode(np.frombuffer(bn,np.uint8,v['byteLength'],v.get('byteOffset',0)),1)[...,::-1])
    ref=None
    for nd in j['nodes']:
        if 'mesh' not in nd: continue
        T=np.array(nd.get('translation',[0,0,0]),float); S=np.array(nd.get('scale',[1,1,1]),float)
        for p in j['meshes'][nd['mesh']]['primitives']:
            P=acc(p['attributes']['POSITION'])*S+T; I=acc(p['indices']).ravel().reshape(-1,3); uv=acc(p['attributes']['TEXCOORD_0']) if 'TEXCOORD_0' in p['attributes'] else np.zeros((len(P),2)); m=j['materials'][p['material']] if 'material' in p else {}; tx=m.get('pbrMetallicRoughness',{}).get('baseColorTexture',{}).get('index'); img=j['textures'][tx]['source'] if tx is not None else None; out.append((nd.get('name',''),P,I,uv,img))
    return out,pic
LIB={}
def lib(k):
    if k in LIB: return LIB[k]
    f=[x for x in (D+'pk_'+k+'.glb',D+'rw_'+k+'.glb',D+k+'.glb') if os.path.exists(x)]+[x for x in [] ]; g,pic=glb(f[0]); ref=[q for q in g if q[0].startswith('REF')]; s=1.
    if ref: h=ref[0][1]; s=.2/(h[:,1].max()-h[:,1].min()); 
    LIB[k]=([(P*s,I,uv,img) for n,P,I,uv,img in g if not n.startswith('REF')],pic); return LIB[k]
V=[];U=[];G=[];PG=[];C=[]
def add(P,I,uv=None,page=-1,col=(1,1,1)):
    t=P[I]; V.append(t.reshape(-1,9)); U.append(uv[I] if uv is not None else np.zeros((len(I),3,2))); G.append(np.full(len(I),page)); C.append(np.tile(np.array(col,float),(len(I),1)))
def hexc(h): return np.array([int(h[i:i+2],16) for i in (0,2,4)])/255.
def box(cf,s,col):
    c=np.array([[x,y,z] for x in(-.5,.5) for y in(-.5,.5) for z in(-.5,.5)])*np.array(s); p=c@cf[1].T+cf[0]; f=np.array([t for a,b,d,e in[(0,1,3,2),(4,6,7,5),(0,4,5,1),(2,3,7,6),(0,2,6,4),(1,5,7,3)] for t in((a,b,d),(a,d,e))]); add(p,f,None,-1,hexc(col))
def cf(a): return np.array(a[:3]),np.array(a[3:12]).reshape(3,3)
def tree(x,y,z,h,kind,rng):
    n=7; col=hexc(['4f6b35','5d7a3b','6b7f3c','3f5a34','7f7f38'][rng.integers(5)]) if kind!='fir' else hexc('33503a'); a=np.linspace(0,2*np.pi,n+1)[:-1]
    if kind=='fir': ring=[(0.,.02),(.24,.16),(.05,1.)]
    else: ring=[(.03,.0),(.03,.28),(.30,.4),(.36,.62),(.24,.88),(.02,1.)]
    P=np.concatenate([np.stack([x+np.cos(a+k*.4)*r*h*rng.uniform(.85,1.12),np.full(n,y+q*h),z+np.sin(a+k*.4)*r*h],1) for k,(r,q) in enumerate(ring)]); I=[]
    for k in range(len(ring)-1):
        for i in range(n): i2=(i+1)%n; I+=[(k*n+i,k*n+i2,(k+1)*n+i),(k*n+i2,(k+1)*n+i2,(k+1)*n+i)]
    add(P,np.array(I),None,-1,col)
def main():
    out,eye,to,fov=A[0],np.array([float(v) for v in A[1].split(',')]),np.array([float(v) for v in A[2].split(',')]),float(A[3]); rng=np.random.default_rng(3); pages=[]
    for f in A[4:]:
        d=json.load(open(f)); off={}
        for g in d['ground']: box(cf(g['cf']),g['s'],g.get('c') or COL.get(g['k'],'8a857c'))
        for h in d['houses']:
            m,pic=lib(h.get('file') or h['k']); key=h.get('file') or h['k']
            if key not in off: off[key]=len(pages); pages.extend(pic)
            p,R=cf(h['cf'])
            for P,I,uv,img in m: add(P@R.T+p,I,uv,off[key]+img if img is not None else -1)
        for t in d.get('trees') or []: tree(t[0],t[1],t[2],t[3],t[4] if len(t)>4 else 'linden',rng)
    v=c32(np.concatenate(V)); u=np.concatenate(U); g=np.concatenate(G); c=np.concatenate(C); vs=L_.rt_new(v.ctypes.data,len(v),c32(np.ones(len(v)),np.int32).ctypes.data)
    W,H=1600,900; z=unit(to-eye); x=unit(np.cross(z,[0,1,0])); y=np.cross(x,z); t=math.tan(math.radians(fov/2)); a,b=np.meshgrid((np.arange(W*2)+.5)/W-1,1-(np.arange(H*2)+.5)/H); d=unit(z+x*(a*t*W/H)[...,None]+y*(b*t)[...,None]).reshape(-1,3)
    def trace(o,d): o,d=c32(o),c32(d); i=np.empty(len(d),np.int32); tt=np.empty(len(d),F32); w=np.empty((len(d),2),F32); L_.rt_trace(vs,o.ctypes.data,d.ctypes.data,None,len(d),0,i.ctypes.data,tt.ctypes.data,w.ctypes.data); return i,tt,w
    sky=np.array([.62,.74,.86])*(1-np.clip(d[:,1:2],0,1))+np.array([.28,.48,.75])*np.clip(d[:,1:2],0,1)+.12*np.exp(-np.abs(d[:,1:2])*9); im=sky.copy(); i,tt,w=trace(np.broadcast_to(eye,d.shape),d); ok=i>=0; j=i[ok]; ww=w[ok]; q=u[j]; m=q[:,0]*(1-ww[:,:1]-ww[:,1:])+q[:,1]*ww[:,:1]+q[:,2]*ww[:,1:]; col=c[j].copy(); pg=g[j]
    for k in np.unique(pg):
        if k<0: continue
        s=pg==k; P=pages[k]; S=P.shape; col[s]=P[np.clip((m[s,1]%1*S[0]).astype(int),0,S[0]-1),np.clip((m[s,0]%1*S[1]).astype(int),0,S[1]-1)]/255.
    T=v.reshape(-1,3,3)[j]; n=np.cross(T[:,1]-T[:,0],T[:,2]-T[:,0]); n=unit(n); n*=np.where((n*d[ok]).sum(1)>0,-1,1)[:,None]; hit=eye+d[ok]*tt[ok][:,None]; sun=unit(np.array([-.5,.72,.48])); si,_,_=trace(hit+n*.15+sun*.1,np.broadcast_to(sun,hit.shape)); lit=(si<0)*np.clip((n*sun).sum(1),0,1)
    shade=(.52+.14*n[:,1])[:,None]*np.array([.9,.97,1.08])+lit[:,None]*np.array([.78,.70,.56]); col=np.clip(col**1.02*shade,0,1); fog=1-np.exp(-tt[ok]/5200.); col=col*(1-fog[:,None])+np.array([.70,.79,.88])*fog[:,None]; im[ok]=col
    im=cv2.resize((np.clip(im,0,1)*255).astype(np.uint8).reshape(H*2,W*2,3),(W,H),interpolation=cv2.INTER_AREA); cv2.imwrite(out,im[...,::-1],[1,88]); print(out,len(v),'triangles')
main()
