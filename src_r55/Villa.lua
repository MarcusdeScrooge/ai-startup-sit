-- R54 (Claude): the house on the beach. Plan, storeys, stairs, windows and room uses follow the owner's own Revit project
-- (metres, x to the right, y to the north, street side in the north); finish, furniture, garden, beach and fence are new.
-- Built by module Estate like the other homes, but it stands in the open city: one can walk around it and drive up to it.
local Villa={}
local Water=require(script.Parent:WaitForChild("Water"))
local V,C,A=Vector3.new,CFrame.new,CFrame.Angles
local pi=math.pi
local M=Enum.Material
local S=4 -- studs in a metre of the project
Villa.S=S
Villa.FLOOR=.6
Villa.UP=13.2 -- second floor above the first
-- footprints for "is he inside": x0,y0,x1,y1 and the storey
Villa.zones={{-20.24,-16,-.86,-2.85,0},{-5.09,-6.23,6.65,.71,0},{-12.74,-18.55,6.65,-5.15,1}}
function Villa.inside(f,pos)
    local p=f.base:PointToObjectSpace(pos)
    local x,y,h=p.X/S,-p.Z/S,p.Y
    if h<-3 or h>27 then return false end
    local storey=h>12.4 and 1 or 0
    for _,z in ipairs(Villa.zones) do if z[5]==storey and x>z[1] and x<z[3] and y>z[2] and y<z[4] then return true end end
    return false
end
-- where his own cars stand in the garage of the house (front to the street)
Villa.spots={{x=1.05*S,y=.62,z=2.75*S,a=0},{x=4.75*S,y=.62,z=2.75*S,a=0}}

local WHITE,STONE,DARK,OAK,BRONZE,SAND=0xF4F2ED,0xCFC4B0,0x1E2125,0xA97C50,0x3A2F26,0xE8D3A2
function Villa.build(K,f)
    local model=Instance.new("Model") model.Name="NYDApartment_"..f.id
    local T=K.tools(model)
    local put,seat=K.put,K.seat
    local part,glow=T.part,T.glow
    local base=f.base*C(0,Villa.FLOOR,0)
    local UP=Villa.UP
    local function at(x,h,y,r) return base*C(x*S,h,-y*S)*A(0,r or 0,0) end
    -- r: 0 looks north (street), pi south (sea), pi/2 west, -pi/2 east
    local N,SO,W,E=0,pi,pi/2,-pi/2
    local function drive(p) p:SetAttribute("Drive",true) return p end -- the car's world gets this part too
    -- a slab between two corners of the plan, top at h
    local function slab(x0,y0,x1,y1,h,t,color,mat,o) return part(at((x0+x1)/2,h-t/2,(y0+y1)/2),(x1-x0)*S,t,(y1-y0)*S,color,mat,o) end
    -- ---------- a wall along one axis with openings {from,to,sill,head,kind}; kind: win, door, slide, hole
    local function pane(cx,cy,h0,h1,len,alongX,kind)
        local r=alongX and 0 or pi/2
        local c=at(cx,(h0+h1)/2,cy,r)
        local w,h=len*S,h1-h0
        for _,q in ipairs({-1,1}) do part(c*C(q*(w/2-.12),0,0),.24,h,.7,DARK,M.Metal,{soft=true}) part(c*C(0,q*(h/2-.12),0),w,.24,.7,DARK,M.Metal,{soft=true,ghost=q<0 and kind~="win"}) end
        local function glass(x,ww,z) part(c*C(x,0,z or 0),ww,h-.3,.16,0xBFE3EA,M.Glass,{alpha=.74,refl=.06,soft=true}) end
        if kind=="win" then
            local n=math.max(1,math.floor(len/1.6+.5))
            glass(0,w-.4)
            for i=1,n-1 do part(c*C(-w/2+i*w/n,0,0),.2,h,.5,DARK,M.Metal,{ghost=true,soft=true}) end
        elseif kind=="slide" then -- the middle stands open
            local g=math.min(7,w*.42)
            for _,q in ipairs({-1,1}) do glass(q*(w/4+g/4),(w-g)/2,q*.16) part(c*C(q*g/2,0,q*.16),.22,h,.4,DARK,M.Metal,{ghost=true,soft=true}) end
        elseif kind=="door" then
            local leaf=part(c*C(-w/2+.2,-.15,-w/2+.3)*A(0,pi/2,0),w-.6,h-.4,.22,0x6B4A32,M.Wood,{ghost=true}) part(leaf.CFrame*C(w/2-1,0,0),.2,.5,.6,0xC9A66A,M.Metal,{ghost=true,soft=true})
        end
    end
    local function wall(x0,y0,x1,y1,h0,h,t,color,mat,holes,o)
        local alongX=math.abs(x1-x0)>math.abs(y1-y0)
        local a,b=alongX and math.min(x0,x1) or math.min(y0,y1),alongX and math.max(x0,x1) or math.max(y0,y1)
        a-=t/2 b+=t/2
        local fix=alongX and y0 or x0
        local function seg(p,q,lo,hi)
            if q-p<.02 or hi-lo<.05 then return end
            local m,l=(p+q)/2,(q-p)*S
            local s=part(at(alongX and m or fix,h0+(lo+hi)/2,alongX and fix or m),alongX and l or t*S,hi-lo,alongX and t*S or l,color,mat)
            if o and o.drive then drive(s) end
        end
        local c=a
        table.sort(holes or {},function(p,q) return p[1]<q[1] end)
        for _,q in ipairs(holes or {}) do
            local lo,hi=(q[3] or 0)*S,(q[4] or 2.85)*S
            seg(c,q[1],0,h) seg(q[1],q[2],0,lo) seg(q[1],q[2],hi,h)
            if q[5]~="hole" then pane(alongX and (q[1]+q[2])/2 or fix,alongX and fix or (q[1]+q[2])/2,h0+lo,h0+hi,q[2]-q[1],alongX,q[5] or "win") end
            c=q[2]
        end
        seg(c,b,0,h)
    end
    local H=12
    local ex,it=.3,.22
    local d1=function(p,w) return {p-(w or 1.15)/2,p+(w or 1.15)/2,0,2.3,"door"} end
    local open=function(a,b) return {a,b,0,2.6,"hole"} end
    -- ================= ground floor (0.000)
    slab(-20.39,-16.15,-.71,-2.7,0,.6,0xD8D2C6,M.Marble,{refl=.05}) slab(-5.24,-6.38,6.8,.86,0,.6,0x8E9296,M.Concrete,{refl=.06})
    local brick={STONE,M.Limestone}
    local d={drive=true}
    wall(-20.24,-16,-.86,-16,0,H,ex,brick[1],brick[2],{{-19.7,-13.2,0,2.85},{-11.5,-9.65,0,2.6,"slide"},{-7.7,-1.6,0,2.85}},d)
    wall(-20.24,-16,-20.24,-2.85,0,H,ex,brick[1],brick[2],{{-15.4,-10.6,0,2.85},{-9.2,-8.4,1.6,2.4},{-6.8,-3.8,0,2.85}},d)
    wall(-20.24,-2.85,-5.09,-2.85,0,H,ex,brick[1],brick[2],{{-18.2,-15.18,0,2.85},{-12.37,-9.35,0,2.85},{-7.4,-6.1,0,2.5,"slide"}},d)
    wall(-5.09,-2.85,-.86,-2.85,0,H,ex,WHITE,M.Plaster,{d1(-3)})
    wall(-.86,-16,-.86,-6.23,0,H,ex,brick[1],brick[2],{{-15,-10.8,0,2.75,"slide"}},d)
    wall(-.86,-6.23,-.86,.71,0,H,ex,WHITE,M.Plaster,{d1(-4.6,1.3)})
    wall(-.86,-6.23,6.65,-6.23,0,H,ex,brick[1],brick[2],nil,d)
    wall(6.65,-6.23,6.65,.71,0,H,ex,brick[1],brick[2],{{-5.48,-4.26,0,2.75},{-3.36,-2.14,0,2.75},{-1.24,-.02,0,2.75}},d)
    wall(-5.09,.71,6.65,.71,0,H,ex,brick[1],brick[2],{{-4.25,-3.63,0,2.75},{-3.35,-2.73,0,2.75},{-2.45,-1.83,0,2.75},{.25,5.55,0,2.65,"hole"}},d)
    wall(-5.09,-2.85,-5.09,.71,0,H,ex,brick[1],brick[2],nil,d)
    -- inside
    wall(-12.61,-16,-12.61,-10.85,0,H,it,WHITE,M.Plaster)
    wall(-8.45,-16,-8.45,-10.85,0,H,it,WHITE,M.Plaster) wall(-8.45,-9.75,-8.45,-2.85,0,H,it,WHITE,M.Plaster)
    wall(-20.24,-9.85,-17.15,-9.85,0,H,it,WHITE,M.Plaster) wall(-17.15,-9.85,-17.15,-7.63,0,H,it,WHITE,M.Plaster,{d1(-8.7)})
    wall(-20.24,-7.63,-8.45,-7.63,0,H,it,WHITE,M.Plaster,{{-16.7,-14.6,0,2.6,"hole"},d1(-10.4)}) wall(-12.99,-7.63,-12.99,-2.85,0,H,it,WHITE,M.Plaster)
    wall(-8.45,-5.99,-5.05,-5.99,0,H,it,WHITE,M.Plaster,{d1(-6.75,1.3)}) wall(-5.05,-5.99,-5.05,-2.85,0,H,it,WHITE,M.Plaster)
    wall(-5.11,-7.65,-.86,-7.65,0,H,it,WHITE,M.Plaster) wall(-5.11,-9.85,-.86,-9.85,0,H,it,WHITE,M.Plaster)
    -- warm floors
    for _,q in ipairs({{-20.09,-15.85,-12.74,-9.98},{-13.11,-7.52,-8.58,-3},{-20.09,-7.52,-13.11,-3}}) do slab(q[1],q[2],q[3],q[4],.06,.1,OAK,M.WoodPlanks,{ghost=true,soft=true}) end
    -- ================= second floor (+3.300), hanging over the porch and the terrace
    local st={-4.94,-9.78,-1.01,-7.73} -- opening of the stairs
    for _,q in ipairs({{-12.89,-18.7,6.8,st[2]},{-12.89,st[4],6.8,-5},{-12.89,st[2],st[1],st[4]},{st[3],st[2],6.8,st[4]}}) do
        slab(q[1],q[2],q[3],q[4],UP,.6,OAK,M.WoodPlanks) slab(q[1],q[2],q[3],q[4],UP-.6,.6,WHITE,M.Plaster,{soft=true})
    end
    slab(-20.1,-15.86,-12.89,-2.99,12.04,.1,WHITE,M.Plaster,{ghost=true,soft=true}) slab(-12.89,-5,-5.2,-2.99,12.04,.1,WHITE,M.Plaster,{ghost=true,soft=true}) slab(-4.95,-5,6.5,.56,12.04,.1,WHITE,M.Plaster,{ghost=true,soft=true})
    -- timber lining under everything that hangs outside
    for _,q in ipairs({{-12.89,-18.7,6.8,-16.15},{-.71,-16.15,6.8,-6.38}}) do slab(q[1],q[2],q[3],q[4],UP-1.2,.2,0x9A6E46,M.WoodPlanks,{ghost=true}) end
    -- flat roofs of the ground floor: the western one is a sun deck
    slab(-20.39,-16.15,-12.89,-2.7,UP,1.2,0x9A7552,M.WoodPlanks) slab(-12.89,-5,-5.24,-2.7,UP,1.2,0xB8B2A8,M.Concrete) slab(-5.24,-5,6.8,.86,UP,1.2,0xB8B2A8,M.Concrete)
    for _,q in ipairs({{-12.89,-2.8,-5.24,-2.8},{-5.24,.76,6.8,.76}}) do slab(q[1]-.08,q[2]-.1,q[3]+.08,q[4]+.14,UP+1.2,2.6,DARK,M.Metal,{soft=true}) end
    slab(6.7,-5,6.86,.9,UP+1.2,2.6,DARK,M.Metal,{soft=true}) slab(-5.3,-2.8,-5.14,.9,UP+1.2,2.6,DARK,M.Metal,{soft=true})
    local u=UP
    wall(-12.74,-18.55,6.65,-18.55,u,H,ex,WHITE,M.Plaster,{{-12.2,-9.18},{-7.32,-1.5},{-.41,2.61},{4.1,6.5}})
    wall(-12.74,-18.55,-12.74,-5.15,u,H,ex,WHITE,M.Plaster,{{-18.31,-15.29},{-12.79,-12.17},{-11.87,-11.25},{-10.95,-10.33},{-9.02,-6,0,2.6,"slide"}})
    wall(-12.74,-5.15,6.65,-5.15,u,H,ex,WHITE,M.Plaster,{{-7.56,-1.74},{.28,3.3},{4.1,6.5}})
    wall(6.65,-18.55,6.65,-5.15,u,H,ex,WHITE,M.Plaster,{{-18.4,-15.9},{-11.61,-10.99},{-10.69,-10.07},{-7.7,-5.3}})
    wall(-8.45,-18.55,-8.45,-5.15,u,H,it,WHITE,M.Plaster,{d1(-16.2),d1(-11.4),d1(-8.6)})
    wall(-12.74,-13.04,-8.45,-13.04,u,H,it,WHITE,M.Plaster) wall(-12.74,-9.85,-8.45,-9.85,u,H,it,WHITE,M.Plaster) wall(-10.25,-13.04,-10.25,-9.85,u,H,it,WHITE,M.Plaster,{d1(-11.4)})
    wall(-.86,-18.55,-.86,-5.15,u,H,it,WHITE,M.Plaster,{d1(-15.9),d1(-5.95,1.1)})
    wall(-.86,-13,6.65,-13,u,H,it,WHITE,M.Plaster) wall(-.86,-9.85,6.65,-9.85,u,H,it,WHITE,M.Plaster,{d1(1.3),d1(4.6)}) wall(3.43,-13,3.43,-9.85,u,H,it,WHITE,M.Plaster)
    wall(1.98,-15,1.98,-13,u,H,it,WHITE,M.Plaster) wall(1.98,-15,6.65,-15,u,H,it,WHITE,M.Plaster,{d1(2.75,1.1)})
    wall(-5.11,-7.65,-.86,-7.65,u,H,it,WHITE,M.Plaster) wall(-5.11,-9.85,-.86,-9.85,u,H,it,WHITE,M.Plaster)
    -- roof with a dark rim and a line of light
    slab(-12.95,-18.76,6.86,-4.94,u+H+1.2,1.2,WHITE,M.Plaster) slab(-13.05,-18.86,6.96,-4.84,u+H+2.2,1,DARK,M.Metal) glow(at(-3.04,u+H+.9,-4.86),19.9*S,.16,.16,0xFFE2B4) glow(at(-3.04,u+H+.9,-18.84),19.9*S,.16,.16,0xFFE2B4)
    glow(at(-3.04,u-.5,-18.78),19.6*S,.14,.14,0xFFE2B4) glow(at(6.88,u-.5,-11.8),.14,.14,13.6*S,0xFFE2B4)
    -- timber fins on the street side of the upper storey
    for x=-12.6,-8,.34 do part(at(x,u+H/2,-4.93),.3,H,.5,0x9A6E46,M.Wood,{ghost=true,soft=true}) end
    -- ---------- stairs: two flights of eleven steps round a glass wall
    local rise=UP/22
    for i=1,11 do
        local x=-5.11+(i-.5)*3/11
        part(at(x,i*rise-.16,-8.23),3/11*S+.12,.32,1*S,OAK,M.Wood) glow(at(x-3/22,i*rise-.4,-8.23),.06,.08,3.4,0xFFE2B4)
        part(at(-2.11-(i-.5)*3/11,(11+i)*rise-.16,-9.28),3/11*S+.12,.32,1*S,OAK,M.Wood)
    end
    slab(-2.11,-9.78,-1.01,-7.73,11*rise,.5,OAK,M.Wood)
    part(at(-3.6,UP*.5,-8.75)*A(0,0,0),3*S,UP*.9,.16,0xBFE3EA,M.Glass,{alpha=.78,soft=true})
    -- glass rail round the opening upstairs
    part(at(-4.9,u+1.9,-8.2),.16,3.6,1*S,0xBFE3EA,M.Glass,{alpha=.7,soft=true}) part(at(-4.9,u+3.75,-8.2),.3,.2,1*S,DARK,M.Metal,{ghost=true})
    -- ---------- round white columns under the hanging storey
    for _,q in ipairs({{6.3,-18.2},{6.3,-12.3},{2.8,-18.2},{-12.4,-18.2}}) do T.disc(at(q[1],UP/2-.6,q[2]),UP-1.2,1.5,WHITE,M.SmoothPlastic) end
    -- ---------- lights inside: thin rings and small lamps
    local function lamp(x,h,y,range,bright,big)
        local r=big or 1.2
        local g=T.disc(at(x,h-.1,y),.12,r,0xFFF0D8,M.Neon,{ghost=true,soft=true}) T.point(g,0xFFDDB0,range or 26,bright or 1.1)
    end
    for _,q in ipairs({{-16.6,-13},{-10.5,-13.4},{-4.6,-12.8},{-13,-8.8},{-10.8,-5.2},{-16.6,-5.2},{-3,-5.2},{-18.7,-8.75}}) do lamp(q[1],H-.02,q[2]) end
    for _,q in ipairs({{-4.7,-15},{-4.7,-6.4},{2.9,-7.5},{1.3,-11.4},{5,-11.4},{4.3,-14},{2.9,-16.8},{-10.6,-16},{-10.6,-7.4},{-11.4,-11.4}}) do lamp(q[1],u+H-.02,q[2]) end
    -- ---------- the lift to the gallery under the house
    local lift
    do
        local c=at(-4.93,0,-4.4,E)
        part(c*C(0,5.2,0),7.6,10.4,.3,DARK,M.Metal)
        for _,q in ipairs({-1,1}) do local p=part(c*C(q*1.5,4.6,-.24),2.9,9.2,.2,0xC9D0D6,M.Metal,{refl=.25}) lift=lift or p end
        glow(c*C(0,9.7,-.24),6,.16,.16,0x4FE0E8)
        local tag=part(c*C(0,10.4,-.2),7,.9,.12,0x101317,M.Metal,{ghost=true}) T.sign(tag,Enum.NormalId.Front,"ЛИФТ  •  ГАРАЖ ПОД ДОМОМ",0xFFFFFF)
    end
    local down=T.prompt(lift,"Спуститься в гараж под домом","Ваши машины",{key=Enum.KeyCode.E,dist=9})
    -- ================= the garage: open front, two turntables of light, tools and a car lift sign
    do
        local g=at(2.9,0,-2.75)
        slab(-.71,-6.08,6.5,.86,.08,.12,0x2A2E33,M.SmoothPlastic,{ghost=true,soft=true,refl=.18})
        for _,s in ipairs(Villa.spots) do
            local c=f.base*C(s.x,Villa.FLOOR+.1,s.z)
            part(c*C(0,.02,0),11.6,.1,22,0x15181C,M.SmoothPlastic,{ghost=true,soft=true,refl=.2})
            for _,q in ipairs({-1,1}) do glow(c*C(q*5.9,.08,0),.16,.1,22,0x4FE0E8) glow(c*C(0,.08,q*11),11.9,.1,.16,0x4FE0E8) end
            for i=0,5 do local a=i*pi/3 glow(c*C(math.sin(a)*4.2,H-.35,math.cos(a)*6)*A(0,a,0),4.4,.14,.24,i%2==0 and 0xF4FBFF or 0x4FE0E8) end
            local k=part(c*C(0,H-.4,0),.4,.2,.4,0xFFFFFF,M.Neon,{ghost=true,soft=true}) T.point(k,0xEAF6FF,28,1.6)
        end
        -- the sectional door rolled up under the ceiling
        part(at(2.9,H-1.1,.6),5.3*S,1.7,.4,DARK,M.Metal,{ghost=true}) for i=0,3 do part(at(2.9,H-.75,-.2-i*.62),5.3*S,.18,2.3,0x2B3036,M.Metal,{ghost=true,soft=true}) end
        for _,x in ipairs({.2,5.6}) do glow(at(x,5.3,.9),.16,10.6,.16,0x4FE0E8) end glow(at(2.9,10.75,.9),5.4*S,.16,.16,0x4FE0E8)
        -- back wall: name in light, cabinets, tyres, boards
        local n=part(at(2.9,8.6,-6.03,N),20,2.6,.14,0x14171B,M.Metal,{ghost=true}) T.sign(n,Enum.NormalId.Front,"BEACH GARAGE",0x4FE0E8,Enum.Font.Michroma,2.4) T.face(n,Enum.NormalId.Front,0x4FE0E8,13,1)
        for i=0,4 do part(at(.3+i*1.3,1.9,-5.75),4.9,3.8,2,i==2 and 0x4A9CA6 or 0x2B3036,M.Metal) for k=0,2 do part(at(.3+i*1.3,.9+k*1.2,-5.49),4.2,.12,.1,0xC9D0D6,M.Metal,{ghost=true,soft=true}) end end
        part(at(2.9,3.95,-5.72),6.6*S,.3,2.4,0xA97C50,M.WoodPlanks)
        for i=0,3 do T.disc(at(-.3,1+i*1.15,-.05),1.1,2.9,0x17181A,M.SmoothPlastic) end
    end
    local stop=drive(part(at(2.9,5.3,.8),5.3*S,10.6,.6,0xFFFFFF,nil,{alpha=1,ghost=true,soft=true})) stop:SetAttribute("CarOnly",true)
    model.Parent=workspace

    -- =====================================================================  land, fence, garden
    local T0,glow0=T,glow
    local T=T0.outside() local glow=T.glow -- from here on everything is outside: lamps after dark only
    local X0,Z0=f.base.Position.X,f.base.Position.Z
    local L=f.land -- {x0,z0,x1,z1}: from the quay to the last sand
    local x0,z0,x1,z1=L[1],L[2],L[3],L[4]
    local zc,zw=(z0+z1)/2,z1-z0
    local function g(x,y,z,r) return C(x,y,z)*A(0,r or 0,0) end -- plain city coordinates outside
    local yard=x0+290 -- the lawn ends, the beach begins
    -- the ground has an opening for the pool; its walls stand on the grid of the water
    local px0=Water.up4(at(0,0,-16.15).Position.X+29) local px1=px0+28
    local pz0=Water.up4(at(6.8,0,0).Position.Z+13) local pz1=pz0+68
    Water.around(part,x0,yard,z0,z1,px0,px1,pz0,pz1,-.1,6,0x8B8B81,M.Concrete,nil,drive)
    Water.around(part,x0+.5,yard-.5,z0+1,z1-1,px0,px1,pz0,pz1,.01,.14,0x5D8A45,M.Grass,{soft=true},drive)
    local fx0=x0+14
    local gz=f.gate.Position.Z -- axis of the drive
    local house=f.gate.Position.X
    drive(part(g((x0+house)/2,-.05,gz),house-x0,.26,27,0xB9B4AA,M.Slate,{soft=true}))
    for i=0,5 do part(g(x0+16+i*16,.09,gz),.5,.06,25,0x8D887E,M.Concrete,{ghost=true,soft=true}) end
    for _,q in ipairs({-1,1}) do for i=0,6 do local b=g(x0+14+i*13,.3,gz+q*14.4) T.disc(b,.5,1,DARK,M.Metal,{ghost=true}) glow(b*C(0,.3,0),.7,.1,.7,0xFFE2B4) end end
    -- path to the front door in the north porch
    local porch=at(-6.9,0,-.9)
    slab(-8.56,-2.7,-5.24,.86,0,.6,0xD8D2C6,M.Marble)
    part(g((house-26+porch.Position.X)/2-4,-.02,porch.Position.Z),porch.Position.X-house+38,.24,9,0xD8D2C6,M.Marble,{soft=true}) part(g(house-32,-.02,(gz+porch.Position.Z)/2),9,.24,math.abs(porch.Position.Z-gz)+8,0xD8D2C6,M.Marble,{soft=true})
    part(g((fx0+house-28)/2,-.02,f.door.Position.Z),house-28-fx0,.24,6,0xD8D2C6,M.Marble,{soft=true}) -- from the wicket
    -- porch roof on two bronze posts, name of the house
    slab(-8.9,-2.7,-5.24,1.3,10.8,.7,DARK,M.Metal) for _,x in ipairs({-8.7,-5.5}) do part(at(x,5.05,1.1),.6,10.1,.6,BRONZE,M.Metal) end
    local lampP=glow(at(-7.1,10.05,-.8),9,.1,6,0xFFE9C8,{alpha=.2}) T.face(lampP,Enum.NormalId.Bottom,0xFFE2B4,18,1.8)
    T.bush(at(-8.6,0,.4),.9,0x2B2F34) T.bush(at(-5.6,0,.4),.9,0x2B2F34)
    -- ---------- fence
    local gw=26 -- opening for cars
    local wz=f.door.Position.Z
    local fx=fx0
    local function post(z,x,big)
        local s=big and 3.4 or 2.2
        local h=big and 14 or 11
        drive(part(g(x or fx,h/2,z),s,h,s,STONE,M.Limestone)) part(g(x or fx,h+.25,z),s+.6,.5,s+.6,DARK,M.Metal,{ghost=true})
        local b=glow(g(x or fx,h+1.1,z),1.1,1.2,1.1,0xFFE6C0) part(g(x or fx,h+1.85,z),1.5,.25,1.5,DARK,M.Metal,{ghost=true}) if big then T.point(b,0xFFD9A0,30,1.4) end
    end
    local function bay(a,b) -- a field of the front fence between two posts
        local m,w=(a+b)/2,b-a
        drive(part(g(fx,1.4,m),1.5,2.8,w,STONE,M.Limestone))
        part(g(fx,6.3,m),.4,7,w,BRONZE,M.Metal,{refl=.04})
        for k=0,4 do part(g(fx-.35,3.6+k*1.4,m),.3,.5,w,0x5C4A38,M.Metal,{ghost=true,soft=true}) end
        glow(g(fx-.85,2.75,m),.12,.12,w-1,0xFFD9A0) part(g(fx,10,m),.9,.4,w,DARK,M.Metal,{ghost=true})
        part(g(fx+3.4,3.6,m),3.2,7.2,w-1,0x3F6B38,M.LeafyGrass,{soft=true})
    end
    local function run(a,b) local n=math.max(1,math.floor((b-a)/22+.5)) for i=0,n-1 do local p,q=a+(b-a)*i/n,a+(b-a)*(i+1)/n bay(p+1,q-1) if i>0 then post(p) end end end
    local ga,gb=gz-gw/2,gz+gw/2
    local wa,wb=wz-4.5,wz+4.5
    run(z0+1,ga) run(gb,wa) run(wb,z1-1)
    post(z0+1) post(z1-1) post(ga,nil,true) post(gb,nil,true) post(wa,nil,true) post(wb,nil,true)
    -- beam over the drive with the name; a gate that slides away behind the fence
    drive(part(g(fx,15.6,gz),2.4,1.4,gw+6,DARK,M.Metal)) local sign=part(g(fx-1.4,17.6,gz)*A(0,pi/2,0),24,2.8,.3,0x14171B,M.Metal,{ghost=true}) T.sign(sign,Enum.NormalId.Front,f.title,0xFFE2B4,Enum.Font.Michroma,2.6)
    glow(g(fx-1.3,14.8,gz),.16,.16,gw+4,0xFFE2B4)
    local gate=Instance.new("Model") gate.Name="Gate" gate.Parent=model
    local G=K.tools(gate)
    G.part(g(fx+.6,1,gz),.5,.8,gw-1,DARK,M.Metal,{ghost=true}) G.part(g(fx+.6,11,gz),.5,.8,gw-1,DARK,M.Metal,{ghost=true})
    for i=0,16 do G.part(g(fx+.6,6,gz-gw/2+1.2+i*(gw-2.4)/16),.36,9.4,.7,i%4==0 and 0xC9A66A or BRONZE,M.Metal,{ghost=true}) end
    G.glow(g(fx+.2,6,gz),.1,.2,gw-2,0xFFE2B4)
    local block=part(g(fx+.6,7,gz),1.6,14,gw,0xFFFFFF,nil,{alpha=1,soft=true}) block.Name="GateBlock"
    -- wicket for people
    local wd=part(g(fx-.5,5,wz),.4,9.6,7,BRONZE,M.Metal) glow(g(fx-.75,5,wz),.1,9,.3,0xFFE2B4) part(g(fx-.8,4.8,wz-2.4),.3,2.6,.3,0xC9A66A,M.Metal,{ghost=true,refl=.2})
    part(g(fx,11.4,wz),1.8,3.2,9,STONE,M.Limestone) local plate=part(g(fx-1,11.4,wz)*A(0,pi/2,0),7.6,2,.2,0x14171B,M.Metal,{ghost=true}) T.sign(plate,Enum.NormalId.Front,"ВХОД",0xFFE2B4)
    local inner=part(g(fx+.6,5,wz),.4,9.6,7,BRONZE,M.Metal)
    local brass=part(g(fx-1.3,5.6,wz+5.9)*A(0,pi/2,0),1.9,2,.12,0xB08C52,M.Metal,{ghost=true}) local bt=T.sign(brass,Enum.NormalId.Front,f.title.."\n"..K.money(f.price),0x2A2118,Enum.Font.GothamBold) bt.Parent.LightInfluence=1 bt.Parent.Brightness=1 bt.Parent.MaxDistance=60
    local leave=T.prompt(inner,"Выйти на набережную",f.title,{key=Enum.KeyCode.E,dist=9})
    -- sides: a white wall with a hedge down to the water; nobody walks round it through the river
    for _,q in ipairs({{z0+1,1},{z1-1,-1}}) do
        for i=0,12 do local x=fx+14+i*26 local low=x>yard and (x-yard)*.055 or 0 drive(part(g(x,4.2-low,q[1]),26,9,1.2,WHITE,M.Plaster)) part(g(x,8.9-low,q[1]),26,.4,1.8,DARK,M.Metal,{ghost=true,soft=true}) if x<yard-10 then part(g(x,3.4,q[1]+q[2]*2.6),25,6.8,3,0x3F6B38,M.LeafyGrass,{soft=true}) end end
        part(g((yard+x1)/2,10,q[1]),x1-yard,34,1,0xFFFFFF,nil,{alpha=1,soft=true})
    end
    part(g(x1-8,8,zc),1,40,zw,0xFFFFFF,nil,{alpha=1,soft=true})
    -- ---------- palms
    local function palm(x,z,h,k)
        local lean=.05+(k%4)*.025
        local c=g(x,0,z,k*1.7)
        local top
        for i=0,4 do local s=c*A(0,0,lean*i*.7)*C(0,h*(i+.5)/5,0) T.disc(s,h/5+.5,1.7-i*.17,i%2==0 and 0x8B6B48 or 0x7D5E3E,M.Wood,{ghost=i>1,soft=i>1}) top=s end
        top=top*C(0,h/10,0)
        for i=0,8 do
            local a=top*A(0,i*2*pi/9+k,0)
            local p=a*A(.28,0,0) part(p*C(0,.5,-3.2),1.7,.14,6.6,i%2==0 and 0x4C8A3E or 0x3F7A36,M.LeafyGrass,{ghost=true})
            local q=p*C(0,.5,-6.3)*A(-.62,0,0) part(q*C(0,0,-2.7),1.2,.12,5.8,i%2==0 and 0x5A9A48 or 0x4C8A3E,M.LeafyGrass,{ghost=true})
            local r=q*C(0,0,-5.4)*A(-.5,0,0) part(r*C(0,0,-1.6),.6,.1,3.6,0x6AA852,M.LeafyGrass,{ghost=true,soft=true})
        end
        for i=0,2 do T.ball(top*A(0,i*2.1,0)*C(0,-.4,-.9),1,0x6B4A2A,M.Wood,{ghost=true,soft=true}) end
    end
    local pk=0
    for _,q in ipairs({{42,gz-24},{74,gz-26},{42,gz+44},{78,gz+58},{52,z1-22},{100,z1-20},{58,z0+30},{64,z0+74},{104,z0+88},{240,z0+20},{170,z1-24},{170,z1-88},{250,z0+92},{252,z1-28}}) do pk+=1 palm(x0+q[1],q[2],20+pk*3%9,pk) end
    -- a round basin with water jets in front of the living rooms
    local fx1,fz1=Water.up4(x0+62),Water.up4(z1-58)
    local fo=C(fx1,0,fz1)
    Water.pour(fx1-4,fx1+4,fz1-4,fz1+4,1.2,1)
    for i=0,7 do local q=fo*A(0,i*pi/4,0) part(q*C(0,.85,-9),9.7,1.9,5.4,0xE3DDD0,M.Marble) part(q*C(0,1.9,-7),6.2,.3,1.5,0xF4F0E6,M.Marble) end
    T.disc(fo*C(0,.12,0),.2,14,0x7FCFD8,M.CeramicTiles) T.disc(fo*C(0,2.2,0),4.6,1.5,0xE3DDD0,M.Marble) T.disc(fo*C(0,4.5,0),.5,5,0xE3DDD0,M.Marble)
    local jet=T.disc(fo*C(0,4.9,0),.3,1,0xE3DDD0,M.Marble,{ghost=true}) local e=Instance.new("ParticleEmitter") e.Texture="rbxasset://textures/particles/smoke_main.dds" e.Color=ColorSequence.new(Color3.fromRGB(215,240,250)) e.Rate=36 e.Lifetime=NumberRange.new(.7,1) e.Speed=NumberRange.new(9,12) e.SpreadAngle=Vector2.new(16,16) e.Acceleration=V(0,-26,0) e.EmissionDirection=Enum.NormalId.Right
    e.Size=NumberSequence.new(.5,.9) e.Transparency=NumberSequence.new(.4,1) e.Parent=jet
    T.night(T.point(part(fo*C(0,.8,3.4),.2,.2,.2,0xFFFFFF,nil,{alpha=1,ghost=true,soft=true}),0x8FEFFF,16,1.2))

    -- ---------- north garden: a tennis court; south garden: a helicopter pad, a gazebo among lavender
    do
        local t=g(x0+176,0,z0+52)
        part(t*C(0,.1,0),104,.12,56,0x2F6F8F,M.SmoothPlastic,{soft=true}) part(t*C(0,.17,0),78,.06,36,0x2B5B9C,M.SmoothPlastic,{ghost=true,soft=true})
        for _,q in ipairs({{0,18,78,.5},{0,-18,78,.5},{39,0,.5,36},{-39,0,.5,36},{0,13.5,78,.4},{0,-13.5,78,.4},{21,0,.4,27},{-21,0,.4,27},{0,0,42,.4}}) do part(t*C(q[1],.22,q[2]),q[3],.05,q[4],0xF7F7F4,M.SmoothPlastic,{ghost=true,soft=true}) end
        part(t*C(0,1.9,0),.12,3.4,40,0x20262B,M.Fabric,{alpha=.45,soft=true}) part(t*C(0,3.6,0),.16,.3,40,0xF7F7F4,M.Fabric,{ghost=true,soft=true}) for _,q in ipairs({-1,1}) do T.disc(t*C(0,2,q*20),4,.4,DARK,M.Metal) end
        for _,q in ipairs({-1,1}) do part(t*C(q*52,5.5,0),.12,11,56,0x9AA4A8,M.DiamondPlate,{alpha=.8,soft=true}) for i=-1,1 do part(t*C(q*52,6,i*28),.4,12,.4,DARK,M.Metal) end end
        for _,q in ipairs({{-1,-1},{1,1}}) do local l=t*C(q[1]*30,0,q[2]*27) part(l*C(0,9,0),.5,18,.5,DARK,M.Metal) local b=glow(l*C(0,18,-q[2]*1.4),2.6,.4,1.8,0xF4FBFF) T.point(b,0xEAF6FF,46,1.3) end
        local h=g(x0+214,0,z1-56)
        T.disc(h*C(0,.16,0),.24,50,0x3A4046,M.Concrete) T.disc(h*C(0,.26,0),.1,44,0xF0B84A,M.SmoothPlastic,{ghost=true,soft=true}) T.disc(h*C(0,.3,0),.1,41.6,0x3A4046,M.Concrete,{ghost=true,soft=true})
        for _,q in ipairs({{-5.5,0,2.4,16},{5.5,0,2.4,16},{0,0,11,2.4}}) do part(h*C(q[1],.38,q[2]),q[3],.06,q[4],0xF7F7F4,M.SmoothPlastic,{ghost=true,soft=true}) end
        for i=0,7 do glow(h*A(0,i*pi/4,0)*C(0,.5,24),.7,.4,.7,0x6BFF9E) end
        -- a small helicopter
        local b=h*C(0,3.4,0)*A(0,2.5,0)
        T.part(b,7.4,7,13,0x14181D,M.SmoothPlastic,{shape=Enum.PartType.Ball,refl=.12}) T.part(b*C(0,.5,-3.2),6.6,5.6,8,0x7FB8C8,M.Glass,{shape=Enum.PartType.Ball,alpha=.35,refl=.15}) part(b*C(0,.9,9.4)*A(.05,0,0),1.5,1.6,13,0x14181D,M.SmoothPlastic) part(b*C(0,3.1,15.4)*A(-.4,0,0),.4,5,2.2,0xC9A66A,M.Metal) part(b*C(0,.9,14.4),5.4,.25,1.6,0x14181D,M.Metal)
        part(b*C(0,4,.4),1,1.8,1.6,DARK,M.Metal,{ghost=true}) for i=0,3 do part(b*C(0,4.9,.4)*A(0,.4+i*pi/2,0)*C(0,0,-9.4),.9,.1,18.4,0x23272C,M.Metal,{ghost=true}) end part(b*C(.7,3.2,15.6)*A(.5,0,0),.12,4.8,.4,0x23272C,M.Metal,{ghost=true})
        for _,q in ipairs({-1,1}) do part(b*C(q*2.9,-3,0),.4,.4,12,0xC9D0D6,M.Metal) for _,z in ipairs({-3,3}) do part(b*C(q*2.7,-2,z)*A(0,0,q*.25),.3,2.4,.3,0xC9D0D6,M.Metal,{ghost=true}) end end
        local k=g(x0+128,0,z1-40)
        T.disc(k*C(0,.3,0),.6,18,0xD8D2C6,M.Marble) for i=0,5 do T.disc(k*A(0,i*pi/3,0)*C(0,5,-8),9.4,.8,WHITE,M.SmoothPlastic) end T.disc(k*C(0,9.9,0),.8,19,WHITE,M.SmoothPlastic) for i=0,5 do local r=k*C(0,11.2,0)*A(0,i*pi/3,0) part(r*C(0,.4,-4.6)*A(-.35,0,0),8,.3,10,0x8A6244,M.Wood,{ghost=true}) end
        T.sofa(k*C(0,.6,5),9,0xE9E3D6,M.Fabric) seat(T,k*C(-1.6,2.3,4.9)) seat(T,k*C(1.6,2.3,4.9)) T.disc(k*C(0,1.5,0),.3,4,0xA97C50,M.Wood) local kl=glow(k*C(0,9.3,0),1.4,.3,1.4,0xFFE2B4) T.point(kl,0xFFD9A0,24,1.2)
        -- beds of lavender and grasses along the drive, the house and the paths
        local function bed_(x,z,w,d_,c1,c2) part(g(x,.18,z),w,.3,d_,0x5A4534,M.Ground,{soft=true}) local n=math.floor(math.max(w,d_)/2.4) for i=0,n-1 do local o=(i+.5)/n-.5 T.ball(g(x+(w>d_ and o*w or 0),.8,z+(w>d_ and 0 or o*d_)),1.7+(i%3)*.35,i%2==0 and c1 or c2,M.LeafyGrass,{ghost=true,soft=true}) end end
        bed_(x0+66,gz-16.6,76,2.4,0x8E72C4,0x5F8A4A) bed_(x0+56,gz+16.6,56,2.4,0x8E72C4,0x5F8A4A) bed_(house-3,at(-12,0,0).Position.Z,2.6,at(-18,0,0).Position.Z-at(-9.6,0,0).Position.Z,0xE8DCC0,0x6F9A52) bed_(house+30,at(8,0,0).Position.Z,56,2.6,0xF2F0EA,0x6F9A52)
        -- broad trees that give shade
        for i,q in ipairs({{26,z0+22},{150,z1-22},{24,z1-24},{92,z0+92},{112,z1-84}}) do
            local c=g(x0+q[1],0,q[2],i) T.disc(c*C(0,5,0),10,1.7,0x5E4A38,M.Wood) for j=0,4 do local a=j*1.26 T.ball(c*C(math.sin(a)*4.4,12+j%2*2.4,math.cos(a)*4.4),9.5,j%2==0 and 0x4C7A3C or 0x5D8C48,M.LeafyGrass,{ghost=true}) end T.ball(c*C(0,16,0),10,0x66964F,M.LeafyGrass,{ghost=true})
        end
        for _,q in ipairs({{house-26,porch.Position.Z+9},{house-26,porch.Position.Z-9},{fx0+26,f.door.Position.Z+7},{fx0+52,f.door.Position.Z+7}}) do local l=g(q[1],0,q[2]) part(l*C(0,2,0),.4,4,.4,DARK,M.Metal,{ghost=true}) local b_=glow(l*C(0,4.1,0),.8,.6,.8,0xFFE2B4) T.point(b_,0xFFD9A0,20,1.1) end
    end

    -- =====================================================================  terrace, pool, beach
    local dx0=at(0,0,-16.15).Position.X -- south face of the house
    local deckZ0,deckZ1=at(6.8,0,0).Position.Z,at(-20.39,0,0).Position.Z
    slab(-.71,-18.7,6.8,-6.38,-.02,.6,0xB98F63,M.WoodPlanks)
    Water.around(part,dx0,yard-6,deckZ0-4,deckZ1+4,px0,px1,pz0,pz1,.6,.76,0xB98F63,M.WoodPlanks)
    -- the pool: 28 by 68 studs, seven and a half deep, steps on the side of the house
    local pcz=(pz0+pz1)/2
    Water.pool(T,{x0=px0,x1=px1,z0=pz0,z1=pz1,deck=.6,s=0,deep=1,steps="x0",shell=0x8B8B81})
    local function lounger(c,color)
        part(c*C(0,1,0),2.8,.5,6.2,0xF7F4EC,M.Fabric) part(c*C(0,2,2.7)*A(-.75,0,0),2.8,.45,3,0xF7F4EC,M.Fabric) part(c*C(0,.45,.3),2.9,.5,7,0x7A5638,M.Wood) part(c*C(0,1.35,1.4),2.8,.2,1.4,color,M.Fabric,{ghost=true,soft=true})
        seat(T,c*C(0,1.5,.4))
    end
    local function umbrella(c,color,r)
        T.disc(c*C(0,5,0),10,.3,0xE9E3D6,M.Wood,{ghost=true}) for i=0,7 do local w=c*C(0,9.2,0)*A(0,i*pi/4,0) part(w*C(0,.35,-r/2)*A(-.24,0,0),r*.8,.16,r+.2,i%2==0 and color or 0xF7F4EC,M.Fabric,{ghost=true}) end
    end
    for i=0,3 do lounger(g(dx0+22,.6,pcz-24+i*15,-pi/2),i%2==0 and 0x4FA7B5 or 0xE39A5C) end
    umbrella(g(dx0+20,.6,pcz-16),0x2C6E7C,6) umbrella(g(dx0+20,.6,pcz+14),0x2C6E7C,6)
    -- outdoor lounge in the shade of the hanging storey: sofas, long table, bar with a grill
    local sh=at(3.1,0,-11)
    T.sofa(at(1.1,0,-9.4,E),9,0xE9E3D6,M.Fabric) T.sofa(at(3.4,0,-7.4,SO),12,0xE9E3D6,M.Fabric) T.disc(at(3.3,.9,-9.6),.3,5,0xA97C50,M.Wood) T.disc(at(3.3,.45,-9.6),.9,1.4,DARK,M.Metal)
    for _,z in ipairs({-8.9,-9.9}) do seat(T,at(1.35,1.75,z,E)) end
    part(at(3.4,2.9,-14.6),16,.4,5,0x9A6E46,M.WoodPlanks) for _,q in ipairs({-1,1}) do part(at(3.4+q*1.6,1.4,-14.6),.5,2.8,4,DARK,M.Metal) for i=0,3 do local c=at(1.9+i*1,0,-14.6+q*1.05,q>0 and SO or N) part(c*C(0,1.7,0),2.6,.4,2.4,0xE9E3D6,M.Fabric) part(c*C(0,3,1.1),2.6,2.4,.35,0x7A5638,M.Wood) seat(T,c*C(0,2,0)) end end
    part(at(-.35,2.1,-8.6),2.6,4.2,12,0x2B2F34,M.Slate) part(at(-.35,4.3,-8.6),3.2,.3,12.6,0xE3DDD0,M.Marble) part(at(-.35,5,-7.8),2.4,1.4,4,0x17181A,M.Metal)
    for i=0,4 do local s=T.ball(at(.2+i*1.5,UP-2.6,-11),1.1,0xFFE9C8,M.Neon,{ghost=true,soft=true}) part(s.CFrame*C(0,.9,0),.06,1.4,.06,DARK,M.Metal,{ghost=true,soft=true}) if i%2==0 then T.point(s,0xFFD9A0,26,1.3) end end
    -- fire bowl looking at the sea
    local fb=g(dx0+58,.6,deckZ1-14)
    T.disc(fb*C(0,.7,0),1.4,6,0x2A2C30,M.Slate) T.disc(fb*C(0,1.42,0),.12,4.4,0xFF8A2A,M.Neon,{ghost=true,soft=true})
    local fire=part(fb*C(0,1.7,0),2.4,.4,2.4,0xFFFFFF,nil,{alpha=1,ghost=true,soft=true})
    local fe=Instance.new("ParticleEmitter") fe.Texture="rbxasset://textures/particles/fire_main.dds" fe.LightEmission=1 fe.Rate=26 fe.Lifetime=NumberRange.new(.5,.9) fe.Speed=NumberRange.new(2,4) fe.Size=NumberSequence.new({NumberSequenceKeypoint.new(0,1.6),NumberSequenceKeypoint.new(1,.2)})
    fe.Color=ColorSequence.new(Color3.fromRGB(255,195,106),Color3.fromRGB(255,90,30)) fe.Transparency=NumberSequence.new(.35,1) fe.Parent=fire T.point(fire,0xFF9A4A,26,1.8)
    for i=0,2 do local q=fb*A(0,i*pi/2,0)*C(0,0,8) T.sofa(q,8,0xE9E3D6,M.Fabric) seat(T,q*C(0,1.75,-.2)) end
    -- sand down to the river
    local len=x1-yard+6
    local drop=9.4
    local ang=math.atan(drop/len)
    local sand=part(g((yard-6+x1)/2,-drop/2-2.2,zc)*A(0,0,-ang),len/math.cos(ang),5,zw-2,SAND,M.Sand) sand.Name="Beach"
    local function onSand(x) return -(x-(yard-6))/len*drop+.35 end
    for i=0,5 do local z=zc-22+i*2 part(g(yard-6+i*.9,.2-i*.35,deckZ0+10),2.2,.35,10,0xB98F63,M.WoodPlanks) end
    for i=1,9 do local x=yard+8+(i*37)%70 T.part(g(x,onSand(x)-.7,z0+18+(i*83)%(zw-36),i),16+i%4*5,2.2,11+i%3*4,SAND,M.Sand,{shape=Enum.PartType.Ball,soft=true,ghost=true}) end
    for i=0,3 do local x=yard+34 local c=g(x,onSand(x)-.2,zc-40+i*24,-pi/2) lounger(c,({0xE8705A,0x4FA7B5,0xF0B84A,0x7C6BD0})[i+1]) if i%2==0 then umbrella(g(x-1,onSand(x)-.2,zc-28+i*24),i==0 and 0xE8705A or 0xF0B84A,6.4) end end
    -- volleyball, boards, torches
    local vb=g(yard+30,0,z1-52)
    for _,q in ipairs({-1,1}) do T.disc(vb*C(q*17,2.4,0),11,.5,0xF7F4EC,M.Metal) end part(vb*C(0,5.6,0),34,3,.1,0xF7F4EC,M.Fabric,{alpha=.45,soft=true}) T.ball(vb*C(6,-1,7),1.6,0xF0B84A,M.SmoothPlastic,{ghost=true})
    for i=0,3 do T.part(g(yard-9,4.1,z1-86-i*3.4)*A(0,pi/2,.08),2.3,8.4,.35,({0xE8705A,0x3FA9BC,0xF0B84A,0xF7F4EC})[i+1],M.SmoothPlastic,{shape=Enum.PartType.Ball}) end part(g(yard-9.6,2.6,z1-91),.4,.5,14,0x7A5638,M.Wood)
    for i=0,5 do local x=yard+12 local z=zc-70+i*28 local c=g(x,onSand(x),z) T.disc(c*C(0,2.6,0),6,.3,0x6B4A2A,M.Wood,{ghost=true}) local b=T.ball(c*C(0,5.9,0),.8,0xFFA040,M.Neon,{ghost=true,soft=true}) if i%2==0 then T.point(b,0xFF9A4A,22,1.3) end end
    -- a jetty with a speedboat
    local jz=z0+40
    part(g((yard+x1)/2-6,-.2,jz),x1-yard+4,.6,9,0x9A7552,M.WoodPlanks) for i=0,4 do for _,q in ipairs({-1,1}) do T.disc(g(yard+12+i*24,-2.6,jz+q*4),8,1,0x5B4030,M.Wood) end end
    do
        local b=g(x1-34,-4.7,jz+13,-pi/2)
        part(b*C(0,.6,2),7.6,2.6,15,0xF7F6F2,M.SmoothPlastic,{refl=.1}) part(b*C(0,.6,-9),7.6,2.6,7,0xF7F6F2,M.SmoothPlastic,{class="WedgePart",refl=.1}) part(b*C(0,1.95,2.6),6.2,.3,12,0xA97C50,M.WoodPlanks,{ghost=true}) part(b*C(0,-.4,1),7.7,.7,17,0x173B4A,M.SmoothPlastic,{ghost=true})
        part(b*C(0,3.3,-3.6)*A(.5,0,0),6.6,2.4,.16,0x9FD4E0,M.Glass,{alpha=.45}) for _,x in ipairs({-1.6,1.6}) do part(b*C(x,2.6,1),2.2,.8,2.2,0xE9E3D6,M.Leather) part(b*C(x,3.7,2),2.2,2,.5,0xE9E3D6,M.Leather) end part(b*C(0,2.6,7),6,1.6,2.4,0xE9E3D6,M.Leather) part(b*C(0,1.6,10.4),1.8,3.6,1.8,0x23272C,M.Metal)
    end
    -- the sun deck on the roof: rail, pergola, hot tub, sofas
    local function rail(xa,ya,xb,yb) local ax=xa~=xb local c=at((xa+xb)/2,u,(ya+yb)/2,ax and 0 or pi/2) local w=(ax and math.abs(xb-xa) or math.abs(yb-ya))*S part(c*C(0,1.9,0),w,3.6,.16,0xBFE3EA,M.Glass,{alpha=.7,soft=true}) part(c*C(0,3.8,0),w,.2,.35,DARK,M.Metal,{ghost=true}) glow(c*C(0,.1,0),w,.12,.2,0xFFE2B4) end
    rail(-20.3,-16.05,-12.9,-16.05) rail(-20.3,-16.05,-20.3,-2.8) rail(-20.3,-2.8,-12.9,-2.8)
    do -- a spa on a podium: one layer of water that ends above the roof, so none of it hangs in the rooms below
        local c0=at(-17.2,u,-12.2).Position
        local hx,hz=Water.up4(c0.X)-4,Water.up4(c0.Z)-4
        local roof=c0.Y local top_=roof+4
        Water.pour(hx,hx+8,hz,hz+8,17.4,0)
        Water.around(part,hx-3.4,hx+11.4,hz-3.4,hz+11.4,hx,hx+8,hz,hz+8,top_,4,0x7A5638,M.WoodPlanks)
        part(C(hx+4,roof+.3,hz+4),8,.6,8,0x8FDDE4,M.CeramicTiles)
        for _,q in ipairs({-1,1}) do part(C(hx+4+q*3.9,roof+2.2,hz+4),.24,3.5,8,0x8FDDE4,M.CeramicTiles,{soft=true}) part(C(hx+4,roof+2.2,hz+4+q*3.9),8,3.5,.24,0x8FDDE4,M.CeramicTiles,{soft=true}) part(C(hx+4+q*3.2,roof+1.5,hz+4),1.4,2,7.4,0xE9F4F4,M.CeramicTiles) end
        for i=1,3 do part(C(hx-3.4-(i-.5)*1.5,roof+(4-i)/2,hz+4),1.5,4-i,7,0x7A5638,M.WoodPlanks) end
        T.night(T.point(part(C(hx+4,roof+2.4,hz+4),.2,.2,.2,0xFFFFFF,nil,{alpha=1,ghost=true,soft=true}),0x8FEFFF,16,1.4))
    end
    T.sofa(at(-17.6,u,-6,SO),11,0xE9E3D6,M.Fabric) T.sofa(at(-19.4,u,-8,E),8,0xE9E3D6,M.Fabric) T.disc(at(-17.4,u+.8,-7.8),.3,4.4,0xA97C50,M.Wood) seat(T,at(-17.6,u+1.75,-6.1,SO)) seat(T,at(-19.3,u+1.75,-8,E))
    for _,x in ipairs({-20,-14.6}) do for _,y in ipairs({-9.6,-4}) do part(at(x,u+5.4,y),.5,10.8,.5,WHITE,M.Metal,{ghost=true}) end end for i=0,8 do part(at(-17.3,u+10.9,-9.6+i*.7),5.9*S,.6,.3,0x9A6E46,M.Wood,{ghost=true}) end
    T.bush(at(-13.6,u,-14.9),1.1,0x2B2F34) T.bush(at(-13.6,u,-3.8),1.1,0x2B2F34)

    -- =====================================================================  furniture, when the kit has come
    local function furnish()
        local T,glow=T0,glow0
        local function rug(x,y,w,d,h,color) part(at(x,h+.1,y),w,.1,d,color,M.Carpet,{ghost=true,soft=true}) end
        local function art(x,h,y,r,k) put(T,k or "art2",at(x,h,y,r),k=="art1" and 1.5 or 1.1,{free=true}) end
        -- bathrooms are made of simple shapes
        local function basin(x,h,y,r,w) local c=at(x,h,y,r) part(c*C(0,1.5,0),w,2.4,2.2,OAK,M.Wood) part(c*C(0,2.9,0),w+.2,.4,2.4,0xF4F2ED,M.Marble) T.disc(c*C(0,3.4,-.1),.7,1.9,0xFFFFFF,M.SmoothPlastic,{refl=.1}) part(c*C(0,3.8,.9),.2,1.2,.2,DARK,M.Metal,{ghost=true}) local m=part(c*C(0,6.6,1.1),w,4.4,.12,0xDCE8EE,M.Glass,{refl=.6,ghost=true}) glow(m.CFrame*C(0,2.3,0),w,.12,.14,0xFFF1DC) end
        local function wc(x,h,y,r) local c=at(x,h,y,r) part(c*C(0,1,-.4),1.5,1.4,2.2,0xFFFFFF,M.SmoothPlastic) T.disc(c*C(0,1.75,-.5),.2,1.9,0xFFFFFF,M.SmoothPlastic) part(c*C(0,2.5,.9),1.9,3.6,.7,0xFFFFFF,M.SmoothPlastic) end
        local function shower(x,h,y,r,w,dp) local c=at(x,h,y,r) part(c*C(0,.12,0),w,.24,dp,0xD8D2C6,M.Slate) part(c*C(w/2,4.6,0),.14,9,dp,0xBFE3EA,M.Glass,{alpha=.7,soft=true}) part(c*C(0,8.8,dp/2-1.6),1.8,.14,1.8,DARK,M.Metal,{ghost=true}) part(c*C(0,6,dp/2-.2),.16,5.6,.16,DARK,M.Metal,{ghost=true}) end
        local function tub(x,h,y,r) local c=at(x,h,y,r) part(c*C(0,1.2,0),8,2.4,4,0xFFFFFF,M.SmoothPlastic,{refl=.06}) part(c*C(0,2.38,0),7.2,.1,3.2,0xBFEFF4,M.SmoothPlastic,{alpha=.35,refl=.18,ghost=true}) part(c*C(3.4,3.4,0),.2,2,.2,DARK,M.Metal,{ghost=true}) end
        local function shelf(x,h,y,r,w) local c=at(x,h,y,r) part(c*C(0,4.6,.5),w,9.2,.2,0x3B2C20,M.Wood) for k=0,4 do part(c*C(0,.3+k*2.2,0),w,.2,1.2,0x6B4A32,M.Wood) if k<4 then glow(c*C(0,2.3+k*2.2,.35),w-.4,.08,.08,0xFFD9A0) for i=0,math.floor(w/1.5)-1 do part(c*C(-w/2+1+i*1.5,1.25+k*2.2,0),.9+(i*7+k)%3*.2,1.5+(i+k)%2*.3,.9,({0xE9E3D6,0x2C6E7C,0xC9A66A,0x7A3A2C,0x1E2125})[(i*3+k)%5+1],M.SmoothPlastic,{ghost=true,soft=true}) end end end end
        local function bed(x,h,y,r,k) put(T,"bed",at(x,h,y,r),k or 1.05) for _,q in ipairs({-1,1}) do local c=at(x,h,y,r)*C(q*5.6,0,3.8) put(T,"night",c,.95) local l=glow(c*C(0,2.6,0),.3,.3,.3,0xFFD9A8) T.point(l,0xFFCF98,11,.8) end end
        local GF=.06
        -- a lowered border of the ceiling with light washing out of it, slatted walls, curtains, rings of light
        local function cove(x0_,y0_,x1_,y1_,top)
            local cx,cy,w,d_=(x0_+x1_)/2,(y0_+y1_)/2,(x1_-x0_)*S,(y1_-y0_)*S
            for _,q in ipairs({-1,1}) do
                part(at(cx,top-.35,cy+q*(d_/2-1.1)/S),w,.7,2.2,WHITE,M.Plaster,{ghost=true,soft=true}) part(at(cx+q*(w/2-1.1)/S,top-.35,cy),2.2,.7,d_-4.4,WHITE,M.Plaster,{ghost=true,soft=true})
                glow(at(cx,top-.14,cy+q*(d_/2-2.4)/S),w-4.4,.16,.3,0xFFE2B4) glow(at(cx+q*(w/2-2.4)/S,top-.14,cy),.3,.16,d_-4.4,0xFFE2B4)
            end
        end
        local function slats(x,h,y,r,w,hh,color) local c=at(x,h,y,r) part(c*C(0,hh/2,.12),w,hh,.12,0x2B2420,M.Wood,{ghost=true,soft=true}) for i=0,math.floor(w/.9) do part(c*C(-w/2+i*.9,hh/2,-.05),.45,hh,.3,color or 0xA97C50,M.Wood,{ghost=true,soft=true}) end glow(c*C(0,hh+.1,.1),w,.14,.2,0xFFE2B4) glow(c*C(0,.12,0),w,.14,.2,0xFFE2B4) end
        local function curtain(x,h,y,r,color) local c=at(x,h,y,r) for i=0,4 do T.disc(c*C(i*.55,5.6,(i%2)*.26),11.2,.62,color,M.Fabric,{ghost=true}) end end
        local function halo(x,h,y,r) local c=at(x,h,y) for i=0,11 do local a=i*pi/6 glow(c*C(math.sin(a)*r,0,math.cos(a)*r)*A(0,a,0),r*.54,.2,.24,0xFFF0D8) end for i=0,2 do part(c*A(0,i*2.09,0)*C(0,1.4,-r),.05,2.8,.05,DARK,M.Metal,{ghost=true,soft=true}) end local k=part(c,.4,.2,.4,0xFFF0D8,M.Neon,{ghost=true,soft=true}) T.point(k,0xFFDDB0,30,1.1) end
        cove(-20.05,-15.8,-12.75,-10,12) cove(-12.5,-15.8,-8.6,-10.9,12) cove(-8.3,-15.8,-1.05,-10,12) cove(-20.05,-7.45,-13.15,-3.05,12) cove(-12.85,-7.45,-8.6,-3.05,12)
        cove(-8.3,-18.35,-1,-10,UP+12) cove(-.7,-9.7,6.45,-5.35,UP+12) cove(-.7,-18.35,6.45,-15.15,UP+12) cove(-12.55,-18.35,-8.6,-13.2,UP+12) cove(-12.55,-9.7,-8.6,-5.35,UP+12)
        slats(-12.76,GF,-13.3,W,20,10.8,0x7A5638) slats(-1.02,UP,-13.9,W,14,11,0xA97C50) slats(-8.6,0,-13.6,W,11,10.8,0xA97C50) slats(-13.13,0,-5.2,W,16,10.8,0x2F4A50)
        halo(-4.7,UP+8.6,-14.4,4.4) halo(-16.6,8.7,-13,3.6)
        for _,q in ipairs({{-19.95,-15.7,SO,0},{-13.1,-15.7,SO,0},{-8.1,-15.7,SO,0},{-1.9,-15.7,SO,0}}) do curtain(q[1]+(q[1]<-19 and .3 or 0),q[4],q[2],0,0xE6DFD1) end
        for _,q in ipairs({{-8.1,-18.2},{-1.55,-18.2},{-.6,-18.2},{2.7,-18.2},{-12.45,-18.2},{-9.15,-18.2}}) do curtain(q[1],UP,q[2],0,0xD8D2C6) end
        for _,q in ipairs({{-.55,-5.55},{3.4,-5.55}}) do curtain(q[1],UP,q[2],0,0xBFD3D6) end
        -- living room: the sea in front, fire on the left
        rug(-16.4,-13.2,17,17,GF,0xE6DFD1)
        put(T,"tv",at(-13.05,1.2,-13.2,W),1.05,{top=6}) part(at(-12.95,.6,-13.2),2.2,1.2,15,0x2A2320,M.Wood)
        put(T,"sofaL",at(-17.2,GF,-13,E),1.2,{free=true}) part(at(-17.9,1.2,-13),4,2.4,12,0xFFFFFF,nil,{alpha=1,soft=true}) for _,y in ipairs({-12.4,-13.4}) do seat(T,at(-17.7,1.8,y,E)) end
        put(T,"coffee",at(-15.2,GF,-13.1,W),1.1) put(T,"lounge",at(-14.6,GF,-11.1,pi*.75),1.1) put(T,"lounge",at(-16,GF,-10.9,pi),1.1)
        do local c=at(-18.7,0,-10.12,SO) part(c*C(0,6,0),11.4,12,1,0x2B2F34,M.Slate) part(c*C(0,2.6,-.45),8.6,2.4,.3,0x0E0F11,M.Metal,{ghost=true}) local fr=glow(c*C(0,1.7,-.7),7.6,.3,.2,0xFF8A2A) T.point(fr,0xFF9A4A,20,1.5) local q=fe:Clone() q.Rate=18 q.Size=NumberSequence.new(.9,.1) q.Parent=fr end
        put(T,"tree1",at(-13.1,GF,-15.3),1.05) put(T,"tree2",at(-19.6,GF,-15.3),1.1)
        put(T,"dining",at(-14.8,0,-9.05,W),1.05) put(T,"pendant",at(-14.8,8.6,-9.05,W),1,{free=true})
        -- entrance hall
        rug(-10.55,-13.2,8,13,0,0x2C6E7C) put(T,"board",at(-8.75,0,-12.2,W),1.05) put(T,"sphere",at(-12.1,0,-14.9),.8) put(T,"tree2",at(-8.95,0,-15.4),.95) art(-12.45,5,-12.6,E,"art1") T.chandelier(at(-10.5,H-4.4,-13.2),2.6,2)
        -- kitchen under the stairs, table by the glass
        do
            local c=at(-3,0,-11.55,SO)
            put(T,"kitchen",c,1.02,{free=true}) for _,q in ipairs({{0,1.7,4.7,14,3.4,2.8},{5,4.3,4.7,4,8.6,2.8},{-3.8,1.5,-4.7,6.6,3,2.4}}) do part(c*C(q[1],q[2],q[3]),q[4],q[5],q[6],0xFFFFFF,nil,{alpha=1,soft=true}) end
            for i=-1,1 do put(T,"stool",c*C(-3.8+i*2.3,0,-7.3)*A(0,pi,0),1,{free=true}) end
            local s=glow(c*C(0,5.4,5.6),12,.12,.2,0xFFF1DC) T.face(s,Enum.NormalId.Bottom,0xFFE9C8,8,1.2)
        end
        put(T,"dining",at(-6.4,0,-13.4),1.05) put(T,"pendant",at(-6.4,8.6,-13.4),1,{free=true}) put(T,"tree1",at(-8.0,0,-15.5),1)
        -- guest bathroom
        basin(-18.9,0,-8.05,SO,5) wc(-19.75,0,-9.25,E) shower(-18.3,0,-9.27,SO,4.4,3.6)
        -- club: billiards, bar, neon
        do
            local c=at(-16.4,0,-5.3)
            part(c*C(0,2.9,0),12,.8,6.4,0x3B2516,M.Wood) part(c*C(0,3.36,0),11,.12,5.4,0x1E7A5A,M.Fabric,{ghost=true}) for _,x in ipairs({-5,5}) do for _,z in ipairs({-2.4,2.4}) do part(c*C(x,1.2,z),.9,2.5,.9,0x3B2516,M.Wood) end end
            for i=0,9 do T.ball(c*C(2+(i%4)*.55,3.65,-1+(i*.61)%2),.46,({0xF0B84A,0x2C5FC0,0xC0392B,0x6B3FA0,0xE67E22,0x1E8449,0x7B241C,0x17181A})[i%8+1],M.SmoothPlastic,{ghost=true,soft=true}) end T.ball(c*C(-3.4,3.65,.4),.46,0xFFFFFF,M.SmoothPlastic,{ghost=true,soft=true})
            local lp=part(c*C(0,8.4,0),9,.5,2.2,0x1E7A5A,M.Metal,{ghost=true}) T.face(lp,Enum.NormalId.Bottom,0xFFE9C8,12,2.2)
            local n=part(at(-13.2,8,-5.2,W),12,3,.15,0x14171B,M.Metal,{ghost=true}) T.sign(n,Enum.NormalId.Front,"BEACH CLUB",0xFF6FB0,Enum.Font.PermanentMarker,2.6) T.face(n,Enum.NormalId.Front,0xFF6FB0,14,1.2)
            part(at(-13.9,2,-4.2),3,4,8,0x2B2F34,M.Slate) part(at(-13.9,4.15,-4.2),3.6,.3,8.6,0xA97C50,M.WoodPlanks) for i=0,2 do put(T,"stool",at(-14.9,0,-3.7-i*.62,E),1.1,{free=true}) end
            put(T,"sofaC",at(-19.4,0,-6.9+1.2,E),1.1)
        end
        bed(-10.2,GF,-5.2,W) rug(-10.8,-5.2,12,14,GF,0xD9CDB8) art(-12.85,5,-5.2,E) put(T,"tree2",at(-12.4,GF,-7),.9)
        -- way in from the street, corridor, boards
        put(T,"board",at(-8.1,0,-4.4,E),.8) art(-1.05,5,-6.6,W) rug(-3,-6.8,14,4,0,0x2C6E7C)
        for i=0,4 do T.part(at(-4.5+i*.72,4.8,.35)*A(.06,0,0),2.2,8.6,.34,({0xE8705A,0x3FA9BC,0xF0B84A,0xF7F4EC,0x7C6BD0})[i+1],M.SmoothPlastic,{shape=Enum.PartType.Ball}) end
        T.disc(at(-1.6,3.2,-2.1),6.4,3,0xE3E6E8,M.Metal) part(at(-3.9,2,-2.3),6,4,2.4,0xF4F2ED,M.SmoothPlastic)
        -- ===== upstairs
        local u0=UP
        art(-1.15,u0+6.4,-16.9,W,"art2")
        rug(-4.7,-14.6,22,17,u0,0xE6DFD1) put(T,"sofaD",at(-4.4,u0,-13.1,SO),.78,{free=true}) part(at(-4.6,u0+1.4,-12.2),17,2.8,4,0xFFFFFF,nil,{alpha=1,soft=true}) for _,x in ipairs({-5.4,-4.4,-3.4}) do seat(T,at(x,u0+1.9,-12.6,SO)) end
        put(T,"coffee",at(-4.6,u0,-15.4),1.2) put(T,"piano",at(-4.7,u0,-17.3,pi*1.25),1.1) seat(T,at(-3.9,u0+1.4,-16.6,pi*1.25)) put(T,"tree1",at(-7.9,u0,-18),1)
        shelf(-3.05,u0,-10.1,SO,15) put(T,"sculpt",at(-7.8,u0,-5.9),.75) put(T,"lounge",at(-5.6,u0,-6.1,N),1.1) put(T,"lounge",at(-4,u0,-6.1,N),1.1)
        -- master bedroom with glass on the corner
        rug(1.6,-7.9,15,15,u0,0xD9CDB8) bed(.85,u0,-8.3,E,1.05) part(at(-.66,u0+5.2,-8.3),.4,9,11,0x9A6E46,M.Wood) art(-.55,u0+6,-8.3,E,"art1")
        put(T,"lounge",at(5.4,u0,-6.3,pi*1.8),1.15) put(T,"lounge",at(4.2,u0,-6,N),1.15) put(T,"tv",at(6.2,u0+1.2,-8.7,W),.8,{top=5}) put(T,"tree2",at(6.1,u0,-5.7),1.1)
        -- wardrobe
        for _,y in ipairs({-12.6,-10.25}) do local c=at(1.2,u0,y,y<-11.5 and N or SO) if y<-11.5 then part(c*C(0,9,0),15,.3,2.2,0x6B4A32,M.Wood) part(c*C(0,.4,0),15,.8,2.2,0x6B4A32,M.Wood) glow(c*C(0,8.75,.6),14,.1,.1,0xFFE2B4) for i=0,16 do part(c*C(-7+i*.86,6-(i%3)*.4,0),.5,4.4+(i%3)*.8,1.7,({0x1E2125,0xF4F2ED,0x2C6E7C,0xC9A66A,0x7A3A2C,0x8D99A6})[i%6+1],M.Fabric,{ghost=true,soft=true}) end end end
        part(at(1.2,u0+1.7,-11.3),7,3.4,3,0xF4F2ED,M.Marble) 
        -- bathrooms
        tub(5.95,u0,-11.1,W) basin(4.5,u0,-12.6,N,7) wc(3.88,u0,-11.2,E) shower(5.95,u0,-12.43,N,3.8,3.4)
        basin(4.7,u0,-13.42,SO,5) wc(6.15,u0,-14.2,W) shower(2.65,u0,-13.6,SO,4,3.6)
        basin(-11.4,u0,-10.27,SO,5) wc(-12.25,u0,-11.6,E) shower(-10.9,u0,-12.45,SO,4,3.4)
        -- bedroom towards the sea, guest bedroom, study
        rug(3.6,-16.8,14,12,u0,0xBFD3D6) bed(4.95,u0,-16.45,SO,1) shelf(1.4,u0,-13.35,SO,8) put(T,"lounge",at(.2,u0,-17.6,pi*.75),1.1) art(4.95,u0+5.8,-15.12,SO)
        rug(-10.6,-15.4,14,15,u0,0xD8C7B2) bed(-10.65,u0,-14.5,SO,1) put(T,"lounge",at(-11.9,u0,-17.6,N),1.05) art(-10.65,u0+5.8,-13.16,SO)
        do local c=at(-10.6,u0,-7.6,N) part(c*C(0,2.9,0),10,.3,4.4,0x6B4A32,M.WoodPlanks) for _,x in ipairs({-4.4,4.4}) do part(c*C(x,1.4,0),.4,2.8,4,DARK,M.Metal) end part(c*C(0,4.4,.4),4.4,2.6,.2,DARK,M.Metal) glow(c*C(0,4.4,.52),4.1,2.3,.04,0x7FD9E6) local q=c*C(0,0,3.6) part(q*C(0,1.9,0),2.8,.5,2.8,0x7A5638,M.Leather) part(q*C(0,3.6,1.3),2.8,3.4,.5,0x7A5638,M.Leather) T.disc(q*C(0,.9,0),1.8,.4,DARK,M.Metal) seat(T,q*C(0,2.2,0)) end
        shelf(-10.6,u0,-5.45,SO,13) rug(-10.6,-7.4,13,12,u0,0x2C6E7C)
        for i=0,3 do part(at(-9.85+i*.36,u0+5,-12.75),1.2,5,1,({0xF4F2ED,0x8D99A6,0xE8D3A2,0x2C6E7C})[i+1],M.Fabric,{ghost=true,soft=true}) end
    end
    return {model=model,door=wd,down=down,leave=leave,gate=gate,block=block,house=true,furnish=furnish,
        inside=at(-10.6,3.6,-9.4,W),byLift=at(-3.7,3.6,-4.4,W),porch=C(fx+16,3.6,wz)*A(0,-pi/2,0)}
end
return Villa
