# TIDE TOWER on LUNA SHORE, the private island SOLITUDE, a palm (R99): python3 shore.py OUTDIR
import sys,math,numpy as np
from mesh import *
out=sys.argv[1] if len(sys.argv)>1 else '.'
q=np.random.default_rng(99)
# ---------------------------------------------------------------- the tower: 96 x 96, white slabs that swell and sink like waves
LEVELS=[18+12.67*k for k in range(9)]+[132]+[148.5+12.625*k for k in range(12)]+[300,333] # floors: 132 and 300 are flats (15 and 31 high)
def edge(level,n=84,base=49.):
    a=np.arange(n)*2*pi/n;c,s=np.cos(a),np.sin(a);p=8. # superellipse close to a square with round corners
    r=base/((np.abs(c)**p+np.abs(s)**p)**(1/p));k=LEVELS.index(level) if level in LEVELS else 0
    o=9.4+5.0*np.sin(2*a+k*.42)+3.0*np.sin(3*a-k*.31+1);return np.c_[(r+o)*c,(r+o)*s]
def slab(m,P,y,t,inner=46.):
    n=len(P);a=np.arctan2(P[:,1],P[:,0]);d=np.roll(P,-1,0)-np.roll(P,1,0);N=unit(np.c_[d[:,1],0*a,-d[:,0]]);I=P*(inner/np.maximum(np.abs(P).max(1),1e-6))[:,None]
    T=np.c_[P[:,0],np.full(n,y),P[:,1]];B=T-[0,t,0];TI=np.c_[I[:,0],np.full(n,y),I[:,1]];BI=TI-[0,t,0];i=np.arange(n);j=(i+1)%n
    m.add(np.r_[T,B],np.r_[N,N],np.r_[np.c_[i,j,j+n],np.c_[i,j+n,i+n]]);m.add(np.r_[T,TI],np.tile([0,1.,0],(2*n,1)),np.r_[np.c_[i,j,j+n],np.c_[i,j+n,i+n]]);m.add(np.r_[B,BI],np.tile([0,-1.,0],(2*n,1)),np.r_[np.c_[i,j,j+n],np.c_[i,j+n,i+n]])
def tide():
    sl,rail,fin,lit,dark=M(),M(),M(),M(),M()
    for y in LEVELS:
        P=edge(y);slab(sl,P,y,1.7)
        if y<333: # a rail of glass
            n=len(P);R=P*.985;T=np.c_[R[:,0],np.full(n,y+3.3),R[:,1]];B=T-[0,3.3,0];d=np.roll(R,-1,0)-np.roll(R,1,0);N=unit(np.c_[d[:,1],0*d[:,0],-d[:,0]]);i=np.arange(n);j=(i+1)%n
            rail.add(np.r_[T,B],np.r_[N,N],np.r_[np.c_[i,j,j+n],np.c_[i,j+n,i+n]])
    for s in range(4): # posts of the glass, eight studs apart: they meet the posts of the flats
        R=rot((0,1,0),s*pi/2)
        for k in range(13):
            x=-48+8*k
            for a,b in ((18,333),): c=R@V(x,(a+b)/2,-48.15);box(fin,c,(.34,b-a,.5),R)
        for y0,y1 in zip(LEVELS[:-1],LEVELS[1:]): # windows with somebody at home
            if y1-y0>13.5: continue
            for k in range(12):
                if q.random()<.36:
                    c=R@V(-44+8*k,(y0+y1)/2-.4,-48.2);w,h=7.2,y1-y0-2.6;u,n=R@V(1,0,0),R@V(0,0,-1);P=np.array([c+u*a*w/2+V(0,b*h/2,0) for a,b in((-1,-1),(1,-1),(1,1),(-1,1))]);lit.add(P,np.tile(n,(4,1)),[[0,1,2],[0,2,3]])
    # the hall: round columns, a canopy at the door (south, +z), the crown with the legs of the helideck
    for a in np.arange(16)*pi/8+pi/16: e=min(1/abs(math.cos(a)),1/abs(math.sin(a)))*47;cyl(sl,(e*math.cos(a)*1.03,0,e*math.sin(a)*1.03),(e*math.cos(a)*1.03,17,e*math.sin(a)*1.03),1.3,14)
    cr=M();box(cr,(0,337,0),(62,7,62));box(cr,(0,341,0),(66,1.2,66))
    for a in(-1,1):
        for b in(-1,1):cyl(dark,(a*22,340,b*22),(a*25,350,b*25),1.1,8);cyl(dark,(a*22,341,b*22),(a*-8,350,b*25),.6,6)
    return {'slabs__F2F0EA__smooth':sl,'rail__BFD8E2__glass':rail,'fins__F2F0EA__smooth':fin,'lit__FFDDA6__neon':lit,'crown__E3DFD4__smooth':cr,'dark__2B2F36__metal':dark}
# ---------------------------------------------------------------- the island: sand that runs into the sea, a lawn, rocks round the lighthouse
NS=36
def shape(a,z=(118,142),x=(112,112)): # a: 0 = east, pi/2 = south; how far the lawn goes
    c,s=np.cos(a),np.sin(a);rz=np.where(s>0,z[1],z[0]);r=1/np.sqrt((c/x[0])**2+(s/rz)**2);return r+5*np.sin(3*a+.6)+3.5*np.sin(5*a+2)
def ring(m,R0,Y0,R1,Y1,n): # between two closed curves, soft normals
    a=np.arange(n)*2*pi/n;c,s=np.cos(a),np.sin(a);P0=np.c_[R0*c,Y0+0*c,R0*s];P1=np.c_[R1*c,Y1+0*c,R1*s];sl=np.arctan2(Y0-Y1,(R1-R0).mean() if hasattr(R1,'mean') else R1-R0);N=np.c_[c*math.sin(sl),np.full(n,math.cos(sl)),s*math.sin(sl)];i=np.arange(n);j=(i+1)%n;m.add(np.r_[P0,P1],np.r_[N,N],np.r_[np.c_[i,j,j+n],np.c_[i,j+n,i+n]])
def rockat(m,x,y,z,s,seed,flat=.8):
    g=np.random.default_rng(seed);n,k=11,7;A_=g.uniform(0,6.3,5);P=[]
    for i in range(k+1):
        p=pi*i/k
        for j in range(n): t=2*pi*j/n;r=s*(1+.2*math.sin(2*t+A_[0])+.16*math.sin(3*t+A_[1]+2*p)+.12*math.cos(4*p+A_[2]+t));P.append([x+r*math.sin(p)*math.cos(t),y+r*math.cos(p)*flat,z+r*math.sin(p)*math.sin(t)])
    P=np.array(P);F=[]
    for i in range(k):
        for j in range(n): a,b=i*n+j,i*n+(j+1)%n;F+=[[a,b,b+n],[a,b+n,a+n]]
    for f in F: # facets with their own light
        T=P[f];nn=np.cross(T[1]-T[0],T[2]-T[0]);l=np.linalg.norm(nn)
        if l<1e-6: continue
        nn/=l;nn=nn if nn@(T.mean(0)-[x,y,z])>0 else -nn;m.add(T,np.tile(nn,(3,1)),[[0,1,2]])
def isle():
    lawn,sand,wetm,rock,rock2=M(),M(),M(),M(),M();n=NS*3;a=np.arange(n)*2*pi/n;R=shape(a);c,s=np.cos(a),np.sin(a)
    P=np.r_[[[0,.3,0]],np.c_[R*c,.3+0*c,R*s]];lawn.add(P,np.tile([0,1.,0],(n+1,1)),[[0,1+i,1+(i+1)%n] for i in range(n)]);ring(lawn,R,.3,R+1.2,-.1,n)
    ring(sand,R+.9,.02,R+14,-2.2,n);ring(sand,R+14,-2.2,R+30,-5.5,n);ring(wetm,R+30,-5.5,R+37,-7.0,n);ring(wetm,R+37,-7.0,R+52,-11.,n)
    g=np.random.default_rng(6)
    for i in range(26): t=g.uniform(-1.05,.32);d=float(shape(np.array(t)))+g.uniform(2,34);sz=g.uniform(2.,7.5)*(1.25 if d<130 else 1);rockat(rock if i%3 else rock2,d*math.cos(t),-1.-d*.0+(-3.4 if d-float(shape(np.array(t)))>18 else 0),d*math.sin(t),sz,i)
    for i in range(14): t=g.uniform(1.9,4.6);d=float(shape(np.array(t)))+g.uniform(16,40);rockat(rock if i%2 else rock2,d*math.cos(t),-5.,d*math.sin(t),g.uniform(1.4,4.2),100+i)
    return {'lawn__5F8A4C__grass':lawn,'sand__E9D6AC__sand':sand,'wet__C2A878__sand':wetm,'rock__8E877B__rock':rock,'rockb__736D64__rock':rock2}
def palm(): # 26 high: a trunk that leans, thirteen leaves with their fingers
    tr,lf,co=M(),M(),M();t=np.linspace(0,1,9);P=np.c_[3.4*t**1.8,24*t,.6*np.sin(t*2)];tube(tr,P,.95-.42*t,9)
    for k in range(1,16): u=k/16;c=V(3.4*u**1.8,24*u,.6*math.sin(u*2));cyl(tr,c-V(0,.14,0),c+V(0,.14,0),1.02-.42*u,9,.9-.42*u)
    top=P[-1];g=np.random.default_rng(3)
    for i in range(13):
        a=i*2.399;L=g.uniform(11,14.5);up=g.uniform(.15,.95);m=10;u=np.linspace(0,1,m);d=V(math.cos(a),0,math.sin(a));w=V(-math.sin(a),0,math.cos(a));C_=top+np.outer(u*L*(1-.12*u),d)+np.outer(L*(up*u-(.62+.42*up)*u*u),V(0,1,0));W=2.1*np.sin(np.clip(u*.92+.08,0,1)*pi)**.6
        for s in(-1,1): # each half hangs down, with teeth
            for j in range(m-1):
                A_,B_=C_[j],C_[j+1];o=lambda k,f:C_[k]+w*s*W[k]*f+V(0,-.42*W[k]*f,0);mid=(A_+B_)/2+w*s*(W[j]+W[j+1])/2+V(0,-.5*(W[j]+W[j+1])/2,0)+d*.35;T=np.array([A_,B_,mid]);nn=unit(np.cross(T[1]-T[0],T[2]-T[0]));nn=nn if nn[1]>0 else -nn;lf.add(T,np.tile(nn,(3,1)),[[0,1,2]]);lf.add(T,np.tile(-nn,(3,1)),[[0,2,1]])
    for i in range(5): a=i*1.257;rockat(co,top[0]+math.cos(a)*.9,top[1]-.9,top[2]+math.sin(a)*.9,.62,i,1.)
    return {'trunk__9A7B58__wood':tr,'leaf__4F8F45__smooth':lf,'nut__6B4A2C__smooth':co}
def terminal(): # a flat white wing over a glass room; the gate looks to +x
    w,g,d,o=M(),M(),M(),M();box(w,(0,13.4,0),(46,1.4,34));box(w,(-6,13.9,0),(20,2.4,40));box(w,(0,6.2,-13.4),(40,12.6,1.2));box(w,(-19.4,6.2,0),(1.2,12.6,26));box(w,(19.4,6.4,-9.6),(1.4,12.8,8));box(w,(19.4,6.4,11.2),(1.4,12.8,5.4));box(g,(0,6.2,13.),(38,12.2,.3))
    for x in np.arange(-19,20,4.75):box(d,(x,6.4,13.),(.3,12.8,.6))
    for k in range(9): box(d,(19.7,.9+k*1.22,1.6),(.3,1.02,13.6))
    box(o,(0,12.4,13.5),(38,.3,.3));box(o,(20.3,12.3,1.6),(.3,.4,13.6));return {'white__F2F0EA__smooth':w,'pane__6F93A3__glass':g,'dark__2B2F36__metal':d,'neon__FFD27A__neon':o}
ALL=dict(tide=tide,isle=isle,palm=palm,terminal=terminal)
if __name__=='__main__':
    for k,f in ALL.items(): print(k,save(f'{out}/r99_{k}.glb',f()))
