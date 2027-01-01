import sys; sys.path.insert(0,'/home/claude/rooms'); from reach import *
for n in sys.argv[1:]:
    print(n); box=(-32,-56,32,38)
    for y,start,pts in ((0,(8.6,26),dict(hall=(8,8),garage=(-15,2),bench=(-15,-18),kitchen=(13,-9),table=(-1,-9),fridge=(23,-18),garden=(6,-26),lounger=(-18,-46),foot=(19.6,18),wall=(20,-20))),(14,(20,-10),dict(salon=(-8,2),hearth=(-24,10),piano=(0,4),bedroom=(-6,-12),mirror=(-24,-17),bath=(8,-10),books=(20,-17),front=(19,18),stair=(24.9,18))),(27.6,(18,12.6),dict(tub=(-12,-14),sofa=(-8,11),scope=(12,13),green=(0,-16),cabin=(24.6,-10)))):
        d,B,g=grid(n,y0=y+1.7,y1=y+5.0,box=box); D=flood(B,g,start); print(' level',y,int((D>=0).sum()*g[2]**2),{k:round(dist(D,g,p),1) for k,p in pts.items()})
