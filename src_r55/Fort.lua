-- R162. SOLITUDE is a fortress. Whoever owns the island has an anti-aircraft battery with it: strangers' helicopters are warned and shot down, a stranger who
-- got ashore is taken back to the pier by the guard. For money: a second battery that also fires at police helicopters, sentry guns, a garrison with watch
-- towers, a fence with searchlights, a radar. The board of the guard stands between the pad and the house. The server decides everything here (workspace.NYDFort
-- ="aa;gun;men;wall;radar;name", player.FortOK), the devices build what the levels ask for, turn the aerial and aim the guns.
local Fort={}
local C,V,A=CFrame.new,Vector3.new,CFrame.Angles
local M=Enum.Material
local pi,abs,min,max,floor,clamp,sin,cos,sqrt,atan2=math.pi,math.abs,math.min,math.max,math.floor,math.clamp,math.sin,math.cos,math.sqrt,math.atan2
Fort.DATA=require(script.Parent:WaitForChild("FortData"))
Fort.AT={x=-4060,z=4270}
Fort.WARN,Fort.FIRE=950,760 -- how near a stranger's machine may come
Fort.RADAR=1.42 -- with the radar everything reaches so much further
Fort.EVERY={2.4,1.4} -- seconds between two rockets
Fort.POLICE={14,18} -- a police helicopter is let alone so long, then every so many seconds one rocket
Fort.GRACE,Fort.OUT,Fort.OUT2=3,14,8 -- a man ashore: seconds until the guns fire, until he is taken away, the same with the fence
Fort.SLOTS={
    {id="aa",name="ПВО",max=2,free=1,price={0,450000},text={"Сбивает вертолёты чужих игроков","Вторая установка, перезарядка быстрее, бьёт и по вертолёту полиции"}},
    {id="gun",name="ТУРЕЛИ",max=2,price={280000,520000},text={"Четыре пулемёта на берегу: стреляют по чужим и по спецназу","Восемь пулемётов, урон вдвое больше"}},
    {id="men",name="ГАРНИЗОН",max=2,price={200000,420000},text={"Четыре охранника и вышка","Восемь охранников и вторая вышка со снайпером"}},
    {id="wall",name="ПЕРИМЕТР",max=1,price={240000},text={"Забор вокруг острова, ворота у причала, прожекторы. Чужих вывозят вдвое быстрее"}},
    {id="radar",name="РАДАР",max=1,price={150000},text={"ПВО видит и стреляет в полтора раза дальше"}},
}
Fort.byId={} for _,s in ipairs(Fort.SLOTS) do Fort.byId[s.id]=s end
Fort.LET={"ТОЛЬКО Я","И ДРУЗЬЯ","И БАНДА"}
function Fort.shore(a) local c,s=cos(a),sin(a) local rz=s>0 and 142 or 118 return 1/sqrt((c/112)^2+(s/rz)^2)+5*sin(3*a+.6)+3.5*sin(5*a+2) end -- the same line as in module Luna
function Fort.ring(a,inset,y) local r=Fort.shore(a)-inset return C(Fort.AT.x+cos(a)*r,y or .3,Fort.AT.z+sin(a)*r)*A(0,atan2(-cos(a),-sin(a)),0) end -- looks out to the sea
-- what stands where. need: {slot, level}; head: the piece that turns, at that height
local L={}
local function put(kind,cf,slot,level,o) o=o or {} o.kind,o.cf,o.slot,o.level=kind,cf,slot,level L[#L+1]=o return o end
put("console",C(Fort.AT.x+15,.3,Fort.AT.z+38),nil,0)
for i,a in ipairs({.72,2.45}) do put("aa_base",Fort.ring(a,22),"aa",i,{aa=i,parts={{"aa_head",C(0,3,0)},{"aa_tubes",C(0,6.75,0)}}}) end
put("radar",Fort.ring(6.15,17)*A(0,-pi/2,0),"radar",1,{parts={{"dish",C(-.6,12,0)}}})
for i,a in ipairs({1.05,2.1,3.9,5.5,.5,2.75,4.7,3.55}) do put("gun_base",Fort.ring(a,9),"gun",i>4 and 2 or 1,{gun=i,parts={{"gun_head",C(0,3.2,0)}}}) end
for i,a in ipairs({2.95,.3}) do put("tower",Fort.ring(a,14),"men",i,{tower=i}) end
for i,a in ipairs({.9,2.28,4.2,5.2}) do put("lamp",Fort.ring(a,8),"wall",1,{lamp=i,parts={{"lamp_head",C(0,4.4,0)}}}) end
Fort.GATE=3.3
do -- the fence follows the shore: fields of twelve studs from one post of the gate round to the other
    put("gate",Fort.ring(Fort.GATE,3.5),"wall",1) local P={} local a=Fort.GATE local n=720
    for i=0,n do local b=a+2*pi*i/n local r=Fort.shore(b)-3.5 P[#P+1]={cos(b)*r,sin(b)*r,b} end
    local g=Fort.ring(Fort.GATE,3.5) local function side(q) return (V(Fort.AT.x+q[1],.3,Fort.AT.z+q[2])-g.Position).Magnitude end
    local i,j=1,#P while side(P[i])<11 do i+=1 end while side(P[j])<11 do j-=1 end
    local len=0 for k=i+1,j do len+=sqrt((P[k][1]-P[k-1][1])^2+(P[k][2]-P[k-1][2])^2) end local fields=math.ceil(len/12) local step=len/fields local run,last=0,P[i] Fort.FIELDS=fields
    for k=i+1,j do run+=sqrt((P[k][1]-P[k-1][1])^2+(P[k][2]-P[k-1][2])^2) if run>=step-1e-6 or k==j and run>step*.5 then run-=step local p,q=last,P[k] last=q
        local m=V(Fort.AT.x+(p[1]+q[1])/2,.3,Fort.AT.z+(p[2]+q[2])/2) local d=V(q[1]-p[1],0,q[2]-p[2]) local x=d.Unit -- x of the piece runs along the fence, -z looks out
        put("fence",CFrame.fromMatrix(m,x,V(0,1,0),x:Cross(V(0,1,0))),"wall",1) end end
end
for i=0,9 do local a=i*pi/5+.15 put("buoy",C(Fort.AT.x+cos(a)*232,-6,Fort.AT.z+sin(a)*232)*A(0,-a,0),"aa",1,{sea=true}) end
Fort.PIECES=L
function Fort.free(x,z,r) -- does nothing of the fortress stand there (palms of module LunaPark)
    for _,q in ipairs(L) do if q.kind~="buoy" then local p=q.cf.Position if (p.X-x)^2+(p.Z-z)^2<((r or 0)+(q.kind=="aa_base" and 10 or q.kind=="tower" and 7 or q.kind=="gate" and 11 or 6))^2 then return false end end end return true
end
function Fort.has(lv,q) return lv~=nil and (q.slot==nil or (lv[q.slot] or 0)>=q.level) end
function Fort.pack(lv,name) return string.format("%d;%d;%d;%d;%d;%s",lv.aa or 0,lv.gun or 0,lv.men or 0,lv.wall or 0,lv.radar or 0,name or "") end
function Fort.read(s) if type(s)~="string" then return nil end local a,g,m,w,r,n=s:match("^(%d);(%d);(%d);(%d);(%d);(.*)$") if not a then return nil end return {aa=tonumber(a),gun=tonumber(g),men=tonumber(m),wall=tonumber(w),radar=tonumber(r),name=n} end
function Fort.frame(e) local r=e.r if not r then return C(e.p[1],e.p[2],e.p[3])*A(0,e.y or 0,0) end return CFrame.new(e.p[1],e.p[2],e.p[3],r[1],r[2],r[3],r[4],r[5],r[6],r[7],r[8],r[9]) end
-- ================================================================================================ the server
-- c: R,store,players(),rootOf(p),owns(p),life(p),touch(p),cash(p),spend(p,n),friend(p,q),guest(p),copter(),pier(),Force,Guards,stars(p),cops() (folder),hurt(p,h,dmg,from),note(p,text),tell,now,still
function Fort.server(c)
    local X=c.R.origin local O=C(X,0,0) local S={hint={},air={},shots={},ashore={},lv=nil,hosts={},ok={},errors=0,downed=0} local clock=c.now or os.clock
    local net=Instance.new("RemoteEvent") net.Name="FortNet" net.Parent=c.store S.net=net local function tell(p,...) if c.tell then c.tell(p,...) else net:FireClient(p,...) end end
    local mid=V(X+Fort.AT.x,0,Fort.AT.z) local function flat(p) return sqrt((p.X-mid.X)^2+(p.Z-mid.Z)^2) end
    local function near(reach,...) for _,q in ipairs(c.players()) do local r=c.rootOf(q) if r and flat(r.Position)<reach then tell(q,...) end end end
    local solids=Instance.new("Folder") solids.Name="NYDFort" solids.Parent=workspace S.solids=solids
    function S.shelf(p) local l=c.life(p) if not l then return end l.fort=type(l.fort)=="table" and l.fort or {} local f=l.fort for _,s in ipairs(Fort.SLOTS) do f[s.id]=clamp(floor(tonumber(f[s.id]) or 0),s.free or 0,s.max) end f.let=clamp(floor(tonumber(f.let) or 2),1,3) return f end
    function S.trust(p) -- may he be here
        if #S.hosts==0 then return true end if c.owns(p) then return true end if c.guest and c.guest(p) then return true end
        for _,h in ipairs(S.hosts) do local f=S.shelf(h) if f and (f.let>=2 and c.friend(h,p)~=false or f.let>=3 and h:GetAttribute("Gang")~=nil and p:GetAttribute("Gang")==h:GetAttribute("Gang")) then return true end end return false
    end
    local function build(lv) -- the solid boxes of what stands there now
        solids:ClearAllChildren() for _,q in ipairs(L) do if Fort.has(lv,q) and not q.sea then local d=Fort.DATA[q.kind] for _,s in ipairs(d and d.solids or {}) do local p=Instance.new("Part") p.Name="Fort_"..q.kind p.Size=V(s.s[1],s.s[2],s.s[3]) p.CFrame=O*q.cf*Fort.frame(s) p.Anchored=true p.Transparency=1 p.CanTouch=false p.CastShadow=false p.CanQuery=q.kind~="fence" p.Parent=solids end end end
        local a=Instance.new("Part") a.Name="Board" a.Size=V(1,1,1) a.Transparency=1 a.Anchored=true a.CanCollide=false a.CanTouch=false a.CanQuery=false a.CFrame=O*L[1].cf*C(0,3.4,2.4) a.Parent=solids
        local k=Instance.new("ProximityPrompt") k.ActionText="Пульт охраны" k.ObjectText="Остров SOLITUDE" k.MaxActivationDistance=10 k.HoldDuration=0 k.RequiresLineOfSight=false k.Style=Enum.ProximityPromptStyle.Custom k.Parent=a k.Triggered:Connect(function(p) S.open(p) end)
    end
    local function garrison(lv)
        if S.group then c.Guards.remove(S.group) S.group=nil end local n=lv and lv.men or 0 if n<1 or not c.Guards then return end
        local posts={} local function post(cf,gun,look) posts[#posts+1]={cf=O*cf,gun=gun,look=look or "guard"} end
        local x,z=Fort.AT.x,Fort.AT.z post(C(x-12,3.4,z+44)*A(0,pi,0),"rifle") post(C(x+36,3.4,z+50)*A(0,pi,0),"shotgun") post(Fort.ring(Fort.GATE,16,3.4)*C(7,0,0),"rifle") post(Fort.ring(2.95,14)*C(0,20.6,-2),"rifle","swat")
        if n>1 then post(Fort.ring(.3,14)*C(0,20.6,-2),"rifle","swat") post(C(x+56,3.4,z-40)*A(0,-.6,0),"rifle","swat") post(C(x-56,3.4,z-40)*A(0,.6,0),"rifle","swat") post(Fort.ring(1.6,8,3.4),"shotgun","swat") end
        S.group=c.Guards.group({id="fort",at=mid+V(0,3,0),posts=posts,reach=13,hear=0,cap=0,stars=0,near=520,barrels=n+1,sight=190,respawn=45,tag="ОХРАНА ОСТРОВА",trust=S.trust})
    end
    function S.count() -- who keeps the island, how strong it is
        local list,lv,here={},nil,false for _,p in ipairs(c.players()) do if c.owns(p) then here=true local f=S.shelf(p) if f and f.off~=true then list[#list+1]=p lv=lv or {} for _,s in ipairs(Fort.SLOTS) do lv[s.id]=max(lv[s.id] or 0,f[s.id]) end end end end
        S.hosts=list S.lv=lv local key=lv and Fort.pack(lv,list[1].DisplayName or list[1].Name) or here and "0;0;0;0;0;" or nil
        if key~=S.key then local old=Fort.read(S.key) S.key=key workspace:SetAttribute("NYDFort",key) local now_=Fort.read(key) local function same(a,b) if not a or not b then return a==b end for _,s in ipairs(Fort.SLOTS) do if a[s.id]~=b[s.id] then return false end end return true end
            if not same(old,now_) then if key then build(now_) else solids:ClearAllChildren() end if (old and old.men or 0)~=(now_ and now_.men or 0) then garrison(now_) end end end
        for _,p in ipairs(c.players()) do local ok=S.trust(p) if S.ok[p]~=ok then S.ok[p]=ok p:SetAttribute("FortOK",ok) end end
    end
    -- ---------- the air
    local function reach() local k=S.lv and S.lv.radar>0 and Fort.RADAR or 1 return Fort.WARN*k,Fort.FIRE*k end
    local function muzzle(i) local q=O*(i==2 and L[3] or L[2]).cf return q.Position+V(0,8,0) end
    function S.launch(at,who,done) -- the nearest battery fires; who: the player in the machine, nil for the police
        local two=S.lv and S.lv.aa>1 local i=two and (muzzle(2)-at).Magnitude<(muzzle(1)-at).Magnitude and 2 or 1 local T=clamp((muzzle(i)-at).Magnitude/250,1,3.6) S.shots[#S.shots+1]={t=clock()+T,who=who,done=done} S.fired=clock() near(3200,"launch",i,who and who.UserId or at,T) return T
    end
    function S.sky(t)
        local cop=c.copter() if not cop then return end local warn,fire=reach()
        for q,f in pairs(cop.fly) do local r=S.air[q]
            if f.m.ski or f.falling or S.ok[q]~=false or not S.lv then if r then S.air[q]=nil tell(q,"clear") end else local pos=V(f.x,f.y,f.z) local d=flat(pos)
                if d<warn then if not r then r={t=t,n=0} S.air[q]=r tell(q,"warn",S.hosts[1] and (S.hosts[1].DisplayName or S.hosts[1].Name) or "") for _,h in ipairs(S.hosts) do if (r.told or 0)<t then c.note(h,"К ОСТРОВУ ПОДЛЕТАЕТ "..(q.DisplayName or q.Name)) end end r.told=t+20 end
                    if (d<fire or t-r.t>6) and t-r.t>1.6 and not r.shot and t>=(S.nextAt or 0) then S.nextAt=t+Fort.EVERY[S.lv.aa>1 and 2 or 1] r.shot=true r.n+=1
                        S.launch(pos,q,function() r.shot=nil local g=cop.fly[q] if not g or g~=f or f.falling then return end local far=flat(V(f.x,f.y,f.z))>warn*1.35 if far then return end
                            if cop.wound(q,900,nil)==3 then S.downed+=1 for _,h in ipairs(S.hosts) do c.note(h,"ПВО ОСТРОВА СБИЛА ВЕРТОЛЁТ: "..(q.DisplayName or q.Name)) end end end) end
                elseif d>warn*1.12 and r then S.air[q]=nil tell(q,"clear") end end end
        for q in pairs(S.air) do if not cop.fly[q] then S.air[q]=nil if q.Parent then tell(q,"clear") end end end
        if S.lv and S.lv.aa>1 and c.Force then -- the helicopter of the police: it brings one squad, then the battery wakes up
            for _,p in ipairs(c.players()) do local st=S.ok[p] and c.Force.debug(p) local u=st and st.air local k="air"
                if u and u.pos and not u.dead and flat(u.pos)<430 then S.cop=S.cop or {} local w=S.cop[u] if not w then w=t+Fort.POLICE[1] S.cop[u]=w end
                    if t>=w then S.cop[u]=t+Fort.POLICE[2] S.launch(u.pos,nil,function() if not u.dead and st.air==u then u.hp=0 c.Force.fell(p,st,u) S.downed+=1 for _,h in ipairs(S.hosts) do c.note(h,"ПВО ОСТРОВА СБИЛА ВЕРТОЛЁТ ПОЛИЦИИ") end end end) end end end
        end
        for i=#S.shots,1,-1 do local s=S.shots[i] if t>=s.t then table.remove(S.shots,i) s.done() end end
    end
    -- ---------- the shore
    local function sees(a,b,m) local rp=RaycastParams.new() rp.FilterDescendantsInstances={solids,m,c.cops and c.cops() or solids} rp:AddToFilter(c.R.glass or {}) rp.RespectCanCollide=true return not workspace:Raycast(a,b-a,rp) end
    function S.gunAt(at,m) local best,bd for _,q in ipairs(L) do if q.gun and Fort.has(S.lv,q) then local p=(O*q.cf).Position+V(0,4.6,0) local d=(p-at).Magnitude if d<230 and (not bd or d<bd) and sees(p,at,m) then best,bd=q,d end end end return best,bd end
    function S.beach(t)
        for _,h in ipairs(S.hosts) do local r=not S.hint[h] and c.rootOf(h) if r and flat(r.Position)<150 and h:GetAttribute("OnFoot")==true and not h:GetAttribute("Taxi") then S.hint[h]=true c.note(h,"ПУЛЬТ ОХРАНЫ ОСТРОВА СТОИТ У ДОРОЖКИ К ДОМУ") end end
        if not S.lv then for p in pairs(S.ashore) do S.ashore[p]=nil end return end
        for _,p in ipairs(c.players()) do local r,h=c.rootOf(p) local w=S.ashore[p]
            local on=S.ok[p]==false and r and h and h.Health>0 and p:GetAttribute("OnFoot")==true and r.Position.Y>-30 and r.Position.Y<140 and flat(r.Position)<190 for _,k in ipairs({"InScene","Flying","Taxi","Studio","Down","InApartment","InParking"}) do if p:GetAttribute(k) then on=false end end
            if not on then if w then S.ashore[p]=nil tell(p,"off") end else
                local limit=S.lv.wall>0 and Fort.OUT2 or Fort.OUT if not w then w={t=t} S.ashore[p]=w tell(p,"trespass",limit) for _,q in ipairs(S.hosts) do c.note(q,"НА ОСТРОВЕ ЧУЖОЙ: "..(p.DisplayName or p.Name)) end end
                if S.group then c.Guards.alarm(S.group,p,6) end
                if S.lv.gun>0 and t-w.t>Fort.GRACE and t>=(w.fire or 0) then w.fire=t+.5 local q,d=S.gunAt(r.Position,p.Character) if q then near(700,"fire",q.gun,r.Position) if math.random()<.8 then c.hurt(p,h,S.lv.gun>1 and 15 or 8,(O*q.cf).Position) end end end
                if t-w.t>limit and h.Health>0 then S.ashore[p]=nil local at=c.pier() if at then r.AssemblyLinearVelocity=Vector3.zero r.CFrame=at end tell(p,"out") end end end
        if S.lv.gun>0 and c.cops then -- the squad that came down the rope for somebody who belongs here
            local hot=false for _,p in ipairs(c.players()) do local r=c.rootOf(p) if S.ok[p] and r and (c.stars(p) or 0)>1 and flat(r.Position)<200 then hot=true break end end
            if hot and t>=(S.copAt or 0) then S.copAt=t+.5 local shots=0 for _,m in ipairs(c.cops():GetChildren()) do if m:GetAttribute("Police") and not m:GetAttribute("Guard") and shots<S.lv.gun*2 then local h,r=m:FindFirstChildOfClass("Humanoid"),m:FindFirstChild("HumanoidRootPart") if h and r and h.Health>0 and flat(r.Position)<190 then
                local q=S.gunAt(r.Position,m) if q then shots+=1 near(700,"fire",q.gun,r.Position) if math.random()<.7 then m:SetAttribute("LastHit",(r.Position-(O*q.cf).Position).Unit) h:TakeDamage(S.lv.gun>1 and 24 or 13) end end end end end end
        end
    end
    -- ---------- the board
    function S.state(p) local f=S.shelf(p) if not f then return end local o={off=f.off==true,let=f.let,cash=c.cash(p),downed=S.downed} for _,s in ipairs(Fort.SLOTS) do o[s.id]=f[s.id] end return o end
    function S.open(p) if not c.owns(p) then c.note(p,"ПУЛЬТ СЛУШАЕТСЯ ТОЛЬКО ХОЗЯИНА ОСТРОВА") return false end tell(p,"panel",S.state(p)) return true end
    function S.act(p,what,x)
        if not c.owns(p) then return false end local f=S.shelf(p) if not f then return false end
        if what=="buy" then local s=type(x)=="string" and Fort.byId[x] if not s or f[s.id]>=s.max then return false end local price=s.price[f[s.id]+1] if c.cash(p)<price or not c.spend(p,price) then c.note(p,"НЕ ХВАТАЕТ ДЕНЕГ") tell(p,"panel",S.state(p)) return false end f[s.id]+=1 c.touch(p) S.count() tell(p,"panel",S.state(p),s.id) return true
        elseif what=="on" then f.off=x~=true or nil c.touch(p) S.count() tell(p,"panel",S.state(p)) return true
        elseif what=="let" and type(x)=="number" and x%1==0 and x>=1 and x<=3 then f.let=x c.touch(p) S.count() tell(p,"panel",S.state(p)) return true elseif what=="open" then return S.open(p) end return false
    end
    net.OnServerEvent:Connect(function(p,what,x) S.act(p,what,x) end)
    function S.gone(p) S.hint[p]=nil S.ok[p]=nil S.air[p]=nil S.ashore[p]=nil task.defer(S.count) end
    local slow=0 function S.tick() local t=clock() if t>=slow then slow=t+2 S.count() end if S.lv then S.sky(t) S.beach(t) elseif next(S.air) then S.sky(t) end end
    if not c.still then task.spawn(function() while true do task.wait(.25) local ok,err=pcall(S.tick) if not ok then S.errors+=1 S.last=err warn("[NYD] fort: "..tostring(err)) task.wait(3) end end end) end
    return S
end
-- ================================================================================================ the device
-- c: G,R,Rooms,Park,breathe(),player,store,street,say(a,b,seconds,colour),freeze(on)
Fort.BANK=82322702862747 -- tools/rooms/fort_sound.py
Fort.CLIP={warn={0,1.2},lock={1.5,.6},launch={2.5,3},siren={6,4},gun={10.5,.4}}
function Fort.client(c)
    local G,R,me=c.G,c.R,c.player local X=R.origin local O=C(X,0,0) local part=c.Park.part local K={errors=0,built={},flights={},guns={},aas={},lamps={}} local mid=V(X+Fort.AT.x,0,Fort.AT.z)
    local top=Instance.new("Folder") top.Name="NYDFortress" top.Parent=workspace K.top=top local store=game:GetService("ReplicatedStorage") local players=game:GetService("Players") local function rgb(h) return Color3.fromRGB(floor(h/65536)%256,floor(h/256)%256,h%256) end
    local function clock() return os.clock() end
    local function play(name,parent,vol,loop) if G.muted then return end local q=Fort.CLIP[name] local s=Instance.new("Sound") s.SoundId="rbxassetid://"..string.format("%.0f",Fort.BANK) s.Volume=vol or .6 s.Looped=loop==true s.RollOffMinDistance=60 s.RollOffMaxDistance=1400 s.Parent=parent or workspace
        local function region() local z=NumberRange.new(q[1],q[1]+q[2]) if loop then s.LoopRegion=z end s.PlaybackRegion=z s.PlaybackRegionsEnabled=true end if s.IsLoaded then region() s:Play() else s.Loaded:Once(function() if s.Parent then region() s:Play() end end) end
        if not loop then game:GetService("Debris"):AddItem(s,q[2]+4) end return s end
    -- ---------- the pieces: built near by, one after another; a level that is gone goes
    local function model(kind,cf) local shelf=store:FindFirstChild("NYDAssets") local src=shelf and shelf:FindFirstChild(Fort.DATA[kind].model) if not src then return end local m=Instance.new("Model") m.Name="Fort_"..kind if c.Rooms.dress(m,src,C())==0 then m:Destroy() return end
        for _,p in ipairs(m:GetChildren()) do if p:IsA("BasePart") then p.CastShadow=(G.quality or 2)>=3 and kind~="fence" end end m.WorldPivot=C() if cf then m:PivotTo(cf) end return m end
    local kits={} local function copy(kind,cf) local t=kits[kind] if not t then t=model(kind) if not t then return end kits[kind]=t end local m=t:Clone() m:PivotTo(cf) return m end
    local function raise(i) local q=Fort.PIECES[i] local at=O*q.cf local b={q=q,at=at,parts={}} local m=copy(q.kind,at) if not m then return false end m.Parent=top b.m=m
        for _,s in ipairs(q.parts or {}) do local h=copy(s[1],at*s[2]) if not h then m:Destroy() return false end h.Parent=top b.parts[#b.parts+1]={m=h,cf=s[2],kind=s[1]} end
        for k,s in ipairs(Fort.DATA[q.kind].live or {}) do if (G.quality or 2)>=2 then local l=Instance.new("PointLight") l.Color=rgb(tonumber(s.c,16)) l.Range=s.r l.Brightness=s.b l.Shadows=false l.Enabled=false local p=part(m,at*C(s.p[1],s.p[2],s.p[3]),V(.2,.2,.2),0,nil,{alpha=1}) l.Parent=p game:GetService("CollectionService"):AddTag(l,"NYDNight") end end
        if q.kind=="buoy" then local p=part(m,at*C(0,7.1,0),V(.9,.9,.9),0xFF4A30,M.Neon,{shape=Enum.PartType.Ball}) b.blink=p end
        if q.lamp then local h=b.parts[1].m local g=part(h,at*C(0,4.4,-1.1),V(2.4,2.4,.12),0xFFF6DC,M.Neon) g.Name="Glass" g.Transparency=1 b.glass=g local a0,a1=Instance.new("Attachment"),Instance.new("Attachment") a0.CFrame=C(0,0,0) a1.CFrame=C(0,0,-150) a0.Parent=g a1.Parent=g
            local r=Instance.new("Beam") r.Attachment0=a0 r.Attachment1=a1 r.Width0=2.3 r.Width1=26 r.FaceCamera=true r.LightEmission=.9 r.LightInfluence=0 r.Color=ColorSequence.new(rgb(0xFFF4D8)) r.Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,.62),NumberSequenceKeypoint.new(1,1)}) r.Segments=6 r.Enabled=false r.Parent=g b.beam=r end
        if q.aa then b.yaw,b.pitch=0,.5 K.aas[q.aa]=b elseif q.gun then b.yaw,b.pitch=0,0 K.guns[q.gun]=b elseif q.lamp then K.lamps[q.lamp]=b end K.built[i]=b return true end
    local function drop(i) local b=K.built[i] K.built[i]=nil b.m:Destroy() for _,s in ipairs(b.parts) do s.m:Destroy() end local q=b.q if q.aa then K.aas[q.aa]=nil elseif q.gun then K.guns[q.gun]=nil elseif q.lamp then K.lamps[q.lamp]=nil end end
    local REACH={700,900,1200,1600} -- how far one sees it
    local function look(d) -- d: from the island
        local lv=K.lv local reach=REACH[G.quality or 2] local on=lv~=nil and d<reach if not on then if d>reach+250 or not lv then for i in pairs(K.built) do drop(i) end end return end
        for i in pairs(K.built) do if not Fort.has(lv,Fort.PIECES[i]) then drop(i) end end if K.busy then return end
        for i,q in ipairs(Fort.PIECES) do if not K.built[i] and Fort.has(lv,q) then K.busy=true task.spawn(function() local ok,err=pcall(function() local t0=os.clock() for j=i,#Fort.PIECES do if K.lv and not K.built[j] and Fort.has(K.lv,Fort.PIECES[j]) then if not raise(j) then break end if os.clock()-t0>.002 then c.breathe() t0=os.clock() end end end end) if not ok then K.errors+=1 K.last=err warn("[NYD] fort: "..tostring(err)) end task.wait(.5) K.busy=nil end) return end end
    end
    -- ---------- where something is that is shot at
    local function whereIs(who) if typeof(who)=="Vector3" then return who end local p=type(who)=="number" and players:GetPlayerByUserId(who) local r=p and p.Character and p.Character:FindFirstChild("HumanoidRootPart") return r and r.Position end
    local function aim(b,at,from) local l=(O*b.q.cf*C(0,from,0)):PointToObjectSpace(at) return atan2(-l.X,-l.Z),clamp(atan2(l.Y,sqrt(l.X*l.X+l.Z*l.Z)),-.2,1.35) end
    local function turn(a,b,k) local d=(b-a+pi)%(2*pi)-pi return a+clamp(d,-k,k) end
    -- ---------- the message at the top of the screen
    local gui,box_,big,small,tone local function banner(a,b,hot) if not a then if gui then gui.Enabled=false end if tone then tone.s:Destroy() tone=nil end return end
        if not gui then gui=Instance.new("ScreenGui") gui.Name="NYDFortHud" gui.ResetOnSpawn=false gui.IgnoreGuiInset=true gui.DisplayOrder=46 gui.Parent=me:WaitForChild("PlayerGui") box_=Instance.new("Frame") box_.AnchorPoint=Vector2.new(.5,0) box_.BorderSizePixel=0 box_.BackgroundTransparency=.12 box_.Parent=gui local u=Instance.new("UICorner") u.CornerRadius=UDim.new(0,12) u.Parent=box_ local s=Instance.new("UIStroke") s.Color=rgb(0xFFFFFF) s.Transparency=.55 s.Thickness=2 s.Parent=box_
            local function line(y,h,size,font) local t=Instance.new("TextLabel") t.BackgroundTransparency=1 t.Size=UDim2.new(1,-20,0,h) t.Position=UDim2.new(0,10,0,y) t.TextSize=size t.Font=font t.TextColor3=rgb(0xFFFFFF) t.TextScaled=false t.Parent=box_ return t end big=line(8,26,21,Enum.Font.GothamBlack) small=line(34,20,14,Enum.Font.GothamBold) big.Name="Big" small.Name="Small" end
        local w=workspace.CurrentCamera.ViewportSize local wide=min(420,w.X-24) box_.Size=UDim2.fromOffset(wide,62) box_.Position=UDim2.new(.5,0,0,w.X<w.Y and 132 or 64) big.TextSize=wide<390 and 18 or 21 small.TextSize=wide<390 and 12 or 14 box_.BackgroundColor3=rgb(hot and 0xB3121B or 0x8A3A12) big.Text=a small.Text=b or "" gui.Enabled=true K.shown=a
        local kind=hot and "lock" or "warn" if not tone or tone.kind~=kind then if tone then tone.s:Destroy() end local s=play(kind,workspace,.34,true) tone=s and {kind=kind,s=s} or nil end end K.banner=banner
    -- ---------- a rocket in the air
    local function launch(i,who,T)
        local b=K.aas[i] local base=O*Fort.PIECES[i+1].cf local tip=b and b.parts[2].m:GetPivot()*C((i%2==0 and -1 or 1)*.64,.6,-6.4) or base*C(0,8,-4) local to=whereIs(who) if not to then return end
        local m=copy("missile",tip) if not m then m=Instance.new("Model") part(m,tip,V(.7,.7,6),0xDFE2E0,M.SmoothPlastic) m.WorldPivot=tip end m.Parent=top local body=m:FindFirstChildWhichIsA("BasePart") local tail=part(m,tip*C(0,0,2.8),V(.4,.4,.4),0xFFD9A0,M.Neon,{alpha=.2,light=26,power=3}) tail.Name="Tail"
        local a0,a1=Instance.new("Attachment"),Instance.new("Attachment") a0.Position=V(0,.5,0) a1.Position=V(0,-.5,0) a0.Parent=tail a1.Parent=tail local tr=Instance.new("Trail") tr.Attachment0=a0 tr.Attachment1=a1 tr.Lifetime=1.7 tr.LightInfluence=.6 tr.FaceCamera=true tr.Color=ColorSequence.new(rgb(0xF4F1EA),rgb(0x9A9C9E)) tr.Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,.12),NumberSequenceKeypoint.new(1,1)}) tr.WidthScale=NumberSequence.new({NumberSequenceKeypoint.new(0,1),NumberSequenceKeypoint.new(1,4.6)}) tr.Parent=tail
        K.flights[#K.flights+1]={m=m,tail=tail,who=who,to=to,t0=clock(),T=T,from=tip.Position,up=tip.Position+tip.LookVector*46+V(0,16,0),at=tip} play("launch",tail,1) if b then b.till=clock()+T+2 b.who=who b.kick=clock() end return m end K.launch=launch
    local function flights() for k=#K.flights,1,-1 do local f=K.flights[k] local u=(clock()-f.t0)/f.T local now_=whereIs(f.who) if now_ then f.to=now_ end
        if u>=1 then table.remove(K.flights,k) if G.boom then G.boom.fire(f.to,12) end f.m:Destroy() else local e=u^1.35 local a,b=f.from:Lerp(f.up,e),f.up:Lerp(f.to,e) local p=a:Lerp(b,e) local d=b-a if d.Magnitude>.1 then f.at=CFrame.lookAt(p,p+d) f.m:PivotTo(f.at) end end end end
    -- ---------- what the server says
    local on={} K.on=on
    function on.warn(name) K.air={name=name or "",t=clock()} end function on.clear() K.air=nil end
    function on.launch(i,who,T) launch(i,who,T) if who==me.UserId then K.hit=clock()+T+.4 end end
    function on.trespass(limit) K.land={t=clock(),limit=limit} end function on.off() K.land=nil end
    function on.out() K.land=nil c.say("ОХРАНА ВЫВЕЗЛА ВАС НА ПРИЧАЛ","SOLITUDE принимает только своих",5,0xFF8A5E) end
    function on.fire(i,to) local b=K.guns[i] if not b then return end b.aimAt,b.till=to,clock()+1.4 b.flash=clock()
        local g=b.parts[1].m:GetPivot() local from=g*V(0,1.15,-6.2) play("gun",b.parts[1].m:FindFirstChildWhichIsA("BasePart"),.8) for k=0,2 do task.delay(k*.085,function() if not b.m.Parent then return end local f2=b.parts[1].m:GetPivot()*V(k%2==0 and .36 or -.36,1.15,-6.2) local d=to+V(math.random()-.5,math.random()-.5,math.random()-.5)*2-f2 local len=d.Magnitude if len<3 then return end local p=part(top,CFrame.lookAt(f2+d*.5,to),V(.1,.1,min(len,46)),0xFFDFA0,M.Neon,{alpha=.25}) game:GetService("Debris"):AddItem(p,.05) end) end end
    -- ---------- the board
    local ink,panel_,line,paper,dim,amber,mint,red_=0x0C1118,0x161D27,0x2B3645,0xF4F8FC,0x9DB0C2,0xFFAE54,0x7CF0A8,0xFF6A5E local view,pg
    local function fr(p,x,y,w,h,col,r,class) local f=Instance.new(class or "Frame") f.BorderSizePixel=0 f.Position=UDim2.fromOffset(x,y) f.Size=UDim2.fromOffset(w,h) if col then f.BackgroundColor3=rgb(col) else f.BackgroundTransparency=1 end if r then local u=Instance.new("UICorner") u.CornerRadius=UDim.new(0,r) u.Parent=f end f.Parent=p return f end
    local function tx(p,x,y,w,h,s,size,col,al,font,wrap) local t=fr(p,x,y,w,h,nil,nil,"TextLabel") t.Text=s t.TextSize=size t.TextColor3=rgb(col or paper) t.TextXAlignment=al or Enum.TextXAlignment.Left t.Font=font or Enum.Font.GothamBold if wrap then t.TextWrapped=true t.TextYAlignment=Enum.TextYAlignment.Top end return t end
    local function bt(p,x,y,w,h,s,size,bg,fg,fn,name) local b=fr(p,x,y,w,h,bg,10,"TextButton") b.Text=s b.TextSize=size b.TextColor3=rgb(fg) b.Font=Enum.Font.GothamBlack b.AutoButtonColor=true b.Selectable=false b.Name=name or "B" b.Activated:Connect(fn) return b end
    local function cash(n) return "$"..tostring(floor(n)):reverse():gsub("(%d%d%d)","%1,"):reverse():gsub("^,","") end
    function K.close() if not K.open then return end K.open=nil if view then view:Destroy() view=nil end if pg then pg:Destroy() pg=nil end if c.street then c.street.menu=false end c.freeze(false) end
    local function send(...) if K.net then K.net:FireServer(...) end end
    function K.draw(s,fresh)
        if not pg then pg=Instance.new("ScreenGui") pg.Name="NYDFortPanel" pg.ResetOnSpawn=false pg.IgnoreGuiInset=true pg.DisplayOrder=58 pg.Parent=me:WaitForChild("PlayerGui") end if view then view:Destroy() end K.state=s
        local vp=workspace.CurrentCamera.ViewportSize local tall=vp.X<vp.Y*1.05 local W,H=tall and 400 or 760,tall and 712 or 440 local k=min((vp.X-12)/W,(vp.Y-(tall and 70 or 12))/H,1.35)
        view=fr(pg,0,0,vp.X,vp.Y,0x05070A) view.BackgroundTransparency=.4 view.Active=true local p=fr(view,(vp.X-W*k)/2,(vp.Y-H*k)/2+(tall and 20 or 0),W,H,ink,22) p.Name="Panel" local sc=Instance.new("UIScale") sc.Scale=k sc.Parent=p local e=Instance.new("UIStroke") e.Color=rgb(0x3A4656) e.Thickness=2 e.Parent=p
        tx(p,22,14,W-110,24,"ОХРАНА ОСТРОВА",20,paper,nil,Enum.Font.GothamBlack) tx(p,22,38,W-110,16,s.off and "Выключена: прилететь может любой" or "Чужие сюда не попадут",12,s.off and red_ or dim) bt(p,W-62,12,46,40,"×",24,line,paper,function() K.close() end,"Close")
        local y=66 bt(p,20,y,tall and 360 or 210,36,s.off and "ВКЛЮЧИТЬ" or "ВЫКЛЮЧИТЬ",14,s.off and mint or line,s.off and ink or paper,function() send("on",s.off==true) end,"Power") local lx=tall and 20 or 246 if tall then y+=44 end tx(p,lx,y,90,36,"ПУСКАТЬ",12,dim) local bw=tall and 90 or 128 for i,n in ipairs(Fort.LET) do bt(p,lx+(tall and 76 or 84)+(i-1)*(bw+6),y,bw,36,n,tall and 11 or 12,s.let==i and amber or line,s.let==i and ink or paper,function() send("let",i) end,"Let"..i) end y+=48
        local rh=tall and 100 or 58 for i,q in ipairs(Fort.SLOTS) do local r=fr(p,20,y,W-40,rh-6,fresh==q.id and 0x1E3A2C or panel_,12) r.Name="Row_"..q.id local lv=s[q.id] or 0 local full=lv>=q.max tx(r,14,tall and 8 or 7,110,20,q.name,15,paper,nil,Enum.Font.GothamBlack) for d=1,q.max do fr(r,14+(d-1)*30,tall and 32 or 31,26,7,d<=lv and mint or line,3) end
            tx(r,tall and 130 or 140,tall and 8 or 6,tall and 220 or 390,tall and 44 or 40,full and q.text[lv] or q.text[lv+1],12,full and dim or 0xD6E0EA,nil,Enum.Font.GothamMedium,true)
            if full then tx(r,tall and 14 or W-40-168,tall and 56 or 9,tall and 330 or 152,34,"СТОИТ НА ОСТРОВЕ",12,mint,tall and Enum.TextXAlignment.Left or Enum.TextXAlignment.Right) else local price=q.price[lv+1] local can=(s.cash or 0)>=price bt(r,tall and 14 or W-40-168,tall and 54 or 8,tall and 332 or 156,36,(lv>0 and "УСИЛИТЬ  " or "ПОСТАВИТЬ  ")..cash(price),13,can and amber or line,can and ink or dim,function() if K.sure==q.id..lv then K.sure=nil send("buy",q.id) else K.sure=q.id..lv local b=r:FindFirstChild("Buy") if b then b.Text="ТОЧНО?  "..cash(price) end end end,"Buy") end y+=rh end
    end
    on["panel"]=function(s,fresh) if not K.open then if c.street and c.street.menu then return end K.open=true if c.street then c.street.menu=true end c.freeze(true) end K.sure=nil K.draw(s,fresh) end
    local net=c.store:WaitForChild("FortNet",40) K.net=net if net then net.OnClientEvent:Connect(function(what,...) local f=on[what] if f then local ok,err=pcall(f,...) if not ok then K.errors+=1 K.last=err warn("[NYD] fort: "..tostring(err)) end end end) end
    function K.pins(out) if not K.lv then return end if me:GetAttribute("FortOK")==false then out[#out+1]={key="fort",icon="heist",color=0xFF5A4A,name="ЗАКРЫТОЕ НЕБО: ПВО острова",x=X+Fort.AT.x,z=Fort.AT.z} end end
    -- ---------- every frame
    local frame=0 local lastHud=0
    function K.step(eye,dt)
        frame+=1 local d=sqrt((eye.X-mid.X)^2+(eye.Z-mid.Z)^2) if frame%24==5 then local key=workspace:GetAttribute("NYDFort") if key~=K.key then K.key=key K.lv=Fort.read(key) end look(d) end
        if #K.flights>0 then flights() end local t=clock()
        if K.air or K.land or K.hit then if t-lastHud>.1 then lastHud=t if K.hit and t>K.hit then K.hit=nil end
                if K.hit then banner("РАКЕТА!","Она уже летит за вами",true) elseif K.air then if me:GetAttribute("Flying")==nil and t-K.air.t>2 then K.air=nil banner(nil) else banner("ЗАКРЫТОЕ НЕБО","Остров игрока "..K.air.name.." охраняет ПВО: разворачивайтесь",false) end elseif K.land then local left=max(0,math.ceil(K.land.limit-(t-K.land.t))) banner("ЧАСТНЫЙ ОСТРОВ","Охрана вывезет вас через "..left.." с",left<=4) if t-K.land.t>K.land.limit+4 then K.land=nil end end end
        elseif gui and gui.Enabled then banner(nil) end
        if d>1500 or not next(K.built) then return end
        local hh=G.light and G.light.hour and G.light.hour() or 12 local night=hh>=18.4 or hh<5.8
        for i,b in pairs(K.built) do local q=b.q
            if q.kind=="radar" then b.parts[1].m:PivotTo(b.at*b.parts[1].cf*A(0,-t*.85,0))
            elseif q.aa then local hot=b.till and t<b.till and whereIs(b.who) local y,p if hot then y,p=aim(b,hot,6.75) else y,p=sin(t*.17+q.aa)*.9,.46+.08*sin(t*.23) end b.yaw=turn(b.yaw,y,dt*(hot and 3.4 or .7)) b.pitch=turn(b.pitch,max(p,.1),dt*(hot and 2.4 or .5)) local kick=b.kick and max(0,1-(t-b.kick)*4) or 0
                local h=b.at*C(0,3,0)*A(0,b.yaw,0) b.parts[1].m:PivotTo(h) b.parts[2].m:PivotTo(h*C(0,3.75,0)*A(b.pitch,0,0)*C(0,0,kick*.8))
            elseif q.gun then local hot=b.till and t<b.till local y,p if hot then y,p=aim(b,b.aimAt,3.2+1.15) else y,p=sin(t*.35+q.gun*1.7)*.8,-.02 end b.yaw=turn(b.yaw,y,dt*(hot and 9 or 1)) b.pitch=turn(b.pitch,p,dt*(hot and 6 or 1)) b.parts[1].m:PivotTo((O*q.cf)*b.parts[1].cf*A(0,b.yaw,0)*A(b.pitch,0,0))
            elseif q.lamp then if b.night~=night then b.night=night b.beam.Enabled=night b.glass.Transparency=night and 0 or 1 end if night or frame%30==0 then b.parts[1].m:PivotTo(b.at*b.parts[1].cf*A(0,sin(t*.28+q.lamp*2)*1.1,0)*A(-.05+.05*sin(t*.4+q.lamp),0,0)) end
            elseif b.blink and (frame+i*7)%30==0 then b.blink.Transparency=(floor(t*1.1+i*.31)%2==0) and 0 or .75 end end
    end
    return K
end
return Fort
