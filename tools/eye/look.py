"""Draws the street exported by test eye124 the way Roblox lights it (approximately). usage: look.py view hour out.jpg [facades]"""
import numpy as np,cv2,ctypes,sys,json,struct,math,os
sys.path.insert(0,'/home/claude/eye');import glbs
L=ctypes.CDLL('/home/claude/eye/eye.so'); fp=ctypes.POINTER(ctypes.c_float); ip=ctypes.POINTER(ctypes.c_int); KEEP=[]
F=lambda a:(KEEP.append(a),a.ctypes.data_as(fp))[1]
lin=lambda c:np.power(np.clip(c,0,1),2.2)
# box faces: Enum.NormalId Right0 Top1 Back2 Left3 Bottom4 Front5; corners seen from outside: tl,tr,br,bl
FACE={0:[(.5,.5,.5),(.5,.5,-.5),(.5,-.5,-.5),(.5,-.5,.5)],3:[(-.5,.5,-.5),(-.5,.5,.5),(-.5,-.5,.5),(-.5,-.5,-.5)],1:[(-.5,.5,-.5),(.5,.5,-.5),(.5,.5,.5),(-.5,.5,.5)],4:[(-.5,-.5,.5),(.5,-.5,.5),(.5,-.5,-.5),(-.5,-.5,-.5)],2:[(-.5,.5,.5),(.5,.5,.5),(.5,-.5,.5),(-.5,-.5,.5)],5:[(.5,.5,-.5),(-.5,.5,-.5),(-.5,-.5,-.5),(.5,-.5,-.5)]}
ROUGH={1376:.46,836:.83,816:.8,848:.85,1568:.12,1088:.3,272:.45,256:.6,1040:.4,288:1,1280:.95,784:.35,832:.5,820:.8,2310:.85,800:.7,1312:.9}
WIN={}; DARK=0
def scene(view,style=None):
    txt=open('/home/claude/eye/scene.txt').read().split('\n'); out=[]; on=False; cam=None
    for l in txt:
        if l.startswith('V '):
            q=l.split(); on=int(q[1])==view
            if on: cam=[float(z) for z in q[2:]]
            continue
        if on: out.append(l.split(';'))
    T=[];U=[];C=[];M=[]
    for r in out:
        if len(r)<10: continue
        sh,name,cf,size,hexc,mat,tr,mesh,shadow,tex=r; cf=np.array([float(z) for z in cf.split(',')]); s=np.array([float(z) for z in size.split(',')]); alpha,refl=[float(z) for z in tr.split(',')]; mat=int(mat)
        if alpha>.55 or name in('NYDSnow','NYDRain','NYDRings'): continue
        R=cf[3:].reshape(3,3); p=cf[:3]; col=lin(np.array([int(hexc[i:i+2],16)/255 for i in(0,2,4)])); rough=ROUGH.get(mat,.7); rf=refl*.8+(.10 if mat==1568 else 0)
        if mat==288: col=col*3
        if name in('Kerb','Tree') and math.hypot(p[0]-cam[0],p[2]-cam[2])<520 and glbs.add(name,R,p,s,T,U,C,M): continue
        if sh=='M' and s.max()<3: continue
        if sh=='M' and math.hypot(p[0]-cam[0],p[2]-cam[2])<11 and s.max()<20: continue
        if DARK and mat==1376: col=col*DARK
        tx={}
        for t in tex.split('|'):
            if t: a=t.split(':'); tx[int(a[0])]=(float(a[2]),float(a[3]))
        for f,v in FACE.items():
            q=(np.array(v)*s)@R.T+p; w={0:s[2],3:s[2],1:s[0],4:s[0],2:s[0],5:s[0]}[f]; h={1:s[2],4:s[2]}.get(f,s[1]); m=0
            if f in tx and tx[f][0]>0:
                su,sv=tx[f]; m=style(r,cf,s,mat) if style else 2
            else: su,sv=10,10
            if mat==1376: m=-1
            uv=[(0,0),(w/su,0),(w/su,h/sv),(0,h/sv)]
            for a,b,c in((0,1,2),(0,2,3)):
                T.append(np.concatenate([q[a],q[b],q[c]])); U.append([*uv[a],*uv[b],*uv[c]]); C.append([*col,rough,rf,1,float(shadow)]); M.append(m)
    return cam,T,U,C,M
def car(cam,T,U,C,M,paint=(.02,.02,.025)):
    f=open('/home/claude/promo/m/bolide.glb','rb').read(); n=struct.unpack('<I',f[12:16])[0]; j=json.loads(f[20:20+n]); b=f[28+n:]
    def acc(i): a=j['accessors'][i]; v=j['bufferViews'][a['bufferView']]; dt={5126:np.float32,5125:np.uint32,5123:np.uint16}[a['componentType']]; k={'SCALAR':1,'VEC3':3,'VEC2':2,'VEC4':4}[a['type']]; o=v.get('byteOffset',0)+a.get('byteOffset',0); return np.frombuffer(b,dt,a['count']*k,o).reshape(-1,k)
    P=[]
    for m in j['meshes']:
        for p in m['primitives']:
            if 'POSITION' in p['attributes']: v=acc(p['attributes']['POSITION']); i=acc(p['indices']).ravel() if 'indices' in p else np.arange(len(v)); P.append((m.get('name',''),v[i].reshape(-1,3,3).astype(np.float64)))
    A=np.concatenate([p[1].reshape(-1,3) for p in P]); lo,hi=A.min(0),A.max(0); k=16.2/(hi-lo).max(); mid=(lo+hi)/2; ax=np.argmax(hi-lo)
    x,y,z,yaw=cam; fw=np.array([math.sin(yaw),0,-math.cos(yaw)]); rt=np.array([-fw[2],0,fw[0]])
    for nm,t in P:
        q=(t-[mid[0],lo[1],mid[2]])*k; w=q[...,2:3]*-fw*1.0+q[...,0:1]*rt+q[...,1:2]*np.array([0,1,0])+np.array([x,y,z])
        for tr in w: T.append(tr.reshape(-1)); U.append([0]*6); C.append([*paint,.12,.03,1,1]); M.append(0)
def world(L_):
    a=[*L_['sundir'],*L_['sun'],*L_['zen'],*L_['mid'],*L_['haze'],*L_['amb'],L_['fog'],L_['glow'],L_['cloud']]; L.world(F(np.array(a,np.float32)))
def post(im,ev,con,sat,bri,tint,bloom=.3,thr=1.8,vig=.16):
    x=im*2**ev; b=np.clip(x-thr*.55,0,8); b=cv2.GaussianBlur(b,(0,0),6)*.5+cv2.GaussianBlur(b,(0,0),22)*.5; x=x+b*bloom
    x=x*(1+x/ 9.)/(1+x*.45) # soft shoulder
    x=np.clip(x,0,None)**(1/2.2); x=x+bri; x=(x-.5)*(1+con)+.5; l=(x@np.array([.2126,.7152,.0722]))[...,None]; x=l+(x-l)*(1+sat); x=x*np.array(tint); H,W=x.shape[:2]; yy,xx=np.mgrid[-1:1:H*1j,-1:1:W*1j]; x*=(1-vig*np.clip((np.hypot(xx,yy)-.62)/.8,0,1)**2)[...,None]
    return (np.clip(x,0,1)*255).astype(np.uint8)[...,::-1]
def tex(i,path):
    a=cv2.imread(path,-1); a=cv2.resize(a,(512,512),interpolation=cv2.INTER_AREA) if a.shape[0]>1024 else a; a=np.ascontiguousarray(a[...,[2,1,0,3]].copy()); KEEP.append(a); L.texture(i,a.ctypes.data_as(ctypes.c_void_p),a.shape[1],a.shape[0])
def load(S): 
    T,U,C,M=[np.ascontiguousarray(np.array(q,t)) for q,t in zip(S,(np.float32,np.float32,np.float32,np.int32))]; KEEP.extend([T,U,C,M]); L.setup(T.ctypes.data_as(fp),U.ctypes.data_as(fp),C.ctypes.data_as(fp),M.ctypes.data_as(ip),len(T)); print('triangles',len(T))
def shot(cam,W=800,H=600,spp=2,fov=66,back=25,up=5.6,side=0):
    x,y,z,yaw=cam; fw=np.array([math.sin(yaw),0,-math.cos(yaw)]); e=np.array([x,y+up,z])-fw*back; a=np.array([x,y+2,z])+fw*31; im=np.zeros((H,W,3),np.float32); L.render(F(np.array([*e,*a,fov],np.float32)),W,H,spp,F(im)); return im
hx=lambda h:lin(np.array([(h>>16&255)/255,(h>>8&255)/255,(h&255)/255]))
# the looks of Skies.lua as numbers of this tracer
def look(sundir,bri,sun,out,eds,air,dec,den,glare,cloud,over=0):
    ks=1.3; s=hx(sun)*bri*ks; sky=np.array([.20,.40,.78]); amb=hx(out)*.52+sky*eds*.22
    return dict(sundir=sundir,sun=s,zen=np.array([.22,.42,.78])*(1-over)+np.array([.33,.36,.40])*over,mid=hx(air)*.95,haze=hx(air)*.82,amb=amb,fog=den*.0021,glow=.35+glare,cloud=cloud)
