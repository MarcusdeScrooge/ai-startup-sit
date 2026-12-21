"""Per-pixel textured preview of a v3 kit glb (atlas UVs), orthographic, back faces culled.
usage: texview.py kit.glb out.png [paint_hex] [zoom cx cy cz]"""
import sys, re, numpy as np, cv2, subprocess
sys.path.insert(0, '/home/claude/tools'); import gltf, zrender, texbake
IDR = '/home/claude/tools/idr'
CAT = {'G': (0.25, 0.32, 0.4), 'L': (1, 1, .95), 'R': (.8, .05, .05), 'A': (1, .6, .2)}


def load(path, paint):
    j, b, P = gltf.prims(path)
    atlas = None
    T = []; UV = []; COL = []; TEXD = []
    for p in P:
        n = p['names'][-1]
        if n == 'REF' or len(p['f']) == 0: continue
        cat = {'S': 1, 'Q': 3, 'O': 2, 'W': 3, 'H': 1}.get(n[0]); cat = n[cat] if cat else 'X'
        import os
        if cat in os.environ.get('HIDE', ''): continue
        if os.environ.get('ONLY') and not n.startswith(os.environ['ONLY']): continue
        hx = n.split('_')[-1]
        base = tuple(int(hx[i:i + 2], 16) / 255 for i in (0, 2, 4)) if re.fullmatch(r'[0-9a-f]{6}', hx) else (.5, .5, .5)
        col = paint if cat == 'P' else (tuple(c * .45 for c in paint) if cat == 'N' else CAT.get(cat, base))
        t = p['v'][p['f']]; T.append(t)
        uva = p['p']['attributes'].get('TEXCOORD_0')
        mi = p['p'].get('material')
        if uva is not None and mi is not None and 'baseColorTexture' in j['materials'][mi].get('pbrMetallicRoughness', {}):
            if atlas is None: atlas = texbake.decode(j, b, 0)[0]
            UV.append(gltf.acc(j, b, uva).astype(float)[p['f']]); TEXD.append(np.ones(len(t), bool))
        else:
            UV.append(np.zeros((len(t), 3, 2))); TEXD.append(np.zeros(len(t), bool))
        COL.append(np.tile(np.array(col, float), (len(t), 1)))
    return np.concatenate(T), np.concatenate(UV), np.concatenate(COL), np.concatenate(TEXD), atlas


def render(T, UV, COL, TEXD, atlas, yaw, pitch, W=960, H=540, center=None, span=None):
    R = zrender.rot(yaw, pitch); t = T @ R.T
    n = np.cross(t[:, 1] - t[:, 0], t[:, 2] - t[:, 0]); keep = n[:, 2] < 0
    idx = np.where(keep)[0]; t = t[idx]
    allp = T.reshape(-1, 3) @ R.T
    c = allp.mean(0) if center is None else np.asarray(center) @ R.T
    span = span or (np.ptp(allp[:, :2], 0).max() * 1.08)
    scale = min(W, H) / span
    sx = -(t[..., 0] - c[0]) * scale + W / 2; sy = -(t[..., 1] - c[1]) * scale + H / 2
    rec = np.zeros(len(t), dtype=[('v', '<f4', (9,)), ('id', '<i4')])
    rec['v'] = np.stack([sx, sy, t[..., 2]], -1).reshape(-1, 9); rec['id'] = np.arange(len(t))
    out = subprocess.run([IDR, str(W), str(H)], input=rec.tobytes(), capture_output=True).stdout
    ib = np.frombuffer(out[:W * H * 4], np.int32).reshape(H, W)
    img = np.full((H, W, 3), .82)
    yy, xx = np.where(ib >= 0); k = ib[yy, xx]
    x0, y0 = sx[k, 0], sy[k, 0]; x1, y1 = sx[k, 1], sy[k, 1]; x2, y2 = sx[k, 2], sy[k, 2]
    px = xx + .5; py = yy + .5
    a = (x1 - x0) * (y2 - y0) - (x2 - x0) * (y1 - y0); a = np.where(np.abs(a) < 1e-12, 1e-12, a)
    w0 = ((x1 - px) * (y2 - py) - (x2 - px) * (y1 - py)) / a; w1 = ((x2 - px) * (y0 - py) - (x0 - px) * (y2 - py)) / a; w2 = 1 - w0 - w1
    gi = idx[k]
    col = COL[gi].copy()
    td = TEXD[gi]
    if atlas is not None and td.any():
        uv = UV[gi[td]]; ww = np.stack([w0, w1, w2], 1)[td]
        u = (uv[:, :, 0] * ww).sum(1); v = (uv[:, :, 1] * ww).sum(1); S = atlas.shape[0]
        col[td] = atlas[np.clip((v * S).astype(int), 0, S - 1), np.clip((u * S).astype(int), 0, S - 1)] / 255
    nn = n[keep][k]; nn = nn / (np.linalg.norm(nn, axis=1, keepdims=True) + 1e-12)
    L = np.array([0.3, 0.85, -0.45]); L /= np.linalg.norm(L)
    sh = .45 + .55 * np.abs(nn @ L)
    img[yy, xx] = np.clip(col * sh[:, None], 0, 1)
    return (img * 255).astype(np.uint8)


if __name__ == '__main__':
    paint = tuple(int(sys.argv[3][i:i + 2], 16) / 255 for i in (0, 2, 4)) if len(sys.argv) > 3 else (.7, .1, .08)
    T, UV, COL, TEXD, atlas = load(sys.argv[1], paint)
    if len(sys.argv) > 4:
        cx, cy, cz, sp, yaw, pitch = map(float, sys.argv[4:10])
        im = render(T, UV, COL, TEXD, atlas, yaw, pitch, 960, 720, (cx, cy, cz), sp)
    else:
        ims = [render(T, UV, COL, TEXD, atlas, y, p, 800, 450) for y, p in ((0.6, -0.4), (2.5, -0.4), (3.14159, -0.35), (-1.5708, -0.05))]
        im = np.vstack([np.hstack(ims[:2]), np.hstack(ims[2:])])
    cv2.imwrite(sys.argv[2], im[..., ::-1])
