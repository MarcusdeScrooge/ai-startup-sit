import cockpit,holes,cv2,numpy as np,sys
def one(n,mode,W=420,H=300):
    p,_=holes.prep('cars/%s.glb'%n);cockpit.KEEPX='X' if not any(x['cat']=='P' for x in p) else ''
    return cockpit.scene(n,mode,W,H)
if __name__=='__main__':
    ims=[]
    for n in sys.argv[2:]:
        try:a,b=one(n,0)
        except Exception as e:print(n,e);continue
        cv2.putText(a,n+' '+b['use'],(6,14),0,.45,(0,0,255),1);ims.append(a)
    while len(ims)%5:ims.append(np.zeros_like(ims[0]))
    cv2.imwrite(sys.argv[1],np.concatenate([np.concatenate(ims[i:i+5],1) for i in range(0,len(ims),5)],0))
