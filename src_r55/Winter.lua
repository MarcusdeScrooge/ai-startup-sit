-- R93. The New Year weeks, by the real date: snow on lawns and branches, the big tree on Rockefeller Plaza with a present for every
-- day, snowballs for everybody round it, fireworks at midnight. Outside these weeks nothing of it exists (Winter.on).
local Winter={}
local V,C,A=Vector3.new,CFrame.new,CFrame.Angles
local sin,cos,pi=math.sin,math.cos,math.pi
Winter.GIFT,Winter.MOST=2500,6 -- the present grows with every day in a row, up to six times
Winter.REACH=230 -- snowballs fly only here
Winter.TALL,Winter.RISE=72,9 -- the lowest branches hang below the foot of the mesh: the tree stands in a tub
Winter.SPOTS={{-25,17},{25,17}} -- where the present is opened, on both sides of the golden statue
function Winter.day(t) return math.floor(((t or os.time())+3*3600)/86400) end -- the day turns at midnight in Moscow
function Winter.weeks(t)
    local d=os.date("!*t",math.floor((t or os.time())+3*3600))
    return d.month==12 and d.day>=20 or d.month==1 and d.day<=14
end
function Winter.on(t) -- the server decides once, everybody on it follows
    local said=workspace:GetAttribute("NYDWinter") if said~=nil then return said==true end
    return Winter.weeks(t)
end
function Winter.sum(n,t) -- what lies in the box: n days in a row; the first of January has a number of its own
    local d=os.date("!*t",math.floor((t or os.time())+3*3600))
    if d.month==1 and d.day==1 then return d.year*10 end
    return Winter.GIFT*math.clamp(n,1,Winter.MOST)
end
function Winter.plaza(R) return C(R.origin-205,0,1005) end -- the rink of Rockefeller Plaza, see Midtown
function Winter.tree(R) return Winter.plaza(R)*C(0,.3,-47) end
-- c: R,store,profile(p),pay(p,sum),touch(p),note(p,text),players()
function Winter.server(c)
    local S={balls={},last=setmetatable({},{__mode="k"})}
    local foot,plaza=Winter.tree(c.R),Winter.plaza(c.R)
    local model=Instance.new("Model") model.Name="NYDWinter" model.Parent=workspace S.model=model
    local function solid(cf,size) local p=Instance.new("Part") p.Name="Solid" p.Anchored=true p.Transparency=1 p.CastShadow=false p.CFrame=cf p.Size=size p.Parent=model return p end
    solid(foot*C(0,10,0),V(14,20,14))
    for _,b in ipairs(Winter.BOXES) do solid(foot*C(b[1],b[4]/2,b[2])*A(0,b[6],0),V(b[3],b[4],b[5])) end
    local spots={}
    for _,q in ipairs(Winter.SPOTS) do
        local spot=solid(foot*C(q[1],3.2,q[2]),V(1,1,1)) spot.CanCollide=false spot.CanTouch=false spot.CanQuery=false spots[#spots+1]=spot
        local prompt=Instance.new("ProximityPrompt") prompt.Name="WinterGift" prompt.ActionText="Открыть подарок" prompt.ObjectText="Ёлка  •  каждый день новый" prompt.HoldDuration=.5 prompt.MaxActivationDistance=13
        prompt.RequiresLineOfSight=false prompt.Style=Enum.ProximityPromptStyle.Custom prompt.Parent=spot
    end
    local function root(p) local ch=p.Character local r,h=ch and ch:FindFirstChild("HumanoidRootPart"),ch and ch:FindFirstChildOfClass("Humanoid") if r and h and h.Health>0 then return r,h end end
    function S.gift(p,t)
        local r=root(p) if not r or p:GetAttribute("OnFoot")~=true or math.min((r.Position-spots[1].Position).Magnitude,(r.Position-spots[2].Position).Magnitude)>20 then return "far" end
        local pr=c.profile(p) if not pr or pr.readOnly then return "none" end
        pr.life=pr.life or {} local today=Winter.day(t) local g=type(pr.life.gift)=="table" and pr.life.gift or nil
        if g and g.d==today then c.note(p,"ЭТОТ ПОДАРОК УЖЕ ВАШ  •  НОВЫЙ БУДЕТ ЗАВТРА") return "late" end
        local n=g and g.d==today-1 and math.min((g.n or 1)+1,99) or 1
        local sum=Winter.sum(n,t)
        pr.life.gift={d=today,n=n} c.touch(p) c.pay(p,sum)
        c.note(p,"В ПОДАРКЕ $"..sum..(n<Winter.MOST and "  •  ЗАВТРА БУДЕТ БОЛЬШЕ" or "  •  "..n.."-Й ДЕНЬ ПОДРЯД"))
        if S.net then S.net:FireClient(p,"gift",sum) end
        return sum
    end
    for _,q in ipairs(spots) do q.WinterGift.Triggered:Connect(function(p) S.gift(p) end) end
    local net=Instance.new("RemoteEvent") net.Name="WinterNet" net.Parent=c.store S.net=net
    local serial=0
    function S.throw(p,dir)
        local r=root(p) local now=os.clock()
        if not r or p:GetAttribute("OnFoot")~=true or typeof(dir)~="Vector3" or dir~=dir or dir.Magnitude<.5 or dir.Magnitude>1.5 then return false end
        if now-(S.last[p] or -9)<.42 or (r.Position-plaza.Position).Magnitude>Winter.REACH then return false end
        S.last[p]=now dir=dir.Unit serial+=1
        local from=r.Position+V(0,1.7,0)+dir*1.6
        local params=RaycastParams.new() params.FilterType=Enum.RaycastFilterType.Exclude params.FilterDescendantsInstances={p.Character}
        S.balls[serial]={p=p,at=from,v=dir*Winter.SPEED+V(0,Winter.LIFT,0),t=0,params=params}
        net:FireAllClients("throw",serial,p.UserId,from,dir*Winter.SPEED+V(0,Winter.LIFT,0))
        return serial
    end
    net.OnServerEvent:Connect(function(p,what,dir) if what=="throw" then S.throw(p,dir) end end)
    local function whose(part) for _,q in ipairs(c.players()) do if q.Character and part:IsDescendantOf(q.Character) then return q end end end
    function S.step(dt)
        for id,b in pairs(S.balls) do
            b.t+=dt local to=b.at+b.v*dt b.v-=V(0,Winter.DROP*dt,0)
            local hit=workspace:Raycast(b.at,to-b.at,b.params)
            local who=hit and hit.Instance and whose(hit.Instance)
            if not who then for _,q in ipairs(c.players()) do if q~=b.p then local r=root(q) if r then -- a body is wider than its parts: a near miss counts
                local d=to-b.at local k=math.clamp((r.Position-b.at):Dot(d)/math.max(d:Dot(d),1e-6),0,1) if (b.at+d*k-r.Position).Magnitude<2.6 then who=q break end end end end end
            if who or hit or b.t>4 or to.Y<-4 then
                S.balls[id]=nil
                if who then b.p:SetAttribute("SnowHits",(b.p:GetAttribute("SnowHits") or 0)+1) end
                net:FireAllClients("hit",id,hit and hit.Position or to,b.p.UserId,who and who.UserId or 0,b.p:GetAttribute("SnowHits") or 0)
            else b.at=to end
        end
    end
    game:GetService("RunService").Heartbeat:Connect(function(dt) if next(S.balls) then S.step(math.min(dt,.1)) end end)
    return S
end
Winter.SPEED,Winter.LIFT,Winter.DROP=112,15,78
-- presents round the tree: x, z, width, height, depth, turn, paper, ribbon
Winter.BOXES={{-20,11,7,6,7,.3,0xA31D26,0xE8C45A},{-28,8,6,8,6,-.2,0x23406E,0xE3E7EC},{-31,17,5,4,6,-.4,0x1F5A3C,0xF2EFE6},{-20,20,3.6,3,3.6,.9,0xF1ECE2,0x2C5E9E},{20,10,6.5,5,5,.5,0xE9E4D8,0xB3222B},{28,7,5,7,5,.8,0xD8AE4A,0x8E1B24},{31,16,5.5,4,7,.1,0x7E1D3A,0xF0D9A0},{20,19,3.6,3,3.6,.4,0x2E7A55,0xD9483F}}
-- c: G,R,player,street,button() the button "to the car" to stand next to,say(text),chime()
function Winter.client(c)
    local G,R,K=c.G,c.R,{}
    local M=Enum.Material
    local foot,plaza=Winter.tree(R),Winter.plaza(R)
    local model=Instance.new("Model") model.Name="NYDFir"
    local function part(cf,size,color,material,shape)
        local p=Instance.new("Part") p.Anchored=true p.CanCollide=false p.CanTouch=false p.CanQuery=false p.CastShadow=size.X*size.Y*size.Z>20 p.CFrame=cf p.Size=size p.Color=G.color(color) p.Material=material or M.SmoothPlastic
        if shape then p.Shape=shape end p.Parent=model return p
    end
    local look={ball_r={0xA8141F,M.SmoothPlastic,.28},ball_g={0xD39C32,M.SmoothPlastic,.34},ball_s={0xD8DEE6,M.SmoothPlastic,.36},lamps={0xFFD58A,M.Neon,0},star={0xFFE39A,M.Neon,0}}
    function K.raise(src) -- the tree from tools/trees; answers false until all of it has arrived
        local got={} for _,p in ipairs(src:GetDescendants()) do if p:IsA("MeshPart") then for k in pairs(Winter.SIZE) do if p.Name==k or p.Name:sub(1,#k+1)==k.."." then got[k]=p end end end end
        for k in pairs(Winter.SIZE) do if not got[k] then return false end end
        local h=Winter.TALL
        for k,q in pairs(Winter.SIZE) do
            local p=got[k]:Clone() p.Name=k p.Anchored=true p.CanCollide=false p.CanTouch=false p.CanQuery=false p.CastShadow=k=="tree"
            p.Size=V(q[4],q[5],q[6])*h p.CFrame=foot*C(-q[1]*h,q[2]*h+Winter.RISE,-q[3]*h) -- the import turns a model by half a turn
            local l=look[k]
            if l then p.Color=G.color(l[1]) p.Material=l[2] p.Reflectance=l[3] else local sa=p:FindFirstChildOfClass("SurfaceAppearance") if sa then pcall(function() sa.AlphaMode=Enum.AlphaMode.Transparency end) end end
            p.Parent=model K[k]=p
        end
        local s=K.star local l=Instance.new("PointLight") l.Range=46 l.Brightness=2.2 l.Color=Color3.fromRGB(255,214,140) l.Parent=s
        for i=0,2 do local a=i*2*pi/3+pi/2 local b=part(foot*C(cos(a)*25,9,sin(a)*25),V(.4,.4,.4),0xFFD58A,M.Neon) b.Transparency=1 local q=Instance.new("PointLight") q.Range=38 q.Brightness=1.7 q.Color=Color3.fromRGB(255,206,132) q.Parent=b end
        return true
    end
    -- presents and the garlands between the flag poles
    for _,b in ipairs(Winter.BOXES) do
        local f=foot*C(b[1],0,b[2])*A(0,b[6],0) local w,h,d=b[3],b[4],b[5]
        part(f*C(0,h*.44,0),V(w,h*.88,d),b[7]) part(f*C(0,h*.92,0),V(w+.35,h*.16,d+.35),b[7])
        part(f*C(0,h*.505,0),V(w*.13,h+.03,d+.42),b[8]) part(f*C(0,h*.505,0),V(w+.42,h+.03,d*.13),b[8])
        for _,s in ipairs({-1,1}) do part(f*C(s*w*.13,h+.42,0)*A(0,0,s*.55),V(w*.30,.16,w*.16),b[8]) end part(f*C(0,h+.32,0),V(w*.10,.42,w*.12),b[8])
    end
    -- the tub
    part(foot*C(0,4.2,0),V(13,8.4,13),0x2B3A30,M.Wood) for _,y in ipairs({.5,8.1}) do part(foot*C(0,y,0),V(13.7,.9,13.7),0xB88B45,M.Metal) end
    for _,q in ipairs({{-1,-1},{1,-1},{-1,1},{1,1}}) do part(foot*C(q[1]*6.5,4.2,q[2]*6.5),V(.9,8.4,.9),0xB88B45,M.Metal) end
    K.bulbs={}
    for _,row in ipairs({{-148,-36},{-111,-36},{-74,-36},{37,-36},{74,-36},{111,-36}}) do
        local a,b=plaza*V(row[1],33,row[2]),plaza*V(row[1]+37,33,row[2]) local was=a
        for i=1,9 do local t=i/9 local q=a:Lerp(b,t)-V(0,sin(pi*t)*5.4,0)
            G.line(model,was,q,.14,0x1B2420,M.SmoothPlastic) was=q
            if i<9 then K.bulbs[#K.bulbs+1]=part(C(q-V(0,.45,0)),V(.75,.75,.75),({0xFFD58A,0xFF5C4D,0x7FD8A0,0x86B8FF})[i%4+1],M.Neon,Enum.PartType.Ball) end end
    end
    task.spawn(function()
        local shelf=game:GetService("ReplicatedStorage"):WaitForChild("NYDAssets",60) if not shelf then return end
        local src=shelf:WaitForChild("r93_xmas",240) if not src then return end
        for _=1,60 do if K.raise(src) then K.ready=true return end task.wait(.5) end
    end)
    -- ---------------------------------------------------------------- snowballs
    local net=c.store:WaitForChild("WinterNet",60)
    local gui=Instance.new("ScreenGui") gui.Name="NYDSnow" gui.ResetOnSpawn=false gui.DisplayOrder=6 gui.Parent=c.player:WaitForChild("PlayerGui")
    local b=Instance.new("TextButton") b.Name="Snowball" b.Visible=false b.AutoButtonColor=true b.BackgroundColor3=Color3.fromRGB(233,240,248) b.TextColor3=Color3.fromRGB(28,38,54) b.Font=Enum.Font.GothamBold b.Text="СНЕЖОК" b.BorderSizePixel=0
    local r_=Instance.new("UICorner") r_.CornerRadius=UDim.new(0,10) r_.Parent=b b.Parent=gui K.button=b
    local balls,free={},{}
    local function ball()
        local p=table.remove(free) if p then return p end
        p=Instance.new("Part") p.Name="Snowball" p.Shape=Enum.PartType.Ball p.Size=V(.85,.85,.85) p.Color=Color3.fromRGB(244,248,252) p.Material=M.Snow p.Anchored=true p.CanCollide=false p.CanTouch=false p.CanQuery=false p.CastShadow=false p.Parent=model
        return p
    end
    function K.throw()
        local now=os.clock() if now-(K.at or -9)<.45 then return false end K.at=now
        net:FireServer("throw",(workspace.CurrentCamera.CFrame.LookVector+V(0,.05,0)).Unit) return true
    end
    b.Activated:Connect(function() K.throw() end)
    game:GetService("UserInputService").InputBegan:Connect(function(i,busy) if not busy and b.Visible and i.KeyCode==Enum.KeyCode.T then K.throw() end end)
    local function puff(at)
        if G.effects==false then return end
        local p=Instance.new("Part") p.Anchored=true p.CanCollide=false p.CanTouch=false p.CanQuery=false p.Transparency=1 p.Size=V(.2,.2,.2) p.CFrame=C(at) p.Parent=workspace
        local e=Instance.new("ParticleEmitter") e.Enabled=false e.Texture="rbxasset://textures/particles/smoke_main.dds" e.Color=ColorSequence.new(Color3.fromRGB(244,248,252)) e.Size=NumberSequence.new({NumberSequenceKeypoint.new(0,.5),NumberSequenceKeypoint.new(1,1.5)})
        e.Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,.15),NumberSequenceKeypoint.new(1,1)}) e.Lifetime=NumberRange.new(.3,.6) e.Speed=NumberRange.new(4,11) e.SpreadAngle=Vector2.new(180,180) e.Acceleration=V(0,-22,0) e.LightInfluence=1 e.Parent=p e:Emit((G.quality or 2)*7)
        local s=Instance.new("Sound") s.SoundId="rbxasset://sounds/action_footsteps_plastic.mp3" s.Volume=.7 s.PlaybackSpeed=1.5 s.RollOffMaxDistance=120 s.Parent=p if not G.muted then s:Play() end
        task.delay(1.2,function() p:Destroy() end)
    end
    -- snow in the face: a few white patches that melt within a second and a half
    function K.splash()
        for i=1,7 do
            local s=math.random(9,24)/100 local f=Instance.new("Frame") f.BackgroundColor3=Color3.fromRGB(246,250,254) f.BackgroundTransparency=.12 f.BorderSizePixel=0 f.AnchorPoint=Vector2.new(.5,.5) f.Position=UDim2.fromScale(.12+.76*math.random(),.10+.8*math.random()) f.Size=UDim2.fromScale(0,s) f.ZIndex=0
            local q=Instance.new("UIAspectRatioConstraint") q.AspectRatio=1+math.random()*.4 q.DominantAxis=Enum.DominantAxis.Height q.Parent=f local u=Instance.new("UICorner") u.CornerRadius=UDim.new(.5,0) u.Parent=f f.Parent=gui
            K.patches=K.patches or {} K.patches[#K.patches+1]={f=f,t=0,s=s}
        end
    end
    if net then net.OnClientEvent:Connect(function(what,id,x,y,z,n)
        if what=="throw" then local p=ball() p.CFrame=C(y) balls[id]={p=p,at=y,v=z,t=0}
        elseif what=="hit" then
            local f=balls[id] if f then balls[id]=nil f.p.CFrame=C(0,-500,0) free[#free+1]=f.p end
            local at,from,to=x,y,z if typeof(at)=="Vector3" then puff(at) end
            if to==c.player.UserId then K.splash() elseif from==c.player.UserId and to~=0 then c.say("ПОПАЛ!  СНЕЖКОВ В ЦЕЛЬ: "..tostring(n)) end
        elseif what=="gift" then c.chime() if G.rise and G.rise.salute then G.rise.salute({mid=foot,y=0}) end end
    end) end
    -- ---------------------------------------------------------------- every frame
    local shown,hour,last,clock_=false,nil,nil,0
    function K.tick(dt)
        local at=workspace.CurrentCamera.CFrame.Position local d=(at-foot.Position).Magnitude
        local near=d<(({420,620,800,1000})[G.quality or 2]) and not G.limbo
        if near~=shown then shown=near model.Parent=near and workspace or nil end
        for id,f in pairs(balls) do f.t+=dt f.at+=f.v*dt f.v-=V(0,Winter.DROP*dt,0) f.p.CFrame=C(f.at) if f.t>4.4 then balls[id]=nil f.p.CFrame=C(0,-500,0) free[#free+1]=f.p end end
        if K.patches then for i=#K.patches,1,-1 do local q=K.patches[i] q.t+=dt q.f.BackgroundTransparency=.12+.88*math.clamp((q.t-.35)/1.1,0,1) q.f.Position+=UDim2.fromScale(0,dt*.05) if q.t>1.5 then q.f:Destroy() table.remove(K.patches,i) end end end
        clock_+=dt if clock_<.25 then return end clock_=0
        local ch=c.player.Character local r=ch and ch:FindFirstChild("HumanoidRootPart")
        local on=r~=nil and c.street.on==true and not c.street.menu and not c.street.ride and not c.player:GetAttribute("InStore") and not c.player:GetAttribute("InApartment") and (r.Position-plaza.Position).Magnitude<Winter.REACH-20
        if on then local e=c.button() b.Size=e.Size b.AnchorPoint=e.AnchorPoint b.Position=UDim2.new(e.Position.X.Scale,e.Position.X.Offset-e.Size.X.Offset-8,e.Position.Y.Scale,e.Position.Y.Offset) b.TextSize=e.TextSize end
        b.Visible=on
        if shown and K.ready then -- the garlands breathe
            K.beat=(K.beat or 0)+1 local k=K.beat%6<3 K.lamps.Color=k and Color3.fromRGB(255,214,142) or Color3.fromRGB(255,190,104)
            for i,p in ipairs(K.bulbs) do p.Transparency=(i+(K.beat//2))%3==0 and .55 or 0 end
        end
        -- fireworks: at midnight of the city, and when a New Year begins somewhere on the Earth
        local h=G.light and G.light.hour and G.light.hour() if h then if hour and hour>23 and h<1 then K.midnight() end hour=h end
        local t=workspace:GetServerTimeNow() local q=os.date("!*t",math.floor(t+3*3600)) local full=q.hour
        if last and full~=last and (q.month==12 and q.day==31 or q.month==1 and q.day==1) then c.say("ГДЕ-ТО НА ЗЕМЛЕ СЕЙЧАС НОВЫЙ ГОД") if q.month==1 and full==0 then c.say("С НОВЫМ "..q.year.." ГОДОМ!") K.year=true end K.midnight(K.year and 3 or 1) K.year=nil end
        last=full
    end
    function K.midnight(n)
        K.shows=(K.shows or 0)+1
        if not (G.rise and G.rise.salute) then return end
        task.spawn(function() for i=1,n or 1 do G.rise.salute({mid=foot*C((i-2)*60,0,0),y=0}) task.wait(3) end end)
    end
    return K
end
Winter.SIZE={tree={.0070,.4485,.0071,.5771,1.1030,.5791},ball_r={-.0386,.4352,.0076,.4243,.9971,.4904},ball_g={.0227,.4308,-.0013,.4620,1.0025,.4758},ball_s={-.0057,.4312,.0122,.4062,1.0036,.4452},lamps={-.0017,.4618,.0031,.4524,.9882,.4616},star={0,1.0258,0,.0761,.0724,.0220}}
Winter.TREES={plane={127630508431033,98911516348377},linden={99197996634894,115720425977686},ash={90001667206781,73384354582099},fir={133182759998046,131240150777619},xmas=71878504788030}
function Winter.assets(on) -- only the trees of the season are loaded
    local t={} for _,k in ipairs({"plane","linden","ash","fir"}) do t[#t+1]={"r93_"..k..(on and "_snow" or ""),Winter.TREES[k][on and 2 or 1]} end
    if on then t[#t+1]={"r93_xmas",Winter.TREES.xmas} for _,k in ipairs({"linden","fir"}) do t[#t+1]={"r93_"..k,Winter.TREES[k][1]} end end -- R107: on the hills it is always summer
    return t
end
return Winter
