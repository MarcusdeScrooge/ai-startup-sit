"""Outline of a car's cabin out of its body file: depth maps from above and from the side, with the category of the outermost face."""
import sys, json, numpy as np
sys.path.insert(0, '/home/claude/tools'); import gltf
BODY = {'maywald':'maywald','hai':'hai','sonder':'sonder','kaban':'kaban','suprema':'suprema','kanzo':'civic','ironvale':'ironvale69','braunhof':'bmw_e46gtr','rampart':'demon','miravo':'sportcoupe','zuffen':'porsche911','gelande':'gclass_c','sovereign':'rr_wraith','vantor':'rrs23','regent':'ghostk','serafina':'six6c','valor':'valore','torvane':'urusk','kaveria':'kaveria','aervelto':'aervelto','spectra':'goblin12'}
POS = {'S':1,'Q':3,'O':2,'W':3,'H':1}
def load(car):
    j,b,P = gltf.prims('/home/claude/cars3/%s_v3.glb' % BODY[car]); out=[]
    for p in P:
        n=p['names'][-1]
        if n.startswith('REF') or not len(p['f']): continue
        out.append(dict(name=n,kind=n[0],cat=n[POS[n[0]]],v=p['v'],f=p['f'],p=p['p'],j=j,b=b))
    return out
def info(car): return json.load(open('/home/claude/cars3/%s_info.json' % BODY[car]))
def raster(U, V, D, cat, u0, u1, v0, v1, st, big=True):
    """per-cell nearest (largest D) triangle: slow python loop on boxes, numpy inside"""
    nu, nv = int((u1-u0)/st), int((v1-v0)/st); buf = np.full((nv, nu), -1e9); ci = np.full((nv, nu), -1)
    for t in range(len(U)):
        a, b, c = [(U[t, i], V[t, i]) for i in range(3)]
        x0 = max(int((min(a[0], b[0], c[0])-u0)/st), 0); x1 = min(int((max(a[0], b[0], c[0])-u0)/st)+1, nu-1); y0 = max(int((min(a[1], b[1], c[1])-v0)/st), 0); y1 = min(int((max(a[1], b[1], c[1])-v0)/st)+1, nv-1)
        if x0 > x1 or y0 > y1: continue
        px = u0+(np.arange(x0, x1+1)+.5)*st; py = v0+(np.arange(y0, y1+1)+.5)*st; X, Y = np.meshgrid(px, py)
        d = (b[0]-a[0])*(c[1]-a[1])-(c[0]-a[0])*(b[1]-a[1])
        if abs(d) < 1e-9: continue
        w1 = ((X-a[0])*(c[1]-a[1])-(c[0]-a[0])*(Y-a[1]))/d; w2 = ((b[0]-a[0])*(Y-a[1])-(X-a[0])*(b[1]-a[1]))/d; w0 = 1-w1-w2
        m = (w0 >= -1e-6) & (w1 >= -1e-6) & (w2 >= -1e-6)
        if not m.any(): continue
        z = w0*D[t, 0]+w1*D[t, 1]+w2*D[t, 2]; s = buf[y0:y1+1, x0:x1+1]; k = ci[y0:y1+1, x0:x1+1]; q = m & (z > s); s[q] = z[q]; k[q] = cat[t]
    return buf, ci
if __name__ == '__main__':
    for car in BODY:
        P = load(car); i = info(car); s = {}
        for p in P:
            k = p['kind']+(p['name'][1:3] if p['kind'] == 'Q' else '')+p['cat']; s[k] = s.get(k, 0)+len(p['f'])
        print(car, BODY[car], 'steer', (i.get('v3') or {}).get('steer'), {k: v for k, v in sorted(s.items()) if k[0] != 'W'})
