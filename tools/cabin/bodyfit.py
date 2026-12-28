"""R82: takes the black insides out of a body file and puts the light interior of lod.py in.
usage: bodyfit.py car[,car]|all   -> /home/claude/out_body/<file>.glb   and a table for the game (steering wheel, seat)"""
import sys; sys.path[:0]=['/home/claude/view_cabin','/home/claude/tools']
import os,json,struct,numpy as np,cv2
import gltf,skinprep,bodies,shell,street,lod,rt
from scipy.sparse import coo_matrix
from scipy.sparse.csgraph import connected_components
OUT='/home/claude/out_body/'; os.makedirs(OUT,exist_ok=True)
KIND={'S':1,'Q':3,'O':2,'W':3,'H':1}; KEEP='GLJRVATM'
def comps(v,f):
    k=np.round(v*200).astype(np.int64); _,w=np.unique(k,axis=0,return_inverse=True); w=w.ravel()[f]; n=w.max()+1
    g=coo_matrix((np.ones(len(w)*2),(np.r_[w[:,0],w[:,1]],np.r_[w[:,1],w[:,2]])),shape=(n,n)); return connected_components(g,directed=False)[1][w[:,0]]
def inner(c,info,margin=.30):
    """is a point well inside of the passenger room?"""
    sh,O=c.sh,c.O; back=(info['wall'] if info.get('wall') else min(info['back']-.25,info['bench']+2.75))
    def f(p,m=margin,far=None):
        x,y,z=np.abs(p[:,0]),p[:,1],p[:,2]; zz=np.clip(z,sh.wins[0]['z0'],max(w['z1'] for w in sh.wins)); by=sh.belt(zz); wide=np.where(y>by,sh.side(zz,np.maximum(y,by)),sh.side(zz,by))
        top=np.full(len(p),-9.)
        for dx in (.013,-.021): i,t,_=c.shellmap().trace(np.stack([p[:,0]+dx,np.full(len(p),9.),z],1),np.tile([0,-1.,0],(len(p),1))); top=np.maximum(top,np.where(i>=0,9.-t,-9))
        under=top-.10-m*.4
        return (x<wide-m)&(y<under)&(y>c.floor+.04)&(z>float(O.zlo(0))+.02)&(z<(far or back))
    return f
ENCLOSED={'bolide':lambda c,q:(np.abs(q[:,0])<c.W(c.zf)-.02)&(q[:,1]>c.floor-.2)&(q[:,1]<c.yd+.24)&(q[:,2]>c.zf-1.5)&(q[:,2]<c.ez),'bastion':lambda c,q:(np.abs(q[:,0])<c.W(c.zf)+.2)&(q[:,1]>c.floor-.2)&(q[:,2]>c.zf-2.2)&(q[:,2]<c.ez+4.4),'eurovan':lambda c,q:(np.abs(q[:,0])<3.25)&(q[:,1]>c.floor-.1)&(q[:,1]<c.yd+.6)&(q[:,2]>-6.36)&(q[:,2]<c.ez-.45),'kirir':lambda c,q:(np.abs(q[:,0])<c.W(c.zf)-.05)&(q[:,1]>c.floor-.2)&(q[:,1]<c.yd+.1)&(q[:,2]>c.zf-1.9)&(q[:,2]<c.ez)}
_HULL={}
def enclosed(car,p,n):
    """no way out to the sky from either side of the face: a leftover of the old inside, not the skin"""
    if car not in _HULL: _HULL[car]=rt.Scene(np.concatenate([q['v'][q['f']] for q in bodies.load(car) if q['kind'] not in 'WH' and q['cat'] in 'PGKXCLJRVA']))
    k=np.arange(64)+.5; y=-.05+1.05*k/64; a=k*2.399963; r=np.sqrt(np.maximum(1-y*y,0)); D=np.stack([r*np.cos(a),y,r*np.sin(a)],1); shut=np.ones(len(p),bool)
    for sg in (-1,1):
        for d in D: i,_,_=_HULL[car].trace(p+n*sg*.02,np.tile(d,(len(p),1))); shut&=i>=0
    return shut
def fit(car,verbose=True):
    src=bodies.BODY[car]; j,b=gltf.load(src); d=np.load(lod.OUT+car+'.npz'); info=json.loads(str(d['info'])); c=lod.Full(car); c.colors(); ins=inner(c,info); door=bodies.door(car); report={}; drop=set(); index={}
    back=(info['wall'] if info.get('wall') else min(info['back']-.25,info['bench']+2.75))
    for ni,n in enumerate(j['nodes']):
        if 'mesh' not in n: continue
        nm=n['name']; k=nm[0]
        if nm=='REF' or k not in KIND or k=='W': continue
        cat=nm[KIND[k]]; p=j['meshes'][n['mesh']]['primitives'][0]
        if j['materials'][p.get('material',0)].get('name')=='authored_cabin_dark': drop.add(ni); report[nm]='all'; continue # the first cab and patrol car: a black cabin of their own
        if k=='H': drop.add(ni); report[nm]='all'; continue
        if cat in KEEP: continue
        v=gltf.acc(j,b,p['attributes']['POSITION']).astype(float); f=gltf.acc(j,b,p['indices']).reshape(-1,3).astype(int)
        if not len(f): continue
        cen=v[f].mean(1); ar=np.linalg.norm(np.cross(v[f[:,1]]-v[f[:,0]],v[f[:,2]]-v[f[:,0]]),axis=1)/2+1e-9; lab=comps(v,f); n_=lab.max()+1; A=np.bincount(lab,ar,n_); q=ins(cen); share=np.bincount(lab,ar*q,n_)/A
        if car in lod.VAN+('travel',) and k=='S' and nm.split('_')[-1] in ('2d3036','101215') : drop.add(ni); report[nm]='kit'; continue # the engine kit stood in the driver's cab
        if car=='ambul' and nm=='SN26_808080': drop.add(ni); report[nm]='kit'; continue
        if cat=='I' and k=='S' and nm.endswith('24262a') and cen[:,2].mean()>c.ez+1.8: continue # the floor of the boot stays
        if cat=='I' and k=='S':
            loose=ins(cen,.02)|((cen[:,2]>c.zf-1.2)&(cen[:,2]<back)&(cen[:,1]>c.floor-.2)); kill=(np.bincount(lab,ar*loose,n_)/A)[lab]>.5; kill|=loose&(cen[:,1]>c.floor+.1)
        elif k=='O': # the door: what sticks out of its card into the room goes
            kill=(share[lab]>.5)|(ins(cen,.22) if cat in 'IUXKCN' else False)
        else:
            kill=share[lab]>.6; kill|=ins(cen,.62 if cat in 'PNU' else .28)
            if cat in 'KXC': kill|=ins(cen,.12)&(cen[:,2]<c.ez+.7)&(cen[:,1]>c.ey+.08)&(np.abs(cen[:,0])<1.3) # the blot of a mirror under the header
            if cat in 'KXC' and k=='S': kill|=ins(cen,.17)&(cen[:,2]>c.ez-1.)&(np.abs(cen[:,0])<c.W(c.ez)-.30)&(cen[:,1]<c.ey+.35) # old seats
            if cat in 'KXCE': kill|=ins(cen,.10)&(cen[:,2]<c.ez-.8)&(cen[:,1]<c.yd+.35) # the old dash
            if cat in 'KXC': kill|=ins(cen,.0)&(cen[:,2]>float(c.O.zlo(0))+.30)&(cen[:,2]<c.zf)&(cen[:,1]>c.yd-.5)&(np.abs(cen[:,0])<c.W(c.zf)-.12)&(cen[:,1]<c.yd+.30) # its upper face
        if info.get('shelf') and cat in 'KXCI' and k in 'SQ': # the old shelf under the back window
            z0,z1,ys=info['shelf']; kill=kill|((np.abs(cen[:,0])<c.W(c.ez)-.15)&(cen[:,1]>ys-.35)&(cen[:,1]<ys+.45)&(cen[:,2]>z0-.3)&(cen[:,2]<z1)&ins(cen,.1,z1))
        if car=='eurovan' and cat=='P' and k=='S': kill=kill|((np.abs(cen[:,0])<3.0)&(cen[:,1]>4.9)&(cen[:,1]<7.0)&(cen[:,2]>-5.8)&(cen[:,2]<-4.4)) # splinters of the old frame in front of the lining
        if car=='bastion' and cat in 'PKNXU': kill=kill|(ins(cen,-.35)&(cen[:,1]<c.yd-.1))|((cen[:,1]>c.ey-.2)&(np.abs(cen[:,0])<2.95)&(cen[:,2]>c.O.z1-.2)&(cen[:,2]<c.ez+4.2)&(cen[:,1]<7.62))
        if car=='puck' and cat=='P' and k=='S': kill=kill|(ins(cen,-.1)&(cen[:,1]<c.yd-.2)) # the painted tunnel
        if car in bodies.R88 and nm.split('_')[-1] in ('1b2f55','cfd4d9','101215','14202e','15181d','121418','55585e'): continue # the marks of the maker stay
        if car=='carib' and nm.endswith('d9c9a9'): continue # the folded roof behind the rear bench
        if car in ENCLOSED and cat in 'PKXC' and k in 'SQO':
            zone=ENCLOSED[car](c,cen)&~kill
            if zone.any():
                e=np.cross(v[f[zone][:,1]]-v[f[zone][:,0]],v[f[zone][:,2]]-v[f[zone][:,0]]); e/=np.linalg.norm(e,axis=1,keepdims=True)+1e-12; kill=kill.copy() if hasattr(kill,'copy') else kill; kill[np.where(zone)[0][enclosed(car,cen[zone],e)]]=True
        if cat=='E' and k=='S' and car in lod.VAN: kill|=(np.bincount(lab,q|ins(cen,-.2),n_)>0)[lab]&(cen[:,1]>c.floor+.1) # an engine block in the middle of the cab
        if kill.any(): report[nm]=int(kill.sum()); index[ni]=f[~kill]
        if kill.all(): drop.add(ni)
    # the new pieces
    new=[]; im=d['img']; av=''.join('%02x'%int(t) for t in im.reshape(-1,3).mean(0)); used={n['name'] for i,n in enumerate(j['nodes']) if 'mesh' in n and i not in drop}
    for w,nm in (('I','SI60_'),('H','HI0_'),('L','OLI1_'),('R','ORI1_')):
        if w+'_v' in d:
            nm=nm+av
            while nm in used: nm=nm[:-7]+str(int(nm[-8])+1 if nm[-8].isdigit() else 2)+nm[-7:]
            new.append((nm,*(d[w+'_'+k] for k in ('v','f','n','uv')),w=='I'))
    write(OUT+os.path.basename(src),j,b,drop,index,new,im)
    seat=dict(c=info['hub'],n=info['axis'],r=info['r'])
    if verbose: print('%-9s %-22s %5.2f MB (was %.2f)'%(car,os.path.basename(src),os.path.getsize(OUT+os.path.basename(src))/1e6,os.path.getsize(src)/1e6),'out:',' '.join('%s:%s'%q for q in report.items())[:260])
    return report,seat
def write(out,j,b,drop,index,new,im):
    g={k:v for k,v in j.items() if k not in ('nodes','meshes','accessors','bufferViews','buffers','skins','images','textures','materials','scenes')}; g.update(nodes=[],meshes=[],accessors=[],bufferViews=[],skins=[],images=[],textures=[],materials=json.loads(json.dumps(j['materials'])),scenes=[dict(nodes=[])]); blob=bytearray(); amap={}
    def raw(by,target=None):
        while len(blob)%4: blob.append(0)
        v={'buffer':0,'byteOffset':len(blob),'byteLength':len(by)}; blob.extend(by)
        if target: v['target']=target
        g['bufferViews'].append(v); return len(g['bufferViews'])-1
    def put(a,ct,ty,target=None,mm=False):
        v=raw(np.ascontiguousarray(a).tobytes(),target); d={'bufferView':v,'componentType':ct,'count':len(a),'type':ty}
        if mm: d['min']=a.min(0).tolist(); d['max']=a.max(0).tolist()
        g['accessors'].append(d); return len(g['accessors'])-1
    def copy(i,target=None):
        if i in amap: return amap[i]
        o=j['accessors'][i]; a=gltf.acc(dict(j,accessors=[{k:v for k,v in q.items() if k!='normalized'} for q in j['accessors']]) if o.get('normalized') else j,b,i); k=put(a,o['componentType'],o['type'],target); d=g['accessors'][k]
        for q in ('min','max','normalized'):
            if q in o: d[q]=o[q]
        amap[i]=k; return k
    # only the pictures which something still uses
    um=sorted({p['material'] for i,n in enumerate(j['nodes']) if 'mesh' in n and i not in drop for p in j['meshes'][n['mesh']]['primitives'] if 'material' in p}); mm={m:k for k,m in enumerate(um)}; mats=[json.loads(json.dumps(j['materials'][m])) for m in um]
    def tex(o,f):
        if isinstance(o,dict):
            for k,v in o.items():
                if k.endswith('Texture') and isinstance(v,dict): f(v)
                else: tex(v,f)
    ut=[]; tex({'a':{str(i):m for i,m in enumerate(mats)}},lambda v:ut.append(v['index'])); ut=sorted(set(ut)); tm={t:k for k,t in enumerate(ut)}; tex({'a':{str(i):m for i,m in enumerate(mats)}},lambda v:v.__setitem__('index',tm[v['index']])); ui=sorted({j['textures'][t]['source'] for t in ut}); im_={q:k for k,q in enumerate(ui)}; g['materials']=mats
    for t in ui:
        q=j['images'][t]; bv=j['bufferViews'][q['bufferView']]; g['images'].append(dict(q,bufferView=raw(b[bv.get('byteOffset',0):bv.get('byteOffset',0)+bv['byteLength']])))
    g['textures']=[dict(j['textures'][t],source=im_[j['textures'][t]['source']]) for t in ut]; g.setdefault('samplers',[{'magFilter':9729,'minFilter':9987,'wrapS':33071,'wrapT':33071}])
    g['images'].append({'name':'inside','mimeType':'image/png','bufferView':raw(cv2.imencode('.png',im[...,::-1],[cv2.IMWRITE_PNG_COMPRESSION,9])[1].tobytes())}); g['textures'].append({'source':len(g['images'])-1,'sampler':0})
    g['materials'].append({'name':'inside','pbrMetallicRoughness':{'baseColorTexture':{'index':len(g['textures'])-1},'baseColorFactor':[1,1,1,1],'metallicFactor':0,'roughnessFactor':.6}}); mat=len(g['materials'])-1
    nmap={}; order=[]
    for i,n in enumerate(j['nodes']):
        if i in drop: continue
        nmap[i]=len(g['nodes']); g['nodes'].append(dict(n)); order.append(i)
    for i in order:
        n=g['nodes'][nmap[i]]
        if 'children' in n: n['children']=[nmap[x] for x in n['children'] if x in nmap]
        if 'mesh' in n:
            m=j['meshes'][n['mesh']]; P=[]
            for p in m['primitives']:
                q=dict(p); q.update({'material':mm[p['material']]} if 'material' in p else {}); q['attributes']={k:copy(a,34962) for k,a in p['attributes'].items()}
                if i in index: q['indices']=put(index[i].astype(np.uint32).reshape(-1),5125,'SCALAR',34963)
                else: q['indices']=copy(p['indices'],34963)
                P.append(q)
            g['meshes'].append({'name':m['name'],'primitives':P}); n['mesh']=len(g['meshes'])-1
    for s in j.get('skins',[]): g['skins'].append(dict(s,joints=[nmap[x] for x in s['joints']],inverseBindMatrices=copy(s['inverseBindMatrices']),skeleton=nmap[s['skeleton']]))
    g['scenes'][0]['nodes']=[nmap[x] for x in j['scenes'][0]['nodes'] if x in nmap]
    T=np.array([j['nodes'][x]['translation'] for x in j['skins'][0]['joints']]); nm=[j['nodes'][x]['name'] for x in j['skins'][0]['joints']]; ax=[np.unique(T[:,k].round(6)) for k in range(3)]; assert len(ax[0])*len(ax[1])*len(ax[2])==len(T) and nm==['J%02d%02d%02d'%(a,b_,c_) for a in range(len(ax[0])) for b_ in range(len(ax[1])) for c_ in range(len(ax[2]))],'lattice'
    for name,v,f,n,uv,skin in new:
        at={'POSITION':put(v.astype(np.float32),5126,'VEC3',34962,True),'TEXCOORD_0':put(uv.astype(np.float32),5126,'VEC2',34962),'NORMAL':put(n.astype(np.float32),5126,'VEC3',34962)}
        if skin: J,W=skinprep.weights(v.astype(float),*ax); at['JOINTS_0']=put(J,5123,'VEC4',34962); at['WEIGHTS_0']=put(W,5126,'VEC4',34962)
        g['meshes'].append({'name':name,'primitives':[{'attributes':at,'indices':put(f.astype(np.uint32).reshape(-1),5125,'SCALAR',34963),'material':mat}]}); d={'name':name,'mesh':len(g['meshes'])-1}
        if skin: d['skin']=0
        g['nodes'].append(d); g['scenes'][0]['nodes'].append(len(g['nodes'])-1)
    if not g['skins']: del g['skins']
    while len(blob)%4: blob.append(0)
    g['buffers']=[{'byteLength':len(blob)}]; js=json.dumps(g,separators=(',',':')).encode(); js+=b' '*(-len(js)%4)
    open(out,'wb').write(struct.pack('<III',0x46546C67,2,28+len(js)+len(blob))+struct.pack('<II',len(js),0x4E4F534A)+js+struct.pack('<II',len(blob),0x004E4942)+bytes(blob))
if __name__=='__main__':
    seats={}; F=OUT+'seats.json'
    if os.path.exists(F): seats=json.load(open(F))
    for car in (list(bodies.BODY) if sys.argv[1]=='all' else sys.argv[1].split(',')):
        if ':' in car: car,e=car.split(':'); bodies.BODY[car]=bodies.CARS+bodies.OLD[car]+'_'+e+'.glb' # puck:t3 = the light body of the street
        try: seats[os.path.basename(bodies.BODY[car])[:-4]]=fit(car)[1]
        except Exception as e:
            import traceback; print('FAILED',car,repr(e)[:200]); print(traceback.format_exc()[-600:])
    json.dump(seats,open(F,'w'),indent=0)
