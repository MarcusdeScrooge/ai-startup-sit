"""places to sit in the houses one walks into: written into out/room_NAME.json as marks seat1..n. (x, floor, z, where he looks in radians: 0 = +z, pi/2 = +x[, height])"""
import json, math, os; from math import pi
def T(x, z, a): # a table or sofa of the plan: its own axes
    c, s = math.cos(a), math.sin(a); return lambda u, v: (x+u*c+v*s, z-u*s+v*c)
def row(x, y, z, a, us, v=.1, h=2.): f = T(x, z, a); return [(f(u, v)[0], y, f(u, v)[1], a, h) for u in us]
def table(x, y, z, a, us, d, ends=None): f = T(x, z, a); return [(f(u, s*d)[0], y, f(u, s*d)[1], a+(0 if s < 0 else pi), 1.8) for u in us for s in (-1, 1)]+([(f(s*ends, 0)[0], y, f(s*ends, 0)[1], a-s*pi/2, 1.8) for s in (-1, 1)] if ends else [])
PARK = row(-11.4, 14, 10, -pi/2, (-3.9, -1.3, 1.3, 3.9))+table(5.2, 0, -9.6, pi/2, (-3.2, 0, 3.2), 3.1)+[(4.05, 14, 13.9, pi-.5, 1.8), (-18.6, 14, 17.2, pi-.3, 2.2), (-18.6, 14, 2.6, .3, 2.2), (22.6, 14, -18, .5, 2.2)]+row(-8, 27.6, 15, pi, (-3.6, -1.2, 1.2, 3.6))+row(-17, 27.6, 9, pi/2, (-2.4, 0, 2.4))+row(1, 27.6, 9, -pi/2, (-2.4, 0, 2.4))
S = dict(
    alden=PARK, larkin=PARK,
    dunehouse=row(29, 0, -10.4, pi, (-4.2, -1.4, 1.4, 4.2))+row(37.6, 0, -18.4, -pi/2, (-1.8, 1.8))+table(28, 0, 1.6, 0, (-4, -1.35, 1.35, 4), 3.1)+row(-1, 14, 18.8, pi, (-3.9, -1.3, 1.3, 3.9)),
    montauk=row(-17.4, 0, -5.4, pi/2, (-2.8, 0, 2.8))+row(-9.4, 0, 5.4, pi, (-2.6, 0, 2.6))+table(10.8, 0, 7.6, 0, (-1.7, 1.7), 3.1)+row(-9, 13, 11.6, pi, (-1.6, 1.6))+[(33.2, 72, -9, pi/2, 2.), (35, 72, -14, pi/4, 2.), (40, 72, -15.8, 0, 2.)],
    ridge=row(-15, 14, -3.4, 0, (-3.6, 0, 3.6))+row(-22.6, 14, 3.4, pi/2, (-1.8, 1.8))+table(-2.6, 14, -13.4, pi/2, (-3, 0, 3), 3.)+row(18.4, 14, -1.4, 0, (-2.6, 0, 2.6))+row(31, 27.4, 17.6, pi, (-1.6, 1.6)),
    ashford=row(-21.4, 0, -8., -pi/2, (-2.6, 0, 2.6))+[(-31.8, 0, -4.6, pi*.72, 2.2), (-31.8, 0, -13., pi*.24, 2.2)]+table(-26, 0, -36.4, 0, (-5.8, -2.9, 0, 2.9, 5.8), 3.4, 8.6)+row(20.6, 0, -13.2, pi/2, (-1.4, 1.4))+row(31.4, 0, -13.2, -pi/2, (-1.4, 1.4))+[(44., 0, -10.4, .6, 1.8), (48.6, 0, -9.6, -.5, 1.8), (46, 0, -14.2, pi, 1.8)]+row(46, 0, -29.8, 0, (-1.8, 1.8), h=1.7)+[(-32.4, 15, -9.6, pi*1.25, 2.2), (-34.6, 15, -3.4, pi/2+.5, 2.2), (34.6, 15, -2.8, -pi*.75, 2.2)]+row(21., 15, -36.6, pi, (-2.6, 0, 2.6))+row(31., 15, -36.6, pi, (-2.6, 0, 2.6)))
if __name__ == '__main__':
    for n, L in S.items():
        if not os.path.exists(f'/home/claude/rooms/out/room_{n}.json'): continue
        f = f'/home/claude/rooms/out/room_{n}.json'; d = json.load(open(f)); d['marks'] = {k: v for k, v in d['marks'].items() if not (k.startswith('seat') and k[4:].isdigit())}
        for i, (x, y, z, a, *h) in enumerate(L): d['marks'][f'seat{i+1}'] = [round(x, 3), round(y+(h[0] if h else 2.), 3), round(z, 3), round((a+pi+pi) % (2*pi)-pi, 4)]
        json.dump(d, open(f, 'w')); print(n, len(L))
