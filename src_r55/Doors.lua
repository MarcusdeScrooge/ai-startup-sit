-- R169. How the doors of a car open: most swing out, those of the hypercars go up, those of SILVER SHADE open backwards. And the show: beside the own
-- standing car one throws both doors open, everybody around sees it.
local Doors={}
local C,V,A=CFrame.new,Vector3.new,CFrame.Angles
local abs,min,max,clamp=math.abs,math.min,math.max,math.clamp
-- by the kind of the kit (looked at by eye in tools/cars/doors.py: no piece goes through the roof or the road)
Doors.KIND={tempesta="lift",rivolto="lift",valor="lift",spectra="lift",agerra="wing",bolide="wing",nevara="wing",uno="wing",serafina="wing",wraith="coach"}
Doors.OPEN=1.05
function Doors.kind(name) return Doors.KIND[(name or ""):match("^(%w-)_") or ""] end
-- the turn of a door round its hinge (the hinge frame stands on the floor at the front edge): h {x,z,z1,y0,y1}; a: how far open; hang: how far a blow has pulled it out
function Doors.turn(name,h,side,a,hang)
    local s=side=="L" and -1 or 1 local kind=Doors.kind(name) local k=min(1,a/Doors.OPEN) hang=hang or 0
    if not kind or not h.y1 or hang>a then return A(0,s*max(a,hang),0) end
    local high=h.y1-h.y0
    if kind=="lift" then local p=V(0,h.y0+high*.42,.25) return C(p+V(s*.10*k,0,0))*A(0,s*.07*k,0)*A(-a*.98,0,0)*C(-p)
    elseif kind=="wing" then local p=V(-h.x*.04,h.y0+high*.72,.30) return C(p+V(s*.15*k,.10*k,0))*A(-a*.80,0,0)*A(0,0,s*a*.42)*C(-p)
    else local p=V(0,0,(h.z1 or h.z+5)-h.z) return C(p)*A(0,-s*a,0)*C(-p) end
end
function Doors.install(G) G.doorTurn=Doors.turn end
-- ===================================================================== server: the word of the owner goes to everybody
-- c: store,rootOf(p),carAt
function Doors.server(c)
    local S={} local net=Instance.new("RemoteEvent") net.Name="DoorsNet" net.Parent=c.store local last={}
    function S.set(p,on)
        local now=os.clock() if now-(last[p] or -9)<.25 then return false end last[p]=now
        if on then local r=c.rootOf(p) local at=c.carAt[p] if not (r and at and p:GetAttribute("OnFoot")==true and not p:GetAttribute("NoCar") and ((r.Position-at)*V(1,0,1)).Magnitude<34) then return false end end
        local want=on and true or nil if p:GetAttribute("CarShow")~=want then p:SetAttribute("CarShow",want) end return true
    end
    net.OnServerEvent:Connect(function(p,on) S.set(p,on==true) end) game:GetService("Players").PlayerRemoving:Connect(function(p) last[p]=nil end)
    return S
end
-- ===================================================================== on the device
-- c: G,player,street,store,flow,rig() -> rig,v; sound(at)
function Doors.client(c)
    local G,player,street=c.G,c.player,c.street local K={on=false,a=0} local net
    task.spawn(function() net=c.store:WaitForChild("DoorsNet",60) end)
    local function can(rig) local s=rig and rig.skin return s and s.poseDoor and s.meta and s.meta.doors and not s.meta.doorStatic and s.meta.doors.L~=nil end K.can=can
    function K.owner(uid) return game:GetService("Players"):GetPlayerByUserId(uid) end
    -- the second line of the card beside the car
    function K.prompt(holder)
        local q=Instance.new("ProximityPrompt") q.Name="ShowCar" q.Style=Enum.ProximityPromptStyle.Custom q.ActionText="Открыть двери" q.ObjectText="Показать машину" q.HoldDuration=0 q.KeyboardKeyCode=Enum.KeyCode.G q.GamepadKeyCode=Enum.KeyCode.DPadUp
        q.MaxActivationDistance=16 q.RequiresLineOfSight=false q.Enabled=false q.Triggered:Connect(function() K.set(not K.on) end) q.Parent=holder K.q=q return q
    end
    function K.set(on)
        local rig=c.rig() if on and not can(rig) then return false end if K.on==on then return true end K.on=on if K.q then K.q.ActionText=on and "Закрыть двери" or "Открыть двери" end
        if net then net:FireServer(on) end if c.sound then c.sound(on) end return true
    end
    function K.shut() if K.on then K.set(false) end end
    local function near(a,to,dt) local d=to-a return abs(d)<.004 and to or a+d*min(1,dt*6.5) end
    -- every frame: G.doors.tick(dt)
    function K.tick(dt)
        local rig,v=c.rig()
        if K.q and K.q.Parent then local on=can(rig) and street.on and not street.menu and not G.limbo and not player:GetAttribute("NoCar") and not player:GetAttribute("InStore") and not player:GetAttribute("InApartment") if K.q.Enabled~=(on==true) then K.q.Enabled=on==true end end
        if rig~=K.rig then K.rig=rig K.a=0 if K.on then K.set(false) end end
        if K.on and (not street.on or not v or abs(v.speed or 0)>1 or v.wreck) then K.set(false) end
        if K.a~=0 or K.on then
            local was=K.a K.a=near(K.a,K.on and Doors.OPEN or 0,dt) local s=rig and rig.skin
            if s and s.open then local moved=K.a~=was for _,side in ipairs({"L","R"}) do if not (side=="L" and s.swinging) and s.open[side]~=K.a then s.open[side]=K.a s:poseDoor(side) moved=true end end if moved and G.glideForget and rig.body then G.glideForget(rig.body) end end
        end
        -- the cars of the others
        for uid,a in pairs(c.flow.remote or {}) do
            local owner=a.obj and K.owner(uid) local to=owner and owner:GetAttribute("CarShow")==true and Doors.OPEN or 0 local cur=a.shown==a.obj and a.show or 0
            if a.obj and (to~=cur or a.shown~=a.obj and to>0) then a.shown=a.obj cur=near(cur,to,dt) a.show=cur G.trafficDoor(a.obj,"L",cur) G.trafficDoor(a.obj,"R",cur) if G.glideForget then G.glideForget(a.obj) end end
        end
    end
    G.doors=K return K
end
return Doors
