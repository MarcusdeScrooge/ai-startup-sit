"""KYOTO RESIDENCE: a quiet flat with paper walls, a raked garden and a cedar bath. 64 x 40 x 15, glass to -z"""
from duplex import *
quick = '--quick' in sys.argv; CED = 'ph:Wood067:8:0:.3'; CEV = 'ph:Wood067:8:1.5708:.3'
def shoji(r, F, w, h, nx, ny, lit=1.15, wood='3a271a', solid=True): # paper that glows, dark lattice on both sides
    r.block(F.at(0, h/2, 0), w, h, .06, 'poly', 'f6eeda', dens=.9); r.P[-1]['emt'] = lit; [q.__setitem__('emt', lit) for q in r.P[-6:]]
    for s in (-1, 1):
        for x in np.linspace(-w/2, w/2, nx+1): r.block(F.at(x*(1-.12/w), h/2, s*.07), .13 if abs(abs(x)-w/2) < .01 else .07, h, .08, 'wood', wood, skip='tb', dens=.6)
        for y in np.linspace(.08, h-.08, ny+1): r.block(F.at(0, y, s*.07), w, .13 if y < .1 or y > h-.1 else .07, .08, 'wood', wood, skip='rl', dens=.6)
    if solid: r.solid(F.at(0, h/2, 0), w, h, .4)
def lantern(r, x, z, y, H, w=1.5, h=1.9, p=13.):
    r.tube(np.array([[x, H, z], [x, y+h/2, z]]), .02, 'steel', '1a1a1a', n=5, round=False, dens=.3); a = [(.0, -h/2), (w*.32, -h/2), (w*.5, -h*.3), (w*.54, 0), (w*.5, h*.3), (w*.32, h/2), (0, h/2)]; r.lathe(UPZ(Frame((x, y, z))), a, 'poly', 'fbeed2', n=20, dens=1.0); r.P[-1]['em'] = lin(hexc('ffe6bd'))*1.9
    for k in np.linspace(-.42, .42, 7): R_ = w*(.54-.5*abs(k)**2.2); r.lathe(UPZ(Frame((x, y+k*h, z))), [(R_, 0), (R_+.02, .02), (R_, .04)], 'wood', '6a4a2c', n=20, dens=.4)
    r.globe((x, y, z), 'ffdfae', p, w*.56)
def tatami(r, F, nx, nz, s=6.): # mats 1:2 with dark borders
    def t(X, Y, c, w, h): x = X*c['W']; y = Y*c['H']; im = np.ones((h, w, 3))*hexc('b9ad74'); im *= (1+.09*np.sin(y*46)+.05*nsample(x, y, .7, 5, .1))[..., None]; im[(np.minimum(x, c['W']-x) < .16)] = hexc('2a3a30'); return np.clip(im, 0, 1)
    k = 0
    for i in range(nx):
        for j in range(nz): r.flat(UP(F.at((i-(nx-1)/2)*s/2, .0, (j-(nz-1)/2)*s)), s/2-.03, s-.03, 'poly', 'b9ad74', tex=t, dens=1.0)
def rock(r, F, s, seed, col='6f6d68'):
    q = np.random.default_rng(seed); n, m = 18, 10; th = np.linspace(0, 2*pi, n+1); ph = np.linspace(0.02, pi/2+.35, m); a = q.uniform(0, 6.28, 5); R_ = lambda t, p: 1+.16*np.sin(2*t+a[0])+.12*np.sin(3*t+a[1]+2*p)+.09*np.sin(5*t+a[2]-3*p)+.08*np.cos(4*p+a[3])
    r.add(np.array([F(np.stack([np.cos(th)*np.sin(p)*R_(th, p)*s, np.cos(p)*R_(th*0, p)*s*.8+.0*th, np.sin(th)*np.sin(p)*R_(th, p)*s*.8], 1)) for p in ph]), 'poly', col, out=F([0, s*30, 0]), tex='ph:Concrete034:3:0:.3', dens=1.1, crease=70)
def pine(r, F, h=6., seed=2): # a bonsai: bent trunk and flat clouds of needles
    q = np.random.default_rng(seed); t = np.linspace(0, 1, 9); P = np.stack([.9*np.sin(t*4.1)*h*.14, t*h*.8, .5*np.sin(t*3+1)*h*.1], 1); r.tube(F(P), .26, 'wood', '4a3526', n=9, dens=.9)
    for i, (k, a, L) in enumerate(((3, .4, 1.9), (4, 2.7, 2.1), (5, 4.4, 1.7), (6, 1.4, 1.7), (7, 3.5, 1.4), (8, 0, .3))):
        e = P[k]+np.array([math.cos(a)*L, .35, math.sin(a)*L]); r.tube(F(np.stack([P[k], (P[k]+e)/2+[0, .2, 0], e])), .09, 'wood', '4a3526', n=6, dens=.6); rr = (1.5, 1.6, 1.35, 1.3, 1.15, 1.2)[i]
        for j in range(3): c = e+np.array([q.uniform(-.5, .5), .12*j, q.uniform(-.5, .5)]); th = np.linspace(0, 2*pi, 15); rows = [F(c+np.stack([np.cos(th)*x*rr*(1+.14*np.sin(5*th+j)), np.full(15, y), np.sin(th)*x*rr*(1+.14*np.sin(5*th+j))], 1)) for x, y in ((1., 0), (.92, .28), (.6, .5), (.02, .6))]; r.add(np.array(rows), 'poly', ['35522e', '3f6236', '2c4728'][j], out=F(c+[0, 40, 0]), dens=1.0, crease=60); r.add(np.array([rows[0], np.repeat(F(c-[0, .08, 0])[None], 15, 0)]), 'poly', '1f321c', out=F(c-[0, 40, 0]), dens=.5)
def build():
    W, D, H = 64., 40., 15.; r = Room('room_kyoto', eye=(0, 6, 0)); PL = 1.0
    wood_floor(r, W, D, '6a5240', tex='ph:Wood067:9:0:.25'); r.flat(DN(O.at(0, H, 0)), W, D, 'poly', 'd8cbb2', dens=.5)
    for x in np.arange(-31.5, 32, 1.05): r.block(O.at(x, H-.55, 0), .34, .5, D, 'wood', '7a5a3c', tex=CEV, skip='tfk', dens=.42)
    for z in (-13, 0, 13): r.block(O.at(0, H-1.05, z), W, .6, .7, 'wood', '3a271a', skip='rl', tex=CED, dens=.6)
    for k, (F, L) in enumerate(((Frame((0, 0, D/2), RY(pi)), W), (Frame((-W/2, 0, 0), RY(pi/2)), D), (Frame((W/2, 0, 0), RY(-pi/2)), D))):
        r.flat(F.at(0, H/2, 0), L, H, 'poly', 'd9ccb0', tex='ph:Concrete034:9:0:.15', dens=.8); [r.block(F.at(0, y, .08), L, .42, .18, 'wood', '3a271a', skip='kb' if y < 1 else 'k', dens=.5) for y in (.22, 10.4)]
        for x in np.linspace(-L/2, L/2, int(L/8)+1): r.block(F.at(x, H/2, .1), .6, H, .22, 'wood', '3a271a', skip='ktb', dens=.5)
    # ---- the raised room with mats, left; paper walls round it
    P = O.at(-20.5, 0, -7); r.block(P.at(0, PL/2, 0), 22, PL, 25, 'wood', '7a5a3c', tex=CED, skip='bk', dens=.9); r.solid(P.at(0, PL/2, 0), 22, PL, 25); r.block(P.at(12, PL/4, 0), 2, PL/2, 8, 'wood', '6a4a30', tex=CED, skip='bl'); r.solid(P.at(12, PL/4, 0), 2, PL/2, 8); tatami(r, P.at(0, PL+.03, 0), 7, 4)
    for z in (-9.1, 9.1): shoji(r, Frame(P([10.8, PL, z]), RY(pi/2)), 6.2, 9.4, 4, 6)
    shoji(r, P.at(-7.3, PL, 12.3), 7., 9.4, 4, 6); shoji(r, P.at(7.3, PL, 12.3), 7., 9.4, 4, 6)
    for z in (-12.3, -5.9, 5.9, 12.3): r.block(P.at(10.8, PL+5.2, z), .5, 10.4, .5, 'wood', '3a271a', skip='tb', dens=.7)
    r.block(P.at(10.8, PL+9.7, 0), .5, .5, 25, 'wood', '3a271a', dens=.6); r.block(P.at(0, PL+9.7, 12.3), 22, .5, .5, 'wood', '3a271a', dens=.6)
    T = P.at(0, PL, -2.4); r.box(T.at(0, 1.28, 0), 7.4, .24, 4.2, .06, 'wood', '3a2418', tex=CED, dens=1.3); [r.block(T.at(sx*3.1, .58, sz*1.6), .34, 1.16, .34, 'wood', '3a2418', skip='tb') for sx in (-1, 1) for sz in (-1, 1)]; r.solid(T.at(0, .7, 0), 7.4, 1.4, 4.2); seats = 0
    for x, z, a in ((-2., 3.1, pi), (2., 3.1, pi), (-2., -3.1, 0), (2., -3.1, 0), (-5., 0, pi/2), (5., 0, -pi/2)): c = T.at(x, .18, z, RY(a)); r.box(c, 2.3, .36, 2.3, .16, 'poly', '7a2b2a' if (x+z) % 2 > .9 else '2f3f55', tex='ph:Fabric066:1.2:0:0', q=3); seats += 1; r.mark(f'seat{seats}', c([0, .55, 0]), a+pi)
    r.lathe(UPZ(T.at(-.4, 1.4, 0)), [(0, 0), (.42, 0), (.56, .3), (.44, .62), (.3, .68), (0, .7)], 'poly', '22262a', n=20, dens=1.4); r.tube(T(np.array([[.1, 1.75, 0], [.42, 1.95, 0], [.5, 2.05, 0]])), .06, 'poly', '22262a', n=7); [r.lathe(UPZ(T.at(x, 1.4, z)), [(.0, .02), (.14, .02), (.2, .3), (.18, .3), (.12, .06), (0, .06)], 'poly', 'c9d2c4', n=14, dens=1.6) for x, z in ((-2, 1.3), (2, 1.3), (-2, -1.3), (2, -1.3), (1.0, .6))]
    # the alcove on the left wall: scroll, a branch
    AL = Frame((-W/2, PL, -2.4), RY(pi/2)); r.block(AL.at(0, .35, 1.1), 9, .5, 2., 'wood', '3a2418', tex=CED, skip='kb'); r.flat(AL.at(0, 5., .1), 9, 8.8, 'poly', '9fa58a', dens=.8)
    im = np.ones((640, 260, 3))*hexc('efe6cf'); q = np.random.default_rng(3); cv2.circle(im, (165, 150), 46, tuple(float(v) for v in hexc('b5382c')), -1, cv2.LINE_AA)
    for k, (y, c) in enumerate(((330, '8f9a98'), (400, '5f6d6c'), (480, '36403f'))): xs_ = np.arange(261); ys = y+np.sum([28/(j+1)*np.sin(xs_*(.012+.013*j)*(1+.2*k)+q.uniform(0, 6)) for j in range(4)], 0); cv2.fillPoly(im, [np.int32(np.r_[np.c_[xs_, ys], [[260, y+110], [0, y+110]]])], tuple(float(v) for v in hexc(c)), cv2.LINE_AA); im[y+40:y+120] = im[y+40:y+120]*.55+hexc('efe6cf')*.45
    r.block(AL.at(0, 5.4, .16), 2.9, 6.9, .06, 'poly', '8a7a50', skip='k'); r.flat(AL.at(0, 5.4, .2), 2.4, 5.9, 'poly', 'ffffff', tex=image(im), dens=1.5); r.lathe(UPZ(AL.at(2.8, .6, 1.1)), [(0, 0), (.5, 0), (.62, .5), (.3, 1.0), (.34, 1.1)], 'poly', '2b3a3f', n=18, dens=1.2)
    for a_, L in ((.3, 3.4), (-.5, 2.6), (.9, 2.2)): Q = AL([2.8, 1.6, 1.1]); e = AL([2.8+math.sin(a_)*L, 1.6+L, 1.3]); m_ = (Q+e)/2+[0, .3, .1]; r.tube(np.array([Q, m_, e]), .035, 'wood', '3a2a20', n=5, dens=.5); [r.lathe(Frame(Q+(e-Q)*k_+[0, .1, 0], look(np.zeros(3), unit(np.array([.8, .4, .3]))).R), [(0, .06), (.18, .02), (.2, 0), (0, -.03)], 'poly', 'f0b9c0', n=8, dens=1.2) for k_ in (.45, .62, .8, .95)]
    r.spot(AL([0, 9.3, 3.4]), AL([0, 5.2, 0]), 'ffe6c0', 240, 34, .8); [lantern(r, x, z, 10.2, H-1, 1.9, 2.3, 15) for x, z in ((-25.5, -12.4), (-15.5, -12.4))]; lantern(r, -20.5, -9.4, 11., H-1, 2.6, 1.7, 22)
    # ---- the garden of gravel between the rooms: three rocks, moss, a pine
    G = O.at(1.5, 0, -9.6); r.ring(UP(G.at(0, .0, 0)), 15.4, 13.4, .3, [(.35, 0), (.35, .5), (-.35, .5), (-.35, 0)], 'poly', '3a3c3e', q=3, tex='ph:Concrete034:4:0:.2'); C_ = [(-3.4, 1.6, 2.1), (3.6, -2.4, 2.6)]
    def gravel(X, Y, c, w, h):
        x, y = (X-.5)*15., (Y-.5)*13.; d = np.min([np.hypot((x-a)*(.8), y-b)-s for a, b, s in C_], 0); v = np.where(d < 2.4, np.sin(d*8.5), np.sin(y*8.5)); return np.clip(np.ones((h, w, 3))*hexc('d9d5c9')*(1+.13*v+.10*nsample(x, y, .12, 7, .1))[..., None], 0, 1)
    r.flat(UP(G.at(0, .22, 0)), 15, 13, 'poly', 'd9d5c9', tex=gravel, dens=1.4); r.solid(G.at(0, .2, 0), 15.6, .5, 13.6)
    for (x, z, s), sd in zip(((-3.4, -1.6, 1.25), (-5.0, -.6, .7), (3.6, 2.4, 1.7), (5.5, 3.4, .8), (1.9, 3.6, .55)), (1, 2, 3, 4, 5)): rock(r, G.at(x, .2, z), s, sd); r.solid(G.at(x, s*.5, z), s*1.5, s, s*1.3)
    for x, z, s in ((-3.6, -1.3, 1.9), (3.9, 2.6, 2.4)): th = np.linspace(0, 2*pi, 25); r.add(np.array([G(np.stack([x+np.cos(th)*s*q_*(1+.1*np.sin(3*th)), np.full(25, y), z+np.sin(th)*s*.85*q_], 1)) for q_, y in ((1., .22), (.9, .36), (.02, .46))]), 'poly', '5a7a3c', out=G([x, 40, z]), tex='ph:Carpet012:2:0:.0', dens=1.1)
    pine(r, G.at(.4, .3, -2.6), 7.2); r.solid(G.at(.4, 2, -2.6), 1, 4, 1); r.spot(G([-5, 13, 5]), G([0, 2, -1.6]), 'fff0d8', 520, 34, .8); r.lathe(UPZ(G.at(6.4, .25, -4.8)), [(.7, 0), (.6, .3), (.28, .5), (.28, 1.6), (.7, 1.8), (.7, 2.0), (.45, 2.1), (.45, 2.8), (1.0, 3.0), (.2, 3.5), (0, 3.7)], 'poly', '8d8b84', n=6, tex='ph:Concrete034:3:0:.2', dens=1.1, crease=20); r.globe(G([6.4, 2.75, -4.8]), 'ffc27a', 5, .3)
    # ---- cedar bath and bed at the right, behind paper
    B_ = O.at(24.4, 0, 8.6, RY(-pi/2)); bed(r, B_, 7.2, 7.8, head='6a4a30', cover='e9e2d2', accent='34485a', hh=2.6); r.flat(UP(O.at(22.6, .05, 8.6)), 14, 13, 'poly', 'c9bd9a', tex='ph:Carpet012:3:0:.1', dens=.8); [night(r, B_.at(s*5.2, 0, -3.2), col='4a3222') for s in (-1, 1)]
    for z in (0.4, 16.8): shoji(r, O.at(26.6 if z < 5 else 26.6, 0, z), 10.4, 9.8, 6, 6)
    BT = O.at(24.4, 0, -11.4); r.flat(UP(O.at(24, .03, -10.4)), 16, 18.6, 'poly', '3a3c3e', tex='ph:Marble006:6:0:.3', dens=.9)
    for s, F, L in ((1, BT.at(0, 0, 2.6), 9.2), (-1, BT.at(0, 0, -2.6), 9.2), (1, BT.at(4.6, 0, 0, RY(pi/2)), 5.2), (-1, BT.at(-4.6, 0, 0, RY(pi/2)), 5.2)): r.box(F.at(0, 1.5, 0), L+.4, 3., .42, .05, 'wood', 'b08658', tex=CED, dens=1.1)
    r.flat(UP(BT.at(0, 2.45, 0)), 8.9, 4.9, 'poly', '8fc4c0', dens=.8); r.solid(BT.at(0, 1.5, 0), 9.8, 3, 5.8); r.block(BT.at(-6., .7, .6), 2.2, 1.4, 3.4, 'wood', 'b08658', tex=CED, skip='b'); r.solid(BT.at(-6, .7, .6), 2.2, 1.4, 3.4); [r.lathe(UPZ(BT.at(-6, 1.4, z)), [(0, 0), (.4, 0), (.46, .6), (.4, .6), (.36, .06), (0, .06)], 'wood', 'c49a68', n=16, dens=1.2) for z in (0, 1.3)]
    for i in range(3): r.box(BT.at(5.9, .35+i*.34, 2.6), 1.6, .3, 1.1, .12, 'poly', ['efe9dd', '8a9a8c', 'efe9dd'][i], tex='ph:Fabric066:.8:0:0', q=3)
    [lantern(r, x, z, 9.6, H-1, 1.4, 2., 12) for x, z in ((20, -6.4), (29, -6.4), (20.4, 13.6))]
    # ---- kitchen, black and quiet, along the back wall
    K = Frame((-17, 0, D/2), RY(pi)); r.block(K.at(0, 5, 1.1), 22, 10, 2.1, 'wood', '221d1a', tex=CEV, skip='kb', dens=.8); r.solid(K.at(0, 5, 1.1), 22, 10, 2.1); r.block(K.at(0, 5.1, 2.17), 13, 3.2, .1, 'poly', 'c9bfa8', skip='k', tex='ph:Concrete034:5:0:.2'); r.box(K.at(0, 3.3, 2.5), 13.4, .2, 1.6, .03, 'poly', '3a3c3e', tex=mar); r.panel(Frame(K([0, 6.6, 2.5]), K.R @ RX(pi/2)), 12.6, .16, 'ffdfae', 12)
    for i, c in enumerate(('22262a', 'c9d2c4', '7a5a3c', 'c9d2c4', '22262a')): r.lathe(UPZ(K.at(-4.4+i*.95, 3.42, 2.4)), [(0, 0), (.24, 0), (.32, .28), (.28, .5+.1*(i % 3)), (.2, .52)], 'poly', c, n=14, dens=1.1)
    I = O.at(-17, 0, 11.8); r.box(I.at(0, 1.6, 0), 11, 3.2, 2.6, .04, 'wood', '2a2320', tex=CEV, skip='b'); r.box(I.at(0, 3.28, -.4), 12, .18, 3.8, .04, 'wood', '9a7448', tex=CED, dens=1.3); r.solid(I.at(0, 1.7, -.2), 12, 3.4, 3.2)
    for i in range(4): c = I.at(-4.2+i*2.8, 0, -2.9); r.box(c.at(0, 2.5, 0), 1.6, .28, 1.4, .08, 'wood', '7a5a3c', tex=CED); [r.tube(np.array([c([sx*.6, 2.4, sz*.5]), c([sx*.74, 0, sz*.62])]), .07, 'wood', '4a3222', n=6, round=False) for sx in (-1, 1) for sz in (-1, 1)]; r.solid(c.at(0, 1.3, 0), 1.5, 2.6, 1.4); r.mark(f'stool{i+1}', c([0, 2.9, 0]), pi)
    [lantern(r, -17+x, 11.6, 9.4, H-1, 1.2, 1.6, 9) for x in (-3.6, 0, 3.6)]
    LF = Frame((4.6, 0, D/2), RY(pi)); liftdoor(r, LF, frame='221d1a', leaf='6a5a48'); r.mark('lift', LF([0, 4.4, .6])); r.mark('bylift', (4.6, 3.2, 13), 0.); DR = Frame((-3.6, 0, D/2), RY(pi)); r.box(DR.at(0, 5., .2), 5., 10, .3, .03, 'wood', '5a3e28', tex=CEV, skip='kb'); [r.block(DR.at(0, y, .38), 4.6, .1, .06, 'wood', '2a1c13', skip='k') for y in np.arange(1, 9.6, 1.1)]; r.block(DR.at(1.9, 4.8, .42), .12, 1.6, .14, 'steel', '1a1a1a'); r.mark('out', DR([0, 4.4, .7])); r.mark('in', (.4, 3.2, 12.4), 0.)
    for x, z in ((0, 15), (0, 5.5), (13, 13)): lantern(r, x, z, 10.6, H-1, 1.5, 2.1, 14)
    r.mark('wardrobe', (13.4, 3.2, 18.4), pi); WA = Frame((13.4, 0, D/2), RY(pi)); r.block(WA.at(0, 4.9, .9), 8.6, 9.8, 1.7, 'wood', '6a4a30', tex=CEV, skip='kb', dens=.9); r.solid(WA.at(0, 4.9, .9), 8.6, 9.8, 1.7); [r.block(WA.at(x, 4.9, 1.77), .06, 9.4, .03, 'poly', '1f140d', skip='k') for x in (-2.15, 0, 2.15)]
    for x in (-24, -8, 8, 24):
        for z in (-11, 8): r.panel(Frame((x, H-1.2, z), DN(O).R), 10, 8, 'fff0d8', 2.7, show=False)
    windowwall(r, W, H, -D/2+.3, frame='2a1d14'); shell(r, W, D, H)
    for p, rg in (((-20, 9, -7), 26), ((2, 9, -8), 26), ((24, 9, -6), 24), ((22, 9, 9), 24), ((-10, 9, 13), 26)): r.bulb(p, 'ffe6c4', rg, .5)
    r.sky = (.10, .12, .16); return r
if __name__ == '__main__':
    r = build()
    if quick: r.bake(dens=10, pages=4, rays=30, bounces=2, expo=1.4)
    else: r.bake(dens=22, pages=8, rays=90, bounces=3, mul=2, expo=1.4)
    r.out(); A = [((14, 6.4, 16), (-18, 4, -10), 82), ((-6, 6, 4), (-32, 5, -6), 78), ((-4, 6.6, 6), (18, 4, -14), 82), ((14, 6.4, -2), (28, 4, 14), 80)]; v = [r.view(a, b, f, 960, 600) for a, b, f in A]; cv2.imwrite('/home/claude/rooms/out/kyoto.png', np.vstack([np.hstack(v[i:i+2]) for i in (0, 2)])[..., ::-1])
