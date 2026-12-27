"""Clothes of PALISADE (street) and STERLING SAINTS (gothic): classic shirt and trouser pictures, 585 x 559, drawn by code. All names,
letters and marks are our own. python3 clothes.py OUTDIR"""
import sys, os, math, numpy as np, cv2
sys.path.insert(0, '/home/claude/rooms')
from room import font
from PIL import Image, ImageDraw
S = 4; W, H = 585, 559
TORSO = dict(F=(231, 74, 128, 128), R=(165, 74, 64, 128), L=(361, 74, 64, 128), B=(427, 74, 128, 128), U=(231, 8, 128, 64), D=(231, 204, 128, 64))
RL = dict(F=(217, 355, 64, 128), R=(151, 355, 64, 128), B=(85, 355, 64, 128), L=(19, 355, 64, 128), U=(217, 289, 64, 64), D=(217, 485, 64, 64)) # right limb: L is its inner side
LL = dict(F=(308, 355, 64, 128), L=(374, 355, 64, 128), B=(440, 355, 64, 128), R=(506, 355, 64, 128), U=(308, 289, 64, 64), D=(308, 485, 64, 64))
hexc = lambda h: np.array([int(h[i:i+2], 16) for i in (0, 2, 4)], np.float32)
class Sheet:
    def __init__(s, seed): s.im = np.zeros((H*S, W*S, 3), np.float32); s.a = np.zeros((H*S, W*S), np.uint8); g = np.random.default_rng(seed); s.weave = 1+.030*cv2.GaussianBlur(g.normal(0, 1, (H*S, W*S)).astype(np.float32), (0, 0), .9)*3; n = sum(cv2.resize(g.normal(0, 1, (int(H/q)+2, int(W/q*1.7)+2)).astype(np.float32), (W*S, H*S), interpolation=cv2.INTER_CUBIC)*w for q, w in ((34, .5), (15, .35), (7, .15))); s.folds = 1+.062*n
    def fill(s, r, col, edge=.16):
        x, y, w, h = r; X, Y = np.meshgrid(np.linspace(-1, 1, w*S), np.linspace(0, 1, h*S)); sh = 1-edge*np.abs(X)**3-.10*Y**3+.05*(1-Y); s.im[y*S:(y+h)*S, x*S:(x+w)*S] = hexc(col)*sh[..., None]; s.a[y*S:(y+h)*S, x*S:(x+w)*S] = 255
    def poly(s, r, pts, col, soft=False, k=1.):
        x, y, w, h = r; m = np.zeros((h*S, w*S), np.uint8); cv2.fillPoly(m, [np.round(np.array(pts, np.float32)*S*16).astype(np.int32)], 255, cv2.LINE_AA, 4); m = cv2.GaussianBlur(m, (0, 0), 1.2*S) if soft else m; a = (m/255.*k)[..., None]; q = s.im[y*S:(y+h)*S, x*S:(x+w)*S]; q[:] = q*(1-a)+(hexc(col) if isinstance(col, str) else col)*a
    def line(s, r, pts, col, t=.6, dash=None, k=1.):
        x, y, w, h = r; m = np.zeros((h*S, w*S), np.uint8); P = np.array(pts, np.float32)
        if dash:
            for a, b in zip(P[:-1], P[1:]):
                L = np.hypot(*(b-a)); n = max(1, int(L/(dash*2)))
                for i in range(n): u, v = a+(b-a)*i/n, a+(b-a)*(i+.55)/n; cv2.line(m, tuple(int(q) for q in np.round(u*S*16)), tuple(int(q) for q in np.round(v*S*16)), 255, max(1, round(t*S)), cv2.LINE_AA, 4)
        else: cv2.polylines(m, [np.round(P*S*16).astype(np.int32)], False, 255, max(1, round(t*S)), cv2.LINE_AA, 4)
        a = (m/255.*k)[..., None]; q = s.im[y*S:(y+h)*S, x*S:(x+w)*S]; q[:] = q*(1-a)+hexc(col)*a
    def seam(s, r, pts, col='000000', stitch=None): s.line(r, pts, col, .7, None, .42); s.line(r, np.array(pts)+[.8, .8], 'ffffff', .4, None, .10); stitch and s.line(r, np.array(pts)+[1.7, 0], stitch, .42, 1.1, .8)
    def zip(s, r, x0, y0, x1, y1, teeth='d9dde2', tape='15171c'): s.line(r, [(x0, y0), (x1, y1)], tape, 3.0); L = math.hypot(x1-x0, y1-y0); n = int(L/1.3); d = np.array([(x1-x0)/L, (y1-y0)/L]); q = np.array([-d[1], d[0]]); [s.line(r, [np.array([x0, y0])+d*L*(i+.5)/n-q*.8*(i % 2), np.array([x0, y0])+d*L*(i+.5)/n+q*.8*((i+1) % 2)], teeth, .5) for i in range(n)]; s.poly(r, [(x0-1.1, y0+2), (x0+1.1, y0+2), (x0+.8, y0+7), (x0-.8, y0+7)], teeth)
    def rib(s, r, y0, y1, col, k=.8):
        x, y, w, h = r; s.poly(r, [(0, y0), (w, y0), (w, y1), (0, y1)], col)
        for i in range(int(w/1.8)): s.line(r, [(i*1.8+.9, y0+.4), (i*1.8+.9, y1-.4)], '000000', k, None, .26)
        s.line(r, [(0, y0), (w, y0)], '000000', .7, None, .5)
    def text(s, r, t, cx, cy, size, col, fam='Jost:Bold', turn=0, track=.12):
        x, y, w, h = r; q = S*2; f = font(fam, int(size*q)); ws = [f.getlength(c)+size*q*track for c in t]; im = Image.new('L', (int(sum(ws))+20, int(size*q*2))); d = ImageDraw.Draw(im); X = 10
        for c, a in zip(t, ws): d.text((X, size*q*1.0), c, 255, f, anchor='lm'); X += a
        im = im.rotate(turn, expand=True, resample=Image.BICUBIC); m = np.zeros((h*q, w*q), np.uint8); a = np.array(im); x0, y0 = int(cx*q-a.shape[1]/2), int(cy*q-a.shape[0]/2); sx, sy = max(0, -x0), max(0, -y0); ex, ey = min(a.shape[1], w*q-x0), min(a.shape[0], h*q-y0); m[y0+sy:y0+ey, x0+sx:x0+ex] = a[sy:ey, sx:ex]; m = cv2.resize(m, (w*S, h*S), interpolation=cv2.INTER_AREA)[..., None]/255.; p = s.im[y*S:(y+h)*S, x*S:(x+w)*S]; p[:] = p*(1-m)+hexc(col)*m
    def ringo(s, r, cx, cy, R, t, col): a = np.linspace(0, 2*math.pi, 60); s.line(r, np.stack([cx+R*np.cos(a), cy+R*np.sin(a)], 1), col, t)
    def save(s, path):
        im = np.clip(s.im*s.weave[..., None]*s.folds[..., None], 0, 255); im = cv2.resize(im, (W, H), interpolation=cv2.INTER_AREA); a = cv2.resize(s.a, (W, H), interpolation=cv2.INTER_AREA); cv2.imwrite(path, np.dstack([im[..., ::-1], a]).astype(np.uint8)); return np.dstack([im, a])
def shirt(n, col, sleeve, cuff, rib, paint):
    s = Sheet(n)
    for k, r in TORSO.items(): s.fill(r, col)
    for A in (RL, LL):
        for k, r in A.items(): s.fill(r, sleeve if k != 'U' else sleeve)
        for k in 'FRBL': s.rib(A[k], 99, 110, cuff)
        s.fill(A['D'], cuff)
    for k in 'FRBL': s.rib(TORSO[k], 117, 128, rib)
    for k in 'RL': s.seam(TORSO[k], [(32, 0), (32, 117)])
    s.poly(TORSO['F'], [(44, 0), (84, 0), (64, 10)], '14151a'); s.poly(TORSO['U'], [(42, 64), (86, 64), (84, 22), (44, 22)], '14151a'); paint(s, TORSO, RL, LL)
    for A in (RL, LL): # the hands stay bare
        for k in 'FRBL': x, y, w, h = A[k]; s.a[(y+110)*S:(y+h)*S, x*S:(x+w)*S] = 0
        x, y, w, h = A['D']; s.a[y*S:(y+h)*S, x*S:(x+w)*S] = 0
    return s
def pocket(s, r, x, y, w, h, col, flap=True, line='000000'): s.poly(r, [(x, y), (x+w, y), (x+w, y+h), (x, y+h)], '000000', True, .30); s.poly(r, [(x, y), (x+w, y), (x+w, y+h-2), (x+w-2, y+h), (x+2, y+h), (x, y+h-2)], col); s.seam(r, [(x, y), (x, y+h), (x+w, y+h), (x+w, y), (x, y)]); flap and (s.poly(r, [(x-1, y-1), (x+w+1, y-1), (x+w+1, y+5), (x+w/2, y+8), (x-1, y+5)], np.clip(hexc(col)*1.06, 0, 255)), s.seam(r, [(x-1, y+5), (x+w/2, y+8), (x+w+1, y+5)]), s.ringo(r, x+w/2, y+5, .9, .9, 'd9dde2'))
def storm(s, T, R, L):
    F, B = T['F'], T['B']; nv = '2b3b52'
    for r in (F, B, T['R'], T['L']): w = r[2]; s.poly(r, [(0, 0), (w, 0), (w, 40), (w/2, 47) if w > 100 else (w, 40), (0, 40)], nv); s.seam(r, [(0, 40), (w/2, 47), (w, 40)] if w > 100 else [(0, 40), (w, 40)], 'f3f6f8'); s.poly(r, [(0, 86), (w, 86), (w, 90), (0, 90)], 'f27a3c')
    s.fill(T['U'], nv); s.poly(T['U'], [(42, 64), (86, 64), (84, 22), (44, 22)], '14151a')
    s.poly(F, [(38, 0), (90, 0), (74, 26), (64, 14), (54, 26)], '3a4d68'); s.poly(F, [(46, 0), (82, 0), (64, 14)], '101218'); s.zip(F, 64, 14, 64, 117, tape='1d2836'); pocket(s, F, 15, 54, 30, 22, 'c0ced9'); pocket(s, F, 83, 54, 30, 22, 'c0ced9'); s.zip(F, 14, 98, 38, 108); s.zip(F, 114, 98, 90, 108); s.text(F, 'PALISADE', 98, 33, 5.2, 'f4f7f9'); s.text(B, 'PALISADE', 64, 28, 13, 'f4f7f9'); s.text(B, 'STREET GOODS  NYC', 64, 66, 5, nv)
    for A in (R, L):
        for k in 'FRBL': s.poly(A[k], [(0, 0), (64, 0), (64, 40), (0, 40)], nv); s.poly(A[k], [(0, 86), (64, 86), (64, 90), (0, 90)], 'f27a3c'); s.seam(A[k], [(0, 40), (64, 40)], 'f3f6f8')
        s.fill(A['U'], nv)
def chevron(s, T, R, L):
    F, B = T['F'], T['B']; cr, bk = 'efe4d2', '1c1a20'
    for r, u in ((F, 1), (B, 1)):
        for d, c in ((0, cr), (13, bk)): s.poly(r, [(0, 38+d), (64, 66+d), (128, 38+d), (128, 49+d), (64, 77+d), (0, 49+d)], c)
    for r in (T['R'], T['L']):
        for d, c in ((0, cr), (13, bk)): s.poly(r, [(0, 38+d), (64, 38+d), (64, 49+d), (0, 49+d)], c)
    s.poly(F, [(40, 0), (88, 0), (88, 8), (64, 18), (40, 8)], bk); s.poly(F, [(47, 0), (81, 0), (64, 12)], '0f0f12'); s.zip(F, 64, 14, 64, 117); s.zip(F, 18, 92, 34, 106); s.zip(F, 110, 92, 94, 106); s.text(F, 'PALISADE', 98, 30, 5.4, cr); s.text(B, 'PALISADE', 64, 24, 12, cr)
    for A in (R, L):
        for k in 'FRBL':
            for d, c in ((0, cr), (13, bk)): s.poly(A[k], [(0, 38+d), (64, 38+d), (64, 49+d), (0, 49+d)], c)
def varsity(s, T, R, L):
    F, B = T['F'], T['B']; cr = 'eadfca'
    for r in (F, B, T['R'], T['L']): w = r[2]; s.line(r, [(0, 120.5), (w, 120.5)], cr, 1.8); s.line(r, [(0, 124.5), (w, 124.5)], cr, 1.8)
    s.poly(F, [(40, 0), (88, 0), (86, 7), (64, 15), (42, 7)], cr); s.poly(F, [(46, 0), (82, 0), (64, 11)], '0f1513'); s.line(F, [(64, 13), (64, 117)], '000000', 1.4, None, .5)
    for i in range(6): s.ringo(F, 67.5, 24+i*17, 1.2, 2.2, cr)
    s.text(F, 'P', 96, 43, 34, '0f2a25', 'Gelasio:bold'); s.text(F, 'P', 95, 42, 34, cr, 'Gelasio:bold')
    s.text(F, '87', 33, 42, 15, cr, 'Jost:Bold'); s.zip(F, 16, 90, 30, 106, tape='17332e'); s.zip(F, 112, 90, 98, 106, tape='17332e'); a = np.linspace(-1, 1, 7)
    for i, c in enumerate('PALISADE'): t = (i-3)/3; s.text(B, c, 64+t*39, 46-9*(1-t*t), 15.5, cr, turn=-t*14, track=0)
    s.text(B, 'NEW YORK', 64, 70, 8, cr); s.line(B, [(26, 82), (102, 82)], cr, 1.2)
    for A in (R, L):
        for k in 'FRBL': s.line(A[k], [(0, 102.5), (64, 102.5)], cr, 1.6); s.line(A[k], [(0, 106.5), (64, 106.5)], cr, 1.6)
        s.fill(A['U'], '26554c'); s.poly(A['R' if A is R else 'L'], [(20, 30), (44, 30), (44, 54), (32, 60), (20, 54)], '26554c'); s.text(A['R' if A is R else 'L'], 'P', 32, 43, 17, cr, 'Gelasio:bold')
def bomber(s, T, R, L):
    F, B = T['F'], T['B']; og = 'f08a3c'
    s.poly(F, [(40, 0), (88, 0), (86, 8), (64, 17), (42, 8)], '15161f'); s.poly(F, [(48, 0), (80, 0), (64, 11)], og); s.zip(F, 64, 14, 64, 117, teeth='e9b46a'); s.seam(F, [(0, 30), (52, 22)]); s.seam(F, [(128, 30), (76, 22)])
    for u, v in ((16, 36), (112, 92)): s.poly(F, [(u, 78), (v, 100), (v+(3 if u < 64 else -3), 97), (u+(3 if u < 64 else -3), 75)], '15161f'); s.seam(F, [(u, 78), (v, 100)])
    s.text(F, 'PALISADE', 98, 44, 5.4, 'e9b46a')
    for y in range(46, 98): t = (y-46)/52; w = math.sqrt(max(0, 1-((y-70)/27)**2))*27 if y < 97 else 0; (y < 74 or y % 6 < 4) and w > 0 and s.line(B, [(64-w, y), (64+w, y)], '%02x%02x%02x' % (int(244-30*t), int(170-95*t), int(80-10*t)), 1.3) # an evening sun
    g = np.random.default_rng(5); x = 26
    while x < 102: w = g.integers(4, 9); h = 14+26*math.exp(-((x-64)/20)**2)*g.uniform(.6, 1.1); s.poly(B, [(x, 98), (x, 98-h), (x+w, 98-h), (x+w, 98)], '14151f'); [s.line(B, [(x+1.4+2*i, 98-h+3+4*j), (x+2.2+2*i, 98-h+3+4*j)], 'e9b46a', .8) for i in range(int(w/2)-1) for j in range(int(h/5)) if g.random() < .45]; x += w
    s.line(B, [(64, 46), (64, 62)], '14151f', 1.); s.text(B, 'PALISADE', 64, 30, 11, 'e9b46a'); s.text(B, 'AFTER DARK', 64, 106, 6, 'e9b46a')
    P = L['L']; pocket(s, P, 18, 26, 28, 26, '2a2c3c', False); s.zip(P, 20, 31, 44, 31, teeth='e9b46a')
def trousers(n, col, paint, shoe):
    s = Sheet(n)
    for k in 'FRBLD': s.fill(TORSO[k], col)
    s.fill(TORSO['U'], col); s.a[8*S:(74+76)*S, :] = 0; s.im[8*S:(74+76)*S, :] = 0 # shirts show above the belt
    for A in (RL, LL):
        for r in A.values(): s.fill(r, col)
    for k in 'FRBL':
        r = TORSO[k]; w = r[2]; s.poly(r, [(0, 78), (w, 78), (w, 88), (0, 88)], np.clip(hexc(col)*.84, 0, 255)); s.seam(r, [(0, 88), (w, 88)]); [s.poly(r, [(x, 76), (x+4, 76), (x+4, 90), (x, 90)], np.clip(hexc(col)*1.1, 0, 255)) for x in range(8, w-4, 28)]
    paint(s, TORSO, RL, LL); up, ac, so = shoe
    for A in (RL, LL): # shoes
        for k in 'FRBL':
            r = A[k]; s.poly(r, [(0, 109), (64, 109), (64, 128), (0, 128)], '000000', False, .5); s.poly(r, [(0, 111), (64, 111), (64, 122), (0, 122)], up); s.poly(r, [(0, 121.5), (64, 121.5), (64, 128), (0, 128)], so); s.line(r, [(0, 121.5), (64, 121.5)], '000000', .5, None, .4)
            if k == 'F': [s.line(r, [(22, y), (42, y)], ac, 1.3) for y in (112.5, 115.5, 118.5)]
            elif k != 'B' and ac != so: s.poly(r, [(24, 122), (32, 111), (40, 111), (32, 122)], ac)
        s.fill(A['D'], so)
    return s
def cargo(s, T, R, L):
    s.ringo(T['F'], 64, 83, 1.5, 2, '3a3226'); s.seam(T['F'], [(64, 88), (64, 128)], stitch='7d6540'); s.seam(T['F'], [(8, 92), (28, 112)], stitch='7d6540'); s.seam(T['F'], [(120, 92), (100, 112)], stitch='7d6540')
    for A, o in ((R, 'R'), (L, 'L')):
        r = A[o]; s.seam(r, [(32, 0), (32, 128)], stitch='7d6540'); pocket(s, r, 14, 40, 36, 36, 'b8996f'); s.text(r, 'PALISADE', 32, 66, 5, '4a3c26')
        for k in 'F': s.seam(A[k], [(6, 62), (32, 58), (58, 62)], stitch='7d6540'); s.seam(A[k], [(6, 84), (32, 88), (58, 84)], stitch='7d6540')
        for k in 'FRBL': s.rib(A[k], 101, 110, '97804f')
def suit(s, T, R, L):
    s.seam(T['F'], [(64, 88), (64, 128)]); s.seam(T['F'], [(14, 90), (26, 118)]); s.seam(T['F'], [(114, 90), (102, 118)]); s.seam(T['B'], [(64, 88), (64, 128)]); [s.poly(T['B'], [(x, 100), (x+26, 100), (x+26, 102), (x, 102)], '1b1e24') for x in (20, 82)]
    for A in (R, L):
        for k in 'FB': s.line(A[k], [(32, 0), (32, 126)], 'ffffff', .8, None, .16); s.line(A[k], [(33, 0), (33, 126)], '000000', .8, None, .3)
        for k in 'FRBL': [s.line(A[k], [(x, 0), (x, 128)], 'aab3c4', .35, None, .28) for x in range(4, 64, 8)]; s.seam(A[k], [(0, 105), (64, 105)])
    for k in 'FRBL': [s.line(T[k], [(x, 89), (x, 128)], 'aab3c4', .35, None, .28) for x in range(4, T[k][2], 8)]
def denim(s, T, R, L):
    o = 'd99a4a'; s.ringo(T['F'], 64, 83, 1.5, 2, 'c98a4a'); s.seam(T['F'], [(64, 88), (64, 128)], stitch=o); s.line(T['F'], [(70, 88), (70, 116), (64, 124)], o, .5, 1.1); a = np.linspace(0, math.pi/2, 9)
    for u, d in ((8, 1), (120, -1)): P = np.stack([u+d*26*np.sin(a), 90+20*(1-np.cos(a))], 1); s.seam(T['F'], P[::-1], stitch=o)
    for A, k in ((R, 'R'), (L, 'L')): s.seam(A[k], [(32, 0), (32, 128)], stitch=o)
    for x in (16, 80): r = T['B']; P = [(x, 96), (x+32, 96), (x+32, 120), (x+16, 127), (x, 120), (x, 96)]; s.poly(r, P, '3a5076'); s.line(r, P, o, .5, 1.1); s.line(r, [(x+3, 108), (x+16, 114), (x+29, 108)], o, .6)
    s.poly(T['B'], [(86, 78), (106, 78), (106, 89), (86, 89)], 'a8713d'); s.text(T['B'], 'PLSD', 96, 83.5, 4.4, '3a2413')
    for A in (R, L):
        r = A['F']; q = np.zeros((r[3]*S, r[2]*S), np.float32); cv2.ellipse(q, (32*S, 58*S), (17*S, 44*S), 0, 0, 360, 1., -1); q = cv2.GaussianBlur(q, (0, 0), 7*S)[..., None]*.42; p = s.im[r[1]*S:(r[1]+r[3])*S, r[0]*S:(r[0]+r[2])*S]; p[:] = p*(1-q)+hexc('8fa6c6')*q
        for y in (54, 58, 63): s.line(r, [(10, y), (32, y+2), (54, y-1)], 'c9d6e6', .5, None, .4)
        for k in 'FRBL': s.poly(A[k], [(0, 100), (64, 100), (64, 109), (0, 109)], '6b83a8'); s.line(A[k], [(0, 100.5), (64, 100.5)], o, .5, 1.1); s.seam(A[k], [(0, 109), (64, 109)])
def hood(s, T, col, inner='0f1013', cord='e9e6de'): # a hood lying on the back, the neck, two cords, a kangaroo pocket
    F, B, U = T['F'], T['B'], T['U']; dk = np.clip(hexc(col)*.86, 0, 255); s.poly(F, [(34, 0), (94, 0), (78, 17), (64, 24), (50, 17)], dk); s.poly(F, [(44, 0), (84, 0), (64, 19)], inner); s.seam(F, [(34, 0), (50, 17), (64, 24), (78, 17), (94, 0)]); s.poly(U, [(30, 64), (98, 64), (94, 16), (34, 16)], dk); s.poly(U, [(42, 64), (86, 64), (82, 26), (46, 26)], inner)
    a = np.linspace(0, math.pi, 17); s.poly(B, np.concatenate([[[30, 0]], np.stack([64-34*np.cos(a), 22*np.sin(a)], 1), [[98, 0]]]), dk); s.seam(B, np.stack([64-34*np.cos(a), 22*np.sin(a)], 1))
    for x, L in ((55, 27), (73, 24)): s.line(F, [(x, 17), (x-(1 if x < 64 else -1), 17+L)], cord, 1.2); s.poly(F, [(x-2, 17+L), (x+1, 17+L), (x+1, 21+L), (x-2, 21+L)], 'b9bdc4')
    q = [(30, 113), (24, 100), (40, 80), (88, 80), (104, 100), (98, 113)]; s.poly(F, q, np.clip(hexc(col)*.93, 0, 255)); s.seam(F, q+[q[0]])
def arc(s, r, t, cx, cy, W, lift, size, col, fam='Jost:Bold', turn=14):
    n = len(t); [s.text(r, c, cx+(2*i/(n-1)-1)*W, cy-lift*(1-(2*i/(n-1)-1)**2), size, col, fam, turn=-(2*i/(n-1)-1)*turn, track=0) for i, c in enumerate(t) if c != ' ']
def marl(s, T, R, L): # grey melange: fine flecks
    g = np.random.default_rng(9); n = cv2.GaussianBlur(g.normal(0, 1, s.a.shape).astype(np.float32), (0, 0), 2.2)*2.6; s.im *= (1+.085*n*(s.a > 0))[..., None]; hood(s, T, 'a9adb3', '4d5157', 'f3f1ea'); arc(s, T['F'], 'PALISADE', 64, 58, 34, 7, 13.5, '1b3a63'); s.text(T['F'], 'NEW YORK 87', 64, 68, 6.2, 'd2452f'); arc(s, T['B'], 'PALISADE', 64, 56, 44, 10, 18, '1b3a63'); s.text(T['B'], 'STREET GOODS', 64, 70, 8, 'd2452f')
def cliffs(s, T, R, L): # a tee: cliffs over the river at dusk, a bridge
    F, B = T['F'], T['B']; a = np.linspace(0, math.pi, 13); s.poly(F, np.stack([64-17*np.cos(a), 9*np.sin(a)], 1), 'd9d4c8'); s.poly(F, np.stack([64-14*np.cos(a), 6.5*np.sin(a)], 1), '1a1a1e'); x0, x1, y0, y1 = 28, 100, 30, 84
    for y in np.arange(y0, y1, .5): t = (y-y0)/(y1-y0); c = [(38, 44, 92), (206, 84, 96), (246, 176, 92)]; q = t*2; k = min(int(q), 1); m = [c[k][i]+(c[k+1][i]-c[k][i])*(q-k) for i in range(3)]; s.line(F, [(x0, y), (x1, y)], '%02x%02x%02x' % tuple(int(v) for v in m), .8)
    s.ringo(F, 76, 57, 2.6, 5.4, 'ffe2a4'); g = np.random.default_rng(2); P = [(x0, y1)]; h = 60
    for x in np.arange(x0, 72, 2.2): h = np.clip(h+g.uniform(-3.4, 3.8), 46, 66); P += [(x, h), (x+1.6, h+g.uniform(-1, 1))]
    s.poly(F, P+[(74, y1)], '1b2136'); s.poly(F, [(x0, 76), (x1, 76), (x1, y1), (x0, y1)], '26406b'); [s.line(F, [(u, v), (u+w, v)], 'f3b26a', .6, None, .7) for u, v, w in ((66, 78, 18), (72, 80, 12), (60, 82, 20))]
    for x in (62, 92): s.line(F, [(x, 48), (x, 77)], '10131f', 1.5)
    u = np.linspace(-1, 1, 15); s.line(F, np.stack([77+15*u, 66-17*u*u*-1-17], 1), '10131f', .7); s.line(F, [(54, 70), (x1, 70)], '10131f', 1.3); [s.line(F, [(77+15*q, 70), (77+15*q, 49+17*q*q*1)], '10131f', .35) for q in u]
    s.text(F, 'PALISADE', 64, 94, 11, '1b2136'); s.text(F, 'VIEW FROM THE OTHER SIDE', 64, 103, 4.4, 'd2452f'); s.text(B, 'PALISADE', 64, 18, 8, '1b2136')
    for A in (R, L): # short sleeves
        for k in 'FRBL': x, y, w, h = A[k]; s.seam(A[k], [(0, 52), (64, 52)]); s.a[(y+56)*S:(y+h)*S, x*S:(x+w)*S] = 0
def puffer(s, T, R, L):
    for r in [T[k] for k in 'FRBL']+[A[k] for A in (R, L) for k in 'FRBL']:
        x, y, w, h = r; lim = 117 if h == 128 and r in [T[k] for k in 'FRBL'] else 99
        for i, v in enumerate(np.arange(0, lim, 16.5)):
            for q in np.arange(0, 16, .5): t = q/16; k = .55+.9*math.sin(math.pi*min(1, t*1.02))**.55*(1-.45*t); (v+q < lim) and s.line(r, [(0, v+q), (w, v+q)], 'ffffff' if k > 1 else '000000', .8, None, min(.15, abs(k-1)*.27))
            s.line(r, [(0, v), (w, v)], '000000', .7, None, .6)
    F, B = T['F'], T['B']; s.poly(F, [(38, 0), (90, 0), (90, 10), (38, 10)], '1c1d22'); s.poly(F, [(52, 0), (76, 0), (76, 8), (52, 8)], '0c0c0e'); s.zip(F, 64, 4, 64, 117, teeth='f08a3c'); s.poly(F, [(82, 36), (108, 36), (108, 46), (82, 46)], 'f3efe6'); s.text(F, 'PALISADE', 95, 41, 5, '1c1d22'); s.zip(F, 18, 86, 32, 104); s.zip(F, 110, 86, 96, 104); s.poly(B, [(38, 30), (90, 30), (90, 46), (38, 46)], 'f3efe6'); s.text(B, 'PALISADE', 64, 38, 10, '1c1d22'); P = L['L']; s.poly(P, [(20, 34), (44, 34), (44, 42), (20, 42)], 'f08a3c'); s.text(P, 'NYC 87', 32, 38, 5.2, '1c1d22')
def track(s, T, R, L):
    for A, k in ((R, 'R'), (L, 'L')): s.poly(A[k], [(25, 0), (39, 0), (39, 100), (25, 100)], 'efe4d2'); s.poly(A[k], [(29, 0), (35, 0), (35, 100), (29, 100)], 'd2452f'); s.text(A[k], 'PALISADE', 32, 50, 7.5, 'efe4d2', turn=90) if False else None
    for k, x0, x1 in (('R', 25, 39), ('L', 25, 39)): s.poly(T[k], [(x0, 88), (x1, 88), (x1, 128), (x0, 128)], 'efe4d2'); s.poly(T[k], [(x0+4, 88), (x1-4, 88), (x1-4, 128), (x0+4, 128)], 'd2452f')
    s.line(T['F'], [(58, 88), (55, 104)], 'efe4d2', 1.1); s.line(T['F'], [(70, 88), (74, 102)], 'efe4d2', 1.1); s.seam(T['F'], [(64, 88), (64, 128)]); s.zip(T['F'], 14, 92, 22, 112); s.zip(T['F'], 114, 92, 106, 112); s.text(L['F'], 'P', 40, 12, 15, 'efe4d2', 'Gelasio:bold')
    for A in (R, L):
        for k in 'FRBL': s.rib(A[k], 100, 109, '1a1b20')
# ---- STERLING SAINTS: black, silver, old letters, our own cross of four lancets
BLK = 'UnifrakturCook'
def lcross(k=1.35): # four pointed arms, the lower one longer
    P = []; arm = [(.10, .13), (.155, .34), (.23, .47), (.13, .60), (0, .80)]
    for q in range(4):
        a = q*math.pi/2; c, s_ = math.cos(a), math.sin(a); L = k if q == 2 else 1.; seg = [(-x, y*L if y > .2 else y) for x, y in arm]+[(x, y*L if y > .2 else y) for x, y in arm[-2::-1]]; P += [(x*c+y*s_, x*s_-y*c) for x, y in seg]
    return np.array(P)
def cross(s, r, cx, cy, R, col, edge=None, k=1.35): P = lcross(k); edge and s.poly(r, P*[R*1.28, R*1.22]+[cx, cy], edge); s.poly(r, P*R+[cx, cy], col); s.poly(r, np.array([(0, -.09), (.09, 0), (0, .09), (-.09, 0)])*R+[cx, cy], edge or '14151a')
def roundel(s, r, cx, cy, R, col): s.ringo(r, cx, cy, R, 1.1, col); s.ringo(r, cx, cy, R*.76, .7, col); [cross(s, r, cx+R*.88*math.cos(a), cy+R*.88*math.sin(a), R*.11, col, None, 1.) for a in np.arange(0, 6.28, math.pi/8)]; cross(s, r, cx, cy-R*.08, R*.66, col, None, 1.2)
def sleeves(s, A, col, ys=(22, 46, 70, 90), sz=(11, 9, 7.5, 6)): [cross(s, r, 32, y, z, col) for r in (A['R'], ) for y, z in zip(ys, sz)] if A is RL else [cross(s, A['L'], 32, y, z, col) for y, z in zip(ys, sz)]
def saints(ink, col, zipped=False, cord='c9ccd2'):
    def f(s, T, R, L):
        F, B = T['F'], T['B']; hood(s, T, col, '08080a', cord); zipped and s.zip(F, 64, 20, 64, 117); s.text(F, 'Sterling', 64 if not zipped else 34, 46, 17 if not zipped else 11, ink, BLK, track=.02); s.text(F, 'Saints', 64 if not zipped else 95, 62 if not zipped else 46, 17 if not zipped else 11, ink, BLK, track=.02); cross(s, F, 64, 0, 0.01, ink) if zipped else None
        arc(s, B, 'Sterling Saints', 64, 40, 47, 9, 15, ink, BLK, 16); cross(s, B, 64, 72, 27, ink, None, 1.2); s.text(B, 'NEW YORK', 64, 110, 6.5, ink, 'Cinzel:Bold'); sleeves(s, R, ink); sleeves(s, L, ink)
    return f
def rider(s, T, R, L):
    F, B = T['F'], T['B']; si = 'd6d9de'; lt = '34353b'; s.poly(F, [(30, 0), (98, 0), (100, 12), (84, 44), (66, 30), (62, 30), (42, 44), (26, 12)], lt); s.poly(F, [(48, 0), (80, 0), (64, 30)], '0a0a0c'); s.seam(F, [(26, 12), (42, 44), (62, 30)]); s.seam(F, [(100, 12), (84, 44), (66, 30)]); s.zip(F, 82, 44, 66, 117, teeth=si); s.zip(F, 18, 60, 36, 72, teeth=si); s.zip(F, 14, 88, 34, 100, teeth=si); s.zip(F, 112, 88, 96, 100, teeth=si); s.poly(F, [(0, 106), (128, 106), (128, 115), (0, 115)], '26272c'); s.poly(F, [(58, 104), (72, 104), (72, 117), (58, 117)], si); s.poly(F, [(61, 107), (69, 107), (69, 114), (61, 114)], '26272c')
    for x in range(6, 40, 6): [s.ringo(F, v, 7+abs(x-22)*.05, 1.1, 1.8, si) for v in (x-2, 130-x)]
    cross(s, F, 26, 44, 9, si, '101114'); s.poly(B, [(10, 14), (118, 14), (118, 17), (10, 17)], lt); arc(s, B, 'Sterling Saints', 64, 40, 45, 7, 14, si, BLK, 13); cross(s, B, 64, 72, 27, si, '0c0c0e', 1.25); s.poly(B, [(0, 106), (128, 106), (128, 115), (0, 115)], '26272c')
    for A, o in ((R, 'R'), (L, 'L')): cross(s, A[o], 32, 30, 12, si, '0c0c0e'); s.zip(A['F'], 46, 78, 46, 99, teeth=si); [s.ringo(A['U'], x, y, 1.1, 1.8, si) for x in range(8, 60, 8) for y in range(8, 60, 8)]; s.line(A[o], [(0, 62), (64, 62)], '000000', .8, None, .5); s.line(A[o], [(0, 72), (64, 72)], '000000', .8, None, .5)
def chapel(s, T, R, L):
    F, B = T['F'], T['B']; k = '15151a'; a = np.linspace(0, math.pi, 13); s.poly(F, np.stack([64-17*np.cos(a), 9*np.sin(a)], 1), 'cfc6b2'); s.poly(F, np.stack([64-14*np.cos(a), 6.5*np.sin(a)], 1), '121216'); s.text(F, 'Sterling Saints', 64, 34, 14, k, BLK, track=.02); roundel(s, F, 64, 70, 24, k); arc(s, B, 'Sterling Saints', 64, 36, 47, 9, 15.5, k, BLK, 16); cross(s, B, 64, 72, 29, k, None, 1.2); sleeves(s, R, k); sleeves(s, L, k)
def patches(ink, stitch, leather='141418'): # denim with crosses of leather
    def f(s, T, R, L):
        denim(s, T, R, L) if stitch == 'd99a4a' else (s.seam(T['F'], [(64, 88), (64, 128)], stitch=stitch), s.seam(T['F'], [(34, 90), (10, 108)], stitch=stitch), s.seam(T['F'], [(94, 90), (118, 108)], stitch=stitch))
        for A in (R, L):
            sd = 1 if A is R else -1; [cross(s, A['F'], 32+sd*dx, y, z, leather, ink) for dx, y, z in ((-9, 24, 13), (11, 60, 10), (-4, 88, 8))]; o = 'R' if A is R else 'L'; [cross(s, A[o], 32+sd*dx, y, z, leather, ink) for dx, y, z in ((6, 14, 9), (-6, 44, 14), (8, 80, 9))]; [cross(s, A['B'], 32-sd*dx, y, z, leather, ink) for dx, y, z in ((8, 34, 12), (-8, 74, 9))]
        if stitch == 'd99a4a': s.poly(T['B'], [(86, 78), (106, 78), (106, 89), (86, 89)], leather); cross(s, T['B'], 96, 83.5, 4, ink, None, 1.)
        for x in (32, 96): r = T['B']; cross(s, r, x, 108, 10, leather, ink)
        s.text(T['B'], 'Sterling Saints', 64, 94, 8, ink, BLK, track=.02)
    return f
def nightcargo(s, T, R, L):
    si = 'c9ccd2'; s.seam(T['F'], [(64, 88), (64, 128)], stitch='5a5c64'); s.zip(T['F'], 12, 92, 26, 110, teeth=si); s.zip(T['F'], 116, 92, 102, 110, teeth=si); s.poly(T['F'], [(57, 78), (71, 78), (71, 88), (57, 88)], si); cross(s, T['F'], 64, 83, 3.6, '14151a', None, 1.)
    for A, o in ((R, 'R'), (L, 'L')):
        r = A[o]; pocket(s, r, 13, 38, 38, 38, '26272d'); cross(s, r, 32, 60, 10, si); s.zip(r, 16, 34, 48, 34, teeth=si); s.zip(A['F'], 12, 62, 52, 56, teeth=si); s.seam(A['F'], [(6, 88), (32, 92), (58, 88)], stitch='5a5c64'); s.text(A['B'], 'Saints', 32, 30, 12, si, BLK, track=.02)
PAL = {'look_1_1': lambda: shirt(1, 'c0ced9', 'c0ced9', '2b3b52', '2b3b52', storm), 'look_1_2': lambda: shirt(2, '842f43', '842f43', '1c1a20', '1c1a20', chevron), 'look_1_3': lambda: shirt(3, '26554c', 'e6dac4', '26554c', '26554c', varsity), 'look_1_4': lambda: shirt(4, '222432', '222432', '15161f', '15161f', bomber),
    'look_2_1': lambda: trousers(5, 'af9268', cargo, ('f1ede4', 'e0603f', 'e9e4da')), 'look_2_2': lambda: trousers(6, '3a3e4a', suit, ('17181c', '101114', '101114')), 'look_2_3': lambda: trousers(7, '3f5a86', denim, ('e0603f', 'f1ede4', 'f1ede4')),
    'look_1_5': lambda: shirt(8, 'a9adb3', 'a9adb3', '8e9299', '8e9299', marl), 'look_1_6': lambda: shirt(9, 'ece7da', 'ece7da', 'ece7da', 'ddd7c8', cliffs), 'look_1_7': lambda: shirt(10, '1f2026', '1f2026', '15161a', '15161a', puffer), 'look_2_4': lambda: trousers(11, '25262c', track, ('25262c', 'efe4d2', 'efe4d2'))}
STS = {'relic_knit': lambda: shirt(12, '1b1c20', '1b1c20', '121317', '121317', saints('e4e6ea', '1b1c20')), 'relic_jacket': lambda: shirt(13, '222328', '222328', '18191d', '222328', rider), 'relic_ivory': lambda: shirt(14, 'e9e0cc', 'e9e0cc', 'd8cdb4', 'd8cdb4', chapel), 'relic_scarlet': lambda: shirt(15, '7d1620', '7d1620', '160e10', '160e10', saints('101013', '7d1620', True, '101013')),
    'relic_jeans': lambda: trousers(16, '2b2d33', patches('c9ccd2', '8a8d95'), ('1b1c20', 'c9ccd2', 'e6e4dc')), 'relic_trouser': lambda: trousers(17, '1f2025', nightcargo, ('17181c', '17181c', '0f1013')), 'relic_wash': lambda: trousers(18, '7d97bb', patches('e8e6de', 'd99a4a'), ('1b1c20', 'c9ccd2', 'e6e4dc'))}
ALL = {**PAL, **STS}
if __name__ == '__main__':
    out = sys.argv[1]; os.makedirs(out, exist_ok=True); v = []
    for n, f in ALL.items(): q = f().save(f'{out}/{n}.png'); a = q[..., 3:]/255.; v.append((q[..., :3]*a+np.array([120, 160, 120])*(1-a)).astype(np.uint8))
    while len(v) % 6: v.append(np.full_like(v[0], 120))
    cv2.imwrite(f'{out}/sheet.png', np.vstack([np.hstack(v[i:i+6]) for i in range(0, len(v), 6)])[..., ::-1])
