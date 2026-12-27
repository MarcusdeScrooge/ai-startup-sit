# the light interiors in their bodies: from the pavement, from the front, from above without the roof
import sys; ARG=sys.argv[1:]; sys.argv=['x']; sys.path[:0]=['/home/claude/work','/home/claude/work/crash80','/home/claude/view_cabin']
import numpy as np,cv2,holes,bodies,json,os,eng
import view3 as v
def body(car,glass=.30):
    f=bodies.BODY[car]; n=os.path.basename(f)[:-4]; parts,tex=holes.prep(f); paint=any(p['cat']=='P' for p in parts); g=[p for p in parts if p['cat']=='G']; o=[p for p in parts if p['cat']!='G']; o=eng.engine(n,o) if paint else v.both(o)
    for p in g: p['c']=[.02,.03,.03,glass]; p['tex']=-1
    return o,g,tex
def light(car,tex):
    d=np.load('/home/claude/out_lod/'+car+'.npz'); out=[]; tex=tex+[None]
    out=[]
    for w in 'IHLR':
        if w+'_v' in d: V_,F,N,U=(d[w+'_'+k].astype(float) for k in ('v','f','n','uv')); F=F.astype(int); out.append(dict(name={'I':'SI60_x','H':'HI0_x','L':'OLI1_x','R':'ORI1_x'}[w],cat='I',T=V_[F],N=N[F],U=U[F],c=[1,1,1,1],tex=len(tex)-1))
    im=d['img']; t=np.dstack([im,np.full(im.shape[:2],255,np.uint8)]); return out,t,json.loads(str(d['info']))
def sheet(car,W=460,H=330):
    o,g,tex=body(car); q=np.array(tex[0]).shape if tex else None; l,t,info=light(car,tex); 
    t=t if q is None or len(q)<3 or q[2]==4 else t[...,:3]; tex=tex+[t]
    d=bodies.meta(car); L,Wd,Ht=d['rear']-d['front'],d['width'],d['height']; e=info['eye']; row=[]
    views=((np.array([-Wd/2-3.4,Ht*1.0,e[2]-.2]),88,14,56,o+l+g),(np.array([-Wd*.30,Ht*1.30,d['front']*.62]),165,24,60,o+l+g),(np.array([-Wd*.75,Ht*1.9,e[2]+5.2]),38,38,56,l))
    for eye,yaw,pit,fov,parts in views: row.append(holes.view(parts,tex,yaw,pit,W,H,2,persp=(eye,H/2/np.tan(np.radians(fov/2)))).copy())
    s=np.hstack(row); cv2.putText(s,car,(6,16),0,.5,(0,0,255),1,cv2.LINE_AA); return s
if __name__=='__main__':
    R=[sheet(c) for c in ARG[1:]]; cv2.imwrite(ARG[0],np.vstack(R),[1,87])
