from props import *
W, D, H = 40., 26., 13.; pi = math.pi; quick = '--quick' in sys.argv
r = Room('room_arms', eye=(0, 5, 2)); WALN, BLK, BRASS, WARM = '66472f', '1f2023', 'ab9060', 'ffe6c9'
g = np.random.default_rng(5); O = Frame()
walnut = 'ph:Wood049:5:1.5708:.1'; walnutH = 'ph:Wood049:5:0:.1'
# ---------------------------------------------------------------- shell
r.flat(UP(O.at(0, 0, 0)), W, D, 'wood', '7c5f48', tex='ph:WoodFloor057:7:0:.25', dens=1.05)
r.flat(DN(O.at(0, H, 0)), W, D, 'poly', '55575c', tex='ph:Concrete034:9:0:0', dens=.4)
for x in (-15.5, -6.9, 6.9, 15.5): r.block(O.at(x, H-.45, 0), .7, .9, D, 'steel', '17181a', skip='tkf', dens=.45); r.block(O.at(x, H-.93, 0), 1.1, .08, D, 'steel', '1b1c1e', skip='kf', dens=.45)
for z in (6.4,): # air duct with ribs
    r.lathe(Frame((-W/2, H-1.35, z+4.4), RY(pi/2)), [(.7, 0), (.7, W)], 'steel', '3b3d40', n=22, dens=.5, tex='brushed')
    for i in range(9): r.lathe(Frame((-W/2+2.2+i*4.45, H-1.35, z+4.4), RY(pi/2)), [(.7, 0), (.76, .03), (.76, .17), (.7, .2)], 'steel', '2e3032', n=22, dens=.35)
# front wall (z = 13): the way out
FW = Frame((0, 0, D/2), RY(pi)); GR = '4a6153'
r.flat(FW.at(-12, H/2, 0), 16, H, 'poly', GR, tex='ph:Plaster003:8:0:.05'); r.flat(FW.at(12, H/2, 0), 16, H, 'poly', GR, tex='ph:Plaster003:8:0:.05'); r.flat(FW.at(0, 11.5, 0), 8, 3, 'poly', GR, tex='ph:Plaster003:8:0:.05')
# doorway: a niche with a lit double door
for sx in (-1, 1): r.block(FW.at(sx*3.85, 5, .18), .5, 10.2, .6, 'wood', WALN, tex=walnut, skip='b')
r.block(FW.at(0, 10.05, .18), 8.2, .5, .6, 'wood', WALN, tex=walnutH)
def street_(X, Y, c, w, h): # blurred daylight street behind frosted glass
    im = np.ones((h, w, 3))*hexc('dfe8f0'); im *= (.35+.75*Y)[..., None]; im = im+np.exp(-((X-.3)/.12)**2-((Y-.55)/.3)**2)[..., None]*hexc('fff2d8')*.25; im[Y < .22] *= .55; return cv2.GaussianBlur(np.clip(im, 0, 1).astype(np.float32), (0, 0), max(1, w*.02))
for sx in (-1, 1):
    G = FW.at(sx*1.78, 4.9, .02); r.flat(G, 3.5, 9.6, 'poly', 'dfe8f0', tex=street_, dens=.8); r.P[-1]['em'] = lin(hexc('dfe8f0'))*.42; r.P[-1]['glow'] = True
    r.ring(G, 3.2, 9.3, .03, [(.18, 0), (.18, .22), (-.18, .22), (-.18, .03)], 'wood', '4e301c', q=1, crease=20, tex=None); r.block(G.at(0, -1.6, .1), 2.9, .16, .16, 'wood', '4e301c', skip='lrk')
    r.tube(np.array([FW([sx*.42, 3.4, .2]), FW([sx*.42, 3.4, .5]), FW([sx*.42, 6.2, .5]), FW([sx*.42, 6.2, .2])]), .07, 'steel', BRASS, n=10)
r.panel(FW.at(0, 5, .3), 6.4, 9, 'cfe0f2', .55, show=False)
r.mark('out', FW([0, 4, .6])); r.mark('in', (0, 3.2, 8.6), 0.)
# panelling under both halves of the front wall, side walls
def wains(F, w, h=3.6, n=None):
    n = n or max(1, round(w/2.6)); r.flat(F.at(0, h/2, .10), w, h, 'wood', WALN, tex=walnut); r.block(F.at(0, h+.08, .14), w, .2, .32, 'wood', '6a4428', tex=walnutH, skip='k'); r.block(F.at(0, .28, .16), w, .56, .18, 'wood', '4a2f1b', skip='kb')
    for i in range(n):
        a = w/n; r.ring(F.at(-w/2+a*(i+.5), h/2+.2, .10), a-.7, h-1.3, .02, [(.1, 0), (.06, .07), (-.02, .07), (-.1, .0)], 'wood', '6a4428', q=1, crease=25)
wains(FW.at(-12.05, 0, 0), 15.8); wains(FW.at(12.05, 0, 0), 15.8)
# ---------------------------------------------------------------- the great wall of rifles (z = -13)
BW = Frame((0, 0, -D/2)); r.flat(BW.at(0, H/2, 0), W, H, 'poly', '191a1c', dens=.4)
fins = [-19.85, -12.35, -4.9, 4.9, 12.35, 19.85]
# base: drawers in walnut, black stone on top
r.block(BW.at(0, 1.55, 1.1), W, 2.7, 2.2, 'wood', WALN, tex=walnutH, skip='kbtlr'); r.block(BW.at(0, .15, 1.0), W, .3, 1.9, 'steel', '0e0f10', skip='kbt', dens=.4); r.block(BW.at(0, 3.05, 1.15), W, .3, 2.4, 'poly', '1d1e20', tex='ph:Marble016:6:0:.6', skip='kb')
for i in range(20):
    x = -19+i*2.0; r.flat(BW.at(x+.0, 1.55, 2.215), .05, 2.6, 'poly', '0b0b0b', dens=.5)
    for y in (.95, 1.85): r.block(BW.at(x, y+.35, 2.27), .9, .07, .10, 'steel', BRASS, skip='k') if i%2 == 0 or True else None
    r.flat(BW.at(x, 1.42, 2.215), 1.9, .04, 'poly', '0b0b0b', dens=.5)
r.solid(BW.at(0, 1.6, 1.15), W, 3.2, 2.3)
# slats
x = -19.6
while x < 19.6:
    if min(abs(x-f) for f in fins) > .25 and not (-4.75 < x < 4.75): r.block(BW.at(x, 6.95, .33), .30, 7.3, .26, 'wood', '725842', tex='ph:Wood058:3.2:0:.05', skip='ktb', dens=1.05)
    x += .43
r.block(BW.at(0, 6.95, .12), W, 7.4, .16, 'poly', '100c0a', skip='ktblr', dens=.5)
for f in fins: r.block(BW.at(f, 6.95, .8), .22, 7.5, 1.6, 'steel', BLK, skip='ktb', dens=.6)
r.block(BW.at(0, 11.85, .95), W, 2.3, 1.9, 'wood', '55402f', tex=walnutH, skip='ktlr', dens=.7); r.block(BW.at(0, 10.66, 1.86), W, .10, .10, 'steel', BRASS, skip='k', dens=.5)
for a, b in zip(fins[:-1], fins[1:]):
    c, w = (a+b)/2, b-a-.3; r.panel(Frame(BW([c, 10.62, 1.45]), DN(O).R @ RX(-.35)), w, .16, WARM, 12, neon=False); r.panel(Frame(BW([c, 3.24, 1.9]), UP(O).R @ RX(.35)), w, .10, WARM, 5)
# rifles in the four side bays: name, paint
RACK = {0: [[('shotgun', None), ('ar15', ('dark', '9a8258'))], [('saiga', None), ('ar15', None)], [('ak', None), ('shotgun', ('wood', '2b2c2e'))], [('ar15', ('dark', '4d5a3a')), ('saiga', None)]],
        1: [[('polar', None)], [('ar15', None), ('thompson', None)], [('tigr', None)], [('shotgun', None), ('ar15', ('dark', '7d7f82'))]],
        3: [[('ar15', ('dark', '9a8258')), ('ak', None)], [('tigr', None)], [('thompson', None), ('ar15', None)], [('polar', None)]],
        4: [[('saiga', None), ('shotgun', None)], [('ar15', None), ('ar15', ('dark', '7d2320'))], [('shotgun', ('wood', '8a5a2e')), ('ak', None)], [('ar15', ('dark', '9a8258')), ('saiga', None)]]}
real = {'ar15': 'rifle'}; price = {'shotgun': '$4 800', 'saiga': '$8 000', 'ar15': '$7 500', 'ak': '', 'thompson': '', 'polar': '$24 000', 'tigr': '$16 000'}; title = {'shotgun': 'R870', 'saiga': 'S-12', 'ar15': 'AR-15', 'polar': 'AWM', 'tigr': 'TIGR', 'ak': 'CLASSIC', 'thompson': '1928'}
for b, rows in RACK.items():
    c, w = (fins[b]+fins[b+1])/2, fins[b+1]-fins[b]-.4
    for k, row in enumerate(rows):
        y = 9.35-k*1.62
        for j, (nm, paint) in enumerate(row):
            xx = c if len(row) == 1 else c+(-1 if j == 0 else 1)*w*.252; side = 1 if b < 2 else -1; Lg = puthung(r, real.get(nm, nm), xx, y, BW.at(0, 0, .42), side, 1900, paint, .98 if len(row) == 2 else 1.2, z=.22, dens=2.0 if not quick else 1.2)
            card(r, BW.at(xx+side*.55, y-.62, .50), .62, .26, title[nm], price[nm])
# the middle: a lit panel of white onyx with three long rifles
mid = BW.at(0, 6.95, .34)
def onyx(X, Y, c, w, h): im = tilephoto('Onyx015', X*9.4+2, Y*7.2, 9., 9.4/w); im = im/im.mean()*np.array([1., .87, .70]); f = .55+.45*np.exp(-((X-.5)/.42)**2-((Y-.5)/.5)**2); return np.clip(im*f[..., None]*.80, 0, 1)
r.flat(mid, 9.3, 7.2, 'poly', 'ffe6c4', tex=onyx, dens=1.1); r.P[-1]['em'] = lin(np.array([1., .87, .70]))*.16; r.P[-1]['glow'] = True; r.P[-1]['cast'] = True
r.ring(mid.at(0, 0, .02), 9.3, 7.2, .02, [(.1, 0), (.1, .35), (-.1, .35), (-.1, 0)], 'steel', BRASS, q=1, crease=20)
r.panel(mid.at(0, 0, .06), 9., 7., 'ffd2a0', .55, show=False)
for y, nm, sc in ((2.0, 'polar', 1.75), (0, 'tigr', 1.75), (-2.05, 'rifle', 2.1)): puthung(r, nm, 0, y, mid, 1, 2600, ('dark', 'a58a5e') if nm == 'rifle' else None, sc, z=.30, dens=1.5)
# the name of the house: brass letters with light behind them
wd = r.letters(BW.at(0, 11.42, 2.08), 'LIBERTY ARMS', 'Gelasio:bold', .95, .14, 'steel', 'd2a55a', side=('steel', '8a6428'), track=.16, dens=2.0); r.panel(Frame(BW([0, 11.88, 2.05]), RY(pi)), wd, .55, 'ffcf90', 6, show=False); [r.spot((lx, 12.2, -9.2), (lx*.9, 11.7, -11), 'ffe2ba', 16, 40, .8) for lx in (-5, 0, 5)]
r.letters(BW.at(0, 10.92, 1.93), 'NEW YORK CITY   •   SINCE 1931', 'Inter:bold', .22, .03, 'steel', 'b98d45', track=.07, dens=3)
# ---------------------------------------------------------------- the counter: pistols on green felt under glass
CT = O.at(0, 0, -5.2); CW = 25.
r.block(CT.at(0, .22, 0), CW-.5, .44, 2.7, 'steel', '0d0e0f', skip='tb', dens=.5); r.block(CT.at(0, 1.1, 0), CW, 1.35, 3.0, 'wood', WALN, tex=walnutH, skip='tbk'); r.flat(Frame(CT([0, 1.9, -1.5]), RY(pi)), CW, 3.4, 'wood', '4a2f1b', tex=walnutH, dens=.6)
n = 62
for i in range(n): r.lathe(Frame(CT([-CW/2+(i+.5)*CW/n, .46, 1.5]), RX(-pi/2)), [(.17, 0), (.17, 1.28)], 'wood', '5a3722', n=9, tex=None, dens=.55)
r.block(CT.at(0, 1.82, 0), CW+.06, .10, 3.1, 'steel', BRASS, skip='b')
for sx in (-1, 1): r.block(CT.at(sx*(CW/2-.08), 2.78, 0), .16, 1.9, 3.0, 'steel', '18191b', skip='tb')
for i in range(1, 5): r.block(CT.at(-CW/2+i*CW/5, 2.78, .15), .07, 1.8, 2.6, 'steel', '18191b', skip='tb', dens=.6)
r.flat(Frame(CT([0, 2.72, -1.30]), O.R), CW-.3, 1.75, 'poly', '1b2a22', dens=.6)
FELT = Frame(CT([0, 2.12, .15]), RX(.24)); r.flat(Frame(FELT.p, FELT.R @ RX(-pi/2)), CW-.35, 2.75, 'poly', '1e4634', tex='ph:Fabric061:1.2:0:0', dens=1.25)
r.block(CT.at(0, 3.62, 1.42), CW, .10, .16, 'steel', BRASS, dens=.6); r.block(CT.at(0, 3.62, -1.35), CW, .12, .34, 'steel', '18191b', dens=.5)
r.panel(Frame(CT([0, 3.55, 1.28]), DN(O).R @ RX(.5)), CW-.4, .10, 'ffeed8', 13, show=True)
side = ['pistol', 'm1911', 'snub', 'makarov', 'taser']; pc = {'pistol': '$0', 'm1911': '$2 200', 'snub': '$4 200', 'makarov': '$900', 'taser': '$1 200'}; tt = {'pistol': 'G17', 'm1911': 'M1911', 'snub': '.357', 'makarov': 'PM', 'taser': 'X26'}
paints = [None, None, None, None, None, ('dark', '9a8258'), None, ('wood', '6b2a1a'), None, None, ('dark', '4d5a3a'), None, ('wood', 'c9b28a'), None, None]
for i in range(15):
    nm = side[(i*2)%5]; xx = -CW/2+(i+.5)*CW/15; lay(r, nm, FELT.at(xx, .0, -.12), -.25, 800, paints[i], 1.12, dens=3.0 if not quick else 1.5); f = FELT.at(xx, .14, .98, RX(-.9)); card(r, f, .55, .27, tt[nm], pc[nm] if nm != 'pistol' else '')
r.pane(CT.at(0, 3.70, 0), CW-.02, .08, 3.05, 'cfe0e6', .86); r.pane(CT.at(0, 2.76, 1.47), CW-.1, 1.62, .05, 'cfe0e6', .9)
r.solid(CT.at(0, 1.87, 0), CW, 3.74, 3.1)
# on the counter: terminal, mat, lamp
T_ = CT.at(5.2, 3.75, -.1); r.box(T_.at(0, .07, 0), 1.0, .12, .7, .04, 'poly', '1a1b1d'); r.tube(np.array([T_([0, .1, 0]), T_([0, .75, .1])]), .06, 'steel', '2b2c2e', n=8)
scr = words(420, 270, '10151c', [('LIBERTY ARMS', 210, 46, 38, 'ffb24a', 'Inter:bold'), ('ОРУЖИЕ И БРОНЯ', 210, 98, 26, 'dfe7ee', 'Inter:bold'), ('КАТАЛОГ', 210, 190, 46, '10151c', 'Inter:bold')]); cv2.rectangle(scr, (90, 155), (330, 225), (1., .70, .29), -1); scr = words(420, 270, scr, [('КАТАЛОГ', 210, 190, 40, '1c1408', 'Inter:bold')])
S_ = Frame(T_([0, 1.05, .12]), RY(pi) @ RX(-.18)); r.box(S_.at(0, 0, 0), 1.5, 1.0, .09, .03, 'poly', '151618'); S2 = Frame(T_([0, 1.05, .12]), RX(-.18)); r.flat(S2.at(0, 0, .055), 1.36, .86, 'poly', '10151c', tex=image(scr), dens=3); r.P[-1]['em'] = np.array([.05, .05, .05]); r.P[-1]['glow'] = True
r.box(CT.at(-1.6, 3.77, .1), 3.4, .05, 1.5, .02, 'poly', '16181a'); lay(r, 'rifle', CT.at(-1.6, 3.80, .1), .08, 1800, ('dark', '9a8258'), .92, dens=2.2)
r.mark('terminal', CT([5.2, 4.4, .4])); r.mark('clerk', (1.2, 3.2, -8.7), pi)
# ---------------------------------------------------------------- left wall (x = -20): cartridges and armour
LW = Frame((-W/2, 0, 0), RY(pi/2)); r.flat(LW.at(0, H/2, 0), D, H, 'poly', GR, tex='ph:Plaster003:8:0:.05')
cols = ['a82a22', '1f4f8a', 'c89a2a', '2f6b3a', '26282b', 'd8d3c4', 'c2571d', '5a3a78']; cal = ['9 MM', '.45 ACP', '5.56', '7.62', '12 GA', '.308', '.357', '.338']
def ammo(k):
    c = cols[k%8]; ink = 'f4efe2' if k%8 not in (5, 2) else '1c1c1c'; im = words(200, 120, c, [(cal[k%8], 100, 56, 52, ink, 'Inter:black'), ('LIBERTY', 100, 100, 18, ink, 'Inter:bold')]); im[8:14] = hexc('d9b265'); return im
AM = [image(ammo(k)) for k in range(8)]
SX = 4.6 # shelves stand from z = 2.2 back to z = -9.8 (x of the wall frame runs towards -z)
for b in range(3):
    F = LW.at(-1.4+b*SX+SX/2-0, 0, 0)
    for sx in (-1, 1): r.block(F.at(sx*(SX/2-.05), 4.8, .75), .10, 9.4, 1.5, 'steel', BLK, skip='b', dens=.6)
    for i, y in enumerate((.55, 2.35, 4.1, 5.85, 7.6, 9.3)):
        r.block(F.at(0, y, .75), SX-.2, .12, 1.45, 'wood', '4a2c1a', tex=walnutH, skip='kb'); r.flat(DN(F.at(0, y-.06, .75)), SX-.2, 1.45, 'wood', '4a2f1b', dens=.5)
        if i: r.panel(Frame(F([0, y-.09, 1.36]), F.R @ RX(pi/2) @ RX(.45)), SX-.3, .06, WARM, 16)
        if i == 5: continue
        xx = -SX/2+.25; k = int(g.integers(0, 8))
        while xx < SX/2-.75:
            w, h, n = g.choice([.52, .60]), g.choice([.34, .40]), int(g.integers(1, 4)); m = int(g.integers(1, 3))
            if g.random() < .12: xx += .5; continue
            for q in range(m):
                for t in range(n): r.block(F.at(xx+w/2, y+.06+h*(t+.5), 1.02+g.uniform(-.03, .03), RY(g.uniform(-.04, .04))), w-.02, h-.01, .62, 'poly', cols[k%8], skip='kb', dens=1.7 if t == 0 or True else 1); [r.P[-4+z_].update(tex=AM[k%8]) for z_ in (0,)]
                xx += w
            k += int(g.integers(1, 3)); xx += .1
    r.flat(F.at(0, 4.9, .03), SX-.2, 9., 'poly', '1a1b1d', dens=.5)
r.solid(LW.at(-1.4+1.5*SX, 4.8, .8), 3*SX, 9.6, 1.6)
r.letters(LW.at(-1.4+1.5*SX, 10.15, .9), 'ПАТРОНЫ', 'Inter:black', .62, .10, 'steel', 'd2a55a', track=.12, dens=1.6)
# armour: two lit niches with body and vest
VT, VC = load(AW+'r68_vest.glb'); q = VT.reshape(-1, 3); vlo, vhi = q.min(0), q.max(0); print('vest', vlo, vhi)
for i, z in enumerate((-4.2, -8.6)):
    F = LW.at(z, 0, 0); r.block(F.at(0, .6, .9), 3.8, 1.2, 1.8, 'wood', WALN, tex=walnutH, skip='kb'); r.flat(F.at(0, 5.4, .04), 3.7, 8.4, 'poly', '2b2d30', tex='ph:Concrete042A:6:0:.2')
    for sx in (-1, 1): r.block(F.at(sx*1.9, 5.2, .9), .14, 9.2, 1.8, 'steel', BLK, skip='b', dens=.6); r.panel(Frame(F([sx*1.80, 5.4, .2]), F.R @ RY(-sx*pi/2) @ RY(sx*.5)), .10, 8.0, 'ffe2bf', 12)
    r.block(F.at(0, 9.85, .9), 3.94, .14, 1.8, 'steel', BLK, dens=.6); r.solid(F.at(0, 1.4, .9), 3.9, 2.8, 1.8)
    # stand: a tailor's bust in dark cloth
    B = F.at(0, 0, 1.0); r.lathe(UPZ(B.at(0, 1.2, 0)), [(0, 0), (.62, 0), (.62, .07), (.08, .12), (.07, 2.3), (0, 2.3)], 'steel', BRASS, n=22)
    prof = [(3.45, .60, .42), (3.8, .74, .50), (4.6, .70, .46), (5.4, .84, .52), (6.1, .98, .55), (6.6, .96, .50), (6.95, .60, .38), (7.12, .30, .30), (7.6, .26, .28), (7.9, .27, .29)]; a = -np.linspace(0, 2*pi, 25); rows = [B(np.stack([rx*np.cos(a), np.full(25, y), rz*np.sin(a)], 1)) for y, rx, rz in prof]; rows = [np.repeat(B([[0, 3.45, 0]]), 25, 0)]+rows+[np.repeat(B([[0, 7.95, 0]]), 25, 0)]; r.add(np.array(rows), 'poly', '2f3135' if i else '4b4538', tex='ph:Fabric066:2:0:0', dens=1.1)
    s_ = 2.45/(vhi[0]-vlo[0]); c = (vlo+vhi)/2; T2 = VT-c; r.mesh(T2, VC if i == 0 else VC*np.array([1.05, 1.0, .8]), Frame(B([0, 5.55, .02]), B.R @ RY(pi)), s_, 'poly', dens=2.0)
    r.flat(F.at(0, .62, 1.81), 1.9, .62, 'poly', 'f2efe6', tex=image(words(420, 137, 'f2efe6', [('БРОНЯ 100' if i == 0 else 'БРОНЯ 50', 210, 48, 62, '1c1c1c', 'Inter:bold'), ('$500' if i == 0 else '$280', 210, 106, 44, '8a2a1c', 'Inter:bold')])), dens=2)
# ---------------------------------------------------------------- right wall (x = 20): the range behind glass
RW = Frame((W/2, 0, 0), RY(-pi/2)); z0, z1, y0, y1 = -9.5, 5.5, 3.0, 9.6 # opening, along x of the wall frame = +z
mx, ox = (z0+z1)/2, z1-z0
for (cx, cy, w, h) in ((mx, y0/2, ox, y0), (mx, (H+y1)/2, ox, H-y1), ((-13+z0)/2, H/2, z0+13, H), ((13+z1)/2, H/2, 13-z1, H)): r.flat(RW.at(cx, cy, 0), w, h, 'poly', GR, tex='ph:Plaster003:8:0:.05')
r.ring(RW.at(mx, (y0+y1)/2, 0), ox, y1-y0, .02, [(.16, -.4), (.16, .16), (-.16, .16), (-.16, -.4)], 'steel', BLK, q=1, crease=20)
for i in (1, 2): r.block(RW.at(z0+ox*i/3, (y0+y1)/2, -.1), .16, y1-y0, .3, 'steel', BLK, skip='tb')
r.pane(RW.at(mx, (y0+y1)/2, -.05), ox, y1-y0, .08, 'bcd4dc', .88); wains(RW.at(mx, 0, 0), ox, 2.7); wains(RW.at((13+z1)/2, 0, 0), 13-z1-.1, 3.6)
RG = Frame((W/2+.4, 0, mx), RY(-pi/2)); L = 34.; RH = 10.4 # x along the wall, -z away into the range
r.flat(UP(RG.at(0, .02, -L/2)), ox+1, L, 'poly', '5c5f62', tex='ph:Concrete034:10:0:.1', dens=.6)
r.flat(DN(RG.at(0, RH, -L/2)), ox+1, L, 'poly', '1e2022', dens=.35); r.flat(RG.at(0, RH/2, -L), ox+1, RH, 'poly', '241c18', tex='ph:Rock030:5:0:.2', dens=.8)
foam = 'pleat:.55'
for sx in (-1, 1): r.flat(Frame(RG([sx*(ox+1)/2, RH/2, -L/2]), RG.R @ RY(-sx*pi/2)), L, RH, 'poly', '2c2f33', tex=foam, dens=.5)
for i in range(5): r.block(RG.at(0, RH-.8, -5-i*6), ox+1, 1.6, .2, 'poly', '33373b', skip='ktlr', dens=.5); r.panel(Frame(RG([0, RH-.15, -7.6-i*6]), DN(RG).R @ RX(.35)), ox-2, .5, 'eaf2ff', 6.5)
lw = ox/3
def target_(X, Y, c, w, h):
    im = np.ones((h, w, 3))*hexc('e9e2cf'); x, y = (X-.5)*1.0, Y*1.6; b = (np.hypot(x/.13, (y-1.30)/.17) < 1) | ((np.abs(x) < .33-.10*np.clip((y-.95)/.2, 0, 1)) & (y > .12) & (y < 1.10)); im[b] = hexc('1d1d1f')
    for q in (.05, .12, .19, .26): d = np.abs(np.hypot(x, y-.72)-q); im[(d < .008) & b] = hexc('e9e2cf')
    rr = np.random.default_rng(4)
    for _ in range(9): a = rr.normal(0, .09, 2); im[np.hypot(x-a[0], y-.74-a[1]) < .018] = hexc('ffffff')*.9
    return im
for i in range(3):
    cx = -ox/2+lw*(i+.5); zt = (-13, -20, -27)[i]; r.flat(RG.at(cx, 5.6, zt), 2.1, 3.36, 'poly', 'e9e2cf', tex=target_, dens=1.6); r.block(RG.at(cx, 7.4, zt), 2.3, .12, .1, 'steel', '2a2b2d'); r.tube(np.array([RG([cx, 7.4, zt]), RG([cx, RH-.2, zt])]), .04, 'steel', '2a2b2d', n=5, round=False, dens=.4); r.spot(RG([cx, RH-.6, zt+4]), RG([cx, 5.4, zt]), 'fff4e2', 85, 17)
    r.block(RG.at(cx, 3.3, -1.6), lw-.3, .16, 1.6, 'wood', '4a2c1a', tex=walnutH, dens=.8); r.flat(RG.at(cx, 1.7, -2.3), lw-.3, 3.1, 'poly', '222428', dens=.4)
    if i: r.block(RG.at(-ox/2+lw*i, 4.8, -2.2), .16, 7., 3.6, 'poly', '2b2e33', skip='b', dens=.7)
    r.letters(RG.at(cx, 8.4, -3.3), str(i+1), 'Inter:black', .9, .06, 'poly', 'f2c14e', dens=1.5); r.spot(RG([cx, RH-.5, -.8]), RG([cx, 3.2, -1.8]), 'ffe0b4', 26, 34)
lay(r, 'pistol', RG.at(-lw, 3.40, -1.6), -.5, 900, None, 1.1); lay(r, 'rifle', RG.at(0, 3.40, -1.6), -.25, 1400, None, 1.0)
r.solid(RW.at(0, H/2, -.3), D, H, .6)
r.letters(RW.at(mx, 10.25, .08), 'ТИР', 'Inter:black', .85, .12, 'steel', 'd2a55a', track=.2, dens=1.6)
# ---------------------------------------------------------------- right front corner: leather, rug, table, prints
rug(r, O.at(12.8, 0, 7.3), 11.2, 7.4); chesterfield(r, Frame((12.8, 0, 10.6), RY(pi)), 8.4); table(r, O.at(12.4, 0, 6.2), 4.2, 2.1, 1.45)
lay(r, 'm1911', O.at(11.6, 1.46, 6.1), .6, 1000, ('wood', '6b2a1a'), 1.1); cat_ = words(300, 400, '16202c', [('LIBERTY', 150, 70, 52, 'e9c27a', 'Gelasio:bold'), ('КАТАЛОГ', 150, 330, 34, 'f2efe6', 'Inter:bold'), ('2026', 150, 372, 24, 'b9a27a', 'Inter')]); r.box(O.at(13.4, 1.50, 6.3, RY(.35)), .95, .07, 1.25, .01, 'poly', 'f2efe6'); r.flat(UP(O.at(13.4, 1.54, 6.3, RY(.35))), .93, 1.23, 'poly', '16202c', tex=image(cat_), dens=2.5)
plant(r, O.at(18.2, 0, 11.2), 5.4); plant(r, O.at(-5.6, 0, 11.7), 4.6, 8)
def blueprint(nm, name, no):
    T, C = gun(nm, 3000); lo, hi = T.reshape(-1, 3).min(0), T.reshape(-1, 3).max(0); w, h = 900, 520; im = np.ones((h, w, 3), np.float32)*hexc('12263d').astype(np.float32); k = min(760/(hi[2]-lo[2]), 250/(hi[1]-lo[1])); X = 450+(T[..., 2]-(lo[2]+hi[2])/2)*k; Y = 250-(T[..., 1]-(lo[1]+hi[1])/2)*k; m = np.zeros((h, w), np.uint8); P_ = np.stack([X, Y], -1); n_ = np.cross(T[:, 1]-T[:, 0], T[:, 2]-T[:, 0]); sh = np.abs(unit(n_)[:, 0]); o = np.argsort(T[..., 0].mean(1)); sm = np.zeros((h, w), np.float32)
    for t in o: cv2.fillConvexPoly(sm, np.round(P_[t]).astype(np.int32), float(.25+.75*sh[t]))
    e = np.hypot(cv2.Sobel(sm, cv2.CV_32F, 1, 0), cv2.Sobel(sm, cv2.CV_32F, 0, 1)); e = np.clip(e*.9, 0, 1); im += e[..., None]*.85+(sm > 0)[..., None]*.05
    for q in range(0, w, 45): im[:, q] += .035
    for q in range(0, h, 45): im[q] += .035
    return words(w, h, im, [(name, 60, 470, 44, 'dfeaf5', 'Gelasio:bold', 'lm'), (no, 840, 470, 26, '8fb0cf', 'Inter', 'rm')])
for x, nm, a, b in ((-16.2, 'ak', 'MODEL 1974', 'FIG. 1'), (-9.2, 'm1911', 'MODEL 1911', 'FIG. 2'), (12.8, 'thompson', 'MODEL 1928', 'FIG. 3')): frame(r, FW.at(-x, 7.4, .02), 5.4, 3.2, blueprint(nm, a, b), BRASS, 'steel', .10, .12, 'efe9da')
for x in (-16.2, -9.2, 12.8): r.lathe(Frame(FW([-x, 9.6, .28]), FW.R @ RX(-pi/2)), [(0, 0), (.09, 0), (.09, .5), (.0, .5)], 'steel', BRASS, n=10); r.spot(FW([-x, 9.9, 1.2]), FW([-x, 7.0, 0]), 'ffdcae', 17, 52, .8)
# left front corner: a safe and boxes
SF = Frame((-17.2, 0, 10.9), RY(pi)); r.box(SF.at(0, 3.1, 0), 3.6, 6.0, 2.9, .10, 'steel', '1d2b25', tex='ph:Metal046B:4:0:.1'); r.ring(SF.at(0, 3.1, 1.46), 3.0, 5.4, .1, [(.05, 0), (.05, .06), (-.05, .06), (-.05, 0)], 'steel', BRASS, q=2); G = SF.at(.0, 3.2, 1.46); r.lathe(G, [(.0, .3), (.18, .3), (.2, .26), (.2, 0)], 'steel', BRASS, n=16)
for k in range(5): a = k*2*pi/5; r.tube(np.array([G([0, 0, .22]), G([.78*math.cos(a), .78*math.sin(a), .22])]), .05, 'steel', BRASS, n=8); r.lathe(Frame(G([.86*math.cos(a), .86*math.sin(a), .10]), G.R), [(0, 0), (.09, .02), (.11, .12), (.09, .24), (0, .26)], 'steel', '1a1a1a', n=10)
r.lathe(SF.at(0, 5.0, 1.46), [(0, .16), (.3, .16), (.34, .1), (.34, 0)], 'steel', 'c9ccd0', n=20); r.letters(SF.at(0, 1.35, 1.47), 'LIBERTY', 'Gelasio:bold', .3, .02, 'steel', BRASS, dens=2); r.solid(SF.at(0, 3.1, 0), 3.7, 6.2, 3.0)
def crate(F, w, h, d, txt):
    st = words(400, int(400*h/w), np.clip(cv2.resize(photo('Planks033B')[0][:512, :1024], (400, int(400*h/w)))*np.array([.85, .85, .72]), 0, 1), [(txt, 200, 200*h/w, 54, '20221c', 'Inter:black')]); r.block(F.at(0, h/2, 0), w, h, d, 'wood', '6b5a3a', tex='ph:Planks033B:4:0:.6', skip='b'); r.P[-5]['tex'] = image(st) if True else None
    for sx in (-1, 1): r.block(F.at(sx*(w/2-.14), h/2, d/2+.05), .28, h, .10, 'wood', '5a4a2e', tex='ph:Planks033B:3:1.57:.6', skip='k')
    r.solid(F.at(0, h/2, 0), w, h, d)
crate(O.at(-13.6, 0, 11.2, RY(pi-.12)), 2.9, 1.5, 1.9, '7.62 × 39'); crate(O.at(-13.5, 1.5, 11.25, RY(pi+.16)), 2.5, 1.2, 1.7, '12 GA')
# ---------------------------------------------------------------- light on rails
rot_ = lambda z: (lambda u: (u, 6.3, z))
track(r, -18, 18, H-1.05, -7.9, [-16.2, -11, -7.6, -5.2, 5.2, 7.6, 11, 16.2], lambda u: (u*(.42 if abs(u) < 6 else .99), 6.6, -12.9), 'ffe6c6', 95, 29)
track(r, -14, 14, H-1.05, -1.5, [-10, -5, 0, 5, 10], lambda u: (u, 2.4, -4.2), 'ffe9d0', 62, 26)
track(r, -18, 18, H-1.05, 6.6, [-16, -12.5, -3, 3, 10, 15], lambda u: (u*.98, .5, 9.2 if abs(u) > 8 else 3.), 'ffe6c6', 85, 30)
track(r, -8, 9, H-1.05, -14.6+0, [-6, -2, 3, 7], lambda u: (-19.5, 4.5, -u), 'ffe1b8', 40, 25, axis='z')
r.panel(Frame((0, H-.95, 2.6), DN(O).R), 24, .5, 'ffe9d0', 3.4)
for (p, c, rg, b) in (((0, 8.2, -3.2), 'ffe0b8', 18, .55), ((0, 9.5, 5.5), 'ffe6cc', 20, .45), ((13, 9, 6), 'ffdcae', 14, .35), ((-14, 9, 2), 'ffe0b8', 15, .35)): r.bulb(p, c, rg, b)
# walls one cannot walk through
r.solid(O.at(0, H/2, D/2+.4), W, H, .8); r.solid(O.at(0, H/2, -D/2-.4), W, H, .8); r.solid(O.at(-W/2-.4, H/2, 0), .8, H, D); r.solid(O.at(0, -.5, 0), W+2, 1, D+2); r.solid(O.at(0, H+.5, 0), W+2, 1, D+2)
for x_ in range(-15, 16, 6):
    for z_ in (-8, -3, 2, 7): r.panel(Frame((x_, H-1.6, z_), DN(O).R), 5, 4, 'fff0de', .50, show=False)
for q in r.lights: q['c'] *= 3.2
if __name__ == '__main__':
    if quick: r.bake(dens=14, pages=2, rays=49, bounces=2, expo=1.0)
    else: r.bake(dens=26, pages=6, rays=144, bounces=3, mul=2, expo=1.3)
    r.out()
    V_ = [((0, 6.6, 11.5), (0, 5.2, -13), 78), ((-3, 5.2, 1.5), (-1.5, 4.6, -12), 72), ((3, 6, 0), (-20, 4.6, -1.5), 78), ((-6, 6, -1), (22, 5.2, -1), 78), ((-6, 6.5, -2), (12, 3.6, 13), 78), ((0, 6.2, -2), (-17, 3.8, 13), 78)]
    for i, (a, b, f) in enumerate(V_): r.view(a, b, f, path=f'/home/claude/rooms/out/arms_v{i}.png')
