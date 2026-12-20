import sys,json,traceback; sys.path.insert(0,'/home/claude/tools')
import carprep,carprep3,cars3_cfg,cars2_cfg,vis,skin2,carview,numpy as np
SRC={'civic':'/home/claude/src','challenger':'/home/claude/src','porsche911':'/home/claude/src','gourami':'/home/claude/src'}
def build(name,budget,grid=None,door=None,doors=2):
    if name in cars3_cfg.CARS:
        cfg=cars3_cfg.CARS[name]; items,_=carprep3.prep(f'/home/claude/cand/{name}.glb',cfg); info,merged=carprep3.finish(items,cfg)
    else:
        info,merged=carprep.prep(f'{SRC[name]}/{name}.glb',f'/home/claude/cars3/{name}_raw.glb',CFG2[name])
    merged=cars2_cfg.decimate(merged,budget)
    out,st=vis.clean(merged,keep_all=lambda n:n.startswith('W'))
    info['doors']=doors
    if grid: skin2.GRID=grid
    sk=skin2.build(out,info,f'/home/claude/cars3/{name}_v3.glb',door=door)
    skin2.GRID=(5,4,12)
    info['v3']=sk; json.dump(info,open(f'/home/claude/cars3/{name}_info.json','w'),indent=1)
    T,C=carview.load_v3(f'/home/claude/cars3/{name}_v3.glb',(.75,.12,.1),door_open=1.0,doors=sk['doors'])
    carview.sheet(T,C,f'/home/claude/cars3/{name}.png')
    print(name,'L',info['length'],'W',info['width'],'H',info['height'],'axle',info['axle'],'rad',info['rad'],'tris',sk['tris'],'meshes',sk['meshes'],st,flush=True)
CFG2=dict(cars2_cfg.CARS)
import cars_cfg
for k,v in getattr(cars_cfg,'CARS',{}).items(): CFG2.setdefault(k,v)
DOORS={'corolla':4,'gclass_a':4,'crownvic_taxi':4,'crownvic_police':4,'sprinter':4,'eurovan':4,'gourami':4,'rr_wraith':2}
if __name__=='__main__':
    for a in sys.argv[1:]:
        parts=a.split(':'); name=parts[0]; budget=int(parts[1]) if len(parts)>1 else 80000
        lod=len(parts)>2
        try:
            if lod:
                import shutil
                build(name,budget,grid=(3,3,7),doors=DOORS.get(name,2))
                for ext in ('_v3.glb','_info.json','.png'): shutil.move(f'/home/claude/cars3/{name}{ext}',f'/home/claude/cars3/{name}_lod{ext}')
            else: build(name,budget,doors=DOORS.get(name,2))
        except Exception: traceback.print_exc()
