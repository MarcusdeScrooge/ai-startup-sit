"""Outline of a car's cabin out of its body file: depth maps from above and from the side, with the category of the outermost face."""
import sys, json, numpy as np
sys.path.insert(0, '/home/claude/tools'); import gltf
OLD={'kanzo':'civic','ironvale':'iron','braunhof':'e46','rampart':'challenger','miravo':'coupe','zuffen':'porsche911','gelande':'gclass','sovereign':'wraith','vantor':'vantor','regent':'regent','serafina':'serafina','valor':'valor','torvane':'torvane','kaveria':'kaveria','aervelto':'aervelto','spectra':'spectra','hai':'hai','kaban':'kaban','maywald':'maywald','sonder':'sonder','suprema':'suprema'}
R88=('puck','kasten','stamm','lord','treff','funfer','sek','evo30'); OLD.update({c:c for c in R88+('bastion','bolide')}) # the old cheap ones
R101=('agerra','skyr','flugel','haul85','bars','kyber','carib'); OLD.update({c:c for c in R101})
R150=('spirit','impera','wagon71','pico','falke','titan'); OLD.update({c:c for c in R150})
R161=('roadster','nevara','rivolto','uno'); OLD.update({c:c for c in R161})
R177=('tempesta','kohinoor'); OLD.update({c:c for c in R177})
STREET='taxi corolla sprinter eurovan gourami police lt80 sw80 urban lb85 cq89 taxi90 alamo carter illinois murphy kiri sialia trinity negot chapman ace ambul travel lct police97 saba phoenix asti tozzo kirir rod canyon zhiga gclass'.split()
CARS='/home/claude/work/cars/'
def path(car):
    import os
    n=OLD.get(car,car)
    for e in ('_v3','_t3'):
        if os.path.exists(CARS+n+e+'.glb') and not (car in STREET and e=='_v3' and os.path.exists(CARS+n+'_t3.glb')): return CARS+n+e+'.glb'
BODY={c:path(c) for c in list(OLD)+STREET}
_META=None
def meta(car):
    global _META
    import re
    if _META is None:
        t=open('/home/claude/ai-startup-sit/src_r55/Bodies.lua').read(); _META={}
        for m in re.finditer(r'^ ?(\w+_[tv]3)=\{',t,re.M):
            d=re.search(r'dims=\{([^}]*)\}',t[m.start():m.start()+6000])
            if d: _META[m[1]]={k:float(v) for k,v in re.findall(r'(\w+)=(-?[\d.]+)',d[1])}
    import os
    return _META[os.path.basename(BODY[car])[:-4]]
def door(car,side='L'):
    import re,os
    t=open('/home/claude/ai-startup-sit/src_r55/Bodies.lua').read(); n=os.path.basename(BODY[car])[:-4]; i=re.search(r'^ ?'+n+r'=\{',t,re.M).start(); d=re.search(r'doors=\{L=\{([^}]*)\},R=\{([^}]*)\}',t[i:i+6000])
    q={k:float(v) for k,v in re.findall(r'(\w+)=(-?[\d.]+)',d[1 if side=='L' else 2])} if d else None
    if q: q['z0']=q['z']
    return q
POS = {'S':1,'Q':3,'O':2,'W':3,'H':1}
SHAPE={'carib':CARS+'caribtop_v3.glb'} # an open car is measured with a roof on (prep88.py: caribtop)
def load(car):
    j,b,P = gltf.prims(SHAPE.get(car) or BODY[car]); out=[]
    for p in P:
        n=p['names'][-1]
        if n.startswith('REF') or not len(p['f']): continue
        out.append(dict(name=n,kind=n[0],cat=n[POS[n[0]]],v=p['v'],f=p['f'],p=p['p'],j=j,b=b))
    return out
def info(car): return meta(car)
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
