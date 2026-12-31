-- R146. A gunfight that is worth having. Whoever has stars has a price on his head, and anybody may earn it; the one who was beaten sees by
-- whom, with what and how much life was left, and has a minute and a half for his revenge; three in a row make a name for oneself; every
-- armed one put out of action gives a little armour back, so one goes on instead of hiding. A slide out of a run, the whistle of a bullet
-- that passed by, the number of what one has done. And every ten minutes a crate comes down on a parachute somewhere near: with guards round it,
-- on everybody's map, for whoever opens it.
-- Who may hurt whom stays with module Gang (and Swat); the money, the prices and the crate are decided by the server.
local Fight={}
local V,C,A=Vector3.new,CFrame.new,CFrame.Angles
local floor,ceil,min,max,clamp,abs=math.floor,math.ceil,math.min,math.max,math.clamp,math.abs
Fight.HEAD={500,1200,2500,4500,8000} -- by stars: what the city pays to whoever puts him out of action
Fight.STREAK={[3]=500,[5]=1500,[7]=3000,[10]=6000}
Fight.REVENGE=500
Fight.FOE=90 -- seconds in which the revenge counts
Fight.SPOIL={armor=15,health=12,cap=60} -- for every armed one put out of action
Fight.AGAIN=600 -- the same head pays again after ten minutes
-- the crate
Fight.FIRST,Fight.PAUSE=210,{540,840}
Fight.CALL,Fight.FALL,Fight.STAY=25,16,420
Fight.PAY,Fight.EACH,Fight.MOST=6000,2500,20000
Fight.HOLD=4.5
Fight.GIFT={"ak","rifle","saiga","belt","tigr","six","thompson"}
local function rgb(h) return Color3.fromRGB(floor(h/65536)%256,floor(h/256)%256,h%256) end
local function cash(n) return "$"..tostring(floor(n)):reverse():gsub("(%d%d%d)","%1,"):reverse():gsub("^,","") end
Fight.cash=cash
function Fight.price(stars,bounty) return (Fight.HEAD[clamp(floor(stars or 0),0,5)] or 0)+(bounty or 0) end
-- how near a bullet has passed a head: the distance of a point from the way between two others
function Fight.miss(from,to,at) local d=to-from local l=d.Magnitude if l<.01 then return (at-from).Magnitude end local u=clamp((at-from):Dot(d)/(l*l),0,1) return (from+d*u-at).Magnitude,u*l end
-- ---------- the crate itself: on the server where it stands, on the devices while it comes down
function Fight.crate(parent,cf)
    local m=Instance.new("Model") m.Name="NYDCrate"
    local function part(n,size,at,color,mat,shape) local p=Instance.new("Part") p.Name=n p.Size=size p.CFrame=cf*at p.Color=rgb(color) p.Material=mat or Enum.Material.Metal if shape then p.Shape=shape end p.Anchored=true p.CanTouch=false p.TopSurface=Enum.SurfaceType.Smooth p.BottomSurface=Enum.SurfaceType.Smooth p.Parent=m return p end
    local body=part("Body",V(6,3.6,4),C(0,1.95,0),0x3E4A3A) m.PrimaryPart=body
    part("Pallet",V(6.6,.32,4.6),C(0,.16,0),0x6E5638,Enum.Material.WoodPlanks)
    for _,x in ipairs({-1,1}) do for _,z in ipairs({-1,1}) do part("Post",V(.34,3.8,.34),C(x*2.95,1.97,z*1.95),0x20262A) end part("Band",V(.42,3.72,4.14),C(x*1.35,1.97,0),0xE0A92E,Enum.Material.Fabric).CanCollide=false end
    for _,z in ipairs({-1,1}) do part("Rail",V(6.1,.28,.3),C(0,3.72,z*1.95),0x20262A) part("Rail",V(6.1,.28,.3),C(0,.42,z*1.95),0x20262A) part("Latch",V(.7,.9,.14),C(0,2.5,z*2.06),0xC9CED3).CanCollide=false end
    part("Lid",V(5.6,.12,3.6),C(0,3.8,0),0x49574A)
    m.Parent=parent return m
end
-- ================================================================================================ server
-- c: R,store,players(),place(p),stars(p),Economy,Guards,near(at) -> a free spot of pavement,pick(p,kind),title(kind),rootOf(p),mates(p,q),note(p,text),event(p,kind),now,rnd
function Fight.server(c)
    local now=c.now or os.clock local rnd=c.rnd or Random.new()
    local function weak() return setmetatable({},{__mode="k"}) end
    local S={run=weak(),foe=weak(),hits=weak(),paid=weak(),told=weak(),next=now()+Fight.FIRST,count=0}
    local feed=Instance.new("RemoteEvent") feed.Name="FightFeed" feed.Parent=c.store
    local function tell(p,...) if p.Parent then feed:FireClient(p,...) end end
    local function all(...) for _,p in ipairs(c.players()) do tell(p,...) end end
    S.tell,S.all=tell,all
    function S.price(p) return Fight.price(c.stars(p),p:GetAttribute("Bounty")) end
    -- p has put an armed one out of action (module Gang and the police ask)
    function S.spoil(p)
        local _,h=c.rootOf(p) if not h or h.Health<=0 then return end
        local a=p:GetAttribute("Armor") or 0 local add=min(Fight.SPOIL.armor,max(0,Fight.SPOIL.cap-a)) if add>0 then p:SetAttribute("Armor",a+add) end
        h.Health=min(h.MaxHealth,h.Health+Fight.SPOIL.health) tell(p,"spoil",add) return add
    end
    function S.hit(p,q) local t=S.hits[q] or weak() S.hits[q]=t t[p]=now() end
    -- q was put out of action by p. again: the same one a short while ago (module Gang). Returns what the head was worth and what comes on top
    function S.fell(p,q,again,officer)
        local t=now() local stars=c.stars(q) local head,more=0,0
        local pr,ph=c.rootOf(p) local qr=c.rootOf(q) local tool=p.Character and p.Character:FindFirstChildWhichIsA("Tool") local kind=tool and tool:GetAttribute("Kind")
        local far=pr and qr and p:GetAttribute("OnFoot") and q:GetAttribute("OnFoot") and (pr.Position-qr.Position).Magnitude or nil
        tell(q,"by",p.DisplayName,p.UserId,kind and c.title(kind) or nil,far and floor(far*.28+.5) or nil,ph and floor(ph.Health+(p:GetAttribute("Armor") or 0)) or nil)
        S.run[q]=nil q:SetAttribute("Run",nil)
        if not officer then
            local seen=S.paid[p] or {} S.paid[p]=seen
            if stars>0 and (seen[q.UserId] or -1e9)<=t-Fight.AGAIN then head=Fight.HEAD[clamp(stars,1,5)] seen[q.UserId]=t end
        end
        local foe=S.foe[p] if foe and foe.q==q and t<foe.till then S.foe[p]=nil if not again then more+=Fight.REVENGE tell(p,"revenge",q.DisplayName) end end
        S.foe[q]={q=p,till=t+Fight.FOE}
        if not again then
            local n=(S.run[p] or 0)+1 S.run[p]=n p:SetAttribute("Run",n>=3 and n or nil)
            if Fight.STREAK[n] or n>10 and n%5==0 then more+=Fight.STREAK[n] or 6000 all("streak",p.DisplayName,p.UserId,n) end
        end
        for o,at in pairs(S.hits[q] or {}) do if o~=p and o.Parent and t-at<15 and not again then local sum=150+floor(head*.25) c.Economy.add(o,sum,"bounty") tell(o,"assist",q.DisplayName,sum) end end S.hits[q]=nil
        S.spoil(p) return head,more
    end
    -- ---------- the crate
    local folder=Instance.new("Folder") folder.Name="NYDDrop" folder.Parent=workspace
    function S.show() local k=S.drop workspace:SetAttribute("NYDDrop",k and game:GetService("HttpService"):JSONEncode({x=floor(k.at.X*10)/10,y=floor(k.at.Y*10)/10,z=floor(k.at.Z*10)/10,w=k.yaw,t=k.land,d=k.down or nil,e=k.leave}) or nil) end
    local function clock() return c.server and c.server() or workspace:GetServerTimeNow() end
    function S.call(cf)
        if S.drop then return end
        if not cf then
            local list={} for _,p in ipairs(c.players()) do local at=c.place(p) if at and not p:GetAttribute("InApartment") and not p:GetAttribute("InParking") and not p:GetAttribute("InStore") and not p:GetAttribute("Jail") and not p:GetAttribute("InScene") and at.Y<120 then list[#list+1]=at end end
            if #list==0 then return end cf=c.near(list[rnd:NextInteger(1,#list)]) if not cf then return end
        end
        local _,yaw=cf:ToOrientation() local ground=cf*C(0,-3.3,0)
        local k={at=ground.Position,cf=ground,yaw=yaw,land=clock()+Fight.CALL+Fight.FALL,leave=clock()+Fight.CALL+Fight.FALL+Fight.STAY} S.drop=k S.count+=1 S.show() all("drop",ceil(Fight.CALL+Fight.FALL)) return k
    end
    function S.close(why) local k=S.drop if not k then return end S.drop=nil S.show() if k.g then local g=k.g if c.Guards.alive(g)==0 then c.Guards.remove(g) else g.once=true task.delay(45,function() c.Guards.remove(g) end) end end if k.m then k.m:Destroy() end S.next=now()+rnd:NextInteger(Fight.PAUSE[1],Fight.PAUSE[2]) if why then all("dropend",why) end end
    function S.land()
        local k=S.drop k.down=true local n=#c.players() local count=min(5,2+n)
        local guns={"rifle","shotgun","rifle","pistol","rifle"} local posts={}
        for i=1,count do local a=(i-1)/count*math.pi*2+.5 posts[i]={cf=k.cf*C(math.sin(a)*8.5,3.2,math.cos(a)*3.2+(math.cos(a)<0 and -2.6 or 2.6)),gun=guns[i],look="thug"} end
        k.g=c.Guards.group({at=k.at,posts=posts,reach=18,hear=66,cap=1,stars=0,near=420,once=true,tag="",look="thug"})
        k.m=Fight.crate(folder,k.cf)
        local q=Instance.new("ProximityPrompt") q.Name="OpenCrate" q.ActionText="Вскрыть" q.ObjectText="Груз с парашюта" q.HoldDuration=Fight.HOLD q.MaxActivationDistance=10 q.RequiresLineOfSight=false q.Style=Enum.ProximityPromptStyle.Custom q.KeyboardKeyCode=Enum.KeyCode.E q.GamepadKeyCode=Enum.KeyCode.ButtonY q.Parent=k.m.PrimaryPart
        q.Triggered:Connect(function(p) S.open(p) end) S.show() all("landed")
    end
    function S.worth() return min(Fight.MOST,Fight.PAY+Fight.EACH*max(0,#c.players()-1)) end
    function S.open(p)
        local k=S.drop local r,h=c.rootOf(p) if not k or not k.m or k.done or not r or not h or h.Health<=0 or p:GetAttribute("OnFoot")~=true or (r.Position-k.at).Magnitude>16 then return end
        if k.g and c.Guards.alive(k.g)>0 then c.note(p,"СНАЧАЛА УБЕРИТЕ ОХРАНУ: ОСТАЛОСЬ "..c.Guards.alive(k.g)) return end
        k.done=true local sum=S.worth() c.Economy.add(p,sum,"crate") p:SetAttribute("Armor",100)
        local kind=Fight.GIFT[rnd:NextInteger(1,#Fight.GIFT)] pcall(c.pick,p,kind) tell(p,"crate",sum,c.title(kind))
        for _,o in ipairs(c.players()) do local at=o~=p and c.mates(p,o) and c.place(o) if at and (at-k.at).Magnitude<90 then local part=floor(sum*.5) c.Economy.add(o,part,"crate") o:SetAttribute("Armor",100) tell(o,"crate",part) end end
        if c.event then c.event(p,"crate") end for _,o in ipairs(c.players()) do if o~=p then tell(o,"taken",p.DisplayName,sum) end end S.close() return sum
    end
    -- ---------- once a second
    function S.tick(t)
        for _,p in ipairs(c.players()) do
            local n=S.price(p) n=n>0 and n or nil if p:GetAttribute("Price")~=n then p:SetAttribute("Price",n) end
            if c.stars(p)>=4 and (S.told[p] or -1e9)<t-240 then S.told[p]=t for _,o in ipairs(c.players()) do if o~=p then tell(o,"wanted",p.DisplayName,c.stars(p),n) end end tell(p,"hunted",n) end
        end
        local k=S.drop if not k then if t>=S.next then if not S.call() then S.next=t+45 end end return end
        local at=clock() if not k.down then if at>=k.land then S.land() end elseif at>=k.leave then S.close("late") end
    end
    if not c.manual then task.spawn(function() while true do task.wait(1) local ok,err=pcall(S.tick,now()) if not ok and not S.bad then S.bad=true warn("[NYD] fight: "..tostring(err)) end end end) end
    return S
end
-- ================================================================================================ the device
-- c: G,R,player,street,arms,say(a,b,sec,color),row(text),chime(),character(),one(id,at,volume,speed,far) a sound at a place,cam()
function Fight.client(c)
    local G,player,street=c.G,c.player,c.street
    local K={numbers={},shown=0,whistles=0}
    local gui=Instance.new("ScreenGui") gui.Name="NYDFight" gui.ResetOnSpawn=false gui.IgnoreGuiInset=true gui.DisplayOrder=7 gui.Parent=player:WaitForChild("PlayerGui")
    -- ---------- what one has done: a number that goes up and fades
    for i=1,10 do
        local t=Instance.new("TextLabel") t.Name="Hit"..i t.BackgroundTransparency=1 t.AnchorPoint=Vector2.new(.5,.5) t.Size=UDim2.fromOffset(120,30) t.Font=Enum.Font.GothamBlack t.TextSize=20 t.TextStrokeTransparency=.35 t.Visible=false t.Parent=gui K.numbers[i]={t=t,till=0}
    end
    function K.number(at,n,kind) -- kind: 1 body, 2 head, 3 out of action, 4 by the head
        if not n or n<1 then return end local t=os.clock() local o
        for _,q in ipairs(K.numbers) do if q.till>t and q.at and (q.at-at).Magnitude<5 and t-q.t0<.16 then o=q n+=q.n kind=max(kind,q.kind) end end -- the pellets of one shot are one number
        if not o then K.shown=K.shown%#K.numbers+1 o=K.numbers[K.shown] o.side=(math.random()-.5)*46 end
        o.at,o.n,o.kind,o.t0,o.till=at,n,kind,t,t+.8 o.t.Text=tostring(floor(n+.5)) o.t.TextColor3=rgb(kind>=3 and 0xFF5A46 or kind==2 and 0xFFC24A or 0xF4F7FA) o.t.TextSize=kind>=3 and 27 or kind==2 and 25 or 20
    end
    -- ---------- somebody else's bullet: the whistle past the ear
    function K.passed(from,to,uid)
        local _,r=c.character() if not r or not street.on or uid==player.UserId then return end
        local d,along=Fight.miss(from,to,r.Position+V(0,1.4,0)) local t=os.clock()
        if d<7 and (along or 0)>12 and t>(K.whistleAt or 0) then K.whistleAt=t+.07 K.whistles+=1 local way=(to-from).Unit c.one(132176641904643,r.Position+way:Cross(V(0,1,0))*(math.random()<.5 and 2 or -2),.55,2.5+math.random()*.5,60) K.press=min(1,(K.press or 0)+.3) return d end
    end
    -- ---------- who has beaten me
    local card,foe
    function K.foe() return foe and os.clock()<foe.till and foe.uid or nil end
    function K.words() local k=K.last if k and os.clock()-k.t<4 then return k.text end end
    local on={}
    function on.by(name,uid,gun,far,left)
        foe={uid=uid,name=name,till=os.clock()+Fight.FOE}
        local text=(gun and gun or "БЕЗ ОРУЖИЯ")..(far and "  •  "..far.." М" or "")..(left and "  •  У НЕГО ОСТАЛОСЬ "..left or "") K.last={t=os.clock(),text=text,name=name}
        if card then card:Destroy() end card=Instance.new("Frame") card.Name="Beaten" card.AnchorPoint=Vector2.new(.5,0) card.Position=UDim2.fromScale(.5,.4) card.Size=UDim2.fromOffset(350,70) card.BackgroundColor3=rgb(0x14181E) card.BackgroundTransparency=.12 card.BorderSizePixel=0 card.Parent=gui
        local u=Instance.new("UICorner") u.CornerRadius=UDim.new(0,14) u.Parent=card local e=Instance.new("UIStroke") e.Color=rgb(0xFF5A46) e.Thickness=2 e.Parent=card
        for i,q in ipairs({{"ВАС ВЫВЕЛ ИЗ СТРОЯ "..name,14,0xFFFFFF,8},{text,12,0xC9D2DA,29},{"РЕВАНШ: +"..cash(Fight.REVENGE).."  •  ОН НА КАРТЕ ПОЛТОРЫ МИНУТЫ",11,0xFFC24A,47}}) do local t=Instance.new("TextLabel") t.Name="Line"..i t.BackgroundTransparency=1 t.Position=UDim2.fromOffset(8,q[4]) t.Size=UDim2.new(1,-16,0,18) t.Font=i==1 and Enum.Font.GothamBlack or Enum.Font.GothamBold t.Text=q[1] t.TextSize=q[2] t.TextColor3=rgb(q[3]) t.TextTruncate=Enum.TextTruncate.AtEnd t.Parent=card end
        local mine=card task.delay(6.5,function() if card==mine then card:Destroy() card=nil end end)
    end
    function on.revenge(name) foe=nil c.say("РЕВАНШ: "..name,"+"..cash(Fight.REVENGE),3,0xFFC24A) c.chime() end
    function on.streak(name,uid,n) if uid==player.UserId then c.say("СЕРИЯ: "..n.." ПОДРЯД","+"..cash(Fight.STREAK[n] or 6000).."  •  ЗА ВАС ДАЮТ БОЛЬШЕ",3.4,0xFFC24A) c.chime() else c.row(name..": серия из "..n) end end
    function on.assist(name,sum) c.say("ПОМОГЛИ ВЫВЕСТИ ИЗ СТРОЯ: "..name,"+"..cash(sum),2.6,0x9BE36C) end
    function on.spoil(n) K.spoil={t=os.clock(),n=n} end
    function on.wanted(name,stars,sum) c.say("ОХОТА: "..name.."  "..string.rep("★",stars),"ЗА НЕГО ДАЮТ "..cash(sum or 0).."  •  ОН НА КАРТЕ",4.4,0xFF6A4C) end
    function on.hunted(sum) c.say("ЗА ВАШУ ГОЛОВУ ДАЮТ "..cash(sum or 0),"ВЗЯТЬ ЕЁ МОЖЕТ ЛЮБОЙ ИГРОК",4.4,0xFF6A4C) end
    function on.drop(sec) c.say("ГРУЗ НА ПАРАШЮТЕ","СЯДЕТ ЧЕРЕЗ "..sec.." С  •  МЕСТО НА КАРТЕ",4.6,0xE0A92E) c.chime() end
    function on.landed() c.say("ГРУЗ НА ЗЕМЛЕ","ДЕНЬГИ, БРОНЯ И ОРУЖИЕ  •  ТАМ ОХРАНА",3.6,0xE0A92E) end
    function on.crate(sum,gun) c.say("ГРУЗ ВАШ: +"..cash(sum),"БРОНЯ 100"..(gun and "  •  "..gun or ""),4.4,0x9BE36C) c.chime() end
    function on.taken(name,sum) c.row(name.." забрал груз: "..cash(sum)) end
    function on.dropend() c.row("Груз увезли: его никто не взял") end
    K.on=on
    task.spawn(function() local e=c.store:WaitForChild("FightFeed",90) if e then e.OnClientEvent:Connect(function(op,...) if on[op] then on[op](...) end end) end end)
    -- ---------- the crate in the air, its parachute and the red smoke that shows the place
    local now_=c.server or function() return workspace:GetServerTimeNow() end
    local drop,model,sail,cords,smoke
    local function wipe() if model then model:Destroy() model=nil end if smoke then smoke:Destroy() smoke=nil end sail=nil cords=nil end
    local function read()
        local s=workspace:GetAttribute("NYDDrop") local ok,t=pcall(function() return s and game:GetService("HttpService"):JSONDecode(s) end) t=ok and type(t)=="table" and t or nil
        if not t or not drop or t.t~=drop.t then wipe() end drop=t if t and t.d and model then model:Destroy() model=nil sail=nil end
    end
    workspace:GetAttributeChangedSignal("NYDDrop"):Connect(read) read()
    function K.drop() return drop end
    function K.pins(out) if drop then out[#out+1]={key="drop",icon="star",color=0xE0A92E,name=drop.d and "ГРУЗ" or "ГРУЗ: "..max(0,ceil(drop.t-now_())).." С",x=drop.x,z=drop.z} end end
    function K.goal(pos)
        local k=drop if not k then return end local at=V(k.x,k.y+2,k.z) local far=(at-pos).Magnitude if far>(k.d and 900 or 700) then return end
        if not k.d then return "ГРУЗ САДИТСЯ",max(0,ceil(k.t-now_())).." С",tostring(floor(far*.28+.5)).." м",at,nil,0xE0A92E end
        return "ГРУЗ С ПАРАШЮТА",far<70 and "УБЕРИТЕ ОХРАНУ И ВСКРОЙТЕ" or "ДЕНЬГИ, БРОНЯ, ОРУЖИЕ",tostring(floor(far*.28+.5)).." м",at,nil,0xE0A92E
    end
    local function flare()
        smoke=Instance.new("Part") smoke.Name="NYDFlare" smoke.Anchored=true smoke.CanCollide=false smoke.CanQuery=false smoke.CanTouch=false smoke.CastShadow=false smoke.Size=V(.22,.22,1) smoke.Color=rgb(0xC23A2C) smoke.Material=Enum.Material.SmoothPlastic
        smoke.CFrame=C(drop.x,drop.y+.12,drop.z)*A(0,drop.w or 0,0)*C(4.6,0,1.4)
        local e=Instance.new("ParticleEmitter") e.Texture="rbxassetid://126272360167807" e.FlipbookLayout=Enum.ParticleFlipbookLayout.Grid2x2 e.FlipbookMode=Enum.ParticleFlipbookMode.Random e.FlipbookStartRandom=true
        e.Color=ColorSequence.new(rgb(0xE24A38),rgb(0x8E4A44)) e.Rate=(G.quality or 2)>1 and 9 or 5 e.Lifetime=NumberRange.new(5,7) e.Speed=NumberRange.new(9,12) e.SpreadAngle=Vector2.new(7,7) e.Acceleration=V(1.2,.6,0) e.Rotation=NumberRange.new(0,360) e.RotSpeed=NumberRange.new(-20,20) e.EmissionDirection=Enum.NormalId.Top
        e.Size=NumberSequence.new({NumberSequenceKeypoint.new(0,1.2),NumberSequenceKeypoint.new(1,12)}) e.Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,.35),NumberSequenceKeypoint.new(.6,.62),NumberSequenceKeypoint.new(1,1)}) e.Parent=smoke
        local l=Instance.new("PointLight") l.Color=rgb(0xFF5A40) l.Range=16 l.Brightness=1.6 l.Parent=smoke smoke.Parent=c.parent
    end
    local function chute()
        model=Fight.crate(c.parent,C(0,900,0)) for _,p in ipairs(model:GetChildren()) do p.CanCollide=false p.CanQuery=false end
        sail={} for i=0,5 do for j=0,1 do local a=i/6*math.pi*2 local p=Instance.new("Part") p.Anchored=true p.CanCollide=false p.CanQuery=false p.CanTouch=false p.Material=Enum.Material.Fabric p.Color=rgb((i+j)%2==0 and 0xD9DDD2 or 0xC2542F) p.Size=j==0 and V(9.6,.3,6.6) or V(5.4,.3,5) p.Name="Sail"
            local at=j==0 and C(0,17,0)*A(0,a,0)*C(0,0,-7)*A(-.62,0,0) or C(0,20,0)*A(0,a+.52,0)*C(0,0,-2.4)*A(-.2,0,0) p.Parent=model sail[#sail+1]={p=p,at=at} end end
        for i=0,3 do local a=i/4*math.pi*2+.78 local top=V(math.sin(a)*8.6,15.2,math.cos(a)*8.6) local low=V(math.sin(a)*2.6,3.8,math.cos(a)*1.9) local p=Instance.new("Part") p.Anchored=true p.CanCollide=false p.CanQuery=false p.CanTouch=false p.CastShadow=false p.Color=rgb(0x23282C) p.Material=Enum.Material.Fabric p.Size=V(.1,.1,(top-low).Magnitude) p.Name="Cord" p.Parent=model sail[#sail+1]={p=p,at=CFrame.lookAt((top+low)/2,top)} end
        local base=model.PrimaryPart.CFrame*C(0,-1.95,0) for _,p in ipairs(model:GetChildren()) do if p.Name~="Sail" and p.Name~="Cord" then sail[#sail+1]={p=p,at=base:ToObjectSpace(p.CFrame)} end end
    end
    -- ---------- an officer at the door of the car: how long there is still time to drive off
    local bar=Instance.new("Frame") bar.Name="Door" bar.AnchorPoint=Vector2.new(.5,0) bar.Position=UDim2.fromScale(.5,.4) bar.Size=UDim2.fromOffset(270,46) bar.BackgroundColor3=rgb(0x14181E) bar.BackgroundTransparency=.12 bar.BorderSizePixel=0 bar.Visible=false bar.Parent=gui
    do local u=Instance.new("UICorner") u.CornerRadius=UDim.new(0,12) u.Parent=bar local t=Instance.new("TextLabel") t.BackgroundTransparency=1 t.Position=UDim2.fromOffset(0,6) t.Size=UDim2.new(1,0,0,20) t.Font=Enum.Font.GothamBlack t.Text="ПОЛИЦИЯ У ДВЕРИ  •  ГАЗ!" t.TextSize=15 t.TextColor3=rgb(0xFFFFFF) t.Parent=bar end
    local fill=Instance.new("Frame") fill.Name="Fill" fill.Position=UDim2.fromOffset(14,32) fill.Size=UDim2.fromOffset(0,6) fill.BackgroundColor3=rgb(0xFF5A46) fill.BorderSizePixel=0 fill.Parent=bar
    function K.door() local n=player:GetAttribute("Pulling") return n and not street.on and clamp((now_()-n)/((player:GetAttribute("Wanted") or 1)>=4 and 1.5 or (player:GetAttribute("Wanted") or 1)>=2 and 1.9 or 2.4),0,1) or nil end
    function Fight.fallAt(left) return left<=0 and 0 or left*13.5 end -- how high it hangs so many seconds before the ground
    function K.tick(dt)
        local t=os.clock()
        K.press=max(0,(K.press or 0)-dt*.9)
        local cam=c.cam()
        local q=K.door() if bar.Visible~=(q~=nil) then bar.Visible=q~=nil if q then c.alarm() end end if q then fill.Size=UDim2.fromOffset(242*q,6) end
        for _,o in ipairs(K.numbers) do
            if o.till>t then local u=(t-o.t0)/.8 local p,seen=cam:WorldToViewportPoint(o.at+V(0,1+u*2.2,0)) o.t.Visible=seen if seen then o.t.Position=UDim2.fromOffset(p.X+o.side,p.Y-u*26) local k=u>.55 and (u-.55)/.45 or 0 o.t.TextTransparency=k o.t.TextStrokeTransparency=.35+k*.65 end
            elseif o.t.Visible then o.t.Visible=false end
        end
        if drop then
            local left=drop.t-now_() local eye=cam.CFrame.Position local near=(eye.X-drop.x)^2+(eye.Z-drop.z)^2<1100^2
            if near and not smoke then flare() elseif not near and smoke then smoke:Destroy() smoke=nil end
            if not drop.d and left<Fight.FALL and near then
                if not model then chute() end
                local h=Fight.fallAt(left) local cf=C(drop.x,drop.y+h,drop.z)*A(0,(drop.w or 0)+min(left,10)*.05,0)*A(math.sin(t*1.1)*.05*min(1,left),0,math.cos(t*.9)*.06*min(1,left)) for _,q in ipairs(sail) do q.p.CFrame=cf*q.at end
            elseif drop.d and model then model:Destroy() model=nil end
        end
    end
    return K
end
return Fight
