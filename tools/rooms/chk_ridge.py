import sys; sys.path.insert(0,'/home/claude/rooms'); from reach import *
box=(-46,-24,46,38)
for y,start,pts in ((0,(35,26),dict(garage=(-10,5),hall=(31,0),gdoor=(24,-12),lift=(-41,2),stairfoot=(40,16),car3=(-12,8))),(14,(39,-15),dict(great=(-14,8),kitchen=(-16,-18),dining=(-2,-8),lounge=(17,8),study=(17,-8),wc=(31,-18),terrace=(0,17),pool=(-28,8),front=(30,18),foot2=(40,16))),(27.4,(39,-14),dict(master=(6,-5),bed2=(17,6),bath=(0,-14),library=(16,-14),roof=(-12,-14),front=(31,14)))):
    d,B,g=grid('ridge',y0=y+1.7,y1=y+5.0,box=box); D=flood(B,g,start); print('level',y,int((D>=0).sum()*g[2]**2),{k:round(dist(D,g,p),1) for k,p in pts.items()})
