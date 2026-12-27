import re,sys,numpy as np,cv2,glob,os,lab,eng,holes
G=open('/home/claude/ai-startup-sit/src_r55/Geometry.lua').read(); V3=G[G.index('G.V3={'):]
def doors(n):
    m=re.search(r'\b%s=\{'%n,V3); 
    if not m: return None
    t=V3[m.start():m.start()+9000]; k=t.find('doors='); 
    if k<0 or k>3000: return None
    out={}
    for s in 'LR':
        q=re.search(s+r'=\{x=([-\d.]+),z=([-\d.]+),z1=([-\d.]+),y0=([-\d.]+),y1=([-\d.]+)\}',t[k:k+400]); 
        if q: out[s]=[float(a) for a in q.groups()]
    return out
def field(c,dents,roof):
    R=c.bind; D=lab.crush(R,dents,c.dims['width']/2,c.dims['height'],roof); ax=[np.unique(np.round(R[:,k],3)) for k in range(3)]; ix=[np.argmin(abs(R[:,k][:,None]-v[None]),1) for k,v in enumerate(ax)]; F=np.zeros((*[len(a) for a in ax],3)); F[ix[0],ix[1],ix[2]]=D
    def at(p):
        o=[]; 
        for k,a in enumerate(ax): i=int(np.clip(np.searchsorted(a,p[k])-1,0,len(a)-2)); o.append((i,float(np.clip((p[k]-a[i])/(a[i+1]-a[i]),0,1))))
        d=np.zeros(3)
        for a in (0,1):
            for b in (0,1):
                for e in (0,1): d+=F[o[0][0]+a,o[1][0]+b,o[2][0]+e]*(o[0][1] if a else 1-o[0][1])*(o[1][1] if b else 1-o[1][1])*(o[2][1] if e else 1-o[2][1])
        return d
    return at
def fit(at,h):
    x,z0,z1,y0,y1=h; ym=y0+(y1-y0)*.62; P=np.array([[x,y0,z0],[x,ym,z0],[x,y0,z1],[x,ym,z1]]); Q=np.array([p+at(p) for p in P]); al=(Q[2]+Q[3]-Q[0]-Q[1])/2; up=(Q[1]+Q[3]-Q[0]-Q[2])/2; Z=al/np.linalg.norm(al); Y=up-Z*(up@Z); Y/=np.linalg.norm(Y); X=np.cross(Y,Z)
    return np.stack([X,Y,Z],1),Q.mean(0),P.mean(0),np.clip(np.linalg.norm(al)/(z1-z0),.72,1.12),np.clip(np.linalg.norm(up)/(ym-y0),.8,1.08)
def withdoors(c,dents,roof,hide):
    P=c.bent(dents,roof,hide); D=doors(c.name); at=field(c,dents,roof); out=[]
    F={s:fit(at,D[s]) for s in D} if D else {}
    for p in P:
        s=p['name'][1] if p['name'][0]=='O' else None
        if s in F:
            R,c1,c0,sz,sy=F[s]; q=dict(p); q['T']=((p['T']-c0)*np.array([1,sy,sz]))@R.T+c1; q['N']=p['N']@R.T; p=q
        out.append(p)
    return out
def both(P):
    out=[]; paint=any(p['cat']=='P' for p in P)
    for p in P:
        if p['cat']=='N' and paint: continue
        out.append(p)
        if p['cat']!='G': q=dict(p); q['T']=p['T'][:,[0,2,1]]; q['N']=-p['N'][:,[0,2,1]]; q['U']=p['U'][:,[0,2,1]]; out.append(q)
    return out
if __name__=='__main__':
    rows=[]
    for n in sys.argv[2:]:
        c=lab.Car(n); ims=[]
        for t,d,roof,hide,yaws in eng.CASES:
            im=holes.view(both(withdoors(c,d(c.dims),roof,hide)),c.tex,yaws[0],14,460,300,0).copy(); cv2.putText(im,f'{n} {t}',(6,14),0,.42,(0,0,255),1,cv2.LINE_AA); ims.append(im)
        rows.append(np.hstack(ims))
    cv2.imwrite(sys.argv[1],cv2.resize(np.vstack(rows),None,fx=.8,fy=.8,interpolation=cv2.INTER_AREA))
