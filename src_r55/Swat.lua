-- R104. UNIT 9: players who catch players. Whoever joins the squad at its base hunts everybody with stars: with armour, faster cars,
-- the net, spikes, a pulse that stops an engine, and from the rank of a sergeant with orders to the patrol. Whoever puts an officer on duty
-- out of action goes to BLACKROCK (module Jail) for a quarter of an hour. All of it is decided by the server; the devices draw.
-- A rule about who may hurt whom is asked by module Gang (Swat.law), what a caught man gets is asked by the arrest (Swat.term).
local Swat={}
local V,C,A=Vector3.new,CFrame.new,CFrame.Angles
local floor,ceil,min,max,clamp,abs=math.floor,math.ceil,math.min,math.max,math.clamp,math.abs
Swat.LOT=4
Swat.RANKS={{"СТАЖЁР",0},{"БОЕЦ",60},{"СТАРШИЙ БОЕЦ",180},{"СЕРЖАНТ",400},{"ЛЕЙТЕНАНТ",750},{"КАПИТАН",1300},{"КОМАНДИР",2200}} -- R145: more than twice as near as before
Swat.CARS={{id="unit9_cruiser",rank=1},{id="unit9_pursuit",rank=2},{id="unit9_gelande",rank=3},{id="unit9_bastion",rank=4},{id="unit9_zero",rank=6}}
Swat.ORDERS={{k="patrol",name="ПАТРУЛЬ",text="Ещё машины за целью",rank=4,cd=60,sec=45},{k="block",name="КОРДОН",text="Дорогу перекроют шипами",rank=5,cd=75,sec=50},{k="air",name="ВЕРТОЛЁТ",text="Стрелок с воздуха",rank=6,cd=130,sec=60},{k="armour",name="БРОНЯ",text="Тяжёлые машины",rank=7,cd=190,sec=60}}
Swat.PAY={600,1400,3000,6000,10000}
Swat.XP={30,60,110,180,280}
Swat.WAGE={250,350,500,700,950,1250,1600} -- dollars a minute on duty, by rank
Swat.TAKE={.65,.62,.59,.56,.52,.48,.44} -- what of a blow reaches an officer
-- R145: every rank has weapons of its own (lent for the time of duty)
Swat.KIT={{"taser","smg"},{"taser","rifle"},{"taser","rifle","breach"},{"taser","hk416","breach"},{"taser","hk416","breach","l115"},{"netsix","hk416","breach","l115"},{"netsix","hk416","breach","l115","minimi"}}
Swat.GAIN={"Сеткомёт и MP5, служебный седан, возврат 5 % с покупок","M4A1, перехватчик, импульс: глушит чужой двигатель, возврат 7 % с покупок","Штурмовой дробовик, внедорожник, шипы, снабжение в любом месте, возврат 9 % с покупок","HK416, броневик BASTION, команда «Патруль», возврат 11 % с покупок","Снайперская L115A3, команда «Кордон», возврат 13 % с покупок","Сетевой гранатомёт на 30 метров, спорткар, «Вертолёт», возврат 16 % с покупок","Пулемёт FN Minimi, команда «Броня», возврат 20 % с покупок"}
Swat.OFF={.05,.07,.09,.11,.13,.16,.20} -- R146: what of a purchase comes back to an officer on duty, at most Swat.CAP
Swat.CAP=25000
Swat.PAIR,Swat.PAIRED,Swat.SHIFT=170,1.5,10 -- two officers so near to one another earn half as much again; every tenth minute without a sin is worth five
Swat.DEAL=1.2 -- and what of his own reaches a criminal
Swat.HOLD=1.2
Swat.NET=4.6
Swat.TAP=.26
Swat.MARK=600 -- so long an officer is not forgotten
function Swat.rank(x) local n=1 for i,q in ipairs(Swat.RANKS) do if x>=q[2] then n=i end end return n end
function Swat.title(n) return Swat.RANKS[n] and Swat.RANKS[n][1] or "" end
function Swat.frame(R) local g=R.greens[Swat.LOT] return C(R.origin+g[3]-36,.3,(g[2]+g[4])/2)*A(0,math.pi/2,0) end
local function rgb(h) return Color3.fromRGB(floor(h/65536)%256,floor(h/256)%256,h%256) end
local function cash(n) return "$"..tostring(floor(n)):reverse():gsub("(%d%d%d)","%1,"):reverse():gsub("^,","") end
-- ------------------------------------------------------------------------------------------------ the uniform, on the body of a player: vest with letters, helmet, knees
function Swat.dress(ch,look) -- look: "swat", "inmate" or nil: off
    local old=ch:FindFirstChild("NYDUniform") if old then old:Destroy() end
    local head,body=ch:FindFirstChild("Head"),ch:FindFirstChild("UpperTorso") or ch:FindFirstChild("Torso")
    for _,a in ipairs(ch:GetChildren()) do if a:IsA("Accessory") then local h=a:FindFirstChild("Handle") if h and a:GetAttribute("Under") then h.Transparency=a:GetAttribute("Under")-1 a:SetAttribute("Under",nil) end end end
    if not look or not head or not body then return end
    local bag=Instance.new("Folder") bag.Name="NYDUniform"
    local function bit(to,cf,size,color,mat,shape,scale)
        local p=Instance.new("Part") p.Name="Kit" p.Size=size p.CFrame=to.CFrame*cf p.Color=rgb(color) p.Material=mat or Enum.Material.Fabric p.CanCollide=false p.CanTouch=false p.CanQuery=false p.Massless=true p.CastShadow=true p.TopSurface=Enum.SurfaceType.Smooth p.BottomSurface=Enum.SurfaceType.Smooth
        if shape then local m=Instance.new("SpecialMesh") m.MeshType=shape if scale then m.Scale=scale end m.Parent=p end
        local w=Instance.new("WeldConstraint") w.Part0=to w.Part1=p w.Parent=p p.Parent=bag return p
    end
    local function words(p,face,text,color) local g=Instance.new("SurfaceGui") g.Face=face g.SizingMode=Enum.SurfaceGuiSizingMode.PixelsPerStud g.PixelsPerStud=90 g.LightInfluence=.8 g.MaxDistance=160 g.Parent=p local t=Instance.new("TextLabel") t.BackgroundTransparency=1 t.Size=UDim2.fromScale(1,1) t.Font=Enum.Font.GothamBlack t.TextScaled=true t.Text=text t.TextColor3=rgb(color) t.Parent=g end
    local s=body.Size local w,h,d=s.X,s.Y,s.Z local swat=look=="swat" local main=swat and 0x1C2026 or 0xE0702A
    for _,k in ipairs({-1,1}) do bit(body,C(0,h*.02,k*(d/2+.09)),V(w*.98,h*.86,.2),main) bit(body,C(k*(w/2+.06),-h*.08,0),V(.16,h*.6,d*1.02),main) bit(body,C(k*w*.3,h*.47,0),V(w*.2,.16,d*1.16),main) end
    local tag=bit(body,C(0,h*.2,d/2+.2),V(w*.8,h*.24,.05),swat and 0x101317 or 0xE0702A) words(tag,Enum.NormalId.Back,swat and "SWAT" or "BLACKROCK",swat and 0xF4F7FA or 0x1A1512)
    local front=bit(body,C(-w*.2,h*.24,-d/2-.2),V(w*.46,h*.18,.05),swat and 0x101317 or 0xE0702A) words(front,Enum.NormalId.Front,swat and "UNIT 9" or "№ "..(1000+(#ch.Name*733)%9000),swat and 0xF4F7FA or 0x1A1512)
    if swat then
        for i=-1,1 do bit(body,C(i*w*.27,-h*.2,-d/2-.27),V(w*.22,h*.3,.18),0x14171B) end bit(body,C(w*.28,h*.24,-d/2-.21),V(.3,.36,.06),0xE4B84A,Enum.Material.Metal)
        local hs=head.Size local k=max(hs.X,1.1) bit(head,C(0,hs.Y*.26,.02),V(k*1.24,hs.Y*.86,max(hs.Z,1.1)*1.26),0x15181C,Enum.Material.SmoothPlastic,Enum.MeshType.Sphere,V(1.02,1.12,1.02)) bit(head,C(0,hs.Y*.2,-max(hs.Z,1.1)*.56),V(k*.98,.34,.2),0x2E6FD6,Enum.Material.Glass)
        for _,q in ipairs({"LeftLowerLeg","RightLowerLeg","Left Leg","Right Leg"}) do local l=ch:FindFirstChild(q) if l then bit(l,C(0,l.Size.Y*.3,-l.Size.Z/2-.06),V(l.Size.X*.8,.5,.16),0x14171B,Enum.Material.SmoothPlastic) end end
        for _,q in ipairs({"LeftUpperArm","RightUpperArm"}) do local l=ch:FindFirstChild(q) if l then bit(l,C(0,l.Size.Y*.1,0),V(l.Size.X*1.1,.3,l.Size.Z*1.1),0x2F7BFF) end end
        for _,a in ipairs(ch:GetChildren()) do if a:IsA("Accessory") and (a.AccessoryType==Enum.AccessoryType.Hat or a.AccessoryType==Enum.AccessoryType.Hair) then local q=a:FindFirstChild("Handle") if q and q.Transparency<1 then a:SetAttribute("Under",1+q.Transparency) q.Transparency=1 end end end
    end
    bag.Parent=ch return bag
end
-- ------------------------------------------------------------------------------------------------ server
-- c: R,store,players(),profile,touch(p),rootOf(p),carAt,pace,bearing,Economy,note(p,text),stars(p),setStars(p,n),Guards,place(p),young(p),mates(p,q),
-- bust(p,kind,who),stand(p,cf),car(p,id,pos,yaw),dome(ch,h,sec) -> release(),give(p,kind),take(p,kinds),jail(),indoors(p),event(p,kind),now
function Swat.server(c)
    local R=c.R local now=c.now or os.clock local rnd=c.rnd or Random.new() local X=R.origin
    local function weak() return setmetatable({},{__mode="k"}) end
    local S={on=weak(),took=weak(),marked=weak(),netted=weak(),immune=weak(),heat=weak(),was=weak(),pairs=weak(),holds=weak(),strips={},cds=weak(),told=weak(),stall=weak(),bribes=weak(),peak=weak()}
    local Rooms=require(c.store:WaitForChild("Rooms")) local feed local base=Swat.frame(R) S.base=base
    local function tell(p,...) if feed then feed:FireClient(p,...) end end
    local function all(...) for _,p in ipairs(c.players()) do tell(p,...) end end
    local function squad(...) for p in pairs(S.on) do if p.Parent then tell(p,...) end end end
    local function life(p) local pr=c.profile[p] if not pr then return end pr.life=type(pr.life)=="table" and pr.life or {} local l=pr.life if type(l.swat)~="table" then l.swat={x=0,n=0} end return l.swat end S.life=life
    local function find(uid) for _,q in ipairs(c.players()) do if q.UserId==uid then return q end end end
    local function mark(k) return Rooms.mark("hq_unit9",base,k) end S.mark=mark
    -- ---------- the base
    local model=Instance.new("Model") model.Name="NYDUnit9" S.model=model
    local function spot(cf,name,action,object,o)
        local p=Instance.new("Part") p.Name=name p.Size=V(1,1,1) p.CFrame=cf p.Transparency=1 p.Anchored=true p.CanCollide=false p.CanTouch=false p.CanQuery=false p.Parent=model
        local q=Instance.new("ProximityPrompt") q.Name=name q.ActionText=action q.ObjectText=object q.MaxActivationDistance=o.reach or 9 q.HoldDuration=o.hold or .3 q.RequiresLineOfSight=false q.Style=Enum.ProximityPromptStyle.Custom q.Parent=p return q,p
    end
    Rooms.raise("hq_unit9",base,{parent=model})
    local function near(p,pos,far) local r,h=c.rootOf(p) return r~=nil and h~=nil and h.Health>0 and (r.Position-pos).Magnitude<=far end
    -- ---------- ranks
    function S.rank(p) local l=life(p) return l and Swat.rank(l.x or 0) or 1 end
    local function sign(p) local q=S.on[p] local l=life(p) p:SetAttribute("Swat",q and S.rank(p) or nil) p:SetAttribute("SwatX",l and l.x or 0) p:SetAttribute("SwatIn",l and l.j==1 or nil) p:SetAttribute("SwatN",l and l.n or 0) end S.sign=sign
    function S.xp(p,d) local l=life(p) if not l then return end local a=Swat.rank(l.x or 0) l.x=max(0,(l.x or 0)+d) local b=Swat.rank(l.x) c.touch(p) sign(p) if b>a then if S.on[p] then S.arm(p) end tell(p,"rank",b) if c.event then c.event(p,"rank") end end return b end
    -- ---------- on duty and off
    function S.arm(p) -- what the rank gives, and nothing of the ranks below that something better has replaced
        local q=S.on[p] if not q then return end local want={} for _,k in ipairs(Swat.KIT[S.rank(p)]) do want[k]=true end
        local old={} for k in pairs(q.lent) do if not want[k] then old[k]=true q.lent[k]=nil end end if next(old) then c.take(p,old) end
        for k in pairs(want) do if c.give(p,k) then q.lent[k]=true end end
    end
    local function kit(p) -- uniform, armour, weapons of the service; again after every new body
        local q=S.on[p] local ch=p.Character if not q or not ch or q.body==ch or p:GetAttribute("OnFoot")~=true then return end
        q.body=ch pcall(Swat.dress,ch,"swat") p:SetAttribute("Armor",100) S.arm(p)
    end S.kit=kit
    function S.refuse(p) -- why not
        if c.stars(p)>0 then return "С РОЗЫСКОМ НА СЛУЖБУ НЕ БЕРУТ" end if p:GetAttribute("Peace") then return "В МИРНОМ РЕЖИМЕ НЕ СЛУЖАТ  •  ВЫКЛЮЧИТЕ ЕГО В ТЕЛЕФОНЕ" end
        if p:GetAttribute("Jail") then return "СНАЧАЛА ОТБУДЬТЕ СРОК" end if (S.marked[p] or 0)>now() then return "ВЫ ВЫВЕЛИ ИЗ СТРОЯ БОЙЦА  •  О СЛУЖБЕ ЗАБУДЬТЕ" end
        local l=life(p) if l and (l.ban or 0)>os.time() then return "ВАС ОТСТРАНИЛИ ЕЩЁ НА "..ceil((l.ban-os.time())/60).." МИН" end if not l then return "ПРОФИЛЬ ЗАГРУЖАЕТСЯ" end
    end
    function S.start(p)
        if S.on[p] then return true end local why=S.refuse(p) if why then c.note(p,why) return false,why end
        S.on[p]={since=now(),payAt=now()+60,lent={}} sign(p) kit(p) tell(p,"on",S.rank(p)) if c.event then c.event(p,"duty") end return true
    end
    function S.enlist(p) local l=life(p) if not l then return end local why=S.refuse(p) if why then c.note(p,why) return false end if l.j~=1 then l.j=1 c.touch(p) tell(p,"hired") end return S.start(p) end
    function S.stop(p,why)
        local q=S.on[p] if not q then return end S.on[p]=nil S.holds[p]=nil local ch=p.Character if ch then pcall(Swat.dress,ch,nil) end
        c.take(p,q.lent) sign(p) p:SetAttribute("Siren",nil) tell(p,"off",why) if c.off then pcall(c.off,p) end return true
    end
    function S.ban(p,min_) local l=life(p) if l then l.ban=os.time()+min_*60 c.touch(p) end end
    -- a deed of an officer: small ones are part of the work, big ones end the service. true: the stars may come
    local SMALL={shots=1,shop_shot=1,taser=1,car=1,rocket=1,police_car=1,runover=1}
    function S.sin(p,why)
        local q=S.on[p] if not q then return true end if SMALL[why] then return false end
        if why=="civil" then if now()-(q.civil or -99)>4 then q.civil=now() q.shift=0 S.xp(p,-10) tell(p,"say","ОСТОРОЖНО: ПРОХОЖИЕ","−10 ОПЫТА") end return false end
        S.ban(p,3) S.stop(p,"crime") return true
    end
    -- ---------- who may hurt whom. nil: no opinion, the rules of the gangs hold
    function S.inside(q) return c.indoors(q) or q:GetAttribute("InStore")==true end
    function S.hunted(q) return c.stars(q)>0 or (S.marked[q] or 0)>now() end
    function S.law(p,q)
        local a,b=S.on[p]~=nil,S.on[q]~=nil if not a and not b then return nil end
        if a and b then return false,"ЭТО СВОЙ" end if S.inside(q) or S.inside(p) then return false end
        if a then
            if not S.hunted(q) then return false,"НЕТ ЗВЁЗД: НЕ ЦЕЛЬ" end if q:GetAttribute("Peace") and c.stars(q)<2 then return false,"ИГРОК В МИРНОМ РЕЖИМЕ" end
            if c.young(q) and c.stars(q)<3 then return false,"НОВИЧОК ПОД ЗАЩИТОЙ" end return true
        end
        if p:GetAttribute("Peace") then return false,"У ВАС МИРНЫЙ РЕЖИМ" end return true
    end
    function S.weight(p,q) if S.on[q] and not S.on[p] then return Swat.TAKE[S.rank(q)] elseif S.on[p] and not S.on[q] then return Swat.DEAL end return 1 end
    -- ---------- the reward
    function S.reward(p,q,how,n)
        n=clamp(n or c.stars(q),1,5) local seen=S.pairs[p] or {} S.pairs[p]=seen local again=(seen[q.UserId] or -1e9)>now()-600 seen[q.UserId]=now()
        local jail=c.jail and c.jail() local k=(how=="arrest" and 1 or .4)*(((S.marked[q] or 0)>now() or jail and jail.fled[q]) and 2 or 1)*(again and .15 or 1)
        local sum,xp=floor(Swat.PAY[n]*k/10)*10,max(1,floor(Swat.XP[n]*k)) c.Economy.add(p,sum,"swat") S.xp(p,xp) local l=life(p) if how=="arrest" and l then l.n=(l.n or 0)+1 sign(p) end
        if c.event then c.event(p,"arrest") end
        local at=c.place(q) or c.place(p) for o in pairs(S.on) do if o~=p and o.Parent then local w=c.place(o) if w and at and (w-at).Magnitude<150 then c.Economy.add(o,floor(sum*.4),"swat") S.xp(o,ceil(xp*.4)) tell(o,"assist",q.DisplayName,floor(sum*.4)) end end end
        return sum,xp
    end
    -- ---------- the arrest: near him for 1.2 seconds. On foot within nine studs, or beside a car that stands
    function S.reachable(p,q)
        if not S.on[p] or S.netted[p] or p:GetAttribute("OnFoot")~=true or not S.law(p,q) then return end local r,h=c.rootOf(p) if not r or not h or h.Health<=0 then return end
        if q:GetAttribute("OnFoot")==true then local o,k=c.rootOf(q) if o and k and k.Health>0 and (o.Position-r.Position).Magnitude<=(S.netted[q] and 12 or 9.5) then return "foot" end
        else local at=c.carAt[q] if at and not q:GetAttribute("NoCar") and (c.pace[q] or 0)<11 and (at-r.Position).Magnitude<=15 then return "car" end end
    end
    function S.hold(p,uid)
        local q=type(uid)=="number" and find(uid) if not q or not S.reachable(p,q) then return false end if (S.immune[q] or 0)>now() then tell(p,"say","ОН ТОЛЬКО ЧТО ВЫРВАЛСЯ","СЕКУНДУ…") return false end
        S.holds[p]={q=q,t=0,last=now()} tell(q,"held",p.DisplayName,S.rank(p)) return true
    end
    function S.drop(p) local k=S.holds[p] S.holds[p]=nil if k and k.q.Parent then tell(k.q,"loose") end end
    function S.arrest(p,q)
        local n=c.stars(q) local cop=(S.marked[q] or 0)>now() S.holds[p]=nil S.free(q,true) S.took[q]={by=p,t=now(),how="arrest",n=max(n,1)}
        local sum,xp=S.reward(p,q,"arrest",cop and 5 or n) S.immune[q]=nil S.heat[q]=nil tell(p,"caught",q.DisplayName,sum,xp,cop) all("arrest",p.DisplayName,q.DisplayName,n) c.bust(q,"busted",p.DisplayName) return sum
    end
    -- what the caught man gets; asked by the arrest itself, whoever made it
    function S.term(q,kind)
        local n=c.stars(q) local k=S.took[q] if k and now()-k.t>20 then k=nil end local J=require(c.store:WaitForChild("Jail"))
        if (S.marked[q] or 0)>now() then S.marked[q]=nil q:SetAttribute("CopKiller",nil) return J.COP,"cop",k and k.by.DisplayName or nil end
        if k then return ceil(J.TERM[clamp(k.n or n,1,5)]*(k.how=="arrest" and 1 or .6)),"swat",k.by.DisplayName end
        if kind~="blown" and n>=4 then return n==5 and 120 or 60,"npc" end
    end
    -- ---------- somebody was put out of action (module Gang asks). true: the squad has settled it
    function S.felled(p,q)
        if S.on[p] and not S.on[q] then S.took[q]={by=p,t=now(),how="down",n=max(c.stars(q),1)} local sum,xp=S.reward(p,q,"down") tell(p,"downed",q.DisplayName,sum,xp) return true end
        if S.on[q] and not S.on[p] then
            S.marked[p]=now()+Swat.MARK p:SetAttribute("CopKiller",true) if c.stars(p)<4 then c.setStars(p,4) end all("officer",q.DisplayName,p.DisplayName) tell(p,"wanted900",q.DisplayName) S.holds[q]=nil return true
        end
    end
    function S.arrive(p) if not S.on[p] then return false end c.stand(p,mark("spawn")*C(rnd:NextNumber(-3,3),0,0)) task.delay(.6,function() kit(p) end) return true end -- an officer comes back to the base, not home
    -- ---------- the net on a player: he sits under it, taps set him free sooner
    function S.free(q,quiet) local n=S.netted[q] if not n then return end S.netted[q]=nil q:SetAttribute("Net",nil) if n.off then pcall(n.off) end if not quiet then S.immune[q]=now()+4 end end
    function S.net(p,q,h)
        local yes,why=S.law(p,q) if not S.on[p] then tell(p,"say","СЕТЬ НА ИГРОКОВ: ТОЛЬКО SWAT") return false end if not yes then if why then tell(p,"say",why) end return false end
        if S.netted[q] or (S.immune[q] or 0)>now() then return false end
        local ok,off=pcall(c.dome,q.Character,h,Swat.NET+1) S.netted[q]={till=now()+Swat.NET,by=p,off=ok and off or nil,taps=0} q:SetAttribute("Net",workspace:GetServerTimeNow()+Swat.NET) tell(q,"net",p.DisplayName,S.price(q)) tell(p,"hit",q.DisplayName) return true
    end
    function S.tear(q) local n=S.netted[q] if not n then return end local t=now() if t-(n.tapAt or -1)<.07 then return end n.tapAt=t n.taps+=1 n.till-=Swat.TAP q:SetAttribute("Net",(q:GetAttribute("Net") or 0)-Swat.TAP) if n.till<=t then S.free(q) tell(q,"out") if n.by.Parent then tell(n.by,"say",q.DisplayName.." ВЫРВАЛСЯ") end end return n.till-t end
    -- ---------- a bribe: the officer decides within eight seconds, and somebody may be watching
    function S.price(q) return clamp(floor((c.Economy.get(q) or 0)*.15/50)*50,300,15000) end
    function S.bribe(q)
        local n=S.netted[q] local p=n and n.by if not p then for o,k in pairs(S.holds) do if k.q==q then p=o end end end if not p or not p.Parent or not S.on[p] then return false end
        local b=S.bribes[q] if b and now()-b.t<40 then return false end local sum=S.price(q) if (c.Economy.get(q) or 0)<sum then tell(q,"say","НА ВЗЯТКУ НУЖНО "..cash(sum)) return false end
        S.bribes[q]={p=p,sum=sum,t=now()} tell(p,"bribe",q.UserId,q.DisplayName,sum) tell(q,"say","ВЫ ПРЕДЛОЖИЛИ "..cash(sum),"ЖДЁМ, ЧТО ОН РЕШИТ") return true
    end
    function S.bribed(p,uid,yes)
        local q=type(uid)=="number" and find(uid) local b=q and S.bribes[q] if not b or b.p~=p or b.done or now()-b.t>9 or not S.on[p] then return end b.done=true
        if yes~=true then S.xp(p,15) tell(p,"say","ВЫ ОТКАЗАЛИСЬ","ЧЕСТНЫЙ БОЕЦ: +15 ОПЫТА") tell(q,"say",p.DisplayName.." НЕ БЕРЁТ ДЕНЕГ") return "no" end
        if not c.Economy.spend(q,b.sum,"bribe") then return end c.Economy.add(p,b.sum,"bribe") S.free(q,true) S.drop(p) S.immune[q]=now()+14 tell(q,"say",p.DisplayName.." ОТПУСТИЛ ВАС","−"..cash(b.sum).."  •  УХОДИТЕ БЫСТРО")
        if rnd:NextNumber()<.3 then S.xp(p,-120) S.ban(p,5) S.stop(p,"corrupt") c.setStars(p,2) all("corrupt",p.DisplayName) return "caught" end tell(p,"say","+"..cash(b.sum),"НИКТО НЕ ВИДЕЛ") return "yes"
    end
    -- ---------- in the car: spikes behind it, a pulse in front of it
    local function cool(p,k,sec) local t=S.cds[p] or {} S.cds[p]=t if (t[k] or 0)>now() then return false,t[k]-now() end t[k]=now()+sec return true end
    local serial=0
    function S.spikes(p)
        if not S.on[p] or p:GetAttribute("OnFoot") or not c.carAt[p] or p:GetAttribute("NoCar") then return end if S.rank(p)<3 then tell(p,"say","ШИПЫ: С РАНГА СТАРШЕГО БОЙЦА") return end
        local ok,left=cool(p,"spikes",26) if not ok then tell(p,"say","ШИПЫ БУДУТ ЧЕРЕЗ "..ceil(left).." С") return end
        serial+=1 local yaw=c.bearing[p] or 0 local at=C(c.carAt[p])*A(0,-yaw,0)*C(0,0,11) local s={id=serial,cf=at,till=now()+45,by=p,hit={}} S.strips[serial]=s all("strip",serial,at,45) tell(p,"cool","spikes",26) return serial
    end
    function S.popped(q,id)
        local s=S.strips[id] if not s or s.hit[q] or S.on[q] or not S.hunted(q) or not c.carAt[q] or (c.carAt[q]-s.cf.Position).Magnitude>46 then return end s.hit[q]=true
        q:SetAttribute("PatrolDamage",bit32.bor(q:GetAttribute("PatrolDamage") or 0,15)) if s.by.Parent and S.on[s.by] then S.xp(s.by,10) c.Economy.add(s.by,150,"swat") tell(s.by,"say",q.DisplayName..": КОЛЁСА ПРОБИТЫ","+$150") end return true
    end
    function S.pulse(p)
        if not S.on[p] or p:GetAttribute("OnFoot") or not c.carAt[p] then return end if S.rank(p)<2 then tell(p,"say","ИМПУЛЬС: С РАНГА БОЙЦА") return end
        local me=c.carAt[p] local yaw=c.bearing[p] or 0 local fwd=V(math.sin(yaw),0,-math.cos(yaw)) local best,bd
        for _,q in ipairs(c.players()) do if q~=p and not S.on[q] and S.law(p,q) and not q:GetAttribute("OnFoot") and c.carAt[q] and not q:GetAttribute("NoCar") then local d=c.carAt[q]-me local m=d.Magnitude if m<125 and (m<20 or d.Unit:Dot(fwd)>.5) and (not bd or m<bd) then best,bd=q,m end end end
        if not best then tell(p,"say","ИМПУЛЬС: НЕТ ЦЕЛИ ВПЕРЕДИ","ПОДОЙДИТЕ БЛИЖЕ 35 МЕТРОВ") return end if (S.stall[best] or 0)>now() then tell(p,"say","ЕГО ДВИГАТЕЛЬ ЕЩЁ НЕ ОСТЫЛ") return end
        local ok,left=cool(p,"pulse",28) if not ok then tell(p,"say","ИМПУЛЬС ЗАРЯДИТСЯ ЧЕРЕЗ "..ceil(left).." С") return end
        S.stall[best]=now()+15 best:SetAttribute("Stall",workspace:GetServerTimeNow()+3.2) tell(best,"stall",p.DisplayName) tell(p,"cool","pulse",28) tell(p,"say","ИМПУЛЬС: "..best.DisplayName.." ГЛОХНЕТ") all("flash",me,c.carAt[best]) return best
    end
    -- ---------- the target and the orders
    function S.target(p) local q=S.on[p] and S.on[p].q if q and q.Parent and S.hunted(q) then return q end end
    function S.pick(p,uid) local q=type(uid)=="number" and find(uid) if not S.on[p] or not q or not S.hunted(q) or S.on[q] then return false end S.on[p].q=q local t=S.told[q] or {} S.told[q]=t if now()-(t[p] or -99)>70 then t[p]=now() tell(q,"hunt",p.DisplayName,S.rank(p)) end return true end
    function S.order(p,k)
        local o for _,q in ipairs(Swat.ORDERS) do if q.k==k then o=q end end if not o or not S.on[p] then return end if S.rank(p)<o.rank then tell(p,"say",o.name..": С РАНГА "..Swat.title(o.rank)) return end
        local q=S.target(p) if not q then tell(p,"say","СНАЧАЛА ВЫБЕРИТЕ ЦЕЛЬ") return end if S.inside(q) then tell(p,"say","ЦЕЛЬ В ПОМЕЩЕНИИ") return end
        local ok,left=cool(p,k,o.cd) if not ok then tell(p,"say",o.name.." БУДЕТ ЧЕРЕЗ "..ceil(left).." С") return end
        local till=workspace:GetServerTimeNow()+o.sec
        if k=="block" then q:SetAttribute("SwatBlock",till) else q:SetAttribute("SwatPress",k=="patrol" and min(3,max(1,c.stars(q))+1) or k=="air" and 4 or 5) q:SetAttribute("SwatUntil",till) end
        squad("order",o.name,q.DisplayName,p.DisplayName) tell(q,"force",o.k,Swat.title(S.rank(p))) tell(p,"cool",k,o.cd) return true
    end
    -- ---------- a car of the service
    function S.car(p,n)
        local q=Swat.CARS[n] if not q or not S.on[p] then return end if S.rank(p)<q.rank then c.note(p,"ЭТА МАШИНА: С РАНГА "..Swat.title(q.rank)) return end
        if S.inside(p) or p:GetAttribute("OnFoot")~=true then c.note(p,"ВЫЙДИТЕ НА УЛИЦУ") return end local r=c.rootOf(p) if not r then return end
        local ok,left=cool(p,"car",18) if not ok then c.note(p,"МАШИНА УЖЕ ВЫДАНА  •  НОВАЯ ЧЕРЕЗ "..ceil(left).." С") return end
        local pos,yaw local rel=base:PointToObjectSpace(r.Position)
        if abs(rel.X)<80 and abs(rel.Z)<60 then local out=base*C(34,0,40) pos,yaw=V(out.X,.1,out.Z),math.atan2(out.LookVector.X*-1,out.LookVector.Z)
        else local e,d,u=R.near(r.Position.X,r.Position.Z) if not e or d>95 then S.cds[p].car=nil c.note(p,"ПОДОЙДИТЕ БЛИЖЕ К ДОРОГЕ") return end u=clamp(u,8,max(8,e.len-8)) local half=min((e.curb or 20)*.5,9) pos=V(e.a.x+e.dx*u-e.dz*half,(e.a.y or 0)+u*(e.grade or 0)+.1,e.a.z+e.dz*u+e.dx*half) yaw=math.atan2(e.dx,-e.dz) end
        return c.car(p,q.id,pos,yaw)
    end
    function S.supply(p,far) if not S.on[p] then c.note(p,"ШКАФЧИК БОЙЦА: СНАЧАЛА ПОСТУПИТЕ НА СЛУЖБУ") return end if far and S.rank(p)<3 then tell(p,"say","СНАБЖЕНИЕ В ГОРОДЕ: С РАНГА СТАРШЕГО БОЙЦА") return end if far and p:GetAttribute("OnFoot")~=true then tell(p,"say","ВЫЙДИТЕ ИЗ МАШИНЫ") return end local ok,left=cool(p,"locker",far and 75 or 45) if not ok then c.note(p,"СНАБЖЕНИЕ ЧЕРЕЗ "..ceil(left).." С") return end p:SetAttribute("Armor",100) local _,h=c.rootOf(p) if h then h.Health=h.MaxHealth end S.arm(p) for _,k in ipairs(Swat.KIT[S.rank(p)]) do if k~="taser" then c.give(p,k) end end c.give(p,"pistol") if far then tell(p,"say","СНАБЖЕНИЕ ДОСТАВЛЕНО","БРОНЯ, ЗДОРОВЬЕ, ПАТРОНЫ") tell(p,"cool","supply",75) end return true end
    -- ---------- calls: robbers of the city, while nobody else is wanted
    Swat.CALLS=Swat.CALLS or {{-1986,1420,"ОГРАБЛЕНИЕ НА ВЕСТ-САЙДЕ"},{-664,2120,"НАЛЁТ НА ШЕСТОЙ АВЕНЮ"},{146,1500,"НАЛЁТ НА ПЯТОЙ АВЕНЮ"},{786,2980,"ВЗЛОМ НА МЭДИСОН"},{1176,1480,"ОГРАБЛЕНИЕ НА ПАРК-АВЕНЮ"},{1816,3080,"НАЛЁТ НА ТРЕТЬЕЙ АВЕНЮ"},{-1404,1420,"СТРЕЛЬБА НА БРОДВЕЕ"},{-1986,3060,"ВЗЛОМ НА ВЕСТ-САЙДЕ"}}
    -- R145: a call comes from a street near one of the squad, and it is not always the same one
    Swat.KINDS={
        raid={words={"НАЛЁТ НА МАГАЗИН","ОГРАБЛЕНИЕ НА УЛИЦЕ","СТРЕЛЬБА У БАНКА"},pay=1100,xp=45,time=240},
        boss={words={"ВСТРЕЧА ГЛАВАРЕЙ","СХОДКА БАНДЫ"},pay=1900,xp=65,time=260},
        bomb={words={"ЗАЛОЖЕНА БОМБА","ВЗРЫВЧАТКА НА УЛИЦЕ"},pay=1700,xp=60,time=110},
        stash={words={"ПАРТИЯ ОРУЖИЯ","СКЛАД КОНТРАБАНДЫ"},pay=1500,xp=55,time=240},
    }
    local TURNS={"raid","bomb","stash","boss"}
    local function level(x,z) local e,d,along=R.near(x,z) return e and (e.a.y or 0)+(e.grade or 0)*along or 0,e,d end
    -- a free piece of pavement 150 to 620 studs from a point
    function S.near(at)
        local list={} for _,e in ipairs(R.edges) do if e.len>70 then local dx,dz=(e.a.x+e.dx*e.len*.5-at.X),(e.a.z+e.dz*e.len*.5-at.Z) if dx*dx+dz*dz<(620+e.len*.5)^2 then list[#list+1]=e end end end
        for try=1,#list>0 and 48 or 0 do
            local e=list[rnd:NextInteger(1,#list)] local u=rnd:NextNumber(.2,.8)*e.len local side=rnd:NextInteger(0,1)*2-1 local off=(e.curb or 20)+6.5
            local x,z=e.a.x+e.dx*u-e.dz*off*side,e.a.z+e.dz*u+e.dx*off*side local d=((x-at.X)^2+(z-at.Z)^2)^.5
            if d>150 and d<620 then S.tried=(S.tried or 0)+1
                local y,_,n=level(x,z) local pos=V(x,y+3.3,z) local cf=CFrame.lookAt(pos,pos+V(e.dz*side,0,-e.dx*side)) -- its face to the road
                if n and n>(e.curb or 20)+3 and abs(y-(at.Y or 0))<40 and #workspace:GetPartBoundsInBox(cf*C(0,.6,0),V(try<30 and 14 or 9,4.4,try<30 and 4 or 3))==0 then local hit=true for _,s in ipairs({-6,0,6}) do local q=workspace:Raycast((cf*C(s,0,0)).Position,V(0,-6,0)) if not q or q.Instance.Name=="Water" or abs(q.Position.Y-y)>1.4 then hit=false end end if hit then return cf end end
            end
        end
    end
    local function prop(model_,size,cf,color,mat) local p=Instance.new("Part") p.Anchored=true p.CanTouch=false p.Size=size p.CFrame=cf p.Color=rgb(color) p.Material=mat or Enum.Material.SmoothPlastic p.TopSurface=Enum.SurfaceType.Smooth p.BottomSurface=Enum.SurfaceType.Smooth p.Parent=model_ return p end
    local function ask(p,name,action,object,hold,fn) local q=Instance.new("ProximityPrompt") q.Name=name q.ActionText=action q.ObjectText=object q.HoldDuration=hold q.MaxActivationDistance=9 q.RequiresLineOfSight=false q.Style=Enum.ProximityPromptStyle.Custom q.Parent=p q.Triggered:Connect(function(who) if S.on[who] and near(who,p.Position,13) then fn(who) elseif not S.on[who] then c.note(who,"ЭТО ДЕЛО SWAT  •  ШТАБ UNIT 9 НА ВЕСТ-САЙДЕ") end end) return q end
    function S.show() local k=S.call workspace:SetAttribute("NYDCall",k and game:GetService("HttpService"):JSONEncode({x=k.at.X,z=k.at.Z,n=k.name,k=k.n,o=k.kind,l=k.left,t=k.kind=="bomb" and floor(workspace:GetServerTimeNow()+k.till-now()) or nil}) or nil) end
    function S.callOut(kind)
        local list={} for p in pairs(S.on) do if p.Parent and c.place(p) then list[#list+1]=p end end
        local who=#list>0 and list[rnd:NextInteger(1,#list)] local cf=who and S.near(c.place(who))
        if not cf then local best,bd local at=who and c.place(who) or base.Position for i,q in ipairs(Swat.CALLS) do local d=(V(X+q[1],3.3,q[2])-at).Magnitude if i~=S.lastCall and (not bd or d<bd) then best,bd=i,d end end S.lastCall=best local q=Swat.CALLS[best] cf=C(X+q[1],3.3,q[2]) end
        S.turn=(S.turn or 0)%#TURNS+1 kind=kind or TURNS[S.turn] local o=Swat.KINDS[kind] local at=cf.Position local extra=min(2,#list-1)
        local guns=({raid={"pistol","shotgun","rifle","pistol","rifle"},boss={"rifle","shotgun","rifle","rifle","shotgun"},bomb={"pistol","rifle","shotgun","rifle"},stash={"pistol","shotgun","rifle","rifle","pistol"}})[kind]
        local n=(kind=="bomb" and 2 or 3)+extra local posts={} for k=1,n do posts[k]={cf=cf*C((k-(n+1)/2)*3.6,0,k%2*1.2-.6),gun=guns[k],look=kind=="boss" and (k==1 and "body" or "guard") or "thug"} end
        local k={at=at,cf=cf,kind=kind,name=o.words[rnd:NextInteger(1,#o.words)],n=n,till=now()+o.time,g=c.Guards.group({at=at,posts=posts,reach=17,hear=60,cap=0,stars=0,near=420,once=true,tag=kind=="boss" and "ОХРАНА" or "",look="thug"})} S.call=k
        local m=Instance.new("Model") m.Name="SwatCall" local ground=cf*C(0,-3.2,0)
        if kind=="bomb" then
            local b=prop(m,V(2.2,1.1,1.5),ground*C(0,.6,3.2),0x23272B,Enum.Material.Metal) prop(m,V(1.9,.12,1.2),b.CFrame*C(0,.6,0),0xC9A227,Enum.Material.Metal) for i=-1,1 do local t=prop(m,V(.34,1.5,.34),b.CFrame*C(i*.5,.82,0)*A(0,0,math.pi/2),0xB3261E) t.Shape=Enum.PartType.Cylinder end
            local eye=prop(m,V(.8,.36,.08),b.CFrame*C(0,.1,-.78),0xFF3A2C,Enum.Material.Neon) local lamp=Instance.new("PointLight") lamp.Color=rgb(0xFF3A2C) lamp.Range=14 lamp.Brightness=2 lamp.Parent=eye
            ask(b,"SwatBomb","Обезвредить","Взрывное устройство",4.5,function() if S.call==k then S.callEnd(true) end end)
        elseif kind=="stash" then
            k.left=3 for i=1,3 do local b=prop(m,V(2.6,1.7,1.9),ground*C((i-2)*3.4,.9,3.4)*A(0,(i-2)*.2,0),0x6B5A3C,Enum.Material.WoodPlanks) prop(m,V(2.7,.16,2),b.CFrame*C(0,.5,0),0x2B2E33,Enum.Material.Metal) prop(m,V(2.7,.16,2),b.CFrame*C(0,-.5,0),0x2B2E33,Enum.Material.Metal)
                ask(b,"SwatCrate"..i,"Изъять","Ящик с оружием",1.4,function(who) if S.call~=k or b:GetAttribute("Taken") then return end b:SetAttribute("Taken",true) for _,q in ipairs(m:GetChildren()) do if (q.Position-b.Position).Magnitude<1.2 and q~=b then q:Destroy() end end b:Destroy() k.left-=1 S.show() squad("say","ИЗЪЯТО: "..(3-k.left).." ИЗ 3",who.DisplayName) if k.left<=0 then S.callEnd(true) end end) end
        end
        k.model=m m.Parent=workspace S.show() squad("call",k.name,at,n,kind) return k
    end
    -- the sum for a call: more with the rank and with every call in a row
    function S.worth(p,k) local o=Swat.KINDS[k.kind] local q=S.on[p] return floor((o.pay+150*k.n)*(1+.12*(S.rank(p)-1))*(1+.1*min(5,q and q.row or 0))/10)*10,o.xp end
    function S.callEnd(done)
        local k=S.call if not k then return end S.call=nil c.Guards.remove(k.g) if k.model then k.model:Destroy() end S.show() S.callAt=now()+(done and 11 or 20)
        for p,q in pairs(S.on) do local w=c.place(p) if done and w and (w-k.at).Magnitude<150 then local sum,xp=S.worth(p,k) q.row=(q.row or 0)+1 c.Economy.add(p,sum,"swat") S.xp(p,xp) tell(p,"cleared",k.name,sum,xp,q.row) if c.event then c.event(p,"call") end elseif not done then q.row=0 end end
        if not done and k.kind=="bomb" and c.blast then pcall(c.blast,k.at) end
    end
    -- ---------- five times a second: arrests, nets. Once a second: wages, fear, the list of the wanted
    local slow,eyes=0,0
    function S.tick()
        local t=now()
        for q,n in pairs(S.netted) do local _,h=c.rootOf(q) if not q.Parent or t>=n.till or not h or h.Health<=0 or not q:GetAttribute("OnFoot") then S.free(q) if q.Parent then tell(q,"out") end end end
        for p,k in pairs(S.holds) do
            if not p.Parent or not k.q.Parent or not S.reachable(p,k.q) then S.drop(p) if p.Parent then tell(p,"lost") end
            else k.t+=min(.4,t-k.last) k.last=t if k.t>=Swat.HOLD then S.arrest(p,k.q) end end
        end
        for id,s in pairs(S.strips) do if t>s.till then S.strips[id]=nil end end
        if t<slow then return end slow=t+.5
        local list={} local out=workspace:GetServerTimeNow()
        for _,q in ipairs(c.players()) do
            local n=c.stars(q) if q:GetAttribute("SwatUntil") and out>q:GetAttribute("SwatUntil") then q:SetAttribute("SwatPress",nil) q:SetAttribute("SwatUntil",nil) end if q:GetAttribute("SwatBlock") and out>q:GetAttribute("SwatBlock") then q:SetAttribute("SwatBlock",nil) end
            if (S.marked[q] or 0)>0 and S.marked[q]<t then S.marked[q]=nil q:SetAttribute("CopKiller",nil) end
            if S.on[q] and n>0 then S.ban(q,3) S.stop(q,"crime") end
            if not S.on[q] and S.hunted(q) and not q:GetAttribute("Jail") then
                local at=c.place(q) S.peak[q]=max(S.peak[q] or 0,n) list[#list+1]={u=q.UserId,n=q.DisplayName,s=n,x=at and floor(at.X),z=at and floor(at.Z),y=at and floor(at.Y),car=q:GetAttribute("OnFoot")~=true or nil,lost=q:GetAttribute("SearchFrom") and true or nil,hot=(S.marked[q] or 0)>t or nil}
                local best,bd for p in pairs(S.on) do local w=p.Parent and c.place(p) if w and at then local d=(w-at).Magnitude if not bd or d<bd then best,bd=p,d end end end
                local close=best and bd<330 and not S.inside(q) if close then tell(q,"fear",floor(bd),best.DisplayName,S.rank(best)) S.heat[q]=(S.heat[q] or 0)+(bd<220 and .5 or 0) q:SetAttribute("Fear",true) elseif q:GetAttribute("Fear") then q:SetAttribute("Fear",nil) tell(q,"fear") end
            elseif q:GetAttribute("Fear") then q:SetAttribute("Fear",nil) tell(q,"fear") end
            local w=S.was[q] or 0 S.was[q]=n if w>0 and n==0 then -- he got away: relief has its price
                local k=S.took[q] if (S.heat[q] or 0)>=8 and not (k and t-k.t<20) and not q:GetAttribute("Jail") then local sum=700*max(1,S.peak[q] or 1) c.Economy.add(q,sum,"slip") tell(q,"slipped",sum) squad("say",q.DisplayName.." УШЁЛ","СЛЕД ПОТЕРЯН") if c.event then c.event(q,"slip") end end S.heat[q]=nil S.peak[q]=nil
            end
        end
        table.sort(list,function(a,b) return a.s==b.s and a.u<b.u or a.s>b.s end)
        if t>=eyes then eyes=t+1
            local any=false
            for p,q in pairs(S.on) do if not p.Parent then S.on[p]=nil else any=true
                kit(p) if t>=q.payAt then q.payAt=t+60 S.wage(p,q) end
                local g=S.target(p) if not g and #list>0 then local at=c.place(p) local best,bd for _,o in ipairs(list) do if o.x and not o.lost then local d=at and ((o.x-at.X)^2+(o.z-at.Z)^2)^.5 or 0 local score=o.s*400-d if not bd or score>bd then best,bd=o,score end end end if best then S.pick(p,best.u) g=S.target(p) end end
                tell(p,"eyes",list,g and g.UserId or nil) end end
            if any and c.Guards then
                if S.call then if t>S.call.till then S.callEnd(false) squad("say","НЕ УСПЕЛИ","СЛЕДУЮЩИЙ ВЫЗОВ СКОРО") elseif #S.call.g.men>0 and c.Guards.alive(S.call.g)==0 and (S.call.kind=="raid" or S.call.kind=="boss") then S.callEnd(true) else local head=S.call.kind=="boss" and S.call.g.men[1] if head and not S.call.named then S.call.named=true head.h.MaxHealth=320 head.h.Health=320 local n=head.m:FindFirstChild("Tag") n=n and n:FindFirstChildWhichIsA("TextLabel",true) if n then n.Text="ГЛАВАРЬ" end end for p in pairs(S.on) do local w=c.place(p) if w and (w-S.call.at).Magnitude<75 then c.Guards.alarm(S.call.g,p,12) end end end
                elseif #list==0 then S.callAt=S.callAt or t+7 if t>=S.callAt then S.callOut() end end
            elseif S.call then S.callEnd(false) end
        end
    end
    -- R146: a minute of duty: the wage of the rank, more of it beside a colleague, and a premium for ten clean minutes
    function S.wage(p,q)
        local r=S.rank(p) local sum=Swat.WAGE[r] local at=c.place(p) local pair for o in pairs(S.on) do if o~=p and o.Parent then local w=c.place(o) if w and at and (w-at).Magnitude<Swat.PAIR then pair=o end end end
        if pair then sum=floor(sum*Swat.PAIRED) if not q.pair then q.pair=true tell(p,"say","НАПАРНИК РЯДОМ: "..pair.DisplayName,"ЖАЛОВАНЬЕ В ПОЛТОРА РАЗА БОЛЬШЕ") end else q.pair=nil end
        c.Economy.add(p,sum,"swat") S.xp(p,pair and 9 or 6) q.shift=(q.shift or 0)+1
        if q.shift>=Swat.SHIFT then q.shift=0 local more=Swat.WAGE[r]*5 c.Economy.add(p,more,"swat") S.xp(p,40) tell(p,"say","ЧИСТАЯ СМЕНА: ДЕСЯТЬ МИНУТ","ПРЕМИЯ +"..cash(more).."  •  +40 ОПЫТА") end
        return sum
    end
    function S.rebate(p,price) if not S.on[p] or type(price)~="number" or price<=0 then return 0 end return min(Swat.CAP,floor(price*Swat.OFF[S.rank(p)])) end
    function S.gone(p) S.free(p,true) S.on[p]=nil S.holds[p]=nil end
    function S.escape(p,by,left) squad("breakout",p.DisplayName,by and by.DisplayName) end
    -- ---------- what the devices ask
    local ops={duty=function(p,on) if on==true then local l=life(p) if not l or l.j~=1 then c.note(p,"СНАЧАЛА ПОСТУПИТЕ В ШТАБЕ UNIT 9") return end S.start(p) else S.stop(p,"self") end end,hold=S.hold,drop=S.drop,tear=S.tear,bribe=S.bribe,bribed=S.bribed,spikes=S.spikes,pop=S.popped,pulse=S.pulse,pick=S.pick,order=S.order,car=S.car,supply=function(p) return S.supply(p,true) end,siren=function(p,on) p:SetAttribute("Siren",on==true and p:GetAttribute("OnFoot")~=true or nil) end}
    S.ops=ops
    function S.ask(p,op,a,b) local f=type(op)=="string" and ops[op] if f then return f(p,a,b) end end
    spot(mark("join"),"SwatJoin","Поступить на службу","UNIT 9  •  спецотряд",{reach=11,hold=.5}).Triggered:Connect(function(p) if S.on[p] then S.stop(p,"self") else S.enlist(p) end end)
    spot(mark("locker"),"SwatLocker","Броня и патроны","Шкафчик",{reach=10,hold=.5}).Triggered:Connect(function(p) S.supply(p) end)
    spot(mark("table"),"SwatTable","Карта операций","Штабной стол",{reach=10}).Triggered:Connect(function(p) tell(p,"table") end)
    for i,k in ipairs({"bay1","bay2"}) do spot(mark(k)*C(0,3,-9),"SwatBay"..i,"Взять машину",i==1 and "Лучшая по вашему рангу" or "S.W.A.T. BASTION",{reach=13,hold=.4}).Triggered:Connect(function(p) if not S.on[p] then c.note(p,"СЛУЖЕБНЫЕ МАШИНЫ: СНАЧАЛА ПОСТУПИТЕ НА СЛУЖБУ") return end if i==2 then S.car(p,4) else local best=1 for n,q in ipairs(Swat.CARS) do if n~=4 and S.rank(p)>=q.rank then best=n end end S.car(p,best) end end) end
    model.Parent=workspace
    feed=Instance.new("RemoteEvent") feed.Name="SwatNet" feed.Parent=c.store S.feed=feed feed.OnServerEvent:Connect(function(p,op,a,b) S.ask(p,op,a,b) end)
    if not c.still then task.spawn(function() while true do task.wait(.2) local ok,err=pcall(S.tick) if not ok then warn("[NYD] swat: "..tostring(err)) task.wait(3) end end end) end
    return S
end
-- ------------------------------------------------------------------------------------------------ client
-- c: G,R,player,street,flow,Motors,Chase,store,say(title,sub,sec,color),chime(),sound(start,len,vol,parent,loop),row(text),go(place),ask(o,done),character(),
-- car() -> v,rig,spec, or nil,scene,pop()
function Swat.client(c)
    local G,R,player,street,flow,Motors=c.G,c.R,c.player,c.street,c.flow,c.Motors local X=R.origin
    local K={list={},cools={},strips={}} local net local Players=game:GetService("Players") local input=game:GetService("UserInputService")
    local BLUE,RED,GOLD,GREEN=0x6FA8FF,0xFF6A5C,0xFFC24A,0x9BE36C
    local function send(...) if net then net:FireServer(...) end end K.send=send
    function K.on() return player:GetAttribute("Swat")~=nil end
    function K.rank() return player:GetAttribute("Swat") or Swat.rank(player:GetAttribute("SwatX") or 0) end
    local function who(uid) for _,p in ipairs(Players:GetPlayers()) do if p.UserId==uid then return p end end end
    local function now() return workspace:GetServerTimeNow() end
    local function me() local _,r=c.character() if street.on then return r and r.Position end local v=c.car() return v and V(v.x,v.y or 0,v.z) end
    -- where somebody is: what stands here on the device, else what the server said a second ago
    local function spotOf(q)
        local p=who(q.u) if p then local a=flow.remote[q.u] if q.car and a and a.x then return V(a.x,a.y+2,a.z) end local r=p.Character and p.Character:FindFirstChild("HumanoidRootPart") if not q.car and r and r.Position.Y>-60 then return r.Position end end
        return q.x and V(q.x,q.y or 3,q.z) or nil
    end
    function K.wanted(uid) for _,q in ipairs(K.list) do if q.u==uid then return q end end end
    -- ---------- the line at the top: the target of an officer, the hunter of a criminal
    local function metres(d) return tostring(floor(d*.28+.5)).." м" end
    function K.busy() return K.on() or K.fear~=nil end
    function K.goal(at)
        if K.fear and not K.on() then local f=K.fear return f.d<95 and "SWAT СОВСЕМ РЯДОМ" or "SWAT ИДЁТ ЗА ВАМИ",f.who..", "..Swat.title(f.rank),metres(f.d),nil,nil,RED end
        if not K.on() then return end
        local q=K.target and K.wanted(K.target)
        if q then local p=spotOf(q) return (q.hot and "ЗА БОЙЦА: " or "ЦЕЛЬ: ")..q.n.."  "..string.rep("★",max(1,q.s)),q.lost and "СКРЫЛСЯ  •  ПОСЛЕДНЕЕ МЕСТО" or q.car and "В МАШИНЕ" or "ПЕШКОМ",p and metres((p-at).Magnitude),p,nil,q.hot and RED or GOLD end
        local k=K.call if k then local p=V(k.x,3,k.z) local left=k.t and max(0,floor(k.t-now())) return k.n..(left and "  •  "..left.." С" or ""),k.o=="bomb" and "ОБЕЗВРЕДЬТЕ БОМБУ" or k.o=="stash" and "ИЗЫМИТЕ ЯЩИКИ: ОСТАЛОСЬ "..(k.l or 3) or k.o=="boss" and "ВОЗЬМИТЕ ГЛАВАРЯ И ОХРАНУ" or "ОБЕЗВРЕДЬТЕ ГРАБИТЕЛЕЙ",metres((p-at).Magnitude),p,nil,left and left<30 and RED or BLUE end
        return "НА СЛУЖБЕ: "..Swat.title(K.rank()),"В ГОРОДЕ ТИХО  •  ЖДИТЕ ВЫЗОВА",nil,nil,nil,BLUE
    end
    function K.pins(out)
        local b=Swat.frame(R).Position out[#out+1]={key="unit9",icon="police",color=0x2F7BFF,name="UNIT 9  •  SWAT",x=b.X,z=b.Z} if not K.on() then return end
        for _,q in ipairs(K.list) do local p=spotOf(q) if p then out[#out+1]={key="w"..q.u,icon="race",color=q.hot and 0xFF3A2C or 0xFF8A3C,name=q.n.."  "..string.rep("★",max(1,q.s)),x=p.X,z=p.Z} end end
        local k=K.call if k then out[#out+1]={key="call",icon="race",color=BLUE,name=k.n,x=k.x,z=k.z} end
    end
    -- ---------- the prompt at whoever may be taken
    local pr
    local function prompt()
        local best,part,bd if K.on() and street.on and not street.menu then local at=me() if at then for _,q in ipairs(K.list) do local p=who(q.u) if p and not p:GetAttribute("Jail") then
            local root if q.car or p:GetAttribute("OnFoot")~=true then local a=flow.remote[q.u] if a and a.obj and ((a.vx or 0)^2+(a.vz or 0)^2)<13^2 then root=a.obj.PrimaryPart end else root=p.Character and p.Character:FindFirstChild("HumanoidRootPart") end
            if root then local d=(root.Position-at).Magnitude if d<17 and (not bd or d<bd) then best,part,bd=q,root,d end end end end end end
        if not best then if pr and pr.Enabled then pr.Enabled=false K.at=nil end return end
        if not pr or not pr.Parent then
            pr=Instance.new("ProximityPrompt") pr.Name="Arrest" pr.Style=Enum.ProximityPromptStyle.Custom pr.HoldDuration=Swat.HOLD pr.RequiresLineOfSight=false pr.KeyboardKeyCode=Enum.KeyCode.E pr.ActionText="Задержать"
            pr.PromptButtonHoldBegan:Connect(function() if K.at then send("hold",K.at) end end) pr.PromptButtonHoldEnded:Connect(function() task.delay(.35,function() send("drop") end) end)
        end
        K.at=best.u pr.MaxActivationDistance=best.car and 14 or 9.5 pr.ObjectText=best.n.."  "..string.rep("★",max(1,best.s)) if pr.Parent~=part then pr.Parent=part end if not pr.Enabled then pr.Enabled=true end
    end K.prompt=prompt
    -- ---------- screens: fear at the edges, the net, the orders
    local pg=player:WaitForChild("PlayerGui")
    local function screen(name,order) local s=Instance.new("ScreenGui") s.Name=name s.ResetOnSpawn=false s.IgnoreGuiInset=true s.DisplayOrder=order s.Enabled=false s.Parent=pg return s end
    local function box(parent,x,y,w,h,color,alpha,round) local f=Instance.new("Frame") f.Position=UDim2.fromOffset(x,y) f.Size=UDim2.fromOffset(w,h) f.BackgroundColor3=rgb(color) f.BackgroundTransparency=alpha or 0 f.BorderSizePixel=0 f.Parent=parent if round then local u=Instance.new("UICorner") u.CornerRadius=UDim.new(0,round) u.Parent=f end return f end
    local function label(parent,x,y,w,h,text,size,color,font,align) local t=Instance.new("TextLabel") t.BackgroundTransparency=1 t.Position=UDim2.fromOffset(x,y) t.Size=UDim2.fromOffset(w,h) t.Text=text t.TextSize=size t.Font=font or Enum.Font.GothamBold t.TextColor3=rgb(color) t.TextXAlignment=align or Enum.TextXAlignment.Left t.TextTruncate=Enum.TextTruncate.AtEnd t.Parent=parent return t end
    local function button(parent,x,y,w,h,text,size,color,ink,fn) local b=Instance.new("TextButton") b.Position=UDim2.fromOffset(x,y) b.Size=UDim2.fromOffset(w,h) b.BackgroundColor3=rgb(color) b.BorderSizePixel=0 b.Selectable=false b.Font=Enum.Font.GothamBlack b.TextSize=size b.TextColor3=rgb(ink) b.Text=text b.Parent=parent local u=Instance.new("UICorner") u.CornerRadius=UDim.new(0,12) u.Parent=b b.Activated:Connect(fn) return b end
    local edge=screen("NYDFear",1) local sides={} for i=0,1 do local f=Instance.new("Frame") f.BorderSizePixel=0 f.Size=UDim2.fromScale(.2,1) f.Position=UDim2.fromScale(i*.8,0) f.Parent=edge local g=Instance.new("UIGradient") g.Rotation=i==0 and 0 or 180 g.Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0),NumberSequenceKeypoint.new(1,1)}) g.Parent=f sides[i+1]=f end
    local trap=screen("NYDNet",30) local card=box(trap,0,0,420,190,0x0D1218,.1,18) card.AnchorPoint=Vector2.new(.5,.5) card.Position=UDim2.fromScale(.5,.5) local cardScale=Instance.new("UIScale") cardScale.Parent=card
    local tTitle=label(card,16,12,388,24,"ВЫ В СЕТИ",20,RED,Enum.Font.GothamBlack,Enum.TextXAlignment.Center) local tBar=box(card,20,44,380,8,0x2A3440,0,4) local tFill=box(card,20,44,380,8,RED,0,4)
    local tear=button(card,20,64,380,66,"ЖМИТЕ, ЧТОБЫ ВЫРВАТЬСЯ",19,GOLD,0x14181F,function() send("tear") K.pull=(K.pull or 0)+1 end) tear.Name="NetTear" local pay=button(card,20,140,380,40,"ПРЕДЛОЖИТЬ ВЗЯТКУ",14,0x2B3645,0xF4F8FC,function() send("bribe") end) pay.Name="NetBribe"
    input.InputBegan:Connect(function(io) if trap.Enabled and (io.KeyCode==Enum.KeyCode.Space or io.KeyCode==Enum.KeyCode.E or io.KeyCode==Enum.KeyCode.ButtonA or io.KeyCode==Enum.KeyCode.ButtonX) then send("tear") K.pull=(K.pull or 0)+1 end end)
    local desk=screen("NYDOrders",20) local sheet=box(desk,0,0,460,316,0x0D1218,.05,18) sheet.AnchorPoint=Vector2.new(.5,.5) sheet.Position=UDim2.fromScale(.5,.5) local sheetScale=Instance.new("UIScale") sheetScale.Parent=sheet local rows={}
    label(sheet,20,14,300,24,"КОМАНДЫ ОТРЯДУ",18,0xF4F8FC,Enum.Font.GothamBlack) local dTarget=label(sheet,20,38,400,18,"",13,GOLD) button(sheet,404,12,42,40,"✕",18,0x2B3645,0xF4F8FC,function() desk.Enabled=false end).Name="OrdersClose"
    for i,o in ipairs(Swat.ORDERS) do local b=button(sheet,16,66+(i-1)*61,428,54,"",14,0x18202B,0xF4F8FC,function() send("order",o.k) desk.Enabled=false end) b.Name="Order_"..o.k rows[i]={b=b,o=o,name=label(b,16,8,250,20,o.name,16,0xF4F8FC,Enum.Font.GothamBlack),text=label(b,16,28,280,18,o.text,12,0x9DB0C2),state=label(b,300,0,112,54,"",13,GOLD,Enum.Font.GothamBlack,Enum.TextXAlignment.Right)} end
    local function left(k) return max(0,(K.cools[k] or 0)-os.clock()) end K.left=left
    function K.orders(show) desk.Enabled=show~=false and K.on() end
    local function paint()
        local vp=workspace.CurrentCamera.ViewportSize local s=clamp(min(vp.X/520,vp.Y/430),.6,1.25) cardScale.Scale=clamp(min(vp.X/470,vp.Y/420),.6,1.2) sheetScale.Scale=s
        if desk.Enabled then if not K.on() then desk.Enabled=false end local q=K.target and K.wanted(K.target) dTarget.Text=q and "Цель: "..q.n.."  "..string.rep("★",max(1,q.s)) or "Цели нет: сейчас никого не ищут"
            for _,r in ipairs(rows) do local ok=K.rank()>=r.o.rank local l=left(r.o.k) r.state.Text=not ok and Swat.title(r.o.rank) or l>0 and ceil(l).." С" or "ВПЕРЁД" r.state.TextColor3=rgb(not ok and 0x6F7F90 or l>0 and 0x9DB0C2 or GREEN) r.name.TextColor3=rgb(ok and 0xF4F8FC or 0x6F7F90) r.b.BackgroundColor3=rgb(ok and l<=0 and 0x1D2A3C or 0x141A22) end end
    end
    -- ---------- words
    local on={} K.words=on
    function on.say(a,b) c.say(a,b,3.4) end
    function on.hired() c.say("ДОБРО ПОЖАЛОВАТЬ В UNIT 9","ЛОВИТЕ ТЕХ, У КОГО ЗВЁЗДЫ: ДО $10,000 ЗА ОДНОГО",6,BLUE) c.chime() end
    on["on"]=function(r) c.say("ВЫ НА СЛУЖБЕ","SWAT  •  "..Swat.title(r),4,BLUE) c.chime() end
    function on.off(why) K.list={} K.target=nil c.say(why=="crime" and "ВАС ОТСТРАНИЛИ ОТ СЛУЖБЫ" or why=="corrupt" and "СЛУЖБА ВНУТРЕННЕЙ БЕЗОПАСНОСТИ" or "СЛУЖБА ОКОНЧЕНА",why=="crime" and "ПРЕСТУПЛЕНИЕ НА СЛУЖБЕ  •  ТЕПЕРЬ ИЩУТ ВАС" or why=="corrupt" and "ВЗЯТКУ ВИДЕЛИ  •  БЕГИТЕ" or nil,4.4,why~="self" and RED or BLUE) end
    function on.rank(r) c.say("НОВОЕ ЗВАНИЕ: "..Swat.title(r),Swat.GAIN[r],7,GOLD) c.chime() end
    function on.eyes(list,target) K.list=type(list)=="table" and list or {} if target~=K.target then K.target=target end end
    function on.call(name,_,_,kind) c.say(name,kind=="bomb" and "ДВЕ МИНУТЫ ДО ВЗРЫВА  •  ДЕРЖИТЕ КНОПКУ У БОМБЫ" or kind=="stash" and "ЗАБЕРИТЕ ТРИ ЯЩИКА, ПОКА ИХ НЕ УВЕЗЛИ" or kind=="boss" and "ГЛАВАРЬ С ОХРАНОЙ" or "ГРАБИТЕЛИ С ОРУЖИЕМ, РЯДОМ С ВАМИ",4.4,BLUE) c.chime() end
    function on.cleared(name,sum,xp,row) c.say("ВЫЗОВ ЗАКРЫТ","+"..cash(sum).."   •   ОПЫТ +"..(xp or 0)..((row or 0)>1 and "   •   ПОДРЯД: "..row or ""),4,GREEN) c.chime() end
    function on.caught(n,sum,xp,cop) c.say((cop and "ПОЙМАН ЗА БОЙЦА: " or "ЗАДЕРЖАН: ")..n,"+"..cash(sum).."   •   ОПЫТ +"..xp,4.4,GREEN) c.chime() end
    function on.assist(n,sum) c.say("ПОМОЩЬ В ЗАДЕРЖАНИИ: "..n,"+"..cash(sum),3,GREEN) end
    function on.downed(n,sum,xp) c.say("ОБЕЗВРЕЖЕН: "..n,"+"..cash(sum).."   •   АРЕСТ СТОИТ ВТРОЕ БОЛЬШЕ",4,GREEN) end
    function on.hit(n) c.say("ЦЕЛЬ В СЕТИ: "..n,"ПОДОЙДИТЕ И ДЕРЖИТЕ «ЗАДЕРЖАТЬ»",3.4,GREEN) end
    function on.lost() if K.at then c.say("УШЁЛ ИЗ РУК",nil,1.6,RED) end end
    function on.arrest(a,b,n) if a~=player.DisplayName and b~=player.DisplayName then c.row("SWAT "..a.." задержал "..b.."  "..string.rep("★",max(1,n))) end end
    function on.officer(a,b) if b~=player.DisplayName then if K.on() then c.say("БОЕЦ ВЫВЕДЕН ИЗ СТРОЯ",b.."  •  ДВОЙНАЯ НАГРАДА ЗА АРЕСТ",5,RED) else c.row(b.." вывел из строя бойца SWAT "..a) end end end
    function on.wanted900(n) c.say("ВЫ ВЫВЕЛИ ИЗ СТРОЯ БОЙЦА SWAT","ПОЙМАЮТ: 15 МИНУТ ТЮРЬМЫ  •  ПРОДЕРЖИТЕСЬ 10 МИНУТ",7,RED) end
    function on.breakout(n,by) c.say("ПОБЕГ ИЗ BLACKROCK: "..n,by and "ПОМОГ "..by.."  •  ДВОЙНАЯ НАГРАДА" or "ДВОЙНАЯ НАГРАДА",5,RED) end
    function on.corrupt(n) if n~=player.DisplayName then c.row("Боец "..n.." попался на взятке. Теперь его ищут") end end
    function on.order(k,q,p) c.say(k..": "..q,"ПРИКАЗ ОТДАЛ "..p,3,BLUE) end
    function on.cool(k,sec) K.cools[k]=os.clock()+sec end
    function on.table() K.orders() end
    -- what a criminal hears
    function on.hunt(n,r) c.say("ЗА ВАМИ ВЫЕХАЛ SWAT",n..", "..Swat.title(r),5,RED) if c.sound then pcall(c.sound,1,3,.4,workspace.CurrentCamera,false) end end
    function on.fear(d,n,r) K.fear=d and {d=d,who=n,rank=r,at=os.clock()} or nil end
    function on.held(n) K.heldBy=os.clock()+1.6 c.say("ВАС ЗАДЕРЖИВАЮТ!","БЕГИТЕ ОТ "..tostring(n),1.8,RED) end
    function on.loose() K.heldBy=nil end
    function on.net(n,sum) K.price=sum c.say("ВАС НАКРЫЛИ СЕТЬЮ","ВЫРЫВАЙТЕСЬ!",2.6,RED) end
    function on.out() c.say("ВЫ ВЫРВАЛИСЬ","БЕГИТЕ",2.4,GREEN) end
    function on.stall(n) c.say("ДВИГАТЕЛЬ ЗАГЛОХ","ИМПУЛЬС SWAT: "..n,3,RED) end
    function on.force(k,r) c.say(k=="block" and "ВПЕРЕДИ КОРДОН" or k=="air" and "ЗА ВАМИ ВЫСЛАЛИ ВЕРТОЛЁТ" or k=="armour" and "ЗА ВАМИ ИДЁТ БРОНЯ" or "ЗА ВАМИ ЕЩЁ МАШИНЫ","ПРИКАЗ: "..r,3.6,RED) end
    function on.slipped(sum) K.fear=nil c.say("УШЛИ ОТ SWAT!","+"..cash(sum),5,GREEN) c.chime() end
    function on.bribe(uid,n,sum) c.ask({name="SwatBribe",title=n.." предлагает "..cash(sum),sub="Отпустить? Проверка ловит каждого третьего",yes="ВЗЯТЬ",no="АРЕСТ",sec=8},function(yes) send("bribed",uid,yes) end) end
    function on.flash(a,b) local e=Instance.new("Part") e.Anchored=true e.CanCollide=false e.CanTouch=false e.CanQuery=false e.CastShadow=false e.Material=Enum.Material.Neon e.Color=rgb(0x8FC4FF) e.Size=V(.5,.5,(b-a).Magnitude) e.CFrame=CFrame.lookAt(a:Lerp(b,.5)+V(0,2.4,0),b+V(0,2.4,0)) e.Transparency=.35 e.Parent=c.scene game:GetService("TweenService"):Create(e,TweenInfo.new(.45),{Transparency=1,Size=V(3,3,e.Size.Z)}):Play() game:GetService("Debris"):AddItem(e,.6) end
    -- ---------- the strips of spikes: everybody sees them, the wheels of a wanted car feel them
    function on.strip(id,cf,sec)
        local m=Instance.new("Model") m.Name="SwatStrip" local function part(size,at,color,mat) local p=Instance.new("Part") p.Anchored=true p.CanCollide=false p.CanTouch=false p.CanQuery=false p.CastShadow=false p.Size=size p.CFrame=cf*at p.Color=rgb(color) p.Material=mat p.Parent=m end
        part(V(20,.12,2.2),C(0,.12,0),0x1A1C20,Enum.Material.DiamondPlate) for i=0,8 do part(V(.22,.55,.22),C(-9+i*2.25,.38,(i%2)*1.1-.55)*A(0,.8,0),0xCED2D6,Enum.Material.Metal) end for _,x in ipairs({-9.7,9.7}) do part(V(.7,.24,2.4),C(x,.18,0),0x2F7BFF,Enum.Material.Neon) end
        m.Parent=c.scene K.strips[id]={m=m,cf=cf,till=os.clock()+sec}
    end
    local function strips(v)
        local t=os.clock() for id,s in pairs(K.strips) do if t>s.till then s.m:Destroy() K.strips[id]=nil elseif v and not K.on() and ((player:GetAttribute("Wanted") or 0)>0 or player:GetAttribute("CopKiller")) and not s.done then
            local p=s.cf:PointToObjectSpace(V(v.x,s.cf.Y,v.z)) if s.z and (s.z<0)~=(p.Z<0) and abs(p.X)<12.5 and abs(p.Z-s.z)<40 and abs((v.y or 0)-s.cf.Y)<5 then s.done=true local flat=c.Chase.burst(v,p.X>0 and 1 or 3) if flat then send("pop",id) end c.say("ШИПЫ SWAT",flat and "ШИНЫ ПРОБИТЫ" or "БРОНИРОВАННЫЕ ШИНЫ ВЫДЕРЖАЛИ",3,flat and RED or nil) if flat and c.pop then c.pop() end end s.z=p.Z end end
    end
    -- ---------- police cars of other players: the bar on the roof, the colour of the service, the siren
    local function dress(a,m)
        local kit=a.obj:GetAttribute("Kit") or "" local bar=m.squad~="army" and c.Chase.bar(a.obj,kit,a.obj:GetPivot()) or nil a.bar=bar a.dressed=a.obj a.lit=nil
        if m.doors then for _,p in ipairs(a.obj:GetChildren()) do local panel=p:IsA("BasePart") and p:GetAttribute("Panel") if panel=="DL" or panel=="DR" then p.Color=Color3.fromRGB(236,238,240) end end end if G.glideForget then G.glideForget(a.obj) end
    end
    local function lamps()
        for uid,a in pairs(flow.remote) do local m=a.obj and Motors[a.kind] if m and m.police then
            if a.dressed~=a.obj then pcall(dress,a,m) end local p=who(uid) local wail=p~=nil and p:GetAttribute("Siren")==true if a.bar then local b=wail and c.Chase.beat(flow.time) or 0 if a.lit~=b then a.lit=b c.Chase.flash(a.bar,b) end end
            local root=a.obj.PrimaryPart if wail and root and (not a.wail or a.wail.Parent~=root) and c.sound then a.wail=c.sound(1,8,.85,root,true) elseif not wail and a.wail then a.wail:Destroy() a.wail=nil end end end
    end K.lamps=lamps
    -- ---------- the page in the phone
    function K.page(p,w,h,u)
        local box_,text,para,btn,P=u.box,u.text,u.para,u.button,u.colors local x=player:GetAttribute("SwatX") or 0 local r=Swat.rank(x) local nxt=Swat.RANKS[r+1] local in_=player:GetAttribute("SwatIn") local duty=K.on()
        local a=box_(p,0,0,w,92,0x13233C,0,14) a.Name="SwatHead" text(a,14,8,w-150,24,in_ and Swat.title(r) or "UNIT 9  •  SWAT",18,P.paper,u.left,u.heavy) text(a,14,32,w-150,16,in_ and "Задержано: "..(player:GetAttribute("SwatN") or 0)..(nxt and (u.tall and "   •   ещё " or "   •   до звания "..nxt[1]..": ")..(nxt[2]-x) or "") or u.tall and "До $10,000 за одного" or "Ловите игроков со звёздами: до $10,000 за одного",12,0x9DB9DE,u.left)
        box_(a,14,62,w-28,8,0x22375A,0,4) box_(a,14,62,max(8,(w-28)*(nxt and (x-Swat.RANKS[r][2])/(nxt[2]-Swat.RANKS[r][2]) or 1)),8,0x5C9BFF,0,4)
        btn(a,w-130,10,118,40,not in_ and "В ШТАБ" or duty and "ЗАКОНЧИТЬ" or "НА СЛУЖБУ",12,duty and P.line or P.amber,duty and P.paper or P.ink,function() if not in_ then c.go({kind="mark",icon="●",name="UNIT 9",p=(Swat.frame(R)*C(-17,0,30)).Position}) u.close() else send("duty",not duty) task.delay(.4,u.draw) end end).Name="SwatDuty"
        local y=102
        if not duty then
            local s=u.scroll(p,0,y,w,h-y,250) para(s,4,0,w-24,240,"Штаб UNIT 9 на Вест-Сайде, синий значок на карте. Войдите и нажмите «Поступить на службу».\n\n•  урон по вам на треть меньше, преступники со звёздами видны на карте\n•  сеть, шипы, импульс, который глушит чужой двигатель\n•  с сержанта вы командуете патрулём, дальше кордоном, вертолётом и бронёй\n•  кто выведет вас из строя, сядет на 15 минут\n\nНа службу берут без розыска. Преступление на службе её заканчивает.",13,P.dim) return
        end
        local cw=(w-4*6)/5 for i,q in ipairs(Swat.CARS) do local m for _,o in ipairs(Motors) do if o.id==q.id then m=o end end local ok=r>=q.rank local b=btn(p,(i-1)*(cw+6),y,cw,50,"",11,ok and P.panel or P.ink,P.paper,function() send("car",i) u.close() end) b.Name="SwatCar"..i text(b,2,7,cw-4,18,m and m.series or q.id,u.tall and (#(m and m.series or "")>20 and 8 or 10) or 12,ok and P.paper or P.dim,u.mid,u.heavy) text(b,2,27,cw-4,15,ok and "ВЫЗВАТЬ" or Swat.title(q.rank),u.tall and 9 or 10,ok and P.mint or P.dim,u.mid) end y+=58
        local ow=(w-3*6)/4 for i,o in ipairs(Swat.ORDERS) do local ok=r>=o.rank local l=left(o.k) local b=btn(p,(i-1)*(ow+6),y,ow,50,"",11,ok and 0x1D2A3C or P.ink,P.paper,function() send("order",o.k) u.close() end) b.Name="SwatOrder"..i text(b,2,7,ow-4,18,o.name,u.tall and 11 or 13,ok and P.paper or P.dim,u.mid,u.heavy) text(b,2,27,ow-4,15,not ok and Swat.title(o.rank) or l>0 and ceil(l).." С" or "ПО ЦЕЛИ",u.tall and 9 or 10,ok and P.amber or P.dim,u.mid) end y+=60
        text(p,2,y,w,18,#K.list>0 and "В РОЗЫСКЕ" or "СЕЙЧАС НИКОГО НЕ ИЩУТ",12,P.dim,u.left,u.heavy) if r>=3 then local l=left("supply") btn(p,w-150,y-3,150,24,l>0 and "СНАБЖЕНИЕ "..ceil(l).." С" or "СНАБЖЕНИЕ",11,P.line,P.paper,function() send("supply") u.close() end).Name="SwatSupply" end y+=24 local at=me() local list=u.scroll(p,0,y,w,max(40,h-y),#K.list*48) list.Name="SwatList"
        for i,q in ipairs(K.list) do local row=box_(list,0,(i-1)*48,w-12,43,q.u==K.target and 0x3A2C18 or P.panel,0,12) text(row,12,4,w-170,19,q.n.."   "..string.rep("★",max(1,q.s)),14,q.hot and 0xFF7A5C or P.paper,u.left,u.heavy) local d=at and spotOf(q) text(row,12,23,w-170,16,(q.lost and "Скрылся" or q.car and "В машине" or "Пешком")..(d and "  •  "..metres((d-at).Magnitude) or "")..(q.hot and "  •  вывел из строя бойца" or ""),11,P.dim) btn(row,w-126,5,106,33,q.u==K.target and "ЦЕЛЬ" or "ВЫБРАТЬ",12,q.u==K.target and P.amber or P.line,q.u==K.target and P.ink or P.paper,function() send("pick",q.u) K.target=q.u u.draw() end).Name="SwatPick"..q.u end
    end
    -- ---------- every frame
    local slow,beat,phase=0,0,0 local hall
    function K.stalled() return (player:GetAttribute("Stall") or 0)>now() end
    function K.netted() return (player:GetAttribute("Net") or 0)>now() end
    function K.tick(dt)
        slow-=dt local v=c.car() strips(not street.on and v or nil)
        if slow<=0 then slow=.2
            local ok,t=pcall(function() local s=workspace:GetAttribute("NYDCall") return s and game:GetService("HttpService"):JSONDecode(s) end) K.call=ok and type(t)=="table" and t or nil
            prompt() lamps() paint()
            local wail=G.sirenOn==true and not street.on and v~=nil and select(3,c.car()).police==true if wail~=K.wail then K.wail=wail send("siren",wail) end
            local hq=workspace:FindFirstChild("NYDUnit9") hall=hall or hq and hq:FindFirstChild("Room_hq_unit9") K.hall=hall if hall and hq then local d=((workspace.CurrentCamera.CFrame.Position-Swat.frame(R).Position)*V(1,.4,1)).Magnitude local s=d<(K.shown and 900 or 780) if s~=K.shown then K.shown=s local h=G.estate and G.estate.house K.house=K.house or {m=hall,home=hq} if h then h.move(K.house,s) else hall.Parent=s and hq or nil end end if d<420 and not K.bays and G.trafficModel3 then K.bays={} task.spawn(K.show,K.bays) elseif K.bays then local s2=d<520 for _,m in ipairs(K.bays) do if (m.Parent~=nil)~=s2 then m.Parent=s2 and c.scene or nil end end end end
        end
        if K.fear and os.clock()-K.fear.at>1.6 then K.fear=nil end
        local n=K.netted() if trap.Enabled~=n then trap.Enabled=n end if n then local l=(player:GetAttribute("Net") or 0)-now() tFill.Size=UDim2.fromOffset(380*clamp(l/Swat.NET,0,1),8) pay.Text="ПРЕДЛОЖИТЬ ВЗЯТКУ"..(K.price and "  "..cash(K.price) or "") K.pull=max(0,(K.pull or 0)-dt*7) tear.Size=UDim2.fromOffset(380-6*min(1,K.pull),66-4*min(1,K.pull)) end
        local f=not K.on() and K.fear local power=f and clamp(1.15-f.d/300,0,1) or (K.heldBy or 0)>os.clock() and 1 or 0 local show=power>.02 if edge.Enabled~=show then edge.Enabled=show end
        if show then phase+=dt*(2.2+power*3.2) local a=math.sin(phase*2) for i,s in ipairs(sides) do local red=(a>0)==(i==1) s.BackgroundColor3=rgb(red and 0xFF2A2A or 0x2A6BFF) s.BackgroundTransparency=1-(.16+.42*power)*(.45+.55*abs(a)) end
            beat-=dt if beat<=0 then beat=1.15-power*.62 local s=K.heart if not s then s=Instance.new("Sound") s.Name="Heart" s.SoundId="rbxasset://sounds/bass.wav" s.Parent=game:GetService("SoundService") K.heart=s end s.Volume=G.muted and 0 or .12+.4*power s.PlaybackSpeed=.62 s:Play() task.delay(.21,function() if s.Parent then s.PlaybackSpeed=.5 s:Play() end end) end end
    end
    function K.show(list) -- two cars of the squad in the open garage
        list=list or {} local t0=os.clock() local function rest() if os.clock()-t0>.002 then task.wait() t0=os.clock() end return true end local base=Swat.frame(R) local Rooms=require(script.Parent:WaitForChild("Rooms")) for i,q in ipairs({{"gclass_t3",0x15181F},{"bastion_t3",0x15181D}}) do local ok,m=pcall(G.trafficModel3,q[1],q[2],nil,nil,rest) if ok and m then m.Name="Unit9Car" m:PivotTo(Rooms.mark("hq_unit9",base,"bay"..i)) c.Chase.bar(m,q[1],m:GetPivot()) m.Parent=c.scene list[#list+1]=m end end return list
    end
    task.spawn(function() net=c.store:WaitForChild("SwatNet",120) if net then net.OnClientEvent:Connect(function(op,...) if on[op] then on[op](...) end end) end end)
    return K
end
return Swat
