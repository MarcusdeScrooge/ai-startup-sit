import bpy,sys,math
from mathutils import Vector,Quaternion
from pathlib import Path
args=sys.argv[sys.argv.index('--')+1:]
src,kind=args[:2]
root=Path(args[2]) if len(args)>2 else Path(src).resolve().parent
bpy.ops.object.select_all(action='SELECT');bpy.ops.object.delete(use_global=False)
bpy.ops.import_scene.gltf(filepath=src);bpy.context.view_layer.update()
for o in bpy.context.scene.objects:
 if o.name=='REF':o.hide_render=True
obs=[o for o in bpy.context.scene.objects if o.type=='MESH' and o.name!='REF']
pts=[o.matrix_world@Vector(v) for o in obs for v in o.bound_box]
lo=Vector([min(p[k] for p in pts) for k in range(3)]);hi=Vector([max(p[k] for p in pts) for k in range(3)])
center=(lo+hi)*.5;size=hi-lo;d=max(size)
print('original bbox',kind,center,size)
face=Vector((0,1,0));right=Vector((0,0,1));up=Vector((1,0,0))
scene=bpy.context.scene
scene.render.engine='CYCLES';scene.cycles.samples=24;scene.cycles.use_denoising=False;scene.render.resolution_x=850;scene.render.resolution_y=850;scene.render.resolution_percentage=100
scene.world.use_nodes=True;scene.world.node_tree.nodes['Background'].inputs[0].default_value=(.085,.095,.115,1);scene.world.node_tree.nodes['Background'].inputs[1].default_value=.65
scene.view_settings.view_transform='AgX';scene.view_settings.exposure=-.5
for loc,e,w in [(face*2+up*2+right*2,260,2.1),(face+up*.5-right*2,160,1.8),(face*1.5-up*2-right*.3,140,1.4),(-face-up*.2+right,100,1.4)]:
 bpy.ops.object.light_add(type='AREA',location=center+loc*d);o=bpy.context.object;o.data.energy=e*d*d;o.data.shape='DISK';o.data.size=w*d;o.rotation_euler=(center-o.location).to_track_quat('-Z','Y').to_euler()
bpy.ops.object.camera_add();cam=bpy.context.object;scene.camera=cam;cam.data.type='ORTHO';cam.data.clip_start=d*.0005;cam.data.clip_end=d*20
for label,target,direction,scale,roll in [('face',Vector((0,center.y,0)),face,d*.95,math.pi/2),('oblique',center,face*.96+right*.45+up*.32,d*1.15,math.pi/2),('aperture',Vector((0,0,0)),right+face*.20,d*1.16,0),('back',center,-face+right*.35,d*1.15,math.pi/2)]:
 cam.data.ortho_scale=scale;cam.location=target+direction.normalized()*d*3;cam.rotation_euler=((target-cam.location).to_track_quat('-Z','Y')@Quaternion((0,0,1),roll)).to_euler()
 scene.render.filepath=str(root/f'{kind}-{label}.png');bpy.ops.render.render(write_still=True)
