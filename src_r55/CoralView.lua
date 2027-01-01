-- R106. CORAL BAY on the player's device: the picture of the district, the gates of the slalom, the card of the car meet, the metal detector.
-- The plan of everything solid and the rules are in Coral.
local View={}
local Coral=require(script.Parent:WaitForChild("Coral"))
local C,V,A=CFrame.new,Vector3.new,CFrame.Angles
local M=Enum.Material
local N=Enum.NormalId
local pi,sin,cos,abs,min,max,floor,ceil,clamp=math.pi,math.sin,math.cos,math.abs,math.min,math.max,math.floor,math.ceil,math.clamp
local function rgb(h) return Color3.fromRGB(floor(h/65536)%256,floor(h/256)%256,h%256) end
local function cash(n) return "$"..tostring(floor(n)):reverse():gsub("(%d%d%d)","%1,"):reverse():gsub("^,","") end
local CORAL,TEAL,CREAM,SUN,PINK,SAND=0xEF7F72,0x2FA9B4,0xF7F4EC,0xF2C86A,0xF7C3C4,0xEBD9B0
View.SURF="rbxassetid://115486439223280" -- made for the game (tools/rooms/README)
local FAR={deco_palmetto={0xF7D6A8,64,44,4,0x2F9A7A},deco_seabreeze={0xFBE6B2,60,42,3,0x8FC7D2},deco_pelican={0xBFE3D6,66,46,4,0xF4A08C},deco_flamingo={0xF7C3C4,56,42,3,0xFBF0E2},deco_coralie={0xC3DEF2,58,42,3,0xEF7F72},deco_moonlight={0xD3C4EC,54,42,3,0x6A4FB0}}
-- c: G,R,player,street,Park (module LunaPark),Rooms,Peds,Copter,store,copter() -> its device part,say(a,b,sec,color),row(t),go(q),ask(o,f),chime(),input
function View.client(c)
    local G,R,player,street=c.G,c.R,c.player,c.street local X=R.origin local O=C(X,0,0) local part,text,raise,set=c.Park.part,c.Park.text,c.Park.raise,c.Park.set
    local K={zones={},shown={}} local top=Instance.new("Folder") top.Name="NYDCoral" top.Parent=workspace K.top=top local base=Instance.new("Folder") base.Name="NYDCoralBase" base.Parent=top
    local clock=c.now or function() return workspace:GetServerTimeNow() end local shelf=game:GetService("ReplicatedStorage"):WaitForChild("NYDAssets",30)
    local tags=game:GetService("CollectionService") local function night(p,range,power,tone) local l=Instance.new("PointLight") l.Color=rgb(tone or 0xFFE0B0) l.Range=range l.Brightness=power or 1 l.Shadows=false l.Enabled=false l.Parent=p tags:AddTag(l,"NYDNight") return p end
    local function pause() c.breathe() end
    -- ===== the ground: solid for cars at once, its look too
    local LOOK={Ground={0xDDD3C2,M.Pavement},Road={0x3A3E44,M.Asphalt},Lot={0x2B2F36,M.Asphalt},Sand={SAND,M.Sand},Shore={0xDCC89C,M.Sand},Lawn={0x747F4C,M.Grass},Wood={0xC49A6C,M.WoodPlanks},Rail={CREAM,M.Concrete},Block={CREAM,M.SmoothPlastic}}
    Coral.deck(function(kind,cf,size)
        local w=O*cf local q=LOOK[kind] local flat=kind~="Rail" and kind~="Block" and kind~="Stop" and kind~="House" and kind~="Fence"
        if kind~="Fence" then R.space.add(w,size,flat and q[2] or M.Concrete,nil,nil,not flat) end if not q then return end
        local p=part(base,w,size,q[1],q[2],{shadow=kind=="Block"}) p.Name="CB_"..kind
    end)
    part(base,O*C(5290,-16.4,900),V(5200,4,4900),0x436977) -- the dark bed of the river
    part(base,O*C(2856,-.98,900),V(210,2,46),0x3A3E44,M.Asphalt) for _,s in ipairs({-1,1}) do part(base,O*C(2856,.05,900+s*24.4),V(210,.3,3),0xC6C0B4,M.Concrete) end -- from the drive to the quay
    -- the causeway: white rails with a coral foot, lamps, the gate
    for x=2772,3470,40 do part(base,O*C(x,.075,900),V(20,.05,.5),0xF5C265) end for _,s in ipairs({-1,1}) do part(base,O*C(3208,.03,900+s*28),V(546,.05,.5),CREAM) part(base,O*C(3208,3.5,900+s*31.4),V(540,.5,2),CORAL) part(base,O*C(3208,-7,900+s*20),V(520,8,5),0xCFC4B2,M.Concrete) end
    for x=2990,3450,92 do for _,s in ipairs({-1,1}) do part(base,O*C(x,9,900+s*33),V(.6,18,.6),CREAM,M.Metal) part(base,O*C(x,18,900+s*30.4),V(.5,.4,5.6),CREAM,M.Metal) local l=part(base,O*C(x,17.2,900+s*28.4),V(1.8,1.8,1.8),0xFFE9C4,M.Neon,{shape=Enum.PartType.Ball}) if s==1 then night(l,36,1.1) end end end
    local arch=O*C(3506,0,900) for _,s in ipairs({-1,1}) do for k,q in ipairs({{5,26,CREAM},{3.4,30,CORAL},{2,34,TEAL}}) do part(base,arch*C(k*.7-1.4,q[2]/2,s*(29+(k-2)*.4)),V(q[1],q[2],q[1]+3),q[3],nil,{shadow=true}) end end
    part(base,arch*C(0,29,0),V(3,9,56),CREAM,nil,{shadow=true}) part(base,arch*C(0,34.2,0),V(3.6,1.2,60),CORAL) for _,k in ipairs({-1,1}) do local b=part(base,arch*C(k*1.6,29,0),V(.2,8,54),0x1F5A66) text(b,k>0 and N.Right or N.Left,"CORAL BAY",0xFFE3C2,Enum.Font.FredokaOne,{ppu=18,far=1500}) part(base,arch*C(k*1.9,24.2,0),V(.5,.6,56),0xFF7F9F,M.Neon) part(base,arch*C(k*1.9,33.4,0),V(.5,.5,56),0x5FE6F0,M.Neon) end
    -- the hotels from afar: boxes with bands in their colours
    local function silhouette(id,cf) local q=FAR[id] local f=Instance.new("Folder") f.Name="Far_"..id local w,d,n=q[2],q[3],q[4] local h=15+n*11.5 part(f,cf*C(0,h/2,0),V(w,h,d),q[1]) for k=0,n-1 do part(f,cf*C(0,15+k*11.5+1,0),V(w+.8,1.8,d+.8),q[5]) part(f,cf*C(0,15+k*11.5+9.8,0),V(w+3,.6,d+3),CREAM) for i=-1,1 do part(f,cf*C(i*w*.29,15+k*11.5+5.6,d/2),V(w*.2,5,.3),0x4F8C9E) end end part(f,cf*C(0,4.6,d/2),V(w*.8,7,.4),0xF2C98A) return f end
    local far,homes={},{} for _,h in ipairs(Coral.HOTELS) do far[h[1]]=silhouette(h[1],O*C(h[2],0,836)) if not h.home then far[h[1]].Parent=base end end homes.pelican=far.deco_pelican
    do local f=Instance.new("Folder") f.Name="Far_azur" local b=O*C(5384,1,1010)*A(0,pi,0) part(f,b*C(0,11.4,0),V(74,24,46),CREAM) part(f,b*C(0,23,-3),V(92,1.6,70),0xFFFFFF) part(f,b*C(0,11.6,3),V(86,1.4,58),CORAL) part(f,b*C(-21.5,13,24),V(12,27,12),0xA9E2E6) part(f,b*C(0,13,-22.6),V(68,19,1),0x4F8C9E) part(f,b*C(-16,30,-2),V(28,8,22),0xBFE3E8) part(f,b*C(0,-.3,-37),V(100,.7,29),0xE9E1D2) part(f,b*C(-8,.1,-39),V(46,.3,16),0x35B4C8) homes.azur=f end
    local old=G.farHouse function G.farHouse(id,on) local f=homes[id] if f then if (f.Parent~=nil)~=on then f.Parent=on and base or nil end elseif old then old(id,on) end end
    -- ===== baked things: near by the model, else nothing (hotels: their boxes)
    local things=Coral.things() for i,s in ipairs(Coral.SHADES) do things[#things+1]={model="bay_shade",cf=C(s[1],0,s[2])*A(0,s[3]+pi,0),far=300,small=i} end
    for i=1,4 do things[#things+1]={model="bay_ski",cf=C(4470+(i<3 and -1 or 1)*37,-6,1274+(i%2)*14)*A(0,(i<3 and -1 or 1)*pi/2,0),far=300} end
    for i,g in ipairs(Coral.GATES) do for _,s in ipairs({-1,1}) do things[#things+1]={model="bay_buoy",cf=C(g[1]-g.dz*Coral.WIDE*s,-6,g[2]+g.dx*Coral.WIDE*s)*A(0,i,0),far=900} end end
    local function dress(t) local src=shelf and shelf:FindFirstChild(t.model) if not src then return false end local m=Instance.new("Model") m.Name="Coral_"..t.model local t0=os.clock() if c.Rooms.dress(m,src,O*t.cf,function() if os.clock()-t0>.002 then pause() t0=os.clock() end end)==0 then m:Destroy() return false end if t.hotel then for _,p in ipairs(m:GetChildren()) do p.CastShadow=(G.quality or 2)>=3 end end m.Parent=top t.m=m return true end
    local function look(ex,ez) -- one new model in a frame, the nearest first
        local q=G.quality or 2 local reach=({.55,.75,1,1.15})[q] local shades=({9,20,44,99})[q] local best,bd local moved=0
        for _,t in ipairs(things) do local p=t.cf.Position local d=math.sqrt((p.X-ex)^2+(p.Z-ez)^2) local lim=t.far*reach if t.small and t.small%ceil(#Coral.SHADES/min(shades,#Coral.SHADES))~=0 and shades<#Coral.SHADES then lim=0 end
            local on=d<lim+(t.m and t.m.Parent and 40 or 0) if t.m then if (t.m.Parent~=nil)~=on and moved<3 then moved+=1 t.m.Parent=on and top or nil end elseif on and (not bd or d<bd) then best,bd=t,d end if t.hotel then local f=far[t.model] local box=not (t.m and t.m.Parent) if (f.Parent~=nil)~=box then f.Parent=box and base or nil end end end
        if best and not K.dressing then K.dressing=true task.spawn(function() local ok,err=pcall(dress,best) K.dressing=nil if not ok then warn("[NYD] coral thing: "..tostring(err)) end end) end -- R119: in small bites, a hotel cost 10 ms
    end
    K.things=things
    -- ===== near by: palms, lines, gardens, the lot, the pier
    local BUILD={} local function q_(n) return (G.quality or 2)>=3 and n or n*2 end
    local function palm(f,x,z,i,y) local h=G.hills if h and h.leaves and h.leaves() then h.grow(f,i%4==3 and "fir" or "linden",x,(y or 0)-.2,z,16+i*5%4*2,i*2.4) end end --[[R154: no palms round New York]]
    local function lamp(f,x,z,lit) part(f,O*C(x,6.5,z),V(.5,13,.5),CREAM,M.Metal) part(f,O*C(x,1.2,z),V(1.2,2.4,1.2),TEAL) local l=part(f,O*C(x,13.6,z),V(2.4,2.4,2.4),0xFFF0D2,M.Neon,{shape=Enum.PartType.Ball}) if lit then night(l,34,1.1) end end
    local function pond(f,x,z,w,d) part(f,O*C(x,.18,z),V(w+3,.36,d+3),CREAM,M.Marble) part(f,O*C(x,.26,z),V(w,.3,d),0x39C3D6,M.Glass,{alpha=.12}).Reflectance=.12 local l=part(f,O*C(x,.5,z),V(.2,.2,.2),0,nil,{alpha=1}) night(l,20,1.3,0x7FE6F4) end
    function BUILD.drive(f)
        local q=G.quality or 2 local step=q>=3 and 44 or q==2 and 66 or 110
        for x=3500,5420,40 do part(f,O*C(x,.075,900),V(20,.05,.5),0xF5C265) end for _,s in ipairs({-1,1}) do part(f,O*C(4460,.075,900+s*17.2),V(1900,.05,.45),CREAM) part(f,O*C(4460,.12,900+s*18.1),V(1920,.36,1),0xF2EEE4,M.Concrete) end
        for x=3640,5290,40 do part(f,O*C(x,.07,690),V(20,.05,.5),0xF5C265) end
        for _,x in ipairs(Coral.CROSS) do for i=-3,3 do part(f,O*C(x+24+0,.08,900+i*4.6),V(6,.05,2.4),CREAM) end end pause()
        for _,s in ipairs({-1,1}) do part(f,O*C(4400,.05,900+s*22.4),V(1840,.16,1.4),CORAL,M.Marble) part(f,O*C(4400,.05,900+s*24.6),V(1840,.16,1.4),TEAL,M.Marble) end -- bands of the pavement
        part(f,O*C(4400,.1,943),V(1840,.3,26),0xC49A6C,M.WoodPlanks) part(f,O*C(4400,.3,956.4),V(1840,.5,.8),CREAM) -- the boardwalk
        local n=0 for x=3530,5300,step do n+=1 for _,s in ipairs({-1,1}) do local clear=true for _,k in ipairs(Coral.CROSS) do if abs(x-k)<30 and s<0 then clear=false end end if s<0 and x>4540 and x<4820 and (abs(x-4570)<20 or abs(x-4790)<20) then clear=false end if s<0 and abs(x-4038)<16 or s>0 and abs(x-3560)<34 then clear=false end if clear then palm(f,x,900+s*(s<0 and 27 or 28),n*2+s) end end if n%4==0 then pause() end end
        for x=3552,5290,q>=2 and 88 or 176 do if abs(x-3560)>24 then lamp(f,x,926.6,x%176<88) end if abs(x-4038)>14 and abs(x-3640)>30 and abs(x-4470)>30 then lamp(f,x+20,873.6,x%176>=88 and q>=3) end end pause()
        if q>=2 then for x=3492,5316,24 do if abs(x-3560)<22 then continue end part(f,O*C(x,1.1,929),V(.9,2.2,.9),CREAM,nil,{shape=Enum.PartType.Block}) part(f,O*C(x,2.3,929),V(1,.3,1),CORAL) end end pause()
        for i,x in ipairs({3600,3780,3930,4150,4330,4520,4720,4900,5120,5240}) do local b=O*C(x,0,934) part(f,b*C(0,1.7,0),V(8,.4,2.4),0x8A5F3F,M.WoodPlanks) for _,s in ipairs({-1,1}) do part(f,b*C(s*3,.9,0),V(.5,1.7,2),TEAL) end part(f,b*C(0,3,-1),V(8,1.4,.3),0x8A5F3F,M.WoodPlanks) if i%3==0 then pause() end end
        -- gardens between the houses: lawns, pools, hedges
        local h=Coral.HOTELS for i=0,#h do local x=i==0 and 3672 or i==#h and 4436 or (h[i][2]+h[i+1][2])/2 local w=i==0 and 20 or i==#h and 22 or 56 if x~=4056 then part(f,O*C(x,.06,832),V(w,.2,66),0x78854E,M.Grass) if w>40 and i~=3 then pond(f,x,838,26,30) palm(f,x-19,858,i) palm(f,x+19,812,i+5) end end end part(f,O*C(4400-354,.07,760),V(768,.2,70),0x78854E,M.Grass) pause()
        for i=0,7 do palm(f,3690+i*102,744+(i%2)*26,i+20) if i%3==2 then pause() end end for i=0,3 do pond(f,3760+i*186,766,58,22) end
        part(f,O*C(5074,.07,790),V(420,.2,152),0x78854E,M.Grass) for i=0,8 do palm(f,4890+i*44,742+(i*37)%96,i+40) end pond(f,5060,800,110,46) part(f,O*C(5060,.5,800),V(26,1,26),0x78854E,M.Grass,{shape=Enum.PartType.Block}) palm(f,5060,800,3,.6) pause()
        -- the lagoon: a promenade, lamps, the club of the marina
        part(f,O*C(4520,.1,552),V(2070,.3,22),0xC49A6C,M.WoodPlanks) part(f,O*C(4520,.05,616),V(2070,.16,104),0x78854E,M.Grass) for x=3530,5520,q>=2 and 96 or 190 do lamp(f,x,566,x%192<96) palm(f,x+46,640,x) if x%288<96 then pause() end end
        local club=O*C(3960,0,602) part(f,club*C(0,7,0),V(66,14,30),CREAM,nil,{shadow=true}) part(f,club*C(0,14.8,0),V(78,1.6,42),0xFFFFFF) part(f,club*C(0,15.8,0),V(78.6,.5,42.6),TEAL) for _,s in ipairs({-1,1}) do part(f,club*C(0,6.4,s*15.1),V(56,9,.3),0x4F8C9E,M.Glass,{alpha=.15}) end local b=part(f,club*C(0,19,15),V(44,5,.8),0x1F5A66) text(b,N.Back,"MARINA CLUB",0xFFE3C2,Enum.Font.FredokaOne) R.space.add(club*C(0,7,0),V(66,14,30),M.Concrete)
        part(f,O*C(5455,.06,930),V(18,.12,26),0x4A4E54,M.Asphalt) local g=part(f,O*C(4038,6.7,848),V(19.4,13.4,19.6),0xBFE3D6) g.Name="GateHouse" part(f,O*C(5455,6.7,950),V(19.4,13.4,13),CREAM)
    end
    function BUILD.beach(f)
        for _,s in ipairs({-1,1}) do for z=1086,1262,q_(22) do part(f,O*C(4470+s*7.6,-3,z),V(1.2,9,1.2),0x9A7B57,M.Wood) part(f,O*C(4470+s*7.8,2.2,z),V(.5,3.6,.5),CREAM) end part(f,O*C(4470+s*7.8,3.7,1174),V(.5,.3,178),CREAM) part(f,O*C(4470+s*7.8,2.2,1174),V(.2,.2,178),CREAM) part(f,O*C(4470+s*31.8,3.7,1285),V(.5,.3,44),CREAM) part(f,O*C(4470+s*20,3.7,1263.2),V(24,.3,.5),CREAM) for z=1266,1304,12 do part(f,O*C(4470+s*31.8,1.9,z),V(.5,3.6,.5),CREAM) end end
        for z=970,1250,56 do local l=part(f,O*C(4470+(z%112<56 and 7.6 or -7.6),7,z),V(.4,9,.4),CREAM,M.Metal) night(part(f,l.CFrame*C(0,5,0),V(1.5,1.5,1.5),0xFFF0D2,M.Neon,{shape=Enum.PartType.Ball}),30,1.1) end pause()
        local g=O*C(4470,0,1264) for _,s in ipairs({-1,1}) do part(f,g*C(s*9.4,8,0),V(1.4,16,1.4),TEAL) end local b=part(f,g*C(0,15,0),V(30,5.4,1),0x1F5A66) for _,k in ipairs({N.Front,N.Back}) do text(b,k,"BAY 9  •  ГИДРОЦИКЛЫ",0xFFE3C2,Enum.Font.FredokaOne) end part(f,g*C(0,12,0),V(30,.4,1.4),0xFF7F9F,M.Neon) part(f,g*C(0,18,0),V(30,.4,1.4),0x5FE6F0,M.Neon)
        for _,r in ipairs(Coral.RAMPS) do local w=O*C(r.x,0,r.z)*A(0,-r.yaw,0) local an=math.atan(r.h/r.l) local len=math.sqrt(r.h^2+r.l^2) for i=0,4 do part(f,w*C(0,-6.5+r.h*(i+.5)/5-.75,r.l/2-(i+.5)*r.l/5)*A(an,0,0),V(r.w,1.4,len/5+.1),i%2==0 and CORAL or CREAM) end for _,s in ipairs({-1,1}) do part(f,w*C(s*(r.w/2+.8),-3.6,0)*A(an,0,0),V(2,2,len),TEAL,nil,{shape=Enum.PartType.Block}) end part(f,w*C(0,-3.2,-r.l/2+1.4),V(r.w,r.h-.8,1.6),0xE9E1D2) end pause()
        -- a volleyball court, a wreck of a boat full of flowers, flags
        local v=O*C(4720,.05,1010) for _,s in ipairs({-1,1}) do part(f,v*C(0,4.6,s*15),V(.6,9.2,.6),CREAM) part(f,v*C(s*29,.05,0),V(.6,.1,30),CORAL) part(f,v*C(0,.05,s*15),V(58,.1,.6),CORAL) end part(f,v*C(0,7.2,0),V(.12,3,29.6),0xFFFFFF,M.Fabric,{alpha=.45}) part(f,v*C(0,8.7,0),V(.3,.3,29.8),SUN) local ball=part(f,v*C(9,1.2,4),V(2.2,2.2,2.2),SUN,nil,{shape=Enum.PartType.Ball})
        for i,x in ipairs({3600,3900,4350,4820,5200}) do part(f,O*C(x,8,962),V(.4,16,.4),CREAM) part(f,O*C(x+2.6,13.4,962),V(5,4,.1),({CORAL,TEAL,SUN})[i%3+1],M.Fabric) end pause()
        for i,q in ipairs({{4226,1008,pi,"idle"},{4240,1009,pi+.3,"phone"},{3712,1052,.4,"idle"},{4470,1240,pi,"phone"},{4600,944,1.4,"talk"},{4604,945,-1.6,"talk"},{3860,943,0,"idle"},{5010,944,pi,"phone"},{4736,1004,1.2,"idle"},{4704,1016,-1.8,"idle"}}) do if i<=(({2,5,8,10})[G.quality or 2]) then pcall(c.Peds.actor,f,140+i,O*C(q[1],.1,q[2])*A(0,q[3]+pi,0),q[4]) pause() end end
    end
    function BUILD.lot(f) -- the place of the car meet: bays of light, the stage with its screen, strings of lamps
        local q=Coral.LOT local at=O*C(q.x,.08,q.z)
        part(f,at*C(0,0,0),V(q.hx*2-6,.05,q.hz*2-6),0x24282E,M.Asphalt) for _,s in ipairs({-1,1}) do part(f,at*C(0,.05,s*(q.hz-2)),V(q.hx*2,.12,.7),CORAL,M.Neon) part(f,at*C(s*(q.hx-1),.05,0),V(.7,.12,q.hz*2),TEAL,M.Neon) end
        for i,s in ipairs(Coral.SPOTS) do local b=O*C(s.x,.12,s.z)*A(0,s.yaw,0) for _,k in ipairs({-1,1}) do part(f,b*C(k*7,0,0),V(.4,.1,20),i%2==0 and 0xFF8FA8 or 0x5FE6F0,M.Neon) end part(f,b*C(0,0,10),V(14.4,.1,.4),i%2==0 and 0xFF8FA8 or 0x5FE6F0,M.Neon) end pause()
        local st=O*C(q.x,0,q.z-65.2) part(f,O*C(q.x,1.4,q.z-60),V(84,2.8,14),0x1F5A66,nil,{shadow=true}) part(f,O*C(q.x,2.9,q.z-60),V(85,.3,15),CREAM) for _,s in ipairs({-1,1}) do part(f,st*C(s*41,14,0),V(1.6,28,1.6),0x8A909C,M.Metal) for k=0,6 do part(f,st*C(s*41,2+k*4,.9),V(2.4,.4,.4),0x8A909C,M.Metal) end end part(f,st*C(0,28,0),V(86,1.6,1.6),0x8A909C,M.Metal)
        local screen=part(f,st*C(0,16.4,-.2),V(78,21,.8),0x0D1620) screen.Name="MeetScreen" part(f,st*C(0,5.4,.2),V(79,.6,1),0xFF7F9F,M.Neon) part(f,st*C(0,27.2,.2),V(79,.6,1),0x5FE6F0,M.Neon)
        local g=Instance.new("SurfaceGui") g.Face=N.Back g.SizingMode=Enum.SurfaceGuiSizingMode.PixelsPerStud g.PixelsPerStud=12 g.LightInfluence=0 g.MaxDistance=520 g.Parent=screen
        local function line(y,h,size,color,font) local t=Instance.new("TextLabel") t.BackgroundTransparency=1 t.Position=UDim2.fromOffset(20,y) t.Size=UDim2.fromOffset(896,h) t.Font=font or Enum.Font.GothamBold t.TextSize=size t.TextColor3=rgb(color) t.Text="" t.TextTruncate=Enum.TextTruncate.AtEnd t.Parent=g return t end
        K.screen={line(14,50,46,0xFFE3C2,Enum.Font.FredokaOne),line(70,40,34,0x9FF6E0),line(116,34,26,0xF4F8FC),line(150,34,26,0xF4F8FC),line(184,34,26,0xF4F8FC),line(214,30,22,0x9DB0C2)} pause()
        for _,s in ipairs({-1,1}) do part(f,at*C(s*160,11,62),V(.7,22,.7),CREAM,M.Metal) part(f,at*C(s*160,11,0),V(.7,22,.7),CREAM,M.Metal) end
        for r=0,1 do for i=-9,9 do local t=(i+9)/18 local l=part(f,at*C(i*17.6,21.6-5.4*4*t*(1-t)*.6,r*62),V(1,1,1),({0xFFE0A8,0xFF9FB4,0x9FF0F4})[i%3+1],M.Neon,{shape=Enum.PartType.Ball}) if i%5==0 then night(l,34,.9) end end end pause()
        for _,s in ipairs({-1,1}) do for k=0,2 do part(f,st*C(s*(46+k*.6),3+k*4.4,3),V(5,4.2,4.6),0x15181C,nil,{shadow=true}) part(f,st*C(s*(46+k*.6),3+k*4.4,5.4),V(3.4,3.4,.2),0x3A3F46,nil,{shape=Enum.PartType.Block}) end end
        local n=part(f,O*C(q.x,14,q.z+q.hz+3),V(52,6,.8),0x1F5A66) for _,s in ipairs({-1,1}) do part(f,O*C(q.x+s*24,7,q.z+q.hz+3),V(1.2,14,1.2),TEAL) end for _,k in ipairs({N.Front,N.Back}) do text(n,k,"АВТОСХОДКА",0xFFE3C2,Enum.Font.FredokaOne) end part(f,O*C(q.x,17.6,q.z+q.hz+3),V(52,.4,1.2),0xFF7F9F,M.Neon)
        K.locals()
    end
    local function zone(name,on)
        local z=K.zones[name]
        if on and not z then local f=Instance.new("Folder") f.Name="NYDCoral_"..name K.zones[name]={f=f} f.Parent=top
            task.spawn(function() if c.Park.slice then c.Park.slice() end local ok,err=pcall(BUILD[name],f) if not ok and f.Parent then warn("[NYD] coral "..name..": "..tostring(err)) end if K.zones[name] and K.zones[name].f==f then K.zones[name].done=true end end)
        elseif not on and z and z.done then G.raze(z.f) K.zones[name]=nil if name=="lot" then K.screen=nil end end
    end
    -- ===== the car meet
    local net local meet,cars={},{} local function read() local s=workspace:GetAttribute("NYDMeet") if type(s)~="string" then return nil end local st,till=s:match("st=(%a+);t=([%d%.]+)") return st and {st=st,left=max(0,tonumber(till)-clock())} or nil end K.meet=read
    local function clear() for _,m in ipairs(meet) do m:Destroy() end table.clear(meet) end
    function K.locals() -- the cars of the locals stand in the back row while the meet lasts
        clear() local s=read() if not s or not K.zones.lot or not G.trafficModel3 then return end
        for i,q in ipairs(Coral.LOCALS) do if i<=((G.quality or 2)>=2 and 4 or 2) then local p=Coral.SPOTS[i+1] local ok,m=pcall(G.trafficModel3,q.car,q.paint) if ok and m then m.Name="MeetCar" m:PivotTo(O*C(p.x,.14,p.z)*A(0,p.yaw,0)) m.Parent=top meet[#meet+1]=m end pause() end end
    end
    local gui=Instance.new("ScreenGui") gui.Name="NYDCoralUI" gui.ResetOnSpawn=false gui.IgnoreGuiInset=true gui.DisplayOrder=58 gui.Enabled=false gui.Parent=player:WaitForChild("PlayerGui") K.gui=gui
    local card=Instance.new("Frame") card.Name="VoteCard" card.AnchorPoint=Vector2.new(.5,1) card.BackgroundColor3=rgb(0x0D1218) card.BackgroundTransparency=.06 card.BorderSizePixel=0 card.Size=UDim2.fromOffset(560,236) card.Parent=gui do local u=Instance.new("UICorner") u.CornerRadius=UDim.new(0,16) u.Parent=card end local scale=Instance.new("UIScale") scale.Parent=card
    local function label(x,y,w,h,size,color,font,align) local t=Instance.new("TextLabel") t.BackgroundTransparency=1 t.Position=UDim2.fromOffset(x,y) t.Size=UDim2.fromOffset(w,h) t.TextSize=size t.Font=font or Enum.Font.GothamBold t.TextColor3=rgb(color) t.TextXAlignment=align or Enum.TextXAlignment.Left t.TextTruncate=Enum.TextTruncate.AtEnd t.Text="" t.Parent=card return t end
    local head,sub=label(20,12,400,24,18,0xF4F8FC,Enum.Font.GothamBlack),label(20,36,430,18,13,0x9DB0C2) local tick_=label(440,12,100,28,24,0xFFB03A,Enum.Font.GothamBlack,Enum.TextXAlignment.Right) local rows={}
    for i=1,8 do local b=Instance.new("TextButton") b.Name="Vote"..i b.Position=UDim2.fromOffset(14+((i-1)%2)*268,62+floor((i-1)/2)*42) b.Size=UDim2.fromOffset(262,38) b.BackgroundColor3=rgb(0x233042) b.BorderSizePixel=0 b.AutoButtonColor=true b.Selectable=false b.Text="" b.Parent=card local u=Instance.new("UICorner") u.CornerRadius=UDim.new(0,10) u.Parent=b
        local a=Instance.new("TextLabel") a.BackgroundTransparency=1 a.Position=UDim2.fromOffset(12,3) a.Size=UDim2.new(1,-24,0,18) a.Font=Enum.Font.GothamBlack a.TextSize=14 a.TextColor3=rgb(0xF4F8FC) a.TextXAlignment=Enum.TextXAlignment.Left a.TextTruncate=Enum.TextTruncate.AtEnd a.Parent=b local d=a:Clone() d.Position=UDim2.fromOffset(12,19) d.Size=UDim2.new(1,-24,0,15) d.TextSize=12 d.Font=Enum.Font.GothamMedium d.TextColor3=rgb(0x9DB0C2) d.Parent=b
        b.Activated:Connect(function() if net and not K.voted and cars[i] and cars[i].u~=player.UserId then K.voted=i net:FireServer("vote",i) K.paint() end end) rows[i]={b=b,a=a,d=d} end
    function K.close() K.hide=true K.paint() end local x_=Instance.new("TextButton") x_.Name="VoteClose" x_.AnchorPoint=Vector2.new(1,0) x_.Position=UDim2.new(1,14,0,-14) x_.Size=UDim2.fromOffset(40,40) x_.BackgroundColor3=rgb(0x2B3645) x_.BorderSizePixel=0 x_.Font=Enum.Font.GothamBlack x_.TextSize=18 x_.TextColor3=rgb(0xF4F8FC) x_.Text="×" x_.Selectable=false x_.Parent=card do local u=Instance.new("UICorner") u.CornerRadius=UDim.new(.5,0) u.Parent=x_ end x_.Activated:Connect(function() K.close() end)
    local function near() local r=player.Character and player.Character:FindFirstChild("HumanoidRootPart") local v=c.car() local p=street.on and r and r.Position or v and V(v.x,0,v.z) if not p then return false end local q=Coral.LOT return abs(p.X-X-q.x)<q.hx+120 and abs(p.Z-q.z)<q.hz+120 end
    function K.paint()
        local s=read() local on=s~=nil and (s.st=="vote" or s.st=="over") and #cars>0 and not K.hide and (K.near or K.voted~=nil) if gui.Enabled~=on then gui.Enabled=on end if not on then return end
        local vp=workspace.CurrentCamera.ViewportSize local tall=vp.X<vp.Y local n=ceil(#cars/2) card.Size=UDim2.fromOffset(560,70+n*42) scale.Scale=tall and clamp((vp.X-24)/590,.5,1.1) or clamp(min(vp.X/1100,vp.Y/620),.6,1.15) card.Position=UDim2.new(.5,0,1,tall and -150 or -max(18,vp.Y*.035))
        head.Text=s.st=="vote" and (K.voted and "ГОЛОС ОТДАН" or "ЧЬЯ МАШИНА ЛУЧШЕ?") or "ИТОГИ АВТОСХОДКИ" sub.Text=s.st=="vote" and (K.voted and "Ждём остальных" or "За голос "..cash(Coral.VOTED).."  •  за себя нельзя") or "Очки: класс машины, тюнинг, целый кузов и голоса" tick_.Text=s.st=="vote" and tostring(ceil(s.left)) or ""
        for i,r in ipairs(rows) do local e=cars[i] if r.b.Visible~=(e~=nil) then r.b.Visible=e~=nil end if e then local me=e.u==player.UserId r.a.Text=(s.st=="over" and i..".  " or "")..e.n..(me and "  (ВЫ)" or "") r.d.Text=(e.c~="" and e.c or "местный").. (s.st=="over" and e.s and "   •   "..e.s.." ОЧКОВ" or e.v>0 and "   •   голосов: "..e.v or "") r.b.BackgroundColor3=rgb(K.voted==i and 0xB9822A or s.st=="over" and i==1 and 0x8A6A1E or me and 0x1E3A36 or 0x233042) end end
    end
    local on={}
    function on.meet(what,a,b,d)
        if what=="soon" then c.say("АВТОСХОДКА ЧЕРЕЗ МИНУТУ","CORAL BAY  •  ПРИЕЗЖАЙТЕ НА СВОЕЙ ЛУЧШЕЙ МАШИНЕ",5,0xFFB4A6)
        elseif what=="open" then K.voted=nil K.hide=nil cars={} if not near() and (player:GetAttribute("Wanted") or 0)==0 then c.ask({name="NYDMeetAsk",title="Автосходка в CORAL BAY началась",sub="Победителю "..cash(Coral.PRIZE[1])..", каждому участнику "..cash(Coral.CAME),yes="ЕХАТЬ",no="НЕ СЕЙЧАС",sec=20},function(yes) if yes then c.go({kind="mark",icon="●",name="АВТОСХОДКА",p=V(X+Coral.LOT.x,0,Coral.LOT.z+Coral.LOT.hz+12)}) end end) else c.say("АВТОСХОДКА НАЧАЛАСЬ","ПОСТАВЬТЕ СВОЮ МАШИНУ НА ПЛОЩАДКУ",5,0xFFB4A6) end K.locals()
        elseif what=="in" then c.say("ВЫ В СПИСКЕ: "..tostring(a),"СКОРО ГОЛОСОВАНИЕ",4,0x9BE36C) c.chime()
        elseif what=="vote" then K.voted=nil K.hide=nil K.near=near() if K.near then c.say("ГОЛОСОВАНИЕ","ВЫБЕРИТЕ ЛУЧШУЮ МАШИНУ",3) end
        elseif what=="cars" then cars=type(a)=="table" and a or {}
        elseif what=="place" then K.near=true c.say(a==1 and "ВЫ ПОБЕДИЛИ!" or "МЕСТО "..a.." ИЗ "..b,"+"..cash(d),5,a==1 and 0xFFC24A or 0x9BE36C) c.chime() end
        K.paint()
    end
    -- ===== the slalom
    local race local arrow do arrow=Instance.new("Folder") arrow.Name="Next" local hoop=part(arrow,C(),V(1,.8,.8),0xFFC24A,M.Neon) hoop.Name="Bar" for _,s in ipairs({-1,1}) do local p=part(arrow,C(),V(1.4,15,1.4),0xFFC24A,M.Neon) p.Name="Post"..s end for i=1,3 do for _,s in ipairs({-1,1}) do part(arrow,C(),V(.8,.5,5),0xFFFFFF,M.Neon).Name="V"..i..s end end end
    local function mark(i) local g=Coral.GATES[i] local f=O*CFrame.lookAt(V(g[1],-6,g[2]),V(g[1]+g.dx,-6,g[2]+g.dz)) arrow.Bar.Size=V(Coral.WIDE*2+1.4,1.4,1.4) arrow.Bar.CFrame=f*C(0,15,0) for _,s in ipairs({-1,1}) do arrow["Post"..s].CFrame=f*C(s*Coral.WIDE,7.5,0) for k=1,3 do arrow["V"..k..s].CFrame=f*C(s*1.7,17.6+k*.01,-k*2.6)*A(0,-s*.75,0) end end arrow.Parent=top K.mark=i end
    function on.ski(what,a,b,d,e,g)
        if what=="go" then race={t0=a,i=2,lap=1} mark(2) c.say("ПОЕХАЛИ!","ЗОЛОТО: "..Coral.time(Coral.MEDALS[1][2]),2,0xFFC24A) c.chime() elseif what=="gate" then if race then race.i,race.lap=a,b mark(a) if a==1 or a%4==0 then c.chime() end end
        elseif what=="off" then if race then race=nil c.say("ЗАЕЗД ОСТАНОВЛЕН","НАЧАТЬ СНОВА: ПЕРВЫЕ ВОРОТА",2.4) end mark(1)
        elseif what=="done" then race=nil mark(1) K.last=a local m=Coral.MEDALS[b] c.say((m and m[1] or "ФИНИШ").."   "..Coral.time(a),"+"..cash(d)..(g and "  •  РЕКОРД СЕРВЕРА" or e and "  •  ЛИЧНЫЙ РЕКОРД" or ""),5,b==1 and 0xFFC24A or 0x9BE36C) c.chime() if e then player:SetAttribute("SkiBest",a) end end
    end
    -- ===== treasures
    local signal local beepAt,heat=0,nil
    function on.seek(what,a,b,d,e,cf)
        if what=="on" then c.say("ИЩИТЕ КЛАД","ЧЕМ ЧАЩЕ СИГНАЛ, ТЕМ БЛИЖЕ",4,0xF2C86A) elseif what=="found" then c.say(a..(d and "  •  НОВАЯ НАХОДКА" or ""),"+"..cash(b).."  •  КОЛЛЕКЦИЯ "..e.." ИЗ "..#Coral.FINDS,4,0xF2C86A) c.chime() K.dug=cf and O*C(cf.Position) or nil if cf then local h=part(top,C(cf.X,.05,cf.Z)*A(0,0,pi/2),V(.2,4.6,4.6),0xB99B66,M.Sand,{shape=Enum.PartType.Cylinder}) task.delay(40,function() h:Destroy() end) end
        elseif what=="set" then c.say("ВСЯ КОЛЛЕКЦИЯ ПЛЯЖА","+"..cash(a),6,0xFFC24A) end
    end
    local function detect(dt)
        local h=player:GetAttribute("BayHeat") if h~=heat then if h and not heat then beepAt=0 end heat=h end local gui_=K.meter
        if not h then if gui_ then gui_:Destroy() K.meter=nil end return end
        local ch=player.Character local m=ch and ch:FindFirstChild("BayDetector") local disc=m and m:FindFirstChild("Disc") if not disc then return end
        if not gui_ or gui_.Adornee~=disc then if gui_ then gui_:Destroy() end gui_=Instance.new("BillboardGui") gui_.Name="NYDHeat" gui_.Adornee=disc gui_.Size=UDim2.fromOffset(112,14) gui_.StudsOffsetWorldSpace=V(0,1.5,0) gui_.AlwaysOnTop=true gui_.Parent=player.PlayerGui for i=1,6 do local q=Instance.new("Frame") q.Name="B"..i q.Position=UDim2.fromScale((i-1)/6,0) q.Size=UDim2.new(1/6,-4,1,0) q.BorderSizePixel=0 q.Parent=gui_ local u=Instance.new("UICorner") u.CornerRadius=UDim.new(0,4) u.Parent=q end K.meter=gui_ end
        local lit=ceil(h*6-.01) if K.lit~=lit or gui_:GetAttribute("L")~=lit then K.lit=lit gui_:SetAttribute("L",lit) for i=1,6 do gui_["B"..i].BackgroundColor3=rgb(i<=lit and (i<3 and 0x5FB8E6 or i<5 and 0xF2C86A or 0xFF6A4A) or 0x2B3645) gui_["B"..i].BackgroundTransparency=i<=lit and 0 or .4 end end
        beepAt-=dt if beepAt<=0 then beepAt=max(.12,1.5-1.42*h) if not G.muted then signal=signal or Instance.new("Sound") if signal.SoundId=="" then signal.Name="Detector" signal.SoundId="rbxasset://sounds/electronicpingshort.wav" signal.Volume=.32 signal.Parent=game:GetService("SoundService") end signal.PlaybackSpeed=.9+h*.7 signal:Play() end end
    end
    K.on=on
    task.spawn(function() net=c.store:WaitForChild("CoralNet",120) if net then net.OnClientEvent:Connect(function(op,...) if op=="row" then c.row(...) elseif on[op] then on[op](...) end end) net:FireServer("hello") end end)
    -- the pins of the map
    function K.pins(out) out[#out+1]={key="bayski",icon="race",color=TEAL,name="ГИДРОЦИКЛЫ",x=X+4470,z=1240} local s=read() out[#out+1]={key="baymeet",icon="mycar",color=s and 0xFFC24A or CORAL,name=s and "АВТОСХОДКА: ИДЁТ" or "АВТОСХОДКА",x=X+Coral.LOT.x,z=Coral.LOT.z} end
    -- the screen over the lot
    local function board()
        local l=K.screen if not l or not l[1].Parent then return end local s=read() local t=clock() local left=Coral.next(t)
        l[1].Text=s and (s.st=="open" and "АВТОСХОДКА: СБОР   "..Coral.time(s.left):sub(1,4) or s.st=="vote" and "ГОЛОСОВАНИЕ   "..ceil(s.left) or "ИТОГИ") or "АВТОСХОДКА ЧЕРЕЗ  "..string.format("%d:%02d",floor(left/60),floor(left%60))
        if s and #cars>0 then l[2].Text=s.st=="over" and "ПОБЕДИЛ "..cars[1].n or "УЧАСТНИКОВ: "..#cars for i=1,3 do local e=cars[i] l[2+i].Text=e and i..".  "..e.n..(e.c~="" and "   "..e.c or "") or "" end l[6].Text="" else
            local best=workspace:GetAttribute("NYDMeetBest") local a,b=string.match(best or "","^(.-);(.-);") l[2].Text=a and "ПОСЛЕДНИЙ ПОБЕДИТЕЛЬ: "..a or "ПЕРВОЕ МЕСТО: "..cash(Coral.PRIZE[1]) l[3].Text=b and b~="" and b or "Поставьте свою машину на площадку, когда начнётся сбор" local n,w=string.match(workspace:GetAttribute("NYDSki") or "","^(.-);([%d%.]+)$") l[4].Text="СЛАЛОМ НА ГИДРОЦИКЛАХ" l[5].Text=n and "Рекорд сервера: "..n.."   "..Coral.time(tonumber(w)) or "Золото: быстрее "..Coral.time(Coral.MEDALS[1][2]) local mine=player:GetAttribute("SkiBest") l[6].Text=mine and "Ваш лучший круг: "..Coral.time(mine) or "" end
    end
    -- ===== every frame
    local frame=0
    function K.tick(eye,dt)
        frame+=1 local x,z=eye.X-X,eye.Z local L=Coral.LAND local dx,dz=max(0,L[1]-x,x-L[3]),max(0,L[2]-z,z-1700) local far2=dx*dx+dz*dz K.far2=far2
        if frame%6==0 and far2<1500^2 then look(x,z) end
        if frame%20==0 then
            local q=({520,720,980,1200})[G.quality or 2] zone("drive",far2<(q+(K.zones.drive and 140 or 0))^2) zone("beach",far2<(q*.8+(K.zones.beach and 140 or 0))^2 and z>560) zone("lot",(x-Coral.LOT.x)^2+(z-Coral.LOT.z)^2<(K.zones.lot and 900 or 760)^2)
            if K.world==nil then local cp=c.copter() if cp and cp.world then K.world=cp.world cp.world.ramp=function(a,b) return Coral.ramp(a-X,b) end cp.race=function() if not race then return nil end return string.format("ВОРОТА %d / %d     %s",(race.lap-1)*#Coral.GATES+race.i-1,Coral.LAPS*#Coral.GATES,Coral.time(max(0,clock()-race.t0))) end end end
            local s=read() if #meet>0 and not s then clear() end if K.st~=(s and s.st) then K.st=s and s.st if s and s.st=="over" then K.near=K.near or near() end K.paint() elseif gui.Enabled then K.paint() end board()
            local cp=c.copter() local on_=cp and cp.flying and cp.flying.m and cp.flying.m.ski if on_ and not K.riding then K.riding=true mark(1) elseif not on_ and K.riding then K.riding=nil race=nil arrow.Parent=nil end
            if K.surf==nil and far2<700^2 then local h=part(top,O*C(4400,1,1090),V(1,1,1),0,nil,{alpha=1}) local snd=Instance.new("Sound") snd.Name="CoralSurf" snd.SoundId=View.SURF snd.Looped=true snd.Volume=0 snd.Parent=h K.surf={h=h,s=snd} pcall(function() snd:Play() end) end
            if K.surf then local near_=clamp(1-max(0,abs(z-1100)-60)/260,0,1)*(far2<200^2 and 1 or 0) K.surf.s.Volume=G.muted and 0 or .34*near_ K.surf.h.CFrame=O*C(clamp(x,3500,5540),1,max(1090,z)) end
        end
        detect(dt)
    end
    mark(1) arrow.Parent=nil
    return K
end
return View
