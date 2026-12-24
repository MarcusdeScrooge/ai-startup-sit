"""src/CabinData.lua of the checkout out of the json files next to the cabins."""
import json,sys; sys.path[:0]=['/home/claude/view_cabin']
from styles import STYLE
def lua(x):
    if x is None: return 'nil'
    if isinstance(x,bool): return 'true' if x else 'false'
    if isinstance(x,(int,float)): return ('%.4f'%x).rstrip('0').rstrip('.') if isinstance(x,float) else str(x)
    if isinstance(x,str): return '"%s"'%x
    if isinstance(x,list): return '{'+','.join(lua(v) for v in x)+'}'
    return '{'+','.join('%s=%s'%(k,lua(v)) for k,v in x.items() if v is not None)+'}'
o=['-- Written by tools_cabin/mkdata.py, do not edit: measures of every cabin in studs on the car (nose to -Z, ground at 0).','return {']
for car in STYLE:
    m=json.load(open('/home/claude/out_cabin/cab_%s.json'%car)); m.pop('tris',None); m['kit']='cab_'+car
    for a in m['arms']: a.pop('len',None)
    o.append(' %s=%s,'%(car,lua(m)))
import donors
o.append(' -- cars from the street, by body: whose cabin, scale and offset (tools_cabin/donors.py)'); o.append(' street=%s,'%lua({k:v for k,v in sorted(donors.table().items())}))
o.append('}'); open('/home/claude/ag/cabin/src/CabinData.lua','w').write('\n'.join(o)+'\n'); print('CabinData',len(STYLE))
# stand-in kits for the engine test (play/cabin_fake.luau): names, places and sizes of the real meshes
sys.path.insert(0,'/home/claude/tools'); import gltf
f=['return {']
for car in STYLE:
    j,b,P=gltf.prims('/home/claude/out_cabin/cab_%s.glb'%car); q=[]
    for p in P:
        lo,hi=p['v'].min(0),p['v'].max(0); c=(lo+hi)/2; s=hi-lo; q.append('{"%s",%s}'%(p['names'][-1],','.join('%.3f'%v for v in list(c)+list(s))))
    f.append('["cab_%s"]={%s},'%(car,','.join(q)))
f.append('}'); open('/home/claude/ag/cabin/play/cabin_fake.luau','w').write('\n'.join(f)+'\n')
