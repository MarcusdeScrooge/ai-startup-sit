import sys; sys.path.insert(0,'/home/claude/tools'); import carprep,json
def goblin_cls(m,node,p):
    if m=='car_shadow' or m=='clearcoat': return None
    if m=='car_tire': return 'T'
    if m=='car_glass': return 'G'
    if m=='car_body': return 'M' if ('wheel' in node or 'brake' in node) else 'P'
    return 'X'
def taxi_cls(m,node,p):
    front=p['v'][:,2].mean()>0
    t={'Paint_body':'P','Windows_glass':'G','Light_stop':'R','Light_signal':'A','Tire':'T','material':'M','material_0':'M',
       'Backblack':'K','Plastic':'K','Bump':'K','Logo':'X','Number':'X','Mirror':'C','Mirror.001':'C'}
    if m=='Light_glass': return 'L' if front else 'R'
    if m.startswith('Interior'): return 'I'
    if m.startswith('Frame'): return 'C'
    return t.get(m,'X')
def gourami_cls(m,node,p):
    if m in ('Background','FloorTiles','FloorChrome','FloorColour'): return None
    front=p['v'][:,2].mean()<0
    t={'Paint':'P','Glass':'G','Chrome':'C','Tire':'T','BlackWheel':'M','SilverWheel':'M','BrakeDisc':'M','Caliper':'M',
       'GlossBlack':'K','MatteBlack':'K','Mesh':'K','RearLightInner':'R','RearLED':'R','IndicatorLED':'A','Logo':'C'}
    if m=='LightGlass': return 'L' if front else 'R'
    return t.get(m,'X')
wheel_any=lambda cat,m,node,cen,rad,track,axle: cat in ('T','M')
goblin_wheel=lambda cat,m,node,cen,rad,track,axle: cat in ('T','M')
CARS={
 'goblin':dict(classify=goblin_cls,is_wheel=goblin_wheel,length=16.8,waist=2.4,texsplit=('P',),front_split=0.1,paint_lum=0.04),
 'taxi':dict(classify=taxi_cls,is_wheel=wheel_any,length=18.6,rot=[[-1,0,0],[0,1,0],[0,0,-1]],waist=3.0),
 'gourami':dict(classify=gourami_cls,is_wheel=wheel_any,length=18.0,waist=2.9),
}
if __name__=='__main__':
    res={}
    for name in sys.argv[1:]:
        info,merged=carprep.prep(f'/home/claude/ai-startup-sit/assets/source/{name}.glb',f'/home/claude/cars/{name}.glb',CARS[name])
        res[name]=info; print(name,info)
    json.dump(res,open('/home/claude/cars/info.json','w'),indent=1)
