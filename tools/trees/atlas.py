"""Leaf and bark pictures for the trees of the city (own drawing, no source photos). python3 atlas.py -> out/*.png
An atlas is 1024x1024: four sprays of leaves of 448 px in the left 896 columns and 896 rows (two bright, two shaded), bark in the last 128 columns."""
import numpy as np, cv2, os
S=3; CELL=448
def rgb(h): return np.array([(h>>16)&255,(h>>8)&255,h&255],float)
def leaf(kind,L):
    t=np.linspace(0,1,9)
    if kind=='plane': # five lobes like a plane tree
        p=[(0,0),(.12,.10),(.30,.42),(.36,.16),(.62,.34),(.66,.13),(1,0)]
    elif kind=='linden': p=[(0,0),(.05,.20),(.22,.36),(.48,.34),(.76,.17),(1,0)]
    else: p=[(0,0),(.15,.13),(.4,.19),(.7,.13),(1,0)]
    p=np.array(p,float); q=np.concatenate([p,p[-2:0:-1]*[1,-1]]); return q*L
def draw(im,al,poly,col,shade):
    q=np.round(poly*16).astype(np.int32)
    cv2.fillPoly(im,[q],tuple(float(c) for c in np.clip(col*shade,0,255)),cv2.LINE_AA,4); cv2.fillPoly(al,[q],255.,cv2.LINE_AA,4)
def rot(p,a): c,s=np.cos(a),np.sin(a); return p@np.array([[c,s],[-s,c]])
def twigs(im,al,rng,n,col,R,depth=2,w0=4.2,pb=.8,least=1):
    """a forked branch from the bottom middle to the rim; answers the points where leaves sit"""
    tips=[]
    def go(p,a,l,w,d):
        q=p; a0=a
        for k in range(5):
            a+=rng.normal(0,.13); r=q+np.array([np.cos(a),np.sin(a)])*l/5
            cv2.line(im,tuple(np.round(q*16).astype(int)),tuple(np.round(r*16).astype(int)),tuple(float(c) for c in col*(.75+.5*rng.random())),max(least,int(w*(1-k*.13))),cv2.LINE_AA,4)
            cv2.line(al,tuple(np.round(q*16).astype(int)),tuple(np.round(r*16).astype(int)),255.,max(least,int(w*(1-k*.13))),cv2.LINE_AA,4)
            q=r; tips.append((q.copy(),a,d))
            if d>0 and k>0:
                for sd in (-1,1):
                    if rng.random()<pb: go(q,a+sd*rng.uniform(.45,.95),l*rng.uniform(.42,.62),w*.55,d-1)
    c=np.array([R,R*2*.93])
    for a in np.linspace(-2.55,-.6,n): go(c+np.array([rng.normal(0,R*.05),0]),a+rng.normal(0,.08),R*rng.uniform(1.0,1.25)*(.74 if depth>2 else .66),S*w0,depth)
    return tips
def spray(kind,seed,green,light,bright,size=30,dens=1.,snow=False,bare=False):
    N=CELL*S; R=N/2; rng=np.random.default_rng(seed)
    im=np.zeros((N,N,3),np.float32); al=np.zeros((N,N),np.float32)
    wood=rgb(0x5b4c40)*.9
    tips=twigs(im,al,rng,5,wood,R,*((2,) if not bare else (3,6.4,.60,4)))
    L=size*S
    pts=[]
    for p,a,d in tips:
        for _ in range(max(1,int(round((3 if d<2 else 2)*dens)))):
            pts.append((p+rng.normal(0,L*.45,2),a+rng.normal(0,.9)))
    # a loose ball of leaves, ragged at the rim
    for _ in range(int(170*dens)):
        a=rng.uniform(0,2*np.pi); r=R*np.sqrt(rng.random())*rng.uniform(.62,.86)
        pts.append((np.array([R+np.cos(a)*r,R*.94+np.sin(a)*r*.92]),a+rng.normal(0,.8)))
    if not bare:
        order=np.argsort([p[1]*-1+rng.normal(0,R*.35) for p,_ in pts])[::-1]
        order=rng.permutation(len(pts)); n=len(order)
        for k,i in enumerate(order):
            p,a=pts[i]
            rr=np.hypot(p[0]-R,p[1]-R)/R
            if rr>.98-L/R*1.05 or rr>.62 and rng.random()<(rr-.62)*1.9: continue
            l=L*rng.uniform(.72,1.15); q=leaf(kind,l); q=q*[1,rng.uniform(.62,1.)]
            q=rot(q,a+rng.normal(0,.3))+p
            up=1-(p[1]/N); depth=k/n
            sh=bright*(.52+.50*depth)*(.80+.32*up)*rng.uniform(.88,1.12)
            col=green+(light-green)*np.clip(rng.normal(.35,.25)+.35*up*depth,0,1)
            draw(im,al,q,col,sh)
            tip=rot(np.array([[l*.96,0]]),0)
            m=q[len(q)//2]; cv2.line(im,tuple(np.round(p*16).astype(int)),tuple(np.round((p+(m-p)*.9)*16).astype(int)),tuple(float(c) for c in np.clip(col*sh*1.22,0,255)),max(1,S//2),cv2.LINE_AA,4)
    im=cv2.resize(im,(CELL,CELL),interpolation=cv2.INTER_AREA); al=cv2.resize(al,(CELL,CELL),interpolation=cv2.INTER_AREA)
    col=im/np.maximum(al[...,None]/255,1e-3); col=np.clip(col,0,255)
    if snow: # white lies on whatever looks up: the upper rim of every twig and leaf
        a=al/255; up=np.roll(a,3,0); up[:3]=0; rim=np.clip((a-up)*1.5,0,1); rim=cv2.GaussianBlur(rim,(0,0),1.0); rim=np.clip(rim*(2.4 if bare else 1.7),0,1)*(a>.3)
        n=cv2.resize(rng.random((28,28)).astype(np.float32),(CELL,CELL),interpolation=cv2.INTER_CUBIC); rim*=np.clip(n*1.7,.35,1)
        cap=cv2.GaussianBlur(a,(0,0),1.3); grow=np.clip(np.roll(cap,-3,0)*1.4-.35,0,1)*np.clip(n*1.6-.1,0,1)
        al=np.maximum(al,grow*255*.95); w=np.maximum(rim,np.clip(grow-a,0,1))[...,None]
        col=col*(1-w)+np.array([236,241,247])*bright**.35*w
    return col,al
def bleed(col,al):
    """colour of the nearest leaf under the empty pixels: no dark fringe when the picture is made smaller"""
    m=(al<24).astype(np.uint8); _,lab=cv2.distanceTransformWithLabels(m,cv2.DIST_L2,5,labelType=cv2.DIST_LABEL_PIXEL)
    ys,xs=np.where(m==0); t=np.zeros((lab.max()+1,3),np.float32); t[lab[ys,xs]]=col[ys,xs]; return np.where(m[...,None]>0,t[lab],col)
def bark(seed,base,snow=False):
    rng=np.random.default_rng(seed); W,H=128,1024
    n=np.zeros((H,W),np.float32)
    for f,a in ((8,.5),(16,.3),(32,.25),(64,.15)):
        g=rng.random((f*2+1,f)).astype(np.float32); g[-1]=g[0]; g=np.concatenate([g,g[:,:1]],1)
        n+=a*(cv2.resize(g,(W,H),interpolation=cv2.INTER_CUBIC)-.5)
    crack=np.zeros((H,W),np.float32)
    for _ in range(90):
        x=rng.uniform(0,W); y=rng.uniform(0,H); l=int(rng.uniform(40,170))
        for k in range(l):
            x+=rng.normal(0,.45); crack[int(y+k)%H,int(x)%W]=1
    crack=cv2.GaussianBlur(np.tile(crack,(1,3)),(0,0),1.1)[:,W:2*W]*2.2
    lum=1+.55*n-.5*np.clip(crack,0,1); c=rgb(base)[None,None]*lum[...,None]
    if snow:
        w=np.clip((n-.05)*3,0,.75)[...,None]; w[:, :70]*=0; w=cv2.GaussianBlur(w,(0,0),1.5); w=w[...,None] if w.ndim==2 else w; c=c*(1-w)+np.array([232,238,245])*w
    return np.clip(c,0,255)
def atlas(name,kind,green,light,base,seed,size=30,snow=False,bare=False,dens=1.):
    A=np.zeros((1024,1024,4),np.float32); A[...,:3]=rgb(base)
    for k,(x,y) in enumerate(((0,0),(1,0),(0,1),(1,1))):
        c,a=fir(seed+k,rgb(green),rgb(light),(1.,.97,.74,.66)[k],snow) if kind=='fir' else spray(kind,seed+k,rgb(green),rgb(light),(1.,.97,.77,.72)[k],size,dens,snow,bare); c=bleed(c,a)
        A[y*CELL:(y+1)*CELL,x*CELL:(x+1)*CELL,:3]=c; A[y*CELL:(y+1)*CELL,x*CELL:(x+1)*CELL,3]=np.clip(a*1.25,0,255)
    A[896:,:896,:3]=rgb(base); A[896:,:896,3]=255
    A[:,896:,:3]=bark(seed,base,snow); A[:,896:,3]=255
    os.makedirs('out',exist_ok=True); cv2.imwrite(f'out/{name}.png',cv2.cvtColor(A.astype(np.uint8),cv2.COLOR_RGBA2BGRA)); return A
def fir(seed,green,light,bright,snow):
    """one branch of a spruce, foot at the bottom middle, tip at the top; needles as short strokes"""
    N=CELL*S; rng=np.random.default_rng(seed); im=np.zeros((N,N,3),np.float32); al=np.zeros((N,N),np.float32)
    def line(p,q,c,w):
        a,b=tuple(np.round(np.array(p)*16).astype(int)),tuple(np.round(np.array(q)*16).astype(int)); cv2.line(im,a,b,tuple(float(x) for x in np.clip(c,0,255)),w,cv2.LINE_AA,4); cv2.line(al,a,b,255.,w,cv2.LINE_AA,4)
    shoots=[]
    def shoot(p,a,l,w,d):
        pts=[np.array(p,float)]
        for k in range(8): a+=rng.normal(0,.03); pts.append(pts[-1]+np.array([np.cos(a),np.sin(a)])*l/8)
        shoots.append((pts,w,d,l))
        if d<2:
            m=11 if d==0 else 6
            for k in range(1,m):
                t=k/m*(.97 if d==0 else .9)+.02; i=min(7,int(t*8)); q=pts[i]+(pts[i+1]-pts[i])*(t*8-i)
                for sd in (-1,1): shoot(q,a+sd*rng.uniform(.75,1.0),l*(.56 if d==0 else .42)*(1-t*.80)*rng.uniform(.85,1.1),w*.5,d+1)
    shoot([N/2,N*.985],-np.pi/2,N*.95,S*5,0)
    shoots.sort(key=lambda s:-s[2]+rng.normal(0,.4))
    for pts,w,d,l in shoots:
        for i in range(8): line(pts[i],pts[i+1],rgb(0x4a3a2c)*bright,max(1,int(w*(1-i*.08))))
        n=int(l/S/1.5)
        for k in range(n):
            t=k/n; i=min(7,int(t*8)); q=pts[i]+(pts[i+1]-pts[i])*(t*8-i); a=np.arctan2(*(pts[i+1]-pts[i])[::-1])
            for sd in (-1,1):
                b=a+sd*rng.uniform(.45,1.0); L=S*rng.uniform(8,13)*(1-.35*t); up=.5+.5*rng.random()
                line(q,q+np.array([np.cos(b),np.sin(b)])*L,(green+(light-green)*up*(.35+.65*(d>0)))*bright*rng.uniform(.8,1.12),max(1,int(S*.9)))
    im=cv2.resize(im,(CELL,CELL),interpolation=cv2.INTER_AREA); al=cv2.resize(al,(CELL,CELL),interpolation=cv2.INTER_AREA); col=np.clip(im/np.maximum(al[...,None]/255,1e-3),0,255)
    if snow:
        n=np.zeros((CELL,CELL),np.float32)
        for f,g in ((14,.5),(34,.35),(80,.3)): n+=g*cv2.resize(rng.random((f,f)).astype(np.float32),(CELL,CELL),interpolation=cv2.INTER_CUBIC)
        body=cv2.GaussianBlur(al/255,(0,0),3); w=np.clip((n-.60)*4.2,0,1)*np.clip(body*1.6-.45,0,1); w=cv2.GaussianBlur(w,(0,0),1.1)[...,None]
        al=np.maximum(al,np.clip(w[...,0]*1.5-.35,0,1)*255); col=col*(1-w)+np.array([238,243,249])*bright**.3*w
    return col,al
KINDS={'plane':dict(kind='plane',green=0x3f5a2a,light=0x86a04c,base=0x8d8672,seed=11,size=34),
       'linden':dict(kind='linden',green=0x35532b,light=0x6d9142,base=0x62564a,seed=31,size=30),
       'ash':dict(kind='ash',green=0x47602c,light=0x9aa84f,base=0x6f675b,seed=51,size=31),
       'fir':dict(kind='fir',green=0x1f3b2a,light=0x4f7a4c,base=0x2a3324,seed=71)}
if __name__=='__main__':
    for n,k in KINDS.items(): atlas(n,**k); atlas(n+'_snow',**{**k,'snow':True,'bare':True})
    s=[]
    for n in KINDS:
        for q in ('','_snow'):
            i=cv2.imread(f'out/{n}{q}.png',-1).astype(float); a=i[...,3:]/255; s.append((i[...,:3]*a+np.array([200,170,140])*(1-a)).astype(np.uint8))
    cv2.imwrite('out/see.jpg',cv2.resize(np.vstack([np.hstack(s[0::2]),np.hstack(s[1::2])]),None,fx=.5,fy=.5,interpolation=cv2.INTER_AREA))
