import sys; ARG=sys.argv[1:]; sys.argv=['x']; sys.path[:0]=['/home/claude/work/shell81']
import fitview as F,numpy as np,cv2,holes,bodies,json
def pic(car,eye,yaw,pit,fov,W=430,H=270):
    o,l,g,tex=F.body(car); im=holes.view(o+l+g,tex,yaw,pit,W,H,2,persp=(np.array(eye),H/2/np.tan(np.radians(fov/2)))).copy(); cv2.putText(im,car,(6,16),0,.5,(0,0,255),1,cv2.LINE_AA); return im
def rear(car): d=bodies.meta(car); return pic(car,(d['width']*.42,d['height']*1.42,d['rear']+3.2),-22,20,42)
def front(car,dy=.7,dz=0): d=bodies.meta(car); e=json.loads(str(np.load('/home/claude/out_lod/'+car+'.npz')['info']))['eye']; return pic(car,(1.0,e[1]+dy,e[2]-7.2+dz),188,8,44)
if __name__=='__main__':
    L=ARG or list(bodies.BODY); R=[]
    for c in L: R.append(np.hstack([front(c),rear(c)]))
    while len(R)%3: R.append(np.zeros_like(R[0]))
    rows=[np.hstack(R[i:i+3]) for i in range(0,len(R),3)]
    for k in range(0,len(rows),7): cv2.imwrite(f'g{k//7}.jpg',np.vstack(rows[k:k+7]),[1,87])
