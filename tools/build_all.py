import sys,json,traceback; sys.path.insert(0,'/home/claude/tools')
import carprep,carprep3,cars3_cfg,cars2_cfg,vis,skin2,carview,numpy as np
SRC={'civic':'/home/claude/src','challenger':'/home/claude/src','porsche911':'/home/claude/src','gourami':'/home/claude/src'}
def build(name,budget,grid=None,door=None,doors=2,tag=''):
    srcfile=SRCFILE.get((name,'lod' if grid else 'full'))
    if name in cars3_cfg.CARS:
        cfg=cars3_cfg.CARS[name]; items,_=carprep3.prep(srcfile or f'/home/claude/cand/{name}.glb',cfg)
        if grid and cfg.get('lod_drop'):
            import re as _re
            items=[it for it in items if not (_re.search(cfg['lod_drop'],it[5]+' '+it[6]) or it[0] in ('E','I'))]
        info,merged=carprep3.finish(items,cfg)
    else:
        info,merged=carprep.prep(srcfile or f'{SRC[name]}/{name}.glb',f'/home/claude/cars3/{name}_raw.glb',CFG2[name])
    merged=cars2_cfg.decimate(merged,budget)
    if grid:
        # street bodies: no cabin (the driver stand-in sits in a dark cabin) and no two-sided trim
        merged={k:v for k,v in merged.items() if not k.startswith(('I','H'))}
    out,st=vis.clean(merged,keep_all=lambda n:n.startswith('W'),min_both=999 if grid else 2)
    import proc
    ex=cfg.get('exhaust_src') if name in cars3_cfg.CARS else None
    pn,tips=proc.build(info,out,engine=ENGINE.get(name,'front'),exhaust=ex is None)
    if ex:
        # the source's own pipes (side exits): flames leave sideways from the outer end of each pipe
        import re as _re
        tips=[]
        pts=np.concatenate([it[1][it[2].reshape(-1)] for it in items if _re.search(ex,it[5])])
        for q in (-1,1):
            s=pts[np.sign(pts[:,0])==q]
            if len(s)==0: continue
            o=s[np.argsort(-np.abs(s[:,0]))[:max(3,len(s)//20)]].mean(0)
            tips.append([round(float(o[0]),3),round(float(o[1]),3),round(float(o[2]),3),round(q*1.5708,4)])
    out.update(pn); info['exhaust']=tips
    info['doors']=doors
    if grid: skin2.GRID=grid
    import texbake
    L=(carprep3 if name in cars3_cfg.CARS else carprep).LAST
    src=texbake.Source(L['src'],L['R'],L['s'],L['t'],L['cfg'])
    sk=skin2.build(out,info,f'/home/claude/cars3/{name}{tag}_v3.glb',door=door,fixed=set(pn),tex=(src,512 if grid else 1024))
    skin2.GRID=(5,4,12)
    info['v3']=sk; json.dump(info,open(f'/home/claude/cars3/{name}{tag}_info.json','w'),indent=1)
    T,C=carview.load_v3(f'/home/claude/cars3/{name}{tag}_v3.glb',(.75,.12,.1),door_open=1.0,doors=sk['doors'])
    carview.sheet(T,C,f'/home/claude/cars3/{name}{tag}.png')
    print(name,'L',info['length'],'W',info['width'],'H',info['height'],'axle',info['axle'],'rad',info['rad'],'tris',sk['tris'],'meshes',sk['meshes'],st,flush=True)
CFG2=dict(cars2_cfg.CARS)
import cars_cfg
for k,v in getattr(cars_cfg,'CARS',{}).items(): CFG2.setdefault(k,v)
ENGINE={'porsche911':'rear'}
S='/home/claude/simp/'
SRCFILE={('bmw_e46gtr','full'):S+'bmw_e46gtr_hi.glb',('civic','full'):S+'civic_lo.glb',('challenger','full'):S+'challenger_hi.glb',('porsche911','full'):S+'porsche911_lo.glb',
  ('crownvic_taxi','lod'):S+'crownvic_taxi_lo.glb',('crownvic_police','lod'):S+'crownvic_police_lo.glb',('sprinter','lod'):S+'sprinter_lo.glb',('eurovan','lod'):S+'eurovan_lo.glb',
  ('corolla','lod'):S+'corolla_xlo.glb',('gourami','lod'):S+'gourami_xlo.glb',('gclass_a','lod'):S+'gclass_a_s30.glb',('gclass_a','full'):S+'gclass_a_s30.glb',('gclass_c','full'):S+'gclass_c_n10.glb',('gclass_c','lod'):S+'gclass_c_t04.glb',('demon','full'):S+'demon_m1.glb',('demon','lod'):S+'demon_m2.glb'}
DOORS={'gclass_c':4,'corolla':4,'gclass_a':4,'crownvic_taxi':4,'crownvic_police':4,'sprinter':4,'eurovan':4,'gourami':4,'rr_wraith':2}
if __name__=='__main__':
    for a in sys.argv[1:]:
        parts=a.split(':'); name=parts[0]; budget=int(parts[1]) if len(parts)>1 else 80000
        lod=len(parts)>2
        try:
            if lod:
                import shutil
                build(name,budget,grid=(3,3,7),doors=DOORS.get(name,2),tag='_lod')
            else: build(name,budget,doors=DOORS.get(name,2))
        except Exception: traceback.print_exc()
