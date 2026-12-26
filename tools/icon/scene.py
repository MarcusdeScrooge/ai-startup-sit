from hero import *
import sys
def build(W,H,S,out,wide=False,it=3):
    s=Scene();rg=np.random.RandomState(11)
    road=s.mat((.055,.055,.06),.4,type=3,em=(-1.2,0,0));s.tri(np.array([[[-9,0,20],[9,0,20],[9,0,-700]],[[-9,0,20],[9,0,-700],[-9,0,-700]]],float),np.tile([0,1.,0],(2,3,1)),None,road)
    walk=s.mat((.22,.21,.22),.6);[s.box((x0,-.1,-700),(x1,.16,20),walk) for x0,x1 in((-18,-9),(9,18))]
    # buildings
    pal=[(.17,.08,.06),(.2,.14,.11),(.10,.10,.14),(.24,.19,.17),(.08,.07,.10),(.18,.10,.08)]
    for sd in(-1,1):
        z=-9 if sd>0 else -7
        i=0
        while z>-560:
            w=rg.uniform(16,34);h=rg.uniform(17,34) if z>-60 else rg.uniform(34,130);d=rg.uniform(20,40);m=s.mat(pal[rg.randint(6)],.7,type=4,alpha=.2,em=(rg.choice([2.2,2.8,3.4]),rg.choice([3.3,3.8]),rg.randint(1,900)));x=sd*17
            s.box((min(x,x+sd*d),0,z-w),(max(x,x+sd*d),h,z),m)
            if h>80:s.box((min(x+sd*4,x+sd*(d-3)),h,z-w+4),(max(x+sd*4,x+sd*(d-3)),h*1.18,z-4),m)
            sg=s.mat((.1,.1,.1),.5,em=[(5,1.2,.5),(1,2.6,5),(5,3.4,1.2),(4,.8,2.6)][rg.randint(4)]);s.box((x-sd*.25-.1,3.2,z-w*.7),(x-sd*.25+.1,4.3,z-w*.3),sg)
            z-=w+(0 if rg.rand()<.7 else 12);i+=1
    # a stepped tower at the end of the avenue
    tw=s.mat((.32,.24,.22),.7,type=4,alpha=.5,em=(3,4,77));cx,cz=13,-430
    for hw,h0,h1 in((20,0,120),(15,120,185),(10,185,225),(6,225,250),(2.5,250,268),(.8,268,310)): s.box((cx-hw,h0,cz-hw),(cx+hw,h1,cz+hw),tw)
    def addcar(fn,pos,a,paint=(.5,.5,.5),L=5,recolor=None):
        X=M4(rot('y',a),pos);j,parts,mm,Z=car(s,fn,X,paint,L)
        for n,m,vt,fc,nn,uv in parts:
            if n=='REF' or n.startswith('REF'):continue
            nm=mm[m,'info'][0]
            s.mesh(vt,fc,nn,mm[m],uv,Z)
        return Z
    # hero car, recoloured
    n0=len(s.X);cars=(-1.95,0,-2.75) if not wide else (-2.35,0,-2.3)
    addcar('r64_vxr_v3.glb',cars,np.pi+.62,L=4.6)
    for i in range(n0,len(s.X)):
        im=s.X[i].astype(float);hsv=cv2.cvtColor(s.X[i],cv2.COLOR_RGB2HSV);r=((hsv[...,0]<12)|(hsv[...,0]>168))&(hsv[...,1]>110)&(hsv[...,2]>40)
        if r.mean()>.02:
            k=hsv[...,2]/255.;h2=np.stack([np.full_like(hsv[...,0],97),np.full_like(hsv[...,1],235),(np.clip(k*1.9,0,1)*255).astype(np.uint8)],-1);c2=cv2.cvtColor(h2,cv2.COLOR_HSV2RGB);m=gaussian_filter(r.astype(float),.7)[...,None];s.X[i]=(im*(1-m)+c2*m).astype(np.uint8)
    for k,m in enumerate(s.M):
        if m[11]>=n0 and m[10]==0: s.M[k]=(*m[:3],.28,0,1,*m[6:])
    P='/home/claude/cars3/crownvic_police_lod_v3.glb'
    pol=[((3.75,0,-7.4),np.pi-.40),((-.55,0,-13.5),np.pi+.10),((3.9,0,-17),np.pi)] if not wide else [((3.7,0,-6.6),np.pi-.35),((1.1,0,-12),np.pi-.05),((-1.6,0,-16),np.pi+.1)]
    red=s.mat((.1,.01,.01),.3,em=(38,1.2,.8));blu=s.mat((.01,.02,.1),.3,em=(1.5,5,60));hl=s.mat((1,1,1),.3,em=(26,24,19))
    for p,a in pol:
        addcar(P,p,a,L=5.3);R=rot('y',a);q=lambda x,y,z:tuple(R@np.array([x,y,z])+np.array(p))
        for sx,m,c in((-.45,red,(26,1.4,1)),(.45,blu,(1.6,5,38))):
            c0=q(sx,1.60,-.05);s.box(np.array(c0)-[.38,.09,.16],np.array(c0)+[.38,.15,.16],m);s.light((c0[0],1.95,c0[2]+.3),.15,tuple(1.6*np.array(c)))
        for sx in(-.66,.66):
            c0=q(sx,.72,-2.63);s.box(np.array(c0)-[.17,.07,.05],np.array(c0)+[.17,.07,.05],hl)
    addcar('/home/claude/cars3/crownvic_taxi_lod_v3.glb',(-6.6,0,-13) if not wide else (-6.5,0,-10.5),np.pi-.05,L=5.3)
    # helicopter
    hp=(-5.5,9.3,-27) if not wide else (-1.7,8.3,-26);hx=M4(rot('z',.16)@rot('y',np.pi-.7)@rot('x',.12),hp)
    j,parts,mm,Z=car(s,'r68_air.glb',hx,(.03,.05,.12),10);dk=s.mat((.03,.07,.22),.3,coat=.6);wh=s.mat((.8,.8,.82),.4);gl=s.mat((.02,.03,.05),.05,coat=1);st=s.mat((.05,.05,.06),.4)
    for n,m,vt,fc,nn,uv in parts:
        if n!='REF': s.mesh(vt,fc,nn,{'Glass':gl,'White':wh,'Steel':st,'Rotor':st}.get(n,dk),uv,Z)
    cash=s.mat((1,1,1),.8,tex=s.tex(billtex()))
    k=.345;hpv=(.13,0,0) if not wide else (.35,0,.15);hero(s,M4(k*rot('y',-.10),hpv),cash)
    for i in range(20):
        z=rg.uniform(-5,1.0);x=rg.uniform(-1.6,1.9)*(3-z)/3;y=rg.uniform(.9,2.5) if z>-1 else rg.uniform(1.2,4)
        if abs(x-hpv[0])<.62 and z>-.4: x+=1.0*np.sign(x-hpv[0]+1e-3)
        bill(s,M4(rot('y',rg.uniform(0,6.3))@rot('x',rg.uniform(0,6.3))@rot('z',rg.uniform(0,6.3)),(x,y,z)),cash,.055,.125,rg.uniform(-.7,.7))
    # studio-like key and fill for the face
    s.light((-1.9,2.7,3.0),.5,(11,9.4,7.6));s.light((2.6,1.7,2.6),.5,(2.6,2.2,4.2));s.light((2.2,2.6,-1.6),.3,(9,3.6,1.4));s.light((-1.6,2.4,-1.4),.3,(7,3.0,2.4))
    s.light((-2.4,1.5,-1.2),.25,(26,1.2,1.0));s.light((2.9,1.6,-1.2),.25,(1.2,4.5,30))
    cam,look,f=((.02,.98,3.2),(.06,1.02,0),42) if not wide else ((-.35,1.15,3.6),(-.35,1.28,0),35)
    n=s.write(out+'.bin',sky_sunset(sun=(-.05,.075,-1)),cam,look,f,.012,3.0,(-.05,.085,-1),(9,4.2,1.7),.015,.0024,(1.25,.42,.30));print(n,'tris')
    c,a,q=render(W,H,S,out+'.bin');np.save(out+'.npy',c.astype(np.float16));Image.fromarray(tone(denoise(c,a,q,it),.86)).save(out+'.png')
if __name__=='__main__': build(int(sys.argv[1]),int(sys.argv[2]),int(sys.argv[3]),sys.argv[4],len(sys.argv)>5)
