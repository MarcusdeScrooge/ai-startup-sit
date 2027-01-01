"""R171: CAYO SOLARA, the far island: a beach hut one walks into, the open terminal with its tower, a bar for juice, loungers; and JETLINE, the hall of the private jets at LIBERTY FIELD.
python3 solara.py hut|terminal|bar|set|hall [--quick]. Origin: the middle on the ground, +z is the front (the sea, the apron)."""
from fronts import *
import fronts
def finish(r, name, cam, **k): fronts.finish(r, name, (cam*4)[:4], **k)
WH, SAND, TEAL, WOOD, DK, AM, CR = 'f3efe6', 'e6d6b4', '2f9a97', 'a9744a', '2a2420', 'f2a32c', 'f4f1e8'
def word(w, h, bg, items): return image(words(w, h, bg, items))
def straw(su, sv): # thatch: thin stalks that run down the slope (v), in courses
    def f(X, Y, c, w, h):
        u, v = X*su, Y*sv; im = np.ones((h, w, 3))*hexc('b08a52'); a = nsample(u*9, v*.9, 1., 5, .5); b = nsample(u*22, v*1.6, 1., 9, .5); row = (v/1.5) % 1; im *= (1+.30*a+.26*b)[..., None]; im *= (.62+.38*np.clip(row*3.2, 0, 1))[..., None]; im[..., 0] *= 1.03; return np.clip(im, 0, 1)
    return f
def slope(r, a, b, c, d, dens=.9): # a quad roof plane: a, b below (left, right), c, d above (right, left); seen from both sides
    a, b, c, d = (np.array(q, float) for q in (a, b, c, d)); X = (b-a)/np.linalg.norm(b-a); up = (d+c)/2-(a+b)/2; h = np.linalg.norm(up-X*(up@X)); Y = (up-X*(up@X))/h; Z = np.cross(X, Y); w = np.linalg.norm(b-a); m = (a+b)/2
    loc = lambda q: np.array([(q-m)@X, (q-m)@Y-h/2]); F = Frame(m+Y*h/2, np.stack([X, Y, Z], 1)); P = np.array([loc(a), loc(b), loc(c), loc(d)]); tx = straw(w, h)
    for s in (1, -1):
        T = [(0, 1, 2), (0, 2, 3)]; v = np.array([F([p[0], p[1], .16 if s > 0 else -.02]) for p in P]); n = np.tile(Z*s, (4, 1)); r.rawmesh(v, np.array([t if s > 0 else t[::-1] for t in T]), n, 'poly', 'b08a52' if s > 0 else '8a6a40', color=None, tex=None, dens=dens) if s < 0 else r.solidpoly(Frame(F([0, 0, .1]), F.R), earcut([tuple(q) for q in P]), [P], .12, 'poly', 'b08a52', tex=lambda X_, Y_, c_, w_, h_: tx(X_, 1-Y_, c_, w_, h_), dens=dens)
def eaves(r, a, b, n=26, L=.9, seed=1): # a fringe of stalks under the edge
    g = np.random.default_rng(seed); a, b = np.array(a, float), np.array(b, float); d = b-a; l = np.linalg.norm(d); X = d/l; k = max(3, int(l/.55))
    for i in range(k): p = a+d*(i+.5)/k; h = L*g.uniform(.5, 1.1); Z = np.cross(X, [0, 1, 0]); R = np.stack([X, [0, 1, 0], Z], 1); r.block(Frame(p+[0, -h/2+.1, 0], R @ RX(g.uniform(-.12, .12))), .56, h, .10, 'poly', ('a8824c', 'b9935a', '9a7643')[i % 3], skip='tb', dens=.8)
def hip(r, w, d, y0, y1, ridge, over=2.4, fringe=True): # a hipped roof over w x d, its ridge along x
    W, D = w/2+over, d/2+over; k = ridge/2; A, B, C_, E = (-W, y0, D), (W, y0, D), (W, y0, -D), (-W, y0, -D); R1, R2 = (-k, y1, 0), (k, y1, 0)
    slope(r, A, B, R2, R1); slope(r, C_, E, R1, R2); slope(r, B, C_, R2, R2); slope(r, E, A, R1, R1)
    if fringe: [eaves(r, p, q, seed=i) for i, (p, q) in enumerate(((A, B), (B, C_), (C_, E), (E, A)))]
    r.box(O.at(0, y1+.1, 0), ridge+1.6, .5, .9, .2, 'poly', '8a6a40', q=2, dens=1.)
def post(r, x, y0, y1, z, rad=.28, col='8a5f3c'): r.tube(np.array([[x, y0, z], [x+.03, (y0+y1)/2, z], [x, y1, z]]), rad, 'poly', col, n=9, dens=1., tex=None)
def boards(X, Y, c, w, h): # white boards laid across, a fine shadow between them
    n = 9 if h > 60 else 3; v = (Y*n) % 1; im = np.ones((h, w, 3))*hexc('f1ece0')*(1+.035*nsample(X*3, Y*26, 1., 8, .5))[..., None]; im *= np.where(v < .09, .74, 1.)[..., None]; return np.clip(im, 0, 1)
def hut():
    r = Room('solara_hut', eye=(0, 8, 24)); r.sky = (1.15, 1.18, 1.22); W, D, H = 25., 19., 9.4; Y = 2.6; pl = boards; wd = 'ph:Planks023A:5:0:.05'
    for x in (-11.5, -4, 4, 11.5):
        for z in (-9, -1, 8, 18): r.tube(np.array([[x, -3.5, z], [x, Y-.2, z]]), .42, 'poly', '7a5a3c', n=9, dens=.6)
    r.flat(UP(O.at(0, Y, 5)), W+1, D+11, 'poly', 'c49a6a', tex=wd, dens=1.1); r.flat(DN(O.at(0, Y-.5, 5)), W+1, D+11, 'poly', '6a4c30', dens=.3); r.solid(O.at(0, Y-.25, 5), W+1, .5, D+11) # the floor with its terrace
    for a, w_, d_ in (((0, Y-.25, 5+(D+11)/2), W+1, .2), ((0, Y-.25, 5-(D+11)/2), W+1, .2)): r.block(O.at(*a), w_, .6, d_, 'poly', '8a5f3c', dens=.8)
    for sx in (-1, 1): r.block(O.at(sx*(W+1)/2, Y-.25, 5), .2, .6, D+11, 'poly', '8a5f3c', dens=.6)
    for k in range(4): r.block(O.at(-7.5, Y-.35-k*.65, 20.6+k*1.0), 5.2, .3, 1.1, 'poly', 'b98a5c', tex=wd, dens=1.) # steps to the sand
    S = math.atan2(2.6, 4.2); r.solid(Frame((-7.5, 1.1, 22.3), np.array([[1, 0, 0], [0, np.cos(S), -np.sin(S)], [0, np.sin(S), np.cos(S)]])), 5.2, .3, 5.4)
    for sx in (-1, 1): # walls: white boards, a window with shutters
        F = Frame((sx*W/2, Y+H/2, 0), RY(sx*pi/2)); G = Frame(F([0, 0, -.3]), F.R @ RY(pi))
        for Q, c in ((F, WH), (G, 'efe9dc')):
            for a, b, y0, y1 in ((-D/2, -2.6, 0, H), (2.6, D/2, 0, H), (-2.6, 2.6, 0, 3.2), (-2.6, 2.6, 7.4, H)): r.flat(Q.at((a+b)/2, (y0+y1)/2-H/2, 0), b-a, y1-y0, 'poly', c, tex=pl, dens=1.)
        r.ring(F.at(0, 5.3-H/2, -.15), 5.2, 4.2, .02, [(.2, .3), (.2, -.35), (-.2, -.35), (-.2, .3)], 'poly', 'd9d2c2', q=1, crease=20)
        for q in (-1, 1): L_ = Frame(F([q*3.95, 5.3-H/2, .12]), F.R); r.block(L_, 2.5, 4.3, .16, 'poly', TEAL, dens=1.); [r.block(L_.at(0, -1.7+i*.42, .1), 2.1, .2, .1, 'poly', '3fb0ac', skip='k', dens=1.) for i in range(9)]
        r.solid(Frame((sx*W/2, Y+H/2, 0), O.R), .5, H, D)
    B = Frame((0, Y+H/2, -D/2), RY(pi)); r.flat(B, W, H, 'poly', WH, tex=pl, dens=.8); r.flat(O.at(0, Y+H/2, -D/2+.3), W, H, 'poly', 'efe9dc', tex=pl, dens=1.1); r.solid(O.at(0, Y+H/2, -D/2), W, H, .5)
    for a, b in ((-W/2, -7.4), (7.4, W/2)): # the front: wide open to the sea
        r.flat(O.at((a+b)/2, Y+H/2, D/2), b-a, H, 'poly', WH, tex=pl, dens=1.); r.flat(Frame(((a+b)/2, Y+H/2, D/2-.3), RY(pi)), b-a, H, 'poly', 'efe9dc', tex=pl, dens=1.); r.solid(O.at((a+b)/2, Y+H/2, D/2), b-a, H, .5); r.block(O.at(-7.4 if a < 0 else 7.4, Y+H/2, D/2-.15), .2, H, .5, 'poly', 'd9d2c2', dens=1.)
    r.flat(O.at(0, Y+H-.8, D/2), 14.8, 1.6, 'poly', WH, tex=pl, dens=1.); r.flat(Frame((0, Y+H-.8, D/2-.3), RY(pi)), 14.8, 1.6, 'poly', 'efe9dc', tex=pl, dens=1.); r.flat(DN(O.at(0, Y+H-1.6, D/2-.15)), 14.8, .3, 'poly', 'd9d2c2')
    for x in (-12.2, -4.6, 4.6, 12.2): post(r, x, Y, Y+H-.4, 19.2)
    r.block(O.at(0, Y+H-.3, 19.2), 25.4, .5, .5, 'poly', '8a5f3c', dens=.8); [r.tube(np.array([[sx*12.2, Y+3.2, z] for z in (10, 14.5, 19.2)]), .14, 'poly', '8a5f3c', n=8, dens=.8) for sx in (-1, 1)]; r.tube(np.array([[x, Y+3.2, 19.2] for x in (-3.9, 4, 12.2)]), .14, 'poly', '8a5f3c', n=8, dens=.8)
    for x in np.arange(-3.4, 12.3, 1.3): r.tube(np.array([[x, Y+.1, 19.2], [x, Y+3.2, 19.2]]), .07, 'poly', 'a9744a', n=6, dens=.6)
    r.solid(O.at(4.2, Y+1.6, 19.2), 16.2, 3.2, .4); [r.solid(O.at(sx*12.3, Y+1.6, 14.5), .4, 3.2, 9.6) for sx in (-1, 1)]
    T_ = O.at(0, 0, 5); rr = r # the roof over the house and the terrace
    def sh(p): return (p[0], p[1], p[2]+5)
    W2, D2, y0, y1, k = W/2+2.2, (D+11)/2+1.4, Y+H-.7, Y+H+9.2, 4.5; A, B_, C_, E = sh((-W2, y0, D2)), sh((W2, y0, D2)), sh((W2, y0, -D2)), sh((-W2, y0, -D2)); R1, R2 = sh((0, y1, k)), sh((0, y1, -k))
    slope(r, A, B_, R1, R1); slope(r, C_, E, R2, R2); slope(r, B_, C_, R2, R1); slope(r, E, A, R1, R2); [eaves(r, p, q, seed=i) for i, (p, q) in enumerate(((A, B_), (B_, C_), (C_, E), (E, A)))]; r.box(O.at(0, y1+.05, 5), .9, .5, 2*k+1.4, .2, 'poly', '8a6a40', q=2, dens=1.)
    for z in (-3, 5, 13): r.block(O.at(0, Y+H-.1, z), W+.4, .5, .5, 'poly', '8a5f3c', dens=.7)
    # inside: a bed under a canopy, a rug, a chest, lamps; on the terrace a hammock chair and a table with coconuts
    E_ = O.at(0, Y, -4.2); r.box(E_.at(0, .7, 0), 8.2, 1.2, 9.2, .1, 'wood', WOOD, tex='ph:Wood066:5:0:0', dens=1.2); r.box(E_.at(0, 1.75, .1), 7.8, 1.1, 8.8, .35, 'poly', 'fbfaf6', q=4, dens=1.6); r.box(E_.at(0, 2.2, 2.6), 8.1, .5, 3.6, .2, 'poly', TEAL, q=3, dens=1.6); [r.box(E_.at(x, 2.75, -3.1), 3.2, 1.0, 1.7, .4, 'poly', 'ffffff', q=4, dens=2.) for x in (-1.9, 1.9)]; r.box(E_.at(0, 2.9, -2.2), 2.0, 1.2, .8, .35, 'poly', AM, q=4, dens=2.); r.solid(E_.at(0, 1.3, 0), 8.2, 2.6, 9.2)
    for sx in (-1, 1):
        for z in (-4.5, 4.5): post(r, sx*4.1, Y, Y+7.6, -4.2+z, .13, WOOD)
        for z in (-4.5, 4.5): p = np.array([[sx*(3.8-.5*abs(np.sin(t*9))*.3), Y+7.5-t*5.6, -4.2+z+.18*np.sin(t*14)] for t in np.linspace(0, 1, 16)]); r.tube(p, .24, 'poly', 'f8f6f0', n=8, dens=1.)
    [r.block(O.at(0, Y+7.6, -4.2+z), 8.4, .14, .14, 'wood', WOOD) for z in (-4.5, 4.5)]; [r.block(O.at(sx*4.1, Y+7.6, -4.2), .14, .14, 9.2, 'wood', WOOD) for sx in (-1, 1)]; r.flat(DN(O.at(0, Y+7.5, -4.2)), 8.2, 9, 'poly', 'f8f6f0', dens=.6); r.flat(UP(O.at(0, Y+7.7, -4.2)), 8.2, 9, 'poly', 'f8f6f0', dens=.4)
    rug(r, O.at(0, Y+.02, 4.4), 9, 6, field='d8c6a0', border='2f9a97', line='f3efe6')
    for sx in (-1, 1): N_ = O.at(sx*6.3, Y, -7.6); r.box(N_.at(0, 1.1, 0), 2.2, 2.0, 1.9, .1, 'wood', WOOD, tex='ph:Wood066:3:0:0', q=2, dens=1.6); r.lathe(UPZ(N_.at(0, 2.1, 0)), [(0, 0), (.4, 0), (.3, .5), (.12, .8), (.12, 1.1)], 'poly', 'e9dfc8', n=16, dens=2.); r.lathe(UPZ(N_.at(0, 3.0, 0)), [(.8, 0), (.55, 1.1)], 'poly', 'fff1d0', n=18, dens=2., flip=False) if 0 else r.lathe(UPZ(N_.at(0, 3.0, 0)), [(0, 0), (.8, 0), (.55, 1.1), (0, 1.1)], 'poly', 'fff1d0', n=18, dens=2.); r.P[-1]['em'] = np.array([.9, .7, .42]); r.globe(N_([0, 3.5, 0]), 'ffe0a8', 22); r.bulb(tuple(N_([0, 3.9, .6])), 'ffdca0', 16, .9); r.solid(N_.at(0, 1.1, 0), 2.2, 2.2, 1.9)
    frame(r, O.at(0, Y+6.0, -D/2+.36), 5.4, 3.2, sunset(540, 320), mount=None)
    plant(r, O.at(-10.6, Y, 6.8), 6.0, 5, 'c9a06c', '3f8a3a'); plant(r, O.at(10.4, Y, 12.5), 5.0, 9, 'c9a06c', '3f8a3a')
    t_ = O.at(7.6, Y, 14.6); r.lathe(UPZ(t_), [(0, 0), (1.1, 0), (1.1, .15), (.2, .3), (.2, 2.3), (1.9, 2.4), (1.9, 2.6), (0, 2.6)], 'wood', WOOD, n=22, dens=1.6); r.solid(t_.at(0, 1.3, 0), 2.6, 2.6, 2.6)
    for a in (0, 2.3): q = t_.at(.8*np.cos(a), 3.0, .8*np.sin(a)); r.lathe(UPZ(q), [(0, -.4), (.34, -.3), (.46, 0), (.36, .3), (.3, .32), (.0, .3)], 'poly', '5a8a3a', n=14, dens=2.5); r.tube(np.array([q([.05, .25, 0]), q([.25, 1.0, .1])]), .04, 'poly', 'e8483a', n=6, dens=3)
    for x, rot in ((3.2, .35), (10.6, -.9)): K = O.at(x, Y, 15.2 if x < 5 else 16.2, RY(rot+pi)); r.box(K.at(0, 1.5, 0), 2.6, .3, 2.6, .1, 'poly', 'd8b47a', q=2, dens=1.5); r.box(K.at(0, 2.8, -1.3, RX(.25)), 2.6, 2.8, .25, .1, 'poly', 'd8b47a', q=2, dens=1.5); r.box(K.at(0, 1.8, .1), 2.3, .4, 2.3, .18, 'poly', 'f6f2e8', q=3, dens=1.5); [r.block(K.at(a, .75, b), .18, 1.5, .18, 'wood', WOOD) for a in (-1.1, 1.1) for b in (-1.1, 1.1)]
    r.panel(Frame((0, Y+H-.9, 2), DN(O).R), .1, .1, 'fff0d8', 1, show=False); r.mark('bed', (0, Y+2.4, -2.5)); r.mark('door', (0, Y, 21)); finish(r, 'solara_hut', [((-20, 9, 36), (0, 7, 4), 60), ((0, 8.6, 15), (0, 6, -8), 74), ((30, 14, 30), (0, 8, 4), 56), ((7, 8, 2), (-4, 5, -6), 78)], dens=21, pages=6, rays=100)
def sunset(w, h):
    y = np.linspace(0, 1, h)[:, None]; x = np.linspace(0, 1, w)[None]; sky = np.stack([.98-.25*y*0+0*x, .55+.35*(y)+0*x, .35+.1*y+0*x], 2); sky = np.where((y < .55)[..., None], np.stack([.35+.62*y/.55+0*x, .25+.45*y/.55+0*x, .45+.0*y+0*x], 2), np.stack([.10+.5*np.exp(-((x-.5)/.12)**2)+0*y, .32+.25*np.exp(-((x-.5)/.12)**2)+0*y, .45+0*x+0*y], 2)); d = np.hypot((x-.5)*w/h, y-.5); sky[d < .09] = [1., .85, .5]; return np.clip(sky, 0, 1).astype(np.float32)
def terminal(): # the apron lies at +z; 110 x 44
    r = Room('solara_terminal', eye=(0, 9, 40)); r.sky = (1.15, 1.18, 1.22); W, D = 108., 42.; ter = 'ph:Terrazzo018:6:0:1'
    r.block(O.at(0, .25, 0), W+4, .5, D+6, 'poly', 'efe6d2', tex=ter, skip='b', dens=.6); r.solid(O.at(0, .25, 0), W+4, .5, D+6)
    for x in np.arange(-51, 52, 17):
        for z in (-19, 19): post(r, x, .5, 15.4, z, .6, '8a5f3c'); r.solid(O.at(x, 7, z), 1.3, 14, 1.3); r.lathe(UPZ(O.at(x, .5, z)), [(1.3, 0), (1.3, 1.2), (1.0, 1.6), (0, 1.6)], 'poly', WH, n=18, dens=1.)
    for z in (-19, 0, 19): r.block(O.at(0, 15.6, z), W+2, .8, .8, 'poly', '8a5f3c', dens=.4)
    hip(r, W, D, 15.0, 32., 52., 5., True)
    r.box(O.at(-30, 5.2, -14), 42, 9.4, 11, .4, 'poly', WH, q=3, dens=.7, tex='ph:PaintedPlaster017:8:0:.2'); r.solid(O.at(-30, 5.2, -14), 42, 10, 11) # offices
    for x in (-45, -35, -25, -15): r.box(O.at(x, 5.6, -8.45), 6.2, 4.6, .2, .1, 'poly', '3b6f78', q=1, dens=1.); r.ring(O.at(x, 5.6, -8.3), 6.2, 4.6, .02, [(.2, 0), (.2, .2), (-.2, .2), (-.2, 0)], 'poly', TEAL, q=1, crease=20)
    for i, x in enumerate((8, 20, 32, 44)): # counters
        K = O.at(x, .5, -11); r.box(K.at(0, 1.8, 0), 9, 3.6, 3.2, .15, 'wood', WOOD, tex='ph:Wood066:5:0:.1', q=2, dens=1.1); r.box(K.at(0, 3.7, .1), 9.5, .25, 3.8, .08, 'poly', WH, q=2, dens=1.1); r.box(K.at(-2.4, 4.6, -.6), 2.0, 1.4, .15, .04, 'poly', DK, q=1, dens=1.5); r.solid(K.at(0, 2, 0), 9, 4, 3.2)
        r.box(K.at(0, 8.6, 0), 8.6, 1.9, .3, .08, 'poly', ('e8604a', TEAL, AM, '3a7fc4')[i], q=1, dens=1.2); r.letters(K.at(0, 8.25, .16), ('БИЛЕТЫ', 'РЕЙСЫ', 'БАГАЖ', 'ПРОКАТ')[i], 'Jost:Bold', 1.0, .05, 'poly', CR, track=.08, dens=2.); [r.tube(np.array([K([q, 9.5, 0]), K([q, 14.6, 0])]), .05, 'steel', '8d9298', n=5, dens=.5) for q in (-3.6, 3.6)]
    for x in (-36, -14, 8, 30): # benches
        for z in (4, 9): K = O.at(x, .5, z); r.box(K.at(0, 1.5, 0), 11, .35, 2.4, .1, 'wood', WOOD, tex='ph:Wood066:5:0:.1', q=2, dens=1.); r.box(K.at(0, 2.9, -1.2, RX(.15)), 11, 2.2, .25, .08, 'wood', WOOD, tex='ph:Wood066:5:0:.1', q=2, dens=1.); [r.block(K.at(q, .7, 0), .3, 1.4, 2.2, 'poly', DK) for q in (-4.6, 4.6)]; r.solid(K.at(0, 1, 0), 11, 2, 2.4)
    for x in (-25, 3, 31): # fans
        r.tube(np.array([[x, 24, 2], [x, 14.4, 2]]), .12, 'poly', DK, n=6, dens=.5); [r.box(Frame((x+2.9*np.cos(a), 14.4, 2+2.9*np.sin(a)), RY(-a)), 5.0, .12, 1.0, .05, 'wood', WOOD, q=1, dens=.9) for a in (0, pi/2, pi, 3*pi/2)]; r.globe((x, 13.9, 2), 'ffe8c0', 90); r.lathe(UPZ(O.at(x, 13.6, 2)), [(0, 0), (.6, .2), (.6, .6), (0, .7)], 'poly', 'fff3da', n=14); r.P[-1]['em'] = np.array([1., .85, .6]); r.bulb((x, 12.6, 2), 'ffe2b0', 40, 1.2, night=True)
    for s in (0, 1): G = Frame((0, 0, 0), RY(pi*s)); L_ = r.letters(G.at(0, 16.2, 26.2), 'CAYO SOLARA', 'Jost:Bold', 4.0, .4, 'poly', 'fff3da', side=('poly', 'e8604a'), track=.2, dens=1.); r.P[-1]['em'] = np.array([.55, .42, .22]); [r.block(G.at(x, 15.9, 26.0), .3, 1.4, .3, 'poly', DK) for x in (-16, -5, 5, 16)]
    for x in (-50, 50): plant(r, O.at(x, .5, 14), 7.5, int(x)+60, 'c9a06c', '3f8a3a')
    T = O.at(70, 0, -8); r.lathe(UPZ(T), [(6.2, 0), (5.2, 6), (4.6, 30), (5.0, 40), (7.8, 44), (7.8, 45)], 'poly', WH, n=28, dens=.5); r.lathe(UPZ(T), [(7.4, 45), (8.6, 52.5)], 'poly', '2a4a58', n=28, dens=.6); r.P[-1]['em'] = np.array([.05, .08, .1]); r.lathe(UPZ(T), [(8.6, 52.5), (9.4, 52.6), (9.4, 53.6), (3, 56), (0, 56.4)], 'poly', 'e8604a', n=28, dens=.5); r.lathe(UPZ(T), [(7.9, 45.0), (8.0, 45.9), (7.4, 46)], 'poly', TEAL, n=28, dens=.5); r.tube(np.array([[70, 56, -8], [70, 66, -8]]), .18, 'steel', 'd9dde1', n=6); r.solid(T.at(0, 28, 0), 11, 56, 11) # the tower
    for a in np.linspace(0, 2*pi, 15)[:-1]: r.tube(np.array([[70+7.45*np.cos(a), 45, -8+7.45*np.sin(a)], [70+8.65*np.cos(a), 52.5, -8+8.65*np.sin(a)]]), .14, 'poly', WH, n=6, dens=.6)
    r.mark('ticket', (8, .5, -7)); r.mark('flights', (20, .5, -7)); r.mark('rent', (44, .5, -7)); finish(r, 'solara_terminal', [((-70, 18, 74), (0, 12, 0), 60), ((-46, 7, 14), (20, 8, -8), 72), ((84, 30, 70), (10, 14, 0), 62), ((30, 7, 12), (26, 7, -12), 74)], dens=13, pages=6, rays=81)
def bar(): # a round bar under a cone of straw
    r = Room('solara_bar', eye=(0, 7, 20)); r.sky = (1.15, 1.18, 1.22); r.lathe(UPZ(O), [(0, .35), (15, .35), (15.3, .2), (15.3, 0)], 'poly', 'c49a6a', n=40, dens=.8, tex=None); r.solid(O.at(0, .15, 0), 22, .3, 22)
    n = 10
    for i in range(n): a = 2*pi*i/n; post(r, 10.5*np.cos(a), .3, 10.6, 10.5*np.sin(a), .32)
    N = 20; ro, y0, y1 = 14.2, 9.6, 20.
    for i in range(N): a, b = 2*pi*i/N, 2*pi*(i+1)/N; p = lambda t: (ro*np.cos(t), y0, ro*np.sin(t)); slope(r, p(b), p(a), (0, y1, 0), (0, y1, 0), .9); eaves(r, p(b), p(a), seed=i)
    r.lathe(UPZ(O.at(0, y1-.6, 0)), [(1.2, 0), (.9, .9), (0, 1.3)], 'poly', '8a6a40', n=14)
    def arc(a0, a1, r0, r1, y0_, y1_, col, k=22, **q): # a piece of a ring
        A_ = np.linspace(a0, a1, k); P = np.array([[r1*np.cos(t), r1*np.sin(t)] for t in A_]+[[r0*np.cos(t), r0*np.sin(t)] for t in A_[::-1]]); P = P if .5*np.sum(P[:, 0]*np.roll(P[:, 1], -1)-np.roll(P[:, 0], -1)*P[:, 1]) > 0 else P[::-1]; r.solidpoly(Frame((0, y0_, 0), UP(O).R), earcut([tuple(c) for c in P]), [P], y1_-y0_, 'wood', col, dens=1.2, **q)
    arc(-.2*pi, 1.7*pi-.5, 5.9, 7.0, .35, 3.7, WOOD); arc(-.2*pi, 1.7*pi-.5, 5.6, 7.9, 3.7, 4.0, 'd8b47a')
    for i in range(16): a = -.2*pi+(1.9*pi-.5)*(i+.5)/16; [r.tube(np.array([[7.05*np.cos(a+q*.03), .4, 7.05*np.sin(a+q*.03)], [7.05*np.cos(a+q*.03), 3.7, 7.05*np.sin(a+q*.03)]]), .12, 'poly', ('c9a25e', 'b88f4c')[abs(q) % 2], n=6, dens=.8) for q in range(-4, 5)]
    for i in range(8): a = -.1*pi+i*.72; r.solid(Frame((6.7*np.cos(a), 2, 6.7*np.sin(a)), RY(-a)), 2.0, 4, 4.7)
    for i in range(9): # stools
        a = -.12*pi+i*.63; S = O.at(9.3*np.cos(a), .35, 9.3*np.sin(a)); r.lathe(UPZ(S), [(0, 0), (.75, 0), (.75, .15), (.16, .25), (.16, 2.3), (.9, 2.45), (.95, 2.7), (.8, 2.85), (0, 2.85)], 'wood', WOOD, n=16, dens=1.3)
    C_ = O.at(0, .35, 0); r.lathe(UPZ(C_), [(2.2, 0), (2.2, 3.0), (2.4, 3.0), (2.4, 3.2), (0, 3.2)], 'wood', WOOD, n=24, dens=1.2); r.lathe(UPZ(C_), [(.35, 3.2), (.35, 17)], 'poly', '8a5f3c', n=12, dens=.6); r.solid(C_.at(0, 2, 0), 4.2, 4, 4.2); g = np.random.default_rng(3)
    for y in (3.25, 5.4): # fruit, coconuts, juice in tall glasses
        if y > 4: r.lathe(UPZ(C_.at(0, y-.1, 0)), [(.35, 0), (1.9, 0), (1.9, .15), (.35, .15)], 'wood', WOOD, n=22, dens=1.2)
        for i in range(12):
            a = 2*pi*i/12+y; q = C_.at(1.45*np.cos(a), y+.05, 1.45*np.sin(a)); k = int(g.integers(0, 4))
            if k == 0: r.lathe(UPZ(q), [(0, 0), (.3, .05), (.42, .35), (.32, .68), (0, .74)], 'poly', '6b4a2c', n=12, dens=2.)
            elif k == 1: r.lathe(UPZ(q), [(0, 0), (.22, 0), (.3, 1.0), (.26, 1.0), (.2, .9), (0, .9)], 'poly', ('ff9a3c', 'f25a4a', 'ffd24a')[i % 3], n=12, dens=2.); r.P[-1]['em'] = np.array([.12, .06, .02])
            elif k == 2: r.lathe(UPZ(q), [(0, 0), (.3, .1), (.38, .45), (.28, .9), (0, 1.0)], 'poly', 'd99a2c', n=12, dens=2.); [r.tube(np.array([q([0, .9, 0]), q([.28*np.cos(t), 1.5, .28*np.sin(t)])]), .05, 'poly', '4a8a3a', n=5) for t in (0, 1.3, 2.6, 3.9, 5.2)]
            else: r.lathe(UPZ(q), [(0, 0), (.3, .08), (.36, .34), (.28, .6), (0, .66)], 'poly', ('f2c02c', 'e8603a', '7ab03a')[i % 3], n=12, dens=2.)
    L = []; 
    for i in range(n*3): a = 2*pi*i/(n*3); L.append((10.6*np.cos(a), 8.9-.5*np.sin((i % 3)/3*pi), 10.6*np.sin(a))); r.lathe(UPZ(O.at(*L[-1])), [(0, -.16), (.16, 0), (0, .18)], 'poly', 'ffe6a8', n=8, dens=2.); r.P[-1]['em'] = np.array([1.6, 1.2, .6])
    r.tube(np.array(L+L[:1]), .03, 'poly', DK, n=4, dens=.5); r.globe((0, 8.4, 0), 'ffd9a0', 60); r.bulb((0, 7.6, 0), 'ffd9a0', 30, 1.3, night=True)
    B_ = O.at(0, 8.2, 12.6); r.box(B_, 10.4, 2.4, .35, .12, 'wood', WOOD, tex='ph:Wood066:5:0:.1', q=2, dens=1.4); r.letters(B_.at(0, -.62, .19), 'COCO BAR', 'Jost:Bold', 1.45, .1, 'poly', 'fff3da', track=.1, dens=2.); r.P[-1]['em'] = np.array([.6, .5, .3]); [r.tube(np.array([[x, 9.3, 12.6], [x, 10.4, 12.2]]), .05, 'poly', DK, n=5) for x in (-4, 4)]
    r.mark('order', (7.9*np.cos(pi/2), .4, 7.9*np.sin(pi/2)+1.8)); finish(r, 'solara_bar', [((-16, 9, 30), (0, 7, 0), 54), ((3, 6.5, 15), (0, 5, 0), 66), ((24, 15, 22), (0, 9, 0), 54)], dens=22, pages=4, rays=81)
def chairs(): # two loungers under a parasol
    r = Room('solara_set', eye=(0, 6, 12)); r.sky = (1.2, 1.2, 1.22); N = 10; ro = 5.2; cols = ('f4f1e8', 'e8604a')
    for i in range(N):
        a, b = 2*pi*i/N, 2*pi*(i+1)/N; P = np.array([[0, 9.4, 0], [ro*np.cos(b), 7.6, ro*np.sin(b)], [ro*np.cos(a), 7.6, ro*np.sin(a)]]); n_ = np.cross(P[1]-P[0], P[2]-P[0]); n_ /= np.linalg.norm(n_); n_ = n_ if n_[1] > 0 else -n_
        T = np.array([P]) if np.cross(P[1]-P[0], P[2]-P[0])[1] > 0 else np.array([P[::-1]]); r.mesh(T, np.zeros((1, 3))+hexc(cols[i % 2]), O, 1., 'poly', dens=2.); r.mesh(T[:, ::-1]-[0, .05, 0], np.zeros((1, 3))+hexc(cols[i % 2])*.8, O, 1., 'poly', dens=2.)
        m = (P[1]+P[2])/2; r.block(Frame(m+[0, -.3, 0], RY(-(a+b)/2+pi/2)), 2*ro*np.sin(pi/N), .6, .06, 'poly', cols[i % 2], dens=1.5)
    r.tube(np.array([[0, 0, 0], [0, 9.7, 0]]), .13, 'wood', WOOD, n=10, dens=1.5); r.lathe(UPZ(O), [(0, 0), (1.3, 0), (1.3, .25), (.3, .4), (0, .4)], 'poly', WH, n=18, dens=1.5)
    for sx in (-1, 1):
        K = O.at(sx*3.0, 0, .3, RY(sx*-.06)); r.box(K.at(0, 1.1, .9), 2.3, .22, 5.0, .08, 'wood', WOOD, tex='ph:Wood066:4:0:.1', q=1, dens=1.6); r.box(K.at(0, 2.0, -2.5, RX(.95)), 2.3, .2, 2.7, .08, 'wood', WOOD, q=1, dens=1.6); r.box(K.at(0, 1.35, .9), 2.1, .35, 4.9, .15, 'poly', ('2f9a97', 'f4f1e8')[sx > 0], q=3, dens=2.); r.box(K.at(0, 2.2, -2.38, RX(.95)), 2.1, .32, 2.6, .14, 'poly', ('2f9a97', 'f4f1e8')[sx > 0], q=3, dens=2.); [r.block(K.at(a, .5, b), .2, 1.1, .2, 'wood', WOOD) for a in (-.95, .95) for b in (-1.2, 3.0)]; r.solid(K.at(0, .7, .3), 2.3, 1.5, 6)
    t = O.at(0, 0, 1.6); r.lathe(UPZ(t), [(0, 0), (.1, 0), (.1, 1.5), (.9, 1.55), (.9, 1.7), (0, 1.7)], 'wood', WOOD, n=16, dens=2.); r.lathe(UPZ(t.at(.2, 1.7, 0)), [(0, 0), (.3, .08), (.4, .36), (.3, .62), (0, .6)], 'poly', '5a8a3a', n=12, dens=3.); r.tube(np.array([t([.2, 2.2, 0]), t([.45, 3.0, .1])]), .04, 'poly', 'f2a32c', n=5, dens=3.)
    finish(r, 'solara_set', [((9, 6.5, 13), (0, 3.6, 0), 50), ((-12, 9, 8), (0, 4, 0), 50)], dens=34, pages=1, rays=81)
def hall(): # JETLINE: 460 wide, 140 deep, open to +z
    r = Room('jet_hall', eye=(0, 14, 60)); r.sky = (1.1, 1.1, 1.12); W, D, H = 460., 140., 44.; NV, GL, GY = '131a28', 'c9a860', 'b9bdc2'; con = 'ph:Concrete034:12:0:0'; st = 'ph:CorrugatedSteel005:9:0:0'
    def epoxy(X, Y, c, w, h): x, z = (X-.5)*W, (Y-.5)*D; im = np.ones((h, w, 3))*hexc('c9ccd0')*(1+.03*nsample(x, z, 9., 3, 2.))[..., None]; l = (np.abs((x/46) % 1-.5) > .4985) | (np.abs((z/46.6) % 1-.5) > .4985); im[l] *= .8; return np.clip(im, 0, 1)
    r.flat(UP(O.at(0, .3, 0)), W, D, 'steel', 'c9ccd0', tex=epoxy, dens=.35); r.solid(O.at(0, .1, 0), W, .4, D); r.block(O.at(0, .15, D/2), W, .3, .6, 'poly', AM, dens=.3)
    for (F, w) in ((Frame((0, H/2, -D/2), O.R), W), (Frame((-W/2, H/2, 0), RY(pi/2)), D), (Frame((W/2, H/2, 0), RY(-pi/2)), D)):
        r.flat(F.at(0, -H/2+7, .1), w, 14, 'poly', 'f1f1ee', dens=.35); r.flat(F.at(0, 7, .1), w, H-14, 'steel', 'd9dde1', tex=st, dens=.35); r.block(F.at(0, -H/2+14, .3), w, .5, .5, 'poly', GL, skip='k', dens=.3); r.P[-1]['em'] = np.array([.5, .38, .18]); r.flat(Frame(F([0, 0, -.6]), F.R @ RY(pi)), w, H, 'steel', NV, tex=st, dens=.2)
    r.solid(O.at(0, H/2, -D/2), W, H, 1.4); [r.solid(O.at(sx*W/2, H/2, 0), 1.4, H, D) for sx in (-1, 1)]
    r.flat(DN(O.at(0, H, 0)), W, D, 'steel', '8d949b', tex=st, dens=.25); r.flat(UP(O.at(0, H+1.2, 0)), W+6, D+6, 'steel', '8a9098', dens=.15)
    for x in np.arange(-207, 208, 46): # trusses and light lines
        for y in (H-1, H-5): r.block(O.at(x, y, 0), .7, .7, D, 'steel', '3a4150', dens=.3)
        for i in range(12): z = -D/2+i*D/12; r.tube(np.array([[x, H-5, z], [x, H-1, z+D/24], [x, H-5, z+D/12]]), .2, 'steel', '3a4150', n=5, dens=.3)
    for x in np.arange(-184, 185, 46): r.block(O.at(x, H-5.6, -4), 1.0, .3, D-26, 'poly', 'ffffff', skip='t', dens=.5); r.P[-1]['em'] = np.array([1.5, 1.48, 1.42]); r.panel(Frame((x, H-5.9, -4), DN(O).R), 1.2, D-28, 'fff8ec', 9, show=False)
    for sx in (-1, 1): r.block(O.at(sx*(W/2-4), H/2, D/2-1), 8, H, 2.4, 'steel', NV, dens=.4); r.solid(O.at(sx*(W/2-4), H/2, D/2-1), 8, H, 2.4)
    r.block(O.at(0, H+2, D/2-.5), W+6, 16, 2.6, 'steel', NV, dens=.35); L_ = r.letters(O.at(0, H-2.2, D/2+.9), 'JETLINE', 'Jost:Bold', 8.6, .8, 'poly', 'fff6e0', side=('poly', GL), track=.34, dens=.8); r.P[-1]['em'] = np.array([.9, .78, .5]); r.letters(O.at(112, H-1.4, D/2+.9), 'PRIVATE JETS  •  CHARTER', 'Jost:SemiBold', 2.8, .2, 'poly', GL, track=.12, dens=.8); r.P[-1]['em'] = np.array([.6, .46, .22]); r.letters(O.at(-118, H-1.4, D/2+.9), 'NEW YORK  —  CAYO SOLARA', 'Jost:SemiBold', 2.8, .2, 'poly', GL, track=.12, dens=.8); r.P[-1]['em'] = np.array([.6, .46, .22])
    r.letters(O.at(0, 20, -D/2+.3), 'JETLINE', 'Jost:Bold', 9., .5, 'poly', NV, track=.34, dens=.6)
    for x in (-196, 196): # a lounge at both sides
        chesterfield(r, O.at(x, .3, -58, RY(0)), 12., '2a2f3a'); table(r, O.at(x, .3, -50), 6, 3.2, 1.9); plant(r, O.at(x-11, .3, -60), 8, int(abs(x)), 'e9dfc8'); plant(r, O.at(x+11, .3, -60), 8, int(abs(x))+3, 'e9dfc8'); r.solid(O.at(x, 2, -58), 12, 3.6, 4)
    K = O.at(0, .3, -52); r.box(K.at(0, 2.2, 0), 20, 4.4, 4, .25, 'steel', NV, q=3, dens=1.); r.box(K.at(0, 4.5, 0), 20.8, .3, 4.8, .1, 'poly', 'f1f1ee', q=2, dens=1.); r.letters(K.at(0, 1.6, 2.02), 'JETLINE', 'Jost:Bold', 1.4, .06, 'poly', GL, track=.3, dens=2.); r.P[-1]['em'] = np.array([.5, .4, .2]); r.solid(K.at(0, 2.3, 0), 20, 4.6, 4)
    for x, n in ((-170, 50), (-88, 62), (24, 108), (154, 120)): # where the four stand: a circle of light on the floor
        for s in (-1, 1): r.block(O.at(x+s*n*.5, .33, 6), .5, .08, 92, 'poly', GL, skip='b', dens=.4); r.P[-1]['em'] = np.array([.6, .45, .2])
    for x in (-150, -50, 50, 150): r.bulb((x, 30, 0), 'fff4e2', 60, 1.1, night=True)
    r.mark('desk', (0, .3, -47)); finish(r, 'jet_hall', [((-190, 26, 190), (0, 22, 0), 72), ((-120, 12, 50), (60, 14, -50), 74), ((0, 9, -20), (0, 8, -60), 70), ((260, 60, 220), (0, 20, 0), 66)], dens=5.5, pages=6, rays=64)
if __name__ == '__main__': {'hut': hut, 'terminal': terminal, 'bar': bar, 'set': chairs, 'hall': hall}[[a for a in sys.argv[1:] if a[0] != '-'][0]]()
