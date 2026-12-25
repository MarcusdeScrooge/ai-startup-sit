"""Offline diagnostic of the current NYD source lattice and real detached source panels.
No Roblox screenshot; identical original GLB triangles/weights, current Geometry.crushField
formula, illustrative detached panel positions. Usage: python tools/cars/r64_vxr_damage_preview.py prepared-dir output-dir
"""
import io,json,math,subprocess,sys
from pathlib import Path
import numpy as np
from PIL import Image,ImageDraw,ImageFont
ROOT=Path(__file__).resolve().parents[2];sys.path.insert(0,str(ROOT/'tools'))
import gltf,field
base=Path(sys.argv[1]);out=Path(sys.argv[2]);out.mkdir(exist_ok=True,parents=True)
meta=json.loads((base/'r64_vxr_meta.json').read_text());j,b,ps=gltf.prims(str(base/'r64_vxr_v3.glb'))
g=meta['grid'];xs,ys,zs=[np.array(g[k]) for k in 'xyz'];rest=np.array([(x,y,z) for x in xs for y in ys for z in zs]);dim=meta['dims'];W=dim['width']/2;H=dim['height']
power,x=100.,-.5;depth=min(np.clip((power-6)/34,0,3.2)*1.45,4.2);radius=np.clip(2.3+power/70,2.3,4.4)*1.42
p=np.array([x*W*.85,H*.38,dim['front']]);normal=np.array([-x*.25,0,1.]);normal/=np.linalg.norm(normal)
q=rest-p;along=q@normal;lat2=(q*q).sum(1)-along**2
weight=np.exp(-lat2/(radius*radius))*np.exp(-np.maximum(along,0)/(radius*.9+depth*.5))
weight[(along<=-1)|(weight<=.002)]=0
d=weight*depth;disp=d[:,None]*normal[None,:]
disp[:,1]+=np.sin(along*2.3+rest[:,0]*1.7)*d*.2*np.clip((rest[:,1]-.4)/1.5,0,1)
disp[:,0]+=np.sin(along*1.9+rest[:,2]*1.3)*d*.07
lim=np.where((abs(rest[:,2])<2.4)&(rest[:,1]<H*.7),1.15,4.0)
disp*=np.minimum(1,lim/np.maximum(np.linalg.norm(disp,axis=1),1e-9))[:,None]
disp[:,1]=np.maximum(disp[:,1],.12-rest[:,1])
rot=field.rodrigues(field.rotations(disp,(len(xs),len(ys),len(zs)),(xs[1]-xs[0],ys[1]-ys[0],zs[1]-zs[0])))
images=[]
for im in j['images']:
 bv=j['bufferViews'][im['bufferView']];o=bv.get('byteOffset',0);images.append(np.array(Image.open(io.BytesIO(b[o:o+bv['byteLength']])).convert('RGBA')))
def parts(crash=False):
 T=[];C=[];N=[]
 for p in ps:
  name=p['names'][-1]
  if name=='REF' or name.startswith(('SG','OLG','ORG','QBFJ')):continue # diagnostic reveal actual underlying panels and optics
  v=p['v'].copy();f=p['f'];a=p['p']['attributes'];n=gltf.acc(j,b,a['NORMAL']).copy()
  if crash and 'JOINTS_0' in a:
   J=gltf.acc(j,b,a['JOINTS_0']).astype(int);Wt=gltf.acc(j,b,a['WEIGHTS_0'])
   O=rest[J];R=rot[J];v=np.einsum('nkij,nkj->nki',R,v[:,None,:]-O)+O+disp[J]
   v=(v*Wt[...,None]).sum(1);n=(np.einsum('nkij,nj->nki',R,n)*Wt[...,None]).sum(1)
   # These are the ACTUAL source clamshell and bumper meshes, no new wrecked mesh.
   if name.startswith('QBF'):v+=np.array([-2.2,-.4,-2.8])
   if name.startswith('QHD'):v+=np.array([2.4,1.1,-.8])
  m=j['materials'][p['mat']];pr=m['pbrMetallicRoughness'];factor=np.array(pr.get('baseColorFactor',[1,1,1,1]))
  if 'baseColorTexture' in pr:
   im=images[j['textures'][pr['baseColorTexture']['index']]['source']];uv=gltf.acc(j,b,a['TEXCOORD_0'])[f];q=np.concatenate([uv,uv.mean(1,keepdims=True)],1)
   pix=im[np.clip((q[...,1]*im.shape[0]).astype(int),0,im.shape[0]-1),np.clip((q[...,0]*im.shape[1]).astype(int),0,im.shape[1]-1)]/255
   color=pix[:,:,:3].mean(1)*factor[:3]
  else:color=np.tile(factor[:3],(len(f),1))
  if name.endswith('_caliper'):color*=np.array([4,1,4])/255
  if name.startswith('QBFL'):color=np.tile([.6,.85,.9],(len(f),1))
  if name.startswith('QBRR'):color=np.tile([.65,.05,.06],(len(f),1))
  T.append(v[f]);N.append(n[f].mean(1));C.append(color)
 return np.concatenate(T),np.concatenate(C),np.concatenate(N)
zr=out/'zr';subprocess.run(['cc','-O2',str(ROOT/'tools/zr.c'),'-lm','-o',str(zr)],check=True)
yaw=.62;pitch=-.42;cy,sy=np.cos(yaw),np.sin(yaw);cp,sp=np.cos(pitch),np.sin(pitch)
R=np.array([[1,0,0],[0,cp,-sp],[0,sp,cp]])@np.array([[cy,0,sy],[0,1,0],[-sy,0,cy]])
A=parts(False);B=parts(True);union=np.concatenate([A[0],B[0]])@R.T;xy=union[:,:,:2].reshape(-1,2);mn=xy.min(0);mx=xy.max(0);center=(mn+mx)/2
Wpx,Hpx=1000,620;scale=.91*min(Wpx/(mx-mn)[0],Hpx/(mx-mn)[1])
def render(data):
 T,C,N=data;t=T@R.T;n=N@R.T;n/=np.linalg.norm(n,axis=1,keepdims=True)+1e-12
 L=np.array([.3,.85,-.45]);L/=np.linalg.norm(L);c=C*(.32+.67*np.abs(n@L)[:,None])+.12*np.abs(n[:,2,None])**8
 sx=(t[:,:,0]-center[0])*scale+Wpx/2;sy=Hpx/2-(t[:,:,1]-center[1])*scale
 buf=np.concatenate([np.stack([sx,sy,t[:,:,2]],-1).reshape(-1,9),c],1).astype(np.float32)
 raw=subprocess.run([str(zr),str(Wpx),str(Hpx)],input=buf.tobytes(),capture_output=True,check=True).stdout;hdr=raw.index(b'255\n')+4
 return Image.fromarray(np.frombuffer(raw[hdr:],np.uint8).reshape(Hpx,Wpx,3))
im=Image.new('RGB',(2020,718),(20,24,31));d=ImageDraw.Draw(im);font='/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf'
d.text((20,12),'VALLSTEN VXR — ИСХОДНЫЙ КУЗОВ / ДЕФОРМАЦИЯ',font=ImageFont.truetype(font,24),fill='white')
d.text((20,47),'Офлайн-проекция существующего поля NYD, реальные исходные меши и веса; не скриншот Roblox',font=ImageFont.truetype(font,16),fill='#b9ccdc')
for pos,data,label in [(5,A,'ДО УДАРА'),(1015,B,'ПОСЛЕ: РЕАЛЬНЫЕ КАПОТ И БАМПЕР')]:
 d.text((pos+15,78),label,font=ImageFont.truetype(font,19),fill='white');im.paste(render(data),(pos,98))
im.save(out/'vxr-c56-damage-projection.jpg',quality=95)
print('actual lattice max displacement',float(np.max(np.linalg.norm(disp,axis=1))),'source retained triangles',meta['retained_triangles'],'GLB',meta['sha256'])
