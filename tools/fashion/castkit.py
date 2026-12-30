"""Hat, captain's cap and a coat over the shoulders for the people of the story (R144). Head = box 1 x 1 x 1, body = the box of UpperTorso, front to -z.
Plain meshes, coloured in the game (module Cast). python3 castkit.py OUT.glb [PREVIEW.png]"""
import sys, math, os, numpy as np
sys.path[:0] = ['/home/claude/ai-startup-sit/tools/fashion', '/home/claude/rooms', '/home/claude/ai-startup-sit/tools', '/home/claude/ai-startup-sit/tools/guns', '/home/claude/ai-startup-sit/tools/cars']
_a, sys.argv = sys.argv, sys.argv[:1]
import build
from wear import grid, outward, tube
sys.argv = _a
pi = math.pi; a = np.linspace(0, 2*pi, 41); c, s = np.cos(a), np.sin(a)
def ring(rx, rz, y, dz=0.): return np.stack([rx*c, np.broadcast_to(np.asarray(y, float), a.shape), rz*s+dz], 1)
# fedora: crown pinched in front and creased on top, band, brim bent down in front and up behind
def crown(t): # t 0..1 from the band to the top
    pin = 1-.17*t**1.3*np.exp(-((np.abs(a-pi*1.5)-.62)/.42)**2); rx, rz = .545-.10*t**2, .60-.10*t**2; return np.stack([rx*pin*c, np.full(41, .20+.40*t), rz*pin*s], 1)
rows = [crown(t) for t in np.linspace(0, 1, 7)]; top = rows[-1]; edge = [top]
for k, dy in ((.88, .035), (.62, .02), (.32, -.055), (0, -.075)): q = top*[k, 1, k]; q[:, 1] = .60+dy-.03*(k > 0)*np.cos(a-pi*1.5); edge.append(q)
hat = outward(grid(rows+edge[1:]), [0, .3, 0]); band = outward(grid([ring(.553, .608, .20), ring(.553, .608, .20)*[1, 0, 1]+[0, .30, 0], ring(.545, .600, .30)]), [0, .25, 0]); bow = outward(grid([np.stack([np.full(9, .56+.02*abs(v)), .25+.045*np.cos(np.linspace(0, 2*pi, 9)), v*.10+.03*np.sin(np.linspace(0, 2*pi, 9))], 1) for v in np.linspace(-1, 1, 5)]), [.5, .25, 0])
def brim(k, dy): R = np.array([1., 1.])*k; y = .20+dy+(.045*s*np.abs(s)-.02+.05*np.abs(c)**3)*max(0, (k-1)/.55); return np.stack([.545*(1+(k-1)*.86)*c, y, .60*k*s], 1)
B = [brim(k, 0) for k in (1, 1.15, 1.3, 1.45, 1.55)]; up = grid(B); n = np.cross(up[:, 1]-up[:, 0], up[:, 2]-up[:, 0]); up[n[:, 1] < 0] = up[n[:, 1] < 0][:, ::-1]; lo = up[:, ::-1]-[0, .022, 0]; hat = np.concatenate([hat, up, lo, tube(B[-1]-[0, .011, 0], .013, 5)])
# captain's cap: a soft white top over a dark band, black shiny visor, golden cord and badge
cw = [ring(.555, .60, .27), ring(.60, .65, .34)+np.stack([0*a, .03*-s, 0*a], 1), ring(.70, .75, .46)+np.stack([0*a, .07*-s, 0*a], 1), ring(.68, .73, .52)+np.stack([0*a, .08*-s, 0*a], 1), ring(.40, .44, .55)+np.stack([0*a, .05*-s, 0*a], 1), ring(0, 0, .55)]
capw = outward(grid(cw), [0, .4, 0]); capb = outward(grid([ring(.558, .604, .14), ring(.558, .604, .275)]), [0, .2, 0]); u = np.linspace(-1, 1, 21); W = []
for t in np.linspace(0, 1, 6): x = u*(.52-.04*t); z = -.60*np.sqrt(np.clip(1-(x/.565)**2, 0, 1))-.27*t*np.sqrt(np.clip(1-(u*.98)**4, 0, 1)); W.append(np.stack([x, .165-.13*t-.05*u**2*t, z], 1))
vis = grid(np.array(W)); n = np.cross(vis[:, 1]-vis[:, 0], vis[:, 2]-vis[:, 0]); vis[n[:, 1] < 0] = vis[n[:, 1] < 0][:, ::-1]; vis = np.concatenate([vis, vis[:, ::-1]-[0, .02, 0], tube(np.array(W)[-1]-[0, .01, 0], .012, 5)])
cord = tube(np.stack([.565*np.cos(np.linspace(pi*1.06, pi*1.94, 21)), np.full(21, .175), .612*np.sin(np.linspace(pi*1.06, pi*1.94, 21))], 1), .019, 6); badge = np.concatenate([outward(grid([np.stack([r*np.cos(a[::4]), .335+r*np.sin(a[::4]), np.full(11, -.66-.03*(1-r/.07)-.02*0)], 1) for r in (.07, .05, .02, 0)]), [0, .335, 0]), tube(np.stack([.12*np.cos(np.linspace(pi*.9, pi*2.1, 13)), .345+.10*np.sin(np.linspace(pi*.9, pi*2.1, 13)), np.full(13, -.655)], 1), .017, 5)])
# a long coat thrown over the shoulders: open in front, hanging to the knees; the arms stay inside it
def sec(y, wx, wz, op, fold, dz=0.): # one section, from the left front edge round the back to the right front edge
    q = np.linspace(-op, op, 61); f = 1+fold*(np.sin(q*9)+.5*np.sin(q*17+1))*(.35+.65*np.cos(q/2)**2); return np.stack([wx*np.sin(q)*f, np.full(61, y)+0*q, wz*np.cos(q)*f+dz], 1)
q0 = np.linspace(-1, 1, 61); Y = [(.60, .27, .42, 2.45, 0), (.575, .42, .47, 2.40, 0), (.55, .74, .58, 2.36, 0), (.49, 1.0, .64, 2.36, 0), (.38, 1.12, .68, 2.38, .003), (.12, 1.16, .71, 2.40, .008), (-.2, 1.17, .73, 2.42, .014), (-.5, 1.15, .74, 2.44, .022), (-.8, 1.16, .79, 2.46, .032), (-1.1, 1.17, .85, 2.48, .042), (-1.36, 1.19, .89, 2.48, .05)]
C_ = np.array([sec(*y) for y in Y]); out = grid(C_); cen = np.array([0, 0, .05]); m = out.mean(1); n = np.cross(out[:, 1]-out[:, 0], out[:, 2]-out[:, 0]); d = (m-[0, 0, 0])*[1, .35, 1.6]; k = (n*d).sum(1) < 0; out[k] = out[k][:, ::-1]; lin = (out*[.985, 1, .985]-[0, .012, 0])[:, ::-1]
hem = [tube(C_[:, i], .012, 5) for i in (0, -1)]+[tube(C_[-1], .012, 5)]
def lapel(sx): # wide lapels turned out along the open edge
    E = C_[:7, 0 if sx < 0 else -1]; w = np.array([.10, .20, .30, .34, .30, .18, .04]); G = np.stack([np.stack([E[i]+[sx*w[i]*v, .02*v, -.035-.03*math.sin(v*pi)] for v in np.linspace(0, 1, 5)]) for i in range(7)]); T = grid(G); n = np.cross(T[:, 1]-T[:, 0], T[:, 2]-T[:, 0]); T[n[:, 2] > 0] = T[n[:, 2] > 0][:, ::-1]; return T
def fur(P, r, n=9, seed=1): # a thick soft roll
    g = np.random.default_rng(seed); P = np.asarray(P, float); L = len(P); t = np.gradient(P, axis=0); t /= np.linalg.norm(t, axis=1)[:, None]; u_ = np.cross(t, [.03, 1, .02]); u_ /= np.linalg.norm(u_, axis=1)[:, None]; v = np.cross(t, u_); an = np.linspace(0, 2*pi, n+1); rr = np.asarray(r)[:, None]*(1+.16*g.standard_normal((L, n+1))); rr[:, -1] = rr[:, 0]; G = np.stack([P[i]+rr[i][:, None]*(u_[i]*np.cos(an)[:, None]+v[i]*np.sin(an)[:, None]) for i in range(L)]); T = grid(G); mm = T.mean(1); i = np.argmin(((mm[:, None]-P[None])**2).sum(-1), 1); nn = np.cross(T[:, 1]-T[:, 0], T[:, 2]-T[:, 0]); k = ((mm-P[i])*nn).sum(1) < 0; T[k] = T[k][:, ::-1]; return T
q = np.linspace(-1, 1, 41); f_ = np.clip((np.abs(q)-.45)/.55, 0, 1); path = np.stack([np.sin(q*2.2)*(.40+.10*f_), .60-.62*f_**1.4, np.cos(q*2.2)*.46-.02-.44*f_], 1); furs = fur(path, .115-.03*f_)
M = [('H_ffffff', hat), ('J_ffffff', np.concatenate([band, bow])), ('Q_ffffff', capw), ('R_ffffff', capb), ('Z_ffffff', vis), ('E_ffffff', np.concatenate([cord, badge])), ('G_ffffff', np.concatenate([out, lapel(-1), lapel(1)]+hem)), ('U_ffffff', lin), ('Y_ffffff', furs)]
print([(n, len(t)) for n, t in M])
def shot(T, C, yaw, pitch=-.06, W=520, H=760, sc=88., cy=-.6): # a quick picture with depth and one lamp
    im = np.ones((H, W, 3), np.float32)*np.array([196, 200, 206]); z = np.full((H, W), 1e9); cy_, sy = math.cos(yaw), math.sin(yaw); R = np.array([[cy_, 0, sy], [0, 1, 0], [-sy, 0, cy_]]); R = np.array([[1, 0, 0], [0, math.cos(pitch), -math.sin(pitch)], [0, math.sin(pitch), math.cos(pitch)]]) @ R; P = T @ R.T; L = np.array([-.45, .6, -.66])
    nn = np.cross(P[:, 1]-P[:, 0], P[:, 2]-P[:, 0]); nn /= np.linalg.norm(nn, axis=1)[:, None]+1e-9
    for t, n_, col in zip(P, nn, C):
        if n_[2] > 0: continue
        x, y = W/2+t[:, 0]*-sc*-1, H/2-(t[:, 1]-cy)*sc; x0, x1, y0, y1 = int(max(0, x.min())), int(min(W-1, x.max()+1)), int(max(0, y.min())), int(min(H-1, y.max()+1))
        if x1 < x0 or y1 < y0: continue
        X, Y_ = np.meshgrid(np.arange(x0, x1+1), np.arange(y0, y1+1)); D = (x[1]-x[0])*(y[2]-y[0])-(x[2]-x[0])*(y[1]-y[0])
        if abs(D) < 1e-6: continue
        b = ((X-x[0])*(y[2]-y[0])-(x[2]-x[0])*(Y_-y[0]))/D; g = ((x[1]-x[0])*(Y_-y[0])-(X-x[0])*(y[1]-y[0]))/D; i = (b >= -.01) & (g >= -.01) & (b+g <= 1.01); Z = t[0, 2]+b*(t[1, 2]-t[0, 2])+g*(t[2, 2]-t[0, 2]); i &= Z < z[y0:y1+1, x0:x1+1]; z[y0:y1+1, x0:x1+1][i] = Z[i]; im[y0:y1+1, x0:x1+1][i] = np.clip(col*(.42+.68*max(0, n_ @ L)), 0, 255)
    return im
def box(cx, cy, cz, w, h, d): v = np.array([[x, y, z] for x in (-1, 1) for y in (-1, 1) for z in (-1, 1)])*[w/2, h/2, d/2]+[cx, cy, cz]; F = [(0, 1, 3, 2), (4, 6, 7, 5), (0, 4, 5, 1), (2, 3, 7, 6), (0, 2, 6, 4), (1, 5, 7, 3)]; T = np.array([[v[f[i]] for i in t] for f in F for t in ((0, 1, 2), (0, 2, 3))]); return outward(T, np.array([cx, cy, cz]))
if __name__ == '__main__':
    build.write(sys.argv[1], M+[build.ref()], 50)
    if len(sys.argv) > 2:
        import cv2; hx = lambda h: np.array([int(h[i:i+2], 16) for i in (0, 2, 4)], float); D = dict(M=None); D = {n[0]: t for n, t in M}
        body = [(box(0, .30, 0, 1.8, 2.1, 1.1), '1b2642'), (box(0, -.7, 0, 1.6, .6, 1.05), '1b2642')]+[(box(m*1.22, .45, 0, .85, 1.5, .85), '1b2642') for m in (-1, 1)]+[(box(m*1.36, -.6, -.1, .72, 1.3, .8), '1b2642') for m in (-1, 1)]+[(box(m*.42, -2.1, 0, .78, 2.4, .85), '15161a') for m in (-1, 1)]
        hd = lambda T: T*[.95, 1.35, 1.]+[0, 1.9, -.12]; tr = lambda T: T*[1.8, 2.1, 1.1]+[0, .30, 0]; v = []
        for wear in ((('H', '24262c', hd), ('J', '7a1626', hd), ('G', '15161b', tr), ('U', '7a1626', tr)), (('Q', 'f1efe8', hd), ('R', '16181f', hd), ('Z', '0c0d10', hd), ('E', 'd8b25a', hd), ('G', 'e9e4d6', tr), ('U', 'b08a3c', tr), ('Y', 'f4f1ea', tr))):
            A = body+[(hd(box(0, 0, 0, 1, 1, 1)*[.92, 1, .92]), 'd6aa88')]+[(f(D[k]), h) for k, h, f in wear]; T = np.concatenate([t for t, _ in A]); C = np.concatenate([np.repeat(hx(h)[None], len(t), 0) for t, h in A]); v += [shot(T, C, y) for y in (.0, .6, pi, )]
        cv2.imwrite(sys.argv[2], np.vstack([np.hstack(v[:3]), np.hstack(v[3:])]).astype(np.uint8)[..., ::-1])
