"""Read exact approved source GLBs, prove the listed tune roles sample one uniform source swatch only.
Usage: PYTHONPATH=tools python tools/cars/r64_source_flat_verify.py sirocco.glb velaro.glb proof.json
No asset/mesh/UV/texture modification; 17x17 source texels around the one exact UV must be identical.
"""
import sys,hashlib,io,json
from pathlib import Path
import numpy as np
from PIL import Image
import gltf
ROLES={'rim','caliper','upholstery'}
SOURCES=[('r63_sirocco_v3',85508825399474,'0cc124a4873d38d18486d28beec7556f1e23b170eced3ff30e32768b99e03065'),
         ('r63_velaro_v3',94910244188112,'3f08b1a5fe3bb0b7db87a728a059b5683465c373e4bb50c16a57163e067737a7')]
def audit(path,identity):
 name,asset,sha=identity;assert hashlib.sha256(Path(path).read_bytes()).hexdigest()==sha,('source hash',name)
 j,b,ps=gltf.prims(path);out={};counts={r:0 for r in ROLES};atlas_hashes=set()
 for p in ps:
  n=p['names'][-1];role=n.split('_')[-1]
  if role not in ROLES:continue
  q=j['materials'][p['mat']];pr=q['pbrMetallicRoughness'];assert 'normalTexture' not in q and 'occlusionTexture' not in q and 'metallicRoughnessTexture' not in pr and 'emissiveTexture' not in q
  im=j['images'][j['textures'][pr['baseColorTexture']['index']]['source']];bv=j['bufferViews'][im['bufferView']];o=bv.get('byteOffset',0);raw=b[o:o+bv['byteLength']];atlas_hashes.add(hashlib.sha256(raw).hexdigest());img=np.asarray(Image.open(io.BytesIO(raw)).convert('RGB'));H,W=img.shape[:2]
  U=gltf.acc(j,b,p['p']['attributes']['TEXCOORD_0']);u=np.unique(U,axis=0);assert len(u)==1,(name,n,'non-flat UV',len(u));px=np.floor(u[0]*[W,H]).astype(int)
  assert all(px>=8) and px[0]+8<W and px[1]+8<H
  block=img[px[1]-8:px[1]+9,px[0]-8:px[0]+9];assert block.shape==(17,17,3);v=np.unique(block.reshape(-1,3),axis=0);assert len(v)==1,(name,n,'non-flat source map')
  rgb=v[0].tolist();counts[role]+=1;out[n]={'role':role,'triangles':len(p['f']),'unique_uv':u[0].tolist(),'atlas_pixel':px.tolist(),'uniform_radius_pixels':8,'uniform_rgb':rgb,'rgb_hex':''.join(f'{c:02x}' for c in rgb),'source_material_color_only':True,'source_roughness_factor':pr.get('roughnessFactor'),'source_metallic_factor':pr.get('metallicFactor')}
 assert counts==({'rim':4,'caliper':4,'upholstery':1} if 'sirocco' in name else {'rim':4,'caliper':4,'upholstery':2}),counts
 return {'name':name,'native_asset_id':asset,'source_sha256':sha,'atlas_sha256':sorted(atlas_hashes),'parts':out,'counts':counts}
if __name__=='__main__':
 result={'purpose':'Exact uniform source color roles only; no authored geometric/texture detail is removed. Factory keeps original map. Paid role parks same original uniform source map and replaces color only using native Color3; all other source parts and all VXR etc remain untouched.', 'sources':[audit(p,s) for p,s in zip(sys.argv[1:3],SOURCES)]}
 Path(sys.argv[3]).write_text(json.dumps(result,indent=2,ensure_ascii=False)+'\n')
 for x in result['sources']:
  print(x['name'],x['counts'],x['atlas_sha256'])
  for n,m in x['parts'].items():print('  ',n,m['rgb_hex'],m['triangles'],m['atlas_pixel'])
