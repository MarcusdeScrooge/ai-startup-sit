"""R154. The roads of the island (module Land) and the far crowns of its woods as meshes. python3 mesh.py /tmp/landgeo.json out.glb
Everything is written 20 times smaller, REF is therefore 4 studs high (LandView sets it back). The picture of the road is that of the hills (tools/hills/road_mesh.py):
0..30 the road with its lines, 30..36 gravel and dry grass, 36..42 plain asphalt, 42..46 pavement, 46..48 steel; 48 studs across."""
import sys, math, json, os, numpy as np, cv2; sys.path[:0] = ['/home/claude/view_cabin']; import kit3d as K3
here = os.path.dirname(os.path.abspath(__file__)); W = 48.; U = lambda a: a/W; J = json.load(open(sys.argv[1])); SW = 17.5
im = cv2.imread(here+'/road.jpg')[..., ::-1].copy()
class Mesh:
    def __init__(s): s.v, s.n, s.t, s.f = [], [], [], []
    def grid(s, V, UV, flip=False):
        a, b = V.shape[:2]; o = sum(len(q) for q in s.v); du = np.gradient(V, axis=1); dv = np.gradient(V, axis=0); n = np.cross(dv, du); n /= np.maximum(np.linalg.norm(n, axis=-1, keepdims=True), 1e-9)
        i, j = np.meshgrid(np.arange(a-1), np.arange(b-1), indexing='ij'); A = (i*b+j).ravel(); B = A+1; C = A+b; D = C+1; f = np.concatenate([np.stack([A, C, B], 1), np.stack([B, C, D], 1)])
        if not flip: f = f[:, ::-1]; n = -n
        s.v.append(V.reshape(-1, 3)); s.n.append(n.reshape(-1, 3)); s.t.append(UV.reshape(-1, 2)); s.f.append(f+o)
    def quad(s, a, b, c, d, u0, u1, v1, col=None): # a b / c d, seen from the side its normal looks to
        V = np.array([[a, b], [c, d]], float); s.grid(V, np.array([[[U(u0), 0], [U(u1), 0]], [[U(u0), v1/W], [U(u1), v1/W]]]))
    def box(s, x0, y0, z0, x1, y1, z1, u=43, w=2.6):
        P = lambda *q: q; h = y1-y0
        for a, b, c, d, l in ((P(x0, y1, z1), P(x1, y1, z1), P(x0, y1, z0), P(x1, y1, z0), z1-z0), (P(x0, y0, z1), P(x1, y0, z1), P(x0, y1, z1), P(x1, y1, z1), h), (P(x1, y0, z0), P(x0, y0, z0), P(x1, y1, z0), P(x0, y1, z0), h), (P(x1, y0, z1), P(x1, y0, z0), P(x1, y1, z1), P(x1, y1, z0), h), (P(x0, y0, z0), P(x0, y0, z1), P(x0, y1, z0), P(x0, y1, z1), h)): s.quad(a, b, c, d, u, u+w, l)
    def out(s, name): return (name, np.concatenate(s.v)/20, np.concatenate(s.f), np.concatenate(s.n), np.concatenate(s.t), 0)
def strip(m, pts, prof, s0, flip=False): # pts: x z y fx fz; prof: (across, up, u)
    x, z, y, fx, fz = pts[:, :5].T; V = np.stack([np.stack([x-fz*o, y+h, z+fx*o], -1) for o, h, _ in prof], 1); t = s0+np.r_[0, np.cumsum(np.hypot(np.diff(x), np.diff(z)))]; UV = np.stack([np.stack([np.full(len(x), U(u)), t/W], -1) for _, _, u in prof], 1); m.grid(V, UV, flip); return t[-1]
M = []; Y = .04
# ---- the parkway and its kind
def thin(P): # keep a point only where the road bends or climbs
    keep = [0]
    for i in range(1, len(P)-1):
        a, b = P[keep[-1]], P[i+1]
        if a[3]*b[3]+a[4]*b[4] < .9994 or abs(b[2]-a[2]) > .35 or i-keep[-1] >= 24: keep.append(i)
    return P[keep+[len(P)-1]]
for w in J['paths']:
    if w.get('deck'): continue # the highway has its own file (tools/highway)
    P = np.array(w['p'], float); h = w['half']; full = P; P = thin(P); s = 0.; k = 0; n0 = len(M)
    while k < len(P)-1:
        e = k+1
        while e < len(P)-1 and max(np.ptp(P[k:e+2, 0]), np.ptp(P[k:e+2, 1])) < 1500: e += 1
        q = P[k:e+1].copy(); q[:, 2] += Y+.012; m = Mesh(); s1 = strip(m, q, [(-h, 0, .05), (-h*.5, .06, 7.5), (0, .09, 15), (h*.5, .06, 22.5), (h, 0, 29.95)], s)
        strip(m, q, [(-h-5, -.5, 30.1), (-h-2.6, -.18, 33), (-h+.05, .02, 35.9)], s); strip(m, q, [(h-.05, .02, 35.9), (h+2.6, -.18, 33), (h+5, -.5, 30.1)], s)
        hi = np.where(q[:, 2] > 1.2)[0]
        if len(hi) > 1: # a bridge: a wall on both sides, the slab under it
            r = q[max(0, hi[0]-1):hi[-1]+2]
            for sd in (-1, 1):
                pr = [(sd*h, 0, 45.9), (sd*h, 2.7, 45.2), (sd*(h+1), 2.7, 44.4), (sd*(h+1), -2.6, 42.2)]; strip(m, r, pr if sd > 0 else pr[::-1], s)
            strip(m, r, [(h+1, -2.6, 42.1), (0, -3.4, 44), (-h-1, -2.6, 45.9)], s)
            f = full[full[:, 2] > 5]; d = 0
            for a, b in zip(f[:-1], f[1:]):
                d += math.hypot(b[0]-a[0], b[1]-a[1])
                if d > 62:
                    d = 0
                    for sd in (-1, 1): cx, cz = a[0]-a[4]*sd*10.5, a[1]+a[3]*sd*10.5; m.box(cx-2.4, -24, cz-2.4, cx+2.4, a[2]-3, cz+2.4)
                    m.box(a[0]-h, a[2]-5.6, a[1]-2.8, a[0]+h, a[2]-2.8, a[1]+2.8)
        M.append(m.out('way%02d' % (len(M)+1))); s = s1; k = e
# ---- the streets: a strip each, plain squares where they meet
S = [tuple(map(float, a)) for a in J['streets']]; X = []
ways = [np.array(w['p'], float)[[0, -1], :2] for w in J['paths']]
def hit(a, b):
    ax, az, bx, bz = a; cx, cz, dx, dz = b; va = abs(az-bz) > 1; vb = abs(cz-dz) > 1
    if va == vb: return None
    x, z = (ax, cz) if va else (cx, az)
    f = lambda q: min(q[0], q[2])-26 <= x <= max(q[0], q[2])+26 and min(q[1], q[3])-26 <= z <= max(q[1], q[3])+26
    return (x, z) if f(a) and f(b) else None
for i, a in enumerate(S):
    L = math.hypot(a[2]-a[0], a[3]-a[1]); d = ((a[2]-a[0])/L, (a[3]-a[1])/L); cr = []
    for j, b in enumerate(S):
        c = hit(a, b) if i != j else None
        if c: cr.append((c[0]-a[0])*d[0]+(c[1]-a[1])*d[1]); (c not in X) and X.append(c)
    cr = sorted(cr); seg = []; e = 0.
    for p in cr:
        if p-SW > e+1: seg.append((e, p-SW))
        e = max(e, p+SW)
    if L-e > 1: seg.append((e, L))
    m = Mesh(); start = None
    for u, v in seg:
        while v-u > 1700: seg.append((u+1500, v)); v = u+1500
        if start is not None and max(abs(u-start), abs(v-start)) > 1900: M.append(m.out('st%02d' % (len(M)+1))); m = Mesh(); start = None
        start = u if start is None else start
        t = np.linspace(u, v, max(2, int((v-u)/400)+2)); q = np.stack([a[0]+d[0]*t, a[1]+d[1]*t, np.full_like(t, Y), np.full_like(t, d[0]), np.full_like(t, d[1])], 1)
        strip(m, q, [(-17.5, 0, 41.9), (-14.9, 0, 38)], u); strip(m, q, [(-14.9, 0, .05), (0, .05, 15), (14.9, 0, 29.95)], u); strip(m, q, [(14.9, 0, 38), (17.5, 0, 41.9)], u)
        for w_, sg in ((u, 1), (v, -1)): # stripes to walk across
            if cr and min(abs(w_-p) for p in cr) < SW+1:
                for o in np.arange(-15.4, 15.5, 2.8):
                    b = w_+sg*3; f = lambda al, ac: [a[0]+d[0]*(b+al)-d[1]*(o+ac), Y+.05, a[1]+d[1]*(b+al)+d[0]*(o+ac)]
                    m.grid(np.array([[f(-1.8, -.7), f(-1.8, .7)], [f(1.8, -.7), f(1.8, .7)]]), np.array([[[U(1.72), 0], [U(1.88), 0]], [[U(1.72), .07], [U(1.88), .07]]]))
    M.append(m.out('st%02d' % (len(M)+1)))
m = {}
for x, z in X:
        g = m.setdefault((x//1600, z//1600), Mesh()); g.grid(np.array([[[x-SW, Y, z+SW], [x+SW, Y, z+SW]], [[x-SW, Y, z-SW], [x+SW, Y, z-SW]]]), np.array([[[U(36.1), 0], [U(41.9), 0]], [[U(36.1), 35/W], [U(41.9), 35/W]]]))
M += [g.out('cross%d' % (n+1)) for n, g in enumerate(m.values())]
# ---- pavements
side = {}
cutw = []
for x0, z0, x1, z1 in J['walks']:
    n = int(max(x1-x0, z1-z0)//600)+1
    for i in range(n): cutw.append((x0+(x1-x0)*i/n, z0, x0+(x1-x0)*(i+1)/n, z1) if x1-x0 > z1-z0 else (x0, z0+(z1-z0)*i/n, x1, z0+(z1-z0)*(i+1)/n))
for x0, z0, x1, z1 in cutw:
    along = x1-x0 > z1-z0; a, b = (x0, x1) if along else (z0, z1); c = (z0+z1)/2 if along else (x0+x1)/2; w = 4.
    t = np.linspace(a, b, max(2, int((b-a)/500)+2)); one, nil = np.ones_like(t), np.zeros_like(t); q = np.stack([t, c*one, nil, one, nil], 1) if along else np.stack([c*one, t, nil, nil, one], 1)
    g = side.setdefault(((x0+x1)//2700, (z0+z1)//2700), Mesh()); strip(g, q, [(-w, -.4, 45.9), (-w, .4, 45.7), (-w+.7, .4, 45.2), (w-.7, .4, 42.4), (w, .4, 42.2), (w, -.4, 42.05)], a)
for k, g in enumerate(side.values()): M.append(g.out('walk%d' % (k+1)))
nr = len(M)
# ---- woods from afar: a square of 240 studs with the crowns of its trees; the same places are used for the real trees near by
CELL = 240; rng = np.random.default_rng(154); plan = []
N = 512; t = np.zeros((N, N, 3), np.float32); base = rng.normal(size=(N, N)).astype(np.float32)
def per(sig): f = np.fft.rfft2(rng.normal(size=(N, N))); ky = np.fft.fftfreq(N)[:, None]*N; kx = np.fft.rfftfreq(N)[None]*N; f = f*np.exp(-(ky**2+kx**2)/(2*sig*sig)); q = np.fft.irfft2(f, s=(N, N)); return (q/q.std()).astype(np.float32)
leaf = np.clip(.5+.18*per(60)+.2*per(150)+.12*per(18), 0, 1); up = (1-np.arange(N)/N)[:, None] # v grows downwards
for half, lo, hi_ in ((0, (.115, .135, .062), (.33, .385, .19)), (1, (.075, .10, .065), (.27, .345, .20))):
    k = np.clip((.18+.82*up**.8)*(.45+.75*leaf), 0, 1)[..., None]; c = np.array(lo)*(1-k)+np.array(hi_)*k; t[:, half*N//2:(half+1)*N//2] = c[:, half*N//2:(half+1)*N//2]
wood = (np.clip(t, 0, 1)*255).astype(np.uint8); cv2.imwrite('/tmp/wood.png', wood[..., ::-1])
def crown(x, z, h, fir, r):
    rows = [(.10, .30), (.16, .92), (.52, 1.0), (.82, .62), (1., 0)] if not fir else [(.06, .5), (.14, 1.), (.55, .52), (1., 0)]
    k = 7 if not fir else 6; V = []; UV = []; R = r*(1+rng.normal(size=k)*.13)
    for a, b in rows:
        j = rng.normal(size=k)*.07; ph = np.arange(k)/k*2*np.pi+a*.7; V.append(np.stack([x+np.cos(ph)*R*(b+(j if b > 0 else 0)), np.full(k, h*(a+(0 if a in (1.,) else rng.normal()*.015))), z+np.sin(ph)*R*(b+(j if b > 0 else 0))], 1)); UV.append(np.stack([(.02+.46*np.arange(k)/k)+(.5 if fir else 0), np.full(k, 1-a*.96-.02)], 1))
    V = np.array(V); UV = np.array(UV); f = []
    for i in range(len(rows)-1):
        for q in range(k):
            a, b, c, d = i*k+q, i*k+(q+1) % k, (i+1)*k+q, (i+1)*k+(q+1) % k; f.append((a, c, b)); 
            if i < len(rows)-2: f.append((b, c, d))
    V = V.reshape(-1, 3); c = V.mean(0); n = V-np.array([x, h*.35, z]); n /= np.linalg.norm(n, axis=1, keepdims=True); return V, np.array(f), n, UV.reshape(-1, 2)
for g in range(3):
    pts = []; tries = 0
    while len(pts) < 48 and tries < 9000:
        tries += 1; x, z = rng.uniform(-116, 116, 2)
        if all((x-p[0])**2+(z-p[1])**2 > 22**2 for p in pts): pts.append((x, z))
    vs, fs, ns, ts, o, row = [], [], [], [], 0, []
    for x, z in pts:
        fir = rng.random() < .3; h = rng.uniform(24, 38) if fir else rng.uniform(20, 31); r = h*(.24 if fir else .43); V, f, n, uv = crown(x, z, h, fir, r); vs.append(V); fs.append(f+o); ns.append(n); ts.append(uv); o += len(V); row.append([round(x), round(z), round(h, 1), int(fir)])
    M.append(('grove%d' % (g+1), np.concatenate(vs)/20, np.concatenate(fs), np.concatenate(ns), np.concatenate(ts), 1)); plan.append(row)
sys.path.insert(0, here+'/../highway'); import glb; dull = lambda v: np.full((128, 128), v, np.uint8); glb.write(sys.argv[2], M, {0: (im, dull(238), None), 1: (wood, dull(245), None)}, q=88) # R176: with a map of roughness: without one every surface shines a little
if len(sys.argv) > 3: K3.write(sys.argv[3]+'r154_land.glb', M[:nr], {0: im}, q=88); [K3.write(sys.argv[3]+'r154_%s.glb' % m[0], [m[:5]+(0,)], {0: wood}, q=88) for m in M[nr:]]
for m in M: s_ = np.ptp(m[1], 0)*20; print(m[0], len(m[2]), s_.round(), 'TOO LONG' if s_.max() > 2048 else '')
print(len(M), 'pieces', sum(len(m[2]) for m in M), 'triangles; crossings', len(X), os.path.getsize(sys.argv[2]))
open('/tmp/groves.lua', 'w').write('{'+','.join('{'+','.join('{%d,%d,%g,%d}' % tuple(p) for p in r)+'}' for r in plan)+'}')
