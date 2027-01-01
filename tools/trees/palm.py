"""R171. Coconut palms of CAYO SOLARA: our own trunks and crowns, the picture of the leaf and of the bark from "Coconut Palm" by evolveduk (CC BY 4.0).
python3 palm.py OUT_DIR check.jpg   Two meshes in one file, one unit high: straight, leaning. One picture 1024 x 1024: the leaf on the left half, bark and nuts on the right."""
import sys, numpy as np, cv2
OUT, PIC = sys.argv[1], sys.argv[2]; sys.argv = ['x']; sys.path[:0] = ['/home/claude/ai-startup-sit/tools/trees', '/home/claude/tools']
import os; os.chdir('/tmp/dw'); import gltf; from trees import write
j, b = gltf.load('/home/claude/cand170/cand/r170_coconut.glb')
def pic(i): im = j['images'][j['textures'][i]['source']]; v = j['bufferViews'][im['bufferView']]; return cv2.imdecode(np.frombuffer(bytes(b[v.get('byteOffset', 0):v.get('byteOffset', 0)+v['byteLength']]), np.uint8), cv2.IMREAD_UNCHANGED)
leaf, bark, nut = pic(6), pic(0), pic(12)
A = np.zeros((1024, 1024, 4), np.uint8); q = cv2.resize(leaf, (512, 1024), interpolation=cv2.INTER_AREA).astype(np.float32); q[..., :3] = np.clip(q[..., :3]*[1.05, 1.22, 1.12], 0, 255); A[:, :512] = q; A[:, :512, 3] = np.where(A[:, :512, 3] > 100, 255, 0)
k = cv2.resize(bark[:, :, :3], (512, 512), interpolation=cv2.INTER_AREA).astype(np.float32); A[:512, 512:, :3] = np.clip(k*[.92, 1.02, 1.12]+6, 0, 255); A[:512, 512:, 3] = 255; A[512:, 512:, :3] = cv2.resize(nut[:, :, :3], (512, 512)); A[512:, 512:, 3] = 255
cv2.imwrite('/tmp/dw/palm.png', A)
def palm(seed, lean, fronds=17, H=.80):
    g = np.random.default_rng(seed); P, N, U, F = [], [], [], []; n0 = 0
    def add(p, n, u, f): nonlocal n0; P.append(p); N.append(n); U.append(u); F.append(np.array(f)+n0); n0 += len(p)
    t = np.linspace(0, 1, 11); X = np.stack([lean*t**1.7, H*t, .25*lean*np.sin(t*2.6)], 1); S = 10; R = .030*(1-.45*t)+.022*np.exp(-t*14)
    for i in range(10): # the trunk: each length of it wears the bark once
        D = X[i+1]-X[i]; D /= np.linalg.norm(D); e = np.cross(D, [0, 0, 1.]); e /= np.linalg.norm(e); w = np.cross(D, e); a = np.linspace(0, 2*np.pi, S+1); r = np.cos(a)[:, None]*e+np.sin(a)[:, None]*w; p = np.concatenate([X[i]+r*R[i], X[i+1]+r*R[i+1]])
        u = np.concatenate([np.stack([.505+.49*a/(2*np.pi), np.full(S+1, .245 if i > 0 else .495)], 1), np.stack([.505+.49*a/(2*np.pi), np.full(S+1, .005 if i > 0 else .255)], 1)]); add(p, np.concatenate([r, r]), u, [q for s in range(S) for q in ((s, s+1, s+S+1), (s+1, s+S+2, s+S+1))])
    T = X[-1]
    for c in range(7): # nuts
        a = 2*np.pi*c/7+g.uniform(0, .5); m = T+np.array([np.cos(a)*.034, -.030-.012*(c % 2), np.sin(a)*.034]); th = np.linspace(0, np.pi, 6); ph = np.linspace(0, 2*np.pi, 8); q = np.array([[np.sin(x)*np.cos(y), np.cos(x), np.sin(x)*np.sin(y)] for x in th for y in ph]); u = np.array([[.55+.4*y/(2*np.pi), .55+.4*x/np.pi] for x in th for y in ph]); add(m+q*[.021, .025, .021], q, u, [f for i in range(5) for k_ in range(7) for f in ((i*8+k_, i*8+k_+1, (i+1)*8+k_), (i*8+k_+1, (i+1)*8+k_+1, (i+1)*8+k_))])
    for c in range(fronds): # leaves: a bent spine, two halves that hang like a roof
        tier = c % 3; a = 2*np.pi*(c*.381966)+g.uniform(-.1, .1); L = g.uniform(.36, .45)*(1 if tier else .88); up = (1.05, .55, .02)[tier]+g.uniform(-.1, .1); fall = (1.9, 1.75, 1.35)[tier]; K = 8; s = np.linspace(0, 1, K); d = np.array([np.cos(a), 0, np.sin(a)]); side = np.array([-np.sin(a), 0, np.cos(a)]); ang = up-fall*s**1.15; st = np.stack([np.cos(ang), np.sin(ang)], 1)*L/(K-1); pt = np.concatenate([[[0, 0]], np.cumsum(st[:-1], 0)]); sp = T+[0, .012, 0]+pt[:, :1]*d+pt[:, 1:]*[0, 1, 0]
        nr = np.stack([-np.sin(ang), np.cos(ang)], 1); nn = nr[:, :1]*d+nr[:, 1:]*[0, 1, 0]; w = .135*np.sin(np.pi*np.clip(s*.86+.13, 0, 1))**.65; droop = .55+.35*s
        for sg in (-1, 1):
            o = sp+side*sg*w[:, None]*np.cos(droop)[:, None]-nn*w[:, None]*np.sin(droop)[:, None]; p = np.concatenate([sp, o]); m = np.concatenate([nn+[0, .5, 0], nn+[0, .5, 0]+side*sg*.5]); m /= np.linalg.norm(m, axis=1, keepdims=True); u = np.concatenate([np.stack([np.full(K, .25), 1-s*.995-.002], 1), np.stack([np.full(K, .25+sg*.248), 1-s*.995-.002], 1)])
            f = [q for i in range(K-1) for q in ((i, i+1, i+K), (i+1, i+K+1, i+K))]; add(p, m, u, f); add(p, m, u, [(x, z, y) for x, y, z in f])
    return [np.concatenate(x).astype(np.float32) for x in (P, N, U)]+[np.concatenate(F).astype(np.uint32)]
M = [('palm_a', palm(3, .09)), ('palm_b', palm(8, .34, 16, .70))]
for n, (v, _, _, f) in M: lo, hi = v.min(0), v.max(0); print(n, len(f), 'middle {%.4f,%.4f,%.4f}' % tuple((lo+hi)/2), 'size {%.4f,%.4f,%.4f}' % tuple(hi-lo))
write(f'{OUT}/r171_palm.glb', [(n, (v, n_, u, f)) for n, (v, n_, u, f) in M], '/tmp/dw/palm.png')
def draw(m, eye, W=560, Ht=620, fov=36): # a small painter with a test for holes
    v, n, u, f = m; eye = np.array(eye, float); fw = np.array([0, .47, 0])-eye; fw /= np.linalg.norm(fw); r = np.cross(fw, [0, 1, 0]); r /= np.linalg.norm(r); up = np.cross(r, fw); q = v-eye; z = q@fw; k = .5*Ht/np.tan(np.radians(fov/2)); s = np.stack([W/2+q@r/z*k, Ht/2-q@up/z*k], 1); im = np.tile(np.array([222, 205, 180], np.float32), (Ht, W, 1)); zb = np.full((Ht, W), 1e9); sun = np.array([.4, .8, -.45]); sun /= np.linalg.norm(sun)
    for t in f:
        a, b_, c = s[t]; x0, x1 = int(max(0, min(a[0], b_[0], c[0]))), int(min(W-1, max(a[0], b_[0], c[0]))+1); y0, y1 = int(max(0, min(a[1], b_[1], c[1]))), int(min(Ht-1, max(a[1], b_[1], c[1]))+1); den = (b_[1]-c[1])*(a[0]-c[0])+(c[0]-b_[0])*(a[1]-c[1])
        if abs(den) < 1e-9 or x1 <= x0 or y1 <= y0: continue
        X_, Y_ = np.meshgrid(np.arange(x0, x1)+.5, np.arange(y0, y1)+.5); l0 = ((b_[1]-c[1])*(X_-c[0])+(c[0]-b_[0])*(Y_-c[1]))/den; l1 = ((c[1]-a[1])*(X_-c[0])+(a[0]-c[0])*(Y_-c[1]))/den; l2 = 1-l0-l1; m_ = (l0 >= 0) & (l1 >= 0) & (l2 >= 0)
        if not m_.any(): continue
        zz = l0*z[t[0]]+l1*z[t[1]]+l2*z[t[2]]; uv = l0[..., None]*u[t[0]]+l1[..., None]*u[t[1]]+l2[..., None]*u[t[2]]; px = A[np.clip((uv[..., 1]*1024).astype(int), 0, 1023), np.clip((uv[..., 0]*1024).astype(int), 0, 1023)]; m_ &= (px[..., 3] > 100) & (zz < zb[y0:y1, x0:x1]); nn = n[t].mean(0); sh = .55+.55*max(0, nn@sun/np.linalg.norm(nn)); im[y0:y1, x0:x1][m_] = np.clip(px[..., :3][m_]*sh*1.25, 0, 255); zb[y0:y1, x0:x1][m_] = zz[m_]
    return im.astype(np.uint8)
cv2.imwrite(PIC, np.hstack([draw(M[0][1], (1.3, .55, -1.5)), draw(M[1][1], (.9, .5, -1.9)), draw(M[0][1], (.4, .1, .8), fov=70), cv2.resize(A[..., :3], (620, 620))]))
