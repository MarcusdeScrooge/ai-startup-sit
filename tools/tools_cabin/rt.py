import ctypes, numpy as np
L = ctypes.CDLL('/home/claude/view_cabin/librt.so'); P = ctypes.c_void_p
L.rt_new.restype = P; L.rt_new.argtypes = [P, ctypes.c_int, P]; L.rt_free.argtypes = [P]
L.rt_trace.argtypes = [P, P, P, P, ctypes.c_long, ctypes.c_int, P, P, P]; L.rt_ao.argtypes = [P, P, P, ctypes.c_long, ctypes.c_int, ctypes.c_float, P]
c = lambda a, t=np.float32: np.ascontiguousarray(a, t)
class Scene:
    def __init__(s, tri, cull=None):
        t = c(tri).reshape(-1, 9); k = None if cull is None else c(cull, np.int32); s.n = len(t); s.h = L.rt_new(t.ctypes.data, len(t), None if k is None else k.ctypes.data)
    def trace(s, o, d, tmax=None, any=False):
        d = c(d).reshape(-1, 3); o = c(np.broadcast_to(np.asarray(o, np.float32), d.shape)); n = len(d); i = np.empty(n, np.int32); t = np.empty(n, np.float32); uv = np.empty((n, 2), np.float32)
        m = None if tmax is None else c(np.broadcast_to(np.asarray(tmax, np.float32), (n,)))
        L.rt_trace(s.h, o.ctypes.data, d.ctypes.data, None if m is None else m.ctypes.data, n, int(any), i.ctypes.data, t.ctypes.data, uv.ctypes.data); return i, t, uv
    def ao(s, p, n, rays=48, R=1.6):
        p = c(p).reshape(-1, 3); n = c(n).reshape(-1, 3); out = np.empty((len(p), 2), np.float32); L.rt_ao(s.h, p.ctypes.data, n.ctypes.data, len(p), rays, R, out.ctypes.data); return out
    def __del__(s):
        if getattr(s, 'h', None): L.rt_free(s.h); s.h = None
