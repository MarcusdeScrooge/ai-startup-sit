-- R160. WHERE THE CITY ENDS. Between the towers and the suburbs the houses get lower step by step: INWOOD AVENUE in the west (from the Upper West Side over to
-- RIVERDALE), CRESCENT STREET in the east (over to QUEENS), both sides of MAPLE AVENUE in the north. Near the city walk-ups and brownstones, shops at the corners,
-- further out terraces, then houses with gardens. Houses of the other quarters; everything that comes and goes: module Quarter.
local Quarter=require(script.Parent:WaitForChild("Quarter"))
local P=Quarter.plan({DATA=require(script.Parent:WaitForChild("EdgeData"))})
local C,V=CFrame.new,Vector3.new
local abs,min,max,floor=math.abs,math.min,math.max,math.floor
P.SIZE={fam_a={37,56},fam_b={37,56},fam_c={37,56},terr_a={105,50},terr_b={105,50},garden={126,66},deli={48,50},yards={105,27},walk_red={48,48},walk_tan={48,48},walk_dark={48,48},walk_plum={48,48},brown={100,58},block_red={74,54},block_tan={74,54}}
P.LAND={-3390,-1900,3390,640}
local Y=-.24 local LINE=34 P.PATHS={}
local function front(turn,street,a,b,kinds,gap)
    local s=(turn==0 or turn==1) and -1 or 1 local line=street+s*LINE local list,w={},0 while #list<60 do local k=kinds[#list%#kinds+1] local n=P.SIZE[k][1] if w+n>b-a then break end list[#list+1]=k w+=n+(gap or 8) end if #list==0 then return end
    local n0=#P.HOUSES P.row(turn,line,a,b,list) local e=street+s*25.6 for i=1,#list do local h=P.HOUSES[n0+i] local fam=h.kind:sub(1,3)=="fam" local w_=fam and 5 or P.SIZE[h.kind][1] local o=fam and ((turn==0 or turn==3) and 7.6 or -7.6) or 0
        P.PATHS[#P.PATHS+1]=(turn==0 or turn==2) and {h.x+o,(e+line)/2,w_,abs(line-e)+(fam and 1 or 6)} or {(e+line)/2,h.z+o,abs(line-e)+(fam and 1 or 6),w_} end
end
local CITY,MID,OUT={"walk_red","brown","walk_tan","block_red","walk_dark","walk_plum","block_tan"},{"terr_b","deli","terr_a","walk_red","walk_tan","terr_b"},{"terr_a","fam_b","fam_a","terr_b","fam_c","garden"}
local IN,CR,U=-3120,3060,-1800
-- the west
front(3,IN,-1702,-1120,MID) front(3,IN,-1100,-740,{"brown","walk_tan","deli","block_red","walk_dark"}) front(3,IN,-656,-60,CITY) front(3,IN,-40,560,{"walk_dark","terr_b","brown","terr_a","walk_red"})
front(1,IN,-1702,-1120,OUT) front(1,IN,-1100,-740,{"terr_a","fam_b","terr_b","fam_c"}) front(1,IN,-656,-60,{"terr_b","fam_a","terr_a","fam_c","fam_b"}) front(1,IN,-40,560,OUT)
-- the east
front(1,CR,-1702,-1160,MID) front(1,CR,-1072,-704,{"deli","brown","walk_red","block_tan"}) front(1,CR,-616,-120,CITY)
front(3,CR,-1702,-1160,OUT) front(3,CR,-1072,-704,{"terr_a","fam_a","terr_b","fam_b"}) front(3,CR,-616,-120,{"terr_b","fam_c","terr_a","fam_a","terr_b"})
-- the north
front(2,U,-3060,-2456,{"fam_a","terr_a","fam_c","fam_b","terr_b"}) front(2,U,-2384,-1500,{"terr_b","fam_b","fam_a","terr_a","fam_c"}) front(0,U,-3060,-2456,{"fam_c","fam_a","garden","fam_b"},14) front(0,U,-2360,-1500,{"fam_b","fam_c","garden","fam_a"},14)
front(2,U,1500,3000,{"terr_a","fam_c","fam_b","terr_b","fam_a"}) front(0,U,1500,2380,{"fam_a","fam_b","garden","fam_c"},14) front(0,U,2460,3000,{"fam_c","fam_a","garden","fam_b"},14) front(2,U,3124,3262,{"fam_a","fam_c"}) front(0,U,3124,3300,{"fam_b","fam_a"})
for _,h in ipairs(P.HOUSES) do h.cf=C(0,Y,0)*h.cf end
function P.deck(emit) for _,p in ipairs(P.PATHS) do emit("Path",C(p[1],-1.12,p[2]),V(p[3],2,p[4])) end Quarter.solids(P,emit) end -- kinds: Path, House
local boxes={} for _,h in ipairs(P.HOUSES) do local s=P.SIZE[h.kind] local a,b=s[1]/2+5,s[2]/2+6 if h.turn%2==1 then a,b=b,a end boxes[#boxes+1]={h.x-a,h.z-b,h.x+a,h.z+b} end
function P.free(x,z) if x<P.LAND[1] or x>P.LAND[3] or z<P.LAND[2] or z>P.LAND[4] then return true end for _,b in ipairs(boxes) do if x>b[1] and x<b[3] and z>b[2] and z<b[4] then return false end end return true end
function P.client(c)
    local M=Enum.Material return Quarter.client({G=c.G,R=c.R,Park=c.Park,Rooms=c.Rooms,breathe=c.breathe,P=P,name="NYDEdge",beat=11,look={Path={0x9A948A,M.Pavement}}})
end
return P
