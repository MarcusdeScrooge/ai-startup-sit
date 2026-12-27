import sys; sys.path.insert(0,__import__('os').path.dirname(__import__('os').path.abspath(__file__))); from build import *
import build
def src(f,nodes=None):
    T,C,N=gv.load(f'/home/claude/gsrc/{f}.glb'); k=np.zeros(len(T),bool); i=0
    for x in N:
        if nodes is None or any(x[0][-1].startswith(q) for q in nodes): k[i:i+x[1]]=True
        i+=x[1]
    return T[k],C[k]
# name: file, nodes, forward, up, length in studs, where the origin is: rear (screws on), base (stands on a rail), top (hangs), side
K={'fh':('a_muzz',['Object_11'],X,Y,.24,'rear'),'comp':('a_muzz',['Object_6','Object_7'],X,Y,.30,'rear'),'dtk':('a_akmuz',None,Y,-Z,.34,'rear'),
 'silA':('a_muzz',['Object_24'],X,Y,.74,'rear'),'silB':('a_attach',['Supressor'],Z,Y,.66,'rear'),'pbs':('a_pbs',None,-Z,Y,.80,'rear'),
 'silP':('a_sil',['ATS5_low','ATS5-2_low'],Z,Y,.68,'rear'),'silS':('a_sil',['SB100_low'],Z,Y,.46,'rear'),
 'rmr':('a_attach',['Scope'],Z,Y,.23,'base'),'dot':('a_mro',None,-X,Y,.36,'base'),'reflex':('a_dot2',None,-Z,Y,.46,'base'),'holo':('a_eotech',None,Z,Y,.42,'base'),
 'acog':('a_acog',None,Z,Y,.60,'base'),'acog6':('a_acog6',None,Z,Y,.80,'base'),'pso':('a_pso',None,Z,Y,1.02,'base'),
 'peq':('a_peq',None,X,Y,.42,'side'),'light':('a_light',None,-Z,Y,.52,'side'),'plight':('a_attach',['FlashLight'],Z,Y,.40,'top'),
 'vgrip':('a_grips',['Object_10'],Z,Y,None,'top'),'stub':('a_grips',['Object_6'],Z,Y,None,'top'),'afg':('a_angled',None,-Z,Y,.62,'top')}
SC=dict(vgrip=.40/.114,stub=.30/.091)
LIMIT=dict(silB=1800,plight=2200,dot=2600,afg=1800,reflex=2195,light=2400)
def cyl(r0,r1,z0,z1,n=28,axis=2,cap=True):
    a=np.linspace(0,2*np.pi,n+1); T=[]
    p=lambda r,t,z: np.array([r*np.cos(t),r*np.sin(t),z])
    for i in range(n):
        A,B,C_,D=p(r0,a[i],z0),p(r0,a[i+1],z0),p(r1,a[i+1],z1),p(r1,a[i],z1); T+= [[A,B,C_],[A,C_,D]]
        if cap: T+=[[p(0,0,z0),B,A],[p(0,0,z1),D,C_]]
    T=np.array(T); 
    if axis==0: T=T[:,:,[2,0,1]]
    if axis==1: T=T[:,:,[1,2,0]]
    return T
def bx(c,s,R=None):
    s=np.array(s)/2; q=np.array([[x,y,z] for x in(-1,1) for y in(-1,1) for z in(-1,1)])*s
    if R is not None: q=q@R.T
    q=q+np.array(c); f=[[0,1,3],[0,3,2],[4,6,7],[4,7,5],[0,4,5],[0,5,1],[2,3,7],[2,7,6],[0,2,6],[0,6,4],[1,5,7],[1,7,3]]; return q[np.array(f)]
def rx(a): c,s=np.cos(a),np.sin(a); return np.array([[1,0,0],[0,c,-s],[0,s,c]])
def rz(a): c,s=np.cos(a),np.sin(a); return np.array([[c,-s,0],[s,c,0],[0,0,1]])
def extra():
    out={}
    d=[('poly_23252a',np.concatenate([cyl(.31,.31,-.085,.085,36,0),cyl(.325,.325,-.055,.055,36,0)])),('steel_4a4d52',np.concatenate([cyl(.10,.10,-.10,.10,20,0),cyl(.24,.20,-.092,-.088,30,0),cyl(.20,.24,.088,.092,30,0)]))]
    out['drum']=[(n,t+np.array([0,-.44,.0])) for n,t in d]+[('poly_25272c',bx((0,-.12,0),(.115,.34,.21)))]
    round_=[('steel_55585c',np.concatenate([cyl(.36,.36,-.10,.10,40,0),cyl(.375,.375,-.07,-.05,40,0),cyl(.375,.375,.05,.07,40,0)])),('steel_74777a',np.concatenate([cyl(.07,.07,-.125,.125,16,0),bx((.105,0,0),(.02,.5,.05)),bx((-.105,0,0),(.02,.5,.05))]))]
    out['drumR']=[(n,t+np.array([0,-.33,0])) for n,t in round_]
    legs=[bx((0,-.03,0),(.13,.06,.16))]; feet=[]
    for s in(-1,1):
        R=rz(s*.32)@rx(-.16); c=R@np.array([0,-.40,0]); legs+=[bx(c+np.array([s*.03,-.04,0]),(.045,.72,.05),R)]
        c2=R@np.array([0,-.80,0]); feet+=[bx(c2+np.array([s*.03,-.04,0]),(.06,.09,.11),R)]
    out['bipod']=[('steel_45484d',np.concatenate(legs)),('poly_1c1e21',np.concatenate(feet))]
    R=rx(.24); out['pext']=[('poly_26282c',np.concatenate([bx(R@np.array([0,-.09,0]),(.135,.20,.27),R),bx(R@np.array([0,-.205,0]),(.155,.05,.31),R)]))]
    out['tube']=[('steel_5c5f63',np.concatenate([cyl(.052,.052,-.02,.62,22,2),cyl(.062,.062,-.06,.02,22,2),bx((0,.055,-.03+.12),(.05,.10,.05))]))]
    return out
def hands():
    sys.path.insert(0,'/home/claude/view_cabin'); import hand
    fn=[getattr(hand,n) for n in ('mesh','hand','make','build') if hasattr(hand,n)][0]
    v,f,nn,w=fn(.075); V=v[f]; t=np.linspace(0,1,2)
    def limb(a,b,r0,r1,n=18):
        a,b=np.array(a,float),np.array(b,float); d=(b-a)/np.linalg.norm(b-a); u=np.cross(d,[0,1,0]); u/=np.linalg.norm(u); q=np.cross(d,u); T=[]; an=np.linspace(0,2*np.pi,n+1); L=6
        for k in range(L):
            p0,p1=a+(b-a)*k/L,a+(b-a)*(k+1)/L; R0,R1=r0+(r1-r0)*k/L,r0+(r1-r0)*(k+1)/L
            for i in range(n):
                e=lambda p,r,x:p+r*(np.cos(x)*u+np.sin(x)*q*1.12); A,B,C_,D=e(p0,R0,an[i]),e(p0,R0,an[i+1]),e(p1,R1,an[i+1]),e(p1,R1,an[i]); T+=[[A,C_,B],[A,D,C_]]
        for i in range(n): e=lambda p,r,x:p+r*(np.cos(x)*u+np.sin(x)*q*1.12); T+=[[a,e(a,r0,an[i]),e(a,r0,an[i+1])]]
        return np.array(T)
    cuff=limb(w+np.array([-.004,.004,-.05]),w+np.array([.012,-.03,.07]),.098,.106); arm=limb(w+np.array([.008,-.02,.04]),w+np.array([.16,-.36,1.7]),.112,.185)
    R=[('handR_glove_1d1f22',V),('handR_cuff_2f3237',cuff),('handR_cloth_3a4048',arm)]
    M=np.array([-1,1,1]); L=[(n.replace('handR','handL'),(t*M)[:,::-1]) for n,t in R]
    return R+L
def kit():
    out=[];info={}
    for n,(f,nodes,fw,up,L,mode) in K.items():
        T,C=src(f,nodes); R=np.stack([np.cross(up,-fw),up,-fw]); T=T@R.T; q=T.reshape(-1,3); lo,hi=q.min(0),q.max(0); s=SC[n] if L is None else L/(hi-lo)[2]; T=T*s; lo,hi=lo*s,hi*s; mid=(lo+hi)/2
        # a tube is centred on its axis, a sight on its lens: take the median of the outline
        o=np.array([mid[0],mid[1],hi[2]]) if mode=='rear' else np.array([mid[0],lo[1],mid[2]]) if mode=='base' else np.array([mid[0],hi[1],mid[2]]) if mode=='top' else np.array([lo[0] if n=='x' else mid[0],mid[1],mid[2]])
        if mode=='side': o=np.array([lo[0]*0+mid[0],lo[1],mid[2]])
        T=T-o; lo,hi=lo-o,hi-o
        lum=C@np.array([.3,.6,.1]); C2=C.copy()
        cls=np.where(lum<.16,'poly','steel')
        if n=='pso': cls=np.where(lum<.3,'poly','steel')
        glass=(C[:,2]>C[:,0]*1.12)&(lum>.22) if n in('holo','reflex','acog','acog6','pso','rmr','dot') else np.zeros(len(T),bool)
        lab=palette(T,C2,cls,np.full(len(T),n,object),1).astype(object)
        lab[glass]=n+'_glass_8fb4d6'
        if n=='rmr': lab=np.array([n+('_glass_8fb4d6' if (c[2]-c[0])>.17 else '_poly_2b2d31') for c in C],object)
        if n in('holo','acog','acog6','reflex','dot'): lab=np.array([l if 'glass' in l else n+'_poly_1f2124' if 'poly' in l else n+'_steel_3b3d42' for l in lab],object)
        if n=='pso': lab=np.array([l if 'steel' not in l else 'pso_steel_5a5e58' for l in lab],object)
        if n=='afg': lab[:]=n+'_poly_2a2c30'
        if n in('vgrip','stub'): lab[:]=n+'_poly_26282b'
        if n=='light': lab=np.array([l for l in lab],object)
        u,li=np.unique(lab.astype(str),return_inverse=True); T,li=simplify(T,li.astype(np.int32),LIMIT.get(n,4000))
        for i,x in enumerate(u):
            if (li==i).sum()>=2: out.append((str(x),T[li==i]))
        info[n]=[round(float(v),3) for v in np.r_[lo,hi]]
    p,_=make('polar'); g=CFG['polar']['grip']; o=np.array([0,CFG['polar']['opt'][1]-g[1],CFG['polar']['opt'][0]-g[0]]); pts=[]
    for n,t in p:
        if n[0]=='O': out.append(('scope'+n[1:],t-o)); pts.append((t-o).reshape(-1,3))
    rings=np.concatenate([bx((0,.085,z),(.10,.20,.11)) for z in(-.24,.22)]); out.append(('scope_steel_484646',rings))
    q=np.concatenate(pts); info['scope']=[round(float(v),3) for v in np.r_[q.min(0),q.max(0)]]
    for n,l in extra().items():
        q=np.concatenate([t.reshape(-1,3) for _,t in l]); info[n]=[round(float(v),3) for v in np.r_[q.min(0),q.max(0)]]
        out+=[(n+'_'+m,t) for m,t in l]
    return out,info
if __name__=='__main__':
    out,info=kit(); H=hands(); write('glb/g59_kit.glb',out+H+[ref()]); json.dump(info,open('kit.json','w'))
    print(sum(len(t) for _,t in out),'tris',len(out),'meshes'); print(info)
    ims=[]
    for n in info:
        t=[(m,x) for m,x in out if m.split('_')[0]==n]; T,C=soup(t); im=forge.side(T,C/1.7,None,n+' '+' '.join(m[len(n)+1:] for m,_ in t)); ims.append(cv2.resize(im,(500,253),interpolation=cv2.INTER_AREA))
    while len(ims)%4: ims.append(np.full_like(ims[0],220))
    cv2.imwrite('out/kit.jpg',np.vstack([np.hstack(ims[i:i+4]) for i in range(0,len(ims),4)]))
