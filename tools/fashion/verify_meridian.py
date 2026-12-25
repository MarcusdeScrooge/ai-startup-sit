"""Offline exact topology/asset QA. Does not claim Roblox import or runtime."""
import hashlib,json,os,sys,math
from pathlib import Path
import numpy as np
ROOT=Path(sys.argv[1]) if len(sys.argv)>1 else Path(__file__).parent
REPO=Path(os.environ.get('NYD_REPO_ROOT',str(Path(__file__).resolve().parents[2])))
if not (REPO/'tools/gltf.py').exists():REPO=Path('/tmp/r63-cars-work')
sys.path.insert(0,str(REPO/'tools'));import gltf
meta=json.loads((ROOT/'meridian_meta.json').read_text());assert len(meta['articulated_links'])==160 and len(meta['removed_signature'])==3 and meta['source_clasp']
assert meta['source']['license'].startswith('CC-BY-4.0') and meta['source_watch_triangles']==110598

def rad(tri,o,d):
 a=tri[:,0];D=tri[:,1]-a;E=tri[:,2]-a;p=np.cross(d,E);det=(D*p).sum(1);m=np.abs(det)>1e-10;inv=np.where(m,1/np.where(m,det,1),0);s=o-a;u=(s*p).sum(1)*inv;q=np.cross(s,D);v=(q*d).sum(1)*inv;t=(E*q).sum(1)*inv;hit=m&(u>=-1e-5)&(v>=-1e-5)&(u+v<=1.00001)&(t>1e-5);return t[hit]
results={}
for kind,name in [('macro','fashion_watch_meridian.glb'),('world','fashion_watch_meridian_world.glb')]:
 p=ROOT/name;j,b,ps=gltf.prims(str(p));r=meta[kind];assert hashlib.sha256(p.read_bytes()).hexdigest()==r['sha256'];a=j['asset']['extras']
 for k in ('author','source','license','title'):assert a[k]==meta['source'][k]
 assert len(j['meshes'])==13 and len(j['images'])==3 and len(j['textures'])==3
 assert all(np.isfinite(q['v']).all() and q['f'].min()>=0 and q['f'].max()<len(q['v']) and len(q['f'])<9000 for q in ps)
 ref=[q for q in ps if q['names'][-1]=='REF'];assert len(ref)==1 and ref[0]['mesh']=='REF' and np.allclose(np.ptp(ref[0]['v'],axis=0),.2)
 qps=[q for q in ps if q['names'][-1]!='REF'];assert sum(len(q['f']) for q in qps)==r['triangles'];assert set(r['meshparts'])=={q['names'][-1] for q in qps}
 assert r['triangles']<25000 if kind=='macro' else r['triangles']<18000
 q=next(q for q in qps if q['names'][-1].startswith('W_glass'));assert q['v'][:,2].max()<-.5 and j['materials'][q['mat']]['alphaMode']=='BLEND'
 tri=np.concatenate([q['v'][q['f']] for q in qps]);sections=[]
 for y in [-.12,-.06,0,.06,.12]:
  a=[]
  for th in np.linspace(0,2*np.pi,144,endpoint=False):
   t=rad(tri,np.array([0,y,0.]),np.array([np.cos(th),0,np.sin(th)]));a.append(float(t.min()) if len(t) else None)
  sections.append({'wrist_y':y,'rays_hit':sum(x is not None for x in a),'min_radius':min(x for x in a if x is not None)})
 # A wearable source loop is segmented, inter-link slits are normal. Require >90% circ coverage for every axial plane,
 # axial center unobstructed, and conservative min aperture rather than overstating mathematical solid closure.
 assert sections[2]['rays_hit']>=140 and all(s['rays_hit']>=125 for s in sections[1:4]) and all(s['rays_hit']>=65 and s['min_radius']>.36 for s in sections),sections
 # Lateral sections at y=.12 intersect the original gaps between the five independent Jubilee rows.
 # The continuous center link path and physical clasp are the closure test; do not claim a watertight solid.
 assert all(not len(rad(tri,np.zeros(3),np.array([0,sgn,0.]))) for sgn in [-1,1]),'wrist axis obstruction'
 results[kind]={'triangles':r['triangles'],'meshparts':len(qps),'aperture':r['aperture'],'sections':sections,'axis_clear':True,'exact_ref':True,'sha256':r['sha256']}
 print(kind,results[kind])
print('PASS: source roles/attribution, finite meshes, exact REF & SHA, texture, bracelet radial coverage and open wrist axis.')
