-- R90. Cars from hand to hand. A player puts a car of his garage up for sale on the site of UNCLE MO, asks his own price and goes on
-- playing: the car stands on the yard for everybody, on every server, until somebody buys it. The people of the city sell and buy too,
-- so the yard is never empty and an honest price always finds somebody.
-- Safety: the sold car leaves the wallet and becomes a line in pr.life.market in the same save. The shared shelf (MemoryStore) only holds
-- the offer; if it loses one, the seller gets the car back. A sale is claimed by one atomic update, the money is paid by the seller's own
-- server when it sees the claim. Nothing is ever paid twice: line and money change in one save.
local Market={}
local Tags=require(script.Parent:WaitForChild("Tags"))
local V,C,A=Vector3.new,CFrame.new,CFrame.Angles
local floor,min,max,clamp,abs=math.floor,math.min,math.max,math.clamp,math.abs
Market.MAX=3 Market.DAYS=30 Market.FEE=.05
Market.LEAST,Market.MOST=1000,100000000 -- R147: any price one likes; before, from a fifth to 85 % of what the car is worth
Market.STANDS=6
function Market.round(n) return floor(n/100+.5)*100 end
-- what a car with its upgrades is worth: the price of the showroom and half of what the upgrades cost
function Market.worth(m,mods,Works)
    local sum=(m.price or 0)+(type(mods)=="table" and Tags.worth(mods.tag) or 0)
    -- R148: a car that is finished all round is worth more than the sum of its parts
    if Works and type(mods)=="table" then local style=Market.style(mods) for slot,opt in pairs(mods) do local ok,p=pcall(Works.price,m,slot,opt) if ok and type(p)=="number" then sum+=p*style.parts end end sum+=(m.price or 0)*style.car end
    return sum
end
Market.LOOKS={"finish","hood","boot","trim","chrome","glass","light","rims","cal","low","size","wing","neon","upholstery","cabintrim"}
Market.STYLE={{n=0,name="",parts=.5,car=0},{n=4,name="КАСТОМ",parts=.8,car=.05},{n=7,name="ШОУ-КАР",parts=1.1,car=.14},{n=10,name="ЛЕГЕНДА ДВОРА",parts=1.35,car=.25}}
function Market.style(mods) local n=0 for _,s in ipairs(Market.LOOKS) do if type(mods[s])=="number" and mods[s]>1 then n+=1 end end local q=Market.STYLE[1] for _,s in ipairs(Market.STYLE) do if n>=s.n then q=s end end return q,n end
function Market.limits() return Market.LEAST,Market.MOST end
-- how likely somebody of the city buys within a minute at this price; nobody pays more than three fifths
function Market.chance(price,worth)
    local r=price/max(1,worth)
    return r<=.3 and .16 or r<=.4 and .09 or r<=.5 and .045 or r<=.6 and .016 or 0
end
function Market.when(price,worth) -- in words for the seller
    local c=Market.chance(price,worth)
    return c>=.15 and "Горожане заберут за несколько минут" or c>=.08 and "Горожане купят минут за десять" or c>=.04 and "Горожане купят примерно за полчаса" or c>0 and "Горожане могут купить, но не скоро" or "За такую цену купит только игрок"
end
-- where the stands are, in the frame of the yard: a second row looking at the avenue, two ways between the pairs
Market.AT={-50.3,-36.6,-6.9,6.9,36.6,50.3}
function Market.stand(k) return C(Market.AT[k],0,-49)*A(0,.4,0) end
Market.PAD={x=30,z=-86,w=12,d=9} -- here one drives in to sell
-- the words on the boards of the stands: written by the server and once more by every device
function Market.boards(hall,json,byId,money)
    if not hall then return end local ok,t=pcall(function() return game:GetService("HttpService"):JSONDecode(json or "[]") end) if not ok or type(t)~="table" then return end
    for k=1,Market.STANDS do
        local r,p=t[k],hall:FindFirstChild("Lot"..k) local m=type(r)=="table" and byId[r.i] or nil local label=p and p:FindFirstChild("Text",true) local q=p and p:FindFirstChild("Look")
        if label then label.Text=m and (m.title or m.name).." "..(m.series or "").."\n"..money(r.p).."\n"..tostring(r.n) or "МЕСТО СВОБОДНО" end
        if q then q.ObjectText=m and (m.series or m.name).."  •  "..money(r.p) or "Рынок машин с рук" end
    end
end
-- ---------- R151: orders. Somebody looks for a car of such a price, done up in such a way, and pays for all of it and more. An order is a
-- number (its seed): both sides read the same words, needs and money out of it
Market.ORDERS,Market.REST=3,900
Market.CLASS={{11000,30000,900},{24000,55000,1800},{45000,95000,3500}} -- price of the car from, to; what is paid on top
Market.WISH={
    {"ДЛЯ НОЧНЫХ УЛИЦ","Чтобы светилась и было видно за квартал.",{"neon","glass","rims"}},{"ДЛЯ ТРЕКА","Тормоза и мотор не хуже, чем у соседа по боксу.",{"brake","tyre","engine"}},
    {"ДЛЯ ТЕЛОХРАНИТЕЛЯ","Клиент известный, вопросов лишних не задаём.",{"armour","run","glass"}},{"ДЛЯ КЛИПА","Снимаем в пятницу, машина в кадре главная.",{"finish","rims","low"}},
    {"НА СВАДЬБУ","Брат женится, приехать надо красиво.",{"finish","chrome","light"}},{"ДЛЯ ДОЧКИ","Права получила вчера. Безопасно и нарядно.",{"brake","finish","cal"}},
    {"НА ВЫСТАВКУ","Ставлю на стенд под лампы, смотрят на детали.",{"cal","rims","trim"}},{"ДЛЯ ГОНОК ДО УТРА","Громкая, низкая и быстрая.",{"exhaust","low","engine"}},
    {"ДЛЯ КЛУБА","Паркую у входа, пусть все оборачиваются.",{"neon","chrome","finish"}},{"В ПОДАРОК ПАРТНЁРУ","Он ценит салон больше мотора.",{"upholstery","glass","light"}}}
Market.WHO={"Рита","Сэл","Агнес","Уолтер","Нора","Гарри","Ида","Тони","Мэй","Диего","Ольга","Фрэнк","Кора","Луис"}
function Market.order(seed,Motors,Works)
    for try=0,9 do
        local r=Random.new(seed+try*7919) local class=Market.CLASS[r:NextInteger(1,#Market.CLASS)] local w=Market.WISH[r:NextInteger(1,#Market.WISH)] local who=Market.WHO[r:NextInteger(1,#Market.WHO)] local need=table.clone(w[3]) if class==Market.CLASS[1] then table.remove(need,r:NextInteger(1,#need)) end
        local n=0 for _,m in ipairs(Motors) do local p=m.price or 0 if p>=class[1] and p<=class[2] and not m.robux and not m.auctionOnly and not m.hidden and not m.street then local all=true for _,s in ipairs(need) do all=all and Works.fits(m,s) end if all then n+=1 end end end
        if n>=3 then return {seed=seed,who=who,title=w[1],text=w[2],need=need,lo=class[1],hi=class[2],tip=class[3]} end
    end
end
function Market.fill(o,m,mods,Works) -- does this car do; what is missing; what is paid for it
    local p=m.price or 0 if p<o.lo or p>o.hi or m.robux or m.auctionOnly or m.street or m.hidden then return false,nil,0 end
    local miss,more={},0 for _,s in ipairs(o.need) do local opt=type(mods)=="table" and mods[s] or 1 if type(opt)~="number" or opt<2 then miss[#miss+1]=s else local ok,v=pcall(Works.price,m,s,opt) more+=ok and type(v)=="number" and v or 0 end end
    return #miss==0,miss,Market.round(Market.worth(m,mods,Works)+more*.9+o.tip)
end
-- a shelf with the few calls of a sorted map, inside of this server: tests, and the days when the real one does not answer
function Market.shelf()
    local S={d={}}
    function S:SetAsync(k,v,_,sort) S.d[k]={value=v,sort=sort or 0} return true end
    function S:GetAsync(k) local r=S.d[k] return r and r.value or nil end
    function S:RemoveAsync(k) S.d[k]=nil end
    function S:UpdateAsync(k,fn,_) local r=S.d[k] local v,s=fn(r and r.value or nil,r and r.sort or nil) if v==nil then return nil end S.d[k]={value=v,sort=s or r and r.sort or 0} return v end
    function S:GetRangeAsync(_,n) local t={} for k,r in pairs(S.d) do t[#t+1]={key=k,value=r.value,sortKey=r.sort} end table.sort(t,function(a,b) return a.sortKey>b.sortKey end) while #t>n do table.remove(t) end return t end
    return S
end
-- ===================================================================== server
-- c: Motors,Works,Economy,PRICES,profile,publish(p),save(p),touch(p),guest(p),stars(p),rootOf(p),step(p) (puts the player on foot beside his
-- car),share(p),career, store (folder), players(); sale,sold: shelves for tests; now(),rnd for tests
function Market.server(c)
    local S={list={},npc={},served=0} local Motors=c.Motors local now=c.now or os.time local rnd=c.rnd or Random.new()
    local Http=game:GetService("HttpService")
    local byId={} for i,m in ipairs(Motors) do if m.id then byId[m.id]={i=i,m=m} end end
    local EXP=Market.DAYS*86400
    local sale,sold=c.sale,c.sold
    if not sale then
        local ok,a,b=pcall(function() local M=game:GetService("MemoryStoreService") return M:GetSortedMap("NYDMarket1"),M:GetSortedMap("NYDSold1") end)
        if ok then sale,sold=a,b else sale,sold=Market.shelf(),Market.shelf() S.alone=true end
    end
    S.sale,S.sold=sale,sold
    local function life(p) local pr=c.profile[p] if not pr then return end pr.life=type(pr.life)=="table" and pr.life or {} return pr.life,pr end
    local function lines(p) local l=life(p) if not l then return {} end l.market=type(l.market)=="table" and l.market or {} return l.market end
    local function sellable(id) local e=byId[id] local m=e and e.m return m and not m.street and not m.hidden and not m.auctionOnly and not m.robux and (m.price or 0)>0 and e or nil end
    S.sellable=sellable
    local function clean(mods,m) -- only steps that exist and fit
        local out for slot,opt in pairs(type(mods)=="table" and mods or {}) do
            if type(slot)=="string" and type(opt)=="number" and opt>1 and opt%1==0 and c.Works.fits(m,slot) and c.Works.options(m,slot)[opt] then out=out or {} out[slot]=opt elseif slot=="tag" and Tags.valid(opt) then out=out or {} out.tag=opt end end
        return out
    end
    local function valid(r) -- what comes from the shared shelf is checked like everything from outside
        if type(r)~="table" or type(r.i)~="string" or type(r.p)~="number" or type(r.u)~="number" or r.p~=r.p then return end
        local e=sellable(r.i) if not e then return end
        local mods=clean(r.m,e.m) local worth=Market.worth(e.m,mods,c.Works) local lo,hi=Market.limits(worth)
        if r.p<lo-1 or r.p>hi+1 then return end
        return {i=r.i,p=floor(r.p),u=r.u,n=type(r.n)=="string" and r.n:sub(1,24) or "Игрок",t=tonumber(r.t) or 0,c=clamp(floor(tonumber(r.c) or 1),1,24),m=mods,sold=r.sold,by=r.by}
    end
    S.valid=valid
    local function owns(pr,id) return pr.owned[id]==true end
    local function writable(p) local pr=c.profile[p] return pr~=nil and not pr.readOnly and not pr.auctionTxn end
    -- ---------- the people of the city: always a few cars on the yard
    local NAMES={"Рита","Сэл","Агнес","Уолтер","Нора","Гарри","Ида","Тони","Мэй","Диего","Ольга","Фрэнк","Кора","Луис"}
    local seq=0
    local function local_()
        local t=now() for k=#S.npc,1,-1 do local r=S.npc[k] if t-r.t>r.life then table.remove(S.npc,k) end end
        local real=0 for _,r in ipairs(S.list) do real+=1 end
        local want=max(3,Market.STANDS-real) local tries=0
        while #S.npc<want and tries<60 do
            tries+=1 local pool={} for id in pairs(byId) do local e=sellable(id) if e and e.m.price<=145000 then pool[#pool+1]=id end end table.sort(pool)
            if #pool==0 then break end
            local id=pool[rnd:NextInteger(1,#pool)] local twice=0 for _,r in ipairs(S.npc) do if r.i==id then twice+=1 end end
            if twice==0 then
                local m=byId[id].m local mods if rnd:NextNumber()<.4 then for _,slot in ipairs({"rims","glass","exhaust","engine","brake","finish"}) do local ok,o=pcall(c.Works.options,m,slot) if ok and type(o)=="table" and #o>1 and c.Works.fits(m,slot) and rnd:NextNumber()<.45 then mods=mods or {} mods[slot]=rnd:NextInteger(2,#o) end end end
                mods=clean(mods,m) seq+=1
                S.npc[#S.npc+1]={k="npc_"..seq,i=id,p=Market.round(Market.worth(m,mods,c.Works)*(.62+rnd:NextNumber()*.18)),u=0,n=NAMES[rnd:NextInteger(1,#NAMES)],t=t-rnd:NextInteger(0,900),c=rnd:NextInteger(1,12),m=mods,life=rnd:NextInteger(1500,3600)}
            end
        end
    end
    -- ---------- the offers of all servers
    local shown -- last text for the yard
    local function yard()
        local out,taken={},{} S.place=S.place or {}
        local all={} for _,r in ipairs(S.list) do all[#all+1]=r end table.sort(all,function(a,b) return a.t>b.t end) for _,r in ipairs(S.npc) do all[#all+1]=r end
        local live={} for _,r in ipairs(all) do live[r.k]=r end
        for k=1,Market.STANDS do local r=S.place[k] and live[S.place[k]] if r then taken[r.k]=true else S.place[k]=nil end end -- a car keeps its stand
        local n=1 for k=1,Market.STANDS do if not S.place[k] then while all[n] and taken[all[n].k] do n+=1 end local r=all[n] if r then S.place[k]=r.k taken[r.k]=true end end end
        for k=1,Market.STANDS do local r=S.place[k] and live[S.place[k]] out[k]=r and {k=r.k,i=r.i,p=r.p,n=r.n,c=r.c,m=r.m} or false end
        local s=Http:JSONEncode(out) if s~=shown then shown=s workspace:SetAttribute("NYDMarket",s) if c.changed then task.spawn(c.changed) end end
    end
    function S.refresh()
        local ok,rows=pcall(function() return sale:GetRangeAsync(Enum.SortDirection.Descending,120) end)
        if ok and type(rows)=="table" then
            local t={} for _,q in ipairs(rows) do local r=valid(q.value) if r and not r.sold then r.k=q.key t[#t+1]=r end end
            S.list=t S.at=now() S.failed=nil
        else S.failed=true end
        local_() yard()
    end
    local function find(k) for _,l in ipairs({S.list,S.npc}) do for i,r in ipairs(l) do if r.k==k then return r,l,i end end end end
    local function drop(k) local _,l,i=find(k) if l then table.remove(l,i) end end
    local function face(p,ok,why,extra) local t=S.view(p) t.ok,t.why=ok,why for k,v in pairs(extra or {}) do t[k]=v end return t end
    function S.orders(p) -- R151: three at a time; a filled one comes back as another one after a quarter of an hour
        local l=life(p) if not l then return {} end l.orders=type(l.orders)=="table" and l.orders or {}
        for i=1,Market.ORDERS do local o=l.orders[i] if type(o)~="table" or type(o.s)~="number" then l.orders[i]={s=rnd:NextInteger(1,1e8),t=0} end end
        return l.orders
    end
    -- what one player sees on the site
    function S.view(p)
        local mine={} for _,q in ipairs(lines(p)) do mine[#mine+1]={k=q.k,i=q.i,p=q.p,t=q.t,m=q.m,c=q.c} end
        local all={} for _,r in ipairs(S.list) do if #all<70 then all[#all+1]={k=r.k,i=r.i,p=r.p,n=r.n,t=r.t,c=r.c,m=r.m,me=r.u==p.UserId or nil} end end
        for _,r in ipairs(S.npc) do all[#all+1]={k=r.k,i=r.i,p=r.p,n=r.n,t=r.t,c=r.c,m=r.m,city=true} end
        return {all=all,mine=mine,max=Market.MAX,now=now(),down=S.failed,orders=S.orders(p)}
    end
    local function takeCar(l,pr,id) -- out of the garage, with its upgrades and its colour
        local m=byId[id].m local q=type(l.mods)=="table" and l.mods[id] local on=q and clean(q.on,m) or nil if q and Tags.valid(q.tag) then on=on or {} on.tag=q.tag end -- R147: the plate goes with the car
        local paint=type(l.paint)=="table" and type(l.paint[id])=="table" and l.paint[id][1] or m.color or 1
        return on,paint,function() pr.owned[id]=nil if type(l.mods)=="table" then l.mods[id]=nil end if type(l.paint)=="table" then l.paint[id]=nil end if l.car==id then l.car="kanzo" end end
    end
    local function giveCar(l,pr,id,mods,paint)
        local m=byId[id].m pr.owned[id]=true
        mods=clean(mods,m) l.mods=type(l.mods)=="table" and l.mods or {} l.mods[id]=nil
        if mods then local own,on={},{} for slot,opt in pairs(mods) do if slot~="tag" then own[slot..":"..opt]=true on[slot]=opt end end l.mods[id]={on=on,own=own,tag=mods.tag} end
        l.paint=type(l.paint)=="table" and l.paint or {} l.paint[id]={clamp(floor(tonumber(paint) or 1),1,24),1}
    end
    local function settle(p) c.touch(p) if c.share then c.share(p) end c.publish(p) c.save(p) end
    local ops={}
    function ops.list(p) if not S.at or now()-S.at>20 then S.refresh() end return face(p,true) end
    function ops.sell(p,id,price)
        local l,pr=life(p) local e=type(id)=="string" and sellable(id)
        if not l or not e or type(price)~="number" or price~=price then return face(p,false,"Так не получится") end
        if not writable(p) then return face(p,false,"Покупки сейчас не сохраняются. Зайдите чуть позже") end
        if c.guest(p) then return face(p,false,"В гостях продать машину нельзя") end
        if c.stars(p)>0 then return face(p,false,"Сначала оторвитесь от полиции") end
        if not owns(pr,id) then return face(p,false,"Этой машины у вас нет") end
        local list=lines(p) if #list>=Market.MAX then return face(p,false,"Больше трёх объявлений сразу нельзя") end
        local mods,paint,out=takeCar(l,pr,id) local worth=Market.worth(e.m,mods,c.Works) local lo,hi=Market.limits(worth)
        price=Market.round(price) if price<lo or price>hi then return face(p,false,"Цена может быть от $"..lo.." до $"..hi) end
        if p:GetAttribute("NYDOwnDriving")==id then if not (c.step and c.step(p)) then return face(p,false,"Сначала поставьте эту машину в паркинг") end end
        local t=now() l.marketN=(tonumber(l.marketN) or 0)+1 local key=p.UserId.."_"..t.."_"..l.marketN
        out() list[#list+1]={k=key,i=id,p=price,t=t,m=mods,c=paint} settle(p)
        local rec={i=id,p=price,u=p.UserId,n=(p.DisplayName or p.Name):sub(1,24),t=t,c=paint,m=mods}
        local ok=pcall(function() sale:SetAsync(key,rec,EXP,t) end)
        if not ok then -- the shelf does not answer: everything back
            for i,q in ipairs(list) do if q.k==key then table.remove(list,i) break end end giveCar(l,pr,id,mods,paint) settle(p)
            return face(p,false,"Сайт не отвечает. Машина осталась у вас")
        end
        rec.k=key table.insert(S.list,1,rec) yard()
        if c.career then pcall(c.career,p,"market",id) end
        return face(p,true,"Объявление на сайте. Машина стоит на площадке",{done="sell"})
    end
    function ops.order(p,seed,id)
        local l,pr=life(p) local e=type(id)=="string" and sellable(id) if not l or not e or type(seed)~="number" then return face(p,false,"Так не получится") end
        if not writable(p) then return face(p,false,"Покупки сейчас не сохраняются. Зайдите чуть позже") end if c.guest(p) then return face(p,false,"В гостях продать машину нельзя") end
        if c.stars(p)>0 then return face(p,false,"Сначала оторвитесь от полиции") end if not owns(pr,id) then return face(p,false,"Этой машины у вас нет") end
        local rec for _,q in ipairs(S.orders(p)) do if q.s==seed and (q.t or 0)<=now() then rec=q end end local o=rec and Market.order(seed,Motors,c.Works) if not o then return face(p,false,"Этот заказ уже закрыт") end
        local mods,paint,out=takeCar(l,pr,id) local ok,miss,pay=Market.fill(o,e.m,mods,c.Works) if not ok then return face(p,false,miss and "Не хватает улучшений" or "Нужна машина другой цены") end
        if p:GetAttribute("NYDOwnDriving")==id then if not (c.step and c.step(p)) then return face(p,false,"Сначала поставьте эту машину в паркинг") end end
        out() rec.s=rnd:NextInteger(1,1e8) rec.t=now()+Market.REST c.Economy.add(p,pay,"order") settle(p) if c.career then pcall(c.career,p,"market",id) end
        return face(p,true,o.who.." в восторге: +$"..pay,{done="order"})
    end
    -- one buyer only: the claim is a single atomic update
    local function claim(key,price,who,name)
        local got=false
        local ok,r=pcall(function() return sale:UpdateAsync(key,function(old,sort) got=false if type(old)~="table" or old.sold or price and old.p~=price then return nil end old.sold=who old.by=name old.st=now() got=true return old,sort end,EXP) end)
        return ok and got and type(r)=="table" and r.sold==who and r or nil,ok
    end
    local function remember(key,r) -- the seller reads it from here; the offer itself goes, unless this failed
        local ok=pcall(function() sold:SetAsync(key,{p=r.p,by=r.by,t=now()},EXP,now()) end)
        if ok then pcall(function() sale:RemoveAsync(key) end) end
    end
    function ops.cancel(p,key)
        local l,pr=life(p) if not l or not writable(p) then return face(p,false,"Не сейчас") end
        for i,q in ipairs(lines(p)) do if q.k==key then
            local r,answered=claim(key,nil,p.UserId,"") local gone=false
            if not r then
                if not answered then return face(p,false,"Сайт не отвечает. Попробуйте ещё раз") end
                local ok,x=pcall(function() return sale:GetAsync(key) end) local ok2,y=pcall(function() return sold:GetAsync(key) end)
                if not ok or not ok2 then return face(p,false,"Сайт не отвечает. Попробуйте ещё раз") end
                if y or type(x)=="table" and x.sold then S.check(p) return face(p,true,"Её только что купили. Деньги у вас") end
                gone=true -- the offer has run out: the car simply comes home
            end
            table.remove(lines(p),i) local had=owns(pr,q.i)
            if had then c.Economy.add(p,floor(q.p*.5),"used_car") else giveCar(l,pr,q.i,q.m,q.c) end settle(p)
            if not gone then pcall(function() sale:RemoveAsync(key) end) end
            drop(key) yard() return face(p,true,had and "Такая у вас уже есть. Дядюшка Мо забрал эту за полцены" or "Машина снова в вашем паркинге",{done="cancel"})
        end end
        return face(p,false,"Такого объявления нет")
    end
    function ops.buy(p,key,price)
        local l,pr=life(p) local r=type(key)=="string" and find(key)
        if not l or not writable(p) then return face(p,false,"Покупки сейчас не сохраняются. Зайдите чуть позже") end
        if c.guest(p) then return face(p,false,"В гостях покупать нельзя") end
        if not r then return face(p,false,"Эту машину уже купили") end
        if r.u==p.UserId then return face(p,false,"Это ваша машина") end
        if price~=r.p then return face(p,false,"Цена изменилась. Посмотрите ещё раз") end
        if owns(pr,r.i) then return face(p,false,"Такая машина у вас уже есть") end
        if pr.cash<r.p then return face(p,false,"Не хватает $"..(r.p-pr.cash)) end
        if r.u~=0 then
            local got,answered=claim(key,r.p,p.UserId,(p.DisplayName or p.Name):sub(1,24))
            if not got then if answered then drop(key) yard() end return face(p,false,answered and "Эту машину уже купили" or "Сайт не отвечает. Деньги у вас") end
            if c.profile[p]~=pr or not writable(p) or pr.cash<r.p or owns(pr,r.i) then -- something changed while the shelf was thinking
                pcall(function() sale:UpdateAsync(key,function(old,sort) if type(old)=="table" and old.sold==p.UserId then old.sold=nil old.by=nil return old,sort end return nil end,EXP) end)
                return face(p,false,"Не получилось. Деньги у вас")
            end
            c.Economy.spend(p,r.p,"used_car") giveCar(l,pr,r.i,r.m,r.c) settle(p) remember(key,got)
            for _,q in ipairs(c.players()) do if q.UserId==r.u then task.spawn(S.check,q) end end
        else c.Economy.spend(p,r.p,"used_car") giveCar(l,pr,r.i,r.m,r.c) settle(p) end
        drop(key) S.served+=1 if r.u==0 then local_() end yard()
        if c.career then pcall(c.career,p,"buy",r.i) end
        return face(p,true,"Поздравляем! Машина в вашем паркинге",{done="buy",car=r.i})
    end
    -- ---------- the seller's side: what became of my offers
    local missing=setmetatable({},{__mode="k"}) local checking=setmetatable({},{__mode="k"})
    function S.check(p,minutes)
        if checking[p] or not writable(p) then return end
        checking[p]=true
        local ok,err=pcall(function()
            local l,pr=life(p) missing[p]=missing[p] or {} local lost=missing[p]
            for _,q in ipairs(table.clone(lines(p))) do
                local e=byId[q.i] local ok1,y=pcall(function() return sold:GetAsync(q.k) end) local ok2,x=pcall(function() return sale:GetAsync(q.k) end)
                if not e then for i,z in ipairs(lines(p)) do if z==q then table.remove(lines(p),i) break end end
                elseif ok1 and ok2 and c.profile[p]==pr and writable(p) then
                    local by=y and (y.by or "") or type(x)=="table" and x.sold and (x.by or "")
                    if not by and type(x)=="table" then
                        lost[q.k]=nil local worth=Market.worth(e.m,q.m,c.Works) local ch=Market.chance(q.p,worth)
                        if ch>0 and rnd:NextNumber()<1-(1-ch)^max(0,minutes or .75) then local r=claim(q.k,q.p,-1,NAMES[rnd:NextInteger(1,#NAMES)]) if r then by=r.by remember(q.k,r) drop(q.k) yard() end end
                    end
                    if by then
                        for i,z in ipairs(lines(p)) do if z.k==q.k then
                            table.remove(lines(p),i) local sum=floor(q.p*(1-Market.FEE)) c.Economy.add(p,sum,"used_car") settle(p)
                            c.note(p,"ПРОДАНО  •  "..(e.m.title or e.m.name).." "..(e.m.series or "").."  •  +$"..sum..(by~="" and "  •  "..by or ""),q)
                            pcall(function() sold:RemoveAsync(q.k) end) break
                        end end
                    elseif not x then
                        lost[q.k]=(lost[q.k] or 0)+1
                        if lost[q.k]>=3 then for i,z in ipairs(lines(p)) do if z.k==q.k then table.remove(lines(p),i) if owns(pr,q.i) then c.Economy.add(p,floor(q.p*.5),"used_car") else giveCar(l,pr,q.i,q.m,q.c) end settle(p) lost[q.k]=nil c.note(p,"ОБЪЯВЛЕНИЕ СНЯТО  •  "..(e.m.series or e.m.name).." СНОВА У ВАС") break end end end
                    end
                end
            end
        end)
        checking[p]=nil if not ok then warn("[NYD] market check: "..tostring(err)) end
    end
    function S.call(p,op,a,b)
        S.busy=S.busy or setmetatable({},{__mode="k"})
        if type(op)~="string" or not ops[op] then return end
        if op~="list" and S.busy[p] then return face(p,false,"Секунду…") end
        if op~="list" then S.busy[p]=true end
        local ok,r=pcall(ops[op],p,a,b) if op~="list" then S.busy[p]=nil end
        if not ok then warn("[NYD] market "..op..": "..tostring(r)) return face(p,false,"Не получилось. Попробуйте ещё раз") end
        return r
    end
    if c.store then
        local f=Instance.new("RemoteFunction") f.Name="MarketNet" f.OnServerInvoke=S.call f.Parent=c.store
        task.spawn(function()
            task.wait(8) local seen=setmetatable({},{__mode="k"}) local n=0
            while true do
                pcall(S.refresh) n+=1 if c.changed then pcall(c.changed) end
                for _,p in ipairs(c.players()) do local l=life(p) if l and type(l.market)=="table" and #l.market>0 then
                    if not seen[p] then seen[p]=true local oldest=now() for _,q in ipairs(l.market) do oldest=min(oldest,tonumber(l.marketAt) or q.t or now()) end S.check(p,clamp((now()-oldest)/60*.25,0,120)) else S.check(p) end
                    l.marketAt=now()
                elseif l then seen[p]=true end end
                task.wait(45)
            end
        end)
    end
    return S
end
-- ===================================================================== client: the site and the stands
-- c: G,R,player,street,Motors,Estate,Works,palette,garage() -> indices of own cars,look(id) -> paint,mods(id),freeze(on),car() -> v,spec,frame
function Market.client(c)
    local K={acts={},data=nil,tab="buy",pick={},notice="",price={}} local G,R,player,street,Motors=c.G,c.R,c.player,c.street,c.Motors
    local store=game:GetService("ReplicatedStorage"):WaitForChild("Apex") local Http=game:GetService("HttpService") local Text=game:GetService("TextService")
    local index={} for i,m in ipairs(Motors) do if m.id then index[m.id]=i end end
    local T={bar=0x23272D,page=0xF4F0E5,panel=0xFFFFFF,on=0xFFF0C2,line=0xDDD6C5,ink=0x1D2126,sub=0x6F747C,red=0xC2281F,yellow=0xFFC83A,green=0x2E8B57,view=0xDCE3E6}
    local bold,heavy,plain=Enum.Font.GothamBold,Enum.Font.GothamBlack,Enum.Font.GothamMedium
    local function rgb(h) return Color3.fromRGB(floor(h/65536)%256,floor(h/256)%256,h%256) end
    local function cash(n) return "$"..tostring(floor(n)):reverse():gsub("(%d%d%d)","%1,"):reverse():gsub("^,","") end
    local function plural(n,a,b,d) local x,y=n%10,n%100 return n.." "..(x==1 and y~=11 and a or x>1 and x<5 and (y<12 or y>14) and b or d) end
    local function name(m) return (m.title or m.name) end
    local function count(t) local n=0 for _ in pairs(t or {}) do n+=1 end return n end
    local gui,view,orbit
    local net=function() return store:FindFirstChild("MarketNet") end
    -- ---------- building blocks
    local function box(p,n,x,y,w,h,color,class,r) local f=Instance.new(class or "Frame") f.Name=n f.BorderSizePixel=0 f.Position=UDim2.fromOffset(x,y) f.Size=UDim2.fromOffset(w,h) f.BackgroundColor3=rgb(color or T.panel) if not color then f.BackgroundTransparency=1 end
        if r then local u=Instance.new("UICorner") u.CornerRadius=UDim.new(0,r) u.Parent=f end if f:IsA("TextButton") then f.AutoButtonColor=true f.Selectable=false f.Text="" end f.Parent=p return f end
    local function write(p,n,s,x,y,w,h,color,size,font,align) local t=box(p,n,x,y,w,h,nil,"TextLabel") t.Text=s t.TextColor3=rgb(color or T.ink) t.TextSize=size or 14 t.Font=font or plain t.TextXAlignment=align or Enum.TextXAlignment.Left t.TextTruncate=Enum.TextTruncate.AtEnd return t end
    local function button(p,n,s,x,y,w,h,bg,fg,size,fn) local b=box(p,n,x,y,w,h,bg,"TextButton",9) b.Text=s b.TextColor3=rgb(fg) b.TextSize=size or 14 b.Font=heavy if fn then K.acts[n]=fn b.Activated:Connect(fn) end return b end
    -- ---------- words with the server
    local function call(op,a,b)
        if K.busy then return end K.busy=op K.draw()
        task.spawn(function()
            local n=net() local ok,r=pcall(function() return n and n:InvokeServer(op,a,b) end)
            K.busy=nil
            if ok and type(r)=="table" then K.data=r K.sure=nil K.notice=r.why or "" K.good=r.ok if r.done=="sell" then K.tab="mine" K.pick.mine=nil elseif r.done=="cancel" then K.tab="mine" end if r.done and c.chime then pcall(c.chime) end
            else K.notice="Сайт не отвечает. Попробуйте ещё раз" K.good=false end
            if K.on then K.draw() end
        end)
    end
    K.call=call
    -- ---------- what stands in the lists
    local function rows()
        local out={} local d=K.data or {}
        if K.tab=="buy" then for _,r in ipairs(d.all or {}) do if index[r.i] then out[#out+1]=r end end
            table.sort(out,function(a,b) if (a.city or false)~=(b.city or false) then return not a.city end if a.t~=b.t then return a.t>b.t end return a.k<b.k end)
        elseif K.tab=="mine" then for _,r in ipairs(d.mine or {}) do if index[r.i] then out[#out+1]=r end end
        else for _,i in ipairs(c.garage()) do local m=Motors[i] if (m.price or 0)>0 and not m.auctionOnly and not m.robux then out[#out+1]={k=m.id,i=m.id,c=c.look(m.id),m=c.mods(m.id),own=true} end end end
        return out
    end
    K.rows=rows function K.preview() return orbit end
    local function worth(r) return Market.worth(Motors[index[r.i]],r.m,c.Works) end
    -- ---------- the picture of a car
    local function show(p,x,y,w,h,r)
        local f=box(p,"Preview",x,y,w,h,T.view,"ViewportFrame",10) f.Ambient=rgb(0xC4C8CC) f.LightColor=rgb(0xFFF6E8) f.LightDirection=V(-.5,-1,-.7) f.ClipsDescendants=true
        local cam=Instance.new("Camera") cam.FieldOfView=28 cam.Parent=f f.CurrentCamera=cam
        local key=r.k..tostring(r.c)..count(r.m) local m=Motors[index[r.i]]
        orbit={f=f,cam=cam,w=w,h=h,a=orbit and orbit.key==key and orbit.a or -.75,key=key}
        local mine=orbit
        task.spawn(function()
            local ok,car=pcall(function() return G.trafficModel3 and (G.trafficModel3(m.asset.."_v3",c.palette[r.c or 1] or c.palette[m.color or 1] or 0xDDDDDD,false,r.m) or G.trafficModel3(m.asset.."_t3",c.palette[r.c or 1] or 0xDDDDDD,false)) end)
            if not ok or not car then if f.Parent then write(f,"Wait","Фото загружается…",0,h/2-10,w,20,T.sub,13,plain,Enum.TextXAlignment.Center) end return end
            if not f.Parent or orbit~=mine then car:Destroy() return end
            for _,q in ipairs(car:GetDescendants()) do if q:IsA("BasePart") and q.Size.Magnitude>30 or q:IsA("Light") or q:IsA("ParticleEmitter") then q:Destroy() end end
            car:PivotTo(C()) car.Parent=f mine.car=car
        end)
        return f
    end
    -- ---------- R151: what people look for
    local SLOT={} for _,s in ipairs(c.Works.SLOTS) do SLOT[s.id]=s.name end local made={}
    function K.wishes() local d,t=K.data or {},{} for i,q in ipairs(d.orders or {}) do local o=made[q.s] if o==nil then o=Market.order(q.s,Motors,c.Works) or false made[q.s]=o end if o then t[#t+1]={o=o,wait=max(0,(q.t or 0)-(d.now or 0))} end end return t end
    function K.cars_(o) -- one's own cars that could do, the best first
        local t={} for _,i in ipairs(c.garage()) do local m=Motors[i] local mods=c.mods(m.id) local ok,miss,pay=Market.fill(o,m,mods,c.Works) if ok or miss then t[#t+1]={k=m.id,i=m.id,c=c.look(m.id),m=mods,ok=ok,miss=miss or {},pay=pay,own=true} end end
        table.sort(t,function(a,b) if #a.miss~=#b.miss then return #a.miss<#b.miss end if a.pay~=b.pay then return a.pay>b.pay end return a.k<b.k end) return t
    end
    function K.orders(page,W,H,top,tall,k)
        local list=K.wishes() local sel for _,w in ipairs(list) do if w.o.seed==K.wish then sel=w end end sel=sel or list[1] K.wish=sel and sel.o.seed
        local lx,ly,lw,rh=10,top+8,tall and W-20 or min(300,W*.36),tall and 50 or 62
        for n,w in ipairs(list) do local on=w==sel local b=box(page,"Wish_"..n,lx,ly+(n-1)*(rh+6),lw,rh,on and T.on or T.panel,"TextButton",9) local e=Instance.new("UIStroke") e.Color=rgb(on and T.yellow or T.line) e.Thickness=on and 2 or 1 e.Parent=b
            write(b,"Name",w.o.title,12,tall and 6 or 10,lw-24,20,T.ink,14,bold) write(b,"Who",w.wait>0 and "Новый заказ через "..math.ceil(w.wait/60).." мин" or w.o.who.."  •  от "..cash(w.o.lo).." до "..cash(w.o.hi),12,tall and 26 or 32,lw-24,16,w.wait>0 and T.red or T.sub,11,plain)
            b.Activated:Connect(function() if K.busy then return end K.wish=w.o.seed K.sure=nil K.notice="" K.draw() end) end
        if not sel then write(page,"Empty",K.busy and "Загружаем заказы…" or "Заказов пока нет",lx,ly,W-20,30,T.sub,14,plain,Enum.TextXAlignment.Center) orbit=nil return end
        local cx,cy=tall and 10 or lx+lw+10,tall and ly+#list*(rh+6)+4 or ly local cw,ch=tall and W-20 or W-lw-30,tall and H-(ly+#list*(rh+6)+4)-10 or H-top-16
        local card=box(page,"Card",cx,cy,cw,ch,T.panel,nil,12) local st=Instance.new("UIStroke") st.Color=rgb(T.line) st.Parent=card local o=sel.o
        local cars=K.cars_(o) local car for _,r in ipairs(cars) do if r.k==K.pick.order then car=r end end car=car or cars[1] K.pick.order=car and car.k
        write(card,"Title",o.who..": «"..o.text.."»",12,8,cw-24,20,T.ink,tall and 11 or 13,bold) write(card,"Range","Машина от "..cash(o.lo).." до "..cash(o.hi).." и улучшения:",12,28,cw-24,16,T.sub,12)
        local x,y=12,48 for _,s in ipairs(o.need) do local has=car~=nil for _,q in ipairs(car and car.miss or {}) do if q==s then has=false end end local words=(has and "✓  " or "")..(SLOT[s] or s) local w=Text:GetTextSize(words,11,bold,Vector2.new(400,20)).X+18 if x+w>cw-8 and x>12 then x=12 y+=26 end
            local chip=box(card,"Need_"..s,x,y,w,22,has and 0xDDF1E2 or 0xF3E3DF,nil,11) write(chip,"Text",words,0,0,w,22,has and T.green or T.red,11,bold,Enum.TextXAlignment.Center) x+=w+6 end
        y+=30 local by=ch-54 local ph=max(50,by-y-44)
        if car then
            show(card,8,y,cw-16,ph,car) local m=Motors[index[car.i]] local want=table.clone(car.m or {}) for _,s in ipairs(car.miss) do want[s]=2 end local _,_,ready=Market.fill(o,m,want,c.Works) write(card,"Car",name(m).." "..(m.series or ""),#cars>1 and 50 or 12,y+ph+4,cw-(#cars>1 and 100 or 24),18,T.ink,14,heavy,Enum.TextXAlignment.Center)
            if #cars>1 then local at=1 for i,r in ipairs(cars) do if r==car then at=i end end for i,q in ipairs({{"Prev","◀",-1,10},{"Next","▶",1,cw-46}}) do button(card,q[1],q[2],q[4],y+ph+2,36,32,T.page,T.ink,14,function() if K.busy then return end K.pick.order=cars[(at-1+q[3])%#cars+1].k K.sure=nil K.notice="" K.draw() end) end end
            write(card,"Notice",K.busy and "Секунду…" or K.notice~="" and K.notice or (car.ok and "Дядюшка Мо дал бы "..cash(Market.round(Market.worth(m,car.m,c.Works)*.45)) or "Со всем этим заплатят от "..cash(ready)),#cars>1 and 50 or 12,y+ph+21,cw-(#cars>1 and 100 or 24),16,K.notice~="" and not K.busy and (K.good and T.green or T.red) or T.sub,11,bold,Enum.TextXAlignment.Center)
        else orbit=nil write(card,"None",K.notice~="" and K.notice or "В вашем гараже нет машины такой цены",12,y+ph/2-10,cw-24,20,K.notice~="" and K.good and T.green or T.sub,13,bold,Enum.TextXAlignment.Center) end
        local go=car and car.ok and sel.wait<=0 local words=sel.wait>0 and "ЗАКАЗ ВЫПОЛНЕН" or not car and "КУПИТЕ МАШИНУ И СДЕЛАЙТЕ ЕЁ КРАСИВОЙ" or not car.ok and "СНАЧАЛА ДОБАВЬТЕ УЛУЧШЕНИЯ" or (K.sure==car.k and "ДА, ОТДАТЬ ЗА " or "ОТДАТЬ ЗА ")..cash(car.pay)
        local b=button(card,"Action",words,10,by,cw-20,44,go and T.red or T.line,go and 0xFFFFFF or T.sub,tall and 13 or 14,function() if not go or K.busy then return end if K.sure~=car.k then K.sure=car.k K.draw() return end call("order",o.seed,car.k) end) b.AutoButtonColor=go==true
    end
    -- ---------- the page
    function K.draw()
        if not K.on then return end
        if not gui then gui=Instance.new("ScreenGui") gui.Name="NYDMarket" gui.ResetOnSpawn=false gui.IgnoreGuiInset=true gui.DisplayOrder=62 gui.Parent=player:WaitForChild("PlayerGui") end
        local keep=view and view:FindFirstChild("List",true) keep=keep and K.listTab==K.tab and keep.CanvasPosition or nil K.listTab=K.tab
        if view then view:Destroy() end
        local vp=workspace.CurrentCamera.ViewportSize local inset=game:GetService("GuiService"):GetGuiInset().Y local tall=vp.X<vp.Y
        local k=tall and clamp(vp.X/390,.8,1.5) or clamp(min(vp.X/844,(vp.Y-inset)/354),.8,1.45)
        local W,H=min(vp.X/k,tall and 520 or 1060),min((vp.Y-inset)/k,tall and 900 or 600)
        view=box(gui,"Site",0,0,vp.X,vp.Y,0x0A0D11) view.BackgroundTransparency=.35 view.Active=true
        local page=box(view,"Page",(vp.X-W*k)/2,inset+((vp.Y-inset)-H*k)/2,W,H,T.page) local s=Instance.new("UIScale") s.Scale=k s.Parent=page page.ClipsDescendants=true
        -- the browser and the head of the site
        local bar=box(page,"Browser",0,0,W,32,T.bar) for i,h in ipairs({0xFF5F57,0xFEBC2E,0x28C840}) do box(bar,"Dot"..i,10+(i-1)*14,11,10,10,h,nil,5) end
        local url=box(bar,"Address",60,5,W-60-54,22,0x3A3F47,nil,11) write(url,"Url","uncle-mo.city/"..({buy="cars",sell="sell",mine="my",order="orders"})[K.tab],12,0,W-140,22,0xDCE1E7,12)
        button(bar,"Close","✕",W-46,1,44,30,T.bar,0xFFFFFF,15,function() K.close() end)
        local head=box(page,"Head",0,32,W,tall and 78 or 42,T.red) local logo=write(head,"Logo","UNCLE MO",12,0,150,tall and 38 or 42,0xFFF6DE,tall and 24 or 25) logo.Font=Enum.Font.LuckiestGuy
        write(head,"Cash",cash(player:GetAttribute("Cash") or 0),W-122,0,110,tall and 38 or 42,T.yellow,15,heavy,Enum.TextXAlignment.Right)
        local d=K.data or {} local nb,nm=0,#(d.mine or {}) for _ in ipairs(d.all or {}) do nb+=1 end
        local tabs={{"buy","КУПИТЬ"..(nb>0 and " · "..nb or "")},{"sell",tall and "ПРОДАТЬ" or "ПРОДАТЬ СВОЮ"},{"order","ЗАКАЗЫ"},{"mine","МОИ"..(nm>0 and " · "..nm or "")}}
        local tx,ty,tw=tall and 10 or 168,tall and 39 or 5,tall and (W-38)/4 or min(150,(W-168-134)/4-6)
        for i,t in ipairs(tabs) do local on=K.tab==t[1] button(head,"Tab_"..t[1],t[2],tx+(i-1)*(tw+6),ty,tw,32,on and T.yellow or 0x9E1F18,on and T.ink or 0xFFE6DF,tall and 11 or 12,function() if K.busy then return end K.tab=t[1] K.sure=nil K.notice="" K.draw() end) end
        if K.tab=="order" then K.orders(page,W,H,32+(tall and 78 or 42),tall,k) return end
        local top=32+(tall and 78 or 42) local list=rows() local sel for _,r in ipairs(list) do if r.k==K.pick[K.tab] then sel=r end end if not sel then sel=list[1] K.pick[K.tab]=sel and sel.k end
        -- list and card
        local lx,ly,lw,lh,cx,cy,cw,ch if tall then cx,cy,cw,ch=10,top+8,W-20,min(330,H*.46) lx,ly,lw,lh=10,cy+ch+8,W-20,H-(cy+ch+8)-8 else lw=min(430,W*.47) lx,ly,lh=10,top+8,H-top-16 cx,cy,cw,ch=lx+lw+10,ly,W-lw-30,lh end
        local sc=box(page,"List",lx,ly,lw,lh,nil,"ScrollingFrame") sc.ScrollBarThickness=5 sc.ScrollBarImageColor3=rgb(T.sub) sc.ScrollingDirection=Enum.ScrollingDirection.Y
        for n,r in ipairs(list) do
            local m=Motors[index[r.i]] local on=r==sel local w=worth(r)
            local b=box(sc,"Row_"..r.k,0,(n-1)*56,lw-10,50,on and T.on or T.panel,"TextButton",9) local e=Instance.new("UIStroke") e.Color=rgb(on and T.yellow or T.line) e.Thickness=on and 2 or 1 e.Parent=b
            local dot=box(b,"Paint",11,17,16,16,c.palette[r.c or 1] or 0xCCCCCC,nil,8) local u=Instance.new("UIStroke") u.Color=rgb(T.sub) u.Transparency=.4 u.Parent=dot
            write(b,"Name",name(m).." "..(m.series or ""),36,6,lw-36-122,20,T.ink,14,bold)
            local tune=count(r.m) local sub=r.own and "В вашем гараже" or r.city and "Продаёт "..r.n or r.me and "Ваше объявление" or r.n and "Игрок "..r.n or "Стоит на площадке" write(b,"Seller",sub..(tune>0 and "  •  "..plural(tune,"улучшение","улучшения","улучшений") or ""),36,26,lw-36-122,16,r.n and not r.city and T.green or T.sub,12)
            write(b,"Price",r.own and cash(w) or cash(r.p),lw-10-114,6,104,20,r.own and T.sub or T.red,r.own and 13 or 16,heavy,Enum.TextXAlignment.Right)
            write(b,"Off",r.own and "новая с тюнингом" or "−"..max(0,floor((1-r.p/w)*100+.5)).."% от новой",lw-10-124,27,114,15,r.own and T.sub or T.green,11,bold,Enum.TextXAlignment.Right)
            b.Activated:Connect(function() if K.busy then return end K.pick[K.tab]=r.k K.sure=nil K.notice="" K.draw() end)
        end
        sc.CanvasSize=UDim2.fromOffset(0,#list*56*k) if keep then sc.CanvasPosition=keep end
        if #list==0 then local t=write(sc,"Empty",K.busy=="list" and "Загружаем объявления…" or K.tab=="buy" and "Сейчас продавать никто не хочет. Загляните позже" or K.tab=="mine" and "Объявлений нет. Выставьте машину на вкладке «Продать свою»" or "Продать можно купленную машину. Бесплатную первую дядюшка Мо не берёт",6,20,lw-20,60,T.sub,14,plain,Enum.TextXAlignment.Center) t.TextWrapped=true t.TextTruncate=Enum.TextTruncate.None end
        local card=box(page,"Card",cx,cy,cw,ch,T.panel,nil,12) local st=Instance.new("UIStroke") st.Color=rgb(T.line) st.Parent=card orbit=sel and orbit or nil
        if not sel then card:Destroy() if not tall then sc.Size=UDim2.fromOffset(W-20,lh) local e=sc:FindFirstChild("Empty") if e then e.Size=UDim2.fromOffset(W-40,60) end end return end
        local m=Motors[index[sel.i]] local w=worth(sel) local by=ch-54 local info=K.tab=="sell" and 92 or 46 local ph=max(70,by-info-8-8)
        show(card,8,8,cw-16,ph,sel)
        write(card,"Title",name(m).." "..(m.series or ""),12,ph+12,cw-24-104,20,T.ink,16,heavy) if not sel.own then write(card,"PriceBig",cash(sel.p),cw-12-104,ph+12,104,20,T.red,17,heavy,Enum.TextXAlignment.Right) end
        local note=write(card,"Notice",K.notice~="" and K.notice or m.top.." км/ч  •  "..(m.kind:gsub("%s*/%s*","  •  ")),12,ph+32,cw-24,18,K.notice~="" and (K.good and T.green or T.red) or T.sub,12,K.notice~="" and bold or plain)
        if K.busy then note.Text="Секунду…" note.TextColor3=rgb(T.sub) end
        if K.tab=="buy" then
            local short=(player:GetAttribute("Cash") or 0)<sel.p local have=m.owned==true
            local s_=sel.me and "ЭТО ВАША МАШИНА" or have and "ТАКАЯ У ВАС УЖЕ ЕСТЬ" or short and "НЕ ХВАТАЕТ "..cash(sel.p-(player:GetAttribute("Cash") or 0)) or K.sure==sel.k and "ДА, КУПИТЬ ЗА "..cash(sel.p) or "КУПИТЬ ЗА "..cash(sel.p)
            local off=sel.me or have or short local b=button(card,"Action",s_,10,by,cw-20,44,off and T.line or T.red,off and T.sub or 0xFFFFFF,15,function() if off or K.busy then return end if K.sure~=sel.k then K.sure=sel.k K.draw() return end call("buy",sel.k,sel.p) end) b.AutoButtonColor=not off
        elseif K.tab=="mine" then
            button(card,"Action",K.sure==sel.k and "ДА, СНЯТЬ С ПРОДАЖИ" or "СНЯТЬ С ПРОДАЖИ",10,by,cw-20,44,T.ink,0xFFFFFF,15,function() if K.busy then return end if K.sure~=sel.k then K.sure=sel.k K.draw() return end call("cancel",sel.k) end)
            if K.notice=="" and not K.busy then note.Text="Придёт "..cash(sel.p*(1-Market.FEE)).."  •  "..Market.when(sel.p,w) end
        else
            local lo,hi=Market.limits(w) local price=clamp(K.price[sel.i] or Market.round(w*.45),lo,hi) K.price[sel.i]=price
            if K.notice=="" and not K.busy then note.Text=Market.when(price,w) note.TextColor3=rgb(Market.chance(price,w)>0 and T.green or T.sub) note.Font=bold end
            local y=ph+53 local function set(p) if K.busy then return end K.price[sel.i]=clamp(Market.round(p),lo,hi) K.sure=nil K.notice="" K.draw() end
            local q=(cw-20-3*6)/3.9 for i,o in ipairs({{"БЫСТРО",.3},{"ЧЕСТНО",.45},{"ДОРОГО",1}}) do local v=clamp(Market.round(w*o[2]),lo,hi) local on=v==price button(card,"Preset"..i,o[1],10+(i-1)*(q+6),y,q,34,on and T.yellow or T.page,T.ink,11,function() set(v) end) end
            local rx=10+3*(q+6) local rw=cw-10-rx -- R147: any price: it is typed
            local f=Instance.new("TextBox") f.Name="Price" f.Position=UDim2.fromOffset(rx,y) f.Size=UDim2.fromOffset(rw,34) f.BackgroundColor3=rgb(0xFFFFFF) f.BorderSizePixel=0 f.Font=bold f.TextSize=14 f.TextColor3=rgb(T.ink) f.TextScaled=true do local q=Instance.new("UITextSizeConstraint") q.MaxTextSize=14 q.MinTextSize=7 q.Parent=f end local own_=true for _,o in ipairs({.3,.45,1}) do if clamp(Market.round(w*o),lo,hi)==price then own_=false end end f.Text=own_ and cash(price) or "" f.PlaceholderText="СВОЯ ЦЕНА" f.PlaceholderColor3=rgb(T.sub) f.ClearTextOnFocus=true f.Parent=card
            do local u=Instance.new("UICorner") u.CornerRadius=UDim.new(0,8) u.Parent=f local e=Instance.new("UIStroke") e.Color=rgb(T.red) e.Thickness=1.4 e.ApplyStrokeMode=Enum.ApplyStrokeMode.Border e.Parent=f end
            f.FocusLost:Connect(function() K.typed(f.Text) end) function K.typed(s) local n=tonumber((tostring(s):gsub("%D",""))) if n and n==n then set(n) else K.draw() end end
            local full=#(d.mine or {})>=(d.max or Market.MAX)
            button(card,"Action",full and "БОЛЬШЕ "..Market.MAX.." МАШИН СРАЗУ НЕЛЬЗЯ" or (K.sure==sel.k and "ДА, ВЫСТАВИТЬ ЗА " or "ВЫСТАВИТЬ ЗА ")..cash(price),10,by,cw-20,44,full and T.line or T.red,full and T.sub or 0xFFFFFF,15,function() if full or K.busy then return end if K.sure~=sel.k then K.sure=sel.k K.draw() return end call("sell",sel.i,price) end)
        end
    end
    function K.open(tab,key)
        if K.on or street.menu then return false end
        K.on=true K.tab=tab or "buy" K.notice="" K.sure=nil K.good=nil if key then K.pick[K.tab]=key end
        c.freeze(true) street.menu=true
        call("list") return true
    end
    function K.close()
        if not K.on then return end
        K.on=nil if view then view:Destroy() view=nil end if gui then gui:Destroy() gui=nil end orbit=nil street.menu=false c.freeze(false)
    end
    player:GetAttributeChangedSignal("Cash"):Connect(function() if K.on and not K.busy then K.draw() end end)
    -- ---------- the yard: cars of the offers on their stands, prompts, the place to drive in
    local d for _,q in ipairs(R.dealers) do if q.id=="yard" then d=q end end if not d then return K end
    local base=c.Estate.frame(R,d) K.lots={}
    local function read() local ok,t=pcall(function() return Http:JSONDecode(workspace:GetAttribute("NYDMarket") or "[]") end) K.lots=ok and type(t)=="table" and t or {} K.cars=nil if K.yard then K.write() end end
    local byId={} for id,i in pairs(index) do byId[id]=Motors[i] end function K.write() Market.boards(K.yard,workspace:GetAttribute("NYDMarket"),byId,c.Estate.money) end
    workspace:GetAttributeChangedSignal("NYDMarket"):Connect(read) read()
    function K.stands() -- for module Estate: what to draw where
        if K.cars then return K.cars end
        local t={} for k=1,Market.STANDS do local r=K.lots[k] if type(r)=="table" and index[r.i] then t[#t+1]={key="lot"..k.."_"..r.k,i=index[r.i],cf=base*Market.stand(k)*C(0,.25,0),paint=r.c,mods=r.m or {}} end end K.cars=t return t
    end
    task.spawn(function()
        local yard=workspace:WaitForChild("NYDHall_yard",180) if not yard then return end K.yard=yard K.write()
        for k=1,Market.STANDS do local p=yard:WaitForChild("Lot"..k,20) local q=p and p:WaitForChild("Look",10) if q then q.Triggered:Connect(function() local r=K.lots[k] K.open("buy",type(r)=="table" and r.k or nil) end) end end
        local s=yard:WaitForChild("Terminal",20) local q=s and s:WaitForChild("Look",10) if q then q.Triggered:Connect(function() K.open("buy") end) end
    end)
    local offer
    local function mark(on,id)
        if not on then if offer then offer:Destroy() offer=nil end return end
        if offer then return end
        offer=Instance.new("ScreenGui") offer.Name="NYDSellHere" offer.ResetOnSpawn=false offer.IgnoreGuiInset=true offer.DisplayOrder=30 offer.Parent=player:WaitForChild("PlayerGui")
        local vp=workspace.CurrentCamera.ViewportSize local k=clamp(min(vp.X/844,vp.Y/390),.8,1.4) if vp.X<vp.Y then k=clamp(vp.X/390,.8,1.4) end
        local b=button(offer,"Sell","ПРОДАТЬ ЭТУ МАШИНУ",0,0,270*k,50*k,T.red,0xFFFFFF,17*k,function() mark(false) K.open("sell",id) end) b.AnchorPoint=Vector2.new(.5,0) b.Position=UDim2.new(.5,0,0,(vp.X<vp.Y and 250 or 92)*k)
        local e=Instance.new("UIStroke") e.Color=rgb(T.yellow) e.Thickness=2.5 e.ApplyStrokeMode=Enum.ApplyStrokeMode.Border e.Parent=b
    end
    function K.tick(dt)
        if orbit and orbit.f.Parent then orbit.a+=dt*.35 local r=orbit.w/orbit.h<1.25 and 47 or 38 orbit.cam.CFrame=CFrame.lookAt(V(math.sin(orbit.a)*r,r*.26,-math.cos(orbit.a)*r),V(0,1.9,0)) end
        if K.on then local ch=player.Character local h=ch and ch:FindFirstChildOfClass("Humanoid") if player:GetAttribute("OnFoot") and h and h.Health<=0 then K.close() end return end
        local id=player:GetAttribute("NYDOwnDriving") local v=c.car() local on=false
        if id and index[id] and not player:GetAttribute("OnFoot") and not street.menu and v and (v.speed and abs(v.speed)<9) and (Motors[index[id]].price or 0)>0 and not Motors[index[id]].auctionOnly and not Motors[index[id]].robux then
            local p=base:PointToObjectSpace(V(v.x,base.Position.Y,v.z)) on=abs(p.X-Market.PAD.x)<Market.PAD.w and abs(p.Z-Market.PAD.z)<Market.PAD.d
        end
        if on~=(offer~=nil) then mark(on,id) end
    end
    return K
end
return Market
