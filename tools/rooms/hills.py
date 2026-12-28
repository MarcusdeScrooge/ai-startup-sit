"""Things of the hills (R107): python3 hills.py sign view gate [--quick]"""
import sys as _s; ARGS = _s.argv[1:]; from plan import *
from coral import done
from room import glyphs
CON = 'ph:Concrete034:8:0:.25'; STONE_ = 'ph:Bricks075A:6:0:.3'; OS = 'Oswald:bold'
def sign(): # NO RULES in white letters on the mountain, like the old sign above Los Angeles: tin plates on wooden scaffolds
    r = Room('hill_sign', eye=(0, 60, 300)); H = np.array([list(map(float, l.split())) for l in open('/home/claude/hills/sign.txt')]); h = 56.; gap = 13.; word = 'NO RULES'; W_ = [glyphs(c, OS, h)[1] if c != ' ' else 22 for c in word]; T = sum(W_)+gap*(len(word)-1); x = -T/2; q = np.random.default_rng(8); print('  width', T)
    def plates(X, Y, c, w_, h_): im = np.ones((h_, w_, 3))*np.array([.93, .93, .9]); u, v = X*c['W']/6, Y*c['H']/5; im *= np.where((np.abs(u % 1-.5) > .48) | (np.abs(v % 1-.5) > .475), .72, 1.)[..., None]; im *= (1-.09*np.modf(np.abs(np.sin(np.floor(u)*12.9+np.floor(v)*78.2)*437.5))[0])[..., None]; return np.clip(im, 0, 1)
    for c, w in zip(word, W_):
        if c != ' ':
            y = np.interp(x+w*np.array([.1, .5, .9]), H[:, 0], H[:, 1]).max()-318+2.5+q.uniform(-1.2, 1.2); F = O.at(x+w/2, y, q.uniform(-1, 1), RX(-.03)); r.letters(F, c, OS, h, 2.2, 'poly', 'f2f1ea', side=('poly', 'cfcdc4'), dens=.4, tex=plates)
            for e in (-.34, .34): r.block(F.at(e*w, h/2-5, -1.4), 1.2, h+6, 1.2, 'wood', '7a6650', tex=OAV, dens=.25); r.block(Frame(F([e*w, h*.34-4, -9.]), F.R @ RX(.36)), 1., h*.86, 1., 'wood', '7a6650', tex=OAV, dens=.25)
            for k in (.12, .5, .88): r.block(F.at(0, h*k, -1.9), w*.86, 1., .8, 'wood', '7a6650', tex=OAV, dens=.25)
        x += w+gap
    for k in (-.33, 0, .33): r.bulb((T*k, 10, 34), 'fff0d4', 60, 2.4, night=True)
    done(r, [((0, 30, 330), (0, 34, 0), 66), ((-190, 14, 60), (-60, 30, 0), 60)], dens=9, pages=3)
def view(): # CITY VIEW: a terrace over the city; +z looks at it. The pad is 148 x 72, the asphalt comes with the roads
    r = Room('hill_view', eye=(0, 8, 0)); q = np.random.default_rng(3); st = 'cdbb9d'; Z0, Z1 = 6., 34.
    r.flat(UP(O.at(0, .06, (-36+Z0)/2)), 146, Z0+36, 'poly', '55565a', tex='ph:Asphalt012:12:0:.1', dens=.45); [r.flat(UP(O.at(x, .1, -4)), .34, 18, 'poly', 'e6e3da', dens=.5) for x in np.arange(-60, 61, 12.)]
    r.box(O.at(0, .1, (Z0+Z1)/2), 146, .5, Z1-Z0, .08, 'poly', 'd9ccb4', tex=CON, dens=.55, skip='b'); r.solid(O.at(0, -.1, (Z0+Z1)/2), 146, .9, Z1-Z0)
    for x in np.arange(-66, 67, 12.): # the wall: stone posts, a bronze rail and glass between them
        r.box(O.at(x, 2., Z1-.8), 2., 3.6, 1.6, .1, 'poly', st, tex=STONE_, dens=.7); r.box(O.at(x, 4., Z1-.8), 2.4, .4, 2., .08, 'poly', 'e9dfcb', dens=.7)
        if x < 60: r.block(O.at(x+6, 1.1, Z1-.8), 10, 1.8, 1.2, 'poly', st, tex=STONE_, dens=.7); r.block(O.at(x+6, 3.9, Z1-.8), 10, .24, .4, 'steel', '9a7440', dens=.6); r.pane(O.at(x+6, 2.9, Z1-.8), 9.8, 1.7, .1, 'c4dae4', .75)
    r.solid(O.at(0, 2.1, Z1-.8), 136, 4.2, 1.6); [(r.block(O.at(s*70, 1.1, (Z0+Z1)/2), 1.4, 2.2, Z1-Z0, 'poly', st, tex=STONE_, dens=.6), r.solid(O.at(s*70, 1.1, (Z0+Z1)/2), 1.4, 2.2, Z1-Z0)) for s in (-1, 1)]
    for x in (-34, 0, 34): telescope(r, O.at(x, .35, Z1-4.6), 1.25); r.solid(O.at(x, 2.4, Z1-4.6), 1.2, 4.4, 1.2)
    r.mark('scope1', (-34, 3.4, Z1-7.6), pi); r.mark('scope2', (0, 3.4, Z1-7.6), pi); r.mark('scope3', (34, 3.4, Z1-7.6), pi)
    for x in (-52, -17, 17, 52): # benches that look at the city
        B = O.at(x, .35, Z1-9, RY(pi)); [r.block(B.at(e*2.6, .8, 0), .5, 1.6, 1.8, 'poly', '8f8a80', tex=CON, dens=.7) for e in (-1, 1)]; [r.box(B.at(0, 1.7, -.6+k*.6), 7., .22, .5, .05, 'wood', 'a8794a', tex=OAK, dens=.8) for k in range(3)]; [r.box(B.at(0, 2.5+k*.7, -1.05, RX(-.14)), 7., .5, .2, .05, 'wood', 'a8794a', tex=OAK, dens=.8) for k in range(2)]; r.solid(B.at(0, 1., 0), 7, 2., 2.2)
    for x in (-60, -26, 26, 60): r.box(O.at(x, 1.1, Z0+3.4), 5., 1.9, 3.4, .2, 'poly', 'b9b0a0', tex=CON, dens=.7); [bush(r, (x+k*1.4, 2., Z0+3.4), 1.1, ['5a7a3e', 'c96a8a', '6a8a48'][k+1], int(x+k+90)) for k in (-1, 0, 1)]; r.solid(O.at(x, 1.2, Z0+3.4), 5, 2.4, 3.4)
    # the sign on two posts: from the road one reads it, behind it the name of the city
    S_ = O.at(0, 0, Z0+3.); [r.block(S_.at(e*8, 5.4, 0), .8, 10.8, .8, 'steel', '3a2f26', dens=.6) for e in (-1, 1)]; r.box(S_.at(0, 9., 0), 18.4, 4.6, .7, .14, 'wood', '6a4a30', tex=OAK, dens=.9); [r.letters(Frame(S_([0, 8.3, e*.37]), RY(0 if e > 0 else pi)), 'CITY VIEW', OS, 2., .14, 'poly', 'fff2d8', dens=1.2) for e in (-1, 1)]; [r.letters(Frame(S_([0, 7.2, e*.37]), RY(0 if e > 0 else pi)), 'SKYLINE DRIVE  ·  NYD', OS, .62, .06, 'poly', 'e8b85a', dens=1.6) for e in (-1, 1)]; [r.solid(S_.at(e*8, 5, 0), 1, 10, 1) for e in (-1, 1)]; r.bulb(tuple(S_([0, 11.6, 4])), 'ffe2b0', 22, 1.2, night=True)
    # a van with tacos: the invented SUNSET BITES
    V = O.at(-50, .06, -22, RY(0)); r.box(V.at(0, 4.2, 0), 17, 6.6, 7.4, .5, 'poly', 'f2c86a', q=4, dens=.9); r.box(V.at(0, 2.2, 0), 17.1, 1.4, 7.5, .3, 'poly', 'e0654f', dens=.9); r.box(V.at(10.2, 3.2, 0), 4.6, 4.6, 7., .7, 'poly', 'f7f1e2', q=4, dens=.9); r.box(V.at(11.9, 4.4, 0), 1.4, 2., 6., .3, 'steel', '26303a', dens=.8); r.block(V.at(-1.5, 5.2, 3.72), 9., 2.8, .1, 'poly', '3a2f2a', skip='k', dens=1.); r.box(V.at(-1.5, 3.7, 4.3), 9.4, .2, 1.4, .04, 'steel', 'c9cdd0'); r.box(V.at(-1.5, 7.1, 5.3, RX(.32)), 9.6, .2, 3.6, .05, 'poly', 'e0654f', dens=1.); r.letters(V.at(-1.5, 7.9, 3.4), 'SUNSET BITES', OS, 1.3, .3, 'poly', 'e0654f', dens=1.2)
    for x in (-5.4, 10): [(r.lathe(Frame(V([x, 1.2, s*3.4]), RY(0 if s > 0 else pi)), [(1.25, -.5), (1.3, 0), (1.2, .3), (.7, .32), (.6, .2), (0, .2)], 'rubber' if False else 'poly', '1b1c1f', n=20)) for s in (-1, 1)]
    r.panel(DN(V.at(-1.5, 6.5, 2.6)), 8, .3, 'ffe2b0', 20, show=False); [bottle(r, V.at(-5+k*1.1, 3.8, 4.4), .7, ['e0654f', '7fae5a', 'f2d48a'][k % 3]) for k in range(4)]; r.solid(V.at(1.5, 4, 0), 21, 8, 7.6); r.mark('food', tuple(V([-1.5, 3.4, 7.4])), 0.); r.bulb(tuple(V([-1.5, 6.4, 6])), 'ffdca0', 24, 1.3, night=True)
    P = [V([-9, 9.6, 3]), V([-1, 10.4, 12]), V([10, 9.6, 4])]; ropelights(r, [np.array([-63., 10.6, 10.]), np.array([-46., 10.6, 13.]), np.array([-29., 10.6, 10.])], power=.6); [(r.block(O.at(x, 5.3, z), .4, 10.6, .4, 'steel', '3a2f26'), r.solid(O.at(x, 5, z), .6, 10, .6)) for x, z in ((-63, 10), (-46, 13), (-29, 10))]
    for x, z in ((-56, 14.5), (-42, 15.)): T_ = O.at(x, .35, z); roundtable(r, T_, 1.9, 2.5, top=(OAK, 'c9a274')); [chair(r, T_.at(math.cos(a)*2.9, 0, math.sin(a)*2.9, RY(pi/2-a+pi)), 'e0654f', '26282c') for a in (.4, 2.5, 4.6)]
    [(r.lathe(UPZ(O.at(x, 0, Z0-1.2)), [(.34, 0), (.34, 2.6), (.2, 2.8), (0, 2.8)], 'poly', 'e9e3d4', n=12, dens=.7)) for x in np.arange(-66, 67, 6.)]
    done(r, [((40, 9, -30), (-10, 3, 20), 74), ((-66, 8, -30), (-40, 4, 0), 70), ((-20, 7, 12), (20, 3, 34), 70), ((60, 40, -60), (0, 0, 0), 60)], dens=13, pages=8)
def gate(): # the stone at the way into the suburb
    r = Room('hill_gate', eye=(0, 6, 30)); r.box(O.at(0, 2.6, 0), 26, 5.6, 2.4, .2, 'poly', 'cdbb9d', tex=STONE_, dens=.9); r.box(O.at(0, 5.7, 0), 27, .7, 3.2, .1, 'poly', 'e9dfcb', dens=.9); [(r.box(O.at(e*13.4, 4., 0), 3.4, 8.4, 3.4, .2, 'poly', 'cdbb9d', tex=STONE_, dens=.9), r.box(O.at(e*13.4, 8.5, 0), 4.2, .7, 4.2, .1, 'poly', 'e9dfcb', dens=.9)) for e in (-1, 1)]
    for e in (-1, 1): F = Frame((0, 0, 0), RY(0 if e > 0 else pi)); r.letters(F.at(0, 2.6, 1.22), 'MAPLE HILLS', OS, 2.1, .2, 'poly', '3a2f26', dens=1.3); r.letters(F.at(0, 1.4, 1.22), 'EST. 1924', OS, .7, .1, 'poly', '8a5a34', dens=1.6)
    [bush(r, (x, 0, s*3.2), 1.2+.4*abs(math.sin(x)), ['5a7a3e', 'c96a8a', '6a8a48', 'e8b85a'][i % 4], i) for s in (-1, 1) for i, x in enumerate(np.arange(-11, 12, 2.8))]; r.solid(O.at(0, 3, 0), 27, 6, 2.6); [r.solid(O.at(e*13.4, 4.4, 0), 3.6, 8.8, 3.6) for e in (-1, 1)]; [r.bulb((e*7, 1.4, s*6), 'ffe2b0', 18, 1.1, night=True) for e in (-1, 1) for s in (-1, 1)]
    done(r, [((8, 6, 30), (0, 4, 0), 60), ((-30, 9, -16), (0, 4, 0), 50)], dens=16, pages=3)
if __name__ == '__main__':
    for a in ARGS:
        if a in globals(): globals()[a]()
