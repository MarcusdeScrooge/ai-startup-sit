"""hl2.py src.glb out.png regex1 regex2 ... : source model, materials matching regex i in colour i (red, green, blue, yellow, magenta, cyan)"""
import sys,re;sys.path.insert(0,'/home/claude/tools');import gltf,numpy as np,cv2,zrender
j,b,P=gltf.prims(sys.argv[1]); rx=sys.argv[3:]
cols=[(.9,.1,.1),(.1,.8,.1),(.15,.3,1),(.95,.85,.1),(.9,.1,.9),(.1,.9,.9)]
T=[];C=[]
for p in P:
    t=p['v'][p['f']]; T.append(t); c=(.7,.7,.72)
    for i,r in enumerate(rx):
        if re.search(r,p['matname'] or ''): c=cols[i]; break
    C.append(np.tile(c,(len(t),1)))
T=np.concatenate(T);C=np.concatenate(C)
ims=[zrender.render(T,C,y,p,640,360) for y,p in ((0.6,-0.4),(2.5,-0.4),(0,-1.5),(-1.5708,-0.05))]
cv2.imwrite(sys.argv[2],np.vstack([np.hstack(ims[:2]),np.hstack(ims[2:])])[...,::-1])
