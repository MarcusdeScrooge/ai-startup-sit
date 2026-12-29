-- R84: two in one car. One drives, the others sit beside and behind him and shoot out of the windows.
-- Street cars and patrol cars live on the device of the driver only. So his device sends what is round his car to those who ride
-- with him, twelve times a second, and they see his street instead of their own. What they hit is told to his device, and it decides.
local Ride={HZ=12,DELAY=.14,REACH=330,MOST=26}
local V,C,A=Vector3.new,CFrame.new,CFrame.Angles
local min,max,abs,floor,clamp,pi=math.min,math.max,math.abs,math.floor,math.clamp,math.pi
-- bodies without a back seat: only one can ride along
local ONE={} for w in string.gmatch("serafina spectra valor saba suprema e46 kirir lb85 cq89 alamo rod sprinter eurovan ambul lct travel r63_sirocco r63_velaro r64_vxr agerra flugel haul85","%S+") do ONE[w]=true end
function Ride.seats(motor) return motor and ONE[motor.asset] and 1 or 3 end
-- where one sits, in the frame of the car: inside, and on the edge of the window with a weapon in the hands
function Ride.place(motor,meta,seat)
    local st=meta and meta.steer local d=meta and meta.dims
    local c=st and V(st.c[1],st.c[2],st.c[3]) or V(-1.3,2.85,-1.6)
    local w,h=d and d.width or 7,d and d.height or 5.2
    local side=seat==2 and -1 or 1 local back=seat==1 and 0 or 2.75
    return V(side*abs(c.X),c.Y+.15,c.Z+1.75+back),V(side*(w*.5-.35),h*.62+1.05,c.Z+1.5+back)
end
-- ===================================================================== one packet
-- the car of the driver as it stands, then what is round it: place against the car, way it looks, how it is
local U16,I16=65536,32767
local function angle(a) return floor((a%(2*pi))/(2*pi)*U16+.5)%U16 end
local function unangle(n) return n/U16*2*pi end
local function short(x,k) return clamp(floor(x*k+.5),-I16,I16) end
Ride.HEAD,Ride.ITEM=31,17
function Ride.pack(serial,time,frame,speed,items)
    local n=min(#items,Ride.MOST)
    local b=buffer.create(Ride.HEAD+n*Ride.ITEM)
    local p=frame.Position local rx,ry,rz=frame:ToOrientation()
    buffer.writeu8(b,0,1) buffer.writeu16(b,1,serial%U16) buffer.writef64(b,3,time)
    buffer.writef32(b,11,p.X) buffer.writef32(b,15,p.Y) buffer.writef32(b,19,p.Z)
    buffer.writeu16(b,23,angle(rx)) buffer.writeu16(b,25,angle(ry)) buffer.writeu16(b,27,angle(rz))
    buffer.writeu8(b,29,clamp(floor(abs(speed)*.5+.5),0,255)) buffer.writeu8(b,30,n)
    for i=1,n do
        local q=items[i] local o=Ride.HEAD+(i-1)*Ride.ITEM
        local d=q.cf.Position-p local ax,ay,az=q.cf:ToOrientation()
        buffer.writeu8(b,o,q.id) buffer.writeu8(b,o+1,q.kit)
        buffer.writeu8(b,o+2,floor(q.color/65536)%256) buffer.writeu8(b,o+3,floor(q.color/256)%256) buffer.writeu8(b,o+4,q.color%256)
        buffer.writei16(b,o+5,short(d.X,64)) buffer.writei16(b,o+7,short(d.Y,64)) buffer.writei16(b,o+9,short(d.Z,64))
        buffer.writeu16(b,o+11,angle(ay))
        buffer.writeu8(b,o+13,floor(angle(ax)/256)) buffer.writeu8(b,o+14,floor(angle(az)/256))
        buffer.writeu8(b,o+15,q.flags) buffer.writeu8(b,o+16,q.tyres or 0)
    end
    return b
end
function Ride.unpack(b)
    local len=buffer.len(b)
    if len<Ride.HEAD or buffer.readu8(b,0)~=1 then return nil end
    local n=buffer.readu8(b,30)
    if n>Ride.MOST or len~=Ride.HEAD+n*Ride.ITEM then return nil end
    local x,y,z=buffer.readf32(b,11),buffer.readf32(b,15),buffer.readf32(b,19)
    if not (abs(x)<15000 and abs(y)<2000 and abs(z)<15000) then return nil end -- a number that is none fails here too
    local s={serial=buffer.readu16(b,1),time=buffer.readf64(b,3),speed=buffer.readu8(b,29)*2,items={}}
    s.frame=C(x,y,z)*CFrame.fromOrientation(unangle(buffer.readu16(b,23)),unangle(buffer.readu16(b,25)),unangle(buffer.readu16(b,27)))
    for i=1,n do
        local o=Ride.HEAD+(i-1)*Ride.ITEM
        local ax,az=buffer.readu8(b,o+13)*256,buffer.readu8(b,o+14)*256
        s.items[i]={id=buffer.readu8(b,o),kit=buffer.readu8(b,o+1),color=buffer.readu8(b,o+2)*65536+buffer.readu8(b,o+3)*256+buffer.readu8(b,o+4),
            cf=C(x+buffer.readi16(b,o+5)/64,y+buffer.readi16(b,o+7)/64,z+buffer.readi16(b,o+9)/64)*CFrame.fromOrientation(unangle(ax),unangle(buffer.readu16(b,o+11)),unangle(az)),
            flags=buffer.readu8(b,o+15),tyres=buffer.readu8(b,o+16)}
    end
    return s
end
-- flags of a body
Ride.BURNT,Ride.WRECK,Ride.POLICE,Ride.EMPTY,Ride.LIT,Ride.STOP,Ride.TRUCK,Ride.SIREN=1,2,4,8,16,32,64,128
local function has(n,bit) return floor(n/bit)%2==1 end
Ride.has=has
-- the places of one body in time; at(t) between two of them, a little ahead of the last one if the next is late
function Ride.track()
    local T={}
    local list={}
    function T.add(t,cf) if list[1] and t<=list[#list][1] then return end list[#list+1]={t,cf} if #list>6 then table.remove(list,1) end end
    function T.at(t)
        local n=#list
        if n==0 then return nil end
        if n==1 or t<=list[1][1] then return list[1][2] end
        for i=2,n do
            local a,b=list[i-1],list[i]
            if t<=b[1] then return a[2]:Lerp(b[2],(t-a[1])/max(1e-4,b[1]-a[1])) end
        end
        local a,b=list[n-1],list[n]
        local dt=max(1e-4,b[1]-a[1]) local k=min(t-b[1],.25)/dt
        return b[2]*C()+(b[2].Position-a[2].Position)*k
    end
    function T.speed() local n=#list if n<2 then return V() end local a,b=list[n-1],list[n] return (b[2].Position-a[2].Position)/max(1e-4,b[1]-a[1]) end
    function T.last() return list[#list] and list[#list][1] end
    return T
end
-- the clock of the other device: his time now, as far as the packets tell; it runs evenly even when they do not
function Ride.clock()
    local K={}
    local off
    function K.heard(theirs,mine)
        local o=theirs-mine
        if not off or abs(o-off)>1.5 then off=o elseif o>off then off+=(o-off)*.35 else off+=(o-off)*.03 end
    end
    function K.now(mine) return off and mine+off or nil end
    return K
end

-- ===================================================================== server
-- c: store,rootOf,carAt,carBearing,index(p),Motors,stars,setStars,spot(p,at,yaw) -> CFrame,players
function Ride.server(c)
    local players=c.players or game:GetService("Players")
    local net=Instance.new("RemoteEvent") net.Name="RideNet"
    local stream=Instance.new("UnreliableRemoteEvent") stream.Name="RideStream"
    local M={of={},with={},allow={},asked={}}
    local function say(p,a,b) net:FireClient(p,"say",a,b) end
    local function drives(q)
        return q and q.Parent and not q:GetAttribute("OnFoot") and not q:GetAttribute("NoCar") and not q:GetAttribute("InApartment") and not q:GetAttribute("InParking")
            and not q:GetAttribute("Studio") and not q:GetAttribute("InStore") and (q:GetAttribute("ShopVisit") or 0)==0 and c.carAt[q]~=nil
    end
    local function free(q)
        local n=Ride.seats(c.Motors[c.index(q) or 0]) local w=M.with[q] or {}
        for i=1,n do if not w[i] then return i end end
    end
    local function near(p,q) local root=c.rootOf(p) local at=c.carAt[q] return root and at and (root.Position-at).Magnitude<24 end
    function M.driver(p) local r=M.of[p] return r and r.q end
    function M.sit(p,q)
        if M.of[p] or not drives(q) or not p:GetAttribute("OnFoot") or p:GetAttribute("InStore") or p:GetAttribute("InApartment") or not near(p,q) then return end
        local root,h=c.rootOf(p) local seat=free(q)
        if not root or not h or h.Health<=0 then return end
        if not seat then say(p,"В МАШИНЕ НЕТ МЕСТ") return end
        M.with[q]=M.with[q] or {} M.with[q][seat]=p M.of[p]={q=q,seat=seat,t=os.clock()}
        -- one car, one trouble: the driver is the one they are after
        local n=max(c.stars(p),c.stars(q)) if n>c.stars(q) then c.setStars(q,n) end if c.stars(p)>0 then c.setStars(p,0) end
        root.Anchored=false
        p:SetAttribute("RideSeat",seat) p:SetAttribute("Ride",q.UserId)
        net:FireClient(p,"in",q.UserId,seat,q.DisplayName) net:FireClient(q,"with",p.UserId,p.DisplayName)
        return seat
    end
    function M.leave(p,why)
        local r=M.of[p] if not r then return end
        M.of[p]=nil if M.with[r.q] then M.with[r.q][r.seat]=nil if next(M.with[r.q])==nil then M.with[r.q]=nil end end
        if not p.Parent then return end
        p:SetAttribute("Ride",nil) p:SetAttribute("RideSeat",nil)
        local root,h=c.rootOf(p)
        local at,yaw=c.carAt[r.q] or r.at,c.carBearing[r.q] or 0
        if root and h and h.Health>0 and at and why~="dead" then
            root.Anchored=true root.CFrame=c.spot(p,at,yaw,r.seat) or C(at+V(7,4,0))
        end
        net:FireClient(p,"out",why) if r.q.Parent then net:FireClient(r.q,"gone",p.UserId,p.DisplayName) end
    end
    function M.empty(q,why) for _,p in pairs(table.clone(M.with[q] or {})) do M.leave(p,why) end end
    local function friends(p,q) local ok,yes=pcall(function() return p:IsFriendsWith(q.UserId) end) return ok and yes==true end
    local function finite(v,m) return typeof(v)=="Vector3" and v.X==v.X and v.Y==v.Y and v.Z==v.Z and v.Magnitude<m end
    local quota=setmetatable({},{__mode="k"})
    local function often(p,n) local t=os.clock() local q=quota[p] if not q or t-q.t>1 then q={t=t,n=0} quota[p]=q end q.n+=1 return q.n>n end
    net.OnServerEvent:Connect(function(p,op,a,b,d,e)
        if often(p,45) then return end
        if op=="ask" and type(a)=="number" then
            local q=players:GetPlayerByUserId(a)
            if not q or q==p or M.of[p] or not drives(q) or not near(p,q) then return end
            if not free(q) then say(p,"В МАШИНЕ НЕТ МЕСТ") return end
            if M.allow[q] and M.allow[q][p.UserId] or friends(p,q) then M.sit(p,q) return end
            local k=M.asked[p] if k and k.q==q and os.clock()-k.t<6 then return end
            M.asked[p]={q=q,t=os.clock()} say(p,"СПРАШИВАЕМ ВОДИТЕЛЯ") net:FireClient(q,"ask",p.UserId,p.DisplayName)
        elseif op=="answer" and type(a)=="number" then
            local q=players:GetPlayerByUserId(a) local k=q and M.asked[q]
            if not k or k.q~=p or os.clock()-k.t>30 then return end
            M.asked[q]=nil
            if b==true then M.allow[p]=M.allow[p] or {} M.allow[p][q.UserId]=true if not M.sit(q,p) then say(q,"ПОДОЙДИТЕ К МАШИНЕ") end
            else say(q,"ВОДИТЕЛЬ НЕ ПУСТИЛ") end
        elseif op=="leave" then M.leave(p,"self")
        elseif op=="drop" and type(a)=="number" then -- the driver sends somebody out
            for _,q in pairs(M.with[p] or {}) do if q.UserId==a then if M.allow[p] then M.allow[p][a]=nil end M.leave(q,"dropped") return end end
        elseif op=="hit" then -- a bullet of a passenger: number of the body, place and way in its frame, weight of the bullet
            local r=M.of[p] if not r then return end
            if type(a)=="number" and a%1==0 and a>=1 and a<=255 and finite(b,40) and finite(d,1.2) and type(e)=="number" and e>0 and e<=12 then net:FireClient(r.q,"hit",a,b,d,e,p.UserId) end
        elseif op=="blast" then
            local r=M.of[p] if not r or os.clock()-(r.blast or -9)<.25 then return end r.blast=os.clock()
            if type(a)=="number" and a%1==0 and a>=1 and a<=255 and finite(b,40) and type(d)=="number" and d>0 and d<=26 and type(e)=="number" and e>0 and e<=60 then net:FireClient(r.q,"blast",a,b,d,e,p.UserId) end
        elseif op=="done" and type(a)=="number" then -- the driver's device: that bullet was the last one it needed
            for _,q in pairs(M.with[p] or {}) do if q.UserId==a then net:FireClient(q,"done") end end
        end
    end)
    stream.OnServerEvent:Connect(function(p,b)
        local w=M.with[p] if not w or typeof(b)~="buffer" or buffer.len(b)>880 then return end
        for _,q in pairs(w) do stream:FireClient(q,b) end
    end)
    -- who drives home, into a shop, dies or leaves the game does not take anybody with him
    function M.tick()
        for p,r in pairs(table.clone(M.of)) do
            local _,h=c.rootOf(p)
            if not p.Parent then M.leave(p,"gone")
            elseif not h or h.Health<=0 then M.leave(p,"dead")
            elseif not drives(r.q) then M.leave(p,"stopped")
            else
                r.at=c.carAt[r.q]
                if c.stars(p)>0 then local n=max(c.stars(p),c.stars(r.q)) if n>c.stars(r.q) then c.setStars(r.q,n) end c.setStars(p,0) end
            end
        end
    end
    task.spawn(function() while true do task.wait(.25) M.tick() end end)
    players.PlayerRemoving:Connect(function(p) M.empty(p,"stopped") M.leave(p,"gone") M.allow[p]=nil M.asked[p]=nil end)
    net.Parent=c.store stream.Parent=c.store
    M.net=net
    return M
end

-- ===================================================================== on the device
-- c: G,player,street,flow,store,parent,character,car() -> v,rig,index ; chase,Chase,Motors,ui(text),say(text),arms,fade(on)
function Ride.client(c)
    local G,player,street,flow,Motors=c.G,c.player,c.street,c.flow,c.Motors
    local players=game:GetService("Players")
    local M={bodies={},count=0}
    local net,stream
    -- ---------- names of the bodies: both devices run the same version, the order is the same
    local KIT,NUMBER={},{}
    do
        local list={} for name in pairs(G.V3 or {}) do list[#list+1]=name end table.sort(list)
        for _,t in ipairs({"r73_cash","r73_swat"}) do list[#list+1]=t end
        for i,n in ipairs(list) do if i<=255 then KIT[i]=n NUMBER[n]=i end end
    end
    M.kits=KIT
    -- ---------- the driver: what is round him
    local known,used,serial,sent,sendAt,mates=setmetatable({},{__mode="k"}),{},0,0,0,0
    local function numberOf(obj,rec,t)
        local r=known[obj]
        if not r then
            for id,q in pairs(used) do if t-q.t>4 then used[id]=nil if q.obj then known[q.obj]=nil end end end
            local n=0 repeat serial=serial%255+1 n+=1 until not used[serial] or n>255
            if n>255 then return nil end
            r={id=serial,obj=obj} known[obj]=r used[serial]=r
        end
        r.t=t r.rec=rec
        return r.id
    end
    local function mask(g) local n=0 if g and g.flat then for k in pairs(g.flat) do if k<4 then n+=2^k end end end return n end
    function M.around(at,t)
        local list={}
        local function put(obj,flags,guns,rec,near)
            if not obj or not obj.Parent then return end
            local cf=obj:GetPivot() local d=(cf.Position-at).Magnitude
            if d>Ride.REACH or cf.Y<-60 then return end
            local kit=NUMBER[obj:GetAttribute("Kit") or ""] or NUMBER.corolla_t3
            list[#list+1]={obj=obj,cf=cf,d=d-(near or 0),flags=flags+(guns and guns.burnt and 1 or 0),tyres=mask(guns),kit=kit,color=rec.color or obj:GetAttribute("TrafficPaint") or 0xFFFFFF,rec=rec}
        end
        local lit=G.lightsOn==true and 16 or 0
        local function cop(k)
            put(k.model,4+(k.dead and 2 or 0)+(k.out and 8 or 0)+(k.dead and 0 or lit)+(k.v and k.v.brake and 32 or 0)+(k.unit=="swat" and 64 or 0)+((k.dead or k.leave) and 0 or 128),k.guns,
                {cop=k,color=k.unit=="army" and 0x4B5238 or k.heavy and 0x15181F or 0xFFFFFF},140)
        end
        for _,k in ipairs(street.cops) do cop(k) end
        local b=c.chase and c.chase.block for _,q in ipairs(b and b.cars or {}) do cop(q.cop) end
        for _,a in ipairs(flow.cars) do
            if a.obj and a.obj.Parent and not (a.hidden and flow.time<a.hidden) then
                put(a.obj,(a.wreck and 2 or 0)+lit+(a.velocity<3 and 32 or 0)+(a.cash and 64 or 0),a.guns,{car=a})
            end
        end
        table.sort(list,function(p,q) return p.d<q.d end)
        local out={}
        for i=1,min(#list,Ride.MOST) do local q=list[i] q.id=numberOf(q.obj,q.rec,t) if q.id then out[#out+1]=q end end
        return out
    end
    local function send(now)
        if now<sendAt then return end
        sendAt=max(now,sendAt+1/Ride.HZ-.004)
        local v,rig=c.car() if not rig or not rig.body or not rig.body.PrimaryPart then return end
        local frame=rig.body.PrimaryPart.CFrame
        sent+=1
        M.packet=Ride.pack(sent,now,frame,v.speed,M.around(frame.Position,now))
        if stream then stream:FireServer(M.packet) end
    end
    -- what a passenger hit
    local function target(id) local r=used[id] if r and r.obj and r.obj.Parent then return r.obj,r.rec end end
    function M.struck(id,at,way,harm,uid)
        local obj=target(id) if not obj then return end
        local cf=obj:GetPivot() local pos,dir=cf*at,cf:VectorToWorldSpace(way).Unit
        local q=RaycastParams.new() q.FilterType=Enum.RaycastFilterType.Include q.FilterDescendantsInstances={obj}
        local hit=workspace:Raycast(pos-dir*6,dir*14,q)
        local part=hit and hit.Instance
        if not part then local best for _,p in ipairs(obj:GetChildren()) do if p:IsA("BasePart") and p~=obj.PrimaryPart and p.Transparency<1 then local d=(p.Position-pos).Magnitude if not best or d<best then best,part=d,p end end end end
        if not part then return end
        local over=c.arms.onCar(part,hit and hit.Position or pos,hit and hit.Normal or -dir,dir,harm)
        if over and net then net:FireServer("done",uid) end
        return over
    end
    function M.blasted(id,at,radius,force,uid)
        local obj,rec=target(id) if not obj or not G.wave then return end
        local before=rec.cop and rec.cop.dead
        G.wave(obj:GetPivot()*at,radius,force,"mate",0)
        if rec.cop and rec.cop.dead and not before and net then net:FireServer("done",uid) end
    end

    -- ---------- the passenger
    local clock,mine,lastSerial,heard=nil,nil,nil,0
    local spare={}
    local function drop(o,hard)
        local m=o.obj if not m then return end o.obj=nil
        if o.wail then o.wail:Destroy() o.wail=nil end
        if hard or o.burnt or o.hurt then m:Destroy() return end
        m:PivotTo(C(0,-380,0)) if G.glideForget then G.glideForget(m) end
        local bin=spare[o.key] or {} spare[o.key]=bin
        if #bin<3 then bin[#bin+1]=m else m:Destroy() end
    end
    function M.vanished(obj) for _,o in pairs(M.bodies) do if o.obj==obj then drop(o,true) return true end end return false end -- R134
    local function clear() for id,o in pairs(M.bodies) do drop(o,true) M.bodies[id]=nil end for _,bin in pairs(spare) do for _,m in ipairs(bin) do m:Destroy() end end table.clear(spare) M.count=0 end
    local LIMIT={9,15,22,Ride.MOST} -- how many of them a device draws
    local function build(o)
        local name=KIT[o.kit] or "corolla_t3"
        o.key=name..o.color..(o.police and "p" or "")
        local bin=spare[o.key] local m=bin and table.remove(bin)
        if not m then
            if name=="r73_swat" or name=="r73_cash" then m=G.truck and G.truck(name:sub(5),o.color)
            else m=G.trafficModel3 and (G.trafficModel3(name,o.color) or G.trafficModel3("corolla_t3",o.color)) end
            if not m then return end
            if o.police then m.Name="PoliceCar" local lights=c.Chase.bar(m,name,m:GetPivot()) if lights then M.lights=M.lights or setmetatable({},{__mode="k"}) M.lights[m]=lights end end
            for _,p in ipairs(m:GetChildren()) do if p:IsA("BasePart") then p.CanCollide=false end end
        end
        m.Parent=c.parent
        o.obj=m o.state=nil o.guns={hp=1e9}
        return m
    end
    function M.heard(b,t)
        local s=typeof(b)=="buffer" and Ride.unpack(b) if not s or not street.ride then return end
        if lastSerial and (s.serial-lastSerial)%U16>U16/2 then return end -- an old packet that came late
        lastSerial=s.serial
        clock.heard(s.time,t) heard=t
        mine.add(s.time,s.frame) M.pace=s.speed
        for i,q in ipairs(s.items) do
            local o=M.bodies[q.id]
            if o and (o.kit~=q.kit or o.color~=q.color) then drop(o) o=nil M.bodies[q.id]=nil end
            if not o then o={kit=q.kit,color=q.color,police=has(q.flags,4),track=Ride.track()} M.bodies[q.id]=o end
            if o.burnt and not o.obj and not has(q.flags,1) then o=nil o={kit=q.kit,color=q.color,police=has(q.flags,4),track=Ride.track()} M.bodies[q.id]=o end -- R134: another car under the number of one that burst
            o.track.add(s.time,q.cf) o.flags=q.flags o.tyres=q.tyres o.t=t o.rank=i
        end
    end
    local function dress(o,now)
        local f,m=o.flags,o.obj
        if has(f,1) and not o.burnt then o.burnt=true if G.explodeCar then G.explodeCar(m,{power=1}) end return end
        local state=f%64-(f%2)
        if o.state~=state then
            o.state=state
            if G.trafficLamps and not o.burnt and not has(f,64) then pcall(G.trafficLamps,m,has(f,16),has(f,32)) end
            local open=has(f,8) if o.open~=open and G.trafficDoor and not has(f,64) then o.open=open pcall(G.trafficDoor,m,"L",open and 1 or 0) pcall(G.trafficDoor,m,"R",open and 1 or 0) end
        end
        if o.police then
            local on=has(f,128) and not o.burnt
            local lights=M.lights and M.lights[m] if lights then local p=on and c.Chase.beat(now) or -1 if o.beat~=p then o.beat=p c.Chase.flash(lights,p) end end
            local loud=on and not has(f,8)
            if loud and not o.wail and c.sound then o.wail=c.sound(1,8,.7,m.PrimaryPart,true) elseif not loud and o.wail then o.wail:Destroy() o.wail=nil end
        end
    end
    function M.start(uid,seat)
        street.ride={uid=uid,seat=seat} M.lean=0
        clock,mine,lastSerial,heard=Ride.clock(),Ride.track(),nil,os.clock()
        flow.closed=true -- his street, not mine
        M.doors(nil)
        if c.fade then c.fade() end
        c.arms.aimFor=nil c.arms.camFor=nil
        local _,_,h=c.character() if h then pcall(function() h:SetStateEnabled(Enum.HumanoidStateType.Jumping,false) end) end
        if c.changed then c.changed(true) end
    end
    function M.stop(why)
        if not street.ride then return end
        street.ride=nil clear() flow.closed=false flow.fill=flow.time+5 M.body=nil M.frame=nil
        if c.fade then c.fade() end
        c.arms.aimFor=nil c.arms.camFor=nil
        local _,hrp,h=c.character()
        if h then pcall(function() h:SetStateEnabled(Enum.HumanoidStateType.Jumping,true) h.Sit=false end) end
        if hrp then hrp.AssemblyLinearVelocity=V() hrp.AssemblyAngularVelocity=V() end
        if c.changed then c.changed(false) end
    end
    -- the car somebody drives, as this device shows it
    local function carOf(uid)
        if uid==player.UserId then
            local v,rig=c.car() if rig and rig.body and rig.body.PrimaryPart and not street.on then return rig.body.PrimaryPart.CFrame,Motors[c.index()],rig.kit and rig.kit.meta,rig.body end
            return
        end
        local a=flow.remote[uid]
        if a and a.obj and a.obj.Parent and not a.boomed then
            local rec=G.trafficSkins and G.trafficSkins[a.obj]
            return a.obj:GetPivot(),Motors[a.kind],rec and rec.meta,a.obj
        end
    end
    M.carOf=carOf
    local function smooth(x) return x*x*(3-2*x) end
    local leans=setmetatable({},{__mode="k"})
    -- everybody who rides along sits where his car is on THIS device, not where the network has him
    local function seat(p,dt)
        local uid=p:GetAttribute("Ride") if not uid then leans[p]=nil return end
        local ch=p.Character local root=ch and ch:FindFirstChild("HumanoidRootPart") local h=ch and ch:FindFirstChildOfClass("Humanoid")
        if not root or not h or h.Health<=0 then return end
        local frame,motor,meta,body=carOf(uid)
        if p==player and M.frame then frame=M.frame end
        if not frame then return end
        local armed=ch:FindFirstChildWhichIsA("Tool")~=nil
        local k=leans[p] or 0 k+=((armed and 1 or 0)-k)*min(1,dt*8) leans[p]=k
        local a,b=Ride.place(motor,meta,p:GetAttribute("RideSeat") or 1)
        local at=frame*a:Lerp(b,smooth(clamp(k,0,1)))
        if p==player then
            M.body=body
            root.CFrame=armed and C(at)*A(0,street.yaw or 0,0) or C(at)*frame.Rotation
            root.AssemblyLinearVelocity=mine and mine.speed() or V() root.AssemblyAngularVelocity=V()
            if not h.Sit then h.Sit=true end
        else root.CFrame=root.CFrame.Rotation+at end
    end
    -- before everything else of the frame: the camera looks from where one sits
    function M.tick(dt)
        local now=os.clock()
        mates=0 for _,p in ipairs(players:GetPlayers()) do if p:GetAttribute("Ride")==player.UserId then mates+=1 end end
        if mates>0 and not street.on then send(now) end
        if street.ride then
            local t=clock.now(now) t=t and t-Ride.DELAY
            M.frame=t and mine.at(t) or nil
            local a=flow.remote[street.ride.uid] if a then a.frame=M.frame end
            local built=false
            M.count=0
            for id,o in pairs(M.bodies) do
                if now-o.t>1.1 then drop(o) M.bodies[id]=nil
                else
                    if not o.obj and not o.burnt and not built and now>(M.buildAt or 0) and o.rank<=(LIMIT[G.quality or 2] or 15) then built=true M.buildAt=now+.05 build(o) end
                    if o.obj then
                        M.count+=1
                        local cf=o.track.at(t or 0)
                        if cf then if G.glide and not o.burnt and not o.hurt then G.glide(o.obj,cf) else if G.glideForget then G.glideForget(o.obj) end o.obj:PivotTo(cf) end end
                        dress(o,now)
                    end
                end
            end
            if now-heard>9 then heard=now if net then net:FireServer("leave") end end -- his device is silent: get out
        end
        for _,p in ipairs(players:GetPlayers()) do if p:GetAttribute("Ride") then seat(p,dt) end end
    end
    function M.mates() return mates end
    -- a bullet of mine: does it hit one of the bodies of his street?
    function M.shot(part,pos,harm,d,normal)
        if not street.ride then return false end
        for id,o in pairs(M.bodies) do
            if o.obj and part:IsDescendantOf(o.obj) then
                local cf=o.obj:GetPivot()
                if net then net:FireServer("hit",id,cf:PointToObjectSpace(pos),cf:VectorToObjectSpace(d),clamp(harm or 1,.05,12)) end
                if not o.burnt then G.carShot(o.obj,part,pos,o.guns,harm,d,normal) end
                return true
            end
        end
        return false
    end
    -- a blast of mine: the nearest body in reach
    function M.wave(origin,radius,force)
        if not street.ride then return end
        local best,bd,bo for id,o in pairs(M.bodies) do if o.obj and not o.burnt then local d=(o.obj:GetPivot().Position-origin).Magnitude if d<radius+5 and (not bd or d<bd) then best,bd,bo=id,d,o end end end
        if best and net then net:FireServer("blast",best,bo.obj:GetPivot():PointToObjectSpace(origin),min(radius,26),min(force,60)) end
        return best
    end
    -- the shots of somebody who rides along start at his window, not where the network has him
    function M.shift(uid,origin)
        local p=players:GetPlayerByUserId(uid) if not p or not p:GetAttribute("Ride") then return end
        local root=p.Character and p.Character:FindFirstChild("HumanoidRootPart")
        return root and root.Position+V(0,1.3,0)-origin
    end
    function M.leave() if street.ride and net then net:FireServer("leave") end end
    function M.drop() -- the driver, standing, sends everybody out
        for _,p in ipairs(players:GetPlayers()) do if p:GetAttribute("Ride")==player.UserId and net then net:FireServer("drop",p.UserId) end end
    end
    -- the engine of his car as one hears it from the seat: the speed is in the packets, the revs are worked out
    local ear
    function M.engine(dt,base)
        local a=street.ride and flow.remote[street.ride.uid] local m=a and Motors[a.kind] if not m then return end
        if not ear or ear.base~=base then ear=setmetatable({base=base,speed=0,rpm=.12,throttle=.2,shift=0,failed=false,gear=1},{__index=base}) end
        local pace=M.pace or 0
        ear.push=(ear.push or 0)+((pace-ear.speed)/max(dt,.004)-(ear.push or 0))*min(1,dt*3) ear.speed+=(pace-ear.speed)*min(1,dt*5)
        local g,low=1,0 for i,top in ipairs(m.gears or {60,110,160,210,260}) do g=i if ear.speed<top*.93 then break end low=top end
        local top=(m.gears or {60,110,160,210,260})[g]
        local want=clamp(.16+.8*(ear.speed-low*.45)/max(20,top-low*.45),.12,1)
        ear.rpm+=(want-ear.rpm)*min(1,dt*9) ear.throttle+=((ear.push>1.5 and 1 or ear.push<-6 and .05 or .4)-ear.throttle)*min(1,dt*6) ear.gear=g
        return m,ear
    end
    -- ---------- getting in: a prompt at the cars of others
    function M.doors(at)
        for uid,a in pairs(flow.remote) do
            local root=a.obj and a.obj.PrimaryPart
            if root then
                local pr=root:FindFirstChild("RideAlong")
                local slow=math.sqrt((a.vx or 0)^2+(a.vz or 0)^2)<16
                local on=at~=nil and slow and not a.boomed and (root.Position-at).Magnitude<30
                if on and not pr then
                    pr=Instance.new("ProximityPrompt") pr.Name="RideAlong" pr.Style=Enum.ProximityPromptStyle.Custom pr.ActionText="Сесть рядом" pr.HoldDuration=.35 pr.MaxActivationDistance=12 pr.RequiresLineOfSight=false
                    local q=players:GetPlayerByUserId(uid) pr.ObjectText=q and q.DisplayName or "Водитель"
                    pr.Triggered:Connect(function() if net then net:FireServer("ask",uid) end end)
                    pr.Parent=root
                end
                if pr and pr.Enabled~=on then pr.Enabled=on end
            end
        end
    end
    function M.on(op,a,b,d,e,f)
        if op=="say" then c.say(tostring(a),b)
        elseif op=="in" then M.start(a,b) c.say("ВЫ ПАССАЖИР: "..tostring(d),"ДОСТАНЬТЕ ОРУЖИЕ И СТРЕЛЯЙТЕ ИЗ ОКНА")
        elseif op=="out" then M.stop(a) if c.landed then c.landed() end if a=="dropped" then c.say("ВОДИТЕЛЬ ВЫСАДИЛ ВАС") end
        elseif op=="with" then c.say(tostring(b).." СЕЛ К ВАМ","ОН СТРЕЛЯЕТ, ВЫ ВЕДЁТЕ")
        elseif op=="gone" then c.say(tostring(b).." ВЫШЕЛ")
        elseif op=="ask" then if c.ask then c.ask(a,tostring(b),function(yes) net:FireServer("answer",a,yes) end) end
        elseif op=="hit" and type(a)=="number" then M.struck(a,b,d,e,f)
        elseif op=="blast" and type(a)=="number" then M.blasted(a,b,d,e,f)
        elseif op=="done" then c.arms.hitMark(3) end
    end
    task.spawn(function()
        net=c.store:WaitForChild("RideNet",60) stream=c.store:WaitForChild("RideStream",60)
        if net then net.OnClientEvent:Connect(function(...) M.on(...) end) end
        if stream then stream.OnClientEvent:Connect(function(b) M.heard(b,os.clock()) end) end
    end)
    return M
end
return Ride
