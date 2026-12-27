"""Trees of the city: one mesh each, wood and leaf cards on one atlas (atlas.py). python3 trees.py -> glb/r93_trees.glb, glb/r93_trees_snow.glb
Units: a tree is 1 high, grows up +Y from 0. Cards are doubled (front and back) with the same normal, away from the middle of the crown,
so the light falls on the crown as on one round body and no side of a leaf turns black."""
import numpy as np, json, struct, cv2, os, sys
import atlas
CELL,ATL=448/1024,1024
class Mesh:
    def __init__(s): s.v=[];s.n=[];s.u=[];s.f=[]
    def add(s,v,n,u,f):
        o=sum(map(len,s.v)); s.v.append(np.asarray(v,float)); s.n.append(np.asarray(n,float)); s.u.append(np.asarray(u,float)); s.f.append(np.asarray(f,int)+o)
    def done(s):
        n=np.concatenate(s.n); return np.concatenate(s.v),n/np.linalg.norm(n,axis=1,keepdims=True).clip(1e-9),np.concatenate(s.u),np.concatenate(s.f)
def tube(m,pts,rad,seg,uoff=.885,uw=.105,vscale=2.4):
    pts=np.asarray(pts,float); L=0; ring=[]; nr=[]; uv=[]
    for i,p in enumerate(pts):
        d=pts[min(i+1,len(pts)-1)]-pts[max(i-1,0)]; d/=np.linalg.norm(d); a=np.cross(d,[0,0,1.] if abs(d[2])<.8 else [1.,0,0]); a/=np.linalg.norm(a); b=np.cross(d,a)
        if i: L+=np.linalg.norm(p-pts[i-1])
        for k in range(seg+1):
            t=2*np.pi*k/seg; q=np.cos(t)*a+np.sin(t)*b; ring.append(p+q*rad[i]); nr.append(q); uv.append((uoff+uw*k/seg,L*vscale))
    f=[]
    for i in range(len(pts)-1):
        for k in range(seg):
            a=i*(seg+1)+k; b=a+seg+1; f+=[(a,a+1,b),(a+1,b+1,b)]
    # turn the faces outwards
    v=np.array(ring); f=np.array(f); g=np.cross(v[f[:,1]]-v[f[:,0]],v[f[:,2]]-v[f[:,0]]); nn=np.array(nr)[f].mean(1)
    if (g*nn).sum()<0: f=f[:,::-1]
    m.add(v,nr,uv,f)
def card(m,p,x,y,cell,nrm,bend=.12):
    """p: foot of the spray, x/y: half width and full height vectors; two quads bent along the middle"""
    cx,cy=cell%2,cell//2; e=.012
    u0,u1,v0,v1=cx*CELL+e*CELL,(cx+1)*CELL-e*CELL,cy*CELL+e*CELL,(cy+1)*CELL-e*CELL
    z=np.cross(x,y); z=z/np.linalg.norm(z)*np.linalg.norm(x)*bend*2
    if z@nrm<0: z=-z
    V=[p-x-z,p,p+x-z,p-x+y-z,p+y,p+x+y-z]; U=[(u0,v1),((u0+u1)/2,v1),(u1,v1),(u0,v0),((u0+u1)/2,v0),(u1,v0)]
    F=[(0,1,3),(1,4,3),(1,2,4),(2,5,4)]; N=[]
    for q in V: N.append(q)
    m.add(V+V,N+N,U+U,F+[(c+6,b+6,a+6) for a,b,c in F])
    return len(V)*2
def deciduous(seed,trunk=.32,w=.34,top=1.,lobes=7,cards=9,size=.21,rt=.021,seg=7,low=.40,flat=.0,far=False):
    """trunk: where the crown begins, w: half width of the crown"""
    rng=np.random.default_rng(seed); m=Mesh(); C=np.array([0,(low+top)/2,0]); hy=(top-low)/2
    lean=np.array([rng.normal(0,.02),0,rng.normal(0,.02)])
    n=5; tp=[np.array([0,-.02,0])+lean*0]+[np.array([rng.normal(0,.0022),trunk*(k+1)/n,rng.normal(0,.0022)])+lean*(k+1)/n for k in range(n)]
    tr=[rt*1.5]+[rt*(1.12-.36*(k+1)/n) for k in range(n)]
    if far: tp,tr=[tp[0],tp[-1]],[tr[1]*1.1,tr[-1]]
    tube(m,tp,tr,4 if far else seg)
    head=tp[-1]; cen=[]
    for k in range(lobes):
        a=k*2.39996+rng.uniform(-.3,.3)+seed; h=(k+.5)/lobes; el=np.arcsin(np.clip(-.35+1.3*h,-1,1))
        r=.60+.12*rng.random(); cen.append(C+np.array([np.cos(a)*np.cos(el)*w*r,np.sin(el)*hy*r*(1-flat),np.sin(a)*np.cos(el)*w*r]))
    cen.append(C+[0,hy*.52,0])
    for k,c in enumerate(cen):
        s=head+(0 if k==len(cen)-1 else -1)*np.array([0,trunk*.18*rng.random(),0]); d=c-s; mid=s+d*.5+np.array([0,.05*np.linalg.norm(d),0])+rng.normal(0,.012,3)
        if far:
            if k%2==0: tube(m,[s,c],[rt*.45,rt*.16],3)
        else: tube(m,[s,s+d*.25+[0,.012,0],mid,c],[rt*.62,rt*.5,rt*.36,rt*.14],5 if k<4 else 4)
    lob=[]
    R=np.array([w,hy,w])
    for k,c in enumerate(cen):
        rl=w*.50*rng.uniform(.9,1.1)
        for j in range(cards):
            # directions spread evenly over a ball
            g=j*2.39996+rng.uniform(-.25,.25)+k; z=1-2*(j+.5)/cards; q=np.array([np.cos(g)*np.sqrt(1-z*z),z,np.sin(g)*np.sqrt(1-z*z)])
            p=c+q*rl*rng.uniform(.45,.85)
            out=(p-C)/R; deep=np.linalg.norm(out)
            if deep>1.06: p=C+(p-C)/deep*1.03; out=(p-C)/R; deep=1.03
            if p[1]<low*.96: p[1]=low+rng.uniform(0,.05)
            up=out*R; up=up/np.linalg.norm(up).clip(1e-6)*.8+np.array([0,.55,0])+rng.normal(0,.33,3); up/=np.linalg.norm(up)
            side=np.cross(up,rng.normal(0,1,3)); side/=np.linalg.norm(side)
            sz=size*rng.uniform(.92,1.3)*(1.42 if far else 1)
            bright=out[1]*.55+(deep-.62)*1.1+rng.normal(0,.16)
            cell=(0 if rng.random()<.5 else 1) if bright>.0 else (2 if rng.random()<.6 else 3)
            foot=p-up*sz*.5
            nrm=(p-C)/R**2; card(m,foot,side*sz*.5,up*sz,cell,nrm)
    v,n,u,f=m.done()
    lead=u[:,0]<CELL*2 # leaves: soft normals from the middle of the crown, a little upwards
    q=(v[lead]-C)/R**2; q=q/np.linalg.norm(q,axis=1,keepdims=True)+np.array([0,.45,0]); n=n.copy(); n[lead]=q/np.linalg.norm(q,axis=1,keepdims=True)
    return v,n,u,f
def conifer(seed,tiers=13,base=.10,w=.235,first=11,far=False,body=.20):
    """a spruce: rings of branches that hang a little, a dark body inside; answers the mesh and the places where a toy can hang"""
    rng=np.random.default_rng(seed); m=Mesh(); hang=[]
    tube(m,[[0,-.02,0],[0,.5,0]],[.021,.012],4 if far else 7)
    # the dark body
    for y0,y1 in ((base+.02,.93),):
        k=6 if far else 9; v=[];n=[];u=[]
        for i in range(k+1):
            a=2*np.pi*i/k; q=np.array([np.cos(a),0,np.sin(a)]); v+=[q*w*body+[0,y0,0],np.array([0,y1,0])]; n+=[q+[0,.3,0]]*2; u+=[(.4,.94)]*2
        f=[(2*i,2*i+1,2*i+2) for i in range(k)]+[(2*i+2,2*i+1,2*i) for i in range(k)]; m.add(v,n,u,f[:k]); m.add(v,n,u,f[k:])
    g=np.linspace(0,1,400); dens=np.cumsum(1/((1-g)**.92*w+.055)); dens/=dens[-1]; level=np.interp(np.linspace(0,1,tiers),dens,g); level[0]=0 # rings lie closer where the branches are short
    for t in range(tiers):
        s=level[t]; y=base+.075+(.945-base-.075)*s; r=w*(1-s)**.92+.022; n=max(3,int(round(first*(1-s*.62)))) ; n=max(3,n//2+1) if far else n; a0=rng.uniform(0,6.28)
        for k in range(n):
            a=a0+2*np.pi*(k+rng.uniform(-.16,.16))/n; d=np.array([np.cos(a),0,np.sin(a)]); sd=np.array([-d[2],0,d[0]]); L=r*rng.uniform(.90,1.10); half=max(L*np.tan(np.pi/n)*1.02,L*.42); rise=.10; sag=.86-.22*s
            foot=np.array([0,y,0])+d*.004; mid=foot+d*L*.52+[0,-L*sag*.24,0]; tip=foot+d*L*np.cos(sag*.55)+[0,-L*sag*.80,0]
            cell=(0 if rng.random()<.5 else 1) if rng.random()<.68 else (2 if rng.random()<.5 else 3); cx,cy=cell%2,cell//2; e=.01*CELL; u0,u1,v0,v1=cx*CELL+e,(cx+1)*CELL-e,cy*CELL+e,(cy+1)*CELL-e; vm=v1-(v1-v0)*.55
            fold=np.array([0,-half*.34,0])
            P=[foot-sd*half,foot,foot+sd*half,mid-sd*half+fold,mid,mid+sd*half+fold,tip-sd*half+fold,tip,tip+sd*half+fold]; um=(u0+u1)/2; U=[(x,z) for z in (v1,vm,v0) for x in (u0,um,u1)]
            F=[q for i in (0,1,3,4) for q in ((i,i+1,i+3),(i+1,i+4,i+3))]; N=[d*.75+np.array([0,.85,0])+sd*g for _ in range(3) for g in (-.25,0,.25)]
            g=np.cross(np.array(P[F[0][1]])-P[F[0][0]],np.array(P[F[0][2]])-P[F[0][0]])
            if g[1]<0: F=[(q[0],q[2],q[1]) for q in F]
            m.add(P+P,N+[x*np.array([1,.35,1]) for x in N],U+U,F+[(q[0]+9,q[2]+9,q[1]+9) for q in F]); hang.append((tip*.94+foot*.06,mid+(tip-mid)*.35,d,L,s))
    # the leader
    for a in (0,np.pi/2):
        x=np.array([np.cos(a),0,np.sin(a)])*.03; card(m,np.array([0,.88,0]),x,np.array([0,.12,0]),0,np.array([0,.4,1.]))
    return m.done(),hang
def balls(at,r,k=8):
    m=Mesh()
    for p in at:
        v=[];f=[]
        for i in range(k//2+1):
            for j in range(k+1):
                a,b=np.pi*i/(k//2),2*np.pi*j/k; v.append([np.sin(a)*np.cos(b),np.cos(a),np.sin(a)*np.sin(b)])
        for i in range(k//2):
            for j in range(k): q=i*(k+1)+j; f+=[(q,q+1,q+k+1),(q+1,q+k+2,q+k+1)]
        v=np.array(v); f=np.array(f); g=np.cross(v[f[:,1]]-v[f[:,0]],v[f[:,2]]-v[f[:,0]]); 
        if (g*v[f].mean(1)).sum()<0: f=f[:,::-1]
        keep=np.linalg.norm(np.cross(v[f[:,1]]-v[f[:,0]],v[f[:,2]]-v[f[:,0]]),axis=1)>1e-6; m.add(v*r+p,v,np.zeros((len(v),2)),f[keep])
    return m.done()
def star(c,R,r,th,k=5):
    m=Mesh(); P=[np.array([np.sin(np.pi*i/k)*(R if i%2==0 else r),np.cos(np.pi*i/k)*(R if i%2==0 else r),0]) for i in range(2*k)]
    for z in (1,-1):
        for i in range(2*k):
            a,b,q=P[i],P[(i+1)%(2*k)],np.array([0,0,z*th]); n=np.cross(b-a,q-a); 
            if n[2]*z<0: a,b,n=b,a,-n
            m.add([a+c,b+c,q+c],[n]*3,[(0,0)]*3,[(0,1,2)])
    return m.done()
def write(path,meshes,png):
    js=dict(asset=dict(version='2.0',generator='NYD trees'),scene=0,scenes=[dict(nodes=[])],nodes=[],meshes=[],materials=[],accessors=[],bufferViews=[],buffers=[{}],images=[],textures=[],samplers=[{}]); b=bytearray()
    def view(raw,**k):
        while len(b)%4: b.append(0)
        o=len(b); b.extend(raw); js['bufferViews'].append(dict(buffer=0,byteOffset=o,byteLength=len(raw),**k)); return len(js['bufferViews'])-1
    def acc(a,typ,mm=False):
        d=dict(bufferView=view(a.tobytes(),target=34963 if typ=='SCALAR' else 34962),componentType=5126 if a.dtype==np.float32 else 5125,count=a.size if typ=='SCALAR' else len(a),type=typ)
        if mm: d['min']=[float(x) for x in a.min(0)]; d['max']=[float(x) for x in a.max(0)]
        js['accessors'].append(d); return len(js['accessors'])-1
    if png:
        js['images'].append(dict(bufferView=view(open(png,'rb').read()),mimeType='image/png')); js['textures'].append(dict(sampler=0,source=0))
        # a second small picture (roughness) makes the import keep a real SurfaceAppearance, with it the empty pixels stay empty
        rough=np.zeros((8,8,3),np.uint8); rough[...,1]=242
        js['images'].append(dict(bufferView=view(cv2.imencode('.png',rough)[1].tobytes()),mimeType='image/png')); js['textures'].append(dict(sampler=0,source=1))
        js['materials'].append(dict(name='Tree',alphaMode='MASK',alphaCutoff=.4,pbrMetallicRoughness=dict(baseColorTexture=dict(index=0),metallicRoughnessTexture=dict(index=1),metallicFactor=1,roughnessFactor=1)))
    for name,(v,n,u,f),*c in meshes:
        mat=0
        if c:
            js['materials'].append(dict(name=name,pbrMetallicRoughness=dict(baseColorFactor=[((c[0]>>s&255)/255)**2.2 for s in (16,8,0)]+[1],metallicFactor=0,roughnessFactor=.5))); mat=len(js['materials'])-1
        p=dict(attributes=dict(POSITION=acc(v.astype(np.float32),'VEC3',True),NORMAL=acc(n.astype(np.float32),'VEC3'),TEXCOORD_0=acc(u.astype(np.float32),'VEC2')),indices=acc(f.astype(np.uint32).ravel(),'SCALAR'),material=mat)
        js['meshes'].append(dict(name=name,primitives=[p])); js['nodes'].append(dict(name=name,mesh=len(js['meshes'])-1)); js['scenes'][0]['nodes'].append(len(js['nodes'])-1)
    while len(b)%4: b.append(0)
    js['buffers'][0]['byteLength']=len(b); jb=json.dumps(js,separators=(',',':')).encode(); jb+=b' '*(-len(jb)%4)
    os.makedirs('glb',exist_ok=True); open(path,'wb').write(struct.pack('<III',0x46546C67,2,28+len(jb)+len(b))+struct.pack('<II',len(jb),0x4E4F534A)+jb+struct.pack('<II',len(b),0x4E4942)+bytes(b))
SHAPES={'plane':dict(seed=3,trunk=.30,w=.36,lobes=8,cards=9,size=.23,rt=.024),
        'linden':dict(seed=8,trunk=.26,w=.30,lobes=8,cards=9,size=.21,rt=.021,low=.30),
        'ash':dict(seed=14,trunk=.34,w=.31,lobes=7,cards=9,size=.21,rt=.019,low=.36)}
if __name__=='__main__':
    sys.path.insert(0,'/home/claude/work'); import glbv
    ims=[]
    for n,s in SHAPES.items():
        near=deciduous(**s); far=deciduous(**{**s,'lobes':5,'cards':5,'far':True})
        print(n,'near',len(near[3]),'far',len(far[3]))
        for q in ('','_snow'):
            write(f'glb/r93_{n}{q}.glb',[(n,near),(n+'_far',far)],f'out/{n}{q}.png')
            p,t=glbv.load(f'glb/r93_{n}{q}.glb'); a=[x for x in p if not x['name'].endswith('_far')]; b=[x for x in p if x['name'].endswith('_far')]
            for x in p: x['c']=[1,1,1,1]
            ims.append(np.hstack([glbv.view(a,t,25,8,640,760),glbv.view(a,t,140,-14,460,760),cv2.resize(glbv.view(b,t,25,8,640,760),(230,273)).repeat(1,0) if False else glbv.view(b,t,25,8,420,760)]))
    near,_=conifer(5,tiers=16,w=.225); far,_=conifer(5,tiers=11,w=.225,first=11,far=True); print('fir near',len(near[3]),'far',len(far[3]))
    for q in ('','_snow'):
        write(f'glb/r93_fir{q}.glb',[('fir',near),('fir_far',far)],f'out/fir{q}.png')
        p,t=glbv.load(f'glb/r93_fir{q}.glb'); a=[x for x in p if not x['name'].endswith('_far')]; b=[x for x in p if x['name'].endswith('_far')]
        for x in p: x['c']=[1,1,1,1]
        ims.append(np.hstack([glbv.view(a,t,25,8,640,760),glbv.view(a,t,140,-14,460,760),glbv.view(b,t,25,8,420,760)]))
    # the tree of the city: more branches, toys, lamps, a star
    big,hang=conifer(9,tiers=22,base=.07,w=.25,first=17,body=.40); rng=np.random.default_rng(4); toys={k:[] for k in 'rgs'}; lamps=[]
    for tip,mid,d,L,s in hang:
        if rng.random()<.62: toys['rrggs'[rng.integers(5)]].append(tip+np.array([0,-.012,0])+d*.004)
        if rng.random()<.30: toys['rgs'[rng.integers(3)]].append(mid+np.array([0,-.010,0]))
        for q in (tip*.75+mid*.25,mid*.8+tip*.2): lamps.append(q+np.array([0,.006,0])+rng.normal(0,.006,3))
    parts=[('tree',big)]+[('ball_'+k,balls(np.array(v),.0105,10),c) for (k,v),c in zip(toys.items(),(0xB3121B,0xD8A33A,0xDDE3EA))]+[('lamps',balls(np.array(lamps),.0031,4),0xFFD27A),('star',star(np.array([0,1.022,0]),.040,.017,.011),0xFFE08A)]
    write('glb/r93_xmas.glb',parts,'out/fir_snow.png'); print('xmas',[(x[0],len(x[1][3])) for x in parts])
    p,t=glbv.load('glb/r93_xmas.glb'); 
    for x in p:
        if x['name']=='tree': x['c']=[1,1,1,1]
    ims.append(np.hstack([glbv.view(p,t,25,6,860,1100),glbv.view(p,t,70,-18,660,1100)])); ims.append(ims[-1][:10])
    for i in range(0,len(ims),2): cv2.imwrite(f'out/t{i//2}.jpg',np.vstack(ims[i:i+2]))
