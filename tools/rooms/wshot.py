import sys; sys.argv=['x']; sys.path[:0]=['/home/claude/rooms','/home/claude/ai-startup-sit/tools/cars','/home/claude/tools','/home/claude/ai-startup-sit/tools/guns']
from props import *
from wskin import ref
TW=np.array([[0,1,0],[1,0,0],[0,0,-1.]])
out=[]
for n,bg in (('cavalier','10251f'),('gmt_gold','2a1c10'),('vertige','1c1014'),('frost','1a2430')):
    r=Room('w_'+n); O=Frame(); s=ref(n,6.,True)
    r.thing(s,O.at(0,-3,0),99999,dens=2.2,crease=35); r.flat(O.at(0,0,-4.),26,20,'poly',bg); 
    r.panel(Frame((-7,7,7),look((0,0,0),(-1,1,1)).R@RY(pi) if False else look((0,0,0),(7,-7,-7)).R),5,5,'fff4e4',9,show=False); r.panel(Frame((8,1,5),look((0,0,0),(-8,-1,-5)).R),2,7,'dfe8ff',6,show=False); r.panel(Frame((0,-8,5),look((0,0,0),(0,8,-5)).R),9,2,'ffe8d0',2.5,show=False)
    r.bake(dens=70,pages=4,rays=64,bounces=2,mul=2); im=r.view((1.2,.6,13),(0.1,.1,1),34,1300,860); out.append(im); cv2.imwrite(f'/home/claude/rooms/watch_{n}.png',im[...,::-1])
