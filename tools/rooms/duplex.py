"""The two-storey apartment for the special collection: 60 x 40, two floors under one 31 stud high hall. Glass to -z"""
from aurora import *
quick = '--quick' in sys.argv
def bed(r, F, w=6.4, l=7.4, head='2a2622', cover='d9d2c4', accent='7a5a3a', hh=4.4):
    r.box(F.at(0, .75, 0), w+.5, .8, l+.4, .1, 'wood', '2a1c13', tex=WAL, skip='b'); r.box(F.at(0, 1.5, .1), w, .8, l-.2, .22, 'poly', 'f0ece2', q=3, tex='ph:Fabric066:1:0:0'); r.box(F.at(0, 1.72, 1.0), w+.24, .72, l-2.0, .24, 'poly', cover, q=3, tex='ph:Fabric066:1.4:0:0'); r.box(F.at(0, 1.98, 2.3), w+.3, .34, 1.9, .14, 'poly', accent, q=3, tex='ph:Fabric066:1:0:0')
    r.box(F.at(0, hh/2+.3, -l/2-.15), w+2.4, hh, .5, .14, 'poly', head, tex='ph:Leather026:2:0:.1')
    for x in np.arange(-w/2-.6, w/2+.7, 1.2): r.block(F.at(x, hh/2+.3, -l/2+.115), .04, hh-.3, .02, 'poly', '0f0e0d', skip='k', dens=.7)
    for i, x in enumerate((-w/4, w/4)):
        r.box(F.at(x, 2.3, -l/2+1.0, RX(-.55)), w/2-.35, 1.15, .5, .22, 'poly', 'faf7f0', q=3, tex='ph:Fabric066:.8:0:0'); r.box(F.at(x*.9, 2.25, -l/2+1.75, RX(-.45)), w/2-1.0, .95, .42, .2, 'poly', accent, q=3, tex='ph:Fabric066:.8:0:0')
    r.solid(F.at(0, 1.1, 0), w+.5, 2.2, l+.4); r.solid(F.at(0, hh/2, -l/2-.2), w+2.4, hh, .6)
def night(r, F, h=1.7, col='2a1c13', lamp='ffd9a0'):
    r.box(F.at(0, h/2, 0), 1.7, h, 1.5, .06, 'wood', col, tex=WAL, skip='b'); r.lathe(UPZ(F.at(0, h, 0)), [(0, 0), (.34, 0), (.34, .06), (.08, .14), (.07, .9)], 'steel', GOLD, n=14); r.lathe(UPZ(F.at(0, h+.85, 0)), [(.56, 0), (.42, .85), (.40, .85), (.54, 0)], 'poly', 'f3e7cf', n=18); r.P[-1]['em'] = lin(hexc('ffdca6'))*1.6; r.globe(F([0, h+1.2, 0]), lamp, 4.5, .2); r.solid(F.at(0, h/2, 0), 1.7, h, 1.5)
def sofa(r, F, w=9., d=3.6, col='cfc6b4', legs=BRASS, n=3, tex='ph:Fabric066:1.6:0:0', arm=.7, back=2.9):
    r.box(F.at(0, .95, .1), w, .9, d-.3, .16, 'poly', col, tex=tex); cw = (w-2*arm)/n
    for i in range(n): r.box(F.at(-(w-2*arm)/2+cw*(i+.5), 1.58, .35), cw-.05, .62, d-1.1, .24, 'poly', col, q=3, tex=tex); r.box(F.at(-(w-2*arm)/2+cw*(i+.5), 2.4, -d/2+1.05, RX(-.16)), cw-.08, 1.5, .8, .3, 'poly', col, q=3, tex=tex)
    r.box(F.at(0, 1.75, -d/2+.4), w, 2.3, .7, .2, 'poly', col, tex=tex)
    for s in (-1, 1): r.box(F.at(s*(w/2-arm/2), 1.45, .1), arm, 1.9, d-.3, .24, 'poly', col, q=3, tex=tex); [r.block(F.at(s*(w/2-.4), .25, z), .12, .5, .12, 'steel', legs, skip='tb') for z in (-d/2+.5, d/2-.5)]
    r.solid(F.at(0, 1, 0), w, 2, d); r.solid(F.at(0, 1.6, -d/2+.4), w, 3, .8)
def cushion(r, F, col, s=1.15): r.box(F, s, s, .42, .2, 'poly', col, q=3, tex='ph:Fabric066:.8:0:0')
def stairs(r, F, n, rise, run, w, tread='3a2a1e', steel='1a1a1c', solid=True): # goes up along -z of F, open treads on two stringers
    for i in range(n):
        q = F.at(0, (i+1)*rise-.12, -(i+.5)*run); r.box(q, w, .22, run+.18, .03, 'wood', tread, tex=walh, dens=1.0)
        r.panel(Frame(q([0, -.14, -run*.35]), q.R @ RX(pi/2)), w-.5, .05, 'ffcf90', 3.)
    L = math.hypot(n*rise, n*run); an = math.atan2(n*rise, n*run)
    for s in (-1, 1): r.block(F.at(s*(w/2-.5), n*rise/2-.42, -n*run/2, RX(an)), .22, .5, L, 'steel', steel, dens=.6)
    if solid: r.solid(F.at(0, n*rise/2-.22, -n*run/2, RX(an)), w, .3, L+.4)
def glassrail(r, a, b, h=3.2, col='b8924a'): # glass between two points of a floor
    a, b = np.asarray(a, float), np.asarray(b, float); L = np.linalg.norm(b-a); yaw = math.atan2(-(b-a)[2], (b-a)[0]); m = (a+b)/2; F = Frame(m, RY(yaw)); an = math.atan2((b-a)[1], np.hypot((b-a)[0], (b-a)[2]))
    r.pane(F.at(0, h/2, 0), L, h-.2, .1, 'cfe0e8', .82); r.block(F.at(0, h, 0), L, .14, .2, 'steel', col, dens=.7); r.block(F.at(0, .06, 0), L, .2, .24, 'steel', '26262a', skip='b', dens=.6); r.solid(F.at(0, h/2+1, 0), L, h+2, .3)
def fireplace(r, F, w=9., H=31., stone='ph:Marble016:9:0:.35', col='c9c4ba'):
    r.block(F.at(0, H/2, .7), w, H, 1.4, 'poly', col, tex=stone, skip='tbk', dens=.8); r.block(F.at(0, 2.7, 1.42), w-2.2, 2.7, .08, 'steel', '0f0f11', skip='k'); r.flat(F.at(0, 2.7, 1.47), w-2.6, 2.3, 'poly', '1a0d06', dens=1.2)
    for x in np.linspace(-w/2+1.9, w/2-1.9, 15):
        h = 1.0+.7*abs(math.sin(x*3.1)); q = F.at(x, 1.62, 1.55); r.add(np.array([[q([-.16, 0, 0]), q([.16, 0, 0])], [q([-.12, h*.45, 0]), q([.13, h*.45, 0])], [q([-.02, h, 0]), q([.03, h, 0])]]), 'poly', 'ff9a3a', out=q([0, 0, 9]), dens=1.2); r.P[-1]['em'] = lin(hexc('ff9a3a'))*3.4
    r.panel(F.at(0, 2.5, 1.6), w-2.8, 1.4, 'ff9440', 3.2, show=False); r.solid(F.at(0, H/2, .7), w, H, 1.4)
def build():
    W, D, H = 60., 40., 31.; F2 = 15.6; r = Room('room_duplex', eye=(0, 9, 0)); LINEN, STONE_, CARA = 'cfc6b4', 'd8d0c2', 'c88a5a'
    r.flat(UP(O), W, D, 'poly', 'cdc3b2', tex='ph:Marble016:10:0:.4', dens=1.0)
    for x in np.arange(-W/2+5, W/2, 5): r.flat(UP(O.at(x, .012, 0)), .05, D, 'steel', 'a08a64', dens=.4)
    for z in np.arange(-D/2+5, D/2, 5): r.flat(UP(O.at(0, .014, z)), W, .05, 'steel', 'a08a64', dens=.4)
    # the hall: high ceiling with a floating oval of light, the gallery along the back
    r.flat(DN(O.at(0, H, 0)), W, D, 'poly', 'efe9dd', dens=.5)
    for k, (F, L) in enumerate(((Frame((0, 0, D/2), RY(pi)), W), (Frame((-W/2, 0, 0), RY(pi/2)), D), (Frame((W/2, 0, 0), RY(-pi/2)), D))):
        r.flat(F.at(0, H/2, 0), L, H, 'poly', 'd9d0c0', dens=.62, tex='ph:Concrete034:14:0:.0')
        if k: # walnut ribs up the whole height
            for x in np.arange(-L/2+1, L/2-.5, 1.): r.block(F.at(x, H/2, .16), .42, H, .3, 'wood', '6b4529', tex=WAL, skip='ktb', dens=.5)
    # second floor: back half of the room
    zb = 2.; dp = D/2-zb; xs = -26.6+2.5; ww = W/2-xs; bk = 3.2
    for x_, z_, w_, d_ in ((xs+ww/2, zb+dp/2, ww, dp), ((-W/2+xs)/2, D/2-bk/2, xs+W/2, bk)): r.flat(UP(O.at(x_, F2, z_)), w_, d_, 'wood', '6a5644', tex='ph:Wood067:9:1.5708:.25', dens=1.0); r.flat(DN(O.at(x_, F2-1.2, z_)), w_, d_, 'poly', 'e6dfd2', dens=.6)
    r.block(O.at(xs, F2-.6, zb+(dp-bk)/2), .1, 1.2, dp-bk, 'steel', '1f1e1d', skip='tbfk', dens=.6); r.block(O.at((-W/2+xs)/2, F2-.6, D/2-bk), xs+W/2, 1.2, .1, 'steel', '1f1e1d', skip='tb', dens=.6); r.block(O.at(xs+ww/2, F2-.6, zb), ww, 1.2, .3, 'steel', '1f1e1d', skip='tb', dens=.8); r.panel(Frame((xs+ww/2, F2-1.0, zb-.18), RY(pi)), ww-.6, .12, 'ffd9a0', 6)
    # the stair at the left: straight flight; its opening stays free
    sx = -26.6; n = 20; rise = F2/n; run = 1.02
    r.solid(O.at((W/2+sx+2.4)/2, F2-.5, zb+dp/2), W/2-sx-2.4, 1., dp); r.solid(O.at(sx, F2-.5, zb+dp-1.6), 5.2, 1., 3.2+0.01) # the floor beside and behind the stair
    r.P = r.P
    # ---- stair against the left wall, from the window side up to the back
    ST = Frame((sx, 0, D/2-3.2-n*run+0.), RY(pi)); stairs(r, ST, n, rise, run, 4.6)
    glassrail(r, (sx+2.5, F2, zb+.2), (sx+2.5, F2, D/2-3.3)); glassrail(r, (sx+2.5, F2, zb+.2), (W/2-.2, F2, zb+.2))
    a0, a1 = ST([-2.35, 0, 0]), ST([-2.35, n*rise, -n*run]); G = (np.asarray(a0)+a1)/2; an = math.atan2(n*rise, n*run); L = math.hypot(n*rise, n*run)
    r.tube(np.array([a0+[0, 3., 0], a1+[0, 3., 0]]), .09, 'steel', GOLD, n=8, round=False, dens=.7)
    for t in np.linspace(.02, .98, 11): p = a0+(a1-a0)*t; r.tube(np.array([p, p+[0, 3., 0]]), .045, 'steel', '2a2a2c', n=6, round=False, dens=.5)
    # ---- fire wall in the middle of the right side, up to the ceiling
    FW = Frame((W/2, 0, -8.6), RY(-pi/2)); fireplace(r, FW, 11., H); r.thing(piece('art1'), FW.at(0, 8.5, 1.5), 300, scale=1.7, dens=1.1) if False else None
    im = np.ones((700, 460, 3))*hexc('e8dfcf'); q = np.random.default_rng(8)
    for i in range(16): x, y, a, b = q.uniform(40, 420), q.uniform(40, 660), q.uniform(30, 120), q.uniform(60, 220); cv2.ellipse(im, (int(x), int(y)), (int(a), int(b)), float(q.uniform(-40, 40)), 0, 360, tuple(float(v) for v in hexc(['c88a5a', '2b2a28', 'b8924a', '8a9a8c', 'f2ece0', '6e2f22'][i % 6])), -1, cv2.LINE_AA)
    im = np.clip(cv2.GaussianBlur(im, (0, 0), 1)+q.normal(0, .02, im.shape), 0, 1); frame(r, FW.at(0, 13.4, 1.42), 6.4, 9.6, im, col='1c1a18', d=.24, b=.2, dens=1.1)
    # ---- seats round the fire, the view on the left hand
    r.flat(UP(O.at(15.5, .05, -8.6)), 17, 14, 'poly', 'e4dccb', tex='ph:Carpet012:4:0:.1', dens=.9)
    sofa(r, Frame((8.4, 0, -8.6), RY(pi/2)), 11.4, 3.9, LINEN); sofa(r, O.at(16.6, 0, -15.2), 8.6, 3.6, LINEN, n=2)
    for i, (F, c) in enumerate(((Frame((8.2, 2.7, -12.4), RY(pi/2+.2)), CARA), (Frame((8.2, 2.7, -4.9), RY(pi/2-.25)), '2f4a45'), (O.at(13.6, 2.7, -15.5, RY(.2)), '2f4a45'), (O.at(19.6, 2.7, -15.5, RY(-.2)), CARA))): cushion(r, F, c)
    for s_, z in ((1, -2.2), (1, -3.9)): pass
    for x in (13.4, 19.8): r.thing(piece('armR'), O.at(x, 0, -1.7, RY(pi+(.25 if x < 16 else -.25))), 5000, scale=1.12, dens=1.2, tint=lambda c: c*[.3, .3, .3]+np.array([.42, .30, .20])*(c.max(-1, keepdims=True)*1.3)); r.solid(O.at(x, .9, -1.7), 3.4, 1.8, 3.)
    for (x, z, rr, h) in ((14.4, -8.9, 2.4, 1.15), (17.6, -7.4, 1.5, 1.55)): r.lathe(UPZ(O.at(x, 0, z)), [(rr*.72, 0), (rr*.72, h-.2), (rr, h-.2), (rr, h), (0, h)], 'poly', 'ded5c5' if rr > 2 else '2a2a2c', n=36, tex='ph:Marble016:5:0:.4' if rr > 2 else mar, dens=1.2); r.solid(O.at(x, h/2, z), rr*1.6, h, rr*1.6)
    for i, c in enumerate(('2f4a45', 'c88a5a', 'efe6d6')): r.box(O.at(14.0+i*.03, 1.2+i*.12, -9.4, RY(.2-.15*i)), 1.5, .11, 1.1, .02, 'poly', c)
    r.lathe(UPZ(O.at(15.4, 1.15, -8.2)), [(0, 0), (.3, 0), (.42, .4), (.18, .95), (.22, 1.1)], 'poly', '2b2a28', n=18, dens=1.3)
    # ---- dining under the high window, left
    T = O.at(-9.5, 0, -11.6); r.box(T.at(0, 2.55, 0), 11.5, .26, 4.2, .08, 'poly', '2a2a2c', tex=mar, dens=1.2); [r.lathe(UPZ(T.at(x, 0, 0)), [(1.35, 0), (1.35, .1), (.4, .5), (.34, 1.3), (.5, 2.0), (1.1, 2.44)], 'steel', GOLD, n=26, dens=.8) for x in (-3.4, 3.4)]; r.solid(T.at(0, 1.3, 0), 11.5, 2.6, 4.2); seats = 0
    for i, x in enumerate((-4., -1.35, 1.35, 4.)):
        for s in (-1, 1): c = T.at(x, 0, s*3.0, RY(0 if s < 0 else pi)); chair(r, c, LINEN); plate(r, T.at(x, 2.69, s*1.35)); goblet(r, T.at(x+.6, 2.69, s*.95)); seats += 1; r.mark(f'seat{seats}', c([0, 1.75, 0]), (0 if s < 0 else pi)+pi)
    r.lathe(UPZ(T.at(0, 2.69, 0)), [(0, 0), (.5, 0), (.75, .35), (.7, .4), (.46, .08), (0, .08)], 'poly', 'efe9dd', n=24, dens=1.3); [candle(r, T.at(x, 2.69, 0), .5) for x in (-2.3, 2.3)]
    for i in range(9): x = -9.5+(i-4)*1.25; lamps(r, [(x, -11.6+.55*math.sin(i*2.1), .8*math.sin(i*1.3))], 12.6, H, rad=.42, power=9.)
    # ---- a glass drop of forty lights in the middle of the hall
    for i in range(34): a = i*2.399; q_ = 2.9*math.sqrt((i+.5)/34); x, z, y = 14.8+math.cos(a)*q_, -8.4+math.sin(a)*q_, 17.5+5.2*((i*.618) % 1); r.tube(np.array([[x, H, z], [x, y+.3, z]]), .012, 'steel', '9a8a6a', n=4, round=False, dens=.2); r.lathe(UPZ(Frame((x, y-.42, z))), [(.0, 0), (.16, .18), (.2, .5), (.1, .8), (0, .84)], 'poly', 'fff0d2', n=10, dens=.6); r.P[-1]['em'] = lin(hexc('ffe6bd'))*2.6
    r.globe((14.8, 19.5, -8.4), 'ffe2b4', 120, 2.4)
    # ---- kitchen under the gallery
    K = Frame((-2., 0, D/2), RY(pi)); hh = F2-1.2; r.block(K.at(0, 4.9, 1.1), 27, 9.8, 2.2, 'wood', '5a3a24', tex=WAL, skip='kb', dens=.9); r.solid(K.at(0, 5, 1.1), 27, 10, 2.2)
    for x in np.arange(-13.5, 13.6, 2.7): r.block(K.at(x, 4.9, 2.21), .05, 9.7, .03, 'poly', '1a110b', skip='k', dens=.6)
    r.block(K.at(0, 5.1, 2.3), 13.4, 3.4, .5, 'poly', 'e6ddcd', tex='ph:Marble016:6:0:.4', skip='k', dens=1.); r.box(K.at(0, 3.32, 2.6), 13.6, .22, 1.8, .04, 'poly', 'e6ddcd', tex='ph:Marble016:6:0:.4', dens=1.1); r.panel(Frame(K([0, 6.7, 2.7]), K.R @ RX(pi/2)), 13, .2, 'ffe0b4', 12)
    for x, c in ((-4.6, 'c88a5a'), (-3.8, 'efe6d6'), (4.2, '2f4a45')): r.lathe(UPZ(K.at(x, 3.44, 2.7)), [(0, 0), (.26, 0), (.3, .5), (.2, .8), (.22, .9)], 'poly', c, n=14)
    r.block(K.at(1.2, 3.46, 2.75), 2.6, .05, 1.3, 'steel', '101113', skip='b'); r.block(K.at(-9.6, 5.2, 2.24), 2.5, 2., .06, 'steel', '101113', skip='k'); r.block(K.at(-9.6, 2.6, 2.24), 2.5, 2., .06, 'steel', '101113', skip='k'); r.panel(K.at(-9.6, 4.05, 2.28), 1.4, .1, 'bfe6ff', 3)
    I = O.at(-2., 0, 9.2); r.box(I.at(0, 1.6, 0), 13., 3.2, 3.2, .06, 'poly', '2a2a2c', tex=mar, skip='b', dens=1.); r.box(I.at(0, 3.3, -.4), 14., .24, 4.4, .06, 'poly', 'e6ddcd', tex='ph:Marble016:7:0:.4', dens=1.2); r.solid(I.at(0, 1.7, 0), 13.6, 3.4, 3.8); r.panel(Frame(I([0, 3.1, -1.75]), RX(-pi/2)@RX(pi)), 12.6, .1, 'ffd9a0', 10)
    for i in range(4): stool(r, I.at(-4.5+i*3., 0, -3.4), CARA); r.mark(f'stool{i+1}', I([-4.5+i*3., 3.0, -3.4]), pi)
    r.lathe(UPZ(I.at(3.6, 3.42, 0)), [(0, 0), (.4, 0), (.95, .4), (.9, .46), (.36, .08), (0, .08)], 'steel', GOLD, n=26, dens=1.2)
    for i in range(7): r.lathe(UPZ(I.at(3.6+.42*math.cos(i*1.9), 3.6+.12*(i % 3), .42*math.sin(i*1.9))), [(0, 0), (.2, .06), (.26, .24), (.18, .44), (0, .48)], 'poly', ['c9582e', 'd9a441', '6b7f3a'][i % 3], n=10, dens=1.2)
    lamps(r, [(-2+x, 8.9, 0) for x in (-4.4, 0, 4.4)], 8.6, F2-1.2, rad=.5, power=8.)
    # ---- a bar niche and the lift
    LF = Frame((17.4, 0, D/2), RY(pi)); liftdoor(r, LF, frame='2a2320'); r.mark('lift', LF([0, 4.4, .6])); r.mark('bylift', (17.4, 3.2, 12.6), 0.); DR = Frame((25.6, 0, D/2), RY(pi)); r.block(DR.at(0, 5.2, .12), 6., 10.4, .26, 'wood', '3a2416', tex=WAL, skip='kb'); r.box(DR.at(0, 5., .34), 5., 9.6, .2, .03, 'wood', '6b4529', tex=WAL, skip='k'); r.lathe(DR.at(1.9, 4.8, .44), [(0, .3), (.16, .3), (.18, .2), (.1, .12), (.1, 0)], 'steel', GOLD, n=14); r.mark('out', DR([0, 4.4, .7])); r.mark('in', (21.6, 3.2, 11.6), 0.)
    for x in (12.6, 21.6): r.lathe(Frame((x, 6.4, D/2-.3), RX(-pi/2)), [(.0, 0), (.16, 0), (.16, 1.4), (0, 1.4)], 'poly', 'fff0d2', n=12); r.P[-1]['em'] = lin(hexc('ffe0b0'))*3; r.globe((x, 7.1, D/2-.7), 'ffdca8', 7, .2)
    # under the stair: a piano
    pn = O.at(-20.2, 0, 7.4, RY(-.6+pi)); r.thing(piece('piano'), pn, 8000, scale=1.2, dens=1.2); r.solid(pn.at(0, 2.8, 0), 5.2, 5, 8.6); r.box(pn.at(0, 1.5, 6.), 2.6, .4, 1.1, .1, 'poly', '1a1a1d', tex='ph:Leather026:2:0:.1'); r.mark('piano', pn([0, 1.9, 6.]), -.6+pi)
    # ======== upstairs: bed under a canopy of walnut, dressing wall, a bath with a view, a writing desk
    U = O.at(0, F2, 0); r.block(U.at(13.4, 7.7, 19.7), 24, 15.2, .5, 'poly', '2f4a45', tex='ph:Fabric066:3:0:0', skip='tbf' if False else 'tb', dens=.7)
    for x in np.arange(2.2, 25.4, 2.3): r.block(U.at(x, 7.7, 19.42), .05, 15.2, .04, 'steel', GOLD, skip='ftb' if False else 'tb', dens=.5)
    B_ = U.at(13.4, 0, 14.6, RY(pi)); bed(r, B_, 7.4, 8.4, head='c88a5a', cover='d8d0c0', accent='2f4a45', hh=5.2); r.flat(UP(U.at(13.4, .04, 11.6)), 15, 11, 'poly', 'e4dccb', tex='ph:Carpet012:4:0:.1', dens=.8)
    for s in (-1, 1): night(r, B_.at(s*5.4, 0, -3.4)); lamps(r, [(13.4+s*5.4, 18.0, 0)], F2+6.4, H, rad=.36, power=5.)
    r.box(B_.at(0, .95, 5.4), 6., 1.1, 1.8, .2, 'poly', 'b87c50', tex='ph:Fabric066:1.4:0:0', q=3); [r.block(B_.at(s*2.6, .22, 5.4), .12, .44, 1.4, 'steel', GOLD, skip='tb') for s in (-1, 1)]; r.solid(B_.at(0, .8, 5.4), 6, 1.6, 1.8)
    # bath
    BT = U.at(-9.4, 0, 8.4); r.flat(UP(U.at(-10., .03, 9.4)), 18, 13.6, 'poly', '2a2a2c', tex=mar, dens=.9); prof = [(0, .35), (1.5, .35), (1.72, .6), (1.86, 2.2), (2.02, 2.3), (2.1, 2.2), (1.98, .8), (1.7, .06), (0, 0)]
    a = np.linspace(0, 2*pi, 41); r.add(np.array([BT(np.stack([np.cos(a)*(q[0]*1.72), np.full(41, q[1]), np.sin(a)*q[0]], 1)) for q in prof]), 'poly', 'f4f1ea', out=BT([0, 1.2, 60]) if False else BT([0, 30, 0]), dens=1.0, crease=50); r.add(np.array([BT(np.stack([np.cos(a)*(q[0]*1.72), np.full(41, q[1]), np.sin(a)*q[0]], 1)) for q in prof[5:]]), 'poly', 'f4f1ea', out=BT([0, -30, 0]), dens=.8, crease=50); e = 1.8*np.ones(41); r.add(np.array([BT(np.stack([np.cos(a)*e*1.72*k, np.full(41, 1.9), np.sin(a)*e*k], 1)) for k in (.02, 1.)]), 'poly', 'a9d6dc', out=BT([0, 30, 0]), dens=.8); r.solid(BT.at(0, 1.1, 0), 6.4, 2.2, 3.8)
    r.tube(np.array([BT([3.9, 0, 0]), BT([3.9, 3.4, 0]), BT([3.6, 3.8, 0]), BT([3.0, 3.75, 0]), BT([2.8, 3.4, 0])]), .08, 'steel', GOLD, n=8, dens=.8); V_ = Frame((-10, F2, D/2), RY(pi)); r.block(V_.at(0, 1.9, 1.1), 9, 1.5, 2.2, 'wood', '5a3a24', tex=walh, skip='k'); r.box(V_.at(0, 2.74, 1.15), 9.2, .2, 2.4, .04, 'poly', 'e6ddcd', tex='ph:Marble016:6:0:.4'); r.solid(V_.at(0, 1.5, 1.1), 9.2, 3, 2.4)
    for x in (-2.2, 2.2):
        r.lathe(UPZ(V_.at(x, 2.84, 1.3)), [(0, .1), (.6, .12), (.78, .5), (.72, .5), (.5, .04), (0, 0)], 'poly', 'f4f1ea', n=24); r.lathe(V_.at(x, 6.1, .06), [(0, .06), (1.35, .06), (1.35, 0)], 'steel', '9fb0b8', n=36, dens=.7); r.lathe(V_.at(x, 6.1, .02), [(1.36, 0), (1.42, .1), (1.5, .1), (1.5, 0)], 'steel', GOLD, n=36, dens=.7); r.panel(Frame(V_([x, 6.1, .3]), V_.R), 2.4, 2.4, 'ffe8cc', 1.6, show=False)
    # dressing wall right of the bed, desk at the rail
    r.block(U.at(28.8, 5.6, 11.), 2.2, 11.2, 14, 'wood', '5a3a24', tex=WAL, skip='rb', dens=.8); r.solid(U.at(28.8, 5.6, 11.), 2.2, 11.2, 14)
    for i in range(3): F = Frame((27.66, F2, 6.2+i*4.6), RY(-pi/2)); r.flat(F.at(0, 5.3, .02), 4.1, 9.6, 'poly', '1c1410', dens=.6); r.panel(Frame(F([0, 9.9, .3]), F.R @ RX(pi/2)), 3.8, .1, 'ffe0b4', 9); rail(r, F.at(0, 0, .1), 3.6, 6.2, [(('jacket', 'coat', 'shirt')[(i+j) % 3], ['26262a', 'c9c4b8', '3a4a5a', '6e2f22', 'd8cdb8'][(i*2+j) % 5]) for j in range(8)], legs=False, d=.7, seed=i); [r.box(F.at(-1.2+j*1.2, .35, .35), .9, .5, .6, .06, 'poly', ['c88a5a', '26262a', 'e4dccb'][j]) for j in range(3)]
    r.mark('wardrobe', (26.6, F2+3.2, 10.8), pi/2)
    for x, z, y, h_ in ((27.4, -17.2, 0, 8.4), (-27.4, -17.2, 0, 7.6), (-1.4, 17.4, F2, 6.4), (26.8, 4., 0, 7.)): r.thing(piece('tree1' if h_ > 7.8 else 'tree2'), O.at(x, y, z, RY(x)), 5000, scale=h_/7.5, dens=1.0); r.solid(O.at(x, y+1.4, z), 2.4, 2.8, 2.4)
    for i, (x, z) in enumerate(((-14, 5), (-4, 14), (6, 5), (20, 15), (-2, 5), (12, 12))): r.spot((x, F2-1.3, z), (x, 0, z), 'ffe6c6', 130, 42, .8)
    for x in (-22, -7, 8, 23):
        for z in (-12, -1, 10): r.panel(Frame((x, H-.2, z), DN(O).R), 9, 6, 'fff0dc', 3.4, show=False)
    r.panel(Frame((0, H-.6, -D/2+1.2), RX(pi/2+.5)), W-2, .2, 'ffdca6', 9, show=False)
    # glass over both floors
    windowwall(r, W, H, -D/2+.3, step=7.5); r.block(O.at(0, F2-.6, -D/2+.3), W, .5, .7, 'steel', '1b1c20', dens=.6)
    r.solid(O.at(0, -.5, 0), W+2, 1, D+2); r.solid(O.at(0, H+.5, 0), W+2, 1, D+2); r.solid(O.at(0, H/2, D/2+.5), W+2, H, 1)
    for s in (-1, 1): r.solid(O.at(s*(W/2+.5), H/2, 0), 1, H, D)
    for p, rg in (((15, 11, -8), 30), ((-9, 11, -10), 28), ((-2, 10, 9), 26), ((13, F2+9, 13), 28), ((-10, F2+9, 10), 26)): r.bulb(p, 'ffe0b8', rg, .5)
    r.sky = (.10, .12, .16); return r
if __name__ == '__main__':
    r = build()
    if quick: r.bake(dens=8.5, pages=4, rays=30, bounces=2, expo=1.4)
    else: r.bake(dens=18, pages=9, rays=90, bounces=3, mul=2, expo=1.4)
    r.out(); A = [((-24, 7, -17), (18, 7, 4), 84), ((24, 7, 8), (-10, 6, -14), 84), ((-6, 21.6, 5), (18, 18.6, 17), 84), ((20, 22.6, 5), (-14, 17.6, 14), 84), ((0, 20, -16), (4, 9, 14), 88), ((14, 6, -1), (-6, 5, 16), 84)]; v = [r.view(a, b, f, 960, 600) for a, b, f in A]; cv2.imwrite('/home/claude/rooms/out/duplex.png', np.vstack([np.hstack(v[i:i+2]) for i in (0, 2, 4)])[..., ::-1])
