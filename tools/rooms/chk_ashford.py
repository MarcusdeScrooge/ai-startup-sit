import sys; sys.path.insert(0,'/home/claude/rooms'); from reach import *
def lv(y,start,box,pts):
    d,B,g=grid('ashford',y0=y+1.7,y1=y+5.0,box=box); D=flood(B,g,start); print('level',y,int((D>=0).sum()*g[2]**2),{k:round(dist(D,g,p),1) for k,p in pts.items()})
lv(0,(0,-4),(-40,-47,60,16),dict(portico=(0,6),library=(-27,-4),bookdoor=(-31,-16.4),hidden=(-31,-23),vault=(-34,-23),dining=(-30,-31),music=(26,-9),hearth=(26,-15),garden=(46,-19),kitchen=(26,-30),sink=(31,-41.5),passage=(8,-41),service=(18,-43),doorgarden=(0,-43)))
lv(15,(10.5,-14),(-40,-47,40,10),dict(left=(-10.5,-14),front=(0,-3),balcony=(0,4),master=(-26,-8),bed=(-20.6,-15),bath=(-32,-30),tub=(-31,-36),dressing=(-24,-24),dress2=(-20,-44),guest=(20,-7),billiard=(18,-20),screen=(26,-41),hearth=(33,-28)))
lv(-15,(0,30),(-29,-42,29,57),dict(tunnel=(0,50),stairfoot=(18,-17),bench=(-17,-15),lift=(-25,-15.8),car1=(18.4,-9.5),car8=(-18.4,29.8)))
lv(7.5,(0,-38),(-14,-46,14,-34),dict(l=(-10,-38),r=(10,-38)))
