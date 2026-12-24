"""NYD ONYXRITE NOCTURNE Gothic capsule. Exact classic Roblox UV layout.
Materials: ambientCG CC0 Leather031, Fabric069, Fabric077, Fabric036.
Blackletter type: UnifrakturCook (SIL OFL); original motifs and garment patterns."""
from pathlib import Path
import argparse
import numpy as np
from PIL import Image,ImageDraw,ImageFont
import math
args=argparse.ArgumentParser(description=__doc__)
args.add_argument('materials',type=Path)
args.add_argument('output',type=Path)
args.add_argument('--font',type=Path,default=Path(__file__).resolve().parents[2]/'assets/fashion/fonts/UnifrakturCook-Bold.ttf')
args.add_argument('--contact',type=Path,default=None)
args=args.parse_args()
S=args.materials; OUT=args.output
OUT.mkdir(exist_ok=True,parents=True)
K=4
UV={
"torso_u":(231,8,128,64),"torso_f":(231,74,128,128),"torso_b":(427,74,128,128),"torso_r":(165,74,64,128),"torso_l":(361,74,64,128),"torso_d":(231,204,128,64),
"right_u":(217,289,64,64),"right_d":(217,485,64,64),"right_l":(19,355,64,128),"right_b":(85,355,64,128),"right_r":(151,355,64,128),"right_f":(217,355,64,128),
"left_u":(308,289,64,64),"left_d":(308,485,64,64),"left_f":(308,355,64,128),"left_l":(374,355,64,128),"left_b":(440,355,64,128),"left_r":(506,355,64,128)}
data={}
for src in ('Leather031','Fabric069','Fabric077','Fabric036'):
 p=S/(src+'_1K-JPG_Color.jpg')
 if not p.exists(): raise FileNotFoundError(p)
 im=np.asarray(Image.open(p).convert('L')).astype(float);data[src]=np.clip((im-im.mean())/max(im.std(),1),-2.7,2.7)
BLACK=(16,18,22);SILVER=(213,211,204);BRIGHT=(238,232,218);WASHED=(156,153,149);INK=(34,33,34)
def cloth(src,w,h,base,shade=0,mode='woven'):
 y,x=np.indices((h*K,w*K));u=x/(w*K);v=y/(h*K)
 t=data[src][((y*2.7+113).astype(int))%1024,((x*2.7+37).astype(int))%1024]
 light=8*np.sin(u*np.pi)-3+2*np.sin(v*5.4+u*7)
 if mode=='leather': light+=5*np.sin(v*20+u*11)*np.exp(-((v-.7)/.24)**2)+4*np.sin(u*29+v*7)
 if mode=='denim': light+=13*np.sin(u*np.pi)*np.exp(-((v-.52)/.36)**2)+3*np.sin(v*29+u*8)
 if mode=='woven': light+=2.5*np.sin(v*14+u*8)
 a=np.array(base)[None,None,:]+(t*4+light+shade)[:,:,None]
 return Image.fromarray(np.uint8(np.clip(a,0,255)),'RGB').convert('RGBA')
def line(d,pts,fill,width=1):d.line([(round(x*K),round(y*K)) for x,y in pts],fill=fill,width=max(1,round(width*K)),joint='curve')
def poly(d,pts,fill,outline=None):d.polygon([(round(x*K),round(y*K)) for x,y in pts],fill=fill,outline=outline)
def rect(d,b,fill,outline=None,width=1):d.rectangle(tuple(round(i*K) for i in b),fill=fill,outline=outline,width=max(1,round(width*K)))
def el(d,b,fill=None,outline=None,width=1):d.ellipse(tuple(round(i*K) for i in b),fill=fill,outline=outline,width=max(1,round(width*K)))
def arc(d,b,a0,a1,fill,width=1):d.arc(tuple(round(i*K) for i in b),a0,a1,fill=fill,width=max(1,round(width*K)))
def seam(d,pts,light=(93,91,92),dark=(15,17,20),weight=1):
 line(d,pts,dark,2.4*weight);line(d,[(x+.65,y-.55) for x,y in pts],light,.65*weight)
def dash(d,pts,c,step=3):
 for (x,y),(X,Y) in zip(pts,pts[1:]):
  dist=math.hypot(X-x,Y-y)
  for t in np.arange(0,dist,step):
   a=t/dist;b=min(1,(t+step*.48)/dist)
   line(d,[(x+(X-x)*a,y+(Y-y)*a),(x+(X-x)*b,y+(Y-y)*b)],c,.55)
def zipper(d,x0,y0,x1,y1):
 line(d,[(x0,y0),(x1,y1)],(10,11,13),4.3);line(d,[(x0,y0),(x1,y1)],(139,139,145),1.25)
 L=math.hypot(x1-x0,y1-y0);u=np.array([x1-x0,y1-y0])/L;n=np.array([-u[1],u[0]])
 for t in np.arange(1,L,2.3):
  v=np.array([x0,y0])+u*t;line(d,[tuple(v-.85*n),tuple(v+.85*n)],(216,216,215),.52)
 v=np.array([x0,y0])+u*3;rect(d,(v[0]-1.7,v[1]-2.7,v[0]+1.7,v[1]+2.7),(174,174,176),(235,235,230),.4)
def font(size,gothic=False):
 return ImageFont.truetype(str(args.font) if gothic else '/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf',max(1,round(size*K)))
def text(d,x,y,txt,size,col,gothic=False):
 d.text((round(x*K),round(y*K)),txt,font=font(size,gothic),fill=col,anchor='mm')
def cross_points(cx,cy,s,rot=0):
 # Distinct elongated cathedral-window cross. Angular lancet terminals; double incised edges.
 # Not the familiar flared lobed/fleur-de-lis brand cross.
 P=[(0,-1),(.12,-.78),(.10,-.27),(.17,-.18),(.52,-.18),(.71,-.34),(.94,-.02),(.71,.28),(.52,.12),(.18,.12),(.10,.22),(.12,.72),(0,1.08),(-.12,.72),(-.10,.22),(-.18,.12),(-.52,.12),(-.71,.28),(-.94,-.02),(-.71,-.34),(-.52,-.18),(-.17,-.18),(-.10,-.27),(-.12,-.78)]
 r=math.radians(rot);return [(cx+s*(x*math.cos(r)-y*math.sin(r)),cy+s*(x*math.sin(r)+y*math.cos(r))) for x,y in P]
def cross(d,cx,cy,s,fg=SILVER,inner=BLACK,patch=False,rot=0):
 p=cross_points(cx,cy,s,rot)
 if patch:
  p2=cross_points(cx+1,cy+1,s*1.14,rot);poly(d,p2,(15,15,17))
  p2=cross_points(cx,cy,s*1.11,rot);poly(d,p2,(38,39,44))
  line(d,p2+[p2[0]],fg,.65);dash(d,p2+[p2[0]],(131,126,119),2.1)
 poly(d,p,fg)
 p1=[(cx+(x-cx)*.72,cy+(y-cy)*.77) for x,y in p]
 poly(d,p1,inner)
 # inset silver spine, unique diamond junction and diagonal cuts
 line(d,[(cx,cy-s*.70),(cx,cy+s*.73)],fg,max(.5,s*.026))
 line(d,[(cx-s*.61,cy-.025*s),(cx+s*.61,cy-.025*s)],fg,max(.5,s*.025))
 poly(d,[(cx,cy-s*.2),(cx+s*.17,cy),(cx,cy+s*.2),(cx-s*.17,cy)],fg)
 poly(d,[(cx,cy-s*.09),(cx+s*.08,cy),(cx,cy+s*.09),(cx-s*.08,cy)],inner)
def ornament(d,cx,cy,r,col,inner,medallion=True,word=True):
 # Circular medallion, original thorn-ring + Gothic vault tracery.
 for q,wt in ((1.0,1.15),(.93,.52),(.75,.56)):
  el(d,(cx-r*q,cy-r*q,cx+r*q,cy+r*q),None,col,wt)
 for i in range(16):
  a=i*math.tau/16;ca,sa=math.cos(a),math.sin(a);u=np.array([ca,sa]);v=np.array([-sa,ca]);c=np.array([cx,cy])
  p=[tuple(c+u*r*1.03),tuple(c+u*r*.88+v*r*.07),tuple(c+u*r*.82),tuple(c+u*r*.88-v*r*.07)]
  line(d,p+[p[0]],col,.7)
  if i%2==0:
   el(d,(c[0]+u[0]*r*.87-1,c[1]+u[1]*r*.87-1,c[0]+u[0]*r*.87+1,c[1]+u[1]*r*.87+1),col)
 cross(d,cx,cy+2,r*.46,col,inner)
 if word:
  text(d,cx,cy-r*.58,"Onyxrite",max(4,r*.36),col,True)
  text(d,cx,cy+r*.62,"NOCTURNE",max(2.5,r*.13),col)
 for sx in (-1,1):
  for sy in (-1,1):
   q=(cx+sx*r*.43,cy+sy*r*.35)
   p=[(q[0],q[1]-r*.2),(q[0]+sx*r*.12,q[1]),(q[0],q[1]+r*.16),(q[0]-sx*r*.12,q[1])]
   line(d,p+[p[0]],col,.55)
def rib(d,w,y,c,linecol):
 rect(d,(0,y,w,127),c)
 for x in range(1,w,3):line(d,[(x,y),(x,127)],linecol,.55)
 seam(d,[(0,y),(w,y)],linecol,c,.65)
def top_shirt(key,im,w,h,style):
 d=ImageDraw.Draw(im);ivory=style=='ivory';fg=INK if ivory else BRIGHT; bg=(219,210,191) if ivory else BLACK
 seamc=(162,153,139) if ivory else (103,101,103)
 if key=="torso_f":
  if style=="jacket":
   polygon=[(0,0),(44,0),(63,19),(84,0),(128,0),(90,72),(64,51),(39,68)]
   poly(d,polygon,(31,32,37))
   poly(d,[(45,0),(82,0),(64,31)],(13,15,18))
   seam(d,[(42,0),(29,18),(47,35),(35,50),(66,66)],seamc)
   seam(d,[(83,0),(98,21),(82,37),(93,49),(67,65)],seamc)
   zipper(d,64,21,53,127);zipper(d,7,80,40,89);zipper(d,87,89,120,80)
   ornament(d,97,46,19,SILVER,(28,29,33),word=False); text(d,97,69,"Onyxrite",10,SILVER,True)
   cross(d,16,44,10,SILVER,(25,26,30),True)
   rib(d,w,119,(23,25,29),(74,75,78))
  elif style=="hoodie":
   # Hood opening, hanging cords with silver grommets, actual kangaroo pocket seams.
   poly(d,[(0,0),(32,0),(64,29),(95,0),(128,0),(128,14),(83,27),(64,47),(45,27),(0,14)],(27,29,34))
   poly(d,[(40,0),(88,0),(64,31)],(10,11,14))
   seam(d,[(0,1),(32,7),(64,37),(96,7),(128,1)],(75,77,82))
   for x in (51,77):
    el(d,(x-2.3,25,x+2.3,29.6),(185,184,179),None);el(d,(x-1.1,26.1,x+1.1,28.5),(19,20,23))
    line(d,[(x,28),(x+(-3 if x<64 else 2),46),(x+(-2 if x<64 else 4),59)],(153,149,142),1.4)
    rect(d,(x-3,58,x+2,61),(191,187,175))
   text(d,64,55,"Onyxrite",19,BRIGHT,True)
   cross(d,64,83,19,BRIGHT,(30,31,34))
   poly(d,[(15,111),(30,99),(98,99),(113,111),(113,118),(15,118)],(27,28,32))
   seam(d,[(15,117),(15,111),(30,99),(98,99),(113,111),(113,117)],(80,77,77))
   dash(d,[(17,115),(32,101),(96,101),(111,115)],(104,102,100),3.0)
   rib(d,w,119,(24,26,29),(60,61,65))
  else:
   # Ivory long-sleeve crewneck; black medallion on chest with Gothic label.
   el(d,(40,-14,88,17),(185,176,159),INK,1.2);el(d,(47,-12,81,12),(214,203,185))
   seam(d,[(0,10),(24,17),(38,9)],seamc,bg,.8);seam(d,[(128,10),(104,17),(90,9)],seamc,bg,.8)
   text(d,64,36,"Onyxrite",22,INK,True)
   ornament(d,64,77,29,INK,(218,209,189),word=False)
   text(d,64,113,"A T E L I E R",5,INK)
   rib(d,w,122,(200,190,173),(156,147,136))
 elif key=="torso_b":
  if style=="jacket":
   seam(d,[(0,18),(26,24),(64,31),(102,24),(128,18)],seamc)
   seam(d,[(0,93),(30,104),(64,110),(98,104),(128,93)],(81,81,86))
   ornament(d,64,61,43,SILVER,(26,27,31))
   text(d,64,111,"A T E L I E R",6,SILVER)
   rib(d,w,119,(23,25,29),(74,75,78))
  elif style=="hoodie":
   poly(d,[(32,0),(96,0),(86,26),(64,41),(42,26)],(28,30,35))
   seam(d,[(32,0),(42,26),(64,41),(86,26),(96,0)],(77,78,82))
   ornament(d,64,72,41,BRIGHT,(29,30,33))
   rib(d,w,120,(24,26,29),(60,61,65))
  else:
   text(d,64,21,"Onyxrite",18,INK,True)
   cross(d,64,65,35,INK,(218,209,189))
   arc(d,(19,22,109,112),10,170,INK,1.0);arc(d,(19,22,109,112),190,350,INK,1.0)
   text(d,64,114,"NOCTURNE / NYC",5.5,INK)
   rib(d,w,122,(200,190,173),(156,147,136))
 elif key.startswith("torso"):
  if key.endswith("_u"):
   seam(d,[(0,1),(25,30),(103,30),(128,1)],seamc,bg,.8)
   if style=="hoodie":poly(d,[(33,0),(95,0),(83,47),(45,47)],(27,29,34))
   elif style=="jacket":poly(d,[(43,0),(85,0),(83,26),(45,26)],(19,21,24))
  elif key.endswith(("_l","_r")):
   seam(d,[(3,0),(8,40),(6,84),(5,128)],seamc,bg,.8)
   if style=="jacket":seam(d,[(60,0),(55,39),(57,84),(59,128)],seamc,bg,.8)
   rib(d,w,119 if not ivory else 122,(24,26,29) if not ivory else (200,190,173),(60,61,65) if not ivory else (156,147,136))
 elif key.endswith(("_f","_b","_l","_r")):
  seam(d,[(3,0),(8,42),(6,85),(11,119)],seamc,bg,.65)
  face=key.rsplit("_",1)[1]
  # High-contrast original lancet crosses at sleeves, enough contrast at in-game resolution.
  if face in ('f','b') or key.endswith(('_r','_l')):
   if style=="hoodie":
    for cy,r in ((32,13),(72,11),(101,7)):
     cross(d,33,cy,r,BRIGHT,(29,30,33))
   elif style=="jacket":
    if face in ('f','l','r'):
     cross(d,32,41,15,SILVER,(27,28,32),True)
     ornament(d,32,83,12,SILVER,(27,28,32),word=False)
    if face=="f":zipper(d,49,103,49,120)
   else:
    for cy,r in ((33,15),(78,11)):
     cross(d,32,cy,r,INK,(217,208,190))
   rib(d,w,118 if not ivory else 119,(24,26,29) if not ivory else (200,190,173),(65,66,69) if not ivory else (156,147,136))
def gothic_pants(key,im,w,h,style):
 d=ImageDraw.Draw(im);dark=(18,19,24);thread=(103,100,98)
 if key.startswith("torso"):
  if key not in ("torso_u","torso_d"):
   d.rectangle((0,0,w*K,96*K),fill=(0,0,0,0));rect(d,(0,97,w,110),(43,43,47))
   seam(d,[(0,97),(w,97)],thread);seam(d,[(0,110),(w,110)])
   for x in range(10,w,29):rect(d,(x,97,x+3,111),(64,61,60))
   if key=="torso_f":
    rect(d,(59,98,69,106),(183,176,158));rect(d,(62,100,66,104),dark)
  elif key=="torso_u":im.paste((0,0,0,0),(0,0,w*K,h*K))
  return
 if not key.endswith(("_f","_b","_l","_r")):return
 seam(d,[(2,0),(3,47),(2,127)],thread);seam(d,[(62,0),(60,44),(62,127)],thread)
 side=key.split('_')[0];face=key.rsplit('_',1)[1]
 if face=="f":
  seam(d,[(1,19),(21,26),(35,6),(49,0)],thread)
  el(d,(20,24,23,27),(168,163,148))
  if style=="denim":
   if side=="left":
    cross(d,35,46,19,SILVER,(31,32,36),True,-7);cross(d,28,97,10,(169,166,159),(30,31,34),True,9)
   else:
    cross(d,32,68,14,SILVER,(31,32,36),True,8)
    for y in (34,38,42):line(d,[(8,y),(25,y+1),(50,y-1)],(105,103,99),.65)
  else:
   # Formal black cargo/slim technical twill; restrained silver trim.
   seam(d,[(31,7),(30,124)],(73,72,73))
   if side=="left":cross(d,36,47,15,SILVER,(33,34,37),True)
   else:zipper(d,16,33,45,38)
 elif face=="b":
  seam(d,[(0,8),(20,13),(63,4)],thread)
  poly(d,[(10,17),(54,17),(52,46),(32,52),(12,46)],(43,42,45))
  seam(d,[(10,17),(54,17),(52,46),(32,52),(12,46),(10,17)],thread)
  dash(d,[(12,20),(51,20),(50,44),(32,49),(14,44),(12,20)],(147,141,132),2.9)
  if style=="denim":cross(d,32,33,10,SILVER,(43,43,47),True)
  else:ornament(d,32,32,12,SILVER,(43,42,45),word=False)
 elif face in ('r','l'):
  if style=="cargo":
   poly(d,[(8,40),(56,40),(56,83),(8,83)],(35,35,39))
   seam(d,[(8,40),(56,40),(56,83),(8,83),(8,40)],thread)
   zipper(d,10,42,54,42);cross(d,32,63,12,SILVER,(36,36,39))
  else:
   cross(d,32,84,12,(173,168,158),(32,32,37),True,-8)
 seam(d,[(0,124),(w,124)],thread)
def make(id,src,base,style,kind):
 sheet=Image.new("RGBA",(585,559))
 for key,(x,y,w,h) in UV.items():
  pic=cloth(src,w,h,base,-4 if key.endswith(("_b","_l","_r")) else 0,kind)
  if style in ('jacket','hoodie','ivory'):top_shirt(key,pic,w,h,style)
  else:gothic_pants(key,pic,w,h,style)
  # Roblox's islands have a two-pixel gutter. Extrude each actual island edge one pixel
  # into its own gutter to suppress pale/transparent shoulder seams at filtered UV boundaries.
  face=pic.resize((w,h),Image.Resampling.LANCZOS)
  padded=np.pad(np.asarray(face),((1,1),(1,1),(0,0)),mode='edge')
  sheet.paste(Image.fromarray(padded,'RGBA'),(x-1,y-1))
 sheet.save(OUT/(id+'.png'),optimize=True)
 return sheet
spec=[
("relic_knit","Fabric036",(34,35,40),"hoodie","woven"),
("relic_jacket","Leather031",(43,44,50),"jacket","leather"),
("relic_ivory","Fabric036",(221,211,193),"ivory","woven"),
("relic_jeans","Fabric069",(48,49,54),"denim","denim"),
("relic_trouser","Fabric077",(43,43,48),"cargo","woven"),
]
ims=[make(*sp) for sp in spec]
contact=Image.new('RGB',(3*585,2*559),(145,143,141))
for i,im in enumerate(ims):contact.paste(im,(i%3*585,i//3*559),im)
if args.contact: contact.save(args.contact)
