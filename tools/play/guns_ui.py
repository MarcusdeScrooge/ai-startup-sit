# draws the "gunsui" part of the autoplay (LOG GUI|picture|gui|json) to PNG: python3 play/guns_ui.py out_dir [regex]
import sys,re,json,math,os,collections
from PIL import Image,ImageDraw,ImageFont
import numpy as np
HERE=os.path.dirname(os.path.abspath(__file__)); OUT=sys.argv[1]; os.makedirs(OUT,exist_ok=True)
D=collections.OrderedDict()
for l in open(HERE+'/raw.txt',encoding='utf-8'):
    if 'LOG GUI|' in l:
        _,pic,gui,js=l.split('LOG GUI|',1)[0:1]+l.split('LOG GUI|',1)[1].rstrip('\n').split('|',2)
        D.setdefault(pic,collections.OrderedDict()).setdefault(gui,[]).append(js)
VW={"radar":(1376,1032),"map":(1376,1032),'small':(568,320),'land':(1180,820),'phone':(844,390),'port':(390,844),'pc':(1280,720),'pro':(1376,1032)}
F={}
IMG={}
ROOT=os.environ.get('NYD_ROOT','/home/claude/ai-startup-sit')
try: IDS=json.load(open(ROOT+'/tools/map/ids.json'))
except OSError: IDS={}
def font(sz):
    sz=max(5,int(round(sz)))
    if sz not in F: F[sz]=ImageFont.truetype('/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf',sz)
    return F[sz]
def col(h): return tuple(int(h[i:i+2],16) for i in (0,2,4))
def ramp(g,X,Y,w,h): # transparency of a UIGradient at pixel centres
    r=math.radians(g[0]); dx,dy=math.cos(r),math.sin(r); L=abs(w*dx)+abs(h*dy)
    t=np.clip(((X-w/2)*dx+(Y-h/2)*dy)/max(L,1e-6)+.5,0,1); k=g[1]
    return np.interp(t,[a[0] for a in k],[a[1] for a in k])
def render(pic,guis):
    vw=VW.get(pic.split('_')[0],VW['phone']); S=1 if vw[0]>1000 else 2; W,H=vw[0]*S,vw[1]*S
    top=np.array([118,146,170]);bot=np.array([70,76,84]); y=np.linspace(0,1,H)[:,None]; base=(top*(1-y)+bot*y)
    im=Image.fromarray(np.broadcast_to(base[:,None,:],(H,W,3)).astype('uint8')).convert('RGBA')
    d=ImageDraw.Draw(im); d.rectangle([W*.44,H*.42,W*.47,H*.7],fill=(60,58,66,255)); d.polygon([(0,H),(W*.35,H*.5),(W*.65,H*.5),(W,H)],fill=(58,62,68,255))
    def paste(arr,x,y,clip):
        nonlocal im
        h,w=arr.shape[:2]; x0,y0=max(0,x),max(0,y); x1,y1=min(W,x+w),min(H,y+h)
        if clip: x0,y0,x1,y1=max(x0,int(clip[0])),max(y0,int(clip[1])),min(x1,int(math.ceil(clip[2]))),min(y1,int(math.ceil(clip[3])))
        if x1<=x0 or y1<=y0: return
        im.alpha_composite(Image.fromarray(arr[y0-y:y1-y,x0-x:x1-x]),(x0,y0))
    def shape(w,h,r,x,y,fill,alpha,stroke,grad,rot,clip,sc):
        pad=int(math.ceil((stroke[1]*sc if stroke else 0)+2)); R=math.radians(rot); 
        bw,bh=(abs(w*math.cos(R))+abs(h*math.sin(R)),abs(w*math.sin(R))+abs(h*math.cos(R))) if rot%360 else (w,h)
        gx,gy=int(math.floor(x+w/2-bw/2-pad)),int(math.floor(y+h/2-bh/2-pad)); gw,gh=int(math.ceil(bw+2*pad+2)),int(math.ceil(bh+2*pad+2))
        if gx>W or gy>H or gx+gw<0 or gy+gh<0 or gw*gh>6e6*S: 
            if gw*gh>6e6*S: return
        cx0,cy0=max(gx,0),max(gy,0); cx1,cy1=min(gx+gw,W),min(gy+gh,H)
        if cx1<=cx0 or cy1<=cy0: return
        Y,X=np.mgrid[cy0:cy1,cx0:cx1].astype('float32'); X+=.5-(x+w/2);Y+=.5-(y+h/2)
        if rot%360: c,s=math.cos(-R),math.sin(-R); X,Y=X*c-Y*s,X*s+Y*c
        r=min(r,w/2,h/2); qx,qy=np.abs(X)-w/2+r,np.abs(Y)-h/2+r
        dist=np.minimum(np.maximum(qx,qy),0)+np.hypot(np.maximum(qx,0),np.maximum(qy,0))-r
        def put(mask,c,tint=None):
            a=np.zeros(mask.shape+(4,),'uint8'); a[...,:3]=c if tint is None else np.clip(np.array(c)[None,None,:]*tint,0,255); a[...,3]=np.clip(mask*255,0,255); paste(a,cx0,cy0,clip)
        if alpha>.004:
            m=np.clip(.5-dist,0,1)*alpha
            if grad: m=m*(1-ramp(grad,X+w/2,Y+h/2,w,h))
            tint=None
            if grad and len(grad)>2 and grad[2]: # colours of a UIGradient multiply the colour of the frame
                tint=np.stack([ramp((grad[0],[(t_,col(h_)[i]/255) for t_,h_ in grad[2]]),X+w/2,Y+h/2,w,h) for i in range(3)],-1)
            put(m,col(fill),tint)
        if stroke and stroke[2]<.995:
            t=stroke[1]*sc; m=np.clip(.5+dist,0,1)*np.clip(t+.5-dist,0,1)*(1-stroke[2])
            if len(stroke)>3 and stroke[3]: m=m*(1-ramp(stroke[3],X+w/2,Y+h/2,w,h))
            put(m,col(stroke[0]))
    def gun(x,y,w,h,clip): # stand-in for the 3D icon (the renderer has no 3D): a neutral outline
        l=Image.new('RGBA',(int(w)+1,int(h)+1),(0,0,0,0)); q=ImageDraw.Draw(l); c=(238,242,247,255)
        q.rectangle([w*.22,h*.36,w*.72,h*.56],fill=c); q.rectangle([w*.7,h*.41,w*.95,h*.47],fill=c); q.polygon([(w*.04,h*.4),(w*.24,h*.38),(w*.24,h*.55),(w*.06,h*.68)],fill=c); q.polygon([(w*.32,h*.55),(w*.4,h*.55),(w*.37,h*.82),(w*.29,h*.82)],fill=c); q.polygon([(w*.5,h*.55),(w*.58,h*.55),(w*.62,h*.84),(w*.54,h*.86)],fill=c)
        paste(np.array(l),int(x),int(y),clip)
    def pic_(m,x,y,w,h,clip): # pictures of the game that lie on this computer (tools/map/ids.json: number -> file)
        f=IDS.get(m[0])
        if f and not os.path.exists(f): f=None # a picture that lies on the other developer's machine: a plain field instead
        if not f: return
        q=IMG.get(f) or IMG.setdefault(f,Image.open(f).convert('RGBA'))
        rx,ry,rw,rh=m[1],m[2],m[3] or q.width,m[4] or q.height
        cx0,cy0=max(0,x,clip[0] if clip else 0),max(0,y,clip[1] if clip else 0); cx1,cy1=min(W,x+w,clip[2] if clip else W),min(H,y+h,clip[3] if clip else H)
        if cx1-cx0<1 or cy1-cy0<1: return
        iw,ih=int(math.ceil(cx1)-math.floor(cx0)),int(math.ceil(cy1)-math.floor(cy0))
        b=(rx+(math.floor(cx0)-x)/w*rw,ry+(math.floor(cy0)-y)/h*rh,rx+(math.ceil(cx1)-x)/w*rw,ry+(math.ceil(cy1)-y)/h*rh)
        z=max(1,(b[2]-b[0])/iw); src=q
        if z>1.3:
            k=IMG.get((f,int(z*4))) or IMG.setdefault((f,int(z*4)),q.resize((max(1,int(q.width/z)),max(1,int(q.height/z))),Image.BOX)); src=k; b=tuple(v*(k.width/q.width) for v in b)
        t=np.array(src.transform((iw,ih),Image.EXTENT,b,Image.BILINEAR)).astype(float); c=col(m[5]); t[...,0]*=c[0]/255; t[...,1]*=c[1]/255; t[...,2]*=c[2]/255; t[...,3]*=1-m[6]
        paste(t.astype('uint8'),int(math.floor(cx0)),int(math.floor(cy0)),clip)
    def draw(n,ox,oy,pw,ph,sc,clip,fade=0,A=(1.,0.,0.,1.,0.,0.),acc=0.): # A, acc: what turned parents do to the children
        k=sc*n['k']; p,s,a=n['p'],n['s'],n['a']; w=(s[0]*pw+s[1]*sc)*n['k']; h=(s[2]*ph+s[3]*sc)*n['k']
        x=ox+p[0]*pw+p[1]*sc-a[0]*w; y=oy+p[2]*ph+p[3]*sc-a[1]*h
        ux,uy=x,y; cx_,cy_=x+w/2,y+h/2; x=A[0]*cx_+A[1]*cy_+A[4]-w/2; y=A[2]*cx_+A[3]*cy_+A[5]-h/2; own=n['r']; n=dict(n,r=own+acc)
        c=n.get('c'); r=(c[0]*min(w,h)+c[1]*k) if c else 0
        if w>.3 and h>.3 and (n['t']<.996 or n.get('e')): shape(w,h,r,x,y,n['b'],1-n['t'],n.get('e'),n.get('g'),n['r'],clip,k)
        if n.get('v'): gun(x,y,w,h,clip)
        if n.get('m') and w>.5 and h>.5: pic_(n['m'],x,y,w,h,clip)
        t=n.get('x')
        if t and t[3]<.97:
            sz=t[1]*k*.93 or h*.6; f=font(sz); lines=[]
            for para in t[0].split('\n'):
                line=''
                for wd in para.split(' '):
                    if h>sz*2.2 and line and f.getlength(line+' '+wd)>w: lines.append(line); line=wd
                    else: line=line+' '+wd if line else wd
                lines.append(line)
            lh=sz*1.2; yy=y if t[5]=='Top' else y+(h-lh*len(lines))/2; l=Image.new('RGBA',(W,H) if False else (int(max(w,8))+400,int(max(h,lh*len(lines)))+int(sz)+8),(0,0,0,0)); q=ImageDraw.Draw(l)
            for ln in lines:
                tw=f.getlength(ln); xx=0 if t[4]=='Left' else w-tw if t[4]=='Right' else (w-tw)/2
                q.text((xx+200,yy-min(y,yy)+2),ln,font=f,fill=col(t[2])+(int(255*(1-t[3])),)); yy+=lh
            if n['r']%360: 
                l=l.crop((200,0,200+int(w),int(h)+4)).rotate(-n['r'],resample=Image.BICUBIC); paste(np.array(l),int(x),int(y)-2,clip)
            else: paste(np.array(l),int(x)-200,int(min(y,y+(h-lh*len(lines))/2 if t[5]!='Top' else y))-2,clip)
        if n.get('q'):
            b=[x,y,x+w,y+h]; clip=b if not clip else [max(clip[0],b[0]),max(clip[1],b[1]),min(clip[2],b[2]),min(clip[3],b[3])]
            if clip[2]<=clip[0] or clip[3]<=clip[1]: return
        B=A
        if own%360:
            co,si=math.cos(math.radians(own)),math.sin(math.radians(own)); tx,ty=cx_-co*cx_+si*cy_,cy_-si*cx_-co*cy_
            B=(A[0]*co+A[1]*si,-A[0]*si+A[1]*co,A[2]*co+A[3]*si,-A[2]*si+A[3]*co,A[0]*tx+A[1]*ty+A[4],A[2]*tx+A[3]*ty+A[5])
        for q in sorted(n.get('h',[]),key=lambda q:q['z']): draw(q,ux,uy,w,h,k,clip,0,B,acc+own)
    parsed=[]
    for g,parts in guis.items():
        try: parsed.append(json.loads(''.join(parts)))
        except Exception as e: print('bad json',pic,g,e)
    for g in sorted(parsed,key=lambda g:g['o']):
        for n in sorted(g['l'],key=lambda q:q['z']): draw(n,0,g.get('i',0)*S,W,H-g.get('i',0)*S,S,None)
    im.convert('RGB').save(f'{OUT}/{pic}.png'); print(pic,im.size)
for pic,g in D.items():
    if len(sys.argv)<3 or re.search(sys.argv[2],pic): render(pic,g)
