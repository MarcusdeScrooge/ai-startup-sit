import sys; sys.path.insert(0,'/home/claude/rooms'); from reach import *
box=(-48,-50,48,36)
for y,start,pts in ((0,(9.6,26),dict(hall=(10,14),gallery=(-20,8),gdoor=(-16.4,4.6),living=(26,-22),kitchen=(27,17),table=(35,2),stairfoot=(42.6,21),court=(-10,-10),deck=(0,-46),pool=(9,-20),fire=(6,-42),starcar=(-24,-26))),(14,(42.6,-7),dict(master=(20,-20),balcony=(30,-34),bed2=(25,17),bath=(26,2),lounge=(0,8),terrace=(-22,0),tub=(-38,-20),scope=(-20,-23)))):
    d,B,g=grid('dunehouse',y0=y+1.7,y1=y+5.0,box=box); D=flood(B,g,start); print('level',y,int((D>=0).sum()*g[2]**2),{k:round(dist(D,g,p),1) for k,p in pts.items()})
d,B,g=grid('dunehouse',y0=1.7,y1=5.0,box=(-46,-29.9,46,21.4)); D=flood(B,g,(9.6,16)); print('indoors',{k:round(dist(D,g,p),1) for k,p in dict(gallery=(-20,8),car=(-22,-26),bench=(-39,17),living=(26,-22),foot=(42.6,20)).items()})
