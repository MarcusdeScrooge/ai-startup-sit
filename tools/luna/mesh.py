# small mesh helpers for tools/luna: everything is in studs, y up, origin at the foot of the thing
import json,struct,numpy as np
pi=np.pi; V=lambda *a: np.array(a,float)
class M: # soup of triangles with normals
    def __init__(s): s.P=[];s.N=[];s.F=[];s.n=0
    def add(s,P,N,F): P=np.asarray(P,float);s.P.append(P);s.N.append(np.asarray(N,float));s.F.append(np.asarray(F,int)+s.n);s.n+=len(P);return s
    def join(s,o,R=None,t=(0,0,0)):
        R=np.eye(3) if R is None else R
        for P,N,F in zip(o.P,o.N,o.F): 
            P2=P@R.T+np.array(t,float); s.P.append(P2); s.N.append(N@R.T)
        k=0; base=s.n
        for P,F in zip(o.P,o.F): s.F.append(F+base); k+=len(P)
        s.n+=k; return s
    def arrays(s): return np.concatenate(s.P),np.concatenate(s.N),np.concatenate(s.F)
    def tris(s): return sum(len(f) for f in s.F)
def unit(v): v=np.asarray(v,float); return v/np.maximum(np.linalg.norm(v,axis=-1,keepdims=True),1e-9)
def rot(ax,a):
    x,y,z=unit(ax);c,s=np.cos(a),np.sin(a);C=1-c
    return np.array([[c+x*x*C,x*y*C-z*s,x*z*C+y*s],[y*x*C+z*s,c+y*y*C,y*z*C-x*s],[z*x*C-y*s,z*y*C+x*s,c+z*z*C]])
def tube(m,pts,r,sides=6,closed=False,up=None,caps=True):
    p=np.asarray(pts,float);n=len(p)
    t=unit(np.roll(p,-1,0)-np.roll(p,1,0)) if closed else unit(np.gradient(p,axis=0))
    if up is None:
        u=np.zeros_like(p);a=V(0,1,0) if abs(t[0][1])<.9 else V(1,0,0);u[0]=unit(a-t[0]*(a@t[0]))
        for i in range(1,n): q=u[i-1]-t[i]*(u[i-1]@t[i]);u[i]=unit(q)
    else: u=unit(up-t*(up*t).sum(1,keepdims=True))
    b=np.cross(t,u);an=np.arange(sides)*2*pi/sides
    N=(u[:,None]*np.cos(an)[None,:,None]+b[:,None]*np.sin(an)[None,:,None]);r=np.broadcast_to(np.asarray(r,float),(n,)) 
    P=p[:,None]+N*r[:,None,None];F=[]
    for i in range(n if closed else n-1):
        j=(i+1)%n
        for k in range(sides): l=(k+1)%sides;a,b_,c,d=i*sides+k,i*sides+l,j*sides+l,j*sides+k;F+=[[a,b_,c],[a,c,d]]
    m.add(P.reshape(-1,3),N.reshape(-1,3),np.array(F)[:,[0,2,1]] if False else F)
    if caps and not closed:
        for i,sg in ((0,-1),(n-1,1)):
            m.add(np.vstack([p[i][None],P[i]]),np.tile(t[i]*sg,(sides+1,1)),[[0,1+(k+1)%sides,1+k] if sg<0 else [0,1+k,1+(k+1)%sides] for k in range(sides)])
    return m
def cyl(m,a,b,r,sides=8,r2=None): return tube(m,[a,b],[r,r if r2 is None else r2],sides)
def box(m,c,s,R=None):
    c=np.array(c,float);s=np.array(s,float)/2;R=np.eye(3) if R is None else R
    for ax in range(3):
        for sg in (-1,1):
            n=np.zeros(3);n[ax]=sg;u=np.zeros(3);u[(ax+1)%3]=1;w=np.cross(n,u);P=[c+R@((n+a*u+b*w)*s) for a,b in ((-1,-1),(1,-1),(1,1),(-1,1))];m.add(P,np.tile(R@n,(4,1)),[[0,1,2],[0,2,3]])
    return m
def lathe(m,prof,seg=24,a0=0,a1=2*pi,axis='y',scallop=None): # prof: (r,y) from the bottom outside round
    prof=np.array(prof,float);k=len(prof);full=abs(a1-a0-2*pi)<1e-6;an=np.linspace(a0,a1,seg+1)
    d=np.gradient(prof,axis=0)
    for i in range(k-1): # flat bands: own normals per band
        (r0,y0),(r1,y1)=prof[i],prof[i+1];nr,ny=(y1-y0),-(r1-r0);l=max(np.hypot(nr,ny),1e-9);nr/=l;ny/=l
        P=[];N=[]
        for a in an:
            c,s=np.cos(a),np.sin(a);P+=[[r0*c,y0,r0*s],[r1*c,y1,r1*s]];N+=[[nr*c,ny,nr*s]]*2
        F=[]
        for q in range(seg): a,b=2*q,2*q+2;F+=[[a,a+1,b+1],[a,b+1,b]]
        m.add(P,N,F)
    return m
def prism(m,poly,z0,z1,R=None,t=(0,0,0)): # polygon in xy, extruded along z; ear clipping
    p=np.array(poly,float);n=len(p);area=sum(p[i][0]*p[(i+1)%n][1]-p[(i+1)%n][0]*p[i][1] for i in range(n))
    if area<0:p=p[::-1]
    idx=list(range(n));T=[]
    def inside(a,b,c,q): 
        s=lambda u,v,w:(v[0]-u[0])*(w[1]-u[1])-(v[1]-u[1])*(w[0]-u[0]);return s(a,b,q)>=-1e-9 and s(b,c,q)>=-1e-9 and s(c,a,q)>=-1e-9
    g=0
    while len(idx)>3 and g<9999:
        g+=1
        for i in range(len(idx)):
            a,b,c=idx[i-1],idx[i],idx[(i+1)%len(idx)]
            if (p[b][0]-p[a][0])*(p[c][1]-p[a][1])-(p[b][1]-p[a][1])*(p[c][0]-p[a][0])<=1e-9: continue
            if any(inside(p[a],p[b],p[c],p[q]) for q in idx if q not in(a,b,c)): continue
            T.append([a,b,c]);idx.pop(i);break
        else: break
    if len(idx)==3:T.append(idx)
    R=np.eye(3) if R is None else R;t=np.array(t,float);o=M()
    o.add(np.c_[p,np.full(n,z1)],np.tile(V(0,0,1),(n,1)),T);o.add(np.c_[p,np.full(n,z0)],np.tile(V(0,0,-1),(n,1)),np.array(T)[:,::-1])
    for i in range(n):
        a,b=p[i],p[(i+1)%n];d=b-a;nn=unit(V(d[1],-d[0],0));o.add([[*a,z0],[*b,z0],[*b,z1],[*a,z1]],np.tile(nn,(4,1)),[[0,1,2],[0,2,3]])
    return m.join(o,R,t)
def circle(R,x=0,n=96,c=(0,0)): a=np.arange(n)*2*pi/n; return np.c_[np.full(n,x),c[0]+R*np.sin(a),c[1]+R*np.cos(a)]
def orient(P,N,F): # the winding follows the normals
    fn=np.cross(P[F[:,1]]-P[F[:,0]],P[F[:,2]]-P[F[:,0]]);bad=(fn*(N[F].mean(1))).sum(1)<0;F=F.copy();F[bad]=F[bad][:,[0,2,1]];return F
def save(path,nodes): # nodes: {name: M}; the name carries colour and material: thing__RRGGBB__metal
    b=b'';views=[];accs=[];meshes=[];nd=[];mats=[]
    def add(arr,typ,ct,target):
        nonlocal b
        b+=b'\0'*(-len(b)%4);views.append(dict(buffer=0,byteOffset=len(b),byteLength=arr.nbytes,target=target));b+=arr.tobytes()
        a=dict(bufferView=len(views)-1,componentType=ct,count=len(arr) if typ!='SCALAR' else arr.size,type=typ)
        if typ=='VEC3':a['min']=arr.min(0).tolist();a['max']=arr.max(0).tolist()
        accs.append(a);return len(accs)-1
    ref=M();o=.1;P=np.array([[o,0,0],[-o,0,0],[0,o,0],[0,-o,0],[0,0,o],[0,0,-o]]);ref.add(P,unit(P),[[0,2,4],[2,1,4],[1,3,4],[3,0,4],[2,0,5],[1,2,5],[3,1,5],[0,3,5]])
    for name,m in list(nodes.items())+[('REF',ref)]:
        P,N,F=m.arrays();F=orient(P,N,F);assert len(P)<65000 and len(F)<20000,(name,len(P),len(F))
        hx=name.split('__')[1] if '__' in name else '808080';c=[int(hx[i:i+2],16)/255 for i in(0,2,4)]
        mats.append(dict(name=name,pbrMetallicRoughness=dict(baseColorFactor=[*[q**2.2 for q in c],1],metallicFactor=0,roughnessFactor=.7)))
        meshes.append(dict(name=name,primitives=[dict(attributes=dict(POSITION=add(P.astype('<f4'),'VEC3',5126,34962),NORMAL=add(unit(N).astype('<f4'),'VEC3',5126,34962)),indices=add(F.astype('<u2').ravel(),'SCALAR',5123,34963),material=len(mats)-1)]));nd.append(dict(name=name,mesh=len(meshes)-1))
    j=dict(asset=dict(version='2.0'),scene=0,scenes=[dict(nodes=list(range(len(nd))))],nodes=nd,meshes=meshes,accessors=accs,bufferViews=views,buffers=[dict(byteLength=len(b))],materials=mats)
    js=json.dumps(j).encode();js+=b' '*(-len(js)%4);b+=b'\0'*(-len(b)%4)
    open(path,'wb').write(struct.pack('<III',0x46546C67,2,28+len(js)+len(b))+struct.pack('<II',len(js),0x4E4F534A)+js+struct.pack('<II',len(b),0x004E4942)+b)
    return sum(m.tris() for m in nodes.values())
