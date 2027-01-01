"""Furniture and small things the rooms share. Everything stands on y=0 of its frame, front towards +z."""
from room import *
pi = math.pi
UP = lambda F: Frame(F.p, F.R @ RX(-math.pi/2))   # plane that looks up
DN = lambda F: Frame(F.p, F.R @ RX(math.pi/2))
AW = '/home/claude/assets-wt/assets/upload/models/'
_g = {}
def gun(name, target=1300, paint=None):
    k = (name, target)
    if k not in _g:
        p = AW+f'g59_{name}.glb'; p = p if os.path.exists(p) else AW+f'r85_{name}.glb'; T, C = load(p, target); _g[k] = (T, np.clip(.02+C*.66, 0, 1))
    T, C = _g[k]; C = C.copy()
    if paint is not None: # recolour furniture ('poly','wood') of the weapon: dark parts become this colour
        m = C.max(1) < .165 if paint[0] == 'dark' else (C[:, 0] > C[:, 2]*1.35); C[m] = hexc(paint[1])*np.clip(.80+.20*C[m].mean(1, keepdims=True)/max(C[m].mean() if m.any() else 1, .01), .6, 1.3)
    return T, C
def puthung(r, name, x, y, F, side=1, target=1300, paint=None, scale=1., tilt=0., dens=2.2, pegs=True, z=.16):
    """a weapon hangs flat on the plane of F (z out of the wall), muzzle to the left (side=1) or right"""
    T, C = gun(name, target, paint); q = T.reshape(-1, 3); lo, hi = q.min(0), q.max(0); c = (lo+hi)/2; T = T-[c[0], c[1], c[2]] # muzzle -z, up +y, right +x
    Q = np.stack([T[..., 2]*side, T[..., 1], -T[..., 0]*side], -1)  # a turn, not a mirror
    d = (hi[0]-lo[0])/2*scale; G = F.at(x, y, z+d, RZ(tilt)); r.mesh(Q, C, G, scale, 'poly', dens=dens, crease=22)
    L = (hi[2]-lo[2])*scale
    if pegs:
        for u in (-.28*L, .26*L): r.block(F.at(x+u, y-.02, (z+d)/2), .06, .06, z+d, 'steel', '141414', skip='k')
    return L
def lay(r, name, F, yaw=0., target=1000, paint=None, scale=1., dens=2.6, side=1):
    """a weapon lies on its side on the plane y=0 of F"""
    T, C = gun(name, target, paint); q = T.reshape(-1, 3); c = (q.min(0)+q.max(0))/2; T = T-c; Q = np.stack([-T[..., 2], T[..., 0], -T[..., 1]], -1) if side > 0 else np.stack([T[..., 2], -T[..., 0], -T[..., 1]], -1); lo = Q.reshape(-1, 3)[:, 1].min(); r.mesh(Q-[0, lo, 0], C, F.at(0, .01, 0, RY(yaw)), scale, 'poly', dens=dens, crease=22)
def card(r, F, w, h, text, sub='', col='f2efe6', ink='1c1c1c'):
    im = words(260, int(260*h/w), col, [(text, 130, int(260*h/w*.40), 60, ink, 'Inter:bold')]+([(sub, 130, int(260*h/w*.76), 40, '8a2a1c', 'Inter:bold')] if sub else [])); r.flat(F, w, h, 'poly', col, tex=image(im), dens=2.5)
def track(r, x0, x1, y, z, heads, target, col, power, angle=26, rail='101113', axis='x'):
    """light rail with cylinder heads; target(x) -> point"""
    P = (lambda u: np.array([u, y, z])) if axis == 'x' else (lambda u: np.array([z, y, u])); m = P((x0+x1)/2); r.block(Frame(m, np.eye(3) if axis == 'x' else RY(math.pi/2)), x1-x0, .12, .16, 'steel', rail, skip='', dens=.4)
    for u in heads:
        p = P(u); t = np.asarray(target(u), float); a = p+[0, -.55, 0]; d = unit(t-a); r.tube(np.array([p, a]), .04, 'steel', rail, n=6, round=False, dens=.5); f = look(a-d*.28, d); r.lathe(f, [(.0, 0), (.19, 0), (.2, .03), (.2, .62), (.17, .66), (.15, .60)], 'steel', rail, n=14, dens=.6); g = f.at(0, 0, .585); r.lathe(g, [(.0, 0), (.15, 0)], 'steel', 'ffffff', n=12, dens=.4, out=g([0, 0, 9])); r.P[-1]['em'] = lin(hexc(col))*9; r.P[-1]['cast'] = False
        r.spot(a+d*.42, t, col, power, angle, .6, .1)
def chesterfield(r, F, w=8., leather='4a1f14', d=3.4):
    k = dict(tex=f'ph:Leather033A:3:0:.25'); h = 1.55
    r.box(F.at(0, .72, 0), w-1.0, .85, d-.5, .14, 'poly', leather, **k)
    n = 3 if w > 7 else 2; cw = (w-1.7)/n
    for i in range(n): r.box(F.at(-(w-1.7)/2+cw*(i+.5), 1.42, .2), cw-.03, .62, d-1.0, .2, 'poly', leather, q=3, **k)
    # rolled arms and back
    for sx in (-1, 1):
        r.box(F.at(sx*(w/2-.42), 1.15, 0), .74, 1.7, d-.35, .16, 'poly', leather, **k); G = F.at(sx*(w/2-.38), 2.12, -(d-.35)/2, np.eye(3)); r.lathe(G, [(.0, 0), (.38, .02), (.42, .08), (.42, d-.43), (.38, d-.37), (.30, d-.34), (0, d-.34)], 'poly', leather, n=16, **k)
        r.lathe(F.at(sx*(w/2-.38), 2.12, d/2-.17), [(.0, .02), (.12, .02), (.13, 0)], 'steel', 'b08a3c', n=10)
    B = F.at(0, 1.6, -d/2+.42); r.box(B.at(0, .1, 0), w-1.2, 1.9, .62, .16, 'poly', leather, **k); r.flat(B.at(0, .25, .33, RX(-.10)), w-1.7, 1.35, 'poly', leather, tex='ph:Leather011:2.6:0:.0', dens=1.6)
    G = Frame(B([-(w/2-.72), 1.02, -.04]), B.R @ RY(math.pi/2)); r.lathe(G, [(0, 0), (.4, .02), (.43, .08), (.43, w-1.52), (.4, w-1.46), (0, w-1.44)], 'poly', leather, n=16, **k)
    for sx in (-1, 1):
        for sz in (-1, 1): r.lathe(Frame(F([sx*(w/2-.55), 0, sz*(d/2-.45)]), F.R @ RX(-math.pi/2)), [(0, 0), (.1, 0), (.15, .12), (.13, .3), (0, .31)], 'wood', '24140c', n=10)
    r.solid(F.at(0, 1.1, 0), w, 2.2, d)
def table(r, F, w, d, h, top='ph:Wood067:5:0:.4', col='3b2417', steel='1a1a1c', glass=False):
    r.box(F.at(0, h-.09, 0), w, .18, d, .04, 'wood', col, tex=top); 
    for sx in (-1, 1):
        for sz in (-1, 1): r.block(F.at(sx*(w/2-.2), (h-.18)/2, sz*(d/2-.2)), .14, h-.18, .14, 'steel', steel, skip='tb')
        r.block(F.at(sx*(w/2-.2), .1, 0), .14, .14, d-.5, 'steel', steel, skip='kf')
    r.solid(F.at(0, h/2, 0), w, h, d)
def plant(r, F, h=4.2, seed=3, pot='22252a', leaf='2f5a34'):
    g = np.random.default_rng(seed); r.lathe(UPZ(F), [(0, 0), (.62, 0), (.72, .1), (.80, 1.25), (.74, 1.3), (.70, 1.12), (0, 1.1)], 'poly', pot, n=20, tex='ph:Concrete034:3:0:.2')
    for i in range(26):
        a = i*2.399+g.uniform(-.2, .2); up = g.uniform(.45, 1.); L = h*(.42+.5*up)-.8; lean = g.uniform(.25, .95)*(1.25-up); m = 7; t = np.linspace(0, 1, m); R = np.stack([np.cos(a)*L*(lean*t+.25*t*t), 1.1+L*(t-.28*t**2.4*(1.1-up*.5)), np.sin(a)*L*(lean*t+.25*t*t)], 1); wd = .06+.34*np.sin(np.clip((t-.28)/.72, 0, 1)*math.pi)**.8; s_ = np.array([-np.sin(a), 0, np.cos(a)]); f_ = np.array([np.cos(a), 0, np.sin(a)])
        rows = np.stack([R-s_*wd[:, None]+[0, .05, 0], R, R+s_*wd[:, None]+[0, .05, 0]], 1); c = hexc(leaf)*g.uniform(.75, 1.25); r.add(F(rows), 'poly', c, out=F(R.mean(0)+[0, 30, 0]-f_*4), dens=.7); r.add(F(rows-[0, .015, 0]), 'poly', c*.7, out=F(R.mean(0)-[0, 30, 0]), dens=.4)
    r.solid(F.at(0, .7, 0), 1.5, 1.4, 1.5)
UPZ = lambda F: Frame(F.p, F.R @ RX(-math.pi/2))  # z of the lathe points up
def frame(r, F, w, h, im, col='17120e', mat='wood', d=.12, b=.16, mount=None, dens=1.6):
    """framed picture"""
    r.ring(F, w+b, h+b, .01, [(b/2, 0), (b/2, d), (-b/2, d), (-b/2, .02)], mat, col, q=1, crease=20)
    if mount: r.flat(F.at(0, 0, .02), w, h, 'poly', mount); r.flat(F.at(0, 0, .03), w-.5, h-.5, 'poly', 'ffffff', tex=image(im), dens=dens)
    else: r.flat(F.at(0, 0, .03), w, h, 'poly', 'ffffff', tex=image(im), dens=dens)
def rug(r, F, w, d, field='5a1d1a', border='1c2430', line='c9a86a', seed=1):
    def t(X, Y, c, W, H):
        x, y = (X-.5)*w, (Y-.5)*d; e = np.minimum(w/2-np.abs(x), d/2-np.abs(y)); im = np.ones((H, W, 3))*hexc(field); q = np.abs(((x/1.1) % 1)-.5)+np.abs(((y/1.1) % 1)-.5); im[(q > .40) & (q < .46)] = hexc(line)*.75; im[q < .10] = hexc(line)*.6
        g = np.abs(((x/.9) % 1)-.5)+np.abs(((y/.9) % 1)-.5); b = e < 1.15; im[b] = hexc(border); im[b & (g < .22)] = hexc(line)*.7
        for a in (1.15, .95, .22): im[np.abs(e-a) < .045] = hexc(line)
        im[e < .1] = hexc(border)*.6; return im*(1+.10*nsample(x, y, .5, 5, .1)+.05*nsample(x, y, 3., 6, 1.5))[..., None]
    r.flat(UP(F.at(0, .05, 0)), w, d, 'poly', field, tex=t)
    for a, L, (x, z) in ((0, w, (0, d/2)), (math.pi/2, d, (w/2, 0)), (math.pi, w, (0, -d/2)), (-math.pi/2, d, (-w/2, 0))): r.flat(F.at(x, .025, z, RY(a)), L, .05, 'poly', border)
SH = '/home/claude/work/shop/cand/m_'
_s = {}
class Proc: # R168: the files of some small things are gone; these are our own, drawn on the spot
    def __init__(s, name, height=1.): s.name, s.h = name, height
    def draw(s, r, F, dens=1.4, tint=None):
        h, n = s.h, s.name; c = lambda d: hexc(d) if tint is None else np.clip(np.asarray(tint(hexc(d)[None]))[0], 0, 1); fab = 'ph:Fabric066:1.1:0:0'
        if n in ('hat', 'beanie'):
            R_ = h*.95; col = c('1b1c20'); r.lathe(UPZ(F), [(R_, 0), (R_*1.0, h*.35), (R_*.86, h*.72), (R_*.5, h*.96), (0, h)], 'poly', col, n=18, tex=fab, dens=dens)
            if n == 'hat': a = np.linspace(-1.05, 1.05, 11); r.add(np.array([F(np.stack([R_*np.sin(a)*k, np.full(11, .06*h)-(k-1)*h*.16+(1-np.cos(a))*h*.1, R_*np.cos(a)*k+(k-1)*R_*.25], 1)) for k in (.97, 1.3, 1.62)]), 'poly', col*.9, tex=fab, dens=dens, out=F([0, 60, 0])); r.lathe(UPZ(F.at(0, h, 0)), [(R_*.1, 0), (0, h*.05)], 'poly', col, n=8)
            else: r.lathe(UPZ(F), [(R_*1.03, 0), (R_*1.05, h*.3), (R_*.98, h*.33)], 'poly', col*1.2, n=18, tex=fab, dens=dens)
        elif n in ('candle', 'chand'):
            big = n == 'chand'; S_ = h/9.4 if big else h/3.4; ir = '24252a'
            if big:
                for R0, y in ((2.55, 1.05), (1.5, 2.2)): a = np.linspace(0, 2*math.pi, 49); r.sweep(F(np.stack([R0*np.cos(a), 0*a+y, R0*np.sin(a)], 1)), np.array([(-.05, -.13), (-.05, .13), (.05, .13), (.05, -.13), (-.05, -.13)]), 'steel', ir, closed=True, crease=30, dens=dens)
                for k in range(8): a = k*math.pi/4; r.tube(F(np.array([[2.55*math.cos(a), 1.05, 2.55*math.sin(a)], [1.5*math.cos(a), 2.2, 1.5*math.sin(a)], [.12*math.cos(a), 4.2, .12*math.sin(a)]])), .05, 'steel', ir, n=6, dens=.8); r.lathe(UPZ(F.at(2.55*math.cos(a), 1.12, 2.55*math.sin(a))), [(0, 0), (.16, .02), (.18, .08), (.08, .1), (.07, .16), (0, .16)], 'steel', ir, n=10)
                r.lathe(UPZ(F.at(0, 4.1, 0)), [(0, 0), (.16, .08), (.2, .2), (.1, .4), (0, .42)], 'steel', ir, n=12); [r.lathe(Frame(F([0, 4.55+k*.3, 0]), F.R @ RY(k*math.pi/2)), [(.10, -.03), (.16, -.03), (.16, .03), (.10, .03), (.10, -.03)], 'steel', ir, n=10, dens=.5) for k in range(int((h-4.6)/.3))]
            else:
                r.lathe(UPZ(F), [(0, 0), (.55*S_, 0), (.55*S_, .08*S_), (.2*S_, .2*S_), (.08*S_, .4*S_), (.07*S_, 2.0*S_), (.16*S_, 2.15*S_), (.06*S_, 2.3*S_), (.06*S_, 3.0*S_), (.18*S_, 3.05*S_), (.18*S_, 3.12*S_), (0, 3.12*S_)], 'steel', ir, n=16, dens=dens)
                for e in (-1, 1): t = np.linspace(0, 1, 9); r.tube(F(np.stack([e*.95*S_*np.sin(t*math.pi/2), (2.15-.35*np.sin(t*math.pi)+.25*t)*S_, 0*t], 1)), .05*S_, 'steel', ir, n=7, dens=dens); r.lathe(UPZ(F.at(e*.95*S_, 2.38*S_, 0)), [(0, 0), (.17*S_, .03*S_), (.17*S_, .09*S_), (0, .09*S_)], 'steel', ir, n=12)
                for x, y in ((0, 3.12), (-.95, 2.47), (.95, 2.47)): r.lathe(UPZ(F.at(x*S_, y*S_, 0)), [(.09*S_, 0), (.09*S_, .36*S_), (0, .38*S_)], 'poly', 'efe6d0', n=9); r.lathe(UPZ(F.at(x*S_, (y+.40)*S_, 0)), [(0, 0), (.05*S_, .07*S_), (.03*S_, .16*S_), (0, .26*S_)], 'poly', 'ffcf8a', n=8); r.P[-1]['em'] = np.array([1.2, .75, .3]); r.P[-1]['cast'] = False
        elif n in ('bag1', 'bag3'): # a stiff bag of the shop with two cords
            w, d = h*.78, h*.36; col = c('c9c9c9') if tint else c('26262b'); r.box(F.at(0, h*.40, 0), w, h*.80, d, .02, 'poly', col, q=1, skip='t', dens=dens); r.flat(UP(F.at(0, h*.70, 0)), w*.96, d*.94, 'poly', col*.35, dens=.6)
            for e in (-1, 1): t = np.linspace(0, math.pi, 9); r.tube(F(np.stack([w*.22*np.cos(t), h*(.79+.20*np.sin(t)), np.full(9, e*d*.48)], 1)), .018, 'poly', col*.5, n=5, dens=.7)
        elif n == 'stack': [r.box(F.at(.02*(i-1), h*(.17+.33*i), 0, RY(.16*i-.1)), 1.7-.1*i, h*.30, 1.2, .03, 'poly', c(q), q=1, tex='ph:Leather026:2:0:0', dens=dens) for i, q in enumerate(('1b1c20', '5a1416', '2b2c31'))]
        elif n == 'stool': r.lathe(UPZ(F), [(0, 0), (.95, 0), (.95, .1), (.14, .18), (.12, h-.35), (.5, h-.3), (.95, h-.26), (.98, h-.1), (.85, h), (0, h)], 'steel', c('2a2b30'), n=24, dens=dens)
        elif n == 'shades':
            w = h*2.6
            for e in (-1, 1): r.box(F.at(e*w*.27, h*.5, 0), w*.42, h*.8, h*.14, h*.06, 'poly', '15161a', q=2, dens=dens); r.flat(F.at(e*w*.27, h*.5, h*.08), w*.34, h*.6, 'steel', c('3a4252'), dens=dens); r.tube(F(np.array([[e*w*.48, h*.72, 0], [e*w*.48, h*.72, -w*.75], [e*w*.48, h*.45, -w*.95]])), h*.05, 'poly', '15161a', n=5, dens=.8)
            r.tube(F(np.array([[-w*.06, h*.6, 0], [0, h*.68, 0], [w*.06, h*.6, 0]])), h*.05, 'poly', '15161a', n=5, dens=.8)
        else: raise KeyError(n)
_thing = Room.thing
def _thing2(r, sk, F, target=2000, scale=1., dens=1., crease=50, tint=None, **k): return sk.draw(r, F, dens, tint) if isinstance(sk, Proc) else _thing(r, sk, F, target, scale, dens, crease, tint, **k)
Room.thing = _thing2
# ---- R168: on the hangers hangs what is sold: the pictures of tools/fashion/graven.py round a jacket with sleeves of its own, or a pair of trousers
WEAR = '/home/claude/wear168/'; STOCK = {}; _w = {}
def worn(id):
    if id not in _w: im = cv2.imread(WEAR+id+'.png', cv2.IMREAD_UNCHANGED); assert im is not None, id; _w[id] = np.dstack([im[..., 2::-1], im[..., 3]]).astype(np.float32)/255
    return _w[id]
_P = dict(F=(231, 74, 128, 128), R=(165, 74, 64, 128), L=(361, 74, 64, 128), B=(427, 74, 128, 128), U=(231, 8, 128, 64)); _R = dict(F=(217, 355, 64, 128), R=(151, 355, 64, 128), B=(85, 355, 64, 128), L=(19, 355, 64, 128)); _L = dict(F=(308, 355, 64, 128), L=(374, 355, 64, 128), B=(440, 355, 64, 128), R=(506, 355, 64, 128))
def _cut(im, r, x0=0, x1=None, y0=0, y1=None): x, y, w, h = r; return im[y+y0:y+(y1 or h), x+x0:x+(x1 or w), :3]
def hung(r, F, id, dens=1.3, seed=0, L=2.45):
    im = worn(id); g = np.random.default_rng(seed); ph = g.uniform(0, 6.28, 3); lite = dens < 1.6; nr = 9 if lite else 15 # on a rail fewer corners
    r.tube(np.array([F([0, .02, 0]), F([.07, .05, 0]), F([.08, -.05, 0]), F([0, -.12, 0]), F([0, -.24, 0])]), .018, 'steel', 'b9bcc0', n=5, round=False, dens=.5)
    def halves(rows, front, back, n=8 if lite else 12): # rows: (y, w, d)
        for e, pic in ((1, front), (-1, back)):
            a = np.linspace(math.pi, 0, n+1) if e > 0 else np.linspace(0, -math.pi, n+1); f = lambda t: 1+(.035*np.sin(4*a+ph[0])+.03*np.sin(7*a+ph[1]))*min(1, t*2)
            r.add(np.array([F(np.stack([w*np.cos(a)*f(k/len(rows)), np.full(n+1, y)-.04*np.abs(np.cos(a))*(k < 4), d*np.sin(a)*f(k/len(rows))], 1)) for k, (y, w, d) in enumerate(rows)]), 'poly', 'ffffff', tex=image(pic), dens=dens, crease=179, out=F([0, rows[len(rows)//2][0], e*90]))
    if id.startswith('look_2') or id.endswith('_p') or id in ('relic_jeans', 'relic_wash', 'relic_trouser', 'gr_emberjeans', 'gr_joggers', 'gr_shorts'):
        r.block(F.at(0, -.28, 0), .95, .05, .10, 'wood', '3a2a1c', skip='kb', dens=.5); q = lambda a, b, c: np.hstack([_cut(im, _P[a], 32, 64, 78), _cut(im, _P[b], 0, 128, 78), _cut(im, _P[c], 0, 32, 78)])
        halves([(-.28, .44, .07), (-.45, .46, .11), (-.72, .47, .13), (-1.0, .46, .14)], q('R', 'F', 'L'), q('L', 'B', 'R'), 7 if lite else 10); end = 62 if id in ('gr_shorts', 'look_2_6') else 109
        for sx, A in ((-1, _R), (1, _L)):
            pic = np.hstack([_cut(im, A[k], 0, 64, 0, end) for k in 'FLBR']); a = np.radians(np.linspace(135, -225, nr)); l = 1.75*end/109; r.add(np.array([F(np.stack([sx*.235+(.215-.03*t)*np.cos(a), np.full(nr, -.98-l*t), (.14-.03*t)*np.sin(a)], 1)) for t in np.linspace(0, 1, 6)]), 'poly', 'ffffff', tex=image(pic), dens=dens, crease=179, out=None); r.lathe(Frame(F([sx*.235, -.985-l, 0]), F.R @ RX(pi_/2)), [(.17, 0), (0, 0)], 'poly', '0c0c0e', n=10, dens=.4)
        return
    U = _P['U']; side = lambda r_, n_: np.repeat(_cut(im, r_, 0, None, 0, 4).mean(0, keepdims=True), n_, 0); fr = np.vstack([np.hstack([side(_P['R'], 30)[:, 32:], _cut(im, U, 0, 128, 34, 64), side(_P['L'], 30)[:, :32]]), np.hstack([_cut(im, _P['R'], 32, 64), _cut(im, _P['F']), _cut(im, _P['L'], 0, 32)])]); bk = np.vstack([np.hstack([side(_P['L'], 30)[:, 32:], _cut(im, U, 0, 128, 0, 30)[::-1, ::-1], side(_P['R'], 30)[:, :32]]), np.hstack([_cut(im, _P['L'], 32, 64), _cut(im, _P['B']), _cut(im, _P['R'], 0, 32)])])
    puff = 1.25 if id in ('gr_puffer', 'look_1_7') else 1.; prof = [(0, .16, .11), (.03, .30, .14), (.07, .50, .17), (.12, .62, .20), (.20, .635, .215), (.34, .62, .22), (.5, .605, .22), (.68, .61, .215), (.85, .625, .21), (1., .64, .20)]; halves([(-.20-L*t, w, d*puff) for t, w, d in prof], fr, bk)
    r.lathe(Frame(F([0, -.215-L, 0]), F.R @ RX(pi_/2) @ np.diag([1, .33, 1])), [(.62, 0), (0, 0)], 'poly', '0c0c0e', n=14, dens=.4)
    for sx, A in ((-1, _R), (1, _L)):
        al = im[A['F'][1]:A['F'][1]+128, A['F'][0]+32, 3]; end = int((al > .5).sum()) or 110; pic = np.hstack([_cut(im, A[k], 0, 64, 0, end) for k in 'FLBR']); a = np.radians(np.linspace(135, -225, nr)); l = 2.25*end/110; rows = []
        for t in np.linspace(0, 1, 6 if lite else 9): rad = np.interp(t, [0, .06, .14, .55, 1], [.05, .135, .165, .15, .125])*puff; cx = sx*(.55+.17*min(1, t*2.2)**.7+.02*math.sin(t*4+ph[2])); rows.append(F(np.stack([cx+rad*.86*np.cos(a), np.full(nr, -.40-l*t)+.10*(1-min(1, t*7))*(-sx*np.cos(a)*.6), .03*math.sin(t*5+ph[2])+rad*1.12*np.sin(a)], 1)))
        r.add(np.array(rows), 'poly', 'ffffff', tex=image(pic), dens=dens, crease=179, out=None); r.lathe(Frame(F([sx*.73, -.405-l, .03*math.sin(5+ph[2])]), F.R @ RX(pi_/2)), [(.11*puff, 0), (0, 0)], 'poly', '0c0c0e', n=10, dens=.4)
pi_ = math.pi
def stock(shop, *tops, pants=()): STOCK.clear(); STOCK.update(tops=list(tops), pants=list(pants), n=0)
def skin(name, **k):
    q = (name, str(sorted(k.items(), key=str)))
    if q not in _s:
        f = name if '/' in name else SH+name+'.glb'; _s[q] = Skin(f, **k) if os.path.exists(f) else Proc(name, k.get('height', 1.))
        if name == 'rock' and not isinstance(_s[q], Proc): clean(_s[q])
    return _s[q]
def clean(q):
    """the rocker jacket of the file carries badges of real bands: the pins go, the patches become plain leather"""
    k = q.M != 2; q.T, q.U, q.M = q.T[k], q.U[k], q.M[k]; q.t32 = c32(q.T.reshape(-1, 9)); q.h = L_.rt_new(q.t32.ctypes.data, len(q.t32), None); q.low = {}
    im, fac, tc = q.mats[0]; g = im.max(2); m = cv2.dilate(((g > .17) | (im.max(2)-im.min(2) > .13)).astype(np.uint8), np.ones((9, 9), np.uint8)) > 0; low = np.array([.085, .078, .074], F32); n = cv2.resize(np.random.default_rng(4).normal(0, 1, (256, 256)).astype(F32), im.shape[1::-1], interpolation=cv2.INTER_CUBIC); im = np.where(m[..., None], low*(1+.22*n[..., None]), im).astype(F32); q.mats[0] = (im, fac, tc)
def sneaker(r, F, L, col, acc='f1efe9', sole='f1efe9', lace='f6f4ee', dens=1.6, side=1):
    """our own plain running shoe, toe towards +x of F, about 700 triangles"""
    k = L; u = np.linspace(0, 1, 15); hw = np.interp(u, [0, .06, .2, .45, .7, .88, .97, 1], [.05, .115, .14, .125, .165, .15, .09, .02])*k; cz = side*np.interp(u, [0, .5, 1], [0, .012, -.02])*k; x = (u-.5)*k
    def shell(hs, y0, grow, col, tex, cap): # rings round the plan of the sole
        o = np.concatenate([np.stack([x, cz+hw*grow], 1), np.stack([x[::-1], cz[::-1]-hw[::-1]*grow], 1)]); o = np.concatenate([o, o[:1]]); c = o.mean(0); lift = .05*k*np.clip((np.abs((o[:, 0]/k)+.02)-.33)/.17, 0, 1)**2; o = o[::-1]; lift = lift[::-1]; rows = [F(np.stack([c[0]+(o[:, 0]-c[0])*q, y0+h*k+lift*(1 if h < .1 else 1), c[1]+(o[:, 1]-c[1])*q], 1)) for h, q in hs]
        r.add(np.array(rows), 'poly', col, tex=tex, dens=dens, crease=48)
    shell([(.0, .0), (.0, .93), (.02, 1.02), (.055, 1.04), (.085, 1.0), (.085, .9)], 0, 1.05, sole, None, 1); shell([(.035, 1.052), (.05, 1.056), (.06, 1.052)], 0, 1.05, acc, None, 0)
    ht = np.interp(u, [0, .05, .16, .3, .42, .52, .68, .85, .95, 1], [.20, .34, .335, .29, .315, .30, .205, .145, .11, .05])*k; rows = []
    for i in range(15):
        a = np.linspace(-math.pi/2, math.pi/2, 13); op = np.interp(u[i], [.02, .08, .36, .42], [0, 1, 1, 0]); zz = np.sin(a)*hw[i]*.97; yy = .07*k+(ht[i]-.07*k)*np.cos(a)**np.interp(u[i], [0, .5, 1], [.35, .55, .8]); zz = np.where(np.cos(a) > .5, zz*(1-.25*op), zz); dip = op*np.clip((np.cos(a)-.80)/.12, 0, 1); yy = yy*(1-dip)+.11*k*dip; rows.append(F(np.stack([np.full(13, x[i]), yy, cz[i]+zz], 1)))
    rows = [np.repeat(F([[x[0]-.012*k, .07*k, cz[0]]]), 13, 0)]+rows+[np.repeat(F([[x[-1]+.004*k, .06*k, cz[-1]]]), 13, 0)]
    r.add(np.array(rows), 'poly', col, tex='ph:Fabric066:1.1:0:0', dens=dens, crease=55, out=F([0, 90, 0]))
    for j, (a0, a1, uu0, uu1) in enumerate(((-1.45, -.35, .50, .66), (.35, 1.45, .50, .66), (-1.5, 1.5, .84, 1.), (-1.5, 1.5, 0., .07))): # side bands, toe cap, heel tab
        R_ = []
        for t in np.linspace(uu0, uu1, 5):
            a = np.linspace(a0, a1, 9); sh = (.10*(a/1.5)*np.sign(a0+a1) if j < 2 else 0*a); tt = np.clip(t-sh*.8 if j < 2 else np.full(9, t), 0, 1); H_ = np.interp(tt, u, ht); W_ = np.interp(tt, u, hw); C_ = np.interp(tt, u, cz); R_.append(F(np.stack([(tt-.5)*k+(.014*k*np.sign(t-.5) if j > 1 else 0), .07*k+(H_-.07*k)*np.cos(a)**np.interp(tt, [0, .5, 1], [.35, .55, .8])+.008*k*np.cos(a), C_+np.sin(a)*W_*1.0+.006*k*np.sin(a)], 1)))
        r.add(np.array(R_), 'poly', acc, dens=dens, crease=60, out=F([0, 90*k, 0]))
    for t in np.linspace(.44, .62, 5): H_ = np.interp(t, u, ht)+.012*k; r.tube(F(np.array([[(t-.5)*k, H_-.03*k, -.06*k], [(t-.49)*k, H_+.004*k, 0], [(t-.5)*k, H_-.03*k, .06*k]])), .011*k, 'poly', lace, n=5, dens=.8)
# ---- clothes on hangers -------------------------------------------------------------------------------------------------
def garment(r, F, kind, col, tex='ph:Fabric066:1.4:0:0', seed=0, dens=1.1, L=None, trim=None):
    """hangs from the rail at y=0 of F, its width along x of F"""
    if STOCK: l = STOCK['pants'] if kind == 'pants' and STOCK['pants'] else STOCK['tops']; STOCK['n'] += 1; return hung(r, F, l[(STOCK['n']*5+seed) % len(l)] if not kind.startswith('=') else kind[1:], dens=max(dens, 1.3), seed=seed)
    g = np.random.default_rng(seed); n = 22; a = -np.linspace(0, 2*math.pi, n+1); ph = g.uniform(0, 6.28, 3)
    r.tube(np.array([F([0, .02, 0]), F([.07, .05, 0]), F([.08, -.05, 0]), F([0, -.12, 0]), F([0, -.24, 0])]), .018, 'steel', 'b9bcc0', n=5, round=False, dens=.5)
    if kind == 'pants':
        L = L or 2.5; rows = []
        for t in np.linspace(0, 1, 9): w = .46*(1-.12*t); d = .16-.03*t; f = 1+.06*np.sin(3*a+ph[0])*t; rows.append(F(np.stack([w*np.cos(a)*f, np.full(n+1, -.30-L*t), d*np.sin(a)*f], 1)))
        rows = [np.repeat(F([[0, -.29, 0]]), n+1, 0)]+rows+[np.repeat(F([[0, -.30-L, 0]]), n+1, 0)]; r.add(np.array(rows), 'poly', col, tex=tex, dens=dens, crease=60); r.block(F.at(0, -.30, 0), .98, .06, .12, 'wood', '3a2a1c', skip='kb', dens=.5); return
    L = L or {'coat': 3.7, 'jacket': 2.5, 'hoodie': 2.35, 'shirt': 2.5, 'tee': 2.1, 'dress': 3.6}[kind]; bulk = {'coat': 1.15, 'jacket': 1.15, 'hoodie': 1.2, 'shirt': .85, 'tee': .8, 'dress': .85}[kind]; rows = []
    for t in (0, .02, .05, .09, .14, .22, .34, .48, .64, .8, .93, 1.):
        w = np.interp(t, [0, .02, .05, .09, .14, .34, .7, 1], [.17, .20, .42, .66, .70, .64, .63, .68 if kind != 'dress' else .9]); d = bulk*np.interp(t, [0, .05, .12, .4, 1], [.10, .13, .19, .21, .19]); f = 1+(.05*np.sin(4*a+ph[0])+.05*np.sin(7*a+ph[1]))*min(1, t*2.2); rows.append(F(np.stack([w*np.cos(a)*f, -.20-L*t-.04*np.abs(np.cos(a))*(t < .1), d*np.sin(a)*f], 1)))
    rows = [np.repeat(F([[0, -.22, 0]]), n+1, 0)]+rows+[np.repeat(F([[0, -.18-L, 0]]), n+1, 0)]; r.add(np.array(rows), 'poly', col, tex=tex, dens=dens, crease=60)
    if kind != 'dress':
        for sx in (-1, 1):
            Ls = {'tee': .85, 'coat': 2.35, 'jacket': 2.2, 'hoodie': 2.15, 'shirt': 2.2}[kind]; u = np.linspace(0, 1, 7); p = np.stack([sx*(.55+.21*np.sqrt(u)), -.36-Ls*u, .05*np.sin(u*5+ph[2])], 1); r.tube(F(p), bulk*np.interp(u, [0, .15, 1], [.12, .15, .115]), 'poly', col, n=11, tex=tex, dens=dens)
            if kind in ('hoodie', 'jacket'): r.tube(F(p[-1]+np.array([[0, .02, 0], [0, -.12, 0]])), bulk*.13, 'poly', trim or hexc(col)*.8, n=10, dens=.8)
    if kind == 'hoodie': r.lathe(Frame(F([0, -.34, -.12]), F.R @ RX(-.9)), [(0, 0), (.24, .02), (.30, .14), (.24, .30), (.14, .34)], 'poly', col, n=16, tex=tex, dens=dens)
    if kind in ('jacket', 'coat', 'shirt'):
        r.block(F.at(0, -.30-L*.5, bulk*.20), .035, L*.86, .03, 'steel' if kind != 'shirt' else 'poly', trim or ('c8ccd0' if kind == 'jacket' else '2a2a2a'), skip='tbk', dens=.6)
        for sx in (-1, 1): r.block(Frame(F([sx*.16, -.38, bulk*.15]), F.R @ RZ(sx*.5) @ RY(sx*.35)), .14, .42, .04, 'poly', hexc(col)*.85, skip='k', dens=.7)
def rail(r, F, w, h, items, metal='1b1c1f', legs=True, gap=None, d=1.5, seed=0):
    """a rail along x of F with clothes; items: (kind, colour, tex)"""
    g = np.random.default_rng(seed); n = len(items); gap = gap or (w-.7)/max(n, 1); r.tube(np.array([F([-w/2, h, 0]), F([w/2, h, 0])]), .05, 'steel', metal, n=8, dens=.6)
    if legs:
        for sx in (-1, 1): r.tube(np.array([F([sx*w/2, h, 0]), F([sx*w/2, .06, 0])]), .05, 'steel', metal, n=8, dens=.6); r.tube(np.array([F([sx*w/2, .06, -d/2]), F([sx*w/2, .06, d/2])]), .05, 'steel', metal, n=8, dens=.6)
        r.solid(F.at(0, h/2, 0), w, h, d)
    for i, (k, c, *t) in enumerate(items): garment(r, Frame(F([(i-(n-1)/2)*gap+g.uniform(-.04, .04), h-.07, 0]), F.R @ RY(math.pi/2+g.uniform(-.13, .13))), k, c, *(t or ['ph:Fabric066:1.4:0:0']), seed=seed*31+i)
def folded(r, F, cols, w=1.15, d=.95, h=.13, seed=0):
    g = np.random.default_rng(seed)
    for i, c in enumerate(cols): r.box(F.at(g.uniform(-.02, .02), h*(i+.5), g.uniform(-.02, .02), RY(g.uniform(-.03, .03))), w, h-.01, d, .055, 'poly', c, q=1, tex='ph:Fabric066:1.1:0:0', dens=.8, skip='b')
def lancet(w, h, spring, n=9):
    """outline of a pointed arch, from the left foot over the point to the right foot"""
    a = w/2; e = h-spring; R_ = (a*a+e*e)/(2*a); t1 = math.asin(min(1, e/R_)); t = np.linspace(0, t1, n); left = np.stack([-a+R_-R_*np.cos(t), spring+R_*np.sin(t)], 1); return np.concatenate([[[-a, 0]], left, (left*[-1, 1])[::-1][1:], [[a, 0]]])
def moulding(r, F, line, prof, mat, col, **k):
    """a bar along a flat line in the xy plane of F; prof: (out to the right of the way, z)"""
    P = np.asarray(line, float); t = np.gradient(P, axis=0); t = unit(t); nn = np.stack([-t[:, 1], t[:, 0]], 1); r.add(np.array([F(np.c_[P+nn*a, np.full(len(P), z)]) for a, z in prof]), mat, col, **k)
def crossfleur(s=1.):
    """emblem of the house: a cross whose arms are lancets, with a small diamond at the crossing"""
    P = []; arm = [(.10, .13), (.155, .34), (.23, .47), (.13, .60), (0, .80)]
    for k in range(4):
        a = k*math.pi/2; c, s_ = math.cos(a), math.sin(a); L = 1.35 if k == 3 else 1.; seg = [(-x, y*L if y > .2 else y) for x, y in arm]+[(x, y*L if y > .2 else y) for x, y in arm[-2::-1]]
        P += [(x*c+y*s_, -x*s_+y*c) for x, y in seg]
    return np.array(P)*s
def emblem(r, F, s, depth, mat, col, **k): p = crossfleur(s); r.solidpoly(F, earcut([tuple(q) for q in p]), [p if .5*np.sum(p[:, 0]*np.roll(p[:, 1], -1)-np.roll(p[:, 0], -1)*p[:, 1]) > 0 else p[::-1]], depth, mat, col, **k)
_gl = {}
def stained(seed=12, em=True):
    """a window of coloured glass 4.4 by 10 with the cross of the house, 264 x 600"""
    if (seed, em) in _gl: return _gl[(seed, em)]
    X, Y = np.meshgrid((np.arange(264)+.5)/264, (np.arange(600)+.5)/600); w, h = 264, 600; x, y = (X-.5)*4.4, Y*10.; k = np.random.default_rng(seed); P = np.stack([k.uniform(-2.2, 2.2, 150), k.uniform(0, 10, 150)], 1); P = np.concatenate([P, P*[-1, 1]]); d = np.hypot(x[..., None]-P[:, 0], (y[..., None]-P[:, 1])*.8); i = np.argsort(d, -1)[..., :2]; d1, d2 = np.take_along_axis(d, i, -1)[..., 0], np.take_along_axis(d, i, -1)[..., 1]
    pal = np.array([hexc(q) for q in ('f2d9a6', 'e9b45a', 'd9c9a8', '8a1f22', 'c98a3a', '6b7f95', 'f6ead0', '4a5a70')]); im = pal[(i[..., 0] % 150*7) % 8]*(1.05-.35*d1/.5)[..., None]; im[(d2-d1) < .05] = .02
    if em: P_ = crossfleur(1.7); m = np.zeros((h, w), np.uint8); q = np.stack([(P_[:, 0]/4.4+.5)*w, (6.4+P_[:, 1])/10*h], 1); cv2.fillPoly(m, [np.round(q*8).astype(np.int32)], 255, cv2.LINE_AA, 3); im = im*(1-(m/255.)[..., None])+hexc('fbf4e2')*(m/255.)[..., None]; e = cv2.morphologyEx(m, cv2.MORPH_GRADIENT, np.ones((3, 3), np.uint8)); im[e > 120] = .02
    _gl[(seed, em)] = np.clip(im, 0, 1); return _gl[(seed, em)]
def glasslancet(r, G, w, h, spring, emt=1., seed=12, em=True, dens=1.6, sc=None):
    line = lancet(w, h, spring, 9); r.solidpoly(G, np.array(earcut([tuple(q) for q in line])), [], 0, 'poly', 'ffffff', dens=dens); q = r.P[-1]; q['tex'] = None; im = stained(seed, em); s_ = sc or w/4.4
    q['skin'] = (type('G', (), dict(color=lambda _, P, N: im[np.clip((P[:, 1]/s_/10.*600).astype(int), 0, 599), np.clip(((P[:, 0]/s_/4.4+.5)*264).astype(int), 0, 263)]))(), Inv(G), 1.); q['emt'] = emt; return line
