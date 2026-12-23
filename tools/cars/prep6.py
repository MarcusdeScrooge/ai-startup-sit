"""R57: source models -> clean class-tagged glb for build4 (python3 prep6.py name...).
Makers' marks, lettering, plates, spare variants and generic chassis parts of other packs go; every primitive gets material NYD_<class>_<n>."""
import sys,re,json,struct; sys.path[:0]=['/home/claude/tools']
import numpy as np,gltf,cmesh
from scipy.sparse import coo_matrix
from scipy.sparse.csgraph import connected_components
SRC='/home/claude/new6/cand/%s.glb'; OUT='/home/claude/new6/clean/%s.glb'
NEW=dict(gls600='maywald',shark='hai',s222='sonder',w140='kaban',supra='suprema')
def lin(h): return [((int(h[i:i+2],16)/255)) for i in (0,2,4)]
def write(path,parts,node='car'):
    g=dict(asset=dict(version='2.0'),scene=0,scenes=[dict(nodes=[])],nodes=[],meshes=[],materials=[],accessors=[],bufferViews=[],buffers=[]); blob=bytearray()
    def add(a,comp,typ,mm=False):
        while len(blob)%4: blob.append(0)
        g['bufferViews'].append(dict(buffer=0,byteOffset=len(blob),byteLength=a.nbytes)); blob.extend(a.tobytes()); d=dict(bufferView=len(g['bufferViews'])-1,componentType=comp,count=len(a),type=typ)
        if mm: d['min']=a.min(0).tolist(); d['max']=a.max(0).tolist()
        g['accessors'].append(d); return len(g['accessors'])-1
    M={}
    for cat,col,v,f,n,name in parts:
        k=(cat,tuple(np.round(col,3)))
        if k not in M: M[k]=len(M); g['materials'].append(dict(name='NYD_%s_%02d'%(cat,len(M)),pbrMetallicRoughness=dict(baseColorFactor=[float(x) for x in col]+[1.],metallicFactor=.9 if cat in 'CM' else 0.,roughnessFactor=.25 if cat in 'PGCM' else .55)))
        a=dict(POSITION=add(v.astype(np.float32),5126,'VEC3',True))
        if n is not None: a['NORMAL']=add(n.astype(np.float32),5126,'VEC3')
        g['meshes'].append(dict(primitives=[dict(attributes=a,indices=add(f.astype(np.uint32).reshape(-1),5125,'SCALAR'),material=M[k])])); g['nodes'].append(dict(name=re.sub(r'[^\w.]','_',name),mesh=len(g['meshes'])-1)); g['scenes'][0]['nodes'].append(len(g['nodes'])-1)
    while len(blob)%4: blob.append(0)
    g['buffers'].append(dict(byteLength=len(blob))); js=json.dumps(g).encode(); js+=b' '*(-len(js)%4)
    open(path,'wb').write(struct.pack('<III',0x46546C67,2,20+len(js)+8+len(blob))+struct.pack('<II',len(js),0x4E4F534A)+js+struct.pack('<II',len(blob),0x4E4942)+blob)
def comps(v,f):
    T=v[f]; V,F=cmesh.weld(T); g=coo_matrix((np.ones(len(F)*2),(np.r_[F[:,0],F[:,1]],np.r_[F[:,1],F[:,2]])),shape=(len(V),len(V))); l=connected_components(g,directed=False)[1][F[:,0]]; return np.unique(l,return_inverse=True)[1],T
def boxes(l,T): lo=np.full((l.max()+1,3),1e9); hi=-lo; np.minimum.at(lo,l,T.min(1)); np.maximum.at(hi,l,T.max(1)); return lo,hi
CAR={}
ALWAYS=r'badge|letter|logo|subiyar|nakleiki|showcase_plate|_brabus\.|\|primary|invisible'
BLACK='101114'; RED='7a0c10'
CAR['gls600']=dict(block=[(.44,.42,.88,2.10)],drop=[r'amdb11_badging',r'gavril',r'gls_glass_1.*dash|dash.*gls_glass_1',r'taillightglass.*gls_glass_1',r'^gls_(taillight|tailgatelight)_[LR]\.\d+\|(?!gls_black)',r'jetblack',r'steer_amg\.001',r'gls_paint_two',r'vehicle_basic',r'vstav_(black|carbon)\.|int_vstav_wood1',r'^gls_(?!dno|tubs).*\|etk800\.0',r'^etk_',r'vehicle_vehglass'],
 rules=[(r'dno|tubs','U','0c0d0f'),(r'Scene_-_Root','T'),(r'^wheel\.','M','c9ccd0'),(r'amdb11_caliper','M','1b1c1f'),(r'amdb11','M'),(r'engine_maybach|dvig','E'),(r'gls_steer','H'),
  (r'rgblent','I','ffd9a8'),(r'^gls_(seat|doorpanel).*gls_interior\.','I','cdb792'),(r'^gls_(seat|doorpanel).*(interior1|leather)','I','4a2f22'),(r'^gls_(int|dash).*leather_black','I','2a2422'),(r'^gls_int\..*mirror','C'),(r'^gls_(int|seat|dash|doorpanel|signalstalk|screen|gaspedal|brakepedal)','I'),(r'wood','I','2a1a12'),
  (r'headlightglass','J'),(r'(taillight|tailgatelight)glass|bumper_R_b.*etk800_glass','R',RED),(r'windshield|doorglass|sunroof','G'),(r'mirror_.*sig','A'),(r'mirror\.159','C'),(r'gls_stop','R',RED),(r'headlight.*(lsig|fara|svet)','L','eef3ff'),
  (r'gls_paint','P'),(r'tailgate.*torpedka','I'),(r'gls_kaki','C','d4d7db'),(r'rearwiper','K',BLACK),(r'wheel_42b|wheel_42a','K','8b8f95')],default='K',
 cut=[('C',(-.09,.09,.93,1.12,2.2,2.36)),('C',(-.12,.12,1.08,1.22,-2.75,-2.5))])
CAR['s222']=dict(block=[(.44,.36,.76,1.98)],drop=[r'(?<!hood)_2013(?!_maybach)',r'headlight_us',r'^sw222_(diff|driveshaft|halfshaft|heatshield|hub|intercooler|lowerarm|radiator|radsupport|shock|spring_R|steeringbox|strut_F|subframe|swaybar|tierod|transfercase|transmission|upperarm|fueltank|bumperbar|exhaust_|lip_brabus|taillightframe)',r'sw222_engine\.|sw222_engine\|',r'gavril|etk_engine_i6',r'mblogo',r'tail_lights0',r'amdb11_badging'],
 rules=[(r'Scene_-_Root','T'),(r'sw222_wheel_amg','M','a9adb3'),(r'amdb11_caliper','M','8e1512'),(r'amdb11','M'),(r'sw222_engine|engbay','E'),(r'sw222_steer.*texture46','H','8d9299'),(r'sw222_steer.*(texture28|alcantara)','H','7a4a30'),(r'sw222_steer\b|sw222_steer\.','H','1d1b1a'),
  (r'taillightglass','R',RED),(r'headlightframe.*(runninglight|amg_texture12|headlight\b|sw222_headlight)','L','eef3ff'),(r'headlightframe.*signal','A'),(r'headlightframe.*glass','J'),(r'headlightframe','K','2b2d31'),(r'headlightglass','J'),(r'bumper_R.*vehiclelights|bumper_R.*glass','R',RED),(r'brakelight','R',RED),(r'mirror_[LR].*(signal|glass)','A'),(r'mirror\.003','C'),
  (r'windshield|doorglass|_glass','G'),(r'sw222_paint(?!_2)','P'),(r'doorpanel|sw222_(dash|seat|body_trim|sunvisor|intmirror)','I'),(r'interior|amg_texture|alcantara|sw222_red','I'),(r'trim_chrome|_trim\b|fender_._trim|exhausttip|trim_final','C','c9ccd1'),(r'grille.*main_alt_2|door_.*main_alt_2','C','c9ccd1')],default='K',cut=[('C',(-.09,.09,.75,.84,2.1,2.26))])
CAR['w140']=dict(block=[(.36,.44,.70,2.06)],drop=[r'e60_engine',r'bumper_F_AMG\|w140_glass',r'^w140_(arm|coilover|diff|driveshaft|halfshaft|hub|lowerarm|strut|subframe|swaybar|tierod|transmission|caliper|block|brake_R|engine1|exhaust_AMG|taillightframe|needle)',r'etki_needle',r'etki_engine',r'prot\b'],
 rules=[(r'Scene_-_Root','T'),(r'wheel_tevz','M','b9bdc3'),(r'brakedisc','M','6b6e73'),(r'w140_engine','E'),(r'w140_dno|w140_jo','U','0c0d0f'),(r'w140_steer.*chrome','H','c9ccd1'),(r'w140_steer.*derevo','H','3a2014'),(r'w140_steer','H','1a1b1d'),
  (r'w140_fonar','R',RED),(r'headlightglass','J'),(r'(bliz|pered)','L','eef3ff'),(r'(lsig|rsig)','A'),(r'backlight|doorglass|windshield','G'),(r'mirror\.001','C'),(r'(interior|derevo|alcantara|knopt|_but|din|verh|priborka)\b','I'),(r'seat|pedal|parking','I'),(r'w140_mirror.*sunburst','P'),(r'w140_hood_bl.*wheel_42b','C','b9bdc2'),(r'\|w140_2$|\|w140$|\|w140\.','P'),(r'chrome','C','d4d7db')],default='K',cut=[('C',(-.06,.06,.74,.86,2.19,2.28)),('C',(-.09,.09,.18,.22,2.3,2.4))])
CAR['supra']=dict(pre=lambda P:straight(P),drop=[r'Badges'],
 rules=[(r'MKV\.Tire','T'),(r'Brake\.Caliper','M','a01412'),(r'BrakeDisc','M','8a8d92'),(r'body_paint','P'),(r'Window','G'),(r'HeadlightGlass','J'),(r'Signal|YellowGlass','A'),(r'\|(Runninglight|Headlight|Reverselight)','L','eef3ff'),(r'Taillight|BrakeLight|RedGloss','R','a01014'),(r'Leather','I','1c1c1f'),(r'Alcantara','I','2a2b2e'),(r'Carpet','I','141416'),(r'Monitor|Screen','I','0a0d12'),(r'Metallic','M','c4c7cc'),(r'GrayChrome','C','8d9196'),(r'\|Chrome','C','2a2c30')],default='K',
 inner=(-.74,.74,.30,1.22,-1.05,.72),cut=[(k,b) for k in 'KCM' for b in ((-.11,.11,.60,.90,2.0,2.5),(-.36,.36,.70,1.02,-2.5,-2.05))])
def shark(P):
    """the coupe comes in pieces with spare bumpers, roofs and wheels around it"""
    keep={171:0,100:0,174:0,164:0,173:0,84:0,23:0,149:0,9:0,48:0,145:0,146:0,147:0,148:0,106:0,107:0,94:0,92:0,88:0,86:0,17:0,19:0,20:0,21:0,16:0,15:0,2:0,141:0,142:0,143:0,144:0,22:0,64:0,65:0,33:0,61:0,63:0,6:0,114:0,111:0,
          80:0,43:0,42:0,41:0,140:0,134:0,128:0,122:0,161:0,160:0,158:0,139:0,133:0,127:0,121:0,103:0,46:0,45:0,78:0,44:'roof',12:'wheel',3:'wheel',31:'steer'}
    R=[]; body=None
    for p in P:
        nm=[x for x in p['names'] if 'gtishka' in x or re.match(r'mesh',x)][-1]; m=re.match(r'mesh\.(\d+)',nm); k=int(m.group(1)) if m else None
        if k is None or k not in keep: continue
        p=dict(p); p['matname']=re.sub(r'^mesh\.\d+_','',nm); p['names']=['p%03d'%k]; p['how']=keep[k]; R.append(p)
    bv=np.concatenate([p['v'] for p in R if p['names']==['p173'] and 'glass' not in p['matname']]); roof=[p for p in R if p['how']=='roof']; rv=np.concatenate([p['v'] for p in roof])
    from scipy.spatial import cKDTree; t=cKDTree(bv); lo,hi=rv.min(0),rv.max(0); edge=rv[(np.abs(rv[:,0])>hi[0]-.03)|(rv[:,2]>hi[2]-.03)|(rv[:,2]<lo[2]+.03)]
    best=min((np.percentile(t.query(edge-[0,d,0])[0],60),d) for d in np.arange(.4,.95,.005)); print('  roof sits',best); W=[]
    for p in R:
        n=None if 'NORMAL' not in p['p']['attributes'] else gltf.acc(J,B,p['p']['attributes']['NORMAL']).astype(float)@np.linalg.inv(p['M'][:3,:3])
        if n is not None: n/=np.linalg.norm(n,axis=1,keepdims=True)+1e-12
        p['n']=n
        if p['how']=='roof': p['v']=p['v']-[0,best[1],0]; W.append(p)
        elif p['names']==['p084']: p['v']=p['v']-[0,.30,0]; W.append(p)
        elif p['how']=='wheel':
            for sx in (-1,1):
                for z in (1.43,-1.40):
                    q=dict(p); s=np.array([sx,1,sx],float); q['v']=p['v']*s+[sx*.775,.33,z]; q['n']=None if n is None else n*s; q['names']=['wheel']; W.append(q)
        elif p['how']=='steer':
            a=np.radians(22); Rx=np.array([[1,0,0],[0,np.cos(a),-np.sin(a)],[0,np.sin(a),np.cos(a)]])@np.array([[1,0,0],[0,0,1],[0,-1,0]],float); q=dict(p); q['v']=p['v']@Rx.T+[.355,.87,.25]; q['n']=None if n is None else n@Rx.T; W.append(q)
        else: W.append(p)
    return W
CAR['shark']=dict(block=[(.44,.42,.72,2.02)],pre=shark,drop=[r'cam_0',r'p100\|.*logotip',r'p022\|etk',r'p114\|etk',r'detali'],
 rules=[(r'^wheel\|.*tire','T'),(r'^wheel\|.*logotip',None),(r'^wheel\|.*wheel2','M','2a2c30'),(r'^wheel','M','b4b8be'),(r'^p031','H','1a1b1e'),(r'p149|p009|p048','U','0c0d0f'),(r'p114|p111','E'),
  (r'p01[79]\|.*black','K',BLACK),(r'p01[79]|p02[01]','R',RED),(r'p01[56]',None),(r'p08[68]','J'),(r'headlightmesh_glass','J'),(r'p09[24]','K','3a3d43'),(r'p164\|.*refract','R',RED),(r'glass','G'),(r'signal_R|mirror_cx','C'),
  (r'p(08|04|14|13|12|16|15|10|07)\d\|.*(stitch)','I','8e1f1c'),(r'p(080|041|042|043|128|122|134|140|161|160|158|139|133|127|121|103|046|045|078)\|.*(chrome)','I','a8acb2'),(r'p(080|041|042|043|128|122|134|140|161|160|158|139|133|127|121|103|046|045|078)\|','I','1c1d20'),
  (r'gtishka_body','P'),(r'chrome','C','c9ccd1'),(r'carbon','K','17181b'),(r'miniblack|carpet|\\|gtishka_black|etk800','K','141518')],default='K',cut=[('K',(-.17,.17,.40,.76,2.05,2.4)),('C',(-.17,.17,.40,.76,2.05,2.4)),('P',(-.09,.09,.74,.84,2.0,2.3)),('C',(-.09,.09,.74,.84,2.0,2.3))])
def straight(P):
    q=np.concatenate([p['v'][p['f']].reshape(-1,3) for p in P if 'Tire' in p['matname']]); mid=np.median(q[:,2]); c={}
    for sx in (-1,1):
        for sz in (-1,1): t=q[(np.sign(q[:,0])==sx)&(np.sign(q[:,2]-mid)==sz)]; c[sx,sz]=(t.min(0)+t.max(0))/2
    d=(c[1,1]+c[-1,1]-c[1,-1]-c[-1,-1]); a=-np.arctan2(d[0],d[2]); print('  yaw %.2f deg'%np.degrees(a)); R=np.array([[np.cos(a),0,np.sin(a)],[0,1,0],[-np.sin(a),0,np.cos(a)]])
    m=(sum(c.values())/4)*[1,0,1]
    for p in P:
        n=gltf.acc(J,B,p['p']['attributes']['NORMAL']).astype(float)@np.linalg.inv(p['M'][:3,:3])@R.T; n/=np.linalg.norm(n,axis=1,keepdims=True)+1e-12; p['n']=n; p['v']=(p['v']-m)@R.T
    return P
def run(name):
    global J,B
    c=CAR[name]; J,B,P=gltf.prims(SRC%name)
    if c.get('pre'): P=c['pre'](P)
    out=[]; cnt={}
    for p in P:
        nd=p['names'][-2] if len(p['names'])>1 else p['names'][-1]; key=nd+'|'+p['matname']
        if re.search(ALWAYS,key,re.I) or any(re.search(r,key) for r in c['drop']): continue
        cat,col=c['default'],None
        for r in c['rules']:
            if re.search(r[0],key): cat=r[1]; col=r[2] if len(r)>2 else None; break
        if cat is None: continue
        if col is None: pb=J['materials'][p['mat']].get('pbrMetallicRoughness',{}); q=np.array(pb.get('baseColorFactor',[.8]*4)[:3]); q=np.maximum(q,1e-6)**(.8 if cat=='I' else .4545); q=np.minimum(q,.78) if cat!='P' else q; q=np.maximum(q,.05)
        else: q=np.array(lin(col))
        n=p.get('n')
        if n is None and 'NORMAL' in p['p']['attributes'] and 'how' not in p: n=gltf.acc(J,B,p['p']['attributes']['NORMAL']).astype(float)@np.linalg.inv(p['M'][:3,:3]); n/=np.linalg.norm(n,axis=1,keepdims=True)+1e-12
        v,f=p['v'],p['f']; todo=[(cat,q,f)]
        cuts=[b for a,b in c.get('cut',()) if a==cat]
        if cuts or (c.get('inner') and cat in 'KC'):
            l,T=comps(v,f); lo,hi=boxes(l,T); kill=np.zeros(len(lo),bool)
            for b in cuts: b=np.array(b); kill|=(lo>=b[::2]).all(1)&(hi<=b[1::2]).all(1)
            if kill.any(): print('  cut',key[:60],int(kill[l].sum()))
            todo=[(cat,q,f[~kill[l]])]
            if c.get('inner') and cat in 'KC': b=np.array(c['inner']); m=(lo>=b[::2]).all(1)&(hi<=b[1::2]).all(1); todo=[(cat,q,f[~m[l]&~kill[l]]),('I',q,f[m[l]&~kill[l]])]
        for a,q,f_ in todo:
            if len(f_): out.append((a,q,v,f_,n,key)); cnt[a]=cnt.get(a,0)+len(f_)
    for x,y0,y1,z in c.get('block',()):
        v=np.array([[-x,y0,z],[x,y0,z],[x,y1,z],[-x,y1,z]],float); f=np.array([[0,1,2],[0,2,3]]); out.append(('K',np.array(lin('0a0b0d')),v,f,None,'block'))
    write(OUT%NEW[name],out); print(name,cnt)
if __name__=='__main__':
    for n in sys.argv[1:]: run(n)
