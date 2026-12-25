"""Static offline validation only. Run after prepare_marine; does not claim Roblox import."""
import hashlib,json,os,struct,sys
from pathlib import Path
import numpy as np
REPO=Path(os.environ.get('NYD_REPO_ROOT',str(Path(__file__).resolve().parents[2])))
if not (REPO/'tools/gltf.py').exists():REPO=Path('/tmp/r63-cars-work')
sys.path.insert(0,str(REPO/'tools'));import gltf
out=Path(sys.argv[1]) if len(sys.argv)>1 else Path(__file__).resolve().parent
meta=json.loads((out/'marine_meta.json').read_text())
assert len(meta['articulated_links'])==30 and meta['source']['license'].startswith('CC-BY-4.0')
assert len(meta['aperture_sample_x'])>=20 and len(meta['aperture_sample_z'])>=20
assert .8<meta['aperture_x']<1.4 and .8<meta['aperture_z']<1.4
for kind,file in [('macro','fashion_watch_marine.glb'),('world','fashion_watch_marine_world.glb')]:
 p=out/file;j,b,ps=gltf.prims(str(p));r=meta[kind]
 assert hashlib.sha256(p.read_bytes()).hexdigest()==r['sha256']
 assert j['asset']['extras']['author']==meta['source']['author']
 assert j['asset']['extras']['source']==meta['source']['source']
 assert j['asset']['extras']['license']==meta['source']['license']
 assert len(ps)==8 and len(j['meshes'])==8
 assert len(j['images'])==1 and len(j['textures'])==1
 assert all(np.isfinite(q['v']).all() and q['f'].min()>=0 and q['f'].max()<len(q['v']) for q in ps)
 assert all(len(q['f'])<9000 for q in ps)
 assert sum(len(q['f']) for q in ps if q['names'][-1]!='REF')==r['triangles']
 ref=[q for q in ps if q['names'][-1]=='REF'];assert len(ref)==1 and ref[0]['mesh']=='REF' and np.allclose(np.ptp(ref[0]['v'],axis=0),.2)
 names={q['names'][-1]:q for q in ps};assert set(r['meshparts'])==set(names)-{'REF'}
 glass=names['W_glass_01_d4f1ff'];g=j['materials'][glass['mat']];assert g['alphaMode']=='BLEND' and g['pbrMetallicRoughness']['baseColorFactor'][3]<.1
 # Face must point -Z, original watch crystal sits below wrist aperture in normalized glTF.
 assert glass['v'][:,2].max()<-.45
 assert j['materials'][names['W_dial_06_dial']['mat']]['pbrMetallicRoughness'].get('baseColorTexture')
 assert sum(len(q['f']) for q in ps if q['names'][-1].startswith('W_metal'))>4000
 print(kind,r['triangles'],'triangles, REF .2, 7 genuine parts, real textured dial, closed-pose geometry axis and crystal, exact SHA PASS')
