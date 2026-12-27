# finished bodies with the new insides, as the street sees them
import sys; ARG=sys.argv[1:]; sys.argv=['x']; sys.path[:0]=['/home/claude/work','/home/claude/work/crash80','/home/claude/view_cabin']
import numpy as np,cv2,holes,bodies,json,os,eng
import view3 as v
def body(car,glass=.30):
    n=os.path.basename(bodies.BODY[car])[:-4]; parts,tex=holes.prep('/home/claude/out_body/'+n+'.glb'); paint=any(p['cat']=='P' for p in parts); new=[p for p in parts if p['name'][:3] in('SI6','HI0') or p['name'][:4] in ('OLI1','ORI1','OLI2','ORI2')]; ids=[id(p) for p in new]; g=[p for p in parts if p['cat']=='G']; o=[p for p in parts if p['cat']!='G' and id(p) not in ids]; o=eng.engine(n,o) if paint else v.both(o)
    for p in g: p['c']=[.02,.03,.03,glass]; p['tex']=-1
    for p in new: p['c']=[1,1,1,1]
    return o,v.both(new),g,tex
def sheet(car,W=430,H=300):
    o,l,g,tex=body(car); d=bodies.meta(car); L,Wd,Ht=d['rear']-d['front'],d['width'],d['height']; e=json.loads(str(np.load('/home/claude/out_lod/'+car+'.npz')['info']))['eye']; row=[]
    views=((np.array([-Wd/2-3.2,Ht*1.02,e[2]-.2]),88,15,58,o+l+g),(np.array([Wd*.20,e[1]+1.6,d['front']*.62]),190,17,58,o+l+g),(np.array([Wd*.42,Ht*1.42,d['rear']+3.2]),-22,20,50,o+l+g))
    for eye,yaw,pit,fov,parts in views: row.append(holes.view(parts,tex,yaw,pit,W,H,2,persp=(eye,H/2/np.tan(np.radians(fov/2)))).copy())
    s=np.hstack(row); cv2.putText(s,car,(6,16),0,.5,(0,0,255),1,cv2.LINE_AA); return s
if __name__=='__main__':
    R=[sheet(c) for c in ARG[1:]]
    if len(R)>4:
        if len(R)%2: R.append(np.zeros_like(R[0]))
        R=[np.hstack(R[i:i+2]) for i in range(0,len(R),2)]
    cv2.imwrite(ARG[0],np.vstack(R),[1,87])
