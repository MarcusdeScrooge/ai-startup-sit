-- R52 (Claude): city life, server side. Stolen cars (new plates, fence, papers), street races, speed cameras, drift zones,
-- parachute jumps and fishing. The server decides about money; the client reports and shows (module Life).
local Hustle={}
local RACE_PRIZE={{4000,1500,600},{5500,2000,800},{9000,3500,1500},{7000,2500,1000}}
local FISH={ -- name, weight of the chance, $ from, $ to, kg from, kg to
    -- R55: a catch took nine seconds and brought $376 on average, $150 000 an hour for standing still; now about $110
    {"СТАРЫЙ БОТИНОК",9,2,6,0,0},{"БЫЧОК",20,20,45,1,4},{"КАМБАЛА",18,35,75,4,14},{"СКУМБРИЯ",16,45,85,3,9},
    {"ПОЛОСАТЫЙ ОКУНЬ",14,80,160,20,120},{"ЛУФАРЬ",10,90,180,20,70},{"УГОРЬ",6,120,220,10,40},{"НОМЕР ОТ УГНАННОЙ МАШИНЫ",4,130,260,0,0},
    {"АТЛАНТИЧЕСКИЙ ОСЁТР",2.2,500,1000,300,900},{"ЧЕМОДАН С ДЕНЬГАМИ",.8,1500,3000,0,0},
}
function Hustle.start(c)
    local Players=game:GetService("Players")
    local R,Life,Motors,Economy=c.R,c.Life,c.Motors,c.Economy
    local spots=Life.spots(R)
    local career=c.career or {event=function() end,fade=function(_,_,sum) return sum end} -- R55: reputation, stories, tasks
    local byId={} for _,s in ipairs(spots) do byId[s.id]=s end
    local net=Instance.new("RemoteEvent") net.Name="LifeNet" net.Parent=c.store
    local hot,racing,fishing,jump,busy={},{},{},{},{}
    local jobs,jobCooldown,jobSequence={},{},0
    local jobStops={taxi={},parcel={}} for _,s in ipairs(spots) do local list=jobStops[s.kind] if list then list[#list+1]=s end end
    local jobCars={} for _,m in ipairs(Motors) do if m.id and not m.hidden and not m.street then jobCars[m.id]=m end end
    local sold={} -- recent sales per model: the fence pays less for the tenth identical car
    local rnd=Random.new()
    local function say(p,text,cash) net:FireClient(p,"say",text,cash) end
    local function where(p)
        if p:GetAttribute("OnFoot") then local r=c.rootOf(p) return r and r.Position end
        return c.carAt[p]
    end
    local function near(p,s,reach)
        local at=where(p)
        return at~=nil and s~=nil and (at.X-s.p.X)^2+(at.Z-s.p.Z)^2<(reach or 40)^2
    end
    local function saved(p)
        local pr=c.profile[p]
        if not pr then return end
        pr.life=type(pr.life)=="table" and pr.life or {}
        for _,k in ipairs({"radar","drift","race","jump"}) do pr.life[k]=type(pr.life[k])=="table" and pr.life[k] or {} end
        return pr.life
    end
    local function keep(p) c.touch(p) net:FireClient(p,"saved",saved(p)) end
    -- ===== stolen cars =====
    local orders={}
    local function deal()
        local list={} for i,m in ipairs(Motors) do if m.steal then list[#list+1]=i end end
        orders={}
        for _=1,3 do if #list>0 then orders[#orders+1]=table.remove(list,rnd:NextInteger(1,#list)) end end
        workspace:SetAttribute("NYDOrders",table.concat(orders,","))
    end
    deal()
    local function condition(p)
        local d,sum=c.damageAt[p] or 0,0
        for _=1,6 do sum+=(d%4)/3 d=math.floor(d/4) end
        return 1-.55*math.clamp(sum/6*1.7,0,1)
    end
    local function price(p)
        local h=hot[p]
        if not h then return 0 end
        local k=Life.value(Motors[h.i])*condition(p)*(h.clean and 1 or .5)*.82^(sold[h.i] or 0)
        if table.find(orders,h.i) then k*=1.6 end
        return math.floor(k/50+.5)*50
    end
    local function push(p)
        local h=hot[p] p:SetAttribute("HotTag",h and h.plate or nil) -- R147: the plate on the stolen car itself
        if not h then net:FireClient(p,"hot",nil) return end
        net:FireClient(p,"hot",{i=h.i,plate=h.plate,clean=h.clean,price=price(p),order=table.find(orders,h.i)~=nil})
    end
    local still=setmetatable({},{__mode="k"}) -- when somebody last took a car without a sound
    function Hustle.stolen(p,i,how)
        local m=type(i)=="number" and Motors[i]
        if not m or m.auctionOnly then return end
        hot[p]={i=i,t=os.clock(),at=c.carAt[p],from=c.carAt[p],far=0,quiet=os.clock(),plate=string.format("%s%s%s %04d",
            string.char(rnd:NextInteger(65,90)),string.char(rnd:NextInteger(65,90)),string.char(rnd:NextInteger(65,90)),rnd:NextInteger(0,9999))}
        -- the owner calls the police: a dear car brings two stars. A lock picked quietly calls nobody (R83)
        if how=="quiet" and os.clock()-(still[p] or -99)>8 then still[p]=os.clock()
        else c.setStars(p,math.max(c.stars(p),Life.value(m)>7000 and 2 or 1)) end
        push(p)
    end
    function Hustle.isHot(p) return hot[p]~=nil end
    function Hustle.model(p) local h=hot[p] return h and Motors[h.i] and Motors[h.i].id end
    function Hustle.scrap(p) local h=hot[p] if not h then return end local sum=price(p) hot[p]=nil push(p) return sum,h.i end -- R156: under the press of WILLETS POINT
    function Hustle.drop(p) if hot[p] then hot[p]=nil push(p) end end
    local ops={}
    -- R64: optional taxi and parcel jobs share ONE offer, route, cooldown and settlement per player.
    -- Car poses remain a client-simulated cosmetic relay; we check plausibility on the existing
    -- accepted stream, not on coordinates or reward supplied to the job remote.
    local function jobEligible(p)
        local pr=c.profile[p]
        local id=p:GetAttribute("NYDOwnDriving") local m=jobCars[id]
        local root,h=c.rootOf(p)
        return pr and not pr.readOnly and not p:GetAttribute("WalletTemporary") and m
            and ((m.price or 0)==0 or pr.owned and pr.owned[id]==true) and root and h and h.Health>0
            and not p:GetAttribute("OnFoot")
            and not p:GetAttribute("NoCar") and not p:GetAttribute("InApartment") and not p:GetAttribute("InParking")
            and not p:GetAttribute("Studio") and not p:GetAttribute("InStore") and (p:GetAttribute("ShopVisit") or 0)==0
            and (p:GetAttribute("CarHealth") or 100)>0
            and c.stars(p)==0 and not hot[p] and not racing[p]
    end
    local function jobNear(p,s,r)
        local a=c.carAt[p]
        return a and s and math.abs(a.Y-s.p.Y)<10 and (a.X-s.p.X)^2+(a.Z-s.p.Z)^2<(r or 24)^2
    end
    local function jobFresh(p,t) return c.carAt[p] and c.carStamp and c.carStamp[p] and t-c.carStamp[p]<2.5 end
    local function jobSend(p,j,msg,paid)
        net:FireClient(p,"cityJob",j and {id=j.id,kind=j.kind,phase=j.phase,pick=j.pick.id,drop=j.drop.id,fare=j.fare,bonus=j.bonus},msg,paid)
    end
    local function jobEnd(p,msg,paid)
        if not jobs[p] then return end
        jobs[p]=nil jobCooldown[p]=os.clock()+(paid and 12 or 4)
        jobSend(p,nil,msg,paid)
    end
    local function jobStill(j,t)
        return not j.offSince and j.stopAt and t-j.stopAt>=.65 and j.samples>=3 and t-j.at<1.6
    end
    local function onRoad(pos)
        local e,d,u=R.near(pos.X,pos.Z)
        return e and d<=e.curb+12 and math.abs(pos.Y-e.a.y-e.grade*u)<14
    end
    function Hustle.jobPose(p,pos,t)
        local j=jobs[p] if not j then return end -- O(1), no work for other drivers
        if not jobEligible(p) then jobEnd(p,"ЗАКАЗ ОТМЕНЕН") return end
        local dt=t-j.at
        if dt<.07 then return end
        local delta=pos-j.last local distance=Vector3.new(delta.X,0,delta.Z).Magnitude
        -- Gaps in the relay do not count as distance, and a teleport cannot earn a ride.
        -- Allow realistic high-speed driving and packet jitter, but never a discontinuous jump.
        if distance>math.max(22,345*dt+8) or math.abs(delta.Y)>math.max(16,100*dt+8) or dt>2.5 and distance>140 then
            jobEnd(p,"ЗАКАЗ ОТМЕНЕН: ПОТЕРЯНА СВЯЗЬ С МАШИНОЙ") return
        end
        if j.phase=="offer" and not jobNear(p,j.pick,120) then jobEnd(p,"ЗАКАЗ ОТПУЩЕН  •  БЕЗ ШТРАФА") return end
        -- A trip across a building or water is not accepted. Brief curb/lag excursions are free,
        -- but only distance sampled in the existing road corridor counts toward the fare.
        local on=onRoad(pos) and (distance<8 or onRoad(j.last:Lerp(pos,.5)))
        if not on then
            j.offSince=j.offSince or t
            if t-j.offSince>4 then jobEnd(p,"ЗАКАЗ НЕ ПОДТВЕРЖДЕН: ВНЕ ДОРОГИ") return end
        else
            if j.phase=="ride" and dt<=2.5 and not j.offSince then
                j.travel+=distance
                -- A parcel's small OPTIONAL bonus follows the same validated road samples.
                -- Accumulated distance avoids punishing a single jittery frame or stopping at a light.
                if j.kind=="parcel" and distance/dt<=130 and math.abs(delta.Y)<=6 then j.gentle+=distance end
            end
            j.offSince=nil
        end
        if on and dt<=1.2 and distance/dt<10 and math.abs(delta.Y)<2.5 then
            j.stopAt=j.stopAt or j.at
        else j.stopAt=nil end
        if j.kind=="parcel" and j.health and (p:GetAttribute("CarHealth") or 100)<j.health-2 then j.rough=true end
        j.last=pos j.at=t j.samples+=1
    end
    local function jobOffer(p,id,kind)
        if type(id)~="string" or #id>20 then return end
        local pick=byId[id]
        -- The stop, not the remote caller, determines whether this is a passenger or parcel.
        if not pick or pick.kind~=kind or not jobStops[pick.kind] then return end
        if jobs[p] then
            if jobs[p].kind==pick.kind then jobSend(p,jobs[p]) else say(p,"СНАЧАЛА ЗАВЕРШИТЕ ИЛИ ОТМЕНИТЕ ТЕКУЩИЙ ЗАКАЗ") end
            return
        end
        local t=os.clock() if t<(jobCooldown[p] or 0) then say(p,"НОВЫЙ ЗАКАЗ ЧЕРЕЗ НЕСКОЛЬКО СЕКУНД") return end
        if not jobEligible(p) then say(p,"ПОДРАБОТКИ ДОСТУПНЫ БЕЗ РОЗЫСКА, НА СВОЕЙ МАШИНЕ И С ДОСТУПНЫМ КОШЕЛЬКОМ") return end
        if not jobNear(p,pick) or not jobFresh(p,t) then return end
        local options={}
        for _,s in ipairs(jobStops[pick.kind]) do
            local d=(s.p-pick.p).Magnitude
            if s~=pick and d>=630 and d<=2850 then options[#options+1]={s=s,d=d} end
        end
        if #options==0 then return end
        local q=options[rnd:NextInteger(1,#options)]
        -- Distance between real stops fixes the price. Detours and high speeds do not increase it.
        local parcel=pick.kind=="parcel"
        local fare=math.floor(((parcel and 325 or 450)+q.d*(parcel and .48 or .55))/25+.5)*25
        local bonus=parcel and math.clamp(math.floor(fare*.10/25+.5)*25,75,175) or 0
        jobSequence+=1
        local j={id=jobSequence,kind=pick.kind,phase="offer",pick=pick,drop=q.s,distance=q.d,fare=fare,bonus=bonus,at=t,last=c.carAt[p],samples=0,travel=0,gentle=0}
        jobs[p]=j jobSend(p,j)
    end
    local function jobAccept(p,id,kind)
        local j=jobs[p] local t=os.clock()
        if not j or j.kind~=kind or j.id~=id or j.phase~="offer" then return end
        if not jobEligible(p) then jobEnd(p,"ЗАКАЗ ОТМЕНЕН") return end
        if not jobNear(p,j.pick) or not jobFresh(p,t) or not jobStill(j,t) then say(p,"ОСТАНОВИТЕСЬ У ТОЧКИ ПОЛУЧЕНИЯ") return end
        j.phase="ride" j.started=t j.travel=0 j.samples=0 j.last=c.carAt[p] j.at=t j.stopAt=nil
        j.gentle=0 j.health=p:GetAttribute("CarHealth") or 100 j.rough=false
        jobSend(p,j,(j.kind=="parcel" and "ЗАКАЗ В МАШИНЕ  •  " or "ПАССАЖИР С ВАМИ  •  ")..j.drop.name)
    end
    local function jobCancel(p,id,kind)
        local j=jobs[p] if j and j.kind==kind and j.id==id then jobEnd(p,"ЗАКАЗ ОТМЕНЁН  •  БЕЗ ШТРАФА") end
    end
    local function jobFinish(p,id,kind)
        local j=jobs[p] local t=os.clock()
        if not j or j.kind~=kind or j.id~=id or j.phase~="ride" then return end
        if not jobEligible(p) then jobEnd(p,"ЗАКАЗ ОТМЕНЕН  •  БЕЗ ОПЛАТЫ") return end
        if not jobNear(p,j.drop) or not jobFresh(p,t) or not jobStill(j,t) then say(p,"ОСТАНОВИТЕСЬ У МЕСТА НАЗНАЧЕНИЯ") return end
        if t-j.started<math.max(8,j.distance/115) or j.travel<j.distance*.83 then
            jobEnd(p,"ЗАКАЗ НЕ ПОДТВЕРЖДЕН  •  БЕЗ ОПЛАТЫ") return
        end
        -- Consume the ticket BEFORE wallet/XP work: duplicates and re-entrant messages cannot pay again.
        local bonus=j.kind=="parcel" and not j.rough and j.gentle>=j.travel*.78 and j.gentle>=j.distance*.83 and j.bonus or 0
        local fare=j.fare+bonus jobs[p]=nil jobCooldown[p]=t+12
        if Economy.add(p,fare,j.kind)~=false then
            career.event(p,j.kind,j.drop.id,fare)
            local msg=j.kind=="parcel" and "ЗАКАЗ ДОСТАВЛЕН" or "ПОЕЗДКА ЗАВЕРШЕНА"
            if bonus>0 then msg..="  •  БОНУС ЗА АККУРАТНОСТЬ $"..bonus end
            jobSend(p,nil,msg,fare)
        else jobSend(p,nil,"КОШЕЛЁК НЕДОСТУПЕН") end
    end
    -- No parallel offer/route/settlement state. The original taxi verbs also keep its
    -- existing client and engine guard contract intact; mismatched delivery IDs do nothing.
    for _,kind in ipairs({"taxi","parcel"}) do
        ops[kind.."Offer"]=function(p,id) jobOffer(p,id,kind) end
        ops[kind.."Accept"]=function(p,id) jobAccept(p,id,kind) end
        ops[kind.."Cancel"]=function(p,id) jobCancel(p,id,kind) end
        ops[kind.."Finish"]=function(p,id) jobFinish(p,id,kind) end
    end
    function ops.ditch(p) Hustle.drop(p) end
    function ops.plates(p,id)
        local h,s=hot[p],byId[id]
        if not h or h.clean or not s or s.kind~="shop" or not near(p,s) then return end
        -- R55: while the police see the car the door stays shut; when they have lost it, new plates end the search
        local searched=c.stars(p)>0
        if searched and not c.hidden(p) then say(p,"МАСТЕР НЕ ОТКРОЕТ, ПОКА ПОЛИЦИЯ ВАС ВИДИТ") return end
        if not Economy.spend(p,Life.PLATES,"plates") then say(p,"НУЖНО $"..Life.PLATES) return end
        h.clean=true
        h.plate=string.format("%s%s%s %04d",string.char(rnd:NextInteger(65,90)),string.char(rnd:NextInteger(65,90)),string.char(rnd:NextInteger(65,90)),rnd:NextInteger(0,9999))
        if searched then c.setStars(p,0) end
        net:FireClient(p,"plates",h.plate) push(p)
    end
    function ops.respray(p,id)
        local s=byId[id]
        if not s or s.kind~="shop" or not near(p,s) or c.stars(p)<1 or p:GetAttribute("OnFoot") then return end
        local model=hot[p] and Motors[hot[p].i] or jobCars[p:GetAttribute("NYDOwnDriving")]
        if model and model.fixedLivery then say(p,"ЗАВОДСКАЯ ЛИВРЕЯ  •  ПЕРЕКРАСКА НЕДОСТУПНА") return end
        if not c.hidden(p) then say(p,"МАСТЕР НЕ ОТКРОЕТ, ПОКА ПОЛИЦИЯ ВАС ВИДИТ") return end
        if not Economy.spend(p,Life.RESPRAY,"respray") then say(p,"НУЖНО $"..Life.RESPRAY) return end
        c.setStars(p,0)
        net:FireClient(p,"respray")
    end
    function ops.sell(p,id)
        local h,s=hot[p],byId[id]
        if not h or not s or s.kind~="fence" or not near(p,s) or busy[p] then return end
        if c.stars(p)>0 then say(p,"С ХВОСТОМ НЕ ПРИНИМАЮТ  •  СНАЧАЛА ОТОРВИТЕСЬ") return end
        if os.clock()-h.t<20 or h.far<500 then say(p,"СКУПЩИК: СЛИШКОМ БЛИЗКО К МЕСТУ УГОНА, ПОКАТАЙТЕСЬ") return end
        local sum=price(p)
        busy[p]=true
        sold[h.i]=(sold[h.i] or 0)+1
        task.delay(600,function() sold[h.i]=math.max(0,(sold[h.i] or 1)-1) end)
        Economy.add(p,sum,"fence") career.event(p,"fence",h.i,sum)
        hot[p]=nil
        net:FireClient(p,"sold",sum,h.i) push(p)
        task.delay(2,function() busy[p]=nil end)
        local index=table.find(orders,h.i)
        if index then task.delay(1,deal) end
    end
    task.spawn(function()
        while true do
            task.wait(1)
            for p,j in pairs(jobs) do
                if not p.Parent then jobs[p]=nil
                elseif not jobEligible(p) then jobEnd(p,"ЗАКАЗ ОТМЕНЕН  •  БЕЗ ШТРАФА") end
            end
            for p,h in pairs(hot) do
                if not p.Parent then hot[p]=nil
                else
                    local at=c.carAt[p]
                    if at and h.at then
                        local step=(at-h.at).Magnitude
                        if step<420 then h.far+=step end
                    end
                    h.at=at or h.at
                    if c.stars(p)>0 then h.quiet=os.clock() end
                    -- old plates: sooner or later a patrol recognises the car
                    if not h.clean and not p:GetAttribute("OnFoot") and c.stars(p)==0 and os.clock()-h.quiet>38 and rnd:NextNumber()<.05 then
                        c.setStars(p,1) say(p,"ПАТРУЛЬ УЗНАЛ НОМЕРА УГНАННОЙ МАШИНЫ")
                    end
                    if os.clock()-(h.pushed or 0)>4 then h.pushed=os.clock() push(p) end
                end
            end
        end
    end)
    task.spawn(function() while true do task.wait(540) deal() end end)
    -- ===== races =====
    function ops.race(p,id)
        local s=byId[id]
        if not s or s.kind~="race" or not near(p,s,60) or p:GetAttribute("OnFoot") then return end
        if c.stars(p)>0 then say(p,"СНАЧАЛА ОТОРВИТЕСЬ ОТ ПОЛИЦИИ") return end
        if racing[p] and os.clock()-racing[p].t<8 then return end
        if not Economy.spend(p,Life.ENTRY,"race") then say(p,"ВЗНОС $"..Life.ENTRY) return end
        racing[p]={id=id,t=os.clock()}
        net:FireClient(p,"race",id)
    end
    function ops.finish(p,id,place,time)
        local run,s=racing[p],byId[id]
        if not run or run.id~=id or not s or type(place)~="number" or place~=place or type(time)~="number" then return end
        racing[p]=nil
        place=math.clamp(math.floor(place),1,4)
        local track=Life.tracks[s.track]
        if os.clock()-run.t<track.length*track.laps/330 then return end
        local pay=(RACE_PRIZE[s.track] or RACE_PRIZE[1])[place] or 0
        pay=career.fade(p,id,pay)
        if pay>0 then Economy.add(p,pay,"race") end
        local life=saved(p)
        if life then
            local old=life.race[id]
            local stars=place<=3 and 4-place or 0
            if stars>(old or 0) then life.race[id]=stars end
            -- R55: his form: every win after the first in a row makes the next race a little harder, two races in a row without
            -- a win make it a little easier
            local f=type(life.form)=="table" and life.form or {}
            local n,run=tonumber(f.n) or 0,tonumber(f.run) or 0
            if place==1 then run=math.max(run,0)+1 if run>=2 then n+=1 end
            else run=math.min(run,0)-1 if run<=-2 then n-=1 run=0 end end
            life.form={n=math.clamp(n,-3,3),run=math.clamp(run,-2,9)}
            keep(p)
        end
        net:FireClient(p,"raced",place,pay)
        career.event(p,"race",id,place)
    end
    -- ===== speed cameras and drift zones: paid when the result earns a new star =====
    local function stars3(p,kind,id,value,steps,pays)
        local life=saved(p)
        if not life then return end
        local n=0 for i=1,3 do if value>=steps[i] then n=i end end
        local old=life[kind][id] or 0
        if n>0 then career.event(p,kind,id,n,value) end
        if n>old then
            local sum=0 for i=old+1,n do sum+=pays[i] end
            life[kind][id]=n
            Economy.add(p,sum,kind) keep(p)
            net:FireClient(p,"star",kind,id,n,sum) career.event(p,"star",id,n-old)
        end
    end
    function ops.radar(p,id,speed)
        local s=byId[id]
        if not s or s.kind~="radar" or type(speed)~="number" or speed~=speed or speed>345 or not near(p,s,170) or p:GetAttribute("OnFoot") then return end
        stars3(p,"radar",id,speed,Life.SPEED,{500,1200,2500})
    end
    function ops.drift(p,id,points)
        local s=byId[id]
        if not s or s.kind~="drift" or type(points)~="number" or points~=points or points>20000 or not near(p,s,320) or p:GetAttribute("OnFoot") then return end
        stars3(p,"drift",id,points,Life.DRIFT,{600,1400,3000})
    end
    -- ===== parachute =====
    function Hustle.jumped(p,id) jump[p]={id=id,t=os.clock()} end
    function ops.landed(p,id)
        local j,s=jump[p],byId[id]
        local r=c.rootOf(p)
        if not j or j.id~=id or not s or not r or os.clock()-j.t<6 then return end
        jump[p]=nil
        local d=((r.Position.X-s.target.X)^2+(r.Position.Z-s.target.Z)^2)^.5
        local n=d<9 and 3 or d<20 and 2 or d<46 and 1 or 0
        if n==0 then say(p,"МИМО ЦЕЛИ  •  "..math.floor(d*.28).." М") return end
        local pay=({700,1600,3000})[n]
        local life=saved(p)
        if life and life.jumpAt and os.time()-life.jumpAt<90 then pay=math.floor(pay*.3) end
        pay=career.fade(p,id,pay)
        if life then life.jumpAt=os.time() life.jump[id]=math.max(life.jump[id] or 0,n) end
        Economy.add(p,pay,"jump") keep(p)
        say(p,({"В КРУГЕ!","ПОЧТИ В ЦЕНТР!","ТОЧНО В ЦЕНТР!"})[n],pay)
        career.event(p,"jump",id,n)
    end
    -- ===== fishing: the server chooses the moment of the bite and the catch =====
    function ops.cast(p,id)
        local s=byId[id]
        if not s or s.kind~="fish" or not near(p,s,46) or not p:GetAttribute("OnFoot") then return end
        local f=fishing[p]
        if f and os.clock()<f.free then return end
        local now=os.clock()
        f={id=id,bite=now+rnd:NextNumber(3,8),free=now+2}
        fishing[p]=f
        task.delay(f.bite-now,function() if fishing[p]==f and p.Parent then f.on=os.clock() net:FireClient(p,"bite") end end)
    end
    function ops.hook(p)
        local f=fishing[p]
        fishing[p]=nil
        if not f then return end
        if not f.on then net:FireClient(p,"catch",nil,"РАНО! НАДО ЖДАТЬ ПОКЛЁВКИ") return end
        if os.clock()-f.on>1.9 then net:FireClient(p,"catch",nil,"СОРВАЛАСЬ!") return end
        local total=0 for _,x in ipairs(FISH) do total+=x[2] end
        local roll=rnd:NextNumber()*total
        for _,x in ipairs(FISH) do
            roll-=x[2]
            if roll<=0 then
                local k=rnd:NextNumber()
                local pay=math.floor(x[3]+(x[4]-x[3])*k)
                Economy.add(p,pay,"fishing") career.event(p,"fish",x[1])
                net:FireClient(p,"catch",x[1],x[6]>0 and string.format("%.1f КГ",(x[5]+(x[6]-x[5])*k)/10) or nil,pay)
                return
            end
        end
    end
    function ops.reel(p) fishing[p]=nil end
    function ops.hello(p) net:FireClient(p,"saved",saved(p) or {}) push(p) if jobs[p] then jobSend(p,jobs[p]) end end
    local calls={}
    net.OnServerEvent:Connect(function(p,op,a,b,d)
        local w=calls[p]
        local t=os.clock()
        if not w or t-w.t>1 then w={t=t,n=0} calls[p]=w end
        w.n+=1
        if w.n>12 or type(op)~="string" or not c.profile[p] then return end
        if ops[op] then ops[op](p,a,b,d) end
    end)
    local function gone(p) for _,t in ipairs({hot,racing,fishing,jump,busy,calls,jobs,jobCooldown}) do t[p]=nil end end
    Players.PlayerRemoving:Connect(gone)
    -- ===== solid things in the world: lifts to the jump platforms =====
    local model=Instance.new("Model") model.Name="NYDLifeSolid" model.Parent=workspace
    local M=Enum.Material
    local function part(cf,size,color,mat,ghost)
        local q=Instance.new("Part")
        q.Anchored=true q.CanTouch=false q.TopSurface=Enum.SurfaceType.Smooth q.BottomSurface=Enum.SurfaceType.Smooth
        q.Size=size q.CFrame=cf q.Color=Color3.fromHex(color) q.Material=mat or M.Metal
        if ghost then q.CanCollide=false q.CanQuery=false end
        q.Parent=model
        return q
    end
    local function text(q,face,msg,color)
        local g=Instance.new("SurfaceGui") g.Face=face g.LightInfluence=0 g.Brightness=2 g.SizingMode=Enum.SurfaceGuiSizingMode.PixelsPerStud g.PixelsPerStud=40
        local t=Instance.new("TextLabel") t.Size=UDim2.fromScale(1,1) t.BackgroundTransparency=1 t.TextScaled=true t.Font=Enum.Font.GothamBlack
        t.Text=msg t.TextColor3=Color3.fromHex(color) t.Parent=g g.Parent=q
    end
    local function prompt(q,action,object,hold)
        local pr=Instance.new("ProximityPrompt") pr.ActionText=action pr.ObjectText=object pr.HoldDuration=hold or .3
        pr.Style=Enum.ProximityPromptStyle.Custom pr.MaxActivationDistance=7 pr.RequiresLineOfSight=false pr.Parent=q
        return pr
    end
    for _,s in ipairs(spots) do
        if s.kind=="jump" then
            local d=s.door
            part(d*CFrame.new(0,5.2,.1),Vector3.new(8.6,10.6,.5),"1c222b")
            local door=part(d*CFrame.new(0,4.8,-.25),Vector3.new(6.4,9.4,.3),"9fb4c4",M.DiamondPlate)
            text(part(d*CFrame.new(0,11.4,-.4),Vector3.new(13,2,.4),"12161d",M.Metal,true),Enum.NormalId.Front,"ПРЫЖОК С ПАРАШЮТОМ","7fe3ff")
            local top=s.platform
            part(top*CFrame.new(0,-.5,0),Vector3.new(26,1,22),"6b737d",M.DiamondPlate)
            for _,x in ipairs({-13,13}) do part(top*CFrame.new(x,2,0),Vector3.new(.4,4,22),"ffb238") end
            part(top*CFrame.new(0,2,11),Vector3.new(26,4,.4),"ffb238")
            -- a short board out over the street: this is where one jumps
            part(top*CFrame.new(0,-.4,-15),Vector3.new(7,.8,9),"ff7a2e",M.DiamondPlate)
            for _,x in ipairs({-12,12}) do
                local lamp=part(top*CFrame.new(x,4.6,-9),Vector3.new(1.2,1.2,1.2),"fff2d0",M.Neon,true)
                local l=Instance.new("PointLight") l.Range=26 l.Brightness=1.6 l.Color=Color3.fromRGB(255,236,200) l.Parent=lamp
            end
            local back=part(top*CFrame.new(-9,4,10.4),Vector3.new(6,8,.4),"9fb4c4",M.DiamondPlate)
            text(part(top*CFrame.new(3,6,10.5),Vector3.new(16,3,.3),"12161d",M.Metal,true),Enum.NormalId.Front,"ПРЫГАЙТЕ С ОРАНЖЕВОЙ ДОСКИ","ffd08a")
            local up=prompt(door,"Подняться наверх",s.name)
            up.Triggered:Connect(function(p)
                local r=c.rootOf(p)
                if not p:GetAttribute("OnFoot") or not r or (r.Position-door.Position).Magnitude>16 then return end
                if c.stars(p)>0 then say(p,"СНАЧАЛА ОТОРВИТЕСЬ ОТ ПОЛИЦИИ") return end
                r.AssemblyLinearVelocity=Vector3.zero
                r.CFrame=top*CFrame.new(0,3.5,6)
                Hustle.jumped(p,s.id)
                net:FireClient(p,"jump",s.id)
            end)
            local down=prompt(back,"Спуститься",s.name)
            down.Triggered:Connect(function(p)
                local r=c.rootOf(p)
                if not r or (r.Position-back.Position).Magnitude>16 then return end
                r.AssemblyLinearVelocity=Vector3.zero r.CFrame=d*CFrame.new(0,3.5,-5)
            end)
        end
    end
    return Hustle
end
return Hustle
