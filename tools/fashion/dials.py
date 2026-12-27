"""Dials and bezels of the watches of CORONEX (own name, own mark): eight references on two licensed bodies. python3 dials.py OUTDIR"""
import sys, os, math, io, json, struct, numpy as np, cv2
sys.path.insert(0, '/home/claude/rooms')
from room import font
from PIL import Image, ImageDraw
UP = '/home/claude/assets-wt/assets/upload/models/fashion_watch_'; N = 1024
hexc = lambda h: np.array([int(h[i:i+2], 16) for i in (0, 2, 4)], float)
def source(name, k):
    b = open(UP+name+'.glb', 'rb').read(); L = struct.unpack('<I', b[12:16])[0]; j = json.loads(b[20:20+L]); B = b[28+L:]; v = j['bufferViews'][j['images'][k]['bufferView']]
    return cv2.resize(cv2.imdecode(np.frombuffer(B[v.get('byteOffset', 0):][:v['byteLength']], np.uint8), 1)[..., ::-1], (N, N), interpolation=cv2.INTER_CUBIC).astype(float)
Y, X = np.mgrid[:N, :N]; RAD = np.hypot(X-511.5, Y-511.5); PHI = np.arctan2(Y-511.5, X-511.5)
def text(im, y, t, size, col, fam='Cinzel:Bold', track=.18):
    p = Image.fromarray(np.uint8(np.clip(im, 0, 255))); d = ImageDraw.Draw(p); f = font(fam, size); w = [f.getlength(c) for c in t]; W = sum(w)+track*size*(len(t)-1); x = 512-W/2; c_ = tuple(int(q) for q in hexc(col))
    for c, a in zip(t, w): d.text((x, y), c, font=f, fill=c_, anchor='lm'); x += a+track*size
    return np.array(p).astype(float)
def mark(im, y, col, s=1.): # the mark of the house: a double chevron
    p = np.uint8(np.clip(im, 0, 255)).copy(); c = tuple(hexc(col))
    for dy, w, h, t in ((0, 26, 20, 6), (0, 14, 11, 4)): cv2.polylines(p, [np.int32([[512-w*s, y-h*s/2], [512, y+h*s/2], [512+w*s, y-h*s/2]])*16], False, c, int(t), cv2.LINE_AA, 4)
    return p.astype(float)
def gems(R0, R1, n, col, seed=1): # a ring of set stones: value and mask
    im = np.zeros((N, N, 3)); m = np.zeros((N, N)); g = np.random.default_rng(seed); Rm, w = (R0+R1)/2, (R1-R0)*.46
    for k in range(n):
        a = k*2*math.pi/n; cx, cy = 511.5+Rm*math.cos(a), 511.5+Rm*math.sin(a); d = np.hypot(X-cx, Y-cy); q = d < w; f = np.floor((np.arctan2(Y-cy, X-cx)+a)/(math.pi/4)); v = .62+.38*np.sin(f*2.3+k*1.7+g.uniform(0, 6)); v = np.where(d < w*.45, .80+.2*np.sin(k*2.1+f), v); v = np.where(d > w*.9, .35, v); im[q] = (hexc(col)*v[..., None])[q]; m[q] = 1
    return im, m
def marine(bez, dial, ink='dae0ce', gold='caa263', label='MARINE  200', stones=False, dial2=None):
    s = source('marine_world', 0)[::-1]; a = (s.max(2)-60)/150; bezel = RAD > 330; lum = np.clip((s.sum(2)-np.where(bezel, 190, 90))/(600-np.where(bezel, 190, 90)), 0, 1); warm = (s[..., 0]-s[..., 2] > 45)
    b0, b1 = hexc(dial), hexc(dial2 or dial); t = np.clip(RAD/330, 0, 1)[..., None]; sheen = 1+.16*np.cos(PHI*2+.6)[..., None]; im = np.where(bezel[..., None], hexc(bez), (b1*(1-t)+b0*t)*sheen); im[(RAD > 326) & (RAD < 332)] *= .6
    keep = lum*((RAD > 326) | (RAD < 0)); c = np.where(warm[..., None], hexc(gold), hexc(ink)); im = im*(1-keep[..., None])+c*keep[..., None]
    if stones: g, m = gems(392, 508, 32, 'f4fbff'); ring = RAD > 384; im = np.where(ring[..., None], hexc('8f979f'), im); im = im*(1-m[..., None])+g*m[..., None]
    im = mark(im, 338, gold, .9); im = text(im, 376, 'CORONEX', 33, ink); im = text(im, 404, 'NEW YORK', 13, ink, 'Jost:Medium', .3); im = text(im, 640, label, 19, gold, 'Jost:SemiBold', .22); im = text(im, 668, 'AUTOMATIC', 14, ink, 'Jost:Medium', .3); return np.uint8(np.clip(im, 0, 255))[::-1]
def meridian(top, low, ink='e4d8b9', stones=False):
    s = source('meridian_world', 0); y = np.where(Y < 512, 22., 100.); lum = np.clip((s[..., 0]-y)/(226-y), 0, 1)[..., None]; im = np.where((Y < 512)[..., None], hexc(top), hexc(low))*(1-lum)+hexc(ink)*lum
    if stones: g, m = gems(392, 512, 36, 'f4fbff', 3); im = np.full_like(im, 145.)*(1-m[..., None])+g*m[..., None]
    return np.uint8(np.clip(im, 0, 255))
def meridian_dial(col, ink, acc, label='GMT  MERIDIAN', stones=False):
    s = source('meridian_world', 1); lum = np.clip((150-s.mean(2))/110, 0, 1)*(RAD > 440); sheen = np.cos(PHI*2)*.085+np.cos(PHI*7)*.012; im = hexc(col)*(1+sheen[..., None]); im = im*(1-.12*np.clip((RAD-300)/200, 0, 1)[..., None])
    if stones: g = np.random.default_rng(6); q = cv2.resize(g.uniform(.55, 1.15, (74, 74)), (N, N), interpolation=cv2.INTER_NEAREST); im = np.clip(hexc('dfeaf2')*q[..., None], 0, 255); im = np.where((RAD < 455)[..., None], im, hexc(col)); p = Image.fromarray(np.uint8(im)); d = ImageDraw.Draw(p); d.rounded_rectangle((340, 318, 684, 412), 18, fill=(38, 46, 56)); d.rounded_rectangle((370, 632, 654, 706), 14, fill=(38, 46, 56)); im = np.array(p).astype(float)
    im = im*(1-lum[..., None])+hexc(ink)*lum[..., None]; w = 'eef3f7' if stones else ink; im = mark(im, 306 if not stones else 338, acc, 1.); im = text(im, 350 if not stones else 372, 'CORONEX', 43, w); im = text(im, 388, 'NEW YORK', 17, w, 'Jost:Medium', .3) if not stones else im; im = text(im, 652, label, 23, acc if not stones else w, 'Jost:SemiBold', .2); im = text(im, 684, 'DUAL TIME', 16, w, 'Jost:Medium', .3); return np.uint8(np.clip(im, 0, 255))
STEEL = dict(polished='a7b0b8', brushed='7d8792', case='8f99a3', links='a7b0b8'); GOLD = dict(polished='e2b65a', brushed='c0913d', case='d2a34c', links='eec571'); TWO = dict(polished='e2b65a', brushed='848e98', case='9aa3ac', links='e2b65a'); WHITE = dict(polished='dfe6ec', brushed='b4bdc6', case='ccd4db', links='eef3f7')
REFS = { # id: body, metals, pictures by part, colour of hands and markers
    'marine_black': ('marine', STEEL, lambda: dict(bezel=marine('121417', '0d1013', dial2='1b2026')), 'dfe5d6'), 'cavalier': ('marine', STEEL, lambda: dict(bezel=marine('0d4a38', '0b0f12', dial2='16201e')), 'dfe5d6'),
    'marine_royal': ('marine', TWO, lambda: dict(bezel=marine('12306b', '102a5e', dial2='2450a0', gold='f0c873')), 'f3e9cf'), 'marine_gold': ('marine', GOLD, lambda: dict(bezel=marine('15120d', '120f0b', dial2='2a2114', ink='f3dfae', gold='f0c873')), 'f6e6bd'),
    'vertige': ('meridian', STEEL, lambda: dict(bezel=meridian('161d27', '8c1f33'), dial=meridian_dial('11151b', 'eef0ea', 'd8465c')), 'e8ecef'), 'gmt_night': ('meridian', STEEL, lambda: dict(bezel=meridian('10141b', '1d3f86'), dial=meridian_dial('16264a', 'eef0ea', '86b0f2')), 'e8ecef'),
    'gmt_gold': ('meridian', GOLD, lambda: dict(bezel=meridian('3a2413', '8a5a22', 'f6dfa6'), dial=meridian_dial('d9b877', '3a2413', '6b3a14')), '4a2f16'), 'frost': ('meridian', WHITE, lambda: dict(bezel=meridian('ffffff', 'ffffff', stones=True), dial=meridian_dial('b9cad8', '22303e', 'cfe3f2', 'FROST', True)), '22303e')}
if __name__ == '__main__':
    out = sys.argv[1]; os.makedirs(out, exist_ok=True); v = []
    for k, (body, metal, pics, ink) in REFS.items():
        for part, im in pics().items(): im = cv2.resize(im, (512, 512), interpolation=cv2.INTER_AREA) if False else im; cv2.imwrite(f'{out}/w_{k}_{part}.png', im[..., ::-1]); v.append(cv2.resize(im[::-1] if body == 'marine' else im, (420, 420), interpolation=cv2.INTER_AREA))
    while len(v) % 6: v.append(np.zeros_like(v[0]))
    cv2.imwrite(f'{out}/w_sheet.png', np.vstack([np.hstack(v[i:i+6]) for i in range(0, len(v), 6)])[..., ::-1])
