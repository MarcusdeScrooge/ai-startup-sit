"""A picture of R171 put together from the baked models and the formula of the ground: the beach, the apron. python3 pic171.py out.jpg LOOK (look171.c, built)"""
import sys, os, numpy as np, cv2, json, subprocess
OUT, LOOK = sys.argv[1:3]; sys.argv = ['x']; sys.path[:0] = ['/home/claude/ai-startup-sit/tools/cars', '/home/claude/tools']
import look, gltf, texbake
M = '/home/claude/nydassets/assets/upload/models/r171_'; L = []; pi = np.pi
def RY(a): c, s = np.cos(a), np.sin(a); return np.array([[c, 0, s], [0, 1, 0], [-s, 0, c]])
def put(r, p, R=np.eye(3), s=1.): r = r.copy(); r['p'] = (r['p'].reshape(-1, 3)*s@R.T+np.array(p, float)).reshape(-1, 9); r['n'] = (r['n'].reshape(-1, 3)@R.T).reshape(-1, 9); return r
def baked(name, alpha=False, only=None, ty=0):
    j, b, P = gltf.prims(M+name+'.glb'); idx, R = {}, []
    for p in P:
        if p['names'][-1].startswith('REF') or not len(p['f']) or only and p['names'][-1] != only: continue
        a = p['p']['attributes']; t = p['v'][p['f']]; tx = j['materials'][p['mat']].get('pbrMetallicRoughness', {}).get('baseColorTexture'); q = tx['index']
        if q not in idx:
            idx[q] = len(L); im = cv2.resize(texbake.decode(j, b, q)[0][..., :3], (1024, 1024), interpolation=cv2.INTER_AREA)
            if alpha: # the holes get a colour the painter leaves out
                i = j['images'][j['textures'][q]['source']]; v = j['bufferViews'][i['bufferView']]; o = v.get('byteOffset', 0); A = cv2.imdecode(np.frombuffer(bytes(b[o:o+v['byteLength']]), np.uint8), cv2.IMREAD_UNCHANGED); A = cv2.resize(A, (1024, 1024)); im = np.where((A[..., 3] < 100)[..., None], np.array([255, 0, 255], np.uint8), im).astype(np.uint8)
            L.append(im)
        uv = gltf.acc(j, b, a['TEXCOORD_0']).astype(float)[p['f']]; nn = gltf.acc(j, b, a['NORMAL']).astype(float)[p['f']] if alpha and 'NORMAL' in a else look.facen(t); R.append(look.pack(t, nn, uv, np.ones(3), ty, idx[q]))
    return np.concatenate(R)
def jet(name, tone, accent):
    j, b, P = gltf.prims(M+'jet_'+name+'.glb'); R = []
    for p in P:
        n = p['names'][-1]
        if n.startswith('REF'): continue
        t = p['v'][p['f']]; a = p['p']['attributes']; nn = gltf.acc(j, b, a['NORMAL']).astype(float)[p['f']] if 'NORMAL' in a else look.facen(t)
        c, ty = {'Paint': (tone, 1), 'Accent': (accent, 1), 'Glass': ('10161c', 1), 'Dark': ('16181b', 5), 'Metal': ('c8ccd0', 2), 'Seat': ('d8c6a0', 0)}[n]; R.append(look.pack(t, nn, None, look.lin(look.rgb(c)), ty, -1))
    return np.concatenate(R)
def box(p, s, c, ty=0, R=np.eye(3)):
    s = np.array(s)/2; v = np.array([[x, y, z] for x in (-1, 1) for y in (-1, 1) for z in (-1, 1)])*s; F = [(0, 1, 3, 2), (4, 6, 7, 5), (0, 4, 5, 1), (2, 3, 7, 6), (0, 2, 6, 4), (1, 5, 7, 3)]; t = np.array([[v[a], v[b_], v[c_]] for f in F for a, b_, c_ in ((f[0], f[1], f[2]), (f[0], f[2], f[3]))])@R.T+np.array(p, float); return look.pack(t, look.facen(t), None, look.lin(look.rgb(c)), ty, -1)
# the ground, as in Solara.lua
def depth(x, z):
    q = np.maximum((abs(x)/1260)**2.7+(abs(z)/480)**2.7, 1e-6); l = np.hypot(x, z); d = (q**(-1/2.7)-1)*l; b = np.sqrt((x+790)**2+((z-470)*1.15)**2)-215; d = np.where(z > 0, np.minimum(d, b+6), d); return d+11*np.sin(x*.0131+1.4*np.sin(z*.0097+1))+7*np.sin(z*.0213+1.2*np.sin(x*.0171))
soft = lambda u: np.clip(u, 0, 1)**2*(3-2*np.clip(u, 0, 1))
def hill(x, z):
    g = lambda h, a, b, s, t: h*np.exp(-((x-a)**2/(2*s*s)+(z-b)**2/(2*t*t))); a, b, c = g(124, 820, 175, 135, 92), g(70, 1000, 90, 80, 70), g(46, 610, 210, 70, 60); m = np.maximum(np.maximum(a, b), c); h = (m+.35*(a+b+c-m))*soft((z+95)/95); return np.where(h < 2.5, 0, (h-2.5)*(1+.10*np.sin(x*.05+z*.03)+.07*np.sin(z*.09-x*.04)))
def soil(x, z): d = depth(x, z); t = d/84; return np.where(d >= 84, -.3+hill(x, z)*soft((d-84)/60), np.where(d >= 0, -6+5.7*t*(1.5-.5*t), np.maximum(-26, -6+d*.105))), d
def ground(x0, x1, z0, z1, q=5.):
    X, Z = np.meshgrid(np.arange(x0, x1+.1, q), np.arange(z0, z1+.1, q)); Y, D = soil(X, Z); V = np.stack([X, Y, Z], 2); gy, gx = np.gradient(Y, q); N = np.stack([-gx, np.ones_like(X), -gy], 2); N /= np.linalg.norm(N, axis=2, keepdims=True); rng = np.random.default_rng(2)
    T, NN, C = [], [], []; w = .5+.3*np.sin(X*.031+1.7*np.sin(Z*.023))+.2*np.sin(Z*.047+1.3*np.sin(X*.039+1)); steep = np.hypot(gx, gy); col = np.where((D < 118+w*40)[..., None], look.lin(look.rgb('ecd9b0')), np.where((steep > 1.0)[..., None], look.lin(look.rgb('6b665c')), look.lin(look.rgb('5c8f3c')))); col = col*(1+rng.uniform(-.025, .025, X.shape))[..., None]
    for a, b, c in (((0, 0), (1, 0), (1, 1)), ((0, 0), (1, 1), (0, 1))):
        k = lambda A, o: A[o[0]:A.shape[0]-1+o[0], o[1]:A.shape[1]-1+o[1]].reshape(-1, A.shape[2]); T.append(np.stack([k(V, a), k(V, b), k(V, c)], 1)); NN.append(np.stack([k(N, a), k(N, b), k(N, c)], 1)); C.append(k(col, a))
    T, NN, C = map(np.concatenate, (T, NN, C)); ok = T[:, :, 1].max(1) > -9; return look.pack(T[ok], NN[ok], None, C[ok], 0, -1)
def sea(x0, x1, z0, z1, y=-6., q=24.):
    o = []
    for x in np.arange(x0, x1, q):
        for z in np.arange(z0, z1, q): o.append([[x, y, z], [x, y, z+q], [x+q, y, z+q]]); o.append([[x, y, z], [x+q, y, z+q], [x+q, y, z]])
    t = np.array(o, float); _, d = soil(t[:, :, 0].mean(1), t[:, :, 2].mean(1)); u = np.clip(-d/260, 0, 1)[:, None]; return look.pack(t, look.facen(t), None, look.lin(look.rgb('35b6bd'))*(1-u)+look.lin(look.rgb('0f5f86'))*u, 9, -1)
HUTS = [(-520, 318, 0), (-430, 326, 0), (-340, 330, 0), (-250, 332, 0), (-160, 332, 0), (-70, 332, 0), (301, 520, pi/2, 1), (359, 520, -pi/2, 1), (301, 600, pi/2, 1), (359, 600, -pi/2, 1)]; SETS = [(-480, 392, .1), (-385, 398, -.1), (-295, 400, .15), (-205, 402, 0), (-115, 402, -.12), (-20, 400, .1), (60, 352, .3), (150, 360, -.2), (205, 338, .1), (232, 385, -.15)]
hut, setk, bar, term = baked('solara_hut'), baked('solara_set'), baked('solara_bar'), baked('solara_terminal'); A, B = baked('palm', True, 'palm_a'), baked('palm', True, 'palm_b')
for r in (A, B): r['col'] = look.lin(np.ones(3))*1.12
def both(r): q = r.copy(); q['p'] = r['p'].reshape(-1, 3, 3)[:, ::-1].reshape(-1, 9); q['n'] = r['n'].reshape(-1, 3, 3)[:, ::-1].reshape(-1, 9); q['uv'] = r['uv'].reshape(-1, 3, 2)[:, ::-1].reshape(-1, 6); return q
S = [put(hut, (h[0], .95 if len(h) > 3 else -.3, h[1]), RY(h[2])) for h in HUTS]+[put(setk, (x, float(soil(np.array(x), np.array(z))[0])-.02, z), RY(a)) for x, z, a in SETS]+[put(bar, (118, -.25, 262)), put(term, (40, -.1, -48), RY(pi))]
rng = np.random.default_rng(171); got = []
def palm(x, z, h, k):
    if z < -180 and abs(x) < 1060 or abs(x-60) < 250 and -215 < z < -20 or abs(x-40) < 16 and z < 330 or abs(x-330) < 12 and z > 300 or any((x-q[0])**2+(z-q[1]-6)**2 < 23**2 for q in HUTS) or (x-118)**2+(z-262)**2 < 441 or any((x-q[0])**2+(z-q[1])**2 < 81 for q in SETS) or any((x-a)**2+(z-b)**2 < 169 for a, b in got): return
    got.append((x, z)); S.append(put((A, B)[k], (x, float(soil(np.array(x), np.array(z))[0])-.4, z), RY(rng.uniform(0, 2*pi)), h))
for x in range(-1180, 1181, 26):
    for s in (1, -1):
        z = s*480.
        for _ in range(60):
            if depth(np.array(float(x)), np.array(z)) > rng.uniform(66, 120): break
            z -= s*9
        if s > 0 or abs(x) > 1030: palm(x+rng.uniform(-9, 9), z+rng.uniform(-8, 8), rng.uniform(25, 37), int(rng.integers(0, 2)))
for _ in range(420):
    x, z = rng.uniform(-1150, 1150), rng.uniform(-150, 330)
    if depth(np.array(x), np.array(z)) > 90 and (abs(x-60) > 60 or z > 0): palm(x, z, rng.uniform(20, 34), int(rng.integers(0, 2)))
    if len(got) > 190: break
for h in HUTS[:6]: palm(h[0]+25, h[1]+rng.uniform(-10, 16), rng.uniform(24, 31), int(rng.integers(0, 2)))
S += [box((40, -.18, 152), (12, .4, 338), 'b98f62'), box((185, -.18, 326), (290, .4, 10), 'b98f62'), box((330, .9, 499), (12, .4, 338), 'b98f62'), box((330, .9, 660), (42, .4, 20), 'b98f62'), box((0, -.25, -250), (2000, 1, 110), '53565a'), box((60, -.3, -140), (440, 1, 112), '8f9296')]+[box((x, .27, -250), (28, .04, 1.6), 'f0f1ee') for x in range(-870, 871, 56)]+[box((w, .22, -124), (.7, .04, 92), 'f2c14a') for w in (-70, 70, 210)]
S += [box((330+s*5.7, -10, z), (1, 25, 1), '6e5238') for z in range(354, 668, 34) for s in (-1, 1)]
S += [put(jet('global7', 'f4f2ec', 'c9a24a'), (70, .2, -132)), put(jet('g650', '14161a', 'd0a640'), (210, .2, -132)), put(jet('honda', 'b81a22', 'f2f2f0'), (-70, .2, -132))]
S += [ground(-1400, 1400, -700, 760), sea(-1400, 1400, 250, 1300), sea(-6000, 6000, -6000, 250, q=400.), sea(-6000, 6000, 1290, 8000, q=400.), sea(-6000, -1390, 250, 1300, q=400.), sea(1390, 6000, 250, 1300, q=400.)]; sc = np.concatenate(S); print(len(sc), len(L))
def shot(cam, tgt, fov, W, H, ex, sx, sz):
    look.subprocess_env = None; r = sc; c = np.array(cam, float); f = np.array(tgt, float)-c; f /= np.linalg.norm(f); rt = np.cross(f, [0, 1, 0]); rt /= np.linalg.norm(rt); u = np.cross(rt, f); data = np.int32([W, H, 2, len(r), len(L), 1024]).tobytes()+np.float32(np.r_[c, rt, u, f, fov]).tobytes()+r.tobytes()+b''.join(l[..., :3].tobytes() for l in L)
    o = subprocess.run([LOOK], input=data, capture_output=True, env=dict(os.environ, EX=str(ex), SX=str(sx), SZ=str(sz))).stdout; return np.frombuffer(o, np.uint8).reshape(H, W, 3)[..., ::-1].copy()
ims = [shot((520, 62, 730), (190, 6, 350), 52, 1280, 720, 620, 150, 300), shot((-52, 17, -236), (110, 13, -96), 64, 1280, 620, 300, 120, -60), shot((-142, 9, 440), (-300, 13, 335), 60, 1280, 620, 260, -280, 360)]
cv2.imwrite(OUT, np.vstack(ims), [1, 90])
