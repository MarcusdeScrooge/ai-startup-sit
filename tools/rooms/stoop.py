"""The inside of a town house beside Central Park (R172), narrow and deep: the third house of the rows up_town_r (Upper East Side: cream, gilt, red carpets) and up_town_s (Upper West
Side: green and oak, an artist lives there). Hall with the stairs, living room with a chimney piece, dining room, kitchen; above the bedroom, a bath, the dressing room, the study with the safe.
Same origin as the row: x=0 its middle, +z the street, floors at 1.2 and 13.6. python3 stoop.py r|s [--quick]; the solid boxes and marks go to out/town_X_in.json for uptown.py"""
import sys as _s; WHO = [a for a in _s.argv[1:] if a in 'rs']; _s.argv = ['x', 'in']+[a for a in _s.argv[1:] if a == '--quick']; _s.path[:0] = ['/home/claude/ai-startup-sit/tools/rooms', '/home/claude/rooms']
import os as _o
for f_, g_ in (('Wood026', 'Wood067'), ('WoodFloor057', 'Wood067'), ('Plaster003', 'Plaster001'), ('Marble021', 'Marble014'), ('Marble012', 'Marble014'), ('Bricks108A', 'Bricks104'), ('Tiles142', 'Terrazzo018')): # pictures this machine has not
    for e_ in ('_Color.jpg', '_NormalGL.jpg', '_Displacement.jpg'): d_ = '/home/claude/rooms/tex/'; _o.path.lexists(d_+f_+e_) or not _o.path.exists(d_+g_+e_) or _o.symlink(d_+g_+e_, d_+f_+e_)
import ashford; from ashford import *
MAH = ashford.MAH = 'ph:Wood067:6:0:.3'; MAHV = ashford.MAHV = 'ph:Wood067:6:1.5708:.3' # the textures of this machine
def herring(col='8a5a34'): # parquet in panels
    def t(Xc, Yc, c, w, h): x, y = Xc*c['W'], Yc*c['H']; m = photoat('Planks037A', x, y, 9.); m = m/m.mean((0, 1))*hexc(col); fx, fy = frac(x/6.), frac(y/6.); e = np.minimum(np.minimum(fx, 1-fx), np.minimum(fy, 1-fy))*6; q = photoat('Wood067', x, y, 6.); q = q/q.mean((0, 1))*hexc(col)*.72; im = np.where((e < .5)[..., None], q, m); return np.clip(np.where((np.abs(e-.5) < .035)[..., None] | (e < .03)[..., None], im*.45, im), 0, 1)
    return t
from suburb import kitchen, shelf, desk, wardrobe, bedset, plants, bathtub, toilet, sinkunit, moved
plan.ONLY[:] = ['in']; plan.quick = '--quick' in _s.argv
PAL = {'r': dict(wall=damask('e9dcc0', 'dfcfae'), w2=damask('b9c8c4', 'aebdb8'), w3=damask('cfd6d9', 'c3cbd0'), hall='f1e9d8', rug=('6e1f26', '22304a', 'd9b56a'), carpet='6e1f26', floor=herring('8a5a34'), sofa='8c2f36', chair='2f4a6a', cur='a23b3f', wood=OAKD, doorc='1f3a30', pics=('gold', 'dawn', 'storm'), kit='e9e4d6', bed=('7a2f36', 'f4eee2', 'c9a052')),
       's': dict(wall=damask('4f6a5a', '587565'), w2=damask('c9b48e', 'bfa97f'), w3=damask('7f95a3', '8a9fac'), hall='e6dcc6', rug=('27495a', '6e3a22', 'e0c28a'), carpet='2f5a4a', floor=herring('a4713f'), sofa='c98a3a', chair='5a2f2a', cur='d8c49a', wood='6a4528', doorc='5a1f24', pics=('night', 'storm', 'dawn'), kit='4f6a5a', bed=('3f5a48', 'ece4d2', 'c98a3a'))}
Y1, Y2, H1, H2, XS, Z0_, Z1_ = 1.2, 13.6, 11.6, 10.6, 9.6, -23.6, 17.6
def sheer(r, F, w, h, cur, k=5.5): # a window to the street: white frame, light through thin cloth, heavy curtains
    def t(Xc, Yc, c, w_, h_): return np.ones((h_, w_, 3))*hexc('fff6e4')*(.80+.16*np.abs(np.sin(Xc*w*3.1)))[..., None]*(.86+.14*Yc)[..., None]
    r.flat(F.at(0, 0, .05), w, h, 'poly', 'ffffff', tex=t, dens=1.); r.P[-1]['emt'] = .95; [r.block(F.at(s*(w/2+.2), 0, .14), .4, h+.8, .3, 'poly', 'f6f1e6', skip='k', dens=.6) for s in (-1, 1)]; r.block(F.at(0, h/2+.3, .16), w+.9, .6, .36, 'poly', 'f6f1e6', skip='k', dens=.6); r.block(F.at(0, -h/2-.1, .3), w+1., .24, .7, 'poly', 'f6f1e6', skip='k', dens=.6); r.block(F.at(0, .4, .1), w, .14, .12, 'poly', 'e6dfd0', skip='k', dens=.5)
    for s in (-1, 1):
        u = np.linspace(0, 1, 9); P = [np.stack([s*(w/2+1.1-u*1.5*kk), np.full(9, y), .38+.13*np.sin(u*15)], 1) for y, kk in ((h/2+.7, 1.), (.2*h, .95), (-.12*h, .55), (-h/2-1.6, .9))]; r.add(np.array([F(p) for p in P]), 'poly', cur, out=F([s*w/2, 0, 40]), tex='ph:Fabric066:1.4:0:0', dens=.7, crease=70)
    r.tube(np.array([F([-w/2-1.5, h/2+.85, .4]), F([w/2+1.5, h/2+.85, .4])]), .11, 'steel', GOLD, n=7, dens=.6); r.panel(F.at(0, 0, .7), w, h, 'fff0d4', k, show=False)
def town(k):
    p = PAL[k]; H = House('town_'+k); r = H.i; A, B_, C_ = (p['hall'], PL), ('ffffff', p['wall']), ('ffffff', p['w2']); D_ = ('ffffff', p['w3']); W_ = p['wood']; n_ = None
    def w(a, b, y, h, ops, f, bk, **q): return iwall(H, a, b, y, h, ops, f, bk, t=.6, **q)
    def shell(y, h, door, left, right, back): # the four outer walls: only their inner faces are drawn
        F = H.wall(-XS, Z1_, XS, Z1_, y, h, .8, n_, n_, door, side=1, frame='f7f3e8'); return F
    # ---- outer walls: the solid boxes come from the house plan, the faces are laid by hand, a colour for every room
    def face(F, a, b, y0, y1, c, tex=None): r.flat(F.at((a+b)/2, (y0+y1)/2, 0), b-a, y1-y0, 'poly', c, tex=tex, dens=.75)
    FR, BK, LF, RT = Frame((0, 0, 17.2), RY(pi)), Frame((0, 0, -23.2)), Frame((-9.2, 0, 0), RY(pi/2)), Frame((9.2, 0, 0), RY(-pi/2)) # seen from the rooms; x of a frame runs: FR -x, BK +x, LF -z, RT +z
    s_ = H.o.solid; s_(O.at(-3.2, Y1+H1/2, 17.6), 12.8, H1, .8); s_(O.at(8.6, Y1+H1/2, 17.6), 2., H1, .8); s_(O.at(5.4, Y1+8.8+1.4, 17.6), 4.4, 2.8, .8); s_(O.at(0, 19., 17.6), 19.2, 11.6, .8); s_(O.at(0, 12.6, -23.6), 19.2, 24., .8); [s_(O.at(s*9.6, 12.6, -3), .8, 24., 42) for s in (-1, 1)]
    H.o.mark('leaf', (3.2, Y1, 17.6), 0.); H.o.mark('door', (5.4, Y1+4.4, 19.6), 0.); cream = 'f4efe4'
    def room(F, a, b, y, h, col, tex, dado=cream, ops=()): # a stretch of an outer wall with base, panels, cornice
        face(F, a, b, y, y+h, col, tex); G = F.at(0, y, 0); 
        for q0, q1 in ((a, b),) if not ops else ((a, ops[0]), (ops[1], b)):
            if q1-q0 > .6: r.flat(G.at((q0+q1)/2, 1.75, .05), q1-q0, 3.5, 'poly', dado, dens=.6); r.block(G.at((q0+q1)/2, 3.55, .14), q1-q0, .24, .28, 'poly', dado, skip='k', dens=.5); r.block(G.at((q0+q1)/2, .3, .1), q1-q0, .6, .2, 'poly', dado, skip='k', dens=.5); nn = max(1, int(round((q1-q0)/4))); [r.ring(G.at(q0+(q1-q0)*(i+.5)/nn, 2.05, .06), (q1-q0)/nn-1., 1.9, .02, [(.1, 0), (.08, .09), (-.08, .09), (-.1, 0)], 'poly', dado, q=1, crease=20, dens=.6) for i in range(nn) if (q1-q0)/nn > 1.6]
        r.block(G.at((a+b)/2, h-.34, .32), b-a, .68, .64, 'poly', CREAM, skip='kt', dens=.45); r.block(G.at((a+b)/2, h-.9, .15), b-a, .46, .3, 'poly', CREAM, skip='k', dens=.45)
    # ---- floors and ceilings
    fl = p['floor']; tile = checker('f0eadc', '2a3a34' if k == 's' else '3a2226', 2.6)
    for a, b, c, d, t_, m in ((-9.2, 2.1, 2.1, 17.2, fl, 'wood'), (-9.2, -10.1, 2.1, 1.5, fl, 'wood'), (2.1, -10.4, 9.2, 17.2, tile, 'poly'), (-9.2, -23.2, 9.2, -10.1, checker('efe9dc', 'b9ab92', 3.), 'poly'), (-9.2, 1.5, 2.1, 2.1, fl, 'wood')): r.flat(UP(O.at((a+c)/2, Y1+(.004 if t_ is tile else 0), (b+d)/2)), c-a, d-b, m, 'ffffff', tex=t_, dens=1.)
    s_(O.at(0, Y1-.4, -3), 19.2, .8, 42)
    for a, b, c, d in ((-9.2, -23.2, 9.2, -10), (-9.2, -10, 5.8, 17.2), (5.8, 8, 9.2, 17.2)): r.flat(UP(O.at((a+c)/2, Y2, (b+d)/2)), c-a, d-b, 'wood', 'ffffff', tex=fl, dens=.9); r.flat(DN(O.at((a+c)/2, Y1+H1, (b+d)/2)), c-a, d-b, 'poly', 'f8f5ee', dens=.45); s_(O.at((a+c)/2, Y2-.4, (b+d)/2), c-a, .8, d-b)
    r.flat(DN(O.at(0, Y2+H2, -3)), 18.4, 40.4, 'poly', 'f8f5ee', dens=.4); s_(O.at(0, Y2+H2+.4, -3), 19.2, .8, 42); r.flat(Frame((5.8, Y2-.4, -1), RY(pi/2)), 18, .8, 'poly', CREAM, dens=.5); r.flat(Frame((7.5, Y2-.4, 8), RY(pi)), 3.4, .8, 'poly', CREAM, dens=.5); r.flat(O.at(7.5, Y2-.4, -10), 3.4, .8, 'poly', CREAM, dens=.5)
    # ---- ground floor walls
    room(FR, -2.1, 9.2, Y1, H1, 'ffffff', p['wall']); face(FR, -3.2, -2.1, Y1, Y1+H1, *A); face(FR, -9.2, -7.6, Y1, Y1+H1, *A); face(FR, -7.6, -3.2, Y1+8.8, Y1+H1, *A)
    [r.block(FR.at(-5.4+s*2.55, Y1+4.4, .1), .7, 8.8, .2, 'poly', cream, skip='k', dens=.6) for s in (-1, 1)]; r.block(FR.at(-5.4, Y1+9.2, .12), 5.8, .8, .26, 'poly', cream, skip='k', dens=.6)
    for F_, a in ((Frame((3.2, Y1+4.4, 17.6), RY(pi/2)), 1), (Frame((7.6, Y1+4.4, 17.6), RY(-pi/2)), 1)): r.flat(F_, .8, 8.8, 'poly', cream, dens=.6)
    r.flat(DN(O.at(5.4, Y1+8.8, 17.6)), 4.4, .8, 'poly', cream, dens=.6)
    room(LF, -17.2, -2.1, Y1, H1, 'ffffff', p['wall']); room(LF, -1.5, 10.1, Y1, H1, 'ffffff', p['w2']); room(LF, 10.1, 23.2, Y1, H1, p['hall'], PL, 'e6e0d2'); room(BK, -9.2, 9.2, Y1, H1, p['hall'], PL, 'e6e0d2'); room(RT, -23.2, -10.1, Y1, H1, p['hall'], PL, 'e6e0d2'); face(RT, -10.1, 17.2, Y1, Y2+H2, *A); G = RT.at(0, Y1, 0); r.block(G.at(12.8, 3.55, .14), 8.8, .24, .28, 'poly', cream, skip='k', dens=.5); r.flat(G.at(12.8, 1.75, .05), 8.8, 3.5, 'poly', cream, dens=.6)
    w((2.4, 17.2), (2.4, -10.4), Y1, H1, [(5., 11.6, 0, 9.2, 'arch'), (19., 24., 0, 9.2, 'arch')], A, B_); w((-9.2, 1.8), (2.1, 1.8), Y1, H1, [(3.2, 8.2, 0, 9.2, 'arch')], B_, C_); w((-9.2, -10.4), (9.2, -10.4), Y1, H1, [(3.4, 8.4, 0, 9.2, 'arch'), (12.2, 15., 0, 8.4, 'door', W_)], C_, A)
    # ---- the stairs along the right wall
    steps(H, O.at(7.5, Y1, 8, RY(0)), 18, 12.4/18, 1., 3.4, 'f1eadb', p['carpet'], sides=(-1,), rails=(-1,), tex='ph:Wood067:5:0:.2'); balus(H, r, (5.8, -9.9), (5.8, 7.9), Y2, rail=W_); balus(H, r, (6., 8.1), (9., 8.1), Y2, rail=W_); newel(H, r, 5.9, Y1, 8.5, 4.2, W_); newel(H, r, 5.8, Y2, 8.1, 3.9, W_); newel(H, r, 5.8, Y2, -10., 3.9, W_)
    # ---- living room
    with moved(H) as r:
        rug(r, O.at(-3.6, Y1+.02, 9.4), 9.6, 11.4, *p['rug']); hearth(H, Frame((-9.2, Y1, 9.6), RY(pi/2)), w=6.8, h=H1-.02, picture=None); H.i.mark('loot8', Frame((-7.5, Y1+8.9, 9.6), RY(pi/2))([0, 0, 0]), pi/2); gilt_ = Frame((-7.55, Y1+8.9, 9.6), RY(pi/2)); r.ring(gilt_, 5.3, 4.1, .02, [(.34, 0), (.4, .22), (.16, .34), (0, .2), (-.26, .16), (-.28, .1)], 'steel', '94733a', q=1, crease=25, dens=1.1)
        sofa(r, O.at(.2, Y1, 9.6, RY(-pi/2)), 8.4, 3.4, p['sofa'], legs=W_, n=3); [cushion(r, O.at(.3, Y1+2.6, 9.6+z, RY(-pi/2+a)), c) for z, a, c in ((-2.9, .2, 'e8d9b0'), (2.8, -.2, p['cur']))]; [wing(H, r, O.at(x, Y1, z, RY(a)), col=p["chair"], leg=W_) for x, z, a in ((-4.6, 15.2, pi+.5), (-4.6, 4.2, -.4))]
        r.box(O.at(-3.8, Y1+1.25, 9.6), 2.4, .26, 4.2, .08, 'wood', W_, tex=MAH); [r.block(O.at(-3.8+x, Y1+.56, 9.6+z), .24, 1.12, .24, 'wood', W_) for x in (-.9, .9) for z in (-1.7, 1.7)]; r.solid(O.at(-3.8, Y1+.7, 9.6), 2.4, 1.4, 4.2); fruitbowl_(r, O.at(-3.8, Y1+1.38, 10.4))
    r = H.i; [books(r, Frame((-9.2, 0, z), RY(pi/2)), 3.6, Y1, Y1+8.6, 7+int(z), W_) for z in (4.1, 15.1)]; [s_(O.at(-8.6, Y1+4.3, z), 1.2, 8.6, 3.6) for z in (4.1, 15.1)]; sheer(r, FR.at(1.0, Y1+7., 0), 3.2, 6.4, p['cur']); sheer(r, FR.at(6.2, Y1+7., 0), 3.2, 6.4, p['cur']); chandelier(r, -3.6, 9.4, Y1+8.2, Y1+H1, 1.9, 8, 5.)
    # ---- dining room
    with moved(H) as r:
        rug(r, O.at(-4.4, Y1+.02, -4.2), 8., 9.4, *p['rug'], seed=4); T = O.at(-4.6, Y1, -4.2); r.box(T.at(0, 2.5, 0), 3.4, .26, 7.6, .08, 'wood', W_, tex=MAH, dens=1.1); [r.block(T.at(x, 1.2, z), .4, 2.4, .4, 'wood', W_) for x in (-1.3, 1.3) for z in (-3.3, 3.3)]; r.solid(T.at(0, 1.3, 0), 3.4, 2.6, 7.6); [chair(r, T.at(s*2.5, 0, z, RY(s*pi/2+pi)), p['chair'], W_) for s in (-1, 1) for z in (-2.3, 0, 2.3)]; [plate(r, T.at(s*1., 2.64, z)) for s in (-1, 1) for z in (-2.3, 0, 2.3)]
        [(r.lathe(UPZ(T.at(0, 2.64, z)), [(.3, 0), (.1, .1), (.09, 1.3), (.2, 1.4), (0, 1.42)], 'steel', GOLD, n=10), r.lathe(UPZ(T.at(0, 4.05, z)), [(0, 0), (.12, .16), (0, .46)], 'poly', 'fff0c8', n=6), emi(r, 'ffe2a8', 4.)) for z in (-1., 1.)]
    r = H.i; S_ = Frame((-8.4, Y1, -4.2), RY(pi/2)); r.box(Frame((-9.2, Y1, -4.2), RY(pi/2)).at(0, 1.6, .75), 0.1, .1, .1, .02, 'wood', W_)
    gilt(r, Frame((-9.2, Y1+6.9, -4.2), RY(pi/2)), 4.6, 3.2, oil(p['pics'][1], 5)); chandelier(r, -4.6, -4.2, Y1+7.9, Y1+H1, 1.6, 7, 4.5)
    SB = Frame((-5.6, Y1, 1.5), RY(pi)); r.box(SB.at(0, 1.6, .75), 4.6, 3., 1.3, .06, 'wood', W_, tex=MAH); [r.box(SB.at(x, 1.6, 1.42), 1.9, 2.2, .08, .03, 'wood', W_, tex=MAHV) for x in (-1.15, 1.15)]; s_(SB.at(0, 1.6, .75), 4.6, 3.2, 1.4); r.mark('loot2', SB([0, 3.5, .8]))
    # ---- kitchen
    kitchen(H, Frame((0, Y1, -23.2)), 15., p['kit'], top='f1ebe0', splash='e6ece8', seed=7, hood=-1.2, upper=True); fridge(H.i, Frame((8., Y1, -22.), RY(0)), 2.3, 7.2, 2.4, 'd9dcdc'); s_(O.at(8., Y1+3.6, -22.), 2.3, 7.2, 2.4)
    I_ = O.at(-.6, Y1, -16.4); r.block(I_.at(0, 1.5, 0), 8., 3., 2.6, 'poly', p['kit'], skip='b', dens=.9); r.box(I_.at(0, 3.1, 0), 8.6, .24, 3.4, .05, 'poly', 'f1ebe0', tex='ph:Marble016:6:0:.4', dens=1.1); s_(I_.at(0, 1.6, 0), 8.4, 3.2, 3.); lamps(r, [(-2.8, -16.4, 0), (1.6, -16.4, 0)], Y1+7.2, Y1+H1, rad=.5, power=34.); [H.lamp(x, Y1+H1, -19.6, 34, .6) for x in (-6., 5.)]; H.lamp(4.2, Y1+H1, -6.4, 24, .6)
    # ---- hall
    r.box(Frame((9.2, Y1, 13.2), RY(-pi/2)).at(0, 1.55, .7), 4., 2.9, 1.2, .06, 'wood', W_, tex=MAH); s_(O.at(8.5, Y1+1.6, 13.2), 1.3, 3.2, 4.); r.mark('loot4', (8.5, Y1+3.5, 13.9)); gilt(r, Frame((9.2, Y1+6.9, 13.2), RY(-pi/2)), 3., 3.8, oil(p['pics'][2], 9, 300, 380)); chandelier(r, 4.6, 11.4, Y1+8.4, Y1+H1, 1.3, 6, 4.5); rug(r, O.at(4., Y1+.03, 4.), 2.6, 20., *p['rug'], seed=6)
    # ======== upper floor: y = 13.6
    room(FR, -9.2, 9.2, Y2, H2, 'ffffff', p['w3']); room(LF, -17.2, -3.1, Y2, H2, 'ffffff', p['w3']); room(LF, -2.5, 10.1, Y2, H2, 'ffffff', p['w2']); room(LF, 10.7, 23.2, Y2, H2, 'ffffff', p['wall']); room(BK, -9.2, 9.2, Y2, H2, 'ffffff', p['wall']); room(RT, -23.2, -10.7, Y2, H2, 'ffffff', p['wall'])
    w((2.4, 17.2), (2.4, -10.4), Y2, H2, [(10.4, 13.6, 0, 8.4, 'door', W_), (19., 22.2, 0, 8.4, 'door', W_)], A, D_); w((-9.2, 2.8), (2.1, 2.8), Y2, H2, [], D_, C_); w((-9.2, -10.4), (9.2, -10.4), Y2, H2, [(12.6, 15.6, 0, 8.4, 'door', W_)], C_, B_); w((2.7, 8.6), (9.2, 8.6), Y2, H2, [(.3, 2.9, 0, 8.4, 'door', W_)], ('dfe9e6', PL), A)
    [sheer(r, FR.at(x, Y2+6.6, 0), 3.2, 5.6, p['cur'], 4.5) for x in (1.0, 6.2, -6.)]
    b = p['bed']; bedset(H, Frame((-5.4, Y2, 9.8), RY(pi/2)), w=6.6, l=7.6, acc=b[2], wood=W_, head=b[0], cover=b[1]); rug(r, O.at(-3., Y2+.02, 10.), 9., 10., *p['rug'], seed=8); r.mark('loot5', (-8., Y2+3.1, 14.4)); M_ = Frame((2.1, Y2, 15.2), RY(-pi/2)); r.box(M_.at(0, 1.5, .8), 3.2, 2.8, 1.4, .06, 'wood', W_, tex=MAH); s_(M_.at(0, 1.5, .8), 3.2, 3., 1.5); r.mark('loot1', M_([0, 3.3, .8])); gilt(r, M_.at(0, 6.2, 0), 2.6, 3.2, None) if False else r.ring(M_.at(0, 6.2, .05), 2.8, 3.4, .02, [(.24, 0), (.3, .16), (0, .2), (-.16, .1)], 'steel', '94733a', q=1, crease=25); r.flat(M_.at(0, 6.2, .06), 2.7, 3.3, 'poly', 'b9cdd4', dens=.7); chandelier(r, -3.4, 9.6, Y2+7.9, Y2+H2, 1.4, 6, 4.)
    wardrobe(H, Frame((-2.6, Y2, 3.1)), 7.4, h=8.6, col='efe8d8')
    # bath
    bathtub(H, Frame((7.2, Y2, 15.6)), 3.8); toilet(r, Frame((8.1, Y2, 11.2), RY(-pi/2))); s_(O.at(8.1, Y2+1.2, 11.2), 2., 2.4, 1.5); sinkunit(H, Frame((2.7, Y2, 13.4), RY(pi/2)), 3.4, col=W_); r.flat(UP(O.at(5.9, Y2+.01, 12.9)), 6.6, 8.4, 'poly', 'ffffff', tex=checker('f2eee4', '8fa6a0', 1.8), dens=1.); H.lamp(5.9, Y2+H2, 12.9, 30)
    # dressing room: rails of clothes, a round stool, a tall mirror
    for zz in (-9.4,):
        F_ = Frame((-3.5, Y2, -10.1)); r.block(F_.at(0, 4.4, .12), 10.8, 8.6, .2, 'wood', W_, tex=MAHV, skip='k', dens=.6); [r.block(F_.at(x, 4.4, .9), .2, 8.6, 1.8, 'wood', W_, skip='kb', dens=.6) for x in (-5.3, -1.8, 1.8, 5.3)]; [r.block(F_.at(0, y, .9), 10.8, .18, 1.8, 'wood', W_, skip='k', dens=.5) for y in (.3, 8.6)]; q = np.random.default_rng(3)
        for c0 in (-3.55, 0, 3.55):
            r.tube(np.array([F_([c0-1.6, 7.5, .9]), F_([c0+1.6, 7.5, .9])]), .07, 'steel', GOLD, n=6)
            for i in range(11): r.box(F_.at(c0-1.4+i*.28, 7.2-1.9, .95), .2, q.uniform(3.2, 4.4), 1.3, .06, 'poly', ['1d2230', '6e2330', 'd8cdb4', '2f4a45', '8a6a3a', 'f0ece2', '3a3f4a', 'a8553a'][q.integers(8)], q=2, tex='ph:Fabric066:1.2:0:0', dens=.8)
        s_(F_.at(0, 4.3, .9), 10.8, 8.6, 1.8)
    r.lathe(UPZ(O.at(-4., Y2, -3.4)), [(0, 1.5), (1.5, 1.5), (1.6, 1.2), (1.5, .3), (1.3, .2), (0, .2)], 'poly', p['sofa'], n=22, tex='ph:Fabric066:1.2:0:0'); s_(O.at(-4., Y2+.8, -3.4), 2.6, 1.6, 2.6); rug(r, O.at(-4., Y2+.02, -3.6), 8., 7., *p['rug'], seed=11); chandelier(r, -3.6, -3.6, Y2+7.9, Y2+H2, 1.2, 6, 4.)
    # study with the safe
    desk_ = O.at(-2.6, Y2, -17., RY(0)); r.box(desk_.at(0, 2.5, 0), 6.6, .28, 3., .08, 'wood', W_, tex=MAH); [r.box(desk_.at(s*2.2, 1.2, 0), 1.8, 2.4, 2.6, .06, 'wood', W_, tex=MAHV) for s in (-1, 1)]; s_(desk_.at(0, 1.3, 0), 6.4, 2.6, 2.8); r.mark('loot6', desk_([-.6, 3., .2])); r.lathe(UPZ(desk_.at(2.4, 2.64, -.5)), [(.5, 0), (.12, .14), (.1, 1.3), (.1, 1.5)], 'steel', GOLD, n=12); r.lathe(UPZ(desk_.at(2.4, 3.9, -.5)), [(.75, 0), (.36, .7)], 'poly', '1f5a44', n=18); r.P[-1]['em'] = np.array([.15, .4, .28]); r.globe(desk_([2.4, 4., -.5]), 'ffe0a8', 7., .2)
    with moved(H) as r: wing(H, r, desk_.at(0, 0, -3.2), col=p['sofa'], leg=W_) if True else None; rug(r, O.at(-2.6, Y2+.02, -16.8), 11., 9., *p['rug'], seed=12)
    r = H.i; [books(r, Frame((-9.2, 0, z), RY(pi/2)), 5.6, Y2, Y2+8.8, 31+int(-z), W_) for z in (-13.8, -19.9)]; [s_(O.at(-8.6, Y2+4.4, z), 1.2, 8.8, 5.6) for z in (-13.8, -19.9)]; r.mark('loot3', (-7.3, Y2+4.9, -13.8)) ; r.box(Frame((-8.1, Y2+4.1, -13.8), RY(pi/2)), 2.2, .14, 1.9, .03, 'wood', W_)
    gilt(r, BK.at(-2.6, Y2+6.4, 0), 5., 3.4, oil(p['pics'][0], 3)); [sheer(r, BK.at(x, Y2+6.6, 0), 3., 5.6, p['cur'], 3.5) for x in (4.6,)]; r.box(O.at(7.7, Y2+.55, -21.8), 2.8, 1.1, 2.4, .05, 'wood', W_, tex=MAH); s_(O.at(7.7, Y2+.55, -21.8), 2.8, 1.1, 2.4); r.mark('safe', (7.7, Y2+2.1, -21.8)); chandelier(r, -1., -16.8, Y2+7.8, Y2+H2, 1.6, 7, 4.5)
    H.lamp(4., Y2+H2, -4., 40, .7); H.lamp(4.2, Y2+H2, 5.6, 40, .7); [H.live(*q) for q in ((-3.6, Y1+7.5, 9.4), (-4.4, Y1+7.5, -4.2), (-1, Y1+7.5, -16.6), (5., Y1+8, 8), (-3.4, Y2+7, 9.6), (-3.6, Y2+7, -3.6), (-1, Y2+7, -16.8))]
    r.mark('in', (5.4, Y1+3., 14.), 0.); r.mark('hatch', (4.1, Y2+3., 6.4), 0.); r.mark('bed', (-5.4, Y2+3.4, 9.8)); r.mark('panel', (8.9, Y1+4.6, 16.4)); return H
def fruitbowl_(r, F): r.lathe(UPZ(F), [(0, .1), (.5, .12), (.8, .5), (.76, .5), (.48, .18), (0, .16)], 'poly', 'e9e0cc', n=20); [r.lathe(UPZ(F.at(.3*math.cos(a), .42, .3*math.sin(a))), [(0, -.2), (.2, -.05), (.2, .1), (0, .24)], 'poly', c, n=9) for a, c in ((0, 'c0392b'), (2.1, 'd98a2b'), (4.2, '7f9a3a'))]
if __name__ == '__main__':
    for k in WHO:
        H = town(k); V = [((1.2, 7., 15.4), (-8, 4.6, 5), 78), ((-1, 7., 16.2), (-7.6, 5, 4), 80), ((5.2, 6.8, 16.4), (5., 5, -4), 78), ((1., 7., .6), (-6., 4, -8), 78), ((7.6, 7.2, -11.4), (-4, 4, -21), 80), ((1.2, 20., 4.4), (-7, 16, 15), 80), ((1.4, 20., 1.6), (-5, 17, -9), 80), ((8., 20., -11.4), (-6, 16, -20), 80), ((-7.4, 20., -12.), (8, 15, -22), 80), ((4., 19.6, -9.6), (6., 15, 8), 78), ((3.4, 19.6, 9.4), (8, 15, 16), 84), ((5.4, 7, 2), (5.6, 5, 17), 78)]
        json.dump(dict(solids=[dict(p=q['p'], r=q['r'], s=q['s']) for q in H.o.solids], marks={**H.o.marks}), open(f'/home/claude/rooms/out/town_{k}_in.json', 'w')); print('solids', len(H.o.solids)); H.finish(V, [], dens=(14, 9), pages=(8, 2)); f = f'/home/claude/rooms/out/room_town_{k}.json'; d = json.load(open(f)); d['solids'] += [dict(p=q['p'], r=q['r'], s=q['s']) for q in H.o.solids if not (abs(q['p'][0]) > 9.5 or q['p'][2] > 17.5 or q['p'][2] < -23.5 or q['p'][1] > 24)]; json.dump(d, open(f, 'w')) # what stands in the rooms is solid only while they are there
