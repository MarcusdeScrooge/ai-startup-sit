-- R56: "from the studio to the penthouse". The homes of the city are rungs of one ladder. This client module shows the climb:
-- the flight up the facade when somebody moves into a new home, fireworks over that house for the whole city, and the wall of
-- fame on Times Square with those who live highest. What a player owns is decided and saved by the server as before; everything
-- here is read from the attributes the server puts on the players (Owned, Home, LastCar, Level, Title).
local Rise={}
local V,C,A=Vector3.new,CFrame.new,CFrame.Angles
local clamp,sin,cos,pi=math.clamp,math.sin,math.cos,math.pi
local function money(n) return "$"..(tostring(math.floor(n)):reverse():gsub("(%d%d%d)","%1,"):reverse():gsub("^,","")) end
Rise.money=money
function Rise.ladder(R) -- the homes from the cheapest to the dearest
    if Rise.list then return Rise.list end
    local t={} for _,f in ipairs(R.flats) do if not f.perk then t[#t+1]=f end end
    table.sort(t,function(a,b) return a.price<b.price end)
    for i,f in ipairs(t) do t[f.id]=i end
    Rise.list=t
    return t
end
function Rise.has(p,id) return id=="studio" or string.find(p:GetAttribute("Owned") or "",'"'..id..'"',1,true)~=nil end
function Rise.rung(R,p) -- the highest home he owns: number on the ladder
    local L=Rise.ladder(R)
    for i=#L,1,-1 do if Rise.has(p,L[i].id) then return i end end
    return 1
end
function Rise.next(R,p) -- the next home above the highest one
    return Rise.ladder(R)[Rise.rung(R,p)+1]
end
Rise.special={hudson={gap=18,pan=-pi/2}} -- a twin tower stands opposite: closer to the wall, and the view goes to the river
-- Camera of the flight: k runs 0..1. Up along the facade, then a turn to the view that now belongs to him.
function Rise.path(f,k)
    if f.house or f.villa then
        local d=f.door
        local s=k*k*(3-2*k)
        local at=(d*C(18*sin(s*pi),9+66*s,-42+34*s)).Position
        local to=(d*C(0,6+14*s,40+230*s)).Position
        return CFrame.lookAt(at,to)
    end
    local m=f.mid
    local base=C(m.Position.X,0,m.Position.Z)*f.door.Rotation -- the side of the street
    local own=Rise.special[f.id] or {}
    local out=-math.max(f.bd/2,math.abs(base:PointToObjectSpace(f.door.Position).Z))-(own.gap or 34) -- in front of the widest part, the base
    local top=f.y+9
    if k<.62 then
        local q=k/.62 q=q*q*(3-2*q)
        local y=7+(top-7)*q
        local at=(base*C(13*(1-q),y,out)).Position
        return CFrame.lookAt(at,(base*C(0,math.min(top+4,y+18*(1-q)+4),-f.bd/2)).Position)
    end
    local q=(k-.62)/.38 local s=q*q*(3-2*q)
    local at=(base*C(0,top+2*s,out-3*s)).Position
    local from=CFrame.lookAt(at,(base*C(0,top+4,-f.bd/2)).Position)
    return C(at)*from.Rotation*A(0,(own.pan or pi)*s,0)*A(-.06*s,0,0)
end
function Rise.client(c)
    local G,R,player,street,mix=c.G,c.R,c.player,c.street,c.mix
    local Players=game:GetService("Players")
    local camera=workspace.CurrentCamera
    local L=Rise.ladder(R)
    local K={playing=false}
    local amber,paper,mint=Color3.fromRGB(254,172,69),Color3.fromRGB(245,250,252),Color3.fromRGB(116,226,152)
    -- ================================================================= the flight
    local gui=Instance.new("ScreenGui") gui.Name="NYDRise" gui.ResetOnSpawn=false gui.IgnoreGuiInset=true gui.DisplayOrder=60 gui.Enabled=false gui.Parent=player:WaitForChild("PlayerGui")
    local function label(y,h,font,color)
        local t=Instance.new("TextLabel") t.BackgroundTransparency=1 t.AnchorPoint=Vector2.new(.5,.5) t.Position=UDim2.fromScale(.5,y) t.Size=UDim2.fromScale(.9,h) t.Font=font t.TextScaled=true
        t.TextColor3=color t.TextStrokeTransparency=.75 t.TextTransparency=1 t.Text="" t.Parent=gui
        local m=Instance.new("UITextSizeConstraint") m.MaxTextSize=62 m.Parent=t
        return t
    end
    local function band(top)
        local b=Instance.new("Frame") b.BorderSizePixel=0 b.BackgroundColor3=Color3.new(0,0,0) b.AnchorPoint=Vector2.new(0,top and 0 or 1) b.Position=UDim2.fromScale(0,top and 0 or 1) b.Size=UDim2.fromScale(1,0) b.Parent=gui
        return b
    end
    local b1,b2=band(true),band(false)
    local small,big,next_=label(.70,.038,Enum.Font.GothamBold,amber),label(.765,.085,Enum.Font.Bodoni,paper),label(.835,.034,Enum.Font.GothamMedium,paper)
    local black=Instance.new("Frame") black.BorderSizePixel=0 black.BackgroundColor3=Color3.new(0,0,0) black.Size=UDim2.fromScale(1,1) black.BackgroundTransparency=1 black.ZIndex=5 black.Parent=gui
    local tap=Instance.new("TextButton") tap.BackgroundTransparency=1 tap.Text="" tap.Size=UDim2.fromScale(1,1) tap.ZIndex=6 tap.Parent=gui
    local hidden,run={},nil
    local LEN=10.5
    local function stop()
        if not run then return end
        run=nil K.playing=false K.at=nil gui.Enabled=false
        for _,g in ipairs(hidden) do if g.Parent then g.Enabled=true end end table.clear(hidden)
        camera.FieldOfView=70
        c.freeze(false) street.menu=false
    end
    K.stop=stop
    function K.play(f,mine) -- mine: he has just bought it
        if run or not street.on or street.menu or G.photo and G.photo.active or player:GetAttribute("InApartment") or player:GetAttribute("InParking") or player:GetAttribute("InStore") then return false end
        if (player:GetAttribute("Wanted") or 0)>0 or G.life and G.life.race then return false end
        local i=L[f.id]
        run={f=f,t=0,mine=mine} K.playing=true K.at=f.door.Position
        c.freeze(true) street.menu=true
        for _,g in ipairs(player.PlayerGui:GetChildren()) do if g:IsA("ScreenGui") and g~=gui and g.Enabled then g.Enabled=false hidden[#hidden+1]=g end end
        small.Text="СТУПЕНЬ "..i.." ИЗ "..#L..(mine and "   •   ВЫ ПЕРЕЕХАЛИ" or "") big.Text=f.title
        local up=L[i+1]
        next_.Text=up and "Выше только "..up.title..(i+1==#L and "" or " и вершина").."   •   "..money(up.price) or "Выше некуда. Город под вами."
        black.BackgroundTransparency=0 gui.Enabled=true
        camera.CameraType=Enum.CameraType.Scriptable
        return true
    end
    tap.Activated:Connect(function() if run and run.t>1.2 then stop() end end)
    function K.frame(dt)
        local s=run
        if not s then return end
        s.t+=dt
        if not street.on or s.t>LEN then stop() return end
        local k=clamp((s.t-.7)/(LEN-1.9),0,1)
        camera.CameraType=Enum.CameraType.Scriptable
        camera.CFrame=Rise.path(s.f,k) camera.Focus=camera.CFrame*C(0,0,-30) camera.FieldOfView=66
        black.BackgroundTransparency=s.t<1 and clamp((s.t-.35)/.65,0,1) or s.t>LEN-.5 and 1-(s.t-LEN+.5)/.5 or 1
        local h=.09*clamp(s.t/.8,0,1) b1.Size=UDim2.fromScale(1,h) b2.Size=UDim2.fromScale(1,h)
        for n,t in ipairs({small,big,next_}) do t.TextTransparency=1-clamp((s.t-LEN*.5-n*.35)/.5,0,1) end
        if s.mine and not s.rang and s.t>LEN*.5 then s.rang=true mix:chime() end
    end
    -- ================================================================= fireworks over the house, seen by the whole city
    local tints={0xFFD27A,0xFF7A6B,0x8FE0C0,0x9FC8FF,0xFFFFFF}
    function K.salute(f)
        if G.effects==false then return end
        local p=Instance.new("Part") p.Name="NYDSalute" p.Anchored=true p.CanCollide=false p.CanQuery=false p.CanTouch=false p.Transparency=1 p.Size=V(1,1,1) p.CFrame=C(f.mid.Position.X,(f.y or 0)+(f.house and 60 or 120),f.mid.Position.Z) p.Parent=workspace
        task.spawn(function()
            for i=1,12 do
                local a=Instance.new("Attachment") a.Position=V(sin(i*2.4)*46,((i*37)%50)-10,cos(i*2.4)*46) a.Parent=p
                local e=Instance.new("ParticleEmitter") e.Enabled=false e.Texture="rbxasset://textures/particles/sparkles_main.dds" e.LightEmission=1 e.LightInfluence=0
                local h=tints[i%#tints+1] e.Color=ColorSequence.new(Color3.fromRGB(math.floor(h/65536)%256,math.floor(h/256)%256,h%256))
                e.Size=NumberSequence.new({NumberSequenceKeypoint.new(0,3.4),NumberSequenceKeypoint.new(1,0)}) e.Lifetime=NumberRange.new(1.3,2.1) e.Speed=NumberRange.new(38,56) e.SpreadAngle=Vector2.new(180,180) e.Drag=1.6 e.Acceleration=V(0,-14,0) e.Parent=a
                e:Emit((G.quality or 2)>=3 and 90 or 45)
                task.wait(.55+(i%3)*.2)
            end
            task.wait(2.5) p:Destroy()
        end)
    end
    -- who moved: the first look at each player only remembers what he has
    local known={}
    local function look(p)
        local now={} for _,f in ipairs(L) do if f.price>0 and Rise.has(p,f.id) then now[f.id]=true end end
        local before=known[p] known[p]=now
        if not before or p:GetAttribute("Owned")==nil then return end
        for _,f in ipairs(L) do if now[f.id] and not before[f.id] then
            if p==player then K.want={f=f,at=os.clock()+1.6} end
            K.salute(f) K.dirty=true
            break
        end end
    end
    local function everybody() local t={player} for _,p in ipairs(Players:GetPlayers()) do if p~=player then t[#t+1]=p end end return t end
    local state={}
    local function watch() -- once a second: who came, who left, who changed something
        local here={}
        for _,p in ipairs(everybody()) do
            here[p]=true
            local o=p:GetAttribute("Owned")
            local key=tostring(o)..tostring(p:GetAttribute("Home"))..tostring(p:GetAttribute("LastCar"))..tostring(p:GetAttribute("Level"))
            if state[p]~=key then state[p]=key K.dirty=true if o~=nil then look(p) end end
        end
        for p in pairs(state) do if not here[p] then state[p]=nil known[p]=nil K.dirty=true end end
    end
    -- ================================================================= the wall of fame on Times Square
    function K.best() -- the highest first; equal homes by level
        local t={} for _,p in ipairs(everybody()) do if p:GetAttribute("Owned")~=nil then t[#t+1]={p=p,i=Rise.rung(R,p),n=p:GetAttribute("Level") or 1} end end
        table.sort(t,function(a,b) if a.i~=b.i then return a.i>b.i end if a.n~=b.n then return a.n>b.n end return a.p.UserId<b.p.UserId end)
        return t
    end
    local function carName(id) for _,m in ipairs(c.Motors) do if m.id==id then return (m.title or m.name).." "..(m.series or "") end end return "" end
    local walls={}
    local function wall(gui_)
        local f=Instance.new("Frame") f.Name="NYDFame" f.BorderSizePixel=0 f.Size=UDim2.fromScale(1,1) f.ZIndex=10 f.BackgroundColor3=Color3.fromRGB(12,14,20) f.Parent=gui_
        local g=Instance.new("UIGradient") g.Rotation=25 g.Color=ColorSequence.new(Color3.fromRGB(255,255,255),Color3.fromRGB(150,120,90)) g.Parent=f
        local face=Instance.new("ImageLabel") face.BorderSizePixel=0 face.ZIndex=11 face.BackgroundColor3=Color3.fromRGB(34,30,26) face.Position=UDim2.fromScale(.03,.08) face.Size=UDim2.fromScale(.36,.84) face.ScaleType=Enum.ScaleType.Crop face.Parent=f
        local function t(y,h,font,color)
            local q=Instance.new("TextLabel") q.BackgroundTransparency=1 q.ZIndex=11 q.Position=UDim2.fromScale(.42,y) q.Size=UDim2.fromScale(.55,h) q.Font=font q.TextColor3=color q.TextScaled=true q.TextXAlignment=Enum.TextXAlignment.Left q.Text="" q.Parent=f
            return q
        end
        local bar=Instance.new("Frame") bar.BorderSizePixel=0 bar.ZIndex=12 bar.BackgroundColor3=amber bar.Size=UDim2.fromScale(1,.02) bar.Parent=f
        return {f=f,face=face,a=t(.09,.13,Enum.Font.GothamBold,amber),name=t(.24,.26,Enum.Font.GothamBlack,paper),home=t(.53,.17,Enum.Font.Bodoni,Color3.fromRGB(255,214,140)),car=t(.75,.13,Enum.Font.GothamMedium,paper)}
    end
    function K.walls() -- Midtown hands over its boards (G.fame); three of them belong to the residents
        for i,b in ipairs(G.fame or {}) do if not walls[i] then walls[i]=wall(b) K.dirty=true end end
        return walls
    end
    local shown,turn,checked=0,0,0
    local function draw()
        K.walls()
        local t=K.best()
        for i,w in ipairs(walls) do
            local q=t[(i-1+turn)%math.max(1,math.min(3,#t))+1]
            w.f.Visible=q~=nil
            if q then
                local place=table.find(t,q)
                w.a.Text=place==1 and "ВЫШЕ ВСЕХ В ГОРОДЕ" or "НА "..place.."-М МЕСТЕ"
                w.name.Text=q.p.DisplayName w.home.Text=L[q.i].title
                w.car.Text=carName(q.p:GetAttribute("LastCar") or "kanzo")
                local pic="rbxthumb://type=AvatarBust&id="..math.max(1,q.p.UserId).."&w=420&h=420"
                if w.pic~=pic then w.pic=pic w.face.Image=pic end
            end
        end
    end
    function K.tick()
        local now=os.clock()
        if K.want and not run and now>K.want.at then
            local f=K.want.f
            if K.play(f,true) or now>K.want.at+25 then K.want=nil end
        end
        if now<checked then return end
        checked=now+1
        watch()
        if K.dirty or now-shown>9 then
            if not K.dirty then turn+=1 end
            K.dirty=false shown=now draw()
        end
    end
    K.test={run=function() return run end,walls=walls,hidden=hidden,look=look,known=known}
    return K
end
return Rise
