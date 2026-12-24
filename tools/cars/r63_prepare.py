"""R63: adapt owner-selected CC BY source meshes, without altering silhouettes.
Uses Claude's existing build4 mesh QEM (mesh.c), skin2 lattice/writer, and texbake
UV routines. Semantic panels come from source objects or welded components, not
new primitives. Runtime impact/door/wheel groups follow Geometry.parse3.
Usage: python tools/cars/r63_prepare.py source.glb {velaro,sirocco} output-dir
"""
import collections, ctypes, hashlib, io, json, os, re, sys, tempfile
from pathlib import Path
import numpy as np
from PIL import Image,ImageDraw
from scipy.sparse import coo_matrix
from scipy.sparse.csgraph import connected_components
ROOT=Path(__file__).resolve().parents[2]; sys.path.insert(0,str(ROOT/'tools'));sys.path.insert(0,str(ROOT/'tools/cars'))
import gltf
# Legacy paths in Claude's tools are intentionally isolated to this adapter.
real_cdll=ctypes.CDLL
def loadlib(path,*args,**kw):
 return real_cdll(os.environ.get('NYD_MESH_LIB',str(ROOT/'r63-output/mesh.so')) if path=='/home/claude/tools/mesh.so' else path,*args,**kw)
ctypes.CDLL=loadlib
import cmesh,skin2
ctypes.CDLL=real_cdll
# Only PNG encoding is needed from OpenCV for the existing exporter.
try: import cv2
except ImportError:
 import types
 cv2=types.ModuleType('cv2')
 def imencode(ext,bgr):
  b=io.BytesIO();Image.fromarray(bgr[...,::-1].astype(np.uint8)).save(b,format='PNG');return True,np.frombuffer(b.getvalue(),np.uint8)
 cv2.imencode=imencode;sys.modules['cv2']=cv2
import texbake
# An original source normal follows the selected face through QEM.
def norm(n):return n/(np.linalg.norm(n,axis=-1,keepdims=True)+1e-12)
def comps(v,f,tol=1e-5):
 w,iv=np.unique(np.round(v/tol).astype(np.int64),axis=0,return_inverse=True); ff=iv.reshape(-1)[f];u=np.r_[ff[:,0],ff[:,1],ff[:,2]];t=np.r_[ff[:,1],ff[:,2],ff[:,0]];g=coo_matrix((np.ones(len(u)),(u,t)),shape=(len(w),len(w))).tocsr();_,l=connected_components(g,directed=False);return l[ff[:,0]]
def rgbhex(c):return ''.join('%02x'%i for i in np.rint(np.clip(c,0,255)).astype(int))
def unpack_image(j,b,i):
 im=j['images'][i];bv=j['bufferViews'][im['bufferView']];o=bv.get('byteOffset',0);return Image.open(io.BytesIO(b[o:o+bv['byteLength']])).convert('RGBA')
def group_add(groups,key,p,mask,R,scale,shift,j,b):
 f=p['f'][mask];v=(p['v']@R.T)*scale+shift;T=v[f];attr=p['p']['attributes'];
 if 'NORMAL' in attr:
  n=gltf.acc(j,b,attr['NORMAL']).astype(float);n=norm(n@np.linalg.inv(p['M'][:3,:3])@R.T);N=n[f]
 else: N=np.repeat(norm(np.cross(T[:,1]-T[:,0],T[:,2]-T[:,0]))[:,None],3,1)
 uv=gltf.acc(j,b,attr['TEXCOORD_0']).astype(float)[f] if 'TEXCOORD_0'in attr else np.zeros((len(f),3,2));
 flip=(np.cross(T[:,1]-T[:,0],T[:,2]-T[:,0])*N.mean(1)).sum(1)<0;T[flip]=T[flip][:,::-1];N[flip]=N[flip][:,::-1];uv[flip]=uv[flip][:,::-1]
 keep=np.linalg.norm(np.cross(T[:,1]-T[:,0],T[:,2]-T[:,0]),axis=1)>1e-9
 if keep.any():groups[key].append((T[keep],N[keep],uv[keep],np.full(keep.sum(),p['mat'],int)))
def wheel_meta(tires,R,scale,shift):
 cen=[];rad=[]
 for vv in tires:
  v=(vv@R.T)*scale+shift;lo=v.min(0);hi=v.max(0);c=(lo+hi)/2;cen.append(c);rad.append((hi[1]-lo[1])/2)
 return dict(rad=float(np.mean(rad)),track=float(np.mean(np.abs(np.array(cen)[:,0]))),axle=float(np.mean(np.abs(np.array(cen)[:,2]))),wheel_centres=np.array(cen).tolist())
def wheelname(v):
 c=v.mean(0);return ('F' if c[2]<0 else 'R')+('L' if c[0]<0 else 'R')
def nameprefix(pref,cat):return pref+cat
# Ferrari archive: body uses source named components; exact coincident front/back duplicate faces are deduplicated separately below.
def ferrari(j,b,ps):
 R=np.array([[0,0,-1],[0,1,0],[1,0,0]],float);tires=[p['v'] for p in ps if p['names'][-2]=='Tire'];allv=np.concatenate([p['v'] for p in ps]); scale=4.527*3.571428571/np.ptp(allv[:,0]);c=np.mean([(v.min(0)+v.max(0))/2 for v in tires],0);shift=np.array([c[2]*scale,-allv[:,1].min()*scale,-c[0]*scale]);groups=collections.defaultdict(list);deleted=[]
 # Face-level dedupe: identical coordinates and winding-insensitive key, prefer actual non-default source material.
 pool=[]
 for p in ps:
  pa='/'.join(p['names']); n=p['names'][-2]; m=p['mat'];v=(p['v']@R.T)*scale+shift; f=p['f']; cc=v[f].mean(1);lo=v.min(0);hi=v.max(0);med=cc.mean(0);side='L' if med[0]<0 else 'R';cat='X';pref='S';role='';mat=j['materials'][m];fcol=np.array(mat.get('pbrMetallicRoughness',{}).get('baseColorFactor',[.14,.14,.14,1]))[:3]*255
  # Only brand ornaments are removed. Source's painted panels remain intact.
  if re.search(r'Badge|Horse|Pininfarina|Ferrari_Logo|Ferrari_Text|Logo',pa,re.I) or n=='fer_458s25' or (n=='Rim' and m==2 and len(f)<100) or (n=='Steering_Wheel' and m in (15,2)):
   deleted.append((p['node'],n,m,len(f)));continue
  if m==15 and n=='Rim':fcol=np.array([38,38,38]);
  if n=='Tire':pref='W'+wheelname(v);cat='T';fcol=np.array([21,23,26]);
  elif n in ('Rim','Air_Valve','Rotor_Lock','Brake_Rotor_2','inner_rim_'):
   pref='W'+wheelname(v);cat='M';role='rim' if n=='Rim' and m in (3,32) else '';fcol=np.array([135,138,140]) if n=='Rim' and m in (3,32) else fcol
  elif m==48:cat='C';role='caliper';fcol=np.array([180,35,27]) if m==48 else fcol
  elif n=='Steering_Wheel':pref='H';cat='I';
  elif m==18:cat='P';fcol=np.array([155,5,7]);
  elif m==10:cat='J' if n=='Headlight_Cover' else 'G';
  elif m==26:cat='V';
  elif m in (25,27,28) and med[2]>5:cat='R';
  elif m==40 or (m==46 and n=='Side_Marker_Light'):cat='A';
  elif n in ('LED_Markers','Projector_Housing') and m not in (0,5):cat='L';
  elif m==39:cat='J';
  elif m in (11,16,36,47,48):cat='C';
  elif m in (7,8,12,13,41) or any(t in n for t in ('Seat','Interior','Dashboard','Instrumentation','Visor','Door_Opener','AC_Vents','Selector_Switch')):cat='I';
  elif n in ('Engine_Underbelly','Transmission_Casing'):cat='E';
  elif m in (1,2,4,5,21,23,29,30,31,32):cat='K';
  if pref=='S':
   if n in ('Hood_Bonnet','Front_Bumper','Engine_Bay_Bonnet','Rear_Bumper','Rear_Diffuser','Diffusers','Front_Bumper_Top_Scoop','Horse_Front'):pref='Q'+{'Hood_Bonnet':'HD','Front_Bumper':'BF','Engine_Bay_Bonnet':'TK','Rear_Bumper':'BR','Rear_Diffuser':'BR','Diffusers':'BR','Front_Bumper_Top_Scoop':'BF','Horse_Front':'BF'}[n]
   if n in ('Door_Panel','Door_Handle','Door_Mirror','Door_Opener'):pref='O'+side
   if n=='Right_Door_Interior' and abs(med[0])>2.05 and np.ptp(v[:,0])<1.6:pref='O'+side
   elif n in ('Leather_Interior','Carbon_Fiber_Trim') and abs(med[0])>2.5 and np.ptp(v[:,0])<1.6:pref='O'+side
   if n in ('Headlight_Cover','Headlight_Housing','Headlight_Grill','Projector_Housing','LED_Markers','LED_Turn_Markers') and med[2]<-5:pref='QBF'
   if med[2]>5.5 and ('Brake' in n or 'Rear_Fog' in n or cat in ('V','R')):pref='QBR'
  if cat=='I' and m==13 and n in ('Seat_Back','Seat_Bottom','Right_Door_Interior','Leather_Interior'):role='upholstery';
  if cat=='I' and (n in ('Dashboard_Trim','Carbon_Fiber_Trim','Right_Door_Interior') and m in (4,7,41)):role='cabintrim'
  if n in ('Rear_Diffuser','Diffusers','Front_Bumper_Top_Scoop') and cat!='P':role='aerotrim';cat='K'
  if pref=='H':role=''
  # Left/right windscreen and individual panes must not merge for glass damage overlays.
  if cat=='G' and pref=='S':role='glass'+str(p['node'])
  if m in (1,21,23,29,30,31,41) and 'baseColorFactor' not in mat.get('pbrMetallicRoughness',{}):fcol=np.array([35,35,38]);
  key=(pref,cat,rgbhex(fcol),role,False)
  pool.append((p,key))
 # To remove only exact duplicate facets rather than coplanar but distinct panels, construct a global canonical sorted triple of integer-quantized vertices.
 Ts=[]; owner=[]; pri=[]
 for pi,(p,key) in enumerate(pool):
  T=p['v'][p['f']]; Ts.append(T); owner.append(np.full(len(T),pi)); pri.append(np.full(len(T),0 if p['mat']==0 else 1))
 T=np.concatenate(Ts);v,F=cmesh.weld(T,tol=1e-5); keys=np.sort(F,axis=1);owners=np.concatenate(owner);priority=np.concatenate(pri);order=np.argsort(-priority,kind='stable');_,first=np.unique(keys[order],axis=0,return_index=True);keep=np.zeros(len(T),bool);keep[order[first]]=True
 at=0
 for p,key in pool:
  ct=len(p['f']);mask=keep[at:at+ct];at+=ct
  if mask.any():group_add(groups,key,p,mask,R,scale,shift,j,b)
 # use explicit source hood/engine lid and source wheel/door geometry for measurements
 return groups,wheel_meta(tires,R,scale,shift),dict(deleted=deleted,dedupe=int(len(T)-keep.sum()),orientation='X source nose negative; world transform -Z -> X, X -> Z',scale=scale),None
# Huracan source texture categories and disconnected components checked in original archive geometry. No fake cabin.
def huracan(j,b,ps):
 R=np.diag([-1,1,-1.]);scale=4.459*3.571428571/2;shift=np.array([0,.266*scale,-.068*scale]);groups=collections.defaultdict(list);deleted=[];islands=[];tires=[]
 # Atlas is a simple 2x2 pack of the two detailed original image maps (steering/dash), sanitised. Neither texture is regenerated.
 # 1024 source maps each fit in 1024 of 2048. Flatten repetitive alpha color maps using checked source colours; no original badges survive.
 atlas=Image.new('RGB',(2048,2048),(40,40,40))
 for mi,pos in ((0,(0,0)),(1,(1024,0))):
  ti=j['materials'][mi]['pbrMetallicRoughness']['baseColorTexture']['index'];img=unpack_image(j,b,j['textures'][ti]['source']).convert('RGB');
  # Exact source logo locations audited in the original 1024px textures.
  # Preserve metal bezel, screen frame, buttons and underlying source shading.
  arr=np.array(img);Y,X=np.mgrid[:1024,:1024]
  if mi==0:
   # The entire steering crest including the gold outline and tiny lettering.
   # Fit the nearby unbranded leather's smooth shading; blend only outside the crest.
   dx=(X-512)/75.;dy=(Y-437)/82.;dist=np.hypot(dx,dy)
   ring=(dist>1.16)&(dist<1.38); patch=dist<1.12
   def basis(x,y):return np.stack([np.ones_like(x),x,y,x*x,x*y,y*y],axis=-1)
   coef=np.linalg.lstsq(basis(dx[ring],dy[ring]),arr[ring],rcond=None)[0]
   fill=np.clip(basis(dx[patch],dy[patch])@coef,0,255)
   blend=np.clip((1.12-dist[patch])/.10,0,1)[:,None]
   arr[patch]=np.rint(fill*blend+arr[patch]*(1-blend)).astype(np.uint8)
  elif mi==1:
   # Remove the whole bull logo from central infotainment LCD; interpolate the actual
   # blank screen pixels to its left/right on the same scanline, preserving the bezel.
   for y in range(659,705):
    left=arr[y,312:320].mean(0);right=arr[y,354:365].mean(0)
    for x in range(320,355):
     blend=min(1.,(x-320)/2.,(355-x)/2.,(y-659)/2.,(705-y)/2.)
     fill=left*(355-x)/35.+right*(x-320)/35.
     arr[y,x]=np.rint(fill*blend+arr[y,x]*(1-blend)).astype(np.uint8)
  img=Image.fromarray(arr)
  atlas.paste(img,pos)
 for p in ps:
  m=p['mat']; node=p['node'];v=p['v'];f=p['f']; lab=comps(v,f); uv=gltf.acc(j,b,p['p']['attributes']['TEXCOORD_0']);ti=j['materials'][m]['pbrMetallicRoughness']['baseColorTexture']['index'];img=np.array(unpack_image(j,b,j['textures'][ti]['source']));sample=uv[f].mean(1); H,W=img.shape[:2];cols=img[(sample[:,1]*H).astype(int)%H,(sample[:,0]*W).astype(int)%W];
  for l in np.unique(lab):
   mask=lab==l;T=v[f[mask]].reshape(-1,3);lo,hi=T.min(0),T.max(0);c=(lo+hi)/2;nv=(T@R.T)*scale+shift;pref='S';cat='X';role='';tex=False
   color=np.median(cols[mask,:3],axis=0);n=int(mask.sum());side='L' if np.mean(nv[:,0])<0 else 'R';
   if m==3:deleted.append((node,int(l),n,'original logo'));continue
   if m==0:pref='S' if l==2 else 'H';cat='I';tex=True;color=np.ones(3)*255
   elif m==1:cat='I';tex=True;color=np.ones(3)*255
   elif m in (4,5):
    pref='W'+wheelname(nv);cat='M' if m==4 else 'T';role='rim' if m==4 else '';color=np.array([128,131,135]) if m==4 else np.array([21,23,26]);
    if m==5 and n>1000:tires.append(T)
   elif node==6:
    if l in (0,71):pref='O'+side;cat='P';color=np.array([160,45,1])
    elif l in (6,69):pref='O'+side;cat='P';color=np.array([160,45,1])
    elif l in (12,65):
     # source glazing component spans door and fixed rear quarter. Respect the real trailing edge of door window.
     center=v[f].mean(1);fixed=mask&(center[:,2]<-.174);moving=mask&~fixed
     if fixed.any():group_add(groups,('S','G','0d2058','glass'+str(l),False),p,fixed,R,scale,shift,j,b)
     mask=moving
     if not mask.any():continue
     pref='O'+side;cat='G';color=np.array([13,32,88])
    elif l in (13,61):pref='O'+side;cat='K';color=np.array([43,43,43])
    elif l in (18,64):
     center=v[f].mean(1);fixed=mask&(center[:,2]<-.174);moving=mask&~fixed
     if fixed.any():group_add(groups,('S','K','2b2b2b','',False),p,fixed,R,scale,shift,j,b)
     mask=moving
     if not mask.any():continue
     pref='O'+side;cat='K';color=np.array([43,43,43])
    elif l in (24,25,60,62):pref='S';cat='K';color=np.array([43,43,43])
    elif l in (22,):pref='QHD';cat='P';color=np.array([160,45,1])
    elif l in (4,):pref='QBF';cat='P';color=np.array([160,45,1])
    elif l in (8,):pref='QBR';cat='K';role='aerotrim'
    elif l in (1,74,2,3,56,10,17,34,37):cat='P';color=np.array([160,45,1]);pref='QTK' if l==34 else 'S'
    elif l==19:cat='G';role='glass'+str(l)
    elif l==38:cat='G';pref='QTK';role='glass'+str(l)
    elif l in (36,51):cat='K';pref='QTK'
    elif l in (28,30,35,45,47,50):cat='I';role='upholstery';color=np.array([61,30,1])
    elif l in (29,32,42,43,46,48,55,57):cat='I';role='cabintrim'
    elif l in (9,54):pref='QBR';cat='V';color=np.array([140,15,20])
    elif l in (14,27,66,68):pref='QBR';cat='C';color=np.array([38,38,38])
    elif l in (11,26,63,67):pref='QBR';cat='C'
    elif l in (5,7,72,73):cat='A';pref='QBF' if c[2]>0 else 'QBR'
    elif l in (15,16,39):pref='QBF';cat='K';role='aerotrim'
    elif abs(c[0])<.3 and -.28<c[2]<.45:cat='I'
    else:cat='K'
   elif node==15:
    cat='K';pref='QBF' if c[2]>.65 else 'QBR' if c[2]<-.65 else 'S';role='aerotrim' if pref in ('QBF','QBR') else ''
   elif node==4:
    if abs(c[0])>.36 and (c[2]>.36 or c[2]<-.49):
     cat='C';role='caliper' if color[0]>120 and color[0]>color[1]*2 else ''
    elif c[2]<-.94 and abs(c[0])<.06 and c[1]>.10:deleted.append((node,int(l),n,'rear lettering'));continue
    elif c[2]<-.35:cat='E'
    else:cat='K'
   elif node==3:
    if c[2]<-.35 and abs(c[0])<.22 and c[1]>.025:
     # Chrome lettering on engine covers is debranded by dropping isolated small pieces on top only.
     if np.ptp(T[:,2])<.025 and np.ptp(T[:,0])<.02 and n>100 and c[1]>.135:deleted.append((node,int(l),n,'small engine lettering'));continue
     cat='E'
    elif c[2]>.65:cat='L' if color.max()>180 else 'K';pref='QBF'
    elif c[2]<-.82:cat='R' if color[0]>color[1]*2 else 'K';pref='QBR'
    elif c[2]>.42:cat='K'
    else:cat='I' if abs(c[0])<.35 else 'K'
   else:cat='K'
   key=(pref,cat,rgbhex(color),role,tex)
   group_add(groups,key,p,mask,R,scale,shift,j,b);islands.append((node,int(l),n,pref,cat,role))
 # tyre centres using main four source tire components, combine split rear wheel where necessary.
 allty=np.concatenate([p['v'][p['f']].reshape(-1,3) for p in ps if p['mat']==5]);tires=[allty[(allty[:,0]*sx>0)&((allty[:,2]+.068)*sz>0)] for sx in (-1,1) for sz in (-1,1)]
 return groups,wheel_meta(tires,R,scale,shift),dict(deleted=deleted,source_islands=islands,scale=scale,orientation='source +Z nose, rotate Y pi'),np.asarray(atlas)
# Existing source QEM per semantic piece, UV/normals attributed to surviving source triangle barycentrically.
def simplify(T,N,U,M,target,cat):
 v,f=cmesh.weld(T,1e-5); valid=(f[:,0]!=f[:,1])&(f[:,1]!=f[:,2])&(f[:,0]!=f[:,2]); T,N,U,M,f=T[valid],N[valid],U[valid],M[valid],f[valid]
 if len(f)>target:
  label=M.astype(np.int32); lim=.038 if cat in ('P','G','J','V') else .085
  v2,f2,ok=cmesh.qem(v,f,label,1.,lim,target,border=4.0);tv=v2[f2[ok]]; tn=N[ok];uv=U[ok];ma=M[ok];src=T[ok]
 else: tv=v[f];tn=N;uv=U;ma=M;src=T
 B=texbake.bary(tv.reshape(-1,3),np.repeat(src,3,axis=0)).reshape(-1,3,3); Nc=norm(np.einsum('fij,fjk->fik',B,tn)); Uc=np.einsum('fij,fjk->fik',B,uv)
 return tv,Nc,Uc,ma

def export(src,kind,outdir):
 j,b,ps=gltf.prims(src);ferr=kind=='velaro';groups,wd,report,atlas=(ferrari if ferr else huracan)(j,b,ps); report.update(source_sha256=hashlib.sha256(Path(src).read_bytes()).hexdigest(),source=j['asset']['extras']);
 bodies=[]
 for key,vals in groups.items():
  T,N,U,M=[np.concatenate([x[i] for x in vals]) for i in range(4)];pref,cat,hx,role,tex=key
  # Budget prioritizes the original panel seams, wheel shape and cabin. The simplifier respects boundaries.
  ratio={'P':.43,'G':.42,'J':.22,'V':.22,'I':.17,'M':.12,'T':.045,'C':.16,'K':.12,'X':.14,'E':.04}.get(cat,.17)
  if pref=='H':ratio=.32
  target=max(18,int(len(T)*ratio))
  if len(T)<100:target=len(T)
  if cat=='T':target=min(len(T),max(420,target)) # keep a round tyre silhouette, especially low-poly original Ferrari
  tv,nc,uc,ma=simplify(T,N,U,M,target,cat)
  if tex:
   # Preserve original texture coordinates through our sanitized packed atlas.
   uc=np.clip(uc,0,1)*.5;uc[:,:,0]+=np.where(ma==1,.5,0)[:,None]
  # pack vertices by position, normal, UV. No source geometry fabricated.
  fv=tv.reshape(-1,3);fn=nc.reshape(-1,3);fu=uc.reshape(-1,2);idx=np.c_[np.round(fv*1e5),np.round(fn*1e4),np.round(fu*1e5) if tex else np.zeros((len(fv),2))];_,first,iv=np.unique(idx,axis=0,return_inverse=True,return_index=True);F=iv.reshape(-1,3);V=fv[first];nn=fn[first];uv=fu[first] if tex else None
  bodies.append((key,V,F,nn,uv,len(T)))
 # Atlas flat-colour swatches compact exact source palette into a single image. Painted, glass & luminous
 # materials stay untextured for NYD runtime tint/lighting. Other source categories keep color via atlas.
 if atlas is None:atlas=np.full((2048,2048,3),40,dtype=np.uint8)
 else:atlas=atlas.copy()
 swatches={}; packed=collections.defaultdict(list)
 for (pref,cat,hx,role,tex),v,f,n,uv,numin in bodies:
  atlas_eligible=cat in ('I','K','C','M','T','X','E','U')
  if cat in ('L','R','A','J','V'):hx={'L':'f2f5ff','R':'b8101a','A':'ff9a30','J':'e6ebf2','V':'8e0e14'}[cat]
  if atlas_eligible:
   if not tex:
    if hx not in swatches:
     i=len(swatches);x=16+(i%62)*32;y=1040+(i//62)*32;assert y+12<2048
     atlas[y-10:y+11,x-10:x+11]=[int(hx[k:k+2],16) for k in (0,2,4)];swatches[hx]=((x+.5)/2048,(y+.5)/2048)
    uv=np.tile(swatches[hx],(len(v),1))
   tex=True;hx='ffffff'
  # Merge only category marks that have identical panel/pivot, tint role, and texture behaviour.
  packed[(pref,cat,hx,role,tex)].append((v,f,n,uv,numin))
 bodies=[]
 for key,vals in packed.items():
  vs=[];fs=[];ns=[];us=[];nv=0;numin=0
  for v,f,n,uv,k in vals:vs.append(v);fs.append(f+nv);ns.append(n);us.append(uv);nv+=len(v);numin+=k
  bodies.append((key,np.concatenate(vs),np.concatenate(fs),np.concatenate(ns),np.concatenate(us) if all(u is not None for u in us) else None,numin))
 # name all chunks uniquely and keep <=9k triangles per Roblox MeshPart.
 meshes=[];seq=collections.Counter(); counts=collections.Counter(); pre=[]
 for (pref,cat,hx,role,tex),v,f,n,uv,numin in bodies:
  pfx=pref+cat
  for k in range(0,len(f),8800):
   ff=f[k:k+8800]; used=np.unique(ff);rem=np.full(len(v),-1);rem[used]=np.arange(len(used));x=v[used];ff=rem[ff];nn=n[used];uu=uv[used] if uv is not None else None
   suff=('_'+role) if role and not role.startswith('glass') else ''; seq[pfx]+=1;name=(f'{pfx}_{hx}' if pref.startswith('W') else f'{pfx}{seq[pfx]:02d}_{hx}')+suff
   if name in counts: # wheel material collision; preserve parser and add unique suffix
    name+=f'_{seq[pfx]}'
   sk=pref.startswith(('S','Q'));mesh=(name,x,ff,nn,hx,sk,uu,tex)
   if not tex:mesh=texbake.planar(mesh)
   meshes.append(mesh);counts[name]=len(ff);pre.append((name,numin,len(ff)))
 # Existing .2 stud REF marker is a scale invariant, not car geometry.
 o=.1;rv=np.array([[o,0,0],[-o,0,0],[0,o,0],[0,-o,0],[0,0,o],[0,0,-o]],float);rf=np.array([[0,2,4],[2,1,4],[1,3,4],[3,0,4],[2,0,5],[1,2,5],[3,1,5],[0,3,5]])
 meshes.append(('REF',rv,rf,rv/o,'ffffff',False,None,False))
 allv=np.concatenate([m[1] for m in meshes if m[0]!='REF']);xs,ys,zs=skin2.lattice(allv);grid={k:[round(float(x),4) for x in v] for k,v in zip('xyz',(xs,ys,zs))};
 dims=dict(front=float(allv[:,2].min()),rear=float(allv[:,2].max()),width=float(np.ptp(allv[:,0])),height=float(allv[:,1].max()),axle=wd['axle'],rad=wd['rad'],track=wd['track'])
 doors={}
 for side in 'LR':
  arr=np.concatenate([m[1] for m in meshes if m[0].startswith('O'+side)]);lo=arr.min(0);hi=arr.max(0)
  paint=np.concatenate([m[1] for m in meshes if m[0].startswith('O'+side+'P')]);pz=paint[:,2]; z0=float(np.percentile(pz,5)); z1=float(np.percentile(pz,97));f=paint[pz<z0+.3];hx=float(np.median(f[:,0]));doors[side]=dict(x=hx,z=z0,z1=z1,y0=float(lo[1]),y1=float(hi[1]))
 helm=np.concatenate([m[1] for m in meshes if m[0].startswith('HI')]);lo=helm.min(0);hi=helm.max(0);c=(lo+hi)/2;eig,vec=np.linalg.eigh(np.cov((helm-c).T));axis=vec[:,0];axis*=1 if axis[2]>=0 else -1;rr=np.linalg.norm((helm-c)-np.outer((helm-c)@axis,axis),axis=1);steer=dict(c=c.tolist(),n=axis.tolist(),r=float(np.percentile(rr,97)))
 def lamp(prefix,default):
  q=[m[1] for m in meshes if re.match(prefix,m[0])];
  if not q:return default
  v=np.concatenate(q);return [float(np.mean(np.abs(v[:,0]))),float(np.mean(v[:,1])),float(np.mean(v[:,2]))]
 lamps={'h':lamp(r'^(S|QBF)[JL]',[dims['width']*.3,dims['height']*.5,dims['front']+.6]),'t':lamp(r'^(S|QBR)[RV]',[dims['width']*.3,dims['height']*.5,dims['rear']-.4])}
 out=Path(outdir);out.mkdir(exist_ok=True,parents=True);fp=out/('r63_'+kind+'_v3.glb');skin2.write(str(fp),meshes,xs,ys,zs,atlas)
 # The old writer intentionally emits no PBR metadata. Restore explicit CC attribution; source glazing keeps material alpha in the offline preview.
 g,blob=gltf.load(str(fp));g['asset']['extras']=dict(report['source'],modifications='semantic part separation, debranded geometry and texture, source QEM and skin2 rig; original shape preserved');
 # Keep imported glass materials as runtime category applies translucency. Mark double-sided thin panels for offline preview only (engine still uses its own material/culling).
 for m in g['materials']:m['doubleSided']=True
 raw=json.dumps(g,separators=(',',':')).encode();raw+=b' '*((-len(raw))%4);import struct
 with fp.open('wb') as f:f.write(struct.pack('<III',0x46546C67,2,12+8+len(raw)+8+len(blob)));f.write(struct.pack('<II',len(raw),0x4E4F534A));f.write(raw);f.write(struct.pack('<II',len(blob),0x004E4942));f.write(blob)
 report.update(name='r63_'+kind,grid=grid,dims=dims,doors=doors,steer=steer,lamps=lamps,wheels=wd,meshes=counts,total_tris=sum(counts.values()),groups=pre,sha256=hashlib.sha256(fp.read_bytes()).hexdigest(),workshop={r:True for r in ['upholstery','cabintrim','rim','caliper','aerotrim'] if any('_'+r in s for s in counts)},exhaust=([[-.4,1.45,7.44],[0,1.45,7.44],[.4,1.45,7.44]] if ferr else [[-2.7,1.32,7.15],[-2.3,1.32,7.15],[2.3,1.32,7.15],[2.7,1.32,7.15]]));report['workshop'].update(hood=any(n.startswith('QHD') for n in counts),boot=any(n.startswith('QTK') for n in counts));
 (out/('r63_'+kind+'_meta.json')).write_text(json.dumps(report,indent=2));
 if atlas is not None:Image.fromarray(atlas).save(out/('r63_'+kind+'_atlas.png'))
 print(kind,report['total_tris'],len(counts),dims,report['workshop'],fp,report['sha256'])
if __name__=='__main__':export(*sys.argv[1:])
