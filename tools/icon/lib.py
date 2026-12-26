import numpy as np,json,struct,io,subprocess,cv2
from PIL import Image
class Scene:
    def __init__(s): s.P=[];s.N=[];s.U=[];s.I=[];s.M=[];s.X=[];s.L=[]
    def mat(s,col,rough=.5,metal=0,coat=0,alpha=1,em=(0,0,0),type=0,tex=-1): s.M.append((*col,rough,metal,coat,alpha,*em,type,tex)); return len(s.M)-1
    def tex(s,im): s.X.append(np.asarray(im.convert('RGB'),np.uint8)); return len(s.X)-1
    def tri(s,P,N,U,m):
        s.P.append(P.astype(np.float32)); s.N.append(N.astype(np.float32)); s.U.append((U if U is not None else np.zeros((len(P),3,2))).astype(np.float32)); s.I.append(np.full(len(P),m,np.int32) if np.isscalar(m) else m)
    def mesh(s,vt,f,n,m,uv=None,X=None):
        if X is not None: vt=vt@X[:3,:3].T+X[:3,3]; n=n@np.linalg.inv(X[:3,:3]); n/=np.linalg.norm(n,axis=1,keepdims=True)+1e-9
        s.tri(vt[f],n[f],uv[f] if uv is not None else None,m)
    def box(s,lo,hi,m):
        lo=np.array(lo,float);hi=np.array(hi,float);P=[];N=[]
        for a in range(3):
            for sg in(0,1):
                b,c=(a+1)%3,(a+2)%3;q=[]
                for x,y in((0,0),(1,0),(1,1),(0,1)):
                    p=np.zeros(3);p[a]=(lo,hi)[sg][a];p[b]=(lo,hi)[x][b];p[c]=(lo,hi)[y][c];q.append(p)
                n=np.zeros(3);n[a]=2*sg-1
                P+=[[q[0],q[1],q[2]],[q[0],q[2],q[3]]];N+=[[n]*3]*2
        s.tri(np.array(P),np.array(N),None,m)
    def light(s,p,r,c,dir=(0,0,-1),cosA=-2): s.L.append((*p,r,*c,*dir,cosA))
    def write(s,fn,sky,cam,look,fov,aper,focus,sund,sunc,sunr,fogd,fogc):
        P=np.concatenate(s.P);N=np.concatenate(s.N);U=np.concatenate(s.U);I=np.concatenate(s.I);n=len(P)
        a=np.zeros(n,np.dtype([('p','f4',9),('n','f4',9),('u','f4',6),('m','i4'),('z','i4')]));a['p']=P.reshape(n,9);a['n']=N.reshape(n,9);a['u']=U.reshape(n,6);a['m']=I
        sd=np.array(sund,float);sd/=np.linalg.norm(sd)
        with open(fn,'wb') as f:
            f.write(struct.pack('4i',n,len(s.M),len(s.X),len(s.L)));f.write(a.tobytes())
            for m in s.M:f.write(struct.pack('10f2i',*m))
            for x in s.X:f.write(struct.pack('2i',x.shape[1],x.shape[0]));f.write(x.tobytes())
            for l in s.L:f.write(struct.pack('11f',*l))
            f.write(struct.pack('2i',sky.shape[1],sky.shape[0]));f.write(sky.astype(np.float32).tobytes())
            f.write(struct.pack('3f3f3f',*cam,*look,fov,aper,focus));f.write(struct.pack('3f3ff',*sd,*sunc,sunr));f.write(struct.pack('f3f',fogd,*fogc))
        return n
CT={5120:'i1',5121:'u1',5122:'i2',5123:'u2',5125:'u4',5126:'f4'};NC={'SCALAR':1,'VEC2':2,'VEC3':3,'VEC4':4,'MAT4':16}
def load(fn):
    b=open(fn,'rb').read();n=struct.unpack('<I',b[12:16])[0];j=json.loads(b[20:20+n]);bn=b[28+n:]
    def acc(i):
        a=j['accessors'][i];bv=j['bufferViews'][a['bufferView']];o=bv.get('byteOffset',0)+a.get('byteOffset',0);dt=np.dtype(CT[a['componentType']]);k=NC[a['type']];st=bv.get('byteStride',0)
        if st and st!=dt.itemsize*k: x=np.stack([np.frombuffer(bn,dt,k,o+q*st) for q in range(a['count'])])
        else: x=np.frombuffer(bn,dt,a['count']*k,o).reshape(-1,k)
        return x.astype(np.float64)/(np.iinfo(dt).max if a.get('normalized') else 1) if dt.kind=='f' or a.get('normalized') else x
    out=[]
    def rec(i,X):
        q=j['nodes'][i]
        if 'matrix' in q: Y=np.array(q['matrix'],float).reshape(4,4).T
        else:
            Y=np.eye(4);x,y,z,w=q.get('rotation',[0,0,0,1]);Y[:3,:3]=np.array([[1-2*(y*y+z*z),2*(x*y-z*w),2*(x*z+y*w)],[2*(x*y+z*w),1-2*(x*x+z*z),2*(y*z-x*w)],[2*(x*z-y*w),2*(y*z+x*w),1-2*(x*x+y*y)]])*np.array(q.get('scale',[1,1,1]));Y[:3,3]=q.get('translation',[0,0,0])
        Z=X@Y
        if 'mesh' in q:
            for pr in j['meshes'][q['mesh']]['primitives']:
                if pr.get('mode',4)!=4: continue
                vt=acc(pr['attributes']['POSITION']);f=acc(pr['indices']).reshape(-1,3).astype(int) if 'indices' in pr else np.arange(len(vt)).reshape(-1,3)
                if 'NORMAL' in pr['attributes']: nn=acc(pr['attributes']['NORMAL'])
                else:
                    nn=np.zeros_like(vt);fn_=np.cross(vt[f[:,1]]-vt[f[:,0]],vt[f[:,2]]-vt[f[:,0]]);[np.add.at(nn,f[:,k],fn_) for k in range(3)]
                uv=acc(pr['attributes']['TEXCOORD_0']) if 'TEXCOORD_0' in pr['attributes'] else np.zeros((len(vt),2))
                vt=vt@Z[:3,:3].T+Z[:3,3];nn=nn@np.linalg.inv(Z[:3,:3]);nn/=np.linalg.norm(nn,axis=1,keepdims=True)+1e-9
                if np.linalg.det(Z[:3,:3])<0:f=f[:,::-1]
                out.append((q.get('name',''),pr.get('material',0),vt,f,nn,uv))
        for c in q.get('children',[]):rec(c,Z)
    for r in j['scenes'][j.get('scene',0)]['nodes']:rec(r,np.eye(4))
    ims=[]
    for im in j.get('images',[]):
        bv=j['bufferViews'][im['bufferView']];ims.append(Image.open(io.BytesIO(bn[bv.get('byteOffset',0):bv.get('byteOffset',0)+bv['byteLength']])))
    return j,out,ims
def render(W,H,S,sc='scene.bin'):
    subprocess.check_call(['./pt',sc,sc+'.raw',str(W),str(H),str(S)]);a=np.fromfile(sc+'.raw',np.float32).reshape(3,H,W,3);return a[0],a[1],a[2]
def denoise(c,al,n,it=4,sc=.6):
    a=np.maximum(al,.02);x=c/a;x=np.log1p(x)
    for k in range(it):
        st=2**k;s=np.zeros_like(x);w=np.zeros(x.shape[:2]+(1,),np.float32)
        for dy in(-2,-1,0,1,2):
            for dx in(-2,-1,0,1,2):
                g=(1,2/3,1/6)[abs(dx)]*(1,2/3,1/6)[abs(dy)];y=np.roll(x,(dy*st,dx*st),(0,1));q=((np.roll(n,(dy*st,dx*st),(0,1))-n)**2).sum(2,keepdims=True);r=((np.roll(al,(dy*st,dx*st),(0,1))-al)**2).sum(2,keepdims=True);e=((y-x)**2).sum(2,keepdims=True)
                ww=g*np.exp(-q/.02-r/.006-e/(sc*.6**k)**2);s+=y*ww;w+=ww
        x=s/w
    return np.expm1(x)*a
def tone(c,ex=1):
    c=np.maximum(c*ex,0);m=(c*(2.51*c+.03))/(c*(2.43*c+.59)+.14);m=np.clip(m,0,1);return (np.where(m<=.0031308,m*12.92,1.055*m**(1/2.4)-.055)*255).astype(np.uint8)
def sky_sunset(w=1024,h=512,sun=(0,.09,-1)):
    y,x=np.mgrid[0:h,0:w];th=(y+.5)/h*np.pi;ph=((x+.5)/w-.5)*2*np.pi;d=np.stack([np.sin(ph)*np.sin(th),np.cos(th),-np.cos(ph)*np.sin(th)],-1);sd=np.array(sun,float);sd/=np.linalg.norm(sd);c=(d@sd);e=np.clip(d[...,1],0,1)
    st=[0,.05,.14,.3,.55,1];col=np.array([[1.7,.52,.12],[1.45,.40,.16],[.95,.24,.30],[.42,.16,.44],[.16,.11,.40],[.07,.07,.28]])
    k=np.stack([np.interp(e,st,col[:,i]) for i in range(3)],-1);away=(1-c)/2;k=k*(1-.55*away[...,None])+np.array([.16,.10,.30])*away[...,None]*.5
    k+=np.exp((c-1)*60)[...,None]*np.array([2.0,.85,.2])+np.exp((c-1)*700)[...,None]*np.array([14,8,3.5]);k[d[...,1]<0]=[.12,.08,.10];return k
def car(s,fn,X,paint,length=5.0,nyd=True,colors=None):
    j,parts,ims=load(fn);A=np.concatenate([p[2] for p in parts]);lo,hi=A.min(0),A.max(0);k=length/max(hi[2]-lo[2],hi[0]-lo[0]);T0=np.eye(4);T0[:3,:3]*=k;T0[:3,3]=-np.array([(lo[0]+hi[0])/2,lo[1],(lo[2]+hi[2])/2])*k
    mm={};tx=[s.tex(i.resize((min(i.width,2048),min(i.height,2048)))) for i in ims]
    for i,m in enumerate(j.get('materials',[])):
        p=m.get('pbrMetallicRoughness',{});c=np.array(p.get('baseColorFactor',[.8]*4)[:4],float);nm=m.get('name','');z=nm.split('_')[1] if nm.startswith('NYD_') else '';t=p.get('baseColorTexture',{}).get('index');t=tx[j['textures'][t]['source']] if t is not None else -1;r=p.get('roughnessFactor',1);me=p.get('metallicFactor',1 if 'metallicFactor' not in p and not nyd else 0);em=m.get('emissiveFactor',[0,0,0])
        mm[i]=s.mat(paint if z=='P' else c[:3],r,1 if me>.5 else 0,1 if z=='P' else 0,1,tuple(em),2 if (z=='G' or c[3]<.9 or 'glass' in nm.lower()) else 0,t);mm[i,'info']=(nm,c,r,me)
    if not j.get('materials'): j['materials']=[];mm[0]=s.mat(paint,.4);mm[0,'info']=('none',np.ones(4),1,0)
    return j,parts,mm,X@T0
