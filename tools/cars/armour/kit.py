# R148: the pieces of the armour, modelled once and stretched to every car: bolted steel slabs with cut corners, a shutter with a sight slit,
# a bonnet plate with vents, a louvre, a tube and a ram beam. Units: studs, each piece round its own centre, front face towards -Z.
import sys,numpy as np,json,struct
class M:
    # o: a point inside the body that is being drawn, k=-1: the faces of an opening, which look towards it
    def __init__(s): s.t=[];s.o=(0,0,0);s.k=1
    def quad(s,a,b,c,d): s.tri(a,b,c); s.tri(a,c,d)
    def tri(s,a,b,c):
        T=np.array([a,b,c],float); n=np.cross(T[1]-T[0],T[2]-T[0])
        if np.linalg.norm(n)<1e-9: return
        if np.dot(n,T.mean(0)-np.array(s.o,float))*s.k<0: T=T[::-1]
        s.t.append(T)
def poly_cut(w,h,c): # a rectangle with cut corners, anticlockwise seen from -Z (x to the right is -x there; the winding is mended later)
    x,y=w/2,h/2; return [(-x+c,-y),(x-c,-y),(x,-y+c),(x,y-c),(x-c,y),(-x+c,y),(-x,y-c),(-x,-y+c)]
def slab(m,w,h,t,c,b,hole=None,cx=0,cy=0):
    m.o=(cx,cy,0); m.k=1
    P=[(x+cx,y+cy) for x,y in poly_cut(w,h,c)]; Q=[(x+cx,y+cy) for x,y in poly_cut(w-2*b,h-2*b,max(.01,c-b*.5))]; n=len(P)
    for i in range(n):
        j=(i+1)%n
        m.quad((*P[i],t/2),(*P[j],t/2),(*P[j],-t/2+b),(*P[i],-t/2+b))      # the edge
        m.quad((*P[i],-t/2+b),(*P[j],-t/2+b),(*Q[j],-t/2),(*Q[i],-t/2))    # the bevel
    if not hole:
        for i in range(1,n-1): m.tri((*Q[0],-t/2),(*Q[i],-t/2),(*Q[i+1],-t/2)); m.tri((*P[0],t/2),(*P[i+1],t/2),(*P[i],t/2))
    else: # a rectangular opening
        for z,R,flip in ((-t/2,Q,0),(t/2,P,1)):
            hx,hy,hw,hh=hole; H=[(hx-hw/2+cx,hy-hh/2+cy),(hx+hw/2+cx,hy-hh/2+cy),(hx+hw/2+cx,hy+hh/2+cy),(hx-hw/2+cx,hy+hh/2+cy)]
            ring=[([R[0],R[1],H[1],H[0]]),([R[1],R[2],H[1]]),([R[2],R[3],H[2],H[1]]),([R[3],R[4],H[2]]),([R[4],R[5],H[3],H[2]]),([R[5],R[6],H[3]]),([R[6],R[7],H[0],H[3]]),([R[7],R[0],H[0]])]
            for r in ring:
                r=[(*p,z) for p in r]; r=r[::-1] if flip else r
                for i in range(1,len(r)-1): m.tri(r[0],r[i],r[i+1])
        m.o=(hx+cx,hy+cy,0); m.k=-1
        for i in range(4): j=(i+1)%4; m.quad((*H[i],-t/2),(*H[j],-t/2),(*H[j],t/2),(*H[i],t/2))
        m.k=1
def bolt(m,x,y,z,r,h,n=6): # a hexagon head with a small dome
    m.o=(x,y,z); m.k=1; a=[(x+r*np.cos(2*np.pi*i/n+.3),y+r*np.sin(2*np.pi*i/n+.3)) for i in range(n)]; q=[(x+.62*(p[0]-x),y+.62*(p[1]-y)) for p in a]
    for i in range(n):
        j=(i+1)%n; m.quad((*a[i],z),(*a[j],z),(*a[j],z-h*.7),(*a[i],z-h*.7)); m.quad((*a[i],z-h*.7),(*a[j],z-h*.7),(*q[j],z-h),(*q[i],z-h)); m.tri((x,y,z-h),(*q[i],z-h),(*q[j],z-h))
def bar(m,x0,y0,x1,y1,z,w,h): # a raised rib (weld seam, stiffener) between two points
    m.o=((x0+x1)/2,(y0+y1)/2,z+.001); m.k=1; d=np.array([x1-x0,y1-y0]);L=np.hypot(*d);d/=L;n=np.array([-d[1],d[0]])*w/2; A=[np.array([x0,y0])-n,np.array([x1,y1])-n,np.array([x1,y1])+n,np.array([x0,y0])+n]; B=[np.array([x0,y0])-n*.5,np.array([x1,y1])-n*.5,np.array([x1,y1])+n*.5,np.array([x0,y0])+n*.5]
    for i in range(4): j=(i+1)%4; m.quad((*A[i],z),(*A[j],z),(*B[j],z-h),(*B[i],z-h))
    m.quad(*[(*p,z-h) for p in B])
def tube(m,L,r,n=10):
    m.o=(0,0,0); m.k=1
    a=[(r*np.cos(2*np.pi*i/n),r*np.sin(2*np.pi*i/n)) for i in range(n)]
    for i in range(n): j=(i+1)%n; m.quad((-L/2,*a[i]),(-L/2,*a[j]),(L/2,*a[j]),(L/2,*a[i])); m.tri((-L/2,0,0),(-L/2,*a[j]),(-L/2,*a[i])); m.tri((L/2,0,0),(L/2,*a[i]),(L/2,*a[j]))
def pieces():
    K={}
    m=M(); w,h,t=3.0,1.2,.14; slab(m,w,h,t,.16,.035)
    for x in (-1.32,-.66,0,.66,1.32):
        for y in (-.47,.47): bolt(m,x,y,-t/2,.055,.05)
    for y in (0,): 
        for x in (-1.36,1.36): bolt(m,x,y,-t/2,.055,.05)
    bar(m,-1.1,.17,1.1,.17,-t/2,.12,.035); bar(m,-1.1,-.17,1.1,-.17,-t/2,.12,.035); K['Slab']=(m,(w,h,t))
    m=M(); w,h,t=2.4,1.1,.13; slab(m,w,h,t,.14,.03,hole=(0,.12,1.75,.2))
    for x in (-1.06,0,1.06):
        for y in (-.44,.44): bolt(m,x,y,-t/2,.05,.045)
    bar(m,-.95,.29,.95,.29,-t/2,.07,.05); bar(m,-.95,-.05,.95,-.05,-t/2,.07,.05); K['Slit']=(m,(w,h,t))
    m=M(); w,h,t=3.4,2.6,.14; slab(m,w,h,t,.3,.035)
    for x in (-1.5,-.5,.5,1.5):
        for y in (-1.12,1.12): bolt(m,x,y,-t/2,.06,.05)
    for x in (-1.52,1.52):
        for y in (-.45,.45): bolt(m,x,y,-t/2,.06,.05)
    for s in (-1,1):
        for i in range(4): bar(m,s*.35,-.6+i*.32,s*1.15,-.6+i*.32,-t/2,.16,.07)
    bar(m,0,-1.0,0,1.0,-t/2,.12,.045); K['Hood']=(m,(w,h,t))
    m=M(); w,h,t=3.0,.42,.09; slab(m,w,h,t,.06,.02)
    for x in (-1.38,1.38): bolt(m,x,0,-t/2,.045,.04)
    K['Louvre']=(m,(w,h,t))
    m=M(); w,h,t=5.0,.62,.34; slab(m,w,h,t,.14,.07)
    for x in (-2.2,-1.1,1.1,2.2): bolt(m,x,0,-t/2,.075,.06)
    bar(m,-.7,.12,.7,.12,-t/2,.08,.05); bar(m,-.7,-.12,.7,-.12,-t/2,.08,.05); K['Beam']=(m,(w,h,t))
    m=M(); tube(m,2.,.11); K['Tube']=(m,(2.,.22,.22))
    m=M(); m.o=(0,0,.06); r=.62; n=20 # a disc that covers the rim: ring, dome and six bolts
    for i in range(n):
        a,b=2*np.pi*i/n,2*np.pi*(i+1)/n; p=lambda q,ang,z:(q*np.cos(ang),q*np.sin(ang),z)
        for (r0,z0),(r1,z1) in (((r,.05),(r,-.02)),((r,-.02),(r*.92,-.06)),((r*.92,-.06),(r*.45,-.06)),((r*.45,-.06),(r*.38,-.13)),((r*.38,-.13),(0,-.15))):
            if r1>0: m.quad(p(r0,a,z0),p(r0,b,z0),p(r1,b,z1),p(r1,a,z1))
            else: m.tri(p(r0,a,z0),p(r0,b,z0),(0,0,z1))
    for i in range(6): a=2*np.pi*i/6; bolt(m,.42*np.cos(a),.42*np.sin(a),-.06,.05,.04)
    K['Disc']=(m,(2*r,2*r,.2))
    # the wing: a blade with its end plates (front of the car towards -Z), the foot it stands on, and a lip for the edge of the boot
    m=M(); W=5.; prof=[(-.42,.02),(-.36,.075),(-.2,.10),(.05,.085),(.3,.05),(.44,.10),(.45,.085),(.3,.0),(.05,-.02),(-.2,-.025),(-.36,-.015)]; n=len(prof); cz=np.mean([q[0] for q in prof]); cy=.03
    for i in range(n):
        a,b=prof[i],prof[(i+1)%n]; m.o=(0,cy,(a[0]+b[0])/2*.98); m.quad((-W/2,a[1],a[0]),(W/2,a[1],a[0]),(W/2,b[1],b[0]),(-W/2,b[1],b[0]))
    for s in (-1,1):
        E=[(-.5,-.16),(-.44,.2),(.34,.27),(.52,.2),(.5,-.1),(.3,-.2)]; x0,x1=s*W/2-.03,s*W/2+.03; m.o=(s*W/2,.03,0)
        for i in range(6): a,b=E[i],E[(i+1)%6]; m.quad((x0,a[1],a[0]),(x1,a[1],a[0]),(x1,b[1],b[0]),(x0,b[1],b[0]))
        for x in (x0,x1):
            for i in range(1,5): m.tri((x,E[0][1],E[0][0]),(x,E[i][1],E[i][0]),(x,E[i+1][1],E[i+1][0]))
    K['Wing']=(m,(W+.06,.47,1.02))
    m=M(); A=[(-.32,-.5),(-.06,.5),(.2,.5),(.34,-.5)]; m.o=(0,0,0)
    for i in range(4): a,b=A[i],A[(i+1)%4]; m.quad((-.035,a[1],a[0]),(.035,a[1],a[0]),(.035,b[1],b[0]),(-.035,b[1],b[0]))
    for x in (-.035,.035): m.quad((x,A[0][1],A[0][0]),(x,A[1][1],A[1][0]),(x,A[2][1],A[2][0]),(x,A[3][1],A[3][0]))
    K['Foot']=(m,(.07,1.,.66))
    m=M(); N=12; pts=[]
    for i in range(N+1): # bent backwards at its ends, thinner there
        u=i/N*2-1; x=u*2.5; z=-.35*u*u; h=.30*(1-.55*abs(u)**3); pts.append((x,z,h))
    for i in range(N):
        (x0,z0,h0),(x1,z1,h1)=pts[i],pts[i+1]; m.o=((x0+x1)/2,(h0+h1)*.2,(z0+z1)/2+.03)
        a=[(x0,-.02,z0-.38),(x0,h0,z0+.16),(x0,h0-.05,z0+.2),(x0,-.08,z0+.1)]; b=[(x1,-.02,z1-.38),(x1,h1,z1+.16),(x1,h1-.05,z1+.2),(x1,-.08,z1+.1)]
        for j in range(4): k=(j+1)%4; m.quad(a[j],b[j],b[k],a[k])
        if i in(0,N-1): e=a if i==0 else b; m.quad(*e)
    K['Lip']=(m,(5.,.38,.93))
    return {k:(np.array(m.t),s) for k,(m,s) in K.items()}
def write(path,P,crease=35): # a plain GLB: position and normal, normals smoothed up to the crease
    B=b'';acc=[];view=[];mesh=[];node=[]
    def put(a,comp,typ,target):
        nonlocal B
        b=a.tobytes(); view.append(dict(buffer=0,byteOffset=len(B),byteLength=len(b),target=target)); e=dict(bufferView=len(view)-1,componentType=comp,count=len(a) if typ!='SCALAR' else a.size,type=typ)
        if typ=='VEC3' and target==34962: e['min']=[float(x) for x in a.min(0)]; e['max']=[float(x) for x in a.max(0)]
        acc.append(e); B+=b+b'\0'*(-len(b)%4); return len(acc)-1
    for k,(T,col) in P.items():
        n=np.cross(T[:,1]-T[:,0],T[:,2]-T[:,0]); area=np.linalg.norm(n,axis=1,keepdims=True); u=n/area; V=T.reshape(-1,3); key={}
        for i,v in enumerate(np.round(V,4)): key.setdefault(tuple(v),[]).append(i)
        N=np.zeros_like(V)
        for l in key.values():
            f=np.array(l)//3
            for i in l: ok=f[(u[f]@u[i//3])>np.cos(np.radians(crease))]; q=n[ok].sum(0); N[i]=q/np.linalg.norm(q)
        W,ix=np.unique(np.round(np.concatenate([V,N],1),5),axis=0,return_inverse=True); ix=ix.reshape(-1)
        a=put(W[:,:3].astype('<f4'),5126,'VEC3',34962); b=put(W[:,3:].astype('<f4'),5126,'VEC3',34962); uv=put(np.stack([W[:,0]*.25+.5,W[:,1]*.25+.5],1).astype('<f4'),5126,'VEC2',34962); c=put(ix.astype('<u2'),5123,'SCALAR',34963)
        mesh.append(dict(name=k,primitives=[dict(attributes=dict(POSITION=a,NORMAL=b,TEXCOORD_0=uv),indices=c,material=0)])); node.append(dict(name=k,mesh=len(mesh)-1))
    j=json.dumps(dict(asset=dict(version='2.0',generator='nyd'),scene=0,scenes=[dict(nodes=list(range(len(node))))],nodes=node,meshes=mesh,materials=[dict(name='steel',pbrMetallicRoughness=dict(baseColorFactor=[.5,.5,.52,1],metallicFactor=.6,roughnessFactor=.5))],accessors=acc,bufferViews=view,buffers=[dict(byteLength=len(B))])).encode(); j+=b' '*(-len(j)%4)
    open(path,'wb').write(struct.pack('<III',0x46546C67,2,28+len(j)+len(B))+struct.pack('<II',len(j),0x4E4F534A)+j+struct.pack('<II',len(B),0x004E4942)+B)
if __name__=='__main__':
    K=pieces(); at=0; P={}
    c=np.array([[x,y,z] for x in (-.1,.1) for y in (-.1,.1) for z in (-.1,.1)]); q=[(0,1,3,2),(4,6,7,5),(0,4,5,1),(2,3,7,6),(0,2,6,4),(1,5,7,3)]
    m=M()
    for f in q: m.quad(*[c[i] for i in f])
    P['REF']=(np.array(m.t),None)
    for k,(T,s) in K.items(): # side by side, so that nothing lies in anything: the game only uses sizes and shapes
        at+=6; P[k]=(T+np.array([at,0,0]),None); print(k,len(T),np.ptp(T.reshape(-1,3),axis=0).round(3).tolist(),((T.reshape(-1,3).max(0)+T.reshape(-1,3).min(0))/2).round(3).tolist())
    write(sys.argv[1],P)
