"""Pictures of R170 put together from the baked models: the yard, the open truck, a look into it, the look out of the boot. python3 pic170.py out.jpg"""
import sys, numpy as np, cv2, json, glob
OUT = sys.argv[1]; sys.argv = ['x']; sys.path[:0] = ['/home/claude/ai-startup-sit/tools/cars', '/home/claude/tools']
import look, gltf, texbake
M = '/home/claude/rooms/out/'; L = []
def baked(name):
    j, b, P = gltf.prims(M+name+'.glb'); idx, R = {}, []; ref = next((p for p in P if p['names'][-1].startswith('REF')), None); k = 1.
    for p in P:
        if p['names'][-1].startswith('REF') or not len(p['f']): continue
        a = p['p']['attributes']; t = p['v'][p['f']]*k; tx = j['materials'][p['mat']].get('pbrMetallicRoughness', {}).get('baseColorTexture'); lay, uv = -1, None
        if tx is not None:
            q = tx['index']
            if q not in idx: idx[q] = len(L); L.append(cv2.resize(texbake.decode(j, b, q)[0], (1024, 1024), interpolation=cv2.INTER_AREA))
            lay = idx[q]; uv = gltf.acc(j, b, a['TEXCOORD_0']).astype(float)[p['f']]
        R.append(look.pack(t, look.facen(t), uv, np.ones(3), 0, lay))
    return np.concatenate(R)
def RX(a): c, s = np.cos(a), np.sin(a); return np.array([[1, 0, 0], [0, c, -s], [0, s, c]])
def RY(a): c, s = np.cos(a), np.sin(a); return np.array([[c, 0, s], [0, 1, 0], [-s, 0, c]])
def put(r, p, R=np.eye(3), s=1.): r = r.copy(); r['p'] = (r['p'].reshape(-1, 3)*s@R.T+np.array(p, float)).reshape(-1, 9); r['n'] = (r['n'].reshape(-1, 3)@R.T).reshape(-1, 9); return r
def box(p, s, c, R=np.eye(3)):
    s = np.array(s)/2; v = np.array([[x, y, z] for x in (-1, 1) for y in (-1, 1) for z in (-1, 1)])*s; F = [(0, 1, 3, 2), (4, 6, 7, 5), (0, 4, 5, 1), (2, 3, 7, 6), (0, 2, 6, 4), (1, 5, 7, 3)]; t = np.array([[v[a], v[b], v[c_]] for f in F for a, b, c_ in ((f[0], f[1], f[2]), (f[0], f[2], f[3]))]); c0 = t.mean(1); n = np.cross(t[:, 1]-t[:, 0], t[:, 2]-t[:, 0]); bad = (n*c0).sum(1) < 0; t[bad] = t[bad][:, ::-1]; t = t@R.T+np.array(p, float); return look.pack(t, look.facen(t), None, look.lin(look.rgb(c)), 0, -1)
D = json.load(open(M+'cargo_truck.json'))['marks']; T = baked('cargo_truck'); g = [box((0, -.3, 0), (182, .6, 182), '55585c'), box((38, -.28, 100), (44, .6, 60), '55585c')]
K = {k: baked('crate_'+k) for k in ('tv', 'tech', 'shoes', 'watch', 'art', 'tools')}; order = ['watch', 'tech', 'art', 'tv', 'shoes', 'tools', 'tech', 'tv', 'shoes', 'tools']
def truck(at, R, taken=()):
    o = [put(T, at, R)]; h = lambda p: np.array(p, float)@R.T+np.array(at, float)
    for sx, n in ((-1, 'L'), (1, 'R')): o.append(put(baked('cargo_leaf'+n), h((sx*4.7, 4.5, .3)), R@RY(sx*2.63)))
    o.append(put(baked('cargo_ramp'), h((0, 4.5, .35)), R))
    for i, k in enumerate(order):
        m = D['box%d' % (i+1)]
        if i not in taken: o.append(put(K[k], h(m[:3]), R@RY(m[3])))
    return o
S = baked('truck_stop'); R0 = RY(np.pi/2); at = (14, .05, 12); tr = truck(at, R0); f = sorted(glob.glob('/home/claude/nydassets/assets/upload/models/r*_gclass_v3.glb'))[-1]; cr, cl = look.kit(f, '17191C'); cr = cr.copy(); n0 = len(L); cr['layer'][cr['layer'] >= 0] += n0; L += [cv2.resize(x, (1024, 1024)) for x in cl]
own = put(cr, (48, .05, 12), RY(-np.pi/2)); scene = np.concatenate(g+[S, own]+tr); sh = lambda r, c, t, fov: look.shot((r, L), c, t, fov=fov, W=960, H=540)
ims = [sh(scene, (64, 12, 46), (4, 6, 2), 62), sh(scene, (30, 7.6, 12.6), (-20, 8.0, 12), 66)]
ims.append(sh(scene, (4, 9.6, 12.9), (-40, 7.6, 12), 74))
# the boot: origin at the middle of its floor; the street behind it is the yard
W = [(1.75, 0, -1.45, .1), (1.7, 0, .15, -.12), (.15, 0, .75, .2), (-1.55, 0, 1.1, -.1)]; B = [put(baked('boot_well'), (0, 0, 0)), put(baked('boot_lid'), (0, 2.3, -2.4), RX(-1.28))]; bag = baked('loot_bag')
for (x, y, z, a), (m, s) in zip(W, ((bag, .72), (K['tech'], .72), (bag, .72), (K['watch'], .72))): B.append(put(m, (x, y, z), RY(a), s))
yard = put(np.concatenate(g+[S]+tr), (-30, -1.1, 58), RY(np.pi)); ims.append(sh(np.concatenate(B+[yard]), (-1.95, 1.42, -2.05), (.75, 1.75, 4.2), 82))
for im, t in zip(ims, ('стоянка', 'кузов открыт', 'внутри', 'из багажника')): pass
cv2.imwrite(OUT, np.vstack([np.hstack(ims[:2]), np.hstack(ims[2:])]), [1, 90])
