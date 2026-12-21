"""hl.py car matregex out.png: source car with the matching materials in red (carprep3 space)"""
import sys,re;sys.path.insert(0,'/home/claude/tools');import carprep3,cars3_cfg,numpy as np,zrender,cv2
name,rx,out=sys.argv[1],sys.argv[2],sys.argv[3]
import build_all
cfg=cars3_cfg.CARS[name]; items,_=carprep3.prep(build_all.SRCFILE.get((name,'full')) or build_all.SRCFILE.get((name,'lod')),cfg)
T=[];C=[]
for it in items:
    t=it[1][it[2]]; T.append(t)
    C.append(np.tile([.9,.1,.1] if re.search(rx,it[5]) else [.6,.6,.62],(len(t),1)))
T=np.concatenate(T);C=np.concatenate(C)
ims=[zrender.render(T,C,y,p,640,360) for y,p in ((0.6,-0.4),(2.5,-0.4),(3.14159,-0.35),(-1.5708,-0.05))]
cv2.imwrite(out,np.vstack([np.hstack(ims[:2]),np.hstack(ims[2:])])[...,::-1])
