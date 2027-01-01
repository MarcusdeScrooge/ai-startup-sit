"""R168: GRAVEN, the gothic house of the game (it was called STERLING SAINTS), and new things of PALISADE. Classic shirt and trouser pictures, 585 x 559.
Everything is our own: the name, the star of thorns, the serpent on a dagger, the wings, the moth, the cross of four lancets.
python3 graven.py OUTDIR [ids...] -> pictures and sheet.jpg with every thing on a figure"""
import sys, os; sys.path[:0] = [os.path.dirname(os.path.abspath(__file__)), '/home/claude/ai-startup-sit/tools/rooms', '/home/claude/rooms']
import clothes as K; from clothes import *
pi = math.pi; rgb = lambda c: hexc(c) if isinstance(c, str) else np.asarray(c, np.float32); cat = np.concatenate
# ---- cloth lies in folds: one height for a whole sleeve or a whole chest, so that they run on round the corner -------------------
ST_T = (165, 74, 390, 128); ST_R = (19, 355, 262, 128); ST_L = (308, 355, 262, 128)
def ridges(w, h, L, seed, soft=1.): # L: (x, y, angle, length, width, height, bend); w is a way round
    g = np.random.default_rng(seed); Y, X = np.mgrid[0:h*2, 0:w*2].astype(np.float32)/2; z = np.zeros_like(X)
    for x, y, a, l, b, k, q in L:
        dx = (X-x+w/2) % w-w/2; dy = Y-y; u = dx*math.cos(a)+dy*math.sin(a); v = -dx*math.sin(a)+dy*math.cos(a)-q*(u*u)/max(l, 1)
        m = np.abs(u) < l*1.6; z += np.where(m, k*np.exp(-(v/b)**2)*np.exp(-(u/l)**4), 0)
    return z
def drape(s, kind, k=1., seed=1):
    g = np.random.default_rng(seed); U = g.uniform; sh = np.ones((H*S, W*S), np.float32)
    def lay(st, L, hard=1.):
        x, y, w, h = st; z = ridges(w, h, L, seed); z += .5*cv2.resize(g.normal(0, 1, (h//7+2, w//9+2)).astype(np.float32), (w*2, h*2), interpolation=cv2.INTER_CUBIC)*.35
        gy, gx = np.gradient(z); q = 1+k*hard*np.clip(-(gy*1.25+gx*.45), -.9, .9)*.42-k*.05*np.clip(-z, 0, 2); q = cv2.resize(q.astype(np.float32), (w*S, h*S), interpolation=cv2.INTER_CUBIC); sh[y*S:(y+h)*S, x*S:(x+w)*S] *= q
    if kind in ('top', 'coat', 'tee'):
        L = []
        for c in (0, 196, 261): # from the arm-pits down to the middle: x of the strip is R F L B
            for i in range(5): L.append((c+U(-8, 8), 20+i*9+U(-3, 3), (1 if g.random() < .5 else -1)*U(.5, 1.0), U(10, 20), U(1.6, 3.2), U(.9, 1.8), U(-.3, .3)))
        for i in range(16): L.append((U(0, 390), U(62, 112), U(-.35, .35), U(12, 30), U(1.8, 3.6), U(.7, 1.7), U(-.5, .5))) # cloth gathers over the hem
        for i in range(8): L.append((U(0, 390), U(26, 66), U(-1.2, 1.2), U(10, 22), U(2.4, 4.4), U(.4, .9), U(-.3, .3)))
        lay(ST_T, L, .8 if kind != 'coat' else .5); top = 50 if kind == 'tee' else 110
        for st in (ST_R, ST_L):
            L = [(U(0, 262), U(3, 18), U(.4, 1.2)*(1 if g.random() < .5 else -1), U(8, 16), U(1.6, 3), U(.6, 1.4), 0) for _ in range(6)]
            if kind != 'tee':
                L += [(U(0, 262), 56+U(-16, 16), U(-.55, .55), U(12, 30), U(1.7, 3.2), U(1.0, 2.2), U(-.8, .8)) for _ in range(17)]; L += [(U(0, 262), U(80, 98), U(-.2, .2), U(20, 44), U(1.6, 2.6), U(1.0, 2.0), U(-.3, .3)) for _ in range(9)]
            lay(st, L, 1. if kind != 'coat' else .62)
    else:
        lay(ST_T, [(U(0, 390), U(92, 124), U(-.9, .9), U(10, 22), U(1.6, 3.2), U(.8, 1.6), 0) for _ in range(14)], .8)
        for st in (ST_R, ST_L): lay(st, [(U(0, 262), U(4, 26), U(-1, 1), U(10, 22), U(1.8, 3.4), U(.7, 1.4), 0) for _ in range(8)]+[(U(0, 262), 58+U(-13, 13), U(-.5, .5), U(12, 30), U(1.6, 3.), U(.8, 1.9), U(-.7, .7)) for _ in range(13)]+[(U(0, 262), U(86, 108), U(-.22, .22), U(20, 46), U(1.7, 2.8), U(1.1, 2.2), U(-.3, .3)) for _ in range(11)], 1.)
    s.folds = sh*(.5+.5*s.folds); return s
def apart(s, k=1.): # a sleeve is a thing of its own: shade where it meets the chest, light on its shoulder (dark jackets looked like waistcoats)
    def mul(r, f): x, y, w, h = r; X, Y = np.meshgrid((np.arange(w*S)+.5)/S, (np.arange(h*S)+.5)/S); q = s.im[y*S:(y+h)*S, x*S:(x+w)*S]; q[:] = np.clip(q*(1+(f(X, Y, w, h)-1)*k)[..., None], 0, 255)
    for o in 'FB': mul(TORSO[o], lambda X, Y, w, h: 1-.52*np.exp(-(np.minimum(X, w-X)/4.6)**1.5)*np.clip((Y+6)/26, 0, 1)); [s.line(TORSO[o], [(a+b*t, y) for t, y in ((0, 0), (.9, 10), (1.3, 22), (1.1, 34), (0, 46))], '000000', .7, None, .5*k) for a, b in ((4, 2.2), (124, -2.2))]
    for o in 'RL': mul(TORSO[o], lambda X, Y, w, h: .60+.14*np.clip(Y/h, 0, 1))
    for A, inner, near in ((RL, 'L', 1), (LL, 'R', -1)):
        mul(A[inner], lambda X, Y, w, h: 0*X+.60)
        for o in 'FB': e = near if o == 'F' else -near; mul(A[o], lambda X, Y, w, h, e=e: (1+.16*np.exp(-((X/w-(.30 if e > 0 else .70))/.22)**2)-.40*np.exp(-((w-X if e > 0 else X)/9)**1.6))*(1+.20*np.exp(-((Y-3.5)/3.2)**2)-.22*np.exp(-(Y/1.1)**2)))
        mul(out_(A), lambda X, Y, w, h: (1+.14*np.exp(-((X/w-.5)/.3)**2))*(1+.20*np.exp(-((Y-3.5)/3.2)**2)-.22*np.exp(-(Y/1.1)**2)))
    return s
out_ = lambda A: A['R'] if A is RL else A['L'] # the outer side of an arm or a leg
# ---- what is put on cloth: a mask, then ink, silver, thread, leather, chenille -----------------------------------------------------
class Mark:
    def __init__(s, r): s.r = r; s.w, s.h = r[2]*S, r[3]*S; s.m = np.zeros((s.h, s.w), np.uint8)
    def poly(s, P, v=255): cv2.fillPoly(s.m, [np.round(np.asarray(P, np.float32)*S*16).astype(np.int32)], v, cv2.LINE_AA, 4); return s
    def line(s, P, t, v=255, closed=False): cv2.polylines(s.m, [np.round(np.asarray(P, np.float32)*S*16).astype(np.int32)], closed, v, max(1, round(t*S)), cv2.LINE_AA, 4); return s
    def disc(s, x, y, R, v=255): cv2.circle(s.m, (int(x*S*16), int(y*S*16)), int(R*S*16), v, -1, cv2.LINE_AA, 4); return s
    def text(s, t, cx, cy, size, fam=BLK, turn=0, track=.02, v=255):
        q = S; f = font(fam, int(size*q)); ws = [f.getlength(c)+size*q*track for c in t]; im = Image.new('L', (int(sum(ws))+40, int(size*q*2.2))); d = ImageDraw.Draw(im); X = 20
        for c, a in zip(t, ws): d.text((X, size*q*1.1), c, 255, f, anchor='lm'); X += a
        im = np.array(im.rotate(turn, expand=True, resample=Image.BICUBIC)); x0, y0 = int(cx*q-im.shape[1]/2), int(cy*q-im.shape[0]/2); sx, sy = max(0, -x0), max(0, -y0); ex, ey = min(im.shape[1], s.w-x0), min(im.shape[0], s.h-y0)
        if ex > sx and ey > sy: a = im[sy:ey, sx:ex].astype(np.float32)/255; t_ = s.m[y0+sy:y0+ey, x0+sx:x0+ex]; t_[:] = (t_*(1-a)+v*a).astype(np.uint8)
        return s
    def arc(s, t, cx, cy, Wd, lift, size, fam=BLK, turn=14, v=255):
        n = len(t); [s.text(c, cx+(2*i/(n-1)-1)*Wd, cy-lift*(1-(2*i/(n-1)-1)**2), size, fam, -(2*i/(n-1)-1)*turn, 0, v) for i, c in enumerate(t) if c != ' ']; return s
_n = np.random.default_rng(3).normal(0, 1, (560, 560)).astype(np.float32); _n = cv2.GaussianBlur(_n, (0, 0), 1.1); _n /= _n.std()
def put(s, mk, col, style='ink', k=1.):
    x, y, w, h = mk.r; a = mk.m.astype(np.float32)/255; q = s.im[y*S:(y+h)*S, x*S:(x+w)*S]; c = np.ones((mk.h, mk.w, 3), np.float32)*rgb(col); n = _n[:mk.h, :mk.w]; Y, X = np.mgrid[0:mk.h, 0:mk.w].astype(np.float32)
    if style == 'ink': a = a*(1-.30*np.clip(n-.5, 0, 1))
    else:
        R_ = {'silver': 1.5, 'gold': 1.5, 'thread': .9, 'leather': 1.1, 'chenille': 1.6, 'rubber': 1.0}[style]*S; d = np.minimum(cv2.distanceTransform((mk.m > 127).astype(np.uint8), cv2.DIST_L2, 5), R_)/R_; z = np.sin(d*pi/2); z = cv2.GaussianBlur(z.astype(np.float32), (0, 0), .22*S); gy, gx = np.gradient(z*R_)
        sh_ = cv2.GaussianBlur(a, (0, 0), 1.1*S); q *= (1-.55*np.clip(np.roll(np.roll(sh_, int(.7*S), 0), int(.4*S), 1)-a*.0, 0, 1))[..., None] # its shadow on the cloth
        L_ = -(gy*.85+gx*.5)
        if style in ('silver', 'gold'): N = 1/np.sqrt(1+gx*gx+gy*gy); b = .62+.75*L_*N+.16*np.sin((Y+X*.25)/S*.55); b += .9*np.exp(-((L_*N-.52)/.12)**2); c = c*np.clip(b, .16, 1.75)[..., None]
        if style == 'rubber': c = c*(1+.5*L_)[..., None]
        if style == 'thread': c = c*(.92+.42*L_+.16*np.sin((X+Y*.9)*1.25)+.05*n)[..., None]
        if style == 'leather': c = c*(1+.55*L_+.10*n)[..., None]
        if style == 'chenille': c = c*(.93+.38*L_+.17*n+.08*np.sin(X*.9)*np.sin(Y*.9))[..., None]
    a = (a*k)[..., None]; q[:] = q*(1-a)+np.clip(c, 0, 255)*a
    if style == 'leather': # stitches inside the edge
        d = cv2.distanceTransform((mk.m > 127).astype(np.uint8), cv2.DIST_L2, 5)/S; e = (np.abs(d-.95) < .24)*(np.sin((X*1.1+Y*.9)/S*3.6) > -.1); q[e > 0] = q[e > 0]*.25+rgb('d8dadf')*.75
def wash(s, rs, k=.3, seed=2, light='ffffff'): # washed out: clouds, and pale edges where the seams were
    g = np.random.default_rng(seed); n = sum(cv2.resize(g.normal(0, 1, (int(H/f)+2, int(W/f)+2)).astype(np.float32), (W*S, H*S), interpolation=cv2.INTER_CUBIC)*a for f, a in ((26, .6), (9, .35), (3, .22)))
    for r in rs:
        x, y, w, h = r; q = s.im[y*S:(y+h)*S, x*S:(x+w)*S]; m = n[y*S:(y+h)*S, x*S:(x+w)*S]; X = np.abs(np.linspace(-1, 1, w*S))[None]; a = np.clip(.5+m*.6, 0, 1)*k+.10*k*X**8; q[:] = q*(1-a[..., None])+(q*1.0+(255-q)*.34)*a[..., None]
panels = lambda T, R, L: [T[k] for k in 'FRBLUD']+[A[k] for A in (R, L) for k in 'FRBLU']
# ---- drawings ---------------------------------------------------------------------------------------------------------------------------
def star(cx, cy, R, n=4, thin=.16, turn=0, k=1.): # a star of thorns: long blades, short ones between them
    P = []
    for i in range(n*2):
        a = turn+i*pi/n-pi/2; r = R*(k if i == n else 1) if i % 2 == 0 else R*.42; P += [(cx+r*math.cos(a), cy+r*math.sin(a))]; b = a+pi/n/2; P += [(cx+R*thin*math.cos(b), cy+R*thin*math.sin(b))]
    return np.array(P)
def leaf(x, y, a, L, w, n=9, bend=0.): # a feather, a petal, a tongue of fire
    t = np.linspace(0, 1, n); hw = w*np.sin(pi*t**.62)**.9*(1-.25*t); cx, cy = L*t, bend*L*t*t; c, s_ = math.cos(a), math.sin(a); tx = np.gradient(cx); ty = np.gradient(cy); l = np.hypot(tx, ty); nx, ny = -ty/l, tx/l; A = np.c_[cx+nx*hw, cy+ny*hw]; B = np.c_[cx-nx*hw, cy-ny*hw][::-1]; P = np.r_[A, B]; return np.c_[x+P[:, 0]*c-P[:, 1]*s_, y+P[:, 0]*s_+P[:, 1]*c]
def wings(m, cx, cy, Wd, Hh, cut=1): # a pair, feathers in three rows; drawn from the tip of the arm inwards, every feather with a dark rim
    for e in (-1, 1):
        arm = lambda t: (cx+e*Wd*(.06+.62*t), cy-Hh*(.10+.62*math.sin(t*pi*.55)))
        for row, (n, L, w, a0, a1, t0) in enumerate(((11, .78, .062, 86, -22, .05), (9, .50, .058, 88, 4, .0), (7, .28, .055, 92, 30, .0))):
            for i in range(n):
                t = t0+(1-t0)*i/(n-1); x, y = arm(t); a = math.radians(a0+(a1-a0)*t); l = Hh*L*(.72+.5*t); P = leaf(x, y, a if e > 0 else pi-a, l*1.25, Wd*w*1.45, bend=.16*e)
                m.line(P, .9*cut, 0, True); m.poly(P); q = leaf(x, y, a if e > 0 else pi-a, l*1.05, .01, bend=.16*e)[:9]; m.line(q, .32*cut, 0)
        q = np.array([arm(t) for t in np.linspace(-.05, 1, 12)]); m.line(q, 1.5*cut); m.disc(*arm(1), 1.3*cut)
def dagger(m, cx, y0, y1, w): # hilt above, point below
    L = y1-y0; g = y0+L*.25; m.poly([(cx-w, g), (cx+w, g), (cx+w*.72, y1-L*.16), (cx, y1), (cx-w*.72, y1-L*.16)]); m.line([(cx, g+1), (cx, y1-L*.14)], .5, 0)
    a = np.linspace(0, 1, 12)
    for e in (-1, 1): m.line(np.c_[cx+e*w*3.4*a, g-1.2*np.sin(a*pi)*w*.5+a*a*w*.9], 1.5); m.disc(cx+e*w*3.5, g+w*.9, w*.55)
    m.poly([(cx-w*.55, y0+L*.06), (cx+w*.55, y0+L*.06), (cx+w*.5, g), (cx-w*.5, g)]); [m.line([(cx-w*.6, y), (cx+w*.6, y+.9)], .45, 0) for y in np.arange(y0+L*.08, g-1, 1.7)]; m.disc(cx, y0+L*.03, w*.95); m.disc(cx, y0+L*.03, w*.36, 0)
def serpent(m, cx, y0, y1, A, w, turns=2.2, part=0): # part 0: behind the blade, 1: before it; returns the head
    t = np.linspace(0, 1, 220); x = cx+A*np.sin(t*turns*2*pi)*(1-.35*t); y = y0+(y1-y0)*t; hw = w*np.interp(t, [0, .08, .5, 1], [.75, 1, .9, .08]); front = np.cos(t*turns*2*pi) > 0
    for i in range(219):
        if front[i] == bool(part): d = np.array([x[i+1]-x[i], y[i+1]-y[i]]); n = np.array([-d[1], d[0]])/np.hypot(*d); P = [np.array([x[i], y[i]])+n*hw[i], np.array([x[i+1], y[i+1]])+n*hw[i+1], np.array([x[i+1], y[i+1]])-n*hw[i+1], np.array([x[i], y[i]])-n*hw[i]]; m.line([P[0]+n*.35, P[1]+n*.35], .5, 0); m.line([P[3]-n*.35, P[2]-n*.35], .5, 0); m.poly(P); (i % 5 == 0) and m.line([np.array([x[i], y[i]])+n*hw[i]*.8, np.array([x[i+3 if i < 216 else i], y[i+3 if i < 216 else i]])-n*hw[i]*.8], .26, 0)
    if part: hx, hy = x[0], y[0]; m.poly([(hx-w*1.1, hy+.5), (hx-w*1.35, hy-w*1.5), (hx-w*.5, hy-w*2.9), (hx+w*.5, hy-w*2.9), (hx+w*1.35, hy-w*1.5), (hx+w*1.1, hy+.5)]); [m.disc(hx+e*w*.6, hy-w*1.5, w*.28, 0) for e in (-1, 1)]; m.line([(hx, hy-w*2.9), (hx, hy-w*4.2)], .5); m.line([(hx-w*.5, hy-w*4.9), (hx, hy-w*4.2), (hx+w*.5, hy-w*4.9)], .45)
def moth(m, cx, cy, R):
    for e in (-1, 1):
        up = np.array([(0, -.10), (.22, -.52), (.62, -.80), (1.0, -.78), (.96, -.40), (.80, -.06), (.50, .10), (.12, .12)]); lo = np.array([(.06, .08), (.45, .12), (.72, .30), (.66, .66), (.44, .88), (.26, .70), (.10, .40)])
        sm = lambda P: np.array([((1-t)*P[i]+t*P[(i+1) % len(P)])*.5+.5*((1-t)*(P[i-1]*.5+P[i]*.5)*1.+t*(P[i]*.5+P[(i+1) % len(P)]*.5)) for i in range(len(P)) for t in (0, .5)])
        for P in (lo, up): Q = P*[e*R, R]+[cx, cy]; m.line(Q, 1., 0, True); m.poly(Q); m.line((Q-Q.mean(0))*.82+Q.mean(0), .45, 0, True)
        for P, q in ((up, .55), (lo, .5)): c = P.mean(0)*[e*R, R]+[cx, cy]; m.disc(*c, R*.17, 0); m.disc(*c, R*.12); m.disc(*c, R*.06, 0)
        for j in range(5): P = np.array([(.10+.04*j, -.10+.02*j), (.50+.09*j, -.68+.13*j)])*[e*R, R]+[cx, cy]; m.line(P, .35, 0)
        m.line(np.array([(.03, -.34), (.16, -.60), (.34, -.74)])*[e*R, R]+[cx, cy], .6)
    m.poly(leaf(cx, cy-R*.36, pi/2, R*1.05, R*.13)); [m.line([(cx-R*.12, cy+R*(.05+.1*j)), (cx+R*.12, cy+R*(.05+.1*j))], .4, 0) for j in range(5)]
def wire(m, P, t=.75): # barbed wire along a line
    P = np.asarray(P, float); l = np.r_[0, np.cumsum(np.hypot(*np.diff(P, axis=0).T))]; n = int(l[-1]*3); u = np.linspace(0, l[-1], n); q = np.c_[np.interp(u, l, P[:, 0]), np.interp(u, l, P[:, 1])]; d = np.gradient(q, axis=0); d /= np.hypot(*d.T)[:, None]+1e-9; nn = np.c_[-d[:, 1], d[:, 0]]
    for f in (0, pi): m.line(q+nn*(np.sin(u*1.5+f)*.55)[:, None], t)
    for v in np.arange(3, l[-1]-2, 7.5): i = int(v/l[-1]*(n-1)); c = q[i]; [m.line([c-(nn[i]*math.cos(a)+d[i]*math.sin(a))*2.6, c+(nn[i]*math.cos(a)+d[i]*math.sin(a))*2.6], t*.8) for a in (.5, -.5)]; m.line([c-d[i]*1.1, c+d[i]*1.1], 2.1)
def flames(m, w, y1, hh, seed=1, n=None, phase=0.): # tongues of fire that rise from a hem
    g = np.random.default_rng(seed); n = n or max(3, int(w/11)); m.poly([(0, y1), (w, y1), (w, y1-hh*.16), (0, y1-hh*.16)])
    for i in range(n+1):
        x = (i+phase)*w/n; h = hh*g.uniform(.55, 1.); b = w/n*.62; e = 1 if g.random() < .5 else -1; t = np.linspace(0, 1, 14); cx = x+e*b*.9*np.sin(t*pi*1.25)*t; hw = b*(1-t)**.85; P = np.r_[np.c_[cx-hw, y1-hh*.1-h*t], np.c_[cx+hw, y1-hh*.1-h*t][::-1]]; m.poly(P)
        if g.random() < .6: m.poly(leaf(x+e*b*.7, y1-h*1.02, -pi/2-e*.3, h*.24, b*.16))
def rose(s, r, cx, cy, R, col): # petals round a heart
    g = np.random.default_rng(6)
    for i, (q, n) in enumerate(((1., 7), (.78, 6), (.56, 5), (.36, 4), (.18, 3))):
        for j in range(n):
            a = j*2*pi/n+i*.5; t = np.linspace(0, 2*pi, 22); P = np.c_[cx+R*q*.52*math.cos(a)+R*q*.50*np.cos(t)*1.0, cy+R*q*.52*math.sin(a)+R*q*.46*np.sin(t)]; s.poly(r, P, rgb(col)*.28); s.poly(r, (P-P.mean(0))*.90+P.mean(0)+[0, -.25], rgb(col)*(.72+.12*i+.06*g.uniform(-1, 1)))
    s.ringo(r, cx, cy, R*.07, .8, '200408')
# ---- cuts -----------------------------------------------------------------------------------------------------------------------------------
def neck(s, T, col, inner='121216', R_=17): a = np.linspace(0, pi, 15); F, B = T['F'], T['B']; rim = rgb(col)*.84; s.poly(F, np.stack([64-R_*np.cos(a), R_*.56*np.sin(a)], 1), rim); s.seam(F, np.stack([64-R_*np.cos(a), R_*.56*np.sin(a)], 1)); s.poly(F, np.stack([64-(R_-3.5)*np.cos(a), (R_*.56-3)*np.sin(a)], 1), inner); s.poly(B, np.stack([64-R_*np.cos(a), 3.6*np.sin(a)], 1), rim); s.poly(T['U'], [(42, 64), (86, 64), (84, 24), (44, 24)], inner)
def short(s, A, y=54): # a short sleeve: the arm below it is bare
    for k in 'FRBL': x, yy, w, h = A[k]; s.seam(A[k], [(0, y-4), (64, y-4)]); s.a[(yy+y)*S:(yy+h)*S, x*S:(x+w)*S] = 0
    x, yy, w, h = A['D']; s.a[yy*S:(yy+h)*S, x*S:(x+w)*S] = 0
def down(s, A, t, col, size=17, style='ink', y=54, fam=BLK): m = Mark(out_(A)); m.text(t, 32, y, size, fam, -90 if A is RL else 90); put(s, m, col, style)
def top(n, col, sleeve, cuff, rib_, paint, kind='top', k=1.): s = shirt(n, col, sleeve, cuff, rib_, paint); return drape(apart(s, .62), kind, k, n)
def legs(n, col, paint, shoe, k=1.): s = trousers(n, col, paint, shoe); return drape(s, 'legs', k, n)
SI = 'dfe3ea'; GO = 'e3b860'; IN = '15151a'
def seraph(s, T, R, L): # washed black: wings and a dagger in silver over the whole back
    wash(s, panels(T, R, L), .34, 4); hood(s, T, '26272d', '0a0a0c', 'd9dce2'); F, B = T['F'], T['B']; m = Mark(F); m.text('Graven', 64, 52, 27); put(s, m, SI, 'silver'); m = Mark(F); m.text('NEW YORK', 64, 69, 6, 'Cinzel:Bold', 0, .2); put(s, m, SI)
    m = Mark(B); wings(m, 64, 78, 84, 44); dagger(m, 64, 48, 113, 3.6); put(s, m, SI, 'silver'); m = Mark(B); m.arc('Graven', 64, 33, 34, 6, 25, BLK, 10); put(s, m, SI, 'silver')
    for A in (R, L): down(s, A, 'Graven', SI, 26, 'silver', 52)
def thorn(s, T, R, L): # crimson, a zip, wire over the chest, a star on the back
    wash(s, panels(T, R, L), .22, 7); hood(s, T, '7a1420', '12060a', '15151a'); F, B = T['F'], T['B']; s.zip(F, 64, 20, 64, 117, teeth=SI); m = Mark(F); m.text('Gra', 38, 47, 21); m.text('ven', 91, 47, 21); put(s, m, IN, 'rubber')
    m = Mark(B); m.poly(star(64, 72, 38, 4, .15, 0, 1.25)); put(s, m, SI, 'silver'); m = Mark(B); q = np.linspace(0, 2*pi, 60); wire(m, np.c_[64+24*np.cos(q), 72+24*np.sin(q)]); put(s, m, IN, 'rubber'); m = Mark(B); m.arc('Graven', 64, 32, 30, 5, 18, BLK, 9); put(s, m, IN, 'rubber')
    for A in (R, L): m = Mark(out_(A)); [m.poly(star(32, y, z, 4, .15, 0, 1.25)) for y, z in ((18, 11), (42, 9), (63, 7.5), (81, 6))]; put(s, m, IN, 'rubber')
def snake(s, T, R, L): # cream longsleeve, black print
    neck(s, T, 'e6dcc6'); F, B = T['F'], T['B']; m = Mark(F); serpent(m, 64, 36, 106, 13, 2.7, 2.1, 0); dagger(m, 64, 20, 108, 3.3); serpent(m, 64, 36, 106, 13, 2.7, 2.1, 1); put(s, m, IN); m = Mark(F); m.text('Gra', 32, 58, 24); m.text('ven', 97, 58, 24); put(s, m, IN)
    m = Mark(B); m.arc('Graven', 64, 34, 40, 8, 25, BLK, 13); m.poly(star(64, 76, 30, 4, .13, 0, 1.25)); m.text('GRAND STREET  NEW YORK', 64, 112, 4.6, 'Cinzel:Bold', 0, .12); put(s, m, IN); m = Mark(B); wire(m, [(6, 76), (38, 76)]); wire(m, [(90, 76), (122, 76)]); put(s, m, IN)
    for A in (R, L): down(s, A, 'Graven', IN, 24, 'ink', 50)
def leather(s, T, R, L): # the biker jacket: heavy silver, wings on the back
    rider_(s, T, R, L); B = T['B']; m = Mark(B); wings(m, 64, 80, 78, 38); m.poly(star(64, 76, 24, 4, .17, 0, 1.25)); put(s, m, SI, 'silver'); m = Mark(B); m.arc('Graven', 64, 33, 36, 6, 25, BLK, 11); put(s, m, SI, 'silver')
def rider_(s, T, R, L):
    F, B = T['F'], T['B']; lt = '30313a'; s.poly(F, [(30, 0), (98, 0), (100, 12), (84, 44), (66, 30), (62, 30), (42, 44), (26, 12)], lt); s.poly(F, [(48, 0), (80, 0), (64, 30)], '0a0a0c'); s.seam(F, [(26, 12), (42, 44), (62, 30)]); s.seam(F, [(100, 12), (84, 44), (66, 30)]); s.line(F, [(27, 12), (42, 42)], 'ffffff', .5, None, .25); s.line(F, [(99, 12), (85, 42)], 'ffffff', .5, None, .25)
    s.zip(F, 82, 44, 66, 117, teeth=SI); s.zip(F, 18, 60, 36, 72, teeth=SI); s.zip(F, 14, 88, 34, 100, teeth=SI); s.zip(F, 112, 88, 96, 100, teeth=SI)
    for r in (F, B, T['R'], T['L']): w = r[2]; s.poly(r, [(0, 106), (w, 106), (w, 115), (0, 115)], '24252b'); s.seam(r, [(0, 106), (w, 106)])
    m = Mark(F); m.poly([(57, 103), (73, 103), (73, 118), (57, 118)]); m.poly([(61, 107), (69, 107), (69, 114), (61, 114)], 0); [m.disc(v, 7+abs(x-22)*.06, 1.25) for x in range(6, 40, 5) for v in (x-2, 130-x)]; [m.disc(v, 12.5+abs(x-22)*.06, 1.1) for x in range(8, 38, 5) for v in (x-2, 130-x)]; m.poly(star(26, 46, 11, 4, .17, 0, 1.2)); put(s, m, SI, 'silver')
    for A in (R, L):
        m = Mark(A['U']); [m.disc(x, y, 1.5) for x in range(7, 62, 7) for y in range(7, 62, 7)]; put(s, m, SI, 'silver'); m = Mark(out_(A)); m.poly(star(32, 30, 14, 4, .17, 0, 1.25)); put(s, m, SI, 'silver'); s.zip(A['F'], 46, 76, 46, 99, teeth=SI)
        for y in (60, 65, 70): s.seam(out_(A), [(4, y), (60, y)])
def mothtee(s, T, R, L): wash(s, panels(T, R, L), .55, 11); neck(s, T, '2c2d33'); [short(s, A) for A in (R, L)]; m = Mark(T['F']); moth(m, 64, 62, 37); put(s, m, 'd9d4c6'); m = Mark(T['F']); m.arc('Graven', 64, 29, 22, 3, 16, BLK, 7); put(s, m, 'd9d4c6'); m = Mark(T['B']); m.text('Graven', 64, 26, 20); put(s, m, 'd9d4c6')
def reliquary(s, T, R, L): # white tee, one large silver cross
    neck(s, T, 'eceae4'); [short(s, A) for A in (R, L)]; P = lcross(1.35)*31+[64, 60]; m = Mark(T['F']); m.poly(P); m.poly(star(64, 58, 8, 4, .2), 0); put(s, m, 'c3c8d0', 'silver'); m = Mark(T['F']); m.text('Graven', 64, 111, 12); put(s, m, IN); m = Mark(T['B']); m.arc('Graven', 64, 40, 36, 7, 27, BLK, 12); put(s, m, IN); m = Mark(T['B']); m.text('CAST IN NEW YORK', 64, 58, 5.4, 'Cinzel:Bold', 0, .16); put(s, m, IN)
    for A in (R, L): m = Mark(out_(A)); m.poly(lcross(1.3)*9+[32, 24]); put(s, m, 'c3c8d0', 'silver')
def ember(s, T, R, L): # crewneck: fire from the hem and from the cuffs
    wash(s, panels(T, R, L), .30, 13); neck(s, T, '2a2b30'); ys = 117
    for c, hh, sd in (('b81e1e', 58, 0), ('f0641e', 42, 1), ('ffc23c', 25, 2)):
        for i, k in enumerate('RFLB'): m = Mark(T[k]); flames(m, T[k][2], ys, hh, 3+i+sd*7); put(s, m, c, 'rubber' if sd == 0 else 'ink')
        for A in (R, L):
            for i, k in enumerate('LBRF'): m = Mark(A[k]); flames(m, 64, 99, hh*.72, 20+i+sd*5, 4); put(s, m, c, 'rubber' if sd == 0 else 'ink')
    for k in 'FRBL': s.rib(T[k], 117, 128, '17181c'); [s.rib(A[k], 99, 110, '17181c') for A in (R, L)]
    m = Mark(T['F']); m.text('Graven', 64, 42, 27); put(s, m, SI, 'silver'); m = Mark(T['B']); m.arc('Graven', 64, 42, 38, 8, 28, BLK, 12); put(s, m, SI, 'silver')
def collegiate(s, T, R, L): # black wool, sleeves of cream leather, letters of chenille
    F, B = T['F'], T['B']; cr = 'e8dcc4'; rd = '9c1a28'
    for r in (F, B, T['R'], T['L']): w = r[2]; [s.line(r, [(0, y), (w, y)], cr, 1.7) for y in (120, 124.6)]
    s.poly(F, [(40, 0), (88, 0), (86, 7), (64, 15), (42, 7)], cr); s.poly(F, [(46, 0), (82, 0), (64, 11)], '0c0c0e'); s.line(F, [(64, 13), (64, 117)], '000000', 1.4, None, .5); m = Mark(F); [m.disc(67.5, 24+i*17, 1.9) for i in range(6)]; put(s, m, SI, 'silver'); s.zip(F, 16, 90, 30, 106, tape='17181d'); s.zip(F, 112, 90, 98, 106, tape='17181d')
    m = Mark(F); m.text('G', 97, 45, 40); put(s, m, cr, 'chenille'); m = Mark(F); m.poly(star(32, 44, 14, 4, .17, 0, 1.2)); put(s, m, rd, 'chenille')
    m = Mark(B); m.arc('Graven', 64, 42, 40, 9, 31, BLK, 13); put(s, m, cr, 'chenille'); m = Mark(B); moth(m, 64, 78, 24); put(s, m, rd, 'chenille'); m = Mark(B); m.text('NEW YORK', 64, 108, 7.5, 'Jost:Bold', 0, .14); put(s, m, cr, 'thread')
    for A in (R, L):
        for k in 'FRBL': [s.line(A[k], [(0, y), (64, y)], cr, 1.5) for y in (102, 106.4)]
        s.fill(A['U'], '1d1e24'); m = Mark(out_(A)); m.disc(32, 42, 15); put(s, m, '1d1e24', 'leather'); m = Mark(out_(A)); (m.text('87', 32, 42, 17, 'Jost:Bold') if A is R else m.poly(lcross(1.2)*10+[32, 42])); put(s, m, rd if A is R else SI, 'chenille')
def trucker(s, T, R, L): # washed denim, patches of leather, a great star behind
    F, B = T['F'], T['B']; o = 'c98f46'; rs = panels(T, R, L); wash(s, rs, .62, 17); a = np.linspace(0, 1, 9); neck_ = [(40, 0), (88, 0), (80, 16), (64, 9), (48, 16)]; s.poly(F, [(46, 0), (82, 0), (64, 30)], '101116'); s.poly(F, [(36, 0), (50, 0), (62, 27), (46, 22)], '6f8cb4'); s.poly(F, [(92, 0), (78, 0), (66, 27), (82, 22)], '6f8cb4'); s.seam(F, [(36, 0), (46, 22), (62, 27)], stitch=o); s.seam(F, [(92, 0), (82, 22), (66, 27)], stitch=o)
    s.seam(F, [(0, 40), (128, 40)], stitch=o); s.seam(F, [(61, 27), (61, 117)], stitch=o); s.seam(F, [(69, 27), (69, 117)], stitch=o); [s.seam(F, [(x, 42), (x+d, 117)], stitch=o) for x, d in ((22, 12), (44, 4), (84, -4), (106, -12))]; s.seam(B, [(0, 36), (128, 36)], stitch=o); [s.seam(B, [(x, 36), (x+d, 117)], stitch=o) for x, d in ((22, 12), (106, -12))]
    for x in (18, 84): pocket(s, F, x, 42, 26, 24, '5f7ca6'); s.line(F, [(x+1, 52), (x+25, 52)], o, .45, 1.1)
    m = Mark(F); [m.disc(65, 34+i*15, 1.6) for i in range(6)]; [m.disc(x+13, 49, 1.4) for x in (18, 84)]; put(s, m, 'c9a15c', 'gold')
    for (r, x, y, z) in ((F, 32, 88, 13), (F, 98, 92, 12), (F, 97, 24, 9)): m = Mark(r); m.poly(lcross(1.25)*z+[x, y]); put(s, m, '17171b', 'leather')
    m = Mark(B); m.poly(star(64, 78, 36, 4, .19, 0, 1.15)); put(s, m, '17171b', 'leather'); m = Mark(B); m.poly(lcross(1.25)*9+[64, 76]); put(s, m, SI, 'silver'); m = Mark(B); m.arc('Graven', 64, 28, 36, 6, 22, BLK, 10); put(s, m, '17171b', 'leather')
    for A in (R, L): m = Mark(out_(A)); [m.poly(lcross(1.25)*z+[32+d, y]) for d, y, z in ((0, 26, 13), (-7, 54, 9), (8, 76, 10))]; put(s, m, '17171b', 'leather'); [s.seam(A[k], [(0, 97), (64, 97)], stitch=o) for k in 'FRBL']
def eclipse(s, T, R, L): # a puffer with the gloss of wet stone
    for r in [T[k] for k in 'FRBL']+[A[k] for A in (R, L) for k in 'FRBL']:
        x, y, w, h = r; lim = 117 if r in [T[k] for k in 'FRBL'] else 99; q = s.im[y*S:(y+lim)*S, x*S:(x+w)*S]; v = (np.arange(lim*S)/S % 19.5)/19.5; X = np.linspace(0, 1, w*S)[None]; n = cv2.resize(np.random.default_rng(x+y).normal(0, 1, (9, 12)).astype(np.float32), (w*S, lim*S), interpolation=cv2.INTER_CUBIC)
        t = np.clip(v[:, None]+.035*n, 0, 1); b = .55+.95*np.sin(pi*t)**.6*(1-.5*t)+1.5*np.exp(-((t-.24+.03*n)/.055)**2)*(.6+.4*np.sin(X*9+n)); b *= np.where((t < .03) | (t > .97), .45, 1); q *= b[..., None]
    F, B = T['F'], T['B']; s.poly(F, [(36, 0), (92, 0), (92, 12), (36, 12)], '1a1b20'); s.poly(F, [(52, 0), (76, 0), (76, 9), (52, 9)], '0a0a0c'); s.zip(F, 64, 4, 64, 117, teeth=SI); m = Mark(F); m.text('Graven', 96, 31, 13); put(s, m, SI, 'silver'); m = Mark(B); q = np.linspace(0, 2*pi, 90); m.line(np.c_[64+33*np.cos(q), 64+33*np.sin(q)], 2.2); m.poly(star(64, 64, 45, 4, .12, 0, 1.1)); put(s, m, SI, 'silver'); m = Mark(out_(L)); m.poly(star(32, 30, 12, 4, .17, 0, 1.2)); put(s, m, SI, 'silver')
def crossjeans(ink, stitch, k, light, patch='17171b'): # denim with crosses and stars of leather
    def f(s, T, R, L):
        wash(s, panels(T, R, L)[:6]+[A[q] for A in (R, L) for q in 'FRBL'], k, 23); T2 = T; s.seam(T['F'], [(64, 88), (64, 128)], stitch=stitch); s.line(T['F'], [(70, 88), (70, 116), (64, 124)], stitch, .5, 1.1); a = np.linspace(0, pi/2, 9)
        for u, d in ((8, 1), (120, -1)): s.seam(T['F'], np.stack([u+d*26*np.sin(a), 90+20*(1-np.cos(a))], 1)[::-1], stitch=stitch)
        for x in (16, 80): r = T['B']; P = [(x, 96), (x+32, 96), (x+32, 120), (x+16, 127), (x, 120), (x, 96)]; s.seam(r, P, stitch=stitch); m = Mark(r); m.poly(lcross(1.2)*10+[x+16, 108]); put(s, m, patch, 'leather')
        for A in (R, L):
            sd = 1 if A is R else -1; s.seam(out_(A), [(32, 0), (32, 128)], stitch=stitch); r = A['F']; q = np.zeros((r[3]*S, r[2]*S), np.float32); cv2.ellipse(q, (32*S, 58*S), (16*S, 42*S), 0, 0, 360, 1., -1); q = cv2.GaussianBlur(q, (0, 0), 7*S)[..., None]*.38; p = s.im[r[1]*S:(r[1]+r[3])*S, r[0]*S:(r[0]+r[2])*S]; p[:] = p*(1-q)+rgb(light)*q
            for rr, l in ((A['F'], ((32+sd*8, 22, 12), (32-sd*10, 48, 9), (32+sd*6, 76, 13))), (out_(A), ((32-sd*4, 34, 13), (32+sd*7, 62, 9), (32-sd*6, 88, 11))), (A['B'], ((32, 28, 12), (32+sd*6, 72, 10)))): m = Mark(rr); [m.poly(lcross(1.25)*z+[x, y]) for x, y, z in l]; put(s, m, patch, 'leather')
            for q_ in 'FRBL': s.seam(A[q_], [(0, 104), (64, 104)], stitch=stitch)
    return f
def nightcargo2(s, T, R, L):
    s.seam(T['F'], [(64, 88), (64, 128)], stitch='5a5c64'); s.zip(T['F'], 12, 92, 26, 110, teeth=SI); s.zip(T['F'], 116, 92, 102, 110, teeth=SI); m = Mark(T['F']); m.poly([(56, 77), (72, 77), (72, 89), (56, 89)]); m.poly(star(64, 83, 5, 4, .2), 0); put(s, m, SI, 'silver')
    for A in (R, L): r = out_(A); pocket(s, r, 11, 34, 42, 42, '26272d'); m = Mark(r); m.poly(star(32, 59, 13, 4, .17, 0, 1.15)); put(s, m, SI, 'silver'); s.zip(r, 15, 31, 49, 31, teeth=SI); s.zip(A['F'], 12, 62, 52, 56, teeth=SI); [s.seam(A['F'], [(6, y), (32, y+4), (58, y)], stitch='5a5c64') for y in (50, 84)]; m = Mark(A['B']); m.text('Graven', 32, 36, 15, BLK, 90); put(s, m, SI)
def emberjeans(s, T, R, L):
    f = crossjeans('c9ccd2', '6b6d75', .30, '4a4d56'); s.seam(T['F'], [(64, 88), (64, 128)], stitch='6b6d75'); wash(s, [A[q] for A in (R, L) for q in 'FRBL'], .32, 31)
    for c, hh, sd in (('b81e1e', 62, 0), ('f0641e', 44, 1), ('ffc23c', 26, 2)):
        for A in (R, L):
            for i, k in enumerate('LBRF'): m = Mark(A[k]); flames(m, 64, 109, hh, 40+i+sd*5, 4); put(s, m, c, 'rubber' if sd == 0 else 'ink')
def joggers(s, T, R, L):
    wash(s, panels(T, R, L)[:6]+[A[q] for A in (R, L) for q in 'FRBL'], .40, 37); s.seam(T['F'], [(64, 88), (64, 128)]); [s.line(T['F'], [(x, 88), (x+d, 106)], 'd9dce2', 1.1) for x, d in ((59, -3), (69, 4))]
    for A in (R, L): down(s, A, 'Graven', SI, 30, 'silver', 52); [s.rib(A[k], 99, 109, '1a1b1f') for k in 'FRBL']
    m = Mark(L['F']); m.poly(star(40, 16, 9, 4, .17, 0, 1.2)); put(s, m, SI, 'silver')
def bareleg(s, y=62): # shorts: below them the legs are bare down to the socks
    for A in (RL, LL):
        for k in 'FRBL': x, yy, w, h = A[k]; s.a[(yy+y)*S:(yy+99)*S, x*S:(x+w)*S] = 0; s.im[(yy+98)*S:(yy+109)*S, x*S:(x+w)*S] = rgb('e9e6de'); s.rib(A[k], 99, 109, 'e9e6de', .5)
def mesh(ink, band, word, fam=BLK, style='silver'):
    def f(s, T, R, L):
        s.seam(T['F'], [(64, 88), (64, 128)]); [s.line(T['F'], [(x, 88), (x+d, 104)], 'e9e6de', 1.1) for x, d in ((59, -3), (69, 4))]
        for A in (R, L):
            for k in 'FRBL':
                r = A[k]; x, y, w, h = r; q = s.im[y*S:(y+62)*S, x*S:(x+w)*S]; Y, X = np.mgrid[0:62*S, 0:w*S]; q *= (1-.30*((X//3 % 3 == 0) & (Y//3 % 3 == 0)))[..., None]; s.poly(r, [(0, 54), (64, 54), (64, 62), (0, 62)], band); s.line(r, [(0, 54), (64, 54)], ink, .8)
            r = out_(A); s.poly(r, [(23, 0), (41, 0), (41, 62), (23, 62)], band); m = Mark(r); m.text(word, 32, 30, 15 if fam == BLK else 11, fam, -90 if A is RL else 90); put(s, m, ink, style)
        bareleg(s)
    return f
# ---- PALISADE: more of the street --------------------------------------------------------------------------------------------------------------
def jersey(s, T, R, L):
    F, B = T['F'], T['B']; cr, og = 'f2ece0', 'f0793a'
    for r in (F, B, T['R'], T['L']): x, y, w, h = r; q = s.im[y*S:(y+h)*S, x*S:(x+w)*S]; Y, X = np.mgrid[0:h*S, 0:w*S]; q *= (1-.16*((X//3 % 3 == 0) & (Y//3 % 3 == 0)))[..., None]; s.poly(r, [(0, 100), (w, 100), (w, 110), (0, 110)], og); [s.line(r, [(0, y_), (w, y_)], cr, 1.5) for y_ in (99, 111)]
    s.poly(F, [(42, 0), (86, 0), (64, 24)], og); s.poly(F, [(47, 0), (81, 0), (64, 18)], '101218')
    for r, y, z in ((F, 68, 50), (B, 70, 62)): [(lambda m, c, d: (m.text('87', 64+d, y+d, z, 'Oswald:Bold', 0, .02), put(s, m, c, 'rubber')))(Mark(r), c, d) for c, d in ((og, 1.8), (cr, 0))]
    m = Mark(F); m.text('PALISADE', 64, 34, 10, 'Jost:Bold', 0, .1); put(s, m, cr); m = Mark(B); m.arc('PALISADE', 64, 26, 40, 4, 14, 'Jost:Bold', 7); put(s, m, cr)
    for A in (R, L): short(s, A, 58); [s.poly(A[k], [(0, 40), (64, 40), (64, 50), (0, 50)], og) for k in 'FRBL']; [s.line(A[k], [(0, y), (64, y)], cr, 1.5) for k in 'FRBL' for y in (39, 51)]; s.fill(A['U'], '1f3f8c'); m = Mark(A['U']); m.text('87', 32, 32, 26, 'Oswald:Bold'); put(s, m, cr)
def district(s, T, R, L): # black hoodie, the city in neon
    hood(s, T, '16151c', '08080a', '39e0e6'); B, F = T['B'], T['F']; g = np.random.default_rng(12); pk, cy = 'ff3d9a', '39e0e6'; m = Mark(F); m.text('PALISADE', 64, 52, 16, 'Jost:Bold', 0, .04); glow(s, m, pk)
    for c, sd, y0 in ((cy, 3, 0), (pk, 5, 6)):
        m = Mark(B); x = 14; P = [(14, 104)]
        while x < 112: w = g.integers(6, 12); h = 104-(18+44*math.exp(-((x-64)/26)**2)*g.uniform(.25, 1.25))-y0; P += [(x, h), (min(114, x+w), h)]; x += w
        m.line(P+[(114, 104)], .9); glow(s, m, c)
    m = Mark(B); m.arc('PALISADE', 64, 32, 42, 7, 16, 'Jost:Bold', 11); glow(s, m, cy); m = Mark(B); m.text('AFTER DARK', 64, 113, 6, 'Jost:Bold', 0, .2); glow(s, m, pk)
    for A, c in ((R, pk), (L, cy)): m = Mark(out_(A)); m.text('NEW YORK', 32, 52, 13, 'Jost:Bold', -90 if A is RL else 90, .1); glow(s, m, c)
def glow(s, mk, col): x, y, w, h = mk.r; q = s.im[y*S:(y+h)*S, x*S:(x+w)*S]; a = mk.m.astype(np.float32)/255; [q.__iadd__(rgb(col)*cv2.GaussianBlur(a, (0, 0), f*S)[..., None]*k) for f, k in ((3.2, .8), (1.1, .5))]; q[:] = np.clip(q*(1-a[..., None])+(rgb(col)*.45+255*.55)*a[..., None], 0, 255)
def velour(s, T, R, L): # a tracksuit of velour
    F, B = T['F'], T['B']; cr = 'f4e3d0'; nap(s, panels(T, R, L)); s.poly(F, [(36, 0), (92, 0), (88, 14), (40, 14)], '5c1230'); s.poly(F, [(50, 0), (78, 0), (64, 15)], '120a0e'); s.zip(F, 64, 8, 64, 117, teeth=GO, tape='4a0e26'); s.zip(F, 16, 90, 32, 104, teeth=GO, tape='4a0e26'); s.zip(F, 112, 90, 96, 104, teeth=GO, tape='4a0e26'); m = Mark(F); m.text('P', 96, 40, 24, 'Gelasio:bold'); put(s, m, GO, 'gold'); m = Mark(B); m.arc('PALISADE', 64, 56, 42, 8, 19, 'Gelasio:bold', 12); put(s, m, GO, 'gold')
    for A in (R, L): r = out_(A); [s.poly(r, [(x, 0), (x+4.5, 0), (x+4.5, 99), (x, 99)], cr) for x in (22, 29.7, 37.5)]
def nap(s, rs): n = cv2.resize(_n[:280, :290], (W*S, H*S), interpolation=cv2.INTER_CUBIC); [s.im.__setitem__((slice(r[1]*S, (r[1]+r[3])*S), slice(r[0]*S, (r[0]+r[2])*S)), s.im[r[1]*S:(r[1]+r[3])*S, r[0]*S:(r[0]+r[2])*S]*(1+.10*n[r[1]*S:(r[1]+r[3])*S, r[0]*S:(r[0]+r[2])*S]+.16*(np.abs(np.linspace(-1, 1, r[2]*S))**4)[None])[..., None]) for r in rs]
def velourp(s, T, R, L): nap(s, panels(T, R, L)[:6]+[A[q] for A in (R, L) for q in 'FRBL']); s.seam(T['F'], [(64, 88), (64, 128)]); s.zip(T['F'], 14, 92, 24, 112, teeth=GO, tape='4a0e26'); s.zip(T['F'], 114, 92, 104, 112, teeth=GO, tape='4a0e26'); [s.poly(out_(A), [(x, 0), (x+4.5, 0), (x+4.5, 99), (x, 99)], 'f4e3d0') for A in (R, L) for x in (22, 29.7, 37.5)]; [s.rib(A[k], 100, 109, '5c1230') for A in (R, L) for k in 'FRBL']
def knitcity(s, T, R, L): # a heavy sweater with the bridge knitted into it
    neck(s, T, '1f3a5c', R_=18); cr = 'efe6d2'; rd = 'd0472f'; cell = 2.4
    def stitchmap(r, M, c): # M(x, y) -> bool at the grid of stitches
        m = Mark(r)
        for j in range(int(r[3]/cell)):
            for i in range(int(r[2]/cell)+1):
                x, y = (i+.5)*cell, (j+.5)*cell
                if M(x, y): m.poly([(x-cell*.48, y-cell*.5), (x, y+cell*.15), (x+cell*.48, y-cell*.5), (x+cell*.48, y+cell*.25), (x, y+cell*.85), (x-cell*.48, y+cell*.25)])
        put(s, m, c, 'thread')
    for k in 'FRBL':
        r = T[k]; w = r[2]; stitchmap(r, lambda x, y: (int(x/cell)+int(y/cell)) % 4 == 0 and (18 < y < 30 or 100 < y < 112), cr); stitchmap(r, lambda x, y: 33 < y < 36 or 95 < y < 98, rd)
        if w > 100: stitchmap(r, lambda x, y: (abs(x-30) < 2.6 or abs(x-98) < 2.6) and 44 < y < 90 or abs(y-80) < 1.6 or (30 < x < 98 and abs(y-(74-26*((x-64)/34)**2)) < 1.4) or (30 < x < 98 and int(x/cell) % 3 == 0 and 74-26*((x-64)/34)**2 < y < 80) or (y > 84 and y < 90 and int(x/cell+y/cell) % 3 == 0), cr)
    for A in (R, L):
        for k in 'FRBL': stitchmap(A[k], lambda x, y: (int(x/cell)+int(y/cell)) % 4 == 0 and (16 < y < 28 or 70 < y < 82), cr); stitchmap(A[k], lambda x, y: 31 < y < 34 or 64 < y < 67, rd)
    for r in panels(T, R, L): x, y, w, h = r; q = s.im[y*S:(y+h)*S, x*S:(x+w)*S]; Y, X = np.mgrid[0:h*S, 0:w*S]/S; q *= (1+.13*np.sin(X/cell*2*pi)*1.-.10*np.abs(np.sin((Y+np.abs((X % cell)-cell/2))/cell*pi)))[..., None]
GR = {'relic_knit': lambda: top(12, '2b2c32', '2b2c32', '191a1e', '191a1e', seraph), 'relic_scarlet': lambda: top(15, '8a1824', '8a1824', '1a0d10', '1a0d10', thorn), 'relic_ivory': lambda: top(14, 'e9e0cc', 'e9e0cc', 'dcd1b9', 'dcd1b9', snake), 'relic_jacket': lambda: top(13, '24252b', '24252b', '1a1b20', '24252b', leather, 'top', 1.25),
    'gr_moth': lambda: top(21, '2f3036', '2f3036', '2f3036', '2a2b31', mothtee, 'tee'), 'gr_reliquary': lambda: top(22, 'eeece6', 'eeece6', 'eeece6', 'e4e2dc', reliquary, 'tee'), 'gr_ember': lambda: top(23, '2a2b31', '2a2b31', '17181c', '17181c', ember), 'gr_varsity': lambda: top(24, '1d1e24', 'e3d6bd', '1d1e24', '1d1e24', collegiate, 'top', .9),
    'gr_denim': lambda: top(25, '5b79a6', '5b79a6', '4f6c98', '4f6c98', trucker, 'top', .9), 'gr_puffer': lambda: top(26, '24252c', '24252c', '15161a', '15161a', eclipse, 'coat', .5),
    'relic_jeans': lambda: legs(16, '2b2d33', crossjeans('c9ccd2', '7d8089', .34, '565a64', 'e2ddd0'), ('1b1c20', 'c9ccd2', 'e6e4dc')), 'relic_wash': lambda: legs(18, '6f8db8', crossjeans('e8e6de', 'c98f46', .60, 'b9cbe2'), ('1b1c20', 'c9ccd2', 'e6e4dc')), 'relic_trouser': lambda: legs(17, '202127', nightcargo2, ('17181c', '17181c', '0f1013')),
    'gr_emberjeans': lambda: legs(27, '26272d', emberjeans, ('17181c', 'f0641e', '0f1013')), 'gr_joggers': lambda: legs(28, '2f3036', joggers, ('e9e6de', 'c9ccd2', 'f4f2ec')), 'gr_shorts': lambda: legs(29, '1d1e24', mesh(SI, '101115', 'Graven'), ('e9e6de', '1b1c20', 'f4f2ec'))}
PL = {'look_1_8': lambda: top(31, '1f3f8c', '1f3f8c', '1f3f8c', '1a3678', jersey, 'tee', .8), 'look_1_9': lambda: top(32, '1b1a22', '1b1a22', '121118', '121118', district), 'look_1_10': lambda: top(33, '64163a', '64163a', '5c1230', '5c1230', velour), 'look_1_11': lambda: top(34, '24446c', '24446c', '1f3a5c', '1f3a5c', knitcity, 'top', .7),
    'look_2_5': lambda: legs(35, '64163a', velourp, ('f4f2ec', 'e3b860', 'f4f2ec')), 'look_2_6': lambda: legs(36, '1f3f8c', mesh('f2ece0', 'f0793a', 'PALISADE', 'Jost:Bold', 'ink'), ('f2ece0', 'f0793a', 'f2ece0'))}
import suits as SU
def tailored(f, k): s = f(); return drape(apart(s, .95), 'coat', k, 7)
CR = {**{'crowe_'+n: (lambda f=f: tailored(f, .85)) for n, f in SU.J.items()}, **{'crowe_'+n+'_p': (lambda f=f: drape(f(), 'legs', .6, 9)) for n, f in SU.P.items()}}
OLD = {n: (lambda f=f, n=n: drape(apart(f(), .5) if n.startswith('look_1') else f(), ('tee' if n == 'look_1_6' else 'coat' if n == 'look_1_7' else 'top') if n.startswith('look_1') else 'legs', .7, 5)) for n, f in K.PAL.items()}
ALL = {**GR, **PL, **OLD, **CR}; LOW = lambda n: n in ('relic_jeans', 'relic_wash', 'relic_trouser', 'gr_emberjeans', 'gr_joggers', 'gr_shorts') or n.startswith('look_2') or n.endswith('_p')
# ---- a figure in the thing: boxes of the classic body with the panels on them ------------------------------------------------------------------
def figure(shirt_=None, pants_=None, yaw=-.5, size=(300, 470), skin='c99a7c'):
    Wd, Hd = size; im = np.ones((Hd*2, Wd*2, 3), np.float32)*[206, 204, 200]; cy, sy = math.cos(yaw), math.sin(yaw); tl = .10; ct, st = math.cos(tl), math.sin(tl); F_ = 2.6; D = 13.5
    def pr(p): x, y, z = p; x, z = x*cy+z*sy, -x*sy+z*cy; y, z = y*ct-z*st, y*st+z*ct; k = F_*Hd*2/(2*(D-z))*1.32; return (Wd+x*k, Hd*(.95 if shirt_ is not None else .30)-y*k), z
    Q = []; B_ = [('T', (0, 0, 0), (2, 2, 1), TORSO), ('R', (-1.5, 0, 0), (1, 2, 1), RL), ('L', (1.5, 0, 0), (1, 2, 1), LL), ('P', (-.5, -2, 0), (1, 2, 1), RL), ('q', (.5, -2, 0), (1, 2, 1), LL), ('H', (0, 1.62, 0), (1.15, 1.2, 1.15), None)]
    for nm, c, sz, pan in B_:
        hx, hy, hz = [v/2 for v in sz]; c = np.array(c)
        for k, n, A, u, v in (('F', (0, 0, 1), (-hx, hy, hz), (2*hx, 0, 0), (0, -2*hy, 0)), ('B', (0, 0, -1), (hx, hy, -hz), (-2*hx, 0, 0), (0, -2*hy, 0)), ('R', (-1, 0, 0), (-hx, hy, -hz), (0, 0, 2*hz), (0, -2*hy, 0)), ('L', (1, 0, 0), (hx, hy, hz), (0, 0, -2*hz), (0, -2*hy, 0)), ('U', (0, 1, 0), (-hx, hy, -hz), (2*hx, 0, 0), (0, 0, 2*hz))):
            a = c+np.array(A); P = [a, a+u, a+np.array(u)+v, a+v]; q = [pr(p) for p in P]; p2 = np.array([e[0] for e in q], np.float32)
            if (p2[1]-p2[0])[0]*(p2[2]-p2[1])[1]-(p2[1]-p2[0])[1]*(p2[2]-p2[1])[0] <= 0: continue
            tx = np.ones((128, 128, 3), np.float32)*hexc(skin)
            for src in ([pants_, shirt_] if nm in 'T' else [shirt_] if nm in 'RL' else [pants_] if nm in 'Pq' else []):
                if src is None or pan is None: continue
                x, y, w, h = pan[k]; t = src[y:y+h, x:x+w]; t = cv2.resize(t, (256, 256), interpolation=cv2.INTER_LINEAR); al = t[..., 3:]/255.; tx = cv2.resize(tx, (256, 256)); tx = tx*(1-al)+t[..., :3]*al
            if k == 'U' and nm not in 'H': continue
            g = {'F': 1., 'B': 1., 'R': .80, 'L': .80, 'U': 1.1}[k]; M_ = cv2.getPerspectiveTransform(np.array([[0, 0], [tx.shape[1], 0], [tx.shape[1], tx.shape[0]], [0, tx.shape[0]]], np.float32), p2); Q.append((np.mean([e[1] for e in q]), tx*g, M_, p2))
    for _, tx, M_, p2 in sorted(Q, key=lambda q: q[0]): w_ = cv2.warpPerspective(tx, M_, (Wd*2, Hd*2), flags=cv2.INTER_LINEAR); m = np.zeros((Hd*2, Wd*2), np.uint8); cv2.fillConvexPoly(m, np.round(p2).astype(np.int32), 255, cv2.LINE_AA); a = (m/255.)[..., None]; im = im*(1-a)+w_*a
    return cv2.resize(np.clip(im, 0, 255).astype(np.uint8), (Wd, Hd), interpolation=cv2.INTER_AREA)
if __name__ == '__main__':
    out = sys.argv[1]; os.makedirs(out, exist_ok=True); ids = sys.argv[2:] or list(ALL); D = {}
    for n in ids: D[n] = ALL[n]().save(f'{out}/{n}.png'); print(n, flush=True)
    V = []
    for n in ids:
        if n.endswith('_p') and n[:-2] in D: continue
        sh = None if LOW(n) else D[n]; pa = D[n] if sh is None else D.get(n+'_p', D.get('crowe_tux_p') if n.startswith('crowe') else None); V.append(np.hstack([figure(sh, pa, .45, (270, 430)), figure(sh, pa, .45+pi, (270, 430))]))
    while len(V) % 4: V.append(np.full_like(V[0], 205))
    cv2.imwrite(f'{out}/sheet.jpg', np.vstack([np.hstack(V[i:i+4]) for i in range(0, len(V), 4)])[..., ::-1], [cv2.IMWRITE_JPEG_QUALITY, 92])
