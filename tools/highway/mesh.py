"""R176. HARBOR EXPRESSWAY as meshes: python3 mesh.py /tmp/landgeo.json PAGE(_c,_r,_n.png) OUT.glb [LOOK.jpg]
The deck follows the plan of module Land (tools/land/dump.luau). Pieces of about a thousand studs; `lamp*` are the heads of the lamps and the beads on the cables (neon after dark), `red*` the
beacons on the towers. Everything is written 20 times smaller, REF is 4 studs high. Three pages: 0 the highway (page.py), 1 the roads that lead on to it (tools/land/road.jpg)."""
import sys,os,json,math,numpy as np,cv2; here=os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0,here); import glb
J=json.load(open(sys.argv[1])); W=64.; L=128.; GAP,APRON=J['highway']['gap'],J['highway']['apron']; RW=next(w for w in J['paths'] if w.get('deck') and not w.get('spur')); H=RW['half']; P=np.array(RW['p'],float); M=[]
# what a strip takes from the page, in studs across it
ROAD=lambda o: abs(o)-1.6; PLAIN=(48.2,49.2)
class Mesh:
    def __init__(s): s.v,s.n,s.t,s.f=[],[],[],[]
    def grid(s,V,UV,flip=False):
        V=np.asarray(V,float); a,b=V.shape[:2]; o=sum(len(q) for q in s.v); du=np.gradient(V,axis=1); dv=np.gradient(V,axis=0); n=np.cross(dv,du); n/=np.maximum(np.linalg.norm(n,axis=-1,keepdims=True),1e-9); i,j=np.meshgrid(np.arange(a-1),np.arange(b-1),indexing='ij'); A=(i*b+j).ravel(); B=A+1; C=A+b; D=C+1; f=np.concatenate([np.stack([A,C,B],1),np.stack([B,C,D],1)])
        if not flip: f=f[:,::-1]; n=-n
        s.v.append(V.reshape(-1,3)); s.n.append(n.reshape(-1,3)); s.t.append(np.asarray(UV,float).reshape(-1,2)); s.f.append(f+o)
    def box(s,cx,cz,y0,y1,a,b,fx,fz,u=(54.2,58.3),top=1.): # a: half across, b: half along the direction fx,fz; top: how much of it is left above
        def p(i,j,y): k=top if y==y1 else 1.; return [cx-fz*i*a*k+fx*j*b*k,y,cz+fx*i*a*k+fz*j*b*k]
        for (i0,j0),(i1,j1) in (((1,1),(1,-1)),((1,-1),(-1,-1)),((-1,-1),(-1,1)),((-1,1),(1,1))): h=(y1-y0)/L; s.face([p(i0,j0,y1),p(i1,j1,y1),p(i0,j0,y0),p(i1,j1,y0)],[[u[0]/W,0],[u[1]/W,0],[u[0]/W,h],[u[1]/W,h]],(cx,(y0+y1)/2,cz))
        for y in (y0,y1): s.face([p(1,1,y),p(1,-1,y),p(-1,1,y),p(-1,-1,y)],[[u[0]/W,0],[u[1]/W,0],[u[0]/W,.03],[u[1]/W,.03]],(cx,(y0+y1)/2,cz))
    def face(s,q,uv,mid): # four corners a b / c d, looks away from mid
        q=np.array(q,float); n=np.cross(q[1]-q[0],q[2]-q[0]); out=(n*(q.mean(0)-np.array(mid))).sum()>0; n=n/np.maximum(np.linalg.norm(n),1e-9)*(1 if out else -1); o=sum(len(k) for k in s.v); s.v.append(q); s.n.append(np.repeat(n[None],4,0)); s.t.append(np.array(uv,float)); f=np.array([[0,1,2],[1,3,2]]); s.f.append((f if out else f[:,::-1])+o)
    def tube(s,pts,r,u=(58.8,60.8),k=6):
        pts=np.array(pts,float); t=np.gradient(pts,axis=0); t/=np.linalg.norm(t,axis=1,keepdims=True); up=np.array([0,1.,0]); x=np.cross(up,t); x/=np.maximum(np.linalg.norm(x,axis=1,keepdims=True),1e-9); y=np.cross(t,x); a=np.arange(k+1)/k*2*math.pi; V=pts[:,None]+r*(np.cos(a)[None,:,None]*x[:,None]+np.sin(a)[None,:,None]*y[:,None]); d=np.r_[0,np.cumsum(np.linalg.norm(np.diff(pts,axis=0),axis=1))]
        o=sum(len(q) for q in s.v); n=(V-pts[:,None])/r; m,w=V.shape[:2]; i,j=np.meshgrid(np.arange(m-1),np.arange(w-1),indexing='ij'); A=(i*w+j).ravel(); B=A+1; C=A+w; D=C+1; f=np.concatenate([np.stack([A,B,C],1),np.stack([B,D,C],1)]); v=V.reshape(-1,3); tri=v[f[0]]; nn=np.cross(tri[1]-tri[0],tri[2]-tri[0]); f=f if (nn*n.reshape(-1,3)[f[0][0]]).sum()>0 else f[:,::-1]
        s.v.append(v); s.n.append(n.reshape(-1,3)); s.t.append(np.stack([np.broadcast_to(np.linspace(u[0]/W,u[1]/W,w),(m,w)),np.repeat(d[:,None]/L,w,1)],-1).reshape(-1,2)); s.f.append(f+o)
    def out(s,name,page=0): return (name,np.concatenate(s.v)/20,np.concatenate(s.f),np.concatenate(s.n),np.concatenate(s.t),page)
def at(P,s): # x z y fx fz along a path
    step=(len(P)-1)/total(P); k=np.clip(np.asarray(s,float)*step,0,len(P)-1.0001); i=k.astype(int); t=(k-i)[:,None]; q=P[i]*(1-t)+P[i+1]*t; q[:,3:5]/=np.hypot(q[:,3],q[:,4])[:,None]; return q
def total(P): return float(np.hypot(np.diff(P[:,0]),np.diff(P[:,1])).sum())
def along(P,a,b,lim=.9993): # places between a and b, close together where the road bends or climbs
    s=[a]
    while s[-1]<b-.5:
        d=128.
        while d>16:
            p,o,q=at(P,[s[-1],(s[-1]+min(b,s[-1]+d))/2,min(b,s[-1]+d)])
            if p[3]*q[3]+p[4]*q[4]>lim and abs(o[2]-(p[2]+q[2])/2)<.06: break
            d/=2
        e=min(b,s[-1]+d); s.append(b if b-e<6 else e)
    return np.array(s)
def strip(m,P,s,prof,flip=False,v0=None,w=W,l=L): # prof: across, up, u (studs on the page)
    q=at(P,s); x,z,y,fx,fz=q.T; V=np.stack([np.stack([x-fz*o,y+h,z+fx*o],-1) for o,h,_ in prof],1); t=np.asarray(s)/l; m.grid(V,np.stack([np.stack([np.full(len(s),u/w),t],-1) for _,_,u in prof],1),flip)
LEN=total(P); EX=[e['s'] for e in J['exits']]; Y=.05
def split(a,b): # the parts of a..b where the walls stand
    c=[a]; out=[]
    for e in EX:
        if e-GAP<b and e+GAP>a: out.append((c[-1],max(a,e-GAP))); c.append(min(b,e+GAP))
    out.append((c[-1],b)); return [(x,y) for x,y in out if y-x>1]
MED=[(-1.6,0,49.4),(-1.05,.95,50.3),(-.4,3.1,52.5),(.4,3.1,53.3),(1.05,.95,55.4),(1.6,0,56.3)]; MED=[(o,h,u if u<54 else 53.9-(u-53.3)) for o,h,u in MED] # the same cast wall on its other side
# ---- the great bridge: towers left and right of its highest place
top=int(np.argmax(P[:,2])); ST=top/(len(P)-1)*LEN; SPAN=430; TOWER=[ST-SPAN,ST+SPAN]; ENDS=[ST-SPAN*1.95,ST+SPAN*1.95]
step=132.; piers=[s for s in np.arange(66,LEN-10,LEN/round(LEN/step)) if not(TOWER[0]-40<s<TOWER[1]+40)]; lampat=np.arange(0,LEN-10,LEN/round(LEN/step)); CUT=np.linspace(0,LEN,round(LEN/1040)+1)
for c,(a,b) in enumerate(zip(CUT[:-1],CUT[1:])):
    m=Mesh(); g=Mesh(); s=along(P,a,b)
    for k in (-1,1):
        pr=[(k*1.6,Y,0.),(k*H,Y,H-1.6)]; strip(m,P,s,pr if k>0 else pr[::-1])
    strip(m,P,s,[(-1.6,Y-.004,PLAIN[0]),(1.6,Y-.004,PLAIN[1])])
    for u,v in split(a,b): strip(m,P,along(P,u,v),[(o,h+Y,t) for o,h,t in MED]); strip(m,P,along(P,u,v),[(H-.12,-.8,49.4),(H+.12,2.7,52.1),(H+.9,2.7,53.0),(H+.9,-2.6,58.2)])
    for u,v in split(a,b): strip(m,P,along(P,u,v),[(H+.3,3.45,58.7),(H+.3,3.85,59.4),(H+.7,3.85,60.0),(H+.7,3.45,60.8)])
    for e in EX: # before a junction: the edge of the deck under the plate
        if a<=e<b: strip(m,P,along(P,e-GAP,e+GAP),[(H+.9,-.2,53.4),(H+.9,-2.6,58.2)])
    strip(m,P,s,[(-H-.9,-2.6,58.2),(-H-.9,2.7,53.0),(-H-.12,2.7,52.1),(-H+.12,-.8,49.4)]); strip(m,P,s,[(-H-.7,3.45,60.8),(-H-.7,3.85,60.0),(-H-.3,3.85,59.4),(-H-.3,3.45,58.7)])
    strip(m,P,s,[(H+.9,-2.6,54.2),(44,-3.5,55.3),(21,-6.4,58.2),(-21,-6.4,54.2),(-44,-3.5,55.3),(-H-.9,-2.6,58.2)])
    for p in piers:
        if a<=p<b:
            x,z,y,fx,fz=at(P,[p])[0]; m.box(x,z,y-9.6,y-6.3,25,3.2,fx,fz)
            for k in (-1,1): cx,cz=x-fz*k*17,z+fx*k*17; m.box(cx,cz,-30,y-9.5,3.4,2.7,fx,fz); m.box(cx,cz,-12,-4.4,6.4,5.6,fx,fz,top=.8)
    for p in lampat:
        if a<=p<b and all(abs(p-e)>GAP+3 for e in EX):
            x,z,y,fx,fz=at(P,[p])[0]; m.box(x,z,y+3,y+33.5,.42,.42,fx,fz,(61.3,63.7),.6); m.box(x,z,y+33.2,y+33.7,10.5,.24,fx,fz,(61.3,63.7))
            for k in (-1,1): g.box(x-fz*k*9.6,z+fx*k*9.6,y+32.5,y+33.1,1.7,.55,fx,fz)
    M.append(m.out('road%02d'%(c+1)))
    if g.v: M.append(g.out('lamp%02d'%(c+1),None))
# towers and cables
TALL=128.; red=Mesh()
for c,s in enumerate(TOWER):
    m=Mesh(); x,z,y,fx,fz=at(P,[s])[0]
    for k in (-1,1):
        o=H+7.5; cx,cz=x-fz*k*o,z+fx*k*o; m.box(cx,cz,-34,-3,13,16,fx,fz,top=.9); m.box(cx,cz,-4,y+TALL,5.6,7.4,fx,fz,(58.7,60.8),.74); m.box(cx,cz,y+TALL,y+TALL+4,5.2,6.6,fx,fz,(58.7,60.8),.6); red.box(cx,cz,y+TALL+4,y+TALL+6.4,1.,1.,fx,fz)
    for h,t in ((-9,5),(46,6),(TALL-13,9)): m.box(x,z,y+h-t/2,y+h+t/2,H+6,4.4 if h>0 else 6,fx,fz,(58.7,60.8))
    for h in (70,92): # crossed bars between the legs
        for k in (-1,1): a=np.array([x-fz*-k*(H+5),y+h-20,z+fx*-k*(H+5)]); b=np.array([x-fz*k*(H+5),y+h+16,z+fx*k*(H+5)]); m.tube([a,(a+b)/2,b],1.5) if h==70 else None
    M.append(m.out('tower%d'%(c+1)))
M.append(red.out('red01',None)); beads=Mesh()
for k in (-1,1):
    m=Mesh(); o=k*(H+7.5)
    def cable(s): # height of the cable above the deck's plan
        if s<TOWER[0]: t=(s-ENDS[0])/(TOWER[0]-ENDS[0]); return 2.5*(1-t)+TALL*t-26*t*(1-t)
        if s>TOWER[1]: t=(ENDS[1]-s)/(ENDS[1]-TOWER[1]); return 2.5*(1-t)+TALL*t-26*t*(1-t)
        t=(s-ST)/SPAN; return 9+(TALL-9)*t*t
    s=np.concatenate([np.linspace(ENDS[0],TOWER[0],9),np.linspace(TOWER[0],TOWER[1],23)[1:],np.linspace(TOWER[1],ENDS[1],9)[1:]]); q=at(P,s); base=np.interp(s,[ENDS[0],TOWER[0],ST,TOWER[1],ENDS[1]],[at(P,[e])[0][2] for e in (ENDS[0],TOWER[0],ST,TOWER[1],ENDS[1])]); wide=np.interp(s,[ENDS[0],TOWER[0],TOWER[1],ENDS[1]],[H+1.5,H+7.5,H+7.5,H+1.5])*k
    C=np.stack([q[:,0]-q[:,4]*wide,base+[cable(e) for e in s],q[:,1]+q[:,3]*wide],1); m.tube(C,1.15)
    for e in np.arange(ENDS[0]+36,ENDS[1]-30,36):
        if min(abs(e-t) for t in TOWER)<14: continue
        r=at(P,[e])[0]; w=np.interp(e,s,wide); cx,cz=r[0]-r[4]*w,r[1]+r[3]*w; yy=np.interp(e,s,C[:,1]); m.box(cx,cz,r[2]-1,yy,.24,.24,r[3],r[4],(61.3,63.7)); beads.box(cx,cz,yy-.2,yy+2,.6,.6,r[3],r[4])
        m.box(r[0]-r[4]*(w+k*(H+.9))/2,r[1]+r[3]*(w+k*(H+.9))/2,r[2]-2.4,r[2]-1,abs(w-k*(H+.9))/2+.4,.5,r[3],r[4],(61.3,63.7)) # what the hangers hold
    M.append(m.out('cable%d'%(1 if k<0 else 2)))
M.append(beads.out('lampbeads',None))
# ---- the roads on to it
R1=lambda a: a
for c,w in enumerate([w for w in J['paths'] if w.get('spur')]):
    S=np.array(w['p'],float); h=w['half']; n=total(S); end=n-H; i0=int(np.argmax(S[:,2]>.2)); s0=max(0,(i0-1)/(len(S)-1)*n); m=Mesh(); g=Mesh(); s=along(S,0,end+1)
    f=Mesh(); strip(f,S,s,[(-h,Y+.012,.05),(-h*.5,Y+.05,7.5),(0,Y+.07,15),(h*.5,Y+.05,22.5),(h,Y+.012,29.95)],w=48.,l=48.)
    low=along(S,0,min(n,s0+24)); strip(f,S,low,[(-h-5,-.5,30.1),(-h-2.6,-.18,33),(-h+.05,.04,35.9)],w=48.,l=48.); strip(f,S,low,[(h-.05,.04,35.9),(h+2.6,-.18,33),(h+5,-.5,30.1)],w=48.,l=48.); M.append(f.out('spur%d'%(c+1),1))
    hi=along(S,s0,n-APRON); strip(m,S,hi,[(h-.12,-.9,49.4),(h+.12,2.7,52.1),(h+.9,2.7,53.0),(h+.9,-3.2,58.2)]); strip(m,S,hi,[(-h-.9,-3.2,58.2),(-h-.9,2.7,53.0),(-h-.12,2.7,52.1),(-h+.12,-.9,49.4)]); strip(m,S,along(S,s0,end+1),[(h+.9,-3.2,54.2),(0,-4.,56.2),(-h-.9,-3.2,58.2)])
    for e in np.arange(n-APRON-40,s0,-88):
        x,z,y,fx,fz=at(S,[e])[0]
        if y>6: m.box(x,z,y-6.4,y-3.4,h-1,2.4,fx,fz); [m.box(x-fz*k*10,z+fx*k*10,-28,y-6.3,2.5,2.1,fx,fz) for k in (-1,1)]
    for j,e in enumerate(np.arange(n-APRON-30,s0+20,-96)): # lamps on one side and the other
        x,z,y,fx,fz=at(S,[e])[0]; k=1 if j%2 else -1; cx,cz=x-fz*k*(h+.5),z+fx*k*(h+.5); m.box(cx,cz,y+2.6,y+27,.32,.32,fx,fz,(61.3,63.7),.6); m.box(cx+fz*k*4,cz-fx*k*4,y+26.7,y+27.1,4.4,.2,fx,fz,(61.3,63.7)); g.box(cx+fz*k*7.4,cz-fx*k*7.4,y+26.1,y+26.6,1.4,.5,fx,fz)
    x,z,y,fx,fz=at(S,[n])[0]; near=lambda u,v,hh:[x-fx*v-fz*u,y+hh,z-fz*v+fx*u] # the plate before the highway: u across the road that comes, v from the middle of the highway
    for a,b,u,v in ((-GAP,-h,H-10,APRON),(h,GAP,H-10,APRON)): m.grid([[near(a,v,Y-.02),near(b,v,Y-.02)],[near(a,u,Y-.02),near(b,u,Y-.02)]],[[[PLAIN[0]/W,a/L],[PLAIN[0]/W,b/L]],[[PLAIN[1]/W,a/L],[PLAIN[1]/W,b/L]]],True)
    FINE=at(P,np.arange(0,LEN,2.)) # the ramp is not quite square to the highway
    for k in (-1,1):
        lo,hi=H-20,APRON
        for _ in range(12):
            e=(lo+hi)/2; q=near(k*GAP,e,0); far=np.min(np.hypot(FINE[:,0]-q[0],FINE[:,1]-q[2])); lo,hi=(e,hi) if far<H else (lo,e)
        edge=lo-.2
        for (a,b),(c_,d) in (((GAP,edge),(GAP,APRON)),((h,APRON),(GAP,APRON))):
            q0,q1=near(k*a,b,0),near(k*c_,d,0); l=math.hypot(q1[0]-q0[0],q1[2]-q0[2]); m.box((q0[0]+q1[0])/2,(q0[2]+q1[2])/2,y-3,y+2.7,.45,l/2+.4,(q1[0]-q0[0])/l,(q1[2]-q0[2])/l,(49.6,53.8))
        m.box(near(k*(GAP+h)/2,0,0)[0]-fx*(H+APRON)/2,near(k*(GAP+h)/2,0,0)[2]-fz*(H+APRON)/2,y-3,y-.2,(GAP-h)/2,(APRON-H)/2,fx,fz)
    M.append(m.out('ramp%d'%(c+1)))
    if g.v: M.append(g.out('lampramp%d'%(c+1),None))
pg=sys.argv[2]; rd=lambda f: cv2.imread(pg+f)[...,::-1]; road=cv2.imread(here+'/../land/road.jpg')[...,::-1]
pages={0:(rd('_c.png'),cv2.imread(pg+'_r.png',0),rd('_n.png')),1:(road,np.full((128,128),237,np.uint8),None)}
glb.write(sys.argv[3],M,pages)
for m in M:
    z=np.ptp(m[1],0)*20
    if z.max()>2048 or len(m[2])>19000 or os.environ.get('ALL'): print(m[0],len(m[2]),z.round(),'TOO MUCH' if z.max()>2048 or len(m[2])>19000 else '')
print(len(M),'pieces',sum(len(m[2]) for m in M),'triangles',os.path.getsize(sys.argv[3]),'bytes; length',round(LEN),'towers',[round(t) for t in TOWER])
