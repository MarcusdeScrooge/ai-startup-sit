"""R154: the island as a scene for tools/rooms/city.py (to look at it before it is in the game): python3 scene.py /tmp/landgeo.json /tmp/islands.json"""
import json, sys, math
J = json.load(open(sys.argv[1])); g = []; h = []; I = [1, 0, 0, 0, 1, 0, 0, 0, 1]
def box(k, x0, z0, x1, z1, y0, y1, c): g.append(dict(k=k, cf=[(x0+x1)/2, (y0+y1)/2, (z0+z1)/2]+I, s=[x1-x0, y1-y0, z1-z0], c=c))
box('Sea', -9000, -9000, 11000, 9000, -8, -6, '2f5566')
def own(x, z): return any(q[0] < x < q[2] and q[1] < z < q[3] for q in J['own'])
for r in J['inner']: box('Lawn', *r, -6, -.3, '56603f')
D = J['depth']; dep = lambda x, z: D[max(0, min(719, int((z+5504)//16)))][max(0, min(899, int((x+6200)//16)))]
for s in J['shore']:
    for a in range(8):
        for b in range(8):
            x, z = s[0]+a*16, s[1]+b*16; d = dep(x+8, z+8)
            if d > 0: t = min(1, d/74); y = -6+5.7*t*(1.6-.6*t); box('L', x, z, x+16, z+16, -9, y, '56603f' if y > -2.3 else 'c0b089')
for q in J['own']: box('Own', *q, -5, -.05, '77756f' if q[1] > -1500 else '566339')
box('Bay', 3480, 1080, 5560, 1190, -4.9, -1, 'c9b78c')
roads = []
for w in J['paths']: roads += [(p[0], p[1], w['half']) for p in w['p'][::2]]
G = json.load(open('/tmp/groves.json')) if len(sys.argv) > 3 else None
h.append(dict(k='r154_land', file='r154_land', cf=[0, 0, 0]+[20 if v else 0 for v in I]))
def road(x, z):
    b = 1e9
    for s in J['streets']:
        u = max(0, min(1, ((x-s[0])*(s[2]-s[0])+(z-s[1])*(s[3]-s[1]))/max(1, (s[2]-s[0])**2+(s[3]-s[1])**2))); b = min(b, math.hypot(x-s[0]-(s[2]-s[0])*u, z-s[1]-(s[3]-s[1])*u))
    for x_, z_, _ in roads: b = min(b, math.hypot(x-x_, z-z_))
    return b
n = 0
for i in range(-20, 31):
    for j in range(-19, 22):
        cx, cz = i*240+120, j*240+120
        if all(dep(cx+a*60, cz+b*60) > 80 and not own(cx+a*60, cz+b*60) for a in (-2, -1, 0, 1, 2) for b in (-2, -1, 0, 1, 2)) and road(cx, cz) > 195:
            t = (i*7+j*3) % 4*math.pi/2; c, s = round(math.cos(t)), round(math.sin(t)); n += 1; h.append(dict(k='g', file='r154_grove%d' % ((i*5+j*11) % 3+1), cf=[cx, -.3, cz]+[20*v for v in (c, 0, s, 0, 1, 0, -s, 0, c)]))
print(len(g), 'boxes', n, 'squares of wood'); json.dump(dict(ground=g, houses=h), open(sys.argv[2], 'w'))
