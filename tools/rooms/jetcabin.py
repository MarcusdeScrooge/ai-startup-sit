"""R178. The cabins of the four private jets, to be walked about in while the jet flies: python3 jetcabin.py honzajet|phenix|gulf|globe [--quick].
Frame of the jet: nose to -z, x to the right, y=0 the floor of the cabin, z=0 the seat of the pilot. What lies outside the windows is the world itself: the windows are holes."""
from solara import *
import fronts
from duplex import cushion
LE, LE2, CP, FA = 'ph:Leather026:.9:0:.1', 'ph:Leather011:1.:0:.1', 'ph:Carpet012:2.6:0:.15', 'ph:Fabric066:1.3:0:.05'; WN, OK_, MP = 'ph:Wood067:4:0:.35', 'ph:Planks037A:5:1.5708:.3', 'ph:Wood049:5:0:.3'
STY = { # wm widest half width, h height, wall and ceiling, leather, second leather, wood (colour, photo), metal, carpet, curtain of light
    'honzajet': dict(wm=4.3, h=7.1, wall='e4e6e8', ceil='f3f4f5', lea='d9d2c6', lea2='8e1f25', wood=('565a60', WN), met='c3c8cd', car='3c4047', floor=('2a2c30', None), pipe='a8242c', win=(1.05, .86), pitch=3.5, name='HJ-4'),
    'phenix': dict(wm=4.6, h=7.3, wall='ece4d6', ceil='f6f1e8', lea='e6d8c0', lea2='2c4a6b', wood=('93603a', WN), met='c8cdd2', car='33475e', floor=('7a5232', OK_), pipe='2c4a6b', win=(.92, 1.12), pitch=3.3, name='PHENIX 300'),
    'gulf': dict(wm=5.5, h=8.1, wall='ddd5c8', ceil='f4efe6', lea='a86a3c', lea2='26272b', wood=('4a3426', WN), met='c9a052', car='2b2c31', floor=('3b2a1e', OK_), pipe='d8b36a', win=(1.28, 1.0), pitch=3.7, name='GULFSTORM'),
    'globe': dict(wm=5.8, h=8.4, wall='f2eee6', ceil='faf8f3', lea='efe7d8', lea2='b9a58a', wood=('b08a5e', WN), met='c8b189', car='cfc4b2', floor=('c7a678', OK_), pipe='b08d4f', win=(1.1, 1.22), pitch=3.7, name='GLOBE 75')}
def emi(r, c, k, n=1):
    for p in r.P[-n:]: p['em'] = lin(hexc(c))*k
class Cabin:
    def __init__(s, name):
        s.q = STY[name]; q = s.q; s.r = Room('jetcab_'+name, eye=(0, 4, 10)); s.r.sky = (1.25, 1.33, 1.45); s.n = 0; s.cells = []; wm, h = q['wm'], q['h']; s.name = name
        P = np.array([(wm*.86, 0), (wm*.955, 1.3), (wm, 2.9), (wm*.965, 4.4), (wm*.86, 5.7), (wm*.66, h*.905), (wm*.36, h*.985), (0, h)]); s.cv = cr(P, 90); s.wf = wm*.86
        k = np.argmax(s.cv[:, 1] >= h*.9); s.ys, s.xs = s.cv[:, 1], s.cv[:, 0]
    def x(s, y): return np.interp(y, s.ys, s.xs)
    def strip(s, sg, y0, y1, z0, z1, mat, col, off=0., n=8, nz=2, **k): # a piece of the side wall between two heights
        Y = np.linspace(y0, y1, n); s.r.add(np.array([[[sg*(s.x(y)-off), y, z] for z in np.linspace(z0, z1, nz)] for y in Y]), mat, col, out=np.array([0, 3.2, (z0+z1)/2]), **k)
    def cell(s, sg, z0, z1, y0, y1, a, b, cy): # wall with one window: rings from the edge of the field to the oval, the reveal, a frame
        q = s.q; r = s.r; cz = (z0+z1)/2; hz = (z1-z0)/2; th = np.unique(np.r_[np.linspace(-pi, pi, 49), [math.atan2(e-cy, f*hz) for e in (y0, y1) for f in (-1, 1)]]); th[-1] = pi
        c, t = np.cos(th), np.sin(th); R_ = np.minimum(hz/np.maximum(np.abs(c), 1e-9), np.where(t > 0, y1-cy, cy-y0)/np.maximum(np.abs(t), 1e-9)); p = 2.5; ov = (np.abs(c/a)**p+np.abs(t/b)**p)**(-1/p)
        def at(rad, out_=0.): z, y = cz+c*rad, cy+t*rad; return np.stack([sg*(s.x(y)+out_), y, z], 1)
        e = np.array([0, cy, cz]); r.add(np.array([at(R_*(1-u)+ov*1.13*u) for u in (0, .35, .7, 1)]), 'poly', q['wall'], out=e, crease=60)
        r.add(np.array([at(ov*1.13), at(ov*1.1, -.07), at(ov*1.02, -.06), at(ov, .02)]), 'poly', 'f7f5f0', out=e, crease=50, dens=1.1); r.add(np.array([at(ov, .02), at(ov*.93, .42)]), 'poly', 'f2f0ea', out=np.array([0, cy, cz]), crease=60, dens=.8); G = at(ov*1.16, -.02); r.tube(np.concatenate([G[:-1], G[:1]]), .035, 'steel', q['met'], n=5, dens=.6)
    def shell(s, z0, z1, wins=True, sides=(-1, 1), floor=None, dado=True, light=True): # one zone of the tube
        r, q = s.r, s.q; h = q['h']; L = z1-z0; zc = (z0+z1)/2; yd = 2.15; yt = 5.75 if q['wm'] > 5 else 5.25; w = s.wf; col, tx = floor or (q['car'], CP); nz = max(2, int(L/6)+1)
        r.flat(UP(O.at(0, 0, zc)), 2*w, L, 'poly', col, tex=tx, dens=1.1); a, b = q['win']; n = max(1, int(round(L/q['pitch']))); Z = np.linspace(z0, z1, n+1)
        for sg in (-1, 1):
            s.strip(sg, 0, yd, z0, z1, 'poly', q['lea2'] if dado else q['wall'], .1, 6, nz, tex=LE); r.add(np.array([[[sg*(s.x(yd)-.34), yd+.02, z] for z in (z0, z1)], [[sg*(s.x(yd)+.02), yd+.02, z] for z in (z0, z1)]]), 'wood', q['wood'][0], tex=q['wood'][1], out=O([0, 99, zc]), dens=1.2)
            r.add(np.array([[[sg*(s.x(yd)-.34), yd-.16, z] for z in (z0, z1)], [[sg*(s.x(yd)-.34), yd+.02, z] for z in (z0, z1)]]), 'wood', q['wood'][0], tex=q['wood'][1], out=O([0, yd, zc]), dens=1.); r.tube(np.array([[sg*(s.x(yd)-.33), yd-.2, z0], [sg*(s.x(yd)-.33), yd-.2, z1]]), .035, 'steel', q['met'], n=5, dens=.5, round=False)
            if sg in sides and wins:
                for i in range(n): s.cell(sg, Z[i], Z[i+1], yd, yt, a, b, 3.95 if yt > 5.5 else 3.72)
            else: s.strip(sg, yd, yt, z0, z1, 'poly', q['wall'], 0, 8, nz)
            # over the windows: a long box with a line of light that washes the ceiling
            xa = s.x(yt); r.add(np.array([[[sg*(s.x(yt)+.0), yt, z] for z in (z0, z1)], [[sg*(xa-.62), yt+.1, z] for z in (z0, z1)], [[sg*(xa-.78), yt+.34, z] for z in (z0, z1)], [[sg*(xa-.74), yt+.5, z] for z in (z0, z1)]]), 'poly', q['ceil'], out=O([0, 2, zc]), crease=50, dens=.9)
            r.tube(np.array([[sg*(xa-.79), yt+.36, z0], [sg*(xa-.79), yt+.36, z1]]), .035, 'steel', q['met'], n=5, dens=.5, round=False)
            if light: Lg = Frame((sg*(xa-.45), yt+.52, zc), np.stack([np.array([0, 0, 1.]), np.array([sg*.5, 0, 0.]), np.array([-sg*.25, 1., 0])/1.031], 1)); r.panel(Lg, L-.1, .2, 'ffe9cc', 11.)
            s.strip(sg, yt+.45, h*.985, z0, z1, 'poly', q['ceil'], 0, 9, nz, dens=.8)
        xt = s.x(h*.985); r.add(np.array([[[x, h*.985 if abs(x) > xt*.6 else h*.985+.1, z] for z in (z0, z1)] for x in (-xt, -xt*.62, -xt*.58, xt*.58, xt*.62, xt)]), 'poly', q['ceil'], out=O([0, 0, zc]), crease=30, dens=.8)
        if light: r.panel(Frame((0, h*.985+.04, zc), RX(pi/2)), xt*1.0, max(1.5, L-4.5), 'fff1e0', 1.5, show=False)
        for i in range(max(1, int(L/4.4))): z = z0+(i+.5)*L/max(1, int(L/4.4)); r.lathe(Frame((0, h*.985+.09, z), RX(pi/2)), [(.3, 0), (.3, .06), (.21, .07), (.2, 0)], 'steel', q['met'], n=18, dens=.8); r.flat(Frame((0, h*.985+.07, z), RX(pi/2)), .3, .3, 'poly', 'ffffff'); emi(r, 'fff0dc', 1.6); r.spot((0, h-.1, z), (0, 0, z), 'ffe6c8', 15, 52, .7, .12)
    def door(s, z, w=3., h=6.45, wood=True, t=.34, leaf=False): # a wall across with a doorway
        r, q = s.r, s.q; h = min(h, q['h']-.55); C_ = [(s.x(y), y) for y in np.linspace(0, q['h']*.985, 26)]; C_ = [(x, y) for x, y in C_]; prof = [(w/2, 0)]+C_+[(-x, y) for x, y in C_[::-1]]+[(-w/2, 0), (-w/2, h-.5), (-w/2+.15, h-.15), (-w/2+.5, h), (w/2-.5, h), (w/2-.15, h-.15), (w/2, h-.5)]
        col, tx = q['wood'] if wood else (q['wall'], None); T = earcut([tuple(p) for p in prof]); [r.solidpoly(Frame((0, 0, z), RY(a)).at(0, 0, 0), T, [prof], t/2, 'wood' if wood else 'poly', col, tex=tx, dens=1.) for a in (0, pi)]
        xt = s.x(q['h']*.985)*.6; r.block(O.at(0, q['h']*.985+.05, z), 2*xt, .14, t, 'wood' if wood else 'poly', col, skip='tblr', dens=.8)
        P_ = np.array([(-w/2, 0), (-w/2, h-.5), (-w/2+.15, h-.15), (-w/2+.5, h), (w/2-.5, h), (w/2-.15, h-.15), (w/2, h-.5), (w/2, 0)]); [r.tube(np.c_[P_*[1, 1], np.full(len(P_), z+e*(t/2+.02))], .05, 'steel', q['met'], n=6, dens=.6, round=False) for e in (-1, 1)]
        if leaf:
            D0 = Frame((0, 0, z), RY(pi)); r.flat(D0.at(0, h/2, .02), w, h, 'wood', col, tex=tx, dens=1.1); r.ring(D0.at(0, h/2, .03), w-.7, h-.9, .1, [(0, -.02), (0, .05), (-.07, .05), (-.07, -.02)], 'steel', q['met'], q=2, dens=.7); r.tube(np.array([D0([w/2-.5, 2.9, .02]), D0([w/2-.5, 2.9, .3]), D0([w/2-1.05, 2.9, .3])]), .05, 'steel', q['met'], n=7); r.solid(O.at(0, 3.5, z), 2*q['wm'], 7, .7)
        else: [r.solid(O.at(e*(q['wm']+w/2)/2, 3.5, z), q['wm']-w/2, 7, .6) for e in (-1, 1)]
    def seat(s, F, yaw, col=None, w=2.35, mark=True, back=3.15): # an armchair on a turning foot, looks along +z of F
        r, q = s.r, s.q; c = col or q['lea']; c2 = q['lea2']; F = Frame(F.p, F.R @ RY(yaw))
        r.lathe(UPZ(F.at(0, .0, 0)), [(.95, 0), (.95, .07), (.9, .1), (.52, .14), (.46, .6), (0, .6)], 'steel', q['met'], n=22, dens=.9); r.box(F.at(0, .98, 0), w*.9, .62, 2.3, .16, 'poly', c2, tex=LE, q=2)
        r.box(F.at(0, 1.5, .16), w-.62, .56, 2.35, .22, 'poly', c, tex=LE, q=3, skip='b'); B = F.at(0, 1.45, -.92, RX(-.16)); r.box(B.at(0, back/2, -.05), w-.16, back, .6, .26, 'poly', c2, tex=LE, q=3); r.box(B.at(0, back*.46, .24), w-.66, back*.82, .36, .17, 'poly', c, tex=LE, q=3)
        for i in range(1, 4): r.tube(np.array([B([-(w-.9)/2, back*(.16+.15*i), .43]), B([0, back*(.16+.15*i), .435]), B([(w-.9)/2, back*(.16+.15*i), .43])]), .018, 'poly', q['pipe'], n=4, dens=.6)
        r.box(B.at(0, back-.28, .34), w-.86, .8, .42, .19, 'poly', c, tex=LE, q=2); r.box(B.at(0, back-.3, .4), w-1.05, .62, .34, .15, 'poly', 'f4f1ea', tex=FA, q=2)
        for e in (-1, 1):
            A_ = F.at(e*(w/2-.16), 0, 0); r.box(A_.at(0, 1.42, .05), .34, 1.3, 2.2, .14, 'poly', c2, tex=LE, q=2); r.box(A_.at(0, 2.14, .08), .44, .3, 2.25, .13, 'poly', c, tex=LE, q=2); r.box(A_.at(0, 2.29, .3), .26, .06, 1.25, .025, 'wood', q['wood'][0], tex=q['wood'][1])
            r.tube(np.array([A_([e*.18, 1.05, -.95]), A_([e*.18, 1.05, 1.1])]), .025, 'steel', q['met'], n=5, dens=.5, round=False)
        r.solid(F.at(0, 1.6, -.1), w+.1, 3.2, 2.5)
        if mark: s.n += 1; a = math.atan2(F.R[0, 2], F.R[2, 2]); r.mark(f'seat{s.n}', F([0, 1.76, .2]), a)
    def table(s, F, w, d, h=2.55, wall=0, things=0): # a table from the wall, edge of metal
        r, q = s.r, s.q; r.box(F.at(0, h, 0), w, .16, d, .07, 'wood', q['wood'][0], tex=q['wood'][1], q=3, dens=1.5); r.ring(Frame(F([0, h, 0]), F.R @ RX(-pi/2)), w+.02, d+.02, .08, [(0, -.045), (.03, 0), (0, .045)], 'steel', q['met'], q=2, dens=.8); r.box(F.at(wall*(w/2-.35), h/2, 0), .28, h, d*.42, .07, 'steel', q['met'], q=2, skip='tb'); r.solid(F.at(0, h/2, 0), w, h, d)
        T = F.at(0, h+.08, 0)
        if things: cup(r, T.at(-.5, 0, .55)); cup(r, T.at(.45, 0, -.6)); tablet(r, T.at(.3, 0, .35, RY(.5)))
        if things == 2: orchid(r, T.at(wall*w*.3, 0, 0))
        if things == 3: bowl(r, T.at(0, 0, 0))
def cup(r, F, col='fbfaf6'): r.lathe(UPZ(F), [(0, .01), (.27, .01), (.3, .04), (.14, .04), (.13, .08), (.19, .3), (.17, .3), (.12, .12), (0, .1)], 'poly', col, n=14, dens=1.4)
def glass_(r, F): r.lathe(UPZ(F), [(0, 0), (.13, 0), (.15, .5), (.135, .5), (.12, .06)], 'steel', 'cfdde2', n=12, dens=.8)
def tablet(r, F): r.box(F.at(0, .03, 0), .62, .05, .86, .02, 'steel', '1b1c1f', q=1); r.flat(UP(F.at(0, .058, 0)), .54, .76, 'poly', '9fc4dc', tex=word(216, 304, '0d2436', [('CAYO', 108, 90, 56, 'e8f4ff', 'Jost:Bold'), ('SOLARA', 108, 150, 46, '7cd0e8', 'Jost:Bold')])); emi(r, '5a90b0', .25)
def orchid(r, F):
    r.lathe(UPZ(F), [(0, 0), (.26, 0), (.32, .2), (.28, .42), (.22, .42), (.2, .36), (0, .36)], 'poly', 'f4f1ea', n=16, dens=1.2); g = np.random.default_rng(5)
    for a in (.4, 2.4, 4.4): c, t = math.cos(a), math.sin(a); r.add(np.array([[F([c*u*.9-t*v*.12*math.sin(u*pi), .4+.25*math.sin(u*2.6), t*u*.9+c*v*.12*math.sin(u*pi)]) for v in (-1, 0, 1)] for u in np.linspace(0, 1, 6)]), 'poly', '3f6a35', out=F([0, 9, 0]), dens=1.)
    for k in (-1, 1):
        P = np.array([F([k*.02, .4, 0]), F([k*.1, 1.1, .03]), F([k*.38, 1.7, .05]), F([k*.8, 1.8, .06])]); r.tube(P, .02, 'poly', '5a7a3a', n=5, dens=.6); C_ = cr(P, 12)
        for i in range(5, 12): c = Frame(C_[i]+g.normal(0, .03, 3)); r.box(c.at(0, -.03, .05, RZ(i*1.3)), .3, .24, .05, .02, 'poly', 'f8eef4', q=1); r.box(c.at(0, -.03, .08), .08, .08, .06, .02, 'poly', 'c44a86', q=1)
def bowl(r, F):
    r.lathe(UPZ(F), [(0, .02), (.3, .02), (.62, .3), (.66, .3), (.34, 0), (0, 0)], 'poly', 'f4f1ea', n=20, dens=1.2)
    for i, (x, z, y, c) in enumerate(((-.2, .1, .3, 'd8442f'), (.2, .14, .3, 'e8a22a'), (0, -.22, .3, '7aa63a'), (.03, .03, .5, 'e8a22a'), (-.3, -.16, .34, '8a2f5a'), (.32, -.12, .34, 'd8442f'))): r.lathe(UPZ(F.at(x, y-.18, z)), [(0, 0), (.13, .04), (.18, .17), (.13, .31), (0, .33)], 'poly', c, n=12, dens=1.)
def pfd(kind): # the screens in front of the pilots
    W, H = 460, 330; Y, X = np.mgrid[0:H, 0:W].astype(np.float32); im = np.zeros((H, W, 3), np.float32)+.02
    def line(a, b, c, t=2): cv2.line(im, tuple(int(v) for v in a), tuple(int(v) for v in b), tuple(c), t, cv2.LINE_AA)
    def txt(im_, t, p_, _f, sc_, c_, th_, _a): m = np.zeros((H, W), np.uint8); cv2.putText(m, t, p_, 0, sc_, 255, th_, cv2.LINE_AA); a_ = (m/255.)[..., None]; im_[:] = im_*(1-a_)+np.array(c_)*a_
    wt, gr, mg, cy, am = (.95, .97, 1.), (.25, .95, .45), (.95, .35, .9), (.3, .85, .95), (1., .75, .2)
    if kind == 'pfd':
        h = H*.52+(X-W/2)*.06; im[:] = np.where((Y < h)[..., None], np.array([.10, .36, .78]), np.array([.42, .25, .10])); line((0, H*.52-W*.03), (W, H*.52+W*.03), wt, 2)
        for k in range(-4, 5):
            if k: L = 34 if k % 2 == 0 else 18; y = H*.52+k*26; line((W/2-L, y-L*.06), (W/2+L, y+L*.06), wt, 1)
        line((W/2-70, H*.52), (W/2-26, H*.52), am, 5); line((W/2+26, H*.52), (W/2+70, H*.52), am, 5); cv2.circle(im, (W//2, int(H*.52)), 4, am, -1)
        for x0 in (0, W-72): im[:, x0:x0+72] = im[:, x0:x0+72]*.25
        for i in range(9): y = 22+i*36; line((58, y), (72, y), wt, 1); line((W-72, y), (W-58, y), wt, 1); txt(im, str(480-i*20), (12, y+6), 0, .48, wt, 1, cv2.LINE_AA); txt(im, str(2400-i*100), (W-54, y+6), 0, .44, wt, 1, cv2.LINE_AA)
        im[H-44:, 110:W-110] = .06; txt(im, 'HDG 092', (W//2-48, H-16), 0, .6, mg, 1, cv2.LINE_AA)
    elif kind == 'map':
        c = (W//2, int(H*.82)); [cv2.ellipse(im, c, (k, k), 0, 200, 340, wt if k == 210 else (.4, .45, .5), 2 if k == 210 else 1, cv2.LINE_AA) for k in (70, 140, 210)]
        line(c, (W*.56, H*.45), mg, 3); line((W*.56, H*.45), (W*.72, H*.12), mg, 3); [txt(im, t, (int(x), int(y)), 0, .5, cy, 1, cv2.LINE_AA) for t, x, y in (('LIBERTY', W*.1, H*.7), ('REEF2', W*.6, H*.47), ('SOLARA', W*.75, H*.14))]
        g = np.random.default_rng(3); [cv2.circle(im, (int(g.uniform(30, W-30)), int(g.uniform(20, H*.6))), 3, gr, 1, cv2.LINE_AA) for _ in range(14)]; cv2.fillPoly(im, [np.array([[c[0], c[1]-16], [c[0]-11, c[1]+12], [c[0]+11, c[1]+12]])], wt)
    else:
        for i in range(2):
            for j, v in enumerate((.72, .55)): cx, cy_ = 92+i*150, 84+j*130; cv2.ellipse(im, (cx, cy_), (48, 48), 0, 150, 390, (.4, .45, .5), 3, cv2.LINE_AA); cv2.ellipse(im, (cx, cy_), (48, 48), 0, 150, 150+240*v, gr, 5, cv2.LINE_AA); txt(im, '%.1f' % (v*100), (cx-26, cy_+8), 0, .6, wt, 1, cv2.LINE_AA)
        for k, t in enumerate(('FUEL  6420', 'CAB  4000', 'FLAPS  UP', 'GEAR  UP', 'AP  ON')): txt(im, t, (320, 60+k*48), 0, .5, gr if k > 2 else wt, 1, cv2.LINE_AA)
    return np.clip(im, 0, 1)
def cockpit(s, zb): # z=0: where the pilots sit; zb: the wall behind them
    r, q = s.r, s.q; h = q['h']; zf = -3.9; DK_, DK2 = '2c2f34', '1b1d20'; k = .80
    def sc(z): return k+(1-k)*np.clip((z-zf)/(zb-zf), 0, 1)**.7
    def front(y): return zf-.5+1.9*np.clip((y-3.4)/2.8, 0, 1.3)
    def patch(sg, y0, y1, u0, u1, mat, col, n=7, m=7, **kk): r.add(np.array([[[sg*s.x(y)*sc(front(y)+(zb-front(y))*u), y, front(y)+(zb-front(y))*u] for u in np.linspace(u0, u1, m)] for y in np.linspace(y0, y1, n)]), mat, col, out=np.array([0, 3.5, zb]), **kk)
    r.flat(UP(O.at(0, .02, (zf+zb)/2)), 2*s.wf, zb-zf+1, 'poly', DK_, tex=CP, dens=1.); yt = 5.9 if h > 7.5 else 5.5
    for sg in (-1, 1):
        patch(sg, 0, 3.3, 0, 1, 'poly', DK_, tex=LE); patch(sg, yt, h*.985, 0, 1, 'poly', 'd5d8da', dens=.8); patch(sg, 3.3, yt, 0, .07, 'poly', DK_, m=2); patch(sg, 3.3, yt, .56, 1, 'poly', 'c9ccd0', dens=.9, m=4); patch(sg, 3.3, yt, .30, .335, 'poly', DK_, m=2)
        P = [np.array([sg*(s.x(y)*sc(front(y)+(zb-front(y))*u)-.03), y, front(y)+(zb-front(y))*u]) for y, u in ((3.32, .07), (3.32, .56), (yt, .56), (yt, .07), (3.32, .07))]; r.tube(np.array(P), .06, 'poly', DK2, n=6, dens=.6, round=False); r.box(O.at(sg*(s.x(2.7)*.9-.5), 2.7, .4), .8, .5, 3.4, .12, 'poly', DK2, tex=LE, q=2)
    xt = s.x(h*.985); zt = front(h); r.flat(DN(O.at(0, h*.985, (zt+zb)/2)), 2*xt, zb-zt, 'poly', 'd5d8da', dens=.8); xa = lambda y: s.x(y)*sc(front(y)) # the header over the panes, posts between them
    r.add(np.array([[[x, y, front(y)] for x in np.linspace(-xa(y), xa(y), 9)] for y in np.linspace(yt, h*.985, 7)]), 'poly', 'd5d8da', out=np.array([0, 4., 9.]), dens=.8); [r.tube(np.array([[x*xa(3.3), 3.3, front(3.3)], [x*xa(yt), yt, front(yt)]]), .11 if x else .13, 'poly', DK2, n=8, dens=.7, round=False) for x in (-.98, 0, .98)]
    # the board: a shade, three screens, switches; the pedestal with the levers
    W = 2*s.x(3)*k; r.box(O.at(0, 3.36, zf+.55), W-.1, .3, 2.1, .13, 'poly', DK2, tex=LE, q=3); D_ = O.at(0, 2.45, zf+1.05, RX(-.2)); r.box(D_, W-.25, 1.75, .5, .08, 'poly', DK_, q=2); r.solid(O.at(0, 1.7, zf+.4), 2*q['wm'], 3.4, 2.6); r.block(O.at(0, .8, zf+.9), W, 1.7, .5, 'poly', DK2, skip='kb')
    sw = min(1.7, W*.23)
    for x, kd in ((-W*.315, 'pfd'), (0, 'eng'), (W*.315, 'pfd')): r.box(D_.at(x, .1, .27), sw+.2, 1.3, .1, .05, 'poly', DK2, q=2); r.flat(D_.at(x, .1, .325), sw, 1.14, 'poly', 'ffffff', tex=image(pfd(kd)), dens=3.); r.P[-1]['emt'] = 1.6
    for e in (-1, 1): r.box(D_.at(e*W*.157, .1, .27), sw*.72, 1.1, .1, .05, 'poly', DK2, q=2); r.flat(D_.at(e*W*.157, .1, .325), sw*.62, .96, 'poly', 'ffffff', tex=image(pfd('map')), dens=3.); r.P[-1]['emt'] = 1.5
    g = np.random.default_rng(4); [r.lathe(Frame(D_([x, -.68, .25]), D_.R), [(.055, 0), (.05, .08), (0, .08)], 'steel', 'c9ccd0', n=7, dens=.5) for x in np.linspace(-W*.42, W*.42, 22)]; K_ = O.at(0, 0, zf+2.55); r.box(K_.at(0, 1.05, .2), 1.15, 2.1, 2.9, .1, 'poly', DK_, q=2, skip='b'); r.box(K_.at(0, 2.13, .2), 1.0, .1, 2.7, .04, 'poly', DK2, q=1); r.solid(K_.at(0, 1., .2), 1.1, 2., 2.9)
    for e in (-1, 1): r.tube(np.array([K_([e*.13, 2.15, -.3]), K_([e*.13, 2.55, -.1]), K_([e*.13, 2.9, .12])]), .05, 'steel', 'c9ccd0', n=6); r.box(K_.at(e*.13, 2.95, .16), .22, .2, .3, .08, 'poly', DK2, q=2)
    r.flat(UP(K_.at(0, 2.19, .95)), .76, .8, 'poly', 'ffffff', tex=image(pfd('eng')), dens=2.4); r.P[-1]['emt'] = 1.1; r.box(O.at(0, h-.55, -.9), 1.9, .28, 2.2, .1, 'poly', DK2, q=2); [r.box(O.at(x, h-.72, z), .12, .08, .12, .02, 'poly', c, q=1) for x in np.linspace(-.7, .7, 6) for z, c in zip(np.linspace(-1.75, -.1, 6), ('c9ccd0', '7cf0a8', 'c9ccd0', 'ffbd59', 'c9ccd0', 'c9ccd0'))]
    for e, nm in ((-1, 'pilot'), (1, 'copilot')): # the two seats look ahead: turned with the nose
        s.seat(O.at(e*q['wm']*.42, 0, .2), pi, '3a3d42', 1.95, False, 3.0); r.mark(nm, (e*q['wm']*.42, 1.76, 0), pi); C_ = O.at(e*q['wm']*.42, 0, zf+1.55); r.tube(np.array([C_([0, 2.3, -.1]), C_([0, 2.35, .7])]), .07, 'steel', '2a2c30', n=8); r.ring(C_.at(0, 2.4, .78), 1.05, .62, .2, [(0, -.06), (.07, 0), (0, .06), (-.07, 0)], 'poly', DK2, q=3)
    r.spot((0, h-.4, 1.2), (0, 2, -2.2), 'ffe8cc', 13, 58, .7); r.globe((0, 4.6, .9), 'ffe8cc', 1.1, .15)
def galley(s, z0, z1, sg=1): # cupboards, a counter of stone, a lit niche
    r, q = s.r, s.q; L = z1-z0; zc = (z0+z1)/2; F = Frame((sg*(s.x(1.)-.02), 0, zc), RY(-sg*pi/2)); col, tx = q['wood']; n = max(2, int(L/1.55)); d = 1.9; mar = 'ph:Marble012:5:0:.6' if s.name in ('globe', 'phenix') else 'ph:Marble006:5:0:.6'; stone = 'f1ece2' if s.name in ('globe', 'phenix') else '3a3a3d'
    r.block(F.at(0, 1.45, d/2), L, 2.9, d, 'wood', col, skip='kbt', tex=tx, dens=1.); [(r.box(F.at(-L/2+(i+.5)*L/n, 1.5, d+.03), L/n-.1, 2.6, .08, .03, 'wood', col, tex=tx), r.tube(np.array([F([-L/2+(i+.5)*L/n-.3, 2.55, d+.14]), F([-L/2+(i+.5)*L/n+.3, 2.55, d+.14])]), .035, 'steel', q['met'], n=6)) for i in range(n)]
    r.box(F.at(0, 2.98, d/2+.05), L, .16, d+.14, .04, 'poly', stone, tex=mar, dens=1.3); r.flat(F.at(0, 3.75, .42), L, 1.5, 'poly', stone, tex=mar, dens=1.); r.block(F.at(0, 5.4, .95), L, 1.7, 1.5, 'wood', col, skip='kt', tex=tx, dens=1.); r.panel(DN(F.at(0, 4.53, .95)), L-.4, .16, 'ffe2b4', 11)
    for i in range(n): r.ring(F.at(-L/2+(i+.5)*L/n, 5.4, 1.71), L/n-.24, 1.4, .05, [(0, -.01), (0, .03), (-.04, .03), (-.04, -.01)], 'steel', q['met'], q=1, dens=.6)
    M = F.at(-L*.28, 3.06, .95); r.box(M.at(0, .5, 0), .95, 1., .95, .09, 'steel', '2a2c30', q=2); r.box(M.at(0, .74, .5), .7, .34, .1, .03, 'steel', 'c9ccd0', q=1); r.flat(M.at(0, .76, .56), .4, .16, 'poly', '9fe0ff'); emi(r, '7ccfff', .5); r.tube(np.array([M([0, .52, .5]), M([0, .42, .56])]), .05, 'steel', 'c9ccd0', n=6); cup(r, M.at(0, 0, .56)); [cup(r, F.at(-L*.28+.85+i*.36, 3.06, 1.1+(i % 2)*.3)) for i in range(3)]; [glass_(r, F.at(L*.08+i*.34, 3.06, .8+(i % 2)*.32)) for i in range(5)]
    J = F.at(L*.36, 3.06, 1.05); r.lathe(UPZ(J), [(0, 0), (.24, 0), (.27, .3), (.2, .7), (.14, .95), (.2, 1.15), (.17, 1.15), (.1, .95), (0, .5)], 'steel', 'd5e4e8', n=16); bowl(r, F.at(L*.1, 3.06, 1.5)) if L > 6 else None; r.solid(F.at(0, 1.5, d/2), L, 3, d+.1); r.solid(F.at(0, 5.4, .9), L, 1.7, 1.7)
def entry(s, zc, sg=-1): # the door of the jet with its little window
    r, q = s.r, s.q; w, h = 3.2, 6.1; Y = np.linspace(.05, h, 12); off = .13; r.add(np.array([[[sg*(s.x(y)-off), y, zc+z] for z in (-w/2, w/2)] for y in Y]), 'poly', q['ceil'], out=O([0, 3, zc]), dens=1.); E = [[sg*(s.x(y)-off-.03), y, zc-w/2] for y in Y]+[[sg*(s.x(y)-off-.03), y, zc+w/2] for y in Y[::-1]]; r.tube(np.array(E), .06, 'steel', q['met'], n=6, dens=.6)
    th = np.linspace(0, 2*pi, 25); O_ = lambda a, b, d: np.stack([sg*(s.x(4.3+b*np.sin(th))-off-d), 4.3+b*np.sin(th), zc+a*np.cos(th)], 1); r.tube(O_(.62, .8, .03), .07, 'steel', q['met'], n=6); r.add(np.array([O_(.6, .78, .025), O_(.01, .01, .025)]), 'poly', 'bfe0f4', out=O([0, 4, zc]), dens=1.); emi(r, 'bfe0f4', .75)
    x = sg*(s.x(2.7)-off-.2); r.tube(np.array([[x, 2.7, zc+.5], [x-sg*.12, 2.7, zc+.5], [x-sg*.12, 2.7, zc+1.25], [x, 2.7, zc+1.25]]), .06, 'steel', 'd8442f', n=7); r.letters(Frame((sg*(s.x(5.62)-off-.09), 5.62, zc), RY(-sg*pi/2)), 'EXIT', 'Jost:Bold', .36, .03, 'poly', '2fae5a', dens=1.2); emi(r, '3fe07a', 1.2); r.mark('door', (sg*(s.wf-1.3), 0, zc), -sg*pi/2); r.flat(UP(O.at(sg*(s.wf-1.5), .03, zc)), 2.4, 3., 'poly', q['lea2'], tex=CP, dens=1.)
def club(s, z0, z1, sides=(-1, 1), things=2): # two and two, a table between them
    q = s.q; zc = (z0+z1)/2; x = s.x(1.5)-.42-1.2; g = (z1-z0)/2-1.55
    for i, sg in enumerate(sides): s.seat(O.at(sg*x, 0, zc-g), 0.); s.seat(O.at(sg*x, 0, zc+g), pi); s.table(O.at(sg*(x+.18), 0, zc), 2.5, 2.1, wall=sg, things=things if i == 0 else 3)
def single(s, z, sides=(-1, 1), yaw=pi):
    for sg in sides: s.seat(O.at(sg*(s.x(1.5)-.42-1.2), 0, z), yaw)
def sofa(s, z0, z1, sg=-1): # along the wall
    r, q = s.r, s.q; L = z1-z0; F = Frame((sg*(s.x(1.3)-.12), 0, (z0+z1)/2), RY(-sg*pi/2)); c, c2 = q['lea'], q['lea2']; n = int(L/2.5); w = (L-1.)/n; r.box(F.at(0, .62, 1.55), L, .95, 2.9, .16, 'poly', c2, tex=LE, q=2, skip='b'); r.block(F.at(0, .1, 1.5), L-.3, .16, 2.6, 'steel', q['met'], skip='tb')
    for i in range(n): x = -L/2+.5+(i+.5)*w; r.box(F.at(x, 1.36, 1.72), w-.04, .62, 2.5, .22, 'poly', c, tex=LE, q=3); B = F.at(x, 1.5, .55, RX(-.2)); r.box(B.at(0, .95, .12), w-.04, 2., .66, .26, 'poly', c, tex=LE, q=3); s.n += 1; r.mark(f'seat{s.n}', F([x, 1.62, 1.85]), -sg*pi/2)
    for e in (-1, 1): r.box(F.at(e*(L/2-.25), 1.55, 1.6), .5, 1.5, 2.9, .2, 'poly', c2, tex=LE, q=2)
    cushion(r, F.at(-L/2+1.1, 2.2, 1.35, RX(-.3) @ RY(.25)), q['pipe']); cushion(r, F.at(L/2-1.15, 2.2, 1.35, RX(-.3) @ RY(-.3)), q['lea2'] if s.name != 'globe' else 'd8cbb4'); r.solid(F.at(0, 1.3, 1.5), L, 2.6, 3.)
def credenza(s, z0, z1, sg=1, screen=4.8): # a low cupboard, over it the big screen
    r, q = s.r, s.q; L = z1-z0; F = Frame((sg*(s.x(1.2)-.08), 0, (z0+z1)/2), RY(-sg*pi/2)); col, tx = q['wood']; r.box(F.at(0, 1.35, .95), L-.4, 2.5, 1.7, .05, 'wood', col, tex=tx); n = max(2, int(L/2.4)); [r.box(F.at(-L/2+.2+(i+.5)*(L-.4)/n, 1.35, 1.82), (L-.4)/n-.1, 2.2, .07, .02, 'wood', col, tex=tx) for i in range(n)]; r.box(F.at(0, 2.66, .95), L-.3, .12, 1.8, .03, 'poly', 'f1ece2' if s.name == 'globe' else '2c2c2f', tex='ph:Marble012:5:0:.6'); r.solid(F.at(0, 1.4, .95), L-.3, 2.8, 1.9)
    r.tube(np.array([F([-L/2+.3, .2, 1.84]), F([L/2-.3, .2, 1.84])]), .03, 'steel', q['met'], n=5)
    if screen: h_ = screen*.54; G = F.at(0, 2.95+h_/2, .62); r.box(G, screen+.22, h_+.22, .2, .05, 'steel', '17181a', q=2); r.mark('tv', G([0, 0, .12]), math.atan2(G.R[0, 2], G.R[2, 2])); r.mark('tvsize', (screen, h_, 0), 0)
    orchid(r, F.at(-L/2+.9, 2.72, .9)); g = np.random.default_rng(8); [r.box(F.at(L/2-.8-i*.2, 3.15, .7), .17, .86+.1*(i % 3), .7, .02, 'poly', ['7a2e2a', 'e8dcc2', '2c4a6b', 'c9a052', '3f4a3a'][i % 5], q=1) for i in range(6)]
def conference(s, z0, z1, sg=1): # a big table for four, two beside each other
    q = s.q; zc = (z0+z1)/2; g = (z1-z0)/2-1.45; xo = s.x(1.5)-.4-1.1
    for x in (xo, xo-2.35): s.seat(O.at(sg*x, 0, zc-g), 0., w=2.15); s.seat(O.at(sg*x, 0, zc+g), pi, w=2.15)
    s.table(O.at(sg*(xo-1.1), 0, zc), 4.9, 2.5, wall=sg, things=3); tablet(s.r, O.at(sg*xo, 2.63, zc-.6, RY(pi))); cup(s.r, O.at(sg*(xo-2.3), 2.63, zc+.6))
def bedroom(s, z0, z1, sg=1): # the bed across, its head at the wall
    r, q = s.r, s.q; w, l = 6.4, 2*s.wf-3.1; xh = sg*(s.x(1.6)-.1); zc = z1-w/2-.5; F = Frame((xh, 0, zc), RY(-sg*pi/2)); r.box(F.at(0, .6, l/2), w, 1.1, l, .12, 'wood', q['wood'][0], tex=q['wood'][1], q=2, skip='b'); r.box(F.at(0, 1.45, l/2), w-.25, .8, l-.2, .26, 'poly', 'f4f1ea', tex=FA, q=3)
    r.box(F.at(0, 1.62, l*.62), w-.08, .7, l*.72, .24, 'poly', q['lea2'] if s.name == 'gulf' else 'e4d9c6', tex=FA, q=3); r.box(F.at(0, 1.72, l*.34), w-.06, .62, .9, .2, 'poly', 'f7f5ef', tex=FA, q=2); r.box(F.at(0, 1.74, l*.78), w-.02, .62, 1.5, .2, 'poly', q['pipe'], tex=FA, q=2)
    for e in (-1, 1): r.box(F.at(e*w*.24, 2.15, .95, RX(-.5)), 2.6, .62, 1.5, .28, 'poly', 'fbfaf6', tex=FA, q=3); cushion(r, F.at(e*w*.22, 2.3, 1.75, RX(-.45)), q['lea'])
    for i in range(6): r.box(F.at(-w/2+(i+.5)*w/6, 2.3, .16), w/6-.03, 2.9, .4, .14, 'poly', q['lea'], tex=LE, q=2)
    r.solid(F.at(0, 1.2, l/2), w, 2.4, l); s.n += 1; r.mark(f'seat{s.n}', F([0, 1.9, l-.2]), -sg*pi/2); za = z0+.2; W_ = Frame((sg*(s.x(1)-.1), 0, (za+zc-w/2-.15)/2), RY(-sg*pi/2)); dz = zc-w/2-.15-za
    if dz > 1.2: r.box(W_.at(0, 1.2, .9), dz, 2.3, 1.7, .06, 'wood', q['wood'][0], tex=q['wood'][1]); r.solid(W_.at(0, 1.2, .9), dz, 2.4, 1.7); r.lathe(UPZ(W_.at(0, 2.36, .8)), [(.3, 0), (.3, .06), (.07, .1), (.06, .8), (0, .8)], 'steel', q['met'], n=14); r.lathe(UPZ(W_.at(0, 3.05, .8)), [(.5, 0), (.34, .75)], 'poly', 'fff0d4', n=16); emi(r, 'ffdca6', 1.3); r.globe(W_([0, 3.3, .8]), 'ffd9a0', 2.4, .1)
def plaque(s, z, text): # the name of the jet over a doorway
    q = s.q; w = s.r.letters(O.at(0, min(6.45, q['h']-.55)+.16, z), text, 'Jost:Bold', .24, .03, 'steel', q['met'], track=.14, dens=1.2)
def build(name):
    s = Cabin(name); r = s.r; q = s.q; small = q['wm'] < 5; fl = q['floor']; zb = 2.5 if small else 3.1; cockpit(s, zb); z = zb
    def zone(L, **k): nonlocal z; a = z; z += L; s.shell(a, z, **k); return a, z
    s.door(zb, 2.5 if small else 2.9, wood=True)
    if name == 'honzajet':
        a, b = zone(5., wins=False, floor=fl); entry(s, a+2.3); galley(s, a+.5, b-.4) ; s.door(b, 3.1); plaque(s, b+.2, q['name']); a, b = zone(10.5); club(s, a+.2, b-.5); s.door(b, 2.6, leaf=True); end = b
    elif name == 'phenix':
        a, b = zone(5.6, wins=False, floor=fl); entry(s, a+2.5); galley(s, a+.5, b-.4); s.door(b, 3.2); plaque(s, b+.2, q['name']); a, b = zone(16.5); club(s, a+.2, a+10.4); single(s, a+13.6); s.door(b, 2.6, leaf=True); end = b
    elif name == 'gulf':
        a, b = zone(7.4, wins=False, floor=fl); entry(s, a+3.); galley(s, a+.5, b-.4); s.door(b, 3.4); plaque(s, b+.2, q['name']); a, b = zone(11.1); club(s, a+.2, b-.1); a, b = zone(11.1, sides=(-1,)); sofa(s, a+.6, b-.4, -1); credenza(s, a+.6, b-.4, 1); s.door(b, 3.4); a, b = zone(11.1, floor=(q['lea2'], CP)); bedroom(s, a, b, 1); s.door(b, 2.6, leaf=True); end = b
    else:
        a, b = zone(7.4, wins=False, floor=fl); entry(s, a+3.); galley(s, a+.5, b-.4); s.door(b, 3.4); plaque(s, b+.2, q['name']); a, b = zone(11.1); club(s, a+.2, b-.1); a, b = zone(11.1); conference(s, a+.3, b-.3, 1); credenza(s, a+1.2, b-1.2, -1, 0); s.door(b, 3.4)
        a, b = zone(11.1, sides=(1,)); sofa(s, a+.6, b-.4, 1); credenza(s, a+.6, b-.4, -1, 5.4); s.door(b, 3.4); a, b = zone(11.1); bedroom(s, a, b, 1); s.door(b, 2.6, leaf=True); end = b
    r.mark('size', (q['wm'], q['h'], end), zb); r.mark('tail', (0, 0, end-1.2), 0); print(name, 'seats', s.n, 'zb', zb, 'end', round(end, 2)); H = q['h']*.66
    cams = {'honzajet': [((0, H, 17), (0, 3, 6), 74), ((1.2, H, 7.5), (-.6, 2.6, 17), 74), ((0, H+.2, 3.4), (0, 3.2, -6), 78), ((0, H, 7.8), (1.5, 3, 3.6), 80)], 'phenix': [((0, H, 24), (0, 3, 9), 74), ((.6, H, 8.6), (-.6, 2.6, 24), 74), ((0, H+.2, 3.4), (0, 3.2, -6), 78), ((-.6, H, 8.), (1.8, 3, 4), 80)],
            'gulf': [((0, H, 32.5), (0, 3, 12), 74), ((.4, H, 11), (-.4, 3, 32), 74), ((0, H+.2, 4.), (0, 3.2, -6), 78), ((-3.2, H, 33.4), (1.6, 2.2, 42), 80)], 'globe': [((-.6, H, 43), (.4, 3, 20), 74), ((.2, H, 11), (-.4, 3, 32), 74), ((0, H+.2, 4.), (0, 3.2, -6), 78), ((-3.4, H, 44.6), (1.6, 2.2, 53), 80)]}[name]
    fronts.finish(r, r.name, cams, dens=40, pages=3 if small else 5, rays=100, expo=1.6)
if __name__ == '__main__': [build(a) for a in sys.argv[1:] if a in STY]
