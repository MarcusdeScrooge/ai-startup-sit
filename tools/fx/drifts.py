"""R167: snow the ploughs have pushed to the kerb: three banks, a heap for a corner, a cap for bins and benches, a snowman. One picture of 1024 for all.
python3 drifts.py -> /home/claude/rooms/out/drifts.glb (groups by name) + drifts_look.png; python3 drifts.py sun -> the halo and the rays of the sun"""
import sys; ARGS = sys.argv[1:]; sys.argv = ['x']; sys.path[:0] = ['/home/claude/ai-startup-sit/tools/rooms', '/home/claude/rooms', '/home/claude/view_cabin']
import room as R; from room import *
def noise(x, z, s, seed): return K3.nsample(np.asarray(x, float)/1., np.asarray(z, float)/1., s, seed, s*.5)
def bank(r, x0, L, W, H, seed, heap=False): # long and steep to the road (+z), soft to the walk; lumps, a broken crest
    q = np.random.default_rng(seed); nu, nv = (26, 11) if not heap else (17, 17); U = np.linspace(-1, 1, nu); Vv = np.linspace(-1, 1, nv); P = np.zeros((nv, nu, 3)); ph = q.uniform(0, 6, 6)
    for j, v in enumerate(Vv):
        for i, u in enumerate(U):
            if heap: d = min(1, math.hypot(u, v)); k = 1/max(1, math.hypot(u, v)/max(abs(u), abs(v), 1e-6)); x, z = u*k*L/2, v*k*W/2; d = max(abs(u), abs(v)); h = (1-d**2.1)**.95*(1+.16*math.sin(x*.9+ph[0])*math.sin(z*.8+ph[1])+.09*math.sin(x*1.5+z*.7+ph[2])+.05*math.sin(z*2.2-x+ph[3]))
            else:
                e = (1-abs(u)**3.2); wv = 1+.16*math.sin(u*9+ph[0])+.10*math.sin(u*17+ph[1]); x = u*L/2; z = v*W/2*(.55+.45*e)*wv; c = .25; s_ = (1-((v-c)/(1-c))**2) if v > c else (1-((c-v)/(1+c))**2)**1.35; h = max(0, s_)**.62*max(0, e)**.55*(1+.15*math.sin(x*.55+ph[2])+.09*math.sin(x*1.25+v*1.5+ph[3])+.05*math.sin(x*2.3-v*3+ph[4]))
            P[j, i] = (x0+x, max(0, h)*H-.12, z)
    P[..., 1] += np.where(P[..., 1] > .1, q.normal(0, .022*H**.5, P.shape[:2]), 0); dirt = q.uniform(0, 9)
    def tex(X, Y, c, w, h):
        a = X*c['W']; b = Y*c['H']; n = noise(a+dirt, b, 1.1, 3)*.5+noise(a+dirt, b, .28, 5)*.3; im = np.ones((h, w, 3))*np.array([.90, .925, .955])*(1+.05*n)[..., None]; road = np.clip((Y-.60)/.40, 0, 1)**1.3 if not heap else np.clip(np.hypot(X-.5, Y-.5)*2-.62, 0, 1)*1.5; d = np.clip(road*(.9+.5*noise(a+dirt*2, b, .6, 9)), 0, 1)*.62; im = im*(1-d[..., None])+np.array([.40, .38, .36])*d[..., None]; g = cv2.GaussianBlur((np.random.default_rng(int(dirt*100)).random((h, w)) > .9985-.006*road).astype(np.float32), (0, 0), .8); return im*(1-np.clip(g*2., 0, .45))[..., None]
    r.add(P, 'poly', 'eef2f6', out=(x0, 900, 0), tex=tex, crease=70)
def ball(r, F, R_, sq=1., tex=None, col='eef2f6', n=14):
    a = np.linspace(-pi_/2, pi_/2, n//2+2); b = np.linspace(0, 2*pi_, n+1); r.add(np.array([[F([R_*math.cos(u)*math.cos(v), R_*sq*math.sin(u), R_*math.cos(u)*math.sin(v)]) for v in b] for u in a]), 'poly', col, tex=tex, crease=80)
pi_ = math.pi; snow = lambda X, Y, c, w, h: np.ones((h, w, 3))*np.array([.91, .935, .965])*(1+.06*noise(X*c['W'], Y*c['H'], .5, 4))[..., None]
def drifts():
    r = Room('drifts'); r.sky = (.80, .88, 1.05); at = {}
    for i, (nm, L, W, H) in enumerate((('a', 19, 4.4, 2.3), ('b', 13, 3.8, 1.7), ('c', 8, 3.4, 1.35))): at[nm] = i*40.; k = len(r.P); bank(r, i*40., L, W, H, 11+i*7); [p.__setitem__('nm', nm) for p in r.P[k:]]
    at['h'] = 120.; k = len(r.P); bank(r, 120., 10, 9, 4.4, 40, True); [p.__setitem__('nm', 'h') for p in r.P[k:]]
    at['cap'] = 150.; k = len(r.P); a = np.linspace(0, 2*pi_, 13); q = np.random.default_rng(2); r.add(np.array([[(150+m*math.cos(t)*(1+.05*math.sin(t*3)), y*(1+.08*math.sin(t*2+1)), m*math.sin(t)) for t in a] for m, y in ((.5, 0), (.55, .10), (.50, .24), (.34, .34), (.0, .38))]), 'poly', 'eef2f6', tex=snow, crease=80, out=(150, 900, 0)); [p.__setitem__('nm', 'cap') for p in r.P[k:]]
    at['man'] = 170.; k = len(r.P); O = Frame((170, 0, 0)); ball(r, O.at(0, 1.35, 0), 1.7, .92, snow); ball(r, O.at(0, 3.55, 0), 1.2, .95, snow); ball(r, O.at(0, 5.15, 0), .85, 1, snow)
    r.lathe(Frame((170, 5.72, 0), RX(-pi_/2) @ RY(.10)), [(1.25, 0), (1.25, .09), (.80, .12), (.74, 1.15), (0, 1.2)], 'poly', '23262c', n=20); r.lathe(Frame((170, 5.72, 0), RX(-pi_/2) @ RY(.10)), [(.815, .12), (.80, .42)], 'poly', 'b8262c', n=20); r.lathe(Frame((170, 5.1, .78)), [(.15, 0), (.10, .5), (0, .98)], 'poly', 'f07a1e', n=10)
    r.lathe(Frame((170, 4.25, 0), RX(-pi_/2)), [(.80, 0), (.98, .12), (.95, .36), (.74, .46)], 'poly', 'b8262c', n=18); r.box(Frame((170.45, 3.5, 1.05), RX(-.12)), .42, 1.5, .16, .05, 'poly', 'b8262c')
    for x, y, z, s_ in ((-.3, 5.38, .74, .11), (.3, 5.38, .74, .11), (0, 3.95, 1.13, .10), (0, 3.45, 1.19, .10), (0, 2.95, 1.06, .10)): ball(r, Frame((170+x, y, z)), s_, 1, None, '15161a', 8)
    for x in np.linspace(-.28, .28, 5): ball(r, Frame((170+x, 4.84+.9*x*x, .80)), .06, 1, None, '15161a', 6)
    for e in (-1, 1): p0 = np.array([170+e*1.0, 3.9, 0]); p1 = p0+np.array([e*1.5, .9, .25]); r.tube(np.array([p0, (p0+p1)/2+np.array([0, .12, 0]), p1]), .07, 'wood', '5a4230', n=6); [r.tube(np.array([p1-np.array([e*.35, .2, .06]), p1+np.array([e*.15, d, .1])]), .045, 'wood', '5a4230', n=5) for d in (.45, -.15)]
    [p.__setitem__('nm', 'man') for p in r.P[k:]]
    r.panel(Frame((60, 90, 60), look((0, 0, 0), unit(np.array([-.3, -1, -.5]))).R), 200, 60, 'fff2de', 5., show=False); r.bake(dens=26, pages=1, rays=90, bounces=2, expo=1.0, size=1024); G = {}
    for c in r.C: # dark crumbs of the light go, the snow keeps its soft shade
        if c['p']['nm'] != 'man': X, Y, w, h = c['rect']; q = r.pages[0][Y:Y+h, X:X+w]; r.pages[0][Y-1:Y+h+1, X-1:X+w+1] = cv2.copyMakeBorder(cv2.GaussianBlur(cv2.morphologyEx(q, cv2.MORPH_CLOSE, np.ones((9, 9))), (0, 0), 1.), 1, 1, 1, 1, cv2.BORDER_REPLICATE)
    for p in r.P: v, f, n, uv, pg = p['fin']; g = G.setdefault(p['nm'], dict(v=[], f=[], n=[], uv=[], o=0)); g['v'].append(v-np.array([at[p['nm']], 0, 0])); g['f'].append(f+g['o']); g['n'].append(n); g['uv'].append(uv); g['o'] += len(v)
    M = [(k,)+tuple(np.concatenate(g[a]) for a in ('v', 'f', 'n', 'uv'))+(0,) for k, g in G.items()]; K3.write('/home/claude/rooms/out/drifts.glb', M, r.pages, q=92); print({m[0]: (len(m[2]), (m[1].max(0)-m[1].min(0)).round(2).tolist(), m[1].min(0).round(2).tolist()) for m in M}); W = 700
    im = np.concatenate([np.concatenate([r.view((a, 5, 15), (a, .6, 0), 62, W, 400) for a in (0, 40, 80)], 1), np.concatenate([r.view((120, 8, 15), (120, 1.5, 0), 62, W, 400), r.view((150, 1.2, 1.8), (150, .1, 0), 50, W, 400), r.view((172, 5, 12), (170, 3.3, 0), 50, W, 400)], 1)]); cv2.imwrite('/home/claude/rooms/out/drifts_look.png', im[..., ::-1])
def sun():
    n = 512; v = (np.arange(n)+.5)/n*2-1; x, y = np.meshgrid(v, v); r = np.hypot(x, y); a = np.arctan2(y, x); edge = np.clip((1-r)/.25, 0, 1)**1.5; h = (.62*np.exp(-(r/.16)**1.3)+.38*np.exp(-(r/.42)**1.6)+.12*np.exp(-(r/.75)**2))*edge; c = np.stack([np.ones_like(r), 1-.20*np.clip(r*1.4, 0, 1), 1-.55*np.clip(r*1.5, 0, 1)], -1)
    q = np.random.default_rng(7); s = np.zeros_like(r)
    for i in range(84): a0, w, L, k = (i+q.uniform(-.4, .4))/84*2*pi_-pi_, q.uniform(.010, .05), q.uniform(.45, 1.0), q.uniform(.25, 1); d = np.abs((a-a0+pi_) % (2*pi_)-pi_); s += k*np.exp(-(d/w)**2)*np.exp(-(r/(L*.42))**1.5)
    s = s/np.percentile(s[r > .12], 99.6)*np.clip((r-.03)/.10, 0, 1)*edge; s = np.clip(s, 0, 1)*.9
    for nm, m, col in (('halo', h, c), ('rays', s, c)): cv2.imwrite(f'/home/claude/rooms/out/r167_sun_{nm}.png', np.dstack([col[..., ::-1]*255, np.clip(m, 0, 1)*255]).astype(np.uint8))
if 'sun' in ARGS: sun()
else: drifts()
