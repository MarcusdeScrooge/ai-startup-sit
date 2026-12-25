"""Read exact approved source mesh triangles and palette; no asset writes or exports.
Usage: python tools/visual/source_metal_measure.py r63_sirocco_v3.glb r63_velaro_v3.glb
"""
import io,hashlib,sys
from pathlib import Path
import numpy as np
from PIL import Image
sys.path.insert(0,str(Path(__file__).resolve().parents[1]))
import gltf
expected={'sirocco':{'QBRC01_ffffff':{(38,38,38):280,(245,247,246):76}},
          'velaro':{'SC02_ffffff':{(36,36,36):567,(117,119,117):8,(192,192,192):123},'OLC01_ffffff':{(36,36,36):46},'ORC01_ffffff':{(36,36,36):46}}}
for f in sys.argv[1:]:
 kind='sirocco' if 'sirocco' in Path(f).stem else 'velaro';j,b,ps=gltf.prims(f)
 im=j['images'][0];bv=j['bufferViews'][im['bufferView']];o=bv.get('byteOffset',0);img=np.array(Image.open(io.BytesIO(b[o:o+bv['byteLength']])).convert('RGB'));H,W=img.shape[:2]
 print(kind,hashlib.sha256(Path(f).read_bytes()).hexdigest());found={};backings=[]
 for p in ps:
  n=p['names'][-1]
  if n.endswith('_caliperback'):backings.append(n)
  if n not in expected[kind]:continue
  uv=gltf.acc(j,b,p['p']['attributes']['TEXCOORD_0'])[p['f']].mean(1);pixels=img[(uv[:,1]*H).astype(int)%H,(uv[:,0]*W).astype(int)%W];colors,counts=np.unique(pixels,axis=0,return_counts=True);found[n]={tuple(c):int(k) for c,k in zip(colors,counts)};print(n,found[n])
 assert found==expected[kind],(found,expected[kind]);print('excluded fixed backing meshes',backings)
 if kind=='sirocco':assert len(backings)==4
