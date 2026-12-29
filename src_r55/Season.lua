-- R114. THE SEASON: twenty-eight days, thirty steps, a present on every step. Points come from everything a player does himself in the city
-- (work, races, jobs, arrests, tasks of the day), never from money that lies in a till. When the days are over the next season begins by itself;
-- what was reached and not taken is given out, the best hundred of the world get their prize. Kept in pr.life.season={n,x,g}, pr.life.keep, pr.life.salutes.
local Season={}
local floor,min,max,clamp,sqrt=math.floor,math.min,math.max,math.clamp,math.sqrt
Season.START=1798405200 -- 28.12.2026, midnight in Moscow
Season.LONG,Season.STEP,Season.TOP=28*86400,300,30
Season.PAINT0=18 -- numbers 19 to 24 of the palette
Season.MORE=2500 -- for every step above the last one
Season.LIST={
    {name="ОГНИ МАНХЭТТЕНА",title="ХРАНИТЕЛЬ ОГНЕЙ",paints={{0x3A1FA8,"ПОЛЯРНАЯ НОЧЬ"},{0xFF3D9A,"НЕОН БРОДВЕЯ"}},car="s1_spectra",color=0xFF6FB5},
    {name="ЛЁД ИСТ-РИВЕР",title="ЛЕДОКОЛ",paints={{0x0B8E9E,"ГЛУБИНА"},{0xEAF6FF,"ИНЕЙ"}},car="s2_serafina",color=0x7FDDEC},
    {name="САДЫ НА КРЫШАХ",title="САДОВНИК КРЫШ",paints={{0xFFB3C7,"САКУРА"},{0x4FA83D,"ЦЕНТРАЛЬНЫЙ ПАРК"}},car="s3_aervelto",color=0xFFB3C7},
}
Season.paints={} for i,q in ipairs(Season.LIST) do for j,c in ipairs(q.paints) do Season.paints[#Season.paints+1]={c[1],c[2],season=i,n=Season.PAINT0+(i-1)*2+j} end end
Season.CASH={2000,0,2500,3000,0,3500,0,4000,4500,0,5000,0,5500,6000,0,6500,0,7000,7500,15000,8000,0,8500,9000,20000,9500,0,10000,12000,0}
Season.FIRE={[2]=2,[7]=3,[12]=3,[17]=3,[22]=5,[27]=5}
Season.REST={paint=15000,title=5000,car=250000} -- when he has it already
Season.PRIZE={{1,300000},{3,200000},{10,100000},{100,25000}} -- up to that place in the world
Season.IDLE={business=true,trust=true,isle=true,gift=true,daily=true,paycheck=true,level=true,used_car=true,story=true,start=true,season=true,bribe=true,test=true}
function Season.at(t) local n=max(1,floor((t-Season.START)/Season.LONG)+1) return n,Season.START+n*Season.LONG-t,Season.LIST[(n-1)%#Season.LIST+1],(n-1)%#Season.LIST+1 end
function Season.level(x) return min(Season.TOP,floor(x/Season.STEP)) end
function Season.points(amount) return min(400,sqrt(amount),amount/12) end -- a fare of 300 is 17, a race of 2,000 is 45, a bag of 20,000 is 141
function Season.reward(k,i) -- k: which season of the list
    local q=Season.LIST[k]
    if i==5 then return {kind="paint",n=Season.PAINT0+(k-1)*2+1,color=q.paints[1][1],name=q.paints[1][2]} elseif i==15 then return {kind="paint",n=Season.PAINT0+(k-1)*2+2,color=q.paints[2][1],name=q.paints[2][2]}
    elseif i==10 then return {kind="title",id="s"..k,name=q.title} elseif i==Season.TOP then return {kind="car",id=q.car} elseif Season.FIRE[i] then return {kind="fire",n=Season.FIRE[i]} end
    return {kind="cash",sum=Season.CASH[i]}
end
local function dollars(n) return "$"..(tostring(floor(n)):reverse():gsub("(%d%d%d)","%1,"):reverse():gsub("^,","")) end
Season.dollars=dollars
function Season.says(r,Motors) -- a reward in words
    if r.kind=="cash" then return dollars(r.sum) elseif r.kind=="fire" then return "ФЕЙЕРВЕРК ×"..r.n elseif r.kind=="paint" then return "КРАСКА «"..r.name.."»" elseif r.kind=="title" then return "ТИТУЛ «"..r.name.."»" end
    for _,m in ipairs(Motors) do if m.id==r.id then return "МАШИНА "..m.series end end return "МАШИНА"
end
-- c: store,players(),profile(p),touch(p),publish(p),pay(p,sum),note(p,text),career() -> K,rootOf(p),ordered(name) -> store of numbers or nil,nameOf(uid),Motors
function Season.server(c)
    local S={shift=0,top={},rank={},sent={},at={},old={}} local net=Instance.new("RemoteEvent") net.Name="SeasonNet" net.Parent=c.store S.net=net
    local function now() return workspace:GetServerTimeNow()+S.shift end S.now=now
    local function show(p,pr) local s=pr.life.season local function set(k,v) if p:GetAttribute(k)~=v then p:SetAttribute(k,v) end end
        set("SeasonX",s.x) set("SeasonGot",s.g) set("Salutes",pr.life.salutes or 0) local t={} for k in pairs(type(pr.life.keep)=="table" and pr.life.keep or {}) do t[#t+1]=k end table.sort(t) set("SeasonKeep",","..table.concat(t,",")..",") end
    local function give(p,pr,k,i) -- hands out one step
        local r=Season.reward(k,i) pr.life.keep=type(pr.life.keep)=="table" and pr.life.keep or {} local rest
        if r.kind=="cash" then c.pay(p,r.sum) elseif r.kind=="fire" then pr.life.salutes=min(99,(tonumber(pr.life.salutes) or 0)+r.n)
        elseif r.kind=="paint" then if pr.life.keep["p"..r.n] then rest=Season.REST.paint else pr.life.keep["p"..r.n]=1 end
        elseif r.kind=="title" then local K=c.career() local b=K and K.book(p) if not b or b.titles[r.id] then rest=Season.REST.title else b.titles[r.id]=1 pcall(K.poke,p,true) end
        else if pr.owned[r.id] then rest=Season.REST.car else pr.owned[r.id]=true c.publish(p) end end
        if rest then c.pay(p,rest) end return r,rest
    end
    local function prize(p,uid,n) -- the place in the season that is over; asked once per server
        local t=S.old[n] if not t then local q=c.ordered("NYDSeason_"..n) if not q then return end t={} for i,e in ipairs(q:GetSortedAsync(false,100):GetCurrentPage()) do t[e.key]=i end S.old[n]=t end
        local i=t[tostring(uid)] if not i or not p.Parent then return end for _,q in ipairs(Season.PRIZE) do if i<=q[1] then c.pay(p,q[2]) c.note(p,"СЕЗОН "..n..": ВЫ "..i.."-Й В МИРЕ  •  "..dollars(q[2])) return i,q[2] end end
    end S.prize=prize
    local function book(p)
        local pr=c.profile(p) if not pr then return end pr.life=type(pr.life)=="table" and pr.life or {} local n,_,_,k=Season.at(now()) local s=pr.life.season
        if type(s)~="table" or type(s.n)~="number" or type(s.x)~="number" or s.x~=s.x or type(s.g)~="string" or #s.g~=Season.TOP then s={n=n,x=0,g=string.rep("0",Season.TOP)} pr.life.season=s c.touch(p) end
        s.x=clamp(floor(s.x),0,1e7)
        if s.n<n then -- the days are over: everything that was reached is given, a new page begins
            local old,many=s,0 local k0=(old.n-1)%#Season.LIST+1 pr.life.season={n=n,x=0,g=string.rep("0",Season.TOP)} s=pr.life.season S.sent[p]=nil
            for i=1,Season.level(old.x) do if old.g:sub(i,i)~="1" then give(p,pr,k0,i) many+=1 end end
            c.touch(p) c.note(p,"НАЧАЛСЯ СЕЗОН "..n.."  •  "..Season.LIST[k].name..(many>0 and "  •  НАГРАДЫ ПРОШЛОГО У ВАС" or ""))
            if old.x>0 then task.spawn(function() pcall(prize,p,p.UserId,old.n) end) end
        end
        show(p,pr) return s,pr,k
    end S.book=book
    function S.add(p,pts) -- points, whatever they are for
        local s,pr=book(p) if not s or not (pts>0) then return end local a=floor(s.x/Season.STEP) local f=(S.at[p] or 0)+pts local whole=floor(f) S.at[p]=f-whole if whole<1 then return end
        s.x=min(1e7,s.x+whole) local b=floor(s.x/Season.STEP) c.touch(p) show(p,pr)
        if b>a then local more=0 for i=a+1,b do if i>Season.TOP then more+=Season.MORE end end if more>0 then c.pay(p,more) end net:FireClient(p,"up",min(b,Season.TOP),more>0 and more or nil,b) end
    end
    function S.earned(p,amount,why) if type(amount)=="number" and amount>0 and not Season.IDLE[why] then S.add(p,Season.points(amount)) end end
    function S.claim(p,i) -- i: a step, or 0 for everything
        local s,pr,k=book(p) if not s or type(i)~="number" or i%1~=0 or i<0 or i>Season.TOP then return end local top,n,last=Season.level(s.x),0,nil
        for j=(i==0 and 1 or i),(i==0 and top or i) do if j<=top and s.g:sub(j,j)=="0" then s.g=s.g:sub(1,j-1).."1"..s.g:sub(j+1) last={j,give(p,pr,k,j)} n+=1 end end
        if n>0 then c.touch(p) show(p,pr) net:FireClient(p,"won",last[1],n,last[3]) end return n
    end
    function S.fire(p) -- a firework of his own, over his head, for everybody
        local s,pr=book(p) local r=c.rootOf(p) if not s or not r or (tonumber(pr.life.salutes) or 0)<1 or p:GetAttribute("Jail") or p:GetAttribute("InParking") or p:GetAttribute("InStore") then return false end
        if os.clock()-(S.lit and S.lit[p] or -99)<12 then return false end S.lit=S.lit or setmetatable({},{__mode="k"}) S.lit[p]=os.clock()
        local at=r.Position if p:GetAttribute("OnFoot")~=true and typeof(p:GetAttribute("CarPos"))=="Vector3" then at=p:GetAttribute("CarPos") end
        pr.life.salutes-=1 c.touch(p) show(p,pr) net:FireAllClients("fire",at,p.DisplayName) return true
    end
    -- the table of the world
    local names={} local function nameOf(uid) if names[uid]==nil then local ok,n=pcall(c.nameOf,uid) names[uid]=ok and type(n)=="string" and n or "Игрок" end return names[uid] end
    function S.write(p) local s=book(p) if not s or s.x<1 or S.sent[p]==s.x then return end local pr=c.profile(p) if pr.readOnly then return end local q=c.ordered("NYDSeason_"..s.n) if not q then return end local x=s.x if pcall(function() q:SetAsync(tostring(p.UserId),x) end) then S.sent[p]=x end end
    function S.refresh() local n=Season.at(now()) local q=c.ordered("NYDSeason_"..n) if not q then return end local t={} for _,e in ipairs(q:GetSortedAsync(false,50):GetCurrentPage()) do local uid=tonumber(e.key) if uid then t[#t+1]={uid,nameOf(uid),e.value} end end S.top=t S.topN=n end
    function S.table(p) -- the world as it was a few minutes ago, the people of this server as they are now
        local n=Season.at(now()) local t,seen={},{} if S.topN==n then for _,e in ipairs(S.top) do t[#t+1]={e[1],e[2],e[3]} seen[e[1]]=t[#t] end end
        for _,q in ipairs(c.players()) do local s=book(q) if s and s.x>0 then local e=seen[q.UserId] if e then e[3]=max(e[3],s.x) else t[#t+1]={q.UserId,q.Name,s.x} end end end
        table.sort(t,function(a,b) if a[3]~=b[3] then return a[3]>b[3] end return a[1]<b[1] end) local mine for i,e in ipairs(t) do if e[1]==p.UserId then mine=i end end while #t>50 do table.remove(t) end
        return t,mine
    end
    net.OnServerEvent:Connect(function(p,op,a) if op=="claim" then S.claim(p,a) elseif op=="fire" then S.fire(p) elseif op=="top" and os.clock()-(S.rank[p] or -9)>1 then S.rank[p]=os.clock() net:FireClient(p,"top",S.table(p)) end end)
    function S.gone(p) pcall(S.write,p) S.sent[p]=nil S.rank[p]=nil S.at[p]=nil end
    task.spawn(function() local k=0 while true do task.wait(3) k+=1 for i,p in ipairs(c.players()) do local ok,err=pcall(book,p) if not ok then warn("[NYD] season: "..tostring(err)) end if (k+i*7)%60==0 then task.spawn(function() pcall(S.write,p) end) end end if k%60==4 then task.spawn(function() pcall(S.refresh) end) end end end)
    return S
end
-- the page of the telephone. c: G,player,Motors,palette,net,ui={box,text,para,button,scroll,rgb},tell(note),draw(),open() -> is this page on the screen
function Season.client(c)
    local K={shift=0} local ui,player,Motors,G=c.ui,c.player,c.Motors,c.G local box,text,para,button=ui.box,ui.text,ui.para,ui.button
    local ink,panel,line,paper,dim,amber,mint=0x0C1118,0x161D27,0x2B3645,0xF4F8FC,0x9DB0C2,0xFFAE54,0x7CF0A8 local heavy=Enum.Font.GothamBlack local left,mid,right=Enum.TextXAlignment.Left,Enum.TextXAlignment.Center,Enum.TextXAlignment.Right
    local function now() return workspace:GetServerTimeNow()+K.shift end
    local function mine() local x=player:GetAttribute("SeasonX") or 0 return x,Season.level(x),player:GetAttribute("SeasonGot") or string.rep("0",Season.TOP) end
    function K.waiting() local _,n,g=mine() local k=0 for i=1,n do if g:sub(i,i)=="0" then k+=1 end end return k end
    function K.locked(i) local q=Season.paints[i-Season.PAINT0] if not q then return nil end return not string.find(player:GetAttribute("SeasonKeep") or "",",p"..i..",",1,true) and "★" or nil end
    function K.shown(i) local q=Season.paints[i-Season.PAINT0] if not q then return true end return q.season==select(4,Season.at(now())) or not K.locked(i) end
    local function burst(p,x,y,s,color) for i=0,3 do local f=box(p,x+s/2-1.5,y,3,s,color,0,2) f.Rotation=i*45 end box(p,x+s*.34,y+s*.34,s*.32,s*.32,0xFFFFFF,0,99) end
    local function picture(p,r,w)
        if r.kind=="cash" then local o=box(p,w/2-20,28,40,40,0x1D3B2A,0,99) text(o,0,0,40,40,"$",22,mint,mid,heavy)
        elseif r.kind=="fire" then burst(p,w/2-20,28,40,amber)
        elseif r.kind=="paint" then local o=box(p,w/2-20,28,40,40,r.color,0,99) local e=Instance.new("UIStroke") e.Color=ui.rgb(0xFFFFFF) e.Thickness=2 e.Parent=o box(o,9,6,12,7,0xFFFFFF,.35,99)
        elseif r.kind=="title" then text(p,0,26,w,44,"★",36,amber,mid,heavy)
        else -- the car: a silhouette of its colour
            local m for _,q in ipairs(Motors) do if q.id==r.id then m=q end end local h=m and c.palette[m.color] or amber local x=w/2-48
            box(p,x+24,28,46,18,h,0,9) box(p,x+30,31,34,12,0x10151C,.15,6) box(p,x,40,96,18,h,0,8) box(p,x+86,43,8,5,0xFFF3CC,0,2) box(p,x+2,43,7,5,0xE23A2E,0,2) for _,q in ipairs({14,64}) do local o=box(p,x+q,48,20,20,0x0A0D11,0,99) box(o,5,5,10,10,0xC9D2DB,0,99) end
        end
    end
    function K.page(p,w,h)
        local n,rest,def,k=Season.at(now()) local x,lv,g=mine() local tall=w<430 local days=math.ceil(rest/86400)
        local a=box(p,0,0,w,82,panel,0,16) box(a,7,12,4,58,def.color,0,2)
        text(a,20,8,200,15,"СЕЗОН "..n,11,def.color,left,heavy) text(a,20,22,w-(tall and 40 or 270),24,def.name,tall and 17 or 20,paper,left,heavy) text(a,w-170,8,156,15,days>1 and "ЕЩЁ "..days.." "..(days%10==1 and days~=11 and "ДЕНЬ" or days%10>1 and days%10<5 and (days<12 or days>14) and "ДНЯ" or "ДНЕЙ") or "ПОСЛЕДНИЕ ЧАСЫ",11,days<=3 and 0xFF7A6B or dim,right,heavy)
        local into=lv<Season.TOP and x%Season.STEP or (x%Season.STEP) box(a,20,51,w-36,8,line,0,4) if into>0 then box(a,20,51,max(8,(w-36)*into/Season.STEP),8,def.color,0,4) end
        if not tall then text(a,w-250,26,236,18,"ГЛАВНЫЙ ПРИЗ  •  "..Season.says({kind="car",id=def.car},Motors):gsub("МАШИНА ",""),12,amber,right,heavy) end
        text(a,20,62,w/2,16,lv<Season.TOP and "УРОВЕНЬ "..lv.." ИЗ "..Season.TOP or "ВСЕ "..Season.TOP.."  •  ДАЛЬШЕ ПО "..dollars(Season.MORE),11,paper,left,heavy) text(a,w/2,62,w/2-16,16,into.." / "..Season.STEP.." ОЧКОВ",11,dim,right)
        -- the thirty steps
        local cw,ch=104,136 local s=ui.scroll(p,0,90,w,ch+10,0) s.Name="SeasonTrack" s.ScrollingDirection=Enum.ScrollingDirection.X local at,see=2,0
        for i=1,Season.TOP do local r=Season.reward(k,i) local wide=r.kind=="car" and 170 or cw local got,can=g:sub(i,i)=="1",i<=lv
            local q=box(s,at,2,wide,ch,got and 0x141A20 or can and 0x33270F or r.kind=="car" and 0x26193A or panel,0,14) q.Name="SeasonStep_"..i if can and not got then local e=Instance.new("UIStroke") e.Color=ui.rgb(amber) e.Thickness=2 e.Parent=q end
            text(q,0,6,wide,16,tostring(i),12,can and amber or dim,mid,heavy) picture(q,r,wide) local words=para(q,6,73,wide-12,28,r.kind=="cash" and dollars(r.sum) or r.kind=="fire" and "ФЕЙЕРВЕРК ×"..r.n or r.kind=="car" and Season.says(r,Motors) or r.name,r.kind=="cash" and 13 or 11,got and dim or paper,heavy) words.TextXAlignment=mid
            if got then text(q,0,106,wide,22,"✓ ВАШЕ",11,mint,mid,heavy) elseif can then button(q,8,102,wide-16,28,"ЗАБРАТЬ",12,amber,ink,function() c.net():FireServer("claim",i) end).Name="SeasonTake_"..i else text(q,0,106,wide,22,i==lv+1 and "ЕЩЁ "..(i*Season.STEP-x) or "",11,dim,mid) end
            if i<=max(1,lv) then see=at end at+=wide+8 end
        s.CanvasSize=UDim2.fromOffset(at-6,0) s.CanvasPosition=Vector2.new(K.x or max(0,see-w*.35),0) s:GetPropertyChangedSignal("CanvasPosition"):Connect(function() K.x=s.CanvasPosition.X end)
        -- the table of the world and what to do
        local y=92+ch+18 local cwide=tall and w or floor((w-12)*.52) local th=tall and floor((h-y)*.52) or h-y
        local b=box(p,0,y,cwide,th,panel,0,16) b.Name="SeasonTop" text(b,14,8,cwide-28,18,"ЛУЧШИЕ В МИРЕ",12,amber,left,heavy) if K.mine then text(b,cwide-150,8,136,18,"ВЫ: "..K.mine.."-Й",12,mint,right,heavy) end
        local list=K.top or {} local sc=ui.scroll(b,10,30,cwide-20,th-38,#list*24)
        if #list==0 then para(sc,4,4,cwide-40,40,K.top and "Пока никого. Первые очки, и первое место ваше." or "Загружаю таблицу…",12,dim) end
        for i,e in ipairs(list) do local me=e[1]==player.UserId if me then box(sc,0,(i-1)*24,cwide-26,23,0x1D3B2A,0,7) end text(sc,4,(i-1)*24,30,23,tostring(i),12,i<=3 and amber or dim,mid,heavy) text(sc,40,(i-1)*24,cwide-140,23,e[2],12,me and mint or paper,left) text(sc,cwide-104,(i-1)*24,72,23,tostring(e[3]),12,dim,right,heavy) end
        local x2,y2,w2,h2=tall and 0 or cwide+12,tall and y+th+10 or y,tall and w or w-cwide-12,0 h2=h-y2 local d=box(p,x2,y2,w2,h2,panel,0,16)
        text(d,14,8,w2-28,18,"ОТКУДА ОЧКИ",12,amber,left,heavy) para(d,14,28,w2-28,h2-28-50,"Гонки, угоны, дела, аресты: больше платят, больше очков. Задание дня: +75 и больше. Сотня лучших в конце сезона получит до "..dollars(Season.PRIZE[1][2])..".",tall and 13 or 11,dim)
        local wait_,sal=K.waiting(),player:GetAttribute("Salutes") or 0 local bw=(w2-32)/2
        local all=button(d,12,h2-46,bw,38,wait_>0 and "ЗАБРАТЬ  •  "..wait_ or "ВСЁ ЗАБРАНО",11,wait_>0 and amber or line,wait_>0 and ink or dim,function() if K.waiting()>0 then c.net():FireServer("claim",0) end end) all.Name="SeasonAll"
        button(d,20+bw,h2-46,bw,38,"ФЕЙЕРВЕРК  •  "..sal,11,line,sal>0 and paper or dim,function() if (player:GetAttribute("Salutes") or 0)>0 then c.net():FireServer("fire") c.close() end end).Name="SeasonFire"
        if os.clock()-(K.asked or -99)>20 then K.asked=os.clock() c.net():FireServer("top") end
    end
    task.spawn(function() local net=c.net() if not net then return end net.OnClientEvent:Connect(function(op,a,b,d)
        if op=="top" then K.top=a K.mine=b if c.open() then c.draw() end
        elseif op=="up" then local _,_,_,k=Season.at(now()) c.chime() c.tell({kind="task",title="СЕЗОН: УРОВЕНЬ "..(d or a),text=b and "Дорожка пройдена, за уровень "..dollars(b) or Season.says(Season.reward(k,a),Motors)..". Забрать: телефон, страница «Сезон».",mark="★",color=Season.LIST[k].color}) if c.open() then c.draw() end
        elseif op=="won" then local _,_,_,k=Season.at(now()) local r=Season.reward(k,a) c.chime() if r.kind=="car" and G.rise and G.rise.salute then local cam=workspace.CurrentCamera.CFrame.Position G.rise.salute({mid=CFrame.new(cam.X,0,cam.Z),y=max(0,cam.Y-20)}) end
            if b>1 then c.tell({kind="task",title="НАГРАДЫ СЕЗОНА: "..b,text="Последняя: "..Season.says(r,Motors),mark="★",color=mint}) elseif r.kind~="cash" then c.tell({kind="task",title=Season.says(r,Motors),text=r.kind=="car" and "Ждёт в вашем паркинге." or r.kind=="paint" and "Открыта в тюнинге для любой машины." or r.kind=="title" and "Надеть: телефон, «Путь», титулы." or "Запуск: телефон, страница «Сезон».",mark="★",color=mint}) end if c.open() then c.draw() end
        elseif op=="fire" and typeof(a)=="Vector3" and G.rise and G.rise.salute then local cam=workspace.CurrentCamera.CFrame.Position if ((cam-a)*Vector3.new(1,0,1)).Magnitude<2400 then task.spawn(function() for i=1,2 do G.rise.salute({mid=CFrame.new(a),y=max(0,a.Y-(i==1 and 30 or 0))}) task.wait(4) end end) if a and b~=player.DisplayName and (cam-a).Magnitude<500 then c.tell({kind="feed",title=tostring(b),text="запускает фейерверк",color=amber}) end end end
    end) end)
    for _,k in ipairs({"SeasonX","SeasonGot","Salutes"}) do player:GetAttributeChangedSignal(k):Connect(function() if c.open() and not K.late then K.late=true task.delay(.05,function() K.late=nil if c.open() then c.draw() end end) end end) end
    return K
end
return Season
