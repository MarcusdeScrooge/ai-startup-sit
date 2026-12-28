"""Street furniture of the kerb (R126): python3 tools/street/street.py OUT.glb [preview.png]
Everything in studs (1 = 28 cm), y up, foot at the origin, the road is on -x, the houses on +x. One mesh a thing and one picture for
all: colour ramps (dark to light, the shade in the corners is computed here) and four signs drawn by us, no brands."""
import sys,os,json,struct,math
sys.path.insert(0,os.path.join(os.path.dirname(os.path.abspath(__file__)),'..','luna'))
import numpy as np,cv2
from mesh import M,V,unit,rot,tube,cyl,box,lathe,orient,pi
from PIL import Image,ImageDraw,ImageFont
S=512;CW=16;RH=256                                    # ramp: a column 16 px wide, 256 high (top light)
COL=dict(iron=0x24272A,silver=0xA9ADB0,green=0x23402F,bag=0x17181A,steel=0x7C8287,box=0x3D4B57,blue=0x1D3A66,red=0x9C2A22,yellow=0xD9A21E,orange=0xD9591C,white=0xE4E4DF,soil=0x4A3A2C,wood=0x7A5B3E,paper=0xC9C3B4,rust=0x5A3A2A,screen=0x86A9B8,black=0x101113,dark=0x30353A,rubber=0x1B1C1E,cream=0xD8CDB4)
NAMES=list(COL)
SIGN=dict(stand=(0,256,128,192),limit=(128,256,96,128),meter=(128,384,96,96),bus=(384,256,128,192),news=(224,384,96,96)) # x,y,w,h
def picture():
    im=np.zeros((S,S,3),np.float32)
    rg=np.random.RandomState(4)
    for i,k in enumerate(NAMES):
        c=np.array([COL[k]>>16&255,COL[k]>>8&255,COL[k]&255],np.float32)
        for y in range(RH):
            v=1.16-.80*(y/RH);im[y,i*CW:(i+1)*CW]=c*v
    im[:RH]*=1+rg.randn(RH,S,1)*.012
    p=Image.fromarray(np.clip(im,0,255).astype(np.uint8));d=ImageDraw.Draw(p)
    F=lambda s,b=True:ImageFont.truetype('/usr/share/fonts/truetype/dejavu/DejaVuSans%s.ttf'%('-Bold' if b else ''),s)
    def text(x,y,w,t,s,c):
        f=F(s);q=d.textlength(t,font=f)
        while q>w-10:s-=1;f=F(s);q=d.textlength(t,font=f)
        d.text((x+(w-q)/2,y),t,font=f,fill=c)
    x,y,w,h=SIGN['stand'];d.rectangle((x,y,x+w-1,y+h-1),fill=(236,235,230));d.rectangle((x+5,y+5,x+w-6,y+h-6),outline=(176,32,30),width=4)
    text(x,y+16,w,'NO',34,(176,32,30));text(x,y+54,w,'STANDING',24,(176,32,30));text(x,y+96,w,'ANYTIME',20,(176,32,30));d.line((x+22,y+150,x+w-22,y+150),fill=(176,32,30),width=8);d.polygon([(x+12,y+150),(x+34,y+137),(x+34,y+163)],fill=(176,32,30));d.polygon([(x+w-12,y+150),(x+w-34,y+137),(x+w-34,y+163)],fill=(176,32,30))
    x,y,w,h=SIGN['limit'];d.rectangle((x,y,x+w-1,y+h-1),fill=(236,235,230));d.rectangle((x+4,y+4,x+w-5,y+h-5),outline=(22,23,25),width=3)
    text(x,y+14,w,'SPEED',20,(22,23,25));text(x,y+38,w,'LIMIT',20,(22,23,25));text(x,y+62,w,'25',52,(22,23,25))
    x,y,w,h=SIGN['meter'];d.rectangle((x,y,x+w-1,y+h-1),fill=(24,86,60));d.ellipse((x+26,y+10,x+70,y+54),outline=(236,235,230),width=5);text(x+26,y+13,48,'P',32,(236,235,230));text(x,y+62,w,'PAY HERE',16,(236,235,230))
    x,y,w,h=SIGN['bus'];d.rectangle((x,y,x+w-1,y+h-1),fill=(24,62,122));text(x,y+14,w,'BUS',44,(236,235,230));d.rounded_rectangle((x+34,y+76,x+94,y+142),10,fill=(236,235,230));d.rectangle((x+42,y+86,x+86,y+112),fill=(24,62,122));d.ellipse((x+42,y+122,x+54,y+134),fill=(24,62,122));d.ellipse((x+74,y+122,x+86,y+134),fill=(24,62,122));text(x,y+156,w,'M7  M20',20,(236,235,230))
    x,y,w,h=SIGN['news'];d.rectangle((x,y,x+w-1,y+h-1),fill=(214,208,194));text(x,y+6,w,'CITY PAPER',15,(30,30,30));d.line((x+8,y+28,x+w-8,y+28),fill=(30,30,30),width=2)
    for i in range(5):d.line((x+8,y+38+i*7,x+44,y+38+i*7),fill=(120,115,105),width=2)
    d.rectangle((x+50,y+36,x+w-9,y+70),fill=(130,136,140));d.line((x+8,y+82,x+w-8,y+82),fill=(120,115,105),width=2)
    a=np.asarray(p).copy();return a
class T:                                              # a thing: pieces, each with a colour or a sign
    def __init__(s):s.a=[]
    def __call__(s,c,f,*a,**k):m=M();f(m,*a,**k);P,N,F=m.arrays();s.a.append((c,P,unit(N),orient(P,N,F),None));return s
    def sign(s,name,c,w,h,face): # a plate that looks along `face` (unit, horizontal)
        n=np.array(face,float);u=np.cross([0,1,0],n);c=np.array(c,float);P=np.array([c+u*sx*w/2+V(0,1,0)*sy*h/2 for sx,sy in((-1,-1),(1,-1),(1,1),(-1,1))]);x,y,W,H=SIGN[name]
        uv=np.array([[x+1,y+H-1],[x+W-1,y+H-1],[x+W-1,y+1],[x+1,y+1]])/S;s.a.append((None,P,np.tile(n,(4,1)),orient(P,np.tile(n,(4,1)),np.array([[0,1,2],[0,2,3]])),uv));return s
    def done(s):
        tri=np.concatenate([P[F] for _,P,_,F,_ in s.a]);rg=np.random.RandomState(1);a=rg.rand(40)*2*pi;z=np.sqrt(rg.rand(40));L=np.c_[np.cos(a)*np.sqrt(1-z*z),np.sin(a)*np.sqrt(1-z*z),z]
        v0=tri[:,0];e1=tri[:,1]-v0;e2=tri[:,2]-v0;P_,N_,U_,F_=[],[],[],[];n=0
        for c,P,N,F,uv in s.a:
            if uv is None:
                t=unit(np.where(np.abs(N[:,1:2])<.9,np.cross(N,[0,1,0]),np.cross(N,[1,0,0])));b=np.cross(N,t);ao=np.zeros(len(P))
                for l in L:
                    D=t*l[0]+b*l[1]+N*l[2];O=P+N*.02;h=np.cross(D[:,None],e2[None]);det=(h*e1).sum(2);det=np.where(np.abs(det)<1e-9,1e-9,det);q=O[:,None]-v0;u=(q*h).sum(2)/det;r=np.cross(q,e1[None]);w=(D[:,None]*r).sum(2)/det;tt=(r*e2).sum(2)/det
                    hit=((u>0)&(w>0)&(u+w<1)&(tt>.01)&(tt<2.2)).any(1);g=(D[:,1]<0)&((-O[:,1]/np.minimum(D[:,1],-1e-6))<2.2);ao+=(hit|g)
                ao/=len(L);i=NAMES.index(c);uv=np.c_[np.full(len(P),(i+.5)*CW/S),(6+np.clip(ao,0,1)*(RH-40)*.72)/S]
            P_.append(P);N_.append(N);U_.append(uv);F_.append(F+n);n+=len(P)
        return np.concatenate(P_).astype('<f4'),np.concatenate(N_).astype('<f4'),np.concatenate(U_).astype('<f4'),np.concatenate(F_).astype('<u4')
def hydrant():
    t=T();t('iron',lathe,[(0,0),(.62,0),(.62,.14),(.40,.16),(.40,1.72),(.55,1.76),(.55,1.92),(.42,1.95)],14)
    t('silver',lathe,[(.42,1.95),(.44,2.05),(.40,2.28),(.27,2.48),(.12,2.56),(.12,2.74),(0,2.74)],14)
    for a in np.arange(8)*pi/4:t('silver',box,(math.cos(a)*.51,.2,math.sin(a)*.51),(.12,.12,.12),rot((0,1,0),-a))
    for s in(-1,1):t('iron',cyl,V(0,1.36,s*.3),V(0,1.36,s*.62),.2,10);t('silver',cyl,V(0,1.36,s*.6),V(0,1.36,s*.76),.25,8);t('silver',cyl,V(0,1.36,s*.76),V(0,1.36,s*.86),.09,5)
    t('iron',cyl,V(-.3,1.2,0),V(-.62,1.2,0),.27,12);t('silver',cyl,V(-.6,1.2,0),V(-.78,1.2,0),.33,8);t('silver',cyl,V(-.78,1.2,0),V(-.9,1.2,0),.1,5);return t
def basket():
    t=T();n=22
    for i in range(n):
        a=i*2*pi/n;c,s=math.cos(a),math.sin(a);t('green',tube,[V(c*.80,.10,s*.80),V(c*.88,1.5,s*.88),V(c*1.02,2.95,s*1.02)],.045,3,caps=False)
    for y,r in((.12,.80),(1.05,.86),(2.05,.93),(2.95,1.03)):t('green',tube,[V(math.cos(a)*r,y,math.sin(a)*r) for a in np.arange(16)*pi/8],.075,4,closed=True)
    t('bag',lathe,[(0,.14),(.72,.14),(.78,1.5),(.90,2.7),(1.0,2.98),(1.10,2.80)],14);t('bag',lathe,[(.92,2.62),(.5,2.4),(0,2.46)],14)
    rg=np.random.RandomState(7)
    for i in range(7):
        a=rg.rand()*6.28;r=rg.rand()*.55;t(('paper','white','red','cream','wood')[i%5],box,(math.cos(a)*r,2.58+rg.rand()*.2,math.sin(a)*r),(.3+.3*rg.rand(),.16,.26+.3*rg.rand()),rot(unit(rg.randn(3)),rg.rand()*2))
    return t
def meter():
    t=T();t('dark',box,(0,.12,0),(1.1,.24,1.3));t('box',box,(0,2.6,0),(.84,4.9,1.06));t('steel',box,(0,5.12,0),(.96,.16,1.18));t('dark',box,(-.05,5.55,0),(.5,.72,.1));t('dark',box,(0,5.98,0),(.12,.2,1.0))
    t('screen',box,(-.43,4.30,0),(.03,.34,.62));t('black',box,(-.43,3.72,0),(.05,.5,.7));t('steel',box,(-.44,3.1,.2),(.06,.2,.26));t('steel',box,(-.44,3.1,-.24),(.06,.2,.1));t('black',box,(-.435,2.5,0),(.04,.34,.6))
    t.sign('meter',(-.44,1.62,0),.84,.84,(-1,0,0));t.sign('meter',(0,6.42,.056),1.02,1.02,(0,0,1));t.sign('meter',(0,6.42,-.056),1.02,1.02,(0,0,-1));t('steel',box,(0,6.42,0),(1.08,1.08,.09));return t
def mailbox():
    t=T();w=.95;prof=[(-w,.62),(w,.62),(w,3.6)]+[(w*math.cos(a),3.6+w*.92*math.sin(a)) for a in np.linspace(.18,pi-.18,11)]+[(-w,3.6)]
    from mesh import prism
    t('blue',prism,prof,-.98,.98)
    for x in(-.75,.75):
        for z in(-.8,.8):t('blue',box,(x,.31,z),(.2,.64,.2))
    t('dark',box,(-.93,3.72,0),(.12,.1,1.5));t('steel',box,(-.99,3.52,0),(.06,.1,1.1));t('white',box,(-.965,2.5,0),(.02,.5,1.0));t('dark',box,(-.965,1.5,0),(.03,1.0,1.3));t('blue',box,(-.975,1.5,0),(.03,.9,1.2));t('steel',box,(-.99,1.6,.45),(.05,.2,.12));return t
def papers():
    t=T()
    for z,c in((-.98,'red'),(.98,'yellow')):
        t(c,box,(0,2.45,z),(1.35,2.5,1.62));t(c,box,(.1,3.82,z),(1.15,.26,1.62));t('dark',box,(0,.62,z),(.3,1.2,.3));t('dark',box,(0,.06,z),(1.1,.12,1.2));t('dark',box,(-.68,2.95,z),(.04,1.12,1.24));t.sign('news',(-.705,2.95,z),1.1,1.0,(-1,0,0));t('steel',box,(-.72,2.2,z),(.1,.1,.8));t('steel',box,(-.3,4.05,z+.5),(.4,.3,.24))
    return t
def post(kind):
    t=T();t('steel',cyl,V(0,0,0),V(0,11.2,0),.115,7);t('rust',lathe,[(0,0),(.3,0),(.24,.12),(.12,.16)],8)
    if kind=='stand':
        for s in(-1,1):t.sign('stand',(0,9.9,s*.0+0)+np.array((0,0,s*.15)),1.5,2.2,(0,0,s))
        t('steel',box,(0,9.9,0),(1.46,2.16,.26))
        for s in(-1,1):t.sign('meter',(0,7.95,s*.15),1.1,1.1,(0,0,s))
        t('steel',box,(0,7.95,0),(1.06,1.06,.26))
    elif kind=='bus':
        for s in(-1,1):t.sign('bus',(-1.0,9.6,s*.09),1.8,2.7,(0,0,s))
        t('steel',box,(-1.0,9.6,0),(1.76,2.66,.16));t('dark',box,(0,5.2,0),(.36,1.7,1.0));t('white',box,(-.19,5.2,0),(.03,1.5,.84))
    return t
def limit():
    t=T();t('steel',cyl,V(0,0,0),V(0,10.6,0),.115,7);t('rust',lathe,[(0,0),(.3,0),(.24,.12),(.12,.16)],8)
    for s in(-1,1):t.sign('limit',(0,9.1,s*.15),1.95,2.6,(0,0,s))
    t('steel',box,(0,9.1,0),(1.92,2.56,.26));return t
def guard():
    t=T();t('soil',box,(0,.09,0),(2.7,.18,5.0));t('steel',box,(-1.42,.12,0),(.16,.24,5.3));t('steel',box,(1.42,.12,0),(.16,.24,5.3));t('steel',box,(0,.12,2.58),(2.7,.24,.16));t('steel',box,(0,.12,-2.58),(2.7,.24,.16))
    def rail(a,b,n):
        a=V(*a);b=V(*b);t('iron',cyl,a+V(0,1.62,0),b+V(0,1.62,0),.05,4);t('iron',cyl,a+V(0,.5,0),b+V(0,.5,0),.04,4)
        for i in range(n+1):p=a+(b-a)*i/n;t('iron',cyl,p,p+V(0,1.9 if i in(0,n) else 1.62,0),.075 if i in(0,n) else .035,4)
    rail((1.42,0,-2.55),(1.42,0,2.55),9);rail((-1.42,0,2.55),(1.42,0,2.55),5);rail((-1.42,0,-2.55),(1.42,0,-2.55),5);return t
def barrel():
    t=T();r=lambda y:.98-.055*y
    for i,(a,b,c) in enumerate(((.3,.95,'orange'),(.95,1.5,'white'),(1.5,2.05,'orange'),(2.05,2.6,'white'),(2.6,3.2,'orange'))):t(c,lathe,[(r(a),a),(r(b)-.02,b-.03),(r(b)-.06,b)],16)
    t('rubber',lathe,[(0,0),(1.3,0),(1.3,.22),(1.0,.3)],16);t('orange',lathe,[(.78,3.2),(.7,3.32),(0,3.34)],16);t('dark',box,(0,3.5,0),(.8,.36,.16));return t
def rack():
    t=T()
    for z in(-1.5,1.5):t('steel',tube,[V(0,0,z-.62),V(0,2.3,z-.62)]+[V(0,2.3+.62*math.sin(a),z-.62*math.cos(a)) for a in np.linspace(.3,pi-.3,7)]+[V(0,2.3,z+.62),V(0,0,z+.62)],.1,6)
    # a city bicycle that leans on it
    def wheel(z):t('rubber',tube,[V(.34,1.18+1.12*math.sin(a),z+1.12*math.cos(a)) for a in np.arange(20)*pi/10],.075,5,closed=True);t('silver',tube,[V(.34,1.18+1.02*math.sin(a),z+1.02*math.cos(a)) for a in np.arange(14)*pi/7],.03,3,closed=True);t('silver',cyl,V(.2,1.18,z),V(.48,1.18,z),.1,6);[t('silver',cyl,V(.34,1.18,z),V(.34,1.18+1.0*math.sin(a),z+1.0*math.cos(a)),.012,3) for a in np.arange(10)*pi/5]
    wheel(-1.86);wheel(1.86);q=lambda a,b,r=.075,c='blue':t(c,cyl,V(.34,*a),V(.34,*b),r,6)
    q((1.25,.35),(2.95,.75));q((1.25,.35),(2.75,-1.25));q((2.75,.7),(3.0,-1.2));q((1.18,1.86),(1.25,.35),.05);q((1.18,1.86),(2.75,.7),.05);q((1.18,-1.86),(3.3,-1.12),.06);q((2.95,.75),(3.35,.85),.05,'steel');q((3.3,-1.12),(3.75,-1.2),.05,'steel')
    t('black',box,(.34,3.42,.92),(.42,.14,.9));t('black',tube,[V(-.45,3.72,-.8),V(-.3,3.8,-1.2),V(.98,3.8,-1.2),V(1.13,3.72,-.8)],.055,5);t('silver',cyl,V(.24,1.25,.35),V(.44,1.25,.35),.3,10);t('dark',box,(.34,1.25,.35),(.7,.1,.16));return t
THINGS=dict(hydrant=hydrant,basket=basket,meter=meter,mailbox=mailbox,papers=papers,stand=lambda:post('stand'),bus=lambda:post('bus'),limit=limit,guard=guard,barrel=barrel,rack=rack)
def main(out,preview=None):
    im=picture();png='/tmp/street_tex.png';Image.fromarray(im).save(png)
    kit={k:f().done() for k,f in THINGS.items()}
    o=.1;P=np.array([[o,0,0],[-o,0,0],[0,o,0],[0,-o,0],[0,0,o],[0,0,-o]],np.float32);kit['REF']=(P,unit(P).astype('<f4'),np.full((6,2),.02,'<f4'),np.array([[0,2,4],[2,1,4],[1,3,4],[3,0,4],[2,0,5],[1,2,5],[3,1,5],[0,3,5]],'<u4'))
    js=dict(asset=dict(version='2.0',generator='NYD street'),scene=0,scenes=[dict(nodes=[])],nodes=[],meshes=[],accessors=[],bufferViews=[],buffers=[{}],images=[],samplers=[dict(magFilter=9729,minFilter=9987)],textures=[dict(sampler=0,source=0)],materials=[dict(name='street',doubleSided=False,pbrMetallicRoughness=dict(baseColorTexture=dict(index=0),metallicFactor=0,roughnessFactor=.62))]);b=bytearray()
    def view(r,**k):
        while len(b)%4:b.append(0)
        js['bufferViews'].append(dict(buffer=0,byteOffset=len(b),byteLength=len(r),**k));b.extend(r);return len(js['bufferViews'])-1
    def acc(a,typ):
        d=dict(bufferView=view(a.tobytes(),target=34963 if typ=='SCALAR' else 34962),componentType=5126 if a.dtype.kind=='f' else 5125,count=a.size if typ=='SCALAR' else len(a),type=typ)
        if typ=='VEC3':d.update(min=a.min(0).tolist(),max=a.max(0).tolist())
        js['accessors'].append(d);return len(js['accessors'])-1
    js['images'].append(dict(mimeType='image/png',bufferView=view(open(png,'rb').read())))
    for k,(P,N,U,F) in kit.items():
        js['meshes'].append(dict(name=k,primitives=[dict(attributes=dict(POSITION=acc(P,'VEC3'),NORMAL=acc(N,'VEC3'),TEXCOORD_0=acc(U,'VEC2')),indices=acc(F.ravel(),'SCALAR'),material=0)]));js['nodes'].append(dict(name=k,mesh=len(js['meshes'])-1));js['scenes'][0]['nodes'].append(len(js['nodes'])-1)
        if k!='REF':lo,hi=P.min(0),P.max(0);print('%-8s %5d tris  size %.2f %.2f %.2f'%(k,len(F),*(hi-lo)))
    while len(b)%4:b.append(0)
    js['buffers'][0]['byteLength']=len(b);j=json.dumps(js).encode();j+=b' '*(-len(j)%4)
    open(out,'wb').write(struct.pack('<III',0x46546C67,2,28+len(j)+len(b))+struct.pack('<II',len(j),0x4E4F534A)+j+struct.pack('<II',len(b),0x004E4942)+bytes(b))
    if preview:show(kit,im,preview)
def show(kit,tex,path,W=1800,H=760):
    img=np.full((H*2,W*2,3),(206,204,200),np.float32);zb=np.full((H*2,W*2),1e9);x0=-20.5;ks=[k for k in kit if k!='REF'];pos={}
    for k in ks:w=np.ptp(kit[k][0][:,2]) if k not in('stand','bus','limit') else 2.4;pos[k]=x0+w/2+.7;x0+=w+1.5
    cy,sy=math.cos(.55),math.sin(.55);cp,sp=math.cos(.2),math.sin(.2);sc=W*2/41;l=unit(V(-.7,.75,-.35))
    for k in ks:
        P,N,U,F=kit[k];Q=np.c_[P[:,2],P[:,1],-P[:,0]] # seen from the road
        Nq=np.c_[N[:,2],N[:,1],-N[:,0]];R=np.array([[cy,0,sy],[0,1,0],[-sy,0,cy]]);Q=Q@R.T;Nq=Nq@R.T;Y=Q[:,1]*cp-Q[:,2]*sp;Z=-(Q[:,2]*cp+Q[:,1]*sp);X=Q[:,0]+pos[k]
        sx=X*sc+W;syy=H*2-110-Y*sc;sh=.55+.55*np.clip(Nq@np.array([-.45,.7,.55]),0,1)
        for f in F:
            a=np.array([[sx[i],syy[i]] for i in f]);mn=np.floor(a.min(0)).astype(int);mx=np.ceil(a.max(0)).astype(int)+1
            if mn[0]<0 or mn[1]<0 or mx[0]>=W*2 or mx[1]>=H*2:continue
            d=(a[1,0]-a[0,0])*(a[2,1]-a[0,1])-(a[2,0]-a[0,0])*(a[1,1]-a[0,1])
            if abs(d)<1e-6 or d>0:continue
            gx,gy=np.meshgrid(np.arange(mn[0],mx[0])+.5,np.arange(mn[1],mx[1])+.5);u=((gx-a[0,0])*(a[2,1]-a[0,1])-(gy-a[0,1])*(a[2,0]-a[0,0]))/d;v=((gy-a[0,1])*(a[1,0]-a[0,0])-(gx-a[0,0])*(a[1,1]-a[0,1]))/d;w=1-u-v;m=(u>=0)&(v>=0)&(w>=0)
            z=w*Z[f[0]]+u*Z[f[1]]+v*Z[f[2]];s=zb[mn[1]:mx[1],mn[0]:mx[0]];m&=z<s
            if not m.any():continue
            t=w[...,None]*U[f[0]]+u[...,None]*U[f[1]]+v[...,None]*U[f[2]];c=tex[np.clip((t[...,1]*S).astype(int),0,S-1),np.clip((t[...,0]*S).astype(int),0,S-1)].astype(np.float32)*(w*sh[f[0]]+u*sh[f[1]]+v*sh[f[2]])[...,None]
            s[m]=z[m];img[mn[1]:mx[1],mn[0]:mx[0]][m]=c[m]
    cv2.imwrite(path,cv2.resize(np.clip(img,0,255).astype(np.uint8),(W,H),interpolation=cv2.INTER_AREA)[...,::-1])
if __name__=='__main__':main(*sys.argv[1:])
