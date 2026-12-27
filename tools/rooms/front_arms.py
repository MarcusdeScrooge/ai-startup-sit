from props import *
pi = math.pi; quick = '--quick' in sys.argv
# origin: middle of the shop front on the pavement line, +z out into the street; the wall of the house stands at z = -1.6
r = Room('front_arms', eye=(0, 6, 30)); O = Frame(); W = 30.; H = 14.3; ZW = -1.6; ZF = 1.5
WALN, BLK, BRASS = '6b4a31', '222427', 'b0905a'; wv, wh = 'ph:Wood049:5:1.5708:.1', 'ph:Wood049:5:0:.1'
r.sky = (1.12, 1.12, 1.12)
xs = [-14.6, -4.1, 4.1, 14.6] # windows left and right, the door between
# piers of dark wood on black stone
for x, w in ((-14.6, .9), (-4.1, .9), (4.1, .9), (14.6, .9)):
    r.block(O.at(x, 6.4, 0), w, 9.4, 3.1, 'wood', WALN, tex=wv, skip='tb'); r.block(O.at(x, .85, .02), w+.24, 1.7, 3.3, 'poly', '1f2124', tex='ph:Marble006:4:0:.7', skip='b'); r.ring(O.at(x, 6.4, 1.55), w-.36, 8.4, .02, [(.06, 0), (.03, .05), (-.03, .05), (-.06, 0)], 'steel', BRASS, q=1, crease=20)
    r.block(O.at(x, 11.0, .06), w+.2, .28, 3.3, 'steel', BRASS, skip='')
# base under the windows, windows as deep boxes
for s, x0, x1 in ((0, xs[0]+.45, xs[1]-.45), (1, xs[2]+.45, xs[3]-.45)):
    c, w = (x0+x1)/2, x1-x0; r.block(O.at(c, .85, 1.0), w, 1.7, .5, 'poly', '1f2124', tex='ph:Marble006:4:0:.7', skip='lrbk'); r.block(O.at(c, 1.76, 1.05), w, .14, .8, 'steel', BRASS, skip='lrk')
    y0, y1 = 1.83, 10.7; hh = y1-y0; F = O.at(c, 0, 0)
    r.flat(UP(F.at(0, y0, -.2)), w, 2.9, 'wood', '7a5a40', tex=wh); r.flat(F.at(0, (y0+y1)/2, ZW+.1), w, hh, 'poly', '3e5447', tex='ph:Plaster003:8:0:.05'); r.flat(DN(F.at(0, y1, -.2)), w, 2.9, 'poly', 'c9c0ae')
    for sx in (-1, 1): r.flat(Frame(F([sx*w/2, (y0+y1)/2, -.2]), RY(-sx*pi/2)), 2.9, hh, 'wood', WALN, tex=wv)
    # slender steel frame and a transom with small lights
    r.ring(F.at(0, (y0+y1)/2, 1.22), w, hh, .02, [(0, -.1), (0, .12), (-.2, .12), (-.2, -.1)], 'steel', BLK, q=1, crease=20)
    r.block(F.at(0, 8.75, 1.24), w-.3, .16, .2, 'steel', BLK, skip='lr')
    for i in range(1, 6): r.block(F.at(-w/2+w*i/6, 9.75, 1.24), .1, 1.9, .16, 'steel', BLK, skip='tb')
    r.pane(F.at(0, (y0+y1)/2, 1.16), w-.3, hh-.3, .06, 'c6d8de', .84)
    r.panel(Frame(F([0, y1-.05, .75]), RX(pi/2) @ RX(-.5)), w-.4, .16, 'ffe2bd', 30); r.panel(Frame(F([0, y1-.06, -.3]), RX(pi/2)), w-1, 1.4, 'ffe2bd', 1.7, show=False)
    for k in (-3, 0, 3): r.spot(F([k, 10.4, .9]), F([k*.9, 4.8, -1.2]), 'ffdcae', 60, 34, .7)
    r.bulb(F([0, 8.6, .3]), 'ffd9a8', 13, 1.1, night=True)
    if s == 0: # rifles on a stand of steel, crates
        for j, (nm, y, sc, pt) in enumerate((('polar', 8.0, 1.5, None), ('tigr', 6.35, 1.5, None), ('rifle', 4.7, 1.7, ('dark', '9a8258')))): puthung(r, nm, .2, y, F.at(0, 0, ZW+.1), 1, 2200, pt, sc, z=.75, dens=1.5)
        for sx in (-2.9, 3.1): r.block(F.at(sx, 5.2, ZW+.5), .16, 6.7, .16, 'steel', BRASS, skip='b')
        crate_ = lambda x, y, z, w_, h_, d_, a: r.block(Frame((c+x, y+h_/2, z), RY(a)), w_, h_, d_, 'wood', '7a6844', tex='ph:Planks033B:4:0:.6', skip='b')
        crate_(-3.0, y0, -.25, 2.3, 1.1, 1.5, .12); crate_(-2.9, y0+1.1, -.3, 1.8, .9, 1.2, -.2); lay(r, 'm1911', Frame((c-2.9, y0+2.0, -.3)), -.4, 1100, ('wood', '7a3520'), 1.3); lay(r, 'snub', Frame((c+2.6, y0+.02, .25)), -.3, 1100, None, 1.4)
    else: # a man of cloth in a vest, a rifle beside him
        VT, VC = load(AW+'r68_vest.glb'); q = VT.reshape(-1, 3); vlo, vhi = q.min(0), q.max(0); B = F.at(-1.7, y0-1.2, -.35)
        r.lathe(UPZ(B.at(0, 1.2, 0)), [(0, 0), (.62, 0), (.62, .07), (.08, .12), (.07, 1.1), (0, 1.1)], 'steel', BRASS, n=22); B = B.at(0, -1.0, 0)
        prof = [(3.45, .60, .42), (3.8, .74, .50), (4.6, .70, .46), (5.4, .84, .52), (6.1, .98, .55), (6.6, .96, .50), (6.95, .60, .38), (7.12, .30, .30), (7.6, .26, .28), (7.9, .27, .29)]; a = -np.linspace(0, 2*pi, 25); rows = [B(np.stack([rx*np.cos(a), np.full(25, y), rz*np.sin(a)], 1)) for y, rx, rz in prof]; rows = [np.repeat(B([[0, 3.45, 0]]), 25, 0)]+rows+[np.repeat(B([[0, 7.95, 0]]), 25, 0)]; r.add(np.array(rows), 'poly', '4b4538', tex='ph:Fabric066:2:0:0')
        r.mesh(VT-(vlo+vhi)/2, VC*.8, Frame(B([0, 5.55, .02]), RY(pi)), 2.45/(vhi[0]-vlo[0]), 'poly', dens=1.8)
        puthung(r, 'shotgun', 2.3, 7.4, F.at(0, 0, ZW+.1), -1, 2000, None, 1.15, z=.5, dens=1.5); puthung(r, 'saiga', 2.3, 5.9, F.at(0, 0, ZW+.1), -1, 2000, None, 1.15, z=.5, dens=1.5)
        for i in range(3):
            for j in range(3-i): r.block(F.at(1.4+j*.78+i*.39, y0+.22+i*.44, .1, RY(.05*(j-1))), .74, .42, .62, 'poly', ('a82a22', '1f4f8a', 'c89a2a')[(i+j)%3], skip='b', dens=1.4)
# the doorway: a deep porch, two doors of glass in walnut, stone step, lantern light from above
PF = O.at(0, 0, 0); dw = 7.3
r.flat(UP(PF.at(0, .12, .1)), dw, 3.2, 'poly', 'ffffff', tex='ph:Tiles074:5:0:1', dens=1.4); r.flat(PF.at(0, .06, 1.7), dw, .12, 'poly', '2a2c2f'); r.flat(DN(PF.at(0, 10.7, 0)), dw, 3.1, 'wood', WALN, tex=wh)
def inside(X, Y, c, w, h): # the shop seen through the glass
    if not hasattr(inside, 'im'):
        p = '/home/claude/rooms/out/arms_v0.png'; im = cv2.imread(p)[..., ::-1]/255. if os.path.exists(p) else np.ones((540, 960, 3))*.5; inside.im = cv2.GaussianBlur(im[150:430, 330:630].astype(np.float32), (0, 0), 1.6)
    return cv2.resize(inside.im[::-1], (w, h), interpolation=cv2.INTER_AREA)
for sx in (-1, 1):
    G = PF.at(sx*1.72, 4.95, ZW+.45); r.flat(G, 3.3, 9.3, 'poly', 'ffffff', tex=lambda X, Y, c, w, h, sx=sx: (lambda m: m[:, :m.shape[1]//2] if sx < 0 else m[:, m.shape[1]//2:])(inside(None, None, None, w*2, h)), dens=1.6); r.P[-1]['em'] = np.array([.05, .042, .03]); r.P[-1]['glow'] = True
    r.ring(G, 3.4, 9.5, .02, [(0, 0), (0, .3), (-.42, .3), (-.42, .04)], 'wood', '553a27', q=1, crease=20, tex=None); r.block(G.at(0, -2.2, .14), 2.8, .34, .26, 'wood', '553a27', skip='lrk'); r.block(G.at(0, -4.3, .16), 2.7, .9, .22, 'steel', BRASS, tex='brushed', skip='lrk')
    r.tube(np.array([PF([sx*.42, 3.6, ZW+.75]), PF([sx*.42, 3.6, ZW+1.05]), PF([sx*.42, 6.0, ZW+1.05]), PF([sx*.42, 6.0, ZW+.75])]), .075, 'steel', BRASS, n=10)
r.flat(PF.at(0, 10.2, ZW+.42), dw, 1.1, 'wood', WALN, tex=wh); r.letters(PF.at(0, 9.98, ZW+.44), '887', 'Gelasio:bold', .55, .06, 'steel', BRASS, dens=2)
r.lathe(Frame(PF([0, 10.7, .3]), RX(pi/2)), [(.12, 0), (.12, .5), (.42, .62), (.46, 1.25), (.40, 1.25), (.38, .7), (0, .66)], 'steel', BLK, n=16); r.lathe(Frame(PF([0, 9.72, .3]), RX(pi/2)), [(0, -.25), (.22, -.2), (.28, 0), (.2, .22), (0, .28)], 'poly', 'fff0d0', n=14); r.P[-1]['em'] = np.array([.9, .7, .45]); r.P[-1]['cast'] = False
r.globe(PF([0, 9.3, .3]), 'ffdcae', 9, .2); r.bulb(PF([0, 8.2, .8]), 'ffd9a8', 14, 1.2, night=True)
# the band with the name
r.block(O.at(0, 12.75, .05), W-.1, 3.1, 3.3, 'steel', '1e2023', tex='ph:Metal046B:6:0:.1', skip='bk'); r.block(O.at(0, 11.24, .12), W+.1, .16, 3.5, 'steel', BRASS, skip='k'); r.block(O.at(0, 14.38, .16), W+.4, .3, 3.8, 'steel', '2a2c30', skip='k'); r.block(O.at(0, 14.18, .14), W+.2, .1, 3.6, 'steel', BRASS, skip='kt')
wd = r.letters(O.at(0, 12.22, 1.86), 'LIBERTY ARMS', 'Gelasio:bold', 1.22, .18, 'steel', 'e0bd7a', side=('steel', '8a6d3c'), track=.22, dens=2.0); r.panel(Frame(O([0, 12.8, 1.82]), RY(pi)), wd, .8, 'ffd9a0', 3.2, show=False)
for sx in (-1, 1): r.letters(O.at(sx*11.4, 12.5, 1.72), 'ОРУЖИЕ' if sx < 0 else 'ТИР • БРОНЯ', 'Inter:bold', .5, .05, 'steel', BRASS, track=.1, dens=2.2)
for x in (-9.5, -3.2, 3.2, 9.5): # lamps on swan necks over the letters
    p = np.array([[x, 14.5, 1.4], [x, 15.1, 1.9], [x, 15.35, 2.9], [x, 15.0, 3.7], [x, 14.6, 3.9]]); r.tube(cr(p, 12), .06, 'steel', BLK, n=7); f = look(O([x, 14.6, 3.9]), unit(np.array([0, -1, -.35]))); r.lathe(f, [(0, 0), (.16, .02), (.2, .16), (.52, .5), (.5, .52), (.17, .2), (0, .18)], 'steel', BLK, n=16)
    r.spot(O([x, 14.1, 3.8]), O([x*.9, 12.4, 1.6]), 'ffe0b0', 16, 58, .8)
for x in (-8.6, 0, 8.6): r.bulb(O([x, 13.6, 4.4]), 'ffd9a8', 11, 1.3, night=True)
r.mark('door', PF([0, 5, ZW+1.2])); r.mark('out', PF([0, 3.4, 5.5]))
# solid: windows with their bases, piers, porch wall
for x0, x1 in ((-15.05, -3.65), (3.65, 15.05)): r.solid(O.at((x0+x1)/2, 7, -.05), x1-x0, 14, 3.2)
r.solid(O.at(0, 7, ZW+.2), dw, 14, .5); r.solid(O.at(0, 12.75, .05), W, 3.1, 3.3)
flat_tone = lambda x: np.clip(x, 0, 1)**(1/2.2)
if __name__ == '__main__':
    r.bake(dens=14 if quick else 24, pages=2 if quick else 3, rays=49 if quick else 144, bounces=2 if quick else 3, mul=1 if quick else 2, expo=1., tone=flat_tone); r.out()
    A = [((0, 6, 26), (0, 7, 0), 66), ((-9, 5.6, 12), (-9, 5.8, 0), 70), ((9, 5.6, 12), (9, 5.8, 0), 70), ((3.5, 5.5, 11), (0, 5.4, 0), 70)]; v = [r.view(a, b, f, 960, 560) for a, b, f in A]; cv2.imwrite('/home/claude/rooms/out/front_all.png', np.vstack([np.hstack(v[:2]), np.hstack(v[2:])])[..., ::-1])
