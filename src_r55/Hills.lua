-- R107. THE HILLS: the land north of Central Park. One continuous map: the park, a quiet suburb on flat ground, then hills like those up
-- the river from New York (R153: it used to look like Los Angeles) with a winding road, look-outs and houses that look down at the city. The relief is a formula (Hills.raw): the server
-- fills Roblox terrain with it, the car's world and the map ask the same function, so nothing has to be stored or sent twice.
-- Pictures and the way of the road: tools/hills. The view on the player's device: module HillsView.
local Hills={}
local Land=require(script.Parent:WaitForChild("Land")) -- R154: east and west the hills run out into the level land of the island
local C,V,A=CFrame.new,Vector3.new,CFrame.Angles
local M=Enum.Material
local pi,sin,cos,abs,min,max,floor,ceil,clamp,sqrt,exp=math.pi,math.sin,math.cos,math.abs,math.min,math.max,math.floor,math.ceil,math.clamp,math.sqrt,math.exp
Hills.LAND={-2320,-4460,2320,-1572} -- x0,z0,x1,z1 from the zero point of the city
Hills.FLAT=-2230 -- south of this line the suburb lies on level ground
Hills.HALF=15 -- half the width of the road
-- ridges: x, z, height, half length, half width, turn of the axis
local RIDGES={{-1500,-3150,92,520,190,.25},{-1050,-2850,70,420,150,-.15},{-560,-3050,86,480,170,.18},{-60,-2900,62,430,150,-.1},{420,-3080,92,500,175,-.22},{930,-2880,74,430,160,.2},{1450,-3120,88,500,190,-.2},
    {0,-3620,70,300,900,0},{-1200,-3650,60,260,560,0},{1200,-3700,66,280,560,0},{120,-3560,34,260,300,0},
    {-880,-3990,150,205,470,0},{260,-4010,215,215,520,0},{1330,-3960,120,200,330,0}} -- the last three: the mountains behind the road
for _,r in ipairs(RIDGES) do r.s,r.c=sin(r[6]),cos(r[6]) end
local function sm(a,b,x) local t=(x-a)/(b-a) t=t<0 and 0 or t>1 and 1 or t return t*t*(3-2*t) end
Hills.smooth=sm
function Hills.raw(x,z)
    local h=sm(-2230,-3380,z)*168*(1-.45*sm(-3700,-4350,z)) local foot=sm(-2200,-2650,z)
    if foot>0 then for i=1,14 do local r=RIDGES[i] local dx,dz=x-r[1],z-r[2] local u,v=(dx*r.s-dz*r.c)/r[4],(dx*r.c+dz*r.s)/r[5] local q=u*u+v*v if q<9 then h+=r[3]*exp(-q)*foot end end end
    local k=sm(-2260,-2900,z)
    if k>0 then
        local n=.55*sin(x*.0083+1.4*sin(z*.0051+.7))+.45*sin(z*.0094+1.6*sin(x*.0063+2.1)) local m=.6*sin(x*.021+1.1*sin(z*.017))+.4*sin(z*.026+1.3*sin(x*.019+1))
        h+=k*(26*(.45-abs(n))+7*m)
    end
    local s=sm(-4180,-4420,z) h=h*(1-s)-26*s local e=sm(1720,2130,abs(x+60*sin(z*.004))) if e>0 then h=h*(1-e)+Land.soil(x,z)*e end return h
end
Hills.KNOTS={{1001,-2167,0.0},{1031,-2217,0.1},{1074,-2259,0.7},{1117,-2301,2.3},{1153,-2348,5.6},{1144,-2403,10.4},{1094,-2435,16.5},{1038,-2456,24.0},{980,-2472,32.4},{921,-2486,40.5},{863,-2500,46.6},{806,-2517,49.5},{749,-2538,52.8},{695,-2564,60.1},{645,-2597,69.2},{610,-2644,77.4},{617,-2702,84.5},{664,-2736,91.0},{721,-2722,97.7},{775,-2696,103.4},{833,-2682,106.9},{892,-2692,111.2},{945,-2720,116.4},{992,-2758,120.5},{1034,-2800,124.1},{1071,-2847,129.9},{1103,-2899,135.5},{1127,-2953,140.8},{1142,-3011,148.3},{1146,-3071,156.9},{1136,-3130,166.0},{1109,-3183,175.6},{1063,-3222,184.8},{1009,-3248,192.6},{966,-3288,198.8},{948,-3345,203.0},{938,-3404,207.2},{918,-3460,214.1},{873,-3499,220.9},{817,-3520,225.7},{758,-3532,231.2},{699,-3541,237.6},{640,-3552,243.0},{581,-3561,246.5},{521,-3558,250.4},{468,-3532,257.1},{423,-3492,264.4},{380,-3450,269.0},{333,-3413,268.6},{278,-3390,264.3},{218,-3391,261.3},{161,-3407,259.3},{105,-3429,254.7},{49,-3451,248.7},{-10,-3458,241.8},{-62,-3428,235.9},{-107,-3389,233.3},{-158,-3358,233.1},{-217,-3354,231.7},{-255,-3398,227.8},{-278,-3453,225.7},{-305,-3506,227.3},{-359,-3520,231.9},{-410,-3488,238.5},{-445,-3440,244.1},{-465,-3384,248.2},{-476,-3325,252.6},{-495,-3268,253.9},{-537,-3226,248.8},{-592,-3234,240.9},{-627,-3283,232.8},{-661,-3332,225.7},{-708,-3369,219.9},{-766,-3383,214.9},{-826,-3386,210.9},{-886,-3388,209.8},{-946,-3389,212.7},{-1006,-3388,217.3},{-1066,-3384,221.1},{-1125,-3375,222.8},{-1183,-3360,220.9},{-1237,-3334,214.6},{-1282,-3295,205.4},{-1310,-3242,195.4},{-1318,-3183,185.8},{-1306,-3124,176.3},{-1278,-3072,167.1},{-1244,-3022,159.8},{-1209,-2973,156.2},{-1181,-2920,152.3},{-1159,-2864,144.6},{-1138,-2808,134.9},{-1112,-2754,126.0},{-1077,-2706,120.0},{-1032,-2667,116.9},{-975,-2666,112.1},{-929,-2704,104.2},{-884,-2744,95.9},{-828,-2757,89.2},{-786,-2716,82.7},{-785,-2657,75.7},{-815,-2605,68.4},{-857,-2563,61.3},{-908,-2531,55.9},{-964,-2511,51.5},{-1024,-2503,46.7},{-1084,-2500,41.2},{-1144,-2495,34.9},{-1203,-2485,27.9},{-1259,-2466,20.5},{-1306,-2430,13.9},{-1308,-2372,8.2},{-1278,-2320,3.8},{-1236,-2277,1.3},{-1187,-2243,0.3},{-1132,-2219,0.0},{-1075,-2200,0.0},{-1022,-2172,0.0},{-1003,-2158,0.0}}
-- ------------------------------------------------------------------------------------------------ the road: a spline through the knots, a point every STEP studs
Hills.STEP=11
do
    local K=Hills.KNOTS local n=#K local P={} local function knot(i) return K[max(1,min(n,i))] end local last
    local fine={} for i=1,n-1 do local a,b,c,d=knot(i-1),K[i],K[i+1],knot(i+2) for j=0,11 do local t=j/12 local p={} for k=1,3 do p[k]=b[k]+.5*t*(c[k]-a[k]+t*(2*a[k]-5*b[k]+4*c[k]-d[k]+t*(3*(b[k]-c[k])+d[k]-a[k]))) end fine[#fine+1]=p end end fine[#fine+1]={K[n][1],K[n][2],K[n][3]}
    local s=0 for i,p in ipairs(fine) do if i>1 then s+=sqrt((p[1]-fine[i-1][1])^2+(p[2]-fine[i-1][2])^2) end p.s=s end
    local count=floor(s/Hills.STEP) local step=s/count local k=1 for i=0,count do local want=i*step while k<#fine-1 and fine[k+1].s<want do k+=1 end local a,b=fine[k],fine[k+1] local t=(want-a.s)/max(b.s-a.s,1e-4) P[#P+1]={x=a[1]+(b[1]-a[1])*t,z=a[2]+(b[2]-a[2])*t,y=max(0,a[3]+(b[3]-a[3])*t),s=want} end
    for i,p in ipairs(P) do local a,b=P[max(1,i-1)],P[min(#P,i+1)] local dx,dz=b.x-a.x,b.z-a.z local l=sqrt(dx*dx+dz*dz) p.fx,p.fz=dx/l,dz/l end
    Hills.path=P Hills.LENGTH=s
end
-- driveways and lanes: {points {x,z,y}…, half width}. They are roads too, only narrow
Hills.LANES={}
local BIN=64 local bins={}
local function put(list,half,flat,lane) for i=1,#list-1 do local a,b=list[i],list[i+1] local q={a=a,b=b,half=half,flat=flat,lane=lane,dx=b.x-a.x,dz=b.z-a.z} q.l2=q.dx*q.dx+q.dz*q.dz local r=half+34 for i_=floor((min(a.x,b.x)-r)/BIN),floor((max(a.x,b.x)+r)/BIN) do for j=floor((min(a.z,b.z)-r)/BIN),floor((max(a.z,b.z)+r)/BIN) do local k=i_*4096+j local t=bins[k] if not t then t={} bins[k]=t end t[#t+1]=q end end end end
put(Hills.path,Hills.HALF)
-- the streets of the suburb MAPLE HILLS on the level ground: x0,z0,x1,z1, name
Hills.WIDE=17.5
Hills.STREETS={{-640,-1290,-640,-2167,"NORTH AVENUE"},{900,-1390,900,-2167,"MAPLE DRIVE"},{-1400,-1800,1400,-1800,"MAPLE AVENUE"},{-1400,-2167,1400,-2167,"ORCHARD STREET"},{-1400,-1800,-1400,-2167,"MAPLE HILLS"},{1400,-1800,1400,-2167,"MAPLE HILLS"},{130,-1800,130,-2167,"MAPLE HILLS"}}
for _,q in ipairs(Hills.STREETS) do put({{x=q[1],z=q[2],y=0},{x=q[3],z=q[4],y=0}},Hills.WIDE,true) end
function Hills.lane(knots,half) -- the same spline for a small way; answers its points
    local P={} local n=#knots for i=1,n-1 do local a,b,c,d=knots[max(1,i-1)],knots[i],knots[i+1],knots[min(n,i+2)] local len=sqrt((c[1]-b[1])^2+(c[2]-b[2])^2) local m=max(1,ceil(len/10)) for j=0,m-1 do local t=j/m local p={} for k=1,3 do p[k]=b[k]+.5*t*(c[k]-a[k]+t*(2*a[k]-5*b[k]+4*c[k]-d[k]+t*(3*(b[k]-c[k])+d[k]-a[k]))) end P[#P+1]={x=p[1],z=p[2],y=p[3]} end end P[#P+1]={x=knots[n][1],z=knots[n][2],y=knots[n][3]}
    for i,p in ipairs(P) do local a,b=P[max(1,i-1)],P[min(#P,i+1)] local dx,dz=b.x-a.x,b.z-a.z local l=max(1e-4,sqrt(dx*dx+dz*dz)) p.fx,p.fz=dx/l,dz/l end P.half=half Hills.LANES[#Hills.LANES+1]=P put(P,half,nil,true) return P
end
-- level places for houses and look-outs: x,z,y, half sizes, turn, how far the slope reaches
Hills.PADS={}
function Hills.pad(x,z,y,hx,hz,turn,blend) local p={x=x,z=z,y=y,hx=hx,hz=hz,s=sin(turn or 0),c=cos(turn or 0),blend=blend or 60} Hills.PADS[#Hills.PADS+1]=p return p end
-- the nearest road there: distance from its edge (below 0: on it), its height, half width
function Hills.road(x,z)
    local t=bins[floor(x/BIN)*4096+floor(z/BIN)] if not t then return nil end local best,y,half,flat local main,my,mh,mf,lane
    for i=1,#t do local q=t[i] local u=((x-q.a.x)*q.dx+(z-q.a.z)*q.dz)/q.l2 u=u<0 and 0 or u>1 and 1 or u local ex,ez=x-q.a.x-q.dx*u,z-q.a.z-q.dz*u local d=sqrt(ex*ex+ez*ez)-q.half if q.lane and d<1 then lane=true end if d<1.5 and not q.lane and not (main and d>=main) then main=d my,mh,mf=q.a.y+(q.b.y-q.a.y)*u,q.half,q.flat end if not best or d<best then best,y,half,flat=d,q.a.y+(q.b.y-q.a.y)*u,q.half,q.flat end end
    if lane and main then return main,my,mh,mf end -- where a drive leaves the road, the road goes first
    return best,y,half,flat
end
function Hills.land(x,z) -- the relief with its level places, before the roads are cut into it
    local h,hard=z>Hills.FLAT and 0 or Hills.raw(x,z),nil
    if z>Hills.FLAT then local e=sm(1720,2130,abs(x+60*sin(z*.004))) h=e>0 and Land.soil(x,z)*e or 0 end
    for i=1,#Hills.PADS do local p=Hills.PADS[i] local dx,dz=x-p.x,z-p.z if abs(dx)+abs(dz)<p.hx+p.hz+p.blend*1.5 then local a,b=abs(dx*p.c-dz*p.s)-p.hx,abs(dx*p.s+dz*p.c)-p.hz local d=sqrt(max(a,0)^2+max(b,0)^2) if d<p.blend then h=p.y+(h-p.y)*sm(0,p.blend,d) if p.hard and d<=0 then hard=true end end end end
    return h,hard
end
function Hills.height(x,z) -- the soil: under a road it lies a little lower than the asphalt
    local h,hard=Hills.land(x,z) local d,y,_,flat=Hills.road(x,z) if d and d<30 and not flat and not (hard and d>.5) then local k=sm(3,30,d) h=(y-.7)+(h-y+.7)*k end return h,d
end
-- the houses of MAPLE HILLS: four rows, the fronts look at their street. kind: the model (tools/rooms/suburb.py)
Hills.KINDS={"ranch","casa2","ranch2","casa"}
Hills.HOUSES={}
do
    local H=Hills.HOUSES local n=0
    for row,q in ipairs({{-1800,1},{-1800,-1},{-2167,1},{-2167,-1}}) do for _,g in ipairs({{-1338,-702,5},{-578,68,5},{192,838,5},{962,1338,3}}) do for k=1,g[3] do
        n+=1 local x,z=g[1]+(g[2]-g[1])*(k-.5)/g[3],q[1]+q[2]*75 local kind=Hills.KINDS[(n*7+row*3+floor(n/5))%4+1] local up=row==4 -- the last row stands at the foot of the hills
        if not (up and (x<-920 or x>925 and x<1150)) then local side=q[2] local shift=(kind=="ranch" or kind=="ranch2") and 10.4 or -9 local h={id=#H+1,x=x+shift*side,z=z,yaw=side>0 and pi or 0,kind=kind,y=.62,row=row,cx=x} H[#H+1]=h if up then Hills.pad(x,z-4,0,46,42,0,34) end end
    end end end
end
-- CITY VIEW: the terrace beside the road from which one sees the whole city
Hills.VIEW=Hills.pad(-187,-3290,232,74,36,0,46)
function Hills.onView(x,z) local p=Hills.VIEW return abs(x-p.x)<p.hx and z-p.z>-p.hz-9 and z-p.z<p.hz end
-- R109: homes on the slope. The floor of the garage lies level with the road; hard: the soil keeps this level up to the road's edge
Hills.RIDGE={x=-873,y=210,z=-3437}
do local s=Hills.RIDGE local p=Hills.pad(s.x,s.z+6,s.y-.45,47,29.5,0,34) p.hard=true Hills.FLOORS={{x0=s.x-46,z0=s.z-22,x1=s.x+46,z1=s.z+36,y=s.y+.03}} end
-- ASHFORD HALL on the flat top: the house and its forecourt lie high, the garage under them opens through a gate in the great wall towards the road.
-- Two floors over one another: Hills.at (set by the client) says how high he is just now
Hills.ASHFORD={x=690,y=258,z=-3656} Hills.DECKS={}
do local s=Hills.ASHFORD local x,y,z=s.x,s.y,s.z
    Hills.pad(x,z-12,y-1.7,64,68,0,42) Hills.pad(x,z+77,y-15.5,62,22,0,26) local p=Hills.pad(x,z+6,y-15.5,32,48,0,4) p.hard=true
    Hills.DECKS[1]={x0=x-62,z0=z,x1=x+62,z1=z+56,y=y-1.17,low={x0=x-28,z0=z-19.5,x1=x+28,z1=z+57,y=y-14.97}}
    s.drive=Hills.lane({{552,-3561.7,248.05},{564,-3571.8,247.25},{573,-3579.6,247.05},{588,-3594,249.4},{607,-3613.6,253.2},{630,-3628,y-1.2}},8.5) s.exit=Hills.lane({{x,z+53,y-15},{x,z+66,y-15.7},{x-.5,z+84,y-17.8},{x-1,z+104,y-19}},8.5)
end
function Hills.inside(x,z) return z<-1570 and z>-4430 and x>-2200 and x<2200 end
function Hills.ground(x,z) -- what a car stands on: height, kind
    for _,q in ipairs(Hills.DECKS) do local l=q.low if x>l.x0 and x<l.x1 and z>l.z0 and z<l.z1 and Hills.at and Hills.at()<q.y-3 then return l.y,"paving" end if x>q.x0 and x<q.x1 and z>q.z0 and z<q.z1 then return q.y,"paving" end end
    local d,y,_,flat=Hills.road(x,z) if d and flat and d>.2 and d<6.6 then return .4,"paving" end if d and d<=1.5 then return y,"asphalt" end if Hills.onView(x,z) then return Hills.VIEW.y+.08,"asphalt" end for _,q in ipairs(Hills.FLOORS) do if x>q.x0 and x<q.x1 and z>q.z0 and z<q.z1 then return q.y,"paving" end end local h=Hills.height(x,z) if h<-4 then if h>-17 and z<-2160 then return h,"sea" end return nil end return h,"grass"
end
-- ------------------------------------------------------------------------------------------------ the server pours the land
-- One level lawn of plain parts for the suburb, terrain for the hills and the shores. Under the skin the ground is filled with whole blocks,
-- they cost nothing. Far terrain is drawn coarsely by the engine itself, so from the city the hills are only a cheap backdrop.
Hills.LAWN={-1640,-2232,1640,-1570}
Hills.TOP=-.08
Hills.SWELL=1.93 -- measured in the engine: the skin of solid terrain lies 1.85 higher than the height one fills
local function noise(x,z) return .5+.3*sin(x*.031+1.7*sin(z*.023))+.2*sin(z*.047+1.3*sin(x*.039+1)) end
-- R129: the engine grows blades of grass on M.Grass by itself, and they came up through the floors of the houses and garages. Where something
-- stands (every levelled place and 8 studs round it) the green is one without blades
function Hills.bare(x,z)
    for _,p in ipairs(Hills.PADS) do local dx,dz=x-p.x,z-p.z if abs(dx)+abs(dz)<p.hx+p.hz+24 and abs(dx*p.c-dz*p.s)<p.hx+8 and abs(dx*p.s+dz*p.c)<p.hz+8 then return true end end
    for _,h in ipairs(Hills.HOUSES) do if abs(x-h.x)<54 and abs(z-h.z)<48 then return true end end
    return false
end
function Hills.soil(x,z,h,steep,d) -- what grows there
    if h<-1.5 then return steep>.9 and M.Rock or M.Sand end
    if d and d<4 then return M.Ground end
    local n=noise(x,z)
    if steep>1.05-.25*n then return M.Rock end
    if steep>.72 then return n>.5 and M.Ground or M.Rock end
    if z<-2300 then if n>.86 then return M.Ground elseif n<.34 then return M.LeafyGrass end --[[R124: fewer brown patches]] end
    if d and d<7 or Hills.bare(x,z) then return M.LeafyGrass end
    return M.Grass
end
function Hills.pour(X,breathe)
    local T=workspace.Terrain local Water,Air=M.Water,M.Air local L=Hills.LAND local SIZE=128 local N=SIZE/4 local LOW=-32
    T:SetMaterialColor(M.Grass,Color3.fromRGB(82,87,60)) T:SetMaterialColor(M.LeafyGrass,Color3.fromRGB(74,82,55)) T:SetMaterialColor(M.Ground,Color3.fromRGB(106,95,75)) if require(script.Parent:WaitForChild("Winter")).on(workspace:GetServerTimeNow()) then T:SetMaterialColor(M.Grass,Color3.fromRGB(206,213,220)) T:SetMaterialColor(M.LeafyGrass,Color3.fromRGB(198,206,213)) T:SetMaterialColor(M.Ground,Color3.fromRGB(176,176,172)) end --[[R160: snow lies on the whole island, not only on the lawns of the city]] T:SetMaterialColor(M.Rock,Color3.fromRGB(116,111,104)) T:SetMaterialColor(M.Sand,Color3.fromRGB(204,188,154))
    -- R154: the sea round the island is poured by module Land
    local lawn=Hills.LAWN local H={}
    for cx=L[1],L[3]-1,SIZE do for cz=L[2],L[4]-1,SIZE do
        local x1,z1=min(cx+SIZE,L[3]),min(cz+SIZE,L[4]) local nx,nz=(x1-cx)/4,(z1-cz)/4
        if not (cx>=lawn[1] and x1<=lawn[3] and cz>=lawn[2]) then
            local lo,hi=1e9,-1e9
            for i=0,nx+1 do local row=H[i] or {} H[i]=row for k=0,nz+1 do local h=Hills.height(cx+i*4-2,cz+k*4-2)-Hills.SWELL row[k]=h if h<lo then lo=h end if h>hi then hi=h end end end
            local base=max(LOW,floor(lo/4)*4-8) local top=max(ceil(hi/4)*4,-4) local ny=(top-base)/4
            if base>LOW then T:FillBlock(C(X+(cx+x1)/2,(LOW+base)/2,(cz+z1)/2),V(x1-cx,base-LOW,z1-cz),M.Ground) end
            local mat,occ={},{}
            for i=1,nx do
                local m1,o1={},{} for y=1,ny do m1[y],o1[y]=table.create(nz,Air),table.create(nz,0) end mat[i],occ[i]=m1,o1
                local x=cx+i*4-2 local row,left,right=H[i],H[i-1],H[i+1]
                for k=1,nz do
                    local z=cz+k*4-2 local h=row[k]
                    if not (x>lawn[1] and x<lawn[3] and z>lawn[2]) then
                        local gx,gz=(right[k]-left[k])/8,(row[k+1]-row[k-1])/8 local steep=sqrt(gx*gx+gz*gz) local d=Hills.road(x,z) local skin=Hills.soil(x,z,h+Hills.SWELL,steep,d)
                        local full=(h-base)/4
                        for y=1,min(ny,ceil(full)) do local o=full-y+1 m1[y][k]=skin o1[y][k]=o>1 and 1 or max(o,.004) end
                        if h<-6-Hills.SWELL then for y=max(1,ceil(full)+1),ny do local foot=base+(y-1)*4 if foot<-6 then m1[y][k]=Water o1[y][k]=min(1,(-6-foot)/4) end end end
                    end
                end
            end
            T:WriteVoxels(Region3.new(V(X+cx,base,cz),V(X+x1,top,z1)),4,mat,occ)
        end
        breathe()
    end end
end
function Hills.raise(X)
    local L=Hills.LAWN local n=2
    for i=0,n-1 do local w=(L[3]-L[1])/n local p=Instance.new("Part") p.Name="HillsLawn" p.Anchored=true p.CanTouch=false p.CastShadow=false p.TopSurface=Enum.SurfaceType.Smooth p.Size=V(w,4,L[4]-L[2]) p.CFrame=C(X+L[1]+w*(i+.5),Hills.TOP-2,(L[2]+L[4])/2) p.Material=M.Grass p.Color=Color3.fromRGB(84,92,62) p.Parent=workspace end
    local clock=os.clock()
    task.spawn(function() Hills.pour(X,function() if os.clock()-clock>.006 then task.wait() clock=os.clock() end end) workspace:SetAttribute("NYDHills",true) end)
end
-- ------------------------------------------------------------------------------------------------ what stands there
Hills.FAR=73518643136939 -- the asset of the houses seen from afar (tools/rooms/suburb.py far)
Hills.ROADS=135405586795098 -- the asset of all roads (tools/hills/road_mesh.py; R179: with a roughness map, tools/highway/dull.py), twenty times smaller than life
do local y=1e9 for i=0,5 do local h=Hills.height(205+sin(i*pi/3)*25,-3850+cos(i*pi/3)*25) y=min(y,h) end Hills.SIGN=C(205,y-1.4,-3850) Hills.TANK_MODEL="r153_watertower" end -- the lowest of its six feet stands on the ground
Hills.TERRACE=C(-187,232,-3290)
Hills.GATE=C(-594,0,-1694)*A(0,pi/2,0)
-- DOWNHILL: from the terrace down the western side to ORCHARD STREET, against the clock
Hills.RUN={from=334,to=632,every=25} Hills.RUN.gates={}
do local P=Hills.path local r=Hills.RUN for i=r.from,r.to,r.every do r.gates[#r.gates+1]=P[min(i,#P-2)] end r.gates[#r.gates]=P[r.to] end
Hills.MEDALS={{"ЗОЛОТО",40,2600},{"СЕРЕБРО",48,1700},{"БРОНЗА",60,1000}}
function Hills.crossed(g,ax,az,bx,bz) -- does the way from a to b go through the gate at that point of the road
    local sa,sb=(ax-g.x)*g.fx+(az-g.z)*g.fz,(bx-g.x)*g.fx+(bz-g.z)*g.fz if sa>0 or sb<=0 then return false end
    local t=sa/(sa-sb) local x,z=ax+(bx-ax)*t-g.x,az+(bz-az)*t-g.z return abs(x*-g.fz+z*g.fx)<=26
end
function Hills.time(t) return string.format("%d:%04.1f",floor(t/60),t%60) end
-- c: R,store,players(),rootOf(p),profile,carAt,touch(p),earn(p,sum,why),spend(p,sum),note(p,text),event(p,kind)
function Hills.server(c)
    local X=c.R.origin local S={race={},best=nil} Hills.raise(X)
    local Rooms=require(script.Parent:WaitForChild("Rooms")) local O=C(X,0,0) local ground=Instance.new("Folder") ground.Name="HillsGround" ground.Parent=workspace
    local function frame(e) local r=e.r return C(e.p[1],e.p[2],e.p[3],r[1],r[2],r[3],r[4],r[5],r[6],r[7],r[8],r[9]) end
    for name,cf in pairs({hill_view=Hills.TERRACE,hill_gate=Hills.GATE}) do local d=Rooms.DATA[name] if d then for _,s in ipairs(d.solids) do local p=Instance.new("Part") p.Name="Solid" p.Size=V(s.s[1],s.s[2],s.s[3]) p.CFrame=O*cf*frame(s) p.Anchored=true p.CanTouch=false p.CastShadow=false p.Transparency=1 p.Parent=ground end end end
    do local p=Instance.new("Part") p.Name="Solid" p.Size=V(148,2,72) p.CFrame=O*Hills.TERRACE*C(0,-.94,0) p.Anchored=true p.CanTouch=false p.CastShadow=false p.Transparency=1 p.Parent=ground end -- the floor of the terrace
    local net=Instance.new("RemoteEvent") net.Name="HillsNet" net.Parent=c.store S.net=net local function tell(p,...) if c.tell then c.tell(p,...) else net:FireClient(p,...) end end
    local clock=c.now or function() return workspace:GetServerTimeNow() end
    local function shelf(p) local pr=c.profile[p] if not pr then return end if type(pr.life)~="table" then pr.life={} end if type(pr.life.hills)~="table" then pr.life.hills={} end return pr.life.hills end S.state=shelf
    -- tacos from the van
    do local m=Rooms.DATA.hill_view and Rooms.DATA.hill_view.marks.food local at=O*Hills.TERRACE*(m and C(m[1],m[2],m[3]) or C(-51.5,3.4,-14.6)) local p=Instance.new("Part") p.Name="HillsFood" p.Size=V(1,1,1) p.CFrame=at p.Transparency=1 p.Anchored=true p.CanCollide=false p.CanTouch=false p.CanQuery=false p.Parent=ground
        local q=Instance.new("ProximityPrompt") q.Name="HillsFood" q.ActionText="Тако  $30" q.ObjectText="SUNSET BITES" q.MaxActivationDistance=11 q.HoldDuration=.2 q.RequiresLineOfSight=false q.Style=Enum.ProximityPromptStyle.Custom q.Parent=p
        function S.eat(p) local root,h=c.rootOf(p) h=h or root and root.Parent:FindFirstChildOfClass("Humanoid") if not h or h.Health<=0 then return false end if h.Health>=h.MaxHealth-1 then c.note(p,"ВЫ СЫТЫ") return false end if c.spend(p,30)==false then c.note(p,"НУЖНО $30") return false end h.Health=min(h.MaxHealth,h.Health+60) tell(p,"eat") return true end
        q.Triggered:Connect(function(p) S.eat(p) end) end
    -- the race against the clock: who drives through the first gate downhill has begun
    function S.finish(p,t)
        local b=shelf(p) if not b then return end local medal for i,m in ipairs(Hills.MEDALS) do if t<=m[2] then medal=i break end end local r=S.race[p] r.count=(r.count or 0)+1
        local sum=medal and Hills.MEDALS[medal][3] or 500 if r.count>5 then sum=floor(sum*.5) end local new=not b.run or t<b.run-.05 if new then b.run=floor(t*100+.5)/100 sum+=800 end sum=c.earn(p,sum,"race") or sum c.touch(p) if c.event then c.event(p,"race") end
        if not S.best or t<S.best.t then S.best={t=t,n=p.DisplayName} workspace:SetAttribute("NYDDownhill",p.DisplayName..";"..string.format("%.2f",t)) end tell(p,"done",t,medal,sum,new)
    end
    function S.tick(now)
        for _,p in ipairs(c.players()) do local at=c.carAt[p] local r=S.race[p] if at and at.Z<-2100 then
            if not r then r={i=0} S.race[p]=r end local x,z=at.X-X,at.Z local ax,az=r.x or x,r.z or z r.x,r.z=x,z local G=Hills.RUN.gates
            if (x~=ax or z~=az) and (x-ax)^2+(z-az)^2<220^2 then
                if r.i<=2 and Hills.crossed(G[1],ax,az,x,z) then r.i=2 r.t0=now tell(p,"go",now) elseif r.i>1 and Hills.crossed(G[r.i],ax,az,x,z) then r.i+=1 if r.i>#G then local t=now-r.t0 r.i=0 if t>=24 then S.finish(p,t) else tell(p,"off") end else tell(p,"gate",r.i) end end
            end
            if r.i>0 and now-r.t0>180 then r.i=0 tell(p,"off") end
        elseif r then if r.i>0 then tell(p,"off") end if not p.Parent then S.race[p]=nil else r.i=0 r.x=nil end end end
        for p in pairs(S.race) do if not p.Parent then S.race[p]=nil end end
    end
    task.spawn(function() while true do task.wait(.1) local ok,err=pcall(function() S.tick(clock()) end) if not ok then warn("[NYD] hills: "..tostring(err)) task.wait(5) end end end)
    net.OnServerEvent:Connect(function(p,op) if op=="hello" then local b=shelf(p) tell(p,"hello",b and b.run) end end)
    return S
end
return Hills
