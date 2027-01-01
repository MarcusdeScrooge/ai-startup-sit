"""R169: GASLIGHT, a petrol station one drives into: canopy over four pumps, a shop, a tower with the prices. Origin: the middle of the lot on the ground, x to the east, +z to the south (the street).
python3 gasstation.py [--quick] -> room 'gas_station'; the pump alone (for the first person) -> python3 gasstation.py pump"""
from fronts import *
NV, AM, CR, GY, DK = '16264a', 'f2a32c', 'efe9dc', 'b9bdc2', '23262b'
PUMPS = [(-46, 4), (-6, 4), (-46, 30), (-6, 30)] # x, z of the islands' pumps
def word(w, h, bg, items): return image(words(w, h, bg, items))
def pump(r, F, dens=3.2, n=1): # two-sided: the same face to +z and -z; 2.9 wide, 7.6 high, 1.9 deep
    r.box(F.at(0, .25, 0), 3.3, .5, 2.3, .05, 'poly', '8f9298', tex='ph:Concrete034:4:0:0', skip='b', dens=1.2); r.box(F.at(0, 3.55, 0), 2.9, 6.1, 1.9, .10, 'steel', NV, q=3, skip='b', dens=1.6); r.box(F.at(0, 7.15, 0), 3.2, 1.15, 2.15, .12, 'steel', AM, q=3, dens=1.8)
    for s in (0, 1):
        G = Frame(F([0, 0, 0]), F.R @ RY(pi*s)); r.letters(G.at(0, 6.98, 1.08), 'GASLIGHT', 'Jost:Bold', .36, .03, 'poly', NV, track=.06, dens=3.5); r.box(G.at(0, 5.45, .97), 2.5, 1.75, .12, .05, 'steel', 'c9cdd2', q=2, skip='k', dens=2); r.flat(G.at(0, 5.45, 1.035), 2.2, 1.45, 'poly', '10161a', dens=2.0)
        r.flat(G.at(0, 3.95, .96), 2.5, 1.05, 'poly', 'ffffff', tex=word(640, 270, 'f4f1e8', [('87', 112, 84, 84, '16264a', 'Jost:Bold'), ('89', 320, 84, 84, '16264a', 'Jost:Bold'), ('93', 528, 84, 84, 'c2281f', 'Jost:Bold'), ('REGULAR', 112, 160, 30, '16264a', 'Jost:SemiBold'), ('PLUS', 320, 160, 30, '16264a', 'Jost:SemiBold'), ('PREMIUM', 528, 160, 30, 'c2281f', 'Jost:SemiBold'), ('НАЖМИТЕ', 320, 225, 26, '6b6f76', 'Jost:SemiBold')]), dens=4.5)
        for i, c in enumerate(('1f5fb4', '1f5fb4', 'c2281f')): r.box(G.at(-.82+i*.82, 3.22, 1.0), .62, .26, .12, .05, 'poly', c, q=2, skip='k', dens=3)
        r.box(G.at(.98, 2.35, .98), .34, .5, .1, .03, 'steel', '2a2d32', skip='k', dens=2); r.flat(G.at(-.35, 2.15, .96), 1.7, 1.2, 'poly', 'ffffff', tex=word(420, 300, NV, [('GASLIGHT', 210, 70, 60, AM, 'Jost:Bold'), ('ГЛУШИТЕ МОТОР', 210, 150, 34, 'efe9dc', 'Jost:SemiBold'), ('НЕ КУРИТЬ', 210, 205, 34, 'efe9dc', 'Jost:SemiBold')]), dens=3.5)
        for sx in (-1, 1): # the nozzle in its cradle and the hose
            N = G.at(sx*1.52, 3.1, .35); r.box(N, .22, 1.5, .8, .06, 'steel', '2a2d32', dens=1.5); r.box(N.at(sx*.18, .1, .1, RX(.35)), .2, .95, .28, .08, 'poly', '1b1d21' if sx < 0 else 'c2281f', q=2, dens=2); r.tube(N(np.array([[sx*.18, .5, .1], [sx*.18, .75, .45], [sx*.18, .62, .85]])), .07, 'steel', 'b9bdc2', n=7, dens=2)
            t = np.linspace(0, 1, 15); r.tube(G(np.stack([sx*(1.62+.28*np.sin(t*pi)), 2.7-2.0*np.sin(t*pi)**1.0+3.4*t, .35-.1*np.sin(t*pi)], 1)), .075, 'poly', '17181b', n=7, dens=1.)
def station():
    r = Room('gas_station', eye=(0, 30, 60)); r.sky = (1.12, 1.12, 1.12); W, D = 182., 112.; asp = 'ph:Asphalt025C:14:0:0'; con = 'ph:Concrete034:9:0:0'
    def ground(X, Y, c, w, h): # asphalt with joints, arrows, old oil and the lines of the parking places
        x, z = (X-.5)*W, (Y-.5)*D; im = np.ones((h, w, 3))*hexc('5a5d62'); im *= (1+.10*nsample(x, z, 3., 5, .5)+.07*nsample(x, z, 14., 6, 2.))[..., None]
        for px, pz in PUMPS:
            for s in (-1, 1): d = np.hypot((x-px)/4.6, (z-pz-s*7)/2.6); im *= (1-.30*np.exp(-d**2*1.3)*(1+.5*nsample(x, z, 2., 7, .4)))[..., None]
        m = (np.abs(x+26) < 50) & (np.abs(z-17) < 26); im[m] = im[m]*.25+hexc('8f9194')*.75*(1+.05*nsample(x, z, 2., 9, .4))[m][..., None]; j = m & ((np.abs(((x+26)/12.5) % 1-.5) > .492) | (np.abs(((z-17)/13) % 1-.5) > .492)); im[j] *= .55
        ln = hexc('e9e4d4')*.92; 
        for k in range(6): a = np.abs(x-(20+k*11)) < .16; im[a & (z > -25) & (z < -8)] = ln
        for s, z0 in ((1, -9), (-1, 17), (1, 43)): u = (x+66)*s if s > 0 else -(x-16); im[(np.abs(z-z0) < .22) & (u > 0) & (u < 5)] = ln; im[(np.abs(z-z0) < (7.2-u)*.34) & (u >= 5) & (u < 7.2)] = ln
        im[(np.abs(x-62) < 8) & (np.abs(z-2) < 5) & ((np.abs(x-62) > 7.7) | (np.abs(z-2) > 4.7))] = ln
        return np.clip(im, 0, 1)
    if '--ground' in sys.argv: r.flat(UP(O.at(0, .05, 0)), W, D, 'poly', '5a5d62', tex=ground, dens=.55) # in the game the ground is laid by module Fuel
    for a, b, c, d in ((-91, -56, -91, -22), (-91, 42, -91, 56), (-91, 56, -27, 56), (67, 56, 91, 56), (91, -56, 91, 56), (-91, -56, 91, -56)): # low kerbs where nobody drives in
        L = math.hypot(c-a, d-b); r.block(Frame(((a+c)/2, .25, (b+d)/2), RY(-math.atan2(d-b, c-a))), L, .5, .7, 'poly', 'b3b0a8', tex=con, skip='b', dens=.5)
    for px, pz in PUMPS: pump(r, O.at(px, .5, pz), 2.6)
    for pz in (4, 30): # the islands
        r.box(O.at(-26, .28, pz), 62, .46, 4.4, .2, 'poly', 'c9c6bd', tex=con, q=3, skip='b', dens=.8); r.solid(O.at(-26, 1.1, pz), 62, 2.2, 4.0)
        for px in (-46, -6): r.solid(O.at(px, 4, pz), 3.2, 8, 2.2)
        for ex in (-57.6, 5.6): r.tube(np.array([[ex, .4, pz-1.5], [ex, 3.1, pz-1.5], [ex, 3.1, pz+1.5], [ex, .4, pz+1.5]]), .17, 'steel', AM, n=9, dens=1.); 
        r.box(O.at(-26, 1.3, pz), 1.5, 2.1, 1.3, .1, 'poly', DK, q=2, skip='b'); r.letters(O.at(-26, 1.3, pz+.67), 'TRASH', 'Jost:Bold', .26, .02, 'poly', CR, dens=3)
        for cx in (-36, -16): # columns
            r.block(O.at(cx, 8.6, pz), 1.5, 16.6, 1.5, 'steel', CR, skip='tb', dens=.8); r.block(O.at(cx, 2.1, pz), 1.7, 3.4, 1.7, 'steel', NV, skip='tb', dens=.8); r.block(O.at(cx, 3.9, pz), 1.74, .22, 1.74, 'steel', AM, skip='tb', dens=.8); r.solid(O.at(cx, 8, pz), 1.6, 16, 1.6)
            r.flat(O.at(cx, 6.1, pz+.77), 1.2, 1.9, 'poly', 'ffffff', tex=word(240, 380, CR, [('1' if pz < 10 else '2', 120, 150, 190, NV, 'Jost:Bold'), ('РЯД', 120, 310, 56, NV, 'Jost:SemiBold')]), dens=3)
    CY = 17.6; cw, cd = 104., 54.; K = O.at(-26, CY, 17) # the canopy
    r.flat(DN(K.at(0, -.02, 0)), cw-1, cd-1, 'poly', 'f4f4f1', tex=lambda X, Y, c, w, h: np.ones((h, w, 3))*(hexc('f1f2f0')*(1-.10*((np.abs((X*cw/2.0) % 1-.5) > .47))[..., None])), dens=.5); r.flat(UP(K.at(0, 2.9, 0)), cw, cd, 'poly', '9a9da1', tex=con, dens=.25)
    for i in range(5):
        for j in range(3): r.flat(DN(K.at(-40+i*20, -.06, -17+j*17)), 4.6, 2.2, 'poly', 'ffffff', dens=.8); r.P[-1]['em'] = np.array([1.5, 1.45, 1.3]); r.panel(Frame(K([-40+i*20, -.1, -17+j*17]), DN(O).R), 4.4, 2.0, 'fff4e0', 5.5, show=False)
    for w_, F in ((cw, K.at(0, 1.45, cd/2)), (cw, Frame(K([0, 1.45, -cd/2]), RY(pi))), (cd, Frame(K([-cw/2, 1.45, 0]), RY(-pi/2))), (cd, Frame(K([cw/2, 1.45, 0]), RY(pi/2)))):
        r.block(F.at(0, 0, 0), w_+.3, 3.1, .3, 'steel', NV, dens=1.0); r.block(F.at(0, -1.25, .2), w_+.5, .34, .16, 'poly', AM, skip='k', dens=.8); r.P[-1]['em'] = np.array([.75, .42, .08]); r.block(F.at(0, 1.5, .12), w_+.6, .16, .4, 'steel', GY, skip='k', dens=.5)
        L_ = r.letters(F.at(0, -.55, .17), 'GASLIGHT', 'Jost:Bold', 1.75, .16, 'poly', 'fff3da', side=('poly', 'd9a24a'), track=.16, dens=1.8); r.P[-1]['em'] = np.array([.35, .30, .2]); flame(r, F.at(-L_/2-2.4, 0, .17), 1.15)
        if w_ > 60: r.letters(F.at(33, -.35, .17), 'FUEL  •  FOOD  •  24 H', 'Jost:SemiBold', .9, .06, 'poly', AM, track=.06, dens=1.6)
    # the shop
    S_ = O.at(30, 0, -29); sw, sh, sd = 104., 14.5, 26.; br = 'ph:Bricks104:6:0:.2'
    r.flat(S_.at(0, sh/2, -.9), .1, .1, 'poly', DK, dens=.1)
    for a, b in ((-52, -44), (-4, 2), (14, 20), (44, 52)): r.flat(S_.at((a+b)/2, 6.5, 0), b-a, 13, 'poly', 'd9d0bf', tex=br, dens=.8)
    for a, b in ((-44, -4), (20, 44), (2, 14)): r.flat(S_.at((a+b)/2, 12.1, 0), b-a, 1.8, 'poly', 'd9d0bf', tex=br, dens=.7)
    for a, b in ((-44, -4), (20, 44)): r.flat(S_.at((a+b)/2, 1.0, 0), b-a, 2.0, 'poly', '3a3d42', tex=con, dens=.7)
    for (a, b) in ((-52, 52),): r.block(S_.at(0, 13.9, .6), 104.6, 1.9, 1.5, 'steel', NV, skip='k', dens=.8); r.block(S_.at(0, 12.85, 1.35), 104.8, .24, .16, 'poly', AM, skip='k', dens=.7); r.P[-1]['em'] = np.array([.75, .42, .08])
    L_ = r.letters(S_.at(-24, 13.3, 1.38), 'GASLIGHT FOOD', 'Jost:Bold', 1.25, .1, 'poly', 'fff3da', track=.12, dens=2); r.P[-1]['em'] = np.array([.3, .26, .18]); r.letters(S_.at(32, 13.35, 1.38), 'COFFEE  •  HOT DOGS', 'Jost:SemiBold', .95, .06, 'poly', AM, track=.08, dens=1.8)
    for sx in (-1, 1): r.flat(Frame(S_([sx*52, sh/2, -sd/2]), RY(sx*pi/2)), sd, sh, 'poly', 'd9d0bf', tex=br, dens=.5)
    r.flat(Frame(S_([0, sh/2, -sd]), RY(pi)), sw, sh, 'poly', 'c9c0af', tex=br, dens=.35); r.flat(UP(S_.at(0, sh, -sd/2)), sw, sd, 'poly', '8a8d91', tex=con, dens=.25); r.solid(S_.at(0, sh/2, -sd/2), sw, sh, sd)
    # what one sees through the glass: shelves, coolers, the counter
    Z = S_.at(0, 0, -9.5); r.flat(Z.at(0, 6.5, 0), 96, 13, 'poly', 'e9ece9', dens=.5); r.flat(UP(S_.at(0, .1, -4.8)), 96, 9.6, 'poly', 'cfd3d0', tex='ph:Terrazzo018:5:0:1', dens=.6); r.flat(DN(S_.at(0, 11.4, -4.8)), 96, 9.6, 'poly', 'f4f4f0', dens=.4)
    for sx in (-44.2, 44.2): r.flat(Frame(S_([sx, 6, -4.8]), RY(pi/2 if sx < 0 else -pi/2)), 9.6, 12, 'poly', 'dfe2df', dens=.4)
    for x in np.arange(-38, 42, 13): r.panel(Frame(S_([x, 11.3, -4]), DN(O).R), 8, 1.2, 'fff6e6', 7)
    g = np.random.default_rng(4); PAL = ['c2281f', '1f5fb4', 'f2c02c', '2f8a4a', 'e86f2a', '7a3f9c', 'efe9dc', '12a0a8', 'd94f8a']
    for k, x in enumerate(np.arange(-41, -5, 5.2)): # coolers of drinks along the back
        C_ = Z.at(x+2.4, 0, .1); r.block(C_.at(0, 4.9, .55), 5.1, 9.6, 1.1, 'steel', '2a2d32', skip='kb', dens=.6); r.flat(C_.at(0, 5.0, 1.12), 4.7, 8.8, 'poly', 'f4f9ff', dens=.4); r.P[-1]['em'] = np.array([.25, .3, .34])
        for j in range(5):
            for i in range(9): c = PAL[int(g.integers(0, 9))] if i % 3 == 0 else c; r.lathe(UPZ(C_.at(-2.05+i*.51, .9+j*1.72, 1.35)), [(.19, 0), (.19, .75), (.09, 1.0), (.09, 1.18), (0, 1.18)], 'poly', c, n=6, dens=1.)
        r.ring(C_.at(0, 5.0, 1.6), 4.8, 8.9, .02, [(.05, 0), (.05, .1), (-.12, .1), (-.12, 0)], 'steel', GY, q=1, crease=20)
    for x in (-36, -25, -14): # low shelves of sweets under the window
        r.block(S_.at(x, 2.6, -3.4), 8.6, 5.0, 1.5, 'steel', 'e9ece9', skip='b', dens=.7)
        for j in range(3):
            for i in range(12): c = PAL[int(g.integers(0, 9))]; r.block(S_.at(x-3.9+i*.71, 1.5+j*1.45, -2.55), .6, .95, .22, 'poly', c, skip='kb', dens=1.2)
    r.box(S_.at(31, 2.0, -5.2), 20, 4.0, 2.6, .08, 'wood', '8a6a4a', tex='ph:Wood066:6:0:.1', dens=.9); r.box(S_.at(31, 4.1, -5.2), 20.6, .2, 3.0, .04, 'poly', '2a2d32', dens=.8) # the counter with coffee and hot dogs
    for i, x in enumerate((23.5, 25.3, 27.1)): r.box(S_.at(x, 5.2, -5.4), 1.3, 2.0, 1.5, .1, 'steel', ('c2281f', '2a2d32', GY)[i], q=2, skip='b', dens=1.4)
    r.box(S_.at(36.5, 4.9, -5.1), 3.6, 1.3, 1.8, .1, 'steel', GY, q=2, skip='b', dens=1.4); [r.lathe(Frame(S_([35.1+i*.5, 5.62, -5.1]), O.R), [(.16, -.7), (.19, -.6), (.19, .6), (.16, .7)], 'poly', 'b5532a', n=8) for i in range(6)]
    r.flat(Z.at(31, 9.0, .1), 20, 2.6, 'poly', 'ffffff', tex=word(1200, 156, NV, [('COFFEE  $2', 200, 78, 62, 'fff3da', 'Jost:Bold'), ('HOT DOG  $3', 600, 78, 62, AM, 'Jost:Bold'), ('DONUT  $1', 1000, 78, 62, 'fff3da', 'Jost:Bold')]), dens=1.6)
    for a, b in ((-44, -4), (20, 44)): # frames and glass
        n = int((b-a)/8); r.pane(S_.at((a+b)/2, 6.6, .05), b-a, 9.2, .06, 'd2dfe4', .88); r.ring(S_.at((a+b)/2, 6.6, .1), b-a, 9.2, .02, [(.14, 0), (.14, .16), (-.14, .16), (-.14, 0)], 'steel', DK, q=1, crease=20)
        for i in range(1, n): r.block(S_.at(a+(b-a)*i/n, 6.6, .12), .2, 9.2, .2, 'steel', DK, skip='ktb')
    for x, t, c in ((-38, 'ICE', '39b6ff'), (-10, 'OPEN', 'ff4a3a'), (40, 'LOTTO', 'ffd24a')): r.letters(S_.at(x, 9.0, .2), t, 'Jost:Bold', 1.0, .05, 'poly', c, track=.1, dens=2); r.P[-1]['em'] = np.array(hexc(c))**2.2*1.1
    doors(r, S_.at(8, .05, -.3), 11.0, 10.6, np.full((400, 480, 3), .55, np.float32)*np.linspace(1.15, .8, 400)[:, None, None], 'steel', DK, GY, z=.3, kick=True)
    r.box(S_.at(-50.5+4, 2.9, 1.7), 6.4, 5.6, 2.8, .12, 'steel', 'e9edf0', q=2, skip='b', dens=1.1); r.letters(S_.at(-46.5, 3.0, 3.12), 'ICE', 'Jost:Bold', 1.7, .03, 'poly', '1f5fb4', track=.1, dens=2); r.solid(S_.at(-46.5, 3, 1.7), 6.4, 6, 2.8) # an ice box, gas bottles in a cage
    for i in range(4):
        for j in range(2): r.lathe(UPZ(S_.at(46.2+i*1.15, .25+j*2.1, 1.3)), [(0, 0), (.44, .05), (.46, .3), (.46, 1.2), (.3, 1.5), (.2, 1.55), (.2, 1.75), (0, 1.75)], 'steel', 'e9edf0', n=12, dens=1.)
    for x in (45.4, 50.6): r.block(S_.at(x, 2.5, 1.3), .1, 5, 1.6, 'steel', GY, dens=.6)
    for y in (.15, 2.2, 4.9): r.block(S_.at(48, y, 1.3), 5.3, .08, 1.6, 'steel', GY, dens=.6)
    for x in np.arange(45.8, 50.6, .55): r.block(S_.at(x, 2.5, 2.1), .05, 4.9, .05, 'steel', GY, skip='tb', dens=.5)
    r.solid(S_.at(48, 2.5, 1.3), 5.4, 5, 1.7)
    # air and water
    A_ = O.at(62, .05, 2+5.5); r.box(A_.at(0, 2.3, 0), 2.2, 4.4, 1.5, .12, 'steel', '1f5fb4', q=2, skip='b', dens=1.4); r.letters(A_.at(0, 3.2, .77), 'ВОЗДУХ', 'Jost:Bold', .36, .03, 'poly', 'ffffff', dens=3); r.lathe(A_.at(0, 1.7, .77), [(.62, 0), (.62, .18), (.5, .24), (0, .24)], 'steel', GY, n=20); r.solid(A_.at(0, 2.3, 0), 2.3, 4.6, 1.6)
    # the tower of prices
    T = O.at(-82, 0, 47)
    for sx in (-1, 1): r.block(T.at(sx*3.6, 13, 0), .9, 26, 1.3, 'steel', NV, skip='b', dens=.7)
    r.box(T.at(0, .6, 0), 10.4, 1.2, 4.2, .15, 'poly', 'b3a894', tex=br, skip='b'); r.solid(T.at(0, 13, 0), 8.4, 26, 2)
    for s in (0, 1):
        G = Frame(T([0, 0, 0]), RY(pi*s)); r.block(G.at(0, 22.9, .3), 9.4, 6.2, .9, 'steel', NV, skip='k', dens=1.0); flame(r, G.at(0, 23.9, .78), 1.9); r.letters(G.at(0, 20.5, .78), 'GASLIGHT', 'Jost:Bold', 1.1, .08, 'poly', 'fff3da', track=.06, dens=2.2); r.P[-1]['em'] = np.array([.35, .30, .2])
        for i, (t, p_, c) in enumerate((('87', '3.19', 'ffb02e'), ('89', '3.49', 'ffb02e'), ('93', '3.99', 'ff5240'))): r.block(G.at(0, 17.6-i*3.4, .3), 8.8, 3.1, .8, 'steel', DK, skip='k', dens=.8); r.letters(G.at(-2.9, 16.95-i*3.4, .72), t, 'Jost:Bold', 1.35, .04, 'poly', 'f4f1e8', dens=2); r.letters(G.at(1.5, 16.8-i*3.4, .72), p_, 'DSEG7 Classic:Bold' if False else 'Jost:Bold', 1.75, .04, 'poly', c, track=.06, dens=2); r.P[-1]['em'] = np.array(hexc(c))**2.2*.9
    for x, z in ((86, 50), (86, -2)): plant(r, O.at(x, .05, z), 5.5, int(x+z), 'b3a894')
    for p, c, rg, b in (((-46, 15.5, 17), 'fff0d8', 46, 1.5), ((-6, 15.5, 17), 'fff0d8', 46, 1.5), ((-14, 9, -20), 'fff0d8', 30, 1.0), ((40, 9, -20), 'fff0d8', 30, 1.0), ((-82, 20, 52), 'ffd9a0', 24, .8)): r.bulb(p, c, rg, b, night=True)
    for i, (px, pz) in enumerate(PUMPS): r.mark('pump%d' % (i+1), (px, 5.95, pz))
    r.mark('shop', (38, 3.4, -25)); finish(r, 'gas_station', [((-95, 26, 82), (-14, 8, 0), 62), ((-60, 6.5, 52), (-20, 9, -6), 74), ((20, 6.2, 12), (-4, 7, -30), 70), ((-34, 6.2, 17), (-46, 4.6, 4), 62)], dens=17, pages=7, rays=81)
def flame(r, F, s): # the sign of the house: a flame in a lantern
    def drop(k, lift): t = np.linspace(0, 2*pi, 37); y = -np.cos(t); x = np.sin(t)*(1-.5*np.clip(y, 0, 1)**1.2)*.72; return np.stack([x*k, (y+.18*np.clip(y, 0, 1))*k+lift], 1)
    for k, lift, z, c, e in ((1., 0, 0, AM, (.7, .36, .06)), (.62, -.26, .06, 'ffe08a', (.9, .7, .25)), (.3, -.50, .11, 'fffaf0', (1., .95, .8))): P = drop(k, lift)*s; P = P if .5*np.sum(P[:, 0]*np.roll(P[:, 1], -1)-np.roll(P[:, 0], -1)*P[:, 1]) > 0 else P[::-1]; r.solidpoly(F.at(0, 0, z), np.array(earcut([tuple(q) for q in P[:-1]])), [P[:-1]], .06, 'poly', c, dens=2); r.P[-1]['em'] = np.array(e)
if __name__ == '__main__': station()
