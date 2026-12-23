"""draws the interface trees of faces.luau: gui/<car>_<face>_<mode>.png"""
import json, sys, math
from PIL import Image, ImageDraw, ImageFont
B='/usr/share/fonts/truetype/google-fonts/ofl/montserrat/Montserrat[wght].ttf'
import os,functools
SER='/usr/share/fonts/truetype/dejavu/DejaVuSerif-Bold.ttf'
@functools.lru_cache(None)
def font(name,size):
    size=max(5,int(size*.82))
    if 'Garamond' in name: return ImageFont.truetype(SER,size)
    f=ImageFont.truetype(B,size)
    try: f.set_variation_by_axes([700 if 'Bold' in name else 500])
    except Exception: pass
    return f
SS=2
def rgba(c,t): return tuple(int(v*255+.5) for v in c)+(int((1-t)*255+.5),)
def layer(o,W,H):
    """picture of an object of its own size, children inside, turned about the middle"""
    w,h=max(1,int(o['w']*SS)),max(1,int(o['h']*SS)); pad=int(max(w,h)*.25)+6 if o['r'] else 4; im=Image.new('RGBA',(w+2*pad,h+2*pad),(0,0,0,0)); rad=0; grad=None; stroke=None
    for k in o['k']:
        if k['c']=='UICorner': rad=k['cs']*min(w,h)+k['co']*SS
        elif k['c']=='UIGradient': grad=k['g']
        elif k['c']=='UIStroke': stroke=k
    rad=min(rad,min(w,h)/2); d=ImageDraw.Draw(im)
    if o['bt']<1:
        if grad:
            g=Image.new('RGBA',(w,h)); gd=ImageDraw.Draw(g)
            for y in range(h):
                t=y/h; a,b=grad[0],grad[-1]; gd.line([(0,y),(w,y)],fill=tuple(int(255*(a[i]+(b[i]-a[i])*t)) for i in (1,2,3))+(255,))
            m=Image.new('L',(w,h),0); ImageDraw.Draw(m).rounded_rectangle([0,0,w-1,h-1],rad,fill=255); im.paste(g,(pad,pad),m)
        else: d.rounded_rectangle([pad,pad,pad+w-1,pad+h-1],rad,fill=rgba(o['b'],o['bt']))
    if stroke: t=max(1,int(stroke['st']*SS)); d.rounded_rectangle([pad-t,pad-t,pad+w+t-1,pad+h+t-1],rad+t,outline=rgba(stroke['sc'],stroke['str']),width=t)
    for k in o['k']:
        if 'w' in k: put(im,k,pad)
    if o['c']=='TextLabel' and o['t']:
        f=font(o['f'],o['s']*SS); s=o['t']; lines=[s]
        if o['wr'] and f.getlength(s)>w:
            lines=['']
            for q in s.split(' '): lines[-1]=(lines[-1]+' '+q).strip() if f.getlength(lines[-1]+' '+q)<=w else (lines.append(q) or lines[-1])
        lh=o['s']*SS
        for i,l in enumerate(lines[:2]):
            tw=f.getlength(l); x=pad if 'Left' in o['al'] else pad+(w-tw)/2; d.text((x,pad+h/2+(i-(min(len(lines),2)-1)/2)*lh),l,font=f,fill=rgba(o['tc'],0),anchor='lm')
    return im,pad
def put(im,o,pad):
    if not o['v']: return
    l,p=layer(o,0,0); x=o['x']*SS-o['ax']*o['w']*SS+o['w']*SS/2+pad; y=o['y']*SS-o['ay']*o['h']*SS+o['h']*SS/2+pad
    if o['r']: l=l.rotate(-o['r'],Image.BICUBIC,expand=True)
    X,Y=int(round(x-l.width/2)),int(round(y-l.height/2)); t=Image.new('RGBA',im.size,(0,0,0,0)) if im.width<900 and False else None
    im.alpha_composite(l,(max(X,0),max(Y,0)),(max(-X,0),max(-Y,0)))
for f in json.load(open('/home/claude/view_cabin/gui/faces.json')):
    im=Image.new('RGBA',(f['w']*SS,f['h']*SS),(0,0,0,0))
    for k in f['tree']['k']: put(im,k,0)
    im.save('/home/claude/view_cabin/gui/%s_%s_%s.png'%(f['car'],f['face'],f['mode']))
