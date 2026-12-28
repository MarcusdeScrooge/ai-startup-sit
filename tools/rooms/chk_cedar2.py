import sys; sys.path.insert(0,'/home/claude/rooms'); from reach import *
def lv(y,start,box,pts):
    d,B,g=grid('cedar2',y0=y+1.7,y1=y+5.0,box=box); D=flood(B,g,start); print('level',y,int((D>=0).sum()*g[2]**2),{k:round(dist(D,g,p),1) for k,p in pts.items()})
lv(0,(1,22),(-32,-34,46,30),dict(hall=(1,8),sofa=(-21,-3),table=(0,-8),kitchen=(12,-13),wc=(-6,12),cinema=(-22,6),passage=(16.2,4),garage=(31,8),lift=(22,-9),stairfoot=(11,15),garden=(-6,-25),car=(31,-2)))
lv(13.8,(11,-10.6),(-32,-19,46,18),dict(gallery=(2,-12),master=(-20,-1),bath=(-24,12),dressing=(-14,12),bed2=(0,14),bath2=(-4,0),terrace=(24,4),corridor=(5,8)))
