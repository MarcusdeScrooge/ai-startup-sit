"""R53: furniture kit. Takes single pieces out of CC BY room models and writes one .glb: meshes F_<piece>_<k>[_<hex>], every piece
stands at x = 40*i (front to -Z, floor at y = 0) and the unit cube REF at the origin gives the scale after the import."""
import sys, re, json, struct, os
sys.path.insert(0, '/home/claude/tools')
import numpy as np, cv2, gltf, texbake
S1, S0 = '/home/claude/cand4/s1/%s_f.glb', '/home/claude/cand4/glb/%s.glb'
def f1(n): return S1 % n
def f0(n): return S0 % n
FACE = {}
# name: file, regex on "node material", size ('w'|'d'|'h'|'s', studs), yaw quarter turns, options
P = [
 ('sofaL', f0('room_white'), r'Sofa_Sofa|Pillows_Pillows', ('s', 3.0), 0, {}),
 ('tableW', f0('room_white'), r'CoffeeTable', ('s', 3.0), 0, {}),
 ('art1', f0('room_white'), r'AbstractArt', ('s', 3.2), 0, {}),
 ('bed', f1('bed_black'), r'BedFrame|Duvet|_Pillows', ('s', 3.2), 0, {}),
 ('night', f1('bed_black'), r'EndTables|EndLamps', ('s', 3.2), 0, dict(face=lambda c: c[:, 0] > 0)),
 ('lounge', f1('bed_black'), r'_Chair_', ('s', 3.2), 0, {}),
 ('art2', f1('bed_black'), r'Painting', ('s', 3.2), 0, {}),
 ('stool', f0('kit_modern'), r'Stools', ('h', 3.0), 0, dict(face=lambda c: c[:, 2] > 2.2)),
 ('kitchen', f0('kit_modern'), r'Cupboards|^Trim |Ovens|Hob|Counters|Sink', ('s', 1.55), 0, dict(drop=r'Hob_Material')),
 ('dining', f1('dining'), r'^TABLE|AAC_CHAIR|PLATES|VASE_CYL_CERAMIC', ('s', 3.3), 0, {}),
 ('pendant', f1('dining'), r'LIGHT_PENDANT', ('s', 3.3), 0, {}),
 ('board', f1('tables'), r'TV_table|TV_tabel|Golden_Deer|Jar|Bowl|Book', ('s', 3.4), 0, dict(face=lambda c: c[:, 2] < -.6)),
 ('coffee', f1('tables'), r'Coffee_table|Tray|Magazine|Blossom|Stem|Leaf', ('s', 3.4), 0, dict(face=lambda c: c[:, 2] > .2, drop=r'Magazine')),
 ('tv', f1('tvunit'), r'Stand|Walnut|Fabric|Black|Body|Screen', ('w', 11.5), 0, dict(drop=r'MatteBlack|Handle|handle')),
 ('sofaD', f1('sofa_set'), r'^Box|^Cube(?!\.003)', ('s', 2.6), 0, dict(drop=r'Material\.005')),
 ('sofaC', f1('sofa_bar'), r'.', ('w', 7.6), 0, {}),
 ('armR', f1('arm_royal'), r'.', ('w', 3.5), 0, {}),
 ('tree1', f1('tree1'), r'.', ('h', 7.5), 0, {}),
 ('tree2', f1('tree2'), r'.', ('h', 7.5), 0, {}),
 ('piano', f0('piano'), r'.', ('s', .1), 0, {}),
 ('sculpt', f1('sculpt'), r'.', ('h', 5.4), 0, dict(low=.17)),
 ('sphere', f1('sphere'), r'.', ('h', 4.6), 0, {}),
 ('desk', f0('reception'), r'.', ('d', 17), 0, {}),
]
def load(spec):
    name, path, rx, size, yaw, o = spec
    j, b, prims = gltf.prims(path); out = []
    for p in prims:
        nm = ' '.join(p['names'][-2:]) + ' ' + (p['matname'] or ''); key = p['names'][-1] + ' ' + (p['matname'] or '')
        if not (re.search(rx, key) or re.search(rx, ' '.join(p['names'][-2:-1]) + ' ' + (p['matname'] or ''))): continue
        if o.get('drop') and re.search(o['drop'], nm): continue
        f = p['f']; v = p['v'].astype(float)
        if o.get('face'): f = f[o['face'](v[f].mean(1))]
        if not len(f): continue
        m = j['materials'][p['mat']] if p['mat'] is not None else {}; pb = m.get('pbrMetallicRoughness', {})
        col = np.array((pb.get('baseColorFactor') or [1, 1, 1, 1])[:3], float) ** (1 / 2.2); tex = None; uv = None
        t = pb.get('baseColorTexture'); a = p['p']['attributes'].get('TEXCOORD_%d' % ((t or {}).get('texCoord', 0)))
        if t is not None and a is not None:
            d = texbake.decode(j, b, t['index'])
            if d is not None: tex = SAFE(name, key, d[0]); uv = gltf.acc(j, b, a).astype(float)
        nn = None
        if 'NORMAL' in p['p']['attributes']:
            nn = gltf.acc(j, b, p['p']['attributes']['NORMAL']).astype(float) @ np.linalg.inv(np.array(p['M'])[:3, :3]) if 'M' in p else None
            if nn is not None: nn /= np.linalg.norm(nn, axis=1, keepdims=True) + 1e-9
        out.append(dict(v=v, f=f, uv=uv, tex=tex, col=col, n=nn, mat=(p['matname'] or '-'), key=(path, p['mat'])))
    A = np.concatenate([q['v'][q['f'].reshape(-1)] for q in out]); lo, hi = A.min(0), A.max(0)
    if o.get('low'):
        cut = lo[1] + (hi[1] - lo[1]) * o['low']
        for q in out: q['f'] = q['f'][q['v'][q['f']][:, :, 1].min(1) > cut]
        A = np.concatenate([q['v'][q['f'].reshape(-1)] for q in out]); lo, hi = A.min(0), A.max(0)
    s = size[1] if size[0] == 's' else size[1] / (hi - lo)['whd'.index(size[0])]
    c = np.array([(lo[0] + hi[0]) / 2, lo[1], (lo[2] + hi[2]) / 2]); a = YAW.get(name, yaw) * np.pi / 2; R = np.array([[np.cos(a), 0, np.sin(a)], [0, 1, 0], [-np.sin(a), 0, np.cos(a)]])
    for q in out:
        q['v'] = (q['v'] - c) * s @ R.T
        if q['n'] is not None: q['n'] = q['n'] @ R.T
    # turned pieces: centre again
    A = np.concatenate([q['v'][q['f'].reshape(-1)] for q in out]); return out, A.min(0), A.max(0)
YAW = {}
if os.path.exists('/home/claude/tools/furnkit_yaw.json'): YAW = json.load(open('/home/claude/tools/furnkit_yaw.json'))
# R53: a stock-photo watermark in the piano's wood cost the account a warning. Nothing with words, brands, people or photographs of
# printed matter leaves this kit: such pictures become a flat colour, a soft blur or our own painting.
def SAFE(name, part, tex, drawn=[0]):
    n = name + ' ' + part
    if re.search(r'^(piano|board Book|board Magazine)', n): return flat(tex) if name == 'piano' else soft(tex, 11)
    if re.search(r'^art2|^tv .*Screen', n): return painting(n[:4] == 'art2')
    if re.search(r'^tv .*(Body|Stand|Fabric)', n): return flat(tex)
    if re.search(r'^kitchen .*(Counter|material_0)', n): return speckle(tex)   # a faint stock watermark was hiding in the middle
    if re.search(r'^(kitchen|desk|dining|board|coffee|sofaC|armR)', n): return tex
    return tex
def painting(warm):   # our own picture: bands of colour like a skyline at dusk
    rng = np.random.default_rng(7 if warm else 3); y = np.linspace(0, 1, 256)[:, None, None]
    A, B = (np.array([232, 178, 96.]), np.array([38, 52, 92.])) if warm else (np.array([24, 60, 120.]), np.array([240, 120, 150.]))
    im = np.repeat(A * (1 - y) + B * y, 256, 1)
    for k in range(16):
        x0 = int(rng.integers(0, 236)); w = int(rng.integers(10, 26)); h = int(rng.integers(50, 170)); im[256 - h:, x0:x0 + w] = im[256 - h:, x0:x0 + w] * .55 + np.array([14, 18, 30.]) * .45
    return im.astype(np.uint8)
def speckle(tex):
    rng = np.random.default_rng(5); im = np.tile(np.median(tex[..., :3].reshape(-1, 3), 0), (256, 256, 1)).astype(np.uint8).copy()
    for _ in range(420): cv2.circle(im, tuple(int(v) for v in rng.integers(0, 256, 2)), int(rng.integers(0, 2)), tuple(int(v) for v in rng.choice([150, 175, 200, 235], 3)), -1)
    return im
def flat(tex): return np.full((8, 8, 3), np.median(tex[..., :3].reshape(-1, 3), 0).astype(np.uint8), np.uint8)
def soft(tex, n): return cv2.resize(cv2.resize(tex[..., :3], (n, n), interpolation=cv2.INTER_AREA), (256, 256), interpolation=cv2.INTER_CUBIC)
def merge(parts):
    """parts of one piece with the same material become one mesh"""
    G = {}
    for q in parts:
        k = q['key'] + (tuple(np.round(q['col'], 3)),); g = G.setdefault(k, dict(v=[], f=[], uv=[], n=[], tex=q['tex'], col=q['col'], mat=q['mat'], o=0))
        used = np.unique(q['f']); rm = -np.ones(len(q['v']), np.int64); rm[used] = np.arange(len(used)); v = q['v'][used]; f = rm[q['f']]
        n = q['n'][used] if q['n'] is not None else None
        if n is None:
            n = np.zeros_like(v); fn = np.cross(v[f[:, 1]] - v[f[:, 0]], v[f[:, 2]] - v[f[:, 0]])
            for i in range(3): np.add.at(n, f[:, i], fn)
            n /= np.linalg.norm(n, axis=1, keepdims=True) + 1e-9
        g['v'].append(v); g['f'].append(f + g['o']); g['n'].append(n); g['uv'].append(q['uv'][used] if q['uv'] is not None else np.zeros((len(v), 2))); g['o'] += len(v)
    return [dict(v=np.concatenate(g['v']), f=np.concatenate(g['f']), n=np.concatenate(g['n']), uv=np.concatenate(g['uv']), tex=g['tex'], col=g['col'], mat=g['mat']) for g in G.values()]
def write(pieces, out, texsize=512):
    gl = {'asset': {'version': '2.0', 'generator': 'NYD furniture'}, 'scene': 0, 'scenes': [{'nodes': []}], 'nodes': [], 'meshes': [], 'materials': [], 'accessors': [], 'bufferViews': [], 'images': [], 'textures': [], 'samplers': [{}]}
    blob = bytearray()
    def view(b, target=None):
        while len(blob) % 4: blob.append(0)
        d = {'buffer': 0, 'byteOffset': len(blob), 'byteLength': len(b)}; blob.extend(b)
        if target: d['target'] = target
        gl['bufferViews'].append(d); return len(gl['bufferViews']) - 1
    def acc(arr, target, comp, typ, mm=False):
        a = {'bufferView': view(arr.tobytes(), target), 'componentType': comp, 'count': len(arr), 'type': typ}
        if mm: a['min'] = arr.min(0).tolist(); a['max'] = arr.max(0).tolist()
        gl['accessors'].append(a); return len(gl['accessors']) - 1
    texs = {}
    def material(m):
        if m['tex'] is not None:
            k = id(m['tex'])
            if k not in texs:
                im = np.clip(m['tex'][..., :3].astype(float) * m['col'], 0, 255).astype(np.uint8)
                h, w = im.shape[:2]; q = min(1, texsize / max(h, w)); im = cv2.resize(im, (max(4, int(w * q)), max(4, int(h * q))), interpolation=cv2.INTER_AREA)
                ok, enc = cv2.imencode('.jpg', im[..., ::-1], [cv2.IMWRITE_JPEG_QUALITY, 90])
                gl['images'].append({'bufferView': view(enc.tobytes()), 'mimeType': 'image/jpeg'}); gl['textures'].append({'source': len(gl['images']) - 1, 'sampler': 0})
                gl['materials'].append({'name': 'T%d' % len(texs), 'pbrMetallicRoughness': {'baseColorTexture': {'index': len(gl['textures']) - 1}, 'metallicFactor': 0, 'roughnessFactor': .7}}); texs[k] = len(gl['materials']) - 1
            return texs[k]
        gl['materials'].append({'name': 'C%d' % len(gl['materials']), 'pbrMetallicRoughness': {'baseColorFactor': [float(c) ** 2.2 for c in m['col']] + [1], 'metallicFactor': 0, 'roughnessFactor': .5}}); return len(gl['materials']) - 1
    def node(name, m, x):
        v = m['v'] + [x, 0, 0]
        at = {'POSITION': acc(v.astype(np.float32), 34962, 5126, 'VEC3', True), 'NORMAL': acc(m['n'].astype(np.float32), 34962, 5126, 'VEC3'), 'TEXCOORD_0': acc(m['uv'].astype(np.float32), 34962, 5126, 'VEC2')}
        gl['meshes'].append({'name': name, 'primitives': [{'attributes': at, 'indices': acc(m['f'].astype(np.uint32).reshape(-1), 34963, 5125, 'SCALAR'), 'material': material(m)}]})
        gl['nodes'].append({'name': name, 'mesh': len(gl['meshes']) - 1}); gl['scenes'][0]['nodes'].append(len(gl['nodes']) - 1)
    c = np.array([[x, y, z] for x in (-.5, .5) for y in (-.5, .5) for z in (-.5, .5)]); fc = np.array([(0, 1, 3), (0, 3, 2), (4, 6, 7), (4, 7, 5), (0, 4, 5), (0, 5, 1), (2, 3, 7), (2, 7, 6), (0, 2, 6), (0, 6, 4), (1, 5, 7), (1, 7, 3)])
    node('REF', dict(v=c, f=fc, n=c * 1.1547, uv=np.zeros((8, 2)), tex=None, col=np.array([.5, .5, .5]), mat='ref'), 0)
    tot = 0
    for i, (name, ms) in enumerate(pieces):
        for k, m in enumerate(ms):
            hx = '' if m['tex'] is not None else '_%02x%02x%02x' % tuple(int(t * 255) for t in np.clip(m['col'], 0, 1)); node('F_%s_%d%s' % (name, k, hx), m, 40 * (i + 1)); tot += len(m['f'])
    while len(blob) % 4: blob.append(0)
    gl['buffers'] = [{'byteLength': len(blob)}]; js = json.dumps(gl, separators=(',', ':')).encode()
    while len(js) % 4: js += b' '
    open(out, 'wb').write(struct.pack('<III', 0x46546C67, 2, 20 + len(js) + 8 + len(blob)) + struct.pack('<II', len(js), 0x4E4F534A) + js + struct.pack('<II', len(blob), 0x004E4942) + bytes(blob))
    print(out, 'meshes', len(gl['meshes']), 'textures', len(gl['images']), 'tris', tot, 'MB', round(os.path.getsize(out) / 1e6, 2))
if __name__ == '__main__':
    import zrender
    pieces = []; tiles = []
    for spec in P:
        parts, lo, hi = load(spec); ms = merge(parts); pieces.append((spec[0], ms))
        T = []; C = []
        for m in ms:
            t = m['v'][m['f']]; T.append(t)
            if m['tex'] is not None:
                uv = m['uv'][m['f']].mean(1); im = m['tex']; H, W = im.shape[:2]; C.append(im[np.clip((np.mod(uv[:, 1], 1) * H).astype(int), 0, H - 1), np.clip((np.mod(uv[:, 0], 1) * W).astype(int), 0, W - 1)][:, :3] / 255. * m['col'])
            else: C.append(np.tile(m['col'], (len(t), 1)))
        T = np.concatenate(T); C = np.concatenate(C)
        row = np.hstack([zrender.render(T, C, y, -.35, 300, 200) for y in (.5, 3.64)])[..., ::-1].copy()
        cv2.putText(row, '%s %s t%d m%d' % (spec[0], 'x'.join('%.1f' % q for q in hi - lo), len(T), len(ms)), (4, 14), 0, .42, (0, 0, 200), 1); tiles.append(row)
    while len(tiles) % 3: tiles.append(np.zeros_like(tiles[0]))
    cv2.imwrite('/tmp/furn.jpg', np.vstack([np.hstack(tiles[i:i + 3]) for i in range(0, len(tiles), 3)]))
    write(pieces, '/home/claude/cars3/furnkit.glb')
