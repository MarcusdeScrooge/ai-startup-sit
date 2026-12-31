-- R147. Keys. A player gives the keys of his garage to a friend, or to his whole gang: they may take any of his cars, with its colour, its
-- upgrades and its plate, as long as he is in the city himself. The car stays his: nobody can sell it, change it or keep it. Whenever
-- he wants it back, he simply takes it: whoever drives it is asked to get out.
local Loan={MOST=40}
local V=Vector3.new
local floor,max,min=math.floor,math.max,math.min
-- c: R,store,players(),life(p),byId(id) -> i,motor,owns(p,id),touch(p),stars(p),rootOf(p),give(p,id,pos,yaw),mates(p,q),out(p) puts a driver out of his car,note(p,text),Motors
function Loan.server(c)
    local Http=game:GetService("HttpService") local S={with={}} -- with: borrower -> {q=owner,id=}
    local function shelf(p) local l=c.life(p) if not l then return end l.keys=type(l.keys)=="table" and l.keys or {} return l.keys end
    local function find(uid) for _,q in ipairs(c.players()) do if q.UserId==uid then return q end end end
    function S.may(p,q) -- has q given his keys to p
        local k=q~=p and shelf(q) if not k then return false end return k["u"..p.UserId]==true or k.gang==true and c.mates(p,q)==true
    end
    function S.who(q,id) for p,o in pairs(S.with) do if o.q==q and o.id==id then return p end end end
    function S.cars(q)
        local t={} for i,m in ipairs(c.Motors) do if m.id and not m.street and not m.duty and not m.cannon and c.owns(q,m.id) and m.asset then t[#t+1]={id=m.id,i=i,p=m.price or 0} end end table.sort(t,function(a,b) return a.p>b.p end) return t
    end
    function S.view(p)
        local k=shelf(p) or {} local t={gang=k.gang==true,keys={},cars={}} for name,v in pairs(k) do local u=v==true and name:match("^u(%d+)$") if u then t.keys[#t.keys+1]=tonumber(u) end end
        for _,q in ipairs(c.players()) do if S.may(p,q) then for _,o in ipairs(S.cars(q)) do if #t.cars<Loan.MOST then local by=S.who(q,o.id) t.cars[#t.cars+1]={u=q.UserId,n=q.DisplayName,i=o.i,id=o.id,own=q:GetAttribute("NYDOwnDriving")==o.id or nil,by=by and by.DisplayName or nil} end end end end
        local o=S.with[p] if o then t.now={n=o.q.DisplayName,id=o.id} end local mine=0 for _,o_ in pairs(S.with) do if o_.q==p then mine+=1 end end t.lent=mine return t
    end
    local function forget(p) if S.with[p] then S.with[p]=nil if p.Parent then p:SetAttribute("Loan",nil) end end end
    function S.recall(p,why) -- the car goes back to its owner
        local o=S.with[p] if not o then return end forget(p)
        if p.Parent and p:GetAttribute("NYDOwnDriving")==o.id then c.out(p) p:SetAttribute("NYDOwnDriving",nil) p:SetAttribute("NoCar",true) c.note(p,why or ("ХОЗЯИН ЗАБРАЛ МАШИНУ: "..o.q.DisplayName)) end return true
    end
    function S.mods(p,id) local o=S.with[p] if o and o.id==id and o.q.Parent then local l=c.life(o.q) return l and type(l.mods)=="table" and l.mods[id] or nil,o.q end end
    -- the owner takes the car himself (module Estate tells)
    function S.taken(q,id) local p=S.who(q,id) if p then S.recall(p) end end
    local function road(p)
        local r=c.rootOf(p) if not r then return end local e,_,t=c.R.near(r.Position.X,r.Position.Z) if not e then return end local x,z=e.a.x+e.dx*t,e.a.z+e.dz*t
        if ((x-r.Position.X)^2+(z-r.Position.Z)^2)^.5>110 then return end local ox,oz=r.Position.X-x,r.Position.Z-z local s=(ox*-e.dz+oz*e.dx)>=0 and 1 or -1 -- the side he stands on
        local hx,hz=e.dx*s,e.dz*s local off=max(6,(e.curb or 20)-6) return V(x-e.dz*s*off,(e.a.y or 0)+(e.grade or 0)*t,z+e.dx*s*off),math.atan2(hx,-hz)
    end S.road=road
    local ops={}
    function ops.view(p) return S.view(p) end
    function ops.key(p,uid,on)
        local k=shelf(p) local q=type(uid)=="number" and find(uid) if not k or not q or q==p then local t=S.view(p) t.why="Игрок уже вышел" return t end
        k["u"..uid]=on==true or nil c.touch(p) if on==true then c.note(q,p.DisplayName.." ДАЛ ВАМ КЛЮЧИ ОТ СВОИХ МАШИН  •  ТЕЛЕФОН, ЛЮДИ, КЛЮЧИ") elseif S.with[q] and S.with[q].q==p and not S.may(q,p) then S.recall(q) end
        local t=S.view(p) t.ok=true t.why=on==true and q.DisplayName.." берёт ваши машины" or "Ключи у "..q.DisplayName.." забраны" return t
    end
    function ops.gang(p,on) local k=shelf(p) if not k then return S.view(p) end k.gang=on==true or nil c.touch(p) if on~=true then for q,o in pairs(S.with) do if o.q==p and not S.may(q,p) then S.recall(q) end end end local t=S.view(p) t.ok=true t.why=on==true and "Вся банда берёт ваши машины" or "Банда без ключей" return t end
    function ops.take(p,uid,id)
        local function no(s) local t=S.view(p) t.why=s return t end
        local q=type(uid)=="number" and find(uid) if not q or not S.may(p,q) then return no("Ключей больше нет") end if type(id)~="string" or not c.owns(q,id) then return no("Этой машины у него нет") end
        local ok=false for _,o in ipairs(S.cars(q)) do ok=ok or o.id==id end if not ok then return no("Эту машину не дают") end
        if q:GetAttribute("NYDOwnDriving")==id and not q:GetAttribute("NoCar") then return no("Хозяин сейчас сам на ней") end local by=S.who(q,id) if by and by~=p then return no("На ней уже "..by.DisplayName) end
        if p:GetAttribute("OnFoot")~=true or p:GetAttribute("InStore") or p:GetAttribute("InApartment") or p:GetAttribute("InParking") or p:GetAttribute("Jail") or p:GetAttribute("Ride") or p:GetAttribute("Studio") then return no("Выйдите на улицу пешком") end
        if c.stars(p)>0 then return no("Сначала оторвитесь от полиции") end local pos,yaw=road(p) if not pos then return no("Подойдите к дороге") end
        forget(p) if not c.give(p,id,pos,yaw) then return no("Не получилось") end
        local l=c.life(q) local mods=l and type(l.mods)=="table" and type(l.mods[id])=="table" and l.mods[id] or nil local on=mods and type(mods.on)=="table" and table.clone(mods.on) or {} if mods and type(mods.tag)=="string" then on.tag=mods.tag end
        local paint=l and type(l.paint)=="table" and type(l.paint[id])=="table" and l.paint[id] or nil S.with[p]={q=q,id=id} p:SetAttribute("Loan",Http:JSONEncode({u=q.UserId,n=q.DisplayName,id=id,mods=on,paint=paint and paint[1],rims=paint and paint[2]}))
        c.note(q,p.DisplayName.." ВЗЯЛ ВАШУ МАШИНУ") local t=S.view(p) t.ok=true t.took=true return t
    end
    function ops.back(p) S.recall(p,"МАШИНА ВЕРНУЛАСЬ К ХОЗЯИНУ") local t=S.view(p) t.ok=true return t end
    local clock=setmetatable({},{__mode="k"})
    function S.ask(p,op,a,b) if type(op)~="string" or not ops[op] then return end local t=os.clock() if op~="view" and t-(clock[p] or -9)<.5 then local v=S.view(p) v.why="Секунду…" return v end clock[p]=t return ops[op](p,a,b) end
    local net=Instance.new("RemoteFunction") net.Name="LoanNet" net.OnServerInvoke=function(p,...) local ok,r=pcall(S.ask,p,...) if not ok then warn("[NYD] keys: "..tostring(r)) return {why="Не получилось",keys={},cars={}} end return r end net.Parent=c.store
    function S.watch(p) p:GetAttributeChangedSignal("NYDOwnDriving"):Connect(function() local o=S.with[p] if o and p:GetAttribute("NYDOwnDriving")~=o.id then forget(p) end end) end
    function S.gone(p) forget(p) for q,o in pairs(S.with) do if o.q==p then S.recall(q,"ХОЗЯИН УШЁЛ ИЗ ГОРОДА  •  МАШИНА ТОЖЕ") end end end
    return S
end
-- c: G,player,Players,Motors,store,say(a,b,sec,color)
function Loan.client(c)
    local G,player,Motors=c.G,c.player,c.Motors local Http=game:GetService("HttpService") local K={} local memo,made=setmetatable({},{__mode="k"}),setmetatable({},{__mode="k"})
    function G.loanOf(who,id) -- the borrowed car somebody drives: {u,n,id,mods,paint,rims}
        local raw=who and who:GetAttribute("Loan") if type(raw)~="string" then return nil end
        if memo[who]~=raw then memo[who]=raw local ok,t=pcall(function() return Http:JSONDecode(raw) end) made[who]=ok and type(t)=="table" and t or false end
        local t=made[who] return t and t.id==id and t or nil
    end
    local redraw
    function K.ask(op,a,b)
        if K.busy then return end K.busy=true
        task.spawn(function() local net=c.store:FindFirstChild("LoanNet") local ok,r=pcall(function() return net and net:InvokeServer(op,a,b) end) K.busy=nil K.fresh=os.clock()
            if ok and type(r)=="table" then K.data=r if r.why then K.notice=r.why K.good=r.ok K.at=os.clock() end if r.took and K.shut then K.shut() end else K.notice="Нет связи. Ещё раз" K.good=false K.at=os.clock() end if redraw then redraw() end end)
    end
    -- u: the tools of the phone, as for the page of the gang
    function K.page(p,w,h,u)
        redraw=u.draw K.shut=u.close local box,text,para,button,scroll=u.box,u.text,u.para,u.button,u.scroll local P=u.colors
        if not K.fresh or os.clock()-K.fresh>10 then if not K.busy then K.fresh=os.clock() K.ask("view") end end local d=K.data if not d then para(p,6,10,w-12,40,"Проверяем, у кого какие ключи…",14,P.dim) return end
        local note=K.at and os.clock()-K.at<6 and K.notice or nil
        local card=box(p,0,0,w,62,P.panel,0,14) card.Name="KeysCard" text(card,14,7,w-170,20,"КЛЮЧИ ОТ МАШИН",15,P.paper,u.left,u.heavy) text(card,14,30,w-170,26,note or "Друг берёт вашу машину, пока вы в городе",12,note and (K.good and P.mint or P.amber) or P.dim,u.left).Name="KeysNote"
        button(card,w-150,10,140,42,d.gang and "БАНДА: ЕСТЬ" or "ВСЕЙ БАНДЕ",12,d.gang and P.mint or P.line,d.gang and P.ink or P.paper,function() K.ask("gang",not d.gang) end).Name="KeysGang"
        local has={} for _,q in ipairs(d.keys or {}) do has[q]=true end local people={} for _,q in ipairs(c.Players:GetPlayers()) do if q~=player then people[#people+1]=q end end table.sort(people,function(a,b) return a.DisplayName<b.DisplayName end)
        local cars=d.cars or {} local total=(#cars>0 and 28+#cars*52+8 or 0)+28+max(1,#people)*52 local list=scroll(p,0,70,w,h-70,total) list.Name="KeysList" local y=0
        if #cars>0 then
            text(list,4,y,w-24,24,"МАШИНЫ, КОТОРЫЕ ВАМ ДАЮТ",12,P.amber,u.left,u.heavy) y+=28
            for i,q in ipairs(cars) do local m=Motors[q.i] or {} local r=box(list,0,y,w-12,46,P.panel,0,12) text(r,12,4,w-170,20,(m.title or m.name or "").." "..(m.series or ""),14,P.paper,u.left,u.heavy) local now=d.now and d.now.id==q.id and d.now.n==q.n
                text(r,12,24,w-170,17,q.own and q.n.." сам на ней" or q.by and not now and "На ней "..q.by or "Хозяин: "..q.n,11,P.dim) local free=not q.own and (not q.by or now)
                button(r,w-134,5,112,36,now and "ВЕРНУТЬ" or free and "ВЗЯТЬ" or "ЗАНЯТА",12,now and P.line or free and P.amber or P.line,now and P.paper or free and P.ink or P.dim,function() if now then K.ask("back") elseif free then K.ask("take",q.u,q.id) end end).Name="KeysTake"..i y+=52 end y+=8
        end
        text(list,4,y,w-24,24,"КОМУ ДАТЬ СВОИ КЛЮЧИ",12,P.amber,u.left,u.heavy) y+=28
        if #people==0 then para(list,6,y,w-24,46,"В городе пока никого, кроме вас. Позовите друзей.",13,P.dim) end
        for _,q in ipairs(people) do local on=has[q.UserId]==true local r=box(list,0,y,w-12,46,P.panel,0,12) text(r,12,4,w-170,20,q.DisplayName,14,P.paper,u.left,u.heavy) text(r,12,24,w-170,17,on and "Берёт ваши машины" or "Без ключей",11,on and P.mint or P.dim)
            button(r,w-134,5,112,36,on and "ЗАБРАТЬ" or "ДАТЬ КЛЮЧИ",11,on and P.line or P.amber,on and P.paper or P.ink,function() K.ask("key",q.UserId,not on) end).Name="KeysGive"..q.UserId y+=52 end
    end
    return K
end
return Loan
