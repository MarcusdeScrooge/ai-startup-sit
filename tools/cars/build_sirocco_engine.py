"""R65: preserve geometry of genuine Huracan source engine; split genuine disconnected source islands
by mechanical region. Existing author source and Claude QEM preserve silhouette / source provenance.
No external asset, no new geometry except existing scale marker. Standalone high-detail kit with
identical car-space lattice so traffic body doesn't gain meshes. CLI raw-Huracan.glb output-dir.
"""
import collections,os,sys,hashlib,json,struct
from pathlib import Path
import numpy as np
import r63_prepare as prep,gltf
SOURCE='9430aeb90bc556220951098a7e23e464300e8cb3267f84e66ce178ebde3d6a9a'
GRID={'x':[-4.0175,-2.0088,0.,2.0088,4.0175],'y':[0.,1.4289,2.8577,4.2866],'z':[-8.5538,-7.095,-5.6361,-4.1772,-2.7183,-1.2594,.1995,1.6584,3.1173,4.5762,6.0351,7.494]}
# node + connected-island exact source names from the original R63 adapter.
ROLE={ (4,19):'bay',(3,20):'bay',(3,22):'rails',(3,96):'rails',(3,25):'bankr',(3,68):'bankl',
       (3,24):'ducts',(3,28):'ducts',(3,75):'ducts',(3,87):'ducts',
       (4,20):'housing',(3,27):'housing',(3,53):'housing',(3,55):'housing',(3,58):'housing',(3,60):'housing',(3,78):'housing',
       (3,29):'ribs',(3,30):'ribs',(3,31):'ribs',(3,32):'ribs',(3,34):'ribs',(3,50):'ribs',(3,52):'ribs',(3,63):'ribs',(3,64):'ribs',(3,65):'ribs',(3,69):'ribs',(3,72):'ribs',(3,88):'ribs',(3,89):'ribs',(3,91):'ribs',(3,92):'ribs',(3,93):'ribs',
       (4,27):'fittings',(4,28):'fittings',(3,56):'fittings',(3,57):'fittings'}
# 8 groups with different materials / shape. L/R covers retain high curved detail, small machined
# hardware preserved per island (never simplify several small disconnected bolts into each other).
# Keep ~14k triangles for a single high-detail player/garage car. Exact per-island target values below.
RATIO={'bay':.42,'rails':.45,'bankr':.082,'bankl':.082,'ducts':.16,'housing':.16,'ribs':.27,'fittings':.22}
ORDER=('bay','rails','bankl','bankr','ducts','housing','ribs','fittings')
def run(src,dst):
 src=Path(src);dst=Path(dst);dst.mkdir(exist_ok=True,parents=True);assert hashlib.sha256(src.read_bytes()).hexdigest()==SOURCE
 j,b,ps=gltf.prims(str(src));orig=prep.group_add;collected=collections.defaultdict(list);label_cache={};ignored=[]
 def capture(groups,key,p,mask,R,scale,shift,j,b):
    if key[1]!='E':return # only engine source, and retain nothing else
    n=p['node'];labels=label_cache.get(n)
    if labels is None:labels=prep.comps(p['v'],p['f']);label_cache[n]=labels
    ls=np.unique(labels[mask]);assert len(ls)==1
    l=int(ls[0]);role=ROLE.get((n,l));tok=(n,l,key[2]);
    if not role:
       # Original engine group contained two distant gold slivers at rear body and tiny
       # isolated red markings below 0.1 stud on the cap. Omit these uncertain ornaments.
       assert (n==3 and l in (17,99)) or (n==4 and 30<=l<=51);ignored.append([n,l,int(mask.sum())]);return
    temp=collections.defaultdict(list);orig(temp,key,p,mask,R,scale,shift,j,b)
    for vals in temp.values():
       for T,N,U,M in vals:collected[role].append((tok,T,N,U,M))
 prep.group_add=capture
 try:prep.huracan(j,b,ps)
 finally:prep.group_add=orig
 assert set(collected)==set(ORDER)
 palette=sorted(set(tok[2] for vals in collected.values() for tok,*_ in vals));atlas=np.zeros((256,256,3),np.uint8);atlas[:]=42;swatches={}
 for i,hx in enumerate(palette):
  x=8+(i%16)*16;y=8+(i//16)*16;atlas[y-7:y+8,x-7:x+8]=[int(hx[k:k+2],16) for k in (0,2,4)];swatches[hx]=((x+.5)/256,(y+.5)/256)
 meshes=[];audit=[]
 for i,role in enumerate(ORDER,1):
  points=[];faces=[];normals=[];uvs=[];nv=0;counts=[]
  for tok,T,N,U,M in collected[role]:
   # Keep small manufactured hardware reasonable; avoid collapse of bearings and individual ribs.
   ratio=RATIO[role];target=min(len(T),max(64,int(len(T)*ratio)));target=len(T) if len(T)<100 else target
   tv,nn,_,_ = prep.simplify(T,N,U,M,target,'E')
   fv=tv.reshape(-1,3);fn=nn.reshape(-1,3);fu=np.tile(swatches[tok[2]],(len(fv),1))
   idx=np.c_[np.round(fv*1e5),np.round(fn*1e4),np.round(fu*1e5)];_,first,iv=np.unique(idx,axis=0,return_inverse=True,return_index=True)
   V=fv[first];F=iv.reshape(-1,3);Nn=fn[first];UV=fu[first]
   points.append(V);faces.append(F+nv);normals.append(Nn);uvs.append(UV);nv+=len(V);counts.append({'node':tok[0],'island':tok[1],'palette':tok[2],'raw':len(T),'retained':len(F),'lo':V.min(0).round(5).tolist(),'hi':V.max(0).round(5).tolist()})
  V,F,N,UV=map(np.concatenate,(points,faces,normals,uvs))
  name=f'SE{i+10:02d}_ffffff_{role}';assert len(F)<8800
  meshes.append((name,V,F,N,'ffffff',True,UV,True));audit.append({'name':name,'triangles':len(F),'lo':V.min(0).round(5).tolist(),'hi':V.max(0).round(5).tolist(),'islands':counts})
 # Existing origin scale reference: not scene detail, excluded at runtime.
 o=.1;rv=np.array([[o,0,0],[-o,0,0],[0,o,0],[0,-o,0],[0,0,o],[0,0,-o]],float);rf=np.array([[0,2,4],[2,1,4],[1,3,4],[3,0,5],[0,3,5],[3,1,5],[1,2,5],[2,0,5]])
 # Same REF primitive as normal car writer (correct 8 faces and bounds).
 rf=np.array([[0,2,4],[2,1,4],[1,3,4],[3,0,4],[0,3,5],[3,1,5],[1,2,5],[2,0,5]])
 meshes.append(('REF',rv,rf,rv/o,'ffffff',False,None,False))
 out=dst/'r65_sirocco_engine_v1.glb';prep.skin2.write(str(out),meshes,*[np.array(GRID[k]) for k in 'xyz'],atlas)
 g,blob=gltf.load(str(out));g['asset']['extras']=dict(j['asset']['extras'],modifications='actual rear motor connected components only; role grouping, source QEM per island, palette swatches sampled from original source, removal of uncertain tiny ornaments and two gold slivers, identical original SIROCCO lattice');
 for m in g['materials']:m['doubleSided']=True;m['alphaMode']='OPAQUE'
 raw=json.dumps(g,separators=(',',':')).encode();raw+=b' '*((-len(raw))%4);out.write_bytes(struct.pack('<III',0x46546C67,2,12+8+len(raw)+8+len(blob))+struct.pack('<II',len(raw),0x4E4F534A)+raw+struct.pack('<II',len(blob),0x004E4942)+blob)
 from PIL import Image
 Image.fromarray(atlas).save(dst/'engine-palette.png')
 report={'id':'r65_sirocco_engine_v1','source':j['asset']['extras'],'source_sha256':SOURCE,'sha256':hashlib.sha256(out.read_bytes()).hexdigest(),'bytes':out.stat().st_size,'positions':'identical source car-space transform from r63_prepare.huracan','grid':GRID,'triangle_count':sum(x['triangles'] for x in audit),'source_triangles':sum(v['raw'] for x in audit for v in x['islands']),'meshparts_excluding_REF':len(audit),'ignored':ignored,'parts':audit,'source_material_note':'solid source material palette from author texture; no generated images or fake engine shapes'}
 (dst/'r65_sirocco_engine_source.json').write_text(json.dumps(report,indent=2));print(json.dumps({k:v for k,v in report.items() if k!='parts'},indent=2));
if __name__=='__main__':run(*sys.argv[1:])
