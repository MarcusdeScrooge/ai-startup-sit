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
    cars2_cfg.KEEP=('P','X','G','J') if name in R53 and not grid else ()
    merged=cars2_cfg.decimate(merged,budget)
    if grid:
        # street bodies: no cabin (the driver stand-in sits in a dark cabin) and no two-sided trim
        merged={k:v for k,v in merged.items() if not k.startswith(('I','H'))}
    out,st=vis.clean(merged,keep_all=lambda n:n.startswith('W'),min_both=999 if grid else 2)
    import proc,normals,pickle
    pz=np.concatenate([m[0][np.unique(m[1])][:,2] for k,m in out.items() if k[:1] in ('P','X') and len(m[1])])
    if info['rear']>np.percentile(pz,99.8)+.6: info['rear']=round(float(np.percentile(pz,99.8))+.15,3) # a tow step is not the tail
    WD='/home/claude/cars3/%s%s_wheels.pkl'%(name,tag)
    pickle.dump(({k:v for k,v in out.items() if k.startswith('W')},info['rad']),open(WD,'wb'))
    if name in WHEELS_FROM:
        # wheels too crude for a close look: borrow the set of another street car, scaled to this one
        W2,r2=pickle.load(open('/home/claude/cars3/%s%s_wheels.pkl'%(WHEELS_FROM[name],tag),'rb'))
        def centre(d,c):
            p=np.concatenate([m[0][np.unique(m[1])] for k,m in d.items() if k[1:3]==c]); return (p.min(0)+p.max(0))/2
        own={k:v for k,v in out.items() if k.startswith('W')}
        cs=sorted({k[1:3] for k in own}); assert cs==sorted({k[1:3] for k in W2}),(cs,list(W2))
        for k in own: out.pop(k)
        for k,(v,f,n,c) in W2.items():
            q=info['rad']/r2; out[k]=((v-centre(W2,k[1:3]))*q+centre(own,k[1:3]),f,n,c)
    out=normals.lamps(out,info,(cfg.get('lampbox') or ()) if name in cars3_cfg.CARS else ())
    ex=cfg.get('exhaust_src') if name in cars3_cfg.CARS else None
    pn,tips=proc.build(info,out,engine=ENGINE.get(name,'front'),exhaust=False if ex else TIPS.get(name,True))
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
    skin2.PLAIN_WHEELS=name in WHEELS_FROM
    import texbake
    L=(carprep3 if name in cars3_cfg.CARS else carprep).LAST
    src=texbake.Source(L['src'],L['R'],L['s'],L['t'],L['cfg'])
    sk=skin2.build(out,info,f'/home/claude/cars3/{name}{tag}_v3.glb',door=door,fixed=set(pn),tex=(src,1024,normals.source_normals(src,L['src'],L['R'],L['cfg'],GEONORM.get(name))))
    skin2.GRID=(5,4,12)
    info['v3']=sk; json.dump(info,open(f'/home/claude/cars3/{name}{tag}_info.json','w'),indent=1)
    T,C=carview.load_v3(f'/home/claude/cars3/{name}{tag}_v3.glb',(.75,.12,.1),door_open=1.0,doors=sk['doors'])
    carview.sheet(T,C,f'/home/claude/cars3/{name}{tag}.png')
    print(name,'L',info['length'],'W',info['width'],'H',info['height'],'axle',info['axle'],'rad',info['rad'],'tris',sk['tris'],'meshes',sk['meshes'],st,flush=True)
R53=('rrs23','kaveria','ghostk','spectra','aervelto','six6c','valore','urusk')
CFG2=dict(cars2_cfg.CARS)
import cars_cfg
for k,v in getattr(cars_cfg,'CARS',{}).items(): CFG2.setdefault(k,v)
ENGINE={'porsche911':'rear'}
WHEELS_FROM={'eurovan':'corolla'}
GEONORM={'gclass_c':28}
TIPS={k:'hidden' for k in ('ironvale69','sportcoupe','porsche911','civic','challenger','demon','rr_wraith','bmw_e46gtr','gclass_c')}
S='/home/claude/simp/'
SRCFILE={('bmw_e46gtr','full'):'/home/claude/cand/bmw_e46gtr.glb',('civic','full'):S+'civic_hi.glb',('challenger','full'):S+'challenger_hi.glb',('porsche911','full'):S+'porsche911_hi.glb',
  ('crownvic_taxi','lod'):'/home/claude/cand/crownvic_taxi.glb',('crownvic_police','lod'):'/home/claude/cand/crownvic_police.glb',('sprinter','lod'):'/home/claude/cand/sprinter.glb',('eurovan','lod'):'/home/claude/cand/eurovan.glb',
  ('corolla','lod'):S+'corolla_hi.glb',('gourami','lod'):S+'gourami_hi.glb',('gclass_a','lod'):S+'gclass_a_s30.glb',('gclass_a','full'):S+'gclass_a_s30.glb',('gclass_c','full'):S+'gclass_c_n10.glb',('gclass_c','lod'):S+'gclass_c_n10.glb',('demon','full'):S+'demon_m1.glb',('demon','lod'):S+'demon_m2.glb'}
SRCFILE[('rr_wraith','full')]='/home/claude/cand/rr_wraith.glb'
for _n in ('fairheaven80','wagon80','urban10','lightbody85','conquer89'): SRCFILE[(_n,'lod')]=f'/home/claude/cand/{_n}.glb'
# R52
for _n in ('alamo78','carter98','illinois90','murphy92','kiri94','sialia68','trinity03','negot80','chapman73','ace11','shvantrav','illtaxi90','murphy97','shvanamb','lct95'): SRCFILE[(_n,'lod')]=f'/home/claude/cand/{_n}.glb'
for _n in ('saba95','phoenix71','asti89','tozzo98','kiri94r','rod33','canyon75','goblin12','zhiga07','niva4','mohawk'): SRCFILE[(_n,'full')]=f'/home/claude/cand/{_n}.glb'
SRCFILE[('ironvale69','full')]='/home/claude/simp/ironvale69_m2.glb'
SRCFILE[('sportcoupe','full')]='/home/claude/cand/sportcoupe.glb'
for _n in ('rrs23','kaveria','ghostk','spectra','aervelto','six6c','valore','urusk'): SRCFILE[(_n,'full')]=f'/home/claude/cand4/s1/{_n}_q.glb'   # R53
ORIG=dict(SRCFILE)   # R50: the build reads the versions without makers' marks (tools/debadge.py)
import os as _os
SRCFILE={k:(f'/home/claude/nb/{k[0]}_{k[1]}.glb' if _os.path.exists(f'/home/claude/nb/{k[0]}_{k[1]}.glb') else v) for k,v in SRCFILE.items()}
DOORS={**{n:4 for n in ('rrs23','kaveria','ghostk','urusk')},**{n:4 for n in ('carter98','illinois90','illtaxi90','murphy92','murphy97','kiri94','kiri94r','sialia68','trinity03','negot80','chapman73','ace11','asti89','tozzo98','zhiga07')},'ironvale69':2,'fairheaven80':4,'wagon80':4,'urban10':4,'lightbody85':2,'conquer89':2,'sportcoupe':2,'gclass_c':4,'corolla':4,'gclass_a':4,'crownvic_taxi':4,'crownvic_police':4,'sprinter':4,'eurovan':4,'gourami':4,'rr_wraith':2}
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
