-- R158. The streets on both sides of Central Park. In the west COLUMBUS, AMSTERDAM and WEST END AVENUE with W 72, W 79 and W 110 STREET, the 79th runs on
-- to RIVERDALE; in the east THIRD, SECOND and YORK AVENUE with E 72, E 79 and E 96 STREET, the last two run on into QUEENS. Along the avenues the tall
-- houses, in the side streets rows of town houses; north of the 110th and of the 96th the plain blocks and towers of the poorer end.
-- Houses: tools/rooms/parkrow.py, redwater.py, uptown.py; the streets themselves: module Land; everything that comes and goes: module Quarter.
local Quarter=require(script.Parent:WaitForChild("Quarter"))
local P=Quarter.plan({DATA=require(script.Parent:WaitForChild("UptownData"))})
local C,V=CFrame.new,Vector3.new
local abs,min,max,floor=math.abs,math.min,math.max,math.floor
P.SIZE={twin={154,104},mans={142,100},slab={122,94},brick={104,90},glass={96,96},deco={132,102},modern={116,84},walk_red={48,48},walk_tan={48,48},walk_dark={48,48},walk_plum={48,48},brown={100,58},block_red={74,54},block_tan={74,54},tower={84,66},town_a={100,52},town_b={100,52},town_r={100,52},town_s={100,52}}
P.LAND={-2936,-1572,2936,300}
local Y=.16 -- the pavement of the city
local LINE=28 -- from the middle of a street to the fronts
-- a front from a to b: as many of the kinds, one after another, as there is room for
local function front(turn,street,a,b,kinds,gap)
    local s=(turn==0 or turn==1) and -1 or 1 local list,w={},0 while #list<40 do local k=kinds[#list%#kinds+1] local n=P.SIZE[k][1] if w+n>b-a then break end list[#list+1]=k w+=n+(gap or 4) end if #list>0 then P.row(turn,street+s*LINE,a,b,list) end
end
local A1,A2,A3,A4={"deco","brick","slab","mans"},{"twin","modern","brick","deco"},{"glass","mans","slab","brick"},{"slab","deco","modern","twin"}
-- ---- WEST
front(3,-2010,-302,-62,A2) front(3,-2010,-670,-358,A1) front(3,-2010,-1300,-726,A4)
front(1,-2010,-302,-62,A3) front(1,-2010,-670,-358,A2) front(1,-2010,-1152,-726,A1)
front(3,-2420,-302,-62,A1) front(3,-2420,-670,-358,A4) front(3,-2420,-1152,-726,A2)
front(1,-2420,-302,-40,{"brick","slab"}) front(1,-2420,-670,-358,A3) front(1,-2420,-1152,-726,A4)
front(3,-2790,-670,-358,A2) front(3,-2790,-1152,-726,A3)
front(1,-2790,-670,-358,{"town_a","town_b"},2) front(1,-2790,-1152,-726,{"town_b","town_a"},2)
local TW,TV={"town_a","brown"},{"town_b","brown"}
for _,z in ipairs({-330,-698,-1180}) do for _,q in ipairs({{-2284,-2146},{-2652,-2558}}) do if z~=-1180 then front(0,z,q[1],q[2],{"town_s"}) end front(2,z,q[1],q[2],{"town_s"}) --[[R172: module Stoops]] end end
front(0,-698,-1868,-1690,{"town_s","walk_tan"},2) front(2,-698,-1868,-1690,{"town_s","walk_red"},2)
front(0,-1180,-2394,-2040,{"block_red","block_tan","walk_dark","block_red","walk_plum"},6) front(0,-1180,-2790,-2448,{"walk_red","block_tan","block_red","walk_tan","walk_dark"},6)
for i,q in ipairs({{-2110,-1360},{-2250,-1420},{-2110,-1500},{-2330,-1510},{-2560,-1370},{-2700,-1420},{-2560,-1510},{-1800,-1400},{-1650,-1420},{-1890,-1500},{-1720,-1520}}) do P.set("tower",q[1],q[2],(i*3)%4) end
-- ---- EAST
front(1,1840,-52,240,{"slab","mans"}) front(3,1840,-52,246,A3)
front(1,1840,-632,-108,A2) front(1,1840,-1087,-688,A1) front(3,1840,-342,-108,A4) front(3,1840,-632,-398,A3) front(3,1840,-1087,-688,A2)
front(1,2300,-342,-108,A2) front(1,2300,-632,-398,A4) front(1,2300,-1087,-688,A3) front(3,2300,-342,-108,A1) front(3,2300,-632,-398,A2) front(3,2300,-1087,-688,A4)
front(1,2720,-342,-108,A4) front(1,2720,-632,-398,A3) front(1,2720,-1087,-688,A1) front(3,2720,-632,-108,A1) front(3,2720,-1087,-688,A2)
for i_,q in ipairs({{1974,2166},{2434,2584}}) do local I_=i_==1 if I_ then front(0,-370,q[1],q[2],{"town_r","walk_tan"},2) end --[[R173: on the other lot stands THE ALDEN HOUSE, on W 72 STREET LARKIN HOUSE]] front(2,-370,q[1],q[2],{I_ and "town_b" or "town_r","walk_red"},2) front(0,-660,q[1],q[2],{I_ and "town_b" or "town_r","walk_dark"},2) front(2,-660,q[1],q[2],{I_ and "town_r" or "town_a","walk_tan"},2) front(2,-1115,q[1],q[2],{"brown","walk_plum"},2) end
front(0,-80,2434,2584,{"brown"}) front(0,-80,1974,2166,{"slab"}) front(2,-80,1990,2780,{"modern","slab","brick","deco","modern","glass"},10)
front(0,-660,1496,1706,{"town_a","town_r"},2) front(2,-660,1600,1706,{"town_r"},2)
front(0,-1115,1870,2272,{"block_red","walk_plum","block_tan","walk_red","block_red"},8) front(0,-1115,2328,2692,{"block_tan","walk_dark","block_red","walk_tan","block_tan"},8)
for i,q in ipairs({{1940,-1310},{2080,-1370},{1940,-1450},{2200,-1480},{2230,-1300},{2400,-1360},{2560,-1310},{2420,-1500},{2600,-1470},{2760,-1390},{2790,-1230},{1480,-1330},{1620,-1290},{1480,-1470},{1660,-1440}}) do P.set("tower",q[1],q[2],(i*3)%4) end
for _,h in ipairs(P.HOUSES) do h.cf=C(0,Y,0)*h.cf end
-- lawns between the towers, yards behind the rows
P.LAWNS={{-1866,-1290,-1690,-792},{-1866,-604,-1690,-70},{-2380,-1550,-2040,-1252},{-2784,-1550,-2462,-1252},{-1960,-1550,-1600,-1330},{1880,-1550,2290,-1188},{2312,-1550,2780,-1188},{1400,-1550,1760,-1210},{-2280,-640,-2150,-388},{-2280,-1120,-2150,-756},{-2652,-640,-2560,-446},{-2652,-1120,-2560,-756},{1520,-1060,1700,-746},{1980,-1050,2160,-746},{2440,-1050,2580,-746}}
function P.deck(emit) -- kinds: Lawn (flat), House
    for _,q in ipairs(P.LAWNS) do emit("Lawn",C((q[1]+q[3])/2,-.74,(q[2]+q[4])/2),V(q[3]-q[1],2,q[4]-q[2])) end Quarter.solids(P,emit)
end
local boxes={} for _,h in ipairs(P.HOUSES) do local s=P.SIZE[h.kind] local a,b=s[1]/2+3,s[2]/2+3 if h.turn%2==1 then a,b=b,a end boxes[#boxes+1]={h.x-a,h.z-b,h.x+a,h.z+b} end for _,q in ipairs({{-2605,-388},{2509,-428}}) do boxes[#boxes+1]={q[1]-34,q[2]-60,q[1]+34,q[2]+38} end P.boxes=boxes
function P.free(x,z) for _,b in ipairs(boxes) do if x>b[1] and x<b[3] and z>b[2] and z<b[4] then return false end end return true end
-- c: G,R,Park,Rooms,breathe()
function P.client(c)
    local G=c.G return Quarter.client({G=G,R=c.R,Park=c.Park,Rooms=c.Rooms,breathe=c.breathe,P=P,name="NYDUptown",beat=7,look={Lawn=G.winter and {0xD6DEE6,Enum.Material.Snow} or {0x566A34,Enum.Material.Grass}}})
end
return P
