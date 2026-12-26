import trimesh as tr,numpy as np
def parts(i):
 s=tr.load(f'.tools/m{i}.glb',force='scene')
 for n in s.graph.nodes_geometry:
  t,g=s.graph[n];m=s.geometry[g];m=tr.Trimesh(m.vertices.copy(),m.faces.copy(),process=False).apply_transform(t)
  if i==135:yield int(n[7:]),m;continue
  m.merge_vertices(digits_vertex=5)
  yield from [(int(n[7:]),a) for a in m.split(only_watertight=False,repair=False)]
# Candidates in CREDITS.md -> .tools/m{34,135,140}.glb. Strip all original
# materials, UVs and markings. Coordinates below are in game space, Y up.
import collections
def build(i):
 groups=collections.defaultdict(list)
 for n,m in parts(i):
  lo,hi=m.bounds
  if i==135:
   part={15:'Hull',17:'Turret',19:'Gun',22:'Gun',21:'Sight',20:'Sight',24:'Sight',
         4:'Steel',5:'White',7:'White',8:'Steel',9:'Steel',10:'White',11:'Steel',12:'Steel',13:'Steel'}.get(n,'Rubber' if n%4==2 else 'Steel')
   m.apply_translation([0,1.275,0]); m.apply_scale([-3,3,-3])
   if part=='Gun':m.vertices[:,2]=-3.59+(m.vertices[:,2]+3.59)*2.8
  elif i==34:
   part='Glass' if n==3 else 'Rotor' if lo[1]>.22 and (m.scale>1 or hi[0]<.35 and hi[2]<.35) else 'Tail' if lo[2]>.9 and hi[0]<.84 and lo[0]>.77 and hi[1]<.35 else 'White' if len(m.faces) in (330,28,32) else 'Steel' if hi[1]<-.21 or len(m.faces)<70 else 'Hull'
   m.apply_translation([.103,0,.135]);m.apply_transform(tr.transformations.rotation_matrix(-.765,[0,1,0]));m.apply_scale(15)
  else:
   part='Vest';m.apply_scale([2.94,2.1,1.85])
  groups[part].append(m)
 return {k:tr.util.concatenate(v) for k,v in groups.items()}
def export(groups,name):
 scene=tr.Scene()
 for key,m in {**groups,'REF':tr.creation.box([.2]*3)}.items():
  # Roblox flips X and Z on import.
  g=m.copy().apply_scale([-1,1,-1])
  scene.add_geometry(g,node_name=key,geom_name=key)
  print(key,len(g.faces),m.bounds.flatten().round(2))
 scene.export('.tools/r68_'+name+'.glb')
if __name__=='__main__':
 for i,name in [(34,'air'),(135,'tank'),(140,'vest')]:export(build(i),name)
