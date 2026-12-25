"""Preserve jkazulyblanco's CC BY One:1 source, semantic grouping + existing NYD skin2.
Usage: python tools/cars/r64_vxr_prepare.py one-jk.glb output
No generated vehicle meshes. Source triangle positions, normals, tangent and UV are retained;
separate original branded crest ornaments are removed, texture brand marks sanitized.
"""
import collections, hashlib, io, json, os, struct, sys, types
from pathlib import Path
import numpy as np
from PIL import Image,ImageDraw
from scipy.sparse import coo_matrix
from scipy.sparse.csgraph import connected_components
from scipy.ndimage import binary_dilation
ROOT=Path(__file__).resolve().parents[2]
sys.path[:0]=[str(ROOT/'tools'),str(ROOT/'tools/cars')]
import gltf,skin2
# The existing GLB writer only uses cv2 PNG encoding; provide equivalent PIL fallback.
try: import cv2
except ImportError:
 cv2=types.ModuleType('cv2')
 def imencode(ext,bgr):
  b=io.BytesIO();Image.fromarray(bgr[...,::-1].astype(np.uint8)).save(b,format='PNG');return True,np.frombuffer(b.getvalue(),np.uint8)
 cv2.imencode=imencode;sys.modules['cv2']=cv2
SOURCE_SHA='b4218693cce2a1b0e7cd9eb82ae879852b5011f2d52d4b3d7ec9858e7735e5dc'
R=np.diag([-1.,1.,-1.]) # original glTF +Z nose -> NYD -Z
BADGE={0,4,23,24,25,26,27,28,29,30,50,52} # node2 actual 56-triangle crest overlay islands
TYRE={2,6,31,32}; MAIN_RIM={3,7,47,49}
ROTOR={2:{18,21,35,48},3:{18,21,27,40}}
CAL_BODY={2:{20,34},3:{15,16,17,20,26,28}} # exact housing islands, 616 triangles/corner
CAL_BACK={2:{19,22,33,36},3:{19,22,23,25,29}} # original neighboring pad/backing, 284/corner
CAL_NAMES={'FL':'SC01','FR':'SC03','RL':'SC04','RR':'SC05'}
CAL_BACK_NAMES={'FL':'SC06','FR':'SC07','RL':'SC08','RR':'SC09'}
CAL_CROP=(880,0,1024,440)
MIRROR={0,1,2,289,298,299}
PAINT_PANEL={0:'S',1:'S',2:'QBR',3:'QBR',4:'QHD',5:'QBF',6:'QHD',7:'O',8:'S',9:'QBR',10:'QBF',11:'O',12:'QHD',13:'S'}

def image(j,b,i):
 a=j['images'][i];q=j['bufferViews'][a['bufferView']];o=q.get('byteOffset',0)
 return np.array(Image.open(io.BytesIO(b[o:o+q['byteLength']])).convert('RGBA'))
def unit(v):return v/(np.linalg.norm(v,axis=-1,keepdims=True)+1e-20)
def islands(p):
 v=p['v'];f=p['f'];w,iv=np.unique(np.round(v/1e-5).astype(np.int64),axis=0,return_inverse=True)
 ff=iv.reshape(-1)[f];u=np.r_[ff[:,0],ff[:,1],ff[:,2]];t=np.r_[ff[:,1],ff[:,2],ff[:,0]]
 g=coo_matrix((np.ones(len(u)),(u,t)),shape=(len(w),len(w))).tocsr()
 _,lab=connected_components(g,directed=False)
 return lab[ff[:,0]]
def wheelname(c):return ('F' if c[2]<0 else 'R')+('L' if c[0]<0 else 'R')
def sample(img,uv):
 h,w=img.shape[:2];q=(uv%1)*np.array([w,h]);q=q.astype(int)
 return img[q[...,1],q[...,0]]
def atlas_maps(j,b,ps,out):
 # All source material UV islands occupy separate integer x tiles. No UV triangle crosses
 # a tile boundary. The original source body and cabin stay at their native 1024 resolution.
 maps={i:image(j,b,i) for i in [0,1,3,4,7,8,9,10,11,12,13,14,5]}
 # Protect every still-used original UV triangle + three-pixel texture bleed. The removed
 # source crest overlays occupy separate UV islands, so the complete unused logos can be erased
 # without corrupting adjacent genuine tyre, spokes or brake texture.
 occupied=Image.new('1',(1024,1024));D=ImageDraw.Draw(occupied)
 for p in ps:
  if p['mat']!=0:continue
  lab=islands(p);uv=(gltf.acc(j,b,p['p']['attributes']['TEXCOORD_0'])%1)*1024
  for i,face in enumerate(p['f']):
   if p['node']==2 and int(lab[i]) in BADGE:continue
   D.polygon([tuple(x) for x in uv[face]],fill=1)
 used=binary_dilation(np.array(occupied),iterations=3)
 yy,xx=np.mgrid[:1024,:1024];radius=np.hypot(xx-188.5,yy-508.)
 def clean_hardware(raw,packed=False):
  a=raw.copy()
  # Full original shield artwork locations, including five unused copies and their bleed.
  for x0,y0,x1,y1 in [(354,188,481,343),(483,188,610,343),(354,345,481,501),
                       (483,345,610,501),(343,500,473,646),(786,405,913,549)]:
   q=a[y0:y1,x0:x1,:3];sel=~used[y0:y1,x0:x1]
   q[sel]=[255,128,0] if packed else [0,0,0]
  # Remove entire caliper wordmark + dark outline, not only bright ink; use median adjacent
  # original unbranded caliper material on each packed channel.
  q=a[116:301,905:962,:3]
  if packed:
   fill=np.median(a[110:307,896:905,:3],axis=(0,1)).astype(np.uint8)
  else:fill=np.array([3,1,3],np.uint8)
  q[:]=fill
  # Actual tyre lettering ring only: preserve central original drilled brake disc, inner grooves,
  # outer tread and concentric source sidewall by radial medians of its own pixels.
  for ri in range(125,170):
   sel=(radius>=ri)&(radius<ri+1);a[sel,:3]=np.median(a[sel,:3],axis=0).astype(np.uint8)
  if packed:
   # The source roughness map also embosses a crest inside the central hub. Replace only
   # the small inner face by a smooth radial median, not the surrounding actual serrations.
   for ri in range(0,47):
    sel=(radius>=ri)&(radius<ri+1)
    if sel.any():a[sel,:3]=np.median(a[sel,:3],axis=0).astype(np.uint8)
  return a
 a=clean_hardware(maps[0]);amr=clean_hardware(maps[1],True)
 # Source transparent-insert RGB carries a duplicate of the original wheel/crest image under
 # alpha=0. Remove it before packing; sanitize every copy and all still-visible neutral inserts.
 thin=clean_hardware(maps[10]);thin[ maps[10][:,:,3]<10,:3]=[0,0,0]
 # Keep source control UI, replacing a tiny ambiguous red central symbol only with a neutral dot of its own color.
 cabin=maps[7].copy()
 q=cabin[634:651,451:470,:3];mask=(q[:,:,0]>60)&(q[:,:,0]>q[:,:,1]*1.6+10);q[mask]=[9,14,19]
 # Tiny lettering in the source top instrument bar cannot be verified brand-free. Retain the
 # generic red readout strip and all actual dials/figures below, neutralize only the label.
 q=cabin[71:80,383:430,:3];q[:]=[5,6,8];q[2:6,:17]=[150,9,13]
 # Replace no source instrument digits or physical panels. All visible body livery colors unchanged.
 body=maps[12][:,:,:3].copy();normal=maps[14][:,:,:3].copy();mr=maps[13][:,:,:3].copy()
 hardware=Image.new('RGBA',(1024,1024),(25,26,27,255));hardware_mr=Image.new('RGB',(1024,1024),(255,128,0))
 # Separate tiles with padding via a 2-pixel edge replicate, avoiding mip bleed. Original maps compressed
 # to 508px for secondary hardware only, source cabin & authored body remain full resolution.
 for k,raw in enumerate([a,maps[3],thin]):
  im=Image.fromarray(raw).resize((508,508),Image.Resampling.LANCZOS)
  arr=np.pad(np.asarray(im),((2,2),(2,2),(0,0)),mode='edge')
  hardware.paste(Image.fromarray(arr),((k%2)*512,(k//2)*512))
 for k,raw in enumerate([amr[:,:,:3],maps[4][:,:,:3],amr[:,:,:3]]):
  im=Image.fromarray(raw).resize((508,508),Image.Resampling.LANCZOS)
  hardware_mr.paste(Image.fromarray(np.pad(np.asarray(im),((2,2),(2,2),(0,0)),mode='edge')),((k%2)*512,(k//2)*512))
 cab=cabin[:,:,:3];cabnorm=Image.fromarray(maps[9][:,:,:3]).resize((512,512),Image.Resampling.LANCZOS)
 cabmr=Image.fromarray(maps[8][:,:,:3]).resize((256,256),Image.Resampling.LANCZOS)
 bodymr=Image.fromarray(mr);bodynorm=Image.fromarray(normal).resize((512,512),Image.Resampling.LANCZOS)
 # Exact original housing UV crop: the source color is near black. Normalize only the original
 # debranded housing albedo's luminance so a paid tint is actually visible; stock game tint of
 # (4,1,4) returns the original near-black. Keep the actual source MR crop and all geometry.
 x0,y0,x1,y1=CAL_CROP
 raw=a[y0:y1,x0:x1,:3].astype(float)
 luminance=raw@np.array([.2126,.7152,.0722]);neutral=np.rint(np.clip(200+.18*(luminance-3),0,255)).astype(np.uint8)
 cal=Image.fromarray(np.repeat(neutral[:,:,None],3,axis=2)).resize((128,512),Image.Resampling.LANCZOS)
 calmr=Image.fromarray(amr[y0:y1,x0:x1,:3]).resize((128,512),Image.Resampling.LANCZOS)
 output={'caliper_color':cal,'caliper_mr':calmr,'body_livery':Image.fromarray(body),'body_normal':bodynorm,'body_mr':bodymr,
         'cabin_color':Image.fromarray(cab),'cabin_normal':cabnorm,'cabin_mr':cabmr,'hardware_color':hardware,'hardware_mr':hardware_mr}
 # Actual source materials have no other logo in these maps; all maps are separately inspected.
 for key,img in output.items():img.save(out/(key+'.png'))
 Image.fromarray(a[:,:,:3]).save(out/'sanitized_source_hardware.png');Image.fromarray(amr[:,:,:3]).save(out/'sanitized_source_hardware_mr.png')
 return maps,output

def export(src,out):
 out=Path(out);out.mkdir(exist_ok=True,parents=True);src=Path(src)
 assert hashlib.sha256(src.read_bytes()).hexdigest()==SOURCE_SHA,'unexpected donor file'
 j,b,ps=gltf.prims(str(src));assert j['asset']['extras']['license'].startswith('CC-BY-4.0')
 maps,textures=atlas_maps(j,b,ps,out)
 allv=np.concatenate([p['v'] for p in ps]);scale=4.5*3.571428571/np.ptp(allv[:,2])
 source_centres=[];tyres=[]
 for p in ps:
  if p['node']==2:
   lab=islands(p)
   for l in TYRE:
    v=p['v'][p['f'][lab==l]].reshape(-1,3)
    source_centres.append((v.min(0)+v.max(0))/2);tyres.append(v)
 cen=np.mean(source_centres,axis=0)@R.T
 shift=np.array([-cen[0]*scale,-allv[:,1].min()*scale,-cen[2]*scale])
 transform=lambda v:(v@R.T)*scale+shift
 groups=collections.defaultdict(list);counts_source=[];deleted=[];wheel_meta={}
 for p in ps:
  node=p['node'];mat=p['mat'];v=p['v'];f=p['f'];lab=islands(p);attr=p['p']['attributes']
  N=unit(gltf.acc(j,b,attr['NORMAL']).astype(float)@np.linalg.inv(p['M'][:3,:3])@R.T)
  if 'TANGENT' in attr:
   ta=gltf.acc(j,b,attr['TANGENT']).astype(float);Tangent=np.c_[unit(ta[:,:3]@p['M'][:3,:3].T@R.T),ta[:,3]*np.sign(np.linalg.det(p['M'][:3,:3]))]
  else:Tangent=np.zeros((len(v),4))
  uv=gltf.acc(j,b,attr['TEXCOORD_0']).astype(float)
  tile=np.floor(uv.min(0)+1e-7);assert np.all(np.floor(uv+1e-7)==tile)
  uv-=tile;assert uv.min()>=0 and uv.max()<=1
  source_c=v[f].mean(1)
  color=sample(maps[[0,3,7,10,11,12][mat]],uv[f].mean(1))
  emission=sample(maps[5],uv[f].mean(1))[:,:3].max(1)>30 if mat==1 else np.zeros(len(f),bool)
  for l in np.unique(lab):
   mask=lab==l;t=v[f[mask]].reshape(-1,3);nc=transform(t);mc=t.mean(0);c=nc.mean(0);sz=np.ptp(t,axis=0);side='L' if c[0]<0 else 'R';corner=wheelname(c);n=mask.sum();pref='S';cat='X';role='';page='hardware';hx='ffffff'
   if node==2 and int(l) in BADGE:
    assert n==56;deleted.append((node,int(l),int(n),'exact original shield overlay'));continue
   if node==8:
    pref=PAINT_PANEL[int(l)];pref='O'+side if pref=='O' else pref
    cat='P';page='body';hx='ffffff'
   elif node==7:
    if l in (2,5,3):
     pref='O'+side if l in (2,5) else 'S';cat='G';role='glass'+str(l);page='flat';hx='000000'
     assert np.median(color[mask,3])==86
    elif l in (0,4):pref='QBF';cat='J';page='flat';hx='000000';assert np.median(color[mask,3])==86
    elif l in (1,6):pref='QBR';cat='V';page='flat';hx='ff0000'
    else:raise AssertionError((node,l))
   elif node==6:
    # Thin mesh inserts from the same donor material, source alpha varies by UV. Keep their visible
    # neutral gray texture hue and physical geometry; small holes are authored mesh/texture details.
    cat='K';pref='QBF' if mc[2]>1.8 else 'QBR' if mc[2]<-1.8 else 'S';page='hardware3'
   elif node==5:
    page='cabin';cat='I'
    if l in (1,53):pref='O'+side;role='upholstery'
    elif l in (9,49):role='upholstery'
    elif l in (3,12,38,54):role='cabintrim' # actual isolated decorative vent/trim housings
    elif l==51:pref='H' # true steering wheel rim; its binnacle and fixed column remain static
    else:pref='S'
   elif node in (2,3):
    if (node==2 and l in TYRE) or (abs(mc[0])>.90 and abs(mc[2])>1.25 and mc[1]<.85):
     pref='W'+corner;cat='M'
     if node==2 and l in TYRE:
      cat='T';lo=nc.min(0);hi=nc.max(0);wheel_meta[corner]=dict(c=((lo+hi)/2).tolist(),rad=float((hi[1]-lo[1])/2))
     elif (node==2 and l in MAIN_RIM) or (node==3 and l in (4,24)):role='rim'
     elif l in ROTOR[node]:cat='C';role='rotor'
     elif l in CAL_BODY[node]:pref='S';cat='C';role='caliper'+corner;page='caliper'
     elif l in CAL_BACK[node]:pref='S';cat='C';role='caliperback'+corner
    else:
     cat='K';pref='QBF' if mc[2]>1.8 else 'QBR' if mc[2]<-1.8 else 'S'
   elif node==4:
    page='hardware1';cat='K'
    if l in MIRROR:pref='O'+side;cat='X'
    elif mc[2]>1.65:pref='QBF'
    elif mc[2]<-1.65:pref='QBR'
    elif mc[2]<-.35 and np.median(uv[f[mask]].mean(1)[:,1])<.25:cat='E'
    else:pref='S'
   else:raise AssertionError(node)
   # Separate existing source emitter triangles in the exact source emissive map, not invented lights.
   masks=[(mask,pref,cat,role,page,hx)]
   if node==4 and (mask&emission).any():
    lum=mask&emission
    masks=[]
    for front in [True,False]:
     a=lum&(source_c[:,2]>0 if front else source_c[:,2]<=0)
     if a.any():masks.append((a,'QBF' if front else 'QBR','L' if front else 'R','','flat','f2f5ff' if front else 'b8101a'))
    if (mask&~lum).any():masks.append((mask&~lum,pref,cat,role,page,hx))
   for sel,pref1,cat1,role1,page1,hx1 in masks:
    if not sel.any():continue
    ff=f[sel];P=transform(v[ff]);nn=N[ff];uu=uv[ff];tt=Tangent[ff]
    # Source hardware atlas page tiles: original UV tile is normalized first, preserving UV exactly;
    # all UVs use the same affine tile scale/offset (no reprojecting).
    if page1=='hardware':uu=uu*(508/1024)+np.array([2/1024,2/1024])
    elif page1=='hardware1':uu=uu*(508/1024)+np.array([514/1024,2/1024])
    elif page1=='hardware3':uu=uu*(508/1024)+np.array([2/1024,514/1024])
    elif page1=='caliper':
     x0,y0,x1,y1=CAL_CROP;uu=(uu*1024-np.array([x0,y0]))/np.array([x1-x0,y1-y0]);assert uu.min()>=0 and uu.max()<=1
    # Original source thin material uses the exact original neutral gray texture color, below.
    # Preserve the source winding where it agrees with original normal; reversed faces only maintain
    # correct outward winding as in the existing NYD r63 adapter.
    flip=(np.cross(P[:,1]-P[:,0],P[:,2]-P[:,0])*nn.mean(1)).sum(1)<0
    P[flip]=P[flip][:,::-1];nn[flip]=nn[flip][:,::-1];uu[flip]=uu[flip][:,::-1];tt[flip]=tt[flip][:,::-1]
    # Preserve source position/normal/UV/tangent on every non-debadge triangle. No QEM, no added faces.
    key=(pref1,cat1,role1,page1,hx1)
    groups[key].append((P,nn,uu,tt,node, np.where(sel)[0]))
    counts_source.append([node,int(l),int(sel.sum()),list(key)])
 assert len(wheel_meta)==4
 meshes=[];tangents={};pages={};seq=collections.Counter();faceproof={};allsource=0
 # Group only genuine identical semantic panel, category, role and source material page; keep thin source
 # triangles separated. The source PBR atlas gets one texture/material per mesh as Roblox requires.
 for key,vals in groups.items():
  pref,cat,role,page,hx=key
  P,nn,uu,tt=[np.concatenate([x[i] for x in vals]) for i in range(4)]
  # Group page variants that share one hardware texture in separate groups only (no duplicate meshes).
  if page=='hardware3':realpage='hardware_alpha'
  elif page.startswith('hardware'):realpage='hardware'
  else:realpage=page
  for start in range(0,len(P),8800):
   stop=min(len(P),start+8800); p=P[start:stop].reshape(-1,3).astype(np.float32);n=nn[start:stop].reshape(-1,3).astype(np.float32);uv=uu[start:stop].reshape(-1,2).astype(np.float32);ta=tt[start:stop].reshape(-1,4).astype(np.float32)
   # Exact source attribute equality only, not approximate welding.
   attr=np.c_[p,n,uv,ta];_,idx,iv=np.unique(attr,axis=0,return_index=True,return_inverse=True)
   f=iv.reshape(-1,3).astype(np.uint32);v=p[idx];N=n[idx];U=uv[idx];T=ta[idx]
   seq[pref+cat]+=1
   if role.startswith('caliperback'):
    cc=role[11:];name=CAL_BACK_NAMES[cc]+f'_{hx}_caliperback'; assert len(P)==284
   elif role.startswith('caliper'):
    cc=role[7:];name=CAL_NAMES[cc]+f'_{hx}_caliper'; assert len(P)==616
   else:
    suf='_'+role if role and not role.startswith('glass') else ''
    name=(f'{pref}{cat}_{hx}' if pref.startswith('W') else f'{pref}{cat}{seq[pref+cat]:02d}_{hx}')+suf
    if name in pages:name+=f'_{seq[pref+cat]}'
   assert name not in pages,name
   sk=pref.startswith(('S','Q')) and not role.startswith('caliper')
   isatlas=realpage!='flat';meshes.append((name,v,f,N,hx,sk,U,isatlas))
   tangents[name]=T;pages[name]=realpage;faceproof[name]=len(f);allsource+=len(f)
 # REF is the existing invariant import scale marker, not a model detail.
 o=.1;rv=np.array([[o,0,0],[-o,0,0],[0,o,0],[0,-o,0],[0,0,o],[0,0,-o]],float)
 rf=np.array([[0,2,4],[2,1,4],[1,3,4],[3,0,4],[0,5,2],[2,5,1],[1,5,3],[3,5,0]])
 meshes.append(('REF',rv,rf,rv/o,'ffffff',False,None,False))
 assert allsource==42879-sum(q[2] for q in deleted),(allsource,deleted)
 # GLB exporter and lattice are existing NYD source pipeline.
 allp=np.concatenate([m[1] for m in meshes if m[0]!='REF']);xs,ys,zs=skin2.lattice(allp)
 dst=out/'r64_vxr_v3.glb';skin2.write(str(dst),meshes,xs,ys,zs,np.asarray(textures['body_livery']))
 g,blob=gltf.load(str(dst));blob=bytearray(blob)
 g['asset']['extras']=dict(j['asset']['extras'],modifications='semantic grouping of original triangles; original brand crest overlays removed, tire/caliper marks sanitized; source body/cabin color and PBR maps retained; NYD lattice skin2; fixed original livery; no newly modeled geometry')
 g['images'][0]['name']='body_livery'
 def addbytes(data):
  while len(blob)%4:blob.append(0)
  off=len(blob);blob.extend(data);g['bufferViews'].append({'buffer':0,'byteOffset':off,'byteLength':len(data)});return len(g['bufferViews'])-1
 def tex(key):
  buf=io.BytesIO();textures[key].save(buf,format='PNG')
  bi=addbytes(buf.getvalue());g['images'].append({'name':key,'mimeType':'image/png','bufferView':bi});g['textures'].append({'source':len(g['images'])-1,'sampler':0});return len(g['textures'])-1
 body_n=tex('body_normal');body_m=tex('body_mr');cab=tex('cabin_color');cab_n=tex('cabin_normal');cab_m=tex('cabin_mr');hw=tex('hardware_color');hw_m=tex('hardware_mr');cal_tex=tex('caliper_color');cal_m=tex('caliper_mr')
 g['materials'][0]={'name':'body_livery','doubleSided':True,'normalTexture':{'index':body_n},'occlusionTexture':{'index':body_m},'pbrMetallicRoughness':{'baseColorTexture':{'index':0},'metallicRoughnessTexture':{'index':body_m},'baseColorFactor':[1,1,1,1],'metallicFactor':1,'roughnessFactor':1}}
 mi_body=0
 mi_cab=len(g['materials']);g['materials'].append({'name':'cabin_atlas','doubleSided':True,'normalTexture':{'index':cab_n},'occlusionTexture':{'index':cab_m},'pbrMetallicRoughness':{'baseColorTexture':{'index':cab},'metallicRoughnessTexture':{'index':cab_m},'metallicFactor':1,'roughnessFactor':1}})
 mi_hw=len(g['materials']);g['materials'].append({'name':'hardware_atlas','doubleSided':True,'pbrMetallicRoughness':{'baseColorTexture':{'index':hw},'metallicRoughnessTexture':{'index':hw_m},'metallicFactor':1,'roughnessFactor':1}})
 # Source thin inserts share the same packed color/MR maps; only those actual 182 source
 # triangles use BLEND, preserving all authored alpha with no new texture resource.
 mi_alpha=len(g['materials']);g['materials'].append(dict(g['materials'][mi_hw],name='hardware_alpha',alphaMode='BLEND'))
 mi_cal=len(g['materials']);g['materials'].append({'name':'caliper_atlas','doubleSided':True,'pbrMetallicRoughness':{'baseColorTexture':{'index':cal_tex},'metallicRoughnessTexture':{'index':cal_m},'metallicFactor':1,'roughnessFactor':1}})
 # Front original black lens is precisely 86/255 opacity; retain dark optics behind it.
 # Rear lens is almost opaque true source red (area-weighted alpha 247.4/255).
 def lens(name,rgb,alpha):
  a=len(g['materials']);g['materials'].append({'name':name,'alphaMode':'BLEND','doubleSided':True,'pbrMetallicRoughness':{'baseColorFactor':[*rgb,alpha],'metallicFactor':0,'roughnessFactor':.12}});return a
 flens=lens('front_source_lens',[0,0,0],86/255)
 rlens=lens('rear_source_lens',[1,0,0],247.4/255)
 def emit(name):
  a=len(g['materials']);g['materials'].append({'name':name,'doubleSided':True,'emissiveFactor':[175/255,244/255,1],'pbrMetallicRoughness':{'baseColorFactor':[0,0,0,1],'metallicFactor':0,'roughnessFactor':.4}});return a
 femit=emit('front_source_emitters');remit=emit('rear_source_emitters')
 page_index={'body':mi_body,'cabin':mi_cab,'hardware':mi_hw,'hardware_alpha':mi_alpha,'caliper':mi_cal}
 for gm in g['meshes']:
  name=gm['name'];p=gm['primitives'][0];page=pages.get(name,'flat')
  if page in page_index:p['material']=page_index[page]
  elif name.startswith('QBFJ'):p['material']=flens
  elif name.startswith('QBRV'):p['material']=rlens
  elif name.startswith('QBFL'):p['material']=femit
  elif name.startswith('QBRR'):p['material']=remit
  if page in ('body','cabin'):
   a=tangents[name];assert np.isfinite(a).all() and np.all(abs(a[:,3])>.99)
   bi=addbytes(a.astype(np.float32).tobytes());g['bufferViews'][bi]['target']=34962
   g['accessors'].append({'bufferView':bi,'componentType':5126,'count':len(a),'type':'VEC4'});p['attributes']['TANGENT']=len(g['accessors'])-1
 for m in g['materials']:
  m['doubleSided']=True
  # Native offline parity for source cabin glazing only. Native runtime uses source measured alpha.
  v=m.get('pbrMetallicRoughness',{}).get('baseColorFactor')
  if v and v[:3]==[0.0,0.0,0.0] and m['name'].startswith('m'):v[3]=86/255;m['alphaMode']='BLEND'
 while len(blob)%4:blob.append(0)
 g['buffers'][0]['byteLength']=len(blob)
 raw=json.dumps(g,separators=(',',':')).encode();raw+=b' '*((-len(raw))%4)
 dst.write_bytes(struct.pack('<III',0x46546C67,2,12+8+len(raw)+8+len(blob))+struct.pack('<II',len(raw),0x4E4F534A)+raw+struct.pack('<II',len(blob),0x004E4942)+blob)
 # Source measured dimensions/hinges/wheel/steering. The rear connected shell deliberately has no fake boot.
 dim={'front':float(allp[:,2].min()),'rear':float(allp[:,2].max()),'width':float(np.ptp(allp[:,0])),'height':float(allp[:,1].max()),
      'axle':float(np.mean([abs(v['c'][2]) for v in wheel_meta.values()])),
      'rad':float(np.mean([v['rad'] for v in wheel_meta.values()])),
      'track':float(np.mean([abs(v['c'][0]) for v in wheel_meta.values()]))}
 doors={}
 for side in 'LR':
  a=np.concatenate([m[1] for m in meshes if m[0].startswith('O'+side)]);P=np.concatenate([m[1] for m in meshes if m[0].startswith('O'+side+'P')])
  z0=float(np.percentile(P[:,2],5));z1=float(np.percentile(P[:,2],97));front=P[P[:,2]<z0+.3]
  doors[side]={'x':float(np.median(front[:,0])),'y':float(np.median(front[:,1])),'z':z0,'z1':z1,'y0':float(a[:,1].min()),'y1':float(a[:,1].max())}
 helm=np.concatenate([m[1] for m in meshes if m[0].startswith('HI')]);c=(helm.min(0)+helm.max(0))/2
 _,axis=np.linalg.eigh(np.cov((helm-c).T));axis=axis[:,0];axis*=1 if axis[2]>=0 else -1
 radius=np.linalg.norm((helm-c)-np.outer((helm-c)@axis,axis),axis=1)
 def lamp(pref):
  vs=np.concatenate([m[1] for m in meshes if m[0].startswith(pref)])
  return [float(np.mean(abs(vs[:,0]))),float(np.mean(vs[:,1])),float(np.mean(vs[:,2]))]
 report={'id':'r64_vxr','source':j['asset']['extras'],'source_sha256':SOURCE_SHA,'sha256':hashlib.sha256(dst.read_bytes()).hexdigest(),'source_total':42879,'retained_triangles':allsource,'deleted_badge_triangles':deleted,'meshparts':len(meshes)-1,'meshes':faceproof,'pages':pages,
         'source_island_groups':counts_source,'grid':{k:[round(float(x),6) for x in v] for k,v in zip('xyz',(xs,ys,zs))},'dims':dim,'doors':doors,'wheels':wheel_meta,
         'steer':{'c':c.tolist(),'n':axis.tolist(),'r':float(np.percentile(radius,97))},'lamps':{'h':lamp('QBFL'),'t':lamp('QBRR')},
         'sourceGlass':{'transparency':169/255,'reflectance':.12},'sourceLenses':{'front':{'rgb':[0,0,0],'transparency':169/255},'rear':{'rgb':[255,0,0],'transparency':1-247.4/255}},'sourceEmitter':True,'sourceCaliperStock':[4,1,4],'fixedLivery':True,'workshop':{'upholstery':True,'cabintrim':True,'rim':True,'caliper':True,'aerotrim':False,'hood':False,'boot':False},
         'source_normal_and_uv_preserved':True,'scale':scale,'orientation':'source +Z nose; rotate Y pi and scale, no shape change; integer UV tiles normalized, hardware atlas affine mapping only'}
 (out/'r64_vxr_meta.json').write_text(json.dumps(report,indent=2));print(json.dumps({k:report[k] for k in ('id','sha256','retained_triangles','meshparts','dims','doors','steer','lamps')},indent=2))
if __name__=='__main__':export(*sys.argv[1:])
