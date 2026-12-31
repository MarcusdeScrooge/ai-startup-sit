"""R154: the map of the whole island. The city, REDWATER, CORAL BAY and the airport are taken from the pictures that are there already, the land between them, its woods,
shores and roads, the hills (without letters), the houses round the park are drawn new.
python3 island.py LANDGEO.json OLD_TILES_DIR OUT_DIR [quarter.json ...]   (tools/land/dump.luau, tools/map/plan.luau; /tmp/h10.txt, hroad.txt, hhouses.txt from the hills)"""
import json, cv2, numpy as np, math, sys, os
from PIL import Image, ImageDraw, ImageFont
J = json.load(open(sys.argv[1])); T, O = sys.argv[2], sys.argv[3]; os.makedirs(O, exist_ok=True)
X0, Z0, WW, HH = -5000, -4800, 12400, 10400; S = .75; W, H = int(WW*S), int(HH*S); SH = 4; K = 1 << SH
bgr = lambda h: (h & 255, (h >> 8) & 255, (h >> 16) & 255); P = lambda x, z: ((x-X0)*S, (z-Z0)*S); ip = lambda x, z: (int(round((x-X0)*S*K)), int(round((z-Z0)*S*K)))
rng = np.random.default_rng(154)
def rect(im, x0, z0, x1, z1, c): cv2.rectangle(im, ip(x0, z0), ip(x1, z1), c, -1, cv2.LINE_AA, SH)
def poly(im, pts, c): cv2.fillPoly(im, [np.array([ip(*p) for p in pts], np.int32)], c, cv2.LINE_AA, SH)
def line(im, a, b, w, c): cv2.line(im, ip(*a), ip(*b), c, max(1, int(round(w*S))), cv2.LINE_AA, SH)
def way(im, pts, w, c): cv2.polylines(im, [np.array([ip(*p) for p in pts], np.int32)], False, c, max(1, int(round(w*S))), cv2.LINE_AA, SH)
def quad(x, z, w, d, a): c, s = math.cos(a), math.sin(a); return [(x+u*c+v*s, z-u*s+v*c) for u, v in ((-w/2, -d/2), (w/2, -d/2), (w/2, d/2), (-w/2, d/2))]
def noise(sig, seed):
    s = max(1, sig/4); r = np.random.default_rng(seed).normal(size=(int(H/s)+2, int(W/s)+2)).astype(np.float32); r = cv2.GaussianBlur(r, (0, 0), 2); r /= r.std(); return cv2.resize(r, (W, H), interpolation=cv2.INTER_CUBIC)
# ---- sea and land from the depth of the coast
D = np.array(J['depth'], np.float32); gx = (np.arange(W)/S+X0+6200)/16-.5; gz = (np.arange(H)/S+Z0+5504)/16-.5; mx, mz = np.meshgrid(gx.astype(np.float32), gz.astype(np.float32)); dep = cv2.remap(D, mx, mz, cv2.INTER_CUBIC, borderMode=cv2.BORDER_REPLICATE); del mx, mz
im = np.empty((H, W, 3), np.uint8); im[:] = bgr(0x173A52); land = np.clip(dep/1.6+.5, 0, 1); GRASS, SAND, EDGE, ROAD = 0x4C6F55, 0xC9B586, 0x26303A, 0xAEB9C5
q = cv2.resize((land > .5).astype(np.uint8), (W//4, H//4)); own = [tuple(r) for r in J['own']]
def cell(x, z): return int((x-X0)*S/4), int((z-Z0)*S/4)
for r in own:
    if r[1] < -4000: continue
    a, b = cell(r[0], r[1]), cell(r[2], r[3]); q[max(0, a[1]):b[1], max(0, a[0]):b[0]] = 1
d = cv2.resize(cv2.distanceTransform(1-q, cv2.DIST_L2, 5)*4/S, (W, H)); n1, n2 = noise(60, 1), noise(260, 2)
for y in range(0, H, 512):
    s = slice(y, y+512); a = im[s].astype(np.float32); a += np.exp(-d[s]/70)[..., None]*np.array([34, 36, 20], np.float32)+np.exp(-d[s]/16)[..., None]*np.array([26, 30, 24], np.float32)
    g = np.array(bgr(GRASS), np.float32)+n1[s][..., None]*np.array([4, 6, 3.5], np.float32)+n2[s][..., None]*np.array([3, 5, 3], np.float32); sh = np.clip((34+n1[s]*7-dep[s])/9, 0, 1)[..., None]; g = g*(1-sh)+np.array(bgr(SAND), np.float32)*sh; l = land[s][..., None]; im[s] = np.clip(a*(1-l)+g*l, 0, 255).astype(np.uint8)
del d, n1
# ---- the pictures that are there: 12000 x 9250 studs from -4800,-4600 in 6 x 5 pieces
ov, oh = int(12000*S), int(9250*S); old = np.zeros((oh, ov, 3), np.uint8); have = np.zeros((oh, ov), np.uint8)
for c in range(6):
    for r in range(5):
        f = [p for p in (f'{T}/r149_map_{c+1}{r+1}.png', f'{T}/r120_map_{c+1}{r+1}.png') if os.path.exists(p)]
        if not f: continue
        x0, x1, y0, y1 = int(c*ov/6), int((c+1)*ov/6), int(r*oh/5), int((r+1)*oh/5); old[y0:y1, x0:x1] = cv2.resize(cv2.imread(f[0]), (x1-x0, y1-y0), interpolation=cv2.INTER_LANCZOS4); have[y0:y1, x0:x1] = 1
soft = cv2.GaussianBlur(old, (0, 0), 1.1); old = np.clip(old.astype(np.int16)*3//2-soft.astype(np.int16)//2, 0, 255).astype(np.uint8)
ox, oz = int((-4800-X0)*S), int((-4600-Z0)*S)
def paste(x0, z0, x1, z1, only=None, r=0):
    a, b = [int(round(v)) for v in P(x0, z0)], [int(round(v)) for v in P(x1, z1)]; m = np.zeros((b[1]-a[1], b[0]-a[0]), np.uint8)
    if r: cv2.rectangle(m, (r, 0), (m.shape[1]-r, m.shape[0]), 255, -1); cv2.rectangle(m, (0, r), (m.shape[1], m.shape[0]-r), 255, -1); [cv2.circle(m, p, r, 255, -1, cv2.LINE_AA) for p in ((r, r), (m.shape[1]-r-1, r), (r, m.shape[0]-r-1), (m.shape[1]-r-1, m.shape[0]-r-1))]
    else: m[:] = 255
    src = old[a[1]-oz:b[1]-oz, a[0]-ox:b[0]-ox]; ok = have[a[1]-oz:b[1]-oz, a[0]-ox:b[0]-ox]*(m if only is None else np.minimum(m, only(src))); k = ok[..., None].astype(np.float32)/255; v = im[a[1]:b[1], a[0]:b[0]]; v[:] = (v*(1-k)+src*k+.5).astype(np.uint8)
paste(-2936, -1572, 2936, 4520); paste(-4520, 860, -3400, 1964); paste(-3402, 988, -2930, 1964); paste(-4520, 1960, -3400, 3120, r=30); paste(-4480, 40, -3980, 470, r=20); paste(3480, 540, 5560, 1135); paste(2930, 860, 3490, 940); paste(4300, 1500, 6900, 3700, r=30); paste(2930, 1132, 3336, 1468, r=12)
paste(2850, 2552, 4310, 2648); paste(-4260, 4070, -3860, 4470, r=150)
for z, l, w in ((628, 124, 44), (1990, 152, 52), (3108, 110, 40), (3945, 131, 46)): paste(2930, z-w/2-2, 2936+l+3, z+w/2+2)
rect(im, 2930, 428-19, 2936+102, 428+19, bgr(0x6E6255)); [line(im, (2940+k*10, 410), (2940+k*10, 446), 1.3, bgr(0x5C5146)) for k in range(10)]
# ---- the hills
g = np.array(list(map(float, open('/tmp/h10.txt').read().split())), np.float32).reshape(-1, 465); g = cv2.GaussianBlur(g, (0, 0), 1.); hx, hy = [int(round(v)) for v in P(-2320, -4460)]; hw, hh = int(4640*S), int(2890*S); Y = cv2.resize(g, (hw, hh), interpolation=cv2.INTER_CUBIC)
gx, gz = np.gradient(cv2.GaussianBlur(Y, (0, 0), 6*S), axis=1)*S, np.gradient(cv2.GaussianBlur(Y, (0, 0), 6*S), axis=0)*S; L = np.array([-.55, .7, -.45]); L /= np.linalg.norm(L); k = 1.9; n = np.stack([-gx*k, np.ones_like(gx), -gz*k], -1); n /= np.linalg.norm(n, axis=-1, keepdims=True); lit = (n@L).astype(np.float32)/L[1]
hill = np.clip((Y-2.)/10, 0, 1); t = np.clip(Y/290, 0, 1)[..., None]; col = np.array(bgr(GRASS), np.float32)*(1-t)+np.array(bgr(0x7C8A5E), np.float32)*t; col += n2[hy:hy+hh, hx:hx+hw, None]*np.array([3, 5, 3], np.float32); col *= np.clip(.42+.6*lit, .35, 1.35)[..., None]; v = im[hy:hy+hh, hx:hx+hw]; v[:] = np.clip(v*(1-hill[..., None])+col*hill[..., None], 0, 255).astype(np.uint8)
HR = [], []
for l in open('/tmp/hroad.txt'): a = l.split(); (HR[0] if a[0] == 'P' else HR[1]).append(tuple(map(float, a[1:])))
# ---- woods: no crown on a road, a house, a shore
mask = (dep > 44).astype(np.uint8)*255
for r in own: rect(mask, r[0]-8, r[1]-8, r[2]+8, r[3]+8, 0)
hm = np.zeros_like(mask); hm[hy:hy+hh, hx:hx+hw] = ((Y > .6) & (Y < 215)).astype(np.uint8)*255; mask = np.maximum(mask, hm); rect(mask, -1500, -2300, 1500, -1500, 0)
Q = [json.load(open(f)) for f in sys.argv[4:]]
for w in J['paths']: way(mask, [p[:2] for p in w['p'][::3]], w['half']*2+30, 0)
way(mask, HR[0], 60, 0)
for s in J['streets']: line(mask, s[:2], s[2:], 74, 0)
for q_ in Q:
    for h in q_['houses']: c = h['cf']; cv2.circle(mask, ip(c[0], c[2]), int((34 if h['k'][:3] in ('fam', 'pil', 'cub', 'gar') else 70)*S*K), 0, -1, cv2.LINE_AA, SH)
    for g_ in q_['ground']:
        if g_['k'] in ('Apron', 'Dirt', 'Court', 'Drive'): c, s_ = g_['cf'], g_['s']; rect(mask, c[0]-s_[0]/2-6, c[2]-s_[2]/2-6, c[0]+s_[0]/2+6, c[2]+s_[2]/2+6, 0)
cv2.circle(mask, ip(170, 4716), int(76*S*K), 0, -1, cv2.LINE_AA, SH); cv2.circle(mask, ip(-760, 4716), int(80*S*K), 0, -1, cv2.LINE_AA, SH)
trees = []
for _ in range(62000):
    x, z, q_ = rng.uniform(-4750, 7200), rng.uniform(-4420, 5150), rng.uniform(10, 19); u, v = P(x, z)
    if mask[int(v), int(u)] and (n2[int(v), int(u)] > (.9 if z > 4500 or (z > 800 and x > 2900) else -.55)): trees.append((z, x, q_))
sh = np.zeros((H, W), np.uint8)
for z, x, r in trees: cv2.circle(sh, ip(x+r*.35, z+r*.5), int(r*S*K), 255, -1, cv2.LINE_AA, SH)
sh = cv2.GaussianBlur(sh, (0, 0), 2)
for y in range(0, H, 512): k = sh[y:y+512, :, None].astype(np.float32)/255*.45; im[y:y+512] = (im[y:y+512]*(1-k)+np.array(bgr(0x17301F), np.float32)*k).astype(np.uint8)
tone = lambda c, k: tuple(int(min(255, v*k)) for v in bgr(c))
for z, x, r in sorted(trees): k = rng.uniform(.86, 1.14); cv2.circle(im, ip(x, z), int(r*S*K), tone(0x46774E, k), -1, cv2.LINE_AA, SH); cv2.circle(im, ip(x-r*.25, z-r*.3), int(r*.55*S*K), tone(0x5F9061, k), -1, cv2.LINE_AA, SH)
# ---- BATTERY PARK
for a in ((170, 4520, 170, 4920, 16), (-690, 4716, 110, 4716, 14), (-760, 4520, -760, 4650, 14), (-1620, 4520, -1620, 4822, 12), (1100, 4520, 1100, 4884, 12), (230, 4716, 1100, 4716, 12)): line(im, a[:2], a[2:4], a[4], bgr(0x9FA88F))
cv2.circle(im, ip(170, 4716), int(62*S*K), bgr(0xA79F92), -1, cv2.LINE_AA, SH); cv2.circle(im, ip(170, 4716), int(30*S*K), bgr(0x8A6A5B), -1, cv2.LINE_AA, SH); cv2.circle(im, ip(170, 4716), int(8*S*K), bgr(0xD8B565), -1, cv2.LINE_AA, SH)
cv2.circle(im, ip(-760, 4716), int(69*S*K), bgr(0x8E6450), -1, cv2.LINE_AA, SH); cv2.circle(im, ip(-760, 4716), int(61*S*K), bgr(0x9A9080), -1, cv2.LINE_AA, SH)
# ---- R158: the plates beside the park, where lone towers stood in the old pictures
for r_ in ((-2790, -1560, -1700, -52), (1500, -1560, 2790, -52), (1740, -60, 1950, 392), (1990, -60, 2790, 250)): rect(im, *r_, bgr(0x4B5563))
# ---- R160: the lawns and trees of the city, the belt that runs over into the woods (tools/map/green.luau)
if os.path.exists('/tmp/green.json'):
    GR = json.load(open('/tmp/green.json')); occ = json.load(open('/tmp/lawns.json')) if os.path.exists('/tmp/lawns.json') else []
    for r_ in ((-2936, -1572, -2790, 1000), (-2936, 1964, -2790, 4520), (2790, -1572, 2936, 4520), (-2936, -1572, 2936, -1560)): rect(im, *r_, bgr(0x4B5563))
    for r_ in ((-2944, -1580, -2872, -740), (-2944, -656, -2850, 580), (-2944, 660, -2846, 860), (2872, -1580, 2944, -1150), (2872, -1080, 2944, -700), (2872, -620, 2944, -110), (2850, -50, 2944, 290)): rect(im, *r_, bgr(GRASS))
    for l in GR['belt']+GR['lawns']: rect(im, *l['q'], bgr(GRASS if l in GR['belt'] else 0x4F7350))
    for l in GR['lawns']:
        q_ = l['q']; cx, cz = (q_[0]+q_[2])/2, (q_[1]+q_[3])/2
        if l['k'] == 2: line(im, (q_[0], cz), (q_[2], cz), 9, bgr(0x9FA88F)); line(im, (cx, q_[1]), (cx, q_[3]), 9, bgr(0x9FA88F)); cv2.circle(im, ip(cx, cz), int(24*S*K), bgr(0x9FA88F), -1, cv2.LINE_AA, SH); cv2.circle(im, ip(cx, cz), int(9*S*K), bgr(0x4C8FB0), -1, cv2.LINE_AA, SH)
        if l['k'] == 3: line(im, *(((q_[0], cz), (q_[2], cz)) if q_[2]-q_[0] >= q_[3]-q_[1] else ((cx, q_[1]), (cx, q_[3]))), 9, bgr(0x9FA88F))
    for l in GR['belt']+GR['lawns']:
        for t_ in l['t']: r = t_[2]*.42; cv2.circle(im, ip(t_[0]+r*.35, t_[1]+r*.5), int(r*S*K), bgr(0x2F4A38), -1, cv2.LINE_AA, SH)
        for t_ in l['t']: r = t_[2]*.42; k = rng.uniform(.86, 1.14); cv2.circle(im, ip(t_[0], t_[1]), int(r*S*K), tone(0x46774E, k), -1, cv2.LINE_AA, SH); cv2.circle(im, ip(t_[0]-r*.25, t_[1]-r*.3), int(r*.55*S*K), tone(0x5F9061, k), -1, cv2.LINE_AA, SH)
# ---- roads
roads = [(p, w['half']*2, 1) for w in J['paths'] for p in [[q[:2] for q in w['p'][::2]]+[w['p'][-1][:2]]]]+[([s[:2], s[2:]], 35, 0) for s in J['streets']]+[([s[:2], s[2:]], 36, 0) for s in HR[1]]+[(HR[0], 32, 1)]
for p, w, main in roads: way(im, p, w+10, bgr(EDGE))
for p, w, main in roads: way(im, p, w, bgr(0xC4CDD6 if main and w > 30 else ROAD))
for p, w, main in roads:
    if main and w > 30: way(im, p, 3.4, bgr(0xE9C46A))
line(im, (3560, 1010), (3560, 1690), 45, bgr(0x2A3540)); line(im, (3560, 940), (3560, 1760), 35, bgr(0xC4CDD6)); line(im, (3560, 900), (3560, 1800), 3.4, bgr(0xE9C46A))
line(im, (-4386, 240), (-4386, 900), 36, bgr(EDGE)); line(im, (-4386, 240), (-4386, 900), 26, bgr(ROAD)); line(im, (1186, -80), (1290, -80), 35, bgr(ROAD)); line(im, (3500, 900), (5900, 900), 44, bgr(ROAD))
for x in (-2010, 1840): line(im, (x, 4240), (x, 4300), 32, bgr(ROAD))
line(im, (-2800, 620), (-2760, 620), 35, bgr(ROAD)); rect(im, -187-74, -3326, -187+74, -3254, bgr(0xB9B3A6))
# ---- houses: the suburb, the quarters
def house(x, z, w, d, a, h, c):
    s = np.zeros((int(260*S), int(260*S)), np.uint8); global im
    for i in range(0, int(h*.3)+4, 3): cv2.fillPoly(im, [np.array([ip(px+i, pz+i*1.2) for px, pz in quad(x, z, w, d, a)], np.int32)], tone(0x1C2A2A, 1), cv2.LINE_AA, SH)
def roof(x, z, w, d, a, c): k = rng.uniform(.92, 1.08); poly(im, quad(x, z, w, d, a), tone(c, .7*k)); poly(im, quad(x-.8, z-.8, w-6, d-6, a), tone(c, k))
RO = dict(ranch=0x7A6256, ranch2=0x566470, casa=0x8A4A3E, casa2=0x5A6B5E)
for l in open('/tmp/hhouses.txt'):
    k, x, z, yaw = l.split()[:4]; x, z = float(x), float(z); s_ = -1 if float(yaw) > 1 else 1; casa = k.startswith('casa'); g_ = -33.6 if casa else 35.4
    rect(im, min(x+s_*(g_-7), x+s_*(g_+7)), min(z, z+s_*50), max(x+s_*(g_-7), x+s_*(g_+7)), max(z, z+s_*50), bgr(0x8C96A0)); house(x, z, 50, 36, 0, 14, 0); roof(x, z, 50, 36, 0, RO[k]); roof(x+s_*g_, z+s_*2, 19, 26, 0, RO[k])
GC = dict(Apron=0x77808A, Way=0x4E5863, Dirt=0x6B5D4C, Plate=0xB9A24A, Pad=0x868B90, Court=0x5B8A7C, Alley=0x6E7780, Lot=0x7C848C, Sand=0xC2A87C, Lawn=0x4F7350, Drive=0x6E7780, Yard=0x7F7A72, Path=0x9A9F98, Deck=0xB79A70, Hedge=0x31573A, Fence=0x3C464E, Quay=0xC9A95A, El=0x2E4A40)
for q_ in Q:
    for g_ in sorted(q_['ground'], key=lambda g_: g_['cf'][1]+g_['s'][1]/2):
        if g_['k'] in GC and abs(g_['cf'][4]-1) > 1 or g_['k'] in GC: c, s_ = g_['cf'], g_['s']; a = math.atan2(c[5], c[3]); poly(im, quad(c[0], c[2], max(s_[0], 3), max(s_[2], 3), a), bgr(GC[g_['k']]))
HT = dict(shingle_a=40, shingle_b=40, shingle_c=40, dune=26, cot_a=22, cot_b=22, windmill=60, light=100, shack=14, twin=400, mans=170, slab=300, brick=150, glass=380, deco=260, modern=220, span=22, half=22, gate=26, tudor=34, manor=34, manor2=34, stone=30, stone2=30, carriage=22, crane=60, ship=40, stack_a=26, stack_b=18, fam_a=28, fam_b=28, fam_c=28, garden=38, deli=34, auto=18, pile_a=12, pile_b=9, cubes=8, press=12, mag=30, terr_a=30, terr_b=30, garages=10, yards=0, school=46, walk_red=60, walk_tan=60, walk_dark=60, walk_plum=60, brown=46, block_red=70, block_tan=70, tower=140, town_a=62, town_b=62, museum=50, museum_in=0, gem=0); CO = dict(shingle_a=0x6E675C, shingle_b=0x5C5A56, shingle_c=0x7A6A58, dune=0xD9D6CC, cot_a=0x615D57, cot_b=0x8A8072, windmill=0x7D7466, light=0xF0ECE2, shack=0xC9B48A, twin=0xA89A84, mans=0x9A8F7C, slab=0x8FA0B0, brick=0x94725E, glass=0x7F9BB0, deco=0xA99B82, modern=0x9AA7B4, span=0x8D8579, half=0x8D8579, gate=0x8D8579, tudor=0x5A5F66, manor=0x575C64, manor2=0x4C535B, stone=0x6B5C54, stone2=0x4E5B63, carriage=0x5D6168, crane=0xD9A23A, ship=0x7A3A30, stack_a=0x2F5A78, stack_b=0x8C4A2C, fam_a=0x5E5A57, fam_b=0x4B5054, fam_c=0x6B5A4E, garden=0x7A6A62, deli=0x8A7A66, auto=0x8C4A3C, pile_a=0x7A5140, pile_b=0x5F6B73, cubes=0x8F8F8A, press=0xC98A2F, mag=0xB8553C, terr_a=0x7E6F5A, terr_b=0x6E4A40, garages=0x6A6058, yards=0x6E6A48, school=0x8C4A3C, walk_red=0x7F5044, walk_tan=0x9A8468, walk_dark=0x5E4A44, walk_plum=0x6E4F5A, brown=0x6E4C3E, block_red=0x8A5444, block_tan=0xA08A68, tower=0x9C6B56, town_a=0xB5AA92, town_b=0x8A6A58, museum=0xD6CBB2)
SZ = dict(shingle_a=(118, 40), shingle_b=(118, 40), shingle_c=(118, 40), dune=(78, 34), cot_a=(36, 28), cot_b=(36, 28), windmill=(22, 22), light=(46, 30), shack=(28, 18), twin=(154, 104), mans=(142, 100), slab=(122, 94), brick=(104, 90), glass=(96, 96), deco=(132, 102), modern=(116, 84), span=(120, 38), half=(60, 38), gate=(160, 38), tudor=(70, 42), manor=(98, 46), manor2=(98, 46), stone=(76, 42), stone2=(76, 42), carriage=(50, 36), crane=(12, 208), ship=(276, 44), stack_a=(43, 25), stack_b=(43, 25), fam_a=(32, 46), fam_b=(32, 46), fam_c=(32, 46), garden=(122, 62), deli=(46, 46), auto=(76, 44), pile_a=(50, 15), pile_b=(33, 15), cubes=(28, 17), press=(44, 18), mag=(100, 11), terr_a=(105, 40), terr_b=(105, 40), garages=(84, 20), yards=(100, 5), school=(142, 50), walk_red=(48, 46), walk_tan=(48, 46), walk_dark=(48, 46), walk_plum=(48, 46), brown=(100, 42), block_red=(74, 50), block_tan=(74, 50), tower=(84, 66), town_a=(100, 42), town_b=(100, 42), museum=(224, 110))
for q_ in Q:
    hs = [(h['k'], h['cf']) for h in q_['houses'] if h['k'] in SZ]
    for k, c in hs: a = math.atan2(c[5], c[3]); w, d_ = SZ[k]; house(c[0], c[2], w, d_, a, min(120, HT[k]*.32), 0)
    for k, c in hs:
        a = math.atan2(c[5], c[3]); w, d_ = SZ[k]; roof(c[0], c[2], w, d_, a, CO[k])
        if k == 'ship':
            for i in range(7):
                for m_ in range(4): u, v_ = -52+i*21.6, (m_-1.5)*8.8; poly(im, quad(c[0]+u*math.cos(a)+v_*math.sin(a), c[2]-u*math.sin(a)+v_*math.cos(a), 19.5, 7.8, a), bgr([0x8C3A2C, 0x2F5A78, 0xC2862E, 0x3F6B4A, 0x8F9498][int(rng.integers(5))]))
        if HT[k] > 100:
            for _ in range(3): u, v_ = rng.uniform(-.3, .3)*w, rng.uniform(-.3, .3)*d_; poly(im, quad(c[0]+u*math.cos(a)+v_*math.sin(a), c[2]-u*math.sin(a)+v_*math.cos(a), 16, 14, a), tone(CO[k], 1.16))
for x in (-640, 900): line(im, (x, -1700), (x, -1580), 36, bgr(ROAD)); rect(im, x-28, -1634, x+28, -1622, bgr(0x8D8579))
# ---- names
F = lambda n: (lambda f: (f.set_variation_by_axes([700]), f)[1])(ImageFont.truetype('/usr/share/fonts/truetype/google-fonts/ofl/montserrat/Montserrat[wght].ttf', int(n*S))); f1, f2, f3 = F(25), F(20), F(64)
def label(t, x, z, a=0, f=None, c=0x2A3440, o=.72, sp=0):
    f = f or f2; t = (' '*sp).join(t) if sp else t; b = f.getbbox(t); p = Image.new('L', (b[2]+8, int(b[3]*1.4)+6), 0); ImageDraw.Draw(p).text((4, 3), t, font=f, fill=255); m = np.array(p.rotate(a, expand=True, resample=Image.BICUBIC)); u, v = P(x, z); y0, x0 = int(v-m.shape[0]/2), int(u-m.shape[1]/2); r = im[y0:y0+m.shape[0], x0:x0+m.shape[1]]; k = m[..., None]/255*o; r[:] = (r*(1-k)+np.array(bgr(c))*k).astype(np.uint8)
names = json.load(open(os.path.dirname(os.path.abspath(__file__))+'/island_names.json'))
for t, x, z, a in names['streets']: label(t, x, z, a)
for t, x, z in names['places']: label(t, x+3, z+4, 0, f3, 0x101820, .55, 1); label(t, x, z, 0, f3, 0xF2F4EE, .8, 1)
# ---- pieces
NX, NY = 6, 5; keep = []
for b in range(NY):
    for a in range(NX):
        y0, y1, x0, x1 = int(b*H/NY), int((b+1)*H/NY), int(a*W/NX), int((a+1)*W/NX); q_ = im[y0:y1, x0:x1]
        if land[y0:y1, x0:x1].max() > .5 or np.abs(q_[::4, ::4].astype(np.int16)-np.array(bgr(0x173A52))).max() > 40: cv2.imwrite(f'{O}/{names["tag"]}_map_{a+1}{b+1}.png', cv2.resize(q_, (1024, 1024), interpolation=cv2.INTER_AREA)); keep.append(f'{a+1}{b+1}')
cv2.imwrite(f'{O}/{names["tag"]}_map_all.png', cv2.resize(im, (1024, round(1024*H/W)), interpolation=cv2.INTER_AREA)); cv2.imwrite('/tmp/island_small.png', cv2.resize(im, (1500, int(1500*H/W)), interpolation=cv2.INTER_AREA)); print(len(keep), keep, len(trees), 'trees')
cv2.imwrite('/tmp/island_full.jpg', im, [1, 90])
