"""R167: the wristwatches of CORONEX, own designs, modelled part by part: case, fluted / ceramic / set bezels, dials with registers, applied markers, hands that run, bracelets link by link.
Every watch is one body, one bracelet for an arm (rounded square) and one for a round cuff, and three hands; colour, metal and gloss in two pictures. Units here: the case is 10 wide;
12 o'clock +y, the face +z, the skin z=0. In the file 12 o'clock is +x (the bracelet goes round y, as the older watches did).
python3 watches.py [ids...] [--world] [--look]   -> /home/claude/watch/{r167_watch,r167_watch_world}.glb"""
import sys; ARGS = sys.argv[1:]; sys.argv = ['x']; sys.path[:0] = ['/home/claude/ai-startup-sit/tools/rooms', '/home/claude/rooms', '/home/claude/view_cabin']
import room as R, kit3d as K3, numpy as np, cv2, math, json, struct
from room import *
pi = math.pi; HEX = lambda *a: [hexc(x) for x in a]
# ---- metals and light ------------------------------------------------------------------------------------------------
STEEL, GOLD, ROSE, BLACK, WHITE, BLUED = 'c9ced4', 'e3b25a', 'd9946c', '4c5059', 'e9edf1', '27406e'
# R175: the owner: "the watches are badly made". A window of the shop has no sky that metal could mirror: polished steel came out as grey plaster. Now the studio is painted into
# the picture: every point looks from the camera over the surface into a room with soft boxes and black cards, so a flat link has its own gradient and an edge its bright line.
EYE = np.array([0, -9., 31.])
ss = lambda a, b, x: (lambda t: t*t*(3-2*t))(np.clip((x-a)/(b-a), 0, 1))
def _card(d, c, up, hw, hh, soft_=.05): # a soft box: middle, which way is up, half width and height as tangents
    c = unit(np.array(c, float)); u = unit(np.cross(up, c)); v = np.cross(c, u); k = np.maximum(d @ c, 1e-4); a, b = (d @ u)/k, (d @ v)/k; return ss(hw+soft_, hw-soft_, np.abs(a))*ss(hh+soft_, hh-soft_, np.abs(b))*(d @ c > 0)
def env(d):
    x, y, z = d[..., 0], d[..., 1], d[..., 2]; e = .21+.38*ss(-.60, .55, y)+.20*ss(.3, 1., z)*ss(-.35, .5, y)
    e = e*(1-.62*ss(.16, .05, np.abs(y+.13))*ss(.90, .70, z)) # the black card: a dark line along every edge
    e = e+1.75*_card(d, (-.32, .80, .62), (0, 0, 1), .62, .20)+1.25*_card(d, (.88, .10, .42), (0, 1, 0), .10, .75)+.75*_card(d, (-.90, -.30, .34), (0, 1, 0), .08, .55)+.40*_card(d, (.1, -.86, .5), (0, 0, 1), .5, .09); return e
def off(P, c): return np.array(AWAY.get(c['p'].get('part'), (0, 0, 0)))
def refl(N, P=None):
    v = np.array([0, 0, 1.]) if P is None else unit(EYE-P); return 2*(N*v).sum(-1)[..., None]*N-v
def h2(a, b): q = np.sin(a*12.9898+b*78.233)*43758.5453; return q-np.floor(q)
def metal_(base, e): # colour of polished metal under this much light, in numbers of light; the brightest lights lose the colour
    c = lin(base)*(e*1.18)[..., None]; w_ = np.clip(e-1.05, 0, 1.2)[..., None]; return np.clip(c*(1-.45*np.clip(w_, 0, 1))+.42*w_, 0, 1.0)**(1/2.2)
def pave(X, Y, s, base, rim): # round stones in a honeycomb: a table split into light and shade, eight kites round it, beads of metal between
    r3 = math.sqrt(3)/2; j = np.floor(Y/(s*r3)); u = X/s-.5*(j % 2); i = np.floor(u); fx, fy = (u-i-.5), (Y/(s*r3)-j-.5)*r3; d = np.hypot(fx, fy); a = np.arctan2(fy, fx)+6.283*h2(i, j); k = np.floor(a/(pi/4)); m = np.floor(a/(pi/8))
    kite = .40+.98*h2(k+i*3, j*5+k)**1.2; star = .45+.9*h2(m+i*7, j*3+m*2); tab = np.where(np.cos(a) > .15, 1.30, .62)+.25*(h2(i*2, j*9)-.5); b = np.where(d < .17, tab, np.where(d < .30, star, kite)); b = b*(1-.55*ss(.40, .475, d)); fire = np.stack([1+.10*np.sin(k*2.1+i), np.ones_like(d), 1+.12*np.cos(k*1.7+j)], -1)
    c = base*b[..., None]*fire+np.clip(b-1, 0, 1)[..., None]*.6; gx, gy = X/s-.5*(j % 2), Y/(s*r3); bead = np.exp(-((np.abs(d-.56))/.035)**2); g = rim*(.20+.95*bead)[..., None]; return np.where((d < .475)[..., None], c, g)
def steps(X, Y, W, H, base, seed): # an emerald or baguette cut seen from above: frames within frames, each side a mirror of its own
    a, b = np.minimum(X, W-X), np.minimum(Y, H-Y); t = np.minimum(a, b)/(min(W, H)/2+1e-6); k = np.floor(t*3.3); side = np.where(a < b, np.where(X < W/2, 0, 1), np.where(Y < H/2, 2, 3)); v = .22+1.25*h2(side*3.1+k*1.7+seed, k*5.3+seed*2.7)**1.15; lg = (Y/H if H > W else X/W); v = np.where(k >= 3, .55+.75*ss(.25, .8, (lg*1.6+h2(seed, 3.)) % 1), v); line_ = 1-.35*np.exp(-(((t*3.3) % 1)/.07)**2)
    c = base*(v*line_)[..., None]; return c+np.clip(v-1.02, 0, 1)[..., None]*.9
_p0 = R.paint
def paint(c, P, N, w, h):
    q = c['p'].get('mk')
    if q is None: return _p0(c, P, N, w, h)
    kind, base = q[0], hexc(q[1]); X, Y = np.meshgrid((np.arange(w)+.5)/w*c['W'], (np.arange(h)+.5)/h*c['H']); P = np.asarray(P, float)-off(P, c); N = unit(np.asarray(N, float))
    if kind == 'pol': return metal_(base, env(refl(N, P)))
    if kind == 'bru':
        e = sum(k*env(refl(unit(N+np.array([x_, y_, 0])), P)) for x_, y_, k in ((0, 0, .2), (0, .22, .16), (0, -.22, .16), (0, .45, .12), (0, -.45, .12), (.10, 0, .12), (-.10, 0, .12))); g = K3.nsample(X*.03, Y, .09, 5, .06); g2 = K3.nsample(X*.02, Y, .03, 9, .05); return metal_(base, e*(1+.045*g+.05*g2))
    if kind == 'pave': return np.clip(pave(X, Y, q[2], hexc(q[1]), hexc(q[3]))*(.72+.42*env(refl(N, P)))[..., None], 0, 1)
    if kind == 'gem':
        sd = float(h2(P.mean((0, 1))[0]*3.1, P.mean((0, 1))[1]*2.3))*40; e = env(refl(N, P)); im = steps(X, Y, c['W'], c['H'], base, sd) if c['W']*c['H'] > .08 else np.broadcast_to(base*(.25+1.1*h2(sd, 1.)), (h, w, 3)); return np.clip(im*(.62+.5*e)[..., None]+.30*np.clip(e-1.1, 0, 1)[..., None], 0, 1)
    if kind == 'cer': e = env(refl(N, P)); return np.clip(base*(.72+.45*e)[..., None]+.34*np.clip(e-.75, 0, 1.2)[..., None], 0, 1)
    if kind == 'lea':
        g = K3.nsample(X, Y, .35, 9, .3); e_ = c['W']; im = base*(1+.16*g)[..., None]*(.72+.5*np.sin(np.clip(X/e_, 0, 1)*pi)**.5)[..., None]; im = im*(1-.30*np.exp(-(((Y/.9) % 1)-.5)**2/.004)*(np.abs(X/e_-.5) < .36))[..., None]; s = (np.abs(X-.42) < .07) | (np.abs(X-(e_-.42)) < .07); return np.clip(np.where((s & ((Y/.42) % 1 < .62))[..., None], hexc(q[2]), im), 0, 1)
    if kind == 'rub': return np.clip(base*((1-.35*((((Y/.75) % 1) < .28) & (np.abs(X/c['W']-.5) < .34)))*(.8+.35*np.sin(np.clip(X/c['W'], 0, 1)*pi)))[..., None], 0, 1)
    return np.clip(np.broadcast_to(base, (h, w, 3)), 0, 1)
R.paint = paint
def packn(C, d, size, keep): # the head has one page, the bracelets another: a skyline each
    A_, B_ = [c for c in C if c['p'].get('part') not in ('band', 'cuff')], [c for c in C if c['p'].get('part') in ('band', 'cuff')]
    if not B_: return pack1(A_, d, size, keep, 0)
    w_ = lambda l: sum(c['H']*c['W']*c['p']['dens']**2 for c in l); k = math.sqrt(w_(A_)/w_(B_))*.97; return max(pack1(A_, d, size, keep, 0), pack1(B_, d*k, size, keep, 1))
def pack1(C, d, size, keep, pg):
    L = []
    for c in C: q = c['p']['dens']; L.append((min(max(int(math.ceil(c['H']*d*q)), 2), size-4), min(max(int(math.ceil(c['W']*d*q)), 2), size-4), c))
    L.sort(key=lambda t: (-t[0], -t[1])); sky = [[0, size, 1]] # x, width, y
    for h, w, c in L:
        best = None; W = w+2
        for i in range(len(sky)):
            x = sky[i][0]
            if x+W > size: break
            y = 0; r = W; j = i
            while r > 0: y = max(y, sky[j][2]); r -= sky[j][1]; j += 1
            if y+h+2 <= size and (best is None or y < best[0]): best = (y, x, i)
        if best is None: return 99
        y, x, i = best
        if keep: c['rect'] = (x+1, y, w, h); c['pg'] = pg
        new = [x, W, y+h+2]; end = x+W; out = sky[:i]+[new]
        for s in sky[i:]:
            e = s[0]+s[1]
            if e > end: out.append([max(s[0], end), e-max(s[0], end), s[2]])
        sky = [out[0]]
        for s in out[1:]:
            if s[2] == sky[-1][2]: sky[-1][1] += s[1]
            else: sky.append(s)
    return 2
R.packn = packn
AWAY = dict(band=(0, 60, 0), cuff=(0, 120, 0)) # while the light is computed the two bracelets lie apart
MR = dict(pol=(.22, .12), bru=(.42, .10), pave=(.15, .05), gem=(.10, 0), cer=(.16, 0), lea=(.8, 0), rub=(.6, 0)) # gloss and metal: the mirror is in the picture already, the engine only adds the glint of its lamps
# ---- outlines: a case is a radius over the angle ------------------------------------------------------------------------
def outline(sh): # returns f(angle) for a half width of 1
    k = sh[0]
    if k == 'round': return lambda a: np.ones_like(a)
    if k == 'poly': n, p = sh[1], sh[2]; ph = np.arange(n)*2*pi/n+(sh[3] if len(sh) > 3 else pi/2); return lambda a: (sum(np.clip(np.cos(a-q), 0, 1)**p for q in ph))**(-1/p)
    if k == 'super': b, p = sh[1], sh[2]; return lambda a: (np.abs(np.cos(a))**p+np.abs(np.sin(a)/b)**p)**(-1/p)
class Watch(Room):
    def __init__(s, id, sh, lod): super().__init__(id); s.sh = outline(sh); s.lod = lod; s.part = 'body'; s.kindof = sh[0]
    def put(s, stuff): s.P[-1]['mk'] = stuff; s.P[-1]['part'] = s.part
    def turn(s, prof, stuff, n=96, wave=None, crease=34, dens=1., out=None):
        n = n if s.lod == 0 else max(24, n//4); a = np.linspace(0, 2*pi, n+1); f = s.sh(a); rows = []
        for r, z, *k in prof: q = f*r*(1+(wave(a)*k[0] if wave is not None and k else 0)); rows.append(np.stack([q*np.cos(a), q*np.sin(a), np.full(n+1, z)+(wave(a)*k[1] if wave is not None and len(k) > 1 else 0)], 1))
        s.add(np.array(rows), 'steel', 'ffffff', crease=crease, dens=dens, out=out if out is not None else None); s.put(stuff)
    def disc(s, R_, z, pic, dens=2.3): # a dial: a picture seen straight from the front
        n = 64 if s.lod == 0 else 28; a = np.linspace(0, 2*pi, n, endpoint=False)+.0137; f = s.sh(a)*R_; v = np.r_[[[0, 0, z]], np.stack([f*np.cos(a), f*np.sin(a), np.full(n, z)], 1)]; t = np.array([[0, 1+i, 1+(i+1) % n] for i in range(n)]); s.rawmesh(v, t, np.tile([0, 0, 1.], (len(v), 1)), 'poly', 'ffffff', dens=dens); s.P[-1]['skin'] = (pic, lambda p: p, 1.); s.P[-1]['part'] = s.part; s.P[-1]['mr'] = pic.mr
    def slab(s, F, w, h, d, stuff, bev=.12, dens=1., back=False): # a bevelled block without its bottom: a link, a marker
        W, H = w/2, h/2; b = min(bev, W*.45, H*.45, d*.8); top = np.array([[-W+b, -H+b, d], [W-b, -H+b, d], [W-b, H-b, d], [-W+b, H-b, d]]); mid = np.array([[-W, -H, d-b], [W, -H, d-b], [W, H, d-b], [-W, H, d-b]]); bot = mid*[1, 1, 0]; O_ = F([0, 0, -50])
        q = [(top[[0, 1]], top[[3, 2]])]+[(mid[[i, (i+1) % 4]], top[[i, (i+1) % 4]]) for i in range(4)]+[(bot[[i, (i+1) % 4]], mid[[i, (i+1) % 4]]) for i in range(4)]
        for i, (l, u) in enumerate(q):
            if s.lod and i > 4: continue
            P = np.array([F(l), F(u)]); m = P.mean((0, 1)); s.add(P, 'steel', 'ffffff', out=m+(m-F([0, 0, d*.2]))*90 if i else F([0, 0, 900]), dens=dens*(1 if i < 5 else .5), crease=5); s.put(stuff)
def picture(img, R_, mr=(.34, 0.)): # colour of a point of the dial; img covers the square of half side R_
    im = np.asarray(img, np.float32)
    class Pic:
        def color(s, P, N): h, w = im.shape[:2]; x = np.clip((P[:, 0]/R_*.5+.5)*w-.5, 0, w-1.01).astype(np.float32); y = np.clip((.5-P[:, 1]/R_*.5)*h-.5, 0, h-1.01).astype(np.float32); o = np.concatenate([cv2.remap(im, x[None, k:k+30000], y[None, k:k+30000], cv2.INTER_LINEAR)[0] for k in range(0, len(x), 30000)]); q = np.stack([P[:, 0]/R_, P[:, 1]/R_], 1); e = env(refl(unit(np.c_[q*(.30 if mr[0] > .2 else .42), np.ones(len(q))]), np.c_[P[:, :2], np.full(len(P), 2.)])); g_ = (.09 if mr[0] > .2 else .15)*np.clip(e-.5, 0, 1.6); return np.clip(o*(1-.4*g_[:, None])+g_[:, None]*np.array([.94, .98, 1.]), 0, 1)
    p = Pic(); p.mr = mr; p.turn = None; return p
# rawcharts of the room kit ask the frame for .turn: a plain function will do
class Id:
    def __call__(s, p): return p
    def turn(s, n): return n
# ---- dials ---------------------------------------------------------------------------------------------------------------
S = 1400
def grid(): v = (np.arange(S)+.5)/S*2-1; x, y = np.meshgrid(v, -v); return x, y, np.hypot(x, y), np.arctan2(y, x)
def sunray(col, k=.34, deep=.35, a0=.7): x, y, r, a = grid(); c = hexc(col); q = np.abs(np.cos(a-a0))**3+.6*np.abs(np.cos(a-a0-1.35))**6; n = .03*np.sin(a*210)+.02*np.sin(a*97+1); return np.clip(c*((1-k*.5+k*q+n)*(1-deep*np.clip(r, 0, 1)**2.4))[..., None]+.10*(q**2)[..., None], 0, 1)
def plain(col, deep=.2): x, y, r, a = grid(); return hexc(col)*(1-deep*np.clip(r, 0, 1)**2)[..., None]
def ink(im, mask, col): return np.where(mask[..., None], hexc(col), im) if mask.dtype == bool else im*(1-mask[..., None])+hexc(col)*mask[..., None]
def soft(d, w): return np.clip(1-(np.abs(d)-w)*S/2.2, 0, 1)
def ticks(im, n, r0, r1, w, col, skip=0): # n strokes from r0 to r1; skip: every skip-th is left out
    x, y, r, a = grid(); k = np.round((pi/2-a)/(2*pi/n)); d = r*np.sin((pi/2-a)-k*2*pi/n); m = soft(d, w)*(r > r0)*(r < r1)*(np.cos((pi/2-a)-k*2*pi/n) > 0)
    if skip: m = m*((k.astype(int) % skip) != 0)
    return ink(im, m, col)
def ringl(im, r0, w, col, cx=0, cy=0): x, y, r, a = grid(); return ink(im, soft(np.hypot(x-cx, y-cy)-r0, w), col)
def text(im, items):
    p = Image.fromarray((np.clip(im, 0, 1)*255).astype(np.uint8)); d = ImageDraw.Draw(p)
    for t, x, y, s, col, fam in items: d.text(((x*.5+.5)*S, (.5-y*.5)*S), t, font=font(fam, int(s*S/2)), fill=tuple(int(v*255) for v in hexc(col)), anchor='mm')
    return np.asarray(p)/255.
def around(im, words_, rad, s, col, fam, upright=False, start=0.): # words on a circle, 12 o'clock first
    p = Image.fromarray((np.clip(im, 0, 1)*255).astype(np.uint8)); n = len(words_); f = font(fam, int(s*S/2))
    for i, t in enumerate(words_):
        if not t: continue
        a = start+i/n*2*pi; g = Image.new('L', (int(s*S*1.6),)*2); ImageDraw.Draw(g).text((g.width/2, g.height/2), t, font=f, fill=255, anchor='mm'); turn = 0 if upright else -math.degrees(a)+(180 if pi/2 < a % (2*pi) < 3*pi/2 and upright is None else 0); g = g.rotate(turn, Image.BICUBIC); x, y = math.sin(a)*rad, math.cos(a)*rad; p.paste(Image.new('RGB', g.size, tuple(int(v*255) for v in hexc(col))), (int((x*.5+.5)*S-g.width/2), int((.5-y*.5)*S-g.height/2)), g)
    return np.asarray(p)/255.
def register(im, cx, cy, rr, col, inkc, nums, hand, ang, rim=None): # a small dial with fine circles, numbers and its hand
    x, y, r, a = grid(); q = np.hypot(x-cx, y-cy); m = np.clip((rr-q)*S/2, 0, 1); b = hexc(col)*(.92+.10*np.sin(q*S*.16))[..., None]*(1-.25*np.clip(q/rr, 0, 1)**4)[..., None]; im = im*(1-m[..., None])+b*m[..., None]
    if rim: im = ringl(im, rr, .009, rim, cx, cy)
    aa = np.arctan2(y-cy, x-cx)
    for n, r0, w in ((12, .74, .006), (60, .88, .003)): k = np.round((pi/2-aa)/(2*pi/n)); d = q*np.sin((pi/2-aa)-k*2*pi/n); im = ink(im, soft(d, w)*(q > rr*r0)*(q < rr*.97)*(np.cos((pi/2-aa)-k*2*pi/n) > 0), inkc)
    im = text(im, [(t, cx+math.sin(i/len(nums)*2*pi)*rr*.55, cy+math.cos(i/len(nums)*2*pi)*rr*.55, rr*.24, inkc, 'Jost:SemiBold') for i, t in enumerate(nums)]); ux, uy = math.sin(ang), math.cos(ang); al, ac = (x-cx)*ux+(y-cy)*uy, (x-cx)*uy-(y-cy)*ux; im = ink(im, soft(ac, .011*(1-.5*np.clip(al/rr, 0, 1)))*(al > -rr*.22)*(al < rr*.72), hand); return ink(im, np.clip((.03-q)*S/2, 0, 1), hand)
def sparkle(im, r0, r1, s, base, rim): x, y, r, a = grid(); g = pave(x+3, y+3, s, hexc(base), hexc(rim)); m = (r > r0) & (r < r1); return np.where(m[..., None], g, im)
def brand(im, col, y=.42, model='', s=.105, my=-.36): return text(im, [('CORONEX', 0, y, s, col, 'Cinzel:Bold')]+([(model, 0, my, .052, col, 'Jost:SemiBold')] if model else []))
# ---- the parts -------------------------------------------------------------------------------------------------------------
def case(w, metal, z1=2.1, side='bru', r=5.): # the middle of the case with a bright edge
    w.turn([(r*.90, .0), (r*.965, .35), (r, .8), (r, z1-.45)], (side, metal), crease=30, dens=.6); w.turn([(r, z1-.45), (r*.965, z1-.08), (r*.90, z1)], ('pol', metal), crease=30, dens=.6)
def bezel(w, kind, metal, r0, r1, z, h=.55, col=None, nums=None):
    m = (r0+r1)/2
    if kind == 'smooth': w.turn([(r1, z-.1), (r1*.985, z+h*.7), (m, z+h), (r0, z+h*.55), (r0, z-.6)], ('pol', metal), crease=45, out=(0, 0, 900), dens=.7)
    if kind == 'flute':
        n = 60; wave = lambda a: np.abs(((a/(2*pi)*n) % 1)-.5)*2-.5; seg = n*4
        if w.lod: w.turn([(r1, z-.1), (r1*.98, z+h*.55), (m, z+h), (r0, z+h*.5), (r0, z-.5)], ('pol', metal), out=(0, 0, 900))
        else: w.turn([(r1, z-.1, .012), (r1*.985, z+h*.35, .016, .05), (m*1.05, z+h*.95, .004, .13), (r0*1.045, z+h*1.0, 0, .10), (r0*1.02, z+h*.98), (r0, z+h*.7), (r0, z-.5)], ('pol', metal), n=seg, wave=wave, crease=14, dens=.9, out=(0, 0, 900))
    if kind == 'step': w.turn([(r1, z-.1), (r1, z+h*.6), (r1*.95, z+h), (r0*1.05, z+h), (r0, z+h*.5), (r0, z-.6)], ('bru', metal), crease=30, out=(0, 0, 900)); w.turn([(r1*1.001, z+h*.6), (r1*.95, z+h*1.01)], ('pol', metal), crease=30, out=(0, 0, 900))
    if kind == 'ceramic':
        w.turn([(r1, z-.1, .009), (r1, z+h*.55, .009), (r1*.965, z+h*.9)], ('pol', metal), n=240, wave=lambda a: np.clip(np.sin(a*48)*1.6, -1, 1), crease=40, dens=.6); w.turn([(r0, z+h*.62), (r0*.985, z+h*.3), (r0*.985, z-.6)], ('pol', metal), crease=30, out=(0, 0, 900))
        n = 72 if w.lod == 0 else 32; a = np.linspace(0, 2*pi, n, endpoint=False); i_, o_ = r0, r1*.967; v = np.r_[np.stack([i_*np.cos(a), i_*np.sin(a), np.full(n, z+h*.62)], 1), np.stack([o_*np.cos(a), o_*np.sin(a), np.full(n, z+h*.9)], 1)]; t = np.concatenate([[[k, n+k, n+(k+1) % n], [k, n+(k+1) % n, (k+1) % n]] for k in range(n)]); w.rawmesh(v, t, np.tile([0, 0, 1.], (len(v), 1)), 'poly', 'ffffff', dens=1.9); w.P[-1]['skin'] = (picture(col, r1, (.12, .1)), Id(), 1.); w.P[-1]['part'] = w.part; w.P[-1]['mr'] = (.12, .1)
    if kind in ('baguette', 'stones'):
        w.turn([(r1, z-.1), (r1, z+h*.35), (r1*.985, z+h*.45), (r0*1.01, z+h*.45), (r0, z+h*.30), (r0, z-.6)], ('pol', metal), crease=30, out=(0, 0, 900)); n = 44 if kind == 'baguette' else 40
        if w.lod: n = n//2
        for i in range(n):
            a = (i+.5)/n*2*pi; f = float(w.sh(np.array([a]))[0]); c = col[int(i/n*len(col)) % len(col)] if isinstance(col, (list, tuple)) else col; F = Frame((m*f*math.cos(a), m*f*math.sin(a), z+h*.42), RZ(a)); wd, hg = (r1-r0)*(.92 if kind == 'baguette' else .82), 2*pi*m*f/n*.90
            if kind == 'baguette': stone(w, F, wd, hg, .42, c, .62)
            else: stone(w, F, min(wd, hg), min(wd, hg), .40, c, .55, 8)
def stone(w, F, a, b, d, col, tab, n=4): # table and crown of a cut stone
    if n == 4: o = np.array([[-a/2, -b/2], [a/2, -b/2], [a/2, b/2], [-a/2, b/2]])
    else: q = np.arange(n)/n*2*pi+pi/n; o = np.stack([np.cos(q)*a/2, np.sin(q)*b/2], 1)
    i = o*tab if n != 4 else np.sign(o)*(np.abs(o)-min(a, b)*(1-tab)*.5); lo, up = F(np.c_[o, np.zeros(len(o))]), F(np.c_[i, np.full(len(o), d)]); w.rawmesh(np.r_[up], np.array([[0, k, k+1] for k in range(1, len(o)-1)]), np.tile(F.R[:, 2], (len(o), 1)), 'poly', 'ffffff', dens=.7); w.put(('gem', col))
    for k in range(len(o)): j = (k+1) % len(o); P = np.array([lo[[k, j]], up[[k, j]]]); m = P.mean((0, 1)); w.add(P, 'poly', 'ffffff', out=m+(m-F([0, 0, -d]))*90, dens=.7, crease=4); w.put(('gem', col))
def lugs(w, metal, band=5.2, r=5., style='three', metal2=None, col=None, horns=True): # four broad horns with a bright edge, and between them the end link the bracelet begins with
    for sy in (-1, 1):
        for sx in (-1, 1) if horns else ():
            x = sx*(band/2+.57); y0 = math.sqrt(max(r*r-x*x, 4))*.84; path = cr(np.array([[x*1.02, sy*y0, 1.30], [x*1.01, sy*(y0+1.0), 1.28], [x, sy*(y0+1.9), .98], [x*.99, sy*(y0+2.55), .42], [x*.985, sy*(y0+2.75), .05]]), 9 if w.lod == 0 else 4)
            a_ = np.array([(-.60, -.55), (.60, -.55), (.60, .30), (.44, .50), (-.44, .50), (-.60, .30), (-.60, -.55)]); rows = []
            for i, p in enumerate(path): t = unit(path[min(i+1, len(path)-1)]-path[max(i-1, 0)])*sy; nn = unit(np.cross([1, 0, 0], t)); u = i/(len(path)-1); k = 1-.22*u; rows.append(p+a_[:, :1]*k*np.array([1, 0, 0])+a_[:, 1:]*(1.05-.35*u)*nn)
            rows = np.array(rows)
            for q0, q1, stuff in ((3, 4, 'bru'), (2, 3, 'pol'), (4, 5, 'pol'), (1, 2, 'pol'), (5, 6, 'pol'), (0, 1, 'flat')): pr = rows[:, [q0, q1]]; m = pr.mean((0, 1)); cn = path.mean(0); w.add(pr, 'steel', 'ffffff', out=cn+(m-cn)*90, crease=40, dens=.9 if stuff != 'flat' else .3); w.put((stuff, metal if stuff != 'flat' else '2a2c30'))
            e = rows[-1]; v = np.r_[[e[:6].mean(0)], e[:6]]; d_ = np.tile([0, sy*1., 0], (7, 1)); t = np.array([[0, 1+k, 1+(k+1) % 6] for k in range(6)]); w.rawmesh(v, t if sy*sx < 0 else t[:, ::-1], d_, 'poly', 'ffffff', dens=.6); w.put(('pol', metal))
        c_ = {'three': ((0, .40, 'pol'), (-.30, .29, 'bru'), (.30, .29, 'bru')), 'five': tuple(((k-2)*.2, .185, 'pol' if k % 2 else 'bru') for k in range(5)), 'ice': ((0, .98, 'ice'),)}.get(style, ((0, .98, style),)); pts = cr(np.array([[sy*4.1, 1.38], [sy*4.9, 1.36], [sy*5.7, 1.20], [sy*6.5, .98]]), 8 if w.lod == 0 else 3); W = band+.06
        for cx, cw, st in c_:
            x0, x1 = (cx-cw/2)*W, (cx+cw/2)*W; b_ = .10; z_ = .03 if st == 'pol' else 0; top = np.array([[[x0, y, z-b_+z_], [x0+b_, y, z+z_], [x1-b_, y, z+z_], [x1, y, z-b_+z_]] for y, z in pts]); stuff = ('pave', col or 'f0f6fc', .47, metal) if st == 'ice' else (st, (metal2 or metal) if st == 'pol' else metal) if st in ('pol', 'bru') else st; w.add(top, 'steel', 'ffffff', out=(0, 0, 900), crease=30, dens=1.0 if st != 'ice' else 1.5); w.put(stuff)
            w.add(np.array([[[x, pts[-1][0], pts[-1][1]-.1] for x in (x0, x1)], [[x, pts[-1][0]-sy*.12, pts[-1][1]-.42] for x in (x0, x1)]]), 'steel', 'ffffff', out=(0, sy*900, 0), dens=.4); w.put(('bru', metal) if st in ('pol', 'bru', 'ice') else st)
def crown(w, metal, x=5., z=1.15, r=.62, L=.95, push=None):
    F = Frame((x, 0, z), RY(pi/2)); n = 20
    def cyl(F, r, L, wave=0, stuff=('pol', metal)):
        nn = (n*3 if wave else 12) if w.lod == 0 else 8; a = np.linspace(0, 2*pi, nn+1); k = 1+wave*np.sign(np.sin(a*n)) if wave and not w.lod else 1; rows = [np.stack([r_*np.cos(a)*(k if e else 1), r_*np.sin(a)*(k if e else 1), np.full(nn+1, zz)], 1) for r_, zz, e in ((r*.8, 0, 0), (r, .08, 1), (r, L-.12, 1), (r*.82, L, 0), (0, L, 0))]; w.add(np.array([F(q) for q in rows]), 'steel', 'ffffff', crease=30); w.put(stuff)
    cyl(F, r, L, .06)
    for a in push or (): G = Frame((x*math.cos(a)*1.0, x*math.sin(a), z), RZ(a) @ RY(pi/2)); cyl(G, .28, .5); cyl(G.at(0, 0, .4), .46, .5)
def marks(w, style, r, z, metal, col=None, skip=(), lume='f2f5ea'):
    for i in range(12):
        if i in skip: continue
        a = pi/2-i*pi/6; F = Frame((r*math.cos(a), r*math.sin(a), z), RZ(a)); big = i % 3 == 0
        if style == 'baton': w.slab(F, 1.0 if not big else 1.25, .34 if i else .62, .16, ('pol', metal), .05, 1.4)
        if style == 'dot':
            if big: w.slab(F, 1.0, .5 if i else .8, .18, ('pol', metal), .05, 1.4); w.slab(F.at(0, 0, .02), .72, .26 if i else .5, .2, ('flat', lume), .02, 1.4)
            else:
                nn = 14 if w.lod == 0 else 6; q = np.linspace(0, 2*pi, nn+1); C_ = lambda rr, zz: F(np.stack([rr*np.cos(q), rr*np.sin(q), np.full(nn+1, zz)], 1)); w.add(np.array([C_(.36, 0), C_(.36, .14), C_(.28, .18)]), 'steel', 'ffffff', crease=30); w.put(('pol', metal)); w.add(np.array([C_(.28, .17), C_(0, .171)]), 'poly', 'ffffff', out=(0, 0, 900)); w.put(('flat', lume))
        if style == 'gem': stone(w, F, 1.15 if big else .95, .42, .24, col[i % len(col)] if isinstance(col, (list, tuple)) else col, .6)
def hand(w, part, style, L, z, metal, lume=None, wd=.5): # points to 12; its middle is the origin
    w.part = part
    if style == 'leaf': # two bright halves with a ridge
        out = np.array([[-.12*wd/.5, -L*.16], [-wd*.52, L*.32], [0, L]]); ridge = .10
        for s_ in (-1, 1): P = np.array([[[0, -L*.18, z+ridge], [0, L*.32, z+ridge], [0, L, z+.02]], [[s_*.05, -L*.18, z], [s_*wd*.5, L*.32, z], [s_*.02, L, z]]], float); w.add(P, 'steel', 'ffffff', out=(0, L*.3, 900), dens=1.6, crease=5); w.put(('pol' if s_ > 0 else 'bru', metal))
    if style == 'bar':
        w.slab(Frame((0, L*.42, z)), wd, L*1.16, .13, ('pol', metal), .04, 1.5)
        if lume: w.slab(Frame((0, L*.58, z+.02)), wd*.55, L*.62, .13, ('flat', lume), .01, 1.5)
    if style == 'sec':
        w.slab(Frame((0, L*.35, z)), .09, L*1.3, .06, ('flat' if metal in ('c8382e', 'e8762c') else 'pol', metal), .01, 1.2); w.slab(Frame((0, -L*.24, z)), .26, L*.2, .07, ('flat' if metal in ('c8382e', 'e8762c') else 'pol', metal), .02, 1.2)
    n = 16; q = np.linspace(0, 2*pi, n+1); rr = {'hour': .52, 'minute': .44, 'second': .3}[part]; C_ = lambda k, zz: np.stack([k*np.cos(q), k*np.sin(q), np.full(n+1, zz)], 1); w.add(np.array([C_(rr, z), C_(rr, z+.14), C_(0, z+.16)]), 'steel', 'ffffff', crease=30); w.put(('pol', metal if metal not in ('c8382e', 'e8762c') else STEEL)); w.part = 'body'
def bracelet(w, style, metal, metal2=None, w0=5.2, w1=4., col='2a1d16', st='c9b28a', t=.62, s=.34):
    for part in ('band', 'cuff'):
        w.part = part
        if part == 'band': # round an arm 10 x 10: from edge to edge below the head
            hs, rh = 5.12, .55; pts = [(4.2, hs)]+[(hs-rh+rh*math.sin(a), hs-rh+rh*math.cos(a)) for a in np.linspace(0, pi/2, 5)]+[(hs-rh+rh*math.cos(a), -hs+rh-rh*math.sin(a)) for a in np.linspace(0, pi/2, 5)]; pts = np.array(pts+[(0, -hs)]); pts = np.r_[pts, pts[-2::-1]*[-1, 1]]
        else: a = np.linspace(math.radians(38), math.radians(322), 90); k_ = (np.abs(np.sin(a))**3.+np.abs(np.cos(a))**3.)**(-1/3.); pts = np.stack([5.12*k_*np.sin(a), 5.12*k_*np.cos(a)], 1)
        path = resample(np.c_[pts, np.zeros(len(pts))], 241)[:, :2]; L = np.linalg.norm(np.diff(path, axis=0), axis=1).sum()
        def fr(u): # a frame on the path: x across the bracelet, y along it, z outwards; the path lies in y z with z=0 at the middle of the arm
            i = np.clip(u, 0, 1)*240; k = int(min(i, 239)); f = i-k; p = path[k]*(1-f)+path[k+1]*f+np.array([AWAY[part][1], 0]); d = unit(path[min(k+2, 240)]-path[max(k-1, 0)]); tn = np.array([0, d[0], d[1]]); nn = np.array([0, -d[1], d[0]]); return Frame((0, p[0], p[1]-5.), np.stack([np.cross(tn, nn), tn, nn], 1))
        wid = lambda u: w1+(w0-w1)*abs(2*u-1)**1.3
        if style in ('leather', 'rubber'):
            N = 60 if w.lod == 0 else 24; rows, side1, side2 = [], [], []
            for u in np.linspace(0, 1, N+1): F = fr(u); W = wid(u)/2; rows.append(F(np.array([[-W, 0, t*.55], [-W+.25, 0, t], [W-.25, 0, t], [W, 0, t*.55]]))); side1.append(F(np.array([[-W, 0, 0], [-W, 0, t*.55]]))); side2.append(F(np.array([[W, 0, 0], [W, 0, t*.55]])))
            kind = ('lea', col, st) if style == 'leather' else ('rub', col); w.add(np.array(rows), 'poly', 'ffffff', out=None, dens=s*1.5, crease=60); w.put(kind)
            for q, e in ((side1, -1), (side2, 1)): w.add(np.array(q), 'poly', 'ffffff', out=(e*900, 0, 0), dens=s*.5); w.put(('flat', col))
            F = fr(.5).at(0, 0, t); w.slab(F, wid(.5)+.7, 1.5, .28, ('pol', metal), .08, s)
        else:
            N = int(round(L/1.18)) if w.lod == 0 else int(round(L/2.4)); rows = np.array([F_(np.array([[-wid(u)*.47, 0, t*.45], [wid(u)*.47, 0, t*.45]])) for u in np.linspace(0, 1, 61 if w.lod == 0 else 25) for F_ in (fr(u),)]); w.add(rows, 'poly', 'ffffff', out=None, dens=s*.35, crease=80); w.put(('flat', '1c1e22'))
            for i in range(N):
                u = (i+.5)/N; F = fr(u); W = wid(u); p = L/N
                if style == 'three': c = W*.40; sd = (W-c)/2; w.slab(F.at(0, 0, .02), c, p*.955, t, ('pol', metal2 or metal), .15, s*1.25); [w.slab(F.at(e*(c/2+sd/2), 0, 0), sd*.97, p*.955, t*.94, ('bru', metal), .13, s) for e in (-1, 1)]
                if style == 'five': c = W/5; [w.slab(F.at((k-2)*c, 0, .02 if k % 2 else 0), c*.95, p*.94, t, ('pol' if k % 2 else 'bru', (metal2 or metal) if k % 2 else metal), .13, s) for k in range(5)]
                if style == 'plate': w.slab(F, W, p*.78, t, ('bru', metal), .16, s); [w.slab(F.at(e*W*.17, p*.5, -.04), W*.24, p*.42, t*.8, ('pol', metal2 or metal), .08, s) for e in (-1, 1)]
                if style == 'ice': w.slab(F, W, p*.965, t, ('pave', col, .47, metal), .12, s*1.5)
        w.part = 'body'
def finish_(w, dens): # light of a photo studio, then colour, gloss and metal of every surface in the same places
    [p.__setitem__('cast', False) for p in w.P if p.get('part') in ('hour', 'minute', 'second')]; w.sky = (1., 1., 1.); w.bake(dens=dens, pages=2, rays=40 if w.lod else 90, bounces=1, expo=1.0, size=256 if w.lod else 1024)
    w.mr = []
    for g in (0, 1):
        z_ = w.pages[g].shape[0]; mr = np.zeros((z_, z_, 3), np.float32); mr[...] = (1, .5, 0)
        for c in w.C:
            if c['pg'] != g: continue
            X, Y, a, b = c['rect']; p = c['p']; q = MR.get((p.get('mk') or ('',))[0]) if p.get('mk') else p.get('mr'); q = q or (.45, 0); mr[max(Y-1, 0):Y+b+1, max(X-1, 0):X+a+1] = (1, q[0], q[1])
        w.mr.append(cv2.resize((mr*255+.5).astype(np.uint8), (z_//2, z_//2), interpolation=cv2.INTER_AREA))
def parts(w): # name -> mesh; hands turn about their own middle, which is the middle of the dial
    G = {}; T = RZ(-pi/2)/10.
    for p in w.P:
        v, f, n, uv, pg = p['fin']; v = v-np.array(AWAY.get(p.get('part'), (0, 0, 0))); q_ = p.get('part', 'body')
        if '--show' in ARGS: # as it lies in a window of the shop: ten past ten, the head in its measure to the bracelet, one bracelet
            if q_ == 'cuff': continue
            M_ = RZ({'hour': -(10+9/60)/12*2*pi, 'minute': -(9+32/60)/60*2*pi, 'second': -32/60*2*pi}.get(q_, 0)); v = (v @ M_.T)*(np.array([.72, 1, 1]) if q_ == 'band' else .72); n = n @ M_.T
        v = v; g = G.setdefault(p.get('part', 'body'), dict(v=[], f=[], n=[], uv=[], o=0)); g['v'].append(v @ T.T); g['f'].append(f+g['o']); g['n'].append(n @ RZ(-pi/2).T); g['uv'].append(uv); g['o'] += len(v)
    return {k: tuple(np.concatenate(g[a]) for a in ('v', 'f', 'n', 'uv')) for k, g in G.items()}
def write(out, watches): # one file, every watch with its two pictures; names: id:part
    gl = {'asset': {'version': '2.0', 'generator': 'NYD watches'}, 'scene': 0, 'scenes': [{'nodes': []}], 'nodes': [], 'meshes': [], 'materials': [], 'accessors': [], 'bufferViews': [], 'images': [], 'textures': [], 'samplers': [{'magFilter': 9729, 'minFilter': 9987, 'wrapS': 33071, 'wrapT': 33071}]}; blob = bytearray()
    def view(b, tg=None):
        while len(blob) % 4: blob.append(0)
        d = {'buffer': 0, 'byteOffset': len(blob), 'byteLength': len(b)}; blob.extend(b); d.update({'target': tg} if tg else {}); gl['bufferViews'].append(d); return len(gl['bufferViews'])-1
    def acc(a, tg, ct, ty, mm=False):
        d = {'bufferView': view(np.ascontiguousarray(a).tobytes(), tg), 'componentType': ct, 'count': len(a), 'type': ty}; d.update({'min': a.min(0).tolist(), 'max': a.max(0).tolist()} if mm else {}); gl['accessors'].append(d); return len(gl['accessors'])-1
    def tex(im, ext, name, prm): enc = cv2.imencode(ext, im[..., ::-1], prm)[1].tobytes(); gl['images'].append({'bufferView': view(enc), 'mimeType': 'image/jpeg' if ext == '.jpg' else 'image/png', 'name': name}); gl['textures'].append({'source': len(gl['images'])-1, 'sampler': 0}); return len(gl['textures'])-1
    def mesh(nm, v, f, n, uv, m):
        at = {'POSITION': acc(v.astype(np.float32), 34962, 5126, 'VEC3', True), 'NORMAL': acc(n.astype(np.float32), 34962, 5126, 'VEC3'), 'TEXCOORD_0': acc(uv.astype(np.float32), 34962, 5126, 'VEC2')}; gl['meshes'].append({'name': nm, 'primitives': [{'attributes': at, 'indices': acc(f.astype(np.uint32).reshape(-1), 34963, 5125, 'SCALAR'), 'material': m}]}); gl['nodes'].append({'name': nm, 'mesh': len(gl['meshes'])-1}); gl['scenes'][0]['nodes'].append(len(gl['nodes'])-1)
    for w in watches:
        k = []
        for g in (0, 1): c = tex(w.pages[g], '.jpg', w.name+f'_color{g}', [cv2.IMWRITE_JPEG_QUALITY, 92]); m = tex(w.mr[g], '.png', w.name+f'_mr{g}', []); gl['materials'].append({'name': w.name+str(g), 'pbrMetallicRoughness': {'baseColorTexture': {'index': c}, 'metallicRoughnessTexture': {'index': m}, 'metallicFactor': 1, 'roughnessFactor': 1}}); k.append(len(gl['materials'])-1)
        for nm, (v, f, n, uv) in parts(w).items(): mesh(w.name+'__'+nm, v, f, n, uv, k[nm in ('band', 'cuff')])
    gl['materials'].append({'name': 'plain', 'pbrMetallicRoughness': {'baseColorFactor': [1, 1, 1, 1], 'metallicFactor': 0, 'roughnessFactor': .6}}); o = .1; rv = np.array([[o, 0, 0], [-o, 0, 0], [0, o, 0], [0, -o, 0], [0, 0, o], [0, 0, -o]], float); rf = np.array([[0, 2, 4], [2, 1, 4], [1, 3, 4], [3, 0, 4], [2, 0, 5], [1, 2, 5], [3, 1, 5], [0, 3, 5]]); mesh('REF', rv, rf, rv/o, np.zeros((6, 2)), len(gl['materials'])-1)
    while len(blob) % 4: blob.append(0)
    gl['buffers'] = [{'byteLength': len(blob)}]; js = json.dumps(gl, separators=(',', ':')).encode()
    while len(js) % 4: js += b' '
    open(out, 'wb').write(struct.pack('<III', 0x46546C67, 2, 20+len(js)+8+len(blob))+struct.pack('<II', len(js), 0x4E4F534A)+js+struct.pack('<II', len(blob), 0x004E4942)+bytes(blob)); print(out, len(blob)//1024, 'KB')
# ---- look: what the engine will make of it, metal mirrors the studio ----------------------------------------------------------
def shot(w, eye, to=(0, 0, 0), fov=30, W=640, H=640, hands=(10, 9, 32), show=('body', 'cuff', 'hour', 'minute', 'second'), bg=(.10, .11, .13)):
    A = dict(hour=-(hands[0]+hands[1]/60)/12*2*pi, minute=-(hands[1]+hands[2]/60)/60*2*pi, second=-hands[2]/60*2*pi); T, U_, N_ = [], [], []
    for p in w.P:
        k = p.get('part', 'body')
        if k not in show: continue
        v, f, n, uv, pg = p['fin']; v = v-np.array(AWAY.get(k, (0, 0, 0))); M = RZ(A[k]) if k in A else np.eye(3); T.append((v @ M.T*(.72 if k not in ('band', 'cuff') else np.array([.72, 1, 1])))[f].reshape(-1, 9)); U_.append(uv[f]); N_.append((n @ M.T)[f])
    T, U_, N_ = c32(np.concatenate(T)), np.concatenate(U_), np.concatenate(N_); sc = L_.rt_new(T.ctypes.data, len(T), None); eye, to = np.asarray(eye, float), np.asarray(to, float); z = unit(to-eye); x = unit(np.cross(z, [0, 1, 0])); y = np.cross(x, z); t = math.tan(math.radians(fov/2)); u, v = np.meshgrid((np.arange(W*2)+.5)/W-1, 1-(np.arange(H*2)+.5)/H); d = unit(z+x*(u*t*W/H)[..., None]+y*(v*t)[..., None]).reshape(-1, 3)
    o = c32(np.broadcast_to(eye, d.shape)); dd = c32(d); i = np.empty(len(d), np.int32); tt = np.empty(len(d), F32); uv = np.empty((len(d), 2), F32); L_.rt_trace(sc, o.ctypes.data, dd.ctypes.data, None, len(d), 0, i.ctypes.data, tt.ctypes.data, uv.ctypes.data); ok = i >= 0; j = i[ok]; q = uv[ok]; W3 = np.stack([1-q[:, 0]-q[:, 1], q[:, 0], q[:, 1]], 1)[..., None]; m = (U_[j]*W3).sum(1); n = unit((N_[j]*W3).sum(1)); n = np.where(((n*d[ok]).sum(1) > 0)[:, None], -n, n); S_ = w.pages[0].shape[0]; a, b = (m[:, 0]*S_-.5).astype(np.float32), (m[:, 1]*S_-.5).astype(np.float32)
    im_ = np.concatenate([w.pages[0], w.pages[1]], 0).astype(np.float32); pgv = np.concatenate([np.full(len(p['fin'][1]), 1 if p.get('part') in ('band', 'cuff') else 0) for p in w.P if p.get('part', 'body') in show])[j]; b2 = b+pgv*S_; col = np.concatenate([cv2.remap(im_, a[None, k:k+30000].astype(np.float32), b2[None, k:k+30000].astype(np.float32), cv2.INTER_LINEAR)[0] for k in range(0, len(a), 30000)])/255
    c = col*(.86+.33*np.clip(n @ unit(np.array([-.3, .5, 1.])), 0, 1))[:, None]; im = np.tile(np.array(bg), (len(d), 1)); im[ok] = c; L_.rt_free(sc); return cv2.resize((np.clip(im, 0, 1)*255).astype(np.uint8).reshape(H*2, W*2, 3), (W, H), interpolation=cv2.INTER_AREA)
# ---- the collection ----------------------------------------------------------------------------------------------------------
def bezelring(col, split=None, inkc='f2f4f6', nums=('▲', '10', '20', '30', '40', '50'), n60=True):
    im = plain(col, 0); x, y, r, a = grid()
    if split: im = np.where((y < 0)[..., None], hexc(split), im)
    if n60: im = ticks(im, 60, .885, .93, .004, inkc, 5)
    return around(im, nums, .905, .10, inkc, 'Jost:Bold')
RAINBOW = ['e2333a', 'f0592a', 'f58f1f', 'f7c325', 'c8d92c', '5cc043', '1fae62', '19b3a0', '1c9ad6', '2563d4', '4a3fc8', '7a35c4', 'b030b4', 'e0307e']
def diver(id, lod, metal, face, bez, two=None, split=None, nums=None, dialink='f4f6f7', hands=None, date=True, model='MARINE 200', gmt=None, stones=None, pav=False):
    w = Watch(id, ('round',), lod); case(w, metal); lugs(w, metal, style='ice' if pav else 'three', metal2=two); crown(w, two or metal); im = face
    im = ticks(im, 60, .90, .955, .005, dialink); im = brand(im, dialink, model=model) if not pav else text(ink(im, (np.abs(grid()[0]) < .30) & (np.abs(grid()[1]-.42) < .078), '14161b'), [('CORONEX', 0, .42, .088, 'f4f8fc', 'Cinzel:Bold')])
    if date: x, y, r, a = grid(); im = ink(im, (np.abs(x-.66) < .105) & (np.abs(y) < .075), 'f6f6f2'); im = text(im, [('31', .66, 0, .12, '15171a', 'Jost:Bold')])
    w.disc(4.05, 1.72, picture(im, 4.05)); w.P[-1]['skin'] = (w.P[-1]['skin'][0], Id(), 1.)
    if stones: bezel(w, 'baguette', two or metal, 3.95, 5.05, 2.0, col=stones)
    else: bezel(w, 'ceramic', two or metal, 3.95, 5.05, 2.0, col=bezelring(bez, split, nums=nums or ('▲', '10', '20', '30', '40', '50')))
    marks(w, 'gem' if pav else 'dot', 3.05, 1.72, two or metal, col='dfe9f2', skip=(3,) if date else ()); h_ = hands or two or metal; hand(w, 'hour', 'bar', 2.0, 1.95, h_, 'f2f5ea', .52); hand(w, 'minute', 'bar', 2.95, 2.12, h_, 'f2f5ea', .42); hand(w, 'second', 'sec', 3.2, 2.30, gmt or two or metal); bracelet(w, 'ice' if pav else 'three', metal, two, **(dict(col='f0f6fc') if pav else {})); return w
def chrono(id, lod, sh, metal, face, reg, regink, dialink, bez, band, hands, two=None, bezc=None, model='CHRONOMASTER', bandkw={}, marks_='baton', gem=None, sec='c8382e', plate='bru', regrim=None, pav=None, lug=True, bezr=(3.95, 5.05)):
    w = Watch(id, sh, lod); case(w, metal, side=plate); lugs(w, metal, band=bandkw.get('w0', 5.2), style=band if band != 'plate' else 'bru', metal2=two, col=bandkw.get('col'), horns=lug); crown(w, two or metal, x=5.*float(w.sh(np.array([0.]))[0]), push=(.52, -.52)); im = face; im = ticks(im, 60, .91, .955, .0045, dialink); nm = (['60', '20', '40'], ['30', '10', '20'], ['12', '3', '6', '9'])
    for (cx, cy), n, a in zip(((-.44, 0), (.44, 0), (0, -.44)), nm, (.9, 4.2, 2.4)): im = register(im, cx, cy, .255, reg, regink, n, sec if sec in ('c8382e', 'e8762c') else regink, a, regrim)
    im = brand(im, dialink, y=.40, model='', s=.10); im = text(im, [(model, 0, .29, .045, dialink, 'Jost:SemiBold')]); w.disc(4.05, 1.72, picture(im, 4.05)); w.P[-1]['skin'] = (w.P[-1]['skin'][0], Id(), 1.); bezel(w, bez, two or metal, *bezr, 2.0, col=bezc); marks(w, marks_, 3.3, 1.72, two or metal, col=gem, skip=(3, 6, 9)); hand(w, 'hour', 'bar' if hands == 'bar' else 'leaf', 2.1, 1.95, two or metal, 'f2f5ea', .5); hand(w, 'minute', 'bar' if hands == 'bar' else 'leaf', 3.1, 2.12, two or metal, 'f2f5ea', .42); hand(w, 'second', 'sec', 3.3, 2.30, sec); bracelet(w, band, metal, two, **bandkw); return w
def stars(im, n=420, seed=3):
    q = np.random.default_rng(seed); p = Image.fromarray((np.clip(im, 0, 1)*255).astype(np.uint8)); d = ImageDraw.Draw(p)
    for _ in range(n): a, r = q.uniform(0, 2*pi), math.sqrt(q.uniform(0, 1))*.97; s = q.choice([1.6, 2.6, 4.2], p=[.5, .36, .14]); x, y = (r*math.cos(a)*.5+.5)*S, (.5-r*math.sin(a)*.5)*S; c = int(q.uniform(150, 255)); d.ellipse((x-s, y-s, x+s, y+s), fill=(c, c, min(255, c+12)))
    return np.asarray(p)/255.
def orbita(lod):
    w = Watch('orbita', ('round',), lod); case(w, ROSE, side='pol'); lugs(w, ROSE, style=('lea', '1b2546', 'd8b48c')); crown(w, ROSE, r=.7); x, y, r, a = grid(); im = stars(sunray('14245c', .3, .5)); 
    for q in (.30, .44, .58, .72): im = ringl(im, q, .0035, 'c98a62')
    g = np.exp(-(r/.10)**2); im = im+(np.array([1., .74, .25])*g[..., None]*1.2); im = ink(im, np.clip((.065*(1+.35*np.cos(a*12))-r)*S/2, 0, 1), 'f7c65a')
    for q, an, s, c in ((.30, 1.9, .028, 'd9d2c4'), (.44, .4, .04, 'e2a24e'), (.58, 3.9, .044, '5aa8e0'), (.72, 5.4, .036, 'd8553a')): im = ink(im, np.clip((s-np.hypot(x-q*math.cos(an), y-q*math.sin(an)))*S/2, 0, 1), c); im = ink(im, .45*np.clip((s*.8-np.hypot(x-q*math.cos(an)-s*.35, y-q*math.sin(an)+s*.35))*S/2, 0, 1), '101224')
    im = ticks(im, 60, .90, .95, .004, 'e8d2c0'); im = text(im, [('CORONEX', 0, .815, .07, 'f0dccb', 'Cinzel:Bold')]); w.disc(4.15, 1.72, picture(im, 4.15)); w.P[-1]['skin'] = (w.P[-1]['skin'][0], Id(), 1.); bezel(w, 'smooth', ROSE, 4.05, 5.05, 2.0, .62); marks(w, 'baton', 3.55, 1.72, ROSE, skip=(0,)); hand(w, 'hour', 'leaf', 2.1, 1.95, ROSE, wd=.7); hand(w, 'minute', 'leaf', 3.2, 2.12, ROSE, wd=.56); hand(w, 'second', 'sec', 3.3, 2.3, ROSE); bracelet(w, 'leather', ROSE, col='1b2546', st='d8b48c'); return w
def skeleton(lod): # a barrel of carbon, the works of bronze behind the hands
    w = Watch('voltage', ('super', 1.16, 3.6), lod); CB = '2e3238'; case(w, CB, side='cer'); x, y, r, a = grid(); im = plain('0d0f12', .2); q = np.random.default_rng(2)
    def gear(im, cx, cy, R_, n, col, spokes=5): d = np.hypot(x-cx, y-cy); b = np.arctan2(y-cy, x-cx); e = R_*(1+.06*np.sign(np.sin(b*n))); m = (np.clip((e-d)*S/2, 0, 1)*np.clip((d-R_*.74)*S/2, 0, 1)); m = np.maximum(m, (d < R_*.22)); m = np.maximum(m, soft(d*np.sin((b % (2*pi/spokes))-pi/spokes), R_*.055)*(d < R_*.8)); sh = 1+.35*np.sin(b*2+cx*9)+.05*np.sin(d*S*.4); return im*(1-m[..., None])+np.clip(hexc(col)*sh[..., None], 0, 1)*m[..., None]
    for cx, cy, R_, n, c, sp in ((-.36, .34, .34, 40, 'b98a4a', 5), (.40, .26, .26, 34, '8f959c', 4), (.30, -.36, .36, 44, 'c79a56', 6), (-.42, -.34, .22, 28, '9aa0a6', 4), (0, -.72, .17, 24, 'd0a460', 3), (.02, .02, .20, 26, '767c84', 5)): im = gear(im, cx, cy, R_, n, c, sp)
    for u0, v0, u1, v1 in ((-.9, .75, .9, .1), (-.9, -.1, .85, -.8), (-.15, 1.1, .1, -1.1)): L = math.hypot(u1-u0, v1-v0); tx, ty = (u1-u0)/L, (v1-v0)/L; al, ac = (x-u0)*tx+(y-v0)*ty, (x-u0)*ty-(y-v0)*tx; im = ink(im, soft(ac, .040), '3a3f46'); im = ink(im, soft(ac+.03, .006), '7f868e')
    for cx, cy in ((-.36, .34), (.4, .26), (.3, -.36), (-.42, -.34), (0, -.72)): d = np.hypot(x-cx, y-cy); im = ink(im, np.clip((.035-d)*S/2, 0, 1), 'd8264a')
    im = text(im, [('CORONEX', 0, .66, .085, 'ffffff', 'Oswald:SemiBold')]); f = w.sh(np.arctan2(y, x)); im = np.where((r > .92*f/1.16)[..., None], hexc('1a1d21'), im)
    w.disc(3.7, 1.72, picture(im, 3.7*1.16)); w.P[-1]['skin'] = (w.P[-1]['skin'][0], Id(), 1.); bezel(w, 'step', CB, 3.6, 5.05, 2.0, .7); w.turn([(4.5, 2.71), (4.36, 2.72)], ('flat', '1f9bff'), out=(0, 0, 900))
    for i in range(6): an = pi/6+i*pi/3; f_ = float(w.sh(np.array([an]))[0]); F = Frame((4.62*f_*math.cos(an), 4.62*f_*math.sin(an), 2.68)); w.slab(F, .5, .5, .12, ('pol', 'c9ced4'), .1)
    lugs(w, CB, band=6.4, style=('rub', '1767b8'), horns=False); crown(w, 'c9ced4', x=5., r=.8, L=.9); marks(w, 'baton', 3.15, 1.8, 'f3f6f8'); hand(w, 'hour', 'bar', 2.0, 1.95, 'e8ecef', '1f9bff', .56); hand(w, 'minute', 'bar', 3.0, 2.12, 'e8ecef', '1f9bff', .44); hand(w, 'second', 'sec', 3.2, 2.3, 'e8762c'); bracelet(w, 'rubber', 'c9ced4', col='1767b8', w0=6.4, w1=4.6, t=.8); return w
def deco(lod): # a tall rectangle, roman figures, blued hands
    w = Watch('palais', ('super', 1.22, 9.), lod); case(w, GOLD, side='bru'); x, y, r, a = grid(); f = w.sh(np.arctan2(y, x))/1.22; im = plain('f3ecdb', .12); im = im*(1-.03*np.sin(x*120)*np.sin(y*120))[..., None]
    for k in (.60, .66): im = ink(im, soft(r-k*f, .0045), '2a2622')
    n = 60; q = np.round((pi/2-a)/(2*pi/n)); d = r*np.sin((pi/2-a)-q*2*pi/n); im = ink(im, soft(d, .004)*(r > .60*f)*(r < .66*f), '2a2622'); p = im
    for i, t in enumerate(('XII', 'I', 'II', 'III', 'IV', 'V', 'VI', 'VII', 'VIII', 'IX', 'X', 'XI')): b = pi/2-i*pi/6; k = float(w.sh(np.array([b]))[0])/1.22*.79; p = text(p, [(t, k*math.cos(b), k*math.sin(b), .16 if len(t) < 4 else .118, '1c1a18', 'Playfair Display:Bold')])
    im = text(p, [('CORONEX', 0, .32, .085, '1c1a18', 'Cinzel:Bold'), ('GENEVA STREET, NEW YORK', 0, -.33, .034, '1c1a18', 'Jost:SemiBold')]); w.disc(3.98, 1.72, picture(im, 3.98*1.22)); w.P[-1]['skin'] = (w.P[-1]['skin'][0], Id(), 1.); bezel(w, 'smooth', GOLD, 3.9, 5.05, 2.0, .5); lugs(w, GOLD, band=6.6, style=('lea', '4a2418', 'd0a070'), horns=False); crown(w, GOLD, r=.55); F = Frame((5.95, 0, 1.15), RY(pi/2)); stone(w, F, .8, .8, .4, '2f5fd0', .5, 8); hand(w, 'hour', 'leaf', 1.9, 1.95, BLUED, wd=.5); hand(w, 'minute', 'leaf', 2.9, 2.12, BLUED, wd=.42); hand(w, 'second', 'sec', 2.4, 2.3, BLUED); bracelet(w, 'leather', GOLD, col='4a2418', st='d0a070', w0=6.6, w1=5.); return w
B4 = ('24', '4', '8', '12', '16', '20')
LIST = dict(
    marine_black=lambda l: diver('marine_black', l, STEEL, sunray('16181b', .22), '131518'),
    cavalier=lambda l: diver('cavalier', l, STEEL, sunray('15181a', .2), '0f5a3a'),
    marine_royal=lambda l: diver('marine_royal', l, STEEL, sunray('1c4a9e', .5), '12305f', two=GOLD, dialink='f7eed6'),
    marine_gold=lambda l: diver('marine_gold', l, GOLD, sunray('d9a441', .5), '14161a', dialink='2a1d0c', two=GOLD),
    vertige=lambda l: diver('vertige', l, STEEL, sunray('141619', .2), '14161a', split='a81f2d', nums=B4, model='GMT MERIDIAN', gmt='c8382e'),
    gmt_night=lambda l: diver('gmt_night', l, STEEL, sunray('162a5c', .5), '14161a', split='1d4f9e', nums=B4, model='GMT MERIDIAN', gmt='e8762c'),
    gmt_gold=lambda l: diver('gmt_gold', l, GOLD, sunray('6b4426', .5), '4a2c18', nums=B4, two=GOLD, model='GMT MERIDIAN', dialink='f3dfba'),
    frost=lambda l: diver('frost', l, WHITE, sparkle(plain('dfe8f0', .1), 0, 1, .083, 'f4f9ff', 'b9c6d2'), None, stones=['eef6fc', 'cfe2f2', 'ffffff', 'dcebf7'], date=False, pav=True),
    regatta=lambda l: chrono('regatta', l, ('round',), GOLD, sunray('eddcb4', .28, .2), '2b2119', 'f0dfba', '3a2a18', 'flute', 'three', 'bar', regrim='c79a4a', sec='c8382e'),
    bastion=lambda l: chrono('bastion', l, ('poly', 10, 46.), BLACK, sunray('1a1c20', .25), '5b1220', 'f2e4e4', 'e8eaec', 'step', 'plate', 'bar', model='BASTION', lug=False, bandkw=dict(w0=7.4, w1=4.8), regrim='8a2436'),
    bastion_ice=lambda l: chrono('bastion_ice', l, ('poly', 10, 46.), BLACK, sparkle(plain('17181c', .1), 0, 1, .066, '4a4e5a', '101114'), '7c1c30', 'f7d5da', 'eef1f4', 'stones', 'ice', 'bar', model='BASTION', bezc=['f4f9ff', 'dfeaf6'], lug=False, bandkw=dict(w0=7.4, w1=4.8, col='4a4e5a'), regrim='d85a72', marks_='gem', gem='f3f8ff'),
    spectrum=lambda l: spectrum(l), orbita=orbita, voltage=skeleton, palais=deco,
    vivant=lambda l: chrono('vivant', l, ('round',), ROSE, sunray('0f5b4c', .5), 'e9c9ae', '3a1f14', 'f2ddcc', 'smooth', 'five', 'leaf', model='VIVANT', regrim='d9946c', sec=ROSE))
def spectrum(l):
    w = Watch('spectrum', ('round',), l); case(w, GOLD); lugs(w, GOLD, style='five'); crown(w, GOLD); im = sparkle(plain('b97a20', .1), 0, .80, .083, 'fbfdff', 'e0ae4a'); im = ticks(im, 60, .87, .93, .006, '3a2408'); x, y, r, a = grid(); im = ink(im, (np.abs(x) < .29) & (np.abs(y-.40) < .075), '14161c'); im = text(im, [('CORONEX', 0, .40, .085, 'f6d68a', 'Cinzel:Bold')]); w.disc(4.05, 1.72, picture(im, 4.05)); w.P[-1]['skin'] = (w.P[-1]['skin'][0], Id(), 1.); bezel(w, 'baguette', GOLD, 3.95, 5.05, 2.0, col=RAINBOW); marks(w, 'gem', 3.3, 1.72, GOLD, col=[RAINBOW[int((((12-i) % 12+3) % 12)/12*14)] for i in range(12)]); hand(w, 'hour', 'leaf', 2.0, 1.95, GOLD, wd=.62); hand(w, 'minute', 'leaf', 3.0, 2.12, GOLD, wd=.5); hand(w, 'second', 'sec', 3.2, 2.3, GOLD); bracelet(w, 'five', GOLD); return w
if __name__ == '__main__':
    lod = 1 if '--world' in ARGS else 0; ids = [a for a in ARGS if not a.startswith('-')] or list(LIST); out = []
    for id in ids: w = LIST[id](lod); finish_(w, 60 if lod else 95); out.append(w); print(id, sum(len(p['fin'][1]) for p in w.P), 'triangles', '%.0f px/unit' % w.px)
    if '--look' in ARGS:
        T = [np.concatenate([shot(w, (0, 0, 34), fov=20, W=460, H=460, show=('body', 'hour', 'minute', 'second')), shot(w, (-13, -13, 22), (0, 0, -2), 25, 460, 460)], 0) for w in out]; n = min(4, len(T)); T += [np.zeros_like(T[0])]*(-len(T) % n); cv2.imwrite('/home/claude/watch/look.jpg', np.concatenate([np.concatenate(T[i:i+n], 1) for i in range(0, len(T), n)])[..., ::-1])
    if '--portrait' in ARGS:
        for w in out: cv2.imwrite(f'/home/claude/watch/big_{w.name}.png', shot(w, (-4, -12, 21), (.3, -.4, 0), 24, 1000, 900, bg=(.10, .04, .05), show=('body', 'hour', 'minute', 'second', 'cuff'))[..., ::-1])
    if '--file' in ARGS: write('/home/claude/watch/r167_watch'+('_show' if '--show' in ARGS else '_world' if lod else '')+'.glb', out)
