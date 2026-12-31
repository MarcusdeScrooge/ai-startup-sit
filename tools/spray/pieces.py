"""R157: the pieces that players spray on the walls of REDWATER. Each is two pictures with an alpha: NAME_fill (grey, takes the colour of the painter) and NAME_line
(black outlines, white lights, shadow). Our own words and drawings only. python3 pieces.py OUT_DIR"""
import sys, math, numpy as np, cv2, glob, os
from PIL import Image, ImageDraw, ImageFont
O = sys.argv[1]; os.makedirs(O, exist_ok=True); W, H, S = 1024, 512, 2; w, h = W*S, H*S; rng = np.random.default_rng(157)
FONT = dict(bungee='/root/.fonts/Bungee-Regular.ttf', black=os.popen("fc-match -f '%{file}' 'Archivo Black'").read())
def font(n, size): return ImageFont.truetype(FONT[n], size)
def bubble(m, r): # the letter blown up like a balloon
    m = cv2.dilate(m, cv2.getStructuringElement(cv2.MORPH_ELLIPSE, (2*r+1, 2*r+1))); m = cv2.GaussianBlur(m, (0, 0), r*1.15); return np.clip((m.astype(np.float32)-118)*9, 0, 255).astype(np.uint8)
def smooth(sig, seed): r = np.random.default_rng(seed).normal(size=(h//8+2, w//8+2)).astype(np.float32); r = cv2.GaussianBlur(r, (0, 0), sig/8); r /= r.std(); return cv2.resize(r, (w, h), interpolation=cv2.INTER_CUBIC)
def letters(word, fnt, seed, top=.16, bottom=.86, lean=9, arc=26):
    """every letter its own size, turn and place, one over the other; answers the mask of each letter from left to right"""
    q = np.random.default_rng(seed); size = int(h*(bottom-top)*1.12); F = font(fnt, size); im = []
    for ch in word:
        if ch == ' ': im.append(None); continue
        b = F.getbbox(ch); p = Image.new('L', (b[2]-b[0]+80, b[3]-b[1]+80), 0); ImageDraw.Draw(p).text((40-b[0], 40-b[1]), ch, font=F, fill=255); p = p.rotate(q.uniform(-lean, lean), expand=True, resample=Image.BICUBIC); im.append(bubble(np.array(p), int(size*.045)) if fnt == 'black' else np.array(p))
    tot = sum(i.shape[1]-105 if i is not None else size*.3 for i in im); k = min(1.25, (w*.90)/tot); x = (w-tot*k)/2; out = []; n = len(word)
    for j, i in enumerate(im):
        if i is None: x += size*.3*k; continue
        sc = k*q.uniform(.96, 1.1); iw, ih = int(i.shape[1]*sc), int(i.shape[0]*min(1.0, sc*1.15) if i.shape[0]*sc < h*(bottom-top) else h*(bottom-top)*q.uniform(.96, 1.06)); i2 = cv2.resize(i, (iw, ih), interpolation=cv2.INTER_AREA); cx = x+(i.shape[1]-105)*k/2; t = (j+.5)/n*2-1; cy = h*(top+bottom)/2+arc*S*(t*t-.4)+q.uniform(-10, 10)*S
        m = np.zeros((h, w), np.uint8); x0, y0 = int(cx-iw/2), int(cy-ih/2); a0, a1, b0, b1 = max(0, x0), min(w, x0+iw), max(0, y0), min(h, y0+ih); m[b0:b1, a0:a1] = i2[b0-y0:b1-y0, a0-x0:a1-x0]; out.append(m); x += (i.shape[1]-105)*k
    return out
dil = lambda m, r: cv2.dilate(m, cv2.getStructuringElement(cv2.MORPH_ELLIPSE, (2*r+1, 2*r+1)))
def piece(name, masks, seed, deco=None, drips=9):
    q = np.random.default_rng(seed); fill = np.zeros((h, w), np.float32); fa = np.zeros((h, w), np.float32); line = np.zeros((h, w, 3), np.float32); la = np.zeros((h, w), np.float32); Y, X = np.mgrid[0:h, 0:w].astype(np.float32); n1, n2 = smooth(60, seed), smooth(14, seed+1)
    union = np.max(masks, 0); big = dil(union, 30*S//2)
    def over(m, c): # onto the picture of the lines
        nonlocal line, la; a = m.astype(np.float32)/255; line = line*(1-a[..., None])+np.array(c, np.float32)*a[..., None]; la = np.maximum(la*(1-a)+a, a)
    # the cloud behind, sprayed, takes the colour too; a pale rim round everything
    cloud = np.clip(cv2.GaussianBlur(dil(union, 34*S).astype(np.float32)/255, (0, 0), 16*S)*1.25-.22+.16*n1, 0, 1); spat = (rng.random((h//2, w//2)) < .02).astype(np.uint8)*255; spat = cv2.resize(cv2.GaussianBlur(cv2.dilate(spat, np.ones((2, 2), np.uint8)), (0, 0), .7), (w, h)).astype(np.float32)/255; ring = np.clip(cv2.GaussianBlur(big.astype(np.float32)/255, (0, 0), 34*S)*2, 0, 1)
    fa = np.maximum(cloud*.62, spat*ring*.8); fill[:] = .42+.06*n1
    for i in range(16*S, 0, -2): over(np.roll(np.roll(union, i, 0), i, 1), (.05, .05, .06)) # the block shadow
    over(dil(union, 9*S), (.97, .97, .95)); over(dil(union, 5*S), (.03, .03, .035))
    order = list(range(len(masks))); q.shuffle(order)
    for i in order:
        m = masks[i]; over(dil(m, 5*S), (.03, .03, .035)); a = m.astype(np.float32)/255; ys = np.where(m.max(1) > 0)[0]; y0, y1 = ys[0], ys[-1]; g = np.clip((Y-y0)/max(1, y1-y0), 0, 1); f = 1.02-.50*g+.05*n2; f = np.where(np.sin((X*.5+Y)*.022/S*2+n1*.5) > .72, f*.82, f)
        fill = fill*(1-a)+f*a; fa = np.maximum(fa, a); la *= 1-a # the letter is a hole in the lines, through it the colour shows
        e = cv2.GaussianBlur(m, (0, 0), 3*S).astype(np.float32)/255; lit = np.clip((np.roll(np.roll(e, 9*S, 0), 7*S, 1)*-1+e)*2.1-.35, 0, 1)*a; over((lit*235).astype(np.uint8), (1, 1, 1)); low = np.clip((e-np.roll(np.roll(e, -8*S, 0), -5*S, 1))*1.4-.25, 0, 1)*a; over((low*120).astype(np.uint8), (.03, .03, .04))
        for _ in range(3): # small round lights
            yy, xx = np.where(cv2.erode(m, np.ones((17*S, 17*S), np.uint8)) > 200)
            if len(yy): k = q.integers(len(yy)); r = int(q.integers(3, 8)*S); z = np.zeros((h, w), np.uint8); cv2.circle(z, (int(xx[k]), int(yy[k])), r, 235, -1, cv2.LINE_AA); over(z, (1, 1, 1))
    for _ in range(drips): # paint that ran down
        x = int(q.uniform(w*.12, w*.88)); col = np.where(union[:, x] > 128)[0]
        if len(col): y = int(col[-1]); L = int(q.uniform(26, 96)*S); r = int(q.uniform(2.4, 4.4)*S); y2 = min(h-r-4, y+L); z = np.zeros((h, w), np.uint8); cv2.line(z, (x, y-6*S), (x, y2), 255, r*2, cv2.LINE_AA); cv2.circle(z, (x, y2), int(r*1.35), 255, -1, cv2.LINE_AA); a = z.astype(np.float32)/255; fill = fill*(1-a)+.62*a; fa = np.maximum(fa, a); la *= 1-a
    if deco: deco(over, q)
    down = lambda a: cv2.resize(a, (W, H), interpolation=cv2.INTER_AREA); fill = np.clip(down(fill), 0, 1); fa = np.clip(down(fa), 0, 1); line = np.clip(down(line), 0, 1); la = np.clip(down(la), 0, 1)
    edge = np.minimum(np.minimum(np.arange(W), np.arange(W)[::-1])[None, :]/22., np.minimum(np.arange(H), np.arange(H)[::-1])[:, None]/18.); edge = np.clip(edge, 0, 1); fa *= edge
    cv2.imwrite(f'{O}/{name}_fill.png', (np.dstack([fill, fill, fill, fa])*255+.5).astype(np.uint8)); cv2.imwrite(f'{O}/{name}_line.png', (np.dstack([line[..., ::-1], la])*255+.5).astype(np.uint8)); print(name)
def crown(over, q, cx=.5, cy=.10, s=1.): # a crown over the word
    z = np.zeros((h, w), np.uint8); P = np.array([(-90, 40), (-104, -40), (-52, 2), (0, -62), (52, 2), (104, -40), (90, 40)], float)*S*s*.8+np.array([w*cx, h*cy]); cv2.fillPoly(z, [P.astype(np.int32)], 255, cv2.LINE_AA); over(dil(z, 6*S), (.03, .03, .035)); over(z, (1., .80, .18)); [over(cv2.circle(np.zeros((h, w), np.uint8), (int(w*cx+x*S*s*.8), int(h*cy+y*S*s*.8)), int(9*S*s), 255, -1, cv2.LINE_AA), (1, .95, .7)) for x, y in ((-104, -46), (0, -68), (104, -46))]
def stars(over, q, n=5):
    for _ in range(n):
        cx, cy, r = q.uniform(.06, .94)*w, q.choice([q.uniform(.05, .16), q.uniform(.86, .95)])*h, q.uniform(12, 24)*S; a = np.arange(10)*math.pi/5-math.pi/2; P = np.stack([cx+np.cos(a)*r*np.where(np.arange(10) % 2, .42, 1), cy+np.sin(a)*r*np.where(np.arange(10) % 2, .42, 1)], 1).astype(np.int32); z = np.zeros((h, w), np.uint8); cv2.fillPoly(z, [P], 255, cv2.LINE_AA); over(dil(z, 4*S), (.03, .03, .035)); over(z, (1, 1, .97))
def arrow(over, q): # an arrow that flies out of the last letter
    z = np.zeros((h, w), np.uint8); P = np.array([(.80, .90), (.93, .80), (.915, .76), (.985, .74), (.975, .90), (.955, .865), (.83, .955)])*np.array([w, h]); cv2.fillPoly(z, [P.astype(np.int32)], 255, cv2.LINE_AA); over(dil(z, 5*S), (.03, .03, .035)); over(z, (1, 1, .97))
def can(seed): # a spray can with a face
    z = lambda: np.zeros((h, w), np.uint8); body = z(); c = np.array([w/2, h*.56]); cv2.rectangle(body, (int(c[0]-92*S), int(c[1]-120*S)), (int(c[0]+92*S), int(c[1]+186*S)), 255, -1); body = cv2.GaussianBlur(body, (0, 0), 9*S); body = ((body > 127)*255).astype(np.uint8); neck = z(); cv2.ellipse(neck, (int(c[0]), int(c[1]-118*S)), (92*S, 40*S), 0, 180, 360, 255, -1, cv2.LINE_AA); cap = z(); cv2.rectangle(cap, (int(c[0]-34*S), int(c[1]-208*S)), (int(c[0]+34*S), int(c[1]-150*S)), 255, -1)
    arms = z()
    for s in (-1, 1): p = np.array([(92, 20), (170, 60), (214, -10), (250, -96)], float)*S*np.array([s, 1])+c; cv2.polylines(arms, [p.astype(np.int32)], False, 255, 34*S, cv2.LINE_AA); cv2.circle(arms, tuple(p[-1].astype(int).tolist()), 40*S, 255, -1, cv2.LINE_AA)
    def face(over, q):
        for s in (-1, 1): e = z(); cv2.ellipse(e, (int(c[0]+s*38*S), int(c[1]-16*S)), (30*S, 42*S), 0, 0, 360, 255, -1, cv2.LINE_AA); over(dil(e, 4*S), (.03, .03, .035)); over(e, (1, 1, 1)); e = z(); cv2.circle(e, (int(c[0]+s*30*S), int(c[1]-2*S)), 14*S, 255, -1, cv2.LINE_AA); over(e, (.03, .03, .035)); e = z(); cv2.line(e, (int(c[0]+s*10*S), int(c[1]-58*S)), (int(c[0]+s*74*S), int(c[1]-84*S)), 255, 13*S, cv2.LINE_AA); over(e, (.03, .03, .035))
        e = z(); cv2.ellipse(e, (int(c[0]), int(c[1]+62*S)), (54*S, 34*S), 0, 0, 180, 255, -1, cv2.LINE_AA); over(dil(e, 4*S), (.03, .03, .035)); over(e, (1, 1, 1)); [over(cv2.line(z(), (int(c[0]+x*S), int(c[1]+62*S)), (int(c[0]+x*S), int(c[1]+96*S)), 255, 4*S, cv2.LINE_AA), (.03, .03, .035)) for x in (-28, 0, 28)]; stars(over, q, 6)
    return [arms, cap, neck, body], face
piece('p1', letters('NYD', 'bungee', 3, .10, .88, 7, 10), 11, arrow)
piece('p2', letters('REDWATER', 'black', 5, .20, .86, 8, 34), 12, stars)
piece('p3', letters('NO RULES', 'bungee', 8, .20, .84, 7, 30), 13, lambda o, q: (stars(o, q, 3), arrow(o, q)))
piece('p4', letters('KINGS', 'black', 9, .22, .90, 8, 22), 14, lambda o, q: crown(o, q, .5, .115, 1.05))
piece('p5', letters('QUEENS', 'bungee', 21, .24, .88, 8, 26), 15, lambda o, q: crown(o, q, .5, .12, .95))
piece('p6', letters('LOUD', 'black', 31, .10, .90, 9, 16), 16, lambda o, q: (stars(o, q, 4), arrow(o, q)))
m, f = can(1); piece('p7', m, 17, f, 5)
