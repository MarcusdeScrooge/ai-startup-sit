import sys; sys.path.insert(0,'/home/claude/eye'); import look as Q; from look import *
def glb(path,want):
    f=open(path,'rb').read(); n=struct.unpack('<I',f[12:16])[0]; j=json.loads(f[20:20+n]); b=f[28+n:]
    def acc(i): a=j['accessors'][i]; v=j['bufferViews'][a['bufferView']]; dt={5126:np.float32,5125:np.uint32,5123:np.uint16}[a['componentType']]; k={'SCALAR':1,'VEC3':3,'VEC2':2,'VEC4':4}[a['type']]; o=v.get('byteOffset',0)+a.get('byteOffset',0); return np.frombuffer(b,dt,a['count']*k,o).reshape(-1,k)
    im=j['images'][0]; v=j['bufferViews'][im['bufferView']]; a=cv2.imdecode(np.frombuffer(b[v.get('byteOffset',0):][:v['byteLength']],np.uint8),-1)
    m=[m for m in j['meshes'] if ('far' in m['name'])==(want=='far')][0]; p=m['primitives'][0]; i=acc(p['indices']).ravel(); return acc(p['attributes']['POSITION'])[i].astype(float),acc(p['attributes']['TEXCOORD_0'])[i].astype(float),a
TREES={}; ROAD=None; LEAF=(1,1,1)
def hill(view,grass=None,extra=None):
    cam,T,U,C,M=scene(view); 
    keep=[k for k in range(0,len(T))]; txt=open('/home/claude/eye/scene.txt').read().split('\n'); on=False; rows=[]; mesh=[]
    for l in txt:
        if l.startswith('V '): on=int(l.split()[1])==view; continue
        if on and l.startswith('T '): rows.append(l[2:].split())
        elif on and l[0]=='M' and l.split(';')[1] in('HillsTree','HillsTreeNear'): mesh.append(l.split(';'))
    # boxes that stand for trees and roads go out
    T2,U2,C2,M2=[],[],[],[]; bad=set()
    return cam,rows,mesh
def build(view,look_=None,trees=1.0,bush=0):
    cam,rows,mesh=hill(view); T=[];U=[];C=[];M=[]
    n=len(rows); H=np.full((n,n),np.nan); K=np.zeros((n,n),int)
    for i,r in enumerate(rows):
        for k,q in enumerate(r):
            if q!='n': a,b=q.split(':'); H[i,k]=float(a); K[i,k]=int(b)
    H=np.where(np.isnan(H),-14,H); col=dict(look_ or {1280:(104,102,64),1284:(88,92,56),1360:(122,106,78),896:(128,118,106),1296:(204,188,154),0:(60,90,100)}); cx,cz=cam[0]-60*12,cam[2]-60*12
    sm=cv2.GaussianBlur(np.stack([[lin(np.array(col.get(int(k),(104,102,64)))/255) for k in row] for row in K]).astype(np.float32),(0,0),.7)
    for i in range(n-1):
        for k in range(n-1):
            P=[np.array([cx+(i+a)*12,H[i+a,k+b],cz+(k+b)*12]) for a,b in((0,0),(1,0),(1,1),(0,1))]
            for t in((0,1,2),(0,2,3)): T.append(np.concatenate([P[q] for q in t])); U.append([0]*6); C.append([*sm[i,k],.98,0,1,1]); M.append(-1)
    P=[list(map(float,l.split()[1:])) for l in open('/home/claude/hills/road.txt') if l.startswith('P')]
    P=[p for p in P if abs(p[0]-cam[0])<900 and abs(p[1]-cam[2])<900]
    def strip(o1,o2,c,dy,rough=.46,m=-1,gap=0):
        for i in range(len(P)-1):
            p,q=P[i],P[i+1]; 
            if math.hypot(q[0]-p[0],q[1]-p[1])>30 or (gap and i%gap>=gap//2): continue
            d=np.array([q[0]-p[0],q[1]-p[1]]); d/=np.linalg.norm(d)+1e-9; r=np.array([-d[1],d[0]]); f=lambda s,o:np.array([s[0]+r[0]*o,s[2]+dy,s[1]+r[1]*o]); V=[f(p,o1),f(p,o2),f(q,o2),f(q,o1)]
            for t in((0,1,2),(0,2,3)): T.append(np.concatenate([V[z] for z in t])); U.append([0]*6); C.append([*lin(np.array(c)/255),rough,0,1,0]); M.append(m)
    strip(-15,15,(62,62,64),.05); 
    for o in(-13.6,13.6): strip(o-.35,o+.35,(200,200,198),.09,.6,0)
    for o in(-.7,.7): strip(o-.3,o+.3,(196,150,40),.09,.6,0)
    seed=np.random.default_rng(3)
    for r in mesh:
        cf=np.array([float(z) for z in r[2].split(',')]); s=np.array([float(z) for z in r[3].split(',')]); kind='fir' if s[0]/s[1]<.6 else 'linden'; near='near' if r[1]=='HillsTreeNear' else 'far'
        if (kind,near) not in TREES: TREES[kind,near]=glb(f'/home/claude/ai-startup-sit/tools/trees/glb/r93_{kind}.glb',near)
        V,W,a=TREES[kind,near]; lo,hi=V.min(0),V.max(0); q=((V-(lo+hi)/2)/(hi-lo)*s)@cf[3:].reshape(3,3).T+cf[:3]; idx={'linden':20,'fir':21}[kind]
        for i in range(0,len(q),3): T.append(q[i:i+3].reshape(-1)); U.append(W[i:i+3].reshape(-1)); C.append([.3,.3,.2,.9,0,1,1]); M.append(idx)
    for k,i in(('linden',20),('fir',21)):
        if (k,'far') in TREES: a=TREES[k,'far'][2]; a=a[...,[2,1,0,3]].astype(np.float32); a[...,:3]*=np.array(LEAF,np.float32); a=np.ascontiguousarray(a.astype(np.uint8)); KEEP.append(a); L.texture(i,a.ctypes.data_as(ctypes.c_void_p),a.shape[1],a.shape[0])
    HH=lambda x,z:H[int(np.clip(round((x-cx)/12),0,n-1)),int(np.clip(round((z-cz)/12),0,n-1))]
    if ROAD is not None: p=min(P,key=lambda p:abs(p[0]-ROAD[0])+abs(p[1]-ROAD[1])); q=P[P.index(p)+8*ROAD[2]]; cam=[p[0]-0*6,p[2]+.1,p[1],math.atan2(q[0]-p[0],-(q[1]-p[1]))]
    else: cam[1]=HH(cam[0],cam[2])
    if bush:
        r=np.random.default_rng(7); nz=lambda x,z:.5+.25*math.sin(x*.011+1.7*math.sin(z*.009))+.25*math.sin(z*.013+1.3*math.sin(x*.012+1))
        for _ in range(bush):
            x,z=r.uniform(cx+20,cx+1420),r.uniform(cz+20,cz+1420); w=nz(x,z); d=min(((p[0]-x)**2+(p[1]-z)**2 for p in P[::3]),default=1e9)
            if w<.52 or d<24**2: continue
            y=HH(x,z); 
            if y<2: continue
            t=r.random(); kind='fir' if t<.30+.35*(y>170) else 'linden'; h=(16+13*r.random() if kind=='fir' else 13+11*r.random()) if t<.72 else 4+4*r.random(); kind=kind if h>9 else 'linden'
            V,W,a=TREES[kind,'far']; lo,hi=V.min(0),V.max(0); k=h/(hi[1]-lo[1]); a_=r.random()*6.28; c_,s_=math.cos(a_),math.sin(a_); q=(V-[(lo[0]+hi[0])/2,lo[1],(lo[2]+hi[2])/2])*k; q=np.stack([q[:,0]*c_+q[:,2]*s_+x,q[:,1]+y-.6,-q[:,0]*s_+q[:,2]*c_+z],-1); idx={'linden':20,'fir':21}[kind]
            for i in range(0,len(q),3): T.append(q[i:i+3].reshape(-1)); U.append(W[i:i+3].reshape(-1)); C.append([.3,.3,.2,.9,0,1,1]); M.append(idx)
    return cam,T,U,C,M
if __name__=='__main__':
    from run4 import A,B
    import hill as X
    o=[]; NEW={1280:(90,93,66),1284:(80,86,58),1360:(108,97,76),896:(118,112,104),1296:(190,178,152),0:(60,90,100)}
    for v,road in ((3,(-420,-3300,1)),(4,None)):
        row=[]
        for lk,bush,leaf in((None,0,(1,1,1)),(NEW,2600,(.80,.76,.70))):
            X.ROAD=road; X.LEAF=leaf; cam,T,U,C,M=X.build(v,lk,bush=bush); car(cam,T,U,C,M); load((T,U,C,M)); world(A[0]); row.append(post(shot(cam,W=1000,H=750,spp=2),*A[1]))
        world(B[0]); row.append(post(shot(cam,W=1000,H=750,spp=2),*B[1])); o.append(np.hstack(row))
    cv2.imwrite('/tmp/hill1.jpg',cv2.resize(np.vstack(o),(2100,1050),interpolation=cv2.INTER_AREA),[1,88])
