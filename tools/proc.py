"""Solid insides for game cars: engine bay (radiator, engine with valve covers and intake, battery, air box,
coolant tank, strut towers, firewall, inner wings), floor pan with tunnel, fuel tank, exhaust with mufflers and
chrome tips, suspension arms, boot tub. Everything is plain boxes/cylinders in car space (studs, nose -Z), merged
into nodes named like the pipeline's (cat + cell + _hex), so skin2 skins them onto the lattice and they crumple
with the body. Returns (nodes dict, exhaust tip list)."""
import numpy as np
def _box(c,s,rot=None):
    c=np.asarray(c,float); h=np.asarray(s,float)/2
    v=np.array([[x,y,z] for x in (-1,1) for y in (-1,1) for z in (-1,1)],float)*h
    if rot is not None: v=v@np.asarray(rot).T
    v+=c
    f=np.array([[0,1,3],[0,3,2],[4,6,7],[4,7,5],[0,4,5],[0,5,1],[2,3,7],[2,7,6],[0,2,6],[0,6,4],[1,5,7],[1,7,3]])
    # make every face wind outward
    cen=v.mean(0); out=[]
    for t in f:
        n=np.cross(v[t[1]]-v[t[0]],v[t[2]]-v[t[0]])
        out.append(t if n@(v[t].mean(0)-cen)>0 else t[::-1])
    return v,np.array(out)
def _cyl(a,b,r,seg=10,cap=True):
    a=np.asarray(a,float); b=np.asarray(b,float); d=b-a; L=np.linalg.norm(d); u=d/L
    t=np.array([1,0,0.]) if abs(u[0])<.9 else np.array([0,1,0.])
    x=np.cross(u,t); x/=np.linalg.norm(x); y=np.cross(u,x)
    ang=np.linspace(0,2*np.pi,seg,endpoint=False)
    ring=np.cos(ang)[:,None]*x+np.sin(ang)[:,None]*y
    v=np.concatenate([a+r*ring,b+r*ring,[a,b]])
    f=[]
    for i in range(seg):
        j=(i+1)%seg
        f+= [[i,seg+i,seg+j],[i,seg+j,j]]
        if cap: f+=[[2*seg,i,j],[2*seg+1,seg+j,seg+i]]
    f=np.array(f)
    cen=(a+b)/2; out=[]
    for tt in f:
        n=np.cross(v[tt[1]]-v[tt[0]],v[tt[2]]-v[tt[0]])
        out.append(tt if n@(v[tt].mean(0)-cen)>=0 else tt[::-1])
    return v,np.array(out)
def _roty(a):
    c,s=np.cos(a),np.sin(a); return np.array([[c,0,s],[0,1,0],[-s,0,c]])
def _rotz(a):
    c,s=np.cos(a),np.sin(a); return np.array([[c,-s,0],[s,c,0],[0,0,1]])
def build(info,merged,engine='front',exhaust=True):
    L,W,H=info['length'],info['width']/2,info['height']
    front,rear,axle,rad,track=info['front'],info['rear'],info['axle'],info['rad'],info['track']
    # R49: half width of the BODY, not of the car with its mirrors (the firewall used to stick out of the doors)
    side=np.concatenate([m[0][np.unique(m[1])] for k,m in merged.items() if k[:1] in ('P','X') and len(m[1])])
    pz=side[:,2]; front=max(front,float(np.percentile(pz,.3))-.15); rear=min(rear,float(np.percentile(pz,99.7))+.15)
    side=side[(side[:,1]>H*.18)&(side[:,1]<H*.48)&(np.abs(side[:,2])<info['axle']*.8)]
    if len(side)>20: W=min(W,float(np.percentile(np.abs(side[:,0]),96)))
    # hood height between the front wheels, from the body's own paint
    pv=np.concatenate([m[0] for k,m in merged.items() if k[:1] in 'PK' and len(m[0])] or [m[0] for k,m in merged.items() if k[:1]=='X' and len(m[0])])
    def top_at(z0,z1,xw):
        s=pv[(pv[:,2]>z0)&(pv[:,2]<z1)&(np.abs(pv[:,0])<xw)]
        return float(np.percentile(s[:,1],92)) if len(s)>20 else H*.55
    parts={}  # (cat,hex) -> list of (v,f)
    def add(cat,hexc,vf):
        parts.setdefault((cat,hexc),[]).append(vf)
    xin=max(1.0,min(track-rad*.72,W*.62))
    def bay(z0,z1):
        top=min(top_at(z0,z1,xin),H*.72)-.28
        ylo=rad*.62+info.get('lift',0)
        span=z1-z0
        # firewall and inner wings carry the (darkened) body colour
        add('N','808080',_box([0,(ylo+top)/2,z1],[W*1.7,top-ylo,.12]))
        for q in (-1,1):
            add('N','808080',_box([q*(xin+.25),(rad*1.05+top)/2,(z0+z1)/2],[.1,top-rad*1.05,span*.95]))
            # strut tower
            add('N','808080',_cyl([q*(xin-.15),rad*1.1,-axle if engine=='front' else axle],[q*(xin-.15),top-.05,-axle if engine=='front' else axle],.42,10))
            add('E','2d3036',_cyl([q*(xin-.15),top-.34,-axle if engine=='front' else axle],[q*(xin-.15),top-.2,-axle if engine=='front' else axle],.5,10))
        add('U','16181b',_box([0,ylo-.1,(z0+z1)/2],[xin*2+.4,.1,span*.98]))
        return top,ylo,span
    tips=[]
    if engine=='front':
        z0=front+.95; z1=min(-axle+rad*1.55,0.)
        top,ylo,span=bay(z0,z1)
        # radiator with core and fan shroud; the nose slopes down, so it stays under the lowest point of the hood above it
        s=pv[(pv[:,2]>z0-.1)&(pv[:,2]<z0+.75)&(np.abs(pv[:,0])<xin*.95)]
        rt=top
        if len(s)>20:
            bins=np.clip(((s[:,0]+xin)/(2*xin)*8).astype(int),0,7)
            tops=[s[bins==i,1].max() for i in range(8) if (bins==i).sum()>2]
            if tops: rt=min(top,min(tops)-.3)
        rt=max(rt,ylo+.8)
        add('E','14161a',_box([0,(ylo+rt)/2,z0+.15],[xin*1.8,(rt-ylo),.3]))
        add('E','6b6f75',_box([0,(ylo+rt)/2,z0+.32],[xin*1.6,(rt-ylo)*.82,.06]))
        add('K','101215',_cyl([0,(ylo+rt)/2,z0+.36],[0,(ylo+rt)/2,z0+.62],min(xin*.55,(rt-ylo)*.45),14))
        # engine: block, two valve covers, intake plenum, belts side
        ez=(z0+z1)/2+span*.08; eh=(top-ylo)*.58
        add('E','2b2e33',_box([0,ylo+eh/2+.1,ez],[xin*1.05,eh,span*.5]))
        for q in (-1,1):
            add('E','8c1d1d',_box([q*xin*.32,ylo+eh+.22,ez],[xin*.34,.3,span*.46],_rotz(q*.38)))
        add('E','b9bdc3',_box([0,ylo+eh+.42,ez],[xin*.34,.36,span*.38]))
        add('E','b9bdc3',_cyl([0,ylo+eh+.42,ez-span*.19],[0,ylo+eh+.42,z0+.75],.22,10))
        add('E','3a3d42',_box([0,ylo+eh*.55,ez-span*.27],[xin*.8,eh*.6,.18]))
        # battery, air box, coolant tank
        add('K','121315',_box([-xin*.68,top-.55,z1-.75],[.75,.6,1.0]))
        add('E','c8302c',_cyl([-xin*.68-.18,top-.25,z1-.95],[-xin*.68-.18,top-.12,z1-.95],.08,6))
        add('K','1b1d21',_box([xin*.66,top-.45,z0+.85],[.8,.55,1.2]))
        add('X','d9d6c8',_box([xin*.7,top-.45,z1-.6],[.45,.45,.55]))
        # boot tub
        add('I','24262a',_box([0,rad*1.25,(axle+rad*.7+rear-1.1)/2],[xin*1.9,.1,max(.4,rear-1.1-(axle+rad*.7))]))
        tunnel_z=(z1,axle-rad*.6)
    else:
        # rear engine (flat six) under the rear lid, front boot
        z0=axle-rad*.2; z1=rear-.95
        top,ylo,span=min(top_at(z0,z1,xin),H*.7)-.3,rad*.62+info.get('lift',0),z1-z0
        add('N','808080',_box([0,(ylo+top)/2,z0],[W*1.7,top-ylo,.12]))
        add('U','16181b',_box([0,ylo-.1,(z0+z1)/2],[xin*2+.4,.1,span*.98]))
        add('E','2b2e33',_box([0,ylo+(top-ylo)*.3,(z0+z1)/2],[xin*1.5,(top-ylo)*.55,span*.6]))
        for q in (-1,1):
            add('E','3a3d42',_box([q*xin*.62,ylo+(top-ylo)*.45,(z0+z1)/2],[xin*.4,(top-ylo)*.4,span*.5]))
        add('E','14161a',_cyl([0,top-.35,(z0+z1)/2-span*.15],[0,top-.35,(z0+z1)/2+span*.15],min(.9,(top-ylo)*.3),14))
        fz0=front+.95; fz1=-axle+rad*1.4
        add('I','24262a',_box([0,rad*1.0,(fz0+fz1)/2],[xin*1.8,.1,max(.4,fz1-fz0)]))
        add('N','808080',_box([0,(rad*1.0+H*.5)/2,fz1],[W*1.6,H*.5-rad,.12]))
        tunnel_z=(-axle+rad,axle-rad*.4)
    # floor pan, tunnel, sills, fuel tank
    fy=rad*.55+info.get('lift',0) # R101: a lifted car carries its floor higher
    zf0,zf1=-axle+rad*1.15,axle-rad*1.15
    add('U','1c1e22',_box([0,fy,(zf0+zf1)/2],[W*1.7,.12,zf1-zf0]))
    add('U','1c1e22',_box([0,fy+.35,(tunnel_z[0]+tunnel_z[1])/2],[.9,.7,abs(tunnel_z[1]-tunnel_z[0])]))
    add('U','202226',_box([0,fy+.15,axle-rad*1.6],[W*1.1,.6,1.3]))
    # suspension: lower arms and a beam per axle
    for z in (-axle,axle):
        for q in (-1,1):
            add('E','3b3e44',_box([q*(track*.55),rad*.72,z],[track*.9,.12,.35]))
        add('E','2f3237',_box([0,rad*.8,z+(.0 if z<0 else .2)],[track*1.1,.22,.3]))
    # exhaust: tucked up behind the bumper; only the last few centimetres of the tips look out under its lower edge
    bm=np.concatenate([m[0][np.unique(m[1])] for k,m in merged.items() if k[:1] in 'PKX' and len(m[1])])
    bm=bm[(bm[:,2]>rear-.9)&(np.abs(bm[:,0])<W*.75)&(bm[:,1]<H*.4)]
    edge=float(np.percentile(bm[:,1],3)) if len(bm)>10 else rad*.6
    ex_y=max(rad*.45,edge+.1)
    for q in ((-1,1) if exhaust else ()):
        x=q*min(W*.55,max(.7,track*.42)); tip_z=rear-.3
        if exhaust!='hidden':
            add('E','3b3e44',_cyl([x,ex_y+.05,axle+rad*1.05],[x,ex_y,tip_z-.5],.13,8))
            add('C','dcdfe4',_cyl([x,ex_y,tip_z-.6],[x,ex_y,tip_z],.2,16,cap=False))
            add('K','0a0a0a',_cyl([x,ex_y,tip_z-.5],[x,ex_y,tip_z-.45],.17,12))
        tips.append([round(float(x),3),round(float(ex_y),3),round(float(tip_z),3)])
    # nothing procedural may poke through the skin: vertices are pulled under the body's top surface seen from above
    import subprocess
    BT=np.concatenate([m[0][m[1]] for k,m in merged.items() if k!='REF' and not k.startswith('W') and len(m[1])])
    lo=BT.reshape(-1,3).min(0); hi=BT.reshape(-1,3).max(0); res=.08
    W_=int((hi[0]-lo[0])/res)+2; H_=int((hi[2]-lo[2])/res)+2
    rec=np.zeros(len(BT),dtype=[('v','<f4',(9,)),('id','<i4')])
    rec['v']=np.stack([(BT[...,0]-lo[0])/res,(BT[...,2]-lo[2])/res,-BT[...,1]],-1).reshape(-1,9)
    out=subprocess.run(['/home/claude/tools/idr',str(W_),str(H_)],input=rec.tobytes(),capture_output=True).stdout
    zb=-np.frombuffer(out[W_*H_*4:],np.float32).reshape(H_,W_)
    # a 3x3 minimum so a box edge under a sloping wing stays under it
    zb=np.minimum.reduce([np.roll(np.roll(zb,dy,0),dx,1) for dy in (-1,0,1) for dx in (-1,0,1)])
    for key,lst in parts.items():
        for v,f in lst:
            ix=np.clip(((v[:,0]-lo[0])/res).astype(int),0,W_-1); iz=np.clip(((v[:,2]-lo[2])/res).astype(int),0,H_-1)
            top=zb[iz,ix]; ok=top>-1e20
            v[ok,1]=np.minimum(v[ok,1],top[ok]-.12)
            v[:,0]=np.clip(v[:,0],-(W-.18),W-.18)
    nodes={}
    for (cat,hexc),lst in parts.items():
        vs=[];fs=[];o=0
        for v,f in lst: vs.append(v); fs.append(f+o); o+=len(v)
        v=np.concatenate(vs); f=np.concatenate(fs)
        # flat normals: unshare vertices per triangle
        vv=v[f].reshape(-1,3); ff=np.arange(len(vv)).reshape(-1,3)
        n=np.cross(vv[ff[:,1]]-vv[ff[:,0]],vv[ff[:,2]]-vv[ff[:,0]]); n/=np.linalg.norm(n,axis=1,keepdims=True)+1e-12
        nn=np.repeat(n,3,axis=0)
        nodes[f"{cat}9{len(nodes):02d}0_{hexc}"]=(vv,ff,nn,np.array([int(hexc[i:i+2],16)/255 for i in (0,2,4)]))
    return nodes,tips
