"""Offline A/B of the exact approved GLB geometry. Not a Roblox rendering or a measured FPS claim.
Usage: blender -b -t 4 --python tools/visual/source_glazing_preview.py -- approved_v3.glb output_dir
Only pane shader color/alpha/reflection differs between the two frames. No model or asset is exported.
"""
import bpy,sys,re,math
from pathlib import Path
from mathutils import Vector
src,out=map(Path,sys.argv[sys.argv.index('--')+1:]);out.mkdir(parents=True,exist_ok=True)
kind='sirocco' if 'sirocco' in src.stem else 'velaro'
values={'sirocco':((13,32,88),227/255,.12,6),'velaro':((128,128,128),127/255,.07,5)}
newrgb,newt,newr,expected=values[kind]
bpy.ops.object.select_all(action='SELECT');bpy.ops.object.delete(use_global=False)
bpy.ops.import_scene.gltf(filepath=str(src));bpy.context.view_layer.update()
mesh=[o for o in bpy.context.scene.objects if o.type=='MESH'];panes=[o for o in mesh if re.match(r'^(?:SG|O[LR]G|Q(?:HD|BF|BR|TK)G)\d+_',o.name)]
assert len(panes)==expected,[(o.name,o.type) for o in mesh]
for o in mesh:
 if o.name=='REF':o.hide_render=True
print(kind,'actual source meshes',len(mesh),'panes',[o.name for o in panes])
# Approximate Roblox Glass properties with a transparent + Principled surface. The source alpha and colours are exact;
# Roblox's screen/reflection implementation isn't reproduced, so do not equate this with engine pixels.
def linear(x):
 x=x/255
 return x/12.92 if x<=.04045 else ((x+.055)/1.055)**2.4
def material(label,rgb,trans,refl):
 m=bpy.data.materials.new(label);m.use_nodes=True;n=m.node_tree.nodes;lk=m.node_tree.links;n.clear()
 o=n.new('ShaderNodeOutputMaterial');mix=n.new('ShaderNodeMixShader');mix.inputs[0].default_value=trans
 p=n.new('ShaderNodeBsdfPrincipled');p.inputs['Base Color'].default_value=(*map(linear,rgb),1);p.inputs['Roughness'].default_value=.18;p.inputs['Specular IOR Level'].default_value=refl
 t=n.new('ShaderNodeBsdfTransparent');t.inputs['Color'].default_value=(1,1,1,1)
 lk.new(p.outputs['BSDF'],mix.inputs[1]);lk.new(t.outputs['BSDF'],mix.inputs[2]);lk.new(mix.outputs[0],o.inputs['Surface']);return m
before=material('Current generic runtime pane',(14,19,26),.28,.38)
after=material('Measured source pane',newrgb,newt,newr)
scene=bpy.context.scene;scene.render.engine='CYCLES';scene.cycles.samples=40;scene.cycles.use_denoising=False;scene.cycles.transparent_max_bounces=12;scene.cycles.seed=37
scene.render.resolution_x=960;scene.render.resolution_y=620;scene.render.resolution_percentage=100
scene.world.use_nodes=True;scene.world.node_tree.nodes['Background'].inputs[0].default_value=(.105,.12,.15,1);scene.world.node_tree.nodes['Background'].inputs[1].default_value=.8
scene.view_settings.view_transform='AgX';scene.view_settings.look='AgX - Medium High Contrast'
focus=Vector((0,.9,2.25))
for loc,e,w in [(Vector((-7,8,11)),2400,9),(Vector((7,3,7)),1600,7),(Vector((0,-9,8)),2300,8)]:
 bpy.ops.object.light_add(type='AREA',location=loc);o=bpy.context.object;o.data.energy=e;o.data.shape='DISK';o.data.size=w;o.rotation_euler=(focus-o.location).to_track_quat('-Z','Y').to_euler()
bpy.ops.object.camera_add();cam=bpy.context.object;scene.camera=cam;cam.data.type='ORTHO';cam.data.ortho_scale=12.8;cam.location=focus+Vector((-8,17,5.1));cam.rotation_euler=(focus-cam.location).to_track_quat('-Z','Y').to_euler()
for label,m in [('before',before),('after',after)]:
 for o in panes:
  o.data.materials.clear();o.data.materials.append(m)
 scene.render.filepath=str(out/f'{kind}-{label}.png');bpy.ops.render.render(write_still=True)
