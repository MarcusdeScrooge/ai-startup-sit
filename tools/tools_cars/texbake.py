"""Texture transfer for v3 car kits.

Every final triangle (after classification, visibility cleaning, seam cuts and skinning groups) still lies on the
source triangle it was cut from, in the same car space. We find that triangle, take its UVs, and repack only the
UV islands that are actually used into one atlas per car (1024 px for player cars, 512 for traffic).
Untextured source materials and anything without a source (procedural engine bay, floor, door cards) become
small solid colour cells in the same atlas, so one material covers the whole car.
Paint (P), inner paint (N), glass and lamps are left untextured: the game recolours and lights them."""
import sys, re, numpy as np, cv2
sys.path.insert(0, '/home/claude/tools'); import gltf
from scipy.spatial import cKDTree
from scipy.sparse import coo_matrix
from scipy.sparse.csgraph import connected_components

TEXCATS = set('KCIXTMEULRA')
FLATMAT = re.compile(r'logo|badge|emblem|plate', re.I)   # brand marks and number plates: flat colour
PAD = 2
CELL = 8


def lin2srgb(x): return np.clip(x, 0, 1) ** (1 / 2.2)


def decode(j, b, ti):
    img = j['images'][j['textures'][ti]['source']]
    if 'bufferView' not in img: return None
    bv = j['bufferViews'][img['bufferView']]
    raw = np.frombuffer(b, np.uint8, bv['byteLength'], bv.get('byteOffset', 0))
    im = cv2.imdecode(raw, cv2.IMREAD_UNCHANGED)
    if im is None: return None
    if im.dtype != np.uint8: im = (im / 257).astype(np.uint8)
    if im.ndim == 2: im = np.stack([im] * 3, -1)
    if im.shape[2] == 4: rgb, a = im[..., 2::-1], im[..., 3]
    else: rgb, a = im[..., ::-1], None
    return np.ascontiguousarray(rgb), a


class Source:
    """All classified source triangles in car space with UVs, material and UV-island id."""

    def __init__(self, path, R, s, t, cfg):
        j, b, P = gltf.prims(path)
        self.mats = {}; T = []; UV = []; MAT = []; ISL = []; nisl = 0
        for p in P:
            cat = cfg['classify'](p['matname'] or '', ' '.join(p['names']), p)
            if cat is None or len(p['f']) == 0: continue
            v = ((p['v'] @ np.asarray(R, float).T) * s) - t
            f = p['f']; m = -1 if p['mat'] is None else p['mat']; md = self.material(j, b, m)
            T.append(v[f]); MAT.append(np.full(len(f), m))
            key = 'TEXCOORD_%d' % md['tc']
            if md['img'] is not None and key in p['p']['attributes']:
                uv = gltf.acc(j, b, p['p']['attributes'][key]).astype(np.float64)
                UV.append(uv[f])
                # islands: weld by position+uv so split-vertex exports still form islands
                q = np.c_[np.round(p['v'] / (np.abs(p['v']).max() + 1e-9) * 2e5), np.round(uv * 2e5)].astype(np.int64)
                _, wid = np.unique(q, axis=0, return_inverse=True); wid = wid.reshape(-1)
                ff = wid[f]; nv = wid.max() + 1
                g = coo_matrix((np.ones(len(ff) * 2), (np.r_[ff[:, 0], ff[:, 1]], np.r_[ff[:, 1], ff[:, 2]])), shape=(nv, nv))
                nc, lab = connected_components(g, directed=False)
                ISL.append(nisl + lab[ff[:, 0]]); nisl += nc
            else:
                UV.append(np.full((len(f), 3, 2), np.nan)); ISL.append(np.full(len(f), -1))
        self.T = np.concatenate(T); self.UV = np.concatenate(UV); self.MAT = np.concatenate(MAT); self.ISL = np.concatenate(ISL)
        n = np.cross(self.T[:, 1] - self.T[:, 0], self.T[:, 2] - self.T[:, 0])
        self.area = np.linalg.norm(n, axis=1) / 2; self.N = n / (2 * self.area[:, None] + 1e-12)
        # sample points for the nearest-triangle search: centroid, three inner points, a grid on big triangles
        pts = []; own = []
        c = self.T.mean(1)
        pts.append(c); own.append(np.arange(len(c)))
        for k in range(3): pts.append((2 * c + self.T[:, k]) / 3); own.append(np.arange(len(c)))
        edge = np.max(np.linalg.norm(self.T - np.roll(self.T, 1, 1), axis=2), 1)
        big = np.where(edge > .3)[0]
        for i in big:
            nsub = int(min(40, np.ceil(edge[i] / .2)))
            ii, jj = np.mgrid[0:nsub + 1, 0:nsub + 1]; sel = ii + jj <= nsub
            a = ii[sel] / nsub; bb = jj[sel] / nsub
            q = self.T[i, 0] * (1 - a - bb)[:, None] + self.T[i, 1] * a[:, None] + self.T[i, 2] * bb[:, None]
            pts.append(q); own.append(np.full(len(q), i))
        self.pts = np.concatenate(pts); self.own = np.concatenate(own); self.tree = cKDTree(self.pts)

    def material(self, j, b, m):
        if m in self.mats: return self.mats[m]
        if m == -1:
            md = dict(img=None, flat=np.array([.5, .5, .5]), tc=0, name=''); self.mats[m] = md; return md
        mat = j['materials'][m]; pbr = mat.get('pbrMetallicRoughness', {})
        sg = mat.get('extensions', {}).get('KHR_materials_pbrSpecularGlossiness', {})
        fac = np.array((pbr.get('baseColorFactor') or sg.get('diffuseFactor') or [1, 1, 1, 1])[:3], float)
        t = pbr.get('baseColorTexture') or sg.get('diffuseTexture')
        name = mat.get('name', ''); img = None
        if t:
            d = decode(j, b, t['index'])
            if d is not None:
                rgb, a = d
                lin = (rgb.astype(np.float32) / 255) ** 2.2 * fac.astype(np.float32)
                if a is not None and mat.get('alphaMode', 'OPAQUE') != 'OPAQUE':
                    # cut-outs (grilles, decals) read as dark mesh: there is nothing behind them in Roblox
                    al = (a.astype(np.float32) / 255)[..., None]; lin = lin * al + .004 * (1 - al)
                img = (np.clip(lin, 0, 1) ** (1 / 2.2) * 255 + .5).astype(np.uint8)
        flat = lin2srgb(fac) if img is None else img.reshape(-1, 3).mean(0) / 255
        if img is not None and FLATMAT.search(name): img = None
        md = dict(img=img, flat=flat, tc=(t or {}).get('texCoord', 0), name=name)
        if img is not None:
            md['pyr'] = [img]
            while min(md['pyr'][-1].shape[:2]) > 8: md['pyr'].append(cv2.pyrDown(md['pyr'][-1]))
        self.mats[m] = md; return md

    def match(self, F, tol=.06, cat=None):
        """F: (M,3,3) final triangles. Returns source triangle index per triangle (-1 if none close)."""
        cen = F.mean(1); fn = np.cross(F[:, 1] - F[:, 0], F[:, 2] - F[:, 0])
        fn /= np.linalg.norm(fn, axis=1, keepdims=True) + 1e-12
        k = 40
        _, ix = self.tree.query(cen, k=k)
        cand = self.own[ix]                                       # (M,k)
        A = self.T[cand]                                           # (M,k,3,3)
        d = pt_tri_dist(np.repeat(cen[:, None, :], k, 1).reshape(-1, 3), A.reshape(-1, 3, 3)).reshape(-1, k)
        dot = np.abs((self.N[cand] * fn[:, None, :]).sum(2))
        score = d + .03 * (1 - dot) + np.where(dot < .5, 1.0, 0)
        if cat and cat in 'KCXIMEUT' and hasattr(self, 'CAT'): score = score + np.where(self.CAT[cand] == cat, 0, .05)   # black trim takes no colour from the paint next to it
        best = score.argmin(1); bi = cand[np.arange(len(F)), best]; bd = d[np.arange(len(F)), best]
        bi[(bd > tol) | (dot[np.arange(len(F)), best] < .5)] = -1
        return bi


def pt_tri_dist(p, T):
    """Distance from points p (n,3) to triangles T (n,3,3) (Ericson, closest point on triangle)."""
    a, b, c = T[:, 0], T[:, 1], T[:, 2]
    ab, ac, ap = b - a, c - a, p - a
    d1 = (ab * ap).sum(1); d2 = (ac * ap).sum(1)
    bp = p - b; d3 = (ab * bp).sum(1); d4 = (ac * bp).sum(1)
    cp = p - c; d5 = (ab * cp).sum(1); d6 = (ac * cp).sum(1)
    va = d3 * d6 - d5 * d4; vb = d5 * d2 - d1 * d6; vc = d1 * d4 - d3 * d2
    den = va + vb + vc; den = np.where(np.abs(den) < 1e-20, 1e-20, den)
    v = vb / den; w = vc / den
    q = a + ab * v[:, None] + ac * w[:, None]                     # interior
    # edges and vertices
    m = (va <= 0) & (d4 - d3 >= 0) & (d5 - d6 >= 0)
    t = np.clip((d4 - d3) / np.where((d4 - d3) + (d5 - d6) == 0, 1, (d4 - d3) + (d5 - d6)), 0, 1); q[m] = (b + (c - b) * t[:, None])[m]
    m = (vb <= 0) & (d2 >= 0) & (d6 <= 0)
    t = np.clip(d2 / np.where(d2 - d6 == 0, 1, d2 - d6), 0, 1); q[m] = (a + ac * t[:, None])[m]
    m = (vc <= 0) & (d1 >= 0) & (d3 <= 0)
    t = np.clip(d1 / np.where(d1 - d3 == 0, 1, d1 - d3), 0, 1); q[m] = (a + ab * t[:, None])[m]
    m = (d6 >= 0) & (d5 <= d6); q[m] = c[m]
    m = (d3 >= 0) & (d4 <= d3); q[m] = b[m]
    m = (d1 <= 0) & (d2 <= 0); q[m] = a[m]
    return np.linalg.norm(p - q, axis=1)


def bary(P, T):
    """Barycentric coordinates of points P (n,3) projected on triangles T (n,3,3), clamped inside."""
    a = T[:, 0]; v0 = T[:, 1] - a; v1 = T[:, 2] - a; v2 = P - a
    d00 = (v0 * v0).sum(1); d01 = (v0 * v1).sum(1); d11 = (v1 * v1).sum(1); d20 = (v2 * v0).sum(1); d21 = (v2 * v1).sum(1)
    den = d00 * d11 - d01 * d01; den = np.where(np.abs(den) < 1e-20, 1e-20, den)
    v = (d11 * d20 - d01 * d21) / den; w = (d00 * d21 - d01 * d20) / den
    B = np.clip(np.stack([1 - v - w, v, w], 1), 0, 1)
    return B / (B.sum(1, keepdims=True) + 1e-12)


def corner_uv(src, Pc, s_):
    """uv of every corner from the nearest source triangle of the same picture island (a simplified triangle covers many)"""
    want = np.repeat(src.ISL[s_], 3); nn = np.repeat(src.N[s_], 3, 0); out = np.zeros((len(Pc), 2)); k = 48
    for i in range(0, len(Pc), 60000):
        p = Pc[i:i+60000]; w = want[i:i+60000]; _, ix = src.tree.query(p, k=k); c = src.own[ix]
        d = pt_tri_dist(np.repeat(p[:, None], k, 1).reshape(-1, 3), src.T[c].reshape(-1, 3, 3)).reshape(-1, k)
        d = d + np.where(src.ISL[c] == w[:, None], 0, 1e3) + np.where(np.abs((src.N[c] * nn[i:i+60000][:, None]).sum(2)) < .3, .1, 0)
        b = d.argmin(1); r = np.arange(len(p)); bi = c[r, b]; bad = d[r, b] > 1e2; bi[bad] = np.repeat(s_, 3)[i:i+60000][bad]
        B = bary(p, src.T[bi]); out[i:i+60000] = np.einsum('nk,nkd->nd', B, src.UV[bi])
    return out.reshape(-1, 3, 2)


def shelf(rects, S):
    """rects: list of (w,h) incl. padding. Returns positions or None if they do not fit S x S."""
    order = sorted(range(len(rects)), key=lambda i: -rects[i][1]); pos = [None] * len(rects)
    x = y = sh = 0
    for i in order:
        w, h = rects[i]
        if w > S: return None
        if x + w > S: y += sh; x = 0; sh = 0
        if y + h > S: return None
        pos[i] = (x, y); x += w; sh = max(sh, h)
    return pos


def apply(meshes, src, S=1024, textured=lambda name: True):
    """meshes: list of (name, v, f, n, hexc, sk, facehex). Returns (meshes with uv, atlas RGB uint8 or None).
    facehex: per-face hex colour (unmatched triangles keep it) or None."""
    work = []
    for mi, m in enumerate(meshes):
        name, v, f, n, hexc, sk, fh = m
        if not textured(name) or len(f) == 0: continue
        F = v[f]; c_ = {'S': 1, 'Q': 3, 'O': 2, 'W': 3, 'H': 1}.get(name[0]); si = src.match(F, cat=name[c_] if c_ else None) if hasattr(src, 'CAT') else src.match(F)
        work.append((mi, si))
    if not work: return [planar(m) for m in meshes], None, None
    # --- islands in use, colours in use
    allsi = np.concatenate([w[1] for w in work]); used = np.unique(allsi[allsi >= 0])
    # texel budget by what the player sees: underbody and engine bay get a third, interior two thirds
    WT = {'U': .3, 'E': .35, 'I': .65, 'T': .8}
    twt = {}
    for mi, si in work:
        nm = meshes[mi][0]; c = {'S': 1, 'Q': 3, 'O': 2, 'W': 3, 'H': 1}.get(nm[0]); c = nm[c] if c else 'X'
        w = WT.get(c, 1.)
        for t in np.unique(si[si >= 0]): twt[t] = max(twt.get(t, 0), w)
    isl = src.ISL[used]; tex_used = used[isl >= 0]
    colors = {}

    def colcell(rgb):
        key = tuple((np.clip(rgb, 0, 1) * 255 + .5).astype(int))
        if key not in colors: colors[key] = len(colors)
        return colors[key]
    # islands: uv bbox, 3D area, uv pixel area
    islands = {}
    for t in tex_used:
        i = src.ISL[t]; m = src.MAT[t]; uv = src.UV[t]
        d = islands.setdefault(i, dict(mat=m, lo=uv.min(0), hi=uv.max(0), a3=0., auv=0., tris=[], wt=0.))
        d['wt'] = max(d['wt'], twt.get(t, 1.))
        d['lo'] = np.minimum(d['lo'], uv.min(0)); d['hi'] = np.maximum(d['hi'], uv.max(0))
        d['a3'] += src.area[t]; e1 = uv[1] - uv[0]; e2 = uv[2] - uv[0]; d['auv'] += abs(e1[0] * e2[1] - e1[1] * e2[0]) / 2
        d['tris'].append(t)
    # islands that share texels (mirrored or duplicated parts) share one rectangle
    rep = {i: i for i in islands}
    bymat = {}
    for i, d in islands.items(): bymat.setdefault(d['mat'], []).append(i)
    for m, lst in bymat.items():
        changed = True
        while changed:
            changed = False; lst = [i for i in lst if rep[i] == i]
            for a in range(len(lst)):
                da = islands[lst[a]]
                if rep[lst[a]] != lst[a]: continue
                for bb in range(a + 1, len(lst)):
                    if rep[lst[bb]] != lst[bb]: continue
                    db = islands[lst[bb]]
                    ilo = np.maximum(da['lo'], db['lo']); ihi = np.minimum(da['hi'], db['hi'])
                    inter = np.prod(np.maximum(ihi - ilo, 0))
                    aa = np.prod(da['hi'] - da['lo']); ab = np.prod(db['hi'] - db['lo'])
                    if inter > .3 * max(min(aa, ab), 1e-12):
                        da['lo'] = np.minimum(da['lo'], db['lo']); da['hi'] = np.maximum(da['hi'], db['hi'])
                        da['a3'] += db['a3']; da['auv'] += db['auv']; da['tris'] += db['tris']; da['wt'] = max(da['wt'], db['wt'])
                        rep[lst[bb]] = lst[a]; changed = True
    for i in list(rep):
        r = rep[i]
        while rep[r] != r: r = rep[r]
        rep[i] = r
    islands = {i: d for i, d in islands.items() if rep[i] == i}
    for i, d in islands.items():
        img = src.mats[d['mat']]['img']; H, W = img.shape[:2]
        d['bw'] = (d['hi'][0] - d['lo'][0]) * W; d['bh'] = (d['hi'][1] - d['lo'][1]) * H
        d['dens'] = np.sqrt(max(d['auv'] * W * H, 1e-9) / max(d['a3'], 1e-9))
    for d in islands.values():
        if src.mats[d['mat']]['name'].startswith('NYD_X'): d['wt'] = 3.   # number plates stay readable
    keys = list(islands)

    def sizes(D):
        out = {}
        for i in keys:
            d = islands[i]; fill = min(1., d['auv'] / max(np.prod(d['hi'] - d['lo']), 1e-12))
            # sparse islands (a few triangles spread over a big UV box) would waste the atlas: cheaper texels
            r = min(1., D * d['wt'] / d['dens'] * min(1., (fill / .35) ** .5))
            if d['bw'] * r * d['bh'] * r > S * S * .12: r = (S * S * .12 / max(d['bw'] * d['bh'], 1e-9)) ** .5
            out[i] = (min(S - 2 * PAD, max(1, int(np.ceil(d['bw'] * r)))), min(S - 2 * PAD, max(1, int(np.ceil(d['bh'] * r)))), r)
        return out
    # flat colours: untextured materials, unmatched triangles, tiny islands (decided after D is known)

    def layout(D):
        sz = sizes(D); tiny = {i for i in keys if sz[i][0] * sz[i][1] <= 4}
        ncol_est = 256 + len(tiny)
        cols = S // CELL; rows = int(np.ceil(ncol_est / cols))
        rects = [(S, rows * CELL)] + [(sz[i][0] + 2 * PAD, sz[i][1] + 2 * PAD) for i in keys if i not in tiny]
        pos = shelf(rects, S)
        return pos, sz, tiny, rows
    lo_, hi_ = .5, 4000.
    best = None
    for _ in range(26):
        D = (lo_ * hi_) ** .5
        pos, sz, tiny, rows = layout(D)
        if pos is None: hi_ = D
        else: lo_ = D; best = (D, pos, sz, tiny, rows)
    if best is None: raise RuntimeError('atlas does not fit')
    D, pos, sz, tiny, rows = best
    atlas = np.zeros((S, S, 3), np.uint8)
    flat_y = pos[0][1]
    rect = {}
    k = 1
    for i in keys:
        if i in tiny: continue
        rect[i] = (pos[k][0] + PAD, pos[k][1] + PAD, sz[i][0], sz[i][1], sz[i][2]); k += 1
    # paint islands
    for i, (x0, y0, w, h, r) in rect.items():
        d = islands[i]; md = src.mats[d['mat']]
        lvl = int(np.clip(np.floor(np.log2(max(1 / r, 1))), 0, len(md['pyr']) - 1)); img = md['pyr'][lvl]; H, W = img.shape[:2]
        xs = np.arange(x0 - PAD, x0 + w + PAD) + .5; ys = np.arange(y0 - PAD, y0 + h + PAD) + .5
        bu = max(d['hi'][0] - d['lo'][0], 1e-9); bv = max(d['hi'][1] - d['lo'][1], 1e-9)
        u = d['lo'][0] + (xs - x0) / w * bu; v = d['lo'][1] + (ys - y0) / h * bv
        mx = (np.mod(u * W - .5, W)).astype(np.float32); my = (np.mod(v * H - .5, H)).astype(np.float32)
        MX, MY = np.meshgrid(mx, my)
        patch = cv2.remap(img, MX, MY, cv2.INTER_LINEAR, borderMode=cv2.BORDER_WRAP)
        ya, xa = y0 - PAD, x0 - PAD
        yb, xb = min(S, ya + patch.shape[0]), min(S, xa + patch.shape[1])
        atlas[max(ya, 0):yb, max(xa, 0):xb] = patch[max(0, -ya):yb - ya, max(0, -xa):xb - xa]
    tinycol = {}
    for i in tiny:
        d = islands[i]; md = src.mats[d['mat']]; img = md['img']; H, W = img.shape[:2]
        c = src.UV[d['tris']].mean(1)
        px = img[np.clip((np.mod(c[:, 1], 1) * H).astype(int), 0, H - 1), np.clip((np.mod(c[:, 0], 1) * W).astype(int), 0, W - 1)]
        tinycol[i] = colcell(px.mean(0) / 255)
    # --- per mesh UVs
    out = [planar(m) for m in meshes]
    for mi, si in work:
        name, v, f, n, hexc, sk, fh = meshes[mi]
        M = len(f); UVc = np.zeros((M, 3, 2))
        ok = si >= 0
        texd = np.zeros(M, bool); cellid = np.full(M, -1)
        if ok.any():
            isl_ = np.where(ok, src.ISL[np.where(ok, si, 0)], -1)
            isl_ = np.array([rep.get(i, i) if i >= 0 else -1 for i in isl_])
            texd = ok & (isl_ >= 0) & np.array([(i in rect) for i in isl_])
            for t in np.where(ok & ~texd)[0]:
                i = isl_[t]
                if i >= 0 and i in tinycol: cellid[t] = tinycol[i]
                else: cellid[t] = colcell(src.mats[src.MAT[si[t]]]['flat'])
            if texd.any():
                tt = np.where(texd)[0]; s_ = si[tt]
                Pc = v[f[tt]].reshape(-1, 3); Ts = np.repeat(src.T[s_], 3, 0)
                if hasattr(src, 'SN'): uv = corner_uv(src, Pc, s_)
                else:
                    B = bary(Pc, Ts).reshape(-1, 3, 3)                     # (n,corner,3)
                    uv = np.einsum('nck,nkd->ncd', B, src.UV[s_])           # source uv per corner
                isl_t = isl_[tt]
                R_ = np.array([rect[i] for i in isl_t], float); LO = np.array([islands[i]['lo'] for i in isl_t]); HI = np.array([islands[i]['hi'] for i in isl_t])
                bw = np.maximum(HI - LO, 1e-9)
                ax = (R_[:, 0, None] + (uv[..., 0] - LO[:, 0, None]) / bw[:, 0, None] * R_[:, 2, None]) / S
                ay = (R_[:, 1, None] + (uv[..., 1] - LO[:, 1, None]) / bw[:, 1, None] * R_[:, 3, None]) / S
                UVc[tt] = np.stack([ax, ay], -1)
        for t in np.where(~ok)[0]:
            hx = fh[t] if fh is not None else hexc
            rgb = np.array([int(hx[i:i + 2], 16) / 255 for i in (0, 2, 4)]) if re.fullmatch(r'[0-9a-f]{6}', hx or '') else np.array([.5, .5, .5])
            cellid[t] = colcell(rgb)
        cc = np.where(cellid >= 0)[0]
        if len(cc):
            cols = S // CELL; ci = cellid[cc]
            cx = ((ci % cols) * CELL + CELL / 2) / S; cy = (flat_y + (ci // cols) * CELL + CELL / 2) / S
            UVc[cc] = np.stack([cx, cy], -1)[:, None, :]
        # weld corners that share vertex and uv
        q = np.c_[f.reshape(-1), np.round(UVc.reshape(-1, 2) * (1 << 22)).astype(np.int64)]
        uq, inv = np.unique(q, axis=0, return_inverse=True); inv = inv.reshape(-1)
        nv = v[uq[:, 0]]; nn = None if n is None else n[uq[:, 0]]
        nuv = np.zeros((len(uq), 2)); nuv[inv] = UVc.reshape(-1, 2)
        out[mi] = (name, nv, inv.reshape(-1, 3), nn, hexc, sk, nuv.astype(np.float32), True)
    cols = S // CELL
    if len(colors) > cols * rows: raise RuntimeError('too many flat colours')
    for key, ci in colors.items():
        x = (ci % cols) * CELL; y = flat_y + (ci // cols) * CELL
        atlas[y:y + CELL, x:x + CELL] = key
    stats = dict(D=round(D, 1), islands=len(rect), tiny=len(tiny), colors=len(colors),
                 matched=int(sum((w[1] >= 0).sum() for w in work)), total=int(sum(len(w[1]) for w in work)))
    return out, atlas, stats


def planar(m):
    """UVs without a texture for parts the game paints over at run time: glass gets one 0..1 map per pane (a crack
    image is swapped in when it breaks), paint gets a box projection at 6 studs per tile (scratch overlays)."""
    name, v, f, n, hexc, sk = m[:6]
    c = {'S': 1, 'Q': 3, 'O': 2, 'W': 3}.get(name[0]); c = name[c] if c and not name.startswith('REF') else None
    if c not in ('G', 'P', 'N') or len(f) == 0: return (name, v, f, n, hexc, sk, None, False)
    T = v[f]; tn = np.cross(T[:, 1] - T[:, 0], T[:, 2] - T[:, 0])
    if c == 'G':
        nrm = tn.sum(0); ax = int(np.argmax(np.abs(nrm))); a, b = [i for i in range(3) if i != ax]
        lo = v.min(0); hi = v.max(0); span = np.maximum(hi - lo, 1e-6)
        uv = np.stack([(v[:, a] - lo[a]) / span[a], (v[:, b] - lo[b]) / span[b]], 1)
        return (name, v, f, n, hexc, sk, uv.astype(np.float32), False)
    ax = np.argmax(np.abs(tn), 1)
    pick = np.array([[1, 2], [0, 2], [0, 1]])[ax]                      # (F,2) axes per triangle
    UVc = np.stack([np.take_along_axis(T, np.repeat(pick[:, None, :1], 3, 1), 2)[..., 0],
                    np.take_along_axis(T, np.repeat(pick[:, None, 1:], 3, 1), 2)[..., 0]], -1) / 6.0
    q = np.c_[f.reshape(-1), np.round(UVc.reshape(-1, 2) * (1 << 20)).astype(np.int64)]
    uq, inv = np.unique(q, axis=0, return_inverse=True); inv = inv.reshape(-1)
    nuv = np.zeros((len(uq), 2)); nuv[inv] = UVc.reshape(-1, 2)
    return (name, v[uq[:, 0]], inv.reshape(-1, 3), None if n is None else n[uq[:, 0]], hexc, sk, nuv.astype(np.float32), False)
