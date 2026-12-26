from PIL import Image,ImageDraw,ImageFont,ImageFilter
import numpy as np,sys,cv2,glob
A=[f for f in glob.glob('/usr/share/fonts/**/*.ttf',recursive=True)]
def ff(*n):
    for k in n:
        for f in A:
            if k.lower() in f.lower().split('/')[-1]: return f
def word(t,fn,sz,fill,ol,olw,shear=.16,track=0):
    f=ImageFont.truetype(fn,sz);w=sum(f.getlength(c)+track for c in t);W=int(w+olw*4+sz*.5);H=int(sz*1.5);m=Image.new('L',(W,H),0);d=ImageDraw.Draw(m);x=olw*2+sz*.2
    for c in t:d.text((x,H*.5),c,font=f,fill=255,anchor='lm');x+=f.getlength(c)+track
    m=m.transform(m.size,Image.AFFINE,(1,shear,-shear*H*.5,0,1,0),Image.BICUBIC);a=np.asarray(m);k=cv2.getStructuringElement(cv2.MORPH_ELLIPSE,(olw*2+1,)*2);o=cv2.GaussianBlur(cv2.dilate(a,k),(0,0),1)
    o=np.maximum(o,np.roll(o,(int(olw*.8),int(olw*.25)),(0,1)));g=np.linspace(0,1,H)[:,None];g=np.clip((g-.28)/.44,0,1);c0,c1=[np.array(c,float) for c in fill];rgb=c0*(1-g[...,None])+c1*g[...,None];rgb=np.broadcast_to(rgb,(H,W,3)).copy();hi=np.clip(a.astype(int)-np.roll(a,(max(2,sz//45),0),(0,1)),0,255)/255.;rgb=rgb*(1-.55*hi[...,None])+255*.55*hi[...,None]
    al=a[...,None]/255.;out=np.array(ol,float)*(1-al)+rgb*al;im=Image.fromarray(np.dstack([out,np.maximum(o,a)]).astype(np.uint8));return im.crop(im.getbbox())
def put(base,cx,cy,w,fn):
    n=word('NO RULES',fn,300,((255,226,60),(255,138,12)),(18,10,24),20,track=-2);n=n.resize((int(w),int(n.height*w/n.width)),Image.LANCZOS)
    t=word('NEW YORK',fn,150,((255,255,255),(226,232,246)),(18,10,24),13,track=8);tw=w*.52;t=t.resize((int(tw),int(t.height*tw/t.width)),Image.LANCZOS)
    L=Image.new('RGBA',base.size);x=int(cx-w/2);y=int(cy-n.height/2);L.alpha_composite(n,(x,y));L.alpha_composite(t,(int(x+w*.035),int(y-t.height*.74)));L=L.rotate(3.2,Image.BICUBIC,center=(cx,cy))
    sh=Image.new('RGBA',base.size,(10,4,20,0));sh.putalpha(L.getchannel('A').filter(ImageFilter.GaussianBlur(base.width/60)).point(lambda v:int(v*.75)));base.alpha_composite(sh);base.alpha_composite(L);return base
def grade(im,bot=.5):
    a=np.asarray(im.convert('RGB')).astype(np.float32)/255;b=cv2.GaussianBlur(np.clip(a-.72,0,1),(0,0),a.shape[1]/45);a=1-(1-a)*(1-np.clip(b*.9,0,1));l=a.mean(2,keepdims=True);a=np.clip(l+(a-l)*1.16,0,1);a=a+(a*a*(3-2*a)-a)*.35;H,W=a.shape[:2];y=np.linspace(0,1,H)[:,None,None];a*=1-bot*np.clip((y-.62)/.38,0,1)**1.2;return Image.fromarray((np.clip(a,0,1)*255).astype(np.uint8)).convert('RGBA')
if __name__=='__main__':
    im=grade(Image.open(sys.argv[1]));W,H=im.size;fn=ff('Anton-','Bangers','BowlbyOne','LuckiestGuy','Poppins-Black','Montserrat');print(fn)
    put(im,W*.5 if len(sys.argv)<4 else W*.27,H*.845 if len(sys.argv)<4 else H*.31,W*.93 if len(sys.argv)<4 else W*.45,fn);im.convert('RGB').save(sys.argv[2])
