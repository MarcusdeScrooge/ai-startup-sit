"""R165: a picture of a quarter by the ocean before it is in the game: land and shore from tools/land/dump.luau, the houses of a plan (tools/map/plan.luau).
python3 shoreview.py OUT.jpg "eye" "to" fov plan.json PREFIX x0,z0,x1,z1 [hour: day|eve]"""
import sys,json,math; a_=sys.argv[1:]; s=open('/tmp/cityc.py').read(); s=s[:s.index('def main():')].replace("A=sys.argv[1:]; ","A=[]; "); exec(s)
OUT_,eye,to,fov,plan,pre,box_=a_[0],np.array([float(v) for v in a_[1].split(',')]),np.array([float(v) for v in a_[2].split(',')]),float(a_[3]),a_[4],a_[5],[float(v) for v in a_[6].split(',')]; eve=len(a_)>7 and a_[7]=='eve'
J=json.load(open('/tmp/landgeo.json')); Dg=np.array(J['depth'] if 'depth' in J else J['D'],float); st=16; gx=lambda i:-6200+st*(i+.5); gz=lambda k:-5504+st*(k+.5); rng=np.random.default_rng(5)
i0,i1=int((box_[0]+6200)/st),int((box_[2]+6200)/st); k0,k1=int((box_[1]+5504)/st),int((box_[3]+5504)/st); D_=Dg[k0:k1+1,i0:i1+1]; X_,Z_=np.meshgrid([gx(i) for i in range(i0,i1+1)],[gz(k) for k in range(k0,k1+1)])
t=np.clip(D_/74,0,1); Hh=np.where(D_>=74,-.3,np.where(D_>=0,-6+5.7*(t*(1.6-.6*t)),np.maximum(-26,-6+D_*.17))); P_=np.stack([X_,Hh,Z_],-1); h,w=D_.shape; I=np.arange(h*w).reshape(h,w)
def tone(d): n=rng.uniform(.93,1.07); return (np.array([.80,.72,.55]) if d<66 else np.array([.62,.60,.40]) if d<96 else np.array([.36,.45,.23]))*n
for k in range(h-1):
    for i in range(w-1): d=D_[k:k+2,i:i+2].mean(); 
rows=[]; cols=[]
for k in range(h-1):
    q=np.stack([I[k,:-1],I[k+1,:-1],I[k,1:],I[k,1:],I[k+1,:-1],I[k+1,1:]],1).reshape(-1,3); rows.append(q); cols.append(np.repeat(np.array([tone(d) for d in (D_[k,:-1]+D_[k+1,1:])/2]),2,0))
T_=np.concatenate(rows); add(P_.reshape(-1,3),T_,None,-1,(1,1,1)); C[-1][:]=np.concatenate(cols)
box((np.array([(box_[0]+box_[2])/2,-7.2,(box_[1]+box_[3])/2-1500]),np.eye(3)),(9000,2,9000),'2f6f86')
def strip(P,half):
    v=[];f=[]
    for i,p in enumerate(P): v+=[(p[0]-p[4]*half,.05+p[2],p[1]+p[3]*half),(p[0]+p[4]*half,.05+p[2],p[1]-p[3]*half)]
    f=[t_ for i in range(len(P)-1) for t_ in((2*i,2*i+2,2*i+1),(2*i+1,2*i+2,2*i+3))]; add(np.array(v,float),np.array(f),None,-1,hexc('4a4c4f'))
for p in J['paths']:
    if any(box_[0]<q[0]<box_[2] and box_[1]<q[1]<box_[3] for q in p['p']): strip(p['p'],p['half'])
for a,b,c,d in J['streets']:
    if a==c: box((np.array([a,-.95,(b+d)/2]),np.eye(3)),(35,2,abs(d-b)),'4a4c4f')
    else: box((np.array([(a+c)/2,-.95,b]),np.eye(3)),(abs(c-a),2,35),'4a4c4f')
d=json.load(open(plan)); GC=dict(Drive='b3a58c',Path='b9ae98',Deck='a88e68',Lot='55585c',Hedge='3b5a33'); pages=[]; off={}
for g in d['ground']: p,R=cf(g['cf']); box((p,R),g['s'],GC.get(g['k'],'8a857c'))
for h_ in d['houses']:
    key=D+pre+h_['k']+'.glb'; m,pic=lib(key)
    if key not in off: off[key]=len(pages); pages.extend(pic)
    p,R=cf(h_['cf'])
    for P,I_,uv,img in m: add(P@R.T+p,I_,uv,off[key]+img if img is not None else -1)
free=[(np.array(cf(h_['cf'])[0]),75) for h_ in d['houses']]
# homes for sale (Land.HOMES): name,s,set of the glb pairs house_NAME, room_NAME
for q_ in a_[8:]:
    nm,s_,set_=q_.split(','); K_=[p for p in J['paths'] if len(p['p'])>40][-1]['p']; n_=len(K_); L__=sum(math.hypot(K_[i+1][0]-K_[i][0],K_[i+1][1]-K_[i][1]) for i in range(n_-1)); pt=K_[max(0,min(n_-1,int(float(s_)/L__*(n_-1)+.5)))]; x,z=pt[0]-pt[4]*float(set_),pt[1]+pt[3]*float(set_); f_=unit(np.array([x-pt[0],0,z-pt[1]])); rt=np.cross(f_,[0,1,0]); R=np.stack([rt,np.array([0,1.,0]),-f_],1); p_=np.array([x,-.26,z]); print(nm,p_.round(1),'right',rt.round(2)); free.append((p_,95)); [free.append((p_+R@np.array([dx,0,dz]),44)) for dx in (-60,-20,20,50) for dz in (-30,30,70)]
    for part in ('house_','room_'):
        m,pic=lib('/home/claude/rooms/out/'+part+nm+'.glb'); o_=len(pages); pages.extend(pic)
        for P,I_,uv,img in m: add(P@R.T+p_,I_,uv,o_+img if img is not None else -1)
for _ in range(2600):
    x,z=rng.uniform(box_[0],box_[2]),rng.uniform(box_[1],box_[3]); i,k=int((x+6200)/st),int((z+5504)/st)
    if Dg[k,i]<110 or any((x-p[0])**2+(z-p[2])**2<r*r for p,r in free) or any(min((x-q[0])**2+(z-q[1])**2 for q in p['p'][::3])<44**2 for p in J['paths'] if len(p['p'])>40): continue
    s_=rng.uniform(9,17); y=-.3; box((np.array([x,y+4,z]),np.eye(3)),(1.4,9,1.4),'5a4632'); a=rng.uniform(0,6); c_,s2=math.cos(a),math.sin(a); R=np.array([[c_,0,s2],[0,1,0],[-s2,0,c_]]); n1,n2=5,8; aa=np.linspace(-1.5,1.5,n1); bb=np.linspace(0,2*math.pi,n2+1); P=np.array([[math.cos(u)*math.cos(v_)*s_*.62*rng.uniform(.86,1.12),math.sin(u)*s_*.55,math.cos(u)*math.sin(v_)*s_*.62*rng.uniform(.86,1.12)] for u in aa for v_ in bb]); I_=np.array([t_ for i in range(n1-1) for j in range(n2) for t_ in((i*(n2+1)+j,(i+1)*(n2+1)+j,i*(n2+1)+j+1),(i*(n2+1)+j+1,(i+1)*(n2+1)+j,(i+1)*(n2+1)+j+1))]); add(P@R.T+np.array([x,y+9+s_*.4,z]),I_,None,-1,np.array([.23,.34,.15])*rng.uniform(.8,1.15))
v=c32(np.concatenate(V)); u=np.concatenate(U); g=np.concatenate(G); c=np.concatenate(C); vs=L_.rt_new(v.ctypes.data,len(v),c32(np.ones(len(v)),np.int32).ctypes.data)
W,H=1600,900; z=unit(to-eye); x=unit(np.cross(z,[0,1,0])); y=np.cross(x,z); f=math.tan(math.radians(fov/2)); a,b=np.meshgrid((np.arange(W*2)+.5)/W-1,1-(np.arange(H*2)+.5)/H); d=unit(z+x*(a*f*W/H)[...,None]+y*(b*f)[...,None]).reshape(-1,3)
def trace(o,d): o,d=c32(o),c32(d); i=np.empty(len(d),np.int32); tt=np.empty(len(d),F32); w=np.empty((len(d),2),F32); L_.rt_trace(vs,o.ctypes.data,d.ctypes.data,None,len(d),0,i.ctypes.data,tt.ctypes.data,w.ctypes.data); return i,tt,w
up=np.clip(d[:,1:2],0,1)**.5; lo,hi=(np.array([1.,.72,.50]),np.array([.36,.46,.66])) if eve else (np.array([.76,.84,.90]),np.array([.30,.50,.78])); im=lo*(1-up)+hi*up; i,tt,w=trace(np.broadcast_to(eye,d.shape),d); ok=i>=0; j=i[ok]; ww=w[ok]; q=u[j]; m=q[:,0]*(1-ww[:,:1]-ww[:,1:])+q[:,1]*ww[:,:1]+q[:,2]*ww[:,1:]; col=c[j].copy(); pg=g[j]
for k in np.unique(pg):
    if k<0: continue
    q_=pg==k; P=pages[k]; S=P.shape; x_,y_=m[q_,0]%1*S[1]-.5,m[q_,1]%1*S[0]-.5; x0,y0=np.floor(x_).astype(int),np.floor(y_).astype(int); fx,fy=(x_-x0)[:,None],(y_-y0)[:,None]; g_=lambda yy,xx:P[np.clip(yy,0,S[0]-1),np.clip(xx,0,S[1]-1)]/255.; col[q_]=(g_(y0,x0)*(1-fx)+g_(y0,x0+1)*fx)*(1-fy)+(g_(y0+1,x0)*(1-fx)+g_(y0+1,x0+1)*fx)*fy
T=v.reshape(-1,3,3)[j]; n=unit(np.cross(T[:,1]-T[:,0],T[:,2]-T[:,0])); n*=np.where((n*d[ok]).sum(1)>0,-1,1)[:,None]; hit=eye+d[ok]*tt[ok][:,None]; sun=unit(np.array([-.75,.30,.45]) if eve else np.array([-.5,.75,.35])); si,_,_=trace(hit+n*.15+sun*.1,np.broadcast_to(sun,hit.shape)); lit=(si<0)*np.clip((n*sun).sum(1),0,1); sea=hit[:,1]<-6.05
sh=(.50+.14*n[:,1])[:,None]*(np.array([.86,.88,1.06]) if eve else np.array([.9,.97,1.08]))+lit[:,None]*(np.array([1.1,.74,.44]) if eve else np.array([.80,.72,.56])); col=np.clip(col*sh,0,1); fr=np.clip(1-np.abs(d[ok][:,1]),0,1)**4; col[sea]=col[sea]*(1-fr[sea][:,None])+(lo*.8+hi*.2)*fr[sea][:,None]; fog=(1-np.exp(-tt[ok]/7000.))[:,None]; im[ok]=col*(1-fog)+lo*fog
im=cv2.resize((np.clip(im,0,1)*255).astype(np.uint8).reshape(H*2,W*2,3),(W,H),interpolation=cv2.INTER_AREA); cv2.imwrite(OUT_,im[...,::-1],[1,88]); print(OUT_,len(v),'triangles')
