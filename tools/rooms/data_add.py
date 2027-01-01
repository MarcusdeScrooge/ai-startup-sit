"""Puts single rooms into RoomsData.lua without touching the others (data.py writes all of them and needs every out/*.json, which a fresh machine does not have).
python3 data_add.py MANIFEST.json name=version ...   e.g. room_montauk=r166_room_montauk"""
import sys, json, re, io, contextlib
A = sys.argv[1:]; src = open('/home/claude/ai-startup-sit/tools/rooms/data.py').read(); src = src[:src.index("VERSION = ")]; src = src.replace("json.load(open('/home/claude/assets-wt/assets/manifest.json'))", "json.load(open(MAN))"); g = dict(MAN=A[0]); exec(src, g); row, n, M = g['row'], g['n'], g['M']
OLD, NEW = ('/home/claude/ai-startup-sit/src_r55/'+f for f in ('RoomsData.lua', 'RoomsMore.lua')); F = {f: open(f).read().rstrip('\n').split('\n') for f in (OLD, NEW)}; assert all(L[-1] == '}' for L in F.values())
for q in A[1:]:
    name, ver = q.split('='); L = F[OLD] if any(l.startswith(f'    {name}={{asset=') for l in F[OLD]) else F[NEW]; d = json.load(open(f'/home/claude/rooms/out/{name}.json')); a = M.get('models/'+ver+'.glb', {}).get('assetId', 0); out = [f"    {name}={{asset={a},"]
    for k, keys in (('solids', 'prs'), ('glass', 'prsca'), ('neon', 'prsc')): out.append(f"        {k}={{"+','.join(row(x, keys) for x in d[k])+'},')
    out.append('        live={'+','.join(row(x, ('p', 'c', 'r', 'b', 'night')) for x in d['live'])+'},'); out.append('        marks={'+','.join(f'["{k}"]={{{",".join(n(x) for x in v)}}}' for k, v in d['marks'].items())+'}},')
    i = next((i for i, l in enumerate(L) if l.startswith(f'    {name}={{asset=')), None)
    if i is None: L[-1:-1] = out
    else:
        j = i+1
        while j < len(L)-1 and not re.match(r'    \w+=\{asset=', L[j]): j += 1
        L[i:j] = out
    print(name, 'asset', a, 'solids', len(d['solids']), 'marks', len(d['marks']))
for f, L in F.items(): open(f, 'w').write('\n'.join(L)+'\n')
