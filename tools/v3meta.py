"""Write r41/v3meta.lua (G.V3 kit metadata) from the build info JSON files."""
import json
KITS=[('civic_v3','civic'),('e46_v3','bmw_e46gtr'),('challenger_v3','challenger'),('porsche911_v3','porsche911'),('gclass_v3','gclass_c'),
      ('wraith_v3','rr_wraith'),('taxi_t3','crownvic_taxi_lod'),('corolla_t3','corolla_lod'),('sprinter_t3','sprinter_lod'),('eurovan_t3','eurovan_lod'),
      ('gourami_t3','gourami_lod'),('gclass_t3','gclass_c_lod'),('police_t3','crownvic_police_lod')]
def num(x,d=3): return ('%.*f'%(d,x)).rstrip('0').rstrip('.') if d!=3 else '%.3f'%x
out=['G.V3={']
for kit,src in KITS:
    d=json.load(open(f'/home/claude/cars3/{src}_info.json')); v=d['v3']; g=v['grid']
    grid='grid={'+','.join(f"{a}={{{','.join('%.3f'%t for t in g[a])}}}" for a in 'xyz')+'}'
    doors='doors={'+','.join(f"{s}={{x={h['x']},z={h['z']},z1={h['z1']},y0={h['y0']},y1={h['y1']}}}" for s,h in v['doors'].items())+'}'
    ex='exhaust={'+','.join('{'+','.join(str(t) for t in tip)+'}' for tip in d.get('exhaust',[]))+'}'
    dims=f"dims={{front={d['front']},rear={d['rear']},width={d['width']},height={d['height']},axle={d['axle']},rad={d['rad']},track={d['track']}}}"
    st=v.get('steer')
    steer=(',steer={c={'+','.join(str(t) for t in st['c'])+'},n={'+','.join(str(t) for t in st['n'])+'},r='+str(st['r'])+'}') if st else ''
    out.append(f" {kit}={{{grid},{doors},{ex},{dims}{steer}}},")
out.append('}')
open('/home/claude/r41/v3meta.lua','w').write('\n'.join(out)+'\n')
print('\n'.join(o[:160] for o in out))
