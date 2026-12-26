import sys,holes,cv2,numpy as np
rows=[]
for n in sys.argv[2:]:
    parts,tex=holes.prep('cars/%s.glb'%n)
    for p in parts:
        if p['cat']=='N':
            c=np.array([0,1,0]);p['T']=(c+(p['T']-c)*.99).astype(np.float32)
    r=[]
    for m in (2,0):
        for y,pi in ((215,12),(20,10)):
            r.append(holes.view(parts,tex,y,pi,480,270,m))
    t=np.concatenate(r,1);cv2.putText(t,n+'  now | now | fixed | fixed',(6,16),0,.5,(0,0,0),1,cv2.LINE_AA);rows.append(t)
cv2.imwrite(sys.argv[1],np.concatenate(rows,0))
