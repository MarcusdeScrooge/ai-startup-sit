from fp import *
R0=np.array([[0,0,-1],[1,0,0],[0,-1,0]],float); LONG=eul(0,.75,0)@eul(0,0,.40)@R0
def rig(kind,on={}):
    A=INFO[kind]; g=gun(kind,on); long='fore' in A
    g+=att('handR',(0,-.085,.045),eul(.28,0,0))
    if kind=='rocket': g+=att('handL',np.array(A['fore'])+np.array([0,0,.03]),eul(.05,0,0))
    elif kind=='six' or any(k in on for k in('vgrip','stub')):
        f=np.array(A['fore'] if kind=='six' else np.array(A['under'])+[0,-.2,0]); g+=att('handL',f,eul(.1,.3,0))
    elif long: g+=att('handL',np.array(A['fore'])+np.array([0,-.02,.0]),LONG)
    else: g+=att('handL',(-.03,-.13,.02),eul(.28,.25,.0),.98)
    return g
if __name__=='__main__':
    ims=[]
    T=.17
    for kind,on in (('rifle',{'silA':('muz',(0,0,T)),'holo':('opt',(0,0,0)),'vgrip':('under',(0,0,0))}),('ak',{'pbs':('muz',(0,0,.2)),'pso':('opt',(0,-.10,.0)),'drum':('muz',(0,-.10,1.73))}),('pistol',{'rmr':('opt',(0,0,0)),'silP':('muz',(0,0,.03)),'plight':('under',(0,0,0))}),('rocket',{}),('belt',{'reflex':('opt',(0,0,0)),'bipod':('under',(0,0,0))}),('six',{})):
        A=INFO[kind]; g=rig(kind,on); long='fore' in A
        s=A['sight']; o=[k for k in on if k in('holo','pso','rmr','reflex')]
        if o: s=A['opt'][1]+on[o[0]][1][1]+dict(holo=.19,pso=.345,rmr=.075,reflex=.2)[o[0]]
        x=.065 if kind=='rocket' else 0
        hip=move(g,eul(.0,.05,0),(.56,-.64,-.85) if kind=='rocket' else (.42,-.52,-1.0) if long else (.40,-.42,-1.08)); ads=move(g,np.eye(3),(x,-s,-1.0 if long else -1.35))
        ims.append(np.hstack([cv2.resize(persp(hip),(800,450)),cv2.resize(persp(ads,fov=50),(800,450))]))
    cv2.imwrite('out/fp1.jpg',np.vstack(ims))
