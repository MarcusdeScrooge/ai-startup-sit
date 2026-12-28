"""VILLA AZUR and SOLITUDE get real doors and more rooms (R112): the finished models of azur.py and isle.py are cut open where the door stands, the painted door goes,
walls for a bath, a bedroom and a room for the machines are added. python3 doors.py azur|isle [in|out] [--quick]  -> room_azur2, house_azur2, room_isle2, house_isle2"""
import sys as _s; DARGS_ = _s.argv[1:]; _s.argv = [_s.argv[0], '-']; import azur as Z, isle as I
from suburb import *
import plan; from houses import flat_tone; quick = '--quick' in DARGS_
def cut3(lo, hi, h): # the pieces of a box that are left when the box h (x0, x1, y0, y1, z0, z1) is taken away
    lo, hi = np.array(lo, float), np.array(hi, float); a, b = np.array(h[::2], float), np.array(h[1::2], float)
    if (hi <= a+1e-6).any() or (lo >= b-1e-6).any(): return None
    out = []
    for k in (0, 1, 2): # the sides, above and below, before and behind
        if lo[k] < a[k]-1e-6: q = hi.copy(); q[k] = a[k]; out.append((lo.copy(), q)); lo[k] = a[k]
        if hi[k] > b[k]+1e-6: q = lo.copy(); q[k] = b[k]; out.append((q, hi.copy())); hi[k] = b[k]
    return out
def openup(r, h, clear): # h: the way through; clear: whatever lies wholly inside goes
    P, n, m = [], 0, 0
    for p in r.P:
        q = p.get('P')
        if q is None or not hasattr(q, 'shape'): P.append(p); continue
        lo, hi = q.reshape(-1, 3).min(0), q.reshape(-1, 3).max(0)
        if (lo > np.array(clear[::2])).all() and (hi < np.array(clear[1::2])).all(): m += 1; continue
        d = hi-lo; flat = q.shape[:2] == (2, 2) and d.min() < 1e-5
        pcs = cut3(lo-1e-7, hi+1e-7, h) if flat else None
        if pcs is None: P.append(p); continue
        ax = int(d.argmin()); u, v = [k for k in range(3) if k != ax]; n += 1; c00, e1, e2 = q[0, 0], q[0, 1]-q[0, 0], q[1, 0]-q[0, 0]
        for a, b in pcs: # the same picture, only less of it
            f = lambda c: (np.clip(c, lo, hi)); Q = np.zeros((2, 2, 3)); 
            for i in (0, 1):
                for j in (0, 1): w = q[i, j]; Q[i, j] = [(a[k] if abs(w[k]-lo[k]) < 1e-5 else b[k]) if k != ax else w[k] for k in range(3)]
            z = dict(p); z['P'] = Q; P.append(z)
    r.P[:] = P; S = []
    for s in r.solids:
        R = np.array(s['r'], float).reshape(3, 3) if 'r' in s else np.eye(3); e = np.abs(R) @ (np.array(s['s'], float)/2); c = np.array(s['p'], float); pcs = cut3(c-e, c+e, h) if np.abs(np.abs(R).max(1)-1).max() < 1e-3 else None
        if pcs is None: S.append(s); continue
        for a, b in pcs: S.append(dict(p=list((a+b)/2), r=[1., 0, 0, 0, 1., 0, 0, 0, 1.], s=list(b-a)))
    r.solids[:] = S; print('cut', n, 'surfaces, taken away', m)
def frame_door(ri, ro, x, w, h, z0, z1, col, tr): # jambs from the inner to the outer face, a sill, trims on both sides
    zc, d = (z0+z1)/2, z1-z0
    for s in (-1, 1): ri.flat(Frame((x+s*w/2, h/2, zc), RY(-s*pi/2)), d, h, 'poly', col, dens=.7); ri.block(O.at(x+s*(w/2+.35), h/2, z0-.1), .7, h, .22, 'poly', tr, skip='b', dens=.7); ro.block(O.at(x+s*(w/2+.35), h/2, z1+.12), .7, h, .3, 'poly', tr, skip='b', dens=.7)
    ri.flat(DN(O.at(x, h, zc)), w, d, 'poly', col, dens=.6); ri.flat(UP(O.at(x, .02, zc)), w, d+.5, 'poly', 'cfc7b6', dens=.7); ri.block(O.at(x, h+.35, z0-.1), w+1.4, .7, .22, 'poly', tr, dens=.7); ro.block(O.at(x, h+.35, z1+.12), w+1.4, .7, .3, 'poly', tr, dens=.7)
def plan_on(ri, ro): H = plan.House.__new__(plan.House); H.i, H.o, H.zones, H.doors = ri, ro, [], []; return H
def marks(r, x, w, h, z1, zones): r.mark('leaf', (x-w/2, 0, z1-.5), 0.); r.mark('leafsize', (w, h, 0)); r.mark('door', (x, 4.4, z1+1.7), 0.); [(r.mark(f'zone{i+1}', ((a+d)/2, (b+e)/2, (c+f)/2)), r.mark(f'size{i+1}', (d-a, e-b, f-c))) for i, (a, b, c, d, e, f) in enumerate(zones)]
def azur2():
    ri, ro = Z.azur(), Z.house(); ri.name, ro.name = 'room_azur2', 'house_azur2'; x, w, h = 21.5, 5.6, 10.; F2 = 11.8; WH = (Z.WHT, 'ph:Plaster001:9:0:.0'); TU = ('8fd0cf', 'ph:Tiles133A:5:0:.15'); PK = ('f6d9cf', 'ph:Plaster001:9:0:.0')
    openup(ri, (x-w/2, x+w/2, .03, h, 21.2, 23.6), (-26., -17., -.2, 11.4, 21., 22.4)); openup(ro, (x-w/2, x+w/2, .03, h, 21., 24.2), (x-3.4, x+3.4, -1., 11.2, 22.9, 25.4)); frame_door(ri, ro, x, w, h, 22., 23.1, Z.WHT, Z.WHT); H = plan_on(ri, ri)
    for k in ('out', 'in'): ri.marks.pop(k, None)
    ri.mark('in', (x, 3.2, 17.6), 0.); ri.flat(UP(O.at(x, .04, 19.4)), 5.4, 4.6, 'poly', Z.COR, tex='ph:Carpet012:4:0:.0', dens=.8)
    # the place of the old door: a long mirror and a bench; the machines get a room of their own; the bath gets walls of glass brick and a door
    G = Frame((-21.5, 0, 22), RY(pi)); ri.lathe(G.at(0, 6.6, .06), [(0, .05), (2.3, .05), (2.3, 0)], 'steel', 'a9bcc4', n=36); ri.lathe(G.at(0, 6.6, .04), [(2.3, 0), (2.45, .16), (2.6, 0)], 'steel', Z.GOLD, n=36); ri.box(G.at(0, 1.4, 1.1), 6, .5, 1.8, .1, 'poly', Z.COR, tex=LIN); [ri.block(G.at(s*2.4, .6, 1.1), .3, 1.2, 1.5, 'steel', Z.GOLD) for s in (-1, 1)]; ri.solid(G.at(0, .9, 1.1), 6, 1.8, 1.9)
    H.wall(27.2, 22, 27.2, 5.4, 0, F2-1.1, .6, PK, WH, [(6.6, 11., 0, 9.4, 'arch')], frame='ffffff', base='ffffff'); ri.flat(DN(O.at(31.6, F2-1.16, 13)), 8, 15, 'poly', '3a2f5a', dens=.6); [ri.panel(DN(O.at(31, F2-1.3, z)), 3, 2, c, 5, show=False) for z, c in ((9, 'ff8fb0'), (17, '7fd0ff'))]
    y = F2; hu = 22-F2; H.wall(-2.2, 22, -2.2, 5.6, y, hu, .5, TU, WH, [], frame='ffffff'); H.wall(11.2, 5.6, 11.2, 22, y, hu, .5, TU, WH, [], frame='ffffff'); H.wall(-2.2, 5.6, 11.2, 5.6, y, hu, .5, TU, WH, [(1., 4.4, 0, 9, 'door', Z.TUR)], frame='ffffff'); ri.panel(DN(O.at(4.6, 21.6, 14)), 9, 8, 'fff6e8', 6, show=False)
    marks(ro, x, w, h, 23.1, [(-36.5, -1, -22.5, 36.5, 22.6, 22.6)]); return ri, ro
def isle2():
    ri, ro = I.inside_(), I.outside_(); ri.name, ro.name = 'room_isle2', 'house_isle2'; x, w, h = 2.4, 5.6, 10.2; F2 = I.F2; WL = (I.IVO, 'ph:Plaster001:9:0:.0'); GR = ('8f9a86', 'ph:Plaster001:9:0:.0'); TV = ('d9ccb4', 'ph:Travertine009:8:0:.3')
    openup(ri, (x-w/2, x+w/2, .03, h, 21.2, 23.6), (-2., 6.8, -.2, 11.8, 21., 22.4)); openup(ro, (x-w/2, x+w/2, .03, h, 21., 24.2), (x-3.7, x+3.7, -1., 11.6, 22.3, 24.6)); frame_door(ri, ro, x, w, h, 22., 23.1, I.IVO, 'f4efe6'); H = plan_on(ri, ri)
    for k in ('out', 'in'): ri.marks.pop(k, None)
    ri.mark('in', (x, 3.2, 16.6), 0.); y, hu = F2, 24-F2
    H.wall(-13.7, 22, -13.7, 8.8, y, hu, .5, WL, GR, [], frame='f4efe6'); H.wall(-40, 8.8, -13.7, 8.8, y, hu, .5, GR, WL, [(9, 22, 0, 9.6, 'open'), (22.6, 25.8, 0, 9, 'door', I.WNC)], frame='f4efe6'); H.wall(13.9, 8.8, 13.9, 22, y, hu, .5, TV, WL, [], frame='f4efe6'); H.wall(13.9, 8.8, 31.4, 8.8, y, hu, .5, TV, WL, [(1., 4.2, 0, 9, 'door', I.WNC)], frame='f4efe6'); H.wall(31.4, 8.8, 31.4, 18.6, y, hu, .5, WL, TV, [], frame='f4efe6'); [ri.panel(DN(O.at(px, 22., 15)), 8, 7, 'ffe8c8', 7, show=False) for px in (-26, 22)]
    marks(ro, x, w, h, 23.1, [(-40.5, -1, -22.5, 40.5, 24.6, 22.6)]); return ri, ro
AZ = [((-1, 8, 1), (24, 4, 20), 84), ((21.5, 7, 20.4), (2, 5, -8), 88), ((29, 7, 6.6), (34, 5, 20), 88), ((-8, 18.8, 3), (12, 16, 8), 88), ((-1, 18.8, 7), (10, 14.8, 20), 88), ((10, 18.4, 3), (26, 14.8, 17), 84)]
IS = [((2.4, 7, 20.4), (3, 5, -10), 84), ((8, 7, 2), (0, 5, 22), 84), ((-6, F_ := 18.6, 4), (-24, 15, 14), 84), ((-15, 18.6, 10), (-32, 15, 20), 86), ((29.6, 18.6, 10), (17, 15, 20), 86), ((0, 20, -20), (4, 11, 18), 92)]
AO = [((-60, 26, 96), (2, 12, 10), 60), ((30, 7, 62), (12, 9, 20), 66)]; IO = [((-50, 20, 90), (2, 12, 10), 60), ((14, 7, 56), (2, 9, 20), 66)]
def pic(r, A, n): v = [r.view(a, b, f, 960, 560) for a, b, f in A]; cv2.imwrite(f'/home/claude/rooms/out/{n}.png', np.vstack([np.hstack(v[i:i+2]) for i in range(0, len(v), 2)])[..., ::-1])
if __name__ == '__main__':
    n = DARGS_[0]; ri, ro = dict(azur=azur2, isle=isle2)[n](); both = not ('in' in DARGS_ or 'out' in DARGS_)
    if both or 'in' in DARGS_: ri.bake(dens=8 if quick else 15, pages=4 if quick else 9, rays=26 if quick else 90, bounces=2 if quick else 3, mul=1 if quick else 2, expo=1.4); ri.out(); pic(ri, AZ if n == 'azur' else IS, n+'2_in')
    if both or 'out' in DARGS_: ro.bake(dens=8 if quick else 14, pages=4 if quick else 9, rays=30 if quick else 100, bounces=1 if quick else 2, mul=1, tone=flat_tone); ro.out(); pic(ro, AO if n == 'azur' else IO, n+'2_out')
