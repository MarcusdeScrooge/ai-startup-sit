"""R160: finds the bare ground of the city: reads the lines "OCC row hex" which the engine probe wrote (cells of 16 studs from -2936,-1572), makes as few big rectangles of the free cells as it can
and writes them for module Green. python3 free.py /tmp/occ_raw.txt"""
import sys, re, numpy as np, json, cv2
S = 16; nx, nz = 367, 381; G = np.ones((nz, nx), bool)
for l in open(sys.argv[1]):
    m = re.search(r'OCC (\d+) ([0-9a-f]+)', l)
    if m:
        k = int(m[1])
        for i, c in enumerate(m[2]):
            v = int(c, 16)
            for b in range(4):
                if i*4+b < nx: G[k, i*4+b] = bool(v >> b & 1)
free = ~G; print('free cells', free.sum(), 'of', nx*nz)
cv2.imwrite('/tmp/occ.png', np.repeat(np.repeat((free*255).astype(np.uint8), 3, 0), 3, 1))
F = free.copy(); X = -2936+np.arange(nx)*S; Z = -1572+np.arange(nz)*S
F[:, X < -2792] = False; F[:, X > 2776] = False; F[Z < 40, :] = False # the belt round the city is made by hand, the quarters beside the park are done
F[Z > 4490, :] = False
out = []
while True: # the biggest rectangle, again and again
    h = np.zeros(nx, int); best = (0,)
    for k in range(nz):
        h = np.where(F[k], h+1, 0); st = []
        for i in range(nx+1):
            cur = h[i] if i < nx else 0; s = i
            while st and st[-1][1] >= cur:
                s, hh = st.pop(); w = i-s
                if w >= 3 and hh >= 3:
                    a = min(w, 14)*min(hh, 14) # no lawn is longer than 224
                    if a > best[0]: best = (a, s, k-hh+1, min(w, 14), min(hh, 14))
            st.append((s, cur))
    if best[0] < 12: break
    a, i, k, w, hh = best; F[max(0, k-1):k+hh+1, max(0, i-1):i+w+1] = False; out.append((int(-2936+i*S), int(-1572+k*S), int(-2936+(i+w)*S), int(-1572+(k+hh)*S)))
print(len(out), 'lawns', sum((c-a)*(d-b) for a, b, c, d in out)); json.dump(out, open('/tmp/lawns.json', 'w'))
im = cv2.cvtColor((free*200).astype(np.uint8), cv2.COLOR_GRAY2BGR); im = np.repeat(np.repeat(im, 3, 0), 3, 1)
for a, b, c, d in out: cv2.rectangle(im, ((a+2936)//S*3, (b+1572)//S*3), ((c+2936)//S*3-1, (d+1572)//S*3-1), (60, 200, 60), -1)
cv2.imwrite('/tmp/occ.png', im)
