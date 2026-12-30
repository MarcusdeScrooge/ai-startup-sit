-- R77. The job at TIDE BANK. Two people, no fewer: gear from the black market, a briefing, masks at the door, two devices at
-- the vault that wait for one another, six bags of which one man carries three, a place to lose the police, halves.
-- The server owns every step, the money and the time; the devices show scenes, the two games of skill and the way.
local Heist={}
local V,C,A=Vector3.new,CFrame.new,CFrame.Angles
local clamp,floor,min,max=math.clamp,math.floor,math.min,math.max
Heist.POT={130000,185000} -- R143: a little more
Heist.STORM={70000,100000} -- R143: without the seller and his gear: the guards are down, the door is melted with what lies in the guard room -- both halves together, in six bags
Heist.BAGS,Heist.CARRY=6,3
Heist.REST=900 -- seconds until the vault is full again
Heist.ITEMS={
    {id="hack",title="Взломщик",icon="laptop",price=9000,need=true,text="Снимает замки с решётки хранилища"},
    {id="drill",title="Термобур",icon="drill",price=12000,need=true,text="Плавит засовы двери. Хватает на одно дело"},
    {id="mask",title="Две маски",icon="mask",price=2500,text="Полиция ищет вас на треть меньше"},
    {id="jam",title="Глушилка",icon="bolt",price=7000,text="Полиция узнаёт о деле на 25 секунд позже"},
    {id="bag",title="Большие сумки",icon="bag",price=6000,text="Уносите на пятую часть больше"},
}
local ITEM={} for _,i in ipairs(Heist.ITEMS) do ITEM[i.id]=i end
Heist.ITEM=ITEM
-- where things are (from the zero point of the city)
Heist.MARKET=V(-1974,0,3890)
Heist.HIDE={{V(-2165,0,2939),"СТОЯНКА НА ВЕСТ-САЙДЕ"},{V(2366,0,968),"СТОЯНКА У ИСТ-РИВЕР"},{V(-397,0,4380),"СТОЯНКА ЗА 34-Й УЛИЦЕЙ"}}
Heist.ROUNDS=3
Heist.DRILL,Heist.HOT,Heist.COLD,Heist.JAM=26,5.2,3.4,4.5 -- seconds: to melt the lock, until it is too hot, to cool down, a jam
-- How far the drill may go: one lock of the grid opens one third of the way. And the grid opens the next lock only when the drill is there.
function Heist.limit(hack) return hack>=3 and 1 or hack/3 end
function Heist.next(hack,drill) return hack<3 and drill>=hack/3-.001 end
-- One step of the drill. on: somebody holds it. Returns "jam" or "done" when it happens.
function Heist.step(s,dt,on)
    if s.jam and s.jam>0 then s.jam-=dt s.heat=max(0,s.heat-dt/Heist.COLD) if s.jam<=0 then s.jam=nil end return end
    local top=Heist.limit(s.hack)
    if on and s.drill<top then
        s.heat+=dt/Heist.HOT s.drill=min(top,s.drill+dt/Heist.DRILL)
        if s.heat>=1 then s.heat=1 s.jam=Heist.JAM return "jam" end
        if s.drill>=1 then return "done" end
    else s.heat=max(0,s.heat-dt/Heist.COLD) end
end
function Heist.split(total)
    local t,all={},0 for i=1,Heist.BAGS do t[i]=.86+math.random()*.28 all+=t[i] end
    local left=total for i=1,Heist.BAGS do local n=i==Heist.BAGS and left or floor(total*t[i]/all) t[i]=n left-=n end
    return t
end
-- ================================================================================================ server
-- c: R,store,players,profile,spend(p,sum),add(p,sum,why),wanted(op,...),mark(p,pr),tide,Force,json
function Heist.server(c)
    local R,X=c.R,c.R.origin
    local players=c.players
    local remote=Instance.new("RemoteEvent") remote.Name="HeistNet"
    local M={crews={},of={},asked={},busy={}}
    local f=R.bank.frame
    local function world(v) return V(X+v.X,v.Y,v.Z) end
    local market=world(Heist.MARKET) M.at=market
    local function now() return os.clock() end
    local function body(p) local ch=p.Character local h=ch and ch:FindFirstChildOfClass("Humanoid") return ch and ch:FindFirstChild("HumanoidRootPart"),h end
    local function place(p) -- on foot or in the car
        local r,h=body(p)
        if p:GetAttribute("InApartment") or p:GetAttribute("InParking") or p:GetAttribute("Studio") then return end
        if p:GetAttribute("OnFoot") then if r and h and h.Health>0 then return r.Position,true end return end
        local at=p:GetAttribute("CarPos") if typeof(at)=="Vector3" and not p:GetAttribute("NoCar") then return at,false end
    end
    local function gear(p) local pr=c.profile[p] if not pr then return {} end pr.life=type(pr.life)=="table" and pr.life or {} if type(pr.life.heist)~="table" then pr.life.heist={} end return pr.life.heist,pr end
    M.gear=gear
    local function count(p,id) local n=gear(p)[id] return type(n)=="number" and n==n and clamp(floor(n),0,3) or 0 end
    local function say(p,a,b) if p.Parent then remote:FireClient(p,"say",a,b) end end
    local function show(p) -- everything the device needs in one attribute
        local s=M.of[p] local mine={} for _,i in ipairs(Heist.ITEMS) do local n=count(p,i.id) if n>0 then mine[i.id]=n end end
        local q={gear=mine}
        if s then
            local mate=s.a==p and s.b or s.a
            q.stage,q.mate,q.name,q.leader=s.stage,mate and mate.UserId,mate and mate.DisplayName or mate and mate.Name,s.a==p
            q.hack,q.drill,q.heat,q.jam=s.hack,floor(s.drill*100+.5)/100,floor(s.heat*50+.5)/50,s.jam and true or nil
            q.left,q.mine,q.hide,q.hot=s.left,s.held[p] and #s.held[p] or 0,s.hide,s.user and s.user.UserId or nil
            q.home=s.home[p] or nil
            q.have={} for _,i in ipairs(Heist.ITEMS) do if s.stage=="lobby" and (count(s.a,i.id)>0 or s.b and count(s.b,i.id)>0) or s.stage~="lobby" and s.kit[i.id] then q.have[i.id]=true end end
        end
        local text=c.json(q) if p:GetAttribute("Heist")~=text then p:SetAttribute("Heist",text) end
    end
    M.show=show
    local function both(s,fn) for _,p in ipairs({s.a,s.b}) do if p and p.Parent then fn(p) end end end
    local function update(s) both(s,show) end
    local function mask(p,on)
        p:SetAttribute("Masked",on or nil)
        local ch=p.Character if not ch then return end
        local old=ch:FindFirstChild("HeistMask") if old then old:Destroy() end
        local head=ch:FindFirstChild("Head") if not on or not head then return end
        local m=Instance.new("Model") m.Name="HeistMask"
        local function piece(size,cf,color,mesh)
            local q=Instance.new("Part") q.Size=size q.Color=color q.Material=Enum.Material.Fabric q.CanCollide=false q.CanTouch=false q.CanQuery=false q.Massless=true q.CastShadow=false q.CFrame=head.CFrame*cf q.Parent=m
            if mesh then local k=Instance.new("SpecialMesh") k.MeshType=mesh k.Parent=q end
            local w=Instance.new("WeldConstraint") w.Part0=head w.Part1=q w.Parent=q
        end
        local z=head.Size
        piece(V(z.X*1.13,z.Y*1.12,z.Z*1.13),C(0,z.Y*.02,0),Color3.fromRGB(22,23,26),Enum.MeshType.Sphere)
        for _,x in ipairs({-1,1}) do piece(V(z.X*.27,z.Y*.15,.05),C(x*z.X*.21,z.Y*.1,-z.Z*.53),Color3.fromRGB(226,221,212),Enum.MeshType.Sphere) end
        m.Parent=ch
    end
    local function finish(s,why)
        if s.over then return end s.over=true
        local i=table.find(M.crews,s) if i then table.remove(M.crews,i) end
        both(s,function(p) M.of[p]=nil mask(p,false) show(p) if why then say(p,why) end end)
        if s.began then c.tide.done() end
    end
    M.finish=finish
    function M.form(a,b)
        if a==b or M.of[a] and M.of[a].stage~="lobby" or M.of[b] then return end
        if M.of[a] then finish(M.of[a]) end
        local s={a=a,b=b,stage="lobby",hack=0,drill=0,heat=0,left=Heist.BAGS,held={},home={},kit={},born=now(),chars={}}
        M.crews[#M.crews+1]=s M.of[a]=s M.of[b]=s update(s)
        say(a,"НАПАРНИК: "..(b.DisplayName or b.Name)) say(b,"ВЫ В ДЕЛЕ","Встретьтесь у чёрного рынка")
        return s
    end
    -- what is missing before it can begin: nothing, or a sentence
    function M.missing(p)
        local s=M.of[p] if not s or not s.b then return "НУЖЕН НАПАРНИК" end
        for _,i in ipairs(Heist.ITEMS) do if i.need and count(s.a,i.id)+count(s.b,i.id)<1 then return "НУЖЕН "..(i.id=="hack" and "ВЗЛОМЩИК" or "ТЕРМОБУР") end end
        for _,q in ipairs({s.a,s.b}) do local at=place(q) if not at or (at-market).Magnitude>70 then return q==p and "ПОДОЙДИТЕ К ТЕНИ" or "НАПАРНИК ДОЛЖЕН БЫТЬ ЗДЕСЬ" end if (q:GetAttribute("Wanted") or 0)>0 then return "СНАЧАЛА ОТОРВИТЕСЬ ОТ ПОЛИЦИИ" end end
        local wait=c.tide.closed() if wait>0 then return string.format("ХРАНИЛИЩЕ ПУСТОЕ ЕЩЁ %d МИН",math.ceil(wait/60)) end
        for _,o in ipairs(M.crews) do if o~=s and o.stage~="lobby" then return "БАНК СЕЙЧАС БЕРУТ ДРУГИЕ" end end
    end
    function M.start(p)
        local s=M.of[p] if not s or s.stage~="lobby" then return end
        local why=M.missing(p) if why then say(p,why) return end
        for _,i in ipairs(Heist.ITEMS) do for _,q in ipairs({s.a,s.b}) do if not s.kit[i.id] and count(q,i.id)>0 then local g,pr=gear(q) g[i.id]=count(q,i.id)-1 if g[i.id]<=0 then g[i.id]=nil end c.mark(q,pr) s.kit[i.id]=true end end end
        s.stage="ride" s.t=now() s.hide=math.random(#Heist.HIDE) s.bags=Heist.split(math.random(Heist.POT[1],Heist.POT[2])*(s.kit.bag and 1.2 or 1))
        for i,n in ipairs(s.bags) do s.bags[i]=floor(n) end
        update(s) both(s,function(q) remote:FireClient(q,"film","brief",s.hide) end)
        return true
    end
    local function inside(p,z0,z1) -- in the hall of the bank, on foot
        local at,foot=place(p) if not at or not foot then return end
        local q=f:PointToObjectSpace(at) return math.abs(q.X)<34 and q.Y>-2 and q.Y<17 and q.Z>(z0 or 0) and q.Z<(z1 or 82),q
    end
    M.inside=inside
    function M.enter(p) -- masks on
        local s=M.of[p] if not s or s.stage~="ride" then return end
        if not (inside(s.a,-12,40) and inside(s.b,-12,40)) then say(p,"ЖДИТЕ НАПАРНИКА У ВХОДА") return end
        s.stage="work" s.began=true s.t=now() s.alarm=now()+7.4 s.police=now()+7.4+(s.kit.jam and 25 or 0)
        both(s,function(q) if s.kit.mask then mask(q,true) end remote:FireClient(q,"film","enter") end)
        c.tide.begin(s) update(s)
    end
    local function near(p,at,d) local pos,foot=place(p) return pos and foot and (pos-at).Magnitude<d end
    -- R143: somebody has fought his way to the vault without the seller: alone or with a friend who stands in the hall. Before, the door did not
    -- open whatever one did, and nobody said why.
    function M.stormable(p)
        local g=c.tide.group if not g then return "ХРАНИЛИЩЕ ЗАКРЫТО" end
        for _,o in ipairs(M.crews) do if o.stage~="lobby" and o.stage~="ride" then return "БАНК СЕЙЧАС БЕРУТ ДРУГИЕ" end end
        local wait=c.tide.closed() if wait>0 then return string.format("ХРАНИЛИЩЕ ПУСТОЕ ЕЩЁ %d МИН",math.ceil(wait/60)) end
        if #g.men==0 or not g.cleared then local n=0 for _,a in ipairs(g.men) do if not a.dead and a.h.Health>0 then n+=1 end end if n>0 or #g.men==0 then return "СНАЧАЛА УБЕРИТЕ ОХРАНУ БАНКА",n>0 and "Осталось: "..n or nil end end
    end
    function M.storm(p)
        local why,more=M.stormable(p) if why then say(p,why,more) return end if not near(p,M.panel,12) then return end
        if M.of[p] then finish(M.of[p]) end
        local b for _,q in ipairs(players:GetPlayers()) do if q~=p and not b and inside(q,-6,84) and not (q:GetAttribute("Swat")) then if M.of[q] then finish(M.of[q]) end b=q end end
        local s={a=p,b=b,stage="work",storm=true,began=true,hack=3,drill=0,heat=0,left=Heist.BAGS,held={},home={},kit={},born=now(),t=now(),chars={},hide=math.random(#Heist.HIDE),police=now()+1}
        s.bags=Heist.split(math.random(Heist.STORM[1],Heist.STORM[2])) for i,n in ipairs(s.bags) do s.bags[i]=floor(n) end
        M.crews[#M.crews+1]=s M.of[p]=s if b then M.of[b]=s end
        c.tide.begin(s) update(s) both(s,function(q) say(q,"ОХРАНЫ НЕТ. ПЛАВЬТЕ ДВЕРЬ","Держите бур у двери хранилища") end) return s
    end
    M.panel,M.lock=f*V(7.7,3.4,54),f*V(0,3.4,54.6)
    function M.hack(p,round)
        local s=M.of[p] if not s or s.stage~="work" or round~=s.hack+1 or not Heist.next(s.hack,s.drill) then return end
        if not near(p,M.panel,11) or now()-(s.hackAt or 0)<3.2+round then return end
        s.hackAt=now() s.hack=round update(s) both(s,function(q) say(q,round>=3 and "РЕШЁТКА ОТКРЫТА" or "ЗАМОК "..round.." ИЗ 3 СНЯТ",round>=3 and "Осталось доплавить дверь" or "Теперь бур") end)
        return true
    end
    function M.hold(p,on)
        local s=M.of[p] if not s or s.stage~="work" then return end
        if on and near(p,M.lock,10) and (not s.user or s.user==p) then s.user=p s.beat=now() elseif s.user==p then s.user=nil end
    end
    local function drop(s,p) if s.held[p] and #s.held[p]>0 then for _,n in ipairs(s.held[p]) do s.lost=(s.lost or 0)+n end s.held[p]=nil say(p,"СУМКИ ПОТЕРЯНЫ") end s.home[p]=nil end
    function M.pay(s)
        local sum=0 both(s,function(p) if s.home[p] then for _,n in ipairs(s.held[p] or {}) do sum+=n end end end)
        local n=0 both(s,function() n+=1 end) if n==0 or sum<=0 then finish(s,"ДЕЛО СОРВАНО") return end
        local part=floor(sum/n)
        both(s,function(p) c.add(p,part,"tide_vault") remote:FireClient(p,"film","split",s.hide,part,sum) end)
        finish(s) return part
    end
    function M.tick(s,t,dt)
        if not (s.a and s.a.Parent) or not (s.b and s.b.Parent) then
            -- one of them has left the game: before the bank it is off, afterwards the other one may finish it
            if s.stage=="lobby" or s.stage=="ride" then finish(s,"НАПАРНИК ВЫШЕЛ ИЗ ИГРЫ") return end
            if not (s.a and s.a.Parent) and not (s.b and s.b.Parent) then finish(s) return end
        end
        if s.stage=="lobby" then if t-s.born>1200 then finish(s) end return end
        both(s,function(p) -- death or arrest: a new body, the bags are gone
            local ch=p.Character local _,h=body(p)
            if s.chars[p]==nil then s.chars[p]=ch elseif s.chars[p]~=ch or h and h.Health<=0 then if s.chars[p]~=ch then s.chars[p]=ch if s.kit.mask and s.began then task.delay(1,function() if M.of[p]==s then mask(p,true) end end) end end drop(s,p) end
        end)
        if s.stage=="ride" then
            if t-s.t>1500 then finish(s,"ВРЕМЯ ВЫШЛО") end return
        end
        if s.alarm and t>=s.alarm then s.alarm=nil c.tide.alarm(s) end
        if s.police and t>=s.police then s.police=nil both(s,function(p) local n=p:GetAttribute("Wanted") or 0 if n<3 then c.wanted("add",p,3-n,"tide_alarm") end end) end
        local here=false both(s,function(p) local at=place(p) if at and (at-f.Position).Magnitude<230 then here=true end end)
        if s.stage=="work" or s.stage=="vault" then
            s.away=here and 0 or (s.away or 0)+dt if s.away>45 then finish(s,"ДЕЛО СОРВАНО") return end
        end
        if s.stage=="work" then
            if s.user and (not near(s.user,M.lock,11) or t-(s.beat or 0)>1.2) then s.user=nil end
            local what=Heist.step(s,dt,s.user~=nil)
            if what=="jam" then local u=s.user s.user=nil if u then say(u,"БУР ПЕРЕГРЕЛСЯ","Дайте ему остыть") end
            elseif what=="done" then
                s.stage="vault" s.vault=t c.tide.open() both(s,function(p) say(p,"ХРАНИЛИЩЕ ОТКРЫТО","Шесть сумок. Каждый уносит три") local n=p:GetAttribute("Wanted") or 0 if n<4 then c.wanted("add",p,4-n,"tide_vault") end end)
            end
            if t-s.t>600 then finish(s,"ВРЕМЯ ВЫШЛО") return end
            if t>=(s.shown or 0) then s.shown=t+.2 update(s) end
        elseif s.stage=="vault" then
            both(s,function(p)
                local ok,q=inside(p,58,84) local held=s.held[p] or {} s.held[p]=held
                if ok and s.left>0 and #held<Heist.CARRY and t>=(s.next and s.next[p] or 0) then
                    s.next=s.next or {} if not s.next[p] then s.next[p]=t+.8 return end
                    s.next[p]=t+1.1 held[#held+1]=s.bags[Heist.BAGS-s.left+1] s.left-=1 c.tide.bags(s.left)
                    remote:FireClient(p,"bag",#held,s.left)
                elseif not ok and s.next then s.next[p]=nil end
            end)
            local n=0 both(s,function(p) n+=s.held[p] and #s.held[p] or 0 end)
            local out=true both(s,function(p) if inside(p,-6,84) then out=false end end)
            if n>0 and (out or s.left==0) or t-s.vault>150 then
                if n==0 then finish(s,"ДЕЛО СОРВАНО") return end
                s.stage="run" s.t=t both(s,function(p) say(p,"УХОДИТЕ","Место встречи на карте") end)
            end
            if t>=(s.shown or 0) then s.shown=t+.3 update(s) end
        elseif s.stage=="run" then
            local spot=world(Heist.HIDE[s.hide][1]) local carry,done=0,0
            both(s,function(p)
                local mine=s.held[p] and #s.held[p] or 0 if mine>0 then carry+=1 end
                local at=place(p) local d=at and V(at.X-spot.X,0,at.Z-spot.Z).Magnitude or 1e9
                if d<26 and not s.home[p] then
                    -- no officer near for three seconds: the trail is lost
                    local calm=true
                    local cops=workspace:FindFirstChild("MidtownPatrol")
                    for _,m in ipairs(cops and cops:GetChildren() or {}) do local r=m:FindFirstChild("HumanoidRootPart") local h=m:FindFirstChildOfClass("Humanoid") if r and h and h.Health>0 and not m:GetAttribute("Guard") and (r.Position-at).Magnitude<45 then calm=false break end end
                    s.quiet=s.quiet or {} s.quiet[p]=calm and (s.quiet[p] or 0)+dt or 0
                    if s.quiet[p]>=3 then if (p:GetAttribute("Wanted") or 0)>0 then c.wanted("clear",p) end s.home[p]=true say(p,mine>0 and "СУМКИ НА МЕСТЕ" or "ВЫ НА МЕСТЕ","Ждём напарника") end
                elseif d>60 and s.home[p] then s.home[p]=nil end
                if s.home[p] and mine>0 then done+=1 end
            end)
            if carry==0 then finish(s,"ДЕЛО СОРВАНО") return end
            local all=true both(s,function(p) if not s.home[p] then all=false end end)
            if done==carry then s.wait=(s.wait or 0)+dt else s.wait=0 end
            if done>0 and (all or done==carry and s.wait>25) then M.pay(s) return end
            if t-s.t>720 then if done>0 then M.pay(s) else finish(s,"ВРЕМЯ ВЫШЛО") end return end
            if t>=(s.shown or 0) then s.shown=t+.5 update(s) end
        end
    end
    function M.buy(p,id)
        local i=ITEM[id] local g,pr=gear(p) if not i or not pr then return end
        local at,foot=place(p) if not at or not foot or (at-market).Magnitude>26 then return end
        if count(p,id)>=3 then say(p,"БОЛЬШЕ ТРЁХ НЕ УНЕСТИ") return end
        if not c.spend(p,i.price) then say(p,"НЕ ХВАТАЕТ ДЕНЕГ") return end
        g[id]=count(p,id)+1 c.mark(p,pr) show(p) if M.of[p] then update(M.of[p]) end
        remote:FireClient(p,"bought",id) return true
    end
    function M.ask(p,uid)
        local s=M.of[p] if s then say(p,s.stage=="lobby" and "НАПАРНИК УЖЕ ЕСТЬ" or "ДЕЛО УЖЕ ИДЁТ") return end
        local t=now() if t<(M.busy[p] or 0) then return end M.busy[p]=t+1
        for _,q in ipairs(players:GetPlayers()) do if q.UserId==uid and q~=p then
            if M.of[q] then say(p,"ОН УЖЕ В ДЕЛЕ") return end
            M.asked[q]=M.asked[q] or {} M.asked[q][p]=t+40 remote:FireClient(q,"ask",p.UserId,p.DisplayName or p.Name) say(p,"ПРИГЛАШЕНИЕ ОТПРАВЛЕНО",q.DisplayName or q.Name) return true
        end end
    end
    function M.answer(q,uid,yes)
        for p,till in pairs(M.asked[q] or {}) do if p.UserId==uid then
            M.asked[q][p]=nil
            if now()<till and p.Parent then if yes and not M.of[p] and not M.of[q] then return M.form(p,q) elseif not yes then say(p,"ОТКАЗ",q.DisplayName or q.Name) end end
            return
        end end
    end
    remote.OnServerEvent:Connect(function(p,op,a,b)
        if op=="buy" and type(a)=="string" then M.buy(p,a)
        elseif op=="ask" and type(a)=="number" then M.ask(p,a)
        elseif op=="answer" and type(a)=="number" then M.answer(p,a,b==true)
        elseif op=="leave" then local s=M.of[p] if s and (s.stage=="lobby" or s.stage=="ride") then finish(s,"ДЕЛО ОТМЕНЕНО") end
        elseif op=="start" then M.start(p)
        elseif op=="hack" and type(a)=="number" then M.hack(p,a)
        elseif op=="hold" then M.hold(p,a==true)
        elseif op=="hello" then show(p) end
    end)
    remote.Parent=c.store M.remote=remote
    -- ---------- things that stand in the city: the seller, his van, the doors to press at
    task.spawn(function()
        local root=Instance.new("Folder") root.Name="NYDHeist" root.Parent=workspace M.root=root
        local function point(name,at,action,object,hold,dist)
            local q=Instance.new("Part") q.Name=name q.Size=V(1,1,1) q.Transparency=1 q.Anchored=true q.CanCollide=false q.CanTouch=false q.CanQuery=false q.CFrame=C(at) q.Parent=root
            local pr=Instance.new("ProximityPrompt") pr.Name=name pr.Style=Enum.ProximityPromptStyle.Custom pr.ActionText=action pr.ObjectText=object pr.HoldDuration=hold or 0 pr.MaxActivationDistance=dist or 10
            pr.RequiresLineOfSight=false pr.KeyboardKeyCode=Enum.KeyCode.E pr.GamepadKeyCode=Enum.KeyCode.ButtonY pr.Parent=q return pr
        end
        local van=Instance.new("Part") van.Name="Armour" van.Size=V(7.4,8.4,19) van.CFrame=C(market+V(9.5,4.3,-3)) van.Transparency=1 van.Anchored=true van.CanTouch=false van.Material=Enum.Material.Metal van.Parent=root
        local talk=point("Market",market+V(0,3.4,0),"Чёрный рынок","Тень",0,11)
        talk.Triggered:Connect(function(p) show(p) remote:FireClient(p,"market") end)
        local big=point("Minigun",market+V(9.5,2.6,9.4),"Миниган","Ящик Тени",0,9) big.Parent:SetAttribute("Perk","minigun") -- R91
        local go=point("Enter",f*V(0,3.6,2),"Начать ограбление","TIDE BANK",1,14) go.Triggered:Connect(function(p) M.enter(p) end)
        local h=point("Hack",M.panel,"Взломать замок","Решётка хранилища",0,8) h.Triggered:Connect(function(p) local s=M.of[p] if not s or s.stage=="lobby" or s.stage=="ride" and #c.tide.group.men>0 and c.tide.group.cleared then M.storm(p) return end if s.stage~="work" then return end if not Heist.next(s.hack,s.drill) then say(p,s.hack>=3 and "ВСЕ ЗАМКИ СНЯТЫ" or "СНАЧАЛА БУР","Дверь должна поддаться") return end remote:FireClient(p,"hack",s.hack+1) end)
        local d=point("Drill",M.lock,"Плавить дверь","Хранилище",0,8) d.Triggered:Connect(function(p) local s=M.of[p] if not s or s.stage~="work" then return end if s.drill>=Heist.limit(s.hack)-.001 then say(p,"СНАЧАЛА ЗАМОК НА ПАНЕЛИ") return end if s.user and s.user~=p then say(p,"БУР ЗАНЯТ") return end remote:FireClient(p,"drill") end)
        local rs=game:GetService("ReplicatedStorage") local t0=os.clock()
        while not rs:FindFirstChild("R68Officer") and os.clock()-t0<120 do task.wait(1) end
        local src=rs:FindFirstChild("R68Officer") if not src then return end
        local m=src:Clone() m.Name="Shadow" m:SetAttribute("Police",nil) c.Force.outfit(m,"dealer") for _,n in ipairs({"Badge","Belt","Tag"}) do local q=m:FindFirstChild(n) if q then q:Destroy() end end
        local gun=m:FindFirstChild("Sidearm") if gun then gun:Destroy() end
        local hum=m:FindFirstChildOfClass("Humanoid") hum.MaxHealth=1e9 hum.Health=1e9 hum.DisplayDistanceType=Enum.HumanoidDisplayDistanceType.None
        m.HumanoidRootPart.Anchored=true m:PivotTo(CFrame.lookAt(market+V(0,3.32,0),market+V(-10,3.32,2))) m.Parent=root M.shadow=m
        local idle=Instance.new("Animation") idle.AnimationId="rbxassetid://507766666" local an=hum:FindFirstChildOfClass("Animator") or Instance.new("Animator",hum)
        local ok,tr=pcall(an.LoadAnimation,an,idle) if ok then tr.Looped=true tr:Play() end
    end)
    players.PlayerRemoving:Connect(function(p) M.asked[p]=nil M.busy[p]=nil for _,q in pairs(M.asked) do q[p]=nil end end)
    task.spawn(function()
        local last=now()
        while remote.Parent do
            task.wait(.1)
            local t=now() local dt=min(t-last,.3) last=t
            for i=#M.crews,1,-1 do local s=M.crews[i] local ok,err=pcall(M.tick,s,t,dt) if not ok then warn("[NYD] heist: "..tostring(err)) finish(s) end end
        end
    end)
    return M
end
-- ================================================================================================ on the device
-- c: G,R,player,street,store,mix,freeze,input
function Heist.client(c)
    local G,R,player,street=c.G,c.R,c.player,c.street
    local X=R.origin
    local Atlas=c.Atlas
    local f=R.bank.frame
    local K={state={}}
    local U,V2=UDim2.fromOffset,Vector2.new
    local ink,panel,line,paper,dim,amber,green,red=0x0C1118,0x18202B,0x2B3645,0xF4F8FC,0x9DB0C2,0xFFB03A,0x86E58C,0xFF5A4A
    local function rgb(h) return Color3.fromRGB(floor(h/65536)%256,floor(h/256)%256,h%256) end
    local function money(n) return "$"..tostring(floor(n)):reverse():gsub("(%d%d%d)","%1,"):reverse():gsub("^,","") end
    local http=game:GetService("HttpService")
    local remote
    task.spawn(function() remote=c.store:WaitForChild("HeistNet",60) if remote then remote.OnClientEvent:Connect(function(...) K.on(...) end) remote:FireServer("hello") end end)
    local function send(...) if remote then remote:FireServer(...) end end
    local function world(v) return V(X+v.X,v.Y,v.Z) end
    -- ---------- drawing helpers
    local gui=Instance.new("ScreenGui") gui.Name="NYDHeist" gui.ResetOnSpawn=false gui.IgnoreGuiInset=true gui.DisplayOrder=58 gui.ZIndexBehavior=Enum.ZIndexBehavior.Sibling gui.Parent=player:WaitForChild("PlayerGui")
    local base=Instance.new("Frame") base.BackgroundTransparency=1 base.Size=UDim2.fromScale(1,1) base.Parent=gui
    local scale=Instance.new("UIScale") scale.Parent=base
    local W,H,vert=1000,560,false
    local function screen()
        local s=workspace.CurrentCamera.ViewportSize
        vert=s.X<s.Y
        local k=vert and s.X/460 or min(s.X/1000,s.Y/560) k=clamp(k,.55,1.5)
        scale.Scale=k W,H=s.X/k,s.Y/k base.Size=UDim2.fromScale(1/k,1/k)
    end
    local function box(parent,x,y,w,h,color,alpha,round,class)
        local q=Instance.new(class or "Frame") q.BorderSizePixel=0 q.Position=U(x,y) q.Size=U(w,h) q.BackgroundColor3=rgb(color or ink) q.BackgroundTransparency=alpha or 0
        if round then local u=Instance.new("UICorner") u.CornerRadius=UDim.new(0,round) u.Parent=q end q.Parent=parent return q
    end
    local function text(parent,x,y,w,h,msg,size,color,align,font)
        local t=box(parent,x,y,w,h,ink,1,nil,"TextLabel") t.Font=font or Enum.Font.GothamBold t.Text=msg t.TextSize=size t.TextColor3=rgb(color or paper) t.TextXAlignment=align or Enum.TextXAlignment.Left t.TextTruncate=Enum.TextTruncate.AtEnd return t
    end
    local mid,black=Enum.TextXAlignment.Center,Enum.Font.GothamBlack
    local function button(parent,x,y,w,h,msg,size,bg,fg,act)
        local b=box(parent,x,y,w,h,bg or line,0,12,"TextButton") b.Font=black b.Text=msg b.TextSize=size b.TextColor3=rgb(fg or paper) b.AutoButtonColor=true b.Selectable=false
        b.Activated:Connect(function() act(b) end) return b
    end
    local function wrap(t) t.TextWrapped=true t.TextTruncate=Enum.TextTruncate.None t.TextYAlignment=Enum.TextYAlignment.Top return t end
    local function sound(id,vol,speed) local s=Instance.new("Sound") s.SoundId=type(id)=="number" and "rbxassetid://"..string.format("%.0f",id) or id s.Volume=vol or .6 s.PlaybackSpeed=speed or 1 s.Parent=game:GetService("SoundService") s:Play() game:GetService("Debris"):AddItem(s,4) end
    local CLICK,PING="rbxasset://sounds/clickfast.wav","rbxasset://sounds/electronicpingshort.wav"
    -- ---------- messages and invitations
    local note=box(base,0,0,520,66,ink,.1,16) note.AnchorPoint=V2(.5,0) note.Visible=false note.Name="Note"
    local noteA=text(note,14,8,492,28,"",21,paper,mid,black) local noteB=text(note,14,36,492,22,"",15,dim,mid)
    local noteTill=0
    local function say(a,b) noteA.Text=a or "" noteB.Text=b or "" noteB.Visible=b~=nil note.Size=U(min(520,W-24),b and 66 or 46) note.Position=UDim2.new(.5,0,0,vert and 150 or 96) for _,t in ipairs({noteA,noteB}) do t.Size=U(note.Size.X.Offset-28,t.Size.Y.Offset) end note.Visible=true noteTill=os.clock()+(b and 4 or 3) end
    K.say=say
    local askBox
    local function ask(uid,name)
        if askBox then askBox:Destroy() end screen()
        local w=min(440,W-24)
        askBox=box(base,0,0,w,128,ink,.04,18) askBox.Name="Invite" askBox.AnchorPoint=V2(.5,0) askBox.Position=UDim2.new(.5,0,0,vert and 220 or 84)
        local s=Atlas.sign(askBox,"heist",0xFF5E7A,46) s.Position=U(38,38)
        text(askBox,72,12,w-84,26,name.." зовёт на дело",19,paper,nil,black) text(askBox,72,38,w-84,20,"TIDE BANK, вдвоём, добыча пополам",14,dim)
        local mine=askBox
        button(askBox,12,74,(w-32)*.62,44,"Я В ДЕЛЕ",17,amber,0x14181F,function() send("answer",uid,true) mine:Destroy() end).Name="Yes"
        button(askBox,20+(w-32)*.62,74,(w-32)*.38,44,"НЕТ",16,line,paper,function() send("answer",uid,false) mine:Destroy() end).Name="No"
        sound(PING,.5,1.3) task.delay(38,function() if mine.Parent then mine:Destroy() end end)
    end
    -- ---------- the black market
    local shop
    local function close(what) local p=what or shop if not p then return end if p==shop then shop=nil end p.root:Destroy() street.menu=false if p.closed then p.closed() end end
    K.close=function() if shop then close(shop) end if K.game then K.game.close() end end
    local function overlay(w,h) -- a panel in the middle, the city darker behind it
        screen() if street.clearInput then street.clearInput() end street.menu=true
        local back=box(base,0,0,W,H,0x05070A,.35) back.Active=true back.Name="Panel"
        w,h=min(w,W-16),min(h,H-16)
        local p=box(back,(W-w)/2,(H-h)/2,w,h,ink,.03,20) return back,p,w,h
    end
    local function market()
        if shop then close(shop) end
        screen() local back,p,w,h=overlay(vert and 440 or 960,vert and 860 or 530)
        shop={root=back}
        local s=K.state local kit=s.gear or {} local crew=s.stage~=nil
        local head=Atlas.sign(p,"market2",0xC9A2FF,40) head.Position=U(36,34)
        text(p,64,12,w-220,28,"ЧЁРНЫЙ РЫНОК",22,paper,nil,black) text(p,64,38,w-220,18,"«Меня здесь нет. И вас тоже»",13,dim)
        text(p,w-190,14,124,40,money(player:GetAttribute("Cash") or 0),19,green,Enum.TextXAlignment.Right,black)
        local x=button(p,w-54,12,42,42,"",16,line,paper,function() close(shop) end) x.Name="Close" Atlas.icon(x,"close",20,paper)
        local list=box(p,0,66,w,h-66,ink,1,nil,"ScrollingFrame") list.ScrollBarThickness=4 list.ScrollingDirection=Enum.ScrollingDirection.Y
        local left=vert and w-24 or 396
        -- the job
        local jh=vert and 356 or h-66-14
        local job=box(list,12,2,left,jh,panel,0,16) job.Name="Job"
        local pic=box(job,0,0,left,vert and 88 or 104,0x2A1720,0,16)
        local g=Instance.new("UIGradient") g.Color=ColorSequence.new(rgb(0xFF7A66),rgb(0x5A2A4A)) g.Rotation=25 g.Parent=pic
        local mark=Atlas.icon(pic,"bank",vert and 72 or 88,0xFFFFFF) mark.Position=UDim2.new(1,-58,.5,0) mark.ImageTransparency=.72
        text(pic,16,vert and 12 or 18,left-120,30,"ДЕЛО: TIDE BANK",23,paper,nil,black)
        text(pic,16,vert and 42 or 50,left-120,20,"На двоих "..money(Heist.POT[1]).." – "..money(Heist.POT[2]),14,0xFFE3D6)
        local y=(vert and 88 or 104)+10
        local function check(ok,icon,a,b)
            local r=box(job,10,y,left-20,42,ok and 0x1C2E25 or 0x202833,0,10)
            local q=Atlas.sign(r,ok and "check" or icon,ok and green or 0x6B7A8C,26) q.Position=U(24,21)
            text(r,46,0,left-20-160,42,a,15,ok and paper or dim) text(r,left-20-116,0,106,42,b,13,ok and green or 0xFFB08A,Enum.TextXAlignment.Right) y+=47
        end
        check(crew,"users","Напарник",crew and (s.name or "есть") or "нужен")
        local have=crew and (s.have or {}) or kit
        for _,i in ipairs(Heist.ITEMS) do if i.need then check(have[i.id]~=nil,i.icon,i.title,have[i.id] and "есть" or "нужен") end end
        local rest=jh-y-10
        if crew then
            local t=wrap(text(job,14,y,left-28,rest-56,s.stage=="lobby" and "Встаньте рядом с Тенью вдвоём. Вещи обоих считаются вместе. Дальше: банк, хранилище, встреча" or "Дело уже идёт",14,dim))
            t.Name="Hint"
            if s.stage=="lobby" then
                button(job,10,jh-54,(left-28)*.66,44,"НАЧАТЬ ДЕЛО",17,amber,0x14181F,function() send("start") end).Name="Start"
                button(job,18+(left-28)*.66,jh-54,(left-28)*.34,44,"ОТМЕНА",14,line,paper,function() send("leave") end).Name="Leave"
            end
        else
            local who=box(job,10,y,left-20,rest-(vert and 0 or 2),ink,1,nil,"ScrollingFrame") who.Name="People" who.ScrollBarThickness=3 who.ScrollingDirection=Enum.ScrollingDirection.Y
            local yy=0
            for _,q in ipairs(game:GetService("Players"):GetPlayers()) do if q~=player then
                local r=box(who,0,yy,left-28,44,0x202833,0,10) text(r,14,0,left-28-134,44,q.DisplayName,15,paper)
                button(r,left-28-118,5,112,34,"ПОЗВАТЬ",13,amber,0x14181F,function(b) send("ask",q.UserId) b.Text="ЖДЁМ" b.BackgroundColor3=rgb(line) b.TextColor3=rgb(paper) end).Name="Ask_"..q.UserId yy+=49
            end end
            if yy==0 then wrap(text(who,4,2,left-32,40,"На этом сервере больше никого. Без напарника TIDE BANK не взять",14,dim)) yy=44 end
            button(who,0,yy,left-28,42,"ПРИГЛАСИТЬ ДРУГА В ИГРУ",14,line,paper,function()
                task.spawn(function() local so=game:GetService("SocialService") local ok,can=pcall(so.CanSendGameInviteAsync,so,player) if ok and can then pcall(so.PromptGameInvite,so,player) else say("ПРИГЛАШЕНИЯ ЗАКРЫТЫ","Проверьте настройки Roblox") end end)
            end).Name="Invite" yy+=46
            who.CanvasSize=U(0,yy)
        end
        -- the goods
        local gx=vert and 12 or 12+left+12 local gy=vert and jh+14 or 2 local gw=vert and w-24 or w-left-36
        local rh=vert and 84 or floor((h-66-14-5*8)/6)
        do -- R85: the weapons no shop may sell
            local r=box(list,gx,gy,gw,rh,0x2A1D22,0,14) r.Name="Weapons"
            local q=Atlas.sign(r,"arms",0xFF7A66,46) q.Position=U(38,rh/2)
            text(r,72,rh/2-29,gw-72-150,24,"Оружие",17,paper,nil,black)
            local d=wrap(text(r,72,rh/2-4,gw-72-148,38,"Автоматы, гранаты, РПГ. Изымают только SWAT и армия",13,dim)) d.TextSize=13
            button(r,gw-142,rh/2-20,130,40,"ВЫБРАТЬ",16,0xFF7A66,0x14181F,function() close(shop) if G.openCatalog then G.openCatalog() end end).Name="Guns"
            gy+=rh+8
        end
        for _,i in ipairs(Heist.ITEMS) do
            local r=box(list,gx,gy,gw,rh,panel,0,14) r.Name="Item_"..i.id
            local q=Atlas.sign(r,i.icon,i.need and amber or 0x8FA3B8,46) q.Position=U(38,rh/2)
            text(r,72,rh/2-29,gw-72-150,24,i.title,17,paper,nil,black)
            local d=wrap(text(r,72,rh/2-4,gw-72-148,38,i.text,13,dim)) d.TextSize=13
            local n=kit[i.id] or 0
            if n>0 then text(r,gw-142,6,130,18,"у вас: "..n,12,green,mid) end
            button(r,gw-142,rh/2-(n>0 and 14 or 20),130,40,money(i.price),16,(player:GetAttribute("Cash") or 0)>=i.price and amber or line,(player:GetAttribute("Cash") or 0)>=i.price and 0x14181F or dim,function() send("buy",i.id) end).Name="Buy_"..i.id
            gy+=rh+8
        end
        list.CanvasSize=U(0,max(gy,jh+4)+6)
    end
    K.market=market
    -- ---------- the lock of the grid: five rows of signs run past, the red one has to be stopped in the middle
    local GLYPH="ABCDEFGHJKLMNPRSTUVWXYZ23456789"
    local function hackGame(round)
        if K.game then K.game.close() end
        local n=3+round
        screen() local back,p,w,h=overlay(vert and 440 or 640,430)
        local g={root=back,round=round,at=1,cols={},t=0,started=os.clock(),n=n}
        K.game=g
        text(p,20,12,w-90,28,"ЗАМОК РЕШЁТКИ  "..round.." / "..Heist.ROUNDS,20,paper,nil,black)
        text(p,20,40,w-40,20,"Остановите красный знак в средней строке",14,dim)
        function g.close() if K.game==g then K.game=nil end if back.Parent then back:Destroy() street.menu=false end end
        local x=button(p,w-54,12,42,42,"",16,line,paper,g.close) x.Name="Close" Atlas.icon(x,"close",20,paper)
        local cw=min(66,(w-40)/n) local x0=(w-cw*n)/2 local ry=46
        local field=box(p,x0-8,74,cw*n+16,ry*5+8,0x0A1712,0,12)
        box(field,0,4+ry*2,cw*n+16,ry,0x1F4B37,0,6)
        local rnd=Random.new()
        for i=1,n do
            local k={cells={},pos=rnd:NextInteger(0,7),red=rnd:NextInteger(0,7),signs={}} for j=0,7 do local q=rnd:NextInteger(1,#GLYPH) k.signs[j]=GLYPH:sub(q,q) end
            for j=1,5 do local t=text(field,8+(i-1)*cw,4+(j-1)*ry,cw,ry,"",27,green,mid,Enum.Font.Code) k.cells[j]=t end
            k.speed=(.2-.028*round)*(1-.05*i) g.cols[i]=k
        end
        local tell=text(p,20,74+ry*5+12,w-40,20,"",14,amber,mid)
        local stop=button(p,20,h-62,w-40,50,"СТОП",22,amber,0x14181F,function() g.press() end) stop.Name="Stop"
        function g.offset(k) return (k.red-k.pos)%8 end -- 2: the red one is in the middle
        function g.press()
            if g.over then return end
            local k=g.cols[g.at]
            if g.offset(k)==2 then k.done=true g.at+=1 sound(PING,.4,1+g.at*.08) tell.Text=""
                if g.at>n then g.over=true stop.Text="ЗАМОК СНЯТ" stop.BackgroundColor3=rgb(green) local left=3.4+round-(os.clock()-g.started) task.delay(max(.35,left),function() send("hack",round) g.close() end) end
            else sound(CLICK,.7,.6) tell.Text="МИМО" if g.at>1 then g.at-=1 g.cols[g.at].done=nil end end
        end
        function g.tick(dt)
            for i,k in ipairs(g.cols) do
                if not k.done then k.t=(k.t or 0)+dt while k.t>k.speed do k.t-=k.speed k.pos=(k.pos-1)%8 end end
                for j=1,5 do local s=(k.pos+j-1)%8 local t=k.cells[j] local isRed=s==k.red t.Text=k.signs[s] t.TextColor3=rgb(k.done and j==3 and 0xFFFFFF or isRed and red or i==g.at and 0x9BE8B8 or 0x3E7F5F) t.TextTransparency=j==3 and 0 or .25 end
            end
        end
        g.tick(0)
        return g
    end
    K.hack=hackGame
    -- ---------- the drill: hold, but not for too long
    local function drillGame()
        if K.game then K.game.close() end
        screen() local back,p,w,h=overlay(vert and 440 or 560,300)
        local g={root=back,beat=0} K.game=g back.BackgroundTransparency=.75
        text(p,20,12,w-90,28,"ДВЕРЬ ХРАНИЛИЩА",20,paper,nil,black) local hint=text(p,20,40,w-40,20,"Держите кнопку. Перегреется, если не давать остыть",14,dim)
        function g.close() if g.on then g.on=false send("hold",false) end if K.game==g then K.game=nil end if back.Parent then back:Destroy() street.menu=false end end
        local x=button(p,w-54,12,42,42,"",16,line,paper,g.close) x.Name="Close" Atlas.icon(x,"close",20,paper)
        local function bar(y,name) text(p,20,y,120,18,name,13,dim) local b=box(p,20,y+20,w-40,22,0x1C2530,0,8) b.ClipsDescendants=true local fill=box(b,0,0,0,22,amber,0,8) return b,fill end
        local b1,f1=bar(70,"ДВЕРЬ") local b2,f2=bar(120,"НАГРЕВ")
        local lim=box(b1,0,0,3,22,0xFFFFFF,.1)
        g.hot,g.part=K.state.heat or 0,K.state.drill or 0
        local hold=box(p,20,h-104,w-40,88,amber,0,16,"TextButton") hold.Name="Hold" hold.Text="ДЕРЖАТЬ" hold.Font=black hold.TextSize=26 hold.TextColor3=rgb(0x14181F) hold.AutoButtonColor=false
        function g.set(on) if g.on==on then return end g.on=on g.beat=0 if not on then send("hold",false) end hold.BackgroundColor3=rgb(on and 0xFF7A3A or amber) end
        local function press(io) local t=io.UserInputType return t==Enum.UserInputType.Touch or t==Enum.UserInputType.MouseButton1 end
        hold.InputBegan:Connect(function(io) if press(io) then g.set(true) end end) hold.InputEnded:Connect(function(io) if press(io) then g.set(false) end end)
        g.input=c.input.InputBegan:Connect(function(io) if io.KeyCode==Enum.KeyCode.Space or io.KeyCode==Enum.KeyCode.ButtonA then g.set(true) end end)
        g.input2=c.input.InputEnded:Connect(function(io) if io.KeyCode==Enum.KeyCode.Space or io.KeyCode==Enum.KeyCode.ButtonA then g.set(false) end end)
        local shut=g.close g.close=function() g.input:Disconnect() g.input2:Disconnect() shut() end
        function g.tick(dt)
            local s=K.state local top=Heist.limit(s.hack or 0)
            if s.stage~="work" then g.close() return end
            if g.on then g.beat-=dt if g.beat<=0 then g.beat=.35 send("hold",true) end end
            -- the server says five times a second how it stands; in between it is guessed
            g.part+=((s.drill or 0)-g.part)*min(1,dt*6) g.hot+=((s.heat or 0)-g.hot)*min(1,dt*7)
            f1.Size=U((w-40)*clamp(g.part,0,1),22) f2.Size=U((w-40)*clamp(g.hot,0,1),22) f2.BackgroundColor3=rgb(0x5CC8FF):Lerp(rgb(red),clamp(g.hot*1.15,0,1)) lim.Position=U((w-40)*top-3,0) lim.Visible=top<1
            hint.Text=s.jam and "ПЕРЕГРЕВ, ЖДИТЕ" or (s.drill or 0)>=top-.004 and top<1 and "Дальше держит решётка: нужен взлом на панели" or g.hot>.75 and "Отпустите, бур раскалён" or "Держите кнопку. Перегреется, если не давать остыть"
            hint.TextColor3=rgb((s.jam or g.hot>.75) and 0xFF9A7A or dim)
            do local wait=(s.drill or 0)>=top-.004 and top<1 hold.Text=s.jam and "ПЕРЕГРЕВ" or wait and "ЖДЁМ ЗАМОК" or "ДЕРЖАТЬ" hold.BackgroundColor3=rgb((s.jam or wait) and 0x4A5563 or amber) hold.TextColor3=rgb((s.jam or wait) and 0xD5DDE6 or 0x14181F) end
        end
        return g
    end
    K.drill=drillGame
    -- ---------- the three scenes
    local FILM={}
    function FILM.brief(hide)
        local spot=world(Heist.HIDE[hide or 1][1]) local at=f.Position
        local function cam(a,b,l1,l2,fov) return function(k) return CFrame.lookAt((f*C(a:Lerp(b,k))).Position,(f*C(l1:Lerp(l2,k))).Position),fov or 56 end end
        return {
            {at=at,len=6.2,who="ТЕНЬ",cam=cam(V(-44,9,-62),V(-14,13,-70),V(4,9,0),V(0,10,0),54),say={{.5,"TIDE BANK, Шестая авеню. Красивый фасад."},{3.4,"За ним самые тяжёлые двери в городе."}}},
            {at=at,len=6.4,amb="hall",who="ТЕНЬ",cam=cam(V(0,7.6,3),V(0,6.6,24),V(0,6.4,58),V(0,6,58),62),say={{.4,"Шестеро охраны. Двое у входа, двое в зале, двое у хранилища."}}},
            {at=at,len=7,amb="hall",who="ТЕНЬ",cam=cam(V(-7,5.4,43),V(3.4,5.6,47),V(2,5.4,58),V(6.4,5,57),50),say={{.4,"Один снимает замки на панели, второй плавит дверь."},{3.7,"По очереди: замок, дверь, замок, дверь."}}},
            {at=spot,len=6.4,amb="night",who="ТЕНЬ",cam=function(k) return CFrame.lookAt(spot+V(46-14*k,17-5*k,52-10*k),spot+V(0,3,0)),54 end,van=spot,say={{.4,"Шесть сумок, каждый унесёт три. Встреча здесь."},{3.5,"Без хвоста. Деньги пополам."}}},
        }
    end
    function FILM.enter()
        return {
            {at=f.Position,len=3.4,amb="street",people=true,cam=function(k) return f*CFrame.lookAt(V(4.2-1.4*k,2.6,25-3*k),V(0,4.2,-2+4*k)),50 end,walk={V(-2.4,0,-9),V(2.6,0,-10.5),17},say={{.3,"Маски. Время пошло."}},who="ТЕНЬ, ПО РАЦИИ"},
            {at=f.Position,len=2.9,amb="hall",people=true,cam=function(k) return f*CFrame.lookAt(V(-9+2*k,10.6,5+1.5*k),V(1,3,32)),66 end,walk={V(-2.4,0,8),V(2.6,0,7),15},say={{.2,"ВСЕМ ЛЕЖАТЬ!"}},who=""},
        }
    end
    function FILM.split(hide,part,sum)
        local spot=world(Heist.HIDE[hide or 1][1])
        return {{at=spot,len=8.5,amb="night",van=spot,people=true,stand={spot+V(-9,0,-2.5),spot+V(-9.4,0,2.8)},shadow=spot+V(-5.4,0,0),cam=function(k) return CFrame.lookAt(spot+V(-22+3*k,4.8+.8*k,11-9*k),spot+V(-6,3.6,0)),46 end,who="ТЕНЬ",
            say={{.5,"Чисто сработали. Делим поровну."},{4.6,"Вас здесь не было."}},caption="ВСЕГО "..money(sum or 0).."   •   ВАША ДОЛЯ "..money(part or 0)}}
    end
    K.FILM=FILM
    function K.play(name,...)
        K.close() screen()
        local list=FILM[name](...)
        if G.story and G.story.film then
            local figures={}
            local function copy(ch)
                if not ch or not G.driverPool then return end
                local was=ch.Archivable ch.Archivable=true local ok,q=pcall(function() return ch:Clone() end) ch.Archivable=was if not ok or not q then return end
                for _,d in ipairs(q:GetDescendants()) do if d:IsA("Tool") or d:IsA("LuaSourceContainer") or d:IsA("BillboardGui") or d:IsA("Sound") or d:IsA("ForceField") then d:Destroy() elseif d:IsA("BasePart") then d.LocalTransparencyModifier=0 end end
                local rec=G.driverPool:figure(q) q:Destroy() return rec
            end
            local mate for _,q in ipairs(game:GetService("Players"):GetPlayers()) do if q.UserId==K.state.mate then mate=q end end
            local van
            local o={score="dread"}
            o.start=function(set) figures[1]=copy(player.Character) figures[2]=copy(mate and mate.Character)
                local rs=game:GetService("ReplicatedStorage") local sh=workspace:FindFirstChild("NYDHeist") sh=sh and sh:FindFirstChild("Shadow") if sh and name=="split" then figures[3]=copy(sh) end
                if (name=="brief" or name=="split") and G.trafficModel3 then van=G.trafficModel3("sprinter_t3",0x17191D) end o.set=set end
            o.frame=function(s,t,k)
                local function put(rec,cf,walk) if rec then G.story.stand(rec,cf,walk and "walk" or "stand",walk and t*8.2 or nil,t) end end
                if s.walk then local d=s.walk[3]*t for i=1,2 do put(figures[i],f*C(s.walk[i]+V(0,.3,d)) *A(0,math.pi,0),true) end
                elseif s.stand then for i=1,2 do put(figures[i],CFrame.lookAt(s.stand[i],s.shadow)) end put(figures[3],CFrame.lookAt(s.shadow,(s.stand[1]+s.stand[2])/2)) end
                if van then if s.van then van.Parent=o.set van:PivotTo(C(s.van+V(0,.06,0))*A(0,.35,0)) else van.Parent=nil end end
            end
            o.hide=function() for _,q in pairs(figures) do if q.model.Parent then q.model.Parent=nil end end end
            o.done=function() for _,q in pairs(figures) do pcall(function() q.model:Destroy() end) end if van then van:Destroy() end end
            local ok=G.story.film(list,o) if not ok and name=="split" then local a={...} say("ВАША ДОЛЯ "..money(a[2] or 0),"Дело сделано") end return ok
        end
    end
    -- ---------- what the server says
    function K.on(op,a,b,d)
        if op=="say" then say(a,b)
        elseif op=="market" then market()
        elseif op=="bought" then sound(PING,.5,.9) say("КУПЛЕНО: "..(Heist.ITEM[a] and Heist.ITEM[a].title or ""))
        elseif op=="ask" then ask(a,tostring(b))
        elseif op=="hack" then hackGame(a)
        elseif op=="drill" then drillGame()
        elseif op=="bag" then sound(PING,.6,.8) say("СУМКА "..tostring(a).." ИЗ "..Heist.CARRY,b and b>0 and "В хранилище ещё "..b or "Хранилище пустое")
        elseif op=="film" then K.play(a,b,d) if a=="split" and b then K.payday={part=d} end end
    end
    -- ---------- the line at the top (module Arms) and the way on the map
    function K.goal(pos)
        local s=K.state if not s.stage or s.stage=="lobby" then return end
        local ride=s.stage=="ride"
        if ride then
            local d=(f.Position-pos).Magnitude
            return "TIDE BANK",d<60 and "ВСТАНЬТЕ ВДВОЁМ У ВХОДА И НАЧНИТЕ" or "ДОБЕРИТЕСЬ ДО БАНКА ВДВОЁМ",d>=60 and floor(d*.28).." м" or nil,f*V(0,3,-6)
        elseif s.stage=="work" then
            local grid=Heist.next(s.hack,s.drill)
            return grid and "ПАНЕЛЬ: ЗАМОК "..(s.hack+1).." ИЗ 3" or "ДВЕРЬ ХРАНИЛИЩА",grid and "ВЗЛОМАЙТЕ ПАНЕЛЬ СПРАВА ОТ ДВЕРИ" or s.jam and "БУР ОСТЫВАЕТ" or s.mate and "НАПАРНИК ПРИКРЫВАЕТ" or "ДЕРЖИТЕ БУР, НО НЕ ПЕРЕГРЕЙТЕ",floor(s.drill*100).."%",grid and f*V(7.7,4,54) or f*V(0,4,55),s.drill
        elseif s.stage=="vault" then return "ЗАБЕРИТЕ СУМКИ",(s.mine or 0)>=Heist.CARRY and (s.mate and "БОЛЬШЕ НЕ УНЕСТИ, ПРИКРОЙТЕ НАПАРНИКА" or "БОЛЬШЕ НЕ УНЕСТИ, УХОДИТЕ") or "ВОЙДИТЕ В ХРАНИЛИЩЕ, ОСТАЛОСЬ:",(s.mine or 0)<Heist.CARRY and tostring(s.left) or nil,f*V(0,3,66)
        elseif s.stage=="run" then
            local h=Heist.HIDE[s.hide or 1] local at=world(h[1]) local d=(V(at.X,pos.Y,at.Z)-pos).Magnitude
            if s.home then return "ЖДИТЕ НАПАРНИКА","СУМКИ НА МЕСТЕ",nil,nil end
            return "НА МЕСТО ВСТРЕЧИ",d<26 and "ПОЛИЦИИ НЕ ДОЛЖНО БЫТЬ РЯДОМ" or h[2],floor(d*.28).." м",at end
    end
    local nav
    local function navigate()
        local L=G.life if not L then return end
        local s=K.state local want
        if s.stage=="ride" then want={kind="heist",icon="◆",name="TIDE BANK",desc="Вход с Шестой авеню",p=f*V(0,0,-6)} elseif s.stage=="run" then local h=Heist.HIDE[s.hide or 1] want={kind="heist",icon="◆",name="МЕСТО ВСТРЕЧИ",desc="Фургон Тени. Без полиции на хвосте",p=world(h[1])} end
        if want then if not nav or nav.name~=want.name then nav=want L.go(nav,true) end
        elseif nav then if L.nav==nav then L.go(nil) end nav=nil end
    end
    -- sparks and glow at the lock while the drill is burning, seen by both
    local fire
    local function flame(on)
        if on and not fire then
            fire=Instance.new("Part") fire.Anchored=true fire.CanCollide=false fire.CanQuery=false fire.CanTouch=false fire.Transparency=1 fire.Size=V(.2,.2,.2) fire.CFrame=f*C(0,5.6,55.7) fire.Parent=workspace
            local e=Instance.new("ParticleEmitter") e.Texture="rbxasset://textures/particles/sparkles_main.dds" e.Rate=(G.quality or 1)>1 and 70 or 25 e.Lifetime=NumberRange.new(.2,.6) e.Speed=NumberRange.new(9,22) e.SpreadAngle=V2(55,55) e.EmissionDirection=Enum.NormalId.Front e.Acceleration=V(0,-40,0) e.Size=NumberSequence.new(.22,0) e.Color=ColorSequence.new(Color3.fromRGB(255,226,160),Color3.fromRGB(255,110,40)) e.LightEmission=1 e.Parent=fire
            local l=Instance.new("PointLight") l.Color=Color3.fromRGB(255,170,80) l.Range=18 l.Brightness=3 l.Parent=fire
            local s=Instance.new("Sound") s.SoundId="rbxassetid://133850299035625" s.Looped=true s.Volume=.7 s.PlaybackSpeed=.62 s.RollOffMaxDistance=150 s.Parent=fire s:Play()
        elseif not on and fire then fire:Destroy() fire=nil end
        if fire then local l=fire:FindFirstChildOfClass("PointLight") l.Brightness=2.2+math.random()*2.4 end
    end
    local van,seenText
    function K.tick(dt,here)
        local raw=player:GetAttribute("Heist")
        if raw~=seenText then
            seenText=raw local ok,q=pcall(function() return raw and http:JSONDecode(raw) or {} end) local old=K.state K.state=ok and type(q)=="table" and q or {}
            navigate()
            local s=K.state
            if shop and (s.stage~=old.stage or s.mate~=old.mate or http:JSONEncode(s.gear or {})~=http:JSONEncode(old.gear or {})) then if s.stage and s.stage~="lobby" then close(shop) else market() end end
        end
        if note.Visible and os.clock()>noteTill then note.Visible=false end
        if K.game then K.game.tick(dt) end
        if (shop or K.game) and (not street.on or player:GetAttribute("OnFoot")~=true) then K.close() end
        flame(K.state.stage=="work" and K.state.hot~=nil)
        -- the seller's van, and the one at the meeting place
        local at=K.state.stage=="run" and world(Heist.HIDE[K.state.hide or 1][1]) or world(Heist.MARKET)+V(9.5,0,-3)
        local near=here and (here.x-at.X)^2+(here.z-at.Z)^2<360^2
        if near and not van and G.trafficModel3 and (G.trafficReady==nil or G.trafficReady()) and os.clock()>(K.vanAt or 0) then K.vanAt=os.clock()+2 local ok,m=pcall(G.trafficModel3,"sprinter_t3",0x17191D) if ok and m then van=m van.Name="ShadowVan" van.Parent=c.parent end
        elseif not near and van then van:Destroy() van=nil end
        if van and K.vanSpot~=at then K.vanSpot=at van:PivotTo(C(at+V(0,.06,0))*A(0,K.state.stage=="run" and .35 or 0,0)) end
        if not van then K.vanSpot=nil end
        -- R91: the open case behind the van, the minigun lies in it
        if near and K.state.stage~="run" and not K.crate and G.perks and G.perks.crate then K.crate=G.perks.crate(C(world(Heist.MARKET)+V(9.5,0,9.4))) elseif (not near or K.state.stage=="run") and K.crate then K.crate:Destroy() K.crate=nil end
        -- presses belong to those who are in it
        local root=workspace:FindFirstChild("NYDHeist")
        if root and os.clock()>(K.promptAt or 0) then K.promptAt=os.clock()+.4
            local s=K.state for _,q in ipairs(root:GetChildren()) do local p=q:FindFirstChildOfClass("ProximityPrompt") if p then
                local on=q.Name=="Market" or q.Name=="Minigun" or q.Name=="Enter" and s.stage=="ride" or q.Name=="Hack" and (s.stage=="work" and Heist.next(s.hack or 0,s.drill or 0) or not s.stage) or q.Name=="Drill" and s.stage=="work" and not Heist.next(s.hack or 0,s.drill or 0)
                on=on and not K.game and not shop if p.Enabled~=(on and true or false) then p.Enabled=on and true or false end end end end
    end
    return K
end
return Heist
