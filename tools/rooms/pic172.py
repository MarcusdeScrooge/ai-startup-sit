"""Pictures of R172 put together from the baked models: a street and the roofs of the west side, the street of the east with its watch, two rooms. python3 pic172.py out.jpg LOOK"""
import sys, os, numpy as np, cv2, subprocess
OUT, LOOK = sys.argv[1:3]; sys.argv = ['x']; sys.path[:0] = ['/home/claude/ai-startup-sit/tools/cars', '/home/claude/tools']
import look, gltf, texbake
M = '/home/claude/nydassets/assets/upload/models/'; L = []; pi = np.pi; C_ = {}
def RY(a): c, s = np.cos(a), np.sin(a); return np.array([[c, 0, s], [0, 1, 0], [-s, 0, c]])
def put(r, p, R=np.eye(3)): r = r.copy(); r['p'] = (r['p'].reshape(-1, 3)@R.T+np.array(p, float)).reshape(-1, 9); r['n'] = (r['n'].reshape(-1, 3)@R.T).reshape(-1, 9); return r
def baked(name):
    if name in C_: return C_[name]
    j, b, P = gltf.prims(M+name+'.glb'); idx, R = {}, []
    for p in P:
        if p['names'][-1].startswith('REF') or not len(p['f']): continue
        a = p['p']['attributes']; t = p['v'][p['f']]; q = j['materials'][p['mat']]['pbrMetallicRoughness']['baseColorTexture']['index']
        if q not in idx: idx[q] = len(L); L.append(cv2.resize(texbake.decode(j, b, q)[0][..., :3], (1024, 1024), interpolation=cv2.INTER_AREA))
        R.append(look.pack(t, look.facen(t), gltf.acc(j, b, a['TEXCOORD_0']).astype(float)[p['f']], np.ones(3), 0, idx[q]))
    C_[name] = np.concatenate(R); return C_[name]
def box(p, s, c, ty=0, R=np.eye(3)):
    s = np.array(s)/2; v = np.array([[x, y, z] for x in (-1, 1) for y in (-1, 1) for z in (-1, 1)])*s; F = [(0, 1, 3, 2), (4, 6, 7, 5), (0, 4, 5, 1), (2, 3, 7, 6), (0, 2, 6, 4), (1, 5, 7, 3)]; t = np.array([[v[a], v[b_], v[c_]] for f in F for a, b_, c_ in ((f[0], f[1], f[2]), (f[0], f[2], f[3]))])@R.T+np.array(p, float); return look.pack(t, look.facen(t), None, look.lin(look.rgb(c)), ty, -1)
def rod(a, b, w, c): a, b = np.array(a, float), np.array(b, float); d = b-a; l = np.linalg.norm(d); d /= l; x = np.cross([0, 1, 0], d); x = np.array([1., 0, 0]) if np.linalg.norm(x) < .01 else x/np.linalg.norm(x); return box((a+b)/2, (w, w, l), c, 2, np.stack([x, np.cross(d, x), d], 1))
def man(p, yaw, shirt='2a3038', trousers='22262c', hang=False): # a simple figure, for the size of things
    R = RY(yaw); o = []; P = lambda x, y, z: np.array([x, y, z])@R.T+np.array(p, float)
    for x, y, z, w, h, d, c in ((-.5, 1., 0, .9, 2., .95, trousers), (.5, 1., 0, .9, 2., .95, trousers), (0, 3., 0, 2., 2., 1., shirt), (0, 4.6, 0, 1.15, 1.15, 1.15, 'd9a77f'), (0, 5.15, .05, 1.25, .45, 1.25, '2a1c14')): o.append(box(P(x, y, z), (w, h, d), c, 0, R))
    for s in (-1, 1): o.append(box(P(s*1.4, 4.9 if hang else 3., 0), (.75, 2.1, .8), shirt, 0, R))
    return np.concatenate(o)
def street(z, x0, x1, snow=True): return [box(((x0+x1)/2, -.3, z), (x1-x0, .6, 30), '4a4d51'), *[box(((x0+x1)/2, .0, z+s*21.5), (x1-x0, .32, 13), 'a5a198') for s in (-1, 1)], *[box((x, .02, z), (7, .04, .5), 'd9d4c0') for x in np.arange(x0, x1, 18)]]
def shot(S, cam, tgt, fov, W, H, ex, sx, sz):
    r = np.concatenate(S); c = np.array(cam, float); f = np.array(tgt, float)-c; f /= np.linalg.norm(f); rt = np.cross(f, [0, 1, 0]); rt /= np.linalg.norm(rt); u = np.cross(rt, f)
    data = np.int32([W, H, 2, len(r), len(L), 1024]).tobytes()+np.float32(np.r_[c, rt, u, f, fov]).tobytes()+r.tobytes()+b''.join(l.tobytes() for l in L); o = subprocess.run([LOOK], input=data, capture_output=True, env=dict(os.environ, EX=str(ex), SX=str(sx), SZ=str(sz))).stdout; return np.frombuffer(o, np.uint8).reshape(H, W, 3)[..., ::-1].copy()
s, r = baked('r172_town_s'), baked('r172_town_r'); W = []; T = 49.96
for x, z, t in ((0, -54, 0), (0, 54, 2), (0, 314, 0), (0, -422, 2)): W.append(put(s, (x, .16, z), RY(t*pi/2)))
for n, x, z, t in (('r153_deco', -126, -78, 3), ('r153_brick', -126, 84, 3), ('r153_mans', 126, -84, 1), ('r153_slab', 126, 82, 1), ('r153_twin', -128, -190, 3), ('r153_modern', 128, -210, 1), ('r153_brick', 128, 190, 1)): W.append(put(baked(n), (x, .16, z), RY(t*pi/2)))
W += street(0, -420, 420)+[box((0, -.7, 0), (1400, .6, 1400), '7c8a6a'), *[box((x, -.1, 0), (34, .7, 1200), '4a4d51') for x in (-206, 206)]]
def wire(a, b, up=10.6, dn=7.4): a, b = np.array(a, float), np.array(b, float); k = np.linspace(0, 1, 13); d = np.linalg.norm(b-a); p = a+(b-a)*k[:, None]+np.stack([0*k, up+(dn-up)*k-d*.022*4*k*(1-k), 0*k], 1); return [rod(p[i], p[i+1], .22, '23262a') for i in range(12)]+[rod(a, a+[0, up+.4, 0], .5, 'f2a32c'), rod(b, b+[0, dn+.4, 0], .5, '2a2d30')], p
for a, b in (((-3.4, T, -40.5), (-3.4, T, 40.5)), ((-8.6, T, 40.5), (-8.6, T, -40.5)), ((-3.4, T, -73.5), (-3.4, T, -402.5)), ((-3.4, T, 73.5), (-3.4, T, 294))): w, p = wire(a, b); W += w; q = p[7] if a == (-3.4, T, -40.5) else None; W += [man((q[0], q[1]-6.4, q[2]), 0, 'b83a2e', '2b3a55', True)] if q is not None else []
W.append(man((-17, T, -62), 2.6, '3f6a58', '3a3026')); im1 = shot(W, (58, 84, 74), (-12, 50, -30), 56, 1280, 720, 190, 0, 0)
E = [put(r, (0, .16, -54)), put(baked('r149_walk_tan'), (92, .16, -54)), put(baked('r158_town_b'), (0, .16, 54), RY(pi)), put(baked('r153_slab'), (-128, .16, -84), RY(3*pi/2)), put(baked('r153_deco'), (196, .16, -80), RY(pi/2))]+street(0, -300, 300)+[box((0, -.7, 0), (900, .6, 900), '7c8a6a')]
E += [man((31, .16, -22), -pi/2, '12161c', '1c2128'), man((7.4, 1.4, -33.4), pi, '3a3f46', '20242a'), rod((29.6, 3.4, -23), (28.2, 3.3, -23), .35, '1b1e24')]; im2 = shot(E, (40, 8.4, 6), (-2, 9, -40), 62, 1280, 620, 120, 0, -20)
A = [cv2.imread(f'/home/claude/rooms/out/town_{k}_in.png') for k in 'rs']; cell = lambda a, r_, c: a[r_*560:(r_+1)*560, c*960:(c+1)*960]; im3 = np.hstack([cv2.resize(cell(A[0], 0, 0), (640, 373)), cv2.resize(cell(A[1], 4, 0), (640, 373))])
cv2.imwrite(OUT, np.vstack([im1, im2, im3]), [1, 90])
