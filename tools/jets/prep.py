"""R171. Four private jets from free models (CREDITS.md): lettering, people and ground equipment are left out, every surface gets a role (Paint, Accent, Belly, Glass, Dark, Metal, Seat),
so the game paints them as it paints the helicopters. Game space: studs, nose to -Z, wheels at y=0, the middle of the fuselage at x=0. python3 prep.py OUT_DIR check.jpg"""
import sys, numpy as np, cv2
OUT, PIC = sys.argv[1], sys.argv[2]; sys.argv = ['x']; sys.path[:0] = ['/home/claude/ai-startup-sit/tools/copter', '/home/claude/ai-startup-sit/tools/cars', '/home/claude/tools']
import types; sys.modules['glbv'] = types.SimpleNamespace(load=None, view=None)
import gltf, texbake, cmesh, normals, look; from build import clip, export
SRC = '/home/claude/cand170/cand/r170_%s.glb'
def soup(name, role):
    j, b, P = gltf.prims(SRC % name); G = {}; tex = {}
    for p in P:
        if p['names'][-1].startswith('REF') or not len(p['f']): continue
        T = p['v'][p['f']].astype(float); mt = j['materials'][p['mat']] if p['mat'] is not None else {}; uv = None
        t = mt.get('pbrMetallicRoughness', {}).get('baseColorTexture')
        def col():
            k = t['index']
            if k not in tex: tex[k] = texbake.decode(j, b, k)[0][..., :3][..., ::-1]/255.
            q = gltf.acc(j, b, p['p']['attributes']['TEXCOORD_%d' % t.get('texCoord', 0)]).astype(float)[p['f']].mean(1); q -= np.floor(q); h, w = tex[k].shape[:2]; return tex[k][np.minimum((q[:, 1]*h).astype(int), h-1), np.minimum((q[:, 0]*w).astype(int), w-1)]
        r = role(mt.get('name'), '/'.join(p['names']), T, col)
        if r is None: continue
        for k, m in (r.items() if isinstance(r, dict) else ((r, slice(None)),)): G.setdefault(k, []).append(T[m])
    return {k: np.concatenate(v) for k, v in G.items() if sum(len(x) for x in v)}
def honda(m, n, T, col): return 'Paint' if m.startswith('wire') else 'Glass' if m.startswith('textura') else 'Dark' if m in ('VCXVXC', 'xcxz') else 'Metal'
def g650(m, n, T, col): return {'Material.003': 'Paint', 'Material.001': 'Paint', 'Material.002': 'Glass', 'Material.004': 'Dark', 'Material.005': 'Metal'}.get(m, 'Metal')
def global7(m, n, T, col):
    if m == 'hull': c = col(); hi, lo = c.max(1), c.min(1); dark = hi < .30; acc = (hi-lo > .18) & ~dark; return {'Dark': dark, 'Paint': ~dark} # R178: its stripe of picture cells had torn edges: ours is cut into the body (band)
    return 'Glass' if 'Glass' in m else 'Dark' if m in ('Polybutadiene_Rubber', 'black') else 'Metal'
def phenom(m, n, T, col):
    q = T.reshape(-1, 3); lo, hi = q.min(0), q.max(0)
    if any(w in n for w in ('Airport Ground', 'Component', 'Group#29', 'obj_04', 'Pillow')) or hi[2] > -29.95 and lo[0] > 34.7 and hi[0] < 36.3 and hi[1] < 3.: return None
    if any(w in n for w in ('Seat', 'Armrest', 'Support')): return 'Seat'
    if m in ('Color_000', 'White', 'Material', 'Color_M01'): return 'Paint'
    if m in ('Color_I21', 'Color_D01'): return 'Accent'
    if m in ('Color_008', 'Color_005', 'Color_I03'): return 'Glass' if lo[1] > 3.2 else 'Dark'
    return 'Metal' if m in ('Silver', 'Color_003', 'Color_002', 'Color_0021', 'Color_M03', 'Metal_Corrogated_Shiny', 'Aluminum') else 'Dark'
# role, length in studs, budget, share of the height where the line of the second colour runs (None: the model has its own)
SPEC = {'honda': (honda, 50, 24000, .47), 'phenom': (phenom, 60, 30000, None), 'g650': (g650, 104, 30000, .50), 'global7': (global7, 116, 30000, .5)}
def frame(G, L): # the tail is the highest thing: it goes to +Z
    V = np.concatenate([t.reshape(-1, 3) for t in G.values()]); lo, hi = V.min(0), V.max(0); V0 = (lo+hi)/2; top = V[V[:, 1] > hi[1]-.08*(hi[1]-lo[1])].mean(0)-V0; ax = 0 if abs(top[0]) > abs(top[2]) else 2; s = np.sign(top[ax])
    R = np.array([[0, 0, -s], [0, 1, 0], [s, 0, 0]]) if ax == 0 else np.diag([s, 1, s]); G = {k: (t-[V0[0], lo[1], V0[2]])@R.T for k, t in G.items()}; V = np.concatenate([t.reshape(-1, 3) for t in G.values()]); k = L/np.ptp(V[:, 2]); return {n: t*k for n, t in G.items()}
def gear(G, name): # wheels for the one that came without: struts and tyres
    V = np.concatenate([t.reshape(-1, 3) for t in G.values()]); up = 5.2
    for k in G: G[k] = G[k]+[0, up, 0]
    def cyl(a, b, r, n=16):
        a, b = np.array(a, float), np.array(b, float); d = (b-a)/np.linalg.norm(b-a); u = np.cross(d, [0, 1, .3]); u /= np.linalg.norm(u); w = np.cross(d, u); q = [r*(np.cos(t)*u+np.sin(t)*w) for t in np.linspace(0, 2*np.pi, n+1)]; T = []
        for i in range(n): T += [[a+q[i], b+q[i], a+q[i+1]], [a+q[i+1], b+q[i], b+q[i+1]], [a, a+q[i], a+q[i+1]], [b, b+q[i+1], b+q[i]]]
        return np.array(T)
    dark, metal = [], []
    for x, z, r in ((-6.4, 9, 1.55), (6.4, 9, 1.55), (0, -37, 1.1)):
        metal.append(cyl((x, r, z), (x, up+2.6, z), .32)); metal.append(cyl((x-1., r, z), (x+1., r, z), .3)); dark += [cyl((x+s*.95-.38, r, z), (x+s*.95+.38, r, z), r, 24) for s in (-1, 1)]
    G['Dark'] = np.concatenate([G['Dark']]+dark); G['Metal'] = np.concatenate([G['Metal']]+metal); return G
def band(G, share, name): # a stripe along the fuselage, a darker belly under it on the big one
    V = G['Paint'].reshape(-1, 3); H = np.concatenate([t.reshape(-1, 3) for t in G.values()])[:, 1].max(); core = V[(np.abs(V[:, 2]) < .12*np.ptp(V[:, 2]))]; w = {'honda': 3.3, 'g650': 5.2, 'global7': 5.7}[name]; G.setdefault('Accent', np.zeros((0, 3, 3))); N = np.zeros_like(G['Paint']); y0 = {'honda': 6.15, 'g650': 9.9, 'global7': 9.7}[name]; th = {'honda': .62, 'g650': .8, 'global7': .62}[name]; rise = .012
    near = (np.abs(G['Paint'][:, :, 0]).max(1) < w); T, R_ = G['Paint'][near], G['Paint'][~near]; n = np.zeros_like(T); up, low = clip(T, n, lambda t: t[:, 1]-(y0+rise*t[:, 2])); mid, low = clip(*low, lambda t: t[:, 1]-(y0-th+rise*t[:, 2])); G['Paint'] = np.concatenate([R_, up[0], low[0]]); G['Accent'] = mid[0]
    P = G['Paint']; tip = np.abs(P[:, :, 0]).min(1) > .5*np.ptp(V[:, 0])*.955; fin = (P[:, :, 1].min(1) > H*.80) & (np.abs(P[:, :, 0]).max(1) < 2.2); m = tip | fin; G['Accent'] = np.concatenate([G['Accent'], P[m]]); G['Paint'] = P[~m]; return G
def build(name):
    role, L, budget, line = SPEC[name]; G = soup(name, role); G = frame(G, L)
    if name == 'g650': G = gear(G, name)
    tot = sum(len(t) for t in G.values()); cap = {'Seat': .14}; out = {}
    for k, T in G.items():
        want = int(max(400, min(len(T), budget*cap.get(k, len(T)/tot if k != 'Paint' else .62))))
        v, f = cmesh.weld(T, 2e-4); f = f[(f[:, 0] != f[:, 1]) & (f[:, 1] != f[:, 2]) & (f[:, 0] != f[:, 2])]
        if len(f) > want: v, f, al = cmesh.qem(v, f, np.zeros(len(f), np.int32), 1., (1e9,), want); f = f[al]
        out[k] = v[f]
    G = out
    if name == 'phenom': # the door stands open on the left in the file: it is closed with the mirror of the other side
        box = [lambda t: t[:, 2]+15.05, lambda t: -10.45-t[:, 2], lambda t: t[:, 1]-3.8, lambda t: 8.75-t[:, 1], lambda t: t[:, 0]-1.5, lambda t: 4-t[:, 0]]
        for k in ('Paint', 'Accent', 'Glass'):
            q = G[k][G[k][:, :, 0].mean(1) > 1.]; n = np.zeros_like(q)
            for d in box: (q, n), _ = clip(q, n, d)
            if len(q): G[k] = np.concatenate([G[k], q[:, ::-1]*[-1, 1, 1]])
    if name == 'global7' and 'Accent' in G: # what was left of the lettering on the fin
        A = G['Accent']; m = (np.abs(A[:, :, 0]).max(1) < 2.4) & (A[:, :, 2].min(1) > 34) & (A[:, :, 1].max(1) < 26.4); G['Paint'] = np.concatenate([G['Paint'], A[m]]); G['Accent'] = A[~m]
    if line: G = band(G, line, name)
    R = {}
    for k, T in G.items():
        v, f = cmesh.weld(T, 2e-4); f = f[(f[:, 0] != f[:, 1]) & (f[:, 1] != f[:, 2]) & (f[:, 0] != f[:, 2])]; cn = normals.crease(v, f, 42 if k == 'Paint' else 34); R[k] = (v[f], cn.reshape(-1, 3, 3) if cn.ndim != 3 else cn)
    return R
COL = dict(Paint='E9EDF0', Accent='16457E', Belly='8A9098', Glass='10161C', Dark='1A1C1F', Metal='9AA1A8', Seat='7A4A2A'); TY = dict(Paint=1, Accent=1, Belly=1, Glass=3, Dark=7, Metal=2, Seat=0); ims = []
for n in SPEC:
    G = build(n); export({k: (T, N) for k, (T, N) in G.items()}, f'{OUT}/r171_jet_{n}.glb')
    lim = {'honda': 4.85, 'phenom': 5.15, 'g650': 6.05, 'global7': 6.35}[n]; wing = {} # R178: what one sees through the windows of the cabin: wings and engines beyond the wall
    for k, (T, N) in G.items():
        q = [clip(T, N, lambda t, s=s: s*t[:, 0]-lim)[0] for s in (-1, 1)]; t_, n_ = np.concatenate([a[0].reshape(-1, 3, 3) for a in q]), np.concatenate([a[1].reshape(-1, 3, 3) for a in q])
        if len(t_): wing[k] = (t_, n_)
    export(wing, f'{OUT}/r178_wing_{n}.glb'); print('   wing', {k: len(t) for k, (t, _) in wing.items()}); A = np.concatenate([T.reshape(-1, 3) for T, _ in G.values()]); print(n, {k: len(T) for k, (T, _) in G.items()}, 'lo', A.min(0).round(1), 'hi', A.max(0).round(1))
    glass = G['Glass'][0].reshape(-1, 3); ck = glass[glass[:, 2] < glass[:, 2].min()+.16*np.ptp(glass[:, 2])]; print('   cockpit glass', ck.min(0).round(1), ck.max(0).round(1))
    c = {'phenom': 'E9EDF0', 'honda': 'C4161C', 'g650': '121417', 'global7': 'F2F1EC'}[n]; r = np.concatenate([look.pack(T, N, None, look.lin(look.rgb(c if k == 'Paint' else {'honda': 'F0F2F4', 'g650': 'C9A052', 'global7': 'B08D4F', 'phenom': '16457E'}[n] if k == 'Accent' else COL[k])), TY[k], -1) for k, (T, N) in G.items()]); r2 = r.copy(); r2['p'] = r['p'].reshape(-1, 3, 3)[:, ::-1].reshape(-1, 9); r2['n'] = -r['n'].reshape(-1, 3, 3)[:, ::-1].reshape(-1, 9); r = np.concatenate([r, r2]); L = SPEC[n][1]/60
    for cam in ((-34, 13, -42), (40, 16, 36), (-58, 9, 0)): ims.append(look.shot((r, []), np.array(cam)*L, (0, 5*L, 0), fov=52, W=640, H=380))
cv2.imwrite(PIC, np.vstack([np.hstack(ims[i:i+3]) for i in range(0, len(ims), 3)]))
