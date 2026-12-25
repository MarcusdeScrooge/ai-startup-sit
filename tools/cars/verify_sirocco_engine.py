"""Verify exact R65 standalone source kit before upload; optional rebuild separately.
Usage: PYTHONPATH=tools python tools/cars/verify_sirocco_engine.py prepared.glb source.json
"""
import gzip,hashlib,io,json,sys
from pathlib import Path
import numpy as np
from PIL import Image
import gltf

def verify(fp,rp):
 p=Path(fp);r=json.loads(Path(rp).read_text());g,b,ps=gltf.prims(str(p))
 assert hashlib.sha256(p.read_bytes()).hexdigest()==r['sha256']=='2df5c4ea6c883ff072dd07d651ab7f52a251e7b486217c95a72f8ed2646f1705'
 assert r['source_sha256']=='9430aeb90bc556220951098a7e23e464300e8cb3267f84e66ce178ebde3d6a9a'
 assert g['asset']['extras']['author']==r['source']['author'] and g['asset']['extras']['license']==r['source']['license']
 assert len(g['images'])==1 and all(m.get('alphaMode')=='OPAQUE' and m.get('doubleSided') for m in g['materials'])
 im=g['images'][0];bv=g['bufferViews'][im['bufferView']];o=bv.get('byteOffset',0);tex=Image.open(io.BytesIO(b[o:o+bv['byteLength']]));assert tex.mode=='RGB' and tex.size==(256,256)
 pixels=np.asarray(tex);assert len(np.unique(pixels.reshape(-1,3),axis=0))<=20
 assert len(g['skins'])==1 and len(g['skins'][0]['joints'])==240
 assert len(ps)==9 and len(set(p['names'][-1] for p in ps))==9
 record={v['name']:v for v in r['parts']};N=0
 for q in ps:
  name=q['names'][-1];a=q['p']['attributes'];v=q['v'];f=q['f'];
  if name=='REF':assert np.allclose(np.ptp(v,axis=0),.2,atol=1e-6) and len(f)==8;continue
  e=record[name];assert len(f)==e['triangles'] and len(f)<8800
  assert np.max(np.abs(v.min(0)-e['lo']))<.00002 and np.max(np.abs(v.max(0)-e['hi']))<.00002
  # Engine remains behind seats; it cannot take the front collision zone/bonnet or extend outside donor.
  assert v[:,2].min()>2 and v[:,2].max()<7 and v[:,1].min()>2 and v[:,1].max()<3.8 and abs(v[:,0]).max()<1.7
  joints=gltf.acc(g,b,a['JOINTS_0']);w=gltf.acc(g,b,a['WEIGHTS_0']);assert np.all(joints>=0) and np.all(joints<240) and np.all(w>=0) and np.allclose(w.sum(1),1,atol=2e-6)
  uv=gltf.acc(g,b,a['TEXCOORD_0']);assert uv.min()>=0 and uv.max()<=1
  c=pixels[(uv[:,1]*256).astype(int),(uv[:,0]*256).astype(int)];colors={tuple(int(hx[i:i+2],16) for i in (0,2,4)) for hx in [v['palette'] for v in e['islands']]};assert set(map(tuple,np.unique(c,axis=0))).issubset(colors)
  assert np.all(np.isfinite(v)) and np.all(np.isfinite(gltf.acc(g,b,a['NORMAL'])))
  N+=len(f)
  print(name,len(f),'source role swatches',len(np.unique(c,axis=0)),'rear z',round(v[:,2].min(),3),round(v[:,2].max(),3))
 assert N==12614==r['triangle_count'];print('SIROCCO ENGINE VERIFIED exact asset:',N,'triangles, 8 source assemblies, opaque RGB atlas, valid 240 lattice joints, rear bounds, exact hash',r['sha256'])
if __name__=='__main__':verify(*sys.argv[1:])
