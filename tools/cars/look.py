"""Pictures of car kits and source models the way the engine draws them (smooth normals, culling, atlas, glass).
usage: python3 -I look.py out.png file.glb[,file2.glb] [paint] [views: f w r c s t b n l] [WxH]"""
import sys,re,json,subprocess,functools,numpy as np,cv2
sys.path[:0]=['/home/claude/tools']
import gltf,texbake
TRI=np.dtype([('p','<f4',9),('n','<f4',9),('uv','<f4',6),('col','<f4',3),('type','<i4'),('layer','<i4')])
lin=lambda c:np.power(np.clip(np.asarray(c,float),0,1),2.2)
rgb=lambda h:np.array([int(h[i:i+2],16) for i in (0,2,4)])/255.
TY={'P':1,'C':2,'M':2,'G':3,'J':6,'V':7,'L':7,'R':7,'A':7,'T':5,'K':7,'X':7,'I':0,'N':0,'E':7,'U':0}
FIX={'G':(.055,.075,.10),'J':(.9,.92,.95),'V':(.56,.055,.08),'T':(.07,.075,.08)}
CLASS=re.compile(r'^(?:S(?P<s>\w)|Q\w\w(?P<q>\w)|O\w(?P<o>\w)|W\w\w(?P<w>\w)|H(?P<h>\w))')
def cat(n):
    m=CLASS.match(n); return next((x for x in m.groups() if x),'X') if m else 'X'
def pack(T,N,UV,col,ty,lay):
    r=np.zeros(len(T),TRI); r['p']=T.reshape(-1,9); r['n']=N.reshape(-1,9); r['uv']=0 if UV is None else UV.reshape(-1,6); r['col']=col; r['type']=ty; r['layer']=lay; return r
def facen(t):
    n=np.cross(t[:,1]-t[:,0],t[:,2]-t[:,0]); n/=np.linalg.norm(n,axis=1,keepdims=True)+1e-12; return np.repeat(n[:,None],3,1)
def kit(path,paint='1D4A8C',S=1024,hide=''):
    j,b,P=gltf.prims(path); L=[]; R=[]
    for p in P:
        n=p['names'][-1]
        if n.startswith('REF') or not len(p['f']): continue
        c=cat(n)
        if c in hide: continue
        hx=n.split('_')[-1]; base=lin(rgb(hx)) if re.fullmatch('[0-9a-f]{6}',hx) else lin((.5,)*3)
        t=p['v'][p['f']]; a=p['p']['attributes']; nn=gltf.acc(j,b,a['NORMAL']).astype(float)[p['f']] if 'NORMAL' in a else facen(t)
        m=j['materials'][p['p']['material']].get('pbrMetallicRoughness',{}) if 'material' in p['p'] else {}
        uv=None; lay=-1; col=base
        if 'baseColorTexture' in m:
            if not L: L.append(cv2.resize(texbake.decode(j,b,m['baseColorTexture']['index'])[0],(S,S),interpolation=cv2.INTER_AREA))
            uv=gltf.acc(j,b,a['TEXCOORD_0']).astype(float)[p['f']]; lay=0; col=np.ones(3)
        if c=='P': col=lin(rgb(paint)); lay=-1
        elif c=='N': col=lin(rgb(paint))*.3; lay=-1
        elif c in 'GJV': col=lin(FIX[c]); lay=-1
        elif c=='T' and lay<0: col=lin(FIX[c])
        elif c=='A' and lay<0: col=lin((1,.6,.16))
        elif c=='R' and lay<0: col=lin((.67,.06,.09))
        elif c=='L' and lay<0: col=lin((.93,.94,.96))
        R.append(pack(t,nn,uv,col,TY.get(c,0),lay))
    return np.concatenate(R),L
def source(path,rot=None,length=17.,S=512,skip=None,own=True,both=False):
    """any glb: its own textures and normals"""
    j,b,P=gltf.prims(path); L=[]; idx={}; R=[]; rot=np.eye(3) if rot is None else np.array(rot,float)
    for p in P:
        nm=(p['matname'] or '')+' | '+' '.join(p['names'])
        if not len(p['f']) or (skip and re.search(skip,nm)): continue
        t=p['v'][p['f']]@rot.T; a=p['p']['attributes']; nn=None
        if own and 'NORMAL' in a:
            M=np.linalg.inv(p['M'][:3,:3]).T; q=gltf.acc(j,b,a['NORMAL']).astype(float)@M.T@rot.T; q/=np.linalg.norm(q,axis=1,keepdims=True)+1e-12; nn=q[p['f']]
        if nn is None: nn=facen(t)
        m=j['materials'][p['mat']] if p['mat'] is not None else {}; pb=m.get('pbrMetallicRoughness',{}); sg=m.get('extensions',{}).get('KHR_materials_pbrSpecularGlossiness',{})
        fac=(pb.get('baseColorFactor') or sg.get('diffuseFactor') or [1,1,1,1]); tx=pb.get('baseColorTexture') or sg.get('diffuseTexture'); lay=-1; uv=None; col=np.array(fac[:3],float)
        if tx is not None and 'TEXCOORD_%d'%tx.get('texCoord',0) in a:
            k=tx['index']
            if k not in idx:
                d=texbake.decode(j,b,k); idx[k]=-1
                if d is not None: idx[k]=len(L); L.append(cv2.resize(d[0],(S,S),interpolation=cv2.INTER_AREA))
            lay=idx[k]; uv=gltf.acc(j,b,a['TEXCOORD_%d'%tx.get('texCoord',0)]).astype(float)[p['f']]
        met=pb.get('metallicFactor',1); ro=pb.get('roughnessFactor',1); al=m.get('alphaMode','OPAQUE')
        ty=3 if al=='BLEND' and fac[3]<.75 else 2 if met>.6 and ro<.6 else 1 if ro<.35 else 7
        R.append(pack(t,nn,uv,col,ty,lay))
        if m.get('doubleSided') or both: R.append(pack(t[:,::-1],-nn[:,::-1],None if uv is None else uv[:,::-1],col,ty,lay))
    r=np.concatenate(R); q=r['p'].reshape(-1,3); lo,hi=q.min(0),q.max(0); s=length/(hi[2]-lo[2]); r['p']=((q-[(lo[0]+hi[0])/2,lo[1],(lo[2]+hi[2])/2])*s).reshape(-1,9); return r,L
def shot(car,cam,tgt,fov=34,W=640,H=400,SS=2):
    r,L=car; cam=np.array(cam,float); f=np.array(tgt,float)-cam; f/=np.linalg.norm(f); up=np.array([0,1,0.]); rt=np.cross(f,up); rt/=np.linalg.norm(rt); u=np.cross(rt,f)
    # the game is right handed with -Z ahead: right = f x up
    S=L[0].shape[0] if L else 1
    data=np.int32([W,H,SS,len(r),len(L),S]).tobytes()+np.float32(np.r_[cam,rt,u,f,fov]).tobytes()+r.tobytes()+b''.join(l[...,:3].tobytes() for l in L)
    o=subprocess.run(['/home/claude/view_cars/look'],input=data,capture_output=True).stdout; return np.frombuffer(o,np.uint8).reshape(H,W,3)[...,::-1].copy()
def views(info):
    ax,tr,rad=info['axle'],info['track'],info['rad']; h=info['height']
    return dict(f=((-13,5.2,-17),(0,1.6,-.6),34),r=((12,5.4,17),(0,1.8,.6),34),w=((-tr-7.5,2.0,-ax-3.2),(-tr,rad,-ax),24),W=((tr+7,1.9,ax+2.6),(tr,rad,ax),24),
        s=((-26,2.6,0),(0,2.,0),39),n=((0,3.2,-19),(0,2.,0),26),b=((0,3.6,19),(0,2.2,0),26),t=((-6,15,-11),(0,1,0),42),
        N=((-1.2,2.6,info['front']-6.5),(0,1.9,info['front']),34),B=((1.4,3.2,info['rear']+6.5),(0,2.3,info['rear']),34),
        c=((-1.25,info.get('eye',h*.8),info.get('seat',.9)+.75),(-.9,info.get('eye',h*.8)-.75,-5),75),g=((-8.5,h*.86,-6.2),(-.5,h*.66,-.2),32),d=((-9,h*.8,1.2),(0,h*.62,.4),34),l=((-4.5,2.8,info['front']-4),(-2.3,2.,info['front']+1),32),L=((4.6,3.2,info['rear']+4),(2.3,2.3,info['rear']-1),32))
def sheet(cars,vs,info=None,W=560,H=350,SS=2,cols=None):
    """cars: [(label,(tris,layers),info)]"""
    rows=[]
    for lab,c,inf in cars:
        V=views(inf); ims=[]
        for v in vs: im=shot(c,*V[v],W=W,H=H,SS=SS); cv2.putText(im,lab,(8,20),0,.55,(0,0,0),3,cv2.LINE_AA); cv2.putText(im,lab,(8,20),0,.55,(255,255,255),1,cv2.LINE_AA); ims.append(im)
        rows.append(ims)
    if cols: fl=[i for r in rows for i in r]; fl+=[np.zeros_like(fl[0])]*(-len(fl)%cols); rows=[fl[i:i+cols] for i in range(0,len(fl),cols)]
    return np.vstack([np.hstack(r) for r in rows])
ID={'kanzo':'civic','ironvale':'ironvale69','braunhof':'bmw_e46gtr','rampart':'demon','miravo':'sportcoupe','zuffen':'porsche911','gelande':'gclass_c','sovereign':'rr_wraith','vantor':'rrs23','regent':'ghostk','serafina':'six6c','valor':'valore','torvane':'urusk','kaveria':'kaveria','aervelto':'aervelto','spectra':'goblin12'}
COL={'w124':'8A1F2B','w126':'23303E','v240':'8C9A7A','taxi':'C9B48A','golf':'B3261E','spectra':'2F7A2A','regent':'1D4A8C','vantor':'F1F1EE','gelande':'17191C','torvane':'123A2A','sovereign':'B9BEC6','serafina':'C4161C','valor':'F08A12','aervelto':'D8B213','zuffen':'E9E9E6','kaveria':'2A5BC0','ironvale':'5E1226','braunhof':'3C6FB0','rampart':'D8481C','miravo':'9A1B22','kanzo':'C9CDD2'}
def info(m,d='/home/claude/cars3'): return json.load(open(f'{d}/{m}_info.json'))
if __name__=='__main__':
    out,ids,vs=sys.argv[1:4]; d=sys.argv[4] if len(sys.argv)>4 else '/home/claude/cars3'; W,H=map(int,(sys.argv[5] if len(sys.argv)>5 else '560x350').split('x')); cols=int(sys.argv[6]) if len(sys.argv)>6 else None
    ids=list(ID) if ids=='all' else ids.split(',')
    cs=[(i,kit(f'{d}/{ID.get(i,i)}_v3.glb',COL.get(i,'4C6E91')),info(ID.get(i,i),d)) for i in ids]
    cv2.imwrite(out,sheet(cs,vs,W=W,H=H,cols=cols))
