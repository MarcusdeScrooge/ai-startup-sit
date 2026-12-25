"""Regroup genuine original separated inner panel faces in the exact approved Velaro R64 asset.
No geometry, materials, UVs, colors, normals, joints/weights, image data changed.
Usage: PYTHONPATH=tools python tools/cars/r65_velaro_panel_regroup.py approved_velaro.glb candidate.glb [mapping.json]
The mapping is the checked-in source QEM provenance proof (source exporter capture + exact face positions).
"""
from pathlib import Path
import copy,hashlib,struct,json,sys
import numpy as np
try:import gltf
except ImportError:
 sys.path.insert(0,str(Path(__file__).resolve().parents[2]/'tools'));import gltf
SHA='abb29d86b80eea92d1d9f466a09a7cc790ab9b3b95561656b66d1e0709509759'
OLD='SX01_ffffff'
# Source fer_458s23 node69, material0: 356 donor triangles, current deterministic QEM retained 50.
# Exact current old face indexes 1271..1320. X is retained to keep atlas reflection and material role.
BASE={'QHDX01_ffffff':list(range(1271,1321))}
def sha(p):return hashlib.sha256(Path(p).read_bytes()).hexdigest()
def pack(j,b,arr,typ,component,target,mm=False):
 while len(b)%4:b.append(0)
 offset=len(b);a=np.ascontiguousarray(arr);b.extend(a.tobytes());v=len(j['bufferViews']);j['bufferViews'].append({'buffer':0,'byteOffset':offset,'byteLength':a.nbytes,'target':target});acc={'bufferView':v,'componentType':component,'count':len(a),'type':typ}
 if mm:acc.update(min=a.min(0).tolist(),max=a.max(0).tolist())
 k=len(j['accessors']);j['accessors'].append(acc);return k
def main(src,dst,mapping=None):
 assert sha(src)==SHA
 j,b,ps=gltf.prims(str(src));orig=copy.deepcopy(j);by={p['names'][-1]:p for p in ps};blob=bytearray(b);scene=j['scenes'][j['scene']]['nodes'];p=by[OLD]
 assert np.array_equal(p['M'],np.eye(4)) and len(p['f'])==1636 and 'skin' in j['nodes'][p['node']]
 groups=copy.deepcopy(BASE)
 if mapping:
  mapped=json.loads(Path(mapping).read_text());assert mapped.get('prepared_sha256')==SHA
  for new,items in mapped['groups'].items():
   assert all(x[0]==OLD for x in items)
   ids=[x[1] for x in items];assert len(ids)==len(set(ids))
   if new=='QHDX01_ffffff':assert ids==groups[new]
   else:groups[new]=ids
 taken=np.concatenate([np.array(f,dtype=int) for f in groups.values()]);assert len(taken)==len(np.unique(taken)) and taken.min()>=0 and taken.max()<len(p['f'])
 remainder=np.setdiff1d(np.arange(len(p['f'])),taken)
 order={OLD:remainder,**groups}; old_node=orig['nodes'][p['node']];skin=old_node['skin'];output={}
 for i,(name,indices) in enumerate(order.items()):
  f=p['f'][indices];q=np.unique(f);remap=np.full(len(p['v']),-1);remap[q]=np.arange(len(q));attrs={}
  for n,a in p['p']['attributes'].items():
   arr=gltf.acc(orig,b,a)[q];assert not orig['accessors'][a].get('normalized'),n
   attrs[n]=pack(j,blob,arr,orig['accessors'][a]['type'],orig['accessors'][a]['componentType'],34962,n=='POSITION')
  ix=pack(j,blob,remap[f].astype(np.uint32).reshape(-1),'SCALAR',5125,34963)
  mesh={'name':name,'primitives':[{'attributes':attrs,'indices':ix,'material':p['mat']}]}
  if i==0:
   mi=old_node['mesh'];j['meshes'][mi]=mesh;j['nodes'][p['node']]={'name':name,'mesh':mi,'skin':skin}
  else:
   mi=len(j['meshes']);j['meshes'].append(mesh);j['nodes'].append({'name':name,'mesh':mi,'skin':skin});scene.append(len(j['nodes'])-1)
  output[name]={'triangle_count':len(f),'old_face_indices':list(map(int,indices)),'bounds':[p['v'][f].min((0,1)).tolist(),p['v'][f].max((0,1)).tolist()]}
 j['asset']['extras']['modifications']+='; R65 actual existing source underside faces reclassified from fixed SX into original matching movable body panels, all original triangle/vertex attributes and atlas preserved; no new model geometry'
 while len(blob)%4:blob.append(0)
 j['buffers'][0]['byteLength']=len(blob);z=json.dumps(j,separators=(',',':'),ensure_ascii=False).encode();z+=b' '*((-len(z))%4);data=struct.pack('<III',0x46546C67,2,12+8+len(z)+8+len(blob))+struct.pack('<II',len(z),0x4E4F534A)+z+struct.pack('<II',len(blob),0x004E4942)+blob
 dst=Path(dst);dst.parent.mkdir(parents=True,exist_ok=True);dst.write_bytes(data);new,bb,pp=gltf.prims(str(dst));assert new['skins']==orig['skins'] and new['materials']==orig['materials'] and new['images']==orig['images'] and bytes(bb[:len(b)])==b
 nparts={x['names'][-1]:x for x in pp};assert len(pp)==len(ps)+len(groups) and sum(len(x['f']) for x in pp)==sum(len(x['f']) for x in ps)
 for name,x in by.items():
  if name==OLD:continue
  q=nparts[name];assert np.array_equal(x['v'],q['v']) and np.array_equal(x['f'],q['f']) and x['p']==q['p']
 for name,ids in order.items():
  q=nparts[name];assert new['nodes'][q['node']]['skin']==orig['nodes'][p['node']]['skin'] and q['p']['attributes'].keys()==p['p']['attributes'].keys() and q['mat']==p['mat']
  for k,a in q['p']['attributes'].items():assert np.array_equal(gltf.acc(new,bb,a)[q['f']],gltf.acc(orig,b,p['p']['attributes'][k])[p['f'][ids]]),(name,k)
 result={'id':'r63_velaro','approved_sha256':SHA,'sha256':sha(dst),'old_meshes':len(ps),'new_meshes':len(pp),'triangles_including_REF':sum(len(q['f']) for q in pp),'source':j['asset']['extras'],'groups':output,'all_source_triangles_vertices_normals_skin_weights_uv_exact':True,'all_original_textures_and_unrelated_primitive_attributes_exact':True,'material_change':False,'new_geometry':False}
 dst.with_suffix('.json').write_text(json.dumps(result,indent=2));print(json.dumps({k:v if k!='groups' else {n:q['triangle_count'] for n,q in v.items()} for k,v in result.items()},indent=2))
if __name__=='__main__':main(*sys.argv[1:])
