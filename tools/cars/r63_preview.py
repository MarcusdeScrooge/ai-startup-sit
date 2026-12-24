"""Offline visual check of the prepared source body, its cockpit and the existing NYD crush field.
Does not claim a Roblox run. Uses source normals/material palette and Claude's field.py/zr.c renderer.
"""
import io,json,re,subprocess,sys
from pathlib import Path
import numpy as np
from PIL import Image,ImageDraw
ROOT=Path(__file__).resolve().parents[2];sys.path.insert(0,str(ROOT/'tools'))
import gltf,skinprep,field
CAT={'G':(.15,.21,.28),'J':(.66,.72,.82),'V':(.38,.025,.04),'L':(.95,.95,.9),'R':(.62,.04,.04),'A':(.98,.45,.05),'T':(.08,.09,.10)}
def extract(path,meta,door=0.,crash=False,hideglass=False):
 j,b,ps=gltf.prims(path);T=[];C=[];K=[];names=[];normals=[]
 a=None
 if j.get('images'):
  im=j['images'][0];bv=j['bufferViews'][im['bufferView']];off=bv.get('byteOffset',0);a=np.array(Image.open(io.BytesIO(b[off:off+bv['byteLength']])).convert('RGB'))
 g=meta['grid'];xs,ys,zs=[np.array(g[k]) for k in 'xyz'];rest=np.array([(x,y,z) for x in xs for y in ys for z in zs]);d=meta['dims'];dims=dict(W=d['width']/2,front=d['front'],rear=d['rear'],H=d['height']);dent=field.dent_from_hit(110,-.3,1,False,'wall',dims);dent['depth']=min(4.2,max(0,(110-6)/34)*1.45);dent['r']=min(4.4,max(2.3,2.3+110/70))*1.42;disp=field.field(rest,[dent],dims);rot=field.rodrigues(field.rotations(disp,(len(xs),len(ys),len(zs)),(xs[1]-xs[0],ys[1]-ys[0],zs[1]-zs[0])))
 for p in ps:
  n=p['names'][-1];
  if n=='REF':continue
  cat=n[{'S':1,'Q':3,'O':2,'W':3,'H':1}[n[0]]];v=p['v'].copy();f=p['f'];normal=gltf.acc(j,b,p['p']['attributes']['NORMAL']).copy();hx=re.search(r'_([0-9a-f]{6})',n).group(1);c=np.array([int(hx[i:i+2],16)/255 for i in (0,2,4)]);c=np.array(CAT.get(cat,c))
  if hideglass and cat in 'GJ':continue
  if crash and n[0] in 'SQ':
   J,Wt=skinprep.weights(v,xs,ys,zs);O=rest[J];R=rot[J];v=np.einsum('nkij,nkj->nki',R,v[:,None,:]-O)+O+disp[J];v=(v*Wt[...,None]).sum(1);normal=(np.einsum('nkij,nj->nki',R,normal)*Wt[...,None]).sum(1)
   # show detached bumper, preserving its deformed shape; no geometry invented.
   if n.startswith('QBF'):v+=np.array([-2.3,-.6,-2.5]);
  if n[0]=='O' and door:
   h=meta['doors'][n[1]];ang=door*(-1 if n[1]=='L' else 1);ca,sa=np.cos(ang),np.sin(ang);dx=v[:,0]-h['x'];dz=v[:,2]-h['z'];v[:,0]=h['x']+dx*ca+dz*sa;v[:,2]=h['z']-dx*sa+dz*ca;nx=normal[:,0].copy();nz=normal[:,2].copy();normal[:,0]=nx*ca+nz*sa;normal[:,2]=-nx*sa+nz*ca
  mat=j['materials'][p['mat']];
  if a is not None and 'baseColorTexture' in mat.get('pbrMetallicRoughness',{}) and 'TEXCOORD_0' in p['p']['attributes']:
   uv=gltf.acc(j,b,p['p']['attributes']['TEXCOORD_0'])[f];q=np.concatenate([uv,uv.mean(1,keepdims=True)],1);pix=a[np.clip((q[...,1]*a.shape[0]).astype(int),0,a.shape[0]-1),np.clip((q[...,0]*a.shape[1]).astype(int),0,a.shape[1]-1)]/255;cols=pix.mean(1)
  else:cols=np.tile(c,(len(f),1))
  T.append(v[f]);C.append(cols);normals.append(normal[f].mean(1));K.extend([cat]*len(f));names.extend([n]*len(f))
 return np.concatenate(T),np.concatenate(C),np.array(K),np.array(names),np.concatenate(normals)
def draw(T,C,yaw,pitch,W=1000,H=500,normals=None):
 cy,sy=np.cos(yaw),np.sin(yaw);cp,sp=np.cos(pitch),np.sin(pitch);R=np.array([[1,0,0],[0,cp,-sp],[0,sp,cp]])@np.array([[cy,0,sy],[0,1,0],[-sy,0,cy]]);t=T@R.T;nn=np.cross(t[:,1]-t[:,0],t[:,2]-t[:,0]) if normals is None else normals@R.T;nn/=np.linalg.norm(nn,axis=1)[:,None]+1e-12;L=np.array([.3,.85,-.45]);L/=np.linalg.norm(L);c=C*(.32+.67*np.abs(nn@L)[:,None])+.12*np.abs(nn[:,2,None])**8
 xy=t[:,:,:2];mn=xy.reshape(-1,2).min(0);mx=xy.reshape(-1,2).max(0);center=(mn+mx)/2;scale=.9*min(W/(mx-mn)[0],H/(mx-mn)[1]);sx=(t[:,:,0]-center[0])*scale+W/2;sy=H/2-(t[:,:,1]-center[1])*scale;buf=np.concatenate([np.stack([sx,sy,t[:,:,2]],-1).reshape(-1,9),c],1).astype(np.float32)
 r=subprocess.run([str(ROOT/'r63-output/zr'),str(W),str(H)],input=buf.tobytes(),capture_output=True,check=True).stdout;hdr=r.index(b'255\n')+4;return Image.fromarray(np.frombuffer(r[hdr:],np.uint8).reshape(H,W,3))
def create(n):
 out=ROOT/'r63-output';fn=out/f'r63_{n}_v3.glb';m=json.loads((out/f'r63_{n}_meta.json').read_text());T,C,K,N,NN=extract(fn,m);A=draw(T,C,.65,-.42,normals=NN);B=draw(T,C,2.6,-.38,normals=NN);A.save(out/f'r63_{n}_front.png');B.save(out/f'r63_{n}_rear.png');
 T,C,K,N,NN=extract(fn,m,door=.92,hideglass=True);I=np.isin(K,['I'])|(np.char.startswith(N,'H'));Q=np.char.startswith(N,'O');V=draw(T,C,-1.1,-.60,normals=NN);V.save(out/f'r63_{n}_door_open.png');
 # cabin-only view deliberately hides outer panels so the actual seats, dashboard, controls and cards can be audited.
 mask=I|Q;draw(T[mask],C[mask],.4,-.92,normals=NN[mask]).save(out/f'r63_{n}_interior.png');
 T,C,K,N,NN=extract(fn,m,crash=True);draw(T,C,.65,-.40,normals=NN).save(out/f'r63_{n}_crash.png');
if __name__=='__main__':
 for n in sys.argv[1:]:create(n)
