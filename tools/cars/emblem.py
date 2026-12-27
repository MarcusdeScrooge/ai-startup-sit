"""Original emblems of the game's own makes as thin relief: strokes and plates in a unit square (x right, y up, seen from outside),
laid on the body along its local normal. place() is called by build4; python3 emblem.py out.png draws them all flat."""
import numpy as np
S=lambda *p:np.array(p,float)
def arc(cx,cy,rx,ry,a0,a1,n=14): a=np.radians(np.linspace(a0,a1,n)); return np.stack([cx+rx*np.cos(a),cy+ry*np.sin(a)],1)
def rrect(w,h,r,n=5): return np.concatenate([arc(sx*(w-r),sy*(h-r),r,r,a,a+90,n) for sx,sy,a in ((1,1,0),(-1,1,90),(-1,-1,180),(1,-1,270))])
def D(x,w,h): return np.concatenate([S((x,h),(x+w*.35,h)),arc(x+w*.35,0,w*.65,h,90,-90,11),S((x,-h),(x,h*.88))])
SH=np.concatenate([S((-.78,.86),(0,.98),(.78,.86)),arc(-.02,.1,.80,1.06,0,-88,9)[:,:]*[1,1],S((0,-.98)),arc(.02,.1,-.80,1.06,-88,0,9)])          # shield
CHR,GOLD='cfd4d9','c9a45a'
# mark: list of (kind, points, width, layer colour, height)      kind: 's' open stroke, 'c' closed stroke, 'f' filled (star shaped round its middle)
def marks():
    M={}
    # DORRIS-DOYCE: two interlocked D in a slim upright frame
    M['dd']=dict(asp=.62,L=[('f',rrect(.62,1.,.06),0,'14161a',.0),('c',rrect(.58,.96,.06),.07,CHR,1),('s',D(-.36,.52,.60),.105,CHR,.8),('s',D(-.12,.52,.60)+[0,-.0],.105,CHR,1.05)],cap=[('s',D(-.55,.72,.62),.16,CHR,1),('s',D(-.15,.72,.62),.16,CHR,1.1)])
    # BAVARO: shield with a ridge line
    M['bavaro']=dict(asp=.8,L=[('f',SH*.98,0,'1b2f55',0),('c',SH*.95,.08,CHR,1),('s',S((-.60,-.12),(-.22,.42),(-.02,.12),(.22,.52),(.62,-.12)),.10,CHR,1),('s',S((-.42,-.36),(.42,-.36)),.08,CHR,.9)],cap=[('s',S((-.72,-.3),(-.26,.45),(0,.05),(.28,.55),(.74,-.3)),.17,CHR,1)])
    # MERZEN: four-point compass mark in a ring
    st=np.concatenate([S((np.cos(a)*.80,np.sin(a)*.80),(np.cos(a+np.pi/4)*.20,np.sin(a+np.pi/4)*.20)) for a in np.arange(4)*np.pi/2+np.pi/2])
    M['merzen']=dict(asp=1.,L=[('f',arc(0,0,.98,.98,0,345,24),0,'101215',0),('c',arc(0,0,.92,.92,0,345,24),.09,CHR,1),('f',st*[.78,1.],0,CHR,1)],cap=[('f',st*[.95,1.1],0,CHR,1)])
    # TOYAMA: a mountain with a lower ridge in front of it, in a wide oval
    M['toyama']=dict(asp=1.4,L=[('f',arc(0,0,1.37,.96,0,345,26),0,'15171b',0),('c',arc(0,0,1.30,.90,0,345,26),.09,CHR,1),('s',S((-.80,-.42),(0,.56),(.80,-.42)),.13,CHR,1),('s',S((-.30,-.42),(0,-.06),(.30,-.42)),.11,CHR,.9)],cap=[('s',S((-.7,-.45),(0,.62),(.7,-.45)),.2,CHR,1)])
    # PORSTNER: crest with a P
    P_=np.concatenate([S((-.20,-.58),(-.20,.52)),arc(.06,.24,.28,.28,90,-90,9),S((-.20,-.04))])
    M['porstner']=dict(asp=.8,L=[('f',SH*.98,0,'16181c',0),('c',SH*.95,.08,GOLD,1),('s',P_,.13,GOLD,1),('s',S((.10,-.44),(.42,-.44)),.07,GOLD,.9)],cap=[('s',P_*1.2,.2,GOLD,1)])
    # DODSON: two slanted chevrons
    ch=lambda x:S((x-.36,.62),(x+.14,0),(x-.36,-.62)); M['dodson']=dict(asp=1.25,L=[('s',(ch(-.18)+[0,0])*[1.15,1]+np.c_[ch(0)[:,1]*.22,np.zeros(3)],.24,'b01a22',.9),('s',ch(.42)*[1.15,1]+np.c_[ch(0)[:,1]*.22,np.zeros(3)],.24,CHR,1)],cap=None)
    # HONZA: an owl (civetta): two round eyes and a beak in a soft frame
    M['honza']=dict(asp=1.1,L=[('f',rrect(1.06,.9,.42),0,'17191d',0),('c',rrect(1.02,.86,.40),.09,CHR,1),('c',arc(-.40,.12,.27,.27,0,340,14),.10,CHR,1),('c',arc(.40,.12,.27,.27,0,340,14),.10,CHR,1),('f',S((0,.02),(-.14,-.20),(0,-.56),(.14,-.20)),0,CHR,1)],cap=[('c',arc(-.42,.16,.32,.32,0,330,11),.15,CHR,1),('c',arc(.42,.16,.32,.32,0,330,11),.15,CHR,1),('f',S((0,-.02),(-.16,-.28),(0,-.7),(.16,-.28)),0,CHR,1)])
    # LAMBERTI: L in a hexagon
    hx=arc(0,0,.95,.95,90,390,6); l_=S((-.20,.50),(-.20,-.36),(.36,-.36),(.36,-.12))
    M['lamberti']=dict(asp=.9,L=[('f',hx,0,'121316',0),('c',hx*.94,.085,GOLD,1),('s',l_,.15,GOLD,1),('s',S((.06,.50),(.36,.50)),.10,GOLD,.9)],cap=[('s',l_*1.25,.22,GOLD,1)])
    # GRANGE ROVEN: G R in a pointed lozenge
    lz=np.concatenate([arc(0,-.62,1.62,1.32,52,128,11),arc(0,.62,1.62,1.32,232,308,11)]); G_=np.concatenate([arc(-.36,0,.24,.34,45,300,10),S((-.16,-.04),(-.32,-.04))]); R_=np.concatenate([S((.14,-.36),(.14,.34),(.34,.34)),arc(.34,.17,.15,.17,90,-90,6),S((.18,0),(.48,-.36))])
    M['roven']=dict(asp=1.45,L=[('f',lz,0,'16241d',0),('c',lz*.95,.07,CHR,1),('s',G_,.095,CHR,1),('s',R_,.095,CHR,1)],cap=[('s',G_*1.5+[.05,0],.16,CHR,1),('s',R_*1.5+[-.02,0],.16,CHR,1)])
    # the authors' own fictional makes
    M['kaveria']=dict(asp=1.,L=[('f',arc(0,0,.95,.95,45,315,4)*[.86,1.05],0,'101216',0),('c',arc(0,0,.90,.90,45,315,4)*[.86,1.05],.07,CHR,1),('s',S((-.30,-.46),(-.30,.46)),.13,CHR,1),('s',S((.36,.46),(-.10,0),(.36,-.46)),.13,CHR,1)],cap=[('s',S((-.42,-.6),(-.42,.6)),.2,CHR,1),('s',S((.5,.6),(-.12,0),(.5,-.6)),.2,CHR,1)])
    M['aervelto']=dict(asp=1.1,L=[('s',S((-.82,-.62),(0,.74),(.82,-.62)),.17,CHR,1),('s',S((-.36,-.62),(0,.02),(.36,-.62)),.15,'2fb8ec',.9)],cap=None)
    fe=lambda k:np.stack([np.linspace(0,.95-.18*k,7),-.55+.42*k+(.55-.05*k)*np.linspace(0,1,7)**1.8],1); f3=[fe(k) for k in range(3)]
    M['serafina']=dict(asp=1.3,L=[('s',q*[sx,1],.13,CHR,1-.05*i) for sx in (1,-1) for i,q in enumerate(f3)],cap=None)
    M['miravo']=dict(asp=1.,L=[('f',S((0,.98),(-.98,0),(0,-.98),(.98,0)),0,'15171b',0),('c',S((0,.92),(-.92,0),(0,-.92),(.92,0)),.09,CHR,1),('s',S((-.42,-.26),(-.24,.30),(0,-.14),(.24,.30),(.42,-.26)),.12,CHR,1)],cap=[('s',S((-.7,-.45),(-.4,.5),(0,-.25),(.4,.5),(.7,-.45)),.19,CHR,1)])
    M['ironvale']=dict(asp=1.25,L=[('f',rrect(1.15,.8,.14),0,'2a1216',0),('c',rrect(1.10,.75,.14),.09,CHR,1),('s',S((-.55,-.40),(-.55,.40)),.15,CHR,1),('s',S((-.22,.40),(.18,-.40),(.58,.40)),.15,CHR,1)],cap=[('s',S((-.62,-.55),(-.62,.55)),.2,CHR,1),('s',S((-.25,.55),(.2,-.55),(.65,.55)),.2,CHR,1)])
    M['arivelle']=dict(asp=1.,L=[('c',arc(0,0,.92,.92,0,345,24),.09,GOLD,1),('s',S((-.50,-.52),(0,.62),(.50,-.52)),.13,GOLD,1),('s',S((-.62,-.08),(.62,-.08)),.07,GOLD,.9)],cap=[('s',S((-.6,-.6),(0,.7),(.6,-.6)),.2,GOLD,1)])
    # NORDVALL: a pine on a square plate. VOLKEN: a V over a wave in a soft square
    M['nordvall']=dict(asp=1.,L=[('f',rrect(.95,.95,.16),0,'14202e',0),('c',rrect(.90,.90,.16),.09,CHR,1),('s',S((-.42,-.10),(0,.52),(.42,-.10)),.13,CHR,1),('s',S((-.54,-.46),(0,.10),(.54,-.46)),.13,CHR,.9)],cap=[('s',S((-.7,-.5),(0,.6),(.7,-.5)),.2,CHR,1)])
    M['volken']=dict(asp=1.1,L=[('f',rrect(1.05,.9,.30),0,'15181d',0),('c',rrect(1.0,.85,.28),.09,CHR,1),('s',S((-.52,.44),(0,-.36),(.52,.44)),.16,CHR,1),('s',S((-.62,-.48),(-.2,-.62),(.2,-.48),(.62,-.62)),.09,CHR,.9)],cap=[('s',S((-.6,.5),(0,-.5),(.6,.5)),.22,CHR,1)])
    return M
def stroke(p,w,closed):
    """mitred ribbon: left and right edge"""
    p=np.array(p,float); k=np.r_[True,np.linalg.norm(np.diff(p,axis=0),axis=1)>1e-3]; k[-1]&=not(closed and np.linalg.norm(p[0]-p[-1])<1e-3); p=p[k]; n=len(p)
    if closed: d=np.roll(p,-1,0)-p; e0=np.roll(d,1,0)
    else: d=np.r_[p[1:]-p[:-1],[p[-1]-p[-2]]]; e0=np.r_[[p[1]-p[0]],p[1:]-p[:-1]]
    a=d/(np.linalg.norm(d,axis=1,keepdims=True)+1e-9); b=e0/(np.linalg.norm(e0,axis=1,keepdims=True)+1e-9); na=np.c_[-a[:,1],a[:,0]]; nb=np.c_[-b[:,1],b[:,0]]; m=na+nb; k=np.maximum((m*na).sum(1),.45); m=m/k[:,None]
    return p+m*w/2,p-m*w/2
def solid(mark,cap=False):
    """[(colour, (n,3,3) triangles with z = relief height 0..1, side walls down to z=-1)]"""
    out={}
    for kind,p,w,col,h in (mark['cap'] or mark['L'] if cap else mark['L']):
        q=lambda a,b,c,d,o:o.extend([(a,b,c),(a,c,d)]); o=[]; up=lambda v,z:(v[0],v[1],z); z=.28 if h==0 else h
        if kind=='f':
            c=p.mean(0); n=len(p); s=np.sign(sum(np.cross(np.r_[p[i]-c,0],np.r_[p[(i+1)%n]-c,0])[2] for i in range(n)))
            pp=p if s>0 else p[::-1]
            for i in range(n): a,b=pp[i],pp[(i+1)%n]; o.append((up(c,z),up(a,z),up(b,z))); q(up(a,-1),up(b,-1),up(b,z),up(a,z),o)
        else:
            L,R=stroke(p,w,kind=='c'); n=len(L); m=n if kind=='c' else n-1
            for i in range(m):
                j=(i+1)%n; q(up(R[i],z),up(R[j],z),up(L[j],z),up(L[i],z),o); q(up(R[i],-1),up(R[j],-1),up(R[j],z),up(R[i],z),o); q(up(L[j],-1),up(L[i],-1),up(L[i],z),up(L[j],z),o)
            if kind=='s': q(up(L[0],-1),up(R[0],-1),up(R[0],z),up(L[0],z),o); q(up(R[-1],-1),up(L[-1],-1),up(L[-1],z),up(R[-1],z),o)
        out.setdefault(col,[]).append(np.array(o,float))
    return [(c,np.concatenate(v)) for c,v in out.items()]
def cast(T,o,d):
    """nearest hit of a ray"""
    a=T[:,0]; e1=T[:,1]-a; e2=T[:,2]-a; h=np.cross(np.broadcast_to(d,e2.shape),e2); k=(e1*h).sum(1); ok=np.abs(k)>1e-12; f=np.where(ok,1/np.where(ok,k,1),0); s=o-a; u=f*(s*h).sum(1); q=np.cross(s,e1); v=f*(q@d); t=f*(e2*q).sum(1); m=ok&(u>=-1e-6)&(v>=-1e-6)&(u+v<=1+1e-6)&(t>1e-4)
    if not m.any(): return None
    i=np.where(m)[0][t[m].argmin()]; n=np.cross(e1[i],e2[i]); return t[i],n/np.linalg.norm(n)
def lay(T,at,d,size,mark,relief=.035,right=None,cap=False,tilt=None,ring=1.):
    """emblem on the surface: at = a point outside, d = direction towards the car"""
    d=np.array(d,float)/np.linalg.norm(d); near=T[(np.abs(T.mean(1)-np.array(at))*(np.abs(d)<.6)).max(1)<3]; h=cast(near,np.array(at,float),d); assert h,'no surface'
    p0=np.array(at)+d*h[0];  right=np.cross(d,[0,1,0]) if right is None else np.array(right,float); right/=np.linalg.norm(right); v0=np.cross(right,d); v0=v0 if v0[1]>0 or abs(d[1])>.9 else -v0; asp=mark['asp'] if not cap else 1; hs=size/2; g=[]
    for it in range(2):       # first look along d, then along the found normal
        g=[];nz=-d if it==0 else n
        for a in np.linspace(-ring,ring,9):
            for b in np.linspace(-ring,ring,9):
                if ring>1 and max(abs(a),abs(b))<1.02: continue
                o=p0+right*a*hs*asp+v0*b*hs+nz*1.; c=cast(near,o,-nz)
                if c and abs(c[0]-1)<hs*1.2: q=o-nz*c[0]; g.append(q)
        g=np.array(g); c=np.median(g,0); n=np.linalg.svd(g-g.mean(0))[2][2]; n=n if n@(-d)>0 else -n
        if tilt is not None: n=np.array(tilt,float)/np.linalg.norm(tilt)
        right=right-n*(right@n); right/=np.linalg.norm(right); v0=np.cross(n,right); v0=v0 if v0[1]>=-1e-6 else -v0
    r=(g-p0); A,B,Z=r@right,r@v0,r@n; M=np.c_[np.ones(len(A)),A,B,A*A,B*B,A*B]; k=np.linalg.lstsq(M,Z,rcond=None)[0]; res=Z-M@k; lift=min(np.percentile(res,96),.06)+.004
    out=[]
    for col,t in solid(mark,cap):
        a,b,z=t[...,0]*hs,t[...,1]*hs,t[...,2]; s=k[0]+k[1]*a+k[2]*b+k[3]*a*a+k[4]*b*b+k[5]*a*b; hgt=np.where(z<0,-.05,lift+z*relief)
        q=p0+right*a[...,None]+v0*b[...,None]+n*(s+hgt)[...,None]
        if np.cross(right,v0)@n<0: q=q[:,::-1]
        out.append((col,q))
    return out
def place(E,T,info,cor,lod=False):
    M=marks()[E['mark']]; res={}; f,r=info['front'],info['rear']
    def add(L,pre):
        for col,t in L: res.setdefault((pre,col),[]).append(t)
    for w in ('front','rear'):
        if w not in E: continue
        x,y,size,*o=E[w]; o=o[0] if o else {}; q=-1 if w=='front' else 1; T_=T
        if 'plane' in o:       # a given plane (in the ring of a grille)
            z=o['plane']; hs=size/2; rt=np.array([-1.,0,0]) if q<0 else np.array([1.,0,0]); L=[]
            for col,t in solid(dict(M,L=([('f',arc(0,0,1.08,1.08,0,345,24),0,'121418',0),('c',arc(0,0,1.0,1.0,0,345,24),.09,CHR,1)]+[(k_,p_*.72,w_*.85,c_,h_) for k_,p_,w_,c_,h_ in M['L']]) if o.get('base') else M['L'])):
                p=np.array([x,y,z-0.])+rt*(t[...,0]*hs)[...,None]+np.array([0,1.,0])*(t[...,1]*hs)[...,None]+np.array([0,0,q])*np.where(t[...,2]<0,-.03,t[...,2]*.035)[...,None]; p[...,2]-=q*o.get('lean',0)*(p[...,1]-y); L.append((col,p if np.cross(rt,[0,1,0])[2]*q>0 else p[:,::-1]))
        elif 'z' in o: L=lay(T_,(x,info['height']+3,o['z']),(0,-1,0),size,M,right=(q,0,0) if w=='rear' else (-1,0,0),**{k:v for k,v in o.items() if k in('relief',)})
        else: L=lay(T_,(x,y,(f-2) if q<0 else (r+2)),(0,0,-q),size,M,right=(-1,0,0) if q<0 else (1,0,0),**{k:v for k,v in o.items() if k in('relief','tilt','ring')})
        if o.get('nobase'): L=[l for l in L if l[0] in (CHR,GOLD)]
        add(L,w[0])
    c=E.get('caps')
    if c and not lod:
        for k,a in cor.items():
            q=np.sign(a['c'][0]); W=E['W'][k]; rr=np.hypot(W[...,1]-a['c'][1],W[...,2]-a['c'][2]).min(1); X_=(W[...,0]*q)[rr<c*.55].max(); ct=a['c'].copy(); ct[0]=q*X_; right=np.array([0,0,1.])*q*1.; up=np.array([0,1.,0])
            right=np.array([0,0,-1.]) if q>0 else np.array([0,0,1.]); ang=np.linspace(0,2*np.pi,21)[:-1]; ring=lambda R,x:np.c_[np.full(20,x),ct[1]+R*np.sin(ang),ct[2]+R*np.cos(ang)]; tr=[]
            A,B=ring(c*.5,ct[0]+q*.012),ring(c*.5+.012,ct[0]-q*.05)
            for i in range(20): j=(i+1)%20; tr+=[(ct+[q*.012,0,0],A[i],A[j]),(A[i],B[i],B[j]),(A[i],B[j],A[j])]
            tr=np.array(tr); n=np.cross(tr[:,1]-tr[:,0],tr[:,2]-tr[:,0]); fl=n[:,0]*q<0; side=np.arange(len(tr))%3>0; nn=((tr.mean(1)-ct)*n).sum(1); fl=np.where(side,nn<0,fl); tr[fl]=tr[fl][:,::-1]; add([(E.get('cap_base','111317'),tr)],'W'+k)
            for col,t in solid(M,True):
                h=c*.36/max(1.,M['asp'] if M['cap'] is None else 1); p=ct+right*(t[...,0]*h)[...,None]+up*(t[...,1]*h)[...,None]+np.array([q,0,0])*np.where(t[...,2]<0,.0,.012+.012*t[...,2])[...,None]; n=np.cross(p[:,1]-p[:,0],p[:,2]-p[:,0]); top=t[...,2].min(1)>0
                if (n[top][:,0]*q).sum()<0: p=p[:,::-1]
                add([(col,p[top])],'W'+k)     # flat, the relief is a few millimetres
    out=[]
    for i,((pre,col),L) in enumerate(res.items()):
        t=np.concatenate(L); v=t.reshape(-1,3); f_=np.arange(len(v)).reshape(-1,3); cat='C' if col in (CHR,GOLD) else 'X'
        out.append((('%s%s_%s'%(pre,cat,col)) if pre[0]=='W' else '%s97%d%s_%s'%(cat,i,'fr'.index(pre),col),v,f_))
    return out
if __name__=='__main__':
    import sys,cv2; M=marks(); im=np.full((520,1540,3),(150,120,80),np.uint8)
    for i,(k,m) in enumerate(M.items()):
        cx,cy=110+(i%7)*220,130+(i//7)*260
        for col,t in solid(m):
            for tr in t[t[...,2].min(1)>0]: cv2.fillPoly(im,[np.int32((tr[:,:2]*[88,-88]+[cx,cy])*8)],[int(col[j:j+2],16) for j in (4,2,0)],cv2.LINE_AA,3)
        cv2.putText(im,k,(cx-50,cy+118),0,.55,(255,255,255),1,cv2.LINE_AA)
    cv2.imwrite(sys.argv[1],im)
