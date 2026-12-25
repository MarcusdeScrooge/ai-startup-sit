"""Read exact existing source assets (see CREDITS.md). No download/export or geometry generation.
Usage: python tools/visual/source_glazing_measure.py huracan.glb ferrari.glb
The output measures material alpha/color, not Roblox's reflection model.
"""
import io,sys
from pathlib import Path
import numpy as np
from PIL import Image
from scipy.sparse import coo_matrix
from scipy.sparse.csgraph import connected_components
sys.path.insert(0,str(Path(__file__).resolve().parents[1]))
import gltf

def components(v,f):
 _,iv=np.unique(np.round(v/1e-5).astype(np.int64),axis=0,return_inverse=True); ff=iv.reshape(-1)[f]
 u=np.r_[ff[:,0],ff[:,1],ff[:,2]];t=np.r_[ff[:,1],ff[:,2],ff[:,0]]
 graph=coo_matrix((np.ones(len(u)),(u,t))).tocsr();_,lab=connected_components(graph,directed=False);return lab[ff[:,0]]

def rgba_texture(j,b,index):
 im=j['images'][j['textures'][index]['source']];bv=j['bufferViews'][im['bufferView']];off=bv.get('byteOffset',0)
 return np.array(Image.open(io.BytesIO(b[off:off+bv['byteLength']])).convert('RGBA'))

j,b,ps=gltf.prims(sys.argv[1]);q=next(p for p in ps if p['node']==6 and p['mat']==6)
v,f=q['v'],q['f']; uv=gltf.acc(j,b,q['p']['attributes']['TEXCOORD_0']);lab=components(v,f)
m=j['materials'][q['mat']];assert m['name']=='lambert15SG' and m['alphaMode']=='BLEND'
img=rgba_texture(j,b,m['pbrMetallicRoughness']['baseColorTexture']['index']);H,W=img.shape[:2]
bcs=np.array([(i/6,k/6,(6-i-k)/6) for i in range(1,6) for k in range(1,6-i)])
for island in (12,65,19,38):
 ff=f[lab==island];t=v[ff];area=np.linalg.norm(np.cross(t[:,1]-t[:,0],t[:,2]-t[:,0]),axis=1)/2
 uvs=np.einsum('ka,fad->fkd',bcs,uv[ff]);c=img[(uvs[...,1]*H).astype(int)%H,(uvs[...,0]*W).astype(int)%W];mean=np.average(c.mean(1),axis=0,weights=area)
 print('Sirocco source island',island,'faces',len(ff),'area-weighted RGBA',mean.round(2),'alpha percentiles',np.quantile(c[...,3],[.05,.5,.95]),'alpha28 area fraction',round(float(np.average((c[...,3]==28).mean(1),weights=area)),6),'alpha values/counts',np.unique(c[...,3],return_counts=True))
 assert np.allclose(mean,[13,32,88,28],atol=.02) and np.average((c[...,3]==28).mean(1),weights=area)>.95
j,b,ps=gltf.prims(sys.argv[2]);m=next(m for m in j['materials'] if m.get('name')=='Translucent_Glass_Gray')
factor=np.array(m['pbrMetallicRoughness']['baseColorFactor']);print('Velaro glass source RGBA',factor*255,'alphaMode',m['alphaMode']);assert m['alphaMode']=='BLEND' and np.allclose(factor*255,128,atol=.001)
