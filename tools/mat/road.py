"""R176. What lies on the roads: pictures with holes (RGBA) that go over the plain asphalt (module Midtown, `G.roadwear`): the worn lanes of a street, sealed cracks, patches, covers,
a red bus lane, the white grid of a crossing. Every picture is as wide as the part of the road it lies on and repeats along it. python3 road.py OUT"""
import sys,os,numpy as np,cv2; sys.path.insert(0,os.path.dirname(os.path.abspath(__file__))); import mat
F=np.float32; N=1024; OUT=sys.argv[1]
def per(seed,cx,cy): return mat.noise((cx,cy),seed)-.5
class Sheet:
    def __init__(s,W,L): s.W,s.L=W,L; s.c=np.zeros((N,N,3),F)+np.array([.13,.13,.135],F); s.a=np.zeros((N,N),F); s.x=((np.arange(N)+.5)/N-.5)[None,:]*W; s.y=((np.arange(N)+.5)/N)[:,None]*L
    def over(s,col,a):
        a=np.clip(np.broadcast_to(a,(N,N)),0,1).astype(F); col=np.asarray(col,F); col=col if col.ndim==3 else np.broadcast_to(col,(N,N,3)); o=a+s.a*(1-a); s.c=np.where(o[...,None]>1e-4,(col*a[...,None]+s.c*(s.a*(1-a))[...,None])/np.maximum(o,1e-4)[...,None],s.c); s.a=o
    def px(s,x,y): return (x/s.W+.5)*N,(y/s.L)*N
    def poly(s,pts,width): # a line through points in studs, as a mask; runs on over the upper and lower edge
        im=np.zeros((N,N),np.uint8); kx,ky=N/s.W,N/s.L; big=np.zeros((N,N),np.uint8); S=8
        P=np.array([s.px(*p) for p in pts]);
        for d in (-N,0,N): cv2.polylines(im,[np.round((P+[0,d])*S).astype(np.int32)],False,255,max(1,round(width*(kx+ky)/2)),cv2.LINE_AA,3)
        return im.astype(F)/255
    def rect(s,x0,y0,x1,y1,soft=.12): f=lambda a,lo,hi: np.clip((a-lo)/soft+.5,0,1)*np.clip((hi-a)/soft+.5,0,1); return f(s.x,x0,x1)*f(s.y,y0,y1)
    def save(s,name): im=np.dstack([s.c[...,::-1],s.a]); cv2.imwrite(f'{OUT}/{name}.png',(np.clip(im,0,1)*255+.5).astype(np.uint8)); print(name,'alpha',round(float(s.a.mean()),3))
DARK=(.085,.087,.092); TAR=(.035,.036,.04); DUST=(.62,.60,.56); g=lambda d,s: np.exp(-(d/s)**2*.5)
def lanes(s,centres,curb,seed,bus=None):
    wob=(per(seed,1,5)*.5+per(seed+1,2,9)*.3)*1.1; fine=mat.grain(seed+2,1.2)*.5; slow=.75+per(seed+3,3,7)*.9
    if bus: # a red lane between two x on both sides, worn where the wheels run
        for k in (-1,1):
            lo,hi=sorted((k*bus[0],k*bus[1])); m=s.rect(lo,-9,hi,s.L+9,.2); rub=1-.45*g(np.abs(s.x-k*(bus[0]+bus[1])/2)-2.5,.8)*(.6+per(seed+9,6,13)); chip=np.clip((mat.fbm(34,4,seed+11)-.27)*7,0,1)*(.80+.5*(mat.fbm(6,4,seed+12)-.3)); s.over(np.array([.46,.155,.12])*(1+.10*per(seed+4,9,17)[...,None]),m*rub*chip*.86)
    for c in centres:
        d=s.x-c+wob*.5; s.over(DARK,.40*g(d,1.15)*np.clip(slow+fine*.12,0,1.3)) # oil in the middle of the lane
        for w in (-2.6,2.6): s.over(DUST,.085*g(d-w,.85)*np.clip(1.5-slow,0,1.4))
    edge=curb-np.abs(s.x); s.over(DARK,np.where(edge>-1,.42*np.exp(-np.maximum(edge,0)/1.1)*(.7+per(seed+5,2,23)*1.2),0)) # dirt at the kerb
    s.over(DUST,np.where(edge>0,.16*g(edge-2.3,.9)*np.clip((mat.fbm(7,4,seed+6)-.5)*4,0,1),0))
    big=mat.fbm(3,3,seed+7); s.over(DARK,.20*np.clip((big-.55)*6,0,1)); s.over(DUST,.07*np.clip((.45-big)*6,0,1))
def seam(s,x,seed): # where two lanes of asphalt meet, closed with tar
    t=np.linspace(0,s.L,60); r=np.random.default_rng(seed); w=np.cumsum(r.normal(0,.10,60)); w-=np.linspace(0,w[-1],60); return s.poly([(x+a,b) for a,b in zip(w,t)],.16)
def crack(s,x,y,ang,n,seed,width=.24):
    r=np.random.default_rng(seed); P=[(x,y)]; a=ang
    for _ in range(n): a+=r.normal(0,.42); a+=(ang-a)*.25; x+=np.cos(a)*1.1; y+=np.sin(a)*1.1; P.append((x,y))
    return s.poly(P,width)
def cover(s,x,y,r=1.75): # an iron cover, with the collar of younger asphalt round it
    s.over(TAR,.55*s.rect(x-r-1.1,y-r-1.1,x+r+1.1,y+r+1.1,.3)); d=np.hypot(s.x-x,s.y-y); q=np.arctan2(s.y-y,s.x-x); m=np.clip((r-d)/.06+.5,0,1); k=(.25+.10*(np.sin(s.x*9)*np.sin(s.y*9)>.1)+.12*(np.abs(d-r*.9)<.12)+.10*(np.abs(d-r*.45)<.09)+.07*(np.cos(q*12)>.5)*(d>r*.5)*(d<r*.82)); s.over(np.dstack([k*1.0,k*.97,k*.93]),m); s.over(TAR,.9*np.clip(1-np.abs(d-r)/.11,0,1))
def patch(s,x0,y0,x1,y1,seed,young=True):
    n=1+.25*mat.grain(seed,.8)*.25; s.over((.095,.098,.104) if young else (.40,.395,.38),(.62 if young else .20)*s.rect(x0,y0,x1,y1)*n); e=s.rect(x0-.14,y0-.14,x1+.14,y1+.14)-s.rect(x0+.14,y0+.14,x1-.14,y1-.14); s.over(TAR,np.clip(e,0,1)*.8*(.7+.6*(mat.fbm(20,3,seed+1)-.3)))
def skid(s,x,y,l,bend,seed):
    t=np.linspace(0,1,24)
    for w in (-2.5,2.5): m=mat.blur(s.poly([(x+w+bend*a*a,y+l*a) for a in t],.95),1.1); fade=np.clip(np.minimum(s.y-y,y+l-s.y)/(l*.22),0,1); s.over((.045,.045,.05),m*fade*.55*(.75+.5*per(seed,40,3)))
def street(name,W,L,centres,curb,seed,bus=None): s=Sheet(W,L); lanes(s,centres,curb,seed,bus); [s.over(TAR,.55*seam(s,x,seed+i*3)) for i,x in enumerate(sorted({round((a+b)/2,2) for a,b in zip(centres[:-1],centres[1:])}))]; s.save(name); return s
def letters(s,x,y,word,w,h,turn): # painted letters that stretch along the road, worn
    im=np.zeros((400,1000),np.uint8); cv2.putText(im,word,(20,330),cv2.FONT_HERSHEY_DUPLEX,11,255,62); ys,xs=np.where(im>0); im=im[ys.min():ys.max()+1,xs.min():xs.max()+1]
    if turn: im=im[::-1,::-1]
    a,b=s.px(x-w/2,y-h/2); c,d=s.px(x+w/2,y+h/2); a,b,c,d=map(round,(a,b,c,d)); m=np.zeros((N,N),F); m[b:d,a:c]=cv2.resize(im,(c-a,d-b),interpolation=cv2.INTER_AREA).astype(F)/255; s.over((.84,.83,.79),m*.86*np.clip((mat.fbm(22,4,77)-.27)*8,0,1))
if __name__=='__main__':
    os.makedirs(OUT,exist_ok=True); S17=[-13,-4.6,4.6,13]
    street('r176_lane17',55.6,62,S17,17.5,100)
    s=Sheet(55.6,124); lanes(s,S17,17.5,140,(9.3,16.2)); letters(s,12.75,40,'BUS',5.4,13,False); letters(s,-12.75,40+62,'BUS',5.4,13,True); [s.over(TAR,.5*seam(s,x,150)) for x in (-9,0,9)]; s.save('r176_lanebus')
    street('r176_lane31',62.8,66,[-22.5,-7.5,7.5,22.5],31,180)
    for w,seed in ((38,210),(32,240),(23,270)): street('r176_ring%d'%w,2*w+1,70,[-19,-8,8,19] if w<38 else [-29,-19,-8,8,19,29],w,seed)
    s=Sheet(55.6,112)
    for i,(x,y,a,n) in enumerate(((-9,6,1.5,26),(3,20,.2,11),(9,60,1.7,22),(-14,70,-.1,13),(-3,84,1.4,15),(12,96,2.9,12))): s.over(TAR,.8*crack(s,x,y,a,n,300+i))
    patch(s,2.2,34,8.2,45,310); patch(s,-15.5,24,-10.4,31,312,False); patch(s,-7.5,92,-2.2,108,314); cover(s,-4.7,57); cover(s,12.6,15.5,1.5); s.save('r176_wear_a')
    s=Sheet(55.6,118)
    for i,(x,y,a,n) in enumerate(((5,4,1.6,30),(-15,40,.1,15),(-6,48,1.5,20),(13,70,1.5,18),(-1,100,.15,14))): s.over(TAR,.8*crack(s,x,y,a,n,330+i))
    patch(s,-16,8,-9.6,30,340); patch(s,9.4,48,15.6,54,342,False); skid(s,4.4,62,40,3.2,344); cover(s,4.8,24); s.save('r176_wear_b')
    s=Sheet(77,130)
    for i,(x,y,a,n) in enumerate(((-13,4,1.5,34),(4,30,.1,16),(14,40,1.6,40),(-22,70,0,15),(-3,90,1.5,24),(20,112,.2,10))): s.over(TAR,.8*crack(s,x,y,a,n,360+i,.28))
    patch(s,10,14,17,30,370); patch(s,-22,40,-15.5,52,372,False); patch(s,-11,100,-4.6,118,374); skid(s,-13.5,56,46,-4,376); skid(s,19,84,34,2,378); s.save('r176_wear_w')
    s=Sheet(35,35); m=np.zeros((N,N),F) # the white grid: keep the crossing free
    for k in range(-5,6):
        for q in (1,-1): d=np.abs((s.x*q+(s.y-17.5))-k*7)/2**.5; m=np.maximum(m,np.clip((.34-d)/.05+.5,0,1))
    fr=s.rect(-16.3,1.2,16.3,33.8)-s.rect(-15.6,1.9,15.6,33.1); m=np.maximum(m*s.rect(-16,1.5,16,33.5),np.clip(fr,0,1)); s.over((.80,.79,.75),m*.80*np.clip((mat.fbm(18,5,401)-.27)*7,0,1)); s.save('r176_box')
