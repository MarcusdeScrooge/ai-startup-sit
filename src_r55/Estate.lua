-- R53 (Claude): homes and dealers. A player starts in his flat, takes the lift down to an underground car park where his own
-- cars stand on their places, picks one and drives out. Cars are bought in three separate dealerships in the city.
-- Shared data, the server part (rooms, portals, halls, who may go where) and the client part (the cars on show, the way
-- in and out, settings).
local Estate={}
local V,C,A=Vector3.new,CFrame.new,CFrame.Angles
local pi=math.pi
local M=Enum.Material
local Villa=require(script.Parent:WaitForChild("Villa"))
local Garage=require(script.Parent:WaitForChild("Garage")) local Walk=require(script.Parent:WaitForChild("Walkin")) -- R109: homes one walks into
local Show=require(script.Parent:WaitForChild("Showroom"))
local Yard=require(script.Parent:WaitForChild("Yard"))
Estate.Villa=Villa
local Water=require(script.Parent:WaitForChild("Water"))
Estate.Water=Water
local function hex(h) return typeof(h)=="Color3" and h or Color3.fromRGB(math.floor(h/65536)%256,math.floor(h/256)%256,h%256) end
Estate.hex=hex
Estate.tier={studio=1,loft=2,penthouse=3,hudson=4,park432=4,chrysler=5,empire=5,parktower=6,beach=7,brick=2,kyoto=4,duplex=6,cedar=4,manor=5,salt=1,carousel=4,horizon=6,isle=7,pelican=8,azur=8,ridge=4,ashford=5,montauk=5,dunehouse=6,larkin=4,alden=7}
Estate.RENT={every=72000,sum=25000} -- R99: the berths of SOLITUDE
Estate.TRUST={every=72000,sum=42000} -- R110: the family safe of ASHFORD HALL
Estate.STOW={x=-13800,y=0,z=14000,yaw=0} -- where the car object waits while the player has no car in the street
local W,D=156,76 -- car park, studs
Estate.size={W=W,D=D}
function Estate.gate(f) return f.gate or f.door*C(-27,0,0) end
function Estate.room(f) local p=f.mid.Position return C(p.X,-48,p.Z)*f.mid.Rotation*(f.under or C()) end
-- The place in the street in front of the car park gate, in the lane next to the house, facing the way the traffic goes.
function Estate.curb(R,gate,f)
    if f and f.start then return V(R.origin+f.start[1],f.start[4] or 0,f.start[2]),f.start[3] end -- R99: where the gate looks at a road that runs along the wall
    local g=(gate*C(0,0,-12)).Position
    local e,_,t=R.near(g.X,g.Z)
    local cx,cz=e and e.a.x+e.dx*t or 0,e and e.a.z+e.dz*t or 0
    if not e or math.abs(cx-g.X)+math.abs(cz-g.Z)>45 then -- a tower in the middle of its block: straight out of the gate
        local look=gate.LookVector
        local p=gate.Position+look*14
        return V(p.X,0,p.Z),math.atan2(look.X,-look.Z)
    end
    local side=(g.X-cx)*-e.dz+(g.Z-cz)*e.dx
    local dir=side>=0 and 1 or -1
    local o=((e.curb or e.w)-5.4)*dir
    return V(cx-e.dz*o,0,cz+e.dx*o),math.atan2(e.dx*dir,-e.dz*dir)
end
-- Sixteen places in two rows, the first ones next to the lift. Cars look at the aisle.
function Estate.bay(k)
    local col=math.floor((k-1)/2)
    local far=k%2==0
    return C(-41+col*14.4,0,far and -25 or 25)*A(0,far and pi or 0,0)
end
Estate.HALL={W=142,D=92,H=20}
function Estate.frame(R,d)
    local g=R.greens[d.lot]
    return C(R.origin+(g[1]+g[3])/2,.16,(g[2]+g[4])/2)*A(0,pi/2,0)*C(0,0,18) -- the front looks at the avenue in the west
end
function Estate.dealerCurb(R,d) return Estate.curb(R,Estate.frame(R,d)*C(0,0,-112)) end
function Estate.stock(Motors,class)
    local list={}
    for i,s in ipairs(Motors) do if not s.hidden and not s.auctionOnly and s.class==class and (s.price or 0)>0 then list[#list+1]=i end end
    table.sort(list,function(a,b) return Motors[a].price<Motors[b].price end)
    return list
end
function Estate.money(n) return n and n>0 and "$"..tostring(math.floor(n)):reverse():gsub("(%d%d%d)","%1,"):reverse():gsub("^,","") or "БЕСПЛАТНО" end
local money=Estate.money

-- ===================================================================== building kit (server)
local up=A(0,0,pi/2)
local function tools(model)
    local T={model=model}
    function T.part(cf,x,y,z,color,mat,o)
        local p=Instance.new(o and o.class or "Part")
        p.Anchored=true p.CanTouch=false p.TopSurface=Enum.SurfaceType.Smooth p.BottomSurface=Enum.SurfaceType.Smooth
        p.Size=V(x,y,z) p.CFrame=cf p.Color=hex(color) p.Material=mat or M.SmoothPlastic
        if o then
            if o.shape then p.Shape=o.shape end
            if o.alpha then p.Transparency=o.alpha end
            if o.ghost then p.CanCollide=false p.CanQuery=false end
            if o.refl then p.Reflectance=o.refl end
            if o.soft then p.CastShadow=false end
            if o.name then p.Name=o.name end
        end
        p.Parent=o and o.parent or model
        return p
    end
    local function with(o,k,v) local n=o and table.clone(o) or {} n[k]=v return n end
    function T.disc(cf,h,d,color,mat,o) return T.part(cf*up,h,d,d,color,mat,with(o,"shape",Enum.PartType.Cylinder)) end
    function T.ball(cf,d,color,mat,o) return T.part(cf,d,d,d,color,mat,with(o,"shape",Enum.PartType.Ball)) end
    -- glowing strip: thin, throws no shadow, nobody bumps into it
    function T.glow(cf,x,y,z,color,o) local n=o and table.clone(o) or {} n.ghost=true n.soft=true return T.part(cf,x,y,z,color,M.Neon,n) end
    function T.point(p,color,range,bright) local l=Instance.new("PointLight") l.Color=hex(color) l.Range=range l.Brightness=bright l.Shadows=false l.Parent=p return l end
    function T.face(p,face,color,range,bright,angle) local l=Instance.new("SurfaceLight") l.Face=face l.Color=hex(color) l.Range=range l.Brightness=bright l.Angle=angle or 120 l.Shadows=false l.Parent=p return l end
    -- burns only from dusk to dawn: the player's device switches everything with this tag (module Prompts)
    function T.night(p,color) p:SetAttribute("Night",hex(color or 0)==hex(0) and 0 or color) if p:IsA("Light") then p.Enabled=false else p.Material=M.SmoothPlastic end game:GetService("CollectionService"):AddTag(p,"NYDNight") return p end
    function T.sign(p,face,text,color,font,bright)
        local g=Instance.new("SurfaceGui") g.Face=face g.LightInfluence=0 g.Brightness=bright or 1.7
        g.SizingMode=Enum.SurfaceGuiSizingMode.PixelsPerStud g.PixelsPerStud=36
        local t=Instance.new("TextLabel") t.Size=UDim2.fromScale(1,1) t.BackgroundTransparency=1 t.TextScaled=true
        t.Font=font or Enum.Font.GothamBlack t.Text=text t.TextColor3=hex(color) t.Parent=g
        g.Parent=p
        return t
    end
    function T.prompt(p,action,object,o)
        local pr=Instance.new("ProximityPrompt") pr.ActionText=action pr.ObjectText=object or "" pr.HoldDuration=o and o.hold or .25
        pr.Style=Enum.ProximityPromptStyle.Custom pr.MaxActivationDistance=math.min(o and o.dist or 7,7) pr.RequiresLineOfSight=false
        if o and o.key then pr.KeyboardKeyCode=o.key end
        if o and o.offset then pr.UIOffset=o.offset end
        pr.Parent=p
        return pr
    end
    -- everything that shines outside of a house, only after dark (see T.night): the same tools with other lamps
    function T.outside()
        local O=setmetatable({},{__index=T})
        function O.glow(cf,x,y,z,color,o) return T.night(T.glow(cf,x,y,z,color,o),color) end
        function O.point(p,color,range,bright) return T.night(T.point(p,color,range*.8,bright*.7)) end
        function O.face(p,face,color,range,bright,angle) return T.night(T.face(p,face,color,range*.8,bright*.6,angle)) end
        return O
    end
    -- ---------- pieces used in several places
    local GOLD=0xD6A84A
    function T.chandelier(cf,r,rows,metal)
        metal=metal or GOLD
        T.part(cf*C(0,1.6,0),.12,3.2,.12,metal,M.Metal,{ghost=true})
        T.disc(cf*C(0,3.1,0),.25,1.6,metal,M.Metal,{ghost=true})
        T.ball(cf,.9,metal,M.Metal,{ghost=true})
        for k=1,rows or 2 do
            local rr,y=r*(1-(k-1)*.36),(k-1)*1.1-.5
            local n=k==1 and 12 or 8
            for i=1,n do
                local a=i/n*2*pi
                local q=cf*A(0,a,0)
                T.part(q*C(0,y,-rr/2)*A(.12,0,0),.08,.08,rr,metal,M.Metal,{ghost=true,soft=true})
                T.part(q*C(0,y+.35,-rr),.16,.5,.16,0xFFF6E4,M.SmoothPlastic,{ghost=true,soft=true})
                T.ball(q*C(0,y+.75,-rr),.36,0xFFE2B0,M.Neon,{ghost=true,soft=true})
                T.ball(q*C(0,y-.45,-rr),.3,0xE8F4FF,M.Glass,{ghost=true,soft=true,alpha=.25,refl=.3})
                T.ball(q*C(0,y-.5,-rr*.62),.24,0xE8F4FF,M.Glass,{ghost=true,soft=true,alpha=.25,refl=.3})
            end
        end
        local core=T.ball(cf*C(0,-.9,0),.7,0xFFE9C4,M.Neon,{ghost=true,soft=true})
        T.point(core,0xFFDDAA,r*6+14,1.5)
        return core
    end
    function T.column(cf,h,d,shaft,mat,metal)
        T.part(cf*C(0,.4,0),d*1.5,.8,d*1.5,metal or shaft,metal and M.Metal or mat)
        T.disc(cf*C(0,h/2,0),h-1.6,d,shaft,mat,{refl=.04})
        T.disc(cf*C(0,1,0),.4,d*1.22,metal or shaft,metal and M.Metal or mat,{ghost=true})
        T.disc(cf*C(0,h-1,0),.5,d*1.25,metal or shaft,metal and M.Metal or mat,{ghost=true})
        T.part(cf*C(0,h-.4,0),d*1.5,.8,d*1.5,metal or shaft,metal and M.Metal or mat,{ghost=true})
    end
    function T.bush(cf,s,pot) -- topiary ball in a planter
        T.part(cf*C(0,1.1*s,0),2.3*s,2.2*s,2.3*s,pot or 0x22262C,M.Concrete)
        T.disc(cf*C(0,2.7*s,0),1.4*s,.35*s,0x5B4030,M.Wood,{ghost=true})
        T.ball(cf*C(0,4.3*s,0),3*s,0x3F6B38,M.LeafyGrass,{ghost=true})
        T.ball(cf*C(0,6.3*s,0),2*s,0x4B7A41,M.LeafyGrass,{ghost=true})
    end
    function T.sofa(cf,w,color,mat)
        T.part(cf*C(0,.9,0),w,1.5,3.6,color,mat or M.Fabric)
        T.part(cf*C(0,2.4,1.5),w,2.6,1,color,mat or M.Fabric)
        for _,x in ipairs({-1,1}) do T.part(cf*C(x*(w/2-.4),1.8,0),.9,1.6,3.6,color,mat or M.Fabric) end
        T.part(cf*C(0,.15,0),w-1,.3,2.8,0x1A1A1C,M.Metal)
    end
    return T
end
Estate.tools=tools

-- ===================================================================== the car parks
local PARK={
    {floor={0x5E6064,M.Concrete,0},wall={0x9A9994,M.Concrete},ceil={0x7C7D7E,M.Concrete},accent=0xFFC428,light=0xE6EEFF,rise=0,H=14,name="ПАРКИНГ"},
    {floor={0x3F454C,M.SmoothPlastic,.12},wall={0x8A4634,M.Brick},ceil={0x2C2E32,M.Metal},accent=0xFF7A32,light=0xFFF0DC,rise=.15,H=14,name="LOFT GARAGE"},
    {floor={0x22262D,M.SmoothPlastic,.18},wall={0x2D323A,M.Slate},ceil={0x1A1C21,M.SmoothPlastic},accent=0x38C8FF,light=0xE4F2FF,rise=.45,H=15,name="SKYLINE GARAGE"},
    {floor={0xE4DFD6,M.Marble,.1},wall={0xC9B79A,M.Limestone},ceil={0xF2EEE8,M.SmoothPlastic},accent=0xFFD9A0,light=0xFFF3DF,rise=.5,H=16,name="PRIVATE COLLECTION"},
    {floor={0x15151A,M.Marble,.16},wall={0x1E1C20,M.Marble},ceil={0x141316,M.SmoothPlastic},accent=0xE2B04A,light=0xFFE6BE,rise=.6,H=18,name="GRAND GARAGE"},
    {floor={0xF1EDE4,M.Marble,.14},wall={0x121216,M.Marble},ceil={0x17151A,M.SmoothPlastic},accent=0xFFC95A,light=0xFFEBC8,rise=.7,H=20,name="THE GOLD COLLECTION"},
    {floor={0xDDE1E4,M.SmoothPlastic,.16},wall={0xEEF1F2,M.Concrete},ceil={0x20262C,M.SmoothPlastic},accent=0x4FE0E8,light=0xF2FAFF,rise=.45,H=17,name="OCEAN GARAGE"},
    {accent=0x7FF0FA,light=0xF4FBFF,rise=.44,H=17,name="REEF GARAGE"}, -- R106: comes whole from tools/rooms/azur.py
}
Estate.PARK=PARK
local GOLD=0xD9A93F
-- R106: the garage behind the reef. The picture is baked (garage_coral), here only what one walks on, the lift and the way out
local function buildReef(f)
    local S=PARK[8] local H,L=S.H,W/2 local model=Instance.new("Model") model.Name="NYDParking_"..f.id local T=tools(model) local part=T.part local base=Estate.room(f) local function at(x,y,z) return base*C(x,y,z) end
    require(script.Parent:WaitForChild("Rooms")).raise("garage_coral",base,{parent=model})
    part(at(0,-.6,0),W,1.1,D,0xE9E4D8,M.Concrete,{name="Floor"}) part(at(0,H+.6,0),W+2,1,D+2,0x1F3A4A,M.Concrete) for _,q in ipairs({-1,1}) do part(at(0,H/2,q*(D/2+.6)),W+2,H,1,0x2B6F7C,M.Concrete) part(at(q*(L+.6),H/2,0),1,H,D,0x2B6F7C,M.Concrete) end
    local gate=at(L-.62,0,0)*A(0,pi/2,0) for k=0,8 do part(gate*C(0,.9+k*1.12,-.2),18,.9,.2,0xC9D3D6,M.Metal,{ghost=true,refl=.12}) end local out=part(gate*C(0,11.6,-.25),14,1.5,.2,0x10222B,M.Metal,{ghost=true}) T.sign(out,Enum.NormalId.Front,"ВЫЕЗД  В  ГОРОД",0x9FF6E0)
    local lift=at(-L+.4,0,0)*A(0,-pi/2,0) local doors for _,q in ipairs({-1,1}) do local d=part(lift*C(q*1.9,4.5,-.4),3.7,9,.25,0xD9B06A,M.Metal,{refl=.2}) doors=doors or d end part(lift*C(0,4.5,-.55),.1,9,.1,0x5A4522,M.Metal,{ghost=true}) T.glow(lift*C(0,9.35,-.45),7.8,.18,.2,S.accent)
    local tag=part(lift*C(0,10.3,-.4),5,1,.2,0x10222B,M.Metal,{ghost=true}) T.sign(tag,Enum.NormalId.Front,"ЛИФТ",0xFFFFFF) local call=part(lift*C(4.6,4,-.5),.7,1.4,.2,0x15181C,M.Metal,{ghost=true}) T.glow(call.CFrame*C(0,.2,-.12),.35,.35,.06,S.accent)
    local toFlat=T.prompt(doors,"Подняться в дом",f.title,{key=Enum.KeyCode.E,dist=10}) local toStreet=T.prompt(call,"Выйти пешком на улицу","Лифт  •  1 этаж",{key=Enum.KeyCode.F,dist=10,offset=Vector2.new(0,76)}) local toRoof=f.bay and T.prompt(tag,"Выйти к вертолёту","Площадка у виллы",{key=Enum.KeyCode.R,dist=13,offset=Vector2.new(0,-76)}) or nil
    for k=1,16 do local b=base*Estate.bay(k) local n=part(b*C(0,1.35,12.55),2.2,1.2,.1,0x10222B,M.Metal,{ghost=true}) T.sign(n,Enum.NormalId.Front,string.format("%02d",k),S.accent) if k%4<2 then T.point(part(b*C(0,H-3,0),.3,.2,.3,0,nil,{alpha=1,ghost=true,soft=true}),S.light,28,.7) end end
    model:SetAttribute("Flat",f.id) model.Parent=workspace return {model=model,toFlat=toFlat,toStreet=toStreet,toRoof=toRoof,lift=lift,base=base}
end
local function buildParking(f,tier)
    if tier==8 then return buildReef(f) end
    local S=PARK[tier]
    local H=S.H
    local ocean=tier==7
    if ocean then tier=3 end -- the same bones as the Skyline garage, other colours, and the sea behind glass
    local model=Instance.new("Model") model.Name="NYDParking_"..f.id
    local T=tools(model)
    local part,glow=T.part,T.glow
    local base=Estate.room(f)
    local function at(x,y,z) return base*C(x,y,z) end
    local L=W/2
    -- shell
    part(at(0,-.5,0),W,1,D,S.floor[1],S.floor[2],{refl=S.floor[3],name="Floor"})
    part(at(0,H+.5,0),W+2,1,D+2,S.ceil[1],S.ceil[2])
    for _,q in ipairs({-1,1}) do
        part(at(0,H/2,q*(D/2+.5)),W+2,H,1,S.wall[1],S.wall[2])
        part(at(q*(L+.5),H/2,0),1,H,D,S.wall[1],S.wall[2])
    end
    local gold=tier>=5 and GOLD or nil
    -- the way out: a wide shutter with an arrow, at the far end
    local gate=at(L-.4,0,0)*A(0,pi/2,0)
    part(gate*C(0,5.6,0),19,11.2,.5,tier>=4 and 0x201D1A or 0x33373D,M.Metal)
    for k=0,8 do part(gate*C(0,.9+k*1.12,-.35),16.4,.9,.2,tier>=5 and 0x8D7440 or 0x5B626B,M.Metal,{ghost=true}) end
    local out=part(gate*C(0,12.1,-.4),14,1.5,.3,0x0E1210,M.Metal,{ghost=true})
    T.sign(out,Enum.NormalId.Front,"ВЫЕЗД  В  ГОРОД",0x6BFF9E)
    glow(gate*C(0,11.15,-.45),16.6,.16,.16,0x44FF88)
    for k=0,3 do
        local arrow=part(at(L-14-k*9,.02,0),3.2,.05,.7,tier>=4 and (gold or 0xC9A66A) or 0xF2F2EE,M.SmoothPlastic,{ghost=true,soft=true})
        for _,q in ipairs({-1,1}) do part(arrow.CFrame*C(1.2,0,q*.7)*A(0,q*pi/4,0),2.2,.05,.6,arrow.Color,M.SmoothPlastic,{ghost=true,soft=true}) end
    end
    -- the lift, in the west wall
    local lift=at(-L+.4,0,0)*A(0,-pi/2,0)
    part(lift*C(0,5.6,0),11,11.2,.6,tier>=5 and 0x2A2420 or tier>=3 and 0x23272E or 0x6E737A,tier>=5 and M.Marble or M.Metal)
    local doors
    for _,q in ipairs({-1,1}) do
        local d=part(lift*C(q*1.9,4.5,-.4),3.7,9,.25,tier>=5 and 0xE0B455 or 0xC3C9CF,M.Metal,{refl=.2})
        doors=doors or d
    end
    part(lift*C(0,4.5,-.55),.1,9,.1,0x30343A,M.Metal,{ghost=true})
    glow(lift*C(0,9.4,-.45),8,.18,.2,S.accent)
    local tag=part(lift*C(0,10.3,-.4),7,1.1,.2,0x101317,M.Metal,{ghost=true})
    T.sign(tag,Enum.NormalId.Front,"ЛИФТ",0xFFFFFF)
    local call=part(lift*C(4.6,4,-.4),.7,1.4,.2,0x15181C,M.Metal,{ghost=true}) glow(call.CFrame*C(0,.2,-.12),.35,.35,.06,S.accent)
    local toFlat=T.prompt(doors,ocean and "Подняться в дом" or "Подняться в квартиру",f.title,{key=Enum.KeyCode.E,dist=10})
    local toStreet=T.prompt(call,"Выйти пешком на улицу","Лифт  •  1 этаж",{key=Enum.KeyCode.F,dist=10,offset=Vector2.new(0,76)})
    local toRoof=T.prompt(tag,"Подняться на крышу","Вертолётная площадка",{key=Enum.KeyCode.R,dist=13,offset=Vector2.new(0,-76)})
    -- name of the place over the lift
    local name=part(at(-L+.2,H-2.1,0)*A(0,-pi/2,0),34,2.2,.2,S.wall[1],S.wall[2],{ghost=true,alpha=1})
    T.sign(name,Enum.NormalId.Front,S.name,S.accent,tier>=4 and Enum.Font.Bodoni or Enum.Font.GothamBlack,2)
    -- places
    for k=1,16 do
        local b=base*Estate.bay(k)
        local n=string.format("%02d",k)
        if tier==1 then
            for _,q in ipairs({-1,1}) do part(b*C(q*6.6,.02,0),.35,.05,21,0xF2F2EE,M.SmoothPlastic,{ghost=true,soft=true}) end
            part(b*C(0,.02,10.4),13,.05,.35,0xF2F2EE,M.SmoothPlastic,{ghost=true,soft=true})
            part(b*C(0,.35,8.8),7.4,.6,.7,0xE8B820,M.Concrete)
        elseif tier==2 then
            part(b*C(0,.07,0),12.6,.15,21,0x2B2F35,M.SmoothPlastic,{refl=.1,soft=true})
            for _,q in ipairs({-1,1}) do glow(b*C(q*6.35,.1,0),.14,.12,21,S.accent) end
        elseif tier==3 then
            part(b*C(0,.24,0),12,.45,20,0x15181D,M.SmoothPlastic,{refl=.2})
            glow(b*C(0,.08,0),12.4,.12,20.4,S.accent)
        elseif tier==4 then
            part(b*C(0,.27,0),12,.5,20,0xFAF8F4,M.Marble,{refl=.12})
            glow(b*C(0,.08,0),12.5,.12,20.5,0xFFE2B4)
        else
            part(b*C(0,.32,0),12,S.rise-.02,20,tier==5 and 0x0D0D10 or 0x18161A,M.Marble,{refl=.2})
            for _,q in ipairs({-1,1}) do
                part(b*C(q*6.05,.32,0),.18,S.rise+.04,20.3,GOLD,M.Metal,{refl=.25,ghost=true})
                part(b*C(0,.32,q*10.05),12.3,S.rise+.04,.18,GOLD,M.Metal,{refl=.25,ghost=true})
            end
            glow(b*C(0,.05,0),12.9,.08,20.9,S.accent)
        end
        -- number on the wall behind the car
        local plate=part(b*C(0,tier>=3 and 8.6 or 6.6,12.75),tier>=3 and 3 or 2.6,2,.2,tier==1 and 0xE8B820 or 0x14171B,M.Metal,{ghost=true})
        T.sign(plate,Enum.NormalId.Front,n,tier==1 and 0x202020 or S.accent)
        -- a lamp over every place, a light source over every second one
        local y=H-(tier>=4 and 1.2 or .4)
        if tier==1 then
            part(b*C(0,y,0),1.4,.5,9,0xB9BDC2,M.Metal,{ghost=true})
            local tube=glow(b*C(0,y-.3,0),.9,.16,8.6,S.light)
            if k%4<2 then T.face(tube,Enum.NormalId.Bottom,S.light,24,1.7) end
        elseif tier==2 then
            for j=0,5 do -- hexagons of light
                local a=j*pi/3
                glow(b*C(math.sin(a)*3.1,y,math.cos(a)*3.1-1)*A(0,a,0),3.5,.16,.22,j%2==0 and S.light or 0xFFD9B0)
            end
            local core=part(b*C(0,y,-1),.4,.2,.4,0xFFFFFF,M.Neon,{ghost=true,soft=true})
            if k%4<2 then T.point(core,S.light,28,({1.6,1.6,1.9,1.25,1.9,1.6})[tier]) end
        else
            for _,q in ipairs({-1,1}) do glow(b*C(q*4.4,y,0),.22,.16,18,S.light) end
            for _,q in ipairs({-1,1}) do glow(b*C(0,y,q*9),9,.16,.22,S.light) end
            local core=part(b*C(0,y,0),.4,.2,.4,0xFFFFFF,M.Neon,{ghost=true,soft=true})
            if k%4<2 then T.point(core,S.light,30,({1.6,1.6,1.9,1.25,1.9,1.6})[tier]) end
        end
    end
    -- columns between the places
    for c=0,8,2 do
        for _,q in ipairs({-1,1}) do
            local x=-48.2+c*14.4
            if x<L-6 then
                local cf=at(x,0,q*13.4)
                if tier<=2 then
                    part(cf*C(0,H/2,0),2,H,2,tier==1 and 0xA9A8A2 or 0x33363B,tier==1 and M.Concrete or M.Metal)
                    for j=0,3 do part(cf*C(0,.6+j*1.1,0),2.08,.56,2.08,j%2==0 and 0x1C1C1C or (tier==1 and 0xE8B820 or S.accent),M.SmoothPlastic,{ghost=true}) end
                elseif tier==3 then
                    part(cf*C(0,H/2,0),1.6,H,1.6,0x15181D,M.Metal) glow(cf*C(0,H/2,-q*.86),.18,H-2,.1,S.accent)
                elseif tier==4 then T.column(cf,H,1.9,0xF4F0EA,M.Marble,0xBFA173)
                else T.column(cf,H,2.2,tier==5 and 0x101014 or 0xF4F1EA,M.Marble,GOLD) end
            end
        end
    end
    -- what makes each of them its own place
    if tier==1 then
        for _,q in ipairs({-1,1}) do
            part(at(0,H-1.1,q*16),W-4,.7,.7,0xB23A2C,M.Metal,{ghost=true}) part(at(0,H-1.5,q*18),W-4,.45,.45,0x8A9098,M.Metal,{ghost=true})
        end
        for x=-60,60,20 do part(at(x,H-.6,0),1.6,1.2,D,0x86878A,M.Concrete,{ghost=true}) end
        local rack=at(-L+4,0,28)*A(0,-pi/2,0)
        part(rack*C(0,3.4,-.2),9,.3,2,0x3A6EA5,M.Metal) part(rack*C(0,6,-.2),9,.3,2,0x3A6EA5,M.Metal) part(rack*C(0,.9,-.2),9,.3,2,0x3A6EA5,M.Metal)
        for i=-1,1 do for y=0,1 do T.disc(rack*C(i*2.9,4.5+y*2.6,-.2)*A(pi/2,0,0),1,2.4,0x17181A,M.Rubber or M.SmoothPlastic,{ghost=true}) end end
        for i=0,2 do T.disc(at(-L+4,.5+i,-30),.96,2.9,0x17181A,M.SmoothPlastic) end
        part(at(-L+3.4,1.8,-22),3,3.6,5,0xC23A2E,M.Metal) for i=0,3 do part(at(-L+4.95,.7+i*.8,-22),.1,.6,4.4,0x8E2A22,M.Metal,{ghost=true}) end
        T.disc(at(-L+3,1.6,20),3.2,2.2,0x2E6B8C,M.Metal)
    elseif tier==2 then
        for x=-60,60,20 do part(at(x,H-.7,0),1,1.4,D,0x1E2024,M.Metal,{ghost=true}) end
        local neon=part(at(-L+.35,6.5,-24)*A(0,-pi/2,0),16,4,.2,0x15171B,M.Metal,{ghost=true})
        T.sign(neon,Enum.NormalId.Front,"ALL NIGHT",0xFF5E3A,Enum.Font.PermanentMarker,2.4) T.face(neon,Enum.NormalId.Front,0xFF5E3A,14,1.2)
        T.sofa(at(-L+9,0,24)*A(0,pi,0),9,0x5A3A28,M.Leather)
        part(at(-L+9,.9,19.2),5,.25,2.6,0x6B4A32,M.WoodPlanks) part(at(-L+9,.4,19.2),4,.7,.3,0x202226,M.Metal)
        part(at(-L+3,1.8,-22),3,3.6,9,0x23262B,M.Metal) part(at(-L+3,3.7,-22),3.3,.25,9.4,0x8A6242,M.WoodPlanks)
        T.disc(at(-L+4,1.6,31),3.2,2.2,0xC4562E,M.Metal) T.disc(at(-L+6.6,1.6,33),3.2,2.2,0x2F3A44,M.Metal)
    else
        -- slats or panels on the long walls, a cove of light under the ceiling
        for _,q in ipairs({-1,1}) do
            glow(at(0,H-.9,q*(D/2-.35)),W-3,.22,.22,S.accent)
            glow(at(0,.35,q*(D/2-.25)),W-3,.16,.16,S.accent)
            for x=-L+6,L-6,tier==4 and 3 or 14 do
                if tier==4 then part(at(x,H/2-.5,q*(D/2-.2)),.7,H-2.4,.35,0x8B6242,M.Wood,{ghost=true})
                elseif tier==3 then part(at(x,H/2,q*(D/2-.2)),.3,H-2,.3,0x3E4650,M.Metal,{ghost=true})
                else
                    part(at(x,H/2,q*(D/2-.15)),.35,H-1.6,.3,GOLD,M.Metal,{ghost=true,refl=.2})
                    if tier==6 then for j=-1,1 do part(at(x+7,H/2+j*4.4,q*(D/2-.12)),9,.18,.2,GOLD,M.Metal,{ghost=true,refl=.2}) end end
                end
            end
        end
        -- a corner to sit in, by the lift
        local rug=part(at(-L+12,.05,26),16,.1,14,tier==3 and 0x3B4450 or tier==4 and 0xCDBfA6 or 0x4A1220,M.Carpet,{soft=true,ghost=true})
        local seat=tier==3 and 0x55606C or tier==4 and 0xEDE6DA or tier==5 and 0x0F4A3C or 0xF4EFE6
        T.sofa(at(-L+12,0,31)*A(0,0,0),11,seat,tier>=5 and M.Fabric or M.Leather)
        T.sofa(at(-L+5.4,0,25)*A(0,-pi/2,0),7,seat,tier>=5 and M.Fabric or M.Leather)
        T.disc(at(-L+12.5,.9,25),.25,4.6,tier>=4 and 0xF4F1EA or 0x1A1D22,M.Marble,{refl=.1}) T.disc(at(-L+12.5,.4,25),.8,1.2,gold or 0x7C838B,M.Metal)
        T.bush(at(-L+20,0,33.5),1,tier>=5 and 0x1A181C or 0x3A3F46) T.bush(at(-L+3.4,0,34),1,tier>=5 and 0x1A181C or 0x3A3F46)
        -- bar on the other side
        part(at(-L+4.5,2,-26),3,4,15,tier==4 and 0x8B6242 or 0x17181C,tier==4 and M.Wood or M.Marble) part(at(-L+4.5,4.1,-26),3.6,.3,15.6,tier>=5 and 0xF1EDE4 or 0x26292E,M.Marble,{refl=.12})
        glow(at(-L+6.1,.5,-26),.1,.16,15,S.accent)
        part(at(-L+.9,6.4,-26),1.2,7,14,0x201A16,M.Wood)
        for r=0,2 do
            glow(at(-L+1.55,3.6+r*2.2,-26),.1,.1,13.4,S.accent)
            for i=0,9 do T.part(at(-L+1.7,4.45+r*2.2,-31.8+i*1.3)*up,1.3,.44,.44,({0x7A2E22,0x2F6B45,0xC79A3C,0xDDE6EE,0x3A2A5A})[(i*3+r)%5+1],M.Glass,{ghost=true,soft=true,shape=Enum.PartType.Cylinder}) end
        end
        for i=-1,1 do T.disc(at(-L+8.6,1.3,-26+i*4.4),2.6,.3,0x7C838B,M.Metal,{ghost=true}) T.disc(at(-L+8.6,2.75,-26+i*4.4),.4,1.9,seat,M.Leather) end
        if tier>=5 then
            for _,x in ipairs({-46,-9,28,60}) do T.chandelier(at(x,H-4.4,0),tier==6 and 4.4 or 3.4,tier==6 and 3 or 2) end
            part(at(0,.03,0),W-4,.06,9,tier==5 and 0x3E0E16 or 0x6B1020,M.Carpet,{ghost=true,soft=true})
            for _,q in ipairs({-1,1}) do part(at(0,.05,q*4.7),W-4,.08,.35,GOLD,M.Metal,{ghost=true,soft=true,refl=.2}) end
        end
        if tier==6 then
            -- gold coffers in the ceiling and two golden walls at the ends
            for x=-L+9,L-9,12 do part(at(x,H-.3,0),.5,.6,D,GOLD,M.Metal,{ghost=true,refl=.2}) end
            for _,z in ipairs({-24,-12,12,24}) do part(at(0,H-.3,z),W,.6,.5,GOLD,M.Metal,{ghost=true,refl=.2}) end
            for _,q in ipairs({-1,1}) do
                part(at(-L+.3,H/2,q*13),.4,H-1,10,GOLD,M.Foil,{ghost=true,refl=.15}) part(at(L-.3,H/2,q*17),.4,H-1,12,GOLD,M.Foil,{ghost=true,refl=.15})
                T.column(at(-L+3,0,q*8),H,2.4,0xF4F1EA,M.Marble,GOLD)
            end
        end
    end
    if ocean then
        -- the pool lies over the aisle: a ceiling of water, and two tanks with fish at the far end
        local w=part(at(4,H-.35,0),118,.5,12,0x39C9DE,M.Glass,{alpha=.35,ghost=true,soft=true}) glow(at(4,H-.1,0),118,.1,12,0x2BB7D0,{alpha=.25})
        for x=-50,54,13 do part(at(x,H-.7,0),.4,.5,12.6,0x15181C,M.Metal,{ghost=true}) local s=part(at(x+6.5,H-.7,0),.4,.2,.4,0x7FF0FA,M.Neon,{ghost=true,soft=true}) if x%2==0 then T.point(s,0x7FEFFA,24,1.2) end end
        for _,q in ipairs({-1,1}) do
            local c=at(L-.2,0,q*24)*A(0,pi/2,0)
            part(c*C(0,1,-1.6),26,2,3.6,0x15181C,M.Metal) part(c*C(0,H-1.6,-1.6),26,3,3.6,0x15181C,M.Metal)
            part(c*C(0,H/2,-.1),26,H-4,.2,0x0E6F8C,M.SmoothPlastic,{ghost=true}) local g=part(c*C(0,H/2,-1.7),25.6,H-4.2,3,0x3FCBE0,M.Glass,{alpha=.55,soft=true}) T.face(g,Enum.NormalId.Front,0x5FE6F5,22,1.8)
            part(c*C(0,2.3,-1.6),25,.7,2.6,0xE8D3A2,M.Sand,{ghost=true})
            for i=0,7 do T.ball(c*C(-11+i*3.2,2.9+(i%3)*.4,-1.4),1.4+(i*7%5)*.3,({0xE8705A,0xF0B84A,0xB85FC0,0xFF8FA8})[i%4+1],M.Pebble,{ghost=true,soft=true}) end
            for i=0,10 do local f_=c*C(-11+(i*5.3)%22,4+(i*3.7)%(H-8),-1.2-(i%3)*.5) T.part(f_,1.5,.9,.3,({0xFFA531,0x3E7BFF,0xFFE04A,0xFF5E7A,0xF4F4F4})[i%5+1],M.SmoothPlastic,{shape=Enum.PartType.Ball,ghost=true,soft=true}) part(f_*C(i%2==0 and .85 or -.85,0,0)*A(0,0,pi/4),.5,.5,.12,({0xFFA531,0x3E7BFF,0xFFE04A,0xFF5E7A,0xF4F4F4})[i%5+1],M.SmoothPlastic,{ghost=true,soft=true}) end
            for i=0,1 do local b=part(c*C(-6+i*12,2.7,-1.4),.6,.2,.6,0xFFFFFF,nil,{alpha=1,ghost=true,soft=true}) local e=Instance.new("ParticleEmitter") e.Texture="rbxasset://textures/particles/sparkles_main.dds" e.Rate=7 e.Lifetime=NumberRange.new(1.8,2.3) e.Speed=NumberRange.new(3.5,4.5) e.SpreadAngle=Vector2.new(3,3) e.Size=NumberSequence.new(.22,.4) e.Transparency=NumberSequence.new(.3) e.Color=ColorSequence.new(Color3.fromRGB(215,250,255)) e.Parent=b end
        end
    end
    model:SetAttribute("Flat",f.id)
    model.Parent=workspace
    return {model=model,toFlat=toFlat,toStreet=toStreet,toRoof=toRoof,lift=lift,base=base}
end

-- ===================================================================== street doors
-- Every house gets its own entrance: from a plain lit canopy to a marble portal with gold, and a gate of the car park beside it.
local PORTAL={
    {w=13,h=12.5,frame={0x3B3F45,M.Metal},trim=0x9AA2AA,door={0x2A2E33,0xFFE2B8},cloth=0x1F4A40,text=0xFFE2AE},
    {w=15,h=13,frame={0x7A3F2F,M.Brick},trim=0x1C1E22,door={0x1C1E22,0xFFD6A0},cloth=0x23262C,text=0xFFA35A},
    {w=18,h=14.5,frame={0x24282F,M.Slate},trim=0x58CCF6,door={0x15181D,0xCFEFFF},cloth=0x15181D,text=0xD8F3FF},
    {w=22,h=16,frame={0xD8C6A6,M.Limestone},trim=0xBF9A5E,door={0x5A3F28,0xFFE6BE},cloth=0x4A3626,text=0xFFE9C0},
    {w=24,h=18,frame={0x16161A,M.Marble},trim=GOLD,door={0x1A1712,0xFFDFA6},cloth=0x111114,text=0xFFCF6E},
    {w=26,h=21,frame={0xF1ECE2,M.Marble},trim=GOLD,door={0x17130E,0xFFE8B8},cloth=0x0F0E11,text=0xFFD470},
}
-- a small brass plate at eye level: name and, if it is for sale, the price
local function plate(T,cf,f,price)
    local brass=T.part(cf,1.5,1.9,.1,0xB08C52,M.Metal,{ghost=true}) local p=T.sign(brass,Enum.NormalId.Front,f.title..(price>0 and "\n"..money(price) or ""),0x2A2118,Enum.Font.GothamBold) p.Parent.LightInfluence=1 p.Parent.Brightness=1 p.Parent.MaxDistance=60
end
local function carGate(T,g,tier,S) -- the gate of the car park, with the first yards of the way down
    local part,glow=T.part,T.glow
    part(g*C(0,6.4,0),18,12.8,.6,S and S.frame[1] or 0xE9E5DC,S and S.frame[2] or M.Concrete)
    part(g*C(0,5.4,-.36),15,10.8,.2,0x14171A,M.Metal)
    for k=0,8 do part(g*C(0,.8+k*1.12,-.5),14.2,.9,.16,tier>=5 and 0x8D7440 or 0x59616A,M.Metal,{ghost=true}) end
    for _,q in ipairs({-1,1}) do
        for k=0,4 do part(g*C(q*7.5,1+k*2,-.55),.7,1,.24,k%2==0 and 0xFFC428 or 0x181818,M.SmoothPlastic,{ghost=true}) end
        glow(g*C(q*7.5,11.7,-.7),.7,.5,.4,0xFFE2B4)
    end
    local head=part(g*C(0,12.2,-.5),14,1.7,.3,0x0F1418,M.Metal,{ghost=true})
    T.sign(head,Enum.NormalId.Front,"P   ПАРКИНГ ЖИТЕЛЕЙ",0xFFFFFF)
    part(g*C(0,.2,-5.4),14,.1,9.6,0x2C2F33,M.Asphalt,{ghost=true,soft=true})
    for k=-2,2 do part(g*C(k*3,.27,-5.4)*A(0,.5,0),.7,.06,8,0xFFC428,M.SmoothPlastic,{ghost=true,soft=true}) end
end
local function buildPortal(f,tier,price)
    local S=PORTAL[tier]
    local model=Instance.new("Model") model.Name="NYDPortal_"..f.id
    local T=tools(model).outside()
    local part,glow=T.part,T.glow
    local cf=f.door
    local function at(x,y,z) return cf*C(x,y,z) end
    local w,h=S.w,S.h
    local grand=tier>=4
    part(at(0,h/2,0),w,h,.7,S.frame[1],S.frame[2])
    -- doors in the middle: two leaves of glass in metal, warm light behind them
    local door
    part(at(0,5.6,-.42),10.2,11.2,.3,S.door[1],M.Metal)
    T.night(part(at(0,5.2,-.56),8.6,9.8,.08,0x6B5B46,nil,{alpha=.45,ghost=true,soft=true}),0xB98F5C) -- a warm hall behind the glass, no lamp
    for _,q in ipairs({-1,1}) do
        local d=part(at(q*2.25,5.1,-.72),4.2,9.8,.22,0xBFD8E6,M.Glass,{alpha=.55,refl=.15}) door=door or d
        for _,x in ipairs({-2,2}) do part(at(q*2.25+x,5.1,-.76),.32,10,.34,S.trim,M.Metal,{ghost=true}) end
        for _,y in ipairs({.35,9.9}) do part(at(q*2.25,y,-.76),4.3,.36,.34,S.trim,M.Metal,{ghost=true}) end
        part(at(q*.62,5,-1.05),.16,3.4,.16,S.trim,M.Metal,{ghost=true,refl=.2})
    end
    -- canopy with the name of the house and lamps under it
    local cw,cd=math.min(w,grand and 18 or 13),grand and 7.4 or 6
    local cy=grand and 13 or 11.8
    local roof=part(at(0,cy,-cd/2-.3),cw,.8,cd,S.cloth,grand and M.Metal or M.Fabric)
    for _,q in ipairs({-1,1}) do part(at(q*(cw/2+.05),cy,-cd/2-.3),.16,1,cd+.2,S.trim,M.Metal,{ghost=true}) end
    part(at(0,cy-.45,-cd-.32),cw+.2,.16,.2,S.trim,M.Metal,{ghost=true}) glow(at(0,cy-.52,-cd/2-.3),cw-1.4,.1,cd-1.4,S.door[2],{alpha=.15})
    local front=part(at(0,cy+.95,-cd-.35),cw,1.5,.25,S.cloth,M.Metal,{ghost=true})
    T.sign(front,Enum.NormalId.Front,f.title,S.text,grand and Enum.Font.Bodoni or Enum.Font.GothamBlack,2)
    T.face(roof,Enum.NormalId.Bottom,0xFFE2B8,20,grand and 2.4 or 1.7)
    -- wall lanterns
    for _,q in ipairs({-1,1}) do
        local x=q*(w/2-1.3)
        part(at(x,8,-.7),.8,2.4,.7,S.trim,M.Metal,{ghost=true}) local l=glow(at(x,8,-1.05),.5,1.9,.3,0xFFDFA8)
        T.point(l,0xFFD9A0,13,1)
        if tier>=2 then T.bush(at(q*(w/2-1.6),0,-3.4),tier>=4 and .95 or .8,grand and 0x1A1A1E or 0x3A3F46) end
    end
    if tier>=3 then
        local red=tier==3 and 0x1D2A38 or tier==4 and 0x3A2A1E or 0x7A1020
        part(at(0,.12,-4.6),6.2,.1,8.6,red,M.Carpet,{ghost=true,soft=true})
        for _,q in ipairs({-1,1}) do part(at(q*3.2,.13,-4.6),.22,.12,8.6,S.trim,M.Metal,{ghost=true,soft=true}) end
    end
    if grand then
        -- posts with ropes, columns, a stepped crown with light washing the stone
        for _,q in ipairs({-1,1}) do
            for i=0,2 do
                local p=at(q*4.3,0,-2.6-i*2.7)
                T.disc(p*C(0,.12,0),.2,1.2,S.trim,M.Metal,{ghost=true}) T.disc(p*C(0,1.7,0),3.2,.2,S.trim,M.Metal,{ghost=true}) T.ball(p*C(0,3.4,0),.46,S.trim,M.Metal,{ghost=true})
                if i<2 then part(p*C(0,2.8,-1.35),.18,.18,2.5,0x8A1525,M.Fabric,{ghost=true}) end
            end
            T.column(at(q*7.2,0,-1.5),h-1,1.7,tier==5 and 0x101014 or 0xF6F2EA,M.Marble,S.trim)
        end
        part(at(0,h+.5,-.5),w+1.6,1.2,2,S.trim,M.Metal,{ghost=true,refl=.12})
        part(at(0,h+1.6,-.2),w-3,1.2,1.4,S.frame[1],S.frame[2],{ghost=true})
        glow(at(0,h-.4,-1.2),w-1,.18,.2,0xFFDC9E)
        local crest=part(at(0,h-2.1,-.55),9,2.4,.25,tier==6 and 0x17130E or S.frame[1],M.Marble,{ghost=true,alpha=tier==4 and 1 or 0})
        T.sign(crest,Enum.NormalId.Front,"N Y D",S.text,Enum.Font.Bodoni,2)
    end
    if tier>=5 then -- deco fins, lit from below
        for i=1,4 do for _,q in ipairs({-1,1}) do
            local y=h+7-i*1.5
            part(at(q*(i*2.6),y/2+h/2+1.4,-.1),.5,y-h+6,.7,S.trim,M.Metal,{ghost=true,refl=.15})
        end end
        part(at(0,h+6,-.1),.9,9,.9,S.trim,M.Metal,{ghost=true,refl=.15}) T.night(T.ball(at(0,h+11,-.1),1.7,0xFFE2A6,nil,{ghost=true}),0xFFE2A6)
        local wash=glow(at(0,h+1.4,-1),w-4,.14,.14,0xFFD890) T.face(wash,Enum.NormalId.Top,0xFFCF80,20,2)
    end
    plate(T,at(5.55,5.4,-.62),f,price)
    local g=Estate.gate(f) carGate(T,g,tier,S)
    model.Parent=workspace
    return {door=door,gate=g}
end

-- ===================================================================== furniture (one uploaded kit, tools/furnkit.py)
local KIT_ASSET=136420176257518
local PIECES={"sofaL","tableW","art1","bed","night","lounge","art2","stool","kitchen","dining","pendant","board","coffee","tv","sofaD","sofaC","armR","tree1","tree2","piano","sculpt","sphere","desk"}
local kit
local function loadKit()
    if kit~=nil then return kit end
    local model
    for try=1,4 do
        local ok,res=pcall(function() return game:GetService("InsertService"):LoadAsset(KIT_ASSET) end)
        if ok and res then model=res break end
        task.wait(try*1.5)
    end
    kit=false
    if not model then warn("[NYD] furniture kit did not load") return kit end
    local ref
    for _,d in ipairs(model:GetDescendants()) do if d:IsA("BasePart") and d.Name=="REF" then ref=d break end end
    if not ref then warn("[NYD] furniture kit: no reference") return kit end
    local k=1/ref.Size.X
    local out={}
    for i,name in ipairs(PIECES) do out[name]={at=40*i,parts={}} end
    for _,d in ipairs(model:GetDescendants()) do
        local name,_,color=string.match(d.Name,"^F_(%w+)_(%d+)_?(%x*)")
        if name and d:IsA("MeshPart") and out[name] then
            local rel=ref.CFrame:ToObjectSpace(d.CFrame)
            local e={p=d,size=d.Size*k,cf=C(-out[name].at,0,0)*A(0,pi,0)*C(rel.Position*k)*rel.Rotation} -- the import turns the whole kit half round
            d.Anchored=true d.CanCollide=false d.CanQuery=false d.CanTouch=false
            if color and #color==6 then d.Color=hex(tonumber(color,16)) end
            local parts=out[name].parts parts[#parts+1]=e
        end
    end
    for name,piece in pairs(out) do
        local lo,hi=V(1e6,1e6,1e6),V(-1e6,-1e6,-1e6)
        for _,e in ipairs(piece.parts) do
            local r=e.cf.Rotation
            local h=V(math.abs(r.RightVector.X)*e.size.X+math.abs(r.UpVector.X)*e.size.Y+math.abs(r.LookVector.X)*e.size.Z,
                math.abs(r.RightVector.Y)*e.size.X+math.abs(r.UpVector.Y)*e.size.Y+math.abs(r.LookVector.Y)*e.size.Z,
                math.abs(r.RightVector.Z)*e.size.X+math.abs(r.UpVector.Z)*e.size.Y+math.abs(r.LookVector.Z)*e.size.Z)/2
            local p=e.cf.Position
            lo=V(math.min(lo.X,p.X-h.X),math.min(lo.Y,p.Y-h.Y),math.min(lo.Z,p.Z-h.Z))
            hi=V(math.max(hi.X,p.X+h.X),math.max(hi.Y,p.Y+h.Y),math.max(hi.Z,p.Z+h.Z))
        end
        piece.lo,piece.hi=lo,hi
    end
    kit=out
    return kit
end
-- put(T,name,cf,scale,o): one piece, floor at cf; an invisible box makes it solid. o.free: nothing to bump into
local function put(T,name,cf,scale,o)
    local piece=kit and kit[name]
    if not piece or #piece.parts==0 then return false end
    scale=scale or 1
    for _,e in ipairs(piece.parts) do
        local p=e.p:Clone()
        p.Size=e.size*scale p.CFrame=cf*C(e.cf.Position*scale)*e.cf.Rotation
        p.CastShadow=not (o and o.soft)
        p.Parent=T.model
    end
    if not (o and o.free) then
        local lo,hi=piece.lo*scale,piece.hi*scale
        local s=hi-lo
        local q=T.part(cf*C((lo+hi)/2*V(1,0,1)+V(0,math.min(s.Y,o and o.top or 9)/2,0)),s.X*.94,math.min(s.Y,o and o.top or 9),s.Z*.94,0xFFFFFF,nil,{alpha=1,soft=true})
        q.CanQuery=false
    end
    return true
end
-- R64: boutique seating uses this already-loaded, credited kit. No second InsertService request,
-- no placeholder furniture; keep a strict per-piece mesh budget and one harmless collider.
function Estate.boutiqueFurniture(parent,name,cf,maxSize)
    if name~="armR" and name~="lounge" and name~="tableW" then return false end
    local untilTime=os.clock()+55
    while kit==nil and os.clock()<untilTime do task.wait(.25) end
    local piece=kit and kit[name]
    if not piece or #piece.parts<1 or #piece.parts>12 then return false end
    local extent=piece.hi-piece.lo
    if extent.X<.01 or extent.Y<.01 or extent.Z<.01 then return false end
    local k=math.min(1,maxSize.X/extent.X,maxSize.Y/extent.Y,maxSize.Z/extent.Z)
    if k<=0 then return false end
    local model=Instance.new("Model") model.Name="BoutiqueFurniture_"..name
    model:SetAttribute("LicensedFurniture",name) model:SetAttribute("MeshCount",#piece.parts)
    for _,e in ipairs(piece.parts) do
        local p=e.p:Clone()
        p.Size=e.size*k p.CFrame=cf*C(e.cf.Position*k)*e.cf.Rotation
        p.Anchored=true p.CanCollide=false p.CanTouch=false p.CanQuery=false p.CastShadow=false
        p.Parent=model
    end
    local lo,hi=piece.lo*k,piece.hi*k
    local size=hi-lo local h=math.min(size.Y,3.5)
    local box=Instance.new("Part") box.Name="FurnitureCollision"
    box.Size=V(size.X*.9,h,size.Z*.9)
    box.CFrame=cf*C((lo.X+hi.X)/2,lo.Y+h/2,(lo.Z+hi.Z)/2)
    box.Transparency=1 box.Anchored=true box.CanCollide=true box.CanTouch=false box.CastShadow=false box.Parent=model
    model.Parent=parent return true
end
local function seat(T,cf) local s=T.part(cf,3.4,.3,3,0xFFFFFF,nil,{class="Seat",alpha=1,soft=true}) s.CanCollide=false return s end

-- ===================================================================== flats
local HOME={
    {floor={0x9C7A56,M.WoodPlanks,0},wall={0xE8E2D7,M.Plaster},accent={0x9A4F3B,M.Brick},ceil=0xF4F1EC,trim={0x2A2C30,M.Metal},cove=0xFFE2B8,cloth=0x7C8893,rug=0x46525E,mark=0xF1B04A},
    {floor={0x7A5A42,M.WoodPlanks,.02},wall={0x9A7663,M.Brick},accent={0x8C8B88,M.Concrete},ceil=0x5A5C60,trim={0x1C1E22,M.Metal},cove=0xFFC98A,cloth=0x4B3A32,rug=0x5F5A54,mark=0xFF8A45},
    {floor={0x4E3B30,M.WoodPlanks,.06},wall={0x626A77,M.Plaster},accent={0x5A3E2C,M.Wood},ceil=0x34383F,trim={0x58CCF6,M.Neon},cove=0x9FDCFF,cloth=0x2A2F37,rug=0x56606C,mark=0x58CCF6},
    {floor={0xEAE5DC,M.Marble,.1},wall={0xF2EDE4,M.Plaster},accent={0x9B7350,M.Wood},ceil=0xFBF8F3,trim={0xBF9A5E,M.Metal},cove=0xFFE8C6,cloth=0xE6DCCB,rug=0xC9BBA2,mark=0xBF9A5E},
    {floor={0x232328,M.Marble,.14},wall={0x41444C,M.Marble},accent={0x1A5545,M.Marble},ceil=0x454142,trim={GOLD,M.Metal},cove=0xFFD79A,cloth=0x123F33,rug=0x3A1220,mark=GOLD},
    {floor={0xF5F1E9,M.Marble,.14},wall={0xF4EFE6,M.Marble},accent={0x17150F,M.Marble},ceil=0xFFFDF8,trim={GOLD,M.Metal},cove=0xFFE3B0,cloth=0xF0E7D6,rug=0xE7DCC6,mark=GOLD},
}
local CAR_SPOTS={} -- flat id → places for the owner's cars inside the flat, cars are drawn by his own device
CAR_SPOTS.hudson={{x=46,z=-4},{x=67,z=-4}}
CAR_SPOTS.empire={{x=45,z=-7},{x=67,z=-7},{x=56,z=10.2,d=17}}
CAR_SPOTS.parktower={{x=45,z=-7},{x=58,z=9.4,d=18},{x=66,z=-9.4,d=18}}
CAR_SPOTS.park432={{x=21,z=-4}}
CAR_SPOTS.chrysler={{x=21,z=-4}}
CAR_SPOTS.azur={{x=22,z=-8.5}} -- R106: the turning plate in the hall
Estate.TERRACE=30
-- The shell stands from the first second (players start inside); furniture follows when the kit has arrived.
-- R92: a home that comes whole from tools/rooms, light and all. Same answer as buildFlat: doors, lift, places to sit
local function buildSuite(f,tier)
    local Rooms=require(script.Parent:WaitForChild("Rooms")) local base,H=f.base,f.tall or 15 local W0,DD=f.wide-2,f.deep or 32
    local model=Instance.new("Model") model.Name="NYDApartment_"..f.id model.Parent=workspace local T=tools(model)
    local room=Rooms.raise(f.room,base,{parent=model}) room:SetAttribute("Suite",true)
    -- behind the painted walls stand real ones: they keep the sun and the sky out
    for _,q in ipairs(f.villa and {{0,H+.55,0,W0+2,.4,DD+2},{0,-.4,0,W0+2,.5,DD+2},{0,H/2,DD/2+.5,W0+1,H+1,.4},{-W0/2-.5,H/2,0,.4,H+1,DD+1},{W0/2+.5,H/2,0,.4,H+1,DD+1}}
        or f.deep and {{0,H+.85,0,W0+3,.7,DD+1},{0,-.95,0,W0+3,.7,DD+1},{0,H/2,DD/2+1,W0+3,H+2,.8},{-W0/2-1.4,H/2,0,.8,H+2,DD+1},{W0/2+1.4,H/2,0,.8,H+2,DD+1}}
        or {{0,H+.9,0,W0+3,1,43},{0,-.95,0,W0+3,.9,43},{0,H/2,21.4,W0+3,H+2,.8},{-W0/2-1.4,H/2,0,.8,H+2,43},{W0/2+1.4,H/2,0,.8,H+2,43}}) do local p=T.part(base*C(q[1],q[2],q[3]),q[4],q[5],q[6],0x2A2826,M.Concrete) p.CastShadow=true end
    local function at(key,dx) local cf=Rooms.mark(f.room,base,key) assert(cf,"no place "..key) return cf*C(dx or 0,0,0) end
    local function spot(key,dx) return T.part(at(key,dx),1,1,1,0,nil,{alpha=1,ghost=true,soft=true}) end
    local lift,door=spot("lift"),spot("out")
    local down=T.prompt(lift,f.isle and "Аэротакси к машинам" or "Спуститься в паркинг",f.isle and "Терминал на REDWATER" or "Ваши машины",{key=Enum.KeyCode.E,dist=9})
    local decks=require(script.Parent:WaitForChild("Copter")).decks
    local roof=decks[f.id] and T.prompt(spot("lift",.6),(f.isle or f.bay) and "Выйти к вертолёту" or "Подняться на крышу",(f.isle or f.bay) and "Площадка у дома" or "Вертолётная площадка",{key=Enum.KeyCode.R,dist=9,offset=Vector2.new(0,76)}) or nil
    local leave=T.prompt(door,"Выйти на улицу",f.title,{key=Enum.KeyCode.E,dist=8})
    for i=1,16 do for _,k in ipairs({"seat","stool"}) do local cf=Rooms.mark(f.room,base,k..i) if cf then seat(T,cf) end end end
    local function eye(key) local cf=Rooms.mark(f.room,base,key) return cf and C(cf.Position)*(base-base.Position) end
    local vault=f.isle and T.prompt(spot("vault"),"Забрать доход острова","Сейф",{key=Enum.KeyCode.E,dist=9}) or nil
    return {vault=vault,model=model,door=door,leave=leave,down=down,roof=roof,inside=eye("in"),byLift=eye("bylift"),furnish=function() end}
end
Estate.suite=buildSuite
-- the outside of a house with a garden: the model from tools/rooms/houses.py, its door, the board with the price
local function buildYard(f,tier,price)
    local Rooms=require(script.Parent:WaitForChild("Rooms")) local model=Instance.new("Model") model.Name="NYDPortal_"..f.id model.Parent=workspace local T=tools(model).outside()
    Rooms.raise(f.outer,f.base,{parent=model})
    for _,q in ipairs((f.isle or f.bay) and {} or {{0,6.4,0xB7B2A8},{34.8,16.4,0x9D9A92}}) do T.part(f.base*C(q[1],-.86,56),q[2],.5,24,q[3],M.Concrete,{soft=true}) end -- from the gate to the pavement
    local door=T.part(Rooms.mark(f.outer,f.base,"door"),4,6,.6,0,nil,{alpha=1,ghost=true,soft=true})
    local s=Rooms.mark(f.outer,f.base,"sign") T.part(s*C(0,2.4,0),.35,4.8,.35,0x2A2320,M.Wood) T.part(s*C(2.2,4.5,0),4.8,.3,.3,0x2A2320,M.Wood)
    for _,q in ipairs({-1,1}) do T.part(s*C(2.4+q*1.6,4.1,0),.08,.6,.08,0x1A1A1A,M.Metal,{ghost=true}) end
    local board=T.part(s*C(2.4,2.9,0),4.2,2.1,.22,0xF4EFE4,M.Wood) for _,n in ipairs({Enum.NormalId.Front,Enum.NormalId.Back}) do T.sign(board,n,f.title..(price>0 and "\n"..money(price) or ""),0x27433C,Enum.Font.GothamBold) end
    if not f.isle and not f.bay then return {door=door,gate=f.gate} end
    for i=1,16 do local cf=Rooms.mark(f.outer,f.base,"bench"..i) if cf then seat(T,cf) end end
    local fire=T.part(Rooms.mark(f.outer,f.base,"fire"),1,1,1,0,nil,{alpha=1,ghost=true,soft=true}) local flame=Instance.new("Fire") flame.Size=7 flame.Heat=9 flame.Parent=fire
    local show=f.isle and T.prompt(fire,"Салют над островом","Для всего города",{key=Enum.KeyCode.G,dist=13}) or nil
    carGate(T,f.gate,4)
    return {door=door,gate=f.gate,show=show}
end
-- R99: a house that comes as a baked model with a flat behind one of its windows: the door, the gate of the car park, the plate with the price
local function buildFront(f,tier,price)
    local Rooms=require(script.Parent:WaitForChild("Rooms")) local model=Instance.new("Model") model.Name="NYDPortal_"..f.id model.Parent=workspace local T=tools(model).outside()
    local at=f.mid*C(0,-f.y,0)*A(0,f.face or 0,0) Rooms.raise(f.outer,at,{parent=model})
    local door=T.part(Rooms.mark(f.outer,at,"door"),4,6,.6,0,nil,{alpha=1,ghost=true,soft=true})
    plate(T,f.door*C(4.9,5.4,-.5),f,price) carGate(T,f.gate,tier)
    return {door=door,gate=f.gate}
end
local function buildFlat(f,tier)
    local S=HOME[tier]
    local rich=tier>=4
    local model=Instance.new("Model") model.Name="NYDApartment_"..f.id
    local T=tools(model)
    local part,glow=T.part,T.glow
    local base=f.base
    local W0,Dp,H=64,40,15
    local function at(x,y,z) return base*C(x,y,z) end
    local x1=f.wing and 80 or 32
    local mid,wide=(x1-32)/2,x1+32
    -- floor, ceiling, walls
    part(at(mid,-.5,0),wide,1,Dp,S.floor[1],S.floor[2],{refl=S.floor[3]})
    part(at(mid,H+.5,0),wide,1,Dp,S.ceil,M.Plaster,{soft=true})
    part(at(mid,H/2,Dp/2+.5),wide,H,1,S.wall[1],S.wall[2])
    part(at(-32.5,H/2,0),1,H,Dp,S.accent[1],S.accent[2])
    part(at(x1+.5,H/2,0),1,H,Dp,S.wall[1],S.wall[2])
    -- lowered border of the ceiling with light washing out of it
    local function cove(xa,xb)
        local m,w=(xa+xb)/2,xb-xa
        for _,q in ipairs({-1,1}) do
            part(at(m,H-.55,q*(Dp/2-1.7)),w,1.1,3.4,S.ceil,M.Plaster,{ghost=true,soft=true}) glow(at(m,H-.25,q*(Dp/2-3.7)),w-7,.18,.5,S.cove)
        end
        for _,x in ipairs({xa+1.7,xb-1.7}) do part(at(x,H-.55,0),3.4,1.1,Dp-6.8,S.ceil,M.Plaster,{ghost=true,soft=true}) end
        glow(at(xa+3.7,H-.25,0),.5,.18,Dp-7,S.cove) glow(at(xb-3.7,H-.25,0),.5,.18,Dp-7,S.cove)
    end
    cove(-32,32) if f.wing then cove(32,80) end
    for _,q in ipairs({{mid,.35,Dp/2-.1,wide,.7,.2},{-31.9,.35,0,.2,.7,Dp},{x1-.1,.35,0,.2,.7,Dp}}) do part(at(q[1],q[2],q[3]),q[4],q[5],q[6],tier==3 and 0x15171B or S.trim[1],M.Metal,{ghost=true,soft=true}) end
    -- accent wall behind the television
    if tier==1 then for i=0,1 do part(at(-31.7,12.6,-11+i*16),.5,.3,9,0x2A2C30,M.Metal,{ghost=true}) end
    elseif tier<=4 then for z=-18.5,18.5,tier==2 and 6 or 1.5 do part(at(-31.8,H/2,z),.35,H-1.4,tier==2 and .4 or .7,tier==2 and 0x1C1E22 or S.accent[1],tier==2 and M.Metal or M.Wood,{ghost=true}) end
    else
        for z=-18,18,6 do part(at(-31.85,H/2,z),.25,H-1.2,.3,GOLD,M.Metal,{ghost=true,refl=.2}) end
        for _,y in ipairs({1.2,H-1.6}) do part(at(-31.85,y,0),.25,.3,37,GOLD,M.Metal,{ghost=true,refl=.2}) end
    end
    if tier==2 then for z=-14,14,7 do part(at(0,H-1,z),W0,1.1,.9,0x26282C,M.Metal,{ghost=true,soft=true}) end end
    -- back wall panels
    if tier>=3 then
        for x=-30,x1-2,tier>=5 and 8 or 4 do part(at(x,H/2,Dp/2-.12),tier>=5 and .3 or .16,H-1.6,.2,S.trim[1],tier==3 and M.Metal or S.trim[2],{ghost=true,soft=true}) end
    end
    -- glass towards the city; with a terrace it has an open doorway of twelve studs
    local gz=-Dp/2-.4
    local gate=tier>=3 and -3 or nil
    local function pane(xa,xb) if xb-xa>.5 then part(at((xa+xb)/2,H/2,gz),xb-xa,H-2.4,.25,0xBED6E6,M.Glass,{alpha=.8,soft=true}) end end
    if gate then pane(-32,gate-6) pane(gate+6,x1) part(at(gate,H-2,gz),12,1.8,.25,0xBED6E6,M.Glass,{alpha=.8,soft=true}) else pane(-32,x1) end
    for _,y in ipairs({.3,H-.6}) do
        if y<1 and gate then
            part(at((gate-6-32)/2,y,gz),gate-6+32,.6,1,0x24262B,M.Metal) part(at((gate+6+x1)/2,y,gz),x1-gate-6,.6,1,0x24262B,M.Metal)
        else part(at(mid,y,gz),wide,y<1 and .6 or 1.2,1,0x24262B,M.Metal) end
    end
    for x=-32,x1,8 do if not gate or math.abs(x-gate)>6.2 then part(at(x,H/2,gz),.4,H,.6,rich and S.trim[1] or 0x1E2024,M.Metal) end end
    if gate then for _,q in ipairs({-6,6}) do part(at(gate+q,H/2,gz),.6,H,.8,rich and S.trim[1] or 0x1E2024,M.Metal) end end
    -- curtains
    for _,x in ipairs(f.wing and {-31,31.4,79} or {-31,31}) do
        for i=0,4 do T.disc(at(x+(x<0 and 1 or -1)*i*.62,H/2-.4,gz+1.3+(i%2)*.3),H-1.4,.8,S.cloth,M.Fabric,{ghost=true}) end
    end
    -- door to the stairwell and the lift to the car park
    part(at(-4,5.3,19.95),7.6,10.6,.4,rich and S.trim[1] or 0x24262B,M.Metal)
    local door=part(at(-4,5,19.7),6.4,10,.3,tier>=5 and 0x17130E or 0x5A3E2A,M.Wood)
    part(at(-1.6,4.8,19.45),.2,1.5,.2,GOLD,M.Metal,{ghost=true})
    if rich then for _,x in ipairs({-5.6,-2.4}) do part(at(x,5,19.5),2.2,7.6,.1,S.trim[1],M.Metal,{ghost=true,alpha=.55}) end end
    local lx=4.6
    part(at(lx,5.4,19.95),7.4,10.8,.5,tier>=5 and 0x17150F or 0x6E747C,tier>=5 and M.Marble or M.Metal)
    local lift
    for _,q in ipairs({-1,1}) do local d=part(at(lx+q*1.45,4.6,19.62),2.8,9.2,.2,tier>=5 and 0xE0B455 or 0xC6CCD2,M.Metal,{refl=.2}) lift=lift or d end
    glow(at(lx,9.6,19.6),6,.16,.16,S.mark)
    local tag=part(at(lx,10.2,19.55),6.4,.9,.12,0x101317,M.Metal,{ghost=true}) T.sign(tag,Enum.NormalId.Front,"ЛИФТ  •  ПАРКИНГ",0xFFFFFF)
    local down=T.prompt(lift,"Спуститься в паркинг","Ваши машины",{key=Enum.KeyCode.E,dist=9})
    local leave=T.prompt(door,"Выйти на улицу",f.title,{key=Enum.KeyCode.E,dist=8})
    local top=part(at(lx,4.6,19.4),1,1,.2,0,nil,{ghost=true,alpha=1}) -- R72: the same lift goes up to the helideck
    local roof=T.prompt(top,"Подняться на крышу","Вертолётная площадка",{key=Enum.KeyCode.R,dist=9,offset=Vector2.new(0,76)})
    -- general light
    local spots=tier>=5 and {} or {{-18,-3},{0,2},{17,9},{22,-11},{-22,13}}
    for _,c in ipairs(spots) do local d=T.disc(at(c[1],H-.06,c[2]),.1,1.3,0xFFF0DA,M.Neon,{ghost=true,soft=true}) T.point(d,0xFFDDB4,28,({1,1.6,2.1,.95,2.4,.9})[tier]) end
    if tier>=5 then T.chandelier(at(-14,H-4.2,-2),tier==6 and 5 or 3.8,tier==6 and 3 or 2) T.chandelier(at(18,H-3.6,2),3,2) end
    model.Parent=workspace
    -- ---------- everything that is not needed to stand on
    local function furnish()
        local function rug(x,z,w,d) part(at(x,.05,z),w,.1,d,S.rug,M.Carpet,{ghost=true,soft=true}) if tier>=4 then for _,q in ipairs({-1,1}) do part(at(x,.07,z+q*(d/2-.5)),w-1,.09,.25,S.trim[1],M.Metal,{ghost=true,soft=true}) part(at(x+q*(w/2-.5),.07,z),.25,.09,d-1,S.trim[1],M.Metal,{ghost=true,soft=true}) end end end
        local toTV,toRoom=A(0,pi/2,0),A(0,-pi/2,0) -- facing the television wall, facing the room
        put(T,"tv",at(-30.4,1.4,-3)*toRoom,1,{top=6}) part(at(-30.6,.7,-3),2.6,1.4,14,tier>=5 and 0x17150F or 0x2A2320,tier>=5 and M.Marble or M.Wood)
        rug(-18,-3,17,19)
        if tier==1 or tier==4 then
            put(T,"sofaL",at(-12.5,0,-1.5)*toTV,1.12,{free=true})
            part(at(-9,1.2,-1.5),4,2.4,12,0xFFFFFF,nil,{alpha=1,soft=true}) part(at(-15,1.2,4.6),8,2.4,3.4,0xFFFFFF,nil,{alpha=1,soft=true})
            for _,z in ipairs({-5,-1.5}) do seat(T,at(-9.6,1.7,z)*toTV) end
            if not put(T,"tableW",at(-19.4,0,-4),1.3) then T.disc(at(-19.4,.9,-4),.3,4.6,0x2A2320,M.Wood) end
            if tier==4 then put(T,"lounge",at(-22,0,8)*A(0,-.5,0),1.15) put(T,"lounge",at(-17,0,9)*A(0,.3,0),1.15) end
        elseif tier==2 or tier==3 then
            put(T,"sofaD",at(-9.4,0,-1.5)*toTV,.86,{free=true})
            part(at(-7,1.4,-2),4,2.8,18,0xFFFFFF,nil,{alpha=1,soft=true})
            for _,z in ipairs({-5,-1,3}) do seat(T,at(-8.4,1.8,z)*toTV) end
            put(T,"coffee",at(-19,0,-3)*toTV,1.1)
        else
            put(T,"sofaC",at(-9.6,0,-3)*toTV,1.25) put(T,"sofaC",at(-18,0,7.4),1.2)
            put(T,"armR",at(-22.6,0,-11.4)*A(0,pi-.4,0),1.25) put(T,"armR",at(-15,0,-12.4)*A(0,pi+.3,0),1.25)
            for _,z in ipairs({-5,-1}) do seat(T,at(-10.2,2.4,z)*toTV) end
            T.disc(at(-18,1.1,-3),.3,5,tier==6 and 0xF7F3EC or 0x101013,M.Marble,{refl=.15}) T.disc(at(-18,.55,-3),1,1.6,GOLD,M.Metal,{refl=.2}) T.disc(at(-18,1.05,-3),.12,5.3,GOLD,M.Metal,{ghost=true,refl=.2})
            put(T,"sphere",at(-18,1.3,-3),.3,{free=true})
        end
        put(T,"board",at(-22,0,18.4),1.15) put(T,tier>=5 and "art1" or "art2",at(-22,6,19.7),tier>=5 and 1.5 or 1.1,{free=true})
        if tier>=3 then local lamp=glow(at(-22,11.4,19.3),6,.16,.3,0xFFE8C4) T.face(lamp,Enum.NormalId.Bottom,0xFFE0B0,9,1.4) end
        put(T,"tree1",at(-29,0,17),1.05) put(T,"tree2",at(-29,0,-17),1.15) put(T,"tree2",at(12.4,0,17.6),.95)
        -- dining by the window, kitchen or bar, bedroom
        local cars=CAR_SPOTS[f.id]
        if tier==6 then put(T,"piano",at(12.6,0,-11.4)*A(0,2.5,0),1.2) seat(T,at(9.4,1.4,-8.4)*A(0,2.5,0))
        elseif not (cars and not f.wing) then
            put(T,"dining",at(tier>=3 and 13 or 1.5,0,-11.4)*A(0,tier>=3 and pi/2 or 0,0),1) put(T,"pendant",at(tier>=3 and 13 or 1.5,11.6,-11.4)*A(0,tier>=3 and pi/2 or 0,0),1,{free=true})
        end
        if tier<=4 and not (cars and not f.wing) then
            if put(T,"kitchen",at(23.4,0,13.3),1.02,{free=true}) then
                part(at(23.4,1.7,18),14,3.4,2.8,0xFFFFFF,nil,{alpha=1,soft=true}) part(at(28.4,4.3,18),4,8.6,2.8,0xFFFFFF,nil,{alpha=1,soft=true}) part(at(19.6,1.5,8.6),6.6,3,2.4,0xFFFFFF,nil,{alpha=1,soft=true})
                for i=-1,1 do put(T,"stool",at(19.6+i*2.3,0,6)*A(0,pi,0),1,{free=true}) end
            end
            local s=glow(at(23.4,5.4,18.9),12,.12,.2,0xFFF1DC) T.face(s,Enum.NormalId.Bottom,0xFFE9C8,8,1.2)
        else
            -- a bar of black marble and gold
            part(at(22,2,14),17,4,3,0x121216,M.Marble,{refl=.12}) part(at(22,4.15,14),17.6,.35,3.6,tier==6 and 0xF7F3EC or 0x2A1A12,M.Marble,{refl=.15}) glow(at(22,.4,12.4),16.6,.18,.12,0xFFC870)
            for i=-3,3 do part(at(22+i*2.6,2.1,12.42),.18,3.4,.12,GOLD,M.Metal,{ghost=true,refl=.2}) end
            part(at(22,7,19.4),17,8.4,1,0x14110E,M.Wood)
            for r=0,2 do glow(at(22,3.7+r*2.6,18.75),16,.12,.12,0xFFC870) for i=0,13 do T.disc(at(14.3+i*1.18,4.6+r*2.6,18.7),1.5,.46,({0x7A2E22,0x2F6B45,0xC79A3C,0xDDE6EE,0x3A2A5A})[(i*3+r)%5+1],M.Glass,{ghost=true,soft=true}) end end
            for i=-2,2 do put(T,"stool",at(22+i*3,0,10.6)*A(0,pi,0),1.15,{free=true}) end
        end
        if not (cars and not f.wing) then
            local bx,bz=26,tier>=3 and -4 or -11
            if tier<3 then part(at(9.4,4,-12.4),.6,8,14,S.wall[1],S.wall[2]) else part(at(20.4,4.6,-6),.2,9.2,17,tier==3 and 0x8FB8CC or 0xE6D6B8,M.Glass,{alpha=.72,soft=true}) for z=-14,2,4 do part(at(20.4,4.6,z),.3,9.2,.25,S.trim[1],M.Metal,{ghost=true}) end end
            rug(bx-1,bz,10,13)
            put(T,"bed",at(bx,0,bz)*toTV,1.05) put(T,"night",at(29.6,0,bz-6),1) put(T,"night",at(29.6,0,bz+6),1)
            for _,q in ipairs({-6,6}) do local g=glow(at(29.6,2.7,bz+q),.3,.3,.3,0xFFD9A8) T.point(g,0xFFCF98,12,.9) end
            part(at(31.7,5.4,bz),.5,9.4,12,S.accent[1],tier<=2 and M.Fabric or S.accent[2]) glow(at(31.35,10.3,bz),.16,.16,12,S.cove)
            put(T,"art2",at(31.4,6.2,bz)*toTV,.9,{free=true})
        end
        if tier>=4 then -- art on plinths
            for _,q in ipairs({{-29.4,9.5,"sculpt",.62},{8.6,17.8,"sphere",.7}}) do
                part(at(q[1],1.6,q[2]),2.4,3.2,2.4,tier==4 and 0xFFFFFF or 0x111114,M.Marble) put(T,q[3],at(q[1],3.2,q[2]),q[4],{free=true})
                local g=glow(at(q[1],H-.2,q[2]),1,.1,1,0xFFF2DC) T.face(g,Enum.NormalId.Bottom,0xFFE9C8,15,1.6,40)
            end
        end
        if tier>=5 then for _,x in ipairs({-31,31}) do if x<0 or not f.wing then T.column(at(x+(x<0 and 1.5 or -1.5),0,-17.6),H,2,tier==6 and 0xFFFFFF or 0x121216,M.Marble,GOLD) end end end
        -- ===== the owner's cars in the flat
        if cars then
            local w=f.wing
            local cx=w and 56 or 21
            part(at(cx,.04,w and 0 or -3),w and 46.5 or 21,.08,w and 38 or 30,0x0D0D10,M.Marble,{ghost=true,soft=true,refl=.22})
            if w then
                -- a doorway of light between the rooms and a gallery wall
                for _,q in ipairs({-1,1}) do glow(at(33,H/2,q*13.4),.3,H-1.4,.3,S.mark) end glow(at(33,H-1.3,0),.3,.3,26.6,S.mark)
                for _,q in ipairs({-1,1}) do part(at(32.6,H/2,q*16.9),1.2,H,6.4,S.accent[1],S.accent[2]) end
                for i=0,5 do part(at(79.6,H/2,-15+i*6),.4,H-2,.3,S.trim[1],M.Metal,{ghost=true}) end
                local name=part(at(79.4,10.6,0)*toTV,26,2.6,.2,0x0D0D10,M.Marble,{ghost=true}) T.sign(name,Enum.NormalId.Front,"PRIVATE COLLECTION",S.mark,Enum.Font.Bodoni,2.2)
                put(T,"lounge",at(74,0,15)*A(0,.6,0),1.15) put(T,"lounge",at(69,0,16.4)*A(0,.1,0),1.15) T.disc(at(71.6,.9,13.4),.25,2.4,0x17171A,M.Marble)
                put(T,"tree1",at(77,0,-17),1.15)
            end
            for _,s in ipairs(cars) do
                T.disc(at(s.x,.3,s.z),.6,s.d or 19.5,tier==6 and 0xF7F3EC or 0x18181C,M.Marble,{refl=.18}) T.disc(at(s.x,.1,s.z),.22,(s.d or 19.5)+.9,S.mark,M.Neon,{ghost=true,soft=true})
                T.disc(at(s.x,.62,s.z),.06,(s.d or 19.5)-1,tier>=5 and GOLD or 0x9AA2AA,M.Metal,{ghost=true,soft=true,alpha=.75})
                for i=0,5 do local a=i*pi/3 glow(at(s.x+math.sin(a)*7,H-.25,s.z+math.cos(a)*7)*A(0,a,0),7.2,.18,.26,0xFFF4E2) end
                local g=part(at(s.x,H-.3,s.z),.4,.2,.4,0xFFFFFF,M.Neon,{ghost=true,soft=true}) T.point(g,0xFFF1DC,26,1.5)
            end
        elseif f.wing then
            -- the indoor pool of the Skyline penthouse
            part(at(56,.03,0),47,.06,39.6,0xDCDAD6,M.Marble,{ghost=true,soft=true})
            local bx,by,bz=base.Position.X,base.Position.Y,base.Position.Z
            local x0_,z0_=Water.up4(bx+45),Water.up4(bz-13) local x1_,z1_=x0_+24,z0_+12
            local top_=by+5.5
            -- a podium of dark stone with broad steps; the water stands 5 studs deep above the floor of the flat, nothing hangs below it
            Water.pool(T,{x0=x0_,x1=x1_,z0=z0_,z1=z1_,deck=top_,s=by+4.9,deep=1,head=top_-.3,low=by-.9,shell=0x23262C,steps="x0",rim=0x15181D,rimMat=M.Slate,tile=0x7FD0E6})
            Water.around(part,x0_-4.3,x1_+4.3,z0_-4.3,z1_+4.3,x0_,x1_,z0_,z1_,top_,.4,0x2B2E34,M.Slate)
            for i=1,4 do part(C(x0_-4.3-(i-.5)*1.5,by+(5-i)*.55,(z0_+z1_)/2),1.5,(5-i)*1.1,10,0x2B2E34,M.Slate) T.glow(C(x0_-4.3-i*1.5-.04,by+(5-i)*1.1-.14,(z0_+z1_)/2),.08,.1,9.6,S.mark) end
            for _,q in ipairs({-1,1}) do part(at(37.6,.9,-4+q*11),5.4,.6,2.4,0xF5F5F0,M.Fabric) part(at(35.2,1.7,-4+q*11)*A(0,0,.6),2,.5,2.4,0xF5F5F0,M.Fabric) end
            part(at(64,2,14),18,4,3,0x17181C,M.Marble,{refl=.1}) part(at(64,4.15,14),18.6,.3,3.6,0x2B2E34,M.Marble) glow(at(64,.4,12.4),17,.16,.12,S.mark)
            part(at(64,7,19.3),17,7.4,1,0x1A1614,M.Wood) for r=0,1 do glow(at(64,4.4+r*2.9,18.7),16,.12,.12,S.mark) for i=0,12 do T.disc(at(56.6+i*1.2,5.3+r*2.9,18.6),1.5,.46,({0x7A2E22,0x2F6B45,0xC79A3C,0xDDE6EE})[(i*3+r)%4+1],M.Glass,{ghost=true,soft=true}) end end
            for i=-2,2 do put(T,"stool",at(64+i*3,0,10.8)*A(0,pi,0),1.1,{free=true}) end
            for _,x in ipairs({44,60,74}) do local g=T.disc(at(x,H-.06,2),.1,1.4,0xD8F0FF,M.Neon,{ghost=true,soft=true}) T.point(g,0xCFEAFF,28,1) end
        end
        -- ===== the terrace
        if gate then
            local TD=Estate.TERRACE
            local z0=-21.6
            local zc=z0-TD/2
            local deck=tier==3 and {0x6A4C38,M.WoodPlanks} or tier==4 and {0xD9CDB8,M.Limestone} or tier==5 and {0x232327,M.Slate} or {0xEDE7DC,M.Marble}
            -- the pool lies on the grid of the water (4 studs), the flats do not: the opening goes where the grid wants it
            local bx,by,bz=base.Position.X,base.Position.Y,base.Position.Z
            local wx0=Water.up4(bx+(f.wing and 20 or 4)) local wx1=wx0+(f.wing and 44 or 20)
            local wz0=Water.up4(bz+z0-TD+4.5) local wz1=wz0+12
            local X0,X1,Z0,Z1=bx+mid-wide/2,bx+mid+wide/2,bz+z0-TD,bz+z0
            Water.around(part,X0,X1,Z0,Z1,wx0,wx1,wz0,wz1,by,1.2,deck[1],deck[2])
            part(at(gate,-.6,-20.8),12,1.18,1.7,0x24262B,M.Metal) -- the sill: between the floor of the flat and the deck there was a gap
            part(C((X0+X1)/2,by-1.9,(wz1+4.2+Z1-1)/2),wide-4,1.6,Z1-1-wz1-4.2,0x4A4D52,M.Concrete) part(C((X0+2+wx0-4.2)/2,by-1.9,(Z0+5+wz1+4.2)/2),wx0-4.2-X0-2,1.6,wz1+4.2-Z0-5,0x4A4D52,M.Concrete)
            Water.pool(T,{x0=wx0,x1=wx1,z0=wz0,z1=wz1,deck=by,s=Water.level(by),deep=1,steps="z1",rim=tier==3 and 0x2B2F36 or tier==5 and 0x15151A or 0xF6F2EA,rimMat=tier==3 and M.Slate or M.Marble,
                tile=({0x8FDDE4,0x8FDDE4,0x7FD0E6,0x9FE3DF,0x86D3DC,0xA9E9EA})[tier]})
            for x=-28,x1-4,14 do part(at(x,-7.6,z0-5)*A(.62,0,0),1.2,1.2,14,0x3A3D42,M.Metal,{ghost=true}) end -- brackets that carry it
            -- glass rail; above it an unseen wall, so that nobody falls off his own terrace
            local function rail(cf,w)
                part(cf*C(0,1.9,0),w,3.4,.22,0xBFE0EE,M.Glass,{alpha=.72,soft=true}) part(cf*C(0,3.75,0),w,.25,.4,S.trim[1]==0x58CCF6 and 0xB8C0C8 or S.trim[1],M.Metal,{ghost=true}) glow(cf*C(0,.15,.25),w,.14,.14,S.mark)
                part(cf*C(0,11,0),w,15,.4,0xFFFFFF,nil,{alpha=1,soft=true})
            end
            rail(at(mid,0,z0-TD+.3),wide) rail(at(-31.8,0,zc)*A(0,pi/2,0),TD) rail(at(x1-.2,0,zc)*A(0,-pi/2,0),TD)
            -- sun beds along the pool, a fire bowl with a round of sofas, palms in pots, lights on strings
            local pz=wz1-bz
            for i=0,f.wing and 3 or 1 do local q=at(wx0-bx+11+i*9.6,0,pz+3.6)*A(0,pi/2,0) part(q*C(0,.9,0),2.6,.6,6,0xF7F4EC,M.Fabric) part(q*C(0,1.9,2.4)*A(-.7,0,0),2.6,.5,2.6,0xF7F4EC,M.Fabric) part(q*C(0,.35,.4),2.8,.5,7,0x5B4030,M.Wood) end
            local fx,fz=-20,z0-TD+13
            T.disc(at(fx,.7,fz),1.4,5.6,0x2A2C30,M.Slate) T.disc(at(fx,1.42,fz),.12,4.2,0xFF8A2A,M.Neon,{ghost=true,soft=true})
            local fire=part(at(fx,1.7,fz),2.4,.4,2.4,0xFFFFFF,nil,{alpha=1,ghost=true,soft=true})
            local e=Instance.new("ParticleEmitter") e.Texture="rbxasset://textures/particles/fire_main.dds" e.LightEmission=1 e.Rate=26 e.Lifetime=NumberRange.new(.5,.9) e.Speed=NumberRange.new(2,4) e.Size=NumberSequence.new({NumberSequenceKeypoint.new(0,1.6),NumberSequenceKeypoint.new(1,.2)})
            e.Color=ColorSequence.new(hex(0xFFC36A),hex(0xFF5A1E)) e.Transparency=NumberSequence.new(.35,1) e.Parent=fire T.point(fire,0xFF9A4A,24,1.8)
            for i=0,3 do local a=i*pi/2+pi/4 local q=at(fx,0,fz)*A(0,a,0)*C(0,0,7.4) T.sofa(q,7,tier>=5 and 0xEFE7D8 or 0x59626C,M.Fabric) seat(T,q*C(0,1.75,-.2)) end
            for _,q in ipairs({{-29.5,z0-3},{-29.5,z0-TD+3},{x1-2.5,z0-3},{gate-8,z0-2.4},{gate+8,z0-2.4}}) do if not put(T,"tree2",at(q[1],0,q[2]),1.35) then T.bush(at(q[1],0,q[2]),1.2) end end
            for i=0,math.floor(wide/7) do
                local x=-30+i*7
                if x<x1-2 then T.ball(at(x,10.4-math.abs((i%4)-2)*.5,z0-TD/2),.45,0xFFE2B0,M.Neon,{ghost=true,soft=true}) if i%3==1 then local g=T.ball(at(x,10,z0-TD/2),.1,0xFFE2B0,M.Neon,{ghost=true,soft=true}) T.point(g,0xFFD9A0,20,.8) end end
            end
            for _,x in ipairs({-30.5,f.wing and 14 or 1,x1-1.5}) do part(at(x,5.4,z0-TD/2),.3,10.8,.3,0x33363B,M.Metal,{ghost=true}) end part(at(mid,10.9,z0-TD/2),wide-2,.06,.06,0x1A1A1C,M.Metal,{ghost=true,soft=true})
            local sign=part(at(gate,12.7,gz-.3),11,1.1,.12,0x101317,M.Metal,{ghost=true}) T.sign(sign,Enum.NormalId.Back,"ТЕРРАСА",0xFFFFFF)
        end
    end
    return {model=model,door=door,leave=leave,down=down,roof=roof,inside=at(-1,3.5,12),byLift=at(lx,3.5,14),furnish=furnish}
end
Estate.CAR_SPOTS=CAR_SPOTS

-- ===================================================================== dealerships
local HALLS={
    {floor={0x8D9094,M.Concrete,.04},wall={0x8F4E3A,M.Brick},ceil=0x2C2F33,frame={0x2B2E33,M.Metal},mark=0xFFC02E,light=0xFFF4E2,ground={0x6F7276,M.Concrete},text=0xFFC02E,font=Enum.Font.GothamBlack},
    {floor={0x17191D,M.SmoothPlastic,.2},wall={0x1B1D22,M.Slate},ceil=0x101114,frame={0x0E0F12,M.Metal},mark=0xFF3A2E,light=0xEAF2FF,ground={0x3A3D42,M.Slate},text=0xFFFFFF,font=Enum.Font.Michroma},
    {floor={0xF3EEE5,M.Marble,.14},wall={0xEDE5D6,M.Marble},ceil=0xFBF7EF,frame={GOLD,M.Metal},mark=0xFFCB66,light=0xFFF0D6,ground={0xD8CFBF,M.Limestone},text=0xFFD98A,font=Enum.Font.Bodoni},
    [5]={floor={0xE6EAEE,M.SmoothPlastic,.2},wall={0x141920,M.Slate},ceil=0x0C1015,frame={0xAEB8C2,M.Metal},mark=0x38C8FF,light=0xEAF4FF,ground={0x5A626B,M.Slate},text=0xDFF4FF,font=Enum.Font.Michroma}, -- R161: MERIDIAN
}
local function buildHall(R,Motors,d,auction)
    local S=HALLS[d.tier]
    local model=Instance.new("Model") model.Name="NYDHall_"..d.id model:SetAttribute("Dealer",d.id)
    local T=tools(model)
    local part,glow=T.part,T.glow
    local W1,D1,H=Estate.HALL.W,Estate.HALL.D,Estate.HALL.H
    local base=Estate.frame(R,d)
    local function at(x,y,z) return base*C(x,y,z) end
    local lux,black=d.tier==3,d.tier==2 or d.tier==5
    -- building: floor a hand above the pavement, solid back and sides, a front of glass with a wide doorway
    part(at(0,.3,0),W1,.5,D1,S.floor[1],S.floor[2],{refl=S.floor[3]})
    part(at(0,H+1,-4),W1+6,2,D1+14,S.ceil,black and M.Metal or M.SmoothPlastic)
    part(at(0,H/2,D1/2+.5),W1,H,1,S.wall[1],S.wall[2])
    for _,q in ipairs({-1,1}) do
        part(at(q*(W1/2+.5),H/2,D1/4),1,H,D1/2,S.wall[1],S.wall[2])
        part(at(q*(W1/2+.4),H/2,-D1/4),.35,H-.6,D1/2,0xB9D4E4,M.Glass,{alpha=.7,refl=.08})
        for i=0,4 do part(at(q*(W1/2+.4),H/2,-i*11.5),.7,H,.7,S.frame[1],S.frame[2]) end
        local w=W1/2-8
        part(at(q*(8+w/2),H/2,-D1/2),w,H-.6,.35,0xB9D4E4,M.Glass,{alpha=.72,refl=.08})
        for i=0,5 do part(at(q*(8+i*w/5),H/2,-D1/2),.8,H,.9,S.frame[1],S.frame[2],lux and {refl=.15} or nil) end
        part(at(q*(8+w/2),.6,-D1/2),w,.8,.9,S.frame[1],S.frame[2])
    end
    part(at(0,H-2,-D1/2),16,4,.35,0xB9D4E4,M.Glass,{alpha=.6}) part(at(0,H-4,-D1/2),16,.5,.9,S.frame[1],S.frame[2])
    local stop=part(at(0,6,-D1/2),15,11,.6,0xFFFFFF,nil,{alpha=1,ghost=true,soft=true}) stop:SetAttribute("CarOnly",true) -- a car does not fit through the door
    -- roof edge, name of the house, a totem at the kerb
    local inner=glow local Out=T.outside() local glow=Out.glow -- lamps of the street side: after dark only
    glow(at(0,H+.1,-D1/2-10.4),W1+4,.25,.25,S.mark) glow(at(0,H+2.1,-D1/2-10.6),W1+4,.25,.25,S.mark)
    local board=part(at(0,H+6,-D1/2-6),86,8,1,black and 0x0B0C0E or lux and 0x17130E or 0x23262B,M.Metal) T.sign(board,Enum.NormalId.Front,d.name,S.text,S.font,1.6) Out.face(board,Enum.NormalId.Front,S.mark,20,1)
    for _,x in ipairs({-30,30}) do part(at(x,H+3,-D1/2-5),1,4,1,0x2B2E33,M.Metal) end
    for _,q in ipairs({-1,1}) do for i=0,2 do local x=q*(22+i*22) if lux then T.column(at(x,.5,-D1/2-9),H-.6,2.6,0xF6F1E7,M.Marble,GOLD) else part(at(x,H/2,-D1/2-9),1.6,H,1.6,S.frame[1],S.frame[2]) if black then glow(at(x,H/2,-D1/2-9.9),.25,H-2,.12,S.mark) end end end end
    local totem=at(-74,0,-98)
    part(totem*C(0,13,0),9,26,2.4,black and 0x0E0F12 or lux and 0x17130E or 0x23262B,lux and M.Marble or M.Metal)
    for _,face in ipairs({Enum.NormalId.Front,Enum.NormalId.Back,Enum.NormalId.Left,Enum.NormalId.Right}) do if face==Enum.NormalId.Front or face==Enum.NormalId.Back then T.sign(part(totem*C(0,19,face==Enum.NormalId.Front and -1.3 or 1.3),8,7,.1,0x101216,M.Metal,{ghost=true}),face,string.gsub(d.name," ","\n"),S.text,S.font,2.4) end end
    glow(totem*C(-4.6,13,0),.25,25,2.6,S.mark) glow(totem*C(4.6,13,0),.25,25,2.6,S.mark)
    local sub=part(totem*C(0,8.5,-1.3),8,4,.1,0x101216,M.Metal,{ghost=true}) T.sign(sub,Enum.NormalId.Front,"АВТО\nСАЛОН",0xFFFFFF,Enum.Font.GothamBold)
    -- forecourt: carpet to the door, planters, two cars outside, visitor places
    part(at(0,.12,-78),12,.12,60,lux and 0x6B1020 or black and 0x1A1C20 or 0x4C5055,M.Carpet,{ghost=true,soft=true}) for _,q in ipairs({-1,1}) do if lux then part(at(q*6.2,.14,-78),.3,.14,60,S.mark,M.Metal,{ghost=true,soft=true}) else glow(at(q*6.2,.14,-78),.3,.14,60,S.mark) end end
    for i=0,3 do for _,q in ipairs({-1,1}) do if not put(T,"tree2",at(q*11,.1,-56-i*14),1.25) then T.bush(at(q*11,0,-56-i*14),1.1) end end end
    local stock=Estate.stock(Motors,d.class)
    local auctionCar
    if auction and d.id=="apex" then for i,m in ipairs(Motors) do if m.auctionOnly then auctionCar=i break end end end
    local paid=({apex={"bolide"},house={"fortress","ramp"},auto={"titan"}})[d.id] or {} -- R91: cars of the special collection outside, module Perks
    for i,x in ipairs({-42,42}) do
        local special=auctionCar and i==2
        local mark=special and 0xD6B05E or S.mark
        T.disc(at(x,.6,-80),1.2,22,lux and 0xF3EEE5 or 0x1B1D21,M.Marble,{refl=.1}) T.night(T.disc(at(x,.3,-80),.4,23,mark,nil,{ghost=true,soft=true}),mark)
        local m=special and auctionCar or stock[#stock-(i-1)] local perk=nil
        if paid[i] then for k,s in ipairs(Motors) do if s.robux==paid[i] then m,perk=k,s break end end end
        if m then
            local p=part(at(x,1.2,-80)*A(0,x<0 and -.75 or .75,0),.4,.1,.4,0,nil,{alpha=1,ghost=true,soft=true}) p:SetAttribute("Car",m) p:SetAttribute("Out",true)
            if perk then
                local foot=at(x,0,-66)
                part(foot*C(0,1.35,0),.55,2.7,.55,S.frame[1],M.Metal)
                local board=part(foot*C(0,3.3,0)*A(-.15,0,0),7.8,3.2,.35,0x10141A,M.Metal,{name="NYDPerkBoard"}) board:SetAttribute("Perk",perk.robux)
                glow(foot*C(0,1.8,-.25),7.8,.14,.12,0xFFC94A)
                T.sign(board,Enum.NormalId.Front,"ОСОБАЯ КОЛЛЕКЦИЯ\n"..perk.series,0xFFD479,Enum.Font.GothamBold)
                T.prompt(board,"Посмотреть",perk.series,{hold=.2})
            end
            if special then
                local foot=at(x,0,-66)
                part(foot*C(0,1.35,0),.55,2.7,.55,S.frame[1],M.Metal)
                local board=part(foot*C(0,3.3,0)*A(-.15,0,0),7.8,3.2,.35,0x10141A,M.Metal,{name="NYDAuctionBoard"})
                glow(foot*C(0,1.8,-.25),7.8,.14,.12,mark)
                T.sign(board,Enum.NormalId.Front,"КОЛЛЕКЦИОННЫЙ\nАУКЦИОН\nОДИН ЛОТ СЕРВЕРА",mark,Enum.Font.GothamBold)
                auction.attach(board,T.prompt(board,"Посмотреть аукцион","VELARO SPIDER NOTTE",{hold=.25}))
            end
        end
    end
    for _,q in ipairs({-1,1}) do for i=0,1 do local l=at(q*(64+i*0),0,-60-i*36) part(l*C(0,8,0),.6,16,.6,S.frame[1],S.frame[2]) local g=glow(l*C(0,16,0),3,.5,1.4,S.light) Out.point(g,S.light,34,1.2) end end
    glow=inner
    -- ceiling: light rings over every stand and long lines between them
    for i=-2,2 do glow(at(i*26,H-.4,0),.5,.2,D1-10,S.light) end
    if lux then for _,q in ipairs({{-36,0},{0,-2},{36,0}}) do T.chandelier(at(q[1],H-4.4,q[2]),4.6,3) end
    elseif black then for i=0,5 do for j=0,2 do local c=at(-60+i*24,H-.8,-30+j*28) for k=0,5 do local a=k*pi/3 glow(c*C(math.sin(a)*5,0,math.cos(a)*5)*A(0,a,0),5.6,.16,.24,k%3==0 and S.mark or S.light) end end end
    else for i=-3,3 do part(at(i*20,H-1.2,0),1,1.6,D1,0x1F2125,M.Metal,{ghost=true}) end end
    for _,q in ipairs({{-46,-24},{0,-20},{46,-24}}) do local g=part(at(q[1],H-1,q[2]),.4,.2,.4,0xFFFFFF,M.Neon,{ghost=true,soft=true}) T.point(g,S.light,46,1.35) end
    -- back wall with the promise of the house, reception, a place to sit
    local wall=part(at(0,12.6,D1/2-.3),64,5,.3,black and 0x0B0C0E or lux and 0x17130E or 0x23262B,M.Metal,{ghost=true}) T.sign(wall,Enum.NormalId.Front,d.tag,S.text,S.font,2)
    if lux or black then for x=-66,66,12 do part(at(x,H/2,D1/2-.15),.35,H-1,.3,S.frame[1],S.frame[2],{ghost=true}) if black then glow(at(x+1,H/2,D1/2-.2),.16,H-2,.12,S.mark) end end end
    -- R78: the row. Every car on its own place, all turned the same way; who wants one talks to a seller (module Showroom)
    local n=math.min(#stock,Show.MOST)
    for k=1,n do
        local s=Motors[stock[k]]
        local c=at(0,.55,0)*Show.place(k,n)
        part(c*C(0,.05,0),9.6,.1,20,lux and 0xFFFFFF or black and 0x0D0E11 or 0x3A3E44,lux and M.Marble or M.SmoothPlastic,{refl=.14,ghost=true,soft=true})
        for _,q in ipairs({-1,1}) do glow(c*C(q*4.85,.08,0),.12,.08,20,lux and GOLD or S.light) end glow(c*C(0,.08,-10),9.8,.08,.16,S.mark)
        -- a long lamp over each car
        part(c*C(0,H-2.1,0),6.4,.5,17,0x17191D,M.Metal,{ghost=true,soft=true}) for _,q in ipairs({-1,1}) do local g=glow(c*C(q*2.1,H-2.4,0),.5,.14,16,S.light) if q==1 then T.point(g,S.light,24,.95) end end
        local p=part(c*C(0,.1,0),.4,.1,.4,0,nil,{alpha=1,ghost=true,soft=true}) p:SetAttribute("Car",stock[k])
        part(c*C(0,2.4,0),7.2,4.6,17.4,0,nil,{alpha=1,soft=true}).CanQuery=false -- nobody walks through it
        local front=base*C((k-(n+1)/2)*Show.step(n)+5.7,.55,Show.DEPTH-9)
        part(front*C(0,1,0),.3,2,.3,S.frame[1],S.frame[2],{ghost=true})
        local b=part(front*C(0,2.3,0)*A(-.42,0,0),4.2,2,.16,0x0F1115,M.Metal,{ghost=true})
        T.sign(b,Enum.NormalId.Front,(s.title or s.name).."\n"..(s.series or s.name).."\n"..money(s.price),0xFFFFFF,Enum.Font.GothamBold)
    end
    -- the floor in front of it: a way from the door, two desks of the sellers, two corners to sit in
    part(at(0,.57,-22),11,.05,47,lux and 0x6B1020 or black and 0x2A2D33 or 0x565B61,M.Carpet,{ghost=true,soft=true}) part(at(0,.57,Show.LANE),W1-4,.05,4.6,lux and 0x6B1020 or black and 0x2A2D33 or 0x565B61,M.Carpet,{ghost=true,soft=true})
    for _,q in ipairs({-1,1}) do
        local desk=at(q*36,.55,-16)
        part(desk*C(0,1.5,0),12,3,3.2,black and 0x14161A or lux and 0xF3EEE5 or 0x4A3A2E,lux and M.Marble or M.Wood) part(desk*C(0,3.1,0),12.8,.25,4,S.frame[1],S.frame[2],{refl=.1}) glow(desk*C(0,.35,-1.66),11.6,.12,.08,S.mark)
        part(desk*C(3.2,3.9,.2),2.6,1.5,.12,0x101216,M.Metal,{ghost=true}) part(desk*C(3.2,3.3,.2),.3,.5,.3,0x101216,M.Metal,{ghost=true}) part(desk*C(-3.4,3.28,-.4),1.2,.1,1.6,0xF4F5F6,nil,{ghost=true,soft=true})
        T.sign(part(desk*C(0,1.7,-1.64),7,1.3,.06,black and 0x14161A or lux and 0xF3EEE5 or 0x4A3A2E,nil,{ghost=true,soft=true}),Enum.NormalId.Front,"ПРОДАЖА",S.mark,S.font)
        part(at(q*58,.58,-31),20,.06,17,lux and 0xC9B48A or black and 0x24272C or 0x7A6E60,M.Fabric,{ghost=true,soft=true})
        if not put(T,lux and "sofaC" or "sofaD",at(q*59,.55,-26),lux and 1.1 or .6) then T.sofa(at(q*59,.55,-26),9,0x3A3F46,M.Leather) end put(T,"coffee",at(q*59,.55,-34),1)
        put(T,"tree1",at(q*67,.55,-41),1.1) put(T,"tree2",at(q*66,.55,41),1.2) put(T,"tree2",at(q*22,.55,42),1.2)
        glow(at(q*(W1/2-.2),3.2,D1/4),.12,.16,D1/2-2,S.mark) glow(at(q*(W1/2-.2),H-3.4,D1/4),.12,.16,D1/2-2,S.light)
        for i=0,4 do
            local w=at(q*(W1/2-.35),10,6+i*8.4)
            if q<0 then -- wheels on the wall
                part(w,.6,5,5,0x141518,M.SmoothPlastic,{shape=Enum.PartType.Cylinder,ghost=true}) part(w*C(.32,0,0),.2,3.7,3.7,({0xC9CDD2,0x2A2C30,0xB98A3E,0x8D9298,0xE4E7EA})[i+1],M.Metal,{shape=Enum.PartType.Cylinder,ghost=true,refl=.12}) part(w*C(.46,0,0),.12,.9,.9,0x101114,M.Metal,{shape=Enum.PartType.Cylinder,ghost=true})
                for j=0,4 do part(w*A(j*2*pi/5,0,0)*C(.45,1.05,0),.1,1.5,.42,0x1B1D21,M.Metal,{ghost=true,soft=true}) end
            else for j=0,1 do part(w*C(0,j*4.4-2.2,0),.3,4,7.2,({{0xB3202A,0xE6B422},{0x15489A,0x1E7A4D},{0xE9EBEE,0x16181B},{0xD9631E,0x5A2E8C},{0x8FA6B8,0x6B1424}})[i+1][j+1],M.SmoothPlastic,{refl=.22,ghost=true}) end end
        end
    end
    glow(at(0,3.2,D1/2-.2),W1-2,.16,.12,S.mark) glow(at(0,H-3.4,D1/2-.2),W1-2,.16,.12,S.light)
    model:SetAttribute("Parts",#model:GetDescendants())
    model.Parent=workspace
    return {model=model}
end

-- ===================================================================== server
-- R64: visits use existing shared apartment rooms, never private instances or another player's wallet.
-- The recipient must consent, then physically enter the public home portal. All tickets are ephemeral.
Estate.GUEST_INVITE=35 Estate.GUEST_PERMIT=300 Estate.GUEST_COOLDOWN=10 Estate.GUEST_MAX=2
function Estate.guestController(c)
    local G={}
    local pending,active,last={},{},{}
    local function send(p,op,data) if p and p.Parent then c.send(p,op,data) end end
    local function notice(p,text) send(p,"guestNotice",text) end
    local function count(host)
        local n,a=0,0
        for _,r in pairs(pending) do if r.host==host then n+=1 end end
        for _,r in pairs(active) do if r.host==host then a+=1 end end
        return n,a
    end
    local function hostState(host)
        local n,a=count(host) send(host,"guestHostState",{pending=n,active=a})
    end
    local function hostOK(r)
        return r.host.Parent and r.host.Character==r.hostChar and c.hostHome(r.host)==r.home
    end
    local function guestOK(r,travel)
        return r.guest.Parent and r.guest.Character==r.guestChar and c.recipientOK(r.guest,travel)
    end
    local function cancel(r,reason,move)
        local wasActive=active[r.guest]==r
        if pending[r.guest]==r then pending[r.guest]=nil end
        if wasActive then
            active[r.guest]=nil
            -- Exit while the actual visit marker still identifies the occupied home; a displaced living visitor
            -- must not be stranded high above the street, and a dead/replaced/already-transitioned avatar never moves.
            if move and r.guest.Character==r.guestChar then c.exit(r.guest,r.home) end
            c.clear(r.guest)
        end
        send(r.guest,"guestEnded",{token=r.token,reason=reason}) hostState(r.host)
    end
    local function outgoing(host)
        local t={} for _,r in pairs(pending) do if r.host==host then t[#t+1]=r end end
        for _,r in pairs(active) do if r.host==host then t[#t+1]=r end end return t
    end
    function G.isGuest(p) return active[p]~=nil end
    function G.invite(host,uid)
        local home=c.hostHome(host)
        if not home or active[host] then notice(host,"ПРИГЛАШАЙТЕ ИЗ СВОЕЙ КВАРТИРЫ") return false end
        local now=c.clock()
        if now<(last[host] or -1) then notice(host,"ПОДОЖДИТЕ ПЕРЕД СЛЕДУЮЩИМ ПРИГЛАШЕНИЕМ") return false end
        if type(uid)~="number" or uid~=uid or uid%1~=0 or uid<=0 or uid==host.UserId then return false end
        local guest for _,p in ipairs(c.players()) do if p.UserId==uid and p~=host and p.Parent then guest=p break end end
        if not guest or not c.recipientOK(guest,false) or pending[guest] or active[guest] then notice(host,"ИГРОК СЕЙЧАС НЕДОСТУПЕН ДЛЯ ВИЗИТА") return false end
        local n,a=count(host) if n+a>=Estate.GUEST_MAX then notice(host,"МАКСИМУМ ДВА ПРИГЛАШЕНИЯ ИЛИ ГОСТЯ") return false end
        last[host]=now+Estate.GUEST_COOLDOWN
        local r={host=host,guest=guest,home=home,token=c.token(),expires=now+Estate.GUEST_INVITE,hostChar=host.Character,guestChar=guest.Character,phase="invite"}
        pending[guest]=r
        local name=host.DisplayName or host.Name or "Игрок" local ok,cut=pcall(utf8.offset,name,25) if ok and cut then name=name:sub(1,cut-1) end
        send(guest,"guestInvitation",{token=r.token,home=home,title=c.title(home),name=name,expires=r.expires})
        notice(host,"ПРИГЛАШЕНИЕ ОТПРАВЛЕНО") hostState(host) return true
    end
    function G.accept(guest,token)
        local r=pending[guest] if not r or r.phase~="invite" or r.token~=token then return false end
        if c.clock()>=r.expires or not hostOK(r) or not guestOK(r,false) then cancel(r,"ПРИГЛАШЕНИЕ НЕДОСТУПНО",false) return false end
        r.phase="permit" r.expires=c.clock()+Estate.GUEST_PERMIT
        send(guest,"guestPermit",{token=r.token,home=r.home,title=c.title(r.home),expires=r.expires})
        notice(r.host,"ГОСТЬ ПРИНЯЛ ПРИГЛАШЕНИЕ  •  ВХОД ЧЕРЕЗ ДВЕРЬ") hostState(r.host) return true
    end
    function G.decline(guest,token)
        local r=pending[guest] if not r or r.token~=token then return false end
        cancel(r,"ПРИГЛАШЕНИЕ ОТМЕНЕНО",false) notice(r.host,"ПРИГЛАШЕНИЕ ОТМЕНЕНО") return true
    end
    -- Called by the actual public door prompt; a consent ticket is never a remote teleport.
    function G.enter(guest,home)
        local r=pending[guest]
        if not r or r.phase~="permit" or r.home~=home then return false,false end
        if c.clock()>=r.expires or not hostOK(r) or not guestOK(r,false) or not c.doorOK(guest,home) then
            cancel(r,"ВИЗИТ НЕДОСТУПЕН",false) return true,false
        end
        if not c.enter(guest,home) then cancel(r,"ВИЗИТ НЕДОСТУПЕН",false) return true,false end
        pending[guest]=nil active[guest]=r r.phase="active"
        send(guest,"guestActive",{token=r.token,home=home,title=c.title(home)})
        notice(r.host,"ГОСТЬ ПРИШЁЛ") hostState(r.host) return true,true
    end
    function G.leave(guest,move)
        local r=active[guest] or pending[guest] if not r then return false end
        cancel(r,"ВИЗИТ ЗАВЕРШЁН",move==true) return true
    end
    function G.endHost(host)
        for _,r in ipairs(outgoing(host)) do cancel(r,"ХОЗЯИН ЗАВЕРШИЛ ВИЗИТ",true) end
        hostState(host)
    end
    function G.reset(p)
        -- Character reset/departure: never teleport the departing/dead/replaced guest.
        G.leave(p,false)
        for _,r in ipairs(outgoing(p)) do cancel(r,"ХОЗЯИН УШЁЛ  •  ВИЗИТ ЗАВЕРШЁН",true) end
        if not p.Parent then last[p]=nil end
    end
    function G.tick()
        local now=c.clock() local bad={}
        for p,t in pairs(last) do if not p.Parent or now>=t then last[p]=nil end end
        for _,r in pairs(pending) do
            if now>=r.expires or not hostOK(r) or not guestOK(r,r.phase=="permit") then bad[#bad+1]={r,false} end
        end
        for _,r in pairs(active) do
            if not r.guest.Parent or r.guest.Character~=r.guestChar then bad[#bad+1]={r,false}
            elseif not c.visitOK(r.guest,r.home) then bad[#bad+1]={r,true}
            elseif not hostOK(r) then bad[#bad+1]={r,true} end
        end
        for _,b in ipairs(bad) do local r=b[1]
            if pending[r.guest]==r or active[r.guest]==r then cancel(r,b[2] and "ХОЗЯИН УШЁЛ  •  ВИЗИТ ЗАВЕРШЁН" or "ВИЗИТ ЗАВЕРШЁН",b[2]) end
        end
    end
    return G
end

function Estate.server(c)
    local R,Motors,Economy,PRICES,profile=c.R,c.Motors,c.Economy,c.PRICES,c.profile
    local Http=game:GetService("HttpService")
    local net=Instance.new("RemoteEvent") net.Name="EstateNet" net.Parent=c.store
    local E={}
    local flats,ready,busy={}, {}, {}
    local guests
    local function note(p,text) c.foot:FireClient(p,"note",text) end
    local function owns(p,id) local pr=profile[p] return (PRICES[id] or 0)==0 or pr~=nil and pr.owned[id]==true end
    local function life(p) local pr=profile[p] if not pr then return end pr.life=type(pr.life)=="table" and pr.life or {} return pr.life end
    local function byId(id) for i,m in ipairs(Motors) do if m.id==id then return i,m end end end
    local function share(p) -- colours and wheels of the own cars, the home, the last car: the player's device draws with them
        local l=life(p)
        if l then
            p:SetAttribute("Mods",Http:JSONEncode(E.works and E.works.list(p) or {}))
            p:SetAttribute("Paints",Http:JSONEncode(type(l.paint)=="table" and l.paint or {}))
            p:SetAttribute("Bays",Http:JSONEncode(type(l.bays)=="table" and l.bays or {}))
            p:SetAttribute("Home",l.home and owns(p,l.home) and flats[l.home] and l.home or "studio") p:SetAttribute("LastCar",l.car or "kanzo")
        end
    end
    -- New imports must have their verified source kit on the server before entering or buying.
    local function workshopAsset(m) return Motors.sourceReady(m) end
    local function workshopFit(p,id,m)
        local pr=profile[p] local f=flats[p:GetAttribute("Studio") or ""]
        local root,h=c.rootOf(p)
        return pr~=nil and f~=nil and (not guests or not guests.isGuest(p)) and owns(p,f.id) and owns(p,id) and p:GetAttribute("WorkshopCar")==id
            and p:GetAttribute("OnFoot")==false and not p:GetAttribute("InStore") and c.stars(p)==0
            and root~=nil and root.Anchored and h~=nil and h.Health>0 and workshopAsset(m)
    end
    -- R57: upgrades of the own cars and the hopping suspension
    pcall(function() E.works=require(c.store:WaitForChild("Works")).server({life=life,byId=byId,owns=owns,Economy=Economy,touch=c.touch,share=share,note=note,net=net,
        canFit=workshopFit,writable=function(p) return profile[p]~=nil and not profile[p].readOnly end}) end)
    if not E.works then warn("[NYD] workshop is closed") end
    local function hold(p,cf) -- stay put until the device answers that there is a floor ("landed")
        local root,h=c.rootOf(p)
        if not root or not h or h.Health<=0 then return false end
        root.Anchored=true root.CFrame=cf root.AssemblyLinearVelocity=Vector3.zero h.WalkSpeed=16
        task.delay(6,function() if root.Parent and root.Anchored and p:GetAttribute("OnFoot") then root.Anchored=false end end)
        return true
    end
    local function walk(p,cf) -- the feet are held for a moment: the player's device has to bring in the room first
        local root=c.rootOf(p)
        if not root then return end
        root.AssemblyLinearVelocity=Vector3.zero root.Anchored=true root.CFrame=cf
        task.delay(.35,function() if root.Parent and p:GetAttribute("OnFoot") then root.Anchored=false end end)
    end
    local function bayside(id) return flats[id].park.base*C(-W/2+7,3.4,0)*A(0,-pi/2,0) end -- before the lift, looking along the rows
    local function away(p,skipGuest)
        if guests and not skipGuest then guests.reset(p) end
        p:SetAttribute("GuestVisit",false) p:SetAttribute("InApartment",false) p:SetAttribute("InParking",false) p:SetAttribute("InStore",false) p:SetAttribute("Studio",false) p:SetAttribute("WorkshopCar",nil)
    end
    local function enter(p,id,where)
        local f=flats[id]
        if not f then return end
        if guests then guests.reset(p) end
        p:SetAttribute("GuestVisit",false)
        p:SetAttribute("NoCar",true) p:SetAttribute("InStore",false)
        p:SetAttribute("Studio",false) p:SetAttribute("WorkshopCar",nil)
        p:SetAttribute("InApartment",id) p:SetAttribute("InParking",where=="park" and id or false)
        local cf=where=="park" and bayside(id) or f.room.inside
        if p:GetAttribute("OnFoot") then walk(p,cf)
        elseif hold(p,cf) then p:SetAttribute("OnFoot",true) end
    end
    E.enter=enter E.share=share E.life=life E.byId=byId E.owns=owns
    -- R90: the player stands beside, his car is no longer his (module Market)
    function E.leaveAt(p,cf) local root,h=c.rootOf(p) if not root or not h or h.Health<=0 then return false end away(p) p:SetAttribute("NoCar",true) p:SetAttribute("NYDOwnDriving",nil) if p:GetAttribute("OnFoot") then walk(p,cf) elseif hold(p,cf) then p:SetAttribute("OnFoot",true) else return false end return true end
    function E.fromRoof(p,id) -- the lift of the helideck: home if he lives here, else out into the street
        local f=flats[id] if not f or not p:GetAttribute("OnFoot") then return end
        if owns(p,id) then enter(p,id,f.data.house and not f.data.walk and "park" or "room") else away(p) walk(p,f.data.door*C(0,3.6,-7)) end
    end
    -- the first arrival and every return after a death or an arrest: at home
    -- R135: one arrival at a time. The device says "ready" and the server has dressed the avatar: both used to bring him home, and the
    -- second one took somebody new out of his first car again. spawned: this avatar has a place already, leave it there.
    local arriving,settled,nowhere={},setmetatable({},{__mode="k"}),{}
    local come
    function E.arrive(p,spawned)
        if spawned and settled[p]==p.Character then return end
        if arriving[p] then arriving[p]="again" return end
        for _=1,3 do
            local ch=p.Character arriving[p]=true
            local ok,err=pcall(come,p) if not ok then warn("[NYD] arrival: "..tostring(err)) end
            if ok and ready[p] and profile[p] then settled[p]=ch end
            local again=arriving[p]=="again" arriving[p]=nil
            if not p.Parent or not again or p.Character==ch then return end
        end
    end
    -- neither at the wheel nor on his feet nor in the studio: he sees nothing and can do nothing. Nobody stays there longer than this.
    function E.lost(p)
        if arriving[p] or not ready[p] or not profile[p] or p:GetAttribute("NoCar")~=true or p:GetAttribute("OnFoot") or p:GetAttribute("Studio") or p:GetAttribute("Ride") or p:GetAttribute("Jail") then return false end
        local root,h=c.rootOf(p) return root~=nil and h~=nil and h.Health>0
    end
    function E.rescue(t)
        for _,p in ipairs(c.players()) do
            if not E.lost(p) then nowhere[p]=nil
            elseif not nowhere[p] then nowhere[p]=t
            elseif t-nowhere[p]>4 then
                nowhere[p]=nil local r=c.rootOf(p)
                task.spawn(error,string.format("[NYD] nowhere: flat %s, settled %s, height %.0f",tostring(p:GetAttribute("InApartment")),tostring(settled[p]==p.Character),r and r.Position.Y or 0),0) -- goes to the error log of the live game
                task.spawn(E.arrive,p)
            end
        end
    end
    task.spawn(function() while true do task.wait(1) pcall(E.rescue,os.clock()) end end)
    function come(p)
        if not ready[p] or not profile[p] then return end
        share(p) if c.belong and c.belong(p) then return end -- R104: to prison, or back to the base of the squad
        local id=p:GetAttribute("Home") or "studio"
        for _=1,3 do
            enter(p,id,"room")
            task.wait(.7)
            local root=c.rootOf(p)
            if not p.Parent or root and root.Position.Y>-100 then break end
            if p:GetAttribute("NoCar")~=true or p:GetAttribute("Studio") then break end -- R135: he has driven off meanwhile; it dragged him back home out of his car
            p:SetAttribute("OnFoot",false) -- the parking of the avatar won the race: once more
        end
    end
    local function physicalSeat(root,h)
        -- SeatPart can outlive the actual native SeatWeld/Occupant after a manual stand.
        -- Treat any real occupancy, exact attachment, or seated state as seated; only a
        -- detached, non-seated stale reference is ignored. Never change seat state here.
        if h.Sit or h:GetState()==Enum.HumanoidStateType.Seated then return true end
        local seat=h.SeatPart
        if not seat then return false end
        if not (seat:IsA("Seat") or seat:IsA("VehicleSeat")) then return true end
        if seat.Occupant==h then return true end
        local weld=seat:FindFirstChild("SeatWeld")
        return weld~=nil and weld:IsA("Weld") and weld.Part0==seat and weld.Part1==root
    end
    local function living(p,allowSeat)
        if not p or not p.Parent or not profile[p] then return end
        local root,h=c.rootOf(p)
        if root and h and h.Health>0 and (allowSeat or not physicalSeat(root,h)) then return root,h end
    end
    local function inRoom(p,id)
        local rec=flats[id] local root,h=living(p,true) -- sitting on the actual living-room furniture is a valid visit
        if not rec or rec.data.house and not rec.data.walk or not root then return end
        local f=rec.data local q=f.base:PointToObjectSpace(root.Position)
        local zmin=rec.tier>=3 and not f.room and -21-Estate.TERRACE or -21
        local w=math.max(33,(f.wide or 0)/2) if f.deep then zmin=-f.deep/2-1 end
        if q.X>=-w and q.X<=(f.wing and 81 or w) and q.Y>=-1 and q.Y<=(f.tall or 15)+1 and q.Z>=zmin and q.Z<=math.max(21,(f.deep or 0)/2) then return root,h end
    end
    local function hostHome(p)
        local id=p:GetAttribute("Home") local root,h=inRoom(p,id)
        if root and (not root.Anchored or physicalSeat(root,h)) and p:GetAttribute("OnFoot")==true and p:GetAttribute("InApartment")==id and owns(p,id)
            and not p:GetAttribute("InParking") and not p:GetAttribute("Studio") and not p:GetAttribute("InStore") and not p:GetAttribute("GuestVisit") and c.stars(p)==0
            and not p.Character:FindFirstChildWhichIsA("Tool") then return id end
    end
    local function recipientOK(p,travel)
        local root=living(p)
        if not root or c.stars(p)>0 or p:GetAttribute("InApartment") or p:GetAttribute("InParking") or p:GetAttribute("Studio") or p:GetAttribute("InStore") or p:GetAttribute("GuestVisit") or (p:GetAttribute("ShopVisit") or 0)~=0 or p:GetAttribute("Getaway") then return false end
        if p:GetAttribute("OnFoot")==true then return (travel==true or not root.Anchored) and not p.Character:FindFirstChildWhichIsA("Tool") end
        local id=p:GetAttribute("NYDOwnDriving")
        return travel==true and p:GetAttribute("NoCar")==false and type(id)=="string" and byId(id)~=nil and owns(p,id)
    end
    local function doorOK(p,id)
        local rec=flats[id] local root=living(p)
        return rec and not rec.data.house and root and not root.Anchored and p:GetAttribute("OnFoot")==true and (root.Position-rec.portal.door.Position).Magnitude<15
    end
    guests=Estate.guestController({players=c.players,clock=function() return workspace:GetServerTimeNow() end,token=function() return Http:GenerateGUID(false) end,
        hostHome=hostHome,recipientOK=recipientOK,doorOK=doorOK,title=function(id) return flats[id].data.title end,
        send=function(p,op,data) net:FireClient(p,op,data) end,
        enter=function(p,id)
            local rec=flats[id] if not rec or not doorOK(p,id) then return false end
            p:SetAttribute("GuestVisit",id) p:SetAttribute("NoCar",true) p:SetAttribute("InStore",false) p:SetAttribute("Studio",false) p:SetAttribute("WorkshopCar",nil)
            p:SetAttribute("InApartment",id) p:SetAttribute("InParking",false) walk(p,rec.room.inside) return true
        end,
        visitOK=function(p,id) return inRoom(p,id)~=nil and p:GetAttribute("GuestVisit")==id and p:GetAttribute("InApartment")==id and p:GetAttribute("OnFoot")==true and not p:GetAttribute("InParking") and not p:GetAttribute("Studio") and c.stars(p)==0 end,
        clear=function(p)
            if p.Parent then
                local id=p:GetAttribute("GuestVisit") p:SetAttribute("GuestVisit",false)
                if id and p:GetAttribute("InApartment")==id then p:SetAttribute("InApartment",false) p:SetAttribute("InParking",false) end
            end
        end,
        exit=function(p,id)
            local rec=flats[id] local root,h=living(p,true)
            if rec and root and p:GetAttribute("OnFoot")==true and p:GetAttribute("GuestVisit")==id and p:GetAttribute("InApartment")==id
                and not p:GetAttribute("InParking") and not p:GetAttribute("Studio") then
                -- Roblox Seat:Sit creates a physical SeatWeld. Clear that exact living
                -- character's weld before teleport; Sit=false alone can leave it attached.
                -- Never release an unrelated occupant or touch furniture transforms.
                local seat=h.SeatPart
                if seat then
                    local weld=seat:FindFirstChild("SeatWeld")
                    if seat.Occupant==h and weld and weld:IsA("Weld") and weld.Part0==seat and weld.Part1==root then weld:Destroy() end
                    h.Sit=false
                end
                away(p,true) walk(p,rec.data.door*C(0,3.6,-7))
            end
        end})
    E.guests=guests
    -- Opt-in, temporary parked-car showcase. Server-only records, no new actor,
    -- location disclosure, global broadcast, purchase or persistent data.
    do
        local show,rate=setmetatable({},{__mode="k"}),setmetatable({},{__mode="k"})
        local worksOK,W=pcall(function() return require(c.store:WaitForChild("Works")) end)
        local visible={finish=true,hood=true,boot=true,trim=true,chrome=true,rims=true,cal=true,glass=true}
        local verified=setmetatable({},{__mode="k"})
        local function actualSource(m)
            if not Motors.sourceReady(m) then return false end
            local shelf=game:GetService("ReplicatedStorage"):FindFirstChild("NYDAssets")
            local asset=shelf and shelf:FindFirstChild(m.asset.."_v3")
            if not asset then return false end
            if verified[asset] then return true end
            local ref,mesh=false,false
            for _,p in ipairs(asset:GetDescendants()) do
                if p:IsA("BasePart") and p.Name:find("REF",1,true) and p.Size.X>0 then ref=true
                elseif p:IsA("MeshPart") and p.MeshId~="" then mesh=true end
                if ref and mesh then verified[asset]=true return true end
            end
            return false
        end
        local function public(p)
            local root=living(p)
            if not root or root.Anchored or p:GetAttribute("OnFoot")~=true or c.stars(p)>0
                or p:GetAttribute("InApartment") or p:GetAttribute("InParking") or p:GetAttribute("Studio")
                or p:GetAttribute("InStore") or p:GetAttribute("GuestVisit") or (p:GetAttribute("ShopVisit") or 0)~=0
                or p:GetAttribute("Getaway") or p.Character:FindFirstChildWhichIsA("Tool") then return end
            return root
        end
        local function ownCar(p,root)
            if not worksOK or not E.works or not root or not c.showcaseParking or p:GetAttribute("NoCar")~=false or (p:GetAttribute("CarHealth") or 0)<=0 then return end
            local record,index,stamp=c.showcaseParking(p)
            -- The existing remote car disappears without relay packets. Never advertise
            -- a body that has gone stale on observers' clients.
            if not stamp or os.clock()-stamp>1.5 then return end
            local id=p:GetAttribute("NYDOwnDriving")
            if not record or record.char~=p.Character or record.id~=id then return end
            local i,m=byId(id) local current=c.carAt[p]
            if not i or i~=index or not m or m.hidden or m.street or not owns(p,id) or not actualSource(m)
                or not current or (current-record.at).Magnitude>2 or (root.Position-record.at).Magnitude>21 then return end
            -- The accepted exit's ground contact is real; additionally constrain to the
            -- existing public road/curb corridor, excluding roofs, shops and private rooms.
            local e,d,u=R.near(record.at.X,record.at.Z)
            if not e or d>(e.curb or e.w)+14 or math.abs(record.at.Y-(e.a.y+e.grade*u))>7 then return end
            return record,m
        end
        local function active(p,now)
            local r=show[p] if not r then return end
            local record,m=ownCar(p,public(p))
            if now>=r.expires or record~=r.parked then show[p]=nil return end
            return r,m
        end
        local function cosmetic(p,m)
            local pr=profile[p] local l=pr and pr.life
            local q=type(l)=="table" and type(l.mods)=="table" and l.mods[m.id]
            local on=type(q)=="table" and type(q.on)=="table" and q.on or {}
            local rows={}
            for _,slot in ipairs(W.SLOTS) do
                local opt=on[slot.id]
                local opts=visible[slot.id] and W.fits(m,slot.id) and W.options(m,slot.id)
                if opts and type(opt)=="number" and opt>1 and opts[opt] then
                    rows[#rows+1]={label=slot.name,value=opts[opt][1]}
                end
            end
            return rows
        end
        local function snapshot(p,uid,now)
            local root=public(p) local record,m=ownCar(p,root)
            local own=active(p,now)
            local out={ready=record~=nil,showing=own~=nil,car=m and m.title.." "..m.series or nil,rows={}}
            if not root then return out end
            local rows={}
            for host in pairs(show) do if host~=p then
                local r,motor=active(host,now)
                local other=r and public(host)
                if r and other and (root.Position-r.parked.at).Magnitude<=26 and (root.Position-other.Position).Magnitude<=32 then
                    local row={uid=host.UserId,name=host.DisplayName,car=motor.title.." "..motor.series}
                    rows[#rows+1]={row=row,d=(root.Position-r.parked.at).Magnitude}
                    if host.UserId==uid then out.detail={uid=row.uid,name=row.name,car=row.car,mods=cosmetic(host,motor)} end
                end
            end end
            table.sort(rows,function(a,b) return a.d==b.d and a.row.uid<b.row.uid or a.d<b.d end)
            for i=1,math.min(6,#rows) do out.rows[i]=rows[i].row end
            return out
        end
        local S={}
        function S.request(p,op,uid,seq)
            if not p.Parent or not profile[p] or type(seq)~="number" or seq%1~=0 or seq<1 or seq>1e9
                or not (op=="list" or op=="start" or op=="stop" or op=="inspect") then return end
            if op=="inspect" and (type(uid)~="number" or uid%1~=0 or uid<1 or uid>1e15) then return end
            local now=workspace:GetServerTimeNow()
            local r=rate[p] if not r then r={} rate[p]=r end
            local wait=(op=="list" or op=="inspect") and .6 or .35
            if now-(r[op] or -10)<wait then return end
            r[op]=now
            if op=="start" then
                local parked=ownCar(p,public(p))
                if parked and not active(p,now) then show[p]={parked=parked,expires=now+120} end
            elseif op=="stop" then show[p]=nil end
            net:FireClient(p,"showcase",{seq=seq,state=snapshot(p,op=="inspect" and uid or nil,now)})
        end
        function S.tick() local now=workspace:GetServerTimeNow() for p in pairs(show) do active(p,now) end end
        function S.reset(p) show[p]=nil rate[p]=nil end
        E.showcase=S
    end
    -- a car of his own goes out into the street at pos, the player sits in it
    local function dispatch(p,i,pos,yaw)
        if not Motors.sourceReady(Motors[i]) then note(p,"МОДЕЛЬ ЕЩЁ НЕ ЗАГРУЗИЛАСЬ  •  ПОПРОБУЙТЕ ПОЗЖЕ") return end
        local l=life(p)
        if l then l.car=Motors[i].id c.touch(p) share(p) end if E.onTake then E.onTake(p,Motors[i].id) end -- R147: whoever had borrowed it gets out
        if c.hustle() then c.hustle().drop(p) end
        away(p) p:SetAttribute("NoCar",false) p:SetAttribute("CarHealth",100)
        p:SetAttribute("NYDOwnDriving",Motors[i].id) -- server-certified car for legal city jobs
        c.place(p,pos,yaw) c.toCar(p)
        c.foot:FireClient(p,"takecar",i,pos,yaw)
    end
    function E.give(p,id,pos,yaw) -- R104: a car that is not his own: of the squad, or an old one for a fugitive
        local i for n,m in ipairs(Motors) do if m.id==id then i=n end end if not i or not c.rootOf(p) then return end if c.hustle() then c.hustle().drop(p) end
        away(p) p:SetAttribute("NoCar",false) p:SetAttribute("CarHealth",100) p:SetAttribute("NYDOwnDriving",id) c.place(p,pos,yaw) c.toCar(p) c.foot:FireClient(p,"takecar",i,pos,yaw) return true
    end
    local ops={}
    function ops.ready(p)
        if ready[p] then return end
        ready[p]=true
        local t0=os.clock()
        while p.Parent and (not profile[p] or not c.rootOf(p)) and os.clock()-t0<25 do task.wait(.1) end
        if p.Parent then E.arrive(p) end
    end
    function ops.bays(p,home,t) -- R116: which car stands on which place of this garage
        local l=life(p) local f=type(home)=="string" and flats[home] if not l or not f or not owns(p,home) then return end local got=Garage.clean(t,function(id) local i,m=byId(id) return i~=nil and not m.hidden and owns(p,id) or i~=nil and m.auctionOnly and owns(p,id) end) if not got then return end
        l.bays=type(l.bays)=="table" and l.bays or {} l.bays[home]=got c.touch(p) share(p)
    end
    function ops.drive(p,id,k)
        local f=flats[p:GetAttribute("InParking") or ""] or flats[p:GetAttribute("InApartment") or ""]
        local i,m=byId(id)
        if not f or not (p:GetAttribute("InParking") or f.data.house) or not i or m.hidden or not owns(p,id) then return end
        if not owns(p,f.id) then note(p,"ПАРКИНГ ТОЛЬКО ДЛЯ ЖИТЕЛЕЙ  •  КУПИТЕ КВАРТИРУ") return end
        if f.data.walk and not p:GetAttribute("InParking") then -- R109: straight out of the bay where it stands
            local root=c.rootOf(p) local at,yaw=Walk.start(f.data,root and root.Position or f.data.base.Position,k) if at then dispatch(p,i,at,yaw) return end
        end
        dispatch(p,i,f.curb,f.yaw)
    end
    function ops.stow(p,id) -- R109: the car stands in the garage of a home one walks into: he gets out, it stays
        local f=type(id)=="string" and flats[id] local at=c.carAt[p] if not f or not f.data.walk or not at or not owns(p,id) or p:GetAttribute("OnFoot") or p:GetAttribute("NoCar") or not Walk.garage(f.data,at+V(0,1,0)) then return end
        if c.hustle() and c.hustle().isHot(p) then note(p,"УГНАННУЮ МАШИНУ ЗДЕСЬ НЕ ОСТАВИТЬ  •  СДАЙТЕ ЕЁ СКУПЩИКУ") return end
        local base=f.data.base local q=base:PointToObjectSpace(at) local g=f.data.garage
        if E.leaveAt(p,base*C(math.clamp(q.X+(q.X>0 and f.data.gy and -8 or 6),g[1]+3,g[3]-3),(f.data.gy or 0)+3.4,math.clamp(q.Z,g[2]+4,g[4]-4))) and life(p).home~=id then life(p).home=id c.touch(p) share(p) end
    end
    function ops.tune(p,id)
        local f=flats[p:GetAttribute("InParking") or ""] or flats[p:GetAttribute("InApartment") or ""]
        local i,m=byId(id)
        local root,h=c.rootOf(p)
        if not profile[p] or p:GetAttribute("OnFoot")~=true or p:GetAttribute("Studio") or p:GetAttribute("InStore") or not root or not h or h.Health<=0 or c.stars(p)>0 then return end
        if not f or not (p:GetAttribute("InParking") or f.data.house) or not i or m.hidden or m.street or not owns(p,id) or not owns(p,f.id) then return end
        if not workshopAsset(m) then note(p,"МОДЕЛЬ ЕЩЁ НЕ ЗАГРУЗИЛАСЬ  •  ПОПРОБУЙТЕ ПОЗЖЕ") return end
        p:SetAttribute("WorkshopCar",id) p:SetAttribute("Studio",f.id)
        c.toCar(p)
        net:FireClient(p,"studio",i)
    end
    function ops.back(p) -- from the tuning studio back to the car park
        local id=p:GetAttribute("Studio")
        if type(id)~="string" or not flats[id] then return end
        p:SetAttribute("Studio",false) enter(p,id,"park")
    end
    function ops.out(p,id) -- from the studio straight into the street
        local f=flats[p:GetAttribute("Studio") or ""]
        -- R135: a device that did not hear from the server in time shows its own studio; the way out of it was closed and the screen stayed black
        if not f and not p:GetAttribute("OnFoot") and p:GetAttribute("NoCar") then f=flats[p:GetAttribute("Home") or "studio"] end
        local i,m=byId(id)
        if f and i and not m.hidden and owns(p,id) and owns(p,f.id) then dispatch(p,i,f.curb,f.yaw) end
    end
    function ops.look(p,id,paint,rims)
        local i,m=byId(id)
        local l=life(p)
        if not l or not i or m.hidden or not owns(p,id) or type(paint)~="number" or type(rims)~="number" then return end
        l.paint=type(l.paint)=="table" and l.paint or {}
        paint=math.clamp(math.floor(paint),1,24) if m.fixedLivery or paint>12 and not (c.career and c.career.mayPaint(p,paint)) then paint=m.color or 1 end -- R55: 13–18 unlock; R64: fixed source livery
        l.paint[id]={paint,math.clamp(math.floor(rims),1,3)} c.touch(p) share(p)
    end
    local function garage(p,id)
        if p:GetAttribute("OnFoot") or p:GetAttribute("NoCar") then return end
        if c.hustle() and c.hustle().isHot(p) then note(p,"УГНАННУЮ МАШИНУ В ПАРКИНГ НЕ ПУСТЯТ  •  СДАЙТЕ ЕЁ СКУПЩИКУ") return end
        if flats[id] and flats[id].data.garage then E.leaveAt(p,flats[id].room.byLift) return end
        enter(p,id,"park")
    end
    function ops.mod(p,id,slot,opt) E.works.fit(p,id,slot,opt) end -- R57: the workshop (module Works)
    function ops.modlist(p,id) if type(id)=="string" then E.works.owned(p,id) end end
    function ops.hop(p,mode) E.works.hop(p,mode) end
    function ops.park(p,id)
        local f=flats[id]
        local at=c.carAt[p]
        if f and at and owns(p,id) and (V(at.X-f.curb.X,0,at.Z-f.curb.Z)).Magnitude<40 then garage(p,id) end
    end
    function ops.home(p) if c.stars(p)>0 then note(p,"С ПОГОНЕЙ ДОМОЙ ТОЛЬКО СВОИМ ХОДОМ  •  ЗАЕЗЖАЙТЕ В ПАРКИНГ") return end garage(p,p:GetAttribute("Home") or "studio") end
    function ops.dealer(p,id,what,motor) -- R78: what the visitor says to a seller of a showroom
        local d,i for _,q in ipairs(R.dealers) do if q.id==id then d=q end end for k,m in ipairs(Motors) do if m.id==motor then i=k end end
        local m=i and Motors[i] local root,pr=c.rootOf(p),profile[p]
        if not d or not m or m.class~=d.class or m.auctionOnly or m.street or (m.price or 0)<=0 or not root or not pr or not p:GetAttribute("OnFoot") then return end
        local at=Estate.frame(R,d):PointToObjectSpace(root.Position)
        if math.abs(at.X)>78 or math.abs(at.Z)>56 or math.abs(at.Y)>24 then return end
        local function say(r) net:FireClient(p,"dealer",r,m.id) end
        if c.stars(p)>0 then say("stars") return end
        if not Motors.sourceReady(m) then say("wait") return end
        if what=="drive" then if owns(p,m.id) then local curb,yaw=Estate.dealerCurb(R,d) say("out") dispatch(p,i,curb,yaw) end return end
        if what~="buy" then return end
        if owns(p,m.id) then say("own") return end
        local res=Economy.buy(p,m.id) say(res==true and "sold" or (res=="temporary" or res=="cash") and res or "fail")
    end
    function ops.guestInvite(p,uid) guests.invite(p,uid) end
    function ops.guestAccept(p,token) guests.accept(p,token) end
    function ops.guestDecline(p,token) guests.decline(p,token) end
    function ops.guestLeave(p) guests.leave(p,true) end
    function ops.guestEndHost(p) guests.endHost(p) end
    local guestBlocked={drive=true,tune=true,back=true,out=true,look=true,mod=true,modlist=true,hop=true,park=true,home=true}
    -- Consent/exit cannot be silently lost behind an unrelated estate interaction's .4s lock.
    -- These guest operations are synchronous and independently validated; rate-limit each verb.
    local guestVerb={guestInvite=true,guestAccept=true,guestDecline=true,guestLeave=true,guestEndHost=true}
    local guestAt=setmetatable({},{__mode="k"})
    net.OnServerEvent:Connect(function(p,op,a,b,d) if p:GetAttribute("Jail") and op~="ready" then return end
        if op=="showcase" then local ok,err=pcall(E.showcase.request,p,a,b,d) if not ok then warn("[NYD] showcase: "..tostring(err)) end return end
        local fn=type(op)=="string" and ops[op]
        if not fn then return end
        if guestVerb[op] then
            local now=os.clock() local seen=guestAt[p]
            if not seen then seen={} guestAt[p]=seen end
            if now-(seen[op] or -10)<.25 then return end
            seen[op]=now
            local ok,err=pcall(fn,p,a,b,d) if not ok then warn("[NYD] estate "..op..": "..tostring(err)) end
            return
        end
        if guestBlocked[op] and guests.isGuest(p) then note(p,"В ГОСТЯХ ПАРКИНГ И ТЮНИНГ НЕДОСТУПНЫ") return end
        if op=="ready" or op=="look" or op=="modlist" or op=="hop" or op=="bays" then pcall(fn,p,a,b,d) return end
        if busy[p] then
            -- The workshop has an actual pending purchase button. A rapid next request
            -- rejected by the existing lock must acknowledge that exact request, not spin 4s.
            if op=="mod" and type(a)=="string" and #a<=32 and type(b)=="string" and #b<=32
                and type(d)=="number" and d%1==0 and d>=1 and d<=32
                and p:GetAttribute("WorkshopCar")==a and type(p:GetAttribute("Studio"))=="string" then
                net:FireClient(p,"works","busy",b,d,a)
            end
            return
        end
        busy[p]=true
        local ok,err=pcall(fn,p,a,b,d)
        if not ok then warn("[NYD] estate "..op..": "..tostring(err)) end
        task.delay(.4,function() busy[p]=nil end)
    end)
    game:GetService("Players").PlayerRemoving:Connect(function(p) guests.reset(p) E.showcase.reset(p) ready[p]=nil busy[p]=nil guestAt[p]=nil arriving[p]=nil nowhere[p]=nil end)
    -- ---------- buildings
    -- who walks into the beach house is "at home" there; in its garden he is in the street like everybody (cars, prompts)
    task.spawn(function()
        local list={} for _,f in ipairs(R.flats) do if f.house then list[#list+1]=f end end
        while true do
            task.wait(.35)
            guests.tick() E.showcase.tick()
            for _,p in ipairs(c.players()) do
                local root=c.rootOf(p)
                if root and p:GetAttribute("OnFoot") and not p:GetAttribute("InParking") then
                    for _,f in ipairs(list) do
                        local now=p:GetAttribute("InApartment")
                        local is if f.walk then is=Walk.inside(f,root.Position) else is=Villa.inside(f,root.Position) end
                        if is and not now then p:SetAttribute("InApartment",f.id) elseif not is and now==f.id then p:SetAttribute("InApartment",false) end
                    end
                end
            end
        end
    end)
    task.spawn(function() local ok,err=pcall(Water.world,R,c.players,c.rootOf,note) if not ok then warn("[NYD] water: "..tostring(err)) end end)
    for _,f in ipairs(R.flats) do
        local tier=Estate.tier[f.id] or 1
        PRICES[f.id]=f.price
        local ok,err=pcall(function()
            local rec={id=f.id,data=f,tier=tier}
            rec.park=buildParking(f,tier)
            if f.house then rec.room=(f.walk and Walk or Villa).build({tools=tools,put=put,seat=seat,money=money,carGate=carGate},f) rec.portal={door=rec.room.door,gate=f.gate,show=rec.room.show}
            else rec.room=f.room and buildSuite(f,tier) or buildFlat(f,tier) rec.portal=f.villa and buildYard(f,tier,f.price) or f.outer and buildFront(f,tier,f.price) or buildPortal(f,f.porch or tier,f.price) end
            if rec.room.model and rec.room.inside then rec.room.model:SetAttribute("Inside",rec.room.inside) end -- R136: where one stands safely, for the device
            rec.curb,rec.yaw=Estate.curb(R,rec.portal.gate,f)
            flats[f.id]=rec
            local title=f.title..(f.price>0 and "  •  "..money(f.price) or "")
            local outside=c.prompt(rec.portal.door,f.walk and "Осмотреть дом" or "Войти",title,Enum.KeyCode.E)
            local function near(p) local root=c.rootOf(p) return p:GetAttribute("OnFoot") and root and (root.Position-rec.portal.door.Position).Magnitude<15 end
            outside.Triggered:Connect(function(p)
                if not near(p) or not profile[p] then return end
                if c.stars(p)>0 and not owns(p,f.id) then note(p,"С РОЗЫСКОМ ЧУЖОЙ ДОМ НЕ ПОКАЖУТ") return end -- R143: home is open, also with the police behind
                local handled=guests.enter(p,f.id) if handled then return end
                if guests.isGuest(p) then note(p,"СНАЧАЛА ЗАВЕРШИТЕ ВИЗИТ") return end
                if owns(p,f.id) then life(p).home=f.id c.touch(p) share(p)
                else note(p,f.perk and "ПРОСМОТР  •  "..f.title.."  •  ОСОБАЯ КОЛЛЕКЦИЯ" or "ПРОСМОТР  •  "..f.title.."  •  КУПИТЬ "..money(f.price).." — КНОПКА У "..(f.walk and "ВХОДНОЙ ДВЕРИ" or f.house and "КАЛИТКИ" or "ДВЕРИ НА УЛИЦЕ")) end
                if f.walk then if not owns(p,f.id) then p:SetAttribute("Viewing",f.id) local n=(rec.seen or 0)+1 rec.seen=n task.delay(120,function() if p.Parent and p:GetAttribute("Viewing")==f.id and rec.seen==n then p:SetAttribute("Viewing",nil) end end) end return end -- R109: the door opens, he goes in on his own feet
                if f.house then walk(p,rec.room.porch) return end
                p:SetAttribute("InApartment",f.id) p:SetAttribute("InParking",false) walk(p,rec.room.inside)
            end)
            if f.perk then local buy=c.prompt(rec.portal.door,"Особая коллекция",f.title,Enum.KeyCode.F,.2,Vector2.new(0,76)) buy:SetAttribute("Perk",f.perk) end
            if f.price>0 then
                local buy=c.prompt(rec.portal.door,"Купить",title,Enum.KeyCode.F,1,Vector2.new(0,76))
                buy.Triggered:Connect(function(p)
                    local pr=profile[p]
                    if not near(p) or not pr then return end
                    if pr.owned[f.id] then note(p,f.title.."  •  УЖЕ ВАША") return end
                    if not Economy.sure(p,f.id) then note(p,title.."  •  НАЖМИТЕ ЕЩЁ РАЗ, ЧТОБЫ КУПИТЬ") return end
                    local res=Economy.buy(p,f.id)
                    if res=="temporary" then note(p,"СОХРАНЕНИЕ НЕДОСТУПНО  •  ПОКУПКА ОТМЕНЕНА")
                    elseif res=="cash" then note(p,f.title.." СТОИТ "..money(f.price).."  •  НЕ ХВАТАЕТ ДЕНЕГ")
                    elseif res==true then life(p).home=f.id c.touch(p) share(p) note(p,f.title.."  •  КУПЛЕНО  •  ТЕПЕРЬ ВЫ ЖИВЁТЕ ЗДЕСЬ") end
                end)
            end
            if f.trust then rec.room.vault.Triggered:Connect(function(p) -- R110: once in twenty hours the owner opens the family safe
                local l,root=life(p),living(p) if not l or not root or p:GetAttribute("InApartment")~=f.id or (root.Position-rec.room.vault.Parent.Position).Magnitude>14 then return end
                if not owns(p,f.id) then note(p,"СЕЙФ ОТКРЫВАЕТ ТОЛЬКО ХОЗЯИН ДОМА") return end
                local t=os.time() local left=(tonumber(l.trust) or 0)+Estate.TRUST.every-t
                if left>0 then note(p,string.format("СЕЙФ ПУСТ  •  СЛЕДУЮЩИЙ ДОХОД ЧЕРЕЗ %d Ч %02d МИН",math.floor(left/3600),math.floor(left%3600/60))) return end
                l.trust=t Economy.add(p,Estate.TRUST.sum,"trust") c.touch(p) note(p,"ДОХОД СЕМЬИ  •  +"..money(Estate.TRUST.sum))
            end) end
            if rec.room.tower then -- R166: MONTAUK LIGHT: the lift in the tower, the colour of the beam
                local w=rec.room.tower local function near(p,q) local root=living(p) return root and (root.Position-q.Parent.Position).Magnitude<=13 and (owns(p,f.id) or p:GetAttribute("Viewing")==f.id or guests.isGuest(p)) end
                w.up.Triggered:Connect(function(p) if near(p,w.up) then walk(p,w.top) end end) w.down.Triggered:Connect(function(p) if near(p,w.down) then walk(p,w.foot) end end)
                w.colour.Triggered:Connect(function(p) if not near(p,w.colour) then return end if not owns(p,f.id) then note(p,"ЦВЕТ ЛУЧА ВЫБИРАЕТ ХОЗЯИН МАЯКА") return end local now=os.clock() if now-(w.t or -9)<.8 then return end w.t=now local n=#require(script.Parent:WaitForChild("Hamptons")).GLOW workspace:SetAttribute("NYDLight",(tonumber(workspace:GetAttribute("NYDLight")) or 1)%n+1) note(p,"ЛУЧ МАЯКА СМЕНИЛ ЦВЕТ  •  НОЧЬЮ ЕГО ВИДИТ ВЕСЬ ГОРОД") end)
            end
            if f.isle then -- R99: SOLITUDE: the cars stay on LUNA SHORE, between them and the house flies the air taxi
                local function fly(p,way,after) local S=c.copter and c.copter() if not S then return end if guests.isGuest(p) or not owns(p,f.id) then note(p,"АЭРОТАКСИ ИЗ ДОМА ТОЛЬКО ДЛЯ ХОЗЯИНА  •  СТОЯНКА У ПЛОЩАДКИ") return end if S.taxi(p,way,true,after) then guests.reset(p) end end
                rec.room.down.Triggered:Connect(function(p) local root=living(p) if p:GetAttribute("InApartment")==f.id and root and (root.Position-rec.room.down.Parent.Position).Magnitude<=12 then fly(p,"back",function(q) q:SetAttribute("InApartment",f.id) q:SetAttribute("InParking",f.id) walk(q,bayside(f.id)) end) end end)
                rec.park.toFlat.ActionText="Аэротакси на остров" rec.park.toFlat.ObjectText="SOLITUDE"
                rec.park.toFlat.Triggered:Connect(function(p) if p:GetAttribute("InParking")==f.id then fly(p,"there",function(q) q:SetAttribute("InApartment",f.id) walk(q,rec.room.byLift) end) end end)
                if rec.park.toRoof then rec.park.toRoof.ActionText="Выйти к вертолёту" rec.park.toRoof.ObjectText="Площадка терминала" end
                -- the island earns something every day: the berths are let. The safe is opened by the owner once in twenty hours
                rec.room.vault.Triggered:Connect(function(p)
                    local l=life(p) if p:GetAttribute("InApartment")~=f.id or not l then return end
                    if not owns(p,f.id) then note(p,"СЕЙФ ОТКРЫВАЕТ ТОЛЬКО ХОЗЯИН ОСТРОВА") return end
                    local t=os.time() local left=(tonumber(l.isle) or 0)+Estate.RENT.every-t
                    if left>0 then note(p,string.format("СЕЙФ ПУСТ  •  АРЕНДА ПРИЧАЛА ПРИДЁТ ЧЕРЕЗ %d Ч %02d МИН",math.floor(left/3600),math.floor(left%3600/60))) return end
                    l.isle=t Economy.add(p,Estate.RENT.sum,"isle") c.touch(p) note(p,"АРЕНДА ПРИЧАЛА  •  +"..money(Estate.RENT.sum))
                end)
                -- the glass towards the pool opens too
                local T=tools(rec.room.model) local inner=T.part(f.base*C(14.5,3.4,-20.4),1,1,1,0,nil,{alpha=1,ghost=true,soft=true}) local outer=T.part(f.base*C(14.5,3.4,-24.6),1,1,1,0,nil,{alpha=1,ghost=true,soft=true}) outer.Parent=rec.portal.door.Parent
                T.prompt(inner,"Выйти на террасу","Бассейн и пляж",{key=Enum.KeyCode.E,dist=8}).Triggered:Connect(function(p) if p:GetAttribute("InApartment")==f.id then away(p) walk(p,f.base*C(14.5,3.4,-28)) end end)
                T.prompt(outer,"Войти в дом",f.title,{key=Enum.KeyCode.E,dist=8}).Triggered:Connect(function(p)
                    local root=living(p) if not root or p:GetAttribute("OnFoot")~=true or (root.Position-outer.Position).Magnitude>12 or guests.isGuest(p) then return end
                    p:SetAttribute("InApartment",f.id) p:SetAttribute("InParking",false) walk(p,f.base*C(14.5,3.4,-17.6)*A(0,pi,0))
                end)
                local lastShow=-99
                rec.portal.show.Triggered:Connect(function(p)
                    if not owns(p,f.id) then note(p,"САЛЮТ ЗАПУСКАЕТ ХОЗЯИН ОСТРОВА") return end
                    if os.clock()-lastShow<60 then note(p,"МОРТИРЫ ЕЩЁ ОСТЫВАЮТ") return end
                    lastShow=os.clock() net:FireAllClients("salute",f.id)
                end)
            end
            rec.room.leave.Triggered:Connect(function(p) if p:GetAttribute("InApartment")==f.id or f.house and not f.walk and p:GetAttribute("OnFoot") then away(p) walk(p,f.door*C(0,3.6,-7)) end end)
            if not f.isle and not f.garage then rec.room.down.Triggered:Connect(function(p) -- R116: where the house has its own garage the lift brings cars (module Garage), nobody goes below
                if p:GetAttribute("InApartment")~=f.id then return end
                if guests.isGuest(p) or not owns(p,f.id) then note(p,"ПАРКИНГ ТОЛЬКО ДЛЯ ЖИТЕЛЕЙ  •  В ГОСТЯХ НЕДОСТУПЕН") return end
                local root=living(p) if not root or (root.Position-rec.room.down.Parent.Position).Magnitude>12 then return end
                guests.reset(p) p:SetAttribute("InParking",f.id) walk(p,bayside(f.id))
            end) end
            if not f.isle then rec.park.toFlat.Triggered:Connect(function(p) if p:GetAttribute("InParking")==f.id then p:SetAttribute("InParking",false) walk(p,rec.room.byLift) end end) end
            local function up(p) -- R72: to the helideck of this house
                local S=c.copter and c.copter() local spot=S and S.up(p,f.isle and p:GetAttribute("InParking") and "terminal" or f.id)
                if not spot then return end
                away(p) walk(p,spot)
            end
            if f.room and not rec.room.roof and rec.park.toRoof then rec.park.toRoof:Destroy() rec.park.toRoof=nil end
            if rec.room.roof then rec.room.roof.Triggered:Connect(function(p) if p:GetAttribute("InApartment")==f.id then up(p) end end) end
            if f.house and not f.walk then for _,q in ipairs({rec.room.roof or false,rec.park.toRoof or false}) do if q then q.ActionText="Выйти к вертолёту" q.ObjectText="Площадка в саду" end end end
            if rec.park.toRoof then rec.park.toRoof.Triggered:Connect(function(p) if p:GetAttribute("InParking")==f.id then up(p) end end) end
            rec.park.toStreet.Triggered:Connect(function(p) if p:GetAttribute("InParking")==f.id then away(p) walk(p,f.isle and f.gate*C(13,3.6,-6) or f.door*C(0,3.6,-7)) end end)
        end)
        if not ok then warn("[NYD] house "..f.id..": "..tostring(err)) end
    end
    task.spawn(function()
        loadKit()
        for _,f in ipairs(R.flats) do
            local rec=flats[f.id]
            if rec then local ok,err=pcall(rec.room.furnish) if not ok then warn("[NYD] furniture "..f.id..": "..tostring(err)) end rec.room.model:SetAttribute("Furnished",true) task.wait() end
        end
        for _,d in ipairs(R.dealers) do
            local ok,err=pcall(function()
                if d.open then Yard.build(R,Motors,d,Estate,Show,tools,c.Market) else buildHall(R,Motors,d,c.auction) end
            end)
            if not ok then warn("[NYD] dealer "..d.id..": "..tostring(err)) end
            task.wait()
        end
        print("[NYD] homes and dealers are open")
    end)
    E.flats=flats
    return E
end

-- ===================================================================== client
function Estate.client(c)
    local G,R,ui,player,input,street,Motors,flow=c.G,c.R,c.ui,c.player,c.input,c.street,c.Motors,c.flow
    local palette=c.palette
    local net=c.net
    local Http=game:GetService("HttpService")
    local E={}
    local function read(name) local ok,t=pcall(function() return Http:JSONDecode(player:GetAttribute(name) or "{}") end) return ok and type(t)=="table" and t or {} end
    function E.look(id) local lent=G.loanOf and G.loanOf(player,id) if lent and lent.paint then return lent.paint,lent.rims or 1 end local t=read("Paints")[id] local _,m for _,q in ipairs(Motors) do if q.id==id then m=q break end end return m and m.fixedLivery and m.color or t and t[1] or m and m.color or 1,t and t[2] or 1 end
    local gates={}
    for _,f in ipairs(R.flats) do local gate=Estate.gate(f) local p,yaw=Estate.curb(R,gate,f) gates[#gates+1]={f=f,p=p,yaw=yaw} end
    E.gates=gates
    local function owned(id) local s=player:GetAttribute("Owned") or "" return string.find(s,'"'..id..'"',1,true)~=nil end
    -- ---------- a short black veil over every change of place
    local gui=Instance.new("ScreenGui") gui.Name="NYDEstate" gui.IgnoreGuiInset=true gui.ResetOnSpawn=false gui.DisplayOrder=90
    gui.Parent=player:WaitForChild("PlayerGui")
    local veil=Instance.new("Frame") veil.Size=UDim2.fromScale(1,1) veil.BackgroundColor3=Color3.fromRGB(6,8,11) veil.BorderSizePixel=0 veil.BackgroundTransparency=1 veil.Parent=gui
    local veilText=Instance.new("TextLabel") veilText.AnchorPoint=Vector2.new(.5,.5) veilText.Position=UDim2.fromScale(.5,.5) veilText.Size=UDim2.new(.9,0,.72,0) veilText.TextWrapped=true veilText.LineHeight=1.5 veilText.BackgroundTransparency=1
    veilText.Font=Enum.Font.GothamBold veilText.TextSize=20 veilText.TextColor3=Color3.fromRGB(225,232,240) veilText.TextTransparency=1 veilText.Text="" veilText.Parent=veil
    local veilTo,veilNow,veilAt=0,0,0
    function E.veil(on,text,hold) veilTo=on and 1 or 0 veilAt=os.clock()+(hold or 12) if on then veilNow=1 veilText.Text=text or "" veil.BackgroundTransparency=0 veilText.TextTransparency=0 end end
    -- Lightweight, non-blocking consent card. It never opens a full-screen menu or changes camera/input.
    local invite,permit,visitRoute,previousRoute,previousManual
    E.guestState={pending=0,active=0,notice=""}
    E.showcaseState={rows={}}
    local showSeq,showNext,showTimes,showKey=0,0,{},""
    function E.showcaseClear()
        E.showcaseTarget=nil E.showcaseState={rows={}} showKey="" showNext=0 showSeq+=1
    end
    function E.showcaseAsk(op,uid,automatic)
        local now=os.clock()
        if automatic and now<showNext then return end
        if now<(showTimes[op] or 0) then
            if automatic then showNext=showTimes[op] end
            return
        end
        showTimes[op]=now+((op=="list" or op=="inspect") and .65 or .4)
        if op=="inspect" then E.showcaseTarget=uid else E.showcaseTarget=nil end
        showSeq+=1 showNext=now+3
        net:FireServer("showcase",op,uid,showSeq)
    end
    function E.showcaseRefresh()
        local target=E.showcaseTarget
        E.showcaseAsk(target and "inspect" or "list",target,true)
    end
    function E.showcaseBack()
        E.showcaseTarget=nil E.showcaseState.detail=nil showKey="" showNext=0 showSeq+=1
        if G.career and G.career.showcaseRefresh then G.career.showcaseRefresh() end
        E.showcaseRefresh()
    end
    local function showcaseEvent(a)
        if type(a)~="table" or a.seq~=showSeq or type(a.state)~="table" then return end
        local st=a.state
        if E.showcaseTarget and not st.detail then E.showcaseTarget=nil end
        local key=Http:JSONEncode(st)
        E.showcaseState=st
        if key~=showKey then showKey=key if G.career and G.career.showcaseRefresh then G.career.showcaseRefresh() end end
    end
    local cardGui=Instance.new("ScreenGui") cardGui.Name="NYDGuestInvitation" cardGui.ResetOnSpawn=false cardGui.IgnoreGuiInset=false cardGui.DisplayOrder=122 cardGui.Enabled=false cardGui.Parent=player:WaitForChild("PlayerGui")
    local card=Instance.new("Frame") card.Name="GuestConsent" card.AnchorPoint=Vector2.new(.5,0) card.Position=UDim2.fromScale(.5,.025) card.Size=UDim2.new(.92,0,0,146) card.BackgroundColor3=hex(0x151C25) card.BorderSizePixel=0 card.Active=true card.Parent=cardGui
    local maxSize=Instance.new("UISizeConstraint") maxSize.MaxSize=Vector2.new(440,146) maxSize.Parent=card
    local round=Instance.new("UICorner") round.CornerRadius=UDim.new(0,12) round.Parent=card
    local function label(name,y,h,size,color)
        local l=Instance.new("TextLabel") l.Name=name l.BackgroundTransparency=1 l.Position=UDim2.new(.035,0,0,y) l.Size=UDim2.new(.93,0,0,h) l.Font=Enum.Font.GothamMedium l.TextSize=size l.TextColor3=hex(color) l.TextWrapped=true l.Parent=card return l
    end
    local title=label("GuestTitle",6,27,16,0xF5E9CE) local body=label("GuestBody",36,57,12,0xD5DCE5)
    local function action(name,text,x,color,fg)
        local b=Instance.new("TextButton") b.Name=name b.Text=text b.Font=Enum.Font.GothamBold b.TextSize=14 b.TextColor3=hex(fg) b.BackgroundColor3=hex(color) b.BorderSizePixel=0 b.Position=UDim2.new(x,0,0,97) b.Size=UDim2.new(.45,0,0,44) b.Parent=card
        local r=Instance.new("UICorner") r.CornerRadius=UDim.new(0,8) r.Parent=b return b
    end
    local accept=action("GuestAccept","ПРИНЯТЬ",.035,0xD6B05E,0x10141A)
    local decline=action("GuestDecline","ОТКЛОНИТЬ",.515,0x293547,0xF5F7FA)
    local inviteTapAt=0
    local function hideInvitation() invite=nil inviteTapAt=0 cardGui.Enabled=false end
    local function replyInvite(op)
        local now=os.clock()
        if invite and now>=inviteTapAt then
            inviteTapAt=now+.35
            -- Keep the card until the server confirms the permit/decline/expiry. A delayed or
            -- throttled reply must not silently remove the player's only consent control.
            net:FireServer(op,invite.token)
        end
    end
    function E.guestAcceptTap() replyInvite("guestAccept") end
    function E.guestDeclineTap() replyInvite("guestDecline") end
    accept.Activated:Connect(E.guestAcceptTap) decline.Activated:Connect(E.guestDeclineTap)
    local function guestFlat(id) for _,f in ipairs(R.flats) do if f.id==id and not f.house then return f end end end
    function E.guestCanInvite()
        local id=player:GetAttribute("Home")
        return guestFlat(id)~=nil and owned(id) and player:GetAttribute("OnFoot")==true and player:GetAttribute("InApartment")==id
            and not player:GetAttribute("InParking") and not player:GetAttribute("Studio") and not player:GetAttribute("GuestVisit") and (player:GetAttribute("Wanted") or 0)==0
    end
    function E.guestInvite(uid) if E.guestCanInvite() then net:FireServer("guestInvite",uid) end end
    function E.guestEndHost() net:FireServer("guestEndHost") end
    function E.guestLeave() net:FireServer("guestLeave") end
    function E.guestPermit() return permit end
    function E.guestNodes() return {gui=cardGui,card=card,accept=accept,decline=decline,title=title,body=body} end
    local function releaseRoute()
        local L=G.life
        if L and visitRoute then
            if L.nav==visitRoute then L.go(previousRoute,previousManual)
            elseif L.jobPrevious==visitRoute then L.jobPrevious,L.jobManual=previousRoute,previousManual end
        end
        visitRoute,previousRoute,previousManual=nil,nil,nil
    end
    local function guestNotice(text)
        E.guestState.notice=text or "" ui:message(E.guestState.notice,3,c.now())
    end
    local function guestEvent(op,a)
        if op=="guestInvitation" and type(a)=="table" and a.expires>workspace:GetServerTimeNow() then
            invite=a inviteTapAt=0 title.Text="ПРИГЛАШЕНИЕ В ГОСТИ"
            body.Text=(a.name or "Игрок").."  •  "..(a.title or "Квартира").."\nПринять = маршрут к двери. Если хозяин уйдёт, визит закончится у входа."
            cardGui.Enabled=true
        elseif op=="guestPermit" and type(a)=="table" then
            hideInvitation() permit=a releaseRoute()
            local f=guestFlat(a.home) local L=G.life
            if f and L and not (L.job and L.job.phase=="ride") then
                previousRoute,previousManual=L.nav,L.manual
                visitRoute={kind="guest",icon="🏠",name="В ГОСТИ: "..f.title,p=f.door.Position}
                L.go(visitRoute,true)
            end
            guestNotice("ПРИГЛАШЕНИЕ ПРИНЯТО  •  ВОЙДИТЕ ЧЕРЕЗ ДВЕРЬ")
        elseif op=="guestActive" then hideInvitation() permit=nil releaseRoute() guestNotice("ВЫ В ГОСТЯХ  •  ВЫХОД ЧЕРЕЗ ДВЕРЬ")
        elseif op=="guestEnded" and type(a)=="table" then
            if invite and invite.token==a.token then hideInvitation() end
            if permit and permit.token==a.token then permit=nil releaseRoute() end
            guestNotice(a.reason or "ВИЗИТ ЗАВЕРШЁН")
        elseif op=="guestHostState" and type(a)=="table" then E.guestState.pending=a.pending or 0 E.guestState.active=a.active or 0
        elseif op=="guestNotice" and type(a)=="string" then guestNotice(a) else return end
        if G.career and G.career.guestRefresh then G.career.guestRefresh() end
    end
    -- ---------- "you may drive in here"
    function E.offer(x,z,y)
        if player:GetAttribute("OnFoot") or G.limbo then return end
        if G.walkin then local text,fn=G.walkin.offer(x,y or 0,z) if text then return text,fn end end -- R109
        for _,g in ipairs(gates) do
            if not g.f.garage and (g.p.X-x)^2+(g.p.Z-z)^2<(g.f.house and 17 or 26)^2 then
                if owned(g.f.id) or g.f.price==0 then return "🅿  В ПАРКИНГ  •  "..g.f.title,function() E.veil(true,"ПАРКИНГ") task.delay(4,function() E.veil(false) end) net:FireServer("park",g.f.id) end end
                return "🅿  ПАРКИНГ ТОЛЬКО ДЛЯ ЖИТЕЛЕЙ "..g.f.title
            end
        end
    end
    function E.homeGate() local id=player:GetAttribute("Home") or "studio" for _,g in ipairs(gates) do if g.f.id==id then return g end end return gates[1] end
    -- the button in the car: first the way home, a second press takes you there at once
    local pressed=0
    function E.home()
        if G.life and G.life.job and G.life.job.phase=="ride" then
            pressed=0 ui:message("СНАЧАЛА ЗАВЕРШИТЕ ИЛИ ОТМЕНИТЕ ЗАКАЗ",3,c.now()) return
        end
        if (player:GetAttribute("Wanted") or 0)>0 then E.homeGate() ui:message("С ПОГОНЕЙ ДОМОЙ ТОЛЬКО СВОИМ ХОДОМ  •  ДОРОГА К ПАРКИНГУ НА КАРТЕ",3.4,c.now()) return end
        if G.life and (G.life.race or G.life.hot) then ui:message(G.life.race and "СНАЧАЛА ЗАКОНЧИТЕ ГОНКУ" or "УГНАННУЮ МАШИНУ В ПАРКИНГ НЕ ПУСТЯТ",2.4,c.now()) return end
        local g=E.homeGate()
        if os.clock()-pressed<5 then pressed=0 E.veil(true,g.f.title) task.delay(5,function() E.veil(false) end) net:FireServer("home") return end
        pressed=os.clock()
        if G.life then G.life.go({kind="home",icon="🏠",name=g.f.title,p=g.p},true) end
        ui:message("МАРШРУТ ДОМОЙ  •  ЕЩЁ РАЗ — СРАЗУ ДОМОЙ",3,c.now())
    end
    -- ---------- the cars on show
    local shown={} -- key → {m,cf,spin,a,holder}
    local function drop(key,slowly) local s=shown[key] if s then if s.m then if slowly then G.raze(s.m) else s.m:Destroy() end end if s.holder then s.holder:Destroy() end shown[key]=nil end end
    E.shown=shown
    -- R64: one unparented showroom/parking build at a time. Never use the traffic pool's
    -- global slice clock: both background workers may be active concurrently.
    local pending,desired,budget=nil,{},0
    local retry={} local villa_
    local stats={started=0,completed=0,canceled=0,promoted=0,slices=0,failed=0,maxPromotions=0}
    E.previewStats=stats
    local function wornKey(mods)
        local keys={} for k,v in pairs(mods or {}) do keys[#keys+1]=k..":"..tostring(v) end
        table.sort(keys) return table.concat(keys,",")
    end
    local function same(a,b)
        return a~=nil and b~=nil and a.i==b.i and a.cf==b.cf and a.mine==b.mine and a.paint==b.paint and a.worn==b.worn
    end
    local function configMatches(r)
        return r.quality==G.quality and r.soft==G.softBody and r.variants==G.carVariants and r.carbon==G.carbonVariants
    end
    local function wantAppearance(w)
        local motor=Motors[w.i]
        local mods=w.mods or w.mine and G.works and G.works.mine(motor.id) or nil
        local paint=w.paint or w.mine and (E.look(motor.id)) or motor.color or 1
        return {i=w.i,cf=w.cf,spin=w.spin,mine=w.mine,paint=paint,mods=mods,worn=wornKey(mods)}
    end
    local function cancelPending()
        local r=pending if not r then return end
        if not r.canceled then r.canceled=true stats.canceled+=1 end
        if r.ready then
            if r.model then r.model:Destroy() end
            pending=nil
        end
    end
    local function updateDesired(want)
        local target={}
        for key,w in pairs(want) do if Motors.sourceReady(Motors[w.i]) then target[key]=wantAppearance(w) end end
        for key,r in pairs(retry) do if not same(r,target[key]) then retry[key]=nil end end
        for key,s in pairs(shown) do
            local w=target[key]
            if not w or s.i~=w.i or s.cf~=w.cf or s.mine~=w.mine then drop(key,not w) -- R119: a row of cars that is left goes piece by piece
            else s.spin=w.spin end -- keep the same visible car/holder while a new paint or tune is prepared
        end
        desired=target
        if pending and (not same(pending,desired[pending.key]) or not configMatches(pending)) then cancelPending() end
    end
    local function startBuild(key,w)
        if pending or budget<=0 or not G.trafficModel3 or not Motors.sourceReady(Motors[w.i]) then return end
        local r={key=key,i=w.i,cf=w.cf,mine=w.mine,paint=w.paint,worn=w.worn,mods=w.mods,
            quality=G.quality,soft=G.softBody,variants=G.carVariants,carbon=G.carbonVariants}
        pending=r budget-=1 stats.started+=1
        -- Deferred, rather than spawn, so even the first mesh cannot block this E.tick.
        task.defer(function()
            if r.canceled or pending~=r then if pending==r then pending=nil end return end
            local t=os.clock()
            local function slice()
                if pending==r and not configMatches(r) then cancelPending() end
                if r.canceled or pending~=r then return false end
                if os.clock()-t>.002 then stats.slices+=1 task.wait() t=os.clock() end
                if pending==r and not configMatches(r) then cancelPending() end
                return not r.canceled and pending==r
            end
            local ok,m=pcall(G.trafficModel3,Motors[r.i].asset.."_v3",palette[r.paint] or 0xDDDDDD,false,r.mods,slice)
            if r.canceled or pending~=r then
                if ok and m then m:Destroy() end
                if pending==r then pending=nil end
                return
            end
            if ok and m then G.indoorGlass(m) r.model=m stats.completed+=1 else
                stats.failed+=1
                if not ok and not stats.warned then stats.warned=true warn("[NYD] Estate preview builder:",m) end
            end
            r.ready=true
        end)
    end
    function E.garage() -- own cars, the dearest first
        local list={}
        for i,m in ipairs(Motors) do if not m.hidden and not m.street and Motors.sourceReady(m) and (m.owned or (m.price or 0)==0) then list[#list+1]=i end end
        table.sort(list,function(a,b) return (Motors[a].price or 0)>(Motors[b].price or 0) end)
        return list
    end
    local function prompts(s,cf,i)
        local h=Instance.new("Part") h.Name="NYDMyCar" h.Anchored=true h.CanCollide=false h.CanTouch=false h.CanQuery=false h.Transparency=1 h.Size=V(1,1,1) h.CFrame=cf*C(0,3,-10.4) h.Parent=workspace
        local m=Motors[i]
        local name=(m.title or m.name).." "..(m.series or "")
        local function pr(action,key,off,fn)
            local q=Instance.new("ProximityPrompt") q.ActionText=action q.ObjectText=name q.HoldDuration=.2 q.Style=Enum.ProximityPromptStyle.Custom q.MaxActivationDistance=7 q.RequiresLineOfSight=false q.KeyboardKeyCode=key q.UIOffset=off q.Parent=h
            q.Triggered:Connect(fn)
        end
        pr("Выехать",Enum.KeyCode.E,Vector2.new(0,-38),function() E.veil(true,name) task.delay(5,function() E.veil(false) end) net:FireServer("drive",m.id) end)
        pr("Тюнинг",Enum.KeyCode.F,Vector2.new(0,38),function() E.veil(true,"СТУДИЯ") task.delay(4,function() E.veil(false) end) net:FireServer("tune",m.id) end)
        -- solid for the visitor
        local d=Instance.new("Part") d.Anchored=true d.CanCollide=true d.CanQuery=false d.CanTouch=false d.Transparency=1 d.Size=V(7,4.4,17) d.CFrame=cf*C(0,2.2,0) d.Parent=h
        local bb=Instance.new("BillboardGui") bb.Size=UDim2.fromOffset(200,40) bb.StudsOffset=V(0,5.2,0) bb.MaxDistance=20 bb.LightInfluence=0 bb.Parent=h
        local t=Instance.new("TextLabel") t.Size=UDim2.fromScale(1,1) t.BackgroundTransparency=1 t.Font=Enum.Font.GothamBlack t.TextSize=17 t.TextColor3=Color3.new(1,1,1) t.TextStrokeTransparency=.5 t.Text=name.."\n"..m.top.." км/ч" t.Parent=bb
        s.holder=h
    end
    function E.plate(cf) -- R116: the opening of the car lift: a dark shaft with a striped edge, for as long as the car comes up
        local fo=Instance.new("Folder") fo.Name="NYDCarLift" fo.Parent=workspace local function p(x,z,w_,d,color,mat) local q=Instance.new("Part") q.Anchored=true q.CanCollide=false q.CanTouch=false q.CanQuery=false q.Size=V(w_,.08,d) q.CFrame=cf*C(x,.05,z) q.Color=G.color(color) q.Material=mat q.Parent=fo end
        p(0,0,9,19,0x07090C,M.SmoothPlastic) for _,s in ipairs({-1,1}) do for i=-4,4 do p(s*4.7,i*2.1,.5,1.05,0xFFB03A,M.Neon) end p(0,s*9.7,9.9,.5,0xFFB03A,M.Neon) end task.delay(1.9,function() fo:Destroy() end)
    end
    function E.beachBays() if not villa_ or not villa_.at then return end local t={} for _,s in ipairs(Villa.spots) do t[#t+1]=(villa_.f.base*C(s.x,s.y,s.z)).Position end return {own=owned("beach"),at=villa_.at,list=t} end
    local function promote(r,w)
        if not r.model or not same(r,w) or not Motors.sourceReady(Motors[r.i]) or not configMatches(r) then
            if r.model then r.model:Destroy() end
            if same(r,w) and configMatches(r) then r.retryAt=os.clock()+2 retry[r.key]=r end -- one failed/unavailable legacy kit cannot starve the rest
            return false
        end
        local key=r.key retry[key]=nil
        local m=r.model
        local at=w.cf*CFrame.new(0,m:GetAttribute("Raise") or 0,0) -- R148: on big wheels. R159: the place itself stays what it was: a lifted car was taken for another one, thrown away and built again twice a second
        m:PivotTo(at)
        drop(key)
        local s={m=m,i=w.i,at=at,cf=w.cf,spin=w.spin,a=0,paint=w.paint,worn=w.worn,mine=w.mine}
        shown[key]=s m.Parent=workspace
        do local home,k if key:sub(1,3)=="bay" then home,k=player:GetAttribute("InParking"),key:sub(4) elseif key:sub(1,6)=="villa_" then home,k=key:match("^villa_(%a+)(%d+)$") elseif key:sub(1,5)=="villa" then home,k="beach",key:sub(6) end if home and G.garage and G.garage.rising(home,k) then G.garage.fresh[home..k]=nil s.rise=0 m:PivotTo(at*C(0,-7,0)) E.plate(w.cf) end end -- R116
        if key:sub(1,3)=="bay" or key:sub(1,5)=="villa" then prompts(s,w.cf,w.i) end
        stats.promoted+=1
        return true
    end
    local villa={slide=0} villa_=villa -- the beach house: its gate, its garage
    local big={} -- models that are taken out of the picture while nobody can see them
    local halls={}
    task.spawn(function()
        for _,d in ipairs(R.dealers) do
            local model=workspace:WaitForChild("NYDHall_"..d.id,90)
            if model then
                local t0=os.clock()
                while #model:GetDescendants()<(model:GetAttribute("Parts") or 1) and os.clock()-t0<20 do task.wait(.2) end
                local hall={model=model,at=model:GetPivot().Position,cars={},open=d.open}
                hall.at=Estate.frame(R,d).Position
                for _,p in ipairs(model:GetDescendants()) do
                    if p:IsA("BasePart") then
                        local car=p:GetAttribute("Car")
                        if car then hall.cars[#hall.cars+1]={i=car,out=p:GetAttribute("Out")==true,cf=p.CFrame+V(0,.06,0),key=d.id..#hall.cars,order=#hall.cars+1,auction=Motors[car] and Motors[car].auctionOnly==true and not Motors[car].robux} end
                        -- the hall stands in the car's world too: walls, stands, planters
                        if R.space and (p.CanCollide or p:GetAttribute("CarOnly")) then
                            if p:IsA("Part") and p.Shape==Enum.PartType.Cylinder then
                                if p.Size.X<1.4 and p.Size.X>.5 and p.Size.Y>15 then R.space.add(C(p.Position),V(p.Size.Y*.74,p.Size.X+1.2,p.Size.Y*.74),M.Concrete) end
                            else R.space.add(p.CFrame,p.Size,M.Concrete) end
                        end
                    end
                end
                -- The reused outdoor auction podium must remain within the existing low-quality car count.
                table.sort(hall.cars,function(a,b) if a.auction~=b.auction then return a.auction end return a.order<b.order end)
                halls[#halls+1]=hall
                big[#big+1]={m=model,kind="hall",id=d.id,at=hall.at,on=true}
            end
        end
    end)
    E.halls=halls
    local function wanted()
        local want={}
        local _,root=c.character()
        local pos=street.on and root and root.Position or V(c.car().x,0,c.car().z)
        local room=player:GetAttribute("InApartment")
        local park=player:GetAttribute("InParking")
        local budget=({5,8,12,18})[G.quality] or 12
        if park and street.on then
            for _,f in ipairs(R.flats) do
                if f.id==park then
                    local tier=Estate.tier[f.id] or 1
                    local list=E.garage()
                    local all={}
                    for k,i in pairs(G.garage and G.garage.arrange(f.id,16,list) or list) do if k<=16 then local cf=Estate.room(f)*Estate.bay(k)*C(0,Estate.PARK[tier].rise+.02,0) all[#all+1]={key="bay"..k,i=i,cf=cf,mine=true,d=(cf.Position-pos).Magnitude-(shown["bay"..k] and 60 or 0)} end end -- R159: what stands stays standing: cars no longer change places with every step
                    table.sort(all,function(a,b) return a.d<b.d end)
                    for k,w in ipairs(all) do if k<=(G.quality<=1 and 10 or 16) then want[w.key]=w end end
                end
            end
        elseif room and street.on then
            for _,f in ipairs(R.flats) do
                local spots=not player:GetAttribute("GuestVisit") and f.id==room and Estate.CAR_SPOTS[f.id]
                if spots and (not f.house or f.walk) then
                    local list=E.garage()
                    for k,s in ipairs(spots) do local i=list[(k-1)%math.max(1,#list)+1] if i and (k<=#list) then want["sky"..k]={i=i,cf=f.base*C(s.x,.64,s.z)*A(0,.6+k,0),spin=true,mine=true} end end
                end
            end
        else
            for _,h in ipairs(halls) do
                local d=V(h.at.X-pos.X,0,h.at.Z-pos.Z).Magnitude
                if d<(G.quality<=2 and 170 or 300) then -- in the hall: the whole row, the nearest first; from the street what the quality allows
                    local list={} for _,s in ipairs(h.cars) do list[#list+1]={s=s,d=s.auction and 0 or (s.out and d<62) and 1e4 or (s.cf.Position-pos).Magnitude-(shown[s.key] and 25 or 0)} end table.sort(list,function(a,b) return a.d<b.d end)
                    local used=0 for k,q in ipairs(list) do if k<=(d<62 and math.max(budget,G.quality<=1 and 8 or Show.MOST) or budget) then want[q.s.key]={i=q.s.i,cf=q.s.cf} used+=1 end end
                    -- R90: cars of the players on the yard, nearest first, one or two less on weak devices
                    if h.open and G.market then local own={} for _,s in ipairs(G.market.stands()) do own[#own+1]={s=s,d=(s.cf.Position-pos).Magnitude} end table.sort(own,function(a,b) return a.d<b.d end) for k,q in ipairs(own) do if k<=(G.quality<=1 and 3 or 6) then want[q.s.key]={i=q.s.i,cf=q.s.cf,paint=q.s.paint,mods=q.s.mods} end end end
                end
            end
        end
        -- the open garage of the beach house: the owner's two best cars, two show cars for everybody else
        if villa.at and not park and (villa.at-pos).Magnitude<(G.quality<=2 and 230 or 420) then
            local mine=owned("beach")
            local list=mine and E.garage() or villa.demo
            if not list then list={} for _,id in ipairs({"spectra","serafina"}) do for i,m in ipairs(Motors) do if m.id==id then list[#list+1]=i end end end villa.demo=list end
            if mine and G.garage then list=G.garage.arrange("beach",#Villa.spots,list) end
            for k,s in ipairs(Villa.spots) do if list[k] then want[(mine and "villa" or "guest")..k]={i=list[k],cf=villa.f.base*C(s.x,s.y+.1,s.z)*A(0,s.a,0),mine=mine} end end
        end
        if G.walkin and not park then G.walkin.cars(want,pos,E.garage()) end -- R109
        return want
    end
    -- ---------- what nobody can see is not drawn: car parks under the streets, flats and halls far away
    -- R119: to bring a house with its rooms (thousands of parts) into the world or out of it costs 5 to 15 ms; driving along the hills
    -- several changed places in one frame. Now one in a frame, the room and the car park one stands in at once.
    -- A big one is taken out of the world (or brought back) in handfuls: its parts wait in a folder outside the world for the moment in
    -- which the model itself is hung in or out, that alone is quick.
    local moreSight,movers=false,{}
    local hold=Instance.new("Folder") hold.Name="NYDHold"
    local function houseStep(b,till)
        local w=b.work if not w then return true end
        while true do
            w.i+=1 local q=w.list[w.i]
            if w.phase==1 then
                if q then if q[1].Parent==q[2] then q[1].Parent=hold else q[2]=nil end
                else b.m.Parent=w.want and (b.home or workspace) or nil w.phase,w.i=2,0 end
            elseif q then if q[2] and q[1].Parent==hold then q[1].Parent=q[2] end
            else b.work=nil local k=table.find(movers,b) if k then table.remove(movers,k) end return true end
            if w.i%6==0 and os.clock()>till then return false end
        end
    end
    local function houseMove(b,want,now)
        local w=b.work if w then if w.want==want then if now then houseStep(b,1e12) end return end houseStep(b,1e12) end
        local list,fit={},{} if not now then for _,p in ipairs(b.m:GetDescendants()) do if p:IsA("BasePart") and p.Anchored then local o=p.Parent local ok=fit[o] if ok==nil then ok=(o:IsA("Model") or o:IsA("Folder")) and not o:FindFirstChildOfClass("Humanoid") fit[o]=ok end if ok then list[#list+1]={p,o} end end end end
        if #list<120 then b.m.Parent=want and (b.home or workspace) or nil return end
        b.work={list=list,want=want,phase=1,i=0} movers[#movers+1]=b
    end
    E.house={step=houseStep,move=houseMove}
    local function sight(only)
        local nextB,nextS moreSight=false
        local _,root=c.character()
        local pos=street.on and root and root.Position or V(c.car().x,c.car().y or 0,c.car().z)
        local room,park=player:GetAttribute("InApartment"),player:GetAttribute("InParking")
        local far=G.quality<=2 and 620 or 1000
        for _,b in ipairs(big) do
            local must=b.kind=="park" and park==b.id or b.kind=="room" and room==b.id
            local want=E.keep or must or b.kind~="park" and (b.at-pos).Magnitude<(b.most and (G.quality<=2 and .62 or 1)*b.most or far+(b.far or 0))+(b.on and (b.most and 25 or 60) or 0)
            if want~=b.on and (must or not only) then if must or E.keep then local t0=os.clock() b.on=want houseMove(b,want,true) G.tally("house",os.clock()-t0) else moreSight=true local s=(b.at-pos).Magnitude+(want and 0 or 1e6) if not nextS or s<nextS then nextB,nextS=b,s end end elseif must and b.work then houseStep(b,1e12) end local gone=not b.on or b.work~=nil if b.kind=="outer" and G.farHouse then G.farHouse(b.id,gone) elseif b.most and G.walkin then G.walkin.dim(b.id,gone) end
        end
        if nextB and not movers[1] then -- the nearest one that is to appear goes first, then those that are to go
            local t0=os.clock() nextB.on=not nextB.on houseMove(nextB,nextB.on) G.tally("house",os.clock()-t0)
        end
    end
    E.sight=sight
    -- the beach house stands in the cars' world: ground, walls, fence, and a gate that opens for the owner
    local function gateState()
        if not villa.block then return end
        local mine=owned("beach")
        if villa.mine==mine then return end
        villa.mine=mine
        villa.block.CanCollide=not mine
        if R.space then if mine then R.space.clear(villa.list or {}) villa.list=nil else villa.list={} R.space.add(villa.block.CFrame,villa.block.Size,M.Concrete,nil,villa.list) end end
    end
    task.spawn(function()
        local f for _,q in ipairs(R.flats) do if q.house and not q.walk then f=q end end
        local model=f and workspace:WaitForChild("NYDApartment_"..f.id,90)
        if not model then return end
        local t0=os.clock()
        while not model:GetAttribute("Furnished") and os.clock()-t0<60 do task.wait(.5) end
        task.wait(.5)
        for _,p in ipairs(model:GetDescendants()) do if p:IsA("BasePart") and p:GetAttribute("Drive") and R.space then R.space.add(p.CFrame,p.Size,p.Material==M.Grass and M.Grass or M.Concrete) end end
        local gate=model:FindFirstChild("Gate")
        villa.parts={} if gate then for _,p in ipairs(gate:GetChildren()) do if p:IsA("BasePart") then villa.parts[#villa.parts+1]={p,p.CFrame} end end end
        villa.f=f villa.at=f.mid.Position villa.block=model:FindFirstChild("GateBlock",true) villa.gate=villa.block and villa.block.Position
        gateState()
    end)
    E.villa=villa
    task.spawn(function() -- R92: cars do not drive through the houses with gardens, nor through the camps of the districts
        local function solid(m) if m then for _,p in ipairs(m:GetDescendants()) do if p:IsA("BasePart") and p.Name=="Solid" and p.CanCollide and R.space then local top=p.Position.Y+p.Size.Y/2 if top>1.6 and p.Position.Y-p.Size.Y/2<9 then R.space.add(p.CFrame,p.Size,M.Concrete) end end end end end
        for _,f in ipairs(R.flats) do if f.villa and not f.isle or f.outer=="house_salt" or f.outer=="deco_pelican" then local m=workspace:WaitForChild("NYDPortal_"..f.id,60) local r=m and m:WaitForChild("Room_"..f.outer,30) if r then task.wait(1) solid(r) end end end
        local turf=workspace:WaitForChild("NYDTurf",60) if turf then task.wait(2) for _,m in ipairs(turf:GetDescendants()) do if m:IsA("Model") and m.Name=="Room_camp" then solid(m) end end end
    end)
    task.spawn(function()
        for _,f in ipairs(R.flats) do task.spawn(function() -- all at once: a phone should not draw the rooms of far homes for the first minute
            local room=workspace:WaitForChild("NYDApartment_"..f.id,60)
            local t0=os.clock()
            while room and not room:GetAttribute("Furnished") and os.clock()-t0<40 do task.wait(.5) end
            task.wait(1)
            if room then big[#big+1]={m=room,kind="room",id=f.id,at=(f.house and f.mid or f.base).Position,far=(f.house or f.villa) and 500 or 0,most=f.walk and (f.trust and 380 or 330) or nil,on=true} end
            if f.outer and (not f.villa or f.isle or f.bay) then local m=workspace:WaitForChild("NYDPortal_"..f.id,20) local h=m and m:WaitForChild("Room_"..f.outer,20) if h then big[#big+1]={m=h,home=m,kind="outer",id=f.id,at=V(f.mid.Position.X,f.walk and f.y or 0,f.mid.Position.Z),far=f.isle and 420 or f.bay and 260 or 160,on=true} end end -- R99: from afar a few boxes stand for it (module LunaPark)
            local park=workspace:WaitForChild("NYDParking_"..f.id,20)
            if park then big[#big+1]={m=park,kind="park",id=f.id,at=Estate.room(f).Position,on=true} end
        end) end
    end)
    local nextLook,refresh=0,true
    for _,name in ipairs({"InParking","InApartment","Owned","Paints","Mods","NYDOwnDriving","NoCar"}) do player:GetAttributeChangedSignal(name):Connect(function() sight(true) refresh=true end) end
    -- R136: after an arrest an iPhone on a slow line woke up below its own flat: the room was still coming into the world when the server
    -- let go of the feet; he stepped off a ledge ninety metres up and paid for it. Now the device holds him until the room is there,
    -- and whoever is under the floor of the room he is in is put back inside.
    local held
    function E.floor(now)
        local id=player:GetAttribute("InApartment") local _,root=c.character()
        if type(id)~="string" or not street.on or not root or player:GetAttribute("InParking") then if held and held.Parent then held.Anchored=false end held=nil return end
        -- R143: not in the homes one walks into: their floor is the ground of the street, the lowest big piece of the room was its ceiling, so he
        -- was put back on the threshold in every frame and could neither go through the house nor out of it
        if E.walkIn==nil then E.walkIn={} for _,f in ipairs(R.flats) do if f.walk then E.walkIn[f.id]=true end end end
        if E.walkIn[id] then if held and held.Parent then held.Anchored=false end held=nil return end
        local b for _,q in ipairs(big) do if q.kind=="room" and q.id==id then b=q break end end
        if not b then return end
        local inside=b.m:GetAttribute("Inside") if typeof(inside)~="CFrame" then return end
        if not b.on or b.work or not b.m.Parent then
            if (root.Position-inside.Position).Magnitude<140 and not root.Anchored then root.Anchored=true held=root root.CFrame=inside end
            return
        end
        if held then if held==root then root.AssemblyLinearVelocity=Vector3.zero root.Anchored=false end held=nil end
        if not b.low then local low=1e9 for _,p in ipairs(b.m:GetDescendants()) do if p:IsA("BasePart") and p.CanCollide and p.Size.X*p.Size.Z>70 then low=math.min(low,p.Position.Y-p.Size.Y/2) end end b.low=low end
        local d=root.Position-inside.Position
        if root.Position.Y<b.low-.5 and d.X*d.X+d.Z*d.Z<150^2 then root.CFrame=inside root.AssemblyLinearVelocity=Vector3.zero E.saved=(E.saved or 0)+1 end
    end
    function E.tick(dt)
        if veilTo==1 and os.clock()>veilAt then veilTo=0 ui:message("СЕРВЕР НЕ ОТВЕТИЛ  •  ПОПРОБУЙТЕ ЕЩЁ РАЗ",4,c.now()) end -- R135: black for ever is never right
        if veilNow~=veilTo then
            veilNow=veilTo>veilNow and 1 or math.max(0,veilNow-dt*2.6)
            veil.BackgroundTransparency=1-veilNow veilText.TextTransparency=1-veilNow
        end
        local now=os.clock()
        if now>(E.floorAt or 0) then E.floorAt=now+.1 E.floor(now) end
        local refreshed=false
        if refresh or now>nextLook then
            refresh=false nextLook=now+.5 budget=2 refreshed=true
            local serverTime=workspace:GetServerTimeNow()
            if invite and serverTime>=invite.expires then hideInvitation() end
            if permit and serverTime>=permit.expires then permit=nil releaseRoute() end
            gateState()
            if G.placeCash then G.placeCash() end
            sight()
            updateDesired(wanted())
        end
        if movers[1] then local t0=os.clock() houseStep(movers[1],t0+(movers[1].on and .0024 or .0014)) G.tally("house",os.clock()-t0) if not movers[1] then moreSight=true end
        elseif moreSight and not refreshed then sight() end
        -- Re-evaluate the *actual current* scene right before promotion, including a teleport
        -- between refreshes. Do not parent an outdated or half-built car under any circumstance.
        if pending and pending.ready then
            if not refreshed then updateDesired(wanted()) end
            if pending and pending.ready then
                local r=pending pending=nil
                local t0=os.clock() local done=promote(r,desired[r.key]) G.tally("show car",os.clock()-t0)
                if done then stats.maxPromotions=math.max(stats.maxPromotions,1) end
            end
        end
        if not pending and budget>0 then
            for key,w in pairs(desired) do
                local hold=retry[key]
                if not same(shown[key],w) and Motors.sourceReady(Motors[w.i]) and (not hold or now>=hold.retryAt) then
                    retry[key]=nil startBuild(key,w) break
                end
            end
        end
        if villa.parts then -- the gate runs aside when the owner comes up to it
            local _,root=c.character()
            local pos=street.on and root and root.Position or V(c.car().x,0,c.car().z)
            local near=villa.mine and (V(pos.X,0,pos.Z)-V(villa.gate.X,0,villa.gate.Z)).Magnitude<62
            local goal=near and 1 or 0
            if villa.slide~=goal then
                villa.slide=goal>villa.slide and math.min(1,villa.slide+dt*.9) or math.max(0,villa.slide-dt*.6)
                local k=villa.slide*villa.slide*(3-2*villa.slide)
                for _,q in ipairs(villa.parts) do q[1].CFrame=q[2]+V(0,0,-25.4*k) end
            end
        end
        for key,s in pairs(shown) do
            if s.spin and (G.quality>=2) then s.a+=dt*.22 s.m:PivotTo(s.at*A(0,s.a,0)) end
            if s.rise then s.rise=math.min(1,s.rise+dt/1.5) local k=1-(1-s.rise)^3 s.m:PivotTo(s.at*C(0,-7*(1-k),0)) if s.rise>=1 then s.rise=nil end end
        end
    end
    net.OnClientEvent:Connect(function(op,a) if op=="salute" then for _,f in ipairs(R.flats) do if f.id==a and G.rise and G.rise.salute then task.spawn(function() for i=1,3 do G.rise.salute({mid=f.mid*C(({-60,40,0})[i],0,-120),y=-40}) task.wait(2.4) end end) end end elseif op=="studio" then c.studio(a) elseif op=="showcase" then showcaseEvent(a) elseif op=="dealer" then if G.showroom then G.showroom.result(a) end else guestEvent(op,a) end end)
    local lastRoom=player:GetAttribute("InApartment")
    player:GetAttributeChangedSignal("InApartment"):Connect(function()
        local room=player:GetAttribute("InApartment")
        local function open(id) return not id or id=="beach" or R.flatBy[id]~=nil and R.flatBy[id].walk==true end local through=open(room) and open(lastRoom) -- through the door of the beach house one simply walks
        lastRoom=room
        if street.on and not through then E.veil(true,"") E.veil(false) end
    end)
    player:GetAttributeChangedSignal("InParking"):Connect(function() if street.on then E.veil(true,"") E.veil(false) end end)
    -- ---------- settings, reachable from everywhere (they used to live in the garage menu)
    function E.settings()
        if E.panel then E.panel:Destroy() E.panel=nil street.menu=false return end
        if street.on then street.menu=true street.clearInput() end
        local cam=workspace.CurrentCamera.ViewportSize
        local rows=c.options() local tall=76+math.ceil(#rows/2)*54
        local f=math.clamp(math.min(cam.X/450,cam.Y/(tall+20)),.5,1.25)
        local root=Instance.new("TextButton") root.Text="" root.AutoButtonColor=false root.Size=UDim2.fromScale(1,1) root.BackgroundColor3=Color3.new() root.BackgroundTransparency=.45 root.Parent=gui E.panel=root
        local box=Instance.new("Frame") box.AnchorPoint=Vector2.new(.5,.5) box.Position=UDim2.fromScale(.5,.5) box.Size=UDim2.fromOffset(430,tall) box.BackgroundColor3=Color3.fromRGB(14,19,26) box.BorderSizePixel=0 box.Active=true box.Parent=root
        local u=Instance.new("UICorner") u.CornerRadius=UDim.new(0,18) u.Parent=box local sc=Instance.new("UIScale") sc.Scale=f sc.Parent=box
        local function text(x,y,w,h,msg,size,color) local t=Instance.new("TextLabel") t.BackgroundTransparency=1 t.Position=UDim2.fromOffset(x,y) t.Size=UDim2.fromOffset(w,h) t.Font=Enum.Font.GothamBlack t.TextSize=size t.TextColor3=color or Color3.new(1,1,1) t.TextXAlignment=Enum.TextXAlignment.Left t.Text=msg t.Parent=box return t end
        text(22,14,300,34,"НАСТРОЙКИ",21)
        local function btn(x,y,w,h,msg,fn) local b=Instance.new("TextButton") b.Position=UDim2.fromOffset(x,y) b.Size=UDim2.fromOffset(w,h) b.BackgroundColor3=Color3.fromRGB(34,44,57) b.BorderSizePixel=0 b.Font=Enum.Font.GothamBold b.TextSize=13 b.TextColor3=Color3.fromRGB(232,240,248) b.Text=msg b.Parent=box local r=Instance.new("UICorner") r.CornerRadius=UDim.new(0,11) r.Parent=b b.Activated:Connect(function() fn(b) end) return b end
        btn(376,14,38,34,"×",E.settings)
        for k,o in ipairs(rows) do
            local b=btn(22+(k-1)%2*197,62+math.floor((k-1)/2)*54,189,46,o.text(),function(b) o.act() b.Text=o.text() end)
        end
        root.Activated:Connect(E.settings)
    end
    G.estate=E
    return E
end
return Estate
