-- R92. AURORA: a restaurant in the tower at the street of the first homes, a place to meet. Nobody shoots here, the bar gives dinner and
-- drinks, whoever feels rich treats everybody. The room and its light come from tools/rooms/aurora.py, the open storey from Region.
local Aurora={}
local V,C,A=Vector3.new,CFrame.new,CFrame.Angles
Aurora.DINNER=150
Aurora.ROUND=60 -- for every guest
Aurora.FED=600 -- seconds in which wounds heal by themselves
Aurora.MUSIC={135242814447458,105647451905847,112264709514001,1845341094,140349625136896} -- the jazz station of the car radio
-- c: R,store,players,spend(p,sum),earned(p,sum),note(p,text),say(p,text),drop() clears weapons, seat(cf,parent)
function Aurora.server(c)
    local S={inside={},fed=setmetatable({},{__mode="k"}),asked=setmetatable({},{__mode="k"})}
    local d=c.R.aurora local Rooms=require(c.store:WaitForChild("Rooms"))
    local model=Instance.new("Model") model.Name="NYDAurora" model.Parent=workspace S.model=model
    local street=d.door*C(0,0,1.6)*A(0,math.pi,0) -- the front looks to the street
    Rooms.raise("front_aurora",street,{parent=model}) Rooms.raise(d.room,d.base,{parent=model}):SetAttribute("Suite",true)
    for _,q in ipairs({{0,15.9,0,67,1,43},{0,-.95,0,67,.9,43},{0,7.5,21.4,67,17,.8},{-33.4,7.5,0,.8,17,43},{33.4,7.5,0,.8,17,43}}) do local p=Instance.new("Part") p.Name="Wall" p.Anchored=true p.Size=V(q[4],q[5],q[6]) p.CFrame=d.base*C(q[1],q[2],q[3]) p.Color=Color3.fromRGB(40,38,36) p.Material=Enum.Material.Concrete p.Parent=model end
    local function root(p) local ch=p.Character local r,h=ch and ch:FindFirstChild("HumanoidRootPart"),ch and ch:FindFirstChildOfClass("Humanoid") if r and h and h.Health>0 then return r,h end end
    local function here(p) return p:GetAttribute("InStore")==true and p:GetAttribute("Room")=="aurora" end
    S.here=here
    local function spot(cf,name,action,object,o)
        local p=Instance.new("Part") p.Name=name p.Size=V(1,1,1) p.CFrame=cf p.Transparency=1 p.Anchored=true p.CanCollide=false p.CanTouch=false p.CanQuery=false p.Parent=model
        local q=Instance.new("ProximityPrompt") q.Name=name q.ActionText=action q.ObjectText=object q.MaxActivationDistance=o.reach or 8 q.HoldDuration=o.hold or .2 q.RequiresLineOfSight=false q.Style=Enum.ProximityPromptStyle.Custom q.KeyboardKeyCode=o.key or Enum.KeyCode.E if o.offset then q.UIOffset=o.offset end q.Parent=o.on or p
        return q,p
    end
    local function mark(key) return Rooms.mark(d.room,d.base,key) end
    local function move(p,cf) local r=root(p) if r and not r.Anchored then r.AssemblyLinearVelocity=Vector3.zero r.Anchored=true r.CFrame=cf task.delay(.4,function() if r.Parent and p:GetAttribute("OnFoot") then r.Anchored=false end end) end end
    local enter,door=spot(Rooms.mark("front_aurora",street,"door"),"AuroraDoor","Подняться","AURORA  •  ресторан, 14 этаж",{reach=9,hold=.3})
    enter.Triggered:Connect(function(p) S.enter(p) end)
    function S.enter(p)
        local r,h=root(p) if not r or p:GetAttribute("OnFoot")~=true or p:GetAttribute("InStore") or p:GetAttribute("InApartment") or (r.Position-door.Position).Magnitude>16 then return false end
        if (p:GetAttribute("Wanted") or 0)>0 then c.note(p,"С РОЗЫСКОМ НЕ ПУСКАЮТ  •  ОТОРВИТЕСЬ ОТ ПОЛИЦИИ") return false end
        h:UnequipTools() p:SetAttribute("Room","aurora") p:SetAttribute("InStore",true) local cf=mark("in") move(p,C(cf.Position)*(d.base-d.base.Position)*C(math.random()*4-2,0,0)) return true
    end
    function S.leave(p) if not here(p) then return end local _,h=root(p) if h then h.Sit=false end p:SetAttribute("InStore",false) p:SetAttribute("Room",nil) move(p,Rooms.mark("front_aurora",street,"out")*A(0,math.pi,0)) end
    spot(mark("out"),"AuroraOut","Спуститься на улицу","AURORA",{reach=8,hold=.3}).Triggered:Connect(function(p) S.leave(p) end)
    local function guests() local t={} for _,p in ipairs(c.players()) do if here(p) and root(p) then t[#t+1]=p end end return t end
    S.guests=guests
    local function feed(p) S.fed[p]=os.clock()+Aurora.FED p:SetAttribute("Fed",workspace:GetServerTimeNow()+Aurora.FED) local _,h=root(p) if h then h.Health=h.MaxHealth end end
    local function near(p,at,far) local r=root(p) return r and here(p) and (r.Position-at).Magnitude<far end
    local bar=mark("bar").Position
    function S.dine(p)
        if not near(p,bar,16) then return "far" end if (S.fed[p] or 0)-os.clock()>Aurora.FED-20 then c.note(p,"ВЫ ТОЛЬКО ЧТО ПОУЖИНАЛИ") return "full" end
        if not c.spend(p,Aurora.DINNER) then c.note(p,"УЖИН СТОИТ $"..Aurora.DINNER) return "cash" end feed(p) c.note(p,"ПРИЯТНОГО АППЕТИТА  •  10 МИНУТ РАНЫ ЗАЖИВАЮТ САМИ") return true
    end
    function S.treat(p) -- a round for everybody who is here; the second press pays
        if not near(p,bar,16) then return "far" end local t=guests() local sum=Aurora.ROUND*#t local a=S.asked[p]
        if #t<2 then c.note(p,"ВЫ ЗДЕСЬ ОДИН  •  ПОЗОВИТЕ ДРУЗЕЙ") return "alone" end
        if not a or a.n~=#t or os.clock()-a.t>9 then S.asked[p]={n=#t,t=os.clock()} c.note(p,"УГОСТИТЬ "..#t.." ГОСТЕЙ ЗА $"..sum.."?  НАЖМИТЕ ЕЩЁ РАЗ") return "ask" end
        S.asked[p]=nil if not c.spend(p,sum) then c.note(p,"НЕ ХВАТАЕТ ДЕНЕГ") return "cash" end
        for _,q in ipairs(t) do feed(q) c.note(q,string.upper(p.DisplayName or p.Name).." УГОЩАЕТ ВСЕХ!") end if S.net then for _,q in ipairs(t) do S.net:FireClient(q,"cheers",p.UserId) end end return true
    end
    local dine,barPart=spot(mark("bar"),"AuroraDine","Поужинать  •  $"..Aurora.DINNER,"Стойка AURORA",{reach=11}) dine.Triggered:Connect(function(p) S.dine(p) end)
    spot(mark("bar"),"AuroraTreat","Угостить всех  •  $"..Aurora.ROUND.." за гостя","Стойка AURORA",{reach=11,key=Enum.KeyCode.F,offset=Vector2.new(0,76),on=barPart}).Triggered:Connect(function(p) S.treat(p) end)
    S.seats=0 for i=1,60 do for _,k in ipairs({"seat","stool"}) do local cf=Rooms.mark(d.room,d.base,k..i) if cf then S.seats+=1 c.seat(cf,model) end end end
    do local cf=mark("piano") if cf then c.seat(cf,model) end end
    local n=Instance.new("RemoteEvent") n.Name="AuroraNet" n.Parent=c.store S.net=n
    task.spawn(function() -- the man behind the bar
        local cast=game:GetService("ReplicatedStorage"):WaitForChild("NYDSellerCast",120) local src=cast and cast:WaitForChild("Seller2",60) if not src then return end
        local b=src:Clone() b.Name="Официант" local h=b:FindFirstChildOfClass("Humanoid") if not h then return end h.DisplayDistanceType=Enum.HumanoidDisplayDistanceType.None h.MaxHealth=1e9 h.Health=1e9 b.HumanoidRootPart.Anchored=true b:PivotTo(mark("clerk")) b.Parent=model
        local idle=Instance.new("Animation") idle.AnimationId="rbxassetid://507766666" local an=h:FindFirstChildOfClass("Animator") or Instance.new("Animator",h) local ok,tr=pcall(an.LoadAnimation,an,idle) if ok then tr.Looped=true tr:Play() end
    end)
    -- wounds of the well-fed heal
    function S.tick() local t=os.clock() for p,till in pairs(S.fed) do if t>till or not p.Parent then S.fed[p]=nil if p.Parent then p:SetAttribute("Fed",nil) end else local _,h=root(p) if h and h.Health<h.MaxHealth then h.Health=math.min(h.MaxHealth,h.Health+1.2) end end end end
    if not c.still then task.spawn(function() while true do task.wait(1) S.tick() end end) end
    return S
end
-- client: the music of the room, the glasses in the air. c: G,player,mix,message(text)
function Aurora.client(c)
    local K={} local player=c.player local sound
    local function here() return player:GetAttribute("InStore")==true and player:GetAttribute("Room")=="aurora" end
    local function play()
        if here() and not sound then
            sound=Instance.new("Sound") sound.Name="AuroraJazz" sound.Volume=0 local i=math.random(#Aurora.MUSIC) sound.SoundId="rbxassetid://"..string.format("%d",Aurora.MUSIC[i]) sound.Parent=game:GetService("SoundService") sound:Play()
            sound.Ended:Connect(function() i=i%#Aurora.MUSIC+1 if sound then sound.SoundId="rbxassetid://"..string.format("%d",Aurora.MUSIC[i]) sound:Play() end end)
            game:GetService("TweenService"):Create(sound,TweenInfo.new(1.6),{Volume=c.G.muted and 0 or .22}):Play()
        elseif not here() and sound then local s=sound sound=nil s:Destroy() end
    end
    K.play=play for _,k in ipairs({"InStore","Room"}) do player:GetAttributeChangedSignal(k):Connect(play) end
    function K.cheers(id) -- gold paper over the room
        local who for _,p in ipairs(game:GetService("Players"):GetPlayers()) do if p.UserId==id then who=p end end local ch=(who or player).Character local r=ch and ch:FindFirstChild("HumanoidRootPart") if not r then return end
        local at=Instance.new("Attachment") at.Position=V(0,4,0) at.Parent=r local e=Instance.new("ParticleEmitter") e.Texture="rbxasset://textures/particles/sparkles_main.dds" e.Rate=0 e.Lifetime=NumberRange.new(1.6,2.8) e.Speed=NumberRange.new(9,18) e.SpreadAngle=Vector2.new(70,70) e.Acceleration=V(0,-11,0) e.Drag=1.4 e.RotSpeed=NumberRange.new(-200,200) e.LightEmission=.6
        e.Color=ColorSequence.new(Color3.fromRGB(255,214,120),Color3.fromRGB(255,240,210)) e.Size=NumberSequence.new({NumberSequenceKeypoint.new(0,.5),NumberSequenceKeypoint.new(1,.12)}) e.Parent=at e:Emit(90) game:GetService("Debris"):AddItem(at,4) if c.mix and c.mix.chime then pcall(function() c.mix:chime() end) end
    end
    task.spawn(function() local net=game:GetService("ReplicatedStorage"):WaitForChild("Apex"):WaitForChild("AuroraNet",120) if net then net.OnClientEvent:Connect(function(op,a) if op=="cheers" then K.cheers(a) end end) end end)
    -- the room is not drawn for those who are far from it
    task.spawn(function()
        local model=workspace:WaitForChild("NYDAurora",120) local room=model and model:WaitForChild("Room_room_aurora",60) if not room then return end local at=room:GetPivot().Position K.room=room
        local function see() local cam=workspace.CurrentCamera local near=here() or cam and (cam.CFrame.Position-at).Magnitude<260 local to=near and model or nil if room.Parent~=to then room.Parent=to end end
        K.see=see player:GetAttributeChangedSignal("InStore"):Connect(see) player:GetAttributeChangedSignal("Room"):Connect(see) while true do task.wait(1) pcall(see) end
    end)
    play() return K
end
return Aurora
