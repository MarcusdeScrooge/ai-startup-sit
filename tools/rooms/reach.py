"""Can one walk to everything in a house? flood fill over its solid boxes: python3 reach.py ranch casa ... (reads out/house_X.json, marks from room_X.json)"""
import sys, json, math, numpy as np
from collections import deque
def grid(name, y0=.6, y1=5.2, r=1.0, cell=.25, box=None):
    d = json.load(open(f'/home/claude/rooms/out/house_{name}.json')); S = d['solids']; x0, z0, x1, z1 = box or (-26, -20, 26, 24); nx, nz = int((x1-x0)/cell), int((z1-z0)/cell); X, Z = np.meshgrid(x0+(np.arange(nx)+.5)*cell, z0+(np.arange(nz)+.5)*cell, indexing='ij'); B = np.zeros((nx, nz), bool)
    for s in S:
        R = np.array(s['r']).reshape(3, 3); h = np.array(s['s'])/2; e = np.abs(R) @ h; lo, hi = s['p'][1]-e[1], s['p'][1]+e[1]
        if hi <= y0 or lo >= y1: continue
        for y in ([None] if abs(R[1, 1]) > .999 else np.linspace(y0, y1, 9)): # a sloping box is asked at several heights
            p = np.stack([X-s['p'][0], np.full_like(X, 0. if y is None else y-s['p'][1]), Z-s['p'][2]], -1) @ R; dx = np.maximum(np.abs(p[..., 0])-h[0], 0); dy = np.maximum(np.abs(p[..., 1])-h[1], 0); dz = np.maximum(np.abs(p[..., 2])-h[2], 0); B |= (dx*dx+dz*dz < r*r) & ((dy <= .05) if y is not None else True)
    return d, B, (x0, z0, cell, nx, nz)
def flood(B, g, start):
    x0, z0, c, nx, nz = g; i, j = int((start[0]-x0)/c), int((start[1]-z0)/c); D = np.full(B.shape, -1); q = deque([(i, j)]); D[i, j] = 0
    while q:
        a, b = q.popleft()
        for u, v in ((a+1, b), (a-1, b), (a, b+1), (a, b-1)):
            if 0 <= u < nx and 0 <= v < nz and D[u, v] < 0 and not B[u, v]: D[u, v] = D[a, b]+1; q.append((u, v))
    return D
def dist(D, g, p): x0, z0, c, nx, nz = g; I, J = np.nonzero(D >= 0); return float(np.min(np.hypot(x0+(I+.5)*c-p[0], z0+(J+.5)*c-p[1]))) if len(I) else 99
if __name__ == '__main__':
    for n in sys.argv[1:]:
        d, B, g = grid(n); m = json.load(open(f'/home/claude/rooms/out/room_{n}.json'))['marks']; dr = d['marks']['door']; D = flood(B, g, (dr[0], dr[2])); print(n, 'free', int((D >= 0).sum()*g[2]**2), 'studs2', {k: round(dist(D, g, (v[0], v[2])), 1) for k, v in m.items() if k.startswith('loot')})
        # where a safe could stand: near a wall, off the ways, reachable
        d2, B2, g2 = grid(n, r=0.05); x0, z0, c, nx, nz = g2; best = []
        for i in range(8, nx-8, 2):
            for j in range(8, nz-8, 2):
                a = B2[i-5:i+5, j-4:j+4]
                if a.any(): continue
                x, z = x0+(i+.5)*c, z0+(j+.5)*c; q = dist(D, g, (x, z))
                if q > 2.2: continue
                w = [B2[i-8:i-5, j-3:j+3].any(), B2[i+5:i+8, j-3:j+3].any(), B2[i-4:i+4, j-7:j-4].any(), B2[i-4:i+4, j+4:j+7].any()]
                if sum(w) >= 2: B3 = B.copy(); I = np.s_[max(0, i-9):i+9, max(0, j-8):j+8]; B3[I] = True; D3 = flood(B3, g, (dr[0], dr[2])); lost = int((D >= 0).sum()-(D3 >= 0).sum()); best.append((lost, round(x, 1), round(z, 1)))
        best.sort(); print('  safe:', [b for b in best[:40:3]])
