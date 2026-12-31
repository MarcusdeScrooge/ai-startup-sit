-- R146: one sees who drives. A player behind the wheel used to be nowhere: the server keeps his body under the city, the car went about
-- empty. Here every device puts a figure of him (module Peds: his own body, clothes, hair and hat as plain parts) on the seat of his car,
-- the hands on the wheel, which they turn. One's own car too: from outside the whole man, from the seat the arms only.
local Aboard={}
local V,C,A=Vector3.new,CFrame.new,CFrame.Angles
local function G3(h) return Color3.fromRGB(math.floor(h/65536)%256,math.floor(h/256)%256,h%256) end
local min,max,abs,clamp=math.min,math.max,math.abs,math.clamp
Aboard.NEAR={90,130,190,260} -- studs, by the quality of the picture
Aboard.MOST={3,5,8,12}
local ARMS={LeftUpperArm=true,LeftLowerArm=true,LeftHand=true,RightUpperArm=true,RightLowerArm=true,RightHand=true}
local TOP={Shirt=true,TShirt=true,Jacket=true,Sweater=true,DressSkirt=true} local LEG={Pants=true,Shorts=true}
local WEAR={{0x2A2E36,0x22262E},{0x3B4454,0x23272E},{0x564638,0x2B2F38},{0x2F3D36,0x26282C},{0x4A2E33,0x24262B},{0x7A7F86,0x2B3344}}
-- where the wheel and the seat of a kit are: the figures the cars of the street carry with them (Geometry.trafficModel3), for one's own car
function Aboard.marks(meta,body)
    local d=meta.doors and meta.doors.L local dim=meta.dims local st=meta.steer
    local wheel=st and V(st.c[1],st.c[2],st.c[3]) or V(d and d.x*.45 or -dim.width*.18,d and d.y0+(d.y1-d.y0)*.47 or dim.height*.52,d and d.z+(d.z1-d.z)*.30 or -1.7)
    local exact=st~=nil if not exact then for _,e in ipairs(body or {}) do if e.kind=="helm" then wheel=e.cf.Position exact=true break end end end
    local t={NYDDriverDims=V(dim.width,dim.height,dim.rear-dim.front),NYDDriverWheel=wheel,NYDDriverRadius=st and st.r or .64,NYDDriverWheelMeasured=exact,
        NYDDriverSeatZ=meta.driverSeat and meta.driverSeat.z or wheel.Z+clamp(dim.height*.31,1.25,1.7)}
    return {GetAttribute=function(_,n) return t[n] end}
end
-- what of him has changed since his figure was made
function Aboard.sign(ch)
    local n,u,s=0,ch:FindFirstChild("NYDUniform")~=nil,"" for _,q in ipairs(ch:GetChildren()) do if q:IsA("Accessory") then n+=1 elseif q:IsA("Shirt") then s..=q.ShirtTemplate elseif q:IsA("Pants") then s..=q.PantsTemplate end end
    return n..(u and "u" or "-")..s
end
-- a copy for the workshop of figures. Clothes that bend with the body cannot come along: their colour stands in for them
function Aboard.copy(ch,uid)
    local was=ch.Archivable ch.Archivable=true local ok,q=pcall(function() return ch:Clone() end) ch.Archivable=was if not ok or not q then return end
    local top,legs=false,false
    for _,d in ipairs(q:GetDescendants()) do
        if d:IsA("Tool") or d:IsA("LuaSourceContainer") or d:IsA("BillboardGui") or d:IsA("Sound") or d:IsA("ForceField") or d:IsA("ParticleEmitter") then d:Destroy()
        elseif d:IsA("BasePart") then d.LocalTransparencyModifier=0 d.Anchored=true
        elseif d:IsA("Accessory") and d:FindFirstChildWhichIsA("WrapLayer",true) then local k=d.AccessoryType.Name if TOP[k] then top=true elseif LEG[k] then legs=true end end
    end
    if (top or legs) and not q:FindFirstChildOfClass("Shirt") then
        local w=WEAR[(uid or 1)%#WEAR+1]
        for _,p in ipairs(q:GetChildren()) do if p:IsA("BasePart") then
            if top and (p.Name=="UpperTorso" or p.Name:find("UpperArm") or p.Name:find("LowerArm")) then p:SetAttribute("Skin",G3(w[1])) elseif (legs or top) and (p.Name=="LowerTorso" or p.Name:find("UpperLeg") or p.Name:find("LowerLeg")) then p:SetAttribute("Skin",G3(w[2])) end
        end end
    end
    return q
end
-- c: G,player,players,street,flow,parent,Motors,car() -> v,rig,index(),hidden() -> true: garage, studio; cabin() -> true: the view from the seat
function Aboard.client(c)
    local G,player,street,flow=c.G,c.player,c.street,c.flow
    local K={list={},made=0,errors=0}
    local folder=Instance.new("Folder") folder.Name="NYDAboard" folder.Parent=c.parent
    local pool=G.driverPool
    local function drop(o) if o.rec then o.rec.model:Destroy() o.rec=nil end o.sat=nil end
    -- the car a player drives, as this device shows it: its frame, what stands for the marks of its seat, the angle of its wheel
    local function carOf(p)
        if p==player then
            if street.on or c.hidden() or G.blown or G.limbo then return end
            local v,rig=c.car() local m=c.Motors[c.index()] if not rig or not rig.body or not rig.body.PrimaryPart or not rig.kit or not rig.kit.meta or not rig.kit.meta.dims or not m or m.cannon then return end
            if K.rig~=rig then K.rig=rig K.marks=Aboard.marks(rig.kit.meta,rig.kit.body) end
            return rig.body.PrimaryPart.CFrame,K.marks,-(v.steer or 0)*1.7,rig
        end
        local a=flow.remote[p.UserId] if not a or not a.obj or not a.obj.Parent or a.boomed then return end
        local m=c.Motors[a.kind] if not m or m.cannon then return end
        return a.obj:GetPivot(),a.obj,-(a.vw or 0)*.55,a.obj
    end
    local function build(o)
        if K.busy then return end K.busy=true
        task.spawn(function()
            local ok,why=pcall(function()
                local ch=o.p.Character local h=ch and ch:FindFirstChildOfClass("Humanoid") if not ch or not h or not ch:FindFirstChild("Head") then o.wait=os.clock()+1 return end
                local sign=Aboard.sign(ch) local q=Aboard.copy(ch,o.p.UserId)
                local rec=q and pool.background(function(rest) return pool:figure(q,rest) end) if q then q:Destroy() end
                if not rec then -- an avatar of another build: somebody of the city sits in for him
                    local f=game:GetService("ReplicatedStorage"):FindFirstChild("MidtownPeople") local l=f and f:GetChildren() or {} local m=l[o.p.UserId%max(1,#l)+1] rec=m and pool.background(function(rest) return pool:figure(m,rest) end)
                end
                if not rec then o.wait=os.clock()+5 return end
                for _,x in ipairs(rec.parts) do x.CastShadow=false x.CanQuery=false end
                if K.list[o.p]~=o then rec.model:Destroy() return end
                drop(o) o.rec=rec o.ch=ch o.sign=sign K.made+=1 rec.model.Name="Driver" rec.model:SetAttribute("NYDPlayer",o.p.UserId)
            end)
            if not ok then K.errors+=1 K.last=why o.wait=os.clock()+6 end K.busy=false
        end)
    end
    local function scan(eye)
        local q=clamp(G.quality or 2,1,4) local near={}
        for _,p in ipairs(c.players()) do
            if p:GetAttribute("OnFoot")~=true and not p:GetAttribute("Ride") and p.Character and (p:GetAttribute("CarHealth") or 100)>0 then local cf=carOf(p) local d=cf and (cf.Position-eye).Magnitude if d and d<Aboard.NEAR[q]+(K.list[p] and 15 or 0) then near[#near+1]={p=p,d=p==player and 0 or d} end end
        end
        table.sort(near,function(a,b) return a.d<b.d end)
        local keep={} for i=1,min(#near,Aboard.MOST[q]) do local p=near[i].p keep[p]=true local o=K.list[p] if not o then o={p=p,angle=0,drawn=9} K.list[p]=o end
            if o.rec and (o.ch~=p.Character or o.sign~=Aboard.sign(p.Character)) and not K.busy then o.stale=true end
            if (not o.rec or o.stale) and not K.busy and os.clock()>(o.wait or 0) then o.stale=nil o.wait=os.clock()+1.5 build(o) end end
        for p,o in pairs(K.list) do if not keep[p] then
            if not p.Parent or not p.Character then drop(o) K.list[p]=nil elseif o.rec then if o.rec.model.Parent then o.rec.model.Parent=nil end o.idle=(o.idle or 0)+1 if o.idle>60 then drop(o) K.list[p]=nil end else K.list[p]=nil end
        else K.list[p].idle=nil end end
    end
    -- the arms alone, seen from the seat
    local function bare(o,on)
        if o.bare==on then return end o.bare=on
        for _,p in ipairs(o.rec.parts) do p.LocalTransparencyModifier=on and not ARMS[p.Name] and 1 or 0 end
    end
    -- who that is: a name over the cars of the others, that of a friend and of one's own gang through the walls too
    local plates={} K.plates=plates
    local function cash(n) return "$"..tostring(math.floor(n)):reverse():gsub("(%d%d%d)","%1,"):reverse():gsub("^,","") end
    local function names()
        local seen={}
        for _,q in ipairs(G.folk and G.folk() or {}) do local p=q.p local a=flow.remote[q.uid]
            if p and p:GetAttribute("OnFoot")~=true and a and a.obj and a.obj.Parent and a.obj.PrimaryPart and not a.boomed then
                seen[p]=true local o=plates[p]
                if not o or not o.g.Parent then
                    local g=Instance.new("BillboardGui") g.Name="NYDName" g.Size=UDim2.fromOffset(190,36) g.LightInfluence=0 g.MaxDistance=240 g.Parent=player:FindFirstChild("PlayerGui")
                    local function row(y,h,s) local t=Instance.new("TextLabel") t.BackgroundTransparency=1 t.Position=UDim2.fromOffset(0,y) t.Size=UDim2.new(1,0,0,h) t.Font=Enum.Font.GothamBlack t.TextSize=s t.TextStrokeTransparency=.35 t.Text="" t.Parent=g return t end
                    o={g=g,a=row(16,19,14),b=row(0,16,13)} plates[p]=o
                end
                local part=a.obj.PrimaryPart if o.part~=part then o.part=part local d=a.obj:GetAttribute("NYDDriverDims") o.g.Adornee=part o.g.StudsOffsetWorldSpace=V(0,(d and d.Y or 4.7)+1.6,0) end
                local price=p:GetAttribute("Price") or 0 local key=q.name..q.color..q.stars..price..tostring(q.near) if o.key~=key then o.key=key o.g.AlwaysOnTop=q.near and true or false o.a.Text=q.name..(q.stars>0 and "  "..string.rep("★",q.stars) or "") o.a.TextColor3=G3(q.color) o.b.Text=price>0 and "ЗА ГОЛОВУ "..cash(price) or "" o.b.TextColor3=G3(0xFFC24A) end
            end
        end
        for p,o in pairs(plates) do if not seen[p] then o.g:Destroy() plates[p]=nil end end
    end
    function K.tick(dt)
        if not pool then pool=G.driverPool if not pool then return end end
        local now=os.clock() local cam=workspace.CurrentCamera
        if now>(K.at or 0) then K.at=now+.4 scan(cam.CFrame.Position) names() end
        for p,o in pairs(K.list) do local rec=o.rec if rec and not o.idle then
            local cf,marks,angle,car=nil,nil,nil,nil if p:GetAttribute("OnFoot")~=true then cf,marks,angle,car=carOf(p) end
            if not cf then if rec.model.Parent then rec.model.Parent=nil end
            else
                if o.sat~=car then o.sat=car o.angle=0 o.drawn=9 pool:sit(rec,marks) end
                if rec.model.Parent~=folder then rec.model.Parent=folder end
                o.angle+=(clamp(angle,-.95,.95)-o.angle)*min(1,dt*10)
                if abs(o.angle-o.drawn)>.025 and now>(o.next or 0) then o.next=now+.045 o.drawn=o.angle pool:steer(rec,o.angle) end
                bare(o,p==player and c.cabin()==true)
                pool:place(rec,cf*rec.at)
            end
        end end
    end
    function K.of(p) local o=K.list[p] return o and o.rec and o.rec.model.Parent and o.rec or nil end
    function K.clear() for p,o in pairs(K.list) do drop(o) K.list[p]=nil end end
    return K
end
return Aboard
