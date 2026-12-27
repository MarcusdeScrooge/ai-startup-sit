"""Rooms whose light is computed beforehand. Geometry by the cabin kit (kit3d), photo materials, lamps and strips; every surface gets its place in
texture pages of 1024 px that already hold colour x light. Written as GLB plus JSON (solid boxes, places, live lights, glass, neon)."""
import sys; sys.path[:0] = ['/home/claude/rooms', '/home/claude/view_cabin']
import numpy as np, cv2, json, math, ctypes, os, time, hashlib
import kit3d as K3
from kit3d import Kit, Frame, look, rot, RX, RY, RZ, V, unit, hexc, rrect, circle, cr, fillet, resample, gridtri, chartsof, samplechart, finish, smooth01, nsample
from PIL import Image, ImageDraw, ImageFont
L_ = ctypes.CDLL('/home/claude/rooms/libpt.so'); PV = ctypes.c_void_p; F32 = np.float32
L_.rt_new.restype = PV; L_.rt_new.argtypes = [PV, ctypes.c_int, PV]; L_.rt_free.argtypes = [PV]; L_.rt_trace.argtypes = [PV, PV, PV, PV, ctypes.c_long, ctypes.c_int, PV, PV, PV]
L_.pt_direct.argtypes = [PV, PV, PV, ctypes.c_long, PV, ctypes.c_int, ctypes.c_int, PV]
L_.pt_gather.argtypes = [PV, PV, PV, ctypes.c_long, ctypes.c_int, PV, PV, PV, PV, PV, ctypes.c_int, ctypes.c_int, PV, PV]
c32 = lambda a, t=F32: np.ascontiguousarray(a, t)
LIGHT = np.dtype([('p', F32, 3), ('u', F32, 3), ('v', F32, 3), ('n', F32, 3), ('c', F32, 3), ('co', F32), ('ci', F32), ('r', F32), ('type', np.int32)])
lin = lambda c: np.asarray(c, float)**2.2
SIZE = 1024
# ---- photo materials ----------------------------------------------------------------------------------------------------
_T = {}
def photo(name):
    if name not in _T:
        im = cv2.imread(f'/home/claude/rooms/tex/{name}_Color.jpg'); assert im is not None, name
        im = (im[..., ::-1]/255.).astype(F32); h = cv2.imread(f'/home/claude/rooms/tex/{name}_NormalGL.jpg'); sh = None
        if h is not None: # relief as light from above left, neutral = 1
            n = h[..., ::-1]/127.5-1.; sh = np.clip(1+(n[..., 0]*-.35+n[..., 1]*.55)*.8, .4, 1.6).astype(F32)
        _T[name] = [im, sh, im.mean((0, 1)), {}]
    return _T[name]
def mip(name, k):
    t = photo(name)
    if k not in t[3]:
        im = t[0]*(t[1][..., None] if t[1] is not None else 1); t[3][k] = im if k <= 1 else cv2.resize(im, None, fx=1/k, fy=1/k, interpolation=cv2.INTER_AREA).astype(F32)
    return t[3][k]
def tilephoto(name, X, Y, size, px):
    """colour at X, Y (studs); size: studs per repeat; px: studs per target pixel"""
    im = _T.get(name) and _T[name][0]; im = photo(name)[0]; W = im.shape[1]; k = 1
    while W/k*px/size > 1.6: k *= 2
    m = mip(name, min(k, 256)); h, w = m.shape[:2]; a = ((X/size) % 1*w-.5).astype(F32); b = ((Y/size*im.shape[1]/im.shape[0]) % 1*h-.5).astype(F32)
    return cv2.remap(m, a, b, cv2.INTER_LINEAR, borderMode=cv2.BORDER_WRAP)
def photoat(name, x, y, size, k=2):
    m = mip(name, k); h, w = m.shape[:2]; return m[((np.asarray(y)/size) % 1*h).astype(int) % h, ((np.asarray(x)/size) % 1*w).astype(int) % w]
# tex='ph:Name:size[:turn[:keep]]' : p['col'] tints it: the mean of the photo becomes col (keep: how much of the photo's own hue stays, 1 = as photographed, scaled by col's lightness)
def photopaint(c, w, h):
    p = c['p']; a = p['tex'].split(':'); name, size = a[1], float(a[2]); turn = float(a[3]) if len(a) > 3 and a[3] else 0; keep = float(a[4]) if len(a) > 4 else .5; px = c['W']/w
    X, Y = np.meshgrid((np.arange(w)+.5)/w*c['W'], (np.arange(h)+.5)/h*c['H']); o = p.get('org')
    if o is None: r = np.random.default_rng(int(abs(c['p0']).sum()*977) % 99991); o = r.uniform(0, size, 2)
    if turn: X, Y = X*math.cos(turn)-Y*math.sin(turn), X*math.sin(turn)+Y*math.cos(turn)
    im = tilephoto(name, X+o[0], Y+o[1], size, px); mean = photo(name)[2]; col = p['col']; g = im/np.maximum(mean, .02)*col; lum = col.mean()/mean.mean(); return np.clip(g*(1-keep)+im*lum*keep, 0, 1)
_paint = K3.paint
def paint(c, P, N, w, h):
    t = c['p']['tex']
    if callable(t):
        X, Y = np.meshgrid((np.arange(w)+.5)/w, (np.arange(h)+.5)/h); return np.clip(t(X, Y, c, w, h), 0, 1)
    if 'img' in c: return cv2.resize(c['img'].astype(F32), (w, h), interpolation=cv2.INTER_AREA if c['img'].shape[1] > w else cv2.INTER_LINEAR)
    if t and t.startswith('ph:'):
        im = photopaint(c, w, h)
        if c['p']['st']: # drawn lines on top of a photo
            q = dict(c['p'], tex=None, col=np.ones(3)); im = im*_paint(dict(c, p=q), P, N, w, h)
        return im
    return _paint(c, P, N, w, h)
def image(im, flipx=False): # tex from a picture (h, w, 3) 0..1, row 0 on top; charts run from the bottom row upwards when their second axis goes up
    im = np.asarray(im, F32); im = im[:, ::-1] if flipx else im
    def f(X, Y, c, w, h):
        P = c['p']['P']; up = P[-1, 0][1] > P[0, 0][1]-1e-4; k = im[::-1] if up else im; m = cv2.resize(k, (w, h), interpolation=cv2.INTER_AREA if k.shape[1] > w else cv2.INTER_LINEAR); return m if m.ndim == 3 else np.repeat(m[..., None], 3, 2)
    return f
FONT = {'serif': '/usr/share/fonts', }
def font(fam, size):
    k = (fam, size)
    if k not in _T:
        path = os.popen(f"fc-match -f '%{{file}}' '{fam}'").read(); f = ImageFont.truetype(path, size)
        if '[' in path or os.path.basename(path) in ('Cinzel.ttf', 'Jost.ttf', 'PlayfairDisplay.ttf'):
            st = (fam.split(':')+['Regular'])[1]; names = [n.decode() for n in f.get_variation_names()]; m = [n for n in names if n.replace(' ', '').lower() == st.replace('regular', 'regular').lower()]
            if m: f.set_variation_by_name(m[0])
        _T[k] = f
    return _T[k]
def words(w, h, bg, items, res=1):
    """drawn board: items (text, x, y, size, colour, font, anchor) in pixels of a w x h picture"""
    im = Image.new('RGB', (w, h), tuple(int(v*255) for v in hexc(bg))) if isinstance(bg, str) else Image.fromarray((np.clip(bg, 0, 1)*255).astype(np.uint8)); d = ImageDraw.Draw(im)
    for t, x, y, s, col, fam, *an in items: d.text((x, y), t, font=font(fam, s), fill=tuple(int(v*255) for v in hexc(col)), anchor=an[0] if an else 'mm')
    return np.asarray(im)/255.
# ---- polygons: letters and outlines ----------------------------------------------------------------------------------------
def earcut(outer, holes=()):
    """triangles of a polygon with holes (lists of 2D points); outer counter-clockwise, holes clockwise"""
    A = lambda p: .5*sum(p[i][0]*p[(i+1) % len(p)][1]-p[(i+1) % len(p)][0]*p[i][1] for i in range(len(p)))
    P = [tuple(q) for q in (outer if A(outer) > 0 else outer[::-1])]
    for H in sorted(holes, key=lambda h: -max(q[0] for q in h)):
        H = [tuple(q) for q in (H if A(H) < 0 else H[::-1])]; i = max(range(len(H)), key=lambda k: H[k][0]); hx, hy = H[i]; best = None
        for k in range(len(P)): # nearest vertex of the outside one can see to the right
            a, b = P[k], P[(k+1) % len(P)]
            if (a[1] > hy) != (b[1] > hy):
                x = a[0]+(hy-a[1])/(b[1]-a[1])*(b[0]-a[0])
                if x >= hx-1e-9 and (best is None or x < best[0]): best = (x, k if a[0] > b[0] else (k+1) % len(P))
        if best is None: continue
        x, k = best; T_ = [(hx, hy), (x, hy), P[k]]
        def inside(q, t=T_):
            s = [(t[(j+1) % 3][0]-t[j][0])*(q[1]-t[j][1])-(t[(j+1) % 3][1]-t[j][1])*(q[0]-t[j][0]) for j in range(3)]; return all(v > 1e-12 for v in s) or all(v < -1e-12 for v in s)
        c = [j for j in range(len(P)) if inside(P[j])]
        if c: k = min(c, key=lambda j: abs(math.atan2(P[j][1]-hy, P[j][0]-hx)))
        P = P[:k+1]+H[i:]+H[:i+1]+P[k:]
    idx = list(range(len(P))); out = []; guard = 0
    cross = lambda a, b, c: (b[0]-a[0])*(c[1]-a[1])-(b[1]-a[1])*(c[0]-a[0])
    while len(idx) > 3 and guard < 20000:
        n = len(idx); done = False
        for j in range(n):
            guard += 1; a, b, c = P[idx[j-1]], P[idx[j]], P[idx[(j+1) % n]]
            if cross(a, b, c) <= 1e-12: continue
            if any(cross(a, b, P[k]) >= -1e-12 and cross(b, c, P[k]) >= -1e-12 and cross(c, a, P[k]) >= -1e-12 for k in idx if P[k] not in (a, b, c)): continue
            out.append((a, b, c)); idx.pop(j); done = True; break
        if not done: idx.pop(min(range(n), key=lambda j: abs(cross(P[idx[j-1]], P[idx[j]], P[idx[(j+1) % n]]))))
    if len(idx) == 3: out.append(tuple(P[k] for k in idx))
    return np.array(out)
_G = {}
def glyphs(text, fam, height, track=0., px=220, tol=.9):
    """outlines of a line of text: [(outer, holes)], width; height = cap height"""
    key = (text, fam, height, track)
    if key in _G: return _G[key]
    f = font(fam, px); cap = f.getbbox('H'); s = height/(cap[3]-cap[1]); x = 0; out = []
    for ch in text:
        if ch != ' ':
            b = f.getbbox(ch); w, h = b[2]-b[0]+20, px*2; im = Image.new('L', (w, h)); ImageDraw.Draw(im).text((10-b[0], 20), ch, font=f, fill=255); a = np.asarray(im)
            a = cv2.resize(a, None, fx=2, fy=2, interpolation=cv2.INTER_CUBIC); cs, hr = cv2.findContours((a > 127).astype(np.uint8), cv2.RETR_CCOMP, cv2.CHAIN_APPROX_NONE)
            def pts(c): c = cv2.approxPolyDP(c, tol*2, True)[:, 0, :].astype(float)/2; return np.stack([(c[:, 0]-10+b[0])*s+x, (cap[3]+20-c[:, 1])*s], 1)
            for i, c in enumerate(cs):
                if hr[0][i][3] >= 0 or cv2.contourArea(c) < 40: continue
                hs = []; k = hr[0][i][2]
                while k >= 0:
                    if cv2.contourArea(cs[k]) > 40: hs.append(pts(cs[k]))
                    k = hr[0][k][0]
                out.append((pts(c), hs))
        x += (f.getlength(ch)*s)+track
    _G[key] = (out, x-track); return _G[key]
# ---- the room ----------------------------------------------------------------------------------------------------------------
L_.pt_raster.argtypes = [PV, ctypes.c_int, ctypes.c_int, ctypes.c_int, PV]
def rasterc(U, Vv, D, nu, nv):
    """nearest (largest D) triangle per cell"""
    q = c32(np.stack([U, Vv, D], -1).reshape(-1, 9)); ci = np.empty((nv, nu), np.int32); L_.pt_raster(q.ctypes.data, len(q), nu, nv, ci.ctypes.data); return ci
class Room(Kit):
    def __init__(s, name, eye=(0, 5, 0)):
        super().__init__(eye); s.name = name; s.lights = []; s.solids = []; s.marks = {}; s.glass = []; s.neon = []; s.live = []; s.sky = (0, 0, 0); s.names = []
    # -- things that are not baked
    def pane(s, F, w, h, d=.08, col='bcd2dc', a=.82): s.glass.append(dict(p=[round(float(v), 4) for v in F.p], r=np.round(F.R, 5).ravel().tolist(), s=[w, h, d], c=col, a=a))
    def solid(s, F, w, h, d, F2=None): s.solids.append(dict(p=[round(float(v), 4) for v in F.p], r=np.round(F.R, 5).ravel().tolist(), s=[w, h, d]))
    def mark(s, name, p, yaw=0): s.marks[name] = [round(float(v), 4) for v in p]+[yaw]
    def bulb(s, p, col, rng, power, night=False): s.live.append(dict(p=[float(v) for v in p], c=col, r=rng, b=power, night=night))
    # -- lamps
    def panel(s, F, w, h, col, power, show=True, neon=False, d=.03):
        """glowing panel facing +z of F. power: radiance. show: its face is drawn (neon: as a live glowing part)"""
        c = lin(hexc(col))*power; q = np.zeros(1, LIGHT)[0]; q['p'] = F.p; q['u'] = F.R[:, 0]*w/2; q['v'] = F.R[:, 1]*h/2; q['n'] = F.R[:, 2]; q['c'] = c; q['type'] = 0; n = max(1, int(round(w/1.6))) if w > 14*h else 1; m = max(1, int(round(h/1.6))) if h > 14*w else 1
        for i in range(n):
            for j in range(m): k = q.copy(); k['p'] = F([-w/2+w*(i+.5)/n, -h/2+h*(j+.5)/m, 0]); k['u'] = q['u']/n; k['v'] = q['v']/m; s.lights.append(k)
        if neon: s.neon.append(dict(p=[round(float(v), 4) for v in F.p], r=np.round(F.R, 5).ravel().tolist(), s=[w, h, d], c=col))
        elif show: s.add(np.array([[F([-w/2, -h/2, 0]), F([w/2, -h/2, 0])], [F([-w/2, h/2, 0]), F([w/2, h/2, 0])]]), 'steel', 'ffffff', out=F([0, 0, 9]), dens=.25); s.P[-1]['em'] = np.minimum(c, 40); s.P[-1]['cast'] = False
    def spot(s, p, to, col, power, angle=30, soft=.55, r=.12):
        q = np.zeros(1, LIGHT)[0]; q['p'] = p; q['n'] = unit(np.asarray(to, float)-np.asarray(p, float)); q['c'] = lin(hexc(col))*power; q['co'] = math.cos(math.radians(angle)); q['ci'] = math.cos(math.radians(angle*(1-soft))); q['r'] = r; q['type'] = 1; s.lights.append(q.copy())
    def globe(s, p, col, power, r=.15): q = np.zeros(1, LIGHT)[0]; q['p'] = p; q['c'] = lin(hexc(col))*power; q['r'] = r; q['type'] = 2; s.lights.append(q.copy())
    # -- shapes
    def flat(s, F, w, h, mat, col, nx=1, ny=1, **k):
        """rectangle in the xy plane of F, facing +z, texture upright: rows run up"""
        U, W = np.linspace(-w/2, w/2, nx+1), np.linspace(-h/2, h/2, ny+1); s.add(np.array([F(np.stack([U, np.full(len(U), v), np.zeros(len(U))], 1)) for v in W]), mat, col, out=F([0, 0, 1e3]), **k)
    def block(s, F, w, h, d, mat, col, skip='', solid=False, **k):
        """sharp box centred on F, six flat sides (l r b t k f)"""
        for nm, R, a, b, z in (('f', np.eye(3), w, h, d/2), ('k', RY(math.pi), w, h, d/2), ('r', RY(math.pi/2), d, h, w/2), ('l', RY(-math.pi/2), d, h, w/2), ('t', RX(-math.pi/2), w, d, h/2), ('b', RX(math.pi/2), w, d, h/2)):
            if nm not in skip: G = Frame(F.p, F.R @ R); s.flat(G.at(0, 0, z), a, b, mat, col, **k)
        if solid: s.solid(F, w, h, d)
    def solidpoly(s, F, tris, loops, depth, mat, col, side=None, back=False, **k):
        """extruded polygons: tris (n,3,2) as the front at z=depth, loops as the rim"""
        T = np.asarray(tris, float); e_, g_ = T[:, 1]-T[:, 0], T[:, 2]-T[:, 0]; a = e_[:, 0]*g_[:, 1]-e_[:, 1]*g_[:, 0]; T = np.where((a < 0)[:, None, None], T[:, ::-1], T); v = F(np.c_[T.reshape(-1, 2), np.full(len(T)*3, depth)]); f = np.arange(len(v)).reshape(-1, 3); s.rawmesh(v, f, np.tile(F.R[:, 2], (len(v), 1)), mat, col, **k)
        if depth > 0:
            sm, sc = side or (mat, col); vv, nn = [], []
            for L in loops:
                L = np.asarray(L, float); area = .5*np.sum(L[:, 0]*np.roll(L[:, 1], -1)-np.roll(L[:, 0], -1)*L[:, 1])
                for i in range(len(L)):
                    p, q = L[i], L[(i+1) % len(L)]
                    vv += [[*p, 0], [*q, 0], [*q, depth], [*p, 0], [*q, depth], [*p, depth]]; t = q-p; nn += [[t[1], -t[0], 0]]*6
            vv = np.array(vv); nn = unit(np.array(nn, float)); s.rawmesh(F(vv), np.arange(len(vv)).reshape(-1, 3), nn @ F.R.T, sm, sc, orient=True, **k)
    def rawmesh(s, v, f, n, mat, col, color=None, tex=None, dens=1., orient=False, **k):
        """free mesh; color: per triangle (n,3) or None"""
        v, f, n = np.asarray(v, float), np.asarray(f), np.asarray(n, float); fn = np.cross(v[f[:, 1]]-v[f[:, 0]], v[f[:, 2]]-v[f[:, 0]]); bad = (fn*n[f].mean(1)).sum(1) < 0; f = np.where(bad[:, None], f[:, ::-1], f)
        s.raw(v, f, n, mat, col, tex=tex, dens=dens); s.P[-1]['fc'] = color; s.P[-1].update(k)
    def letters(s, F, text, fam, height, depth, mat, col, side=None, track=0., centre=True, **k):
        g, w = glyphs(text, fam, height, track); x0 = -w/2 if centre else 0; T, Ls = [], []
        for o, hs in g:
            t = earcut([tuple(q) for q in o], [[tuple(q) for q in h] for h in hs])
            if len(t): T.append(t+[x0, 0])
            A = lambda p: .5*np.sum(p[:, 0]*np.roll(p[:, 1], -1)-np.roll(p[:, 0], -1)*p[:, 1])
            Ls.append((o if A(o) > 0 else o[::-1])+[x0, 0]); Ls += [(h if A(h) < 0 else h[::-1])+[x0, 0] for h in hs]
        s.solidpoly(F, np.concatenate(T), Ls, depth, mat, col, side=side, **k); return w
    def mesh(s, tri, color, F, scale=1., mat='poly', dens=1., crease=40, **k):
        """imported triangles (n,3,3) with a colour each, standing in frame F"""
        import normals, cmesh
        T = np.asarray(tri, float)*scale; v, f = cmesh.weld(T, 1e-5); ok = (f[:, 0] != f[:, 1]) & (f[:, 1] != f[:, 2]) & (f[:, 0] != f[:, 2]); f = f[ok]; color = np.asarray(color)[ok]; fn = unit(np.cross(v[f[:, 1]]-v[f[:, 0]], v[f[:, 2]]-v[f[:, 0]]))
        vn = np.zeros((len(f), 3, 3)); acc = {}
        for i in range(3): vn[:, i] = fn
        # smooth corners: neighbours within the crease angle
        vi = f.ravel(); fi = np.repeat(np.arange(len(f)), 3); o = np.argsort(vi, kind='stable'); st = np.flatnonzero(np.r_[True, vi[o][1:] != vi[o][:-1]]); cn = np.diff(np.r_[st, len(vi)]); N = np.zeros((len(vi), 3)); cc = math.cos(math.radians(crease)); ar = np.linalg.norm(np.cross(v[f[:, 1]]-v[f[:, 0]], v[f[:, 2]]-v[f[:, 0]]), axis=1)
        for c in np.unique(cn):
            q = st[cn == c]; ii = o[q[:, None]+np.arange(c)]; U = fn[fi[ii]]; A = U*ar[fi[ii]][..., None]; d = np.einsum('ijk,ilk->ijl', U, U) > cc; N[ii.reshape(-1)] = np.einsum('ijl,ilk->ijk', d.astype(float), A).reshape(-1, 3)
        N = unit(N); vv = v[vi]; s.rawmesh(F(vv), np.arange(len(vv)).reshape(-1, 3), N @ F.R.T, mat, '808080', color=color, dens=dens, **k)
    def thing(s, skin, F, target=2000, scale=1., dens=1., crease=50, tint=None, **k):
        """an imported thing with its own pictures; stands on y=0 of F"""
        T = skin.mesh(target); s.mesh(T, np.zeros((len(T), 3)), F, scale, 'poly', dens=dens, crease=crease, **k); q = s.P[-1]; q['fc'] = None; sk = skin if tint is None else type('T', (), dict(color=lambda _, P, N, sk=skin, tint=tint: np.clip(tint(sk.color(P, N)), 0, 1)))(); q['skin'] = (sk, Inv(F), scale)
    # -- light -----------------------------------------------------------------------------------------------------------------
    def bake(s, dens=24., pages=5, rays=100, bounces=3, mul=1, expo=1., size=SIZE, half=2, tone=None):
        t0 = time.time(); C = []
        for p in s.P:
            cs = chartsof2(p); C += cs
            for c in cs: c['p0'] = p['P'][0, 0] if 'P' in p else p['raw'][0][0]
        lo, hi = 4., dens
        if packn(C, hi, size, False) > pages:
            for _ in range(14):
                d = (lo+hi)/2
                if packn(C, d, size, False) <= pages: lo = d
                else: hi = d
            hi = lo
        np_ = packn(C, hi, size, True); print(f'  {s.name}: {len(s.P)} surfaces, {len(C)} charts, {np_} pages, {hi:.1f} px/stud'); s.px = hi
        pages = np_; T, UV, PG, AL, EM = [], [], [], [], []
        alb = np.zeros((pages, size, size, 3), F32)
        for c in C:
            X, Y, w, h = c['rect']; P, N = samplechart2(c, w, h); c['al'] = lin(paint(c, P, N, w, h)).astype(F32); alb[c['pg'], Y:Y+h, X:X+w] = c['al']
        G = {}
        for p in s.P:
            v, f, n, uv, pg = finish2(p, size); p['fin'] = (v, f, n, uv, pg); G_ = v[f].reshape(-1, 9); q = uv[f]*size; T.append(G_); UV.append(q.reshape(-1, 6)); PG.append(pg); m = q.mean(1); a = alb[pg, np.clip(m[:, 1].astype(int), 0, size-1), np.clip(m[:, 0].astype(int), 0, size-1)]
            fn = unit(np.cross(v[f[:, 1]]-v[f[:, 0]], v[f[:, 2]]-v[f[:, 0]])); AL.append(np.c_[a, fn]); e = p.get('em'); EM.append(np.tile(np.r_[e if e is not None else np.zeros(3), 1. if e is not None and not p.get('glow') else 0.], (len(f), 1)))
        cast = np.concatenate([np.full(len(t), p.get('cast', True)) for t, p in zip(T, s.P)]); T, UV, PG, AL, EM = (np.concatenate(a)[cast] for a in (T, UV, PG, AL, EM)); T = c32(T); s.tri = T
        sc = L_.rt_new(T.ctypes.data, len(T), None); s.sc = sc; print(f'  {len(T)} triangles, {len(s.lights)} lamps, {time.time()-t0:.0f} s'); t0 = time.time()
        ps, ns, i0 = [], [], 0
        for c in C:
            X, Y, w, h = c['rect']; k = 1 if min(w, h) < 14 or c['p'].get('fine') else half; c['aw'], c['ah'] = max(w//k, 1), max(h//k, 1); a, b = samplechart2(c, c['aw'], c['ah']); ps.append(a.reshape(-1, 3)); ns.append(b.reshape(-1, 3)); c['ai'] = i0; i0 += c['aw']*c['ah']
        ps, ns = c32(np.concatenate(ps)), c32(np.concatenate(ns)); s.valid(C, ps, ns); lt = np.array(s.lights, LIGHT) if s.lights else np.zeros(0, LIGHT); D = np.zeros_like(ps); L_.pt_direct(sc, ps.ctypes.data, ns.ctypes.data, len(ps), lt.ctypes.data, len(lt), mul, D.ctypes.data); print(f'  direct {len(ps)} texels {time.time()-t0:.0f} s'); t0 = time.time()
        def spread(v, blur=0.):
            E = np.zeros((pages, size, size, 3), F32)
            for c in C:
                X, Y, w, h = c['rect']; a = v[c['ai']:c['ai']+c['aw']*c['ah']].reshape(c['ah'], c['aw'], 3)
                m = c.get('ok')
                if m is not None:
                    q = m.astype(F32); num = cv2.GaussianBlur(a*q[..., None], (0, 0), 2.2); den = cv2.GaussianBlur(q, (0, 0), 2.2); big = cv2.GaussianBlur(a*q[..., None], (0, 0), 9)/np.maximum(cv2.GaussianBlur(q, (0, 0), 9), 1e-4)[..., None]; a = np.where(m[..., None], a, np.where((den > .02)[..., None], num/np.maximum(den, 1e-4)[..., None], big)).astype(F32)
                elif blur and min(a.shape[:2]) > 5: a = cv2.GaussianBlur(a, (0, 0), blur, borderType=cv2.BORDER_REPLICATE)
                c['E'] = a if a.shape[:2] == (h, w) else cv2.resize(a, (w, h), interpolation=cv2.INTER_LINEAR); E[c['pg'], Y:Y+h, X:X+w] = c['E']
            return E
        UV, PG, AL, EM, sky = c32(UV), c32(PG, np.int32), c32(AL), c32(EM), c32(s.sky); I = np.zeros_like(ps); D = np.minimum(D, 60)
        for b in range(bounces):
            E = spread(D+I); r = rays if b == bounces-1 else max(16, rays//4); L_.pt_gather(sc, ps.ctypes.data, ns.ctypes.data, len(ps), r, UV.ctypes.data, PG.ctypes.data, AL.ctypes.data, EM.ctypes.data, E.ctypes.data, size, size, sky.ctypes.data, I.ctypes.data)
        print(f'  bounces {time.time()-t0:.0f} s'); s.img = {}
        E = spread(D, .55)+spread(I, 1.3); tone = tone or s.tone
        for k in range(pages): s.img[k] = np.full((size, size, 3), .12, F32)
        for c in C:
            X, Y, w, h = c['rect']; e = E[c['pg'], Y:Y+h, X:X+w]; col = c['al']*e*(expo/math.pi); em = c['p'].get('em')
            if em is not None: col = col+np.asarray(em, F32)*expo
            if c['p'].get('emt'): col = col+c['al']*c['p']['emt']
            rgb = tone(col); im = s.img[c['pg']]; im[Y:Y+h, X:X+w] = rgb; im[Y:Y+h, X+w] = rgb[:, -1]; im[Y+h, X:X+w] = rgb[-1]; im[Y+h, X+w] = rgb[-1, -1]
            if X: im[Y:Y+h, X-1] = rgb[:, 0]
            if Y: im[Y-1, X:X+w] = rgb[0]
            if X and Y: im[Y-1, X-1] = rgb[0, 0]
        s.pages = {k: (np.clip(v, 0, 1)*255+.5).astype(np.uint8) for k, v in s.img.items()}; s.C = C; return s
    def valid(s, C, ps, ns):
        """cells of imported meshes that lie under another skin of the same thing get their light from the neighbours"""
        L = [c for c in C if 'raw' in c['p']]
        if not L: return
        k = np.concatenate([np.arange(c['ai'], c['ai']+c['aw']*c['ah']) for c in L]); o, d = c32(ps[k]+ns[k]*.004), c32(ns[k]); n = len(k); i = np.empty(n, np.int32); t = np.empty(n, F32); uv = np.empty((n, 2), F32); tm = np.full(n, .11, F32)
        L_.rt_trace(s.sc, o.ctypes.data, d.ctypes.data, tm.ctypes.data, n, 1, i.ctypes.data, t.ctypes.data, uv.ctypes.data); a = 0
        for c in L: m = c['aw']*c['ah']; c['ok'] = (i[a:a+m] < 0).reshape(c['ah'], c['aw']); a += m
    @staticmethod
    def tone(x): # filmic shoulder, a little contrast, then sRGB
        x = np.maximum(x, 0)*1.0; y = (x*(2.51*x+.03))/(x*(2.43*x+.59)+.14); return np.clip(y, 0, 1)**(1/2.2)
    def out(s, folder='/home/claude/rooms/out'):
        os.makedirs(folder, exist_ok=True); G = {}
        for p in s.P:
            v, f, n, uv, pg = p['fin']
            for k in np.unique(pg): q = f[pg == k]; g = G.setdefault(int(k), dict(v=[], f=[], n=[], uv=[], o=0)); u = np.unique(q); r = np.zeros(len(v), int); r[u] = np.arange(len(u)); g['v'].append(v[u]); g['f'].append(r[q]+g['o']); g['n'].append(n[u]); g['uv'].append(uv[u]); g['o'] += len(u)
        M = []; tri = 0
        for k, g in sorted(G.items()):
            v, f, n, uv = (np.concatenate(g[a]) for a in ('v', 'f', 'n', 'uv')); tri += len(f)
            for i in range(0, len(f), 19000): ff = f[i:i+19000]; u = np.unique(ff); r = np.zeros(len(v), int); r[u] = np.arange(len(u)); M.append((f'P{k}{chr(97+i//19000)}', v[u], r[ff], n[u], uv[u], k))
        path = f'{folder}/{s.name}.glb'; K3.write(path, M, s.pages, q=92); js = dict(solids=s.solids, marks=s.marks, glass=s.glass, neon=s.neon, live=s.live); json.dump(js, open(f'{folder}/{s.name}.json', 'w'))
        for k, im in s.pages.items(): cv2.imwrite(f'{folder}/{s.name}_{k}.jpg', im[..., ::-1])
        print(f'  written {path} {os.path.getsize(path)/1e6:.1f} MB, {tri} triangles, {len(M)} meshes'); return M
    # -- look at it: what a player sees, straight from the pages
    def view(s, eye, to, fov=70, W=960, H=540, path=None, glass=True):
        eye, to = np.asarray(eye, float), np.asarray(to, float); z = unit(to-eye); x = unit(np.cross(z, [0, 1, 0])); y = np.cross(x, z); t = math.tan(math.radians(fov/2)); u, v = np.meshgrid((np.arange(W*2)+.5)/W-1, 1-(np.arange(H*2)+.5)/H); d = unit(z+x*(u*t*W/H)[..., None]+y*(v*t)[..., None]).reshape(-1, 3)
        tris, uvs, pgs = [], [], []
        for p in s.P: a, f, n, uv, pg = p['fin']; tris.append(a[f].reshape(-1, 9)); uvs.append(uv[f]); pgs.append(pg)
        if not hasattr(s, 'vs'): s.vt = c32(np.concatenate(tris)); s.vu = np.concatenate(uvs); s.vp = np.concatenate(pgs); s.vs = L_.rt_new(s.vt.ctypes.data, len(s.vt), c32(np.ones(len(s.vt)), np.int32).ctypes.data)
        o = c32(np.broadcast_to(eye, d.shape)); d = c32(d); i = np.empty(len(d), np.int32); tt = np.empty(len(d), F32); uv = np.empty((len(d), 2), F32); L_.rt_trace(s.vs, o.ctypes.data, d.ctypes.data, None, len(d), 0, i.ctypes.data, tt.ctypes.data, uv.ctypes.data)
        im = np.zeros((len(d), 3)); ok = i >= 0; j = i[ok]; w = uv[ok]; q = s.vu[j]; m = q[:, 0]*(1-w[:, :1]-w[:, 1:])+q[:, 1]*w[:, :1]+q[:, 2]*w[:, 1:]; px = np.stack([s.pages[k] for k in sorted(s.pages)]); S = px.shape[1]; fx, fy = m[:, 0]*S-.5, m[:, 1]*S-.5; x0, y0 = np.floor(fx).astype(int), np.floor(fy).astype(int); ax, ay = (fx-x0)[:, None], (fy-y0)[:, None]; g = lambda a, b: px[s.vp[j], np.clip(b, 0, S-1), np.clip(a, 0, S-1)].astype(float)
        im[ok] = (g(x0, y0)*(1-ax)+g(x0+1, y0)*ax)*(1-ay)+(g(x0, y0+1)*(1-ax)+g(x0+1, y0+1)*ax)*ay; im = im.reshape(2*H, 2*W, 3); tm = np.where(ok, tt, 1e9).reshape(2*H, 2*W)
        for kind, L in (('n', s.neon), ('g', s.glass if glass else [])):
            for g_ in L:
                R = np.array(g_['r']).reshape(3, 3); oo = (eye-np.array(g_['p'])) @ R; dd = (d @ R).reshape(2*H, 2*W, 3); hs = np.array(g_['s'])/2
                with np.errstate(divide='ignore', invalid='ignore'): a = (-hs-oo)/dd; b = (hs-oo)/dd
                t0 = np.minimum(a, b).max(-1); t1 = np.maximum(a, b).min(-1); hit = (t0 < t1) & (t1 > 0) & (t0 < tm); col = hexc(g_['c'])*255
                if kind == 'n': im[hit] = np.minimum(255, col*.75+80); tm = np.where(hit, t0, tm)
                else: al = 1-g_['a']; im[hit] = im[hit]*(1-al)+col*al*.8+6
        im = cv2.resize(np.clip(im, 0, 255).astype(np.uint8), (W, H), interpolation=cv2.INTER_AREA)
        if path: cv2.imwrite(path, im[..., ::-1])
        return im
def samplechart2(c, w, h): # imported meshes: no mixing of near and far
    if 'pos' not in c: return samplechart(c, w, h)
    H, W = c['pos'].shape[:2]; y = np.minimum(((np.arange(h)+.5)/h*H).astype(int), H-1); x = np.minimum(((np.arange(w)+.5)/w*W).astype(int), W-1); return c['pos'][y][:, x], c['nor'][y][:, x]
def packn(C, d, size, keep):
    L = []
    for c in C: q = c['p']['dens']; L.append((min(max(int(math.ceil(c['H']*d*q)), 2), size-4), min(max(int(math.ceil(c['W']*d*q)), 2), size-4), c))
    L.sort(key=lambda t: (-t[0], -t[1])); shelves = []; pg = 0; y = 1
    for h, w, c in L:
        put = False
        for sh in shelves:
            if sh[2]+w+2 <= size and h <= sh[3] and h >= sh[3]*.55: put = True; break
        if not put:
            if y+h+2 > size: pg += 1; y = 1
            sh = [pg, y, 1, h]; shelves.append(sh); y += h+2
        if keep: c['rect'] = (sh[2], sh[1], w, h); c['pg'] = sh[0]
        sh[2] += w+2
    return pg+1
def chartsof2(p):
    if 'raw' not in p: return chartsof(p)
    v, f, n = p['raw']; fn = np.cross(v[f[:, 1]]-v[f[:, 0]], v[f[:, 2]]-v[f[:, 0]]); ax = np.abs(fn).argmax(1); sg = np.sign(fn[np.arange(len(f)), ax]).astype(int); p['uvq'] = []; out = []; res = 48*p['dens']
    for a in range(3):
        for q in (-1, 1):
            sel = np.where((ax == a) & (sg == q))[0]
            if not len(sel): continue
            u, w = [(2, 1), (0, 2), (0, 1)][a]; T = v[f[sel]]; lo = T.reshape(-1, 3).min(0); hi = T.reshape(-1, 3).max(0); W, H = max(hi[u]-lo[u], .02), max(hi[w]-lo[w], .02); nu, nv = min(max(int(W*res), 4), 1000), min(max(int(H*res), 4), 1000)
            U = (T[..., u]-lo[u])/W*nu; Q = (T[..., w]-lo[w])/H*nv; ci = rasterc(U, Q, T[..., a]*q, nu, nv); ok = ci >= 0; pos = np.zeros((nv, nu, 3)); nor = np.zeros((nv, nu, 3)); gx, gy = np.meshgrid(np.arange(nu)+.5, np.arange(nv)+.5); cc = ci[ok]; X_, Y_ = gx[ok], gy[ok]; A_, B_, C_ = (np.stack([U[cc, i], Q[cc, i]], 1) for i in range(3))
            dt = (B_[:, 0]-A_[:, 0])*(C_[:, 1]-A_[:, 1])-(C_[:, 0]-A_[:, 0])*(B_[:, 1]-A_[:, 1]); dt = np.where(np.abs(dt) < 1e-9, 1e-9, dt); w1 = np.clip(((X_-A_[:, 0])*(C_[:, 1]-A_[:, 1])-(C_[:, 0]-A_[:, 0])*(Y_-A_[:, 1]))/dt, 0, 1); w2 = np.clip(((B_[:, 0]-A_[:, 0])*(Y_-A_[:, 1])-(X_-A_[:, 0])*(B_[:, 1]-A_[:, 1]))/dt, 0, 1-w1)
            bc = np.stack([1-w1-w2, w1, w2], 1)[..., None]; pos[ok] = (T[cc]*bc).sum(1); nor[ok] = unit((n[f[sel[cc]]]*bc).sum(1)); fc = p.get('fc'); img = None
            if fc is not None: img = np.zeros((nv, nu, 3)); img[ok] = fc[sel[cc]]
            if p.get('skin') is not None: sk, inv, sc_ = p['skin']; img = np.zeros((nv, nu, 3)); img[ok] = sk.color(inv(pos[ok])/sc_, inv.turn(nor[ok]))
            m = (~ok).astype(np.uint8)
            if m.any() and ok.any():
                _, lab = cv2.distanceTransformWithLabels(m, cv2.DIST_L2, 5, labelType=cv2.DIST_LABEL_PIXEL); yy, xx = np.where(ok); lut = np.zeros(lab.max()+1, int); lut[lab[yy, xx]] = np.arange(len(yy)); k = lut[lab]; pos = pos[yy[k], xx[k]]; nor = nor[yy[k], xx[k]]
                if img is not None: img = img[yy[k], xx[k]]
            c = dict(p=p, W=W, H=H, pos=pos, nor=nor)
            if img is not None: c['img'] = img
            out.append(c); p['uvq'].append((sel, c, np.stack([(T[..., u]-lo[u])/W, (T[..., w]-lo[w])/H], -1)))
    return out
def finish2(p, size):
    """v, f, n, uv, page of every triangle"""
    if 'raw' not in p: v, f, n, uv = K3._finish(p, size); return v, f, n, uv, np.full(len(f), p['chart']['pg'])
    v, f, n = p['raw']; uv = np.zeros((len(f), 3, 2)); pg = np.zeros(len(f), int)
    for sel, c, q in p['uvq']: X, Y, w, h = c['rect']; uv[sel] = np.stack([X+.5+q[..., 0]*(w-1), Y+.5+q[..., 1]*(h-1)], -1)/size; pg[sel] = c['pg']
    vi = f.ravel(); kk = np.c_[vi, np.round(uv.reshape(-1, 2)*size*4).astype(int), np.repeat(pg, 3)]; _, first, inv = np.unique(kk, axis=0, return_index=True, return_inverse=True); return v[vi[first]], inv.ravel().reshape(-1, 3), n[vi[first]], uv.reshape(-1, 2)[first], pg
class Inv: # from the room back into the frame a thing stands in
    def __init__(s, F): s.p, s.R = F.p, F.R
    def __call__(s, q): return (np.asarray(q)-s.p) @ s.R
    def turn(s, n): return np.asarray(n) @ s.R
class Skin:
    """a glb with its pictures: triangles for the room (made fewer) and the colour of any point of its surface"""
    def __init__(s, path, turn=None, height=None, length=None, drop=(), toward=None, only=None):
        sys.path[:0] = [q for q in ('/home/claude/ai-startup-sit/tools/cars', '/home/claude/tools') if q not in sys.path]
        import gltf, texbake; j, b, P = gltf.prims(path); T, U, M = [], [], []; s.mats = {}
        for p in P:
            nm = '/'.join(str(x) for x in p['names'])
            m = p['mat']; nm += '/'+str(j['materials'][m].get('name')) if m is not None else ''
            if any(d in nm for d in drop) or only and only not in nm: continue
            k = -1 if m is None else m
            if k not in s.mats:
                fac, im, tc = np.array([.6, .6, .6]), None, 0
                if m is not None:
                    mat = j['materials'][m]; pbr = mat.get('pbrMetallicRoughness', {})
                    if 'KHR_materials_pbrSpecularGlossiness' in mat.get('extensions', {}): q = mat['extensions']['KHR_materials_pbrSpecularGlossiness']; pbr = dict(baseColorFactor=q.get('diffuseFactor'), baseColorTexture=q.get('diffuseTexture'))
                    fac = np.array((pbr.get('baseColorFactor') or [1, 1, 1, 1])[:3])**(1/2.2); t = pbr.get('baseColorTexture')
                    if t:
                        d = texbake.decode(j, b, t['index'])
                        if d is not None: im = d[0][..., :3].astype(F32)/255; tc = t.get('texCoord', 0)
                s.mats[k] = (im, fac, tc)
            ff = p['f']; nq = p['p']['attributes'].get('NORMAL')
            if nq is not None: # some files wind their triangles the wrong way round
                nw = gltf.acc(j, b, nq).astype(float) @ np.linalg.inv(p['M'][:3, :3]); q_ = p['v'][ff]; w_ = (np.cross(q_[:, 1]-q_[:, 0], q_[:, 2]-q_[:, 0])*nw[ff].sum(1)).sum(1) < 0; ff = np.where(w_[:, None], ff[:, ::-1], ff)
            for key, v_ in (toward or {}).items(): # parts that must look one way (given in the raw axes of the file)
                if key in nm: q_ = p['v'][ff]; w_ = np.cross(q_[:, 1]-q_[:, 0], q_[:, 2]-q_[:, 0]) @ np.asarray(v_, float) < 0; ff = np.where(w_[:, None], ff[:, ::-1], ff)
            tr = p['v'][ff]; a = p['p']['attributes'].get('TEXCOORD_%d' % s.mats[k][2]); T.append(tr); U.append(gltf.acc(j, b, a).astype(float)[ff] if a is not None else np.zeros((len(tr), 3, 2))); M.append(np.full(len(tr), k))
        T, s.U, s.M = np.concatenate(T).astype(float), np.concatenate(U), np.concatenate(M)
        if turn is not None: T = T @ np.asarray(turn).T
        q = T.reshape(-1, 3); lo, hi = q.min(0), q.max(0); T = T-[(lo[0]+hi[0])/2, lo[1], (lo[2]+hi[2])/2]; k = height/(hi-lo)[1] if height else length/(hi-lo)[0] if length else 1.; s.T = T*k; s.size = (hi-lo)*k
        t32 = c32(s.T.reshape(-1, 9)); s.t32 = t32; s.h = L_.rt_new(t32.ctypes.data, len(t32), None); s.low = {}
    def color(s, P, N, reach=None):
        r = reach or max(.03, .02*float(np.max(s.size))); n = len(P); best = np.full(n, 1e9, F32); I = np.full(n, -1, np.int32); W = np.zeros((n, 2), F32)
        for sg in (1, -1):
            o, d = c32(P+N*r*sg), c32(-N*sg); i = np.empty(n, np.int32); t = np.empty(n, F32); uv = np.empty((n, 2), F32); tm = np.full(n, 2*r, F32); L_.rt_trace(s.h, o.ctypes.data, d.ctypes.data, tm.ctypes.data, n, 0, i.ctypes.data, t.ctypes.data, uv.ctypes.data); e = np.where(i >= 0, np.abs(t-r)+(0 if sg > 0 else 1e-4), 1e9); m = e < best; best[m] = e[m]; I[m] = i[m]; W[m] = uv[m]
        out = np.zeros((n, 3)); mean = None
        for k, (im, fac, tc) in s.mats.items():
            m = (I >= 0) & (s.M[np.maximum(I, 0)] == k)
            if not m.any(): continue
            if im is None: out[m] = fac; continue
            q = s.U[I[m]]; w = W[m]; u = q[:, 0]*(1-w[:, :1]-w[:, 1:])+q[:, 1]*w[:, :1]+q[:, 2]*w[:, 1:]; h_, w_ = im.shape[:2]; f = 1
            sm = im if max(h_, w_) <= 512 else cv2.resize(im, (512, 512*h_//w_), interpolation=cv2.INTER_AREA); h_, w_ = sm.shape[:2]; out[m] = sm[np.clip((np.mod(u[:, 1], 1)*h_).astype(int), 0, h_-1), np.clip((np.mod(u[:, 0], 1)*w_).astype(int), 0, w_-1)]*fac
        bad = I < 0
        if bad.any() and (~bad).any(): out[bad] = np.median(out[~bad], 0)
        return out
    def mesh(s, target):
        if target not in s.low:
            import cmesh
            if len(s.T) <= target: s.low[target] = s.T
            else: v, f = cmesh.weld(s.T, 1e-5*float(np.max(s.size))); f = f[(f[:, 0] != f[:, 1]) & (f[:, 1] != f[:, 2]) & (f[:, 0] != f[:, 2])]; v2, f2, al = cmesh.qem(v, f, np.zeros(len(f), np.int32), 1., .05, target); s.low[target] = v2[f2][al]
        return s.low[target]
# ---- ready pieces from files ----------------------------------------------------------------------------------------------------
def load(path, target=None):
    """triangles and colours (sRGB) of a glb"""
    sys.path[:0] = [q for q in ('/home/claude/ai-startup-sit/tools/guns', '/home/claude/ai-startup-sit/tools/cars', '/home/claude/tools') if q not in sys.path]
    import gv, cmesh; T, C, N = gv.load(path); i = 0; keep = np.ones(len(T), bool); lab = np.zeros(len(T), np.int32)
    for k, (nm, n, m) in enumerate(N):
        if nm and nm[-1].startswith('REF'): keep[i:i+n] = False
        lab[i:i+n] = k; i += n
    T, C, lab = T[keep], C[keep], lab[keep]
    if target and len(T) > target:
        cols = np.array([C[lab == k].mean(0) if (lab == k).any() else [0, 0, 0] for k in range(lab.max()+1)]); v, f = cmesh.weld(T, 1e-5); v2, f2, al = cmesh.qem(v, f, lab, 1., .05, target); return v2[f2][al], cols[lab[al]]
    return T, C
