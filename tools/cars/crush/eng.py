# the damaged car as the ENGINE draws it: lining N removed from painted cars, sheets with their own back stay one-sided, everything else both sides
import sys,re,glob,os; sys.path[:0]=['/home/claude/work','/home/claude/work/crash80']
import numpy as np,cv2,holes,lab
G=open('/home/claude/ai-startup-sit/src_r55/Geometry.lua').read(); i=G.index('local SHEETS={'); S={m[1]:set(m[2].split()) for m in re.finditer(r'(\w+_[vt]3)="([^"]*)"',G[i:G.index('G.SHEETS=SHEETS')])}
TEAR={'BF':('front',.5),'HD':('front',.72),'TK':('rear',.7),'BR':('rear',.5)}
def engine(name,P):
    own=S.get(name,set()); paint=any(p['cat']=='P' for p in P); out=[]
    for p in P:
        if p['cat']=='N' and paint: continue
        out.append(p)
        if p['cat']!='G' and not (p['name'] in own or p['name'].split('_')[0] in own):
            q=dict(p); q['T']=p['T'][:,[0,2,1]]; q['N']=-p['N'][:,[0,2,1]]; q['U']=p['U'][:,[0,2,1]]; out.append(q)
    return out
def enclosed(im,bg):
    m=(np.abs(im.astype(int)-bg.astype(int)).sum(2)==0).astype(np.uint8); h,w=m.shape; f=np.pad(m,1,constant_values=1); mask=np.zeros((h+4,w+4),np.uint8); cv2.floodFill(f,mask,(0,0),2); return f[1:-1,1:-1]==1
CASES=[('nose 110',lambda d:[lab.dent(d,110,-.4,1)],0,('QBF',),(150,)),('nose 170',lambda d:[lab.dent(d,170,.2,1)],0,('QBF','QHD'),(160,)),('side 120',lambda d:[lab.dent(d,120,-1,.1,True)],0,(),(110,)),('tail 130',lambda d:[lab.dent(d,130,.3,-1)],0,('QBR',),(-30,)),('rolled',lambda d:[lab.dent(d,60,1,.1,True),lab.dent(d,60,-1,-.2,True)],.7,(),(215,))]
def run(names,W=460,H=300,keep=()):
    rows=[]; tab=[]
    for n in names:
        c=lab.Car(n); r=[]; ims=[]
        for t,d,roof,hide,yaws in CASES:
            P=engine(n,c.bent(d(c.dims),roof,hide)); O=[dict(p,c=list(p['c'][:3])+[1]) for p in P]
            im=holes.view(P,c.tex,yaws[0],14,W,H,0); pk=holes.view(P,c.tex,yaws[0],14,W,H,1); e=holes.view(O,c.tex,yaws[0],14,W,H,0); bg=holes.view([],c.tex,0,0,W,H,0) if False else None
            m=(pk==[255,0,255]).all(2)
            k=np.zeros(m.shape,bool)
            r.append(int(m.sum())); v=im.copy(); v[m]=(255,0,255); cv2.putText(v,f'{n} {t} {r[-1]}',(6,14),0,.42,(0,0,255),1,cv2.LINE_AA); ims.append(v)
        tab.append((sum(r),n,r)); rows.append(np.hstack(ims))
    return tab,rows
if __name__=='__main__':
    names=sys.argv[2:] or sorted(os.path.basename(f)[:-4] for f in glob.glob('/home/claude/work/cars/*_v3.glb'))
    tab,rows=run(names); 
    for t in sorted(tab,reverse=True): print(t)
    o=np.argsort([-t[0] for t in tab])[:8]; cv2.imwrite(sys.argv[1],cv2.resize(np.vstack([rows[i] for i in o]),None,fx=.8,fy=.8,interpolation=cv2.INTER_AREA))
