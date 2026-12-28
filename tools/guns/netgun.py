"""R102: the net gun (instead of the stun gun) and the net that falls on somebody. Own shapes, no textures, no sources.
Axes of a weapon: grip at the origin, -z forward, y up. python3 netgun.py OUTDIR  -> g59_netgun.glb, net_dome.glb and pictures"""
import sys,os; sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
import build,forge,numpy as np,cv2
pi=np.pi
def out(T,c=None): # triangles of a convex body turned outwards
    T=np.asarray(T,float); c=T.reshape(-1,3).mean(0) if c is None else np.asarray(c,float)
    n=np.cross(T[:,1]-T[:,0],T[:,2]-T[:,0]); bad=((T.mean(1)-c)*n).sum(1)<0; T[bad]=T[bad][:,::-1]; return T
def hull(rings,cap=True): # rings of equal length one after another -> a closed body
    R=[np.asarray(r,float) for r in rings]; T=[]
    for a,b in zip(R,R[1:]):
        n=len(a)
        for i in range(n): j=(i+1)%n; T+=[[a[i],a[j],b[j]],[a[i],b[j],b[i]]]
    if cap:
        for r in (R[0],R[-1]):
            for i in range(1,len(r)-1): T.append([r[0],r[i],r[i+1]])
    return np.array(T)
def oct_(w,h,c): x,y=w/2,h/2; return np.array([[-x+c,-y],[x-c,-y],[x,-y+c],[x,y-c],[x-c,y],[-x+c,y],[-x,y-c],[-x,-y+c]])
def bar(sec,at): # an eight-sided section carried along z: sec=[(z,w,h,chamfer,y)]
    return out(hull([np.c_[oct_(w,h,c)+[0,y],np.full(8,z)] for z,w,h,c,y in sec]),at)
def lathe(prof,cy,n=20,cap=True): a=np.arange(n)*2*pi/n; return hull([np.c_[np.cos(a)*r,np.sin(a)*r+cy,np.full(n,z)] for z,r in prof],cap)
def ball(c,r,n=10,m=6):
    a=np.arange(n)*2*pi/n; R=[np.c_[np.cos(a)*np.sin(t)*r,np.sin(a)*np.sin(t)*r,np.full(n,np.cos(t)*r)]+c for t in np.linspace(.12,pi-.12,m)]; return out(hull(R),c)
def rod(a,b,r,n=3):
    a,b=np.asarray(a,float),np.asarray(b,float); d=b-a; l=np.linalg.norm(d); d/=l; s=np.cross(d,[0,1,0] if abs(d[1])<.9 else [1,0,0]); s/=np.linalg.norm(s); u=np.cross(d,s)
    k=np.arange(n)*2*pi/n+pi/2; o=(np.cos(k)[:,None]*s+np.sin(k)[:,None]*u)*r; return out(hull([a+o,b+o]),(a+b)/2)
def tilt(T,ang,at):
    c,s=np.cos(ang),np.sin(ang); R=np.array([[1,0,0],[0,c,-s],[0,s,c]]); return (T-at)@R.T+at
def gun():
    Y=.17; M=[]
    def add(n,*T): M.append((n,np.concatenate(T)))
    grip=out(hull([np.c_[oct_(w,d,.05)[:,0],np.full(8,y),oct_(w,d,.05)[:,1]+z] for y,w,d,z in ((.10,.17,.27,.02),(-.12,.18,.24,.03),(-.30,.17,.23,.05),(-.52,.19,.26,.09),(-.58,.17,.23,.09))]))
    guard=[rod([0,-.10-.10*np.sin(t),-.20-.13*np.cos(t)*1.0],[0,-.10-.10*np.sin(u),-.20-.13*np.cos(u)],.022,5) for t,u in zip(np.linspace(0,pi,9)[:-1],np.linspace(0,pi,9)[1:])]
    add('B_poly_23282F',grip,*guard,bar([(.02,.10,.05,.015,-.02),(-.33,.10,.05,.015,-.02)],None),rod([0,.02,-.17],[0,-.13,-.20],.024,5))
    add('B_poly_3D566E',bar([(.27,.15,.17,.04,Y+.0),(.22,.22,.27,.05,Y),(-.42,.22,.27,.05,Y),(-.46,.18,.22,.05,Y)],None))
    add('B_steel_2C3138',bar([(.16,.09,.05,.012,Y+.155),(-.40,.09,.05,.012,Y+.155)],None),out(lathe([(-.52,.158),(-.56,.168),(-.60,.158)],Y)),out(lathe([(-.72,.158),(-.76,.168),(-.80,.158)],Y)),
        bar([(-.36,.05,.10,.01,Y+.20),(-.40,.05,.10,.01,Y+.20)],None),bar([(.13,.12,.09,.01,Y+.20),(.10,.12,.09,.01,Y+.20)],None))
    add('B_poly_E07A24',out(lathe([(-.44,.135),(-.46,.148),(-.84,.148),(-.86,.14)],Y)))
    # the horn: outside, rim, inside
    horn=lathe([(-.84,.150),(-.92,.165),(-1.02,.215),(-1.12,.262),(-1.16,.268),(-1.16,.240),(-1.11,.232),(-1.01,.185),(-.93,.13)],Y,24,False)
    n=np.cross(horn[:,1]-horn[:,0],horn[:,2]-horn[:,0]); c=horn.mean(1); k=np.arange(len(horn))//48 # eight bands, 48 triangles each: the last three look inwards
    want=np.where((k<4)[:,None],c-[0,Y,0],-(c-[0,Y,0])); want[:,2]=0; flip=(n*want).sum(1)<0; flip[k==4]=n[k==4][:,2]>0; horn[flip]=horn[flip][:,::-1]
    add('B_poly_F0A03C',horn)
    add('B_poly_15181C',out(lathe([(-.93,.135),(-.96,.15)],Y,16)))
    q=[]; r=.19
    for i in range(-2,3): q+=[rod([i*.075,Y-r*.8,-1.075],[i*.075,Y+r*.8,-1.075],.014),rod([-r*.8,Y+i*.075,-1.085],[r*.8,Y+i*.075,-1.085],.014)]
    add('B_poly_EADCB0',*q)
    add('B_steel_D9B13A',*[ball(np.array([sx*.125,Y+sy*.125,-1.135]),.058) for sx in(-1,1) for sy in(-1,1)])
    add('B_steel_C5CBD1',out(lathe([(-.36,.045),(-.39,.062),(-.74,.062),(-.79,.045),(-.81,.02)],Y-.205,14)))
    add('B_steel_8A9199',bar([(-.44,.05,.10,.01,Y-.16),(-.50,.05,.10,.01,Y-.16)],None),bar([(-.66,.05,.10,.01,Y-.16),(-.70,.05,.10,.01,Y-.16)],None))
    return M
def dome(): # lies over a person who sits on the ground looking along -z; the floor is y=0
    H,n,m=3.55,16,9; P=[]
    for i in range(m+1):
        t=i/m; y=H*(1-t)**1.0 if i else H; r=(1-min(1,(y/H))**2.7)**(1/1.9) if i else 0
        if i==m: r=1.10
        row=[]
        for j in range(n):
            a=(j+(i%2)*.5)*2*pi/n; w=1+t*t*(.07*np.sin(5*a)+.05*np.sin(9*a+1)); x=np.sin(a)*1.95*r*w; z=-np.cos(a)*(2.35 if np.cos(a)>0 else 1.65)*r*w
            sag=.10*t*(1-t)*4*np.sin(4*a+.7); row.append([x,max(.03,y+sag-(.05 if i==m else 0)+(.10*abs(np.sin(3*a)) if i==m else 0)),z-.10])
        P.append(row)
    S=[]
    for i in range(1,m):
        for j in range(n):
            k=(j+1)%n if i%2 else (j-1)%n
            S+=[rod(P[i][j],P[i+1][j],.034),rod(P[i][j],P[i+1][k],.034)]
    top=[0,H,-.10]
    for j in range(n): S.append(rod(top,P[1][j],.034))
    for j in range(n): S.append(rod(P[m][j],P[m][(j+1)%n],.05))
    W=[ball(np.array(P[m][j])+[0,.06,0],.15,8,5) for j in range(0,n,2)]
    return [('N_cloth_F1E2B4',np.concatenate(S)),('W_steel_D9B13A',np.concatenate(W))]
if __name__=='__main__':
    o=sys.argv[1]; os.makedirs(o,exist_ok=True)
    import zrender,gv
    for name,M in (('g59_netgun',gun()),('net_dome',dome())):
        build.write(f'{o}/{name}.glb',M+[build.ref()])
        T,C=build.soup(M); print(name,len(T),[(a,len(t)) for a,t in M],T.reshape(-1,3).min(0).round(2),T.reshape(-1,3).max(0).round(2))
        Q=(T-(T.reshape(-1,3).min(0)+T.reshape(-1,3).max(0))/2)/np.ptp(T.reshape(-1,3),0).max()
        im=[np.array(zrender.render(Q,C,y,p,620,460),dtype=np.uint8,copy=True) for y,p in ((.7,-.35),(pi/2,-.03),(2.5,-.25),(0.05,-.1))]
        cv2.imwrite(f'{o}/{name}.jpg',np.vstack([np.hstack(im[:2]),np.hstack(im[2:])])[...,::-1])
