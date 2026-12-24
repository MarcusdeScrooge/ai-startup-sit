"""Render exact exported NYD boutique architectural transforms in Blender for review.
This is not a Roblox screenshot: built-in materials, sky and typography are approximated;
surrounding city and unavailable licensed avatar/furniture source meshes are omitted.
Usage: blender -b -t 4 --python tools/fashion/render_boutiques.py -- geometry.json output_dir marine_world.glb meridian_world.glb [site]
"""
import bpy, json, math, sys
from pathlib import Path
from mathutils import Matrix, Vector
args=sys.argv[sys.argv.index("--")+1:]
data=json.loads(Path(args[0]).read_text()); output=Path(args[1]); output.mkdir(exist_ok=True,parents=True)
watch_paths={key:Path(path) for key,path in zip(("cavalier","vertige"),args[2:4])}
only_site=args[4] if len(args)>4 else None
# Roblox/glTF local Y-up -> Blender Z-up (inward +Z maps Blender -Y).
F=Matrix(((1,0,0),(0,0,-1),(0,1,0)))
def pos(x,y,z): return F@Vector((x,y,z))
def lin(n):
    v=n/255
    return v/12.92 if v<=.04045 else ((v+.055)/1.055)**2.4
def rgb(h): return (lin((h>>16)&255),lin((h>>8)&255),lin(h&255),1)
def point_at(o,target): o.rotation_euler=(target-o.location).to_track_quat("-Z","Y").to_euler()
materials={}
def material(kind,h,alpha=0,reflect=0):
    key=(kind,h,round(alpha,2),round(reflect,2))
    if key in materials:return materials[key]
    m=bpy.data.materials.new(f"{kind}_{h:x}_{alpha}");m.use_nodes=True;m.diffuse_color=rgb(h)
    nodes=m.node_tree.nodes; links=m.node_tree.links; bs=nodes.get("Principled BSDF")
    base=rgb(h);bs.inputs["Base Color"].default_value=base
    rough={"Marble":.32,"Metal":.30,"Wood":.48,"Slate":.73,"Carpet":.92,"Concrete":.75,"Glass":.12,"Neon":.35}.get(kind,.53)
    bs.inputs["Roughness"].default_value=rough
    if kind=="Metal":bs.inputs["Metallic"].default_value=.82;bs.inputs["Roughness"].default_value=.24 if reflect>.12 else .37
    if kind=="Neon":
        bs.inputs["Emission Color"].default_value=base;bs.inputs["Emission Strength"].default_value=1.5
    elif kind=="Glass":
        # Use the actual plan transparency, without inventing opaque window contents.
        tr=nodes.new("ShaderNodeBsdfTransparent"); mix=nodes.new("ShaderNodeMixShader")
        mix.inputs[0].default_value=alpha
        out=nodes.get("Material Output"); links.new(bs.outputs[0],mix.inputs[1]);links.new(tr.outputs[0],mix.inputs[2]);links.new(mix.outputs[0],out.inputs[0])
        bs.inputs["Metallic"].default_value=.14
    elif kind in ("Marble","Wood","Slate","Carpet","Concrete"):
        coord=nodes.new("ShaderNodeTexCoord"); noise=nodes.new("ShaderNodeTexNoise")
        vector=coord.outputs["Object"]
        if kind=="Wood":
            mapping=nodes.new("ShaderNodeMapping");links.new(vector,mapping.inputs["Vector"])
            mapping.inputs["Scale"].default_value=(2.7,.16,2.7);vector=mapping.outputs["Vector"]
        links.new(vector,noise.inputs["Vector"])
        noise.inputs["Scale"].default_value={"Marble":1.8,"Wood":4.3,"Slate":5.7,"Carpet":16.0,"Concrete":4.8}[kind]
        noise.inputs["Detail"].default_value=4 if kind=="Marble" else 2
        noise.inputs["Roughness"].default_value=.65
        ramp=nodes.new("ShaderNodeValToRGB")
        low=tuple(max(0,c*.66) for c in base[:3])+(1,);high=tuple(min(1,c*1.14+.015) for c in base[:3])+(1,)
        ramp.color_ramp.elements[0].position=.16;ramp.color_ramp.elements[0].color=low
        ramp.color_ramp.elements[1].position=.83;ramp.color_ramp.elements[1].color=high
        if kind=="Marble":
            mid=ramp.color_ramp.elements.new(.50);mid.color=base
        links.new(noise.outputs["Fac"],ramp.inputs["Fac"]);links.new(ramp.outputs[0],bs.inputs["Base Color"])
        bump=nodes.new("ShaderNodeBump");bump.inputs["Strength"].default_value=.12 if kind!="Carpet" else .18;bump.inputs["Distance"].default_value=.027
        links.new(noise.outputs["Fac"],bump.inputs["Height"]);links.new(bump.outputs[0],bs.inputs["Normal"])
    materials[key]=m;return m
def cube(q):
    if q["alpha"]>=.995:return
    c=q["cf"];r=Matrix((c[3:6],c[6:9],c[9:12]))
    loc=pos(*c[:3]); rot=F@r@F.transposed()
    bpy.ops.mesh.primitive_cube_add(size=2)
    o=bpy.context.object;o.name=q["name"]
    # Map local dimensions via the same right-handed basis transform.
    w,h,d=q["size"]; o.dimensions=(w,d,h);o.rotation_mode="QUATERNION";o.rotation_quaternion=rot.to_quaternion();o.location=loc
    o.data.materials.append(material(q["material"],q["color"],q["alpha"],q["reflect"]))
    if hasattr(o,"visible_shadow"):o.visible_shadow=q["shadow"]
    if q.get("text"):
        # Actual sign wording and plate position. Font approximation only.
        bpy.ops.object.text_add()
        t=bpy.context.object;t.name=q["name"]+"_Text";t.data.body=q["text"];t.data.align_x="CENTER";t.data.align_y="CENTER"
        t.data.size=min(h*.68,w/max(1,len(q["text"])*.46))
        t.data.extrude=.003
        font_path="/usr/share/fonts/truetype/dejavu/DejaVuSerif.ttf" if q.get("font")=="Garamond" else "/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf"
        try:t.data.font=bpy.data.fonts.load(font_path,check_existing=True)
        except:pass
        # The front of a Roblox Part is local -Z; camera sees it from local -Z.
        tr=Matrix(((-1,0,0),(0,0,1),(0,1,0)))
        t.rotation_mode="QUATERNION";t.rotation_quaternion=(rot@tr).to_quaternion()
        t.location=loc+rot@Vector((0,d/2+.03,0))
        color=q.get("textColor") or 0xffffff;t.data.materials.append(material("Metal",color,0,.1))
    if q.get("light"):
        spec=q["light"];l=bpy.data.lights.new(q["name"]+"_Point","POINT")
        l.energy=spec["brightness"]*1300;l.color=rgb(spec["color"])[:3];l.shadow_soft_size=1.8
        o=bpy.data.objects.new(l.name,l);bpy.context.collection.objects.link(o);o.location=loc
def watch(id,at_list):
    watch_path=watch_paths.get(id)
    meta=data["watches"].get(id)
    if not watch_path or not watch_path.exists() or not meta: return
    before=set(bpy.data.objects)
    bpy.ops.import_scene.gltf(filepath=str(watch_path))
    meshes=[];others=[]
    for o in list(set(bpy.data.objects)-before):
        if o.type=="MESH" and "REF" not in o.name.upper():
            meshes.append((o,o.matrix_world.copy()))
        else:others.append(o)
    # Detach while retaining the imported real mesh transform.
    for o,m in meshes:o.parent=None;o.matrix_world=m
    for o in others:
        try:bpy.data.objects.remove(o,do_unlink=True)
        except:pass
    if not meshes:raise RuntimeError("approved watch GLB has no actual meshes")
    for idx,at in enumerate(at_list):
        k=max(at["aperture"]/meta["x"],at["aperture"]/meta["z"])*1.045
        transform=Matrix.Translation(pos(at["x"],at["y"],at["z"]))@Matrix.Rotation(at["tilt"],4,"X")@Matrix.Scale(k,4)
        for obj,m in meshes:
            if idx==0:o=obj
            else:
                o=obj.copy();o.data=obj.data;bpy.context.collection.objects.link(o)
            o.matrix_world=transform@m
            if hasattr(o,"visible_shadow"):o.visible_shadow=False
def scene(site):
    global materials;materials={}
    bpy.ops.wm.read_factory_settings(use_empty=True)
    s=bpy.context.scene
    s.render.engine="CYCLES"; s.cycles.samples=24
    s.cycles.use_denoising=False
    s.cycles.max_bounces=5;s.cycles.transmission_bounces=4
    s.render.resolution_x=960;s.render.resolution_y=660;s.render.resolution_percentage=100
    s.render.image_settings.file_format="PNG"
    s.view_settings.view_transform="AgX"
    s.world=bpy.data.worlds.new("Review daylight");s.world.use_nodes=True
    s.world.node_tree.nodes["Background"].inputs[0].default_value=(.62,.68,.76,1)
    s.world.node_tree.nodes["Background"].inputs[1].default_value=.25
    # Ground context only, omitted city buildings.
    bpy.ops.mesh.primitive_plane_add(size=260,location=(0,0,-.035))
    bpy.context.object.name="Neutral pavement context";bpy.context.object.data.materials.append(material("Concrete",0x818187))
    for q in site["facade"]+site["room"]:cube(q)
    if site["key"]=="time":
        for id,at_list in data["watchPlaces"].items():watch(id,at_list)
    # Broad daylight at the opening, approximating the outdoor environment.
    for nm,loc,power,size,col in [("Street ambient",pos(-12,19,-20),4200,24,(1,.86,.72)),("Sky fill",pos(15,25,-8),2600,20,(.75,.85,1))]:
        l=bpy.data.lights.new(nm,"AREA");l.energy=power;l.shape="DISK";l.size=size;l.color=col
        o=bpy.data.objects.new(nm,l);bpy.context.collection.objects.link(o);o.location=loc;point_at(o,pos(0,4,10))
    return s
def render(s,site,name,loc,target,lens):
    bpy.ops.object.camera_add(location=pos(*loc))
    cam=bpy.context.object;point_at(cam,pos(*target));cam.data.lens=lens;cam.data.clip_end=350
    s.camera=cam;s.render.filepath=str(output/(site["key"]+"-"+name+".png"))
    bpy.ops.render.render(write_still=True)
    bpy.data.objects.remove(cam,do_unlink=True)
for site in data["sites"]:
    if only_site and site["key"]!=only_site:continue
    s=scene(site)
    render(s,site,"facade",(6.3,8.0,-38),(0,6.6,2),27)
    render(s,site,"interior",(0,5.9,-.9),(0,6.0,27.8),18)
print("Exact-plan renders written",output)
