"""R177: two cars. python3 cars177.py [tempesta kohinoor] -> clean/<name>.glb for build4.
tempesta: body of "Lamborghini Aventador LP750-4 SV" (Haris3D, CC BY); the wing, its struts, the two high pipes, the plates of the wing are ours; signs, words, plates and the cabin of the source go.
kohinoor: "Rolls Royce Cullinan" (newvistudios, CC BY), 8,000 triangles with everything drawn on a picture: the faces are rounded (Phong tessellation), the picture is cut into paint, chrome, black and glass,
grille, lamps, tyres and the sign on the bonnet are ours."""
import sys,os; sys.path[:0]=[os.path.dirname(os.path.abspath(__file__)),'/home/claude/tools']
import numpy as np,prep6,prep88,gltf,cmesh,normals,cars161
SRC='/home/claude/work/cars177/raw/r177_%s.glb'; lin=lambda h: np.array(prep6.lin(h)); LMP,CHR,BLK,RED=prep88.LMP,prep88.CHR,prep88.BLK,prep88.RED; drum=cars161.drum
def bx(c,h): # a box: middle, half sizes
    K=np.array([[x,y,z] for x in (-1,1) for y in (-1,1) for z in (-1,1)],float)*h+c; return K,np.array([[0,1,3],[0,3,2],[4,6,7],[4,7,5],[0,4,5],[0,5,1],[2,3,7],[2,7,6],[0,2,6],[0,6,4],[1,5,7],[1,7,3]])
def loft(R): # closed rings of the same length joined, both ends shut
    n=len(R[0]); V=np.concatenate([np.array(r,float) for r in R]); F=[]
    for i in range(len(R)-1):
        for j in range(n): k=(j+1)%n; F+=[(i*n+j,i*n+k,(i+1)*n+k),(i*n+j,(i+1)*n+k,(i+1)*n+j)]
    for b in (0,(len(R)-1)*n): F+=[(b,b+j,b+j+1) for j in range(1,n-1)]
    return V,np.array(F)
def foil(w,t,z,y,pitch,x,camber=.06,n=12): # a wing's section in the y z plane at x; nose to -z... z grows to the tail
    u=(1-np.cos(np.linspace(0,np.pi,n)))/2; th=t*(1.48*np.sqrt(u)-.63*u-1.76*u**2+1.42*u**3-.51*u**4); c=-camber*w*4*u*(1-u); p=np.r_[np.c_[u*w,c+th/2],np.c_[u*w,c-th/2][::-1][1:-1]]; a=np.radians(pitch); q=np.c_[p[:,0]*np.cos(a)+p[:,1]*np.sin(a),p[:,1]*np.cos(a)-p[:,0]*np.sin(a)*-1]; return np.c_[np.full(len(q),x),q[:,1]+y,q[:,0]+z]
def tube(c,r0,r1,l,n=28): # a pipe along z, open to the tail: outer wall, rim, inner wall
    a=np.linspace(0,2*np.pi,n,endpoint=False); ring=lambda r,z: np.c_[c[0]+r*np.cos(a),c[1]+r*np.sin(a),np.full(n,z)]; R=[ring(r1,c[2]-l),ring(r1,c[2]),ring(r1*.96,c[2]+.006),ring(r0,c[2]-.006),ring(r0,c[2]-l*.9)]; V=np.concatenate(R); F=[]
    for i in range(len(R)-1):
        for j in range(n): k=(j+1)%n; F+=[(i*n+j,i*n+k,(i+1)*n+k),(i*n+j,(i+1)*n+k,(i+1)*n+j)]
    return V,np.array(F)
prep88.CAR['tempesta']=dict(src=SRC%'sv',rules=[(r'Badge|Logo|License_Plate$|^(Seat|Display|movsteer|Spoiler|trunk|Suspension)|Door_Lights|Interior_Body|Reverse_Camera|Exhaust_Interior',None),(r'\|Tire',"T"),(r'\|Brake_Disc$','M','8d9196'),(r'\|Calipers$','M','e8a21c'),(r'[Ww]heels.*\|material$','M','1f2124'),
    (r'\|Mirror$','C',CHR),(r'Headlight_Glass','J'),(r'Head_Lights|Day_Lights','L',LMP),(r'Taillights$|Brake_Light$','R',RED),(r'_Signal$','A'),(r'Light_Frame','K','2b2d31'),(r'Dark_Glass$','G'),(r'\|Glass$','G'),(r'Body_Colour_sv_int','P'),(r'\|Body_Colour','P'),
    (r'^Interior_interior\|(Interior|Plastic_Dash)$','I','1a1b1d'),(r'^(Interior|Left_Door|Right_Door).*(Leather|Moket|Metal)',None),(r'^Interior',None),(r'^Engine_Bay.*Grille','K','0d0e10'),(r'^Engine_Bay.*Inner_Engine$',None),(r'^Engine_Bay.*Engine$','K','3a3d42'),(r'^chassis','U','0c0d0f'),(r'^Engine_Bay',None),(r'Carbon_Fiber','K','17181b'),(r'\|Metal','K','1c1d20'),(r'',"K",'101114')],cut=[('K',(-22,22,28,41,233,263)),('K',(-24,24,27,41,248,258)),('U',(100,115,20,50,55,130)),('U',(-115,-100,20,50,55,130))])
def centre(out): T=np.concatenate([o[2][o[3]].reshape(-1,3) for o in out if o[0]=='T']); m=np.array([(T[:,0].min()+T[:,0].max())/2,T[:,1].min(),(T[:,2].min()+T[:,2].max())/2]); return m
def tempesta(): # the source: centimetres, nose along -z
    G=[]; keep=prep6.write; prep88.prep6.write=lambda path,out,node='car': G.append(out)
    try: prep88.run('tempesta')
    finally: prep88.prep6.write=keep
    out=[(c,h,np.array(v,float),f,n,k) for c,h,v,f,n,k in G.pop()]; add=lambda c,hx,VF,k: out.append((c,lin(hx),VF[0],VF[1],None,k))
    res=[]
    for c,h,v,f,n,k in out: # nothing of the old inside stays where our cabin goes, nor the frame of its roof
        if c in 'KUI':
            m=v[f].mean(1); go=(np.abs(m[:,0])<67)&(m[:,1]>45)&(m[:,1]<111)&(m[:,2]>-113)&(m[:,2]<56)|(k.startswith('chassis')&(m[:,1]>45)); f=f[~go]
        if len(f): res.append((c,h,v,f,n,k))
    out=res; add=lambda c,hx,VF,k: out.append((c,lin(hx),VF[0],VF[1],None,k)); X=np.linspace(-92,92,25); top=lambda x: 127-5.5*(abs(x)/92)**2.6; add('K','17181b',loft([foil(33-3*(abs(x)/92)**2,3.1,247+1.5*(abs(x)/92)**2,top(x),9,x) for x in X]),'wing') # a wide wing that bends down to its ends
    for s in (-1,1):
        add('K','17181b',bx(np.array([s*92.3,121.,265.]),np.array([.7,9.,21.])),'plate')
        add('K','101114',loft([[[s*(24+d),y,z],[s*(24+d),y,z+w],[s*(26+d),y,z+w],[s*(26+d),y,z]] for d,y,z,w in ((-14,97,236,22),(-9,108,243,19),(0,124.5,252,18))]),'strut')
        V,F=tube(np.array([s*13.5,69.,268.]),7.2,8.6,26); add('C','9ea3a9',(V,F),'pipe'); add('K','0a0b0d',drum(-1,1,7.1,0,0,24) if False else (np.c_[7.1*np.cos(np.linspace(0,2*np.pi,24,endpoint=False))+s*13.5,7.1*np.sin(np.linspace(0,2*np.pi,24,endpoint=False))+69,np.full(24,262.)],np.array([(0,i,i+1) for i in range(1,23)])),'pipein')
    # the shield-shaped hollow on the nose is closed with a cap of the body's colour over its rim
    H=np.array([(0,45.23,246.17),(2.09,46.89,244.05),(3.32,47.94,242.55),(4.11,49.04,240.96),(4.46,50.29,239.22),(4.27,51.27,237.82),(3.28,51.9,237.15),(1.74,52.1,237.0),(0,52.35,236.79)]); H=np.concatenate([H,(H*[-1,1,1])[1:-1][::-1]]); H=H*[1,1,-1]+np.array([0,.05,-.04]); mid=H.mean(0)+np.array([0,.07,-.06])
    hood=max((o for o in out if o[0]=='P'),key=lambda o:len(o[3])); out.append(('P',hood[1],np.concatenate([H,[mid]]),np.array([(i,(i+1)%len(H),len(H)) for i in range(len(H))]),None,hood[5]))
    return [(c,h,np.array(v,float)*[-1,1,-1],f,None if n is None else n*[-1,1,-1],k) for c,h,v,f,n,k in out] # the line wants the nose along +z
# ---- the big SUV
def rounded(T,U,K,ang=40,k=.72,cap=.13): # as cars161.rounded, with the places on the picture and the part number
    V,F=cmesh.weld(T); N=normals.crease(T.reshape(-1,3),np.arange(len(T)*3).reshape(-1,3),ang).reshape(-1,3,3); e=np.sort(np.stack([F,np.roll(F,-1,1)],2).reshape(-1,2),1); u,ix=np.unique(e,axis=0,return_inverse=True); ix=ix.reshape(-1)
    a,b=T.reshape(-1,3),np.roll(T,-1,1).reshape(-1,3); na,nb=N.reshape(-1,3),np.roll(N,-1,1).reshape(-1,3); m=(a+b)/2; d=-((((m-a)*na).sum(1))[:,None]*na+(((m-b)*nb).sum(1))[:,None]*nb)/2*k; L=np.linalg.norm(a-b,axis=1); ln=np.linalg.norm(d,axis=1); d*=np.minimum(1,cap*L/(ln+1e-9))[:,None]
    s=np.zeros((len(u),3)); n=np.zeros(len(u)); np.add.at(s,ix,d); np.add.at(n,ix,1); M=(m+(s/n[:,None])[ix]).reshape(-1,3,3); W=(U+np.roll(U,-1,1))/2; cut=lambda A,B: np.concatenate([np.stack(t,1) for t in ((A[:,0],B[:,0],B[:,2]),(B[:,0],A[:,1],B[:,1]),(B[:,2],B[:,1],A[:,2]),(B[:,0],B[:,1],B[:,2]))]); return cut(T,M),cut(U,W),np.tile(K,4)
def kohinoor(): # nose along +z, 5.27 of the source's metres
    J,B,P=gltf.prims(SRC%'cul8'); take=('glass','reshet','farp','farz','kuz_cr','kuz_bl','dno','zercalo','ruk','dver_cr','mirrors','main_col'); T,U,K,names=[],[],[],[]
    for p in P:
        n=p['names'][-1]
        if not n.startswith(take): continue
        at=p['p']['attributes']; uv=gltf.acc(J,B,at['TEXCOORD_0']).astype(float)[p['f']] if 'TEXCOORD_0' in at else np.zeros((len(p['f']),3,2)); T.append(p['v'][p['f']].astype(float)); U.append(uv); K.append(np.full(len(p['f']),len(names))); names.append([t for t in take if n.startswith(t)][0])
    pr=[p for p in P if p['names'][-1].startswith('main_col')][0]; T,U,K=np.concatenate(T),np.concatenate(U),np.concatenate(K); small=np.isin(K,[i for i,n in enumerate(names) if n in ('ruk','dver_cr','zercalo','dno')]); X=[T[small]],[U[small]],[K[small]]; T,U,K=T[~small],U[~small],K[~small]
    for _ in range(2): T,U,K=rounded(T,U,K)
    T,U,K=np.concatenate([T]+X[0]),np.concatenate([U]+X[1]),np.concatenate([K]+X[2]); NN=normals.crease(T.reshape(-1,3),np.arange(len(T)*3).reshape(-1,3),42).reshape(-1,3,3); out=[]; kind=np.array(names)[K]
    def put(c,hx,t,n,k):
        if len(t): out.append((c,lin(hx),t.reshape(-1,3),np.arange(len(t)*3).reshape(-1,3),n.reshape(-1,3) if n is not None else None,k))
    red=lambda im: (im[...,0]-np.maximum(im[...,1],im[...,2])-.16)*4; white=lambda im: im.min(-1)*4-2.5
    def split(t,n,u,field): a,b=prep88.cutagain(J,B,pr,t,n,u,field,1.2); return a,b
    g=kind=='glass'; put('G','1a2026',T[g],NN[g],'glass'); rest=~g&(kind!='dno'); d=kind=='dno'; put('U','0c0d0f',T[d],NN[d],'floor')
    A,Bq=split(T[rest],NN[rest],U[rest],red); put('P','8a8d92',A[...,:3],A[...,3:6],'body_P'); W,D=prep88.cutagain(J,B,pr,Bq[...,:3],Bq[...,3:6],Bq[...,6:8],white,1.2)
    m=W[...,:3].mean(1); inside=near_glass(m,T[g]); W=W[~inside]; m=m[~inside]; D=D[~near_glass(D[...,:3].mean(1),T[g],9.,True)]; put('C',CHR,W[...,:3],W[...,3:6],'chrome'); put('K',BLK,D[...,:3],D[...,3:6],'black')
    # ---- ours: grille, lamps, tyres, a cut stone on the bonnet
    V=np.concatenate([o[2].reshape(-1,3,3).mean(1) for o in out if o[0] in 'KCP']); from scipy.spatial import cKDTree
    def face(x,y,front): # how far out the body reaches there
        q=V[(np.abs(V[:,0]-x)<2.6)&(np.abs(V[:,1]-y)<2.6)&((V[:,2]>150) if front else (V[:,2]<-150))]; return (np.percentile(q[:,2],90 if front else 10) if len(q) else None)
    add=lambda c,hx,VF,k: out.append((c,lin(hx),VF[0],VF[1],None,k)); lamp=lambda m,z: z&(np.abs(m[:,0])>49)&(np.abs(m[:,0])<90)&(m[:,1]>81)&(m[:,1]<105)
    for i,(c,h,v,f,n,k) in enumerate(out):
        if k in ('chrome','black'):
            m=v.reshape(-1,3,3).mean(1); w=lamp(m,m[:,2]>225); plaque=(np.abs(m[:,0])<6)&(m[:,1]>98)&(m[:,1]<114)&(m[:,2]>255)
            if k=='chrome': out[i]=(c,h,v.reshape(-1,3,3)[~w].reshape(-1,3),np.arange((~w).sum()*3).reshape(-1,3),n.reshape(-1,3,3)[~w].reshape(-1,3),k); out.append(('L',lin(LMP),v.reshape(-1,3,3)[w].reshape(-1,3),np.arange(w.sum()*3).reshape(-1,3),n.reshape(-1,3,3)[w].reshape(-1,3),'lamp'))
            else: out[i]=(c,h,v.reshape(-1,3,3)[~plaque].reshape(-1,3),np.arange((~plaque).sum()*3).reshape(-1,3),n.reshape(-1,3,3)[~plaque].reshape(-1,3),k); out.append(('C',lin(CHR),v.reshape(-1,3,3)[plaque].reshape(-1,3),np.arange(plaque.sum()*3).reshape(-1,3),n.reshape(-1,3,3)[plaque].reshape(-1,3),'plaque'))
    for x in np.linspace(-36.5,36.5,21):
        R=[]
        for y in (64.5,82.,99.5): z=face(x,y,True); z=268. if z is None else z; R.append([[x-.62,y,z-1.2],[x-.62,y,z+1.0],[x+.62,y,z+1.0],[x+.62,y,z-1.2]])
        add('C',CHR,loft(R),'grille')
    def band(c,hx,P_,h,front,k): # a strip that follows the body: points x, y; h: half its height
        R=[]; sg=1 if front else -1
        for x,y in P_: z=face(x,y,front); R+=[[[x,y-h,z-1.5*sg],[x,y-h,z+.45*sg],[x,y+h,z+.45*sg],[x,y+h,z-1.5*sg]]] if z is not None else []
        if len(R)>1: add(c,hx,loft(R),k)
    for s in (-1,1):
        band('L',LMP,[(s*x,99.6) for x in np.linspace(54,83,9)],.9,True,'drl'); band('L',LMP,[(s*x,86.6) for x in np.linspace(54,83,9)],.9,True,'drl')
        D_=next(o for o in out if o[5]=='black'); q=D_[2].reshape(-1,3,3); m=q.mean(1); w=(m[:,2]<-222)&(m[:,0]*s>58)&(m[:,1]>82)&(m[:,1]<118); q=q[w]; lo,hi=q.reshape(-1,3).min(0),q.reshape(-1,3).max(0); mid=(lo+hi)/2; nn=np.cross(q[:,1]-q[:,0],q[:,2]-q[:,0]); nn/=np.linalg.norm(nn,axis=1,keepdims=True)+1e-9; nn*=np.where(nn[:,2]>0,-1,1)[:,None]; up=nn.mean(0); up/=np.linalg.norm(up)
        # R177b: one lamp with round corners laid on the dark glass (picked triangles had torn edges); a fitted surface gives its depth
        W_=q.reshape(-1,3); co=lambda x,y: np.stack([np.ones_like(x),x,y,x*x,x*y,y*y],-1); cf=np.linalg.lstsq(co(W_[:,0]-mid[0],W_[:,1]-mid[1]),W_[:,2],rcond=None)[0]; wd,hh=(hi[0]-lo[0])*.36,(hi[1]-lo[1])*.41
        for k in (-1,1):
            x0,x1=(mid[0]+k*wd*.53-wd*.44,mid[0]+k*wd*.53+wd*.44); R=[]
            for t in np.linspace(-1,1,15): # rings from the bottom up, narrower at the ends
                e=max(0.,abs(t)*hh-(hh-2.2))/2.2; half=(x1-x0)/2-1.9*(1-np.sqrt(max(0.,1-e*e))); xm=(x0+x1)/2; y=mid[1]+t*hh; row=[]
                for x in (xm-half,xm-half*.33,xm+half*.33,xm+half): row.append(np.array([x,y,float(co(np.array(x-mid[0]),np.array(y-mid[1]))@cf)]))
                R.append([p-np.array([0,0,1.])*.9 for p in row]+[p+np.array([0,0,1.])*.6 for p in row[::-1]])
            add('R',RED,loft(R),'tail')
        for k in (): # (the old way)
            c_=q.mean(1); along=(c_[:,0]-mid[0])/(hi[0]-lo[0])*2*s; g=(along*k>.10)&(along*k<.74)&(np.abs(c_[:,1]-mid[1])<(hi[1]-lo[1])*.38); add('R',RED,((q[g]+up*.5).reshape(-1,3),np.arange(g.sum()*3).reshape(-1,3)),'tail')
    for z in (184.7,-142.4):
        for s in (-1,1): add('T','15161a',drum(s*69,s*97,39.1,39.1,z,56),'tyre'); add('M','c9ccd1',drum(s*90,s*96.4,28.5,39.1,z,40),'rim')
    a=np.linspace(0,2*np.pi,8,endpoint=False); ring=lambda r,y: np.c_[r*np.cos(a),np.full(8,y),258.5+r*np.sin(a)]; add('C',CHR,loft([ring(.9,112.5),ring(.9,115.2),ring(.15,115.4),ring(2.3,118.3),ring(1.5,119.6)]),'stone')
    return out
def near_glass(m,G,lim=4.,behind=False): # what is drawn white behind the panes is no chrome: does the point lie under one of their triangles?
    from scipy.spatial import cKDTree; a,b,c=G[:,0],G[:,1],G[:,2]; n=np.cross(b-a,c-a); n/=np.linalg.norm(n,axis=1,keepdims=True)+1e-9; n*=np.where((n*(G.mean(1)-[0,105,0])).sum(1)<0,-1,1)[:,None]; _,ix=cKDTree(G.mean(1)).query(m,k=min(24,len(G))); ok=np.zeros(len(m),bool)
    for j in ix.T:
        p=m-a[j]; d=(p*n[j]).sum(1); p=p-d[:,None]*n[j]; u,v=(b-a)[j],(c-a)[j]; uu,uv,vv,pu,pv=(u*u).sum(1),(u*v).sum(1),(v*v).sum(1),(p*u).sum(1),(p*v).sum(1); D=uu*vv-uv*uv+1e-12; s,t=(vv*pu-uv*pv)/D,(uu*pv-uv*pu)/D; ok|=(s>-.03)&(t>-.03)&(s+t<1.03)&((d<.15)&(d>-lim) if behind else np.abs(d)<lim)
    return ok
if __name__=='__main__':
    for n in sys.argv[1:] or ('tempesta','kohinoor'):
        out=globals()[n](); mid=centre(out) if any(o[0]=='T' for o in out) else np.zeros(3); out=[(c,h,(np.array(v,float)-mid)*.01,f,nn,k) for c,h,v,f,nn,k in out]; prep6.write(prep88.OUT%n,out); V=np.concatenate([o[2] for o in out]); c={}
        for o in out: c[o[0]]=c.get(o[0],0)+len(o[3])
        print(n,V.min(0).round(2),V.max(0).round(2),sum(c.values()),c)
