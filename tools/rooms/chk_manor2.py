import sys; sys.path.insert(0,'/home/claude/rooms'); from reach import *
def lv(y,start,box,pts):
    d,B,g=grid('manor2',y0=y+1.7,y1=y+5.0,box=box); D=flood(B,g,start); print('level',y,int((D>=0).sum()*g[2]**2),{k:round(dist(D,g,p),1) for k,p in pts.items()})
lv(0,(0,30),(-28,-34,48,32),dict(hall=(-3,8),living=(-16,4),study=(-20,-6),desk=(-17,-14),dining=(10,13),kitchen=(12,-14),sink=(20,-14.4),wc=(-3,-15.6),garage=(35,8),lift=(30,-5.4),garden=(0,-28),stair=(3.8,11.6),back=(3,-15.6),car1=(31,2)))
lv(14.2,(3.8,-14.4),(-28,-19,28,26),dict(gallery=(-3,-4),master=(-16,10),bath=(-20,-9),bath2=(-10,-7),bed2=(14,10),bed3=(14,-10),balcony=(0,20),front=(0,13)))
