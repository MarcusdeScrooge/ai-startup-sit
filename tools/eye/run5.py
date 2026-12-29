import sys; sys.path.insert(0,'/home/claude/eye'); import hill as X; from hill import *; from run4 import A,B
NEW={1280:(82,87,60),1284:(74,82,55),1360:(106,95,75),896:(116,111,104),1296:(190,178,152),0:(60,90,100)}; o=[]
for v,road in ((4,(760,-3000,1)),(4,(560,-3150,-1))):
    X.ROAD=road; X.LEAF=(.80,.76,.70); cam,T,U,C,M=X.build(v,NEW); car(cam,T,U,C,M); load((T,U,C,M)); row=[]
    for w,p in (A,B): world(w); row.append(post(shot(cam,W=1000,H=750,spp=2),*p))
    o.append(np.hstack(row))
cv2.imwrite('/tmp/hill2.jpg',cv2.resize(np.vstack(o),(1600,1200),interpolation=cv2.INTER_AREA),[1,88])
