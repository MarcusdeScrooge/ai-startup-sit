-- R154. THE ISLAND. Until now the city was a square with districts stuck to its sides and water between them. Here lies the land that makes
-- one island of them: a coast line drawn by hand (Land.COAST), smoothed, with the harbour in the south-west, the East River that runs up
-- between the city and the airport and ends north of the causeway, a bay with the jet skis and a lagoon behind the hotels.
-- The ground is a formula (Land.ground), as in the hills: the server pours the shores as terrain and covers the inside with a few big plain
-- parts, the car's world asks the same function, nothing is stored or sent twice. Streets are ordinary streets for the traffic; the parkway
-- is a road along a curve (Land.PATHS). The view on the player's device: module LandView.
local Land={}
local C,V=CFrame.new,Vector3.new
local M=Enum.Material
local pi,sin,cos,abs,min,max,floor,ceil,clamp,sqrt=math.pi,math.sin,math.cos,math.abs,math.min,math.max,math.floor,math.ceil,math.clamp,math.sqrt
Land.ASSET=71661897141536 -- roads and squares of wood (tools/land/mesh.py)
Land.DECK=100596691738654 -- HARBOR EXPRESSWAY (tools/highway/mesh.py)
Land.TOP=-.3 -- the level lawn; roads lie at 0
Land.SEA=-6
Land.BANK=74 -- how wide a shore is
Land.OCEAN={-6200,-5504,8200,6016}
-- clockwise, seen from above with the north up; where the line runs under a district (its own quay stands there) it only closes the figure
Land.COAST={
    {-2200,-4400},{-1100,-4420},{0,-4410},{1100,-4420},{2100,-4400},{2650,-4270},{3180,-3960},{3700,-3760},{4170,-3330},{4560,-3080},{4900,-2640},{5420,-2380},{5820,-1960},{6090,-1420},{6500,-1040},{6640,-560},{6620,-120},{6860,300},{7080,800},{7190,1400},{7170,2100},{7210,2800},{7160,3500},{6980,3950},{6600,4150},{6000,4180},{5400,4230},{4800,4200},{4300,4170},{3960,4080},{3740,3840},{3600,3400},{3540,2900},{3500,2400},{3450,2050},{3440,1880},
    {3600,1840},{3900,1800},{4200,1770},{4360,1690},{4420,1560},{4900,1550},{5500,1550},{5740,1500},{5830,1360},{5740,1210},{5560,1130},{5440,1040},{4900,1020},{4200,1020},{3600,1020},{3530,980},{3520,800},{3530,600},{3700,570},{4500,575},{5300,575},{5560,560},{5650,500},{5610,410},{5450,372},{4900,350},{4300,362},{3800,340},{3440,352},{3230,318},{3060,296},{2920,280},
    {2860,400},{2850,1500},{2850,3000},{2850,3960},{2990,4070},{3070,4240},{3020,4470},{2830,4690},{2470,4880},{1960,5010},{1300,5085},{600,5150},{0,5165},{-600,5140},{-1300,5080},{-1950,5010},{-2470,4880},{-2830,4690},{-3010,4490},{-3080,4230},{-3040,3950},{-2960,3740},{-2850,3560},{-2850,3000},{-2850,2150},{-2920,1950},{-3100,1920},{-3330,1925},{-3425,1990},{-3440,2300},{-3440,2900},{-3470,3090},
    {-3560,3200},{-3850,3270},{-4180,3260},{-4460,3230},{-4640,3080},{-4720,2750},{-4740,2200},{-4710,1600},{-4760,1000},{-4720,400},{-4740,-100},{-4650,-560},{-4480,-960},{-4430,-1420},{-4300,-1900},{-4120,-2260},{-4060,-2680},{-3820,-3060},{-3500,-3300},{-3280,-3640},{-2960,-3900},{-2640,-4180}}
-- whose ground is its own: x0,z0,x1,z1 (all of them on the grid of four studs)
Land.OWN={{-2936,-1572,2936,4520},{-2320,-4460,2320,-1572},{-3400,988,-2936,1964},{-4520,860,-3400,3120},{-4480,40,-3980,468},{-4400,468,-4372,860},{3480,540,5560,1188},{2936,868,3480,932},{4300,1500,6900,3700},{2936,1132,3336,1468}}
local function own(x,z,but) for i=1,#Land.OWN do local q=Land.OWN[i] if i~=but and x>q[1] and x<q[3] and z>q[2] and z<q[4] then return true end end return false end
Land.own=own
local HILLS=2 -- the hills have their own soil, but my streets run on over their level edge
-- ------------------------------------------------------------------------------------------------ the coast: how far a point lies inside (minus: at sea)
local LINE={}
do
    local K=Land.COAST local n=#K
    for i=1,n do local a,b,c,d=K[(i-2)%n+1],K[i],K[i%n+1],K[(i+1)%n+1] local len=sqrt((c[1]-b[1])^2+(c[2]-b[2])^2) local m=max(1,floor(len/60+.5))
        for j=0,m-1 do local t=j/m local p={} for k=1,2 do p[k]=b[k]+.5*t*(c[k]-a[k]+t*(2*a[k]-5*b[k]+4*c[k]-d[k]+t*(3*(b[k]-c[k])+d[k]-a[k]))) end LINE[#LINE+1]=p end end
    Land.LINE=LINE
end
local BIN,FAR=128,130
local bins,sure={},{}
local function key(i,j) return (i+500)*2048+j+500 end
do
    local n=#LINE for i=1,n do local a,b=LINE[i],LINE[i%n+1] local dx,dz=b[1]-a[1],b[2]-a[2] local l=sqrt(dx*dx+dz*dz)
        local s={x=a[1],z=a[2],dx=dx/l,dz=dz/l,len=l} LINE[i].s=s
        for p=floor((min(a[1],b[1])-FAR)/BIN),floor((max(a[1],b[1])+FAR)/BIN) do for q=floor((min(a[2],b[2])-FAR)/BIN),floor((max(a[2],b[2])+FAR)/BIN) do local k=key(p,q) local t=bins[k] if not t then t={} bins[k]=t end t[#t+1]=s end end end
    for i=1,n do LINE[i].s.back=LINE[(i-2)%n+1].s LINE[i].s.on=LINE[i%n+1].s end
end
local function within(x,z) -- the plain test: how often a ray to the east crosses the line
    local hit=false local n=#LINE for i=1,n do local a,b=LINE[i],LINE[i%n+1] if (a[2]>z)~=(b[2]>z) and x<(b[1]-a[1])*(z-a[2])/(b[2]-a[2])+a[1] then hit=not hit end end return hit
end
Land.within=within
function Land.depth(x,z)
    local k=key(floor(x/BIN),floor(z/BIN)) local t=bins[k]
    if not t then local s=sure[k] if s==nil then s=within(x,z) and 999 or -999 sure[k]=s end return s end
    local best,side=1e18,0
    for i=1,#t do local s=t[i] local px,pz=x-s.x,z-s.z local u=px*s.dx+pz*s.dz
        if u<=0 then local d=px*px+pz*pz if d<best then best=d local b=s.back side=(s.dx+b.dx)*pz-(s.dz+b.dz)*px end
        elseif u<s.len then local w=s.dx*pz-s.dz*px local d=w*w if d<best then best=d side=w end end end
    if best>1e17 then return within(x,z) and FAR or -FAR end
    local d=sqrt(best) if side<0 then d=-d end
    return d+9*sin(x*.0171+1.7*sin(z*.0113))+7*sin(z*.0223+1.3*sin(x*.0137+1)) -- no shore is as smooth as a drawn line
end
-- the soil: level inside, a bank or a beach at the shore, then the bottom of the sea
function Land.soil(x,z)
    local d=Land.depth(x,z) if d>=Land.BANK then return Land.TOP,d end
    if d>=0 then local t=d/Land.BANK return Land.SEA+(Land.TOP-Land.SEA)*(t*(1.6-.6*t)),d end
    return max(-26,Land.SEA+d*.17),d
end
-- ------------------------------------------------------------------------------------------------ streets and the parkway
-- x0,z0,x1,z1,name,cars. Straight ones belong to the net of streets (Region) with everything the traffic knows; WALK: pavements on both sides
Land.HALF=17.5
Land.STREETS={
    {-2765,620,-3760,620,"96 STREET",2},{-3760,620,-3760,-1800,"RIVERSIDE AVENUE",5},{-1400,-1800,-3760,-1800,"MAPLE AVENUE",5},{-3428,905,-3428,-1800,"PALISADE AVENUE",6},{-3428,-880,-3760,-880,"INDEPENDENCE LANE",1},
    {1190,-80,5900,-80,"NORTHERN BOULEVARD",10},{3360,-80,3360,-1800,"STEINWAY STREET",4},{4300,-80,4300,-1800,"JUNCTION AVENUE",4},{1400,-1800,5240,-1800,"MAPLE AVENUE",7},{3360,-880,5240,-880,"QUEENS BOULEVARD",4},{5240,-80,5240,-1800,"UTOPIA PARKWAY",3},{5440,900,5900,900,"OCEAN DRIVE",1},{5900,900,5900,-80,"CROSS BAY ROAD",2},
    {3360,-280,5240,-280,"31 AVENUE",1},{3360,-470,4300,-470,"34 AVENUE",1},{3360,-660,5240,-660,"35 AVENUE",1},{3360,-1115,5240,-1115,"43 AVENUE",1},{3360,-1320,5240,-1320,"45 AVENUE",1},{3360,-1525,5240,-1525,"47 AVENUE",1}, -- R157: the inner streets of QUEENS
    -- R158: the streets beside Central Park (module Uptown), from there on to RIVERDALE and QUEENS
    {-2010,0,-2010,-1180,"COLUMBUS AVENUE",3},{-2420,92,-2420,-1800,"AMSTERDAM AVENUE",4},{-2790,-330,-2790,-1180,"WEST END AVENUE",2},{-1510,-698,-3428,-698,"W 79 STREET",4},{-2010,-330,-2790,-330,"W 72 STREET",1},{-2010,-1180,-2790,-1180,"W 110 STREET",1},
    {1840,445,1840,-1115,"THIRD AVENUE",5},{2300,-80,2300,-1115,"SECOND AVENUE",3},{2720,-80,2720,-1115,"YORK AVENUE",2},{1310,-660,3360,-660,"E 79 STREET",4},{1840,-370,2720,-370,"E 72 STREET",1},{1840,-1115,3360,-1115,"E 96 STREET",3},
    {-3120,-1800,-3120,620,"INWOOD AVENUE",4},{3060,-1800,3060,-80,"CRESCENT STREET",3}} -- R160: where the city runs out into the suburbs (module Edge)
Land.PATHS={
    {name="BELT PARKWAY",half=17.5,cars=16,knots={{5900,900,0},{6080,903,0},{6300,918,0},{6540,985,0},{6770,1130,0},{6930,1340,0},{7000,1620,0},{7022,2000,0},{7026,2600,0},{7020,3200,0},{6985,3540,0},{6880,3790,0},{6680,3930,0},{6380,3975,0},{5900,3985,0},{5400,3988,0},{4900,3984,0},{4520,3965,0},{4270,3890,0},{4085,3730,0},{3985,3480,0},{3955,3120,0},{3955,2600,0},{3935,2300,0},{3830,2085,0},{3660,1960,0},{3580,1840,.6},{3560,1740,4},{3560,1600,10},{3560,1460,14.6},{3560,1340,16},{3560,1220,14.6},{3560,1100,9.2},{3560,1000,3.4},{3560,950,1.1},{3560,924,.36},{3560,900,0}}},
    {name="RIVER ROAD",half=15,cars=4,knots={{-3760,-1800,0},{-3772,-1960,0},{-3760,-2200,0},{-3690,-2500,0},{-3540,-2780,0},{-3330,-3010,0},{-3130,-3240,0},{-2940,-3470,0},{-2780,-3650,0},{-2620,-3720,0},{-2470,-3660,0},{-2400,-3500,0},{-2392,-3200,0},{-2430,-2850,0},{-2470,-2520,0},{-2425,-2180,0},{-2400,-1960,0},{-2400,-1800,0}}},
    {name="BATTERY DRIVE",half=15,cars=6,knots={{-2010,4250,0},{-2010,4360,0},{-2010,4520,0},{-1970,4660,0},{-1850,4775,0},{-1640,4840,0},{-1300,4880,0},{-700,4920,0},{0,4938,0},{700,4920,0},{1300,4880,0},{1540,4840,0},{1700,4775,0},{1805,4660,0},{1840,4520,0},{1840,4360,0},{1840,4250,0}}},
    -- R165: DUNE ROAD: out of QUEENS to the ocean in the north-east and back past the old village (module Hamptons)
    {name="DUNE ROAD",half=15,cars=6,knots={{5240,-1800,0},{5246,-1960,0},{5160,-2120,0},{4960,-2260,0},{4700,-2470,0},{4490,-2700,0},{4230,-2930,0},{3950,-3130,0},{3680,-3340,0},{3380,-3510,0},{3040,-3620,0},{2740,-3610,0},{2540,-3480,0},{2450,-3250,0},{2430,-2950,0},{2450,-2600,0},{2470,-2280,0},{2432,-2000,0},{2420,-1800,0}}},
    -- R176: HARBOR EXPRESSWAY: four lanes each way on pillars off the shore, once round the whole island, and the seven roads that lead on to it (spur; it ends in the middle of the highway)
    {name="HARBOR EXPRESSWAY",half=51,deck=true,cars=46,lanes={9.8,20.2,30.6,41},knots={{-700,-4690,15},{0,-4690,15},{800,-4690,15},{1600,-4690,15},{2420,-4672,15},{3080,-4520,15},{3720,-4200,15},{4330,-3770,15},{4880,-3290,15},{5380,-2830,15},{5860,-2390,15},{6290,-1900,15},{6620,-1340,15},{6830,-720,15},{6935,-80,15},{7100,560,15},{7285,1210,15},{7340,1880,15},{7340,2560,15},{7315,3220,15},{7190,3800,15},{6880,4230,15},{6420,4450,15},{5900,4500,15},{5400,4500,15},{4900,4500,15},{4400,4530,16},{3920,4640,26},{3440,4810,36},{2960,4990,29},{2480,5150,19},{1960,5280,15},{1400,5370,15},{800,5425,15},{170,5440,15},{-500,5430,15},{-1150,5385,15},{-1800,5290,15},{-2430,5130,15},{-2960,4880,15},{-3340,4540,15},{-3580,4130,15},{-3860,3790,15},{-4240,3590,15},{-4600,3340,15},{-4820,2960,15},{-4885,2480,15},{-4888,2000,15},{-4885,1475,15},{-4885,950,15},{-4885,400,15},{-4870,-50,15},{-4795,-470,15},{-4700,-880,15},{-4610,-1320,15},{-4495,-1800,15},{-4370,-2280,15},{-4220,-2760,15},{-3990,-3180,15},{-3700,-3560,15},{-3420,-3900,15},{-3080,-4220,15},{-2640,-4470,15},{-2100,-4620,15},{-1400,-4690,15},{-700,-4690,15}}},
    {name="RIVERDALE",half=17.5,deck=true,spur={"RIVERDALE","UPPER WEST SIDE"},knots={{-3760,-70,0},{-3900,-70,0},{-4100,-70,0},{-4300,-70,2},{-4480,-70,8},{-4640,-70,13.8},{-4740,-70,15},{-4866,-70,15}}},
    {name="REDWATER",half=17.5,deck=true,spur={"REDWATER","LUNA PARK  •  ПОРТ"},knots={{-4386,660,0},{-4460,660,0},{-4580,660,5.4},{-4690,660,12.6},{-4770,660,15},{-4820,660,15},{-4885,660,15}}},
    {name="BATTERY PARK",half=17.5,deck=true,spur={"МАНХЭТТЕН","BATTERY PARK  •  ЦЕНТР"},knots={{170,4938,0},{170,5000,0},{170,5110,3},{170,5230,9.5},{170,5330,14.3},{170,5385,15},{170,5440,15}}},
    {name="LIBERTY FIELD",half=17.5,deck=true,spur={"LIBERTY FIELD","АЭРОПОРТ"},knots={{5400,3988,0},{5400,4050,0},{5400,4160,3},{5400,4290,10},{5400,4390,14.6},{5400,4440,15},{5400,4500,15}}},
    {name="NORTHERN BOULEVARD",half=17.5,deck=true,spur={"QUEENS","CORAL BAY  •  ASTORIA"},knots={{5900,-80,0},{6200,-80,0},{6420,-80,2},{6600,-80,9},{6740,-80,14.2},{6830,-80,15},{6935,-80,15}}},
    {name="THE HAMPTONS",half=17.5,deck=true,spur={"THE HAMPTONS","DUNE ROAD"},knots={{2540,-3480,0},{2470,-3640,0},{2430,-3850,0},{2420,-4080,2},{2420,-4280,9},{2420,-4450,14.4},{2420,-4560,15},{2420,-4672,15}}},
    {name="RIVER ROAD",half=17.5,deck=true,spur={"RIVER ROAD","MAPLE HILLS  •  SKYLINE DRIVE"},knots={{-2940,-3470,0},{-3050,-3568,0},{-3170,-3675,4},{-3280,-3774,12.6},{-3350,-3837,15},{-3420,-3900,15}}}}
-- BATTERY PARK: the green end of the city: an old round fort, a round place with flags, a promenade at the harbour
Land.FORT={x=-760,z=4716,r=66,h=15} Land.PLAZA={x=170,z=4716,r=62}
Land.SOUTH={-2010,1840} -- where the drive leaves 34th Street and goes through the wall of the old quay
local RB=64 local lanes={}
local function put(q,r) for i=floor((min(q.a.x,q.b.x)-r)/RB),floor((max(q.a.x,q.b.x)+r)/RB) do for j=floor((min(q.a.z,q.b.z)-r)/RB),floor((max(q.a.z,q.b.z)+r)/RB) do local k=key(i,j) local t=lanes[k] if not t then t={} lanes[k]=t end t[#t+1]=q end end end
local function span(a,b,half,walk) local q={a=a,b=b,half=half,walk=walk,dx=b.x-a.x,dz=b.z-a.z} q.l2=q.dx*q.dx+q.dz*q.dz put(q,half+40) end
for _,q in ipairs(Land.STREETS) do span({x=q[1],z=q[2],y=0},{x=q[3],z=q[4],y=0},Land.HALF,true) end
for _,way in ipairs(Land.PATHS) do -- a spline through the knots, a point every eleven studs (the highway: 22)
    local K=way.knots local n=#K local fine={} local function knot(i) return K[max(1,min(n,i))] end
    for i=1,n-1 do local a,b,c,d=knot(i-1),K[i],K[i+1],knot(i+2) for j=0,11 do local t=j/12 local p={} for k=1,3 do p[k]=b[k]+.5*t*(c[k]-a[k]+t*(2*a[k]-5*b[k]+4*c[k]-d[k]+t*(3*(b[k]-c[k])+d[k]-a[k]))) end fine[#fine+1]=p end end fine[#fine+1]=K[n]
    local at={0} local STEP=way.deck and 22 or 11 for i=2,#fine do at[i]=at[i-1]+sqrt((fine[i][1]-fine[i-1][1])^2+(fine[i][2]-fine[i-1][2])^2) end
    local len=at[#at] local count=floor(len/STEP) local step=len/count local P={} local k=1
    for i=0,count do local s=i*step while k<#fine-1 and at[k+1]<s do k+=1 end local t=(s-at[k])/max(1e-4,at[k+1]-at[k]) local a,b=fine[k],fine[k+1] local y=a[3]+(b[3]-a[3])*t P[#P+1]={x=a[1]+(b[1]-a[1])*t,z=a[2]+(b[2]-a[2])*t,y=y>.05 and y or 0,s=s} end
    for i,p in ipairs(P) do local a,b=P[max(1,i-1)],P[min(#P,i+1)] local dx,dz=b.x-a.x,b.z-a.z local l=sqrt(dx*dx+dz*dz) p.fx,p.fz=dx/l,dz/l end
    way.path,way.len=P,len way.step=step if way.spur then P[#P].fx,P[#P].fz=P[#P-1].fx,P[#P-1].fz end
    for i=1,#P-1,2 do span(P[i],P[min(#P,i+2)],way.half) end
end
-- a place along a path: x, z, y, direction
function Land.along(way,s) local P=way.path local i=min(#P-1,max(1,floor(s/way.step)+1)) local a,b=P[i],P[i+1] local t=(s-a.s)/max(1e-4,b.s-a.s) local fx,fz=a.fx+(b.fx-a.fx)*t,a.fz+(b.fz-a.fz)*t local l=sqrt(fx*fx+fz*fz) return a.x+(b.x-a.x)*t,a.z+(b.z-a.z)*t,a.y+(b.y-a.y)*t,fx/l,fz/l end
-- the junctions of the highway in the order one passes them: s along it, the road that joins. GAP: half the opening in its walls, APRON: how far the plate before a junction reaches, from the middle of the highway
Land.GAP,Land.APRON=54,92
Land.EXITS={} for _,w in ipairs(Land.PATHS) do if w.deck and not w.spur then Land.HIGHWAY=w end end
for _,w in ipairs(Land.PATHS) do if w.spur then local e=w.path[#w.path] local best,bd for _,p in ipairs(Land.HIGHWAY.path) do local d=(p.x-e.x)^2+(p.z-e.z)^2 if not bd or d<bd then best,bd=p,d end end local s=best.s+(e.x-best.x)*best.fx+(e.z-best.z)*best.fz Land.EXITS[#Land.EXITS+1]={s=s,way=w,name=w.spur[1],sub=w.spur[2]} end end
table.sort(Land.EXITS,function(a,b) return a.s<b.s end) for i,e in ipairs(Land.EXITS) do e.n=i end
-- pieces of a way on pillars between two places, short where it bends or climbs: f(s0,s1)
function Land.pieces(way,from,to,f)
    local s=from while s<to-.5 do local _,_,y0,fx,fz=Land.along(way,s) local step=132 while step>33 do local e=min(to,s+step) local _,_,y1,gx,gz=Land.along(way,e) local _,_,ym=Land.along(way,(s+e)/2) if fx*gx+fz*gz>.9985 and abs(ym-(y0+y1)/2)<.09 then break end step/=2 end local e=min(to,s+step) if to-e<12 then e=to end f(s,e) s=e end
end
-- R166: two homes for sale on DUNE ROAD (modules Region, Hamptons): their floor lies a hand above the lawn, where a car stands, the front looks at the road. s: along the road, set: from its middle
Land.HOMES={dunehouse={s=940,set=104,box={-48,-51,48,36}},montauk={s=3170,set=226,box={-102,-50,56,40}}}
do local way for _,w in ipairs(Land.PATHS) do if w.name=="DUNE ROAD" then way=w end end local K=way.path local function spot(s,d) local q=K[max(1,min(#K,floor(s/way.len*(#K-1)+1.5)))] return q.x-q.fz*d,q.z+q.fx*d,q end
    local L=Land.HOMES.montauk while L.set<520 do local x,z=spot(L.s,L.set+8) if Land.depth(x,z)<156 then break end L.set+=8 end -- as near to the sea as the dunes let it
    for _,h in pairs(Land.HOMES) do local x,z,q=spot(h.s,h.set) h.cf=CFrame.lookAt(V(x,-.26,z),V(x+(x-q.x),-.26,z+(z-q.z))) end end
-- the nearest road there: distance from its edge (below 0: on it), height, whether it has a pavement
function Land.road(x,z)
    local t=lanes[key(floor(x/RB),floor(z/RB))] if not t then return nil end local best,y,walk=1e9,0,false
    for i=1,#t do local q=t[i] local u=((x-q.a.x)*q.dx+(z-q.a.z)*q.dz)/q.l2 u=u<0 and 0 or u>1 and 1 or u local ex,ez=x-q.a.x-q.dx*u,z-q.a.z-q.dz*u local d=sqrt(ex*ex+ez*ez)-q.half if d<best then best,y,walk=d,q.a.y+(q.b.y-q.a.y)*u,q.walk end end
    return best,y,walk
end
-- what a car stands on where nobody laid a part: height, kind
function Land.ground(x,z)
    local d,y,walk=Land.road(x,z) if d then if d<=.6 and not (y>9 and Land.at and Land.at()<y-9) then return y,"asphalt" end if walk and d<8 and not own(x,z,HILLS) then return .4,"paving" end end
    if own(x,z) then return nil end
    local h=Land.soil(x,z) if h<-4 then if h>-17 then return h,"sea" end return nil end return h,"grass"
end
function Land.shore(x,z) -- the nearest dry place to one who swims
    for r=20,2400,40 do for i=0,15 do local a=i*pi/8 local u,v=x+cos(a)*r,z+sin(a)*r if Land.depth(u,v)>34 and not (own(u,v) and abs(u)>2936 and u>-2900) then return u,v end end end return 2912,2100
end
function Land.inside(x,z) return not own(x,z) and Land.depth(x,z)>0 end
-- ------------------------------------------------------------------------------------------------ rectangles
-- what is left of the rectangles when others are cut out of them
function Land.minus(list,cuts)
    for _,c in ipairs(cuts) do local out={}
        for _,r in ipairs(list) do
            if c[1]>=r[3] or c[3]<=r[1] or c[2]>=r[4] or c[4]<=r[2] then out[#out+1]=r else
                local z0,z1=max(r[2],c[2]),min(r[4],c[4])
                if r[2]<z0 then out[#out+1]={r[1],r[2],r[3],z0} end if z1<r[4] then out[#out+1]={r[1],z1,r[3],r[4]} end
                if r[1]<c[1] then out[#out+1]={r[1],z0,c[1],z1} end if c[3]<r[3] then out[#out+1]={c[3],z0,r[3],z1} end end end
        list=out end
    return list
end
local SIZE=128
-- squares of the land: wholly inside (joined to big rectangles) and those a shore runs through
function Land.squares()
    if Land.INNER then return Land.INNER,Land.SHORE end
    local L=Land.OCEAN local inner,shore={},{} local rows={}
    for z=-4736,5247,SIZE do local run=nil
        for x=-4992,7423,SIZE do local mx,mz=x+SIZE/2,z+SIZE/2 local d=Land.depth(mx,mz) local full=d>=FAR+36
            if full then -- far enough from every shore: all four corners say the same
                for i=0,2 do for j=0,2 do if full and Land.depth(x+i*64,z+j*64)<Land.BANK+2 then full=false end end end end
            local any=not full and d>-FAR-60 if any then any=false for i=0,4 do for j=0,4 do if Land.depth(x+i*32,z+j*32)>-122 then any=true end end end end
            if any then shore[#shore+1]={x,z,x+SIZE,z+SIZE} end
            if full then if run and x+SIZE-run[1]<=2048 then run[3]=x+SIZE else run={x,z,x+SIZE,z+SIZE} inner[#inner+1]=run end else run=nil end end end
    local open,done={},{} for _,r in ipairs(inner) do local k=r[1]..":"..r[3] local q=open[k] if q and q[4]==r[2] and r[4]-q[2]<=2048 then q[4]=r[4] else open[k]=r done[#done+1]=r end end
    Land.INNER,Land.SHORE=done,shore return done,shore
end
-- ------------------------------------------------------------------------------------------------ the server
Land.SWELL=1.93 -- as in the hills: the skin of filled terrain lies higher than the height one fills
local function noise(x,z) return .5+.3*sin(x*.031+1.7*sin(z*.023))+.2*sin(z*.047+1.3*sin(x*.039+1)) end
local function skin(x,z,h,d)
    if h<-1.9-1.6*noise(x*.6,z*.6) then return (z<-1500 or x<-4300 and z<700) and noise(x,z)>.62 and M.Rock or M.Sand end
    return noise(x*.5+40,z*.5)>.8 and M.Ground or M.LeafyGrass
end
function Land.pour(X,breathe)
    local T=workspace.Terrain local Water,Air=M.Water,M.Air local inner,shore=Land.squares()
    -- the sea: only where it can be seen, never under the land
    local dry={} for _,q in ipairs(inner) do dry[#dry+1]=q end for _,q in ipairs(Land.OWN) do dry[#dry+1]={q[1]+4,q[2]+4,q[3]-4,q[4]-4} end
    local b={2936,1140,3208,1460} for i=1,#Land.OWN do local q=Land.OWN[i] if q[1]==2936 and q[2]==1132 then dry[#dry-#Land.OWN+i]=b end if q[2]==-4460 then dry[#dry-#Land.OWN+i]={-2100,-4096,2100,-1572} end end -- the spit of the beach house stands in the water with its edges; the hills come down to the sea in the north
    local L=Land.OCEAN for x=L[1],L[3]-1,1024 do for z=L[2],L[4]-1,1024 do local list=Land.minus({{x,z,min(x+1024,L[3]),min(z+1024,L[4])}},dry)
        for _,r in ipairs(list) do if r[3]-r[1]>=4 and r[4]-r[2]>=4 then T:FillBlock(C(X+(r[1]+r[3])/2,-10,(r[2]+r[4])/2),V(r[3]-r[1],8,r[4]-r[2]),Water) end end end breathe() end
    local LOW=-32 local H={}
    for _,s in ipairs(shore) do for _,r in ipairs(Land.minus({s},Land.OWN)) do
        local x0,z0,x1,z1=r[1],r[2],r[3],r[4] local nx,nz=(x1-x0)/4,(z1-z0)/4
        if nx>=1 and nz>=1 then
            local lo,hi=1e9,-1e9 local D={} for i=1,nx do local row,dr=H[i] or {},{} H[i]=row D[i]=dr for k=1,nz do local h,d=Land.soil(x0+i*4-2,z0+k*4-2) h-=Land.SWELL row[k]=h dr[k]=d if h<lo then lo=h end if h>hi then hi=h end end end
            local base=max(LOW,floor(lo/4)*4-8) local top=max(ceil(hi/4)*4,-4) local ny=(top-base)/4 local mat,occ={},{}
            for i=1,nx do local m1,o1={},{} for y=1,ny do m1[y],o1[y]=table.create(nz,Air),table.create(nz,0) end mat[i],occ[i]=m1,o1 local x=x0+i*4-2
                for k=1,nz do local h=H[i][k] local z=z0+k*4-2 local s_=skin(x,z,h+Land.SWELL,D[i][k]) local full=(h-base)/4
                    for y=1,min(ny,ceil(full)) do local o=full-y+1 m1[y][k]=s_ o1[y][k]=o>1 and 1 or max(o,.004) end
                    if h<-6-Land.SWELL then for y=max(1,ceil(full)+1),ny do local foot=base+(y-1)*4 if foot<-6 then m1[y][k]=Water o1[y][k]=min(1,(-6-foot)/4) end end end end end
            T:WriteVoxels(Region3.new(V(X+x0,base,z0),V(X+x1,top,z1)),4,mat,occ) end end
        breathe() end
end
-- the bridge over the bay is the only road that people must be held by; everywhere else the lawn does it
function Land.deck(emit)
    for _,way in ipairs(Land.PATHS) do if way.deck then -- R176: the highway: plates, a wall on both sides and one in the middle, open where a road joins
        local h,ring=way.half,not way.spur local to=ring and way.len or way.len-Land.HIGHWAY.half+2 local first=0 if not ring then while first<to and way.path[floor(first/way.step)+1].y<=.2 do first+=way.step end first=max(0,first-way.step) end
        local function bar(kind,s0,s1,off,w,t) local x,z,y,fx,fz=Land.along(way,s0) local u,v,k,gx,gz=Land.along(way,s1) local p,q=V(x-fz*off,y,z+fx*off),V(u-gz*off,k,v+gx*off) emit(kind,CFrame.lookAt((p+q)/2,q)*C(0,kind=="Road" and -t/2 or 1.5,0),V(w,t,(q-p).Magnitude+(kind=="Road" and 3 or .4))) end
        Land.pieces(way,first,to,function(a,b) bar("Road",a,b,0,h*2,2) end)
        local function wall(a,b,off) Land.pieces(way,a,b,function(c,d) bar("Rail",c,d,off,1.2,3.4) end) end
        if ring then wall(0,way.len,-h-.1) local s=0 for _,e in ipairs(Land.EXITS) do wall(s,e.s-Land.GAP,h+.1) wall(s,e.s-Land.GAP,0) s=e.s+Land.GAP
                local S=e.way.path local p=S[#S] local f=CFrame.lookAt(V(p.x,p.y,p.z),V(p.x+p.fx,p.y,p.z+p.fz)) local A,G_=Land.APRON,Land.GAP -- seen by who comes up: the highway lies ahead of him
                emit("Road",f*C(0,-1.02,(h+A)/2-5),V(G_*2,2,A-h+10)) local function far(v,u) local x,z=p.x-p.fx*v-p.fz*u,p.z-p.fz*v+p.fx*u local best=1e9 for s=e.s-90,e.s+90,6 do local a,b=Land.along(way,s%way.len) best=min(best,(a-x)^2+(b-z)^2) end return sqrt(best) end
                for _,k in ipairs({-1,1}) do local at,b=h-20,A for _=1,9 do local m=(at+b)/2 if far(m,k*G_)<h then at=m else b=m end end -- where the line of a side wall meets the edge of the highway: the ramp does not reach it quite square
                    emit("Rail",f*C(k*G_,1.5,(at+A)/2),V(1.2,3.4,A-at)) emit("Rail",f*C(k*(G_+18)/2,1.5,A),V(G_-18,3.4,1.2)) end end
            wall(s,way.len,h+.1) wall(s,way.len,0)
        else for _,k in ipairs({-1,1}) do wall(first,way.len-Land.APRON,k*(h+.1)) end end
    end end
    for _,way in ipairs(Land.PATHS) do local P=way.deck and {} or way.path for i=1,#P-1,3 do local a,b=P[i],P[min(#P,i+3)] if a.y>.2 or b.y>.2 then
        local p,q=V(a.x,a.y,a.z),V(b.x,b.y,b.z) local f=CFrame.lookAt((p+q)/2,q) local l=(q-p).Magnitude+.3 emit("Road",f*C(0,-1,0),V(way.half*2,2,l)) for _,s in ipairs({-1,1}) do emit("Rail",f*C(s*(way.half+.1),1.5,0),V(1.2,3.4,l)) end end end end
    for _,way in ipairs(Land.PATHS) do local P=way.path for i=1,#P-1,2 do local a,b=P[i],P[min(#P,i+2)] if a.y<=.2 and b.y<=.2 and (own(a.x,a.z) or own(b.x,b.z)) then -- on the ground of another district the road is a slab as its streets are
        local p,q=V(a.x,0,a.z),V(b.x,0,b.z) emit("Street",CFrame.lookAt((p+q)/2,q)*C(0,-1,0),V(way.half*2,2,(q-p).Magnitude+2)) end end end
    for _,s in ipairs({-1,1}) do emit("Hump",C(s*1420.6,-.53,-1800),V(9,2,35)) end -- where the outer pavement of the suburb crosses the avenue
    local f=Land.FORT for i=1,24 do if i>2 and i<24 then local a=i*pi/12 emit("Fort",C(f.x,0,f.z)*CFrame.Angles(0,a,0)*C(0,f.h/2-.5,f.r),V(f.r*.268,f.h+1,5)) end end
    for _,q in ipairs(Land.STREETS) do local dx,dz=q[3]-q[1],q[4]-q[2] local len=abs(dx)+abs(dz) emit("Street",C((q[1]+q[3])/2,-1,(q[2]+q[4])/2),dx~=0 and V(len,2,35) or V(35,2,len)) end
    for _,w in ipairs(Land.walks()) do emit("Walk",C((w[1]+w[3])/2,-.6,(w[2]+w[4])/2),V(w[3]-w[1],2,w[4]-w[2])) end
end
function Land.near(x,z) return abs(x)<1424 and z<-1572 end -- where the streets of the suburb have their own pavements
-- the pavements of the streets, open where another road crosses: x0,z0,x1,z1
function Land.walks()
    if Land.WALKS then return Land.WALKS end local out={} local W=8
    for _,q in ipairs(Land.STREETS) do local along=q[1]~=q[3] local a,b=min(along and q[1] or q[2],along and q[3] or q[4]),max(along and q[1] or q[2],along and q[3] or q[4]) local line=along and q[2] or q[1]
        for _,s in ipairs({-1,1}) do local v=line+s*(Land.HALF+W/2+.4) local from=nil
            for u=a+4,b+4,8 do local x,z=along and u or v,along and v or u local free=u<b and not own(x,z,HILLS) and not Land.near(x,z) if free then local d=1e9 for _,k in ipairs({-3.6,0,3.6}) do local e=Land.road(x+(along and 0 or k),z+(along and k or 0)) d=min(d,e or 1e9) end free=d>=.3 end
                if free then from=from or u-4 elseif from then if u-4-from>=16 then out[#out+1]=along and {from,v-W/2,u-4,v+W/2} or {v-W/2,from,v+W/2,u-4} end from=nil end end end end
    Land.WALKS=out return out
end
function Land.raise(X)
    local group=Instance.new("Folder") group.Name="NYDLand"
    local inner=Land.squares() local snow=require(script.Parent:WaitForChild("Winter")).on(workspace:GetServerTimeNow()) -- R160
    for _,r in ipairs(Land.minus(inner,Land.OWN)) do local p=Instance.new("Part") p.Name="LandLawn" p.Anchored=true p.CanTouch=false p.CastShadow=false p.TopSurface=Enum.SurfaceType.Smooth p.Size=V(r[3]-r[1],8,r[4]-r[2]) p.CFrame=C(X+(r[1]+r[3])/2,Land.TOP-4,(r[2]+r[4])/2) p.Material=snow and M.Snow or M.Grass p.Color=snow and Color3.fromRGB(214,222,230) or Color3.fromRGB(84,92,62) p.Parent=group end
    Land.deck(function(kind,cf,size) local p=Instance.new("Part") p.Name="Land_"..kind p.Size=size p.CFrame=C(X,0,0)*cf p.Anchored=true p.CanTouch=false p.CastShadow=false p.Transparency=1 p.Parent=group end)
    group.Parent=workspace
    local clock=os.clock() task.spawn(function() Land.pour(X,function() if os.clock()-clock>.006 then task.wait() clock=os.clock() end end) workspace:SetAttribute("NYDLand",true) end)
    return group
end
return Land
