"""Smooth-shaded preview (uses the exported NORMALs, like the engine): glossy light bands show dents and bad normals.
usage: shadeview.py out.png kit.glb... [CLOSE=1 for quarter close-up]"""
import sys, os, numpy as np, cv2, subprocess
sys.path.insert(0,'/home/claude/tools'); import gltf, zrender
IDR='/home/claude/tools/idr'
GL={'G':(.12,.16,.2),'L':(.95,.95,.9),'R':(.8,.05,.05),'A':(1,.6,.2),'J':(.8,.85,.9),'V':(.7,.08,.08),'K':(.06,.06,.07),'C':(.8,.8,.82),'T':(.05,.05,.05),'M':(.6,.6,.63),'N':(.25,.05,.04),'I':(.15,.14,.13),'E':(.25,.25,.27),'U':(.12,.12,.13),'X':(.3,.3,.32)}
def load(p,paint):
    j,b,P=gltf.prims(p);V=[];N=[];C=[]
    for q in P:
        n=q['names'][-1]
        if n=='REF' or not len(q['f']): continue
        cat={'S':1,'Q':3,'O':2,'W':3,'H':1}.get(n[0]); cat=n[cat] if cat else 'X'
        if cat in os.environ.get('HIDE',''): continue
        na=q['p']['attributes'].get('NORMAL'); v=q['v'];f=q['f']
        nn=gltf.acc(j,b,na).astype(float) if na is not None else None
        t=v[f]; fn=np.cross(t[:,1]-t[:,0],t[:,2]-t[:,0]); fn/=np.linalg.norm(fn,axis=1,keepdims=True)+1e-12
        V.append(t); N.append(nn[f] if nn is not None else np.repeat(fn[:,None],3,1)); C.append(np.tile(np.array(paint if cat=='P' else GL.get(cat,(.4,.4,.4)),float),(len(t),1)))
    return np.concatenate(V),np.concatenate(N),np.concatenate(C)
def render(T,N,C,yaw,pitch,W,H,c,span):
    R=zrender.rot(yaw,pitch);t=T@R.T;n=np.cross(t[:,1]-t[:,0],t[:,2]-t[:,0]);keep=n[:,2]<0;t=t[keep];nn=(N[keep])@R.T;C=C[keep]
    c=np.asarray(c)@R.T;s=min(W,H)/span;sx=-(t[...,0]-c[0])*s+W/2;sy=-(t[...,1]-c[1])*s+H/2
    rec=np.zeros(len(t),dtype=[('v','<f4',(9,)),('id','<i4')]);rec['v']=np.stack([sx,sy,t[...,2]],-1).reshape(-1,9);rec['id']=np.arange(len(t))
    out=subprocess.run([IDR,str(W),str(H)],input=rec.tobytes(),capture_output=True).stdout
    ib=np.frombuffer(out[:W*H*4],np.int32).reshape(H,W);img=np.full((H,W,3),.8);yy,xx=np.where(ib>=0);k=ib[yy,xx]
    x0,y0,x1,y1,x2,y2=sx[k,0],sy[k,0],sx[k,1],sy[k,1],sx[k,2],sy[k,2];px=xx+.5;py=yy+.5
    a=(x1-x0)*(y2-y0)-(x2-x0)*(y1-y0);a=np.where(np.abs(a)<1e-12,1e-12,a)
    w0=((x1-px)*(y2-py)-(x2-px)*(y1-py))/a;w1=((x2-px)*(y0-py)-(x0-px)*(y2-py))/a;w2=1-w0-w1
    m=nn[k,0]*w0[:,None]+nn[k,1]*w1[:,None]+nn[k,2]*w2[:,None];m/=np.linalg.norm(m,axis=1,keepdims=True)+1e-9
    up=np.array([0,1,0])@R.T; L=np.array([.4,.8,-.45]);L/=np.linalg.norm(L)
    d=np.clip(m@L,0,1); view=np.array([0,0,-1.]);r=2*(m@view)[:,None]*m-view; ry=r@up
    sky=np.clip(.5+.5*np.tanh(ry*9),0,1)*(.55+.45*np.clip(ry,0,1)) # horizon reflection: shows waviness
    fres=.12+.5*(1-np.clip(m@view,0,1))**4
    col=C[k]*(.25+.75*d)[:,None]*(1-fres[:,None])+sky[:,None]*fres[:,None]
    img[yy,xx]=np.clip(col,0,1);return (img*255).astype(np.uint8)
if __name__=='__main__':
    rows=[]
    for p in sys.argv[2:]:
        name=os.path.basename(p)[:-4]; T,N,C=load(p,(.62,.06,.05)); pts=T.reshape(-1,3);lo,hi=pts.min(0),pts.max(0);c=(lo+hi)/2;c[1]=hi[1]*.45
        sp=(hi[2]-lo[2])*.62
        a=[render(T,N,C,y,-.28,900,520,c,sp) for y in (.65,2.5)]
        r=np.hstack(a).copy();cv2.putText(r,name,(8,26),0,.8,(0,0,0),2);rows.append(r)
    cv2.imwrite(sys.argv[1],np.vstack(rows)[...,::-1])
