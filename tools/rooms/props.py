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
def skin(name, **k):
    q = (name, str(sorted(k.items(), key=str)))
    if q not in _s: _s[q] = Skin(name if '/' in name else SH+name+'.glb', **k)
    return _s[q]
# ---- clothes on hangers -------------------------------------------------------------------------------------------------
def garment(r, F, kind, col, tex='ph:Fabric066:1.4:0:0', seed=0, dens=1.1, L=None, trim=None):
    """hangs from the rail at y=0 of F, its width along x of F"""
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
    for i, c in enumerate(cols): r.box(F.at(g.uniform(-.02, .02), h*(i+.5), g.uniform(-.02, .02), RY(g.uniform(-.03, .03))), w, h-.01, d, .055, 'poly', c, q=2, tex='ph:Fabric066:1.1:0:0', dens=.8, skip='b')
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
