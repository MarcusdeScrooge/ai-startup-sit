"""Orthographic part-extents + actual RGBA atlas alpha comparison, not a Roblox render.
Usage: python tools/visual/facade_finish_preview.py geometry.json assets/upload/textures/AvenueBays.png output.jpg
"""
import json,sys,itertools,math
from pathlib import Path
from PIL import Image,ImageDraw,ImageFont
from collections import Counter

if len(sys.argv)!=4: raise SystemExit(__doc__)
data=json.loads(Path(sys.argv[1]).read_text());atlas=Image.open(sys.argv[2]).convert('RGBA')
out=Path(sys.argv[3]); W,H=1440,1120
canvas=Image.new('RGB',(W,H),(22,24,28));draw=ImageDraw.Draw(canvas)
fontpath='/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf';large=ImageFont.truetype(fontpath,25);med=ImageFont.truetype(fontpath,18);small=ImageFont.truetype(fontpath,15)
def rgb(c):return ((c>>16)&255,(c>>8)&255,c&255)
def hull(points):
 p=sorted(set(points)); lo=[];hi=[]
 def cross(a,b,c):return (b[0]-a[0])*(c[1]-a[1])-(b[1]-a[1])*(c[0]-a[0])
 for q in p:
  while len(lo)>=2 and cross(lo[-2],lo[-1],q)<=0:lo.pop()
  lo.append(q)
 for q in reversed(p):
  while len(hi)>=2 and cross(hi[-2],hi[-1],q)<=0:hi.pop()
  hi.append(q)
 return lo[:-1]+hi[:-1]
def scene(site,variant,x,y):
 cw,ch=688,208; scene=Image.new('RGBA',(cw,ch),(49,54,60,255)); d=ImageDraw.Draw(scene)
 scale=5.65; origin=(cw/2,ch-34)
 def point(x,y):return (origin[0]+x*scale,origin[1]-y*scale)
 # Context only: upper tower material not modeled in this orthographic facade study.
 d.rectangle((*point(-site['width']/2,25),*point(site['width']/2,0)),fill=(92,91,88,255))
 d.rectangle((0,origin[1],cw,ch),fill=(124,125,124,255))
 parts=site['parts']+[site[variant]]
 for q in sorted(parts,key=lambda q:q['cf'][2],reverse=True):
  if q['name']=='ShellRear':continue
  cf=q['cf'];size=q['size'];verts=[]
  for v in itertools.product(*[(-s/2,s/2) for s in size]):
   x_=cf[0]+sum(cf[3+j]*v[j] for j in range(3));y_=cf[1]+sum(cf[6+j]*v[j] for j in range(3));verts.append(point(x_,y_))
  poly=hull(verts)
  if len(poly)<3:continue
  a=round((1-q.get('alpha',0))*255);overlay=Image.new('RGBA',scene.size);od=ImageDraw.Draw(overlay);od.polygon(poly,fill=(*rgb(q['color']),a));scene.alpha_composite(overlay);d=ImageDraw.Draw(scene)
  if q.get('text'):
   text=q['text'];cx,cy=point(cf[0],cf[1]);f=ImageFont.truetype(fontpath,12 if q['name']!='PriorGenericFascia' else 17)
   d.text((cx,cy),text,font=f,fill=(245,235,213,255),anchor='mm')
 canvas.paste(scene.convert('RGB'),(x,y))
for i,site in enumerate(data['sites']):
 y=55+i*258
 draw.text((20,y-29),site['name']+' / prior duplicated fascia',fill=(237,231,217),font=med)
 draw.text((737,y-29),site['name']+' / neutral cornice, one sign',fill=(237,231,217),font=med)
 scene(site,'old',16,y);scene(site,'new',736,y)
# Actual atlas alpha compositing, flat base material pitch; no synthetic reflection or fake PBR image.
def blend(base,trans,crop=None):
 im=atlas.crop(crop) if crop else atlas.copy()
 al=im.getchannel('A').point(lambda a: round(a*(1-trans)));im.putalpha(al)
 bg=Image.new('RGBA',im.size,(*base,255));bg.alpha_composite(im);return bg.convert('RGB')
def panel(img,x,y,size):
 img=img.resize(size,Image.Resampling.NEAREST);canvas.paste(img,(x,y))
y=582;draw.text((18,y-25),'Existing AvenueBays atlas over representative native glass color (flat alpha composite only)',fill=(237,231,217),font=med)
old=data['glass']['old'];new=data['glass']['new'];arc=data['glass']['arcade']
panel(blend((96,119,134),old,(0,0,512,128)),20,y,(680,170));panel(blend((96,119,134),new,(0,0,512,128)),740,y,(680,170))
draw.text((22,y+176),f'Prior glass: Texture.Transparency {old:.2f} / original alpha preserved',font=small,fill=(190,194,203))
draw.text((742,y+176),f'New glass: Texture.Transparency {new:.2f} / more base material exposed',font=small,fill=(190,194,203))
y=806;draw.text((18,y-25),'Ordinary closed shop arcade: same authored atlas / no fabricated merchandise',fill=(237,231,217),font=med)
panel(blend((90,107,117),0,(0,0,448,64)),20,y,(680,104));panel(blend((90,107,117),arc,(0,0,448,64)),740,y,(680,104))
draw.text((22,y+110),'Prior: Texture.Transparency 0.00',font=small,fill=(190,194,203));draw.text((742,y+110),f'New: Texture.Transparency {arc:.2f}',font=small,fill=(190,194,203))
alpha=Counter(atlas.getchannel('A').tobytes());typ=alpha.most_common(1)[0][0]/255
for trans in (old,new):print(f'Typical window alpha {typ:.3f}: visible base fraction {1-typ*(1-trans):.3f} at Texture.Transparency={trans:.2f}')
draw.text((22,1030),'Exact authored part extents and texture alpha compositing. No simulated Roblox lighting, reflections, sky, camera, or surroundings.',fill=(190,194,203),font=small)
draw.text((22,1053),'No added meshes, textures, lights, shadows, neon or global color grading; two duplicate SurfaceGuis removed.',fill=(190,194,203),font=small)
out.parent.mkdir(parents=True,exist_ok=True);canvas.save(out,quality=94)
