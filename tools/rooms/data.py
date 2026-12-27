"""RoomsData.lua from out/*.json and the numbers in the asset manifest"""
import json, glob, os
M = json.load(open('/home/claude/assets-wt/assets/manifest.json')); out = ['-- written by tools/rooms/data.py: boxes, glass, lamps and places of the rooms', 'return {']
n = lambda v: ('%.4f' % v).rstrip('0').rstrip('.') if v else '0'
n = lambda v: (lambda s: '0' if s in ('-0', '') else s)(('%.4f' % v).rstrip('0').rstrip('.'))
def row(d, keys): return '{'+','.join(f"{k}={'{'+','.join(n(x) for x in d[k])+'}' if isinstance(d[k], list) else ('true' if d[k] is True else 'false' if d[k] is False else repr(d[k]).replace(chr(39), chr(34)) if isinstance(d[k], str) else n(d[k]))}" for k in keys)+'}'
VERSION = json.load(open('/home/claude/rooms/versions.json')) if os.path.exists('/home/claude/rooms/versions.json') else {}
for f in sorted(glob.glob('/home/claude/rooms/out/*.json')):
    name = os.path.basename(f)[:-5]
    if name == 't': continue
    d = json.load(open(f)); a = M.get('models/'+VERSION.get(name, name)+'.glb', {}).get('assetId', 0)
    out.append(f"    {name}={{asset={a},"); 
    for k, keys in (('solids', 'prs'), ('glass', 'prsca'), ('neon', 'prsc')): out.append(f"        {k}={{"+','.join(row(q, keys) for q in d[k])+'},')
    out.append('        live={'+','.join(row(q, ('p', 'c', 'r', 'b', 'night')) for q in d['live'])+'},'); out.append('        marks={'+','.join(f'["{k}"]={{{",".join(n(x) for x in v)}}}' for k, v in d['marks'].items())+'}},')
out.append('}'); open('/home/claude/ai-startup-sit/src_r55/RoomsData.lua', 'w').write('\n'.join(out)+'\n'); print(len('\n'.join(out)))
