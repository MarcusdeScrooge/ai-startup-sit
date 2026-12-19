import sys,subprocess,numpy as np,cv2
sys.path.insert(0,'/home/claude/tools')
COL={'Paint':(0.95,0.45,0.1),'Glass':(0.1,0.13,0.17),'Basalt':(0.1,0.1,0.11),'Inox':(0.72,0.72,0.75),'Lens':(0.8,0.12,0.08),'Diode':(1,0.95,0.8),'Xenon':(0.9,0.92,1)}
def rot(yaw,pitch):
    cy,sy=np.cos(yaw),np.sin(yaw); cp,sp=np.cos(pitch),np.sin(pitch)
    return np.array([[1,0,0],[0,cp,-sp],[0,sp,cp]])@np.array([[cy,0,sy],[0,1,0],[-sy,0,cy]])
def render(tris,cols,yaw,pitch,W=960,H=540,scale=None,center=None):
    # tris: (N,3,3) world; cols (N,3) base colors
    R=rot(yaw,pitch); t=tris@R.T
    L=np.array([0.3,0.85,-0.45]); L/=np.linalg.norm(L)
    n=np.cross(t[:,1]-t[:,0],t[:,2]-t[:,0]); n/=np.linalg.norm(n,axis=1)[:,None]+1e-9
    lam=np.abs(n@L); view=np.abs(n[:,2])
    c=cols*(0.3+0.6*lam[:,None])+0.15*view[:,None]**8
    xy=t[:,:,:2]; mn=xy.reshape(-1,2).min(0); mx=xy.reshape(-1,2).max(0)
    if center is None: center=(mn+mx)/2
    if scale is None: scale=0.9*min(W/(mx-mn)[0],H/(mx-mn)[1])
    sx=(t[:,:,0]-center[0])*scale+W/2; sy=H/2-(t[:,:,1]-center[1])*scale
    buf=np.concatenate([np.stack([sx,sy,t[:,:,2]],-1).reshape(-1,9),c],1).astype(np.float32)
    out=subprocess.run(['/home/claude/tools/zr',str(W),str(H)],input=buf.tobytes(),capture_output=True).stdout
    hdr=out.index(b'255\n')+4
    return np.frombuffer(out[hdr:],np.uint8).reshape(H,W,3)
def car_tris(parts,paint=(0.95,0.45,0.1)):
    T=[];C=[]
    for r in parts:
        v=np.array(r[2]).reshape(-1,3); f=np.array(r[3]).reshape(-1,3)-1
        if len(f)==0: continue
        T.append(v[f]); C.append(np.tile(np.array(paint if r[1]=='Paint' else COL.get(r[1],(.5,.5,.5))),(len(f),1)))
    return np.concatenate(T),np.concatenate(C)
if __name__=='__main__':
    from mesh import load
    p,lv,out=sys.argv[1],int(sys.argv[2]),sys.argv[3]
    T,C=car_tris(load(p,lv))
    views=[(215,-15),(35,-12),(270,0),(180,-89)]
    ims=[render(T,C,np.radians(y),np.radians(pp)) for y,pp in views]
    g=np.vstack([np.hstack(ims[:2]),np.hstack(ims[2:])])
    cv2.putText(g,f'{p} LOD{lv}: {len(T)} tris',(20,40),cv2.FONT_HERSHEY_SIMPLEX,1.2,(0,0,0),2)
    cv2.imwrite(out,cv2.cvtColor(g,cv2.COLOR_RGB2BGR))
