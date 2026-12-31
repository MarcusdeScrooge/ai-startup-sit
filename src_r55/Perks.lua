-- R91. The special collection for Robux: game passes, so that what is bought stays for ever and nothing has to be saved. The numbers of
-- the passes stand in PASS; 0 = not on sale yet (the owner of the place has everything already and can look at it).
local Perks={}
local V,C,A=Vector3.new,CFrame.new,CFrame.Angles
local floor,min,max,clamp=math.floor,math.min,math.max,math.clamp
Perks.PASS={bolide=2133843877,scooter=2134264676,duplex=2134101573,fortress=2133692194,ramp=2134310396,titan=2135764799,minigun=2134045506,guard=2133959923} -- R96: created 28.12.2026 by .github/passes.py (branch nyd/assets)
Perks.ITEMS={
    {id="bolide",price=200,car="r91_bolide",title="ZEPHYR X1",kind="ГИПЕРКАР",text="Самая быстрая машина города: 468 км/ч и полный привод. Цвет выбираете сами",color=0xC9A24A},
    {id="scooter",price=200,title="SKYBEE",kind="ЛЕТАЮЩИЙ МОПЕД С РАКЕТАМИ",text="Самонаводящиеся ракеты и турбо. Прилетает по звонку, садится на любую крышу",color=0xF5B800},
    {id="duplex",price=200,flat="duplex",title="ZENITH",kind="ДВУХЭТАЖНЫЕ АПАРТАМЕНТЫ",text="Зал высотой в два этажа, камин до потолка, спальня с ванной над городом, площадка для вертолёта",color=0x7FD0B0,image=101467157605354},
    {id="fortress",price=150,car="r91_fortress",title="FORTRESS",kind="БРОНИРОВАННЫЙ ВНЕДОРОЖНИК",text="Весит почти пять тонн. Две трети любого удара и выстрела остаются в броне",color=0x8E938A},
    {id="ramp",price=150,car="r91_ramp",title="KICKER",kind="МАШИНА-ТРАМПЛИН",text="Встречные машины и полиция взлетают по ней в воздух",color=0xE8493F},
    {id="titan",price=200,car="r150_titan",title="TITAN",kind="БОЛЬШИЕ КОЛЁСА",text="Заезжает на машины и плющит их под собой. Колёса почти в рост человека",color=0xD79A1C},
    {id="minigun",price=150,gun="minigun",title="МИНИГАН",kind="ОРУЖИЕ",text="Шесть стволов, 1200 выстрелов в минуту. Не изымают после гибели",color=0x7C93B8},
    {id="guard",price=100,title="ЧАСТНАЯ ОХРАНА",kind="ДВА ТЕЛОХРАНИТЕЛЯ",text="Приезжают по вызову, ходят рядом и отвечают на огонь",color=0x43C071},
}
Perks.byId={} for _,q in ipairs(Perks.ITEMS) do Perks.byId[q.id]=q end
local function rgb(h) return Color3.fromRGB(floor(h/65536)%256,floor(h/256)%256,h%256) end
-- ===================================================================== server
-- c: store,players(),profile,touch(p),publish(p),owner(p),give(p,item) after a purchase,note(p,text),calls={scooter=function(p),guard=function(p)},service (tests)
function Perks.server(c)
    local S={own=setmetatable({},{__mode="k"}),ready=setmetatable({},{__mode="k"})}
    local Market=c.service or game:GetService("MarketplaceService")
    function S.has(p,id) return S.own[p]~=nil and S.own[p][id]==true end
    local function show(p) local t={} for _,q in ipairs(Perks.ITEMS) do if S.has(p,q.id) then t[#t+1]=q.id end end p:SetAttribute("Perks",table.concat(t,",")) end
    -- cars of the collection stand in the garage as long as the pass is his; a car somebody no longer owns is not left there
    local function want_(p,q) return S.has(p,q.id) or nil end
    local function apply(p)
        local pr=c.profile[p] if not pr then return false end
        for _,q in ipairs(Perks.ITEMS) do if q.car then local want=S.has(p,q.id) or nil if (pr.owned[q.car]==true or nil)~=want then pr.owned[q.car]=want end end if q.flat and (pr.owned[q.flat]==true or nil)~=want_(p,q) then pr.owned[q.flat]=want_(p,q) end if q.gun and c.gun then c.gun(p,q.gun,S.has(p,q.id)) end end
        c.publish(p) return true
    end
    S.apply=apply
    function S.check(p) -- asks Roblox what he has bought
        local own=S.own[p] or {} S.own[p]=own
        for _,q in ipairs(Perks.ITEMS) do
            if c.owner(p) then own[q.id]=true
            elseif Perks.PASS[q.id]>0 and not own[q.id] then local known=false for _=1,3 do local ok,yes=pcall(Market.UserOwnsGamePassAsync,Market,p.UserId,Perks.PASS[q.id]) if ok then own[q.id]=yes==true or nil known=true break end task.wait(1.5) end
                if not known then local pr=c.profile[p] if pr and pr.owned[q.car or q.gun or q.flat or ""] then own[q.id]=true end end end -- Roblox does not answer: he keeps what he had
        end
        show(p) S.ready[p]=apply(p)
    end
    function S.bought(p,pass,yes)
        if not yes then return end
        for _,q in ipairs(Perks.ITEMS) do if Perks.PASS[q.id]==pass and pass>0 then S.own[p]=S.own[p] or {} S.own[p][q.id]=true show(p) apply(p) if S.net then S.net:FireClient(p,"bought",q.id) end end end
    end
    local clock=setmetatable({},{__mode="k"})
    function S.call(p,id) -- the scooter and the guards come when they are called
        if type(id)~="string" or not c.calls[id] then return end if not S.has(p,id) then c.note(p,"ЭТО ИЗ ОСОБОЙ КОЛЛЕКЦИИ") return end
        local t=os.clock() if t-(clock[p] or -9)<1.5 then return end clock[p]=t return c.calls[id](p)
    end
    if c.store then
        local net=Instance.new("RemoteEvent") net.Name="PerksNet" net.Parent=c.store S.net=net
        net.OnServerEvent:Connect(function(p,op,a) if op=="call" then S.call(p,a) elseif op=="ready" then show(p) end end)
        Market.PromptGamePassPurchaseFinished:Connect(S.bought)
        task.spawn(function() while true do for _,p in ipairs(c.players()) do if not S.ready[p] and c.profile[p] then S.ready[p]=true task.spawn(S.check,p) end end task.wait(1) end end)
    end
    return S
end
-- ===================================================================== client
-- c: G,player,street,Motors,palette,freeze(on),message(text)
function Perks.client(c)
    local K={acts={}} local G,player,street,Motors=c.G,c.player,c.street,c.Motors local store=game:GetService("ReplicatedStorage"):WaitForChild("Apex")
    local index={} for i,m in ipairs(Motors) do if m.id then index[m.id]=i end end
    local bold,heavy,plain=Enum.Font.GothamBold,Enum.Font.GothamBlack,Enum.Font.GothamMedium
    local gui,view,shows=nil,nil,{} local net
    function K.has(id) for q in string.gmatch(player:GetAttribute("Perks") or "","[^,]+") do if q==id then return true end end return false end
    local function box(p,n,x,y,w,h,color,class,r) local f=Instance.new(class or "Frame") f.Name=n f.BorderSizePixel=0 f.Position=UDim2.fromOffset(x,y) f.Size=UDim2.fromOffset(w,h) f.BackgroundColor3=rgb(color or 0) if not color then f.BackgroundTransparency=1 end
        if r then local u=Instance.new("UICorner") u.CornerRadius=UDim.new(0,r) u.Parent=f end if f:IsA("TextButton") then f.Selectable=false f.Text="" end f.Parent=p return f end
    local function write(p,n,s,x,y,w,h,color,size,font,wrap) local t=box(p,n,x,y,w,h,nil,"TextLabel") t.Text=s t.TextColor3=rgb(color) t.TextSize=size t.Font=font or plain t.TextXAlignment=Enum.TextXAlignment.Left if wrap then t.TextWrapped=true t.TextYAlignment=Enum.TextYAlignment.Top else t.TextTruncate=Enum.TextTruncate.AtEnd end return t end
    -- ---------- the picture of a thing
    local function model(q)
        if q.car then local m=Motors[index[q.car]] return G.trafficModel3 and (G.trafficModel3(m.asset.."_v3",c.palette[m.color] or 0x888888,false) or G.trafficModel3(m.asset.."_t3",c.palette[m.color] or 0x888888,false)),46,1.9 end
        if q.id=="scooter" and G.copter then local u=G.copter.picture and G.copter.picture("skybee") return u,16,2.3 end
        if q.gun then return K.gun(q.gun),4.6,.3 end
        if q.id=="guard" then -- the two men
            local src=game:GetService("ReplicatedStorage"):FindFirstChild("R68Officer") if not src then return nil end local Force=require(store:WaitForChild("Force")) local w=Instance.new("WorldModel")
            for i=1,2 do local o=src:Clone() Force.outfit(o,"body") for _,d in ipairs(o:GetDescendants()) do if d:IsA("BaseScript") or d:IsA("BillboardGui") then d:Destroy() elseif d:IsA("BasePart") then d.Anchored=true end end o:PivotTo(C(i==1 and -1.9 or 1.9,0,i==1 and 0 or -.5)*A(0,i==1 and -.22 or .22,0)) local g=o:FindFirstChild("Sidearm") if g then g.Transparency=1 end o.Parent=w end
            return w,14,.4,true
        end
    end
    function K.gun(kind) -- a weapon as a model that stands still, nose to -Z
        local Guns=require(store:WaitForChild("Guns")) local list=Guns.pieces(game:GetService("ReplicatedStorage"):FindFirstChild("NYDAssets"),kind,{}) if not list then return nil end
        local m=Instance.new("Model") m.Name="Weapon" local r=Guns.spawn(list,m) for i,p in ipairs(r.parts) do p.CFrame=C(0,0,2.1)*r.rel[i] end m.WorldPivot=C() return m
    end
    function K.crate(cf) -- the case at the black market
        local m=Instance.new("Model") m.Name="PerkCrate"
        local function part(x,y,z,sx,sy,sz,color,mat,rx) local p=Instance.new("Part") p.Anchored=true p.CanCollide=false p.CanTouch=false p.CanQuery=false p.Material=mat or Enum.Material.WoodPlanks p.Color=rgb(color) p.Size=V(sx,sy,sz) p.CFrame=cf*C(x,y,z)*A(rx or 0,0,0) p.Parent=m return p end
        part(0,.95,0,6.6,.2,2.6,0x3E4636) for _,s in ipairs({-1,1}) do part(0,1.15,s*1.25,6.6,1.5,.16,0x47503E) part(s*3.24,1.15,0,.16,1.5,2.6,0x47503E) part(s*2.2,1.15,1.27,.35,1.56,.2,0x24282C,Enum.Material.Metal) part(s*2.2,1.15,-1.27,.35,1.56,.2,0x24282C,Enum.Material.Metal) part(s*2.6,.2,0,.5,.4,2.5,0x5B4A35) end
        part(0,2.75,1.95,6.6,.16,2.6,0x47503E,nil,1.15) part(0,1.25,0,6.3,.5,2.3,0x15171A,Enum.Material.Fabric)
        local g=K.gun("minigun") if g then g:PivotTo(cf*C(0,1.75,0)*A(0,math.pi/2,0)*A(0,0,.15)) g.Parent=m end
        m.Parent=c.parent or workspace return m
    end
    local function show(p,x,y,w,h,q)
        local f=box(p,"Preview",x,y,w,h,0x222A34,"ViewportFrame",12) f.Ambient=rgb(0xB8BEC6) f.LightColor=rgb(0xFFF4E4) f.LightDirection=V(-.5,-1,-.7)
        local g=Instance.new("UIGradient") g.Rotation=90 g.Color=ColorSequence.new(Color3.new(1,1,1),Color3.new(.45,.48,.52)) g.Parent=f
        if q.image and q.image>0 then local i=box(f,"Photo",0,0,w,h,nil,"ImageLabel",12) i.Image="rbxassetid://"..string.format("%d",q.image) i.ScaleType=Enum.ScaleType.Crop i.Parent=p i.Position=UDim2.fromOffset(x,y) f.Visible=false return end
        local cam=Instance.new("Camera") cam.FieldOfView=26 cam.Parent=f f.CurrentCamera=cam
        local o={f=f,cam=cam,a=-.8+#shows*.5,k=w/h} shows[#shows+1]=o
        task.spawn(function()
            local ok,m,far,mid,still=pcall(model,q) if not f.Parent then if ok and typeof(m)=="Instance" then m:Destroy() end return end
            if not ok or not m then write(f,"Sign",q.id=="guard" and "◆  ◆" or q.title,0,h/2-20,w,40,q.color,30,heavy).TextXAlignment=Enum.TextXAlignment.Center return end
            for _,d in ipairs(m:GetDescendants()) do if d:IsA("BasePart") and d.Size.Magnitude>30 or d:IsA("Light") or d:IsA("ParticleEmitter") or d:IsA("Sound") then d:Destroy() end end
            if m:IsA("Model") then if not far then local cf,s=m:GetBoundingBox() m:PivotTo(cf:Inverse()*m:GetPivot()) far=s.Magnitude*2.5 mid=0 else m:PivotTo(C()) end end
            m.Parent=f o.m=m o.far=far o.mid=mid if still then o.still=true o.a=.35 end
        end)
    end
    local function press(q)
        local pass=Perks.PASS[q.id]
        if K.has(q.id) then
            if q.car then K.note="Машина в вашем гараже. Выберите её в паркинге" elseif q.gun then K.note="Миниган у вас. Возьмите его в списке оружия" elseif q.flat then K.note="Это ваш дом. Вход с Шестой авеню, знак «Д» на карте"
            else K.close() if net then net:FireServer("call",q.id) end return end
            K.draw() return
        end
        if pass==0 then K.note="Скоро в продаже" K.draw() return end
        pcall(function() game:GetService("MarketplaceService"):PromptGamePassPurchase(player,pass) end)
    end
    K.press=press
    function K.draw()
        if not K.on then return end
        if not gui then gui=Instance.new("ScreenGui") gui.Name="NYDPerks" gui.ResetOnSpawn=false gui.IgnoreGuiInset=true gui.DisplayOrder=63 gui.Parent=player:WaitForChild("PlayerGui") end
        local old=view and view:FindFirstChild("List",true) local at=old and old.CanvasPosition if view then view:Destroy() end shows={}
        local vp=workspace.CurrentCamera.ViewportSize local inset=game:GetService("GuiService"):GetGuiInset().Y local tall=vp.X<vp.Y local k=tall and clamp(vp.X/390,.8,1.5) or clamp(min(vp.X/844,(vp.Y-inset)/354),.8,1.6)
        local W,H=vp.X/k,(vp.Y-inset)/k
        view=box(gui,"Shop",0,0,vp.X,vp.Y,0x0B0F14) view.BackgroundTransparency=.12 view.Active=true
        local page=box(view,"Page",0,inset,W,H) local s=Instance.new("UIScale") s.Scale=k s.Parent=page
        write(page,"Title","ОСОБАЯ КОЛЛЕКЦИЯ",16,5,W-90,28,0xFFD479,20,heavy) write(page,"Note",K.note or "Покупается один раз и остаётся навсегда",16,31,W-90,20,K.note and 0xFFD479 or 0x9AA6B2,13)
        local x=box(page,"Close",W-56,8,42,38,0x222A34,"TextButton",12) x.Text="✕" x.TextSize=17 x.Font=heavy x.TextColor3=rgb(0xFFFFFF) x.Activated:Connect(function() K.close() end)
        local cw,ch=tall and W-32 or min(268,(W-32)/2.7),tall and 252 or H-66 local list=box(page,"List",16,56,W-32,H-62,nil,"ScrollingFrame") list.ScrollBarThickness=4 list.ScrollBarImageColor3=rgb(0x55616E) list.ScrollingDirection=tall and Enum.ScrollingDirection.Y or Enum.ScrollingDirection.X
        list.CanvasSize=tall and UDim2.fromOffset(0,(#Perks.ITEMS*(ch+10))*k) or UDim2.fromOffset((#Perks.ITEMS*(cw+10))*k,0)
        for i,q in ipairs(Perks.ITEMS) do
            local a=box(list,"Card_"..q.id,tall and 2 or (i-1)*(cw+10)+2,(tall and (i-1)*(ch+10) or 0)+2,cw-4,ch-(tall and 0 or 8)-4,0x161D26,nil,16) local e=Instance.new("UIStroke") e.Color=rgb(q.color) e.Transparency=K.focus==q.id and 0 or .55 e.Thickness=K.focus==q.id and 2.5 or 1.4 e.Parent=a
            local cw=cw-4 local ph=ch-(tall and 0 or 8)-150 show(a,8,8,cw-16,ph,q)
            write(a,"Kind",q.kind,14,ph+10,cw-28,18,q.color,11,heavy) write(a,"Name",q.title,14,ph+26,cw-28,26,0xF3F6F9,18,heavy) write(a,"Text",q.text,14,ph+51,cw-28,46,0xA9B4BF,12,plain,true)
            local mine=K.has(q.id) local pass=Perks.PASS[q.id] local label=mine and (q.car and "В ГАРАЖЕ" or (q.gun or q.flat) and "У ВАС" or q.id=="scooter" and "ВЫЗВАТЬ СЮДА" or "ВЫЗВАТЬ ОХРАНУ") or pass==0 and "СКОРО  •  "..q.price.." R$" or "КУПИТЬ ЗА "..q.price.." R$"
            local b=box(a,"Buy_"..q.id,10,ph+98,cw-20,40,mine and 0x2C3742 or pass==0 and 0x2C3742 or 0xFFC94A,"TextButton",12) b.Text=label b.TextSize=14 b.Font=heavy b.TextColor3=rgb((mine or pass==0) and 0xF3F6F9 or 0x14171B)
            local fn=function() press(q) end K.acts[q.id]=fn b.Activated:Connect(fn)
        end
        local to=at if not to and K.focus then for i,q in ipairs(Perks.ITEMS) do if q.id==K.focus then to=tall and Vector2.new(0,(i-1)*(ch+10)*k) or Vector2.new((i-1)*(cw+10)*k,0) end end end
        if to then list.CanvasPosition=to task.defer(function() if list.Parent then list.CanvasPosition=to end end) end -- again when the page has its size
    end
    function K.open(id) if K.on or street.menu then return false end K.on=true K.focus=id K.note=nil c.freeze(true) street.menu=true K.draw() return true end
    function K.close() if not K.on then return end K.on=nil if view then view:Destroy() view=nil end if gui then gui:Destroy() gui=nil end shows={} street.menu=false c.freeze(false) end
    function K.tick(dt)
        for _,o in ipairs(shows) do if o.m and o.f.Parent then if not o.still then o.a+=dt*.4 end local r=o.far*(o.k<1.3 and 1.18 or 1) o.cam.CFrame=CFrame.lookAt(V(math.sin(o.a)*r,r*.24+o.mid,-math.cos(o.a)*r),V(0,o.mid,0)) end end
    end
    player:GetAttributeChangedSignal("Perks"):Connect(function() if K.on then K.draw() end end)
    game:GetService("ProximityPromptService").PromptTriggered:Connect(function(q) local h=q.Parent local id=q:GetAttribute("Perk") or h and h:GetAttribute("Perk") if id and Perks.byId[id] then K.open(id) end end)
    task.spawn(function()
        net=store:WaitForChild("PerksNet",90) if not net then return end K.net=net net:FireServer("ready")
        net.OnClientEvent:Connect(function(op,id) if op=="bought" then local q=Perks.byId[id] K.note=q.title.." теперь ваш!" if K.on then K.draw() else c.message(q.title.."  •  ТЕПЕРЬ ВАШ") end if c.chime then c.chime() end end end)
    end)
    return K
end
return Perks
