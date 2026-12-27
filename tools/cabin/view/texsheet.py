import sys,glob,os; sys.path[:0]=['/home/claude/work','/home/claude/work/crash80']; A=sys.argv; sys.argv=['x']
import cv2,numpy as np,glbv
F=sorted(glob.glob(A[1])); S=int(A[3]) if len(A)>3 else 330; C=int(A[4]) if len(A)>4 else 7; ims=[]
for f in F:
    p,t=glbv.load(f)
    for i,x in enumerate(t):
        x=np.asarray(x); x=x if x.dtype==np.uint8 else (np.clip(x,0,1)*255).astype(np.uint8); x=x[...,:3][...,::-1]; im=cv2.resize(x,(S,S),interpolation=cv2.INTER_AREA); cv2.putText(im,os.path.basename(f)[4:-4]+' %d'%i,(4,14),0,.42,(0,0,255),1,cv2.LINE_AA); ims.append(im)
print(len(F),'files',len(ims),'pictures'); n=C*C
for k in range(0,len(ims),n):
    q=ims[k:k+n]; q+=[np.zeros_like(ims[0])]*(-len(q)%C); cv2.imwrite(A[2]+'_%d.jpg'%(k//n),np.vstack([np.hstack(q[i:i+C]) for i in range(0,len(q),C)]),[1,84])
