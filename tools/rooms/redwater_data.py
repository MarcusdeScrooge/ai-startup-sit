"""writes src_r55/RedwaterData.lua from out/rw_*.json and the manifest. python3 redwater_data.py MANIFEST"""
import json,sys,math; m=json.load(open(sys.argv[1])); m=m.get('assets',m); K=['walk_red','walk_tan','walk_dark','walk_plum','brown','block_red','block_tan','tower','corner','corner2','royale','store','store2','diner','el_span','el_station','el_end','el_west','el_car','hoop','taco']
FAR=['walk_red','walk_tan','walk_dark','walk_plum','brown','block_red','block_tan','tower','corner','corner2','royale','store','store2','diner','el_span','el_station','el_end','el_west','el_car','taco']
def n(x,d=3):
    s=f'{x:.{d}f}'.rstrip('0').rstrip('.'); return '0' if s in('-0','') else s.replace('0.','.',1) if s.startswith('0.') else s.replace('-0.','-.',1) if s.startswith('-0.') else s
def box(q,col=False):
    r=q['r']; o='{p={%s},s={%s}'%(','.join(n(v,2) for v in q['p']),','.join(n(v,2) for v in q['s']))
    if abs(r[4]-1)<1e-4: a=math.atan2(r[2],r[0]); o+='' if abs(a)<1e-4 else ',y='+n(a,4)
    else: o+=',r={%s}'%','.join(n(v,4) for v in r)
    return o+(',c="%s"'%q['c'] if col else '')+'}'
def aid(f): e=m.get('models/'+f); return e['assetId'] if e else '0'
L=['-- written by tools/rooms/redwater_data.py: boxes, lamps and signs of the houses of REDWATER (R149)','return {']
for k in K:
    d=json.load(open(f'/home/claude/rooms/out/rw_{k}.json')); name='r149b_'+k if 'models/r149b_%s.glb'%k in m else 'r149_'+k
    L.append(' %s={model="%s",asset=%s,far=%d,solids={%s}%s%s%s},'%(k,name,aid(name+'.glb'),FAR.index(k)+1 if k in FAR else 0,','.join(box(s) for s in d['solids']),',neon={%s}'%','.join(box(s,True) for s in d['neon']) if d['neon'] else '',',live={%s}'%','.join('{p={%s},c="%s",r=%s,b=%s}'%(','.join(n(v,2) for v in s['p']),s['c'],n(s['r'],1),n(s['b'],2)) for s in d['live']) if d['live'] else '',',marks={%s}'%','.join('%s={%s}'%(a,','.join(n(v,2) for v in b)) for a,b in d['marks'].items()) if d['marks'] else ''))
fn='r149b_far' if 'models/r149b_far.glb' in m else 'r149_far'
L.append(' far={model="%s",asset=%s},'%(fn,aid(fn+'.glb'))); L.append('}'); open('/home/claude/ai-startup-sit/src_r55/RedwaterData.lua','w').write('\n'.join(L)+'\n'); print(sum(len(x) for x in L),'characters')
