-- R68. Server owns shots, vehicle damage and the positions of special units.
-- The local traffic simulation only supplies a candidate muzzle for a window shot.
local Force={}
local V,C,A=Vector3.new,CFrame.new,CFrame.Angles
local air={hp=1100,delay=45,arrivalJitter=12,range=510,accuracy=.4,damage=1.5,body=4,duration=1.5,interval=.18,rest=4,jitter=1,replace=120,hits=1}
local tank={range=470,min=30,delay=80,arrivalJitter=15,warning=2.3,rest=9.5,spread=1,speed=45,
    lead=.23,direct=45,radius=14,near=25,edge=10,replace=90,hits=4}
local tank2=setmetatable({delay=170,arrivalJitter=20,rest=13},{__index=tank})
-- R73, the owner's ladder: 1 nobody shoots; 2 shotguns and pistols, no vests, ordinary cars; 3 big cars, vests, rifles;
-- 4 SWAT in armoured trucks and the helicopter; 5 the army with two armoured carriers.
-- R80: the armoured carriers come only after a long fight at five stars (80 s, the second after 170 s), the helicopter after 45 s.
-- gun: what is fired from the car windows; kit: what the officers on foot carry, by their number; look: how they are dressed
-- R133, the owner: "too many, too soon; later and fewer, but they shall really shoot". first: seconds until the first car sets out (then
-- it has to drive here from 200 m and more, seen on the map); gap: until the next one, also after one was lost.
Force.tiers={
    [0]={cars={},roles={},count=0},
    {cars={"patrol"},roles={"tail"},count=2,first=18,gap=20,limit=205,share=.78,soft=true,look="police",hint="1 звезда: патруль уже едет. Остановитесь, и стрелять не будут"},
    {cars={"patrol"},roles={"pit"},count=2,first=17,gap=18,limit=228,share=.85,look="police",kit={"shotgun","pistol"},mercy=true,
        gun="pistol",rounds=3,extra=1,interval=.26,rest=1.3,jitter=.4,accuracy=.78,damage=4.6,body=11,range=104,foot=80,
        hint="2 звезды: патруль едет и откроет огонь"},
    {cars={"patrol","heavy"},roles={"heavy","left"},count=4,first=15,gap=14,limit=252,share=.90,look="armor",kit={"rifle","shotgun","rifle","pistol"},
        gun="rifle",rounds=4,extra=1,interval=.13,rest=1.15,jitter=.4,accuracy=.83,damage=4.8,body=10,range=126,foot=94,
        hint="3 звезды: внедорожники, броня и автоматы"},
    {cars={"swat","heavy"},roles={"heavy","left"},count=4,first=13,gap=13,limit=266,share=.93,look="swat",kit={"rifle","rifle","shotgun"},
        gun="rifle",rounds=4,extra=1,interval=.13,rest=1,jitter=.35,accuracy=.86,damage=5,body=11,range=138,foot=96,
        block=true,air=air,hint="4 звезды: спецназ SWAT и вертолёт"},
    {cars={"swat","army","army"},roles={"heavy","left","right"},count=6,first=11,gap=11,limit=280,share=.95,look="army",kit={"rifle"},
        gun="rifle",rounds=5,extra=1,interval=.12,rest=.85,jitter=.3,accuracy=.89,damage=5.4,body=12,range=146,foot=99,
        block=true,air=air,tank=tank,tank2=tank2,hint="5 звёзд: выехала армия"},
}
for n,r in ipairs(Force.tiers) do r.key=n end
-- what changes with the weapon in the hands of one officer (the rest comes from the star)
local ARMS={
    pistol={gun="pistol",rounds=3,extra=1,interval=.26,rest=1.3,jitter=.4,range=104,foot=80,power=1},
    -- strong at the door of the car, nearly harmless across the street
    shotgun={gun="shotgun",rounds=1,extra=1,interval=.72,rest=1.7,jitter=.5,range=78,foot=66,power=2.6,near=24,far=74,least=.12},
    rifle={gun="rifle",rounds=4,extra=1,interval=.13,range=126,foot=94,power=1},
}
local armed={}
function Force.armed(n,gun) -- the rules of the star for somebody with this weapon
    local r=Force.tier(n)
    if not gun or not ARMS[gun] then return r end
    local k=n..gun local t=armed[k]
    if not t then
        local a=ARMS[gun] t=setmetatable(table.clone(a),{__index=r})
        if gun==r.gun then t.rounds,t.extra,t.interval,t.rest,t.jitter,t.range,t.foot=nil,nil,nil,nil,nil,nil,nil end
        armed[k]=t
    end
    return t
end
function Force.pick(n,slot) local kit=Force.tier(n).kit return kit and kit[(slot-1)%#kit+1] or Force.tier(n).gun end
function Force.power(r,d) -- buckshot spreads: full near the barrel, little far away
    if not r.near then return r.power or 1 end
    return r.power*math.clamp(1-(d-r.near)/(r.far-r.near),r.least,1)
end
-- how they look, what they can take
Force.looks={
    police={health=100},
    armor={health=135,vest=0x22272E},
    swat={health=175,vest=0x15171A,cloth=0x1A1D22,legs=0x1A1D22,helmet=0x121417,mask=0x101215,tag="SWAT"},
    army={health=195,vest=0x4A4F36,cloth=0x565C40,legs=0x4B5138,helmet=0x434A31,mask=0x5A5F45,tag="АРМИЯ"},
    dealer={health=100,cloth=0x2B2D33,legs=0x1C1E22,helmet=0x17181B,mask=0x17181B,tag=""},
    thug={health=150,cloth=0x6B2A26,legs=0x23262C,mask=0x1B1D21,plain=true,tag=""}, -- R90: people of the districts
    body={health=320,cloth=0x1C1F25,legs=0x15171B,plain=true,suit=true,wear="tux",tag=""}, -- R91: a bodyguard in a dark suit
    guard={health=280,vest=0x1C2A44,cloth=0x55606B,legs=0x23272D,helmet=0x1B2230,tag="ОХРАНА"},
}
Force.assets={{"r73_swat",116201699153782},{"r73_cash",88635211915267},{"r68_air",91848249559964},{"r68_tank",107129880071659},{"r68_vest",140471389148059},{"r148b_bodykit",70451129199050}}
function Force.tier(n) return Force.tiers[n] or Force.tiers[0] end
function Force.roster(cops,tier)
    local need=table.clone(tier.cars)
    for _,k in ipairs(cops) do
        if not k.leave and not k.dead then
            local i=table.find(need,k.unit or "patrol")
            if i then table.remove(need,i) else k.retire=true end
        end
    end
    return need[1]
end
function Force.mayFire(n,foot,hands,calm,visible,d,blocked,gun)
    local r=Force.armed(n,gun)
    return r.gun~=nil and not blocked and visible and not calm and not (foot and hands and r.mercy)
        and d<(foot and r.foot or r.range)
end
function Force.accuracy(d,speed,car,n,settle,hurried,gun)
    local r=Force.armed(n,gun)
    if not r.gun then return 0 end
    local aim=r.accuracy-.0025*d-.0016*math.min(speed,150)-.12*math.max(0,1-settle/1.5)-(hurried and .12 or 0)
    return math.clamp(car and aim or aim*.75,.05,.92)
end
-- One shared ground fire clock per suspect. More officers give wider coverage
-- without multiplying the sustained damage. A change of weapon cancels the burst.
function Force.round(s,r,t,random,owner)
    if not r.gun then return false end
    local key=r.key or r.gun if s.gun~=key then s.gun=key s.at=t s.left=0 end
    if t<s.at then return false end
    if s.left==0 or t>s.at+.7 then
        s.owner=owner s.left=r.rounds+(random()<.5 and r.extra or 0)
    elseif owner~=s.owner then return false end
    s.left-=1
    s.at=t+(s.left==0 and r.rest+random()*r.jitter or r.interval)
    return true
end
function Force.windowStep(m,k,c,r,t,d)
    if not r.gun or d<=9 or d>=r.range or not c.windowFire then return end
    -- A single candidate per sample for the entire convoy. The server
    -- owns the only burst clock. Two random burst clocks drift out of phase.
    if (m.sampleAt or 0)>t or (k.check or 0)>t then return end
    if not c.sight(k) then k.check=t+.45 return end
    m.sampleAt=t+.095
    c.windowFire(k)
    m.stats.windowSamples=(m.stats.windowSamples or 0)+1
end
function Force.excluded(p)
    return p:GetAttribute("InApartment") or p:GetAttribute("InStore") or p:GetAttribute("InParking")
        or p:GetAttribute("Studio") or (p:GetAttribute("ShopVisit") or 0)~=0 or p:GetAttribute("InScene")
        or p:GetAttribute("SearchFrom")~=nil
end
local function isTank(kind) return kind=="tank" or kind=="tank2" end
local states=setmetatable({},{__mode="k"})
local function state(p)
    local s=states[p]
    if not s then s={fire={}} states[p]=s end
    return s
end
function Force.trigger(p,a,t,hot,n)
    if a.aims~=hot then a.aims=hot if not a.arm then a.m:SetAttribute("Aim",hot or nil) end end
    if not hot then
        if t-(a.seen or 0)>.55 then a.aimAt=nil end
        return false
    end
    a.seen=t
    if not a.aimAt then a.aimStart=t a.aimAt=t+((n or 0)>=4 and .38 or .6)+math.random()*.3 a.sure=0 end
    if t<a.aimAt or t<a.fire or Force.excluded(p) then return false end
    a.clock=a.clock or {at=0,left=0} if not Force.round(a.clock,Force.armed(n,a.gun),t,math.random,a) then return false end
    a.sure+=1
    return true
end
function Force.view(p,look)
    local s=state(p)
    if os.clock()>=(s.nextView or 0) then s.view=look s.nextView=os.clock()+.08 end
end
local function target(p,t)
    if Force.excluded(p) then return end
    local char=p.Character
    local root=char and char:FindFirstChild("HumanoidRootPart")
    local h=char and char:FindFirstChildOfClass("Humanoid")
    if not root or not h or h.Health<=0 then return end
    if p:GetAttribute("OnFoot") then
        if not char:FindFirstChildOfClass("Tool") and root.AssemblyLinearVelocity.Magnitude<3 then return end
        return root.Position,h
    end
    local pos=p:GetAttribute("CarPos")
    if not pos or p:GetAttribute("NoCar") or t-(p:GetAttribute("PatrolSample") or -100)>.95 then return end
    return pos+V(0,2,0)
end
local function clear(p,a,b)
    local rp=RaycastParams.new()
    rp.FilterDescendantsInstances={p.Character,workspace:FindFirstChild("MidtownPatrol")} if Force.region then rp:AddToFilter(Force.region.glass) end
    rp.RespectCanCollide=true
    return not workspace:Raycast(a,b-a,rp)
end
local function tell(p,op,data)
    local remote=Force.remote
    if remote then remote:FireClient(p,"force",op,data) end
end
-- one bullet in the car of player p: what it struck is counted, his own device and everybody near draw it. by: who fired, his device
-- has drawn it already
function Force.mark(p,q,dir,by)
    local share=Force.share and Force.share(p) or 1
    local run=Force.run and Force.run(p) or 1 -- R148: bulletproof tyres
    if q.Y<-.25 and (run==3 or run==2 and math.random()<.5 or share<.8 and math.random()>share) then q=V(q.X,-.04,q.Z) end -- R98: run-flat tyres: the bullet leaves a mark on the door instead
    local code,kind,wheel=Force.vehicleHit(p:GetAttribute("PatrolDamage") or 0,q,p:GetAttribute("PatrolMid")==true)
    p:SetAttribute("PatrolDamage",code)
    local remote=Force.remote
    if remote then remote:FireClient(p,"patrolImpact",q,dir,{code,kind,wheel}) end
    if Force.spread then Force.spread(p,q,dir,by) end
    if share<=.5 and Force.ring then Force.ring(p,"B",q) end
    return kind
end
function Force.hit(p,q,dir,damage)
    local hp=math.max(0,(p:GetAttribute("CarHealth") or 100)-damage*(Force.share and Force.share(p) or 1)) -- R89: armour
    Force.mark(p,q,dir)
    p:SetAttribute("CarHealth",hp)
    return hp
end
local function shoot(p,r,from,at,h,chance)
    local hit=math.random()<chance
    local point,q,dir
    if hit and not h then
        local car=C(at)*A(p:GetAttribute("PatrolGrade") or 0,-(p:GetAttribute("PatrolHeading") or 0),0)
        local rel=car:PointToObjectSpace(from)
        local offset=Force.vehicleAim({slot=math.random(0,4)},rel)
        if rel.Y>math.max(math.abs(rel.X),math.abs(rel.Z)) then offset=V(offset.X*.8,2.25,offset.Z*.77) end
        q=offset/V(3.75,2.3,8)
        point=car*offset dir=car:VectorToObjectSpace((point-from).Unit)
    elseif hit then point=at
    else
        local angle=math.random()*math.pi*2
        point=at+V(math.cos(angle)*12,-(h and 2.8 or 1.94),math.sin(angle)*12)
    end
    if not clear(p,from,point) then return end
    tell(p,"shot",{from,point,r.gun or "rifle",not hit})
    if not hit then return end
    if h then Force.region.damagePlayer(p,h,r.body,from)
    elseif Force.hit(p,q,dir,r.damage)==0 then Force.bust(p,"wasted") end
end
Force.volley=shoot
function Force.window(p,from,n)
    local t=os.clock()
    local r=Force.tier(n)
    if not r.gun or typeof(from)~="Vector3" or not (from.Magnitude<1e6) or p:GetAttribute("OnFoot") then return end
    local s=state(p)
    if t<(s.check or 0) or (s.fire.gun==(r.key or r.gun) and t<s.fire.at) then return end
    s.check=t+.07
    local at=target(p,t)
    if not at then return end
    local d=(from-at).Magnitude
    if d<8 or d>r.range+10 or math.abs(from.Y-at.Y)>11 or not clear(p,from,at) then return end
    if not Force.round(s.fire,r,t,math.random,"window") then return end
    shoot(p,r,from,at,nil,Force.accuracy(d,s.speed or 0,true,n,2,false))
end

-- The lock and the blast share the exact same point, including overpasses.
function Force.lock(at,velocity,foot)
    return at+velocity*tank.lead-V(0,foot and 2.85 or 1.93,0)
end
function Force.shellDamage(distance)
    if distance<=4 then return tank.direct end
    if distance>tank.radius then return 0 end
    return tank.near-(tank.near-tank.edge)*(distance-4)/(tank.radius-4)
end
function Force.detonate(f,pos)
    local p=f.p
    tell(p,"blast",pos)
    if not Force.tier(Force.level(p)).tank then return end
    local at,h=target(p,os.clock())
    if not at or not clear(p,pos+V(0,.5,0),at) then return end
    local damage=Force.shellDamage((at-pos).Magnitude)
    if damage<=0 then return end
    if h then Force.region.damagePlayer(p,h,damage,pos)
    elseif Force.hit(p,V(0,-.2,-1),V(0,0,1),damage)==0 then Force.bust(p,"wasted") end
end
function Force.airRound(u,t,random)
    if t<(u.nextShot or 0) then return false end
    u.untilTime=u.untilTime or t+air.duration
    if t>=u.untilTime then
        u.untilTime=nil u.nextShot=t+air.rest+random()*air.jitter
        return false
    end
    u.nextShot=t+air.interval
    return true
end
-- R89: a carrier that stands beside somebody on foot is taken away from the army; the next one needs its time
function Force.take(p,kind,at)
    local s=states[p] local u=s and isTank(kind) and s[kind]
    if not u or u.dead or u.exit or not u.pos or typeof(at)~="Vector3" or (u.pos-at).Magnitude>26 then return false end
    for i,q in ipairs(s.units) do if q==u then table.remove(s.units,i) break end end
    s[kind]=nil s[kind.."Ready"]=os.clock()+150 tell(p,"drop",kind)
    return true
end
function Force.crew(p)
    local s=states[p]
    if s and s.crew then local pos=s.crew s.crew=nil return pos end
end
-- Sweep the actual server rocket segment, clipped at its first world hit.
function Force.rocket(p,k,a,b)
    if k~="rocket" or not states[p] then return end
    local s=states[p]
    local nearest,point,unit=math.huge
    local d=b-a
    if d.Magnitude<.001 then return end
    for _,u in ipairs(s.units or {}) do
        if not u.dead and not u.exit and u.pos then
            local center=u.pos+V(0,isTank(u.kind) and 3.8 or 0,0)
            local length=math.clamp((center-a):Dot(d.Unit),0,d.Magnitude)
            local hit=a+d.Unit*length
            if (hit-center).Magnitude<(isTank(u.kind) and 7 or 6) and length<nearest then
                nearest,unit,point=length,u,hit
            end
        end
    end
    if not unit then return end
    unit.hits=(unit.hits or 0)+1
    if unit.hits>=unit.spec.hits then Force.fell(p,s,unit) end
    return point
end
function Force.fell(p,s,unit)
    unit.dead=os.clock() unit.lock=nil Force.ladder[p]=nil
    s[unit.kind.."Ready"]=unit.dead+unit.spec.replace
    if isTank(unit.kind) then s.crew=unit.pos end
    tell(p,"down",unit.kind) if Force.downed then pcall(Force.downed,p,unit.kind) end
end
-- R159: bullets reach the helicopter too. a: the muzzle, dir, len: as far as the bullet flew, damage, fade(distance). Answers 1 (hit) or 3 (shot down), and where
function Force.shot(p,a,dir,len,damage,fade)
    local s=states[p] local u=s and s.air if not u or u.dead or not u.pos then return end
    local c=u.pos+V(0,1.5,0) local l=(c-a):Dot(dir) if l<=0 or l>len then return end local at=a+dir*l if (at-c).Magnitude>9.5 then return end
    u.hp=(u.hp or air.hp)-damage*(fade and fade(l) or 1)
    if u.hp<=0 then Force.fell(p,s,u) return 3,at end
    if u.hp<air.hp*.5 and not u.smoke then u.smoke=true tell(p,"smoke","air") end
    return 1,at
end
local function road(net,r,x)
    local px,pz,dx,dz=net.at(r,x)
    local e,_,along=Force.region.near(px,pz)
    return V(px,e and e.a.y+e.grade*along or 0,pz),V(dx,0,dz)
end
local function hidden(p,s,at,pos)
    local d=pos-at
    return d.Magnitude>65 and (s.view and s.view:Dot(d.Unit)<.22 or not clear(p,at+V(0,6,0),pos+V(0,7,0)))
end
-- Special units and wrecks leave the map only where the player cannot see it. The last limit is for a player who never looks away.
local function mayLeave(p,s,u,t,at,since,after,last)
    local e=t-since
    if e<after then return false end
    return not u.pos or e>last or Force.excluded(p) or hidden(p,s,at,u.pos) or (u.pos-at).Magnitude>(u.kind=="air" and 1400 or 750)
end
Force.mayLeave=mayLeave
local function apart(s,u,point) for _,o in ipairs(s.units or {}) do if o~=u and o.pos and isTank(o.kind) and (o.pos-point).Magnitude<130 then return false end end return true end
local function roadEntry(p,s,u,at)
    local net=Force.net
    local e,x,dx,dz=net.locate(at.X,at.Z)
    if not e then return end
    local forward=s.speed>5 and s.velocity.Unit or s.view or V(dx,0,dz)
    local sign=forward:Dot(V(dx,0,dz))<0 and -1 or 1
    for _,distance in ipairs({480,590,365,670,250}) do
        local along=e.s0+x+distance*sign
        if e.road.closed or along>=0 and along<=e.road.len then
            local point,axis=road(net,e.road,along)
            if hidden(p,s,at,point) and apart(s,u,point) then
                u.road=e.road u.x=along u.sign=-sign u.pos=point u.axis=-axis*sign
                u.stop=distance-115 u.snap=true u.back=nil
                return true
            end
        end
    end
    -- A straight unobstructed avenue can occupy the entire view. Use a
    -- cross street at an intersection ahead, then roll into that intersection.
    for _,node in ipairs(net.nodes) do
        local offset=V(node.x-at.X,0,node.z-at.Z)
        if offset.Magnitude<600 and offset:Dot(forward)>105 and offset:Dot(forward.Unit)>.85*offset.Magnitude then
            for _,link in ipairs(node.links) do
                local r=link.road
                local start=link.s0+(link.a==node and 0 or link.len)
                local side=link.a==node and 1 or -1
                local dist=math.min(240,link.len*.9)
                local point,axis=road(net,r,start+dist*side)
                if hidden(p,s,at,point) and apart(s,u,point) then
                    u.road=r u.x=start+dist*side u.sign=-side u.pos=point u.axis=-axis*side
                    u.stop=dist u.snap=true u.back=nil
                    return true
                end
            end
        end
    end
    return false
end
local function moveTank(p,s,u,t,dt,at,h,active)
    if not u.pos or not u.exit and not u.lock and (u.pos-at).Magnitude>700 and hidden(p,s,at,u.pos) then
        if t<(u.retry or 0) then return end
        u.retry=t+.65
        if not roadEntry(p,s,u,at) then return end
    end
    local dist=(u.pos-at).Magnitude
    if not u.lock and (u.exit or u.stop>0 and dist>90) then
        local step=math.min(tank.speed*dt,u.exit and math.huge or u.stop)
        local nextX=u.x+u.sign*step
        if u.road.closed or nextX>=0 and nextX<=u.road.len then
            u.x=nextX u.stop-=step
            local point,axis=road(Force.net,u.road,u.x)
            u.pos=point u.axis=axis*u.sign*(u.back and -1 or 1)
        else u.stop=0 end
    end
    local muzzle=u.pos+V(0,6.6,0)
    if not active or dist<tank.min or dist>tank.range then
        if u.lock then tell(p,"cancel",u.kind) u.lock=nil end
    elseif u.lock then
        if t>=u.when then
            if clear(p,muzzle,u.lock+V(0,.4,0)) and clear(p,muzzle,at) then
                Force.blast({p=p,force=true},u.lock)
            else tell(p,"cancel",u.kind) end
            u.lock=nil u.nextShot=t+tank.rest+math.random()*tank.spread
        end
    elseif t>=(u.nextShot or 0) then
        u.nextShot=t+.35
        local aim=Force.lock(at,s.velocity,h~=nil)
        if (aim-u.pos).Magnitude>=tank.min and clear(p,muzzle,at) and clear(p,muzzle,aim+V(0,.4,0)) then
            u.lock=aim u.when=t+tank.warning
            tell(p,"lock",{aim,u.kind})
        end
    end
end
local function moveAir(p,s,u,t,dt,at,h,active)
    local angle=t*.32
    local goal=at+V(math.sin(angle)*89,0,math.cos(angle)*89)
    if not u.pos then
        local eye=s.view or V(0,0,1)
        local horizontal=V(eye.X,0,eye.Z)
        u.pos=at-(horizontal.Magnitude>.01 and horizontal.Unit or V(0,0,1))*360+V(0,300,0)
        u.snap=true
    end
    if u.exit then goal=u.pos+u.axis*300 end
    local flat=V(goal.X-u.pos.X,0,goal.Z-u.pos.Z)
    -- below the roofs ahead it slows down and climbs first
    local pace=165*math.clamp(1-((u.roof or 0)-u.pos.Y)/130,.12,1)
    local nextPos=u.pos+flat*math.min(1,dt*pace/math.max(.1,flat.Magnitude))
    if t>=(u.roofAt or 0) then
        -- One broad phase, only for the helicopter. Margin covers travel until next scan.
        u.roofAt=t+.4 u.roof=at.Y+109
        for _,part in ipairs(workspace:GetPartBoundsInBox(C(nextPos.X,530,nextPos.Z),V(540,980,540))) do
            if part.CanCollide and part.Position.Y<930 then
                u.roof=math.max(u.roof,part.Position.Y+part.Size.Y*.5+25)
            end
        end
    end
    u.pos=V(nextPos.X,u.snap and u.roof or math.clamp(u.roof,u.pos.Y-dt*58,u.pos.Y+dt*95),nextPos.Z)
    if not u.exit then
        local d=at-u.pos
        u.axis=V(d.X,0,d.Z).Magnitude>1 and V(d.Z,0,-d.X).Unit or V(0,0,-1)
    end
    if u.sea and not u.exit then -- R159: over the island: when it has hung there for a while, men come down the rope
        local d=V(at.X-u.pos.X,0,at.Z-u.pos.Z).Magnitude u.over=d<150 and (u.over or t) or nil
        if u.over and t-u.over>6 and t>=(u.ropeAt or 0) then
            local ray=workspace:Raycast(u.pos,V(0,-420,0)) if ray and ray.Position.Y>-1 and ray.Normal.Y>.8 and ray.Position.Y<at.Y+9 then u.ropeAt=t+13 Force.ladder[p]={at=ray.Position,t=os.clock()} s.ropes=(s.ropes or 0)+1 tell(p,"rope",ray.Position) end end
    end
    if active and (at-u.pos).Magnitude<air.range and Force.airRound(u,t,math.random) then
        local from=u.pos+CFrame.lookAt(Vector3.zero,u.axis):VectorToWorldSpace(V(4,0,0))
        if clear(p,from,at) then shoot(p,air,from,at,h,air.accuracy) end
    end
end
local function unitStep(p,s,u,t,dt,at,h,active)
    if u.dead then
        if u.kind=="air" then
            local fall=V(0,-dt*(12+(t-u.dead)*54),0)
            local hit=workspace:Raycast(u.pos,fall)
            u.pos+=fall
            if hit or u.pos.Y<0 or t-u.dead>8 then tell(p,"crash",hit and hit.Position or u.pos) return false end
        elseif t-u.dead>.8 then return false end -- R134: a tank that burst is gone
    else
        if u.exit and (not u.pos or mayLeave(p,s,u,t,at,u.exit,3,120)) then return false end
        if isTank(u.kind) then moveTank(p,s,u,t,dt,at,h,active)
        else moveAir(p,s,u,t,dt,at,h,active) end
    end
    if u.pos then
        tell(p,"move",{u.kind,u.pos,u.axis,u.lock or at,u.snap==true,u.exit~=nil})
        u.snap=nil
    end
    return true
end
Force.ladder={} -- where the last man came down the rope: {at,t}
local seaTiers={}
function Force.seaTier(n) -- R159: on an island nobody comes by car: from two stars on the helicopter, and nothing else
    local q=seaTiers[n] if q then return q end local base=Force.tiers[n] or Force.tiers[0]
    q=setmetatable({air=n>=2 and setmetatable({delay=n>=4 and 16 or 26,arrivalJitter=6},{__index=air}) or false,tank=false,tank2=false},{__index=base}) seaTiers[n]=q return q
end
function Force.debug(p) return states[p] end -- for the engine tests
function Force.level(p) -- R104: what the squad has ordered counts like stars
    local n,k=p:GetAttribute("Wanted") or 0,p:GetAttribute("SwatPress") return n>0 and type(k)=="number" and math.max(n,k) or n
end
function Force.step(p,t)
    local tier=Force.tier(Force.level(p))
    local s=states[p]
    if not tier.gun and not (s and (s.tank or s.tank2 or s.air)) then
        if s then s.airArrival=nil s.tankArrival=nil s.tank2Arrival=nil s.at=nil s.sample=nil s.fire.gun=nil end
        return
    end
    s=s or state(p)
    local dt=math.clamp(t-(s.last or t),0,.22)
    s.last=t
    local at,h=target(p,t)
    local active=at~=nil local quiet=false
    if not at and Force.region and Force.region.sea and not Force.excluded(p) then local r=p.Character and p.Character:FindFirstChild("HumanoidRootPart") if r and Force.region.sea(r.Position.X,r.Position.Z) then at=r.Position s.at=at quiet=true end end -- who stands on the island with empty hands is looked for as well
    if at and Force.region and Force.region.sea and Force.region.sea(at.X,at.Z) then tier=Force.seaTier(Force.level(p)) if s.air then s.air.sea=true end elseif s.air then s.air.sea=nil end
    if active then
        if not s.sample or t-s.sample>=.25 then
            local delta=(at-(s.at or at))/math.max(.25,t-(s.sample or t))
            s.velocity=delta.Magnitude<380 and delta or Vector3.zero
            s.speed=s.velocity.Magnitude s.at=at s.sample=t
        end
    else at=s.at end
    if not at then return end
    if not tier.air and not (s.air or s.tank or s.tank2) then s.airArrival=nil s.tankArrival=nil s.tank2Arrival=nil return s end
    s.units=s.units or {}
    for _,kind in ipairs({"air","tank","tank2"}) do
        local spec=tier[kind]
        local u=s[kind]
        if spec and not u and (active or quiet and kind=="air") then
            local key=kind.."Arrival"
            s[key]=s[key] or t+spec.delay+math.random()*spec.arrivalJitter
            if t>=math.max(s[key],s[kind.."Ready"] or 0) then
                u={kind=kind,spec=spec} s[kind]=u table.insert(s.units,u)
            end
        elseif not spec then s[kind.."Arrival"]=nil end
        if u and not u.dead then
            if spec then
                if u.back then u.back=nil u.sign=-u.sign end
                u.exit=nil
            elseif not u.exit then
                u.exit=t
                if isTank(kind) and u.sign then u.back=true u.sign=-u.sign end
            end
        end
    end
    for i=#s.units,1,-1 do
        local u=s.units[i]
        if not unitStep(p,s,u,t,dt,at,h,active and not u.exit) then
            tell(p,"drop",u.kind) s[u.kind]=nil table.remove(s.units,i)
        end
    end
    return s
end
function Force.start(store,R,remote,bust,blast,cops)
    Force.remote=remote Force.bust=bust Force.blast=blast Force.region=R
    Force.vehicleHit=cops.vehicleHit Force.vehicleAim=cops.vehicleAim
    Force.net=require(store:WaitForChild("Chase")).graph(R)
    local players=game:GetService("Players")
    players.PlayerRemoving:Connect(function(p) states[p]=nil end)
    task.spawn(function()
        while task.wait(.1) do
            for _,p in ipairs(players:GetPlayers()) do
                local ok,err=pcall(Force.step,p,os.clock())
                if not ok then warn("Force",err) end
            end
        end
    end)
end


-- Assets live in the existing shelf. Only the owner draws pursuing vehicles.
local rs=game and game:GetService("ReplicatedStorage")
local rgb=Color3.fromRGB
local colors={Hull=rgb(37,61,97),Turret=rgb(37,61,97),White=rgb(231,237,240),
    Glass=rgb(79,142,170),Rubber=rgb(22,25,32),Vest=rgb(55,68,85),Rotor=rgb(28,33,45),Tail=rgb(28,33,45)}
local function mesh(src,ref)
    local k=.2/ref.Size.Y
    local p=src:Clone()
    p.Size=src.Size*k p.Color=colors[p.Name] or rgb(65,77,93)
    p.Material=p.Name=="Rubber" and Enum.Material.SmoothPlastic or p.Name=="Vest" and Enum.Material.Fabric or Enum.Material.Metal
    if p.Name=="Glass" then p.Transparency=.46 end
    p.Anchored=true p.CanCollide=false p.CanTouch=false p.CanQuery=false
    p.DoubleSided=true -- the source hull is an open sheet: seen from behind its faces were culled and the car looked transparent
    return p,C((src.Position-ref.Position)*k)*src.CFrame.Rotation
end
function Force.equip(a,gun,store)
    if a.weapon==gun and (a.kit or not gun) then return end
    if a.kit then a.kit:Destroy() a.kit=nil end
    a.weapon=gun
    local handle=a.m.Sidearm
    local old=handle:FindFirstChild("Muzzle") if old then old:Destroy() end
    if not gun then return end
    local shelf=rs:FindFirstChild("NYDAssets")
    if not shelf then return end
    local kit=Instance.new("Folder")
    if not require(store.Guns).dress(kit,handle,shelf,gun,{}) then kit:Destroy() return end
    local src=shelf:FindFirstChild("r68_vest")
    if a.vest and src then
        local v=mesh(src:FindFirstChild("Vest",true),src:FindFirstChild("REF",true))
        local body=a.m.UpperTorso
        v.Color=rgb(math.floor(a.vest/65536)%256,math.floor(a.vest/256)%256,a.vest%256) v.Anchored=false v.Massless=true v.CFrame=body.CFrame*C(0,-.17,0)
        local weld=Instance.new("WeldConstraint",v) weld.Part0=body weld.Part1=v v.Parent=kit
    end
    kit.Name="Service" kit.Parent=a.m a.kit=kit
end
local function hx(n) return rgb(math.floor(n/65536)%256,math.floor(n/256)%256,n%256) end
function Force.outfit(m,look,who) -- who: somebody of module Cast (R144), in his own suit. The rest: the same figure as a patrol officer, a man in a vest, SWAT or a soldier
    local q=Force.looks[look] or Force.looks.police
    local h=m:FindFirstChildOfClass("Humanoid") if h then h.MaxHealth=q.health h.Health=q.health end
    m:SetAttribute("Look",look)
    if not q.cloth and not who then return q end
    if who then q=Force.looks.body end
    local cloth,legs=hx(q.cloth),hx(q.legs)
    local b=m:FindFirstChildOfClass("BodyColors")
    if b then b.TorsoColor3=cloth b.LeftArmColor3=cloth b.RightArmColor3=cloth b.LeftLegColor3=legs b.RightLegColor3=legs end
    for _,p in ipairs(m:GetChildren()) do if p:IsA("BasePart") then
        if p.Name:find("Leg") or p.Name:find("Foot") or p.Name=="LowerTorso" then p.Color=legs elseif p.Name:find("Arm") or p.Name=="UpperTorso" then p.Color=cloth elseif p.Name:find("Hand") then p.Color=rgb(28,29,32) end
    end end
    for _,p in ipairs(m:GetChildren()) do
        if p.Name=="Cap" and q.helmet then local w=p:FindFirstChildOfClass("WeldConstraint") if w then w.Enabled=false end p.Size=V(1.46,.82,1.5) p.CFrame=m.Head.CFrame*C(0,.34,.02) p.Color=hx(q.helmet) p.Material=Enum.Material.SmoothPlastic
            local s=p:FindFirstChildOfClass("SpecialMesh") or Instance.new("SpecialMesh") s.MeshType=Enum.MeshType.Sphere s.Scale=V(1.08,1.3,1.08) s.Parent=p if w then w.Enabled=true end
        elseif p.Name=="Brim" and q.helmet then local w=p:FindFirstChildOfClass("WeldConstraint") if w then w.Enabled=false end p.Size=V(1.2,.3,.2) p.CFrame=m.Head.CFrame*C(0,.16,-.6) p.Color=rgb(24,30,34) p.Material=Enum.Material.Glass p.Reflectance=.25 if w then w.Enabled=true end
        elseif (p.Name=="Cap" or p.Name=="Brim") and q.suit then p.Transparency=1
        elseif (p.Name=="Cap" or p.Name=="Brim") then p.Color=hx(q.legs)
        elseif p.Name=="Badge" and (q.helmet or q.plain) then p.Transparency=1
        elseif p.Name=="Tag" then local g=p:FindFirstChildOfClass("SurfaceGui") local t=g and g:FindFirstChildOfClass("TextLabel") if t then t.Text=q.tag end p.Color=legs end
    end
    local Cast=require(script.Parent.Cast) local face=who and Cast.byId[who] local dressed=Cast.dress(m,face and face.suit or q.wear or "")
    if dressed then for _,n in ipairs({"Belt","Tag"}) do local p=m:FindFirstChild(n) if p then p.Transparency=1 end end end
    if face then m:SetAttribute("Cast",who) if b then b.HeadColor3=hx(face.skin) end local hd=m:FindFirstChild("Head") if hd then hd.Color=hx(face.skin) end pcall(Cast.adorn,m,face,require(script.Parent.Boutique),true) end
    if q.suit and m:FindFirstChild("UpperTorso") and m:FindFirstChild("Head") then -- R91: white shirt, tie, lapels, dark glasses
        local function bit(to,x,y,z,w,h,d,color,turn,mat) local p=Instance.new("Part") p.Name="Suit" p.Size=V(w,h,d) p.Color=hx(color) p.Material=mat or Enum.Material.Fabric p.CanCollide=false p.CanTouch=false p.CanQuery=false p.Massless=true p.CastShadow=false p.TopSurface=Enum.SurfaceType.Smooth p.BottomSurface=Enum.SurfaceType.Smooth
            p.CFrame=to.CFrame*C(x,y,z)*A(0,0,turn or 0) p.Parent=m local j=Instance.new("WeldConstraint") j.Part0=to j.Part1=p j.Parent=p end
        local u,h_=m.UpperTorso,m.Head local z,top=-u.Size.Z/2,u.Size.Y/2
        if not dressed then bit(u,0,top-.46,z-.005,.44,.9,.03,0xF2F3F5) bit(u,0,top-.5,z-.025,.13,.86,.03,0x5E1220) for _,s in ipairs({-1,1}) do bit(u,s*.23,top-.5,z-.03,.2,1.04,.05,0x111317,s*.26) end bit(u,.52,top-.42,z-.012,.3,.07,.03,0xF2F3F5) end
        if face and face.glasses then return q end
        local e=-math.min(h_.Size.Z,1.2)/2 bit(h_,0,.14,e-.05,1.04,.07,.05,0x0B0C0E,0,Enum.Material.SmoothPlastic) for _,s in ipairs({-1,1}) do bit(h_,s*.26,.09,e-.05,.42,.24,.06,0x0B0C0E,0,Enum.Material.Glass) bit(h_,s*.6,.14,e+.32,.04,.07,.74,0x0B0C0E,0,Enum.Material.SmoothPlastic) end
    end
    if q.mask then
        local p=Instance.new("Part") p.Name="Mask" p.Size=V(1.24,.52,1.24) p.Color=hx(q.mask) p.Material=Enum.Material.Fabric p.CanCollide=false p.CanTouch=false p.CanQuery=false p.Massless=true p.CFrame=m.Head.CFrame*C(0,-.34,0) p.Parent=m
        local s=Instance.new("SpecialMesh") s.MeshType=Enum.MeshType.Head s.Scale=V(1.02,1,1.02) s.Parent=p
        local w=Instance.new("WeldConstraint") w.Part0=m.Head w.Part1=p w.Parent=p
    end
    return q
end
function Force.gunner(src)
    if rs:FindFirstChild("R68Officer") then return end
    local m=src:Clone()
    m.Name="R68Officer" m.HumanoidRootPart.Anchored=true m.Parent=rs
end
local function sound(part,id,loop)
    local s=Instance.new("Sound")
    s.SoundId="rbxassetid://"..id s.Looped=loop s.RollOffMaxDistance=820 s.RollOffMinDistance=105
    s.Volume=loop and .47 or 1 s.Parent=part s:Play()
    return s
end
local function badge(p,face,text)
    local g=Instance.new("SurfaceGui",p) g.Face=face g.MaxDistance=185
    local label=Instance.new("TextLabel",g)
    label.Size=UDim2.fromScale(.44,.22) label.Position=UDim2.fromScale(.28,.11)
    label.Font=Enum.Font.GothamBlack label.TextScaled=true label.Text=text
    label.TextColor3=rgb(226,226,204) label.BackgroundColor3=p.Color label.BorderSizePixel=0
end
local function visual(kind,parent)
    if kind=="tank2" then kind="tank" end
    local shelf=rs:FindFirstChild("NYDAssets")
    local src=shelf and shelf:FindFirstChild("r68_"..kind)
    local ref=src and src:FindFirstChild("REF",true)
    if not ref then return end
    local u={model=Instance.new("Model"),parts={},frames={},rel={},spin=0,pitch=0,yaw=0}
    u.model.Name="Patrol_"..kind
    for _,obj in ipairs(src:GetDescendants()) do
        if obj:IsA("MeshPart") and obj~=ref then
            local p,cf=mesh(obj,ref)
            p.CFrame=C(0,-500,0) p.Parent=u.model u[p.Name]=p
            table.insert(u.parts,p) table.insert(u.rel,cf)
        end
    end
    if kind=="air" then
        local lamp=Instance.new("Attachment",u.Hull)
        local spot=Instance.new("SpotLight",lamp)
        spot.Range=60 spot.Angle=46 spot.Brightness=6 spot.Shadows=false
        u.lamp=lamp u.spot=spot
        -- Roblox lights have a short range. Light the unobstructed pool on the road too.
        local base=Instance.new("Part") base.Anchored=true base.CanCollide=false base.CanTouch=false base.CanQuery=false
        base.Transparency=1 base.Size=V(.2,.2,.2) base.Parent=u.model
        local pool=spot:Clone() pool.Range=43 pool.Angle=65 pool.Brightness=5 pool.Parent=base
        u.pool=pool
        sound(u.Hull,77500187730385,true)
        local template=rs:FindFirstChild("R68Officer")
        if template then
            local m=template:Clone()
            Force.equip({m=m,vest=0x15171A},"rifle",rs.Apex)
            m.Sidearm.Transparency=1
            for _,p in ipairs(m:GetDescendants()) do
                if p:IsA("BasePart") then p.CanCollide=false p.CanTouch=false p.CanQuery=false p.Massless=true end
                if p:IsA("Motor6D") and p.Name=="RightShoulder" then u.shoulder=p u.rest=p.C0 end
            end
            m.Parent=u.model u.gunner=m
        end
    else
        for _,p in ipairs(u.parts) do if p.Name=="Hull" or p.Name=="Turret" then p.Color=rgb(76,83,56) elseif p.Name=="White" then p.Color=rgb(196,192,164) elseif p.Name=="Gun" or p.Name=="Sight" then p.Color=rgb(48,51,42) end end
        badge(u.Hull,Enum.NormalId.Right,"АРМИЯ") badge(u.Hull,Enum.NormalId.Left,"АРМИЯ")
        -- Solid for people and bullets: three plain boxes inside the armour travel with it.
        for _,b in ipairs({{V(8.6,3.4,21.6),V(0,4.1,0)},{V(8.2,1.8,17.6),V(0,1.7,0)},{V(4.6,1.7,5.2),V(0,6.5,-2.6)}}) do
            local p=Instance.new("Part") p.Name="Armour" p.Size=b[1] p.Transparency=1 p.CastShadow=false p.Material=Enum.Material.Metal
            p.Anchored=true p.CanTouch=false p.CanCollide=true p.CanQuery=true p.CFrame=C(0,-500,0) p.Parent=u.model
            table.insert(u.parts,p) table.insert(u.rel,C(b[2]))
        end
    end
    u.model.Parent=parent
    return u
end
local function ring(pos,parent)
    local p=Instance.new("Part")
    p.Name="Предупреждение" p.Size=V(28,.04,28) p.Transparency=1 p.Anchored=true
    p.CanCollide=false p.CanTouch=false p.CanQuery=false p.CFrame=C(pos+V(0,.08,0)) p.Parent=parent
    local gui=Instance.new("SurfaceGui",p) gui.Face=Enum.NormalId.Top gui.CanvasSize=Vector2.new(256,256)
    local disc=Instance.new("Frame",gui) disc.Position=UDim2.fromScale(.03,.03) disc.Size=UDim2.fromScale(.94,.94)
    disc.BackgroundColor3=rgb(255,35,24) disc.BackgroundTransparency=.77
    local corner=Instance.new("UICorner",disc) corner.CornerRadius=UDim.new(1,0)
    local edge=Instance.new("UIStroke",disc) edge.Thickness=6 edge.Color=rgb(255,44,28)
    sound(p,120498989241740,false)
    game:GetService("Debris"):AddItem(p,2.1)
    return p
end
local function rotate(pivot,rotation) return C(pivot)*rotation*C(-pivot) end
-- Participate in the same local obstacle list and impact solver as roadblocks.
function Force.obstacle(street,things,D,v,foot)
    local f=street.force if not f then return end
    for _,k in ipairs({"tank","tank2"}) do if f[k] then Force.obstacleOf(f[k],things,D,v,foot) end end
end
function Force.obstacleOf(u,things,D,v,foot)
    local pos=u.frame.Position
    local axis=u.frame.LookVector
    local box=u.box or {kind=0,mass=13800,extra=3,cool=0,wreck=true,velocity=0}
    u.box=box
    box.x,box.y,box.z,box.yaw=pos.X,pos.Y,pos.Z,math.atan2(axis.X,-axis.Z)
    things[#things+1]=box
    if not foot and math.abs(v.y-pos.Y)<6 and (pos.X-v.x)^2+(pos.Z-v.z)^2<26^2 then
        D.contact(v,box,0,0)
    end
end
local function pose(u,dt,t)
    local tankUnit=u.Turret~=nil
    local cf=u.frame:Lerp(u.goal,1-math.exp(-dt*15))
    u.frame=cf
    local tur,gun,rotor,tail
    if tankUnit then
        local aim=cf:PointToObjectSpace(u.aim)-V(0,6.52,-2.6)
        local yaw=math.atan2(-aim.X,-aim.Z)
        local delta=(yaw-u.yaw+math.pi)%(2*math.pi)-math.pi
        u.yaw+=math.clamp(delta,-dt*2.7,dt*2.7)
        u.pitch+=(math.clamp(math.atan2(aim.Y,math.max(1,Vector2.new(aim.X,aim.Z).Magnitude)),-.23,.43)-u.pitch)*math.min(1,dt*6)
        tur=rotate(V(0,6.52,-2.6),A(0,u.yaw,0))
        gun=tur*rotate(V(0,6.52,-3.59),A(u.pitch,0,0))
    else
        u.spin+=dt*(u.down and 6 or 31)
        rotor=A(0,u.spin,0)
        tail=rotate(V(-1.5,2.7,21.24),A(u.spin*1.6,0,0))
        cf*=u.down and A(.35,u.spin*.6,.43) or A(-.07,0,.1)
    end
    for i,p in ipairs(u.parts) do
        local rot=(p==u.Gun and gun) or ((p==u.Turret or p==u.Sight) and tur) or (p==u.Rotor and rotor) or (p==u.Tail and tail)
        u.frames[i]=cf*(rot and rot*u.rel[i] or u.rel[i])
    end
    workspace:BulkMoveTo(u.parts,u.frames,Enum.BulkMoveMode.FireCFrameChanged)
    if u.gunner then
        local pivot=cf*C(2.84,-.58,.8)
        local dir=pivot:PointToObjectSpace(u.aim)
        u.gunner:PivotTo(pivot*A(0,-math.pi/2,0))
        if u.shoulder then u.shoulder.C0=u.rest*A(1.48+math.atan2(dir.Y,math.max(1,dir.X)),0,0) end
    end
    if u.lamp and t>=(u.lightAt or 0) then
        u.lightAt=t+.15
        local clock=game:GetService("Lighting").ClockTime
        local night=(clock>=18 or clock<6) and not u.down and not u.exit
        u.spot.Enabled=night
        u.pool.Enabled=night and u.clear==true
        if night then
            local from=cf*V(0,-4,-4)
            u.lamp.CFrame=u.Hull.CFrame:ToObjectSpace(CFrame.lookAt(from,u.aim))
            u.pool.Parent.CFrame=CFrame.lookAt(u.aim+(from-u.aim).Unit*32,u.aim)
        end
    end
end
function Force.client(G,street,chase,parent)
    local m={time=0}
    m.warn={}
    local function cancel(only)
        for k,q in pairs(m.warn) do if not only or k==only then q:Destroy() m.warn[k]=nil end end
    end
    function m.event(op,data)
        if op=="move" then
            local kind,pos,axis,aim,snap,exit=table.unpack(data,1,6)
            if m.burst and os.clock()-(m.burst[kind] or -9)<3 then return end -- R134
            local u=m[kind] or visual(kind,parent)
            if not u then return end
            m[kind]=u u.goal=CFrame.lookAt(pos,pos+axis) u.aim=aim u.exit=exit
            if snap or not u.frame then u.frame=u.goal end
        elseif op=="drop" then
            if m.burst then m.burst[data]=nil end
            if m[data] then m[data].model:Destroy() m[data]=nil end
            if isTank(data) then cancel(data) end
        elseif op=="shot" then
            if street.windowShot then street.windowShot(table.unpack(data)) end
        elseif op=="blast" or op=="crash" then
            if op=="blast" then cancel() end
            if G.boom then G.boom.fire(data,14) end
        elseif op=="down" then
            if isTank(data) then cancel(data) end
            local u=m[data]
            if u then u.down=true if G.boom then G.boom.burn(u.Hull,nil,17) end end
            if u and isTank(data) and G.boom then -- R134: like every other vehicle: a blast, a second one, and only pieces are left
                G.boom.fire(u.frame and u.frame.Position+V(0,4,0) or u.Hull.Position,14,{car=true,whole=true})
                task.delay(.55,function() if m[data]~=u then return end m.burst=m.burst or {} m.burst[data]=os.clock() G.boom.gone(nil,u.Hull.CFrame) u.model:Destroy() m[data]=nil end)
            end
        elseif op=="smoke" then local u=m[data] if u and G.boom then G.boom.burn(u.Hull,C(0,2,3),40) end -- R159
        elseif op=="rope" then local u=m.air if u and u.frame then local r=Instance.new("Part") r.Anchored=true r.CanCollide=false r.CanTouch=false r.CanQuery=false r.CastShadow=false r.Color=rgb(28,28,30) r.Material=Enum.Material.Fabric r.Name="Rope" r.Parent=u.model or parent
            task.spawn(function() local t0=os.clock() while os.clock()-t0<2.6 and u.frame and r.Parent do local a=u.frame.Position local b=data local k=math.min(1,(os.clock()-t0)/.5) b=a:Lerp(b,k) r.Size=V(.22,.22,(a-b).Magnitude) r.CFrame=CFrame.lookAt((a+b)/2,b+V(.01,0,0)) task.wait() end r:Destroy() end) end
        elseif op=="lock" then cancel(data[2]) m.warn[data[2]]=ring(data[1],parent)
        elseif op=="cancel" then cancel(data) end
    end
    function m.tick(dt,tx,tz,n)
        if not m.air and not m.tank and not m.tank2 then return end
        m.time+=dt
        local u=m.air
        if u then
            pose(u,dt,m.time)
            if not u.down and not u.exit and (Force.tier(n).air or n>0) and m.time>=(m.lookAt or 0) then
                m.lookAt=m.time+.5 u.clear=street.visibleFrom(u.frame.Position,u.model)
                if u.clear and m.time>=(m.seenAt or 0) then chase.spot() m.seenAt=m.time+2 end
            end
        end
        if m.tank then pose(m.tank,dt,m.time) end
        if m.tank2 then pose(m.tank2,dt,m.time) end
    end
    return m
end
return Force
