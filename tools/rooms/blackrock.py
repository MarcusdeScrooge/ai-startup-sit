"""BLACKROCK (R104, module Jail): the cell block of the prison on its island: six open cells and a gallery with six more, tables, a workshop with a press for
number plates and washing machines, the guard's glass box, bail window. z+ looks at the yard. Light of tubes is computed, the outside under an even sky.
python3 blackrock.py [--quick]"""
import sys; quick='--quick' in sys.argv; sys.argv=['x']; sys.path[:0]=['/home/claude/rooms','/home/claude/ai-startup-sit/tools/cars','/home/claude/tools','/home/claude/ai-startup-sit/tools/guns']
from props import *
r=Room('jail_block',eye=(0,9,0)); O=Frame(); UPZ=lambda F:Frame(F.p,F.R@RX(-pi/2))
CON='ph:Concrete034:14:0:.35'; PAN='ph:Concrete031:12:0:.35'; EPX='ph:Concrete012:16:0:.3'; STL='ph:Metal009:5:0:.25'; TIL='ph:Tiles132A:5:0:.3'
W,D,H=84.,36.,20.; X,Z=W/2,D/2; BAR='2a2d31'; OLV='6f7a63'; CRM='c9c4b2'; ORG='d9722c'
# ---- shell
r.flat(UP(O.at(0,.3,0)),W-1,D-1,'poly','7d7f7c',tex=EPX,dens=.8); r.flat(UP(O.at(0,.32,6.8)),W-2,.3,'poly','e0b13a',dens=.5); r.flat(UP(O.at(0,.32,-6.9)),W-2,.3,'poly','e0b13a',dens=.5)
def two(F,w,h,lo,hi,dens=.6): r.flat(F.at(0,3.,0),w,6.,'poly',lo,tex=PAN,dens=dens); r.flat(F.at(0,6.+(h-6)/2,0),w,h-6,'poly',hi,tex=PAN,dens=dens); r.block(F.at(0,6.,.03),w,.16,.06,'poly','3c4038',skip='kb',dens=.4)
two(O.at(0,.3,-Z+.5),W,H,OLV,CRM); two(Frame((-X+.5,.3,0),RY(pi/2)),D,H,OLV,CRM); two(Frame((X-.5,.3,0),RY(-pi/2)),D,H,OLV,CRM)
F_=Frame((0,.3,Z-.5),RY(pi)); two(F_.at(-(X+4.5)/2,0,0),X-4.5,H,OLV,CRM); two(F_.at((X+4.5)/2,0,0),X-4.5,H,OLV,CRM); r.flat(F_.at(0,9.5+(H-9.5)/2,0),9,H-9.5,'poly',CRM,tex=PAN,dens=.5)
r.flat(DN(O.at(0,.3+H,0)),W,D,'poly','6d6f6a',tex=CON,dens=.3)
G='74787c'
def out(F,w,h): r.flat(F.at(0,h/2,0),w,h,'poly',G,tex=CON,dens=.45); [r.block(F.at(x,h/2,.12),.9,h,.3,'poly','63676b',tex=CON,skip='kbt',dens=.35) for x in np.arange(-w/2+3.5,w/2-3,7.)]
out(Frame((0,.0,-Z-.1),RY(pi)),W,H+1.6); out(Frame((-X-.1,0,0),RY(-pi/2)),D,H+1.6); out(Frame((X+.1,0,0),RY(pi/2)),D,H+1.6); out(O.at(-(X+4.5)/2,0,Z+.1),X-4.5,H+1.6); out(O.at((X+4.5)/2,0,Z+.1),X-4.5,H+1.6); r.flat(O.at(0,9.8+(H-8.2)/2,Z+.1),9,H-8.2,'poly',G,tex=CON,dens=.45)
r.flat(UP(O.at(0,H+1.6,0)),W+.2,D+.2,'poly','55585b',tex=CON,dens=.25); [r.block(F,L,1.2,.8,'poly','4b4f53',dens=.4) for F,L in ((O.at(0,H+1.9,Z+.2),W+1.4),(O.at(0,H+1.9,-Z-.2),W+1.4),(O.at(-X-.2,H+1.9,0,RY(pi/2)),D+1.4),(O.at(X+.2,H+1.9,0,RY(pi/2)),D+1.4))]
def slit(F,w=1.5,h=5.): r.flat(F.at(0,0,.36),w,h,'poly','0d1216',dens=.8); r.block(F.at(0,h/2+.25,.4),w+.8,.4,.5,'poly','5a5e62',skip='k'); r.block(F.at(0,-h/2-.25,.45),w+1.,.4,.7,'poly','5a5e62',skip='k'); [r.block(F.at(u,0,.5),.12,h,.12,'steel',BAR,skip='tb',dens=.7) for u in (-.4,0,.4)]
for x in (-38,-31,-24,-17,-10,10,17,24,31,38): slit(O.at(x,14.6,Z+.1)); slit(Frame((x,14.6,-Z-.1),RY(pi)))
for z in (-11,-3.5,4,11.5): slit(Frame((-X-.1,14.6,z),RY(-pi/2))); slit(Frame((X+.1,14.6,z),RY(pi/2)))
r.block(O.at(0,12.2,Z+.7),30,4.2,.8,'steel','15171a',skip='k',tex=STL,dens=.6); r.letters(O.at(0,10.9,Z+1.1),'BLACKROCK','Oswald:bold',2.7,.22,'poly','e9e4d6',dens=1.)
for s in (-1,1): r.block(O.at(s*5.1,4.9,Z+.3),1.2,9.8,1.2,'steel','3a3e43',tex=STL,dens=.7)
r.block(O.at(0,9.9,Z+.3),11.4,1.,1.2,'steel','3a3e43',tex=STL,dens=.7); r.panel(DN(O.at(0,9.3,Z+.4)),7,.5,'ffe2b0',2.)
# ---- bars
def bars(F,w,h,gap=None,step=.62): # gap: (x0,x1) stays open
    n=int(w/step)
    for i in range(n+1):
        x=-w/2+w*i/n
        if gap and gap[0]<x<gap[1]: continue
        r.tube([F([x,0,0]),F([x,h,0])],.075,'steel',BAR,n=6,dens=.5)
    for y in (.15,h*.5,h-.1):
        if gap: a,b=gap; [r.block(F.at((u+v)/2,y,0),v-u,.18,.16,'steel',BAR,dens=.5) for u,v in ((-w/2,a),(b,w/2)) if v-u>.05]
        else: r.block(F.at(0,y,0),w,.18,.16,'steel',BAR,dens=.5)
def bunk(F): # along x, two high
    for y in (1.5,5.0): r.box(F.at(0,y,0),6.2,.22,2.5,.04,'steel','55606a',tex=STL,dens=.8); r.box(F.at(0,y+.32,0),6.,.45,2.35,.12,'poly','8f9aa3',tex='ph:Fabric066:1.5:0:0',dens=1.); r.box(F.at(-2.4,y+.68,0),1.1,.36,1.7,.12,'poly','e8e5da',tex='ph:Fabric066:1:0:0',dens=1.1); r.box(F.at(1.3,y+.58,0),3.,.16,2.4,.05,'poly','5a6470',tex='ph:Fabric066:1:0:0',dens=1.)
    for x in (-3.05,3.05): [r.block(F.at(x,3.4,z),.16,6.8,.16,'steel','55606a',dens=.6) for z in (-1.15,1.15)]
    r.solid(F.at(0,1.,0),6.2,2.,2.5)
def toilet(F): r.lathe(UPZ(F),[(.42,0),(.4,.5),(.62,1.),(.7,1.35),(.62,1.4),(.45,1.2),(0,1.05)],'steel','aab0b5',n=18,dens=1.1); r.box(F.at(0,1.7,-.75),1.5,1.6,.5,.06,'steel','9aa0a6',tex=STL,dens=1.); r.box(F.at(0,3.1,-.7),1.6,.3,.9,.08,'steel','b4babf',dens=1.1)
C0=-X+9.; cw=9.
for i in range(6):
    x=C0+cw*(i+.5)
    for s in ((0,1) if i==5 else (0,)): r.block(O.at(C0+cw*(i+s),.3+4.6,-Z+5.6),.6,9.2,10.2,'poly',CRM,tex=PAN,skip='bt',dens=.6); r.solid(O.at(C0+cw*(i+s),.3+4.6,-Z+5.6),.6,9.2,10.2)
    bars(O.at(x,.3,-Z+10.6),cw-.6,9.1,(-1.6,1.8)); DR=Frame((x+1.8,.3,-Z+10.75),RY(-1.35)); bars(DR.at(1.7,0,0),3.3,9.)
    r.solid(O.at(x-2.9,4.6,-Z+10.6),2.6,9,.3); r.solid(O.at(x+3.,4.6,-Z+10.6),2.4,9,.3)
    bunk(O.at(x-.9,.3,-Z+2.2)); toilet(O.at(x+3.3,.3,-Z+1.7)); r.panel(DN(O.at(x,9.35,-Z+6)),2.6,.4,'fff1d8',7.)
    if i==1: [r.block(O.at(x-3+k*.18+(k//5)*.25,5.6,-Z+.56),.05,.7,.03,'poly','4a4a44',dens=1.4) for k in range(23)]
    if i==4: r.flat(O.at(x+1.2,5.8,-Z+.56),1.9,2.6,'poly','d9cba8',tex=image(words(190,260,'d9cba8',[('LIBERTY',95,40,34,'8a2a1c','Oswald:bold'),('BAY',95,84,34,'8a2a1c','Oswald:bold'),('1969',95,220,26,'4a4a44','Oswald:bold')])),dens=2.2)
    r.mark(f'cell{i+1}',(x,3.4,-Z+7.2),0)
r.mark('tunnel',(C0+cw*5.5+1.4,.5,-Z+4.8),0); TN=UP(O.at(C0+cw*5.5+1.4,.335,-Z+4.8)); r.flat(TN,2.6,2.6,'poly','6a6c69',tex=TIL,dens=1.2); [r.block(TN.at(a,b,.0),w_,h_,.03,'poly','3e403d',dens=.8) for a,b,w_,h_ in ((0,1.3,2.7,.09),(0,-1.3,2.7,.09),(1.3,0,.09,2.7),(-1.3,0,.09,2.7))]
# ---- the gallery: slab, rail, six steel doors with numbers
r.block(O.at(C0+cw*3,9.7,-Z+7.9),cw*6+1,.7,7.4,'poly','8a8c86',tex=CON,dens=.5); r.solid(O.at(C0+cw*3,9.7,-Z+7.9),cw*6+1,.7,7.4); r.block(O.at(C0+cw*3,14.6,-Z+4.4),cw*6+1,9.2,.5,'poly',CRM,tex=PAN,dens=.5,skip='kbt')
for y in (11.3,12.4,13.4): r.block(O.at(C0+cw*3,y,-Z+11.4),cw*6+1,.14,.14,'steel','c2a53a',dens=.5)
for i in range(13): r.block(O.at(C0+cw*6*i/12,11.8,-Z+11.4),.18,3.4,.18,'steel','c2a53a',dens=.5)
for i in range(6): x=C0+cw*(i+.5); F=O.at(x,10.05,-Z+4.7); r.box(F.at(0,3.6,.1),3.4,7.2,.3,.05,'steel','6d8a94',tex=STL,skip='k',dens=.8); r.flat(F.at(0,5.4,.28),1.1,.5,'poly','10161a',dens=.9); r.letters(F.at(0,7.7,.06),str(7+i),'Oswald:bold',1.1,.04,'poly','3c4038',dens=1.); r.block(F.at(1.2,3.4,.32),.2,.7,.2,'steel','d5dade',dens=1.)
for i in range(6): r.letters(O.at(C0+cw*(i+.5),8.35,-Z+10.72),str(1+i),'Oswald:bold',.8,.05,'poly','e0b13a',dens=1.)
# ---- tables with their round seats
for x in (-24,-11,2):
    T=O.at(x,.3,2.); r.box(T.at(0,2.75,0),7.4,.24,2.9,.06,'steel','a3aab0',tex=STL,dens=1.); [r.block(T.at(s*2.4,1.4,0),.5,2.7,.5,'steel','60666c',dens=.7) for s in (-1,1)]; r.solid(T.at(0,1.5,0),7.4,3.,2.9)
    for u in (-2.4,0,2.4):
        for s in (-1,1): r.lathe(UPZ(T.at(u,0,s*2.5)),[(.16,.0),(.16,1.6),(.85,1.62),(.85,1.8),(0,1.82)],'steel','8a9197',n=16,dens=.8); r.solid(T.at(u,.9,s*2.5),1.4,1.8,1.4)
    [r.box(T.at(u,2.95,v),1.5,.12,1.05,.04,'poly',c,dens=1.2) for u,v,c in ((-2.2,.6,'d98a4a'),(.3,-.7,'d98a4a'),(2.3,.5,'5a7f9a'))]
# ---- the guard's box and the bail window at the left end
B=O.at(-X+5.,.3,8.2); r.block(B.at(0,1.7,0),8.6,3.4,8.6,'poly','4a525a',tex=PAN,dens=.6); r.block(B.at(0,9.4,0),9.2,.7,9.2,'poly','3a4148',dens=.5); [r.block(B.at(a*4.1,6.2,b*4.1),.4,5.8,.4,'steel','2a2f35',dens=.5) for a in (-1,1) for b in (-1,1)]
r.pane(B.at(0,6.2,-4.2),8.,5.6,.1,'9fd0dc',.75); r.pane(B.at(4.2,6.2,0,RY(pi/2)),8.,5.6,.1,'9fd0dc',.75); r.solid(B.at(0,5.,0),8.8,10,8.8); r.panel(DN(B.at(0,9.,0)),3,3,'e8f2ff',4.)
r.box(B.at(4.35,3.55,0),.9,.2,5.,.05,'steel','c9cfd6',dens=1.); r.letters(Frame(B([4.36,2.1,0]),RY(pi/2)),'ЗАЛОГ','Oswald:bold',1.1,.06,'poly','e0b13a',dens=1.2); r.mark('bail',(-X+12.4,3.4,8.2),pi/2)
# ---- workshop: the press for number plates, shelves with plates, three washing machines, baskets
WX=X-13.; r.block(O.at(X-22.6,.3+4.6,-Z+5.6),.6,9.2,10.2,'poly',CRM,tex=PAN,skip='b',dens=.6); r.solid(O.at(X-22.6,.3+4.6,-Z+5.6),.6,9.2,10.2); r.letters(O.at(WX+1,12.2,-Z+.56),'МАСТЕРСКАЯ','Oswald:bold',1.7,.08,'poly','3c4038',dens=1.)
P=O.at(WX-3.,.3,-Z+3.6); r.box(P.at(0,1.6,0),5.2,3.2,3.6,.1,'steel','3f6b52',tex=STL,dens=1.); r.box(P.at(0,5.9,-.9),5.2,5.4,1.8,.1,'steel','3f6b52',tex=STL,dens=1.); r.box(P.at(0,7.6,.6),3.4,1.9,2.6,.1,'steel','335843',tex=STL,dens=1.); r.lathe(UPZ(P.at(0,4.9,.7)),[(.45,0),(.45,1.8)],'steel','d5dade',n=16,dens=1.); r.box(P.at(0,4.7,.7),2.4,.4,1.6,.05,'steel','b8bec4',dens=1.); r.box(P.at(0,3.3,.7),3.,.2,2.,.04,'steel','8d9298',dens=1.1); [r.lathe(P.at(x,5.4,.05),[(0,.1),(.24,.1),(.24,0)],'poly',c,n=12,dens=1.2) for x,c in ((-1.9,'d9372a'),(-1.2,'e0b13a'),(1.9,'3aa35a'))]; r.solid(P.at(0,4.,0),5.2,8,3.6); r.mark('press',(WX-3.,3.4,-Z+8.2),pi)
def plate(F,t,c='f2f0e6',i='1f3f8f'): r.flat(F,1.7,.9,'poly',c,tex=image(words(170,90,c,[(t,85,48,46,i,'Oswald:bold')])),dens=2.)
SHL=O.at(WX+4.6,.3,-Z+1.6); [r.block(SHL.at(0,y,0),6.4,.16,1.8,'steel','8d9298',dens=.8) for y in (1.2,3.4,5.6,7.8)]; [r.block(SHL.at(s*3.1,4,z),.16,8,.16,'steel','60666c',dens=.6) for s in (-1,1) for z in (-.8,.8)]; r.solid(SHL.at(0,4,0),6.4,8,1.8)
q=np.random.default_rng(4)
for y in (1.2,3.4,5.6,7.8):
    for k in range(3): plate(SHL.at(-2.1+k*2.1,y+.6,.5,RX(-.18)),'%s%s %d'%(chr(65+q.integers(0,26)),chr(65+q.integers(0,26)),q.integers(100,999)),*(('f2f0e6','1f3f8f'),('f0c33c','1a1a1a'))[int(q.integers(0,2))])
for k in range(3):
    M=O.at(X-2.6,.3,-Z+13.+k*4.4,RY(-pi/2)); r.box(M.at(0,2.1,0),3.9,4.2,3.6,.14,'steel','c9ced2',tex=STL,dens=.9); r.lathe(M.at(0,2.1,1.8),[(1.25,0),(1.25,.16),(.98,.2),(.95,.04)],'steel','8d9298',n=24,dens=1.); r.lathe(M.at(0,2.1,1.84),[(0,.0),(.95,.0)],'poly','1d2b33',n=24,dens=1.); r.box(M.at(0,3.8,1.82),3.2,.5,.1,.03,'poly','2a3036',dens=1.); r.solid(M.at(0,2.1,0),3.9,4.2,3.6)
r.mark('wash',(X-7.6,3.4,-Z+17.4),-pi/2)
for x,z in ((X-9.,9.5),(X-14.,12.5)): F=O.at(x,.3,z); r.box(F.at(0,1.5,0),3.,2.4,2.2,.1,'poly','d9722c',dens=.9); r.box(F.at(0,2.85,0),2.7,.7,1.9,.3,'poly','e9e6dc',tex='ph:Fabric066:1:0:0',dens=1.); r.solid(F.at(0,1.5,0),3,3,2.2)
SF=O.at(X-20.,.3,12.2); [r.block(SF.at(0,y,0),6.,.16,2.,'steel','8d9298',dens=.8) for y in (1.4,3.6,5.8)]; [r.box(SF.at(-2+k*2.,y+.45,0),1.6,.7,1.5,.12,'poly',('d9722c','e9e6dc','d9722c')[(k+int(y))%3],tex='ph:Fabric066:1:0:0',dens=1.) for y in (1.4,3.6,5.8) for k in range(3)]; r.solid(SF.at(0,3,0),6,6,2.); r.mark('shelf',(X-20.,3.4,8.6),0)
# ---- light: tubes over the hall
for x in np.linspace(-X+10,X-8,7): r.panel(DN(O.at(x,.3+H-.6,3)),1.,14,'fff3dc',7.); r.block(O.at(x,.3+H-.45,3),1.6,.3,15,'steel','40444a',skip='b',dens=.4)
r.panel(DN(O.at(WX,.3+H-.6,-8)),12,1.,'fff3dc',7.)
for p,rg,b in (((-28,13,3),34,.8),((-8,13,3),34,.8),((14,13,3),34,.8),((32,13,0),32,.8)): r.bulb(p,'fff0d8',rg,b)
r.bulb((0,13,Z+7),'ffd9a0',34,1.,night=True); r.mark('gate',(0,3.4,Z+6),0); r.mark('hall',(8,3.4,8),0)
r.solid(O.at(0,-.1,0),W+1,.8,D+1); r.solid(O.at(0,H/2,-Z),W,H,1.); r.solid(O.at(-X,H/2,0),1.,H,D); r.solid(O.at(X,H/2,0),1.,H,D); r.solid(O.at(-(X+4.5)/2,H/2,Z),X-4.5,H,1.); r.solid(O.at((X+4.5)/2,H/2,Z),X-4.5,H,1.); r.solid(O.at(0,9.7+(H-9.7)/2,Z),9,H-9.7,1.); r.solid(O.at(0,H+1.,0),W+1,1.2,D+1)
r.sky=(1.0,1.0,1.02); plain=lambda x:np.clip(np.maximum(x,0)**(1/2.2),0,1)
r.bake(dens=7 if quick else 12,pages=5 if quick else 8,rays=36 if quick else 140,bounces=1 if quick else 2,expo=1.15,tone=plain); r.out()
V=[r.view(a,b,f,960,540) for a,b,f in (((26,20,70),(0,8,10),62),((20,8,12),(-20,5,-8),84),((-30,7,-1),(20,5,-8),84),((14,7,6),(36,4,-12),84))]
cv2.imwrite('/home/claude/work/blackrock.jpg',np.vstack([np.hstack(V[:2]),np.hstack(V[2:])])[...,::-1])
