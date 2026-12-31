"""R163: looks at the films outside of the game. The engine test caper163 writes down what stands before the lens in the middle of every shot (positions of all parts,
the camera); this draws it with the baked models. Light and clothes are only roughly those of the game. python3 reel.py RAW.txt OUTDIR [part of a shot's name ...]"""
import sys,re,zlib,base64,json,math; FL='--flight' in sys.argv; sys.argv=[a for a in sys.argv if a!='--flight']; RAW,OUT_,WANT=sys.argv[1],sys.argv[2],sys.argv[3:]; s=open('/tmp/cityc.py').read(); exec(s[:s.index('def main():')].replace("A=sys.argv[1:]; ","A=[]; "))
import os; os.makedirs(OUT_,exist_ok=True)
t=zlib.decompress(base64.b64decode(''.join(re.findall(r'DUMPZ (\S+)',open(RAW,encoding='utf8').read())))).decode('utf8'); shots=[]
for l in t.split('\n'):
    q=l.split(' ')
    if q[0]=='SHOT': shots.append(dict(id=q[1],fov=float(q[2]),cam=[float(x) for x in q[3].split(',')],M=[],P=[]))
    elif q[0]=='M': shots[-1]['M'].append((q[1],[float(x) for x in q[2].split(',')],float(q[3])))
    elif q[0]=='P': shots[-1]['P'].append(([float(x) for x in q[1].split(',')],[float(x) for x in q[2].split(',')],q[3],' '.join(q[4:])))
def fr(c): return np.array(c[:3]),np.array(c[3:]).reshape(3,3)
n1,n2=9,14; aa=np.linspace(-math.pi/2,math.pi/2,n1); bb=np.linspace(-math.pi,math.pi,n2+1); e=lambda x,p:np.sign(x)*np.abs(x)**p
SPH=np.array([[ (e(math.cos(a),.55)*e(math.cos(b),.55)/2,e(math.sin(a),.55)/2,e(math.cos(a),.55)*e(math.sin(b),.55)/2) for b in bb] for a in aa]).reshape(-1,3); SI=np.array([t_ for i in range(n1-1) for j in range(n2) for t_ in((i*(n2+1)+j,(i+1)*(n2+1)+j,i*(n2+1)+j+1),(i*(n2+1)+j+1,(i+1)*(n2+1)+j,(i+1)*(n2+1)+j+1))])
BODY=('Head','Torso','Arm','Leg','Hand','Foot','Hair','Handle')
for sh in shots:
    if WANT and not any(w in sh['id'] for w in WANT): continue
    for L in(V,U,G,C): L.clear()
    pages=[]; EM=[]; den=850<sh['cam'][1]<1000; name=sh['id']; sky_=FL and (name.startswith('jump') or name in('inside_2_brake','inside_4_big')) or sh['cam'][1]>1000; yard=FL and not den and not sky_; use=[(k,c,z) for k,c,z in sh['M']]
    if yard: box((np.array([5600.,-1.,2600]),np.eye(3)),(2600,2,2196),'5c5f5e'); box((np.array([5700.,-.9,1755]),np.eye(3)),(2300,2,90),'3a3d40'); [box((np.array([4600.+i*60,.12,1755]),np.eye(3)),(26,.1,1.6),'d8dad8') for i in range(36)]
    if not den and not FL: use+=[(D+'up_museum.glb',[0,0,0,1,0,0,0,1,0,0,0,1],1.),(D+'up_museum_in.glb',[0,0,0,1,0,0,0,1,0,0,0,1],1.)]; box((np.array([0,-1.,0]),np.eye(3)),(900,2,900),'5a5f58')
    for k,c,z in use:
        m,pic=lib(k if '/' in k else D+'cp_'+k+'.glb'); o=len(pages); pages.extend(pic); p,R=fr(c)
        for P,I,uv,img in m: add((P*z)@R.T+p,I,uv,o+img if img is not None else -1); EM.append(np.full(len(I),2 if k=='den' or not den and '/' in k else 1))
    if yard: EM.insert(0,np.zeros(12*38))
    if not den and not FL: EM.insert(0,np.zeros(12))
    for siz,c,col,nm in sh['P']:
        p,R=fr(c); hx_=col; col=hexc(col); fig=any(b in nm for b in BODY)
        add((SPH*np.array(siz)*(.78 if nm=='Handle' else 1.06 if fig else 1))@R.T+p,SI,None,-1,col) if fig or nm=='' else box((p,R),siz,hx_); EM.append(np.full(len(G[-1]),3 if fig else 0))
    v=c32(np.concatenate(V)); u=np.concatenate(U); g=np.concatenate(G); c=np.concatenate(C); em=np.concatenate(EM); vs=L_.rt_new(v.ctypes.data,len(v),c32(np.ones(len(v)),np.int32).ctypes.data)
    eye,R=fr(sh['cam']); W,H=960,540; SS=2; f=math.tan(math.radians(sh['fov']/2)); a,b=np.meshgrid((np.arange(W*SS)+.5)/W/SS*2-1,1-(np.arange(H*SS)+.5)/H/SS*2); d=unit((np.stack([a*f*W/H,b*f,-np.ones_like(a)],-1).reshape(-1,3))@R.T)
    def trace(o,d): o,d=c32(o),c32(d); i=np.empty(len(d),np.int32); tt=np.empty(len(d),F32); w=np.empty((len(d),2),F32); L_.rt_trace(vs,o.ctypes.data,d.ctypes.data,None,len(d),0,i.ctypes.data,tt.ctypes.data,w.ctypes.data); return i,tt,w
    night=not FL and name.startswith(('night','trap','leave')); inside=not den and not FL and (name.startswith('trap') or name.endswith(('ropes','walk','gold','gold2')))
    top,low=(np.array([.02,.03,.07]),np.array([.10,.13,.24])) if night else (np.array([.30,.38,.58]),np.array([.95,.66,.44])) ; up=np.clip(d[:,1:2],0,1)**.6; im=low*(1-up)+top*up; i,tt,w=trace(np.broadcast_to(eye,d.shape),d); ok=i>=0; j=i[ok]; ww=w[ok]; q=u[j]; m=q[:,0]*(1-ww[:,:1]-ww[:,1:])+q[:,1]*ww[:,:1]+q[:,2]*ww[:,1:]; col=c[j].copy(); pg=g[j]
    for k in np.unique(pg):
        if k<0: continue
        z=pg==k; P=pages[k]; S=P.shape; x_,y_=m[z,0]%1*S[1]-.5,m[z,1]%1*S[0]-.5; x0,y0=np.floor(x_).astype(int),np.floor(y_).astype(int); fx,fy=(x_-x0)[:,None],(y_-y0)[:,None]; g_=lambda yy,xx:P[np.clip(yy,0,S[0]-1),np.clip(xx,0,S[1]-1)]/255.; col[z]=(g_(y0,x0)*(1-fx)+g_(y0,x0+1)*fx)*(1-fy)+(g_(y0+1,x0)*(1-fx)+g_(y0+1,x0+1)*fx)*fy
    T=v.reshape(-1,3,3)[j]; n=unit(np.cross(T[:,1]-T[:,0],T[:,2]-T[:,0])); n*=np.where((n*d[ok]).sum(1)>0,-1,1)[:,None]; hit=eye+d[ok]*tt[ok][:,None]; kind=em[j]; lin=col**2.2
    def lamp(p,colr,rng,pw,aim=None,cone=None,shadow=True):
        r=np.array(p)-hit; l=np.linalg.norm(r,axis=1); r=r/l[:,None]; e_=pw*np.clip((n*r).sum(1),0,1)*np.clip(1-l/rng,0,1)**1.5
        if aim is not None: e_*=np.clip(((-r@unit(np.array(aim,float)))-math.cos(math.radians(cone/2)))/.12,0,1)
        if shadow: o_=np.flatnonzero(e_>.01); h=hit[o_]+n[o_]*.08; t2=np.empty(0); si,st,_=trace(h,r[o_]); e_[o_[(si>=0)&(st<l[o_]-.4)]]=0
        return lin*np.array(colr)*e_[:,None]
    if den:
        D0=np.array([0,900.,0]); img=lin*np.array([.42,.41,.45])*(1.18)*np.where(kind[:,None]==2,1.15,.8); 
        for p,cc,r_,pw,aim,cone in(((0,9.2,1.5),(1,.72,.40),17,2.6,(0,-1,0),104),((0,5.4,1.5),(1,.6,.3),15,.5,None,None),((-2,9,-11.4),(1,.75,.5),14,.8,None,None),((14,5.6,-9),(.3,.85,.8),15,1.,None,None),((-3,3,13.4),(.2,.4,1),20,1.,None,None),((13,9,13),(.7,.15,.85),18,1.,None,None)): img+=lamp(D0+np.array(p),cc,r_,pw,aim,cone)
        for siz,cp,_,nm in sh['P']:
            pass
    elif night: img=lin*np.array([.05,.065,.13])*(1.5 if inside else 1.)+(lin*np.array([.16,.2,.34])*(trace(hit+n*.15,np.broadcast_to(unit(np.array([.3,.8,.35])),hit.shape))[0]<0)[:,None]*np.clip(n@unit(np.array([.3,.8,.35])),0,1)[:,None] if not inside else 0)
    else: sd=unit(np.array([.25,.3,.92])); img=lin*np.array([.42,.40,.46])*(1.1 if inside else .8)*(1.0 if not FL else .7 if yard else 1.5)+(0 if inside else lin*np.array([1.15,.72,.42])*(trace(hit+n*.15,np.broadcast_to(sd,hit.shape))[0]<0)[:,None]*np.clip(n@sd,0,1)[:,None])
    if inside:
        for p,cc,r_,pw,aim,cone in(((92,22,-30),(1,.8,.5),26,2.6,(0,-1,-.25),44),((72,26.8,5),(.35,.55,1),30,2.6,(0,-1,0),64)) if not name.startswith('trap') else (((92,19,-24),(1,.08,.08),54,.9,None,None),((92,24,-33),(.5,.65,1),28,2.,(0,-1,0),40),((0,20,20),(1,.12,.1),50,.9,None,None)): img+=lamp(p,cc,r_,pw,aim,cone)
    if name=='night_1_off': pass
    neon=kind==0; hue=col.max(1)-col.min(1); 
    fog=1-np.exp(-tt[ok]/(900. if not den else 1e9)); base=(low if not night else low*.8); img=img*(1-fog[:,None])+base**2.2*fog[:,None]; im[ok]=np.clip(img,0,None)**(1/2.2); im=np.clip(im,0,1).reshape(H*SS,W*SS,3); im=cv2.resize(im.astype(np.float32),(W,H),interpolation=cv2.INTER_AREA)
    im=im*(1-.28*((np.linspace(-1,1,W)[None,:,None]**2+np.linspace(-1,1,H)[:,None,None]**2)/2)); im[:54]=0; im[-54:]=0; cv2.imwrite(f'{OUT_}/{name}.jpg',(np.clip(im,0,1)[...,::-1]*255).astype(np.uint8),[1,90]); print(name,len(v),'triangles')
