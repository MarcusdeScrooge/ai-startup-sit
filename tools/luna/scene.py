import sys,glob,re,numpy as np,cv2
sys.path[:0]=['/home/claude/work']; import glbv
MESH={}
for f in glob.glob('/home/claude/work/luna/r97_*.glb')+glob.glob('/home/claude/work/luna/r9[89]_*.glb'):
    P,_=glbv.load(f)
    for p in P:
        v=p['T'].reshape(-1,3); lo,hi=v.min(0),v.max(0); MESH.setdefault(p['name'].split('__')[0][:8],[]).append((hi-lo,(p['T']-(lo+hi)/2)*[-1,1,-1],p['N']*[-1,1,-1]))
def cube():
    T=[];N=[]
    for ax in range(3):
        for sg in(-1,1):
            n=np.zeros(3);n[ax]=sg;u=np.zeros(3);u[(ax+1)%3]=1;w=np.cross(n,u);q=[n/2+a*u/2+b*w/2 for a,b in((-1,-1),(1,-1),(1,1),(-1,1))];T+=[[q[0],q[1],q[2]],[q[0],q[2],q[3]]];N+=[[n]*3]*2
    return np.array(T),np.array(N)
def cyl():
    a=np.arange(17)*2*np.pi/16;T=[];N=[]
    for i in range(16):
        p,q=[np.array([0,np.cos(b)/2,np.sin(b)/2]) for b in(a[i],a[i+1])];l,r=np.array([-.5,0,0]),np.array([.5,0,0]);T+=[[p+l,q+l,q+r],[p+l,q+r,p+r],[l,p+l,q+l],[r,p+r,q+r]];N+=[[p*2,q*2,q*2],[p*2,q*2,p*2],[[-1,0,0]]*3,[[1,0,0]]*3]
    return np.array(T,float),np.array(N,float)
CUBE,CYL=cube(),cyl()
def read(log,skip=()):
    out=[];miss={}
    for line in open(log,errors='ignore'):
        i=line.find('] LD ')
        if i<0: continue
        for r in line[i+5:].strip().split('|'):
            if r.count(';')!=4 or len(r.split(';')[4])!=6: cut=1; continue
            k,n,cf,s,c=r.split(';');cf=[float(q) for q in cf.split(',')];s=np.array([float(q) for q in s.split(',')]);R=np.array(cf[3:]).reshape(3,3);p=np.array(cf[:3])
            if n in skip: continue
            if k.isdigit():
                L=MESH.get(n) or MESH.get(n[:8]);
                if not L: miss[n]=miss.get(n,0)+1;continue
                q=min(L,key=lambda m:np.abs(m[0]-s).sum());T,N=q[1]*(s/np.maximum(q[0],1e-3)),q[2]
            else: T,N=(CYL if k=='C' else CUBE);T=T*s
            col=[int(c[j:j+2],16)/255 for j in(0,2,4)]
            out.append(dict(name=n,T=T@R.T+p,N=N@R.T,U=np.zeros((len(T),3,2)),c=col+[1],tex=-1,mat=''))
    print('parts',len(out),'missing',miss);return out
def shot(P,eye,at,W=960,H=540,f=.8,far=99999):
    eye,at=np.array(eye,float),np.array(at,float);d=at-eye;yaw=np.degrees(np.arctan2(d[0],-d[2]));pitch=np.degrees(np.arctan2(-d[1],np.hypot(d[0],d[2])))
    return glbv.view(P,[],yaw,pitch,W,H,persp=(eye,f*W))
if __name__=='__main__':
    P=read(sys.argv[1]); a=[shot(P,(-2950,90,1700),(-3700,40,1500)),shot(P,(-3380,14,1850),(-3700,14,1830)),shot(P,(-3600,60,2100),(-3800,20,1600)),shot(P,(-4300,160,3000),(-3950,0,2300)),shot(P,(-3820,18,1850),(-3650,16,1700)),shot(P,(-4440,24,3010),(-4430,6,2800)),shot(P,(-4120,14,1650),(-4060,12,1590)),shot(P,(-3870,12,1822),(-3880,8,1790))]
    cv2.imwrite('/tmp/sc.jpg',np.vstack([np.hstack(a[i:i+2]) for i in range(0,8,2)]))
