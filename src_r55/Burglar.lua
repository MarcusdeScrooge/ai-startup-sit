-- R108. HOUSE BURGLARY in MAPLE HILLS. Every house of the suburb has a lock, an alarm, people and things worth taking. The order of a job:
-- pick the lock (module Lock), find the panel in the hall before the alarm goes off, take what fits into the bag, carry the safe to one's own
-- car, sell everything to the fence. Whoever sleeps in the house hears steps: the bar fills when one runs and stands still when one crouches.
-- Whoever is away comes back. Nobody in the house can be hurt: the owner shouts, runs and calls the police.
-- The server decides (positions, noise, things, money); the device swings the door, shows the rooms, the bar and the things.
local Burglar={}
local V,C,A=Vector3.new,CFrame.new,CFrame.Angles
local M=Enum.Material
local pi,sin,cos,abs,min,max,floor,ceil,clamp,sqrt=math.pi,math.sin,math.cos,math.abs,math.min,math.max,math.floor,math.ceil,math.clamp,math.sqrt
Burglar.COOL=540 -- a robbed house is guarded so long
Burglar.ALARM=46 -- seconds from the door to the alarm, unless somebody finds the panel
Burglar.STAY=230 -- then the neighbours have noticed
Burglar.BAG=4
Burglar.BOOT=8 -- R170: so many bags, safes and crates go into the boot of any car
Burglar.BACK={85,135} -- when the owners of an empty house come home
Burglar.TIP={every=480,k=1.8}
Burglar.DUO=1.15
-- what lies where. The places are marks of the baked rooms (room_ranch, room_casa); sum: from, to; n: noise
Burglar.LOOT={
    ranch={{at="loot1",name="ИГРОВАЯ ПРИСТАВКА",sum={420,760},n=9,prop="console"},{at="loot2",name="ШКАТУЛКА С УКРАШЕНИЯМИ",sum={800,1500},n=6,prop="box"},{at="loot3",name="СТОЛОВОЕ СЕРЕБРО",sum={350,650},n=15,prop="silver"},
        {at="loot4",name="КОШЕЛЁК И КЛЮЧИ",sum={180,420},n=4,prop="wallet"},{at="loot5",name="ЧАСЫ CORONEX",sum={1300,2400},n=12,prop="watch"},{at="loot6",name="НОУТБУК",sum={600,1000},n=7,prop="laptop"},
        {pos=V(21.1,1.1,-5.6),name="СЕЙФ",sum={1800,5200},n=20,prop="safe",big=true}},
    casa={{at="loot1",name="ВАЗА СТАРОГО МАСТЕРА",sum={1300,2300},n=9,prop="vase"},{at="loot2",name="КОЛЛЕКЦИЯ МОНЕТ",sum={700,1300},n=6,prop="box"},{at="loot3",name="СТОЛОВОЕ СЕРЕБРО",sum={350,650},n=15,prop="silver"},
        {at="loot4",name="КОШЕЛЁК И КЛЮЧИ",sum={180,420},n=4,prop="wallet"},{at="loot5",name="ЧАСЫ MERIDIAN",sum={1300,2400},n=12,prop="watch"},{at="loot6",name="НОУТБУК",sum={600,1000},n=7,prop="laptop"},
        {pos=V(-15.9,1.1,-14.6),name="СЕЙФ",sum={1800,5200},n=20,prop="safe",big=true}},
    -- R172: the town houses beside the park: two floors, a picture over the chimney that is carried like a crate
    town={{at="loot1",name="ШКАТУЛКА С УКРАШЕНИЯМИ",sum={1400,2600},n=6,prop="box"},{at="loot2",name="СТОЛОВОЕ СЕРЕБРО",sum={700,1200},n=15,prop="silver"},{at="loot3",name="КОЛЛЕКЦИЯ МОНЕТ",sum={900,1800},n=6,prop="box"},
        {at="loot4",name="ВАЗА СТАРОГО МАСТЕРА",sum={1100,2000},n=9,prop="vase"},{at="loot5",name="ЧАСЫ MERIDIAN",sum={2200,4200},n=12,prop="watch"},{at="loot6",name="НОУТБУК",sum={600,1000},n=7,prop="laptop"},
        {at="safe",name="СЕЙФ",sum={3000,7600},n=20,prop="safe",big=true},{at="loot8",name="КАРТИНА В ЗОЛОТОЙ РАМЕ",sum={2600,5800},n=14,prop="picture",crate="art"}}}
Burglar.PANEL={ranch=V(6.9,4.6,17.45),casa=V(.2,4.6,16.4),town=V(8.75,5.9,17.05)} -- beside the door, inside
Burglar.BED={ranch=V(18.4,4.4,11.4),casa=V(-17.4,4.4,10.6),town=V(-5.4,17.2,9.8)}
Burglar.SIZE={ranch=V(50,11,36),casa=V(48,11.6,34),town=V(19.6,23.8,42.4)} Burglar.MID={town=V(0,0,-3)}
-- R172: the houses of the suburb and after them the town houses (module Stoops): one list, one number each
function Burglar.all(R) local t=table.clone(R.hills.HOUSES) for _,h in ipairs(require(script.Parent:WaitForChild("Stoops")).list(R)) do t[#t+1]=h end return t end
function Burglar.marks(rooms,h) if h.town then return h.data.marks end return rooms.DATA["house_"..h.kind].marks end
function Burglar.room(h) return h.town and "room_"..h.kind or "room_"..Burglar.base(h.kind) end
function Burglar.named(h) return h.title or "ДОМ "..Burglar.number(h) end
function Burglar.base(kind) if kind:sub(1,4)=="town" then return "town" end return kind:sub(1,4)=="casa" and "casa" or "ranch" end
function Burglar.place(X,h) return C(X+h.x,h.y,h.z)*A(0,h.yaw,0) end
function Burglar.inside(h,cf,pos,m) local s=Burglar.SIZE[Burglar.base(h.kind)] local p=cf:PointToObjectSpace(pos)-(Burglar.MID[Burglar.base(h.kind)] or V(0,0,0)) return abs(p.X)<s.X/2+(m or 0) and abs(p.Z)<s.Z/2+(m or 0) and p.Y>-2 and p.Y<s.Y+1 end
function Burglar.spot(rooms,h,item) if item.pos then return item.pos end local d=rooms.DATA[Burglar.room(h)] local m=d and d.marks[item.at] return m and V(m[1],m[2],m[3]) or V(0,3,0) end
function Burglar.about(x,z) return z<-1200 or require(script.Parent:WaitForChild("Stoops")).near(x,z,120) end -- is there a house to rob near by
function Burglar.steps(speed) return speed>17.5 and 17 or speed>9.6 and 4.6 or speed>2 and .9 or -5 end -- noise a second
function Burglar.number(h) return h.id*2+(h.row%2==0 and 1 or 0) end
-- ===================================================================== server
-- c: R,store,players(),rootOf(p),profile,carAt,stars(p),wanted(p,n),officer(p),touch(p),earn(p,sum,why),fade(p,kind,sum),note(p,text),event(p,kind),fences={Vector3…}
function Burglar.server(c)
    local X=c.R.origin local Hills=c.R.hills local Rooms=require(script.Parent:WaitForChild("Rooms")) local S={h={},loot={},try={},was={},worn={}} local rnd=Random.new() S.rnd=rnd
    local net=Instance.new("RemoteEvent") net.Name="BurglarNet" net.Parent=c.store S.net=net local function tell(p,...) if c.tell then c.tell(p,...) else net:FireClient(p,...) end end
    local clock=c.now or function() return workspace:GetServerTimeNow() end S.clock=clock
    local ALL=Burglar.all(c.R) for _,h in ipairs(ALL) do S.h[h.id]={h=h,cf=Burglar.place(X,h),st="closed"} end
    local function show() local t={} for id,e in pairs(S.h) do if e.st~="closed" then t[#t+1]=id..(e.st=="open" and "o" or "g") end end table.sort(t) workspace:SetAttribute("NYDHouses",table.concat(t,";")) end S.show=show
    local function shelf(p) local pr=c.profile[p] if not pr then return end if type(pr.life)~="table" then pr.life={} end if type(pr.life.homes)~="table" then pr.life.homes={} end return pr.life.homes end S.state=shelf
    -- who sleeps and who is out: changes every ten minutes, the same for everybody
    function S.asleep(id,now) local k=floor((now or clock())/600) return (id*7919+k*104729)%100<58 end
    function S.level(id) return 1+(id*31)%5%3 end -- the lock: 1..3
    local function to(e,...) for p in pairs(e.who) do if p.Parent then tell(p,...) end end end
    local function list(e) local t={} for i,q in ipairs(e.items) do t[i]=q end return t end
    function S.where(p) local r=c.rootOf(p) if not r or p:GetAttribute("OnFoot")~=true or p:GetAttribute("Jail") then return nil end return r.Position,r end
    local function level(a,b) return ((a-b)*V(1,0,1)).Magnitude end
    local function hatch(e,at) local m=e.h.west and Burglar.marks(Rooms,e.h).hatch return m~=nil and (e.cf*V(m[1],m[2],m[3])-at).Magnitude<12 end -- R172: on the roof, beside the hatch
    function S.pick(p,id,via)
        local e=S.h[id] local at=S.where(p) if not e or not at then return end if c.officer(p) then c.note(p,"ВЫ НА СЛУЖБЕ") return end if e.st=="open" then return end if e.st=="guarded" then c.note(p,"ДОМ ПОД ОХРАНОЙ, ПОПРОБУЙТЕ ДРУГОЙ") return end
        via=via=="hatch" and "hatch" or nil if via then if not hatch(e,at) then return end else local d=Burglar.marks(Rooms,e.h).door if level(e.cf*V(d[1],0,d[3]),at)>13 or abs(at.Y-e.cf.Y)>14 then return end end
        if S.loot[p] and S.loot[p].hand then c.note(p,"РУКИ ЗАНЯТЫ") return end S.try[p]={id=id,t=clock(),via=via} tell(p,"pick",id,S.level(id),S.asleep(id)) return true
    end
    function S.result(p,ok)
        local t=S.try[p] S.try[p]=nil if not t then return end local e=S.h[t.id] local at=S.where(p) local now=clock() if not at or not e or level(e.cf.Position,at)>48 or now-t.t<1 or now-t.t>150 then return end if e.st=="guarded" then return end
        if e.st=="open" then return true end
        if ok~=true then e.st="guarded" e.till=now+170 e.ring=now show() c.wanted(p,1) tell(p,"ring",t.id) return false end
        S.open(t.id,p,now,t.via) if t.via and S.down then S.down(p,t.id) end return true
    end
    function S.open(id,p,now,via) -- R172: through the hatch one comes in behind the alarm
        local e=S.h[id] e.st="open" e.t0=now e.alarm=now+Burglar.ALARM e.quiet=via~=nil or nil e.ring=nil e.noise=0 e.call=nil e.called=nil e.awake=nil e.empty=nil e.who={} e.seen={} e.last={} e.sleep=S.asleep(id,now) e.back=not e.sleep and now+rnd:NextNumber(Burglar.BACK[1],Burglar.BACK[2]) or nil e.tip=S.tip and S.tip.id==id and Burglar.TIP.k or 1 e.k=e.tip*(e.h.k or 1)
        e.items={} for i,q in ipairs(Burglar.LOOT[Burglar.base(e.h.kind)]) do e.items[i]=true end if rnd:NextNumber()<.45 then e.items[7]=false end -- not every house has a safe
        e.who[p]=true e.seen[p]=now show() tell(p,"enter",id,e.sleep,e.quiet and 0 or e.alarm,list(e),e.tip) return e
    end
    function S.join(p,e,now) e.who[p]=true tell(p,"enter",e.h.id,e.sleep,e.quiet and 0 or e.alarm,list(e),e.tip) end
    local function call(e,now) if e.called then return end e.called=true for p,t in pairs(e.seen) do if p.Parent and now-t<22 and not c.officer(p) then c.wanted(p,2) end end end
    function S.close(e,now) e.st="guarded" e.till=now+Burglar.COOL to(e,"leave",e.h.id) e.who={} show() end
    function S.take(p,i)
        local at=S.where(p) if not at then return end local e for _,q in pairs(S.h) do if q.st=="open" and q.who[p] and Burglar.inside(q.h,q.cf,at,1) then e=q break end end if not e or type(i)~="number" or not e.items[i] then return end
        local base=Burglar.base(e.h.kind) local q=Burglar.LOOT[base][i] local w=e.cf*Burglar.spot(Rooms,e.h,q) if level(w,at)>8.5 or abs(w.Y-at.Y)>7 then return end
        local L=S.loot[p] or {items={},sum=0} S.loot[p]=L if L.hand then c.note(p,"РУКИ ЗАНЯТЫ: СНАЧАЛА СЕЙФ В МАШИНУ") return end if not q.big and not q.crate and #L.items>=Burglar.BAG then c.note(p,"СУМКА ПОЛНАЯ") return end
        local n=0 for _ in pairs(e.who) do n+=1 end local sum=floor(rnd:NextNumber(q.sum[1],q.sum[2])*e.k*(n>1 and Burglar.DUO or 1)/10+.5)*10 e.items[i]=false e.noise+=q.n
        if q.crate then to(e,"gone",e.h.id,i) return S.carry(p,q.crate,q.name,sum) end
        if q.big then L.hand=sum p:SetAttribute("Carry","safe") S.gear(p,true) else L.items[#L.items+1]={q.name,sum} L.sum+=sum end
        to(e,"gone",e.h.id,i) tell(p,"got",q.name,q.big and 0 or sum,#L.items,L.sum,q.big==true) S.sack(p) return true
    end
    function S.quiet(p) local at=S.where(p) if not at then return end for _,e in pairs(S.h) do if e.st=="open" and e.who[p] and not e.quiet and not e.ring then local w=e.cf*Burglar.PANEL[Burglar.base(e.h.kind)] if ((w-at)*V(1,0,1)).Magnitude<8 then e.quiet=true to(e,"quiet",e.h.id) return true end end end end
    -- the safe in his arms, seen by everybody
    local function dressed(p,name,asset,at,scale) -- a baked thing welded to his body
        local ch=p.Character local root=ch and ch:FindFirstChild("HumanoidRootPart") local old=ch and ch:FindFirstChild(name) if old then old:Destroy() end if not root or not asset then return end
        local shelf=game:GetService("ReplicatedStorage"):FindFirstChild("NYDAssets") local src=shelf and shelf:FindFirstChild(asset) if not src then return false end
        local m=Instance.new("Model") m.Name=name if Rooms.dress(m,src,C())==0 then m:Destroy() return false end m.WorldPivot=C() if scale then m:ScaleTo(scale) end m:PivotTo(root.CFrame*at)
        for _,b in ipairs(m:GetDescendants()) do if b:IsA("BasePart") then b.Anchored=false b.CanCollide=false b.CanTouch=false b.CanQuery=false b.Massless=true local w=Instance.new("WeldConstraint") w.Part0=root w.Part1=b w.Parent=b end end m.Parent=ch return true
    end S.dressed=dressed
    function S.sack(p) local L=S.loot[p] local on=L and #L.items>0 if (S.worn[p]==true)~=(on==true) or on and p.Character and not p.Character:FindFirstChild("LootBag") then S.worn[p]=on or nil if on then dressed(p,"LootBag","loot_bag",C(-.1,-.35,1.05)*A(0,0,.5),.8) else local old=p.Character and p.Character:FindFirstChild("LootBag") if old then old:Destroy() end end end end
    function S.gear(p,on,kind) local ch=p.Character local old=ch and ch:FindFirstChild("BurglarSafe") if old then old:Destroy() end if not on or not ch then return end local root=ch:FindFirstChild("HumanoidRootPart") if not root then return end
        if kind and dressed(p,"BurglarSafe","crate_"..kind,C(0,-1.1,-1.75)) then return end
        local m=Instance.new("Model") m.Name="BurglarSafe" for _,q in ipairs({{V(2.1,2,1.7),C(0,.1,-1.75),0x3C444E},{V(1.7,1.6,.1),C(0,.1,-2.62),0x555F6B},{V(.6,.6,.16),C(.3,.1,-2.72),0xC9A052}}) do local b=Instance.new("Part") b.Size=q[1] b.Color=Color3.fromRGB(floor(q[3]/65536)%256,floor(q[3]/256)%256,q[3]%256) b.Material=M.Metal b.CanCollide=false b.CanTouch=false b.CanQuery=false b.Massless=true b.CFrame=root.CFrame*q[2] local w=Instance.new("WeldConstraint") w.Part0=root w.Part1=b w.Parent=b b.Parent=m end m.Parent=ch end
    -- R170: into the boot goes what is in his hands, else the bag from his back (a new empty one is on his shoulder at once)
    function S.boot(L) local n,sum,safe,t=0,0,0,{} for _,q in ipairs(L.boot or {}) do n+=1 if q.k=="safe" then safe+=q.sum else sum+=q.sum end t[n]=q.k=="crate" and q.kind or q.k end return n,sum,safe,table.concat(t,",") end
    function S.carry(p,kind,name,sum) local L=S.loot[p] or {items={},sum=0} S.loot[p]=L if L.hand then c.note(p,"РУКИ ЗАНЯТЫ") return false end L.hand=sum L.what={k="crate",kind=kind,name=name} p:SetAttribute("Carry","crate") S.gear(p,true,kind) tell(p,"lift",name,kind,sum) return true end
    function S.trunk(p)
        local L=S.loot[p] local at=S.where(p) local car=c.carAt[p] if not L or not (L.hand or #L.items>0) or not at or not car or p:GetAttribute("NoCar") or ((car-at)*V(1,0,1)).Magnitude>17 then return end
        L.boot=L.boot or {} if #L.boot>=Burglar.BOOT then c.note(p,"БАГАЖНИК ПОЛОН: ВЕЗИТЕ СКУПЩИКУ") return end local q
        if L.hand then q=L.what or {k="safe",name="СЕЙФ"} q.sum=L.hand L.hand=nil L.what=nil p:SetAttribute("Carry",nil) S.gear(p,false) else q={k="bag",name="СУМКА",sum=L.sum,n=#L.items} L.items={} L.sum=0 end
        L.boot[#L.boot+1]=q L.safe=nil for _,b in ipairs(L.boot) do if b.k=="safe" then L.safe=(L.safe or 0)+b.sum end end local n,sum,_,list=S.boot(L) tell(p,"trunk",L.sum,#L.items,q.k=="crate" and q.kind or q.k,n,sum,list) S.sack(p) return true
    end
    function S.drop(p,why) local L=S.loot[p] if not L then return end S.loot[p]=nil p:SetAttribute("Carry",nil) S.gear(p,false) S.sack(p) if #L.items>0 or L.boot and #L.boot>0 or L.hand then tell(p,"lost",why) end end
    function S.sell(p,now)
        local L=S.loot[p] local n,inside,safe=0,0,0 if L then n,inside,safe=S.boot(L) end if not L or (#L.items==0 and n==0) then return end local sum=L.sum+inside+safe local paid=sum if c.fade then paid=c.fade(p,"burglary",sum) or sum end S.loot[p]=L.hand and {items={},sum=0,hand=L.hand,what=L.what} or nil S.sack(p) paid=c.earn(p,paid,"burglary") or paid
        local b=shelf(p) if b then b.n=(b.n or 0)+1 b.sum=(b.sum or 0)+paid if paid>(b.best or 0) then b.best=paid end end c.touch(p) if c.event then c.event(p,"burglary") end tell(p,"sold",paid,safe,b and b.n or 1) return paid
    end
    function S.newTip(now) local id repeat id=rnd:NextInteger(1,#ALL) until S.h[id].st=="closed" and not (S.tip and S.tip.id==id) S.tip={id=id,till=now+Burglar.TIP.every} workspace:SetAttribute("NYDTip",id) for _,p in ipairs(c.players()) do local at=c.carAt[p] or (S.where(p)) if at and Burglar.about(at.X-X,at.Z) then tell(p,"tip",id) end end end
    function S.tick(now,dt)
        if not S.tip or now>=S.tip.till or S.h[S.tip.id].st=="guarded" then S.newTip(now) end
        for id,e in pairs(S.h) do
            if e.st=="guarded" then if now>=e.till then e.st="closed" show() end
            elseif e.st=="open" then
                local n=0 for _,p in ipairs(c.players()) do local at=S.where(p) if at and level(at,e.cf.Position)<60 and Burglar.inside(e.h,e.cf,at) and not c.officer(p) then
                    if not e.who[p] then S.join(p,e,now) end n+=1 e.seen[p]=now local was=e.last[p] e.last[p]=at if was then local v=((at-was)*V(1,0,1)).Magnitude/max(dt,.05) if v<60 and e.sleep and not e.awake then e.noise=max(0,e.noise+Burglar.steps(v)*dt) end end
                else e.last[p]=nil if e.who[p] and (not at or level(at,e.cf.Position)>75 or e.h.town and at.Y>45) then e.who[p]=nil tell(p,"leave",id) end end end
                for p in pairs(e.who) do if not p.Parent then e.who[p]=nil end end
                if e.sleep and not e.awake and e.noise>=100 then e.awake=now e.call=now+9 to(e,"wake",id) end
                if e.back and not e.awake and now>=e.back and n>0 then e.awake=now e.call=now+11 to(e,"back",id) end
                if not e.quiet and not e.ring and now>=e.alarm then e.ring=now to(e,"ring",id) call(e,now) end
                if e.call and now>=e.call and not e.called then call(e,now) to(e,"called",id) end
                if now-e.t0>Burglar.STAY and not e.called then call(e,now) to(e,"called",id) end
                if n>0 then e.empty=nil if e.shown~=floor(e.noise/4) then e.shown=floor(e.noise/4) to(e,"noise",clamp(e.noise,0,100)) end else e.empty=(e.empty or 0)+dt if e.empty>(e.ring and 25 or 40) then S.close(e,now) end end
            end
        end
        for p,L in pairs(S.loot) do if not p.Parent then S.loot[p]=nil else
            if p:GetAttribute("Jail") then S.drop(p,"jail") elseif (#L.items>0 or L.boot and #L.boot>0) then if L.hand==nil and now-(L.looked or 0)>2 then L.looked=now S.sack(p) end local at=S.where(p) or p:GetAttribute("OnFoot")~=true and c.carAt[p] if at then for _,f in ipairs(c.fences) do if ((f-at)*V(1,0,1)).Magnitude<44 then if c.stars(p)>0 then if now-(L.told or 0)>12 then L.told=now c.note(p,"СКУПЩИК: СНАЧАЛА ОТОРВИТЕСЬ ОТ ПОЛИЦИИ") end else S.sell(p,now) end break end end end end end end
    end
    S.last=clock() function S.beat() local now=clock() local dt=clamp(now-S.last,.05,1) S.last=now S.tick(now,dt) end
    task.spawn(function() while true do task.wait(.25) local ok,err=pcall(function() S.beat() end) if not ok then warn("[NYD] burglar: "..tostring(err)) task.wait(4) end end end)
    local busy=setmetatable({},{__mode="k"})
    net.OnServerEvent:Connect(function(p,op,a,b) local t=os.clock() if t-(busy[p] or 0)<.12 then return end busy[p]=t
        if op=="pick" and type(a)=="number" then S.pick(p,a,b) elseif op=="result" then if a=="left" then S.try[p]=nil else S.result(p,a==true) end elseif op=="take" then S.take(p,a) elseif op=="quiet" then S.quiet(p) elseif op=="trunk" then S.trunk(p) elseif op=="hello" then local b=shelf(p) tell(p,"hello",b and b.n or 0) end end)
    workspace:SetAttribute("NYDHouses","")
    return S
end
-- ===================================================================== on the device
-- c: G,R,player,street,Park,Rooms,Peds,store,input,say(a,b,sec,color),chime(),go(q),carPos() -> Vector3,yaw of his own car,fences,sound(looped,part) -> alarm
function Burglar.client(c)
    local G,R,player,street=c.G,c.R,c.player,c.street local X=R.origin local part=c.Park.part local H=Burglar.all(R)
    local function rgb(h) return Color3.fromRGB(floor(h/65536)%256,floor(h/256)%256,h%256) end local function cash(n) return "$"..tostring(floor(n)):reverse():gsub("(%d%d%d)","%1,"):reverse():gsub("^,","") end
    local K={state={},rooms={},bag=0,sum=0} local top=Instance.new("Folder") top.Name="NYDBurglar" top.Parent=workspace K.top=top local net local shelf=game:GetService("ReplicatedStorage"):WaitForChild("NYDAssets",30)
    local clock=c.now or function() return workspace:GetServerTimeNow() end local function send(...) if net then net:FireServer(...) end end K.send=send
    local AMBER,RED,GREEN,PAPER,INK,LINE=0xFFB03A,0xFF5A4A,0x86E58C,0xF4F8FC,0x0C1118,0x2B3645
    local function named(id) return Burglar.named(H[id]) end
    -- ===== a prompt that stands where it is wanted
    local function prompt(name,reach,hold) local p=part(top,C(0,-900,0),V(1,1,1),0,nil,{alpha=1}) p.Name=name local q=Instance.new("ProximityPrompt") q.Name=name q.MaxActivationDistance=reach q.HoldDuration=hold q.RequiresLineOfSight=false q.Style=Enum.ProximityPromptStyle.Custom q.Enabled=false q.Parent=p return q,p end
    local door,doorAt=prompt("BurglarDoor",10,.35) local boot,bootAt=prompt("BurglarTrunk",11,.35) boot.ActionText="Положить в багажник" boot.ObjectText="Сейф" K.door,K.boot=door,boot
    door.Triggered:Connect(function() if K.near and not (G.lock and G.lock.game) then send("pick",K.near.h.id) end end) boot.Triggered:Connect(function() send("trunk") end)
    -- ===== things that can be taken
    local function thing(f,cf,kind)
        local list={} local function b(x,y,z,w,h,d,col,mat,o) local p=part(f,cf*C(x,y,z),V(w,h,d),col,mat,o) list[#list+1]=p return p end local BALL,CYL=Enum.PartType.Ball,Enum.PartType.Cylinder
        if kind=="console" then b(0,.2,0,1.8,.4,1.2,0x1B1E24) b(0,.2,.61,1.7,.06,.04,0x4FA8FF,M.Neon) b(1.3,.14,.3,.7,.24,.5,0xF1F4F7) elseif kind=="box" then b(0,.3,0,1.1,.6,.8,0x6A3F2A,M.Wood) b(0,.62,0,1.14,.08,.84,0xD8B45C,M.Metal) b(0,.4,.42,.2,.24,.06,0xD8B45C,M.Metal)
        elseif kind=="silver" then for i=-1,1 do b(i*.42,.3+(i==0 and .16 or 0),0,.3,.6+(i==0 and .3 or 0),.3,0xDDE3E8,M.Metal) end b(0,.04,0,1.7,.08,.9,0xC9CFD5,M.Metal) elseif kind=="wallet" then b(0,.08,0,.7,.16,.5,0x4A2C1C,M.Leather) b(.6,.05,.1,.34,.06,.1,0xD8B45C,M.Metal) b(.5,.05,-.1,.2,.06,.2,0xC9CFD5,M.Metal)
        elseif kind=="watch" then b(0,.16,0,.6,.32,.5,0x2A2D33) b(0,.36,0,.12,.4,.4,0xE2B65A,M.Metal,{shape=CYL}).CFrame=cf*C(0,.4,0)*A(0,0,pi/2) b(0,.44,0,.13,.3,.3,0xF5F8FA,M.Neon,{shape=CYL}).CFrame=cf*C(0,.41,0)*A(0,0,pi/2) elseif kind=="laptop" then b(0,.06,0,1.5,.1,1,0xC9CFD5,M.Metal) local s=b(0,.55,-.55,1.5,1,.07,0xC9CFD5,M.Metal) s.CFrame=cf*C(0,.52,-.62)*A(-.25,0,0) local g=b(0,.55,-.5,1.36,.86,.05,0x8FC4E0,M.Neon) g.CFrame=cf*C(0,.52,-.58)*A(-.25,0,0)
        elseif kind=="vase" then b(0,.5,0,.95,.95,.95,0x2F6FA0,nil,{shape=BALL}) b(0,1.15,0,.5,.5,.5,0xF4F0E6,nil) b(0,1.45,0,.7,.14,.7,0x2F6FA0) elseif kind=="picture" then b(0,0,.06,4.9,3.7,.1,0x2A4A5E) b(0,-.9,.13,4.9,1.9,.06,0x3E6A3C) b(.9,.7,.13,.8,.8,.06,0xF2C86A) b(-1.3,-.2,.15,1.5,1,.06,0x6E7F5A) for _,s in ipairs({-1,1}) do b(s*2.5,0,.16,.3,4,.3,0xB58A3C,M.Metal) b(0,s*1.9,.16,5.3,.3,.3,0xB58A3C,M.Metal) end else b(0,0,0,2.1,2,1.7,0x3C444E,M.Metal) b(0,0,.87,1.7,1.6,.08,0x555F6B,M.Metal) b(.3,0,.96,.6,.6,.14,0xC9A052,M.Metal) end
        return list
    end K.thing=thing
    local function furnish(e,id) -- the rooms of a house that stands open
        local h=e.h local base=Burglar.base(h.kind) local src=shelf and shelf:FindFirstChild(Burglar.room(h)) if not src then return nil end local m=Instance.new("Model") m.Name="Rooms_"..id if c.Rooms.dress(m,src,e.cf)==0 then m:Destroy() return nil end m.Parent=top
        if h.town then for _,s in ipairs(c.Rooms.DATA[Burglar.room(h)].solids) do local p=part(m,e.cf*(s.r and CFrame.new(s.p[1],s.p[2],s.p[3],table.unpack(s.r)) or C(s.p[1],s.p[2],s.p[3])*A(0,s.y or 0,0)),V(s.s[1],s.s[2],s.s[3]),0,nil,{alpha=1}) p.Name="Solid" p.CanCollide=true p.CanQuery=true end end -- its floors and stairs are there only while it is open
        local r={m=m,e=e,base=base,items={}} local at=e.cf*C(Burglar.PANEL[base]) local f=Instance.new("Folder") f.Name="Panel" f.Parent=m part(f,at,V(1,1.4,.16),0xE9EDF0) part(f,at*C(0,.2,-.1),V(.74,.5,.04),0x1B2A38) r.led=part(f,at*C(0,-.34,-.1),V(.24,.24,.06),0xFF5A4A,M.Neon)
        local q=Instance.new("ProximityPrompt") q.Name="BurglarPanel" q.ActionText="Отключить сигнализацию" q.ObjectText="Пульт" q.MaxActivationDistance=7.5 q.HoldDuration=2.6 q.RequiresLineOfSight=false q.Style=Enum.ProximityPromptStyle.Custom q.Parent=r.led q.Triggered:Connect(function() send("quiet") end) r.panel=q
        return r
    end
    local function stock(r,items) -- what is still there
        for i,q in ipairs(Burglar.LOOT[r.base]) do local t=r.items[i] if items[i] and not t then local at=Burglar.spot(c.Rooms,r.e.h,q) local f=Instance.new("Model") f.Name="Loot"..i local cf=r.e.cf*C(at)*(q.crate and A(0,pi/2,0) or q.big and C() or C(0,-.36,0)) local list=thing(f,cf,q.prop) f.Parent=r.m local l=Instance.new("Highlight") l.FillTransparency=1 l.OutlineColor=rgb(q.big and 0xFF8A4A or AMBER) l.OutlineTransparency=.15 l.DepthMode=Enum.HighlightDepthMode.Occluded l.Parent=f
                local p=Instance.new("ProximityPrompt") p.Name="BurglarTake" p.ActionText=q.big and "Поднять" or "Взять" p.ObjectText=q.name p.MaxActivationDistance=6.5 p.HoldDuration=q.big and 1.1 or .5 p.RequiresLineOfSight=false p.Style=Enum.ProximityPromptStyle.Custom local first=list[1] p.Parent=first p.Triggered:Connect(function() send("take",i) end) r.items[i]=f
            elseif not items[i] and t then t:Destroy() r.items[i]=nil end end
    end
    -- ===== the card: noise, alarm, bag
    local gui=Instance.new("ScreenGui") gui.Name="NYDBurglarUI" gui.ResetOnSpawn=false gui.IgnoreGuiInset=true gui.DisplayOrder=41 gui.Enabled=false gui.Parent=player:WaitForChild("PlayerGui") K.gui=gui
    local function box(par,x,y,w,h,col,r,a) local b=Instance.new("Frame") b.Position=UDim2.fromOffset(x,y) b.Size=UDim2.fromOffset(w,h) b.BackgroundColor3=rgb(col) b.BackgroundTransparency=a or 0 b.BorderSizePixel=0 b.Parent=par if r then local u=Instance.new("UICorner") u.CornerRadius=UDim.new(0,r) u.Parent=b end return b end
    local function label(par,x,y,w,h,size,col,align,font) local t=Instance.new("TextLabel") t.BackgroundTransparency=1 t.Position=UDim2.fromOffset(x,y) t.Size=UDim2.fromOffset(w,h) t.Font=font or Enum.Font.GothamBold t.TextSize=size t.TextColor3=rgb(col) t.TextXAlignment=align or Enum.TextXAlignment.Left t.Text="" t.Parent=par return t end
    local card=box(gui,0,0,320,76,INK,12,.18) card.Name="Card" card.AnchorPoint=Vector2.new(.5,0) card.Position=UDim2.new(.5,0,0,60) local title=label(card,14,8,190,18,13,PAPER) title.Name="Title" local alarm=label(card,186,8,120,18,13,AMBER,Enum.TextXAlignment.Right,Enum.Font.GothamBlack) alarm.Name="Alarm" local rail=box(card,14,33,292,9,LINE,5) local fill=box(rail,0,0,0,9,GREEN,5) fill.Name="Noise" local bag=label(card,14,49,292,18,13,0xC9D5E0) bag.Name="Bag" K.card,K.fill=card,fill
    local gone -- what he carries away after the house: a small line with the way to the fence
    local function paint()
        local J=K.job if J then local left=J.alarm-clock() title.Text=named(J.id).."  •  "..(J.awake and "ХОЗЯИН ПРОСНУЛСЯ" or J.sleep and "ХОЗЯЕВА СПЯТ" or "НИКОГО НЕТ") if J.ring then alarm.Text="ТРЕВОГА" alarm.TextColor3=rgb(RED) elseif J.quiet then alarm.Text="ТИХО" alarm.TextColor3=rgb(GREEN) else alarm.Text="ПУЛЬТ  "..max(0,ceil(left)) alarm.TextColor3=rgb(left<12 and RED or AMBER) end
            rail.Visible=J.sleep==true local n=clamp(J.noise or 0,0,100)/100 fill.Size=UDim2.fromOffset(floor(292*n),9) fill.BackgroundColor3=rgb(n>.72 and RED or n>.4 and AMBER or GREEN) bag.Position=UDim2.fromOffset(14,J.sleep and 49 or 33) card.Size=UDim2.fromOffset(320,J.sleep and 76 or 60) end
        bag.Text=K.hand and (K.what and "ЯЩИК В РУКАХ" or "СЕЙФ В РУКАХ")..": НЕСИТЕ К СВОЕЙ МАШИНЕ" or "СУМКА "..K.bag.." / "..Burglar.BAG.."   •   "..cash(K.sum)..((K.boot_ or 0)>0 and "   •   БАГАЖНИК "..K.boot_.." / "..Burglar.BOOT or "") local on=K.job~=nil if gui.Enabled~=on then gui.Enabled=on end
    end K.paint=paint
    local function rich() return K.bag>0 or K.safe or (K.boot_ or 0)>0 end
    local function fence() -- the way to the nearest one who buys
        if rich() and not K.job and not K.sent then K.sent=true local at=player.Character and player.Character:FindFirstChild("HumanoidRootPart") local best,bd for _,f in ipairs(c.fences) do local d=at and (f-at.Position).Magnitude or 0 if not bd or d<bd then best,bd=f,d end end if best then c.go({kind="mark",icon="●",name="СКУПЩИК",p=best}) local all=K.sum+(K.stored or 0) c.say("ВЕЗИТЕ ДОБЫЧУ СКУПЩИКУ",cash(all)..(K.safe and " И СЕЙФ" or ""),4,AMBER) end end
    end
    -- ===== what the server says
    local on={} K.on=on
    function on.pick(id,level) if G.lock and G.lock.open then G.lock.open({level=level,title=named(id),there=function() local r=player.Character and player.Character:FindFirstChild("HumanoidRootPart") local e=G.hills and G.hills.houses[id] return r~=nil and e~=nil and ((r.Position-e.cf.Position)*V(1,0,1)).Magnitude<46 end,done=function(how) send("result",how=="open" and true or how=="lost" and "lost" or "left") end}) else send("result",true) end end
    function on.enter(id,sleep,till,items,k) K.job={id=id,sleep=sleep,alarm=till,quiet=till==0,noise=0,items=items} K.sent=nil K.items=items c.say(k>1 and "НАВОДКА: ДОРОГОЙ ДОМ" or named(id),sleep and "ХОЗЯЕВА СПЯТ. ПРИСЯДЬТЕ, И ШАГОВ НЕ СЛЫШНО" or "ХОЗЯЕВА МОГУТ ВЕРНУТЬСЯ. НАЙДИТЕ ПУЛЬТ У ДВЕРИ",4,AMBER) paint() end
    function on.gone(id,i) if K.job and K.job.id==id then K.job.items[i]=false end local r=K.rooms[id] if r then local t=r.items[i] if t then t:Destroy() r.items[i]=nil end end end
    function on.got(name,sum,n,all,big) K.bag,K.sum=n,all if big then K.hand=true c.say("СЕЙФ","ЧТО ВНУТРИ, УЗНАЕТЕ У СКУПЩИКА",3,AMBER) else c.say(name,"+"..cash(sum),1.8,0x9BE36C) end c.chime() paint() end
    function on.trunk(all,n,kind,count,inside,list) -- R170: seen from inside the boot (module Boot), then one goes on
        K.hand=nil K.what=nil K.bag,K.sum=n,all K.boot_,K.stored,K.list=count or 1,inside or 0,list or "" if kind=="safe" then K.safe=true end
        local function told() c.say("В БАГАЖНИКЕ "..K.boot_.." ИЗ "..Burglar.BOOT,K.boot_>=Burglar.BOOT and "ПОЛОН. ВЕЗИТЕ СКУПЩИКУ" or "МОЖНО ВЗЯТЬ ЕЩЁ ИЛИ ЕХАТЬ К СКУПЩИКУ",3.2,GREEN) paint() end
        if not (G.boot and G.boot.play(kind or "safe",list,told)) then c.chime() told() end
    end
    function on.lift(name,kind,sum) K.hand=true K.what=kind c.say(name,"НЕСИТЕ К СВОЕЙ МАШИНЕ  •  "..cash(sum),2.2,0x9BE36C) if G.work then local r=player.Character and player.Character:FindFirstChild("HumanoidRootPart") G.work("box",r,.5) end paint() end
    function on.noise(n) if K.job then K.job.noise=n paint() end end
    function on.quiet(id) if K.job then K.job.quiet=true end local r=K.rooms[id] if r then r.led.Color=rgb(GREEN) r.panel.Enabled=false end c.say("СИГНАЛИЗАЦИЯ ОТКЛЮЧЕНА",nil,2,GREEN) paint() end
    function on.ring(id) if K.job and K.job.id==id then K.job.ring=true end K.ringing=id K.ringTill=os.clock()+26 c.say("СИГНАЛИЗАЦИЯ!","ПОЛИЦИЯ УЖЕ ЗНАЕТ",3,RED) paint() end
    local function owner(id,text) local r=K.rooms[id] if K.job then K.job.awake=true K.job.noise=100 end c.say(text,"ОН ЗВОНИТ В ПОЛИЦИЮ. УХОДИТЕ!",4,RED) if r and not r.man then local ok,a=pcall(c.Peds.actor,r.m,140+id%12,r.e.cf*C(r.base=="town" and (K.job and K.job.sleep and V(4.2,13.6,5) or V(4.6,1.2,13)) or r.base=="ranch" and V(4.4,0,-1) or V(-4.6,0,-3))*A(0,pi,0),"phone") r.man=ok and a or true end if r and r.zz then r.zz:Destroy() r.zz=nil end paint() end
    function on.wake(id) owner(id,"«КТО ЗДЕСЬ?!»") end function on.back(id) owner(id,"ХОЗЯЕВА ВЕРНУЛИСЬ!") end
    function on.called() c.say("ПОЛИЦИЯ ВЫЕХАЛА",nil,3,RED) end
    function on.leave(id) if K.job and K.job.id==id then K.job=nil end paint() if K.bag>0 and not player:GetAttribute("NoCar") and (K.boot_ or 0)<Burglar.BOOT then c.say("ПОЛОЖИТЕ СУМКУ В БАГАЖНИК","И МОЖНО В СЛЕДУЮЩИЙ ДОМ",4,AMBER) else fence() end end
    function on.sold(sum,safe,n) K.bag,K.sum,K.safe,K.sent=0,0,nil,nil K.boot_,K.stored,K.list=0,0,"" c.go(nil) c.say("ПРОДАНО СКУПЩИКУ","+"..cash(sum)..(safe>0 and "   •   В СЕЙФЕ БЫЛО "..cash(safe) or ""),6,0xFFC24A) c.chime() paint() end
    function on.lost(why) K.bag,K.sum,K.safe,K.hand,K.sent=0,0,nil,nil,nil K.what=nil K.boot_,K.stored,K.list=0,0,"" c.say("ДОБЫЧА ПОТЕРЯНА",nil,3,RED) K.job=nil paint() end
    function on.tip(id) c.say("НАВОДКА: "..named(id),"ВНУТРИ ПОЧТИ ВДВОЕ БОЛЬШЕ",4,AMBER) end
    function on.hello(n) K.count=n end
    task.spawn(function() net=c.store:WaitForChild("BurglarNet",120) if net then net.OnClientEvent:Connect(function(op,...) if on[op] then on[op](...) end end) net:FireServer("hello") end end)
    local function read() local s=workspace:GetAttribute("NYDHouses") table.clear(K.state) if type(s)=="string" then for id,q in s:gmatch("(%d+)(%a)") do K.state[tonumber(id)]=q end end end workspace:GetAttributeChangedSignal("NYDHouses"):Connect(read) read()
    function K.pins(out) end -- R115: every house has its sign, see K.sign
    -- R115: the sign of a house on the maps and over its door: what one finds there now
    function K.sign(id) local st=K.state[id] if st=="g" then return "lock",0x8D97A3,"Под охраной: здесь только что были" elseif st=="o" then return "unlock",0xFF5E7A,"Дверь открыта, внутри уже кто-то есть" end
        if workspace:GetAttribute("NYDTip")==id then return "bag",0xFFC24A,"Наводка: внутри почти вдвое больше" end
        if (id*7919+floor(clock()/600)*104729)%100<58 then return "mask",0xFFA24A,"Хозяева спят: красться и не шуметь" end return "mask",0x86E58C,"Никого нет дома, но могут вернуться" end
    local Atlas=c.Atlas if Atlas then Atlas.burgle=K.sign end
    local marks={} local function overdoor(at) -- the five nearest houses carry the sign over the door
        if not Atlas then return end local L=G.hills local near={} for id,e in ipairs(L.houses) do if e.m then local d=(e.cf.Position-at).Magnitude if d<190 then near[#near+1]={d,id,e} end end end table.sort(near,function(a,b) return a[1]<b[1] end)
        for i=1,5 do local q=near[i] local m=marks[i] if q and not K.job and not G.inHouse then
            if not m then local p=part(top,C(0,-900,0),V(1,1,1),0,nil,{alpha=1}) p.Name="HouseSign" local g=Instance.new("BillboardGui") g.Size=UDim2.fromOffset(38,38) g.LightInfluence=0 g.MaxDistance=200 g.AlwaysOnTop=false g.Parent=p local s=Atlas.sign(g,"mask",AMBER,34) s.Position=UDim2.fromScale(.5,.5) m={p=p,s=s,g=g} marks[i]=m end
            if m.id~=q[2] then m.id=q[2] m.key=nil local d=Burglar.marks(c.Rooms,q[3].h).door m.p.CFrame=C(q[3].cf*V(d[1],d[2]+5.6,d[3]+1.6)) end local n,col=K.sign(q[2]) if m.key~=n..col then m.key=n..col m.s.BackgroundColor3=rgb(col) for _,x in ipairs(m.s:GetDescendants()) do if x:IsA("ImageLabel") then Atlas.setIcon(x,n) end end end if not m.g.Enabled then m.g.Enabled=true end
        elseif m and m.g.Enabled then m.g.Enabled=false end end
    end K.marks=marks
    local function foot_() return player:GetAttribute("OnFoot")==true end
    function K.trunkPrompt(at) -- his car takes what he carries
        local cp,yaw if (K.hand or K.bag>0) and not (G.boot and G.boot.on) then cp,yaw=c.carPos() end local near=cp~=nil and foot_() and ((cp-at)*V(1,0,1)).Magnitude<22 and math.abs(cp.Y-at.Y)<9 if near then boot.ObjectText=K.hand and (K.what and "Ящик" or "Сейф") or "Сумка: "..K.bag.." из "..Burglar.BAG..", "..cash(K.sum)  bootAt.CFrame=C(cp-V(sin(yaw),0,-cos(yaw))*8+V(0,2,0)) end if boot.Enabled~=near then boot.Enabled=near end
        if foot_()~=K.walked then K.walked=foot_() if not K.walked and rich() then K.sent=nil fence() end end -- behind the wheel with the loot: the way to the one who buys
    end
    -- ===== every frame
    local frame=0 local ring
    function K.tick(dt)
        frame+=1 local L=G.hills if not L then return end local ch=player.Character local root=ch and ch:FindFirstChild("HumanoidRootPart") local foot=player:GetAttribute("OnFoot")==true local at=root and root.Position if not at then return end
        if not Burglar.about(at.X-X,at.Z) then if marks[1] then for _,m in pairs(marks) do m.g.Enabled=false end end if K.near then K.near=nil door.Enabled=false end if next(K.rooms)==nil and not K.job then if frame%10==0 then K.trunkPrompt(at) end return end end
        if frame%30==0 then overdoor(at) end
        if frame%10==0 then
            -- the door he stands at
            local best,bd for _,e in ipairs(L.houses) do if e.m then local d=Burglar.marks(c.Rooms,e.h).door local w=e.cf*V(d[1],d[2],d[3]) local q=((w-at)*V(1,0,1)).Magnitude if q<26 and abs(w.Y-at.Y)<22 and (not bd or q<bd) then best,bd=e,q K.spot=w end end end K.near=best
            local st=best and K.state[best.h.id] local free=best~=nil and foot and st==nil and not player:GetAttribute("Carry") and not (G.swat and G.swat.on and G.swat.on()) if free then doorAt.CFrame=C(K.spot) door.ActionText="Вскрыть замок" local tip=workspace:GetAttribute("NYDTip")==best.h.id local k=floor(clock()/600) local sleep=(best.h.id*7919+k*104729)%100<58 door.ObjectText=named(best.h.id)..(sleep and "  •  хозяева спят" or "  •  никого нет")..(tip and "  •  наводка" or "") end if door.Enabled~=free then door.Enabled=free end
            K.trunkPrompt(at)
            -- rooms of open houses near by
            for id,q in pairs(K.state) do local e=L.houses[id] if q=="o" and e.m and not K.rooms[id] and (e.cf.Position-at).Magnitude<130 then K.rooms[id]=furnish(e,id) local r=K.rooms[id] if r then if K.job and K.job.id==id then stock(r,K.job.items) if K.job.sleep and not K.job.awake then local z=Instance.new("BillboardGui") z.Name="Sleep" z.Size=UDim2.fromOffset(70,30) z.StudsOffsetWorldSpace=V(0,1,0) z.MaxDistance=60 local t=Instance.new("TextLabel") t.Size=UDim2.fromScale(1,1) t.BackgroundTransparency=1 t.Font=Enum.Font.FredokaOne t.TextSize=22 t.TextColor3=rgb(0xDCE8F4) t.Text="z Z z" t.TextStrokeTransparency=.5 t.Parent=z local p=part(r.m,e.cf*C(Burglar.BED[r.base]),V(.2,.2,.2),0,nil,{alpha=1}) z.Adornee=p z.Parent=p r.zz=p end end end end end
            for id,r in pairs(K.rooms) do local e=r.e local keep=K.state[id]=="o" and e.m~=nil and (e.cf.Position-at).Magnitude<170 if keep and K.job and K.job.id==id and not r.stocked then r.stocked=true stock(r,K.job.items) end if not keep then r.m:Destroy() K.rooms[id]=nil L.clear(e,false) end end
            if K.job then paint() end
        end
        -- doors swing
        for id,e in ipairs(L.houses) do local want=K.state[id]=="o" and K.rooms[id] and 1.5 or 0 local a=e.swing or 0 if a~=want then a=want>a and min(want,a+dt*3.4) or max(want,a-dt*3.4) L.swing(e,a) end end
        -- who is inside sees rooms in their own light and the garden through the panes
        local inside for id,r in pairs(K.rooms) do local y=Burglar.inside(r.e.h,r.e.cf,at,0) L.clear(r.e,y) if y then inside=r end end K.inside=inside G.inHouse=inside~=nil and foot
        if G.inHouse and not street.scripted then local cam=workspace.CurrentCamera local head=at+V(0,1.6,0) local d=cam.CFrame.Position-head if d.Magnitude>1 then K.rp=K.rp or RaycastParams.new() K.rp.FilterType=Enum.RaycastFilterType.Include K.rp.FilterDescendantsInstances={inside.e.m,inside.m,workspace:FindFirstChild("NYDUptownGround")} K.rp.RespectCanCollide=true local hit=workspace:Raycast(head,d,K.rp) if hit then cam.CFrame=CFrame.new(head+d.Unit*max(.6,hit.Distance-.45))*cam.CFrame.Rotation end end end
        -- the siren of the house
        local r=K.ringing and os.clock()<(K.ringTill or 0) and K.rooms[K.ringing] if r and not ring then ring=part(top,r.e.cf*C(0,9,0),V(1,1,1),0,nil,{alpha=1}) local s=Instance.new("Sound") s.SoundId="rbxasset://sounds/electronicpingshort.wav" s.Volume=G.muted and 0 or .7 s.Looped=true s.PlaybackSpeed=1.5 s.RollOffMaxDistance=260 s.Parent=ring s:Play() elseif ring and not r then ring:Destroy() ring=nil K.ringing=nil end
        if r and r.led then r.led.Color=rgb(os.clock()%.5<.25 and RED or 0x3A1410) end
    end
    return K
end
return Burglar
