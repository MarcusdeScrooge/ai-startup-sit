"""Small modelling kit for the cabins: every surface is a grid of points, gets its own chart in a texture page, smooth normals with hard
edges, baked occlusion and drawn detail (stitches, veneer, weave). Writes GLB with numpy only."""
import sys; sys.path[:0] = ['/home/claude/view_cabin']
import numpy as np, cv2, json, struct, rt, math
V = lambda *a: np.array(a, float)
pi = math.pi
def unit(a): a = np.asarray(a, float); return a/(np.linalg.norm(a, axis=-1, keepdims=True)+1e-12)
def hexc(h): h = h if isinstance(h, str) else '%06x' % h; return np.array([int(h[i:i+2], 16) for i in (0, 2, 4)])/255.
def rot(ax, a):
    ax = unit(ax); c, s = math.cos(a), math.sin(a); x, y, z = ax; return np.array([[c+x*x*(1-c), x*y*(1-c)-z*s, x*z*(1-c)+y*s], [y*x*(1-c)+z*s, c+y*y*(1-c), y*z*(1-c)-x*s], [z*x*(1-c)-y*s, z*y*(1-c)+x*s, c+z*z*(1-c)]])
RX = lambda a: rot((1, 0, 0), a); RY = lambda a: rot((0, 1, 0), a); RZ = lambda a: rot((0, 0, 1), a)
DESPOT = int(__import__('os').environ.get('DESPOT', 0)) # R91: small dark spots on a strongly curved dashboard (its own facets shade it) go

class Frame:
    """place with axes: x right, y up, z towards the viewer"""
    def __init__(s, p=(0, 0, 0), R=None): s.p = np.asarray(p, float); s.R = np.eye(3) if R is None else np.asarray(R, float)
    def __call__(s, q): return np.asarray(q, float) @ s.R.T + s.p
    def at(s, x=0, y=0, z=0, R=None): return Frame(s([x, y, z]), s.R if R is None else s.R @ R)
def look(p, z, up=(0, 1, 0)):
    z = unit(z); x = unit(np.cross(up, z)); return Frame(p, np.stack([x, np.cross(z, x), z], 1))
# ---- curves ------------------------------------------------------------------------------------------------------------
def rrect(w, h, r, q=3, p=2.0):
    """closed rounded rectangle, starts at the right end of the top edge and runs clockwise seen from +z; last point = first"""
    r = min(r, w/2-1e-4, h/2-1e-4); o = []
    for cx, cy, a0 in ((w/2-r, h/2-r, pi/2), (w/2-r, -h/2+r, 0), (-w/2+r, -h/2+r, -pi/2), (-w/2+r, h/2-r, -pi)):
        for i in range(q+1):
            a = a0-i/q*pi/2; c, s = math.cos(a), math.sin(a); e = 2/p; o.append((cx+r*math.copysign(abs(c)**e, c), cy+r*math.copysign(abs(s)**e, s)))
    o.append(o[0]); return np.array(o)
def circle(r, n=20, ry=None): a = -np.linspace(0, 2*pi, n+1); return np.stack([r*np.sin(-a), (ry or r)*np.cos(a)], 1)
def cr(pts, n=24, closed=False):
    """Catmull-Rom through points, evenly spaced"""
    p = np.asarray(pts, float)
    if closed: q = np.concatenate([p[-1:], p, p[:2]])
    else: q = np.concatenate([2*p[:1]-p[1:2], p, 2*p[-1:]-p[-2:-1]])
    o = []
    for i in range(len(q)-3):
        for t in np.linspace(0, 1, 13)[:-1]:
            a, b, c, d = q[i:i+4]; o.append(.5*((2*b)+(-a+c)*t+(2*a-5*b+4*c-d)*t*t+(-a+3*b-3*c+d)*t**3))
    o.append(q[-2]); return resample(np.array(o), n)
def resample(p, n):
    s = np.r_[0, np.cumsum(np.linalg.norm(np.diff(p, axis=0), axis=1))]; t = np.linspace(0, s[-1], n); return np.stack([np.interp(t, s, p[:, k]) for k in range(p.shape[1])], 1)
def fillet(pts, r, q=3):
    """polyline with rounded corners (r: number or list)"""
    p = np.asarray(pts, float); o = [p[0]]; r = [r]*len(p) if np.isscalar(r) else r
    for i in range(1, len(p)-1):
        a, b, c = p[i-1], p[i], p[i+1]; k = min(r[i], .48*np.linalg.norm(a-b), .48*np.linalg.norm(c-b))
        if k < 1e-4: o.append(b); continue
        s, e = b+unit(a-b)*k, b+unit(c-b)*k
        for t in np.linspace(0, 1, q+1): o.append((1-t)**2*s+2*t*(1-t)*b+t*t*e)
    o.append(p[-1]); return np.array(o)
def smooth01(x): x = np.clip(x, 0, 1); return x*x*(3-2*x)
# ---- the kit -----------------------------------------------------------------------------------------------------------
class Kit:
    def __init__(s, eye): s.eye = np.asarray(eye, float); s.P = []; s.group = 'C'; s.page = 0; s.fr = Frame()
    def add(s, P, mat, col, tex=None, crease=38, dens=1., out=None, page=None, group=None, st=None, ao=1., cast=True, name=None, mirror=False):
        """P (rows, cols, 3). out: None = closed solid (away from its middle), a point = faces that point, 'eye'"""
        P = np.asarray(P, float)
        if P.shape[0] < 2 or P.shape[1] < 2: return
        a, b, c, d = P[:-1, :-1], P[:-1, 1:], P[1:, 1:], P[1:, :-1]; n = np.cross(c-a, d-b); m = (a+b+c+d)/4
        if out is None: q = (n*(m-P.reshape(-1, 3).mean(0))).sum()
        else: q = (n*((s.eye if isinstance(out, str) else np.asarray(out, float))-m)).sum()
        flip = q < 0; col = hexc(col) if not isinstance(col, np.ndarray) else col
        s.P.append(dict(P=P, flip=flip, mat=mat, col=col, tex=tex, crease=crease, dens=dens, page=s.page if page is None else page, group=group or s.group, st=st or [], ao=ao, cast=cast))
        if mirror: s.P.append(dict(s.P[-1], P=P*[-1, 1, 1], flip=not flip))
        return P
    def raw(s, v, f, nrm, mat, col, tex=None, dens=1., page=None, group=None, ao=1.):
        s.P.append(dict(raw=(v, f, nrm), mat=mat, col=hexc(col), tex=tex, dens=dens, page=s.page if page is None else page, group=group or s.group, st=[], ao=ao, cast=True))
    # solids; F is a Frame
    def loft(s, rows, mat, col, **k): return s.add(np.array(rows), mat, col, **k)
    def sweep(s, path, prof, mat, col, up=(0, 1, 0), scale=None, closed=False, caps=True, twist=None, **k):
        path = np.asarray(path, float); n = len(path); t = np.gradient(path, axis=0)
        if closed: t[0] = t[-1] = path[1]-path[-2]
        t = unit(t); up = np.broadcast_to(np.asarray(up, float), path.shape); x = unit(np.cross(up, t)); y = np.cross(t, x); prof = np.asarray(prof, float); R = []
        for i in range(n):
            sc = 1. if scale is None else scale[i] if np.ndim(scale) else scale; q = prof*sc
            if twist is not None: c_, s_ = math.cos(twist[i]), math.sin(twist[i]); q = q @ np.array([[c_, s_], [-s_, c_]])
            R.append(path[i]+q[:, :1]*x[i]+q[:, 1:]*y[i])
        if caps and not closed: R = [np.repeat(R[0].mean(0)[None], len(prof), 0)]+R+[np.repeat(R[-1].mean(0)[None], len(prof), 0)]
        return s.add(np.array(R), mat, col, **k)
    def tube(s, path, r, mat, col, n=10, round=True, **k):
        n = max(5, int(n*.85)); path = np.asarray(path, float); r = np.broadcast_to(np.asarray(r, float), (len(path),)).copy(); sc = r.copy()
        if round:
            d0, d1 = unit(path[0]-path[1]), unit(path[-1]-path[-2]); path = np.concatenate([[path[0]+d0*r[0]*.94, path[0]+d0*r[0]*.6], path, [path[-1]+d1*r[-1]*.6, path[-1]+d1*r[-1]*.94]]); sc = np.r_[r[0]*.34, r[0]*.8, r, r[-1]*.8, r[-1]*.34]
        t = unit(np.gradient(path, axis=0)); up = np.array([0, 1, 0.]) if np.abs(t[:, 1]).max() < .93 else (np.array([1, 0, 0.]) if np.abs(t[:, 0]).max() < .93 else np.array([0, 0, 1.]))
        return s.sweep(path, circle(1, n), mat, col, up=up, scale=sc, **k)
    def lathe(s, F, prof, mat, col, n=24, **k):
        """prof: (radius, height along F.z)"""
        n = max(8, int(n*.8)); a = -np.linspace(0, 2*pi, n+1); return s.add(np.array([F(np.stack([r*np.cos(a), r*np.sin(a), np.full(n+1, z)], 1)) for r, z in prof]), mat, col, **k)
    def plate(s, F, w, h, d, r, mat, col, bevel=.02, q=3, side=None, dome=0., hollow=False, **k):
        """rounded plate standing on z=0 of F: face as rows so that a texture lies straight, bevelled rim"""
        o = rrect(w, h, r, q); b = min(bevel, w*.4, h*.4, d) if bevel else 0; i = rrect(w-2*b, h-2*b, max(r-b, 1e-3), q); z = lambda a, zz: F(np.c_[a, np.full(len(a), zz)])
        rim = [z(o, 0), z(o, d-b)]
        if b: rim += [z((o+i)/2*1.0+(o-i)*.207, d-b*.293), z(i, d)]
        ks = {a_: b_ for a_, b_ in k.items() if a_ not in ('tex', 'st')}; s.add(np.array(rim), mat if side is None else side[0], col if side is None else side[1], **ks)
        if hollow: return
        m = 2*(q+1); L = i[2*m//2+0:4*(q+1)][::-1]; Rg = i[:m]; rows = []
        for a, b2 in zip(L, Rg):
            if dome: rows.append(F(np.array([[a[0]+(b2[0]-a[0])*t, a[1], d+dome*(1-(2*t-1)**2)*(1-(2*a[1]/h)**2)] for t in np.linspace(0, 1, 7)])))
            else: rows.append(F(np.array([[*a, d], [*b2, d]])))
        s.add(np.array(rows), mat, col, out=F([0, 0, 50+d]), **k)
    def ring(s, F, w, h, r, prof, mat, col, q=4, ry=None, **k):
        """frame along a rounded rectangle; prof (outward, z)"""
        o = rrect(w, h, r, q); R = []; n = np.gradient(o, axis=0); n[0] = n[-1] = o[1]-o[-2]; n = unit(np.stack([-n[:, 1], n[:, 0]], 1))
        for a, zz in prof: R.append(F(np.c_[o+n*a, np.full(len(o), zz)]))
        s.add(np.array(R), mat, col, **k)
    def box(s, F, w, h, d, r, mat, col, q=2, skip='', **k):
        """rounded box centred on F; skip: faces left out (l r b t k f)"""
        half = np.array([w, h, d])/2; r = min(r, half.min()*.98); a = [math.sin(pi/2*i/q/1.0*.5)/math.sin(pi/4)*0+math.tan(pi/4*i/q) for i in range(q+1)]
        def line(H): return np.array([-H+r-r*t for t in a[::-1]]+[H-r+r*t for t in a]) if H-r > 1e-5 else np.array([-H+r-r*t for t in a[::-1]]+[H-r+r*t for t in a[1:]])
        for nm, ax, sg in (('l', 0, -1), ('r', 0, 1), ('b', 1, -1), ('t', 1, 1), ('k', 2, -1), ('f', 2, 1)):
            if nm in skip: continue
            u, v = [(2, 1), (0, 2), (0, 1)][ax]; U, W_ = np.meshgrid(line(half[u]), line(half[v])); p = np.zeros(U.shape+(3,)); p[..., u] = U; p[..., v] = W_; p[..., ax] = sg*half[ax]
            inner = np.clip(p, -(half-r), half-r); e = p-inner; l = np.linalg.norm(e, axis=-1, keepdims=True); p = inner+e/np.maximum(l, 1e-9)*np.minimum(r, l*1e9); nn = np.zeros(3); nn[ax] = sg*100
            s.add(F(p), mat, col, out=F(nn), crease=60, **k)
    def bar(s, F, w, h, d, mat, col, axis='x', caps=False, **k):
        """cheap small bar with bevelled edges along x (or y) of F"""
        q = np.array([(-.5, 0), (-.28, .5), (.28, .5), (.5, 0), (.28, -.5), (-.28, -.5), (-.5, 0)])
        if axis == 'x': a, b, sx = F([-w/2, 0, 0]), F([w/2, 0, 0]), q*[h, d]; up = F.R[:, 2]; x = F.R[:, 1]
        else: a, b, sx = F([0, -h/2, 0]), F([0, h/2, 0]), q*[w, d]; up = F.R[:, 2]; x = F.R[:, 0]
        rows = [p+sx[:, :1]*x+sx[:, 1:]*up for p in (a, b)]
        if caps: rows = [np.repeat(a[None], 7, 0)]+rows+[np.repeat(b[None], 7, 0)]
        s.add(np.array(rows), mat, col, **k)
    def sheet(s, fn, us, vs, mat, col, out='eye', **k): return s.add(np.array([[fn(u, v) for u in us] for v in vs]), mat, col, out=out, **k)
    # ---- finishing -------------------------------------------------------------------------------------------------
    def tris(s):
        n = 0
        for p in s.P:
            if 'raw' in p: n += len(p['raw'][1]); continue
            n += len(gridtri(p)[1])
        return n
    def bake(s, size=1024, rays=40, pages=(0, 1), quick=False, light=None, extra=None):
        T = []
        for p in s.P:
            if not p.get('cast', True) or p['group'] != 'C': continue
            v, f = (p['raw'][0], p['raw'][1]) if 'raw' in p else gridtri(p); T.append(v[f])
        if extra is not None: T.append(extra)
        W = [((p['raw'][0], p['raw'][1]) if 'raw' in p else gridtri(p)) for p in s.P if p['group'] != 'C']; W = [v[f] for v, f in W]
        SC = rt.Scene(np.concatenate(T)); SW = rt.Scene(np.concatenate(T+W)) if W else SC; s.scene = SC; s.pages = {}
        for pg in pages:
            L = [p for p in s.P if p['page'] == pg]
            if not L: continue
            charts = []
            for p in L: charts += chartsof(p)
            lo, hi = 10., 220.
            for _ in range(14):
                d = (lo+hi)/2
                if pack(charts, d, size, False): lo = d
                else: hi = d
            pack(charts, lo, size, True); img = np.full((size, size, 3), .3); print('  page', pg, 'px/stud %.0f' % lo, 'charts', len(charts))
            ps, ns = [], []; idx = 0
            for c in charts:
                X, Y, w, h = c['rect']; sub = 1 if quick is False and min(w, h) < 24 else 2; c['aw'], c['ah'] = max(w//sub, 2), max(h//sub, 2); a, b = samplechart(c, c['aw'], c['ah']); ps.append(a.reshape(-1, 3)); ns.append(b.reshape(-1, 3)); c['ai'] = idx; idx += len(ps[-1])
            ps, ns = np.concatenate(ps), np.concatenate(ns); grp = np.concatenate([np.full(c['aw']*c['ah'], c['p']['group'] != 'C') for c in charts]); ao = np.zeros((len(ps), 2), np.float32)
            for g, sc in ((False, SC), (True, SW)):
                q = grp == g
                if q.any(): ao[q] = sc.ao(ps[q], ns[q], rays, 1.5)
            for c in charts:
                X, Y, w, h = c['rect']; a = ao[c['ai']:c['ai']+c['aw']*c['ah']].reshape(c['ah'], c['aw'], 2)
                a = np.dstack([cv2.morphologyEx(np.ascontiguousarray(a[..., 0]), cv2.MORPH_OPEN, cv2.getStructuringElement(cv2.MORPH_ELLIPSE, (DESPOT,)*2)), cv2.morphologyEx(np.ascontiguousarray(a[..., 1]), cv2.MORPH_CLOSE, cv2.getStructuringElement(cv2.MORPH_ELLIPSE, (DESPOT,)*2))]) if DESPOT and min(a.shape[:2]) > DESPOT*.8 else a; a = cv2.GaussianBlur(a, (0, 0), 1.1, borderType=cv2.BORDER_REPLICATE) if min(a.shape[:2]) > 5 else a; a = cv2.resize(a, (w, h), interpolation=cv2.INTER_LINEAR)
                P, N = samplechart(c, w, h); col = paint(c, P, N, w, h); k = c['p']['ao']; occ = 1-np.clip(a[..., 0]*1.35, 0, 1); sky = a[..., 1]; sh = .30+.52*occ+.55*sky*occ; sh = 1+(np.clip(sh, .26, 1.16)-1)*k
                rgb = np.clip(col*sh[..., None], 0, 1); img[Y:Y+h, X:X+w] = rgb; img[Y:Y+h, X+w] = rgb[:, -1]; img[Y+h, X:X+w] = rgb[-1]; img[Y+h, X+w] = rgb[-1, -1]
                if X: img[Y:Y+h, X-1] = rgb[:, 0]
                if Y: img[Y-1, X:X+w] = rgb[0]
            s.pages[pg] = (np.clip(img, 0, 1)*255+.5).astype(np.uint8)
        s.charted = True
    def meshes(s, size=1024):
        G = {}
        for p in s.P:
            v, f, n, uv = finish(p, size); k = (p['group'], p['mat'], p['page']); g = G.setdefault(k, dict(v=[], f=[], n=[], uv=[], c=[], a=[], o=0)); g['v'].append(v); g['f'].append(f+g['o']); g['n'].append(n); g['uv'].append(uv); g['o'] += len(v); g['c'].append(p['col']); g['a'].append(len(f)*0+areaof(v, f))
        out = []
        for (gr, mat, pg), g in sorted(G.items()):
            v, f, n, uv = (np.concatenate(g[k]) for k in ('v', 'f', 'n', 'uv')); c = np.average(np.array(g['c']), axis=0, weights=np.array(g['a'])+1e-9); hx = '%02x%02x%02x' % tuple(int(round(t*255)) for t in c)
            for k in range(0, len(f), 18900):
                ff = f[k:k+18900]; u = np.unique(ff); r = np.zeros(len(v), int); r[u] = np.arange(len(u)); out.append((f'{gr}_{mat}_{pg}{k//18900 or ""}_{hx}', v[u], r[ff], n[u], uv[u], pg))
        return out
def areaof(v, f): return np.linalg.norm(np.cross(v[f[:, 1]]-v[f[:, 0]], v[f[:, 2]]-v[f[:, 0]]), axis=1).sum()/2
def gridtri(p):
    if 'gt' in p: return p['gt']
    P = p['P']; n, m = P.shape[:2]; v = P.reshape(-1, 3); i = np.arange(n*m).reshape(n, m); a, b, c, d = i[:-1, :-1].ravel(), i[:-1, 1:].ravel(), i[1:, 1:].ravel(), i[1:, :-1].ravel()
    # the shorter diagonal
    k = np.linalg.norm(v[a]-v[c], axis=1) <= np.linalg.norm(v[b]-v[d], axis=1)+1e-6
    f = np.concatenate([np.where(k[:, None], np.stack([a, b, c], 1), np.stack([a, b, d], 1)), np.where(k[:, None], np.stack([a, c, d], 1), np.stack([b, c, d], 1))])
    if p['flip']: f = f[:, ::-1]
    ar = np.linalg.norm(np.cross(v[f[:, 1]]-v[f[:, 0]], v[f[:, 2]]-v[f[:, 0]]), axis=1); f = f[ar > 1e-8]; p['gt'] = (v, f); return p['gt']
def finish(p, size):
    if 'raw' in p: v, f, n = p['raw']; uv, idx = p['uv']; X = p['rects']; return v[idx], np.arange(len(idx)).reshape(-1, 3), n[idx], uv/size
    v, f = gridtri(p); key = np.round(v*2e3).astype(np.int64); _, w = np.unique(key, axis=0, return_inverse=True); w = w.ravel(); fn = np.cross(v[f[:, 1]]-v[f[:, 0]], v[f[:, 2]]-v[f[:, 0]]); un = unit(fn); nf = len(f)
    cv = w[f].ravel(); cf = np.repeat(np.arange(nf), 3); order = np.argsort(cv, kind='stable'); cv, cf_, co = cv[order], cf[order], order; st = np.flatnonzero(np.r_[True, cv[1:] != cv[:-1]]); cnt = np.diff(np.r_[st, len(cv)]); N = np.zeros((nf*3, 3)); cosc = math.cos(math.radians(p['crease']))
    for c in np.unique(cnt):
        s = st[cnt == c]; ii = s[:, None]+np.arange(c); F = cf_[ii]; A = fn[F]; U = un[F]; d = np.einsum('ijk,ilk->ijl', U, U) > cosc; N[co[ii].reshape(-1)] = np.einsum('ijl,ilk->ijk', d.astype(float), A).reshape(-1, 3)
    N = unit(N); vi = f.ravel(); kk = np.c_[vi, np.round(N*200).astype(int)]; _, first, inv = np.unique(kk, axis=0, return_index=True, return_inverse=True); inv = inv.ravel()
    c = p['chart']; X, Y, w_, h_ = c['rect']; n, m = p['P'].shape[:2]; gu, gv = np.meshgrid(c['su'], c['sv']); uv = np.stack([X+.5+gu.ravel()*(w_-1), Y+.5+gv.ravel()*(h_-1)], 1)/size
    return v[vi[first]], inv.reshape(-1, 3), N[first], uv[vi[first]]
def chartsof(p):
    if 'raw' in p: return rawcharts(p)
    P = p['P']; du = np.linalg.norm(np.diff(P, axis=1), axis=2); dv = np.linalg.norm(np.diff(P, axis=0), axis=2); mu, mv = du.max(0)*.5+du.mean(0)*.5+1e-5, dv.max(1)*.5+dv.mean(1)*.5+1e-5
    c = dict(p=p, su=np.r_[0, np.cumsum(mu)]/mu.sum(), sv=np.r_[0, np.cumsum(mv)]/mv.sum(), W=mu.sum(), H=mv.sum())
    # normals of the oriented triangles, so that no fold of the grid can turn them inside out
    v, f = gridtri(p); fn = np.cross(v[f[:, 1]]-v[f[:, 0]], v[f[:, 2]]-v[f[:, 0]]); g = np.zeros_like(v)
    for k in range(3): np.add.at(g, f[:, k], fn)
    g = g.reshape(P.shape); l = np.linalg.norm(g, axis=2)
    for r in range(len(g)):   # rows drawn together to a point
        if (l[r] < 1e-9).all(): q = r+1 if r == 0 else r-1; g[r] = g[q]; l[r] = l[q]
    g = np.where(l[..., None] < 1e-9, fn.sum(0), g); g = unit(g)
    c['N'] = g; p['chart'] = c; return [c]
def pack(charts, d, size, keep):
    L = []
    for c in charts: q = c['p']['dens']; L.append((min(max(int(math.ceil(c['H']*d*q)), 2), size-4), min(max(int(math.ceil(c['W']*d*q)), 2), size-4), c))
    L.sort(key=lambda t: -t[0]); x = y = 1; hh = 0
    for h, w, c in L:
        if x+w+2 > size: x = 1; y += hh+2; hh = 0
        if y+h+2 > size: return False
        if keep: c['rect'] = (x, y, w, h)
        x += w+2; hh = max(hh, h)
    return True
def samplechart(c, w, h):
    if 'pos' in c:
        a = cv2.resize(c['pos'].astype(np.float32), (w, h), interpolation=cv2.INTER_LINEAR); b = cv2.resize(c['nor'].astype(np.float32), (w, h), interpolation=cv2.INTER_LINEAR); return a, unit(b)
    P = c['p']['P']; n, m = P.shape[:2]; x = np.interp(np.linspace(0, 1, w), c['su'], np.arange(m)); y = np.interp(np.linspace(0, 1, h), c['sv'], np.arange(n)); X, Y = np.meshgrid(x.astype(np.float32), y.astype(np.float32))
    f = lambda A: np.stack([cv2.remap(A[..., k].astype(np.float32), X, Y, cv2.INTER_LINEAR, borderMode=cv2.BORDER_REPLICATE) for k in range(3)], -1); return f(P), unit(f(c['N']))
def rawcharts(p, res=96):
    """free mesh (hands): six flat projections"""
    v, f, n = p['raw']; fn = np.cross(v[f[:, 1]]-v[f[:, 0]], v[f[:, 2]]-v[f[:, 0]]); ax = np.abs(fn).argmax(1); sg = np.sign(fn[np.arange(len(f)), ax]).astype(int); idx = f.reshape(-1); p['uvq'] = []; out = []
    for a in range(3):
        for q in (-1, 1):
            sel = np.where((ax == a) & (sg == q))[0]
            if not len(sel): continue
            u, w = [(2, 1), (0, 2), (0, 1)][a]; T = v[f[sel]]; lo = T.reshape(-1, 3).min(0); hi = T.reshape(-1, 3).max(0); W, H = max(hi[u]-lo[u], .02), max(hi[w]-lo[w], .02); nu, nv = max(int(W*res), 4), max(int(H*res), 4)
            import bodies; U = (T[..., u]-lo[u])/W*nu; Q = (T[..., w]-lo[w])/H*nv; D = T[..., a]*q; buf, ci = bodies.raster(U, Q, D, np.arange(len(sel)), 0, nu, 0, nv, 1.)
            m = (ci < 0).astype(np.uint8); pos = np.zeros((nv, nu, 3)); gx, gy = np.meshgrid(np.arange(nu)+.5, np.arange(nv)+.5); pos[..., u] = lo[u]+gx/nu*W; pos[..., w] = lo[w]+gy/nv*H; pos[..., a] = np.where(ci >= 0, buf*q, 0); nor = np.zeros((nv, nu, 3)); ok = ci >= 0
            nor[ok] = n[f[sel[ci[ok]]]].mean(1)
            if m.any() and ok.any():
                _, lab = cv2.distanceTransformWithLabels(m, cv2.DIST_L2, 5, labelType=cv2.DIST_LABEL_PIXEL); yy, xx = np.where(ok); lut = np.zeros(lab.max()+1, int); lut[lab[yy, xx]] = np.arange(len(yy)); k = lut[lab]; pos = pos[yy[k], xx[k]]; nor = nor[yy[k], xx[k]]
            c = dict(p=p, W=W, H=H, pos=pos, nor=nor); out.append(c); p['uvq'].append((sel, c, np.stack([(T[..., u]-lo[u])/W, (T[..., w]-lo[w])/H], -1)))
    p['idx'] = idx; return out
_finish = finish
def finish(p, size):
    if 'raw' not in p: return _finish(p, size)
    v, f, n = p['raw']; uv = np.zeros((len(f), 3, 2))
    for sel, c, q in p['uvq']: X, Y, w, h = c['rect']; uv[sel] = np.stack([X+.5+q[..., 0]*(w-1), Y+.5+q[..., 1]*(h-1)], -1)/size
    vi = f.ravel(); kk = np.c_[vi, np.round(uv.reshape(-1, 2)*size*4).astype(int)]; _, first, inv = np.unique(kk, axis=0, return_index=True, return_inverse=True); return v[vi[first]], inv.ravel().reshape(-1, 3), n[vi[first]], uv.reshape(-1, 2)[first]
# ---- surface drawing ---------------------------------------------------------------------------------------------------
_rng = np.random.default_rng(11); _N = {}
def noise(n, seed=0, a=1.6):
    k = (n, seed, a)
    if k not in _N:
        g = np.random.default_rng(seed); f = np.fft.fftfreq(n)*n; r = np.hypot(*np.meshgrid(f, f)); r[0, 0] = 1; x = np.fft.ifft2(np.fft.fft2(g.normal(size=(n, n)))/r**a).real; _N[k] = ((x-x.mean())/x.std()).astype(np.float32)
    return _N[k]
def nsample(x, y, per, seed=0, a=1.6): N = noise(512, seed, a); return cv2.remap(N, ((x/per*512) % 512).astype(np.float32), ((y/per*512) % 512).astype(np.float32), cv2.INTER_LINEAR, borderMode=cv2.BORDER_WRAP)
def paint(c, P, N, w, h):
    p = c['p']; base = p['col']; X, Y = np.meshgrid((np.arange(w)+.5)/w*c['W'], (np.arange(h)+.5)/h*c['H']); im = np.ones((h, w, 3))*base; t = p['tex'] or ''; kind, _, arg = t.partition(':')
    if kind == 'leather': im *= (1+.035*nsample(X, Y, 2.4, 1, 1.)+.035*nsample(X, Y, .9, 2, .6))[..., None]
    elif kind == 'perf':
        s = .052; row = np.floor(Y/s); d = np.hypot((X/s+.5*(row % 2)) % 1-.5, (Y/s) % 1-.5); im *= (1+.03*nsample(X, Y, 2.4, 1, 1.))[..., None]*(1-.34*smooth01((.30-d)/.12))[..., None]
    elif kind == 'quilt':
        s = float(arg or .42); a, b = (X+Y)/s, (X-Y)/s; da = np.abs((a+.5) % 1-.5)*s*.707; db = np.abs((b+.5) % 1-.5)*s*.707; d = np.minimum(da, db); im *= (.80+.24*np.clip(d/(s*.30), 0, 1)**.55)[..., None]*(1+.03*nsample(X, Y, 1.2, 2, .7))[..., None]
        dash = ((np.where(da < db, b, a)*s/.045) % 1) < .62; im = np.where(((d < .010) & dash)[..., None], np.clip(base*1.35+.08, 0, 1), im)
    elif kind == 'pleat': s = float(arg or .2); q = np.abs((X/s) % 1-.5)*2; im *= (1-.34*np.clip((q-.62)/.38, 0, 1)**1.5+.04*(1-q))[..., None]*(1+.03*nsample(X, Y, 1.2, 2, .7))[..., None]
    elif kind == 'suede': im *= (1+.022*nsample(X, Y, 1.7, 3, 1.2)+.03*nsample(X, Y, .5, 4, .2))[..., None]
    elif kind == 'cloth': im *= (1+(.035*np.sign(np.sin(X*2*pi/.05)*np.sin(Y*2*pi/.05)) if c['W']/w < .0085 else 0)+.018*nsample(X, Y, .6, 4, .3))[..., None]
    elif kind == 'carpet': im *= (1+.13*nsample(X, Y, .7, 5, .1)+.05*nsample(X, Y, 3, 6, 1.5))[..., None]
    elif kind in ('burl', 'veneer', 'ebony'):
        dk, lt = base*.42, np.clip(base*1.5+.05, 0, 1)
        if kind == 'burl': q = nsample(X, Y, 3.2, 7, 1.7)*1.0+.5*nsample(X, Y, 1.1, 8, 1.5); g = .5+.5*np.sin(q*7.5+X*3); g2 = nsample(X, Y, .5, 9, .8)
        else: g = .5+.5*np.sin((Y*(16 if kind == 'veneer' else 26)+1.6*nsample(X*.22, Y, 2.2, 7, 1.8)*3.2)); g2 = nsample(X*.08, Y, .35, 9, .4)
        m = np.clip(.58*g+.18+.09*g2, 0, 1)[..., None]; im = dk*(1-m)+lt*m
    elif kind == 'carbon':
        s = .062; i, j = np.floor(X/s), np.floor(Y/s); ph = (i+j) % 4 < 2; fx, fy = (X/s) % 1, (Y/s) % 1; im *= np.where(ph, .74+.62*np.sin(fx*pi), .58+.36*np.sin(fy*pi))[..., None]
    elif kind == 'brushed': im *= (1+.040*nsample(X*.02, Y, .4, 10, .3))[..., None]
    elif kind == 'knurl': im *= (.8+.3*(((X/.03) % 1) > .5))[..., None]
    elif kind == 'grille':
        s = .042; row = np.floor(Y/s); d = np.hypot((X/s+.5*(row % 2)) % 1-.5, (Y/s) % 1-.5); im *= (1-.6*(d < .3))[..., None]
    elif kind == 'slot': im *= (1-.6*(((X/.05) % 1) < .5))[..., None]
    elif kind == 'rubber': im *= (1-.35*(((Y/.06) % 1) < .35))[..., None]
    elif kind == 'web': im *= (1+.10*np.sign(np.sin(Y*2*pi/.03))+.05*np.sign(np.sin(X*2*pi/.06)))[..., None]
    elif kind == 'icon':
        q = int(arg or 0); u, v = X/c['W']-.5, Y/c['H']-.5; r = min(c['W'], c['H']); x, y = (X-c['W']/2)/r, (Y-c['H']/2)/r; a = [np.abs(np.hypot(x, y)-.2) < .055, (np.abs(x) < .2) & (np.abs(np.abs(y)-.1) < .05), (np.abs(y) < .055) & (np.abs(x) < .24), (np.abs(x)+np.abs(y) < .22) & (np.abs(x)+np.abs(y) > .1), (np.abs(x-.02)+np.abs(y)*.7 < .2) & (x > -.09), (np.abs(np.abs(x)-.13) < .045) & (np.abs(y) < .18)][q % 6]; im = np.where(a[..., None], V(.88, .9, .93), im)
    for ln in p['st']:
        ax, pos, col = ln[0], ln[1], ln[2]; kind2 = ln[3] if len(ln) > 3 else 'st'; S, Q = (X, Y) if ax == 'u' else (Y, X); L = c['W'] if ax == 'u' else c['H']; pos = pos*L if ln[4:] != ('abs',) else (pos if pos >= 0 else L+pos); d = S-pos; px = L/(w if ax == 'u' else h)
        if kind2 in ('st', 'seam'):   # a seam: fold, then a row of thread on one or both sides
            im *= (1-.5*np.exp(-(d/max(.011, px*.6))**2))[..., None]; sc = hexc(col)
            for q in ((-1, 1) if kind2 == 'st' else (1,)):
                on = (np.abs(d-q*.036) < max(.0085, px*.55)) & (((Q/.062) % 1) < .66); im = np.where(on[..., None], sc, im); im *= (1-.16*np.exp(-((d-q*.036)/.03)**2)*~on)[..., None]
        elif kind2 == 'line': im = np.where((np.abs(d) < max(ln[4] if len(ln) > 4 and not isinstance(ln[4], str) else .012, px*.6))[..., None], hexc(col), im)
        elif kind2 == 'gap': im *= (1-.72*np.exp(-(d/max(.014, px*.7))**2))[..., None]
    return np.clip(im, 0, 1)
# ---- file --------------------------------------------------------------------------------------------------------------
def write(out, meshes, pages, q=93):
    gl = {'asset': {'version': '2.0', 'generator': 'NYD cabin'}, 'scene': 0, 'scenes': [{'nodes': []}], 'nodes': [], 'meshes': [], 'materials': [], 'accessors': [], 'bufferViews': [], 'images': [], 'textures': [], 'samplers': [{'magFilter': 9729, 'minFilter': 9987, 'wrapS': 33071, 'wrapT': 33071}]}; blob = bytearray(); mats = {}
    def view(b, tg=None):
        while len(blob) % 4: blob.append(0)
        d = {'buffer': 0, 'byteOffset': len(blob), 'byteLength': len(b)}; blob.extend(b)
        if tg: d['target'] = tg
        gl['bufferViews'].append(d); return len(gl['bufferViews'])-1
    def acc(a, tg, ct, ty, mm=False):
        d = {'bufferView': view(np.ascontiguousarray(a).tobytes(), tg), 'componentType': ct, 'count': len(a), 'type': ty}
        if mm: d['min'] = a.min(0).tolist(); d['max'] = a.max(0).tolist()
        gl['accessors'].append(d); return len(gl['accessors'])-1
    for pg, im in pages.items():
        enc = cv2.imencode('.jpg', im[..., ::-1], [cv2.IMWRITE_JPEG_QUALITY, q])[1].tobytes(); gl['images'].append({'bufferView': view(enc), 'mimeType': 'image/jpeg', 'name': 'page%d' % pg}); gl['textures'].append({'source': len(gl['images'])-1, 'sampler': 0})
        gl['materials'].append({'name': 'page%d' % pg, 'pbrMetallicRoughness': {'baseColorTexture': {'index': len(gl['textures'])-1}, 'metallicFactor': 0, 'roughnessFactor': .6}}); mats[pg] = len(gl['materials'])-1
    gl['materials'].append({'name': 'plain', 'pbrMetallicRoughness': {'baseColorFactor': [1, 1, 1, 1], 'metallicFactor': 0, 'roughnessFactor': .6}}); plain = len(gl['materials'])-1
    o = .1; rv = np.array([[o, 0, 0], [-o, 0, 0], [0, o, 0], [0, -o, 0], [0, 0, o], [0, 0, -o]], float); rf = np.array([[0, 2, 4], [2, 1, 4], [1, 3, 4], [3, 0, 4], [2, 0, 5], [1, 2, 5], [3, 1, 5], [0, 3, 5]])
    for nm, v, f, n, uv, pg in meshes+[('REF', rv, rf, rv/o, np.zeros((6, 2)), None)]:
        at = {'POSITION': acc(v.astype(np.float32), 34962, 5126, 'VEC3', True), 'NORMAL': acc(n.astype(np.float32), 34962, 5126, 'VEC3'), 'TEXCOORD_0': acc(uv.astype(np.float32), 34962, 5126, 'VEC2')}
        gl['meshes'].append({'name': nm, 'primitives': [{'attributes': at, 'indices': acc(f.astype(np.uint32).reshape(-1), 34963, 5125, 'SCALAR'), 'material': mats.get(pg, plain)}]}); gl['nodes'].append({'name': nm, 'mesh': len(gl['meshes'])-1}); gl['scenes'][0]['nodes'].append(len(gl['nodes'])-1)
    while len(blob) % 4: blob.append(0)
    gl['buffers'] = [{'byteLength': len(blob)}]; js = json.dumps(gl, separators=(',', ':')).encode()
    while len(js) % 4: js += b' '
    open(out, 'wb').write(struct.pack('<III', 0x46546C67, 2, 20+len(js)+8+len(blob))+struct.pack('<II', len(js), 0x4E4F534A)+js+struct.pack('<II', len(blob), 0x004E4942)+bytes(blob))
