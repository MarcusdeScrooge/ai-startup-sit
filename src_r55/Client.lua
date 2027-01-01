-- NEW YORK: NO RULES  |  Manhattan
local Players=game:GetService("Players")
local player=Players.LocalPlayer
local input=game:GetService("UserInputService")
local run=game:GetService("RunService")
local lighting=game:GetService("Lighting")
local root=game:GetService("ReplicatedStorage"):WaitForChild("Apex")
local function module(name) return require(root:WaitForChild(name)) end
local G=module("Geometry")
module("Doors").install(G) module("Panels").install(G) -- R103: bonnets, boots and bumpers that come loose
module("Dents").install(G) -- R81: crushed bodies, lamps and panes
local Shell=module("Shell")
-- R102: where the automatic graphics begin. A tablet used to begin on MEDIUM and had to drive for two minutes to win its ULTRA back.
-- The size of the screen tells the new iPad Pro (1376x1032, 1210x834) and big tablets from phones; the level a device has held is remembered.
function G.device(w,h,touch)
    local a,b=math.floor(math.min(w,h)+.5),math.floor(math.max(w,h)+.5)
    if not touch then return 3,2 end
    if a==1032 or a==834 and b==1210 then return 4,3 end
    if a>=1000 then return 3,3 end
    if a>=740 and b<=1600 then return 3,2 end
    return 2,1
end
do
    local cam=workspace.CurrentCamera local t=os.clock()
    while cam and cam.ViewportSize.X<50 and os.clock()-t<2 do task.wait() end
    local vp=cam and cam.ViewportSize or Vector2.new(1280,720)
    G.auto,G.autoFloor=G.device(vp.X,vp.Y,input.TouchEnabled)
end
G.autoBase=G.auto
-- R136: a phone (a small touch screen, whatever its processor) stays warm and runs for hours on a level below the highest
do local vp=workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize or Vector2.new(1280,720) if input.TouchEnabled and math.min(vp.X,vp.Y)<740 then G.autoTop=3 end end
G.quality=G.auto
G.effects,G.shake,G.distance,G.density,G.range=true,true,2,3,3
G.motion=1 -- R55: movement of the camera, 0 calm, 1 normal, 2 vivid (G.shake = not calm)
G.automatic=true
G.autoBudget,G.autoFoot={fast=true,floor=G.autoFloor,top=G.autoTop,quick=G.autoTop and 2},{fast=true,floor=G.autoFloor,top=G.autoTop,quick=G.autoTop and 2}
local channel=root:WaitForChild("Drivers")
-- Report script errors to the server's error log (R45); a few per session, duplicates once.
do
    local sent,count={},0
    game:GetService("ScriptContext").Error:Connect(function(message,trace)
        local key=tostring(message):sub(1,160)
        if sent[key] or count>=20 then return end
        sent[key]=true count+=1
        pcall(function() channel:FireServer("err",tostring(message):sub(1,300).." | "..tostring(trace or ""):sub(1,200)) end)
    end)
end
local function save()
    local held=G.autoHeld or {0,0}
    local code=held[1]*1000000+held[2]*10000000+(G.automatic and 0 or G.quality)*100000+(G.effects and 10000 or 0)+(G.motion or 1)*1000+G.distance*100+G.density*10+G.range
    channel:FireServer("prefs",code)
    G.changed=true
end
local function readSettings()
    if G.changed then return end
    local n=player:GetAttribute("NYD_Video")
    if type(n)~="number" then return end
    local function digit(power)return math.floor(n/power)%10 end
    G.effects,G.motion=digit(10000)==1,digit(1000) G.shake=G.motion>0
    G.distance,G.density,G.range=digit(100),digit(10),digit(1)
    G.automatic=digit(100000)==0
    -- the level that held last time, for touch screens and for the others; never more than one below what the screen promises
    G.autoHeld={digit(1000000),digit(10000000)}
    local was=G.autoHeld[input.TouchEnabled and 1 or 2] if was>0 then G.auto=math.clamp(was,math.max(1,G.autoBase-1),G.autoTop or 4) end
    G.quality=G.automatic and G.auto or digit(100000)
end
pcall(readSettings)
G.winter=workspace:GetAttribute("NYDWinter")==true or workspace:GetAttribute("NYDWinter")==nil and module("Winter").on(workspace:GetServerTimeNow())
local R=module("Region")
if G.winter then for _,p in ipairs(R.places) do if p.title=="Rockefeller Center" then p.desc="Новогодняя ёлка   •   подарок каждый день, снежки" end end end
G.debrisSurface=function(x,z) if R.space then return R.space.sample(x,z) end end
local D=module("Dynamics")
local Motors=module("Motors")
G.motors=Motors
G.garageCount=0 for _,m in ipairs(Motors) do if not m.hidden and not m.auctionOnly then G.garageCount+=1 end end
local Cars=module("Coachwork")
local UI=module("Display")
R.extra=module("Life").spots(R) G.lineAt=module("Life").at
local V,C,A=Vector3.new,CFrame.new,CFrame.Angles
local pi,sin,cos,abs,min,max=math.pi,math.sin,math.cos,math.abs,math.min,math.max
local clamp=math.clamp
local palette={0xEF590E,0x1265E0,0x097565,0xF2B30C,0xD41F42,0xDBE4E6,0x343B4B,0x9E59D9,0x0E1014,0x5E1226,0x123A2A,0xC39A45} -- R53: black, burgundy, racing green, gold
for _,q in ipairs(module("Career").paints) do palette[#palette+1]=q[2] end -- R55: colours that come with levels
for _,q in ipairs(module("Season").paints) do palette[#palette+1]=q[1] end -- R114: colours of the seasons
local camera=workspace.CurrentCamera
while not camera do task.wait() camera=workspace.CurrentCamera end
local function takeCamera()
    camera=workspace.CurrentCamera or camera
    camera.CameraType=Enum.CameraType.Scriptable
end
takeCamera()
local ready=false
local command
local ui=UI.create(G,player,input,R,palette,function(k) if ready then command(k) end end)
ui:layout(camera.ViewportSize.X,camera.ViewportSize.Y)
G.opening=shared.NYDOpening if G.opening and not G.opening.done then G.opening.G=G else G.opening=module("Opening").new(G,player) end -- R174: it has been standing there since the first second (module First)
ui:progress(.02)
task.spawn(function()
    local mod=player:WaitForChild("PlayerScripts"):WaitForChild("PlayerModule",12)
    if mod and (player:GetAttribute("ShopVisit") or 0)==0 and not player:GetAttribute("OnFoot") then pcall(function()require(mod):GetControls():Disable() end) end
end)
pcall(function()
    game:GetService("StarterGui"):SetCoreGuiEnabled(Enum.CoreGuiType.PlayerList,false)
    game:GetService("StarterGui"):SetCoreGuiEnabled(Enum.CoreGuiType.Backpack,false)
end)
task.wait()
-- R55: light, air, clouds and weather live in the module Skies (looks by the hour, all tuned together)
local light=module("Skies").new(G,player) light.views={aurora=true} for _,f in ipairs(R.flats) do if f.room then light.views[f.id]=true end if module("Estate").tier[f.id]==8 then light.views["park:"..f.id]=true end end -- R92: painted rooms over the living city
local glow,rays,blur=light.glow,light.rays,light.blur
G.light=light
-- Car materials (PBR): glossy clear coat, mirror chrome, brushed rims, matte rubber and trim, carbon for the workshop. The white
-- colour map is tinted by each part's Color. R57: a running game may not write the maps of a MaterialVariant (the engine refuses:
-- "lacking capability Plugin"), so until now every car fell back to plain plastic. The variants now live in the place file
-- (build.py writes them into MaterialService); here it is only checked that they are there.
pcall(function()
    local service=game:GetService("MaterialService")
    G.carVariants=service:FindFirstChild("NYDCarPaint")~=nil
    G.carbonVariants=service:FindFirstChild("NYDForged")~=nil and service:FindFirstChild("NYDTwill")~=nil
end)
G.lampLight=module("Lamps")
do local Works=module("Works") G.lowerBy=Works.lower G.testWorks=Works G.tune=Works.tune G.beamColor=Works.beam
    function G.dressMods(p,e,m,asset)
        if G.workshopCapture and G.workshopCaptureThread==coroutine.running() then
            local r=Works.capture(p,e,asset) if r then G.workshopCapture[#G.workshopCapture+1]=r end
        end
        Works.dress(G,p,e,m,asset)
    end
end
local adaptation=0
local day=light.day
local function applyDay(force) light.apply(force) end
G.dayClock=light.clock
applyDay(true)
task.spawn(function()
    local tick=0
    while true do
        task.wait(.1)
        local ok,err=pcall(applyDay)
        if not ok then warn("day cycle: "..tostring(err)) task.wait(5) end
        tick=tick+1
        if tick%10==0 then
            pcall(function()
                local text=G.dayClock()
                if ui.clock then ui.clock.Text=text end
                if ui.mapClock then ui.mapClock.Text=string.format("%02d:%02d",math.floor(day.hour),math.floor(day.hour%1*60)) end
            end)
        end
    end
end)
local skyId=8
G.testMix=module("Mix")
local mix=G.testMix.create(game:GetService("SoundService"))
local scene=workspace:WaitForChild("ApexWorld")
local ny=G.group(scene,"Manhattan")
local venueModule=module("Venues")
local district=module("Midtown").build(G,R,ny,function(f)ui:progress(f*.6)end)
local function show(x,z,initial,ax,az)
    ny.Parent=scene
    district(x,z,initial,ax,az)
end
local crowds=module("Peds").crowd(G,R,ny)
G.airport=module("Airport").client(G,R,ny,module("Peds"))
local shops=venueModule.connect(G,R,player,ny,root,ui)
local visiting=false
local vehicles=G.group(workspace,"Cars")
local effects=module("Wreck").new(G,R,vehicles)
G.eye=function() return camera end
G.driverPool=module("Peds").driverPool(G,ny)
local flow=module("Traffic").new(G,R,vehicles,root:WaitForChild("Drivers"),player.UserId,module("Chase").graph(R))
local headlamps
local garage,index,route,timed,paint=true,1,4,false,1
local spec,rig,car
local now,score,nextDetail,accum=0,0,0,0
local trial={active=false}
local best={}
local v=D.start(R.routes[route].start)
local cameraMode=1 local VIEWS={3,1,2,5} -- R117: from the eyes of the driver; the button goes on to the chase, the panorama, the bonnet
local function ownView() local i=G.arms and G.arms.carView and G.arms.carView() or 2 return VIEWS[i] or 1 end
local motion=module("Motion").new({G=G,R=R,D=D,player=player,ui=ui,mix=mix,spec=function() return spec end,busy=function() return ui:key("gas") or ui:key("brake") end,
    lens=light.blur,photo=function() return G.photo and G.photo.active end,lensBack=function()
        local b=light.blur b.FarIntensity=.245 b.NearIntensity=.047 b.InFocusRadius=16 b.FocusDistance=28 b.Enabled=G.lensGarage~=nil and G.lensGarage()
    end})
G.move=motion
local orbit,orbitHold,drag,dragX=-.79,0,nil,0
local stick,rt,lt=0,0,0
local down={}
local zoom,elevation,dragY=25,6.1,0
function G.lensGarage() return G.effects and garage and not G.studio and G.quality>=3 or false end
local function prefs()
    local studio=garage and G.studio
    glow.Enabled=G.effects and G.quality>1 and not studio
    rays.Enabled=G.effects and G.quality>1 and not studio
    lighting.GlobalShadows=G.quality>1
    blur.Enabled=G.lensGarage()
    if G.studioLights then G.studioLights() end
end
local button=Enum.KeyCode
local keyboard={
    [button.B]="skeleton",[button.P]="stats",[button.V]="inspect",[button.C]="view",[button.G]="garage",[button.R]="reset",[button.L]="lamps",[button.N]="audio",[button.M]="map",[button.J]="music",[button.H]="hop",[button.ButtonL1]="music",
    [button.ButtonY]="view",[button.ButtonB]="garage",[button.ButtonR1]="reset"
}
local inMenu={
    [button.B]="skeleton",[button.L]="lamps",
    [button.K]="test",[button.ButtonY]="test",[button.Right]="next",[button.D]="next",[button.DPadRight]="next",
    [button.Left]="prev",[button.A]="prev",[button.DPadLeft]="prev",
    [button.Return]="start",[button.ButtonA]="start",[button.Space]="start",
    [button.M]="audio",[button.ButtonB]="park",
    [button.ButtonR1]="color",[button.F]="traffic"
}
local gate=G.root(workspace,"Checkpoint")
local finishBars={}
for _,q in ipairs({-1,1}) do
    for j=0,3 do
        local strip=G.part(gate,C(q*20.8,1.22+j*2.85,0),V(.701,2.73,.735),j%2==0 and 0xFEAC45 or 0xFCEDC8,Enum.Material.Neon)
        table.insert(finishBars,strip)
    end
    G.part(gate,C(q*20.8,11.3,0),V(1.3,1,1.3),0xFFF7E7,Enum.Material.Neon,Enum.PartType.Ball)
    G.part(gate,C(q*2.1,14,0)*A(0,0,.54*q),V(5.2,.68,.728),0xFFBB65,Enum.Material.Neon)
end
G.part(gate,C(0,.108,0),V(42,.056,1.032),0xF4B569,Enum.Material.Neon,nil,.33)
local function mark()
    local p=trial.active and trial.gates[trial.next] or nil
    if not p then gate.Parent=nil return end
    gate.Parent=workspace
    local e=R.near(p.x,p.z)
    gate:PivotTo(C(p.x,p.y,p.z)*A(0,-p.yaw,0)*A(math.atan(e and e.grade or 0),0,0))
    for j,bar in ipairs(finishBars) do
        bar.Color=G.color(trial.next==#trial.gates and (j%2==1 and 0x1B2631 or 0xFFFFFF) or (j%2==1 and 0xFF9A2E or 0xFFE2A4))
    end
end
local function refresh()
    ui.inspectEligible=rig~=nil and rig.kit~=nil and rig.kit.v3==true
    ui:select(spec,index,paint,route,timed,skyId,flow,mix,best[route])
end
local function setMode()
    if rig then rig:camera((garage and (G.workshopCabin==true or G.inspectPanels and G.inspectPanels.cabin==true)) or (cameraMode==3 and not garage and not player:GetAttribute("OnFoot"))) end
    motion.reset(v)
    prefs()
end
local function place(point)
    v=D.start(point)
    local e,_,along=R.near(v.x,v.z)
    if e then
        v.edge,v.at=e,along
        v.grade=e.grade*(e.dx*sin(v.yaw)-e.dz*cos(v.yaw))
    end
    show(v.x,v.z,true)
    nextDetail=now+.25
    setMode()
    accum=0
end
-- Check before a kit is parsed; the source-only body must not enter Cars.build's fallback.
function G.sourceReady(m)
    return Motors.sourceReady(m) and (not m.sourceCabin or G.kit3 and G.kit3(m.asset.."_v3")~=nil)
end
do local ok,why=pcall(function() -- R148: armour, wings, light under the floor, size of the wheels
    G.bodykit=module("Bodykit") G.kit148=G.bodykit.client({G=G,player=player,car=function() return v,rig,spec end,camera=function() return camera end,
        sound=function(...) local st=G.streetOf if st and st.oneShot then st.oneShot(...) end end,say=function(a,b,t) ui:message(a.."   •   "..b,t,now) end})
end) if not ok then warn("[NYD] body kit: "..tostring(why)) end end
local function spawn()
    if not G.sourceReady(Motors[index]) then return false end
    if G.inspectPanels and G.closeInspection then G.closeInspection() end
    effects:clear()
    if car then rig.skin:release() car:Destroy() end
    spec=Motors[index]
    car=G.group(nil,"Driver")
    if not (G.works and G.works.open) then G.mods=G.works and G.works.mine(spec.id) or nil end
    spec=G.tune(spec,G.mods) -- R58: engine, gearbox, brakes, tyres, exhaust
    rig=Cars.build(G,spec,spec.police and spec.paint or palette[paint],Shell,module("CoachMesh"),garage)
    rig.paintHex=spec.police and spec.paint or palette[paint]
    if spec.van then module("Armour").boards(rig.body,rig.body.PrimaryPart.CFrame,"cash") end if spec.police and G.badge then G.safe("police rig",G.badge) end -- R83: light bar, white doors
    if G.workshopCapture and G.workshopCaptureThread==coroutine.running() then rig.workshopRecords=G.workshopCapture rig.workshopID=spec.id end
    rig.low=G.lowerBy(G.mods)
    do local BK=module("Bodykit") local k=G.mods and spec.asset and not spec.cannon and BK.grow(G.mods) or 1 if k>1 and rig.kit then rig.low+=BK.raise(G.mods,spec.rad) rig.grow=spec.rad*(k-1) -- R148: the size of the wheels
        for _,r in ipairs(rig.wheels) do for _,w in ipairs({r.model,r.twin}) do for _,p in ipairs(w:GetChildren()) do if p:IsA("BasePart") and p~=w.PrimaryPart then p.CFrame=BK.swell(p,p.CFrame,k) end end end end end end
    rig:place(car)
    if G.kitOwn then G.kitOwn(rig,spec,G.mods) end
    -- R80: the light on the road (module Lamps)
    do
        local meta=rig.skin and rig.skin.meta
        if G.beamColor(G.mods) then for _,l in ipairs(rig.lamps or {}) do if l:IsA("Light") then l.Color=G.beamColor(G.mods) end end end
        G.roadLight=G.roadLight or G.lampLight.new(G,R)
        G.roadLight.fit(meta and meta.dims,meta and meta.lamps,G.beamColor(G.mods))
    end
    do
        local holder=car:FindFirstChildWhichIsA("BasePart",true)
        if holder then
            local pr=Instance.new("ProximityPrompt")
            pr.Name="EnterCar" pr.Style=Enum.ProximityPromptStyle.Custom pr.ActionText="Сесть" pr.ObjectText="Ваша машина" pr.HoldDuration=0 -- R143: at once, and also from the bumper
            pr.MaxActivationDistance=16 pr.RequiresLineOfSight=false pr.Enabled=false
            pr.Triggered:Connect(function() if G.onEnterCar then G.onEnterCar() end end)
            pr.Parent=holder
            G.enterPrompt=pr if G.doors then G.doors.prompt(holder) end
        end
    end
    for _,q in ipairs({-1,1}) do
        local at=Instance.new("Attachment")
        at.Position=V(q*spec.track,.26,spec.axle)
        at.Parent=rig.body.PrimaryPart
        local smoke=Instance.new("ParticleEmitter")
        smoke.Name="Tyre haze"
        smoke.Texture="rbxasset://textures/particles/smoke_main.dds"
        smoke.Color=ColorSequence.new(G.color(0xB6C2CB))
        smoke.Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,.6),NumberSequenceKeypoint.new(1,1)})
        smoke.Lifetime=NumberRange.new(.45,.88)
        smoke.Size=NumberSequence.new(1.05,4.35)
        smoke.Rate=0
        smoke.Speed=NumberRange.new(2,5)
        smoke.SpreadAngle=Vector2.new(45,45)
        smoke.Parent=at
        table.insert(rig.smoke,smoke)
        local a,b=Instance.new("Attachment"),Instance.new("Attachment")
        a.Position,b.Position=V(q*spec.track-.38,.106,spec.axle),V(q*spec.track+.38,.106,spec.axle)
        a.Parent,b.Parent=rig.body.PrimaryPart,rig.body.PrimaryPart
        local trace=Instance.new("Trail")
        trace.Attachment0,trace.Attachment1=a,b
        trace.Lifetime=2.8
        trace.MinLength=.63
        trace.Color=ColorSequence.new(G.color(0x0C1118))
        trace.Transparency=NumberSequence.new(.35,1)
        trace.Enabled=false
        trace.Parent=at
        rig.traces=rig.traces or {}
        table.insert(rig.traces,trace)
    end
    rig.flash=Instance.new("SpotLight")
    rig.flash.Angle=88 rig.flash.Face=Enum.NormalId.Back
    rig.flash.Color=G.color(0xFF2C1E)
    rig.flash.Brightness=0
    rig.flash.Range=8
    local rear=Instance.new("Attachment")
    rear.Position=V(0,2,7.92)
    rear.Parent=rig.body.PrimaryPart
    rig.flash.Parent=rear
    -- Exhaust flames for overrun pops and upshifts, placed at the tail of the body.
    rig.flames={}
    local rearZ=7.9
    local tips=rig.kit and rig.kit.meta and rig.kit.meta.exhaust
    local authored=tips and #tips>0
    if rig.kit and not authored then
        rearZ=-1e9
        for _,e in ipairs(rig.kit.body) do
            local p=e.cf.Position
            if p.Y<2.4 then rearZ=math.max(rearZ,p.Z+e.size.Z*.5) end
        end
    end
    -- Real kits keep exactly their authored outlet count (one, two, three, four...).
    -- Only a kit without authored outlets uses the existing generic two-pipe fallback.
    for i=1,authored and #tips or 2 do
        local q=i==1 and -1 or 1
        local at=Instance.new("Attachment")
        local tip=authored and tips[i]
        at.Position=tip and V(tip[1],tip[2],tip[3]+.05) or V(q*1.05,spec.belly+.55,rearZ-.05)
        -- side exits (G-class): the fourth value turns the flame out to the side
        if tip and tip[4] then at.CFrame=CFrame.new(V(tip[1],tip[2],tip[3]))*A(0,tip[4],0) end
        if tip and tip[5] then -- R177: a model without a pipe of its own gets one under the bumper
            local o=rig.body.PrimaryPart.CFrame*C(tip[1],tip[2],tip[3]-.62)*A(0,math.pi/2,0)
            local tube=G.part(rig.body,o,V(1.3,.46,.46),0x8D9296,Enum.Material.Metal,Enum.PartType.Cylinder) tube.Name="ExhaustTube"
            G.part(rig.body,rig.body.PrimaryPart.CFrame*C(tip[1],tip[2],tip[3]+.035)*A(0,math.pi/2,0),V(.02,.34,.34),0x08090A,Enum.Material.SmoothPlastic,Enum.PartType.Cylinder).Name="ExhaustTube"
        end
        at.Parent=rig.body.PrimaryPart
        local fire=Instance.new("ParticleEmitter")
        fire.Name="Exhaust flame"
        fire.Texture="rbxasset://textures/particles/fire_main.dds"
        fire.Color=ColorSequence.new({ColorSequenceKeypoint.new(0,G.color(0x9FC8FF)),ColorSequenceKeypoint.new(.25,G.color(0xFFB347)),ColorSequenceKeypoint.new(1,G.color(0xFF4A12))})
        fire.LightEmission=1
        fire.Size=NumberSequence.new({NumberSequenceKeypoint.new(0,.3),NumberSequenceKeypoint.new(.25,.62),NumberSequenceKeypoint.new(1,.1)})
        fire.Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0),NumberSequenceKeypoint.new(.6,.3),NumberSequenceKeypoint.new(1,1)})
        fire.Lifetime=NumberRange.new(.1,.2)
        fire.Speed=NumberRange.new(10,17)
        fire.Brightness=3
        fire.ZOffset=.5
        fire.SpreadAngle=Vector2.new(9,9)
        fire.EmissionDirection=Enum.NormalId.Back
        fire.Rate=0
        fire.Parent=at
        local glow=Instance.new("PointLight")
        glow.Color=G.color(0xFFA050) glow.Range=6 glow.Brightness=0 glow.Parent=at
        table.insert(rig.flames,{fire=fire,glow=glow})
    end
    rig.seenPops=mix.pops
    rig:pose(C(v.x,v.y,v.z)*A(0,-v.yaw,0),0,0,0,0,0)
    car.Parent=vehicles
    rig.skin:polish()
    setMode()
    refresh()
end
-- Wallet and garage come from the server (player attributes Cash and Owned, see Server economy).
local http=game:GetService("HttpService")
local wallet=Instance.new("ScreenGui")
wallet.Name="NYDWallet" wallet.ResetOnSpawn=false wallet.IgnoreGuiInset=false
local cashLabel=Instance.new("TextLabel")
cashLabel.AnchorPoint=Vector2.new(0,0) cashLabel.Position=UDim2.new(0,24,0,244) cashLabel.Size=UDim2.fromOffset(156,32)
cashLabel.BackgroundColor3=Color3.fromRGB(9,13,19) cashLabel.BackgroundTransparency=.5
cashLabel.TextColor3=Color3.fromRGB(120,235,140) cashLabel.Font=Enum.Font.GothamBold cashLabel.TextSize=20 cashLabel.Text="$0"
local corner=Instance.new("UICorner") corner.CornerRadius=UDim.new(0,10) corner.Parent=cashLabel
cashLabel.Parent=wallet
wallet.Parent=player:WaitForChild("PlayerGui")
-- Damage board (R44): a top-view outline that reddens where the car is hurt and a list of what broke and how.
local damageUi
do
    local gui=Instance.new("ScreenGui")
    gui.Name="NYDDamage" gui.ResetOnSpawn=false gui.IgnoreGuiInset=false gui.Enabled=false gui.DisplayOrder=5
    local holder=Instance.new("Frame")
    holder.BackgroundTransparency=1 holder.Position=UDim2.new(0,24,0,314) holder.Size=UDim2.fromOffset(304,170) holder.Parent=gui
    local uiScale=Instance.new("UIScale") uiScale.Parent=holder
    local car=Instance.new("Frame")
    car.Name="Outline" car.BackgroundTransparency=1 car.Size=UDim2.fromOffset(58,112) car.Parent=holder
    local zones={}
    local function zone(name,x,y,w,h,round)
        local f=Instance.new("Frame")
        f.Name=name f.Position=UDim2.fromOffset(x,y) f.Size=UDim2.fromOffset(w,h)
        f.BackgroundColor3=Color3.fromRGB(70,78,88) f.BackgroundTransparency=.25 f.BorderSizePixel=0
        local st=Instance.new("UIStroke") st.Color=Color3.fromRGB(200,210,222) st.Thickness=1 st.Transparency=.35 st.Parent=f
        if round then local c=Instance.new("UICorner") c.CornerRadius=UDim.new(0,round) c.Parent=f end
        f.Parent=car zones[name]=f
        return f
    end
    zone("BF",8,0,42,8,3) zone("HD",10,10,38,22,2) zone("WS",12,33,34,6,2) zone("DL",6,40,10,34,2) zone("DR",42,40,10,34,2)
    zone("ROOF",17,40,24,34,2) zone("TK",10,76,38,24,2) zone("BR",8,102,42,8,3)
    zone("W1",0,14,6,14,2) zone("W3",52,14,6,14,2) zone("W2",0,80,6,14,2) zone("W4",52,80,6,14,2)
    local list=Instance.new("Frame")
    list.Name="List" list.BackgroundTransparency=1 list.Position=UDim2.fromOffset(66,0) list.Size=UDim2.fromOffset(302,170) list.Parent=holder
    local lay=Instance.new("UIListLayout") lay.Padding=UDim.new(0,2) lay.SortOrder=Enum.SortOrder.LayoutOrder lay.Parent=list
    local rows={}
    for i=1,8 do
        local r=Instance.new("Frame")
        r.Name="Row"..i r.LayoutOrder=i r.Size=UDim2.fromOffset(332,19) r.BackgroundColor3=Color3.fromRGB(16,20,27) r.BackgroundTransparency=.18 r.BorderSizePixel=0 r.Visible=false
        local bar=Instance.new("Frame") bar.Name="Bar" bar.Size=UDim2.fromOffset(3,19) bar.BorderSizePixel=0 bar.Parent=r
        local a=Instance.new("TextLabel")
        a.Name="Part" a.BackgroundTransparency=1 a.Position=UDim2.fromOffset(9,0) a.Size=UDim2.fromOffset(172,19) a.TextTruncate=Enum.TextTruncate.AtEnd
        a.Font=Enum.Font.GothamMedium a.TextSize=13 a.TextXAlignment=Enum.TextXAlignment.Left a.TextColor3=Color3.fromRGB(236,240,245) a.Parent=r
        local b=Instance.new("TextLabel")
        b.Name="State" b.BackgroundTransparency=1 b.Position=UDim2.fromOffset(190,0) b.Size=UDim2.fromOffset(136,19)
        b.Font=Enum.Font.GothamBold b.TextSize=12 b.TextXAlignment=Enum.TextXAlignment.Right b.Parent=r
        r.Parent=list rows[i]={frame=r,bar=bar,a=a,b=b}
    end
    gui.Parent=player:WaitForChild("PlayerGui")
    local SEV={Color3.fromRGB(255,206,84),Color3.fromRGB(255,140,40),Color3.fromRGB(255,62,62)}
    local OK=Color3.fromRGB(70,78,88)
    local nextAt,maxRows,small,lastSig,shownAt=0,8,false,"",0
    -- Fits the space between the wallet and the minimap (which scales with the 1280x720 HUD); on short phone screens
    -- it moves to the top centre, list only, and folds away a few seconds after the last change.
    local function damageTop(s) -- R122: below the line of the radio, it used to lie on it
        local y=G.hotLow and 330+math.floor(140*s) or 314
        if input.TouchEnabled and not G.hotLow and G.radio and G.radio.state().on and not ui.portrait then y=math.max(y,math.floor(((G.chipY or 0)+50)*(ui.scale or 1))-(gui.IgnoreGuiInset and 0 or 58)) end
        return y
    end
    local function layout()
        local cam=workspace.CurrentCamera
        local vp=cam and cam.ViewportSize or Vector2.new(1280,720)
        local s=math.min(vp.X/1280,vp.Y/720)
        small=vp.Y<600
        if small then
            holder.AnchorPoint=Vector2.new(.5,0) holder.Position=UDim2.new(.5,0,0,54)
            uiScale.Scale=math.clamp(vp.Y/560,.6,1) car.Visible=false list.Position=UDim2.fromOffset(2,0) maxRows=4
        else
            holder.AnchorPoint=Vector2.new(0,0) holder.Position=UDim2.new(0,24,0,damageTop(s))
            uiScale.Scale=math.clamp(vp.Y/720,.7,1.25) car.Visible=true list.Position=UDim2.fromOffset(66,0)
            maxRows=math.clamp(math.floor((524*s-damageTop(s)-8)/(21*uiScale.Scale)),0,8)
        end
    end
    damageUi=function(v,skin,now)
        if v==nil then gui.Enabled=false nextAt=0 return end
        if now<nextAt then return end
        nextAt=now+.2
        layout()
        local d=skin and skin.dmg
        if not d or not v then gui.Enabled=false return end
        local out,zoneSev={},{}
        local function add(name,state,sev,z) table.insert(out,{name,state,sev,#out}) if z then zoneSev[z]=math.max(zoneSev[z] or 0,sev) end end
        local torn=skin.torn or {}
        local front,rear=v.front or 0,v.rear or 0
        local function panel(code,name,amount,openWord)
            if torn[code] then add(name,"оторван",3,code)
            elseif (d.hangP[code] or 0)>.05 then add(name,openWord,2,code)
            elseif amount>.12 then add(name,"помят",1,code) end
        end
        panel("BF","Передний бампер",front,"висит")
        panel("HD","Капот",front*.85,"открыт")
        local b=v.ballistic
        if b and b.motor>0 then add("Двигатель","потеря тяги",b.motor>=3 and 3 or 2,"HD") end
        if rig and rig.tank then add("Бензобак",(player:GetAttribute("CarHealth") or 100)<26 and "горит" or "течёт бензин",3,"TK") end
        if b and b.hits>0 then add("Кузов","попаданий: "..b.hits,1) end
        local g=d.glass
        if (g[1] or 0)>0 then add("Лобовое стекло",g[1]>=2 and "разбито" or "треснуло",g[1]>=2 and 3 or 2,"WS") end
        if (v.radiator or 0)>.3 then add("Радиатор","утечка",v.radiator>.7 and 3 or 2,"HD") end
        if (v.engine or 0)>=.995 then add("Двигатель","отказ",3,"HD") elseif (v.engine or 0)>.45 then add("Двигатель","повреждён",2,"HD") end
        if d.airbag then add("Подушки безопасности","сработали",2,"ROOF") end
        for i,side in ipairs({"L","R"}) do
            local name=side=="L" and "Левая дверь" or "Правая дверь"
            local dmg=v.damage and v.damage[side=="L" and 3 or 4] or 0
            if torn["D"..side] then add(name,"оторвана",3,"D"..side)
            elseif skin.hang and (skin.hang[side] or 0)>.05 then add(name,"не закрывается",2,"D"..side)
            elseif v.jam and v.jam[i] then add(name,"заклинило",2,"D"..side)
            elseif dmg>.15 then add(name,"помята",1,"D"..side) end
        end
        if math.max(g[2] or 0,g[3] or 0)>0 then local k=math.max(g[2] or 0,g[3] or 0) add("Боковое стекло",k>=2 and "разбито" or "треснуло",k>=2 and 3 or 2,"ROOF") end
        if (g[4] or 0)>0 then add("Заднее стекло",g[4]>=2 and "разбито" or "треснуло",g[4]>=2 and 3 or 2,"TK") end
        panel("TK","Багажник",rear*.85,"открыт")
        panel("BR","Задний бампер",rear,"висит")
        local wheel={"Переднее левое","Заднее левое","Переднее правое","Заднее правое"}
        for i=1,4 do
            local c=v.corners and v.corners[i] or 0
            if c>=.92 then add(wheel[i].." колесо","оторвано",3,"W"..i)
            elseif b and b.wheel[i] then add(wheel[i].." колесо","прокол",3,"W"..i)
            elseif c>.6 then add(wheel[i].." колесо","пружина сломана",3,"W"..i)
            elseif c>.35 then add(wheel[i].." колесо","подвеска",2,"W"..i) end
        end
        -- worst first (stable), so a lost wheel is never the row that does not fit
        table.sort(out,function(a,b) if a[3]~=b[3] then return a[3]>b[3] end return a[4]<b[4] end)
        local sig={} for _,e in ipairs(out) do sig[#sig+1]=e[1]..e[2] end sig=table.concat(sig,"|")
        if sig~=lastSig then lastSig=sig shownAt=now end
        gui.Enabled=#out>0 and maxRows>0 and (not small or now-shownAt<7)
        local calm=cameraMode==4 or math.abs(v.speed or 0)<2 list.Visible=small or calm or now-shownAt<2.8 -- R96: the words fold away while driving, the little car stays; R119: sooner, and only the three worst lines
        for i,r in ipairs(rows) do
            local e=i<=(calm and maxRows or math.min(3,maxRows)) and out[i] or nil
            r.frame.Visible=e~=nil
            if e then r.a.Text=e[1] r.b.Text=e[2] r.b.TextColor3=SEV[e[3]] r.bar.BackgroundColor3=SEV[e[3]] end
        end
        for name,f in pairs(zones) do
            local k=zoneSev[name]
            f.BackgroundColor3=k and SEV[k] or OK
            f.BackgroundTransparency=k and .1 or .45
        end
    end
end
local function money(n) return "$"..tostring(math.floor(n)):reverse():gsub("(%d%d%d)","%1,"):reverse():gsub("^,","") end
function G.refreshOwned()
    local owned={}
    pcall(function() owned=http:JSONDecode(player:GetAttribute("Owned") or "[]") end)
    local set={}
    for _,id in ipairs(owned) do set[id]=true end
    G.garageCount=0
    for _,s in ipairs(Motors) do
        if s.street then s.owned=false s.hidden=true -- R53: street cars are only for the street
        elseif s.auctionOnly then s.owned=set[s.id]==true s.hidden=not s.owned
        else s.owned=not s.hidden and ((s.price or 0)==0 or set[s.id]==true) end
        if not s.hidden and Motors.sourceReady(s) then G.garageCount+=1 end
    end
    cashLabel.Text=money(player:GetAttribute("Cash") or 0)..(player:GetAttribute("WalletTemporary") and " • ВРЕМ." or "")
    if garage and spec then ui:select(spec,index,paint,route,timed,skyId,flow,mix,best[route]) end
end
player:GetAttributeChangedSignal("WalletTemporary"):Connect(G.refreshOwned)
player:GetAttributeChangedSignal("Cash"):Connect(G.refreshOwned)
player:GetAttributeChangedSignal("Owned"):Connect(G.refreshOwned)
task.defer(G.refreshOwned)
-- Imported bodies arrive from the server a moment after join; rebuild the current car once they do.
task.spawn(function()
    local shelf=game:GetService("ReplicatedStorage"):WaitForChild("NYDAssets",60)
    if not shelf then return end
    if not shelf:GetAttribute("Ready") then shelf:GetAttributeChangedSignal("Ready"):Wait() end
    task.wait()
    G.refreshOwned()
    if rig and spec and spec.asset and not rig.kit and ((G.kit3 and (G.kit3(spec.asset.."_v3") or G.kit3(spec.asset.."_t3"))) or G.kit(spec.asset.."_skin") or G.kit(spec.asset)) then spawn() end
end)
-- Isolated automotive photo bay. Actual broad lamps illuminate the genuine materials;
-- an enclosed architectural room replaces the decorative neon ring and repeated strips.
local bay=G.root(nil,"NYD Atelier")
local studioFrame=C(0,1420,0)
do
    local smooth,concrete,metal=Enum.Material.SmoothPlastic,Enum.Material.Concrete,Enum.Material.Metal
    local function part(name,cf,size,col,mat,reflect,shadow)
        local p=G.part(bay,cf,size,col,mat,nil,nil,reflect)
        p.Name=name
        if shadow==false then p.CastShadow=false end
        return p
    end
    -- At maximum portrait zoom the camera remains inside all four solid 1.5-stud walls.
    part("Polished concrete",C(0,-.8,0),V(142,1.56,142),0x777B80,concrete,.06)
    part("Inspection slab",C(0,-.011,0),V(34,.022,38),0x898D90,concrete,.08,false)
    for _,x in ipairs({-44,-23,23,44}) do
        part("Slab joint",C(x,-.015,0),V(.045,.012,138),0x64686D,smooth,0,false)
    end
    for _,z in ipairs({-44,-24,24,44}) do
        part("Slab joint",C(0,-.015,z),V(138,.012,.045),0x64686D,smooth,0,false)
    end
    part("Closed ceiling",C(0,23,0),V(142,1.6,142),0x575B60,smooth)
    for j=0,3 do
        local f=A(0,pi*j/2,0)
        part("Wall",f*C(0,11,-68),V(138,24,1.6),0xB9BDBF,concrete)
        part("Lower wall",f*C(0,2.1,-67.12),V(137.5,4.2,.24),0x42464B,smooth)
        part("Wall coping",f*C(0,4.28,-67),V(137.5,.18,.27),0x858A8D,metal,.08,false)
        for _,x in ipairs({-45,0,45}) do
            part("Recess seam",f*C(x,13.3,-67.13),V(.11,17.9,.18),0x9B9EA1,smooth,0,false)
        end
    end
    -- A quiet professional service wall, not a fully illuminated sci-fi logo.
    local wall=A(0,pi,0)
    part("Service reveal",wall*C(0,8.5,-66.8),V(30,13,.44),0x383D42,metal,.06)
    for j=0,5 do
        part("Service shutter",wall*C(0,3.2+j*2.08,-66.52),V(28.8,1.96,.28),0x777D83,metal,.10,false)
    end
    local sign=part("Atelier plaque",wall*C(0,17.2,-66.85),V(20,2,.22),0x44484B,metal,.05,false)
    G.sign(sign,"N Y D   /   A T E L I E R",0xEBEDF0,Enum.NormalId.Back)
    local lamps={}
    local function softbox(name,cf,size,color,brightness)
        local box=part(name,cf,size,0xF5F5F2,smooth,0,false)
        local lamp=Instance.new("SurfaceLight")
        lamp.Name=name lamp.Face=Enum.NormalId.Bottom lamp.Range=27 lamp.Angle=106
        lamp.Color=G.color(color) lamp.Brightness=brightness lamp.Shadows=false lamp.Parent=box
        lamps[#lamps+1]=lamp
        -- Small dark suspension, outside the actual diffuser faces.
        for _,z in ipairs({-size.Z*.35,size.Z*.35}) do
            local at=cf*V(0,.15,z)
            part("Ceiling suspension",C(at.X,(at.Y+22.2)/2,at.Z),V(.12,22.2-at.Y,.12),0x56595D,metal,0,false)
        end
    end
    -- Bottom normals point toward the car, not away as in the old side-tilted emitters.
    softbox("Key softbox",C(-9.5,12.4,0)*A(0,0,.58),V(5.5,.24,20),0xFFF4E8,1.7)
    softbox("Fill softbox",C(9.5,12.4,0)*A(0,0,-.58),V(5.5,.24,20),0xE9F1FF,1.5)
    softbox("Front softbox",C(0,12.8,-12.5)*A(-.72,0,0),V(12.5,.24,4.6),0xF3F4F5,1.1)
    softbox("Rear softbox",C(0,12.8,12.5)*A(.72,0,0),V(12.5,.24,4.6),0xF4EEE8,.9)
    function G.studioLights()
        local q=G.quality or 2
        for i,l in ipairs(lamps) do
            l.Enabled=bay.Parent~=nil and (i<=2 or q>=3)
            l.Shadows=l.Enabled and q>=3 and i==1
        end
    end
end
bay:PivotTo(studioFrame)
G.studio=true
G.rims=1
G.previewLampChoice=nil
function G.studioLamp(on)
    if not garage or not G.studio or not bay.Parent then return false end
    if on==nil then G.previewLampChoice=not G.previewLampChoice else G.previewLampChoice=on==true end
    if rig then rig.lampState=nil end
    return G.previewLampChoice
end
-- A restrained actual light from the donor cabin, only during explicit interior inspection.
-- No faux projected badge, door movement or trim geometry; current source hinges are not
-- certified for a door-opening animation, so do not project nonexistent courtesy lamps.
function G.studioCourtesy(rig,on)
    if not rig then return end
    local lamp=rig.studioCourtesy
    if not on then
        if lamp and lamp.Enabled then lamp.Enabled=false end
        return
    end
    local meta=rig.kit and rig.kit.meta
    local d=meta and meta.doors
    if not d or not d.L or not d.R or not rig.body.PrimaryPart then return end
    if not lamp then
        local a=Instance.new("Attachment") a.Name="Inspection cabin fill"
        a.Position=V(0,meta.dims.height*.54,(d.L.z+d.L.z1+d.R.z+d.R.z1)*.25) a.Parent=rig.body.PrimaryPart
        lamp=Instance.new("PointLight") lamp.Name="Inspection cabin fill"
        lamp.Color=G.color(0xE5D9FA) lamp.Range=6 lamp.Brightness=.60 lamp.Shadows=false
        lamp.Enabled=false lamp.Parent=a rig.studioCourtesy=lamp
    end
    if not lamp.Enabled then lamp.Enabled=true end
end
local function atelier(visible)
    local was=bay.Parent~=nil
    G.studio=visible
    bay.Parent=visible and workspace or nil
    if visible and not was then G.previewLampChoice=false elseif not visible then G.previewLampChoice=nil end
    if rig then rig.stand=nil rig.lampState=nil if not visible then G.studioCourtesy(rig,false) end end
    light.setStudio(visible and garage)
    prefs()
end
flow.dest=1
local function startPoint()
    if not timed then return R.places[flow.dest].start end
    return R.routes[route].start
end
-- R53: no car in the street (it stands in the car park): the object waits far outside the city.
function G.stow()
    if G.closeInspection then G.closeInspection() end
    G.limbo=true
    trial={active=false,gates={},next=1,elapsed=0} mark()
    v=D.start({x=-13800,y=0,z=14000,yaw=0})
    if rig then
        local cf=C(v.x,v.y,v.z)
        rig.bodyCF=rig:pose(cf,0,0,0,0,0) rig.stand=v
        if rig.shadow then rig.shadow:PivotTo(cf) end
        for _,l in ipairs(rig.lamps or {}) do l.Enabled=false end rig.lampState=nil
    end
end
function G.closeInspection()
    local state=G.inspectPanels if not state then return end
    if rig and rig.skin and rig.skin.inspectEngine then rig.skin:inspectEngine(false,0,true) end
    G.inspectPanels=nil G.inspectRear=nil
    if G.studioLamp then G.studioLamp(state.oldStudioLamp==true) end
    if rig then rig:camera(false) rig.stand=nil end
    ui:inspection(false)
    G.preview=state.oldPreview orbit=state.oldOrbit elevation=state.oldElevation orbitHold=now+1.5 drag=nil
end
function G.leaveStudio()
    G.closeInspection()
    if not garage then return end
    G.workshopEngine=false G.workshopEngineDetailed=false
    if rig and rig.skin.inspectEngine then rig.skin:inspectEngine(false,0,true) end
    garage=false atelier(false) flow.test=false ui:showMenu(false) drag=nil
end
local function toGarage()
    G.closeInspection()
    G.limbo=false
    if damageUi then damageUi(nil) end
    if G.leaveStolen then G.leaveStolen() end
    garage=true
    flow.test=false
    drag=nil
    cameraMode=1
    trial.active=false
    mark()
    if G.works then G.works.close(true) end
    ui:showMenu(true)
    place(startPoint())
    atelier(true)
    orbit=-.79
    orbitHold=now+1.7
    spawn()
end
local function testRig()
    local first=#effects.folder:GetChildren()
    effects:test(D)
    for i,p in ipairs(effects.folder:GetChildren()) do
        if i>first then
            if p:IsA("Model") then p:PivotTo(C(R.testOffset)*p:GetPivot())
            elseif p:IsA("BasePart") then p.CFrame=C(R.testOffset)*p.CFrame end
        end
    end
end
local function launch(bench)
    G.closeInspection()
    if not G.sourceReady(spec or Motors[index]) then ui:message("МОДЕЛЬ ЕЩЁ НЕ ЗАГРУЗИЛАСЬ",2.5,now) return end
    if G.works then G.works.close(true) end
    G.workshopEngine=false G.workshopEngineDetailed=false
    if rig and rig.skin.inspectEngine then rig.skin:inspectEngine(false,0,true) end
    atelier(false)
    garage=false prefs()
    flow.test=bench==true
    flow.protect=flow.time+1.4
    ui:showMenu(false)
    score=0
    local r=R.routes[route]
    place(bench and R.bench or startPoint())
    -- Weak devices keep the original deformable engine on the road, detailed view in the studio only.
    if rig and rig.skin.engineHigh and G.quality<=2 then spawn() end
    trial={bench=bench,next=1,active=timed and not bench,elapsed=0,gates=r.gates,target=r.target,started=false}
    mark()
    if bench then
        trial.patch,trial.power=1,3
        trial.patchName,trial.loadSpeed=D.patches[1][1],D.loads[3]
        testRig()
    end
    ui:message(bench and "ГАЗ — СТЕНА   •   УДАР — СТЕНД" or timed and "ГАЗ   •   СТАРТ ТАЙМЕРА" or R.places[flow.dest].title,2.22,now)
    -- R50: three short hints on the first trip of the session.
    if not bench and not timed and not G.tipped then
        G.tipped=true
        task.spawn(function()
            for _,tip in ipairs({{5,"КНОПКА «КАРТА»   •   ВСЁ, ЧТО ЕСТЬ В ГОРОДЕ"},{24,"СТОП И «ВЫЙТИ»   •   ГОРОД ПЕШКОМ"},{26,"РАЗБИЛИ?   •   КНОПКА «РЕМОНТ»"}}) do
                task.wait(tip[1])
                if garage or trial.active or trial.bench then return end
                if player:GetAttribute("Start")==nil and player:GetAttribute("StartFilm")==nil then ui:message(tip[2],4,now) end
            end
        end)
    end
    drag=nil
end
local function recover()
    local fr=root:FindFirstChild("Foot") if fr then fr:FireServer("repair") end
    local point
    if cameraMode==4 then cameraMode=ownView() end
    if trial.bench then
        point=R.bench
    elseif trial.active then
        point=trial.gates[trial.next-1] or trial.start or R.routes[route].start
        trial.elapsed=trial.elapsed+4
    else
        local e,_,t=R.near(v.x,v.z)
        if not v.edge then point={x=v.x,y=v.y,z=v.z,yaw=v.yaw}
        elseif e then
            local yaw=math.atan2(e.dx,-e.dz)
            if cos(yaw-v.yaw)<0 then yaw=D.turn(yaw+pi) end
            point={x=e.a.x+t*e.dx+cos(yaw)*8,y=e.a.y+t*e.grade,z=e.a.z+t*e.dz+sin(yaw)*8,yaw=yaw}
        end
    end
    local distance=v.distance
    place(point or startPoint())
    v.distance=distance
    flow.protect=flow.time+1.4
    spawn()
    if trial.bench then testRig() end
    for _,trace in ipairs(rig.traces) do trace:Clear() end
    ui:message(trial.active and "РЕМОНТ   +4 С" or "МАШИНА ВОССТАНОВЛЕНА",1.56,now)
end
command=function(key)
    if visiting or player:GetAttribute("OnFoot") or G.purchase or G.photoOn then return end
    if not garage and trial.bench and (key=="load" or key=="patch" or key=="power") then
        if key=="patch" then trial.patch=trial.patch%#D.patches+1
        elseif key=="power" then trial.power=trial.power%#D.loads+1
        elseif v.cool<=0 then
            v.design=spec v.mid=spec.name=="VETRA" or spec.name=="ORBIT"
            D.loadTest(v,trial.patch,trial.power)
        end
        trial.patchName,trial.loadSpeed=D.patches[trial.patch][1],D.loads[trial.power]
        return
    end
    if key=="skeleton" then G.wireView=not G.wireView
    elseif key=="audio" then mix.muted=not mix.muted
    elseif garage then
        if G.inspectPanels then
            local s=G.inspectPanels
            if key=="inspectback" or key=="studioinspect" then G.closeInspection()
            elseif key=="inspectcabin" and s.canCabin then
                s.cabin=not s.cabin s.yaw=.45 s.pitch=-.10
                if s.cabin then s.rear=false G.inspectRear=nil if rig.skin.inspectEngine then rig.skin:inspectEngine(false,0,true) end end
                rig:camera(s.cabin)
                if s.cabin and rig.cabin and not rig.cabin.inside then s.cabin=false rig:camera(false) ui:message("САЛОН ЕЩЁ ЗАГРУЖАЕТСЯ",2.5,now) end
                rig.stand=nil ui:inspection(true,s)
            elseif key=="inspectrear" and s.canRear then
                s.rear=not s.rear s.cabin=false G.inspectRear=s.rear or nil rig:camera(false) rig.stand=nil
                if s.rear then orbit=2.62 elevation=7 orbitHold=now+4 end
                ui:inspection(true,s)
            elseif key=="inspectlamps" and s.canLamps and G.studioLamp then
                s.lamps=not s.lamps G.studioLamp(s.lamps) ui:inspection(true,s)
            elseif key=="zoom" then G.preview=G.preview==.8 and 1 or .8 end
            return
        elseif key=="studioinspect" then
            if not G.studio or not rig or not rig.kit or not rig.kit.v3 or G.works and G.works.open then return end
            local s={cabin=false,rear=false,doors=false,lamps=G.previewLampChoice==true,yaw=.45,pitch=-.10,
                oldOrbit=orbit,oldElevation=elevation,oldPreview=G.preview,oldStudioLamp=G.previewLampChoice==true,
                canCabin=rig.sourcePanel~=nil or spec.sourceCabin==true or rig.cabin~=nil,
                canRear=spec.asset=="r63_sirocco" and rig.skin.inspectEngine~=nil and rig.skin.engineHigh==true,
                canLamps=G.studioLamp~=nil}
            G.inspectPanels=s G.inspectRear=nil G.preview=1 orbit=-.79 elevation=5.8 orbitHold=now+10 drag=nil
            if G.studioLamp then G.studioLamp(s.lamps) end
            ui:inspection(true,s) rig:camera(false) return
        elseif key=="bay" then atelier(not G.studio)
        elseif key=="lamps" then G.studioLamp()
        elseif key=="works" then if G.works then G.works.show(spec) end return
        elseif G.works and G.works.open and (key=="start" or key=="park" or key=="test" or key=="color" or key:sub(1,5)=="paint") then return
        elseif key=="compare" then G.compare=G.compare and nil or spec
            if G.pinned then G.compare=nil end
            G.pinned=not G.pinned
        elseif key=="zoom" then G.preview=G.preview==.8 and 1 or .8
        elseif key=="start" then
            if not G.sourceReady(spec) then ui:message("МОДЕЛЬ ЕЩЁ НЕ ЗАГРУЗИЛАСЬ",2.5,now) return end
            if spec.owned==false then
                if spec.auctionOnly then ui:message("ЭТА СЕРИЯ — ТОЛЬКО НА АУКЦИОНЕ",2.5,now) return end
                G.purchase=true
                local shop=root:FindFirstChild("Shop")
                local ok,result=pcall(function() return shop and shop:InvokeServer("buy",spec.id) end)
                G.purchase=false
                if ok and result==true then
                    ui:message("КУПЛЕНО: "..(spec.title or spec.name).." "..spec.series,3,now)
                    G.refreshOwned()
                else
                    ui:message(ok and result=="temporary" and "СОХРАНЕНИЕ НЕДОСТУПНО" or ok and result=="cash" and "НЕДОСТАТОЧНО ДЕНЕГ" or ok and result=="loading" and "МОДЕЛЬ ЕЩЁ НЕ ЗАГРУЗИЛАСЬ" or "ПОКУПКА НЕ УДАЛАСЬ",3,now)
                end
                return
            end
            G.homeIndex=index
            if G.estateNet then G.saveLook() G.estate.veil(true,(spec.title or spec.name).." "..spec.series) G.estateNet:FireServer("out",spec.id) else launch(false) end
            return
        elseif key=="park" then
            if G.estateNet then G.saveLook() G.estate.veil(true,"ПАРКИНГ") G.estateNet:FireServer("back") end
            return
        elseif key=="test" then if spec.auctionOnly and not spec.owned then ui:message("ЭТА СЕРИЯ — ТОЛЬКО НА АУКЦИОНЕ",2.5,now) return end launch(true) return
        elseif key=="quality" or key=="auto" then
            G.automatic=key=="auto"
            G.quality=G.automatic and G.auto or G.quality%4+1
            flow.quality=G.quality save() spawn() prefs() atelier(G.studio)
        elseif key=="effects" then G.effects=not G.effects save() prefs()
        elseif key=="shake" then G.motion=(G.motion+1)%3 G.shake=G.motion>0 save()
        elseif key=="soft" then G.softBody=G.softBody==false and true or false spawn() prefs()
        elseif key=="range" or key=="density" then G[key]=G[key]%5+1 save()
        elseif key=="distance" then G[key]=G[key]%3+1 save()
        elseif key=="tune" then G.moreSettings=G.moreSettings==false -- R94: this was the name of the tuning function: the button broke every next car
        elseif key=="stats" then ui:meter()
        elseif key=="credits" then ui:credits() return
        elseif key=="sense" then flow.sense=(flow.sense or 2)%3+1
        elseif (key=="prev" or key=="next") and G.estateNet then return -- R53: the car is chosen in the car park, not in a menu
        elseif key=="prev" or key=="next" then
            local step=key=="next" and 1 or -1
            repeat index=(index-1+step)%#Motors+1 until not Motors[index].hidden and G.sourceReady(Motors[index])
            paint=Motors[index].color
            spawn()
        elseif key:sub(1,5)=="paint" or key=="color" then
            if spec.fixedLivery then ui:message("ЗАВОДСКАЯ ЛИВРЕЯ  •  ЦВЕТ СОХРАНЯЕТСЯ",2.4,now) return end
            local want=tonumber(key:sub(6)) or (paint%12+1)
            if G.career and G.career.locked(want) then local need=G.career.locked(want) ui:message(type(need)=="number" and "ЭТОТ ЦВЕТ ОТКРОЕТСЯ НА УРОВНЕ "..need or "ЭТОТ ЦВЕТ ДАЁТ СЕЗОН  •  ТЕЛЕФОН, «СЕЗОН»",2.4,now) return end
            paint=want
            spawn()
        elseif key=="traffic" then flow.enabled=not flow.enabled end
    elseif key=="stats" then ui:meter()
    elseif key=="garage" then if trial.bench or not G.estate then toGarage() else G.estate.home() end
    elseif key=="music" then if G.radio then G.radio.toggle() end
    elseif key=="settings" then if G.estate then G.estate.settings() end
    elseif key=="duty1" then if G.swat then G.swat.send("spikes") end elseif key=="duty2" then if G.swat then G.swat.send("pulse") end elseif key=="duty3" then if G.swat then G.swat.orders() end
    elseif key=="hop" then if spec.cannon then if G.cannon then G.cannon.fire() end elseif spec.police then G.sirenOn=not G.sirenOn elseif G.works then G.works.cycle(spec,v.speed) end
    elseif key=="map" then if G.openMap then G.openMap() end
    elseif key=="lamps" then
        G.lampChoice=not headlamps()
        ui:message(G.lampChoice and "ФАРЫ ВКЛЮЧЕНЫ" or "ФАРЫ ВЫКЛЮЧЕНЫ",1.1,now)
    elseif key=="view" or key=="inspect" then
        if key=="inspect" then cameraMode=cameraMode==4 and ownView() or 4 elseif cameraMode==4 then cameraMode=ownView() else local i=(table.find(VIEWS,cameraMode) or 1)%#VIEWS+1 cameraMode=VIEWS[i] if G.arms and G.arms.carView then G.arms.carView(i) end end
        orbit,zoom,elevation=-.8,25,6.1
        setMode()
        ui:message(({"ВИД ОТ ТРЕТЬЕГО ЛИЦА","ПАНОРАМА","ВИД ОТ ПЕРВОГО ЛИЦА","ОСМОТР   /   ВРАЩАЙТЕ","КАПОТ"})[cameraMode],1.4,now)
    elseif key=="reset" then recover() end
    refresh()
end
local function canOrbit()
    return ready and not garage and not visiting and cameraMode<=3 and not player:GetAttribute("OnFoot")
        and not G.photoOn and not G.limbo and not G.purchase and not (G.rise and G.rise.playing) and ui:cameraAvailable()
        and not (G.career and G.career.isOpen()) and not (G.radio and G.radio.isOpen())
        and not (G.life and G.life.isOpen()) and not (G.estate and G.estate.panel)
end
input.InputBegan:Connect(function(io,processed)
    if processed or not ready or player:GetAttribute("OnFoot") or G.photoOn then return end
    local k=io.KeyCode
    down[k]=true
    local key=(garage and inMenu or keyboard)[k] if not garage and G.swat and G.swat.on() then key=k==button.One and "duty1" or k==button.Two and "duty2" or k==button.Three and "duty3" or key end
    if key then command(key) end
    if (garage or cameraMode==4) and (io.UserInputType==Enum.UserInputType.MouseButton1 or io.UserInputType==Enum.UserInputType.Touch) then
        drag=io dragX=io.Position.X dragY=io.Position.Y
    elseif canOrbit() and (io.UserInputType==Enum.UserInputType.Touch or io.UserInputType==Enum.UserInputType.MouseButton1 or io.UserInputType==Enum.UserInputType.MouseButton2) and ui:cameraFree(io.Position) then
        motion.orbitBegin(io)
    end
end)
input.InputChanged:Connect(function(io,processed)
    if player:GetAttribute("OnFoot") then return end
    if io.KeyCode==button.Thumbstick1 then stick=abs(io.Position.X)>.13 and io.Position.X or 0 end
    if io.KeyCode==button.Thumbstick2 then
        if not processed and canOrbit() then motion.orbitStick(io.Position.X,io.Position.Y) else motion.orbitStick(0,0) end
    end
    if canOrbit() then motion.orbitMove(io) else motion.orbitCancel() end
    if io.KeyCode==button.ButtonR2 then rt=io.Position.Z end
    if io.KeyCode==button.ButtonL2 then lt=io.Position.Z end
    if garage and io.UserInputType==Enum.UserInputType.MouseWheel then G.preview=clamp((G.preview or 1)-io.Position.Z*.045,.77,1.4) end
    if cameraMode==4 and io.UserInputType==Enum.UserInputType.MouseWheel then zoom=clamp(zoom-io.Position.Z*2,16,50) end
    if drag and (garage or cameraMode==4) and (drag==io or io.UserInputType==Enum.UserInputType.MouseMovement) then
        if G.inspectPanels and G.inspectPanels.cabin then
            local s=G.inspectPanels s.yaw=clamp(s.yaw+(io.Position.X-dragX)*.004/ui.scale,-1.15,1.35)
            s.pitch=clamp(s.pitch-(io.Position.Y-dragY)*.003/ui.scale,-.45,.32)
        else
            orbit=orbit+(io.Position.X-dragX)*.006/ui.scale
            elevation=clamp(elevation+(io.Position.Y-dragY)*.032/ui.scale,1.3,18)
        end
        dragY=io.Position.Y
        dragX=io.Position.X
        orbitHold=now+3.8
    end
end)
input.InputEnded:Connect(function(io)
    down[io.KeyCode]=nil
    if io.KeyCode==button.ButtonR2 then rt=0 end
    if io.KeyCode==button.ButtonL2 then lt=0 end
    if io==drag then drag=nil end
    motion.orbitEnd(io)
    if io.KeyCode==button.Thumbstick2 then motion.orbitStick(0,0) end
end)
input.WindowFocusReleased:Connect(function()
    table.clear(down)
    stick,rt,lt,drag=0,0,0,nil
    motion.orbitCancel()
end)
local function inputs()
    local gas=(down[button.W] or down[button.Up] or ui:key("gas")) and 1 or rt
    local brake=(down[button.S] or down[button.Down] or ui:key("brake")) and 1 or lt
    local turn=stick+((down[button.D] or down[button.Right] or ui:key("right")) and 1 or 0)
        -((down[button.A] or down[button.Left] or ui:key("left")) and 1 or 0)
    if ui:key("left") or ui:key("right") then turn=turn*({.64,.85,1})[flow.sense or 2] end
    return clamp(gas-brake,-1,1),clamp(turn,-1,1),down[button.Space] or down[button.ButtonX] or ui:key("lock")
end
local function progressTrial(dt,gas)
    if not trial.active then return end
    if math.abs(gas)>.04 or abs(v.speed)>1 then trial.started=true end
    if trial.started then trial.elapsed=trial.elapsed+dt end
    local p=trial.gates[trial.next]
    if not p then return end
    if (p.x-v.x)^2+(p.z-v.z)^2<41^2 and abs(p.y-v.y)<15 then
        trial.next=trial.next+1
        score=score+150
        if trial.next>#trial.gates then
            trial.active=false
            if trial.race then trial.done=true mark() return end
            local record=not best[route] or trial.elapsed<best[route]
            if record then best[route]=trial.elapsed end
            local rank=trial.elapsed<=trial.target and "ЗОЛОТО" or trial.elapsed<=1.24*trial.target and "СЕРЕБРО" or "ФИНИШ"
            ui:message(rank.."    "..UI.clock(trial.elapsed)..(record and "   ★" or ""),6.4,now)
            score=score+1000
        end
        mark()
    end
end
-- Exact donor seats and windshield rays measured from the approved original meshes.
-- The old legacy steering-radius eye could sit above these low supercar roofs.
local sourceEyes={r63_sirocco=V(-1.33,3.55,-.35),r63_velaro=V(-1.22,3.65,-.35),r64_vxr=V(-1.38,3.30,-.20)}
-- Fit the actual source's conservative rest envelope inside the free area beside the
-- existing menu. No per-frame descendant scan; a new rig gets a fresh cached envelope.
function G.studioFraming(cf,rig,spec,ui,orbit,elevation)
    local box=rig.studioBounds
    if not box then
        local lo,hi=V(1e9,1e9,1e9),V(-1e9,-1e9,-1e9)
        local function extent(localCF,size)
            local h=size*.5
            for _,x in ipairs({-h.X,h.X}) do for _,y in ipairs({-h.Y,h.Y}) do for _,z in ipairs({-h.Z,h.Z}) do
                local p=localCF*V(x,y,z)
                lo=V(math.min(lo.X,p.X),math.min(lo.Y,p.Y),math.min(lo.Z,p.Z))
                hi=V(math.max(hi.X,p.X),math.max(hi.Y,p.Y),math.max(hi.Z,p.Z))
            end end end
        end
        if rig.kit and rig.kit.v3 then
            for _,e in ipairs(rig.kit.body) do extent(e.cf,e.size) end
            for _,list in pairs(rig.kit.wheels) do for _,e in ipairs(list) do extent(e.cf,e.size) end end
        else
            local inv=cf:Inverse()
            local function model(root)
                for _,p in ipairs(root:GetDescendants()) do
                    if p:IsA("BasePart") and p.Transparency<.99 then extent(inv*p.CFrame,p.Size) end
                end
            end
            model(rig.body)
            for _,w in ipairs(rig.wheels or {}) do model(w.model) end
        end
        if lo.X>hi.X then lo=V(-4.5,0,-10) hi=V(4.5,spec.eye+1.6,10) end
        lo-=V(.28,.28,.28) hi+=V(.28,1.0,.28)
        box={lo=lo,hi=hi,center=(lo+hi)*.5,corners={}}
        for _,x in ipairs({lo.X,hi.X}) do for _,y in ipairs({lo.Y,hi.Y}) do for _,z in ipairs({lo.Z,hi.Z}) do box.corners[#box.corners+1]=V(x,y,z) end end end
        rig.studioBounds=box
    end
    local w,h=ui.w,ui.h
    local pad=clamp(math.min(w,h)*.025,8,20)
    local x0,y0,x1,y1=pad,math.max(pad,math.min(h*.28,150*ui.scale)),w-pad,h-pad
    local menu=ui.menuFrame
    if ui.portrait then y1=math.min(y1,menu.Position.Y.Offset*ui.scale-pad)
    else x0=math.max(x0,(menu.Position.X.Offset+menu.Size.X.Offset)*ui.scale+pad) end
    if x1-x0<80 or y1-y0<80 then x0,y0,x1,y1=pad,pad,w-pad,h-pad end
    local cx,cy=(x0+x1)*.5,(y0+y1)*.5
    local radius=(ui.portrait and 40 or 28.5)*(G.preview or 1)
    local fov=ui.portrait and 56 or 34.5
    local y=clamp(spec.eye+elevation-3,1.52,13)
    local pos,cam
    for attempt=1,6 do
        pos=cf*V(sin(orbit)*radius,y,-cos(orbit)*radius)
        local base=CFrame.lookAt(pos,cf*box.center)
        local focal=h/(2*math.tan(math.rad(fov)*.5))
        local ray=V((cx-w*.5)/focal,(h*.5-cy)/focal,-1)
        cam=base*CFrame.lookAt(V(),ray):Inverse().Rotation
        local fit=1
        for _,p in ipairs(box.corners) do
            local v=cam:PointToObjectSpace(cf*p)
            if v.Z>=-.1 then fit=2
            else
                local px=w*.5-v.X/v.Z*focal
                local py=h*.5+v.Y/v.Z*focal
                fit=math.max(fit,(cx-px)/math.max(1,cx-x0),(px-cx)/math.max(1,x1-cx),
                    (cy-py)/math.max(1,cy-y0),(py-cy)/math.max(1,y1-cy))
            end
        end
        if fit<=1.0001 or attempt==6 then break end
        local nextRadius=math.min(57,radius*math.min(1.55,fit*1.012))
        if nextRadius>radius+.01 then radius=nextRadius
        else fov=math.min(ui.portrait and 72 or 66,2*math.deg(math.atan(math.tan(math.rad(fov)*.5)*fit*1.015))) end
    end
    return pos,pos+cam.LookVector*(cf*box.center-pos).Magnitude,fov,cam.UpVector
end
local function view(dt,cf,body)
    local pos,target,fov,up
    if garage and rig and rig.skin.inspectEngine then
        if not rig.skin:inspectEngine(G.workshopEngine==true or G.inspectRear==true,dt) then
            G.workshopEngine=false G.workshopEngineDetailed=false
            if G.inspectRear and G.inspectPanels then
                G.inspectRear=nil G.inspectPanels.rear=false ui:inspection(true,G.inspectPanels)
            end
        end
    elseif not garage and rig and (rig.skin.engineAngle or 0)>0 then
        rig.skin:inspectEngine(false,0,true) G.workshopEngine=false G.workshopEngineDetailed=false
    end
    if garage and G.inspectPanels then
        local s=G.inspectPanels
        if s.cabin then
            local eye=sourceEyes[spec.asset] or (rig.sourcePanel and rig.sourcePanel.eyeAt) or (rig.cabin and rig.cabin.eyeAt) or V(-1.22,spec.eye,spec.seat)
            local seat=body*C(eye)*A(0,-s.yaw,0)*A(s.pitch,0,0)
            pos=seat.Position target=seat*V(0,0,-12) up=body.UpVector fov=ui.portrait and 88 or 76
        else
            local radius=(ui.portrait and 40 or 25.5)*(G.preview or 1)
            pos=cf*V(sin(orbit)*radius,clamp(elevation,1.5,18),-cos(orbit)*radius)
            target=cf*V(0,rig.kit.meta.dims.height*.55,0) fov=ui.portrait and 58 or 44
        end
    elseif garage and G.workshopEngine then
        -- Actual rear motor view. The camera target moves away from the Works panel; all 3 tested layouts
        -- keep the motor itself unobstructed. The ordinary studio view resumes when selecting another slot.
        pos=body*(ui.portrait and V(3,10.8,13.3) or V(5,10.6,12.6))
        target=body*V(0,3.1,4.4)
        local direction=CFrame.lookAt(pos,target,body.UpVector) local distance=(target-pos).Magnitude
        if ui.portrait then target=target-direction.UpVector*(distance*.18) fov=56
        else target=target-direction.RightVector*(distance*.14*ui.w/ui.h) fov=39 end
        up=body.UpVector
    elseif garage and G.workshopCabin then
        -- Preview from the driver's eyes towards the dashboard and passenger upholstery.
        local eye=sourceEyes[spec.asset] or (rig.sourcePanel and rig.sourcePanel.eyeAt) or (rig.cabin and rig.cabin.inside and rig.cabin.eyeAt or V(-1.22,spec.eye,spec.seat))
        pos=body*eye
        target=body*(eye+V(ui.portrait and 1.65 or 2.5,-.88,-1.7))
        up=body.UpVector fov=ui.portrait and 76 or 82
    elseif garage then
        if not G.tune and not drag and now>orbitHold then orbit=orbit+dt*.115 end
        if G.studio then
            pos,target,fov,up=G.studioFraming(cf,rig,spec,ui,orbit,elevation)
        else
        local radius=(ui.portrait and 40 or 28.5)*(G.preview or 1)
        local dx,dz=sin(orbit)*radius,-cos(orbit)*radius
        pos=cf*V(dx,clamp(spec.eye+elevation-3,1.52,13),dz)
        target=cf*V(0,2.21,0)
        local direction=CFrame.lookAt(pos,target)
        if ui.portrait then
            target=target-V(0,6.65,0)
            fov=56
        else
            target=target-direction.RightVector*(radius*.182*ui.w/ui.h)
            fov=34.5
        end
        end
    elseif cameraMode==4 then
        local r=ui.portrait and zoom*1.48 or zoom
        pos=cf*V(sin(orbit)*r,elevation,-cos(orbit)*r)
        target=cf*V(0,2.1,0)
        fov=ui.portrait and 55 or 36
    elseif cameraMode==5 then
        pos=body*V(0,spec.eye+.14,-3.19)
        target=body*V(0,spec.eye-2,-63)
        fov=71+8*min(1,abs(v.speed)/245)
    elseif cameraMode==3 and rig.cabin and rig.cabin.inside then
        pos,target,up,fov=rig.cabin:camera(dt,body,v,ui.portrait)
    elseif cameraMode==3 then
        local actualEye=sourceEyes[spec.asset] or (rig.sourcePanel and rig.sourcePanel.eyeAt)
        local eye=body*C(actualEye or V(-1.22,spec.eye,spec.seat))
        local st=rig and rig.kit and rig.kit.meta and rig.kit.meta.steer
        if st and not actualEye then
            -- the driver's eyes sit behind the real steering wheel: up the column and above the rim (R47)
            local n=V(st.n[1],st.n[2],st.n[3]).Unit
            local upw=(V(0,1,0)-n*n.Y).Unit
            eye=body*C(V(st.c[1],st.c[2],st.c[3])+n*1.7+upw*(st.r+.45))
        end
        pos=eye.Position
        target=eye*V(0,actualEye and (spec.asset=="r64_vxr" and -2.5 or -3.2) or -.96,-47)
        up=eye.UpVector
        fov=actualEye and (ui.portrait and 84 or 68) or (ui.portrait and 88 or 76)
    else
        if not canOrbit() then motion.orbitCancel() end
        pos,target,fov=motion.chase(dt,v,spec,cameraMode==2) -- R55: module Motion
    end
    if cameraMode==3 and not garage then -- R117: the driver looks round
        if not canOrbit() then motion.orbitCancel() end local yaw,pitch=motion.peek(dt) if abs(yaw)+abs(pitch)>.002 then local q=CFrame.lookAt(pos,target,up or V(0,1,0))*A(0,yaw,0)*A(pitch,0,0) target=pos+q.LookVector*40 up=q.UpVector end
    end
    if not (garage and G.studio) and cameraMode~=3 and cameraMode~=5 and R.space then
        local from=cf*V(0,3.8,0)
        -- R96: with its back to a wall the camera used to creep into the car or into the house (a black or brown screen).
        -- Now it starts from the open air and looks for a side with room: to the left, to the right, from above, from the front.
        if R.space.inside(from) then for i=1,6 do local q=from+cf.LookVector*(i*4) if not R.space.inside(q) then from=q break end end end
        local want=(pos-from).Magnitude
        local free=(R.space.clip(from,pos)-from).Magnitude
        if not garage and cameraMode<=2 then
            local way=G.camWay or {yaw=0,lift=0,ty=0,tl=0,at=0} G.camWay=way
            if now>=way.at then
                way.at=now+.2 way.ty,way.tl=0,0
                if free<min(want*.6,12) then
                    local best=free
                    for _,o in ipairs({{.7,.1},{-.7,.1},{1.35,.15},{-1.35,.15},{0,.9},{2.4,.2},{-2.4,.2},{0,1.25}}) do
                        local q=from+(A(0,o[1],0)*(pos-from).Unit+V(0,o[2],0)).Unit*want
                        local d=(R.space.clip(from,q)-from).Magnitude
                        if d>best+2 then best,way.ty,way.tl=d,o[1],o[2] if d>min(want*.8,16) then break end end
                    end
                end
            end
            local k=1-math.exp(-dt*(way.ty==0 and way.tl==0 and 3 or 9))
            way.yaw+=(way.ty-way.yaw)*k way.lift+=(way.tl-way.lift)*k
            if abs(way.yaw)+way.lift>.01 then
                pos=from+(A(0,way.yaw,0)*(pos-from).Unit+V(0,way.lift,0)).Unit*want
                target=target:Lerp(from,min(1,(abs(way.yaw)+way.lift)*1.2))
            end
        end
        if pos.Z<-2160 then -- R124: on the hills the camera goes over the ground behind the car, not into it
            local up=0 for i=1,4 do local q=from:Lerp(pos,i/4) local g=R.hills.ground(q.X-R.origin,q.Z) if g then up=math.max(up,(g+2.4-q.Y)/(i/4)) end end
            G.hillUp=(G.hillUp or 0)+(math.min(up,26)-(G.hillUp or 0))*(1-math.exp(-dt*(up>(G.hillUp or 0) and 16 or 4))) if G.hillUp>.01 then pos+=V(0,G.hillUp,0) end
        end
        pos=R.space.clip(from,pos) if G.walkin and not garage then pos=G.walkin.camera(from,pos,v) end -- R115: under the ceiling of a garage at home
        -- R81: a van that stands right behind the car hid it from the camera
        local free=garage and 1 or flow:sight(from,pos,v,G.patrols and G.patrols())
        G.viewFree=G.viewFree or 1
        G.viewFree+=(free-G.viewFree)*(1-math.exp(-dt*(free<G.viewFree and 9 or 2.2)))
        if G.viewFree<.985 then pos=from:Lerp(pos,G.viewFree) end
    end
    if not garage and (cameraMode==3 or cameraMode==5) and (G.motion or 1)>0 then fov=min(96,fov+9*min(1,abs(v.speed)/245)^1.4) if ui.w>ui.h then fov=math.max(60,math.min(fov,math.deg(2*math.atan(math.tan(math.rad(57))*ui.h/ui.w)))) end end -- R119: speed widens the view of the driver too
    camera.CFrame=CFrame.lookAt(pos,target,up or V(0,1,0))
    camera.Focus=C(target)
    camera.FieldOfView=camera.FieldOfView+(fov-camera.FieldOfView)*min(1,dt*13)
end
local lastHit,hadAudio=0,false
-- ===== On foot, pistol, wanted stars and police cars (Claude R21) =====
local footRemote=root:WaitForChild("Foot",30)
local armsRemote=root:WaitForChild("ArmsNet",30)
local StreetBank="rbxassetid://126947639420129"
local Peds=module("Peds")
local street={on=false,cops={},stars=0,seenAt=0,shotAt=0,spawnAt=0,reloadUntil=0,aiming=false,hitFlash=0} G.streetOf=street
local controlsRef
task.spawn(function()
    local pm=player:WaitForChild("PlayerScripts"):WaitForChild("PlayerModule",15)
    if pm then pcall(function() controlsRef=require(pm):GetControls() end) end
end)
local hud=Instance.new("ScreenGui")
hud.Name="NYDStreet" hud.ResetOnSpawn=false hud.IgnoreGuiInset=false hud.DisplayOrder=5
local function chip(text,x,y,w,h,color,parent)
    local b=Instance.new("TextButton")
    b.AnchorPoint=Vector2.new(1,1) b.Position=UDim2.new(1,x,1,y) b.Size=UDim2.fromOffset(w,h)
    b.BackgroundColor3=color b.BackgroundTransparency=.12 b.TextColor3=Color3.new(1,1,1)
    b.Font=Enum.Font.GothamBlack b.TextSize=17 b.Text=text b.AutoButtonColor=true b.Visible=false
    local c=Instance.new("UICorner") c.CornerRadius=UDim.new(0,14) c.Parent=b
    b.Parent=parent or hud
    return b
end
local function polish(b,round,accent)
    local s=Instance.new("UIStroke") s.Color=accent or Color3.fromRGB(255,255,255) s.Transparency=.6 s.Thickness=1.3 -- R123: the same thin glass as the buttons of the drive
    s.ApplyStrokeMode=Enum.ApplyStrokeMode.Border s.Parent=b
    local g=Instance.new("UIGradient") g.Rotation=90
    g.Color=ColorSequence.new(Color3.fromRGB(255,255,255),Color3.fromRGB(170,170,180)) g.Parent=b
    if round then b:FindFirstChildOfClass("UICorner").CornerRadius=UDim.new(.5,0) end
    return b
end
local exitButton=polish(chip("ВЫЙТИ   H",-18,0,150,46,Color3.fromRGB(24,30,40))) exitButton.BackgroundTransparency=.4
exitButton.AnchorPoint=Vector2.new(1,0) exitButton.Position=UDim2.new(1,-18,0,168)
local carLabel=Instance.new("TextLabel")
carLabel.AnchorPoint=Vector2.new(1,0) carLabel.Position=UDim2.new(1,-16,0,104) carLabel.Size=UDim2.fromOffset(190,22)
carLabel.BackgroundTransparency=1 carLabel.Font=Enum.Font.GothamBold carLabel.TextSize=16 carLabel.TextColor3=Color3.fromRGB(255,140,110)
carLabel.TextStrokeTransparency=.4 carLabel.TextXAlignment=Enum.TextXAlignment.Right carLabel.Text="" carLabel.Parent=hud
local soundLabel=Instance.new("TextLabel")
soundLabel.Position=UDim2.new(0,12,1,-30) soundLabel.Size=UDim2.fromOffset(420,20) soundLabel.BackgroundTransparency=1
soundLabel.Font=Enum.Font.Gotham soundLabel.TextSize=13 soundLabel.TextColor3=Color3.fromRGB(255,170,120)
soundLabel.TextXAlignment=Enum.TextXAlignment.Left soundLabel.TextStrokeTransparency=.5 soundLabel.Text="" soundLabel.Parent=hud
local versionTag=soundLabel:Clone() versionTag.Position=UDim2.new(0,8,1,-18) versionTag.TextSize=9 versionTag.TextColor3=Color3.fromRGB(160,170,180)
versionTag.Text="NYD R179" versionTag.Parent=hud
hud.Parent=player:WaitForChild("PlayerGui")
local function sound(start,length,volume,parent,looped)
    local s=Instance.new("Sound")
    s.SoundId=StreetBank s.Volume=volume s.Looped=looped==true
    s.RollOffMaxDistance=900 s.RollOffMinDistance=25
    s.Parent=parent or workspace
    local function region()
        if looped then s.LoopRegion=NumberRange.new(start,start+length) s.PlaybackRegion=NumberRange.new(start,start+length)
        else s.PlaybackRegion=NumberRange.new(start,start+length) end
        s.PlaybackRegionsEnabled=true
    end
    if s.IsLoaded then region() s:Play() else s.Loaded:Once(function() region() s:Play() end) end
    return s
end
local function character()
    local c=player.Character
    return c,c and c:FindFirstChild("HumanoidRootPart"),c and c:FindFirstChildOfClass("Humanoid")
end
-- R55: everything about weapons on foot (controls, aim, recoil, camera, pose, effects, HUD, robbery line) is module Arms.
local Guns=module("Guns")
do -- R150: a car goes flat under the big truck
    local n,last=0,-99
    G.onFlat=function(a,deep)
        local at=V(a.x,(a.y or 0)+1.6,a.z) mix.crash(deep and "h" or "m",deep and 1 or .8,(deep and .74 or .92)+math.random()*.1,at) if deep then mix.crash("g",.8,.95,at) v.shake=max(v.shake or 0,.5) return end
        if now-last>9 then n=0 end last=now n+=1 ui:message(n==1 and "В ЛЕПЁШКУ!" or "В ЛЕПЁШКУ   •   "..n.." ПОДРЯД",1.6,now)
    end
end
G.panelSound=function(at,kind) mix.crash(kind=="tear" and "m" or "d",kind=="tear" and .75 or .55,(kind=="tear" and .92 or .98)+math.random()*.12,at) end -- R103; R137: from the crash bank, the slowed down bullet hit rang like a bell
module("Boom").client({G=G,camera=function() return camera end,sound=function(...) if street.oneShot then street.oneShot(...) end end,ignore=function() return {player.Character or vehicles,vehicles,scene} end}) -- R59: every explosion of the game
local arms=module("Arms").client({ownFrame=function() local b=street.on and rig and rig.body and rig.body.PrimaryPart return b and b.CFrame end,Guns=Guns,G=G,R=R,ui=ui,player=player,input=input,run=run,street=street,flow=flow,Peds=Peds,ny=ny,scene=scene,root=root,remote=armsRemote,
    character=character,camera=function() return camera end,car=function() return Vector3.new(v.x,v.y,v.z) end})
G.arms=arms
-- R59: the own car is blown up. The driver sees it for two seconds, then the server takes him out of it.
function G.ownBoom(at)
    if not rig or not car then return end
    local body=car
    v.speed=0 G.blown={t=os.clock(),seed=math.random(),car=car}
    do local sk=rig.skin if sk and sk.panels and sk.meta and rig.body.PrimaryPart and G.panelsBlast then sk.field=sk.field or G.crushField(sk.meta,sk.dents,sk.roof) G.safe("blast",G.panelsBlast,sk.panels,rig.body,rig.body.PrimaryPart.CFrame,sk.meta,sk.field,sk.dents,1.1) end end -- R103
    G.explodeCar(body,{power=1.1,still=true})
    if not body.PrimaryPart and rig.body then G.boom.burn(rig.body.PrimaryPart,CFrame.new(0,2.4,-3.4),12) end
end
do -- on foot the car's screen is hidden: its messages go to the banner of module Arms
    local say=ui.message
    function ui:message(text,seconds,t) if street.on then arms.say(text,nil,seconds) else say(self,text,seconds,t) end end
end
-- R52: on a phone the button lay on top of the speedometer. In the car it now stands right under the button block.
function G.placeExit()
    local on=street.on
    local vp=camera.ViewportSize
    if vp.X<2 then return end
    local vert=vp.X/vp.Y<1.17
    local f=math.min(vp.X/(vert and 680 or 1240),vp.Y/(vert and 1160 or 736))
    local inset=0 pcall(function() inset=game:GetService("GuiService"):GetGuiInset().Y end)
    if type(inset)~="number" then inset=0 end
    local small=f<.82
    exitButton.Size=small and UDim2.fromOffset(math.floor(122*math.max(f/.6,.8)),36) or UDim2.fromOffset(150,46)
    exitButton.TextSize=small and 13 or 16
    exitButton.AnchorPoint=Vector2.new(1,0)
    -- R122: under the two rows of buttons; on an upright phone in the line of the first row, left of it
    local y=(vert and (ui.rowTop or 109) or ui.below or 174)*f-inset
    local right=30*f
    if vert then local edge=((ui.rowLeft or 320)-8)*f exitButton.Size=UDim2.fromOffset(math.floor(math.min(exitButton.Size.X.Offset,edge-12)),math.floor((ui.rowTall or 60)*f)) right=vp.X-edge end
    exitButton.Position=on and UDim2.new(1,-12,0,52-inset) or -- on foot: under the stars, the right side is free there
         UDim2.new(1,-math.floor(right),0,math.floor(y))
end
function ui.onHop() G.placeExit() end
function ui.onLayout() pcall(G.placeExit) pcall(G.placeCash) end
-- R53: the money stands right under the round map (above it where the map is in the lower corner), on every screen
function G.placeCash()
    local vp=camera.ViewportSize
    if vp.X<2 then return end
    wallet.Enabled=not garage and not (G.story and G.story.playing) and not (G.showroom and G.showroom.on)
    local vert=vp.X/vp.Y<1.17
    local f=math.min(vp.X/(vert and 680 or 1240),vp.Y/(vert and 1160 or 736))
    local touch=input.TouchEnabled
    local small=f<.82
    local w,h=small and 118 or 156,small and 26 or 32
    local H=vp.Y/f
    local x,y=27*f,0
    local inset=0
    if not wallet.IgnoreGuiInset then pcall(function() inset=game:GetService("GuiService"):GetGuiInset().Y end) end
    if type(inset)~="number" then inset=0 end
    if street.on then x,y=12,9+200*(touch and .63 or .89)+8+inset -- on foot the map is not scaled
    elseif touch then y=((vert and H-437 or math.max(93,61/f))+178)*f
    else y=(H-200-8)*f-h end
    G.chipY=(touch and y+h+5 or y-5)/f
    cashLabel.Size=UDim2.fromOffset(w,h) cashLabel.TextSize=small and 16 or 20
    cashLabel.Position=UDim2.fromOffset(math.floor(x),math.floor(y-inset))
    G.purse={x=math.floor(x),y=math.floor(y),w=w,h=h,H=H*f} -- R55: the phone stands next to it (module Phone), the gain above the reputation line
    if G.cashPop then G.cashPop.Position=UDim2.fromOffset(math.floor(x)+w+60,math.floor(y-inset)+h/2-26) end
end
workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(function() pcall(G.placeExit) pcall(G.placeCash) end)
local function setFoot(on)
    if street.on==on then return end
    if G.rise and G.rise.playing then G.rise.stop() end
    if G.photo and G.photo.active then G.photo.close() end -- while street.on still says how the picture began, else street.menu stays on
    street.on=on
    if on and rig then rig:camera(false) end -- from the cockpit view: the parked car gets its glass and seats back
    if on and player:GetAttribute("NoCar") and G.stow then if G.leaveStudio then G.leaveStudio() end G.stow() end
    if rig and rig.skin and rig.skin.swingDoor then rig.skin:swingDoor("L") end
    if on and damageUi then damageUi(nil) end
    G.placeExit() G.placeCash()
    stick,rt,lt,drag=0,0,0,nil table.clear(down)
    street.clearInput()
    motion.orbitCancel()
    local _,_,h=character()
    if on then
        if h then camera.CameraSubject=h end
        camera.CameraType=Enum.CameraType.Custom
        player.CameraMode=Enum.CameraMode.Classic
        player.CameraMaxZoomDistance=26 player.CameraMinZoomDistance=6
        if controlsRef then controlsRef:Enable() end
        -- R53: the game starts on foot, maybe before the control script has loaded
        if not controlsRef then task.spawn(function() local t0=os.clock() repeat task.wait(.2) until controlsRef or os.clock()-t0>15 if controlsRef and street.on then controlsRef:Enable() end end) end
        table.clear(down) drag=nil
        task.spawn(function()
            -- R52: the server holds the character still until this device has the ground under it
            local t0=os.clock()
            repeat
                local _,hrp=character()
                local ray=RaycastParams.new() ray.RespectCanCollide=true ray.FilterDescendantsInstances={player.Character}
                if hrp and hrp.Position.Y>-60 and workspace:Raycast(hrp.Position,Vector3.new(0,-9,0),ray) then break end
                task.wait(.05)
            until os.clock()-t0>5 or not street.on
            if street.on then footRemote:FireServer("landed") end
        end)
        ui:visit(true)
        if not player:GetAttribute("InApartment") then ui:message(arms.mode=="touch" and "ДЕРЖИТЕ КАРТОЧКУ ОРУЖИЯ — ВЕСЬ АРСЕНАЛ" or "H — В МАШИНУ   •   Q — СМЕНА   •   B — АРСЕНАЛ   •   V — ВИД",2.8,now) end
    else
        if h then pcall(function() h:UnequipTools() end) h.AutoRotate=true h.CameraOffset=Vector3.zero end
        input.MouseBehavior=Enum.MouseBehavior.Default
        camera.FieldOfView=70
        arms.leave()
        if controlsRef then controlsRef:Disable() end
        camera.CameraType=Enum.CameraType.Scriptable
        ui:visit(false)
        table.clear(down) flow.protect=flow.time+1.2 cameraMode=ownView() setMode() motion.orbitCancel()
        if not G.toldView then G.toldView=true task.delay(6,function() if not street.on and cameraMode==1 then ui:message("КНОПКА «КАМЕРА»: ВИД ИЗ САЛОНА",4,now) end end) end
    end
end
local function footAction()
    if street.ride then G.ride.leave()
    elseif street.on then footRemote:FireServer("enter")
    elseif not garage and not visiting and not trial.active and not trial.bench and math.abs(v.speed)<4 then
        -- R96: the server does not see the street traffic: tell it which door is free
        local side for i,o in ipairs({V(-6.8,0,0),V(6.8,0,0),V(0,0,11.8)}) do if not side and not flow:taken(C(v.x,v.y,v.z)*A(0,-v.yaw,0)*o,1.6,G.patrols and G.patrols()) then side=i end end
        footRemote:FireServer("exit",side)
    end
end
exitButton.Activated:Connect(footAction)
street.dropButton=polish(chip("ВЫСАДИТЬ",-180,0,150,46,Color3.fromRGB(24,30,40))) street.dropButton.AnchorPoint=Vector2.new(1,0) street.dropButton.BackgroundTransparency=.4
street.dropButton.Activated:Connect(function() if G.ride then G.ride.drop() end end)
input.InputBegan:Connect(function(io,processed)
    if processed or not ready or street.menu or player:GetAttribute("InStore") or player:GetAttribute("InApartment") then return end
    if io.KeyCode==Enum.KeyCode.H or io.KeyCode==Enum.KeyCode.DPadDown then footAction() end
end)
if footRemote then
    footRemote.OnClientEvent:Connect(function(op,kind,fine,turn,gone)
        if op=="force" then if street.force then G.safe("forceEvent",street.force.event,kind,fine) end return end
        if op=="patrolImpact" then
            if not garage and rig and v and typeof(kind)=="Vector3" and typeof(fine)=="Vector3" and type(turn)=="table" then
                D.patrolState(v,turn[1])
                rig.ballistic=v.ballistic
                mix:patrolStrike(turn[2])
                G.patrolMark(rig,v,kind,fine,turn[2],turn[3])
            end
            return
        end
        if op=="note" then
            ui:message(tostring(kind),3.2,now)
            return
        end
        if op=="ram" then if not garage and not street.on and v and rig and type(fine)=="table" then G.safe("rammed",flow.rammed,flow,kind,fine,v,D) end return end
        if op=="takecar" then
            -- An own car leaves the car park or the dealership: it waits at the kerb and you are in it.
            local i,at=tonumber(kind),fine
            if i and Motors[i] and typeof(at)=="Vector3" then
                if not G.sourceReady(Motors[i]) then
                    G.leaveStudio() G.stow()
                    if G.estate then G.estate.veil(true,"ЗАГРУЖАЕМ МОДЕЛЬ") end
                    local t=os.clock()
                    repeat task.wait(.2) until G.sourceReady(Motors[i]) or os.clock()-t>20 or player:GetAttribute("OnFoot")
                    if not G.sourceReady(Motors[i]) or player:GetAttribute("OnFoot") then
                        if G.estate then G.estate.veil(false) end
                        if not player:GetAttribute("OnFoot") and G.estateNet then G.estateNet:FireServer("home") end
                        ui:message("МОДЕЛЬ НЕ ЗАГРУЗИЛАСЬ  •  МАШИНА В ПАРКИНГЕ",3.5,now) return
                    end
                end
                index=i paint=Motors[i].color or 1 if not Motors[i].street then G.homeIndex=i end
                G.stolen=nil
                if G.estate then paint,G.rims=G.estate.look(Motors[i].id) end
                if G.leaveStudio then G.leaveStudio() end
                G.limbo=false
                spawn()
                place({x=at.X,y=at.Y>20 and at.Y or 0,z=at.Z,yaw=type(turn)=="number" and turn or math.pi/2})
                trial={active=false,gates={},next=1,elapsed=0}
                flow.protect=flow.time+3
                if type(turn)~="number" then task.delay(.4,function() footRemote:FireServer("hijack",at) end) end
                motion.sweep()
                if G.estate then G.estate.veil(false) end
                if Motors[i].duty then G.sirenOn=true ui:message(input.TouchEnabled and "СЛУЖЕБНАЯ МАШИНА  •  СИРЕНА И КОМАНДЫ СПРАВА" or "СЛУЖЕБНАЯ МАШИНА  •  H СИРЕНА,  1 ШИПЫ,  2 ИМПУЛЬС,  3 КОМАНДЫ",5,now) else ui:message("ВАША "..(Motors[i].title or Motors[i].name).." "..(Motors[i].series or "").."  •  ХОРОШЕЙ ДОРОГИ",3.2,now) end
            end
            return
        end
        if op=="busted" then
            setFoot(false)
            street.clearCops()
            -- R85: what happened, what it cost, what was taken away
            local text=kind=="blown" and G.blownText(turn) or (kind=="wasted" and (type(turn)=="string" and turn~="" and "ВАС ВЫВЕЛ ИЗ СТРОЯ "..turn or "ВЫ ВЫБЫЛИ") or "ВАС ПОЙМАЛИ").."   •   ШТРАФ $"..(tostring(math.floor(tonumber(fine) or 0)):reverse():gsub("(%d%d%d)","%1,"):reverse():gsub("^,",""))
            local lost=type(gone)=="table" and #gone>0 and "ЗАПРЕЩЁННОЕ ОРУЖИЕ ИЗЪЯТО: "..(#gone>3 and #gone.." ШТ." or table.concat(gone,", ")) or nil
            if lost then task.delay(4.4,function() ui:message(lost,5,now) end) end
            local by=kind=="wasted" and G.fight and G.fight.words() if by then text=text.."\n"..by end
            local bill=G.bill() G.city={} local full=text..(bill and "\n\n"..bill or "")..(lost and "\n\n"..lost or "") G.lastVeil=full
            if G.estate then G.estate.veil(true,full) task.delay(9,function() G.estate.veil(false) end)
            else G.homeCar() spawn() launch(false) end
            ui:message(text,4,now)
        end
    end)
end
-- R143: what one life has cost the city: counted on this device, shown when it ends
G.BILL={cars={14500,"машин разбито"},boom={52000,"взорвано"},cops={68000,"полицейских машин"},posts={3800,"столбов и светофоров"}}
G.city={}
function G.tally(k,n) G.city[k]=(G.city[k] or 0)+(n or 1) end
function G.bill()
    local sum,t=0,{} for _,k in ipairs({"boom","cars","cops","posts"}) do local n=G.city[k] if n and n>0 then sum+=n*G.BILL[k][1] t[#t+1]=G.BILL[k][2]..": "..n end end
    if sum>0 then return "УРОН, НАНЕСЁННЫЙ ГОРОДУ:  $"..(tostring(sum):reverse():gsub("(%d%d%d)","%1,"):reverse():gsub("^,","")).."\n"..table.concat(t,"   •   ") end
end
function G.blownText(who) return (type(who)=="string" and who~="" and "ВАШУ МАШИНУ ВЗОРВАЛ "..who or "ВАША МАШИНА ВЗОРВАЛАСЬ").."   •   ОНА СНОВА В ПАРКИНГЕ" end
player:GetAttributeChangedSignal("OnFoot"):Connect(function() street.seat=nil setFoot(player:GetAttribute("OnFoot")==true) end)
player.CharacterAdded:Connect(function()
    arms.reset()
end)
-- Keep police reports out of the render hot path. The cover test runs at most twice a second.
function street.visibleFrom(from,observer)
    local target=Vector3.new(v.x,v.y+2.6,v.z)
    if street.on then
        local _,r=character()
        if not r then return false end
        target=r.Position+Vector3.new(0,1.3,0)
    end
    local omit={vehicles,observer,ny}
    if player.Character then table.insert(omit,player.Character) end
    local patrol=workspace:FindFirstChild("MidtownPatrol")
    if patrol then table.insert(omit,patrol) end
    local params=RaycastParams.new() params.FilterDescendantsInstances=omit
    return workspace:Raycast(from,target-from,params)==nil
end
-- R55: the police behind the wheel live in module Chase (roads, roles, search, road blocks)
local chase=module("Chase").client({armour=module("Armour"),G=G,R=R,D=D,Motors=Motors,flow=flow,street=street,player=player,ui=ui,scene=scene,ny=ny,vehicles=vehicles,sound=sound,foot=footRemote,
    look=function() return index*100+(tonumber(paint) or 0) end})
if ui.radar then ui.radar.cops=street.cops ui.radar.wanted=function() return player:GetAttribute("Wanted") or 0 end end
local cashPop=Instance.new("TextLabel")
cashPop.AnchorPoint=Vector2.new(0,0) cashPop.Position=UDim2.new(0,30,0,280) cashPop.Size=UDim2.fromOffset(190,26) cashPop.TextXAlignment=Enum.TextXAlignment.Left
cashPop.BackgroundTransparency=1 cashPop.Font=Enum.Font.GothamBlack cashPop.TextSize=20 cashPop.TextColor3=Color3.fromRGB(120,255,150)
cashPop.TextStrokeTransparency=.4 cashPop.Text="" cashPop.TextTransparency=1 cashPop.Parent=hud G.cashPop=cashPop G.placeCash()
local lastCash=player:GetAttribute("Cash")
player:GetAttributeChangedSignal("Cash"):Connect(function()
    local cash=player:GetAttribute("Cash") or 0
    if lastCash and cash>lastCash then
        cashPop.Text="+$"..tostring(math.floor(cash-lastCash))
        cashPop.TextTransparency=0
        game:GetService("TweenService"):Create(cashPop,TweenInfo.new(1.6,Enum.EasingStyle.Quad,Enum.EasingDirection.In),{TextTransparency=1}):Play()
    end
    lastCash=cash
end)
street.force=module("Force").client(G,street,chase,scene)
G.onEnterCar=function() if street.on and footRemote then footRemote:FireServer("enter") end end
-- Hijack: the traffic car becomes your car (closest model of your garage), the traffic actor leaves the street.
local hijackMap={}
for i,s in ipairs(Motors) do if s.asset and not s.auctionOnly and not s.cabin and not s.duty then hijackMap[s.asset.."_t3"]=i hijackMap[s.asset.."_v3"]=i end end
-- R80: crashes of others (street cars, patrol cars, a wreck that rolls over the road) are heard and seen where they happen
flow.plated=function(a) -- R98: how long the side glass of another player's car holds
    local who=a.uid and game:GetService("Players"):GetPlayerByUserId(a.uid) local m=Motors[a.kind or 0] local q=who and m and G.works and G.works.of(who,m.id) if not q then return 1 end
    local _,h=module("Works").shield(q) return h
end
G.paneHold=function() local _,h=module("Works").shield(G.mods) return h>1 and h*2 or 2 end
flow.onKnock=function(at,power,kind,slip)
    local d=(at-camera.CFrame.Position).Magnitude
    if d>420 then return end
    mix:knock(at,power,kind)
    if kind=="r" and d<220 then effects:ground(at,power*26,slip or 0) end
end
if R.space then module("Posts").install(G,R,{knock=function(...) flow.onKnock(...) end,eye=function() return camera.CFrame end,car=function() return not garage and not street.on and v or nil end}) end -- R81: lamp posts and signals give way
G.patrols=function() return street.cops end
flow.onBump=function(uid,q) if footRemote then footRemote:FireServer("ram",uid,q) end end -- R143
flow.onHijack=function(a,obj)
    if not street.on then return end
    local _,hrp=character()
    if street.menu or not hrp or (hrp.Position-Vector3.new(a.x,a.y,a.z)).Magnitude>16 then return end
    local pick=G.kindOf(obj,a.id)
    local at={x=a.x,y=a.y,z=a.z,yaw=a.yaw}
    flow:take(a)
    street.seize(at,obj,pick)
end
-- which car of the list a body in the street is
function G.kindOf(obj,id)
    local kind=obj:GetAttribute("Kit") or ""
    return hijackMap[kind] or hijackMap[kind:gsub("_lod$","")] or ((id or 1)%4+1)
end
-- how: nil = out of the traffic, "quiet" = a lock picked without noise, "police" = one of theirs (R83)
function street.seize(at,obj,pick,how)
    -- R130: the stolen car one gets out of for the next one stays in the street
    if G.stolen and car and rig and v and spec.asset and not spec.police and (v.x-at.x)^2+(v.z-at.z)^2<260^2 and (v.x-at.x)^2+(v.z-at.z)^2>4^2 and not v.tumble then
        local kit=G.kit3 and (G.kit3(spec.asset.."_t3") and spec.asset.."_t3" or G.kit3(spec.asset.."_v3") and spec.asset.."_v3")
        if kit then G.safe("left car",flow.leave,flow,{x=v.x,y=v.y,z=v.z,yaw=v.yaw},kit,palette[paint],v.damage) end
    end
    index=pick
    G.stolen=true G.rims=1
    local nearest=math.huge
    local actual=G.color(obj:GetAttribute("TrafficPaint") or palette[Motors[pick].color])
    for i,hex in ipairs(palette) do
        local col=G.color(hex)
        -- R96: a blue car became a green one: compare what the eye compares, the tint before the lightness
        local h1,s1,v1=col:ToHSV() local h2,s2,v2=actual:ToHSV() local a1,a2=h1*2*math.pi,h2*2*math.pi local c1,c2=s1*v1,s2*v2
        local d=((math.cos(a1)*c1-math.cos(a2)*c2)^2+(math.sin(a1)*c1-math.sin(a2)*c2)^2)*2.4+(v1-v2)^2*.55
        if d<nearest then nearest=d paint=i end
    end
    G.limbo=false
    spawn()
    place(at)
    flow.protect=flow.time+1.5
    footRemote:FireServer("hijack",Vector3.new(at.x,at.y,at.z),pick,how)
    -- R136: he sits in it at once. Before, he stood beside his new car until the server had answered: on a slow line two to thirteen
    -- seconds, in which he took a second car and had both in one place. If the server says no, he stands in the street again.
    local ask={} street.seat=ask setFoot(false)
    task.delay(20,function() if street.seat==ask and player:GetAttribute("OnFoot")==true and not street.on then setFoot(true) end end)
    ui:message((how=="quiet" and "УГНАНО ТИХО" or "УГНАНО").."  •  "..((Motors[pick].title or Motors[pick].name).." "..Motors[pick].series),2.6,now)
end
-- R83: one of theirs. The bar on the roof works, the siren is a button; the traffic gives way to it like to any other
function G.badge()
    local kit=rig.kit if not kit or not kit.name then return end
    for _,k in ipairs(rig.skin and rig.skin.parts or {}) do
        if spec.doors and k.e.side and k.e.cat=="P" then k.part.Color=Color3.fromRGB(236,238,240)
        elseif spec.army and k.e.cat=="C" then k.part.Color=Color3.fromRGB(52,56,42) k.part.Reflectance=.02 end
    end
    rig.bar=spec.squad~="army" and not spec.cannon and module("Chase").bar(rig.body,kit.name,rig.body.PrimaryPart.CFrame) or nil
    if spec.squad then module("Armour").boards(rig.body,rig.body.PrimaryPart.CFrame,spec.squad) end
    rig.barLit=nil
    if G.glideForget then G.glideForget(rig.body) end
end
function street.sirenTick()
    local on=G.sirenOn==true and rig~=nil and rig.bar~=nil and not street.on and not garage
    if rig and rig.bar then
        local Chase=module("Chase") local p=on and Chase.beat(now) or 0
        if rig.barLit~=p then rig.barLit=p Chase.flash(rig.bar,p) end
    end
    local s=street.wail
    if on then
        if not s or not s.Parent then s=sound(1,8,.75,rig.body.PrimaryPart,true) s.Name="Siren" street.wail=s end
        local me=street.me or {} street.me=me me.v=v
        local list=flow.sirens if not list then list=street.alone or {} street.alone=list table.clear(list) flow.sirens=list end
        list[#list+1]=me
    elseif s then s:Destroy() street.wail=nil end
end
-- the prompts at their cars, five times a second
function street.copDoors(x,z)
    local best,bd
    local lists={street.cops,chase.block and chase.block.cars or nil}
    for n,list in pairs(lists) do for _,q in ipairs(list) do
        local k=n==1 and q or q.cop
        local ok,far=chase.takable(k,x,z)
        if ok and street.copCar(k) and (not bd or far<bd) then best,bd=k,far end
    end end
    -- R89: the carriers of the army; they are long, so what counts is the way to their side
    for _,n in ipairs({"tank","tank2"}) do
        local u=street.force and street.force[n]
        if u and not u.down and not u.exit and u.frame and u.Hull then
            local p=u.frame:PointToObjectSpace(Vector3.new(x,u.frame.Position.Y,z)) local dx,dz=math.max(0,abs(p.X)-4.4),math.max(0,abs(p.Z)-11)
            local far=dx*dx+dz*dz
            if far<10^2 and (not bd or far<bd) then best,bd=u,far u.tank=n end
        end
    end
    local pr=street.copPrompt
    if not best then if pr and pr.Enabled then pr.Enabled=false end street.copBest=nil return end
    if not pr or not pr.Parent then
        pr=Instance.new("ProximityPrompt") pr.Name="HijackPolice" pr.Style=Enum.ProximityPromptStyle.Custom pr.HoldDuration=.8
        pr.MaxActivationDistance=11 pr.RequiresLineOfSight=false pr.ActionText="Угнать" pr.Enabled=false
        pr.Triggered:Connect(function() if street.copBest then street.takeCop(street.copBest) end end)
        street.copPrompt=pr
    end
    local at=best.tank and best.Hull or best.model.PrimaryPart
    if pr.Parent~=at then pr.Parent=at end
    pr.MaxActivationDistance=best.tank and 18 or best.unit=="army" and 13 or best.unit=="swat" and 13 or 11 pr.HoldDuration=best.tank and 1.8 or .8
    pr.ObjectText=best.tank and "БТР армии" or best.unit=="army" and "Броневик армии" or best.unit=="swat" and "Броневик спецназа" or "Полицейская машина"
    street.copBest=best
    if not pr.Enabled then pr.Enabled=true end
end
-- which car of the list it is
function street.copCar(k)
    local kit=k.model:GetAttribute("Kit") or ""
    local want=k.tank and "street_btr" or kit:find("^bastion") and (k.unit=="army" and "street_bastion" or "street_swat") or k.unit=="army" and "street_garmy" or kit:find("^gclass") and "street_gpolice" or kit=="police97_t3" and "street_police97" or kit=="police_t3" and "street_police" or nil
    if not want then return end
    for i,m in ipairs(Motors) do if m.id==want then return i end end
end
function street.takeCop(k)
    local _,hrp=character()
    if not street.on or street.menu or not hrp then return end
    if k.tank then -- R89: the server owns the carriers and gives one away only to somebody who stands beside it
        local pick,u,n=street.copCar(k),k,k.tank if not pick or street.force[n]~=u or u.down or not u.frame then return end
        local p,l=u.frame.Position,u.frame.LookVector if (p-hrp.Position).Magnitude>24 then return end
        if street.copPrompt then street.copPrompt.Enabled=false street.copPrompt.Parent=nil end street.copBest=nil
        local stub=Instance.new("Model") street.force.event("drop",n)
        street.seize({x=p.X,y=p.Y,z=p.Z,yaw=math.atan2(l.X,-l.Z)},stub,pick,n) stub:Destroy()
        ui:message(input.TouchEnabled and "БТР ВАШ  •  ОГОНЬ: КНОПКА СПРАВА" or "БТР ВАШ  •  ОГОНЬ: КЛАВИША H",4.5,now)
        return
    end
    local ok,far=chase.takable(k,hrp.Position.X,hrp.Position.Z)
    local pick=ok and far<16^2 and street.copCar(k)
    if not pick then return end
    local model=k.model
    if street.copPrompt then street.copPrompt.Enabled=false street.copPrompt.Parent=nil end street.copBest=nil
    local at=chase.steal(k) if not at then return end
    G.sirenOn=k.unit~="army"
    street.seize(at,model,pick,"police")
    if k.unit=="army" then ui:message("БРОНЕВИК ВАШ  •  ПУЛИ ЕГО ПОЧТИ НЕ БЕРУТ",4,now) return end
    ui:message((input.TouchEnabled and "УГНАНО  •  СИРЕНА: КНОПКА СПРАВА" or "УГНАНО  •  СИРЕНА: КЛАВИША H").."  •  ВСЕ УСТУПАЮТ",4,now)
end
street.block=function() return chase.block end
-- R84: two in one car (module Ride)
do local ok,res=pcall(function() return module("Ride").client({G=G,player=player,street=street,flow=flow,store=root,parent=scene,character=character,Motors=Motors,arms=arms,chase=chase,Chase=module("Chase"),sound=sound,
    car=function() return v,rig end,index=function() return index end,
    say=function(a,b) arms.say(a,b,3.6) if not street.on then ui:message(a,3.6,now) end end,
    ask=function(uid,name,done) G.askRide(uid,name,done) end,
    fade=function() if G.estate then G.estate.veil(true) task.delay(.35,function() G.estate.veil(false) end) end end,
    landed=function() task.spawn(function() task.wait(.3) footRemote:FireServer("landed") end) end})
end) if ok then G.ride=res else warn("[NYD] ride: "..tostring(res)) end end
-- the question to the driver: two big buttons, half a minute
function G.askRide(uid,name,done)
    local gui=player:WaitForChild("PlayerGui") local old=gui:FindFirstChild("NYDRideAsk") if old then old:Destroy() end
    local s=Instance.new("ScreenGui") s.Name="NYDRideAsk" s.ResetOnSpawn=false s.DisplayOrder=57 s.IgnoreGuiInset=true s.Parent=gui
    local vp=camera.ViewportSize local k=math.clamp(math.min(vp.X/900,vp.Y/520),.62,1.2) if vp.X<vp.Y then k=math.clamp(vp.X/460,.62,1.2) end
    local function round(o,r) local c=Instance.new("UICorner") c.CornerRadius=UDim.new(0,r*k) c.Parent=o end
    local f=Instance.new("Frame") f.AnchorPoint=Vector2.new(.5,0) f.Position=UDim2.new(.5,0,0,(vp.X<vp.Y and 210 or 108)*k) f.Size=UDim2.fromOffset(420*k,122*k) f.BackgroundColor3=Color3.fromRGB(12,17,24) f.BackgroundTransparency=.06 f.BorderSizePixel=0 f.Parent=s round(f,16)
    local function text(y,h,msg,size,color,font) local t=Instance.new("TextLabel") t.BackgroundTransparency=1 t.Position=UDim2.fromOffset(16*k,y*k) t.Size=UDim2.fromOffset(388*k,h*k) t.Font=font t.TextSize=size*k t.TextColor3=color t.Text=msg t.TextXAlignment=Enum.TextXAlignment.Center t.TextTruncate=Enum.TextTruncate.AtEnd t.Parent=f end
    text(10,24,name.." хочет сесть к вам",19,Color3.fromRGB(244,248,252),Enum.Font.GothamBlack) text(35,18,"Он сможет стрелять из окна",14,Color3.fromRGB(157,176,194),Enum.Font.GothamMedium)
    local function button(x,w,msg,bg,fg,yes) local b=Instance.new("TextButton") b.Position=UDim2.fromOffset(x*k,64*k) b.Size=UDim2.fromOffset(w*k,46*k) b.BackgroundColor3=bg b.BorderSizePixel=0 b.Font=Enum.Font.GothamBlack b.TextSize=17*k b.TextColor3=fg b.Text=msg b.Name=yes and "Yes" or "No" b.Selectable=false b.Parent=f round(b,12)
        b.Activated:Connect(function() if s.Parent then s:Destroy() done(yes) end end) end
    button(12,240,"ПУСТИТЬ",Color3.fromRGB(255,176,58),Color3.fromRGB(20,24,31),true) button(260,148,"НЕТ",Color3.fromRGB(43,54,69),Color3.fromRGB(244,248,252),false)
    task.delay(26,function() if s.Parent then s:Destroy() end end)
end
-- R102: the chain saw opens a parked car faster than the pick, and the whole street hears it
flow.calm=function() return player:GetAttribute("Peace")==true end -- R104: in peace nobody rams
flow.onSawn=function(p,obj)
    local x,_,z=flow:bay(p) flow:hoot(p) footRemote:FireServer("alarm",Vector3.new(x,0,z)) ui:message("ЗАМОК СРЕЗАН  •  САДИТЕСЬ, ПОЛИЦИЯ УЖЕ ЕДЕТ",3,now)
end
-- R83: a parked car is locked. Its lock is picked by hand (module Lock)
flow.onPick=function(p,obj)
    local _,hrp=character()
    if not street.on or street.menu or not hrp or not G.lock then return end
    local pick=G.kindOf(obj,1) local m=Motors[pick]
    local x,y,z=flow:bay(p)
    if (hrp.Position-Vector3.new(x,y,z)).Magnitude>16 then return end
    if p.sawOf==obj and (p.saw or 0)>=1.6 then p.saw=nil street.seize({x=x,y=y,z=z,yaw=select(4,flow:bay(p))},obj,pick,"quiet") flow:emptied(p) return end -- R102: its lock is sawn off
    G.lock.open({level=G.lockOf(module("Life").value(m)),title=(m.title or m.name).." "..(m.series or ""),
        there=function()
            local _,r=character() local bx,by,bz=flow:bay(p)
            return street.on and p.car==obj and r~=nil and (r.Position-Vector3.new(bx,by,bz)).Magnitude<20
        end,
        done=function(what)
            if p.car~=obj then return end
            local bx,by,bz,yaw=flow:bay(p)
            if what=="open" then
                street.seize({x=bx,y=by,z=bz,yaw=yaw},obj,pick,"quiet") flow:emptied(p)
            elseif what=="lost" then
                flow:hoot(p) footRemote:FireServer("alarm",Vector3.new(bx,by,bz)) ui:message("СРАБОТАЛА СИГНАЛИЗАЦИЯ  •  УХОДИТЕ",3,now)
            end
        end})
end
do local Lock=module("Lock") G.lock=Lock.client({G=G,player=player,street=street,input=input,run=run}) G.lockOf=Lock.of end
local runAt=0
local function runOver(hrp,x,z,yaw,speed,y)
    if y and math.abs(hrp.Position.Y-(y+3))>7 then return end -- e.g. you are upstairs in an apartment
    local lx=(hrp.Position.X-x)*math.cos(yaw)+(hrp.Position.Z-z)*math.sin(yaw)
    local lz=-(hrp.Position.X-x)*math.sin(yaw)+(hrp.Position.Z-z)*math.cos(yaw)
    if math.abs(lx)<3.8 and math.abs(lz)<8.6 and math.abs(speed)>12 and now>runAt then
        runAt=now+1.2
        local fwd=Vector3.new(math.sin(yaw),0,-math.cos(yaw))*(speed>0 and 1 or -1)
        hrp.AssemblyLinearVelocity=fwd*math.min(90,math.abs(speed)*.7)+Vector3.new(0,28,0)
        local _,_,h=character()
        if h then h:ChangeState(Enum.HumanoidStateType.FallingDown) end
        footRemote:FireServer("hitbycar",math.abs(speed))
    end
end
task.spawn(function() -- R87, R167: the shops; the case of watches and the wrist before the eyes
    pcall(function() module("Watches").client({G=G,player=player,street=street,net=root:WaitForChild("BoutiqueNet"),Boutique=module("Boutique"),Sun=module("Sun"),Guns=Guns,Rooms=module("Rooms"),camera=function() return camera end,
        shop=function() local s=G.life and G.life.byId and G.life.byId.boutique_time if s then G.life.go(s,true) end end}) end)
    module("Boutique").client({G=G,R=R,store=root,player=player,street=street,input=input,camera=function() return camera end})
end)
local shopRemote=root:WaitForChild("Shop",30)
if shopRemote then Guns.bench({black=function() if G.life and G.life.black then G.life.black() end end,G=G,player=player,run=run,input=input,street=street,shop=shopRemote,Shoot=module("Arms"),camera=function() return camera end,view=function() return camera.ViewportSize end,chime=function() if not mix.muted then mix:chime() end end}) end -- R59: the bench of the gun store
do
local screen,draw,sel,scrollY,busy,notice,detailsY,link,currentData
local ink=Color3.fromRGB(17,22,32)
local panel=Color3.fromRGB(34,42,55)
local stone=Color3.fromRGB(168,185,201)
local paper=Color3.fromRGB(241,245,251)
local mint=Color3.fromRGB(115,236,198)
local gold=Color3.fromRGB(255,199,116)
local rose=Color3.fromRGB(248,126,133)
local function close()
    currentData=nil
    if link then link:Disconnect() link=nil end
    if screen then screen:Destroy() screen=nil end
    street.menu=false street.mouseFire=false street.firing=false
end
local function rect(parent,typeName,x,y,w,h,bg)
    local f=Instance.new(typeName) f.Size=UDim2.fromOffset(w,h) f.Position=UDim2.fromOffset(x,y)
    f.BackgroundColor3=bg or ink f.BackgroundTransparency=bg and 0 or 1 f.BorderSizePixel=0
    if bg then local r=Instance.new("UICorner") r.CornerRadius=UDim.new(0,9) r.Parent=f end
    f.Parent=parent return f
end
local function label(f,x,y,w,h,msg,col,size)
    local t=rect(f,"TextLabel",x,y,w,h)
    t.Text=msg t.TextColor3=col or paper t.Font=Enum.Font.GothamBold t.TextSize=size or 15
    t.TextXAlignment=Enum.TextXAlignment.Left t.TextTruncate=Enum.TextTruncate.AtEnd
    return t
end
local function list(f,x,y,w,h,canvas)
    local sc=rect(f,"ScrollingFrame",x,y,w,h)
    sc.CanvasSize=UDim2.fromOffset(0,canvas) sc.ScrollBarThickness=4 sc.ScrollBarImageColor3=stone
    sc.ScrollingDirection=Enum.ScrollingDirection.Y sc.Active=true return sc
end
local function request(id)
    if busy or not screen then return end
    busy=true
    local ok,res=pcall(function() return shopRemote:InvokeServer("arms",id) end)
    notice=ok and (res==true and "Готово" or ({cash="Не хватает денег",away="Подойдите к кассе",full="Уже максимум",wait="Повторите через мгновение"})[res]) or "Нет ответа"
    local got,new=pcall(function() return shopRemote:InvokeServer("catalog") end)
    busy=false
    if screen then
        if got and new and currentData and currentData.mode==new.mode then draw(new) else close() end
    end
end
draw=function(data)
    currentData=data
    local portrait=camera.ViewportSize.X<camera.ViewportSize.Y
    local w,h=portrait and 412 or 754,portrait and 675 or 435
    screen:ClearAllChildren()
    local frame=rect(screen,"Frame",0,0,w,h,ink)
    frame.AnchorPoint=Vector2.new(.5,.5) frame.Position=UDim2.fromScale(.5,.5) frame.Active=true
    local scale=Instance.new("UIScale") scale.Parent=frame
    local function resize()
        if not screen or not scale.Parent then return end
        scale.Scale=math.max(.1,math.min(1.23,(screen.AbsoluteSize.X-14)/w,(screen.AbsoluteSize.Y-14)/h))
    end
    resize()
    if link then link:Disconnect() end
    link=screen:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
        if not screen or not frame.Parent then return end
        if (camera.ViewportSize.X<camera.ViewportSize.Y)~=portrait then draw(data) else resize() end
    end)
    label(frame,18,8,w-200,32,"LIBERTY   /   АРСЕНАЛ",mint,18)
    label(frame,w-172,10,120,28,"$ "..data.cash,paper,17)
    local x=rect(frame,"TextButton",w-43,6,36,35,panel) x.Text="×" x.TextColor3=paper x.TextSize=23 x.Activated:Connect(close)
    local lw=portrait and w-32 or 305
    local left=list(frame,14,54,lw,portrait and 202 or 351,#data.items*59)
    local dx=portrait and 14 or 336 local dy=portrait and 271 or 54 local dw=w-dx-14
    local item=data.items[sel] or data.items[1]
    local function price(a)
        if a.active then return "Снять",mint end
        if a.owned then return "Установить",paper end
        return "$"..a.price, a.price>data.cash and rose or gold
    end
    for i,a in ipairs(data.items) do
        local row=rect(left,"TextButton",0,(i-1)*59,lw-10,54,a==item and Color3.fromRGB(42,72,76) or panel)
        row.Text=""
        local cost,col=price(a)
        label(row,12,4,lw-33,24,a.title,paper,15)
        label(row,12,27,lw-136,21,a.group,stone,13)
        local state=label(row,lw-140,27,118,21,a.active and "Надето" or a.owned and "Куплено" or cost,col,14)
        state.TextXAlignment=Enum.TextXAlignment.Right
        row.Activated:Connect(function()
            if busy then return end
            sel=i scrollY=left.CanvasPosition.Y detailsY=0 notice=nil draw(data)
        end)
    end
    left.CanvasPosition=Vector2.new(0,scrollY)
    label(frame,dx,dy,dw,26,item.title,paper,19)
    local stats=item.mag and string.format("%d × %d  •  %d патр.  •  %.2f с%s  •  %d м",item.damage,item.pellets,item.mag,item.reload,item.shells and "/шт" or "",math.floor(item.range*.28)) or ""
    if item.supply then
        stats=item.armor and ("Защита "..math.floor(data.armor).." → "..item.armor.."   •   без лечения") or "Здоровье до 100   •   броня сохраняется"
        if item.armor and data.armor>=item.armor then stats="Уже надета такая же или более прочная броня" end
    end
    label(frame,dx,dy+27,dw,24,stats,stone,14)
    local a=item.mag and string.format("Темп %d/мин  •  Разброс %.2f  •  Отдача %.1f",60/item.rate,item.spread*1000,item.kick*1000) or ""
    if item.clip then
        a=string.format("%d + %d   •   %d/мин   •   разброс %.2f   •   отдача %.1f",item.clip,item.stock,60/item.rate,item.spread*1000,item.kick*1000)
    end
    label(frame,dx,dy+50,dw,21,a,mint,13)
    local entries=item.mods or {}
    if not item.owned then entries={item} end
    local right=list(frame,dx,dy+80,dw,h-dy-114,#entries*62+2)
    if #entries==0 then label(right,0,2,dw,42,"Куплено  •  дополнительных модулей нет",stone,14) end
    for j,b in ipairs(entries) do
        local row=rect(right,"TextButton",0,(j-1)*62,dw-9,56,panel) row.Text=""
        local cost,col=price(b)
        local title=b==item and "Купить" or b.title
        label(row,11,4,dw-150,24,title,paper,15)
        local sub=b.desc or (b.active and "Уже надето" or b.owned and "Из гардероба" or "Сразу после оплаты")
        label(row,11,28,dw-138,22,sub,stone,13)
        local status=label(row,dw-141,7,118,41,cost,col,15)
        status.TextXAlignment=Enum.TextXAlignment.Right
        if b.color then rect(row,"Frame",dw-182,11,32,32,Color3.fromHex(string.format("%06x",b.color))) end
        row.Activated:Connect(function()
            scrollY=left.CanvasPosition.Y detailsY=right.CanvasPosition.Y
            if not b.owned and b.price>(player:GetAttribute("Cash") or data.cash) then
                data.cash=player:GetAttribute("Cash") or data.cash
                notice="Не хватает $"..(b.price-data.cash) draw(data) return
            end
            request(b.id)
        end)
    end
    right.CanvasPosition=Vector2.new(0,detailsY)
    label(frame,15,h-30,w-30,26,data.temporary and "Временная сессия • сохранения отключены" or notice or ("Выбор слева   /   Модули одного типа заменяют друг друга"),gold,13)
end
function G.openCatalog()
    street.hidePicker()
    if screen then close() return end
    if busy then return end
    busy=true
    local ok,data=pcall(function() return shopRemote:InvokeServer("catalog") end)
    busy=false
    if not ok or not data or not street.on then return end
    if (data.mode=="arms" or data.mode=="black") and G.bench then G.bench.open(data) return end
    sel=data.mode=="arms" and 4 or 1 scrollY=0 detailsY=0 notice=nil
    street.menu=true street.clearInput()
    screen=Instance.new("ScreenGui") screen.Name="NYDAtelier" screen.ResetOnSpawn=false screen.DisplayOrder=120
    screen.Parent=player:WaitForChild("PlayerGui")
    local token=screen
    draw(data)
    task.spawn(function()
        while token==screen do
            local data=currentData
            local _,r=character()
            if not r or not street.on or (data.mode=="arms" and not player:GetAttribute("InStore")) then close() break end
            local cash=player:GetAttribute("Cash")
            if not busy and cash and data.cash~=cash then
                data.cash=cash
                local current=screen:FindFirstChildOfClass("Frame")
                if current then
                    local scrolls={}
                    for _,child in ipairs(current:GetChildren()) do if child:IsA("ScrollingFrame") then table.insert(scrolls,child.CanvasPosition.Y) end end
                    scrollY=scrolls[1] or 0 detailsY=scrolls[2] or 0
                end
                draw(data)
            end
            task.wait(.25)
        end
    end)
end
end
local function streetTick(dt)
    -- Driving score turns into money (server converts and caps it).
    if score<(street.lastScore or 0) then street.lastScore=score end
    street.bank=(street.bank or 0)+(score-(street.lastScore or 0))
    street.lastScore=score
    if now>(street.payAt or 0) and street.bank>=60 and footRemote then
        street.payAt=now+2.5
        local points=math.min(4000,math.floor(street.bank/10)*10)
        footRemote:FireServer("earn",points)
        street.bank-=points
    end
    local onFoot=street.on
    local outside=onFoot and not street.menu and not player:GetAttribute("InStore") and not player:GetAttribute("InApartment")
    local touch=input.TouchEnabled
    exitButton.Visible=ready and not garage and not G.limbo and not visiting and not onFoot and math.abs(v.speed)<4 and not trial.active and not trial.bench
    if G.enterPrompt then G.enterPrompt.Enabled=outside and not G.limbo end
    if onFoot then
        local _,hrpRun=character()
        if hrpRun then
            exitButton.Visible=outside and (street.ride~=nil or (hrpRun.Position-Vector3.new(v.x,v.y,v.z)).Magnitude<=16)
            for _,a in ipairs(street.ride and {} or flow.cars) do
                if a.obj and not (a.hidden and flow.time<a.hidden) and (a.x-hrpRun.Position.X)^2+(a.z-hrpRun.Position.Z)^2<14^2 then runOver(hrpRun,a.x,a.z,a.yaw,a.velocity,a.y) end
            end
            for _,cop in ipairs(street.cops) do
                if not cop.dead and (cop.v.x-hrpRun.Position.X)^2+(cop.v.z-hrpRun.Position.Z)^2<14^2 then runOver(hrpRun,cop.v.x,cop.v.z,cop.v.yaw,cop.v.speed,cop.v.y) end
            end
        end
    end
    street.dropButton.Visible=not onFoot and not garage and not visiting and G.ride~=nil and G.ride.mates()>0 and math.abs(v.speed)<4
    if street.dropButton.Visible then street.dropButton.Position=UDim2.new(exitButton.Position.X.Scale,exitButton.Position.X.Offset-exitButton.Size.X.Offset-8,0,exitButton.Position.Y.Offset) street.dropButton.Size=exitButton.Size street.dropButton.TextSize=exitButton.TextSize end
    exitButton.Text=onFoot and not street.ride and (touch and "В МАШИНУ" or "В МАШИНУ   H") or (touch and "ВЫЙТИ" or "ВЫЙТИ   H")
    arms.tick(dt,outside)
    local health=player:GetAttribute("CarHealth") or 100
    local puncture=v.ballistic and v.ballistic.count>0
    carLabel.Text=(health<100 and not onFoot) and ((puncture and "ПРОКОЛ  " or "МАШИНА  ")..math.floor(health).."%") or ""
    -- Running over officers with the car.
    if not onFoot and math.abs(v.speed)>20 then
        local folder=workspace:FindFirstChild("MidtownPatrol")
        if folder and now>(street.runAt or 0) then
            for _,m in ipairs(folder:GetChildren()) do
                local r=m:FindFirstChild("HumanoidRootPart")
                if r and (r.Position-Vector3.new(v.x,r.Position.Y,v.z)).Magnitude<7 then street.runAt=now+.3 footRemote:FireServer("runover",m) end
            end
        end
    end
    if now>(street.audioCheck or 12) and not street.audioDone then
        street.audioCheck=now+5
        if not street.audioPreload then
            -- a Sound that has never been played is not fetched yet: preload them first, then judge
            street.audioPreload=true
            task.spawn(function()
                local list={}
                for _,sv in ipairs(game:GetService("SoundService"):GetChildren()) do if sv:IsA("Sound") then list[#list+1]=sv end end
                pcall(function() game:GetService("ContentProvider"):PreloadAsync(list) end)
                street.audioReady=true
            end)
        end
        if street.audioReady then
            local missing={}
            for _,sv in ipairs(game:GetService("SoundService"):GetChildren()) do
                if sv:IsA("Sound") and string.find(sv.SoundId,"rbxassetid") and not sv.IsLoaded then missing[#missing+1]=sv.Name end
            end
            if #missing>0 and not street.audioTold then street.audioTold=true warn("[NYD] sounds not loaded: "..table.concat(missing,", "):sub(1,160)) end -- R55: not on the screen
            if #missing==0 then street.audioDone=true end
        end
    end
    local tx,tz=v.x,v.z
    if onFoot then local _,hrp=character() if hrp then tx,tz=hrp.Position.X,hrp.Position.Z end end
    street.top=spec and spec.top
    if not garage then local hot=clamp(player:GetAttribute("Wanted") or 0,0,5) if hot>0 then hot=max(hot,player:GetAttribute("SwatPress") or 0) end chase.tick(dt,v,tx,tz,onFoot,hot,now) elseif #street.cops>0 then chase.clear() end
    street.sirenTick()
    if outside and not street.ride then if now>(street.doorAt or 0) then street.doorAt=now+.2 street.copDoors(tx,tz) if G.ride then local _,r=character() G.ride.doors(r and r.Position) end end
    elseif street.copPrompt and street.copPrompt.Enabled then street.copPrompt.Enabled=false end
    G.safe("force",street.force.tick,dt,tx,tz,street.stars or 0)
end
-- Headlights: automatic (dusk to dawn) until the driver presses the button; then on or off as chosen (R49).
G.lampChoice=nil
function headlamps()
    if garage and G.studio then return G.previewLampChoice==true end
    if G.lampChoice~=nil then return G.lampChoice end
    return G.lightsOn==true
end
-- The parked car is solid for people on foot.
local carHull
local function hullTick(on)
    if on and rig and rig.skin and rig.skin.meta and rig.body and rig.body.PrimaryPart then
        if not carHull or carHull.rig~=rig or carHull.parts[1].Parent==nil then
            if carHull then for _,p in ipairs(carHull.parts) do p:Destroy() end end
            carHull={rig=rig,parts=G.hull(rig.body.PrimaryPart.CFrame,rig.skin.meta,workspace)}
        end
    elseif carHull then
        for _,p in ipairs(carHull.parts) do p:Destroy() end
        carHull=nil
    end
end
-- Automatic quality samples only the ordinary driving view, never modal screens
-- or the apartment/park/foot modes whose budgets have a different workload.
function G.autoQualityDriving()
    return G.automatic and not garage and not street.on and not player:GetAttribute("OnFoot") and not visiting
        and not player:GetAttribute("InApartment") and not player:GetAttribute("InParking") and not player:GetAttribute("InStore")
        and not G.limbo and not G.opening and not trial.bench and not street.menu and not G.purchase
        and not G.photoOn and not (G.photo and G.photo.active) and not (G.rise and G.rise.playing)
        and ui:cameraAvailable() and not (G.career and G.career.isOpen())
        and not (G.radio and G.radio.isOpen()) and not (G.life and (G.life.isOpen() or G.life.sheet)) and not (G.estate and G.estate.panel)
end
-- R102: a level that has held for forty seconds is written down for the next visit
function G.autoKeep(active,dt)
    if not active then return end
    if G.keepLevel~=G.quality then G.keepLevel=G.quality G.keepTime=0 end
    G.keepTime+=dt
    local i=input.TouchEnabled and 1 or 2 G.autoHeld=G.autoHeld or {0,0}
    if G.keepTime>40 and G.autoHeld[i]~=G.quality and (player:GetAttribute("NYD_Video")~=nil or os.clock()-(G.bornAt or 0)>60) then
        G.autoHeld[i]=G.quality G.auto=math.max(G.quality,G.autoBase-1) save()
    end
end
G.bornAt=os.clock()
-- R67: one broken part must never stop the whole game: it is skipped for the frame and named in the log once.
do
    local told={}
    local function why(e) return debug.traceback(tostring(e),2) end
    G.heavy={} -- R98: what each part costs: total and worst, for the frame log
    function G.safe(name,f,...)
        local t0=os.clock()
        local r=table.pack(xpcall(f,why,...))
        local t,h=os.clock()-t0,G.heavy[name] if not h then h={0,0} G.heavy[name]=h end h[1]+=t if t>h[2] then h[2]=t end
        if r[1] then return table.unpack(r,2,r.n) end
        local k=name..tostring(r[2]):sub(1,90)
        if not told[k] then told[k]=true warn("[NYD] "..name.." failed:",tostring(r[2]):sub(1,600)) end
    end
end
-- R153: what lies round the player whatever carries him: his feet, a car, a helicopter, a flying bike. In the air none of this used to run: the
-- golden convoy, the cash truck, the districts beyond the river were not there until he landed
function G.around(walker,delta,up)
    if G.solara then G.safe("solara",G.solara.tick,math.min(delta,.1)) end
    if G.gold then G.safe("gold",G.gold.tick,camera.CFrame.Position,math.min(delta,.1)) end
    do local e=G.lodEye or {n=0} local q=camera.CFrame e.x,e.z,e.lx,e.lz,e.n=q.X,q.Z,q.LookVector.X,q.LookVector.Z,(e.n+1)%600 G.lodEye=e end
    if not garage and G.farCars then G.farCars(camera.CFrame.Position,camera.FieldOfView,os.clock()) end
    if G.woods then G.safe("woods",G.woods,camera.CFrame.Position,os.clock()) end
    if G.snow then G.safe("winter",G.snow.tick,math.min(delta,.1)) end if G.newyear then G.safe("newyear",G.newyear.tick,math.min(delta,.1)) end
    if G.yard then G.safe("yard",G.yard.frame,os.clock(),camera.CFrame.Position) end
    if G.convoy then G.safe("convoy",G.convoy.tick,math.min(delta,.12),walker,garage or trial.active or G.story and G.story.on) end
    if walker.x>R.origin+1700 and walker.x<R.origin+11000 or G.airport.active then G.safe("airport",G.airport.tick,walker,math.min(delta,.12),up) if G.liberty and not up then G.safe("airport gates",G.liberty.tick,walker.x-R.origin,walker.z,math.min(delta,.1)) end end
    if G.luna then G.safe("luna",G.luna.tick,camera.CFrame.Position,math.min(delta,.1)) end if G.red then G.safe("redwater",G.red.tick,camera.CFrame.Position,math.min(delta,.1)) end
    if G.parkside then G.safe("parkside",G.parkside.tick,camera.CFrame.Position) end
    if G.coral then G.safe("coral",G.coral.tick,camera.CFrame.Position,math.min(delta,.1)) end
    if G.landView then G.safe("land",G.landView.tick,camera.CFrame.Position) end
    if G.riverdale then G.safe("riverdale",function(e,d) G.riverdale.tick(e) G.riverdale.swing(d) end,camera.CFrame.Position,math.min(delta,.1)) end if G.queens then G.safe("queens",G.queens.tick,camera.CFrame.Position) end if G.scrap then G.safe("scrapyard",G.scrap.step,camera.CFrame.Position,math.min(delta,.1)) end if G.spray then G.safe("graffiti",G.spray.step,camera.CFrame.Position) end if G.uptown then G.safe("uptown",G.uptown.tick,camera.CFrame.Position) end if G.edge then G.safe("edge",G.edge.tick,camera.CFrame.Position) end if G.hamptons then G.safe("hamptons",G.hamptons.step,camera.CFrame.Position) end if G.green then G.safe("green",G.green.tick,camera.CFrame.Position) end if G.museum then G.safe("museum",G.museum.step,camera.CFrame.Position) end if G.fort then G.safe("fort",G.fort.step,camera.CFrame.Position,math.min(delta,.1)) end if G.port then G.safe("port",G.port.step,camera.CFrame.Position,math.min(delta,.1)) end
    if G.hills then G.safe("hills",G.hills.tick,camera.CFrame.Position,math.min(delta,.1),Vector3.new(walker.x,walker.y or 0,walker.z)) end
    if up then
        if G.liberty and walker.x>R.origin+1700 then G.safe("airport gates",G.liberty.tick,walker.x-R.origin,walker.z,math.min(delta,.1)) end
        if G.jail then G.safe("jail",G.jail.tick,camera.CFrame.Position,math.min(delta,.1)) end if G.gangs then G.safe("gangs",G.gangs.tick,math.min(delta,.1)) end if G.swat then G.safe("swat",G.swat.tick,math.min(delta,.1)) end
        if G.showroom then G.safe("showroom",G.showroom.tick,math.min(delta,.1)) end if G.cannon then G.safe("cannon",G.cannon.tick,math.min(delta,.1)) end
    end
end
local function render(delta)
    if not ready then return end
    if G.inspectPanels and (not garage or not G.studio or player:GetAttribute("OnFoot")) then G.closeInspection() end
    if rig and v then
        D.patrolState(v,not garage and player:GetAttribute("PatrolDamage") or nil)
        rig.ballistic=v.ballistic
    end
    -- Update parked/on-foot/photo effects too, without waiting for another damage serial.
    if rig and rig.skin and rig.skin.steam and (rig.skin.steamFx or (v.radiator or 0)>=.3 or v.ballistic and v.ballistic.motor>=2) then rig.skin:steam(v) end
    if rig and rig.plume then effects:smoke(rig,v) end
    if G.roadLight then
        if garage or G.limbo or G.blown or not car or not car.Parent then G.roadLight.hide() end
        G.safe("lamps",G.lampLight.tick,G,math.min(delta,.1),workspace.CurrentCamera.CFrame.Position)
    end
    if rig and v and not garage and not street.on then G.tank(rig,v,player:GetAttribute("CarHealth") or 100,math.min(delta,.1)) end
    if G.estate then G.safe("estate",G.estate.tick,math.min(delta,.1)) end
    if G.radio then G.safe("radio",G.radio.tick,math.min(delta,.1)) end
    if G.prompts then G.safe("prompts",G.prompts.tick,math.min(delta,.1)) end
    if G.career then G.safe("career",G.career.tick,math.min(delta,.1),v) end
    if G.limbo and not street.on and not garage then G.autoQualityStep(G.autoBudget,G.quality,false,delta) now=now+math.min(.102,delta) return end
    if G.photo then
        if G.photo.active then G.autoQualityStep(G.autoBudget,G.quality,false,delta) G.photoFrame(math.min(delta,.06)) return end
        G.photo.door()
    end
    if G.copter then
        G.safe("copters",G.copter.tick,math.min(delta,.1))
        if G.copter.flying then G.autoQualityStep(G.autoBudget,G.quality,false,delta) G.photoFrame(math.min(delta,.06)) G.safe("copter",G.copter.frame,math.min(delta,.1)) do local f=G.copter.flying local q=f and f.s or camera.CFrame.Position G.around(setmetatable({x=q.x or q.X,y=q.y or q.Y,z=q.z or q.Z,speed=0},{__index=v}),delta,true) end if G.trade then G.safe("trade",G.trade.air,math.min(delta,.1)) end if G.life and G.life.air then G.safe("life",G.life.air) end return end
    end
    if G.rise then
        if G.rise.playing then G.autoQualityStep(G.autoBudget,G.quality,false,delta) G.photoFrame(math.min(delta,.06)) G.rise.frame(math.min(delta,.06)) return end
        G.rise.tick()
    end
    if G.story then -- R71: the arrival
        if G.story.playing then G.autoQualityStep(G.autoBudget,G.quality,false,delta) G.photoFrame(math.min(delta,.06)) G.story.frame(math.min(delta,.06)) return end
        G.safe("story",G.story.tick)
    end
    if G.life then G.safe("life",G.life.tick,math.min(delta,.1)) end
    if G.moments and not garage then
        local x,z,yaw=v.x,v.z,v.yaw
        if street.on then local _,hrp=character() if hrp then x,z=hrp.Position.X,hrp.Position.Z local l=hrp.CFrame.LookVector yaw=math.atan2(l.X,-l.Z) end end
        G.moments.tick(math.min(delta,.06),x,z,yaw,street.on and 0 or v.speed,not G.limbo and not visiting and not trial.bench or street.on and not player:GetAttribute("InApartment") and not player:GetAttribute("InParking"),not street.on)
    end
    local wasVisiting=visiting
    visiting=shops(v,math.min(delta,.12),not garage and not trial.active and not trial.bench)
    local walker=v
    if street.on then
        local _,hrp=character()
        if hrp then walker=setmetatable({x=hrp.Position.X,z=hrp.Position.Z,speed=0},{__index=v}) end
    end
    if not (garage and G.studio) then G.safe("crowds",crowds,walker,math.min(delta,.12),not (garage or visiting or trial.bench)) end
    if G.heist then G.safe("heist",G.heist.tick,math.min(delta,.12),walker) end
    if G.showroom then G.safe("showroom",G.showroom.tick,math.min(delta,.1)) end
    if G.perks then G.safe("perks",G.perks.tick,math.min(delta,.1)) end
    if G.trade then G.safe("trade",G.trade.tick,math.min(delta,.1)) end
    if G.gangs then G.safe("gangs",G.gangs.tick,math.min(delta,.1)) end
    if G.swat then G.safe("swat",G.swat.tick,math.min(delta,.1)) end if G.jail then G.safe("jail",G.jail.tick,camera.CFrame.Position,math.min(delta,.1)) end
    if G.start then G.safe("start",G.start.tick,math.min(delta,.1)) end if G.ten then G.safe("ten",G.ten.tick,math.min(delta,.1)) end if G.firstNight then G.safe("night",G.firstNight.tick,math.min(delta,.1)) end if G.caper then G.safe("caper",G.caper.tick,math.min(delta,.1)) end
    if G.market then G.safe("market",G.market.tick,math.min(delta,.1)) end
    if G.cannon then G.safe("cannon",G.cannon.tick,math.min(delta,.1)) end
    G.around(walker,delta,false) if G.doors then G.safe("doors",G.doors.tick,math.min(delta,.1)) end if G.fuel then G.safe("fuel",G.fuel.tick,V(walker.x,walker.y,walker.z),math.min(delta,.1)) end if G.drifts then G.safe("drifts",G.drifts.step,V(walker.x,walker.y,walker.z),walker==v and not street.on and not garage and v or nil) end -- R167
    if G.cargo then G.safe("cargo",G.cargo.tick,math.min(delta,.1)) end if G.stoops then G.safe("stoops",G.stoops.tick,math.min(delta,.1)) end if G.burglar then G.safe("burglar",G.burglar.tick,math.min(delta,.1)) end
    if G.ride and not G.rideDone then G.safe("ride",G.ride.tick,math.min(delta,.1)) end G.rideDone=false
    G.safe("street",streetTick,math.min(delta,.06))
    if G.walkin then G.safe("walkin",G.walkin.tick,math.min(delta,.1)) end if G.garage then G.safe("garage",G.garage.tick,math.min(delta,.1)) end
    hullTick(street.on and not garage and not G.limbo)
    if street.on then
        G.autoQualityStep(G.autoBudget,G.quality,false,delta)
        -- R93: who walks through the streets on a weak phone gets a lighter picture too (only downwards; up goes by driving)
        do
            local free=G.automatic and not G.limbo and not street.menu and not G.purchase and not G.opening and not player:GetAttribute("InApartment") and not player:GetAttribute("InStore") and not (G.photo and G.photo.active) and not (G.life and G.life.isOpen())
            local q=G.autoQualityStep(G.autoFoot,G.quality,free==true,delta)
            if q~=G.quality then G.quality=q flow.quality=q prefs() G.autoBudget.cap,G.autoBudget.fast=G.autoFoot.cap,G.autoFoot.fast end
            G.autoKeep(free==true,delta)
        end
        local _,hrp=character()
        now=now+math.min(.102,delta)
        v.speed=0
        -- Traffic follows the walker; the parked car keeps reporting its own position.
        local walker=v
        if hrp then walker=setmetatable({x=hrp.Position.X,z=hrp.Position.Z,speed=0},{__index=v}) end
        flow.footMode=true flow.realCar=v
        G.safe("traffic",flow.update,flow,walker,math.min(delta,.06),false,D,index,palette[paint])
        flow.footMode=false flow.realCar=nil
        if G.pump then G.pump() end
        if G.posts then G.safe("posts",G.posts,math.min(delta,.06)) end
        if G.shine and rig and rig.skin then G.shine.tick(math.min(delta,.06),rig.bodyCF,rig.skin.meta and rig.skin.meta.dims,flow.cars,true) end
        if G.innardsTick then G.safe("innards",G.innardsTick) end
        if hrp and os.clock()>=(G.shopTick or 0) then
            G.shopTick=os.clock()+.18
            show(hrp.Position.X,hrp.Position.Z,false)
        end
        -- R53: the engine of the parked car is heard only next to it, and not at all from the flat or the car park
        mix.away=(G.limbo or not hrp) and 0 or math.clamp(1-(hrp.Position-V(v.x,v.y,v.z)).Magnitude/70,0,1)
        local s_,v_ if street.ride then s_,v_=G.ride.engine(math.min(delta,.1),v) end
        pcall(mix.tick,mix,s_ or spec,v_ or v,delta,cameraMode==3 and not s_,s_==nil)
        mix.away=nil
        motion.tick(math.min(delta,.06),false,v,rig,nil)
        G.safe("sky",light.rainTick,camera,G.limbo and player:GetAttribute("InParking") or player:GetAttribute("InApartment") and player:GetAttribute("InApartment")~="beach",hrp and not G.limbo and not player:GetAttribute("InApartment") and not player:GetAttribute("InStore") and hrp.Position.Y<40 and hrp.Position.Y-3 or nil)
        return
    end
    if visiting then
        G.autoQualityStep(G.autoBudget,G.quality,false,delta)
        v.speed=0
        if G.shine then G.shine.tick(math.min(delta,.06),nil,nil,flow.cars,false) end
        if not wasVisiting then table.clear(down) drag=nil if damageUi then damageUi(nil) end end
        flow.protect=flow.time+.2
        flow:update(v,math.min(delta,.06),false,D,index,palette[paint])
        if os.clock()>=(G.shopTick or 0) then
            G.shopTick=os.clock()+.18
            show(v.x,v.z,false)
        end
        pcall(mix.tick,mix,spec,v,delta,cameraMode==3,true)
        return
    elseif wasVisiting then
        table.clear(down) flow.protect=flow.time+1.6 setMode()
    end
    ui:sample(delta,rig.skin)
    do
        local q=G.autoQualityStep(G.autoBudget,G.quality,G.autoQualityDriving(),delta)
        if q~=G.quality then G.quality=q flow.quality=q prefs() G.autoFoot.cap,G.autoFoot.fast=G.autoBudget.cap,G.autoBudget.fast end
        G.autoKeep(G.automatic and G.autoBudget.active,delta)
    end
    -- R55: only bodies with two levels of detail: a v3 body has one (lod 0), so on MEDIUM and LOW it was built anew every frame while it stood
    if G.automatic and rig.skin.lod and not rig.skin.v3 and rig.skin.lod~=(G.quality<=2 and 1 or 0) and v.serial==0 and math.abs(v.speed)<1 and not garage then spawn() end
    -- R58: a phone does not deliver even frames: 16, 34, 16, 90 ms. Moving the car by the length of the LAST frame made it leap
    -- exactly when a slow frame came. Now the car moves by the usual length of a frame; what is missing is made good over
    -- the next frames, and a real hitch (over 80 ms behind) is dropped: the car waits for a moment instead of jumping ahead.
    local dt=min(.102,delta)
    if not G.pace or G.pace<=0 then G.pace=dt end
    G.pace+=(math.clamp(dt,G.pace*.55,G.pace*1.8)-G.pace)*.09
    G.owed=math.clamp((G.owed or 0)+dt-G.pace,-.03,.08)
    do
        local more=math.clamp(G.owed*.12,-G.pace*.12,G.pace*.12)
        G.owed-=more
        dt=min(.102,G.pace+more)
    end
    now=now+dt
    if camera~=workspace.CurrentCamera or camera.CameraType~=Enum.CameraType.Scriptable then takeCamera() end
    ui:layout(camera.ViewportSize.X,camera.ViewportSize.Y)
    local gas,turn,lock=inputs()
    if rig.cabin and rig.cabin.inside then G.wetcab=1 G.roofed=adaptation>.36 G.safe("wet",rig.cabin.wet,rig.cabin,v) else G.wetcab=0 end
    if G.hold then gas,turn,lock=0,0,true end if G.swat and G.swat.stalled() then gas=min(gas,0) end -- R104: a pulse of the squad has stopped the engine
    v.run=spec.run v.mass=spec.mass or 1550 v.ramp=spec.ramp==true v.crush=spec.crush==true v.axle=spec.axle if not v.crush then v.over=nil end
    v.dims=rig.skin and rig.skin.meta and rig.skin.meta.dims or nil
    if cameraMode==4 and not v.crashComplete and math.abs(gas)>.06 then cameraMode=ownView() setMode() end
    if cameraMode==4 then gas,turn,lock=0,0,true end
    if not garage then
        -- R52: the frame is cut into whole steps of about 1/120 s. A fixed step left a remainder, so at 250 km/h the car moved
        -- 2, 4 or 6 studs from frame to frame instead of an even 4: that was the stutter at speed.
        local span=dt
        local steps=math.max(1,math.floor(span*120+.5))
        for _=1,steps do
            if not D.step(R,spec,v,gas,turn,lock,span/steps) then recover() break end
            if trial.bench then R.testWall(v,D) end
        end
        progressTrial(dt,gas)
        score=score+v.slide*abs(v.speed)*dt*.59
        -- look ahead of a fast car, so the next blocks are built before they are reached
        if now>=nextDetail then local lead=math.clamp(v.speed,0,460)*.85 show(v.x,v.z,false,v.x+sin(v.travel)*lead,v.z-cos(v.travel)*lead) nextDetail=now+.117 end
    end
    if G.pump then G.pump() end
    if G.posts then G.safe("posts",G.posts,dt) end
    if garage and not G.studio and now>=nextDetail then show(v.x,v.z) nextDetail=now+.16 end
    local near,contact=0,false
    if not (garage and G.studio) then near,contact=G.safe("traffic",flow.update,flow,v,dt,garage,D,index,palette[paint]) near=near or 0 end
    if not garage then
        if v.serial>0 and rig.serial~=v.serial then
            mix:hit(v.hit.force,v.hit) if G.atm then G.safe("atm",G.atm.ram,v,v.hit.force) end
            rig:pose(C(v.x,v.y+.027,v.z)*A(0,-v.yaw,0),v.pitch,v.roll,v.steer,v.spin,v.bob)
            G.safe("strike",effects.strike,effects,rig,v,D) rig.serial=v.serial
            if v.crashComplete then
                cameraMode=4 orbit=v.hit.view or -.81 elevation=6.9 zoom=25 setMode()
                ui:message("УДАР   "..math.floor(v.hit.nominal or v.hit.power).." КМ/Ч   •   ОСМОТР",2.4,now)
            elseif v.failed then ui:message("ОТКАЗ   /   НУЖЕН РЕМОНТ",3,now)
            elseif v.hit.force>.36 then ui:message("УДАР   •   ОСМОТР   V",1.56,now) end
        elseif near>0 and not contact then
            if G.career and not trial.active then G.career.near() else
            score=score+85
            ui:message("ВПРИТИРКУ    +85",.72,now) end
            motion.near()
        end
        if G.career then score=score+G.career.chain(v,dt,contact,trial.active or trial.bench) end -- R55: the chain of good driving
        ui:update(v,spec,trial,score,now,dt)
        ui:hopButton(spec.cannon or spec.police and spec.squad~="army" or not spec.street and G.works~=nil and G.works.can(spec),G.works and G.works.hop.mode or 0,spec.cannon and (G.cannon and G.cannon.ready() and "ОГОНЬ ИЗ ПУШКИ" or "ЗАРЯЖАЕТСЯ…") or spec.police and (G.sirenOn and "СИРЕНА: ВКЛЮЧЕНА" or "СИРЕНА") or nil)
        if damageUi then damageUi(v,rig.skin,now) end
        if G.swat then local on=G.swat.on() if on then local a,b=G.swat.left("spikes"),G.swat.left("pulse") ui:dutyRow(true,{a>0 and "ШИПЫ  "..math.ceil(a) or "ШИПЫ",b>0 and "ИМПУЛЬС  "..math.ceil(b) or "ИМПУЛЬС","КОМАНДЫ"}) else ui:dutyRow(false) end ui:plate(not G.swat.busy() and not (G.start and G.start.on()) and not workspace:GetAttribute("NYDGold")) end
    end
    effects:tick(dt)
    local interior=v.edge and v.edge.tunnel
    adaptation=adaptation+((interior and 1 or 0)-adaptation)*(1-math.exp(-dt*5.2))
    light.adapt(adaptation)
    rig.ride=v.suspension
    rig.fast=abs(v.speed)>14 and not garage and not v.tumble and not (rig.skin and rig.skin.swinging)
    local cf=C(v.x,v.y+.027,v.z)*A(0,-v.yaw,0)*A(math.atan(v.grade),0,0)
    local roadFrame=cf
    if v.tumble then -- R80: a real body that has lost its footing (module Roll)
        local t=v.tumble
        cf=t.frame*C(0,.027,0)
        for _,k in ipairs(t.knocks) do
            effects:ground(k.at,k.power,k.slip or 0)
            if k.power>5 and now>(G.knockAt or 0) then G.knockAt=now+.12 mix.crash(k.power>13 and "r" or "l",math.clamp(k.power/24,.25,1.1),.88+math.random()*.2) end
            if (k.slip or 0)>24 then v.scrape=.75 end
        end
        table.clear(t.knocks)
        if t.down and not t.told then t.told=true ui:message("ПЕРЕВЕРНУЛИСЬ   •   ГАЗ ИЛИ РУЛЬ: ВСТАТЬ НА КОЛЁСА",2.8,now) end
    end
    if v.over and not v.tumble and v.over[1]+v.over[2]>.01 then cf=cf*C(0,(v.over[1]+v.over[2])*.5,0)*A(math.atan((v.over[1]-v.over[2])/(2*(v.axle or 5.5))),0,0) end -- R150: the big truck stands on what it has run over
    if v.hop and not v.tumble then cf=D.hopped(v,cf) end -- R81: after a blow on the nose the tail jumps up and falls back
    if garage and G.studio then cf=studioFrame end
    if G.works then
        local was=rig.air
        rig.air=G.works.frame(spec,v.speed,dt,garage)
        if garage and (rig.air or was) then rig.stand=nil end
    end
    if G.blown then
        local b,BM=G.blown,module("Boom") local t,power=os.clock()-b.t,1.1*BM.LIFT
        if b.car~=car or t>5 then G.blown=nil
        else -- R134: up, and gone in the air; after two seconds the server takes the driver out of it
            v.speed=0
            local up=cf*BM.toss(min(t,BM.flight(b.seed,power)),b.seed,power)
            if t<BM.flight(b.seed,power) then cf=up
            else if not b.gone then b.gone=true G.safe("gone",G.boom.gone,nil,up) end cf=CFrame.new(cf.X,-380,cf.Z) end
        end
    end
    local body=rig.bodyCF
    if not garage or not body or rig.stand~=v then
        body=rig:pose(cf,v.pitch,v.roll,v.steer,v.spin,v.bob)
        if v.tumble or v.hop or v.over and v.over[1]+v.over[2]>.01 then rig.shadow:PivotTo(roadFrame) end
        rig.stand,rig.bodyCF=v,body
    end
    local inStudio=garage and G.studio
    G.studioCourtesy(rig,inStudio and spec.sourceCabin and G.inspectPanels and G.inspectPanels.cabin==true)
    if rig.skin and rig.skin.lights then
        -- Actual source optics and lamps; no billboard halos/volumetric cones in the clean indoor bay.
        local lit=headlamps()
        local bl,br=(v.damage and v.damage[1] or 0)>.62,(v.damage and v.damage[2] or 0)>.62
        local stop=v.brake and (abs(v.speed)>.6 or gas<-.05) or false -- R55: a parked car does not hold its brake lamps on
        local state=(lit and 1 or 0)+(stop and 2 or 0)+(bl and 4 or 0)+(br and 8 or 0)+(inStudio and 16 or 0)+(G.quality>=4 and 32 or 0)
        G.roadLight.tick(dt,roadFrame,lit and not garage and not v.tumble and not v.airborne and not G.blown,not bl,not br,G.lightsOn==true)
        if rig.lampState~=state then
            rig.lampState=state rig.skin:lights(lit,stop)
            if not inStudio and rig.glow==nil and G.quality>=2 then rig.glow=G.lampGlow(rig.body.PrimaryPart,rig.skin.meta) or false end
            if rig.glow then G.setGlow(rig.glow,not inStudio and lit,not inStudio and stop,bl,br) end
            for i,l in ipairs(rig.lamps or {}) do
                local broken=(i==1 and bl) or (i==2 and br)
                l.Enabled=lit and not broken
                l.Shadows=G.quality>=4
            end
            ui:lamps(lit)
        end
    end
    if rig.braking~=v.brake then
        rig.braking=v.brake
        if rig.skin and rig.skin.lights then
            -- (handled above every frame)
        else
            for _,p in ipairs(rig.brakes) do if p.Parent then p.Color=G.color(v.brake and 0xFF2936 or 0xEB0B1E) end end
        end
        rig.flash.Brightness=v.brake and abs(v.speed)>.6 and (G.lightsOn and 1.12 or .22) or 0
    end
    if cameraMode==3 and rig.dash then rig.dash.Text=string.format("%03d    %s",math.floor(abs(v.speed)),v.speed<0 and "R" or tostring(v.gear)) end
    if rig.sourcePanel then rig.sourcePanel:tick(dt,v,headlamps(),lock) end
    if rig.cabin then rig.cabin.cars=flow.cars rig.cabin:tick(dt,v,(garage and (G.workshopCabin==true or G.inspectPanels and G.inspectPanels.cabin==true)) or (cameraMode==3 and not garage),headlamps(),lock) end
    for i,emitter in ipairs(rig.smoke) do
        emitter.Rate=(G.effects and not rig.gone[i*2] and G.quality>1) and v.slide*23 or 0
        rig.traces[i].Enabled=not rig.gone[i*2] and (v.slide>.41 or v.abs)
    end
    if G.debugModel and (G.frameId~=v.frame or G.serial~=v.serial or not G.wireView) then
        G.debugModel:Destroy() G.debugModel=nil
    end
    if G.wireView then
        if not G.debugModel then
            local m=G.root(workspace,"Structure")
            G.debugModel=m G.frameId=v.frame G.serial=v.serial
            local cage=v.frame or D.cage(spec)
            for _,beam in ipairs(cage.links) do
                G.line(m,beam.a.p,beam.b.p,.067,beam.broken and 0xFA3932 or 0x48CFE3,Enum.Material.Neon)
            end
            for _,node in ipairs(cage.nodes) do G.part(m,C(node.p),V(.23,.23,.23),node.damage>.3 and 0xFA3528 or 0xFFC458,Enum.Material.Neon,Enum.PartType.Ball) end
        end
        G.debugModel:PivotTo(cf*C(0,6,0))
    end
    view(dt,(v.tumble and cameraMode~=4 or G.blown) and roadFrame or cf,G.blown and G.blown.gone and roadFrame or body)
    if G.shine and rig.skin then G.shine.tick(dt,body or cf,rig.skin.meta and rig.skin.meta.dims,flow.cars,not (garage and G.studio) and cameraMode~=3) end
    if G.panelsDrive then G.safe("panels",G.panelsDrive,rig.skin,rig,v,dt) G.safe("innards",G.innardsTick) end -- R103
    motion.tick(dt,not garage and cameraMode<=2,v,rig,body or cf,not garage and (cameraMode==3 or cameraMode==5))
    G.muted=mix.muted
    G.safe("sky",light.rainTick,camera,garage and G.studio or adaptation>.36,not garage and v.y or nil)
    v.scrape=math.max((v.scrape or 0)-dt*1.6,(contact or v.obstacle and math.abs(v.speed)>14) and math.clamp(math.abs(v.speed)/110,0,.8) or 0)
    if rig and rig.skin and rig.skin.bay then
        G.bayUpdate(rig.skin.bay,v)
        if not rig.leaked and not garage and math.abs(v.speed)<2 and (v.front or 0)>.45 then
            rig.leaked=true
            G.leak(rig.body.PrimaryPart.CFrame,rig.skin.front,(v.front or 0)>.7 and "oil" or "coolant")
        end
    end
    mix.wet=G.wet
    local mixed,why=pcall(mix.tick,mix,spec,v,dt,cameraMode==3,garage)
    if mixed and not garage then mixed,why=pcall(mix.traffic,mix,flow.cars,v,dt) end -- R122
    if not mixed and not G.mixWarned then G.mixWarned=true warn("[NYD] audio tick failed:",why) end
    if rig and rig.flames then
        if mix.pops~=rig.seenPops then
            rig.seenPops=mix.pops
            if G.effects~=false then
                for _,f in ipairs(rig.flames) do f.fire:Emit(4) f.glow.Brightness=1.1 end -- R96: a pop, not a searchlight on the road
                rig.flameUntil=now+.05
            end
        elseif rig.flameUntil and now>rig.flameUntil then
            for _,f in ipairs(rig.flames) do f.glow.Brightness=0 end
            rig.flameUntil=nil
        end
    end
    if garage then ui:audioStatus(mix) end
    if not hadAudio and mix:ready() then
        hadAudio=true
        print("[NYD] Engine audio loaded")
    end
end
pcall(function()
    local function sync()
        if not garage or G.changed then return end
        local q=G.quality
        readSettings()
        flow.quality=G.quality
        if ready and q~=G.quality then spawn() end
        if ready then refresh() prefs() end
    end
    player:GetAttributeChangedSignal("NYD_Video"):Connect(sync)
    sync()
end)
pcall(function() G.shine=module("Shine").new(G,R) end)
-- R55: photo mode (module Photo) and the small moments of the city (module Moments)
function G.freeze(on) -- the player looks on: no steering, no walking (photo mode, the flight to a new home)
    stick,rt,lt,drag=0,0,0,nil table.clear(down)
    motion.orbitCancel()
    if street.on then
        if on then street.clearInput() end
        street.menu=on
        if controlsRef then if on then controlsRef:Disable() else controlsRef:Enable() end end
        local _,_,h=character()
        if not on and not street.scripted then camera.CameraType=Enum.CameraType.Custom if h then camera.CameraSubject=h end end
    elseif on then if rig then rig:camera(false) end -- the whole car, also from the cockpit view
    else flow.protect=flow.time+1.6 setMode() end
end
task.spawn(function()
    local remote=root:WaitForChild("AuctionNet",40)
    if remote then
        local ok,k=pcall(function() return module("Auction").client({G=G,street=street,player=player,input=input,net=remote,freeze=G.freeze}) end)
        if ok then G.auction=k else warn("[NYD] auction UI: "..tostring(k)) end
    end
end)
G.photo=module("Photo").new({G=G,R=R,ui=ui,player=player,input=input,street=street,light=light,vehicles=vehicles,character=character,cash=cashLabel,exit=exitButton,prefs=prefs,
    now=function() return now end,state=function() return v,garage,visiting,trial end,frame=function() return rig and rig.bodyCF end,
    inset=function(o) local g=o:FindFirstAncestorOfClass("ScreenGui") if not g or g.IgnoreGuiInset then return 0 end local y=0 pcall(function() y=game:GetService("GuiService"):GetGuiInset().Y end) return type(y)=="number" and y or 0 end,
    marks=function() local f=workspace:FindFirstChild("NYDWay",true) local out={} for _,p in ipairs(f and f:GetChildren() or {}) do if p:IsA("BasePart") then out[#out+1]=p end end return out end,
    freeze=G.freeze})
function G.photoFrame(dt) -- the city goes on around the player who takes pictures
    now=now+dt
    local here=v
    if street.on then local _,hrp=character() if hrp then here=setmetatable({x=hrp.Position.X,z=hrp.Position.Z,speed=0},{__index=v}) end end
    if G.story and G.story.at then here=setmetatable({x=G.story.at.X,z=G.story.at.Z,speed=0},{__index=v})
    elseif G.rise and G.rise.at then here=setmetatable({x=G.rise.at.X,z=G.rise.at.Z,speed=0},{__index=v}) end
    crowds(here,dt,true)
    if here.x>R.origin+1700 and here.x<R.origin+11000 or G.airport.active then G.safe("airport",G.airport.tick,here,dt) end
    flow.footMode=true flow.realCar=G.story and G.story.car or v
    flow:update(here,dt,false,D,index,palette[paint])
    flow.footMode=false flow.realCar=nil
    if G.pump then G.pump() end
    if G.posts then G.safe("posts",G.posts,dt) end
    if os.clock()>=(G.shopTick or 0) then G.shopTick=os.clock()+.18 show(here.x,here.z,false) end
    G.photo.tick(dt)
    if G.shine and rig and rig.skin then G.shine.tick(dt,rig.bodyCF,rig.skin.meta and rig.skin.meta.dims,flow.cars,not G.limbo) end
    motion.tick(dt,false,v,rig,nil)
    G.safe("sky",light.rainTick,camera,street.on and (player:GetAttribute("InParking") or player:GetAttribute("InApartment") and player:GetAttribute("InApartment")~="beach"))
    mix.away=G.limbo and 0 or nil
    pcall(mix.tick,mix,spec,v,dt,false,true)
    mix.away=nil
end
do local ok,res=pcall(function() return module("Copter").client({flow=flow,G=G,R=R,player=player,input=input,street=street,mix=mix,ui=ui,root=root,freeze=G.freeze,now=function() return now end}) end) if ok then G.copter=res else warn("[NYD] helicopters: "..tostring(res)) end end
do local ok,res=pcall(function() return module("Convoy").client({Motors=Motors,G=G,R=R,D=D,flow=flow,street=street,player=player,store=root,parent=scene,ui=ui,now=function() return now end}) end) if ok then G.convoy=res else warn("[NYD] cash truck: "..tostring(res)) end end
do local ok,res=pcall(function() return module("Rise").client({G=G,R=R,player=player,street=street,mix=mix,Motors=Motors,freeze=G.freeze}) end) if ok then G.rise=res else warn("[NYD] rise: "..tostring(res)) end end
do local ok,res=pcall(function() local kanzo for _,m in ipairs(Motors) do if m.id=="kanzo" then kanzo={asset=m.asset,paint=palette[m.color]} end end
    do local ok,res=pcall(function() return module("Voice").client({muted=function() return mix.muted end}) end) if ok then G.voice=res else warn("[NYD] voices: "..tostring(res)) end end -- R140
    return module("Story").client({fit=module("Voice").fit,G=G,R=R,player=player,street=street,flow=flow,light=light,mix=mix,kanzo=kanzo,freeze=G.freeze,done=function() local n=root:FindFirstChild("CareerNet") if n then n:FireServer("arrival") end end}) end)
    if ok then G.story=res else warn("[NYD] story: "..tostring(res)) end end
do local ok,res=pcall(function() local wall return module("Liberty").client({G=G,R=R,player=player,street=street,parent=scene,mix=mix,store=root,car=function() return v end,cars=function() return flow.cars end,say=function(text) ui:message(text,3.4,now) end,
    gateWall=function() wall=wall or workspace:FindFirstChild("LibertyGate") return wall end}) end) if ok then G.liberty=res else warn("[NYD] airport gates: "..tostring(res)) end end
do local ok,res=pcall(function() return module("Market").client({G=G,R=R,player=player,street=street,Motors=Motors,Estate=module("Estate"),Works=module("Works"),palette=palette,freeze=G.freeze,car=function() return v end,
    garage=function() return G.estate and G.estate.garage() or {} end,look=function(id) return G.estate and (G.estate.look(id)) or 1 end,mods=function(id) return G.works and G.works.mine(id) or nil end,chime=function() mix:chime() end}) end) if ok then G.market=res else warn("[NYD] market: "..tostring(res)) end end
task.spawn(function() for _=1,400 do if G.treeKit(G.winter) then return end task.wait(.6) end end) -- R93
if G.winter then local ok,res=pcall(function() return module("Winter").client({G=G,R=R,player=player,street=street,store=root,button=function() return exitButton end,say=function(t) ui:message(t,4,now) end,chime=function() mix:chime() end}) end) if ok then G.snow=res else warn("[NYD] winter: "..tostring(res)) end end
do local ok,res=pcall(function() return module("Aurora").client({G=G,player=player,mix=mix}) end) if ok then G.aurora=res else warn("[NYD] aurora: "..tostring(res)) end end
do local ok,res=pcall(function() return module("LunaPark").client({G=G,R=R,player=player,street=street,Peds=module("Peds"),net=root:WaitForChild("LunaNet",40),freeze=G.freeze,car=function() return not garage and not visiting and not G.limbo and v or nil end,
    breathe=function() task.wait() end,say=function(t,s) ui:message(t,s or 4,now) end,chime=function() mix:chime() end}) end) if ok then G.luna=res else warn("[NYD] luna: "..tostring(res)) end
    ok,res=pcall(function() return module("Parkside").client({G=G,R=R,Park=module("LunaPark"),Rooms=module("Rooms"),breathe=function() task.wait() end,car=module("RedwaterData").el_car}) end) if ok then G.parkside=res else warn("[NYD] park side: "..tostring(res)) end -- R153
    ok,res=pcall(function() return module("LandView").client({G=G,R=R,Park=module("LunaPark"),breathe=function() task.wait() end,free=function(x,z) return module("Riverdale").free(x,z) and module("Port").free(x,z) and module("Queens").free(x,z) and module("Edge").free(x,z) and module("Hamptons").free(x,z) end}) end) if ok then G.landView=res else warn("[NYD] land: "..tostring(res)) end -- R154
    ok,res=pcall(function() return module("RedwaterView").client({G=G,R=R,player=player,street=street,Park=module("LunaPark"),Rooms=module("Rooms"),Peds=module("Peds"),store=root,breathe=function() task.wait() end,chime=function() mix:chime() end,oneShot=function(...) if street.oneShot then street.oneShot(...) end end, -- R149
        say=function(a,b,s,k) if street.on then arms.say(a,b,s,k) else ui:message(b and a.."  •  "..b or a,s or 3,now) end end,foot=function() if not street.on then return nil end local ch=player.Character return ch and ch:FindFirstChild("HumanoidRootPart") end}) end) if ok then G.red=res else warn("[NYD] redwater: "..tostring(res)) end end
do local ok,res=pcall(function() return module("Trade").client({G=G,R=R,player=player,street=street,Atlas=module("Atlas"),store=root,freeze=G.freeze,car=function() return Vector3.new(v.x,v.y or 0,v.z) end,say=function(t,s) ui:message(t,s or 4,os.clock()) end,chime=function() mix:chime() end}) end) if ok then G.trade=res else warn("[NYD] trade: "..tostring(res)) end end
do local ok,res=pcall(function() return module("Perks").client({G=G,player=player,street=street,Motors=Motors,palette=palette,freeze=G.freeze,message=function(t) ui:message(t,4,os.clock()) end,chime=function() mix:chime() end}) end) if ok then G.perks=res else warn("[NYD] perks: "..tostring(res)) end end
do local ok,res=pcall(function() return module("Gang").client({G=G,R=R,player=player,street=street,chime=function() mix:chime() end,
    say=function(a,b,s,k) if street.on then arms.say(a,b,s,k) else ui:message(b and a.."  •  "..b or a,s or 3,os.clock()) end end}) end) if ok then G.gangs=res else warn("[NYD] gangs: "..tostring(res)) end end
-- R104: the squad that hunts players, and the prison
function G.ask2(o,done) -- o: name,title,sub,yes,no,sec
    if o.name=="NYDMeetAsk" and player:GetAttribute("Caper") then if done then done(false) end return end -- R163: no invitations in the middle of a robbery
    local gui=player:WaitForChild("PlayerGui") local old=gui:FindFirstChild(o.name) if old then old:Destroy() end
    local s=Instance.new("ScreenGui") s.Name=o.name s.ResetOnSpawn=false s.DisplayOrder=57 s.IgnoreGuiInset=true s.Parent=gui
    local vp=camera.ViewportSize local k=math.clamp(math.min(vp.X/900,vp.Y/520),.62,1.2) if vp.X<vp.Y then k=math.clamp(vp.X/460,.62,1.2) end
    local function round(q,r) local u=Instance.new("UICorner") u.CornerRadius=UDim.new(0,r*k) u.Parent=q end
    local f=Instance.new("Frame") f.AnchorPoint=Vector2.new(.5,0) f.Position=UDim2.new(.5,0,0,(vp.X<vp.Y and 210 or 108)*k) f.Size=UDim2.fromOffset(440*k,126*k) f.BackgroundColor3=Color3.fromRGB(12,17,24) f.BackgroundTransparency=.06 f.BorderSizePixel=0 f.Parent=s round(f,16)
    local function text(y,h,msg,size,color,font) local t=Instance.new("TextLabel") t.BackgroundTransparency=1 t.Position=UDim2.fromOffset(16*k,y*k) t.Size=UDim2.fromOffset(408*k,h*k) t.Font=font t.TextSize=size*k t.TextColor3=color t.Text=msg t.TextTruncate=Enum.TextTruncate.AtEnd t.Parent=f end
    text(10,24,o.title,18,Color3.fromRGB(244,248,252),Enum.Font.GothamBlack) text(35,18,o.sub or "",13,Color3.fromRGB(157,176,194),Enum.Font.GothamMedium)
    for i,q in ipairs({{12,252,o.yes,0xFFB03A,0x14181F,true},{272,156,o.no,0x2B3645,0xF4F8FC,false}}) do local b=Instance.new("TextButton") b.Position=UDim2.fromOffset(q[1]*k,66*k) b.Size=UDim2.fromOffset(q[2]*k,48*k) b.BackgroundColor3=G.color(q[4]) b.BorderSizePixel=0 b.Font=Enum.Font.GothamBlack b.TextSize=16*k b.TextColor3=G.color(q[5]) b.Text=q[3] b.Name=q[6] and "Yes" or "No" b.Selectable=false b.Parent=f round(b,12) b.Activated:Connect(function() if s.Parent then s:Destroy() done(q[6]) end end) end
    task.delay(o.sec or 24,function() if s.Parent then s:Destroy() end end)
end
do local say=function(a,b,s,k) if street.on then arms.say(a,b,s,k) else ui:message(b and a.."  •  "..b or a,s or 3,now) end end
    local go=function(q) if G.life then pcall(G.life.go,q,true) end end local row=function(t) if G.gangs then G.gangs.row(t) end end
    local ok,res=pcall(function() return module("Swat").client({G=G,R=R,player=player,street=street,flow=flow,Motors=Motors,Chase=module("Chase"),store=root,say=say,chime=function() mix:chime() end,sound=sound,row=row,go=go,ask=G.ask2,character=character,scene=scene,
        car=function() if garage or visiting or G.limbo then return nil end return v,rig,spec end}) end) if ok then G.swat=res else warn("[NYD] swat: "..tostring(res)) end
    ok,res=pcall(function() return module("Jail").client({G=G,R=R,player=player,street=street,store=root,say=say,chime=function() mix:chime() end,sound=sound,row=row,go=go,ask=G.ask2}) end) if ok then G.jail=res else warn("[NYD] jail: "..tostring(res)) end end
-- R146: gunfights worth having (module Fight), and players one sees at the wheel (module Aboard)
do local say=function(a,b,s,k) if street.on then arms.say(a,b,s,k) else ui:message(b and a.."  •  "..b or a,s or 3,now) end end
    local ok,res=pcall(function() return module("Fight").client({G=G,R=R,player=player,street=street,store=root,parent=scene,say=say,row=function(t) if G.gangs then G.gangs.row(t) end end,chime=function() mix:chime() end,alarm=function() if G.shake~=false then mix:chime() end end,
        character=character,one=arms.oneShot,cam=function() return camera end}) end) if ok then G.fight=res else warn("[NYD] fight: "..tostring(res)) end
    ok,res=pcall(function() return module("Aboard").client({G=G,player=player,players=function() return game:GetService("Players"):GetPlayers() end,street=street,flow=flow,parent=scene,Motors=Motors,car=function() return v,rig end,index=function() return index end,
        hidden=function() return garage or visiting or false end,cabin=function() return cameraMode==3 end}) end) if ok then G.aboard=res else warn("[NYD] aboard: "..tostring(res)) end
    ok,res=pcall(function() return module("Tags").client({G=G,R=R,player=player,street=street,Motors=Motors,store=root,parent=scene,garage=function() return G.estate and G.estate.garage() or {} end,car=function() return v,rig,spec end,freeze=function(on) G.freeze(on) end,say=say,chime=function() mix:chime() end,
        cam=function() return camera end,hidden=function() return garage or visiting or G.limbo or false end,stamp=function(at) arms.oneShot(109316755832781,at,1.1,.55,90) end}) end) if ok then G.plates=res else warn("[NYD] plates: "..tostring(res)) end
    ok,res=pcall(function() return module("Loan").client({G=G,player=player,Players=game:GetService("Players"),Motors=Motors,store=root,say=say}) end) if ok then G.loans=res else warn("[NYD] keys: "..tostring(res)) end
    ok,res=pcall(function() return module("Party").client({G=G,R=R,player=player,street=street,flow=flow,store=root,parent=scene,say=say,row=function(t) if G.gangs then G.gangs.row(t) end end,chime=function() mix:chime() end,character=character,car=function() return v,rig end,cam=function() return camera end,
        hidden=function() return garage or visiting or false end,input=input}) end) if ok then G.party=res else warn("[NYD] party: "..tostring(res)) end
    run:BindToRenderStep("NYDAboard",Enum.RenderPriority.Camera.Value+3,function(dt) if G.plates then G.safe("plates",G.plates.tick,math.min(dt,.1)) end if G.aboard then G.safe("aboard",G.aboard.tick,math.min(dt,.1)) end if G.fight then G.safe("fight",G.fight.tick,math.min(dt,.1)) end if G.party then G.safe("party",G.party.tick,math.min(dt,.1)) end end)
end
do local ok,res=pcall(function() return module("CoralView").client({G=G,R=R,player=player,street=street,Park=module("LunaPark"),Rooms=module("Rooms"),Peds=module("Peds"),store=root,copter=function() return G.copter end,breathe=function() task.wait() end,ask=G.ask2,say=function(a,b,s,k) if street.on then arms.say(a,b,s,k) else ui:message(b and a.."  •  "..b or a,s or 3,now) end end,
    row=function(t) if G.gangs then G.gangs.row(t) end end,chime=function() mix:chime() end,go=function(q) if G.life then pcall(G.life.go,q,q~=nil) end end,car=function() return not garage and not visiting and not G.limbo and v or nil end}) end) if ok then G.coral=res else warn("[NYD] coral: "..tostring(res)) end end -- R106
if G.winter then task.spawn(function() local ok,res=pcall(function() return module("Newyear").client({G=G,R=R,player=player,street=street,Park=module("LunaPark"),store=root,ask=G.ask2,say=function(a,b,s,k) if street.on then arms.say(a,b,s,k) else ui:message(b and a.."  •  "..b or a,s or 3,now) end end,chime=function() mix:chime() end,go=function(q) if G.life then pcall(G.life.go,q,q~=nil) end end}) end) if ok then G.newyear=res else warn("[NYD] newyear: "..tostring(res)) end end) end -- R113
do local ok,res=pcall(function() return module("HillsView").client({G=G,R=R,player=player,street=street,Park=module("LunaPark"),Rooms=module("Rooms"),store=root,input=input,say=function(a,b,s,k) if street.on then arms.say(a,b,s,k) else ui:message(b and a.."  •  "..b or a,s or 3,now) end end,chime=function() mix:chime() end}) end) if ok then G.hills=res else warn("[NYD] hills: "..tostring(res)) end end -- R107
do local ok,res=pcall(function() return module("Walkin").client({G=G,R=R,player=player,street=street,Park=module("LunaPark"),Rooms=module("Rooms"),Motors=Motors,net=function() return G.estateNet end,owned=function(id) return string.find(player:GetAttribute("Owned") or "",'"'..id..'"',1,true)~=nil end,say=function(a,b,s,k) if street.on then arms.say(a,b,s,k) else ui:message(b and a.."  •  "..b or a,s or 3,now) end end,
    car=function() if player:GetAttribute("NoCar") or player:GetAttribute("OnFoot") or G.limbo then return nil end return v end,model=function() return index end}) end) module("Hills").at=function() if street.on or G.copter and G.copter.flying then return camera.CFrame.Position.Y end return v and v.y or 1e9 end module("Land").at=module("Hills").at if ok then G.walkin=res else warn("[NYD] walkin: "..tostring(res)) end end -- R109
do local ok,res=pcall(function() return module("Garage").client({G=G,R=R,player=player,street=street,Motors=Motors,palette=palette,Walk=module("Walkin"),freeze=G.freeze,chime=function() mix:chime() end,net=function() return G.estateNet end,garage=function() return G.estate and G.estate.garage() or {} end,
    look=function(id) return G.estate and (G.estate.look(id)) or 1 end,mods=function(id) return G.works and G.works.mine(id) or nil end,veil=function(on,t) if G.estate then G.estate.veil(on,t) end end,beach=function() return G.estate and G.estate.beachBays() end,
    bay=function(f,k) local E=module("Estate") return E.room(f)*E.bay(k) end}) end) if ok then G.garage=res else warn("[NYD] garage: "..tostring(res)) end end -- R116
do local ok,res=pcall(function() -- R175: water one can swim in
    return module("Pools").client({G=G,player=player,street=street,sound=function(id,volume,rate) if mix.muted then return end local s=Instance.new("Sound") s.SoundId=id s.Volume=volume s.PlaybackSpeed=rate s.Parent=game:GetService("SoundService") s:Play() game:GetService("Debris"):AddItem(s,4) end}) end) if ok then G.pools=res else warn("[NYD] pools: "..tostring(res)) end end
do local ok,res=pcall(function() -- R172: the town houses beside the park
    return module("Stoops").client({G=G,R=R,player=player,street=street,store=root,input=input,Rooms=module("Rooms"),Park=module("LunaPark"),Peds=module("Peds"),chime=function() mix:chime() end,go=function(q) if G.life then pcall(G.life.go,q,q~=nil) end end,
        say=function(a,b,s,k) if street.on then arms.say(a,b,s,k) else ui:message(b and a.."  •  "..b or a,s or 3,now) end end}) end) if not ok then warn("[NYD] stoops: "..tostring(res)) end end
do local ok,res=pcall(function() -- R171: the far island
    return module("Solara").client({G=G,R=R,player=player,street=street,store=root,Rooms=module("Rooms"),Park=module("LunaPark"),chime=function() mix:chime() end,fly=function(op) if G.copter and G.copter.net then G.copter.net:FireServer(op) end end,
        say=function(a,b,s,k) if street.on then arms.say(a,b,s,k) else ui:message(b and a.."  •  "..b or a,s or 3,now) end end}) end) if not ok then warn("[NYD] solara: "..tostring(res)) end end
do local ok,res=pcall(function() -- R170: trucks at their stops
    return module("Cargo").client({G=G,R=R,player=player,street=street,store=root,Rooms=module("Rooms"),Park=module("LunaPark"),Peds=module("Peds"),Atlas=module("Atlas"),chime=function() mix:chime() end,car=function() return V(v.x,v.y or 0,v.z) end,
        say=function(a,b,s,k) if street.on then arms.say(a,b,s,k) else ui:message(b and a.."  •  "..b or a,s or 3,now) end end}) end) if not ok then warn("[NYD] cargo: "..tostring(res)) end end
do local ok,res=pcall(function() -- R170: the look out of the boot
    return module("Boot").client({G=G,player=player,street=street,Rooms=module("Rooms"),Park=module("LunaPark"),freeze=G.freeze,camera=function() return camera end,
        car=function() if player:GetAttribute("NoCar") or not rig or not rig.body or not rig.body.PrimaryPart or garage then return nil end return rig.body.Parent and rig.body,rig.body.PrimaryPart.CFrame,rig.skin and rig.skin.meta and rig.skin.meta.dims or {width=6.6,height=4.6,rear=7.4,front=-7.4},car end}) end) if not ok then warn("[NYD] boot: "..tostring(res)) end end
do local ok,res=pcall(function() -- R169: the doors of the own car and of the cars of others
    local k=module("Doors").client({G=G,player=player,street=street,store=root,flow=flow,rig=function() return rig,v end,sound=function(on) if G.work and rig and rig.body then G.work(on and "open" or "shut",rig.body.PrimaryPart,.5) end end})
    if G.enterPrompt and G.enterPrompt.Parent then k.prompt(G.enterPrompt.Parent) end end) if not ok then warn("[NYD] doors: "..tostring(res)) end end
do local ok,res=pcall(function() -- R169: hands before the eyes, the petrol stations
    local hands=module("Hands").client({G=G,player=player,Guns=Guns,Boutique=module("Boutique")})
    return module("Fuel").client({G=G,R=R,player=player,street=street,store=root,Hands=hands,Rooms=module("Rooms"),camera=function() return camera end,freeze=G.freeze,chime=function() mix:chime() end,
        say=function(a,b,s,k) if street.on then arms.say(a,b,s,k) else ui:message(b and a.."  •  "..b or a,s or 3,now) end end,
        car=function() if player:GetAttribute("NoCar") or not rig or not rig.body or not rig.body.PrimaryPart or garage then return nil end return v,rig.body.PrimaryPart.CFrame,rig.skin and rig.skin.meta and rig.skin.meta.dims or {width=6.6,height=4.6,rear=7.4,front=-7.4},rig.body end}) end)
    if not ok then warn("[NYD] fuel: "..tostring(res)) end end
do local ok,res=pcall(function() return module("Burglar").client({Atlas=module("Atlas"),G=G,R=R,player=player,street=street,Park=module("LunaPark"),Rooms=module("Rooms"),Peds=module("Peds"),store=root,input=input,say=function(a,b,s,k) if street.on then arms.say(a,b,s,k) else ui:message(b and a.."  •  "..b or a,s or 3,now) end end,chime=function() mix:chime() end,go=function(q) if G.life then pcall(G.life.go,q,q~=nil) end end,
    carPos=function() if player:GetAttribute("NoCar") then return nil end return Vector3.new(v.x,v.y or 0,v.z),v.yaw end,fences=(function() local t={} for _,s in ipairs(module("Life").spots(R)) do if s.kind=="fence" then t[#t+1]=s.p end end return t end)()}) end) if ok then G.burglar=res else warn("[NYD] burglar: "..tostring(res)) end end -- R108
do local ok,res=pcall(function() local kit={G=G,R=R,Park=module("LunaPark"),Rooms=module("Rooms"),breathe=function() task.wait() end} G.riverdale=module("Riverdale").client(kit) kit.player,kit.street,kit.store,kit.Motors,kit.palette,kit.estate=player,street,root,Motors,palette,G.riverdale
    kit.say=function(a,b,s,k) if street.on then arms.say(a,b,s,k) else ui:message(b and a.."  •  "..b or a,s or 3,now) end end kit.chime=function() mix:chime() end kit.go=function(q) if G.life then pcall(G.life.go,q,q~=nil) end end kit.oneShot=function(...) if street.oneShot then street.oneShot(...) end end G.queens=module("Queens").client(kit) G.scrap=module("Scrap").client(kit) G.spray=module("Spray").client(kit) kit.sound=sound G.uptown=module("Uptown").client(kit) G.edge=module("Edge").client(kit) G.hamptons=module("Hamptons").client(kit) kit.free=function(x,z) if not module("Uptown").free(x,z) or not module("Edge").free(x,z) then return false end local d=module("Land").road(x,z) return not d or d>12 end G.green=module("Green").client(kit) G.museum=module("Museum").client(kit) kit.freeze=G.freeze G.fort=module("Fort").client(kit) return module("Port").client(kit) end) if ok then G.port=res else warn("[NYD] port: "..tostring(res)) end end -- R155
-- R138: THE TEN (the thread of the whole game) and the cash machines
do local ok,res=pcall(function() return module("Pay").client({player=player,store=root,chime=function() mix:chime() end,say=function(a,b,s) if street.on then arms.say(a,b,s) else ui:message(b and a.."  •  "..b or a,s or 4,os.clock()) end end}) end) if ok then G.pay=res else warn("[NYD] pay: "..tostring(res)) end end
do local ok,res=pcall(function() return module("Atm").client({G=G,R=R,store=root,player=player,sound=function(at,how) mix.crash(how=="ram" and "h" or "l",.8,1.05,at) mix.crash("d",.5,1.1,at) end}) end) if ok then G.atm=res else warn("[NYD] cash machines: "..tostring(res)) end end
do local ok,res=pcall(function() return module("Night").client({G=G,R=R,player=player,street=street,store=root,ui=ui,input=input,Force=module("Force"),Motors=Motors,light=light,say=function(a,b,s,k) if street.on then arms.say(a,b,s,k) else ui:message(b and a.."  •  "..b or a,s or 3,now) end end,chime=function() mix:chime() end,
    veil=function(on,t,s) if G.estate then G.estate.veil(on,t,s) end end,glass=function(at) mix.crash("g",1,1,at) mix.crash("d",.7,1.15,at) end}) end) if ok then G.firstNight=res else warn("[NYD] the first night: "..tostring(res)) end end -- R139
G.voiceLong=module("Voice").long
do local ok,res=pcall(function() return module("Caper").client({G=G,R=R,Rooms=module("Rooms"),player=player,street=street,store=root,input=input,Force=module("Force"),Crew=module("Crew"),Scenes=module("Scenes"),light=light,car=function() return v end,say=function(a,b,s,k) if street.on then arms.say(a,b,s,k) else ui:message(b and a.."  •  "..b or a,s or 3,now) end end,chime=function() mix:chime() end,go=function(q) if G.life then pcall(G.life.go,q,q~=nil) end end,
    veil=function(on,t,s) if G.estate then G.estate.veil(on,t,s) end end,noise=function(_,at) mix.crash("g",.8,1.1,at) end}) end) if ok then G.caper=res else warn("[NYD] the big jobs: "..tostring(res)) end end -- R163
do local ok,res=pcall(function() return module("Ten").client({ask=G.ask2,G=G,R=R,palette=palette,player=player,street=street,ui=ui,store=root,Motors=Motors,spots=module("Life").spots(R),say=function(a,b,s,k) if street.on then arms.say(a,b,s,k) else ui:message(b and a.."  •  "..b or a,s or 3,now) end end,chime=function() mix:chime() end,go=function(q) if G.life then pcall(G.life.go,q,q~=nil) end end,
    where=function() local _,r=character() return street.on and r and r.Position or v and Vector3.new(v.x,v.y or 0,v.z) or Vector3.new(R.origin,0,0) end,slow=function() return v~=nil and math.abs(v.speed)<6 end,draw=function() if G.career and G.career.tenDraw then G.career.tenDraw() end end}) end) if ok then G.ten=res else warn("[NYD] the ten: "..tostring(res)) end end
do local ok,res=pcall(function() return module("Start").client({veil=function(on,t,s) if G.estate then G.estate.veil(on,t,s) end end,G=G,R=R,player=player,street=street,ui=ui,store=root,input=input,say=function(a,b,s,k) if street.on then arms.say(a,b,s,k) else ui:message(b and a.."  •  "..b or a,s or 3,now) end end,chime=function() mix:chime() end,go=function(q) if G.life then pcall(G.life.go,q,q~=nil) end end,ask=G.ask2,
    car=function() return not garage and not visiting and not G.limbo and not street.on and v or nil end}) end) if ok then G.start=res else warn("[NYD] start: "..tostring(res)) end end -- R105
do local ok,res=pcall(function() return module("Gold").client({G=G,R=R,D=D,player=player,street=street,flow=flow,store=root,scene=scene,Chase=module("Chase"),say=function(a,b,s,k) if street.on then arms.say(a,b,s,k) else ui:message(b and a.."  •  "..b or a,s or 3,now) end end,row=function(t) if G.gangs then G.gangs.row(t) end end,chime=function() mix:chime() end,
    officer=function() return G.swat~=nil and G.swat.on() end,car=function() return not garage and not visiting and not G.limbo and not street.on and v or nil end}) end) if ok then G.gold=res else warn("[NYD] gold: "..tostring(res)) end end -- R105
do local ok,res=pcall(function() return module("Armour").client({G=G,street=street,camera=camera,player=player,foot=footRemote,car=function() return v,rig,spec end,garage=function() return garage end}) end) if ok then G.cannon=res else warn("[NYD] cannon: "..tostring(res)) end end
do local ok,res=pcall(function() return module("Yard").client({G=G,R=R,Estate=module("Estate")}) end) if ok and res.frame then G.yard=res elseif not ok then warn("[NYD] yard: "..tostring(res)) end end
do local ok,res=pcall(function() return module("Showroom").client({G=G,R=R,Yard=module("Yard"),Atlas=module("Atlas"),Estate=module("Estate"),Motors=Motors,player=player,street=street,run=run,mix=mix,freeze=G.freeze,car=function() return Vector3.new(v.x,v.y or 0,v.z) end,net=function() return G.estateNet end}) end)
    if ok then G.showroom=res if G.copter then res.add(G.copter.hall) if G.jets then res.add(G.jets.hall) end end else warn("[NYD] showrooms: "..tostring(res)) end end
do local ok,res=pcall(function() return module("Heist").client({G=G,R=R,Atlas=module("Atlas"),player=player,street=street,input=input,store=root,parent=scene,mix=mix}) end) if ok then G.heist=res else warn("[NYD] heist: "..tostring(res)) end end
G.moments=module("Moments").new({G=G,R=R,player=player,ui=ui,light=light,mix=mix,bank="rbxassetid://126947639420129",now=function() return now end,
    calm=function() return (player:GetAttribute("Wanted") or 0)==0 and not trial.active and not (G.life and G.life.race) end})
-- R55: quiet entrances (module Prompts): the prompt card, the thin ring at a door, the light over the goal, lamps at night.
do local ok,err=pcall(function() module("Prompts").client({G=G,R=R,player=player,input=input,street=street,car=function() return v end}) end) if not ok then warn("[NYD] prompts: "..tostring(err)) end end
-- R52: city life (module Life): the map, stolen cars, races, speed cameras, parachute, fishing.
function G.homeCar()
    index=G.homeIndex or 1
    if Motors[index].hidden or not Motors[index].owned or not G.sourceReady(Motors[index]) then index=1 end
    paint=Motors[index].color or 1
    if G.estate then paint,G.rims=G.estate.look(Motors[index].id) end
end
function G.leaveStolen()
    if G.life and G.life.hot then G.lifeNet:FireServer("ditch") end
    if Motors[index].hidden then G.homeCar() end
end
G.placeExit()
task.spawn(function()
    local remote=root:WaitForChild("LifeNet",40)
    if not remote then warn("[NYD] city life: no connection") return end
    G.lifeNet=remote
    module("Life").client({rivals=module("Rivals"),lane=module("Chase").lane,G=G,R=R,ui=ui,player=player,input=input,street=street,Motors=Motors,flow=flow,mix=mix,net=remote,character=character,
        state=function() return v,spec,index,garage,visiting,trial end,
        taxiDoor=function(side) if rig and rig.skin and rig.skin.swingDoor then rig.skin:swingDoor(side) end end,
        begin=function(start,gates)
            place(start)
            trial={active=true,race=true,next=1,elapsed=0,gates=gates,start=start,target=1e9,started=false}
            mark()
        end,
        repaint=function()
            if spec.fixedLivery then return end
            local at={x=v.x,y=v.y,z=v.z,yaw=v.yaw}
            paint=(tonumber(paint) or 1)%12+1 spawn() place(at) flow.protect=flow.time+1 G.saveLook()
        end,
        over=function() trial={active=false,gates={},next=1,elapsed=0} mark() end,
        home=function()
            local at={x=v.x,y=v.y,z=v.z,yaw=v.yaw}
            G.homeCar() spawn() place(at) flow.protect=flow.time+2
        end})
end)
-- R55: reputation, stories, tasks, album: the phone (module Phone).
task.spawn(function()
    local remote=root:WaitForChild("CareerNet",40)
    if not remote then warn("[NYD] career: no connection") return end
    local ok,err=pcall(function()
        module("Phone").client({G=G,Rise=module("Rise"),R=R,ui=ui,player=player,input=input,street=street,Motors=Motors,Peds=Peds,flow=flow,mix=mix,net=remote,character=character,palette=palette,
            now=function() return now end,state=function() return garage,visiting end})
    end)
    if not ok then warn("[NYD] phone: "..tostring(err)) end
end)
-- R53: the game starts at home, on foot. The first picture is built around the house; the car waits in the car park.
garage=false
ui:showMenu(false)
do local d=R.flats[1].door.Position place({x=d.X,y=0,z=d.Z-24,yaw=math.pi/2}) end
spawn()
ready=true
G.stow()
render(1/12)
-- R84: a passenger is put into his seat before the camera of Roblox looks for him, or the picture trembles at speed
run:BindToRenderStep("NYDRide",Enum.RenderPriority.Camera.Value-1,function(dt) if G.ride and street.ride then G.rideDone=true G.safe("ride",G.ride.tick,math.min(dt,.1)) end end)
run:BindToRenderStep("NewYorkDrive",Enum.RenderPriority.Camera.Value+2,function(dt) local t_=os.clock() render(dt) t_=os.clock()-t_ G.frameCost=(G.frameCost or 0)+t_ G.frameCount=(G.frameCount or 0)+1 if t_>(G.frameWorst or 0) then G.frameWorst=t_ end if G.boom then G.boom.tick(math.min(dt,.1)) end end)
function G.saveLook() if G.stolen then return end if G.estateNet and spec and not spec.hidden then G.estateNet:FireServer("look",spec.id,paint,G.rims or 1) end end
player:GetAttributeChangedSignal("NoCar"):Connect(function() if player:GetAttribute("NoCar") and not garage then G.stow() end end)
task.spawn(function()
    local remote=root:WaitForChild("EstateNet",40)
    local ok,err=pcall(function()
        if not remote then error("no connection") end
        module("Estate").client({G=G,R=R,ui=ui,player=player,input=input,street=street,Motors=Motors,flow=flow,net=remote,palette=palette,character=character,
            car=function() return v end,now=function() return now end,
            studio=function(i)
                if not G.sourceReady(Motors[i]) then
                    if G.estate then G.estate.veil(true,"ЗАГРУЖАЕМ МОДЕЛЬ") end
                    local t=os.clock()
                    repeat task.wait(.2) until G.sourceReady(Motors[i]) or os.clock()-t>20 or not player:GetAttribute("Studio")
                    if not G.sourceReady(Motors[i]) or not player:GetAttribute("Studio") then
                        G.estate.veil(false) if player:GetAttribute("Studio") then G.estateNet:FireServer("back") end
                        ui:message("МОДЕЛЬ НЕ ЗАГРУЗИЛАСЬ",3,now) return
                    end
                end
                G.stolen=nil index=i paint,G.rims=G.estate.look(Motors[i].id) toGarage() refresh()
            end,
            options=function()
                local function flip(name,on,off,get,act) return {text=function() return name.."   "..(get() and on or off) end,act=act} end
                local list={
                    {text=function() return "ГРАФИКА   "..({"LOW","MEDIUM","HIGH","ULTRA"})[G.quality]..(G.automatic and "  (АВТО)" or "") end,act=function() G.automatic=false G.quality=G.quality%4+1 flow.quality=G.quality save() spawn() if G.limbo then G.stow() end prefs() end},
                    flip("АВТОГРАФИКА","ВКЛ","ВЫКЛ",function() return G.automatic end,function() G.automatic=not G.automatic save() end),
                    flip("ЭФФЕКТЫ","ВКЛ","ВЫКЛ",function() return G.effects end,function() G.effects=not G.effects save() prefs() end),
{text=function() return "ДВИЖЕНИЕ КАМЕРЫ   "..motion.names[G.motion] end,act=function() G.motion=(G.motion+1)%3 G.shake=G.motion>0 save() end},
                    flip("ЗВУК","ВКЛ","ВЫКЛ",function() return not mix.muted end,function() mix.muted=not mix.muted end),
                    flip("ТРАФИК","ВКЛ","ВЫКЛ",function() return flow.enabled end,function() flow.enabled=not flow.enabled end),
                    {text=function() return ({"КАМЕРА   СПОРТ","КАМЕРА   СТАНДАРТ","КАМЕРА   ОБЗОР"})[G.distance] end,act=function() G.distance=G.distance%3+1 save() end},
                    {text=function() return "РУЛЬ   "..({"64%","85%","100%"})[flow.sense or 2] end,act=function() flow.sense=(flow.sense or 2)%3+1 end},
                    {text=function() return "ПРОРИСОВКА   "..G.range.." / 5" end,act=function() G.range=G.range%5+1 save() end},
                    {text=function() return "ДЕТАЛИЗАЦИЯ   "..G.density.." / 5" end,act=function() G.density=G.density%5+1 save() end},
                    flip("КУЗОВ","МЯГКИЙ","ЖЁСТКИЙ",function() return G.softBody~=false end,function() G.softBody=G.softBody==false save() spawn() if G.limbo then G.stow() end end),
                    {text=function() return "FPS НА ЭКРАНЕ" end,act=function() ui:meter() end},
                }
                for _,o in ipairs(arms.options()) do list[#list+1]=o end
                return list
            end})
        G.estateNet=remote
        G.works=module("Works").client({G=G,ui=ui,player=player,net=remote,Motors=Motors,now=function() return now end,muted=function() return mix.muted end,chime=function() mix:chime() end,
            shot=function(k) mix:pop(2,mix.kind and mix:kind(spec) or "hard",k==3 and 1 or .6,k==3) end,
            respawn=function(capture)
                G.workshopCapture=capture and {} or nil
                G.workshopCaptureThread=capture and coroutine.running() or nil
                local ok,err=pcall(spawn) G.workshopCapture=nil G.workshopCaptureThread=nil
                if not ok then error(err) end
                rig.stand=nil
            end,
            preview=function(t,previous)
                if not garage or not G.works.open then return false end
                local ok,reused=pcall(function()
                    if not G.testWorks.previewRig(G,rig,spec,previous,t) then return false end
                    rig:camera(G.workshopCabin==true) rig.stand=nil return true
                end)
                -- If a material property ever rejects a write, rebuild the whole correct preview.
                return ok and reused==true
            end,
            engineView=function(open,instant)
                G.workshopEngine=false G.workshopEngineDetailed=false
                if not rig or not rig.skin.inspectEngine then return end
                if open and garage then
                    G.workshopEngine=rig.skin:inspectEngine(true,0,instant)==true
                    G.workshopEngineDetailed=G.workshopEngine and rig.skin.engineHigh==true
                elseif instant or not garage then rig.skin:inspectEngine(false,0,true) end
            end,
            paint=function() return G.color(palette[paint] or 0xDDDDDD) end,
            assetReady=function(m) return rig and rig.kit and rig.kit.name==m.asset.."_v3" end,
            look=function(o,high) if o then orbit=o elevation=high and 8.5 or 4.6 orbitHold=now+9 else orbitHold=now end end})
        player:GetAttributeChangedSignal("OnFoot"):Connect(function() if player:GetAttribute("OnFoot") then G.works.set(0) end end)
        remote:FireServer("ready")
    end)
    task.spawn(function()
        local rn=root:WaitForChild("RadioNet",40)
        if rn then module("Radio").client({G=G,ui=ui,player=player,net=rn,now=function() return now end,state=function() return garage,visiting end}) end
    end)
    if not ok then warn("[NYD] homes: "..tostring(err)) end
    -- R135: he is let in when he has a place (on his feet at home, or at the wheel) and what stands around it has come
    local t0=os.clock() local O=G.opening local function say(t) if O and O.say then O.say(t) end end say("ГОТОВИМ ВАШЕ МЕСТО")
    repeat
        task.wait(.1)
        if player:GetAttribute("OnFoot")==true and not street.on then setFoot(true) end -- the news of it may have come before anybody listened
        local t=os.clock()-t0 ui:progress(.6+.1*math.min(1,t/6)) if t>7 then say("СЕРВЕР ОТВЕЧАЕТ ДОЛЬШЕ ОБЫЧНОГО") end
    until street.on or not G.limbo or os.clock()-t0>(ok and 30 or 1)
    if not street.on and G.limbo then
        task.spawn(error,string.format("[NYD] no place after %.0f s: foot %s, no car %s, flat %s, ping %.2f",os.clock()-t0,tostring(player:GetAttribute("OnFoot")),tostring(player:GetAttribute("NoCar")),tostring(player:GetAttribute("InApartment")),player:GetNetworkPing()),0)
        toGarage() -- the server did not answer: the old start from the studio
    end
    do
        local _,hrp=character() local places={} local film=player:GetAttribute("StartFilm")==true
        if street.on and hrp then places[1]=hrp.Position elseif not garage and v then places[1]=Vector3.new(v.x,v.y or 0,v.z) end
        if film and G.story then places[#places+1]=Vector3.new(R.origin+3300,20,1500) end
        local more={} do local shelf=root.Parent:FindFirstChild("NYDAssets") local own=Motors[index] if shelf then for _,n in ipairs({own and own.asset and own.asset.."_v3" or "","gun_pistol","r126_street"}) do more[#more+1]=shelf:FindFirstChild(n) end local n=0 for _,m in ipairs(shelf:GetChildren()) do if m.Name:match("_t3$") and n<26 then n+=1 more[#more+1]=m end end end end
        if #places>0 then G.safe("warm",module("Opening").warm,places,street.on and not film and 170 or 300,9,function(k) ui:progress(.7+.29*k) say("УЛИЦЫ И МАШИНЫ   "..math.floor(k*100).." %") end,more) end
        if film and G.start then G.start.film() end
        -- R174: down from the sky to the place where he stands (not before a film, nor in a race or a car of somebody)
        if not film and not garage and #places>0 and not G.ride and not (G.story and G.story.on) then G.dive=module("Opening").dive(2.9,player:GetAttribute("InApartment")~=false and player:GetAttribute("InApartment")~=nil,function() G.dive=nil end) end
    end
    G.loadTook=os.clock()-G.bornAt ui:progress(1)
    if street.on and not (G.career and G.career.guiding()) then
        for _,tip in ipairs({{1,"ДОБРО ПОЖАЛОВАТЬ ДОМОЙ"},{5,"ЛИФТ ВНИЗ   •   ТАМ ВАШ ПАРКИНГ С МАШИНАМИ"},{40,"КАРТА ГОРОДА — НАЖМИТЕ НА КРУГЛЫЙ РАДАР"}}) do
            task.wait(tip[1])
            if street.on then ui:message(tip[2],4.5,now) end
        end
    end
end)
-- Performance telemetry (R47): once a minute the frame rate (average and the slowest 5%), memory, quality level and
-- device class go to the server's log, so weak phones can be tuned from real numbers. No personal data.
task.spawn(function()
    local frames={}
    -- R174: the halts: what the game itself did in that frame, what came into the world, where it was; the five longest of a minute go along
    local halts,things,lua0,heap0={},0,0,0 local stats=game:GetService("Stats") local function count() local ok,n=pcall(function() return stats.InstanceCount end) return ok and n or 0 end
    local conn=run.RenderStepped:Connect(function(dt) frames[#frames+1]=dt
        local spent=(G.frameCost or 0)-lua0 lua0=G.frameCost or 0 if #frames%15==0 and dt<=.045 then things=count() end if dt<=.045 then heap0=gcinfo()/1024 end
        if dt>.045 and not G.opening and #halts<40 then local n=count() local c=camera.CFrame.Position local cp,gp,hb,ph=0,0,0,0 pcall(function() cp,gp,hb,ph=stats.RenderCPUFrameTime,stats.RenderGPUFrameTime,stats.HeartbeatTime,stats.PhysicsStepTime end) local heap=gcinfo()/1024 halts[#halts+1]={dt,string.format("%d/%d%+dc%dg%db%dp%dh%+.0f@%d,%d%s",dt*1000,spent*1000,n-things,cp*1000,gp*1000,hb*1000,ph*1000,heap-heap0,(c.X-R.origin)/10,c.Z/10,G.lastBuilt and os.clock()-G.lastBuilt[2]<.4 and G.lastBuilt[1] or "")} things=n end end)
    while true do
        task.wait(60)
        local n=#frames
        if n>30 then
            local sum=0 for _,d in ipairs(frames) do sum+=d end
            table.sort(frames)
            local slow=frames[math.max(1,math.floor(n*.95))]
            local mem=0 pcall(function() mem=game:GetService("Stats"):GetTotalMemoryUsageMb() end)
            local part={} for k,tag in pairs({tex="GraphicsTexture",mesh="GraphicsMeshParts",inst="Instances",lua="LuaHeap",snd="Sounds",phy="PhysicsParts",script="Script",gui="Gui"}) do -- R93: what the memory of a device is spent on
                pcall(function() part[k]=math.floor(game:GetService("Stats"):GetMemoryUsageMbForTag(Enum.DeveloperMemoryTag[tag])) end)
            end
            local cam=workspace.CurrentCamera
            -- R96: the way to the server and what the device is busy with: ping, traffic of the net, processor, picture, drawing calls
            do local long=0 for _,d in ipairs(frames) do if d>.05 then long+=1 end end part.long=long part.lua1=math.floor((G.frameCost or 0)/math.max(1,G.frameCount or 1)*10000) part.luaw=math.floor((G.frameWorst or 0)*1000) part.star=player:GetAttribute("Wanted") or 0 G.frameCost,G.frameCount,G.frameWorst=0,0,0 end -- R138: long frames, our own part of a frame (mean in .1 ms, worst in ms)
            pcall(function() part.ping=math.floor(player:GetNetworkPing()*1000) end)
            local stats=game:GetService("Stats")
            for k,q in pairs({kin={"DataReceiveKbps",1},kout={"DataSendKbps",1},cpu={"RenderCPUFrameTime",10000},gpu={"RenderGPUFrameTime",10000},draw={"SceneDrawcallCount",1},shad={"ShadowsDrawcallCount",1},tri={"SceneTriangleCount",.001},beat={"HeartbeatTime",10000}}) do
                pcall(function() local x=stats[q[1]] if type(x)=="number" and x==x then part[k]=math.floor(x*q[2]) end end)
            end
            table.sort(halts,function(a,b) return a[1]>b[1] end) local halt={} for i=1,math.min(5,#halts) do halt[i]=halts[i][2] end part.halts=#halts table.clear(halts) if G.loadTook then part.load=math.floor(G.loadTook) part.first=shared.NYDOpening and math.floor(os.clock()-shared.NYDOpening.born) or 0 part.came=shared.NYDOpening and math.floor((shared.NYDOpening.G and shared.NYDOpening.G.bornAt or 0)-shared.NYDOpening.born) or 0 G.loadTook=nil end part.heap=math.floor(gcinfo()/1024)
            local rows,words={},{} for name,h in pairs(G.heavy) do rows[#rows+1]={name,h[1]/n*1000,h[2]*1000} end table.sort(rows,function(a,b) return a[2]+a[3]*.05>b[2]+b[3]*.05 end)
            for i=1,math.min(4,#rows) do words[i]=string.format("%s %.1f/%.0f",rows[i][1],rows[i][2],rows[i][3]) end if #halt>0 then words[#words+1]="| "..table.concat(halt," ") end table.clear(G.heavy)
            pcall(function()
                channel:FireServer("perf",{slow=table.concat(words,", "),fps=math.floor(n/sum+.5),low=math.floor(1/math.max(slow,1e-3)+.5),mem=math.floor(mem),
                    q=G.quality,touch=input.TouchEnabled,h=cam and math.floor(cam.ViewportSize.Y) or 0,car=spec and spec.asset or "",
                    foot=player:GetAttribute("OnFoot")==true,part=part,x=math.floor((camera.CFrame.Position.X-R.origin)/100+.5)*100,z=math.floor(camera.CFrame.Position.Z/100+.5)*100})
            end)
        end
        frames={}
    end
end)
-- R96: lamps of helidecks, shops, flats and banks far from the camera are put out: the engine sorts through every lit lamp of the
-- world for each picture. A lamp comes back when one gets near; lamps that somebody else has switched off stay off.
-- R98: in small bites. Before, a whole shelf (thousands of parts) was looked through at once every second: one frame in twenty was slow.
task.spawn(function()
    local shelves,list,turn={},{},1 -- [folder]={lights,when}
    local out=setmetatable({},{__mode="k"})
    task.spawn(function()
        while true do
            task.wait(1.5)
            local pick,oldest=nil,os.clock()-40
            for _,m in ipairs(workspace:GetChildren()) do
                if (m:IsA("Model") or m:IsA("Folder")) and (m.Name:sub(1,3)=="NYD" or m.Name=="TideBank") then local s_=shelves[m] if not s_ then pick=m break elseif s_.at<oldest then pick,oldest=m,s_.at end end
            end
            if pick then
                local l,n,todo={},0,{pick}
                while #todo>0 do -- by hand, two hundred pieces a frame
                    local m=table.remove(todo)
                    for _,p in ipairs(m:GetChildren()) do
                        if p:IsA("Light") then l[#l+1]=p elseif not p:IsA("Decal") and not p:IsA("GuiBase") then todo[#todo+1]=p end
                        n+=1 if n%200==0 then task.wait() end
                    end
                end
                shelves[pick]={l=l,at=os.clock()} table.clear(list)
                for m,s_ in pairs(shelves) do if not m.Parent then shelves[m]=nil else for _,p in ipairs(s_.l) do list[#list+1]=p end end end
            end
        end
    end)
    while true do
        task.wait(.05)
        local eye=camera.CFrame.Position
        for _=1,min(24,#list) do
            turn=turn%#list+1 local p=list[turn]
            local host=p.Parent local at=host and (host:IsA("BasePart") and host.Position or host:IsA("Attachment") and host.WorldPosition)
            if at then
                local far=(at-eye).Magnitude>p.Range*2+(G.quality==1 and 90 or 190)
                if far then if p.Enabled then p.Enabled=false out[p]=true end
                elseif out[p] then out[p]=nil p.Enabled=true end
            end
        end
    end
end)
-- Skyline at night: red aviation lights blink slowly on top of the tall towers.
task.spawn(function()
    local ok,NY=pcall(module,"Midtown")
    local lots=ok and NY and NY.patrolLots or {}
    local folder=G.group(workspace,"NYDBeacons")
    local lamps={}
    for _,lot in ipairs(lots) do
        local x,z,angle,w,d,h=table.unpack(lot)
        if h and d and h>=150 then
            local b=Instance.new("Part") b.Name="Beacon" b.Shape=Enum.PartType.Ball b.Size=Vector3.new(1.6,1.6,1.6)
            b.Material=Enum.Material.Neon b.Color=Color3.fromRGB(255,36,28) b.Anchored=true b.CanCollide=false b.CanQuery=false b.CanTouch=false b.CastShadow=false
            b.CFrame=CFrame.new(R.origin+x,0,z)*CFrame.Angles(0,angle*math.pi/2,0)*CFrame.new(0,h+1.6,d/2)
            b.Transparency=1 b.Parent=folder
            lamps[#lamps+1]={p=b,phase=((x*7+z*3)%100)/100}
        end
    end
    while folder.Parent do
        local on=G.lightsOn
        local t=os.clock()
        for _,l in ipairs(lamps) do
            local lit=on and ((t*.6+l.phase)%1)<.4
            l.p.Transparency=lit and 0 or 1
        end
        task.wait(.15)
    end
end)
print("[NYD] Ready",#R.edges,"road segments",#Motors,"cars")
