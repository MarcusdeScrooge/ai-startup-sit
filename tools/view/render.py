import sys,numpy as np
sys.path.insert(0,'/home/claude/tools')
from mesh import load
import matplotlib; matplotlib.use('Agg')
import matplotlib.pyplot as plt
from matplotlib.collections import PolyCollection
COL={'Paint':(0.95,0.45,0.1),'Glass':(0.12,0.15,0.2),'Basalt':(0.12,0.12,0.13),'Inox':(0.7,0.7,0.72),'Lens':(0.85,0.15,0.1),'Diode':(1,0.95,0.8),'Xenon':(0.9,0.92,1)}
def rot(yaw,pitch):
    cy,sy=np.cos(yaw),np.sin(yaw); cp,sp=np.cos(pitch),np.sin(pitch)
    Ry=np.array([[cy,0,sy],[0,1,0],[-sy,0,cy]]); Rx=np.array([[1,0,0],[0,cp,-sp],[0,sp,cp]])
    return Rx@Ry
def draw(ax,parts,yaw,pitch,color):
    P=[];C=[]
    R=rot(yaw,pitch); L=np.array([0.4,0.8,-0.5]); L/=np.linalg.norm(L)
    for r in parts:
        v=np.array(r[2]).reshape(-1,3); f=np.array(r[3]).reshape(-1,3)-1
        if len(f)==0: continue
        w=v@R.T
        t=w[f]
        n=np.cross(t[:,1]-t[:,0],t[:,2]-t[:,0]); nn=np.linalg.norm(n,axis=1)+1e-9; n/=nn[:,None]
        nl=n@R.T if False else n
        base=np.array(COL.get(r[1],(.5,.5,.5)) if r[1]!='Paint' else color)
        sh=np.abs(n@L)*0.75+0.25
        spec=np.clip(n@L,0,1)**20*0.4 if r[1] in('Paint','Glass','Inox') else 0
        c=np.clip(base[None]*sh[:,None]+np.array(spec)[...,None] if np.ndim(spec) else base[None]*sh[:,None],0,1)
        for i in range(len(t)):
            P.append((t[i,:,2].mean(),t[i,:,:2],c[i]))
    P.sort(key=lambda p:-p[0])
    pc=PolyCollection([p[1] for p in P],facecolors=[p[2] for p in P],edgecolors=[p[2] for p in P],linewidths=0.2)
    ax.add_collection(pc); ax.autoscale(); ax.set_aspect('equal'); ax.axis('off')
def sheet(prefix,level,out,color=(0.95,0.45,0.1)):
    parts=load(prefix,level)
    fig,axs=plt.subplots(2,2,figsize=(16,9),facecolor=(0.82,0.84,0.87))
    views=[(np.radians(215),np.radians(-18)),(np.radians(35),np.radians(-15)),(np.radians(270),0),(np.radians(180),np.radians(-89))]
    for ax,(y,p) in zip(axs.flat,views): ax.set_facecolor((0.82,0.84,0.87)); draw(ax,parts,y,p,color)
    fig.suptitle(f'{prefix} LOD{level}: {sum(len(r[3])//3 for r in parts)} tris',fontsize=16)
    plt.tight_layout(); fig.savefig(out,dpi=90); plt.close(fig)
if __name__=='__main__':
    sheet(sys.argv[1],int(sys.argv[2]),sys.argv[3])
