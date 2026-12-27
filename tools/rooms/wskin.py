"""the eight watches of CORONEX as things for the rooms: bodies of the game's own models, pictures and metals of tools/fashion/dials.py"""
import sys; sys.path.insert(0, '/home/claude/ai-startup-sit/tools/fashion')
from props import *
import dials
TW = np.array([[0, 1, 0], [1, 0, 0], [0, 0, -1.]]); _r = {}; _p = {}
def ref(name, h, full=False):
    q = (name, h, full)
    if q in _r: return _r[q]
    body, metal, pics, ink = dials.REFS[name]; s = Skin(dials.UP+body+('' if full else '_world')+'.glb', turn=TW, height=h, drop=('crystal', 'Sapphire', 'REF'), toward={k: (0, 0, -1) for k in ('dial', 'teal', 'lume')} if body == 'marine' else None)
    if name not in _p: _p[name] = pics()
    import gltf; j = json.loads(open(dials.UP+body+('' if full else '_world')+'.glb', 'rb').read()[20:][:int.from_bytes(open(dials.UP+body+('' if full else '_world')+'.glb', 'rb').read()[12:16], 'little')])
    for k, (im, fac, tc) in list(s.mats.items()):
        n = j['materials'][k]['name'] if k >= 0 else ''; c = None; P = _p[name]
        if im is not None:
            t = P['bezel'] if 'ceramic' in n or 'marine dial' in n else P.get('dial') if 'dial' in n else None
            if t is not None: s.mats[k] = (t.astype(F32)/255, fac, tc)
            continue
        for key, m in (('polished', 'polished'), ('titanium', 'brushed'), ('case', 'case'), ('links', 'links')):
            if key in n: c = hexc(metal[m])
        if 'lume' in n or 'inlays' in n or 'hands' in n and 'GMT' not in n: c = hexc(ink)
        if c is not None: s.mats[k] = (im, np.asarray(c, float), tc)
    _r[q] = s; return s
