"""BRICK & BEAM: a workshop floor turned into a home. 64 x 40 x 15, glass to -z"""
from duplex import *
quick = '--quick' in sys.argv; BR = 'ph:Bricks076A:7:0:.75'; STL = '1c1d20'
def ibeam(r, a, b, h=1.1, w=.8, col=STL):
    a, b = np.asarray(a, float), np.asarray(b, float); L = np.linalg.norm(b-a); F = look((a+b)/2, unit(b-a)); r.block(F.at(0, h/2, 0), w, .12, L, 'steel', col, dens=.45); r.block(F.at(0, -h/2, 0), w, .12, L, 'steel', col, dens=.45); r.block(F, .12, h, L, 'steel', col, skip='tb', dens=.45)
def neonline(r, F, P, col, w=.09, p=5.):
    P = np.asarray(P, float); q = F(np.c_[P, np.zeros(len(P))]); r.tube(q, w/2, 'poly', col, n=6, round=False, dens=.8); r.P[-1]['em'] = lin(hexc(col))*7+.25; c = q.mean(0); r.globe(c+F.R[:, 2]*.5, col, p, .5)
def pool(r, F): # the billiard table
    r.box(F.at(0, 2.45, 0), 9.6, .5, 5.4, .1, 'wood', '3a2114', tex=CED if False else 'ph:Wood067:6:0:.3', dens=1.1); r.block(F.at(0, 2.05, 0), 9., .7, 4.8, 'wood', '2c190f', tex='ph:Wood067:6:0:.3', skip='tb'); r.flat(UP(F.at(0, 2.72, 0)), 8.4, 4.2, 'poly', '1f6a4a', tex='ph:Fabric066:1.5:0:0', dens=1.2)
    for s in (-1, 1): r.box(F.at(0, 2.86, s*2.26), 8.7, .24, .3, .08, 'poly', '1a5a3f', dens=.9); r.box(F.at(s*4.36, 2.86, 0), .3, .24, 4.3, .08, 'poly', '1a5a3f', dens=.9)
    for x in (-4.3, 0, 4.3):
        for s in (-1, 1): r.lathe(UPZ(F.at(x*.985, 2.8, s*2.24)), [(0, .19), (.27, .19)], 'poly', '060606', n=14)
    for sx in (-1, 1):
        for sz in (-1, 1): r.lathe(UPZ(F.at(sx*3.8, 0, sz*1.9)), [(.3, 0), (.36, .2), (.24, .5), (.34, 1.2), (.3, 1.8)], 'wood', '2c190f', n=14)
    C = ['d9a821', '1f3f8f', 'a5201f', '4a2a6a', 'c8581f', '1c6a3a', '6a1a1c', '141414', 'd9a821', '1f3f8f', 'a5201f', '4a2a6a', 'c8581f', '1c6a3a', '6a1a1c']; k = 0
    for i in range(5):
        for j in range(i+1): r.lathe(UPZ(F.at(1.6+i*.24, 2.74, (j-i/2)*.28)), [(.13*math.sin(t), .13-.13*math.cos(t)) for t in np.linspace(0, pi, 7)], 'poly', C[k], n=10, dens=1.4); k += 1
    r.lathe(UPZ(F.at(-2.3, 2.74, .1)), [(.13*math.sin(t), .13-.13*math.cos(t)) for t in np.linspace(0, pi, 7)], 'poly', 'f6f2e8', n=10, dens=1.4); r.tube(F(np.array([[-5.9, 3.1, .5], [-2.6, 2.95, .14]])), .035, 'wood', 'c9a068', n=6, round=False); r.solid(F.at(0, 1.5, 0), 9.6, 3, 5.4)
def shade(r, x, z, y, H, rad=1.1, col='1a4a3a', p=120, an=52):
    r.tube(np.array([[x, H, z], [x, y+rad*.7, z]]), .03, 'steel', '101010', n=5, round=False, dens=.3); prof = [(.12, rad*.72), (.2, rad*.6), (rad*.55, rad*.42), (rad*.95, 0)]; r.lathe(UPZ(Frame((x, y, z))), prof, 'steel', col, n=24, dens=.8); r.lathe(UPZ(Frame((x, y, z))), [(q[0]*.97, q[1]-.02) for q in prof[::-1]], 'steel', 'f1ead8', n=24, dens=.7); r.lathe(UPZ(Frame((x, y+.05, z))), [(0, 0), (.2, .1), (.2, .3), (0, .4)], 'poly', 'fff0d0', n=10); r.P[-1]['em'] = lin(hexc('ffe2b0'))*5; r.spot((x, y+.1, z), (x, 0, z), 'ffdfae', p, an, .8, .25)
def arcade(r, F, col, seed):
    q = np.random.default_rng(seed); prof = [(-1.4, 0), (-1.4, 6.8), (.7, 6.8), (1.0, 6.1), (.5, 5.7), (.15, 3.9), (1.2, 3.4), (1.2, 2.9), (.7, 2.6), (.7, 0)]
    for s in (-1, 1): g_ = Frame(F([s*1.15, 0, 0]), F.R @ RY(pi/2)); r.solidpoly(g_, np.array(earcut([(-a, b) for a, b in prof])), [], 0, 'poly', col, dens=1.); r.P[-1]['p'] if False else None
    def pn(a, b, mat, c, **k): (z0, y0), (z1, y1) = a, b; r.add(np.array([[F([-1.15, y0, z0]), F([1.15, y0, z0])], [F([-1.15, y1, z1]), F([1.15, y1, z1])]]), mat, c, out=F([0, 4, 30]), **k)
    pn((.7, 0), (.7, 2.6), 'poly', '141418'); pn((.7, 2.6), (1.2, 2.9), 'poly', '141418'); pn((1.2, 2.9), (1.2, 3.4), 'poly', '23232a'); pn((1.2, 3.4), (.15, 3.9), 'poly', '23232a'); pn((.15, 3.9), (.5, 5.7), 'poly', '0c0c10'); pn((1., 6.1), (.7, 6.8), 'poly', 'ffffff'); r.P[-1]['em'] = lin(hexc(col))*2.4+.1; pn((.5, 5.7), (1., 6.1), 'poly', '141418')
    im = np.zeros((120, 140, 3)); im[:] = hexc('0a1030'); [cv2.rectangle(im, (x, y), (x+7, y+6), tuple(float(v) for v in hexc(['ff4a5a', '4affb0', 'ffd24a', '5aa0ff'][(x//14+y//12) % 4])), -1) for y in range(16, 62, 12) for x in range(16, 120, 14)]; cv2.rectangle(im, (60, 104), (78, 110), (1, 1, 1), -1); cv2.line(im, (69, 98), (69, 80), (1, 1, .4), 2)
    r.add(np.array([[F([-.9, 4.15, .24]), F([.9, 4.15, .24])], [F([-.9, 5.45, .48]), F([.9, 5.45, .48])]]), 'poly', 'ffffff', out=F([0, 4, 30]), tex=image(im), dens=2.2); r.P[-1]['emt'] = 2.4; r.globe(F([0, 4.8, 1.4]), '7a9cff', 5, .4); r.solid(F.at(0, 3.4, -.1), 2.4, 6.8, 2.6)
    for x, c in ((-.5, 'e03a3a'), (.2, '3a8ae0'), (.6, 'e0c03a')): r.lathe(UPZ(F.at(x, 3.7, .75)), [(.1, 0), (.1, .1), (0, .12)], 'poly', c, n=8, dens=1.4)
def guitar(r, F, col):
    q = [(.62, -.9), (.78, -.45), (.6, 0), (.52, .3), (.62, .62), (.42, .9), (.12, .82), (0, .8)]; P = q+[(-x, y) for x, y in q[::-1][1:]]; P = [tuple(p) for p in np.array(P)[::-1]]; r.solidpoly(F, np.array(earcut(P)), [np.array(P)], .24, 'poly', col, dens=1.6); r.block(F.at(0, 2.0, .2), .2, 2.6, .12, 'wood', '5a3a22', dens=1.); r.block(F.at(0, 3.45, .2), .34, .5, .1, 'wood', '1a1a1a'); r.block(F.at(0, -.35, .27), .5, .12, .06, 'steel', 'c9ccd0'); r.block(F.at(0, .2, .27), .5, .14, .06, 'steel', '1a1a1a')
def build():
    W, D, H = 64., 40., 15.; r = Room('room_brick', eye=(0, 6, 0))
    r.flat(UP(O), W, D, 'poly', '9a958c', tex='ph:Concrete034:12:0:.3', dens=1.0); r.flat(DN(O.at(0, H, 0)), W, D, 'wood', '8a6a4a', tex='ph:Wood067:9:0:.35', dens=.6)
    for x in np.arange(-24, 25, 8.): ibeam(r, (x, H-.65, -D/2), (x, H-.65, D/2))
    ibeam(r, (-W/2, H-1.7, 0), (W/2, H-1.7, 0), 1.4, 1.); 
    for x in (-10.6, 11.6): r.lathe(UPZ(O.at(x, 0, 0)), [(.75, 0), (.75, .4), (.5, .5), (.5, H-3), (.8, H-2.5)], 'steel', STL, n=18, dens=.6); r.solid(O.at(x, H/2, 0), 1., H, 1.)
    for k, (F, L) in enumerate(((Frame((0, 0, D/2), RY(pi)), W), (Frame((-W/2, 0, 0), RY(pi/2)), D), (Frame((W/2, 0, 0), RY(-pi/2)), D))): r.flat(F.at(0, H/2, 0), L, H, 'poly', 'a5634a', tex=BR, dens=.95); r.block(F.at(0, .25, .06), L, .5, .12, 'steel', STL, skip='kb', dens=.5)
    r.tube(np.array([[-31, 13.2, 19], [31, 13.2, 19]]), .45, 'steel', '8d9298', n=14, dens=.5); [r.lathe(Frame((x, 13.2, 19), RY(pi/2)), [(.46, 0), (.54, .04), (.54, .3), (.46, .34)], 'steel', '6f747a', n=14, dens=.5) for x in np.arange(-26, 27, 6.5)]
    # ---- sofas round a trunk, the big screen on the left wall
    r.flat(UP(O.at(-20, .05, -7.6)), 18, 15, 'poly', '7a2f26', dens=.1) if False else rug(r, O.at(-20, 0, -7.6), 18, 14, '5a2420', '1f2a34', 'c9a86a')
    chesterfield(r, Frame((-13., 0, -7.6), RY(-pi/2)), 10, '6b3a20'); chesterfield(r, O.at(-20.4, 0, -14.4), 8, '6b3a20'); T = O.at(-20.8, 0, -7.4); r.box(T.at(0, .85, 0), 3.2, 1.5, 5., .06, 'wood', '6a4a30', tex='ph:Wood067:5:1.57:.4', dens=1.3); [r.block(T.at(0, .85, z), 3.26, 1.56, .22, 'steel', '2a2a2c', dens=.8) for z in (-1.9, 0, 1.9)]; r.solid(T.at(0, .8, 0), 3.2, 1.6, 5)
    for i, c in enumerate(('2f3f55', 'd9a441', 'efe6d6')): r.box(T.at(.3, 1.68+i*.1, -1.2, RY(.2*i)), 1.3, .09, .95, .02, 'poly', c)
    r.lathe(UPZ(T.at(-.4, 1.62, 1.1)), [(0, 0), (.22, 0), (.24, .5), (.2, .5), (.18, .06), (0, .06)], 'poly', 'e9e2d4', n=14, dens=1.4)
    TV = Frame((-W/2, 0, -7.6), RY(pi/2)); r.box(TV.at(0, 6., .22), 11., 6.2, .3, .04, 'steel', '0c0d0f'); im = np.zeros((360, 640, 3)); yy = np.linspace(0, 1, 360)[:, None]; im[:] = hexc('ff8a5a')*(1-yy[..., None])+hexc('3a2a6a')*yy[..., None]; cv2.circle(im, (320, 190), 70, (1, .85, .45), -1, cv2.LINE_AA)
    q = np.random.default_rng(6); x = 0
    while x < 640: w_ = int(q.uniform(18, 52)); h_ = int(q.uniform(40, 170)); cv2.rectangle(im, (x, 360-h_), (x+w_, 360), (.08, .06, .14), -1); [cv2.rectangle(im, (x+a, 360-b), (x+a+3, 357-b), (1, .8, .4), -1) for a in range(5, w_-5, 9) for b in range(12, h_-8, 13) if q.random() < .5]; x += w_+2
    r.flat(TV.at(0, 6., .39), 10.6, 5.8, 'poly', 'ffffff', tex=image(im), dens=1.7); r.P[-1]['emt'] = 1.8; r.panel(TV.at(0, 6, .6), 9, 5, 'ff9c7a', .8, show=False); r.box(TV.at(0, 1.1, 1.1), 13, 1.5, 2., .04, 'wood', '5a3f2a', tex='ph:Wood067:6:0:.4', dens=1.1); [r.block(TV.at(s*5.8, .2, 1.1), .1, .4, 1.6, 'steel', STL) for s in (-1, 1)]; r.solid(TV.at(0, 1, 1.1), 13, 2, 2)
    for s in (-1, 1): r.box(TV.at(s*7.9, 2.1, 1.1), 1.7, 4.2, 1.6, .06, 'poly', '17181b'); [r.lathe(TV.at(s*7.9, y, 1.92), [(0, .02), (rr*.4, .0), (rr, .1), (rr+.06, 0)], 'poly', '3a3c42', n=20, dens=1.2) for y, rr in ((1.2, .62), (2.7, .62), (3.7, .28))]; r.solid(TV.at(s*7.9, 2.1, 1.1), 1.7, 4.2, 1.6)
    # ---- pool table in the middle, green shades over it; bar shelf with bottles
    pool(r, O.at(1., 0, -9.4)); [shade(r, 1.+x, -9.4, 8.2, H, 1.15, '1a4a3a', 170, 48) for x in (-2.6, 2.6)]; r.mark('pool', (1., 3.4, -6.4), pi)
    CU = Frame((-W/2, 0, 7.4), RY(pi/2)); [guitar(r, CU.at(-2.6+i*2.4, 6.4, .1, RZ(.0)), c) for i, c in enumerate(('a5201f', 'e3b34a', '1f2a4a'))]; [r.spot(CU([-2.6+i*2.4, 13, 3]), CU([-2.6+i*2.4, 7, 0]), 'ffe2b8', 90, 18, .8) for i in range(3)]
    AM = CU.at(-.2, 0, 1.2); r.box(AM.at(0, 1.4, 0), 3.4, 2.8, 1.4, .08, 'poly', '1a1a1c', tex='ph:Leather026:2:0:.1'); r.flat(AM.at(0, 1.2, .72), 3.0, 1.9, 'poly', '6a5a40', tex='ph:Fabric066:.6:0:0', dens=1.2); r.block(AM.at(0, 2.45, .72), 3.0, .3, .04, 'steel', 'c9a052'); r.solid(AM.at(0, 1.4, 0), 3.4, 2.8, 1.4)
    # ---- two machines, a sign of light
    arcade(r, Frame((30.2, 0, -15.6), RY(-pi/2)), 'd9365a', 1); arcade(r, Frame((30.2, 0, -12.2), RY(-pi/2)), '2f8ad9', 2); NE = Frame((W/2-.2, 0, -5.), RY(-pi/2)); th = np.linspace(0, 2*pi, 40)
    zig = [(-.3, 1.6), (-1.0, .1), (-.1, .2), (-.6, -1.6), (1.0, .55), (.1, .45), (.7, 1.6), (-.3, 1.6)]; neonline(r, NE.at(0, 9.4, .2), np.array(zig)*1.25, 'ffd23a', .16, 24); neonline(r, NE.at(0, 9.4, .2), np.stack([np.cos(th)*2.7, np.sin(th)*2.7], 1), 'ff4a7a', .13, 26)
    # ---- bed on a low stage behind a steel screen, right
    S_ = O.at(24.4, 0, 9.4); r.block(S_.at(0, .3, 0), 15, .6, 20, 'wood', '6a4a30', tex='ph:Wood067:7:1.57:.35', skip='b', dens=.9); r.solid(S_.at(0, .3, 0), 15, .6, 20); bed(r, S_.at(1.4, .6, 1.6, RY(-pi/2)), 7, 7.8, head='3a3f46', cover='8a8f96', accent='7a2f26', hh=3.6); [night(r, S_.at(4.8, .6, 1.6+s*5.1, RY(-pi/2)), col='6a4a30') for s in (-1, 1)]
    for z in np.arange(-9.6, 9.7, 3.2): r.block(S_.at(-7.4, 5.9, z), .22, 10.6, .22, 'steel', STL, skip='tb', dens=.5)
    for y in (.8, 4.2, 7.6, 11.1): r.block(S_.at(-7.4, y, -3.2), .18, .2, 12.8, 'steel', STL, dens=.5)
    r.pane(S_.at(-7.4, 6, -3.2), .1, 10.2, 12.6, 'b8c8cc', .72); r.solid(S_.at(-7.4, 6, -3.2), .3, 11, 12.8)
    WR = Frame((W/2, .6, 9.4), RY(-pi/2)); frame(r, WR.at(0-1.6, 9.0, .1), 6.4, 4.2, None, col=STL, mat='steel', dens=1.1) if False else None
    im = np.ones((420, 640, 3))*hexc('ece4d4'); [cv2.line(im, (int(q.uniform(0, 640)), int(q.uniform(0, 420))), (int(q.uniform(0, 640)), int(q.uniform(0, 420))), tuple(float(v) for v in hexc(['d9365a', '1a1a1c', '2f8ad9', 'e3b34a'][i % 4])), int(q.uniform(4, 34)), cv2.LINE_AA) for i in range(15)]; frame(r, WR.at(-1.6, 9.2, .1), 7.4, 4.6, im, col=STL, mat='steel', d=.2, dens=1.1); r.spot(WR([-1.6, 13.6, 4]), WR([-1.6, 9, 0]), 'ffe6c4', 150, 28, .7)
    r.block(Frame((20.4, .6, D/2-1.1)).at(0, 5.6, 0), 7.4, .14, 1.6, 'wood', '6a4a30', tex='ph:Wood067:5:0:.4'); rail(r, O.at(20.4, .6, D/2-1.2, RY(pi)), 7.2, 5.4, [(('jacket', 'coat', 'shirt', 'hoodie')[i % 4], ['26262a', 'c9c4b8', '3a4a5a', '6e2f22', 'd8cdb8', '4a5a3a'][i % 6]) for i in range(12)], seed=3); r.mark('wardrobe', (20.4, 3.8, 16.6), 0.)
    # ---- kitchen: black steel, open shelves, an island of oak
    K = Frame((-19, 0, D/2), RY(pi)); r.block(K.at(0, 1.55, 1.2), 17, 3.1, 2.2, 'steel', '24262a', skip='kb', dens=.8); r.box(K.at(0, 3.2, 1.25), 17.4, .22, 2.5, .04, 'wood', '9a7448', tex='ph:Wood067:6:0:.4', dens=1.2); r.solid(K.at(0, 1.7, 1.2), 17.4, 3.4, 2.4); [r.block(K.at(x, 1.6, 2.32), .05, 2.7, .03, 'poly', '0e0f11', skip='k') for x in np.arange(-8.5, 8.6, 2.83)]; r.block(K.at(6.6, 4.4, 1.2), 3.2, 8.8, 2.3, 'steel', '9ba1a8', skip='kb', dens=.8); r.block(K.at(6.6, 5.4, 2.38), 3.1, .06, .04, 'poly', '30343a', skip='k'); r.solid(K.at(6.6, 4.4, 1.2), 3.2, 8.8, 2.3); [r.block(K.at(5.4, y, 2.5), .1, 1.5, .1, 'steel', '5a6068') for y in (3.8, 7.)]
    r.flat(K.at(-2.2, 5., .06), 13.6, 3.2, 'poly', 'f1eee6', dens=1.); [r.block(K.at(-2.2, 3.4+i*.53, .075), 13.6, .03, .01, 'poly', 'c9c4b8', skip='k', dens=.5) for i in range(7)]
    for y in (6.8, 8.8):
        r.block(K.at(-2.2, y, .8), 13, .14, 1.4, 'wood', '9a7448', tex='ph:Wood067:5:0:.4', skip='k'); x = -8.4
        while x < 3.8: k_ = q.integers(3); (bottle(r, K.at(x, y+.07, .8), q.uniform(.9, 1.3), ['2f4a2c', '6b3a16', 'c9d2d6'][q.integers(3)], w=.17) if k_ == 0 else r.lathe(UPZ(K.at(x, y+.07, .8)), [(0, 0), (.26, 0), (.3, .4), (.26, .42), (.24, .05), (0, .05)], 'poly', ['efe9dd', '3a5a6a', 'd9a441'][q.integers(3)], n=12) if k_ == 1 else r.box(K.at(x, y+.5, .8), .3, .85, .7, .02, 'poly', ['7a2f26', '2f3f55', 'd9c9a0'][q.integers(3)])); x += q.uniform(.5, .95)
    r.box(K.at(-2.4, 11., 1.3), 3.4, 1.2, 2.2, .06, 'steel', '9ba1a8'); r.block(K.at(-2.4, 12.6, .9), 1.2, 2.2, 1.0, 'steel', '9ba1a8', skip='tb'); r.block(K.at(-2.4, 3.34, 1.3), 2.6, .08, 1.7, 'steel', '101113', skip='b')
    I = O.at(-19, 0, 10.4); r.box(I.at(0, 1.6, 0), 10, 3.2, 2.8, .05, 'poly', 'a5634a', tex=BR, skip='b', dens=1.2); r.box(I.at(0, 3.3, -.4), 11, .24, 4., .05, 'wood', '9a7448', tex='ph:Wood067:6:0:.4', dens=1.3); r.solid(I.at(0, 1.7, -.2), 11, 3.4, 3.6); [stool(r, I.at(-3.9+i*2.6, 0, -3.2), '3a2418', '4a4d52') for i in range(4)]; [r.mark(f'stool{i+1}', I([-3.9+i*2.6, 3.0, -3.2]), pi) for i in range(4)]; [shade(r, -19+x, 10., 8.6, H, .8, '1c1d20', 80, 46) for x in (-3, 0, 3)]
    # ---- door, lift, plants, a bicycle on the wall
    LF = Frame((4.6, 0, D/2), RY(pi)); liftdoor(r, LF, frame='24262a', leaf='7d838a'); r.mark('lift', LF([0, 4.4, .6])); r.mark('bylift', (4.6, 3.2, 13), 0.); DR = Frame((-4.8, 0, D/2), RY(pi)); r.box(DR.at(0, 5., .2), 5.2, 10, .3, .03, 'steel', '2f4a45', skip='kb', dens=.9); [r.block(DR.at(0, y, .37), 4.4, .12, .04, 'steel', '223632', skip='k') for y in (2.4, 5, 7.6)]; r.block(DR.at(1.9, 4.8, .46), .14, 1.5, .16, 'steel', 'c9ccd0'); r.mark('out', DR([0, 4.4, .7])); r.mark('in', (-.6, 3.2, 12.4), 0.)
    BK = Frame((11.9, 0, D/2-.55), RY(pi)); th = np.linspace(0, 2*pi, 33)
    for x in (-1.75, 1.75): r.tube(BK(np.stack([x+np.cos(th)*1.15, 8.6+np.sin(th)*1.15, 0*th], 1)), .06, 'poly', '17181a', n=6, dens=.9); [r.tube(BK(np.array([[x, 8.6, 0], [x+math.cos(a)*1.1, 8.6+math.sin(a)*1.1, 0]])), .012, 'steel', 'c9ccd0', n=4, round=False, dens=.4) for a in np.linspace(0, 2*pi, 13)[:-1]]
    for a, b in (((-1.75, 8.6), (-.3, 8.5)), ((-1.75, 8.6), (-.9, 10.1)), ((-.3, 8.5), (-1.0, 10.4)), ((-.3, 8.5), (1.2, 10.1)), ((-.9, 10.1), (1.2, 10.2)), ((1.75, 8.6), (1.15, 10.6))): r.tube(BK(np.array([[*a, 0], [*b, 0]])), .06, 'steel', 'd9365a', n=7, round=False, dens=.9)
    r.tube(BK(np.array([[1.15, 10.6, 0], [1.5, 10.7, .3], [1.7, 10.4, .35]])), .05, 'steel', '1a1a1a', n=6); r.box(BK.at(-1.05, 10.5, 0), .8, .14, .3, .06, 'poly', '1a1a1a')
    for x, z, h_ in ((-29.4, -17.2, 7.2), (12.4, -17, 6.6), (14.6, 16.8, 6.8), (-29.2, 17, 6.)): r.thing(piece('tree1' if h_ > 7 else 'tree2'), O.at(x, 0, z, RY(x)), 5000, scale=h_/7.5, dens=1.0); r.solid(O.at(x, 1.4, z), 2.4, 2.8, 2.4)
    TB = O.at(14.8, 0, -13.); roundtable(r, TB, 1.7, top=('ph:Wood067:4:0:.4', '9a7448')); seats = 0
    for a in (pi/4, 3*pi/4, 5*pi/4, 7*pi/4): c = TB.at(math.sin(a)*2.7, 0, math.cos(a)*2.7, RY(a+pi)); chair(r, c, '5a3a26', '2a2a2c', 'ph:Leather033A:2:0:.2'); seats += 1; r.mark(f'seat{seats}', c([0, 1.75, 0]), a+2*pi)
    shade(r, 14.8, -13, 8.8, H, 1.3, 'c9582e', 150, 50)
    for i, x in enumerate((-15.4, -10.6)): pass
    for x in (-24, -8, 8, 24):
        for z in (-11, 9): r.panel(Frame((x, H-1.4, z), DN(O).R), 9, 8, 'fff0dc', 2.5, show=False)
    windowwall(r, W, H, -D/2+.3, step=4., frame=STL); [r.block(O.at(0, y, -D/2+.3), W, .22, .5, 'steel', STL, skip='rl', dens=.6) for y in (4., 7.5, 11.)]; shell(r, W, D, H)
    for p, rg in (((-20, 9, -7), 26), ((2, 10, -8), 26), ((24, 9, -8), 24), ((24, 9, 9), 24), ((-14, 9, 12), 26)): r.bulb(p, 'ffe2c0', rg, .5)
    r.sky = (.10, .12, .16); return r
if __name__ == '__main__':
    r = build()
    if quick: r.bake(dens=10, pages=4, rays=30, bounces=2, expo=1.4)
    else: r.bake(dens=22, pages=8, rays=90, bounces=3, mul=2, expo=1.4)
    r.out(); A = [((14, 6.4, 6), (-18, 4.6, -10), 84), ((-26, 6.4, -2), (10, 4.4, -10), 84), ((-8, 6.6, 4), (28, 5, -4), 84), ((2, 6.4, -2), (-20, 5, 18), 84)]; v = [r.view(a, b, f, 960, 600) for a, b, f in A]; cv2.imwrite('/home/claude/rooms/out/brick.png', np.vstack([np.hstack(v[i:i+2]) for i in (0, 2)])[..., ::-1])
