-- R97. LUNA SHORE on the player's device: the picture of the island, the moving rides, the games. The plan and the seats are in Luna.
local Park={}
local Luna=require(script.Parent:WaitForChild("Luna"))
local C,V,A=CFrame.new,Vector3.new,CFrame.Angles
local M=Enum.Material
local pi,sin,cos,abs,min,max,floor=math.pi,math.sin,math.cos,math.abs,math.min,math.max,math.floor
local function rgb(h) return Color3.fromRGB(floor(h/65536)%256,floor(h/256)%256,h%256) end
local MATS={neon=M.Neon,smooth=M.SmoothPlastic,metal=M.SmoothPlastic,wood=M.WoodPlanks,fabric=M.Fabric,glass=M.Glass,grass=M.Grass,sand=M.Sand,rock=M.Rock}
-- ------------------------------------------------------------------------------------------------ models of tools/luna
local kits={}
local function kit(name)
    if kits[name] then return kits[name] end
    local shelf=game:GetService("ReplicatedStorage"):FindFirstChild("NYDAssets") local m=shelf and shelf:FindFirstChild(name) if not m then return end
    local want=m:GetAttribute("MeshParts") local n,ref=0,nil
    for _,p in ipairs(m:GetDescendants()) do if p:IsA("MeshPart") then n+=1 if p.Name=="REF" then ref=p end end end
    if not ref or type(want)~="number" or n<want then return end
    local k=.2/ref.Size.X local inv=ref.CFrame:Inverse() local turn=A(0,pi,0) local out={}
    for _,p in ipairs(m:GetDescendants()) do if p:IsA("MeshPart") and p~=ref then
        local what,hex,mat=p.Name:match("^(.-)__(%x+)__(%a+)")
        if what then local r=inv*p.CFrame out[#out+1]={part=p,name=what,color=name=="r99_palm" and what=="leaf" and rgb(0x5C6B3C) or rgb(tonumber(hex,16)),mat=mat,cf=turn*C(r.Position*k)*r.Rotation,size=p.Size*k} end
    end end
    kits[name]=out return out
end
Park.kit=kit
local function clone(e,cf,parent,color,shadow)
    local p=e.part:Clone() for _,d in ipairs(p:GetChildren()) do d:Destroy() end
    p.Name=e.name p.Anchored=true p.CanCollide=false p.CanTouch=false p.CanQuery=false p.CastShadow=shadow==true
    p.TextureID="" p.Color=color or e.color p.Material=MATS[e.mat] or M.SmoothPlastic if e.mat=="metal" then p.Reflectance=.06 elseif e.mat=="glass" then p.Transparency=.5 p.Reflectance=.1 end
    p.Size=e.size p.CFrame=cf*e.cf p.Parent=parent return p
end
-- all pieces of a model; only/skip: names; tint: {name=colour}. Answers a list {part, place in the model}
local function raise(name,cf,parent,o)
    o=o or {} local list={}
    for _,e in ipairs(kit(name) or {}) do
        if (not o.only or o.only[e.name]) and not (o.skip and o.skip[e.name]) then list[#list+1]={p=clone(e,cf,parent,o.tint and o.tint[e.name] and rgb(o.tint[e.name]),o.shadow),cf=e.cf,name=e.name} end
    end
    return list
end
local function set(s) local t={} for w in s:gmatch("%S+") do t[w]=true end return t end
-- ------------------------------------------------------------------------------------------------ plain parts
local Fort=require(script.Parent:WaitForChild("Fort")) -- R162: no palm grows through its guns
-- R174: work that builds something large calls slice() once in its own thread: from then on it rests after every two thousandths of a second, whatever it makes
local slices=setmetatable({},{__mode="k"}) local function slice() slices[coroutine.running()]=os.clock() end
local function part(parent,cf,size,color,material,o)
    do local co=coroutine.running() local t=slices[co] if t and os.clock()-t>.002 then task.wait() slices[co]=os.clock() end end
    local p=Instance.new(o and o.wedge and "WedgePart" or "Part")
    p.Anchored=true p.CanCollide=false p.CanTouch=false p.CanQuery=false p.CastShadow=o~=nil and o.shadow==true
    p.TopSurface=Enum.SurfaceType.Smooth p.BottomSurface=Enum.SurfaceType.Smooth
    p.Size=size p.CFrame=cf p.Color=rgb(color) p.Material=material or M.SmoothPlastic
    if o then if o.shape then p.Shape=o.shape end if o.alpha then p.Transparency=o.alpha end if o.name then p.Name=o.name end
        if o.light then local l=Instance.new("PointLight") l.Color=rgb(o.tone or color) l.Range=o.light l.Brightness=o.power or 1.1 l.Shadows=false l.Parent=p end end
    p.Parent=parent return p
end
local function text(p,face,words,color,font,o)
    local g=Instance.new("SurfaceGui") g.Face=face g.SizingMode=Enum.SurfaceGuiSizingMode.PixelsPerStud g.PixelsPerStud=o and o.ppu or 24 g.LightInfluence=0 g.MaxDistance=o and o.far or 460 g.Parent=p
    local l=Instance.new("TextLabel") l.Name="Words" l.BackgroundTransparency=1 l.Size=UDim2.fromScale(.94,.86) l.Position=UDim2.fromScale(.03,.07) l.Font=font or Enum.Font.GothamBlack l.TextScaled=true l.TextColor3=rgb(color) l.Text=words l.Parent=g
    return l
end
Park.raise,Park.part,Park.text,Park.set,Park.slice=raise,part,text,set,slice -- R106: module CoralView builds with the same tools
local N=Enum.NormalId
-- c: G,R,player,street,Peds,net,say(text,seconds),chime(),freeze(on),car() -> v,night() -> is it dark
function Park.client(c)
    local G,R,player,street=c.G,c.R,c.player,c.street
    local X=R.origin local O=C(X,0,0)
    local K={zones={},base=nil,active=false,riders={}}
    local top=Instance.new("Folder") top.Name="NYDLuna" top.Parent=workspace K.top=top
    local mine=function() return player:GetAttribute("Luna") end
    local Players=game:GetService("Players")
    local clock=c.now or function() return workspace:GetServerTimeNow() end
    local function rich() return (G.quality or 2)>=3 end
    -- ===== the ground: solid for cars at once, its look too
    local LOOK={Ground={0x6B7650,M.Grass},Road={0x3A3E44,M.Asphalt},Track={0x2F3135,M.Asphalt},Sand={0xD9C49A,M.Sand},Rail={0xB9B6AC,M.Concrete},Step={0xB98A5A,M.WoodPlanks},Core={0x34505E,M.Glass}}
    local base=Instance.new("Folder") base.Name="NYDLunaBase" base.Parent=top K.base=base
    Luna.deck(function(kind,cf,size)
        if kind=="Isle" or kind=="Shore" then R.space.add(O*cf,size,kind=="Isle" and M.Grass or M.Sand,nil,nil,false) return end -- R99: SOLITUDE is drawn by its model
        local floor_=kind=="Ground" or kind=="Road" or kind=="Sand" or kind=="Track"
        local w=O*cf local q=LOOK[kind]
        if kind~="Step" then R.space.add(w,size,floor_ and q[2] or M.Concrete,nil,nil,not floor_) end
        local low=kind=="Rail" and (size.Y>5.9 or size.X==size.Z or size.Y<5 and size.X<34 and size.X>20 and size.Z<9) -- the hearts of posts, stalls and ramps are only felt
        if low then return end
        if kind=="Ground" and cf.Z>2000 then q={0x75726B,M.Concrete} end -- R149: the docks
        local color=q[1] if G.winter and q[2]==M.Grass then if kind=="Ground" then color=0xD6DEE6 elseif kind=="Sand" then color=0xCFC8B8 end end
        local p=part(base,w,size,color,G.winter and q[2]==M.Grass and M.Snow or q[2]) p.Name="LS_"..kind if kind=="Core" then p.Reflectance=.16 end
    end)
    part(base,O*C(-4300,-16.4,2690),V(2900,4,5600),0x436977) -- the dark bed of the river
    -- the causeway: white lines, lamps
    if Luna.LAPS then for x=-3010,-3380,-92 do for _,s in ipairs({-1,1}) do
        part(base,O*C(x,9.5,Luna.GATE+s*33),V(.6,19,.6),0x2B2F48,M.Metal) part(base,O*C(x,19,Luna.GATE+s*30),V(.5,.4,6.4),0x2B2F48,M.Metal)
        part(base,O*C(x,18.7,Luna.GATE+s*27.6),V(1,.3,2.4),0xFFE3A8,M.Neon,{light=s==1 and 34 or nil,name="NYDLunaLamp"})
    end end end
    -- ===== far silhouettes: as soon as the models have come
    local wheel,cars,ring_,canopy,chairs
    local function silhouettes()
        if Luna.RIDES then
        local w=Luna.WHEEL local at=O*C(w.x,0,w.z)
        raise("r97_wheel",at,base,{only=set("legs"),shadow=true})
        wheel={rim=raise("r97_wheel",at*C(0,w.y,0),base,{only=set("rim led ledb")}),tubs={}}
        for i=1,w.n do wheel.tubs[i]=raise("r97_wheel",at,base,{only=(G.quality or 2)>=2 and set("tub trim roof frame seat") or set("tub roof"),tint={tub=({0xF2F4F6,0x3FA7D6,0xE8486B,0xFFC24A})[(i-1)%4+1],roof=({0xE8486B,0xF2F4F6,0x2B2F48,0x3FA7D6})[(i-1)%4+1]}}) end
        local q=O*C(Luna.COASTER.x,0,Luna.COASTER.z) for i=1,4 do raise("r97_track"..i,q,base,{shadow=rich()}) end
        cars={} for i=1,4 do cars[i]=raise("r97_train",q,base,{skip=i>1 and set("nose lamp") or nil,shadow=true}) end
        local t=O*C(Luna.TOWER.x,0,Luna.TOWER.z) raise("r97_tower",t,base,{only=set("mast neon"),shadow=true}) ring_=raise("r97_tower",t,base,{only=set("ring seat pad"),shadow=true})
        local s=O*C(Luna.SWING.x,0,Luna.SWING.z) raise("r97_swing",s,base,{only=set("mast gold"),shadow=true}) canopy=raise("r97_swing",s,base,{only=set("canA canB bulb"),shadow=true})
        chairs={} for i=1,16 do chairs[i]=raise("r97_swing",s,base,{only=set("chair chain"),tint={chair=({0x3FA7D6,0xE8486B,0xFFC24A,0x7A5CFF})[(i-1)%4+1]}}) end
        raise("r97_gate",O*C(-3424,0,Luna.GATE)*A(0,pi/2,0),base,{shadow=true})
        end
        if Luna.LAPS then for _,s in ipairs({-1,1}) do part(base,O*C(-3424,17,Luna.GATE+s*27.5),V(2.2,34,2.2),0x23262B,M.Metal,{shadow=true}) end end
        if Luna.LAPS then for _,k in ipairs({-1,1}) do local b=part(base,O*C(-3424+k*2.3,36,Luna.GATE),V(.6,8,46),0x1B1E33) text(b,k>0 and N.Right or N.Left,"APEX ISLAND",0xF4F6F8,Enum.Font.GothamBlack,{ppu=20,far=1500}) part(base,O*C(-3424+k*2.4,31.6,Luna.GATE),V(.5,.5,46),0xFF4FA3,M.Neon) end end
        -- R99: TIDE TOWER, the terminal of SOLITUDE and the island itself
        raise("r99_tide",O*C(Luna.TIDE.x,0,Luna.TIDE.z),base,{skip=set("rail lit"),shadow=true}) K.lit=raise("r99_tide",O*C(Luna.TIDE.x,0,Luna.TIDE.z),base,{only=set("lit")}) for _,q in ipairs(K.lit) do q.p.Transparency=1 end
        raise("r99_terminal",O*C(Luna.TERMINAL.x,0,Luna.TERMINAL.z),base,{shadow=true})
        raise("r99_isle",O*C(Luna.ISLE.x,0,Luna.ISLE.z),base)
        local sign=part(base,O*C(-3468,15.6,944.4),V(26,3,.4),0x1B1E33) text(sign,N.Back,"SOLITUDE  •  ТЕРМИНАЛ",0xFFE08A,Enum.Font.GothamBlack) local sign2=part(base,O*C(Luna.TIDE.x,20.4,Luna.TIDE.z+58.4),V(30,4,.6),0x1B1E33) text(sign2,N.Back,"TIDE TOWER",0xFFF4E2,Enum.Font.GothamBlack)
        local top_=O*C(Luna.ISLE.x+59,81.9,Luna.ISLE.z+6) K.beacon=part(base,top_,V(3.2,3.2,3.2),0xFFF0C8,M.Neon,{shape=Enum.PartType.Ball})
        local h=part(base,top_,V(.2,.2,.2),0,nil,{alpha=1}) K.lantern=h K.rays={}
        for i=0,1 do
            local u,w=Instance.new("Attachment"),Instance.new("Attachment") u.Parent=h w.Position=A(0,i*pi,0)*V(0,-14,-460) w.Parent=h
            local r=Instance.new("Beam") r.Attachment0=u r.Attachment1=w r.Width0=2.6 r.Width1=54 r.FaceCamera=true r.LightEmission=1 r.LightInfluence=0 r.Color=ColorSequence.new(rgb(0xFFEBC0)) r.Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,.42),NumberSequenceKeypoint.new(.25,.8),NumberSequenceKeypoint.new(1,1)}) r.Segments=1 r.Enabled=false r.Parent=h K.rays[#K.rays+1]=r
        end
        K.ready=true
    end
    -- R99: far away a handful of boxes stands for a house with thousands of triangles (called by Estate)
    local stand={}
    function G.farHouse(id,on)
        local f=stand[id]
        if on and not f then
            f=Instance.new("Folder") f.Name="LS_Far_"..id stand[id]=f
            if id=="isle" then
                local o=O*C(Luna.ISLE.x,1,Luna.ISLE.z) local function mast(y0,y1,r,color) part(f,o*C(59,(y0+y1)/2,6)*A(0,0,pi/2),V(y1-y0,r*2,r*2),color,nil,{shape=Enum.PartType.Cylinder}) end
                mast(-1,26,6.8,0xF3EFE6) mast(26,40,6.2,0x1F4A40) mast(40,54,5.7,0xF3EFE6) mast(54,66,5.3,0x1F4A40) mast(66,77,4.9,0xF3EFE6) mast(77,86,3.4,0xCFE6EE) mast(86,90,3.6,0x4F8A7A)
                part(f,o*C(0,12,0),V(83,25,47),0xD9CCB4) part(f,o*C(0,25.1,-3),V(98,1.3,66),0xFFFFFF) part(f,o*C(-16,32.4,-3),V(46,13.4,32),0x6A4630) part(f,o*C(-16,40,-3),V(51,1,37),0xFFFFFF) part(f,o*C(-6,-.2,-56.6),V(62,.6,15),0x35B4C8) part(f,o*C(0,-.4,-35.5),V(104,.7,27),0xD9CCB4)
            else
                local o=O*C(Luna.BOARDWALK.x,0,Luna.BOARDWALK.z) for i,color in ipairs({0xF6F3EA,0xA9D3C6,0xE99A86}) do part(f,o*C(0,-6.5+i*13,0),V(92,13,48),color) end
                for _,q in ipairs({0,pi}) do part(f,o*A(0,q,0)*C(0,46,-13.4),V(98,13,27),0x2F7F86,nil,{wedge=true}) end part(f,o*C(43,34,21)*A(0,0,pi/2),V(68,14,14),0xF6F3EA,nil,{shape=Enum.PartType.Cylinder})
            end
        end
        if f and (f.Parent~=nil)~=on then f.Parent=on and base or nil end
    end
    -- ===== the park near by
    local function lampPost(f,x,z,lit) raise("r97_lamp",O*C(x,0,z),f) if lit then part(f,O*C(x,14.4,z),V(.3,.3,.3),0xFFE9BE,nil,{alpha=1,light=30,power=1.2}) end end
    local BUILD={}
    local function pause() c.breathe() end
    function BUILD.isle(f) -- SOLITUDE near by: palms round the lawn, a landing stage, torches
        local n=({7,11,16,20})[G.quality or 2] or 11 local o=O*C(Luna.ISLE.x,0,Luna.ISLE.z)
        for i=0,n-1 do
            local a=.62+i/n*4.35 local r=Luna.shore(a)+((i%3==0) and 7 or -7-(i%2)*5) local at=o*A(0,-a,0)*C(r,(i%3==0) and -1.4 or .2,0)
            if ((at.Position-(O*C(Luna.ISLE.pad[1],0,Luna.ISLE.pad[2])).Position)*V(1,0,1)).Magnitude>39 and Fort.free((O:PointToObjectSpace(at.Position)).X,at.Position.Z,2.5) then raise("r99_palm",at*A(0,i*2.4,0),f,{shadow=true}) end if i%4==3 then pause() end
        end
        local a=3.3 local q=o*A(0,-a,0)*C(Luna.shore(a),0,0) part(f,q*C(38,-3.4,0),V(64,.6,8),0x9A7B58,M.WoodPlanks) for k=0,5 do for _,s in ipairs({-1,1}) do part(f,q*C(10+k*11.6,-5.6,s*3.9),V(.9,6.6,.9),0x6B4A2C,M.Wood) end end
        for k=0,7 do local a2=.7+k*.62 local p=o*A(0,-a2,0)*C(Luna.shore(a2)-3,0,0) part(f,p*C(0,1.9,0),V(.35,3.8,.35),0x2B2F36,M.Metal) part(f,p*C(0,4,0),V(.7,.7,.7),0xFFC46A,M.Neon,{light=k%2==0 and 24 or nil,power=1}) end
    end
    function BUILD.park(f)
        if Luna.LAPS then return BUILD.circuit(f) end
        if not Luna.RIDES then -- R149: the forecourt of TIDE TOWER in REDWATER: its railing, two stalls, benches
            raise("r99_tide",O*C(Luna.TIDE.x,0,Luna.TIDE.z),f,{only=set("rail")}) part(f,O*C(-3502,.42,1757),V(116,.12,140),0x8C5D4A,M.Brick) part(f,O*C(-3466,.5,1757),V(20,.06,142),0x3A3C40,M.Asphalt) pause()
            for i,k in ipairs(Luna.KIOSKS) do raise("r97_kiosk",O*C(k.x,.35,k.z),f,{tint={aw1=k.tint},shadow=true}) local b=part(f,O*C(k.x,15.3,k.z+3.4),V(15,3.6,.5),0x14171C) text(b,N.Back,k.name,0xF4F6F8,Enum.Font.GothamBold) part(f,O*C(k.x,10.9,k.z),V(.4,.4,.4),0xFFE3A8,nil,{alpha=1,light=22,power=1.2}) end
            for i=0,2 do part(f,O*C(-3545,1.6,1712+i*26),V(2.2,.4,8),0x9A6236,M.WoodPlanks) part(f,O*C(-3545,.9,1712+i*26),V(1,1.2,6),0x2B2F48,M.Metal) end lampPost(f,-3488,1716,true) lampPost(f,-3540,1780,true)
            for x=-3440,-4370,-40 do part(f,O*C(x,.09,Luna.GATE),V(20,.05,.5),0xF5C265) end return
        end
        local paving=G.winter and 0xC9CDD2 or 0xC9BFAE
        part(f,O*C(-3780,.05,1802),V(740,.14,50),paving,M.Pavement) part(f,O*C(-3560,.06,1480),V(110,.12,600),paving,M.Pavement) part(f,O*C(-3700,.07,1420),V(190,.12,440),paving,M.Pavement)
        part(f,O*C(-4060,.05,1690),V(330,.14,190),paving,M.Pavement) part(f,O*C(-3780,.05,1897),V(740,.14,46),paving,M.Pavement)
        for x=-3440,-4370,-40 do part(f,O*C(x,.09,Luna.GATE),V(20,.05,.5),0xF5C265) end
        raise("r99_tide",O*C(Luna.TIDE.x,0,Luna.TIDE.z),f,{only=set("rail")}) part(f,O*C(-3490,.08,1722),V(96,.14,68),paving,M.Pavement) pause()
        for i,k in ipairs(Luna.KIOSKS) do
            raise("r97_kiosk",O*C(k.x,0,k.z),f,{tint={aw1=k.tint},shadow=true})
            local b=part(f,O*C(k.x,15,k.z+3.4),V(15,3.6,.5),0x1B1E33) text(b,N.Back,k.name,0xFFF4E2,Enum.Font.FredokaOne) part(f,O*C(k.x,13,k.z+3.4),V(15,.3,.6),k.tint,M.Neon)
            part(f,O*C(k.x,10.6,k.z),V(.4,.4,.4),0xFFE3A8,nil,{alpha=1,light=22,power=1.2}) pause()
        end
        -- the shooting gallery: a dark room with three shelves; the ducks are moved by the game
        local t=O*C(Luna.TIR.x,0,Luna.TIR.z)
        part(f,t*C(0,7,-17),V(38,14,.6),0x20264A) for _,s in ipairs({-1,1}) do part(f,t*C(s*19,7,-8.5),V(.6,14,17.5),0xE8486B,nil,{shadow=true}) end part(f,t*C(0,14.2,-7),V(40,.6,22),0xE8486B,nil,{shadow=true})
        for j=0,9 do part(f,t*C(-18+j*4,12.9,4.2),V(4,2.2,.3),j%2==0 and 0xFFFFFF or 0xE8486B,M.Fabric) end
        part(f,t*C(0,2.1,1),V(38,4.2,1.6),0x9A6236,M.WoodPlanks,{shadow=true}) part(f,t*C(0,4.3,1),V(39,.3,2.6),0xF7EFE2)
        for i=1,3 do part(f,t*C(0,1.6+i*2.5,-9-i*1.8),V(36,.9,.5),({0x3FA7D6,0x2E86C1,0x1F618D})[i]) end
        local b=part(f,t*C(0,17,3.2),V(24,4.4,.6),0x1B1E33) text(b,N.Back,"ТИР",0xFFD23F,Enum.Font.FredokaOne) part(f,t*C(0,12,-6),V(.4,.4,.4),0xFFF1D6,nil,{alpha=1,light=34,power=1.6})
        K.ducks={} for i=1,15 do K.ducks[i]={list=raise("r97_duck",t*C(0,-40,0),f),row=(i-1)%3+1,k=floor((i-1)/3),down=0} end pause()
        -- signs of the rides
        for _,q in ipairs({{"coaster",-4030,1612,"LUNA EXPRESS",0xE8486B},{"tower",-3665,1112,"СВОБОДНОЕ ПАДЕНИЕ",0x7A5CFF},{"swing",-3675,1596,"ЦЕПОЧКА",0xFFC24A},{"wheel",-3530,1368,"КОЛЕСО",0x3FA7D6}}) do
            local cf=O*C(q[2],0,q[3]) part(f,cf*C(0,4,0),V(.5,8,.5),0x2B2F48,M.Metal) local s=part(f,cf*C(0,8.4,0),V(15,3.2,.4),0x1B1E33) text(s,N.Back,q[4],0xFFF4E2,Enum.Font.FredokaOne) text(s,N.Front,q[4],0xFFF4E2,Enum.Font.FredokaOne) part(f,cf*C(0,6.6,0),V(15,.25,.5),q[5],M.Neon)
        end
        -- lamps with garlands between them, on both sides of the avenue
        for _,z in ipairs({1822,1878}) do for i=0,13 do
            local x=-3470-i*40 lampPost(f,x,z,i%3==1 and (rich() or i%6==1)) if i<13 then raise("r97_garland",O*C(x-20,13.2,z),f,(G.quality or 2)<2 and {only=set("wire b1")} or nil) end
            if i%4==3 then pause() end
        end end
        for _,q in ipairs({{-3612,1300},{-3612,1420},{-3500,1470},{-3500,1200},{-3760,1500},{-3640,1160},{-4130,1640},{-3990,1640}}) do lampPost(f,q[1],q[2],true) end
        -- the station of the coaster
        local s=Luna.COASTER local st=O*C(s.x-14,0,s.z+306)
        for i=-2,2 do part(f,st*C(i*15,10,8),V(.8,20,.8),0xF4F6F8) part(f,st*C(i*15,10,-14),V(.8,20,.8),0xF4F6F8) end part(f,st*C(0,20.2,-3),V(70,.6,28),0xE8486B,nil,{shadow=true}) part(f,st*C(0,19.6,11.2),V(70,1.6,.3),0xFFE3A8,M.Neon)
        for i=-2,1 do part(f,st*C(i*15+7.5,9.4,8.4),V(14.6,.3,.3),0xC9D0D8,M.Metal) end part(f,st*C(0,18.4,2),V(.4,.4,.4),0xFFF1D6,nil,{alpha=1,light=44,power=1.4})
        local w=Luna.WHEEL for _,q in ipairs({-1,1}) do part(f,O*C(w.x,4.7,w.z+q*12),V(12,.3,.3),0xC9D0D8,M.Metal) end part(f,O*C(w.x+15,6,w.z-40),V(8,12,8),0xF6E9D2,nil,{shadow=true}) part(f,O*C(w.x+15,12.6,w.z-40),V(9.6,1.2,9.6),0x3FA7D6)
        pause()
        -- benches, tubs, trees
        for i=0,8 do local x=-3490-i*62 for _,z in ipairs({1829,1871}) do part(f,O*C(x,1.6,z),V(8,.4,2.2),0x9A6236,M.WoodPlanks) part(f,O*C(x,.8,z),V(6,1.6,1),0x2B2F48,M.Metal) end end
        if G.tree then local n=0 for _,q in ipairs({{-3470,1010},{-3470,1090},{-3470,1180},{-3600,900},{-3700,910},{-3800,900},{-3900,900},{-4000,910},{-4100,900},{-4200,905},{-4300,900},{-4340,1000},{-4345,1700},{-3800,1010},{-3790,1700},{-4180,1740},{-4240,1745},{-4300,1740}}) do n+=1 if rich() or n%2==0 then G.tree(f,O*C(q[1],0,q[2]),24+n%4*3,n*13) end if n%5==0 then pause() end end end
        -- guests: they stand at the stalls and look up at the wheel
        K.guests={} for i,q in ipairs({{-3500,1812,pi,"idle"},{-3533,1813,pi+.2,"phone"},{-3556,1811,pi,"talk"},{-3623,1812,pi,"idle"},{-3655,1813,pi-.2,"phone"},{-3590,1440,.4,"idle"},{-3585,1444,2.4,"talk"},{-3720,1590,0,"phone"},{-3876,1812,pi,"idle"},{-4050,1620,0,"talk"}}) do
            if i<=(({3,5,8,10})[G.quality or 2]) then local ok,a=pcall(c.Peds.actor,f,90+i,O*C(q[1],.1,q[2])*A(0,q[3]+pi,0),q[4]) if ok and a then K.guests[#K.guests+1]=a end pause() end
        end
        -- music over the avenue
        local m=part(f,O*C(-3700,16,1850),V(1,1,1),0,nil,{alpha=1}) local snd=Instance.new("Sound") snd.Name="LunaMusic" local list={122920514853213,125586394550795,140486290054589,133998356068434} snd.SoundId="rbxassetid://"..string.format("%d",list[floor(os.time()/300)%#list+1])
        snd.Volume=G.muted and 0 or .3 snd.RollOffMode=Enum.RollOffMode.InverseTapered snd.RollOffMinDistance=90 snd.RollOffMaxDistance=520 snd.Looped=true snd.Parent=m pcall(function() snd:Play() end) K.music=snd
    end
    -- R120: the circuit: edges, kerbs in the bends, the line with its bridge and the board, tyres, lamps, a stand, a few people
    function BUILD.circuit(f)
        local L=Luna.LAP local n=#L local W=Luna.TRACKW/2 local q=G.quality or 2
        local function mid(i,side,y) local a,b=L[i],L[i%n+1] local p,r=V(a.x-a.fz*side,y,a.z+a.fx*side),V(b.x-b.fz*side,y,b.z+b.fx*side) return CFrame.lookAt(O*((p+r)/2),O*r),(r-p).Magnitude end
        for i=1,n do
            local bend=L[i].bend+L[(i-2)%n+1].bend
            for _,s in ipairs({-1,1}) do
                local cf,l=mid(i,s*(W-1.1),.1) part(f,cf,V(.55,.05,l+.25),0xE9ECEE)
                if abs(bend)>.13 then -- kerbs, four blocks a piece
                    local k,len=mid(i,s*(W+1),.09) for j=0,3 do part(f,k*C(0,0,len*((j+.5)/4-.5)),V(2.2,.16,len/4+.03),j%2==0 and 0xC4322B or 0xEDEDEA) end
                    if s*bend<0 and i%2==0 then local t,_=mid(i,s*(W+11),0) for k2=0,1 do for j=-1,1 do part(f,t*C(0,1+k2*1.3,j*7.6)*A(0,0,pi/2),V(1.3,3.4,3.4),j==0 and k2==1 and 0xE9ECEE or 0x1C1D20,nil,{shape=Enum.PartType.Cylinder}) end end end -- tyres on the outside
                end
            end
            if i%25==0 then pause() end
        end
        -- the line: a chequered band, a bridge with the board
        local a=L[1] local g=CFrame.lookAt(O*V(a.x,0,a.z),O*V(a.x+a.fx,0,a.z+a.fz))
        for i=0,18 do for k=0,1 do part(f,g*C(-W+1+i*2,.12,k*2-1),V(2,.05,2),(i+k)%2==0 and 0xF1F3F4 or 0x17181A) end end
        for _,s in ipairs({-1,1}) do part(f,g*C(s*(W+3),11,0),V(1.8,22,1.8),0x23262B,M.Metal,{shadow=true}) end part(f,g*C(0,20.5,0),V(W*2+8,5.4,1.6),0x14171C,nil,{shadow=true}) part(f,g*C(0,17.5,0),V(W*2+8,.35,1.8),0xFFB03A,M.Neon)
        K.boards={} for _,s in ipairs({0,pi}) do local p=part(f,g*A(0,s,0)*C(0,20.5,.95),V(W*2+6,4.8,.2),0x14171C) K.boards[#K.boards+1]=text(p,N.Back,"APEX ISLAND  •  КРУГ НА ВРЕМЯ",0xF4F6F8,Enum.Font.GothamBold,{far=700}) end K.boardAt=nil
        -- where to turn in from the avenue
        for _,s in ipairs({-1,1}) do part(f,O*C(-3985+s*33,5,1822),V(.6,10,.6),0x23262B,M.Metal) end local h=part(f,O*C(-3985,11,1822),V(66,4,.5),0x14171C) text(h,N.Back,"ТРЕК  •  КРУГ НА ВРЕМЯ",0xFFB03A,Enum.Font.GothamBold) text(h,N.Front,"ТРЕК  •  КРУГ НА ВРЕМЯ",0xFFB03A,Enum.Font.GothamBold)
        for x=-3440,-4370,-40 do part(f,O*C(x,.09,Luna.GATE),V(20,.05,.5),0xF5C265) end pause()
        raise("r99_tide",O*C(Luna.TIDE.x,0,Luna.TIDE.z),f,{only=set("rail")}) part(f,O*C(-3490,.08,1722),V(96,.14,68),G.winter and 0xC9CDD2 or 0xB4AEA2,M.Pavement)
        for i,k in ipairs(Luna.KIOSKS) do
            raise("r97_kiosk",O*C(k.x,0,k.z),f,{tint={aw1=k.tint},shadow=true})
            local b=part(f,O*C(k.x,15,k.z+3.4),V(15,3.6,.5),0x14171C) text(b,N.Back,k.name,0xF4F6F8,Enum.Font.GothamBold) part(f,O*C(k.x,10.6,k.z),V(.4,.4,.4),0xFFE3A8,nil,{alpha=1,light=22,power=1.2})
        end
        -- a stand along the straight, white light of the masts over the track
        for j=0,3 do part(f,O*C(-3650+j*3.4,1.2+j*2,1540),V(3.4,.5,150),0x5B616A,M.Metal,{shadow=j==3}) part(f,O*C(-3650+j*3.4,.6+j,1540),V(.6,1.2+j*2,148),0x3A3F46,M.Metal) end
        for i=1,n,q>=3 and 10 or 15 do local p=L[i] local s=p.bend>=0 and -1 or 1 local at=O*C(p.x-p.fz*s*(W+15),0,p.z+p.fx*s*(W+15)) part(f,at*C(0,13,0),V(.8,26,.8),0x23262B,M.Metal) part(f,at*C(0,26,0),V(3.4,.5,3.4),0xF2F6FF,M.Neon,{light=46,power=1.5,tone=0xF2F6FF}) end
        for i=0,6 do lampPost(f,-3500-i*130,1822,i%2==0) lampPost(f,-3500-i*130,1878,i%2==1) end pause()
        if G.tree then local r=Random.new(12) local set_=0 for i=1,90 do local x,z=r:NextNumber(-4300,-3630),r:NextNumber(900,1790) local near=1e9 for _,p in ipairs(L) do near=min(near,(p.x-x)^2+(p.z-z)^2) end
            if near>(W+20)^2 and not (x>-4030 and x<-3940 and z>1700) and not (x>-3660 and z>1440) then set_+=1 G.tree(f,O*C(x,0,z),(i%4==0 and 9 or 20)+r:NextNumber()*9,i*13+3) if set_%5==0 then pause() end if set_>=({10,18,28,36})[q] then break end end end end
        K.guests={} for i,p in ipairs({{-3500,1812,pi,"idle"},{-3533,1813,pi+.2,"phone"},{-3647,1500,pi/2,"idle"},{-3647,1512,pi/2,"talk"},{-3643,1570,pi/2,"idle"},{-3640,1590,pi/2,"phone"}}) do
            if i<=(({2,3,5,6})[q]) then local ok,m=pcall(c.Peds.actor,f,90+i,O*C(p[1],i>2 and 1.6 or .1,p[2])*A(0,p[3]+pi,0),p[4]) if ok and m then K.guests[#K.guests+1]=m end pause() end end
    end
    function BUILD.south(f) -- the arena, the strip, the beach
        local function line(x,z,w,d,color) part(f,O*C(x,.11,z),V(w,.05,d),color or 0xF4F6F8) end
        -- arena: edges, arrows before the ramps, stripes on them, burnt cars between them, tyres round the edge
        for _,s in ipairs({-1,1}) do line(-4010+s*306,2510,1,880,0xF5C265) end line(-4010,2064,612,1,0xF5C265) line(-4010,2956,612,1,0xF5C265)
        for i,r in ipairs(Luna.RAMPS) do
            local g=O*C(r.x,0,r.z)*A(0,r.turn*pi/2,0) local flat=r.l*cos(r.a)
            for k=0,3 do local d=(k+.5)*r.l/4 for _,s in ipairs({-1,1}) do part(f,g*A(r.a,0,0)*C(s*r.w*.22,.04,-d)*A(0,s*.62,0),V(1.6,.08,r.w*.46),k%2==0 and 0xFFC24A or 0xF4F6F8) end end
            for _,s in ipairs({-1,1}) do part(f,g*A(r.a,0,0)*C(s*(r.w/2+.4),-.6,-r.l/2),V(.8,2.6,r.l),0xE8486B,nil,{shadow=true}) for d=8,flat,14 do local h=d*math.tan(r.a) if h>3 then part(f,g*C(s*(r.w/2-.6),h/2-1.4,-d),V(.9,h,.9),0x8A909C,M.Metal) end end end
            if r.turn==0 then for k=1,4 do for _,s in ipairs({-1,1}) do part(f,g*C(s*2.4,.12,6+k*14)*A(0,-s*.7,0),V(1.2,.05,7),0xFFC24A) end end end
            pause()
        end
        local t=Luna.TABLE for _,s in ipairs({-1,1}) do part(f,O*C(t.x+s*(t.w/2+.4),t.y-.6,t.z),V(.8,2.6,t.l),0xE8486B) for d=-3,3 do part(f,O*C(t.x+s*(t.w/2-.6),t.y/2-1,t.z+d*12),V(.9,t.y,.9),0x8A909C,M.Metal) end end
        local h=Luna.HOOP raise("r97_ring",O*C(h.x,h.y-15.5,h.z),f,{skip=set("legs")}) for _,s in ipairs({-1,1}) do part(f,O*C(h.x+s*17.5,(h.y+6)/2,h.z),V(1.4,h.y+6,1.4),0x8A909C,M.Metal,{shadow=true}) part(f,O*C(h.x+s*15.6,h.y,h.z),V(4,1.2,1.2),0x8A909C,M.Metal) end
        K.flame={} for i=0,((G.quality or 2)>=3 and 9 or 5) do local a=i/((G.quality or 2)>=3 and 10 or 6)*2*pi local p=part(f,O*C(h.x+13.6*cos(a),h.y+13.6*sin(a),h.z),V(2.4,.4,.4),0,nil,{alpha=1}) local e=Instance.new("ParticleEmitter") e.Texture="rbxasset://textures/particles/fire_main.dds" e.Rate=G.effects==false and 0 or 13 e.Lifetime=NumberRange.new(.4,.8) e.Speed=NumberRange.new(3,6) e.Size=NumberSequence.new(2.6,.3) e.LightEmission=1 e.LightInfluence=0 e.Acceleration=V(0,8,0) e.Color=ColorSequence.new(rgb(0xFFC46A),rgb(0xE0451C)) e.Transparency=NumberSequence.new(.25,1) e.Parent=p K.flame[#K.flame+1]=e end
        for i=0,5 do local z=2436+i*17 part(f,O*C(-4010+(i%2*2-1)*2,4.2,z)*A(0,.05*(i%3-1),0),V(34,8.4,8.6),({0x3E6B8C,0xB5452F,0x4B7A52,0xC98B2B,0x6A5A8C,0x8C8F94})[i+1],M.CorrodedMetal,{shadow=true}) for k=-3,3 do part(f,O*C(-4010+(i%2*2-1)*2+k*4.8,4.2,z)*A(0,.05*(i%3-1),0),V(.5,8,8.9),({0x335A76,0x9A3A28,0x3F6845,0xAD7724,0x594C78,0x7A7D82})[i+1],M.CorrodedMetal) end end pause()
        for i=0,41 do local a=i/42*2*pi local x,z=-4010+302*math.clamp(cos(a)*1.35,-1,1),2510+440*math.clamp(sin(a)*1.35,-1,1) for k=0,1 do local p=part(f,O*C(x,1+k*1.3,z)*A(0,a,pi/2),V(1.3,3.4,3.4),0x1C1D20,nil,{shape=Enum.PartType.Cylinder}) if k==1 and i%2==0 then p.Color=rgb(0xE8486B) end end end
        local g=part(f,O*C(-3960,14,2050),V(70,6,.7),0x1B1E33) text(g,N.Back,"СТАНТ-АРЕНА",0xFFC24A,Enum.Font.FredokaOne) text(g,N.Front,"СТАНТ-АРЕНА",0xFFC24A,Enum.Font.FredokaOne) for _,s in ipairs({-1,1}) do part(f,O*C(-3960+s*36,8.5,2050),V(1.2,17,1.2),0x8A909C,M.Metal) end
        pause()
        -- the strip: two lanes, the lights, the gate at the end, stands
        local s=Luna.STRIP line(s.x,1930,.6,2060,0xF5C265) for _,q in ipairs({-1,1}) do line(s.x+q*21,1930,.6,2060) end
        for k=0,1 do for i=0,10 do line(s.x-20+i*4+(k*2),s.start-10-k*2,2,2,0xF4F6F8) end for i=0,10 do line(s.x-20+i*4+(k*2),s.finish-k*2,2,2,0xF4F6F8) end end
        for _,z in ipairs({s.start+4,s.finish}) do for _,q in ipairs({-1,1}) do part(f,O*C(s.x+q*24,11,z),V(1.4,22,1.4),0x8A909C,M.Metal,{shadow=true}) end part(f,O*C(s.x,21,z),V(50,5,1.2),0x1B1E33) part(f,O*C(s.x,18.2,z),V(50,.4,1.4),z==s.finish and 0xE8486B or 0x35C46A,M.Neon) end
        local a=part(f,O*C(s.x,21,s.start+4.8),V(46,4.4,.2),0x1B1E33) text(a,N.Back,"402 МЕТРА  •  СТАРТ",0xFFF4E2) local b=part(f,O*C(s.x,21,s.finish+.8),V(46,4.4,.2),0x1B1E33) K.board=text(b,N.Back,"ФИНИШ",0xFFD23F)
        K.lamps={} for side=-1,1,2 do for i=1,4 do local p=part(f,O*C(s.x+side*1.3,9.4-i*1.7,s.start-26)*A(0,pi/2,0),V(.7,1.4,1.4),0x2A2C30,nil,{shape=Enum.PartType.Cylinder}) K.lamps[#K.lamps+1]={p=p,i=i} end end part(f,O*C(s.x,4.6,s.start-26.4),V(.7,9.2,.6),0x1C1D20,M.Metal) part(f,O*C(s.x,5.2,s.start-26.5),V(4.6,7.6,.3),0x1C1D20)
        for k=0,3 do for j=0,2 do part(f,O*C(-4474-j*3.2,1.4+j*1.9,s.start-60-k*46),V(3.2,.5,42),0x9A6236,M.WoodPlanks) part(f,O*C(-4474-j*3.2,.7+j*.9,s.start-60-k*46),V(.6,1.4+j*1.9,40),0x8A909C,M.Metal) end end
        pause()
        -- the beach towards the city
        for i=1,2 do local x,z=-3440-(i%3)*48,2110+i*82 if not G.winter then part(f,O*C(x,4.4,z),V(.3,8.8,.3),0xF7EFE2) for k=0,7 do local q=k*pi/4 part(f,O*C(x,8.6,z)*A(0,q,0)*C(0,0,2.6)*A(.32,0,0),V(4.3,.12,5.4),k%2==0 and ({0xE8486B,0x3FA7D6,0xFFC24A})[i%3+1] or 0xFFFFFF,M.Fabric) end end
            for _,s_ in ipairs({-1,1}) do part(f,O*C(x+s_*3.4,.9,z+3)*A(0,.12*s_,0),V(2.6,.35,6.6),0xF7EFE2,M.WoodPlanks) part(f,O*C(x+s_*3.4,1.9,z+6.6)*A(-.7,.12*s_,0),V(2.6,.3,2.6),0xF7EFE2,M.WoodPlanks) end if i%4==3 then pause() end end
        for i=0,5 do lampPost(f,-3650,2130+i*170,i%2==0) end for _,z in ipairs({2080,2960}) do lampPost(f,-4330,z,true) lampPost(f,-3690,z,true) end
        if G.tree then for i=0,1 do G.tree(f,O*C(-3664,0,2170+i*88),25+i%3*3,i*17+5) if i%4==3 then pause() end end end
        for i=0,8 do line(-3590+i*15,1950,.4,40) end
        if not G.winter then for i,q in ipairs({{-3592,2100},{-3468,2104},{-3596,2048},{-3464,2052},{-3560,2126},{-3500,2128}}) do if G.tree then G.tree(f,O*C(q[1],0,q[2]),22+i%3*3,i*11+3) end end end -- R99: round BOARDWALK HOUSE; on SOLITUDE it is always summer
    end
    local function zone(name,on)
        local z=K.zones[name]
        if on and not z then
            local f=Instance.new("Folder") f.Name="NYDLuna_"..name K.zones[name]={f=f} f.Parent=top
            task.spawn(function() slice() local ok,err=pcall(BUILD[name],f) if not ok and f.Parent then warn("[NYD] luna "..name..": "..tostring(err)) end if K.zones[name] and K.zones[name].f==f then K.zones[name].done=true end end)
        elseif not on and z and z.done then
            z.f:Destroy() K.zones[name]=nil if name=="park" then K.boards=nil K.ducks=nil K.guests=nil K.music=nil elseif name=="south" then K.lamps=nil K.board=nil K.flame=nil end
        end
    end
    -- ===== moving parts
    local parts,frames={},{}
    local function push(list,cf) for _,q in ipairs(list) do parts[#parts+1]=q.p frames[#frames+1]=cf*q.cf end end
    local function since(ride,now) local t=workspace:GetAttribute("Luna_"..ride) return t and now-t or 0 end
    local slow,hue=0,0
    local function rides(now,far2,frame)
        table.clear(parts) table.clear(frames)
        if not Luna.RIDES then return end
        if wheel and (far2<900^2 or frame%3==0) then
            local w=Luna.WHEEL local _,a=Luna.gondola(1,now)
            push(wheel.rim,O*C(w.x,w.y,w.z)*A(-a,0,0)) for i,t in ipairs(wheel.tubs) do push(t,O*(Luna.gondola(i,now))) end
        end
        if Luna.RIDES and far2<1500^2 then
            local t=since("coaster",now) if t~=K.wasC or t>0 then K.wasC=t for i=1,4 do push(cars[i],O*Luna.car(i,t)) end end
            t=since("tower",now) local y=Luna.towerY(t) if y~=K.wasT then K.wasT=y push(ring_,O*C(Luna.TOWER.x,y,Luna.TOWER.z)) end
            t=since("swing",now) if t~=K.wasS then K.wasS=t local q=Luna.spin(t) push(canopy,O*C(Luna.SWING.x,Luna.lift(t)+.6,Luna.SWING.z)*A(0,-q,0)) for i=1,16 do push(chairs[i],O*Luna.chair(i,t)) end end
        end
        if #parts>0 then workspace:BulkMoveTo(parts,frames,Enum.BulkMoveMode.FireCFrameChanged) end
    end
    -- everybody who rides sits where his seat is
    local function riders(now)
        local all={player} for _,p in ipairs(Players:GetPlayers()) do if p~=player then all[#all+1]=p end end
        for _,p in ipairs(all) do
            local q=p:GetAttribute("Luna") local ch=p.Character local r=ch and ch:FindFirstChild("HumanoidRootPart")
            if q and r then
                local ride,seat=q:match("^(%a+):(%d+)$") if ride then
                    local t=ride=="wheel" and now or since(ride,now) r.CFrame=O*Luna.pose(ride,tonumber(seat),t)
                    local h=ch:FindFirstChildOfClass("Humanoid") if h and not h.Sit then h.Sit=true end
                end
            end
        end
    end
    -- ===== the screen: one line of words and two buttons
    local gui=Instance.new("ScreenGui") gui.Name="NYDLunaUi" gui.ResetOnSpawn=false gui.IgnoreGuiInset=true gui.DisplayOrder=44 gui.Enabled=false gui.Parent=player:WaitForChild("PlayerGui")
    local scale=Instance.new("UIScale") scale.Parent=gui
    local function chip(w,h,y,anchor,color) local b=Instance.new("TextButton") b.AutoButtonColor=true b.BorderSizePixel=0 b.BackgroundColor3=rgb(color) b.AnchorPoint=Vector2.new(.5,anchor) b.Size=UDim2.fromOffset(w,h) b.Position=UDim2.new(.5,0,anchor,y) b.Font=Enum.Font.GothamBlack b.TextSize=17 b.TextColor3=rgb(0xFFFFFF) b.Parent=gui local u=Instance.new("UICorner") u.CornerRadius=UDim.new(0,14) u.Parent=b return b end
    local out=chip(170,54,-34,1,0xE8486B) out.Text="СОЙТИ" out.Position=UDim2.new(.5,94,1,-34)
    local view=chip(170,54,-34,1,0x2B2F48) view.Text="ВИД" view.Position=UDim2.new(.5,-94,1,-34)
    local head=chip(420,46,70,0,0x14161F) head.AutoButtonColor=false head.Active=false head.TextSize=18
    K.gui,K.out,K.view,K.head=gui,out,view,head
    out.Activated:Connect(function() if mine() then c.net:FireServer("leave") elseif K.tir then K.stopTir(true) end end)
    local first=true view.Activated:Connect(function() first=not first end)
    -- the eyes of a passenger of the coaster
    local looking=false
    local function eyes(now)
        local q=mine() local cam=workspace.CurrentCamera
        local ride,seat if q then ride,seat=q:match("^(%a+):(%d+)$") end
        if ride and ride~="wheel" and first and since(ride,now)>-Luna.WAIT-1 then
            local f=O*Luna.pose(ride,tonumber(seat),since(ride,now))
            if not looking then looking=true cam.CameraType=Enum.CameraType.Scriptable K.fov=cam.FieldOfView end
            local ch=player.Character for _,p in ipairs(ch and ch:GetDescendants() or {}) do if p:IsA("BasePart") and (p.Name=="Head" or p.Parent:IsA("Accoutrement")) then p.LocalTransparencyModifier=1 end end
            local at=f*C(0,1.9,-.5)*A(ride=="tower" and -.18 or -.1,0,0) cam.CFrame=at cam.Focus=at*C(0,0,-30) cam.FieldOfView=80
        elseif looking then
            looking=false cam.CameraType=Enum.CameraType.Custom cam.FieldOfView=70 local ch=player.Character local h=ch and ch:FindFirstChildOfClass("Humanoid") if h then cam.CameraSubject=h end
            for _,p in ipairs(ch and ch:GetDescendants() or {}) do if p:IsA("BasePart") then p.LocalTransparencyModifier=0 end end
        end
        return ride
    end
    -- ===== the shooting gallery: thirty seconds, one taps on the ducks
    local function duckAt(d,now)
        local q=O*C(Luna.TIR.x,0,Luna.TIR.z) local way=d.row==2 and -1 or 1 local u=((d.k*7.6+now*(4.2+d.row*1.5))%38)-19
        local fall=d.down>0 and min(1,(now-d.down)*6) or 0 if d.down>0 and now-d.down>1.7 then d.down=0 fall=0 end
        return q*C(u*way,3.9+d.row*2.5,-8.6-d.row*1.8)*A(-fall*1.5,way>0 and 0 or pi,0)*C(0,.5,0),abs(u)<16.5 and fall==0
    end
    function K.startTir()
        if K.tir or mine() or not K.ducks then return end
        K.tir={t0=clock(),n=0,shots=0} for _,d in ipairs(K.ducks) do d.down=0 end c.freeze(true)
        local cam=workspace.CurrentCamera cam.CameraType=Enum.CameraType.Scriptable
    end
    function K.stopTir(quit)
        local t=K.tir if not t then return end K.tir=nil c.freeze(false)
        if not quit then c.net:FireServer("tir",t.n) end
    end
    function K.shoot(x,y) -- a tap on the screen
        local t=K.tir if not t or clock()-t.t0<1.2 then return end
        local cam=workspace.CurrentCamera local best,near=nil,nil local now=clock() t.shots+=1
        for _,d in ipairs(K.ducks or {}) do local cf,alive=duckAt(d,now) if alive then local p,seen=cam:WorldToViewportPoint(cf.Position) local r=cam.ViewportSize.Y*.052 local e=(p.X-x)^2+(p.Y-y)^2 if seen and e<r*r and (not near or e<near) then best,near=d,e end end end
        if best then best.down=now t.n+=1 c.chime() end
        return best~=nil
    end
    game:GetService("UserInputService").InputBegan:Connect(function(io,done)
        if K.tir and not done and (io.UserInputType==Enum.UserInputType.Touch or io.UserInputType==Enum.UserInputType.MouseButton1) then
            local y=0 pcall(function() y=game:GetService("GuiService"):GetGuiInset().Y end) K.shoot(io.Position.X,io.Position.Y+(type(y)=="number" and y or 0))
        end
    end)
    -- ===== the strip: stop at the line, wait for the green light, drive
    local drag={state="off"}
    K.drag=drag
    local function lights(n,red) for _,l in ipairs(K.lamps or {}) do local on=red and l.i==4 or not red and (n==4 and l.i==4 or n<4 and l.i==n) l.p.Material=on and M.Neon or M.SmoothPlastic l.p.Color=rgb(on and (red and 0xFF3B30 or l.i==4 and 0x35E06A or 0xFFB02E) or 0x2A2C30) end end
    local function rival(on)
        if on and not drag.car and G.trafficModel3 then
            local r=Luna.RIVALS[min(#Luna.RIVALS,(player:GetAttribute("LunaStep") or 0)+1)] drag.r=r
            local side=drag.side task.spawn(function() -- the model is built over a few frames
                local ok,m=pcall(G.trafficModel3,r.car,r.paint) if not ok then warn("[NYD] luna rival: "..tostring(m)) return end if not m then return end
                if drag.state=="off" or drag.car then m:Destroy() return end drag.car=m m:PivotTo(O*C(Luna.STRIP.x-side*Luna.STRIP.lane,.12,Luna.STRIP.start+2)) m.Parent=top
            end)
        elseif not on and drag.car then drag.car:Destroy() drag.car=nil end
    end
    local LONG=Luna.STRIP.start-Luna.STRIP.finish
    function K.way(et,t) -- a car that needs et seconds for the strip: how far it is after t. speeds up less and less
        local k=et*.55 local full=et-k*(1-math.exp(-et/k)) return LONG*(t-k*(1-math.exp(-t/k)))/full
    end
    local function strip(now)
        local v=c.car() local s=Luna.STRIP
        local x,z=v and v.x-X-s.x or 1e6,v and v.z or 0
        local inside=v and not street.on and abs(x)<23
        if drag.state=="off" then
            if inside and abs(z-s.start-4)<26 and abs(math.atan2(sin(v.yaw),cos(v.yaw)))<.4 then
                if not drag.hint then drag.hint=now c.say("СТАНЬТЕ У ЛИНИИ И ОСТАНОВИТЕСЬ  •  402 МЕТРА",4) end
                if abs(v.speed)<2 then drag.still=drag.still or now if now-drag.still>.9 and (not drag.last or now-drag.last>6) then drag.side=x>=0 and 1 or -1 drag.state="ready" drag.t=now+1.4 drag.z=z rival(true) end else drag.still=nil end
            else drag.hint=nil drag.still=nil end
        elseif drag.state=="ready" then
            local q=now-drag.t lights(q<0 and 0 or min(4,1+floor(q/.55)))
            if not inside or abs(z-drag.z)>3.2 then drag.state="off" drag.last=now lights(4,true) rival(false) c.say("ФАЛЬСТАРТ  •  ЖДИТЕ ЗЕЛЁНЫЙ",3) return end
            if q>=1.65 then drag.state="run" drag.t=now drag.moved=nil c.net:FireServer("stage") c.chime() end
        elseif drag.state=="run" then
            local t=now-drag.t if not drag.moved and abs(z-drag.z)>1 then drag.moved=t end
            local far=drag.car and K.way(drag.r.et,max(0,t-.2)) or 0
            if drag.car then drag.car:PivotTo(O*C(s.x-drag.side*s.lane,.12,max(s.finish-430,s.start+2-far))) end
            if not drag.done and z<=s.finish and inside then drag.done=t drag.speed=abs(v.speed) c.net:FireServer("finish",t)
                if K.board then K.board.Text=string.format("%.2f С   •   %d КМ/Ч",t,drag.speed) end c.say(string.format("%.2f С  •  %d КМ/Ч  •  РЕАКЦИЯ %.2f",t,drag.speed,drag.moved or 0),6) end
            if t>40 or (drag.done and t>drag.done+3.5 and (not drag.r or t>drag.r.et+2.5)) or street.on or not inside and not drag.done then drag.state="off" drag.last=now drag.done=nil drag.still=nil lights(0) rival(false) end
        end
    end
    -- ===== R120: a lap against the clock: over the line it begins, ten gates, over the line it ends and begins again
    local lap={i=0} K.lap=lap
    local function clockText(t) return string.format("%d:%05.2f",floor(t/60),t%60) end
    local function circuit(now)
        local v=c.car() if not v or street.on then lap.x=nil lap.i=0 lap.t=nil return end
        local x,z=v.x-X,v.z local ax,az=lap.x,lap.z lap.x,lap.z=x,z if not ax or abs(x-ax)+abs(z-az)>70 then lap.i=0 lap.t=nil return end
        if Luna.through(1,ax,az,x,z) then
            if lap.t and lap.i==#Luna.GATES then
                local t=now-lap.t local best=player:GetAttribute("LunaLap") c.net:FireServer("lapped",t) c.chime() lap.last=t lap.show=now+5 lap.delta=best and t-best or nil
                task.delay(.35,function() if lap.t then c.net:FireServer("lap",now) end end) -- the next one starts at once, after the server has counted this one
            else c.net:FireServer("lap") if not lap.t then lap.show=nil end end
            lap.t,lap.i=now,1 return
        end
        if not lap.t then return end
        local g=Luna.GATES[lap.i+1] if g and Luna.through(lap.i+1,ax,az,x,z) then lap.i+=1 if lap.i%3==0 then c.net:FireServer("gate",lap.i) end end
        local p=Luna.LAP[g or 1] if (p.x-x)^2+(p.z-z)^2>620^2 or now-lap.t>180 then lap.t=nil lap.i=0 end
    end
    -- through the burning hoop: the way of the car since the last frame crosses its plane
    local lastZ,hoopAt=nil,-99
    local function hoop(now)
        local v=c.car() if not v or street.on then lastZ=nil return end
        local h=Luna.HOOP local z=v.z local y=(v.tumble and v.tumble.b and v.tumble.b.p.Y or v.y or 0)+2
        if lastZ and (lastZ-h.z)*(z-h.z)<=0 and lastZ~=z and abs(z-lastZ)<60 and (v.x-X-h.x)^2+(y-h.y)^2<13^2 and now-hoopAt>3 then hoopAt=now c.net:FireServer("hoop") K.hoops=(K.hoops or 0)+1 end
        lastZ=z
    end
    c.net.OnClientEvent:Connect(function(what,a,b)
        if what=="tir" then K.startTir() elseif what=="won" then c.say((b or "")..(a and a>0 and "  •  +$"..a or ""),5) c.chime() end
    end)
    c.net:FireServer("hello")
    -- ===== every frame
    local frame,nextLook,salute=0,0,nil
    function K.tick(at,dt)
        frame+=1 local now=clock() local x,z=at.X-X,at.Z
        local dx,dz=max(0,Luna.LAND[1]-x,x-Luna.LAND[3]),max(0,Luna.LAND[2]-z,z-Luna.LAND[4]) local far2=dx*dx+dz*dz
        if not K.ready then if frame%30==0 then local all=true for _,a in ipairs(Luna.ASSETS) do if not kit(a[1]) then all=false break end end if all then silhouettes() end end
        elseif far2<2600^2 then rides(now,far2,frame) riders(now) end
        if frame%15==0 and K.ready then
            zone("park",far2<(K.zones.park and 760 or 620)^2 and z<2300) zone("south",far2<(K.zones.south and 760 or 620)^2 and z>1500)
            K.active=far2<700^2
            local ix,iz=x-Luna.ISLE.x,z-Luna.ISLE.z local isle2=ix*ix+iz*iz zone("isle",isle2<(K.zones.isle and 1000 or 860)^2)
            local hh=G.light and G.light.hour and G.light.hour() or 12 local dark=hh>=17.6 or hh<6.2 if dark~=K.dark then K.dark=dark for _,q in ipairs(K.lit or {}) do q.p.Transparency=dark and 0 or 1 end for _,r in ipairs(K.rays or {}) do r.Enabled=dark end end
            hue=(hue+.02)%1 if far2<2600^2 and frame%30==0 and wheel then for _,q in ipairs(wheel.rim) do if q.name=="led" then q.p.Color=Color3.fromHSV(hue,.62,1) elseif q.name=="ledb" then q.p.Color=Color3.fromHSV((hue+.45)%1,.55,1) end end end
            if K.music then local v=G.muted and 0 or .3 if K.music.Volume~=v then K.music.Volume=v end end
            local h=G.light and G.light.hour and G.light.hour() -- a salute over the water every evening
            if h and h>=21 and h<21.35 and far2<2600^2 then if not salute and G.rise and G.rise.salute then salute=true G.rise.salute({mid=O*C(-3350,0,1500),y=40}) task.delay(3,function() G.rise.salute({mid=O*C(-3340,0,2100),y=60}) end) end elseif h and h>22 then salute=nil end
        end
        if K.dark and K.lantern and (frame%2==0 or (G.quality or 2)>=3) then K.lantern.CFrame=C(K.lantern.Position)*A(0,now*.5%(2*pi),0) end
        local ride=eyes(now)
        if K.ducks and (K.tir or far2<1 and frame%2==0) then
            table.clear(parts) table.clear(frames) for _,d in ipairs(K.ducks) do push(d.list,(duckAt(d,now))) end if #parts>0 then workspace:BulkMoveTo(parts,frames,Enum.BulkMoveMode.FireCFrameChanged) end
        end
        if K.tir then
            local left=30-(now-K.tir.t0) local cam=workspace.CurrentCamera cam.CameraType=Enum.CameraType.Scriptable cam.CFrame=CFrame.lookAt((O*C(Luna.TIR.x,8.6,Luna.TIR.z+10)).Position,(O*C(Luna.TIR.x,8.2,Luna.TIR.z-10)).Position) cam.FieldOfView=70
            head.Text="УТКИ: "..K.tir.n.."     "..max(0,math.ceil(left)).." С" if left<=0 or not K.ducks then K.stopTir(false) end
        elseif ride then
            local t=ride~="wheel" and since(ride,now) or 1 head.Text=t<0 and "ПОЕХАЛИ ЧЕРЕЗ "..math.ceil(-t) or ""
        end
        if far2<1 and lap.t and not K.tir and not ride then
            local best=player:GetAttribute("LunaLap") head.Text=lap.show and now<lap.show and "КРУГ  "..clockText(lap.last)..(lap.delta and string.format("   %+.2f",lap.delta) or "") or clockText(now-lap.t)..(best and "   ЛУЧШИЙ  "..clockText(best) or "   ДО ЛИНИИ")
        end
        if K.boards and frame%30==0 then local t=workspace:GetAttribute("LunaTop") local words=t and "РЕКОРД  "..clockText(t).."  "..tostring(workspace:GetAttribute("LunaTopName") or "") or "APEX ISLAND  •  КРУГ НА ВРЕМЯ" if words~=K.boardAt then K.boardAt=words for _,b in ipairs(K.boards) do b.Text=words end end end
        local laps=far2<1 and lap.t~=nil and ride==nil and K.tir==nil if K.lapY~=laps then K.lapY=laps head.Position=UDim2.new(.5,0,0,laps and 150 or 70) end
        local show=(ride or K.tir)~=nil or laps if gui.Enabled~=show then gui.Enabled=show end
        if show then local s=workspace.CurrentCamera.ViewportSize scale.Scale=math.clamp(min(s.X/900,s.Y/520),.6,1.25) out.Visible=not laps or ride~=nil or K.tir~=nil view.Visible=ride~=nil and ride~="wheel" out.Text=K.tir and "ЗАКОНЧИТЬ" or "СОЙТИ" out.Position=UDim2.new(.5,view.Visible and 94 or 0,1,-34) head.Visible=head.Text~="" end
        if far2<1 then strip(now) hoop(now) if Luna.LAPS then circuit(now) end elseif drag.state~="off" then drag.state="off" rival(false) end
    end
    return K
end
return Park
