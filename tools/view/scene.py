"""Pictures of the homes, car parks and dealerships from the geometry the engine reports (play/dump.txt).
usage: scene.py view[,view..] [spp] [w h]"""
import sys, subprocess, numpy as np, cv2, os, functools
sys.path.insert(0, '/home/claude/tools'); import gltf, texbake
sys.argv_ = sys.argv; HERE = '/home/claude/view/'
M, F, B, S, D = {}, {}, {}, {}, {}; cur = None
def cf(t): t = list(map(float, t)); return np.array(t[:3]), np.array(t[3:12]).reshape(3, 3)
for l in open('/home/claude/play/dump.txt'):
    w = l.split()
    if w[0] == 'M': cur = M.setdefault(w[1], {'P': [], 'L': []})
    elif w[0] == 'P': cur['P'].append((w[1], cf(w[2:14]), np.array(list(map(float, w[14:17]))), w[17], w[18], float(w[19]), float(w[20]), w[21]))
    elif w[0] == 'L': cur['L'].append((list(map(float, w[1:4])), w[4], float(w[5]), float(w[6])))
    elif w[0] == 'F': F[w[1]] = (cf(w[2:14]), cf(w[14:26]), cf(w[26:38]))
    elif w[0] == 'B': B.setdefault(w[1], []).append(cf(w[2:14]))
    elif w[0] == 'S': S.setdefault(w[1], []).append(cf(w[2:14]))
    elif w[0] == 'D': D[w[1]] = cf(w[2:14])
def rgb(h): return np.array([int(h[i:i+2], 16) for i in (0, 2, 4)]) / 255.
lin = lambda c: np.power(c, 2.2)
box_v = np.array([[x, y, z] for x in (-.5, .5) for y in (-.5, .5) for z in (-.5, .5)])
box_f = np.array([t for a, b, c, d in [(0, 1, 3, 2), (4, 6, 7, 5), (0, 4, 5, 1), (2, 3, 7, 6), (0, 2, 6, 4), (1, 5, 7, 3)] for t in ((a, b, c), (a, c, d))])
wv = np.array([[-.5, -.5, -.5], [.5, -.5, -.5], [.5, -.5, .5], [-.5, -.5, .5], [-.5, .5, .5], [.5, .5, .5]]); wf = np.array([(0, 2, 1), (0, 3, 2), (0, 1, 5), (0, 5, 4), (3, 4, 5), (3, 5, 2), (0, 4, 3), (1, 2, 5)])
def cyl(n=28):
    v = [(x, .5*np.cos(a), .5*np.sin(a)) for x in (-.5, .5) for a in np.linspace(0, 2*np.pi, n, endpoint=False)]; f = []
    for i in range(n):
        j = (i+1) % n; f += [(i, j, n+j), (i, n+j, n+i)]
        if 0 < i < n-1: f += [(0, i, j), (n, n+j, n+i)]
    return np.array(v), np.array(f)
def ball(n=18, m=10):
    v = [(.5*np.sin(np.pi*i/m)*np.cos(2*np.pi*k/n), .5*np.cos(np.pi*i/m), .5*np.sin(np.pi*i/m)*np.sin(2*np.pi*k/n)) for i in range(m+1) for k in range(n)]; f = []
    for i in range(m):
        for k in range(n): a, b, c, d = i*n+k, i*n+(k+1) % n, (i+1)*n+(k+1) % n, (i+1)*n+k; f += [(a, b, c), (a, c, d)]
    return np.array(v), np.array(f)
SH = {'p': (box_v, box_f), 'w': (wv, wf), 'c': cyl(), 'b': ball()}
@functools.lru_cache(None)
def kit():
    j, b, P = gltf.prims('/home/claude/cars3/furnkit.glb'); out = {}; tex = {}
    for p in P:
        m = j['materials'][p['p']['material']]['pbrMetallicRoughness']; v = p['v'].astype(float); lo, hi = v.min(0), v.max(0); f = p['f']
        col = np.tile(np.array(m.get('baseColorFactor', [1, 1, 1, 1])[:3], float), (len(f), 1))
        if 'baseColorTexture' in m:
            ti = m['baseColorTexture']['index']
            if ti not in tex: tex[ti] = cv2.GaussianBlur(texbake.decode(j, b, ti)[0], (0, 0), 1.5)
            uv = gltf.acc(j, b, p['p']['attributes']['TEXCOORD_0']).astype(float)[f].mean(1) % 1; T = tex[ti]; h, w = T.shape[:2]
            col = lin(T[(uv[:, 1]*h).astype(int) % h, (uv[:, 0]*w).astype(int) % w] / 255.)
        out[p['names'][-1]] = ((v - (lo+hi)/2) / np.maximum(hi-lo, 1e-6) * np.array([-1, 1, -1]), f, col, 'baseColorTexture' in m)
    return out
CARF = {'kanzo': 'civic', 'ironvale': 'ironvale69', 'braunhof': 'bmw_e46gtr', 'rampart': 'challenger', 'miravo': 'sportcoupe', 'zuffen': 'porsche911', 'gelande': 'gclass_a', 'sovereign': 'rr_wraith', 'vantor': 'rrs23', 'regent': 'ghostk', 'serafina': 'six6c', 'valor': 'valore', 'torvane': 'urusk'}
CARC = {'spectra': 'C39A45', 'regent': '0E1014', 'vantor': 'F1F1EE', 'gelande': '17191C', 'torvane': '123A2A', 'sovereign': 'B9BEC6', 'serafina': 'C4161C', 'valor': 'F08A12', 'aervelto': 'D8B213', 'zuffen': 'E9E9E6', 'kaveria': '2A5BC0', 'ironvale': '5E1226', 'braunhof': '3C6FB0', 'rampart': 'D8481C', 'miravo': '9A1B22', 'kanzo': 'C9CDD2'}
@functools.lru_cache(None)
def car(n, hexc):
    import texview
    paint = tuple(rgb(hexc)); T, UV, COL, TD, atlas = texview.load(f'/home/claude/cars3/{CARF.get(n, n)}_v3.glb', paint)
    col = lin(COL.copy()); u = UV.mean(1)
    if atlas is not None and TD.any(): s = atlas.shape[0]; col[TD] = lin(atlas[np.clip((u[TD, 1]*s).astype(int), 0, s-1), np.clip((u[TD, 0]*s).astype(int), 0, s-1)] / 255.)
    isP = (np.abs(COL - np.array(paint)).sum(1) < 1e-3) & ~TD
    ref = np.where(isP, .13, .04); g = np.abs(COL - np.array((.25, .32, .4))).sum(1) < 1e-3; col[g] = .012; ref[g] = .22
    lo = T.reshape(-1, 3)[:, 1].min()
    return T - np.array([0, lo, 0]), col, ref
REC = np.dtype([('p', '<f4', 9), ('c', '<f4', 3), ('e', '<f4'), ('r', '<f4'), ('t', '<f4')])
REFL = {'Marble': .1, 'Metal': .16, 'Foil': .3, 'Glass': .12, 'SmoothPlastic': .05, 'Granite': .05, 'WoodPlanks': .03, 'Wood': .02, 'CorrodedMetal': .02, 'DiamondPlate': .1}
def build(models, cars, extra=(), night=True, crop=None):
    R = []; L = []
    def add(tri, col, em, re, tr):
        r = np.zeros(len(tri), REC); r['p'] = tri.reshape(-1, 9); r['c'] = col; r['e'] = em; r['r'] = re; r['t'] = tr; R.append(r)
    for m in models:
        for k, (p, rot), s, hx, mat, tr, re, _ in M[m]['P']:
            if tr > .97: continue
            if crop and not crop(p): continue
            c = lin(rgb(hx))
            if k.startswith('m:'):
                name = k.split(':')[2]; q = kit().get(name)
                if q is None: q = SH['p'] + (None, False); print('no mesh', name)
                v, f, col, tx = q; col = c if col is None or not tx else col
                add((v*s) @ rot.T + p if False else ((v*s) @ rot.T + p)[f], col, 0, .03, tr); continue
            v, f = SH[k]; add((((v*s) @ rot.T) + p)[f], c, {'Neon': 1.7}.get(mat, 0), max(re, REFL.get(mat, .0)), tr if mat != 'Neon' else (tr if tr > .3 else 0))
        for p, hx, rg, br in M[m]['L']: L.append(tuple(p) + tuple(lin(rgb(hx))) + (rg, br))
    for n, (p, rot) in cars:
        T, col, ref = car(n, CARC.get(n, 'B0B0B0')); add((T.reshape(-1, 3) @ rot.T + p).reshape(-1, 3, 3), col, -1, ref, 0)
    for t in extra: add(*t)
    r = np.concatenate(R); l = np.array(L, '<f4').reshape(-1, 8)
    with open(HERE+'s.bin', 'wb') as f: f.write(np.int32(len(r)).tobytes()); f.write(r.tobytes()); f.write(np.int32(len(l)).tobytes()); f.write(l.tobytes())
    return len(r), len(l)
def quad(c, w, d, col): x, y, z = c; a = np.array([[x-w, y, z-d], [x+w, y, z-d], [x+w, y, z+d], [x-w, y, z+d]], float); return (a[[[0, 1, 2], [0, 2, 3]]], lin(rgb(col)), 0, 0, 0)
def city(c, y0, seed=3, night=True): # a rough skyline around a flat, only so that the windows are not empty
    g = np.random.default_rng(seed); T, C, E = [], [], []; out = []
    for _ in range(420):
        a = g.uniform(0, 6.283); r = g.uniform(260, 1500); h = g.uniform(60, 260) + (g.uniform(100, 420) if g.random() < .16 else 0); w = g.uniform(30, 70)
        p = np.array([c[0]+np.cos(a)*r, h/2 + y0, c[2]+np.sin(a)*r]); v = box_v*np.array([w, h, w*g.uniform(.7, 1.3)]) + p
        k = g.uniform(.05, .13) if night else g.uniform(.25, .55); out.append((v[box_f], np.array([k*1.0, k*.98, k*1.1 if night else k]), 0, 0, 0))
        if night:
            n = int(h/9); 
            for q in range(n):
                if g.random() < .5: continue
                for s_ in (-1, 1):
                    y = y0+4+q*9; e = box_v*np.array([w*1.01 if s_ > 0 else w*g.uniform(.3, .8), 1.2, w*g.uniform(.3, .8) if s_ > 0 else w*1.32]) + np.array([p[0], y, p[2]]); out.append((e[box_f], lin(rgb('FFD79A' if g.random() < .7 else 'BFD8FF'))*.55, 1, 0, 0))
    out.append(quad((c[0], y0, c[2]), 4000, 4000, '15181f' if night else '5b6168')); return out
NIGHT = dict(sun=(.3, .5, -.4), sunc=(.03, .035, .06), sky1=(.012, .016, .05), sky0=(.16, .09, .16), amb=.16)
DUSK = dict(sun=(-.8, .28, -.5), sunc=(1.5, .8, .42), sky1=(.18, .27, .55), sky0=(.95, .5, .36), amb=.2)
DAY = dict(sun=(-.5, .8, -.55), sunc=(2.0, 1.85, 1.6), sky1=(.22, .42, .85), sky0=(.7, .82, .95), amb=.24)
def shoot(jobs, spp=24, W=1280, H=720, out='/home/claude/view/'):
    txt = ''
    for n, c, t, fov, L in jobs: txt += ' '.join(map(str, [HERE+n+'.f32', W, H, spp, *c, *t, fov, *L['sun'], *L['sunc'], *L['sky1'], *L['sky0'], L['amb']])) + '\n'
    subprocess.run([HERE+'pt', HERE+'s.bin'], input=txt.encode(), check=True, stdout=subprocess.DEVNULL)
    for n, *_ in jobs:
        im = np.fromfile(HERE+n+'.f32', '<f4').reshape(H, W, 3); os.remove(HERE+n+'.f32')
        im = im*1.15; g = cv2.GaussianBlur(np.clip(im-.85, 0, 2), (0, 0), W/90); im = im+.35*g
        im = im*(2.51*im+.03)/(im*(2.43*im+.59)+.14); im = np.power(np.clip(im, 0, 1), 1/2.2)
        im = (im*255).astype(np.uint8); im = cv2.fastNlMeansDenoisingColored(im, None, 7, 7, 5, 15); cv2.imwrite(out+n+'.png', im[..., ::-1])
def at(fr, x, y, z): p, r = fr; return (r @ np.array([x, y, z], float) + p).tolist()
def flat(id, views, light=NIGHT, n=None, spp=24, W=1280, H=720, tag=''):
    fr = F[id][0]; best = ['spectra', 'serafina', 'regent']; cs = [(best[i % 3], c) for i, c in enumerate(S.get(id, []))]
    y0 = -0. ; print(id, build(['NYDApartment_'+id], cs, city(fr[0], y0, night=light is NIGHT)))
    shoot([(f'{id}{tag}_{i}', at(fr, *a), at(fr, *b), fov, light) for i, (a, b, fov) in enumerate(views) if n is None or i in n], spp, W, H)
def park(id, views, own=('spectra', 'serafina', 'regent', 'sovereign', 'valor', 'torvane', 'aervelto', 'gelande'), spp=24, W=1280, H=720):
    fr = F[id][1]; print(id, build(['NYDParking_'+id], list(zip(own, B[id])), [])); shoot([(f'park_{id}_{i}', at(fr, *a), at(fr, *b), fov, dict(NIGHT, amb=.14)) for i, (a, b, fov) in enumerate(views)], spp, W, H)
def hall(id, views, light=DUSK, spp=24, W=1280, H=720):
    fr = D[id]; cs = [(p[7], p[1]) for p in M['NYDHall_'+id]['P'] if p[7] != '-']; print(id, cs[:2], build(['NYDHall_'+id], cs, [quad((fr[0][0], .05, fr[0][2]), 900, 900, '4a4d52')])); shoot([(f'hall_{id}_{i}', at(fr, *a), at(fr, *b), fov, light) for i, (a, b, fov) in enumerate(views)], spp, W, H)
def portal(id, views, light=DUSK, spp=24, W=1280, H=720):
    fr = F[id][2]; print(id, build(['NYDPortal_'+id], [], [quad((fr[0][0], .05, fr[0][2]), 600, 600, '4a4d52')])); shoot([(f'portal_{id}_{i}', at(fr, *a), at(fr, *b), fov, light) for i, (a, b, fov) in enumerate(views)], spp, W, H)

def villa(views, light=DUSK, spp=10, W=640, H=360, tag='', night=False, crop=None, cars=('spectra', 'serafina')):
    fr = F['beach'][0]; cs = list(zip(cars, S.get('beach', [])))
    p0 = fr[0]; ex = [quad((p0[0]+900, -6, p0[2]), 900, 1600, '2a5a6e'), quad((p0[0]-560, -.05, p0[2]), 440, 1600, '7d7a74')]
    print('villa', build(['NYDApartment_beach'], cs, ex, crop=crop)); shoot([(f'villa{tag}_{i}', at(fr, a[0]*4, a[1], -a[2]*4), at(fr, b[0]*4, b[1], -b[2]*4), fov, light) for i, (a, b, fov) in enumerate(views)], spp, W, H)
