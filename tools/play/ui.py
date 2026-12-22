import sys,re,collections
from PIL import Image,ImageDraw,ImageFont
lines=[l.split('LOG ',1)[1].rstrip('\n') for l in open('/home/claude/play/out.txt',encoding='utf-8') if 'LOG UI|' in l]
D=collections.OrderedDict()
for l in lines:
    _,name,rest=l.split('|',2)
    D.setdefault(name,[]).extend(rest.split('\x1e'))
VW={'land':(1180,820),'phone':(844,390),'port':(430,932)}
def font(sz,b=True): return ImageFont.truetype('/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf',max(4,int(sz)))
def rgba(h,a): return tuple(int(h[i:i+2],16) for i in (0,2,4))+(int(255*a),)
def render(name,items):
    k=VW[name.split('_')[0]]; S=1 if k[0]>1000 else 2; W,H=k[0]*S,k[1]*S
    im=Image.new('RGBA',(W,H),(92,120,140,255))
    nodes=[]
    for it in items:
        f=it.split('\x1f')
        if len(f)<17: continue
        nodes.append(f)
    # build tree by depth
    root=[];stack=[]
    for f in nodes:
        d=int(float(f[0])); n=dict(f=f,ch=[])
        if d%100==0: stack=[]
        while stack and stack[-1][0]>=d: stack.pop()
        (stack[-1][1]['ch'] if stack else root).append(n); stack.append((d,n))
    def draw(n,ox,oy,pw,ph,sc,clip):
        f=n['f']; p=[float(x) for x in f[1].split(',')]; an=[float(x) for x in f[2].split(',')]
        my=float(f[7])
        w=(p[4]*pw+p[5]*sc)*my; h=(p[6]*ph+p[7]*sc)*my
        x=ox+p[0]*pw+p[1]*sc-an[0]*w; y=oy+p[2]*ph+p[3]*sc-an[1]*h
        a=1-float(f[5]); rot=float(f[3]); r=float(f[8]); r=min(w,h)/2 if r>=500 else r*sc*my
        global im
        layer=None
        if a>.01 and w>=.5 and h>=.5:
            layer=Image.new('RGBA',im.size,(0,0,0,0)); dr=ImageDraw.Draw(layer)
            if abs(rot)>.5:
                import math
                cx,cy=x+w/2,y+h/2; c,s=math.cos(math.radians(rot)),math.sin(math.radians(rot))
                dr.polygon([(cx+u*c-v*s,cy+u*s+v*c) for u,v in ((-w/2,-h/2),(w/2,-h/2),(w/2,h/2),(-w/2,h/2))],fill=rgba(f[4],a))
            else: dr.rounded_rectangle([x,y,x+w,y+h],min(r,w/2,h/2),fill=rgba(f[4],a),outline=rgba(f[9],1) if f[9]!='-' else None,width=max(1,int(2*sc*my)) if f[9]!='-' else 0)
        if f[16]!='-' and f[16] and float(f[15])<.95:
            layer=layer or Image.new('RGBA',im.size,(0,0,0,0)); dr=ImageDraw.Draw(layer)
            t=f[16].replace('\x1d','\n'); sz=float(f[12])*sc*my*.92 or h*.6
            ft=font(sz)
            out=[]
            for para in t.split('\n'):
                line=''
                for wd in para.split(' '):
                    if h>sz*2 and dr.textlength((line+' '+wd).strip(),font=ft)>w and line: out.append(line); line=wd
                    else: line=(line+' '+wd).strip() if line else wd
                out.append(line)
            lh=sz*1.25; th=lh*len(out); yy=y if f[14]=='Top' else y+(h-th)/2
            for ln in out:
                tw=dr.textlength(ln,font=ft); xx=x if f[13]=='Left' else x+w-tw if f[13]=='Right' else x+(w-tw)/2
                dr.text((xx,yy),ln,font=ft,fill=rgba(f[11],1)); yy+=lh
        if layer is not None:
            if clip:
                m=Image.new('L',im.size,0); ImageDraw.Draw(m).rectangle(clip,fill=255); layer.putalpha(Image.composite(layer.getchannel('A'),Image.new('L',im.size,0),m))
            im=Image.alpha_composite(im,layer)
        if f[10]=='1':
            c=[x,y,x+w,y+h]; clip=c if not clip else [max(clip[0],c[0]),max(clip[1],c[1]),min(clip[2],c[2]),min(clip[3],c[3])]
            if clip[2]<=clip[0] or clip[3]<=clip[1]: return
        for c in sorted(n['ch'],key=lambda q:int(float(q['f'][6]))): draw(c,x,y,w,h,sc*my,clip)
    globals()['im']=im
    for n in root: draw(n,0,0,W,H,S,None)
    globals()['im'].convert('RGB').save(f'/tmp/w/ui_{name}.png')
for name,items in D.items():
    if len(sys.argv)>1 and not re.search(sys.argv[1],name): continue
    render(name,items); print(name,len(items))
