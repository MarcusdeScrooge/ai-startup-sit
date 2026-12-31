-- R138/R139. THE TEN: ten people own the city, the player is number eleven and takes them down one by one. R139, the owner: lists of jobs are
-- no game. So there are no lists: Vince calls, there is one job, it is done with the hands (a fight, a stolen car, a race), then away from the
-- police and paid. A beaten one leaves money, a favour for ever and his place. Kept in pr.life.ten = {n = beaten, m (old), seen, king}.
local Ten={}
local Cast=require(script.Parent:WaitForChild("Cast")) -- R144: how they look
local V,C,A=Vector3.new,CFrame.new,CFrame.Angles
local floor,min,max,pi=math.floor,math.min,math.max,math.pi
-- kinds of a job: hit (him and his guards, then away from the police), car (bring his car home with the police behind you), hunt (R145: he runs in
-- his car through the city, stop him; it took the place of the two races one had to win: they held people up)
Ten.list={ -- from the last to the first
    {no=10,name="ТОММИ ШНУРОК",role="перекупает краденое",at="dealer_yard",who=3,cast="Tommy",color=0xE3A81C,car="treff",keep=true,pay=3000,
        duel={kind="hit",men=2,look="thug",guns={"pistol"},stars=2,time=720,word="РАЗБЕРИТЕСЬ С ТОММИ"},
        say={"Это ты вычистил кассу на моей улице? Милый почерк.","Ребята, покажите ему выход."},call="Томми продаёт наши тачки и не делится. Съезди, объясни.",
        gain={"fence",1.10,"Скупщик платит на 10 % больше"},last="Машину я и так хотел менять."},
    {no=9,name="МАДАМ ЛУ",role="держит все кассы Шестой авеню",at="store6",who=8,cast="Lou",color=0xC2436B,car="miravo",pay=5000,
        duel={kind="car",stars=2,time=240,word="УГОНИТЕ МАШИНУ МАДАМ ЛУ НА БАЗУ"},
        say={"Двенадцать магазинов платят мне за тишину. А ты шумишь.","Мою машину? С места не тронешься."},call="Лу любит свою машину больше людей. Пригони её к нам.",
        gain={"robbery",1.15,"Кассы дают на 15 % больше"},last="Ладно. Хоть кто-то работает руками."},
    {no=8,name="БРАТ КЛАКСОН",role="король ночных гонок",at="race1",who=5,cast="Klaxon",color=0xE0622E,car="skyr",pay=7000,
        duel={kind="hunt",track=1,speed=92,stars=2,time=480,word="ДОГОНИТЕ КЛАКСОНА"},
        say={"На Таймс-сквер есть одно правило: первым приезжаю я.","Догони, если сможешь."},call="Клаксон при всех сказал, что он быстрее тебя.",
        gain={"race",1.15,"Призы гонок на 15 % больше"},last="Мне просто светофор не понравился."},
    {no=7,name="САПЁР ГАС",role="у него своя полиция",at="shop1",who=2,cast="Gus",color=0x6B705C,car="rampart",pay=10000,
        duel={kind="hit",men=3,look="guard",guns={"pistol","shotgun"},stars=3,time=720,word="РАЗБЕРИТЕСЬ С САПЁРОМ"},
        say={"Один мой звонок, и за тобой едет полгорода.","Я уже позвонил."},call="Гас сдаёт наших полиции. Пора ему замолчать.",
        gain={"search",.85,"Полиция теряет вас быстрее на 15 %"},last="Перезвоню им, скажу, что ошибся номером."},
    {no=6,name="ГОСПОЖА БЛИК",role="у неё всё, что пропало из домов",at="store3",who=10,cast="Blik",color=0x9A62D6,car="suprema",pay=14000,
        duel={kind="car",stars=3,time=240,word="УГОНИТЕ ЕЁ МАШИНУ НА БАЗУ"},
        say={"Серьги твоей соседки давно лежат у меня.","Камни в багажнике. Провезёшь мимо постов, и я ухожу."},call="У Блик полный багажник чужих камней. Пригони его.",
        gain={"burglary",1.15,"Добыча из домов дороже на 15 %"},last="Оставлю себе только те, что поменьше."},
    {no=5,name="КАПИТАН РИФ",role="порт и всё, что плывёт ночью",at="fence1",who=6,cast="Rif",color=0x3E7FB8,car="gelande",pay=20000,
        duel={kind="hit",men=4,look="thug",guns={"rifle","shotgun","pistol"},stars=3,time=720,word="РАЗБЕРИТЕСЬ С КАПИТАНОМ"},
        say={"Через мой пирс идёт всё, у чего нет документов.","Кроме тебя. Ты дальше пирса не пройдёшь."},call="Риф закрыл нам порт. У охраны автоматы, готовься.",
        gain={"fine",.5,"Штраф при аресте вдвое меньше"},last="Море большое. Найду другой пирс."},
    {no=4,name="НЕОН",role="ей платят все клубы",at="aurora",who=12,cast="Neon",color=0x2FD0C8,car="aervelto",pay=28000,
        duel={kind="hunt",track=3,speed=112,stars=3,time=600,word="ДОГОНИТЕ НЕОН"},
        say={"Этот город красив только на скорости. Остальное реклама.","Не отставай."},call="Неон ставит город на «Большой круг». Забери у неё город.",
        gain={"paycheck",2,"Зарплата города вдвое больше"},last="Красиво едешь. Почти как я."},
    {no=3,name="ГЕНЕРАЛ ХОЛТ",role="его броневики возят чужие деньги",at="arms",who=4,cast="Holt",color=0x7B8794,car="kaban",pay=40000,
        duel={kind="hit",men=5,look="armor",guns={"rifle","rifle","shotgun"},stars=4,time=780,word="РАЗБЕРИТЕСЬ С ГЕНЕРАЛОМ"},
        say={"Тридцать лет службы. Таких, как ты, я видел сотни.","Огонь!"},call="Холт это уже армия. Возьми броню и друзей.",
        gain={"atm",1.25,"Банкоматы дают на 25 % больше"},last="Отставить. Пусть идёт."},
    {no=2,name="МИСТЕР КРОСС",role="считает деньги Короля",at="bank",who=7,cast="Cross",color=0xC39A45,car="regent",pay=60000,
        duel={kind="car",stars=4,time=270,word="УГОНИТЕ ЕГО МАШИНУ С КНИГАМИ"},
        say={"Ты стоишь ровно столько, сколько о тебе знают. Я знаю всё.","Книги Короля в моей машине. Возьмёшь, и он тебя заметит."},call="У Кросса в машине вся бухгалтерия Короля. Укради её.",
        gain={"crime",1.10,"Все дела приносят на 10 % больше"},last="Дебет с кредитом сошлись. Не в мою пользу."},
    {no=1,name="КОРОЛЬ",role="город принадлежит ему",at="home_parktower",who=1,cast="King",color=0xF2C14E,car="sovereign",keep=true,pay=150000,
        duel={kind="hit",men=6,look="body",guns={"rifle","rifle","shotgun","pistol"},stars=5,time=900,word="КОРОЛЬ. ПОСЛЕДНИЙ"},
        say={"Одиннадцатый. В гараже твоего друга теперь прачечная.","Дальше этой двери ещё никто не прошёл."},call="Это он. Король. Другого звонка не будет.",
        gain={"crime",1.15,"Корона: все дела приносят ещё на 15 % больше"},last="Окна выходят на парк. Поливай цветы."},
}
Ten.CRIME={robbery=true,tide_vault=true,fence=true,gold=true,burglary=true,atm=true,turf=true,list=true,scrap=true,spray=true,museum=true}
Ten.REACH=24
Ten.CALL={35,95,240} -- seconds to the call of Vince: after somebody has come in, after a job, after "later"
function Ten.reach(b) return b.duel.kind=="hit" and 58 or Ten.REACH end
function Ten.of(n) return Ten.list[(n or 0)+1] end -- n beaten: who is next
function Ten.clean(t)
    t=type(t)=="table" and t or {} local n=type(t.n)=="number" and t.n==t.n and math.clamp(floor(t.n),0,10) or 0 local m={}
    for i=1,3 do local x=type(t.m)=="table" and t.m[i] m[i]=type(x)=="number" and x==x and math.clamp(floor(x),0,1e7) or 0 end
    return {n=n,m=m,seen=t.seen==true,king=t.king==true}
end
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
    local R=c.R local now=c.now or os.clock local S={duel=setmetatable({},{__mode="k"}),job=setmetatable({},{__mode="k"}),call=setmetatable({},{__mode="k"}),hits={}} local net
    local clean=setmetatable({},{__mode="k"}) -- what has been looked over since it was loaded
    local function tell(p,...) if net then net:FireClient(p,...) end end
    local function state(p) local l=c.life(p) if not l then return end if l.ten==nil or clean[l]~=l.ten then l.ten=Ten.clean(l.ten) clean[l]=l.ten end return l.ten end
    S.state=state
    function S.push(p)
        local t=state(p) if not t then return end local d=S.duel[p]
        p:SetAttribute("TenNo",11-t.n)
        if not S.call[p] then S.call[p]=now()+Ten.CALL[1] end
        tell(p,"state",{n=t.n,job=S.job[p]==true,call=S.call[p]-now(),night=c.night==nil or c.night(p)==true,duel=d and {left=d.till-now(),goal=d.goal,kind=d.b.duel.kind,down=d.down} or nil})
    end
    function S.boost(p,why) -- what the beaten ones left behind
        local l=c.life(p) local t=l and l.ten local n=type(t)=="table" and t.n or 0 if type(n)~="number" or n<=0 then return 1 end
        local k=1 for i=1,min(n,10) do local g=Ten.list[i].gain if g[1]==why or g[1]=="crime" and Ten.CRIME[why] then k*=g[2] end end return k
    end
    local function leave(d) -- his people go when nobody fights them any more
        local g=d.g if not g then return end for _,q in pairs(S.duel) do if q.g==g then return end end S.hits[d.b.no]=nil if c.unguard then c.unguard(g) end
    end
    local function finish(p,ok,why)
        local d=S.duel[p] if not d then return end S.duel[p]=nil leave(d) local t=state(p) if not t then return end
        if not ok then S.call[p]=now()+Ten.CALL[2] tell(p,"lost",why,d.b.no) S.push(p) return end
        S.job[p]=nil S.call[p]=now()+Ten.CALL[2] c.setStars(p,0) t.n+=1 t.m={0,0,0} if t.n>=10 then t.king=true if c.crown then c.crown(p) end end c.touch(p)
        local new=d.b.keep and c.own(p,d.b.car) or false
        c.pay(p,d.b.pay,"ten") if d.b.duel.kind=="car" then c.park(p) end if c.count then c.count(p,"ten_"..d.b.no) end
        tell(p,"won",d.b.no,d.b.pay,new) S.push(p)
    end
    S.finish=finish
    function S.event(p,kind,amount,x) -- of all that happens in the city only a race is of interest here, and only to whoever has it as his job
        local d=S.duel[p] if d and d.b.duel.kind=="race" and kind=="race" and x and x.id==d.b.duel.race then if x.place==1 then finish(p,true) else tell(p,"again") end end
    end
    function S.take(p) local t=state(p) if not t or not Ten.of(t.n) or S.duel[p] or c.starting and c.starting(p) then return false end S.job[p]=true S.push(p) return true end
    function S.later(p,sec) S.call[p]=now()+(sec or Ten.CALL[3]) S.push(p) end
    function S.bust(p) if S.duel[p] then finish(p,false,"bust") end end
    function S.where(p) local t=state(p) local b=t and Ten.of(t.n) return b and Ten.place(R,c.spots,b),b end
    -- the duel begins after the scene
    function S.begin(p)
        local cf,b=S.where(p) if not b or S.duel[p] or not S.job[p] then return false end
        local r=c.rootOf(p) if not r or not p:GetAttribute("OnFoot") or c.stars(p)>0 then return false end
        if ((r.Position-cf.Position)*V(1,0,1)).Magnitude>Ten.reach(b)+16 then return false end
        local q=b.duel local d={b=b,t=now(),till=now()+q.time}
        if q.kind=="car" then local pos,yaw=c.curb(cf) if not c.give(p,b.car,pos,yaw) then return false end d.goal=c.gate(p) end
        if q.kind=="hit" then
            local g=S.hits[b.no] if g and (g.gone or g.over) then g=nil end
            if not g then
                local posts={{cf=cf*C(0,3.4,-2.6),gun=q.guns[1],look="body",who=b.cast}} for i=1,q.men do local side=i%2==0 and 1 or -1 posts[i+1]={cf=cf*C(side*(3.4+2.6*floor((i+1)/2)),3.4,-3.4-(i%3)*1.6),gun=q.guns[(i-1)%#q.guns+1],look=q.look} end
                g=c.guard({at=cf.Position+V(0,3,0),posts=posts,reach=13,hear=90,cap=max(1,q.stars-1),stars=0,near=420,once=true,tag="",look=q.look,onDown=function(g_,a)
                    if a.i~=1 then return end g_.over=true for p_,e in pairs(S.duel) do if e.g==g_ and not e.down then e.down=now() c.setStars(p_,max(c.stars(p_),q.stars)) tell(p_,"down",b.no) S.push(p_) end end end})
                g.boss=b S.hits[b.no]=g
            end
            d.g=g d.goal=cf.Position
        elseif q.stars then c.setStars(p,q.stars) end
        S.duel[p]=d tell(p,"duel",b.no) S.push(p) return true
    end
    local function flat(a) return a*V(1,0,1) end
    function S.tick()
        local t=now()
        for _,p in ipairs(c.players()) do
            local w=c.stars(p) local d=S.duel[p]
            if d then
                local q=d.b.duel
                if d.g then
                    local a=d.g.men and d.g.men[1] if a and a.h.Health>0 and not d.g.named then d.g.named=true a.h.MaxHealth=170+q.men*35 a.h.Health=a.h.MaxHealth local n=a.m:FindFirstChild("Tag") n=n and n:FindFirstChildWhichIsA("TextLabel",true) if n then n.Text=d.b.name end end
                    if not d.down and a and not d.g.over and c.alarm then c.alarm(d.g,p) end
                    if d.down and w==0 and t-d.down>5 then finish(p,true) end
                elseif q.kind=="car" then local at=c.carAt[p] if p:GetAttribute("OnFoot") then d.foot=(d.foot or 0)+.5 if d.foot>25 then finish(p,false,"left") end else d.foot=0 if at and d.goal and flat(at-d.goal).Magnitude<46 and t-d.t>8 then finish(p,true) end end end
                if S.duel[p] and t>d.till then finish(p,false,"late") end
            end
        end
    end
    net=Instance.new("RemoteEvent") net.Name="TenNet" net.Parent=c.store S.net=net
    local asked=setmetatable({},{__mode="k"})
    net.OnServerEvent:Connect(function(p,op)
        if asked[p] and now()-asked[p]<.25 and op~="go" then return end asked[p]=now()
        if op=="hello" then S.push(p) elseif op=="take" then S.take(p) elseif op=="later" then S.later(p)
        elseif op=="go" then if not S.begin(p) then tell(p,"no") end
        elseif op=="quit" and S.duel[p] then finish(p,false,"quit")
        elseif (op=="caught" or op=="fled") and S.duel[p] and S.duel[p].b.duel.kind=="hunt" then local d=S.duel[p] if op=="fled" then finish(p,false,"fled") elseif now()-d.t>9 then finish(p,true) end end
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
    local function metres(d) return floor(d*.28+.5).." м" end
    local function flat(a,b) return ((a-b)*V(1,0,1)).Magnitude end
    function K.left() return K.till and max(0,K.till-os.clock()) or 0 end
    function K.duelling() return K.s~=nil and K.s.duel~=nil end
    function K.goal(at) -- title, line, how far, where, part, colour
        local b=current() if not b then return end local d=K.s.duel
        if d then
            local left=K.left() local clock=string.format("%d:%02d",floor(left/60),floor(left%60)) local q=b.duel
            if q.kind=="car" then return q.word,"ОСТАЛОСЬ "..clock,d.goal and metres(flat(d.goal,at)) or "",d.goal,nil,RED end
            if q.kind=="hunt" then local h=G.life and G.life.hunt local a=h and h.a local p=a and V(a.x,3,a.z) if not h then return q.word,"ОСТАЛОСЬ "..clock,"",nil,nil,RED end return h.down and "МАШИНА РАЗБИТА" or not h.go and "САДИТЕСЬ В МАШИНУ" or q.word,h.down and "ОН ВЫХОДИТ" or not h.go and "ОН СЕЙЧАС УЕДЕТ" or (h.far or 0)>4 and "УХОДИТ! ДОГОНЯЙТЕ" or "ТАРАНЬТЕ И СТРЕЛЯЙТЕ  •  "..clock,p and metres(flat(p,at)) or "",p,1-(h.hp or 100)/100,RED end
            if q.kind=="race" then local s=byId[q.race] return q.word,"ОСТАЛОСЬ "..clock,s and metres(flat(s.p,at)) or "",s and s.p,nil,GOLD end
            if d.down then return "ОТОРВИТЕСЬ ОТ ПОЛИЦИИ","ПОКА НЕ ПОГАСНУТ ЗВЁЗДЫ",clock,nil,nil,RED end
            return q.word,"ОН И ЕГО ОХРАНА",d.goal and metres(flat(d.goal,at)) or "",d.goal,nil,RED
        end
        if K.s.job then
            local cf=place(b) if not cf then return end local far=flat(cf.Position,at) local near=far<Ten.reach(b)+50
            return b.name.." • "..cash(b.pay),near and (street.on and ((player:GetAttribute("Wanted") or 0)>0 and "СНАЧАЛА УЙДИТЕ ОТ ПОЛИЦИИ" or "ОН ЗДЕСЬ") or "ВЫЙДИТЕ ИЗ МАШИНЫ") or up(b.role),metres(far),cf.Position,nil,GOLD
        end
        if not street.on or player:GetAttribute("InApartment") or (player:GetAttribute("Wanted") or 0)>0 or G.swat and G.swat.on and G.swat.on() then return end
        local cash_=G.atm and G.atm.near(at) if cash_ then return "ПОКА ВИНС НЕ ПОЗВОНИЛ","ВСКРОЙТЕ БАНКОМАТ: ДО $880",metres(flat(cash_,at)),cash_,nil,nil end
    end
    -- in the car the line comes with a job only
    function K.on() if K.off or K.ringing and os.clock()-K.ringing<26 or not current() or player:GetAttribute("Start")~=nil or player:GetAttribute("StartFilm")~=nil then return false end return K.duelling() or K.s.job==true or street.on end
    -- ---------- the scenes
    local function people() local f=game:GetService("ReplicatedStorage"):FindFirstChild("MidtownPeople") return f and f:GetChildren() or {} end
    local function copy(ch)
        if not ch or not G.driverPool then return end local was=ch.Archivable ch.Archivable=true local ok,q=pcall(function() return ch:Clone() end) ch.Archivable=was if not ok or not q then return end
        for _,d in ipairs(q:GetDescendants()) do if d:IsA("Tool") or d:IsA("LuaSourceContainer") or d:IsA("BillboardGui") or d:IsA("Sound") or d:IsA("ForceField") then d:Destroy() elseif d:IsA("BasePart") then d.LocalTransparencyModifier=0 end end
        local rec=G.driverPool:figure(q) q:Destroy() return rec
    end
    local function film(list,b,after)
        if not (G.story and G.story.film) then after() return end
        local boss,hero,vince,car,cf local over=false local o={amb=b and ({fence1="sea",arms="block",dealer_yard="block"})[b.at] or "street",score="dread"}
        o.start=function(set) o.set=set
            hero=copy(player.Character) or people()[2] and G.driverPool:figure(people()[2]) local cast=game:GetService("ReplicatedStorage"):FindFirstChild("NYDCast") local v=cast and cast:FindFirstChild("Vince") vince=v and G.driverPool:figure(v)
            if b then local l=people() local m=Cast.find(b.cast) or l[(b.who-1)%max(1,#l)+1] boss=m and G.driverPool:figure(m) cf=place(b)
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
        local list={{at=cf.Position,len=b.duel.kind=="hit" and 3.6 or 3.9,car=true,boss=true,title=b.name,caption=up(b.role),cam=eye(V(-26,15,-40),V(-11,6,-22),V(2,4.6,0),V(.6,3.6,-3),50)}}
        list[2]={at=cf.Position,len=b.duel.kind=="hit" and 3.4 or 4.6,car=true,boss=true,hero=b.duel.kind~="hit",who=b.name,cam=eye(V(-4.4,4.7,-10.5),V(-3.4,4.5,-9.4),V(.2,4.1,-2.6),V(.1,4.2,-2.6),44),say={{.3,b.say[b.duel.kind=="hit" and 2 or 1]}}}
        return list
    end
    function K.wonShots(b)
        local cf=place(b) local function eye(a1,a2,l1,l2,fov) return function(k) return CFrame.lookAt((cf*C(lerp(a1,a2,k))).Position,(cf*C(lerp(l1,l2,k))).Position),fov end end
        return {{at=cf.Position,len=4.6,boss=true,who=b.name,cam=eye(V(-3.6,4.6,-9.6),V(-4.6,5,-12),V(.1,4.2,-2.6),V(0,4,-2.6),44),say={{.4,b.last}}},
            {at=cf.Position,len=4.4,boss=true,title="№"..b.no.." ВЫЧЕРКНУТ",caption=up(b.gain[3]),cam=eye(V(-16,8,-28),V(-32,22,-46),V(0,4,-2),V(0,5,0),52)}}
    end
    function K.meet()
        local b=current() if K.busy or not b or K.duelling() or not K.s.job then return end K.busy=true
        local function go() K.busy=false K.wait=os.clock()+4 if net then net:FireServer("go") end end
        if K.met==b.no then go() return end K.met=b.no film(K.meetShots(b),b,go)
    end
    function K.lead() local b=current() local cf=b and place(b) if cf then c.go({kind="mark",icon="★",name=b.name,p=cf.Position}) end end
    -- Vince is on the line: one job, yes or later
    function K.ring()
        local b=current() if not b or K.ringing and os.clock()-K.ringing<27 then return end K.ringing=os.clock() c.chime() local night=not K.s.night local words=night and "Ночью идём к Воссу, через крышу. Без тебя не начнём." or b.call
        task.delay(.7,function() if K.ringing and G.voice then G.voice.say(words) end end)
        c.ask({name="VinceCalls",title="ВИНС ЗВОНИТ",sub=words,yes="ЕДУ",no="ПОЗЖЕ",sec=25},function(yes)
            K.ringing=nil if G.voice then G.voice.hush() end K.callAt=os.clock()+Ten.CALL[3] if not net then return end
            if not yes then net:FireServer("later") elseif night then if G.firstNight and G.firstNight.net then G.firstNight.net:FireServer("again") end
            else net:FireServer("take") K.lead() c.say(b.name,"НАГРАДА "..cash(b.pay)..(b.keep and " И ЕГО МАШИНА" or "").."  •  МЕСТО НА КАРТЕ",6,GOLD) end
        end)
    end
    -- ---------- what the server says
    function K.chase(b) -- R145: his car starts from where he stood
        local cf=place(b) local spec for _,m in ipairs(c.Motors) do if m.id==b.car then spec=m end end if not cf or not spec or not (G.life and G.life.huntBegin) then return false end
        return G.life.huntBegin({track=b.duel.track,kit=spec.asset.."_v3",color=c.palette[spec.color] or b.color,speed=b.duel.speed,at=cf.Position,ended=function(ok,why) if net then net:FireServer(ok and "caught" or "fled") end if ok then c.say("ОСТАНОВЛЕН",b.name,3,GREEN) end end})
    end
    local on={} K.words=on
    function on.state(s) local d=s.duel K.s=s K.till=d and os.clock()+d.left or nil if not K.ringing then K.callAt=os.clock()+max(0,s.call or 0) end if c.draw then c.draw() end end
    function on.down(no) c.chime() c.say("ГОТОВО","ТЕПЕРЬ УХОДИТЕ ОТ ПОЛИЦИИ",5,GREEN) end
    function on.duel(no) local b=current() if not b then return end c.go(nil) c.say(b.duel.word,b.duel.kind=="hit" and "ПОТОМ УХОДИТЕ ОТ ПОЛИЦИИ" or b.duel.kind=="hunt" and "САДИТЕСЬ В МАШИНУ  •  ТАРАНЬТЕ ЕГО" or "ВРЕМЯ ПОШЛО",5,RED) if b.duel.kind=="hunt" then K.chase(b) end if b.duel.kind=="race" and byId[b.duel.race] then c.go({kind="mark",icon="★",name="СТАРТ",p=byId[b.duel.race].p}) end end
    function on.again() c.say("НЕ ПЕРВЫЙ","ПОКА ИДЁТ ВРЕМЯ, МОЖНО ЕЩЁ РАЗ",4,RED) end
    function on.no() K.wait=os.clock()+3 end
    function on.lost(why,no) K.till=nil if G.life and G.life.hunt then G.life.huntEnd() end c.say("НЕ ВЫШЛО",(why=="late" and "ВРЕМЯ ВЫШЛО" or why=="bust" and "ВАС ВЗЯЛИ" or why=="fled" and "ОН УШЁЛ" or why=="left" and "ВЫ БРОСИЛИ МАШИНУ" or "ВЫ ОТКАЗАЛИСЬ").."  •  МОЖНО ПОПРОБОВАТЬ СНОВА",6,RED) end
    function on.won(no,pay,new)
        local b for _,q in ipairs(Ten.list) do if q.no==no then b=q end end if not b then return end c.go(nil) K.fresh=os.clock()+30
        task.spawn(function()
            local t0=os.clock() repeat task.wait(.3) until street.on and not street.menu and not (G.estate and G.estate.veiled and G.estate.veiled()) and os.clock()-t0>1.6 or os.clock()-t0>14
            K.busy=true film(K.wonShots(b),b,function() K.busy=false c.chime() c.say("№"..no.." ВЫЧЕРКНУТ  •  +"..cash(pay),(new and "ЕГО МАШИНА ТЕПЕРЬ ВАША  •  " or "")..up(b.gain[3]),8,GOLD)
                if no==1 then task.delay(8,function() c.say("ГОРОД ВАШ","ДЕСЯТКИ БОЛЬШЕ НЕТ  •  ЕСТЬ ТОЛЬКО ВЫ",9,GOLD) end) end end)
        end)
    end
    task.spawn(function() net=c.store:WaitForChild("TenNet",120) K.net=net if net then net.OnClientEvent:Connect(function(op,...) if on[op] then on[op](...) end end) net:FireServer("hello") end end)
    -- he waits there in person
    local folder
    local function guest()
        local b=current() local want=b and not K.duelling() and not (G.story and G.story.playing) and K.s.job and b or nil local cf=want and place(want) local eye=c.where()
        if cf and flat(eye,cf.Position)>240 then want=nil end
        if K.guest and (not want or K.guest.b~=want) then K.guest.f.model:Destroy() K.guest=nil end
        if not want or not (G.driverPool and G.story and G.story.pose) then return end
        if not K.guest then local l=people() local m=Cast.find(want.cast) if not m then return end local f=m and G.driverPool:figure(m) if not f then return end if not folder then folder=Instance.new("Folder") folder.Name="NYDTen" folder.Parent=workspace end K.guest={b=want,f=f,t=0} end
        local g=K.guest if g.drawn and flat(eye,cf.Position)>90 then return end g.drawn=true local t=os.clock() local near=flat(eye,cf.Position)<60
        G.story.pose(folder,g.f,CFrame.lookAt((cf*C(0,.3,-2.6)).Position,(cf*C(0,.3,-12)).Position),near and t%7<1.8 and "wave" or "stand",nil,t)
    end
    local stood=0
    function K.tick(dt)
        if not K.s or K.busy or K.off then return end
        guest()
        local quiet=street.on and not street.menu and player:GetAttribute("Caper")==nil and player:GetAttribute("Start")==nil and player:GetAttribute("StartFilm")==nil and not player:GetAttribute("InStore") and (player:GetAttribute("Wanted") or 0)==0 and not G.opening and not (G.life and (G.life.race or G.life.job))
        if quiet and not K.duelling() and not K.s.job and current() and not (K.ringing and os.clock()-K.ringing<27) and K.callAt and os.clock()>K.callAt and not (G.firstNight and (G.firstNight.stage or G.firstNight.scene)) and not (G.story and G.story.playing) and not (G.swat and G.swat.on and G.swat.on()) and not player:GetAttribute("Jail") then stood+=dt if stood>3 then stood=0 K.ring() end else stood=0 end
        if quiet and not K.duelling() and K.s.job and os.clock()>(K.wait or 0) then local b=current() if b then
            local ch=player.Character local r=ch and ch:FindFirstChild("HumanoidRootPart") local cf=place(b) if r and cf and not player:GetAttribute("InApartment") and flat(r.Position,cf.Position)<Ten.reach(b) and math.abs(r.Position.Y-cf.Position.Y)<14 then K.meet() end end end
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
            local what=b.duel.kind=="hit" and "Он сам и охрана: "..b.duel.men.." чел. Потом уйти от полиции" or b.duel.kind=="hunt" and "Он уезжает. Догнать и разбить его машину" or "Угнать машину и довезти до базы"
            u.text(hot,18,52,w-36,20,what,14,paper) u.text(hot,18,74,w-36,20,b.duel.stars and "Полиция: "..string.rep("★",b.duel.stars) or "Без полиции",13,dim)
            u.text(hot,18,118,w-190,22,"Награда "..cash(b.pay)..(b.keep and " + машина" or ""),13,0xF2C14E)
            if s.duel then u.button(hot,w-160,112,146,32,"СДАТЬСЯ",12,0x5A2A2A,paper,function() if net then net:FireServer("quit") end u.close() end)
            else u.button(hot,w-160,112,146,32,s.job and "ПОКАЗАТЬ, ГДЕ" or "ВЗЯТЬ ЗАКАЗ",12,0xF2C14E,0x12161C,function() u.close() if not s.job and net then net:FireServer("take") end K.lead() end) end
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
