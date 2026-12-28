"""SKYLINE DRIVE and the streets of MAPLE HILLS as meshes with one repeating picture (R107). The way comes from the game's own module (dump.luau).
Everything is written 20 times smaller, the REF of the file is therefore 4 studs high: HillsView sets it back."""
import sys, math, numpy as np, cv2; sys.path[:0] = ['/home/claude/view_cabin']; import kit3d as K3
S = 1024; W = 48.; PX = S/W # the picture: 48 studs across, 48 along; u: across, v: along
P, streets, lanes = [], [], []
for l in open('/home/claude/hills/road.txt'):
    q = l.split()
    if q[0] == 'P': P.append(list(map(float, q[1:])))
    elif q[0] == 'S': streets.append(list(map(float, q[1:])))
    elif q[0] == 'LANE': lanes.append((float(q[1]), []))
    elif q[0] == 'L': lanes[-1][1].append(list(map(float, q[1:])))
P = np.array(P)
# ---- the picture: 0..30 the road (two lanes, double yellow line, white edges), 30..36 gravel and dry grass, 36..42 plain asphalt with wear, 42..46 pavement, 46..48 steel
rng = np.random.default_rng(3); T = lambda n: cv2.imread(f'/home/claude/rooms/tex/{n}_Color.jpg')[..., ::-1].astype(np.float32)/255
def tile(n, studs, w, h): im = cv2.resize(T(n), (int(studs*PX),)*2, interpolation=cv2.INTER_AREA); k = int(math.ceil(max(w, h)*PX/im.shape[0]))+1; return np.tile(im, (k, k, 1))[:int(h*PX), :int(round(w*PX))]
im = np.zeros((S, S, 3), np.float32)
def periodic(a, n): # the noise closes at both ends of the length
    q = rng.normal(size=(S, a)).astype(np.float32); f = np.fft.rfft2(q); ky = np.fft.fftfreq(S)[:, None]*S; kx = np.fft.rfftfreq(a)[None]*a; f *= np.exp(-(ky**2+(kx*S/a)**2)/(2*n*n)); q = np.fft.irfft2(f, s=(S, a)); return (q/q.std()).astype(np.float32)
a30 = int(30*PX); as_ = tile('Asphalt012', 12, 30, 48)[:S, :a30]; g = as_.mean(-1, keepdims=True); road = (.6*g+.4*as_)/g.mean()*.27; road = road*(1+.05*periodic(a30, 9)[..., None]+.05*periodic(a30, 40)[..., None]); x = (np.arange(a30)+.5)/PX-15
for c in (-11.2, -4.6, 4.6, 11.2): road *= (1-.14*np.exp(-((x-c)/1.1)**2))[None, :, None]
def line(x0, w, col): m = np.clip((w/2-np.abs(x-x0))*PX+.5, 0, 1)[None, :, None]*np.clip(.86+.12*periodic(a30, 60), .55, 1)[..., None]; global road; road = road*(1-m)+np.array(col, np.float32)*m
line(-.42, .42, (.93, .68, .2)); line(.42, .42, (.93, .68, .2)); line(-13.2, .42, (.88, .87, .83)); line(13.2, .42, (.88, .87, .83)); im[:, :a30] = road
def put(u0, u1, q): a, b = int(round(u0*PX)), int(round(u1*PX)); im[:, a:b] = q[:S, :b-a]
q = tile('Ground037', 6, 6, 48); q = (.8*q.mean(-1, keepdims=True)+.2*q)/q.mean()*np.array([.56, .48, .36], np.float32); put(30, 36, q)
q = tile('Asphalt012', 6, 6, 48); q = q.mean(-1, keepdims=True)/q.mean()*.28*np.ones(3, np.float32); put(36, 42, q)
q = tile('Concrete034', 4, 4, 48); q = q/q.mean()*np.array([.66, .63, .57], np.float32); y = (np.arange(S)+.5)/PX; q[:S][(y % 4) < .1] *= .72; q[:, -int(.7*PX):] *= 1.12; put(42, 46, q)
q = np.ones((S, int(2*PX)+1, 3), np.float32)*np.array([.66, .68, .7], np.float32); xx = (np.arange(q.shape[1])+.5)/PX; q *= (1-.35*np.exp(-((xx-1)/.12)**2))[None, :, None]; q[(y % 12) < .8] *= .8; put(46, 48, q)
im = (np.clip(im, 0, 1)*255).astype(np.uint8); cv2.imwrite('/home/claude/hills/road.png', im[..., ::-1])
U = lambda a: a/W
class Mesh:
    def __init__(s): s.v, s.n, s.t, s.f = [], [], [], []
    def grid(s, V, UV, flip=False): # V: rows (along) x columns (across) x 3
        a, b = V.shape[:2]; o = sum(len(q) for q in s.v); du = np.gradient(V, axis=1) if b > 2 else np.repeat((V[:, 1:]-V[:, :1]), b, 1); dv = np.gradient(V, axis=0); n = np.cross(dv, du); n /= np.maximum(np.linalg.norm(n, axis=-1, keepdims=True), 1e-9)
        i, j = np.meshgrid(np.arange(a-1), np.arange(b-1), indexing='ij'); A = (i*b+j).ravel(); B = A+1; C = A+b; D = C+1; f = np.concatenate([np.stack([A, C, B], 1), np.stack([B, C, D], 1)]) 
        if not flip: f = f[:, ::-1]; n = -n
        s.v.append(V.reshape(-1, 3)); s.n.append(n.reshape(-1, 3)); s.t.append(UV.reshape(-1, 2)); s.f.append(f+o)
    def out(s, name): return (name, np.concatenate(s.v)/20, np.concatenate(s.f), np.concatenate(s.n), np.concatenate(s.t), 0)
def strip(m, pts, prof, s0, flip=False): # pts: x z y fx fz; prof: (across, up, u)
    x, z, y, fx, fz = pts[:, :5].T; V = np.stack([np.stack([x-fz*o, y+h, z+fx*o], -1) for o, h, _ in prof], 1); t = s0+np.r_[0, np.cumsum(np.hypot(np.diff(x), np.diff(z)))]; UV = np.stack([np.stack([np.full(len(x), U(u)), t/W], -1) for _, _, u in prof], 1); m.grid(V, UV, flip); return t[-1]
M = []; n = 27; s = 0.; rails = 0
step = np.hypot(*np.diff(P[:, :2], axis=0).T).mean()
drop = [P[:, 5:9][:, ::-1], P[:, 9:13]] # left side at 24,32,45,60 ; right side
need = [np.convolve((d[:, 1:3].min(1) < -5.5).astype(float), np.ones(5), 'same') > .5 for d in drop]
boxes = []
for k in range(0, len(P)-1, n-1):
    q = P[k:k+n]; m = Mesh()
    if len(q) < 2: break
    s1 = strip(m, q, [(-15, 0, .05), (-5, .1, 10), (0, .14, 15), (5, .1, 20), (15, 0, 29.95)], s)
    strip(m, q, [(-20, -1.9, 30.1), (-17, -.35, 33), (-14.95, .03, 35.9)], s); strip(m, q, [(14.95, .03, 35.9), (17, -.35, 33), (20, -1.9, 30.1)], s)
    for sd, nd in ((-1, need[0]), (1, need[1])):
        i = 0; w = nd[k:k+n]
        while i < len(w):
            if not w[i]: i += 1; continue
            j = i
            while j+1 < len(w) and w[j+1]: j += 1
            if j > i:
                r = q[i:j+1]; o = 16.6*sd
                for f, e in ((False, 1), (True, -1)): strip(m, r, [(o+.16*e*0, 3.0, 46.1), (o+.22, 2.6, 46.6), (o-.12, 2.2, 47.), (o+.22, 1.8, 47.4), (o, 1.4, 47.9)], s+i*step, f)
                for a in r: # posts
                    X = np.array([a[0]-a[4]*(o+.35*sd), a[2], a[1]+a[3]*(o+.35*sd)]); c = np.array([[-.22, -.22], [.22, -.22], [.22, .22], [-.22, .22], [-.22, -.22]]); R = np.array([[a[3], a[4]], [-a[4], a[3]]]); c = c @ R; V = np.stack([np.stack([X+[p, h, z_] for p, z_ in c]) for h in (-1.5, 3.1)]); m.grid(V, np.stack([np.stack([[U(46.2+.3*b), h/W] for b in range(5)]) for h in (0, 4)]), True)
                for a, b in zip(r[:-1], r[1:]): boxes.append([round((a[0]+b[0])/2-(a[4]+b[4])/2*o, 1), round((a[2]+b[2])/2, 1), round((a[1]+b[1])/2+(a[3]+b[3])/2*o, 1), round(math.atan2(b[0]-a[0], -(b[1]-a[1])), 3)]); rails += 1
            i = j+1
    M.append(m.out('road%02d' % (k//(n-1)+1))); s = s1
# ---- the streets: a strip each, plain squares where they meet, pavements on both sides
SW = 17.5
def cross(a, b): # where street b crosses or meets a, as a position along a
    ax, az, bx, bz = a; cx, cz, dx, dz = b; va = az != bz; vb = cz != dz
    if va == vb: return None
    if va: x, z = ax, cz; ok = min(cx, dx)-1 <= x <= max(cx, dx)+1 and min(az, bz)-1 <= z <= max(az, bz)+1
    else: x, z = cx, az; ok = min(cz, dz)-1 <= z <= max(cz, dz)+1 and min(ax, bx)-1 <= x <= max(ax, bx)+1
    return (x, z) if ok else None
part = [Mesh() for _ in range(4)]; X = {} # an imported mesh may not be longer than 2048 studs
def at_(x): return part[0 if x < -660 else 1 if x < 110 else 2 if x < 880 else 3]
for i, a in enumerate(streets):
    for j, b in enumerate(streets):
        if i != j and cross(a, b): X[cross(a, b)] = 1
X[(-640, -1290)] = X[(900, -1390)] = 2
def ends(a): L = math.hypot(a[2]-a[0], a[3]-a[1]); d = ((a[2]-a[0])/L, (a[3]-a[1])/L); c = sorted((p[0]-a[0])*d[0]+(p[1]-a[1])*d[1] for p in X if abs((p[0]-a[0])*d[1]-(p[1]-a[1])*d[0]) < 1 and -1 <= (p[0]-a[0])*d[0]+(p[1]-a[1])*d[1] <= L+1); return L, d, c
walks = []
for a in streets:
    L, d, c = ends(a); cuts = [0]+c+[L]; seg = []
    e = 0.
    for p in c: # between the crossings
        if p-SW > e+1: seg.append((e, p-SW))
        e = max(e, p+(SW if (a[0]+d[0]*p, a[1]+d[1]*p) not in ((-640, -1290), (900, -1390)) else 30))
    if L-e > 1: seg.append((e, L))
    for u, v in seg:
        m = at_(a[0]+d[0]*(u+v)/2); t = np.linspace(u, v, max(2, int((v-u)/300)+2)); q = np.stack([a[0]+d[0]*t, a[1]+d[1]*t, np.zeros_like(t), np.full_like(t, d[0]), np.full_like(t, d[1])], 1)
        strip(m, q, [(-17.5, .02, 41.9), (-14.9, .02, 38), (-14.9, .02, .05), (0, .1, 15), (14.9, .02, 29.95), (14.9, .02, 38), (17.5, .02, 41.9)][2:5], u); strip(m, q, [(-17.5, .02, 41.9), (-14.9, .02, 38)], u); strip(m, q, [(14.9, .02, 38), (17.5, .02, 41.9)], u)
        for sd in (-1, 1): pr = [(sd*17.5, 0, 45.9), (sd*17.5, .42, 45.8), (sd*18.2, .42, 45.2), (sd*24, .42, 42.1), (sd*24, -.3, 42.05)]; strip(m, q, pr if sd > 0 else pr[::-1], u); walks.append([round(float(v_), 2) for v_ in ((q[0][0]+q[-1][0])/2-d[1]*sd*20.75, (q[0][1]+q[-1][1])/2+d[0]*sd*20.75, abs(d[0])*(v-u)+abs(d[1])*6.5, abs(d[1])*(v-u)+abs(d[0])*6.5)])
        for w_, sg in ((u, 1), (v, -1)): # a stop line and stripes to walk across
            if min(abs(w_-p) for p in c) < SW+1:
                for o in np.arange(-15.4, 15.5, 2.8): b = w_+sg*3; g_ = np.array([[a[0]+d[0]*(b-1.8)-d[1]*(o-.7), .13, a[1]+d[1]*(b-1.8)+d[0]*(o-.7)], [a[0]+d[0]*(b-1.8)-d[1]*(o+.7), .13, a[1]+d[1]*(b-1.8)+d[0]*(o+.7)], [a[0]+d[0]*(b+1.8)-d[1]*(o-.7), .13, a[1]+d[1]*(b+1.8)+d[0]*(o-.7)], [a[0]+d[0]*(b+1.8)-d[1]*(o+.7), .13, a[1]+d[1]*(b+1.8)+d[0]*(o+.7)]]).reshape(2, 2, 3); m.grid(g_, np.array([[[U(1.72), 0], [U(1.88), 0]], [[U(1.72), .1], [U(1.88), .1]]]))
for (x, z), kind in X.items():
    if kind == 2: continue
    m = at_(x); g_ = np.array([[x-SW, .02, z+SW], [x+SW, .02, z+SW], [x-SW, .02, z-SW], [x+SW, .02, z-SW]]).reshape(2, 2, 3); m.grid(g_, np.array([[[U(36.1), 0], [U(41.9), 0]], [[U(36.1), 35/W], [U(41.9), 35/W]]]))
    sides = [(1, 0), (-1, 0), (0, 1), (0, -1)]
    for dx, dz in sides: # a side without a street gets a pavement
        if not any(cross((x, z, x+dx*40, z+dz*40), (x+dx*30+dz*2, z+dz*30+dx*2, x+dx*30-dz*2, z+dz*30-dx*2)) and any(abs((x+dx*30-a[0])*(a[3]-a[1])-(z+dz*30-a[1])*(a[2]-a[0])) < 1 and min(a[0], a[2])-1 <= x+dx*30 <= max(a[0], a[2])+1 and min(a[1], a[3])-1 <= z+dz*30 <= max(a[1], a[3])+1 for a in streets) for _ in [0]):
            q = np.array([[x+dx*0-dz*24, z-dx*24, 0, dz, dx], [x+dz*24, z+dx*24, 0, dz, dx]], float); o = 1 if (-dx*dx*1. if False else 1) else 1
            # the pavement lies on the side (dx,dz) of a way that runs along (dz,dx)
            sd = 1 if (-q[0][4]*dx+q[0][3]*dz) > 0 else -1; pr = [(sd*17.5, 0, 45.9), (sd*17.5, .42, 45.8), (sd*18.2, .42, 45.2), (sd*24, .42, 42.1), (sd*24, -.3, 42.05)]; strip(m, q, pr if sd > 0 else pr[::-1], 0); walks.append([x+dx*20.75, z+dz*20.75, 48 if dz else 6.5, 48 if dx else 6.5])
M += [q.out('streets%d' % (i+1)) for i, q in enumerate(part)]
for i, (h, L) in enumerate(lanes): m = Mesh(); q = np.array(L); strip(m, q, [(-h-3, -1.4, 30.1), (-h, 0, 35.9)], 0); strip(m, q, [(-h, 0, 36.1), (h, 0, 41.9)], 0); strip(m, q, [(h, 0, 35.9), (h+3, -1.4, 30.1)], 0); M.append(m.out('lane%d' % (i+1)))
K3.write('/home/claude/hills/r107_roads.glb', M, {0: im}, q=90); print(len(M), 'pieces', sum(len(q[2]) for q in M), 'triangles, rails', rails, 'walks', len(walks), 'crossings', len(X))
open('/home/claude/hills/rails.lua', 'w').write('return {rails={'+','.join('{%g,%g,%g,%g}' % tuple(b) for b in boxes)+'},walks={'+','.join('{%g,%g,%g,%g}' % tuple(b) for b in walks)+'}}\n')
# ---- pictures: from above and along the road
import json; tri = []; uv = []
for nm, v, f, nn, t, pg in M: tri.append((v*20)[f]); uv.append(t[f])
np.savez('/home/claude/hills/roads.npz', tri=np.concatenate(tri), uv=np.concatenate(uv))
