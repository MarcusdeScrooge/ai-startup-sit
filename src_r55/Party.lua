-- R151. Things to do with whoever is in the city, friends or strangers, and alone as well.
-- 1. Whoever is beaten on foot while somebody else is near does not go at once: he sits on the ground for some seconds, nobody can hurt him
--    any more, and anybody but the one who beat him may help him up. With nobody near all is as before.
-- 2. The golden case. Every ten minutes it stands somewhere in the city. Whoever carries it is paid by the second and is on everybody's map;
--    whoever stays beside him for three seconds has it. Those of one gang do not take it from each other, those near the bearer get half.
--    Alone in the city it is the police that hunt the bearer.
-- 3. A race out of nothing. Two or more cars stand side by side: one asks, the others press, three, two, one. The finish is a mile away,
--    everybody chooses his own way. No stakes: the city pays.
-- The server decides everything here: who sits, who holds, who was first, who is paid.
local Party={}
local V,C,A=Vector3.new,CFrame.new,CFrame.Angles
local floor,ceil,min,max,clamp,abs=math.floor,math.ceil,math.min,math.max,math.clamp,math.abs
Party.LIE,Party.NEAR,Party.HOLD,Party.UP,Party.AGAIN=14,130,2.2,45,10 -- seconds on the ground, how near a helper must be, seconds to lift, life afterwards, seconds until it can happen again
Party.THANKS,Party.PAIR=250,600 -- for whoever helped, once in ten minutes for the same two
Party.CASE={first=260,pause={540,800},stay=300,time=180,rate=45,each=5,win=3000,part=.5,grab=3,safe=4,car=28,foot=9,mixed=14,near=100,move=26}
Party.RACE={near=60,slow=22,ask=9,count=4,time=200,far={1100,2300},win=1200,more=300,rest=400,mark=42,again=600,early=34}
local function rgb(h) return Color3.fromRGB(floor(h/65536)%256,floor(h/256)%256,h%256) end
local function cash(n) return "$"..tostring(floor(n)):reverse():gsub("(%d%d%d)","%1,"):reverse():gsub("^,","") end
local function clock_(n) n=max(0,floor(n)) return string.format("%d:%02d",floor(n/60),n%60) end
Party.cash=cash
local GOLD,RED,GREEN,BLUE=0xFFC24A,0xFF6A4C,0x9BE36C,0x6FC3FF
-- the case, its middle at the origin
function Party.case(parent)
    local m=Instance.new("Model") m.Name="NYDCase"
    local function part(x,y,z,sx,sy,sz,color,mat,ref) local p=Instance.new("Part") p.Anchored=true p.CanCollide=false p.CanQuery=false p.CanTouch=false p.Size=V(sx,sy,sz) p.CFrame=C(x,y,z) p.Color=rgb(color) p.Material=mat or Enum.Material.Metal p.Reflectance=ref or 0 p.TopSurface=Enum.SurfaceType.Smooth p.BottomSurface=Enum.SurfaceType.Smooth p.CastShadow=false p.Parent=m return p end
    m.PrimaryPart=part(0,0,0,2.5,1.62,.62,0xD9A63A,nil,.16)
    part(0,0,0,2.56,1.68,.07,0x6E4E16) part(0,.2,0,2.53,.06,.66,0xF3CF72,nil,.2) part(0,-.42,0,2.53,.06,.66,0xF3CF72,nil,.2)
    for _,x in ipairs({-1,1}) do for _,y in ipairs({-1,1}) do part(x*1.17,y*.73,0,.24,.24,.68,0x8A6420,nil,.1) end part(x*.62,.74,.02,.3,.2,.7,0xE9EDF0,nil,.25) part(x*.42,.98,0,.12,.34,.16,0x4A3410) end
    part(0,1.12,0,.96,.14,.2,0x4A3410,Enum.Material.Leather)
    m.Parent=parent return m
end
-- ================================================================================================ the server
-- c: R,store,players(),place(p),rootOf(p) -> root,humanoid;stars(p),wanted(p,n),officer(p),Economy,mates(p,q),last(p) -> {p=,t=},keep(p) (who beat
-- him stays known),note(p,text),event(p,kind),near(at) -> cf beside a road,quiet() -> true while something else is going on,now(),clock(),rnd,manual
function Party.server(c)
    local S={down={},again={},pairs={},grab={},paid={}} local rnd=c.rnd or Random.new() local now=c.now or os.clock local clock=c.clock or function() return workspace:GetServerTimeNow() end
    local K,Q=Party.CASE,Party.RACE local Http=game:GetService("HttpService")
    local net=Instance.new("RemoteEvent") net.Name="PartyNet" net.Parent=c.store
    local function tell(p,...) net:FireClient(p,...) end
    local function all(...) for _,p in ipairs(c.players()) do tell(p,...) end end S.tell=tell
    local function away(p) return p:GetAttribute("InApartment") or p:GetAttribute("InParking") or p:GetAttribute("InStore") or p:GetAttribute("Studio") or p:GetAttribute("Jail") or p:GetAttribute("InScene") or p:GetAttribute("GuestVisit") or p:GetAttribute("Room") end
    local function once(a,b,rest) local k=min(a.UserId,b.UserId)..":"..max(a.UserId,b.UserId)..":"..rest if (S.pairs[k] or -1e9)>now()-Party.PAIR then return false end S.pairs[k]=now() return true end
    -- ---------- 1. on the ground
    function S.helper(p,foe) -- is anybody near who could help
        local at=c.place(p) if not at then return end
        for _,q in ipairs(c.players()) do if q~=p and q~=foe and not S.down[q] and not away(q) then local a=c.place(q) if a and (a-at).Magnitude<Party.NEAR then return q end end end
    end
    function S.fall(p,h) -- the last blow: true if he sits down instead of going
        if S.down[p] then return true end
        local ch=h.Parent local r=ch and ch:FindFirstChild("HumanoidRootPart") local t=now()
        if not r or p:GetAttribute("OnFoot")~=true or away(p) or p:GetAttribute("Ride") or p:GetAttribute("El") or r.Anchored or (S.again[p] or -1e9)>t then return false end
        local k=c.last(p) local foe=k and k.p if not S.helper(p,foe) then return false end
        local ray=RaycastParams.new() ray.FilterType=Enum.RaycastFilterType.Exclude ray.FilterDescendantsInstances={ch} local hit=workspace:Raycast(r.Position,V(0,-9,0),ray) if not hit then return false end
        S.down[p]={ch=ch,h=h,r=r,t=t,till=t+Party.LIE,foe=foe}
        h.Health=1 h:UnequipTools() local _,yaw=r.CFrame:ToOrientation() r.AssemblyLinearVelocity=Vector3.zero r.Anchored=true r.CFrame=C(r.Position.X,hit.Position.Y+1.5,r.Position.Z)*A(0,yaw,0) h.Sit=true
        local q=Instance.new("ProximityPrompt") q.Name="Lift" q.ActionText="Поднять" q.ObjectText=p.DisplayName q.HoldDuration=Party.HOLD q.MaxActivationDistance=9 q.RequiresLineOfSight=false q.Style=Enum.ProximityPromptStyle.Custom q.KeyboardKeyCode=Enum.KeyCode.E q.GamepadKeyCode=Enum.KeyCode.ButtonY q.Parent=r
        q.Triggered:Connect(function(o) S.lift(p,o) end) S.down[p].prompt=q
        p:SetAttribute("Down",clock()+Party.LIE)
        if foe and foe.Parent then tell(foe,"beat",p.DisplayName,Party.LIE) end
        for _,o in ipairs(c.players()) do local a=o~=p and o~=foe and c.place(o) if a and (a-r.Position).Magnitude<420 then tell(o,"hurt",p.DisplayName,c.mates(p,o)==true) end end
        S.lose(p,foe) return true
    end
    local function rise(p,o) S.down[p]=nil p:SetAttribute("Down",nil) if o.prompt then o.prompt:Destroy() end end
    function S.lift(p,q) -- q helps p
        local o=S.down[p] if not o or q==p or S.down[q] or q==o.foe or not q:GetAttribute("OnFoot") then if o and q==o.foe then c.note(q,"ВЫ САМИ ЕГО ВЫВЕЛИ ИЗ СТРОЯ") end return end
        local r=c.rootOf(q) if not r or (r.Position-o.r.Position).Magnitude>13 or o.h.Health<=0 then return end
        rise(p,o) S.again[p]=now()+Party.AGAIN local f=Instance.new("ForceField") f.Visible=false f.Parent=o.ch task.delay(2.6,function() f:Destroy() end)
        o.h.Sit=false o.r.CFrame=o.r.CFrame+V(0,1.7,0) o.r.Anchored=false o.h.Health=max(Party.UP,o.h.Health) p:SetAttribute("Armor",max(p:GetAttribute("Armor") or 0,10))
        local pay=once(p,q,"lift") if pay then c.Economy.add(q,Party.THANKS,"help") if c.event then c.event(q,"help") end end
        tell(q,"lifted",p.DisplayName,pay and Party.THANKS or nil) tell(p,"up",q.DisplayName) return true
    end
    function S.finish(p) -- nobody came
        local o=S.down[p] if not o then return end rise(p,o) S.again[p]=now()+2 if o.ch~=p.Character or o.h.Health<=0 then return end
        if o.foe and c.keep then c.keep(p) end o.r.Anchored=false o.h.Health=0 return true
    end
    -- ---------- 2. the case
    S.next=now()+K.first S.count=0
    function S.show()
        local k=S.case workspace:SetAttribute("NYDCase",k and Http:JSONEncode({x=k.at and floor(k.at.X*10)/10,y=k.at and floor(k.at.Y*10)/10,z=k.at and floor(k.at.Z*10)/10,u=k.p and k.p.UserId or nil,n=k.p and k.p.DisplayName or nil,e=k.p and clock()+(K.time-k.held) or clock()+(k.leave-now()),s=k.p and clock()+max(0,k.safe-now()) or nil}) or nil)
    end
    local function floor_(at) local ray=RaycastParams.new() ray.FilterType=Enum.RaycastFilterType.Exclude local out={} for _,p in ipairs(c.players()) do if p.Character then out[#out+1]=p.Character end end ray.FilterDescendantsInstances=out local hit=workspace:Raycast(at+V(0,3,0),V(0,-40,0),ray) return hit and hit.Position.Y or at.Y-2 end
    function S.call(at)
        if S.case then return end
        if not at then
            local list={} for _,p in ipairs(c.players()) do local a=c.place(p) if a and not away(p) and a.Y<120 then list[#list+1]=a end end
            if #list==0 then return end local cf=c.near(list[rnd:NextInteger(1,#list)]) if not cf then return end at=cf.Position-V(0,3.3,0)
        end
        S.case={at=at,held=0,leave=now()+K.stay,safe=0,free=0} S.count+=1 S.show() all("case") return S.case
    end
    function S.close(why) local k=S.case if not k then return end S.case=nil table.clear(S.grab) for _,p in ipairs(c.players()) do p:SetAttribute("Grab",nil) p:SetAttribute("Grabbed",nil) end S.show() S.next=now()+rnd:NextInteger(K.pause[1],K.pause[2]) if why then all("caseend",why) end end
    local function rivals(p) local n=0 for _,q in ipairs(c.players()) do if q~=p and not c.mates(p,q) and not away(q) then n+=1 end end return n end
    function S.take(p,from)
        local k=S.case if not k or k.p==p then return end local t=now()
        k.p=p k.at=c.place(p) k.was=k.at k.safe=t+K.safe k.beat=t+K.each k.mark=k.at k.sum=0 k.alone=rivals(p)==0 k.mine=0 table.clear(S.grab) for _,q in ipairs(c.players()) do q:SetAttribute("Grab",nil) q:SetAttribute("Grabbed",nil) end
        if not c.officer(p) then local want=k.alone and 2 or 1 if c.stars(p)<want then c.wanted(p,want-c.stars(p)) end end
        S.show() tell(p,"casemine",K.rate,k.alone) for _,q in ipairs(c.players()) do if q~=p then tell(q,"casehas",p.DisplayName,from and from.DisplayName or nil,q==from,c.mates(p,q)==true) end end return true
    end
    function S.lose(p,by) -- it falls where he is
        local k=S.case if not k or k.p~=p then return end local at=k.was or k.at or c.place(p) k.p=nil k.at=at and V(at.X,floor_(at),at.Z) or k.at k.free=now()+2 k.leave=now()+K.stay*.5 p:SetAttribute("Grabbed",nil) table.clear(S.grab) for _,q in ipairs(c.players()) do q:SetAttribute("Grab",nil) end S.show() all("casefell",p.DisplayName) return true
    end
    local function reach(p,q) local a,b=p:GetAttribute("OnFoot")==true,q:GetAttribute("OnFoot")==true return a and b and K.foot or not a and not b and K.car or K.mixed end
    function S.hunt(dt)
        local k=S.case if not k then return end local t=now()
        if not k.p then
            if t>=k.leave then return S.close("late") end if t<k.free then return end
            local best,who for _,p in ipairs(c.players()) do local a=not away(p) and not S.down[p] and c.place(p) if a then local on=p:GetAttribute("OnFoot")==true local d=V(a.X-k.at.X,0,a.Z-k.at.Z).Magnitude if d<(on and 5.5 or 13) and abs(a.Y-k.at.Y)<9 then
                k.stood=k.stood or {} local s=k.stood[p] local still=on or s and (s-a).Magnitude<4 k.stood[p]=a if still and (not best or d<best) then best,who=d,p end end end end
            if who then S.take(who) end return
        end
        local p=k.p if not p.Parent then k.at=k.was k.p=p S.lose(p) return end
        local a=c.place(p) local _,h=c.rootOf(p) if not a or away(p) or S.down[p] or h and h.Health<=0 or k.was and (a-k.was).Magnitude>260 then S.lose(p) return end
        k.was=a k.held+=dt k.mine+=dt
        if k.held>=K.time then
            c.Economy.add(p,K.win,"case") if c.event then c.event(p,"crate") end tell(p,"casewon",K.win,k.sum) for _,q in ipairs(c.players()) do if q~=p then tell(q,"casekept",p.DisplayName) end end S.close() return
        end
        if t>=k.beat then
            k.beat=t+K.each local moved=(a-k.mark).Magnitude>=K.move k.mark=a
            if moved then local sum=K.rate*K.each k.sum+=sum c.Economy.add(p,sum,"case") tell(p,"casepay",sum,k.sum)
                for _,q in ipairs(c.players()) do local b=q~=p and c.mates(p,q) and not away(q) and c.place(q) if b and (b-a).Magnitude<K.near then c.Economy.add(q,floor(sum*K.part),"case") tell(q,"casepart",floor(sum*K.part)) end end
            else tell(p,"casestill") end
            if k.alone and not c.officer(p) then local want=k.mine>120 and 4 or k.mine>60 and 3 or 2 if c.stars(p)<want then c.wanted(p,want-c.stars(p)) end end
        end
        local top=0
        for _,q in ipairs(c.players()) do if q~=p then
            local b=t>=k.safe and not c.mates(p,q) and not away(q) and not S.down[q] and c.place(q) local g=S.grab[q] or 0
            if b and (b-a).Magnitude<reach(p,q) then g+=dt else g=max(0,g-dt*1.5) end S.grab[q]=g>0 and g or nil q:SetAttribute("Grab",g>0 and min(1,g/K.grab) or nil) top=max(top,g)
            if g>=K.grab then S.take(q,p) return end
        end end
        p:SetAttribute("Grabbed",top>0 and min(1,top/K.grab) or nil)
    end
    -- ---------- 3. a race out of nothing
    S.races={} local seq=0
    function S.free(p) return p.Parent and p:GetAttribute("OnFoot")~=true and p:GetAttribute("NoCar")~=true and not away(p) and not p:GetAttribute("Ride") and not S.of(p) end
    function S.of(p) for _,r in ipairs(S.races) do if r.who[p] then return r end end end
    function S.offer(p)
        if not S.free(p) then return end local at=c.place(p) if not at then return end
        for _,r in ipairs(S.races) do if r.ask and (r.at-at).Magnitude<Q.near*1.4 then return S.join(p,r) end end
        local n=0 for _,q in ipairs(c.players()) do local a=q~=p and S.free(q) and c.place(q) if a and (a-at).Magnitude<Q.near then n+=1 end end if n==0 then c.note(p,"РЯДОМ НЕТ ДРУГОГО ВОДИТЕЛЯ") return end
        local goal,yaw,wide=S.goal(at) if not goal then return end seq+=1 local r={id=seq,at=at,goal=goal,yaw=yaw,wide=wide,who={},n=0,ask=now()+Q.ask,came=0} S.races[#S.races+1]=r S.join(p,r)
        for _,q in ipairs(c.players()) do local a=q~=p and S.free(q) and c.place(q) if a and (a-at).Magnitude<Q.near then tell(q,"raceask",p.DisplayName,r.id,Q.ask) r.asked=(r.asked or 0)+1 end end return r
    end
    function S.join(p,r) if not r or not r.ask or r.who[p] or not S.free(p) then return end local a=c.place(p) if not a or (a-r.at).Magnitude>Q.near*1.6 then return end r.who[p]={at=a} r.n+=1 for q in pairs(r.who) do tell(q,"racein",r.n,p.DisplayName) end if r.asked and r.n>r.asked then r.ask=min(r.ask,now()+.4) end return r end
    function S.goal(at) -- a street one can drive to, a mile away
        local list={} for _,e in ipairs(c.R.edges) do if not e.airport and not e.suburb and not e.hill and not e.jail and e.len>90 and (e.a.y or 0)<3 then local x,z=e.a.x+e.dx*e.len*.5,e.a.z+e.dz*e.len*.5 local d=((x-at.X)^2+(z-at.Z)^2)^.5 if d>Q.far[1] and d<Q.far[2] then list[#list+1]={x=x,z=z,e=e} end end end
        if #list==0 then return end local g=list[rnd:NextInteger(1,#list)] return V(g.x,g.e.a.y or 0,g.z),math.atan2(g.e.dx,g.e.dz),g.e.curb or 18
    end
    local function drop(r) for i,q in ipairs(S.races) do if q==r then table.remove(S.races,i) break end end for p in pairs(r.who) do if p.Parent then p:SetAttribute("Race",nil) end end end
    function S.run(t)
        for _,r in ipairs(table.clone(S.races)) do
            for p in pairs(r.who) do if not p.Parent then r.who[p]=nil r.n-=1 end end
            if r.ask then
                if t>=r.ask then r.ask=nil if r.n<2 then for p in pairs(r.who) do tell(p,"raceoff","НИКТО НЕ СОГЛАСИЛСЯ") end drop(r) continue end
                    r.go=t+Q.count for p,o in pairs(r.who) do o.at=c.place(p) or o.at p:SetAttribute("Race",Http:JSONEncode({i=r.id,x=floor(r.goal.X),y=floor(r.goal.Y*10)/10,z=floor(r.goal.Z),w=r.yaw,c=r.wide,t=clock()+Q.count,n=r.n})) end end
            elseif t<r.go then for p,o in pairs(r.who) do local a=c.place(p) if a and (a-o.at).Magnitude>Q.early then for q in pairs(r.who) do tell(q,"raceoff","ФАЛЬСТАРТ: "..p.DisplayName) end drop(r) break end end
            else
                for p,o in pairs(r.who) do local a=c.place(p)
                    if p:GetAttribute("OnFoot")==true or away(p) then r.who[p]=nil r.n-=1 p:SetAttribute("Race",nil) tell(p,"raceoff","ВЫ СОШЛИ С ЗАЕЗДА")
                    elseif not o.done and a and V(a.X-r.goal.X,0,a.Z-r.goal.Z).Magnitude<Q.mark then
                        r.came+=1 o.done=r.came local sum=0 local foe for q in pairs(r.who) do if q~=p then foe=foe or q end end
                        if r.came==1 then r.winner=p r.fresh=foe and once(p,foe,"race") r.close=t+30 sum=r.fresh and Q.win+Q.more*max(0,r.n-2) or 0 elseif r.fresh then sum=Q.rest end
                        if sum>0 then c.Economy.add(p,sum,"race") end if r.came==1 and c.event then c.event(p,"racewin") end tell(p,"racedone",r.came,sum,floor((t-r.go)*10)/10) for q in pairs(r.who) do if q~=p then tell(q,"racecame",p.DisplayName,r.came) end end p:SetAttribute("Race",nil)
                    end end
                local left=0 for _,o in pairs(r.who) do if not o.done then left+=1 end end
                if left==0 or r.close and t>=r.close or t>=r.go+Q.time or r.n<2 and not r.winner then for p,o in pairs(r.who) do if not o.done then tell(p,"raceoff",r.winner and "ЗАЕЗД ОКОНЧЕН" or r.n<2 and "СОПЕРНИК СОШЁЛ" or "ВРЕМЯ ВЫШЛО") end end drop(r) end
            end
        end
    end
    -- ----------
    function S.tick(dt)
        local t=now()
        for p,o in pairs(S.down) do if not p.Parent then S.down[p]=nil elseif o.ch~=p.Character or o.h.Health<=0 or not p:GetAttribute("OnFoot") then rise(p,o) if o.r.Parent then o.r.Anchored=false end elseif t>=o.till then S.finish(p) end end
        S.run(t)
        if S.case then S.hunt(dt) elseif t>=S.next then if c.quiet and c.quiet() or not S.call() then S.next=t+40 end end
    end
    function S.gone(p) S.lose(p) S.down[p]=nil S.again[p]=nil S.grab[p]=nil end
    local said=setmetatable({},{__mode="k"})
    net.OnServerEvent:Connect(function(p,op,id)
        local t=now() if t-(said[p] or -9)<.3 then return end said[p]=t
        if op=="yield" then local o=S.down[p] if o and t-o.t>1.2 then S.finish(p) end
        elseif op=="race" then S.offer(p) elseif op=="join" then for _,r in ipairs(S.races) do if r.id==id then S.join(p,r) break end end end
    end)
    c.R.fallen=S.fall S.R=c.R
    if not c.manual then task.spawn(function() local at=os.clock() while true do task.wait(.25) local t=os.clock() local ok,err=pcall(S.tick,min(1,t-at)) at=t if not ok and not S.bad then S.bad=true warn("[NYD] party: "..tostring(err)) end end end) end
    return S
end
-- ================================================================================================ the device
-- c: G,R,player,street,flow,store,parent,say(a,b,sec,color),row(text),chime(),character(),car() -> v,rig;cam(),hidden(),input
function Party.client(c)
    local G,player,street,flow=c.G,c.player,c.street,c.flow local Http=game:GetService("HttpService") local K={sum=0} local players=game:GetService("Players") local function who(uid) for _,p in ipairs(players:GetPlayers()) do if p.UserId==uid then return p end end end
    local now_=c.clock or function() return workspace:GetServerTimeNow() end
    local net task.spawn(function() net=c.store:WaitForChild("PartyNet",90) if net then net.OnClientEvent:Connect(function(op,...) if K.on[op] then K.on[op](...) end end) end end)
    function K.send(...) if c.sent then c.sent(...) end if net then net:FireServer(...) end end
    local gui=Instance.new("ScreenGui") gui.Name="NYDParty" gui.ResetOnSpawn=false gui.IgnoreGuiInset=true gui.DisplayOrder=8 gui.Parent=player:WaitForChild("PlayerGui")
    local function round(o,r) local u=Instance.new("UICorner") u.CornerRadius=UDim.new(0,r) u.Parent=o end
    local function text(p,name,x,y,w,h,s,size,col,black) local t=Instance.new("TextLabel") t.Name=name t.BackgroundTransparency=1 t.Position=UDim2.new(0,x,0,y) t.Size=UDim2.new(1,w,0,h) t.Font=black and Enum.Font.GothamBlack or Enum.Font.GothamBold t.Text=s t.TextSize=size t.TextColor3=rgb(col) t.TextTruncate=Enum.TextTruncate.AtEnd t.Parent=p return t end
    -- ---------- hurt: how long there is, and the way out
    local card,left,fill
    local function hurtCard(on)
        if not on then if card then card:Destroy() card=nil end return end if card then return end
        card=Instance.new("Frame") card.Name="Hurt" card.AnchorPoint=Vector2.new(.5,0) card.Position=UDim2.fromScale(.5,.3) card.Size=UDim2.fromOffset(300,112) card.BackgroundColor3=rgb(0x14181E) card.BackgroundTransparency=.1 card.BorderSizePixel=0 card.Parent=gui round(card,16)
        local e=Instance.new("UIStroke") e.Color=rgb(RED) e.Thickness=2 e.Parent=card
        left=text(card,"Left",0,9,0,22,"",17,0xFFFFFF,true) text(card,"Why",8,32,-16,16,"РЯДОМ ЕСТЬ ИГРОК: ОН МОЖЕТ ВАС ПОДНЯТЬ",11,0xC9D2DA)
        fill=Instance.new("Frame") fill.Name="Fill" fill.Position=UDim2.fromOffset(16,54) fill.Size=UDim2.fromOffset(268,6) fill.BackgroundColor3=rgb(RED) fill.BorderSizePixel=0 fill.Parent=card
        local b=Instance.new("TextButton") b.Name="Yield" b.Position=UDim2.fromOffset(16,68) b.Size=UDim2.fromOffset(268,36) b.BackgroundColor3=rgb(0x2A313A) b.BorderSizePixel=0 b.Font=Enum.Font.GothamBlack b.TextSize=13 b.TextColor3=rgb(0xFFFFFF) b.Text="НЕ ЖДАТЬ" b.Modal=true b.Parent=card round(b,10) b.Activated:Connect(function() K.send("yield") end) K.yield=b
    end
    local marks={} -- over the heads of those who wait for help
    local function mark(p,on)
        local g=marks[p] if not on then if g then g:Destroy() marks[p]=nil end return end
        local r=p.Character and p.Character:FindFirstChild("HumanoidRootPart") if not r then return end
        if not g then
            g=Instance.new("BillboardGui") g.Name="Help" g.Size=UDim2.fromOffset(150,38) g.StudsOffsetWorldSpace=V(0,4.4,0) g.LightInfluence=0 g.AlwaysOnTop=true g.MaxDistance=420 g.Parent=gui marks[p]=g
            local f=Instance.new("Frame") f.Size=UDim2.fromScale(1,1) f.BackgroundColor3=rgb(0xC2362A) f.BackgroundTransparency=.12 f.BorderSizePixel=0 f.Parent=g round(f,10) text(f,"A",6,3,-12,17,"НУЖНА ПОМОЩЬ",13,0xFFFFFF,true) text(f,"B",6,19,-12,15,"",12,0xFFE3DE)
        end
        if g.Adornee~=r then g.Adornee=r end g:FindFirstChild("B",true).Text=p.DisplayName.."  •  "..max(0,ceil((p:GetAttribute("Down") or 0)-now_())).." С"
    end
    -- ---------- the case
    local case,model,light,tag
    local function read()
        local s=workspace:GetAttribute("NYDCase") local ok,t=pcall(function() return s and Http:JSONDecode(s) end) t=ok and type(t)=="table" and t or nil
        if t and (not case or t.u~=case.u) then K.sum=0 K.still=nil end case=t if not t and model then model:Destroy() model=nil light=nil tag=nil end
    end
    workspace:GetAttributeChangedSignal("NYDCase"):Connect(read) read()
    function K.case() return case end
    function K.mine() return case~=nil and case.u==player.UserId end
    local tops=setmetatable({},{__mode="k"})
    local function roof(obj) local h=tops[obj] if not h then local ok,cf,size=pcall(function() return obj:GetBoundingBox() end) local p=obj.PrimaryPart h=ok and p and clamp(cf.Y+size.Y/2-p.Position.Y,1.5,9) or 4 tops[obj]=h end return h end
    function K.where() -- the frame of the case and whether it is on the move
        if not case then return end if not case.u then return C(case.x,case.y+1.05,case.z)*A(0,os.clock()*.8,0),false end
        local p=who(case.u) if not p then return end
        if p:GetAttribute("OnFoot")==true then local r=p.Character and p.Character:FindFirstChild("HumanoidRootPart") return r and r.CFrame*C(0,.35,.86) or nil,true end
        local obj if p==player then local _,rig=c.car() obj=rig and rig.body else local a=flow.remote and flow.remote[p.UserId] obj=a and a.obj end
        local q=obj and obj.Parent and obj.PrimaryPart return q and q.CFrame*C(0,roof(obj)+.32,.2)*A(math.pi/2,0,0) or nil,true
    end
    function K.pins(out)
        if case then local cf=K.where() local at=cf and cf.Position or case.x and V(case.x,case.y,case.z) if at then out[#out+1]={key="case",icon="bag",color=GOLD,name=K.mine() and "ЧЕМОДАН У ВАС" or case.u and "ЧЕМОДАН: "..tostring(case.n) or "ЗОЛОТОЙ ЧЕМОДАН",x=at.X,z=at.Z} end end
        local r=K.race() if r then out[#out+1]={key="finish",icon="race",color=0xFFFFFF,name="ФИНИШ",x=r.x,z=r.z} end
        for _,p in ipairs(players:GetPlayers()) do if p~=player and p:GetAttribute("Down") then local r_=p.Character and p.Character:FindFirstChild("HumanoidRootPart") if r_ then out[#out+1]={key="hurt"..p.UserId,icon="pharmacy",color=RED,name="ПОМОЩЬ: "..p.DisplayName,x=r_.Position.X,z=r_.Position.Z} end end end
    end
    -- ---------- the race
    local raw,race
    function K.race() local s=player:GetAttribute("Race") if s~=raw then raw=s local ok,t=pcall(function() return s and Http:JSONDecode(s) end) race=ok and type(t)=="table" and t or nil K.said=nil end return race end
    local gate
    local function arch(r)
        if gate and (not r or gate:GetAttribute("Id")~=r.i) then gate:Destroy() gate=nil end if not r or gate then return end
        gate=Instance.new("Model") gate.Name="NYDFinish" gate:SetAttribute("Id",r.i) local at=C(r.x,r.y or 0,r.z)*A(0,r.w or 0,0) local half=(r.c or 18)+1.5
        local function part(x,y,z,sx,sy,sz,col,mat) local p=Instance.new("Part") p.Anchored=true p.CanCollide=false p.CanQuery=false p.CanTouch=false p.Size=V(sx,sy,sz) p.CFrame=at*C(x,y,z) p.Color=rgb(col) p.Material=mat or Enum.Material.SmoothPlastic p.Parent=gate return p end
        for _,s in ipairs({-1,1}) do part(s*half,8.4,0,1,16.8,1,0x20252B,Enum.Material.Metal) part(s*half,.3,0,2.6,.6,2.6,0x20252B,Enum.Material.Metal) end
        local sail=part(0,14.4,0,half*2-1,4.4,.3,0xF4F4F0,Enum.Material.Fabric) local n=ceil(half*2/2.2) for i=0,n-1 do for j=0,1 do if (i+j)%2==0 then for _,y in ipairs({12.75,15.95}) do part(-half+.5+(i+.5)*(half*2-1)/n,y+(j-.5)*.62,0,(half*2-1)/n,.62,.36,0x15181C) end end end end
        for _,f in ipairs({Enum.NormalId.Front,Enum.NormalId.Back}) do local g=Instance.new("SurfaceGui") g.Face=f g.LightInfluence=.4 g.PixelsPerStud=20 g.SizingMode=Enum.SurfaceGuiSizingMode.PixelsPerStud g.Parent=sail local t=Instance.new("TextLabel") t.BackgroundTransparency=1 t.AnchorPoint=Vector2.new(.5,.5) t.Position=UDim2.fromScale(.5,.5) t.Size=UDim2.fromScale(1,.5) t.Font=Enum.Font.GothamBlack t.Text="ФИНИШ" t.TextScaled=true t.TextColor3=rgb(0x15181C) t.Parent=g end
        local l=Instance.new("PointLight") l.Range=40 l.Brightness=1.4 l.Color=rgb(0xFFF2D8) l.Parent=sail gate.Parent=c.parent
    end K.arch=arch
    local big=Instance.new("TextLabel") big.Name="Count" big.AnchorPoint=Vector2.new(.5,.5) big.Position=UDim2.fromScale(.5,.47) big.Size=UDim2.fromOffset(340,110) big.BackgroundTransparency=1 big.Font=Enum.Font.GothamBlack big.TextSize=88 big.TextColor3=rgb(GOLD) big.TextStrokeTransparency=.35 big.Visible=false big.Parent=gui
    local function count(r)
        local s=r and r.t-now_() local words=s and (s>0 and s<=3 and tostring(ceil(s)) or s<=0 and s>-1.1 and "ВПЕРЁД!") or nil if not words then if big.Visible then big.Visible=false end return end
        if big.Text~=words or not big.Visible then big.Text=words big.Visible=true c.chime() end local u=s>0 and s%1 or 1+s big.TextColor3=rgb(s>0 and GOLD or GREEN) big.TextSize=(s>0 and 88 or 60)*(.82+.18*clamp(u,0,1))
    end
    -- one button for both: to ask and to say yes
    local pill,ask
    local function button(words,sub,go)
        if not words then if pill then pill.Visible=false end return end
        if not pill then
            pill=Instance.new("TextButton") pill.Name="Race" pill.AnchorPoint=Vector2.new(.5,0) pill.Position=UDim2.fromScale(.5,.45) pill.Size=UDim2.fromOffset(250,44) pill.BackgroundColor3=rgb(0x14181E) pill.BackgroundTransparency=.08 pill.BorderSizePixel=0 pill.Text="" pill.AutoButtonColor=true pill.Parent=gui round(pill,14)
            local e=Instance.new("UIStroke") e.Name="Edge" e.Color=rgb(GOLD) e.Thickness=2 e.ApplyStrokeMode=Enum.ApplyStrokeMode.Border e.Parent=pill text(pill,"A",8,5,-16,19,"",14,0xFFFFFF,true) text(pill,"B",8,23,-16,15,"",11,GOLD)
            pill.Activated:Connect(function() if K.go then K.go() end end)
        end
        pill.A.Text,pill.B.Text,pill.Visible=words,sub,true K.go=go
    end
    if c.input then c.input.InputBegan:Connect(function(io,used) if not used and io.KeyCode==Enum.KeyCode.K and pill and pill.Visible and K.go then K.go() end end) end
    local since,rest=nil,-9
    local function beside() -- another driver standing at one's side
        local v=c.car() if not v or street.on or c.hidden() or G.limbo or abs(v.speed or 0)>Party.RACE.slow or player:GetAttribute("OnFoot") then return end
        for uid,a in pairs(flow.remote or {}) do if a.x and a.obj and (a.x-v.x)^2+(a.z-v.z)^2<(Party.RACE.near-12)^2 and (a.vx or 0)^2+(a.vz or 0)^2<Party.RACE.slow^2 then local p=who(uid) if p and not p:GetAttribute("OnFoot") and not p:GetAttribute("Race") then return p end end end
    end K.beside=beside
    local function offer(t)
        if K.race() then button() return end
        if ask and t<ask.till then button(ask.mine and "ЖДЁМ ОСТАЛЬНЫХ: "..ask.n or "ЗАЕЗД С "..ask.name.."?",ask.mine and "СТАРТ ЧЕРЕЗ "..ceil(ask.till-t).." С" or "НАЖМИТЕ, ЧТОБЫ ЕХАТЬ  •  "..ceil(ask.till-t).." С",not ask.mine and function() K.send("join",ask.id) ask.mine=true end or nil) return end ask=nil
        if t<rest then return end rest=t+.4 local p=not K.mine() and beside() or nil if not p then since=nil button() return end since=since or t
        if t-since<1.1 or t-since>16 then button() return end
        button("ЗАЕЗД С "..p.DisplayName,"ДО ФИНИША НА ДРУГОМ КОНЦЕ ГОРОДА",function() since=os.clock()-15 K.send("race") end)
    end
    -- ---------- what the server says
    local on={} K.on=on
    function on.beat(name,sec) c.say("ВЫВЕДЕН ИЗ СТРОЯ: "..name,"ЕГО МОГУТ ПОДНЯТЬ: "..sec.." С",3,GREEN) end
    function on.hurt(name,mate) if mate then c.say("ВАШ ДРУГ РАНЕН: "..name,"ПОДОЙДИТЕ И УДЕРЖИВАЙТЕ «ПОДНЯТЬ»",4,RED) c.chime() else c.row(name.." ранен: его можно поднять") end end
    function on.lifted(name,sum) c.say("ВЫ ПОМОГЛИ: "..name,sum and "+"..cash(sum) or "СПАСИБО",2.6,GREEN) c.chime() end
    function on.up(name) c.say("ВАС ПОДНЯЛ "..name,"СКАЖИТЕ СПАСИБО",2.8,GREEN) c.chime() end
    function on.case() c.say("ЗОЛОТОЙ ЧЕМОДАН НА УЛИЦЕ","КТО ДЕРЖИТ, ТОМУ ПЛАТЯТ "..cash(Party.CASE.rate).." В СЕКУНДУ  •  ОН НА КАРТЕ",5,GOLD) c.chime() end
    function on.casemine(rate,alone) K.sum=0 c.say("ЧЕМОДАН У ВАС: +"..cash(rate).." В СЕКУНДУ",alone and "УХОДИТЕ ОТ ПОЛИЦИИ И НЕ СТОЙТЕ НА МЕСТЕ" or "НЕ ДАВАЙТЕ НИКОМУ ДЕРЖАТЬСЯ РЯДОМ",4.4,GOLD) c.chime() end
    function on.casehas(name,from,me,mate) if me then c.say("ЧЕМОДАН ОТНЯЛ "..name,"ДОГОНИТЕ И ДЕРЖИТЕСЬ РЯДОМ 3 СЕКУНДЫ",3.6,RED) elseif mate then c.say("ЧЕМОДАН У ВАШЕГО: "..name,"ЕДЬТЕ РЯДОМ: ВАМ ТОЖЕ ПЛАТЯТ",3.6,GOLD) else c.row(from and name.." отнял чемодан у "..from or name.." взял золотой чемодан") end end
    function on.casefell(name) c.row("Чемодан упал: "..name.." его потерял") end
    function on.casepay(sum,total) K.sum=total K.still=nil end
    function on.casestill() K.still=true end
    function on.casepart(sum) c.row("Охрана чемодана: +"..cash(sum)) end
    function on.casewon(sum,total) c.say("ВЫ УДЕРЖАЛИ ЧЕМОДАН: +"..cash(sum),"ЗА ВСЁ ВРЕМЯ: "..cash((total or 0)+sum),5,GREEN) c.chime() end
    function on.casekept(name) c.row(name.." удержал золотой чемодан") end
    function on.caseend() c.row("Золотой чемодан увезли: его никто не взял") end
    function on.raceask(name,id,sec) ask={name=name,id=id,till=os.clock()+sec,n=1} c.chime() end
    function on.racein(n,name) if not ask or not ask.mine then ask={mine=true,n=n,till=ask and ask.till or os.clock()+Party.RACE.ask,name=name} else ask.n=n end end
    function on.raceoff(why) ask=nil c.say(why,"",2.6,RED) end
    function on.racedone(place,sum,sec) ask=nil c.say(place==1 and "ПЕРВЫЙ НА ФИНИШЕ" or "ФИНИШ: "..place.." МЕСТО",(sum>0 and "+"..cash(sum).."  •  " or "")..clock_(sec),4.4,place==1 and GOLD or 0xF4F7FA) c.chime() end
    function on.racecame(name,place) c.row(name.." на финише: "..place.." место") end
    -- ---------- the line at the top of the screen
    function K.busy() return case~=nil or player:GetAttribute("Race")~=nil end
    function K.goal(pos)
        local r=K.race() if r then local t=now_() local at=V(r.x,(r.y or 0)+6,r.z) local far=(V(pos.X-r.x,0,pos.Z-r.z)).Magnitude
            if t<r.t then return "ГОТОВЬТЕСЬ",tostring(ceil(r.t-t)),"",at,nil,GOLD end return "ФИНИШ","ДОРОГУ ВЫБИРАЕТЕ САМИ",tostring(floor(far*.28+.5)).." м",at,nil,0xFFFFFF end
        if not case then return end
        if K.mine() then
            local g=player:GetAttribute("Grabbed") if g then return "ОТНИМАЮТ ЧЕМОДАН","ОТОРВИТЕСЬ",tostring(floor(g*100)).."%",nil,g,RED end
            return "ЧЕМОДАН У ВАС: +"..cash(K.sum),K.still and "СТОЯ НЕ ПЛАТЯТ: ДВИГАЙТЕСЬ" or "УДЕРЖИТЕ ЕГО ДО КОНЦА",clock_(case.e-now_()),nil,clamp(1-(case.e-now_())/Party.CASE.time,0,1),K.still and RED or GOLD end
        local cf=K.where() if not cf then return end local far=(cf.Position-pos).Magnitude local g=player:GetAttribute("Grab")
        if g then return "ДЕРЖИТЕСЬ РЯДОМ","ЧЕМОДАН ПОЧТИ ВАШ",tostring(floor(g*100)).."%",cf.Position,g,GOLD end if far>(case.u and 1100 or 900) then return end
        local p=case.u and who(case.u) local mate=p and player:GetAttribute("Gang")~=nil and p:GetAttribute("Gang")==player:GetAttribute("Gang")
        return case.u and "ЧЕМОДАН: "..tostring(case.n) or "ЗОЛОТОЙ ЧЕМОДАН",mate and "ЭТО СВОЙ: ЕДЬТЕ РЯДОМ" or case.u and "ДОГОНИТЕ И ДЕРЖИТЕСЬ РЯДОМ 3 С" or "ПЕРВЫЙ ЗАБИРАЕТ: "..cash(Party.CASE.rate).." В СЕКУНДУ",tostring(floor(far*.28+.5)).." м",cf.Position,nil,GOLD
    end
    -- ---------- every frame, and ten times a second
    local slow=0
    function K.tick(dt)
        local t=os.clock()
        if case then
            local cf=K.where() if cf then
                if not model or not model.Parent then model=Party.case(c.parent) light=Instance.new("PointLight") light.Color=rgb(GOLD) light.Range=14 light.Brightness=1.5 light.Parent=model.PrimaryPart
                    tag=Instance.new("BillboardGui") tag.Name="Case" tag.Size=UDim2.fromOffset(34,34) tag.StudsOffsetWorldSpace=V(0,3.4,0) tag.AlwaysOnTop=true tag.LightInfluence=0 tag.MaxDistance=900 tag.Adornee=model.PrimaryPart tag.Parent=model local s=Instance.new("TextLabel") s.BackgroundTransparency=1 s.Size=UDim2.fromScale(1,1) s.Font=Enum.Font.GothamBlack s.Text="★" s.TextScaled=true s.TextColor3=rgb(GOLD) s.TextStrokeTransparency=.3 s.Parent=tag end
                model:PivotTo(cf) local own=K.mine() if tag.Enabled==own then tag.Enabled=not own end
            elseif model then model:Destroy() model=nil end
        end
        local r=K.race() if r and now_()>=r.t and K.said~=r.i then K.said=r.i ask=nil end count(r)
        if t<slow then return end slow=t+.1
        local me=player:GetAttribute("Down") local _,root,hum=c.character()
        if me then hurtCard(true) local s=max(0,me-now_()) left.Text="ВЫ РАНЕНЫ  •  "..ceil(s).." С" fill.Size=UDim2.fromOffset(268*clamp(s/Party.LIE,0,1),6) K.sat=true if hum then if not hum.Sit then hum.Sit=true end if hum.Parent and hum.Parent:FindFirstChildOfClass("Tool") then hum:UnequipTools() end hum:SetStateEnabled(Enum.HumanoidStateType.Jumping,false) local q=root and root:FindFirstChild("Lift") if q and q.Enabled then q.Enabled=false end end
        elseif K.sat then K.sat=nil hurtCard(false) if hum then hum:SetStateEnabled(Enum.HumanoidStateType.Jumping,true) hum.Sit=false end end
        for _,p in ipairs(players:GetPlayers()) do if p~=player then mark(p,p:GetAttribute("Down")~=nil) end end for p in pairs(marks) do if not p.Parent then mark(p,false) end end
        arch(r) offer(t) if r then ask=nil end
    end
    return K
end
return Party
