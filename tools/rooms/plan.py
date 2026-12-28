"""Houses one walks into (R107). One plan makes both models: what is seen from inside (room_X, baked with its lamps) and from outside (house_X, under the sky).
Walls are real walls with holes in them: windows look out and in, doors are ways. Studs; y up; the front looks to +z. Solid boxes go into house_X."""
from shore import *
from houses import hedge, bush, bollard, lounger, leaf, flat_tone, lit
quick = '--quick' in sys.argv
class House:
    def __init__(s, name, sky=(.5, .54, .6)):
        s.name = name; s.i = Room('room_'+name, eye=(0, 6, 0)); s.o = Room('house_'+name, eye=(0, 16, 90)); s.i.sky = sky; s.o.sky = (1.12, 1.12, 1.14); s.doors = []; s.zones = []
    def wall(s, x0, z0, x1, z1, y, h, t, front, back, ops=(), side=0, base='ffffff', solid=True, frame='f4f1ea', up=0., ends=(1., 1.), iends=((1., 1.), (1., 1.))):
        """from (x0,z0) to (x1,z1): front is the face to the left hand of who walks from start to end when z grows to the south... it is +z for a wall drawn towards +x.
        front, back: (colour, texture, material). side: 1 the front is outside, -1 the back is outside, 0 both faces are inside. ops: (a, b, sill, head, kind[, colour]) along the wall;
        kind: win, tall (window to the floor), door, arch, front (the way in: its leaf is moved by the game), open"""
        L = math.hypot(x1-x0, z1-z0); yaw = math.atan2(-(z1-z0), x1-x0); F = Frame((x0, y, z0), RY(yaw)); ops = sorted(ops); faces = ((1, front, s.o if side == 1 else s.i), (-1, back, s.o if side == -1 else s.i))
        def seg(a, b, lo, hi):
            if b-a < .02 or hi-lo < .02: return
            for sg, c, r in faces:
                if c is None: continue
                hi_ = hi+up if up and r is s.o and hi > h-.01 else hi; a_, b_ = (a-t/2*ends[0] if a < .01 else a, b+t/2*ends[1] if b > L-.01 else b) if r is s.o else (a+.36*iends[sg < 0][0] if a < .01 else a, b-.36*iends[sg < 0][1] if b > L-.01 else b); col, tex, mat = (tuple(c)+(None, 'poly'))[:3] if len(c) < 3 else c; G = F.at((a_+b_)/2, (lo+hi_)/2, sg*t/2) if sg > 0 else Frame(F([(a_+b_)/2, (lo+hi_)/2, -t/2]), F.R @ RY(pi)); r.flat(G, b_-a_, hi_-lo, mat or 'poly', col, tex=tex, dens=.8 if r is s.i else .7)
                if r is s.i and lo < .01 and base: r.block(F.at((a+b)/2, .28, sg*(t/2+.06)), b-a, .56, .12, 'poly', base, skip='kb' if sg > 0 else 'fb', dens=.4)
            if solid: s.o.solid(F.at((a+b)/2, (lo+hi)/2, 0), b-a, hi-lo, t)
        c = 0.
        for q in ops:
            a, b, lo, hi, kind = q[:5]; seg(c, a, 0, h); seg(a, b, 0, lo); seg(a, b, hi, h); c = b; s.hole(F, a, b, lo, hi, t, kind, side, q[5] if len(q) > 5 else None, frame)
        seg(c, L, 0, h); return F
    def hole(s, F, a, b, lo, hi, t, kind, side, col, fr):
        r = s.o if side else s.i; w, h, m, y = b-a, hi-lo, (a+b)/2, (lo+hi)/2; k = dict(dens=.6)
        for sg in (-1, 1): r.flat(Frame(F([m-sg*w/2, y, 0]), F.R @ RY(sg*pi/2)), t, h, 'poly', fr, **k)
        r.flat(Frame(F([m, hi, 0]), F.R @ RX(pi/2)), w, t, 'poly', fr, **k)
        if lo > .01: r.flat(Frame(F([m, lo, 0]), F.R @ RX(-pi/2)), w, t, 'poly', fr, **k); [q.block(F.at(m, lo+.05, sg*(t/2+.18)), w+.5, .14, .4, 'poly', fr, dens=.6) for sg, q in ((1, s.o if side == 1 else s.i), (-1, s.o if side == -1 else s.i))]
        if kind in ('win', 'tall'):
            f_ = col or '1d1f23'; n = max(1, int(round(w/4.6))); [r.block(F.at(m+sg*(w/2-.12), y, 0), .24, h, .34, 'steel', f_, **k) for sg in (-1, 1)]; [r.block(F.at(m, yy, 0), w-.4, .24, .34, 'steel', f_, **k) for yy in (lo+.12, hi-.12)]
            for i in range(1, n): r.block(F.at(m-w/2+w*i/n, y, 0), .16, h-.4, .26, 'steel', f_, skip='tb', **k)
            if h > 6.4 and kind == 'win': r.block(F.at(m, lo+h*.62, 0), w-.4, .14, .24, 'steel', f_, **k)
            s.o.pane(F.at(m, y, 0), w-.3, h-.3, .08, 'c4dae4', .8); s.o.solid(F.at(m, y, 0), w, h, .3)
        elif kind == 'door':
            c_ = col or 'f4f1ea'; [[s.i.block(F.at(m+sg*(w/2+.22), hi/2, q*(t/2+.05)), .44, hi, .12, 'poly', fr, skip='kb' if q > 0 else 'fb', **k) for sg in (-1, 1)] for q in (-1, 1)]; [s.i.block(F.at(m, hi+.22, q*(t/2+.05)), w+.88, .44, .12, 'poly', fr, skip='k' if q > 0 else 'f', **k) for q in (-1, 1)]
            D = Frame(F([m-w/2+.12, hi/2-.05, -t/2-.05]), F.R @ RY(1.48)); s.i.box(D.at(w/2-.12, 0, 0), w-.3, hi-.2, .2, .03, 'wood', c_, dens=.9); [s.i.box(D.at(w/2-.12, yy, sg*.11), w-1.3, hh, .04, .02, 'wood', c_, dens=.8) for yy, hh in ((hi*.22, hi*.36), (-hi*.22, hi*.36)) for sg in (-1, 1)]; [s.i.lathe(D.at(w-.75, -.5, sg*.1, RY(0 if sg > 0 else pi)), [(0, .3), (.13, .28), (.15, .16), (.05, .1), (.05, 0)], 'steel', 'c9a052', n=10, dens=.8) for sg in (-1, 1)]
        elif kind == 'arch': [[s.i.block(F.at(m+sg*(w/2+.3), hi/2, q*(t/2+.06)), .6, hi, .16, 'poly', fr, skip='kb' if q > 0 else 'fb', **k) for sg in (-1, 1)] for q in (-1, 1)]; [s.i.block(F.at(m, hi+.3, q*(t/2+.06)), w+1.2, .6, .16, 'poly', fr, skip='k' if q > 0 else 'f', **k) for q in (-1, 1)]
        elif kind == 'front':
            p = F([m-w/2, lo, 0]); s.o.mark('leaf', p, math.atan2(F.R[0, 2], F.R[2, 2])); s.leaf = dict(w=w, h=h, col=col or '5a3a26'); s.o.mark('leafsize', (w, h, 0)); s.o.mark('door', F([m, 4.4, (t/2+1.6)*(1 if side > 0 else -1)]), math.atan2(F.R[0, 2], F.R[2, 2])+(0 if side > 0 else pi))
            for sg, q in ((side, s.o), (-side, s.i)): [q.block(F.at(m+e*(w/2+.35), hi/2, sg*(t/2+.08)), .7, hi, .2, 'poly', fr, **k) for e in (-1, 1)]; q.block(F.at(m, hi+.4, sg*(t/2+.08)), w+1.4, .8, .24, 'poly', fr, **k)
    def floor(s, x0, z0, x1, z1, y, col, tex=None, mat='wood', holes=(), t=.8, ceil=None, dens=1.):
        """a floor; ceil: the colour of the ceiling under it (its thickness is t)"""
        def pieces(R_):
            out = [R_]
            for hx0, hz0, hx1, hz1 in holes:
                nxt = []
                for a, b, c, d in out:
                    if hx0 >= c or hx1 <= a or hz0 >= d or hz1 <= b: nxt.append((a, b, c, d)); continue
                    if hz0 > b: nxt.append((a, b, c, hz0))
                    if hz1 < d: nxt.append((a, hz1, c, d))
                    lo, hi = max(b, hz0), min(d, hz1)
                    if hx0 > a: nxt.append((a, lo, hx0, hi))
                    if hx1 < c: nxt.append((hx1, lo, c, hi))
                out = nxt
            return out
        for a, b, c, d in pieces((x0, z0, x1, z1)):
            if col: s.i.flat(UP(O.at((a+c)/2, y, (b+d)/2)), c-a, d-b, mat, col, tex=tex, dens=dens)
            if ceil: s.i.flat(DN(O.at((a+c)/2, y-t, (b+d)/2)), c-a, d-b, 'poly', ceil, dens=.45)
            s.o.solid(O.at((a+c)/2, y-t/2, (b+d)/2), c-a, t, d-b)
    def ceiling(s, x0, z0, x1, z1, y, col='f8f5ee', tex=None, mat='poly'): s.i.flat(DN(O.at((x0+x1)/2, y, (z0+z1)/2)), x1-x0, z1-z0, mat, col, tex=tex, dens=.5)
    def lamp(s, x, y, z, p=46, rad=.9, col='ffe6c4', H=None): # a flat round lamp under a ceiling
        s.i.lathe(Frame((x, y, z), RX(pi/2)), [(0, .16), (rad, .14), (rad+.06, 0)], 'poly', 'fff2da', n=22, dens=.8); s.i.P[-1]['em'] = lin(hexc('ffe9c8'))*2.6; s.i.panel(DN(O.at(x, y-.22, z)), rad*1.7, rad*1.7, col, p/2.6, show=False)
    def live(s, x, y, z, rng=24, b=.55, col='ffe8cc'): s.i.bulb((x, y, z), col, rng, b)
    def zone(s, x0, z0, x1, z1, y0, y1): s.zones.append((x0, z0, x1, z1, y0, y1))
    def finish(s, inside, outside, dens=(16, 14), pages=(8, 7), expo=1.55):
        for n, z in enumerate(s.zones): s.o.marks[f'zone{n+1}'] = [round((z[0]+z[2])/2, 3), round((z[4]+z[5])/2, 3), round((z[1]+z[3])/2, 3), 0]; s.o.marks[f'size{n+1}'] = [round(z[2]-z[0], 3), round(z[5]-z[4], 3), round(z[3]-z[1], 3), 0]
        if 'out' not in ONLY:
            s.i.bake(dens=9 if quick else dens[0], pages=4 if quick else pages[0], rays=26 if quick else 90, bounces=2 if quick else 3, mul=1 if quick else 2, expo=expo); s.i.out(); s.pic(s.i, inside, 'in')
        else: s.i.out if False else None
        if 'in' not in ONLY: s.o.bake(dens=8 if quick else dens[1], pages=3 if quick else pages[1], rays=30 if quick else 100, bounces=1 if quick else 2, mul=1, tone=flat_tone); s.o.out(); s.pic(s.o, outside, 'out')
    def pic(s, r, A, n): v = [r.view(a, b, f, 960, 560) for a, b, f in A]; v += [np.zeros_like(v[0])]*(len(v) % 2); cv2.imwrite(f'/home/claude/rooms/out/{s.name}_{n}.png', np.vstack([np.hstack(v[i:i+2]) for i in range(0, len(v), 2)])[..., ::-1])
ONLY = [a for a in ('in', 'out') if a in sys.argv]
