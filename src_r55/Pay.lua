-- R141. MONEY FROM ONE PLAYER TO ANOTHER: phone, "ЛЮДИ", "ИГРОКИ". The device only says to whom and how much; everything is decided here.
-- First the sum leaves the sender and his save is confirmed, only then the other one gets it: a crash or a jump to another server cannot make
-- the same dollars twice. No multipliers (events, the ten, the season) touch it. Limits keep farms of new accounts out.
local Pay={MIN=100,MAX=100000,DAY=500000,LEVEL=3,GAP=1.5,TOP=1e9}
local floor,min,max=math.floor,math.min,math.max
Pay.CHIPS={100,1000,5000,10000,50000}
function Pay.day(t) return floor((t+10800)/86400) end -- a new day at midnight in Moscow
function Pay.cash(n) return "$"..(tostring(floor(n)):reverse():gsub("(%d%d%d)","%1,"):reverse():gsub("^,","")) end
local cash=Pay.cash
-- ===================================================================== server
-- c: store,players(),profile,move(p,change) without multipliers,save(p) true when the store has it,time() seconds since 1970,now(),still
function Pay.server(c)
    local S={busy=setmetatable({},{__mode="k"}),last=setmetatable({},{__mode="k"}),done=setmetatable({},{__mode="k"})}
    local now,time=c.now or os.clock,c.time or os.time
    local net,feed
    if not c.still then net=Instance.new("RemoteFunction") net.Name="PayNet" feed=Instance.new("RemoteEvent") feed.Name="PayFeed" feed.Parent=c.store end
    local function tell(p,...) if c.tell then c.tell(p,...) elseif feed then feed:FireClient(p,...) end end
    local function book(p) -- what he has sent today
        local pr=c.profile[p] if not pr then return end if type(pr.life)~="table" then pr.life={} end local b=pr.life.pay local d=Pay.day(time())
        if type(b)~="table" or b.d~=d or type(b.n)~="number" or b.n~=b.n then b={d=d,n=0} pr.life.pay=b end return b
    end
    local function shut(pr) return not pr or pr.readOnly or pr.finalized or pr.auctionTxn end
    function S.view(p,ok,why)
        local b=book(p) local pr=c.profile[p] local t={ok=ok,why=why,left=b and max(0,Pay.DAY-b.n) or 0,cash=pr and pr.cash or 0}
        if (p:GetAttribute("Level") or 1)<Pay.LEVEL and not (pr and pr.boss) then t.shut="Переводы открываются с "..Pay.LEVEL.." уровня" elseif shut(pr) then t.shut="Кошелёк сейчас недоступен, попробуйте позже" end return t
    end
    local function send(p,uid,sum)
        local pr=c.profile[p] local v=S.view(p) if v.shut then return S.view(p,false,v.shut) end
        if type(sum)~="number" or sum~=sum or sum~=floor(sum) or sum<Pay.MIN then return S.view(p,false,"Не меньше "..cash(Pay.MIN)) end
        if sum>Pay.MAX then return S.view(p,false,"За один раз не больше "..cash(Pay.MAX)) end
        local q for _,o in ipairs(c.players()) do if o.UserId==uid then q=o end end
        if not q or q==p then return S.view(p,false,"Игрок уже вышел") end
        local qr=c.profile[q] if shut(qr) then return S.view(p,false,"Игрок пока не может получить деньги") end
        if qr.cash+sum>Pay.TOP then return S.view(p,false,"У игрока больше не помещается") end
        if sum>v.left then return S.view(p,false,"На сегодня осталось "..cash(v.left)) end
        if pr.cash<sum then return S.view(p,false,"Не хватает денег") end
        local b=book(p) b.n+=sum c.move(p,-sum)
        local kept=c.save(p) -- takes a moment; anything may happen meanwhile
        local function back(why) if c.profile[p]==pr then local b2=book(p) b2.n=max(0,b2.n-sum) c.move(p,sum) end return S.view(p,false,why) end
        if not kept then return back("Банк не ответил. Деньги остались у вас") end
        if c.profile[q]~=qr or shut(qr) or qr.cash+sum>Pay.TOP then return back("Игрок вышел. Деньги остались у вас") end
        c.move(q,sum) task.spawn(c.save,q) tell(q,p.DisplayName,sum) return S.view(p,true,q.DisplayName.." получил "..cash(sum))
    end
    function S.call(p,op,uid,sum,key)
        if op=="view" then return S.view(p) end if op~="send" or type(uid)~="number" or type(key)~="string" or #key>24 then return end
        local d=S.done[p] if d and d.key==key then return d.r end -- the same press twice is one transfer
        if S.busy[p] or now()-(S.last[p] or -9)<Pay.GAP then return S.view(p,false,"Секунду…") end S.busy[p]=true S.last[p]=now()
        local ok,r=pcall(send,p,uid,sum) S.busy[p]=nil if not ok then warn("[NYD] pay: "..tostring(r)) return S.view(p,false,"Не получилось, попробуйте ещё раз") end
        if r.ok then S.done[p]={key=key,r=r} end return r
    end
    if net then net.OnServerInvoke=function(p,...) return S.call(p,...) end net.Parent=c.store end
    S.tell=tell return S
end
-- R142. GIFTS OF THE OWNER. A line in the store NYD_Gifts_1 (key u<id>: {{id=,cash=,swat=}}) waits for its player; tools/probes/k_gift.luau
-- writes it. It is given once: the receipt lies in the same save as the money, and only after that save the line is taken out of the store.
-- c: box (the store),profile,players(),move,touch(p),save,xp(p,to) lifts the service of the squad,tell(p,sum,rank)
function Pay.gifts(c)
    local G={at=setmetatable({},{__mode="k"}),busy=setmetatable({},{__mode="k"})}
    function G.open(p)
        local pr=c.profile[p] if not pr or pr.readOnly or pr.finalized or pr.auctionTxn then return end
        local key="u"..p.UserId local list=c.box:GetAsync(key) if type(list)~="table" or c.profile[p]~=pr or pr.readOnly or pr.finalized or pr.auctionTxn then return end
        if type(pr.life)~="table" then pr.life={} end if type(pr.life.gifts)~="table" then pr.life.gifts={} end local got=pr.life.gifts local mine,sum,rank={},0,nil
        for _,g in ipairs(list) do if type(g)=="table" and type(g.id)=="string" then mine[g.id]=true
            if not got[g.id] then got[g.id]=(c.time or os.time)()
                local n=type(g.cash)=="number" and g.cash==g.cash and max(0,min(1e8,floor(g.cash))) or 0 if n>0 then c.move(p,n) sum+=n end
                if type(g.swat)=="number" and g.swat==g.swat then rank=c.xp(p,max(0,min(1e5,floor(g.swat)))) end c.touch(p) end end end
        if not next(mine) or not c.save(p) then return end -- not in the store yet: the line stays, the receipt keeps it from being given twice
        c.box:UpdateAsync(key,function(old) if type(old)~="table" then return nil end local left={} for _,g in ipairs(old) do if type(g)=="table" and not mine[g.id] then left[#left+1]=g end end return left end)
        if sum>0 or rank then c.tell(p,sum,rank) end return sum,rank
    end
    function G.tick(now) for _,p in ipairs(c.players()) do if c.profile[p] and not G.busy[p] and now-(G.at[p] or -1e9)>120 then G.at[p]=now G.busy[p]=true task.spawn(function() local ok,e=pcall(G.open,p) if not ok then warn("[NYD] gift: "..tostring(e)) end G.busy[p]=nil end) end end end
    return G
end
-- ===================================================================== device
-- c: player,store,say(title,sub,sec),chime
function Pay.client(c)
    local player=c.player local K={sum=0} local net local redraw local n=0
    local function mine() return player:GetAttribute("Cash") or 0 end
    task.spawn(function() net=c.store:WaitForChild("PayNet",120) local feed=c.store:WaitForChild("PayFeed",120)
        if feed then feed.OnClientEvent:Connect(function(who,sum,gift) K.got={who=who,sum=sum} c.chime() if gift then task.wait(4) c.say(sum>0 and "+"..cash(sum) or "ПОДАРОК","Подарок от создателя игры"..(type(gift)=="string" and "  •  звание "..gift or ""),9) else c.say("+"..cash(sum),tostring(who).." передал вам деньги",5) end if redraw then redraw() end end) end end)
    local function ask(...)
        if K.busy or not net then return end K.busy=true local a=table.pack(...)
        task.spawn(function() local ok,r=pcall(function() return net:InvokeServer(table.unpack(a,1,a.n)) end) K.busy=nil K.fresh=os.clock()
            if ok and type(r)=="table" then K.data=r if r.why then K.note,K.good,K.noteAt=r.why,r.ok,os.clock() if r.ok then K.sum=0 K.key=nil c.chime() end if not redraw then c.say(r.ok and "ДЕНЬГИ ПЕРЕДАНЫ" or "НЕ ПЕРЕДАНО",r.why,4) end end
            elseif a[1]=="send" then K.note,K.good,K.noteAt="Нет ответа. Нажмите ещё раз: дважды деньги не уйдут",false,os.clock() end
            if redraw then redraw() end end)
    end
    function K.limit() local d=K.data return max(0,min(Pay.MAX,mine(),d and d.left or Pay.MAX)) end
    function K.pick(q) K.to=q K.sum=0 K.sure=nil K.note=nil K.key=nil K.data=nil K.fresh=nil end
    function K.put(x) K.sum=x and min(K.limit(),K.sum+x) or 0 K.sure=nil K.key=nil end
    function K.send()
        if K.busy or not K.to or K.sum<Pay.MIN then return end
        if not (K.sure and os.clock()-K.sure<6) then K.sure=os.clock() task.delay(6.1,function() if redraw and K.sure and os.clock()-K.sure>=6 then K.sure=nil redraw() end end) return end
        K.sure=nil if not K.key then n+=1 K.key=n.."_"..floor(os.clock()*100) end ask("send",K.to.UserId,K.sum,K.key)
    end
    function K.closed() redraw=nil end
    -- u: the tools of the phone; the page of one receiver
    function K.page(p,w,h,u)
        redraw=u.draw local box,text,para,button=u.box,u.text,u.para,u.button local P=u.colors local q=K.to
        if not K.fresh then K.fresh=os.clock() ask("view") end local d=K.data
        local function tap(fn) return function() fn() u.draw() end end
        local a=box(p,0,0,w,50,P.panel,0,14) a.Name="PayHead" text(a,14,6,w-130,21,q.DisplayName,16,P.paper,u.left,u.heavy).Name="PayName" text(a,14,27,w-130,17,"@"..q.Name..(q.Parent and "" or "  •  вышел"),12,P.dim)
        button(a,w-108,6,98,38,"НАЗАД",12,P.line,P.paper,tap(function() K.pick(nil) end)).Name="PayBack"
        local y=58 local fresh=K.noteAt and os.clock()-K.noteAt<8 and K.note
        local s=box(p,0,y,w,64,P.panel,0,14) text(s,10,6,w-20,34,cash(K.sum),30,K.sum>0 and P.mint or P.dim,u.mid,u.heavy).Name="PaySum"
        text(s,10,42,w-20,16,fresh or d and d.shut or "У вас "..cash(mine())..(d and "  •  сегодня можно ещё "..cash(d.left) or ""),12,fresh and (K.good and P.mint or P.amber) or d and d.shut and P.amber or P.dim,u.mid).Name="PayNote"
        y+=72 local cols=u.tall and 3 or 6 local cw=(w-(cols-1)*8)/cols
        for i=1,6 do local x=Pay.CHIPS[i] local b=button(p,(i-1)%cols*(cw+8),y+floor((i-1)/cols)*54,cw,46,x and "+"..cash(x) or "СБРОС",x and 14 or 12,x and P.line or P.panel,x and P.paper or P.dim,tap(function() if not K.busy then K.put(x) end end)) b.Name="PayChip"..i end
        y+=u.tall and 108 or 54 local can=K.sum>=Pay.MIN and not K.busy and not (d and d.shut) and q.Parent local sure=K.sure and os.clock()-K.sure<6
        button(p,0,y,w,54,K.busy and K.sum>0 and "ПЕРЕДАЁМ…" or sure and "ТОЧНО? НАЖМИТЕ ЕЩЁ РАЗ" or K.sum>0 and "ПЕРЕДАТЬ "..cash(K.sum) or "ВЫБЕРИТЕ СУММУ",16,can and (sure and P.mint or P.amber) or P.line,can and P.ink or P.dim,tap(function() if can then K.send() end end)).Name="PaySend"
        y+=62 para(p,4,y,w-8,max(20,h-y),"Вернуть перевод нельзя. Не платите тем, кто обещает «удвоить» деньги или дать Robux.",12,P.dim).Name="PayWarn"
    end
    return K
end
return Pay
