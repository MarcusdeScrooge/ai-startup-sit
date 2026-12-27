"""Cap, beanie-free: a cap and two pairs of glasses for the head of an avatar (head = box of 1 x 1 x 1, face to -z). Plain meshes, coloured in the game."""
import sys, math, numpy as np
sys.path[:0] = ['/home/claude/rooms', '/home/claude/ai-startup-sit/tools', '/home/claude/ai-startup-sit/tools/guns', '/home/claude/ai-startup-sit/tools/cars']
import build
pi = math.pi
def grid(P, flip=False): P = np.asarray(P, float); a, b, c, d = P[:-1, :-1], P[1:, :-1], P[1:, 1:], P[:-1, 1:]; T = np.concatenate([np.stack([a, b, c], 2).reshape(-1, 3, 3), np.stack([a, c, d], 2).reshape(-1, 3, 3)]); return T[:, ::-1] if flip else T
def outward(T, c): n = np.cross(T[:, 1]-T[:, 0], T[:, 2]-T[:, 0]); s = ((T.mean(1)-c)*n).sum(1) < 0; T = T.copy(); T[s] = T[s][:, ::-1]; return T
def tube(P, r, n=6):
    P = np.asarray(P, float); t = np.gradient(P, axis=0); t /= np.linalg.norm(t, axis=1)[:, None]; u = np.cross(t, [0, 1, .001]); u /= np.linalg.norm(u, axis=1)[:, None]; v = np.cross(t, u); a = np.linspace(0, 2*pi, n+1); r = np.broadcast_to(np.asarray(r, float), (len(P),)); G = np.stack([P+r[:, None]*(u*math.cos(q)+v*math.sin(q)) for q in a]); T = grid(G); c = np.repeat(P, 1, 0)
    m = T.mean(1); i = np.argmin(((m[:, None]-P[None])**2).sum(-1), 1); n_ = np.cross(T[:, 1]-T[:, 0], T[:, 2]-T[:, 0]); s = ((m-P[i])*n_).sum(1) < 0; T[s] = T[s][:, ::-1]; return T
# cap: crown of six panels, band, button, bent visor, stitch rows
a = np.linspace(0, 2*pi, 49); e = np.linspace(0, 1, 9); rows = []
for t in e: h = .155+.44*math.sin(t*pi/2)**.92; R = math.cos(t*pi/2)**.62 if t < 1 else 0; seam = 1-.018*np.abs(np.cos(a*3))**24; rows.append(np.stack([.548*R*seam*np.cos(a), h+.05*R*0+.03*(1-t)*np.cos(a-pi/2)*0, .572*R*seam*np.sin(a)-.004], 1))
crown = outward(grid(rows), [0, .2, 0]); inner = grid([rows[0]*[.985, 1, .985], rows[0]*[.985, 1, .985]*0+[0, .30, 0]]); inner = outward(inner, [0, 9, 0]); band = tube(np.stack([.549*np.cos(a), np.full(49, .165), .573*np.sin(a)-.004], 1), .012, 5); button = outward(grid([np.stack([.05*math.cos(q)*np.cos(a[::4]), .592+.03*math.sin(q)+0*a[::4], .05*math.cos(q)*np.sin(a[::4])], 1) for q in np.linspace(0, pi/2, 4)]), [0, .55, 0])
u = np.linspace(-1, 1, 21); W = []
for t in np.linspace(0, 1, 7): x = u*(.50-.05*t); z = -.568*np.sqrt(np.clip(1-(x/.548)**2, 0, 1))-.40*t*np.sqrt(np.clip(1-(u*.97)**4, 0, 1)); y = .162-.05*t-.07*(u**2)*min(1, t*1.4); W.append(np.stack([x, y, z], 1))
W = np.array(W); top = grid(W); n = np.cross(top[:, 1]-top[:, 0], top[:, 2]-top[:, 0]); top[n[:, 1] < 0] = top[n[:, 1] < 0][:, ::-1]; low = grid(W-[0, .022, 0]); n = np.cross(low[:, 1]-low[:, 0], low[:, 2]-low[:, 0]); low[n[:, 1] > 0] = low[n[:, 1] > 0][:, ::-1]; rim = tube(W[-1]-[0, .011, 0], .0125, 5)
# glasses: rounded square lenses, bent temples
def lens(cx, w, h, z, p=3.2, n=33): q = np.linspace(0, 2*pi, n); return np.stack([cx+w*np.sign(np.cos(q))*np.abs(np.cos(q))**(2/p), .045+h*np.sign(np.sin(q))*np.abs(np.sin(q))**(2/p), z+.05*((cx+w*np.cos(q))/.45)**2], 1)
fr, gl = [], []
for s in (-1, 1):
    L = lens(s*.215, .165, .125, -.565); fr.append(tube(np.concatenate([L, L[1:2]]), .017, 6)); c = L.mean(0)-[0, 0, .004]; f = np.stack([np.repeat(c[None], len(L)-1, 0), L[:-1], L[1:]], 1); k = np.cross(f[:, 1]-f[:, 0], f[:, 2]-f[:, 0]); f[k[:, 2] > 0] = f[k[:, 2] > 0][:, ::-1]; gl.append(f); gl.append(f[:, ::-1]+[0, 0, .012])
    fr.append(tube([[s*.37, .085, -.535], [s*.50, .09, -.50], [s*.535, .085, -.38], [s*.535, .075, -.10], [s*.53, .02, .06], [s*.525, -.06, .12]], .016, 5))
fr.append(tube([[-.06, .075, -.565], [-.03, .10, -.572], [.03, .10, -.572], [.06, .075, -.565]], .014, 5))
sys.path.insert(0, '/home/claude/ai-startup-sit/tools/fashion')
from room import glyphs, earcut
import clothes
def solid(o, hs, d): # an outline with thickness; front face looks to -z
    T = np.asarray(earcut([tuple(p) for p in o], [[tuple(p) for p in h] for h in hs]), float); T = T.reshape(-1, 3, 2); F = np.concatenate([T, np.zeros((len(T), 3, 1))], 2); n = np.cross(F[:, 1]-F[:, 0], F[:, 2]-F[:, 0])[:, 2]; F[n > 0] = F[n > 0][:, ::-1]; R = [F]; B_ = F[:, ::-1].copy(); B_[..., 2] = d; R.append(B_)
    for L in [o]+hs:
        L = np.asarray(L, float); a, b = L, np.roll(L, -1, 0); z = np.zeros((len(L), 1)); q = np.stack([np.c_[a, z], np.c_[b, z], np.c_[b, z+d], np.c_[a, z+d]], 1); t = np.concatenate([q[:, [0, 1, 2]], q[:, [0, 2, 3]]]); area = .5*np.sum(a[:, 0]*b[:, 1]-b[:, 0]*a[:, 1]); nn = np.cross(t[:, 1]-t[:, 0], t[:, 2]-t[:, 0]); m = t.mean(1); e = np.concatenate([np.c_[(b-a)[:, 1], -(b-a)[:, 0]]]*2)*(1 if area > 0 else -1)*(1 if L is o or len(hs) == 0 or np.array_equal(L, o) else -1); s = (nn[:, :2]*e).sum(1) < 0; t[s] = t[s][:, ::-1]; R.append(t)
    return np.concatenate(R)
def on(T, cx, cy, cz, tilt, k=1.): c, s = math.cos(tilt), math.sin(tilt); T = T*k; return np.stack([T[..., 0]+cx, T[..., 1]*c-T[..., 2]*s+cy, T[..., 1]*s+T[..., 2]*c+cz], -1)
gl_, gw = glyphs('P', 'Gelasio:bold', .17, 0.); P_ = np.concatenate([solid(-np.asarray(o)[:, :]*[1, -1]+[gw/2, 0], [-np.asarray(h)*[1, -1]+[gw/2, 0] for h in hs], .016) for o, hs in gl_]); lab = on(P_, 0, .285, -.572, .24)
X_ = solid(clothes.lcross(1.2)*[1, -1], [], .10); xcap = on(X_, 0, .37, -.558, .24, .088)
# the chain round the neck of the body: body = box of 1 x 1 x 1 (UpperTorso), front to -z
t = np.linspace(0, 2*pi, 121)[:-1]; c_ = (1+np.cos(t))/2; path = np.stack([.185*np.sin(t)*(1-.18*c_**3), .515-.40*c_**2.2, .10-.635*np.clip(c_*2.1, 0, 1)**.8], 1); path = np.concatenate([path, path[:1]]); chain = tube(path, .0085*(1+.75*np.cos(np.arange(121)*pi*.5)), 5); pend = on(X_, 0, .045, -.556, 0, .115)
M = [('N_ffffff', chain), ('K_ffffff', pend), ('X_ffffff', xcap), ('C_ffffff', np.concatenate([crown, button])), ('V_ffffff', np.concatenate([top, low, rim, band, inner])), ('B_ffffff', lab), ('F_ffffff', np.concatenate(fr)), ('L_ffffff', np.concatenate(gl))]
print([(n, len(t)) for n, t in M])
if __name__ == '__main__': build.write(sys.argv[1], M+[build.ref()], 50)
