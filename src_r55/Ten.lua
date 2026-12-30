-- R138. THE TEN: what one does in this city, and why. Ten people own it; the last of them took the garage of Vince and with it the share of
-- the player. Whoever is new is nobody, number eleven. For each of the ten: three jobs (they are done with everything the city already has:
-- tills, stolen cars, races, houses, the truck, the police), a meeting (a scene), a duel. A beaten one leaves money, a favour for ever and
-- his place in the list. The server alone counts; everything is kept in pr.life.ten = {n = beaten, m = {jobs done}, seen, king}.
local Ten={}
local V,C,A=Vector3.new,CFrame.new,CFrame.Angles
local floor,min,max,pi=math.floor,math.min,math.max,math.pi
-- jobs: k what counts, n how often, s stars at least, win; word: the line on the screen
local function job(k,n,word,more) local t=more or {} t.k,t.n,t.word=k,n,word return t end
-- type of the duel: car (bring his car home with the police behind you), run (get rid of the police), cash (earn it in time), race (win it)
Ten.list={ -- from the last to the first
    {no=10,name="ТОММИ ШНУРОК",role="перекупает краденое",at="dealer_yard",who=3,color=0xE3A81C,car="treff",keep=true,pay=3000,
        jobs={job("robbery",1,"Ограбить кассу"),job("fence",1,"Угнать и сдать машину"),job("escape",1,"Уйти от полиции",{s=2})},
        duel={kind="car",stars=2,time=210,word="ДОВЕЗИТЕ ЕГО МАШИНУ ДО СВОЕГО ПАРКИНГА"},
        say={"Это ты вычистил кассу на моей улице? Милый почерк.","Доедешь до дома на моей тачке, забирай насовсем."},
        gain={"fence",1.10,"Скупщик платит на 10 % больше"},last="Машину я и так хотел менять."},
    {no=9,name="МАДАМ ЛУ",role="держит все кассы Шестой авеню",at="store6",who=8,color=0xC2436B,car="miravo",pay=5000,
        jobs={job("robbery",3,"Ограбить три кассы"),job("atm",2,"Вскрыть два банкомата"),job("race",1,"Доехать до финиша в гонке")},
        duel={kind="cash",need=2500,time=420,word="ДОБУДЬТЕ $2,500 ГРАБЕЖОМ"},
        say={"Двенадцать магазинов платят мне за тишину. А ты шумишь.","Семь минут. Собери мою дневную выручку, и улица твоя."},
        gain={"robbery",1.15,"Кассы дают на 15 % больше"},last="Ладно. Хоть кто-то работает руками."},
    {no=8,name="БРАТ КЛАКСОН",role="король ночных гонок",at="race1",who=5,color=0xE0622E,car="skyr",pay=7000,
        jobs={job("race",1,"Выиграть гонку",{win=true}),job("escape",2,"Дважды уйти от полиции",{s=2}),job("fence",2,"Сдать две угнанные машины")},
        duel={kind="race",race="race1",time=600,word="ВЫИГРАЙТЕ ГОНКУ НА ТАЙМС-СКВЕР"},
        say={"На Таймс-сквер есть одно правило: первым приезжаю я.","Становись на линию. Проиграешь, будешь мыть мне диски."},
        gain={"race",1.15,"Призы гонок на 15 % больше"},last="Мне просто светофор не понравился."},
    {no=7,name="САПЁР ГАС",role="у него своя полиция",at="shop1",who=2,color=0x6B705C,car="rampart",pay=10000,
        jobs={job("robbery",4,"Ограбить четыре кассы"),job("escape",1,"Уйти от полиции с тремя звёздами",{s=3}),job("atm",4,"Вскрыть четыре банкомата")},
        duel={kind="run",stars=3,time=300,word="ОТОРВИТЕСЬ ОТ ПОЛИЦИИ"},
        say={"Один мой звонок, и за тобой едет полгорода.","Я уже позвонил. Беги."},
        gain={"search",.85,"Полиция теряет вас быстрее на 15 %"},last="Перезвоню им, скажу, что ошибся номером."},
    {no=6,name="ГОСПОЖА БЛИК",role="у неё всё, что пропало из домов",at="store3",who=10,color=0x9A62D6,car="suprema",pay=14000,
        jobs={job("burglary",3,"Сбыть добычу из трёх домов"),job("fence",2,"Сдать две угнанные машины"),job("race",1,"Выиграть гонку",{win=true})},
        duel={kind="car",stars=3,time=240,word="ДОВЕЗИТЕ ЕЁ МАШИНУ ДО СВОЕГО ПАРКИНГА"},
        say={"Серьги твоей соседки давно лежат у меня.","Камни в багажнике. Провезёшь мимо постов, и я ухожу."},
        gain={"burglary",1.15,"Добыча из домов дороже на 15 %"},last="Оставлю себе только те, что поменьше."},
    {no=5,name="КАПИТАН РИФ",role="порт и всё, что плывёт ночью",at="fence1",who=6,color=0x3E7FB8,car="gelande",pay=20000,
        jobs={job("crime",15000,"Добыть $15,000 на делах",{sum=true}),job("escape",2,"Дважды уйти с тремя звёздами",{s=3}),job("atm",6,"Вскрыть шесть банкоматов")},
        duel={kind="cash",need=9000,time=600,word="ДОБУДЬТЕ $9,000 НА ДЕЛАХ"},
        say={"Через мой пирс идёт всё, у чего нет документов.","Корабль ждёт десять минут. Собери на билет."},
        gain={"fine",.5,"Штраф при аресте вдвое меньше"},last="Море большое. Найду другой пирс."},
    {no=4,name="НЕОН",role="ей платят все клубы",at="aurora",who=12,color=0x2FD0C8,car="aervelto",pay=28000,
        jobs={job("race",3,"Выиграть три гонки",{win=true}),job("jump",1,"Приземлиться с парашютом в круг"),job("fence",3,"Сдать три угнанные машины")},
        duel={kind="race",race="race3",time=720,word="ВЫИГРАЙТЕ «БОЛЬШОЙ КРУГ»"},
        say={"Этот город красив только на скорости. Остальное реклама.","Большой круг. Без отговорок."},
        gain={"paycheck",2,"Зарплата города вдвое больше"},last="Красиво едешь. Почти как я."},
    {no=3,name="ГЕНЕРАЛ ХОЛТ",role="его броневики возят чужие деньги",at="arms",who=4,color=0x7B8794,car="kaban",pay=40000,
        jobs={job("escape",1,"Уйти от спецназа с четырьмя звёздами",{s=4}),job("crime",30000,"Добыть $30,000 на делах",{sum=true}),job("burglary",4,"Сбыть добычу из четырёх домов")},
        duel={kind="run",stars=4,time=360,word="ОТОРВИТЕСЬ ОТ СПЕЦНАЗА"},
        say={"Тридцать лет службы. Таких, как ты, я видел сотни.","Мои люди уже внизу. Покажи, чему научился."},
        gain={"atm",1.25,"Банкоматы дают на 25 % больше"},last="Отставить. Пусть идёт."},
    {no=2,name="МИСТЕР КРОСС",role="считает деньги Короля",at="bank",who=7,color=0xC39A45,car="regent",pay=60000,
        jobs={job("crime",50000,"Добыть $50,000 на делах",{sum=true}),job("escape",2,"Дважды уйти с четырьмя звёздами",{s=4}),job("fence",4,"Сдать четыре угнанные машины")},
        duel={kind="car",stars=4,time=270,word="ДОВЕЗИТЕ ЕГО БУХГАЛТЕРИЮ ДОМОЙ"},
        say={"Ты стоишь ровно столько, сколько о тебе знают. Я знаю всё.","Книги Короля в моей машине. Возьмёшь, и он тебя заметит."},
        gain={"crime",1.10,"Все дела приносят на 10 % больше"},last="Дебет с кредитом сошлись. Не в мою пользу."},
    {no=1,name="КОРОЛЬ",role="город принадлежит ему",at="home_parktower",who=1,color=0xF2C14E,car="sovereign",keep=true,pay=150000,
        jobs={job("crime",100000,"Добыть $100,000 на делах",{sum=true}),job("escape",1,"Уйти от армии с пятью звёздами",{s=5}),job("race",3,"Выиграть три гонки",{win=true})},
        duel={kind="car",stars=5,time=330,word="УГОНИТЕ МАШИНУ КОРОЛЯ ДОМОЙ"},
        say={"Одиннадцатый. В гараже твоего друга теперь прачечная.","Вот моя машина. Доедешь до дома, и город твой."},
        gain={"crime",1.15,"Корона: все дела приносят ещё на 15 % больше"},last="Окна выходят на парк. Поливай цветы."},
}
Ten.CRIME={robbery=true,tide_vault=true,fence=true,gold=true,burglary=true,atm=true,turf=true}
Ten.REACH=24
function Ten.of(n) return Ten.list[(n or 0)+1] end -- n beaten: who is next
function Ten.clean(t)
    t=type(t)=="table" and t or {} local n=type(t.n)=="number" and t.n==t.n and math.clamp(floor(t.n),0,10) or 0 local m={}
    for i=1,3 do local x=type(t.m)=="table" and t.m[i] m[i]=type(x)=="number" and x==x and math.clamp(floor(x),0,1e7) or 0 end
    return {n=n,m=m,seen=t.seen==true,king=t.king==true}
end
function Ten.done(b,m) if not b then return false end for i,q in ipairs(b.jobs) do if (m[i] or 0)<q.n then return false end end return true end
-- where he stands (on the pavement, looking at the road)
function Ten.place(R,spots,b)
    local p for _,s in ipairs(spots) do if s.id==b.at then p=s.p end end if not p then return end
    p=V(p.X,0,p.Z) local e,_,t=R.near(p.X,p.Z) local q=e and V(e.a.x+e.dx*t,0,e.a.z+e.dz*t) or p+V(0,0,-10)
    if (q-p).Magnitude<1 then q=p+V(0,0,-10) end return CFrame.lookAt(p,q)
end
local function cash(n) return "$"..tostring(floor(n)):reverse():gsub("(%d%d%d)","%1,"):reverse():gsub("^,","") end
Ten.cash=cash
local function up(s) return (s:gsub("[%z\1-\127\194-\244][\128-\191]*",function(c) local n=utf8.codepoint(c) if n>=0x430 and n<=0x44F then return utf8.char(n-32) elseif n==0x451 then return utf8.char(0x401) end return c:upper() end)) end -- string.upper knows only Latin letters
Ten.up=up
-- ================================================================================================ server
-- c: R,store,spots,players(),life(p),touch(p),pay(p,sum,why),stars(p),setStars(p,n),give(p,id,pos,yaw),curb(cf),gate(p),park(p),own(p,id) -> new,
-- rootOf,carAt,mates(p) -> list,starting(p),officer(p),crown(p),now
function Ten.server(c)
    local R=c.R local now=c.now or os.clock local S={duel=setmetatable({},{__mode="k"}),peak=setmetatable({},{__mode="k"})} local net
    local met=setmetatable({},{__mode="k"}) local clean=setmetatable({},{__mode="k"}) -- what has been looked over since it was loaded
    local function tell(p,...) if net then net:FireClient(p,...) end end
    local function state(p) local l=c.life(p) if not l then return end if l.ten==nil or clean[l]~=l.ten then l.ten=Ten.clean(l.ten) clean[l]=l.ten end return l.ten end
    S.state=state
    function S.push(p)
        local t=state(p) if not t then return end local d=S.duel[p]
        p:SetAttribute("TenNo",11-t.n)
        tell(p,"state",{n=t.n,m=t.m,seen=t.seen,duel=d and {left=d.till-now(),sum=d.sum,goal=d.goal,kind=d.b.duel.kind} or nil})
    end
    function S.boost(p,why) -- what the beaten ones left behind
        local l=c.life(p) local t=l and l.ten local n=type(t)=="table" and t.n or 0 if type(n)~="number" or n<=0 then return 1 end
        local k=1 for i=1,min(n,10) do local g=Ten.list[i].gain if g[1]==why or g[1]=="crime" and Ten.CRIME[why] then k*=g[2] end end return k
    end
    local function finish(p,ok,why)
        local d=S.duel[p] if not d then return end S.duel[p]=nil local t=state(p) if not t then return end
        if not ok then tell(p,"lost",why,d.b.no) S.push(p) return end
        c.setStars(p,0) t.n+=1 t.m={0,0,0} met[p]=nil if t.n>=10 then t.king=true if c.crown then c.crown(p) end end c.touch(p)
        local new=d.b.keep and c.own(p,d.b.car) or false
        c.pay(p,d.b.pay,"ten") if d.b.duel.kind=="car" then c.park(p) end
        tell(p,"won",d.b.no,d.b.pay,new) S.push(p)
    end
    S.finish=finish
    local function count(p,kind,amount,x)
        local t=state(p) local b=t and Ten.of(t.n) if not b then return end
        local d=S.duel[p]
        if d then
            if d.b.duel.kind=="cash" and Ten.CRIME[kind] then d.sum+=amount or 0 if d.sum>=d.b.duel.need then finish(p,true) else S.push(p) end
            elseif d.b.duel.kind=="race" and kind=="race" and x and x.id==d.b.duel.race then if x.place==1 then finish(p,true) else tell(p,"again") end end
            return
        end
        if c.starting and c.starting(p) then return end
        for i,q in ipairs(b.jobs) do
            local fits=q.k==kind or q.k=="crime" and Ten.CRIME[kind]
            if fits and q.s and (amount or 0)<q.s then fits=false end
            if fits and q.win and not (x and x.place==1) then fits=false end
            if fits and t.m[i]<q.n then
                t.m[i]=min(q.n,t.m[i]+(q.sum and floor(amount or 0) or 1)) c.touch(p)
                local all=Ten.done(b,t.m) tell(p,"mark",i,t.m[i],q.n,all) S.push(p) if kind~="crime" and q.k~="crime" then break end
            end
        end
    end
    -- everything that brings money, and what does not: kind, dollars (or stars), more. Friends of one crew who are near share the job.
    function S.event(p,kind,amount,x)
        if kind=="arrest" then -- on the other side of the law an arrest stands for any job
            local t=state(p) local b=t and Ten.of(t.n) if not b or S.duel[p] then return end
            for i,q in ipairs(b.jobs) do if t.m[i]<q.n then t.m[i]=q.sum and min(q.n,t.m[i]+5000) or t.m[i]+1 c.touch(p) tell(p,"mark",i,t.m[i],q.n,Ten.done(b,t.m)) S.push(p) return end end return
        end
        count(p,kind,amount,x)
        if kind~="race" and kind~="escape" then for _,q in ipairs(c.mates and c.mates(p) or {}) do if q~=p then count(q,kind,amount,x) end end end
    end
    function S.bust(p) S.peak[p]=0 if S.duel[p] then finish(p,false,"bust") end end
    function S.where(p) local t=state(p) local b=t and Ten.of(t.n) return b and Ten.place(R,c.spots,b),b end
    -- the duel begins after the scene
    function S.begin(p)
        local t=state(p) local cf,b=S.where(p) if not b or S.duel[p] or not Ten.done(b,t.m) then return false end
        local r=c.rootOf(p) if not r or not p:GetAttribute("OnFoot") or c.stars(p)>0 then return false end
        if ((r.Position-cf.Position)*V(1,0,1)).Magnitude>Ten.REACH+14 then return false end
        local q=b.duel local d={b=b,t=now(),till=now()+q.time,sum=0} S.peak[p]=0
        if q.kind=="car" then local pos,yaw=c.curb(cf) if not c.give(p,b.car,pos,yaw) then return false end d.goal=c.gate(p) d.from=now() end
        S.duel[p]=d if q.stars then c.setStars(p,q.stars) end met[p]=b.no tell(p,"duel",b.no) S.push(p) return true
    end
    local function flat(a) return a*V(1,0,1) end
    function S.tick()
        local t=now()
        for _,p in ipairs(c.players()) do
            local w=c.stars(p) local was=S.peak[p] or 0
            if w>was then S.peak[p]=w elseif w==0 and was>0 then S.peak[p]=0 if not (S.duel[p]) then S.event(p,"escape",was) end end
            local d=S.duel[p]
            if d then
                local q=d.b.duel
                if q.kind=="run" and w==0 and t-d.t>6 then finish(p,true)
                elseif q.kind=="car" then local at=c.carAt[p] if p:GetAttribute("OnFoot") then d.foot=(d.foot or 0)+.5 if d.foot>25 then finish(p,false,"left") end else d.foot=0 if at and d.goal and flat(at-d.goal).Magnitude<46 and t-d.t>8 then finish(p,true) end end end
                if S.duel[p] and t>d.till then finish(p,false,"late") end
            end
        end
    end
    net=Instance.new("RemoteEvent") net.Name="TenNet" net.Parent=c.store S.net=net
    local asked=setmetatable({},{__mode="k"})
    net.OnServerEvent:Connect(function(p,op)
        if asked[p] and now()-asked[p]<.25 and op~="go" then return end asked[p]=now()
        if op=="hello" then S.push(p) elseif op=="seen" then local t=state(p) if t and not t.seen then t.seen=true c.touch(p) end
        elseif op=="go" then if not S.begin(p) then tell(p,"no") end
        elseif op=="quit" and S.duel[p] then finish(p,false,"quit") end
    end)
    if not c.still then task.spawn(function() while true do task.wait(.5) local ok,err=pcall(S.tick) if not ok then warn("[NYD] ten: "..tostring(err)) task.wait(4) end end end) end
    return S
end
-- ================================================================================================ client
-- c: G,R,player,street,ui,store,spots,Motors,say(title,sub,sec,color),chime(),go(place),car(),ui kit for the page (from Phone)
function Ten.client(c)
    local G,R,player,street=c.G,c.R,c.player,c.street local K={s=nil,Ten=Ten} local net local GOLD,RED,GREEN=0xF2C14E,0xFF6A5C,0x9BE36C
    local spots=c.spots local byId={} for _,s in ipairs(spots) do byId[s.id]=s end
    local function current() return K.s and Ten.of(K.s.n) end K.current=current
    local function place(b) b=b or current() if not b then return end K.at=K.at or {} local q=K.at[b.no] if q==nil then q=Ten.place(R,spots,b) or false K.at[b.no]=q end return q or nil end K.place=place
    -- the nearest place where a job can be done
    local KIND={robbery=function(s) return s.kind=="store" and s.shop~="credit" and s.shop~="trust" end,fence=function(s) return s.kind=="fence" end,race=function(s) return s.kind=="race" end,burglary=function(s) return s.id=="house0" end,jump=function(s) return s.kind=="jump" end}
    function K.near(kind,at)
        if kind=="atm" then return G.atm and G.atm.near(at) end
        local f=KIND[kind=="crime" and "robbery" or kind] if not f then return end local best,bd for _,s in ipairs(spots) do if f(s) then local d=((s.p-at)*V(1,0,1)).Magnitude if not bd or d<bd then best,bd=s.p,d end end end return best
    end
    local function metres(d) return floor(d*.28+.5).." м" end
    local function flat(a,b) return ((a-b)*V(1,0,1)).Magnitude end
    function K.left() return K.till and max(0,K.till-os.clock()) or 0 end
    function K.duelling() return K.s~=nil and K.s.duel~=nil end
    function K.goal(at) -- title, line, how far, where, part, colour
        local b=current() if not b then return end local d=K.s.duel
        if d then
            local left=K.left() local clock=string.format("%d:%02d",floor(left/60),floor(left%60)) local q=b.duel
            if q.kind=="car" then return q.word,"ОСТАЛОСЬ "..clock,d.goal and metres(flat(d.goal,at)) or "",d.goal,nil,RED end
            if q.kind=="cash" then return q.word,cash(d.sum or 0).." ИЗ "..cash(q.need),clock,K.near("robbery",at),min(1,(d.sum or 0)/q.need),GOLD end
            if q.kind=="race" then local s=byId[q.race] return q.word,"ОСТАЛОСЬ "..clock,s and metres(flat(s.p,at)) or "",s and s.p,nil,GOLD end
            return q.word,"ПОКА НЕ ПОГАСНУТ ЗВЁЗДЫ",clock,nil,nil,RED
        end
        if Ten.done(b,K.s.m) then
            local cf=place(b) if not cf then return end local far=flat(cf.Position,at)
            return b.name.." ЖДЁТ ВАС",far<60 and (street.on and ((player:GetAttribute("Wanted") or 0)>0 and "СНАЧАЛА УЙДИТЕ ОТ ПОЛИЦИИ" or "ПОДОЙДИТЕ К НЕМУ") or "ВЫЙДИТЕ ИЗ МАШИНЫ") or "ПОЕДИНОК ЗА ЕГО МЕСТО",metres(far),cf.Position,nil,GOLD
        end
        for i,q in ipairs(b.jobs) do local m=K.s.m[i] or 0 if m<q.n then
            local to=K.near(q.k,at) local got=q.sum and cash(m).." ИЗ "..cash(q.n) or m.." ИЗ "..q.n
            return up(q.word),"№"..b.no.." "..b.name.."  •  "..got,to and metres(flat(to,at)) or "",to,nil,nil
        end end
    end
    -- in the car the line comes when something has changed, when one stands, and in a duel
    function K.on() if K.off or not current() or player:GetAttribute("Start")~=nil or player:GetAttribute("StartFilm")~=nil then return false end return K.duelling() or Ten.done(current(),K.s.m) or os.clock()<(K.fresh or 0) or c.slow() end
    -- ---------- the scenes
    local function people() local f=game:GetService("ReplicatedStorage"):FindFirstChild("MidtownPeople") return f and f:GetChildren() or {} end
    local function copy(ch)
        if not ch or not G.driverPool then return end local was=ch.Archivable ch.Archivable=true local ok,q=pcall(function() return ch:Clone() end) ch.Archivable=was if not ok or not q then return end
        for _,d in ipairs(q:GetDescendants()) do if d:IsA("Tool") or d:IsA("LuaSourceContainer") or d:IsA("BillboardGui") or d:IsA("Sound") or d:IsA("ForceField") then d:Destroy() elseif d:IsA("BasePart") then d.LocalTransparencyModifier=0 end end
        local rec=G.driverPool:figure(q) q:Destroy() return rec
    end
    local function film(list,b,after)
        if not (G.story and G.story.film) then after() return end
        local boss,hero,vince,car,cf local over=false local o={}
        o.start=function(set) o.set=set
            hero=copy(player.Character) or people()[2] and G.driverPool:figure(people()[2]) local cast=game:GetService("ReplicatedStorage"):FindFirstChild("NYDCast") local v=cast and cast:FindFirstChild("Vince") vince=v and G.driverPool:figure(v)
            if b then local l=people() local m=l[(b.who-1)%max(1,#l)+1] boss=m and G.driverPool:figure(m) cf=place(b)
                local spec for _,m_ in ipairs(c.Motors) do if m_.id==b.car then spec=m_ end end if spec and G.trafficModel3 then o.build=function() local paint=c.palette[spec.color] or 0x15171C car=G.trafficModel3(spec.asset.."_v3",paint) or G.trafficModel3(spec.asset.."_t3",paint) end o.build() end end end
        o.frame=function(s,t)
            local function put(f,at,look,pose,n) if f and at then G.story.stand(f,CFrame.lookAt(at,V(look.X,at.Y,look.Z)),pose or "stand",n,t) end end
            if cf then
                if not car and o.build and t<.2 then o.build() end
                if car then if s.car then car.Parent=o.set car:PivotTo(cf*C(9.5,.06,-11.5)*A(0,pi/2,0)) else car.Parent=nil end end
                if s.boss then put(boss,(cf*C(0,.3,-2.6)).Position,(cf*C(-1.6,0,-9)).Position) end
                if s.hero then put(hero,(cf*C(-1.6,.3,-8.6)).Position,(cf*C(0,0,-2.6)).Position) end
            end
            if s.pair then put(vince,s.pair[1],s.pair[2]) put(hero,s.pair[2],s.pair[1]) end
        end
        o.hide=function() for _,q in ipairs({boss or false,hero or false,vince or false}) do if q and q.model.Parent then q.model.Parent=nil end end end
        o.done=function() for _,q in ipairs({boss or false,hero or false,vince or false}) do if q then pcall(function() q.model:Destroy() end) end end if car then pcall(function() car:Destroy() end) end if not over then over=true task.defer(after) end end
        if not G.story.film(list,o) and not over then over=true after() end
    end
    K.film=film
    local function lerp(a,b,k) return a:Lerp(b,k) end
    function K.meetShots(b)
        local cf=place(b) local function eye(a1,a2,l1,l2,fov) return function(k) return CFrame.lookAt((cf*C(lerp(a1,a2,k))).Position,(cf*C(lerp(l1,l2,k))).Position),fov end end
        return {
            {at=cf.Position,len=4.4,car=true,boss=true,title="№"..b.no.."   "..b.name,caption=up(b.role),cam=eye(V(-34,24,-46),V(-15,8,-27),V(2,5,0),V(1,3.6,-3),52)},
            {at=cf.Position,len=5.6,car=true,boss=true,hero=true,who=b.name,cam=eye(V(-4.4,4.7,-10.5),V(-3.4,4.5,-9.4),V(.2,4.1,-2.6),V(.1,4.2,-2.6),44),say={{.5,b.say[1]}}},
            {at=cf.Position,len=5.4,car=true,boss=true,hero=true,who=b.name,cam=eye(V(5.4,3.6,-8.6),V(6.4,3.4,-7.4),V(-.6,4,-3.4),V(-.8,4,-4),50),say={{.4,b.say[2]}}},
        }
    end
    function K.introShots()
        local X=R.origin local function spot(id,x,z) local s=byId[id] return s and s.p or V(X+x,0,z) end
        local tower=spot("home_parktower",800,900) local bank=spot("bank",-640,2300) local home=spot("home_studio",-431,1121)
        local function high(p,a,b,l1,l2,fov) return function(k) return CFrame.lookAt(p+lerp(a,b,k),p+lerp(l1,l2,k)),fov end end
        local e,_,t=R.near(home.X,home.Z) local road=e and V(e.a.x+e.dx*t,0,e.a.z+e.dz*t) or home+V(0,0,-20) local d=(road-home) d=d.Magnitude>1 and d.Unit or V(0,0,-1) local side=V(-d.Z,0,d.X)
        local v,h=home+d*3+side*2.6+V(0,.3,0),home+d*3-side*2.6+V(0,.3,0)
        return {
            {at=tower,len=6.4,who="ВИНС",cam=high(tower,V(-420,250,520),V(-330,215,380),V(0,120,0),V(0,150,0),56),say={{.6,"Знаешь, чей это город? Не мэра и не полиции."},{3.6,"Он принадлежит десяти людям."}}},
            {at=bank,len=5.6,who="ВИНС",cam=high(bank,V(60,34,-70),V(34,22,-66),V(0,14,10),V(0,10,8),54),say={{.4,"Кассы, гонки, порт. У каждого свой кусок."}}},
            {at=tower,len=6,who="ВИНС",cam=high(tower,V(30,5,-46),V(24,7,-40),V(0,40,0),V(0,130,0),64),say={{.4,"Наверху живёт Король."},{2.4,"Он забрал мой гараж. И твою долю тоже."}}},
            {at=home,len=7.6,who="ВИНС",pair={v,h},cam=high(home,d*13+side*4+V(0,4.6,0),d*11.5+side*1.5+V(0,4.5,0),d*3+V(0,4,0),d*3+V(0,4,0),46),say={{.3,"Мне уже поздно лезть наверх."},{2.5,"А ты здесь никто. Номер одиннадцать."},{5,"Начни с десятого. И не останавливайся."}}},
            {at=tower,len=3.6,title="ДЕСЯТКА",caption="СНИМИ ИХ ОДНОГО ЗА ДРУГИМ",cam=high(tower,V(-260,190,300),V(-240,200,280),V(0,150,0),V(0,150,0),50)},
        }
    end
    function K.wonShots(b)
        local cf=place(b) local function eye(a1,a2,l1,l2,fov) return function(k) return CFrame.lookAt((cf*C(lerp(a1,a2,k))).Position,(cf*C(lerp(l1,l2,k))).Position),fov end end
        return {{at=cf.Position,len=4.6,boss=true,who=b.name,cam=eye(V(-3.6,4.6,-9.6),V(-4.6,5,-12),V(.1,4.2,-2.6),V(0,4,-2.6),44),say={{.4,b.last}}},
            {at=cf.Position,len=4.4,boss=true,title="№"..b.no.." ВЫЧЕРКНУТ",caption=up(b.gain[3]),cam=eye(V(-16,8,-28),V(-32,22,-46),V(0,4,-2),V(0,5,0),52)}}
    end
    local function intro() if K.busy then return end K.busy=true film(K.introShots(),nil,function() K.busy=false if K.s then K.s.seen=true end K.fresh=os.clock()+25 if net then net:FireServer("seen") end local b=current() if b then c.say("№"..b.no.."  "..b.name,"ТРИ ДЕЛА, ПОТОМ ПОЕДИНОК  •  СПИСОК В ТЕЛЕФОНЕ",7,GOLD) end end) end
    K.intro=intro
    function K.meet()
        local b=current() if K.busy or not b or K.duelling() or not Ten.done(b,K.s.m) then return end K.busy=true
        local function go() K.busy=false K.wait=os.clock()+4 if net then net:FireServer("go") end end
        if K.met==b.no then go() return end K.met=b.no film(K.meetShots(b),b,go)
    end
    -- ---------- what the server says
    local on={} K.words=on
    function on.state(s) local d=s.duel K.s=s K.till=d and os.clock()+d.left or nil if c.draw then c.draw() end end
    function on.mark(i,n,of,all) local b=current() if not b then return end K.fresh=os.clock()+14 local q=b.jobs[i] c.chime()
        if all then c.say("№"..b.no.."  "..b.name.." ЖДЁТ ВАС","ВСЕ ТРИ ДЕЛА СДЕЛАНЫ  •  ТЕПЕРЬ ПОЕДИНОК",7,GOLD) local cf=place(b) if cf then c.go({kind="mark",icon="★",name=b.name,p=cf.Position}) end
        else c.say(n>=of and "ДЕЛО СДЕЛАНО" or up(q.word),(q.sum and cash(n).." ИЗ "..cash(of) or n.." ИЗ "..of).."  •  №"..b.no.." "..b.name,4.5,n>=of and GREEN or GOLD) end end
    function on.duel(no) local b=current() if not b then return end c.go(nil) c.say(b.duel.word,"ВРЕМЯ ПОШЛО",5,RED) if b.duel.kind=="race" and byId[b.duel.race] then c.go({kind="mark",icon="★",name="СТАРТ",p=byId[b.duel.race].p}) end end
    function on.again() c.say("НЕ ПЕРВЫЙ","ПОКА ИДЁТ ВРЕМЯ, МОЖНО ЕЩЁ РАЗ",4,RED) end
    function on.no() K.wait=os.clock()+3 end
    function on.lost(why,no) K.till=nil c.say("№"..no.." ОСТАЛСЯ НА МЕСТЕ",(why=="late" and "ВРЕМЯ ВЫШЛО" or why=="bust" and "ВАС ВЗЯЛИ" or why=="left" and "ВЫ БРОСИЛИ МАШИНУ" or "ВЫ ОТКАЗАЛИСЬ").."  •  МОЖНО ПОПРОБОВАТЬ СНОВА",6,RED) end
    function on.won(no,pay,new)
        local b for _,q in ipairs(Ten.list) do if q.no==no then b=q end end if not b then return end c.go(nil) K.fresh=os.clock()+30
        task.spawn(function()
            local t0=os.clock() repeat task.wait(.3) until street.on and not street.menu and not (G.estate and G.estate.veiled and G.estate.veiled()) and os.clock()-t0>1.6 or os.clock()-t0>14
            K.busy=true film(K.wonShots(b),b,function() K.busy=false c.chime() c.say("№"..no.." ВЫЧЕРКНУТ  •  +"..cash(pay),(new and "ЕГО МАШИНА ТЕПЕРЬ ВАША  •  " or "")..up(b.gain[3]),8,GOLD)
                if no==1 then task.delay(8,function() c.say("ГОРОД ВАШ","ДЕСЯТКИ БОЛЬШЕ НЕТ  •  ЕСТЬ ТОЛЬКО ВЫ",9,GOLD) end) else local n=current() if n then task.delay(8.5,function() c.say("СЛЕДУЮЩИЙ: №"..n.no.."  "..n.name,up(n.role),6,GOLD) end) end end end)
        end)
    end
    task.spawn(function() net=c.store:WaitForChild("TenNet",120) K.net=net if net then net.OnClientEvent:Connect(function(op,...) if on[op] then on[op](...) end end) net:FireServer("hello") end end)
    -- he waits there in person
    local folder
    local function guest()
        local b=current() local want=b and not K.duelling() and not (G.story and G.story.playing) and Ten.done(b,K.s.m) and b or nil local cf=want and place(want) local eye=c.where()
        if cf and flat(eye,cf.Position)>240 then want=nil end
        if K.guest and (not want or K.guest.b~=want) then K.guest.f.model:Destroy() K.guest=nil end
        if not want or not (G.driverPool and G.story and G.story.pose) then return end
        if not K.guest then local l=people() local m=l[(want.who-1)%max(1,#l)+1] local f=m and G.driverPool:figure(m) if not f then return end if not folder then folder=Instance.new("Folder") folder.Name="NYDTen" folder.Parent=workspace end K.guest={b=want,f=f,t=0} end
        local g=K.guest if g.drawn and flat(eye,cf.Position)>90 then return end g.drawn=true local t=os.clock() local near=flat(eye,cf.Position)<60
        G.story.pose(folder,g.f,CFrame.lookAt((cf*C(0,.3,-2.6)).Position,(cf*C(0,.3,-12)).Position),near and t%7<1.8 and "wave" or "stand",nil,t)
    end
    local stood=0
    function K.tick(dt)
        if not K.s or K.busy or K.off then return end
        guest()
        local quiet=street.on and not street.menu and player:GetAttribute("Start")==nil and player:GetAttribute("StartFilm")==nil and not player:GetAttribute("InStore") and (player:GetAttribute("Wanted") or 0)==0 and not G.opening and not (G.life and (G.life.race or G.life.job))
        if not K.s.seen then if quiet and G.story and G.story.film and not G.story.playing and not player:GetAttribute("InApartment") and not (G.career and G.career.state and G.career.state.arrival and not G.story.shown) then stood+=dt if stood>6 then stood=0 intro() end else stood=0 end return end
        if quiet and not K.duelling() and os.clock()>(K.wait or 0) then local b=current() if b and Ten.done(b,K.s.m) then
            local ch=player.Character local r=ch and ch:FindFirstChild("HumanoidRootPart") local cf=place(b) if r and cf and flat(r.Position,cf.Position)<Ten.REACH and math.abs(r.Position.Y-cf.Position.Y)<14 then K.meet() end end end
    end
    -- ---------- the page of the phone
    function K.page(p,w,h,u)
        local s=K.s if not s then u.para(p,4,10,300,40,"Список загружается…",14,0x8FA0B0) return end
        local b=current() local dim,paper,panel=0x8FA0B0,0xF1F5FB,0x18202B
        u.text(p,0,0,w,24,b and "ДЕСЯТКА: ВЫ №"..(11-s.n) or "ДЕСЯТКА: ГОРОД ВАШ",17,paper,Enum.TextXAlignment.Left,Enum.Font.GothamBlack)
        local y=32
        if b then
            local hot=u.box(p,0,y,w,150,panel,0,16) u.box(hot,0,14,5,122,b.color,0,3)
            u.text(hot,18,8,w-36,22,"№"..b.no.."  "..b.name,18,b.color,Enum.TextXAlignment.Left,Enum.Font.GothamBlack) u.text(hot,18,30,w-36,16,b.role,12,dim)
            for i,q in ipairs(b.jobs) do local m=s.m[i] or 0 local ok=m>=q.n
                u.text(hot,18,48+(i-1)*21,w-170,20,(ok and "✓  " or "•  ")..q.word,13,ok and 0x9BE36C or paper) u.text(hot,w-150,48+(i-1)*21,134,20,q.sum and cash(m).." / "..cash(q.n) or m.." / "..q.n,13,ok and 0x9BE36C or dim,Enum.TextXAlignment.Right) end
            local all=Ten.done(b,s.m)
            u.text(hot,18,118,w-190,22,"Награда "..cash(b.pay)..(b.keep and " + машина" or ""),13,0xF2C14E)
            if s.duel then u.button(hot,w-160,112,146,32,"СДАТЬСЯ",12,0x5A2A2A,paper,function() if net then net:FireServer("quit") end u.close() end)
            else u.button(hot,w-160,112,146,32,all and "К ПОЕДИНКУ" or "ПОКАЗАТЬ, ГДЕ",12,0xF2C14E,0x12161C,function()
                local at=c.where() local to if all then local cf=place(b) to=cf and cf.Position else for i,q in ipairs(b.jobs) do if not to and (s.m[i] or 0)<q.n then to=K.near(q.k,at) end end end
                u.close() if to then c.go({kind="mark",icon="★",name=all and b.name or "ДЕЛО",p=to}) else c.say("ПОЛУЧИТЕ ЗВЁЗДЫ И УЙДИТЕ","ЛЮБОЕ ОГРАБЛЕНИЕ ПРИВЕДЁТ ПОЛИЦИЮ",5,GOLD) end end) end
            y+=160
        end
        local list=u.scroll(p,0,y,w,h-y) local k=0
        for i=10,1,-1 do local q=Ten.list[i] local out=i<=s.n local now_=i==s.n+1 local far=i>s.n+3
            local r=u.box(list,0,k*38,w-12,34,now_ and 0x3A2C18 or panel,out and .5 or 0,10) k+=1
            u.text(r,12,0,44,34,"№"..q.no,14,out and dim or q.color,Enum.TextXAlignment.Left,Enum.Font.GothamBlack)
            u.text(r,60,0,w*.46,34,far and not out and "НЕИЗВЕСТНО" or q.name,13,out and dim or paper,Enum.TextXAlignment.Left,Enum.Font.GothamBold)
            u.text(r,w*.5,0,w*.5-26,34,out and "ВЫЧЕРКНУТ  •  "..q.gain[3] or far and "" or q.role,11,dim,Enum.TextXAlignment.Right)
            if out then u.box(r,56,17,(utf8.len(q.name) or 8)*9,2,0xFF6A5C,.1) end
        end
        list.CanvasSize=UDim2.fromOffset(0,k*38) list.CanvasPosition=Vector2.new(0,b and max(0,(b.no-3)*38) or 0)
    end
    return K
end
return Ten
