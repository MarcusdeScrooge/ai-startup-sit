"""writes a data module of houses from out/PREFIX_*.json and the manifest: python3 quarter_data.py MANIFEST Module prefix version kind kind ... (the order is the number in the far file)"""
import json,sys,math; m=json.load(open(sys.argv[1])); m=m.get('assets',m); MOD,PRE,VER=sys.argv[2:5]; K=FAR=sys.argv[5:]
def n(x,d=3):
    s=f'{x:.{d}f}'.rstrip('0').rstrip('.'); return '0' if s in('-0','') else s.replace('0.','.',1) if s.startswith('0.') else s.replace('-0.','-.',1) if s.startswith('-0.') else s
def box(q,col=False):
    r=q['r']; o='{p={%s},s={%s}'%(','.join(n(v,2) for v in q['p']),','.join(n(v,2) for v in q['s']))
    if abs(r[4]-1)<1e-4: a=math.atan2(r[2],r[0]); o+='' if abs(a)<1e-4 else ',y='+n(a,4)
    else: o+=',r={%s}'%','.join(n(v,4) for v in r)
    return o+(',c="%s"'%q['c'] if col else '')+'}'
def aid(f): e=m.get('models/'+f); return e['assetId'] if e else '0'
def name(k):
    best=None
    for v in VER.split(','):
        if f'models/{v}_{k}.glb' in m: best=f'{v}_{k}'
    return best or f"{VER.split(',')[0]}_{k}"
L=[f'-- written by tools/rooms/quarter_data.py: boxes, lamps and signs of the houses of module {MOD}','return {']
for k in K:
    d=json.load(open(f'/home/claude/rooms/out/{PRE}_{k}.json')); nm=name(k)
    L.append(' %s={model="%s",asset=%s,far=%d,solids={%s}%s%s%s},'%(k,nm,aid(nm+'.glb'),FAR.index(k)+1,','.join(box(s) for s in d['solids']),',neon={%s}'%','.join(box(s,True) for s in d['neon']) if d['neon'] else '',',live={%s}'%','.join('{p={%s},c="%s",r=%s,b=%s}'%(','.join(n(v,2) for v in s['p']),s['c'],n(s['r'],1),n(s['b'],2)) for s in d['live']) if d['live'] else '',',marks={%s}'%','.join('%s={%s}'%(a,','.join(n(v,2) for v in b)) for a,b in d['marks'].items()) if d['marks'] else ''))
fn=name('far'); L.append(' far={model="%s",asset=%s},'%(fn,aid(fn+'.glb'))); L.append('}'); open(f'/home/claude/ai-startup-sit/src_r55/{MOD}.lua','w').write('\n'.join(L)+'\n'); print(sum(len(x) for x in L),'characters')
