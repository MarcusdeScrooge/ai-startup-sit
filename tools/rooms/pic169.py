"""The scene at the petrol pump as the engine wrote it down (test pic169): station, car, nozzle, hands, seen with the camera of the game. usage: pic169.py out.jpg"""
import sys, re, numpy as np, cv2, glob
OUT = sys.argv[1]; sys.argv = ['x']; sys.path[:0] = ['/home/claude/ai-startup-sit/tools/cars', '/home/claude/tools']
import look, gltf, texbake
M = '/home/claude/nydassets/assets/upload/models/'
def cf(s): a = [float(x) for x in s.split(',')]; return np.array(a[3:]).reshape(3, 3), np.array(a[:3])
def put(r, R, p): r = r.copy(); r['p'] = (r['p'].reshape(-1, 3)@R.T+p).reshape(-1, 9); r['n'] = (r['n'].reshape(-1, 3)@R.T).reshape(-1, 9); return r
def boxes(size, R, p, hexa, cyl):
    s = np.array(size)/2
    if cyl:
        n = 20; a = np.linspace(0, 2*np.pi, n+1); q = np.stack([np.zeros(n+1), np.cos(a)*s[1], np.sin(a)*s[2]], 1); T = []
        for i in range(n):
            A, B = q[i]-[s[0], 0, 0], q[i+1]-[s[0], 0, 0]; C, D = q[i]+[s[0], 0, 0], q[i+1]+[s[0], 0, 0]; T += [[A, C, B], [B, C, D], [[-s[0], 0, 0], A, B], [[s[0], 0, 0], D, C]]
        t = np.array(T, float)
    else:
        v = np.array([[x, y, z] for x in (-1, 1) for y in (-1, 1) for z in (-1, 1)])*s; F = [(0, 1, 3, 2), (4, 6, 7, 5), (0, 4, 5, 1), (2, 3, 7, 6), (0, 2, 6, 4), (1, 5, 7, 3)]; t = np.array([[v[a], v[b], v[c]] for f in F for a, b, c in ((f[0], f[1], f[2]), (f[0], f[2], f[3]))])
    c = t.mean(1); n = np.cross(t[:, 1]-t[:, 0], t[:, 2]-t[:, 0]); bad = (n*c).sum(1) < 0; t[bad] = t[bad][:, ::-1]; t = t@R.T+p
    return look.pack(t, look.facen(t), None, look.lin(look.rgb(hexa)), 7, -1)
def station(S=1024):
    j, b, P = gltf.prims(M+'r169_gas_station.glb'); L, idx, R = [], {}, []
    for p in P:
        if p['names'][-1].startswith('REF') or not len(p['f']): continue
        a = p['p']['attributes']; t = p['v'][p['f']]; m = j['materials'][p['mat']] if p['mat'] is not None else {}; tx = m.get('pbrMetallicRoughness', {}).get('baseColorTexture'); lay = -1; uv = None
        if tx is not None:
            k = tx['index']
            if k not in idx: idx[k] = len(L); L.append(cv2.resize(texbake.decode(j, b, k)[0], (S, S), interpolation=cv2.INTER_AREA))
            lay = idx[k]; uv = gltf.acc(j, b, a['TEXCOORD_0']).astype(float)[p['f']]
        R.append(look.pack(t, look.facen(t), uv, np.ones(3), 0, lay))
    return np.concatenate(R), L
HAND = {}
def hand(side, name, size, R, p):
    if side not in HAND:
        j, b, P = gltf.prims(M+'g59_kit.glb'); HAND[side] = [(q['names'][-1], q['v'][q['f']]) for q in P if 'hand'+side in q['names'][-1]]
    return HAND[side]
LOG = [l.split('PIC169 ', 1)[1].split() for l in open('/home/claude/ai-startup-sit/.tools/out.txt') if 'PIC169 ' in l and 'end' not in l]
st, L = station(); cr, cl = look.kit(sorted(glob.glob(M+'r*_porsche911_v3.glb'))[-1], 'B9C0C8'); cr = cr.copy(); cr['layer'][cr['layer'] >= 0] += len(L); L = L+[cv2.resize(x, (1024, 1024)) for x in cl]
g = np.array([[-95, 0, -60], [-95, 0, 60], [95, 0, 60], [-95, 0, -60], [95, 0, 60], [95, 0, -60]], float).reshape(2, 3, 3); ground = look.pack(g, look.facen(g), None, look.lin(look.rgb('8a8c8e')), 0, -1)
ims = []
for ph in ('choose', 'press', 'carry', 'open', 'pour'):
    rows = [l[1:] for l in LOG if l[0] == ph]
    if not rows: continue
    R, p = cf(next(r[1] for r in rows if r[0] == 'cam')); parts = [st, ground]
    c = next(r for r in rows if r[0] == 'car'); parts.append(put(cr, *cf(c[1])))
    for r in rows:
        if r[0] == 'part': s = [float(x) for x in r[2].split(',')]; parts.append(boxes(s, *cf(r[3]), r[4], r[1] == 'Cylinder'))
        if r[0] == 'grip':
            Rg, pg = cf(r[2])
            for n, t in hand(r[1], None, None, None, None):
                t = t*1.75@Rg.T+pg; parts.append(look.pack(t, look.facen(t), None, look.lin(look.rgb({'glove': '2b2e33', 'cuff': '2f3237', 'cloth': '3a4048'}.get(n.split('_')[1], '444444'))), 7, -1))
    im = look.shot((np.concatenate(parts), L), p, p-R[:, 2], fov=62, W=844, H=390); cv2.putText(im, ph, (10, 24), 0, .7, (0, 0, 0), 4); cv2.putText(im, ph, (10, 24), 0, .7, (255, 255, 255), 2); ims.append(im)
ims += [np.zeros_like(ims[0])]*(len(ims) % 2); cv2.imwrite(OUT, np.vstack([np.hstack(ims[i:i+2]) for i in range(0, len(ims), 2)]))
