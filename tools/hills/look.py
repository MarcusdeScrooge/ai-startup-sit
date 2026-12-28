import sys, math, numpy as np, cv2; sys.path[:0] = ['/home/claude/rooms']; import room as Rm
F32 = np.float32; c32 = Rm.c32; L_ = Rm.L_
Z = np.load('roads.npz'); tr, tu = Z['tri'], Z['uv']; tex = cv2.imread('road.png')[..., ::-1].astype(F32)
H = np.array(list(map(float, open('h10.txt').read().split()))).reshape(-1, 465); xs = np.arange(-2320, 2321, 10.); zs = np.arange(-4460, -1569, 10.)
X, Zz = np.meshgrid(xs, zs); V = np.stack([X, H-.08, Zz], -1); a, b, c, d = V[:-1, :-1], V[:-1, 1:], V[1:, :-1], V[1:, 1:]; T = np.concatenate([np.stack([a, c, b], 2).reshape(-1, 3, 3), np.stack([b, c, d], 2).reshape(-1, 3, 3)])
city = [] # boxes of the city for the view
def box(x, z, w, d_, h, y=0):
    p = np.array([[x+sx*w/2, y+(sy+1)/2*h, z+sz*d_/2] for sx in (-1, 1) for sy in (-1, 1) for sz in (-1, 1)]); q = [(0, 1, 3, 2), (4, 6, 7, 5), (0, 4, 5, 1), (2, 3, 7, 6), (0, 2, 6, 4), (1, 5, 7, 3)]; return np.array([[p[i], p[j], p[k]] for a_, b_, c_, e in q for i, j, k in ((a_, b_, c_), (a_, c_, e))])
import re
s = open('/home/claude/ai-startup-sit/src_r55/Region.lua').read(); W = eval('['+re.search(r'R\.walls=\{(.*)\}', s).group(1).replace('{', '(').replace('}', ')')+']'); city = np.concatenate([box(w[0], w[1], w[2], w[3], w[5]-w[4], w[4]) for w in W if len(w) >= 6])
ground = box(0, 1500, 5880, 6100, 1, -1); sea = np.concatenate([box(0, -1000, 24000, 14000, 1, -7)])
A = np.concatenate([tr, T, city, ground, sea]); kind = np.r_[np.zeros(len(tr)), np.ones(len(T)), np.full(len(city), 2), np.full(len(ground), 3), np.full(len(sea), 4)].astype(int); base = np.cumsum([0, len(tr), len(T), len(city), len(ground)])
s_ = L_.rt_new(c32(A.reshape(-1, 9)).ctypes.data, len(A), c32(np.ones(len(A)), np.int32).ctypes.data); vt = c32(A.reshape(-1, 9)); s_ = L_.rt_new(vt.ctypes.data, len(vt), c32(np.ones(len(vt)), np.int32).ctypes.data)
N = np.cross(A[:, 1]-A[:, 0], A[:, 2]-A[:, 0]); N /= np.maximum(np.linalg.norm(N, axis=1, keepdims=True), 1e-9); SUN = np.array([-.5, .7, .5]); SUN /= np.linalg.norm(SUN)
def shot(eye, to, fov=70, w=960, h=540, back=False):
    eye, to = np.asarray(eye, float), np.asarray(to, float); z = to-eye; z /= np.linalg.norm(z); x = np.cross(z, [0, 1, 0]); x /= np.linalg.norm(x); y = np.cross(x, z); t = math.tan(math.radians(fov/2)); u, v = np.meshgrid((np.arange(w)+.5)/w*2-1, 1-(np.arange(h)+.5)/h*2); D = z+x*(u*t*w/h)[..., None]+y*(v*t)[..., None]; D /= np.linalg.norm(D, axis=-1, keepdims=True); D = c32(D.reshape(-1, 3)); o = c32(np.broadcast_to(eye, D.shape)); i = np.empty(len(D), np.int32); tt = np.empty(len(D), F32); q = np.empty((len(D), 2), F32); L_.rt_trace(s_, o.ctypes.data, D.ctypes.data, None, len(D), 0, i.ctypes.data, tt.ctypes.data, q.ctypes.data)
    im = np.zeros((len(D), 3), F32); sky = np.array([150, 190, 225.]); im[:] = sky+np.clip(-D[:, 1:2]*0+D[:, 1:2], 0, 1)*np.array([-60, -40, 10.]); ok = i >= 0; k = kind[np.maximum(i, 0)]
    m = ok & (k == 0); j = i[m]; uv = tu[j]; bb = q[m]; p = uv[:, 0]*(1-bb[:, :1]-bb[:, 1:])+uv[:, 1]*bb[:, :1]+uv[:, 2]*bb[:, 1:]; S = tex.shape[0]; col = tex[(p[:, 1]*S).astype(int) % S, (p[:, 0]*S).astype(int) % S]; f = (N[j]*-D[m]).sum(1); im[m] = col*1.25
    if back: im[m] = np.where((f < 0)[:, None], np.array([255, 0, 255.]), im[m]) # what the engine would not draw
    P_ = eye+D*tt[:, None]
    for n_, c_ in ((1, (126, 146, 78)), (2, (150, 150, 155)), (3, (120, 122, 118)), (4, (60, 120, 150))):
        m = ok & (k == n_); im[m] = np.array(c_)
        if n_ == 2: g = ((P_[m][:, 1] % 12) < 6) & (np.abs(N[i[m]][:, 1]) < .5); im[m] = np.where(g[:, None], im[m]*.6, im[m])
    nn = N[np.maximum(i, 0)]; nn = nn*np.where((nn*D).sum(1, keepdims=True) > 0, -1, 1); sh = .55+.6*np.clip((nn*SUN).sum(1), 0, 1); im = np.where(ok[:, None], im*sh[:, None], im); steep = ok & (k == 1) & (np.abs(nn[:, 1]) < .7); im[steep] = im[steep]*.5+np.array([150, 130, 104.])*.5*sh[steep][:, None]
    fog = np.where(ok, 1-np.exp(-tt/9000), 0)[:, None]; im = im*(1-fog)+sky*fog; return np.clip(im, 0, 255).astype(np.uint8).reshape(h, w, 3)
def sheet(A, path, **k): v = [shot(*a, **k) for a in A]; v += [v[0]*0]*(len(v) % 2); cv2.imwrite(path, np.vstack([np.hstack(v[i:i+2]) for i in range(0, len(v), 2)])[..., ::-1])
if __name__ == '__main__':
    sheet([((-190, 242, -3270), (100, 60, 1200)), ((640, 9, -1770), (900, 0, -1830)), ((700, 60, -2620), (640, 90, -2760)), ((560, 262, -3562), (400, 258, -3480)), ((0, 420, -200), (0, 130, -3000)), ((-1100, 230, -3385), (-1330, 195, -3180))], '/tmp/hv.png', back=True)
