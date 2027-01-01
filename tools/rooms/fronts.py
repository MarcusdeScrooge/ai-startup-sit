from props import *
"""street fronts of the three boutiques: origin on the pavement line, +z out into the street, the wall of the house at z = -1.6"""
pi = math.pi; quick = '--quick' in sys.argv; O = Frame(); ZW = -1.6; flat_tone = lambda x: np.clip(x, 0, 1)**(1/2.2); XX = lambda F: Frame(F.p if hasattr(F, 'p') else F([0, 0, 0]), F.R)
def seen(path, crop, blur=1.6): # the shop behind the glass of its door
    im = cv2.imread(path); im = (im if im is not None else np.full((1200, 1920, 3), 120, np.uint8))[..., ::-1]/255.; x0, y0, x1, y1 = crop; return cv2.GaussianBlur(im[y0:y1, x0:x1].astype(np.float32), (0, 0), blur)
def doors(r, F, w, h, im, mat, col, met, z=.45, kick=True, bars=0): # two leaves of glass, w = whole width
    for sx in (-1, 1):
        lw = w/2-.06; G = F.at(sx*w/4, h/2+.1, z); half = im[:, :im.shape[1]//2] if sx < 0 else im[:, im.shape[1]//2:]
        r.flat(G, lw, h, 'poly', 'ffffff', tex=lambda X, Y, c, W_, H_, half=half: cv2.resize(half[::-1], (W_, H_), interpolation=cv2.INTER_AREA), dens=1.5); r.P[-1]['em'] = np.array([.05, .042, .03]); r.P[-1]['glow'] = True
        r.ring(G, lw, h, .02, [(0, 0), (0, .26), (-.32, .26), (-.32, .04)], mat, col, q=1, crease=20)
        if kick: r.block(G.at(0, -h/2+.62, .13), lw-.6, .7, .2, 'steel', met, tex='brushed', skip='lrk')
        for i in range(bars): r.block(G.at(0, -h/2+h*(i+1)/(bars+1), .13), lw-.6, .12, .14, mat, col, skip='lrk')
        r.tube(np.array([F([sx*.42, h*.36, z+.25]), F([sx*.42, h*.36, z+.58]), F([sx*.42, h*.64, z+.58]), F([sx*.42, h*.64, z+.25])]), .075, 'steel', met, n=9)
def shopwindow(r, c, w, y0, y1, back, side, floor, frame_, zf=1.2, fr=.22, lamp='ffe6c4', p=30, btex=None, ftex=None, alpha=.86, top='c9c0ae'):
    F = O.at(c, 0, 0); hh = y1-y0; d = zf-ZW-.1; zm = (zf+ZW+.1)/2; r.flat(UP(F.at(0, y0, zm)), w, d, 'wood' if ftex else 'poly', floor, tex=ftex); r.flat(F.at(0, (y0+y1)/2, ZW+.1), w, hh, 'poly', back, tex=btex, dens=1.0); r.flat(DN(F.at(0, y1, zm)), w, d, 'poly', top)
    for sx in (-1, 1): r.flat(Frame(F([sx*w/2, (y0+y1)/2, zm]), RY(-sx*pi/2)), d, hh, 'poly', side, tex=btex)
    if fr: r.ring(F.at(0, (y0+y1)/2, zf+.02), w, hh, .02, [(0, -.1), (0, .14), (-fr, .14), (-fr, -.1)], 'steel', frame_, q=1, crease=20)
    r.pane(F.at(0, (y0+y1)/2, zf-.02), w-.2, hh-.2, .06, 'd2dfe4', alpha); r.panel(Frame(F([0, y1-.05, zf-.45]), RX(pi/2) @ RX(-.5)), w-.4, .16, lamp, p); r.panel(Frame(F([0, y1-.06, -.4]), RX(pi/2)), w-1, 1.4, lamp, 1.9, show=False); r.bulb(F([0, y1-2.2, .2]), lamp, 13, 1.0, night=True); return F
def bust(r, B, col, tex='ph:Fabric066:2:0:0', stand='b0905a'): # a tailor's figure: stands at y=0 of B, shoulders at 5.2
    r.lathe(UPZ(B), [(0, 0), (.62, 0), (.62, .07), (.08, .12), (.07, 1.9), (0, 1.9)], 'steel', stand, n=20); prof = [(1.75, .60, .42), (2.1, .74, .50), (2.9, .70, .46), (3.7, .84, .52), (4.4, .98, .55), (4.9, .96, .50), (5.25, .60, .38), (5.42, .30, .30), (5.9, .26, .28), (6.2, .27, .29)]; a = -np.linspace(0, 2*pi, 25); rows = [B(np.stack([rx*np.cos(a), np.full(25, y), rz*np.sin(a)], 1)) for y, rx, rz in prof]; r.add(np.array([np.repeat(B([[0, 1.75, 0]]), 25, 0)]+rows+[np.repeat(B([[0, 6.25, 0]]), 25, 0)]), 'poly', col, tex=tex)
def big(F, x=1.62, y=1.12, z=2.5): G = Frame(F([0, 0, 0]), F.R); G.R = G.R @ np.diag([x, y, z]); return G
def lantern(r, F, met, em=(1., .74, .42), col='ffd9a0', s=1.): # six-sided lamp on a bracket, F on the wall looking out
    r.tube(F(np.array([[0, .9*s, 0], [0, 1.05*s, .5*s], [0, .75*s, .95*s]])), .05*s, 'steel', met, n=6); G = UPZ(F.at(0, -.75*s, .95*s)); r.lathe(G, [(0, 0), (.22*s, .05*s), (.24*s, .16*s)], 'steel', met, n=6, crease=20); r.lathe(G, [(.22*s, .16*s), (.34*s, 1.0*s)], 'poly', 'fff0d0', n=6, crease=20, dens=.8); r.P[-1]['em'] = np.array(em); r.P[-1]['cast'] = False; r.lathe(G, [(.40*s, 1.0*s), (.40*s, 1.08*s), (.12*s, 1.36*s), (.05*s, 1.55*s), (0, 1.56*s)], 'steel', met, n=6, crease=20)
    for k in range(6): a = k*pi/3; r.tube(np.array([G([.235*s*math.cos(a), .235*s*math.sin(a), .16*s]), G([.36*s*math.cos(a), .36*s*math.sin(a), 1.0*s])]), .02*s, 'steel', met, n=4, round=False, dens=.5)
    r.globe(F([0, -.2*s, 1.0*s]), col, 7*s*s, .2)
def finish(r, name, cam, dens=21, pages=5, rays=121, expo=1.):
    r.bake(dens=12 if quick else dens, pages=2 if quick else pages, rays=49 if quick else rays, bounces=2 if quick else 3, mul=1, expo=expo, tone=flat_tone); r.out(); v = [r.view(a, b, f, 960, 520) for a, b, f in cam]; cv2.imwrite(f'/home/claude/rooms/out/{name}_all.png', np.vstack([np.hstack(v[:2]), np.hstack(v[2:])])[..., ::-1])
OUT = '/home/claude/rooms/out/'
# =================================================================================================================== ONYXRITE
def relic():
    stock('relic', 'relic_jacket', 'relic_knit', 'gr_varsity', 'relic_ivory', 'gr_denim', 'gr_puffer', 'relic_scarlet', 'gr_ember', 'gr_moth', 'gr_reliquary')
    r = Room('front_relic', eye=(0, 6, 30)); r.sky = (1.12, 1.12, 1.12); SIL, STN, STD = 'b9bcc3', '5b5c62', '3a3b41'; st = 'ph:Bricks104:7:0:.0'; mar = 'ph:Marble006:5:0:.5'
    r.flat(O.at(-39.2, 7.6, -.9), 33.6, 15.2, 'poly', STN, tex='ph:Concrete034:8:0:0', dens=.8); r.flat(O.at(39.2, 7.6, -.9), 33.6, 15.2, 'poly', STN, tex='ph:Concrete034:8:0:0', dens=.8); r.flat(O.at(0, 13.2, -.3), 45, 3.6, 'poly', STN, tex='ph:Concrete034:8:0:0', dens=.8)
    for sx in (-1, 1): r.flat(Frame((sx*56, 7.6, -1.2), RY(sx*pi/2)), .9, 15.2, 'poly', STN, dens=.5)
    # courses of the stone: thin shadow joints
    for y in (3.2, 6.1, 9.0, 11.9):
        for sx in (-1, 1): r.block(O.at(sx*39.2, y, -.9), 33.4, .07, .06, 'poly', '2a2b2f', skip='lrk', dens=.5)
    [r.block(O.at(sx*31.1, .55, -.35), 49.8, 1.1, 1.5, 'poly', '1f2024', tex=mar, skip='kb') for sx in (-1, 1)]; r.block(O.at(0, 14.75, -.1), 112, .5, 2.2, 'poly', STD, skip='k', tex='ph:Concrete034:8:0:0'); r.block(O.at(0, 14.4, -.25), 112, .16, 1.7, 'steel', SIL, skip='kt', dens=.6)
    # buttresses with small gables and a cross in each
    for x in (-55.2, -44.6, -34, -23.2, -6.9, 6.9, 23.2, 34, 44.6, 55.2):
        b = abs(x) < 25; w = 1.5; r.block(O.at(x, 4.2, .15), w+.5, 8.4, 2.6, 'poly', STD, tex=mar if b else 'ph:Concrete034:8:0:0', skip='kb'); q = np.array([[-1.0, 0], [1.0, 0], [0, 1.7]]); r.solidpoly(O.at(x, 8.4, ZW), np.array(earcut([tuple(p) for p in q])), [q], 3.05, 'poly', STD, dens=.9); r.block(O.at(x, 11.2, -.35), w, 6.0, 1.6, 'poly', STD, tex='ph:Concrete034:8:0:0', skip='kb'); r.block(O.at(x, 1.1, .2), w+.8, 2.2, 2.9, 'poly', '1f2024', tex=mar, skip='kb')
        emblem(r, O.at(x, 6.4, 1.46), .62, .12, 'steel', SIL, dens=1.8); r.block(O.at(x, 2.26, .22), w+.7, .12, 2.9, 'steel', SIL, skip='kb', dens=.7); r.block(O.at(x, 8.36, .2), w+.6, .1, 2.72, 'steel', SIL, skip='kb', dens=.7)
        if b: r.lathe(UPZ(O.at(x, 14.95, .2)), [(.62, 0), (.62, .2), (.3, .5), (.34, .7), (.02, 2.4), (0, 2.4)], 'poly', STD, n=8, crease=20)
    # blind arches of the wings with coloured glass, light behind it
    for k, x in enumerate((-49.9, -39.3, -28.6, 28.6, 39.3, 49.9)):
        for dx in (-1.95, 1.95): G = O.at(x+dx, 2.7, -.78); line = glasslancet(r, G, 3.1, 7.4, 4.9, .62, 12+k % 3, em=True, dens=1.3); moulding(r, G, line, [(-.10, 0), (-.10, .22), (.1, .34), (.3, .22), (.32, 0)], 'poly', '6c6d74', dens=.8)
        G = O.at(x, 2.0, -.8); moulding(r, G, lancet(8.0, 11.2, 5.6, 11), [(-.16, 0), (-.16, .3), (.1, .6), (.36, .3), (.4, 0)], 'poly', '74757c', dens=.8); moulding(r, G.at(0, 0, .6), lancet(8.2, 11.3, 5.6, 11), [(-.05, 0), (0, .07), (.05, 0)], 'steel', SIL, dens=.7); emblem(r, O.at(x, 11.0, -.75), .8, .12, 'steel', SIL, dens=1.4); r.panel(O.at(x, 5.8, -.55), 5.6, 5.6, 'ffd49a', .5, show=False)
    # two deep windows
    for s, c in ((0, -15.05), (1, 15.05)):
        F = shopwindow(r, c, 14.6, 1.9, 11.4, '241f22', '2c2a2f', '2b2527', '2a2b30', btex='ph:Fabric066:3:0:0', ftex='ph:Wood051:5:0:.1', p=34, top='47474d'); r.block(F.at(0, 1.0, .75), 14.6, 1.8, 1.2, 'poly', '1f2024', tex=mar, skip='kblr'); r.block(F.at(0, 1.86, .8), 14.6, .12, 1.3, 'steel', SIL, skip='klr')
        for dx in (-4.87, 0, 4.87): line = lancet(4.7, 9.3, 5.2, 9); moulding(r, F.at(dx, 1.95, 1.18), line, [(-.13, 0), (-.13, .22), (0, .32), (.13, .22), (.13, 0)], 'steel', '4a4b52', dens=.8)
        r.flat(F.at(0, 10.55, 1.1), 14.6, .01, 'poly', '000000', dens=.2) if False else None
        for dx in (-4.87, 0, 4.87): # spandrels above the points
            L = lancet(4.7, 9.3, 5.2, 9)[2:-2]; pts = np.concatenate([[[-2.44, L[0, 1]]], L, [[2.44, L[-1, 1]], [2.44, 9.5], [-2.44, 9.5]]]); area = .5*np.sum(pts[:, 0]*np.roll(pts[:, 1], -1)-np.roll(pts[:, 0], -1)*pts[:, 1]); pts = pts if area > 0 else pts[::-1]; r.solidpoly(F.at(dx, 1.95, 1.2), np.array(earcut([tuple(p) for p in pts])), [], 0, 'poly', STD, dens=.9)
        for dx in (-4.87, 0, 4.87): r.spot(F([dx, 11.0, .8]), F([dx*.95, 5.4, -.9]), 'ffe0b4', 90, 34, .7)
        r.flat(F.at(0, 6.4, ZW+.14), 13.2, 8.2, 'poly', '5a1416', tex='ph:Fabric066:2:0:0', dens=.8); emblem(r, F.at(0, 7.4, ZW+.16), 2.3, .08, 'steel', '8d9097', dens=1.4)
        B = F.at(-4.87, 1.9, -.25)
        if s == 0: hung(r, big(B.at(0, 6.0, .05), 1.62, 1.28, 2.3), 'relic_jacket', dens=2.4); r.lathe(UPZ(B), [(0, 0), (.62, 0), (.62, .07), (.08, .12), (.07, 3.4), (0, 3.4)], 'steel', SIL, n=20); r.lathe(UPZ(B.at(0, 5.95, 0)), [(.34, 0), (.27, .3), (.26, .62), (0, .68)], 'poly', '2f3036', n=18)
        else: bust(r, B, '2f3036', stand=SIL); hung(r, big(B.at(0, 5.70, .04), 1.66, 1.15, 2.75), 'gr_varsity', seed=3, dens=2.4)
        B = F.at(4.87, 1.9, -.25); bust(r, B, '2f3036', stand=SIL); hung(r, big(B.at(0, 5.70, .04), 1.66, 1.15, 2.75), 'gr_ember' if s == 0 else 'gr_denim', seed=5+s, dens=2.4)
        K = F.at(0, 1.9, .1); r.box(K.at(0, .8, 0), 3.2, 1.6, 1.8, .05, 'poly', '26272b', tex=mar, skip='b'); r.block(K.at(0, 1.62, 0), 3.3, .08, 1.9, 'steel', SIL, skip='b'); r.thing(skin('candle', height=2.6), K.at(-.9, 1.66, -.3), 3000, dens=1.6); [r.globe(K([-.9+dx, 1.66+dy, -.3]), 'ffb765', .5, .05) for dx, dy in ((0, 2.75), (-.72, 2.25), (.72, 2.25))]; r.thing(skin('hat', height=.55), K.at(.7, 1.66, .2), 800, dens=1.8); folded(r, F.at(-1.0, 1.92, .7), ['5a1a1c', '26262a', '4a4b52'], seed=s, w=1.2, d=.8)
    # the portal: orders of arches going in, iron-bound doors standing under coloured glass
    P_ = O.at(0, 0, 0); r.flat(UP(P_.at(0, .14, 0)), 12.3, 3.2, 'poly', '4b4b50', tex='ph:Marble016:6:0:.3'); r.block(P_.at(0, .07, 1.7), 12.3, .14, .3, 'poly', '2a2b2f', skip='kb')
    for i, (w, h, z) in enumerate(((11.6, 12.6, .9), (10.4, 12.0, .35), (9.2, 11.4, -.2))): line = lancet(w, h, 6.9, 13); moulding(r, P_.at(0, 0, z), line, [(-.6, -.6), (-.6, -.1), (-.34, .22), (0, .34), (.32, .2), (.5, 0)], 'poly', ('66676f', '55565d', '66676f')[i], dens=.95, out=np.array([0., 5., 60.])); moulding(r, P_.at(0, 0, z+.36), line, [(-.06, 0), (0, .08), (.06, 0)], 'steel', SIL, dens=.8)
    ol = lancet(11.6, 12.6, 6.9, 13); half = ol[:len(ol)//2+1] # the wall round the arch
    for sx in (-1, 1): q = np.concatenate([half*[1, 1], [[0, 15], [-6.2, 15], [-6.2, 0]]]) if sx < 0 else np.concatenate([half*[-1, 1], [[0, 15], [6.2, 15], [6.2, 0]]])[::-1]; a_ = .5*np.sum(q[:, 0]*np.roll(q[:, 1], -1)-np.roll(q[:, 0], -1)*q[:, 1]); q = q if a_ > 0 else q[::-1]; r.solidpoly(P_.at(0, 0, .86), np.array(earcut([tuple(p) for p in q])), [], 0, 'poly', STN, dens=.9)
    Gd = P_.at(0, .1, ZW+.5); glasslancet(r, P_.at(0, 7.0, ZW+.42), 8.4, 4.4, .05, 1.0, 12, False, 1.7, sc=1.55); emblem(r, P_.at(0, 9.0, ZW+.46), 1.25, .1, 'steel', 'e6e8ec', dens=1.6); r.block(P_.at(0, 6.95, ZW+.6), 8.6, .5, .5, 'poly', '66676f', skip='k'); r.block(P_.at(0, 6.95, ZW+.87), 8.4, .08, .08, 'steel', SIL)
    for sx in (-1, 1):
        G = Gd.at(sx*2.05, 3.35, 0); r.flat(G, 4.0, 6.7, 'wood', '4a362a', tex='ph:Planks023A:4:1.5708:.5', dens=1.4)
        for y in (-2.6, 0, 2.6): r.block(G.at(0, y, .05), 3.8, .32, .1, 'steel', '2f3036', skip='k'); [r.lathe(G.at(-1.5+i*.75, y, .1), [(0, .07), (.08, .05), (.1, 0)], 'steel', SIL, n=7) for i in range(5)]
        r.lathe(G.at(-sx*1.35, .3, .06), [(.26, 0), (.33, .05), (.33, .12), (.26, .16), (.19, .12), (.19, .05), (.26, 0)], 'steel', SIL, n=18); lantern(r, O.at(sx*6.9, 9.6, .5), '2a2b30', s=1.25); r.bulb(O([sx*6.9, 8.6, 2.6]), 'ffcf98', 13, 1.3, night=True)
    r.block(Gd.at(0, 3.35, .06), .14, 6.7, .12, 'steel', '26272b', skip='k'); r.panel(Frame(P_([0, 10.6, .2]), RX(pi/2)), 5, 1.6, 'ffdcae', 6, show=False); r.bulb(P_([0, 7.5, 1.2]), 'ffcf98', 14, 1.1, night=True)
    # the name in old letters across the head of the portal
    r.block(O.at(0, 13.35, .95), 17.6, 2.3, .5, 'steel', '17181b', skip='k'); r.ring(O.at(0, 13.35, 1.2), 17.4, 2.1, .01, [(.05, 0), (.05, .07), (-.05, .07), (-.05, 0)], 'steel', SIL, q=1, crease=20); wd = r.letters(O.at(0, 12.78, 1.32), 'Graven', 'UnifrakturCook', 1.95, .22, 'steel', 'e6e8ec', side=('steel', '8b8e96'), track=.1, dens=2.2); r.panel(Frame(O([0, 13.4, 1.28]), RY(pi)), wd, .9, 'ffe6c8', 5, show=False)
    for sx in (-1, 1): emblem(r, O.at(sx*7.4, 13.4, 1.2), .78, .12, 'steel', 'e6e8ec', dens=2); r.spot(O([sx*5, 14.6, 4.6]), O([sx*3, 13.2, 1.3]), 'ffe6c8', 22, 50, .8)
    r.mark('door', O([0, 5, ZW+1.4])); r.mark('out', O([0, 3.4, 5.5])); r.solid(O.at(0, 7.5, -.75), 112, 15, 1.7)
    for x0, x1 in ((-56, -5.9), (5.9, 56)): r.solid(O.at((x0+x1)/2, 7, -.1), x1-x0, 14, 2.8)
    finish(r, 'front_relic', [((0, 7, 42), (0, 7, 0), 62), ((-9, 6, 17), (-13, 6.4, 0), 66), ((4, 5.6, 15), (0, 6.6, 0), 68), ((22, 6, 20), (40, 7, 0), 66)])
# =================================================================================================================== VORSAINE
from wskin import ref
def watch(r, F, nm, h, tilt=-.35, tri=6000, dens=2.0):
    r.lathe(UPZ(F), [(0, 0), (h*.55, 0), (h*.55, h*.12), (h*.40, h*.20), (0, h*.2)], 'poly', 'ece4d4', n=22, dens=1.2); r.box(F.at(0, h*.52, -.12*h, RX(tilt)), h*.62, h*.78, h*.34, h*.15, 'poly', 'ddd2be', q=3, dens=1.2); r.thing(ref(nm, h), F.at(0, h*.16, h*.16, RX(tilt)), tri, dens=dens, crease=35)
def time():
    r = Room('front_time', eye=(0, 6, 30)); r.sky = (1.12, 1.12, 1.12); BRS, WAL, CRM = 'c2a26a', '6a4a35', 'dccfb8'; tv = 'ph:Travertine009:9:0:.5'; wv = 'ph:Wood066:6:1.5708:.1'; mar = 'ph:Marble006:5:0:.5'
    for sx in (-1, 1): r.flat(O.at(sx*39.2, 7.6, -.9), 33.6, 15.2, 'poly', CRM, tex=tv, dens=.8); r.flat(Frame((sx*56, 7.6, -1.2), RY(sx*pi/2)), .9, 15.2, 'poly', CRM, dens=.5)
    [r.block(O.at(sx*30.8, .5, -.3), 50.4, 1.0, 1.6, 'poly', '2b2725', tex=mar, skip='kb') for sx in (-1, 1)]; r.block(O.at(0, 14.7, -.05), 112, .6, 2.3, 'poly', 'e6dac4', skip='k', dens=.7); r.block(O.at(0, 14.3, -.2), 112, .2, 1.8, 'steel', BRS, skip='kt', dens=.6)
    for i in range(76): x = -55.4+i*1.477; r.block(O.at(x, 14.12, .3), .62, .22, .8, 'poly', 'e6dac4', skip='kt', dens=.5) if abs(x) > 23.5 else None
    # fluted pilasters
    def pil(x, w=2.0, h0=1.0, h1=13.6, z=.2):
        r.block(O.at(x, (h0+h1)/2, z-.9), w, h1-h0, 1.4, 'poly', CRM, tex=tv, skip='ktb'); n = 5; a = np.linspace(pi, 0, 6)
        for i in range(n): u = x-w/2+(i+.5)*w/n; R0 = w/n*.40; r.add(np.array([O(np.stack([u+R0*np.cos(a), np.full(6, y), z-.2+R0*.8*np.sin(a)], 1)) for y in (h0+1.4, h1-1.3)]), 'poly', CRM, dens=.8, crease=70, out=O([u, 5, 60]))
        r.block(O.at(x, h0+.6, z-.75), w+.4, 1.2, 1.7, 'poly', 'e6dac4', skip='kb'); r.block(O.at(x, h1-.55, z-.75), w+.4, 1.1, 1.7, 'poly', 'e6dac4', skip='kt'); r.block(O.at(x, h1-1.14, z-.73), w+.5, .12, 1.8, 'steel', BRS, skip='k', dens=.7); r.block(O.at(x, h0+1.22, z-.73), w+.5, .1, 1.8, 'steel', BRS, skip='k', dens=.7)
    for x in (-54.8, -44.4, -33.9, -23.4, 23.4, 33.9, 44.4, 54.8): pil(x)
    for sx in (-1, 1): pil(sx*6.4, 1.8, h1=11.75, z=.75)
    # vitrines of the wings: one watch in each
    for k, x in enumerate((-49.6, -39.15, -28.65, 28.65, 39.15, 49.6)):
        r.block(O.at(x, 6.5, -.6), 6.4, 7.6, .7, 'poly', 'e6dac4', skip='k'); G = O.at(x, 6.5, -.24); r.flat(G.at(0, 0, .01), 5.0, 6.2, 'poly', '3a2a20', tex='ph:Leather026:2:0:0', dens=1.1); r.ring(G, 5.2, 6.4, .02, [(.1, 0), (.1, .5), (-.14, .5), (-.14, .02)], 'steel', BRS, q=1, crease=20); r.block(G.at(0, -2.75, .3), 4.9, .9, .6, 'poly', '2b2725', tex=mar, skip='kb'); watch(r, G.at(0, -2.3, .28), ('marine_royal', 'marine_black', 'vertige', 'gmt_night', 'gmt_gold', 'marine_gold')[k], 2.7, tilt=-.12, dens=1.7, tri=3200); r.panel(Frame(G([0, 3.0, .4]), RX(pi/2) @ RX(.15)), 4.6, .12, 'ffe9cc', 34); r.spot(G([0, 2.9, .55]), G([0, -.8, .2]), 'fff1dc', 46, 34, .7); r.bulb(G([0, 1.5, 1.6]), 'ffe6c4', 9, .9, night=True)
        r.letters(O.at(x, 11.3, -.85), ('ХРОНОГРАФЫ', 'ДАЙВЕРСКИЕ', 'КЛАССИКА', 'GMT', 'СЕРВИС', 'ВЫКУП')[k], 'Jost:SemiBold', .5, .06, 'steel', '9a7a42', track=.16, dens=1.8)
    # great windows: green velvet, watches on stairs of marble
    for s, c in ((0, -14.85), (1, 14.85)):
        F = shopwindow(r, c, 14.8, 1.8, 11.2, '1f3a33', WAL, '2b2725', BRS, btex=None, p=34, fr=.26, top='d8ccb6'); r.block(F.at(0, .95, .75), 14.8, 1.7, 1.2, 'poly', '2b2725', tex=mar, skip='kblr'); r.block(F.at(0, 1.78, .85), 15.0, .14, 1.5, 'steel', BRS, skip='k')
        x = np.linspace(-7.3, 7.3, 300); zz = ZW+.3+.13*np.sin(x*6.2)+.04*np.sin(x*15); r.add(np.array([F(np.stack([x, np.full(300, y), zz], 1)) for y in (1.8, 6.5, 11.2)]), 'poly', '1f4a3f', tex='ph:Fabric066:2:0:0', dens=.9, crease=70, out=F([0, 6, 60]))
        for i, (dx, h, nm, H_) in enumerate(((-4.6, 1.5, 'bastion' if s else 'marine_royal', 2.5), (0, 2.9, 'bastion_ice' if s else 'regatta', 3.2), (4.6, 1.5, 'spectrum' if s else 'vivant', 2.5))): r.lathe(UPZ(F.at(dx, 1.8, .1)), [(1.55, 0), (1.55, h-.12), (1.45, h), (0, h)], 'poly', 'd9cdb8', n=34, tex='ph:Marble014:5:0:.6'); r.lathe(UPZ(F.at(dx, 1.8+h-.3, .1)), [(1.56, 0), (1.6, .02), (1.6, .1), (1.56, .12)], 'steel', BRS, n=34); watch(r, F.at(dx, 1.8+h, .1), nm, H_, tilt=-.15, dens=2.2, tri=4800); r.spot(F([dx, 10.9, .7]), F([dx, 2.4+h, .1]), 'fff1dc', 120, 24, .6)
        r.block(F.at(0, 9.9, 1.2), 14.6, .14, .16, 'steel', BRS, skip='lr') if False else None
        # awning of dark green cloth with a brass bar
        A_ = np.linspace(0, 1, 6); r.add(np.array([[[c+u*7.6, 12.15-1.5*t+.0, 1.0+3.0*t] for u in np.linspace(-1, 1, 25)] for t in A_]), 'poly', '1f4438', tex='ph:Fabric066:2:0:0', dens=.9, out=np.array([c, 60., 20.])); q = np.linspace(-1, 1, 61); r.add(np.array([[[c+u*7.6, y-.16*abs(math.sin(u*7.6*pi/1.52))*(y < 10.4), 4.02] for u in q] for y in (10.65, 10.05)]), 'poly', '1f4438', dens=1.0, out=np.array([c, 10., 60.])); r.add(np.array([[[c+u*7.6, y, 3.99] for u in q[::10]] for y in (10.65, 10.05)]), 'poly', '16302a', dens=.6, out=np.array([c, 10., -60.])); r.add(np.array([[[c+u*7.6, 12.1-1.5*t, 1.0+3.0*t] for u in np.linspace(-1, 1, 5)] for t in A_]), 'poly', '16302a', dens=.5, out=np.array([c, -60., -5.])); r.tube(np.array([[c-7.7, 10.65, 4.0], [c+7.7, 10.65, 4.0]]), .07, 'steel', BRS, n=7); r.letters(O.at(c, 10.2, 4.03), 'CORONEX', 'Marcellus', .36, .02, 'steel', 'e6cf9c', track=.3, dens=2.2)
        for sx in (-1, 1): r.tube(np.array([[c+sx*7.6, 10.0, 1.1], [c+sx*7.6, 10.65, 4.0]]), .045, 'steel', BRS, n=6, dens=.6)
    r.flat(O.at(0, 13.0, -.2), 47, 3.0, 'poly', CRM, tex=tv, dens=.8)
    # portal: brass doors, a great dial over them
    P_ = O.at(0, 0, 0); w = 11.0; r.flat(UP(P_.at(0, .14, 0)), w, 3.2, 'poly', 'e6dcc8', tex='ph:Marble014:6:0:.6', dens=1.1); r.block(P_.at(0, .07, 1.7), w, .14, .3, 'steel', BRS, skip='kb'); r.flat(DN(P_.at(0, 11.4, 0)), w, 3.2, 'poly', 'd8ccb6'); r.flat(P_.at(0, 5.7, ZW+.2), w, 11.4, 'wood', WAL, tex=wv, dens=1.0)
    for sx in (-1, 1): r.flat(Frame(P_([sx*w/2, 5.7, 0]), RY(-sx*pi/2)), 3.2, 11.4, 'poly', CRM, tex=tv)
    doors(r, P_.at(0, .05, ZW), 7.0, 7.3, seen(OUT+'time_all.png', (300, 180, 660, 560)), 'steel', BRS, 'e0c48c'); D_ = P_.at(0, 9.35, ZW+.25); r.lathe(D_, [(1.75, 0), (1.75, .35), (1.55, .45), (1.45, .3), (0, .3)], 'steel', BRS, n=48); r.lathe(D_.at(0, 0, .31), [(1.45, 0), (0, 0)], 'poly', 'f4eddc', n=48, out=D_([0, 0, 60])); r.P[-1]['em'] = np.array([.35, .32, .26])
    for k in range(12): a = k*pi/6; r.block(D_.at(1.18*math.sin(a), 1.18*math.cos(a), .33, RZ(-a)), .09 if k % 3 else .15, .3, .04, 'steel', '2b2521', skip='k')
    for a, L_, w_ in ((-.95, .72, .12), (1.05, 1.08, .085)): r.block(Frame(D_([L_*.42*math.sin(-a), L_*.42*math.cos(a), .36]), RZ(a)), w_, L_, .03, 'steel', '2b2521', skip='k')
    r.bulb(P_([0, 8.6, 1.0]), 'ffe6c4', 15, 1.2, night=True); r.panel(Frame(P_([0, 11.2, .3]), RX(pi/2)), 8, 1.8, 'ffe6c4', 5)
    wd = r.letters(O.at(0, 12.45, .55), 'CORONEX', 'Marcellus', 1.35, .2, 'steel', 'd8b36c', side=('steel', '8a6d3c'), track=.28, dens=2.0); r.block(O.at(0, 13.05, .2), 15.4, 2.5, .6, 'poly', '1f3a33', tex='ph:Metal046B:6:0:.1', skip='k'); r.ring(O.at(0, 13.05, .5), 15.1, 2.2, .01, [(.05, 0), (.05, .07), (-.05, .07), (-.05, 0)], 'steel', BRS, q=1, crease=20); r.panel(Frame(O([0, 13.1, .53]), RY(pi)), wd, .8, 'ffd9a0', 2.5, show=False)
    for sx in (-1, 1): r.spot(O([sx*4, 14.6, 4.4]), O([sx*2.6, 13, .6]), 'ffe6c8', 26, 50, .8); lantern(r, O.at(sx*6.4, 8.2, .85), 'b0905a', s=1.15); r.bulb(O([sx*6.4, 7.4, 2.8]), 'ffe0b4', 13, 1.2, night=True)
    # a clock on a post by the kerb of the door
    r.mark('door', O([0, 5, ZW+1.4])); r.mark('out', O([0, 3.4, 5.5])); r.solid(O.at(0, 7.5, -.75), 112, 15, 1.7)
    for x0, x1 in ((-56, -5.5), (5.5, 56)): r.solid(O.at((x0+x1)/2, 7, -.1), x1-x0, 14, 2.8)
    finish(r, 'front_time', [((0, 7, 42), (0, 7, 0), 62), ((-9, 6, 17), (-13, 6.4, 0), 66), ((4, 5.6, 15), (0, 6.6, 0), 68), ((22, 6, 20), (40, 7, 0), 66)])
# =================================================================================================================== ORVELLE
def palisade():
    stock('palisade', 'look_1_1', 'look_1_9', 'look_1_3', 'look_1_6', 'look_1_10', 'look_1_5', 'look_1_8', 'look_1_2', 'look_1_11', 'look_1_4', 'look_1_7')
    r = Room('front_palisade', eye=(0, 6, 26)); r.sky = (1.12, 1.12, 1.12); BLK, OAK, COR, WHT, SAG = '24262a', 'c39a6b', 'e0603f', 'e9e4da', '8fae9b'; ter = 'ph:Terrazzo018:5:0:1'; oak = 'ph:Wood051:5:0:.2'; W = 25.; PAL = ['e0603f', '2f4a6b', 'd8b04a', '8fae9b', '24262a', 'ece8e1', '7a3f5c', '5b6f86', 'b6563c', '3b5a48']
    for x, w in ((-11.9, 1.2), (-3.55, .9), (3.55, .9), (11.9, 1.2)): r.box(O.at(x, 5.6, -.05), w, 11.2, 3.1, .22, 'poly', 'ffffff', tex=ter, q=3, skip='bk', dens=1.0)
    r.block(O.at(0, 12.75, -.05), W+.2, 3.1, 3.1, 'poly', COR, tex='ph:Plaster001:9:0:0', skip='bk', dens=1.2); r.flat(DN(O.at(0, 11.2, -.05)), W, 3.1, 'poly', 'cfcac0'); r.block(O.at(0, 14.4, 0), W+.5, .22, 3.4, 'steel', BLK, skip='k'); r.block(O.at(0, 11.15, .05), W+.3, .16, 3.3, 'steel', 'f4ead9', skip='k')
    # the name: letters of milky light
    wd = r.letters(O.at(0, 12.15, 1.56), 'PALISADE', 'Jost:Bold', 1.32, .22, 'poly', 'fff4e2', side=('poly', 'f4d9c0'), track=.34, dens=2.0); r.P[-1]['em'] = np.array([.16, .13, .1]); r.panel(Frame(O([0, 12.9, 1.52]), RY(pi)), wd, .9, 'ffe6c8', 2.5, show=False)
    for sx, t_ in ((-1, 'ОДЕЖДА'), (1, 'КРОССОВКИ')): r.letters(O.at(sx*9.75, 12.6, 1.54), t_, 'Jost:Bold', .43, .05, 'poly', 'fff4e2', track=.1, dens=2.2)
    for s, c in ((0, -7.65), (1, 7.65)):
        w = 7.0; F = shopwindow(r, c, w, 1.4, 11.0, SAG if s == 0 else 'd9b48a', WHT, OAK, BLK, ftex=oak, p=32, fr=.18, top='e9e6e0', btex='ph:Plaster001:9:0:0'); r.box(F.at(0, .7, .8), w+.3, 1.4, 1.2, .1, 'poly', 'ffffff', tex=ter, q=2, skip='kb'); r.block(F.at(0, 1.38, .85), w, .1, 1.2, 'steel', BLK, skip='klr')
        a = np.linspace(pi, 0, 21); R0 = 2.7; o = np.concatenate([[[-R0, 0]], np.stack([R0*np.cos(a), 5.4+R0*np.sin(a)], 1), [[R0, 0]]])[::-1]; r.solidpoly(F.at(0, 1.42, ZW+.1), np.array(earcut([tuple(p) for p in o])), [o], .12, 'poly', COR if s == 0 else '2f4a6b', dens=.9)
        for dx, kind, col, tx in ((-1.75, 'hoodie', COR if s else '2f4a6b', None), (1.75, 'jacket' if s else 'coat', '3b5a48' if s else 'd8b04a', None)):
            B = F.at(dx, 1.42, -.2); bust(r, B, 'ece4d6', stand=BLK); hung(r, big(B.at(0, 5.70, .04), 1.66, 1.15, 2.75), (('look_1_8', 'look_1_10'), ('look_1_9', 'look_1_11'))[s][dx > 0], seed=3+s+int(dx), dens=2.4)
        K = F.at(0, 1.42, .45); r.box(K.at(0, .45, 0), 1.5, .9, .9, .08, 'poly', 'ffffff', tex=ter, skip='b'); sneaker(r, K.at(0, .91, .0, RY(.35)), 1.35, 'f1efe9' if s else COR, SAG if s else 'f1efe9'); 
        for i in (-1, 1): sneaker(r, F.at(i*2.7, 1.44, .7, RY(.3*i)), 1.3, PAL[(i+4+s*3) % 10], 'f1efe9', side=i)
        r.thing(skin('bag1', height=1.4), F.at(3.0*(1 if s else -1), 1.44, -.6, RY(.3)), 1600, dens=1.5, tint=lambda c, s=s: hexc(COR if s == 0 else 'd8b04a')*(.35+c*1.0))
        for dx in (-1.8, 1.8): r.spot(F([dx, 10.6, .8]), F([dx, 5.2, -.2]), 'fff0dc', 95, 32, .7)
        # striped awning
        n = 13; q = np.linspace(-1, 1, n+1)
        for i in range(n): u0, u1 = c+q[i]*(w/2+.25), c+q[i+1]*(w/2+.25); col = COR if i % 2 == 0 else 'f4ead9'; A_ = np.linspace(0, 1, 4); r.add(np.array([[[u, 11.0-1.25*t+.0, 1.45+2.5*t] for u in (u0, u1)] for t in A_]), 'poly', col, dens=.9, out=np.array([c, 60., 20.])); r.add(np.array([[[u, 10.93-1.25*t, 1.45+2.5*t] for u in (u0, u1)] for t in A_]), 'poly', np.array(hexc(col))*.8, dens=.5, out=np.array([c, -60., -5.])); b = np.linspace(0, pi, 7); r.add(np.array([[[u0+(u1-u0)*(1-math.cos(v))/2, y0_, 3.97] for v in b] for y0_ in (9.75,)]+[[[u0+(u1-u0)*(1-math.cos(v))/2, 9.55-.28*math.sin(v), 3.98] for v in b]]), 'poly', col, dens=.9, out=np.array([c, 10., 60.])); r.add(np.array([[[u0+(u1-u0)*(1-math.cos(v))/2, 9.75, 3.95] for v in b], [[u0+(u1-u0)*(1-math.cos(v))/2, 9.55-.28*math.sin(v), 3.95] for v in b]]), 'poly', col, dens=.5, out=np.array([c, 10., -60.]))
        for sx in (-1, 1): r.tube(np.array([[c+sx*(w/2+.2), 9.3, 1.5], [c+sx*(w/2+.2), 9.72, 3.95]]), .04, 'steel', BLK, n=6, dens=.6)
    P_ = O.at(0, 0, 0); w = 6.2; r.flat(UP(P_.at(0, .12, 0)), w, 3.2, 'poly', 'ffffff', tex=ter, dens=1.2); r.block(P_.at(0, .06, 1.65), w, .12, .2, 'steel', BLK, skip='kb'); r.flat(P_.at(0, 5.6, ZW+.2), w, 11.2, 'wood', OAK, tex='ph:Wood051:5:1.5708:.2', dens=1.0)
    doors(r, P_.at(0, .05, ZW), 5.4, 8.2, seen(OUT+'palisade_all.png', (330, 190, 640, 560)), 'steel', BLK, 'd9d5cc', kick=False); r.block(P_.at(0, 9.75, ZW+.35), 5.0, 1.7, .3, 'poly', COR, skip='k'); r.letters(P_.at(0, 9.45, ZW+.52), 'OPEN', 'Jost:Bold', .75, .06, 'poly', 'fff4e2', track=.2, dens=2.2)
    r.panel(Frame(P_([0, 11.1, .2]), RX(pi/2)), 4.4, 1.2, 'fff0dc', 6); r.bulb(P_([0, 8.4, 1.0]), 'ffe6c4', 14, 1.2, night=True)
    for sx in (-1, 1): r.bulb(O([sx*7.5, 12.8, 4.2]), 'ffe0c0', 11, 1.1, night=True); r.spot(O([sx*4, 14.4, 4.8]), O([sx*3, 12.8, 1.6]), 'ffe6c8', 24, 52, .8)
    r.mark('door', O([0, 5, ZW+1.4])); r.mark('out', O([0, 3.4, 5.5])); r.solid(O.at(0, 7, ZW+.2), 6.2, 14, .5); r.solid(O.at(0, 12.75, -.05), W, 3.1, 3.1)
    for sx in (-1, 1): r.solid(O.at(sx*7.8, 7, -.1), 9.4, 14, 3.0)
    finish(r, 'front_palisade', [((0, 6, 24), (0, 7, 0), 62), ((-7, 5.6, 11), (-7.4, 5.8, 0), 70), ((7, 5.6, 11), (7.4, 5.8, 0), 70), ((3, 5.5, 11), (0, 5.8, 0), 70)], dens=24, pages=3)
# =================================================================================================================== AURORA
def aurora():
    r = Room('front_aurora', eye=(0, 6, 26)); r.sky = (1.12, 1.12, 1.12); BR, BLK = 'c9a052', '17181c'; mar = 'ph:Marble006:6:0:.5'; W = 19.
    for sx in (-1, 1):
        r.box(O.at(sx*6.6, 6.6, -.5), 6., 13.2, 2.2, .12, 'poly', '22252b', tex=mar, skip='bk', dens=1.1); [r.block(O.at(sx*6.6+x, 6.6, .63), .1, 12.4, .1, 'steel', BR, skip='ktb', dens=.7) for x in (-2.5, 2.5)]
        a = np.linspace(pi, 0, 15); g_ = O.at(sx*6.6, 0, .62) # a tall niche with a fan of brass
        for k, t in enumerate(np.linspace(.25, pi-.25, 9)): r.tube(g_(np.array([[0, 4.2, .05], [2.1*math.cos(t), 4.2+4.6*math.sin(t)**.7+1.2, .05]])), .06, 'steel', BR, n=6, round=False, dens=.8)
        r.lathe(g_.at(0, 4.2, 0), [(0, .16), (.55, .14), (.6, 0)], 'steel', BR, n=22); r.box(O.at(sx*6.6, 1., 1.9), 2.4, 2., 2.4, .1, 'poly', '1d1f24', tex=mar, skip='b'); r.solid(O.at(sx*6.6, 2, 1.9), 2.4, 4, 2.4)
        g = np.random.default_rng(4+sx)
        for ring in range(9): # clipped box in the pot
            y = 2.+ring*.42; rad = 1.25*(1-ring/9.5)+.1; th = np.linspace(0, 2*pi, 21); q = [O(np.stack([sx*6.6+np.cos(th)*rr*(1+.06*np.sin(7*th+ring)), np.full(21, yy), 1.9+np.sin(th)*rr*(1+.06*np.sin(7*th+ring))], 1)) for rr, yy in ((rad*.9, y), (rad, y+.18), (rad*.82, y+.42))]; r.add(np.array(q), 'poly', '2f4f2a', out=O([sx*6.6, y+30, 1.9]), tex='ph:Carpet012:1.4:0:.0', dens=1.1, crease=70)
        r.lathe(UPZ(O.at(sx*3.35, 8.2, .75)), [(.0, 0), (.3, .1), (.34, .5), (.34, 1.7), (.2, 2.), (0, 2.1)], 'poly', 'fff0d2', n=14, dens=1.1); r.P[-1]['em'] = np.array([.75, .56, .34]); r.block(O.at(sx*3.35, 9.2, .5), .3, 2.6, .3, 'steel', BR, skip='k'); r.bulb(O([sx*3.35, 9.2, 1.8]), 'ffd9a0', 14, 1.1, night=True)
    r.block(O.at(0, 13.6, -.3), W+.6, 1., 2.6, 'steel', BLK, skip='k'); r.block(O.at(0, 13.05, .95), W+.6, .16, .16, 'steel', BR, skip='k')
    # the canopy with bulbs, the name on its edge
    r.box(O.at(0, 11.4, 2.7), 9.4, 1.5, 6.4, .16, 'steel', BLK, skip='k', dens=1.); r.block(O.at(0, 10.72, 2.7), 9.5, .14, 6.5, 'steel', BR, skip='k'); r.block(O.at(0, 12.12, 2.7), 9.5, .1, 6.5, 'steel', BR, skip='k')
    wd = r.letters(O.at(0, 11.02, 5.92), 'AURORA', 'Cinzel', .86, .1, 'steel', 'e6c37a', track=.32, dens=2.4); r.P[-1]['em'] = np.array([.22, .17, .09])
    for sx in (-1, 1): r.letters(Frame(O([sx*4.72, 11.06, 2.8]), RY(sx*pi/2)), 'AURORA', 'Cinzel', .7, .08, 'steel', 'e6c37a', track=.26, dens=2.2)
    for x in np.arange(-4, 4.1, 1.):
        for z in np.arange(.4, 5.7, 1.05): r.lathe(Frame(O([x, 10.6, z]), RX(pi/2)), [(0, .0), (.13, .03), (.15, .14), (0, .28)], 'poly', 'fff0d0', n=8, dens=.8); r.P[-1]['em'] = np.array([.95, .74, .46])
    r.panel(Frame(O([0, 10.5, 2.8]), RX(pi/2)), 8.4, 5.4, 'ffdba4', 2.2, show=False); r.bulb(O([0, 9.4, 3.2]), 'ffd49a', 20, 1.6, night=True)
    for sx in (-1, 1): r.tube(np.array([O([sx*4.3, 12.1, 5.4]), O([sx*4.3, 16.2, .1])]), .07, 'steel', BR, n=7, round=False, dens=.6); r.lathe(UPZ(O.at(sx*4.2, 0, 5.3)), [(.42, 0), (.42, .1), (.14, .2)], 'steel', BR, n=14); r.lathe(UPZ(O.at(sx*4.2, .2, 5.3)), [(.13, 0), (.13, 3.)], 'steel', BR, n=12); r.lathe(UPZ(O.at(sx*4.2, 3.2, 5.3)), [(.13, 0), (.22, .1), (.16, .24), (0, .3)], 'steel', BR, n=12)
    # carpet, two leaves of glass and brass, the glow of the bar behind them
    r.flat(UP(O.at(0, .06, 3.6)), 6., 10.4, 'poly', '6b1626', tex='ph:Carpet012:2:0:.0', dens=1.4); [r.flat(UP(O.at(sx*2.85, .07, 3.6)), .14, 10.4, 'steel', BR) for sx in (-1, 1)]; r.flat(O.at(0, 5.3, ZW+.25), 7.4, 10.6, 'poly', '14151a', dens=1.); w = 6.4
    doors(r, O.at(0, .05, ZW+.1), 6.2, 9.4, seen(OUT+'aurora.png', (1100, 100, 1560, 560)), 'steel', BR, BR, bars=2)
    r.mark('door', O([0, 5, ZW+1.8])); r.mark('out', O([0, 3.4, 9.])); r.solid(O.at(0, 7, ZW+.2), 7.4, 14, .5); [r.solid(O.at(sx*6.6, 6.6, -.4), 6., 13.2, 2.4) for sx in (-1, 1)]; r.solid(O.at(0, 11.4, 2.7), 9.4, 1.5, 6.4)
    finish(r, 'front_aurora', [((0, 6, 26), (0, 7, 0), 62), ((-9, 5.6, 15), (0, 6.4, 0), 66), ((5, 5.5, 13), (0, 7, 0), 66), ((0, 5, 9), (0, 7.6, 0), 80)], dens=24, pages=3)
if __name__ == "__main__": globals()[sys.argv[1]]()
