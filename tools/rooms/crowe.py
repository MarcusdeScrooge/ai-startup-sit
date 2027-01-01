from props import *
"""CARDINAL & CROWE, tailors (R144): a panelled room above Fifth Avenue. Walnut, green velvet, brass, a wall of cloth, suits on figures."""
pi = math.pi; quick = '--quick' in sys.argv; W, D, H = 42., 30., 14.; O = Frame(); g = np.random.default_rng(5)
r = Room('room_crowe', eye=(0, 6, 0)); BR, WAL, DK, GRN, CRM = 'c9a25a', '6a4630', '1b1613', '1e3a30', 'e8dfcc'; wal, walv, mar = 'ph:Wood067:5:0:.35', 'ph:Wood066:5:1.5708:.3', 'ph:Marble006:6:0:.5'; vel = 'ph:Fabric066:2:0:0'
stock('crowe', 'crowe_graphite', 'crowe_midnight', 'crowe_check', 'crowe_chester', 'crowe_tux', 'crowe_ivory', 'crowe_marine', 'crowe_don', 'crowe_velvet', 'crowe_violet', 'crowe_neon', 'crowe_general', 'crowe_royal', pants=('crowe_graphite_p', 'crowe_midnight_p', 'crowe_check_p', 'crowe_marine_p', 'crowe_don_p'))
CLO = ['3b3f47', '1b2642', '6b4a33', '7c828b', '16171b', 'e9e1cd', '1d2a49', '6a1230', '4a2a72', '3d4630', '8a7a5e', '2f4a52', '54301f', 'b9b2a2']
def herring(X, Y, c, w, h): # oak laid as a herringbone
    x, y = X*W, Y*D; u, v = (x+y)/1.4142, (x-y)/1.4142; L, B = 3.2, .62; k = np.floor(v/B); a = np.floor((u+k*B)/L); t = ((np.sin(k*12.9898+a*78.233)*43758.5453) % 1); im = hexc('7a5236')*(.72+.42*t)[..., None]; e = np.minimum((v/B) % 1, 1-(v/B) % 1)*B; f = ((u+k*B)/L) % 1; e2 = np.minimum(f, 1-f)*L; im = np.where((np.minimum(e, e2) < .022)[..., None], im*.35, im); gr = nsample(u, v*7, .7, 4, .1); return np.clip(im*(1+.10*gr)[..., None], 0, 1).astype(np.float32)
r.flat(UP(O), W, D, 'wood', 'ffffff', tex=herring, dens=1.4); r.flat(DN(O.at(0, H, 0)), W, D, 'poly', 'e2d8c4', dens=.5)
for x in (-14, 0, 14): r.ring(DN(O.at(x, H-.02, 0)), 11.4, 24, .0, [(.3, 0), (.24, .3), (0, .42), (-.24, .3), (-.3, 0)], 'poly', 'efe6d4', q=1, crease=30)
rug(r, O.at(0, 0, 3.6), 15, 10.5, '3a1218', '161a22', 'c9a25a', seed=2)
def wall(F, w, gaps=()): # dado, panels of walnut, brass line, plaster of deep green above
    r.flat(F.at(0, H/2, 0), w, H, 'wood', WAL, tex=walv, dens=.75); r.block(F.at(0, .35, .1), w, .7, .22, 'wood', '3a2417', tex=wal, skip='kb'); r.block(F.at(0, 11.1, .12), w, .3, .3, 'wood', '4a2e1e', tex=wal, skip='k'); r.block(F.at(0, 11.32, .1), w, .06, .24, 'steel', BR, skip='k'); r.block(F.at(0, 13.6, .22), w, .8, .5, 'wood', '4a2e1e', tex=wal, skip='kt'); r.flat(F.at(0, 12.3, .03), w, 1.9, 'poly', GRN, tex=vel)
B_, F_, L_, R_ = Frame((0, 0, -D/2)), Frame((0, 0, D/2), RY(pi)), Frame((-W/2, 0, 0), RY(pi/2)), Frame((W/2, 0, 0), RY(-pi/2))
for F, w in ((B_, W), (F_, W), (L_, D), (R_, D)): wall(F, w)
# ---- the wall of cloth behind the counter: bolts on shelves, lit
def bolts(F, w, y0, n, seed): # rolls lying with their ends to the room
    q = np.random.default_rng(seed); x = -w/2+.42
    while x < w/2-.35: rad = .30+.09*q.random(); c = CLO[int(q.integers(0, 14))]; G = F.at(x, y0+rad, .2); r.lathe(G, [(rad, 0), (rad, 1.5), (rad*.93, 1.56), (.10, 1.56), (.10, 1.5), (0, 1.5)], 'poly', c, n=14, tex=vel, dens=1.1); r.lathe(G.at(0, 0, 1.5), [(.10, .05), (.13, .10), (.07, .12)], 'wood', 'b98a5a', n=10); x += rad*2+.06
for x0, w in ((-13.4, 10.2), (13.4, 10.2)):
    F = B_.at(x0, 0, 0); r.block(F.at(0, 5.5, .08), w+.5, 10.6, .16, 'wood', '3a2417', tex=wal, skip='k')
    for j in range(6): y = .8+j*1.62; r.block(F.at(0, y, 1.0), w, .14, 1.9, 'wood', WAL, tex=wal, skip='k'); r.panel(Frame(F([0, y+1.5, 1.55]), F.R @ RX(pi/2) @ RX(.3)), w-.3, .08, 'ffe3b8', 15); bolts(F.at(0, y+.07, .1), w-.2, 0, 0, j+int(x0 > 0)*9)
    for sx in (-1, 1): r.block(F.at(sx*(w/2+.12), 5.5, 1.0), .28, 10.7, 2.1, 'wood', '4a2e1e', tex=walv, skip='kb'); r.block(F.at(sx*(w/2+.12), 5.5, 2.06), .06, 10.4, .04, 'steel', BR, skip='k')
    r.solid(F.at(0, 5.4, 1.), w+.6, 10.8, 2.1)
# the name in brass over a green field
A_ = B_.at(0, 0, 0); r.block(A_.at(0, 7.0, .12), 14.6, 8.2, .24, 'poly', GRN, tex=vel, skip='k', dens=1.0); r.ring(A_.at(0, 7.0, .24), 14.2, 7.8, .02, [(.07, 0), (.07, .1), (-.07, .1), (-.07, 0)], 'steel', BR, q=1, crease=20)
r.letters(A_.at(0, 8.75, .3), 'CARDINAL', 'Cinzel:Bold', 1.25, .14, 'steel', 'e0bd74', track=.12, dens=2.2); r.letters(A_.at(0, 7.45, .3), '&', 'Playfair Display:Italic', 1.1, .12, 'steel', 'e0bd74', dens=2.2); r.letters(A_.at(0, 5.95, .3), 'CROWE', 'Cinzel:Bold', 1.25, .14, 'steel', 'e0bd74', track=.16, dens=2.2); r.letters(A_.at(0, 5.1, .3), 'ПОРТНЫЕ  •  ПЯТАЯ АВЕНЮ', 'Playfair Display', .40, .05, 'steel', 'e0bd74', track=.14, dens=2.4)
for sx in (-1, 1): r.spot((sx*4, 13.2, -10), (sx*2.6, 7.4, -14.7), 'ffdca4', 200, 30, .8)
# ---- the counter: marble on walnut, a tape, shears, a lamp, rolls of cloth
CT = O.at(0, 0, -9.3); r.box(CT.at(0, 1.85, 0), 13.4, 3.7, 2.7, .08, 'wood', WAL, tex=wal, skip='b'); r.box(CT.at(0, 3.80, 0), 13.9, .2, 3.1, .06, 'poly', '2b2a2d', tex=mar); r.solid(CT.at(0, 1.95, 0), 13.9, 3.9, 3.1)
for i in range(5): r.ring(CT.at(-5.2+i*2.6, 1.95, 1.36), 2.1, 2.6, .0, [(.09, 0), (.09, .07), (-.09, .07), (-.09, 0)], 'steel', BR, q=1, crease=20)
r.block(CT.at(0, .25, 1.38), 13.4, .5, .1, 'steel', BR, skip='k')
for i, (x, c, a) in enumerate(((-5.2, '1b2642', .1), (-4.3, '6a1230', -.08), (4.9, '7c828b', .15))): G = CT.at(x, 4.22, -.2, RY(a)); r.lathe(G.at(0, 0, -1.0), [(0, 0), (.30, .01), (.31, .05), (.31, 1.95), (.30, 2.0), (0, 2.0)], 'poly', c, n=16, tex=vel, dens=1.4)
for j, c in enumerate(('6b4a33', '3b3f47', 'e9e1cd')): r.box(CT.at(-2.6, 3.98+j*.17, .2, RY(.1*j)), 1.7, .16, 1.2, .05, 'poly', c, tex=vel, dens=1.4)
S_ = Frame(CT([2.6, 4.45, .3]), RX(-.24)); r.box(S_, 1.6, 1.1, .08, .03, 'steel', '16171b'); r.flat(S_.at(0, 0, .05), 1.46, .96, 'poly', GRN, tex=image(words(438, 288, '1e3a30', [('CARDINAL & CROWE', 219, 96, 38, 'e0bd74', 'Cinzel:Bold'), ('КАТАЛОГ', 219, 196, 46, 'f3ead6', 'Playfair Display')])), dens=3); r.P[-1]['emt'] = .5; r.block(CT.at(2.6, 3.95, .05), .9, .1, .7, 'steel', BR)
G = UPZ(CT.at(5.9, 3.9, .3)); r.lathe(G, [(0, 0), (.42, 0), (.42, .06), (.07, .12), (.06, 1.5), (0, 1.5)], 'steel', BR, n=18); r.lathe(G, [(.62, 1.25), (.36, 1.95), (.35, 1.95), (.60, 1.25)], 'poly', '2c5a48', n=20); r.P[-1]['em'] = np.array([.05, .10, .07]); r.globe(CT([5.9, 5.1, .3]), 'ffd9a0', 5, .16)
r.mark('terminal', CT([0, 4.4, .8])); r.mark('clerk', (0, 3.2, -12.3), pi)
# ---- the sides: rails of suits in lit bays, mirrors and a velvet curtain
def bust_(B, col, stand=BR): # a tailor's figure
    r.lathe(UPZ(B), [(0, 0), (.62, 0), (.62, .07), (.08, .12), (.07, 1.9), (0, 1.9)], 'steel', stand, n=20); prof = [(1.75, .60, .42), (2.1, .74, .50), (2.9, .70, .46), (3.7, .84, .52), (4.4, .98, .55), (4.9, .96, .50), (5.25, .60, .38), (5.42, .30, .30), (5.9, .26, .28), (6.2, .27, .29)]; a = -np.linspace(0, 2*pi, 25); rows = [B(np.stack([rx*np.cos(a), np.full(25, y), rz*np.sin(a)], 1)) for y, rx, rz in prof]; r.add(np.array([np.repeat(B([[0, 1.75, 0]]), 25, 0)]+rows+[np.repeat(B([[0, 6.25, 0]]), 25, 0)]), 'poly', col, tex=vel)
def big(F, x=1.62, y=1.12, z=2.5): G = Frame(F([0, 0, 0]), F.R); G.R = G.R @ np.diag([x, y, z]); return G
for s, F in ((0, L_), (1, R_)):
    for k, z in enumerate((-8.4, .4)):
        G = F.at(z, 0, 0); r.block(G.at(0, 5.5, .08), 7.6, 10.4, .14, 'poly', GRN, tex=vel, skip='k', dens=.8); r.block(G.at(0, 10.1, .95), 7.8, .3, 1.9, 'wood', '4a2e1e', tex=wal, skip='k'); r.panel(Frame(G([0, 9.9, 1.5]), G.R @ RX(pi/2) @ RX(.4)), 7.3, .12, 'ffe3b8', 34)
        for sx in (-1, 1): r.block(G.at(sx*3.9, 5.2, .95), .3, 10.4, 1.9, 'wood', '4a2e1e', tex=walv, skip='kb'); r.block(G.at(sx*3.9, 5.2, 1.92), .06, 10.0, .04, 'steel', BR, skip='k')
        base = [CLO[(i*5+k*3+s*4) % 13] for i in range(15)]; rail(r, G.at(0, 1.9, 1.35), 7.0, 6.2, [(('coat', 'jacket', 'jacket', 'shirt', 'pants')[(i+k) % 5 if i % 3 else 1], base[i]) for i in range(14)], metal=BR, legs=False, seed=30+k+s*5); [(hung(r, big(G.at(x, 8.0, 2.15), 1.2, 1.18, 1.3), n_, dens=2.6, seed=7+k), r.tube(np.array([G([x, 8.1, 1.35]), G([x, 8.1, 2.2])]), .04, 'steel', BR, n=7)) for x, n_ in zip((-2.2, 2.2), (('crowe_don', 'crowe_violet'), ('crowe_marine', 'crowe_velvet'), ('crowe_ivory', 'crowe_graphite'), ('crowe_royal', 'crowe_check'))[k+s*2])]
        r.box(G.at(0, .9, 1.1), 7.4, 1.6, 2.0, .05, 'wood', WAL, tex=wal, skip='bk'); [r.lathe(G.at(x, .95, 2.1), [(.09, 0), (.12, .06), (0, .12)], 'steel', BR, n=10) for x in (-2.4, 0, 2.4)]
        for i in range(4): sh = G.at(-2.7+i*1.8, 1.71, 1.2); [r.box(sh.at(sd*.24, .16, .05, RY(.12*sd)), .30, .26, .95, .10, 'poly', ('16130f', '5a2c17', '2a1810', '7a4a26')[(i+k) % 4], q=3, dens=2.0) for sd in (-1, 1)]; [r.box(sh.at(sd*.24, .34, -.22, RY(.12*sd)), .28, .28, .42, .08, 'poly', ('16130f', '5a2c17', '2a1810', '7a4a26')[(i+k) % 4], q=3, dens=2.0) for sd in (-1, 1)]
        r.solid(G.at(0, 5.2, .9), 8.0, 10.4, 1.9)
    G = F.at(9.6, 0, 0); r.ring(G.at(0, 5.6, .1), 5.0, 9.6, .0, [(.26, 0), (.26, .2), (.1, .3), (-.12, .2), (-.12, .02)], 'steel', BR, q=1, crease=20) # a tall mirror with a painted reflection
    def glass(X, Y, c, w, h): im = np.ones((h, w, 3), np.float32)*hexc('6f5a48'); im = im*(.55+.75*Y)[..., None]; im += (np.exp(-((X-.32-.2*Y)/.05)**2)*.10)[..., None]; im += (np.exp(-((X-.7-.2*Y)/.09)**2)*.06)[..., None]; return np.clip(im, 0, 1)
    r.flat(G.at(0, 5.6, .12), 4.8, 9.4, 'poly', '6f5a48', tex=glass, dens=.8); r.P[-1]['em'] = np.array([.05, .042, .034]); r.solid(G.at(0, 5.4, .2), 5.4, 10.6, .5)
# ---- the door side: curtains of the fitting room, the light of the street
for sx in (-1, 1):
    K = F_.at(sx*14.4, 0, 0); n = 220; x = np.linspace(-3.4, 3.4, n); z = .30+.18*np.sin(x*7.2)+.06*np.sin(x*19+1); r.add(np.array([K(np.stack([x, np.full(n, y), z*(1.15-.35*y/9.4)], 1)) for y in np.linspace(.05, 9.4, 4)]), 'poly', '5a1420', tex=vel, dens=1.0, crease=70, out=K([0, 5, 60])); r.tube(np.array([K([-3.7, 9.5, .4]), K([3.7, 9.5, .4])]), .09, 'steel', BR, n=9); r.letters(K.at(0, 9.95, .15), 'ПРИМЕРОЧНАЯ', 'Playfair Display:Bold', .42, .06, 'steel', 'e0bd74', track=.12, dens=2.2); r.solid(K.at(0, 5, .3), 7.2, 10, .8)
def day(X, Y, c, w, h): im = np.ones((h, w, 3))*hexc('dfe8f0'); im *= (.45+.65*Y)[..., None]; im[Y < .2] *= .6; return cv2.GaussianBlur(np.clip(im, 0, 1).astype(np.float32), (0, 0), max(1, w*.03))
for sx in (-1, 1):
    P = F_.at(sx*2.4, 5.0, .05); r.flat(P, 4.8, 10, 'poly', 'dfe8f0', tex=day, dens=.8); r.P[-1]['emt'] = .5; r.ring(P, 4.6, 9.8, .03, [(.14, 0), (.14, .22), (-.3, .22), (-.3, .03)], 'wood', '4a2e1e', tex=walv, q=1, crease=20); r.tube(np.array([F_([sx*.5, 3.2, .2]), F_([sx*.5, 3.2, .55]), F_([sx*.5, 6.6, .55]), F_([sx*.5, 6.6, .2])]), .075, 'steel', BR, n=8)
r.panel(F_.at(0, 5, .4), 8.4, 9.2, 'cfe0f2', .7, show=False); r.mark('out', F_([0, 4, .9])); r.mark('in', (0, 3.2, 11.0), 0.)
# ---- the middle: a round plinth for the finest suit, two more, a sofa, a table with ties
for i, (x, z, R0, h) in enumerate(((-10.6, -6.6, 1.9, .8), (10.6, -6.6, 1.9, .8), (0, 3.6, 2.4, .8))): r.lathe(UPZ(O.at(x, 0, z)), [(R0, 0), (R0, h-.12), (R0-.1, h), (0, h)], 'poly', '2b2a2d', n=40, tex=mar); r.lathe(UPZ(O.at(x, h-.24, z)), [(R0+.01, 0), (R0+.05, .03), (R0+.05, .1), (R0+.01, .13)], 'steel', BR, n=40); r.mark(f'look{i+1}', (x, h+3.0, z), pi); r.solid(O.at(x, h/2, z), R0*1.7, h, R0*1.7); r.spot((x*.8, 13.2, z+5.4), (x, 3.6, z), 'fff0d8', 300, 24, .7); r.spot((x*1.1+2, 13.2, z+3), (x, 3.6, z), 'ffe0b0', 120, 26, .7)
for sx in (-1, 1): chesterfield(r, O.at(sx*11.4, 0, 5.6, RY(-sx*pi/2)), 7., '1f3d32')
for sx in (-1, 1):
    T_ = O.at(sx*6.6, 0, -2.6); r.box(T_.at(0, 1.25, 0), 3.2, 2.5, 2.0, .08, 'wood', WAL, tex=wal, skip='b'); r.box(T_.at(0, 2.56, 0), 3.5, .14, 2.3, .05, 'poly', '2b2a2d', tex=mar); r.solid(T_.at(0, 1.3, 0), 3.5, 2.6, 2.3)
    for j in range(7): c = ('6d1626', '2d3e5c', 'b8902f', '2f4a3a', '4a2a72', '8a8f98', '16171b')[j]; q = T_.at(-1.35+j*.45, 2.66, 0); r.block(q.at(0, .02, .1), .22, .05, 1.35, 'poly', c, tex=vel, skip='b', dens=2.0); r.box(q.at(0, .09, -.62), .27, .18, .27, .07, 'poly', c, tex=vel, dens=2.0)
    B = O.at(sx*15.6, 0, -11.4 if False else 11.6, RY(-sx*2.2)); bust_(B, 'cdbb9a'); hung(r, big(B.at(0, 5.70, .04), 1.66, 1.15, 2.75), 'crowe_chester' if sx < 0 else 'crowe_royal', seed=3+sx, dens=2.4); r.solid(B.at(0, 3, 0), 1.6, 6, 1.4)
plant(r, O.at(-18.6, 0, 12.6), 5.4, 4, '2b2a2d', '3a6a42') if False else None
# a chandelier: a ring of brass with candles of glass, lamps on the walls
CH = O.at(0, 10.6, 1.0); a = np.linspace(0, 2*pi, 41)
for R1, y in ((3.0, 0), (1.9, .8)):
    r.tube(CH(np.stack([R1*np.cos(a), np.full(41, y), R1*np.sin(a)], 1)), .08, 'steel', BR, n=8)
    for k in range(12 if R1 > 2 else 8): t = k*2*pi/(12 if R1 > 2 else 8); q = CH([R1*math.cos(t), y+.08, R1*math.sin(t)]); r.lathe(UPZ(Frame(q)), [(0, 0), (.12, .02), (.05, .1), (.05, .18)], 'steel', BR, n=8); r.lathe(UPZ(Frame(q+[0, .18, 0])), [(.06, 0), (.075, .25), (.05, .5), (0, .62)], 'poly', 'fff0d0', n=8, dens=.8); r.P[-1]['em'] = np.array([1.1, .86, .52]); r.P[-1]['cast'] = False
for k in range(4): t = k*pi/2+.4; r.tube(np.array([CH([3.0*math.cos(t), 0, 3.0*math.sin(t)]), CH([1.9*math.cos(t), .8, 1.9*math.sin(t)]), CH([0, 2.6, 0])]), .03, 'steel', BR, n=5, round=False, dens=.5)
r.tube(np.array([CH([0, 2.5, 0]), CH([0, 3.4, 0])]), .06, 'steel', BR, n=6, round=False, dens=.5); r.globe(CH([0, .8, 0]), 'ffdca8', 120, 1.6); r.panel(Frame(CH([0, -.2, 0]), DN(O).R), 5, 5, 'ffdca8', 2.2, show=False)
for F, xs in ((L_, (-4.0, 5.6)), (R_, (-5.6, 4.0))):
    for x in (xs if F is R_ else xs): q = F.at(x, 7.4, .3); r.lathe(UPZ(q), [(0, -.5), (.09, -.45), (.05, 0), (.05, .35)], 'steel', BR, n=8); r.lathe(UPZ(q.at(0, .3, 0)), [(.30, 0), (.18, .7)], 'poly', 'ffe9c4', n=14); r.P[-1]['em'] = np.array([.85, .62, .36]); r.P[-1]['cast'] = False; r.globe(q([0, .6, .4]), 'ffcf90', 9, .2)
for x_ in (-13, 0, 13):
    for z_ in (-8, 8): r.panel(Frame((x_, H-.5, z_), DN(O).R), 8, 8, 'ffe9c8', .85, show=False)
track(r, -18, 18, H-.35, -4.2, [-14, -11, -3, 3, 11, 14], lambda u: (u*1.0, 5.0, -14.0), 'ffe6c0', 95, 28, rail='3a2c18')
for p, c, rg, b in (((0, 10, 2), 'ffe2b4', 24, .5), ((-14, 8.5, 0), 'ffe2b4', 16, .32), ((14, 8.5, 0), 'ffe2b4', 16, .32)): r.bulb(p, c, rg, b)
r.solid(O.at(0, -.5, 0), W+2, 1, D+2); r.solid(O.at(0, H+.5, 0), W+2, 1, D+2); r.solid(O.at(0, H/2, D/2+.4), W, H, .8); r.solid(O.at(0, H/2, -D/2-.3), W, H, 1.0)
for sx in (-1, 1): r.solid(O.at(sx*(W/2+.4), H/2, 0), .8, H, D)
for q in r.lights: q['c'] *= 1.75
if __name__ == '__main__':
    if quick: r.bake(dens=12, pages=3, rays=49, bounces=2)
    else: r.bake(dens=25, pages=7, rays=121, bounces=3, mul=2, expo=1.1)
    r.out(); A = [((0, 6.4, 13.4), (0, 5.2, -14), 84), ((8, 6, 7), (-20, 4.6, -3), 82), ((-8, 6, 7), (20, 4.8, -3), 82), ((3, 6, -7), (-2, 4.8, 15), 86)]; v = [r.view(a, b, f, 960, 600) for a, b, f in A]; cv2.imwrite('/home/claude/rooms/out/crowe_all.png', np.vstack([np.hstack(v[:2]), np.hstack(v[2:])])[..., ::-1])
