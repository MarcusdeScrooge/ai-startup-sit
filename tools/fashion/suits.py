"""Suits of CARDINAL & CROWE and of the people of the story (R144): classic shirt and trouser pictures, 585 x 559, drawn by code, all our own.
python3 suits.py OUTDIR [--sheet]   (--sheet: every suit on a plain figure from the front and from the back, to be looked at before an upload)"""
import sys, os, math, numpy as np, cv2
sys.path[:0] = [os.path.dirname(os.path.abspath(__file__))]
_a, sys.argv = sys.argv, sys.argv[:1]
from clothes import Sheet, TORSO, RL, LL, hexc, S, W, H
sys.argv = _a
pi = math.pi
def tone(c, k): return np.clip(hexc(c)*k if isinstance(c, str) else c*k, 0, 255)
def light(s, r, pts, k, blur=0): # a lighter or darker field, soft when asked
    x, y, w, h = r; m = np.zeros((h*S, w*S), np.uint8); cv2.fillPoly(m, [np.round(np.array(pts, np.float32)*S*16).astype(np.int32)], 255, cv2.LINE_AA, 4); m = cv2.GaussianBlur(m, (0, 0), blur*S) if blur else m
    q = s.im[y*S:(y+h)*S, x*S:(x+w)*S]; q[:] = np.clip(q*(1+(k-1)*(m/255.)[..., None]), 0, 255)
def pattern(s, r, kind, col, k):
    x, y, w, h = r
    if kind == 'stripe': [s.line(r, [(u, 0), (u, h)], col, .45, None, k) for u in np.arange(4, w, 8)]
    elif kind == 'wide': [s.line(r, [(u, 0), (u, h)], col, .8, None, k) for u in np.arange(6, w, 11.6)]
    elif kind == 'check':
        [s.line(r, [(u, 0), (u, h)], col, .6, None, k) for u in np.arange(8, w, 16)]; [s.line(r, [(0, v), (w, v)], col, .6, None, k) for v in np.arange(6, h, 16)]
        [s.line(r, [(u, 0), (u, h)], '000000', .6, None, .2) for u in np.arange(6.6, w, 16)]; [s.line(r, [(0, v), (w, v)], '000000', .6, None, .2) for v in np.arange(4.6, h, 16)]
    elif kind == 'damask': # scrolls and leaves, mirrored about the middle of the panel
        def scroll(cx, cy, R, a0, sg, t=.75):
            a = np.linspace(0, 4.4, 34); q = R*np.exp(-.42*a); P = np.stack([cx+q*np.cos(a0+sg*a), cy+q*np.sin(a0+sg*a)], 1); s.line(r, P, col, t, None, k); return P
        def leaf(cx, cy, a, L): c, d = math.cos(a), math.sin(a); s.poly(r, [(cx, cy), (cx+c*L*.5-d*L*.24, cy+d*L*.5+c*L*.24), (cx+c*L, cy+d*L), (cx+c*L*.5+d*L*.24, cy+d*L*.5-c*L*.24)], col, False, k)
        n = max(1, round(w/32)); st = w/n
        for i in range(n):
            for j in range(int(h/32)+1):
                cx, cy = st*(i+.5), 16+32*j
                for m in (-1, 1): scroll(cx+m*6.4, cy-4, 6.2, pi/2 if m > 0 else pi/2, m); scroll(cx+m*5.6, cy+9, 4.6, -pi/2, -m, .6); leaf(cx+m*1.5, cy-1, -pi/2+m*.75, 7.5); leaf(cx+m*1.2, cy+4, pi/2-m*.7, 6.)
                leaf(cx, cy-4, -pi/2, 9.5); leaf(cx, cy+4, pi/2, 7.5); s.ringo(r, cx, cy, 1.5, 1.1, col)
def limbs(): return ((RL, 'R'), (LL, 'L'))
def jacket(n, col, shirt='f2f1ec', tie=None, lap=None, satin=False, db=False, peak=False, shawl=False, pat=None, square=None, btn='1a1b1f', vest=None, chain=None, bow=None, open_=False, extra=None, cuff=True, sq2=None):
    s = Sheet(n); F, B, U = TORSO['F'], TORSO['B'], TORSO['U']; lap_ = lap or col
    for k, r in TORSO.items(): s.fill(r, col, .22)
    for A, _ in limbs():
        for k, r in A.items(): s.fill(r, col, .22)
    if pat:
        for r in [TORSO[k] for k in 'FRBLU']+[A[k] for A, _ in limbs() for k in 'FRBLU']: pattern(s, r, *pat)
    # the body: shoulders lighter, the waist drawn in, the sides darker
    for r in (F, B): light(s, r, [(0, 0), (128, 0), (128, 14), (0, 14)], 1.12, 5); light(s, r, [(0, 46), (13, 72), (0, 104)], .72, 5); light(s, r, [(128, 46), (115, 72), (128, 104)], .72, 5)
    mid = 64+(9 if db else 0); vb = 60 if db else 74; vb = 62 if vest else vb; top = 15 # V of the shirt
    s.poly(F, [(64-top-1, 0), (64+top+1, 0), (64+4, vb), (64, vb+3), (64-4, vb)], vest or shirt)
    if vest: # a waistcoat with five buttons, the shirt above it
        light(s, F, [(64-top, 0), (64+top, 0), (64, 62)], 1., 0); s.poly(F, [(64-top-1, 0), (64+top+1, 0), (64, 40)], shirt); s.line(F, [(64-top, 0), (64, 40), (64+top, 0)], '000000', 1., None, .45); [s.ringo(F, 64, y, .9, 1.4, btn) for y in (45, 52, 59)]
    light(s, F, [(64-top-1, 0), (64-top+5, 0), (64-1, vb), (64-5, vb)], .74, 1.6); light(s, F, [(64+top+1, 0), (64+top-5, 0), (64+1, vb), (64+5, vb)], .74, 1.6)
    if open_: # no tie: the collar stands open
        sk = tone(shirt, .55); s.poly(F, [(54, 0), (74, 0), (64, 21)], 'c9a07c'); s.line(F, [(64, 21), (64, vb)], '000000', .8, None, .35); [s.ringo(F, 64, y, .55, 1.0, 'ffffff' if hexc(shirt).mean() < 120 else 'b9b5aa') for y in (30, 42, 54)]
        s.poly(F, [(50, 0), (55, 0), (63, 20), (57, 25)], tone(shirt, 1.10)); s.poly(F, [(78, 0), (73, 0), (65, 20), (71, 25)], tone(shirt, 1.10)); s.line(F, [(50, 0), (57, 25), (63, 20)], '000000', .6, None, .4); s.line(F, [(78, 0), (71, 25), (65, 20)], '000000', .6, None, .4)
    else:
        if tie: s.poly(F, [(60.4, 9), (67.6, 9), (69.4, vb-6), (64, vb+4), (58.6, vb-6)], tie); light(s, F, [(64.5, 9), (67.6, 9), (69.4, vb-6), (64.5, vb+3)], .78, 1.2); [s.line(F, [(58, y+5), (70, y-3)], 'ffffff', .8, None, .20) for y in range(18, vb, 7)]; s.poly(F, [(58.6, 1), (69.4, 1), (67.4, 9.6), (60.6, 9.6)], tone(tie, 1.18)); s.line(F, [(60.6, 9.6), (67.4, 9.6)], '000000', .8, None, .5)
        s.poly(F, [(50, 0), (59, 0), (61, 4), (54, 12)], tone(shirt, 1.05)); s.poly(F, [(78, 0), (69, 0), (67, 4), (74, 12)], tone(shirt, 1.05)); s.line(F, [(50, 0), (54, 12), (61, 4)], '000000', .6, None, .35); s.line(F, [(78, 0), (74, 12), (67, 4)], '000000', .6, None, .35)
        if bow:
            for m in (-1, 1): s.poly(F, [(64, 5.5), (64+m*10, 1), (64+m*11.5, 5.5), (64+m*10, 11), (64, 7.5)], bow); s.line(F, [(64+m*2, 6.4), (64+m*9, 4)], 'ffffff', .5, None, .25); s.line(F, [(64+m*2, 7), (64+m*9, 9)], '000000', .5, None, .4)
            s.poly(F, [(62, 4), (66, 4), (66, 9), (62, 9)], tone(bow, 1.3)); [s.ringo(F, 64, y, .7, 1.2, 'e7c56a' if satin == 'gold' else '17181c') for y in (22, 34, 46, 58) if y < vb-6]
    # lapels
    for m in (-1, 1):
        q = lambda x, y, m=m: (64+m*x, y)
        if shawl: P = [q(top, 0), q(top+7, 0), q(top+11, 14), q(top+10.5, 30), q(top+4, 52), q(1 if not db else 6, vb+6), q(0, vb)]
        elif peak or db: P = [q(top, 0), q(top+7, 0), q(top+9.5, 13), q(top+17.5, 11.5), q(top+13, 27), q(4, vb+4), q(0, vb)]
        else: P = [q(top, 0), q(top+7, 0), q(top+8.5, 14), q(top+4.2, 17.5), q(top+11, 19.5), q(top+9, 33), q(2, vb+5), q(0, vb)]
        light(s, F, np.array(P)+[m*1.6, 2.4], .55, 1.6); s.poly(F, P, lap_); light(s, F, P, 1.16 if not lap else 1., 0)
        if pat and not lap: [s.line(F, [q(top+u, 0), q(u*.35+1, vb-2)], pat[1], .45, None, pat[2]*.8) for u in (2, 6)] if pat[0] in ('stripe', 'wide') else None
        if satin or lap: s.line(F, [q(top+4, 2), q(top+5, 24), q(5, vb-6)], 'ffffff', 2.6, None, .13); s.line(F, [q(top+7, 5), q(top+8, 24), q(8, vb-8)], 'ffffff', 1., None, .10)
        s.line(F, P, '000000', .7, None, .5); s.line(F, np.array(P[1:-2])+[-m*.9, .5], 'ffffff', .4, None, .22)
        if not (shawl or peak or db): s.line(F, [q(top+8.5, 14), q(top-3, 11)], '000000', .7, None, .45)
        elif not shawl: s.line(F, [q(top+9.5, 13), q(top-2, 9)], '000000', .7, None, .45)
    # front edge, buttons, pockets
    if db:
        s.line(F, [(mid+2, vb+4), (mid+2, 128)], '000000', .9, None, .55); s.line(F, [(mid+3, vb+5), (mid+3, 128)], 'ffffff', .4, None, .16)
        for y in (vb+9, vb+24, vb+39):
            for x in (64-11, 64+4): s.ringo(F, x, y, 1.3, 2.6, btn); s.line(F, [(x-1, y-1), (x+.3, y-1.2)], 'ffffff', .6, None, .55); s.line(F, [(x-1.6, y+2.4), (x+1.6, y+2.4)], '000000', .6, None, .4)
    else:
        s.line(F, [(64, vb+4), (64.5, 104), (68, 118), (74, 128)], '000000', .9, None, .6); s.line(F, [(64, 104), (60, 118), (54, 128)], '000000', .7, None, .4); light(s, F, [(64.5, 106), (72, 128), (56, 128)], .5, .8)
        for y in ((vb+9, vb+24) if not shawl else (vb+9,)): s.ringo(F, 62.5, y, 1.2, 2.4, btn); s.line(F, [(61.6, y-1), (63, y-1.2)], 'ffffff', .6, None, .5)
    for x in (17, 87): s.poly(F, [(x, 91), (x+24, 90 if x < 64 else 92), (x+24, 97), (x, 98)], tone(col, .92)); s.line(F, [(x, 91), (x+24, 91)], '000000', .8, None, .55); s.line(F, [(x, 98), (x+24, 97.4), (x+24, 91)], '000000', .6, None, .4)
    s.line(F, [(87, 41), (105, 39)], '000000', 1.4, None, .55)
    if square: s.poly(F, [(88.5, 40.6), (90, 34.5), (93.5, 38), (96.4, 32.6), (99.4, 37), (102.8, 34.4), (104, 39.2)], square); s.line(F, [(93.5, 38), (94.5, 40.4)], '000000', .5, None, .35); s.line(F, [(99.4, 37), (99, 40)], '000000', .5, None, .35)
    for x, d in ((34, 1), (94, -1)): s.line(F, [(x, 44), (x+2*d, 70), (x, 89)], '000000', .6, None, .28)
    if chain: s.line(F, [(64, 66-14), (71, 60), (78, 55)], chain, 1., None, 1.); s.line(F, [(64, 53), (56, 60), (50, 56)], chain, 1., None, 1.)
    # back
    s.line(B, [(64, 4), (64, 128)], '000000', .7, None, .4); s.line(B, [(65, 4), (65, 128)], 'ffffff', .4, None, .12); [s.line(B, [(x, 20), (x+4*d, 62), (x+1*d, 128)], '000000', .6, None, .28) for x, d in ((26, 1), (102, -1))]; [s.line(B, [(x, 104), (x, 128)], '000000', 1., None, .55) for x in (34, 94)]
    s.poly(B, [(44, 0), (84, 0), (81, 5.5), (64, 7), (47, 5.5)], lap_); s.line(B, [(44, 0), (47, 5.5), (64, 7), (81, 5.5), (84, 0)], '000000', .7, None, .5)
    s.poly(U, [(42, 64), (86, 64), (84, 20), (44, 20)], shirt); s.line(U, [(42, 64), (44, 20), (84, 20), (86, 64)], '000000', 1.2, None, .5)
    for k in 'RL': r = TORSO[k]; s.line(r, [(32, 6), (32, 128)], '000000', .6, None, .3)
    for A, o in limbs():
        light(s, A['U'], [(0, 0), (64, 0), (64, 64), (0, 64)], 1.1, 0)
        for k in 'FRBL': light(s, A[k], [(0, 0), (64, 0), (64, 9), (0, 9)], 1.12, 3); light(s, A[k], [(0, 50), (64, 58), (64, 63), (0, 55)], .86, 1.6)
        s.line(A['B'], [(32, 0), (32, 104)], '000000', .6, None, .35); [s.ringo(A['B'], 36.5, y, .8, 1.5, btn) for y in (88, 92.5, 97, 101.5)]
        for k in 'FRBL':
            s.line(A[k], [(0, 104), (64, 104)], '000000', 1., None, .6)
            if cuff: s.poly(A[k], [(0, 104.6), (64, 104.6), (64, 110), (0, 110)], shirt); s.line(A[k], [(0, 109.4), (64, 109.4)], '000000', .5, None, .25)
        if cuff: s.ringo(A['B'], 28, 107.4, .9, 1.5, chain or 'd9b45c')
    if extra: extra(s)
    for A, _ in limbs():
        for k in 'FRBL': x, y, w, h = A[k]; s.a[(y+110)*S:(y+h)*S, x*S:(x+w)*S] = 0
        x, y, w, h = A['D']; s.a[y*S:(y+h)*S, x*S:(x+w)*S] = 0
    s.folds = 1+(s.folds-1)*.55; return s
def trousers(n, col, pat=None, side=None, shoe='15161a', sole='0b0b0d', belt='17181c', buckle='c9ccd2', spat=None, boots=False, sidek=2.4):
    s = Sheet(n)
    for k in 'FRBLUD': s.fill(TORSO[k], col, .2)
    s.a[8*S:(74+76)*S, :] = 0; s.im[8*S:(74+76)*S, :] = 0
    for A, _ in limbs():
        for r in A.values(): s.fill(r, col, .24)
    if pat:
        for k in 'FRBL': pattern(s, TORSO[k], *pat); [pattern(s, A[k], *pat) for A, _ in limbs()]
        s.a[8*S:(74+76)*S, :] = 0
    for k in 'FRBL': r = TORSO[k]; w = r[2]; s.poly(r, [(0, 79), (w, 79), (w, 87), (0, 87)], belt); s.line(r, [(0, 80), (w, 80)], 'ffffff', .5, None, .2); s.line(r, [(0, 87.4), (w, 87.4)], '000000', .9, None, .5)
    F, B = TORSO['F'], TORSO['B']
    if buckle: s.poly(F, [(58, 78.4), (70, 78.4), (70, 87.6), (58, 87.6)], buckle); s.poly(F, [(60.4, 80.6), (67.6, 80.6), (67.6, 85.4), (60.4, 85.4)], belt); s.line(F, [(58, 83), (68, 83)], buckle, .8)
    s.line(F, [(64, 88), (64, 128)], '000000', .8, None, .5); [s.line(F, p, '000000', .8, None, .45) for p in ([(15, 90), (25, 116)], [(113, 90), (103, 116)])]; s.line(B, [(64, 88), (64, 128)], '000000', .8, None, .5); [s.poly(B, [(x, 101), (x+26, 101), (x+26, 102.6), (x, 102.6)], '000000', False, .5) for x in (20, 82)]
    for A, o in limbs():
        for k in 'FB': s.line(A[k], [(32, 0), (32, 108)], 'ffffff', 1.1, None, .17); s.line(A[k], [(33.2, 0), (33.2, 108)], '000000', 1.1, None, .34)
        for k in 'FRBL': light(s, A[k], [(0, 52), (64, 58), (64, 64), (0, 58)], .86, 2); light(s, A[k], [(0, 94), (64, 98), (64, 106), (0, 103)], .84, 2)
        if side: [s.poly(A[o], [(32-sidek+d, 0), (32+sidek+d, 0), (32+sidek+d, 110), (32-sidek+d, 110)], side) for d in ((0,) if sidek < 3 else (0,))]; s.line(A[o], [(32-sidek, 0), (32-sidek, 110)], 'ffffff', .5, None, .3)
        y0 = 82 if boots else 110
        for k in 'FRBL':
            r = A[k]; s.poly(r, [(0, y0-1.6), (64, y0-1.6), (64, y0+1), (0, y0+1)], '000000', True, .5); s.poly(r, [(0, y0), (64, y0), (64, 123), (0, 123)], shoe); light(s, r, [(6, 112), (58, 112), (56, 117), (8, 117)], 1.9, 1.6); s.poly(r, [(0, 122.6), (64, 122.6), (64, 128), (0, 128)], sole); s.line(r, [(0, 122.6), (64, 122.6)], 'ffffff', .5, None, .16)
            if boots: s.line(r, [(0, 84), (64, 84)], 'ffffff', .7, None, .2); light(s, r, [(14, 86), (24, 86), (24, 118), (14, 118)], 1.6, 2)
            if spat: s.poly(r, [(0, 110), (64, 110), (64, 116.5), (0, 116.5)], spat); s.line(r, [(0, 116.5), (64, 116.5)], '000000', .6, None, .4)
        if not boots: [s.line(A['F'], [(25, y), (39, y)], '000000', .8, None, .6) for y in (112.6, 115.2)]; s.line(A['F'], [(16, 119.4), (48, 119.4)], '000000', .7, None, .5)
        s.fill(A['D'], sole)
    s.folds = 1+(s.folds-1)*.6; return s
GOLD = 'd8b25a'
def marine(s): # an anchor on the pocket, stripes on the sleeves
    F = TORSO['F']; g = 'e2bd62'; s.ringo(F, 100, 50, 1.5, 1.1, g); s.line(F, [(100, 52), (100, 64)], g, 1.3); s.line(F, [(96, 55), (104, 55)], g, 1.1); a = np.linspace(.25, pi-.25, 9); s.line(F, np.stack([100+6.4*np.cos(a), 57.5+7*np.sin(a)], 1), g, 1.3)
    for A, _ in limbs():
        for k in 'FRBL': [s.line(A[k], [(0, y), (64, y)], g, 1.7) for y in (88, 92.6, 97.2)]
def cyan(s):
    F, B, c = TORSO['F'], TORSO['B'], '38e6e0'
    def glow(r, P): s.line(r, P, c, 4.2, None, .10); s.line(r, P, c, 2.4, None, .22); s.line(r, P, c, 1.0)
    for m in (-1, 1): glow(F, [(64+m*22, 0), (64+m*26, 14), (64+m*25.5, 30), (64+m*19, 52), (64+m*1, 80)]); glow(B, [(64+m*20, 0), (64+m*38, 34), (64+m*30, 128)])
    glow(F, [(64.5, 84), (64.5, 104), (72, 128)]); glow(F, [(17, 91), (41, 90)]); glow(F, [(87, 92), (111, 91)])
    for A, o in limbs(): glow(A[o], [(32, 0), (32, 104)]); [glow(A[k], [(0, 102), (64, 102)]) for k in 'FRBL']
def general(s): # epaulettes, ribbons, a belt across, golden leaves on the collar
    F, B = TORSO['F'], TORSO['B']; g = 'd8b25a'
    for i, row in enumerate((('8a2430', 'e9e2cf', '2d4a7a'), ('2f6b4a', 'd8b25a', '8a2430'), ('2d4a7a', '7b7f86', 'd8b25a'))):
        for j, c in enumerate(row): s.poly(F, [(86+j*7.2, 43+i*4.4), (92.6+j*7.2, 43+i*4.4), (92.6+j*7.2, 46.6+i*4.4), (86+j*7.2, 46.6+i*4.4)], c); s.line(F, [(89.3+j*7.2, 43+i*4.4), (89.3+j*7.2, 46.6+i*4.4)], 'ffffff', .9, None, .55)
    for r in [TORSO[k] for k in 'FRBL']: w = r[2]; s.poly(r, [(0, 78), (w, 78), (w, 87), (0, 87)], '3a2416'); s.line(r, [(0, 79.2), (w, 79.2)], 'ffffff', .5, None, .22); s.line(r, [(0, 87.4), (w, 87.4)], '000000', 1., None, .5)
    s.poly(F, [(57, 76.6), (71, 76.6), (71, 88.4), (57, 88.4)], g); s.poly(F, [(60, 79.4), (68, 79.4), (68, 85.6), (60, 85.6)], '3a2416')
    s.poly(F, [(25, 0), (32, 0), (99, 78), (91, 78)], '3a2416', False, .96); s.line(F, [(25, 0), (91, 78)], 'ffffff', .5, None, .25)
    for A, o in limbs():
        s.fill(A['U'], g, .1); [s.line(A['U'], [(0, y), (64, y)], '8a6a26', 1.2, None, .6) for y in range(3, 64, 6)]
        for k in 'FRBL': s.poly(A[k], [(0, 0), (64, 0), (64, 5), (0, 5)], g); [s.line(A[k], [(x, 5), (x, 10)], g, 1.3, None, .95) for x in np.arange(1.5, 64, 3.2)]; s.line(A[k], [(0, 93), (64, 93)], g, 1.6); s.line(A[k], [(0, 97), (64, 97)], g, 1.6)
    for m in (-1, 1): [s.poly(F, [(64+m*(19+j*1.2), 5+j*4), (64+m*(23+j), 3+j*4), (64+m*(24+j), 7+j*4)], g) for j in range(3)]
def royal(s):
    F, B = TORSO['F'], TORSO['B']; g = 'f0cf7a'
    for m in (-1, 1): s.line(F, [(64+m*22, 0), (64+m*25.5, 14), (64+m*25, 30), (64+m*19, 52), (64+m*1.6, 80)], g, 1.7); s.line(F, [(64+m*2, 84), (64+m*2, 106), (64+m*11, 128)], g, 1.5)
    for A, _ in limbs():
        for k in 'FRBL': s.poly(A[k], [(0, 90), (64, 90), (64, 104), (0, 104)], '0f0f12'); [s.line(A[k], [(0, y), (64, y)], g, 1.3) for y in (90.5, 103.4)]; [s.poly(A[k], [(x, 97), (x+3.4, 93.4), (x+6.8, 97), (x+3.4, 100.6)], g, False, .9) for x in np.arange(2, 60, 9)]
def brooch(s): F = TORSO['F']; [s.poly(F, [(38+5*math.cos(a), 26+5*math.sin(a)), (38+1.6*math.cos(a+.5), 26+1.6*math.sin(a+.5)), (38+1.6*math.cos(a-.5), 26+1.6*math.sin(a-.5))], 'f0d28a') for a in np.arange(0, 2*pi, pi/4)]; s.ringo(F, 38, 26, .9, 1.8, 'c9f2ff')
def rose(s): F = TORSO['F']; [s.ringo(F, 36+dx, 25+dy, 1.2, 2.2, c) for dx, dy, c in ((-1.6, 0, 'a3161e'), (1.6, .4, 'c0202a'), (0, -1.8, 'd23440'), (0, 1.6, '8e1018'))]; s.line(F, [(36, 28), (37.5, 33)], '2f6b3a', 1.2)
J = {
 'graphite': lambda: jacket(1, '3b3f47', tie='6d1626', pat=('stripe', 'c9ced8', .34), square='f1efe9'),
 'midnight': lambda: jacket(2, '1b2642', shirt='15161a', open_=True, square='b9c4d8', btn='0f1118'),
 'check': lambda: jacket(3, '6b4a33', shirt='ece0c8', open_=True, pat=('check', 'd9b48a', .42), square='d8a23c', btn='3a2416'),
 'chester': lambda: jacket(4, '7c828b', tie='2d3e5c', vest='666c75', chain='e2bd62', square='2d3e5c', btn='3a3e45', peak=True),
 'tux': lambda: jacket(5, '16171b', lap='23252b', satin=True, shawl=True, bow='1b1c21', square='f4f3ee'),
 'ivory': lambda: jacket(6, 'e9e1cd', lap='1b1c21', satin=True, shawl=True, bow='1b1c21', square='8e1b26', btn='1b1c21', extra=rose),
 'marine': lambda: jacket(7, '1d2a49', tie='b8902f', db=True, btn='e2bd62', square='f4f3ee', extra=marine),
 'don': lambda: jacket(8, '17181c', shirt='101114', tie='e9e5da', db=True, pat=('wide', 'd5d8de', .5), square='e9e5da', btn='2b2d33', extra=rose),
 'velvet': lambda: jacket(9, '6a1230', shirt='121216', lap='17171b', satin=True, shawl=True, bow='17171b', btn='17171b', square='d8b25a'),
 'violet': lambda: jacket(10, '4a2a72', shirt='191322', open_=True, peak=True, lap='5c3a8a', satin=True, btn='d8b25a', square='d8b25a', extra=brooch),
 'neon': lambda: jacket(11, '14161c', shirt='0c0d10', open_=True, extra=cyan, btn='38e6e0'),
 'general': lambda: jacket(12, '3d4630', shirt='c9c3a2', tie='2a2f20', btn=GOLD, extra=general, peak=True),
 'royal': lambda: jacket(13, '141317', shirt='0f0f12', open_=True, pat=('damask', 'd8b25a', .8), lap='101013', satin=True, shawl=True, btn=GOLD, square='8e1b26', chain=GOLD, extra=royal),
}
P = {
 'graphite': lambda: trousers(21, '3b3f47', ('stripe', 'c9ced8', .34)), 'midnight': lambda: trousers(22, '1b2642', shoe='3a2013'), 'check': lambda: trousers(23, '6b4a33', ('check', 'd9b48a', .42), shoe='7a4520', belt='4a2c18', buckle='d8b25a'),
 'chester': lambda: trousers(24, '7c828b', shoe='1a1a1e'), 'tux': lambda: trousers(25, '16171b', side='30323a', shoe='0c0c0f', belt='1b1c21', buckle=None), 'marine': lambda: trousers(27, 'e6e2d6', shoe='f1efe8', sole='b9b3a4', belt='f1efe8', buckle='e2bd62'),
 'don': lambda: trousers(28, '17181c', ('wide', 'd5d8de', .5), shoe='101013', spat='e9e5da'), 'violet': lambda: trousers(30, '3a2158', shoe='17121f', buckle='d8b25a', side='5c3a8a'),
 'neon': lambda: trousers(31, '14161c', side='38e6e0', shoe='e9f2f4', sole='38e6e0', buckle='38e6e0', sidek=1.1), 'general': lambda: trousers(32, '3d4630', side='8a2430', boots=True, shoe='17120e', belt='3a2416', buckle='d8b25a', sidek=3.2),
 'royal': lambda: trousers(33, '141317', side='d8b25a', shoe='141317', sole='d8b25a', buckle='d8b25a', sidek=3.),
}
WEAR = dict(ivory='tux', velvet='tux') # trousers that are shared
def figure(j, p, skin=(214, 170, 136), hair=(30, 26, 24)): # a plain block figure, front and back, 4 px for a pixel of the picture
    k = 2; out = []
    def cut(im, r, y0=0, y1=None): x, y, w, h = r; return im[y+y0:y+(y1 or h), x:x+w]
    def on(c, im, r, x, y, base): q = cut(im, r).astype(np.float32); q = cv2.resize(q, (q.shape[1]*k, q.shape[0]*k), interpolation=cv2.INTER_CUBIC); a = np.clip(q[..., 3:]/255, 0, 1); h, w = q.shape[:2]; c[y:y+h, x:x+w] = c[y:y+h, x:x+w]*(1-a)+np.clip(q[..., :3], 0, 255)*a if base is None else np.array(base)*(1-a)+np.clip(q[..., :3], 0, 255)*a
    for f in 'FB':
        c = np.ones((330*k, 276*k, 3), np.float32)*np.array([196, 200, 206]); X = 74*k; Y = 66*k
        cv2.rectangle(c, (X+34*k, 4*k), (X+94*k, 64*k), skin if f == 'F' else hair, -1); cv2.rectangle(c, (X+34*k, 4*k), (X+94*k, 20*k), hair, -1)
        if f == 'F': cv2.rectangle(c, (X+40*k, 28*k), (X+60*k, 38*k), (16, 17, 20), -1); cv2.rectangle(c, (X+68*k, 28*k), (X+88*k, 38*k), (16, 17, 20), -1); cv2.line(c, (X+36*k, 30*k), (X+92*k, 30*k), (16, 17, 20), 2*k)
        l, r_ = (RL, LL) if f == 'F' else (LL, RL)
        on(c, j, l[f], X-66*k, Y, skin); on(c, j, r_[f], X+130*k, Y, skin); on(c, p, TORSO[f], X, Y, (90, 90, 90)); on(c, j, TORSO[f], X, Y, None); on(c, p, l[f], X-1*k, Y+130*k, skin); on(c, p, r_[f], X+65*k, Y+130*k, skin); out.append(c)
    return np.hstack(out)
if __name__ == '__main__':
    out = sys.argv[1]; os.makedirs(out, exist_ok=True); only = [a for a in sys.argv[2:] if not a.startswith('--')]; js, ps = {}, {}
    for n, f in J.items():
        if not only or n in only: js[n] = f().save(f'{out}/crowe_{n}.png')
    for n, f in P.items():
        if not only or n in only or n in [WEAR.get(o) for o in only]: ps[n] = f().save(f'{out}/crowe_{n}_p.png')
    if '--sheet' in sys.argv: q = [figure(js[n], ps[WEAR.get(n, n)]) for n in js]; w = 3; q += [np.full_like(q[0], 230)]*(-len(q) % w); im = np.vstack([np.hstack(q[i:i+w]) for i in range(0, len(q), w)]); cv2.imwrite(f'{out}/sheet.png', np.clip(im, 0, 255).astype(np.uint8)[..., ::-1])
