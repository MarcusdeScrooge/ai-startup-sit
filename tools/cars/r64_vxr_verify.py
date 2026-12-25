"""Independent exact source triangle/normal/UV/tangent proof. No new car triangles.
Usage: python tools/cars/r64_vxr_verify.py source.glb prepared-output
"""
import collections,hashlib,io,json,sys
from pathlib import Path
import numpy as np
from PIL import Image
from scipy.sparse import coo_matrix
from scipy.sparse.csgraph import connected_components
ROOT=Path(__file__).resolve().parents[2];sys.path.insert(0,str(ROOT/'tools'))
import gltf
src=Path(sys.argv[1]);out=Path(sys.argv[2]);meta=json.loads((out/'r64_vxr_meta.json').read_text());dst=out/'r64_vxr_v3.glb'
assert hashlib.sha256(src.read_bytes()).hexdigest()==meta['source_sha256']
assert hashlib.sha256(dst.read_bytes()).hexdigest()==meta['sha256']
j,b,ps=gltf.prims(str(src));q,z,qs=gltf.prims(str(dst))
assert q['asset']['extras']['author']==j['asset']['extras']['author'] and q['asset']['extras']['license']==j['asset']['extras']['license']
assert len(q['skins'])==1 and len(q['skins'][0]['joints'])==240
R=np.diag([-1.,1.,-1.]);allv=np.concatenate([p['v'] for p in ps]);scale=4.5*3.571428571/np.ptp(allv[:,2])
def components(p):
 v=p['v'];f=p['f'];w,iv=np.unique(np.round(v/1e-5).astype(np.int64),axis=0,return_inverse=True)
 ff=iv.reshape(-1)[f];u=np.r_[ff[:,0],ff[:,1],ff[:,2]];t=np.r_[ff[:,1],ff[:,2],ff[:,0]]
 g=coo_matrix((np.ones(len(u)),(u,t)),shape=(len(w),len(w))).tocsr()
 _,lab=connected_components(g,directed=False);return lab[ff[:,0]]
def unit(x):return x/(np.linalg.norm(x,axis=-1,keepdims=True)+1e-20)
w=[]
for p in ps:
 if p['node']==2:
  lab=components(p)
  for n in (2,6,31,32):
   v=p['v'][p['f'][lab==n]].reshape(-1,3);w.append((v.min(0)+v.max(0))/2)
cen=np.mean(w,axis=0)@R.T;shift=np.array([-cen[0]*scale,-allv[:,1].min()*scale,-cen[2]*scale])
# Position-only keys are exact float32 source-transformed vertices. Attributes are tested independently
# after matching original triangles, so loss or replacement of any original surface fails.
def canonical(P,N,U,T=None):
 order=np.lexsort((P[:,2],P[:,1],P[:,0]));P=P[order];N=N[order];U=U[order]
 if T is not None:T=T[order]
 return P.astype(np.float32).tobytes(),N,U,T
db=collections.defaultdict(list);bad=[];source_total=0
for p in ps:
 v=p['v'];f=p['f'];a=p['p']['attributes'];P=((v@R.T)*scale+shift).astype(np.float32)
 N=unit(gltf.acc(j,b,a['NORMAL']).astype(float)@np.linalg.inv(p['M'][:3,:3])@R.T).astype(np.float32)
 U=gltf.acc(j,b,a['TEXCOORD_0']).astype(float);U-=np.floor(U.min(0)+1e-7)
 Ta=gltf.acc(j,b,a['TANGENT']).astype(float) if 'TANGENT' in a else None
 T=np.c_[unit(Ta[:,:3]@p['M'][:3,:3].T@R.T),Ta[:,3]*np.sign(np.linalg.det(p['M'][:3,:3]))].astype(np.float32) if Ta is not None else None
 lab=components(p)
 for i,face in enumerate(f):
  source_total+=1; badge=False
  if p['node']==2:
   c=U[face].mean(0)*1024
   inmask=any(x0<=c[0]<=x1 and y0<=c[1]<=y1 for x0,y0,x1,y1 in [(354,188,481,343),(483,188,610,343),(354,345,481,501),(483,345,610,501),(343,500,473,646),(786,405,913,549)])
   # Independent UV check of the actual small connected source shield ornaments, not arbitrary decor.
   if int(lab[i]) in (0,4,23,24,25,26,27,28,29,30,50,52):
    assert inmask and np.sum(lab==lab[i])==56
    badge=True
  if badge:bad.append((p['node'],int(lab[i]),i));continue
  key,n,u,t=canonical(P[face],N[face],U[face],None if T is None else T[face])
  db[key].append((n,u,t,int(p['node']),i))
assert source_total==42879 and len(bad)==672
matched=0;normal_max=uv_max=tangent_max=0.;meshes={};refs=0
for p in qs:
 n=p['names'][-1];a=p['p']['attributes'];v=p['v'].astype(np.float32);f=p['f']
 if n=='REF':
  refs+=1;assert q['meshes'][q['nodes'][p['node']]['mesh']]['name']=='REF' and np.allclose(np.ptp(v,axis=0),.2)
  continue
 assert n not in meshes and len(f)==meta['meshes'][n] and len(f)<=8800
 meshes[n]=len(f)
 assert np.isfinite(v).all() and f.min()>=0 and f.max()<len(v)
 N=gltf.acc(q,z,a['NORMAL']).astype(np.float32);U=gltf.acc(q,z,a['TEXCOORD_0']).astype(float)
 page=q['materials'][p['mat']]['name']
 if page in ('hardware_atlas','hardware_alpha'):
  tile=np.floor(U*2).astype(int);assert len(np.unique(tile,axis=0))==1
  offs=np.array([2,2])+tile[0]*512
  U=(U-offs/1024)/(508/1024)
 elif page=='caliper_atlas':U=(U*np.array([144,440])+np.array([880,0]))/1024
 T=gltf.acc(q,z,a['TANGENT']).astype(np.float32) if 'TANGENT' in a else None
 if page in ('body_livery','cabin_atlas'):assert T is not None
 if 'JOINTS_0' in a:
  wgt=gltf.acc(q,z,a['WEIGHTS_0']);joint=gltf.acc(q,z,a['JOINTS_0'])
  assert np.allclose(wgt.sum(1),1,atol=1e-5) and wgt.min()>=0 and joint.max()<240
  assert n.startswith(('S','Q')) and not n.endswith(('_caliper','_caliperback'))
 else:assert not n.startswith(('S','Q')) or n.endswith(('_caliper','_caliperback'))
 for face in f:
  key,nn,uu,tt=canonical(v[face],N[face],U[face],None if T is None else T[face])
  vals=db.get(key,[])
  found=-1
  for i,(sn,su,st,node,tri) in enumerate(vals):
   dn=float(np.max(abs(nn-sn)));du=float(np.max(abs(uu-su)))
   dt=0. if tt is None else float(np.max(abs(tt-st))) if st is not None else float('inf')
   if dn<=1e-6 and du<=1e-6 and dt<=1e-6:
    found=i;normal_max=max(normal_max,dn);uv_max=max(uv_max,du);tangent_max=max(tangent_max,dt);break
  assert found>=0,('not original triangle/attributes',n,key[:12],len(vals))
  vals.pop(found);matched+=1
assert all(not x for x in db.values()) and refs==1 and matched==42207 and meshes==meta['meshes']
assert len(meshes)==52 and sum(meshes.values())<=50000
for c in ('FL','FR','RL','RR'):
 assert any(n.startswith('W'+c+'T_') for n in meshes)
 assert any(n.startswith('W'+c+'M_') and n.endswith('_rim') for n in meshes)
 assert any(n.startswith('W'+c+'C_') and n.endswith('_rotor') for n in meshes)
assert sum(n.endswith('_caliper') for n in meshes)==4 and sum(n.endswith('_caliperback') for n in meshes)==4
assert {v for n,v in meshes.items() if n.endswith('_caliper')}=={616} and {v for n,v in meshes.items() if n.endswith('_caliperback')}=={284}
assert all(any(n.startswith(k) for n in meshes) for k in ('SP','QHD','QBF','QBR','OLP','ORP','OLG','ORG','HI','SI'))
assert not any(n.startswith('QTK') for n in meshes), 'do not invent unsupported rear luggage panel'
for c in ('QBFJ','QBRV','QBFL','QBRR'):
 p=next(p for p in qs if p['names'][-1].startswith(c));m=q['materials'][p['mat']]
 if c=='QBFJ':assert m['alphaMode']=='BLEND' and m['pbrMetallicRoughness']['baseColorFactor']==[0,0,0,86/255]
 if c=='QBRV':assert m['alphaMode']=='BLEND' and m['pbrMetallicRoughness']['baseColorFactor']==[1,0,0,247.4/255]
 if c in ('QBFL','QBRR'):assert m['emissiveFactor']==[175/255,244/255,1] and m['pbrMetallicRoughness']['baseColorFactor']==[0,0,0,1]
imgs={}
for i,im in enumerate(q['images']):
 bv=q['bufferViews'][im['bufferView']];o=bv.get('byteOffset',0);img=Image.open(io.BytesIO(z[o:o+bv['byteLength']]));imgs[im['name']]=np.array(img)
 assert img.width<=1024 and img.height<=1024
 assert np.array_equal(np.array(img),np.array(Image.open(out/(im['name']+'.png')).convert(img.mode)))
assert len(imgs)==10
assert imgs['hardware_color'].shape[2]==4 and np.all(imgs['hardware_color'][:512,:,3]==255)
# Original visible alpha of the 182 thin inserts is preserved in the same affine tile.
source_alpha=j['images'][10];bv=j['bufferViews'][source_alpha['bufferView']];o=bv.get('byteOffset',0);raw=Image.open(io.BytesIO(b[o:o+bv['byteLength']])).convert('RGBA')
A=np.asarray(raw.resize((508,508),Image.Resampling.LANCZOS))[:,:,3];assert np.array_equal(imgs['hardware_color'][512:1024,:512,3],np.pad(A,((2,2),(2,2)),mode='edge'))
assert sum(len(p['f']) for p in qs if q['materials'][p['mat']]['name']=='hardware_alpha')==182
def source_image(i):
 im=j['images'][i];bv=j['bufferViews'][im['bufferView']];o=bv.get('byteOffset',0);return np.array(Image.open(io.BytesIO(b[o:o+bv['byteLength']])).convert('RGB'))
assert np.array_equal(imgs['body_livery'],source_image(12)), 'source carbon/red/gold livery lost'
assert np.array_equal(imgs['body_mr'],source_image(13)), 'source finish/weave map lost'
diff=np.any(imgs['cabin_color']!=source_image(7),axis=2);allowed=np.zeros(diff.shape,bool);allowed[634:651,451:470]=True;allowed[71:80,383:430]=True;assert not (diff&~allowed).any()
pixels=sum(np.prod(img.shape[:2]) for img in imgs.values())
print('PASS: source 42879 tris, exactly 672 source badge overlay triangles removed, 42207 actual triangles preserved (exact float32 positions), normal max',normal_max,'UV max',uv_max,'tangent max',tangent_max)
print('PASS: 52 actual meshes+REF, exact 240 joints, four genuine tyres/rims/rotors/calipers, source door/hood/bumper/steering, no fabricated rear panel')
print('PASS: 10 exact embedded maps verified against sanitized source files, body red/carbon/gold and MR exact original bytes decoded, cabin base altered only tiny console symbol and ambiguous top instrument label;',pixels,'raw texels')
print(meta['sha256'])
