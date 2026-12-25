"""Split the already-approved R64 SIROCCO eight source projector islands and four original clear outer covers (front and rear).
No shape, triangle, vertex attribute, atlas, bone weight, glass, caliper or other mesh changes.
Usage: python tools/cars/split_sirocco_lamps.py approved_r63_sirocco_v3.glb out.glb
The original two projector assemblies per side already contain separate bright central optics and gray
surrounds. Source color/MR measured on original jkazulyblanco GLB by barycentric area sampling.
"""
from pathlib import Path
import hashlib,sys,struct,json,copy,collections
import numpy as np
from scipy.sparse import coo_matrix
from scipy.sparse.csgraph import connected_components
ROOT=Path(__file__).resolve().parents[2];sys.path.insert(0,str(ROOT/'tools'))
import gltf
SHA='3dded62228cc1d79f031eb69c407d136b2777d71613e2d62942c39f0599a483e'
OLD='QBFL01_f2f5ff';EMITTER='QBFL01_c4c2c2';HOUSING='QBFL02_636d6e'
# Stable exact original source geometry correspondences (matched centroid/bounds per side).
# Original archive node3 islands: housing [6,13,102,108], optic [7,15,104,109].
# Source opacity 255; roughness 46.686/255 housing,34.163/255 emitter; metallic channel near 255.
# Original node3 cover islands 3/100 are broad six-triangle panels, alpha area mean44.05037577/255.
# Prepared QBFK02 also contains 8 unrelated trim islands; their 24 triangles retain the same atlas/material.
GROUPS={OLD:{EMITTER:{'indices':[1,3,5,7],'triangles':146,'rgb':[196,194,194],'roughness':34.163/255,'original_islands':[7,15,104,109]},
             HOUSING:{'indices':[0,2,4,6],'triangles':256,'rgb':[99,109,110],'roughness':46.686/255,'original_islands':[6,13,102,108]}},
        'QBFK02_ffffff':{'QBFK02_ffffff':{'indices':[1,2,3,4,6,7,8,9],'triangles':24,'retain_material':True,'original_islands':[4,11,12,16,101,105,106,110]},
                        'QBFJ01_727a80':{'indices':[0,5],'triangles':12,'rgb':[114,122,128],'alpha':44/255,'roughness':.30,'original_islands':[3,100],'measured_rgba':[114.48433805,121.53179099,128.19815492,44.05037577]}},
        'QBRK02_ffffff':{'QBRK02_ffffff':{'indices':[1,2,3,5,6,7],'triangles':16,'retain_material':True,'original_islands':[2,9,14,103,107,111]},
                        'QBRV02_72787e':{'indices':[0,4],'triangles':20,'rgb':[114,120,126],'alpha':49/255,'roughness':.30,'original_islands':[1,97],'measured_rgba':[114.21895232,119.68401204,125.83418025,49.38140515]}}}

def sha(p):return hashlib.sha256(Path(p).read_bytes()).hexdigest()
def components(v,f):
 _,iv=np.unique(np.round(v/1e-5).astype(np.int64),axis=0,return_inverse=True);ff=iv[f];u=np.r_[ff[:,0],ff[:,1],ff[:,2]];t=np.r_[ff[:,1],ff[:,2],ff[:,0]];_,l=connected_components(coo_matrix((np.ones(len(u)),(u,t)),shape=(iv.max()+1,iv.max()+1)).tocsr(),directed=False);return l[ff[:,0]]
def pack(j,b,arr,typ,component,target,mm=False):
 while len(b)%4:b.append(0)
 offset=len(b);a=np.ascontiguousarray(arr);b.extend(a.tobytes());v=len(j['bufferViews']);j['bufferViews'].append({'buffer':0,'byteOffset':offset,'byteLength':a.nbytes,'target':target});acc={'bufferView':v,'componentType':component,'count':len(a),'type':typ}
 if mm:acc.update(min=a.min(0).tolist(),max=a.max(0).tolist())
 k=len(j['accessors']);j['accessors'].append(acc);return k
def linear(v):
 c=v/255;return c/12.92 if c<=.04045 else ((c+.055)/1.055)**2.4
def main(src,dst):
 assert sha(src)==SHA
 j,b,ps=gltf.prims(str(src));orig=copy.deepcopy(j);by={p['names'][-1]:p for p in ps};blob=bytearray(b);scene=j['scenes'][j['scene']]['nodes'];masks={};out={}
 for srcname,groups in GROUPS.items():
  p=by[srcname];assert np.array_equal(p['M'],np.eye(4));lab=components(p['v'],p['f'])
  counts=sorted(collections.Counter(lab).values());assert counts==([36,36,36,38,64,64,64,64] if srcname==OLD else [3]*8+[6]*2 if srcname=='QBFK02_ffffff' else [2]*4+[4]*2+[10]*2),counts
  old_node=orig['nodes'][p['node']];assert 'skin' in old_node;skin=old_node['skin'];taken=[]
  for i,(name,meta) in enumerate(groups.items()):
   mask=np.isin(lab,meta['indices']);f=p['f'][mask];assert len(f)==meta['triangles'];masks[name]=(p,mask);taken.append(mask)
   q=np.unique(f);remap=np.full(len(p['v']),-1);remap[q]=np.arange(len(q));attrs={}
   for n,a in p['p']['attributes'].items():
    z=gltf.acc(orig,b,a)[q];component={np.dtype('float32'):5126,np.dtype('uint16'):5123,np.dtype('uint8'):5121,np.dtype('uint32'):5125}[z.dtype];typ=orig['accessors'][a]['type'];attrs[n]=pack(j,blob,z,typ,component,34962,n=='POSITION')
    assert not orig['accessors'][a].get('normalized'),n
   ix=pack(j,blob,remap[f].astype(np.uint32).reshape(-1),'SCALAR',5125,34963)
   if meta.get('retain_material'):material=p['mat']
   else:
    material=len(j['materials']);alpha=meta.get('alpha',1.0);lens='alpha'in meta
    mat={'name':'source_clear_outer_cover' if lens else 'source_projector_optic' if name==EMITTER else 'source_projector_surround','pbrMetallicRoughness':{'baseColorFactor':[linear(v) for v in meta['rgb']]+[alpha],'metallicFactor':0.0 if lens else 1.0,'roughnessFactor':meta['roughness']},'doubleSided':True}
    if lens:mat['alphaMode']='BLEND'
    j['materials'].append(mat)
   mesh={'name':name,'primitives':[{'attributes':attrs,'indices':ix,'material':material}]}
   if i==0:
    mi=old_node['mesh'];j['meshes'][mi]=mesh;j['nodes'][p['node']]={'name':name,'mesh':mi,'skin':skin}
   else:
    mi=len(j['meshes']);j['meshes'].append(mesh);j['nodes'].append({'name':name,'mesh':mi,'skin':skin});scene.append(len(j['nodes'])-1)
   out[name]={**meta,'size':(p['v'][f].max((0,1))-p['v'][f].min((0,1))).tolist(),'skin':skin,'source_prepared_node':srcname}
  assert np.all(np.sum(taken,axis=0)==1)
 j['asset']['extras']['modifications']+='; actual original projector optic vs surrounding metal islands split, 12 front + 20 rear actual original clear outer cover faces separated from 24 front + 16 rear retained source trim faces, all vertex attributes/skin/UV exact; source RGB and measured mean alpha restored, no invented lamps'
 while len(blob)%4:blob.append(0)
 j['buffers'][0]['byteLength']=len(blob);z=json.dumps(j,separators=(',',':'),ensure_ascii=False).encode();z+=b' '*((-len(z))%4);data=struct.pack('<III',0x46546C67,2,12+8+len(z)+8+len(blob))+struct.pack('<II',len(z),0x4E4F534A)+z+struct.pack('<II',len(blob),0x004E4942)+blob
 Path(dst).parent.mkdir(parents=True,exist_ok=True);Path(dst).write_bytes(data);new,bb,pp=gltf.prims(str(dst));assert new['skins']==orig['skins'] and new['materials'][:len(orig['materials'])]==orig['materials'] and new['images']==orig['images'] and bytes(bb[:len(b)])==b
 nparts={x['names'][-1]:x for x in pp};assert len(pp)==len(ps)+3 and sum(len(x['f']) for x in pp)==sum(len(x['f']) for x in ps)
 for name,x in by.items():
  if name in GROUPS:continue
  q=nparts[name];assert np.array_equal(x['v'],q['v']) and np.array_equal(x['f'],q['f']) and x['p']==q['p']
 for name,(p,m) in masks.items():
  q=nparts[name];assert new['nodes'][q['node']]['skin']==orig['nodes'][p['node']]['skin'] and q['p']['attributes'].keys()==p['p']['attributes'].keys()
  for k,a in q['p']['attributes'].items():assert np.array_equal(gltf.acc(new,bb,a)[q['f']],gltf.acc(orig,b,p['p']['attributes'][k])[p['f'][m]]),(name,k)
  if name in ('QBFK02_ffffff','QBRK02_ffffff'):assert q['mat']==p['mat']
 result={'id':'r63_sirocco','original_source_sha256':'9430aeb90bc556220951098a7e23e464300e8cb3267f84e66ce178ebde3d6a9a','approved_brakes_sha256':SHA,'sha256':sha(dst),'old_meshes':len(ps),'new_meshes':len(pp),'triangles':sum(len(q['f']) for q in pp),'source':j['asset']['extras'],'groups':out,'all_source_triangles_vertices_normals_skin_weights_uv_exact':True,'all_original_textures_and_unrelated_primitive_attributes_exact':True,'material_change':'Two source-measured opaque projector roles and original separate front/rear transparent covers using source area-weighted average color/opacity; exact original source alpha map was flattened in R63; no claim per-pixel parity. Same prior atlas and all other materials unchanged. Linear GLB factors from measured source texel RGB; runtime native approximation uses matching RGB, source geometry preserved.'}
 Path(dst).with_suffix('.json').write_text(json.dumps(result,indent=2,ensure_ascii=False));print(json.dumps(result,indent=2))
if __name__=='__main__':main(Path(sys.argv[1]),Path(sys.argv[2]))
