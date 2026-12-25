"""Diagnostic A/B, exact approved R64 car meshes and atlas. Never exports assets.
blender -b -t 3 --python tools/visual/source_tuning_preview.py -- approved_v3.glb output_dir {glass,chrome,chrome_macro}
The material model approximates Roblox; it is not a Roblox screenshot or a phone FPS measurement.
"""
import bpy,sys,re
from pathlib import Path
from mathutils import Vector
src,out,task=sys.argv[sys.argv.index('--')+1:];src=Path(src);out=Path(out);out.mkdir(parents=True,exist_ok=True)
kind='sirocco' if 'sirocco' in src.stem else 'velaro'
assert task in ('glass','chrome','chrome_macro') and (task!='glass' or kind=='sirocco')
bpy.ops.object.select_all(action='SELECT');bpy.ops.object.delete(use_global=False);bpy.ops.import_scene.gltf(filepath=str(src));bpy.context.view_layer.update()
mesh=[o for o in bpy.context.scene.objects if o.type=='MESH'];panes=[o for o in mesh if re.match(r'^(?:SG|O[LR]G|Q(?:HD|BF|BR|TK)G)\d+_',o.name)]
for o in mesh:
 if o.name=='REF':o.hide_render=True
selected={'sirocco':{'QBRC01_ffffff'},'velaro':{'SC02_ffffff','OLC01_ffffff','ORC01_ffffff'}}[kind]
metal=[o for o in mesh if o.name in selected];assert len(metal)==len(selected)
print(kind,len(mesh),'source metal',[(o.name,len(o.data.polygons)) for o in metal],'panes',[o.name for o in panes])
# Macro diagnostic hides unrelated body geometry; each shown source triangle/atlas pixel is unchanged.
if task=='chrome_macro':
 for o in mesh:o.hide_render=o not in metal
def lin(x):
 x=x/255;return x/12.92 if x<=.04045 else ((x+.055)/1.055)**2.4
def glass(label,rgb,trans,refl):
 m=bpy.data.materials.new(label);m.use_nodes=True;nt=m.node_tree;nt.nodes.clear();out=nt.nodes.new('ShaderNodeOutputMaterial');mix=nt.nodes.new('ShaderNodeMixShader');mix.inputs[0].default_value=trans
 p=nt.nodes.new('ShaderNodeBsdfPrincipled');p.inputs['Base Color'].default_value=(*map(lin,rgb),1);p.inputs['Roughness'].default_value=.18;p.inputs['Specular IOR Level'].default_value=refl
 t=nt.nodes.new('ShaderNodeBsdfTransparent');nt.links.new(p.outputs['BSDF'],mix.inputs[1]);nt.links.new(t.outputs['BSDF'],mix.inputs[2]);nt.links.new(mix.outputs[0],out.inputs['Surface']);return m
stockGlass=glass('Source stock',(13,32,88),227/255,.12) if kind=='sirocco' else glass('Unchanged generic stock',(14,19,26),.28,.38)
for o in panes:o.data.materials.clear();o.data.materials.append(stockGlass)
if task=='glass':
 old=glass('Old absolute light tint',(14,18,24),.18,.12)
 new=glass('New relative light tint',tuple(.85*a+.15*b for a,b in zip((13,32,88),(5,6,8))),227/255*.82,.12)
else:
 old=bpy.data.materials.new('Old uniform champagne metal');old.use_nodes=True;p=old.node_tree.nodes.get('Principled BSDF');p.inputs['Base Color'].default_value=(*map(lin,(205,186,152)),1);p.inputs['Metallic'].default_value=.85;p.inputs['Roughness'].default_value=.22
 stock=metal[0].data.materials[0];new=stock.copy();new.name='Source atlas with champagne multiplier';nt=new.node_tree;p=next(n for n in nt.nodes if n.type=='BSDF_PRINCIPLED');inp=p.inputs['Base Color'];assert inp.is_linked,'source atlas missing in original';link=inp.links[0];img=link.from_socket;nt.links.remove(link)
 mix=nt.nodes.new('ShaderNodeMixRGB');mix.blend_type='MULTIPLY';mix.inputs[0].default_value=1;mix.inputs[2].default_value=(*map(lin,(232,203,159)),1);nt.links.new(img,mix.inputs[1]);nt.links.new(mix.outputs[0],inp);p.inputs['Metallic'].default_value=.85;p.inputs['Roughness'].default_value=.22
scene=bpy.context.scene;scene.render.engine='CYCLES';scene.cycles.samples=32;scene.cycles.use_denoising=False;scene.cycles.transparent_max_bounces=12;scene.cycles.seed=37;scene.render.resolution_x=850;scene.render.resolution_y=550;scene.render.resolution_percentage=100
scene.world.use_nodes=True;scene.world.node_tree.nodes['Background'].inputs[0].default_value=(.105,.12,.15,1);scene.world.node_tree.nodes['Background'].inputs[1].default_value=.8;scene.view_settings.view_transform='AgX';scene.view_settings.look='AgX - Medium High Contrast'
focus=Vector((0,.9,2.25)) if task=='glass' else Vector((0,-6.35,1.75 if kind=='sirocco' else 1.65))
if task=='chrome_macro':focus=Vector((-2.5,-6.7,1.42)) if kind=='sirocco' else Vector((0,-7.3,1.47))
for loc,e,w in [(Vector((-7,8,11)),2400,9),(Vector((7,3,7)),1600,7),(Vector((0,-9,8)),2300,8)]:
 bpy.ops.object.light_add(type='AREA',location=loc);l=bpy.context.object;l.data.energy=e;l.data.shape='DISK';l.data.size=w;l.rotation_euler=(focus-l.location).to_track_quat('-Z','Y').to_euler()
bpy.ops.object.camera_add();cam=bpy.context.object;scene.camera=cam;cam.data.type='ORTHO';cam.data.ortho_scale=12.8 if task=='glass' else (7.5 if kind=='sirocco' else 6.7);cam.location=focus+(Vector((-8,17,5.1)) if task=='glass' else Vector((-4,-13,3.0)));cam.rotation_euler=(focus-cam.location).to_track_quat('-Z','Y').to_euler()
if task=='chrome_macro':
 scene.cycles.samples=48;scene.render.resolution_x=720;scene.render.resolution_y=480
 cam.data.ortho_scale=2.15 if kind=='sirocco' else 2.4;cam.location=focus+Vector((-.5,-4.5,.9));cam.rotation_euler=(focus-cam.location).to_track_quat('-Z','Y').to_euler()
 for delta,e,w in [(Vector((-1,-3,2)),420,2.4),(Vector((1,-3,-.5)),260,1.8)]:
  bpy.ops.object.light_add(type='AREA',location=focus+delta);l=bpy.context.object;l.data.energy=e;l.data.size=w;l.rotation_euler=(focus-l.location).to_track_quat('-Z','Y').to_euler()
for label,m in [('before',old),('after',new)]:
 for o in panes if task=='glass' else metal:o.data.materials.clear();o.data.materials.append(m)
 scene.render.filepath=str(out/f'{kind}-{task}-{label}.png');bpy.ops.render.render(write_still=True)
