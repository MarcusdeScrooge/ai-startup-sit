"""R179. Real basins instead of the three painted pools (SOLITUDE, CEDAR HOUSE, VILLA AZUR): a raised pool that is set over the painted one, tiles, steps, a front of glass towards the view.
python3 pools179.py isle|cedar|azur [--quick]. Origin: the middle of the old water, y as in the house; +z the house, -z the view. Module Rooms sets it into the house (Rooms.KIT)."""
import sys as _s; _A = _s.argv[1:]; _s.path.insert(0, '/home/claude/ai-startup-sit/tools/rooms')
import room; _s.path.insert(0, '/home/claude/ai-startup-sit/tools/rooms'); from shore import mosaic, boards as planks
from solara import *
import fronts
TRV, MAR = 'ph:Travertine009:6:0:.3', 'ph:Marble014:7:0:.25'
# inner width and depth, the ground, the floor of the basin (above the old water and its rim), the rim, side cladding, coping, second colour, wood of the steps
KIT = {'isle': dict(w=61., d=14., g=-.72, f=.12, t=2.25, side=('d9ccb4', TRV), top=('efe6d4', TRV), tile=(1., 1., 1.), glass=True, zs=0., xs=5., sw=9.),
       'cedar': dict(w=39.6, d=9.6, g=-.72, f=-.18, t=1.95, side=('8a5f3e', 'deck'), top=('d2ccbf', 'ph:Concrete034:5:0:.1'), tile=(.92, 1.02, 1.), glass=False, zs=0., xs=0., sw=15.),
       'azur': dict(w=47.6, d=17., g=-.05, f=.42, t=2.55, side=('f7f4ec', MAR), top=('ffffff', TRV), tile=(1.02, 1., .98), glass=True, zs=-1.35, xs=0., sw=15.)}
def build(n):
    k = KIT[n]; r = Room('pool_'+n, eye=(0, 14, 40)); r.sky = (1.12, 1.14, 1.18); w, d, g, f, t, z0 = k['w'], k['d'], k['g'], k['f'], k['t'], k['zs']; b = 1.75; rim = .34; wat = t-.2; sc, st = k['side']; st = planks(sc, .9, True, .05) if st == 'deck' else st; tc, tt = k['top']
    tl = mosaic(); tile = lambda X, Y, c, W, H: np.clip(tl(X, Y, c, W, H)*np.array(k['tile']), 0, 1); deep = lambda F, a, h, **q: r.flat(F, a, h, 'poly', 'ffffff', tex=tile, dens=1.1, **q); Z = lambda z: z0+z
    r.flat(UP(O.at(0, f, z0)), w, d, 'poly', 'ffffff', tex=tile, dens=1.); r.solid(O.at(0, (g+f)/2, z0), w+2*b, f-g, d+2*b)
    hi = t-rim
    for s in (-1, 1): # the two ends and the long sides: outside clad, inside tiled, a broad edge to sit on
        deep(Frame((s*w/2, (f+t)/2, z0), RY(-s*pi/2)), d, t-f); r.flat(Frame((s*(w/2+b), (g+hi)/2, z0), RY(s*pi/2)), d+2*b, hi-g, 'poly', sc, tex=st, dens=.9); r.box(O.at(s*(w/2+b/2), t-rim/2, z0), b+.24, rim, d+2*b+.24, .07, 'poly', tc, tex=tt, q=2, dens=1.); r.solid(O.at(s*(w/2+b/2), (g+t)/2, z0), b, t-g, d+2*b)
    gl = k['glass']; L = w if gl else w
    for s in (-1, 1):
        if s < 0 and gl: continue
        F = Frame((0, 0, Z(s*d/2)), RY(0 if s > 0 else pi)); deep(Frame((0, (f+t)/2, Z(s*d/2)), RY(pi if s > 0 else 0)), w, t-f); r.flat(F.at(0, (g+hi)/2, b), w+2*b, hi-g, 'poly', sc, tex=st, dens=.9); r.box(O.at(0, t-rim/2, Z(s*(d/2+b/2))), w+.1, rim, b+.24, .07, 'poly', tc, tex=tt, q=2, dens=1.); r.solid(O.at(0, (g+t)/2, Z(s*(d/2+b/2))), w, t-g, b)
    if gl: # the wall towards the view is of glass on a low base: the water is seen from outside
        zf = Z(-d/2); r.pane(O.at(0, (f+wat)/2+.06, zf-.12), w, wat-f+.1, .24, 'a8e4ee', .62); r.solid(O.at(0, (g+t-.1)/2, zf-.2), w, t-.1-g, .5); r.block(O.at(0, (g+f)/2, zf-.55), w+2*b, f-g, 1.1, 'poly', tc, tex=tt, skip='b', dens=.9); r.block(O.at(0, wat+.1, zf-.12), w, .07, .34, 'steel', 'dfe6e8', dens=.6)
        for x in np.linspace(-w/2, w/2, 7)[1:-1]: r.block(O.at(x, (f+wat)/2+.06, zf-.12), .1, wat-f, .3, 'steel', 'dfe6e8', dens=.5)
    # a line of light under the edge, lamps under water
    for s in (-1, 1): r.block(O.at(s*(w/2+b+.02), hi-.05, z0), .05, .09, d+2*b, 'poly', 'fff0d0', skip='lrtb' if False else '', dens=.4); r.P[-1]['em'] = np.array([.8, .62, .36])
    r.block(O.at(0, hi-.05, Z(d/2+b+.02)), w+2*b, .09, .05, 'poly', 'fff0d0', dens=.4); r.P[-1]['em'] = np.array([.8, .62, .36])
    for x in np.arange(-w/2+5, w/2-4, 10.): F = Frame((x, f+.85, Z(d/2-.02)), RY(pi)); r.lathe(Frame(F.p, F.R), [(.34, 0), (.34, .06), (.26, .08)], 'steel', 'dfe6e8', n=18, dens=.8); r.flat(F.at(0, 0, .07), .4, .4, 'poly', 'f4fdff'); r.P[-1]['em'] = np.array([.9, 1.1, 1.15]); r.globe(F([0, 0, .5]), 'bff2ff', 2.6, .12)
    [r.bulb((x, wat+.6, z0), '6fe4f2', 22, 1.2, night=True) for x in (-w*.3, 0, w*.3)]
    # steps outside, in the middle of the house side, and inside
    n_ = max(2, int(math.ceil((t-max(g, -.02 if n != 'cedar' else g))/.66))); g1 = g; hs = (t-max(g, 0. if n != 'cedar' else g))/n_; base = t-hs*n_; sw, xs = k['sw'], k['xs']
    for i in range(1, n_): h = base+hs*i; zz = Z(d/2+b+(n_-i-.5)*1.25); r.box(O.at(xs, (g1+h)/2, zz), sw, h-g1, 1.27, .05, 'poly', tc, tex=tt, q=2, skip='b', dens=1.); r.solid(O.at(xs, (g1+h)/2, zz), sw, h-g1, 1.27)
    for i in range(2): h = f+(t-.3-f)*(2-i)/3; zz = Z(d/2-(i+.5)*1.15); r.box(O.at(xs, (f+h)/2, zz), 9., h-f, 1.17, .05, 'poly', 'ffffff', tex=tile, q=2, skip='b', dens=1.); r.solid(O.at(xs, (f+h)/2, zz), 9., h-f, 1.17)
    for x in (xs-4.9, xs+4.9): P = np.array([[x, t, Z(d/2+.9)], [x, t+2.1, Z(d/2+.75)], [x, t+2.5, Z(d/2)], [x, t+1.9, Z(d/2-1.2)], [x, f+.7, Z(d/2-2.1)]]); r.tube(P, .075, 'steel', 'e4eaec', n=8, dens=.8)
    # pots with agaves on the corners of the edge
    q_ = np.random.default_rng(3)
    for sx in (-1, 1):
        p = np.array([sx*(w/2+b/2), t, Z(d/2+b/2-.1)]); r.lathe(UPZ(Frame(p)), [(0, .01), (.5, .01), (.72, .5), (.76, 1.05), (.66, 1.05), (.6, .9), (0, .9)], 'poly', 'f2ede2' if n != 'cedar' else '3a3c40', n=20, tex='ph:Concrete034:3:0:.1', dens=.9)
        for i in range(15): a = i*2.4; l = 1.15+.25*q_.random(); e = .35+.9*(i/15); c_, s_ = math.cos(a), math.sin(a); r.add(np.array([[p+[c_*l*u*math.cos(e*.9)-s_*v*.13*(1-u**2), .95+l*u*math.sin(e), s_*l*u*math.cos(e*.9)+c_*v*.13*(1-u**2)] for v in (-1, 0, 1)] for u in np.linspace(0, 1, 5)]), 'poly', '5f8a62', out=p+[0, 20, 0], dens=.9)
    r.mark('pool', (0, (wat+f)/2, z0), 0.); r.mark('poolsize', (w, wat-f, d), 0.)
    fronts.finish(r, r.name, [((w*.5, 11, 24), (0, 1, 0), 62), ((-w*.34, 6, -20), (0, 1.5, 0), 66), ((0, 8, 17), (0, .6, 0), 60), ((10, 5., 12), (-2, .8, 0), 62)], dens=22, pages=2, rays=81, expo=1.05)
if __name__ == '__main__': [build(a) for a in sys.argv[1:] if a in KIT]
