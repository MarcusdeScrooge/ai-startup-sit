import sys; sys.path.insert(0,'/home/claude/ai-startup-sit/tools/cars'); sys.path.insert(0,__import__('os').path.dirname(__import__('os').path.abspath(__file__))); sys.path.insert(0,'/home/claude/tools')
import forge,gv,numpy as np,cv2,json,struct,cmesh,normals,colorsys,os
from forge import comps,S,G,X,Y,Z
GUN=forge.GUN
for k,z in (('snub',-Z),('smg',Z),('ak',Z),('six',-Z),('rocket',-Z)): GUN[k]=(GUN[k][0],z,Y,GUN[k][3])
GUN['six']=(S+'w_mgl.glb',-Y,-Z,2.75)
def box(T,z0,z1,y0,y1): c=T.mean(1); return (c[:,2]>z0)&(c[:,2]<z1)&(c[:,1]>y0)&(c[:,1]<y1)
def percomp(c,T,z0,z1,y0,y1): # components lying completely inside a box
    n=c.max()+1; lo=np.full((n,3),1e9); hi=-lo; np.minimum.at(lo,c,T.min(1)); np.maximum.at(hi,c,T.max(1))
    ok=(lo[:,2]>z0)&(hi[:,2]<z1)&(lo[:,1]>y0)&(hi[:,1]<y1); return ok[c]
# origin = middle of the grip under the web of the hand. All numbers are read off the grid pictures (z back, y up)
CFG={
 'pistol':dict(grip=(.33,-.02),muz=(-.56,.28),opt=(.36,.335),under=(-.40,.13),mag=(.42,-.37),sight=.375),
 'makarov':dict(grip=(.30,-.03),muz=(-.48,.31),opt=(.28,.365),mag=(.33,-.37),sight=.385),
 'm1911':dict(grip=(.38,-.02),muz=(-.61,.27),opt=(.36,.355),under=(-.42,.16),mag=(.46,-.37),sight=.385),
 'snub':dict(grip=(.50,.0),muz=(-.70,.245),opt=(.05,.295),sight=.33),
 'taser':dict(grip=(.29,-.02),muz=(-.48,.09),sight=.22),
 'smg':dict(grip=(.22,-.10),muz=(-1.22,.262),fore=(-.72,.10),opt=(-.10,.41),under=(-.70,.12),side=(-.80,.27),M='Mag_low',sight=.45),
 'thompson':dict(grip=(.13,.02),muz=(-1.42,.33),fore=(-1.0,.24),opt=(.10,.365),under=(-1.0,.20),side=(-1.0,.27),Mt=(-.385,-.19,-.6,.245),sight=.44),
 'shotgun':dict(grip=(.66,-.06),muz=(-1.72,.25),fore=(-.76,.14),opt=(.15,.30),under=(-1.42,.09),side=(-1.45,.20),cut=[(-.15,.15,-.15,.09)],sight=.32),
 'saiga':dict(grip=(.67,-.06),muz=(-1.64,.215),fore=(-.62,.24),opt=(.35,.365),under=(-.55,.11),side=(-.7,.25),Mt=(-.32,.235,-.6,.135),sight=.43),
 'rifle':dict(grip=(.62,-.10),muz=(-1.48,.21),fore=(-.50,.16),opt=(.12,.305),under=(-.55,.09),side=(-.65,.21),Mt=(-.05,.31,-.6,-.055),cutc=[(.34,.72,.295,.6)],sight=.42),
 'ak':dict(grip=(.66,-.08),muz=(-1.6,.265),fore=(-.40,.26),opt=(.30,.40),under=(-.40,.19),side=(-.45,.28),M='Magazine_low',cutn=('Shell_low','Round_low'),sight=.44),
 'tigr':dict(grip=(1.22,-.10),muz=(-1.36,.118),fore=(.0,.10),opt=(.80,.175),under=(-.10,.05),side=(-.15,.13),Mt=(.48,.80,-.4,.005),cutc=[(-2.2,-1.30,-.1,.25)],sight=.26,target=15000),
 'polar':dict(grip=(.96,-.20),muz=(-2.05,.08),fore=(-.35,-.03),opt=(.42,.165),under=(-.60,-.09),side=(-.55,.0),Mt=(.24,.63,-.5,-.165),Ob=(-.35,1.1,.165,.6),sight=.35),
 'belt':dict(grip=(.87,-.08),muz=(-2.0,.30),fore=(-.30,.20),opt=(.45,.455),under=(-1.0,.16),side=(-.5,.24),Mb=(-.06,.36,-.6,.14),cut=[(-1.5,-.32,-.8,.13)],sight=.52),
 'six':dict(grip=(.55,-.08),muz=(-1.375,.15),fore=(-.76,-.18),opt=(-.10,.405),side=(-.80,.18),sight=.45,target=12000),
 'rocket':dict(grip=(-.95,-.42),muz=(-1.67,.0),fore=(-.43,-.30),opt=(-.60,.17),sight=.27),
 'grenade':dict(grip=(.0,-.02),muz=(0,.2),target=5000),
 # R85: the black market
 'uzi':dict(grip=(.24,-.06),muz=(-.78,.30),opt=(.15,.505),mag=(.17,-.55),Mt=(.0,.36,-.7,-.476),sight=.555),
 'obrez':dict(grip=(.72,-.02),muz=(-1.07,.155),fore=(-.35,.0),sight=.235),
 'minigun':dict(grip=(1.93,-.28),muz=(-2.14,.065),fore=(.44,-.33),sight=.62,target=9500),
 'molotov':dict(grip=(.05,-.16),muz=(0,.3),target=3000),
}
D85='/home/claude/work/cand85/cand/r85_'
GUN.update({'uzi':(D85+'uzi.glb',X,Y,1.55),'obrez':(D85+'obrez.glb',X,Y,2.15),'minigun':(D85+'minigun.glb',-Y,Z,4.3),'molotov':(D85+'molotov.glb',X,Y,1.05)})
def tone(c):
    c=np.clip(np.asarray(c,float)*1.22+.045,0,1); g=c.mean(); m=c.max()
    if m>.70: c=c*(.70/m)
    return g*0+c+(c.mean()-c)*(.22 if (c.max()-c.min())>.3 else 0)
def classify(name,C):
    h=np.array([colorsys.rgb_to_hsv(*c) for c in C]) if len(C)<400 else None
    mx,mn=C.max(1),C.min(1); v=mx; s=np.where(mx>0,(mx-mn)/np.maximum(mx,1e-6),0)
    warm=(C[:,0]>C[:,1]*1.18)&(C[:,1]>=C[:,2]*.9)&(s>.26)&(v>.07)
    out=np.where(warm,'wood',np.where((s>.18)&(v>.12),'poly',np.where(v<.155,'poly','steel')))
    return out
def kmeans(C,w,k,it=30):
    rng=np.random.default_rng(1); cen=C[rng.choice(len(C),k,p=w/w.sum())]
    for _ in range(it):
        d=((C[:,None]-cen[None])**2).sum(2); a=d.argmin(1)
        for i in range(k):
            m=a==i
            if m.any(): cen[i]=(C[m]*w[m,None]).sum(0)/w[m].sum()
    d=((C[:,None]-cen[None])**2).sum(2); return d.argmin(1),cen
def tidy(T,c,cls,nm):
    # one odd triangle in a stock is a mistake of the texture lookup: neighbours decide, then whole shells
    names=np.array(['wood','poly','steel']); k=np.searchsorted(np.sort(names),cls); order=np.sort(names); a=area(T)
    V,F=cmesh.weld(T,1e-5)
    for _ in range(4):
        W=np.zeros((len(V),3)); 
        for j in range(3): np.add.at(W,(F[:,j],k),a)
        s=W[F].sum(1); s[np.arange(len(k)),k]+=a*.6; k=s.argmax(1)
    W=np.zeros((c.max()+1,3)); np.add.at(W,(c,k),a); share=W.max(1)/W.sum(1); best=W.argmax(1); k=np.where(share[c]>.74,best[c],k)
    return order[k]
def area(T): return np.linalg.norm(np.cross(T[:,1]-T[:,0],T[:,2]-T[:,0]),axis=1)/2+1e-9
def simplify(T,lab,target): return _simplify(T,lab,target)
def _simplify(T,lab,target):
    if len(T)<=target: return T,lab
    V,F=cmesh.weld(T,1e-5); V2,F2,al=cmesh.qem(V,F,lab,1.,.05,target); return V2[F2][al],lab[al]
def palette(T,C,cls,group,maxk=2,tol=.10):
    """every (group, class) becomes one or two flat colours"""
    lab=np.empty(len(T),object); a=area(T)
    for g in np.unique(group):
        for c in ('wood','poly','steel'):
            m=(group==g)&(cls==c)
            if not m.any(): continue
            k=1
            if m.sum()>20:
                sp=np.sqrt((((C[m]-np.average(C[m],axis=0,weights=a[m]))**2).sum(1)*a[m]).sum()/a[m].sum()); k=maxk if sp>tol else 1
            q,cen=kmeans(C[m],a[m],k)
            tc=[tone(cc) for cc in cen]
            if c=='steel': tc=[(x*.3+x.mean()*.7)*np.array([.985,1.,1.03])*(.80 if x.mean()>.5 and g!='R' else 1) for x in tc]
            hexs=[''.join('%02x'%int(round(min(1,x)*255)) for x in cc) for cc in tc]
            lab[m]=[f'{g}_{c}_{hexs[i]}' for i in q]
    return lab
def make(name):
    K=CFG[name]; T,C,part=forge.oriented(name); c=comps(T); keep=np.ones(len(T),bool); group=np.full(len(T),'B',object)
    nm=np.array([p.split('|')[0] for p in part])
    for b in K.get('cut',()): keep&=~box(T,*b)
    for b in K.get('cutc',()): keep&=~percomp(c,T,*b)
    for q in K.get('cutn',()): keep&=~np.array([n.startswith(q) for n in nm])
    if K.get('M'): group[np.array([n.startswith(K['M']) for n in nm])]='M'
    if K.get('Mb'): group[percomp(c,T,*K['Mb'])]='M'
    if K.get('Mt'): b=K['Mt']; group[(T[:,:,1].max(1)<b[3])&(T.mean(1)[:,2]>b[0])&(T.mean(1)[:,2]<b[1])]='M'
    if K.get('Ob'): group[percomp(c,T,*K['Ob'])]='O'
    if name=='polar': m_=T.mean(1); group[(m_[:,1]<-.03)&(T[:,:,1].min(1)<-.19)&(m_[:,2]>.24)&(m_[:,2]<.63)]='M'
    if name=='polar': group[(T.mean(1)[:,1]>.172)&(T.mean(1)[:,2]>.0)&(T.mean(1)[:,2]<.9)]='O'
    cls=classify(name,C)
    if name=='snub': cls[(T.mean(1)[:,1]<.08)&(T.mean(1)[:,2]>.44)]='wood'
    if name=='snub': C[cls=='wood']=np.median(C[cls=='wood'],0)
    if name!='rocket': cls=tidy(T,c,cls,nm)
    if name=='rocket': # the round goes into the tube, only its head looks out
        r=T.mean(1)[:,1]>.25; long_=np.zeros(c.max()+1,bool); 
        n=c.max()+1; lo=np.full(n,1e9); hi=-lo; np.minimum.at(lo,c,T[:,:,1].min(1)); 
        r=(lo>.2)[c]; group[r]='R'; cy=(T[r][:,:,1].min()+T[r][:,:,1].max())/2; cx=(T[r][:,:,0].min()+T[r][:,:,0].max())/2
        t=~r; tx=(T[t][:,:,0][T[t][:,:,2]>.9].min()+T[t][:,:,0][T[t][:,:,2]>.9].max())/2
        T[r]+=np.array([tx-cx,-cy,-1.22]); keep&=~(r&(T.mean(1)[:,2]>-1.45))
        T[:,:,0]-=tx
    if name=='polar': cls[(group=='B')&(cls=='poly')&(C[:,1]>C[:,0]*1.05)]='wood' # the green stock is furniture as well
    if name=='six': cls[cls=='wood']='poly'
    T,C,group,cls=T[keep],C[keep],group[keep],cls[keep]
    if name=='taser': cls[:]=np.where(cls=='wood','poly',cls)
    if name=='pistol': C[cls!='poly']=[.20,.205,.215]
    if name=='rocket': C[cls=='wood']=C[cls=='wood']*np.array([.62,.62,.62])
    if name=='grenade': cls[cls=='wood']='steel'
    if name=='obrez':
        m_=T.mean(1); w_=(m_[:,2]>.375)&((m_[:,1]>-.045)|(m_[:,2]>.66))&(m_[:,1]<.215-(m_[:,2]-.375)*.36)|(m_[:,2]<-.16)&(m_[:,1]<.093); cls[:]=np.where(w_,'wood','steel'); C[w_]=np.array([.36,.20,.10])*(.85+.3*C[w_].mean(1,keepdims=True)); C[~w_]=[.23,.235,.245]
    if name in('uzi','minigun'): cls[:]=np.where(C.mean(1)>.16 if name=='uzi' else C.mean(1)>.13,'steel','poly')
    if name=='molotov': cls[:]='poly'
    if name=='taser' : mk=2
    lab=palette(T,C,cls,group,2 if name in('taser','rocket','six','snub','polar','grenade','molotov','minigun') else 1)
    u,li=np.unique(lab.astype(str),return_inverse=True); T,li=simplify(T,li.astype(np.int32),K.get('target',14000))
    g=K['grip']; T=T-np.array([0,g[1],g[0]])
    if name not in('grenade','molotov'): # x = 0 is the bore; bolts and ammunition boxes make the outline lopsided
        q=T.reshape(-1,3); z=K['muz'][0]-g[0]; y=K['muz'][1]-g[1]; m=(q[:,2]>z-.02)&(q[:,2]<z+.45)&(abs(q[:,1]-y)<.12); T[:,:,0]-=(q[m][:,0].min()+q[m][:,0].max())/2
    out=[]
    for i,n in enumerate(u):
        t=T[li==i]
        if len(t)<4: continue
        out.append((n,t))
    A={k:[0,round(K[k][1]-g[1],3),round(K[k][0]-g[0],3)] for k in('muz','fore','opt','under','side','mag') if k in K}
    A['sight']=round(K.get('sight',0)-g[1],3)
    # width of the fore-end at the side mount
    if 'side' in K:
        z,y=K['side'][0]-g[0],K['side'][1]-g[1]; q=T.reshape(-1,3); m=(abs(q[:,2]-z)<.12)&(abs(q[:,1]-y)<.08); A['side'][0]=round(float(q[m][:,0].max()) if m.any() else .08,3)
    M=[t for n,t in out if n[0]=='M']
    if M: q=np.concatenate(M).reshape(-1,3); A['magbox']=[round(float(x),3) for x in np.r_[q.min(0),q.max(0)]]
    if any(n[0]=='O' for n,_ in out): A['O']=1
    return out,A
def ref(): 
    v=np.array([[.1,0,0],[-.1,0,0],[0,.1,0],[0,-.1,0],[0,0,.1],[0,0,-.1]]); f=[[0,2,4],[2,1,4],[1,3,4],[3,0,4],[2,0,5],[1,2,5],[3,1,5],[0,3,5]]; return ('REF_steel_ff00ff',v[np.array(f)])
def write(path,meshes,ang=38):
    js=dict(asset=dict(version='2.0'),scene=0,scenes=[dict(nodes=[])],nodes=[],meshes=[],materials=[],accessors=[],bufferViews=[],buffers=[{}]); b=bytearray()
    def add(a,target,typ,mm=False):
        while len(b)%4: b.append(0)
        o=len(b); b.extend(a.tobytes()); js['bufferViews'].append(dict(buffer=0,byteOffset=o,byteLength=a.nbytes,target=target))
        d=dict(bufferView=len(js['bufferViews'])-1,componentType=5126 if a.dtype==np.float32 else 5125,count=len(a) if typ!='SCALAR' else a.size,type=typ)
        if mm: d['min']=[float(x) for x in a.min(0)]; d['max']=[float(x) for x in a.max(0)]
        js['accessors'].append(d); return len(js['accessors'])-1
    for n,T in meshes:
        V,F=cmesh.weld(np.asarray(T,float),2e-5); F=F[(F[:,0]!=F[:,1])&(F[:,1]!=F[:,2])&(F[:,0]!=F[:,2])]
        cn=normals.crease(V*40,F,ang); v,f,_,nn=normals.rebuild(V,F,None,cn)
        h=n.split('_')[-1]; col=[(int(h[i:i+2],16)/255)**2.2 for i in(0,2,4)]
        js['materials'].append(dict(name=n,pbrMetallicRoughness=dict(baseColorFactor=col+[1],metallicFactor=0,roughnessFactor=.6)))
        p=dict(attributes=dict(POSITION=add(v.astype(np.float32),34962,'VEC3',True),NORMAL=add(nn.astype(np.float32),34962,'VEC3')),indices=add(f.astype(np.uint32).ravel(),34963,'SCALAR'),material=len(js['materials'])-1)
        nm='REF' if n.startswith('REF') else n
        js['meshes'].append(dict(name=nm,primitives=[p])); js['nodes'].append(dict(name=nm,mesh=len(js['meshes'])-1)); js['scenes'][0]['nodes'].append(len(js['nodes'])-1)
    while len(b)%4: b.append(0)
    js['buffers'][0]['byteLength']=len(b); jb=json.dumps(js,separators=(',',':')).encode(); jb+=b' '*(-len(jb)%4)
    open(path,'wb').write(struct.pack('<III',0x46546C67,2,28+len(jb)+len(b))+struct.pack('<II',len(jb),0x4E4F534A)+jb+struct.pack('<II',len(b),0x4E4942)+bytes(b))
MAT={'wood':1.,'poly':1.,'steel':1.}
def soup(meshes,skip=('REF',)):
    T=[];C=[]
    for n,t in meshes:
        if n[:3] in skip: continue
        h=n.split('_')[-1]; T.append(t); C.append(np.tile([int(h[i:i+2],16)/255 for i in(0,2,4)],(len(t),1)))
    return np.concatenate(T),np.concatenate(C)
if __name__=='__main__':
    os.makedirs('glb',exist_ok=True); info={}; ims=[]
    for n in (sys.argv[1:] or list(CFG)):
        out,A=make(n); info[n]=A; write(f'glb/{"r85" if n in("uzi","obrez","minigun","molotov") else "g59"}_{n}.glb',out+[ref()])
        T,C=soup(out); im=forge.side(T,C/1.7,None,f'{n} {len(T)}  '+' '.join(sorted({m[0] for m,_ in out}))+f' parts {len(out)}')
        ims.append(cv2.resize(im,(1000,507),interpolation=cv2.INTER_AREA)); print(n,len(T),[(m,len(t)) for m,t in out],A)
    old=json.load(open('info.json')) if os.path.exists('info.json') else {}; old.update(info); json.dump(old,open('info.json','w'))
    while len(ims)%6: ims.append(np.full_like(ims[0],220))
    for i in range(0,len(ims),6): cv2.imwrite(f'out/b{i//6+1}.jpg',np.vstack([np.hstack(ims[i+j:i+j+2]) for j in(0,2,4)]))
