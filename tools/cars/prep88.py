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
# ---- R101: eight cars of different classes (all by their own makers, CC BY, see CREDITS)
C101 = '/home/claude/work/cars101/cand/%s.glb'
def texcut(j, b, p, T, NN, field, step):
    """a part whose colours are drawn: triangles are cut along the edge between two colours. field(rgb 0..1) > 0 = first. returns masks as separate soups"""
    import cv2
    m = j['materials'][p['mat']]; t = m['pbrMetallicRoughness']['baseColorTexture']; im = texbake.decode(j, b, t['index'])[0][..., :3].astype(np.float32)/255
    H, W = im.shape[:2]; uv = gltf.acc(j, b, p['p']['attributes']['TEXCOORD_%d' % t.get('texCoord', 0)]).astype(float)[p['f']]
    F_ = cv2.GaussianBlur(field(im).astype(np.float32), (0, 0), 1.6)
    def at(u):
        x = np.mod(u[..., 0], 1)*W-.5; y = np.mod(u[..., 1], 1)*H-.5; x0 = np.floor(x).astype(int); y0 = np.floor(y).astype(int); a, b_ = x-x0, y-y0; g = lambda i, k: F_[np.mod(k, H), np.mod(i, W)]
        return (g(x0, y0)*(1-a)+g(x0+1, y0)*a)*(1-b_)+(g(x0, y0+1)*(1-a)+g(x0+1, y0+1)*a)*b_
    X = np.concatenate([T, NN, uv], 2); done = []
    for it in range(9): # finer only where both colours meet
        d = at(X[..., 6:8]); mid = at((X[..., 6:8]+np.roll(X[..., 6:8], -1, 1))/2); lo, hi = np.minimum(d.min(1), mid.min(1)), np.maximum(d.max(1), mid.max(1)); L = np.linalg.norm(X[..., :3]-np.roll(X[..., :3], -1, 1), axis=2); big = (lo < 0) & (hi > 0) & (L.max(1) > step)
        done.append(X[~big]); X = X[big]
        if not len(X): break
        # longest edge in two
        k = np.argmax(L[big], 1); i = np.arange(len(X)); a, bb, c = X[i, k], X[i, (k+1) % 3], X[i, (k+2) % 3]; q = (a+bb)/2; X = np.concatenate([np.stack([a, q, c], 1), np.stack([q, bb, c], 1)])
    X = np.concatenate(done+[X]); d = at(X[..., 6:8]); s_ = d > 0; k = s_.sum(1); A, B = [X[k == 3]], [X[k == 0]]
    for one in (1, 2):
        m_ = k == one; x, e = X[m_], d[m_]
        if not len(x): continue
        lone = np.argmax(s_[m_] if one == 1 else ~s_[m_], 1); i = np.arange(len(x)); a, bb, c = lone, (lone+1) % 3, (lone+2) % 3
        mix = lambda u, w: x[i, u]+(x[i, w]-x[i, u])*(e[i, u]/(e[i, u]-e[i, w]))[:, None]; ab, ac = mix(a, bb), mix(a, c)
        tri = [np.stack([x[i, a], ab, ac], 1)]; two = [np.stack([ab, x[i, bb], x[i, c]], 1), np.stack([ab, x[i, c], ac], 1)]
        if one == 1: A += tri; B += two
        else: A += two; B += tri
    return np.concatenate(A), np.concatenate(B)
red_ = lambda q: q[..., 0]-q[..., 1:].max(-1)-.35
def drawn(*steps): # steps: (class, hex, field), the last (class, hex, None) takes the rest
    def go(j, b, p, T, NN):
        out = []; U = None
        for c, hx, fld in steps:
            if fld is None: out.append((c, hx, T, NN)); break
            a, r = texcut(j, b, p, T, NN, fld, .06*go.size) if U is None else cutagain(j, b, p, T, NN, U, fld, .06*go.size)
            out.append((c, hx, a[..., :3], a[..., 3:6])); T, NN, U = r[..., :3], r[..., 3:6], r[..., 6:8]
        return out
    go.drawn = True; go.size = 1.; return go
def cutagain(j, b, p, T, NN, U, fld, step): # the rest of a cut part has its own places on the picture
    acc = gltf.acc; q = dict(p, f=np.arange(len(T)*3).reshape(-1, 3))
    try: gltf.acc = lambda *_a: U.reshape(-1, 2); return texcut(j, b, q, T, NN, fld, step)
    finally: gltf.acc = acc
white_ = lambda q: q.min(-1)-.62
grey_ = lambda q: .06-np.abs(q-.35).max(-1)
AG = drawn(('P', None, red_), ('X', 'd9dbde', white_), ('K', '15161a', None)); AGG = drawn(('P', None, red_), ('X', 'd9dbde', white_), ('G', None, grey_), ('K', '15161a', None))
for q_ in (AG, AGG): q_.size = 24. # its unit is a centimetre
@geo
def tyre85(v, f): l, T = prep6.comps(v, f); c = v[f].mean(1); cy, cz = (v[f][..., 1].min()+v[f][..., 1].max())/2, (v[f][..., 2].min()+v[f][..., 2].max())/2; r = np.hypot(c[:, 1]-cy, c[:, 2]-cz); return np.where(r > .60*(v[f][..., 1].max()-cy), 'T', 'M')
def metal85(c, front): return np.where(c.mean(1) > .42, 'C', 'K')
def lamp85(c, front): r, g, b = c.T; return np.where((c.max(1) < .2) | (b > r*1.15), 'G', lampsplit(c, front))
@geo
def star300(v, f): # the maker's sign in the grille, on the boot lid and on the caps goes, the bars stay
    l, T = prep6.comps(v, f); lo, hi = prep6.boxes(l, T); c = (lo+hi)[l]/2; d = (hi-lo)[l]; q = v[f].mean(1); grille_ = (np.abs(q[:, 0]) < .0865) & (q[:, 2] > 2.05) & (q[:, 1] > .70) & (q[:, 1] < .875) & (c[:, 2] > 2.1); boot = (np.abs(c[:, 0]) < .1) & (c[:, 1] > .92) & (c[:, 1] < .98) & (c[:, 2] < -.54) & (c[:, 2] > -.63); caps = (np.abs(c[:, 0]) > .5) & (d[:, 0] < .02) & (d[:, 1] < .115) & (np.abs(d[:, 1]-d[:, 2]) < .02) & (np.abs(c[:, 1]-.721) < .02); boot |= caps; hub = (np.abs(c[:, 0]) > .5) & (np.abs(c[:, 1]-.721) < .03) & (np.minimum(np.abs(c[:, 2]-1.718), np.abs(c[:, 2]-.09)) < .04) & (d[:, 1] < .36)
    eye = (np.abs(c[:, 0]) > .38) & (c[:, 2] > 2.04) & (c[:, 1] > .84) & (c[:, 1] < .95) & (d.max(1) < .16); return np.where(grille_ | boot, 'Z', np.where(eye, 'L', np.where(hub, 'M', 'C')))
@geo
def hub300(v, f): l, T = prep6.comps(v, f); lo, hi = prep6.boxes(l, T); c = (lo+hi)[l]/2; d = (hi-lo)[l]; return np.where((np.abs(c[:, 0]) > .5) & (np.abs(c[:, 1]-.721) < .03) & (np.minimum(np.abs(c[:, 2]-1.718), np.abs(c[:, 2]-.09)) < .04) & (d[:, 1] < .36), 'M', 'K')
@geo
def cap300(v, f): l, T = prep6.comps(v, f); lo, hi = prep6.boxes(l, T); d = (hi-lo)[l]; return np.where((d[:, 0] < .02) & (d[:, 1] > .10) & (d[:, 1] < .15), 'Z', 'M')
@geo
def top55(v, f): c = v[f].mean(1); return np.where((c[:, 2] < -.46) & (c[:, 1] > .93), 'X', 'I')
@geo
def dash55(v, f): l, T = prep6.comps(v, f); lo, hi = prep6.boxes(l, T); c = (lo+hi)[l]/2; d = (hi-lo)[l]; return np.where((np.abs(c[:, 0]) < .77) & (c[:, 1] > .7) & (c[:, 1] < 1.12) & (c[:, 2] > -.8) & (c[:, 2] < 1.012) & ((np.abs(lo[l, 0]) < .78) & (np.abs(hi[l, 0]) < .78)), 'I', 'C')
@geo
def words(v, f): # raised letters: small, thin, on the nose or on the tail
    l, T = prep6.comps(v, f); lo, hi = prep6.boxes(l, T); d = (hi-lo)[l]; c = np.abs((lo+hi)[l]/2); return np.where((d[:, 1] < .06) & (d[:, 0] < .08) & (d[:, 2] < .02) & (c[:, 1] > .59) & (c[:, 1] < .83) & (c[:, 2] > 1.7), 'Z', 'C')
@geo
def gtr34(v, f): l, T = prep6.comps(v, f); lo, hi = prep6.boxes(l, T); d = (hi-lo)[l]; return np.where((d[:, 0] < .06) & (d[:, 1] < .03) & (d[:, 2] < .012), 'Z', 'C')
@geo
def mid66(v, f): l, T = prep6.comps(v, f); lo, hi = prep6.boxes(l, T); z = ((lo+hi)[l]/2)[:, 2]; return np.where((z < 0) & (z > -2.2), 'Z', 'T') # the middle axle: the game puts a twin of the last one there
@geo
def rim66(v, f): return np.where(mid66(v, f) == 'Z', 'Z', 'M')
CAR.update(
 skyr=dict(src=C101 % 'r34', rules=[(r'Material\.(015|013|032)$', None), (r'Material\.012$', 'M', 'a9adb2'), (r'Material\.010$', 'T'), (r'Material\.005$', 'C', 'c2c5c9'), (r'Material\.004$', gtr34), (r'Material\.00[23]$', 'K', BLK), (r'Material\.011$', 'AR'), (r'Material\.006$', 'G'), (r'Material\.008$', 'K', '1b1c1f'), (r'Material\.009$', 'R'), (r'\|Material$', 'J'), (r'Material\.001$', 'P')]),
 flugel=dict(src=C101 % 'gull', bands=[(r'\|chrome', [(0, .0865), (0, -.0865)], star300)], add=[('C', -.09, .09, .775, .797, 2.13, 2.15)], rules=[(r'\|tire', 'T'), (r'mid-chrome', cap300), (r'main_color', 'P'), (r'\|chrome', star300, CHR), (r'\|black', hub300), (r'Material\.004$', 'G'), (r'Material\.007$', 'C', '8d9196'), (r'Material\.006$', 'R'), (r'Material\.00[53]$', 'A'), (r'Material\.00[12]$|\|material$', None), (r'\|Material$', 'J')]),
 gulf=dict(src=C101 % 'wolf', rules=[(r'Licenseplate|Car_chrome\.001|yellow_emis|white_glossy|\|chrome$', None), (r'Matte_black|fabric|plastic_dark\.001', 'I', '2a2c30'), (r'glass', 'G'), (r'wheelrim', 'M', 'b9bdc2'), (r'Car_rubber|Tire_Rubber', 'T'), (r'mirror', 'C', CHR), (r'headlight', 'LL'), (r'red_back', 'R'), (r'white_back', 'X', 'd9dbde'), (r'Orange', 'A'), (r'Car_chrome$', words), (r'mat_zwart|plastic_dark', 'K', BLK), (r'paint', 'P')]),
 agerra=dict(src=C101 % 'agera', rules=[(r'BrakePad|Diff\b|_Differential', 'M', '55585e'), (r'BrakeCaliper', 'M', '9c1512'), (r'_Rim', 'M', '2a2c30'), (r'_Tire', 'T'), (r'HeadlightCover', 'J'), (r'Headlight', 'L', LMP), (r'RearLight|TailLight', 'R'), (r'CarBottom', 'U', '0c0d0f'), (r'^(Door|Roof)\|', AGG), (r'^(FrontBumper|Hood|BackHalf|Bumper|BackMiddle|FrontSplitter|Frontsplitter_Large)\|', AG), (r'', 'K', '15161a')]),
 haul85=dict(src=C101 % 'lift85', turnall=[[0, 0, -1.], [0, 1, 0], [1., 0, 0]], rules=[(r'Carbadges|Numberplates', None), (r'RO1a_Tire', tyre85), (r'Interiors', 'I', '3a3b3e'), (r'Bodymat', 'P'), (r'Object_7\|', 'U', '15171a'), (r'UCB_BOTTOM', metal85), (r'Lights_and_Glass', lamp85)]),
 carib=dict(src=C101 % 'pack55', rules=[(r'Credits|number_plate|packard|buick|gauge|Metallic|taxi_paint|body_0\|tyre|metal\.001|\|rubber', None), (r'tyre_tread', 'T'), (r'hub_bake', 'M', 'c9ccd1'), (r'blue_metallic', 'P'), (r'paint_white', 'X', 'e9e2d2'), (r'\|Glass', 'G'), (r'headlight_glass', 'J'), (r'tail_light', 'AR'), (r'metal\.003', dash55), (r'mirror|clipper', 'C', CHR), (r'vinyl|carpet|dash', top55, 'd9c9a9'), (r'lorrymetal', 'U', '15161a'), (r'', 'K', BLK)]),
 bars=dict(src=C101 % 'tiger', rules=[(r'material_0$|Cube\.004_15\|Material\.008|Cylinder\.002_9', None), (r'teker_6', 'K', '15161a'), (r'Cube\.00[35]_1[67]\|teker', 'T'), (r'Cube\.00[35]_1[67]\|material$', 'U', '15161a'), (r'Cube\.00[35]_1[67]', 'M', '3a3d3a'), (r'Cube_0\|\.001|Cube\.002_10\|\.001', 'G'), (r'Glow_Glass', 'J'), (r'yzky', 'R'), (r'Material\.007', 'A'), (r'Material\.002', 'LX', LMP), (r'Material\.003', 'X', 'd9dbde'), (r'Material\.00[1456]$', 'P'), (r'Cube\.001_7\|Material$', 'P'), (r'demir', 'K', '22241f'), (r'', 'K', '1a1c1a')]),
 kyber=dict(src=C101 % 'cy66', sheet=[('G', [(-.77, 1.835, .41), (.77, 1.835, .41), (.81, 1.715, -.85), (-.81, 1.715, -.85)])], rules=[(r'^Text|material_13|lambert1', None), (r'Cylinder_8', 'U', '15161a'), (r'rims_shd', rim66, '3a3c40'), (r'tires_shd', mid66), (r'SIEGES', 'I', '6a1d16'), (r'steer_3', 'I', '1c1d20'), (r'VITRES', 'G'), (r'material_6', 'R'), (r'\|material$', 'L', LMP), (r'light_f', 'A'), (r'Carbone', 'K', '1b1d20'), (r'Material\.003', 'K', BLK), (r'Material\.001', 'P'), (r'Material\.004', 'K', '17181b')]),
)
# ---- R150: six cars more (makers in CREDITS)
C150 = '/home/claude/work/cars150/cand/r150_%s.glb'
def both(fn): fn.both = True; return fn # looks at the places and at the colours of the picture
def lots(v, f): l, T = prep6.comps(v, f); lo, hi = prep6.boxes(l, T); return lo[l], hi[l], v[f].mean(1)
@geo
def glass7(v, f): return np.where(v[f].mean(1)[:, 1] > -.66, 'G', 'K')
@geo
def bits7(v, f): lo, hi, c = lots(v, f); x = np.abs(c[:, 0]-1.62); return np.where((c[:, 2] > 1.95) & (x > .2), 'L', np.where((x > .48) & (c[:, 1] > -.72), 'C', 'Z'))
@geo
def pipe7(v, f): c = v[f].mean(1); return np.where((c[:, 2] < -.15) & (c[:, 1] < -.85), 'C', 'Z')
@geo
def lamp7(v, f): lo, hi, c = lots(v, f); m = (lo+hi)/2; return np.where((np.abs(m[:, 0]-1.62) < .35) & (m[:, 2] < -.4), 'Z', np.where(m[:, 2] < -.35, 'R', 'A'))
@both
def bus1(v, f, c): # one sheet with two sides: what looks in is the cabin
    T = v[f]; m = T.mean(1); n = np.cross(T[:, 1]-T[:, 0], T[:, 2]-T[:, 0]); r = m-np.c_[np.zeros(len(m)), np.full(len(m), 8.), np.clip(m[:, 2], -185, 185)]; inn = (n*r).sum(1) < 0; dark = c.max(1) < .47; slot = (m[:, 2] > 219) & (np.abs(m[:, 0]) < 53) & (m[:, 1] > 1) & (m[:, 1] < 21) & (c[:, 2] < c[:, 0]*1.35)
    return np.where(inn, 'I', np.where(slot, 'K', np.where(m[:, 1] > 21.6, np.where(dark, 'K', 'X'), np.where(m[:, 1] < -70, 'U', 'P'))))
@both
def bus2(v, f, c):
    lo, hi, m = lots(v, f); d = hi-lo; return np.where((lo[:, 1] > 30) & (d.max(1) > 85), 'G', np.where((lo[:, 1] < -70) & (d[:, 0] > 170), 'X', np.where(((np.abs(lo[:, 1]+42.1) < .5) & (d[:, 0] > 30)) | (d[:, 0] < 4.5) & (m[:, 2] < -220), 'Z', np.where((hi[:, 1] < -60) | (d.max(1) < 19) & (np.abs(m[:, 0]) > 84), 'C', 'K'))))
@geo
def bus3(v, f): lo, hi, m = lots(v, f); return np.where(hi[:, 1] < -43.5, np.where(m[:, 2] > 0, 'A', 'R'), np.where(m[:, 2] > 0, 'L', np.where(lo[:, 1] < -40, 'R', 'A')))
def disc(k, both_=False): # rubber outside of k of the radius
    def go(v, f): c = v[f].mean(1); cy, cz = (v[f][..., 1].min()+v[f][..., 1].max())/2, (v[f][..., 2].min()+v[f][..., 2].max())/2; r = np.hypot(c[:, 1]-cy, c[:, 2]-cz); return np.where(r > k*(v[f][..., 1].max()-cy), 'T', 'M')
    go.geo = True; return go
@both
def mini1(v, f, c):
    m = v[f].mean(1); y = m[:, 1]; r, g, b = c.T; inner = (np.abs(m[:, 0]) < .54) & (y > .22) & (y < np.where(m[:, 2] < -.68, .70, .835)) & (m[:, 2] > np.where(np.abs(m[:, 0]) < .46, -1.1, -.80)) & (m[:, 2] < 1.02); return np.where(inner, 'Z', np.where((r > 1.5*g) | (c.max(1) < .35) & (y > .45) & (y < .905) & (np.abs(m[:, 2]) < 1.36) | (y > .78) & (y < .93) & (m[:, 2] < -.66) & (m[:, 2] > -1.36) & (np.abs(m[:, 0]) < .60), 'P', np.where(c.max(1) < .35, 'K', np.where((r > .62) & (np.abs(r-b) < .12) & (y > 1.13), 'X', np.where(b > r+.05, 'C', np.where(y > 1.13, 'X', np.where(np.abs(m[:, 2]) > 1.2, 'C', 'I')))))))
@both
def mini2(v, f, c):
    lo, hi, m = lots(v, f); d = hi-lo; r, g, b = c.T; plate = (d[:, 0] > .5) & (d[:, 1] > .1) & (d[:, 2] < .04) & (np.abs(m[:, 2]) > 1.45); sign = (np.abs(lo[:, 0]+hi[:, 0]) < .01) & (d[:, 0] < .25) & (m[:, 1] > .6) & (np.abs(m[:, 2]) > 1.38)
    return np.where(plate | sign, 'Z', np.where(r > 1.6*g, 'P', np.where(c.max(1) < .36, 'K', np.where(b > r+.03, 'C', 'X'))))
@both
def mini3(v, f, c):
    m = v[f].mean(1); r, g, b = c.T; return np.where(m[:, 1] > .76, 'G', np.where(r > 2.2*g, np.where((g < .12) | (m[:, 2] > 0) & (r < .45), 'R', 'A'), 'J'))
@both
def mini4(v, f, c): return np.where(c.max(1) < .4, 'T', 'M')
@geo
def chrome64(v, f): lo, hi, m = lots(v, f); return np.where((np.abs(m[:, 0]) > 33) & ((hi-lo).max(1) < 9.5) & ((m[:, 2] > 40) | (m[:, 2] < -20)) & (m[:, 1] > 9), 'Z', 'C') # the maker's words on the flanks
CAR.update(
 spirit=dict(src=C150 % 'rx7', rules=[(r'Material\.(002|017)$', None), (r'Material\.007$', 'P'), (r'Material\.014$', 'M', 'b4b8bd'), (r'Material\.015$', 'M', '2b2d31'), (r'Material\.006$', 'K', '15161a'), (r'Material\.011$', 'T'), (r'Material\.003$', glass7), (r'Material\.009$', bits7), (r'Material\.001$', pipe7), (r'Material\.019$', lamp7), (r'Material\.(005|)$|Material$', 'U', '0c0d0f'), (r'Material\.016$', 'R'), (r'Material\.018$', 'AX', 'd9dbde'), (r'Material\.008$', 'J')]),
 impera=dict(src=C150 % 'imp64', flip=True, sheet=[('G', [(q*31.0, 28.6, -28.2), (q*31.0, 28.5, 15.7), (q*28.8, 40.7, 15.7), (q*29.0, 40.5, -14.7)]) for q in (-1, 1)], rules=[(r'\|(emblem|badge|leather|plastic2|headliner|gauge_\w+|mottled|solid|bump_leather2|Metal_Rough|metal|rubber)$', None), (r'Circles_Solid_Black', 'M', 'e4e0d6'), (r'Color_008', 'T'), (r'Metal_Corr|Color_A01|Color_003|\|material$', 'M', 'd4b05a'), (r'\|body$', 'P'), (r'chrome', chrome64, CHR), (r'\|window$', 'G'), (r'undercarriage|\|black$|\|frame$', 'U', '0c0d0f'), (r'\|misc$', 'C', '9ea3a9'), (r'rubber_trim|matte_colors', 'K', '17181b'), (r'detail_glass_red|tail_light', 'R'), (r'detail_glass_clear', 'J'), (r'head_light|headlight_paint', 'L', LMP), (r'reflector', 'LR'), (r'', 'K', BLK)]),
 wagon71=dict(src=C150 % 'bus71', rules=[(r'Ground', None), (r'\|Tire', disc(.665), 'e6e2d8'), (r'Set1', bus1, None), (r'Set2', bus2, None), (r'Emission', bus3)]),
 pico=dict(src=C150 % 'mini67', flip=True, cut=[('G', (-.2, .2, .7, .9, -.68, -.60))], rules=[(r'^INT', None), (r'^Glass02', 'G'), (r'^Glass03', mini3), (r'^LP', mini2), (r'^Object_6', mini4, 'd9dbde'), (r'^Body', mini1)]),
)
HX150 = dict(wagon71=dict(X='e9e2d2', K='1b1c1f', C=CHR, I='3a332c', U='15161a', M='e6e2d8'), pico=dict(X='ece9e0', K='15161a', C=CHR, I='3a2a26', M='d9dbde'))
# the open car needs a roof while its cabin is measured (street.py, lod.py); the body that goes into the game has none
_Z = [(.93, 1.535, .60), (.55, 1.575, .65), (.05, 1.575, .67), (-.42, 1.535, .65)]
def _canopy():
    S_ = []
    for (a, y, w), (b_, y2, w2) in zip(_Z, _Z[1:]):
        S_ += [('P', [(-w, y-.03, a), (0, y, a), (0, y2, b_), (-w2, y2-.03, b_)]), ('P', [(0, y, a), (w, y-.03, a), (w2, y2-.03, b_), (0, y2, b_)])]
        for g in (-1, 1): # upper rail, window, pillars
            S_ += [('P', [(g*w, y-.03, a), (g*w2, y2-.03, b_), (g*(w2+.02), y2-.09, b_), (g*(w+.02), y-.09, a)])]
    for g in (-1, 1):
        S_ += [('P', [(g*.62, 1.445, .93), (g*.655, 1.47, .74), (g*.80, 1.14, .74), (g*.79, 1.14, .90)])]
        for a, b_, y, y2, w, w2 in ((.74, .05, 1.475, 1.485, .655, .69), (.05, -.38, 1.485, 1.45, .69, .67)): S_ += [('G', [(g*w, y, a), (g*w2, y2, b_), (g*.80, 1.14, b_), (g*.80, 1.14, a)])]
        S_ += [('P', [(g*.67, 1.45, -.38), (g*.65, 1.445, -.42), (g*.60, 1.17, -.88), (g*.80, 1.14, -.60)]), ('P', [(g*.67, 1.45, -.38), (g*.80, 1.14, -.60), (g*.80, 1.14, -.38), (g*.68, 1.42, -.38)])]
    return S_+[('G', [(-.60, 1.50, -.44), (.60, 1.50, -.44), (.60, 1.19, -.86), (-.60, 1.19, -.86)])]
AG2 = drawn(('P', None, red_), ('K', '15161a', None)); AG2G = drawn(('P', None, red_), ('G', None, grey_), ('K', '15161a', None)); AG2.size = AG2G.size = 70.
CAR['agerralod'] = dict(CAR['agerra'], rules=[(r[0], AG2 if r[1] is AG else AG2G if r[1] is AGG else r[1], *r[2:]) for r in CAR['agerra']['rules']]) # the light body: no white lines, coarser edges of the colours
CAR['caribtop'] = dict(CAR['carib'], sheet=_canopy())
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
        if getattr(cat, 'drawn', None): # colours of a picture
            for k, hx, T, NN in cat(J, B, p, v[f], (n if n is not None else np.zeros_like(v))[f]):
                if len(T): out.append((k, np.array(lin(hx or dict(P='8a8d92', G='1a2026').get(k, BLK))), T.reshape(-1, 3), np.arange(len(T)*3).reshape(-1, 3), NN.reshape(-1, 3), key)); cnt[k] = cnt.get(k, 0)+len(T)
            continue
        for q, planes, pick in c.get('bands', ()):
            if re.search(q, key):
                T, NN = v[f], (n if n is not None else np.zeros_like(v))[f]
                for ax, at in planes: T, NN = cutplane(T, NN, ax, at)
                v, n, f = T.reshape(-1, 3), NN.reshape(-1, 3), np.arange(len(T)*3).reshape(-1, 3); cat = pick
        allz = np.concatenate([(q['v']@np.array(c.get('turnall') or np.eye(3)).T)[:, 2] for q in P if not c.get('keep') or c['keep'](q)]); zm = (allz.min()+allz.max())/2; fz = v[f].mean(1)[:, 2] > zm
        if c.get('bands') and cat in [b[2] for b in c['bands']]: w = cat(v, f) if getattr(cat, 'geo', None) else cat(v[f].mean(1))
        elif getattr(cat, 'both', None): w = cat(v, f, texcol(J, B, p))
        elif getattr(cat, 'geo', None): w = cat(v, f)
        elif callable(cat): w = np.empty(len(f), '<U1'); cc = texcol(J, B, p); w[fz] = cat(cc[fz], True); w[~fz] = cat(cc[~fz], False)
        elif len(cat) == 2: w = np.where(fz, cat[0], cat[1])
        else: w = np.full(len(f), cat)
        for k in np.unique(w):
            if k == 'Z': continue
            hx = (HX150.get(name, {}).get(k) if callable(cat) else None) or col or dict(C=CHR, K=BLK, A=AMB, R=RED, L=LMP, J='dfe6ee', G='1a2026', P='8a8d92', T='15161a', M='b4b8bd').get(k, '55585e'); ff = f[w == k]
            for a, b_ in c.get('cut', ()):
                if a == k and len(ff): l, T = prep6.comps(v, ff); lo, hi = prep6.boxes(l, T); b_ = np.array(b_); kill = (lo >= b_[::2]).all(1) & (hi <= b_[1::2]).all(1); print('  cut', key[:40], int(kill[l].sum())) if kill.any() else None; ff = ff[~kill[l]]
            if len(ff): out.append((k, np.array(lin(hx)), v, ff, n, key)); cnt[k] = cnt.get(k, 0)+len(ff)
    for x, y0, y1, z in c.get('block', ()): v = np.array([[-x, y0, z], [x, y0, z], [x, y1, z], [-x, y1, z]], float); out.append(('K', np.array(lin('0a0b0d')), v, np.array([[0, 1, 2], [0, 2, 3]]), None, 'block'))
    for k, x0, x1, y0, y1, z0, z1 in c.get('add', ()): # small boxes: lamps the source has not got
        K_ = np.array([[x, y, z] for x in (x0, x1) for y in (y0, y1) for z in (z0, z1)], float); F_ = np.array([[0, 1, 3], [0, 3, 2], [4, 6, 7], [4, 7, 5], [0, 4, 5], [0, 5, 1], [2, 3, 7], [2, 7, 6], [0, 2, 6], [0, 6, 4], [1, 5, 7], [1, 7, 3]]); T = K_[F_]; b = (np.cross(T[:, 1]-T[:, 0], T[:, 2]-T[:, 0])*(T.mean(1)-K_.mean(0))).sum(1) < 0; F_[b] = F_[b][:, ::-1]
        out.append((k, np.array(lin(dict(R=RED, L=LMP, A=AMB, C=CHR).get(k, BLK))), K_, F_, None, 'add'))
    for k, q in c.get('sheet', ()): # a pane the source has not got, both sides
        q = np.array(q, float); out.append((k, np.array(lin(dict(G='1a2026', P='8a8d92').get(k, BLK))), q, np.array([[0, 1, 2], [0, 2, 3]]) if np.cross(q[1]-q[0], q[2]-q[0])@(q.mean(0)-[0, .9, 0]) > 0 else np.array([[0, 2, 1], [0, 3, 2]]), None, 'sheet'))
    if c.get('flip'): out = [(a, h, v*[-1, 1, -1], f, None if n is None else n*[-1, 1, -1], k) for a, h, v, f, n, k in out]
    if c.get('calm'): calm(out, *c['calm'])
    prep6.write(OUT % name, out); print(name, cnt)
if __name__ == '__main__':
    for n in sys.argv[1:] or CAR: run(n)
