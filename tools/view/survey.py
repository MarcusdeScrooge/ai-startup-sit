"""Quick look at a raw Sketchfab glb: primitives with material name, node name, tris, bbox; plus a culled preview."""
import sys,numpy as np,cv2; sys.path.insert(0,'/home/claude/tools'); import gltf,zrender,carview
j,b,P=gltf.prims(sys.argv[1])
allv=np.concatenate([p['v'] for p in P]); lo,hi=allv.min(0),allv.max(0)
print('prims',len(P),'tris',sum(len(p['f']) for p in P),'bbox',np.round(lo,2),np.round(hi,2))
if len(sys.argv)>3:
    rows={}
    for p in P:
        k=(p['matname'],p['names'][-1][:28]); rows[k]=rows.get(k,0)+len(p['f'])
    for (m,n),t in sorted(rows.items(),key=lambda x:-x[1])[:int(sys.argv[3])]: print(f'  {t:6d} {m[:30]:30s} {n}')
T=np.concatenate([p['v'][p['f']] for p in P]); C=[]
for p in P:
    import carprep
    col=carprep.tex_mean(j,b,p['mat']) if p['mat'] is not None else np.array([.6,.6,.6])
    C.append(np.tile(col,(len(p['f']),1)))
C=np.concatenate(C)
# normalise to a 16-long box for the camera
T=(T-(lo+hi)/2)/(hi-lo).max()*16
ims=[carview.view(T,C,y,p,480,300) for y,p in ((0.6,-0.4),(2.5,-0.4),(0,-1.4),(1.57,0))]
cv2.imwrite(sys.argv[2],np.vstack([np.hstack(ims[:2]),np.hstack(ims[2:])])[...,::-1])
