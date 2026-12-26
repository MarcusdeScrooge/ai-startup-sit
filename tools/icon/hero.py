from lib import *
from skimage.measure import marching_cubes
from scipy.ndimage import gaussian_filter
from PIL import ImageDraw
def rb(p,c,h,r): q=np.abs(p-np.array(c))-(np.array(h)-r);return np.linalg.norm(np.maximum(q,0),axis=-1)+np.minimum(q.max(-1),0)-r
def cap(p,a,b,ra,rb_=None):
    a=np.array(a,float);b=np.array(b,float);rb_=ra if rb_ is None else rb_;t=np.clip(((p-a)@(b-a))/((b-a)@(b-a)),0,1);return np.linalg.norm(p-a-t[...,None]*(b-a),axis=-1)-(ra+(rb_-ra)*t)
def ell(p,c,r): q=(p-np.array(c))/np.array(r);k=np.linalg.norm(q,axis=-1);return (k-1)*min(r)
def smin(a,b,k): h=np.clip(.5+.5*(b-a)/k,0,1);return b*(1-h)+a*h-k*h*(1-h)
def mc(fn,lo,hi,res=.022):
    lo=np.array(lo,float);hi=np.array(hi,float);n=np.ceil((hi-lo)/res).astype(int)+1;g=np.stack(np.meshgrid(*[lo[i]+np.arange(n[i])*res for i in range(3)],indexing='ij'),-1);d=fn(g).astype(np.float32);v,f,nn,_=marching_cubes(d,0,spacing=(res,)*3);return v+lo,f[:,::-1],-nn if False else nn
def rot(ax,a):
    c,s=np.cos(a),np.sin(a);return np.array({'x':[[1,0,0],[0,c,-s],[0,s,c]],'y':[[c,0,s],[0,1,0],[-s,0,c]],'z':[[c,-s,0],[s,c,0],[0,0,1]]}[ax])
def M4(R=np.eye(3),t=(0,0,0)): X=np.eye(4);X[:3,:3]=R;X[:3,3]=t;return X
def face(S=1024):
    im=Image.new('RGB',(S,S),(222,160,118));d=ImageDraw.Draw(im);k=S/100
    def P(l): return [(x*k,y*k) for x,y in l]
    def bez(a,b,c,n=30): return [((1-t)**2*a[0]+2*t*(1-t)*b[0]+t*t*c[0],(1-t)**2*a[1]+2*t*(1-t)*b[1]+t*t*c[1]) for t in np.linspace(0,1,n)]
    sk=Image.new('L',(S,S),0);q=ImageDraw.Draw(sk);q.ellipse([20*k,60*k,36*k,70*k],fill=60);q.ellipse([64*k,60*k,80*k,70*k],fill=60);sk=Image.fromarray(gaussian_filter(np.asarray(sk).astype(float),S/40).astype(np.uint8));im.paste((205,105,80),mask=sk)
    for sx in(-1,1):
        cx=50+sx*17.5
        d.polygon(P(bez((cx-8.5,49),(cx,35),(cx+8.5,49))+bez((cx+8.5,49),(cx,65),(cx-8.5,49))),fill=(250,250,252))
        d.ellipse([(cx-5.6+1)*k,42.2*k,(cx+5.6+1)*k,56.2*k],fill=(66,38,20));d.ellipse([(cx-3.2+1)*k,45*k,(cx+3.2+1)*k,53.5*k],fill=(12,8,8));d.ellipse([(cx+.6)*k,44*k,(cx+4)*k,47.6*k],fill=(255,255,255))
        d.line(P(bez((cx-9.4,49.5),(cx,34.6),(cx+9.4,48.5))),fill=(24,14,12),width=int(2.6*k),joint='curve')
    d.polygon(P([(21,37),(39.5,40.4),(40,36.2),(30,31.6),(20,33.5)]),fill=(34,20,16)); # brows: left low
    d.polygon(P([(60,34.2),(79.5,30),(80,26.6),(69,25.6),(59.5,30)]),fill=(34,20,16)); # right raised
    d.polygon(P(bez((38,71.5),(52,75.5),(68,67))+bez((68,67),(58,82),(38,71.5))),fill=(92,26,26));d.polygon(P(bez((40.5,72.4),(52,75.6),(66,68.6))+bez((66,68.6),(56,78),(40.5,72.4))),fill=(250,248,244));d.line(P(bez((37,71),(52,75.5),(68.5,66.6))),fill=(84,30,26),width=int(1.7*k),joint='curve');d.line(P(bez((64.6,66.5),(67.5,68.5),(67.6,72))),fill=(110,44,36),width=int(1.9*k));d.line(P(bez((47,80.6),(52,82),(57,80.2))),fill=(190,122,88),width=int(1.4*k))
    return im
def hero(s,X,cash):
    skin=s.mat((.72,.36,.185),.5,coat=.12);jac=s.mat((.016,.016,.02),.34,coat=.35);jt=s.mat((.62,.045,.03),.6);tee=s.mat((.86,.86,.86),.8);jean=s.mat((.035,.055,.12),.85);gold=s.mat((1,.62,.16),.16,1);hair=s.mat((.045,.02,.012),.38,coat=.25);sole=s.mat((.85,.85,.85),.6);met=s.mat((.8,.8,.82),.2,1)
    ft=s.tex(face());fm=s.mat((1,1,1),.5,coat=.12,tex=ft)
    def put(fn,lo,hi,m,L=np.eye(4),res=.022,uv=None):
        v_,f,n=mc(fn,lo,hi,res);u=uv(v_,n) if uv else None;Y=X@L;s.mesh(v_,f,n,m,u,Y)
    # legs
    for sx,a in((-1,-.10),(1,.12)):
        L=M4(rot('x',a)@rot('z',sx*.05),(sx*.5,2.0,0))
        put(lambda p:rb(p,(0,-.95,0),(.47,.98,.47),.13)-.012*np.sin(p[...,1]*13+p[...,0]*3)*np.clip(-p[...,1]-.9,0,1),(-.6,-2.05,-.6),(.6,.1,.6),jean,L)
    # torso leans
    To=M4(rot('y',-.16)@rot('z',.03),(0,2,0))
    put(lambda p:rb(p,(0,1,0),(.95,1.0,.48),.16),(-1.1,-.1,-.7),(1.1,2.1,.7),tee,To)
    def coat(p):
        w=.14+.02*np.sin(p[...,1]*9+p[...,0]*4);o=rb(p,(0,1,0),(1.07,1.03,.6),.2)-.012*np.sin(p[...,1]*11+np.abs(p[...,0])*6);op=.30+.24*np.clip(p[...,1]-.3,0,2)*.62
        cut=np.maximum(np.abs(p[...,0]+.03)-op,-(p[...,2]-.1));inn=rb(p,(0,1,0),(.96,1.2,.49),.16)
        return np.maximum(np.maximum(o,-inn),-cut)
    put(coat,(-1.25,-.15,-.8),(1.25,2.2,.8),jac,To,.02)
    put(lambda p:np.maximum(np.maximum(rb(p,(0,.03,0),(1.1,.13,.63),.07),-rb(p,(0,.03,0),(.97,.3,.5),.1)),-np.maximum(np.abs(p[...,0]+.03)-.3,-p[...,2]))+.01*np.sin(p[...,0]*60),(-1.2,-.2,-.75),(1.2,.3,.75),jt,To,.02)
    for sx in(-1,1): # lapels / stand collar
        put(lambda p:np.maximum(rb((p-np.array([sx*.42,1.93,.14]))@rot('z',sx*.42)@rot('x',-.25),(0,0,0),(.15,.33,.5),.07),-ell(p,(0,2.25,-.02),(.42,.8,.45))),(-1,1.4,-.6),(1,2.5,.9),jac,To,.02)
        put(lambda p:cap(p,(sx*(.31+.0),.12,.63),(sx*.56-.03,1.75,.6),.022),(-.8,0,.5),(.8,1.9,.75),met,To,.012)
    # chain
    def chain(p):
        d=np.full(p.shape[:-1],9.)
        for a in np.linspace(0,np.pi,24): d=np.minimum(d,np.linalg.norm(p-np.array([.33*np.cos(a),1.78-.42*np.sin(a),.50+.03*np.sin(a)]),axis=-1)-.036)
        return np.minimum(d,rb((p-np.array([0,1.27,.56]))@rot('z',.785),(0,0,0),(.095,.095,.035),.02))
    put(chain,(-.5,1.1,.35),(.5,1.95,.7),gold,To,.011)
    # neck + head
    put(lambda p:cap(p,(0,1.9,0),(0,2.3,0),.33),(-.45,1.6,-.45),(.45,2.5,.45),skin,To)
    H=To@M4(rot('y',.24)@rot('z',-.07)@rot('x',.03),(0,2.18,.02))
    def hd(p): q=np.stack([np.linalg.norm(p[...,[0,2]]/np.array([1,.97]),axis=-1)-(.66-.2),np.abs(p[...,1]-.62)-(.62-.2)],-1);return np.linalg.norm(np.maximum(q,0),axis=-1)+np.minimum(q.max(-1),0)-.2
    def uvh(v_,n): u=.5+np.arcsin(np.clip(v_[:,0]/.67,-1,1))/np.pi*1.32;w=1-(v_[:,1]-.0)/1.24;bad=v_[:,2]<.05;u=np.where(bad,.02,np.clip(u,.01,.99));return np.stack([u,np.clip(w,.01,.99)],1)
    put(hd,(-.75,-.1,-.75),(.75,1.35,.75),fm,H,.016,uvh)
    # hair: swept tufts
    rg=np.random.RandomState(4);tf=[]
    for i in range(34):
        a=rg.uniform(-2.5,2.5);y=rg.uniform(.85,1.28);r=.60 if y<1.1 else .42;b=np.array([np.sin(a)*r,y,-np.cos(a)*r*.0+(-.1+.42*np.cos(a*.8+np.pi)*1)]);tf.append((b,b+np.array([.20+.12*rg.rand()-.25*(b[0]<-.2),.16*rg.rand()-.02,-.12*rg.rand()]),.2,.06))
    for x in np.linspace(-.5,.5,8): tf.append((np.array([x,1.24,.30]),np.array([x*1.02+.24,1.36+.12*np.cos(x*2.5),.66-.25*abs(x)]),.2,.045))
    def hr(p):
        d=np.maximum(hd(p)-.075,-(p[...,1]-(.80+.36*np.clip(p[...,2]+.12,0,1)*1.35)))
        d=smin(d,ell(p,(.02,1.17,-.06),(.68,.27,.66)),.08)
        for a,b,r0,r1 in tf: d=smin(d,cap(p,a,b,r0,r1),.045)
        return np.maximum(d,-np.maximum(rb(p,(0,.55,.75),(.56,.49,.5),.1),-1e9))
    put(hr,(-1,.45,-1),(1.15,1.7,1.0),hair,H,.017)
    # arms: S shoulder, upper and lower boxes, cuff, fist
    def arm(sx,Ru,Rl,fist=True):
        A=To@M4(Ru,(sx*1.1,1.72,0));put(lambda p:rb(p,(sx*.36,-.42,0),(.47,.75,.47),.2)-.015*np.sin(p[...,1]*14+p[...,2]*4),(sx*.36-.65,-1.3,-.65),(sx*.36+.65,.5,.65),jac,A)
        B=A@M4(Rl,(sx*.36,-.98,0));put(lambda p:rb(p,(0,-.42,0),(.45,.62,.45),.18)-.015*np.sin(p[...,1]*16-p[...,0]*4),(-.62,-1.2,-.62),(.62,.35,.62),jac,B)
        put(lambda p:rb(p,(0,-1.02,0),(.47,.11,.47),.07)+.008*np.sin((p[...,0]+p[...,2])*50),(-.6,-1.2,-.6),(.6,-.8,.6),jt,B)
        def hnd(p):
            d=rb(p,(0,-1.36,0),(.33,.30,.30),.13)
            for i in range(4): d=smin(d,cap(p,(-.23+i*.155,-1.56,.12),(-.23+i*.155,-1.40,.33),.088),.03)
            return smin(d,cap(p,(-sx*.31,-1.18,.12),(-sx*.12,-1.38,.40),.095),.03)
        put(hnd,(-.6,-1.8,-.5),(.6,-1.0,.65),skin,B,.018);return X@B
    arm(-1,rot('z',-.20)@rot('x',.16),rot('x',-.42))            # screen left: relaxed
    Ru=rot('z',.50)@rot('x',-.12);B=arm(1,Ru,Ru.T@rot('z',np.pi-.16)@rot('x',.10)) # screen right: raised with cash
    # cash fan
    for i,a in enumerate(np.linspace(-.75,.75,7)):
        bill(s,B@M4(rot('y',.0),(0,-1.45,.06+.018*i))@M4(rot('z',a+np.pi)@np.eye(3),(0,0,0))@M4(np.eye(3),(0,.55,0)),cash,.25,.54)
def bill(s,X,m,w,h,bend=.0):
    n=9;y=np.linspace(-h,h,n);z=bend*(y/h)**2*h;P=[];U=[]
    for i in range(n-1):
        a,b,c,d=[(-w,y[i],z[i]),(w,y[i],z[i]),(w,y[i+1],z[i+1]),(-w,y[i+1],z[i+1])];ua,ub=(y[i]+h)/2/h,(y[i+1]+h)/2/h;P+=[[a,b,c],[a,c,d]];ua,ub=1-ua,1-ub;U+=[[(ua,1),(ua,0),(ub,0)],[(ua,1),(ub,0),(ub,1)]]
    P=np.array(P);P=P@X[:3,:3].T+X[:3,3];N=np.cross(P[:,1]-P[:,0],P[:,2]-P[:,0]);N/=np.linalg.norm(N,axis=1,keepdims=True)+1e-9;s.tri(P,np.repeat(N[:,None],3,1),np.array(U,float),m)
def billtex():
    im=Image.new('RGB',(512,220),(176,205,160));d=ImageDraw.Draw(im);G=(46,98,62);d.rectangle([12,12,499,207],outline=G,width=7);d.rectangle([26,26,485,193],outline=(98,146,104),width=3);d.ellipse([190,38,322,182],fill=(120,166,122),outline=G,width=6)
    from PIL import ImageFont
    f=ImageFont.truetype('/usr/share/fonts/truetype/google-fonts/Poppins-Bold.ttf',96);d.text((256,110),'$',font=f,fill=G,anchor='mm');f=ImageFont.truetype('/usr/share/fonts/truetype/google-fonts/Poppins-Bold.ttf',46)
    for p in((74,58),(438,58),(74,164),(438,164)):d.text(p,'100',font=f,fill=G,anchor='mm')
    return im
