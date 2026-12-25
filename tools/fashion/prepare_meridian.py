"""Prepare VORSAINE MERIDIAN 24 from pistolgripmedia CC BY 4.0 GMT source.
No models generated: isolate real watch only, articulate each existing source bracelet row rigidly,
remove source branded dial and three signature hour-hand dividers, recolour source textures/PBR.
Use existing NYD QEM for LODs. Source packaging never enters game.
Usage NYD_MESH_LIB=/tmp/mesh.so python tools/fashion/prepare_meridian.py batgirl-official.glb output/
"""
import collections,hashlib,io,json,os,re,struct,sys,copy
from pathlib import Path
import numpy as np
from PIL import Image,ImageDraw,ImageFont
from scipy.optimize import brentq
REPO=Path(os.environ.get('NYD_REPO_ROOT',str(Path(__file__).resolve().parents[2])))
if not (REPO/'tools/cars/r63_prepare.py').exists(): REPO=Path('/tmp/r63-cars-work')
sys.path.insert(0,str(REPO/'tools'));sys.path.insert(0,str(REPO/'tools/cars'))
import gltf
from r63_prepare import simplify
SOURCE=Path(sys.argv[1]);ROOT=Path(sys.argv[2]);ROOT.mkdir(exist_ok=True,parents=True)
SHA='b080bef5d13502d972fea6a9659b20b86c6ed7d0f5c16228db5b9c2d2b0de833'
assert hashlib.sha256(SOURCE.read_bytes()).hexdigest()==SHA
j,b,ps=gltf.prims(str(SOURCE));ps=[p for p in ps if any('GMT-Master II'in n and '126710BLNR'in n for n in p['names'])]
assert len(ps)==256 and sum(len(p['f']) for p in ps)==110598
P=np.linalg.inv(next(p['M'] for p in ps if 'Black dial' in p['names'][-2]))
# Convert actual posed source back to unposed watch millimetres. Original case remains unchanged.
for p in ps:
 p['v']=(np.c_[p['v'],np.ones(len(p['v']))]@P.T)[:,:3]
 M=(P@p['M'])[:3,:3]
 n=gltf.acc(j,b,p['p']['attributes']['NORMAL']).astype(float)@np.linalg.inv(M);n/=np.linalg.norm(n,axis=1,keepdims=True)
 p['n']=n;p['u']=gltf.acc(j,b,p['p']['attributes']['TEXCOORD_0']).astype(float) if 'TEXCOORD_0' in p['p']['attributes'] else np.zeros((len(p['v']),2))
row={}
for p in ps:
 n=p['names'][-2]; m=re.search(r'row (\d+) link 3',n)
 if m:
  v=p['v'];row[int(m[1])]=(v.max(0)+v.min(0))/2
assert len(row)==32
# Reference pattern: preserve longitudinal gap of each original row and use original oval path length.
# Monotonic orientation source centerline for both halves, with fixed first end-link and actual clasp.
ids=list(range(1,17));old=np.array([[abs(row[i][2]),row[i][1]] for i in ids]);oldcum=np.r_[0,np.cumsum(np.linalg.norm(np.diff(old,axis=0),axis=1))]
t=np.linspace(0,1,10001)[:,None]
def path(h):return (1-t)**3*old[0]+3*(1-t)**2*t*np.array([37.,-7.])+3*(1-t)*t*t*np.array([31.,-h+4.])+t**3*np.array([old[-1,0],-h])
h=brentq(lambda h:np.linalg.norm(np.diff(path(h),axis=0),axis=1).sum()-oldcum[-1],26,70)
curve=path(h);newcum=np.r_[0,np.cumsum(np.linalg.norm(np.diff(curve,axis=0),axis=1))];new=np.array([np.interp(oldcum,newcum,curve[:,i]) for i in range(2)]).T
# Rotate each source row around width X axis. Source and target tangent are calculated from original adjacent centers.
oldtan=np.gradient(old,axis=0);newtan=np.gradient(new,axis=0)
# keep first (actual end-link contact) exactly in source pose, final row follows original clasp plane/angle.
newtan[0]=oldtan[0];newtan[-1]=oldtan[-1]
delta=np.arctan2(newtan[:,1],newtan[:,0])-np.arctan2(oldtan[:,1],oldtan[:,0]);clasp_shift=-h-old[-1,1]
# Center aperture midway between source caseback and actual reposed clasp inner faces.
cy=(-3.4+(-25.85+clasp_shift))/2;S=.025
R=np.array([[0,0,-1],[1,0,0],[0,-1,0]],float);assert np.linalg.det(R)>0
chunks=[];moved=[];dropped=[]
for p in ps:
 n=p['names'][-2];v=p['v'].copy();N=p['n'].copy();f=p['f'];u=p['u'];mat=p['mat']
 if 'Mercedes sector divider' in n:dropped.append((n,len(f)));continue
 m=re.search(r'row (\d+) link (\d+)',n)
 if m:
  rid,link=map(int,m.groups());i=(rid-1 if rid<=16 else 38-rid);sg=-1 if rid<=16 else 1
  assert 0<=i<16
  pivot=row[rid];newpivot=np.array([pivot[0],new[i,1],sg*new[i,0]])
  # In (abs(z), y) plane, rotate the whole row about its original center; each link unchanged.
  ang=delta[i];c,s=np.cos(ang),np.sin(ang)
  Z=(v[:,2]-pivot[2])*sg;Y=v[:,1]-pivot[1];v[:,2]=newpivot[2]+sg*(c*Z-s*Y);v[:,1]=newpivot[1]+s*Z+c*Y
  Z=N[:,2].copy()*sg;Y=N[:,1].copy();N[:,2]=sg*(c*Z-s*Y);N[:,1]=s*Z+c*Y
  moved.append([rid,link,n,float(ang),float(newpivot[1]),float(newpivot[2])])
 elif 'clasp' in n.lower():v[:,1]+=clasp_shift
 v[:,1]-=cy;v=v@R.T*S;N=N@R.T
 role={1:'dark',7:'polished',8:'brushed',9:'markers',10:'bezel',11:'dial',12:'accent',13:'crystal',14:'date',15:'crystal'}[mat]
 # Distinct darker hands and contrasting center links, preserving all their source geometry.
 if mat==7 and any(x in n for x in ('Minute sword','hour hand','hour roundel','Central seconds','Hand pinion','GMT arrowhead')):role='hands'
 if mat==9 and any(x in n for x in ('strip','roundel','dot','arrowhead')):role='handlume'
 if mat==7 and ('row 'in n or 'Polished end-link center'in n):role='centerlinks'
 chunks.append((role,n,v,f,N,u))
assert len(moved)==160 and len(dropped)==3
# Measure actual wrist aperture in final geometry, central section, excluding no visible pieces.
def ray(tri,axis,p):
 oth=[i for i in range(3) if i!=axis];q=tri[:,:,oth];a=q[:,0];D=q[:,1]-a;E=q[:,2]-a;P=np.array(p)[oth]-a;det=D[:,0]*E[:,1]-D[:,1]*E[:,0];valid=np.abs(det)>1e-10;det=np.where(valid,det,1.)
 u=(P[:,0]*E[:,1]-P[:,1]*E[:,0])/det;v=(D[:,0]*P[:,1]-D[:,1]*P[:,0])/det;hit=valid&(u>=-1e-6)&(v>=-1e-6)&(u+v<=1.000001)
 return np.sort((tri[:,0,axis]+u*(tri[:,1,axis]-tri[:,0,axis])+v*(tri[:,2,axis]-tri[:,0,axis]))[hit])
def aperture(tri):
 ax=[];az=[]
 for Y in np.linspace(-.14,.14,7):
  for Z in [-.04,-.02,0,.02,.04]:
   q=ray(tri,0,[0,Y,Z]);p=q[q>0];n=q[q<0]
   if len(p) and len(n):ax.append(2*min(p[0],-n[-1]))
  for X in [-.04,-.02,0,.02,.04]:
   q=ray(tri,2,[X,Y,0]);p=q[q>0];n=q[q<0]
   if len(p) and len(n):az.append(2*min(p[0],-n[-1]))
 assert len(ax)>20 and len(az)>20
 return float(np.percentile(ax,10)),float(np.percentile(az,10)),len(ax),len(az)
original_aperture=aperture(np.concatenate([v[f] for _,_,v,f,_,_ in chunks]));print('original reposed aperture:',original_aperture,'clasp shift',clasp_shift,flush=True)
# Sanitize original source textures (existing UVs and markings). Full source brand text removed.
def decode(i):
 im=j['images'][j['textures'][i]['source']];bv=j['bufferViews'][im['bufferView']];o=bv.get('byteOffset',0);return Image.open(io.BytesIO(b[o:o+bv['byteLength']])).convert('RGB')
a=np.array(decode(3));yy,xx=np.mgrid[:1024,:1024];lum=(a.mean(2)>125).astype(float);# smooth antialiased glyph version from original brightness
base=np.where(yy<512,22.,75.);lum=np.clip((a.mean(2)-base)/(229-base),0,1)
color=np.zeros_like(a,float);color[:512]=[22,29,39];color[512:]=[100,35,48];light=np.array([228,216,185]);bezel=Image.fromarray(np.uint8(np.clip(color*(1-lum[...,None])+light*lum[...,None],0,255)))
a=np.array(decode(4));lum=np.clip((a.mean(2)-23)/205,0,1);rad=np.hypot(xx-512,yy-512)
# Retain only original outer minute tick ring; source real brand and every inscription discarded.
lum[rad<449]=0;lum[948:975,444:580]=0
# Distinct ice-silver sunray dial from original plain dial UV; no generated visible meshes/textural trademarks.
phi=np.arctan2(yy-512,xx-512);sheen=np.cos(phi*2.0)*12+np.cos(phi*7.0)*1.5
base=np.stack([169+sheen,183+sheen,192+sheen],axis=-1);dark=np.array([27,38,53]);dial=Image.fromarray(np.uint8(np.clip(base*(1-lum[...,None])+dark*lum[...,None],0,255)))
d=ImageDraw.Draw(dial);font='/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf';bold='/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf'
def txt(y,text,size,color,f=font):
 q=ImageFont.truetype(f,size);bb=d.textbbox((0,0),text,font=q);d.text(((1024-(bb[2]-bb[0]))/2,y),text,font=q,fill=color)
# original distinct angular brand mark, not a crown replica
c=(99,38,54);d.line([(487,299),(512,320),(537,299)],fill=c,width=6);d.line([(499,299),(512,311),(525,299)],fill=c,width=4)
txt(350,'V O R S A I N E',37,(29,43,60),bold);txt(654,'M E R I D I A N  2 4',22,(92,36,49),bold);txt(692,'D U A L   T I M E',16,(40,54,67));date=decode(5)
for name,img in [('meridian_bezel',bezel),('meridian_dial',dial),('meridian_date',date)]:img.save(ROOT/(name+'.png'))
def pbr(name,col,m,r):return dict(name=name,pbrMetallicRoughness=dict(baseColorFactor=[*col,1],metallicFactor=m,roughnessFactor=r))
def texmat(name,k,m,r):return dict(name=name,pbrMetallicRoughness=dict(baseColorFactor=[1,1,1,1],baseColorTexture=dict(index=k),metallicFactor=m,roughnessFactor=r))
materials={
 'dark':pbr('Graphite recess',[.09,.10,.12],.8,.31), 'polished':pbr('Mirror polished steel',[.52,.58,.64],.91,.20),
 'brushed':pbr('Satin titanium',[.32,.37,.44],.85,.32),'centerlinks':pbr('Warm champagne links',[.49,.38,.26],.94,.20),
 'markers':pbr('Gunmetal hour inlays',[.08,.12,.17],.25,.25),'hands':pbr('Blued steel hands',[.09,.15,.23],.82,.22),'handlume':pbr('Ice lume accents',[.75,.80,.85],.14,.26),
 'accent':pbr('Meridian burgundy GMT hand',[.45,.07,.095],.5,.25), 'bezel':texmat('Oxblood graphite 24-hour ceramic',0,.23,.26),'dial':texmat('Ice silver sunray dial',1,.21,.38),'date':texmat('Date aperture',2,0,.31),
 'crystal':dict(name='Sapphire crystal and magnifier',alphaMode='BLEND',doubleSided=True,pbrMetallicRoughness=dict(baseColorFactor=[.82,.94,1,.045],metallicFactor=0,roughnessFactor=.10),extensions={'KHR_materials_transmission':{'transmissionFactor':.97},'KHR_materials_ior':{'ior':1.45}})}
def budget(role,n,k,world):
 if 'row 'in n: return min(k,64 if (not world or ' link 3_' in n) else 40) # preserve central link edge; lateral rows cheaper
 if 'bezel edge scallops'in n:return min(k,1152 if world else 1728)
 if 'Crown fluting'in n:return min(k,16 if world else 24)
 if role in ('bezel','dial','date'):return k # preserve source UVs exactly; QEM can scramble printed numerals
 if role=='crystal':return min(k,160 if world else 280)
 # Preserve case silhouette and actual index/hands shapes.
 if any(s in n for s in ('Polished flanks','caseback','retaining ring','rehaut','Winding crown','Winding stem')):return min(k,180 if world else 360)
 if 'index'in n or 'hour plot'in n or 'roundel'in n or 'dot'in n or 'pinion'in n:return min(k,40 if world else 64)
 return min(k,56 if world else 96)
def export(out,world):
 G={'asset':{'version':'2.0','generator':'NYD existing source wrist articulation and QEM','extras':dict(j['asset']['extras'],modifications='Only source watch, no packaging. Rigid articulation of 160 genuine original bracelet links and translation of original clasp; original case unchanged, three signature hour hand dividers removed; new distinct VORSAINE MERIDIAN 24 ice silver dial, graphite/oxblood bezel, champagne/titanium bracelet and blued hand materials; original UVs/ticks/date retained; all third-party branding discarded; QEM LOD; .2 REF.')},'scene':0,'scenes':[{'nodes':[]}],'nodes':[],'meshes':[],'materials':[],'accessors':[],'bufferViews':[],'buffers':[],'extensionsUsed':['KHR_materials_transmission','KHR_materials_ior']}
 B=bytearray()
 def view(raw,target=None):
  while len(B)%4:B.append(0)
  o=len(B);B.extend(raw);k=len(G['bufferViews']);r={'buffer':0,'byteOffset':o,'byteLength':len(raw)}
  if target:r['target']=target
  G['bufferViews'].append(r);return k
 def acc(v,ctype,typ,target=None,mm=False):
  r={'bufferView':view(np.ascontiguousarray(v).tobytes(),target),'componentType':ctype,'count':len(v),'type':typ}
  if mm:r.update(min=v.min(0).tolist(),max=v.max(0).tolist())
  i=len(G['accessors']);G['accessors'].append(r);return i
 G['images']=[];G['textures']=[];G['samplers']=[{'magFilter':9729,'minFilter':9987,'wrapS':33071,'wrapT':33071}]
 for k,(name,img) in enumerate([('source_bezel_distinct',bezel),('source_dial_distinct',dial),('source_date',date)]):
  im=img.resize((512,512),Image.Resampling.LANCZOS) if world and k<2 else img;buf=io.BytesIO();im.save(buf,format='PNG');G['images'].append({'name':name,'mimeType':'image/png','bufferView':view(buf.getvalue())});G['textures'].append({'source':k,'sampler':0})
 groups=collections.defaultdict(list);counts={};tris=[]
 for role,n,v,f,N,u in chunks:
  target=budget(role,n,len(f),world)
  if target<len(f):
   tv,nt,ut,_=simplify(v[f],N[f],u[f],np.zeros(len(f),np.int32),target,'P');v=tv.reshape(-1,3);N=nt.reshape(-1,3);u=ut.reshape(-1,2);f=np.arange(len(v)).reshape(-1,3)
  assert len(f)>0,(role,n)
  tris.append(v[f]);groups[role].append((v,f,N,u))
 for role,items in groups.items():
  vs=[];fs=[];ns=[];us=[];k=0
  for v,f,N,u in items:vs.append(v);fs.append(f+k);ns.append(N);us.append(u);k+=len(v)
  v=np.concatenate(vs);f=np.concatenate(fs);N=np.concatenate(ns);u=np.concatenate(us)
  # Share exact source-pose, normal and UV vertices to reduce bytes; role boundaries never welded.
  i=np.c_[np.round(v*1e6),np.round(N*1e5),np.round(u*1e6)];_,first,iv=np.unique(i,axis=0,return_inverse=True,return_index=True);v=v[first];N=N[first];u=u[first];f=iv[f]
  f=f[(f[:,0]!=f[:,1])&(f[:,1]!=f[:,2])&(f[:,0]!=f[:,2])]
  area=np.linalg.norm(np.cross(v[f[:,1]]-v[f[:,0]],v[f[:,2]]-v[f[:,0]]),axis=1);f=f[area>1e-12]
  m=len(G['materials']);G['materials'].append(materials[role]);prefix='glass' if role=='crystal' else ('dial' if role in ('dial','bezel','date','markers','hands','handlume','accent') else 'metal')
  for piece,start in enumerate(range(0,len(f),8800)):
   F=f[start:start+8800];q=np.unique(F);remap=np.full(len(v),-1);remap[q]=np.arange(len(q));F=remap[F]
   name='W_glass_01_d4f1ff' if role=='crystal' else f'W_{prefix}_{m+1:02d}_{role}'+(f'_{piece+1}' if len(f)>8800 else '')
   attrs={'POSITION':acc(v[q].astype(np.float32),5126,'VEC3',34962,True),'NORMAL':acc(N[q].astype(np.float32),5126,'VEC3',34962),'TEXCOORD_0':acc(u[q].astype(np.float32),5126,'VEC2',34962)};ix=acc(F.astype(np.uint32).reshape(-1),5125,'SCALAR',34963)
   G['meshes'].append({'name':name,'primitives':[{'attributes':attrs,'indices':ix,'material':m}]});G['nodes'].append({'name':name,'mesh':len(G['meshes'])-1});G['scenes'][0]['nodes'].append(len(G['nodes'])-1);counts[name]=len(F)
 o=.1;v=np.array([[o,0,0],[-o,0,0],[0,o,0],[0,-o,0],[0,0,o],[0,0,-o]],np.float32);f=np.array([[0,2,4],[2,1,4],[1,3,4],[3,0,4],[0,3,5],[3,1,5],[1,2,5],[2,0,5]],np.uint32)
 G['meshes'].append({'name':'REF','primitives':[{'attributes':{'POSITION':acc(v,5126,'VEC3',34962,True),'NORMAL':acc(v/o,5126,'VEC3',34962)},'indices':acc(f.reshape(-1),5125,'SCALAR',34963)}]});G['nodes'].append({'name':'REF','mesh':len(G['meshes'])-1});G['scenes'][0]['nodes'].append(len(G['nodes'])-1)
 while len(B)%4:B.append(0)
 G['buffers'].append({'byteLength':len(B)});js=json.dumps(G,separators=(',',':'),ensure_ascii=False).encode();js+=b' '*((-len(js))%4);data=struct.pack('<III',0x46546C67,2,12+8+len(js)+8+len(B))+struct.pack('<II',len(js),0x4E4F534A)+js+struct.pack('<II',len(B),0x004E4942)+B;Path(out).write_bytes(data)
 return {'file':Path(out).name,'sha256':hashlib.sha256(data).hexdigest(),'triangles':sum(counts.values()),'meshparts':counts,'aperture':aperture(np.concatenate([q['v'][q['f']] for q in gltf.prims(str(out))[2] if q['names'][-1]!='REF']))}
macro=export(ROOT/'fashion_watch_meridian.glb',False);world=export(ROOT/'fashion_watch_meridian_world.glb',True)
meta={'source':j['asset']['extras'],'source_sha256':SHA,'source_watch_triangles':110598,'source_watch_primitives':256,'articulated_links':moved,'removed_signature':dropped,'clasp_shift_mm':clasp_shift,'scale_studs_per_mm':S,'aperture_center_source_y_mm':cy,'aperture_x':min(macro['aperture'][0],world['aperture'][0]),'aperture_z':min(macro['aperture'][1],world['aperture'][1]),'source_clasp':True,'macro':macro,'world':world}
(ROOT/'meridian_meta.json').write_text(json.dumps(meta,indent=2));print(json.dumps({k:v for k,v in meta.items() if k!='articulated_links'},indent=2))
