-- R55 (guns): weapons in the player's hands. The first part is plain arithmetic shared by the server and the device; the
-- rest (Arms.client) is the device: touch, mouse and gamepad, aim assist, recoil, camera, pose, effects and the whole HUD
-- on foot, the goal line of a robbery and the settings. Money, ammunition, hits and the wanted level stay on the server.
local Arms={}
local V3,V2,CF,CA=Vector3.new,Vector2.new,CFrame.new,CFrame.Angles
local clamp,floor,abs,min,max,sin,cos,exp,pi=math.clamp,math.floor,math.abs,math.min,math.max,math.sin,math.cos,math.exp,math.pi
Arms.ORDER={"pistol","makarov","m1911","snub","taser","netsix","uzi","sp5","smg","tommy","thompson","shotgun","benelli","breach","saiga","obrez","ar15","mk","ar10","rifle","hk416","ak","tigr","r700","polar","l115","belt","minimi","minigun","molotov","grenade","six","rocket","baton","chainsaw"}
Arms.THROWN={grenade=true,molotov=true}
Arms.PITCH={minigun=1.22,uzi=1.16,obrez=.84,ar15=1.05}
-- keys 1..6: sidearms, automatics, shotguns, long range and heavy, explosives, melee
Arms.SLOT={uzi=2,ar15=2,obrez=3,molotov=5,pistol=1,makarov=1,m1911=1,snub=1,taser=1,smg=2,thompson=2,rifle=2,ak=2,shotgun=3,saiga=3,tigr=4,polar=4,belt=4,minigun=4,grenade=5,six=5,rocket=5,baton=6,chainsaw=6}
Arms.WALK,Arms.RUN,Arms.SPRINT,Arms.AIM,Arms.CROUCH=16,15,23,9,8
-- Half angle (radians, as a ratio) of the cone a shot can leave in. bloom 0..1 grows with every shot in a row.
-- sharp: what is left of the cone behind the sight, rest: on a bipod while crouching, hipk: with a laser from the hip.
function Arms.cone(spread,pellets,ads,speed,crouch,bloom,hip,sharp,rest,hipk)
    if hip and not ads then spread=hip end -- a telescopic rifle fired from the hip hits nothing
    if not ads and hipk then spread*=hipk end
    if (pellets or 1)>1 then return spread*(ads and .8 or 1)*(1+.12*min((speed or 0)/16,1.4)) end
    local move=min((speed or 0)/16,1.5)*max(spread,.006)*(ads and .3 or .9)
    return (spread*(ads and (sharp or .45) or 1.15)*(1+(bloom or 0)*(ads and .7 or 1.3))+move)*(crouch and (rest and .55 or .75) or 1)
end
function Arms.bloom(b,dt,shots) return clamp((b or 0)*exp(-(dt or 0)*5.5)+(shots or 0)*.15,0,1) end
-- R59: real distances (1 stud = 28 cm). Full damage to the first number, the share of the third number at the second one,
-- and nothing at the end of the range: a pistol is dangerous to about 25 m, a scratch at 50 m, harmless at 75 m.
Arms.FADE={uzi={80,185,.36},obrez={17,62,.2},ar15={320,900,.6},pistol={88,180,.35},makarov={70,150,.32},m1911={88,180,.36},snub={110,230,.4},smg={130,290,.42},thompson={115,260,.4},shotgun={36,105,.26},saiga={32,95,.25},
    rifle={320,900,.6},ak={300,850,.6},tigr={900,2000,.72},polar={1300,2700,.78},belt={420,1200,.6},minigun={420,1200,.6}}
Arms.NET={taser=true,netsix=true}
for k,of in pairs(require(script.Parent:WaitForChild("Guns")).TWIN) do Arms.FADE[k]=Arms.FADE[of] Arms.SLOT[k]=Arms.SLOT[of] Arms.PITCH[k]=(Arms.PITCH[of] or 1)*1.05 end
Arms.PITCH.netsix=nil Arms.PITCH.ar10=.92 Arms.PITCH.breach=.94
function Arms.fade(kind,range,d)
    local f=Arms.FADE[kind]
    if not f or d<=f[1] then return 1 end
    if d<=f[2] then return 1-(1-f[3])*(d-f[1])/(f[2]-f[1]) end
    return f[3]*clamp(1-(d-f[2])/max(1,(range or f[2]*1.5)-f[2]),0,1)
end
-- The flight of a bullet: gravity 9.8 m/s2 = 35 studs/s2, the sight is set to the distance `zero`. Followed in pieces, longer
-- ones far away. Returns the hit (or nil), the last point and the way to it.
function Arms.sink(d,speed,zero) return 35*d*(d-(zero or 0))/(2*speed*speed) end
function Arms.cast(origin,dir,range,speed,zero,params)
    local n=range>1500 and 9 or range>600 and 6 or range>200 and 3 or 1
    local from,way=origin,0
    for i=1,n do
        local d=range*(i/n)^1.25
        local to=origin+dir*d-V3(0,Arms.sink(d,speed or 3000,zero),0)
        local hit=workspace:Raycast(from,to-from,params)
        if hit then return hit,hit.Position,way+(hit.Position-from).Magnitude end
        from=to way=d
    end
    return nil,from,range
end
-- Rockets and grenades: where they are after t seconds.
function Arms.arc(origin,v,drop,t) return origin+v*t-V3(0,drop*t*t/2,0) end
-- The kick of shot n of a burst: up first, then flatter with a slow, learnable drift to the sides.
function Arms.recoil(kick,n) return kick*(n<=3 and 1 or n<=8 and .72 or .42),kick*.55*sin(n*.85+.6)*(n>2 and 1 or .3) end
Arms.SLIDE={.72,34} -- R146: seconds, and the speed it begins with
function Arms.slide(u) return Arms.CROUCH+(Arms.SLIDE[2]-Arms.CROUCH)*(1-clamp(u,0,1)^1.7) end
function Arms.client(c)
local Guns=c.Guns
local G,R,ui,player,input,street,flow=c.G,c.R,c.ui,c.player,c.input,c.street,c.flow
local run,Peds,ny,scene,remote=c.run,c.Peds,c.ny,c.scene,c.remote
local character,camera=c.character,c.camera
local Players=game:GetService("Players")
local tweens=game:GetService("TweenService")
local Debris=game:GetService("Debris")
local gate=workspace
local A={mode=input.TouchEnabled and "touch" or "mouse",touches={},rect={},fx={}}
local set={look=3,aim=3,assist=1,left=1,fp=1,car=2} -- R129: on foot first person, in the car the view from behind; R117: the game is seen through the eyes of the player; car: 1 cabin, 2 chase, 3 panorama, 4 bonnet
A.set=set
local STEP={.55,.78,1,1.3,1.7}
local P={dark=0x090D13,panel=0x141A22,glass=0x2A313C,fg=0xF5FAFC,sub=0xABBDCD,amber=0xFEAC45,red=0xFF4E3E,green=0x86E58C,blue=0x62A8FF}
local function rgb(n) return G.color(n) end
local function clockS() return workspace:GetServerTimeNow() end
local S={ads=0,pr=0,yr=0,burst=0,bloom=0,want=0,raise=0,sprint=false,crouch=false,block=0,run=0,kick=0,hurt=0,shown=nil,shownAt=0,marker=0,fovKick=0,speed=0}
A.state=S
street.pitch,street.yaw,street.ads=street.pitch or 0,street.yaw or 0,0
-- ===================================================================== small tools
local function put(o,k,v) if o[k]~=v then o[k]=v end end
local function money(n) return "$"..tostring(floor(n)):reverse():gsub("(%d%d%d)","%1 "):reverse():gsub("^ ","") end
local function frame(parent,x,y,w,h,color,alpha,round,class)
    local f=Instance.new(class or "Frame")
    f.BorderSizePixel=0 f.Position=UDim2.fromOffset(x,y) f.Size=UDim2.fromOffset(w,h)
    f.BackgroundColor3=rgb(color or P.dark) f.BackgroundTransparency=alpha or 0
    if round then local u=Instance.new("UICorner") u.CornerRadius=round>=999 and UDim.new(.5,0) or UDim.new(0,round) u.Parent=f end
    f.Parent=parent
    return f
end
local function mid(f) f.AnchorPoint=V2(.5,.5) return f end
local function edge(f,color,thick,alpha)
    local s=Instance.new("UIStroke") s.Color=rgb(color) s.Thickness=thick or 1.5 s.Transparency=alpha or .7 s.ApplyStrokeMode=Enum.ApplyStrokeMode.Border s.Parent=f
    return s
end
local function text(parent,x,y,w,h,msg,size,color,align,heavy)
    local t=frame(parent,x,y,w,h,P.dark,1,nil,"TextLabel")
    t.Font=heavy and Enum.Font.GothamBlack or Enum.Font.GothamBold t.Text=msg t.TextSize=size t.TextColor3=rgb(color or P.fg)
    t.TextXAlignment=align or Enum.TextXAlignment.Left
    return t
end
local LEFT,MID,RIGHT=Enum.TextXAlignment.Left,Enum.TextXAlignment.Center,Enum.TextXAlignment.Right
local function pool(n,make)
    local p={i=0,list={}}
    function p.take() p.i=p.i%n+1 local o=p.list[p.i] if not o then o=make() p.list[p.i]=o end return o end
    return p
end
-- ===================================================================== weapons
function A.arsenal()
    local list={}
    for _,holder in ipairs({player.Character or false,player:FindFirstChild("Backpack") or false}) do
        if holder then for _,t in ipairs(holder:GetChildren()) do if t:IsA("Tool") and t:GetAttribute("Kind") then list[t:GetAttribute("Kind")]=t end end end
    end
    return list
end
function A.held()
    local ch=player.Character
    local t=ch and ch:FindFirstChildWhichIsA("Tool")
    return t and t:GetAttribute("Kind") and t or nil
end
local function closed() return not street.on or street.menu or player:GetAttribute("InStore") or player:GetAttribute("InApartment") end
A.closed=closed
function A.equip(kind) -- nil puts the weapon away
    if closed() then return end
    local _,_,h=character()
    if not h or h.Health<=0 then return end
    local now=A.held() local was=now and now:GetAttribute("Kind")
    if was==kind then return end
    if was then A.last=was end
    h:UnequipTools()
    local t=kind and A.arsenal()[kind]
    if t then h:EquipTool(t) S.raise=os.clock()+.22 end
    street.aiming=false S.burst=0 S.shown=nil S.want=0
end
function A.step(d) -- next or previous weapon one owns; hands are not part of the circle
    local held,list=A.held(),A.arsenal()
    local own={} local at=0
    for _,k in ipairs(Arms.ORDER) do if list[k] then own[#own+1]=k if held and held:GetAttribute("Kind")==k then at=#own end end end
    if #own==0 then return end
    if at==0 then A.equip(A.last and list[A.last] and A.last or own[1]) return end
    A.equip(own[(at-1+d)%#own+1])
end
function A.quick() -- Q: the previous weapon, as in every shooter
    local held,list=A.held(),A.arsenal()
    if held and A.last and list[A.last] and A.last~=held:GetAttribute("Kind") then A.equip(A.last) else A.step(1) end
end
function A.slot(n)
    local held,list=A.held(),A.arsenal()
    local own,at={},0
    for _,k in ipairs(Arms.ORDER) do if list[k] and Arms.SLOT[k]==n then own[#own+1]=k if held and held:GetAttribute("Kind")==k then at=#own end end end
    if #own>0 then A.equip(own[at%#own+1]) end
end
-- ===================================================================== sounds: a few voices per clip are kept and used again
local SHOT={uzi=98923718149875,obrez=115097223835358,ar15=9113180776,molotov=132176641904643,pistol=131047803039358,m1911=3102797479,makarov=800000246,smg=98923718149875,thompson=109578422982479,shotgun=115097223835358,
    saiga=113543931016554,rifle=9113180776,ak=1069677239,tigr=98063753863205,polar=628756229,belt=104304755498180,minigun=104304755498180,taser=132176641904643,snub=120771468205926,
    six=86519281078679,rocket=2853035419,grenade=132176641904643}
local fam=require(script.Parent:WaitForChild("Guns")).family
for k,of in pairs(require(script.Parent:WaitForChild("Guns")).TWIN) do SHOT[k]=SHOT[of] end SHOT.netsix=SHOT.taser
local BOOM={134825578212679,139210252225248,97393808540165,81147616496078,140615626179933}
local STRIKE={concrete={85805517776968,91269662967532,78578946566141,131554175554758},glass={93748663519982,116374735080767},metal={7842407959,7842407284},
    wood={100725736694571,131036980739699}}
local CLICK,MAGOUT,MAGIN,BOLT,CASING,TILL=9116321026,9113104176,9113104337,9116357355,{9113105142,9113105344},9113728049
local voices={}
local function oneShot(id,at,volume,speed,far)
    local v=voices[id]
    if not v then v={i=0} voices[id]=v end
    v.i=v.i%4+1
    local s=v[v.i]
    if not s then
        local h=Instance.new("Attachment") h.Name="NYDVoice" h.Parent=workspace.Terrain
        s=Instance.new("Sound") s.SoundId=type(id)=="string" and id or "rbxassetid://"..string.format("%.0f",id) s.RollOffMinDistance=14 s.Parent=h
        v[v.i]=s
    end
    s.Parent.WorldPosition=at s.Volume=volume s.PlaybackSpeed=speed or 1 s.RollOffMaxDistance=far or 700
    if s.IsLoaded then s.TimePosition=0 s:Play() else s.Loaded:Once(function() s:Play() end) end
end
street.oneShot=oneShot
A.oneShot=oneShot
local function own(id,volume,speed) local _,r=character() if r then oneShot(id,r.Position,volume,speed,120) end end
-- ===================================================================== effects, all from small pools
local bag=Instance.new("Folder") bag.Name="NYDFx" bag.Parent=workspace
local FAR=CF(0,-400,0)
local function ghost(size,color,mat,shape)
    local p=Instance.new("Part") p.Anchored=true p.CanCollide=false p.CanQuery=false p.CanTouch=false p.CastShadow=false
    p.Size=size p.Color=color p.Material=mat or Enum.Material.Neon if shape then p.Shape=shape end p.CFrame=FAR p.Parent=bag
    return p
end
local streaks=pool(24,function() return {p=ghost(V3(.07,.07,5),rgb(0xFFD696))} end)
local flashes=pool(5,function()
    -- R96: a star of burning powder and a breath of smoke (own pictures, tools/fx); before it was a glowing ball as big as a head
    local p=ghost(V3(.05,.05,.05),rgb(0xFFD08A),Enum.Material.SmoothPlastic) p.Transparency=1
    local l=Instance.new("PointLight") l.Color=rgb(0xFFC98A) l.Range=11 l.Brightness=0 l.Shadows=false l.Parent=p
    local e=Instance.new("ParticleEmitter") e.Name="Star" e.Texture="rbxassetid://124552061464027" e.FlipbookLayout=Enum.ParticleFlipbookLayout.Grid2x2 e.FlipbookMode=Enum.ParticleFlipbookMode.Random e.FlipbookStartRandom=true
    e.Rate=0 e.Speed=NumberRange.new(0) e.Lifetime=NumberRange.new(.035,.055) e.Rotation=NumberRange.new(0,360) e.LightEmission=1 e.LightInfluence=0 e.Brightness=2.2 e.LockedToPart=true e.Parent=p
    local s=Instance.new("ParticleEmitter") s.Name="Breath" s.Texture="rbxassetid://126272360167807" s.FlipbookLayout=Enum.ParticleFlipbookLayout.Grid2x2 s.FlipbookMode=Enum.ParticleFlipbookMode.Random s.FlipbookStartRandom=true
    s.Rate=0 s.Speed=NumberRange.new(1,3) s.SpreadAngle=V2(50,50) s.Lifetime=NumberRange.new(.35,.8) s.Rotation=NumberRange.new(0,360) s.RotSpeed=NumberRange.new(-40,40) s.LightInfluence=1 s.Acceleration=V3(0,1.6,0)
    s.Color=ColorSequence.new(rgb(0xC9C5BE)) s.Size=NumberSequence.new({NumberSequenceKeypoint.new(0,.25),NumberSequenceKeypoint.new(1,1.5)}) s.Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,.62),NumberSequenceKeypoint.new(1,1)}) s.Parent=p
    return {p=p,l=l,e=e,s=s,t=0}
end)
local shells=pool(12,function() return {p=ghost(V3(.16,.07,.07),rgb(0xD2A04C),Enum.Material.Metal,Enum.PartType.Cylinder),t=0,v=V3()} end)
local holes=pool(24,function() return {p=ghost(V3(.04,.22,.22),rgb(0x161618),Enum.Material.SmoothPlastic,Enum.PartType.Cylinder),t=0} end)
local puffs=pool(8,function()
    local a=ghost(V3(.2,.2,.2),Color3.new()) a.Transparency=1
    local e=Instance.new("ParticleEmitter") e.Texture="rbxasset://textures/particles/sparkles_main.dds"
    e.Color=ColorSequence.new(Color3.fromRGB(255,220,160),Color3.fromRGB(150,150,150)) e.Size=NumberSequence.new(.35,0) e.Lifetime=NumberRange.new(.15,.4)
    e.Speed=NumberRange.new(10,26) e.SpreadAngle=V2(70,70) e.LightEmission=.8 e.Rate=0 e.Texture="rbxassetid://121864608191738" e.Orientation=Enum.ParticleOrientation.VelocityParallel e.LightInfluence=0 e.Acceleration=V3(0,-40,0) e.Drag=1.4 e.Parent=a
    local d=e:Clone() d.Texture="rbxassetid://126272360167807" d.FlipbookLayout=Enum.ParticleFlipbookLayout.Grid2x2 d.FlipbookMode=Enum.ParticleFlipbookMode.Random d.FlipbookStartRandom=true d.Orientation=Enum.ParticleOrientation.FacingCamera d.LightInfluence=1 d.Acceleration=V3(0,1,0) d.Rotation=NumberRange.new(0,360) d.LightEmission=0 d.Color=ColorSequence.new(Color3.fromRGB(170,165,155))
    d.Size=NumberSequence.new(.6,2.2) d.Lifetime=NumberRange.new(.6,1.1) d.Speed=NumberRange.new(2,5) d.Transparency=NumberSequence.new(.4,1) d.Parent=a
    return {p=a,e=e,d=d}
end)
local function impact(pos,normal,part)
    local o=puffs.take() o.p.CFrame=CF(pos) o.e:Emit(G.quality>1 and 14 or 6) o.d:Emit(G.quality>1 and 6 or 2)
    if normal and part and part.Anchored and part.Name~="CarHull" and part.Name~="Hull" and not part:FindFirstAncestorOfClass("Model") then
        local h=holes.take() h.t=os.clock()+14 h.p.CFrame=CFrame.lookAt(pos+normal*.015,pos+normal*2)*CA(0,pi/2,0)
    end
end
local live={} -- streaks in flight
local function strike(hit,pos,normal,part)
    if not hit then return end
    impact(pos,normal,part)
    local m=part and part:IsA("BasePart") and part.Material
    local flesh=part and part.Parent and (part.Parent:FindFirstChildOfClass("Humanoid") or (part.Parent.Parent and part.Parent.Parent:FindFirstChildOfClass("Humanoid")))
    local kind=flesh and "flesh" or m==Enum.Material.Glass and "glass" or (m==Enum.Material.Metal or m==Enum.Material.DiamondPlate or m==Enum.Material.CorrodedMetal or part and (part:IsA("MeshPart") or part.Name=="CarHull")) and "metal"
        or (m==Enum.Material.Wood or m==Enum.Material.WoodPlanks) and "wood" or "concrete"
    local list=STRIKE[flesh and "wood" or kind] -- R102: a dull knock on somebody's vest
    oneShot(list[math.random(#list)],pos,flesh and .45 or .75,(flesh and .62 or .95)+math.random()*.1,260)
end
local function streak(from,to,done,fat) -- fat: somebody else's bullet that flies at me (R143: a hair of light, nobody saw what had hit him)
    local d=to-from local len=d.Magnitude
    if len<.3 then if done then done() end return end
    local o=streaks.take()
    if o.done then o.done() end
    o.p.Size=fat and V3(.2,.2,min(22,len)) or V3(.07,.07,min(5,len)) o.p.Transparency=fat and 0 or .15
    o.from,o.dir,o.len,o.at,o.done=from,d.Unit,len,0,done
    live[o]=true
end
local function report(kind,at,quiet) oneShot(SHOT[kind or "pistol"] or SHOT.pistol,at,quiet and .35 or 1.6,(.96+math.random()*.08)*(Arms.PITCH[kind] or 1),(fam(kind)=="tigr" or fam(kind)=="polar") and 1400 or 800) end
local function muzzleFlash(at,big)
    local f=flashes.take() local s=(big and 2.1 or 1.25)*(.8+math.random()*.45)
    f.p.CFrame=CF(at) f.e.Size=NumberSequence.new(s,s*.7) f.e:Emit(1) f.l.Brightness=big and 2 or 1.3 f.t=os.clock()+.045
    f.n=(f.n or 0)+1 if G.effects~=false and (big or f.n%3==1) then f.s:Emit(1) end
end
local function fxTick(dt)
    if #A.nets>0 then G.safe("nets",A.netTick,dt) end
    local now=os.clock()
    for o in pairs(live) do
        o.at+=dt*1100
        if o.at>=o.len then live[o]=nil o.p.CFrame=FAR local d=o.done o.done=nil if d then d() end
        else local at=o.from+o.dir*o.at o.p.CFrame=CFrame.lookAt(at,at+o.dir) end
    end
    for _,f in ipairs(flashes.list) do if f.t>0 and now>f.t then f.t=0 f.l.Brightness=0 end end
    for _,s in ipairs(shells.list) do
        if s.t>0 then
            if now>s.t then s.t=0 s.p.CFrame=FAR
            elseif s.v then
                s.v-=V3(0,90*dt,0) local at=s.p.Position+s.v*dt
                if at.Y<=s.floor then at=V3(at.X,s.floor,at.Z) if s.hop then s.v=nil else s.hop=true s.v=V3(s.v.X*.4,8,s.v.Z*.4) end end
                s.p.CFrame=CF(at)*CA(now*21,now*13,0)
            end
        end
    end
    if now>(A.holeAt or 0) then A.holeAt=now+1 for _,h in ipairs(holes.list) do if h.t>0 and now>h.t then h.t=0 h.p.CFrame=FAR end end end
end
-- ===================================================================== the HUD on foot
local gui=Instance.new("ScreenGui") gui.Name="NYDArms" gui.ResetOnSpawn=false gui.IgnoreGuiInset=true gui.DisplayOrder=6 gui.ZIndexBehavior=Enum.ZIndexBehavior.Sibling
local base=frame(gui,0,0,0,0,P.dark,1) base.Size=UDim2.fromScale(1,1)
-- red edges: a wound and low health
local vig=frame(base,0,0,0,0,P.dark,1) vig.Size=UDim2.fromScale(1,1)
local edges={}
for i,e in ipairs({{0,0,.16,1,0},{.84,0,.16,1,180},{0,0,1,.24,90},{0,.76,1,.24,270}}) do
    local f=frame(vig,0,0,0,0,0xC81E14,0) f.Position=UDim2.fromScale(e[1],e[2]) f.Size=UDim2.fromScale(e[3],e[4])
    local g=Instance.new("UIGradient") g.Rotation=e[5] g.Transparency=NumberSequence.new(0,1) g.Parent=f edges[i]=f
end
vig.Visible=false
-- crosshair: four bars that show the real cone, a ring for shot, a dot
local cross=mid(frame(base,0,0,2,2,P.dark,1)) cross.Position=UDim2.fromScale(.5,.5)
local bars={} for i=1,4 do bars[i]=mid(frame(cross,0,0,i<3 and 2 or 9,i<3 and 9 or 2,P.fg,0)) edge(bars[i],0x000000,1,.6) end
local dot=mid(frame(cross,1,1,3,3,P.fg,0,999)) edge(dot,0x000000,1,.6)
local wide=mid(frame(cross,1,1,40,40,P.dark,1,999)) local wideEdge=edge(wide,P.fg,1.5,.35) wide.Visible=false
local mark=mid(frame(base,0,0,40,40,P.dark,1)) mark.Position=UDim2.fromScale(.5,.5) mark.Visible=false
local ticks={} for i=1,4 do local a=pi/4+i*pi/2 ticks[i]=mid(frame(mark,20+cos(a)*13,20+sin(a)*13,11,2.5,P.fg,0)) ticks[i].Rotation=math.deg(a) edge(ticks[i],0x000000,1,.55) end
-- a ring that fills: reload around the crosshair. Two halves, each a circle whose stroke is cut by a turning gradient
local function ring(parent,r,thick,color)
    local o=mid(frame(parent,0,0,r*2+thick*2,r*2+thick*2,P.dark,1)) o.Position=UDim2.fromScale(.5,.5)
    local track=mid(frame(o,0,0,r*2,r*2,P.dark,1,999)) track.Position=UDim2.fromScale(.5,.5) edge(track,0x000000,thick,.6)
    local half={}
    for i=1,2 do
        local clip=frame(o,0,0,0,0,P.dark,1) clip.ClipsDescendants=true clip.Size=UDim2.fromScale(.5,1) clip.Position=UDim2.fromScale(i==1 and .5 or 0,0)
        local k=mid(frame(clip,0,0,r*2,r*2,P.dark,1,999)) k.Position=UDim2.fromScale(i==1 and 0 or 1,.5)
        local s=edge(k,color,thick,0) local g=Instance.new("UIGradient") g.Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0),NumberSequenceKeypoint.new(.5,0),NumberSequenceKeypoint.new(.501,1),NumberSequenceKeypoint.new(1,1)}) g.Parent=s
        half[i]=g
    end
    return o,function(v) half[1].Rotation=min(v,.5)*360 half[2].Rotation=180+max(v-.5,0)*360 end
end
local load_,loadSet=ring(base,27,4,P.amber) load_.Visible=false
-- an arc towards whoever hit the player
local arcs=pool(4,function()
    local f=mid(frame(base,0,0,190,190,P.dark,1,999)) f.Position=UDim2.fromScale(.5,.5)
    local s=edge(f,P.red,7,0) local g=Instance.new("UIGradient") g.Rotation=90
    g.Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,.05),NumberSequenceKeypoint.new(.09,.25),NumberSequenceKeypoint.new(.15,1),NumberSequenceKeypoint.new(1,1)}) g.Parent=s
    f.Visible=false
    return {f=f,t=0}
end)
-- health and armour
local vital=frame(base,0,0,176,34,P.dark,.38,9) vital.AnchorPoint=V2(.5,1)
local hpText=text(vital,9,0,34,34,"100",16,P.fg,LEFT,true)
local function meter(x,y,w,h,color,parts)
    local back=frame(vital,x,y,w,h,P.glass,.25,2) back.ClipsDescendants=true
    local trail=frame(back,0,0,0,0,P.fg,.35) trail.Size=UDim2.fromScale(1,1)
    local fill=frame(back,0,0,0,0,color,0) fill.Size=UDim2.fromScale(1,1)
    for i=1,parts-1 do local cut=frame(back,0,0,2,h,P.dark,.1) cut.Position=UDim2.new(i/parts,-1,0,0) cut.ZIndex=3 end
    return {back=back,fill=fill,trail=trail,now=1,late=1,color=color}
end
local armorBar,healthBar=meter(46,9,120,5,P.blue,4),meter(46,17,120,9,P.green,4)
-- the weapon card
local card=frame(base,0,0,190,54,P.dark,.38,11,"TextButton") card.Text="" card.AutoButtonColor=false card.Selectable=false card.AnchorPoint=V2(1,1)
local cardEdge=edge(card,P.fg,1.5,.82)
local shelf=frame(card,8,5,84,29,P.dark,1)
local nameText=text(card,10,35,110,14,"",11,P.sub,LEFT) nameText.TextTruncate=Enum.TextTruncate.AtEnd
local magText=text(card,92,3,58,34,"",29,P.fg,RIGHT,true)
local stockText=text(card,153,14,32,18,"",14,P.sub,LEFT)
local modeText=text(card,110,35,72,14,"",11,P.amber,RIGHT)
-- buttons for the thumbs
local function pad(name,d,color,alpha)
    local b=mid(frame(base,0,0,d,d,color or P.dark,alpha or .45,999,"TextButton")) b.Name=name b.Text="" b.AutoButtonColor=false b.Selectable=false
    local s=Instance.new("UIScale") s.Parent=b
    local e=edge(b,P.fg,2,.55) b.Visible=false
    return {b=b,s=s,e=e,d=d,alpha=alpha or .45,color=color or P.dark}
end
local pads={fire=pad("Fire",84,0xC9502C,.28),left=pad("FireLeft",54,0xC9502C,.38),aim=pad("Aim",62),crouch=pad("Crouch",52),reload=pad("Reload",50),view=pad("View",44)}
A.pads=pads
local function bar(b,x,y,w,h,rot,color,round) local f=mid(frame(b,0,0,w,h,color or P.fg,0,round)) f.Position=UDim2.new(.5,x,.5,y) f.Rotation=rot or 0 return f end
for _,k in ipairs({"fire","left"}) do -- three rounds
    local b,q=pads[k].b,k=="fire" and 1 or .66
    for i=-1,1 do bar(b,i*13*q,-5*q,8*q,17*q,0,P.fg,999) bar(b,i*13*q,1*q,8*q,12*q,0,P.fg) bar(b,i*13*q,12*q,10*q,5*q,0,P.fg) end
end
do local b=pads.aim.b local o=bar(b,0,0,24,24,0,P.dark,999) o.BackgroundTransparency=1 edge(o,P.fg,2.5,0) for i=0,3 do local a=i*pi/2 bar(b,cos(a)*14,sin(a)*14,9,2.5,i*90) end bar(b,0,0,4,4,0,P.fg,999) end
local crouchIcon=frame(pads.crouch.b,0,0,0,0,P.dark,1) crouchIcon.Size=UDim2.fromScale(1,1)
for i=0,1 do for q=-1,1,2 do bar(crouchIcon,q*5.4,-4+i*9,15,3.2,q*-35) end end
do local b=pads.reload.b local o=bar(b,0,0,22,22,0,P.dark,999) o.BackgroundTransparency=1 local s=edge(o,P.fg,3,0) local g=Instance.new("UIGradient") g.Rotation=45
    g.Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0),NumberSequenceKeypoint.new(.8,0),NumberSequenceKeypoint.new(.801,1),NumberSequenceKeypoint.new(1,1)}) g.Parent=s bar(b,11,2,8,8,45) end
do local b=pads.view.b local o=bar(b,0,0,24,15,0,P.dark,999) o.BackgroundTransparency=1 edge(o,P.fg,2.4,0) bar(b,0,0,7,7,0,P.fg,999) end -- an eye: first or third person
-- wanted stars
local starRow=frame(base,0,0,142,30,P.dark,1) starRow.AnchorPoint=V2(1,0) starRow.Visible=false
local stars={} for i=1,5 do local t=text(starRow,(i-1)*28,0,30,28,"★",27,P.amber,MID,true) local s=Instance.new("UIStroke") s.Color=rgb(0x1A0F06) s.Thickness=2 s.Transparency=.35 s.Parent=t stars[i]=t end
local fadeBar=frame(starRow,4,31,134,3,P.glass,.3,2) local fadeFill=frame(fadeBar,0,0,0,0,P.amber,0,2) fadeFill.Size=UDim2.fromScale(1,1) fadeBar.Visible=false
-- the goal line and a banner
local goal=frame(base,0,0,300,42,P.dark,.32,11) goal.AnchorPoint=V2(.5,0) goal.Visible=false edge(goal,P.amber,1.5,.7)
local goalArrow=mid(text(goal,21,21,26,26,"▲",17,P.amber,MID,true))
local goalText=text(goal,40,4,190,20,"",14,P.fg,LEFT,true) goalText.TextTruncate=Enum.TextTruncate.AtEnd
local goalSub=text(goal,40,22,190,15,"",11,P.sub,LEFT) goalSub.TextTruncate=Enum.TextTruncate.AtEnd
local goalFar=text(goal,228,0,62,42,"",15,P.amber,RIGHT,true)
local goalBar=frame(goal,0,39,300,3,P.amber,0,2)
local banner=frame(base,0,0,330,58,P.dark,.22,13) banner.AnchorPoint=V2(.5,0) banner.Visible=false
local bannerTitle=text(banner,14,7,302,22,"",17,P.fg,MID,true) local bannerSub=text(banner,14,30,302,20,"",15,P.amber,MID,true)
bannerTitle.TextTruncate=Enum.TextTruncate.AtEnd
A.goal={frame=goal,title=goalText,sub=goalSub,far=goalFar,banner=bannerTitle,bannerSub=bannerSub}
function A.say(title,sub,sec,color)
    bannerTitle.Text=title or "" bannerSub.Text=sub or "" bannerSub.TextColor3=rgb(color or P.amber) banner.Visible=true
    -- as wide as its words, never wider than the screen
    local n=max(utf8.len(title or "") or 0,(utf8.len(sub or "") or 0)*.9) local room=min((A.w or 800)-24,620) local size=clamp(floor((room-28)/max(1,n)/.68),11,17)
    local w=clamp(n*size*.68+36,190,room) bannerTitle.TextSize=size bannerSub.TextSize=min(15,size)
    bannerTitle.Size=UDim2.fromOffset(w-20,22) bannerSub.Size=UDim2.fromOffset(w-20,20) bannerTitle.Position=UDim2.fromOffset(10,sub and 6 or 7) bannerSub.Position=UDim2.fromOffset(10,28)
    banner.Size=UDim2.fromOffset(w,sub and 54 or 36) A.sayEnd=os.clock()+(sec or 3)
end
-- R59: what one sees in a collimator: a red dot, or a ring with a dot
local glow=mid(frame(base,0,0,2,2,P.dark,1)) glow.Position=UDim2.fromScale(.5,.5) glow.Visible=false
local glowDot=mid(frame(glow,1,1,5,5,0xFF2A1E,0,999)) local glowRing=mid(frame(glow,1,1,46,46,P.dark,1,999)) edge(glowRing,0xFF2A1E,2,.1)
-- the scope: a black picture with a round opening, drawn only for telescopic sights
local scope
local function scopeOn(on,style)
    if on and not scope then
        scope=frame(base,0,0,0,0,P.dark,1) scope.Size=UDim2.fromScale(1,1) scope.ZIndex=0
        scope.Visible=false A.scope={}
        for i=1,4 do A.scope[i]=frame(scope,0,0,0,0,0x000000,0) end
        local eye=mid(frame(scope,0,0,10,10,P.dark,1,999)) eye.Position=UDim2.fromScale(.5,.5) A.scopeEye=eye A.scopeEdge=edge(eye,0x000000,10,0)
        local thin=mid(frame(scope,0,0,10,10,P.dark,1,999)) thin.Position=UDim2.fromScale(.5,.5) edge(thin,0x000000,3,.35) A.scopeThin=thin
        A.scopeX=mid(frame(scope,0,0,10,1.5,0x000000,.1)) A.scopeY=mid(frame(scope,0,0,1.5,10,0x000000,.1)) A.scopeX.Position=UDim2.fromScale(.5,.5) A.scopeY.Position=UDim2.fromScale(.5,.5)
        A.scopeMil={} for i=1,8 do A.scopeMil[i]=mid(frame(scope,0,0,i<5 and 1.5 or 7,i<5 and 7 or 1.5,0x000000,.1)) end
        A.chev={} for k=1,4 do local g=mid(frame(scope,0,0,2,2,P.dark,1)) A.chev[k]=g for q=-1,1,2 do local l=mid(frame(g,q*5,5,15,2.4,0x000000,0)) l.Rotation=q*48 end end
        A.laid=nil A.layout()
    end
    if on and A.scopeStyle~=style then -- mil: a cross with marks; acog: one red corner; pso: corners for 100 to 400 m
        A.scopeStyle=style
        local mil=style=="mil" for _,f in ipairs(A.scopeMil) do f.Visible=mil end A.scopeX.Visible=mil A.scopeY.Visible=mil
        for k,g in ipairs(A.chev) do g.Visible=style=="pso" or style=="acog" and k==1 g.Position=UDim2.new(.5,0,.5,(k-1)*(A.h or 400)*.045) for _,l in ipairs(g:GetChildren()) do l.BackgroundColor3=rgb(style=="acog" and 0xFF2A1E or 0x0A0A0A) end end
    end
    if scope then put(scope,"Visible",on) end
end
-- ---------------------------------------------------------------- layout: one rule for phone, tablet, portrait and monitor
function A.layout()
    local w,h=gui.AbsoluteSize.X,gui.AbsoluteSize.Y
    if w<2 or A.view then local v=A.view and A.view() or camera().ViewportSize w,h=v.X,v.Y end -- A.view: the test sets the screen
    if w<2 or h<2 then return end
    local touch=A.mode=="touch"
    local key=w.."x"..h..tostring(touch)..tostring(set.left)
    if A.laid==key then return end
    A.laid,A.w,A.h=key,w,h
    local tall=h>w*1.15
    local s=clamp(min(h/(tall and 760 or 390),w/(tall and 390 or 760)),.8,1.3)
    if not touch then s=clamp(h/720,.85,1.3) end
    A.scaleNow=s
    local lift=touch and not tall and h>600 and 46 or 0
    A.rect={}
    local function at(name,fromRight,fromBottom)
        local p=pads[name] local x,y=w-fromRight*s,h-(fromBottom*s+lift)
        p.b.Position=UDim2.fromOffset(floor(x+.5),floor(y+.5)) p.b.Size=UDim2.fromOffset(p.d*s,p.d*s) A.rect[name]={x=x,y=y,r=p.d*s/2+5}
        for _,k in ipairs(p.b:GetChildren()) do if k:IsA("GuiObject") and not k:FindFirstChildOfClass("UIScale") then local z=Instance.new("UIScale") z.Parent=k end end
        for _,k in ipairs(p.b:GetChildren()) do local z=k:IsA("GuiObject") and k:FindFirstChildOfClass("UIScale") if z then z.Scale=k==crouchIcon and 1 or s if k~=crouchIcon then local q=k:GetAttribute("At") if not q then q=V2(k.Position.X.Offset,k.Position.Y.Offset) k:SetAttribute("At",q) end k.Position=UDim2.new(.5,q.X*s,.5,q.Y*s) end end end
    end
    at("fire",112,106) at("aim",42,152) at("crouch",196,46) at("reload",196,112) if tall then at("view",196,161) else at("view",42,214) end
    A.jump={x=w-44*s,y=h-(60*s+lift),d=62*s} A.jumpDone=nil
    local inset=0 pcall(function() inset=game:GetService("GuiService"):GetGuiInset().Y end) if type(inset)~="number" then inset=0 end
    A.inset=inset
    do local p=pads.left local d=p.d*s local x,y
        if h>600 then x,y=74*s,h-335*s else x,y=184,inset+100 end
        p.b.Position=UDim2.fromOffset(x,y) p.b.Size=UDim2.fromOffset(d,d) p.wanted=set.left==1 and not tall
        for _,k in ipairs(p.b:GetChildren()) do if k:IsA("GuiObject") then local q=k:GetAttribute("At") or V2(k.Position.X.Offset,k.Position.Y.Offset) k:SetAttribute("At",q) k.Position=UDim2.new(.5,q.X*s,.5,q.Y*s) end end
        A.rect.left={x=x,y=y,r=d/2+4} end
    local cs=A.cardScale if not cs then cs=Instance.new("UIScale") cs.Parent=card A.cardScale=cs A.vitalScale=Instance.new("UIScale") A.vitalScale.Parent=vital end
    cs.Scale=s A.vitalScale.Scale=s
    local cx,cy
    if not touch then cx,cy=w-18*s,h-16*s vital.Position=UDim2.fromOffset(w/2,h-16*s)
    elseif tall then cx,cy=w-10,h-(196*s) vital.Position=UDim2.fromOffset(12+88*s,cy-10*s)
    else cx,cy=w-232*s,h-6-lift*.4 vital.Position=UDim2.fromOffset(cx-190*s-12*s-88*s,h-6-lift*.4-10*s) end
    card.Position=UDim2.fromOffset(floor(cx),floor(cy)) A.rect.card={x=cx-95*s,y=cy-27*s,w=190*s,h=54*s}
    starRow.Position=UDim2.fromOffset(w-12,touch and h<600 and 8 or 12)
    local top=(tall and inset+182 or h<600 and 38 or 60)
    goal.Position=UDim2.fromOffset(w/2,top) goal:SetAttribute("Home",goal.Position) banner.Position=UDim2.fromOffset(w/2,top+46)
    cross.Position=UDim2.fromScale(.5,.5)
    if scope then
        local d=min(w,h)*.9
        A.scopeEye.Size=UDim2.fromOffset(d,d) A.scopeEdge.Thickness=math.ceil(d*.22)+4 A.scopeThin.Size=UDim2.fromOffset(d-4,d-4)
        local sx,sy=(w-d)/2,(h-d)/2
        for i,q in ipairs({{0,0,sx,h},{w-sx,0,sx,h},{0,0,w,sy},{0,h-sy,w,sy}}) do local f=A.scope[i] f.Position=UDim2.fromOffset(q[1],q[2]) f.Size=UDim2.fromOffset(q[3],q[4]) end
        A.scopeX.Size=UDim2.fromOffset(d,1.5) A.scopeY.Size=UDim2.fromOffset(1.5,d)
        for i,f in ipairs(A.scopeMil) do local k=((i-1)%4) local o=(k<2 and k-2 or k-1)*d*.09 f.Position=UDim2.new(.5,i<5 and o or 0,.5,i<5 and 0 or o) end
    end
end
gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(function() A.layout() end)
-- the jump button of Roblox stays (it is wired to the character); it only gets the look and the place of this family
local function jumpSkin()
    local b=player:FindFirstChild("PlayerGui") b=b and b:FindFirstChild("TouchGui") b=b and b:FindFirstChild("TouchControlFrame") b=b and b:FindFirstChild("JumpButton")
    if not b or not A.jump then return end
    local j=A.jump
    if not b:FindFirstChild("NYDSkin") then
        b.ImageTransparency=1
        local f=frame(b,0,0,0,0,P.dark,.45,999) f.Name="NYDSkin" f.Size=UDim2.fromScale(1,1) edge(f,P.fg,2,.55)
        for i=0,1 do for q=-1,1,2 do bar(f,q*5.4,-4+i*9,15,3.2,q*35) end end
    end
    -- its parent starts under the top bar, this layout at the top of the screen
    local o=b.Parent.AbsolutePosition-gui.AbsolutePosition
    b.AnchorPoint=V2(0,0) b.Size=UDim2.fromOffset(j.d,j.d) b.Position=UDim2.fromOffset(j.x-j.d/2-o.X,j.y-j.d/2-o.Y)
end
-- ---------------------------------------------------------------- icons: the real tool, white, seen from the side
local icons=setmetatable({},{__mode="k"})
local function icon(t)
    local v=icons[t]
    if v then return v end
    v=Instance.new("ViewportFrame") v.BackgroundTransparency=1 v.Size=UDim2.fromScale(1,1) v.Ambient=Color3.fromRGB(176,182,190) v.LightColor=Color3.new(1,1,1) v.LightDirection=V3(-1,-1.4,-.4) v.Name="Icon"
    local h=t:FindFirstChild("Handle")
    if not h then return v end
    local lo,hi=V3(1e3,1e3,1e3),V3(-1e3,-1e3,-1e3)
    for _,p in ipairs(t:GetDescendants()) do
        if p:IsA("BasePart") and p.Transparency<.9 then
            local q=p:Clone() q:ClearAllChildren()
            pcall(function() if q:IsA("MeshPart") then q.TextureID="" end end)
            for _,m in ipairs(p:GetChildren()) do if m:IsA("SpecialMesh") then local n=m:Clone() n.TextureId="" n.Parent=q end end
            q.Anchored=true q.Color=Color3.fromRGB(238,242,247) q.Material=Enum.Material.SmoothPlastic q.Transparency=0 q.Reflectance=0
            local cf=h.CFrame:ToObjectSpace(p.CFrame) q.CFrame=cf q.Parent=v
            local e=q.Size/2 local x,y,z=cf.XVector,cf.YVector,cf.ZVector
            local ext=V3(abs(x.X)*e.X+abs(y.X)*e.Y+abs(z.X)*e.Z,abs(x.Y)*e.X+abs(y.Y)*e.Y+abs(z.Y)*e.Z,abs(x.Z)*e.X+abs(y.Z)*e.Y+abs(z.Z)*e.Z)
            lo=lo:Min(cf.Position-ext) hi=hi:Max(cf.Position+ext)
        end
    end
    if hi.X<lo.X then return v end
    local c0=(lo+hi)/2 local z,y=hi.Z-lo.Z,hi.Y-lo.Y
    local cam=Instance.new("Camera") cam.FieldOfView=10
    local dist=max(y,z*29/84)*.5/math.tan(math.rad(5))*1.04+(hi.X-lo.X)
    cam.CFrame=CFrame.lookAt(c0+V3(dist,0,0),c0) cam.Parent=v v.CurrentCamera=cam
    icons[t]=v
    return v
end
A.icon=icon
-- ---------------------------------------------------------------- the weapon strip: hold the card (or B): slide and let go, or tap
function A.closeStrip() if A.strip then A.strip.f:Destroy() A.strip=nil street.mouseFire=false end end
street.hidePicker=A.closeStrip
function A.openStrip()
    if A.strip then A.closeStrip() return end
    if closed() then return end
    A.layout()
    local own_={false} local list=A.arsenal()
    for _,k in ipairs(Arms.ORDER) do if list[k] then own_[#own_+1]=k end end
    local s=A.scaleNow local w,h=A.w,A.h
    local tw,th,gap=104*s,54*s,6*s
    local cols=clamp(floor((w-24*s)/(tw+gap)),2,min(7,#own_)) local rows=math.ceil(#own_/cols)
    local room=h-(h<600 and 52 or 120) while rows*(th+gap)>room and cols<floor((w-16)/(tw*.8+gap)) do cols+=1 rows=math.ceil(#own_/cols) tw=min(tw,(w-16)/cols-gap) end
    if rows*(th+gap)>room then th=room/rows-gap end
    local W,H=cols*(tw+gap)+gap,rows*(th+gap)+gap
    local f=frame(base,(w-W)/2,clamp((h-H)/2-10*s,h<600 and 40 or 60,1e4),W,H,P.dark,.2,14) f.ZIndex=20 f.Active=true edge(f,P.fg,1.5,.85) f.Name="Strip"
    local x0,y0=f.Position.X.Offset,f.Position.Y.Offset
    local held=A.held() local now=held and held:GetAttribute("Kind") or false
    local tiles={}
    for i,k in ipairs(own_) do
        local x,y=gap+((i-1)%cols)*(tw+gap),gap+floor((i-1)/cols)*(th+gap)
        local t=k and list[k]
        local b=frame(f,x,y,tw,th,k==now and 0x4A3823 or P.panel,.1,9,"TextButton") b.Text="" b.AutoButtonColor=false b.ZIndex=21 local e=edge(b,k==now and P.amber or P.fg,1.5,k==now and .2 or .85)
        local n=text(b,7*s,th-17*s,tw-12*s,14*s,k and t:GetAttribute("Title") or "УБРАТЬ ОРУЖИЕ",max(8,floor(9.5*s)),k==now and P.amber or P.sub) n.TextTruncate=Enum.TextTruncate.AtEnd n.ZIndex=22
        if t then
            local v=icon(t):Clone() v.Size=UDim2.fromOffset(tw*.6,th-20*s) v.Position=UDim2.fromOffset(6*s,4*s) v.ZIndex=22 v.Parent=b
            if not t:GetAttribute("Melee") then local a=text(b,0,4*s,tw-7*s,16*s,tostring((t:GetAttribute("Rounds") or 0)+(t:GetAttribute("Stock") or 0)),max(9,floor(13*s)),(t:GetAttribute("Rounds") or 0)+(t:GetAttribute("Stock") or 0)>0 and P.fg or P.red,RIGHT,true) a.ZIndex=22 end
        end
        tiles[i]={kind=k,x=x0+x,y=y0+y,w=tw,h=th,b=b,e=e,on=k==now}
        b.Activated:Connect(function() if A.mode~="touch" then A.equip(k or nil) A.closeStrip() end end)
    end
    A.strip={f=f,tiles=tiles} street.firing=false street.mouseFire=false street.aiming=false
end
local function tileAt(p)
    if not A.strip then return end
    for _,t in ipairs(A.strip.tiles) do if p.X>=t.x and p.X<=t.x+t.w and p.Y>=t.y and p.Y<=t.y+t.h then return t end end
end
-- ===================================================================== shooting
local function magOf(t)
    local n=t:GetAttribute("Rounds") or 0
    if S.shown and os.clock()-S.shownAt<.4 then return min(n,S.shown) end
    S.shown=nil
    return n
end
function A.reload()
    local t=A.held()
    if not t or closed() or t:GetAttribute("Melee") or t:GetAttribute("LoadingUntil") then return end
    if (t:GetAttribute("Stock") or 0)<=0 then if os.clock()>(A.dryAt or 0) then A.dryAt=os.clock()+1.4 A.say("НЕТ ПАТРОНОВ",nil,1.3) end return end
    if (t:GetAttribute("Rounds") or 0)>=(t:GetAttribute("Mag") or 0) then return end
    if os.clock()<(street.reloadAt or 0) then return end
    street.reloadAt=os.clock()+.33 remote:FireServer("reload",nil,nil,nil,t)
end
-- What the crosshair points at. The ray starts level with the character, so a wall behind the shoulder never stops it.
local function aimRay(range)
    local ch,hrp=character()
    local view=camera().CFrame
    local look=view.LookVector
    local from=view.Position+look*max(0,(hrp.Position-view.Position):Dot(look)+.4)
    local q=A.aimParams if not q then q=RaycastParams.new() q.FilterType=Enum.RaycastFilterType.Exclude A.aimParams=q end
    if A.aimFor~=ch or A.aimCar~=(G.ride and G.ride.body) then A.aimFor=ch A.aimCar=G.ride and G.ride.body q.FilterDescendantsInstances={ch,ny,bag,workspace:FindFirstChild("NYDBoom") or bag,A.aimCar or bag} end -- R84: not the car one sits in
    local hit=workspace:Raycast(from,look*range,q)
    return hit and hit.Position or from+look*range,hit,from,look
end
A.aimRay=aimRay
local function humanOf(part)
    local m=part and part:FindFirstAncestorOfClass("Model")
    local h=m and m:FindFirstChildOfClass("Humanoid")
    if not h and m and m.Parent and m.Parent:IsA("Model") then m=m.Parent h=m:FindFirstChildOfClass("Humanoid") end
    return h and m,h
end
local MELEE={}
function A.meleeTarget(range)
    local _,hrp=character()
    if not hrp then return end
    local look=camera().CFrame.LookVector look=V3(look.X,0,look.Z).Unit
    local best,bd
    for _,m in ipairs(A.enemies or MELEE) do
        local r=m:FindFirstChild("HumanoidRootPart") local h=m:FindFirstChildOfClass("Humanoid")
        if r and h and h.Health>0 then
            local d=r.Position-hrp.Position local flat=V3(d.X,0,d.Z)
            if flat.Magnitude<range and abs(d.Y)<6 and flat.Magnitude>.1 and look:Dot(flat.Unit)>.5 and (not bd or flat.Magnitude<bd) then best,bd=r,flat.Magnitude end
        end
    end
    return best,bd
end
function A.fire()
    if closed() or A.strip then return false end
    local t=A.held()
    if not t or clockS()<(t:GetAttribute("LockUntil") or 0) then return false end
    local ch,hrp,hum=character()
    if not hrp or not hum or hum.Health<=0 then return false end
    local now=os.clock()
    if t:GetAttribute("LoadingUntil") and not t:GetAttribute("Shells") then return false end
    -- R75: the next shot is due from the last DUE time, not from the frame in which that shot happened to be fired. Counting
    -- from the frame lost up to a thirtieth of a second a shot: on a tablet every automatic fired ten a second, whatever its rate.
    local rate=t:GetAttribute("Rate") or .2
    local due=S.dueTool==t and S.dueShot==street.shotAt and S.due or street.shotAt+rate
    if now<due-.002 then return false end
    if S.sprint then S.sprint=false S.noSprint=now+.5 S.raise=max(S.raise,now+.13) end
    if now<S.raise and street.shotAt~=0 then return false end
    local kind=t:GetAttribute("Kind")
    if t:GetAttribute("Melee") then
        street.shotAt=now street.swing=now
        if kind~="chainsaw" then oneShot(132176641904643,hrp.Position,.9,.95+math.random()*.1,180)
        elseif now>(street.sawAt or 0) then street.sawAt=now+.85 oneShot(133850299035625,hrp.Position,1.2,1,220) end
        if kind=="chainsaw" then local f=camera().CFrame.LookVector f=V3(f.X,0,f.Z) if f.Magnitude>.01 then G.safe("saw",A.saw,hrp,f.Unit,rate) end end
        -- a short step to the nearest target in front, and the body turns to it
        local range=t:GetAttribute("Range") or 6
        local r,d=A.meleeTarget(range+5)
        local look=camera().CFrame.LookVector
        if r then
            look=(r.Position-hrp.Position).Unit
            if d>3.6 and kind~="chainsaw" and not hrp.Anchored then hrp.AssemblyLinearVelocity=V3(look.X,0,look.Z).Unit*min(38,(d-3)*9)+V3(0,hrp.AssemblyLinearVelocity.Y,0) end
        end
        remote:FireServer("fire",hrp.Position,look,false,t)
        return true
    end
    if magOf(t)<=0 then
        if now>(A.clickAt or 0) then A.clickAt=now+.3 own(CLICK,.7,1.2) end
        A.reload() return false
    end
    street.shotAt=now S.due=(now-due<.07 and due or now)+rate S.dueTool=t S.dueShot=now
    local arc=t:GetAttribute("Arc")
    local muzzle=t:FindFirstChild("Muzzle",true)
    local origin=muzzle and muzzle.WorldPosition or hrp.Position+V3(0,1.5,0)
    if S.fp then origin=camera().CFrame.Position end -- first person: the shot leaves along the line of sight
    if (origin-hrp.Position).Magnitude>9.5 then origin=hrp.Position+V3(0,1.45,0) end
    local range=t:GetAttribute("Range") or 420
    local target,hit=aimRay(range)
    -- a muzzle that pokes through a wall or a counter: the shot starts at the eye, as on the server, and still goes to the crosshair
    local eye=hrp.Position+V3(0,1.45,0) if workspace:Raycast(eye,origin-eye,A.aimParams) then origin=eye end
    local dir=target-origin
    if dir.Magnitude<2.5 or dir.Unit:Dot(camera().CFrame.LookVector)<.2 then dir=camera().CFrame.LookVector end
    dir=dir.Unit
    -- where on the target the crosshair was: the server moves the shot to where the target stands on its side by now
    local m,h=nil,nil if hit then m,h=humanOf(hit.Instance) end
    local root_=m and m:FindFirstChild("HumanoidRootPart")
    if hit and G.firstNight and G.firstNight.stage and G.firstNight.shot(hit.Instance,dir,t) then root_=nil h=nil end -- R139: the people of the first night live on this device only
    if hit and G.caper and G.caper.crew.folder and G.caper.crew.shot(hit.Instance,dir,t) then root_=nil h=nil end -- R163
    if h and h.Health>0 and root_ and not Players:GetPlayerFromCharacter(m) then remote:FireServer("fire",origin,dir,S.ads>.6,t,root_,hit.Position-root_.Position,S.crouch)
    else remote:FireServer("fire",origin,dir,S.ads>.6,t,nil,nil,S.crouch) end
    S.shown=max(0,magOf(t)-1) S.shownAt=now
    -- everything one sees and hears of one's own shot happens at once, without waiting for the server
    local shown=S.fp and A.vmMuzzle or muzzle and muzzle.WorldPosition or origin
    if arc then report(kind,origin) if kind=="rocket" and G.boom then G.boom.backblast(CFrame.lookAt(shown,shown+dir)) end end
    if not Arms.NET[kind] and not arc then
        report(kind,origin,t:GetAttribute("Suppressed"))
        if S.scoped then else streak(shown,target) end
        local n=t:GetAttribute("Pellets") or 1
        if n>1 and G.quality>1 then for i=1,4 do local k=t:GetAttribute("Spread") or .05 streak(shown,origin+(dir+V3(math.random()-.5,math.random()-.5,math.random()-.5)*k*2)*min(60,range)) end end
    end
    if not Arms.THROWN[kind] and not t:GetAttribute("Dark") and not S.scoped then muzzleFlash(shown,arc or (t:GetAttribute("Pellets") or 1)>1 or range>800) end
    if G.effects and G.quality>1 and not arc and not Arms.NET[kind] and kind~="snub" and not S.scoped and fam(kind)~="polar" then
        local s=shells.take() local right=camera().CFrame.RightVector
        s.t=now+1.3 s.hop=nil s.floor=hrp.Position.Y-(hum.HipHeight+hrp.Size.Y/2)+.05 s.v=right*(7+math.random()*4)+V3(0,9+math.random()*4,0) s.p.CFrame=CF((t:FindFirstChild("Handle") or hrp).Position+right*.2)
        if math.random()<.35 then oneShot(CASING[math.random(2)],hrp.Position-V3(0,2.5,0),.16,1.1,40) end
    end
    if now-(S.lastShot or 0)>(t:GetAttribute("Rate") or .2)*2+.12 then S.burst=0 end
    S.burst+=1 S.lastShot=now
    local up,side=Arms.recoil((t:GetAttribute("Kick") or .018)*(S.crouch and (t:GetAttribute("Rest") or .8) or 1)*(1-.2*S.ads),S.burst)
    local cap=(t:GetAttribute("Auto") and .085 or .13)
    S.pr=min(cap,S.pr+up) S.yr=clamp(S.yr+side,-cap*.5,cap*.5) S.kick=min(1,S.kick+.7) S.bloom=Arms.bloom(S.bloom,0,1)
    if G.shake then S.fovKick=min(3,S.fovKick+(t:GetAttribute("Kick") or .018)*45) end
    return true
end
street.fire=A.fire
-- R67: an officer fires from the window of his moving patrol car
function street.windowShot(from,to,kind,dust) report(kind or "pistol",from) muzzleFlash(from) streak(from,to) if dust then impact(to) end end
-- ===================================================================== what the server says about shots
-- R102: the net flies out of the gun, opens on the way and falls on the target (the server lays the one that stays) or on the ground
A.nets={}
function A.net(uid,origin,at,struck)
    local mine=uid==player.UserId local d=at-origin
    oneShot(SHOT.taser,origin,1.5,.62,220) oneShot(9116357355,origin,.8,.7,160)
    if d.Magnitude<.5 then return end
    if mine then -- the people of the street are known only here
        local q=A.crowdParams if not q then q=RaycastParams.new() q.FilterType=Enum.RaycastFilterType.Include q.FilterDescendantsInstances={ny} A.crowdParams=q end
        local ped=workspace:Raycast(origin,d,q) local pm,ph if ped then pm,ph=humanOf(ped.Instance) end
        if pm and ph then at=ped.Position d=at-origin struck=false task.delay(d.Magnitude/150,function() pcall(Peds.hit,pm,d.Unit*9+V3(0,5,0)) end) A.hitMark(1) elseif struck then A.hitMark(1) end
    end
    local list=Guns and Guns.net(CF(origin),bag) or {} if #list==0 then return end
    local parts={} for i,p in ipairs(list) do parts[i]={p=p,size=p.Size,rel=CF(origin):ToObjectSpace(p.CFrame)} end
    A.nets[#A.nets+1]={t=0,from=origin,to=at,d=d.Unit,time=max(.08,d.Magnitude/150),parts=parts,keep=struck and struck~=0}
end
function A.netTick(dt)
    for i=#A.nets,1,-1 do
        local n=A.nets[i] n.t+=dt
        local u=min(1,n.t/n.time) local gone=false
        local flat=0 if n.t>n.time then if n.keep then gone=true else flat=min(1,(n.t-n.time)/.3) gone=n.t>n.time+2.2 end end
        if not gone and not n.floor and flat>0 then local r=workspace:Raycast(n.to-n.d*.6+V3(0,1,0),V3(0,-14,0),A.aimParams) n.floor=r and r.Position.Y or n.to.Y-2.6 end
        local s=.12+.88*u*u
        local at=n.from:Lerp(n.to,u)-V3(0,1.6*s,0) if flat>0 then at=V3(at.X,at.Y+(n.floor-at.Y)*flat,at.Z) end
        -- while it flies its opening looks forward; on the ground it lies flat
        local fly=CFrame.lookAt(at,at+n.d)*CA(-pi/2*(1-flat)*.8,0,0) local low=1-.93*flat
        for _,q in ipairs(n.parts) do
            if gone then q.p:Destroy() else
                q.p.Size=V3(q.size.X*s,max(.05,q.size.Y*s*low),q.size.Z*s) local r=q.rel.Position*s
                q.p.CFrame=fly*CF(r.X,r.Y*low,r.Z)*q.rel.Rotation if flat>=1 then q.p.Transparency=clamp((n.t-n.time-1.5)/.7,0,1) end
            end
        end
        if gone then table.remove(A.nets,i) end
    end
end
-- the chain saw: sparks fly from the car in front of it, the lock of a parked one gives way
function A.saw(hrp,look,dt)
    local q=A.aimParams if not q then return end
    local hit for _,y in ipairs({-.4,-1.4,.7}) do hit=workspace:Raycast(hrp.Position+V3(0,y,0),look*7.6,q) if hit and hit.Instance:FindFirstAncestorOfClass("Model") then break end end
    if not hit then return end
    impact(hit.Position,hit.Normal,hit.Instance)
    oneShot(STRIKE.metal[math.random(#STRIKE.metal)],hit.Position,.4,1.3+math.random()*.3,160)
    if (street.sawT or 0)>os.clock() then return end street.sawT=os.clock()+.2
    local obj=hit.Instance:FindFirstAncestorOfClass("Model") while obj and obj.Parent and obj.Parent:IsA("Model") and obj.Parent~=ny do obj=obj.Parent end
    local open,parked=nil,nil if flow.sawn and obj then open,parked=flow:sawn(obj,.2) end
    if parked then
        if open and open.toldOf~=obj then open.toldOf=obj if G.trafficDoor then pcall(G.trafficDoor,obj,"L",.55) end if flow.onSawn then flow.onSawn(open,obj) end end
        return
    end
    street.cars_(hit,look,.5)
end
function A.hitMark(kind) -- 1 hit, 2 head, 3 kill, 4 kill by a head shot
    kind=kind==true and 1 or tonumber(kind) or 0
    if kind<=0 then return end
    if S.markKind and os.clock()<S.marker and kind<S.markKind then return end
    S.markKind=kind S.marker=os.clock()+(kind>=3 and .42 or .2) S.markFrom=os.clock() S.marks=(S.marks or 0)+1
    street.hitFlash=S.marker
    local id="rbxasset://sounds/clickfast.wav"
    if kind==2 or kind==4 then own("rbxasset://sounds/electronicpingshort.wav",.5,2.1) end
    own(id,kind>=3 and .9 or .5,kind>=3 and .75 or 1.35)
end
-- a bullet in a car of this device: a street car or one of the police. Returns: was it the end of it, where the bullet came out
function A.onCar(part,pos,normal,d,harm)
    local handled,boom,who,_,out=flow:shot(part,pos,harm,d,normal)
    if not handled then
        for _,cop in ipairs(A.patrols()) do
            if cop.model and part:IsDescendantOf(cop.model) then
                cop.guns=cop.guns or {hp=20}
                boom,_,out=G.carShot(cop.model,part,pos,cop.guns,harm,d,normal)
                if boom then A.killCop(cop) remote:FireServer("copcar") end
                break
            end
        end
    end
    return boom or who~=nil,out
end
-- every police car of this device, those of a road block too
function A.patrols()
    local list=street.block and street.block() if not list then return street.cops end
    local all=table.clone(street.cops) for _,b in ipairs(list.cars) do all[#all+1]=b.cop end return all
end
-- Only traffic and pedestrians are decided on the device. Spread, walls and hits on people of the server come from the server.
function street.confirm(origin,hitPos,hit,extra,quiet,params,kind,mine,harm)
    local delta=hitPos-origin
    if delta.Magnitude<.01 then return end
    local d=delta.Unit
    local own_=workspace:Raycast(origin,delta+d*.025,params)
    -- pedestrians live among the scenery, which the first ray leaves out
    local q=A.crowdParams if not q then q=RaycastParams.new() q.FilterType=Enum.RaycastFilterType.Include q.FilterDescendantsInstances={ny} A.crowdParams=q end
    local ped=workspace:Raycast(origin,own_ and own_.Position-origin or delta,q)
    local pm,ph if ped then pm,ph=humanOf(ped.Instance) end
    if pm and ph then own_=ped else ped=nil end
    local at,normal,part=own_ and own_.Position or hitPos,own_ and own_.Normal,own_ and own_.Instance
    if mine then if not extra or math.random()<.35 then strike(hit or own_~=nil,at,normal,part) end
    else if not extra then report(kind,origin,quiet) end streak(origin,at,function() strike((hit or own_~=nil) and not extra,at,normal,part) end) end
    if ped then
        local ok,done=pcall(Peds.hit,pm,d*38+V3(0,9,0))
        if ok and done then A.hitMark(1) end -- R102: he falls, gets up and runs
        return
    end
    street.cars_(own_,d,harm)
end
-- Cars take bullets too: glass breaks and enough hits set them on fire. Returns the model that was hit
function street.cars_(own_,d,harm)
    if own_ and own_.Instance then
        -- R98: my own car at the kerb. People bump into its hull, a box a little bigger than the body: the bullet stopped there, its hole
        -- hung in the air and the car stayed whole. Now it goes on into the body like in any other car (the server counts the harm).
        if own_.Instance.Name=="CarHull" and own_.Instance:GetAttribute("OwnCar") then
            local cf=c.ownFrame and c.ownFrame()
            if cf then remote:FireServer("carhit",player.UserId,own_.Position,(cf:PointToObjectSpace(own_.Position)-V3(0,2,0))/V3(3.75,2.3,8),cf:VectorToObjectSpace(d)) A.hitMark(1) end
            return
        end
        for uid,a in pairs(flow.remote or {}) do
            if a.obj and not a.boomed and own_.Instance:IsDescendantOf(a.obj) then
                -- R80: the car of another player: his glass cracks and falls out, tyres burst, holes stay (module Traffic: markRemote)
                local cf=a.obj:GetPivot()
                local q=(cf:PointToObjectSpace(own_.Position)-V3(0,2,0))/V3(3.75,2.3,8)
                remote:FireServer("carhit",uid,own_.Position,q,cf:VectorToObjectSpace(d))
                local _,_,out=flow:markRemote(a,own_.Instance,own_.Position,d,own_.Normal,harm)
                A.hitMark(1)
                if out then streak(out,out+d*40,function() end) end
                return
            end
        end
        if G.ride and G.ride.shot(own_.Instance,own_.Position,harm,d,own_.Normal) then A.hitMark(1) return end -- R84: the street of my driver
        local over,out=A.onCar(own_.Instance,own_.Position,own_.Normal,d,harm)
        if over then A.hitMark(3) end
        if out then -- R75: the bullet goes on behind the car
            local q2=RaycastParams.new() q2.FilterDescendantsInstances={player.Character or bag,bag}
            local on=workspace:Raycast(out+d*.4,d*70,q2)
            streak(out,on and on.Position or out+d*70,function() if on then strike(true,on.Position,on.Normal,on.Instance) end end)
        end
    end
end
-- R59: street cars, police cars and pedestrians live on this device only, so every device lets a blast act on its own ones.
-- A car that blows up sets off its neighbours a moment later.
-- R134: a car has burst in the air: whoever it belongs to lets it go
function G.vanished(obj)
    if flow:vanished(obj) then return end
    for _,cop in ipairs(street.cops or {}) do if cop.model==obj then cop.lost=true obj:PivotTo(CF(0,-380,0)) return end end
    local block=street.block and street.block()
    if block then for i,b in ipairs(block.cars) do if b.cop and b.cop.model==obj then table.remove(block.cars,i) b.cop.model=nil obj:Destroy() return end end end
    if G.ride and G.ride.vanished and G.ride.vanished(obj) then return end
    obj:PivotTo(CF(0,-380,0))
end
function A.killCop(cop) cop.dead=true cop.parked=true if cop.v then cop.v.speed=0 end if cop.siren then cop.siren:Stop() end end
local function wave(origin,radius,force,mine,depth,soft)
    local params=RaycastParams.new() params.FilterType=Enum.RaycastFilterType.Exclude params.FilterDescendantsInstances={player.Character or bag,ny,bag,workspace:FindFirstChild("NYDBoom") or bag}
    local kills=0
    local function hit(obj,state,kill,push)
        local delta=obj:GetPivot().Position+V3(0,1.8,0)-origin
        local d=delta.Magnitude
        if d>radius+5 then return end
        local wall=workspace:Raycast(origin,delta,params)
        if wall and not wall.Instance:IsDescendantOf(obj) and wall.Instance.Anchored and not wall.Instance:FindFirstAncestorOfClass("Model") then return end
        local near=1-clamp((d-5)/radius,0,1)
        if state.burnt then if near>.35 and G.boom then G.boom.throw(obj,{seed=math.random(),power=.55+.5*near}) end return end
        state.hp=(state.hp or 16)-force*near
        if state.hp<=0 then
            state.burnt=true kills+=1 kill() if mine==true and G.tally then G.tally("boom") end
            G.explodeCar(obj,{power=.8+.45*near,quiet=depth>0})
            local at=obj:GetPivot().Position+V3(0,2,0)
            if depth<4 then task.delay(.3+math.random()*.35,wave,at,9,15,mine,depth+1) end
        elseif near>.2 and not soft then pcall(G.wreckTraffic,obj,{near*.6,near*.6,near*.5,near*.5,near*.6,near*.6},delta.Unit*18*near,near*.8,origin) end
    end
    for _,a in ipairs(flow.cars) do if a.obj and not a.racer then a.guns=a.guns or {hp=a.cash and 1e9 or nil} if a.cash and (a.obj:GetPivot().Position-origin).Magnitude<radius+8 then a.cash.hit=true end hit(a.obj,a.guns,function() a.wreck=true a.wreckUntil=flow.time+40 a.velocity=0 a.free=nil if flow.bail then flow:bail(a) end end) end end
    for _,cop in ipairs(A.patrols()) do if cop.model and cop.model.Parent then cop.guns=cop.guns or {hp=20} hit(cop.model,cop.guns,function() A.killCop(cop) if mine then remote:FireServer("copcar") if G.tally then G.tally("cops") end end end) end end
    if mine==true and depth==0 and G.ride then G.ride.wave(origin,radius,force) end
    for _,m in ipairs(Peds.near and Peds.near(origin,radius+2) or {}) do
        local r=m.PrimaryPart
        if r then
            local d=r.Position-origin local far=d.Magnitude
            local block=workspace:Raycast(origin,d,params)
            if not block or (block.Position-r.Position).Magnitude<4 then
                local push=(d.Unit*(26+30*(1-far/(radius+2)))+V3(0,24*(1-far/(radius+2))+8,0))
                pcall(Peds.hit,m,push)
            end
        end
    end
    if mine==true and kills>0 then A.hitMark(3) end
end
A.wave=wave
G.wave=wave
local gone={} -- blasts this device has already shown
function A.landed(uid,origin,radius,id,kind)
    if typeof(origin)~="Vector3" then return end
    local f=id and A.air and A.air[id] if f then f.stop() A.air[id]=nil end
    if id and gone[id] then return end
    if id then gone[id]=true task.delay(8,function() gone[id]=nil end) end
    if (camera().CFrame.Position-origin).Magnitude>900 then return end
    if kind=="molotov" then -- R85: a bottle breaks and the street burns for eight seconds; a car that stands in it goes up after a while
        oneShot(STRIKE.glass[1],origin,1.8,.85,420) if G.boom then G.boom.pool(origin,radius or 9.5,8) end
        for i=0,4 do task.delay(.1+i*1.5,wave,origin,radius or 9.5,i==0 and 8 or 5,uid==player.UserId,1,true) end
        pcall(Peds.panic,"blast",origin,clockS()+9)
        return
    end
    if G.boom then G.boom.fire(origin,radius or 14) end
    wave(origin,radius or 14,kind=="rocket" and 70 or 36,uid==player.UserId,0)
    if G.shake then S.fovKick=min(5,S.fovKick+5*clamp(1-(camera().CFrame.Position-origin).Magnitude/90,0,1)) end
    pcall(Peds.panic,"blast",origin,clockS()+9)
end
-- A rocket or a grenade in the air. Everybody sees it fly; the device of the shooter also looks what it meets on the way
-- (cars and people of the street are known only here) and reports the place, which the server checks against the flight.
A.air={}
function A.fly(uid,id,kind,origin,v,drop)
    if typeof(origin)~="Vector3" or typeof(v)~="Vector3" then return end
    local mine=uid==player.UserId
    if not mine then report(kind,origin) end
    if not G.boom then return end
    local tail,stop=G.boom.trail(kind)
    local body
    if Guns then
        local list=Guns.pieces(game:GetService("ReplicatedStorage"):FindFirstChild("NYDAssets"),Arms.THROWN[kind] and kind or "rocket",{})
        if list and fam(kind)~="six" then
            local only={} local z=0 for _,q in ipairs(list) do if Arms.THROWN[kind] or q.group=="R" then only[#only+1]=q end end
            if not Arms.THROWN[kind] then for _,q in ipairs(only) do z=min(z,q.cf.Z) end for _,q in ipairs(only) do q.cf=CF(0,-.42,1.4)*q.cf end end
            body=Guns.spawn(only,bag)
        end
    end
    if not body then body={parts={ghost(V3(.42,.42,.8),rgb(0x6A7248),Enum.Material.SmoothPlastic,Enum.PartType.Ball)},rel={CF()},group={"B"},cf={CF()}} end
    local f={t=0,at=origin} A.air[id]=f
    function f.bend(at,way) -- R143: a rocket that follows: from here it goes that way
        if f.done then return end local lag=f.at-at if lag.Magnitude>60 then lag=V3() end
        origin,v,drop,f.t=at+lag*.5,way,0,0 f.at=origin
    end
    function f.stop() if f.done then return end f.done=true stop() Guns.drop(body) end
    local world=RaycastParams.new() world.FilterDescendantsInstances={player.Character or bag,ny,bag,workspace:FindFirstChild("NYDBoom") or bag}
    local crowd=RaycastParams.new() crowd.FilterType=Enum.RaycastFilterType.Include crowd.FilterDescendantsInstances={ny}
    function f.step(dt)
        if f.done then return end
        f.t+=dt
        local to=Arms.arc(origin,v,drop,f.t) local d=to-f.at
        if d.Magnitude>.01 then
            if mine then
                local hit=workspace:Raycast(f.at,d,world)
                local ped=workspace:Raycast(f.at,hit and hit.Position-f.at or d,crowd) if ped and not humanOf(ped.Instance) then ped=nil end
                hit=ped or hit
                if hit then
                    local at=hit.Position-d.Unit*.4
                    remote:FireServer("boom",id,at)
                    A.landed(uid,at,kind=="rocket" and 20 or kind=="six" and 13 or kind=="molotov" and 9.5 or 15,id,kind) f.stop() A.air[id]=nil return
                end
            end
            local cf=CFrame.lookAt(to,to+d) if Arms.THROWN[kind] then cf=CF(to)*CA(f.t*11,f.t*7,0) end
            tail.CFrame=cf Guns.put(body,cf*(kind=="rocket" and CA(0,0,f.t*9) or CF()))
        end
        f.at=to
        if f.t>7 or to.Y<-60 then f.stop() A.air[id]=nil end
    end
end
-- the car of a player goes up, seen by everybody
function A.carBoom(uid,at,yaw)
    if typeof(at)~="Vector3" then return end
    if uid==player.UserId then if G.ownBoom then G.ownBoom(at) end
    else
        local a=flow.remote and flow.remote[uid]
        if a and a.obj then a.boomed=flow.time G.explodeCar(a.obj,{power=1.1})
        elseif G.boom then G.boom.car(nil,{at=CF(at)*CA(0,-(yaw or 0),0)}) end
    end
    task.delay(.25,wave,at+V3(0,2,0),9,15,false,1)
end
if remote then remote.OnClientEvent:Connect(function(op,uid,origin,hitPos,hit,struck,far_)
    if op=="blast" then A.landed(uid,origin,hitPos,hit,struck)
    elseif op=="carmark" then -- somebody else's bullet in the car of a player who is not me
        local a=flow.remote and flow.remote[uid]
        if a and a.obj and a.obj.Parent and not a.boomed and typeof(origin)=="Vector3" and typeof(hitPos)=="Vector3" then flow:markFrom(a,origin,hitPos) end
    elseif op=="fly" then A.fly(uid,origin,hitPos,hit,struck,far_)
    elseif op=="bend" then local f=A.air[origin] if f and f.bend and typeof(hitPos)=="Vector3" and typeof(hit)=="Vector3" then f.bend(hitPos,hit) end
    elseif op=="carboom" then A.carBoom(uid,origin,hitPos)
    elseif op=="mark" then A.hitMark(uid)
    elseif op=="catalog" then if G.openCatalog then G.openCatalog() end
    elseif op=="melee" and type(uid)=="number" and typeof(origin)=="Vector3" then
        impact(origin+V3(0,1.5,0)) oneShot(109316755832781,origin,1,.92+math.random()*.12,160)
        if uid==player.UserId then A.hitMark(hitPos==true and 3 or 1) if G.shake then S.fovKick=2 end end
    elseif op=="taser" and typeof(origin)=="Vector3" and typeof(hitPos)=="Vector3" then A.net(uid,origin,hitPos,struck)
    elseif op=="volley" and typeof(origin)=="Vector3" and type(hitPos)=="table" then
        local mine=uid==player.UserId
        local shift=not mine and G.ride and G.ride.shift(uid,origin) or nil -- R84: somebody shoots out of a car
        if shift then origin+=shift hitPos=table.clone(hitPos) for i,e in ipairs(hitPos) do hitPos[i]={e[1]+shift,e[2],e[3],e[4]} end end
        local dist=(camera().CFrame.Position-origin).Magnitude
        if not mine and dist>700 then return end
        local params if mine then params=RaycastParams.new() params.FilterDescendantsInstances=player.Character and {player.Character,ny,bag,G.ride and G.ride.body or bag} or {ny,bag} end
        local best=0
        for i,entry in ipairs(hitPos) do
            if mine and entry[5] and G.fight then G.fight.number(entry[1],entry[5],tonumber(entry[3]) or 1) elseif not mine and G.fight and (i==1 or i==4) then G.fight.passed(origin,entry[1],uid) end -- R146
            if mine then street.confirm(origin,entry[1],entry[2],i>1,hit,params,struck,true,entry[4]) best=max(best,entry[3]==true and 1 or tonumber(entry[3]) or 0)
            elseif i==1 or (G.quality>=3 and dist<170) then
                if i==1 then report(struck,origin,hit) if dist<260 then muzzleFlash(origin,false) end end
                local me=player.Character and player.Character:FindFirstChild("HumanoidRootPart") local close=me and (me.Position-entry[1]).Magnitude<14
                streak(origin,entry[1],function() if i==1 or close or math.random()<.3 then strike(entry[2],entry[1]) end end,close or dist<120)
            end
        end
        A.hitMark(best)
        pcall(Peds.panic,mine and "me" or "shot"..tostring(uid),origin,clockS()+8)
    end
end) end
-- ===================================================================== first person: the weapon and two hands in front of the camera
local vm
local GRIP=CFrame.fromMatrix(V3(),V3(0,1,0),V3(0,0,-1),V3(-1,0,0))
local function shelfOf() return game:GetService("ReplicatedStorage"):FindFirstChild("NYDAssets") end
function A.noHands() if vm then if vm.watchModel then vm.watchModel:Destroy() end Guns.drop(vm.r) vm=nil A.vmMuzzle=nil end end
local function build1(t)
    A.noHands()
    local kind=t:GetAttribute("Kind") local on=Guns.unpack(kind,t:GetAttribute("Fit")) local shelf_=shelfOf()
    local info=Guns.INFO[kind] local list=info and Guns.pieces(shelf_,kind,on)
    if not list then -- baton, chain saw, or meshes still on their way: copies of what the tool consists of
        list={} info=nil local h=t:FindFirstChild("Handle")
        for _,p in ipairs(t:GetChildren()) do if p:IsA("BasePart") and p.Transparency<.95 and h then list[#list+1]={src=p,cf=h.CFrame:ToObjectSpace(p.CFrame),size=p.Size,color=p.Color,mat=p.Material,alpha=p.Transparency,shine=p.Reflectance,group="B"} end end
    end
    local long=t:GetAttribute("Long")
    local v={t=t,kind=kind,fit=t:GetAttribute("Fit"),info=info,long=long,born=os.clock(),sight=info and Guns.sight(kind,on) or .4,muz=V3(Guns.muzzle(kind,on))}
    if Arms.THROWN[kind] then Guns.hand(shelf_,"handR",CF(0,.02,.09)*CA(.2,0,0),1,list)
    elseif not info then Guns.hand(shelf_,"handR",CF(0,-.03,.02)*CA(.2,0,0),1,list)
    else
        Guns.hand(shelf_,"handR",CF(0,-.085,.045)*CA(.28,0,0),1,list)
        local fore=info.fore and V3(info.fore[1],info.fore[2],info.fore[3])
        local at
        if kind=="rocket" then at=CF(fore+V3(0,0,.03))*CA(.05,0,0)
        elseif fam(kind)=="six" then at=CF(fore)*CA(.1,.3,0)
        elseif on.und=="vgrip" or on.und=="stub" then at=CF(info.under[1],info.under[2]-.2,info.under[3])*CA(.1,.3,0)
        elseif fore then at=CF(fore+V3(0,-.02,0))*CA(0,.75,0)*CA(0,0,.4)*GRIP end
        v.left=at or CF(-.03,-.13,.02)*CA(.28,.25,0)
        Guns.hand(shelf_,"handL",v.left,at and 1 or .98,list)
        -- Wristwear follows the already-rendered avatar cuff, as a purely cosmetic model.
        for _,q in ipairs(list) do
            if q.group=="HL" and q.src.Name:find("cuff",1,true) then
                -- Choose the fixed outer side of this cosmetic cuff, towards the player's eyes;
                -- the watch is not billboarded, so it travels rigidly with the hand after fitting.
                local axis=v.left.ZVector
                local outward=V3(0,.8,1)-axis*axis:Dot(V3(0,.8,1))
                if outward.Magnitude<.05 then outward=V3(1,0,0)-axis*axis.X end
                local normal=outward.Unit
                v.watchCF=CFrame.fromMatrix(q.cf.Position,axis:Cross(-normal).Unit,axis,-normal)
                v.wristSize=.224*(at and 1 or .98)
                break
            end
        end
        local mb=info.magbox v.mag=mb and V3(0,mb[2]+.1,(mb[3]+mb[6])/2) or info.mag and V3(info.mag[1],info.mag[2],info.mag[3]) or V3(0,-.1,-.5)
    end
    v.r=Guns.spawn(list,bag) vm=v
end
local walk=0
function A.step_(dt) -- the eyes go up and down with the steps
    walk+=dt*min(S.speed,24)*.55
    return G.shake and sin(walk*2)*.045*min(1,S.speed/14)*(1-.8*S.ads) or 0
end
local function smooth(x) x=clamp(x,0,1) return x*x*(3-2*x) end
function A.hands(t,view,dt)
    if not Guns then return end
    if not vm or vm.t~=t or vm.fit~=t:GetAttribute("Fit") then build1(t) end
    local v,kind,now=vm,vm.kind,os.clock()
    local a=smooth(S.ads)
    -- the weapon follows the look a little late
    S.sx=(S.sx or 0)*exp(-dt*10)+clamp(S.tx or 0,-.12,.12)*.5 S.sy=(S.sy or 0)*exp(-dt*10)+clamp(S.ty or 0,-.12,.12)*.5 S.tx,S.ty=0,0
    S.sx=clamp(S.sx,-.11,.11) S.sy=clamp(S.sy,-.09,.09)
    local loose=1-.82*a
    local pace=min(1,S.speed/15)
    local bob=V3(cos(walk)*.028*pace,sin(walk*2)*.018*pace,0)*loose+V3(sin(now*.9)*.0035,sin(now*1.3)*.005,0)*loose
    local hip=kind=="rocket" and V3(.56,-.64,-.85) or v.long and V3(.42,-.52,-1) or V3(.40,-.42,-1.08)
    local aim=V3(kind=="rocket" and .10 or 0,-v.sight,v.long and -1 or -1.35)
    if kind=="minigun" then hip,aim=V3(.85,-1.5,-1.1),V3(.35,-1.6,-1.3) end -- R91: carried at the belt, the barrels turn in the view
    local pos=hip:Lerp(aim,a)+bob+V3(-S.sx*.35*loose,S.sy*.3*loose,0)
    local rot=CA(S.sy*.55*loose,.05*(1-a)+S.sx*.7*loose,-S.sx*.6*loose)
    if kind=="minigun" then rot*=CA(.12+.02*a,.12-.06*a,0) end
    local k=S.kick
    pos+=V3(0,k*.012,k*(v.long and .10 or .07)*(1-.35*a)) rot*=CA(k*(v.long and .03 or .085)*(1-.55*a),0,sin(S.burst*2.1)*k*.02)
    if S.run>.01 then pos+=V3(-.10,-.13,.12)*S.run rot*=CA(-.18*S.run,.72*S.run,.22*S.run) end
    if S.block>.01 then local q=S.block*(1-a) pos+=V3(-.04,-.10,.25)*q rot*=CA(.75*q,.15*q,0) end
    local up=smooth((now-v.born)/.32) if up<1 then pos+=V3(.05,-.62,.1)*(1-up) rot*=CA(-.7*(1-up),0,.25*(1-up)) end
    local by
    local part=S.loadPart
    if t:GetAttribute("Melee") then
        local q=street.swing and clamp((now-street.swing)/.32,0,1) or 1
        if kind=="chainsaw" then pos=V3(.42,-.62,-1.05)+V3(sin(now*70)*.006,sin(now*83)*.006,0)+(q<1 and V3(-.05,.08,-.22)*sin(q*pi) or V3()) rot=CA(.08,.10,0)
        else pos=V3(.52,-.42,-.95) rot=CA(.9,0,-.2) if q<1 then local w=q<.35 and q/.35 or 1-(q-.35)/.65 pos+=V3(-.55*w,.15*w,-.35*w) rot=CA(.9-1.9*w,.5*w,-.2+.5*w) end end
        pos+=bob
    elseif Arms.THROWN[kind] then
        local q=now-street.shotAt pos=V3(.45,-.48,-1.05)+bob rot=CA(.1,0,0)
        if q<.3 then pos+=V3(-.1,.35*sin(q/.3*pi),-.5*q/.3) rot=CA(-.8*q/.3,0,0) elseif q<.75 then pos+=V3(0,-.8*(1-(q-.3)/.45),0) end
    elseif part then
        if t:GetAttribute("Shells") then
            local q=sin(clamp(part,0,1)*pi)
            pos+=V3(-.03,.03,.06) rot*=CA(.16,.10,-.42)
            by={HL=CF(v.left.Position*-1+V3(0,.05-.22*q,-.45+.1*q)+v.left.Position)*CF(0,0,.55)}
        else
            local w=smooth(part/.16)*smooth((1-part)/.14)
            pos+=V3(-.07,.05,.10)*w rot*=CA(.26*w,.16*w,-.40*w)
            local out=part<.5 and smooth((part-.16)/.22) or 1-smooth((part-.52)/.2) -- 0 in the weapon, 1 away
            local go=smooth(part/.14)*(1-smooth((part-.76)/.14))
            by={M=CF(0,-1.15*out,.12*out)*CA(.35*out,0,0),HL=CF((v.mag-v.left.Position)*go+V3(-.02,-.12,0)*go+V3(0,-1.15*out,.12*out)*go)}
            if kind=="rocket" then by.R=part<.42 and CF(0,-40,0) or CF(0,0,-1.5*(1-smooth((part-.42)/.34))) by.HL=CF(V3(0,.1,-1.1)*go)
            elseif kind=="snub" or fam(kind)=="six" then by.HL=CF(V3(.02,-.1,-.25)*go) end
        end
    end
    if kind=="rocket" and not part and magOf(t)<=0 then by={R=CF(0,-40,0)} end
    if Arms.THROWN[kind] and magOf(t)<=0 then pos+=V3(0,-1.4,0) end
    if kind=="minigun" then -- R91: six barrels run up to speed in a moment and run down slowly
        S.turn=(S.turn or 0)+(((now-street.shotAt<.12) and 26 or 0)-(S.turn or 0))*(1-exp(-dt*((now-street.shotAt<.12) and 9 or 1.6))) S.angle=((S.angle or 0)+S.turn*dt)%(2*pi)
        by=by or {} by.S=CF(0,.342,0)*CA(0,0,S.angle)*CF(0,-.342,0)
    end
    local base_=view*CF(pos)*rot
    Guns.put(v.r,base_,by)
    if v.watchCF then
        local id=player:GetAttribute("BoutiqueWatch") or ""
        if v.watchID~=id or not v.watchModel and id~="" and now>(v.watchRetry or 0) then
            if v.watchModel then v.watchModel:Destroy() v.watchModel=nil end
            v.watchID=id v.watchRetry=now+1
            if id~="" then
                local Boutique=require(game:GetService("ReplicatedStorage"):WaitForChild("Apex"):WaitForChild("Boutique"))
                v.watchModel=Boutique.watch(bag,id,CF(0,-500,0),v.wristSize,v.wristSize,nil,nil,"cuff")
            end
        end
        if v.watchModel then v.watchModel:PivotTo(base_*(by and by.HL or CF())*v.watchCF) end
    end
    A.vm=v v.base=base_
    A.vmMuzzle=(base_*CF(v.muz)).Position
end
-- the point of the laser, drawn where the bullet would go
local ray_
function A.laser(held)
    local on=held and held:GetAttribute("Laser") and not S.sprint and not S.scoped
    if not on then if ray_ and ray_.p.CFrame~=FAR then ray_.p.CFrame=FAR ray_.b.CFrame=FAR end return end
    if not ray_ then ray_={p=ghost(V3(.16,.16,.16),rgb(0xFF2416),nil,Enum.PartType.Ball),b=ghost(V3(.02,.02,1),rgb(0xFF2416))} ray_.b.Transparency=.72 end
    local to,hit=aimRay(min(420,held:GetAttribute("Range") or 300))
    local from=S.fp and vm and vm.base and (vm.base*CF(.14,.3,-1.2)).Position or (held:FindFirstChild("Handle") or held).CFrame*V3(.14,.3,-1.2)
    local d=(to-camera().CFrame.Position).Magnitude local s=clamp(d*.0045,.07,1.1)
    ray_.p.Size=V3(s,s,s) ray_.p.CFrame=hit and CF(to) or FAR
    local len=(to-from).Magnitude ray_.b.Size=V3(.02,.02,max(.1,len)) ray_.b.CFrame=CFrame.lookAt(from,to)*CF(0,0,-len/2)
end
-- ===================================================================== wounds
local lastHurt
player:GetAttributeChangedSignal("HurtN"):Connect(function()
    local n=player:GetAttribute("HurtN")
    if n==lastHurt then return end lastHurt=n
    S.hurt=min(1,S.hurt+.55)
    if G.shake then S.fovKick=min(3,S.fovKick+1.2) end
    -- R143: the hit is seen on the body itself, from behind as well, and heard
    local ch=player.Character
    if ch and street.on then
        local h=A.flash if not h or not h.Parent then h=Instance.new("Highlight") h.Name="NYDHit" h.FillColor=rgb(0xFF3B2E) h.OutlineTransparency=1 h.DepthMode=Enum.HighlightDepthMode.Occluded h.Parent=gui A.flash=h end
        h.Adornee=ch h.Enabled=true h.FillTransparency=.35 local mine=n task.spawn(function() for i=1,6 do task.wait(.04) h.FillTransparency=.35+i*.1 end if lastHurt==mine then h.Enabled=false end end)
        local r=ch:FindFirstChild("HumanoidRootPart") if r and os.clock()>(A.hurtSound or 0) then A.hurtSound=os.clock()+.09 oneShot(STRIKE.wood[1],r.Position,.8,.6,60) end
    end
    local from=player:GetAttribute("HurtFrom")
    if typeof(from)=="Vector3" and street.on then
        local a
        for _,o in ipairs(arcs.list) do if o.t>os.clock() and (o.from-from).Magnitude<9 then a=o end end
        a=a or arcs.take() a.from=from a.t=os.clock()+1.5 A.arc=a
    end
end)
-- ===================================================================== input
local function clearTouches() table.clear(A.touches) street.firing=false end
function street.clearInput()
    clearTouches() street.aiming=false street.mouseFire=false S.want=0 S.sprint=false S.padX,S.padY=0,0
end
input.WindowFocusReleased:Connect(street.clearInput)
pcall(function() game:GetService("GuiService").MenuOpened:Connect(street.clearInput) end)
local function turn(dx,dy) S.tx=(S.tx or 0)+dx S.ty=(S.ty or 0)+dy -- radians; pulling against the recoil uses the recoil up first, so the view does not sink afterwards
    if dy<0 and S.pr>0 then local k=min(S.pr,-dy) S.pr-=k dy+=k end
    if dx*S.yr<0 then local k=min(abs(S.yr),abs(dx)) S.yr-=k*math.sign(S.yr) dx-=k*math.sign(dx) end
    street.yaw=(street.yaw+dx)%(2*pi) street.pitch=clamp(street.pitch+dy,-1.25,1.2)
end
local function gain() -- the same swipe turns the picture by the same share of the screen at every zoom
    return S.ads>.5 and (S.scoped and clamp((S.zoom or 17)/56,.16,.4) or .56)*STEP[set.aim] or STEP[set.look]
end
local function localPos(io) local o=gui.AbsolutePosition return V2(io.Position.X-o.X,io.Position.Y-o.Y) end
local function role(p)
    local function on(k) local r=A.rect[k] if not r then return end if r.r then return (p.X-r.x)^2+(p.Y-r.y)^2<=r.r^2 end return abs(p.X-r.x)<=r.w/2+3 and abs(p.Y-r.y)<=r.h/2+3 end
    if card.Visible and on("card") then return "card" end
    for _,k in ipairs({"fire","aim","reload","crouch","left","view"}) do if pads[k].b.Visible and on(k) then return k end end
end
local function firing() for _,t in pairs(A.touches) do if t.fire then return true end end return false end
function A.setMode(m) if A.mode~=m then A.mode=m A.layout() end end
function A.crouch(on)
    if on==nil then on=not S.crouch end
    if on and closed() then return end
    if S.crouch==on then return end
    -- R146: down out of a run is a slide: some steps at full speed close to the ground, the weapon stays in the hands
    local now=os.clock() local slide=on and (S.sprint or S.speed>21) and now>(S.slideNext or 0) and street.on
    if slide then S.slide=now+Arms.SLIDE[1] S.slideNext=now+1.5 S.raise=max(S.raise,now+.08) own(132176641904643,.35,.62) if G.shake then S.fovKick=min(3,S.fovKick+1.4) end end
    S.crouch=on if on then S.sprint=false else S.slide=nil end
    if remote then remote:FireServer("stance",on,slide or nil) end
end
input.TouchStarted:Connect(function(io,processed)
    A.setMode("touch")
    if A.touches[io] then return end
    local p=localPos(io)
    if street.on and not street.menu and pads.view.b.Visible and role(p)=="view" then A.view_() A.touches[io]={kind="done"} return end
    if closed() then return end
    if A.strip then local t=tileAt(p) if t then A.equip(t.kind or nil) end A.closeStrip() A.touches[io]={kind="done"} return end
    local k=role(p)
    local t={kind=k or "look",last=p,start=p,t=os.clock(),n=0}
    if k=="fire" or k=="left" then t.fire=true A.touches[io]=t street.firing=true S.want=os.clock()+.25 S.tap=true A.pull() return end
    if k=="aim" then street.aiming=not street.aiming
    elseif k=="reload" then A.reload()
    elseif k=="crouch" then A.crouch()
    elseif k=="card" then t.hold=os.clock()+.32
    elseif p.X<(A.w or 800)*.4 then t.kind="move" -- the stick belongs to Roblox; here one only sees how far it is pushed
    elseif processed or not A.held() then return end
    A.touches[io]=t
end)
input.TouchMoved:Connect(function(io)
    local t=A.touches[io]
    if not t or not t.last then return end
    local p=localPos(io) local d=p-t.last t.last=p
    if t.kind=="card" then
        if A.strip then local q=tileAt(p) for _,o in ipairs(A.strip.tiles) do o.e.Transparency=(o==q or o.on and not q) and .1 or .85 o.e.Color=rgb((o==q or o.on) and P.amber or P.fg) end end
        return
    end
    if t.kind=="move" or t.kind=="done" or not A.held() then return end
    t.n+=d.Magnitude
    if t.kind~="look" and t.n<4 then return end -- a finger that only presses a button does not move the sight
    -- small movements are a little finer, large ones never faster than one to one: nothing accelerates
    local k=.0058*gain()*(.72+.28*min(1,d.Magnitude/7))*(A.slow or 1)
    turn(-d.X*k,-d.Y*k*.85)
end)
local function lift(io)
    local t=A.touches[io]
    if not t then return end
    A.touches[io]=nil street.firing=firing()
    if t.kind=="card" and not closed() then
        local p=localPos(io) local d=p-t.start
        if A.strip then local q=tileAt(p) if q then A.equip(q.kind or nil) A.closeStrip() end
        elseif abs(d.X)>26 and abs(d.X)>abs(d.Y) then A.step(d.X<0 and 1 or -1)
        elseif d.Y>22 then A.equip(nil)
        elseif d.Magnitude<18 then if A.held() then A.reload() else A.step(1) end end
    end
end
input.TouchEnded:Connect(lift)
input.InputEnded:Connect(function(io) if io.UserInputType==Enum.UserInputType.Touch then lift(io) end end)
input.InputChanged:Connect(function(io)
    if not street.on then return end
    if io.UserInputType==Enum.UserInputType.MouseMovement then
        if street.scripted and not A.strip and A.mode=="mouse" then local k=.0036*gain() turn(-io.Delta.X*k,-io.Delta.Y*k) end
    elseif io.UserInputType==Enum.UserInputType.MouseWheel then if street.scripted and not closed() then A.step(io.Position.Z>0 and -1 or 1) end
    elseif io.KeyCode==Enum.KeyCode.Thumbstick2 then S.padX,S.padY=io.Position.X,io.Position.Y if abs(S.padX)+abs(S.padY)>.2 then A.setMode("pad") end end
end)
local K=Enum.KeyCode
local NUMBER={[K.One]=1,[K.Two]=2,[K.Three]=3,[K.Four]=4,[K.Five]=5,[K.Six]=6}
input.InputBegan:Connect(function(io,processed)
    local ty=io.UserInputType
    if ty==Enum.UserInputType.Gamepad1 then A.setMode("pad")
    elseif ty==Enum.UserInputType.MouseButton1 or ty==Enum.UserInputType.MouseButton2 or (ty==Enum.UserInputType.Keyboard and A.mode~="touch") then A.setMode("mouse") end
    if processed or closed() then return end
    local k=io.KeyCode
    if A.strip then if k==K.B or k==K.Escape or k==K.DPadUp then A.closeStrip() elseif NUMBER[k] then A.closeStrip() A.slot(NUMBER[k]) end return end
    if ty==Enum.UserInputType.MouseButton1 or k==K.ButtonR2 then street.mouseFire=true S.want=os.clock()+.25 A.pull()
    elseif ty==Enum.UserInputType.MouseButton2 or k==K.ButtonL2 then street.aiming=true
    elseif k==K.R or k==K.ButtonX then A.reload()
    elseif k==K.Q then A.quick()
    elseif k==K.B or k==K.DPadUp then A.openStrip()
    elseif k==K.ButtonR1 or k==K.DPadRight then A.step(1)
    elseif k==K.ButtonL1 or k==K.DPadLeft then A.step(-1)
    elseif k==K.LeftControl or k==K.C or k==K.ButtonB then A.crouch()
    elseif k==K.LeftShift or k==K.ButtonL3 then S.sprintKey=true
    elseif k==K.X then A.equip(nil)
    elseif k==K.V or k==K.ButtonR3 then A.view_()
    elseif NUMBER[k] then A.slot(NUMBER[k]) end
end)
input.InputEnded:Connect(function(io)
    if io.UserInputType==Enum.UserInputType.MouseButton2 or io.KeyCode==K.ButtonL2 then street.aiming=false end
    if io.UserInputType==Enum.UserInputType.MouseButton1 or io.KeyCode==K.ButtonR2 then street.mouseFire=false end
    if io.KeyCode==K.LeftShift then S.sprintKey=false end
end)
pcall(function() player.DevEnableMouseLock=false end) -- Shift is for running, not for Roblox's own mouse lock
card.Activated:Connect(function() if A.mode~="touch" and not A.held() then A.step(1) end end)
-- The trigger. A tap is remembered for a moment, so it is never lost between two shots or while the weapon comes up.
function A.pull()
    local held=street.firing or street.mouseFire
    if not held and os.clock()>S.want then return end
    local t=A.held()
    if not t then return end
    local tap=os.clock()<=S.want
    if not tap and not (t:GetAttribute("Auto") or t:GetAttribute("Shells")) and os.clock()-street.shotAt<(t:GetAttribute("Rate") or .2)*1.2+.05 then return end
    if A.fire() then S.want=0 end
end
-- ===================================================================== aim assist (touch and gamepad)
local function lookUp() -- a few times a second: who is there, and is there a wall in between
    local list={}
    for _,m in ipairs((gate:FindFirstChild("MidtownPatrol") or bag):GetChildren()) do if m:IsA("Model") and m:FindFirstChildOfClass("Humanoid") then list[#list+1]=m end end
    for _,m in ipairs(game:GetService("CollectionService"):GetTagged("NYDActor")) do if m.Parent and m:IsDescendantOf(workspace) then list[#list+1]=m end end
    A.enemies=list
    local _,hrp=character()
    local out={}
    if not hrp then A.targets=out return end
    local eye=camera().CFrame.Position
    local q=RaycastParams.new() q.FilterDescendantsInstances={player.Character,ny,bag}
    local function try(m,weight)
        local r,h=m:FindFirstChild("HumanoidRootPart"),m:FindFirstChildOfClass("Humanoid")
        if not r or not h or h.Health<=0 then return end
        local d=r.Position-hrp.Position
        if d.Magnitude>170 then return end
        local hit=workspace:Raycast(eye,r.Position+V3(0,.6,0)-eye,q)
        if hit and not hit.Instance:IsDescendantOf(m) then return end
        out[#out+1]={r=r,m=m,w=weight}
    end
    for _,m in ipairs(list) do try(m,1) end
    for _,p in ipairs(Players:GetPlayers()) do if p~=player and p.Character then try(p.Character,.4) end end -- real players: well under half
    A.targets=out
end
A.lookUp=lookUp
function A.assist(dt)
    A.slow=1 S.target=nil
    if A.mode=="mouse" or set.assist==0 or not A.targets then return end
    local view=camera().CFrame
    local best,bw,by,bp=nil,0,0,0
    for _,t in ipairs(A.targets) do
        if t.r.Parent then
            local p=view:PointToObjectSpace(t.r.Position+V3(0,.7,0))
            if p.Z<-3 then
                local ay,ap=math.atan2(-p.X,-p.Z),math.atan2(p.Y,-p.Z)
                local size=math.atan2(1.9,-p.Z)+.02
                local e=math.sqrt(ay*ay+(ap*.7)^2)
                local w=clamp(1-(e-size*.5)/(size*1.6),0,1)*t.w
                if w>bw then best,bw,by,bp=t,w,ay,ap end
            end
        end
    end
    if not best then S.pull0=nil return end
    S.target=best.m
    A.slow=1-.42*bw
    -- a gentle pull, only while aiming or shooting, never more than about 14 degrees a second
    if street.aiming or street.firing or street.mouseFire then
        local size=math.atan2(1.9,(best.r.Position-view.Position).Magnitude)
        local function ease(a,free) if abs(a)<=free then return 0 end return clamp((abs(a)-free)*3.2,0,.25)*math.sign(a) end
        street.yaw+=ease(by,size*.3)*bw*dt street.pitch=clamp(street.pitch+ease(bp,size*.6)*bw*dt,-1.25,1.2)
    end
end
-- ===================================================================== pose: inverse kinematics hold the weapon on old and new rigs
function street.release()
    if street.ik then for _,a in pairs(street.ik) do a:Destroy() end end
    street.ik=nil street.lastTool=nil S.ads=0 street.ads=0
end
local function build(hum,hrp,t)
    street.release() street.lastTool=t street.ik={}
    local ch=hum.Parent
    local function chain(side,parent,kind)
        local hand,upper=ch:FindFirstChild(side.."Hand"),ch:FindFirstChild(side.."UpperArm")
        if not hand or not upper or not parent then return end
        local goal_=Instance.new("Attachment") goal_.Name="NYDHold" goal_.Parent=parent
        local pole=Instance.new("Attachment") pole.Name="NYDElbow" pole.Position=V3(side=="Right" and 2.4 or -2.4,-1.6,.6) pole.Parent=hrp
        local ik=Instance.new("IKControl") ik.Name="NYD"..side ik.Type=kind ik.ChainRoot=upper ik.EndEffector=hand ik.Target=goal_ ik.Pole=pole
        ik.SmoothTime=.05 ik.Weight=0 ik.Priority=side=="Right" and 2 or 1 ik.Parent=hum
        street.ik[side]=ik street.ik[side.."Goal"]=goal_ street.ik[side.."Pole"]=pole
    end
    chain("Right",hrp,Enum.IKControlType.Transform)
    if not t:GetAttribute("Melee") and t:GetAttribute("Kind")~="grenade" then chain("Left",t:FindFirstChild("Handle"),Enum.IKControlType.Position) end
end
function street.pose(hum,hrp,t,dt)
    if t~=street.lastTool or not street.ik then build(hum,hrp,t) end
    local melee,long,grenade=t:GetAttribute("Melee"),t:GetAttribute("Long"),t:GetAttribute("Kind")=="grenade"
    local loading=t:GetAttribute("LoadingUntil")
    local aim=street.aiming and not melee and not grenade and not S.sprint and not (loading and not t:GetAttribute("Shells"))
    S.ads+=((aim and 1 or 0)-S.ads)*(1-exp(-dt*14/(t:GetAttribute("Aim") or 1))) if abs(S.ads-(aim and 1 or 0))<.004 then S.ads=aim and 1 or 0 end
    street.ads=S.ads
    S.run+=((S.sprint and 1 or 0)-S.run)*(1-exp(-dt*12))
    local a,g=S.ads,street.ik.RightGoal
    if g then
        local lift=CA(street.pitch+S.pr*.6+S.kick*.05,0,0)
        local x,y,z=.72-.29*a,(long and .3 or .55)+(long and .83 or .58)*a,-(long and 1.08 or 1.4)-(long and .07 or .3)*a+S.kick*.12
        local low=max(S.run,S.block*(1-a*.3))
        local tilt=CA(-.75*S.run+1.05*S.block*(1-S.run),.5*S.run,0)
        local pos=V3(x,y,0)+lift*V3(0,0,z*(1-.38*low))+V3(-.1*S.run,-.42*S.run,0)
        if loading then local k=sin(clamp(S.loadPart or 0,0,1)*pi) pos+=V3(-.05,-.16*k,.1*k) tilt*=CA(.22*k,0,-.35*k) end
        if melee then
            local k=street.swing and clamp((os.clock()-street.swing)/.3,0,1) or 1
            local w=k<1 and (k<.3 and k/.3 or 1-(k-.3)/.7) or 0
            local saw=t:GetAttribute("Kind")=="chainsaw"
            pos=saw and V3(.7,-.1+sin(os.clock()*40)*.03,-1.15-.35*w) or V3(.95-1.0*(k<1 and k or 0),.2+1.25*w*(1-k),-1-.5*(k<1 and k or 0)) tilt=CA(saw and 0 or .5*w-.5*(k<1 and k or 0),0,0) lift=saw and lift or CF()
        elseif grenade then local k=os.clock()-street.shotAt pos=V3(.95,.7,-.5)+(k<.3 and V3(0,.7*sin(k/.3*pi),-1.2*k/.3) or V3()) end
        g.CFrame=CF(pos)*lift*tilt*CA(pi/2,0,0)
        street.ik.Right.Weight=.96
    end
    local l=street.ik.LeftGoal
    if l then
        local rest=long and (t:GetAttribute("Fore") or V3(-.07,.15,-1)) or V3(-.15,-.04,-.08)
        local k=loading and sin(clamp(S.loadPart or 0,0,1)*pi) or 0
        l.Position=rest+V3(-.1,-.75,.45)*min(1,k*1.4)
        street.ik.Left.Weight=(long and .95 or max(a,k>0 and .8 or .55))*(1-(long and 0 or .9)*S.run)
    end
    return a
end
-- Legs of a crouching player and gestures of officers and cashiers are added on top of the animation on every device
-- (Roblox: write Transform in PreSimulation; new rigs have no writable C0).
local LEGS={{"LeftUpperLeg","LeftHip",1.05},{"RightUpperLeg","RightHip",1.05},{"LeftLowerLeg","LeftKnee",-1.87},{"RightLowerLeg","RightKnee",-1.87},{"LeftFoot","LeftAnkle",.82},{"RightFoot","RightAnkle",.82}}
local posed=setmetatable({},{__mode="k"})
local function jointOf(m,part,name) local p=m:FindFirstChild(part) local j=p and p:FindFirstChild(name) return j and (j:IsA("Motor6D") or j:IsA("AnimationConstraint")) and j or nil end
local function bend(m,key,list,target,dt)
    local o=posed[m] if not o then o={} posed[m]=o end
    local q=o[key]
    if not q then if target==0 then return end q={k=0} for i,e in ipairs(list) do q[i]={j=jointOf(m,e[1],e[2]),a=e[3],roll=e[4] or 0} end o[key]=q end
    q.k+=(target-q.k)*(1-exp(-dt*12)) if abs(q.k-target)<.01 then q.k=target end
    if q.k==0 and target==0 then o[key]=nil end
    for _,e in ipairs(q) do local j=e.j if j and j.Parent then
        local now=j.Transform local from=e.wrote==now and e.from or now -- the animation did not move this joint: do not add twice
        e.from=from e.wrote=CA(e.a*q.k,0,e.roll*q.k)*from j.Transform=e.wrote e.wrote=j.Transform
    end end
end
local SLIDE={{"LowerTorso","Root",.5},{"LeftUpperLeg","LeftHip",1.12},{"RightUpperLeg","RightHip",.45},{"LeftLowerLeg","LeftKnee",-.12},{"RightLowerLeg","RightKnee",-1.75}}
local UP={{"LeftUpperArm","LeftShoulder",2.67,-.28},{"RightUpperArm","RightShoulder",2.67,.28}}
local CASH={{"LeftUpperArm","LeftShoulder",1.35,-.15},{"RightUpperArm","RightShoulder",1.35,.15}}
local POINT={{"RightUpperArm","RightShoulder",1.52,0}}
function A.gestures(dt)
    local ch=player.Character
    local slid=S.slide~=nil and street.on if ch then bend(ch,"legs",LEGS,S.crouch and street.on and not slid and 1 or 0,dt) bend(ch,"slide",SLIDE,slid and 1 or 0,dt) end
    for _,p in ipairs(Players:GetPlayers()) do if p~=player and p.Character then local s=p:GetAttribute("Slide") bend(p.Character,"legs",LEGS,p:GetAttribute("Crouch") and not s and 1 or 0,dt) bend(p.Character,"slide",SLIDE,s and 1 or 0,dt) end end
    for _,m in ipairs(A.enemies or MELEE) do
        if m.Parent then
            local h=m:GetAttribute("Hands") or 0
            bend(m,"up",UP,h==1 and 1 or 0,dt) bend(m,"cash",CASH,h==2 and 1 or 0,dt) bend(m,"point",POINT,m:GetAttribute("Aim") and 1 or 0,dt)
        end
    end
end
pcall(function() run.PreSimulation:Connect(function(dt) A.gestures(min(dt,.1)) end) end)
-- ===================================================================== the robbery on the screen
local job={}
A.job=job
local sign -- the bar above the counter
local function board(till)
    if sign and sign.till==till then return sign end
    if sign then sign.g:Destroy() sign=nil end
    if not till then return end
    local g=Instance.new("BillboardGui") g.Name="NYDTill" g.Size=UDim2.fromOffset(168,48) g.StudsOffset=V3(0,3.9,0) g.AlwaysOnTop=true g.MaxDistance=90 g.Adornee=till g.LightInfluence=0
    local f=frame(g,0,0,168,48,P.dark,.25,9)
    local a=text(f,10,5,100,18,"",12,P.fg,LEFT,true) local b=text(f,88,5,70,18,"",15,P.amber,RIGHT,true)
    local back=frame(f,10,29,148,9,P.glass,.2,3) back.ClipsDescendants=true local fill=frame(back,0,0,0,0,P.amber,0) fill.Size=UDim2.fromScale(0,1)
    g.Parent=player:FindFirstChild("PlayerGui")
    sign={g=g,till=till,a=a,b=b,fill=fill} A.sign=sign
    return sign
end
local function pointAt(p) -- turns the little arrow to a place in the world
    local v=camera().CFrame local d=p-v.Position local look=v.LookVector
    return math.deg(math.atan2(d.X,-d.Z)-math.atan2(look.X,-look.Z))
end
local function line(title,sub,far,at,part,color)
    G.guideOn=title~=nil
    if not title then put(goal,"Visible",false) return end
    -- R136: at the wheel of a phone the row of buttons (with the siren) begins in the middle of the screen: the line stands between it and the map
    local home=goal:GetAttribute("Home") if not home then home=goal.Position goal:SetAttribute("Home",home) end
    local vp=A.view and A.view() or camera().ViewportSize
    local x_,fit=home.X.Offset,1
    if c.input.TouchEnabled and vp.Y<600 and vp.X>vp.Y and not street.on and ui.rowLeft and ui.scale then
        local inset=math.max(0,(vp.X-(ui.w or vp.X))/2) local from,to=inset+112,inset+ui.rowLeft*ui.scale-8 -- the notch moves the buttons, not this line
        fit=clamp((to-from)/300,.72,1) x_=math.min(x_,math.floor((from+to)/2))
    end
    local z=goal:FindFirstChild("Fit") if not z then z=Instance.new("UIScale") z.Name="Fit" z.Parent=goal end if z.Scale~=fit then z.Scale=fit end
    if goal.Position.X.Offset~=x_ then goal.Position=UDim2.fromOffset(x_,home.Y.Offset) end
    put(goal,"Visible",true) put(goalText,"Text",title) put(goalSub,"Text",sub or "") put(goalFar,"Text",far or "") put(goalArrow,"Visible",at~=nil)
    put(goalText,"TextColor3",rgb(color or P.fg)) if at then goalArrow.Rotation=pointAt(at) end
    put(goalBar,"Visible",part~=nil) if part then goalBar.Size=UDim2.fromOffset(300*clamp(part,0,1),3) end
    local x=at and 40 or 14 local wide_=(far and 226 or 288)-x if goalText.Position.X.Offset~=x or goalText.Size.X.Offset~=wide_ then for _,t in ipairs({goalText,goalSub}) do t.Position=UDim2.fromOffset(x,t.Position.Y.Offset) t.Size=UDim2.fromOffset(wide_,t.Size.Y.Offset) end end
end
A.guideLine,A.guideBox=line,goal
local function metres(d) return tostring(floor(d*.28+.5)).." м" end
local tills,shopNet
task.spawn(function() tills=workspace:WaitForChild("MidtownRegisters",60) end)
task.spawn(function()
    shopNet=c.root:WaitForChild("ShopVisit",60) A.shopNet=shopNet
    if not shopNet then return end
    shopNet.OnClientEvent:Connect(function(op,a,b,d)
        if op=="paid" then
            A.say(d=="part" and "КАССА ЗАКРЫТА" or "ДЕНЬГИ ВАШИ","+"..money(a),3.4,P.green) own(TILL,.8,1)
            if typeof(b)=="Vector3" then job.sum=a job.spot=b job.out=job.door job.t=os.clock() if G.life then pcall(G.life.go,{kind="hide",icon="●",name="УКРЫТИЕ",p=b},true) end end
        elseif op=="bag" then own(TILL,.8,1.05) A.say("МЕШОК "..tostring(b).." ИЗ 3","+"..money(a),1.8,P.green)
        elseif op=="clean" then
            A.say("ОГРАБЛЕНИЕ УДАЛОСЬ",money(a).."   •   БОНУС "..money(b),5,P.green) own(TILL,1,.9)
            job.sum=nil job.spot=nil if G.life and G.life.nav and G.life.nav.kind=="hide" then G.life.go(nil) end
        elseif op=="over" then
            if job.spot and G.life and G.life.nav and G.life.nav.kind=="hide" then G.life.go(nil) end
            job.sum=nil job.spot=nil if a then A.say(a,nil,2.6) end
        elseif op=="say" then A.say(a,b,2.6) end
    end)
end)
function A.robTick()
    local now,t=os.clock(),clockS()
    local _,hrp=character()
    local mine,here
    local pos=hrp and hrp.Position
    if tills and pos and street.on then
        for i,s in ipairs(R.stores) do
            local q=s.frame:PointToObjectSpace(pos)
            if abs(q.X)<23 and q.Z>-1 and q.Z<24 and q.Y>-1 and q.Y<10 then
                here=i local till=tills:FindFirstChild("Till"..i)
                if till then
                    job.door=(s.frame*CF(0,3,-3)).Position
                    local who,stage=till:GetAttribute("Robber") or 0,till:GetAttribute("Stage") or 0
                    if who==player.UserId and stage>0 then
                        mine=till
                        local b=board(till) local pause=till:GetAttribute("Pause")==true
                        local fear,got,all=till:GetAttribute("Fear") or 0,till:GetAttribute("Bag") or 0,max(1,till:GetAttribute("Total") or 1)
                        put(b.a,"Text",pause and "ЦЕЛЬТЕСЬ" or stage==1 and "СТРАХ" or "В МЕШКЕ") put(b.b,"Text",stage==2 and money(got) or floor(fear*100).."%")
                        put(b.a,"TextColor3",rgb(pause and P.red or P.fg)) b.fill.Size=UDim2.fromScale(stage==1 and fear or got/all,1)
                        line(pause and "ДЕРЖИТЕ КАССИРА НА ПРИЦЕЛЕ" or stage==1 and "КАССИР ИСПУГАН" or "КАССИР СОБИРАЕТ ДЕНЬГИ",pause and "ИНАЧЕ ОН ЗАКРОЕТ КАССУ" or stage==1 and "НЕ ОПУСКАЙТЕ ОРУЖИЕ" or "ТРЕВОГА: ПОЛИЦИЯ ЕДЕТ",stage==2 and money(got) or nil,nil,stage==1 and fear or got/all,pause and P.red or P.fg)
                    elseif shopNet and stage==0 and not job.sum then
                        -- the weapon on the cashier starts it, no button is needed
                        local clerk=workspace:FindFirstChild("Clerk_"..i) local head=clerk and clerk:FindFirstChild("Head")
                        local held=A.held()
                        local ready=till:GetAttribute("Staff")==true and (till:GetAttribute("NextOpen") or 0)<=t
                        if head and held and ready and street.scripted and not closed() and R.holdUp(held,true) then
                            local v=camera().CFrame local d=head.Position-V3(0,1,0)-v.Position
                            if d.Magnitude<34 and v.LookVector:Dot(d.Unit)>.988 then
                                job.since=job.since or now
                                if now-job.since>.3 and now>(job.ask or 0) then job.ask=now+.5 shopNet:FireServer("threat",i) end
                            else job.since=nil end
                            line("НАВЕДИТЕ ОРУЖИЕ НА КАССИРА","ОГРАБЛЕНИЕ НАЧНЁТСЯ САМО")
                            mine=false
                        end
                    end
                end
                break
            end
        end
    end
    if not mine and sign then board(nil) end
    if mine==nil then
        local bank=workspace:FindFirstChild("TideBank")
        local q=bank and pos and street.on and R.bank.frame:PointToObjectSpace(pos)
        if q and bank:GetAttribute("User")==player.UserId and abs(q.X)<40 and q.Z>-6 and q.Z<90 then
            local stage,part=bank:GetAttribute("Stage") or 0,bank:GetAttribute("Part") or 0
            job.door=(R.bank.frame*CF(0,3,-6)).Position
            if stage==1 then mine=true line(bank:GetAttribute("Pause") and "ВЕРНИТЕСЬ К ПАНЕЛИ" or "ВЗЛОМ ХРАНИЛИЩА",bank:GetAttribute("Pause") and "ВЗЛОМ ОСТАНОВЛЕН" or "МОЖНО ОТСТРЕЛИВАТЬСЯ, НЕ УХОДИТЕ ДАЛЕКО",floor(part*100).."%",bank:GetAttribute("Pause") and (R.bank.frame*CF(7.7,4.7,56)).Position or nil,part,bank:GetAttribute("Pause") and P.red or P.fg)
            elseif stage==2 then mine=true line("ЗАБЕРИТЕ ДЕНЬГИ","ПОДОЙДИТЕ К МЕШКАМ, ОСТАЛОСЬ:",tostring(bank:GetAttribute("Left") or 0),(R.bank.frame*CF(0,3,64)).Position) end
        end
    end
    if mine==nil and G.heist then
        local at=street.on and pos or c.car() if at then
            local a1,a2,far_,at_,part=G.heist.goal(at)
            if a1 then mine=true job.door=nil line(a1,a2,far_,at_,part) end
        end
    end
    if mine==nil and G.convoy and pos and street.on then
        local a1,a2,far_,at_=G.convoy.goal(pos)
        if a1 then mine=true job.door=nil line(a1,a2,far_,at_) end
    end
    if mine==nil and job.sum and job.spot then
        if player:GetAttribute("Getaway")==nil and now-job.t>1.5 then job.sum=nil job.spot=nil
        else
            local at=street.on and pos or c.car() local inside=street.on and here~=nil
            if not inside then local q=street.on and pos and R.bank.frame:PointToObjectSpace(pos) if q and abs(q.X)<40 and q.Z>0 and q.Z<90 then inside=true end end
            if at then
                if inside and job.door then line("К ВЫХОДУ","ПОЛИЦИЯ УЖЕ ЕДЕТ",metres((job.door-at).Magnitude),job.door)
                else
                    local d=(V3(job.spot.X,at.Y,job.spot.Z)-at).Magnitude local hid=player:GetAttribute("Getaway") or 1 -- 1: under way, up to 2: hidden
                    if d<14 then line(hid>=1 and "ПРЯЧЕТЕСЬ" or "ПОЛИЦИЯ РЯДОМ",hid>=1 and "НЕ ВЫХОДИТЕ ИЗ УКРЫТИЯ" or "СНАЧАЛА ОТОРВИТЕСЬ ОТ НЕЁ",nil,nil,max(0,hid-1),hid<1 and P.red or P.fg)
                    else line("В УКРЫТИЕ",player:GetAttribute("Lost") and "ВАС ПОТЕРЯЛИ ИЗ ВИДУ" or "ОТОРВИТЕСЬ ОТ ПОЛИЦИИ",metres(d),job.spot) end
                end
                mine=true
            end
        end
    end
    if G.start and G.start.on() then local at=street.on and pos or c.car() if at then local a1,a2,far_,at_,part,col=G.start.goal(at) if a1 then mine=true line(a1,a2,far_,at_,part,col) end end end -- R105
    if G.caper and mine==nil and G.caper.n then local at=street.on and pos or c.car() if at then local a1,a2,far_,at_,part,col=G.caper.goal(at) if a1 then mine=true line(a1,a2,far_,at_,part,col) end end end -- R163
    if G.swat and G.swat.busy() and not (G.start and G.start.on()) then local at=street.on and pos or c.car() if at and (mine==nil or G.swat.fear) then local a1,a2,far_,at_,part,col=G.swat.goal(at) if a1 then mine=true line(a1,a2,far_,at_,part,col) end end end -- R104
    if G.hamptons and mine==nil and G.hamptons.finds.on and pos and street.on then local a1,a2,far_,at_,part,col=G.hamptons.goal(pos) if a1 then mine=true line(a1,a2,far_,at_,part,col) end end -- R165
    if G.gold and mine==nil and (workspace:GetAttribute("NYDGold") or workspace:GetAttribute("NYDGoldAt")) then local at=street.on and pos or c.car() if at then local a1,a2,far_,at_,part,col=G.gold.goal(at) if a1 then mine=true line(a1,a2,far_,at_,part,col) end end end -- R105
    if mine==nil and G.fight and G.fight.drop() then local at=street.on and pos or c.car() if at then local a1,a2,far_,at_,part,col=G.fight.goal(at) if a1 then mine=true line(a1,a2,far_,at_,part,col) end end end -- R146: the crate on a parachute
    if mine==nil and G.party and G.party.busy() then local at=street.on and pos or c.car() if at then local a1,a2,far_,at_,part,col=G.party.goal(at) if a1 then mine=true line(a1,a2,far_,at_,part,col) end end end -- R151
    if mine==nil and G.gangs and pos and street.on then local a1,a2,far_,at_,part,col=G.gangs.goal(pos) if a1 then mine=true line(a1,a2,far_,at_,part,col) end end -- R90: the district one stands in
    if G.firstNight and G.firstNight.stage and pos then local a1,a2,far_,at_,part,col=G.firstNight.goal(pos) if a1 then mine=true line(a1,a2,far_,at_,part,col) end end -- R139
    if mine==nil and not here and G.ten and G.ten.on() and not (G.life and (G.life.race or G.life.job)) then local at=street.on and pos or c.car() if at then local a1,a2,far_,at_,part,col=G.ten.goal(at) if a1 then mine=true line(a1,a2,far_,at_,part,col) end end end -- R138
    if mine==nil then line(nil) end
end
-- ===================================================================== every frame
local function starsTick(now)
    local who=player if street.ride then who=Players:GetPlayerByUserId(street.ride.uid) or player end -- R84: they are after the driver
    local n=clamp(who:GetAttribute("Wanted") or 0,0,5)
    put(starRow,"Visible",n>0)
    if n==0 then return end
    local lost=who:GetAttribute("Lost")
    local dim=lost and now%.7<.32
    for i,t in ipairs(stars) do put(t,"TextTransparency",i>n and .78 or dim and .72 or 0) put(t,"TextColor3",i>n and rgb(P.sub) or rgb(P.amber)) end
    put(fadeBar,"Visible",type(lost)=="number")
    if type(lost)=="number" then fadeFill.Size=UDim2.fromScale(clamp((lost-clockS())/(who:GetAttribute("SearchTime") or 10+n*4),0,1),1) end
end
local function press(p,on,color) put(p.s,"Scale",on and .93 or 1) put(p.b,"BackgroundTransparency",on and .08 or p.alpha) p.e.Color=rgb(color or P.fg) p.e.Transparency=color and .1 or .55 end
function A.hudTick(dt,outside,held)
    local now=os.clock()
    local touch=A.mode=="touch"
    local _,hrp,hum=character()
    put(vital,"Visible",hum~=nil and street.on) put(card,"Visible",outside)
    if hum then
        local hp,ar=clamp(hum.Health/max(1,min(100,hum.MaxHealth)),0,1),clamp((player:GetAttribute("Armor") or 0)/100,0,1)
        put(hpText,"Text",tostring(math.ceil(hp*100)))
        for i,b in ipairs({healthBar,armorBar}) do
            local v=i==1 and hp or ar
            if v~=b.now then b.now=v b.fill.Size=UDim2.fromScale(v,1) b.wait=now+.35 end
            if b.late<v then b.late=v b.trail.Size=UDim2.fromScale(v,1) elseif b.late>v and now>(b.wait or 0) then b.late=max(v,b.late-dt*.9) b.trail.Size=UDim2.fromScale(b.late,1) end
        end
        local low=hp<=.3 and hp>0
        healthBar.fill.BackgroundColor3=rgb(low and P.red or hp<.55 and P.amber or P.green) put(hpText,"TextColor3",rgb(low and P.red or P.fg)) put(armorBar.back,"Visible",ar>0)
        S.hurt=max(0,S.hurt-dt*1.5)
        local k=max(S.hurt*.75,low and street.on and .32+.14*sin(now*5) or 0)
        put(vig,"Visible",k>.02) if k>.02 then for _,f in ipairs(edges) do f.BackgroundTransparency=1-k end end
    end
    if card.Visible then
        if A.cardFor~=(held or false) then
            A.cardFor=held or false
            if A.cardIcon then A.cardIcon.Parent=nil A.cardIcon=nil end
            local show_=held or A.arsenal()[A.last or "pistol"]
            if show_ then A.cardIcon=icon(show_) A.cardIcon.Parent=shelf A.cardIcon.ImageTransparency=held and 0 or .6 end
            nameText.Text=held and (held:GetAttribute("Title") or "") or "ДОСТАТЬ ОРУЖИЕ" nameText.Size=UDim2.fromOffset(held and 112 or 170,14)
        end
        if held then
            local melee=held:GetAttribute("Melee")
            local n,stock=melee and 0 or magOf(held),held:GetAttribute("Stock") or 0
            put(magText,"Text",melee and "" or tostring(n)) put(stockText,"Text",melee and "" or tostring(stock))
            put(magText,"TextColor3",rgb(n==0 and P.red or n<=max(1,(held:GetAttribute("Mag") or 0)*.25) and P.amber or P.fg))
            local hot=(held:GetAttribute("LockUntil") or 0)>clockS()
            put(modeText,"Text",hot and "ПЕРЕГРЕВ" or melee and "БЛИЖНИЙ" or n==0 and stock==0 and "НЕТ ПАТРОНОВ" or held:GetAttribute("LoadingUntil") and "ЗАРЯДКА" or held:GetAttribute("Auto") and "АВТО" or "ОДИНОЧН.")
            put(modeText,"TextColor3",rgb((hot or n==0 and stock==0 and not melee) and P.red or P.amber))
        else put(magText,"Text","") put(stockText,"Text","") put(modeText,"Text","") end
    end
    local armed=held~=nil and touch and not A.strip
    put(pads.fire.b,"Visible",armed) put(pads.aim.b,"Visible",armed and not held:GetAttribute("Melee") and held:GetAttribute("Kind")~="grenade") put(pads.reload.b,"Visible",armed and not held:GetAttribute("Melee"))
    put(pads.left.b,"Visible",armed and pads.left.wanted==true and not (G.life and G.life.hot)) put(pads.crouch.b,"Visible",touch and outside and not A.strip)
    if armed then
        local f,l=false,false for _,t in pairs(A.touches) do if t.kind=="fire" then f=true elseif t.kind=="left" then l=true end end
        press(pads.fire,f) press(pads.left,l) press(pads.aim,street.aiming,street.aiming and P.amber or nil)
        press(pads.reload,held:GetAttribute("LoadingUntil")~=nil,held:GetAttribute("LoadingUntil") and P.amber or nil)
    end
    put(pads.view.b,"Visible",touch and street.on and not street.menu and not A.strip and (outside or player:GetAttribute("InApartment")==true)) if pads.view.b.Visible then press(pads.view,set.fp==1,set.fp==1 and P.amber or nil) end
    if pads.crouch.b.Visible then press(pads.crouch,S.crouch,S.crouch and P.amber or nil) put(crouchIcon,"Rotation",S.crouch and 180 or 0) end
    -- crosshair
    local sighted=held~=nil and street.on and not S.scoped and not (S.fp and S.ads>.55 and not held:GetAttribute("Melee") and held:GetAttribute("Kind")~="minigun")
    local mk=S.fp and S.ads>.8 and held and not S.scoped and held:GetAttribute("Mark") or nil
    put(glow,"Visible",mk~=nil) if mk then put(glowRing,"Visible",mk=="holo") end
    put(cross,"Visible",sighted) 
    if sighted then
        local pellets=held:GetAttribute("Pellets") or 1
        local melee=held:GetAttribute("Melee")
        local cone=melee and .01 or Arms.cone(held:GetAttribute("Spread") or .004,pellets,S.ads>.6,S.speed,S.crouch,S.bloom,held:GetAttribute("Hip"),held:GetAttribute("Sharp"),held:GetAttribute("Rest"),held:GetAttribute("Hipk"))
        local px=cone/math.tan(math.rad(camera().FieldOfView/2))*(A.h or 400)/2
        S.gap=S.gap and S.gap+(px-S.gap)*min(1,dt*16) or px
        local g_=floor(3+S.gap+4.5+.5)
        for i,b in ipairs(bars) do put(b,"Visible",not melee) b.Position=UDim2.fromOffset(1+(i==3 and -g_ or i==4 and g_ or 0),1+(i==1 and -g_ or i==2 and g_ or 0)) end
        put(wide,"Visible",pellets>1) if pellets>1 then local d=floor(S.gap*2) wide.Size=UDim2.fromOffset(d,d) for _,b in ipairs(bars) do b.Visible=false end end
        local col=rgb(S.enemy and P.red or P.fg)
        if S.col~=col then S.col=col for _,b in ipairs(bars) do b.BackgroundColor3=col end dot.BackgroundColor3=col wideEdge.Color=col end
    end
    -- hit marker
    local on=now<S.marker and street.on put(mark,"Visible",on)
    if on then
        local kill=S.markKind>=3 local k=clamp((now-S.markFrom)/.09,0,1) local r=(kill and 17 or 12)+(1-k)*(kill and 9 or 5)
        for i,t in ipairs(ticks) do local a=pi/4+i*pi/2 t.Position=UDim2.fromOffset(20+cos(a)*r,20+sin(a)*r) t.Size=UDim2.fromOffset(kill and 14 or 10,kill and 4 or 2.5) t.BackgroundColor3=rgb(kill and P.red or S.markKind==2 and P.amber or P.fg) end
    end
    -- reload
    local till=held and held:GetAttribute("LoadingUntil")
    if till then
        local len=held:GetAttribute("Reload") or 1 local v=clamp(1-(till-clockS())/len,0,1)
        if S.loadFor~=till then S.loadFor=till if not held:GetAttribute("Shells") then own(MAGOUT,.7,1) S.loadMid=true else own(MAGIN,.7,1.1) S.loadMid=false end end
        if S.loadMid and v>.72 then S.loadMid=false own(held:GetAttribute("Long") and BOLT or MAGIN,.8,1) end
        S.loadPart=v put(load_,"Visible",street.on) loadSet(v)
    else S.loadPart=nil S.loadFor=nil put(load_,"Visible",false) end
    for _,o in ipairs(arcs.list) do
        local left=o.t-now put(o.f,"Visible",left>0 and street.on)
        if left>0 then o.f.Rotation=pointAt(o.from) o.f.UIStroke.Transparency=left<.5 and 1-left/.5 or 0 end
    end
    if banner.Visible and now>(A.sayEnd or 0) then banner.Visible=false end
end
function A.tick(dt,outside)
    local now=os.clock()
    fxTick(dt) A.layout()
    for _,f in pairs(A.air) do f.step(dt) end
    A.laser(outside and A.held() or nil)
    if now>(A.slowAt or 0) then A.slowAt=now+.1 if street.on or job.sum or G.start and G.start.on() or G.swat and G.swat.busy() or G.ten and G.ten.on() or G.fight and G.fight.drop() or G.party and G.party.busy() or workspace:GetAttribute("NYDGold") or workspace:GetAttribute("NYDGoldAt") then A.robTick() elseif goal.Visible then line(nil) end if street.on then A.manyAt=(A.manyAt or 0)+1 if A.manyAt%2==0 then lookUp() end if not A.jumpDone and A.mode=="touch" then pcall(jumpSkin) if A.manyAt%20==0 then A.jumpDone=true end end end end
    starsTick(now)
    local ch,hrp,hum=character()
    local held=outside and A.held() or nil
    A.hudTick(dt,outside,held)
    if not street.on or not hum or not hrp then if S.crouch then S.crouch=false end if A.strip then A.closeStrip() end return end
    if A.strip and not outside then A.closeStrip() end
    -- touches that ended without a word (a call came in, the app was left) are dropped here
    for io,t in pairs(A.touches) do
        local e=io.UserInputState
        if e==Enum.UserInputState.End or e==Enum.UserInputState.Cancel then A.touches[io]=nil street.firing=firing()
        elseif t.hold and now>t.hold and t.kind=="card" and not A.strip and (t.last-t.start).Magnitude<14 then t.hold=nil A.openStrip() end
    end
    local cam=camera()
    -- speed on foot: run by pushing the stick to the edge, Shift or the left stick
    local moving=hum.MoveDirection.Magnitude>.35
    local velocity=hrp.AssemblyLinearVelocity S.speed=V3(velocity.X,0,velocity.Z).Magnitude
    local far=S.sprintKey or false
    if A.mode=="touch" then for _,t in pairs(A.touches) do if t.kind=="move" then local d=t.last-t.start if d.Magnitude>58*(A.scaleNow or 1) and d.Y<-.4*d.Magnitude then far=true end end end end
    if A.mode=="pad" and not moving then S.sprintKey=false end
    S.sprint=outside and moving and far and not street.aiming and not street.firing and not street.mouseFire and now>(S.noSprint or 0) or false
    if S.sprint and S.crouch then A.crouch(false) end
    if S.crouch and (hum.Jump or not outside) then A.crouch(false) end
    if S.slide and (now>S.slide or not moving) then S.slide=nil end
    local want=S.crouch and Arms.CROUCH or S.sprint and Arms.SPRINT or held and (S.ads>.5 and Arms.AIM or Arms.RUN) or Arms.WALK
    if S.slide then want=Arms.slide(1-(S.slide-now)/Arms.SLIDE[1]) end
    if (player:GetAttribute("Dazed") or 0)>clockS() then want*=.22 end -- R146: just dragged out of a car
    if G.swat then if G.swat.netted() then want=0 elseif G.swat.on() then want*=1.08 end end -- R104: the squad runs a little faster
    if player:GetAttribute("Carry") then want=min(want,10.5) end -- R108: a safe in his arms
    if abs(hum.WalkSpeed-want)>.05 then hum.WalkSpeed=want end
    if not S.hip or S.hipFor~=hum then S.hip=hum.HipHeight S.hipFor=hum end
    local hip=S.hip-(S.crouch and .365*S.hip or 0)
    if S.hip>0 and abs(hum.HipHeight-hip)>.01 then hum.HipHeight+=(hip-hum.HipHeight)*min(1,dt*13) end
    -- recoil comes back by itself
    S.kick*=exp(-dt*14) S.fovKick*=exp(-dt*9) S.bloom=Arms.bloom(S.bloom,dt,0)
    if now-(S.lastShot or 0)>.09 then local k=exp(-dt*6.5) S.pr*=k S.yr*=k end
    if G.bench and G.bench.on then A.noHands() return end
    do -- first person without a weapon is the camera of Roblox at its shortest distance
        local near=set.fp==1 and not held and not street.scripted and cam.CameraType==Enum.CameraType.Custom
        local loose=near and A.mode~="touch" and (street.menu or A.strip~=nil or player:GetAttribute("InStore")~=nil and player:GetAttribute("InStore")~=false or input:IsKeyDown(Enum.KeyCode.LeftAlt)) or false if loose~=A.modal.Visible then A.modal.Visible=loose end -- the mouse is free in menus, in shops and with Alt
        if near~=(S.near or false) or near and player.CameraMaxZoomDistance>1 then --[[R120: a new start sets the zoom back, the view of the eyes was lost until the next change]] S.near=near if near then player.CameraMinZoomDistance=.5 player.CameraMaxZoomDistance=.5 else player.CameraMaxZoomDistance=26 player.CameraMinZoomDistance=6 hum.CameraOffset=V3() end end
        if near then hum.CameraOffset=V3(0,A.step_(dt),0) end
    end
    if held then if A.modal.Visible then A.modal.Visible=false end
        if not street.scripted then
            street.scripted=true if hum.CameraOffset~=V3() then hum.CameraOffset=V3() end
            local rx,ry=cam.CFrame:ToOrientation()
            street.pitch,street.yaw=clamp(rx,-.6,.6),ry S.pr,S.yr=0,0
            cam.CameraType=Enum.CameraType.Scriptable
        end
        hum.AutoRotate=false
        if A.mode~="touch" then local b=A.strip and Enum.MouseBehavior.Default or Enum.MouseBehavior.LockCenter if input.MouseBehavior~=b then input.MouseBehavior=b end if input.MouseIconEnabled~=(A.strip~=nil) then input.MouseIconEnabled=A.strip~=nil end end
        if A.mode=="pad" then
            local x,y=S.padX or 0,S.padY or 0 local m=min(1,V2(x,y).Magnitude)
            if m>.14 then local k=((m-.14)/.86)^1.9/m*(A.slow or 1)*gain()*dt turn(-x*k*3.6,y*k*2.3) end
        end
        A.assist(dt)
        local ads=street.pose(hum,hrp,held,dt)
        local glass=held:GetAttribute("Glass") and ads>.72 or false S.zoom=held:GetAttribute("Zoom") or 50
        local fp=set.fp==1 S.fp=fp
        if glass~=(S.scoped or false) then
            S.scoped=glass scopeOn(S.scoped,held:GetAttribute("Glass"))
        end
        if glass or fp or S.hid then S.hid=glass or fp for _,p in ipairs(ch:GetDescendants()) do if p:IsA("BasePart") then p.LocalTransparencyModifier=S.hid and 1 or 0 end end end
        local rot=CFrame.fromOrientation(clamp(street.pitch+S.pr,-1.3,1.25),street.yaw+S.yr,0)
        local narrow=clamp((A.w or 800)/(A.h or 400),.5,1)
        local head=hrp.Position+V3(0,1.95,0)
        local offset=rot*V3((1.95-.6*ads)*narrow,.45-.15*ads,(7.4-3.7*ads)*(1.25-.25*narrow))
        if street.ride and not glass then head=hrp.Position+V3(0,2.5,0) offset=rot*V3(1.5*narrow,1.1-.6*ads,(12.5-6*ads)*(1.25-.25*narrow)) end -- R84: out of the window of a car
        if glass then offset=rot*V3(.05,-.1,-.4) end
        if fp then head=hrp.Position+V3(0,1.6,0) offset=V3(0,A.step_(dt),0) end
        local q=A.camParams if not q then q=RaycastParams.new() q.FilterType=Enum.RaycastFilterType.Exclude A.camParams=q end
        if A.camFor~=ch or now>(A.camAt or 0) then A.camFor=ch A.camAt=now+1 q.FilterDescendantsInstances=street.ride and {ch,ny,bag,scene,workspace:FindFirstChild("MidtownPatrol") or ch,G.ride.body or ch} or {ch,ny,bag,scene:FindFirstChild("PoliceCar") or ch,workspace:FindFirstChild("MidtownPatrol") or ch} end
        local wall=not glass and not fp and workspace:Raycast(head,offset,q)
        local eye=wall and head+offset.Unit*max(.06,wall.Distance-.48) or head+offset
        local jolt=G.shake and S.fovKick or 0
        cam.CFrame=CF(eye)*rot*CF(0,0,fp and 0 or jolt*.03)*CA(0,0,S.yr*.35+(jolt>.05 and sin(now*61)*jolt*.0016 or 0))
        local zoom=(glass or fp and not held:GetAttribute("Glass")) and S.zoom or held:GetAttribute("Glass") and 42 or 50
        local fov=(fp and 74 or 70)+(S.sprint and 6 or 0)+(zoom-(fp and 74 or 70))*ads
        cam.FieldOfView=(glass and S.wasGlass~=glass) and zoom or cam.FieldOfView+(fov-cam.FieldOfView)*min(1,dt*13) S.wasGlass=glass
        if jolt>.05 and not glass then cam.FieldOfView=min(90,cam.FieldOfView+jolt*dt*18) end
        if fp and not glass then A.hands(held,cam.CFrame,dt) else A.noHands() end
        hrp.CFrame=CF(hrp.Position)*CA(0,street.yaw,0)
        if now>(A.nearAt or 0) then
            A.nearAt=now+.08
            local n=workspace:Raycast(hrp.Position+V3(0,.6,0),rot.LookVector*(held:GetAttribute("Long") and 3.6 or 2.4),q) A.near=n~=nil and not n.Instance:FindFirstAncestorOfClass("Model")
            local _,hit=aimRay(held:GetAttribute("Range") or 300) local m,h=nil,nil if hit then m,h=humanOf(hit.Instance) end
            S.enemy=h~=nil and h.Health>0 and (m:GetAttribute("Police") or m:GetAttribute("Guard") or m:GetAttribute("Cashier")) and true or false
        end
        S.block+=((A.near and S.ads<.5 and 1 or 0)-S.block)*min(1,dt*11)
        A.pull()
    else
        if street.lastTool then street.release() end
        A.noHands() S.fp=false
        if S.scoped or S.hid then S.scoped=false S.hid=false scopeOn(false) for _,p in ipairs(ch:GetDescendants()) do if p:IsA("BasePart") then p.LocalTransparencyModifier=0 end end end
        if street.scripted then
            street.scripted=false
            cam.CameraType=Enum.CameraType.Custom cam.CameraSubject=hum
        end
        hum.AutoRotate=true S.target=nil A.slow=1 S.want=0
        if A.mode~="touch" and input.MouseBehavior~=Enum.MouseBehavior.Default then input.MouseBehavior=Enum.MouseBehavior.Default end
        if not input.MouseIconEnabled then input.MouseIconEnabled=true end
        cam.FieldOfView=cam.FieldOfView+((S.near and 76 or 70)+(S.sprint and 5 or 0)-cam.FieldOfView)*min(1,dt*8)
        street.aiming=false for io,t in pairs(A.touches) do if t.kind~="move" and t.kind~="card" and t.kind~="done" then A.touches[io]=nil end end street.firing=false
    end
end
function A.leave() -- into the car
    A.noHands() S.fp=false S.near=false
    A.closeStrip() street.clearInput() street.release() street.scripted=false S.crouch=false S.scoped=false scopeOn(false) S.hid=false
    -- Entering a car twice before a pedestrian tick can leave no cached height.
    if S.hipFor and S.hipFor.Parent and type(S.hip)=="number" then S.hipFor.HipHeight=S.hip end
    S.hip,S.hipFor=nil,nil
    local ch=player.Character if ch then for _,p in ipairs(ch:GetDescendants()) do if p:IsA("BasePart") then p.LocalTransparencyModifier=0 end end end
    if remote then remote:FireServer("stance",false) end
    vig.Visible=false S.hurt=0 input.MouseIconEnabled=true
end
function A.reset() A.noHands() S.near=false street.clearInput() street.release() S.crouch=false S.hip=nil S.shown=nil S.scoped=false S.hid=false scopeOn(false) A.jumpDone=nil A.cardFor=nil S.hurt=0 if remote then remote:FireServer("stance",false) end end
-- ===================================================================== settings
local function saveSet()
    if A.saving then return end A.saving=true
    task.delay(1.2,function() A.saving=nil if remote then remote:FireServer("prefs",(set.car+4)*10000+set.look*1000+set.aim*100+set.assist*10+set.left+set.fp*2+4) end end)
end
local function readSet()
    local n=player:GetAttribute("ArmsPrefs")
    if type(n)~="number" or A.saving then return end
    local new=n>=50000 -- R129: 5..8 in front: chosen since the owner's word about the views
    set.car=new and clamp(floor(n/10000)-4,1,4) or 2 set.look,set.aim,set.assist,set.left=clamp(floor(n/1000)%10,1,5),clamp(floor(n/100)%10,1,5),floor(n/10)%10>0 and 1 or 0,n%10%2 A.laid=nil set.fp=new and n%10>=4 and floor(n%10/2)%2 or 1 -- a choice made before R117 was a choice between other things
end
function A.carView(i) if i and i~=set.car then set.car=clamp(i,1,4) saveSet() end return set.car end
function A.view_() set.fp=1-set.fp S.fovKick=0 A.say(set.fp==1 and "ВИД ОТ ПЕРВОГО ЛИЦА" or "ВИД ОТ ТРЕТЬЕГО ЛИЦА",nil,1.2) saveSet() end
player:GetAttributeChangedSignal("ArmsPrefs"):Connect(readSet) readSet()
function A.options()
    return {
        {text=function() return "ОБЗОР ПЕШКОМ   "..set.look.." / 5" end,act=function() set.look=set.look%5+1 saveSet() end},
        {text=function() return "ОБЗОР В ПРИЦЕЛЕ   "..set.aim.." / 5" end,act=function() set.aim=set.aim%5+1 saveSet() end},
        {text=function() return "ПОМОЩЬ ПРИЦЕЛА   "..(set.assist==1 and "ВКЛ" or "ВЫКЛ") end,act=function() set.assist=1-set.assist saveSet() end},
        {text=function() return "ОГОНЬ СЛЕВА   "..(set.left==1 and "ВКЛ" or "ВЫКЛ") end,act=function() set.left=1-set.left A.laid=nil saveSet() end},
        {text=function() return "ВИД ПЕШКОМ   "..(set.fp==1 and "ОТ ПЕРВОГО ЛИЦА" or "ОТ ТРЕТЬЕГО ЛИЦА") end,act=function() A.view_() end},
    }
end
pcall(function() game:GetService("StarterGui"):SetCoreGuiEnabled(Enum.CoreGuiType.Health,false) end)
do local b=Instance.new("TextButton") b.Name="FreeMouse" b.Size=UDim2.fromOffset(1,1) b.BackgroundTransparency=1 b.Text="" b.Modal=true b.Visible=false b.Selectable=false b.Parent=gui A.modal=b end
gui.Parent=player:WaitForChild("PlayerGui")
A.gui=gui A.layout()
player:GetAttributeChangedSignal("OnFoot"):Connect(A.closeStrip)
player:GetAttributeChangedSignal("InStore"):Connect(A.closeStrip)
return A
end
return Arms
