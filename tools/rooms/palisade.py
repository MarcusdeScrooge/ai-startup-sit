from props import *
pi = math.pi; quick = '--quick' in sys.argv; W, D, H = 38., 27., 13.; O = Frame(); g = np.random.default_rng(3)
r = Room('room_palisade', eye=(0, 6, 0)); BLK, OAK, COR, WHT = '24262a', 'c39a6b', 'e0603f', 'ece8e1'; oak, oakv = 'ph:Wood051:5:0:.2', 'ph:Wood051:5:0:.2'; pl = dict(tex='ph:Plaster001:9:0:0'); ter = 'ph:Terrazzo018:5:0:1'
stock('palisade', 'look_1_1', 'look_1_9', 'look_1_3', 'look_1_6', 'look_1_10', 'look_1_5', 'look_1_8', 'look_1_2', 'look_1_11', 'look_1_4', 'look_1_7', pants=('look_2_1', 'look_2_3', 'look_2_4', 'look_2_5', 'look_2_2'))
def big(F, x=1.62, y=1.12, z=2.5): G = Frame(F([0, 0, 0]), F.R); G.R = G.R @ np.diag([x, y, z]); return G
r.flat(UP(O), W, D, 'poly', 'c9c5bd', tex='ph:Concrete034:11:0:.1', dens=.95); r.flat(DN(O.at(0, H, 0)), W, D, 'poly', 'e9e6e0', dens=.5, **pl)
# a rounded carpet the colour of the house, thick lines of light in the ceiling
def slab(F, w, h, rad, d, col):
    a = np.linspace(0, pi/2, 9); q = [(sx*(w/2-rad)+rad*math.cos(t+k*pi/2), sy*(h/2-rad)+rad*math.sin(t+k*pi/2)) for k, (sx, sy) in enumerate(((1, 1), (-1, 1), (-1, -1), (1, -1))) for t in a]; r.solidpoly(F, earcut(q), [np.array(q)], d, 'poly', col, dens=.9, tex='ph:Fabric066:2:0:0')
for w_, h_, d_, c_ in ((13, 9, .03, COR), (11.9, 7.9, .045, 'f4ead9'), (11.5, 7.5, .06, COR)): slab(UP(O.at(0, 0, 3.4)), w_, h_, 2.3-(13-w_)/2, d_, c_)
for z, x0, x1 in ((-7.5, -15, 15), (0, -15, 15), (7.5, -15, 15)): r.block(O.at(0, H-.06, z), x1-x0+.3, .14, .7, 'steel', BLK, skip='t', dens=.5); r.panel(Frame((0, H-.14, z), DN(O).R), x1-x0, .42, 'fff4e6', 6)
# ---- end wall: arches in three colours, the name as a tube of light
BW = Frame((0, 0, -D/2)); r.flat(BW.at(0, H/2, 0), W, H, 'poly', WHT, dens=.7, **pl)
def arch(F, w, h, d, col, line=None): # solid round arch standing on the floor
    a = np.linspace(pi, 0, 19); R0 = w/2; o = np.concatenate([[[-R0, 0]], np.stack([R0*np.cos(a), h-R0+R0*np.sin(a)], 1), [[R0, 0]]]); r.solidpoly(F, earcut([tuple(p) for p in o]), [o[::-1] if .5*np.sum(o[:, 0]*np.roll(o[:, 1], -1)-np.roll(o[:, 0], -1)*o[:, 1]) < 0 else o], d, 'poly', col, dens=1.0)
arch(BW.at(-12.6, 0, 0), 9.6, 10.6, .5, 'd9b48a'); arch(BW.at(0, 0, 0), 12.4, 12.2, .8, COR); arch(BW.at(12.6, 0, 0), 9.6, 10.6, .5, '8fae9b')
def tube_(F, text, fam, h, col, power, r0=.07): # neon: outline of the letters as thin glowing bars
    gl, w = glyphs(text, fam, h, .18)
    for o, hs in gl:
        for L in [o]+hs: P = np.concatenate([L, L[:1]])-[w/2, 0]; r.tube(F(np.c_[P, np.full(len(P), .12)]), r0, 'poly', col, n=6, round=False, dens=.6); r.P[-1]['em'] = lin(hexc(col))*1.9; r.P[-1]['cast'] = False
    r.panel(F.at(0, h/2, .25), w, h*.8, col, power, show=False); r.panel(Frame(F([0, h/2, .16]), F.R @ RY(pi)), w, h*.8, col, power*.8, show=False)
tube_(BW.at(0, 7.4, .85), 'PALISADE', 'Jost:Bold', 1.42, 'fff1dc', 2.4); r.letters(BW.at(0, 6.35, .82), 'STREET GOODS  •  NYC', 'Jost:SemiBold', .42, .04, 'poly', 'fff1dc', track=.12, dens=2.4)
# counter of terrazzo
CT = O.at(0, 0, -8.6); r.box(CT.at(0, 1.8, 0), 10.5, 3.6, 2.5, .5, 'poly', 'ffffff', q=5, tex=ter, skip='b', dens=1.3); r.box(CT.at(0, 3.68, 0), 10.9, .16, 2.9, .07, 'wood', OAK, tex=oak); r.solid(CT.at(0, 1.88, 0), 10.9, 3.76, 2.9)
S_ = Frame(CT([3.4, 4.35, .15]), RX(-.22)); r.box(S_, 1.5, 1.05, .08, .03, 'steel', BLK); r.flat(S_.at(0, 0, .05), 1.36, .9, 'poly', 'e0603f', tex=image(words(408, 270, COR, [('PALISADE', 204, 84, 52, 'fff1dc', 'Jost:Bold'), ('КАТАЛОГ', 204, 190, 44, 'fff1dc', 'Inter:bold')])), dens=3); r.P[-1]['emt'] = .5; r.block(CT.at(3.4, 3.8, 0), .9, .1, .7, 'steel', BLK)
for i, c in enumerate(('e0603f', 'f4ead9', '8fae9b')): r.block(CT.at(-3.9+i*1.05, 4.45, -.1+.1*i, RY(.2-.2*i)), .85, 1.35, .45, 'poly', c, tex=None, dens=1.4); r.tube(np.array([CT([-4.1+i*1.05, 5.12, 0]), CT([-4.05+i*1.05, 5.5, 0]), CT([-3.75+i*1.05, 5.5, 0]), CT([-3.7+i*1.05, 5.12, 0])]), .025, 'poly', BLK, n=5)
r.mark('terminal', CT([0, 4.4, .6])); r.mark('clerk', (0, 3.2, -11.2), pi)
# ---- left wall: rails over a bench of oak, shelves with folded things
LW = Frame((-W/2, 0, 0), RY(pi/2)); r.flat(LW.at(0, H/2, 0), D, H, 'poly', WHT, dens=.6, **pl); PAL = ['e0603f', '2f4a6b', 'd8b04a', '8fae9b', '24262a', 'ece8e1', '7a3f5c', '5b6f86', 'b6563c', '3b5a48', 'cfc4b2', 'd98e73']
kinds = ['hoodie', 'jacket', 'tee', 'shirt', 'hoodie', 'coat', 'tee', 'jacket', 'pants']
for k, z in enumerate((-8.2, 0, 8.2)):
    F = LW.at(z, 0, 0); r.block(F.at(0, 5.3, .06), 7.2, 9.6, .12, 'wood', OAK, tex=oak, skip='k', dens=.7); r.block(F.at(0, 9.0, .8), 7.2, .14, 1.6, 'wood', OAK, tex=oak, skip='k'); r.panel(Frame(F([0, 8.9, 1.35]), F.R @ RX(pi/2) @ RX(.45)), 6.9, .1, 'fff0dc', 16)
    base = [PAL[(i*5+k*3) % 12] for i in range(16)]; its = [(kinds[(i*2+k) % 9], base[i]) for i in range(15)]; rail(r, F.at(0, .2, 1.5), 6.8, 7.4, its[:15], metal=BLK, legs=False, seed=20+k); [(hung(r, big(F.at(x, 7.5, 2.35), 1.25, 1.2, 1.3), n_, dens=2.6, seed=3+k), r.tube(np.array([F([x, 7.6, 1.5]), F([x, 7.6, 2.4])]), .04, 'steel', BLK, n=7)) for x, n_ in zip((-2.0, 2.0), (('look_1_8', 'look_1_9'), ('look_1_11', 'look_1_10'), ('look_1_3', 'look_1_4'))[k])]
    for sx in (-1, 1): r.block(F.at(sx*3.45, 8.2, .8), .08, 1.6, .08, 'steel', BLK)
    r.box(F.at(0, .75, 1.3), 7.2, 1.3, 2.2, .06, 'wood', OAK, tex=oak, skip='bk'); r.solid(F.at(0, 1.2, 1.2), 7.2, 2.4, 2.5)
    for i in range(4): folded(r, F.at(-2.5+i*1.65, 1.41, 1.4), [PAL[(i+k*2+j*3) % 12] for j in range(int(g.integers(2, 5)))], seed=i+k*7, w=1.3, d=1.05)
    for i in range(3): (r.thing(skin('hat', height=.6), F.at(-2.2+i*2.2, 9.08, .85, RY(i)), 800, dens=1.6, tint=lambda c, i=i: c*.4+hexc(PAL[i*2+1])*(.35+c.mean(1, keepdims=True)*1.6)) if (i+k) % 2 else r.thing(skin('bag1', height=1.5), F.at(-2.2+i*2.2, 9.08, .85, RY(.3*i)), 1600, dens=1.5, tint=lambda c, i=i: hexc(PAL[(i*4+k) % 12])*(.35+c*1.0)))
# ---- right wall: shoes on lit shelves, glasses, caps
RW = Frame((W/2, 0, 0), RY(-pi/2)); r.flat(RW.at(0, H/2, 0), D, H, 'poly', WHT, dens=.6, **pl); F = RW.at(-3.6, 0, 0); r.block(F.at(0, 5.4, .06), 14.6, 9.4, .12, 'poly', '8fae9b', skip='k', dens=.6)
for j in range(4):
    y = 1.6+j*2.05; r.block(F.at(0, y, .75), 14.2, .12, 1.4, 'wood', OAK, tex=oak, skip='k'); r.panel(Frame(F([0, y+1.93, .95]), F.R @ RX(pi/2) @ RX(.3)), 13.9, .09, 'fff0dc', 14)
    for i in range(7):
        x = -6.0+i*2.0
        if j < 3:
            c_, a_ = PAL[(i*3+j*5) % 12], PAL[(i*7+j*2+4) % 12] if (i+j) % 3 else 'f1efe9'
            for sd in (-1, 1): sneaker(r, F.at(x+.02*sd, y+.07, .75-.36*sd, RY(.42)), 1.4, c_, a_ if a_ != c_ else 'f1efe9', side=sd)
        else: r.thing(skin(('beanie', 'hat', 'bag3', 'bag1')[i % 4], height=(.75, .6, .9, 1.3)[i % 4]), F.at(x, y+.07, .75, RY(.4)), 1100, dens=1.7, tint=lambda c, i=i: c*.45+hexc(PAL[(i*5+2) % 12])*(.25+c.mean(1, keepdims=True)*1.2))
r.solid(F.at(0, 4.8, .7), 14.4, 9.6, 1.5)
G = RW.at(8.2, 0, 0); r.block(G.at(0, 5.6, .06), 7.2, 7.2, .12, 'poly', COR, skip='k', dens=.7) # frames for the eyes
for j in range(3):
    y = 3.6+j*1.9; r.block(G.at(0, y, .5), 6.6, .08, .9, 'steel', 'f4ead9', skip='k'); r.panel(Frame(G([0, y+1.7, .8]), G.R @ RX(pi/2) @ RX(.4)), 6.3, .06, 'fff0dc', 10)
r.thing(skin('shades', length=6.0), G.at(0, 3.65, .55), 4500, dens=2.4); r.thing(skin('shades', length=6.0), G.at(0, 5.55, .55), 4500, dens=2.4); r.thing(skin('shades', length=6.0), G.at(0, 7.45, .55), 4500, dens=2.4)
r.solid(G.at(0, 4.8, .4), 6.8, 9.6, 1.0)
# ---- fitting rooms beside the door, curtains
FW = Frame((0, 0, D/2), RY(pi)); 
r.flat(FW.at(0, H/2, 0), W, H, 'poly', WHT, dens=.6, **pl)
def curtain(F, w, h, col): n = int(w*22); x = np.linspace(-w/2, w/2, n); z = .16*np.sin(x*9.5)+.05*np.sin(x*23+1); r.add(np.array([F(np.stack([x, np.full(n, y), z*(1.1-.35*y/h)], 1)) for y in np.linspace(0, h, 4)]), 'poly', col, tex='ph:Fabric066:1.4:0:0', dens=1.0, crease=70, out=F([0, h/2, 60]))
for sx in (-1, 1):
    K = FW.at(sx*13.2, 0, 0)
    for qx in (-3.0, 3.0): r.block(K.at(qx, 4.4, 1.6), .2, 8.8, 3.2, 'wood', OAK, tex=oak, skip='b', dens=.7)
    r.block(K.at(0, 8.9, 1.6), 6.4, .24, 3.4, 'wood', OAK, tex=oak); r.tube(np.array([K([-2.9, 8.3, 3.0]), K([2.9, 8.3, 3.0])]), .05, 'steel', BLK, n=7); curtain(K.at(-.4 if sx < 0 else .4, .15, 3.0), 5.0, 8.1, '3b5a48' if sx < 0 else COR); r.solid(K.at(0, 4.5, 1.6), 6.4, 9, 3.4); r.letters(K.at(0, 9.3, 3.25), 'ПРИМЕРОЧНАЯ', 'Jost:Bold', .45, .05, 'poly', BLK, track=.08, dens=2.2)
def day(X, Y, c, w, h): im = np.ones((h, w, 3))*hexc('dfe8f0'); im *= (.45+.65*Y)[..., None]; im[Y < .2] *= .6; return cv2.GaussianBlur(np.clip(im, 0, 1).astype(np.float32), (0, 0), max(1, w*.03))
for sx in (-1, 1):
    P = FW.at(sx*2.4, 5.0, .02); r.flat(P, 4.8, 10, 'poly', 'dfe8f0', tex=day, dens=.8); r.P[-1]['emt'] = .55; r.ring(P, 4.6, 9.8, .03, [(.12, 0), (.12, .2), (-.12, .2), (-.12, .03)], 'steel', BLK, q=1, crease=20); r.tube(np.array([FW([sx*.45, 3.2, .2]), FW([sx*.45, 3.2, .5]), FW([sx*.45, 6.6, .5]), FW([sx*.45, 6.6, .2])]), .07, 'steel', BLK, n=8)
for sx in (-1, 1): r.block(FW.at(sx*5.5, 5.1, .1), 1.4, 10.2, .3, 'poly', COR, skip='kb')
r.panel(FW.at(0, 5, .3), 8.6, 9.4, 'cfe0f2', .9, show=False); r.mark('out', FW([0, 4, .8])); r.mark('in', (0, 3.2, 9.8), 0.)
# ---- the middle: tables, a tree of clothes, plinths for the figures
for i, (x, z) in enumerate(((-6.4, 3.4), (6.4, 3.4))):
    T_ = O.at(x, 0, z); r.box(T_.at(0, 1.2, 0), 5.2, 2.4, 3.0, .35, 'poly', 'ffffff', q=4, tex=ter, skip='b', dens=1.2); r.box(T_.at(0, 2.46, 0), 5.6, .14, 3.4, .06, 'wood', OAK, tex=oak); r.solid(T_.at(0, 1.27, 0), 5.6, 2.54, 3.4)
    for j in range(8): folded(r, T_.at(-2.0+(j%4)*1.33, 2.53, -.75+(j//4)*1.45), [PAL[(j*3+q*2+i*5) % 12] for q in range(2+(j+i) % 4)], seed=j+i*9, w=1.12, d=.98)
for i, (x, z, c) in enumerate(((-11.2, -8.4, COR), (11.2, -8.4, '8fae9b'), (0, 4.0, 'f4ead9'))): r.lathe(UPZ(O.at(x, 0, z)), [(1.9, 0), (1.9, .62), (1.8, .72), (0, .72)], 'poly', c, n=34, **pl); r.mark(f'look{i+1}', (x, .72+3.0, z), 0 if False else pi); r.solid(O.at(x, .36, z), 3.2, .72, 3.2); r.spot((x*.8, 12.4, z+5), (x, 3.4, z), 'fff0dc', 170, 24, .7)
plant(r, O.at(16.9, 0, -11.2), 6.0, 4, 'd98e73', '3f7a45'); plant(r, O.at(-16.9, 0, 11.6), 5.6, 6, 'ece8e1', '3f7a45') if False else None; plant(r, O.at(-16.9, 0, -11.4), 6.0, 7, 'd8b04a', '3f7a45')
r.thing(skin('stool', height=2.6), O.at(6.6, 0, -8.9), 1600, dens=1.4)
track(r, -16, 16, H-.4, -3.4, [-13, -8, -3, 3, 8, 13], lambda u: (u*1.02, 5.0, -13.2) if abs(u) < 9 else (u*1.4, 4.5, -8), 'fff0dc', 80, 28); track(r, -16, 16, H-.4, 4.2, [-14, -10, -6, 6, 10, 14], lambda u: (u*1.36, 4.4, 1.) if abs(u) > 9 else (u, 2.4, 3.4), 'fff0dc', 85, 27)
for x_ in (-12, 0, 12):
    for z_ in (-7, 7): r.panel(Frame((x_, H-.9, z_), DN(O).R), 8, 8, 'fff6ea', .75, show=False)
for p, c, rg, b in (((0, 9, 2), 'fff0dc', 24, .45), ((-12, 8.5, 0), 'fff0dc', 16, .3), ((12, 8.5, 0), 'fff0dc', 16, .3)): r.bulb(p, c, rg, b)
r.solid(O.at(0, -.5, 0), W+2, 1, D+2); r.solid(O.at(0, H+.5, 0), W+2, 1, D+2); r.solid(O.at(0, H/2, D/2+.4), W, H, .8); r.solid(O.at(0, H/2, -D/2), W, H, 1.6)
for sx in (-1, 1): r.solid(O.at(sx*(W/2+.4), H/2, 0), .8, H, D)
for q in r.lights: q['c'] *= 1.35
if __name__ == '__main__':
    if quick: r.bake(dens=13, pages=3, rays=49, bounces=2)
    else: r.bake(dens=25, pages=7, rays=121, bounces=3, mul=2, expo=1.05)
    r.out(); A = [((0, 6.2, 12.2), (0, 5.4, -14), 84), ((7, 6, 7), (-20, 4.6, -1), 82), ((-7, 6, 7), (20, 4.8, -1), 82), ((3, 6, -6), (-2, 4.8, 14), 86)]; v = [r.view(a, b, f, 960, 600) for a, b, f in A]; cv2.imwrite('/home/claude/rooms/out/palisade_all.png', np.vstack([np.hstack(v[:2]), np.hstack(v[2:])])[..., ::-1])
