-- R100. Reasons to come back: eight businesses whose tills fill while one is away, air cargo for whoever has a flying machine, and every
-- half hour something that happens to the whole city. The server alone counts money; everything is kept in pr.life.trade.
local Trade={}
local C,V,A=CFrame.new,Vector3.new,CFrame.Angles
local floor,min,max,clamp,abs=math.floor,math.min,math.max,math.clamp,math.abs
local function dots(n) return "$"..(tostring(floor(n)):reverse():gsub("(%d%d%d)","%1,"):reverse():gsub("^,","")) end
-- ------------------------------------------------------------------------------------------------ businesses
-- fill: what lies in the till of a new business after FULL seconds; at: where one stands to look after it (from the zero point of the city)
Trade.FULL=8*3600
Trade.MUL={1,1.35,1.75,2.25,3}
Trade.COST={.4,.55,.75,1} -- the next level, as a part of the price
Trade.SUPPLY={share=.3,wait=1200}
Trade.LIST={
    {id="stand",title="ЛИМОНАД",kind="Киоск на APEX ISLAND",icon="burger",price=30000,fill=3200,at={-3530,1814},color=0xF2B632},
    {id="bakery",title="ELM BAKES",kind="Пекарня на Третьей авеню",icon="bakery",price=65000,fill=6500,store=8,color=0xE58FAE},
    {id="coffee",title="MORROW",kind="Кофейня на Пятой",icon="coffee",price=110000,fill=10500,store=2,color=0xD98A52},
    {id="burger",title="STACK HOUSE",kind="Бургерная на Бродвее",icon="burger",price=180000,fill=16500,store=6,color=0xE86050},
    {id="fuel",title="QUAY FUEL",kind="Заправка на Вест-Сайд",icon="fuel",price=290000,fill=25000,store=4,color=0xE0672F},
    {id="wheel",title="АВТОДРОМ",kind="APEX ISLAND",icon="star",price=480000,fill=39000,at={-3530,1392},color=0xFF7FB0},
    {id="aurora",title="AURORA",kind="Ресторан в башне",icon="coffee",price=850000,fill=66000,aurora=true,color=0xFFD479},
    {id="heli",title="SKYLINE HELI",kind="Вертолёты в аэропорту",icon="heli",price=1700000,fill=125000,at={6380,3080},color=0x7FDDEC},
}
Trade.byId={} for i,b in ipairs(Trade.LIST) do b.index=i Trade.byId[b.id]=b end
Trade.WARE={{3010,1990,"ПИРС 36"},{5600,2588,"ГРУЗОВОЙ ТЕРМИНАЛ"},{-3530,1950,"СКЛАД APEX ISLAND"},{-1980,3890,"РЫНОК У ТЕНИ"}}
function Trade.rate(b,l) return b.fill*Trade.MUL[l]/Trade.FULL end
function Trade.cap(b,l) return b.fill*Trade.MUL[l]*(l>=5 and 2 or 1) end
function Trade.till(b,q,now) return min(Trade.cap(b,q.l),(q.s or 0)+max(0,now-(q.t or now))*Trade.rate(b,q.l)) end
function Trade.price(b,l) return l<5 and floor(b.price*Trade.COST[l]/500+.5)*500 or nil end
function Trade.spot(R,b) -- the place on the pavement
    if b.at then return V(R.origin+b.at[1],0,b.at[2]) end
    if b.aurora then return (R.aurora.door*C(13,0,-5)).Position*V(1,0,1) end
    local f=R.stores[b.store].frame return (f*C(9.5,0,-4.5)).Position*V(1,0,1)
end
-- ------------------------------------------------------------------------------------------------ what happens in the city
Trade.SLOT,Trade.LAST=1800,600
Trade.EVENTS={
    {id="till",title="НОЧЬ НАЛЁТОВ",text="Кассы, дома на холмах и золотой конвой платят вдвое",k=2,why={burglary=true,gold=true,robbery=true}},
    {id="case",title="ЗОЛОТОЙ КЕЙС",text="Где-то в городе лежит кейс. Деньги получит первый",sum=12000},
    {id="race",title="НОЧЬ ГОНОК",text="Гонки, дрифт, радары и прыжки платят вдвое",k=2,why={race=true,drift=true,radar=true,jump=true}},
    {id="hot",title="СПРОС НА ТАЧКИ",text="Скупка платит за угнанные машины в полтора раза больше",k=1.5,why={fence=true}},
    {id="luna",title="ЧАС ГОНОК",text="На APEX ISLAND призы вдвое: круг на время, стант-арена, драг",k=2,why={luna=true}},
    {id="cargo",title="ВОЗДУШНЫЙ МОСТ",text="Воздушный груз платит вдвое",k=2,why={cargo=true}},
    {id="case",title="ЗОЛОТОЙ КЕЙС",text="Где-то в городе лежит кейс. Деньги получит первый",sum=12000},
}
function Trade.now(t) -- the event of this moment (or nil), seconds left of it, seconds to the next, the next
    local slot=floor(t/Trade.SLOT) local into=t-slot*Trade.SLOT local E=Trade.EVENTS
    return into<Trade.LAST and E[slot%#E+1] or nil,max(0,Trade.LAST-into),Trade.SLOT-into,E[(slot+1)%#E+1]
end
-- ------------------------------------------------------------------------------------------------ air cargo
Trade.SKY={base=600,k=.45,step=.05,most=1.5,reach=30}
function Trade.pads(R,Copter)
    local t={{id="port",name="АЭРОПОРТ",x=Copter.pads[2].X,y=Copter.pads[2].Y,z=Copter.pads[2].Z}} local name={} for _,f in ipairs(R.flats) do name[f.id]=f.title end
    local ids={} for id in pairs(Copter.decks) do ids[#ids+1]=id end table.sort(ids)
    for _,id in ipairs(ids) do local d=Copter.decks[id] if not d.garden or id=="terminal" then t[#t+1]={id=id,name=id=="terminal" and "APEX ISLAND" or name[id] or id,x=d[1],y=d[2],z=d[3]} end end
    return t
end
function Trade.fare(a,b,chain) return floor((Trade.SKY.base+Trade.SKY.k*math.sqrt((a.x-b.x)^2+(a.y-b.y)^2+(a.z-b.z)^2))*min(Trade.SKY.most,1+Trade.SKY.step*chain)/25+.5)*25 end
-- ================================================================================================ server
-- c: R,store,Copter,players(),rootOf(p),carAt,profile,touch(p),earn(p,sum,why),spend(p,sum,why),note(p,text),prompt(part,action,object,key),curbs(),clock()
function Trade.server(c)
    local R=c.R local X=R.origin local S={jobs=setmetatable({},{__mode="k"}),sky=setmetatable({},{__mode="k"})}
    local clock=c.clock or os.time local rnd=Random.new() local pads=Trade.pads(R,c.Copter) S.pads=pads
    local net=Instance.new("RemoteEvent") net.Name="TradeNet" net.Parent=c.store S.net=net
    local function book(p) local pr=c.profile[p] if not pr then return end pr.life=type(pr.life)=="table" and pr.life or {} if type(pr.life.trade)~="table" then pr.life.trade={} end return pr.life.trade,pr end
    S.book=book
    local function where(p) if p:GetAttribute("OnFoot") then local r=c.rootOf(p) return r and r.Position end return c.carAt[p] end
    local function near(p,at,far) local w=where(p) return w and (w.X-at.X)^2+(w.Z-at.Z)^2<far*far end
    local function good(q) return type(q)=="table" and type(q.l)=="number" and q.l>=1 and q.l<=5 and q.l%1==0 end
    function S.show(p)
        local t=book(p) if not t then return end local now=clock() local own={}
        for id,q in pairs(t) do local b=Trade.byId[id] if b and good(q) then own[id]={l=q.l,till=floor(Trade.till(b,q,now)),wait=max(0,(q.w or 0)-now)} end end
        local j,s=S.jobs[p],S.sky[p] net:FireClient(p,"state",{own=own,job=j and {id=j.b.id,phase=j.phase,x=j.x,z=j.z,name=j.name},sky=s and {phase=s.phase,name=s.to.name,x=s.to.x,y=s.to.y,z=s.to.z,fare=s.fare,chain=s.chain}})
    end
    function S.buy(p,id)
        local b,t,pr=Trade.byId[id],book(p) if not b or not t then return end
        if good(t[id]) then return S.show(p) end
        if pr.readOnly then c.note(p,"СОХРАНЕНИЕ НЕДОСТУПНО  •  ПОКУПКА ОТМЕНЕНА") return end
        if not c.spend(p,b.price,"business") then c.note(p,"НЕ ХВАТАЕТ ДЕНЕГ") return end
        t[id]={l=1,s=0,t=clock()} c.touch(p) c.note(p,b.title.."  •  ТЕПЕРЬ ЭТО ВАШ БИЗНЕС") S.show(p) return true
    end
    function S.raise(p,id)
        local b,t=Trade.byId[id],book(p) local q=b and t and t[id] if not good(q) or q.l>=5 then return end
        local price=Trade.price(b,q.l) if not c.spend(p,price,"business") then c.note(p,"НЕ ХВАТАЕТ ДЕНЕГ") return end
        local now=clock() q.s=Trade.till(b,q,now) q.t=now q.l+=1 c.touch(p)
        c.note(p,b.title.."  •  УРОВЕНЬ "..q.l..(q.l==3 and "  •  УПРАВЛЯЮЩИЙ ПРИСЫЛАЕТ ДЕНЬГИ НА ТЕЛЕФОН" or q.l==5 and "  •  КАССА ВДВОЕ БОЛЬШЕ" or "")) S.show(p) return true
    end
    function S.collect(p,id)
        local b,t=Trade.byId[id],book(p) local q=b and t and t[id] if not good(q) then return end
        if q.l<3 and not near(p,Trade.spot(R,b),46) then c.note(p,"ЗАБРАТЬ КАССУ МОЖНО НА МЕСТЕ  •  С 3 УРОВНЯ ДЕНЬГИ ПРИСЫЛАЕТ УПРАВЛЯЮЩИЙ") return end
        local now=clock() local sum=floor(Trade.till(b,q,now)) if sum<50 then c.note(p,"КАССА ПОКА ПУСТА") return end
        q.s=0 q.t=now c.touch(p) c.earn(p,sum,"business") c.note(p,b.title.."  •  +"..dots(sum)) S.show(p) return sum
    end
    -- goods: drive to a store house and back, a third of the till at once
    function S.supply(p,id)
        local b,t=Trade.byId[id],book(p) local q=b and t and t[id] if not good(q) then return end local now=clock()
        if S.jobs[p] then S.jobs[p]=nil c.note(p,"ПОЕЗДКА ЗА ТОВАРОМ ОТМЕНЕНА") return S.show(p) end
        if (q.w or 0)>now then c.note(p,string.format("СКЛАД СОБЕРЁТ ЗАКАЗ ЧЕРЕЗ %d МИН",math.ceil((q.w-now)/60))) return end
        local home=Trade.spot(R,b) local list={} for _,w in ipairs(Trade.WARE) do if (V(X+w[1],0,w[2])-home).Magnitude>1100 then list[#list+1]=w end end
        local w=list[rnd:NextInteger(1,#list)] S.jobs[p]={b=b,phase="go",x=X+w[1],z=w[2],name=w[3],home=home,t=os.clock()} c.note(p,"ТОВАР ЖДЁТ  •  "..w[3]) S.show(p) return true
    end
    local function supplies()
        for p,j in pairs(S.jobs) do
            local w=where(p) if not p.Parent or not c.profile[p] then S.jobs[p]=nil
            elseif w and (w.X-j.x)^2+(w.Z-j.z)^2<36^2 and w.Y<40 then
                if j.phase=="go" then
                    j.phase="back" j.least=(V(j.x,0,j.z)-j.home).Magnitude/420 j.x,j.z,j.name,j.t=j.home.X,j.home.Z,j.b.title,os.clock() c.note(p,"ТОВАР У ВАС  •  ВЕЗИТЕ В "..j.b.title) S.show(p)
                elseif os.clock()-j.t>=j.least then
                    S.jobs[p]=nil local t=book(p) local q=t and t[j.b.id] if good(q) then local now=clock() local b=j.b q.s=min(Trade.cap(b,q.l),Trade.till(b,q,now)+b.fill*Trade.MUL[q.l]*Trade.SUPPLY.share) q.t=now q.w=now+Trade.SUPPLY.wait c.touch(p) c.note(p,"ПОЛКИ ПОЛНЫ  •  КАССА +"..dots(b.fill*Trade.MUL[q.l]*Trade.SUPPLY.share)) end S.show(p)
                end
            end
        end
    end
    S.supplies=supplies
    -- ===== air cargo: fetch it from one roof, set it down on another; every further load of the chain pays a little more
    local function pick(from,low,high,not_) local list={} for _,q in ipairs(pads) do local d=math.sqrt((q.x-from.x)^2+(q.z-from.z)^2) if q~=not_ and d>=low and d<=high then list[#list+1]=q end end return #list>0 and list[rnd:NextInteger(1,#list)] or nil end
    function S.cargo(p)
        if S.sky[p] then S.sky[p]=nil c.note(p,"ВОЗДУШНЫЙ ГРУЗ ОТМЕНЁН") return S.show(p) end
        local w=where(p) if not w then return end if (p:GetAttribute("Copters") or "")=="" and (p:GetAttribute("Copter") or "")=="" then c.note(p,"НУЖЕН ВЕРТОЛЁТ ИЛИ SKYBEE  •  САЛОН SKYLINE HELI В АЭРОПОРТУ") return end
        local here={x=w.X-X,y=w.Y,z=w.Z} local a=pick(here,150,2600) or pick(here,150,9999) if not a then return end
        S.sky[p]={phase="pick",to=a,chain=0,fare=0} c.note(p,"ГРУЗ ЖДЁТ НА КРЫШЕ  •  "..a.name) S.show(p) return true
    end
    function S.landed(p,x,y,z) -- from module Copter: he has set his machine down
        local s=S.sky[p] if not s then return end local q=s.to
        if (q.x-x)^2+(q.z-z)^2>Trade.SKY.reach^2 or abs(q.y-y)>9 then return end
        if s.phase=="pick" then
            local b=pick(q,900,5200,q) or pick(q,300,9999,q) s.phase="drop" s.from=q s.to=b s.fare=Trade.fare(q,b,s.chain) s.t=os.clock() c.note(p,"ГРУЗ НА БОРТУ  •  "..b.name.."  •  "..dots(s.fare))
        else
            if os.clock()-(s.t or 0)<math.sqrt((s.from.x-q.x)^2+(s.from.z-q.z)^2)/480 then return end
            c.earn(p,s.fare,"cargo") c.touch(p) local sum=s.fare s.chain+=1 local b=pick(q,900,5200,q) or pick(q,300,9999,q) s.from=q s.to=b s.fare=Trade.fare(q,b,s.chain) s.t=os.clock()
            c.note(p,"ДОСТАВЛЕНО  •  +"..dots(sum).."  •  СЛЕДУЮЩИЙ: "..b.name) S.done=(S.done or 0)+1
        end
        S.show(p) return true
    end
    -- ===== the event of the half hour
    local case
    local function clear() if case then case:Destroy() case=nil end workspace:SetAttribute("CityCase",nil) end
    function S.place(at) -- the golden case on the pavement
        clear() local hit=workspace:Raycast(at+V(0,14,0),V(0,-30,0)) local y=hit and hit.Position.Y or at.Y
        case=Instance.new("Model") case.Name="NYDCase" local function part(x,y_,z,sx,sy,sz,color,mat) local q=Instance.new("Part") q.Anchored=true q.CanCollide=false q.Size=V(sx,sy,sz) q.CFrame=C(at.X,y,at.Z)*C(x,y_,z) q.Color=Color3.fromHex(color) q.Material=mat or Enum.Material.Metal q.Parent=case return q end
        local body=part(0,1,0,3,1.9,1,"d9a92f") body.Reflectance=.12 part(0,2.15,0,1,.4,.3,"2a2320") for _,s in ipairs({-1,1}) do part(s*1,1.4,-.52,.4,.5,.1,"2a2320") end part(0,1,0,3.06,.14,1.06,"6b4a12")
        local l=Instance.new("PointLight") l.Color=Color3.fromRGB(255,214,110) l.Range=22 l.Brightness=2 l.Parent=body
        local q=c.prompt(body,"Забрать кейс","Золотой кейс",Enum.KeyCode.E) q.MaxActivationDistance=11 q.HoldDuration=.8
        q.Triggered:Connect(function(p) local r=c.rootOf(p) if not case or not r or (r.Position-body.Position).Magnitude>16 then return end clear() c.earn(p,12000,"case") c.touch(p) for _,o in ipairs(c.players()) do c.note(o,o==p and "КЕЙС ВАШ  •  +$12,000" or "КЕЙС УЖЕ ЗАБРАЛ "..p.DisplayName) end end)
        case.Parent=workspace workspace:SetAttribute("CityCase",string.format("%.0f;%.0f",at.X-X,at.Z)) return q
    end
    function S.tick(t)
        supplies() t=t or clock() local e=Trade.now(t) local slot=floor(t/Trade.SLOT) local id=e and e.id or nil
        if S.slot~=slot or S.on~=id then
            S.slot,S.on,S.event=slot,id,e workspace:SetAttribute("CityEvent",id) if id~="case" then clear() end
            if e then
                if id=="case" then local list=c.curbs() local s=list[rnd:NextInteger(1,#list)] S.place(s) end
                for _,p in ipairs(c.players()) do c.note(p,"СОБЫТИЕ  •  "..e.title.."  •  "..e.text) end
            end
        end
    end
    function S.boost(why) local e=S.event return e and e.k and e.why[why] and e.k or 1 end
    -- ===== the boards at the doors
    local folder=Instance.new("Folder") folder.Name="NYDTrade" folder.Parent=workspace S.folder=folder
    for _,b in ipairs(Trade.LIST) do
        local at=Trade.spot(R,b) local hit=workspace:Raycast(at+V(0,6,0),V(0,-20,0)) local y=hit and hit.Position.Y or 0
        local post=Instance.new("Part") post.Name="Board_"..b.id post.Anchored=true post.CanTouch=false post.Size=V(1.5,3.6,.4) post.CFrame=C(at.X,y+1.8,at.Z) post.Color=Color3.fromRGB(23,28,35) post.Material=Enum.Material.Metal post.Parent=folder
        local top=Instance.new("Part") top.Name="Lamp" top.Anchored=true top.CanCollide=false top.CanTouch=false top.CanQuery=false top.Size=V(1.6,.16,.5) top.CFrame=C(at.X,y+3.7,at.Z) top.Color=Color3.fromRGB(floor(b.color/65536),floor(b.color/256)%256,b.color%256) top.Material=Enum.Material.Neon top.Parent=folder
        local q=c.prompt(post,"Дела",b.title,Enum.KeyCode.B) q.MaxActivationDistance=9 q.Triggered:Connect(function(p) S.show(p) net:FireClient(p,"open",b.id) end)
    end
    local last=setmetatable({},{__mode="k"})
    net.OnServerEvent:Connect(function(p,op,id)
        local t=os.clock() if t-(last[p] or -9)<.2 then return end last[p]=t
        if op=="hello" then S.show(p) elseif op=="cargo" then S.cargo(p)
        elseif type(id)=="string" and Trade.byId[id] then if op=="buy" then S.buy(p,id) elseif op=="raise" then S.raise(p,id) elseif op=="collect" then S.collect(p,id) elseif op=="supply" then S.supply(p,id) end end
    end)
    if not c.still then task.spawn(function() while true do task.wait(.5) local ok,err=pcall(S.tick) if not ok then warn("[NYD] trade: "..tostring(err)) task.wait(20) end end end) end
    return S
end
-- ================================================================================================ client
-- c: G,R,player,street,Atlas,Copter,store,freeze(on),say(text,seconds),chime()
function Trade.client(c)
    local G,R,player,street,Atlas=c.G,c.R,c.player,c.street,c.Atlas local K={own={},acts={}} local net
    local function rgb(h) return Color3.fromRGB(floor(h/65536)%256,floor(h/256)%256,h%256) end
    local bold,heavy,plain=Enum.Font.GothamBold,Enum.Font.GothamBlack,Enum.Font.GothamMedium local gui,view
    K.dots=dots
    local function box(p,n,x,y,w,h,color,class,r) local f=Instance.new(class or "Frame") f.Name=n f.BorderSizePixel=0 f.Position=UDim2.fromOffset(x,y) f.Size=UDim2.fromOffset(w,h) f.BackgroundColor3=rgb(color or 0) if not color then f.BackgroundTransparency=1 end
        if r then local u=Instance.new("UICorner") u.CornerRadius=UDim.new(0,r) u.Parent=f end if f:IsA("TextButton") then f.Selectable=false f.Text="" end f.Parent=p return f end
    local function write(p,n,s,x,y,w,h,color,size,font,wrap) local t=box(p,n,x,y,w,h,nil,"TextLabel") t.Text=s t.TextColor3=rgb(color) t.TextSize=size t.Font=font or plain t.TextXAlignment=Enum.TextXAlignment.Left if wrap then t.TextWrapped=true t.TextYAlignment=Enum.TextYAlignment.Top else t.TextTruncate=Enum.TextTruncate.AtEnd end return t end
    local function button(p,n,s,x,y,w,h,bg,fg,fn,size) local b=box(p,n,x,y,w,h,bg,"TextButton",11) b.Text=s b.TextSize=size or 13 b.Font=heavy b.TextColor3=rgb(fg) if fn then b.Activated:Connect(fn) K.acts[n]=fn end return b end
    function K.till(b) local q=K.own[b.id] return q and min(Trade.cap(b,q.l),q.till+(os.clock()-K.at)*Trade.rate(b,q.l)) or 0 end
    function K.total() local s=0 for _,b in ipairs(Trade.LIST) do s+=K.till(b) end return s end
    local function send(op,id) if net then net:FireServer(op,id) end end
    local function route(name,at) if G.life then G.life.go({kind="story",icon="◆",name=name,p=at},true) end end
    local function clockText(s) return s>=3600 and string.format("%d ч %02d мин",floor(s/3600),floor(s%3600/60)) or string.format("%d мин",max(1,math.ceil(s/60))) end
    function K.line() -- what goes on in the city, one line
        local e,left,next_,after=Trade.now(workspace:GetServerTimeNow()) if e then return e.title.."  •  ещё "..clockText(left),e.text,true end return "ДАЛЬШЕ: "..after.title,"Начнётся через "..clockText(next_),false
    end
    function K.draw()
        if not K.on then return end table.clear(K.acts)
        if not gui then gui=Instance.new("ScreenGui") gui.Name="NYDTradeCard" gui.ResetOnSpawn=false gui.IgnoreGuiInset=true gui.DisplayOrder=63 gui.Parent=player:WaitForChild("PlayerGui") end
        local old=view and view:FindFirstChild("List",true) local at=old and old.CanvasPosition if view then view:Destroy() end K.live={}
        local vp=workspace.CurrentCamera.ViewportSize local inset=game:GetService("GuiService"):GetGuiInset().Y local tall=vp.X<vp.Y local k=tall and clamp(vp.X/390,.8,1.5) or clamp(min(vp.X/844,(vp.Y-inset)/354),.8,1.6)
        local W,H=vp.X/k,(vp.Y-inset)/k view=box(gui,"Shop",0,0,vp.X,vp.Y,0x0B0F14) view.BackgroundTransparency=.1 view.Active=true
        local page=box(view,"Page",0,inset,W,H) local s=Instance.new("UIScale") s.Scale=k s.Parent=page
        write(page,"Title","МОЙ БИЗНЕС",16,5,W-90,28,0xFFD479,20,heavy) K.sum=write(page,"Note","",16,31,W-90,20,0x9AA6B2,13)
        button(page,"Close","✕",W-56,8,42,38,0x222A34,0xFFFFFF,function() K.close() end,17)
        local cw,ch=tall and W-32 or min(264,(W-32)/2.8),238 local list=box(page,"List",16,56,W-32,H-62,nil,"ScrollingFrame") list.ScrollBarThickness=4 list.ScrollBarImageColor3=rgb(0x55616E) list.ScrollingDirection=tall and Enum.ScrollingDirection.Y or Enum.ScrollingDirection.X
        list.CanvasSize=tall and UDim2.fromOffset(0,(#Trade.LIST*(ch+10))*k) or UDim2.fromOffset((#Trade.LIST*(cw+10))*k,0)
        for i,b in ipairs(Trade.LIST) do
            local q=K.own[b.id] local w=cw-4
            local a=box(list,"Card_"..b.id,tall and 2 or (i-1)*(cw+10)+2,(tall and (i-1)*(ch+10) or 0)+2,w,ch,q and 0x18222C or 0x141A22,nil,16) local e=Instance.new("UIStroke") e.Color=rgb(b.color) e.Transparency=K.focus==b.id and 0 or q and .35 or .7 e.Thickness=K.focus==b.id and 2.4 or 1.4 e.Parent=a
            local disc=box(a,"Sign",12,12,44,44,b.color,nil,22) Atlas.icon(disc,b.icon,30,0x10151C)
            write(a,"Name",b.title,66,11,w-78,24,0xF3F6F9,16,heavy) write(a,"Kind",b.kind,66,34,w-78,18,0x9AA6B2,12)
            if q then
                for n=1,5 do box(a,"Level"..n,12+(n-1)*((w-24+6)/5),66,(w-24)/5-5,6,n<=q.l and b.color or 0x2C3742,nil,3) end
                write(a,"Rate","Уровень "..q.l.."  •  "..dots(Trade.rate(b,q.l)*3600).." в час",12,76,w-24,18,0xC9D2DB,12,bold)
                local till=write(a,"Till","",12,96,w-24,22,0x8FE8B4,17,heavy) local rail=box(a,"Rail",12,121,w-24,6,0x2C3742,nil,3) local fill=box(rail,"Fill",0,0,1,6,0x8FE8B4,nil,3) K.live[#K.live+1]={b=b,q=q,t=till,f=fill,w=w-24}
                local half=(w-30)/2 local far=q.l<3
                button(a,"Collect_"..b.id,far and "ЗАБРАТЬ НА МЕСТЕ" or "ЗАБРАТЬ",10,136,w-20,38,0x35B26E,0xFFFFFF,function() if q.l<3 and not K.near(b) then route(b.title,Trade.spot(R,b)) K.close() c.say("МАРШРУТ  •  "..b.title,3) else send("collect",b.id) end end,14)
                local price=Trade.price(b,q.l) button(a,"Raise_"..b.id,price and "УЛУЧШИТЬ\n"..dots(price) or "ВЫСШИЙ УРОВЕНЬ",10,182,half,42,price and 0xFFC94A or 0x2C3742,price and 0x14171B or 0x9AA6B2,price and function() send("raise",b.id) end or nil,12)
                local job=K.job and K.job.id==b.id button(a,"Supply_"..b.id,job and "ОТМЕНИТЬ" or (q.wait or 0)>0 and "СКЛАД: "..math.ceil(q.wait/60).." МИН" or "ЗА ТОВАРОМ",20+half,182,half,42,0x2C3742,0xF3F6F9,function() send("supply",b.id) if not K.job and (q.wait or 0)<=0 then K.go=true K.close() end end,12)
            else
                write(a,"Rate",dots(b.fill).." за "..floor(Trade.FULL/3600).." часов, даже пока вас нет",12,66,w-24,18,0xC9D2DB,12,bold) write(a,"About","Уровней пять, доход до трёх раз выше. С третьего управляющий сам присылает деньги.",12,88,w-24,50,0x9AA6B2,12,plain,true)
                local can=(player:GetAttribute("Cash") or 0)>=b.price button(a,"Buy_"..b.id,"КУПИТЬ  "..dots(b.price),10,142,w-20,42,can and 0xFFC94A or 0x2C3742,can and 0x14171B or 0xC9D2DB,function() send("buy",b.id) end,14)
                button(a,"Way_"..b.id,"ПОКАЗАТЬ НА КАРТЕ",10,190,w-20,36,0x222A34,0xC9D2DB,function() route(b.title,Trade.spot(R,b)) K.close() c.say("МАРШРУТ  •  "..b.title,3) end,12)
            end
        end
        local to=at if not to and K.focus then local i=Trade.byId[K.focus].index to=tall and Vector2.new(0,(i-1)*(ch+10)*k) or Vector2.new((i-1)*(cw+10)*k,0) end
        if to then list.CanvasPosition=to task.defer(function() if list.Parent then list.CanvasPosition=to end end) end K.fresh()
    end
    function K.near(b) local ch=player.Character local r=ch and ch:FindFirstChild("HumanoidRootPart") local w=street.on and r and r.Position or c.car() local s=Trade.spot(R,b) return w and (w.X-s.X)^2+(w.Z-s.Z)^2<44^2 end
    function K.fresh() -- the money grows before one's eyes
        for _,o in ipairs(K.live or {}) do local sum,cap=K.till(o.b),Trade.cap(o.b,o.q.l) o.t.Text=dots(sum)..(sum>=cap-1 and "   КАССА ПОЛНА" or "   из "..dots(cap)) o.f.Size=UDim2.fromOffset(max(1,o.w*sum/cap),6) end
        if K.sum and K.sum.Parent then local n=0 for _ in pairs(K.own) do n+=1 end K.sum.Text=n>0 and "Во всех кассах "..dots(K.total()) or "Касса растёт сама, даже пока вас нет в игре" end
    end
    function K.open(id) if K.on or street.menu then return false end K.on=true K.focus=id c.freeze(true) street.menu=true send("hello") K.draw() return true end
    function K.close() if not K.on then return end K.on=nil if view then view:Destroy() view=nil end if gui then gui:Destroy() gui=nil end K.live=nil street.menu=false c.freeze(false) end
    -- ===== marks in the world: the roof of the cargo, the golden case
    local pillar,tag,sign
    local function mark(at,color) -- a column of light one sees from afar
        if not at then if pillar then pillar.Parent=nil end return end
        if not pillar then pillar=Instance.new("Part") pillar.Name="TradeLight" pillar.Anchored=true pillar.CanCollide=false pillar.CanQuery=false pillar.CanTouch=false pillar.CastShadow=false pillar.Shape=Enum.PartType.Cylinder pillar.Material=Enum.Material.Neon pillar.Transparency=.72 end
        pillar.Size=V(420,9,9) pillar.CFrame=C(at+V(0,210,0))*A(0,0,math.pi/2) pillar.Color=rgb(color) if pillar.Parent~=workspace then pillar.Parent=workspace end
    end
    local function hud(at,label,color) -- a small sign at the edge of the screen: where, how far
        if not at then if tag then tag.Enabled=false end return end
        if not tag then tag=Instance.new("ScreenGui") tag.Name="NYDTradeSign" tag.IgnoreGuiInset=true tag.ResetOnSpawn=false tag.DisplayOrder=61 tag.Parent=player:WaitForChild("PlayerGui") sign=box(tag,"Sign",0,0,230,30,0x10151C,"TextLabel",10) sign.BackgroundTransparency=.25 sign.AnchorPoint=Vector2.new(.5,.5) sign.Font=heavy sign.TextSize=13 end
        local cam=workspace.CurrentCamera local vp=cam.ViewportSize local p=cam:WorldToViewportPoint(at) local x,y=p.X,p.Y if p.Z<0 then x=x>vp.X/2 and 0 or vp.X y=vp.Y*.4 end
        tag.Enabled=true sign.Text=label.."  "..floor((at-cam.CFrame.Position).Magnitude*.28+.5).." м" sign.TextColor3=rgb(color) sign.Position=UDim2.fromOffset(clamp(x,130,max(131,vp.X-130)),clamp(y,vp.Y*.22,vp.Y*.5))
    end
    local slow=0
    function K.tick(dt)
        slow-=dt if slow>0 then if K.sky and K.air_ then K.point() end return end slow=.3
        if K.on then K.fresh() end
        local s=K.sky if s then K.point() return end hud(nil)
        local case=workspace:GetAttribute("CityCase") if case then local x,z=case:match("(-?%d+);(-?%d+)") mark(V(R.origin+tonumber(x),0,tonumber(z)),0xFFD24A) if K.case~=case then K.case=case end else K.case=nil mark(nil) end
    end
    function K.point() local s=K.sky local at=V(R.origin+s.x,s.y,s.z) mark(at,s.phase=="pick" and 0xFFC24A or 0x62F0A0) if not K.air_ then hud(nil) return end hud(at+V(0,14,0),(s.phase=="pick" and "ЗАБРАТЬ: " or "СДАТЬ: ")..s.name,s.phase=="pick" and 0xFFC24A or 0x8FE8B4) end
    function K.air(dt) K.air_=true K.tick(dt) K.air_=false end -- while he flies
    function K.caseWay() local case=workspace:GetAttribute("CityCase") if not case then return false end local x,z=case:match("(-?%d+);(-?%d+)") route("ЗОЛОТОЙ КЕЙС",V(R.origin+tonumber(x),0,tonumber(z))) return true end
    function K.cargo() send("cargo") end
    task.spawn(function()
        net=c.store:WaitForChild("TradeNet",90) if not net then return end K.net=net
        net.OnClientEvent:Connect(function(op,a)
            if op=="open" then K.open(a)
            elseif op=="state" and type(a)=="table" then
                local was=K.job K.own=a.own or {} K.at=os.clock() K.job=a.job K.sky=a.sky K.known=true
                if a.job and (not was or was.phase~=a.job.phase) then route(a.job.phase=="go" and "ТОВАР: "..a.job.name or a.job.name,V(a.job.x,0,a.job.z)) end
                if was and not a.job and G.life and G.life.nav and G.life.nav.name==(was.phase=="go" and "ТОВАР: "..was.name or was.name) then G.life.go(nil) end
                if K.on then K.draw() end if G.phone and G.phone.refresh then G.phone.refresh() end
            end
        end) net:FireServer("hello")
    end)
    K.at=os.clock()
    return K
end
return Trade
