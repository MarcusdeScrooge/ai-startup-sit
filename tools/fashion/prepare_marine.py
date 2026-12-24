"""NYD: artisanal source watch bracelet articulation and debranding. No visible geometry generated.
Source: Invicta Watch by Víctor Hernández, CC BY 4.0, exact Objaverse GLB (verified SHA).
Usage: NYD_MESH_LIB=/tmp/mesh.so python tools/fashion/prepare_marine.py invicta.glb out/
Build existing QEM library: cc -O3 -shared -fPIC tools/cars/mesh.c -o /tmp/mesh.so -lm
No sourced assets are downloaded automatically.
Rigid articulation of existing loose component meshes; source case/indices/hands unchanged.
Only .2 REF marker generated, for established NYD import calibration.
"""
import collections,hashlib,io,json,os,struct,sys
from pathlib import Path
import numpy as np
from PIL import Image,ImageDraw,ImageFont
from scipy.sparse import coo_matrix
from scipy.sparse.csgraph import connected_components
from scipy.optimize import brentq
REPO=Path(os.environ.get('NYD_REPO_ROOT',str(Path(__file__).resolve().parents[2])))
sys.path.insert(0,str(REPO/'tools'));sys.path.insert(0,str(REPO/'tools/cars'))
import gltf
from r63_prepare import simplify
SOURCE=Path(sys.argv[1]) if len(sys.argv)>1 else Path(__file__).resolve().with_name('invicta.glb')
ROOT=Path(sys.argv[2]) if len(sys.argv)>2 else SOURCE.parent
ROOT.mkdir(exist_ok=True,parents=True)
EXPECTED='0087e136c227b1d8882bc0d3431c95f00377b588ead52eeb310352225831ee0a'
assert hashlib.sha256(SOURCE.read_bytes()).hexdigest()==EXPECTED
j,blob,ps=gltf.prims(str(SOURCE))
# Source millimetres: width along X, bracelet lies along +/- Z, dial front +Y.
# Articulate existing links along two mirrored cubic paths; no links added, no mesh scaled/rubber warped.
# Outer row spacing is adjusted slightly to meet at the existing terminal central link seam,
# rather than invent a clasp (source model has no clasp).
s0=24.0
end=79.327
L=end-s0
T0=np.linspace(0,1,10001)[:,None]
def path(bottom,t=T0):
 return (1-t)**3*np.array([s0,-2.4])+3*(1-t)**2*t*np.array([26.,-2.4])+3*(1-t)*t*t*np.array([26.,bottom])+t**3*np.array([0.,bottom])
def length(bottom): return np.linalg.norm(np.diff(path(bottom),axis=0),axis=1).sum()
bot=brentq(lambda y:length(y)-L,-70.,-20.)
curve=path(bot)
cum=np.r_[0,np.cumsum(np.linalg.norm(np.diff(curve,axis=0),axis=1))]
der=np.gradient(curve,axis=0);der/=np.linalg.norm(der,axis=1)[:,None]
center_y=(-5.476+bot+1.5)/2.
S=.025 # mm to NYD studs, aperture measured after articulation
# Game convention: X around bracelet length, Y wrist long axis, dial front -Z.
R=np.array([[0,0,-1],[1,0,0],[0,-1,0]],float)
assert np.linalg.det(R)>0
def components(v,f):
 _,iv=np.unique(np.round(v/1e-6).astype(np.int64),axis=0,return_inverse=True)
 ff=iv[f];u=np.r_[ff[:,0],ff[:,1],ff[:,2]];t=np.r_[ff[:,1],ff[:,2],ff[:,0]]
 g=coo_matrix((np.ones(len(u)),(u,t)),shape=(iv.max()+1,iv.max()+1)).tocsr()
 _,labels=connected_components(g,directed=False);return labels[ff[:,0]]
def orient(v,n,sgn,s,old_z):
 # Arc map centre and orthonormal basis. Local y is outward, local z is along the run.
 at=np.array([np.interp(s,cum,curve[:,i]) for i in range(2)])
 dz,dy=[np.interp(s,cum,der[:,i]) for i in range(2)]
 cs=np.hypot(dz,dy);dz/=cs;dy/=cs
 Y=v[:,1]+2.4;Z=v[:,2]*sgn-old_z
 v=v.copy();n=n.copy();old_y=n[:,1].copy();old_z_n=n[:,2]*sgn
 v[:,1]=at[1]+Y*dz+Z*dy;v[:,2]=(at[0]-Y*dy+Z*dz)*sgn
 n[:,1]=old_y*dz+old_z_n*dy;n[:,2]=(-old_y*dy+old_z_n*dz)*sgn
 return v,n
# Existing source dial+bezel atlas (same image and original ticks). Replace only branding and palette.
bv=j['bufferViews'][j['images'][0]['bufferView']];off=bv.get('byteOffset',0)
src_img=Image.open(io.BytesIO(blob[off:off+bv['byteLength']])).convert('RGB')
assert src_img.size==(1024,1024)
# Original image is vertically flipped relative to text readout; normalize only editing orientation.
img=src_img.transpose(Image.Transpose.FLIP_TOP_BOTTOM);a=np.array(img);yy,xx=np.mgrid[:1024,:1024]
r=np.hypot(xx-512,yy-511);lum=a.mean(2)/255.
# Dark blue-green ceramic bezel, subtly different midnight-blue face, copper contrast quarter accents.
inside=r<330
# Clear only the original printed brand/specification ink before recolouring, so there is no rectangular patch.
lum[300:406,390:635]=0
lum[633:751,390:635]=0
dark=np.zeros(a.shape,float);dark[inside]=[8,25,38];dark[~inside]=[12,51,58]
light=np.zeros(a.shape,float);light[inside]=[225,233,215];light[~inside]=[217,224,205]
# The existing outer hash markers are retained, four cardinal hour positions use a distinct warm contrast.
card=((xx<132)|(xx>892))&(abs(yy-511)<43)
# Only whole broad quarter markers and the original triangular pip, not parts of numeral glyphs.
card|=(yy<105)&(abs(xx-512)<75)
light[card&(r>365)]=[206,162,94]
# subtle radial hue within existing face only, no procedural/added geometry.
dark[inside]+=((np.clip(1.-r[inside]/330,0,1)*5)[:,None])*np.array([.4,.85,1.5])
new=np.uint8(np.clip(dark*(1-lum[...,None])+light*lum[...,None],0,255));img=Image.fromarray(new)
d=ImageDraw.Draw(img)
# Remove original Invicta wing and wordmark + all original boilerplate text,
# matching surrounding source palette before writing fictional distinct signature.

font='/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf';bold='/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf'
def centered(y,txt,size,col,f=font):
 q=ImageFont.truetype(f,size);bb=d.textbbox((0,0),txt,font=q);d.text(((1024-(bb[2]-bb[0]))/2,y),txt,font=q,fill=col)
centered(322,'V O R S A I N E',25,(218,224,206),bold)
centered(648,'M A R I N E    /    0 1',17,(202,162,99),font)
# Small independent angular monogram; no real-world brand resemblance.
d.line([(487,370),(512,391),(537,370)],fill=(202,162,99),width=4)
d.line([(499,369),(512,380),(525,369)],fill=(202,162,99),width=3)
img=img.transpose(Image.Transpose.FLIP_TOP_BOTTOM)
img.save(ROOT/'invicta_distinct_atlas.png')
def atlas_bytes(size):
 x=img if size==1024 else img.resize((size,size),Image.Resampling.LANCZOS)
 b=io.BytesIO();x.save(b,format='PNG');return b.getvalue()
# Source components classify only pre-existing case, links, dial, crystal and hands.
chunks=[]
moved=[]
for p in ps:
 name=p['matname'];v=p['v']*1000.;f=p['f'];attrs=p['p']['attributes']
 n=gltf.acc(j,blob,attrs['NORMAL']).astype(float)@np.linalg.inv(p['M'][:3,:3])
 n/=np.linalg.norm(n,axis=1,keepdims=True)
 u=gltf.acc(j,blob,attrs['TEXCOORD_0']).astype(float)
 labs=components(v,f)
 for k in sorted(np.unique(labs)):
  F=f[labs==k];idx=np.unique(F);remap=np.full(len(v),-1);remap[idx]=np.arange(len(idx))
  V=v[idx].copy();N=n[idx].copy();U=u[idx].copy();F=remap[F]
  lo=V.min(0);hi=V.max(0);mid=(lo+hi)/2
  role={'Material.004':'polished','Material.003':'brushed','Material.001':'case','Material.002':'dial','Material.000':'glass'}[name]
  if name=='Material.002':role='bezel' if k==0 else 'dial'
  if name=='Material.001' and 2<=k<=17:role='markers'
  if name in ('Material.004','Material.003') and len(F)==76:
   sg=1 if mid[2]>0 else -1
   old_z=abs(mid[2])
   # Center end links stay at the case's own lugs; remaining ordinary links articulate.
   if old_z>27:
    extra=0.
    if name=='Material.003':
     # Existing 5 outer lateral links each side; distribute original stagger at the closure.
     extra=np.clip((old_z-29.07)/(70.88-29.07),0,1)*3.45
    s=old_z-s0+extra
    V,N=orient(V,N,sg,s,old_z)
    moved.append((name,int(k),old_z,s,sg))
  # Translate to the actual aperture origin and orient wrist according to existing prepare_watch.py.
  V[:,1]-=center_y;V=V@R.T*S;N=N@R.T
  chunks.append((role,name,int(k),V,F,N,U))
assert len(moved)==30,moved
# Inner opening measured on actual triangle mesh (axis-crossing rays at several axial stations).
def ray_values(tri,axis,p):
 oth=[i for i in range(3) if i!=axis];q=tri[:,:,oth];a=q[:,0];D=q[:,1]-a;E=q[:,2]-a;P=np.array(p)[oth]-a;det=D[:,0]*E[:,1]-D[:,1]*E[:,0]
 valid=np.abs(det)>1e-9;det=np.where(valid,det,1.)
 u=(P[:,0]*E[:,1]-P[:,1]*E[:,0])/det;v=(D[:,0]*P[:,1]-D[:,1]*P[:,0])/det
 hit=valid&(u>=-1e-6)&(v>=-1e-6)&(u+v<=1.000001)
 val=tri[:,0,axis]+u*(tri[:,1,axis]-tri[:,0,axis])+v*(tri[:,2,axis]-tri[:,0,axis])
 return np.sort(val[hit])
tri=np.concatenate([v[f] for _,_,_,v,f,_,_ in chunks])
open_x=[];open_z=[]
for Y in np.linspace(-.17,.17,9):
 for Z in [-.04,-.02,0,.02,.04]:
  q=ray_values(tri,0,[0,Y,Z]);p=q[q>0];n=q[q<0]
  if len(p) and len(n):open_x.append(2*min(p[0],-n[-1]))
 for X in [-.04,-.02,0,.02,.04]:
  q=ray_values(tri,2,[X,Y,0]);p=q[q>0];n=q[q<0]
  if len(p) and len(n):open_z.append(2*min(p[0],-n[-1]))
print('aperture X/Z sample',open_x,open_z)
assert open_x and open_z
# Conservative 10th percentile clear opening measured at the wrist central area (source link seam may not hit).
apx=float(np.percentile(open_x,10));apz=float(np.percentile(open_z,10))
assert .75<apx<1.6 and .7<apz<1.5,(apx,apz)
# Explicit PBR categories. All marker and case shapes originate in source.
materials={
 'polished':dict(name='Vorsaine polished steel',pbrMetallicRoughness=dict(baseColorFactor=[.65,.69,.73,1],metallicFactor=.92,roughnessFactor=.22)),
 'brushed':dict(name='Vorsaine brushed titanium',pbrMetallicRoughness=dict(baseColorFactor=[.36,.41,.47,1],metallicFactor=.85,roughnessFactor=.39)),
 'case':dict(name='Vorsaine satin case',pbrMetallicRoughness=dict(baseColorFactor=[.48,.53,.58,1],metallicFactor=.87,roughnessFactor=.31)),
 'markers':dict(name='Vorsaine ceramic lume',pbrMetallicRoughness=dict(baseColorFactor=[.77,.84,.72,1],metallicFactor=.20,roughnessFactor=.31)),
 'dial':dict(name='Vorsaine marine dial',pbrMetallicRoughness=dict(baseColorFactor=[1,1,1,1],baseColorTexture=dict(index=0),metallicFactor=.18,roughnessFactor=.42)),
 'bezel':dict(name='Vorsaine teal ceramic',pbrMetallicRoughness=dict(baseColorFactor=[1,1,1,1],baseColorTexture=dict(index=0),metallicFactor=.25,roughnessFactor=.25)),
 'glass':dict(name='Sapphire crystal',alphaMode='BLEND',doubleSided=True,pbrMetallicRoughness=dict(baseColorFactor=[.82,.94,1,.08],metallicFactor=0,roughnessFactor=.11),extensions={'KHR_materials_transmission':{'transmissionFactor':.96},'KHR_materials_ior':{'ior':1.45}})
}
def export(out,world):
 G={'asset':{'version':'2.0','generator':'NYD existing source wrist articulation','extras':dict(j['asset']['extras'],modifications='Rigid articulation of 30 original bracelet links; original geometry preserved, distinctive VORSAINE marine palette and signature replacing all original dial branding, original crystal corrected to transparent PBR; source has no clasp, closed bracelet seam uses existing terminal links; optional source QEM for world; REF scale marker.')},'scene':0,'scenes':[{'nodes':[]}],'nodes':[],'meshes':[],'materials':[],'accessors':[],'bufferViews':[],'buffers':[],'extensionsUsed':['KHR_materials_transmission','KHR_materials_ior']}
 B=bytearray()
 def view(raw,target=None):
  while len(B)%4:B.append(0)
  off=len(B);B.extend(raw);k=len(G['bufferViews']);r={'buffer':0,'byteOffset':off,'byteLength':len(raw)}
  if target:r['target']=target
  G['bufferViews'].append(r);return k
 def acc(v,ctype,typ,target=None,mm=False):
  r={'bufferView':view(np.ascontiguousarray(v).tobytes(),target),'componentType':ctype,'count':len(v),'type':typ}
  if mm:r.update(min=v.min(0).tolist(),max=v.max(0).tolist())
  i=len(G['accessors']);G['accessors'].append(r);return i
 tex=atlas_bytes(512 if world else 1024);G['images']=[{'name':'source_dial_sanitized','mimeType':'image/png','bufferView':view(tex)}]
 G['samplers']=[{'magFilter':9729,'minFilter':9987,'wrapS':33071,'wrapT':33071}]
 G['textures']=[{'source':0,'sampler':0}]
 groups=collections.defaultdict(list);counts={}
 for role,mat,k,v,f,n,u in chunks:
  # Source QEM only on complicated metal bezel and small round index cylinders.
  if world:
   target=1600 if mat=='Material.004' and k==0 else (64 if role=='markers' and len(f)>180 else (220 if role=='case' and len(f)>300 else len(f)))
   if target<len(f):
    vt,nt,ut,_=simplify(v[f],n[f],u[f],np.zeros(len(f),np.int32),target,'P')
    v=vt.reshape(-1,3);n=nt.reshape(-1,3);u=ut.reshape(-1,2);f=np.arange(len(v)).reshape(-1,3)
  groups[role].append((v,f,n,u))
 for role,items in groups.items():
  vs=[];fs=[];ns=[];us=[];k=0
  for v,f,n,u in items:vs.append(v);fs.append(f+k);ns.append(n);us.append(u);k+=len(v)
  v=np.concatenate(vs);f=np.concatenate(fs);n=np.concatenate(ns);u=np.concatenate(us)
  assert len(f)<9000
  m=len(G['materials']);G['materials'].append(materials[role])
  name='W_glass_01_d4f1ff' if role=='glass' else f'W_{("metal" if role in ("polished","brushed","case") else "dial")}_{m+1:02d}_{role}'
  attrs={'POSITION':acc(v.astype(np.float32),5126,'VEC3',34962,True),'NORMAL':acc(n.astype(np.float32),5126,'VEC3',34962),'TEXCOORD_0':acc(u.astype(np.float32),5126,'VEC2',34962)}
  ix=acc(f.astype(np.uint32).reshape(-1),5125,'SCALAR',34963)
  G['meshes'].append({'name':name,'primitives':[{'attributes':attrs,'indices':ix,'material':m}]})
  G['nodes'].append({'name':name,'mesh':len(G['meshes'])-1});G['scenes'][0]['nodes'].append(len(G['nodes'])-1);counts[name]=len(f)
 # Exact hidden .2-scale REF octahedron marker, no fabricated wearable component.
 o=.1;v=np.array([[o,0,0],[-o,0,0],[0,o,0],[0,-o,0],[0,0,o],[0,0,-o]],np.float32)
 f=np.array([[0,2,4],[2,1,4],[1,3,4],[3,0,4],[2,0,5],[1,2,5],[3,1,5],[0,3,5]],np.uint32)
 G['meshes'].append({'name':'REF','primitives':[{'attributes':{'POSITION':acc(v,5126,'VEC3',34962,True),'NORMAL':acc(v/o,5126,'VEC3',34962)},'indices':acc(f.reshape(-1),5125,'SCALAR',34963)}]})
 G['nodes'].append({'name':'REF','mesh':len(G['meshes'])-1});G['scenes'][0]['nodes'].append(len(G['nodes'])-1)
 while len(B)%4:B.append(0)
 G['buffers'].append({'byteLength':len(B)})
 js=json.dumps(G,separators=(',',':'),ensure_ascii=False).encode();js+=b' '*((-len(js))%4);data=struct.pack('<III',0x46546C67,2,12+8+len(js)+8+len(B))+struct.pack('<II',len(js),0x4E4F534A)+js+struct.pack('<II',len(B),0x004E4942)+B
 Path(out).write_bytes(data)
 return {'file':str(out),'sha256':hashlib.sha256(data).hexdigest(),'triangles':sum(counts.values()),'meshparts':counts}
meta={'source':j['asset']['extras'],'source_sha256':EXPECTED,'original_tris':sum(len(p['f']) for p in ps),'articulated_links':moved,'arc_length_mm':L,'closure_bottom_mm':bot,'scale_studs_per_mm':S,'aperture_center_source_y_mm':center_y,'aperture_x':apx,'aperture_z':apz,'aperture_sample_x':open_x,'aperture_sample_z':open_z,'source_clasp':False,'macro':export(ROOT/'fashion_watch_marine.glb',False),'world':export(ROOT/'fashion_watch_marine_world.glb',True)}
(ROOT/'marine_meta.json').write_text(json.dumps(meta,indent=2))
print(json.dumps({k:v for k,v in meta.items() if k not in ('articulated_links','aperture_sample_x','aperture_sample_z')},indent=2))
