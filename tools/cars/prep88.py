"""R88: old cheap cars (people's own models from Sketchfab, CC BY) -> clean class-tagged glb for build4. python3 prep88.py name ...
Makers' marks, stars, plates and stands go; every primitive gets a material NYD_<class>_<n>. A picture can split a part by colour."""
import sys, re, json
sys.path[:0] = ['/home/claude/tools', '/home/claude/tools/cars']
import numpy as np, gltf, texbake, prep6
SRC = '/home/claude/work/cars88/cand/%s.glb'; OUT = '/home/claude/work/cars88/clean/%s.glb'; RED, AMB, LMP, CHR, BLK = '7a0c10', 'b8621a', 'eef3ff', 'c9ccd1', '131417'
lin = prep6.lin
def texcol(j, b, p):
    """mean colour of the picture under every triangle"""
    m = j['materials'][p['mat']]; t = m.get('pbrMetallicRoughness', {}).get('baseColorTexture') or m.get('extensions', {}).get('KHR_materials_pbrSpecularGlossiness', {}).get('diffuseTexture'); im = texbake.decode(j, b, t['index'])[0][..., :3].astype(float)/255; uv = gltf.acc(j, b, p['p']['attributes']['TEXCOORD_%d' % t.get('texCoord', 0)]).astype(float)[p['f']]
    H, W = im.shape[:2]; c = np.concatenate([uv.mean(1)[:, None], uv*.6+uv.mean(1)[:, None]*.4], 1); px = im[(np.floor(np.mod(c[..., 1], 1)*H)).astype(int) % H, (np.floor(np.mod(c[..., 0], 1)*W)).astype(int) % W]; return np.median(px, 1)
def lampsplit(c, front): # white glass, amber, red
    r, g, b = c.T; o = np.full(len(c), 'J' if front else 'R'); o[(r > .45) & (g > .16) & (g < .75*r) & (b < .45*r)] = 'A'; o[(r > .30) & (g < .30*r) & (b < .35*r)] = 'A' if front else 'R'; return o
def grille(c, front): return np.where(c.mean(1) > .34, 'C', 'K')
def lamp124(c): return np.where(c[:, 2] > 0, 'J', np.where(c[:, 1] < 152, 'R', np.where(np.abs(c[:, 0]) > 128, 'A', 'X')))
def geo(fn): fn.geo = True; return fn
@geo
def wheel30(v, f): l, T = prep6.comps(v, f); lo, hi = prep6.boxes(l, T); return np.where((hi-lo)[l, 1] > .25, 'T', 'M')
@geo
def logo30(v, f): l, T = prep6.comps(v, f); lo, hi = prep6.boxes(l, T); return np.where((hi-lo)[l, 0]*(np.abs(lo+hi)[l, 0] < .02) > .02, 'K', 'Z')
@geo
def optik30(v, f):
    c = v[f].mean(1); x, y, z = np.abs(c[:, 0]), c[:, 1], c[:, 2]; round_ = (z > .9) & (y > -.09) & (y < 0) & (x > .15) & (x < .31); return np.where(z < -.9, np.where(x < .166, 'X', np.where(x > .305, 'A', 'R')), np.where(round_, 'L', np.where((z > .9) & (y < -.17), 'J', np.where(z > 0, 'A', 'R'))))
@geo
def lamp34(v, f): c = v[f].mean(1); return np.where(c[:, 2] < 0, 'A', np.where(c[:, 1] < .75, 'R', 'X'))
@geo
def lamp46(v, f): c = v[f].mean(1); return np.where(c[:, 1] > 2.22, 'X', 'R')
@geo
def wheels8(v, f): l, T = prep6.comps(v, f); lo, hi = prep6.boxes(l, T); c = ((lo+hi)/2)[l]; return np.where(np.abs(c[:, 2]) > 4.4, 'T', 'K') # the outer axles turn, the two in the middle stand
@geo
def steel8(v, f): l, T = prep6.comps(v, f); lo, hi = prep6.boxes(l, T); c = ((lo+hi)/2)[l]; d = (hi-lo)[l]; eye = (d.max(1) < .4) & (np.abs(c[:, 0]) > 3.2) & (c[:, 2] > 9); w = (d[:, 1] < 3.9) & (np.abs(c[:, 0]) > 2.4) & (c[:, 1] < 3.2) & (d[:, 2] < 3.9); return np.where(eye, 'L', np.where(w & (np.abs(c[:, 2]) > 4.4), 'M', 'K'))
@geo
def slash91(v, f): # an X of two strokes: the long one stays
    l, T = prep6.comps(v, f); lo, hi = prep6.boxes(l, T); d = np.linalg.norm(hi-lo, axis=1)[l]; print('  strokes', np.round(np.linalg.norm(hi-lo, axis=1), 2)); return np.where(d > .22, 'L', 'Z')
@geo
def plates91(v, f): # flat sheets take the paint, tubes stay dark
    l, T = prep6.comps(v, f); lo, hi = prep6.boxes(l, T); c = ((lo+hi)/2)[l]; inside = (np.abs(c[:, 0]-.07) < .62) & (hi[l, 1] < .80) & (lo[l, 2] > -.85) & (hi[l, 2] < .2); return np.where(inside, 'K', 'P')
CAR = dict(
 e34=dict(src='/home/claude/work/cars88b/cand/e34s.glb', flip=True, rules=[(r'bmw_logo', 'K', '13171e'), (r'number_texture|body_print|mirror_int|tree|bbs_tex|blt|disk_brake|\|\.00[12]$|\|material_47', None), (r'\|tire', 'T'), (r'\|disk_paint', 'M', 'c2c5c9'), (r'\|disk', 'M', '9a9ea4'), (r'front lights\|Material\.003', 'K'), (r'front lights\|Material\.001', 'J'), (r'front lights', 'L', LMP), (r'signal_lights', lamp34), (r'headlight\|headlight', 'J'), (r'\|(mirror|body_chrome)', 'C', CHR), (r'\|material$', 'G'), (r'body_paint', 'P'), (r'body_focus', 'U', '0c0d0f')]),
 e46=dict(src='/home/claude/work/cars88b/cand/e46s.glb', flip=True, rules=[(r'Plane001|Material_(620|571|149)$|^(Object_22|Object_34)\|Glass_Clear', None), (r'Material_(199|431)', 'K', '13171e'), (r'Material_(259|247)', 'T'), (r'rim.*Aluminium', 'M', 'b0b4b9'), (r'rim', 'M', '1b1c1f'), (r'brakedisc', 'M', '8d9196'), (r'Red_Anodized', 'M', '2a2c30'), (r'^Object_(142|136|120|113)\|car_|\|material$', 'G'), (r'Material_186', lamp46), (r'Material_187', 'K', '1c1d20'), (r'^Object_26\|Glass_Clear', 'J'), (r'^Object_26\|(Alum|Glass_Green)', 'L', LMP), (r'^Object_56\|Glass_Smoked', 'J'), (r'^Object_56\|Alum', 'L', LMP), (r'Mirror|Aluminium', 'C', CHR), (r'^Object_44', 'U', '0c0d0f'), (r'Carpaint', 'P')]),
 e30=dict(src='/home/claude/work/cars88b/cand/e30m.glb', cut=[('K', (-.05, .05, .27, .5, -1, 1)), ('Z', (-9, 9, -9, 9, -9, 9))], bands=[(r'Optiks', [(0, .166), (0, -.166), (0, .305), (0, -.305)], optik30)], rules=[(r'Logos', logo30, '13171e'), (r'^Body', 'P'), (r'Optiks', optik30), (r'Wheels', wheel30, 'a9adb3'), (r'Chrome|Metalic', 'C', CHR), (r'Glasses', 'G')]),
 w124=dict(bands=[(r'Material\.002', [(1, 152.), (0, 128.), (0, -128.)], lamp124)], rules=[(r'Emblem|Logo|Suspension|Caliper', None), (r'Mirrors', 'C'), (r'Grill', grille), (r'Bumpers', 'K', '1b1c1f'), (r'Windshield', 'G'), (r'Tire', 'T'), (r'Rim|Rotor|Bolts', 'M'), (r'CarPaint', 'P'), (r'Unden', 'U', '0c0d0f'), (r'Headlight_Glass', 'J'), (r'Headlight\.001|Lamps', 'L', LMP), (r'Material\.002', lamp124), (r'Exhaust', 'C', '8d9196')], block=[(70, 116, 163, 440)]),
 w126=dict(rules=[(r'light_emission', 'LR'), (r'Material\.002', 'AR'), (r'breaks|AXIS', None), (r'TIRE', 'T'), (r'interior', 'I', '2a2320'), (r'underbelly', 'U', '0c0d0f'), (r'BLACK_PL', 'K', BLK), (r'lights\.002', 'J'), (r'glass', 'G'), (r'body_paint', 'P'), (r'\.002', 'C', CHR)], cut=[('T', (-1.5, -.95, -.5, 0, 1.4, 1.9)), ('C', (-1.42, -1.03, .02, .52, 5.25, 5.7)), ('K', (-1.42, -1.03, -.05, .5, 5.25, 5.7))]),
 v240=dict(keep=lambda p: p['v'][:, 0].mean() < 150, rules=[(r'plate|Cube\.018|Cube\.022|yellow', None), (r'Cylinder.*black', 'T'), (r'gray', 'M', '9a9ea4'), (r'main_body', 'P'), (r'metal', 'C', CHR), (r'glass', 'G'), (r'headlights', lampsplit), (r'tail_light', lampsplit), (r'Cube\.019.*black', 'I', '191a1d'), (r'black', 'K', BLK)]),
 taxi=dict(calm=(.30, .014, .45), turn=[(r'^Cube\.019\|', (-1.17, 0, 1.18), 1, -3.), (r'^Cube\.008\|', (0, .66, -2.13), 0, -3.)], flat=r'\|paint', cut=[('C', (-.13, .13, .43, 1., 2.6, 3.2))], rules=[(r'^Cube\.009\|paint', None), (r'turn_signal', 'AR'), (r'sand|dust', None), (r'seat', 'I', '4a3324'), (r'(Cylinder\.0(12|03|02|05)|Cube\.008)\|metal', None), (r'Cylinder.*(paint|WHEEL)', 'M', 'a4a8ad'), (r'Cylinder.*black', 'M', '1b1c1f'), (r'tyre', 'T'), (r'window_texture|glass', 'G'), (r'tail_light', 'R', RED), (r'headlight', 'JR'), (r'paint', 'P'), (r'metal', 'C', CHR), (r'plastic|black', 'K', BLK)]),
 # R89: the armoured car of the army and the special squad (SISU-like 4x4 by tamminen, CC BY): its nose looks along -x
 bastion=dict(src='/home/claude/work/cand81/cand/r81_scout.glb', turnall=[[0, 0, 1.], [0, 1, 0], [-1., 0, 0]], block=[(.80, 1.12, 1.75, 2.93)], cut=[('C', (-.5, .5, 1.3, 1.55, 2.95, 3.1)), ('X', (-.5, .5, 1.3, 1.55, 2.95, 3.1))],
  rules=[(r'floor|Cable|whitepipe|wire|\|screen|\|black$', None), (r'^wheel[FR][LR]\|Rubber', 'T'), (r'^wheel[FR][LR]\|lightmetal', 'M', '5c6064'), (r'^wheel[FR][LR]', 'M', '2a2d30'), (r'\|window', 'G'), (r'RearLight', 'R', RED), (r'frontLight', 'L', LMP), (r'GreenBase', 'P'), (r'interior|\|wheel', 'I', '3a3d38'), (r'blackengine|\|pipe', 'E', '2a2c30'),
   (r'Bottom', 'U', '101214'), (r'lightmetal', 'K', '1a1c1e'), (r'stepper|grille|blackPlastic|material', 'K', '1a1c1e'), (r'Rubber', 'K', '15161a')]),
 # R89: the carrier with eight wheels (file of R68, see CREDITS) as a car one can drive
 btr=dict(add=[(k, q*2.75-.3, q*2.75+.3, y, y+.3, -11.42, -10.4) for q in (-1, 1) for k, y in (('R', 4.35), ('A', 4.72))], src='/home/claude/assets-wt/assets/upload/models/r68_tank.glb', cut=[('K', (-9, 9, 5.7, 20, -5, -4))], rules=[(r'REF', None), (r'Rubber', wheels8, '08080a'), (r'Steel', steel8, '3a3d3a'), (r'Turret|Gun|Sight', None), (r'Hull|White', 'P')]),
 # the corner lamps of the old saloon are part of its black trim: loose pieces inside these boxes
 golf=dict(cut=[('K', (-.05, .05, 1.3, 1.7, -1.7, -1.)), ('K', (-.05, .05, .6, .8, 1.8, 2.))], rules=[(r'diskphong1SG|diskstandardSurface[12]SG', 'M', 'b9bdc2'), (r'diskphongE1SG', 'T'), (r'initialShading', 'K', '1c1d20'), (r'lambert2SG', 'K', BLK), (r'lambert[45]SG', 'K', '26282c'), (r'phong1SG', 'G'), (r'phong4SG', 'P'), (r'phong5SG', 'R', RED), (r'phong6SG', 'X', 'd9dbde'), (r'phong7SG', 'A', AMB), (r'^.*phongE1SG', 'L', LMP)]),
 # R91: the hypercar for the top hall (SLBofficial, CC BY). Its lamps lose the short stroke, so that no maker's sign is left
 bolide=dict(src='/home/claude/work/cars91/cand/raw_bolide.glb', rules=[(r'Material\.002', slash91), (r'Material\.001', 'P'), (r'Material\.003', 'K', '17191d'), (r'Material\.00[45]', 'U', '0e0f11'), (r'Material\.006', 'T'), (r'Material\.00[78]', None), (r'Material\.009', 'M', 'b8924a'), (r'Material\.01[03]', 'R', RED), (r'Material\.011', 'G'), (r'Material\.012', 'I', '1d1e22')]),
 # R91: the ramp on wheels (mitya-petrov, CC BY)
 ramp=dict(add=[(k, .065+q*.52-.075, .065+q*.52+.075, .45, .53, -1.915, -1.86) for q in (-1, 1) for k in ('R',)]+[('L', .065+q*x-.06, .065+q*x+.06, .945, 1.03, -.99, -.90) for q in (-1, 1) for x in (.09, .25)], src='/home/claude/work/cars91/cand/raw_ramp.glb', rules=[(r'^W[FR][LR].*Tire', 'T'), (r'^W[FR][LR]', 'M', 'a9adb2'), (r'^Body_frame', 'K', '1b1d20'), (r'^Volante', 'K', '2a2c30'), (r'Dashboard', 'K', '3a5560'), (r'^Body\|(Body2|Body)$', plates91), (r'^Body', 'K', '22242a')]),
)
def cutplane(T, N, ax, at):
    """triangles (n,3,3) with their normals cut along coordinate ax = at"""
    d = T[..., ax]-at; s = d > 0; k = s.sum(1); ok = (k == 0) | (k == 3); A = [T[ok]]; B = [N[ok]]
    for one in (1, 2):
        m = k == one; t, n, e = T[m], N[m], d[m]
        if not m.any(): continue
        lone = np.argmax(s[m] if one == 1 else ~s[m], 1); i = np.arange(len(t)); a, b, c = lone, (lone+1) % 3, (lone+2) % 3
        mix = lambda q, u, w: q[i, u]+(q[i, w]-q[i, u])*(e[i, u]/(e[i, u]-e[i, w]))[:, None]
        ab, ac, nab, nac = mix(t, a, b), mix(t, a, c), mix(n, a, b), mix(n, a, c)
        for tri, nn in (((t[i, a], ab, ac), (n[i, a], nab, nac)), ((ab, t[i, b], t[i, c]), (nab, n[i, b], n[i, c])), ((ab, t[i, c], ac), (nab, n[i, c], nac))): A.append(np.stack(tri, 1)); B.append(np.stack(nn, 1))
    return np.concatenate(A), np.concatenate(B)
def turned(v, n, at, ax, deg):
    a = np.radians(deg); u, w = [(1, 2), (2, 0), (0, 1)][ax]; R = np.eye(3); R[u, u] = R[w, w] = np.cos(a); R[u, w] = -np.sin(a); R[w, u] = np.sin(a); return (v-at)@R.T+at, None if n is None else n@R.T
def calm(out, sz, sy, lim=.80):
    """paint of the flanks: normals averaged along the car (the dents of a coarse mesh go, the lines along the car stay)"""
    from scipy.spatial import cKDTree; import normals; rng = np.random.default_rng(3); L = [i for i, o in enumerate(out) if o[0] == 'P']; T = np.concatenate([out[i][2][out[i][3]] for i in L]); fn = np.cross(T[:, 1]-T[:, 0], T[:, 2]-T[:, 0]); a = np.linalg.norm(fn, axis=1); u = fn/(a[:, None]+1e-15)
    side = np.abs(u[:, 0]) > .55; k = rng.choice(np.where(side)[0], 9000, p=(a*side)[side]/(a*side).sum()); r = np.sort(rng.random((len(k), 2)), 1); w = np.c_[r[:, 0], r[:, 1]-r[:, 0], 1-r[:, 1]]; S = (T[k]*w[..., None]).sum(1); SN = u[k]
    q = lambda v: np.c_[np.sign(v[:, 0])*50, v[:, 1]/sy, v[:, 2]/sz]; t = cKDTree(q(S))
    for i in L:
        c, hx, v, f, n, key = out[i]; T = v[f]; cn = normals.crease(v, f, 38).reshape(-1, 3); P_ = T.reshape(-1, 3); m = np.where(np.abs(cn[:, 0]) > lim)[0]
        d, ix = t.query(q(P_[m]), k=160); g = np.exp(-d*d/2)*((SN[ix]*cn[m][:, None]).sum(2) > .55); nn = (SN[ix]*g[..., None]).sum(1); ln = np.linalg.norm(nn, axis=1); ok = g.sum(1) > 4; cn[m[ok]] = nn[ok]/ln[ok][:, None]
        out[i] = (c, hx, P_, np.arange(len(P_)).reshape(-1, 3), cn, key)
CAR['btrt'] = dict(CAR['btr'], rules=[(r'Turret', 'P'), (r'Gun|Sight', 'K', '1c1e1a')]+CAR['btr']['rules']) # with its turret: how others see it
def run(name):
    c = CAR[name]; J, B, P = gltf.prims(c.get('src', SRC % name)); out = []; cnt = {}
    for p in P:
        if c.get('keep') and not c['keep'](p): continue
        nd = p['names'][-2] if len(p['names']) > 1 else p['names'][-1]; key = nd+'|'+p['matname']; cat, col = 'K', None
        for r in c['rules']:
            if re.search(r[0], key): cat = r[1]; col = r[2] if len(r) > 2 else None; break
        if cat is None: continue
        v, f = p['v'], p['f']; n = gltf.acc(J, B, p['p']['attributes']['NORMAL']).astype(float) @ np.linalg.inv(p['M'][:3, :3]) if 'NORMAL' in p['p']['attributes'] else None; n = n/(np.linalg.norm(n, axis=1, keepdims=True)+1e-12) if n is not None else None
        if c.get('turnall'): Q = np.array(c['turnall']); v = v@Q.T; n = None if n is None else n@Q.T
        for q, at, ax, deg in c.get('turn', ()):
            if re.search(q, key): v, n = turned(v, n, np.array(at, float), ax, deg)
        if c.get('flat') and re.search(c['flat'], key): n = None
        for q, planes, pick in c.get('bands', ()):
            if re.search(q, key):
                T, NN = v[f], (n if n is not None else np.zeros_like(v))[f]
                for ax, at in planes: T, NN = cutplane(T, NN, ax, at)
                v, n, f = T.reshape(-1, 3), NN.reshape(-1, 3), np.arange(len(T)*3).reshape(-1, 3); cat = pick
        allz = np.concatenate([(q['v']@np.array(c.get('turnall') or np.eye(3)).T)[:, 2] for q in P if not c.get('keep') or c['keep'](q)]); zm = (allz.min()+allz.max())/2; fz = v[f].mean(1)[:, 2] > zm
        if c.get('bands') and cat in [b[2] for b in c['bands']]: w = cat(v, f) if getattr(cat, 'geo', None) else cat(v[f].mean(1))
        elif getattr(cat, 'geo', None): w = cat(v, f)
        elif callable(cat): w = np.empty(len(f), '<U1'); cc = texcol(J, B, p); w[fz] = cat(cc[fz], True); w[~fz] = cat(cc[~fz], False)
        elif len(cat) == 2: w = np.where(fz, cat[0], cat[1])
        else: w = np.full(len(f), cat)
        for k in np.unique(w):
            hx = col or dict(C=CHR, K=BLK, A=AMB, R=RED, L=LMP, J='dfe6ee', G='1a2026', P='8a8d92', T='15161a', M='b4b8bd').get(k, '55585e'); ff = f[w == k]
            for a, b_ in c.get('cut', ()):
                if a == k and len(ff): l, T = prep6.comps(v, ff); lo, hi = prep6.boxes(l, T); b_ = np.array(b_); kill = (lo >= b_[::2]).all(1) & (hi <= b_[1::2]).all(1); print('  cut', key[:40], int(kill[l].sum())) if kill.any() else None; ff = ff[~kill[l]]
            if len(ff): out.append((k, np.array(lin(hx)), v, ff, n, key)); cnt[k] = cnt.get(k, 0)+len(ff)
    for x, y0, y1, z in c.get('block', ()): v = np.array([[-x, y0, z], [x, y0, z], [x, y1, z], [-x, y1, z]], float); out.append(('K', np.array(lin('0a0b0d')), v, np.array([[0, 1, 2], [0, 2, 3]]), None, 'block'))
    for k, x0, x1, y0, y1, z0, z1 in c.get('add', ()): # small boxes: lamps the source has not got
        K_ = np.array([[x, y, z] for x in (x0, x1) for y in (y0, y1) for z in (z0, z1)], float); F_ = np.array([[0, 1, 3], [0, 3, 2], [4, 6, 7], [4, 7, 5], [0, 4, 5], [0, 5, 1], [2, 3, 7], [2, 7, 6], [0, 2, 6], [0, 6, 4], [1, 5, 7], [1, 7, 3]]); T = K_[F_]; b = (np.cross(T[:, 1]-T[:, 0], T[:, 2]-T[:, 0])*(T.mean(1)-K_.mean(0))).sum(1) < 0; F_[b] = F_[b][:, ::-1]
        out.append((k, np.array(lin(dict(R=RED, L=LMP, A=AMB).get(k, BLK))), K_, F_, None, 'add'))
    if c.get('flip'): out = [(a, h, v*[-1, 1, -1], f, None if n is None else n*[-1, 1, -1], k) for a, h, v, f, n, k in out]
    if c.get('calm'): calm(out, *c['calm'])
    prep6.write(OUT % name, out); print(name, cnt)
if __name__ == '__main__':
    for n in sys.argv[1:] or CAR: run(n)
