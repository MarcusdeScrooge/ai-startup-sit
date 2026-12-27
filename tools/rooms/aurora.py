"""AURORA: the restaurant in the tower. 64 x 40 x 15, the glass looks to -z, lift in the back wall"""
from homekit import *
pi = math.pi; quick = '--quick' in sys.argv; W, D, H = 64., 40., 15.; O = Frame(); g = np.random.default_rng(5)
GOLD, BRASS, INK, VEL, VEL2, WAL = 'c9a052', 'b8924a', '14161a', '1c3b34', '54202a', 'ph:Wood051:6:1.5708:.35'; walh = 'ph:Wood051:6:0:.35'; mar = 'ph:Marble006:7:0:.5'
# ---- pieces that other rooms use as well
def bottle(r, F, h=1.1, col='2f4a2c', cap='c9a052', w=.16, n=9):
    """a jar of syrup, sweets or tea under a lid (no spirits: the game is for the young as well)"""
    w = w*1.35; h = min(h, 1.25)*.82; r.lathe(UPZ(F), [(0, 0), (w, .0), (w, h*.78), (w*.8, h*.84)], 'poly', col, n=n, dens=.9); r.lathe(UPZ(F.at(0, h*.8, 0)), [(w*.86, 0), (w*.86, h*.14), (w*.2, h*.2), (0, h*.28)], 'steel', cap, n=n, dens=.7)
def goblet(r, F, h=.62): # a tumbler of lemonade with a straw
    r.lathe(UPZ(F), [(.0, 0), (.13, .0), (.16, h*.8), (.14, h*.8), (.0, h*.62)], 'poly', ['f2d48a', 'f0a86a', 'cfe3b0'][int(abs(F.p[0]*7+F.p[2]*3)) % 3], n=12, dens=1.2); r.tube(np.array([F([.02, .1, 0]), F([.1, h*1.35, .03])]), .018, 'poly', 'f4f4f0', n=5, round=False, dens=1.)
def plate(r, F, food=None):
    r.lathe(UPZ(F), [(0, .02), (.3, .02), (.44, .07), (.46, .06), (.3, 0), (0, 0)], 'poly', 'f3f1ec', n=20, dens=1.6)
    if food: r.lathe(UPZ(F.at(0, .02, 0)), [(.2, 0), (.18, .08), (.08, .14), (0, .15)], 'poly', food, n=12, dens=1.4)
def candle(r, F, h=.34): r.lathe(UPZ(F), [(.13, 0), (.13, h*.6), (.12, h*.6), (.12, .02), (0, .02)], 'steel', 'e8c98a', n=12, dens=1.2); r.globe(F([0, h*.55, 0]), 'ffb25a', .55, .05)
def chair(r, F, col=VEL, leg=BRASS, tex='ph:Fabric066:1.2:0:0', solid=True):
    k = dict(tex=tex, dens=1.2); r.box(F.at(0, 1.5, 0), 1.75, .42, 1.7, .16, 'poly', col, q=3, **k)
    a = np.linspace(-1.15, 1.15, 13); R_ = .92 # a back that goes round the guest
    rows = []
    for y, rr, th in ((1.6, .88, 0), (2.5, .96, 0), (3.05, 1.0, 0), (3.12, .93, 0), (3.05, .84, 0), (2.4, .80, 0), (1.6, .74, 0)): rows.append(F(np.stack([np.sin(a)*rr, np.full(13, y)-.35*(np.abs(a)/1.15)**2*(y > 2), -np.cos(a)*rr+.02], 1)))
    r.add(np.array(rows), 'poly', col, out=F([0, 2.4, -9]), crease=60, **k); r.add(np.array(rows[3:]), 'poly', col, out=F([0, 2.4, 6]), crease=60, **k)
    for sx in (-1, 1):
        for sz in (-1, 1): r.tube(np.array([F([sx*.62, 1.35, sz*.6]), F([sx*.78, .0, sz*.76])]), .05, 'steel', leg, n=6, round=False, dens=.5)
    if solid: r.solid(F.at(0, .85, 0), 1.7, 1.7, 1.7)
def stool(r, F, col=VEL, leg=BRASS):
    r.lathe(UPZ(F.at(0, 2.55, 0)), [(0, 0), (.68, 0), (.76, .1), (.76, .34), (.66, .44), (0, .46)], 'poly', col, n=20, tex='ph:Leather033A:2:0:.2', dens=1.1); r.lathe(UPZ(F), [(0, .06), (.62, .05), (.66, 0), (.62, 0)], 'steel', leg, n=20, dens=.7); r.lathe(UPZ(F), [(.07, .05), (.07, 2.6)], 'steel', leg, n=8, dens=.5)
    r.lathe(UPZ(F.at(0, .95, 0)), [(.46, 0), (.5, .04), (.46, .08), (.42, .04), (.46, 0)], 'steel', leg, n=20, dens=.7); r.solid(F.at(0, 1.4, 0), 1.3, 2.8, 1.3)
def roundtable(r, F, rad=1.5, h=2.55, top=('ph:Marble006:3:0:.5', '20242a'), cloth=None):
    if cloth: r.lathe(UPZ(F), [(rad*1.03+.05*(i % 2), .9) for i in range(1)]+[(rad*1.05, 1.0), (rad*1.02, h-.03), (rad*.98, h), (0, h)], 'poly', cloth, n=26, tex='ph:Fabric066:1:0:0', dens=1.3)
    else:
        r.lathe(UPZ(F.at(0, h-.14, 0)), [(rad-.05, 0), (rad, .04), (rad, .1), (rad-.04, .14), (0, .14)], 'poly', top[1], n=30, tex=top[0], dens=1.3); r.lathe(UPZ(F.at(0, h-.16, 0)), [(rad-.02, 0), (rad+.02, .02), (rad+.02, .06), (rad-.02, .06)], 'steel', GOLD, n=30, dens=.8)
    r.lathe(UPZ(F), [(0, 0), (rad*.55, 0), (rad*.55, .06), (rad*.12, .16), (.1, .5), (.1, h-.3), (.3, h-.14)], 'steel', BRASS, n=18, dens=.7); r.solid(F.at(0, h/2, 0), rad*1.7, h, rad*1.7)
def setting(r, F, a, rad, food=None, h=2.55):
    G = F.at(math.sin(a)*rad*.62, h, math.cos(a)*rad*.62, RY(a)); plate(r, G, food)
    for x, c in ((-.58, 0), (.58, 0), (.68, 0)): r.block(G.at(x, .02, .02), .035, .02, .62, 'steel', 'd9dde0', skip='b', dens=1.4)
    goblet(r, G.at(.5, 0, -.52)); r.box(G.at(-.82, .04, 0), .3, .05, .5, .02, 'poly', 'f1ede4', dens=1.4)
def lamps(r, pts, y, H, col='ffd9a0', rad=.42, power=9.): # glass globes on brass rods
    for (x, z, dy) in pts:
        r.tube(np.array([[x, H, z], [x, y+dy+rad, z]]), .03, 'steel', BRASS, n=6, round=False, dens=.4); r.lathe(UPZ(Frame((x, y+dy+rad-.05, z))), [(.16, 0), (.14, .14), (.05, .2)], 'steel', BRASS, n=10, dens=.6)
        r.lathe(UPZ(Frame((x, y+dy-rad, z))), [(rad*math.sin(t), rad-rad*math.cos(t)) for t in np.linspace(0, pi, 12)], 'poly', 'fff0d2', n=18, dens=.8); r.P[-1]['em'] = lin(hexc('ffe2b0'))*3.; r.globe((x, y+dy, z), col, power, rad*1.02)
def liftdoor(r, F, w=6.4, h=10., frame='17150f', leaf='c6a35a'):
    r.block(F.at(0, h/2+.4, .1), w+1.6, h+.8, .3, 'poly', frame, skip='kb', tex=mar, dens=.8); 
    for s in (-1, 1): r.box(F.at(s*w/4, h/2, .32), w/2-.05, h, .16, .02, 'steel', leaf, dens=.9, skip='k'); [r.block(F.at(s*(w/4)+x, h/2, .42), .05, h-1, .04, 'steel', '8d6f35', skip='k', dens=.8) for x in (-.9, -.3, .3, .9)]
    r.panel(F.at(0, h+.55, .3), w-.6, .12, 'ffdba0', 7)
def windowwall(r, W, H, z, step=8., frame='1b1c20', sill=.5, w0=None): # glass towards the city: posts, sill, head; the panes are live glass
    x0 = -W/2 if w0 is None else w0
    r.block(O.at(x0+W/2, sill/2, z), W, sill, .8, 'steel', frame, skip='bk', dens=.7); r.block(O.at(x0+W/2, H-.5, z), W, 1., .8, 'steel', frame, skip='tk', dens=.7)
    for x in np.arange(x0, x0+W+.1, step): r.block(O.at(x, H/2, z), .34, H, .7, 'steel', frame, skip='tbk', dens=.7)
    r.pane(O.at(x0+W/2, H/2, z-.1), W, H-1.4, .16, 'c4d8e4', .86); r.solid(O.at(x0+W/2, H/2, z-.4), W, H, .8)
def shell(r, W, D, H, x0=None): # the unseen solid box
    cx = 0 if x0 is None else x0+W/2
    r.solid(O.at(cx, -.5, 0), W+2, 1, D+2); r.solid(O.at(cx, H+.5, 0), W+2, 1, D+2); r.solid(O.at(cx, H/2, D/2+.5), W+2, H, 1)
    for s in (-1, 1): r.solid(O.at(cx+s*(W/2+.5), H/2, 0), 1, H, D)
def wood_floor(r, W, D, col='6b4a30', tex='ph:Wood067:9:0:.5', x=0, z=0, y=0, dens=1.): r.flat(UP(O.at(x, y, z)), W, D, 'wood', col, tex=tex, dens=dens)
def build():
    r = Room('room_aurora', eye=(0, 6, 0))
    # floor: dark oak, a broad band of black marble with brass along the bar and round the stage
    wood_floor(r, W, D, '6f523a'); r.flat(UP(O.at(-10, .015, 9.6)), 43, 6.4, 'poly', '1b1d21', tex=mar, dens=1.1)
    for z in (6.35, 12.85): r.flat(UP(O.at(-10, .03, z)), 43, .09, 'steel', GOLD, dens=.6)
    # ceiling: black plaster, brass fins over the tables, a cove round the edge
    r.flat(DN(O.at(0, H, 0)), W, D, 'poly', '55504a', dens=.5); r.block(O.at(0, H-.5, 18.6), W, 1., 2.8, 'poly', '24252a', skip='tk', dens=.5); r.panel(Frame((0, H-.12, 17.0), RX(-pi/2-.5)), W-2, .22, 'ffcf8e', 10, show=False)
    for x in np.arange(-30, 30.1, 2.): r.block(O.at(x, H-.45, -9.5), .16, .7, 17, 'wood', '5a3c22', skip='t', dens=.45, tex=walh)
    # walls: walnut with brass seams, a green velvet panel, the wine
    for k, (F, L) in enumerate(((Frame((0, 0, D/2), RY(pi)), W), (Frame((-W/2, 0, 0), RY(pi/2)), D), (Frame((W/2, 0, 0), RY(-pi/2)), D))):
        r.flat(F.at(0, H/2, 0), L, H, 'wood', '7a4e30', tex=WAL, dens=.8)
        for x in np.arange(-L/2+2, L/2, 4): r.block(F.at(x, H/2, .03), .07, H, .05, 'steel', BRASS, skip='ktb', dens=.5)
        r.block(F.at(0, .3, .06), L, .6, .12, 'steel', '1a1a1c', skip='kb', dens=.5)
    # ---- the bar along the back wall
    B = Frame((-16, 0, D/2), RY(pi)); bw = 24. # x to the right as seen from the room is -x of the world
    r.block(B.at(0, 6.4, .5), bw+1, 11.4, .9, 'wood', '1c1512', skip='kb', tex=WAL, dens=.7); mirror = '39424a'
    for i in range(3): r.flat(B.at(-8+i*8, 7.4, .97), 7.4, 7.4, 'steel', mirror, dens=.6)
    COLS = ['c9582e', 'e3b34a', '6b7f3a', 'efe6d6', '8a4a2a', 'd98aa0', '7fb0a8', 'f0d9a0', 'a8c06a', '5a3420']
    for s in range(3):
        y = 4.6+s*2.35; r.block(B.at(0, y, 1.6), bw, .12, 1.4, 'steel', '2a2b2f', skip='k', dens=.8); r.panel(Frame(B([0, y+.09, 1.05]), B.R @ RX(-pi/2)), bw-.4, .12, 'ffc774', 16); x = -bw/2+.5
        while x < bw/2-.4: h = g.uniform(1.05, 1.6); bottle(r, B.at(x, y+.07, 1.75+g.uniform(-.2, .1)), h, COLS[g.integers(len(COLS))], ['c9a052', '8a5f3e', 'd9dde0'][g.integers(3)], g.uniform(.14, .21)); x += g.uniform(.42, .62)
    r.panel(B.at(0, 12.3, .98), bw-1, .14, 'ffc774', 12)
    r.box(B.at(0, 1.55, 6.6), bw+1, 3.1, 1.7, .08, 'wood', '3a241a', tex=WAL, skip='b', dens=.95); r.box(B.at(0, 3.26, 6.75), bw+1.6, .24, 2.5, .08, 'poly', '1b1d21', tex=mar, dens=1.3); r.solid(B.at(0, 1.7, 6.7), bw+1.6, 3.4, 2.5); r.solid(B.at(0, 6, .8), bw+1, 12, 1.8)
    for x in np.arange(-bw/2, bw/2+.1, 1.0): r.lathe(UPZ(B.at(x, .3, 7.5)), [(.16, 0), (.16, 2.6)], 'steel', BRASS, n=8, dens=.6)
    r.panel(Frame(B([0, 3.05, 7.75]), B.R @ RX(pi/2)), bw, .1, 'ffc774', 14); r.tube(np.array([B([-bw/2, .55, 8.1]), B([bw/2, .55, 8.1])]), .07, 'steel', GOLD, n=8, round=False, dens=.6)
    for i in range(8): stool(r, B.at(-bw/2+1.8+i*2.95, 0, 9.1), VEL2 if i % 2 else VEL2); r.mark(f'stool{i+1}', B([-bw/2+1.8+i*2.95, 3.0, 9.1]), 0.)
    for x in (-9, -4.6, .5, 6.2, 10.4): goblet(r, B.at(x, 3.38, 7.2)); 
    for x in (-7.2, 3.1, 8.2): candle(r, B.at(x, 3.38, 6.7))
    for i in range(3): bottle(r, B.at(-1.8+i*.5, 3.38, 6.3), 1.3, COLS[i*2], w=.17)
    for x in np.arange(-9, 9.1, 4.5): r.spot(B([x, H-.6, 7.]), B([x, 3.2, 6.8]), 'ffdca8', 150, 26, .7)
    lamps(r, [(-16+x, D/2-6.7, 0) for x in (-9, -4.5, 0, 4.5, 9)], 9.6, H, rad=.36, power=6.5)
    r.mark('bar', B([0, 4.2, 6.4]), 0.); r.mark('clerk', B([0, 3.0, 3.6]), pi)
    # ---- lift, desk of the host
    L_F = Frame((8, 0, D/2), RY(pi)); liftdoor(r, L_F); r.mark('out', L_F([0, 4.4, .6])); r.mark('in', (8, 3.2, 12.6), 0.)
    r.letters(Frame((8, 12.2, D/2-.35), RY(pi)), 'AURORA', 'Cinzel', 1.15, .12, 'steel', GOLD, track=.25, dens=1.8); r.spot((8, 14.2, 13), (8, 11, 19.6), 'ffe0b0', 160, 30, .7)
    K = Frame((14.6, 0, 14.6), RY(pi+.5)); r.box(K.at(0, 1.9, 0), 2.4, 3.8, 1.3, .08, 'wood', '3a241a', tex=WAL, skip='b'); r.box(K.at(0, 3.86, .1, RX(.16)), 2.7, .16, 1.7, .04, 'poly', '1b1d21', tex=mar); r.solid(K.at(0, 2, 0), 2.6, 4, 1.6); r.block(K.at(0, 2.3, .67), .9, .9, .05, 'steel', GOLD, skip='k'); candle(r, K.at(.9, 3.98, .2), .4)
    # ---- the great aquarium on the right wall
    R_ = Frame((W/2, 0, 6.5), RY(-pi/2)); r.block(R_.at(0, 6.2, .55), 21, 11.6, 1.0, 'wood', '1a1310', skip='k', tex=WAL, dens=.6); r.solid(R_.at(0, 6, .8), 21, 12, 1.8)
    def sea():
        h, w = 640, 1240; q = np.random.default_rng(7); y, x = np.mgrid[0:h, 0:w].astype(float); k = y/h; im = hexc('2fb6c9')*(1-k[..., None])+hexc('0b2f5a')*k[..., None]
        for i in range(9): c = q.uniform(0, w); im += (np.exp(-((x-c-(y*.25))/(34+26*q.random()))**2)*(1-k)*.16)[..., None]
        im[y > h*.86+14*np.sin(x*.012)+6*np.sin(x*.041)] = hexc('d9c08a')*.8
        for i in range(34): # corals and weeds
            cx, b_, hh_, c = int(q.uniform(10, w-10)), int(h*q.uniform(.88, .97)), int(q.uniform(50, 210)), tuple(float(v) for v in hexc(['e0607a', 'f0a04a', '3f9f6a', '8a5ac0', '2f7f5a', 'f0d060'][q.integers(6)])*q.uniform(.6, 1.))
            for j in range(int(q.uniform(3, 9))): a_ = q.uniform(-.6, .6); P = np.int32([[cx+math.sin(a_)*t*hh_+7*math.sin(t*7+j), b_-math.cos(a_)*t*hh_] for t in np.linspace(0, 1, 12)]); cv2.polylines(im, [P], False, c, int(q.uniform(4, 13)), cv2.LINE_AA)
        for i in range(46): # fish
            fx, fy, s_, d_ = q.uniform(30, w-30), q.uniform(40, h*.8), q.uniform(9, 27), 1 if q.random() < .6 else -1; c = tuple(float(v) for v in hexc(['ff9a3a', 'ffd84a', 'f4f4f0', '5ac8ff', 'ff6a8a', '7a8cff'][q.integers(6)])); cv2.ellipse(im, (int(fx), int(fy)), (int(s_), int(s_*.45)), 0, 0, 360, c, -1, cv2.LINE_AA); cv2.fillPoly(im, [np.int32([[fx-d_*s_*.8, fy], [fx-d_*s_*1.6, fy-s_*.5], [fx-d_*s_*1.6, fy+s_*.5]])], c, cv2.LINE_AA); cv2.circle(im, (int(fx+d_*s_*.6), int(fy-s_*.08)), max(1, int(s_*.1)), (.05, .05, .08), -1, cv2.LINE_AA); cv2.line(im, (int(fx), int(fy-s_*.4)), (int(fx-d_*s_*.1), int(fy+s_*.4)), tuple(v*.75 for v in c), 2, cv2.LINE_AA)
        for i in range(60): cv2.circle(im, (int(w*(.18+.64*(i % 3)/2)+q.normal(0, 9)), int(q.uniform(0, h*.85))), int(q.uniform(2, 6)), (.8, .95, 1.), 1, cv2.LINE_AA)
        return np.clip(im, 0, 1)
    r.flat(R_.at(0, 6.4, 1.07), 19.4, 10., 'poly', 'ffffff', tex=image(sea()), dens=1.6); r.P[-1]['emt'] = .9; r.ring(R_.at(0, 6.4, 1.06), 19.6, 10.2, .02, [(.12, 0), (.12, .16), (-.12, .16), (-.12, 0)], 'steel', BRASS, q=1, crease=20); r.pane(R_.at(0, 6.4, 1.2), 19.4, 10., .08, 'bfeaf4', .86); r.panel(R_.at(0, 6.4, 1.5), 17, 8, '6fc8e0', .8, show=False)
    # ---- booths by the wine: green velvet round a table
    seats = 0
    for i, z in enumerate((-1.8, 6.4, 14.6)):
        F = Frame((25.6, 0, z), RY(-pi/2)); r.box(F.at(0, 1.45, -2.9), 7., .55, 1.9, .16, 'poly', VEL, tex='ph:Fabric066:1.2:0:0', q=3); r.box(F.at(0, .6, -2.9), 7., 1.2, 1.7, .05, 'wood', '1c1512', skip='b'); r.box(F.at(0, 3.0, -3.7), 7., 2.9, .55, .2, 'poly', VEL, tex='ph:Fabric066:1.2:0:0', q=3)
        for x in np.arange(-3, 3.1, .75): r.block(F.at(x, 3.0, -3.41), .03, 2.6, .03, 'poly', '12302a', skip='ktb', dens=.7)
        for s in (-1, 1): r.box(F.at(s*3.75, 1.9, -1.8), .5, 3.8, 4.6, .1, 'wood', '2c1c14', tex=WAL); r.block(F.at(s*3.75, 3.84, -1.8), .56, .08, 4.7, 'wood', '4a2f20', skip='b'); r.solid(F.at(s*3.75, 1.9, -1.8), .5, 3.8, 4.6)
        r.solid(F.at(0, .85, -2.9), 7, 1.7, 1.9); r.solid(F.at(0, 2.6, -3.8), 7, 4, .7); T_ = F.at(0, 0, -.2); r.box(T_.at(0, 2.48, 0), 4.6, .16, 2.4, .05, 'poly', '1b1d21', tex=mar, dens=1.4); r.lathe(UPZ(T_), [(0, 0), (.9, 0), (.9, .07), (.14, .2), (.12, 2.4)], 'steel', BRASS, n=16); r.solid(T_.at(0, 1.3, 0), 4.6, 2.6, 2.4)
        for x in (-1.2, 1.2):
            plate(r, T_.at(x, 2.57, -.6), ['a8542a', '6b7f3a', 'c98a3a'][i]); goblet(r, T_.at(x+.6, 2.57, -.3)); seats += 1; r.mark(f'seat{seats}', F([x*1.4, 1.75, -2.6]), -pi/2+pi)
        for x in (-1.2, 1.2): chair(r, F.at(x*1.2, 0, 2.0, RY(pi)), VEL2); seats += 1; r.mark(f'seat{seats}', F([x*1.2, 1.75, 2.0]), -pi/2)
        candle(r, T_.at(0, 2.57, .1)); lamps(r, [(25.8, z, 0)], 8.4, H, rad=.55, power=8.)
    # ---- tables along the glass
    for i, (x, z, n_) in enumerate(((-26.5, -14.2, 2), (-18, -14.4, 2), (-9.6, -14.2, 2), (-1.2, -14.4, 2), (7.2, -14.2, 2), (15.6, -14.4, 2), (-22.4, -5.4, 4), (-12.6, -4.6, 4), (-2.6, -5.4, 4))):
        F = O.at(x, 0, z); rad = 1.5 if n_ == 2 else 2.0; roundtable(r, F, rad, cloth='efe9dc' if n_ == 4 else None)
        an = (pi/2, -pi/2) if n_ == 2 else (pi/4, 3*pi/4, 5*pi/4, 7*pi/4)
        for k, a in enumerate(an):
            setting(r, F, a, rad, ['a8542a', None, '6b7f3a', 'c98a3a'][(i+k) % 4]); q = rad+.95; c = F.at(math.sin(a)*q, 0, math.cos(a)*q, RY(a+pi)); chair(r, c, VEL if n_ == 2 else VEL2); seats += 1; r.mark(f'seat{seats}', c([0, 1.75, 0]), a+pi+pi)
        candle(r, F.at(0, 2.56, 0)); r.lathe(UPZ(F.at(.35, 2.56, -.35)), [(0, 0), (.1, 0), (.16, .2), (.07, .4), (.08, .46)], 'poly', 'e9e4d8', n=12)
        r.spot((x, H-.8, z+.3), (x, 2.5, z), 'ffd9a2', 130 if n_ == 2 else 170, 24 if n_ == 2 else 30, .75)
    # ---- a round stage with the piano
    F = O.at(10.4, 0, -4.2); r.lathe(UPZ(F), [(5.6, 0), (5.6, .5), (5.45, .62), (0, .62)], 'poly', '1b1d21', n=44, tex=mar, dens=1.1); r.lathe(UPZ(F), [(5.62, .4), (5.68, .44), (5.68, .54), (5.62, .58)], 'steel', GOLD, n=44, dens=.7); r.solid(F.at(0, .31, 0), 10.2, .62, 8.2); r.solid(F.at(0, .31, 0), 7.6, .62, 10.6)
    r.thing(piece('piano'), F.at(.4, .62, -.4, RY(2.6)), 9000, scale=1.25, dens=1.4); r.solid(F.at(.4, 3, -.4, RY(2.6)), 5.4, 5, 9.); pn = F.at(.4, .62, -.4, RY(2.6)); r.mark('piano', pn([0, 3.4, 6.2]), 2.6+pi)
    r.box(pn.at(0, 1.5, 6.4), 2.6, .4, 1.1, .1, 'poly', '1a1a1d', tex='ph:Leather026:2:0:.1'); [r.block(pn.at(sx*1.1, .65, 6.4+sz*.4), .12, 1.3, .12, 'steel', '101113', skip='tb') for sx in (-1, 1) for sz in (-1, 1)]
    r.spot((7.5, H-.6, -1), (10.8, 3, -4.6), 'fff0d8', 420, 24, .7); r.spot((14, H-.6, -8), (10.4, 3, -4.6), 'ffcf9a', 260, 26, .8)
    ring = [(10.4+2.8*math.cos(t)*(1+.35*(k % 2)), -4.2+2.8*math.sin(t)*(1+.35*(k % 2)), .55*math.sin(k*1.9)) for k, t in enumerate(np.linspace(0, 2*pi, 13)[:-1])]; lamps(r, ring, 11.4, H, rad=.34, power=4.2)
    # ---- green in the corners, pictures over the left wall
    for x, z, h_ in ((-29.6, 4.6, 7.2), (30, -17.4, 6.4), (18.4, 17.4, 6.6), (-29.6, -17.4, 6.4)): r.thing(piece('tree1' if h_ > 7 else 'tree2'), O.at(x, 0, z, RY(x)), 5200, scale=h_/7.5, dens=1.1); r.solid(O.at(x, 1.4, z), 2.4, 2.8, 2.4)
    LF = Frame((-W/2, 0, 0), RY(pi/2))
    def art(seed, c):
        q = np.random.default_rng(seed); im = np.ones((300, 440, 3))*hexc(c[0]); 
        for i in range(7): cv2.circle(im, (int(q.uniform(0, 440)), int(q.uniform(60, 300))), int(q.uniform(30, 120)), tuple(float(v) for v in hexc(c[1+i % (len(c)-1)])), -1, cv2.LINE_AA)
        cv2.rectangle(im, (0, 215), (440, 300), tuple(float(v) for v in hexc(c[1])*.6), -1); return cv2.GaussianBlur(im, (0, 0), .8)
    for x, c, s_ in ((-9.5, ['1f3a44', 'd9a441', 'c9582e', 'e9d9b0'], 4), (0, ['3a1420', 'c9a052', '7a2b3a', 'efe0c4'], 9), (9.5, ['20302a', 'e0b060', '3f6b58', 'f0e4c8'], 14)):
        frame(r, LF.at(x, 7.4, .1), 6.6, 4.5, art(s_, c), col=BRASS, mat='steel', d=.2, b=.18, dens=1.2); r.spot(LF([x, H-1, 4.4]), LF([x, 7.3, 0]), 'ffe6c4', 150, 28, .7)
    windowwall(r, W, H, -D/2+.3); r.flat(O.at(0, 0, 0), .01, .01, 'steel', 'ffffff')
    for x in np.arange(-24, 25, 16): r.panel(Frame((x, H-.9, -9.5), DN(O).R), 12, 12, 'ffd9a8', .5, show=False)
    shell(r, W, D, H)
    for p, rg in (((-20, 9, -8), 26), ((0, 9, -8), 26), ((20, 9, -6), 26), ((-14, 9, 10), 26), ((12, 9, 11), 24)): r.bulb(p, 'ffd6a0', rg, .55)
    for x in (-22, -6, 10, 24): # an even warm light from the ceiling: people want to see each other
        for z in (-10, 4): r.panel(Frame((x, H-1.0, z), DN(O).R), 9, 7, 'ffecd6', 1.9, show=False)
    for q in r.lights: q['c'] *= 2.1
    r.sky = (.02, .03, .05); print('seats', seats); return r
if __name__ == '__main__':
    r = build()
    if quick: r.bake(dens=11, pages=4, rays=36, bounces=2, expo=1.5)
    else: r.bake(dens=23, pages=8, rays=100, bounces=3, mul=2, expo=1.5)
    r.out(); A = [((26, 6.4, 17), (-16, 4.6, -12), 80), ((-2, 6, 3), (-18, 5, 19), 80), ((-28, 6, -2), (24, 4.4, 2), 80), ((-6, 6, 4), (12, 4.5, -8), 76)]; v = [r.view(a, b, f, 960, 600) for a, b, f in A]; cv2.imwrite('/home/claude/rooms/out/aurora.png', np.vstack([np.hstack(v[:2]), np.hstack(v[2:])])[..., ::-1])
