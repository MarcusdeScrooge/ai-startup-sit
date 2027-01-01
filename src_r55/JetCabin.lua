-- R178. The cabin of a private jet: one walks about in it while the jet flies, sits down in any armchair, and friends come along. The inside is a painted room
-- (tools/rooms/jetcabin.py) that travels with the jet; who is aboard has his place in the frame of the jet, so nobody is left behind at 600 studs a second.
-- The server keeps who is aboard and carries the characters along; every device puts them exactly where the jet is drawn.
local Cabin={}
local V,C,A=Vector3.new,CFrame.new,CFrame.Angles
local pi,sin,cos,abs,min,max,clamp,floor,exp,sqrt=math.pi,math.sin,math.cos,math.abs,math.min,math.max,math.clamp,math.floor,math.exp,math.sqrt
local function rgb(h) return Color3.fromRGB(floor(h/65536)%256,floor(h/256)%256,h%256) end
Cabin.FLOOR={honzajet=3.6,phenix=3.7,gulf=8.4,globe=7.5} -- height of the floor in the frame of the jet
Cabin.WING={honzajet="r178_wing_honda",phenix="r178_wing_phenom",gulf="r178_wing_g650",globe="r178_wing_global7"}
Cabin.PACE,Cabin.BODY=10.5,.62 -- studs a second, half the width of a walker
function Cabin.frame(m) return C(0,Cabin.FLOOR[m.id],m.eye.Z) end -- the cabin in the jet
function Cabin.size(d) local q=d.marks.size return q[1],q[2],q[3],q[4] end -- half width, height, the end, the wall behind the pilots
-- what stands in the way: boxes seen from above
function Cabin.plan(d)
    if d.plan then return d.plan end local list={}
    for _,s in ipairs(d.solids) do local low,high=s.p[2]-s.s[2]/2,s.p[2]+s.s[2]/2 local r=s.r list[#list+1]={x=s.p[1],z=s.p[3],c=r and r[1] or 1,s=r and r[3] or 0,w=s.s[1]/2,d=s.s[3]/2,low=low,high=high} end
    d.plan=list return list
end
local function inside(b,x,z,r) local dx,dz=x-b.x,z-b.z local lx,lz=dx*b.c-dz*b.s,dx*b.s+dz*b.c if abs(lx)<b.w+r and abs(lz)<b.d+r then return lx,lz end end
function Cabin.free(d,x,z) local wm,_,zEnd=Cabin.size(d) if abs(x)>wm*.86-Cabin.BODY or z<-3 or z>zEnd-.8 then return false end for _,b in ipairs(Cabin.plan(d)) do if b.low<4.2 and b.high>.5 and inside(b,x,z,Cabin.BODY-.05) then return false end end return true end
-- one step: pushed out of the furniture, held between the walls
function Cabin.walk(d,x,z,dx,dz)
    local wm,_,zEnd=Cabin.size(d) local r=Cabin.BODY x+=dx z+=dz
    for _=1,3 do for _,b in ipairs(Cabin.plan(d)) do if b.low<4.2 and b.high>.5 then local lx,lz=inside(b,x,z,r) if lx then
        local ox,oz=b.w+r-abs(lx),b.d+r-abs(lz) if ox<oz then lx+=lx<0 and -ox or ox else lz+=lz<0 and -oz or oz end x,z=b.x+lx*b.c+lz*b.s,b.z-lx*b.s+lz*b.c end end end end
    return clamp(x,-wm*.86+r,wm*.86-r),clamp(z,-3,zEnd-.8)
end
function Cabin.seats(d) -- every place to sit: x, y, z, the way one looks
    if d.chairs then return d.chairs end local list={} for i=1,40 do local q=d.marks["seat"..i] if q then list[#list+1]={q[1],q[2],q[3],(q[4] or 0)+pi} end end local q=d.marks.copilot list.co=#list+1 list[#list+1]={q[1],q[2],q[3],(q[4] or 0)+pi} d.chairs=list return list
end
-- ===================================================================== the server. S: the state of module Copter, h: what it lends, J: that of module Jets
function Cabin.server(c,S,h,J,Jets)
    local R,X=c.R,c.R.origin local players=game:GetService("Players") local DATA=require(script.Parent:WaitForChild("Rooms")).DATA
    local M={of={},asked={},allow={}} S.cabin=M
    local wire=Instance.new("UnreliableRemoteEvent") wire.Name="CabinWalk" wire.Parent=c.store
    local function num(v,lim) return type(v)=="number" and v==v and abs(v)<=lim end
    function M.frame(q) -- where the jet of q is: flying or parked
        local f=S.fly[q] if f then if f.m.jet and not f.falling then return C(f.x,f.y,f.z)*A(0,-f.yaw,0)*A(f.pitch or 0,0,f.roll or 0),f.m end return nil end
        local o=q.Parent and h.read(q:GetAttribute("Copter")) if o and o.m and o.m.jet then return C(o.x,o.y,o.z)*A(0,-o.yaw,0),o.m end
    end
    function M.still(q) local f=S.fly[q] if not f then return true end local port=Jets.at(R,f.x,f.z,300) return port~=nil and f.y<port.y+2 and (f.v or 0)<9 end
    local function seatOf(a) local y=Cabin.seats(DATA["jetcab_"..a.id])[a.seat or 0] return y and y[2]+1.05 or 3 end
    local function put(p,a,cf) local r=c.rootOf(p) if not r then return end if not r.Anchored then r.Anchored=true r.AssemblyLinearVelocity=Vector3.zero end a.at=cf*Cabin.frame(Jets.byId[a.id])*C(a.x,seatOf(a),a.z)*A(0,a.yaw,0) r.CFrame=a.at end
    function M.crew(q) local n,list=0,{} for p,a in pairs(M.of) do if a.host==q then n+=1 list[n]={p.UserId,a.x,a.z,a.yaw,a.seat or 0} end end return n,list end
    function M.drop(p) if M.of[p] then M.of[p]=nil if p.Parent then p:SetAttribute("Aboard",nil) end return true end end
    local function out(p,cf,m) -- he stands beside the jet again
        if not M.drop(p) then return end local r,hum=c.rootOf(p) if r and not S.fly[p] then r.CFrame=cf*(m and C(m.out)*C(0,3.4,0) or C()) r.AssemblyLinearVelocity=Vector3.zero r.Anchored=false if hum then hum.Sit=false end end
    end
    function M.enter(p,q)
        local cf,m=M.frame(q) local r,hum=c.rootOf(p) if not cf or M.of[p] or S.fly[p] or not r or not hum or hum.Health<=0 or p:GetAttribute("OnFoot")~=true or p:GetAttribute("InScene") or p:GetAttribute("Ride") or p:GetAttribute("Jail") then return end
        local d=DATA["jetcab_"..m.id] if not d or (r.Position-cf.Position).Magnitude>m.length*.62+16 then return end
        if c.stars(p)>0 then h.tell(p,"note","С РОЗЫСКОМ НА БОРТ НЕЛЬЗЯ") return end if not M.still(q) then h.tell(p,"note","ДЖЕТ УЖЕ ЕДЕТ") return end
        if p~=q and M.crew(q)>=m.seats-1 then h.tell(p,"note","В САЛОНЕ НЕТ МЕСТ") return end
        pcall(function() hum:UnequipTools() end) hum.Sit=false local w=d.marks.door local a={host=q,id=m.id,x=w[1],z=w[3],yaw=(w[4] or 0)+pi,t=os.clock()} a.x,a.z=Cabin.walk(d,a.x,a.z,0,0)
        M.of[p]=a put(p,a,cf) p:SetAttribute("Aboard",q.UserId) local _,list=M.crew(q) h.tell(p,"jet","crew",list) if p~=q then h.tell(q,"jet","guest",p.DisplayName) end M.pass(p,a) return true
    end
    local function friends(p,q) local ok,yes=pcall(function() return p:IsFriendsWith(q.UserId) end) return ok and yes==true end M.friends=friends
    function M.ask(p,uid) -- at the door of somebody's jet: friends walk in, others are announced
        local q=type(uid)=="number" and players:GetPlayerByUserId(uid) if not q or M.of[p] or not M.frame(q) then return end if q==p then return M.enter(p,p) end
        if M.allow[q] and M.allow[q][p.UserId] or M.friends(p,q) then return M.enter(p,q) end
        local k=M.asked[p] if k and k.q==q and os.clock()-k.t<6 then return end M.asked[p]={q=q,t=os.clock()} h.tell(p,"note","СПРАШИВАЕМ ХОЗЯИНА ДЖЕТА") h.tell(q,"jet","ask",p.UserId,p.DisplayName)
    end
    function M.answer(p,uid,yes) local q=type(uid)=="number" and players:GetPlayerByUserId(uid) local k=q and M.asked[q] if not k or k.q~=p or os.clock()-k.t>30 then return end M.asked[q]=nil if yes==true then M.allow[p]=M.allow[p] or {} M.allow[p][q.UserId]=true if not M.enter(q,p) then h.tell(q,"note","ПОДОЙДИТЕ К ДВЕРИ ДЖЕТА") end else h.tell(q,"note","ХОЗЯИН НЕ ПУСТИЛ") end end
    function M.rise(p) -- the pilot leaves his seat: the jet flies itself or stands
        local f=S.fly[p] if not f or not f.m.jet or f.falling or M.of[p] then return end local d=DATA["jetcab_"..f.id] if not d then return end local _,_,_,zb=Cabin.size(d) local a={host=p,id=f.id,pilot=true,x=0,z=zb+1.7,yaw=pi,t=os.clock()}
        M.of[p]=a p:SetAttribute("Aboard",p.UserId) local _,list=M.crew(p) h.tell(p,"jet","crew",list) M.pass(p,a) return true
    end
    function M.back(p) local a=M.of[p] if not a or a.host~=p then return end if a.pilot then M.drop(p) return true end if S.fly[p] then return end M.drop(p) S.board(p) return true end
    function M.leave(p) local a=M.of[p] if not a or a.pilot then return end local cf,m=M.frame(a.host) if not cf then M.evict(p) return end if not M.still(a.host) then h.tell(p,"note","ВЫЙТИ МОЖНО ПОСЛЕ ПОСАДКИ") return end out(p,cf,m) return true end
    function M.evict(p) -- the jet is gone: to the nearest airport
        local a=M.of[p] if not a then return end local P=Jets.ports(R) local port=P.liberty if a.at and a.at.Position.X-X>(P.liberty.x1+P.solara.x0)/2 then port=P.solara end out(p,C(X+port.arrive.X,port.arrive.Y,port.arrive.Z)) h.tell(p,"note","ДЖЕТ УЛЕТЕЛ: ВЫ В АЭРОПОРТУ "..port.name)
    end
    function M.pass(p,a) for q,b in pairs(M.of) do if b.host==a.host and q~=p then wire:FireClient(q,p.UserId,a.x,a.z,a.yaw,a.seat or 0) end end end
    function M.move(p,x,z,yaw,seat)
        local a=M.of[p] if not a or not num(x,40) or not num(z,120) or not num(yaw,1e4) then return end local t=os.clock() if t-a.t<.03 then return end a.t=t local d=DATA["jetcab_"..a.id] local wm,_,zEnd=Cabin.size(d) a.x,a.z,a.yaw=clamp(x,-wm,wm),clamp(z,-5,zEnd),yaw%(2*pi)
        a.seat=type(seat)=="number" and Cabin.seats(d)[seat] and seat or nil M.pass(p,a) if not S.fly[a.host] then local cf=M.frame(a.host) if cf then put(p,a,cf) end end
    end
    wire.OnServerEvent:Connect(M.move)
    function M.carry(q) local cf for p,a in pairs(M.of) do if a.host==q then cf=cf or M.frame(q) if cf then put(p,a,cf) end end end end -- called with every step of the jet
    function M.tick()
        for p,a in pairs(table.clone(M.of)) do local r,hum=c.rootOf(p) if not p.Parent then M.of[p]=nil elseif not r or not hum or hum.Health<=0 or p:GetAttribute("Jail") or a.pilot and not S.fly[p] then M.drop(p)
            else local cf,m=M.frame(a.host) if not cf or m.id~=a.id then M.evict(p) elseif a.at and (r.Position-a.at.Position).Magnitude>90 and not S.fly[a.host] and (cf*Cabin.frame(m)*V(a.x,3,a.z)-a.at.Position).Magnitude<40 then M.drop(p) r.Anchored=false else if not S.fly[a.host] then put(p,a,cf) end end end end
    end
    task.spawn(function() while true do task.wait(.25) local ok,e=pcall(M.tick) if not ok then warn("[NYD] cabin: "..tostring(e)) end end end)
    players.PlayerRemoving:Connect(function(p) M.of[p]=nil M.asked[p]=nil M.allow[p]=nil end)
    M.ops={cabin=function(p,a) if a==true then M.rise(p) else M.back(p) end end,jetin=M.ask,jetanswer=M.answer,jetout=function(p) M.leave(p) end}
    return M
end
-- ===================================================================== on the device. K, k: as in module Jets; J: its table
function Cabin.client(c,K,J,k,Jets)
    local G,player,input=c.G,c.player,c.input local Rooms=c.Rooms local players=game:GetService("Players")
    local M={walk={}} local ink,mint,amber,white=rgb(0x10161D),rgb(0x7CF0A8),rgb(0xFFBD59),Color3.new(1,1,1)
    local host=Instance.new("Folder") host.Name="NYDJetCabin" host.Parent=workspace
    local gui=Instance.new("ScreenGui") gui.Name="NYDCabin" gui.ResetOnSpawn=false gui.IgnoreGuiInset=true gui.DisplayOrder=62 gui.Parent=player:WaitForChild("PlayerGui")
    local function button(name,color) local b=Instance.new("TextButton") b.Name=name b.AnchorPoint=Vector2.new(1,1) b.BackgroundColor3=rgb(color) b.BackgroundTransparency=.06 b.BorderSizePixel=0 b.Text="" b.TextSize=16 b.Font=Enum.Font.GothamBlack b.TextColor3=white b.Visible=false b.Selectable=false b.Parent=gui local u=Instance.new("UICorner") u.CornerRadius=UDim.new(0,14) u.Parent=b return b end
    local act,walkB=button("Act",0x1F5FB4),button("Walk",0x24303C) walkB.Text="В САЛОН" walkB.TextSize=14 walkB.AnchorPoint=Vector2.new(1,0)
    local dark=Instance.new("Frame") dark.Name="Dark" dark.Size=UDim2.fromScale(1,1) dark.BorderSizePixel=0 dark.BackgroundColor3=Color3.new() dark.BackgroundTransparency=1 dark.ZIndex=5 dark.Parent=gui
    -- somebody at the door
    local ask=Instance.new("Frame") ask.Name="Ask" ask.AnchorPoint=Vector2.new(.5,0) ask.Position=UDim2.new(.5,0,0,112) ask.Size=UDim2.fromOffset(340,96) ask.BackgroundColor3=ink ask.BackgroundTransparency=.08 ask.BorderSizePixel=0 ask.Visible=false ask.Parent=gui do local u=Instance.new("UICorner") u.CornerRadius=UDim.new(0,16) u.Parent=ask end
    local askText=Instance.new("TextLabel") askText.BackgroundTransparency=1 askText.Size=UDim2.new(1,-20,0,40) askText.Position=UDim2.fromOffset(10,4) askText.Font=Enum.Font.GothamBold askText.TextSize=15 askText.TextColor3=white askText.TextTruncate=Enum.TextTruncate.AtEnd askText.Parent=ask
    local function answer(yes) if M.asking then k.net():FireServer("jetanswer",M.asking.uid,yes) M.asking=nil ask.Visible=false end end M.answer=answer
    for i,q in ipairs({{"ПУСТИТЬ",0x1E8E5A,true},{"НЕТ",0x3A444F,false}}) do local b=Instance.new("TextButton") b.Name=q[1] b.Size=UDim2.new(.5,-15,0,44) b.Position=UDim2.new(i==1 and 0 or .5,i==1 and 10 or 5,0,44) b.BackgroundColor3=rgb(q[2]) b.BorderSizePixel=0 b.Text=q[1] b.TextSize=15 b.Font=Enum.Font.GothamBlack b.TextColor3=white b.Parent=ask local u=Instance.new("UICorner") u.CornerRadius=UDim.new(0,12) u.Parent=b b.Activated:Connect(function() answer(q[3]) end) end
    function M.layout() local low=workspace.CurrentCamera.ViewportSize.Y<520 act.Size=UDim2.fromOffset(low and 148 or 176,low and 58 or 64) act.Position=UDim2.new(1,low and -24 or -34,1,low and -22 or -34) local w,h=low and 138 or 160,low and 38 or 44 walkB.Size=UDim2.fromOffset(w,h) walkB.Position=UDim2.new(1,low and -24 or -34,0,(low and 62 or 84)+2*(h+8)) end
    -- ---------- the inside: pieces with their places in the frame of the jet, the wings behind the glass
    local function part(list,cf,size,o) local p=Instance.new("Part") p.Anchored=true p.CanCollide=false p.CanQuery=false p.CanTouch=false p.CastShadow=false p.Size=size p.Material=Enum.Material.SmoothPlastic for a,b in pairs(o or {}) do p[a]=b end p.Parent=list.model list.parts[#list.parts+1]=p list.rel[#list.rel+1]=cf return p end
    function M.raise(m,color)
        local id="jetcab_"..m.id local shelf=game:GetService("ReplicatedStorage"):FindFirstChild("NYDAssets") local src,d=shelf and shelf:FindFirstChild(id),Rooms.DATA[id] if not src or not d then return nil end
        local u={m=m,d=d,parts={},rel={},frames={},model=Instance.new("Model")} u.model.Name="Cabin" local base=Cabin.frame(m)
        local held=Instance.new("Model") if Rooms.dress(held,src,base)==0 then held:Destroy() return nil end for _,p in ipairs(held:GetChildren()) do u.parts[#u.parts+1]=p u.rel[#u.rel+1]=p.CFrame p.Parent=u.model end held:Destroy()
        local wm,h,zEnd,zb=Cabin.size(d) local L=zEnd+5 for _,q in ipairs({{C(0,h+.6,zEnd/2-2.5),V(wm*1.9,.3,L)},{C(0,-.5,zEnd/2-2.5),V(wm*1.9,.3,L)},{C(-wm-.7,1,zEnd/2-2.5),V(.3,2.2,L)},{C(wm+.7,1,zEnd/2-2.5),V(.3,2.2,L)}}) do part(u,base*q[1],q[2],{CastShadow=true,Color=rgb(0xD8DADC)}) end -- the skin outside: it keeps the sun off the floor
        local w=k.wing and k.wing(Cabin.WING[m.id],m,color) if w then for i,p in ipairs(w.parts) do if p:IsA("MeshPart") then p.Parent=u.model u.parts[#u.parts+1]=p u.rel[#u.rel+1]=w.rel[i] end end w.model:Destroy() end
        local tv,size=d.marks.tv,d.marks.tvsize if tv and size then local p=part(u,base*C(tv[1],tv[2],tv[3])*A(0,(tv[4] or 0)+pi,0),V(size[1],size[2],.06),{Color=rgb(0x07121C),Name="Screen"}) u.tv=M.screen(p,size) end
        for _,z in ipairs({zb+4,zEnd*.5,zEnd-5}) do local p=part(u,base*C(0,h*.72,z),V(.2,.2,.2),{Transparency=1}) local l=Instance.new("PointLight") l.Color=rgb(0xFFE9CF) l.Range=18 l.Brightness=.35 l.Shadows=false l.Parent=p end
        u.model.Parent=host function u.pose(cf) for i,r in ipairs(u.rel) do u.frames[i]=cf*r end workspace:BulkMoveTo(u.parts,u.frames,Enum.BulkMoveMode.FireCFrameChanged) end
        return u
    end
    function M.screen(p,size) -- the big screen: the way over the ocean
        local s=Instance.new("SurfaceGui") s.Face=Enum.NormalId.Front s.SizingMode=Enum.SurfaceGuiSizingMode.PixelsPerStud s.PixelsPerStud=110 s.LightInfluence=0 s.Brightness=1.5 s.Parent=p
        local bg=Instance.new("Frame") bg.Size=UDim2.fromScale(1,1) bg.BackgroundColor3=white bg.BorderSizePixel=0 bg.Parent=s local g=Instance.new("UIGradient") g.Rotation=90 g.Color=ColorSequence.new(rgb(0x0B2A44),rgb(0x061420)) g.Parent=bg
        local function land(x,y,w,h_,r) local f=Instance.new("Frame") f.AnchorPoint=Vector2.new(.5,.5) f.Position=UDim2.fromScale(x,y) f.Size=UDim2.fromScale(w,h_) f.Rotation=r f.BackgroundColor3=rgb(0x2F6B4A) f.BorderSizePixel=0 f.Parent=bg local q=Instance.new("UICorner") q.CornerRadius=UDim.new(.5,0) q.Parent=f end land(.1,.5,.2,.52,-8) land(.16,.62,.1,.3,20) land(.9,.44,.13,.2,12) land(.87,.5,.08,.16,-30)
        local function text(x,y,w,size_,color,align) local t=Instance.new("TextLabel") t.BackgroundTransparency=1 t.AnchorPoint=Vector2.new(align=="l" and 0 or align=="r" and 1 or .5,.5) t.Position=UDim2.fromScale(x,y) t.Size=UDim2.fromScale(w,size_) t.TextScaled=true t.Font=Enum.Font.GothamBold t.TextColor3=color t.TextXAlignment=align=="l" and Enum.TextXAlignment.Left or align=="r" and Enum.TextXAlignment.Right or Enum.TextXAlignment.Center t.Text="" t.Parent=bg return t end
        local way=Instance.new("Frame") way.AnchorPoint=Vector2.new(0,.5) way.Position=UDim2.fromScale(.14,.46) way.Size=UDim2.fromScale(.74,.012) way.BackgroundColor3=rgb(0x35566E) way.BorderSizePixel=0 way.Parent=bg local done=Instance.new("Frame") done.Size=UDim2.fromScale(0,1) done.BackgroundColor3=amber done.BorderSizePixel=0 done.Parent=way
        local plane=text(.14,.455,.12,.17,white) plane.Text="✈" local a,b=text(.14,.30,.3,.075,white),text(.86,.30,.34,.075,white) a.Text="NEW YORK" b.Text="CAYO SOLARA" local l,mid,r=text(.05,.86,.3,.1,mint,"l"),text(.5,.86,.34,.1,white),text(.95,.86,.3,.1,mint,"r") local head=text(.5,.1,.8,.085,amber)
        return {s=s,done=done,plane=plane,l=l,m=mid,r=r,head=head}
    end
    -- ---------- who is seen
    function M.faces() for _,q in ipairs(players:GetPlayers()) do local on=q:GetAttribute("Aboard") local mine=M.on and on==M.on.uid if on then k.hide(q.Character,not mine) elseif M.hid and M.hid[q] and not q:GetAttribute("Flying") then k.hide(q.Character,false) elseif q:GetAttribute("Flying") and M.hid and M.hid[q] then k.hide(q.Character,true) end M.hid=M.hid or setmetatable({},{__mode="k"}) M.hid[q]=on~=nil or nil end end
    local function veil(o,on) if o and o.u then for _,p in ipairs(o.u.parts) do p.LocalTransparencyModifier=on and 1 or 0 end for _,b in ipairs(o.u.bulbs or {}) do b.l.Enabled=not on end o.u.calm=on and .3 or nil end end
    -- ---------- the way of a body: walking, sitting
    local function tracks()
        local ch=player.Character local hum=ch and ch:FindFirstChildOfClass("Humanoid") local an=hum and hum:FindFirstChildOfClass("Animator") local list=ch and ch:FindFirstChild("Animate") if not an or not list then return {} end
        local function load(n) local v=list:FindFirstChild(n) local q=v and v:FindFirstChildWhichIsA("Animation") if not q then return end local ok,t=pcall(function() return an:LoadAnimation(q) end) if ok and t then t.Priority=Enum.AnimationPriority.Action t.Looped=true return t end end
        return {walk=load("walk") or load("run"),sit=load("sit"),idle=load("idle")}
    end
    local function play(a,name) if a.now==name then return end if a.now and a.tr[a.now] then a.tr[a.now]:Stop(.18) end a.now=name if name and a.tr[name] then a.tr[name]:Play(.18) end end
    local function rootHeight(ch) local hum=ch:FindFirstChildOfClass("Humanoid") local r=ch:FindFirstChild("HumanoidRootPart") return (hum and hum.HipHeight or 2)+(r and r.Size.Y/2 or 1) end
    -- ---------- in and out
    function M.enter(q)
        if q.UserId==player.UserId then q=player end if M.on then M.exit(true) end local o=K.shown[q] if not o or not o.u or not o.m.jet then return false end local u=M.raise(o.m,o.u.color) if not u then return false end
        local d=u.d local _,_,_,zb=Cabin.size(d) local own=q==player local f=K.flying local fly=own and f~=nil and not f.aboard local x,z,yaw=0,zb+1.7,pi if not fly then local w=d.marks.door x,z=Cabin.walk(d,w[1],w[3],0,0) yaw=(w[4] or 0)+pi end
        M.on={host=q,uid=q.UserId,o=o,u=u,m=o.m,d=d,x=x,z=z,yaw=yaw,look=yaw,pitch=.12,base=Cabin.frame(o.m),t=0,send=0,tr=tracks(),far=4.6,fly=fly} veil(o,true) G.inJet=true if G.light then pcall(G.light.apply,true) end dark.BackgroundTransparency=0 M.layout()
        if not fly then K.flying={aboard=true,o=o,m={aboard=true,title=o.m.title,length=o.m.length},s={x=0,y=0,z=0,yaw=0,ground=true},t=0,send=0} c.freeze(true) k.guest(true) end
        k.view(0) M.faces() walkB.Visible=false act.Visible=false K.say(own and (fly and "ДЖЕТ ЛЕТИТ САМ. ГУЛЯЙТЕ ПО САЛОНУ" or "ВАШ САЛОН. ЗА ШТУРВАЛОМ ВПЕРЕДИ") or "ДОБРО ПОЖАЛОВАТЬ НА БОРТ  •  "..o.m.title,3.5) return true
    end
    function M.exit(again)
        local a=M.on if not a then return end M.on=nil play(a,nil) veil(a.o,false) a.u.model:Destroy() G.inJet=nil if G.light then pcall(G.light.apply,true) end act.Visible=false dark.BackgroundTransparency=0 M.fade=.01 table.clear(M.walk) if a.o.man and a.o.u then a.o.man.Parent=a.o.u.model end
        k.hide(player.Character,player:GetAttribute("Flying")~=nil) M.faces() if a.fly and K.flying and not K.flying.aboard then J.gui.Enabled=true end if K.flying and K.flying.aboard and not again then k.guest(false) K.finish() end
    end
    local function change() local uid=player:GetAttribute("Aboard") if not uid then M.exit() return end task.spawn(function() for _=1,40 do local q=uid==player.UserId and player or players:GetPlayerByUserId(uid) if player:GetAttribute("Aboard")~=uid then return end if q and M.enter(q) then return end task.wait(.15) end k.net():FireServer("jetout") end) end
    player:GetAttributeChangedSignal("Aboard"):Connect(change)
    local function watch(q) q:GetAttributeChangedSignal("Aboard"):Connect(function() if q.UserId~=player.UserId then M.faces() end end) q.CharacterAdded:Connect(function() task.wait(.4) if q:GetAttribute("Aboard") then M.faces() end end) end
    players.PlayerAdded:Connect(watch) for _,q in ipairs(players:GetPlayers()) do watch(q) end
    task.spawn(function() local w=c.root:WaitForChild("CabinWalk",60) M.wire=w if w then w.OnClientEvent:Connect(function(uid,x,z,yaw,seat) local o=M.walk[uid] or {x=x,z=z,yaw=yaw} M.walk[uid]=o o.gx,o.gz,o.gyaw,o.seat=x,z,yaw,seat~=0 and seat or nil end) end end)
    -- ---------- what one can do where one stands
    local function still() local a=M.on local f=K.flying if a.fly then return f and f.s.ground and f.s.speed<4 and not f.auto and not f.fade end local q=a.host if not q:GetAttribute("Flying") then return true end return a.slow==true end M.still=still
    function M.near() local a=M.on if not a then return end if a.seat then return "stand","ВСТАТЬ" end local d=a.d local _,_,_,zb=Cabin.size(d)
        if a.host==player and a.z<zb+1.9 and abs(a.x)<2.4 then return "pilot","ЗА ШТУРВАЛ" end
        local best,far=nil,4.1 local look=a.look+(k.look2()) local lx,lz=-sin(look),-cos(look) -- the one he looks at comes first: behind the seat at the aisle there may be another at the window
        for i,s in ipairs(Cabin.seats(d)) do local dx,dz=s[1]-a.x,s[3]-a.z local l=sqrt(dx*dx+dz*dz) local ahead=(dx*lx+dz*lz)/max(l,.01) l*=ahead>.85 and .62 or 1 if l<far then local taken=false for uid,w in pairs(M.walk) do if w.seat==i then taken=true end end if not taken then best,far=i,l end end end
        local w=d.marks.door local l=sqrt((w[1]-a.x)^2+(w[3]-a.z)^2) if l<3 and l<far+1 and still() then return "out","ВЫЙТИ" end
        if best then return "sit","СЕСТЬ",best end end
    function M.act() local a=M.on if not a then return end local what,_,i=M.near() if what=="sit" then local s=Cabin.seats(a.d)[i] a.seat=i a.back={a.x,a.z} a.x,a.z,a.yaw=s[1],s[3],s[4] a.look=s[4] k.view(0) a.pitch=.1 a.send=0
        elseif what=="stand" then local s=Cabin.seats(a.d)[a.seat] a.seat=nil local fx,fz=-sin(s[4]),-cos(s[4]) local to for _,q in ipairs({{fx*2.1,fz*2.1},{s[1]>0 and -2.3 or 2.3,0},{fx*1.5+(s[1]>0 and -1.8 or 1.8),fz*1.5},{s[1]>0 and -3.2 or 3.2,0}}) do if Cabin.free(a.d,s[1]+q[1],s[3]+q[2]) then to=q break end end if to then a.x,a.z=s[1]+to[1],s[3]+to[2] elseif a.back then a.x,a.z=a.back[1],a.back[2] end a.send=0
        elseif what=="pilot" then k.net():FireServer("cabin",false) elseif what=="out" then if a.fly then K.leave() else k.net():FireServer("jetout") end end return what end
    act.Activated:Connect(function() M.act() end) walkB.Activated:Connect(function() M.rise() end)
    function M.can() local f=K.flying return f and not f.aboard and f.m.jet and not f.sent and not f.fade and not M.on and not f.down and (f.auto~=nil and (f.auto.u or 0)>60 or f.auto==nil and f.s.ground and f.s.speed<4) and Rooms.DATA["jetcab_"..f.m.id]~=nil end
    function M.rise() if M.can() then k.net():FireServer("cabin",true) return true end end
    input.InputBegan:Connect(function(io,used) if used then return end if M.asking and io.KeyCode==Enum.KeyCode.Y then answer(true) elseif M.on and (io.KeyCode==Enum.KeyCode.E or io.KeyCode==Enum.KeyCode.ButtonX) then M.act() elseif not M.on and io.KeyCode==Enum.KeyCode.C and K.flying and not K.flying.aboard and K.flying.m.jet then M.rise() end end)
    -- ---------- the camera: over the shoulder where there is room, through the eyes where there is none
    function M.clip(d,x,y,z,fx,fy,fz) -- how far from f towards the point one may go, 0..1
        local wm,h,zEnd=Cabin.size(d) local n=14 for i=1,n do local u=i/n local px,py,pz=fx+(x-fx)*u,fy+(y-fy)*u,fz+(z-fz)*u local wide=py>h*.8 and wm*.58 or py>(wm>5 and 5.4 or 4.9) and wm*.74 or wm*.93 if abs(px)>wide-.35 or py>h-.85 or py<.6 or pz>zEnd-.35 or pz<-3.4 then return (i-1)/n end for _,b in ipairs(Cabin.plan(d)) do if py>b.low-.3 and py<b.high+.3 and inside(b,px,pz,.28) then return (i-1)/n end end end return 1
    end
    local lastText
    function M.frame(f,dt) -- after the jet itself has been posed
        local a=M.on if not a then return end local o,d=a.o,a.d if not o.u or not o.u.cf then return end a.t+=dt if a.skin~=o.u then a.skin=o.u veil(o,true) end if a.fly then k.stick(true) k.out.Visible=false J.gui.Enabled=false end local cf=o.u.cf local base=cf*a.base a.u.pose(cf)
        if dark.BackgroundTransparency<1 then dark.BackgroundTransparency=min(1,dark.BackgroundTransparency+dt*2.2) end
        local p=cf.Position if a.last then local v=(p-a.last).Magnitude/max(dt,.001) a.v=(a.v or v)+(v-(a.v or v))*min(1,dt*3) end a.last=p a.slow=(a.v or 0)<5 if f.aboard then f.s.x,f.s.y,f.s.z=p.X,p.Y,p.Z f.t+=dt end
        -- the own way
        local x,y=k.controls() if a.fly and f.fade or not a.fly and a.t<.3 then x,y=0,0 end local yawV,pitchV=k.look2() a.look=a.seat and a.look or a.look local look=a.look+yawV local push=min(1,sqrt(x*x+y*y))
        if a.seat then if push>.5 then a.up=(a.up or 0)+dt if a.up>.12 then a.up=nil M.act() end else a.up=nil end play(a,"sit") else
            if push>.05 then local s,q=sin(look),cos(look) local dx,dz=-s*y+q*x,-q*y-s*x a.x,a.z=Cabin.walk(d,a.x,a.z,dx*Cabin.PACE*dt,dz*Cabin.PACE*dt) local want=math.atan2(-dx,-dz) a.yaw+=((want-a.yaw+pi)%(2*pi)-pi)*min(1,dt*11) play(a,"walk") if a.tr.walk then pcall(function() a.tr.walk:AdjustSpeed(.95*push) end) end else play(a,nil) end end
        a.send-=dt if a.send<=0 and M.wire then local sent=a.sent local moved=not sent or abs(sent[1]-a.x)+abs(sent[2]-a.z)>.05 or abs(sent[3]-a.yaw)>.03 or sent[4]~=(a.seat or 0) or a.t-sent[5]>1.5 a.send=.08 if moved then a.sent={a.x,a.z,a.yaw,a.seat or 0,a.t} M.wire:FireServer(a.x,a.z,a.yaw,a.seat or 0) end end
        -- everybody aboard
        local function place(ch,x_,z_,yaw_,seat) local r=ch and ch:FindFirstChild("HumanoidRootPart") if r then local s=seat and Cabin.seats(d)[seat] r.CFrame=base*C(x_,s and s[2]+1.05 or rootHeight(ch),z_)*A(0,yaw_,0) end end
        place(player.Character,a.x,a.z,a.yaw,a.seat) for _,q in ipairs(players:GetPlayers()) do if q.UserId~=player.UserId and q:GetAttribute("Aboard")==a.uid then do local w=M.walk[q.UserId] if w then local s=w.seat and Cabin.seats(d)[w.seat] if s then w.x,w.z,w.yaw=s[1],s[3],s[4] else local e=1-exp(-dt*11) w.x+=((w.gx or w.x)-w.x)*e w.z+=((w.gz or w.z)-w.z)*e w.yaw+=(((w.gyaw or w.yaw)-w.yaw+pi)%(2*pi)-pi)*e end place(q.Character,w.x,w.z,w.yaw,w.seat) end end end end
        if o.man then local at=a.host:GetAttribute("Aboard") if at then if o.man.Parent then o.man.Parent=nil end else if not o.man.Parent then o.man.Parent=o.u.model end local w=d.marks.pilot o.man:PivotTo(base*C(w[1],w[2]+1.05,w[3])*A(0,(w[4] or 0)+pi,0)) end end
        -- the picture
        local sway=a.slow and 0 or 1 local head=a.seat and Cabin.seats(d)[a.seat][2]+2.75 or 4.75 a.head=(a.head or head)+(head-(a.head or head))*min(1,dt*7) local fx,fy,fz=a.x,a.head,a.z local dir=A(0,look,0)*A(-clamp(pitchV,-.7,1),0,0) local side=dir:VectorToWorldSpace(V(1,0,0)) local back=dir:VectorToWorldSpace(V(0,0,1)) local far=a.seat and 4 or 5.2
        local tx,ty,tz=fx+back.X*far+side.X*1.0,fy+back.Y*far+.35,fz+back.Z*far+side.Z*1.0 local u=M.clip(d,tx,ty,tz,fx,fy,fz) a.u_=a.u_ and (u<a.u_ and u or a.u_+(u-a.u_)*min(1,dt*3)) or u u=a.u_ local away=u*far local ex,ey,ez=fx+(tx-fx)*u,fy+(ty-fy)*u,fz+(tz-fz)*u if away<1.5 then ex,ey,ez=fx+(a.seat and 0 or -back.X*.35),fy,fz+(a.seat and 0 or -back.Z*.35) end
        local cam=workspace.CurrentCamera cam.CameraType=Enum.CameraType.Scriptable cam.CFrame=base*C(ex+sin(a.t*1.3)*.012*sway,ey+sin(a.t*2.1)*.016*sway,ez)*dir cam.Focus=base*C(fx,fy,fz) cam.FieldOfView=74
        local clear=clamp((2.5-away)/1,0,1) if clear~=a.clear then a.clear=clear for _,q in ipairs(player.Character and player.Character:GetDescendants() or {}) do if q:IsA("BasePart") or q:IsA("Decal") then q.LocalTransparencyModifier=clear end end end
        -- words
        local what,text=M.near() act.Visible=what~=nil if text and act.Text~=text then act.Text=text act.BackgroundColor3=rgb(what=="out" and 0x8E3A2E or what=="pilot" and 0x1E8E5A or 0x1F5FB4) end
        a.tell=(a.tell or 0)-dt if a.tell<=0 then a.tell=.25 M.faces_=(M.faces_ or 0)+1 if M.faces_%8==0 then M.faces() end local P=Jets.ports(c.R) local X=c.R.origin local lx=p.X-X local port=Jets.at(c.R,p.X,p.Z,0) local from=P.liberty local x0,x1=(from.x0+from.x1)/2,(P.solara.x0+P.solara.x1)/2 local u_=clamp((lx-x0)/(x1-x0),0,1) local speed=floor((a.v or 0)+.5) local high=floor(max(0,p.Y-2)*.28+.5)
            a.way=a.way or 1 if a.lx and abs(lx-a.lx)>4 then a.way=lx>a.lx and 1 or -1 end a.lx=lx local goal=a.way>0 and P.solara or P.liberty local km=max(0,abs((goal.x0+goal.x1)/2-lx)-700)*.28/1000 local eta=speed>60 and floor(km*1000/.28/speed+.5) or nil
            local line=a.slow and (port and port.name or "СТОЯНКА") or string.format("%d КМ/Ч     %d М     %s %.1f КМ",speed,high,goal.id=="solara" and "CAYO SOLARA" or "НЬЮ-ЙОРК",km) if line~=lastText then lastText=line k.dash.Text=line k.dash.TextColor3=a.slow and mint or white end
            local tv=a.u.tv if tv then tv.done.Size=UDim2.fromScale(u_,1) tv.plane.Position=UDim2.fromScale(.14+.74*u_,.455) tv.plane.Rotation=a.way>0 and 0 or 180 tv.l.Text=speed.." КМ/Ч" tv.r.Text=high.." М" tv.m.Text=eta and string.format("%d:%02d",floor(eta/60),eta%60) or "--:--" tv.head.Text=a.slow and a.m.title or "ДО ПОСАДКИ  •  "..(goal.id=="solara" and "CAYO SOLARA" or "NEW YORK") end end
    end
    -- ---------- doors of the jets that stand about
    local beat=0
    function M.tick(dt)
        if M.asking and os.clock()>M.asking.till then M.asking=nil ask.Visible=false end if M.on==nil and dark.BackgroundTransparency<1 then dark.BackgroundTransparency=min(1,dark.BackgroundTransparency+dt*2.2) end
        local can=M.can()==true if walkB.Visible~=can then walkB.Visible=can M.layout() end
        beat+=1 if beat%15~=0 then return end if beat%120==0 and not M.on then for _,q in ipairs(players:GetPlayers()) do if q:GetAttribute("Aboard") then M.faces() break end end end
        for q,o in pairs(K.shown) do if o.u and o.m.jet and not o.salon and Rooms.DATA["jetcab_"..o.m.id] then
            local r=C(0,o.m.low+o.m.body*.9,0) local w=Instance.new("Attachment") w.Name="Salon" w.CFrame=r:Inverse()*C(-o.m.body-1.2,o.m.low+1.6,o.m.out.Z+(q==player and 8 or 0)) w.Parent=o.u.hull
            local pr=Instance.new("ProximityPrompt") pr.Name="Salon" pr.Style=Enum.ProximityPromptStyle.Custom pr.ActionText=q==player and "Войти в салон" or "Войти в джет" pr.ObjectText=q==player and o.m.title or o.m.title.."  •  "..q.DisplayName pr.KeyboardKeyCode=q==player and Enum.KeyCode.G or Enum.KeyCode.E pr.HoldDuration=.3 pr.MaxActivationDistance=q==player and 11 or 17 pr.RequiresLineOfSight=false pr.Parent=w
            pr.Triggered:Connect(function() if k.net() and not K.flying then k.net():FireServer("jetin",q.UserId) end end) o.salon=pr o.salonOf=o.u end
            if o.salon and (o.salonOf~=o.u or not o.salon.Parent) then o.salon=nil elseif o.salon then local slow=not q:GetAttribute("Flying") or (o.speed or Vector3.zero).Magnitude<6 and (not o.goal or Jets.at(c.R,o.goal.X,o.goal.Z,300)~=nil and o.goal.Y<4) o.salon.Enabled=slow and not K.flying end
        end
    end
    function M.say(op,a,b) if op=="ask" then M.asking={uid=a,till=os.clock()+20} askText.Text=tostring(b).." просится на борт" ask.Visible=true elseif op=="guest" then K.say("НА БОРТУ ГОСТЬ: "..tostring(a),3.5) elseif op=="crew" then for _,q in ipairs(a) do if q[1]~=player.UserId then M.walk[q[1]]={x=q[2],z=q[3],yaw=q[4],gx=q[2],gz=q[3],gyaw=q[4],seat=q[5]~=0 and q[5] or nil} end end end end
    return M
end
return Cabin
