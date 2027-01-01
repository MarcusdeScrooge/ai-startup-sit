from props import *
pi = math.pi; quick = '--quick' in sys.argv; W, D, H = 44., 30., 17.5; O = Frame(); g = np.random.default_rng(3)
r = Room('room_relic', eye=(0, 6, 0)); SIL, BLK, EBO, RED = 'b9bcc3', '1a1b1f', '3a2f2b', '5a1416'; ebo = 'ph:Wood051:6:1.5708:.1'; ebh = 'ph:Wood051:6:0:.1'
NX = 15.5; SPR = 9.6 # half width of the nave, springing of the vault
stone = dict(tex='ph:Concrete034:10:0:.0'); stock('relic', 'relic_jacket', 'relic_knit', 'gr_varsity', 'relic_ivory', 'gr_denim', 'gr_puffer', 'relic_scarlet', 'gr_ember', 'gr_moth', 'gr_reliquary', pants=('relic_jeans', 'relic_wash', 'relic_trouser', 'gr_emberjeans', 'gr_joggers'))
def big(F, x=1.62, y=1.12, z=2.5): G = Frame(F([0, 0, 0]), F.R); G.R = G.R @ np.diag([x, y, z]); return G
# ---- floor: dark stone slabs with fine silver joints, a woven runner to the altar
r.flat(UP(O), W, D, 'poly', '4b4b50', tex='ph:Marble016:9:0:.35', dens=.95)
for x in np.arange(-W/2+4, W/2, 4): r.flat(UP(O.at(x, .012, 0)), .05, D, 'steel', '8f9299', dens=.5)
for z in np.arange(-D/2+4, D/2, 4): r.flat(UP(O.at(0, .014, z)), W, .05, 'steel', '8f9299', dens=.5)
def runner(X, Y, c, w, h):
    x, y = (X-.5)*7., Y*20.; im = np.ones((h, w, 3))*hexc('2b2224'); line = hexc('a9abb2'); e = 3.5-np.abs(x)
    for k in range(5):
        cy = 2+k*4.; P = crossfleur(1.3); m = np.zeros((h, w), np.uint8); q = np.stack([(P[:, 0]/7+.5)*w, (cy+P[:, 1])/20*h], 1); cv2.fillPoly(m, [np.round(q*8).astype(np.int32)], 255, cv2.LINE_AA, 3); a = (m/255.)[..., None]; im = im*(1-a)+line*.85*a
    for a, b in ((.25, .05), (.55, .03), (.68, .03)): im[np.abs(e-a) < b] = line*.9
    q = (np.abs(((y/.5) % 1)-.5)+np.abs((e-.42)/.22)) < .42; im[q] = hexc('7a1c1f'); return im*(1+.10*nsample(x, y, .5, 5, .1))[..., None]
r.flat(UP(O.at(0, .05, 4.6)), 7, 20, 'poly', '2b2224', tex=runner, dens=1.3)
# ---- the vault: a pointed barrel over the nave, silver ribs, ridge
L = lancet(2*NX, H, SPR, 15)[1:-1]; r.add(np.array([[[x, y, z] for x, y in L] for z in np.linspace(-D/2, D/2, 5)]), 'poly', '66646a', out=np.array([0., 4, 0]), dens=.62, crease=60, **stone)
ZC = [-14.6, -7.3, 0, 7.3, 14.6]
for z in ZC:
    zz = np.clip(z, -14.4, 14.4); moulding(r, O.at(0, 0, zz), L, [(-.05, -.34), (-.55, -.30), (-.72, 0), (-.55, .30), (-.05, .34)], 'poly', '6a6b73', dens=.7)
    moulding(r, O.at(0, 0, zz), L*[.955, .962]+[0, .2], [(0, -.05), (-.07, 0), (0, .05)], 'steel', SIL, dens=.6)
    for sx in (-1, 1): # clustered columns
        for dx, dz, rr in ((0, 0, .55), (.55, 0, .26), (-.55, 0, .26), (0, .55, .26), (0, -.55, .26)): r.lathe(UPZ(O.at(sx*NX+dx, 0, zz+dz)), [(rr*1.35, 0), (rr*1.35, .5), (rr*1.1, .62), (rr, .75), (rr, SPR-.6), (rr*1.12, SPR-.5), (rr*1.12, SPR-.38), (rr, SPR-.3), (rr*1.4, SPR+.1), (rr*1.4, SPR+.3)], 'poly', '3c3d44', n=14, tex='ph:Marble006:6:0:.35', dens=.8)
        r.block(O.at(sx*NX, .3, zz), 1.9, .6, 1.9, 'poly', '26272b', skip='b', tex='ph:Marble006:5:0:.4'); r.solid(O.at(sx*NX, 5, zz), 1.6, 10, 1.6)
        for y in (3.4, SPR-.9): r.lathe(UPZ(O.at(sx*NX, y, zz)), [(.56, 0), (.62, .03), (.62, .13), (.56, .16)], 'steel', SIL, n=18)
r.tube(np.array([[0, H-.25, -D/2], [0, H-.25, D/2]]), .16, 'steel', SIL, n=8, round=False, dens=.5)
# diagonal ribs
for z0, z1 in zip(ZC[:-1], ZC[1:]):
    for a, b in ((z0, z1), (z1, z0)):
        t = np.linspace(0, 1, 25); xx = -NX+2*NX*t; P = np.stack([xx, np.interp(xx, L[:, 0], L[:, 1])-.12, a+(b-a)*t], 1); r.tube(P, .14, 'poly', '6a6b73', n=7, dens=.5, round=False)
# ---- side chapels between the columns
CH = [(-10.95, 5.6), (-3.65, 5.6), (3.65, 5.6), (10.95, 5.6)]; AH = 10.4
for sx in (-1, 1):
    S = Frame((sx*W/2, 0, 0), RY(-sx*pi/2)) # wall plane, looks into the nave
    r.flat(S.at(0, AH/2, 0), D, AH, 'wood', EBO, tex=ebo, dens=.8); r.flat(DN(O.at(sx*(NX+W/2)/2, AH, 0)), W/2-NX, D, 'poly', '36373d', dens=.5, **stone)
    r.flat(Frame((sx*(NX+.02), 0, 0), RY(-sx*pi/2)).at(0, (AH+SPR)/2+.6, 0), D, 2.2, 'poly', '45464d', dens=.4)
    for k, (z, w) in enumerate(CH):
        F = S.at(-sx*z*-1 if False else (z if sx < 0 else -z)*-1, 0, 0); F = Frame((sx*W/2, 0, z), RY(-sx*pi/2)); A = Frame((sx*(NX-.1), 0, z), RY(-sx*pi/2))
        moulding(r, A, lancet(w+.5, AH-.2, 6.6, 10), [(0, -.3), (-.16, -.2), (-.16, .22), (0, .34), (.22, .34), (.3, 0)], 'poly', '565760', dens=.8); moulding(r, A.at(0, 0, .30), lancet(w+.2, AH-.4, 6.6, 10), [(-.05, 0), (0, .07), (.05, 0)], 'steel', SIL, dens=.7)
        # blind tracery on the back wall, light from behind the arch
        moulding(r, F.at(0, 0, .04), lancet(w-.4, 9.6, 6.2, 9), [(.12, 0), (.05, .18), (-.05, .18), (-.12, 0)], 'steel', '777a82', dens=.8)
        r.panel(Frame(F([0, AH-.12, 5.4]), DN(F).R @ RX(-.55)), w-1, .16, 'ffe2bd', 22); r.spot(F([0, AH-.3, 5.2]), F([0, 4.2, 1.2]), 'ffe6c6', 170, 44, .7)
        for sz in (-1, 1): r.flat(Frame(F([sz*(3.65), AH/2, 3.2]), F.R @ RY(-sz*pi/2)), 6.4, AH, 'poly', '3f4047', dens=.45, **stone)
def cabinet(F, w, y0, shelves, h=1.7, d=1.5, base=True):
    if base: r.box(F.at(0, y0/2, d/2+.1), w, y0, d+.2, .05, 'wood', EBO, tex=ebh, skip='bk'); r.block(F.at(0, y0+.05, d/2+.14), w+.1, .1, d+.3, 'steel', SIL, skip='bk')
    for i in range(shelves):
        y = y0+.1+(i+1)*h; r.block(F.at(0, y, .62), w-.1, .09, 1.2, 'steel', '2a2b30', skip='k'); r.panel(Frame(F([0, y-.06, 1.1]), F.R @ RX(pi/2) @ RX(.4)), w-.3, .05, 'ffe6c6', 17)
LEA, LEB = 'ph:Leather026:2:0:.1', 'ph:Leather033A:2:0:.3'
def chapel(sx, k): z, w = CH[k]; return Frame((sx*W/2, 0, z), RY(-sx*pi/2))
C1 = [('jacket', '26262a', LEA), ('hoodie', '1f2024'), ('coat', '2a2a2e', LEA), ('shirt', 'c9c4b8'), ('hoodie', '4a4b52'), ('jacket', '3a2418', LEB), ('tee', '1d1e21'), ('coat', '3a3b42'), ('shirt', '23242a'), ('hoodie', '5a1a1c'), ('jacket', '26262a', LEA)]
for sx, k, sd in ((-1, 0, 1), (-1, 3, 2), (1, 3, 3)): # rails with shelves over them
    F = chapel(sx, k); it = [C1[(i*3+sd*2) % len(C1)] for i in range(12)]; rail(r, F.at(0, 0, 2.3), 5.0, 5.4, it, metal='2b2c31', seed=sd); r.block(F.at(0, 6.7, .8), 5.0, .1, 1.5, 'steel', '2a2b30', skip='k')
    for i, x in enumerate((-1.7, -.4, .95)): folded(r, F.at(x, 6.76, .85), [['26262a', '4a4b52', '1d1e21'], ['c9c4b8', 'a9a59a'], ['5a1a1c', '26262a', '3a3b42']][(i+sd) % 3], seed=i)
    r.thing(skin('hat', height=.55), F.at(2.0, 6.76, .85, RY(.4)), 900, dens=1.6); hung(r, big(F.at(0, 5.35, 3.35), 1.25, 1.2, 1.25), ('gr_puffer', 'gr_varsity', 'gr_ember')[sd-1], dens=2.6, seed=sd); r.tube(np.array([F([0, 5.45, 2.3]), F([0, 5.45, 3.4])]), .04, 'steel', '8f9299', n=7)
# hero jacket on a bust, candles
F = chapel(-1, 2); r.box(F.at(0, .7, 2.6), 3.6, 1.4, 3.0, .05, 'poly', '232428', tex='ph:Marble006:5:0:.5', skip='b'); r.block(F.at(0, 1.42, 2.6), 3.7, .06, 3.1, 'steel', SIL, skip='b'); r.solid(F.at(0, 2.5, 2.4), 4.2, 5, 3.6)
r.lathe(UPZ(F.at(0, 1.45, 2.6)), [(0, 0), (.7, 0), (.7, .08), (.09, .14), (.08, 1.2), (0, 1.2)], 'steel', SIL, n=22); hung(r, big(F.at(0, 6.15, 2.6), 1.62, 1.28, 2.3), 'relic_jacket', dens=2.6); B_ = F.at(0, 5.7, 2.55); r.lathe(UPZ(B_), [(.34, 0), (.27, .3), (.26, .62), (.28, .66), (0, .68)], 'poly', '2f3036', n=18, tex='ph:Fabric066:2:0:0')
for x, h_ in ((-2.2, 3.4), (2.2, 2.8)): r.thing(skin('candle', height=h_), F.at(x, .02, 4.3, RY(.3*x)), 4500, dens=1.8); [r.globe(F([x+dx*h_/3.4, h_*dy, 4.3]), 'ffb765', .7, .05) for dx, dy in ((0, 1.06), (-.95, .86), (.95, .86))]
# plinths for the figures that wear the real clothes
for i, (sx, k) in enumerate(((-1, 1), (1, 1), (1, 2))):
    F = chapel(sx, k); r.lathe(UPZ(F.at(0, 0, 3.0)), [(1.9, 0), (1.9, .5), (1.8, .58), (1.8, .75), (1.72, .82), (0, .82)], 'poly', '26272b', n=30, tex='ph:Marble006:5:0:.5'); r.lathe(UPZ(F.at(0, 0, 3.0)), [(1.83, .60), (1.87, .62), (1.87, .70), (1.83, .72)], 'steel', SIL, n=30); r.panel(Frame(F([0, .84, 3.0]), UP(F).R), .4, .4, 'ffe2bd', .1, show=False); p = F([0, .82+3.0, 3.0]); r.mark(f'look{i+1}', p, math.atan2(*(-(F.R[:, 2]))[[0, 2]])); r.solid(F.at(0, .41, 3.0), 3.0, .82, 3.0); emblem(r, F.at(0, 7.0, .1), 1.25, .10, 'steel', SIL); r.spot(F([0, 9.4, 5.9]), F([0, 3.2, 2.6]), 'fff0da', 230, 28, .7)
# silver under glass
F = chapel(1, 0); cabinet(F, 5.2, 3.2, 3); r.solid(F.at(0, 3, 1), 5.4, 6, 2.2)
def ring(G, s, big=False): r.lathe(G, [(s, 0), (s*1.22, s*.15), (s*1.22, s*.55), (s, s*.7), (s*.86, s*.55), (s*.86, s*.15), (s, 0)], 'steel', SIL, n=16, dens=2.5); emblem(r, Frame(G([0, s*1.18, s*.35]), G.R @ RX(-pi/2)), s*.55, .03, 'steel', 'd9dce2', dens=3) if big else None
for sh in range(3):
    y = 3.35+(sh+1)*1.7
    for i in range(5):
        x = -2.0+i*1.0; r.box(F.at(x, y+.16, .7), .72, .24, .72, .03, 'poly', RED, tex='ph:Fabric066:1:0:0', dens=1.3)
        if (i+sh) % 3 == 0: r.lathe(UPZ(F.at(x, y+.28, .7)), [(0, 0), (.24, .0), (.2, .2), (.12, .5), (.09, .72), (0, .74)], 'poly', '26262a', n=16); emblem(r, F.at(x, y+.62, .92, RX(-.35)), .2, .04, 'steel', 'd9dce2', dens=3)
        else: ring(Frame(F([x, y+.44, .62]), F.R @ RX(-.25)), .17, True)
for i in range(4): r.thing(skin(('bag3', 'hat', 'beanie', 'bag3')[i], height=(.8, .5, .6, .95)[i]), F.at(-1.9+i*1.28, 3.34, 1.0, RY(.25-.2*i)), 1400, dens=2)
# ---- altar: counter, window of light, the name
Z = -D/2; AP = O.at(0, 0, Z); r.flat(AP.at(0, H/2, 0), 2*NX+2, H, 'poly', '45464d', dens=.7, **stone)
def glass_(X, Y, c, w, h):
    x, y = (X-.5)*4.4, Y*10.; k = np.random.default_rng(12); P = np.stack([k.uniform(-2.2, 2.2, 150), k.uniform(0, 10, 150)], 1); P = np.concatenate([P, P*[-1, 1]]); d = np.hypot(x[..., None]-P[:, 0], (y[..., None]-P[:, 1])*.8); i = np.argsort(d, -1)[..., :2]; d1, d2 = np.take_along_axis(d, i, -1)[..., 0], np.take_along_axis(d, i, -1)[..., 1]
    pal = np.array([hexc(q) for q in ('f2d9a6', 'e9b45a', 'd9c9a8', '8a1f22', 'c98a3a', '6b7f95', 'f6ead0', '4a5a70')]); im = pal[(i[..., 0] % 150*7) % 8]*(1.05-.35*d1/.5)[..., None]; im[(d2-d1) < .05] = .02; xx, yy = x/1.0, (y-6.6)/1.0; P_ = crossfleur(1.7); m = np.zeros((h, w), np.uint8); q = np.stack([(P_[:, 0]/4.4+.5)*w, (6.4+P_[:, 1])/10*h], 1); cv2.fillPoly(m, [np.round(q*8).astype(np.int32)], 255, cv2.LINE_AA, 3); im = im*(1-(m/255.)[..., None])+hexc('fbf4e2')*(m/255.)[..., None]; e = cv2.morphologyEx(m, cv2.MORPH_GRADIENT, np.ones((max(3, w//90),)*2, np.uint8)); im[e > 120] = .02; return im
for i, (x, h_, y0) in enumerate(((-6.1, 7.4, 7.2), (0, 9.3, 7.2), (6.1, 7.4, 7.2))):
    G = AP.at(x, y0, .12); line = lancet(4.4, h_, h_-3.6, 11); T = np.array(earcut([tuple(q) for q in line])); r.solidpoly(G, T, [], 0, 'poly', 'ffffff', dens=1.7); q = r.P[-1]; q['tex'] = None
    q['skin'] = (type('G', (), dict(color=lambda s_, P, N, h_=h_: (lambda im: im[np.clip((P[:, 1]/10.*600).astype(int), 0, 599), np.clip(((P[:, 0]/4.4+.5)*264).astype(int), 0, 263)])(glass_.im)))(), Inv(G), 1.); q['emt'] = 1.15 if i == 1 else .95
    moulding(r, G, line, [(-.12, 0), (-.12, .3), (.1, .42), (.34, .3), (.36, 0)], 'poly', '5f6069', dens=.9); moulding(r, G.at(0, 0, .42), line*[1.03, 1.0], [(-.05, 0), (0, .06), (.05, 0)], 'steel', SIL, dens=.8)
    r.panel(G.at(0, h_*.45, .5), 3.6, h_*.75, 'ffdca6', 1.5, show=False)
XX, YY = np.meshgrid((np.arange(264)+.5)/264, (np.arange(600)+.5)/600); glass_.im = np.clip(glass_(XX, YY, None, 264, 600), 0, 1)
r.block(AP.at(0, 5.55, .5), 17, 2.5, 1.0, 'wood', '2c2422', tex=ebh, skip='bk'); r.ring(AP.at(0, 5.55, 1.0), 16.6, 2.1, .02, [(.05, 0), (.05, .06), (-.05, .06), (-.05, 0)], 'steel', SIL, q=1, crease=20)
wd = r.letters(AP.at(0, 5.05, 1.16), 'Graven', 'UnifrakturCook', 1.9, .16, 'steel', 'd7dae0', side=('steel', '8b8e96'), track=.08, dens=2.2); r.panel(Frame(AP([0, 5.7, 1.12]), RY(pi)), wd, .8, 'ffe6c8', 5, show=False)
for sx in (-1, 1): emblem(r, AP.at(sx*7.1, 5.6, 1.02), .8, .10, 'steel', 'd7dae0', dens=2)
CT = O.at(0, 0, -10.4); r.box(CT.at(0, 1.75, 0), 11, 3.5, 2.6, .06, 'poly', '202125', tex='ph:Marble006:6:0:.55', skip='b', dens=1.1); r.box(CT.at(0, 3.62, 0), 11.6, .24, 3.1, .05, 'poly', '2b2c31', tex='ph:Marble006:6:0:.55'); r.block(CT.at(0, 3.44, 0), 11.3, .08, 2.9, 'steel', SIL, skip='tb'); r.solid(CT.at(0, 1.87, 0), 11.6, 3.74, 3.1)
for x in (-4.1, 0, 4.1):
    moulding(r, CT.at(x, .35, 1.32), lancet(2.9, 2.75, 1.5, 7), [(.08, 0), (.03, .1), (-.05, .1), (-.1, 0)], 'steel', SIL, dens=1); emblem(r, CT.at(x, 1.6, 1.31), .72, .08, 'steel', SIL, dens=1.6)
r.thing(skin('candle', height=2.6), CT.at(-4.6, 3.74, -.2), 5000, dens=2); [r.globe(CT([-4.6+dx, 3.74+dy, -.2]), 'ffb765', .6, .05) for dx, dy in ((0, 2.75), (-.72, 2.25), (.72, 2.25))]
S_ = Frame(CT([3.6, 4.35, .15]), RX(-.22)); r.box(S_, 1.5, 1.05, .08, .03, 'steel', '202125'); r.flat(S_.at(0, 0, .05), 1.36, .9, 'poly', '14151a', tex=image(words(408, 270, '14151a', [('Graven', 204, 80, 74, 'd7dae0', 'UnifrakturCook'), ('КАТАЛОГ', 204, 190, 44, 'e9c27a', 'Inter:bold')])), dens=3); r.P[-1]['emt'] = .5; r.block(CT.at(3.6, 3.85, 0), .9, .1, .7, 'steel', '202125')
r.thing(skin('stack', height=.75), CT.at(.4, 3.75, .1), 900, dens=1.8); r.mark('terminal', CT([0, 4.4, .6])); r.mark('clerk', (0, 3.2, -12.5), pi)
# ---- two cases on the way, leather to sit on
for sx in (-1, 1):
    V_ = O.at(sx*8.2, 0, -3.4); r.box(V_.at(0, 1.35, 0), 5.0, 2.7, 2.5, .05, 'wood', '2f2624', tex=ebh, skip='b'); r.block(V_.at(0, 2.74, 0), 5.1, .08, 2.6, 'steel', SIL, skip='b'); r.flat(UP(V_.at(0, 2.80, 0)), 4.8, 2.3, 'poly', RED, tex='ph:Fabric066:1.2:0:0', dens=1.4)
    for qx in (-1, 1):
        for qz in (-1, 1): r.block(V_.at(qx*2.48, 3.4, qz*1.23), .07, 1.25, .07, 'steel', SIL, skip='tb')
    r.ring(Frame(V_([0, 4.02, 0]), UP(V_).R), 4.96, 2.46, .01, [(.05, 0), (.05, .07), (-.05, .07), (-.05, 0)], 'steel', SIL, q=1, crease=20); r.pane(V_.at(0, 3.42, 0), 4.9, 1.2, 2.4, 'cfd8de', .9); r.solid(V_.at(0, 2.05, 0), 5.1, 4.1, 2.6)
    for i in range(7): ring(Frame(V_([-1.95+i*.65, 2.98, .55]), RX(-.3)), .15, i % 2 == 0)
    for i in range(3): # chains with a cross
        cx = -1.5+i*1.5; t = np.linspace(0, 2*pi, 34); r.tube(V_(np.stack([cx+.45*np.sin(t), np.full(34, 2.83), -.45-.38*np.cos(t)], 1)), .028, 'steel', SIL, n=5, round=False, dens=2); emblem(r, UP(V_.at(cx, 2.82, .05)), .19, .04, 'steel', 'd9dce2', dens=3)
    r.spot((sx*8.2, 14.5, -1.0), (sx*8.2, 2.8, -3.4), 'fff0dc', 260, 13, .6)
    r.spot((sx*6, 14.2, 8.5), (sx*9.4, 1.4, 6.6), 'ffe6c8', 260, 22, .8)
chesterfield(r, Frame((9.9, 0, 6.6), RY(-pi/2)), 7.6, '3b3735'); table(r, O.at(6.2, 0, 6.6), 2.0, 3.2, 1.4, 'ph:Wood051:4:0:.1', '3a2f2b'); r.thing(skin('hat', height=.5), O.at(6.2, 1.4, 7.3), 900, dens=1.8); r.thing(skin('bag3', height=.8), O.at(6.1, 1.4, 5.9, RY(1.2)), 1200, dens=1.8)
# left of the runner: a table of folded things and a rail of leather
TB = O.at(-8.4, 0, 8.2); r.box(TB.at(0, 1.2, 0), 4.6, 2.4, 2.6, .05, 'wood', '2f2624', tex=ebh, skip='b'); r.block(TB.at(0, 2.44, 0), 4.8, .1, 2.8, 'steel', SIL, skip='b'); r.solid(TB.at(0, 1.3, 0), 4.8, 2.6, 2.8)
for i in range(6): folded(r, TB.at(-1.55+(i%3)*1.55, 2.49, -.6+(i//3)*1.2), [['26262a', '3a3b42', '26262a', '4a4b52'], ['c9c4b8', 'a9a59a', '6b675f'], ['5a1a1c', '26262a', '5a1a1c']][i % 3], seed=i, w=1.2, d=.95)
rail(r, O.at(-9.6, 0, 3.4), 6.0, 5.3, [('jacket', '26262a', LEA), ('jacket', '3a2418', LEB), ('coat', '2a2a2e', LEA), ('hoodie', '1f2024'), ('hoodie', '5a1a1c'), ('jacket', '26262a', LEA), ('shirt', '23242a'), ('coat', '3a3b42'), ('jacket', '4a3326', LEB), ('hoodie', '4a4b52'), ('jacket', '26262a', LEA), ('shirt', 'c9c4b8'), ('hoodie', '1f2024')], metal='8f9299', seed=9)
r.spot((-6, 14.2, 1), (-9.6, 3, 3.4), 'ffe6c8', 300, 20, .8)
rug_ = lambda: None
# ---- chandeliers of iron
for z in (5.2, -5.2):
    G = O.at(0, 7.9, z); r.thing(skin('chand', height=9.4), G, 9000, dens=1.5, tint=lambda c: c*1.3+.03)
    for i in range(8): a = i*pi/4; p = G([2.55*math.cos(a), 1.25, 2.55*math.sin(a)]); r.lathe(UPZ(Frame(p)), [(.06, -.05), (.06, .32), (0, .33)], 'poly', 'efe6d0', n=8, dens=.8); r.lathe(UPZ(Frame(p+[0, .34, 0])), [(0, 0), (.05, .06), (.03, .15), (0, .24)], 'poly', 'ffcf8a', n=8, dens=.8); r.P[-1]['em'] = np.array([1.2, .75, .3]); r.P[-1]['cast'] = False; r.globe(p+[0, .5, 0], 'ffb765', 2.6, .08)
# ---- the way out: iron-bound doors under a pointed arch
FW = Frame((0, 0, D/2), RY(pi)); r.flat(FW.at(0, H/2, 0), 2*NX+2, H, 'poly', '45464d', dens=.6, **stone); line = lancet(9., 11.4, 7.2, 12); r.solidpoly(FW.at(0, 0, .1), np.array(earcut([tuple(q) for q in lancet(8.4, 11., 7.2, 12)])), [], 0, 'wood', '4a362a', dens=.9); r.P[-1]['skin'] = (type('W', (), dict(color=lambda s_, P, N: photoat('Planks023A', P[:, 1], P[:, 0], 5.)*np.array([.75, .62, .55])))(), Inv(FW.at(0, 0, .1)), 1.)
moulding(r, FW, line, [(-.3, 0), (-.3, .5), (0, .8), (.5, .5), (.6, 0)], 'poly', '565760', dens=.8); moulding(r, FW.at(0, 0, .74), line, [(-.06, 0), (0, .08), (.06, 0)], 'steel', SIL)
r.block(FW.at(0, 5.4, .14), .12, 10.8, .1, 'steel', '26272b', skip='k')
for y in (1.6, 4.4, 7.2):
    for sx in (-1, 1): r.block(FW.at(sx*2.1, y, .16), 3.8, .34, .08, 'steel', '2f3036', skip='k'); [r.lathe(FW.at(sx*(.7+i*.9), y, .2), [(0, .06), (.08, .05), (.1, 0)], 'steel', SIL, n=8) for i in range(4)]
for sx in (-1, 1): r.lathe(FW.at(sx*.75, 4.9, .2), [(.24, 0), (.3, .04), (.3, .1), (.24, .14), (.18, .1), (.18, .04), (.24, 0)], 'steel', SIL, n=18)
emblem(r, FW.at(0, 13.2, .1), 1.2, .16, 'steel', SIL); r.spot((0, 13.8, 7), (0, 6, 15), 'ffe0b8', 300, 34, .8); r.spot((0, 15, -4), (0, 3.6, -11), 'ffe9d0', 420, 22, .7); r.panel(Frame((0, 16.6, 0), DN(O).R), 3, 26, 'e6ecff', .55, show=False)
for x_ in (-10, 0, 10):
    for z_ in (-9, 0, 9): r.panel(Frame((x_, 10.8, z_), DN(O).R), 6, 6, 'fff0de', .95, show=False)
r.mark('out', FW([0, 4, .8])); r.mark('in', (0, 3.2, 11.2), 0.)
for p, c, rg, b in (((0, 10, 5), 'ffdcb0', 24, .5), ((0, 10, -6), 'ffdcb0', 24, .5), ((-17, 8, 0), 'ffe6cc', 16, .35), ((17, 8, 0), 'ffe6cc', 16, .35)): r.bulb(p, c, rg, b)
r.solid(O.at(0, -.5, 0), W+2, 1, D+2); r.solid(O.at(0, H+.5, 0), W+2, 1, D+2); r.solid(O.at(0, H/2, D/2+.4), W, H, .8); r.solid(O.at(0, H/2, -D/2-.1), W, H, 2.2)
for sx in (-1, 1): r.solid(O.at(sx*(W/2+.4), H/2, 0), .8, H, D)
for sx in (-1, 1): # soft light on the vault, from behind the cornice of the arches
    for z in (-11, -3.65, 3.65, 11): r.panel(Frame((sx*(NX-.9), AH+.7, z), look(np.zeros(3), unit(np.array([-sx*.55, 1., 0]))).R), 5.6, .3, 'ffd9a6', 9, show=False)
for q in r.lights: q['c'] *= 2.4
if __name__ == '__main__':
    if quick: r.bake(dens=13, pages=3, rays=49, bounces=2)
    else: r.bake(dens=25, pages=7, rays=121, bounces=3, mul=2, expo=1.75)
    r.out(); A = [((0, 6.4, 13.4), (0, 6.6, -15), 80), ((9, 6, 9), (-20, 4.6, 0), 82), ((-9, 6, 9), (20, 4.6, -2), 82), ((4, 6, -6), (-3, 5.5, 15), 84)]; v = [r.view(a, b, f, 960, 600) for a, b, f in A]; cv2.imwrite('/home/claude/rooms/out/relic_all.png', np.vstack([np.hstack(v[:2]), np.hstack(v[2:])])[..., ::-1])
