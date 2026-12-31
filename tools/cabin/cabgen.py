"""Cabins for the cockpit view, one GLB per buyable car, built from the outline of the car's body.
usage: cabgen.py car[,car..]|all   -> /home/claude/out_cabin/cab_<car>.glb + json (eye, wheel, dials, mirrors)"""
import sys; sys.path[:0]=['/home/claude/view_cabin']
import numpy as np, math, json, os, time
import kit3d as k3, shell
from kit3d import V, Frame, look, rrect, circle, cr, resample, fillet, unit, smooth01, RX, RY, RZ, rot, pi, hexc
from styles import STYLE
OUT='/home/claude/out_cabin/'
lerp=lambda a,b,t:a+(b-a)*t
class Cabin:
    def __init__(c,car):
        c.car=car; c.S=S=STYLE[car]; c.sh=sh=shell.get(car); c.O=O=sh.O; E,yc,zc,roof=shell.eye(sh); c.E=E; c.ex=-E[0]; c.ey,c.ez=E[1],E[2]; c.K=K=k3.Kit(E); c.meta=dict(eye=[round(float(t),3) for t in E]); c.marks={}
        c.tilt=math.radians(S.get('tilt',22)); c.hub=V(E[0],E[1]-S.get('drop',1.24),E[2]-S.get('reach',1.75)); c.n=V(0,math.sin(c.tilt),math.cos(c.tilt)); c.zf=c.hub[2]-S.get('gap',.46); c.yc=lambda x:float(O.ws(x,O.zlo(x)))
        c.yd=min(c.yc(0)+S.get('rise',0),c.ey-.70); c.yh=c.ey-.585; c.floor=max(O.info.get('rad',1.2)*.62,c.ey-3.75,S.get('floor',0)); c.cons=c.ey-S.get('cons',1.93); c.rear=S.get('rear',True)
        c.hwz=lambda z:float(sh.side(np.array(z),sh.belt(np.array(z))))-.06; c.belt=lambda z:float(sh.belt(np.array(float(z))))
    # half width of the cabin at the belt, by z
    def W(c,z): return c.hwz(max(z,c.sh.wins[0]['z0']-.3))
    def build(c):
        S=c.S; o=[]; n0=0
        for f in ('colors','shellwork','dash','cluster','centre','console','doors','wheel','hands','seats','overhead','floorwork','mirrors','wipers')+tuple(S.get('extra',()))+('veil',): getattr(c,f)(); n=c.K.tris(); o.append('%s %d'%(f,n-n0)); n0=n
        c.log=' '.join(o)
        return c
    def colors(c):
        S=c.S; c.A,c.B,c.SOFT,c.DARK,c.TRIM,c.MET,c.STI,c.HEAD,c.CARP=(S.get(k,d) for k,d in (('A','E8DFCF'),('B','7A4E33'),('soft','4A3D36'),('dark','2C2E32'),('trim',('wood','7A4524','burl')),('met','C9CCD0'),('sti','F2EADB'),('head','E4DDD0'),('carpet','5A4A40')))
    def trim(c,i=0): t=c.S.get('trim2',c.TRIM) if i else c.TRIM; return dict(mat=t[0],col=t[1],tex=t[2] if len(t)>2 else None)
    # ------------------------------------------------------------------------------------------------ pillars, headliner
    def shellwork(c):
        K,O,sh,S=c.K,c.O,c.sh,c.S; K.page=1; w0=sh.wins[0]; zr=c.ez+S.get('back',2.6); c.zr=zr; head=c.HEAD; pil=S.get('pillar',head)
        # one trim runs from the foot of the A pillar up and along the window tops: lower edge on the side glass, upper edge on the windscreen, then on the headliner
        zc,zh=O.zlo(sh.wsw(sh.wz0+.3)),O.zhi(O.ws_hw*.8); pts=[]
        z0=w0['z0']; T=lambda z:float(sh.top(max(z,sh.top_z[0]))); n=26; hw=lambda z:float(sh.wsw(np.clip(z,sh.wz0,sh.wz1)))
        zb=max(sh.wz0,float(O.zlo(O.ws_hw*.97))-.05); zt=float(sh.wz1); xh=hw(zt-.12)
        rows=[]; zs_=np.r_[np.linspace(zb,zt,13),np.linspace(zt,zr,9)[1:]]; c.rail=[]
        for z in zs_:
            u=(z-zb)/(zt-zb)
            # window side: along the glass top; in front of the glass down to the belt
            yl=max(T(z) if z>=z0 else -9,c.belt(max(z,z0))-.03+S.get('pildrop',0))+.03-S.get('pildrop',0); xl=-float(sh.side(np.array(z),np.array(yl)))+.02+S.get('pilin',0)
            if z<=zt: xu=-hw(z)-.0; yu=float(O.ws(hw(z),z)); xu+=.10*smooth01(u*1.2); yu-=.015
            else: t=(z-zt)/(zr-zt); xu=-lerp(xh,xh-.05,smooth01(t*3))+.10; yu=float(sh.roof(np.array(xu),np.array(z)))-.17
            a,b=V(xl,yl,z),V(xu,yu,z)
            if z<=zt and yl>yu-.05: a=V(xl,yu-.05,z)
            m=(a+b)/2; d=b-a; nn=unit(V(d[1],-d[0],0)); nn=nn if nn[0]>0 else -nn; L=np.linalg.norm(d); bul=min(.085,.03+.14*L)*S.get('pilfat',1.)
            prof=[a-nn*.03,a+nn*.035,a+d*.12+nn*bul*.8,m+nn*bul,b-d*.12+nn*bul*.8,b+nn*.035,b-nn*.03]; rows.append(prof); c.rail.append(prof[5])
        rows=np.array(rows); S.get('open') or K.add(rows,'fabric' if S.get('suedehead') else 'soft',pil,tex='suede' if S.get('suedehead') else 'cloth',out='eye',mirror=True,crease=60,dens=.8,cast=False,ao=.55); c.A_rows=rows
        # black edge between glass and trim (seal)
        for col in (0,-1): pass
        # headliner between the rails
        R=[]; zz=zs_[zs_>=zt-1e-6]; rail=np.array([r for r,z in zip(c.rail,zs_) if z>=zt-1e-6]); us=np.linspace(-1,1,11)
        def hdr(x): return V(x,float(O.ws(x,min(O.zhi(x),zt+.02)))-.03,float(O.zhi(x)))
        front=[hdr(u*abs(rail[0][0])) for u in us]; R.append(np.array(front)+[0,.05,-.02]); R.append(np.array(front)+[0,-.045,.03]); R.append(np.array(front)+[0,-.075,.14])
        for i,z in enumerate(zz[1:]):
            q=[]
            for u in us: x=u*abs(rail[i+1][0]); y=float(sh.roof(np.array(x),np.array(z)))-.15; e=smooth01((abs(u)-.72)/.28); q.append(V(x,lerp(y,rail[i+1][1],e),z if i else max(z,O.zhi(x)+.2)))
            R.append(q)
        if S.get('open'): # R101: no roof: a low wall behind the seats and that is all
            c.headrow=np.array(R); y0=c.belt(zr)-.15; xw=c.W(zr); K.add(np.array([[V(-xw,y0,zr+.1),V(0,y0+.02,zr+.1),V(xw,y0,zr+.1)],[V(-xw,c.floor,zr),V(0,c.floor,zr),V(xw,c.floor,zr)]]),'soft',c.SOFT,out='eye',dens=.35); return
        K.add(np.array(R),'fabric' if S.get('suedehead') else 'soft',head,tex='suede' if S.get('suedehead') else 'cloth',out='eye',crease=60,dens=.6,ao=.30); c.headrow=np.array(R)
        if S.get('stars'): c.stars(np.array(R))
        # B pillars and what stands behind the side windows
        ws=sh.wins; gaps=[(ws[i]['re'],ws[i]['y'],ws[i+1]['fr'],ws[i+1]['y']) for i in range(len(ws)-1) if ws[i+1]['z0']<zr+.3]
        for re,y1,fr,y2 in gaps:
            rr=[]
            for t in np.linspace(0,1,6):
                yb,yt_=c.belt((re.max()+fr.min())/2)+.03,T((re.max()+fr.min())/2)+.08; y=lerp(yb,yt_,t); za=float(np.interp(y,y1,re))-.03; zb_=float(np.interp(y,y2,fr))+.03
                p=[]
                for v,e in ((0,-.04),(0,.04),(.18,.08),(.5,.10),(.82,.08),(1,.04),(1,-.04)): z=lerp(za,zb_,v); p.append(V(-float(sh.side(np.array(z),np.array(y)))+e,y,z))
                rr.append(p)
            K.add(np.array(rr),'soft',pil,tex='cloth',out='eye',mirror=True,crease=60,dens=.6)
        # last pillar and rear wall, seen only when the head turns
        zl=max(w['z1'] for w in ws if w['z0']<zr); zl=min(zl,zr+.2)
        y0,y1=c.belt(zr)-.15,T(min(zr,sh.top_z[-1])); xw=c.W(zr); rx=abs(rail[-1][0]); ry=rail[-1][1]; hr=float(sh.roof(np.array(0.),np.array(zr)))-.15
        K.add(np.array([[V(-rx,ry,zr),V(0,hr,zr),V(rx,ry,zr)],[V(-xw,y0,zr+.1),V(0,y0+.02,zr+.1),V(xw,y0,zr+.1)],[V(-xw,c.floor,zr),V(0,c.floor,zr),V(xw,c.floor,zr)]]),'soft',c.SOFT,out='eye',dens=.35)
        if S.get('rearglass',True): K.add(np.array([[V(-rx*.72,hr-.22,zr-.02),V(rx*.72,hr-.22,zr-.02)],[V(-xw*.72,y0+.18,zr+.06),V(xw*.72,y0+.18,zr+.06)]]),'mirror','8FA3B5',out='eye',dens=.2)
    def stars(c,R):
        g=np.random.default_rng(5); P=R[3:]; n,m=P.shape[:2]
        for i in range(150):
            u,v=g.uniform(.4,m-1.4),g.uniform(0,n-1.05); a,b=int(v),int(u); fu,fv=u-b,v-a; p=(P[a,b]*(1-fu)+P[a,b+1]*fu)*(1-fv)+(P[a+1,b]*(1-fu)+P[a+1,b+1]*fu)*fv; r=g.choice([.006,.008,.012]); p=p-V(0,.008,0)
            c.K.add(np.array([[p+V(-r,0,-r),p+V(r,0,-r)],[p+V(-r,0,r),p+V(r,0,r)]]),'star','DCE8FF',out=p-V(0,9,0),dens=.05,cast=False)
    # ------------------------------------------------------------------------------------------------ dashboard
    def zface(c,x): u=abs(x)/c.Wd; return c.zf+c.S.get('wrap',.16)*u**3-c.S.get('slim',0)*(1-min(1,abs(x+c.ex)/1.0)**2)
    def dprof(c,x):
        """profile of the dash at x: upper pad, band, lower panel (z,y)"""
        O,S=c.O,c.S; xg=min(abs(x),O.ws_hw*.985); zb=float(O.zlo(xg))-.08+.25*max(0,abs(x)-xg); yb=float(O.ws(xg,O.zlo(xg)))-.03; zf=c.zface(x); yd=c.yd; lip=S.get('lip',.05); bh=S.get('band',.30); D=zf-zb
        pad=[(zb-.10,yb+.02),(zb+.06,yb-.02),(zb+.10,yb-.035),(zb+.17,yb-.035),(zb+.21,yb-.02),(lerp(zb,zf,.5),lerp(yb,yd,.5)+S.get('crown',.03)),(zf-.16,yd+.012),(zf-.06,yd-.004),(zf-.012,yd-.035),(zf,yd-.085),(zf-.02,yd-.125),(zf-lip-.02,yd-.135)]
        y1=yd-.14; y2=y1-bh; bz=S.get('bandz',.05); band=[(zf-lip,y1),(zf-lip+bz*.45,y1-bh*.33),(zf-lip+bz*.8,y1-bh*.66),(zf-lip+bz,y2)]
        q=zf-lip+bz; low=[(q-.02,y2-.004),(q+.05,y2-.03),(q+.085,y2-.09),(q+.09,y2-.22),(q+.06,y2-.40),(q-.02,y2-.58),(q-.25,y2-.86),(q-.7,y2-1.2),(q-1.3,y2-1.35)]
        return pad,band,low
    def dash(c):
        K,S=c.K,c.S; K.page=0; c.Wd=c.W(c.zf); us=np.r_[np.linspace(-1,-.86,3),np.linspace(-.8,.8,17),np.linspace(.86,1,3)]
        def at(part):
            rows=[]
            for u in us:
                x0=u*c.Wd; q=c.dprof(x0)[part]; rows.append([V(u*(c.W(z) if z<c.zf else c.Wd),y,z) for z,y in q])
            return np.array(rows).transpose(1,0,2)
        soft=c.SOFT; up=S.get('upper',('leather',soft)); K.add(at(0),up[0],up[1],tex=S.get('uppertex','leather'),out=c.E+V(0,1.5,-1.2),crease=50,st=[('v',.83,c.STI)] if S.get('stitch',True) else [],dens=.8)
        t=c.trim(); K.add(at(1),t['mat'],t['col'],tex=t['tex'],out='eye',crease=60)
        K.add(at(2),'leather',S.get('lower',c.A),tex='leather',out='eye',crease=50,st=[('v',.135,c.STI)] if S.get('stitch',True) else [],dens=.8)
        # chrome lines above and below the band
        for part,i,r in ((1,0,.011),(1,-1,.013)):
            if S.get('lines',True): L=at(part)[i]+V(0,0,.008); K.tube(L,r,'metal',c.MET,n=6,round=False,caps=False,dens=.6)
        if S.get('ambient'): K.tube(at(1)[-1]+V(0,-.024,.022),.008,'light',S['ambient'],n=5,round=False,caps=False,dens=.1,cast=False)
        # demister slots along the glass
        K.sheet(lambda u,v:V(u*c.Wd*.80,c.dprof(u*c.Wd*.80)[0][2][1]+.012,c.dprof(u*c.Wd*.80)[0][2][0]+.012+v*.055),np.linspace(-1,1,15),[0,1],'dark','2A2B2E',out=c.E+V(0,3,0),tex='slot',dens=.8)
        # speaker / sensor in the middle of the top
        if S.get('topspeaker',True):
            p=c.dprof(0)[0]; z=lerp(p[4][0],p[6][0],.45); y=lerp(p[4][1],p[6][1],.45)+S.get('crown',.03)*.9; K.plate(Frame(V(0,y,z),RX(-pi/2)),.62,min(.42,(p[6][0]-p[4][0])*.55),.012,.08,'dark','3A3B3E',tex='grille',bevel=.006)
        c.at=at
    def onband(c,x,t=.5,part=1,off=0.):
        """frame on the dash surface: x right, y up along the profile, z to the cabin"""
        def P(x):
            q=np.array(c.dprof(x)[part]); s=np.r_[0,np.cumsum(np.linalg.norm(np.diff(q,axis=0),axis=1))]; z=np.interp(t*s[-1],s,q[:,0]); y=np.interp(t*s[-1],s,q[:,1]); return V(x,y,z),q
        p,q=P(x); r=unit(P(x+.05)[0]-P(x-.05)[0]); i=min(int(t*(len(q)-1)),len(q)-2); d=unit(V(0,q[i][1]-q[i+1][1],q[i][0]-q[i+1][0])); n=unit(np.cross(r,d)); n=n if n[2]>0 else -n; u=np.cross(n,r); return Frame(p+n*off,np.stack([r,u,n],1))
    def vent(c,F,w,h,kind=None):
        K,S=c.K,c.S; kind=kind or S.get('vent','slats'); m=S.get('ventmet',c.MET)
        if kind=='round':
            r=h/2; K.lathe(F,[(r*.80,-.09),(r*.82,.02),(r*.88,.045),(r*.97,.05),(r*1.04,.03),(r*1.06,-.01)],'metal',m,n=26); K.lathe(F,[(0.0,-.075),(r*.82,-.075)],'dark','26282B',n=18)
            nb=S.get('blades',9)
            for i in range(nb):
                a=i*2*pi/nb; G=F.at(R=RZ(a)); K.bar(G.at(0,r*.46,-.035,R=RY(.7)),.022,r*.66,.075,'metal' if S.get('turbine') else 'dark',m if S.get('turbine') else '3D4044',axis='y')
            K.lathe(F,[(0,.03),(r*.14,.026),(r*.20,.0),(r*.20,-.06)],'metal',m,n=14)
        elif kind=='thin':
            K.ring(F,w,h,h*.5,[(-.012,-.07),(-.012,.012),(.0,.022),(.014,.018),(.02,0)],'metal',m,q=4); K.plate(F.at(0,0,-.08),w,h,.02,h*.45,'dark','26282B',bevel=0); 
            K.bar(F.at(0,0,-.02),w*.96,.014,.06,'metal',m); K.bar(F.at(w*.2,0,.004),.05,h*.5,.03,'metal',m,caps=True)
        else:
            K.ring(F,w,h,.05,[(-.02,-.08),(-.02,.014),(-.008,.028),(.010,.028),(.022,.012),(.024,-.01)],'metal',m,q=3); K.plate(F.at(0,0,-.10),w,h,.02,.04,'dark','232528',bevel=0)
            ns=S.get('slats',4)
            for i in range(ns): K.bar(F.at(0,(i+.5)/ns*h-h/2,-.035,R=RX(.42)),w*.97,.016,.075,'dark','4A4D52')
            K.bar(F.at(0,0,-.005),.018,h*.96,.05,'dark','3A3D41',axis='y'); K.bar(F.at(w*.16,0,.004),.055,.045,.035,'metal',m,caps=True)
            if S.get('organ'): G=F.at(0,-h/2-.055,.02); K.lathe(G,[(0,.105),(.018,.10),(.030,.082),(.026,.062),(.011,.05),(.010,-.02)],'metal',m,n=12)
    def button(c,F,w,h,i=None,col=None,mat='dark',d=.03): c.K.plate(F,w,h,d,min(w,h)*.28,mat,col or c.S.get('btn','3F4247'),bevel=.010,q=2,tex=None if i is None else 'icon:%d'%i,dens=1.7 if i is not None else .8)
    def knob(c,F,r,h,col=None,cap=None): 
        c.K.lathe(F,[(r*1.12,-.01),(r*1.12,.012),(r*1.0,.018),(r*.97,h*.86),(r*.86,h),(r*.80,h)],'metal',col or c.MET,n=22,tex='knurl'); c.K.lathe(F,[(r*.80,h),(r*.74,h-.012),(0,h-.012)],'dark',cap or '34373C',n=22)
    # ------------------------------------------------------------------------------------------------ instruments
    def cluster(c):
        K,S=c.K,c.S; K.page=0; kind=S.get('cluster','hood'); x=-c.ex; w,h=S.get('panel',(1.16,.44)); yp=c.ey-S.get('paneldrop',1.0 if h<.5 else 1.02); zp=c.zf+S.get('panelz',.02); F=look(V(x,yp,zp),V(0,.34,1)); c.panel=F
        if kind=='hood':
            hw=w/2+.13; yt=min(c.yh,yp+h/2+.17); y0=c.yd-.10; rows=[]; zb=c.zf-.62; n=15
            def arch(hw_,top,z,base,p=2.7): return [V(x+hw_*math.copysign(abs(math.cos(a))**(2/p),math.cos(a)),base+(top-base)*abs(math.sin(a))**(2/p),z+S.get('hoodrake',-.10)*0) for a in np.linspace(pi,0,n)]
            top=lambda t:lerp(yt,c.yd-.0,smooth01(t)); lipz=c.zf+S.get('hoodlip',.30)
            inner=[arch(hw-.05,yt-.045,lipz-.02,y0,3.2),arch(hw-.07,yt-.06,lipz-.12,y0,3.4),arch(hw-.09,yt-.075,zp-.06,y0,3.6)]
            outer=[arch(hw-.05,yt-.045,lipz-.02,y0,3.2),arch(hw-.03,yt-.018,lipz+.008,y0,3.0),arch(hw,yt,lipz-.03,y0),arch(hw+.01,yt+.004,lipz-.14,y0)]+[arch(hw+.03*t,top(t),lerp(lipz-.14,zb,t),y0-.02*t) for t in (.35,.7,1.)]
            hm=S.get('hood',(S.get('upper',('leather',c.SOFT))[0],c.SOFT)); K.add(np.array(outer),hm[0],hm[1],tex='carbon' if hm[0]=='carbon' else 'leather',out=V(x,yt+3,lipz+2),crease=65,st=[('v',.24,c.STI)] if S.get('stitch',True) and hm[0]!='carbon' else []); K.add(np.array(inner),'dark','36383C',out=V(x,yp,lipz+.4),crease=65,dens=.6)
            K.plate(F.at(0,-.04,-.045),w+.20,h+.26,.03,.12,'dark','2B2D31',bevel=.0,dens=.6); K.ring(F,w+.02,h+.02,S.get('panelr',.10),[(-.01,-.03),(-.01,.012),(.004,.022),(.018,.012),(.024,-.02)],'metal',c.MET,q=4)
        elif kind=='tablet':   # a free screen on a stalk
            K.plate(F.at(0,0,-.055),w+.05,h+.05,.055,.055,'dark','303338',bevel=.018); K.ring(F.at(0,0,-.03),w+.055,h+.055,.057,[(-.004,-.02),(.008,-.012),(.008,.012),(-.004,.02)],'metal',c.MET,q=4,dens=.6); K.box(Frame(V(x,yp-h/2+.02,zp-.13)),.5,.34,.12,.04,'dark',c.DARK,q=1)
        elif kind=='tubes':   # deep round pods in the dash
            rs=S.get('tubes',[(-.34,0,.27),(.34,0,.27)])
            for dx,dy,r in rs: G=F.at(dx,dy,-.02); K.lathe(G,[(r*.94,-.02),(r*.95,.05),(r*1.0,.085),(r*1.07,.085),(r*1.11,.055),(r*1.12,-.05)],'metal',c.MET,n=30); K.lathe(G,[(0,-.012),(r*.96,-.012)],'dark','222428',n=24)
            if S.get('podplate',True):
                t=c.trim(); K.plate(F.at(S.get('podx',0),0,-.05),S.get('podw',w+.24),h+S.get('podh',.12),.045,S.get('podr',.12),t['mat'],t['col'],tex=t['tex'],bevel=.012)
                if S.get('podlip',True):
                    L=w/2+.16; yt=yp+h/2+.07; K.add(np.array([[V(x+u*L,yt-.02-.06*u**4,zp+.02+.02),V(x+u*L,yt-.035-.06*u**4,zp+.17),V(x+u*(L+.01),yt+.0-.06*u**4,zp+.20),V(x+u*(L+.02),yt+.03-.07*u**4,zp+.15),V(x+u*(L+.03),lerp(yt,c.yd,.45)-.03*u**2,zp-.12),V(x+u*(L+.05),c.yd-.01,zp-.42)] for u in np.linspace(-1,1,13)]).transpose(1,0,2),S.get('upper',('leather',c.SOFT))[0],c.SOFT,tex='leather',out=c.E+V(0,2,0),crease=65)
        c.marks['panel']=(F.at(0,0,S.get('paneloff',.004)),w,h)
        # column shroud and stalks
        n=c.n; H=c.hub; Q=look(H,n); K.sweep([H-n*.62,H-n*.40,H-n*.20,H-n*.14],rrect(.34,.30,.10,3),'dark',c.DARK,up=(0,1,0),scale=[1.15,1.05,.95,.80],crease=60,dens=.6)
        for q in (-1,1):
            p=[Q([q*.12,.02,-.20]),Q([q*.30,.045,-.20]),Q([q*.46,.075,-.17]),Q([q*.60,.10,-.13])]; K.tube(cr(p,7),[.024,.024,.026,.030,.036,.036,.030],'dark','43464B',n=8); 
            if S.get('paddles'): pr=[Q([q*a,b,-.115]) for a,b in ((.20,-.02),(.34,-.03),(.44,.05),(.46,.20),(.38,.27),(.26,.17))]; F2=Frame(Q([q*.36,.11,-.12]),Q.R @ RZ(-q*.22)); K.plate(F2,.17,.42,.022,.07,'metal' if S['paddles']=='metal' else 'carbon',c.MET if S['paddles']=='metal' else '4A4D52',tex=None if S['paddles']=='metal' else 'carbon',bevel=.008)
    # ------------------------------------------------------------------------------------------------ centre of the dash
    def centre(c):
        K,S=c.K,c.S; K.page=0; mode=S.get('screen','panel'); h=S.get('vent_h',.24); vw=S.get('vent_w',.42)
        # vents by the doors
        for q in (-1,1):
            x=q*(c.Wd-.36-vw*.18)
            if S.get('sidevents',True): c.vent(c.onband(x,.5,off=.02),vw,h)
        if mode=='panel': w,sh=S.get('screen_wh',(1.12,.42)); F=look(V(S.get('screenx',.0),c.yd-.02+S.get('screeny',.0),c.zf+.045),V(-.12,.13,1)); K.plate(F.at(0,0,-.10),w+.07,sh+.07,.10,.07,'dark','2A2C30',bevel=.02); K.ring(F.at(0,0,-.01),w+.075,sh+.075,.072,[(-.006,-.03),(.010,-.02),(.012,.008),(.0,.016),(-.012,.012)],'metal',c.MET,q=4)
        elif mode=='wide': w,sh=S.get('screen_wh',(1.75,.52)); F=look(V(S.get('screenx',.12),c.yd+S.get('screeny',.02),c.zf+.05),V(-.16,.13,1)); K.plate(F.at(0,0,-.055),w+.05,sh+.05,.055,.05,'dark','2A2C30',bevel=.016)
        elif mode=='portrait': w,sh=S.get('screen_wh',(.86,.98)); F=look(V(.0,c.yd-.50,c.zf+.14),V(-.12,.30,1)); K.plate(F.at(0,0,-.08),w+.06,sh+.06,.08,.06,'dark','2A2C30',bevel=.018); K.ring(F.at(0,0,-.01),w+.064,sh+.064,.062,[(-.006,-.03),(.010,-.02),(.012,.008),(.0,.016),(-.012,.012)],'metal',c.MET,q=4)
        elif mode=='radio': w,sh=S.get('screen_wh',(.62,.17)); F=c.onband(S.get('screenx',.0),.5,off=.03); K.plate(F.at(0,0,-.05),w+.30,sh+.09,.045,.03,'dark','34373B',bevel=.010); K.ring(F.at(0,0,-.008),w+.02,sh+.02,.02,[(-.004,-.01),(.006,.0),(.012,.0),(.014,-.01)],'metal',c.MET,q=2); [c.knob(F.at(q*(w/2+.085),0,-.005),.048,.07) for q in (-1,1)]
        else: F=None
        if F is not None:
            if mode!='radio': K.plate(F.at(0,0,-.006),w,sh,.008,.03,'screen','101418',bevel=0,dens=.3)
            c.marks['screen']=(F.at(0,0,.006 if mode!='radio' else .004),w,sh)
        yb=c.yd-.14-S.get('band',.30)
        if S.get('cvents',True):
            for q in (-1,1): c.vent(c.onband(q*S.get('cvx',.36),S.get('cvt',.5),off=.02),S.get('cv_w',.42),S.get('cv_h',h))
        if S.get('clock'): F=c.onband(0,S.get('clockt',.5),off=.035); r=.125; K.lathe(F,[(r*.98,-.02),(r*1.0,.02),(r*1.12,.034),(r*1.2,.018),(r*1.24,-.03)],'metal',c.MET,n=30); K.lathe(F,[(0,0),(r,0)],'dark','EDE6D6',n=24); c.marks['clock']=(F.at(0,0,.006),2*r,2*r)
        # climate row: display, two knobs, buttons on a tilted plate below the band
        cl=S.get('climate','knobs')
        if cl:
            F=c.onband(0,.17,part=2,off=.02); W=S.get('climw',1.16); K.plate(F.at(0,0,-.05),W,.24,.055,.05,'gloss' if S.get('glossclim',True) else 'dark',S.get('climcol','303338'),bevel=.014)
            if cl=='knobs':
                for q in (-1,1): c.knob(F.at(q*(W/2-.15),0,.004),.082,.085)
                for i in range(6): c.button(F.at((i-2.5)*.125,.0,.004),.105,.085,i)
            elif cl=='toggles':
                for i in range(7): q=(i-3)*.145; c.button(F.at(q,-.01,.002),.10,.13,None); K.bar(F.at(q,.0,.045,R=RX(-.35)),.05,.10,.05,'metal',c.MET,axis='y',caps=True)
            elif cl=='touch':
                for i in range(8): c.button(F.at((i-3.5)*.135,0,.004),.115,.10,i,d=.012,col='34383D')
            elif cl=='three':
                for i in (-1,0,1): c.knob(F.at(i*.36,0,.004),.105,.075,col=S.get('knobcol','55585D')); K.ring(F.at(i*.36,0,.006),.26,.26,.13,[(-.006,0),(.002,.012),(.012,.0)],'metal',c.MET,q=5)
        if S.get('glove',True):   # glove box: seams and a push button
            u0,u1=.42,c.Wd-.30; q=lambda x,t:c.onband(x,t,part=2,off=.004); K.sheet(lambda x,t:q(x,t).p,np.linspace(u0,u1,7),np.linspace(.18,.62,6),'leather',S.get('lower',c.A),tex='leather',st=[('u',.0,'000000','gap'),('u',1.,'000000','gap'),('v',0.,'000000','gap'),('v',1.,'000000','gap'),('v',.10,c.STI)],dens=.8); c.button(c.onband(u0+.12,.24,part=2,off=.005),.13,.045,None,col='B9BCC0',mat='metal')
        if S.get('script'):   # the car's own name on the passenger's side
            F=c.onband(lerp(.75,c.Wd-.85,.55),S.get('scriptt',.5),off=.004); c.script(F,S['script'],S.get('scripth',.085))
    def script(c,F,text,h):
        import cv2
        G=cv2.FONT_HERSHEY_DUPLEX; s=1.; (tw,th),b=cv2.getTextSize(text,G,s,2); c.K.P.append(dict(P=np.array([[F([-h*tw/th*.62,h*.62,.0]),F([h*tw/th*.62,h*.62,.0])],[F([-h*tw/th*.62,-h*.62,.0]),F([h*tw/th*.62,-h*.62,.0])]]),flip=False,mat='script',col=hexc(c.MET),tex='text:'+text,crease=38,dens=1.6,page=0,group='C',st=[],ao=.3,cast=False)); p=c.K.P[-1]; v,f=k3.gridtri(p); n=np.cross(v[f[0,1]]-v[f[0,0]],v[f[0,2]]-v[f[0,0]])
        if n@(c.E-v[0])<0: p['flip']=True; del p['gt']
        c.K.P.pop()   # drawn by hand below: thin raised letters
        c.letters(F,text,h)
    def letters(c,F,text,h):
        """raised letters from strokes (own simple alphabet)"""
        A={'A':[[(0,0),(.35,1),(.7,0)],[(.13,.36),(.57,.36)]],'B':[[(0,0),(0,1),(.45,1),(.6,.86),(.6,.66),(.45,.53),(0,.53)],[(.45,.53),(.65,.38),(.65,.15),(.45,0),(0,0)]],'C':[[(.68,.84),(.5,1),(.2,1),(0,.75),(0,.25),(.2,0),(.5,0),(.68,.16)]],'D':[[(0,0),(0,1),(.38,1),(.68,.72),(.68,.28),(.38,0),(0,0)]],'E':[[(.6,1),(0,1),(0,0),(.6,0)],[(0,.52),(.5,.52)]],'F':[[(.6,1),(0,1),(0,0)],[(0,.52),(.5,.52)]],'G':[[(.68,.84),(.5,1),(.2,1),(0,.75),(0,.25),(.2,0),(.5,0),(.68,.2),(.68,.46),(.4,.46)]],'H':[[(0,0),(0,1)],[(.65,0),(.65,1)],[(0,.52),(.65,.52)]],'I':[[(0,0),(0,1)]],'K':[[(0,0),(0,1)],[(.62,1),(0,.42)],[(.2,.6),(.66,0)]],'L':[[(0,1),(0,0),(.58,0)]],'M':[[(0,0),(0,1),(.42,.35),(.84,1),(.84,0)]],'N':[[(0,0),(0,1),(.68,0),(.68,1)]],'O':[[(.2,0),(0,.25),(0,.75),(.2,1),(.52,1),(.72,.75),(.72,.25),(.52,0),(.2,0)]],'P':[[(0,0),(0,1),(.45,1),(.62,.85),(.62,.62),(.45,.47),(0,.47)]],'R':[[(0,0),(0,1),(.45,1),(.62,.85),(.62,.64),(.45,.5),(0,.5)],[(.34,.5),(.66,0)]],'S':[[(.6,.86),(.45,1),(.16,1),(0,.85),(0,.67),(.14,.54),(.48,.46),(.63,.32),(.63,.15),(.47,0),(.15,0),(0,.14)]],'T':[[(0,1),(.7,1)],[(.35,1),(.35,0)]],'U':[[(0,1),(0,.25),(.2,0),(.48,0),(.68,.25),(.68,1)]],'V':[[(0,1),(.35,0),(.7,1)]],'X':[[(0,1),(.66,0)],[(.66,1),(0,0)]],'Z':[[(0,1),(.64,1),(0,0),(.64,0)]],'0':[[(.18,0),(0,.25),(0,.75),(.18,1),(.44,1),(.62,.75),(.62,.25),(.44,0),(.18,0)]],'1':[[(0,.78),(.24,1),(.24,0)]],'3':[[(0,.88),(.16,1),(.45,1),(.6,.85),(.6,.66),(.45,.53),(.2,.53)],[(.45,.53),(.63,.36),(.63,.16),(.46,0),(.15,0),(0,.13)]],'5':[[(.58,1),(.08,1),(.03,.55),(.4,.6),(.62,.42),(.62,.18),(.44,0),(.14,0),(0,.12)]],'6':[[(.55,1),(.15,.72),(0,.3),(.16,0),(.46,0),(.62,.2),(.62,.38),(.46,.56),(.16,.56),(.02,.4)]],'7':[[(0,1),(.62,1),(.2,0)]],'8':[[(.3,.53),(.05,.66),(.05,.86),(.2,1),(.42,1),(.57,.86),(.57,.66),(.3,.53),(0,.36),(0,.14),(.16,0),(.46,0),(.62,.14),(.62,.36),(.3,.53)]],'9':[[(.07,0),(.47,.28),(.62,.7),(.46,1),(.16,1),(0,.8),(0,.62),(.16,.44),(.46,.44),(.6,.6)]],'-':[[(0,.5),(.4,.5)]],' ':[]}
        x=0; L=[]; gap=.42
        for ch in text: g=A.get(ch,[]); w=max([p[0] for s in g for p in s],default=.3); L.append((x,g)); x+=w+gap
        tot=x-gap; r=h*.075
        for x0,g in L:
            for s in g:
                p=np.array([F([(x0+a-tot/2)*h,(b-.5)*h,.004]) for a,b in s]); c.K.sweep(p,np.array([(-r,0),(-r*.8,r*.7),(r*.8,r*.7),(r,0)]),'script',c.MET,up=F.R[:,2],caps=False,out='eye',dens=.15,cast=False)
    # ------------------------------------------------------------------------------------------------ console between the seats
    def console(c):
        K,S=c.K,c.S; K.page=0; t=c.trim(1); hw=S.get('conw',.46); z0=c.zf-.02; z1=c.ez+.75; ya=c.yd-.14-S.get('band',.30)-.30; yb=c.cons
        if S.get('noconsole'): return
        path=cr([(0,ya+.02,z0-.10),(0,lerp(ya,yb,.28),z0+.16),(0,lerp(ya,yb,.75),z0+.55),(0,yb,z0+1.05),(0,yb,c.ez-.35)],12); c.conpath=path
        rows=[]; top=[]
        for i,p in enumerate(path):
            w=hw*(1+.10*(1-min(1,i/4))); rows.append([V(-w-.02,c.floor,p[2]),V(-w,p[1]-.10,p[2]),V(-w+.015,p[1]-.03,p[2]),V(-w+.06,p[1],p[2])]); top.append([V(-w+.055,p[1]-.004,p[2]),V(0,p[1]+.0,p[2]),V(w-.055,p[1]-.004,p[2])])
        K.add(np.array(rows).transpose(1,0,2),'leather',S.get('concol',c.A),tex='leather',out=V(-9,c.ey,0),mirror=True,crease=50,st=[('v',.90,c.STI)] if S.get('stitch',True) else [],dens=.7); K.add(np.array(top),t['mat'],t['col'],tex=t['tex'],out='eye',crease=60,dens=.8)
        if S.get('lines',True):
            for q in (-1,1): K.tube(np.array([r[0 if q<0 else -1] for r in top])+V(0,.006,0),.011,'metal',c.MET,n=6,round=False,caps=False,dens=.5)
        def on(z,x=0):
            i=np.interp(z,path[:,2],np.arange(len(path))); a=path[int(min(i,len(path)-2))]; b=path[int(min(i,len(path)-2))+1]; y=np.interp(z,path[:,2],path[:,1]); f=unit(V(0,a[1]-b[1],a[2]-b[2])); r=V(1,0,0); n=np.cross(r,-f)*-1; n=n if n[1]>0 else -n; return Frame(V(x,y,z),np.stack([r,np.cross(n,r),n],1))
        c.con=on; zl=c.hub[2]+S.get('leverz',.10); lev=S.get('lever','auto'); F=on(zl,S.get('leverx',-.10)); ky=c.ey-S.get('knoby',1.36)
        if lev=='auto':   # leather gaiterless selector
            K.plate(F,.24,.52,.02,.10,'gloss','2E3136',bevel=.008); K.box(F.at(0,.02,.05),.10,.10,.12,.03,'metal',c.MET,q=2,skip='k'); top_=max(.20,ky-F.p[1]); K.sweep([F.p+V(0,.05,0),F.p+V(0,top_*.6,.02),F.p+V(0,top_,.03)],rrect(.09,.075,.03,2),'metal',c.MET,up=(0,0,1),caps=False); K.box(Frame(F.p+V(0,top_+.05,.03),RX(-.25)),.155,.15,.30,.065,'leather',S.get('levercol',c.B),q=3,tex='leather'); K.box(Frame(F.p+V(0,top_+.075,-.10),RX(-.5)),.10,.06,.05,.02,'metal',c.MET,q=1)
        elif lev in ('manual','gated','cue'):
            top_=max(.42,ky-F.p[1]); b=F.p; col=S.get('knobcol2',c.MET)
            if lev=='gated':
                K.plate(F,.42,.50,.025,.05,'metal',c.MET,tex='brushed',bevel=.010)
                for dx in (-.11,0,.11): K.box(F.at(dx,0,.024),.045,.36,.012,.004,'dark','1E2023',q=1)
                K.box(F.at(0,0,.024),.265,.045,.0125,.004,'dark','1E2023',q=1)
            else:
                ring=[(.19,.015),(.19,.05),(.17,.10),(.135,.13),(.12,.19),(.085,.22),(.07,.29),(.035,.33)]; K.lathe(F,ring,'leather',S.get('gaiter','3A3C40'),n=16,tex='pleat:.14',crease=70); K.ring(F,.42,.44,.2,[(-.02,0),(-.01,.03),(.015,.03),(.03,0)],'metal',c.MET,q=4)
            K.tube([b+V(0,.12,0),b+V(.01,top_*.6,.03),b+V(.01,top_-.05,.05)],[.030,.026,.024],'metal',c.MET,n=10); k=b+V(.01,top_+.03,.055)
            if lev=='cue': K.lathe(Frame(k,RX(-pi/2)),[(0,.115),(.05,.105),(.092,.066),(.108,.0),(.092,-.066),(.05,-.105),(.03,-.12)],'gloss',S.get('ballcol','F1EBDC'),n=18)
            else: K.lathe(Frame(k,RX(-pi/2)),[(0,.10),(.04,.098),(.085,.075),(.10,.02),(.092,-.05),(.055,-.11),(.03,-.13)],S.get('knobmat','metal'),col,n=20)
        elif lev=='tee':   # T-handle
            top_=max(.34,ky-F.p[1]); K.plate(F,.30,.62,.02,.05,'gloss','2E3136',bevel=.008); K.tube([F.p,F.p+V(0,top_,.03)],.026,'metal',c.MET,n=10); K.box(Frame(F.p+V(0,top_+.04,.03)),.34,.10,.12,.045,'leather','3A3C40',q=3,tex='leather',st=[('v',.5,c.STI)]); K.box(Frame(F.p+V(-.176,top_+.04,.03)),.02,.05,.05,.009,'metal',c.MET,q=1)
        elif lev=='stub':   # small e-shifter
            K.plate(F,.20,.44,.016,.09,'gloss','2E3136',bevel=.006); K.box(F.at(0,.03,.075,R=RX(.3)),.09,.13,.13,.035,'metal',c.MET,q=2)
        elif lev=='seq':
            top_=max(.5,ky-F.p[1]+.12); K.tube([F.p,F.p+V(0,top_,.02)],.032,'metal','C8CBD0',n=12); K.lathe(Frame(F.p+V(0,top_+.06,.02),RX(-pi/2)),[(0,.10),(.05,.09),(.062,.03),(.055,-.08),(.03,-.10)],'metal',S.get('ballcol','C03028'),n=16)
        elif lev=='crystal':
            K.lathe(F,[(.13,0),(.13,.03),(.115,.045),(.10,.045)],'metal',c.MET,n=24); K.lathe(F,[(.10,.04),(.105,.10),(.085,.16),(.05,.19),(0,.195)],'crystal','DCEBF5',n=8,crease=10)
        # rotary, buttons, cup holders, armrest
        zc=zl+.52
        if S.get('rotary'): c.knob(on(zc,.06),.115,.06); [c.button(on(zc+dz,.06+dx),.09,.075,i) for i,(dx,dz) in enumerate(((-.2,-.1),(-.2,.05),(.2,-.1),(.2,.05)))]
        if S.get('conbtn',True): [c.button(on(zl+dz,.20),.115,.085,i) for i,dz in enumerate((-.22,-.11,0,.11,.22))]
        if S.get('cups',True):
            for dz in ((.0,.27) if not S.get('rotary') else (.32,)): F=on(min(zc+dz,c.ez-.45),.0 if S.get('rotary') else .02); K.lathe(F,[(.14,-.12),(.138,.004),(.146,.014),(.16,.012),(.165,-.004)],'metal',c.MET,n=20); K.lathe(F,[(0,-.02),(.14,-.02)],'dark','24262A',n=16)
        if S.get('hbrake'): F=on(c.ez-.55,.17); K.tube(cr([F.p+V(0,.03,.1),F.p+V(0,.12,-.12),F.p+V(0,.24,-.42),F.p+V(0,.27,-.52)],6),[.05,.055,.062,.062,.058,.04],'leather','3A3C40',n=10,tex='leather'); K.lathe(Frame(F.p+V(0,.275,-.56),RY(pi)@RX(.15)),[(0,.05),(.022,.045),(.024,-.02)],'metal',c.MET,n=10)
        K.box(Frame(V(0,yb+.10,(c.ez-.30+z1)/2)),2*hw*1.02,.26,z1-c.ez+.30,.09,'leather',S.get('armcol',c.A),q=3,skip='b',tex='leather',st=[('u',.10,c.STI),('u',.90,c.STI)] if S.get('stitch',True) else [],dens=.6)
        K.box(Frame(V(0,(yb+c.floor)/2-.05,(c.ez-.35+c.zr)/2)),2*hw*.96,yb-c.floor+.1,c.zr-c.ez+.35,.05,'leather',c.S.get('concol',c.A),q=1,skip='bk',dens=.3)
    # ------------------------------------------------------------------------------------------------ doors
    def doors(c):
        K,S,sh=c.K,c.S,c.sh; K.page=0; zb=c.zf-1.0; ze=S.get('doorend') or min(c.ez+1.0,sh.wins[0]['z1']+.1); c.ze=ze; w0=sh.wins[0]
        zs=np.r_[np.linspace(zb,c.zf+.25,4),np.linspace(c.zf+.45,ze,10)]; bl=lambda z:c.belt(max(z,w0['z0']+.0)); X=lambda z:-c.W(z)
        yj=c.yd-.14; bh=S.get('band',.30)
        # rows from the glass down: roll, inlay (runs on from the dash), padded panel, pocket
        def col(z):
            x=X(z); y=bl(z); a=smooth01((z-c.zf)/.5); yi=lerp(yj,min(yj,y-.16)-S.get('doordrop',.0)*a,a); th=.20
            up=[(x-.10,y+.05),(x-.02,y+.045),(x+.045,y+.025),(x+.09,y-.02),(x+.115,y-.075),(x+.105,y-.115),(x+.08,min(yi+.012,y-.125))]; inl=[(x+.075,min(yi+.008,y-.13)),(x+.10,yi-bh*.25),(x+.115,yi-bh*.6),(x+.115,yi-bh*.86)]
            yl=yi-bh*.86; low=[(x+.105,yl),(x+.15,yl-.03),(x+.175,yl-.09),(x+.18,yl-.24),(x+.14,yl-.36),(x+.11,yl-.46),(x+.105,c.floor+.95),(x+.10,c.floor+.35),(x+.06,c.floor)]
            return [V(p[0],p[1],z) for p in up],[V(p[0],p[1],z) for p in inl],[V(p[0],p[1],z) for p in low]
        c.dcol=col; Q=[col(z) for z in zs]; P=lambda i:np.array([q[i] for q in Q]).transpose(1,0,2); up=S.get('upper',('leather',c.SOFT)); kw=dict(out=V(0,c.ey-.4,c.ez-.6),mirror=True)
        K.add(P(0),up[0],S.get('doortop',up[1]),tex='leather',crease=60,st=[('v',.86,c.STI)] if S.get('stitch',True) else [],dens=.8,**kw); t=c.trim(); K.add(P(1),t['mat'],t['col'],tex=t['tex'],crease=60,dens=.9,**kw)
        K.add(P(2),'leather',S.get('doorlow',c.A),tex='leather',crease=60,st=[('v',.10,c.STI)] if S.get('stitch',True) else [],dens=.6,**kw)
        if S.get('lines',True):
            for i in (0,-1): K.tube(P(1)[i]+V(.012,0,0),.011,'metal',c.MET,n=6,round=False,caps=False,dens=.4,mirror=True)
        if S.get('ambient'): K.tube(P(1)[-1]+V(.022,-.024,0),.008,'light',S['ambient'],n=5,round=False,caps=False,dens=.1,cast=False,mirror=True)
        # insert panel with seams, armrest, pull, latch, switches, speaker
        yl=lambda z:col(z)[2][3][1]; zi=np.linspace(c.zf+.75,ze-.12,8); quilt=S.get('doortex','leather')
        K.add(np.array([[col(z)[2][3]+V(.022,-.02+dy,0) for z in zi] for dy in (.0,-.12)]+[[V(col(z)[2][5][0]+.02,yl(z)-.26,z) for z in zi]]),'leather',S.get('insert',c.B),tex=quilt,crease=60,dens=.6,**kw)
        za,zb2=c.hub[2]+.35,ze-.15; ya=yl((za+zb2)/2)-.20; xa=X((za+zb2)/2); L=zb2-za
        K.box(Frame(V(xa+.26,ya,(za+zb2)/2),RX(.03)),.34,.17,L,.07,'leather',S.get('armcol',c.A),q=2,skip='lkb',tex='leather',st=[('u',.12,c.STI)] if S.get('stitch',True) else [],mirror=True,dens=.7)
        F=Frame(V(xa+.27,ya+.085,za+.22)); K.box(F,.22,.03,.42,.014,'gloss','2E3136',q=1,skip='b',mirror=True)
        for i in range(4): K.bar(F.at(-.05+.1*(i%2),.028,-.10+.17*(i//2),R=RX(-.2)),.075,.11,.03,'metal',c.MET,axis='x',caps=True,mirror=True)
        # latch in the inlay, close to the wheel where it is seen
        zh=c.hub[2]+.02; y=col(zh)[1][2]; G=Frame(y+V(.03,.02,0),np.stack([V(0,0,-1),V(0,1,0),V(1,0,0)],1)); K.plate(G.at(0,0,-.03),.44,.15,.035,.07,'dark',c.DARK,bevel=.012,mirror=True); K.ring(G,.45,.16,.075,[(-.006,-.01),(.0,.012),(.014,.012),(.02,-.01)],'metal',c.MET,q=4,mirror=True); K.box(G.at(-.03,.0,.035,R=RY(.12)),.30,.055,.03,.014,'metal',c.MET,q=2,mirror=True)
        # tweeter in the corner by the mirror and the big speaker low in front
        zt=min(w0['z0']+.10,c.zf-.05); ym=(bl(zt)+.0)
        zp=c.zf+.55; p=col(zp)[2][5]; G=Frame(V(p[0]+.012,c.floor+1.0,zp),np.stack([V(0,0,-1),V(0,1,0),V(1,0,0)],1)); K.lathe(G,[(0,.03),(.16,.028),(.29,.012)],'dark','4A4D52',n=18,tex='grille',mirror=True); K.lathe(G,[(.285,.0),(.30,.034),(.33,.02),(.335,-.01)],'metal',c.MET,n=20,mirror=True)
        # behind the door: side trim to the rear
        if c.zr>ze+.1:
            zz=np.linspace(ze-.01,c.zr,5); K.add(np.array([[V(X(z)-.06,c.belt(z)+.05,z) for z in zz],[V(X(z)+.07,c.belt(z)-.02,z) for z in zz],[V(X(z)+.12,c.belt(z)-.5,z) for z in zz],[V(X(z)+.10,c.floor,z) for z in zz]]),'leather',c.B if c.rear else c.SOFT,tex='leather',dens=.35,crease=60,**kw)
    # ------------------------------------------------------------------------------------------------ steering wheel
    def wheel(c):
        K,S=c.K,c.S; K.page=0; H=c.hub; Q=look(H,c.n); W=S.get('wheel',{}); r=W.get('r',.655); t=W.get('t',.050); g='W'; flat=W.get('flat',0); N=40; kind=W.get('kind','round'); c.Q=Q; c.rimr=r
        def rim(a):
            """a: 0 at the top, clockwise seen by the driver"""
            x,y=r*math.sin(a),r*math.cos(a)
            if kind=='yoke': e=2/3.4; x=r*1.04*math.copysign(abs(math.sin(a))**e,math.sin(a)); y=r*(.52 if math.cos(a)>0 else .72)*math.copysign(abs(math.cos(a))**e,math.cos(a))
            if flat and y<-r*(1-flat): d=-r*(1-flat)-y; y=-r*(1-flat)-d*.18
            return V(x,y,0)
        c.rim=rim; A_=np.linspace(0,2*pi,N+1); P=np.array([rim(a) for a in A_])
        def thick(a): th=abs(((a+pi) % (2*pi))-pi); q=W.get('grip',.14); return 1+q*math.exp(-((th-1.32)/.26)**2)-.04*math.exp(-((th-pi)/.8)**2)
        cols=W.get('segs',[(0,2*pi,W.get('mat','leather'),W.get('col',c.B),W.get('tex','leather'))]); prof=circle(1,10); c.thick=lambda a:t*thick(a)
        for a0,a1,mat,col,tex in cols:
            n=max(5,int(N*(a1-a0)/(2*pi))+1); aa=np.linspace(a0,a1,n); path=np.array([Q(rim(a)) for a in aa]); tt=np.array([Q.R @ (rim(a+.01)-rim(a-.01)) for a in aa]); tt=unit(tt); nrm=Q.R[:,2]; rows=[]
            for p,tg,a in zip(path,tt,aa): x=np.cross(tg,nrm); rows.append(p+(prof[:,:1]*x+prof[:,1:]*nrm*W.get('oval',1.12))*t*thick(a))
            K.add(np.array(rows),mat,col,tex=tex,group=g,crease=70,st=[('u',W.get('seam',.62),W.get('sti',c.STI),'st')] if W.get('stitch',True) and mat in ('leather','fabric') else [],dens=1.1)
        for a in W.get('rings',[]): 
            p,tg=Q(rim(a)),unit(Q.R @ (rim(a+.01)-rim(a-.01))); K.lathe(look(p,tg,Q.R[:,2]),[(t*1.0*thick(a),-.016),(t*1.07*thick(a),-.012),(t*1.07*thick(a),.012),(t*1.0*thick(a),.016)],'metal',W.get('ringcol',c.MET),n=14,group=g)
        if W.get('mark'): a=.10; aa=np.linspace(-a,a,5); rows=[]; [rows.append(Q(rim(b))+(prof[:,:1]*np.cross(unit(Q.R @ (rim(b+.01)-rim(b-.01))),Q.R[:,2])+prof[:,1:]*Q.R[:,2]*W.get('oval',1.12))*t*1.05) for b in aa]; K.add(np.array(rows),'fabric',W['mark'],group=g,crease=70)
        # spokes: from the pad to the rim
        sp=W.get('spokes',[(pi/2,.17,.12),(-pi/2,.17,.12),(pi,.15,.12)]); smat=W.get('smat',('metal',c.MET,'brushed')); pr=W.get('pad',(.40,.30,.12)); dish=W.get('dish',.09)
        for a,w0,w1 in sp:
            e=rim(a); L=np.linalg.norm(e); d=e/L; s0=W.get('s0',.12); cs=[]
            for u in np.linspace(0,1,6): m=d*lerp(s0,L-.01,u); w=lerp(w0,w1,smooth01(u))+.05*smooth01((u-.8)/.2); z=lerp(-dish*.35,.0,smooth01(u))-.010; x=np.array([d[1],-d[0],0]); h=W.get('sth',.030); q=np.array([(-.5,0),(-.46,.6),(-.36,1),(.36,1),(.46,.6),(.5,0),(.40,-.8),(-.40,-.8),(-.5,0)]); cs.append(Q(m+q[:,:1]*w*x+np.c_[np.zeros((9,2)),z+q[:,1]*h]))
            K.add(np.array(cs),smat[0],smat[1],tex=smat[2] if len(smat)>2 else None,group=g,crease=55)
            for hx in W.get('holes',[]):   # drilled spokes
                m=d*lerp(s0,L,hx); K.lathe(Q.at(m[0],m[1],-.010-dish*.35*(1-hx)+W.get('sth',.030)+.003),[(.0,-.004),(.030,-.004),(.036,.003),(.044,.0)],'dark','26282B',n=12,group=g)
        # airbag pad / horn
        F=Q.at(0,W.get('pady',-.01),-.03); pk=W.get('padkind','box')
        if pk=='box':
            K.sweep([F([0,0,-.08]),F([0,0,.0]),F([0,0,.045]),F([0,0,.075]),F([0,0,.09])],rrect(pr[0],pr[1],pr[2],5),W.get('padmat','leather'),W.get('padcol',c.B),up=Q.R[:,1],scale=[.96,1.,.985,.94,.86],tex='leather',group=g,crease=50,st=[('v',.66,W.get('sti',c.STI),'seam')] if W.get('stitch',True) else [])
        elif pk=='disc': R_=pr[0]/2; K.lathe(F,[(R_*.9,-.08),(R_,.0),(R_*.99,.045),(R_*.90,.075),(R_*.6,.092),(0,.098)],W.get('padmat','leather'),W.get('padcol',c.B),n=28,group=g,tex='leather',crease=50)
        z=.094 if pk=='box' else .099
        er=W.get('cap',.062); K.lathe(F.at(0,0,z),[(er*1.12,-.012),(er*1.12,.006),(er*1.0,.012),(er*.92,.008)],'metal',c.MET,n=22,group=g); K.lathe(F.at(0,0,z),[(er*.94,.008),(er*.5,.013),(0,.014)],'gloss',W.get('capcol','3A3E45'),n=20,group=g)
        if W.get('btns',True):
            for q in (-1,1):
                G=Q.at(q*(pr[0]/2+W.get('bx',.085)),W.get('by',.0),.022,R=RY(-q*.12)); K.plate(G.at(0,0,-.02),.125,.17,.022,.04,'gloss','2E3136',bevel=.006,group=g)
                for i,(dx,dy) in enumerate(((-.028,.045),(.028,.045),(-.028,0),(.028,0),(-.028,-.045),(.028,-.045))): K.plate(G.at(dx,dy,.001),.048,.036,.010,.010,'dark','565A60',bevel=.004,q=1,group=g,tex='icon:%d'%(i+(3 if q>0 else 0)),dens=1.8)
        c.meta['hide']=shell.HIDE.get(c.car,[]); c.meta['hub']=[round(float(v),4) for v in H]; c.meta['axis']=[round(float(v),4) for v in c.n]
    # ------------------------------------------------------------------------------------------------ hands in gloves
    def hands(c):
        import hand
        K,S=c.K,c.S; Q=c.Q; W=S.get('wheel',{}); a=W.get('grip_a',1.36); G=S.get('glove_',{}); c.meta['arms']=[]
        for q in (-1,1):
            p=c.rim(q*a); tg=c.rim(q*a+.02)-c.rim(q*a-.02); tg=unit(tg)*(1 if q<0 else -1); t=c.thick(a); out=unit(np.cross(tg,[0,0,1]))*(1 if q<0 else -1); 
            # local axes of the hand: Y along the rim upwards, X outwards from the wheel, Z to the driver
            up=tg if tg[1]>0 else -tg; ox=unit(np.cross(up,[0,0,1])); ox=ox if ox[0]*q>0 else -ox; R=np.stack([ox*q,up,np.cross(ox*q,up)],1)
            v,f,n,cuff=hand.mesh(t); v=v*[q,1,1]; n=n*[q,1,1]; f=f if q>0 else f[:,::-1]; cuff=cuff*[q,1,1]
            w=Q(p+(v @ R.T)); nn=n @ R.T @ Q.R.T; K.raw(w,f,nn,'glove',G.get('col','6B4A33'),tex='leather',dens=.9,group='W',page=1); wr=Q(p+R @ cuff)
            el=V(c.E[0]+q*S.get('elbow',.82),c.ey-1.62,c.ez-.28); L=np.linalg.norm(el-wr); c.meta['arms'].append(dict(side='L' if q<0 else 'R',wrist=[round(float(x),4) for x in wr],elbow=[round(float(x),4) for x in el]))
            # forearm along +Z of its own frame, wrist at the origin; posed by the game
            A=look(wr,unit(el-wr)); c.sleeve(A,q,G.get('sleeve','3C4654'),L)
    def sleeve(c,A,q,col,L):
        K=c.K; g='L' if q<0 else 'R'; rows=[]; rng=np.random.default_rng(4)
        prof=[(-.05,.098,.075),(.03,.100,.078),(.05,.118,.094),(.09,.128,.103),(.16,.124,.101),(.24,.132,.108),(.33,.131,.109),(.43,.142,.118),(.56,.146,.123),(.72,.158,.134),(.92,.168,.145),(1.15,.176,.152),(1.4,.18,.158)]
        a=-np.linspace(0,2*pi,19)
        for i,(z,rx,ry) in enumerate(prof): w=1+(.030*np.sin(a*3+i*1.7)+.018*np.sin(a*5-i*2.3))*(i>3); rows.append(A(np.stack([rx*np.cos(a)*w,ry*np.sin(a)*w,np.full(19,z)],1)))
        K.add(np.array(rows[2:]),'fabric',col,tex='cloth',group=g,crease=80,page=1,dens=.7,st=[('v',.055,'20242B','seam')]); K.add(np.array(rows[:3]),'glove',c.S.get('glove_',{}).get('strap','4E3524'),tex='leather',group=g,crease=80,page=1,dens=.8)
        c.meta['arms'][-1]['len']=1.4
    # ------------------------------------------------------------------------------------------------ seats
    def seat(c,x,z,y,w=1.42,rear=False,bucket=False):
        """z: front edge of the cushion, y: top of the cushion"""
        K,S=c.K,c.S; K.page=1; A,B=c.S.get('seatA',c.A),c.S.get('seatB',c.B); D=1.62; hb=1.95 if not rear else 1.5; rake=math.radians(20); bol=S.get('bolster',.12)*(1.5 if bucket else 1); tex=S.get('seattex','perf')
        us=np.array([-1,-.96,-.84,-.70,-.60,-.3,0,.3,.60,.70,.84,.96,1]); I=[4,9,0,5,8,13]
        if rear: us=np.array([-1,-.84,-.60,.60,.84,1]); I=[2,4,0,3,3,6]
        hgt=lambda u:bol*smooth01((abs(u)-.52)/.34)-.10*smooth01((abs(u)-.90)/.1)
        def cush(u,v): zz=lerp(0,D,v); fr=smooth01(v/.12); return V(x+u*w/2,y-.16*(1-fr)**1.0+hgt(u)*(.55+.45*fr)-.05*v,z+zz)
        vs=[0,.03,.07,.12,.3,.6,1.] if not rear else [0,.05,.12,1.]; mid=lambda f,a,b,vv,mat,col,tex,st,d=.7: K.add(np.array([[f(u,v) for u in us[a:b]] for v in vv]),mat,col,tex=tex,out=V(x,y+3,z-.4),crease=60,st=st,dens=d)
        mt=S.get('seatmat','leather'); st=[('u',.0,c.STI,'seam'),('u',1.,c.STI,'seam')]
        mid(cush,I[0],I[1],vs,mt,A,tex,[]); mid(cush,I[2],I[3],vs,mt,B,'leather',[('u',.93,c.STI,'seam')]); mid(cush,I[4],I[5],vs,mt,B,'leather',[('u',.07,c.STI,'seam')])
        # skirt
        o=[V(x-w/2,0,z+D),V(x-w/2,0,z+.06),V(x-w/2+.08,0,z-.0),V(x+w/2-.08,0,z-.0),V(x+w/2,0,z+.06),V(x+w/2,0,z+D)]; K.add(np.array([[p+V(0,y-.13+(0 if abs(p[0]-x)<w/2-.02 else .03),0) for p in o],[p+V(0,y-.32,0) for p in o],[p+V(0,y-.42,.05) for p in o]]),'dark' if not bucket else 'carbon',S.get('seatbase',c.DARK),out=None,dens=.3)
        # backrest
        n=V(0,math.sin(rake),-math.cos(rake)); b0=V(x,y-.02,z+D-.10); al=V(0,math.cos(rake),math.sin(rake)); prof=[(0,.96),(.18,1.0),(.5,1.02),(.78,.98),(.92,.82),(1.,.66)]
        def back(u,v): ww=np.interp(v,[p[0] for p in prof],[p[1] for p in prof]); return b0+al*v*hb+V(u*w/2*ww,0,0)+n*(.12+hgt(u)*1.15*(1-.5*smooth01((v-.6)/.4))+.05*math.sin(v*pi)-.10*smooth01((v-.94)/.06))
        vv=[0,.2,.45,.7,.85,.94,1.] if not rear else [0,.45,.85,1.]; mk=lambda a,b,col,tex,st:K.add(np.array([[back(u,v) for u in us[a:b]] for v in vv[::-1]]),mt,col,tex=tex,out=V(x,y+1,z-3),crease=60,st=st,dens=.6)
        mk(I[0],I[1],A,tex,[]); mk(I[2],I[3],B,'leather',[('u',.93,c.STI,'seam')]); mk(I[4],I[5],B,'leather',[('u',.07,c.STI,'seam')])
        K.add(np.array([[back(u,v)-n*(.0 if abs(u)==1 and 0 else .34) for u in (-1,-.5,0,.5,1)] for v in vv]),'dark' if not bucket else 'carbon',S.get('seatback',c.DARK),out=V(x,y+1,z+9),dens=.25)
        for q in (-1,1): K.add(np.array([[back(q,v),back(q,v)-n*.34] for v in vv]),mt,B,out=V(x+q*9,y,z),dens=.3)
        K.add(np.array([[back(u,1.) for u in (-1,-.5,0,.5,1)],[back(u,1.)-n*.34 for u in (-1,-.5,0,.5,1)]]),mt,B,out=V(x,y+99,z),dens=.3)
        if S.get('headrest',True) and not bucket:
            p=b0+al*(hb+.24)+n*.02; [K.tube([p+V(q*.13,-.30,-.05),p+V(q*.13,0,0)],.018,'metal',c.MET,n=6,round=False,caps=False,dens=.2) for q in (-1,1)]; K.box(Frame(p,RX(-rake)),.70,.42,.22,.10,mt,A,q=1 if rear else 2,tex='leather',dens=.5)
    def seats(c):
        S=c.S; w=S.get('seatw',1.42); y=c.ey-2.12; b=S.get('bucket',False); zc=c.ez-1.18
        for q in (-1,1): c.seat(q*c.ex,zc,y,w,bucket=b)
        if c.rear and c.zr>c.ez+2.0:
            for q in (-1,1): c.seat(q*c.ex*.92,c.zr-1.75,y-.05,1.5,rear=True)
        if S.get('open'): return
        # belts on the B pillars
        K=c.K; K.page=1; z=min(c.ez+.95,c.ze+.05)
        for q in (-1,1):
            x=q*(c.W(z)-.02); yt=float(c.sh.top(z))-.22; a=V(x*.965 if False else x-q*.16,yt,z); xs_=float(c.sh.side(np.array(z),np.array(yt)))-.16; a=V(q*xs_,yt,z); b_=V(q*(c.W(z)-.12),c.floor+.5,z+.05); K.add(np.array([[p+V(0,0,-.085),p+V(0,0,.085)] for p in (a,lerp(a,b_,.5),b_)]),'fabric',S.get('belt','6A6E75'),tex='web',out=V(0,c.ey,z),dens=.4); K.plate(Frame(a+V(-q*.012,0,0),np.stack([V(0,0,-q),V(0,1,0),V(-q,0,0)],1) if q>0 else np.stack([V(0,0,-1),V(0,1,0),V(1,0,0)],1)),.24,.12,.03,.03,'dark',c.DARK,bevel=.008,dens=.4)
    # ------------------------------------------------------------------------------------------------ above the windscreen
    def overhead(c):
        K,S,O,sh=c.K,c.S,c.O,c.sh; K.page=1; hd=c.HEAD
        if S.get('open'): return
        roofy=lambda x,z:float(sh.roof(np.array(x),np.array(z)))-.15
        if S.get('visors',True):
            for q in (-1,1):
                x=q*c.ex*.98; z0=float(O.zhi(x))+.10; y0=float(O.ws(x,O.zhi(x)))-.115; z1=min(z0+.52,c.ez-.62)
                if z1-z0<.22: continue
                y1=min(roofy(x,z1)-.04,y0+.24); F=look(V(x,(y0+y1)/2,(z0+z1)/2),unit(np.cross(V(1,0,0),unit(V(0,y1-y0,z1-z0))))*-1 if False else unit(V(0,-(z1-z0),(y1-y0)))); K.box(F,1.24,np.hypot(z1-z0,y1-y0),.05,.024,'soft',S.get('visorcol',hd),q=1,tex='leather',cast=False,st=[('v',.06,c.STI,'seam')] if S.get('stitch',True) else [],dens=.7)
        # console with the reading lamps
        if S.get('roofpod',True):
            z0=float(O.zhi(0))+.16; y0=float(O.ws(0,O.zhi(0)))-.09; F=look(V(0,y0+.03,z0+.20),V(0,-1,.28)); K.plate(F.at(0,0,-.03),.72,.40,.06,.10,'soft',hd,bevel=.02,tex='leather',dens=.6)
            for q in (-1,1): K.plate(F.at(q*.21,.02,.03),.15,.15,.010,.05,'light','FFF1D8',bevel=.004,dens=.3)
            for i in range(3): c.button(F.at((i-1)*.085,-.02,.03),.07,.07,i)
        if S.get('handles',True):
            for q in (1,):
                r=np.array(c.rail); j=[i for i in range(len(r)) if r[i][2]>float(sh.wz1)+.15][:3]
                if len(j)>1: a,b=r[j[0]],r[min(j[0]+2,len(r)-1)]; a=a*[-1,1,1]+V(-.10,-.13,0); b=V(-b[0]-.10,b[1]-.13,a[2]+.62); K.tube(cr([a+V(.06,.07,0),a+V(0,.0,.07),(a+b)/2+V(-.01,-.02,0),b+V(0,0,-.07),b+V(.06,.07,0)],10),.030,'leather',c.SOFT,n=8,dens=.4)
        if not S.get('rearmirror',True): return # R82: it could never show a real picture
        # interior mirror: stalk from the glass, housing, reflecting face turned to the driver
        zt=float(O.zhi(0)); zg=zt-S.get('mirz',.34); yg=float(O.ws(0,zg)); p=V(S.get('mirx',.0),yg-S.get('mirdrop',.27),zg+S.get('miroff',.13)); lim=c.ey+S.get('mirlow',.26)
        p[1]=max(p[1],min(lim,yg-.20)); F=look(p,unit(unit(c.E-p)+unit(V(0,.02,1))*.85)); w,h=S.get('mirror',(.92,.25)); K.tube([V(p[0],yg-.02,zg-.03),V(p[0],yg-.08,zg+.02),p-F.R[:,2]*.05],[.055,.04,.03],'dark',c.DARK,n=8,round=False,caps=False); K.plate(Frame(V(0,yg-.03,zg-.05),RX(.5)),.30,.30,.05,.08,'dark',c.DARK,bevel=.02,dens=.4)
        K.sweep([F([0,0,-.10]),F([0,0,-.085]),F([0,0,-.05]),F([0,0,.0]),F([0,0,.012])],rrect(w+.045,h+.045,.085,4),'dark',c.DARK if not S.get('mirtrim') else S['mirtrim'],up=F.R[:,1],scale=[.72,.88,.98,1.,.985],crease=60); K.plate(F.at(0,0,.012),w,h,.010,.07,'mirror','A9BDCF',bevel=0,dens=.4); c.marks['mirror']=(F.at(0,0,.026),w*.985,h*.96)
    # ------------------------------------------------------------------------------------------------ floor, pedals
    def shellmap(c):
        """rays against the outer skin of the body alone"""
        if not hasattr(c,'_skin'):
            import bodies,rt
            T=[]; sh,O=c.sh,c.O; whole=rt.Scene(np.concatenate([p['v'][p['f']] for p in bodies.load(c.car) if p['kind'] not in 'WH' and p['cat'] in 'PGKXC']))
            for p in bodies.load(c.car):
                if p['kind'] in 'WH' or p['cat'] not in 'PGKXCLJRVA' or c.car=='wagon71' and p['cat'] in 'KC': continue
                t=p['v'][p['f']]
                if p['cat'] in 'KXC': # not the old seats and the old dash
                    q=t.mean(1); x,y,z=np.abs(q[:,0]),q[:,1],q[:,2]; zz=np.clip(z,sh.wins[0]['z0'],max(w['z1'] for w in sh.wins)); by=sh.belt(zz); wide=np.where(y>by,sh.side(zz,np.maximum(y,by)),sh.side(zz,by))
                    lid=np.where(z<O.z1+.1,O.ws(np.minimum(x,O.ws_hw),np.clip(z,O.z0,O.z1)),np.where(z<O.z1+3.8,sh.roof(np.minimum(x,O.ws_hw),np.clip(z,O.z1+.1,O.z1+3.8)),by)); m=(x<wide-.24)&(y<lid-.22)&(z>float(O.zlo(0))+.02)&(z<c.ez+6.); i,_,_=whole.trace(q+[.004,.05,.003],np.tile([0,1.,0],(len(q),1))); t=t[~(m&(i>=0))] # nothing above it: it is the skin itself
                T.append(t)
            c._skin=rt.Scene(np.concatenate(T))
        return c._skin
    def tuck(c,P,up=.10,ahead=.08):
        """R82: nothing of the inside may come out through the bonnet, the glass, the boot lid or the nose"""
        P=np.array(P,float); q=P.reshape(-1,3); S=c.shellmap(); y0=c.floor+.6; n=len(q)
        top=np.full(n,-99.) # two rays side by side: one alone can slip through the seam of the body
        for dx in (.013,-.021): o=np.stack([q[:,0]+dx,np.full(n,9.),q[:,2]],1); i,t,_=S.trace(o,np.tile([0,-1.,0],(n,1))); top=np.maximum(top,np.where(i>=0,9.-t,-99.))
        top=np.where(top<-9,99,top); q[:,1]=np.where(top>y0,np.minimum(q[:,1],top-up),q[:,1])
        for sg in (-1,1): # and not through the sides, at the foot of the pillars
            m=q[:,0]*sg>1.2
            if m.any():
                w=np.full(m.sum(),99.)
                for dy in (0,-.12): o=np.stack([np.zeros(m.sum()),q[m,1]+dy,q[m,2]],1); i,t,_=S.trace(o,np.tile([sg,0,0.],(m.sum(),1))); w=np.minimum(w,np.where(i>=0,t,99.))
                x=np.abs(q[m,0]); q[m,0]=sg*np.where(w>x-.9,np.minimum(x,w-.07),x)
        m=q[:,2]<c.zf+.1
        if m.any():
            z=np.full(m.sum(),-99.); st=c.zf+(1.4 if c.car in ('lct','wagon71') else .1) # the truck's nose stands right before the dash
            for dy in (0,.4,.9,1.5)+((-.3,-.7,-1.2,1.9) if c.car in ('lct','wagon71') else ()): o=np.c_[q[m,0]*.96,np.minimum(q[m,1]+dy,max(c.yd-.2,0)),np.full(m.sum(),st)]; i,t,_=S.trace(o,np.tile([0,0,-1.],(m.sum(),1))); z=np.maximum(z,np.where(i>=0,st-t,-99))
            q[m,2]=np.maximum(q[m,2],np.minimum(z+ahead,c.zf+.05))
        return q.reshape(P.shape)
    def arches(c):
        '''inner face and rear end of the front wheels: they must not look into the footwell (R82)'''
        import bodies
        V_=[p['v'][np.unique(p['f'])] for p in bodies.load(c.car) if p['kind']=='W']
        if not V_: return None
        v=np.concatenate(V_); v=v[v[:,2]<0]; return float(np.abs(v[:,0]).min()),float(v[:,2].max()),float(v[:,2].min()),float(v[:,1].max())
    def floorwork(c):
        n0=len(c.K.P); c.floorwork_()
        import bodies
        if c.car in bodies.STREET:
            for p in c.K.P[n0:n0+(5 if c.car in ('lct','wagon71') else 4)]: p['P']=c.tuck(p['P']); p.pop('gt',None)
    def floorwork_(c):
        K,S=c.K,c.S; K.page=1; f=c.floor; z0=c.zf-1.75; zz=[z0,c.ez,c.zr]; W=lambda z:c.W(z)-.05; ar=c.arches()
        if ar:   # side walls of the footwell round the wheel arches, up to the underside of the dash
            xi=min(ar[0]-.10,W(z0)); zb=ar[1]+.12; top=c.yd-.42; zs=[(W(c.zf+.35)+.02,c.zf+.35)]
            if zb<c.zf+.2: zs+=[(W(min(zb+.35,c.zf+.2)),min(zb+.35,c.zf+.2))]
            zs+=[(xi,min(zb,c.zf+.05)),(xi,z0-.55)]
            K.add(np.array([[V(-x,y,z) for x,z in zs] for y in (f-.02,(f+top)/2,top)]),'fabric',c.CARP,tex='carpet',out='eye',dens=.35,mirror=True)
            K.add(np.array([[V(-xi-.02,y,z0-.50),V(0,y,z0-.50),V(xi+.02,y,z0-.50)] for y in (f+.2,top)]),'fabric',c.CARP,tex='carpet',out='eye',dens=.25)
        K.add(np.array([[V(-W(z),f,z),V(0,f,z),V(W(z),f,z)] for z in zz]),'fabric',c.CARP,tex='carpet',out='eye',dens=.35); y=c.yd-1.0
        K.add(np.array([[V(-W(z0),f,z0),V(0,f,z0),V(W(z0),f,z0)],[V(-W(z0),f+.35,z0-.35),V(0,f+.35,z0-.35),V(W(z0),f+.35,z0-.35)],[V(-W(z0),y,z0-.45),V(0,y,z0-.45),V(W(z0),y,z0-.45)]]),'fabric',c.CARP,tex='carpet',out='eye',dens=.35)
        for q in (-1,1): m=q*c.ex; K.plate(Frame(V(m,f+.005,c.zf-.5),RX(-pi/2)),1.5,1.7,.035,.12,'fabric',S.get('mat',c.SOFT),tex='carpet',bevel=.015,dens=.4)
        px=-c.ex+.05; m=S.get('pedal','metal')
        for dx,w,h,yy in ((.42,.20,.52,.42),(.06,.30,.24,.62))+(((-.36,.26,.24,.62),) if S.get('clutch') else ()): F=Frame(V(px+dx,f+yy,z0+.38),RX(-.7)); K.plate(F,w,h,.035,.04,m,c.MET if m=='metal' else '34373C',tex='rubber',bevel=.010,dens=.5); K.tube([F([0,h/2,0]),F([0,h/2+.5,-.32])],.024,'dark','3A3D41',n=6,round=False,caps=False,dens=.2)
        K.plate(Frame(V(px-.62,f+.42,z0+.30),RX(-.85)),.26,.62,.04,.04,m,c.MET if m=='metal' else '34373C',tex='rubber',bevel=.010,dens=.4)
    # ------------------------------------------------------------------------------------------------ outside mirrors: a clean reflecting face over the body's own
    def mirrors(c):
        import extmirror
        K=c.K; hd=c.S.get('mircap','paint')
        for side,F,w,h,own in extmirror.find(c.car):
            K.page=1; q=-1 if side=='L' else 1; g=.055
            K.sweep([F([0,0,-.30]),F([0,0,-.28]),F([0,0,-.20]),F([0,0,-.08]),F([0,0,.0]),F([0,0,.012]),F([0,0,.0])],rrect(w+2*g,h+2*g,min(w,h)*.42,6),hd,'808890',up=F.R[:,1],scale=[.45,.62,.86,.98,1.,.97,.90],crease=60,caps=False,cast=False,dens=.3); K.plate(F.at(0,0,-.012),w+g,h+g,.012,min(w,h)*.36,'dark','34373C',bevel=0,q=5,cast=False,dens=.3)
            b=V(q*(c.W(F.p[2])+.12),min(F.p[1]-h*.30,c.belt(F.p[2])+.02),F.p[2]-.12); K.sweep([F([-q*w*.30,-h*.32,-.12]),(F([-q*w*.45,-h*.36,-.13])+b)/2,b-V(q*.12,.0,0)],rrect(.16,.10,.045,2),'dark','34373C',up=(0,0,1),caps=False,cast=False,dens=.3)
            c.K.plate(F,w,h,.012,min(w,h)*.30,'mirror','A9BDCF',bevel=0,dens=.35,q=5,cast=False); c.marks['mirror'+side]=(F.at(0,0,.018),w*.96,h*.94)
def wipers(c):
    K,O=c.K,c.O; K.page=1; P=lambda x,z,d:V(x,float(O.ws(x,z))+d,z)
    for x0,x1 in ((-O.ws_hw*.80,-.10),(-.02,O.ws_hw*.72)):
        zz=lambda x:float(O.zlo(x)); sl=lambda x:1/math.hypot(1,(float(O.ws(x,zz(x)+.2))-float(O.ws(x,zz(x))))/.2); a=[P(x,zz(x)+lerp(.10,.22,(x-x0)/(x1-x0))*sl(x),.035) for x in np.linspace(x0,x1,6)]; K.tube(a,.016,'dark','2B2D30',n=5,round=False,caps=False,cast=False,dens=.2); m=a[3]; K.tube([P(x1+.18,zz(x1)-.05,.05),(m+P(x1+.18,zz(x1)-.05,.05))/2+V(0,.03,0),m+V(0,.015,0)],.020,'dark','2B2D30',n=5,round=False,caps=False,cast=False,dens=.2)
def veil(c):
    """the engine draws nothing nearer than up to 0.5 studs: where trim comes closer inside the picture, a plate of its colour stands just behind that distance"""
    K=c.K; T=[];L=[]
    for i,p in enumerate(K.P):
        if p['group']!='C' or 'raw' in p: continue
        v,f=k3.gridtri(p); T.append(v[f]); L+=[i]*len(f)
    S=k3.rt.Scene(np.concatenate(T)); st=.03; xs=np.arange(-1.86,1.86,st); ys=np.arange(.12,1.2,st); X,Y=np.meshgrid(xs,ys); d=np.stack([X.ravel(),Y.ravel(),-np.ones(X.size)],1); i,t,_=S.trace(c.E,d); near=((i>=0)&(t<.60)).reshape(X.shape); lab=np.array([K.P[L[k]]['col'] if K.P[L[k]]['mat']!='gloss' else hexc(c.HEAD) for k in np.maximum(i,0)]); key=np.array(['%02x%02x%02x'%tuple(int(v*255) for v in q) for q in lab]).reshape(X.shape); G={}
    for r in range(near.shape[0]):   # runs of one colour in a row become one strip
        k=0
        while k<near.shape[1]:
            if not near[r,k]: k+=1; continue
            e=k
            while e+1<near.shape[1] and near[r,e+1] and key[r,e+1]==key[r,k]: e+=1
            G.setdefault(key[r,k],[]).append((xs[k]-st*.52,xs[e]+st*.52,ys[r])); k=e+1
    for col,runs in G.items():
        v=[];f=[]
        for x0,x1,y in runs: n=len(v); h=st*.52; v+=[c.E+V(a,b,-1)*.63 for a,b in ((x0,y-h),(x1,y-h),(x1,y+h),(x0,y+h))]; f+=[(n,n+1,n+2),(n,n+2,n+3)]
        v=np.array(v); K.raw(v,np.array(f),np.tile(V(0,0,1),(len(v),1)),'soft',col,dens=.12,page=1,ao=0.); K.P[-1]['cast']=False
def grabbar(c):
    K=c.K; K.page=0; a,b=c.onband(c.Wd*.36,.45,off=.0),c.onband(c.Wd*.74,.45,off=.0); K.tube(cr([a([0,0,-.02]),a([.03,0,.10]),(a([.1,0,.14])+b([-.1,0,.14]))/2,b([-.03,0,.10]),b([0,0,-.02])],11),.042,'leather',c.SOFT,n=9,tex='leather',st=[('u',.5,c.STI,'seam')])
def smalldials(c):   # a row of small gauges in the middle of the dash
    K=c.K; K.page=0
    for i in range(3): F=c.onband(-.30+i*.27,.42 if False else .5,off=.02); F=c.onband(-.20+i*.0,.5) if False else F
def cage(c):
    K=c.K; K.page=1; col='E4E7EA'; r=.046; a=c.A_rows; rl=np.array(c.rail); t=[V(p[0]+.07,p[1]-.07,p[2]+.05) for p in rl[1:]]; foot=V(-c.W(c.zf)+.22,c.floor,c.zf-.15); p=[foot,V(-c.W(c.zf)+.20,c.belt(c.zf)-.25,c.zf+.02)]+t[2::2]
    K.tube(cr(p,22),r,'gloss',col,n=12,mirror=True,dens=.35); zt=float(c.sh.wz1)+.10; i=min(range(len(rl)),key=lambda j:abs(rl[j][2]-zt)); q=V(rl[i][0]+.10,rl[i][1]-.09,zt+.02); K.tube(cr([q,V(0,q[1]+.10,zt-.06),q*[-1,1,1]],9),r,'gloss',col,n=9,dens=.35)
    zb=c.ze+.02; j=min(range(len(rl)),key=lambda j:abs(rl[j][2]-zb)); top=V(rl[j][0]+.16,rl[j][1]-.14,zb); K.tube(cr([V(-c.W(zb)+.2,c.floor,zb),V(-c.W(zb)+.2,c.belt(zb),zb),top,V(0,top[1]+.12,zb),top*[-1,1,1],V(c.W(zb)-.2,c.belt(zb),zb),V(c.W(zb)-.2,c.floor,zb)],26),r,'gloss',col,n=9,dens=.3)
    x=-c.W(c.ez)+.26; K.tube([V(x,c.floor+.35,c.zf+.1),V(x,c.belt(c.ez)-.35,zb)],r*.9,'gloss',col,n=8,mirror=True,dens=.3); K.tube([V(x,c.belt(c.zf)-.42,c.zf+.12),V(x,c.floor+.4,zb)],r*.9,'gloss',col,n=8,mirror=True,dens=.3)
def switches(c):   # switch panel in the middle, red covers, main switch; sequential lever on a bare tunnel
    K=c.K; K.page=0; F=look(V(.10,c.yd-.36,c.zf+.10),V(-.18,.30,1)); K.plate(F.at(0,0,-.05),1.05,.66,.06,.05,'carbon','6A6F77',tex='carbon',bevel=.012)
    for j in range(2):
        for i in range(5):
            G=F.at((i-2)*.175,.18-j*.27,.012); K.plate(G,.10,.14,.012,.02,'dark','2F3237',bevel=.004); col='D8402C' if (i+j)%4==0 else 'C9CDD2'; K.bar(G.at(0,.0,.04,R=RX(-.4 if (i*j)%2 else .4)),.045,.10,.045,'gloss' if col[0]=='D' else 'metal',col,axis='y',caps=True); K.plate(G.at(0,-.105,0),.10,.028,.004,.006,'dark','D9DCE0',bevel=0,tex='slot')
    for i,col in enumerate(('D8402C','2FA45A','E8C21E')): K.lathe(F.at(-.35+i*.35,-.255,.012),[(.045,0),(.045,.018),(.034,.02),(.034,.034),(0,.036)],'gloss',col,n=14)
    z=c.hub[2]+.22; y=c.floor; K.box(Frame(V(0,y+.35,c.ez-.3)),.66,.8,3.6,.12,'gloss','A9AEB5',q=1,skip='bk',dens=.35); b=V(-.02,y+.7,z); k=V(-.10,c.ey-1.10,z+.02); K.tube([b,k],.034,'metal','C8CBD0',n=11); K.lathe(Frame(k+V(0,.08,0),RX(-pi/2)),[(0,.10),(.05,.09),(.064,.03),(.056,-.08),(.03,-.10)],'gloss','D8402C',n=16)
def harness(c):
    K=c.K; K.page=1; w=.12
    for q in (-1,1):
        for s in (-1,1): x=q*c.ex+s*.20; y=c.ey-2.05; z=c.ez+.28; K.add(np.array([[V(x-w/2,y+a,z+b),V(x+w/2,y+a,z+b)] for a,b in ((1.25,.36),(.8,.16),(.3,.02),(.08,-.12))]),'fabric',c.S.get('belt','C8322A'),tex='web',out=V(x,y+1,z-5),dens=.5)
Cabin.wipers=wipers; Cabin.veil=veil
Cabin.grabbar,Cabin.smalldials,Cabin.cage,Cabin.switches,Cabin.harness=grabbar,smalldials,cage,switches,harness
def dump(c,size=1024,rays=90,quick=False):
    t=time.time(); K=c.K; print(c.log) if 'log' in sys.argv else 0; print(c.car,'tris',K.tris(),'patches',len(K.P)); K.bake(size,rays=36 if quick else rays,quick=quick); m=K.meshes(size); os.makedirs(OUT,exist_ok=True); meta=c.meta
    r=lambda a:[round(float(t),4) for t in a]
    for n,(F,w,h) in c.marks.items(): meta.setdefault('faces',{})[n]=dict(p=r(F.p),x=r(F.R[:,0]),y=r(F.R[:,1]),z=r(F.R[:,2]),w=round(float(w),3),h=round(float(h),3))
    O=c.O; S=c.S; x=O.ws_hw*.98; a=V(0,float(O.ws(0,O.z0)),O.z0); b=V(0,float(O.ws(0,O.z1)),O.z1)
    if c.car=='rod': a,b=V(0,3.97,-1.335),V(0,4.80,-1.125)
    up=k3.unit(b-a); F=Frame((a+b)/2+np.cross(V(1,0,0),up)*.10,np.stack([V(1,0,0),up,np.cross(V(1,0,0),up)],1)); meta['ws']=dict(p=r(F.p),x=r(F.R[:,0]),y=r(F.R[:,1]),z=r(F.R[:,2]),w=round(2*x*.94,3),h=round(float(np.linalg.norm(b-a)),3))
    import pane; m=m+pane.meshes(c.car,meta['ws']); k3.write(OUT+'cab_%s.glb'%c.car,m,K.pages); meta['tris']=int(sum(len(x[2]) for x in m)) # R82: the windscreen comes with the cabin
    meta['dial']=S.get('dial','sport'); meta['tubes']=[list(t) for t in S.get('tubes',[])]; meta['amb']=int(S['ambient'],16) if S.get('ambient') else None; meta['screen']=S.get('screen','panel')
    json.dump(meta,open(OUT+'cab_%s.json'%c.car,'w'),indent=0); print('   meshes',len(m),'max',max(len(x[2]) for x in m),'tris',meta['tris'],'MB %.2f'%(os.path.getsize(OUT+'cab_%s.glb'%c.car)/1e6),'%.0f s'%(time.time()-t)); return m
if __name__=='__main__':
    cars=list(STYLE) if sys.argv[1]=='all' else sys.argv[1].split(',')
    for car in cars: dump(Cabin(car).build(),quick='quick' in sys.argv)
