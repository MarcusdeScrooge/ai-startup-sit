# R98: the real outer shape of every car body for bullets. The engine tests a ray against a rough hull (a door with its mirror is one lump),
# so marks hung in the air beside the doors and side glass was never met. Here: half width over (height,length), front and rear face over
# (half width,height), one letter each. python3 tools/cars/shellmap.py GLBDIR... > src_r55/Shells.lua   (needs numpy)
import sys,os,re,json,struct,base64,numpy as np
NY,NZ,NX=14,20,4
ABC="ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/" # one letter a value, A: nothing there
G=open('src_r55/Geometry.lua').read(); V3=G[G.index('G.V3={'):]
def load(path):
    d=open(path,'rb').read();n=struct.unpack('<I',d[12:16])[0];j=json.loads(d[20:20+n]);b=d[20+n+8:]
    def acc(i):
        a=j['accessors'][i];v=j['bufferViews'][a['bufferView']];o=v.get('byteOffset',0)+a.get('byteOffset',0);t={5126:'<f4',5125:'<u4',5123:'<u2',5121:'u1'}[a['componentType']];k={'VEC4':4,'VEC3':3,'VEC2':2,'SCALAR':1}[a['type']];s=v.get('byteStride') or np.dtype(t).itemsize*k
        return np.frombuffer(b,t,a['count']*k,o).reshape(-1,k) if s==np.dtype(t).itemsize*k else np.stack([np.frombuffer(b,t,k,o+q*s) for q in range(a['count'])])
    T=[]
    for nd in j['nodes']:
        nm=nd.get('name','')
        if 'mesh' not in nd or nm.startswith('REF') or re.match(r'W[FR][RL]',nm) or re.match(r'H[A-Z]\d',nm): continue
        cat=re.match(r'^(?:S|Q[A-Z]{2}|O[LR]|Q[A-Z]+)?([A-Z])\d',nm);
        if cat and cat[1] in 'IEUN': continue # lining, engine, under, inner wall
        p=j['meshes'][nd['mesh']]['primitives'][0];P=acc(p['attributes']['POSITION']).astype(float);I=acc(p['indices']).ravel().astype(int)
        T.append(P[I].reshape(-1,3,3))
    return np.concatenate(T)
def cross(T,u,v,ax,gu,gv): # where lines along ax through the grid points (gu,gv) of the axes u,v meet the triangles: lists of ax
    A=T[:,:,[u,v]];lo,hi=A.min(1),A.max(1);out={}
    e1=A[:,1]-A[:,0];e2=A[:,2]-A[:,0];det=e1[:,0]*e2[:,1]-e1[:,1]*e2[:,0]
    for i,a in enumerate(gu):
        m1=np.nonzero((lo[:,0]<=a)&(hi[:,0]>=a)&(np.abs(det)>1e-9))[0]
        for k,b in enumerate(gv):
            m=m1[(lo[m1,1]<=b)&(hi[m1,1]>=b)]
            if len(m)==0: out[i,k]=np.zeros(0);continue
            d=np.array([a,b])-A[m,0];s=(d[:,0]*e2[m,1]-d[:,1]*e2[m,0])/det[m];t=(e1[m,0]*d[:,1]-e1[m,1]*d[:,0])/det[m];q=(s>=0)&(t>=0)&(s+t<=1);m=m[q];s,t=s[q],t[q]
            out[i,k]=T[m,0,ax]+s*(T[m,1,ax]-T[m,0,ax])+t*(T[m,2,ax]-T[m,0,ax])
    return out
rows=[]
for k in re.findall(r'^ ([a-z0-9_]*_[vt]3)=\{',V3,re.M):
    f=next((d+'/'+k+'.glb' for d in sys.argv[1:] if os.path.exists(d+'/'+k+'.glb')),None)
    if not f: print('none',k,file=sys.stderr);continue
    b=V3[V3.index('\n '+k+'={')+1:];b=b[:b.index('\n')];dm=re.search(r'dims=\{([^}]*)\}',b)[1];q={a:float(c) for a,c in re.findall(r'(\w+)=(-?[\d.]+)',dm)};W,H,F,B=q['width']/2,q['height'],q['front'],q['rear']
    T=load(f)
    ys=(np.arange(NY)+.5)/NY*H;zs=F+(np.arange(NZ)+.5)/NZ*(B-F);xs=(np.arange(NX)+.3)/NX*W
    S=cross(T,1,2,0,ys,zs);X=np.zeros((NY,NZ))
    for (i,j_),v in S.items():
        v=np.abs(v);v=v[v<=W+.03];X[i,j_]=v.max() if len(v) and v.max()>.35*W else 0
    E=cross(T,0,1,2,xs,ys);D=cross(T,0,1,2,-xs,ys);Zf=np.full((NX,NY),255.);Zr=np.full((NX,NY),255.)
    for i in range(NX):
        for j_ in range(NY):
            v=np.r_[E[i,j_],D[i,j_]]
            if len(v)>1: Zf[i,j_]=np.clip((v.min()-F)/(B-F)/.6*62,0,62);Zr[i,j_]=np.clip((B-v.max())/(B-F)/.6*62,0,62)
    ok=X>0;by=np.r_[np.where(ok,1+np.clip((X/W-.35)/.65*62,0,62),0).ravel(),np.where(Zf<255,1+Zf,0).ravel(),np.where(Zr<255,1+Zr,0).ravel()].round().astype(int)
    rows.append(' %s="%s",'%(k,''.join(ABC[c] for c in by)))
    print(k,'side %.0f%%'%(100*(X>0).mean()),'front %.0f%%'%(100*(Zf<255).mean()),file=sys.stderr)
print('-- made by tools/cars/shellmap.py: the outer shape of the car bodies for bullets (module Geometry, G.trueHit)\nreturn {NY=%d,NZ=%d,NX=%d,\n%s\n}'%(NY,NZ,NX,'\n'.join(rows)))
