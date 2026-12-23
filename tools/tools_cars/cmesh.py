"""ctypes front of mesh.c"""
import ctypes,numpy as np
L=ctypes.CDLL('/home/claude/tools/mesh.so')
P=lambda a,t:a.ctypes.data_as(ctypes.POINTER(t))
L.qem.argtypes=[ctypes.POINTER(ctypes.c_double),ctypes.c_int,ctypes.POINTER(ctypes.c_int),ctypes.c_int,ctypes.POINTER(ctypes.c_int),ctypes.POINTER(ctypes.c_float),ctypes.POINTER(ctypes.c_float),ctypes.c_int,ctypes.c_char_p,ctypes.c_double]
def weld(T,tol=2e-4):
    """triangle soup (n,3,3) -> points, faces (degenerate faces keep repeated indices)"""
    p=T.reshape(-1,3); _,first,inv=np.unique(np.round(p/tol).astype(np.int64),axis=0,return_index=True,return_inverse=True)
    return p[first].copy(),inv.reshape(-1,3).astype(np.int32)
def orient(F,grp):
    F=np.ascontiguousarray(F,np.int32).copy(); g=np.ascontiguousarray(grp,np.int32); out=np.zeros(len(F),np.int32)
    n=L.orient(P(F,ctypes.c_int),len(F),P(g,ctypes.c_int),P(out,ctypes.c_int)); return F,out,n
def qem(V,F,label,weight,limit,target,border=2.):
    """returns V,F(all rows),alive mask"""
    V=np.ascontiguousarray(V,np.float64).copy(); F=np.ascontiguousarray(F,np.int32).copy(); lb=np.ascontiguousarray(label,np.int32); w=np.ascontiguousarray(np.broadcast_to(weight,len(F)),np.float32); lm=np.ascontiguousarray(np.broadcast_to(limit,len(F)),np.float32)
    al=((F[:,0]!=F[:,1])&(F[:,1]!=F[:,2])&(F[:,0]!=F[:,2])).astype(np.int8)
    L.qem(P(V,ctypes.c_double),len(V),P(F,ctypes.c_int),len(F),P(lb,ctypes.c_int),P(w,ctypes.c_float),P(lm,ctypes.c_float),int(target),al.ctypes.data_as(ctypes.c_char_p),float(border))
    return V,F,al.astype(bool)
def dirs(n=96):
    i=np.arange(n)+.5; phi=np.arccos(1-2*i/n); th=np.pi*(1+5**.5)*i
    return np.stack([np.cos(th)*np.sin(phi),np.cos(phi),np.sin(th)*np.sin(phi)],1)
def visib(T,clear,W=1200,D=None,ylow=-.12):
    """pixels seen from the front, from the back, and the same from above the horizon only"""
    D=dirs() if D is None else D; T=np.ascontiguousarray(T.reshape(-1,9),np.float32); c=np.ascontiguousarray(clear,np.int8); D=np.ascontiguousarray(D,np.float32); o=[np.zeros(len(T),np.int32) for _ in range(4)]
    L.visib(P(T,ctypes.c_float),len(T),c.ctypes.data_as(ctypes.c_char_p),W,len(D),P(D,ctypes.c_float),ctypes.c_float(ylow),*[P(x,ctypes.c_int) for x in o]); return o
