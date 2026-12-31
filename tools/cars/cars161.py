"""R161: four dear cars. python3 cars161.py [roadster nevara rivolto uno] -> clean/<name>.glb for build4.
roadster: "Lowpoly Car Tesla Roadster Lookalike" (demuriagt, CC BY), its flat faces are rounded here, mirrors, tail lamps and rims are ours.
nevara: "Rimac Nevera" (3dblender_1, CC BY); rivolto: "Free Lamborghini Revuelto" (ALIEEEN, CC BY); uno: "McLAREN W1" (huzaifainnovator, CC BY). Signs, words and plates of the makers go."""
import sys, os; sys.path[:0] = [os.path.dirname(os.path.abspath(__file__)), '/home/claude/tools']
import numpy as np, prep6, prep88, gltf, cmesh, normals
SRC = '/home/claude/work/cars161/raw/r161_%s.glb'; lin = lambda h: np.array(prep6.lin(h)); geo, lots = prep88.geo, prep88.lots
LMP, CHR, BLK, RED = prep88.LMP, prep88.CHR, prep88.BLK, prep88.RED
def rounded(T, C, ang=42, k=.72):
    """every triangle in four, the new points lifted onto the curve the corner normals describe (Phong tessellation); one lift per edge, so nothing opens"""
    V, F = cmesh.weld(T); N = normals.crease(T.reshape(-1, 3), np.arange(len(T)*3).reshape(-1, 3), ang).reshape(-1, 3, 3)
    e = np.sort(np.stack([F, np.roll(F, -1, 1)], 2).reshape(-1, 2), 1); u, ix = np.unique(e, axis=0, return_inverse=True); ix = ix.reshape(-1)
    a, b = T.reshape(-1, 3), np.roll(T, -1, 1).reshape(-1, 3); na, nb = N.reshape(-1, 3), np.roll(N, -1, 1).reshape(-1, 3); m = (a+b)/2
    d = -((((m-a)*na).sum(1))[:, None]*na+(((m-b)*nb).sum(1))[:, None]*nb)/2*k; L = np.linalg.norm(a-b, axis=1); ln = np.linalg.norm(d, axis=1); d *= np.minimum(1, .16*L/(ln+1e-9))[:, None]
    s = np.zeros((len(u), 3)); n = np.zeros(len(u)); np.add.at(s, ix, d); np.add.at(n, ix, 1); M = (m+(s/n[:, None])[ix]).reshape(-1, 3, 3); p, q, r = T[:, 0], T[:, 1], T[:, 2]; x, y, z = M[:, 0], M[:, 1], M[:, 2]
    return np.concatenate([np.stack(t, 1) for t in ((p, x, z), (x, q, y), (z, y, r), (x, y, z))]), np.tile(C, 4)
def drum(x0, x1, r, y, z, n=48):
    a = np.linspace(0, 2*np.pi, n, endpoint=False); g = lambda x: np.c_[np.full(n, x), y+r*np.sin(a), z+r*np.cos(a)]; V = np.r_[g(x0), g(x1), [[x0, y, z], [x1, y, z]]]; F = []
    for i in range(n): j = (i+1) % n; F += [(i, j, n+j), (i, n+j, n+i), (2*n, j, i), (2*n+1, n+i, n+j)]
    return V, np.array(F)
def egg(c, h, p=2.6, nu=20, nv=14):
    u = np.linspace(0, 2*np.pi, nu, endpoint=False); w = np.linspace(-np.pi/2, np.pi/2, nv); s = lambda t: np.sign(t)*np.abs(t)**(2/p); V = np.array([[s(np.cos(b)*np.cos(a)), s(np.cos(b)*np.sin(a)), s(np.sin(b))] for b in w for a in u])*h+c; F = []
    for i in range(nv-1):
        for j in range(nu): k = (j+1) % nu; F += [(i*nu+j, i*nu+k, (i+1)*nu+k), (i*nu+j, (i+1)*nu+k, (i+1)*nu+j)]
    return V, np.array(F)
def roadster(): # nose along +z
    J, B, P = gltf.prims(SRC % 'volt3'); p = [q for q in P if len(q['f']) == 3174][0]; c = (prep88.texcol(J, B, p)*255); T = p['v'][p['f']].astype(float); mid = np.array([-21.485, 0, 14.95]); T = T-mid; S = 4.62/9.67; T *= S; at = lambda x, y, z: np.array([x-mid[0], y, z-mid[2]])*S
    C = np.where(c[:, 0] > 150, np.where(c[:, 2] > 200, 'L', 'P'), np.where(c[:, 2] > 150, 'G', 'K')); C = C.astype('<U2'); K = np.where(C == 'K')[0]
    l, t = prep6.comps(T[K].reshape(-1, 3), np.arange(len(K)*3).reshape(-1, 3)); lo, hi = prep6.boxes(l, t); m = ((lo+hi)/2)[l]
    C[K[(m[:, 2] < at(0, 0, 10.8)[2]) & (np.abs(m[:, 0]) > .5) & (m[:, 1] > .9)]] = 'R'                             # the lamps at the back
    w = np.where(C == 'L')[0]; q = T[w].mean(1); C[w[np.abs(q[:, 0]) < .3]] = np.where(q[np.abs(q[:, 0]) < .3][:, 2] > 0, 'P', 'K')   # places of the plates
    F_ = np.where((np.abs(m[:, 0]) < .3) & ((hi-lo)[l][:, 0] < .6) & (np.abs(m[:, 2]) > 2.2))[0]; C[K[F_]] = np.where(m[F_][:, 2] > 0, 'Z', 'K'); w = np.where(C == 'Z')[0]; q = T[w]; fr = (q.reshape(-1, 3).min(0), q.reshape(-1, 3).max(0)) # the frame of the front plate goes
    pl = np.where((C == 'P') & (T.min(1) > fr[0]-.004).all(1) & (T.max(1) < fr[1]+.004).all(1))[0]; print('  plate', len(w), len(pl)); C[pl] = 'Z'; T, C = T[C != 'Z'], C[C != 'Z']
    r = T[C == 'R']; n_ = np.cross(r[:, 1]-r[:, 0], r[:, 2]-r[:, 0]); n_ /= np.linalg.norm(n_, axis=1, keepdims=True); inner = []
    for g in (-1, 1): z = r[np.sign(r[:, :, 0].mean(1)) == g]; o = (z.reshape(-1, 3).min(0)+z.reshape(-1, 3).max(0))/2; nn = n_[np.sign(r[:, :, 0].mean(1)) == g].mean(0); nn /= np.linalg.norm(nn); inner.append((z-o)*[.88, .70, .88]+o+np.array([0, .004, -.012]))
    C[C == 'R'] = 'K'; T = np.concatenate([T]+inner); C = np.r_[C, np.full(sum(map(len, inner)), 'R')].astype('<U2')
    X, D = T, C
    for _ in range(2): X, D = rounded(X, D)
    out = []; N = normals.crease(X.reshape(-1, 3), np.arange(len(X)*3).reshape(-1, 3), 40).reshape(-1, 3, 3)
    for k, hx in (('P', '8a8d92'), ('G', '1a2026'), ('K', '15161a'), ('L', LMP), ('R', RED)):
        t = X[D == k]; out.append((k, lin(hx), t.reshape(-1, 3), np.arange(len(t)*3).reshape(-1, 3), N[D == k].reshape(-1, 3), 'body_'+k))
    W = [q for q in P if len(q['f']) == 5596]
    for q in W:
        v = (q['v'][q['f']].reshape(-1, 3)-mid)*S; a, b = v.min(0), v.max(0); o = (a+b)/2; r = (b[1]-a[1])/2; V, F = drum(a[0], b[0], r, o[1], o[2]); out.append(('T', lin('15161a'), V, F, None, 'tyre')); s = np.sign(o[0]); V, F = drum(o[0]-.10, o[0]+.10, r*.7, o[1], o[2], 28); out.append(('M', lin('2b2d31'), V, F, None, 'rim'))
    for s in (-1, 1): # mirrors: a shell on a thin arm, glass to the back
        V, F = egg(np.array([s*.985, 1.035, .60]), np.array([.105, .062, .075])); V[:, 2] -= np.abs(V[:, 0]-s*.985)*.1; out.append(('P', lin('8a8d92'), V, F, None, 'mirror')); V, F = egg(np.array([s*.985, 1.035, .528]), np.array([.088, .047, .012])); out.append(('C', lin(CHR), V, F, None, 'mirrorglass'))
        V, F = egg(np.array([s*.875, .985, .605]), np.array([.085, .016, .035])); V[:, 1] += (np.abs(V[:, 0])-.875)*.30; out.append(('K', lin(BLK), V, F, None, 'mirrorarm'))
    return out
@geo
def nevlogo(v, f): lo, hi, m = lots(v, f); return np.full(len(f), 'Z')
@geo
def silver(v, f): # rev: small screws of the logo
    return np.full(len(f), 'K')
@geo
def spheres(v, f): return np.full(len(f), 'K')
@geo
def uno_top(v, f): m = v[f].mean(1); return np.where((m[:, 1] > 6.) & (m[:, 2] > 17.8), 'R', 'Z')
@geo
def uno_paint(v, f): return np.full(len(f), 'P')
prep88.CAR['nevara'] = dict(src=SRC % 'nev', sheet=[('K', [(-.97, .72, 1.32), (-.07, .72, 1.32), (-.07, .66, 2.20), (-.97, .66, 2.20)])], rules=[(r'\|(image_5|nevera)$|Material\.0(18|15|02)$', None), (r'\|tyre$', 'T'), (r'^Wheel\.(Bk|Ft).*Material\.017', 'M', 'b08a4e'), (r'BrakeDisk_Mat1', 'M', '8d9196'), (r'BrakeDisk_Mat', 'M', 'd8c21c'), (r'WheelBrake.*bumper', 'M', '2a2c30'),
    (r'Circle\.002.*bumper', 'K', '15161a'), (r'Cube\.004.*Material\.011', 'K', '101114'), (r'Cube\.0(01)_.*Material\.003', 'P'), (r'\|glass$', 'G'), (r'Material\.012$', 'K', '101114'), (r'Material\.004$', 'V'), (r'Material\.001$', 'R'), (r'Material\.005$', 'K', '17181b'),
    (r'Cube\.009.*Material\.009', 'J'), (r'Cube\.009.*Material\.006', 'L', LMP), (r'headlamp|smallhedlamp', 'L', LMP), (r'Cube\.010.*Material$', 'K', '1c1d20'), (r'Material\.00(7|8)$', 'K', '1c1d20'), (r'Material\.013$', 'K', '15161a'), (r'Material\.0(16|21)$', 'K', '101114'), (r'Material\.003$', 'P'), (r'bumper', 'K', '15161a'), (r'', 'K', '15161a')])
prep88.CAR['rivolto'] = dict(src=SRC % 'rev', rules=[(r'\|(Logo|Start_button_lol|Cluster|Steering_wheel|Metal)$|^(Interior|Seat|Pedal|Speedometer|Steering)', None), (r'\|Tire$', 'T'), (r'\|Caliper$', 'M', 'e8a21c'), (r'\|Brake_rotor$', 'M', '55585e'), (r'^Wheel_.*\|material$', 'M', '26282c'), (r'\|Windows$', 'G'),
    (r'\|Body$', 'P'), (r'\|mirror$', 'C', CHR), (r'^Exhaust_1\|Exhaust', 'C', '9ea3a9'), (r'^Engine', 'K', '6c7076'), (r'\|Light$|Headlight_light|Headlight_ligh_second', 'L', LMP), (r'\|Headlight$', 'K', '2b2d31'), (r'Headlight_glass', 'J'), (r'Tail_light$|Tail_light_brake|Taillight_rear', 'R', RED), (r'Taillight_glass', None),
    (r'Turning_light_glass|Turning_light_inside', None), (r'Turning_light', 'A'), (r'Sphere$', 'K', '1c1d20'), (r'Interior_black|Interior_Black', 'I', '1a1b1d'), (r'Carbon', 'K', '17181b'), (r'', 'K', '101114')])
prep88.CAR['uno'] = dict(src=SRC % 'w1', flip=True, rules=[(r'^(f_logo|w1_wiper|Steering|seats|interior|underside_Material)|Material_(1041|1065|1180|1016|1028|1559|1625|1675|937)$|Material\.01[78]$', None), (r'^tire', 'T'), (r'^brake_disc.*Acrylic', None), (r'^brake_disc', 'M', '8d9196'), (r'^brake_', 'M', 'c8661c'), (r'^rim', 'M', '1c1d20'),
    (r'Glass_Mirror', 'C', CHR), (r'Glass_Smoked', 'G'), (r'Material\.012$', 'P'), (r'Material_1015', 'R', RED), (r'Material_631', 'L', LMP), (r'Material_425', 'J'), (r'Material\.019$', 'K', '17181b'), (r'Material_699', 'K', '2b2d31'), (r'Material_770', 'C', '9ea3a9'), (r'underside', 'U', '0c0d0f'), (r'^side', 'K', '15161a'), (r'', 'K', '15161a')])
def clean(name):
    G = []; keep = prep6.write; prep88.prep6.write = lambda path, out, node='car': G.append(out)
    try: prep88.run(name)
    finally: prep88.prep6.write = keep
    out = G.pop(); T = np.concatenate([o[2][o[3]].reshape(-1, 3) for o in out if o[0] == 'T']); mid = np.array([(T[:, 0].min()+T[:, 0].max())/2, T[:, 1].min(), (T[:, 2].min()+T[:, 2].max())/2]); return [(c, h, np.array(v, float)-mid, f, n, k) for c, h, v, f, n, k in out]
if __name__ == '__main__':
    for n in sys.argv[1:] or ('roadster', 'nevara', 'rivolto', 'uno'):
        out = roadster() if n == 'roadster' else clean(n); prep6.write(prep88.OUT % n, out); V = np.concatenate([o[2] for o in out]); c = {}
        for o in out: c[o[0]] = c.get(o[0], 0)+len(o[3])
        print(n, V.min(0).round(2), V.max(0).round(2), sum(c.values()), c)
