"""Offline original-source door hinge clearance diagnostic, not a game animation.
Usage: blender -b -P tools/cars/r64_vxr_door_verify.py -- prepared
The best restrained test trajectory still contacts the clamshell around its hinge.
Do not enable it: native VXR runtime keeps genuine door meshes closed until detachment.
"""
import collections, json, sys
from pathlib import Path
import numpy as np
from mathutils.bvhtree import BVHTree
ROOT=Path(__file__).resolve().parents[2]
sys.path.insert(0,str(ROOT/'tools'))
import gltf
base=Path(sys.argv[sys.argv.index('--')+1]);meta=json.loads((base/'r64_vxr_meta.json').read_text())
j,b,ps=gltf.prims(str(base/'r64_vxr_v3.glb'))
def group(pred):
 return np.concatenate([p['v'][p['f']] for p in ps if pred(p['names'][-1])]),[p['names'][-1] for p in ps if pred(p['names'][-1]) for _ in p['f']]
def tree(t):
 v=[tuple(q) for q in t.reshape(-1,3)];f=[(i,i+1,i+2) for i in range(0,len(v),3)]
 return BVHTree.FromPolygons(v,f,all_triangles=True,epsilon=1e-5)
def rot(rx,ry):
 cx,sx=np.cos(rx),np.sin(rx);cy,sy=np.cos(ry),np.sin(ry)
 return np.array([[1,0,0],[0,cx,-sx],[0,sx,cx]])@np.array([[cy,0,sy],[0,1,0],[-sy,0,cy]])
fixed,fn=group(lambda n:n.startswith(('SP','QHDP','QBFP','QBRP','SK','QBFK','QBRK','SG')));B=tree(fixed)
for side in ('L','R'):
 h=meta['doors'][side];p0=np.array([h['x'],h['y'],h['z']]);sgn=-1 if side=='L' else 1
 d,dn=group(lambda n:n.startswith('O'+side));closed=len(tree(d).overlap(B));contacts=collections.Counter();n=far=peak=ex=0
 for a in np.linspace(.001,1.05,210):
  sl=min(.22,a*3.1)*(1-.35*max((a-.34)/.71,0))
  q=(d-p0)@rot(-a*.85,sgn*a*.6).T+p0+np.array([sgn*sl,.05*np.sin(a),-.45*np.sin(a)])
  pairs=tree(q).overlap(B);n+=len(pairs);peak=max(peak,len(pairs));contacts.update((dn[i],fn[k]) for i,k in pairs)
  if pairs:
   far+=sum(np.linalg.norm(q[i].mean(0)-p0)>1 for i,k in pairs)
   ex+=sum(dn[i].startswith(('O'+side+'P','O'+side+'G')) for i,k in pairs)
 print(side,'closed original contacts',closed,'210 poses triangle contacts',n,'peak',peak,'far (>1 stud near-hinge radius)',far,'exterior',ex, 'pair groups',contacts)
 assert n>0 and ex>0,'Reassess the documented trajectory if source data changes; the current exact SHA still clips near the hinge.'
print('Intentionally rejected trajectory: no invented articulated hinge; actual source detachment available.')
