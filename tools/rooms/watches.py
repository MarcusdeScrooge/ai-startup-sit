from props import *
pi = math.pi; quick = '--quick' in sys.argv; W, D, H = 42., 28., 13.5; O = Frame(); g = np.random.default_rng(3)
r = Room('room_time', eye=(0, 6, 0)); BRS, WAL, CRM, DRK = 'c2a26a', '74553c', 'e6ddcc', '2b2521'; wv, wh = 'ph:Wood066:6:1.5708:.1', 'ph:Wood066:6:0:.1'; plast = dict(tex='ph:Plaster001:9:0:.0'); trav = 'ph:Travertine009:9:0:.6'
_r = {}
def ref(nm, h): # R167: the new line of the house, tools/fashion/watches.py --show --file
    return _r.setdefault((nm, h), Skin('/home/claude/watch/r167_watch_show.glb', turn=np.array([[0, -1, 0], [1, 0, 0], [0, 0, 1.]]), height=h, only=nm+'__'))
def watch(F, nm, h, dens=2.4, tilt=-.35, tri=7000, cushion=True):
    s = ref(nm, h)
    if cushion: r.lathe(UPZ(F), [(0, 0), (h*.55, 0), (h*.55, h*.12), (h*.40, h*.20), (0, h*.2)], 'poly', 'ece4d4', n=22, tex='ph:Leather026:1:0:0', dens=1.4); r.box(F.at(0, h*.52, -.12*h, RX(tilt)), h*.62, h*.78, h*.34, h*.15, 'poly', 'ddd2be', q=3, tex='ph:Leather026:1:0:0', dens=1.4)
    r.thing(s, F.at(0, h*.16 if cushion else 0, h*.16 if cushion else 0, RX(tilt)), tri, dens=dens, crease=35)
def pic(p, w=900): im = cv2.imread(p)[..., ::-1]/255.; return im
# ---- shell: travertine floor with brass circle, plaster above walnut
r.flat(UP(O), W, D, 'poly', 'd9cdb8', tex='ph:Marble014:9:0:.5', dens=1.0)
for x in np.arange(-W/2+6, W/2, 6): r.flat(UP(O.at(x, .012, 0)), .06, D, 'steel', BRS, dens=.5)
for z in np.arange(-D/2+4, D/2, 6): r.flat(UP(O.at(0, .014, z)), W, .06, 'steel', BRS, dens=.5)
def disc(F, R0, R1, col, tex=None, dens=1.): r.lathe(UPZ(F), [(R1, 0), (R0, 0)], 'poly', col, n=60, tex=tex, dens=dens, out=F([0, 90, 0]))
disc(O.at(0, .03, 1.5), .01, 8.2, '6f6455', None, 1.0)
def rnd_(X, Y, c, w, h): im = np.ones((h, w, 3))*hexc('cfc3ad'); im[Y < .06] = hexc('8b6f49'); im[(Y > .10) & (Y < .115)] = hexc('8b6f49'); return im*(1+.09*nsample(X*50, Y*8, .6, 5, .1))[..., None]
r.lathe(UPZ(O.at(0, .045, 1.5)), [(7.8, 0), (.01, 0)], 'poly', 'cfc3ad', n=60, tex=rnd_, dens=1.0, out=np.array([0., 90, 1.5]))
r.flat(DN(O.at(0, H, 0)), W, D, 'poly', 'efe8da', dens=.5, **plast)
# a stepped ceiling: a round opening of light over the middle
for R_, y, e in ((9.4, H-.02, 0), (8.4, H-.55, 1), (7.2, H-1.1, 1)): r.lathe(UPZ(O.at(0, y-.5, 1.5)), [(R_, .5), (R_, 0), (R_+1.1, 0), (R_+1.1, .5)], 'poly', 'f3ecdf', n=64, dens=.5, crease=30)
for k in range(36): # cove light behind the steps
    a = k*pi/18; 
    for R_, y in ((8.3, H-.35), (7.1, H-.9)): F = Frame((R_*math.cos(a), y, 1.5+R_*math.sin(a)), RY(-a+pi/2) @ RX(-1.1)); r.panel(F, 2*pi*R_/36, .16, 'ffe3b8', 5, show=False)
# ring lamps of brass
for R_, y, tl in ((4.6, 9.6, .10), (3.2, 8.9, -.14), (1.9, 8.2, .18)):
    G = Frame((0, y, 1.5), RZ(tl)); a = np.linspace(0, 2*pi, 61); r.sweep(G(np.stack([R_*np.cos(a), 0*a, R_*np.sin(a)], 1)), np.array([(-.07, -.16), (-.07, .16), (.07, .16), (.07, -.16), (-.07, -.16)]), 'steel', BRS, closed=True, crease=30, dens=.9)
    r.lathe(UPZ(G.at(0, -.17, 0)), [(R_-.06, 0), (R_+.06, 0)], 'poly', 'fff0d8', n=60, dens=.5, out=G([0, -50, 0])); r.P[-1]['em'] = np.array([1.6, 1.35, 1.0]); r.P[-1]['cast'] = False
    for k in range(24): b = k*pi/12; r.panel(Frame(G([R_*math.cos(b), -.2, R_*math.sin(b)]), DN(G).R), .5, .22, 'ffe9cc', 9, show=False)
    for k in range(3): b = k*2*pi/3+R_; r.tube(np.array([G([R_*math.cos(b), .16, R_*math.sin(b)]), [0, H-.1, 1.5]]), .015, 'steel', BRS, n=4, round=False, dens=.3)
def fluted(F, w, h, col=WAL, step=.62):
    r.flat(F.at(0, h/2, .02), w, h, 'wood', '4a3424', dens=.4); n = int(w/step)
    for i in range(n): x = -w/2+(i+.5)*w/n; a = np.linspace(pi, 0, 7); R0 = w/n*.47; r.add(np.array([F(np.stack([x+R0*np.cos(a), np.full(7, y), .02+R0*.55*np.sin(a)], 1)) for y in (0, h)]), 'wood', col, tex=wv, dens=.8, crease=80, out=F([x, h/2, 60]))
def wall(F, w, niches, h=9.4):
    """walnut flutes, stone niches with one watch each, plaster above"""
    r.flat(F.at(0, H/2, 0), w, H, 'poly', CRM, dens=.55, **plast); r.block(F.at(0, .3, .25), w, .6, .5, 'poly', 'cbbca2', tex=trav, skip='kb'); r.block(F.at(0, h+.1, .3), w, .2, .62, 'steel', BRS, skip='k', dens=.5); r.panel(Frame(F([0, h+.24, .36]), F.R @ RX(-pi/2+.25)), w, .16, 'ffdfae', 8, show=False)
    xs = sorted(niches); e = [-w/2]+[v for x in xs for v in (x-2.0, x+2.0)]+[w/2]
    for a, b in zip(e[::2], e[1::2]):
        if b-a > .4: fluted(F.at((a+b)/2, .6, 0), b-a, h-.6)
    for i, x in enumerate(xs):
        G = F.at(x, 0, 0); r.block(G.at(0, 1.9, .55), 4.0, 2.6, 1.1, 'poly', 'd6c8ae', tex=trav, skip='kb'); r.block(G.at(0, 8.5, .55), 4.0, 1.8, 1.1, 'poly', 'd6c8ae', tex=trav, skip='kt'); r.flat(G.at(0, 5.4, -.9+.02), 3.2, 4.6, 'poly', DRK if niches[x][1] else 'efe6d6', tex='ph:Leather026:2:0:0' if niches[x][1] else None)
        for sx in (-1, 1): r.block(G.at(sx*1.8, 5.4, .55), .4, 4.4, 1.1, 'poly', 'd6c8ae', tex=trav, skip='ktb'); r.flat(Frame(G([sx*1.6, 5.4, -.2]), G.R @ RY(-sx*pi/2)), 1.6, 4.4, 'poly', 'b9a88c', dens=.7)
        r.flat(UP(G.at(0, 3.2, -.2)), 3.2, 1.6, 'poly', 'c9baa0', tex=trav); r.ring(G.at(0, 5.4, 1.1), 3.2, 4.4, .02, [(.1, 0), (.1, .09), (-.05, .09), (-.05, -.1)], 'steel', BRS, q=1, crease=20)
        r.panel(Frame(G([0, 7.55, .7]), DN(G).R @ RX(.3)), 2.9, .14, 'fff0dc', 30); r.spot(G([0, 7.4, .9]), G([0, 4.3, -.1]), 'fff4e6', 32, 40, .6); r.pane(G.at(0, 5.4, .9), 3.2, 4.4, .06, 'dfe7ea', .92)
        r.lathe(UPZ(G.at(0, 3.2, -.1)), [(1.15, 0), (1.15, .3), (1.05, .36), (0, .36)], 'poly', '3a322b', n=26, tex='ph:Marble006:3:0:.6'); watch(G.at(0, 3.56, -.1), niches[x][0], 1.7)
wall(Frame((-W/2, 0, 0), RY(pi/2)), D, {-9.2: ('regatta', 1), -3.1: ('bastion', 0), 3.1: ('vivant', 0), 9.2: ('spectrum', 1)}); r.solid(O.at(-W/2+.4, H/2, 0), 1.4, H, D)
# right wall: two great pictures and the vault between them
RW = Frame((W/2, 0, 0), RY(-pi/2)); r.flat(RW.at(0, H/2, 0), D, H, 'poly', CRM, dens=.55, **plast); fluted(RW.at(-10.2, .6, 0), 7.6, 8.8); fluted(RW.at(10.2, .6, 0), 7.6, 8.8); r.block(RW.at(0, .3, .25), D, .6, .5, 'poly', 'cbbca2', tex=trav, skip='kb'); r.block(RW.at(0, 9.5, .3), D, .2, .62, 'steel', BRS, skip='k', dens=.5); r.panel(Frame(RW([0, 9.64, .36]), RW.R @ RX(-pi/2+.25)), D, .16, 'ffdfae', 8, show=False)
for x, n_ in ((-10.2, 'regatta'), (10.2, 'bastion')): frame(r, RW.at(x, 5.4, .42), 6.4, 4.24, pic(f'/home/claude/rooms/watch_{n_}.png'), BRS, 'steel', .14, .16, dens=1.7); r.spot(RW([x, 9.2, 4.4]), RW([x, 5.4, 0]), 'fff0dc', 95, 34, .7)
VD = RW.at(0, 5.0, .1); r.block(RW.at(0, 5.0, .3), 11.6, 8.8, .6, 'poly', 'cdbfa5', tex=trav, skip='kb'); VD = RW.at(0, 5.0, .6)
r.lathe(VD, [(4.35, 0), (4.35, .35), (4.0, .5), (3.75, .5), (3.75, .1), (3.6, .1), (3.6, .8), (3.3, .95), (0, .95)], 'steel', '9a9ca0', n=64, tex='brushed', dens=1.2, crease=25); r.lathe(VD.at(0, 0, .95), [(2.9, 0), (2.9, .06), (2.6, .06), (2.6, 0)], 'steel', BRS, n=60, dens=1.2); r.lathe(VD.at(0, 0, .95), [(1.05, 0), (1.05, .3), (.9, .42), (0, .42)], 'steel', BRS, n=36)
for k in range(12): a = k*pi/6; F = Frame(VD([3.02*math.cos(a), 3.02*math.sin(a), .95]), VD.R); r.lathe(F, [(0, .16), (.2, .14), (.23, 0)], 'steel', 'd8dadd', n=14)
for k in range(8): a = k*pi/4+.2; r.tube(np.array([VD([.8*math.cos(a), .8*math.sin(a), 1.2]), VD([1.9*math.cos(a), 1.9*math.sin(a), 1.2])]), .06, 'steel', 'd8dadd', n=8)
a = np.linspace(0, 2*pi, 49); r.sweep(VD(np.stack([1.9*np.cos(a), 1.9*np.sin(a), 0*a+1.2], 1)), circle(.09, 8), 'steel', 'd8dadd', up=VD.R[:, 2], closed=True); r.block(VD.at(4.5, 0, .4), .7, 3.6, .7, 'steel', '7f8186', tex='brushed'); r.spot(RW([0, 11.6, 7]), VD([0, 0, 0]), 'fff0dc', 210, 27, .7); r.letters(RW.at(0, 9.86, .3), 'PRIVATE VAULT', 'Marcellus', .5, .06, 'steel', BRS, track=.14, dens=2); r.solid(O.at(W/2-.6, H/2, 0), 1.6, H, D)
# ---- end wall: stone, the name, a wall of moving gears seen through glass
BW = Frame((0, 0, -D/2)); r.flat(BW.at(0, H/2, 0), W, H, 'poly', 'd6c8ae', tex=trav, dens=.9)
def gear(F, R0, teeth, d, col, spokes=5, hole=.18):
    a = np.linspace(0, 2*pi, teeth*4+1)[:-1]; rr = np.where(np.arange(teeth*4) % 4 < 2, R0, R0*(1-2.1/teeth)); out = np.stack([rr*np.cos(a), rr*np.sin(a)], 1); hs = []
    for k in range(spokes): b0, b1 = k*2*pi/spokes+.16, (k+1)*2*pi/spokes-.16; q = np.linspace(b0, b1, 7); hs.append(np.concatenate([np.stack([R0*.72*np.cos(q), R0*.72*np.sin(q)], 1), np.stack([R0*.32*np.cos(q[::-1]), R0*.32*np.sin(q[::-1])], 1)]))
    T = earcut([tuple(p) for p in out], [[tuple(p) for p in h[::-1]] for h in hs]); r.solidpoly(F, T, [out]+[h[::-1] for h in hs], d, 'steel', col, dens=1.2); r.lathe(F.at(0, 0, d), [(R0*.2, 0), (R0*.2, .06), (R0*.08, .12), (0, .12)], 'steel', 'd8b878', n=18); r.lathe(F.at(0, 0, d+.12), [(.09, 0), (.07, .05), (0, .06)], 'poly', 'a3122a', n=10)
MV = BW.at(0, 6.9, .1); r.lathe(MV, [(4.6, .9), (4.75, .9), (4.75, 0)], 'steel', BRS, n=64); r.lathe(MV, [(4.6, 0), (4.6, .9)], 'steel', '8f7a50', n=64, out=MV([0, 0, .4])); r.lathe(MV, [(4.6, .02), (0, .02)], 'poly', '2a2622', n=60, out=MV([0, 0, 90]), tex='ph:Metal046B:4:0:.2')
for x, y, R0, t, z, c in ((0, 0, 1.75, 32, .42, 'c9a566'), (2.35, 1.15, 1.05, 20, .30, 'b9bcc1'), (-2.3, 1.35, 1.15, 22, .30, 'd8b878'), (-1.7, -2.05, 1.2, 22, .22, 'b9bcc1'), (1.75, -2.2, 1.3, 24, .30, 'c9a566'), (3.35, -.9, .75, 15, .18, 'd8b878'), (-3.4, -.55, .7, 14, .18, 'c9a566'), (.25, 3.2, 1.05, 20, .2, 'b9bcc1'), (.1, -3.7, .6, 13, .2, 'd8b878')): gear(MV.at(x, y, z), R0, t, .12, c, 5 if R0 > .9 else 4)
for a, L_, w_ in ((pi/2+.95, 3.1, .22), (pi/2-1.05, 4.0, .15)): G = MV.at(0, 0, .72, RZ(a-pi/2)); q = np.array([[-w_/2, -.5], [w_/2, -.5], [w_*.7, L_*.62], [0, L_], [-w_*.7, L_*.62]]); r.solidpoly(G, earcut([tuple(p) for p in q]), [q], .07, 'steel', 'efe7d4')
for k in range(12): a = k*pi/6; r.block(MV.at(4.2*math.sin(a), 4.2*math.cos(a), .8, RZ(-a)), .16, .52, .1, 'steel', 'efe7d4', skip='k')
r.pane(MV.at(0, 0, .92), 9.2, 9.2, .02, 'e8eef0', .97) if False else None
for a in np.linspace(0, 2*pi, 25)[:-1]: r.panel(Frame(MV([4.5*math.cos(a), 4.5*math.sin(a), .7]), MV.R @ RZ(a+pi/2) @ RX(-pi/2)), 1.1, .1, 'ffe4bc', 9, show=False)
r.spot((0, 12.2, -5), MV([0, 0, 0]), 'fff0dc', 260, 34, .7)
for sx in (-1, 1): r.letters(BW.at(sx*12.4, 7.4, .05), 'CORO' if sx < 0 else 'NEX', 'Marcellus', 2.0, .22, 'steel', BRS, track=.25, dens=1.8); r.spot((sx*11, 12.4, -6), BW([sx*12.4, 7.6, 0]), 'fff0dc', 190, 30, .7); r.letters(BW.at(sx*12.4, 6.2, .05), 'MAISON DE TEMPS' if sx < 0 else 'NEW YORK  •  1887', 'Marcellus', .42, .05, 'steel', '8a6d3c', track=.1, dens=2.4)
r.block(BW.at(0, .3, .25), W, .6, .5, 'poly', 'cbbca2', tex=trav, skip='kb')
# counter
CT = O.at(0, 0, -8.8); r.box(CT.at(0, 1.75, 0), 12, 3.5, 2.6, .08, 'wood', WAL, tex=wh, skip='b')
n = 34
for i in range(n): x = -5.9+(i+.5)*11.8/n; a = np.linspace(pi, 0, 7); r.add(np.array([CT(np.stack([x+.165*np.cos(a), np.full(7, y), 1.3+.10*np.sin(a)], 1)) for y in (.3, 3.3)]), 'wood', WAL, tex=wv, crease=80, out=CT([x, 1.8, 60]))
r.box(CT.at(0, 3.62, 0), 12.6, .26, 3.1, .06, 'poly', 'd9cdb8', tex='ph:Marble014:6:0:.6'); r.block(CT.at(0, 3.45, 0), 12.3, .08, 2.9, 'steel', BRS, skip='tb'); r.block(CT.at(0, .15, 0), 12.1, .3, 2.7, 'steel', BRS, skip='tb'); r.solid(CT.at(0, 1.87, 0), 12.6, 3.75, 3.1)
S_ = Frame(CT([3.9, 4.35, .15]), RX(-.22)); r.box(S_, 1.5, 1.05, .08, .03, 'steel', '2b2521'); r.flat(S_.at(0, 0, .05), 1.36, .9, 'poly', '1c1815', tex=image(words(408, 270, '1c1815', [('CORONEX', 204, 84, 54, 'e6cf9c', 'Marcellus'), ('КАТАЛОГ', 204, 190, 44, 'f2ead8', 'Inter:bold')])), dens=3); r.P[-1]['emt'] = .5; r.block(CT.at(3.9, 3.86, 0), .9, .12, .7, 'steel', '2b2521')
r.lathe(UPZ(CT.at(-4.2, 3.75, 0)), [(0, 0), (.55, 0), (.55, .06), (.08, .1), (.07, 1.5), (0, 1.5)], 'steel', BRS, n=20); r.lathe(UPZ(CT.at(-4.2, 5.0, 0)), [(.9, 0), (.55, .8), (.52, .8), (.86, 0)], 'poly', 'f3e4c6', n=28); r.P[-1]['emt'] = .7; r.globe(CT([-4.2, 5.3, 0]), 'ffd9a0', 5, .12); r.mark('terminal', CT([0, 4.4, .6])); r.mark('clerk', (0, 3.2, -11.2), pi); watch(CT.at(0, 3.75, .1), 'palais', 1.2, tilt=-.8)
# ---- the round case in the middle
C0 = O.at(0, 0, 1.5); r.lathe(UPZ(C0), [(3.0, 0), (3.0, .35), (2.75, .4), (2.75, 2.5), (3.1, 2.6), (3.1, 2.85), (3.0, 2.9), (0, 2.9)], 'wood', WAL, n=54, tex=wv, dens=1.0, crease=30); r.lathe(UPZ(C0), [(3.02, .02), (3.06, .05), (3.06, .3), (3.02, .33)], 'steel', BRS, n=54); r.lathe(UPZ(C0.at(0, 2.62, 0)), [(3.12, 0), (3.16, .03), (3.16, .2), (3.12, .23)], 'steel', BRS, n=54); r.lathe(UPZ(C0.at(0, 2.91, 0)), [(2.9, 0), (0, 0)], 'poly', 'e9dfcc', n=50, tex='ph:Leather026:2:0:0', out=C0([0, 90, 0]))
for k in range(6): a = k*pi/3+.3; F = Frame(C0([1.85*math.sin(a), 2.92, 1.85*math.cos(a)]), RY(a)); watch(F, ('cavalier', 'vertige', 'marine_gold', 'gmt_night', 'marine_royal', 'orbita')[k], 1.15, tilt=-.55, tri=5000)
r.lathe(UPZ(C0.at(0, 2.92, 0)), [(.7, 0), (.7, .9), (.6, 1.0), (0, 1.0)], 'poly', '3a322b', n=30, tex='ph:Marble006:3:0:.6'); watch(Frame(C0([0, 3.92, 0])), 'bastion_ice', 1.35, tilt=-.5)
for k in range(12): a = k*pi/6; r.block(Frame(C0([2.96*math.sin(a), 3.75, 2.96*math.cos(a)]), RY(a)), .05, 1.7, .05, 'steel', BRS, skip='tb'); r.pane(Frame(C0([2.96*math.sin(a+pi/12), 3.75, 2.96*math.cos(a+pi/12)]), RY(a+pi/12)), 1.5, 1.7, .04, 'dfe7ea', .93)
r.lathe(UPZ(C0.at(0, 4.6, 0)), [(2.9, 0), (3.04, 0), (3.04, .08), (2.9, .08)], 'steel', BRS, n=54); r.solid(C0.at(0, 2.3, 0), 5.0, 4.6, 5.0); r.spot((0, 12.4, 3.5), C0([0, 3.2, 0]), 'fff2e0', 220, 17, .6); r.spot((0, 12.4, -.5), C0([0, 3.2, 0]), 'fff2e0', 160, 17, .6)
# ---- two desks to sit at
def armchair(r, F, col, seat=True):
    r.box(F.at(0, 1.1, .1), 2.9, 1., 2.9, .2, 'poly', col, q=3, tex='ph:Leather033A:2:0:.1'); r.box(F.at(0, 1.75, .25), 2.1, .5, 2.4, .2, 'poly', col, q=3, tex='ph:Leather033A:2:0:.1'); r.box(F.at(0, 2.7, -1.2, RX(-.14)), 2.7, 2.6, .8, .3, 'poly', col, q=3, tex='ph:Leather033A:2:0:.1'); [r.box(F.at(s*1.3, 1.75, .1), .55, 1.7, 2.8, .2, 'poly', col, q=3, tex='ph:Leather033A:2:0:.1') for s in (-1, 1)]; r.lathe(UPZ(F.at(1.3, 2.6, .9)), [(.18, 0), (.18, .06), (0, .06)], 'steel', BRS, n=14); r.solid(F.at(0, 1.2, 0), 3., 2.4, 3.)
for sx in (-1, 1):
    K = O.at(sx*12.2, 0, 2.6); r.box(K.at(0, 2.42, 0), 4.6, .16, 2.4, .06, 'wood', WAL, tex=wh); r.flat(UP(K.at(0, 2.51, 0)), 3.6, 1.7, 'poly', '3e5a4c', tex='ph:Leather026:2:0:0'); [r.block(K.at(qx*2.0, 1.2, 0), .16, 2.35, 2.0, 'wood', WAL, tex=wv, skip='tb') for qx in (-1, 1)]; r.block(K.at(0, 2.3, 0), 4.7, .06, 2.5, 'steel', BRS, skip='tb'); r.solid(K.at(0, 1.3, 0), 4.6, 2.6, 2.4)
    for qz, ry in ((3.0, 0), (-3.0, pi)): F = K.at(0, .02, qz, RY(ry+pi+.12*sx)); armchair(r, F, '6f5a44', seat=False); r.solid(K.at(0, 1.5, qz), 2.8, 3., 2.6)
    r.box(K.at(.6, 2.56, .1, RY(.2)), 1.3, .10, .9, .03, 'poly', '2b2521', tex='ph:Leather026:2:0:0'); watch(K.at(.6, 2.60, .1, RY(.2)), 'voltage' if sx < 0 else 'gmt_gold', .7, tilt=-1.15, cushion=False, tri=4000)
    r.lathe(UPZ(K.at(-1.5, 2.5, -.4)), [(0, 0), (.32, 0), (.32, .05), (.05, .09), (.045, 1.3), (0, 1.3)], 'steel', BRS, n=16); r.lathe(UPZ(K.at(-1.5, 3.6, -.4)), [(.55, 0), (.34, .5), (.32, .5), (.52, 0)], 'poly', 'f3e4c6', n=22); r.P[-1]['emt'] = .7; r.globe(K([-1.5, 3.75, -.4]), 'ffd9a0', 3, .1); r.spot((sx*11, 12.6, 4), K([0, 2, 0]), 'fff0dc', 150, 26, .8); plant(r, O.at(sx*18.6, 0, 11.4), 5.6, 5+sx, 'cbbca2')
# ---- the way out
FW = Frame((0, 0, D/2), RY(pi)); r.flat(FW.at(-12.6, H/2, 0), W-25.2, H, 'poly', CRM, dens=.55, **plast); r.flat(FW.at(12.6, H/2, 0), W-25.2, H, 'poly', CRM, dens=.55, **plast); r.flat(FW.at(0, 11.9, 0), 9, 3.2, 'poly', CRM, dens=.55, **plast)
for sx in (-1, 1): fluted(FW.at(sx*12.8, .6, 0), 14.6, 8.8); r.block(FW.at(sx*4.6, 5.1, .2), .7, 10.4, .7, 'poly', 'd6c8ae', tex=trav, skip='kb')
r.block(FW.at(0, 9.5, .3), W, .2, .62, 'steel', BRS, skip='k', dens=.5) if False else None; r.block(FW.at(0, 10.3, .2), 9.9, .7, .7, 'poly', 'd6c8ae', tex=trav, skip='k'); r.panel(Frame(FW([0, 9.64, .36]), FW.R @ RX(-pi/2+.25)), W, .16, 'ffdfae', 5, show=False)
def day(X, Y, c, w, h): im = np.ones((h, w, 3))*hexc('dfe8f0'); im *= (.45+.65*Y)[..., None]; im[Y < .2] *= .6; return cv2.GaussianBlur(np.clip(im, 0, 1).astype(np.float32), (0, 0), max(1, w*.03))
for sx in (-1, 1):
    G = FW.at(sx*2.1, 5.0, .02); r.flat(G, 4.2, 10, 'poly', 'dfe8f0', tex=day, dens=.8); r.P[-1]['emt'] = .55; r.ring(G, 4.0, 9.8, .03, [(.12, 0), (.12, .2), (-.16, .2), (-.16, .03)], 'steel', BRS, q=1, crease=20); r.tube(np.array([FW([sx*.45, 3.2, .2]), FW([sx*.45, 3.2, .5]), FW([sx*.45, 6.6, .5]), FW([sx*.45, 6.6, .2])]), .08, 'steel', BRS, n=10)
r.panel(FW.at(0, 5, .3), 7.6, 9.4, 'cfe0f2', .9, show=False); r.mark('out', FW([0, 4, .8])); r.mark('in', (0, 3.2, 10.2), 0.)
for x_ in (-14, 0, 14):
    for z_ in (-8, 7): r.panel(Frame((x_, H-.9, z_), DN(O).R), 9, 8, 'fff2e2', .55, show=False)
for p, c, rg, b in (((0, 9, 1.5), 'ffe8cc', 24, .45), ((-13, 8.5, 2), 'ffe8cc', 16, .3), ((13, 8.5, 2), 'ffe8cc', 16, .3)): r.bulb(p, c, rg, b)
r.solid(O.at(0, -.5, 0), W+2, 1, D+2); r.solid(O.at(0, H+.5, 0), W+2, 1, D+2); r.solid(O.at(0, H/2, D/2+.4), W, H, .8); r.solid(O.at(0, H/2, -D/2), W, H, 1.2)
for q in r.lights: q['c'] *= 1.5
if __name__ == '__main__':
    if quick: r.bake(dens=13, pages=3, rays=49, bounces=2, half=2)
    else: r.bake(dens=25, pages=7, rays=121, bounces=3, mul=2, expo=1.1)
    r.out(); A = [((0, 6.2, 12.6), (0, 5.8, -14), 82), ((8, 6, 8), (-20, 4.6, -1), 82), ((-8, 6, 8), (20, 4.8, -1), 82), ((3, 6, -6), (-3, 4.5, 14), 84)]; v = [r.view(a, b, f, 960, 600) for a, b, f in A]; cv2.imwrite('/home/claude/rooms/out/time_all.png', np.vstack([np.hstack(v[:2]), np.hstack(v[2:])])[..., ::-1])
