import sys; sys.argv=['x']; sys.path[:0]=['/home/claude/rooms','/home/claude/ai-startup-sit/tools/cars','/home/claude/tools','/home/claude/ai-startup-sit/tools/guns']
from props import *
TW=np.array([[0,1,0],[1,0,0],[0,0,-1.]])
out=[]
for n,bg in (('marine','12262b'),('meridian','2a1416')):
    r=Room('w_'+n); O=Frame(); s=Skin(f'/home/claude/assets-wt/assets/upload/models/fashion_watch_{n}.glb',turn=TW,height=6.,drop=('crystal','Sapphire','REF'),toward={k:(0,0,-1) for k in ('dial','teal','lume')} if n=='marine' else None)
    r.thing(s,O.at(0,-3,0),99999,dens=2.2,crease=35); r.flat(O.at(0,0,-4.),26,20,'poly',bg); 
    r.panel(Frame((-7,7,7),look((0,0,0),(-1,1,1)).R@RY(pi) if False else look((0,0,0),(7,-7,-7)).R),5,5,'fff4e4',9,show=False); r.panel(Frame((8,1,5),look((0,0,0),(-8,-1,-5)).R),2,7,'dfe8ff',6,show=False); r.panel(Frame((0,-8,5),look((0,0,0),(0,8,-5)).R),9,2,'ffe8d0',2.5,show=False)
    r.bake(dens=70,pages=4,rays=64,bounces=2,mul=2); im=r.view((1.2,.6,13),(0.1,.1,1),34,1300,860); out.append(im); cv2.imwrite(f'/home/claude/rooms/watch_{n}.png',im[...,::-1])
