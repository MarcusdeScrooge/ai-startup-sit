"""R50: takes real makers' marks off the source models and puts the game's own names and plates on.
Works on the source .glb (kit coordinates are given by the car's own orientation/scale), so the usual build needs no change.
usage: debadge.py name[:lod] ...   ->  /home/claude/nb/<file>.glb"""
import sys, re, json, struct, os
sys.path.insert(0, '/home/claude/tools')
import numpy as np, cv2, gltf, islands, carprep, carprep3, cars3_cfg, cars2_cfg
OUT = '/home/claude/nb/'; NOTEXT = False; FRAMES = {}
LET = {  # stroke letters on a 4 x 6 grid
 'A': [[(0,0),(2,6),(4,0)],[(.8,2),(3.2,2)]], 'B': [[(0,0),(0,6),(3,6),(4,5),(4,4),(3,3),(0,3)],[(3,3),(4,2),(4,1),(3,0),(0,0)]],
 'C': [[(4,6),(1,6),(0,5),(0,1),(1,0),(4,0)]], 'D': [[(0,0),(0,6),(3,6),(4,5),(4,1),(3,0),(0,0)]],
 'E': [[(4,6),(0,6),(0,0),(4,0)],[(0,3),(3.2,3)]], 'F': [[(4,6),(0,6),(0,0)],[(0,3),(3.2,3)]], 'G': [[(4,6),(1,6),(0,5),(0,1),(1,0),(4,0),(4,3),(2,3)]],
 'I': [[(2,0),(2,6)]], 'K': [[(0,0),(0,6)],[(4,6),(0,2.6)],[(1.4,3.8),(4,0)]], 'L': [[(0,6),(0,0),(4,0)]], 'M': [[(0,0),(0,6),(2,2.6),(4,6),(4,0)]],
 'N': [[(0,0),(0,6),(4,0),(4,6)]], 'O': [[(1,0),(0,1),(0,5),(1,6),(3,6),(4,5),(4,1),(3,0),(1,0)]], 'R': [[(0,0),(0,6),(3,6),(4,5),(4,4),(3,3),(0,3)],[(2,3),(4,0)]],
 'S': [[(4,6),(1,6),(0,5),(0,4),(1,3),(3,3),(4,2),(4,1),(3,0),(0,0)]], 'T': [[(0,6),(4,6)],[(2,6),(2,0)]], 'U': [[(0,6),(0,1),(1,0),(3,0),(4,1),(4,6)]],
 'V': [[(0,6),(2,0),(4,6)]], 'X': [[(0,0),(4,6)],[(0,6),(4,0)]], 'Y': [[(0,6),(2,3),(4,6)],[(2,3),(2,0)]], 'Z': [[(0,6),(4,6),(0,0),(4,0)]],
 '1': [[(1,5),(2,6),(2,0)]], '2': [[(0,6),(4,6),(4,3),(0,3),(0,0),(4,0)]], '3': [[(0,6),(4,6),(4,0),(0,0)],[(1,3),(4,3)]], '6': [[(4,6),(0,6),(0,0),(4,0),(4,3),(0,3)]], '0': [[(0,0),(0,6),(4,6),(4,0),(0,0)]],
}


def strokes(word, h, gap=1.9, thick=.75, slant=0.):
    """flat strokes of a word, centred on x=0, y from 0 to h: list of (4,2) quads"""
    k = h / 6; q = []; x = 0
    for ch in word:
        if ch == ' ': x += 3.2; continue
        w = 0 if ch == 'I' else 4
        for line in LET[ch]:
            for a, b in zip(line, line[1:]):
                a = np.array(a, float); b = np.array(b, float)
                if ch == 'I': a = a - [2, 0]; b = b - [2, 0]
                d = b - a; L = np.linalg.norm(d); d /= L; n = np.array([-d[1], d[0]]) * thick / 2; e = d * thick / 2
                A, B = a - e, b + e; m = max(1, int(np.ceil(np.linalg.norm(B - A) * k / .07)))
                for u in range(m):      # short pieces, so the letter follows a curved panel
                    P, Q = A + (B - A) * u / m, A + (B - A) * (u + 1) / m
                    q.append(np.array([P - n, Q - n, Q + n, P + n]) + [x, 0])
        x += w + gap
    q = np.array(q); q[..., 0] -= (x - gap) / 2; q[..., 0] += q[..., 1] * slant
    return q * k


def frame(name, src):
    if name in FRAMES:
        f = FRAMES[name]; import build_all; return np.array(f[0], float), float(f[1]), np.array(f[2], float), cars3_cfg.CARS.get(name) or build_all.CFG2[name]
    if name in cars3_cfg.CARS: carprep3.prep(src, cars3_cfg.CARS[name]); L = carprep3.LAST
    else:
        import build_all; carprep.prep(src, '/tmp/x_raw.glb', build_all.CFG2[name]); L = carprep.LAST
    return np.array(L['R'], float), float(L['s']), np.array(L['t'], float), L['cfg']


class Surf:
    """outer skin height along z (end='rear' +z, 'front' -z) or x (side) for conforming badges"""
    def __init__(self, T): self.T = T
    def z(self, xy, sign, y_up=True):
        T = self.T; out = np.full(len(xy), np.nan)
        for i, (x, y) in enumerate(xy):
            a, b, c = T[:, 0], T[:, 1], T[:, 2]
            d = (b[:, 1] - c[:, 1]) * (a[:, 0] - c[:, 0]) + (c[:, 0] - b[:, 0]) * (a[:, 1] - c[:, 1])
            with np.errstate(all='ignore'):
                l1 = ((b[:, 1] - c[:, 1]) * (x - c[:, 0]) + (c[:, 0] - b[:, 0]) * (y - c[:, 1])) / d
                l2 = ((c[:, 1] - a[:, 1]) * (x - c[:, 0]) + (a[:, 0] - c[:, 0]) * (y - c[:, 1])) / d
            l1 = np.nan_to_num(l1, nan=-1., posinf=-1., neginf=-1.); l2 = np.nan_to_num(l2, nan=-1., posinf=-1., neginf=-1.); l3 = 1 - l1 - l2; ok = (np.abs(d) > 1e-9) & (l1 >= -1e-6) & (l2 >= -1e-6) & (l3 >= -1e-6)
            if ok.any():
                zz = l1[ok] * a[ok, 2] + l2[ok] * b[ok, 2] + l3[ok] * c[ok, 2]; out[i] = (zz * sign).max() * sign
        return out


def solid(quads, surf, sign, at, lift=.03, sink=.03, flat=False):
    """extrude flat quads onto the body: front face lifted off the skin, sides going into it. Outward = sign*z."""
    V = []; F = []; line = None
    if flat:       # over a grille: one plane through the outermost points instead of following every bar
        g = np.concatenate(quads); g = np.c_[g[:, 0] * sign, g[:, 1]] + at; z = surf.z(g, sign); ok = ~np.isnan(z)
        line = np.polyfit(g[ok, 0], z[ok], 1); line[1] += sign * max(0, ((z[ok] - np.polyval(line, g[ok, 0])) * sign).max())
    for q in quads:
        p = q * [sign * 1., 1] if False else q.copy()
        # seen from behind the car (+z) +x is to the right; from the front it is to the left
        p[:, 0] = p[:, 0] * sign
        xy = p + at; z = surf.z(xy, sign) if line is None else np.polyval(line, xy[:, 0])
        if np.isnan(z).any(): z = np.where(np.isnan(z), np.nanmean(z) if (~np.isnan(z)).any() else 0, z)
        o = len(V); top = np.c_[xy, z + sign * lift]; bot = np.c_[xy, z - sign * sink]
        V += list(top) + list(bot)
        f = [(0, 1, 2), (0, 2, 3)] + [t for i in range(4) for t in ((i, i + 4, (i + 1) % 4), ((i + 1) % 4, i + 4, (i + 1) % 4 + 4))]
        T = np.array(V[o:])[np.array(f)]
        c = T.mean((0, 1)); n = np.cross(T[:, 1] - T[:, 0], T[:, 2] - T[:, 0])
        flip = ((T.mean(1) - c) * n).sum(1) < 0
        F += [tuple(np.array(t)[::-1] + o) if fl else tuple(np.array(t) + o) for t, fl in zip(f, flip)]
    return np.array(V), np.array(F)


def plate_image(num, aspect=2.):
    """number plate of the game's own design; long plates carry a blue field on the left, tall ones a blue header"""
    H = 128; W = int(H * aspect); im = np.full((H, W, 3), (232, 240, 242), np.uint8); blue = (112, 58, 20); f = cv2.FONT_HERSHEY_DUPLEX
    x0, y0 = 4, 4
    if aspect > 3:
        x0 = 78; im[:, :x0] = blue
        for w, y, sc in (('NEW', 42, .8), ('YORK', 74, .8), ('DRIVE', 106, .7)):
            (tw, _), _ = cv2.getTextSize(w, f, sc, 2); cv2.putText(im, w, ((x0 - tw) // 2 + 1, y), f, sc, (235, 240, 244), 2, cv2.LINE_AA)
    else:
        y0 = 28; im[:y0] = blue; w = 'NEW YORK DRIVE'; (tw, _), _ = cv2.getTextSize(w, f, .62, 1); cv2.putText(im, w, ((W - tw) // 2, 20), f, .62, (235, 240, 244), 1, cv2.LINE_AA)
    cv2.rectangle(im, (2, 2), (W - 3, H - 3), blue, 3)
    (w, h), _ = cv2.getTextSize(num, f, 1, 2); s = min((H - y0 - 34) / h, (W - x0 - 26) / w); th = max(3, int(s * 2.6)); (w, h), _ = cv2.getTextSize(num, f, s, th)
    cv2.putText(im, num, (x0 + (W - x0 - w) // 2, y0 + (H - y0 + h) // 2 - 1), f, s, (70, 34, 14), th, cv2.LINE_AA)
    return cv2.imencode('.png', im)[1].tobytes()


def plate(rect, surf, sign, lift=.03):
    """flat quad with a picture: rect = x centre, y0, y1, half width"""
    x, y0, y1, hw = rect
    g = np.array([(a, b) for a in np.linspace(x - hw, x + hw, 7) for b in (y0, (y0 + y1) / 2, y1)])
    z = surf.z(g, sign); zz = z.reshape(7, 3); zlo = np.nanmax(zz[:, 0] * sign) * sign; zhi = np.nanmax(zz[:, 2] * sign) * sign
    zm = np.nanmax(zz[:, 1] * sign) * sign; k = max(0, ((zm - (zlo + zhi) / 2) * sign)); zlo += sign * (k + lift); zhi += sign * (k + lift)
    s = sign      # left edge as the viewer sees it
    V = np.array([(x - s * hw, y0, zlo), (x + s * hw, y0, zlo), (x + s * hw, y1, zhi), (x - s * hw, y1, zhi)])
    F = np.array([(0, 1, 2), (0, 2, 3)]); n = np.cross(V[1] - V[0], V[2] - V[0])
    if n[2] * sign < 0: F = F[:, ::-1]
    return V, F, np.array([(0, 1), (1, 1), (1, 0), (0, 0)], float)


class Glb:
    def __init__(self, path): self.j, b = gltf.load(path); self.b = bytearray(b)
    def view(self, data, target=None):
        while len(self.b) % 4: self.b.append(0)
        bv = {'buffer': 0, 'byteOffset': len(self.b), 'byteLength': len(data)}
        if target: bv['target'] = target
        self.b += data; self.j['bufferViews'].append(bv); return len(self.j['bufferViews']) - 1
    def acc(self, a, typ, ct):
        e = {'bufferView': self.view(np.ascontiguousarray(a).tobytes()), 'componentType': ct, 'count': len(a), 'type': typ}
        if typ == 'VEC3': e['min'] = a.min(0).tolist(); e['max'] = a.max(0).tolist()
        self.j['accessors'].append(e); return len(self.j['accessors']) - 1
    def image(self, idx, fn):
        """edit a picture in place: fn(BGR or BGRA array) -> array"""
        e = self.j['images'][idx]; bv = self.j['bufferViews'][e['bufferView']]; o = bv.get('byteOffset', 0)
        a = cv2.imdecode(np.frombuffer(bytes(self.b[o:o + bv['byteLength']]), np.uint8), cv2.IMREAD_UNCHANGED)
        a = fn(a.copy()); e['bufferView'] = self.view(cv2.imencode('.png', a)[1].tobytes()); e['mimeType'] = 'image/png'
    def material(self, name, rgb=None, png=None, metal=.9, rough=.25):
        m = {'name': name, 'pbrMetallicRoughness': {'metallicFactor': metal, 'roughnessFactor': rough}}
        if png is not None:
            self.j.setdefault('images', []).append({'mimeType': 'image/png', 'bufferView': self.view(png)})
            self.j.setdefault('textures', []).append({'source': len(self.j['images']) - 1})
            m['pbrMetallicRoughness']['baseColorTexture'] = {'index': len(self.j['textures']) - 1}; m['pbrMetallicRoughness']['metallicFactor'] = 0
        else: m['pbrMetallicRoughness']['baseColorFactor'] = [float(c) ** 2.2 for c in rgb] + [1]
        self.j['materials'].append(m); return len(self.j['materials']) - 1
    def mesh(self, name, v, f, mat, uv=None):
        """world-space (source units) triangles as a new root node, flat normals"""
        vv = v[f].reshape(-1, 3).astype(np.float32); ff = np.arange(len(vv), dtype=np.uint32)
        n = np.cross(vv[1::3] - vv[0::3], vv[2::3] - vv[0::3]); n = np.repeat(n / (np.linalg.norm(n, axis=1, keepdims=True) + 1e-12), 3, 0).astype(np.float32)
        at = {'POSITION': self.acc(vv, 'VEC3', 5126), 'NORMAL': self.acc(n, 'VEC3', 5126)}
        if uv is not None: at['TEXCOORD_0'] = self.acc(uv[f].reshape(-1, 2).astype(np.float32), 'VEC2', 5126)
        self.j['meshes'].append({'name': name, 'primitives': [{'attributes': at, 'indices': self.acc(ff, 'SCALAR', 5125), 'material': mat}]})
        self.j['nodes'].append({'name': name, 'mesh': len(self.j['meshes']) - 1}); self.j['scenes'][self.j.get('scene', 0)]['nodes'].append(len(self.j['nodes']) - 1)
    def save(self, path):
        while len(self.b) % 4: self.b.append(0)
        self.j['buffers'] = [{'byteLength': len(self.b)}]; js = json.dumps(self.j, separators=(',', ':')).encode()
        while len(js) % 4: js += b' '
        open(path, 'wb').write(struct.pack('<III', 0x46546C67, 2, 12 + 8 + len(js) + 8 + len(self.b)) + struct.pack('<II', len(js), 0x4E4F534A) + js + struct.pack('<II', len(self.b), 0x004E4942) + bytes(self.b))


def fill(*rects):
    """rects: x0,y0,x1,y1,(b,g,r[,a]) on the picture"""
    def fn(a):
        for x0, y0, x1, y1, c in rects:
            c = list(c) + ([255] if len(c) == 3 and a.shape[2] == 4 else []); a[y0:y1, x0:x1] = c[:a.shape[2]]
        return a
    return fn


def run(name, src, spec, out, verbose=True):
    R, s, t, cfg = frame(name, src)
    j, b, P = gltf.prims(src); g = Glb(src)
    kit = lambda v: (v @ R.T) * s - t
    back = lambda v: ((v + t) / s) @ np.linalg.inv(R.T)
    gone = 0; keepT = []; plates = list(spec.get('plate', ()))
    for p in P:
        if len(p['f']) == 0: continue
        nm = (p['matname'] or '') + ' | ' + ' '.join(p['names']); v = kit(p['v']); f = p['f']; keep = np.ones(len(f), bool)
        if spec.get('plate_from') and re.search(spec['plate_from'], nm):      # a plate of the source model: same place, own design
            lo, hi = v[np.unique(f)].min(0), v[np.unique(f)].max(0)
            if not (spec.get('rear_plate_only') and lo[2] < 0): plates.append((1 if lo[2] > 0 else -1, ((lo[0] + hi[0]) / 2, lo[1], hi[1], (hi[0] - lo[0]) / 2)))
        if any(re.search(rx, nm) for rx in spec.get('drop', ())): keep[:] = False
        elif any(True for _ in spec.get('boxes', ())):
            lab = None; c = v[f].mean(1)
            for bx in spec['boxes']:
                rx = bx[7] if len(bx) > 7 else None; mode = bx[6] if len(bx) > 6 else 'island'
                if rx and not re.search(rx, nm): continue
                sides = [bx[:6]] + ([(-bx[1], -bx[0]) + tuple(bx[2:6])] if 'm' in mode else [])
                for x0, x1, y0, y1, z0, z1 in sides:
                    ins = (v[:, 0] > x0) & (v[:, 0] < x1) & (v[:, 1] > y0) & (v[:, 1] < y1) & (v[:, 2] > z0) & (v[:, 2] < z1)
                    if not ins.any(): continue
                    fi = ins[f].all(1)
                    if not fi.any(): continue
                    if 'cut' in mode: keep &= ~fi; continue
                    if lab is None: lab = islands.islands(v, f, 1e-4)
                    tot = np.bincount(lab); part = np.bincount(lab, weights=fi, minlength=len(tot)); keep &= ~(part == tot)[lab]
        if not keep.all():
            gone += int((~keep).sum())
            if verbose: print('   -', int((~keep).sum()), 'of', len(f), nm[:110])
            q = f[keep].astype(np.uint32).reshape(-1)
            if len(q) == 0: q = np.zeros(3, np.uint32)
            pr = g.j['meshes'][g.j['nodes'][p['node']]['mesh']]['primitives'][p['prim']]
            pr['indices'] = g.acc(q, 'SCALAR', 5125)
        cat = cfg['classify'](p['matname'] or '', ' '.join(p['names']), p)
        if cat and cat not in ('G', 'I', 'T', 'M', 'J') and keep.any(): keepT.append(v[f[keep]])
    surf = Surf(np.concatenate(keepT))
    for idx, fn in spec.get('images', {}).items(): g.image(idx, fn)
    for m in g.j['materials']:
        for rx, rgb in spec.get('recolor', {}).items():
            if re.search(rx, m.get('name', '')): m.setdefault('pbrMetallicRoughness', {})['baseColorFactor'] = [float(c) ** 2.2 for c in rgb] + [1]
        for rx, rgb in spec.get('untex', {}).items():      # R53: a palette texture that only gives a flat colour
            if re.search(rx, m.get('name', '')): q = m.setdefault('pbrMetallicRoughness', {}); q.pop('baseColorTexture', None); q['baseColorFactor'] = [float(c) for c in rgb]
        for rx, nn in spec.get('rename', {}).items():
            if re.search(rx, m.get('name', '')): m['name'] = nn
    chrome = None
    for sign, pts, lift in spec.get('patch', ()):      # a filled chrome shape over the hole a badge left behind
        pts = np.array(pts, float); xy = np.vstack([pts.mean(0), pts]); far = surf.z(pts * 1.4 - pts.mean(0) * .4, sign); line = np.linalg.lstsq(np.c_[pts * 1.4 - pts.mean(0) * .4, np.ones(len(pts))], far, rcond=None)[0]
        v = np.c_[xy, np.c_[xy, np.ones(len(xy))] @ line + sign * lift]; f = np.array([(0, i + 1, (i + 1) % len(pts) + 1) for i in range(len(pts))])
        n = np.cross(v[f[:, 1]] - v[f[:, 0]], v[f[:, 2]] - v[f[:, 0]]); f[n[:, 2] * sign < 0] = f[n[:, 2] * sign < 0][:, ::-1]
        if chrome is None: chrome = g.material('NYD_C', spec.get('chrome', (.78, .79, .81)))
        g.mesh('NYD_C_patch', back(v), f if np.linalg.det(R) > 0 else f[:, ::-1], chrome); surf.T = np.concatenate([surf.T, v[f]])
    for sign, word, x, y, h, *opt in (spec.get('text', ()) if not NOTEXT else ()):
        o = opt[0] if opt else {}
        v, f = solid(strokes(word, h, o.get('gap', 1.9), o.get('thick', .75), o.get('slant', 0)), surf, sign, np.array([x, y]), o.get('lift', .03), flat=o.get('flat', False))
        if o.get('dark'):
            g.mesh('NYD_K_' + word, back(v), f if np.linalg.det(R) > 0 else f[:, ::-1], g.material('NYD_K', (.06, .06, .07), metal=.2)); continue
        if chrome is None: chrome = g.material('NYD_C', spec.get('chrome', (.78, .79, .81)))
        g.mesh('NYD_C_' + word, back(v), f if np.linalg.det(R) > 0 else f[:, ::-1], chrome)
    for i, (sign, rect, *opt) in enumerate(plates):
        v, f, uv = plate(rect, surf, sign, *(opt or ()))
        m = g.material('NYD_X_tag', png=plate_image(spec['num'], 2 * rect[3] / (rect[2] - rect[1])))
        g.mesh('NYD_X_tag%d' % i, back(v), f if np.linalg.det(R) > 0 else f[:, ::-1], m, uv)
    os.makedirs(OUT, exist_ok=True); g.save(out); print(name, 'removed', gone, '->', out, 's', round(s, 4), 't', t.round(3).tolist())


if __name__ == '__main__':
    import build_all, debadge_cfg
    if '--4' in sys.argv:      # R55: from the originals, without lettering
        NOTEXT = True; FRAMES = json.load(open('/home/claude/tools/frames.json')); OUT = '/home/claude/nb4/'; sys.argv.remove('--4')
        import cars4_cfg
        for name in sys.argv[1:]:
            spec = dict(debadge_cfg.SPEC.get(name, {})); spec.update(cars4_cfg.CARS[name].get('badge', {})); run(name, cars4_cfg.ORIG[name], spec, OUT + name + '.glb', False)
        sys.exit()
    for a in sys.argv[1:]:
        name, lod = (a.split(':') + ['full'])[:2]
        src = build_all.ORIG.get((name, lod)) or '/home/claude/cand/%s.glb' % name
        run(name, src, debadge_cfg.SPEC[name], OUT + '%s_%s.glb' % (name, lod))
