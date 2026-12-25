"""Rigidly isolate actual approved source brake hardware, not generate any parts.
Two exact R63 GLBs only. Original four colored calipers separately attach to non-spinning wheel hubs.
Sirocco SC02 has 4 circular grey rotor discs + 4 narrow caliper backing islands. Existing gray backings stay
non-tinted separate shell C; discs become wheel C (original chrome metallic category), preserve original atlas.
Velaro SC02 has 4 small circular hub ring islands alongside unrelated body geometry; exactly merge rings
as separate untinted wheel C rings; preserve remaining source SKIN attributes and the original rotating wheel M rotor. Every source triangle,
normal, UV and color/material assignment stays exact; no new visible geometry, no geometry from other source.
"""
from pathlib import Path
import hashlib,sys,struct,json,os,copy,collections
import numpy as np
from scipy.sparse import coo_matrix
from scipy.sparse.csgraph import connected_components
ROOT=Path(os.environ.get('NYD_REPO_ROOT',str(Path(__file__).resolve().parents[2])))
if not (ROOT/'tools/gltf.py').exists():ROOT=Path('/tmp/r63-cars-work')
sys.path.insert(0,str(ROOT/'tools'));import gltf
SHA={'sirocco':'f7837f7de3d004d363e1eebb1fcd045b66d6b84364fbc6f4cb163c9b4a6eb651','velaro':'670f7ff1b3da90432f84cb16bf97c2351b3f2b94f9c1bf87b09f9f84a503cf39'}
CORNERS={'FL':(-1,-1,'SC01_ffffff_caliper','SC06_ffffff_caliperback'),'FR':(1,-1,'SC03_ffffff_caliper','SC07_ffffff_caliperback'),'RL':(-1,1,'SC04_ffffff_caliper','SC08_ffffff_caliperback'),'RR':(1,1,'SC05_ffffff_caliper','SC09_ffffff_caliperback')}
def sha(p):return hashlib.sha256(Path(p).read_bytes()).hexdigest()
def components(v,f):
 _,iv=np.unique(np.round(v/1e-5).astype(np.int64),axis=0,return_inverse=True);ff=iv[f];u=np.r_[ff[:,0],ff[:,1],ff[:,2]];t=np.r_[ff[:,1],ff[:,2],ff[:,0]];_,l=connected_components(coo_matrix((np.ones(len(u)),(u,t)),shape=(iv.max()+1,iv.max()+1)).tocsr(),directed=False);return l[ff[:,0]]
def pack(j,b,arr,typ,component,target,mm=False):
 while len(b)%4:b.append(0)
 offset=len(b);a=np.ascontiguousarray(arr);b.extend(a.tobytes());v=len(j['bufferViews']);j['bufferViews'].append({'buffer':0,'byteOffset':offset,'byteLength':a.nbytes,'target':target});acc={'bufferView':v,'componentType':component,'count':len(a),'type':typ}
 if mm:acc.update(min=a.min(0).tolist(),max=a.max(0).tolist())
 k=len(j['accessors']);j['accessors'].append(acc);return k
def run(kind,src,dst):
 assert sha(src)==SHA[kind],(kind,sha(src));j,b,ps=gltf.prims(str(src));orig=copy.deepcopy(j);by={p['names'][-1]:p for p in ps};red=by['SC01_ffffff_caliper'];gray=by['SC02_ffffff'];assert red['mat']==gray['mat'];blob=bytearray(b);scene=j['scenes'][j['scene']]['nodes'];names=set(n['name'] for n in j['nodes'])
 consumed=collections.defaultdict(list);outputs={};report={};hub={}
 def srcdata(p,mask=None,skin=False):
  # Return copied exact source attributes and face indices, preserving existing skin only when requested.
  assert np.allclose(p['M'],np.eye(4))
  f=p['f'] if mask is None else p['f'][mask];q=np.unique(f);remap=np.full(len(p['v']),-1);remap[q]=np.arange(len(q));attrs={}
  for n,a in p['p']['attributes'].items():
   if not skin and n in ('JOINTS_0','WEIGHTS_0'):continue
   d=gltf.acc(orig,b,a);# normalized attributes here are float weights, stored with exact original type in these kits.
   attrs[n]=d[q]
  return attrs,remap[f],p['mat']
 def add(name,p,masks,skin=False,reuse=None):
  # masks is list of (source primitive, mask), possibly a complete existing wheel assembly merged with its source ring.
  data=[srcdata(q,m,skin) for q,m in masks];mats={z[2] for z in data};assert len(mats)==1
  # Fixed source-specific ordering matches the audited release byte stream; never rely on hash-set ordering.
  keys=(['TEXCOORD_0','POSITION','NORMAL'] if kind=='sirocco' else ['JOINTS_0','POSITION','WEIGHTS_0','TEXCOORD_0','NORMAL'] if skin else ['POSITION','TEXCOORD_0','NORMAL']);assert all(set(d[0])==set(keys) for d in data)
  v={k:np.concatenate([d[0][k] for d in data]) for k in keys};f=[];offset=0
  for d in data:f.append(d[1]+offset);offset+=len(d[0]['POSITION'])
  F=np.concatenate(f);attrs={}
  for k,z in v.items():
   component={np.dtype('float32'):5126,np.dtype('uint16'):5123,np.dtype('uint8'):5121,np.dtype('uint32'):5125}[z.dtype];typ={'POSITION':'VEC3','NORMAL':'VEC3','TEXCOORD_0':'VEC2','JOINTS_0':'VEC4','WEIGHTS_0':'VEC4'}[k];attrs[k]=pack(j,blob,z,typ,component,34962,k=='POSITION')
  ix=pack(j,blob,F.astype(np.uint32).reshape(-1),'SCALAR',5125,34963);mesh={'name':name,'primitives':[{'attributes':attrs,'indices':ix,'material':next(iter(mats))}]}
  if reuse is not None:
   node=j['nodes'][reuse['node']];mi=node['mesh'];j['meshes'][mi]=mesh;j['nodes'][reuse['node']]={'name':name,'mesh':mi,**({'skin':node['skin']} if skin else {})}
  else:
   assert name not in names;j['meshes'].append(mesh);j['nodes'].append({'name':name,'mesh':len(j['meshes'])-1});scene.append(len(j['nodes'])-1);names.add(name)
  outputs[name]=(masks,skin)
  for q,m in masks:consumed[q['names'][-1]].extend(np.arange(len(q['f'])) if m is None else np.where(m)[0])
  return len(F)
 # Main caliper splits: no triangle cutting, just exact isolated quadrant assignment.
 T=red['v'][red['f']]
 for c,(sx,sz,name,back) in CORNERS.items():
  tyre=by['W'+c+'T_ffffff'];hub[c]=(tyre['v'].max(0)+tyre['v'].min(0))/2
  m=(T[:,:,0]*sx>0).all(1)&(T[:,:,2]*sz>0).all(1);lo=T[m].min((0,1));hi=T[m].max((0,1));center=(lo+hi)/2
  assert np.linalg.norm((center-hub[c])[[1,2]])<1.05 and abs(center[0]-hub[c][0])<.7
  report[c]={'caliper':name,'caliper_triangles':add(name,red,[(red,m)],reuse=red if c=='FL' else None),'source_hub':hub[c].tolist(),'bbox':[lo.tolist(),hi.tolist()]}
 # Classify original gray source connected islands, using their exact measured geometry and hub reference.
 labs=components(gray['v'],gray['f']);discs={};backs={};details=[];redcenters={c:np.mean(report[c]['bbox'],axis=0) for c in CORNERS}
 for k in np.unique(labs):
  mask=labs==k;a=gray['v'][gray['f'][mask]].reshape(-1,3);lo=a.min(0);hi=a.max(0);center=(lo+hi)/2;span=hi-lo;c=min(hub,key=lambda c:np.linalg.norm(center-hub[c]))
  # Circular thin X-plane rotor/hub ring centered on the measured source hub.
  disc=(span[0]<.16 and .75<span[1]<1.6 and .75<span[2]<1.6 and abs(span[1]-span[2])<.2 and np.linalg.norm((center-hub[c])[[1,2]])<.08 and abs(center[0]-hub[c][0])<.4)
  # Only Sirocco has gray separate backing: narrow along car X/Z, tall Y, co-located with red caliper.
  back=(kind=='sirocco' and not disc and span[0]<.2 and 1.2<span[1]<1.5 and .28<span[2]<.50 and np.linalg.norm(center-redcenters[c])<.22)
  if disc:assert c not in discs;discs[c]=mask;role='rotor_or_hub_ring'
  elif back:assert c not in backs;backs[c]=mask;role='caliper_backing'
  else:role='original_body_other'
  details.append({'name':str(k),'corner':c,'role':role,'triangles':int(mask.sum()),'center':center.tolist(),'span':span.tolist()})
 assert len(discs)==4 and (len(backs)==4 if kind=='sirocco' else len(backs)==0),(kind,len(discs),len(backs))
 if kind=='sirocco':
  assert all(q['role']!='original_body_other' for q in details)
  for c,(_,_,_,name) in CORNERS.items():
   # Source backing retains its gray atlas + original C material; suffix does not participate in Works tint.
   report[c]['backing']=name;report[c]['backing_triangles']=add(name,gray,[(gray,backs[c])],reuse=gray if c=='FL' else None)
   rotor='W'+c+'C_ffffff_rotor';report[c]['rotor']=rotor;report[c]['rotor_triangles']=add(rotor,gray,[(gray,discs[c])]);
 else:
  # Four source circular rings follow the original rotor, keeping their original C sheen/material distinct.
  for c in CORNERS:
   name='W'+c+'C_ffffff_hubring';report[c]['rotor']=by['W'+c+'M_ffffff']['names'][-1];report[c]['hubring']=name;report[c]['source_ring_triangles']=add(name,gray,[(gray,discs[c])])
  rest=~np.logical_or.reduce(list(discs.values()));assert rest.sum()==len(gray['f'])-320
  add(gray['names'][-1],gray,[(gray,rest)],skin=True,reuse=gray)
 for name,ids in consumed.items():assert sorted(ids)==list(range(len(by[name]['f']))),f'{name} lost or duplicated source faces'
 j['asset']['extras']['modifications']+='; source brake triangles regrouped as rigid red calipers and source gray backing on non-spinning wheel uprights, circular metallic rotor/hub rings on actual rotating wheel hubs; original unrelated skin/atlas unchanged'
 while len(blob)%4:blob.append(0)
 j['buffers'][0]['byteLength']=len(blob);z=json.dumps(j,separators=(',',':'),ensure_ascii=False).encode();z+=b' '*((-len(z))%4);data=struct.pack('<III',0x46546C67,2,12+8+len(z)+8+len(blob))+struct.pack('<II',len(z),0x4E4F534A)+z+struct.pack('<II',len(blob),0x004E4942)+blob
 Path(dst).parent.mkdir(parents=True,exist_ok=True);Path(dst).write_bytes(data);new,bb,pp=gltf.prims(str(dst));assert new['skins']==orig['skins'] and new['materials']==orig['materials'] and new['images']==orig['images'];assert bytes(bb[:len(b)])==b
 nparts={p['names'][-1]:p for p in pp};assert sum(len(p['f']) for p in pp)==sum(len(p['f']) for p in ps)
 for name,p in by.items():
  if name in consumed:continue
  q=nparts[name];assert np.array_equal(p['v'],q['v']) and np.array_equal(p['f'],q['f']) and p['p']==q['p']
 for name,(masks,skin) in outputs.items():
  q=nparts[name];Q=q['f'];attributes=q['p']['attributes'];assert ('skin'in new['nodes'][q['node']])==skin
  assert ('JOINTS_0'in attributes)==skin
  for k in attributes:
   actual=gltf.acc(new,bb,attributes[k])[Q];wanted=[]
   for p,m in masks:
    f=p['f'] if m is None else p['f'][m];wanted.append(gltf.acc(orig,b,p['p']['attributes'][k])[f])
   assert np.array_equal(actual,np.concatenate(wanted)),(name,k)
 m={'id':'r63_'+kind,'source_sha256':SHA[kind],'sha256':sha(dst),'old_meshes':len(ps),'new_meshes':len(pp),'triangles':sum(len(p['f']) for p in pp),'calipers':report,'gray_source_connected_islands':details,'same_textures':True,'same_unaltered_car_meshes':True,'all_source_triangles_normals_uv_preserved_exactly':True,'unrelated_body_source_weights_preserved':True}
 Path(dst).with_suffix('.json').write_text(json.dumps(m,indent=2));print(json.dumps({k:v for k,v in m.items() if k!='gray_source_connected_islands'},indent=2))
if __name__=='__main__':run(sys.argv[1],Path(sys.argv[2]),Path(sys.argv[3]))
