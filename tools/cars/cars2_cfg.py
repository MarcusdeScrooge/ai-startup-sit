"""Configs for the second car set (real-car lookalikes, no badges). Front sign: +1 if the source nose is at +Z."""
import sys,json,re; sys.path.insert(0,'/home/claude/tools'); import carprep,skinprep
DROP=('shadow','logo','emblem','badge','symbol','text_','background','floor','plane0')
INTERIOR=('interior','seat','leather','carpet','dash','fabric','stich','stitch','belt','zuoyi','yibiao','dial','sunvisor','steer','fangxiangpan','speaker','spekaer','display','anniu','kaobei','zhuo','guanjie','jiao_','sheng')
def generic(front_sign,overrides={}):
    def cls(m,node,p):
        if (m or '').startswith('NYD_'): return m[4]
        last=p['names'][-1]
        for k,v in overrides.items():
            if re.search(k,last): return v
        s=(m+' '+node).lower()
        if any(d in s for d in DROP): return None
        front=p['v'][:,2].mean()*front_sign>0
        if 'tire' in s or 'tyre' in s: return 'T'
        if any(k in s for k in ('rim','brake','caliper','rotor','wheel_','wheel ','e92_wheel')) and 'steer' not in s: return 'M'
        if any(k in s for k in INTERIOR): return 'I'
        if 'signal' in s or 'indicator' in s or 'amber' in s: return 'A'
        if any(k in s for k in ('light','lamp','led','highbeam')): return 'L' if front else 'R'
        if 'red' in s: return 'R'
        if any(k in s for k in ('glass','window','glace','windshield')): return 'G'
        if any(k in s for k in ('chrome','chrom','silver','alum','exhaust','exaust','metal_ch','mirror_mat')): return 'C'
        if any(k in s for k in ('paint','body_mat','carosserie','body_p')): return 'P'
        if any(k in s for k in ('black','plastic','carbon','grille','trim','mesh','rubber','frame','etkc','misc')): return 'K'
        return 'X'
    return cls
wheel=lambda cat,m,node,cen,rad,track,axle: cat in ('T','M')
FLIP=[[-1,0,0],[0,1,0],[0,0,-1]]
CARS={
 'civic':dict(classify=generic(+1,{r'^Wheel_.*Tire':'T',r'^Wheel_':'M',r'Body_Mirror':'C',r'Body_Body':'P',r'Body_Black':'K',r'Glass':'G'}),is_wheel=wheel,length=15.0,rot=FLIP,waist=2.6),
 'm3':dict(classify=generic(+1,{r'backlight':'G',r'^Object_4\.':'T',r'e92_paint':'P',r'_paint':'P'}),is_wheel=wheel,length=16.4,rot=FLIP,waist=2.7),
 'challenger':dict(classify=generic(+1,{r'^Object_42$':'T',r'^Object_4[13-7]$':'M',r'^Object_36$':'P',r'^Object_18$':'P',r'^Object_34$':'K',r'^Object_31$':'L',r'^Object_1[012]$':'R'}),is_wheel=wheel,length=17.9,rot=FLIP,waist=2.9),
 'porsche911':dict(steer=r'fangxiangpan',classify=generic(+1,{r'^wheel_(Bk|Ft)_':'T',r'Rim_|wheelbrake':'M',r'Body_[Pp]aint':'P',r'Glass_Dials_Glass':'G',r'Lights':'L'}),is_wheel=wheel,length=16.1,rot=FLIP,waist=2.6),
}
import numpy as np,lodprep
KEEP=()   # R53: classes that arrive already simplified by meshoptimizer and must not be clustered (it leaves cracks)
def decimate(merged,budget=95000,factor=1.0):
    if factor==1.0 and sum(len(m[1]) for m in merged.values())<=budget: return merged
    """Vertex-cluster the heavy hidden/dark groups first so a car stays near the triangle budget."""
    total=sum(len(m[1]) for m in merged.values())
    if total<=budget: return merged
    out={}
    for name,(v,f,n,col) in merged.items():
        cat=name[0] if not name.startswith('W') else name[3]
        cell={'I':.09,'K':.05,'X':.06,'M':.035,'C':.035,'T':.05,'A':.03,'L':.03,'R':.03}.get(cat,.022)*factor
        if cat in KEEP and not name.startswith('W'): out[name]=(v,f,n,col); continue
        if name=='REF' or len(f)<200 or name.endswith(('c7c9cf','c6c9ce')): out[name]=(v,f,n,col); continue
        v2,f2=lodprep.cluster(v,f,cell)
        if len(f2)<8: continue
        used=np.unique(f2); remap=-np.ones(len(v2),np.int64); remap[used]=np.arange(len(used))
        v3=v2[used]; f3=remap[f2]
        out[name]=(v3,f3,lodprep.normals(v3,f3),col)
    now=sum(len(m[1]) for m in out.values())
    print('   decimated',total,'->',now)
    if now>budget*1.08 and factor<40: return decimate(merged,budget,factor*1.6)
    return out
if __name__=='__main__':
    res={}
    for name in sys.argv[1:]:
        info,merged=carprep.prep(f'/home/claude/ai-startup-sit/assets/source/{name}.glb',f'/home/claude/cars/{name}.glb',CARS[name])
        merged=decimate(merged)
        sk=skinprep.build(None,f'/home/claude/cars/{name}_skin.glb',merged=merged,info=info)
        info['skin']=sk; res[name]=info
        print(name,{k:v for k,v in info.items() if k!='skin'},'skin meshes',sk['meshes'],'tris',sk['tris'])
    old=json.load(open('/home/claude/cars/skin_info.json')) if len(sys.argv)>1 else {}
    for n,i in res.items(): old[n+'_skin']=i['skin']
    json.dump(old,open('/home/claude/cars/skin_info.json','w'),indent=1)
    json.dump({n:{k:v for k,v in i.items() if k!='skin'} for n,i in res.items()},open('/home/claude/cars/info2.json','w'),indent=1)
