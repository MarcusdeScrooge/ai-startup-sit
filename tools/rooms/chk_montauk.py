import sys; sys.path.insert(0,'/home/claude/rooms'); from reach import *
box=(-104,-50,60,38)
for y,start,pts in ((0,(0,28),dict(hall=(0,10),living=(-4,-3),garage=(-50,8),tunnel=(-28,0),kitchen=(7,-10),table=(14.6,11),stairfoot=(20.5,13),passage=(26,-9),chart=(40,-9),climb=(43.4,-12.4),terrace=(-14,-20),fire=(-6,-23),bench=(-34.6,11))),(13,(20.5,-11.5),dict(master=(-4,0),front=(-4,8),bath=(8,-3),study=(8,9),doorbed=(4,-10))),(72,(44.4,-7.6),dict(gallery=(40,3.8),round=(28,-9),back=(40,-21),scope=(39,2.6),lens=(40,-5.6)))):
    d,B,g=grid('montauk',y0=y+1.7,y1=y+5.0,box=box); D=flood(B,g,start); print('level',y,int((D>=0).sum()*g[2]**2),{k:round(dist(D,g,p),1) for k,p in pts.items()})
d,B,g=grid('montauk',y0=1.7,y1=5.0,box=(-77,-24,52,14.4)); D=flood(B,g,(0,10)); print('indoors',{k:round(dist(D,g,p),1) for k,p in dict(garage=(-50,8),tunnel=(-28,0),lift=(-33.6,5.4),chart=(40,-9),climb=(43.4,-12.4),foot=(20.5,13.4)).items()})
