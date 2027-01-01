"""R175: a living tank. reef(): the water of a great aquarium without its fish (corals in four depths, rocks, sand with moving light); fish(): six fish side by side for the game to swim with (module Pools)."""
import numpy as np, cv2, math, sys
def hx(c, k=1.): v = int(c, 16); return np.clip(np.array([v >> 16, v >> 8 & 255, v & 255])/255.*k, 0, 1)
def reef(n=1150, m=1000, seed=8):
    q = np.random.default_rng(seed); y, x = np.mgrid[0:m, 0:n].astype(np.float32); v = y/m; deep = (1-v)[..., None]**1.2*hx('62d4ea')+(1-(1-v)[..., None]**1.2)*hx('083a72')
    ray = np.clip(np.sin(x*.016+y*.007)+.7*np.sin(x*.037-y*.003+2)+.4*np.sin(x*.071+y*.01+1), 0, 2.2)*(1-v)**1.2; im = deep+.16*ray[..., None]*hx('dff8ff')
    def noise(s, k): r = np.random.default_rng(k); return cv2.resize(r.normal(size=(int(m/s)+2, int(n/s)+2)).astype(np.float32), (n, m), interpolation=cv2.INTER_CUBIC)
    for layer in range(4):
        fog = (.72, .46, .22, 0.)[layer]; blur = (4.5, 2.6, 1.2, .5)[layer]; base = m*(.62+.098*layer); L = np.zeros((m, n, 3), np.float32); A = np.zeros((m, n), np.float32)
        def put(mask, col, lit=None): # lit: brightness picture
            nonlocal L, A
            k = mask.astype(np.float32)/255; c = np.asarray(col, np.float32)[None, None]*(lit[..., None] if lit is not None else 1); L = L*(1-k[..., None])+c*k[..., None]; A = np.maximum(A, k)
        def M(): return np.zeros((m, n), np.uint8)
        edge = base+26*np.sin(np.arange(n)*.006+layer*2)+14*np.sin(np.arange(n)*.021+layer); g = M(); cv2.fillPoly(g, [np.int32(np.r_[np.c_[np.arange(n), edge], [[n, m], [0, m]]])], 255, cv2.LINE_AA); put(g, hx(('7f95a0', '8d9a98', 'b3a78c', 'd8c49a')[layer]), .78+.12*noise(5, layer)+.05*noise(2, 9+layer))
        for i in range((7, 8, 8, 6)[layer]): # rocks
            cx, r = q.uniform(0, n), q.uniform(50, 130)*(.7+.14*layer); cy = base+q.uniform(0, 40); a = np.linspace(0, 2*math.pi, 40); rr = r*(1+.16*np.sin(a*3+q.uniform(0, 6))+.09*np.sin(a*7+q.uniform(0, 6))); g = M(); cv2.fillPoly(g, [np.int32(np.c_[cx+rr*np.cos(a), cy-rr*np.sin(a)*.72])], 255, cv2.LINE_AA); put(g, hx(['5b5566', '6a5a5e', '4f5d66'][i % 3]), np.clip(.95-.9*(y-(cy-r*.7))/(r*1.5), .25, 1.15)*(1+.12*noise(9, 20+i)))
        for i in range((9, 12, 13, 11)[layer]): # corals
            cx, s, col = q.uniform(0, n), (.55+.17*layer)*q.uniform(.75, 1.25), hx(['f0567a', 'ff8f3f', 'a061e0', 'ffd24d', '35c08f', 'f2703f', 'e84fb0', '58b7f0'][int(q.integers(8))]); cy = base+q.uniform(-36, 46); kind = int(q.integers(5)); lit = np.clip(1.25-.95*(y-(cy-190*s))/(230*s), .28, 1.35)
            if kind == 0: # a branching one
                g = M()
                def grow(px, py, a, l, w): 
                    ex, ey = px+l*math.sin(a), py-l*math.cos(a); cv2.line(g, (int(px*8), int(py*8)), (int(ex*8), int(ey*8)), 255, max(1, int(w)), cv2.LINE_AA, 3)
                    if l > 13*s: [grow(ex, ey, a+d+q.uniform(-.13, .13), l*q.uniform(.68, .82), w*.76) for d in (-.42, .42)]
                    else: cv2.circle(g, (int(ex), int(ey)), max(2, int(w*.9)), 255, -1, cv2.LINE_AA)
                grow(cx, cy, q.uniform(-.2, .2), 58*s, 15*s); put(g, col, lit)
            elif kind == 1: # a brain
                r = 62*s; g = M(); cv2.ellipse(g, (int(cx), int(cy)), (int(r*1.15), int(r*.86)), 0, 0, 360, 255, -1, cv2.LINE_AA); w = np.sin((x-cx)*.24/s+3*np.sin((y-cy)*.07/s+noise(26, 40+i))); put(g, col, np.clip(1.25-1.15*(y-(cy-r*.8))/(r*1.6), .25, 1.3)*(1-.34*(w > .35)))
            elif kind == 2: # a fan with its net
                r = 120*s; g = M(); cv2.ellipse(g, (int(cx), int(cy)), (int(r*.95), int(r*1.2)), 0, 200, 340, 255, -1, cv2.LINE_AA); a_ = np.arctan2(x-cx, cy-y); d_ = np.hypot(x-cx, y-cy); net = np.maximum(np.cos(a_*46), np.cos(d_*.34/s)); g = (g*(net > .15)).astype(np.uint8); g = cv2.GaussianBlur(g, (0, 0), .8); put(g, col, lit)
            elif kind == 3: # grass
                for d in range(9): g_ = M(); ph = q.uniform(0, 6); h_ = q.uniform(120, 260)*s; p = np.array([[cx+(d-4)*11*s+17*s*math.sin(t*3.4+ph)*t, cy+12-t*h_] for t in np.linspace(0, 1, 18)]); cv2.polylines(g_, [np.int32(p*8)], False, 255, max(2, int(9*s)), cv2.LINE_AA, 3); put(g_, hx('3fae5f' if d % 2 else '2b8a55'), np.clip(1.3-1.0*(y-(cy-h_))/h_, .3, 1.3))
            else: # an anemone: many fingers, bright tips
                g, t_ = M(), M()
                for a in np.linspace(-1.15, 1.15, 17): h_ = q.uniform(52, 82)*s; ex, ey = cx+math.sin(a)*h_*1.15, cy-math.cos(a)*h_; cv2.line(g, (int(cx+math.sin(a)*16*s), int(cy)), (int(ex), int(ey)), 255, max(2, int(9*s)), cv2.LINE_AA); cv2.circle(t_, (int(ex), int(ey)), max(2, int(6*s)), 255, -1, cv2.LINE_AA)
                put(g, col, lit); put(t_, np.clip(col*.5+.55, 0, 1))
        L = cv2.GaussianBlur(L, (0, 0), blur); A = cv2.GaussianBlur(A, (0, 0), blur); L = np.where(A[..., None] > .02, L/np.maximum(cv2.GaussianBlur((A > 0).astype(np.float32), (0, 0), .01), 1e-3)[..., None], L); L = L*(1-fog)+deep*fog; im = im*(1-A[..., None])+np.clip(L, 0, 1.2)*A[..., None]
    im += .05*ray[..., None]; im *= 1-.22*((x/n-.5)**2*4)[..., None]**1.5; return np.clip(im, 0, 1).astype(np.float64)
def fish(): # a sheet of 2 x 4 cells of 256 x 128: each looks to the right, clear round it
    S = 4; W, H = 256*S, 128*S; out = np.zeros((1024//2, 512, 4), np.float32); y, x = np.mgrid[0:H, 0:W].astype(np.float32); X, Y = (x/W-.5)*2, (y/H-.5)*2 # X -1..1 along, Y -1..1 down
    def poly(p): g = np.zeros((H, W), np.uint8); cv2.fillPoly(g, [np.int32([[(a+1)/2*W*16, (b+1)/2*H*16] for a, b in p])], 255, cv2.LINE_AA, 4); return g/255.
    def body(h, nose=.72, tail=-.48, top=1., p=.8): u = np.clip((X-tail)/(nose-tail), 0, 1); w = h*np.maximum(np.sin(np.pi*u**p), 0)**.72*(1-.05*u); k = np.where(Y < 0, top, 1.); return np.clip((w*k-np.abs(Y))*H/2/2.4, 0, 1)*((X > tail) & (X < nose)), u
    def cell(i, col, h, stripes=(), sc='ffffff', fins='', tailc=None, top=1., p=.8, band=None):
        b, u = body(h, top=top, p=p); c = np.ones((H, W, 3))*hx(col); c = c*(1.16-.55*np.clip(Y/h*.5+.5, 0, 1))[..., None]+.16*np.exp(-((Y/h+.42)/.16)**2)[..., None]; c *= (1+.05*np.sin(X*95)*np.sin(Y*48))[..., None]
        for a, w in stripes: k = np.clip((w-np.abs(X-a-.05*np.cos(Y*3)))*60, 0, 1)[..., None]; c = c*(1-k)+hx(sc)*k
        if band: k = np.clip((band[1]-np.abs(Y-band[0]-.06*np.sin(X*3)))*40, 0, 1)[..., None]; c = c*(1-k)+hx(band[2])*k
        fc = hx(tailc or fins or col); A = b.copy(); C = c
        for P_ in ([(-.42, 0), (-.86, -.62*h/.5), (-.74, 0), (-.86, .62*h/.5)], [(-.2, -h*.72*top), (-.34, -h*1.35*top), (.02, -h*1.28*top), (.34, -h*.78*top)], [(-.2, h*.7), (-.36, h*1.28), (-.02, h*.84)]): g = poly(P_)*(1-b); ray = (.82+.22*np.sin(X*70+Y*26))[..., None]; C = C*(1-g[..., None])+fc*ray*g[..., None]; A = np.maximum(A, g*.9)
        g = poly([(.16, h*.1), (-.1, h*.46), (.06, h*.5), (.24, h*.28)])*.75; C = C*(1-g[..., None])+fc*1.12*g[..., None]
        ex, ey = .50, -h*.16; d = np.hypot((X-ex)*2, Y-ey); C = np.where((d < .115)[..., None], hx('f6f6ee'), C); C = np.where((d < .07)[..., None], hx('0c0e12'), C); C = np.where((np.hypot((X-ex-.012)*2, Y-ey+.03) < .024)[..., None], 1., C)
        g = np.clip(1-np.abs((X-.34+.10*(Y/h)**2)*60), 0, 1)*(np.abs(Y) < h*.6)*.35; C = C*(1-g[..., None]); rgba = np.dstack([np.clip(C, 0, 1), A]); rgba[..., :3] *= rgba[..., 3:]; s = cv2.resize(rgba.astype(np.float32), (256, 128), interpolation=cv2.INTER_AREA); s[..., :3] /= np.maximum(s[..., 3:], 1e-3); r, c_ = divmod(i, 2); out[r*128:(r+1)*128, c_*256:(c_+1)*256] = s
    cell(0, 'f5832a', .46, ((.30, .055), (-.04, .07), (-.36, .05)), 'ffffff', '2a1a12'); cell(1, '2f6ff0', .44, (), fins='ffd23a', tailc='ffd23a', band=(.02, .10, '0c1a4a')); cell(2, 'ffd83f', .62, (), top=1.1); cell(3, 'f4f1e4', .64, ((.34, .05), (.02, .09), (-.33, .06)), '17181c', 'ffd23a', top=1.1); cell(4, 'e8508c', .34, (), fins='ff9a5a', tailc='ffb04a', band=(-.04, .05, 'ffe0a0')); cell(5, '38c7c0', .30, (), band=(.0, .06, 'ff5a4a')); cell(6, '7a4fd8', .48, (), fins='ffb23a', tailc='ffb23a'); cell(7, 'c8d4dc', .26, (), band=(-.06, .04, '6fb7e8'))
    return np.clip(out, 0, 1)
if __name__ == '__main__':
    im = reef(); cv2.imwrite('/tmp/reef.jpg', (im[..., ::-1]*255).astype(np.uint8)); f = fish(); cv2.imwrite(sys.argv[1] if len(sys.argv) > 1 else '/tmp/fish.png', (np.dstack([f[..., 2], f[..., 1], f[..., 0], f[..., 3]])*255).astype(np.uint8)); b = np.ones((512, 512, 3))*hx('1f78a0'); k = f[..., 3:]; cv2.imwrite('/tmp/fish.jpg', ((b*(1-k)+f[..., :3]*k)[..., ::-1]*255).astype(np.uint8))
