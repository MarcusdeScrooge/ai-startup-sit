"""R170: the cargo truck: tractor ("Semi Truck 1980" by CMBC, CC BY 4.0), our own trailer one walks into, its door leaves, a ramp, the crates in it, a bag and the boot of a car from inside.
Origin of the truck: on the ground under the rear doors; the truck looks to -z, the doors to +z. python3 truck.py NAME [--quick]   names: truck leafL leafR ramp tv tech shoes watch art tools bag well lid"""
from fronts import *
import fronts
def finish(r, name, cam, **k): fronts.finish(r, name, (cam*4)[:4], **k) # the sheet holds four views
WH, NV, AM, DK, GY, AL = 'e6e9ec', '14213d', 'f2a32c', '1d2024', 'b9bdc2', 'c6cacf'
FL, TOP, HW, LEN = 4.5, 14.1, 4.7, 46.
def word(w, h, bg, items): return image(words(w, h, bg, items))
def owl(r, F, s): # the sign of NIGHT OWL FREIGHT: two eyes, brows, a beak
    for sx in (-1, 1):
        r.lathe(F.at(sx*.52*s, 0, 0), [(0, .05), (.46*s, .05), (.46*s, 0)], 'poly', AM, n=26, dens=1.6); r.lathe(F.at(sx*.52*s, 0, .05), [(0, .03), (.24*s, .03), (.24*s, 0)], 'poly', '0c111c', n=20, dens=1.6); r.lathe(F.at(sx*.45*s, .09*s, .09), [(0, .02), (.07*s, .02), (.07*s, 0)], 'poly', 'ffffff', n=10, dens=1.6)
        p = np.array([[sx*.02, .36], [sx*1.12, .78], [sx*1.0, .46], [sx*.5, .50]])*s; p = p if .5*np.sum(p[:, 0]*np.roll(p[:, 1], -1)-np.roll(p[:, 0], -1)*p[:, 1]) > 0 else p[::-1]; r.solidpoly(F, earcut([tuple(q) for q in p]), [p], .07, 'poly', 'f4f1e8', dens=1.6)
    p = np.array([[-.13, -.12], [0, -.52], [.13, -.12]])*s; r.solidpoly(F, earcut([tuple(q) for q in p]), [p], .09, 'poly', 'f4f1e8', dens=1.6)
def wheel(r, x, z, rad=1.9):
    F = Frame((x, rad, z), RY(pi/2)) # the axis along x
    for k in (-1, 1): r.lathe(F.at(0, 0, k*.55-.42), [(rad*.56, 0), (rad*.9, 0), (rad, .12), (rad, .72), (rad*.9, .84), (rad*.56, .84)], 'poly', '141517', n=26, dens=.9)
    r.lathe(F.at(0, 0, .9 if x > 0 else -.9, None if x > 0 else RY(pi)), [(rad*.58, .1), (rad*.50, -.1), (rad*.30, -.22), (rad*.24, .12), (rad*.12, .24), (0, .24)], 'steel', GY, n=24, dens=1.4)
def truck():
    r = Room('cargo_truck', eye=(0, 9, -20)); r.sky = (1.1, 1.1, 1.12); con = 'ph:Concrete034:9:0:0'
    a = np.radians(46); T = Skin('/home/claude/cand170/cand/r170_semi80.glb', turn=turned(a+np.pi), height=13.2); print('tractor', T.size); r.thing(T, O.at(0, 0, -36.8-T.size[2]/2, RY(0)), 26000, 1., 2.0, crease=42)
    B = O.at(0, 0, -LEN/2) # the box
    def side(w, h, flip): # livery of a side wall
        return word(int(w*40), int(h*40), WH, [])
    for sx in (-1, 1):
        S = Frame((sx*HW, (FL+TOP)/2, -LEN/2), RY(sx*pi/2)); h = TOP-FL
        r.flat(S, LEN, h, 'steel', WH, dens=.8); r.flat(Frame(S([0, 0, -.16]), S.R @ RY(pi)), LEN, h, 'poly', 'd9c49c', tex='ph:Wood066:5:0:.15', dens=.7)
        for i in range(int(LEN/2)+1): r.block(S.at(-LEN/2+i*2, 0, .04), .14, h, .09, 'steel', 'd3d7db', skip='ktb', dens=.5)
        r.block(S.at(0, -.55, .06), LEN-.4, 3.3, .11, 'steel', NV, skip='k', dens=1.0); r.block(S.at(0, 1.35, .07), LEN-.4, .22, .12, 'steel', AM, skip='k', dens=.8); r.block(S.at(0, -2.45, .07), LEN-.4, .22, .12, 'steel', AM, skip='k', dens=.8)
        r.letters(S.at(3.2, -1.15, .12), 'NIGHT OWL FREIGHT', 'Jost:Bold', 1.75, .05, 'poly', 'f4f1e8', track=.1, dens=1.6); owl(r, S.at(-16.2 if sx > 0 else -16.2, -.5, .12), 1.35); r.letters(S.at(12.5, 2.6, .1), 'NEW YORK  •  ALL NIGHT LONG', 'Jost:SemiBold', .72, .03, 'poly', NV, track=.1, dens=1.6)
        for y in (h/2-.12, -h/2+.15): r.block(S.at(0, y, .1), LEN+.2, .34, .26, 'steel', AL, skip='k', dens=.6)
        for i in range(12): r.flat(S.at(-LEN/2+2+i*3.8, -h/2+.16, .24), 1.5, .17, 'poly', 'c2281f' if i % 2 else 'f4f4f4', dens=1.2)
        for z in (-21, -7, 7, 21): r.box(S.at(z, h/2-.12, .28), .5, .2, .12, .03, 'poly', AM, q=1, dens=1.5); r.P[-1]['em'] = np.array([.5, .25, .04])
        r.flat(S.at(-6, -h/2-1.55, -.3), 20, 2.3, 'steel', 'dfe3e6', dens=.5); r.flat(Frame(S([-6, -h/2-1.55, -.34]), S.R @ RY(pi)), 20, 2.3, 'steel', 'dfe3e6', dens=.3) # skirt
        r.solid(S.at(0, 0, 0), LEN, h, .3)
        for y in (2.1, -1.2): r.block(Frame(S([0, y, -.24]), S.R @ RY(pi)), LEN-1, .42, .07, 'steel', '9aa0a6', skip='k', dens=.7); [r.flat(Frame(S([-LEN/2+1.5+i*1.0, y, -.285]), S.R @ RY(pi)), .4, .12, 'poly', '2a2c30', dens=.8) for i in range(int(LEN-2))]
    # floor, roof, front wall
    r.flat(UP(O.at(0, FL, -LEN/2)), 2*HW, LEN, 'poly', 'b89a72', tex='ph:Wood066:7:0:.1', dens=.9); r.flat(DN(O.at(0, FL-.5, -LEN/2)), 2*HW, LEN, 'steel', '3a3d42', dens=.3); r.solid(O.at(0, FL-.25, -LEN/2), 2*HW, .5, LEN)
    r.flat(UP(O.at(0, TOP+.1, -LEN/2)), 2*HW, LEN, 'steel', 'eef0f2', dens=.4); r.flat(DN(O.at(0, TOP-.1, -LEN/2)), 2*HW, LEN, 'poly', 'f1f2f0', dens=.5); r.solid(O.at(0, TOP, -LEN/2), 2*HW, .3, LEN)
    r.flat(O.at(0, (FL+TOP)/2, -LEN+.16), 2*HW, TOP-FL, 'poly', 'd9c49c', tex='ph:Wood066:5:0:.15', dens=.8); r.flat(Frame((0, (FL+TOP)/2, -LEN), RY(pi)), 2*HW, TOP-FL, 'steel', WH, dens=.6); r.solid(O.at(0, (FL+TOP)/2, -LEN), 2*HW, TOP-FL, .3)
    R_ = Frame((0, 11.0, -LEN-.1), RY(pi)); r.box(R_.at(0, 0, .5), 7.0, 5.0, 1.1, .2, 'steel', WH, q=2, skip='k', dens=.8); [r.block(R_.at(0, -1.6+i*.42, 1.08), 5.8, .16, .1, 'poly', '2a2c30', skip='k', dens=.6) for i in range(7)]; r.letters(R_.at(0, 1.75, 1.08), 'KEEP COLD', 'Jost:Bold', .5, .03, 'poly', NV, dens=2)
    for k in range(4): # light strips in the ceiling
        z = -5.5-k*11.5; r.block(O.at(0, TOP-.2, z), .5, .12, 5.5, 'poly', 'ffffff', skip='t', dens=1.); r.P[-1]['em'] = np.array([1.6, 1.55, 1.4]); r.panel(Frame((0, TOP-.3, z), DN(O).R), .6, 5.4, 'fff4e0', 11, show=False)
    # the frame of the doors, lamps, bumper
    for sx in (-1, 1): r.block(O.at(sx*(HW-.1), (FL+TOP)/2, .1), .5, TOP-FL+.5, .5, 'steel', AL, dens=.8)
    r.block(O.at(0, TOP+.1, .1), 2*HW+.3, .6, .5, 'steel', AL, dens=.8); r.block(O.at(0, FL-.3, .1), 2*HW+.3, .6, .5, 'steel', AL, dens=.8)
    for x in (-.9, 0, .9, -4.3, 4.3): r.box(O.at(x, TOP+.1, .38), .46, .2, .1, .03, 'poly', 'c21f1a', q=1, dens=1.6); r.P[-1]['em'] = np.array([.7, .05, .03])
    for sx in (-1, 1):
        for k, c, e in ((0, 'c21f1a', (.55, .04, .03)), (1, 'c21f1a', (.55, .04, .03)), (2, 'ffb03a', (.5, .26, .04))): r.lathe(O.at(sx*(4.2-k*.72), FL-.3, .36), [(0, .09), (.2, .08), (.27, 0)], 'poly', c, n=14, dens=1.6); r.P[-1]['em'] = np.array(e)
        r.block(O.at(sx*2.6, 2.4, -.3), .3, 2.6, .3, 'steel', '2a2d32', dens=.6); r.flat(O.at(sx*3.7, 1.9, -3.0), 2.0, 2.4, 'poly', '17181b', dens=1.); r.flat(Frame((sx*3.7, 1.9, -3.04), RY(pi)), 2.0, 2.4, 'poly', '17181b', dens=.5); owl(r, O.at(sx*3.7, 1.9, -2.99), .62)
    r.block(O.at(0, 1.5, -.3), 8.6, .42, .42, 'steel', '2a2d32', dens=.7); [r.flat(O.at(-3.7+i*1.06, 1.5, -.08), .95, .24, 'poly', 'c2281f' if i % 2 else 'f4f4f4', dens=1.2) for i in range(8)]
    r.flat(O.at(0, FL-.3, .37), 1.7, .5, 'poly', 'ffffff', tex=word(340, 100, 'f4f1e8', [('OWL-170', 170, 50, 62, NV, 'Jost:Bold')]), dens=3)
    for z in (-7.2, -11.6):
        for sx in (-1, 1): wheel(r, sx*3.75, z)
        r.tube(np.array([[-3, 1.9, z], [3, 1.9, z]]), .32, 'steel', '24262a', n=8, dens=.5)
    for sx in (-1, 1):
        r.block(O.at(sx*1.5, 3.6, -LEN/2), .4, .9, LEN-4, 'steel', '2a2d32', dens=.35); r.block(O.at(sx*3.1, 2.4, -32), .5, 3.6, .5, 'steel', '4a4d52', dens=.6); r.box(O.at(sx*3.1, .2, -32), 1.1, .3, 1.1, .05, 'steel', '4a4d52', dens=.6)
    r.solid(O.at(0, 2.2, -9.4), 9.2, 4.2, 9); r.solid(O.at(0, 6.4, -36-15), 9.2, 12.8, 28)
    for z in (-10, -32): r.bulb((0, TOP-1.4, z), 'fff2dc', 24, 1.1)
    for i, (x, z) in enumerate([(-3.0, -44), (-.4, -44), (2.7, -43.5), (-3.0, -38.5), (2.9, -37.5), (-2.9, -32), (2.8, -30.5), (-3.0, -25), (2.9, -23), (0, -35)]): r.mark('box%d' % (i+1), (x, FL+.02, z), [0, .2, -.15, .1, -.2, .15, 0, -.1, .2, .35][i])
    r.mark('doors', (0, FL, 0)); r.mark('cab', (-6.5, 0, -52)); finish(r, 'cargo_truck', [((-20, 7, 20), (0, 7, -14), 62), ((24, 9, -74), (0, 6, -34), 62), ((0, 9.4, -3), (0, 8.2, -40), 78), ((-34, 6, -40), (0, 6.5, -36), 66)], dens=17, pages=6, rays=81)
def turned(a): # the file stands at 46 degrees: the bonnet to -z
    c, s = np.cos(a), np.sin(a); return np.array([[c, 0, -s], [0, 1, 0], [s, 0, c]])
def leaf(sx): # origin: the hinge line on the floor of the trailer; the leaf closes towards the middle
    n = 'L' if sx < 0 else 'R'; r = Room('cargo_leaf'+n, eye=(0, 5, 12)); r.sky = (1.1, 1.1, 1.12); w, h = HW-.15, TOP-FL; F = O.at(-sx*w/2, h/2, .12)
    r.block(F, w, h-.1, .2, 'steel', WH, dens=1.4); r.flat(Frame(F([0, 0, -.11]), RY(pi)), w, h-.1, 'poly', 'd9c49c', tex='ph:Wood066:5:0:.15', dens=1.)
    for x in (-w*.24, w*.26): # lock rods with their handles
        r.tube(F(np.array([[x, -h/2+.1, .24], [x, h/2-.1, .24]])), .07, 'steel', GY, n=8, dens=1.2); [r.box(F.at(x, y, .2), .5, .26, .2, .04, 'steel', GY, q=1, dens=1.4) for y in (-h*.42, -h*.2, h*.2, h*.42)]
        r.box(F.at(x+.5, -h*.12, .3), 1.2, .16, .12, .04, 'steel', '8d9298', q=2, dens=1.6)
    for y in (-h*.42, -h*.14, h*.14, h*.42): r.box(F.at(sx*(w/2-.2), y, .16), .7, .34, .16, .04, 'steel', GY, q=1, dens=1.4)
    for i in range(4): r.flat(F.at(-w/2+.6+i*1.1, -h*.5+.35, .105), .95, .2, 'poly', 'c2281f' if i % 2 else 'f4f4f4', dens=1.4)
    if sx < 0: owl(r, F.at(0, h*.31, .1), 1.05)
    else: r.letters(F.at(0, h*.28, .1), 'NIGHT OWL', 'Jost:Bold', .43, .03, 'poly', NV, track=.06, dens=2.2)
    finish(r, 'cargo_leaf'+n, [((3*sx, 6, 14), (-sx*2, 4.6, 0), 50), ((-6*sx, 6, -12), (-sx*2, 4.6, 0), 50)], dens=22, pages=2, rays=81)
def ramp(): # origin: the middle of its upper edge
    r = Room('cargo_ramp', eye=(0, 6, 12)); r.sky = (1.1, 1.1, 1.12); L = math.hypot(12, FL); F = Frame((0, -FL/2-.02, 6), RX(math.atan2(FL, 12)) @ np.eye(3)); a = math.atan2(FL, 12); R = np.array([[1, 0, 0], [0, np.cos(a), np.sin(a)], [0, -np.sin(a), np.cos(a)]]); G = Frame((0, -FL/2, 6), R)
    r.block(G, 6.4, .16, L, 'steel', AL, dens=1.); [r.block(G.at(0, .11, -L/2+.35+i*.5), 6.2, .06, .16, 'steel', '9aa0a6', skip='b', dens=.8) for i in range(int(L/.5)-1)]; [r.block(G.at(sx*3.2, .16, 0), .16, .5, L, 'steel', AM, dens=.8) for sx in (-1, 1)]
    r.solid(G.at(0, -.1, 0), 6.4, .3, L); finish(r, 'cargo_ramp', [((9, 5, 16), (0, -2, 5), 50)], dens=20, pages=1, rays=49)
def crate(kind):
    r = Room('crate_'+kind, eye=(0, 3, 8)); r.sky = (1.1, 1.1, 1.1); K = 'b98d5c'; tape = 'd9c08a'
    def print_(w, h, items, bg=K): return word(int(w*170), int(h*170), bg, items)
    def box(w, h, d, col, face): # a carton with its prints on the four sides, tape over the top
        r.box(O.at(0, h/2, 0), w, h, d, .03, 'poly', col, q=1, dens=3); r.block(O.at(0, h+.005, 0), .34, .012, d+.02, 'poly', tape, skip='b', dens=2)
        for s in (0, 1): r.block(Frame((0, h*.84, 0), RY(pi*s)).at(0, 0, d/2+.004), .34, h*.32, .01, 'poly', tape, skip='k', dens=2); r.flat(Frame((0, h*.46, 0), RY(pi*s)).at(0, 0, d/2+.014), w*.86, h*.66, 'poly', 'ffffff', tex=face(w*.86, h*.66), dens=4)
    if kind == 'tv': box(4.2, 2.7, .95, K, lambda w, h: print_(w, h, [('ТЕЛЕВИЗОР 65"', w*85, h*40, 60, '2a1c10', 'Jost:Bold'), ('VISTA  ULTRA', w*85, h*95, 76, '14213d', 'Jost:Bold'), ('↑  НЕ КАНТОВАТЬ  ↑', w*85, h*146, 38, 'a8281c', 'Jost:Bold')]))
    if kind == 'tech': box(2.5, 1.8, 1.9, 'a87d4e', lambda w, h: print_(w, h, [('НОУТБУКИ', w*85, h*50, 50, '2a1c10', 'Jost:Bold'), ('10 ШТ', w*85, h*120, 54, 'a8281c', 'Jost:Bold')], 'a87d4e'))
    if kind == 'shoes': box(2.7, 2.1, 1.8, '22242a', lambda w, h: print_(w, h, [('GRAVEN', w*85, h*70, 92, 'd9dce2', 'UnifrakturCook:Bold'), ('NEW YORK', w*85, h*135, 34, 'd9dce2', 'Jost:SemiBold')], '22242a'))
    if kind == 'watch':
        r.box(O.at(0, .75, 0), 2.5, 1.45, 1.7, .12, 'steel', GY, q=3, dens=3); [r.block(O.at(x, .75, 0), .12, 1.5, 1.76, 'steel', '8d9298', dens=2) for x in (-.9, .9)]; r.block(O.at(0, .95, 0), 2.56, .07, 1.76, 'steel', '5a5e64', dens=2)
        for s in (0, 1): G = Frame((0, 0, 0), RY(pi*s)); r.letters(G.at(0, .42, .86), 'CORONEX', 'Jost:Bold', .19, .02, 'poly', '17314a', track=.1, dens=5); [r.box(G.at(x, .95, .9), .3, .3, .08, .03, 'steel', 'c9a052', q=1, dens=3) for x in (-.5, .5)]
        t = np.linspace(0, pi, 11); r.tube(np.stack([-.5*np.cos(t), 1.5+.28*np.sin(t), 0*t], 1), .07, 'poly', '1b1d21', n=8, dens=2)
    if kind == 'art':
        r.box(O.at(0, 1.55, 0), 3.0, 3.0, 1.1, .03, 'wood', 'c79a62', tex='ph:Wood051:3:0:.1', q=1, dens=2.5)
        for s in (0, 1):
            G = Frame((0, 1.55, 0), RY(pi*s)); [r.block(G.at(x, 0, .6), .34, 3.1, .12, 'wood', 'b98752', tex='ph:Wood051:3:0:.1', skip='k', dens=2.5) for x in (-1.35, 1.35)]; [r.block(G.at(0, y, .62), 3.0, .34, .12, 'wood', 'b98752', tex='ph:Wood051:3:0:.1', skip='k', dens=2.5) for y in (-1.35, 1.35)]
            r.letters(G.at(0, .25, .56), 'MUSEUM', 'Jost:Bold', .30, .015, 'poly', '2a1c10', track=.06, dens=5); r.letters(G.at(0, -.45, .56), 'ХРУПКОЕ', 'Jost:Bold', .24, .015, 'poly', 'a8281c', track=.06, dens=5)
    if kind == 'tools':
        r.box(O.at(0, .85, 0), 2.7, 1.5, 1.7, .1, 'poly', '1f5fb4', q=2, dens=2.5); r.box(O.at(0, 1.66, 0), 2.85, .2, 1.85, .06, 'poly', 'f2a32c', q=2, dens=2.5); [r.block(O.at(x, .8, 0), .1, 1.3, 1.76, 'poly', '1a4f96', dens=1.5) for x in (-.9, 0, .9)]
        for s in (0, 1): G = Frame((0, 0, 0), RY(pi*s)); r.flat(G.at(0, .82, .9), 1.7, .7, 'poly', 'ffffff', tex=word(340, 140, 'f4f1e8', [('ИНСТРУМЕНТ', 170, 70, 42, NV, 'Jost:Bold')]), dens=5)
    finish(r, 'crate_'+kind, [((4.5, 3.6, 5.5), (0, 1.2, 0), 50)], dens=44, pages=1, rays=81)
def bag(): # a big black sports bag, full
    r = Room('loot_bag', eye=(0, 3, 8)); r.sky = (1.1, 1.1, 1.1); cl = 'ph:Fabric066:1.2:0:0'; n, m = 30, 22; V = []
    for i in range(n+1):
        x = -1.5+3*i/n; e = (1-abs(x/1.56)**5)**.45; row = []
        for j in range(m): a = 2*pi*j/m; c, s = np.cos(a), np.sin(a); y = .62*np.sign(s)*abs(s)**.8*e*(1 if s < 0 else .96+.06*np.sin(x*3.1)); z = .70*np.sign(c)*abs(c)**.75*e*(1+.05*np.sin(x*5+1)); row.append((x, max(.0, y+.60), z))
        V.append(row)
    V = np.array(V); T = [[V[i, j], V[i, (j+1) % m], V[i+1, j]] for i in range(n) for j in range(m)]+[[V[i, (j+1) % m], V[i+1, (j+1) % m], V[i+1, j]] for i in range(n) for j in range(m)]
    T += [[V[i, j], V[i, (j+1) % m], V[i].mean(0)+[(-.06 if i == 0 else .06), 0, 0]] for i in (0, n) for j in range(m)]
    T = np.array(T); nn = np.cross(T[:, 1]-T[:, 0], T[:, 2]-T[:, 0]); c = T.mean(1)-[0, .6, 0]; c[:, 0] *= .2; bad = (nn*c).sum(1) < 0; T[bad] = T[bad][:, ::-1]; r.mesh(T, np.zeros((len(T), 3))+hexc('1c1d21'), O, 1., 'poly', dens=5, crease=60)
    r.tube(np.stack([np.linspace(-1.25, 1.25, 12), 1.24+.02*np.sin(np.linspace(0, 9, 12)), 0*np.linspace(0, 1, 12)], 1), .045, 'steel', '8d9298', n=6, dens=3)
    for sx in (-.72, .72): t = np.linspace(0, 2*pi, 25); r.tube(np.stack([0*t+sx, .6+.68*np.sin(t), .78*np.cos(t)], 1), .07, 'poly', '33363d', n=6, dens=3)
    for sz in (-1, 1): t = np.linspace(0, pi, 15); r.tube(np.stack([-.72*np.cos(t), 1.1+.62*np.sin(t), sz*(.42-.2*np.sin(t))], 1), .07, 'poly', '33363d', n=6, dens=3)
    finish(r, 'loot_bag', [((3, 2.6, 4), (0, .6, 0), 46)], dens=60, pages=1, rays=81)
def well(): # the boot from inside; origin: the middle of its floor, the sill at +z
    r = Room('boot_well', eye=(0, 1.2, -1)); r.sky = (1.0, 1.02, 1.06); W, D, H = 6.0, 4.8, 2.3; ca = 'ph:Carpet012:1.6:0:0'; c0 = '2a2b30'
    r.flat(UP(O), W, D, 'poly', c0, tex=ca, dens=4); r.flat(O.at(0, H/2, -D/2), W, H, 'poly', c0, tex=ca, dens=3.5)
    for sx in (-1, 1): r.flat(Frame((sx*W/2, H/2, 0), RY(-sx*pi/2)), D, H, 'poly', c0, tex=ca, dens=3.5); r.box(O.at(sx*(W/2-.35), .5, .9), .7, 1.0, 2.2, .18, 'poly', c0, tex=ca, q=3, dens=3)
    r.box(O.at(0, .42, D/2+.14), W+.3, .84, .34, .1, 'poly', '17181b', q=3, dens=3); r.block(O.at(0, .86, D/2+.1), W-.8, .05, .26, 'steel', GY, dens=3); r.box(O.at(0, .7, D/2-.06), .6, .2, .16, .04, 'steel', GY, q=2, dens=3)
    for sx in (-1, 1): r.block(O.at(sx*(W/2+.12), H-.1, 0), .3, .2, D, 'poly', '17181b', dens=2); r.tube(np.array([[sx*2.7, H-.1, -1.9], [sx*2.75, H+1.2, -.9]]), .06, 'steel', '8d9298', n=7, dens=2)
    r.box(O.at(-2.2, .45, -1.9), 1.1, .8, .5, .06, 'poly', 'c2281f', q=2, dens=3); r.block(O.at(-2.2, .45, -1.64), .5, .14, .03, 'poly', 'f4f4f4', skip='k', dens=4); r.block(O.at(-2.2, .45, -1.635), .14, .5, .03, 'poly', 'f4f4f4', skip='k', dens=4)
    r.panel(Frame((2.0, H-.15, -D/2+.06), O.R), .6, .16, 'ffe7c0', 16); r.bulb((1.9, 1.9, -1.6), 'ffe2b8', 8, 1.0); finish(r, 'boot_well', [((-1.9, 1.25, -2.0), (.9, 1.9, 4.5), 86), ((0, 5, 6), (0, .6, 0), 60)], dens=40, pages=1, rays=121)
def lid(): # the lid from below; origin: its hinge, the lid lies towards +z
    r = Room('boot_lid', eye=(0, -2, 2)); r.sky = (1.0, 1.02, 1.06); W, D = 6.0, 4.9; ca = 'ph:Carpet012:1.6:0:0'; r.flat(DN(O.at(0, -.16, D/2)), W-.3, D-.3, 'poly', '2a2b30', tex=ca, dens=4); r.block(O.at(0, -.02, D/2), W, .2, D, 'steel', '17181b', skip='b', dens=1.)
    for a, b in (((0, D/2), (W, .3)),): pass
    for x, z, w, d in ((-W/2+.1, D/2, .24, D), (W/2-.1, D/2, .24, D), (0, .1, W, .24), (0, D-.1, W, .24)): r.block(O.at(x, -.16, z), w, .12, d, 'steel', '17181b', dens=2)
    for k in range(3): a = 2*pi*k/3+pi/2; b = a+2*pi/3; p, q = np.array([np.cos(a), np.sin(a)])*.8, np.array([np.cos(b), np.sin(b)])*.8; r.tube(np.array([[p[0], -.22, D*.55+p[1]], [q[0], -.22, D*.55+q[1]]]), .09, 'poly', 'd8402a', n=6, dens=3)
    r.box(O.at(1.9, -.24, D-.9), 1.1, .12, .4, .05, 'poly', '17181b', q=2, dens=3); finish(r, 'boot_lid', [((0, -4, 7), (0, 0, 2), 60)], dens=36, pages=1, rays=81)
def stop(): # a yard for trucks; origin: the middle of the lot, +z to the road
    r = Room('truck_stop', eye=(0, 20, 60)); r.sky = (1.1, 1.1, 1.12); con = 'ph:Concrete034:9:0:0'; RD, CRM = 'b3261e', 'f4f1e8'
    D_ = O.at(-26, 0, -44) # the diner: where the drivers drink coffee
    r.box(D_.at(0, 5.0, 0), 34, 8.6, 13, .7, 'steel', 'd9dde1', q=4, skip='b', dens=.9); r.box(D_.at(0, 9.6, 0), 35, 1.0, 14, .4, 'steel', RD, q=3, dens=.8); r.block(D_.at(0, .5, 0), 34.4, 1.0, 13.4, 'poly', '5a5d62', tex=con, skip='b', dens=.6); r.solid(D_.at(0, 5, 0), 34.4, 10, 13.4)
    for k in range(5): r.block(D_.at(0, 1.7+k*.34, 6.5), 33.4, .1, .12, 'steel', RD if k % 2 else GY, skip='k', dens=.7)
    for i in range(5):
        x = -13+i*5.6 if i < 2 else -13+i*5.6+4.6
        r.ring(D_.at(x, 5.9, 6.52), 4.6, 3.4, .02, [(.1, 0), (.1, .14), (-.1, .14), (-.1, 0)], 'steel', GY, q=1, crease=20); r.flat(D_.at(x, 5.9, 6.54), 4.5, 3.3, 'poly', 'ffdf9e', dens=.9); r.P[-1]['em'] = np.array([.85, .62, .32]); r.block(D_.at(x, 4.9, 6.58), 3.0, 1.0, .05, 'poly', '5a3a24', skip='k', dens=1.); r.block(D_.at(x-.6, 6.1, 6.58), .7, 1.5, .05, 'poly', '3a2a20', skip='k', dens=1.)
    r.box(D_.at(-.3, 4.3, 6.6), 3.0, 6.6, .3, .08, 'steel', RD, q=2, skip='k', dens=1.); r.flat(D_.at(-.3, 5.5, 6.77), 1.9, 2.6, 'poly', 'ffdf9e', dens=1.); r.P[-1]['em'] = np.array([.85, .62, .32]); [r.block(D_.at(-.3, .35-.35*k, 7.4+k*.9), 4.4, .4, 1.0, 'poly', '8f9298', tex=con, dens=.8) for k in (0,)]
    r.letters(D_.at(0, 11.6, 5.6), 'NIGHT OWL DINER', 'Jost:Bold', 2.1, .22, 'poly', 'ffd9a0', side=('poly', RD), track=.14, dens=1.6); r.P[-1]['em'] = np.array([1.1, .62, .25]); [r.block(D_.at(x, 10.7, 5.5), .2, 1.6, .2, 'steel', '2a2d32', dens=.5) for x in (-12, -4, 4, 12)]
    r.letters(D_.at(12.2, 8.05, 6.62), 'COFFEE', 'Jost:Bold', .7, .05, 'poly', '59c8ff', track=.1, dens=2); r.P[-1]['em'] = np.array([.15, .8, 1.3])
    # the sign at the road
    T = O.at(54, 0, 54); r.block(T.at(0, 12, 0), 1.1, 24, 1.1, 'steel', NV, skip='b', dens=.7); r.box(T.at(0, .6, 0), 3.4, 1.2, 3.4, .1, 'poly', '9a9da1', tex=con, skip='b'); r.solid(T.at(0, 12, 0), 1.3, 24, 1.3)
    for s in (0, 1):
        G = Frame(T([0, 0, 0]), RY(pi*s)); r.box(G.at(0, 21.5, .5), 11.5, 6.6, .9, .2, 'steel', NV, q=2, skip='k', dens=.9); owl(r, G.at(0, 23.1, .96), 1.35); r.letters(G.at(0, 19.1, .96), 'TRUCK STOP', 'Jost:Bold', 1.25, .1, 'poly', CRM, track=.06, dens=2); r.P[-1]['em'] = np.array([.5, .46, .38])
        r.box(G.at(0, 16.6, .4), 8.5, 2.2, .7, .15, 'steel', RD, q=2, skip='k', dens=.9); r.letters(G.at(0, 16.2, .76), 'DINER  •  24 H', 'Jost:SemiBold', .85, .06, 'poly', 'fff3da', dens=2); r.P[-1]['em'] = np.array([.5, .4, .25])
    for x, z in ((-52, 42), (22, -52)): # lamps on masts
        M_ = O.at(x, 0, z); r.tube(np.array([[x, 0, z], [x, 24, z]]), .32, 'steel', '4a4d52', n=10, dens=.5); r.box(M_.at(0, .5, 0), 1.8, 1.0, 1.8, .1, 'poly', '9a9da1', tex=con, skip='b', dens=.6); r.solid(M_.at(0, 12, 0), 1.2, 24, 1.2)
        for s in (-1, 1): r.box(M_.at(s*1.7, 24, 0), 2.6, .4, 1.3, .1, 'steel', '2a2d32', q=2, dens=.8); r.flat(DN(M_.at(s*1.8, 23.78, 0)), 2.2, 1.0, 'poly', 'ffffff', dens=1.); r.P[-1]['em'] = np.array([1.5, 1.35, 1.05])
        r.bulb((x, 21, z), 'ffeccc', 54, 1.5, night=True)
    for i in range(8): # concrete barriers along the back
        B = O.at(-52+i*9.4+(34 if i > 7 else 0), 0, -58) if i < 8 else O.at(-57, 0, -12, RY(pi/2)); p = np.array([[-.9, 0], [.9, 0], [.9, .35], [.42, 1.1], [.28, 2.9], [-.28, 2.9], [-.42, 1.1], [-.9, .35]])
        r.solidpoly(Frame(B([-4.3, 0, 0]), B.R @ RY(pi/2)), earcut([tuple(q) for q in p]), [p], 8.6, 'poly', 'b3b0a8', back=True, tex=con, dens=.6); r.solid(B.at(0, 1.5, 0), 8.6, 3, 1.8)
    P_ = O.at(4, 0, -48) # pallets, barrels, a skip
    for i in range(5): [r.block(P_.at(0, .25+i*.62, z), 4.2, .12, .62, 'wood', 'b98752', tex='ph:Wood051:3:0:.1', dens=.8) for z in (-1.5, -.5, .5, 1.5)]; [r.block(P_.at(x, .02+i*.62, 0), .34, .36, 3.8, 'wood', 'a87a48', dens=.5) for x in (-1.9, 0, 1.9)]
    r.solid(P_.at(0, 1.6, 0), 4.2, 3.2, 4); K = O.at(13.5, 0, -49); r.box(K.at(0, 2.3, 0), 8, 4.2, 4.6, .12, 'steel', '2f6b46', q=2, skip='b', dens=.8); r.box(K.at(0, 4.6, 0), 8.3, .3, 4.9, .08, 'poly', '24262a', q=2, dens=.8); [r.block(K.at(x, 2.3, 2.34), .24, 4.0, .16, 'steel', '28593b', skip='k', dens=.7) for x in (-3, -1, 1, 3)]; r.solid(K.at(0, 2.4, 0), 8.2, 4.8, 4.8)
    for p, c, g, b in (((-26, 8, -34), 'ffdba0', 34, 1.3), ((54, 20, 60), 'ffe6c0', 20, .8)): r.bulb(p, c, g, b, night=True)
    r.mark('diner', (-26.3, 0, -35)); finish(r, 'truck_stop', [((30, 12, 30), (-20, 6, -44), 62), ((-60, 24, 70), (0, 6, 0), 66), ((-26, 6, -10), (-26, 6, -44), 62), ((70, 12, 84), (54, 18, 54), 50)], dens=17, pages=3, rays=81)
if __name__ == '__main__':
    n = [a for a in sys.argv[1:] if a[0] != '-'][0]; {'truck': truck, 'leafL': lambda: leaf(-1), 'leafR': lambda: leaf(1), 'ramp': ramp, 'bag': bag, 'well': well, 'lid': lid, 'stop': stop}.get(n, lambda: crate(n))()
