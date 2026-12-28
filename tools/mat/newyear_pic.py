# picture of the New Year gate from the parts the engine reports (lines NYP of a test log)
import sys,subprocess,numpy as np,cv2
from PIL import Image,ImageDraw,ImageFont
W,H=1600,1000; SS=2
eye=np.array([26.,9.,235.]); look=np.array([0.,88.,0.]); fov=62
F=(look-eye)/np.linalg.norm(look-eye); Rr=np.cross(F,[0,1,0]); Rr/=np.linalg.norm(Rr); U=np.cross(Rr,F); f=(H*SS/2)/np.tan(np.radians(fov/2))
def proj(p):
    q=np.asarray(p)-eye; z=q@F; return (q@Rr)/z*f+W*SS/2, H*SS/2-(q@U)/z*f, z
T,C,E=[],[],[]
box_v=np.array([[x,y,z] for x in(-.5,.5) for y in(-.5,.5) for z in(-.5,.5)]); box_f=np.array([t for a,b,c,d in[(0,1,3,2),(4,6,7,5),(0,4,5,1),(2,3,7,6),(0,2,6,4),(1,5,7,3)] for t in((a,b,c),(a,c,d))])
def ball():
    v=[];fs=[];n=28
    for i in range(n+1):
        for j in range(n): a=np.pi*i/n;b=2*np.pi*j/n; v.append([np.cos(a)*.5,np.sin(a)*np.cos(b)*.5,np.sin(a)*np.sin(b)*.5])
    for i in range(n):
        for j in range(n): a,b,c,d=i*n+j,i*n+(j+1)%n,(i+1)*n+j,(i+1)*n+(j+1)%n; fs+= [(a,b,c),(b,d,c)]
    return np.array(v),np.array(fs)
def cyl():
    v=[];fs=[];n=36
    for x in(-.5,.5):
        for j in range(n): b=2*np.pi*j/n; v.append([x,np.cos(b)*.5,np.sin(b)*.5])
    for j in range(n): k=(j+1)%n; fs+=[(j,k,n+j),(k,n+k,n+j),(0,j,k),(n,n+j,n+k)]
    return np.array(v),np.array(fs)
SH={'Block':(box_v,box_f),'Ball':ball(),'Cylinder':cyl()}
lamp=np.array([0,128.,0])
def add(v,fc,col,em,mirror=False):
    t=v[fc]; n=np.cross(t[:,1]-t[:,0],t[:,2]-t[:,0]); n/=np.linalg.norm(n,axis=1)[:,None]+1e-9
    c=t.mean(1); n=np.where(((c-eye)*n).sum(1)[:,None]>0,-n,n)
    if em: k=np.ones(len(t))
    else:
        d=lamp-c; l=np.linalg.norm(d,axis=1)[:,None]; k=.16+.10*np.clip(n[:,1],0,1)+1.1*np.clip((n*d/l).sum(1),0,1)*np.minimum(1,(70/l[:,0])**1.3)+.22*np.clip(n@np.array([.2,-.5,.8]),0,1)
    T.append(t);C.append(np.clip(col[None]*k[:,None],0,1));E.append(np.full(len(t),em))
clocks=[]
for l in open(sys.argv[1],encoding='utf8',errors='ignore'):
    w=l.split()
    if 'NYP' not in w: continue
    w=w[w.index('NYP')+1:]; cf=np.array(list(map(float,w[1:13]))); s=np.array(list(map(float,w[13:16]))); col=np.array([int(w[16][i:i+2],16) for i in(0,2,4)])/255
    v,fc=SH[w[0]]; R=cf[3:].reshape(3,3); add(cf[:3]+(v*s)@R.T,fc,col if w[17]!='Glass' else col*.75+.2,w[17] in('Neon','Glass'))
    if s[2]==.8: clocks.append((cf[:3],s,R))
# street: road, pavements, snow, houses with windows
rnd=np.random.default_rng(5)
def bx(c,s,col,em=False): add(np.array(c,float)+box_v*np.array(s,float),box_f,np.array(col,float),em)
[(bx((0,-.6,z),(62,1,20),(.20,.21,.24)),[bx((s*54,-.3,z),(46,1,20),(.62,.66,.74)) for s in(-1,1)]) for z in range(-1000,400,20)]
for z in range(-900,300,26): bx((0,-.05,z),(1,.1,9),(.8,.7,.3))
hs=[(-149,67,148,127,280),(-149,-67,148,127,267),(-149,-201,148,127,254),(-149,-469,148,127,228),(-149,-335,148,127,240),(-192,300,127,98,172),(149,67,148,127,280),(149,-67,148,127,267),(149,-201,148,127,254),(149,-335,148,127,240),(149,-469,148,127,228),(201,300,127,98,149)]
for x,z,w_,d,h in hs:
    bx((x,h/2,z),(w_,h,d),(.30,.30,.36)); sx=1 if x<0 else -1; fx=x+sx*(w_/2+.2)
    for y in range(12,int(h)-8,11):
        for zz in np.arange(z-d/2+7,z+d/2-5,9.5):
            if rnd.random()<.42: bx((fx,y,zz),(.3,6.4,5.4),np.array([1,.83,.52])*rnd.uniform(.35,.95),True)
    for zz,y,hh in((z,58,44),):
        bx((fx+sx*.6,y,zz),(.8,hh,d*.62),rnd.choice([[.85,.2,.3],[.1,.55,.85],[.95,.62,.15],[.35,.2,.75],[.1,.7,.5]]),True)
T=np.concatenate(T);C=np.concatenate(C);E=np.concatenate(E)
# clip triangles behind the eye
def clip(T,C,E):
    d=(T-eye)@F; ok=(d>1).all(1); out=[(T[ok],C[ok],E[ok])]
    for t,c,e,q in zip(T[~ok&(d>1).any(1)],C[~ok&(d>1).any(1)],E[~ok&(d>1).any(1)],d[~ok&(d>1).any(1)]):
        P=[]
        for i in range(3):
            a,b=t[i],t[(i+1)%3]; da,db=q[i],q[(i+1)%3]
            if da>1:P.append(a)
            if (da>1)!=(db>1):P.append(a+(b-a)*(1-da)/(db-da))
        for i in range(1,len(P)-1): out.append((np.array([[P[0],P[i],P[i+1]]]),c[None],np.array([e])))
    return [np.concatenate(x) for x in zip(*out)]
T,C,E=clip(T,C,E)
def draw(cols):
    x,y,z=proj(T.reshape(-1,3)); b=np.concatenate([np.stack([x,y,1/z],-1).reshape(-1,9)*np.tile([1,1,SGN],3),cols],1).astype(np.float32)
    o=subprocess.run(['/home/claude/tools/zr',str(W*SS),str(H*SS)],input=b.tobytes(),capture_output=True).stdout; h=o.index(b'255\n')+4
    return np.frombuffer(o[h:],np.uint8).reshape(H*SS,W*SS,3)
SGN=float(sys.argv[3]) if len(sys.argv)>3 else 1.
KEY=np.array([1,0,1.]); img=draw(C).copy(); em=draw(C*E[:,None]).copy(); mask=draw(np.zeros_like(C)).max(2)
bgmask=mask>0
g=np.linspace(0,1,H*SS)[:,None,None]; sky=(np.array([9,14,34])*(1-g)+np.array([46,40,78])*g); img=np.where(bgmask[...,None],sky,img).astype(np.uint8); em[bgmask]=0
# words on the boards
font=lambda px:(lambda q:(q.set_variation_by_axes([900]),q)[1])(ImageFont.truetype('/usr/share/fonts/truetype/google-fonts/ofl/montserrat/Montserrat[wght].ttf',px))
def words(cf,s,R,lines,bg):
    pw,ph=int(s[0]*24),int(s[1]*24); im=Image.new('RGB',(pw,ph),bg); d=ImageDraw.Draw(im)
    for t,y0,y1,col in lines:
        px=int((y1-y0)*ph); ft=font(px)
        while d.textlength(t,font=ft)>pw*.94 or ft.getbbox(t)[3]>(y1-y0)*ph*1.15: px=int(px*.94); ft=font(px)
        d.text((pw/2,(y0+y1)/2*ph),t,font=ft,fill=col,anchor='mm')
    q=np.array([[-.5,.5],[.5,.5],[.5,-.5],[-.5,-.5]])*s[:2]; p=np.stack([cf+R@np.array([a,b,s[2]/2]) for a,b in q]); x,y,z=proj(p)
    m=cv2.getPerspectiveTransform(np.float32([[0,0],[pw,0],[pw,ph],[0,ph]]),np.float32(np.stack([x,y],1))); a=cv2.warpPerspective(np.array(im),m,(W*SS,H*SS),flags=cv2.INTER_AREA); k=cv2.warpPerspective(np.full((ph,pw),255,np.uint8),m,(W*SS,H*SS))
    img[k>128]=a[k>128]; em[k>128]=(a[k>128]*.55).astype(np.uint8)
D=[c for c in clocks if abs(c[1][0]-18)<.1 and c[2][2,2]>.5]; D.sort(key=lambda c:c[0][0])
for c,t in zip(D,'2027'): words(*c,[(t,.08,.92,(255,255,255))],(176,32,44))
for c in clocks:
    if abs(c[1][0]-46)<.1 and c[2][2,2]>.5: words(*c,[('НОВЫЙ ГОД  •  МОСКВА',.06,.32,(235,240,246)),('С НОВЫМ ГОДОМ!',.33,.95,(255,217,138))],(17,21,27))
img=cv2.resize(img,(W,H),interpolation=cv2.INTER_AREA).astype(np.float32); em=cv2.resize(em,(W,H),interpolation=cv2.INTER_AREA).astype(np.float32); bg=cv2.resize(bgmask.astype(np.uint8)*255,(W,H),interpolation=cv2.INTER_AREA)/255.
# fireworks behind the houses, as Rise.salute throws them
fw=np.zeros((H,W,3),np.float32)
for cx,cy,r,col in((640,120,120,(255,210,122)),(980,70,140,(143,224,192)),(810,250,90,(255,122,107)),(860,40,110,(159,200,255)),(700,330,70,(255,255,255))):
    for _ in range(170):
        a=rnd.uniform(0,2*np.pi); q=np.sqrt(rnd.random())*r; x,y=cx+np.cos(a)*q,cy+np.sin(a)*q+q*q/900
        cv2.line(fw,(int(x),int(y)),(int(x-np.cos(a)*7),int(y-np.sin(a)*7)),col,1,cv2.LINE_AA)
    cv2.circle(fw,(cx,cy),4,col,-1,cv2.LINE_AA)
fw=(fw+cv2.GaussianBlur(fw,(0,0),6)*2)*bg[...,None]
sm=cv2.resize(em,(W//4,H//4),interpolation=cv2.INTER_AREA); glow=sum(cv2.resize(cv2.GaussianBlur(sm,(0,0),s),(W,H)) for s in(2.5,9))*.34
out=np.clip(img+glow+fw,0,255).astype(np.uint8)
for _ in range(420): x,y=rnd.integers(0,W),rnd.integers(0,H); cv2.circle(out,(int(x),int(y)),int(rnd.integers(1,3)),(225,230,240),-1,cv2.LINE_AA)
cv2.imwrite(sys.argv[2],cv2.cvtColor(out,cv2.COLOR_RGB2BGR),[cv2.IMWRITE_JPEG_QUALITY,90])
