"""The picture of the hills for the map (R107): two tiles, x -2320..0..2320, z -4460..-1570. Needs road.txt and h10.txt of tools/hills/dump.luau"""
import numpy as np, cv2, math
X0, Z0, W, H = -2320, -4460, 4640, 2890; S = 1.0; w, h = int(W*S), int(H*S); bgr = lambda c: np.array([c & 255, (c >> 8) & 255, (c >> 16) & 255], np.float32)
g = np.array(list(map(float, open('/home/claude/hills/h10.txt').read().split())), np.float32).reshape(-1, 465); g = cv2.GaussianBlur(g, (0, 0), 1.); Y = cv2.resize(g, (w, h), interpolation=cv2.INTER_CUBIC)
gx, gz = np.gradient(cv2.GaussianBlur(Y, (0, 0), 6), axis=1), np.gradient(cv2.GaussianBlur(Y, (0, 0), 6), axis=0); L = np.array([-.55, .7, -.45]); L /= np.linalg.norm(L); k = 1.9; n = np.stack([-gx*k, np.ones_like(gx), -gz*k], -1); n /= np.linalg.norm(n, axis=-1, keepdims=True); sh = (n @ L)-L[1]
land = np.clip((Y+7)/2, 0, 1); im = np.empty((h, w, 3), np.float32); im[:] = bgr(0x173A52); d = cv2.distanceTransform((land < .5).astype(np.uint8), cv2.DIST_L2, 5); im += (np.exp(-d/70.)[..., None]*np.array([34, 36, 20.])+np.exp(-d/16.)[..., None]*np.array([26, 30, 24.]))*(land < .5)[..., None]
t = np.clip(Y/290, 0, 1)[..., None]; col = bgr(0x4C6E4C)*(1-t)+bgr(0x7C8A5E)*t; r = np.random.default_rng(2); nz = cv2.resize(cv2.GaussianBlur(r.normal(size=(h//8+1, w//8+1)).astype(np.float32), (0, 0), 1.4), (w, h), interpolation=cv2.INTER_CUBIC); col = col*(1+.10*nz[..., None])*np.clip(1+1.05*sh[..., None], .56, 1.5); lev = np.abs(((Y/30) % 1)-.5) > .5-.018*np.hypot(*np.gradient(Y))/.3*3; col = np.where((lev & (Y > 14))[..., None], col*.93, col)
im = im*(1-land[..., None])+np.clip(col, 0, 255)*land[..., None]; im = np.clip(im, 0, 255).astype(np.uint8); q = lambda x, z: (int((x-X0)*S*16), int((z-Z0)*S*16)); P = []; ST = []
for l in open('/home/claude/hills/road.txt'):
    a = l.split()
    if a[0] == 'P': P.append((float(a[1]), float(a[2])))
    elif a[0] == 'S': ST.append(list(map(float, a[1:])))
way = np.array([q(*p) for p in P], np.int32); C = lambda c: tuple(int(v) for v in bgr(c))
for wd, c in ((52, 0x2A333D), (40, 0x93A0AD)):
    cv2.polylines(im, [way], False, C(c), wd, cv2.LINE_AA, 4)
    for a in ST: cv2.line(im, q(a[0], max(a[1], -9e9)), q(a[2], a[3]), C(c), wd+4, cv2.LINE_AA, 4)
cv2.polylines(im, [way], False, C(0xE9C46A), 4, cv2.LINE_AA, 4); cv2.rectangle(im, (int((-187-74-X0)*S), int((-3326-Z0)*S)), (int((-187+74-X0)*S), int((-3254-Z0)*S)), C(0xB9B3A6), -1, cv2.LINE_AA)
RO = dict(ranch=0x6E5A50, ranch2=0x4A5560, casa=0xC0704C, casa2=0xA85A3E)
def rect(x0, z0, x1, z1, c): cv2.rectangle(im, (int((min(x0, x1)-X0)*S), int((min(z0, z1)-Z0)*S)), (int((max(x0, x1)-X0)*S), int((max(z0, z1)-Z0)*S)), C(c), -1, cv2.LINE_AA)
for l in open('/home/claude/hills/houses.txt'): # the houses and their drives
    k, x, z, yaw = l.split()[:4]; x, z = float(x), float(z); s_ = -1 if float(yaw) > 1 else 1; casa = k.startswith('casa'); g = -33.6 if casa else 35.4
    rect(x+s_*(g-7), z, x+s_*(g+7), z+s_*50, 0x8C96A0); rect(x-25, z-18, x+25, z+18, RO[k]); rect(x+s_*(g-9.5), z-13+s_*2, x+s_*(g+9.5), z+13+s_*2, RO[k]); rect(x-25, z-1, x+25, z+1, 0xD9CDBE)
from PIL import Image, ImageDraw, ImageFont; import os
f = ImageFont.truetype(os.popen("fc-match -f '%{file}' 'Oswald:bold'").read(), int(74*S)); I = Image.fromarray(im); D = ImageDraw.Draw(I); D.text(((205-X0)*S, (-3850-Z0)*S), 'NO RULES', font=f, fill=(240, 240, 236), anchor='mm', stroke_width=3, stroke_fill=(60, 60, 50)); im = np.asarray(I)
cv2.imwrite('/home/claude/map2/hills_full.png', im if not isinstance(im, Image.Image) else np.array(im)); cv2.imwrite('/home/claude/map2/hills_mask.png', (land*255).astype(np.uint8))
for i in (0, 1): a = im[:, i*w//2:(i+1)*w//2]; cv2.imwrite(f'/home/claude/hills/r107_map_{i+1}.png', cv2.resize(a, (820, 1021), interpolation=cv2.INTER_AREA))
cv2.imwrite('/tmp/hmap.png', cv2.resize(im, (1640, 1021), interpolation=cv2.INTER_AREA))
