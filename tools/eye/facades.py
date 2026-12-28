"""Facades of the city (R125): eight by eight windows a tile, painted with depth: reveals, sills with their shadow, frames, blinds, curtains and one
reflection of the sky and of the houses opposite that runs over all panes. The wall itself is left open (only shade, stains and joints lie on it), so the
brick or stone of the part shows. Glass always fills x .109-.891, y .156-.844 of a cell: the lit windows of the night (night_windows_*) fit.
usage: facades.py -> fac/r125_f_<type>.png"""
import numpy as np,cv2,os
O=os.path.join(os.path.dirname(os.path.abspath(__file__)),'fac'); os.makedirs(O,exist_ok=True)
N=2048; K=8; S=N//K; F=np.float32
def noise(cx,cy,seed):
    g=np.random.default_rng(seed).random((cy,cx)).astype(F); g=np.pad(g,2,mode='wrap'); sx,sy=N//cx,N//cy; q=cv2.resize(g,((cx+4)*sx,(cy+4)*sy),interpolation=cv2.INTER_CUBIC); return np.clip(q[2*sy:2*sy+N,2*sx:2*sx+N],0,1)
def fbm(cx,cy,o,seed): 
    a=0;t=0;k=1.
    for i in range(o): a=a+k*noise(cx*2**i,cy*2**i,seed+i); t+=k; k*=.5
    return a/t
def reflection(seed): # what the panes give back: bright sky above, the dark houses of the other side with their own rows of windows
    r=np.random.default_rng(seed); y=np.linspace(0,1,N,dtype=F)[:,None]; im=np.empty((N,N,3),F); cl=fbm(2,3,5,seed); 
    sky=np.array([.50,.57,.64],F)+(cl[...,None]-.5)*np.array([.42,.36,.30],F); im[:]=sky
    x=0 # towers from bottom to top of the tile (it repeats upwards: a skyline in it would show as stripes), gaps of sky between them
    while x<N:
        w=int(r.uniform(.05,.17)*N); tone=r.uniform(.07,.20); c=np.array([1,.94,.86],F)*tone if r.random()<.55 else np.array([.86,.95,1.08],F)*tone
        e=min(x+w,N); im[:,x:e]=c*(1+.25*(cl[:,x:e,None]-.5)); step=int(r.integers(30,52)); q=int(r.integers(2,4))
        for yy in range(int(r.integers(0,step)),N,step): im[yy:yy+step//q,x+6:e-6]*=float(r.choice([.72,1.18,1.3]))
        x+=w+int(r.uniform(.02,.12)*N)
    im=cv2.GaussianBlur(im,(0,0),4.5); return im
def paint(kind,seed):
    r=np.random.default_rng(seed); rgb=np.zeros((N,N,3),F); al=np.zeros((N,N),F); R=reflection(seed+50)
    P=dict(prewar=dict(frame=(.075,.07,.06),sill=(.60,.56,.49),mull=[(.5,.045)],trans=[.5],lintel=1),
        stone=dict(frame=(.10,.095,.085),sill=(.66,.62,.55),mull=[(.333,.03),(.667,.03)],trans=[.24],lintel=2),
        curtain=dict(frame=(.16,.17,.18),sill=None,mull=[(.5,.022)],trans=[.80],full=1,lintel=0),
        ribbon=dict(frame=(.13,.135,.14),sill=(.42,.43,.44),mull=[(.25,.02),(.5,.028),(.75,.02)],trans=[],wide=1,lintel=0),
        loft=dict(frame=(.045,.05,.05),sill=(.45,.41,.36),mull=[(.2,.014),(.4,.014),(.6,.014),(.8,.014)],trans=[.25,.5,.75],lintel=1),
        grid=dict(frame=(.30,.30,.30),sill=(.52,.52,.51),mull=[(.68,.03)],trans=[.82],lintel=0))[kind]
    yy,xx=np.mgrid[0:S,0:S].astype(F); u=(xx+.5)/S; v=(yy+.5)/S
    x0,x1,y0,y1=.109,.891,.156,.844
    if P.get('wide') or P.get('full'): x0,x1=0,1
    if P.get('full'): y0,y1=.115,1.
    s,b,s1,b1=x0,y0,x1,y1; fr=.030 if not P.get('full') else .016
    for j in range(K):
        for i in range(K):
            Y,X=j*S,i*S; c=np.zeros((S,S,3),F); a=np.zeros((S,S),F)
            # the wall: a shadow line at every storey, dirt that ran from the sill
            a_w=np.zeros((S,S),F); 
            if not P.get('full'):
                a_w=np.maximum(a_w,.34*np.exp(-((v-.035)/.010)**2)); light=.20*np.exp(-((v-.012)/.010)**2)
                run=np.clip((v-y1-.03)/.02,0,1)*np.exp(-np.clip(v-y1-.03,0,1)/.09)*(.35+.65*np.interp(u*30+i*9+j*5,np.arange(64),r.random(64))); a_w=np.maximum(a_w,.34*run*((u>x0)&(u<x1)))
                edge=np.minimum(np.abs(u-x0),np.abs(u-x1)); a_w=np.maximum(a_w,.22*np.exp(-edge/.018)*((v>y0)&(v<y1+.03)))
                a=a_w; m=light>a_w; a=np.where(m,light,a); c[m]=1.
            # sill and lintel
            if P['sill'] is not None:
                q=(u>x0-.022)&(u<x1+.022)&(v>y1)&(v<y1+.042); t=np.clip((v-y1)/.042,0,1); c[q]=(np.array(P['sill'],F)*(1.18-.55*t)[...,None])[q]; a[q]=1
                q=(u>x0-.02)&(u<x1+.02)&(v>=y1+.042)&(v<y1+.075); a[q]=np.maximum(a[q],(.62*(1-(v-y1-.042)/.033))[q]); c[q&(a>.2)]=0
            if P['lintel']:
                h=.050 if P['lintel']==1 else .070; q=(u>x0-.03)&(u<x1+.03)&(v>y0-h)&(v<y0); t=(v-y0+h)/h; k=np.array(P['sill'],F)*(.86+.16*(1-t))[...,None]
                if P['lintel']==2: k=k*(1-.35*np.exp(-((np.abs(u-.5)-.06)/.008)**2))[...,None]
                c[q]=k[q]; a[q]=.94
            if P.get('full'): # the floor behind the glass
                q=v<y0; c[q]=np.array([.085,.095,.105],F)*(1+.6*(v[q]/y0))[:,None]; a[q]=1
            # glass: the room behind it, then the reflection
            g=(u>x0)&(u<x1)&(v>y0)&(v<y1); gu=(u-x0)/(x1-x0); gv=(v-y0)/(y1-y0); room=np.empty((S,S,3),F); room[:]=np.array([.035,.036,.038],F)*(1+1.3*(1-gv))[...,None]
            z=r.random()
            if z<.36: # blinds, down to somewhere
                d=r.uniform(.18,.95); q=gv<d; t=r.uniform(.30,.52); k=np.array([1,.955,.87],F)*t*(.86+.14*np.sin(gv*S*.62))[...,None]; room[q]=k[q]; room[(gv>d)&(gv<d+.02)]=.09
            elif z<.58: # curtains at the sides
                w=r.uniform(.12,.34); q=(gu<w)|(gu>1-w); t=r.uniform(.20,.42); col=np.array([[1,.94,.84],[.86,.80,.74],[.72,.78,.86],[.95,.86,.70]][r.integers(4)],F); k=col*t*(.75+.25*np.sin(gu*62+r.random()*6))[...,None]; room[q]=k[q]
            elif z<.66: room+=np.array([.30,.20,.09],F)*np.exp(-((gu-r.uniform(.25,.75))**2+(gv-.32)**2)/.09)[...,None] # a lamp
            sh=int(r.integers(-26,27)); shy=int(r.integers(-18,19)); refl=np.roll(np.roll(R,-Y-shy,0),-X-sh,1)[:S,:S]
            f=.50+.16*r.random()+(.10 if P.get('full') else 0); G=room*(1-f*.55)+refl*f
            dep=.062 if not P.get('full') else .02 # the lintel throws its shadow into the opening, the left cheek too
            G=G*(1-.72*np.exp(-np.clip(v-y0,0,1)/dep))[...,None]*(1-(.45 if x0>0 else .0)*np.exp(-np.clip(u-x0,0,1)/.030))[...,None]
            c[g]=G[g]; a[g]=1
            # frames with a lit upper edge
            bar=np.zeros((S,S),F)
            if x0>0: bar=np.maximum(bar,((np.minimum(gu,1-gu)*(x1-x0)<fr)|(np.minimum(gv,1-gv)*(y1-y0)<fr)).astype(F))
            else: bar=np.maximum(bar,((np.minimum(gu,1-gu)<.012)|(np.minimum(gv,1-gv)*(y1-y0)<.020)).astype(F))
            for p,w in P['mull']: bar=np.maximum(bar,(np.abs(gu-p)<w/2).astype(F))
            for p in P['trans']: bar=np.maximum(bar,(np.abs(gv-p)<.016).astype(F))
            bar*=g; lit=cv2.GaussianBlur(bar,(0,0),1.1); gx=cv2.Sobel(lit,cv2.CV_32F,1,0); gy=cv2.Sobel(lit,cv2.CV_32F,0,1); sh_=cv2.GaussianBlur(np.roll(np.roll(bar,5,0),4,1),(0,0),2.4)*g*(1-bar)
            c*=(1-.55*sh_)[...,None]; fcol=np.array(P['frame'],F)*(1+np.clip(gy*.55+gx*.35,-.5,1.3))[...,None]*(1-.45*np.exp(-np.clip(v-y0,0,1)/.05))[...,None]; q=bar>0; c[q]=fcol[q]
            rgb[Y:Y+S,X:X+S]=c; al[Y:Y+S,X:X+S]=a
    if kind=='prewar' or kind=='loft': # some window units
        for _ in range(9 if kind=='prewar' else 4):
            i,j=r.integers(K),r.integers(K); X=int((i+r.choice([.22,.62]))*S); Y=int((j+.70)*S); w,h=int(.19*S),int(.13*S); rgb[Y:Y+h,X:X+w]=np.array([.50,.49,.46]); al[Y:Y+h,X:X+w]=1; rgb[Y+6:Y+h-6:5,X+5:X+w-5]=.22; rgb[Y+6:Y+h-6:5,X+5:X+w-5]=.2; rgb[Y+h:Y+h+7,X+3:X+w+3]*=.35
    dirt=np.clip((fbm(3,2,5,seed+9)-.5)*1.6,-1,1); m=al<.5; al=np.where(m,np.maximum(al,np.clip(dirt,0,1)*.22),al)
    q=al>.9; rgb[q]*=(1-.10*np.clip(dirt,-1,1)[q])[:,None]
    im=np.dstack([np.power(np.clip(rgb,0,1),1/1.55),al]); out=cv2.resize(im,(1024,1024),interpolation=cv2.INTER_AREA); u8=(np.clip(out,0,1)*255+.5).astype(np.uint8); cv2.imwrite(f'{O}/r125_f_{kind}.png',u8[...,[2,1,0,3]]); return u8
if __name__=='__main__':
    T=[]
    walls=dict(prewar=(122,74,58),stone=(176,166,148),curtain=(70,80,90),ribbon=(150,148,142),loft=(96,62,50),grid=(128,128,126))
    for n,k in enumerate(walls): u=paint(k,300+n*7).astype(F); a=u[...,3:]/255; w=u[...,:3]*a+np.array(walls[k])*(1-a); T.append(cv2.resize(w,(620,620),interpolation=cv2.INTER_AREA)[...,::-1])
    cv2.imwrite('/tmp/fac.jpg',np.vstack([np.hstack(T[:3]),np.hstack(T[3:])]),[1,90])
