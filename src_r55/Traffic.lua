local Flow={HORN="108639267891162"}
local Roll=require(script.Parent:WaitForChild("Roll"))
-- R61: identity belongs to the logical car, not to the borrowed body or the frame rate.
local DRIVERS={
    calm={name="calm",speed=1,gap=0,headway=.45,passGap=48,patience=1.6,reaction="horn"},
    hurry={name="hurry",speed=1.07,gap=0,headway=.45,passGap=56,patience=1.1,reaction="leave"},
    careful={name="careful",speed=.88,gap=2,headway=.50,passGap=39,patience=3.0,reaction="freeze"},
    taxi={name="taxi",speed=.96,gap=1,headway=.48,passGap=44,patience=2.2,reaction="horn"},
}
local function unavailable(a)return a.driverState=="incapacitated"end
local function obstruction(a)return a.wreck or unavailable(a)end
local function isCab(style) return style==2 or style==15 end
function Flow.driver(id,style)
    if isCab(style) then return DRIVERS.taxi end
    return id%4==0 and DRIVERS.hurry or id%4==1 and DRIVERS.careful or DRIVERS.calm
end
function Flow.panicDuration(id) return 10+id%6 end
local C,A,V=CFrame.new,CFrame.Angles,Vector3.new
local M=Enum.Material
local pi=math.pi
local colors={0xE8D9C6,0x346085,0xB04036,0x718493,0xFFB520,0x273A45,0xCED5DC,0x303443,0x8B7463,0x7A1F2B,0x1F4B3A,0x9FB7C9,0x15171B,0xF2F3F1,0x5B6B4E}
-- style -> body; 8 is the bus and 9 the box lorry (built from parts), 10-14 the original cars added in R51
local STREET={[0]="corolla_t3","gourami_t3","taxi_t3","gclass_t3","sprinter_t3","corolla_t3","eurovan_t3","gourami_t3",[10]="lt80_t3",[11]="sw80_t3",[12]="urban_t3",[13]="lb85_t3",[14]="cq89_t3",
    -- R52: fifteen more bodies
    [15]="taxi90_t3",[16]="alamo_t3",[17]="carter_t3",[18]="illinois_t3",[19]="murphy_t3",[20]="kiri_t3",[21]="sialia_t3",[22]="trinity_t3",[23]="negot_t3",[24]="chapman_t3",[25]="ace_t3",
    [26]="ambul_t3",[27]="travel_t3",[28]="lct_t3",
    -- R88: the old cars of the yard UNCLE MO
    [37]="pico_t3",[38]="wagon71_t3",[39]="spirit_t3", -- R150
    [29]="puck_t3",[30]="kasten_t3",[31]="stamm_t3",[32]="lord_t3",[33]="treff_t3",[34]="funfer_t3",[35]="sek_t3",[36]="evo30_t3"}
-- order in which the street is filled: cabs often (it is New York), then as many different bodies as possible
local STYLES={0,30,2,33,38,28,31,15,4,34,37,16,29,2,22,11,27,3,32,14,15,21,39,35,20,26,17,2,6,25,23,36,19,2,18,30,13,15,24,31,12,10,1}
local LIGHT={0,2,12,17,15,22,20,10,25} -- weak phones: fewer different bodies, less memory
local LIVERY={[26]=0xF4F4F0,[28]=0xEDEDE8}
local LONG={[26]=1.6,[27]=1.4,[28]=2.6}
local FANCY={"civic_v3","e46_v3","challenger_v3","porsche911_v3","wraith_v3","gclass_v3","coupe_v3","iron_v3","saba_v3","phoenix_v3","asti_v3","tozzo_v3","kirir_v3","rod_v3","canyon_v3","zhiga_v3","sonder_v3","kaban_v3","maywald_v3","hai_v3","suprema_v3","roadster_t3"}
local function model(G,id,paint)
    local taxi=paint==0xFFB520
    if G.trafficModel3 and id~=8 and id~=9 and G.streetLevel()>=2 then
        -- Real street bodies: cabs, sedans, saloons, SUVs and vans; on High/Ultra now and then a sports car.
        local name=STREET[id] or "corolla_t3"
        if G.streetLevel()<=2 and not table.find(LIGHT,id) then name=STREET[LIGHT[id%#LIGHT+1]] end
        if LIVERY[id] then paint=LIVERY[id] end
        if taxi and name~="taxi90_t3" then name="taxi_t3" elseif not taxi and (name=="taxi_t3" or name=="taxi90_t3") then name="corolla_t3" end
        if not taxi and G.streetLevel()>=3 and math.random()<.12 then name=FANCY[math.random(#FANCY)] end
        local m=G.trafficModel3(name,taxi and 0xF2B30C or paint) or G.trafficModel3(taxi and "taxi_t3" or "corolla_t3",taxi and 0xF2B30C or paint)
        if m then return m end
    end
    if G.trafficModel and (G.streetLevel()>=3 and id~=8 and id~=9 or id~=4 and id~=6 and id~=8 and id~=9) then
        -- High and Ultra: full detail cars with detachable panels; Low and Medium: light rigid bodies.
        if G.streetLevel()>=3 then
            -- Seven different bodies on High/Ultra; the yellow cab is the classic NYC taxi.
            if taxi then
                local cab=G.trafficModel("taxi",0xF2B30C,.96)
                if cab then return cab end
            else
                local names={"civic_skin","gourami","m3_skin","challenger_skin","goblin","porsche911_skin","gourami","civic_skin","m3_skin"}
                local name=names[id%#names+1]
                local kitModel=G.trafficModel(name,paint,(name=="gourami" or name=="goblin") and .96 or 1)
                if kitModel then return kitModel end
            end
        end
        local kitModel=G.trafficModel(taxi and "taxi_lod" or "gourami_lod",taxi and 0xF2B30C or paint,.84)
        if kitModel then
            if taxi then
                -- The authorised rigid NYC cab has no roof board in its original low LOD.
                -- Reuse the game's existing TAXI sign, aligned to the measured .84-scale
                -- roof at y=4.02..4.112 across this footprint (no floating board).
                local sign=G.part(kitModel,C(0,4.45,.52),V(3.03,.86,1.13),0xF5DEA9,M.Neon,nil,nil,0)
                sign.Name="TaxiRoofSign"
                G.sign(sign,"TAXI",0x181B20,Enum.NormalId.Back,500)
            end
            return kitModel
        end
    end
    local car=G.root(nil,"Traffic")
    local van=not taxi and (id==4 or id==6)
    local sport=not taxi and not van and id%2==1
    local len=van and 8.04 or sport and 7.07 or 7.56
    local h=van and 5.55 or sport and 4.12 or 4.62
    local belt=van and 2.98 or sport and 2.39 or 2.63
    local function p(x,y,z,w,v,d,color,material,spin,shape)
        return G.part(car,C(x,y,z)*(spin or C()),V(w,v,d),color,material,shape,nil,material and 0 or .082)
    end
    local black,grey,glass=0x11151B,0x444854,0x182331
    local function band(a,b,c,d,co,ref)
        G.quad(car,a,b,c,d,co,M.SmoothPlastic,nil,ref or .084,.028)
    end
    local stations={{-len,2.77,belt-.63},{-len+.91,3.21,belt-.22},{-4.1,3.32,belt-.06},{.64,3.24,belt},{4.66,3.34,belt+.12},{len-.72,3.21,belt+.04},{len,2.91,belt-.19}}
    local old
    for j,k in ipairs(stations) do
        local z,w,y=k[1],k[2],k[3]
        local row={}
        for _,q in ipairs({1,-1}) do
            local a=V(q*(w-.24),.64,z)
            local b=V(q*w,y-.31,z)
            local c=V(q*(w-.31),y,z)
            row[q]={a,b,c}
            if old then
                band(old[q][1],old[q][2],b,a,paint)
                band(old[q][2],old[q][3],c,b,paint)
            end
        end
        if old then band(old[-1][3],old[1][3],row[1][3],row[-1][3],paint,.136) end
        if j==1 or j==#stations then
            band(row[-1][1],row[-1][3],row[1][3],row[1][1],paint)
            p(0,.71,z,2*w-.33,.34,.2,black)
        end
        old=row
    end
    local front=van and -2.91 or -2.04
    local rear=van and 5.99 or sport and 1.65 or 2.89
    local r=van and 2.69 or 2.36
    local back=van and 6.96 or 5.52
    band(V(-3,belt-.1,-4.41),V(3,belt-.1,-4.41),V(r,h,front),V(-r,h,front),glass,.27)
    band(V(-3,belt+.08,back),V(3,belt+.08,back),V(r,h,rear),V(-r,h,rear),glass,.26)
    p(0,h,(front+rear)/2,r*2,.141,rear-front+.1,paint)
    for _,q in ipairs({-1,1}) do
        local a,b,c,d=V(3*q,belt-.1,-4.41),V(r*q,h,front),V(r*q,h,rear),V(3*q,belt+.08,back)
        band(a,b,c,d,glass,.17)
        G.line(car,a,b,.149,paint)
        G.line(car,b,c,.139,paint)
        G.line(car,c,d,van and .44 or .26,paint)
        G.line(car,a:Lerp(d,.51),b:Lerp(c,.5),.17,black)
        G.line(car,a,d,.082,grey,M.Metal)
        p(q*3.23,belt+.24,-2.76,.76,.32,.49,black,nil,nil,Enum.PartType.Ball)
        p(q*2.08,belt-.93,-len-.093,1.26,.232,.22,0xFFEDCF,M.Neon)
        p(q*2.17,belt-.57,len+.08,1.34,.32,.19,0xFA212A,M.Neon)
        p(q*1.94,.72,len+.09,.27,.25,.25,grey,M.Metal,A(0,pi/2,0),Enum.PartType.Cylinder)
        for _,sgn in ipairs({1,-1}) do
            local z=sgn*4.52
            p(q*2.97,1.13,z,.92,2.27,2.27,black,nil,nil,Enum.PartType.Cylinder)
            p(q*3.45,1.13,z,.09,1.63,1.63,grey,M.Metal,nil,Enum.PartType.Cylinder)
            if G.quality>=2 then
                for k=0,4 do p(q*3.523,1.13,z,.081,.11,1.43,0x9D9EA2,M.Metal,A(k*pi/5,0,0)) end
                for k=-3,3 do
                    local a=k*.432
                    p(q*3.25,1.13+1.24*math.cos(a),z+1.24*math.sin(a),.21,.13,.56,paint,nil,A(a,0,0))
                end
            end
            p(q*3.51,1.13,z,.08,.54,.54,0x989DA2,M.Metal,nil,Enum.PartType.Cylinder)
        end
    end
    p(0,1.26,-len-.072,2.61,.62,.18,black)
    p(0,1.44,len+.071,1.62,.49,.18,0xE7E1D2)
    if G.quality>=3 then
        for i=-2,2 do p(0,1.26+i*.104,-len-.18,2.4,.03,.063,grey,M.Metal) end
        for _,q in ipairs({1,-1}) do
            p(q*3.25,1.97,-.45,.12,.08,.51,grey,M.Metal)
            p(q*3.19,.67,0,.19,.22,6.51,black)
            if van then p(q*2.17,h+.21,1,.15,.25,7,grey,M.Metal) end
            if sport then p(q*1.76,belt+.43,len-.54,.23,.7,.44,black) end
        end
        if sport then p(0,belt+.8,len-.54,5.75,.13,.69,black) end
    end
    if taxi then
        local sign=p(0,h+.5,.52,3.03,.86,1.13,0xF5DEA9,M.Neon)
        G.sign(sign,"TAXI",0x181B20,Enum.NormalId.Back,500)
        for _,q in ipairs({1,-1}) do p(3.21*q,1.71,0,.11,1.21,1.21,black,nil,nil,Enum.PartType.Cylinder) end
    end
    return car
end
function Flow.new(G,R,parent,net,userId,graph)
    -- R55: the horn of a street car that is held up (assets/horn.ogg; stays silent until the upload has its number)
    if Flow.HORN then
        G.honk=function(a)
            local p=a.obj and a.obj.PrimaryPart
            if not p then return end
            local q=p:FindFirstChild("Horn")
            if not q then q=Instance.new("Sound") q.Name="Horn" q.SoundId="rbxassetid://"..Flow.HORN q.Volume=.55 q.RollOffMinDistance=14 q.RollOffMaxDistance=260 q.Parent=p end
            q.PlaybackSpeed=.88+(a.id%7)*.04 q:Play()
        end
    end
    local old=setmetatable({},{__mode="k"}) -- bodies made for another quality of the picture
    local flow={quality=G.quality,time=0,cars={},pool={},remote={},enabled=true,send=0,looks=0}
    flow.lineAt=G.lineAt
    local roam,clear,looking,move
    local mendCar,seat,solid -- R81: a dented body made whole again; a parked car put where it has been pushed to
    -- R81: what a street car weighs is the weight of the body one sees (module Motors), not a number drawn for its driver
    local weight
    local function weigh(obj)
        if not weight then
            weight={}
            for _,m in ipairs(G.motors or {}) do if m.asset and m.mass and not weight[m.asset] then weight[m.asset]=m.mass end end
        end
        return weight[(string.gsub(obj:GetAttribute("Kit") or "","_[tv]3$",""))]
    end
    local function measure(obj) local rec=G.trafficSkins and G.trafficSkins[obj] return rec and rec.meta and rec.meta.dims end
    -- A bounded ring of very recent sound events; read only on the 10 Hz planning tick.
    local alerts,alertSerial={},0
    G.trafficAlert=function(at)
        if typeof(at)~="Vector3" then return end
        local last=alerts[#alerts]
        if last and flow.time-last.at<.75 and (last.x-at.X)^2+(last.z-at.Z)^2<55^2 then return end
        alertSerial+=1
        if #alerts==6 then table.remove(alerts,1) end
        alerts[#alerts+1]={x=at.X,z=at.Z,at=flow.time,id=alertSerial}
    end
    local function alarm(a)
        a.panicUntil=flow.time+Flow.panicDuration(a.id)
        a.freezeUntil=flow.time+2.7+a.id%3*.35
    end
    local function endCab(a)
        if a.taxi then
            if G.taxiCancel then G.taxiCancel(a.taxi.ticket) end
            a.taxi=nil
            a.taxiAt=flow.time+32+a.id%19
            if a.lanes then a.desired=a.lanes[2] end
        end
        if flow.activeTaxi==a then flow.activeTaxi=nil end
    end
function flow:driverUnavailable(a,actor)
if not a or a.kind==9 or not a.e or not a.obj or not actor or a.driverActor~=actor or unavailable(a)then return false end
a.driverState="incapacitated"a.driverSince=self.time
endCab(a)
a.goal=0 a.desired=a.lane a.shift=nil a.round=nil a.roundHold=nil a.blink=0
a.panicUntil=nil a.freezeUntil=nil a.sirenNear=nil a.stuck=0
if G.driverPool and G.driverPool.spill then G.driverPool:spill(a,a.quick)end
return true
end
-- R102: whoever sat in a car that blows up is out of it and runs
function flow:bail(a)
if not a or a.kind==9 or a.spilled or not a.obj or unavailable(a)or not G.driverPool then return end
if not a.driverActor then G.driverPool:attach(a,a.obj,flow)end
if a.driverActor then a.quick=true self:driverUnavailable(a,a.driverActor)a.quick=nil end
end
    local parked={}
    -- Static courtyard bays never move. Keep their original order, but omit inactive bays
    -- outside the search rectangle. Active cars must always be considered for pool return.
    local parkingBins,activeParking,parkingCandidates,parkingSeen={},{},{},{}
    local parkingCell=160
    local lastParkingVisits,parkingHits,parkingMisses=0,0,0
    local parkingRevision=0
    local cacheX1,cacheX2,cacheZ1,cacheZ2,cacheRevision
    local function addParkingCandidate(i)
        if not parkingSeen[i] then parkingSeen[i]=true parkingCandidates[#parkingCandidates+1]=i end
    end
    local function nearbyParking(x,z,radius)
        -- A corrupt/non-finite physics coordinate must not create an unbounded numeric cell loop.
        -- The old full scan remains a precise fallback outside all normal city coordinates.
        if x~=x or z~=z or math.abs(x)>1e8 or math.abs(z)>1e8 or radius~=radius or radius<0 or radius>1000 then
            cacheRevision=nil table.clear(parkingCandidates) table.clear(parkingSeen)
            for i=1,#parked do parkingCandidates[i]=i end return parkingCandidates,false
        end
        local x1,x2=math.floor((x-radius)/parkingCell),math.floor((x+radius)/parkingCell)
        local z1,z2=math.floor((z-radius)/parkingCell),math.floor((z+radius)/parkingCell)
        -- A normally moving driver stays within these cell boundaries for many 10Hz plans.
        -- Active revisions invalidate on every spawn/return; distance tests below still run on
        -- every plan, so a moving driver can never reuse an obsolete circle decision.
        if cacheRevision==parkingRevision and cacheX1==x1 and cacheX2==x2 and cacheZ1==z1 and cacheZ2==z2 then
            return parkingCandidates,true
        end
        cacheX1,cacheX2,cacheZ1,cacheZ2,cacheRevision=x1,x2,z1,z2,parkingRevision
        table.clear(parkingCandidates) table.clear(parkingSeen)
        for ix=x1,x2 do
            local column=parkingBins[ix]
            if column then for iz=z1,z2 do
                local bin=column[iz]
                if bin then for _,i in ipairs(bin) do addParkingCandidate(i) end end
            end end
        end
        for i in pairs(activeParking) do addParkingCandidate(i) end
        if #parkingCandidates>1 then table.sort(parkingCandidates) end -- preserve original pool/style/ray decisions
        return parkingCandidates,false
    end
    -- On foot you can pull the driver out of a slow or stopped car, or pick the lock of a parked one (R83)
    local function grab(obj)
        local root=obj.PrimaryPart
        if not root then return end
        local pr=root:FindFirstChild("Hijack")
        if pr then return pr end
        pr=Instance.new("ProximityPrompt")
        pr.Name="Hijack" pr.Style=Enum.ProximityPromptStyle.Custom pr.ActionText="Угнать" pr.ObjectText="Машина" pr.HoldDuration=.3 -- R143: .5 and 11 studs from the middle of the car: beside a long bonnet there was no button
        pr.MaxActivationDistance=14 pr.RequiresLineOfSight=false pr.Enabled=false
        pr.Triggered:Connect(function()
            for _,b in ipairs(flow.cars) do
                if b.obj==obj and b.cash then b.cash.hit=true return end
                if b.obj==obj and not b.wreck and math.abs(b.velocity)<30 and flow.onHijack then flow.onHijack(b,obj) return end
            end
            for i in pairs(activeParking) do
                local p=parked[i]
                if p.car==obj and flow.onPick then flow.onPick(p,obj) return end
            end
        end)
        pr.Parent=root
        return pr
    end
    local function offer(obj,on,action,name)
        local pr=obj.PrimaryPart and obj.PrimaryPart:FindFirstChild("Hijack") or on and grab(obj)
        if not pr then return end
        if on and pr.ActionText~=action then pr.ActionText=action pr.ObjectText=name end
        if pr.Enabled~=on then pr.Enabled=on end
    end
    -- the bay is empty for a while: its car has been stolen
    function flow:emptied(p)
        if not p.car then return end
        p.away=self.time+420
        p.hoot=nil
        if p.solid then p.solid=nil solid(p.car,false) end
        offer(p.car,false)
        G.shelve(p.car,parent)
        if p.body then p.body.gone=true p.body=nil if p.temp then R.space.clear(p.temp) p.temp=nil end mendCar(p.car,true) end
        if p.box then p.box.off=true end
        local key=p.car:GetAttribute("TrafficStyle") or 0
        if old[p.car] then old[p.car]=nil if G.raze then G.raze(p.car) else p.car:Destroy() end else local bin=self.pool[key] or {} self.pool[key]=bin bin[#bin+1]=p.car end
        p.car=nil p.jammed=nil if p.left then p.away=1e12 end
        for i in pairs(activeParking) do if parked[i]==p then activeParking[i]=nil end end
        parkingRevision+=1
    end
    -- R130: a stolen car that is left for another one stays where it was left, with its dents, until the player is far away
    function flow:leave(at,kit,paint,damage)
        local obj=G.trafficModel3 and G.trafficModel3(kit,paint) if not obj then return nil end
        obj:SetAttribute("TrafficStyle",0) obj:SetAttribute("Solid",true) solid(obj,false) obj:SetAttribute("TrafficPaint",paint)
        obj:PivotTo(C(at.x,(at.y or 0)+.055,at.z)*A(0,-at.yaw,0)) obj.Parent=parent
        local hurt=false for i=1,6 do if damage and (damage[i] or 0)>.1 then hurt=true end end
        if hurt and G.trafficCrush then G.trafficCrush(obj,damage) end
        local p={x=at.x,y=(at.y or 0)+.055,z=at.z,yaw=at.yaw,car=obj,away=1e12,left=true}
        parked[#parked+1]=p local i=#parked old[obj]=true activeParking[i]=true parkingRevision+=1
        local n=0 for k in pairs(activeParking) do if parked[k].left then n+=1 end end
        if n>3 then for k,q in ipairs(parked) do if q.left and q.car and q~=p then self:emptied(q) break end end end -- no more than three of them
        return p
    end
-- the parked car somebody saws at (module Arms): after a while its door is off the lock
function flow:sawn(obj,time)
for i in pairs(activeParking)do local p=parked[i]if p.car==obj then
p.saw=p.sawOf==obj and(p.saw or 0)+time or time p.sawOf=obj
return p.saw>=1.6 and p or nil,true,p.saw end end
end
    function flow:pickFor(obj) for i in pairs(activeParking) do if parked[i].car==obj and self.onPick then self.onPick(parked[i],obj) return true end end end
    -- where a parked car stands now (it may have been pushed)
    function flow:bay(p) local k=p.body return k and k.x or p.x,k and k.y or p.y or .08,k and k.z or p.z,k and k.yaw or p.yaw end
    -- the alarm of a car: horn and blinkers, twelve seconds
    function flow:hoot(p) p.hoot=self.time+12 p.hootAt=0 p.jammed=self.time+90 end
    local function hooting(p,time)
        if time<(p.hootAt or 0) then return end
        p.hootAt=time+.42 p.blink=not p.blink
        local over=time>p.hoot
        if over then p.blink=false p.hoot=nil end
        G.blinker(p.car,"Left",p.blink) G.blinker(p.car,"Right",p.blink)
        if p.blink and G.honk then G.honk({obj=p.car,id=3}) end
    end
    local function parking(v)
        -- parked cars use the same pool of finished bodies as the street
        local radius=150+G.quality*50 local range=radius^2
        local candidates,hit=nearbyParking(v.x,v.z,radius)
        if hit then parkingHits+=1 else parkingMisses+=1 end
        lastParkingVisits=#candidates
        local made,freed=0,0
        for _,i in ipairs(candidates) do
            local p=parked[i]
            local b=p.body
            local dist=(v.x-(b and b.x or p.x))^2+(v.z-(b and b.z or p.z))^2
            if dist<range and not p.car and made<1 and flow.time>(p.away or 0) and (flow.time<(flow.fill or 0) or dist>range*.8 or looking(flow,p,dist)==false) then
                local n,most=0,nil
                for style,bin in pairs(flow.pool) do
                    n+=#bin
                    if #bin>0 and style~=2 and (not most or #bin>#flow.pool[most]) then most=style end
                end
                if most and n>9 then
                    made+=1
                    p.car=table.remove(flow.pool[most])
                    activeParking[i]=true parkingRevision+=1
                    p.car:PivotTo(C(p.x,p.y or .08,p.z)*A(0,-p.yaw,0))
                    if G.trafficLamps and p.car:GetAttribute("Kit") then G.trafficLamps(p.car,false,false) end
                    G.fetch(p.car,parent)
                    if p.box then p.box.off=nil end
                end
            elseif p.car and dist>range*1.3 and freed<2 then -- R119: no more than two at a time, a car park passed at speed gave them all back at once
                freed+=1
                if p.solid then p.solid=nil solid(p.car,false) end
                G.shelve(p.car,parent)
                if b then b.gone=true p.body=nil if p.temp then R.space.clear(p.temp) p.temp=nil end mendCar(p.car,true) end
                if p.box then p.box.off=true end
                local key=p.car:GetAttribute("TrafficStyle") or 0
                if old[p.car] then old[p.car]=nil if G.raze then G.raze(p.car) else p.car:Destroy() end else local bin=flow.pool[key] or {} flow.pool[key]=bin bin[#bin+1]=p.car end
                p.car=nil activeParking[i]=nil parkingRevision+=1
            elseif p.car then -- somebody on foot cannot walk through it
                local near=flow.footMode==true and dist<90^2
                if near~=(p.solid==true) then p.solid=near or nil solid(p.car,near) end
                if p.hoot then hooting(p,flow.time) end
                offer(p.car,flow.footMode==true and dist<30^2 and not (p.jammed and flow.time<p.jammed) and not (p.body and (p.body.roll or p.body.guns and p.body.guns.burnt)),"Вскрыть замок","Закрытая машина")
end
        end
    end
    if R.space then
        for _,j in ipairs({-5,-3,-2,1,2,4}) do
            local x,z=R.origin-863+(j+.5)*13,874+(j%2==1 and 58 or -58)
            local yaw=j%2*pi
            parked[#parked+1]={x=x,z=z,yaw=yaw}
            if R.space.add(C(x,2,z)*A(0,yaw,0),V(6.4,4,15),M.Metal) then local o=R.space.last o.parked=true o.off=true parked[#parked].box=o end
        end
    end
    -- parked cars in the courtyard car parks (R49)
    for i,g in ipairs(R.greens or {}) do
        if R.greenUse(i)=="parking" then
            local w,d=g[3]-g[1],g[4]-g[2]
            local long=w>=d
            local L,Wd=long and w or d,long and d or w
            for k=0,math.floor((L-12)/12)-1 do
                for _,row in ipairs({-1,1}) do
                    if (k*5+row+i*3)%4==0 then
                        local a,b=-L/2+12+k*12,row*(Wd/2-10)
                        local x,z=(g[1]+g[3])/2+(long and a or b),(g[2]+g[4])/2+(long and b or a)
                        local yaw=(long and (row>0 and pi or 0) or (row>0 and -pi/2 or pi/2))
                        parked[#parked+1]={x=R.origin+x,z=z,yaw=yaw,y=.2}
                        -- R81: the box counts only while a car really stands there, and a car that is hit gives way (flow:nudge)
                        if R.space and R.space.add(C(R.origin+x,2,z)*A(0,-yaw,0),V(6.4,4,15),M.Metal) then local o=R.space.last o.parked=true o.off=true parked[#parked].box=o end
                    end
                end
            end
        end
    end
    for i,p in ipairs(parked) do
        local ix,iz=math.floor(p.x/parkingCell),math.floor(p.z/parkingCell)
        local column=parkingBins[ix] or {} parkingBins[ix]=column
        local bin=column[iz] or {} column[iz]=bin bin[#bin+1]=i
    end
    -- Test/profile hooks are read-only; validate the exact relevant sequence against the old full scan.
    function flow:bays() return parked end
    function flow:parkingVisits() return #parked,lastParkingVisits,parkingHits,parkingMisses end
    function flow:parkingIndexCheck(v,q)
        local radius=150+q*50 local range=radius^2
        local candidates=nearbyParking(v.x,v.z,radius)
        local expected,relevant,active={}, {},0
        for i,p in ipairs(parked) do
            assert((p.car~=nil)==(activeParking[i]==true),"parking active index mismatch")
            if p.car then active+=1 end
            if p.car or (v.x-p.x)^2+(v.z-p.z)^2<range then expected[#expected+1]=i end
        end
        local previous=0
        for _,i in ipairs(candidates) do
            assert(i>previous,"parking candidate order/duplicate") previous=i
            local p=parked[i]
            if p.car or (v.x-p.x)^2+(v.z-p.z)^2<range then relevant[#relevant+1]=i end
        end
        assert(#expected==#relevant,"parking candidate lost a relevant bay")
        for i,id in ipairs(expected) do assert(id==relevant[i],"parking relevant sequence changed") end
        return #parked,#candidates,active,#relevant
    end
    local seed=Random.new(94)
    local function add(kind,s,sign,offset,speed,street)
        local id=#flow.cars+1
        local style=STYLES[id%#STYLES+1] -- R58: no more hand-made buses and lorries
        local extra=LONG[style] or 0
        speed=speed*(extra>0 and .73 or 1)
table.insert(flow.cars,{id=id,style=style,driver=Flow.driver(id,style),driverState="alive",driverEpoch=1,taxiAt=7+id%23,cruise=speed,extra=extra,desired=offset,nextShift=0,blink=0,mass=extra>0 and 2900 or id%4==0 and 1920 or 1470,kind=kind,s=s,sign=sign,lane=offset,velocity=speed,street=street,cool=0,near=0})
    end
    -- ===== R60: every street car has a way to go. It drives to the end of its piece of road, chooses the next one at the
    -- junction (straight on, right or left), takes the right lane for it, signals, waits for a free junction and turns along a
    -- curve. Nobody vanishes at the end of a street any more. The road graph is that of the police (Chase.graph). =====
    local nodes=graph and graph.nodes or {}
    for _,n in ipairs(nodes) do
        n.arms,n.inside={},{}
        for _,e in ipairs(n.links) do
            e.count=e.count or {[1]=0,[-1]=0}
            if e.a==n then n.arms[#n.arms+1]={n=n,e=e,road=e.road,s=e.s0,out=1} end
            if e.b==n then n.arms[#n.arms+1]={n=n,e=e,road=e.road,s=e.s0+e.len,out=-1} end
        end
        for _,m in ipairs(n.arms) do
            local x,z,dx,dz,half=graph.at(m.road,m.s+m.out*(m.road.closed and 36 or 12))
            m.dx,m.dz,m.half=dx*m.out,dz*m.out,half
        end
        for _,m in ipairs(n.arms) do -- how far from the middle the road across reaches
            m.reach=0
            for _,o in ipairs(n.arms) do
                local c=math.abs(m.dx*o.dz-m.dz*o.dx)
                if c>.35 then m.reach=math.max(m.reach,o.half/c) end
            end
        end
    end
    local function lanesOf(road,id)
        if road.closed then return {8,19} end if road.fast then local L=road.lanes local i=1+(id or 0)%(#L-1) return {L[i],L[i+1]} end if road.path then return road.lanes or {5.4,9.6} end -- R176: on the highway a car keeps to two of the four lanes
        return road.seg[1].half>30 and {8,22} or {4.6,13}
    end
    local chance=Random.new(607)
    -- R130: a road of short straight pieces (the hills) gave one heading for eleven studs and then the next one: the cars turned
    -- in jerks. Here the heading and the slope go evenly from joint to joint.
    local function along(road,s)
        local seg=road.seg
        if not road.eased then road.eased=true
            for i,p in ipairs(seg) do local o=seg[i-1] or p local dx,dz=o.dx+p.dx,o.dz+p.dz local l=math.sqrt(dx*dx+dz*dz) p.jx,p.jz,p.jg=dx/l,dz/l,((o.g or 0)+(p.g or 0))*.5 end
        end
        s=math.clamp(s,0,road.len)
        local lo,hi=1,#seg
        while lo<hi do local m=math.floor((lo+hi+1)/2) if seg[m].s<=s then lo=m else hi=m-1 end end
        local p,q=seg[lo],seg[lo+1] local t=s-p.s local k=math.clamp(t/p.len,0,1)
        local dx,dz=p.jx+((q and q.jx or p.dx)-p.jx)*k,p.jz+((q and q.jz or p.dz)-p.jz)*k local l=math.sqrt(dx*dx+dz*dz)
        return p.x+p.dx*t,p.z+p.dz*t,dx/l,dz/l,(p.y or 0)+(p.g or 0)*t,p.jg+((q and q.jg or p.g or 0)-p.jg)*k
    end
    local function reachOut(a) return a.way and a.way>0 and not a.on and 7.5 or 4.5 end -- how far before and behind the crossing road the curve goes on; to the right it needs more room
    local function spot(road,s,offset) -- offset: to the right of the direction of growing s
        if road.closed then local x,_,z,yaw=R.sample(R.roads[3],s%road.len,offset) return x,z,yaw end
        if road.path then local x,z,dx,dz=along(road,s) return x-dz*offset,z+dx*offset,math.atan2(dx,-dz) end
        local x,z,dx,dz=graph.at(road,s)
        return x-dz*offset,z+dx*offset,math.atan2(dx,-dz)
    end
    local function ahead(a) local e=a.e if a.sign>0 then return e.s0+e.len-a.s end return a.s-e.s0 end -- studs to the middle of the junction
    local function settle(a) if a.pass then a.pass.n.inside[a]=nil a.pass=nil end a.exitLane=nil end
    local function choose(a,avoid)
        local e=a.e local n=a.sign>0 and e.b or e.a
        if a.road.fast then -- R176: round and round the island, past every junction
            for _,m in ipairs(n.arms) do if m.road==a.road and m.out==a.sign then
                for _,f in ipairs(n.arms) do if f.e==e and f.out==-a.sign then a.node,a.from,a.to,a.way,a.on=n,f,m,0,true return true end end
            end end
            return false
        end
        local from for _,m in ipairs(n.arms) do if m.e==e and m.out==-a.sign then from=m end end
        local list,sum={},0
        for _,m in ipairs(n.arms) do
            if m~=from and m~=avoid then
                local cos=-(from.dx*m.dx+from.dz*m.dz) local side=-(from.dx*m.dz-from.dz*m.dx) -- side>0: to the right
                local way=cos>.8 and 0 or side>0 and 1 or -1
                -- At the stop line only consider a legal turn from the lane the car is already in.
                -- This does not change the ordinary route selection.
                if avoid and (cos<-.8 or way~=0 and math.abs(a.lane-a.lanes[way>0 and 2 or 1])>1.3) then continue end
                local w=(way==0 and 3 or cos<-.8 and .02 or way>0 and 1.1 or .9)*math.exp(-1.2*m.e.count[m.out]*260/m.e.len)
                if (a.extra or 0)>1.9 and way~=0 then w*=.5 end
                if m.road.path and a.road~=m.road then w*=(a.extra>0 or m.road.spur or m.road.fast) and 0 or m.road.cars and .8 or .22 end -- R107: few go up the hills
                list[#list+1]={m,way,w} sum+=w
            end
        end
        if #list==0 then return false end
        local x=chance:NextNumber()*sum local best=list[1]
        for _,q in ipairs(list) do x-=q[3] if x<=0 then best=q break end end
        a.node,a.from,a.to,a.way=n,from,best[1],best[2]
        a.on=a.to.road==a.road and math.abs((a.to.s-from.s+a.road.len/2)%a.road.len-a.road.len/2)<1 and a.to.out==a.sign -- the same road goes on
        return true
    end
    local function onward(a) -- did not get into the lane for the turn: straight on then, like everybody does
        for _,m in ipairs(a.node.arms) do
            if m~=a.from and -(a.from.dx*m.dx+a.from.dz*m.dz)>.8 then
                a.to,a.way=m,0
                a.on=m.road==a.road and math.abs((m.s-a.from.s+a.road.len/2)%a.road.len-a.road.len/2)<1 and m.out==a.sign
                return
            end
        end
    end
    local function enter(a,e,sign,u)
        if a.e then a.e.count[a.sign]-=1 end
        a.e,a.sign,a.road=e,sign,e.road e.count[sign]+=1
        a.s=sign>0 and e.s0+u or e.s0+e.len-u
        a.lanes=lanesOf(e.road,a.id) a.kind=e.road.closed and 6 or 7
        a.exitLane=nil
        a.cruise=(e.road.closed and 53+a.id%4*5 or 39+a.id%6*3)*((a.extra or 0)>0 and .73 or 1)*(a.driver and a.driver.speed or 1)
        if e.road.fast then a.cruise=(88+a.id*7%5*9)*((a.extra or 0)>0 and .86 or 1)*(a.driver and .5+.5*a.driver.speed or 1) end
        choose(a)
    end
    -- the curve across the junction, from the lane the car is in to the lane it needs; ext more studs of the road behind it
    local function path(a)
        local f,t=a.from,a.to
        local i=math.abs(a.lane-a.lanes[1])<math.abs(a.lane-a.lanes[2]) and 1 or 2
        local lane=a.on and a.lane or a.exitLane or lanesOf(t.road)[a.way==0 and i or a.way>0 and 2 or 1]
        local din,out=f.reach+reachOut(a),t.reach+reachOut(a)
        local o={x={},z={},yaw={},s={},lane=lane,din=din,out=out}
        local function put(x,z,yaw) local k=#o.x o.s[k+1]=k>0 and o.s[k]+math.sqrt((x-o.x[k])^2+(z-o.z[k])^2) or 0 o.x[k+1],o.z[k+1],o.yaw[k+1]=x,z,yaw end
        if a.on then
            local all=din+out local n=math.ceil(all/6)
            for k=0,n do local x,z,yaw=spot(a.road,f.s+a.sign*(all*k/n-din),a.sign*lane) put(x,z,yaw+(a.sign<0 and pi or 0)) end
        else
            local x0,z0,y0=spot(a.road,f.s-a.sign*din,a.sign*a.lane) if a.sign<0 then y0+=pi end
            local x3,z3,y3=spot(t.road,t.s+t.out*out,t.out*lane) if t.out<0 then y3+=pi end
            local h=(a.way>0 and .47 or .39)*math.sqrt((x3-x0)^2+(z3-z0)^2)
            local x1,z1,x2,z2=x0+math.sin(y0)*h,z0-math.cos(y0)*h,x3-math.sin(y3)*h,z3+math.cos(y3)*h
            local last=y0
            for k=0,18 do
                local t_=k/18 local u=1-t_
                local b0,b1,b2,b3=u*u*u,3*u*u*t_,3*u*t_*t_,t_*t_*t_
                local dx=u*u*(x1-x0)+2*u*t_*(x2-x1)+t_*t_*(x3-x2) local dz=u*u*(z1-z0)+2*u*t_*(z2-z1)+t_*t_*(z3-z2)
                local yaw=math.atan2(dx,-dz) yaw=last+(yaw-last+pi)%(2*pi)-pi last=yaw
                put(b0*x0+b1*x1+b2*x2+b3*x3,b0*z0+b1*z1+b2*z2+b3*z3,yaw)
            end
        end
        o.len=o.s[#o.s] o.n=#o.x
        for k=1,6 do local x,z,yaw=spot(t.road,t.s+t.out*(out+k*6),t.out*lane) put(x,z,yaw+(t.out<0 and pi or 0)) end
        return o
    end
    -- along the piece, into the curve, out of it on to the next piece
    local function advance(a,d)
        if a.curve then
            a.u=math.max(0,a.u+d)
            if a.u>=a.curve.len then
                local c,t=a.curve,a.to
                a.curve=nil a.lane=c.lane a.desired=c.lane
                local over=a.u-c.len a.u=nil
                enter(a,t.e,t.out,c.out+over)
            end
            return
        end
        a.s+=d*a.sign
        local left=ahead(a)
        if a.on then if left<=0 then enter(a,a.to.e,a.to.out,-left) end
        elseif left<=a.from.reach+reachOut(a) then
            local c=path(a) a.curve=c a.u=math.min(c.len*.5,math.max(0,a.from.reach+reachOut(a)-left))
        end
    end
local function coastUnavailable(a,d)
if d<=0 then return end
if a.curve then
local left=math.max(0,a.curve.len-a.u-.01)
a.u+=math.min(left,d)
if d>=left then a.velocity=0 end
else
local left=math.max(0,ahead(a)-(a.on and .01 or a.from.reach+reachOut(a)+.01))
a.s+=math.min(left,d)*a.sign
if d>=left then a.velocity=0 end
end
end
    local function drop(a,e,sign,u) -- put a car (without a body) somewhere else
        endCab(a)
if G.driverPool then G.driverPool:release(a)end
a.driverState="alive"a.spilled=nil a.driverEpoch=(a.driverEpoch or 0)+1 a.driverSince=nil a.driverFrame=nil a.driverRetireAt=nil
        a.panicUntil=nil a.freezeUntil=nil a.sirenNear=nil a.lastAlert=alertSerial a.detourAt=nil
        settle(a) a.curve=nil a.u=nil a.round=nil a.blocked=nil a.waited=0 a.idle=0 a.held=nil a.spinYaw=nil a.slideOff=nil a.placed=nil a.bank=nil
        enter(a,e,sign,u)
        local i=chance:NextInteger(1,2) a.lane=a.lanes[i] a.desired=a.lane a.velocity=a.cruise*.7 a.goal=a.cruise a.refresh=0
    end
    for _,q in ipairs({1,-1}) do
        local ny=R.roads[3]
        for j=1,61 do add(6,(j-.43)*ny.len/61,q,19,53+j%4*5) end
    end
    for i,e in ipairs(R.links) do
        if e.len>300 then
            -- denser city streets: a car every ~300 studs, alternating directions
            local n=e.jail and 0 or e.coral or e.airport and 1 or e.airportApproach and 20 or math.max(1,math.floor(e.len/300)) -- few cars on the bridge and the island
            for k=1,n do
                local q=(k+i)%2==0 and 1 or -1
                -- lane centres between the kerbs (R49): inner and outer lane, never the pavement
                local lanes=e.curb>30 and {8,22} or {4.6,13}
                local at=(k-.36)*e.len/n
                if e.airportApproach then at=k<=18 and (k-.36)*5510/18 or k==19 and 6310 or 7700 end
                add(7,at,q,lanes[1+(k+i)%2],39+i%6*3,e)
                flow.cars[#flow.cars].lanes=lanes
            end
        end
    end
    for _,road in ipairs(graph.roads) do if road.path and road.cars then for k=1,road.cars do -- R154: the parkway
        add(7,(k-.5)*road.len/road.cars,k%2==0 and 1 or -1,lanesOf(road,#flow.cars+1)[1+math.floor(k/2)%2],47+k%5*4,{way=road,len=road.len}) flow.cars[#flow.cars].lanes=lanesOf(road,#flow.cars)
    end end end
    for _,a in ipairs(flow.cars) do -- from "somewhere on a road" to a piece of the graph
        local road,at
        if a.kind==6 then road,at=graph.roads[1],a.s%R.roads[3].len else road=a.street.way or graph.owner[a.street][1] at=a.s%a.street.len end
        for _,e in ipairs(road.pieces) do
            local u=at-e.s0 if road.closed then u%=road.len end
            if u>=0 and u<=e.len then enter(a,e,a.sign,a.sign>0 and u or e.len-u) break end
        end
    end
    for i=#flow.cars,1,-1 do if not flow.cars[i].e then table.remove(flow.cars,i) end end -- stubs beyond the last junction
    local function position(a)
        local k,q=a.kind,a.sign
        if a.curve then
            local c,u=a.curve,a.u
            local i=1 while i<#c.s-1 and c.s[i+1]<u do i+=1 end
            local t=math.clamp((u-c.s[i])/math.max(.01,c.s[i+1]-c.s[i]),0,1)
            a.x,a.z,a.yaw=c.x[i]+(c.x[i+1]-c.x[i])*t,c.z[i]+(c.z[i+1]-c.z[i])*t,c.yaw[i]+(c.yaw[i+1]-c.yaw[i])*t
            a.y,a.grade=0,0
            return
        end
        if a.e then
            local x,z,yaw=spot(a.road,a.s,q*a.lane)
            a.x,a.z,a.yaw,a.y,a.grade=x,z,yaw+(q<0 and pi or 0),0,0
            if x>R.origin+2850 and x<R.origin+4410 and math.abs(z-2600)<36 then -- on the bridge
                local y,g=R.viaduct(x) a.y=y a.grade=g*math.sin(a.yaw)
            elseif a.road.path then local _,_,_,_,y,g=along(a.road,a.s) a.y=y a.grade=g*q -- R107
            end
            return
        end
        if k==9 then
            local x,z,yaw=flow.lineAt(a.path,a.s)
            a.x,a.z,a.yaw=x+math.cos(yaw)*a.lane,z+math.sin(yaw)*a.lane,yaw
            a.y,a.grade=0,0
            if x>R.origin+2940 and R.land then local d,y=R.land.road(a.x-R.origin,a.z) if d and d<1 and y>0 then local _,far=R.land.road(a.x-R.origin+math.sin(yaw)*12,a.z-math.cos(yaw)*12) a.y=y a.grade=((far or y)-y)/12 end end -- R156: the race goes over the bridge of the bay
            return
        end
        if k==7 then
            local e=a.street
            local t=a.s%e.len
            a.x=e.a.x+e.dx*t-e.dz*q*a.lane
            a.z=e.a.z+e.dz*t+e.dx*q*a.lane
            a.y,a.grade,a.yaw=0,0,math.atan2(e.dx*q,-e.dz*q)
        elseif k<=3 or k==6 then
            local r=R.roads[k==6 and 3 or k==2 and 2 or 1]
            local n=k==3 and 3055 or r.len
            local x,y,z,yaw,grade=R.sample(r,a.s%n,q*a.lane)
            a.x,a.y,a.z,a.yaw,a.grade=x,y,z,yaw+(q<0 and pi or 0),q*grade
        else
            local t=(a.s%1920)
            if k==4 then
                a.x,a.z,a.yaw=-960+480*a.street+q*a.lane,1920-t,q<0 and pi or 0
            else
                a.x,a.z,a.yaw=t-960,480*a.street+q*a.lane,q*pi*.5
            end
            a.y,a.grade=0,0
        end
    end
    -- R52: bodies are solid and can be hit by bullets only while the player walks near them. Forty moving meshes per car in
    -- the collision world cost several milliseconds each time a car entered the street, for nothing while driving.
    function solid(obj,on)
        if (obj:GetAttribute("Solid")==true)==on then return end
        obj:SetAttribute("Solid",on)
        for _,p in ipairs(obj:GetDescendants()) do
            if p:IsA("BasePart") then
                local body=p.Transparency<.5 and not string.find(p.Name,"Driver")
                p.CanQuery=on and (body or p:GetAttribute("Glass")==true)
                p.CanCollide=on and body and not p:GetAttribute("Glass")
            end
        end
    end
    -- Struck traffic cars keep their dents while visible; pooled models are straightened before reuse.
    local dents={}
    function mendCar(obj,damaged)
        local rec=dents[obj]
        if rec and rec.dented then
            local skin=G.trafficBones and G.trafficBones[obj]
            if skin then for _,b in ipairs(skin.bones) do b.bone.Transform=CFrame.new() end end
            if G.trafficReset then G.trafficReset(obj) end
            local pivot=obj:GetPivot()
            for p,cf in pairs(rec.rest) do if p.Parent then p.CFrame=pivot*cf end end
        end
        dents[obj]=nil
        if damaged then G.mendTraffic(obj) end
        G.glideForget(obj)
    end
    local function crumple(a,v,D)
        local obj=a.obj
        if not obj then return end
        local rec=dents[obj]
        local pivot=obj:GetPivot()
        if not rec then
            rec={dmg={0,0,0,0,0,0},rest={}}
            if not (G.trafficSkins and G.trafficSkins[obj]) then for _,p in ipairs(obj:GetDescendants()) do
                if p:IsA("BasePart") and p~=obj.PrimaryPart then rec.rest[p]=pivot:Inverse()*p.CFrame end
            end end
            dents[obj]=rec
        end
        local u,w=math.sin(a.yaw),math.cos(a.yaw)
        local ox,oz=v.x-a.x,v.z-a.z
        local x,z=ox*w+oz*u,ox*u-oz*w -- to the right of the car, ahead of it
        local side=math.abs(z)<=math.abs(x)*1.7
        local touch=a.struck.at
        if touch then -- R119: the place where the two bodies met, and which face it was
            ox,oz=touch.cx-a.x,touch.cz-a.z
            local right,ahead=-(touch.nx*w+touch.nz*u),-(touch.nx*u-touch.nz*w)
            side=math.abs(right)>math.abs(ahead)
            x,z=ox*w+oz*u,ox*u-oz*w
            if side then x=(right<0 and -1 or 1)*math.max(1,math.abs(x)) else z=(ahead<0 and -1 or 1)*math.max(1,math.abs(z)) end
        end
        -- R119: the blow this car has got, by its own weight; before, it had the figure of the driven car, and a heavy car hardly
        -- marked what it ran into
        local power=a.struck.own or math.clamp(a.struck.power or .5,0,1.4)*120
        local amount=math.clamp(power/84,.15,1)
        local d=rec.dmg
        if not side then local k=z>0 and "cutF" or "cutR" a[k]=math.max(a[k] or 0,D.depth(power,z>0 and 2.75 or 2.1)*(G.streetMore and G.streetMore(power,z>0) or 1)*(1-.45*math.min(1,math.abs(x)/3.4))) end
        local function add(i,k) d[i]=math.min(1,math.max(d[i],amount*k)) end
        if not side then
            local i=z>0 and 1 or 5
            local bias=math.clamp(.5+x/6,0,1)
            add(i,1-bias*.6) add(i+1,.4+bias*.6)
        else add(x<0 and 3 or 4,1) end
        -- R119: f>0 is the nose (Dynamics). The sign was turned round here: a car hit from behind lost its bonnet, its boot stayed whole
        if G.trafficCrush and G.trafficCrush(obj,d,{power=power,x=math.clamp(x/3.4,-1,1),
            f=not side and (z>0 and 1 or -1) or math.clamp(z/8,-.56,.56),side=side,kind="traffic",vel=Vector3.new(math.sin(a.yaw),0,-math.cos(a.yaw))*(a.velocity or 0)}) then
            rec.dented=true
            G.wreckTraffic(obj,d,Vector3.new(math.sin(a.yaw),0,-math.cos(a.yaw))*a.velocity*.5,amount,Vector3.new((v.x+a.x)/2,a.y+2.2,(v.z+a.z)/2))
            return
        end
        local skin=G.trafficBones and G.trafficBones[obj]
        if skin then
            for _,b in ipairs(skin.bones) do
                local r=b.rest/skin.scale
                local to=Vector3.new(D.shape({damage=d},r.X,r.Y,r.Z))
                local s=(to-r)*skin.scale
                if s.Magnitude>2 then s=s.Unit*2 end
                b.bone.Transform=CFrame.new(s)
            end
            rec.dented=true
            G.wreckTraffic(obj,d,Vector3.new(math.sin(a.yaw),0,-math.cos(a.yaw))*a.velocity*.5,amount,Vector3.new((v.x+a.x)/2,a.y+2.2,(v.z+a.z)/2))
            return
        end
        for p,cf in pairs(rec.rest) do
            if p.Parent then
                local c=cf.Position
                local to=Vector3.new(D.shape({damage=d},c.X,c.Y,c.Z))
                local s=to-c
                if s.Magnitude>1.8 then s=s.Unit*1.8 end
                p.CFrame=pivot*CFrame.new(s)*cf
            end
        end
        rec.dented=true
        G.wreckTraffic(obj,d,Vector3.new(math.sin(a.yaw),0,-math.cos(a.yaw))*a.velocity*.5,amount,Vector3.new((v.x+a.x)/2,a.y+2.2,(v.z+a.z)/2))
    end
    -- Is the place of this car in the picture? In front of the camera and not behind a building.
    local sight=RaycastParams.new() sight.FilterType=Enum.RaycastFilterType.Exclude
    function looking(self,a,dist)
        if a.lookAt and self.time<a.lookAt then return a.looked end
        local cam=G.eye and G.eye() or workspace.CurrentCamera
        local q=cam.CFrame:PointToObjectSpace(V(a.x,2.5,a.z))
        local yes=q.Z<9
        if yes and dist>24^2 then
            local view=cam.ViewportSize
            local h=math.tan(math.rad(cam.FieldOfView/2)) local w=h*(view.Y>0 and view.X/view.Y or 1.8)
            -- Be conservative near the camera edge: a car must not pop into the peripheral picture.
            if dist<425^2 then w=math.max(w,1.25) end
            yes=q.Z<0 and math.abs(q.X)<-q.Z*w*1.08+11
            if yes then
                if self.looks>=8 then return nil end -- no more than eight rays a frame; until then: not known
                self.looks+=1
                local ch=game:GetService("Players").LocalPlayer ch=ch and ch.Character
                sight.FilterDescendantsInstances=ch and {parent,ch} or {parent}
                local from=cam.CFrame.Position local d=V(a.x,4.5,a.z)-from
                local hit=workspace:Raycast(from,d*(1-9/math.max(10,d.Magnitude)),sight)
                yes=not (hit and hit.Instance.Anchored and hit.Instance.Transparency<.5 and hit.Instance.Size.Magnitude>24)
            end
        end
        a.looked=yes a.lookAt=self.time+.12+(a.id or 0)%5*.02
        return yes
    end
    -- to another street, out of sight
    function move(self,a,v,seen,far)
        local edges=graph.edges local ride=far and self.ride
        for _=1,far and 26 or 14 do
            local e=edges[chance:NextInteger(1,#edges)] local sign=chance:NextInteger(0,1)*2-1 local near
            if ride and chance:NextNumber()<.9 then -- R176: whoever drives on the highway finds the next cars on the highway, ahead of him; if he dawdles, those of his direction come from behind
                sign=chance:NextNumber()<.62 and ride.dir or -ride.dir
                local way=(sign==ride.dir and math.abs(v.speed or 0)<80 and -1 or 1)*ride.dir
                local s=(ride.s+way*chance:NextNumber(math.max(seen*1.1,690),far))%ride.road.len
                for _,p in ipairs(ride.road.pieces) do if s>=p.s0 and s<p.s0+p.len then e=p near=sign>0 and s-p.s0 or p.s0+p.len-s break end end
                if near and (near<20 or near>e.len-20) then near=nil end
            end
            if near or chance:NextNumber()<e.len/900*math.exp(-1.2*e.count[sign]*260/e.len) then
                local u=near or chance:NextNumber(70,e.len-90)
                local x,z=spot(e.road,sign>0 and e.s0+u or e.s0+e.len-u,0)
                local d=(x-v.x)^2+(z-v.z)^2
                if d>(seen*1.06)^2 and d<(far or 1900)^2 then
                    local free=true
                    for _,b in ipairs(self.cars) do if b~=a and b.x and (b.x-x)^2+(b.z-z)^2<48^2 then free=false break end end
                    if free then drop(a,e,sign,u) position(a) a.lookAt=nil a.hidden=nil return true end
                end
            end
        end
        a.hidden=self.time+1.5
        return false
    end
    local function detach(a)
        if a.kind==9 then return end
        endCab(a)
if G.driverPool then G.driverPool:release(a)end
a.driverFrame=nil
if unavailable(a)then a.desired=a.lane a.goal=0 end
        local damaged=a.guns~=nil or a.obj and dents[a.obj]~=nil a.flat=nil
        a.hits=nil a.struck=nil a.spin=nil a.lastVel=nil a.wreckUntil=nil
        a.wreck=nil a.spinYaw=nil a.free=nil a.slideOff=nil a.lean=nil a.guns=nil a.brakeLit=nil a.placed=nil a.roll=nil a.bank=nil
        a.cutF=nil a.cutR=nil a.dims=nil
        local lamps=a.obj and G.trafficSkins and G.trafficSkins[a.obj] if lamps then lamps.over=nil end
        if a.obj then
            G.shelve(a.obj,parent) -- first out of sight, then straightened
            mendCar(a.obj,damaged)
            if a.spilled and G.trafficDoor then G.trafficDoor(a.obj,"L",0) G.trafficDoor(a.obj,"R",0) end
            if a.solid then solid(a.solid,false) a.solid=nil end
            local key=a.obj:GetAttribute("TrafficStyle") or a.style
            if old[a.obj] then old[a.obj]=nil if G.raze then G.raze(a.obj) else a.obj:Destroy() end
            else local bin=flow.pool[key] or {} flow.pool[key]=bin bin[#bin+1]=a.obj end
            a.obj=nil
        end
    end
local function retireDriver(self,a,v,dist,seen)
if self.test or self.preview or not unavailable(a)or self.time<(a.driverRetireAt or 0)
or self.time<(a.driverSince or 0)+(dist<190^2 and 150 or 24) or a.velocity>=1 then return false end
if a.free and((a.free.vx or 0)^2+(a.free.vz or 0)^2>=1 or math.abs(a.free.w or 0)>=.12)then return false end
a.driverRetireAt=self.time+1
if dist<=math.max(425,seen*1.12)^2 then
if a.looked==false then a.lookAt=nil end
if looking(self,a,dist)~=false then return false end
end
if move(self,a,v,seen)then detach(a)return true end
a.hidden=nil
return false
end
    local generated,generation=0,0
    local function limit() return 16+G.streetLevel()*7 end
    local quality=G.quality
    local want={}
local pilotClaim,builderThread
local pilotX,pilotZ
    local function make(style,id)
        generated=generated+1
        if style==40 then -- R74: the cash truck (module Convoy); one body, it does not count as a street car
            generated-=1
            local obj=G.truck and G.truck("cash",flow.cashPaint or 0x27463F,flow.cashLines) if not obj then return nil end
            obj:SetAttribute("TrafficStyle",40) obj:SetAttribute("Solid",true) solid(obj,false) obj:SetAttribute("TrafficPaint",flow.cashPaint or 0x27463F)
            for _,sign in ipairs({-1,1}) do local led=G.part(obj,C(sign*3.1,2.6,9.9),V(.5,.2,.12),0xFF9F37,M.Neon,nil,1) led.Name=sign==1 and "Right" or "Left" G.blinker(obj,led.Name,false) end
            return obj
        end
        local paint=style==8 and 0xF1F1E9 or style==9 and 0xA6B4BE or LIVERY[style] or colors[(style==2 or style==15) and 5 or id%4==0 and #colors-id%7 or id%#colors+1]
local obj
if quality==1 and style==2 and builderThread and coroutine.running()==builderThread and pilotClaim~=generation then
local kit=G.kit3 and G.kit3("taxi_t3")
if kit and kit.meta.sourceOptics then
local optics,windows=false,false
for _,e in ipairs(kit.body)do
optics=optics or e.sourceOpticMap==true windows=windows or e.sourceWindowMap==true
end
if optics and windows then
local epoch=generation
pilotClaim=epoch
local ok,m=pcall(G.trafficModel3,"taxi_t3",0xF2B30C)
if ok and m then
obj=m obj:SetAttribute("NYDLowTaxiPilot",true)
elseif pilotClaim==epoch then pilotClaim=nil end
end
end
end
if not obj then obj=model(G,style,paint)end
        obj:SetAttribute("TrafficStyle",style)
        obj:SetAttribute("Solid",true) solid(obj,false)
        obj:SetAttribute("TrafficPaint",paint)
        local meta=G.V3 and G.V3[obj:GetAttribute("Kit") or ""]
        for _,sign in ipairs({-1,1}) do
            local at=meta and C(sign*meta.dims.width*.4,meta.dims.height*.36,meta.dims.rear-.25) or C(sign*2.59,1.93,7.61+(style==8 and 9.7 or style==9 and 4.5 or 0))
            local led=G.part(obj,at,V(.42,.14,.12),0xFF9F37,M.Neon,nil,1)
            led.Name=sign==1 and "Right" or "Left" G.blinker(obj,led.Name,false)
        end
        return obj
    end
    -- R52: street cars are put together in the background, a couple of milliseconds a frame, and wait in the pool. Building
    -- one in the frame where it was needed cost up to 16 ms: a visible hitch at speed.
    task.spawn(function()
        local me=coroutine.running()
builderThread=me
        local t=os.clock()
        G.slice=function() if coroutine.running()==me and os.clock()-t>.002 then task.wait() t=os.clock() end end
        local serial=0
        while true do
            task.wait(.1) t=os.clock()
            if G.kit3 and G.trafficReady and G.trafficReady() and generated<limit() and quality==G.quality then
                serial+=1
                local style=table.remove(want,1) or STYLES[serial%#STYLES+1]
                local q,epoch=quality,generation
                local ok,obj=pcall(make,style,serial*4+style)
                if ok and obj then
                    -- An old in-flight build owns the old generation's count. A quality reset
                    -- already cleared that count, including Q→other→Q while this coroutine yielded.
                    if epoch~=generation or q~=quality or q~=G.quality then
                        obj:Destroy()
                        if epoch==generation then generated=math.max(0,generated-1) end
                    else local bin=flow.pool[style] or {} flow.pool[style]=bin bin[#bin+1]=obj end
                else
                    if epoch==generation then generated=math.max(0,generated-1) end
                    if not flow.warned then flow.warned=true warn("[NYD] street car builder:",obj) end
                end
            end
        end
    end)
    local function show(a,urgent)
        if a.obj then return true end
        if not urgent and flow.spent>=2 then return false end -- at most two cars enter the street in one frame
        flow.spent+=1
local choosePilot=quality==1 and pilotClaim==generation
local taxiDistance=math.huge
if choosePilot and a.style==2 and a.x and pilotX then taxiDistance=(a.x-pilotX)^2+(a.z-pilotZ)^2 end
local pilotRange=(215+109)*(.7+.15*(G.range or 3))
local function take(list,prefer)
if not list then return nil end
if not choosePilot then return table.remove(list)end
if prefer then
for i=#list,1,-1 do if list[i]:GetAttribute("NYDLowTaxiPilot")then return table.remove(list,i)end end
end
for i=#list,1,-1 do if not list[i]:GetAttribute("NYDLowTaxiPilot")then return table.remove(list,i)end end
end
local obj=take(flow.pool[a.style],taxiDistance<pilotRange^2)
        if not obj and a.style==40 then obj=make(40,a.id) if not obj then return false end end
        if not obj then
            if #want<6 then want[#want+1]=a.style end
            -- Never leave a car invisible: borrow any spare body rather than skipping it.
for key,list in pairs(flow.pool)do if#list>0 and key~=40 then obj=take(list,false)if obj then break end end end
            if not obj then flow.short=true end -- not enough bodies: the street is shown less far
        end
        -- Retaining visible far bodies cannot grow the ordinary mesh pool beyond its budget.
        if not obj and urgent and generated<limit() then obj=make(a.style,a.id) end
        if not obj then return false end
        a.obj=obj
        a.dims=measure(obj)
        if not a.cash and a.kind~=9 then a.mass=weigh(obj) or a.mass end
        G.fetch(obj,parent)
a.driverVisualObj=obj a.driverVisualFlow=flow
        grab(obj)
        return true
    end
    -- Plan in lane space at 10 Hz. Rendering distance never gates the right of way.
    local empty={}
    local function crossing(c,d,from) -- do two ways over the junction touch? the part the other one has left behind does not count
        for i=1,c.n+1 do for j=1,d.n+1 do
            if d.s[j]>=from and (c.x[i]-d.x[j])^2+(c.z[i]-d.z[j])^2<7.2^2 then return true end
        end end
        return false
    end
    function clear(flow,a,c,near,v,stop)
        local n=a.node
        if n.signal then
            local phase=(os.clock()+(G.skew or 0)+n.signal.phase+(math.abs(math.sin(a.yaw))>.7 and 0 or 12))%24
            if phase>=(a.way==0 and 9.6 or 9) then a.why=1 return false end
        end
        if a.way<0 and stop>22 then a.why=2 return false end -- turning left one decides at the line
        for b in pairs(n.inside) do
            local p=b.pass
            if b~=a and p and not (p.e==a.e and p.sign==a.sign and math.abs(p.lane-a.lane)<3) then
                local gone=b.curve and b.u-8-b.extra or b.e==p.e and p.sign==b.sign and p.c.din-ahead(b)-8-b.extra or b.e.len-ahead(b)+p.c.din-8-b.extra
                if crossing(c,p.c,gone) then a.whom=b a.why=3 return false end
            end
        end
        -- room behind the junction
        local x,z,yaw=c.x[c.n],c.z[c.n],c.yaw[c.n]
        local dx,dz=math.sin(yaw),-math.cos(yaw)
        for _,b in ipairs(near) do
            if b~=a and math.abs(b.velocity)<9 then -- do not grant a route into a permanently blocked exit
                local u,w=b.x-x,b.z-z
                local along=u*dx+w*dz
                if along>-7 and along<20+a.extra+(b.extra or 0) and math.abs(w*dx-u*dz)<5 then a.why=4 a.jam=(a.jam or 0)+.1 a.exitBlock=b return false end
            end
        end
        -- the player comes through: let him
        if not flow.preview and not flow.footMode and math.abs(v.speed)>9 and (a.waitedAt or 0)<4 and (v.x-n.x)^2+(v.z-n.z)^2<150^2 then
            local ux,uz=math.sin(v.yaw)*v.speed,-math.cos(v.yaw)*v.speed
            local bx,bz=v.x-a.x,v.z-a.z
            if not (math.cos(v.yaw-a.yaw)>.8 and bx*math.sin(a.yaw)-bz*math.cos(a.yaw)<6) then
                for t=0,2.2,.2 do for i=1,c.n,2 do if (c.x[i]-v.x-ux*t)^2+(c.z[i]-v.z-uz*t)^2<8.5^2 then a.waitedAt=(a.waitedAt or 0)+.1 a.why=5 return false end end end
            end
        end
        a.waitedAt=0 a.jam=0
        return true
    end
    local mine={kind=0,extra=0,mass=1500,lane=0,own=true}
    -- somebody on the carriageway in front of the car: stop before him
    local function person(a,x,z,dx,dz,target)
        local c=a.curve
        if c then -- turning: only who stands on the curve itself, not the people on the pavement it swings past
            if (x-a.x)^2+(z-a.z)^2>60^2 then return target,false end
            for i=2,#c.x do
                local d=c.s[i]-a.u
                if d>2 and (c.x[i]-x)^2+(c.z[i]-z)^2<4.7^2 then return math.min(target,math.sqrt(math.max(0,d-12-a.extra)*50)),d<34 end
            end
            return target,false
        end
        x-=a.x z-=a.z
        local along=x*dx+z*dz
        if along>1 and along<70 and math.abs(z*dx-x*dz)<4.8 then return math.min(target,math.sqrt(math.max(0,along-13-a.extra)*66)),along<34+a.extra end
        return target,false
    end
    -- Only one reserved taxi/passenger at a time, on a straight street with room before BOTH junctions.
    -- The car remains on a.e: a lateral offset and a braking target, never a teleport or a new route.
    local function cabPlan(a,v,target,free,blocked,panicking,yielding,left)
        local cab=a.taxi
        if cab then
            if not a.obj or not a.e or a.e~=cab.edge or a.curve or a.free or a.wreck or a.round or not cab.ticket.valid then
                endCab(a) return target
            end
            if cab.untilTime then
                if flow.time<cab.untilTime then return 0 end
                endCab(a)
                return target
            end
            if panicking or yielding or blocked or flow.time>cab.deadline then endCab(a) return target end
            local remaining=(cab.s-a.s)*a.sign
            if remaining< -2 then endCab(a) return target end
            a.desired=cab.lane
            if remaining<2 and a.velocity<1.6 and math.abs(a.lane-cab.lane)<.8 then
                -- Four to eight seconds measured from a real stop, not the approach.
                cab.untilTime=flow.time+4+a.id%5
                cab.stoppedAt=flow.time
                if G.taxiBoard then G.taxiBoard(cab.ticket,V(a.x+math.cos(a.yaw)*1.6,.32,a.z+math.sin(a.yaw)*1.6)) end
                return 0
            end
            return math.min(target,math.sqrt(math.max(0,remaining-.15)*48))
        end
        if flow.activeTaxi or a.driver.name~="taxi" or not a.obj or not isCab(a.obj:GetAttribute("TrafficStyle"))
            or flow.preview or flow.closed or flow.test or not flow.enabled or not G.taxiReserve or flow.time<(a.taxiAt or 0)
            or not a.e or a.road.closed or a.curve or a.pass or a.round or a.wreck or a.free or a.extra>0
            or panicking or yielding or blocked or left<180 or a.e.len-left<80 or math.abs(v.speed)>95 then return target end
        -- Get into the ordinary outer lane well ahead, using the same clearance as a normal lane change.
        local outer=a.lanes[2]
        if math.abs(a.lane-outer)>.5 then
            if free and flow.time>a.nextShift and flow.time>a.blink and left>220 then
                a.desired=outer a.nextShift=flow.time+5 a.blink=flow.time+2.2
            end
            return target
        end
        a.taxiAt=flow.time+3 -- do not search the crowd ten times a second
        local half=a.road.seg[1].half
        local lane=math.max(outer,half-3.85)
        -- Leave distance for the indicator and the entire lateral manoeuvre before braking to zero.
        -- At low speed the lane integrator deliberately stops steering a stationary car.
        local d=math.max(38,a.velocity*a.velocity/48+16,a.velocity*.8+(lane-outer)/.4+16)
        if left-d<math.max(76,a.from.reach+45) then return target end
        local s=a.s+a.sign*d
        local x,z=spot(a.road,s,a.sign*(half+4.0))
        local tx,tz=spot(a.road,s,a.sign*(lane+2.9))
        -- Search a short continuous stretch of pavement ahead rather than an arbitrary fixed point.
        local span=math.min(45,left-math.max(76,a.from.reach+45)-d)
        local axis=V(math.sin(a.yaw),0,-math.cos(a.yaw))
        local ticket=G.taxiReserve(V(x,.32,z),V(tx,.32,tz),axis,span)
        if not ticket then return target end
        local extra=math.clamp(ticket.offset or 0,0,span)
        d+=extra s+=a.sign*extra
        a.taxi={edge=a.e,s=s,lane=lane,ticket=ticket,deadline=flow.time+8}
        flow.activeTaxi=a
        a.desired=lane a.blink=flow.time+2.2
        return math.min(target,math.sqrt(d*48))
    end
    -- A parked player can stop a turn within its last seven studs. Do not bend the
    -- existing last points sharply or drive through that player: use two already
    -- authored continuation samples in the legal adjacent outgoing lane, if clear.
    local function tailLane(a,near,D)
        local c,t=a.curve,a.to
        if not D or not D.meet or a.velocity>=1 or a.wreck or a.free or a.spinYaw or not a.node
            or c.n+2>#c.s or t.e.len<c.out+42 then return false end
        if a.pass and (a.pass.n~=a.node or a.pass.e~=a.e or a.pass.sign~=a.sign) then return false end
        local blocker=false
        for _,b in ipairs(near) do if b.own and math.abs(b.velocity)<3 then
            for i=2,#c.x do if c.s[i]-a.u>5 and (c.x[i]-b.x)^2+(c.z[i]-b.z)^2<6.6^2 then blocker=true break end end
        end end
        if not blocker then return false end
        local L=lanesOf(t.road) local lane=math.abs(c.lane-L[1])<math.abs(c.lane-L[2]) and L[2] or L[1]
        if math.abs(lane-c.lane)<3 then return false end
        local finish=c.s[c.n+2] local span=finish-a.u
        if span<12 or span>22 then return false end
        local yaw=c.yaw[c.n] local rx,rz=math.cos(yaw)*(lane-c.lane),math.sin(yaw)*(lane-c.lane)
        local p={x={},z={},yaw={},s={},lane=lane,din=c.din,out=c.out+12,moved=true,tail=true}
        local function put(x,z,w,u)
            local k=#p.x
            p.x[k+1],p.z[k+1],p.yaw[k+1],p.s[k+1]=x,z,w,u or p.s[k]+math.sqrt((x-p.x[k])^2+(z-p.z[k])^2)
        end
        local start=1
        while start<#c.s-1 and c.s[start+1]<a.u do start+=1 end
        for i=1,start do if c.s[i]<a.u-.00001 then put(c.x[i],c.z[i],c.yaw[i],c.s[i]) end end
        -- Preserve the exact interpolated pose and progress; no position/yaw jump at assignment.
        put(a.x,a.z,a.yaw,a.u) local first=#p.x
        for i=start,#c.s-1 do
            local lo,hi=math.max(a.u,c.s[i]),c.s[i+1]
            local count=math.ceil((hi-lo)/.8)
            for k=1,count do
                local u=lo+(hi-lo)*k/count local f=(u-c.s[i])/math.max(.0001,c.s[i+1]-c.s[i])
                local h=math.clamp((u-a.u)/span,0,1) h=h*h*(3-2*h)
                local x,z,w
                if i>=c.n then
                    x,z,w=spot(t.road,t.s+t.out*(c.out+6*(i-c.n+f)),t.out*(c.lane+(lane-c.lane)*h))
                    if t.out<0 then w+=pi end
                else x,z,w=c.x[i]+(c.x[i+1]-c.x[i])*f+rx*h,c.z[i]+(c.z[i+1]-c.z[i])*f+rz*h,c.yaw[i] end
                put(x,z,w)
            end
            if i==c.n+1 then p.n=#p.x p.len=p.s[p.n] end
        end
        if not p.n or not p.len then return false end
        for i=first+1,#p.x do
            local k=math.min(i+1,#p.x) local w=math.atan2(p.x[k]-p.x[i-1],-(p.z[k]-p.z[i-1]))
            p.yaw[i]=p.yaw[i-1]+(w-p.yaw[i-1]+pi)%(2*pi)-pi
        end
        -- Check the actual road union (including the T-junction) and four vehicle
        -- corners, not merely a destination point that could be across the curb.
        local function road(x,z)
            for _,e in ipairs(R.cells[math.floor(x/160)*1000+math.floor(z/160)] or empty) do
                local x0,z0=x-e.a.x,z-e.a.z local u=math.clamp(x0*e.dx+z0*e.dz,0,e.len)
                if (x0-u*e.dx)^2+(z0-u*e.dz)^2<((e.curb or e.w)-.2)^2 then return true end
            end
            return false
        end
        local others={}
        for _,b in ipairs(near) do if b~=a then
            local speed=math.abs(b.velocity or 0)
            if (b.x-a.x)^2+(b.z-a.z)^2<(55+speed*2.4)^2 then
                -- D.meet's first body has the standard car dimensions. A nearby
                -- long vehicle at an arbitrary yaw is not a gap we can certify.
                if (b.extra or 0)>0 then return false end
                others[#others+1]=b
            end
        end end
        local wide,long=3.4+(a.extra>0 and .5 or 0),7.7+a.extra
        local probe={y=0}
        for i=first,#p.x do
            if p.s[i]>p.len+9 then break end
            local x,z,w=p.x[i],p.z[i],p.yaw[i] local dx,dz=math.sin(w),-math.cos(w)
            if not road(x,z) then return false end
            for j=-1,1,2 do for k=-1,1,2 do
                if not road(x+j*wide*math.cos(w)+k*long*dx,z+j*wide*math.sin(w)+k*long*dz) then return false end
            end end
            probe.x,probe.z,probe.yaw=x,z,w
            for _,b in ipairs(others) do
                local speed=b.velocity or 0 local pose={x=b.x,z=b.z,y=b.y or 0,yaw=b.yaw}
                probe.extra=a.extra+.5
                -- Actual oriented-body collision plus continuous relative sweeps: fast
                -- traffic or reversing cars cannot pass between horizon sample points.
                if D.meet(pose,probe) then return false end
                if math.abs(speed)>1 then
                    local dx,dz=math.sin(b.yaw)*speed*.6,-math.cos(b.yaw)*speed*.6
                    for _=1,4 do
                        pose.x+=dx pose.z+=dz
                        if D.meet(pose,probe,-dx,-dz) then return false end
                    end
                end
            end
        end
        -- The new continuation must not invalidate another vehicle's active right of
        -- way. Check only our future portion against each actual remaining reservation.
        local n=a.node
        for b in pairs(n.inside) do
            local pass=b.pass
            if b~=a and pass then
                local gone=b.curve and b.u-8-b.extra or b.e==pass.e and pass.sign==b.sign and pass.c.din-ahead(b)-8-b.extra or b.e.len-ahead(b)+pass.c.din-8-b.extra
                local d=pass.c
                for i=first,p.n+1 do for j=1,d.n+1 do
                    if d.s[j]>=gone and (p.x[i]-d.x[j])^2+(p.z[i]-d.z[j])^2<7.2^2 then return false end
                end end
            end
        end
        a.curve=p
        if a.pass then a.pass.c=p a.pass.out=p.out
        else a.pass={n=n,e=a.e,sign=a.sign,lane=a.lane,c=p,out=p.out} end
        n.inside[a]=true
        return true
    end
    -- A certified tail is curved away from the original parked player's straight
    -- tangent. Recheck the player's actual current body against the remaining
    -- authored continuation, so a clear turn is not stopped by that old tangent.
    -- Never waive the ordinary limiter for a moving player or any real overlap.
    local function tailPlayerGap(a,v,D)
        local c=a.curve
        if not c or not c.tail or not D or not D.meet then return nil,false end
        local pose={x=v.x,z=v.z,y=v.y or 0,yaw=v.yaw}
        local probe={x=a.x,z=a.z,y=0,yaw=a.yaw,extra=a.extra+.5}
        if D.meet(pose,probe) then return 0,true end
        for i=2,#c.x do
            if c.s[i]>c.len+9 then break end
            if c.s[i]>=a.u then
                probe.x,probe.z,probe.yaw=c.x[i],c.z[i],c.yaw[i]
                if D.meet(pose,probe) then return c.s[i]-a.u,true end
            end
        end
        return nil,true
    end
    -- An obstruction detour is not a permanent reservation of the neighbouring
    -- lane. Revalidate its real desired corridor while it is in progress; hold
    -- the lateral movement if another body enters, then resume normally when clear.
    local function roundBlocked(a,near,D,block)
        if not a.round or a.curve or a.free or a.wreck or not D or not D.trafficCorridor then return false end
        local delta=a.desired-a.lane
        if math.abs(delta)<.05 then return false end
        local side=delta>0 and 1 or -1
        local s,c=math.sin(a.yaw),math.cos(a.yaw) local horizon=.2
        local ax,az=s*a.velocity*horizon,-c*a.velocity*horizon
        local lx,lz=c*delta,s*delta
        for _,b in ipairs(near) do if b~=a and b.x and b.yaw then
            local speed=b.velocity or 0 local x,z=b.x-a.x,b.z-a.z
            local reach=math.abs(delta)+36+(math.abs(speed)+math.abs(a.velocity))*horizon+(a.extra or 0)+(b.extra or 0)
            if x*x+z*z<reach*reach then
                local bs,bc=math.sin(b.yaw),math.cos(b.yaw)
                local bx,bz=bs*speed*horizon,-bc*speed*horizon
                if b.free then bx,bz=(b.free.vx or 0)*horizon,(b.free.vz or 0)*horizon
                elseif b.e==a.e and b.sign==a.sign and b.desired and b.lane then
                    local shift=math.clamp(b.desired-b.lane,-8*horizon,8*horizon)
                    bx+=bc*shift bz+=bs*shift
                end
                -- The actual stationary current-lane obstruction is what this
                -- existing round maneuver is leaving; keep its established slow
                -- pull-out logic when the chosen lane really clears its envelope.
                local lat=x*c+z*s local toward=lat*side local future=(lat+bx*c+bz*s)*side
                local leaving=block and block.actor==b and math.abs(speed)<3 and x*s-z*c>0
                    and math.abs(lat)<3.4+(b.extra and b.extra>0 and .5 or 0)
                    and math.abs(a.desired-block.lat)>block.span+.6
                if not leaving and math.max(toward,future)>.15 and D.trafficCorridor(a,b,lx,lz,ax,az,bx,bz,.4) then return true end
            end
        end end
        return false
    end
    local function crossingRound(a)
        return a.round and a.lanes and (a.desired<0 or a.lane<a.lanes[1]-.1)
    end
    local function plan(flow,v,D)
        for i=#alerts,1,-1 do if flow.time-alerts[i].at>1.5 then table.remove(alerts,i) end end
        local near={}
        -- The Q4 visible retention band extends beyond 800 studs. A rendered car
        -- must not fall out of following/reservations while its neighbour is still visible.
        -- Expand only to the actual attached envelope plus ordinary following reach/margin,
        -- or a newly drawable outer band; never scan all distant traffic after a teleport.
        local radius=800
        local q=G.quality or 2
        local seen=(215+q*109)*(.7+.15*math.clamp(G.range or 3,1,5))*(G.slim or 1)
        local cap=seen*1.12+16
        if cap+150>radius then
            local spawn=seen*math.clamp(flow.reach or 1,.62,1)+16
            if spawn>800 then radius=math.min(cap+150,spawn+150) end
            local cap2=cap*cap
            for _,a in ipairs(flow.cars) do if a.obj and a.kind~=9 and a.x then
                local d=(v.x-a.x)^2+(v.z-a.z)^2
                if d<=cap2 and d>(radius-150)^2 then radius=math.min(cap+150,math.sqrt(d)+150) end
            end end
        end
        flow.planRadius=radius
        local radius2=radius*radius
        for _,a in ipairs(flow.cars) do
            a.emergencyBrake=nil a.roundHold=nil
if unavailable(a)then
a.goal=0
if a.x and not(a.hidden and flow.time<a.hidden)and(v.x-a.x)^2+(v.z-a.z)^2<radius2 then near[#near+1]=a end
elseif a.hidden and flow.time<a.hidden then if a.taxi then endCab(a)end a.goal=a.cruise settle(a)
            elseif a.x and (v.x-a.x)^2+(v.z-a.z)^2<radius2 then
                near[#near+1]=a
            else if a.taxi then endCab(a) end a.goal=a.think and a.think(a) or a.cruise*.62 settle(a) end -- far away nobody waits at lights: the slower pace keeps the streets here as full as there
        end
        -- what else stands or drives in the street: police cars, a road block, the player's parked car (kind 0)
        for _,b in ipairs(flow.things or empty) do near[#near+1]=b end for _,b in ipairs(flow.convoy or empty) do near[#near+1]=b end
        do -- the player's own car: parked, stopped or standing across the lane it is an obstacle like any other
            local m=flow.footMode and flow.realCar or v
            if not flow.preview and (flow.footMode or math.abs(m.speed)<14) and m.x then
                mine.x,mine.z,mine.yaw,mine.velocity,mine.wreck=m.x,m.z,m.yaw,m.speed or 0,math.abs(m.speed or 0)<3
                near[#near+1]=mine
            end
        end
        local walker=flow.footMode and v or nil
        for _,n in ipairs(nodes) do for b in pairs(n.inside) do
            local p=b.pass
            if not p or p.n~=n or b.wreck or b.free or not b.curve and b.e~=p.e and b.e.len-ahead(b)>p.out+10+b.extra then n.inside[b]=nil if p and p.n==n then b.pass=nil end end
        end end
        for _,a in ipairs(near) do
            if a.kind==0 then continue end
            if a.kind==9 then a.goal=a.think(a) continue end
if unavailable(a)then
a.goal=0 a.idle=a.velocity<1 and(a.idle or 0)+.1 or 0
if a.velocity<.01 and a.pass and not a.curve and a.e==a.pass.e and a.sign==a.pass.sign
and ahead(a)>(a.pass.c.din or 0)+12+a.extra then settle(a)end
continue
end
            local dx,dz=math.sin(a.yaw),-math.cos(a.yaw)
            local driver=a.driver or DRIVERS.calm
            if not a.wreck and not a.free then
                for _,ev in ipairs(alerts) do
                    if ev.id>(a.lastAlert or 0) and (a.x-ev.x)^2+(a.z-ev.z)^2<145^2 then
                        a.lastAlert=ev.id alarm(a)
                    end
                end
            end
            local panicking=flow.time<(a.panicUntil or 0)
            local target=a.cruise*(panicking and driver.reaction=="leave" and 1.10 or 1)
            local follow=150
            local free,voluntaryFree=true,true
            local block,wide
            local rearClear=true
            local lead=1e3 -- what the moving cars ahead allow
            local emergency -- only an imminent physical approach
            local oppositeLimit -- active detour currently occupying an opposing lane
            local crossing=crossingRound(a)
            local other
            if a.lanes then other=math.abs(a.lane-a.lanes[1])<math.abs(a.lane-a.lanes[2]) and a.lanes[2] or a.lanes[1]
            else other=a.lane>14 and 8 or 20 end
            local left=a.curve and 0 or ahead(a)
            local voluntary=not a.curve and not a.pass and left>150 and (driver.name=="hurry" or driver.name=="calm" or driver.name=="taxi")
            local bend=a.way~=0 and (a.way>0 and 19 or 27) or a.on and 1e3 or 34
            if a.curve then target=math.min(target,bend)
                local c=a.curve
                if (a.stuck or 0)>2.5 and not c.moved and a.to and c.len-a.u>7 then -- the player's car stands where the curve ends: out of it into the lane beside
                    a.stuck=0
                    local L=lanesOf(a.to.road) local lane=math.abs(c.lane-L[1])<math.abs(c.lane-L[2]) and L[2] or L[1]
                    local e=c.yaw[c.n] local rx,rz=math.cos(e)*(lane-c.lane),math.sin(e)*(lane-c.lane)
                    local ok=true
                    for _,b in ipairs(near) do if b~=a and (b.x-c.x[c.n]-rx)^2+(b.z-c.z[c.n]-rz)^2<15^2 and not b.own then ok=false break end end
                    if ok then
                        c.moved=true c.lane=lane
                        for i=2,#c.x do
                            local k=math.clamp((c.s[i]-a.u)/(c.len-a.u),0,1) k=k*k*(3-2*k)
                            c.x[i]+=rx*k c.z[i]+=rz*k
                        end
                        for i=2,#c.x-1 do if c.s[i]>a.u then local w=math.atan2(c.x[i+1]-c.x[i],-(c.z[i+1]-c.z[i])) c.yaw[i]=c.yaw[i-1]+(w-c.yaw[i-1]+pi)%(2*pi)-pi end end
                    end
                elseif (a.stuck or 0)>2.5 and not c.moved and a.to and c.len-a.u<=7 then
                    a.stuck=0 tailLane(a,near,D)
                end
            elseif left<230 and not a.road.fast then
                local n,f=a.node,a.from
                if not a.on then target=math.min(target,math.sqrt(bend*bend+56*math.max(0,left-f.reach-reachOut(a)))) end
                if a.pass and a.pass.n~=n then settle(a) end
                if a.way~=0 and not a.pass and left<f.reach+34 and math.abs(a.lane-a.lanes[a.way>0 and 2 or 1])>4.2 then onward(a) end
                if not a.pass then
                    local stop=left-f.reach-(n.signal and 18.5 or 13)-(a.extra or 0)
                    if stop<a.velocity*a.velocity/76+14 then
                        local c=path(a)
                        local ok=stop<-9 or clear(flow,a,c,near,v,stop)
                        -- R60 eventually let a car enter a junction despite a parked player at its exit.
                        -- That could strand it on the last metres of the turn and hold the whole junction.
                        -- Try the other EXIT lane before entering, but only through path/clear and only
                        -- if the parked vehicle is not on any part of the alternative curve.
                        if not ok and a.why==4 and not a.on and not a.exitLane and (a.jam or 0)>.6 then
                            local b=a.exitBlock
                            if b and b.kind==0 then
                                local L=lanesOf(a.to.road)
                                a.exitLane=math.abs(c.lane-L[1])<math.abs(c.lane-L[2]) and L[2] or L[1]
                                local alt=path(a)
                                local safe=true
                                for i=1,alt.n do
                                    if (alt.x[i]-b.x)^2+(alt.z[i]-b.z)^2<(8+a.extra)^2 then safe=false break end
                                end
                                if safe and clear(flow,a,alt,near,v,stop) then c=alt ok=true else a.exitLane=nil end
                            end
                        end
                        -- If even that exit is blocked, take a different legal turn instead of filling the junction.
                        -- A red light by itself is never a reason to change route. A failed trial restores the old choice.
                        if not ok and (a.why==4 or a.why==3) and (a.idle or 0)>12 and flow.time>(a.detourAt or 0) then
                            a.detourAt=flow.time+1.6
                            local to,way,on,why=a.to,a.way,a.on,a.why
                            if choose(a,to) then
                                local alt=path(a)
                                if clear(flow,a,alt,near,v,stop) then c=alt ok=true
                                else a.to,a.way,a.on,a.why=to,way,on,why end
                            end
                        end
                        if ok then
                            a.pass={n=n,e=a.e,sign=a.sign,lane=a.lane,c=c,out=c.out} n.inside[a]=true a.held=nil
                        end
                    end
                    if not a.pass then target=math.min(target,math.sqrt(math.max(0,stop)*62)) end
                end
                -- the lane for the turn, in good time
                if a.way~=0 and not a.round and left>f.reach+30 then
                    local lane=a.lanes[a.way>0 and 2 or 1]
                    if a.desired~=lane and math.abs(a.lane-lane)>.5 then a.shift=lane end
                end
            end
            for _,b in ipairs(near) do
                if a~=b then
                    local x,z=b.x-a.x,b.z-a.z
                    local along=x*dx+z*dz
                    local lateral=z*dx-x*dz
                    if a.curve then
                        -- in the curve: whoever stands on the way ahead
                        if x*x+z*z<62^2 then
                            local c,wide_=a.curve,b.kind==0 and 6.6 or 5
                            for i=2,#c.x do
                                local d=c.s[i]-a.u
                                if d>5 and (c.x[i]-b.x)^2+(c.z[i]-b.z)^2<wide_*wide_ then
                                    if b.own and a.velocity<1 then a.stuck=(a.stuck or 0)+.1 end
                                    local room=d-(b.kind==0 and 10.6 or 15.8)-a.extra-b.extra-driver.gap
                                    if room<follow then follow=room target=math.min(target,math.max(0,math.max(0,b.velocity*math.cos(c.yaw[i]-b.yaw))+(room-a.velocity*.35)*.77)) end
                                    break
                                end
                            end
                        end
                        continue
                    end
                    if math.abs(along)<48 and math.abs(lateral-(other-a.lane))<8 then free=false end
                    -- Reserve the target lane against another car's already signalled move, not just
                    -- its current position. plan updates in order, so two neighbours cannot select
                    -- the same gap on the same tick.
                    if b.e==a.e and b.sign==a.sign and b.desired and math.abs(along)<48 and math.abs(b.desired-other)<3.5 then free=false end
                    -- A voluntary move has a longer rear check than an obstruction avoidance move.
                    if along<0 then
                        if driver.reaction=="freeze" and math.abs(lateral)<7 and along>-math.max(32,(b.velocity or 0)*1.25) then rearClear=false end
                        if voluntary and math.abs(lateral-(other-a.lane))<8 and along>-math.max(48,(b.velocity or 0)*1.6) then voluntaryFree=false end
                    end
                    local span=b.kind==0 and 3.6+3.4*math.abs(math.cos(a.yaw-b.yaw))+8*math.abs(math.sin(a.yaw-b.yaw)) or 7
if obstruction(b)and along>0 and along<70 and math.abs(lateral)<span then
                        a.blocked=flow.time
                        if not block or along<block.along then wide=wide or {} block=wide block.along,block.lat,block.span,block.own,block.actor=along,lateral+a.lane,span,b.own,b end
                    end
if along>0 and along<129 and math.abs(lateral)<span and(math.cos(a.yaw-b.yaw)>.86 or obstruction(b)or b.kind~=0 and along<44 and math.abs(lateral)<5.4 and(b.curve or b.pass))then
                        -- The ordinary headway brake can be too late when a queue has just stopped.
                        -- Preserve regular following; only a genuinely closing parallel lane uses
                        -- the existing stronger brake rate, based on remaining stopping distance.
                        if b.kind~=0 and a.e and b.e==a.e and b.sign==a.sign and not b.curve and not a.free and not b.free
                            and math.abs(lateral)<6.4 and math.cos(a.yaw-b.yaw)>.94 and a.velocity>b.velocity+3 then
                            local available=along-19-a.extra-b.extra+b.velocity*b.velocity/132-a.velocity*.1
                            local safe=math.sqrt(math.max(0,84*available))
                            if safe<a.velocity-.5 then emergency=math.min(emergency or safe,safe) end
                        end
                        local room=along-(b.kind==0 and (b.wreck and 25 or 19) or 19)-a.extra-b.extra-driver.gap
                        if room<follow then
                            follow=room
                            target=math.min(target,math.max(0,b.velocity+(room-a.velocity*driver.headway)*.77))
                            if b.kind~=0 then lead=math.min(lead,target) end
                        end
                    end
                    -- An opposing ordinary lane does not follow other opposing traffic.
                    -- Exception: an active detour is physically crossing/occupying this
                    -- very lane. Both vehicles must leave enough shared brake distance,
                    -- not drive through a temporarily stopped car at opposite heading.
if b.kind~=0 and a.e and b.e==a.e and b.sign~=a.sign and not b.curve and not a.free and not b.free and not obstruction(a)and not obstruction(b)
                        and along>0 and along<129 and (crossing or crossingRound(b)) and D and D.trafficCorridor then
                        local rel=math.cos(a.yaw-b.yaw)
                        if rel<-.86 and D.trafficCorridor(a,b,0,0,dx*along,dz*along,0,0,.4) then
                            local speed,other=math.max(0,a.velocity),math.max(0,-b.velocity*rel)
                            local available=along-19-a.extra-b.extra-other*other/84-(speed+other)*.1
                            local safe=math.sqrt(math.max(0,84*available))
                            oppositeLimit=math.min(oppositeLimit or safe,safe) lead=math.min(lead,safe)
                            if safe<speed-.5 then emergency=math.min(emergency or safe,safe) end
                        end
                    end
                end
            end
            if not flow.preview then
                local x,z=v.x-a.x,v.z-a.z
                local gap=x*dx+z*dz
                local tailClear=false
                if a.curve and a.curve.tail and not flow.footMode and x*x+z*z<100^2 then
                    local hit,checked=tailPlayerGap(a,v,D)
                    if hit then target=math.min(target,math.sqrt(math.max(0,84*(hit-5-a.velocity*.1))))
                    elseif checked and math.abs(v.speed)<.5 then tailClear=true end
                end
                if not tailClear and math.abs(x*dz-z*dx)<6.7 and gap>15 and gap<85 and math.cos(v.yaw-a.yaw)>.64 then
                    target=math.min(target,math.max(0,v.speed+.6*(gap-27-a.extra)))
                end
            end
            -- R55: a siren: pull over to the right and let it by; nobody drives into a junction in front of it
            local yield,sirenNear=false,false
            for _,k in ipairs(flow.sirens or empty) do
                local c=k.v
                local x,z=c.x-a.x,c.z-a.z
                local along,lateral=x*dx+z*dz,z*dx-x*dz
                local rel=math.cos(a.yaw-c.yaw)
                if x*x+z*z<115^2 and math.abs(c.speed)>20 then sirenNear=true end
                if rel>.7 and along>-165 and along<14 and math.abs(lateral)<24 and c.speed>a.velocity+4 or rel<-.7 and along>0 and along<150 and math.abs(lateral)<30 and c.speed>30 then yield=true
                elseif math.abs(rel)<.6 and along>16 and along<80 and math.abs(lateral)<170 and c.speed>30 then
                    local across=c.speed*(-math.cos(c.yaw)*dx-math.sin(c.yaw)*dz)
                    if across*lateral<0 then target=math.min(target,math.sqrt(math.max(0,along-30-a.extra)*70)) end
                end
            end
            if sirenNear and not a.sirenNear and not a.wreck and not a.free then alarm(a) end
            a.sirenNear=sirenNear
            panicking=flow.time<(a.panicUntil or 0)
            if yield then
                local outer=a.lanes and a.lanes[2] or 20
                if a.lane<outer-2 and free then
                    if a.desired~=outer then a.desired=outer a.blink=flow.time+1.64 a.nextShift=flow.time+5 end
                    target=math.min(target,34)
                else target=math.min(target,a.lane<outer-2 and 26 or 11) end
            end
            -- people first
            local held=false
            if walker then target,held=person(a,walker.x,walker.z,dx,dz,target) end
            for _,q in ipairs(G.people or empty) do target=person(a,q.X,q.Z,dx,dz,target) end
            -- waiting behind something that does not move: a way round it, if need be over the empty other side of the street
            if (block or held) and a.velocity<3 then a.waited=(a.waited or 0)+.1 elseif not block then a.waited=0 end
            if panicking and not yield and not a.curve and not a.pass and left>math.max(90,a.from.reach+40) and a.e.len-left>75 and not a.round and not a.wreck and not a.free and not a.taxi then
                if driver.reaction=="freeze" then
                    if rearClear and flow.time<(a.freezeUntil or 0) then target=0 else target=math.min(target,a.cruise*.8) end
                elseif driver.reaction=="horn" and (a.panicHonk or 0)<(a.panicUntil or 0) and a.obj and (v.x-a.x)^2+(v.z-a.z)^2<120^2
                    and G.honk and flow.time>(flow.honkAt or 0) then
                    a.panicHonk=a.panicUntil flow.honkAt=flow.time+1.1 a.honkAt=flow.time+6 G.honk(a)
                end
            end
            if (a.waited or 0)>driver.patience and (held or block and block.own) and flow.time>(a.honkAt or 0) and G.honk and flow.time>(flow.honkAt or 0) and (v.x-a.x)^2+(v.z-a.z)^2<90^2 then
                a.honkAt=flow.time+5+(a.id%5) flow.honkAt=flow.time+1.1 G.honk(a)
            end
            if a.round then
                if not block and flow.time>a.round then
                    local lane=a.lanes and a.lanes[a.way==0 and 1+a.id%2 or a.way>0 and 2 or 1] or 19
                    if a.lanes and a.lane<a.lanes[1]-.1 then
                        -- Keep the existing slow, revalidated lateral return until the
                        -- body is out of the opposing corridor, even when it must wait.
                        if a.desired~=lane then a.desired=lane a.blink=flow.time+2.2 end
                        a.round=flow.time+.8 target=math.min(target,26)
                    else a.round=nil a.desired=lane a.blink=flow.time+2.2 end
                else target=math.min(target,26) if block then a.round=flow.time+1.6 end end
            elseif block and (a.waited or 0)>2 and a.lanes and not a.curve then
                for _,lane in ipairs(a.road.fast and a.lanes or {a.lanes[2],a.lanes[1],-a.lanes[1]-1,-a.lanes[2]}) do
                    if math.abs(lane-block.lat)>block.span+.6 and math.abs(lane-a.lane)>2 then
                        local ok=true
                        for _,b in ipairs(near) do if b~=a then
                            local x,z=b.x-a.x,b.z-a.z
                            local along,lat=x*dx+z*dz,z*dx-x*dz+a.lane
                            if along>-26 and along<(lane<0 and 150 or 62) and
                                (math.abs(lat-lane)<7.4 or b.e==a.e and b.sign==a.sign and b.desired and math.abs(b.desired-lane)<4) then ok=false break end
                        end end
                        if ok then a.desired=lane a.round=flow.time+3 a.waited=0 a.blink=flow.time+1.64 a.nextShift=flow.time+8 break end
                    end
                end
            end
            if a.round and block and a.velocity<30 then
                -- pull out first, pass afterwards
                local apart=math.abs(a.lane-block.lat)-block.span
                follow=150
                if held then target=0 elseif apart>-.4 then target=22 elseif block.along>27+a.extra then target=8 elseif block.along>19+a.extra then target=4 else target=0 end
                target=math.min(target,lead)
            end
            local aroundWreck=a.blocked and flow.time-a.blocked<.5 and not a.round
            if a.lanes and not free and not a.round and not a.curve and math.abs(a.desired-a.lane)>.6 and math.abs(a.desired-other)<.1 then -- somebody has come alongside: stay in the own lane
                a.desired=math.abs(a.lane-a.lanes[1])<math.abs(a.lane-a.lanes[2]) and a.lanes[1] or a.lanes[2]
            end
            if a.shift then
                if free and not a.round and a.lanes and flow.time>a.blink then a.desired=a.shift a.blink=flow.time+2.4 a.nextShift=flow.time+5 end
                a.shift=nil
            elseif left>150 and follow<driver.passGap and free and flow.time>a.nextShift and not a.taxi and not yield and (aroundWreck or a.kind==6 and a.extra==0 and a.z>690 and a.z<3100 or a.road.fast and a.extra==0 and voluntaryFree) then
                a.desired=other a.nextShift=flow.time+7 a.blink=flow.time+2.2
            elseif a.e and not a.curve and not a.pass and not a.round and not a.taxi and not yield and a.extra==0
                and left>230 and a.e.len-left>80 and free and voluntaryFree and math.abs(a.lane-a.desired)<.5
                and follow>20 and follow<driver.passGap and lead<math.min(10,a.cruise*.4) and a.velocity<18 and flow.time>a.nextShift
                and (driver.name=="hurry" or driver.name=="calm" and a.velocity<14) then
                a.desired=other a.nextShift=flow.time+(driver.name=="hurry" and 8 or 13) a.blink=flow.time+2.2
            end
            target=cabPlan(a,v,target,free and voluntaryFree,block~=nil or held,panicking,yield,left)
            if oppositeLimit then target=math.min(target,oppositeLimit) end
            if emergency then target=math.min(target,emergency) a.emergencyBrake=target<a.velocity end
            if a.round then a.roundHold=roundBlocked(a,near,D,block) end
            a.goal=target
            a.idle=a.velocity<1 and (a.idle or 0)+.1 or 0
        end
    end
    -- Bullets from the client: find the struck traffic car.
    local bodyOf -- R89: shots at parked cars called it before it existed
    function flow:shot(part,pos,harm,dir,normal)
        for _,a in ipairs(self.cars) do
            if a.obj and part:IsDescendantOf(a.obj) then
                a.cool=math.max(a.cool,self.time+1.2)
                a.guns=a.guns or {hp=(a.cash or a.kind==9) and 1e9 or nil} -- R134: an armoured truck stops, it does not burst; nor does a rival in a race
                if a.cash then a.cash.hit=true end if a.onShot then a.onShot(harm or 20) end
                local boom,what,out=G.carShot(a.obj,part,pos,a.guns,harm,dir,normal)
                -- R67: a bullet that goes on through the glass or the door meets the driver
                if dir and G.driverPool and a.kind~=9 and a.e and not a.spilled and not unavailable(a) then
                    local wheel=a.obj:GetAttribute("NYDDriverWheel") or V(-1.3,2.7,-1.7)
                    local frame=a.driverFrame or a.obj:GetPivot()
                    local best=1e9
                    for _,h in ipairs({V(wheel.X,wheel.Y+.75,wheel.Z+1.5),V(wheel.X,wheel.Y-.35,wheel.Z+1.55)}) do
                        local at=frame*h-pos local along=at:Dot(dir)
                        if along>-1 and along<13 then best=math.min(best,(at-dir*along).Magnitude) end
                    end
                    if best<1.35 then
                        a.guns.driver=(a.guns.driver or 0)+(part:GetAttribute("Glass") and 1 or .55)*math.max(1,(harm or 1)*.8)
                        if a.guns.driver>=1 then
                            if not a.driverActor then G.driverPool:attach(a,a.obj,flow) end
                            if a.driverActor and self:driverUnavailable(a,a.driverActor) then return true,boom,"driver",what,out end
                        end
                    end
                end
                if boom then if G.tally then G.tally("boom") end a.wreck=true a.wreckUntil=self.time+40 a.velocity=0 a.free=nil self:bail(a) end
                return true,boom,nil,what,out
            end
        end
        for i in pairs(activeParking) do -- R81: the cars at the kerb as well
            local p=parked[i]
            if p.car and part:IsDescendantOf(p.car) then
                p.body=bodyOf(p)
                local k=p.body k.guns=k.guns or {}
                local boom,what,out=G.carShot(p.car,part,pos,k.guns,harm,dir,normal)
                return true,boom,nil,what,out
            end
        end
        return false
    end
    -- R52: a rival in a street race. It drives the line of the track; hits, dents, lamps and sound are those of the street cars.
    function flow:grid(path,kit,slot,color,think)
        self.closed=true
        local a={id=#self.cars+1,style=0,cruise=0,extra=0,desired=slot[2],nextShift=1e9,blink=0,mass=1500,kind=9,s=slot[1],sign=1,lane=slot[2],
            velocity=0,cool=0,near=0,path=path,think=think,push=48,racer=true}
        local obj=(G.trafficModel3 and G.trafficModel3(kit,color)) or model(G,1,color)
        obj:SetAttribute("TrafficStyle",0) obj:SetAttribute("TrafficPaint",color) obj:SetAttribute("Solid",true)
        solid(obj,false)
        for _,sign in ipairs({-1,1}) do
            local led=G.part(obj,C(sign*2.5,1.9,7.6),V(.42,.14,.12),0xFF9F37,M.Neon,nil,1)
            led.Name=sign==1 and "Right" or "Left" G.blinker(obj,led.Name,false)
        end
        obj.Parent=parent
        a.obj=obj a.body=obj
        position(a)
        table.insert(self.cars,a)
        return a
    end
    function flow:ungrid()
        self.closed=false
        for i=#self.cars,1,-1 do
            local a=self.cars[i]
            if a.kind==9 then
                a.obj=nil dents[a.body]=nil a.body:Destroy() table.remove(self.cars,i)
            end
        end
    end
    -- ===== R58: after a blow a street car is a free body: it slides and turns with the motion it was given, the tyres and the
    -- road brake it like in life (0.9 g along, 1.2 g across), walls and other cars stop it, others are pushed in their turn. =====
    local function loosen(self,a,out)
        local f=a.free
        if not f then f={rest=0,t=0} a.free=f f.x,f.z,f.yaw=a.x,a.z,a.yaw end
        local kick=math.sqrt((out.vx-(f.vx or math.sin(a.yaw)*a.velocity))^2+(out.vz-(f.vz or -math.cos(a.yaw)*a.velocity))^2)
        f.vx,f.vz,f.w=out.vx,out.vz,out.w
        f.x,f.z=f.x+(out.x or 0),f.z+(out.z or 0)
        a.x,a.z=f.x,f.z
        if kick>.2 then f.rest=0 f.pushed=self.time+.15 end
        -- R80: shoved hard across its wheels it trips, lies down or rolls (module Roll); a long body needs a heavier blow
        local body=a.roll
        if out.lift then -- R91: thrown up by a ramp
            local obj=a.obj or a.cop and a.cop.model local rec=G.trafficSkins and G.trafficSkins[obj] local dims=a.dims or rec and rec.meta and rec.meta.dims
            if body then body.v=Vector3.new(out.vx,math.max(body.v.Y,out.lift),out.vz) body.still=0 body.done=nil body.fly=true
            elseif obj and obj.Parent then a.roll=Roll.new({x=f.x,y=a.y or 0,z=f.z,yaw=f.yaw,vx=out.vx,vz=out.vz,w=out.w,dims=dims,trip=.4,roll=out.roll,vy=out.lift}) a.roll.fly=true a.roll.yaw0=f.yaw a.brakeLit=nil if rec then rec.over=true end self.rolled=(self.rolled or 0)+1 end
            a.lean=nil if self.onKnock then self.onKnock(Vector3.new(f.x,(a.y or 0)+2.5,f.z),.85) end
            return
        end
        if body then
            body.v=Vector3.new(out.vx,body.v.Y+math.min(2.5,kick*.03),out.vz) body.w=Vector3.new(body.w.X,-out.w,body.w.Z)
            body.p=Vector3.new(f.x,body.p.Y,f.z) body.still=0 body.done=nil
        else
            local obj=a.obj or a.cop and a.cop.model
            local across=out.vx*math.cos(f.yaw)+out.vz*math.sin(f.yaw)
            local rec=G.trafficSkins and G.trafficSkins[obj]
            local dims=a.dims or rec and rec.meta and rec.meta.dims
            local e=math.abs(across)-74*(dims and math.clamp(dims.width/dims.height/1.35,.72,1.12) or 1) -- a tall van goes over sooner than a low saloon
            if obj and obj.Parent and e>0 and kick>34 then
                a.roll=Roll.new({x=f.x,y=a.y or 0,z=f.z,yaw=f.yaw,vx=out.vx,vz=out.vz,w=out.w,dims=dims,
                    trip=.9,roll=(across<0 and -1 or 1)*math.clamp(2.2+e*.04,2.2,4.6),vy=math.clamp(e*.03,0,2)})
                a.roll.yaw0=f.yaw a.lean=nil a.brakeLit=nil if rec then rec.over=true end
                self.rolled=(self.rolled or 0)+1
            end
        end
        -- the body rocks on its springs away from the blow
        local l=a.lean or {p=0,r=0,y=0,vp=0,vr=0,vy=0} a.lean=l
        if out.nx then
            local s,c=math.sin(a.yaw),math.cos(a.yaw)
            local k=math.min(kick,110)
            l.vr=math.clamp(l.vr+(out.nx*c+out.nz*s)*k*.011,-1.3,1.3)
            l.vp=math.clamp(l.vp-(out.nx*s-out.nz*c)*k*.006,-.8,.8)
            l.vy=math.min(7,l.vy+k*.05)
        end
    end
    function flow:loosen_(a,out) loosen(self,a,out) end -- for the checks
    -- R80: bullets in the cars of other players. Their health is the server's business, here only glass, holes and tyres
    function flow:markRemote(a,part,pos,dir,normal,harm)
        a.guns=a.guns or {} a.guns.hp=1e9 a.guns.hold=self.plated and self.plated(a) or 1
        return G.carShot(a.obj,part,pos,a.guns,harm or 1,dir,normal)
    end
    local ray=RaycastParams.new() ray.FilterType=Enum.RaycastFilterType.Include
    function flow:markFrom(a,q,dir) -- q and dir in the car's own frame, from the server
        local cf=a.obj:GetPivot()
        local at,way=cf*(q*Vector3.new(3.75,2.3,8)+Vector3.new(0,2,0)),cf:VectorToWorldSpace(dir)
        ray.FilterDescendantsInstances={a.obj}
        local hit=workspace:Raycast(at-way*7,way*13,ray)
        if not hit then local mid=cf*Vector3.new(0,2.3,q.Z*5) local to=mid-at if to.Magnitude>.1 then hit=workspace:Raycast(at-to.Unit*4,to.Unit*10,ray) way=to.Unit end end
        if hit then self:markRemote(a,hit.Instance,hit.Position,way,hit.Normal,1) end
    end
    -- a car that comes into sight late: the damage counted by the server so far
    local function wounds(a,code)
        if type(code)~="number" or code<=0 or not a.obj then return end
        a.guns={hp=1e9}
        for i=1,4 do if bit32.btest(code,bit32.lshift(1,i-1)) then a.guns.flat=a.guns.flat or {} a.guns.flat[i-1]=true a.guns.flatAt=0 end end
        local left=math.floor(code/16384)
        if left>=2 then for _,p in ipairs(a.obj:GetDescendants()) do
            if left>=2 and p:IsA("BasePart") and p:GetAttribute("Glass") and p.Transparency<1 then left-=2 if not (G.paneAway and G.paneAway(a.obj,p)) then p:SetAttribute("Alpha0",p.Transparency) p.Transparency=1 end end
        end end
    end
    local function back(self,a)
        local f=a.free
        a.free=nil a.bank=nil
        a.velocity=math.max(0,a.velocity)
        a.cool=math.min(a.cool,self.time+.2)
    end
    -- police cars across the road: not part of the traffic, but as movable
    function bodyOf(p)
        return p.body or {x=p.x,y=p.y or .08,z=p.z,yaw=p.yaw,velocity=0,kind=0,lane=0,cool=0,wreck=true,obj=p.car,id=0,extra=0,dims=measure(p.car),mass=weigh(p.car) or 1500,parked=p}
    end
    -- R150: the big truck (v.crush) goes over a street car: the driver runs out, the car is pressed flat and is no obstacle any more.
    -- Anything else (a bus, a lorry, a slow touch, police) meets it as before.
    function flow:mount(v,a,dx,dz,D)
        if a.flat then return false,0 end
        if a.kind==9 or a.roll or not a.obj or (a.extra or 0)>1 then return D.contact(v,a,dx,dz) end
        local nx,nz=D.meet(v,a,dx,dz) if not nx then return false,0 end
        local ux,uz=D.velocity(v) if ux*nx+uz*nz<8 then return D.contact(v,a,dx,dz) end
        self:bail(a)
        local go=Vector3.new(ux,0,uz) if not (G.trafficFlat and G.trafficFlat(a.obj,.26,go*.25)) then return D.contact(v,a,dx,dz) end
        local rec=dents[a.obj] or {dmg={0,0,0,0,0,0},rest={}} rec.dented=true dents[a.obj]=rec
        local B=D.body(a) a.flat=.26 a.wreck=true a.wreckUntil=self.time+30 a.cool=self.time+1.48 a.hits=(a.hits or 0)+1
        a.out={vx=B.vx*.12+ux*.10,vz=B.vz*.12+uz*.10,w=0,x=0,z=0}
        D.setVelocity(v,ux*.95,uz*.95)
        self.flats=self.flats or {} table.insert(self.flats,a) if #self.flats>12 then table.remove(self.flats,1) end
        if G.tally then G.tally("cars") end if G.onFlat then G.onFlat(a) end if self.onKnock then self.onKnock(Vector3.new(a.x,(a.y or 0)+2.2,a.z),.7) end
        return false,go.Magnitude
    end
    -- how high its two axles stand on what lies under them: v.over={front,rear}
    function flow:climb(v,dt)
        local o=v.over or {0,0} v.over=o local want={0,0}
        local s,c=math.sin(v.yaw),math.cos(v.yaw) local ax,tr=v.axle or 5.48,3.6
        for i=#(self.flats or {}),1,-1 do local a=self.flats[i]
            if not a.flat or not a.obj then table.remove(self.flats,i)
            elseif (a.x-v.x)^2+(a.z-v.z)^2<26^2 then
                local d=a.dims or {width=7,front=-8,rear=8} local hw,hl=d.width*.5+1.3,(d.rear-d.front)*.5+1.7 local as,ac=math.sin(a.yaw),math.cos(a.yaw)
                for k=1,2 do for q=-1,1,2 do
                    local ahead=k==1 and ax or -ax local x,z=v.x+s*ahead+c*tr*q-a.x,v.z-c*ahead+s*tr*q-a.z
                    local along,across=math.abs(x*as-z*ac),math.abs(x*ac+z*as)
                    if along<hl and across<hw then
                        local h=2.2*math.clamp((hl-along)/2.8,0,1)*math.clamp((hw-across)/1.3,0,1) want[k]=math.max(want[k],h)
                        if h>1.1 and a.flat<.5 then a.flat=.7 G.trafficFlat(a.obj,.7) v.dy=(v.dy or 0)-1.6 if G.onFlat then G.onFlat(a,true) end end
                    end
                end end
            end
        end
        for k=1,2 do o[k]+=(want[k]-o[k])*(1-math.exp(-dt*(want[k]>o[k] and 15 or 9))) if math.abs(o[k])<.004 then o[k]=0 end end
    end
    -- R81: a parked car is a car and not a wall: it is shoved away by its weight, dented, and stays where it was pushed to
    function flow:nudge(v,D,dx,dz)
        local met=false
        for i in pairs(activeParking) do
            local p=parked[i]
            local k=p.body
            local x,z=k and k.x or p.x,k and k.z or p.z
            if p.car and (x-v.x)^2+(z-v.z)^2<(24+math.abs(dx)+math.abs(dz))^2 then
                k=k or bodyOf(p)
                k.out=nil
                local struck,closing if v.crush then struck,closing=self:mount(v,k,dx,dz,D) else struck,closing=D.contact(v,k,dx,dz) end
                if closing>0 then met=true end
                if k.out then
                    p.body=k
                    if p.box then p.box.off=true end
                    if p.temp then R.space.clear(p.temp) p.temp=nil end
                    self:loosen(k)
                    if struck then k.struck={x=v.hit.x,f=v.hit.f or 1,power=v.hit.force or .5,side=v.hit.side} crumple(k,v,D) end
                end
            end
        end
        return met
    end
    function seat(k)
        local p=k.parked
        local obj=p.car
        if not obj or p.body~=k then k.gone=true return end
        local f,l=k.free,k.lean
        if f and f.rest>.6 and k.wreck then
            if not p.temp and not k.roll then
                p.temp={}
                if R.space and R.space.add(C(k.x,k.y+2,k.z)*A(0,-k.yaw,0),V(6.4,4,15),M.Metal,nil,p.temp) then R.space.last.parked=true end
            end
            if not l and k.set then return end
            k.set=true
        else k.set=nil end
        if R.space then local y,kind=R.space.sample(k.x,k.z) if kind and kind~="water" and math.abs(y-k.y)<2.5 then k.y=y end end
        obj:PivotTo(k.roll and Roll.frame(k.roll)*C(0,.055,0) or C(k.x,k.y+.055+(l and l.y or 0),k.z)*A(0,-k.yaw,0)*A(l and l.p or 0,0,l and l.r or 0))
    end
    -- how much of the way from the car to its camera is free of other cars that stand or crawl there (1: all of it)
    function flow:sight(from,to,v,cops)
        local best=1
        local function test(b,x,y,z,yaw,speed)
            if (x-from.X)^2+(z-from.Z)^2>46^2 or math.abs(speed-math.abs(v.speed))>26 then return end
            local d=b.dims
            local tall=d and d.height or b.extra and b.extra>0 and 8.6 or 5.2
            local w,l=(d and d.width*.5 or b.half or 3.5)+.5,(d and (d.rear-d.front)*.5 or 7.7+(b.extra or 0))+.6
            local s,c=math.sin(yaw),math.cos(yaw)
            local ax,az,bx,bz=from.X-x,from.Z-z,to.X-x,to.Z-z
            local p={ax*c+az*s,from.Y-y,ax*s-az*c}
            local q={bx*c+bz*s,to.Y-y,bx*s-bz*c}
            local lo,hi={-w,-1,-l},{w,tall+.7,l}
            local t0,t1=0,1
            for i=1,3 do
                local e=q[i]-p[i]
                if math.abs(e)<1e-4 then if p[i]<lo[i] or p[i]>hi[i] then return end
                else
                    local a,o=(lo[i]-p[i])/e,(hi[i]-p[i])/e if a>o then a,o=o,a end
                    t0,t1=math.max(t0,a),math.min(t1,o) if t0>=t1 then return end
                end
            end
            if t0>.12 then best=math.min(best,math.max(.3,t0-.02)) end
        end
        for _,a in ipairs(self.cars) do if a.obj then test(a,a.x,a.y,a.z,a.yaw,math.abs(a.velocity or 0)) end end
        for i in pairs(activeParking) do local p=parked[i] local k=p.body if p.car then test(k or {dims=measure(p.car)},k and k.x or p.x,k and k.y or p.y or 0,k and k.z or p.z,k and k.yaw or p.yaw,0) end end
        for _,k in ipairs(cops or {}) do local b=k.box if b and k.model and b.x then test(b,b.x,b.y or 0,b.z,b.yaw or 0,k.v and math.abs(k.v.speed) or 0) end end
        return best
    end
    -- R96: does a car stand on this spot of the road (a man who steps out must not land inside it)
    function flow:taken(p,room,cops)
        local function over(b,x,z,yaw)
            if (x-p.X)^2+(z-p.Z)^2>34^2 then return false end
            local d=b.dims
            local w,l=(d and d.width*.5 or b.half or 3.5)+room,(d and (d.rear-d.front)*.5 or 7.7+(b.extra or 0))+room
            local s,c=math.sin(yaw),math.cos(yaw) local ax,az=p.X-x,p.Z-z
            return math.abs(ax*c+az*s)<w and math.abs(ax*s-az*c)<l
        end
        for _,a in ipairs(self.cars) do if a.obj and over(a,a.x,a.z,a.yaw) then return true end end
        for i in pairs(activeParking) do local q=parked[i] local k=q and q.body if q and q.car and over(k or {dims=measure(q.car)},k and k.x or q.x,k and k.z or q.z,k and k.yaw or q.yaw) then return true end end
        for _,k in ipairs(cops or {}) do local b=k.box if b and k.model and b.x and over(b,b.x,b.z,b.yaw or 0) then return true end end
        return false
    end
    function flow:loosen(k) if k.out then loosen(self,k,k.out) k.out=nil self.loose=self.loose or {} if not k.listed then k.listed=true table.insert(self.loose,k) end end end
    -- R132: a car knocked off a hill road keeps to the ground there (before, it kept the height of the road: buried in the slope or
    -- hanging over it). It rides up and down the slope, falls where the ground drops away, and lies as the ground lies.
    local function settleOn(a,f,dt)
        local space=R.space if not space then return end
        local function at(x,z,other) local g,kind=space.sample(x,z) return kind and kind~="water" and g or other end
        if a.roll then f.y=a.roll.ground or f.y or a.y a.y=f.y a.bank=nil return end
        local y=f.y or a.y local g=at(f.x,f.z,y)
        f.vy=(f.vy or 0)-35*dt y+=f.vy*dt
        if y<=g then y=g f.vy=0 end
        f.y,a.y=y,y
        if y-g>.4 then return end
        local s,c=math.sin(f.yaw),math.cos(f.yaw)
        local ahead=math.clamp((at(f.x+s*5,f.z-c*5,g)-at(f.x-s*5,f.z+c*5,g))/10,-.9,.9)
        local side=math.clamp((at(f.x+c*3,f.z+s*3,g)-at(f.x-c*3,f.z-s*3,g))/6,-.7,.7)
        local k=math.min(1,dt*12)
        f.up=(f.up or a.grade or 0)+(ahead-(f.up or a.grade or 0))*k a.bank=(a.bank or 0)+(math.atan(side)-(a.bank or 0))*k
        a.grade=f.up
        if f.vx*f.vx+f.vz*f.vz>9 then f.vx-=35*(ahead*s+side*c)*dt f.vz-=35*(side*s-ahead*c)*dt end
    end
    local function drift(self,dt,D,cars,lanes)
        for _,a in ipairs(cars) do
            local l=a.lean
            if l then
                l.vp+=(-l.p*70-l.vp*9)*dt l.p=math.clamp(l.p+l.vp*dt,-.12,.12)
                l.vr+=(-l.r*70-l.vr*8)*dt l.r=math.clamp(l.r+l.vr*dt,-.16,.16)
                l.vy-=150*dt l.y+=l.vy*dt if l.y<=0 then l.y=0 l.vy=0 end
                if not a.free and math.abs(l.p)+math.abs(l.r)+l.y<.002 and math.abs(l.vp)+math.abs(l.vr)<.01 then a.lean=nil end
            end
            local f=a.free
            if f and not (f.rest>.6 and a.wreck) then
                f.t+=dt f.mx=0 f.mz=0
                local steps=math.max(1,math.ceil(dt*60-.2))
                local h=dt/steps
                local long=a.dims and (a.dims.rear-a.dims.front)*.5 or 7.7+(a.extra or 0)
                local body=a.roll
                if body then
                    steps=0 -- the sliding in the plane rests while the body is in the air or on its side
                    if body.done then f.vx,f.vz,f.w=0,0,0
                    else
                        local space=R.space
                        local function height(x,z,y)
                            if not space then return body.ground end
                            local g,kind=space.sample(x,z)
                            if not kind or kind=="water" or g>y+2.8 then return body.ground end
                            return g
                        end
                        local n=math.max(1,math.ceil(dt*110-.2))
                        for _=1,n do Roll.step(body,dt/n,height,true) end
                        body.ground=height(body.p.X,body.p.Z,body.p.Y)
                        if space and space.push then
                            local push,nx,nz,cx,cz=space.push(body.p.X,body.p.Z,body.ground,Roll.yaw(body,f.yaw),long,body.v.X,body.v.Z)
                            if push>0 and Roll.wall(body,push,nx,nz,cx,cz)>18 and self.onKnock then self.onKnock(body.p,.5) end
                        end
                        for _,q in ipairs(body.hits) do
                            if q.kind=="roof" and q.fall>5 and G.trafficRoof and a.obj then G.trafficRoof(a.obj,(q.fall-5)*.007) end
                            if q.fall>10 and self.time>(f.dent or 0) then
                                f.dent=self.time+.36
                                a.struck={x=0,f=1,power=math.clamp(q.fall/44,.15,1)}
                                crumple(a,{x=q.at.X,z=q.at.Z},D)
                                if self.onKnock then self.onKnock(q.at,math.clamp(q.fall/30,.2,1.2),"r",q.slip) end
                            end
                        end
                        table.clear(body.hits)
                        f.mx,f.mz=body.p.X-f.x,body.p.Z-f.z
                        f.x,f.z,f.yaw=body.p.X,body.p.Z,Roll.yaw(body,f.yaw) f.vx,f.vz,f.w=body.v.X,body.v.Z,-body.w.Y
                        a.wreck=true a.wreckUntil=self.time+26
                        if Roll.up(body)>.86 and body.wheels>=3 and body.t>.3 and body.w.X^2+body.w.Z^2<.8 then
                            a.roll=nil a.brakeLit=nil a.px=1e9 local rec=a.obj and G.trafficSkins and G.trafficSkins[a.obj] if rec then rec.over=nil end
                        elseif body.still>.4 or body.t>6 then body.done=true f.vx,f.vz,f.w=0,0,0 end
                    end
                end
                for _=1,steps do
                    local sp=math.sqrt(f.vx*f.vx+f.vz*f.vz)
                    local s,c=math.sin(f.yaw),math.cos(f.yaw)
                    if sp>.01 then
                        local across=math.abs(f.vx*c+f.vz*s)/sp
                        local less=math.max(0,sp-h*(sp<16 and (f.pushed or 0)>self.time and 10+20*across or (a.wreck and 44 or 34)+12*across))
                        f.vx,f.vz=f.vx*less/sp,f.vz*less/sp
                    end
                    f.w-=math.clamp(f.w,-5.6*h,5.6*h)
                    f.x+=f.vx*h f.z+=f.vz*h f.yaw+=f.w*h
                    f.mx+=f.vx*h f.mz+=f.vz*h
                    if sp>2 and R.space and R.space.push then
                        local push,nx,nz,cx,cz=R.space.push(f.x,f.z,a.y,f.yaw,long,f.vx,f.vz)
                        if push>0 then
                            f.x+=nx*push f.z+=nz*push
                            local m=a.mass or 1550
                            local A={x=f.x,z=f.z,vx=f.vx,vz=f.vz,w=f.w,m=m,i=m*24}
                            local wall={x=cx,z=cz,vx=0,vz=0,w=0,m=1e9,i=1e12}
                            local closing=D.blow(A,wall,-nx,-nz,cx-nx*3.4,cz-nz*3.4)
                            f.vx,f.vz,f.w=A.vx,A.vz,math.clamp(A.w,-4.2,4.2)
                            if closing>24 and a.obj and self.time>(f.dent or 0) then
                                f.dent=self.time+.4
                                a.struck={x=0,f=1,power=math.clamp(closing/130,.15,1)}
                                crumple(a,{x=f.x-nx*8,z=f.z-nz*8},D)
                                if self.onKnock then self.onKnock(Vector3.new(cx,a.y+2,cz),closing/115) end
                                a.wreck=true a.wreckUntil=self.time+20
                            end
                        end
                    end
                end
                a.x,a.z,a.yaw=f.x,f.z,f.yaw
                local sp=math.sqrt(f.vx*f.vx+f.vz*f.vz)
                -- it runs into others: they get their share
                if sp>5 and a.obj then
                    for _,b in ipairs(self.cars) do
                        if b~=a and b.obj and b.kind~=9 and (b.x-f.x)^2+(b.z-f.z)^2<(19+(a.extra or 0)+(b.extra or 0))^2 then
                            local nx,nz,pen,cx,cz=D.meet(a,b,-f.vx*dt,-f.vz*dt)
                            if nx then
                                local A,B=D.body(a),D.body(b)
                                local closing=D.blow(A,B,nx,nz,cx,cz)
                                f.x-=nx*pen*.5 f.z-=nz*pen*.5
                                if closing>4 then
                                    f.vx,f.vz,f.w=A.vx,A.vz,math.clamp(A.w,-4.2,4.2)
                                    loosen(self,b,{vx=B.vx,vz=B.vz,w=math.clamp(B.w,-4.2,4.2),x=nx*pen*.5,z=nz*pen*.5,nx=nx,nz=nz})
                                    if closing>14 and self.time>(b.cool or 0) then
                                        b.cool=self.time+1.48
                                        b.struck={x=0,f=1,power=math.clamp(closing/130,.12,1)}
                                        crumple(b,a,D)
                                        if self.onKnock then self.onKnock(Vector3.new(cx,a.y+2,cz),closing/115) end
                                        if closing>38 then b.wreck=true b.wreckUntil=self.time+20 end
                                    end
                                end
                                a.x,a.z=f.x,f.z
                                if a.roll then a.roll.v=Vector3.new(f.vx,a.roll.v.Y,f.vz) a.roll.p=Vector3.new(f.x,a.roll.p.Y,f.z) end
                            end
                        end
                    end
                end
                if not lanes then
                    if sp<1 and math.abs(f.w)<.12 then f.vx,f.vz,f.w=0,0,0 f.rest+=dt a.wreck=true else f.rest=0 end
                    continue
                end
                -- the place in the lane follows, so that the car can go on from where it came to rest
                local x,z,yaw=f.x,f.z,f.yaw
                position(a)
                if a.e then local d=(x-a.x)*math.sin(a.yaw)-(z-a.z)*math.cos(a.yaw) if a.curve then a.u=math.clamp(a.u+d,0,a.curve.len-.1) else local lo,hi=a.e.s0+1,a.e.s0+a.e.len-1 a.s=math.clamp(a.s+d*a.sign,lo,hi) end
                else a.s+=((x-a.x)*math.sin(a.yaw)-(z-a.z)*math.cos(a.yaw))*a.sign end
                position(a)
                a.slideOff=(x-a.x)*math.cos(a.yaw)+(z-a.z)*math.sin(a.yaw)
                a.spinYaw=D.turn(yaw-a.yaw) a.nose=nil
                a.velocity=math.max(0,f.vx*math.sin(a.yaw)-f.vz*math.cos(a.yaw))
                a.x,a.z,a.yaw=x,z,yaw
                if z<-1560 then settleOn(a,f,dt) end
                if a.kind==9 then
                    -- a rival catches his car and races on
                    if not a.wreck and f.t>.35 and math.abs(f.w)<.7 and math.abs(a.spinYaw)<.9 or f.t>2.4 then back(self,a) end
                elseif sp<1 and math.abs(f.w)<.12 then
                    f.vx,f.vz,f.w=0,0,0
                    f.rest+=dt
                    if not a.wreck and (math.abs(a.spinYaw)>.62 or math.abs(a.slideOff)>7) then a.wreck=true a.wreckUntil=self.time+20 end
                    if not a.wreck and f.rest>1.1 then back(self,a) end
                else f.rest=0 end
            end
        end
    end
    function roam(self,dt,D)
        drift(self,dt,D,self.cars,true)
        if self.loose then
            drift(self,dt,D,self.loose,false)
            for i=#self.loose,1,-1 do local k=self.loose[i] if k.parked then seat(k) end if k.gone then table.remove(self.loose,i) end end
        end
    end
    -- R55: a police car has run into a street car: it is shoved aside, dented, and stands for a while if the blow was hard
    function flow:bump(a,cv,push,D)
        if a.kind==9 or push<14 then return end
        a.cool=self.time+1.48
        a.struck={x=0,f=1,power=math.clamp(push/150,.15,1)}
        if a.obj then crumple(a,cv,D) end
        if self.onKnock and a.obj then self.onKnock(Vector3.new((a.x+cv.x)/2,a.y+2,(a.z+cv.z)/2),push/115) end
        if push>70 then a.wreck=true a.wreckUntil=self.time+14 end
    end
    -- R143: my car has met the car of another player. His device sees mine a moment later and somewhere else, so it may not notice the blow at
    -- all: his car was whole on every screen. Now it is bent here at once, and his device is told what it has got.
    local function fold(a,v,D,at,own,struck) -- a: {x,z,y,yaw,velocity,mass}, at: {cx,cz,nx,nz}, the normal looks from v to a
        a.struck=struck a.struck.at=at a.struck.own=math.clamp(own,0,168) crumple(a,v,D) local rec=dents[a.obj] if rec then rec.met=true end
    end
    function flow:met(uid,a,b,v,closing,D)
        local at=b.out if not at or not a.obj then return end
        local mine,his=v.mass or 1550,b.mass or 1550 local w=v.hit or {}
        b.obj=a.obj b.velocity=b.velocity or 0 fold(b,v,D,at,closing*math.max(.75,1.78*mine/(mine+his)),{x=w.x or 0,f=w.f or 1,power=w.force or .5,side=w.side})
        if G.tally then G.tally("cars") end if not self.onBump then return end
        local s,c=math.sin(b.yaw),math.cos(b.yaw) local ox,oz=at.cx-b.x,at.cz-b.z
        local side=math.abs(at.nx*c+at.nz*s)>math.abs(at.nx*s-at.nz*c)
        self.onBump(uid,{r=ox*c+oz*s,a=ox*s-oz*c,s=side,c=closing,x=at.vx-(a.vx or 0),z=at.vz-(a.vz or 0),w=at.w or 0,nx=at.nx,nz=at.nz,m=mine})
    end
    -- the word of his device about a blow that mine has not seen
    function flow:rammed(uid,q,v,D)
        local a=self.remote[uid] if a and self.time-(a.touched or -9)<.8 then return false end
        if self.time<(self.protect or 0) or v.tumble or self.footMode or self.realCar then return false end
        if a then a.touched=self.time a.peerAt=self.time+.45 end
        local mine,his=v.mass or 1550,q.m local px,pf=math.clamp(q.r/3.4,-1,1),math.clamp(q.a/8,-1,1) local lever=q.s and pf or px
        local power=.81*q.c*2*his/(his+mine)/(1+.24*lever*lever) local hit=false
        if q.c>7 then hit=D.impact(v,power,q.s and (px<0 and -1 or 1) or px,q.s and math.clamp(pf,-.56,.56) or (pf>0 and 1 or -1),"traffic") end
        local ux,uz=D.velocity(v) D.setVelocity(v,ux+q.x,uz+q.z) v.twist=math.clamp((v.twist or 0)+q.w,-3.4,3.4)
        if a and a.obj and a.last and not a.boomed then
            local p,look=a.last.Position,a.last.LookVector local s,c=math.sin(v.yaw),math.cos(v.yaw) local w=v.hit or {}
            fold({x=p.X,y=p.Y,z=p.Z,yaw=math.atan2(look.X,-look.Z),velocity=0,mass=his,obj=a.obj},v,D,{cx=v.x+q.r*c+q.a*s,cz=v.z+q.r*s-q.a*c,nx=-q.nx,nz=-q.nz},q.c*math.max(.75,1.78*mine/(mine+his)),{x=0,f=1,power=w.force or .5})
        end
        return hit
    end
    -- a patrol car (heavier than it looks) pushes a street car aside; how hard the blow was
    function flow:shove(cv,a,D)
        if a.kind==9 then return 0 end
        a.out=nil
        local _,closing=D.contact(cv,a,0,0,3600)
        if a.out then loosen(self,a,a.out) end
        if closing>14 and a.cool<self.time+.6 then self:bump(a,cv,closing,D) end
        return closing
    end
    -- R74: a street car nobody sees becomes the cash truck, and an ordinary car again afterwards
    function flow:cash(v,paint,lines)
        self.cashPaint,self.cashLines=paint,lines
        if self.closed or not self.enabled or not (G.truckReady and G.truckReady("cash")) then return nil end
        local best,score
        for _,a in ipairs(self.cars) do
            if a.kind~=9 and a.e and a.x and not a.obj and not a.curve and not a.pass and not a.round and not a.wreck and not a.free and not a.taxi and not unavailable(a) and a.extra==0 and not a.cash then
                local d=math.sqrt((a.x-v.x)^2+(a.z-v.z)^2)
                local q=math.abs(d-330) if d>150 and d<900 and (not score or q<score) then best,score=a,q end
            end
        end
        if not best then return nil end
        best.cash={style=best.style,extra=best.extra,mass=best.mass,cruise=best.cruise}
        best.style,best.extra,best.mass,best.half=40,2.8,7200,4 best.cruise=math.min(best.cruise,42)
        return best
    end
    function flow:uncash(a,v)
        local q=a.cash if not q then return end
        detach(a) a.cash=nil a.style,a.extra,a.mass,a.half,a.cruise=q.style,q.extra,q.mass,nil,q.cruise
        a.hidden=nil if a.e and a.x then move(self,a,v,620) end
    end
    function flow:take(a)
        detach(a)
        move(self,a,self.realCar or {x=a.x,z=a.z},620)
    end
    -- R134: the car that was blown up is gone: its place on the street or at the kerb is free. true: it was one of these
    function flow:vanished(obj)
        for _,a in ipairs(self.cars) do if a.obj==obj then self:take(a) return true end end
        for i in pairs(activeParking) do local p=parked[i] if p.car==obj then self:emptied(p) p.away=math.max(p.away or 0,self.time+120) return true end end
        for _,a in pairs(self.remote) do if a.obj==obj then a.boomed=a.boomed or self.time obj:PivotTo(C(0,-380,0)) return true end end
        return false
    end
    function flow:update(v,dt,garage,D,index,paint)
        if quality~=G.quality then
            local wide_=self.test or garage or self.strict -- strict: for the checks, everything is made anew at once
            for _,a in ipairs(self.cars) do if a.obj then if wide_ or a.kind==9 or (a.x-v.x)^2+(a.z-v.z)^2>425^2 then detach(a) else old[a.obj]=true end end end
if G.driverPool and wide_ then G.driverPool:clear()end
            for i,p in ipairs(parked) do if p.car and not wide_ and (p.x-v.x)^2+(p.z-v.z)^2<425^2 then old[p.car]=true continue end activeParking[i]=nil if p.car then p.car:Destroy() p.car=nil end if p.body then p.body.gone=true p.body=nil end if p.temp then R.space.clear(p.temp) p.temp=nil end p.solid=nil if p.box then p.box.off=true end end
            parkingRevision+=1
            for _,bin in pairs(self.pool) do for _,obj in ipairs(bin) do obj:Destroy() end end
            self.pool={} generated=0 generation+=1 quality=G.quality self.fill=self.time+4
        end
        self.preview=garage
pilotX,pilotZ=v.x,v.z
        self.looks=0 -- parking and traffic share the same ray budget, including the first frame
        self.time=self.time+dt
        if not self.lights and G.crossings and #G.crossings>0 then
            self.lights=true
            for _,n in ipairs(nodes) do for _,c in ipairs(G.crossings) do if (c.x-n.x)^2+(c.z-n.z)^2<42^2 then n.signal=c end end end
        end
        if self.time>(self.planAt or 0) then
            self.planAt=self.time+.1
            parking(v)
            plan(self,v,D)
        end
        -- the streets around the player are the busiest ones: cars from the other end of town come to the next blocks, unseen
        if self.time>(self.fillAt or 0) and not self.test and not garage then
            self.ride=nil
            if R.land and R.land.HIGHWAY and not self.footMode then local d,y=R.land.road(v.x-R.origin,v.z) if d and d<-10 and y>6 then local e,t,dx,dz=graph.locate(v.x,v.z) if e and e.road.fast then self.ride={road=e.road,s=e.s0+t,dir=math.sin(v.yaw)*dx-math.cos(v.yaw)*dz>0 and 1 or -1} end end end
            self.fillAt=self.time+(self.time<(self.fill or 0) and .02 or self.ride and .09 or .3)
            local n,far=0,nil
            for _,a in ipairs(self.cars) do if a.e and a.x and not (a.hidden and self.time<a.hidden) then
                local d=(a.x-v.x)^2+(a.z-v.z)^2
                if d<1000^2 then n+=1 elseif not a.obj and d>1250^2 then far=far or a end
            end end
            if far and n<32+G.streetLevel()*10 then
                move(self,far,v,self.time<(self.fill or 0) and 40 or (215+G.streetLevel()*109)*(.7+.15*(G.range or 3))*(G.slim or 1),1000)
                for i,a in ipairs(self.cars) do if a==far then table.remove(self.cars,i) self.cars[#self.cars+1]=a break end end -- another one next time
            end
        end
        local closePass,contact=0,false
        if not garage and not self.test then roam(self,dt,D) end
        local px,pz=self.px or v.x,self.pz or v.z
        self.px,self.pz=v.x,v.z
        self.spent=0
        v.shoves=not self.footMode and not self.realCar -- the driven car moves parked cars itself (Region leaves their boxes out)
        if not garage and not self.test and v.shoves and self.time>(self.protect or 0) and (v.x-px)^2+(v.z-pz)^2<64^2 then
            if self:nudge(v,D,px-v.x,pz-v.z) then contact=true end
            if v.crush then self:climb(v,dt) end
        end
        -- after a jump of the camera (teleport, leaving the garage) the street fills at once
        if (v.x-px)^2+(v.z-pz)^2>160^2 or garage or self.closed or not self.enabled or self.time<4 then
            self.fill=self.time+1.4 self.arrivalUntil=self.time+1.4
        end
        if generated<limit() and self.time<40 then self.fill=math.max(self.fill or 0,self.time+.2) end
        self.reach=self.reach or 1
        if self.short then self.short=nil self.reach=math.max(.62,self.reach-.02) elseif self.reach<1 then self.reach=math.min(1,self.reach+dt*.01) end
        -- An unrendered neighbour included in the expanded planner also needs a fresh
        -- logical position. Beyond that envelope the original coarse updates remain.
        local fineRadius2=math.max(990,self.planRadius or 800)^2
        -- R138: forty actors were thought through in every frame, though only a dozen of them have a body one can see. Those without one take
        -- their turn every third frame, with the time of all three.
        local step=dt self.turn=((self.turn or 0)+1)%3
        for i_,a in ipairs(self.cars) do
            dt=step
            if a.obj or a.kind==9 or a.free or a.wreck or self.test or garage or self.strict or self.time<(self.fill or 0) then if a.owed then dt=math.min(.3,step+a.owed) a.owed=nil end
            elseif i_%3~=self.turn then a.owed=(a.owed or 0)+step continue
            else dt=math.min(.3,step+(a.owed or 0)) a.owed=nil end
            local ax,az=a.x,a.z
            if a.free and ax then ax,az=ax-(a.free.mx or 0),az-(a.free.mz or 0) end
            local wasFar=ax and (ax-v.x)^2+(az-v.z)^2>fineRadius2 and not a.obj
            local skid=math.clamp((a.cool-self.time)/1.48,0,1)
local target=(skid>.01 or obstruction(a))and 0 or a.goal or a.cruise
            local flat=a.guns and a.guns.flat
            if flat and a.kind~=9 then -- R75: on the rims it only crawls, and with two of them it soon gives up
                local _,_,_,n=G.flatPose(flat) target=math.min(target,n>=2 and os.clock()-a.guns.flatAt>5 and 0 or 27-6*n)
            end
            -- R55: a rival that was touched loses some speed; only a real crash stops him
            if a.kind==9 and skid>.01 and not a.wreck then target=(a.goal or 0)*(1-.4*skid) end
            if a.free then target=a.velocity end
            if a.pull then a.velocity+=math.clamp(target-a.velocity,-66*dt,a.pull*dt)
            elseif a.push then a.velocity+=math.clamp(target-a.velocity,-88*dt,a.push*(1-.62*math.min(1,a.velocity/330))*dt)
            else a.velocity=a.velocity+math.clamp(target-a.velocity,-(a.emergencyBrake and 66 or 42)*dt,12*dt) end
if a.kind==9 then
    if not unavailable(a)and self.time>a.blink-1.64 and not a.curve then local r=math.min(13,a.velocity*.12)*dt a.lane=a.lane+math.clamp(a.desired-a.lane,-r,r)end
else
    -- R69: sideways only as fast as the wheels allow, with a soft start and end; the nose turns with it (a.slant, drawn below)
    local want=0
    if not unavailable(a)and self.time>a.blink-1.64 and not a.curve and not a.free and not(a.round and a.roundHold)then
        local most=math.max(a.round and 1.6 or 0,math.min(5.6,a.velocity*(a.round and .34 or .17)))
        want=math.clamp((a.desired-a.lane)*1.5,-most,most)
    end
    a.side=(a.side or 0)+math.clamp(want-(a.side or 0),-9*dt,9*dt)
    if a.curve or a.free then a.side=0
    else
        local step=a.side*dt
        if math.abs(a.desired-a.lane)<math.abs(step)or want==0 and math.abs(a.side)<.02 then step=0 a.side=0 end
        if a.round and a.roundHold then step=0 a.side=0 end
        a.lane+=step
    end
    a.slant=(a.slant or 0)+(math.atan2(a.side,math.max(a.velocity,5))-(a.slant or 0))*math.min(1,dt*7)
    if math.abs(a.slant)<.0015 and a.side==0 then a.slant=0 end
end
if a.free then elseif a.e then if unavailable(a)then coastUnavailable(a,a.velocity*dt)else advance(a,a.velocity*dt)end else a.s=a.s+a.velocity*dt*a.sign*(a.kind==9 and 1-skid*.35 or 1)end
            if a.free then
            elseif not wasFar or self.time>=(a.refresh or 0) then
                position(a)
                a.refresh=self.time+.28
                -- R130: a car does not turn on the spot with the line it follows: the back wheels come after the front ones, so the
                -- nose comes round over a few studs of way, evenly in every frame
                local way=a.yaw
                if a.obj then
                    local n=a.nose
                    if n then local d=D.turn(way-n) if math.abs(d)<1.5 then n+=d*(1-math.exp(-math.abs(a.velocity)*dt/(5.2+(a.extra or 0)*.5))) else n=way end else n=way end
                    a.nose=n a.yaw=n a.swings=a.curve~=nil or math.abs(D.turn(way-n))>.004 or a.road~=nil and a.road.path~=nil
                else a.nose=nil end
                -- a car that was pushed out of its lane steers back into it while it drives, never while it stands
                if a.spinYaw then
local roll=unavailable(a)and 0 or math.min(1,a.velocity/22)*(a.kind==9 and 2.4 or 1)
                    a.spinYaw=a.spinYaw*math.max(0,1-dt*1.5*roll)
                    a.slideOff=a.slideOff*math.max(0,1-dt*.8*roll)
                    a.x=a.x+math.cos(way)*a.slideOff
                    a.z=a.z+math.sin(way)*a.slideOff
                    a.yaw=a.yaw+a.spinYaw
                    if math.abs(a.spinYaw)<.004 and math.abs(a.slideOff)<.03 then a.spinYaw=nil a.slideOff=nil end
                end
            end
            local dist=(a.x-v.x)^2+(a.z-v.z)^2
            if a.hidden and self.time<a.hidden or self.closed and a.kind~=9 then dist=1e12 end -- streets are closed for a race
            local seen=(215+G.streetLevel()*109)*(.7+.15*(G.range or 3))*(G.slim or 1)
            if a.obj then
                local near=self.footMode==true and dist<170^2
                if near~=(a.solid==a.obj) then a.solid=near and a.obj or nil solid(a.obj,near) end
            end
            if a.obj and a.obj.PrimaryPart then
                offer(a.obj,self.footMode==true and dist<30^2 and math.abs(a.velocity)<30 and not a.wreck,"Угнать","Машина")
            end
            if a.kind==9 then dist=math.min(dist,(seen-1)^2) if a.wreck and self.time>(a.wreckUntil or 0)-19 then a.wreck=nil end end
            local open=self.ride and a.e and a.road.fast and a.kind~=9 if open then seen=math.max(seen,640) end -- R176: on the highway there is no corner to come from: cars appear as dots far ahead
            seen*=self.reach
            local fill=self.time<(self.fill or 0) or garage
if retireDriver(self,a,v,dist,seen)then dist=1e12
elseif a.kind~=9 and a.wreck and not unavailable(a)and self.time>(a.wreckUntil or 0)+(dist<190^2 and 150 or 0)and(dist>seen*seen or looking(self,a,dist)==false)then detach(a)move(self,a,v,seen)dist=1e12 end
if a.obj and a.e and(a.idle or 0)>(dist<190^2 and 150 or 38) and not obstruction(a)and not garage and looking(self,a,dist)==false then detach(a)move(self,a,v,seen)dist=1e12 end 
            local on=a.obj~=nil
            if not on and a.kind~=9 and not self.test and self.enabled and dist<seen*seen then
                -- R60: a car never appears or vanishes in front of one's eyes: it comes in at the far end of the street, from behind
                -- a corner or behind one's back; one that has no body and would be seen goes to another street instead
                -- A body becoming available during the warm-up is NOT a camera jump. The old outer-band
                -- bypass could put a new car 380 studs directly in front of the player.
                local look=false
                if not garage and self.time>=(self.arrivalUntil or 0) then look=looking(self,a,dist) end
if look==false or open and dist>(seen*.7)^2 then on=true elseif look and not unavailable(a)then move(self,a,v,seen)end
            elseif on and dist>(seen*1.12)^2 then
                -- Contraction of the pool reach must not remove a body currently visible
                -- to the player. Keep only the existing body in the R60 425-stud envelope;
                -- if the shared sight-ray budget is exhausted, unknown is retained, not popped.
                -- Explicit arrival/garage cleanup and truly distant objects remain unchanged.
                if garage or self.time<(self.arrivalUntil or 0) or dist>425^2 then on=false
                else
                    if a.looked==false then a.lookAt=nil end -- stale negative sight cannot retire a newly visible body
                    if looking(self,a,dist)==false then on=false end
                end
            end
            if self.test or (not self.enabled) or a.kind~=9 and not on or dist>1e11 or garage and dist<140^2 or self.time<(self.protect or 0) and self.time<(self.arrivalUntil or 0) and dist<29^2 then
                if a.obj or a.kind==9 or a.wreck or a.hits or a.guns or a.free then detach(a) end
            elseif show(a,a.kind==9 or fill and dist<82^2) then
                if not garage and not self.footMode and dist<64^2 and self.time>(self.protect or 0) then
                    local dx,dz=a.x-(ax or a.x)-v.x+px,a.z-(az or a.z)-v.z+pz
                    local before=v.speed
                    local reach=22+(a.extra or 0)+math.abs(dx)+math.abs(dz)
                    local hit,closing=false,0
                    if dist<reach*reach and dx*dx+dz*dz<64^2 then
                        a.out=nil
                        if v.crush then hit,closing=self:mount(v,a,dx,dz,D) else hit,closing=D.contact(v,a,dx,dz) end
                        if a.out then local up=a.out.lift loosen(self,a,a.out) if up and a.kind~=9 then a.wreck=true a.wreckUntil=self.time+20 a.cool=self.time+1.48 end end
                    end
                    if closing>0 then contact=true end
                    if hit and a.cash and (v.hit.force or 0)>.12 then a.cash.hit=true end
                    if hit then
                        a.cool=self.time+1.48
                        a.spin=v.hit.x<0 and -1 or 1
                        a.hits=(a.hits or 0)+1
                        local mine,his=v.mass or 1550,a.mass or 1550
                        a.struck={x=v.hit.x,f=v.hit.f or 1,power=v.hit.force or .5,side=v.hit.side,at=a.out,own=math.clamp(closing*math.max(.75,1.78*mine/(mine+his)),0,168)}
                        crumple(a,v,D) if a.hits==1 and G.tally then G.tally(a.kind==9 and "cops" or "cars") end
                        local power=math.clamp(v.hit.force or .5,0,1.4)
                        if a.kind==9 then if a.onHit then a.onHit() end if power>.85 then a.wreck=true a.wreckUntil=self.time+20 end
                        elseif power>.3 or a.hits>=2 then a.wreck=true a.wreckUntil=self.time+20 end
                    elseif dist<12.5^2 and v.speed>94 and a.near<self.time and a.cool<self.time-.4 then
                        a.near=self.time+2
                        closePass=1
                    end
                end
                local flash=self.time<a.blink and math.floor(self.time*3.8)%2==1
                local side=flash and (a.desired>a.lane and 1 or a.desired<a.lane and -1) or nil
if not side and not unavailable(a)and a.e and a.way~=0 and(a.curve or ahead(a)<125)and math.floor(self.time*3)%2==1 then side=a.way end
                if dents[a.obj] then side=nil end
                G.blinker(a.obj,"Right",side==1) G.blinker(a.obj,"Left",side==-1)
                -- Brake lights: bright red while the car is slowing down or stopped.
                local braking=a.velocity<(a.lastVel or a.velocity)-.05 or a.velocity<3
                a.lastVel=a.velocity
                local lit=G.lightsOn or (G.night and G.night.on) or false
                local lampState=(braking and 1 or 0)+(lit and 2 or 0)
                if lampState~=a.brakeLit then
                    a.brakeLit=lampState
                    if G.trafficLamps and a.obj:GetAttribute("Kit") then G.trafficLamps(a.obj,lit,braking)
                    else
                        for _,p in ipairs(a.obj:GetChildren()) do
                            if p:GetAttribute("Lamp")=="R" then p.Color=braking and Color3.fromRGB(255,30,26) or Color3.fromRGB(120,8,8) end
                        end
                    end
                end
                local lean=a.lean
                -- R50: a waiting car is not moved again; how often a far one is moved is decided in one place only (G.glide, R130)
                local fresh=a.placed~=a.obj
local moved=false
                if a.roll then
                    if fresh or not a.roll.done or not a.roll.set then
                        a.roll.set=a.roll.done a.placed=a.obj a.px=1e9
                        local at=Roll.frame(a.roll)*C(0,.055,0)
                        G.glideForget(a.obj) a.obj:PivotTo(at) a.driverFrame=at moved=true
                    end
                else
                    local px,py,pz,pw=a.x,a.y,a.z,a.yaw+(a.slant or 0)+(lean and (lean.r+lean.p)*.5 or 0)+(a.guns and a.guns.flatAt and a.guns.flatAt%1 or 0)+(a.bank and a.grade*.5+a.bank*.3 or 0)
                    if fresh or math.abs(px-a.px)+math.abs(pz-a.pz)+math.abs(py-a.py)+math.abs(pw-a.pw)>.002 then
                        a.placed,a.px,a.py,a.pz,a.pw=a.obj,px,py,pz,pw
                        local fp,fr,fy=0,0,0 if a.guns and a.guns.flat then fp,fr,fy=G.flatPose(a.guns.flat) end
                        local at=C(a.x,a.y+.055+(lean and lean.y or 0)+fy,a.z)*A(0,-a.yaw-(a.slant or 0),0)*A(math.atan(a.grade)+(lean and lean.p or 0)+fp,0,(lean and lean.r or 0)+fr+(a.bank or 0))
                        if dents[a.obj] or a.guns or a.hits or a.kind==9 and a.wreck then G.glideForget(a.obj) a.obj:PivotTo(at) elseif G.glide(a.obj,at,nil,a.swings)==false then a.px=1e9 end
a.driverFrame=at moved=true
                    end
                end
if G.driverPool and a.driverFrame then G.driverPool:pose(a,a.driverFrame,dt,G.quality,moved,dist)end
            end
        end
        dt=step
        if not self.test and not garage and self.time>self.send then
            self.send=self.time+.115
            local tilt=v.tumble and not self.realCar and Roll.pack(v.tumble.frame,v.yaw) or nil -- R80: friends see how it rolls
            local damage=0
            for i=1,6 do damage=damage*4+math.floor(v.damage[i]*3+.5) end
            local car=self.realCar or v
            local at=tilt and v.tumble.frame.Position
            net:FireServer(at and at.X or car.x,at and at.Y or car.y,at and at.Z or car.z,car.yaw,tilt and 0 or car.grade,index,paint,damage,tilt)
        end
        for uid,a in pairs(self.remote) do
            if a.boomed and self.time-a.boomed<4 and a.obj and a.obj.Parent and not self.test and not garage then -- R59: blown up; R134: gone in the air, its driver has another one in the car park
            elseif a.boomed or self.time-a.stamp>1.8 or self.test or garage or (a.x-v.x)^2+(a.z-v.z)^2>760^2 then
                if a.obj then a.obj:Destroy() end
                self.remote[uid]=nil
            else
                -- R55: nine positions a second are not enough at 250 km/h: between two messages the car goes on at its own speed
                local ahead=math.clamp(self.time-a.stamp,0,.3)
                local goal=C(a.x+(a.vx or 0)*ahead,a.y+(a.vy or 0)*ahead+.055,a.z+(a.vz or 0)*ahead)*A(0,-a.yaw-(a.vw or 0)*ahead,0)*(a.tilt and Roll.unpack(a.tilt) or A(math.atan(a.grade),0,0))
                local owner=G.works and game:GetService("Players"):GetPlayerByUserId(uid)
                a.uid=uid
                if a.obj and owner and self.time>(a.sickAt or 0) then a.sickAt=self.time+.7 G.sickCar(a.obj,owner:GetAttribute("CarHealth") or 100) end -- R98: it smokes and burns like a street car
                local worn=owner and tostring(owner:GetAttribute("Mods"))..(owner:GetAttribute("Stolen") and "*"..tostring(owner:GetAttribute("HotTag")) or "")
                if a.obj and a.worn~=worn then a.obj:Destroy() a.obj=nil end
                if not a.obj then
                    a.worn=worn
                    -- Other players: their real garage car (index 1-4), not a traffic body picked by number.
                    local M3=G.motors and G.motors[a.kind]
                    a.obj=(G.trafficModel3 and M3 and M3.asset and (not M3.cannon and G.trafficModel3(M3.asset.."_v3",M3.police and M3.paint or a.color,nil,G.works and G.works.of(owner,M3.id)) or G.trafficModel3(M3.asset.."_t3",M3.police and M3.paint or a.color))) or model(G,a.kind,a.color)
                    a.hurt=a.damage>0 a.worst=0
                    a.obj.Parent=parent
                    a.last=goal
                    if owner and G.tagCar and M3 and M3.asset and not M3.cannon then G.tagCar(a.obj,M3.asset,G.works and G.works.of(owner,M3.id),owner:GetAttribute("Stolen") and owner:GetAttribute("HotTag") or nil) end -- R147
                    a.guns=nil if owner then wounds(a,owner:GetAttribute("PatrolDamage")) end
                end
                if a.hurt and G.trafficCrush then
                    a.hurt=nil
                    if a.damage<(a.worst or 0) then G.trafficReset(a.obj) dents[a.obj]=nil end
                    a.worst=a.damage
                    local d,zones=a.damage,{}
                    for j=6,1,-1 do zones[j]=d%4/3 d=math.floor(d/4) end
                    -- R143: what this device has already bent in a blow stays as it is; the figures of its driver only add to it
                    local rec,more=dents[a.obj],true if rec and rec.met then more=false for j=1,6 do if zones[j]>rec.dmg[j]+.34 then more=true end zones[j]=math.max(zones[j],rec.dmg[j]) end if more then rec.dmg=zones end end
                    if a.damage>0 and more then G.trafficCrush(a.obj,zones) end
                end
                a.last=a.frame or a.last and a.last:Lerp(goal,math.min(1,dt*13)) or goal
                -- R104: cars of players push one another: every device moves its own car, the other one weighs what it weighs
                if a.stamp and self.time-a.stamp<.7 and not a.frame and not garage and not self.footMode and not self.realCar and not v.tumble and not a.tilt and self.time>(self.protect or 0) and not (owner and owner:GetAttribute("Peace")) and not (self.calm and self.calm()) then
                    local at=a.last.Position local ex,ez=at.X-v.x,at.Z-v.z local pace=math.abs(v.speed)*dt+3
                    if ex*ex+ez*ez<(19+pace)^2 and math.abs(at.Y-(v.y or 0))<4 then
                        local b=a.box or {} a.box=b local look=a.last.LookVector local d=a.obj:GetAttribute("Kit") and G.V3 and G.V3[a.obj:GetAttribute("Kit")]
                        b.x,b.z,b.y,b.yaw,b.velocity,b.mass=at.X,at.Z,at.Y,math.atan2(look.X,-look.Z),(a.vx or 0)*look.X+(a.vz or 0)*look.Z,G.motors and G.motors[a.kind] and G.motors[a.kind].mass or 1550 b.dims=d and d.dims or nil b.free=b.free or {} b.free.vx,b.free.vz,b.free.w=a.vx or 0,a.vz or 0,0 b.out=nil
                        local hit,closing=D.contact(v,b,b.px and at.X-b.px-v.x+px or 0,b.pz and at.Z-b.pz-v.z+pz or 0)
                        if closing>0 then contact=true end if hit then a.touched=self.time end if hit and self.time>(a.peerAt or 0) then a.peerAt=self.time+.45 self:met(uid,a,b,v,closing,D) end
                        b.px,b.pz=at.X,at.Z
                    elseif a.box then a.box.px=nil end
                end
                local rise=a.obj:GetAttribute("Raise") or 0 -- R148: on big wheels
                local y,pitch,roll,up if owner then y,pitch,roll,up=G.works.other(uid) end
                if y then
                    G.wheelGround(a.obj,a.last*C(0,up,0)) a.obj:PivotTo(a.last*C(0,y+rise,0)*A(pitch,0,roll)) a.hops=true
                else
                    if a.hops then a.hops=nil G.wheelGround(a.obj,nil) end
                    if a.guns and a.guns.flat and not a.tilt then local fp,fr,fy=G.flatPose(a.guns.flat) a.obj:PivotTo(a.last*C(0,fy+rise,0)*A(fp,0,fr))
                    else a.obj:PivotTo(rise>0 and a.last*C(0,rise,0) or a.last) end
                end
            end
        end
        if G.driverPool and G.driverPool.tick then G.driverPool:tick(dt,v) end
        G.glideAll()
        if G.rollWheels and not garage then G.rollWheels(v.x,v.z,dt) end
        return closePass,contact
    end
    function flow:profile(w) show=w("t.show",show) detach=w("t.detach",detach) plan=w("t.plan",plan) parking=w("t.park",parking) position=w("t.pos",position) end
    net.OnClientEvent:Connect(function(uid,x,y,z,yaw,grade,kind,color,damage,tilt)
        if uid==userId then return end
        local a=flow.remote[uid] or {}
        if a.boomed and a.obj then return end
        if a.obj and (kind~=a.kind or color~=a.color) then a.obj:Destroy() a.obj=nil end
        if a.obj and damage~=a.damage then a.hurt=true end -- R81: bent where it stands; before, the whole car was built anew and blinked
        local gap=a.stamp and flow.time-a.stamp or 0
        if gap>.04 and gap<.6 and (x-a.x)^2+(z-a.z)^2<120^2 then
            a.vx,a.vy,a.vz,a.vw=(x-a.x)/gap,(y-a.y)/gap,(z-a.z)/gap,((yaw-a.yaw+math.pi)%(2*math.pi)-math.pi)/gap
        elseif gap>=.04 or not a.stamp then a.vx,a.vy,a.vz,a.vw=0,0,0,0 a.last=nil end
        a.x,a.y,a.z,a.yaw,a.grade,a.stamp,a.kind,a.color=x,y,z,yaw,grade,flow.time,kind,color
        a.damage=damage or 0 a.tilt=type(tilt)=="number" and tilt or nil
        flow.remote[uid]=a
    end)
    return flow
end
return Flow
