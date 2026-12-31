"""side profile and plan picture of each body: outermost category from above and from the left."""
import sys; sys.path[:0]=['/home/claude/view_cabin']
import numpy as np, cv2, bodies, rt
COL={'P':(200,120,60),'G':(255,200,60),'K':(60,60,60),'C':(220,220,220),'N':(90,60,160),'I':(60,160,60),'X':(160,60,160),'E':(20,20,120),'U':(120,120,20),'L':(0,255,255),'J':(0,255,255),'R':(0,0,255),'V':(0,0,255),'A':(0,140,255)}
def maps(car,st=.04):
    P=[p for p in bodies.load(car) if p['kind']!='W']; tri=np.concatenate([p['v'][p['f']] for p in P]); cat=np.concatenate([np.full(len(p['f']),ord(p['cat'])) for p in P])
    S=rt.Scene(tri,(cat!=ord('G')).astype(int)); i=bodies.info(car); zs=np.arange(-9.6 if car in bodies.STREET+['wagon71'] else -6,5,st); xs=np.arange(-4.6,4.6,st); ys=np.arange(0,7 if car!='titan' else 10.6,st); up=9. if car!='titan' else 13. # R150: the bus sits on its nose, the big truck is high
    Z,X=np.meshgrid(zs,xs); o=np.stack([X.ravel(),np.full(X.size,up),Z.ravel()],1); id,t,_=S.trace(o,np.tile([0,-1.,0],(X.size,1))); top=np.where(id>=0,up-t,0).reshape(X.shape); tc=np.where(id>=0,cat[id],0).reshape(X.shape)
    Z,Y=np.meshgrid(zs,ys); o=np.stack([np.full(Y.size,-9.),Y.ravel(),Z.ravel()],1); id,t,_=S.trace(o,np.tile([1.,0,0],(Y.size,1))); side=np.where(id>=0,-9+t,9).reshape(Y.shape); sc=np.where(id>=0,cat[id],0).reshape(Y.shape)
    return dict(zs=zs,xs=xs,ys=ys,top=top,tc=tc,side=side,sc=sc,info=i)
def pic(c): 
    im=np.zeros(c.shape+(3,),np.uint8)
    for k,v in COL.items(): im[c==ord(k)]=v
    return im
if __name__=='__main__':
    rows=[]
    for car in (sys.argv[1].split(',') if len(sys.argv)>1 else bodies.BODY):
        m=maps(car,.05); a=pic(m['tc']); b=pic(m['sc'])[::-1]; b=np.vstack([np.zeros((44,b.shape[1],3),np.uint8),b]); a=a[:b.shape[0]] if a.shape[0]>b.shape[0] else np.vstack([a,np.zeros((b.shape[0]-a.shape[0],a.shape[1],3),np.uint8)])
        r=np.hstack([b,a]); cv2.putText(r,car,(5,16),0,.5,(255,255,255),1); 
        for z in range(-6,5): x=int((z+6)/.05); cv2.line(r,(x,40),(x,44),(255,255,255),1)
        rows.append(r)
    while len(rows)%4: rows.append(rows[0]*0)
    cv2.imwrite('/home/claude/view_cabin/sect.png',np.vstack([np.hstack(rows[i:i+4]) for i in range(0,len(rows),4)]))
