"""Side views of raw models with a red marker at the +Z end and a blue one at +X, to read orientation."""
import sys,numpy as np,cv2; sys.path.insert(0,'/home/claude/tools'); import gltf,carview,carprep
def cube(c,s):
    v=np.array([[x,y,z] for x in (-s,s) for y in (-s,s) for z in (-s,s)])+c
    f=[[0,1,3],[0,3,2],[4,6,7],[4,7,5],[0,4,5],[0,5,1],[2,3,7],[2,7,6],[0,2,6],[0,6,4],[1,5,7],[1,7,3]]
    return v[np.array(f)]
out=[]
for name in sys.argv[2:]:
    j,b,P=gltf.prims(f'/home/claude/cand/{name}.glb')
    T=np.concatenate([p['v'][p['f']] for p in P]); C=[]
    for p in P:
        col=carprep.tex_mean(j,b,p['mat']) if p['mat'] is not None else np.array([.6,.6,.6]); C.append(np.tile(col,(len(p['f']),1)))
    C=np.concatenate(C); lo,hi=T.reshape(-1,3).min(0),T.reshape(-1,3).max(0); c=(lo+hi)/2; s=(hi-lo).max()
    T=(T-c)/s*16
    m1=cube(np.array([0,0,8.5]),.6); m2=cube(np.array([8.5,0,0]),.6); m3=cube(np.array([0,8.5,0]),.6)
    T=np.concatenate([T,m1,m2,m3]); C=np.concatenate([C,np.tile([1,0,0],(12,1)),np.tile([0,0,1],(12,1)),np.tile([0,1,0],(12,1))])
    im=np.ascontiguousarray(carview.view(T,C,0.7,-0.45,480,300,cull=False)).copy()
    cv2.putText(im,name,(8,22),cv2.FONT_HERSHEY_SIMPLEX,.6,(0,0,0),2); out.append(im)
while len(out)%2: out.append(np.zeros_like(out[0])+255)
rows=[np.hstack(out[i:i+2]) for i in range(0,len(out),2)]
cv2.imwrite(sys.argv[1],np.vstack(rows)[...,::-1])
