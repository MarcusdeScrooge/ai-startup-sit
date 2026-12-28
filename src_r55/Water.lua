-- R55: real water. The voxels of Terrain are 4 studs wide; measured in the engine (play/lab.sh): the surface lies exactly at
-- the filled height, is flat up to 4 studs inside the edge of the fill and leaks at most 3.8 studs over a wall when only the
-- top layer runs on under the rim. So every pool is poured on the grid, one voxel further than its walls, and its shell,
-- 4.2 studs thick, hides the rest. No voxel with water ever reaches above a floor somebody stands on.
local Water={}
local V,C,A=Vector3.new,CFrame.new,CFrame.Angles
local M=Enum.Material
local WALL=4.2
Water.WALL=WALL
Water.RIVER=-6
local function up4(v) return math.ceil(v/4-1e-4)*4 end
Water.up4=up4
-- the level just under a floor at height y: a little lower than the floor, never in a voxel that reaches the walker's chest
function Water.level(y)
    local s=y-.4
    local base=math.floor(s/4+1e-4)*4
    if s-base<.01 then return s end
    if base+4>y+2.9 then s=base end
    return s
end
-- x0,x1,z0,z1: inner faces of the walls (multiples of 4); s: surface; deep: full layers under the top one; inside(x,z): other plans
function Water.pour(x0,x1,z0,z1,s,deep,inside)
    local base=math.ceil(s/4-1e-4)*4-4
    local top=(s-base)/4
    local nx,nz=(x1-x0)/4+2,(z1-z0)/4+2
    local mat,occ={},{}
    for a=1,nx do
        mat[a],occ[a]={},{}
        for y=1,deep+1 do
            mat[a][y],occ[a][y]={},{}
            for c=1,nz do
                local rim=a==1 or a==nx or c==1 or c==nz
                local o=y>deep and top or rim and 0 or 1
                if o>0 and inside and not inside(x0-6+a*4,z0-6+c*4,rim) then o=0 end
                mat[a][y][c]=o>0 and M.Water or M.Air occ[a][y][c]=o
            end
        end
    end
    workspace.Terrain:WriteVoxels(Region3.new(V(x0-4,base-deep*4,z0-4),V(x1+4,base+4,z1+4)),4,mat,occ)
    return base-deep*4
end
-- a slab with a rectangular hole, made of four strips
function Water.around(part,X0,X1,Z0,Z1,x0,x1,z0,z1,y,t,color,mat,o,each)
    local function strip(a,b,c,d) if b-a>.05 and d-c>.05 then local p=part(C((a+b)/2,y-t/2,(c+d)/2),b-a,t,d-c,color,mat,o) if each then each(p) end end end
    strip(X0,X1,Z0,z0) strip(X0,X1,z1,Z1) strip(X0,x0,z0,z1) strip(x1,X1,z0,z1)
end
-- the hollow pool: shell, tiles, rim, steps, rails, light under water. All numbers in the world, walls parallel to the axes.
-- q: x0,x1,z0,z1, deck (height of the floor around), s (surface), deep, shell/tile/rim colours, steps="z1"|"z0"|"x0"
function Water.pool(T,q)
    local part,glow=T.part,T.glow
    local x0,x1,z0,z1,deck,s=q.x0,q.x1,q.z0,q.z1,q.deck,q.s
    local bottom=Water.pour(x0,x1,z0,z1,s,q.deep or 1)
    local floor=bottom+.4
    local mx,mz,w,d=(x0+x1)/2,(z0+z1)/2,x1-x0,z1-z0
    local tile,shell=q.tile or 0x8FDDE4,q.shell or 0x6E7378
    local low=q.low or bottom-4.3 -- the water hangs one voxel under its fill
    local head=q.head or deck-1.1 -- where the shell meets the slab
    local wl=q.wall or WALL
    part(C(mx,(low+floor)/2,mz),w+wl*2,floor-low,d+wl*2,shell,M.Concrete)
    for _,k in ipairs({-1,1}) do
        part(C(mx+k*(w/2+wl/2),(floor+head)/2,mz),wl,head-floor,d+wl*2,shell,M.Concrete)
        part(C(mx,(floor+head)/2,mz+k*(d/2+wl/2)),w,head-floor,wl,shell,M.Concrete)
    end
    -- tiles inside, a darker line at the water's edge
    local ground=part(C(mx,floor+.05,mz),w,.1,d,tile,M.CeramicTiles,{soft=true})
    ground.Name="PoolFloor" ground:SetAttribute("Surface",s) ground:SetAttribute("Deck",deck) ground:SetAttribute("Shell",wl)
    local th=deck-.04-floor
    for _,k in ipairs({-1,1}) do
        part(C(mx+k*(w/2-.1),floor+th/2,mz),.24,th,d,tile,M.CeramicTiles,{soft=true}) part(C(mx,floor+th/2,mz+k*(d/2-.1)),w,th,.24,tile,M.CeramicTiles,{soft=true})
        part(C(mx+k*(w/2-.26),s-.1,mz),.1,1,d-.4,0x1F6F8C,M.CeramicTiles,{ghost=true,soft=true}) part(C(mx,s-.1,mz+k*(d/2-.26)),w-.4,1,.1,0x1F6F8C,M.CeramicTiles,{ghost=true,soft=true})
    end
    -- rim
    local rc,rm=q.rim or 0xF1EEE7,q.rimMat or M.Marble
    for _,k in ipairs({-1,1}) do
        part(C(mx+k*(w/2+.65),deck+.08,mz),1.4,.32,d+2.7,rc,rm) part(C(mx,deck+.08,mz+k*(d/2+.65)),w,.32,1.4,rc,rm)
    end
    -- steps down one corner, a rail on both sides of them
    local n=math.max(2,math.floor((deck-floor)/1.3)-1)
    local f=q.steps=="x0" and C(x0,0,z0+3.6)*A(0,-math.pi/2,0) or q.steps=="z0" and C(x0+3.6,0,z0)*A(0,math.pi,0) or C(x0+3.6,0,z1) -- looks into the pool
    for i=1,n do local h=deck-floor-i*(deck-floor)/(n+1) part(f*C(0,floor+h/2,-.24-(i-.5)*1.5),6,h,1.52,0xF1EEE7,M.CeramicTiles) end
    for _,k in ipairs({-1,1}) do
        local r=f*C(k*2.7,deck,0)
        part(r*C(0,1.5,.8),.16,3,.16,0xDDE3E8,M.Metal,{ghost=true,refl=.3}) part(r*C(0,.6,-2.6),.16,4.2,.16,0xDDE3E8,M.Metal,{ghost=true,refl=.3})
        part(r*C(0,2.88,-.9)*A(.09,0,0),.16,.16,3.5,0xDDE3E8,M.Metal,{ghost=true,refl=.3})
    end
    -- lamps in the long walls: they burn from dusk to dawn (tag NYDNight, module Prompts)
    local long=w>=d
    local L=long and w or d
    local count=math.max(1,math.floor(L/22+.5))
    for i=1,count do
        local o=(i-.5)/count-.5
        for _,k in ipairs({-1,1}) do
            local l=part(long and C(mx+o*w,s-2.3,mz+k*(d/2-.28)) or C(mx+k*(w/2-.28),s-2.3,mz+o*d),long and 1.5 or .14,.9,long and .14 or 1.5,0xE9FBFF,M.SmoothPlastic,{ghost=true,soft=true}) T.night(l,0xBFF6FF)
        end
        local c=part(C(long and mx+o*w or mx,s-2.4,long and mz or mz+o*d),.2,.2,.2,0xFFFFFF,nil,{alpha=1,ghost=true,soft=true})
        T.night(T.point(c,0x8FEFFF,math.min(26,(long and d or w)+8),1.5))
    end
    return bottom
end
-- ===================================================================== rivers, lakes and the look of all water (server, once)
Water.lakes={{772,-490,374,269},{538,-627,296,286}}
function Water.world(R,players,rootOf,tell)
    local T=workspace.Terrain
    -- clear and quiet: the light tiles make the pools turquoise, the dark bed makes the river deep
    T.WaterColor=Color3.fromRGB(44,132,148) T.WaterTransparency=.72 T.WaterReflectance=.62 T.WaterWaveSize=.08 T.WaterWaveSpeed=7
    local X=R.origin
    local function river(x0,x1,z0,z1) -- from -14 up to -6, in blocks
        for x=x0,x1-1,512 do for z=z0,z1-1,512 do
            local a,b=math.min(x+512,x1),math.min(z+512,z1)
            T:FillBlock(C(X+(x+a)/2,-10,(z+b)/2),V(a-x,8,b-z),M.Water)
        end end
    end
    river(-4664,-2932,-1572,5600) river(-6200,-4664,-200,5600) -- R97: round LUNA SHORE, R99: and round SOLITUDE
    river(4664,7652,1000,1500) river(4664,7652,3700,4200) river(6900,7652,1500,3700) -- around LIBERTY FIELD
    river(4664,7652,-1572,1000) -- R106: round the new districts
    local b=R.beach
    if b then -- the land of the beach house stays dry: its ground is a solid slab down to -6.1, only its edges stand in the water
        local z0,z1,x1=up4(b[2]+4),math.floor((b[4]-4)/4)*4,up4(b[1]+272)
        river(2932,4664,-1572,z0) river(2932,4664,z1,4524) river(x1,4664,z0,z1)
    else river(2932,4664,-1572,4524) end
    task.wait()
    for _,l in ipairs(Water.lakes) do -- ponds of Central Park: the lawn itself is the shore
        for z=up4(l[2]-l[4]),l[2]+l[4]-4,4 do
            local k=1-((z+2-l[2])/l[4])^2
            if k>0 then local h=math.floor(l[3]*math.sqrt(k)/4)*4 if h>=8 then T:FillBlock(C(X+l[1],-2,z+2),V(h*2,4,4),M.Water) end end
        end
    end
    -- who fell off the quay swims, and after a while he is pulled out: the wall is too high to climb
    local wet,home={},{}
    task.spawn(function()
        while true do
            task.wait(.5)
            for _,p in ipairs(players()) do
                local root,h=rootOf(p)
                local pos=root and root.Position
                local x=pos and pos.X-X
                local inside=pos and h and h.Health>0 and p:GetAttribute("OnFoot") and not root.Anchored and pos.Y<-2.6 and pos.Y>-30 and math.abs(x)>2938
                    and not (b and x>b[1] and x<b[3]+8 and pos.Z>b[2] and pos.Z<b[4])
                local isle=pos and (x+4060)^2+(pos.Z-4270)^2<270^2 -- R99: at SOLITUDE one bathes as long as one likes
                if isle and not (h and p:GetAttribute("Flying")) then home[p]=true elseif pos and pos.Y>0 then home[p]=nil end if isle then inside=false end
                wet[p]=inside and (wet[p] or 0)+.5 or nil
                if inside and wet[p]>=6 then
                    wet[p]=nil
                    root.AssemblyLinearVelocity=Vector3.zero
                    root.CFrame=home[p] and C(X-4060,5,4400) or x<-3330 and pos.Z>820 and pos.Z<3160 and C(X-3450,4,math.clamp(pos.Z,2100,2900)) or C(X+(x>0 and 2912 or -2912),4,math.clamp(pos.Z,-1500,4440))
                    tell(p,home[p] and "ТЕЧЕНИЕ ВЕРНУЛО ВАС НА ОСТРОВ" or "ВАС ВЫТАЩИЛИ НА НАБЕРЕЖНУЮ")
                end
            end
            for p in pairs(wet) do if not p.Parent then wet[p]=nil end end for p in pairs(home) do if not p.Parent then home[p]=nil end end
        end
    end)
end
return Water
