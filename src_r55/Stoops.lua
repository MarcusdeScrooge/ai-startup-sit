-- R172. TOWN HOUSES BESIDE CENTRAL PARK. In thirteen of the rows the house in the middle has a real door and eleven rooms on two floors (tools/rooms/stoop.py,
-- uptown.py). They are robbed like the houses of MAPLE HILLS (module Burglar), and each side of the park has its own way:
--   UPPER EAST SIDE: the dearest things of the city, but men of a private watch walk round every block; whoever picks a lock or carries a bag in front of them is reported.
--   UPPER WEST SIDE: one lives on the roofs. An iron ladder goes up at the side of every row, a hatch leads down into the house past the alarm, wires run from
--   roof to roof over the streets and the yards. PIGEON POST: letters from loft to loft against the clock; who does not stop earns more with each.
-- The server decides (who was seen, letters, money); the device draws doors, hatches, ladders, wires, the watch.
local Stoops={}
local C,V,A=CFrame.new,Vector3.new,CFrame.Angles
local M=Enum.Material
local pi,sin,cos,abs,min,max,floor,ceil,clamp,sqrt=math.pi,math.sin,math.cos,math.abs,math.min,math.max,math.floor,math.ceil,math.clamp,math.sqrt
Stoops.TOP=49.96 -- the roofs of the western rows
Stoops.STREET={[-330]="W 72 STREET",[-698]="W 79 STREET",[-1180]="W 110 STREET",[-370]="E 72 STREET",[-660]="E 79 STREET"}
Stoops.LAND={{-2460,-1210,-1700,-190},{1480,-760,2650,-280}} -- x0,z0,x1,z1 of the two districts where these houses stand
function Stoops.near(x,z,m) m=m or 0 for _,q in ipairs(Stoops.LAND) do if x>q[1]-m and x<q[3]+m and z>q[2]-m and z<q[4]+m then return true end end return false end
-- the houses: their numbers follow those of MAPLE HILLS
function Stoops.list(R)
    if Stoops.LIST then return Stoops.LIST end local Up=require(script.Parent:WaitForChild("Uptown")) local t={} local n=R.hills and #R.hills.HOUSES or 0
    for _,h in ipairs(Up.HOUSES) do if h.kind=="town_r" or h.kind=="town_s" then local z=h.turn==0 and h.z+54 or h.z-54 local best for s in pairs(Stoops.STREET) do if (s>-340 or s==-698 or s==-1180)==(h.x<0) and (not best or abs(s-z)<abs(best-z)) then best=s end end
        local west=h.kind=="town_s" t[#t+1]={id=n+#t+1,kind=h.kind,town=true,west=west,x=h.x,y=.16,z=h.z,yaw=h.turn*pi/2,turn=h.turn,row=0,street=best,k=west and 1 or 1.3,data=Up.DATA[h.kind],title=Stoops.STREET[best]..", "..(floor(abs(h.x)/8)*2+(h.turn==0 and 1 or 2))} end end
    Stoops.LIST=t Stoops.FIRST=n return t
end
function Stoops.place(X,h) return C(X+h.x,h.y,h.z)*A(0,h.yaw,0) end
-- ---------- the watch of the east: round the block on the pavement, the same for everybody by the clock of the server
Stoops.WATCH={{x0=1956,x1=2186,z=-370,at=0},{x0=2420,x1=2604,z=-370,at=.35},{x0=1956,x1=2186,z=-660,at=.6},{x0=2420,x1=2604,z=-660,at=.15}}
Stoops.PACE=7.4 Stoops.SEE=38 Stoops.SIDE=22.5
function Stoops.guard(i,t) -- where he is, where he looks
    local w=Stoops.WATCH[i] local a,b=w.x1-w.x0,Stoops.SIDE*2 local all=2*a+2*b local s=(t*Stoops.PACE+w.at*all)%all local z0,z1=w.z-Stoops.SIDE,w.z+Stoops.SIDE
    if s<a then return w.x0+s,z0,1,0 elseif s<a+b then return w.x1,z0+(s-a),0,1 elseif s<2*a+b then return w.x1-(s-a-b),z1,-1,0 end return w.x0,z1-(s-2*a-b),0,-1
end
function Stoops.seen(gx,gz,dx,dz,x,z) local ax,az=x-gx,z-gz local d=sqrt(ax*ax+az*az) if d<5 then return true end return d<Stoops.SEE and (ax*dx+az*dz)/d>.55 end
-- ---------- the wires of the west: from a pole on one roof to a pole on the next. Local places: x along the row, z to the street
Stoops.UP,Stoops.DOWN=10.6,7.4 Stoops.RUN=64
function Stoops.wires(R)
    if Stoops.WIRES then return Stoops.WIRES end local L={} for _,h in ipairs(Stoops.list(R)) do if h.west then L[#L+1]=h end end table.sort(L,function(a,b) if abs(a.x-b.x)>60 then return a.x<b.x end return a.z>b.z end) local t={}
    local function at(h,x,z) return (C(h.x,h.y,h.z)*A(0,h.yaw,0)*C(x,Stoops.TOP-.16,z)).Position end
    local function line(from,to,pts) local w={from=from,to=to,pts=pts,a=pts[1],b=pts[#pts],at={0}} for i=2,#pts do w.at[i]=w.at[i-1]+(pts[i]-pts[i-1]).Magnitude end w.len=w.at[#pts] t[#t+1]=w end
    local function pair(a,b,...) -- both ways, side by side; over an avenue the wire swings out into the street, round the tall houses at the corners
        local pts={...} local d=(pts[#pts]-pts[1]).Unit local s=V(-d.Z,0,d.X)*2.6 local u,v={},{} for i,p in ipairs(pts) do u[i]=p+s v[#pts+1-i]=p-s end line(a,b,u) line(b,a,v) end
    for i,a in ipairs(L) do for k=i+1,#L do local b=L[k] local same=abs(a.x-b.x)<30
        if same then local near=true for _,c in ipairs(L) do if c~=a and c~=b and abs(c.x-a.x)<30 and (c.z-a.z)*(c.z-b.z)<0 then near=false end end
            if near then local face=(b.z-a.z)>0 and 1 or -1 local fa=(a.turn==0 and 1 or -1)==face local fb=(b.turn==0 and 1 or -1)==-face local xa=a.turn==0 and 1 or -1 local xb=b.turn==0 and 1 or -1 pair(a,b,at(a,-6*xa,fa and 13.5 or -19.5),at(b,(a.x-b.x-6)*xb,fb and 13.5 or -19.5)) end
        elseif a.street==b.street and a.turn==b.turn then local s=a.turn==0 and 1 or -1 pair(a,b,at(a,44*s,14.5),at(a,70*s,33),at(b,-58*s,33),at(b,-44*s,14.5)) end end end
    Stoops.WIRES=t return t
end
local function flat_(w,u) local s=clamp(u,0,1)*w.len for i=2,#w.pts do if s<=w.at[i] or i==#w.pts then return w.pts[i-1]:Lerp(w.pts[i],clamp((s-w.at[i-1])/(w.at[i]-w.at[i-1]),0,1)) end end end
function Stoops.point(w,u) local k=#w.pts>2 and 7/w.len or 0 local p=k>0 and (flat_(w,max(0,u-k))+flat_(w,u)+flat_(w,min(1,u+k)))/3 or flat_(w,u) if k>0 and (u<k or u>1-k) then p=p:Lerp(flat_(w,u),1-clamp(min(u,1-u)/k,0,1)) end -- a corner is taken in a bow
    return V(p.X,p.Y+Stoops.UP+(Stoops.DOWN-Stoops.UP)*u-w.len*.022*4*u*(1-u),p.Z) end
function Stoops.way(w,u) local a,b=Stoops.point(w,max(0,u-.01)),Stoops.point(w,min(1,u+.01)) return ((b-a)*V(1,0,1)).Unit end
-- hops between two roofs over the wires
function Stoops.hops(R,a,b) local W=Stoops.wires(R) local d={[a.id]=0} local q={a} while #q>0 do local h=table.remove(q,1) if h==b then return d[h.id] end for _,w in ipairs(W) do if w.from==h and not d[w.to.id] then d[w.to.id]=d[h.id]+1 q[#q+1]=w.to end end end return d[b.id] or 9 end
Stoops.PAY={180,130} Stoops.TIME={13,10.5} Stoops.ROW=7 -- a letter: so much and so much for every wire on the way; seconds; so many in a row make him king of the roofs
function Stoops.pay(n,row) return floor((Stoops.PAY[1]+Stoops.PAY[2]*n)*(1+.25*min(row,Stoops.ROW-1))/10)*10 end
function Stoops.mark(X,h,name) local m=h.data.marks and h.data.marks[name] return m and (Stoops.place(X,h)*C(m[1],m[2],m[3])).Position end
-- ===================================================================== server
-- c: R,store,players(),rootOf(p),burglar (its S),wanted(p,n),note(p,text),earn(p,sum,why),fade(p,kind,sum),event(p,kind),officer(p)
function Stoops.server(c)
    local R=c.R local X=R.origin local L=Stoops.list(R) local by={} for _,h in ipairs(L) do by[h.id]=h end local S={jobs={},told={},crowned={}} local rnd=Random.new() S.rnd=rnd local clock=c.now or function() return workspace:GetServerTimeNow() end
    local net=Instance.new("RemoteEvent") net.Name="StoopsNet" net.Parent=c.store S.net=net local function tell(p,...) net:FireClient(p,...) end
    local function at(p) local r=c.rootOf(p) if not r or p:GetAttribute("OnFoot")~=true or p:GetAttribute("Jail") then return nil end return r.Position,r end
    local function flat(a,b) return ((a-b)*V(1,0,1)).Magnitude end
    -- ----- the watch
    function S.look(now)
        local B=c.burglar for _,p in ipairs(c.players()) do local q=at(p) if q and q.X-X>1400 and Stoops.near(q.X-X,q.Z,40) and q.Y<14 and not c.officer(p) then
            local try=B.try[p] local picks=try~=nil and by[try.id]~=nil and now-try.t<150 local bag=B.loot[p] local loaded=bag~=nil and (bag.hand~=nil or #bag.items>0) local out=true for _,e in pairs(B.h) do if e.h.town and e.st=="open" and e.who[p] and c.inside(e.h,e.cf,q,0) then out=false end end
            if (picks or loaded) and out and now-(S.told[p] or -99)>25 then for i=1,#Stoops.WATCH do local gx,gz,dx,dz=Stoops.guard(i,now) if Stoops.seen(gx,gz,dx,dz,q.X-X,q.Z) then S.told[p]=now c.wanted(p,loaded and 2 or 1) tell(p,"seen",i,loaded) if picks then B.try[p]=nil tell(p,"stop") end break end end end
        end end
    end
    -- ----- the post
    local function west() local t={} for _,h in ipairs(L) do if h.west then t[#t+1]=h end end return t end
    local function send(p,from,row,now) local t={} for _,h in ipairs(west()) do if h~=from and Stoops.hops(R,from,h)>1 then t[#t+1]=h end end local to=t[rnd:NextInteger(1,#t)] local n=Stoops.hops(R,from,to) local J={from=from,to=to,t0=now,till=now+Stoops.TIME[1]+Stoops.TIME[2]*n,n=n,row=row} S.jobs[p]=J tell(p,"letter",to.id,J.till,row,Stoops.pay(n,row)) return J end S.send=send
    local function atLoft(p) local q=at(p) if not q then return end for _,h in ipairs(west()) do local m=Stoops.mark(X,h,"loft") if m and (m-q).Magnitude<11 then return h end end end
    function S.take(p) if S.jobs[p] then return end local h=atLoft(p) if not h or (c.officer(p)) then return end return send(p,h,0,clock()) end
    function S.drop(p) if S.jobs[p] then S.jobs[p]=nil tell(p,"over","left") end end
    function S.post(now)
        for p,J in pairs(S.jobs) do if not p.Parent then S.jobs[p]=nil else local q=at(p) local m=Stoops.mark(X,J.to,"loft")
            if now>J.till+1 then S.jobs[p]=nil tell(p,"over","late",J.row)
            elseif q and m and (m-q).Magnitude<12 then local sum=Stoops.pay(J.n,J.row) if c.fade then sum=c.fade(p,"pigeon",sum) or sum end sum=c.earn(p,sum,"pigeon") or sum local row=J.row+1 if c.event then c.event(p,"pigeon") end
                if row==Stoops.ROW and (S.crowned[p] or 0)<now then S.crowned[p]=now+1800 local more=c.earn(p,2500,"pigeon") or 2500 tell(p,"king",more) end tell(p,"paid",sum,row) send(p,J.to,row,now) end end end
    end
    -- ----- the hatch: down into an open house, up again
    function S.up(p,id) local h=by[id] local q,r=at(p) if not h or not h.west or not q then return end local e=c.burglar.h[id] if not e or not c.inside(h,e.cf,q,1) then return end local m=Stoops.mark(X,h,"hatch") local a=c.rooms.DATA["room_"..h.kind].marks.hatch if flat(q,(e.cf*C(a[1],a[2],a[3])).Position)>9 then return end r.CFrame=C(m+V(0,1.4,0)+e.cf:VectorToWorldSpace(V(0,0,4))) tell(p,"moved","up") return true end
    function S.down(p,id) local h=by[id] local q,r=at(p) if not h or not h.west or not q then return end local e=c.burglar.h[id] local m=Stoops.mark(X,h,"hatch") if not e or e.st~="open" or not m or (m-q).Magnitude>12 then return end local a=c.rooms.DATA["room_"..h.kind].marks.hatch r.CFrame=e.cf*C(a[1],a[2]+.4,a[3]) tell(p,"moved","down") return true end
    c.burglar.down=S.down
    if not c.still then task.spawn(function() while true do task.wait(.25) local ok,err=pcall(function() local now=clock() S.look(now) S.post(now) end) if not ok then warn("[NYD] stoops: "..tostring(err)) task.wait(4) end end end) end
    local busy=setmetatable({},{__mode="k"}) net.OnServerEvent:Connect(function(p,op,a) local t=os.clock() if t-(busy[p] or 0)<.2 then return end busy[p]=t if op=="post" then S.take(p) elseif op=="leave" then S.drop(p) elseif op=="up" and type(a)=="number" then S.up(p,a) elseif op=="down" and type(a)=="number" then S.down(p,a) end end)
    game:GetService("Players").PlayerRemoving:Connect(function(p) S.jobs[p]=nil S.told[p]=nil S.crowned[p]=nil end) return S
end
-- ===================================================================== on the device
-- c: G,R,player,street,Park,Peds,Rooms,store,input,say(a,b,sec,color),chime(),go(q)
function Stoops.client(c)
    local G,R,player,street=c.G,c.R,c.player,c.street local X=R.origin local part=c.Park.part local L=Stoops.list(R) local K={errors=0,list=L} local net local tags=game:GetService("CollectionService") local clock=c.now or function() return workspace:GetServerTimeNow() end
    local function rgb(h) return Color3.fromRGB(floor(h/65536)%256,floor(h/256)%256,h%256) end local function cash(n) return "$"..tostring(floor(n)):reverse():gsub("(%d%d%d)","%1,"):reverse():gsub("^,","") end
    local top=Instance.new("Folder") top.Name="NYDStoops" top.Parent=workspace K.top=top local AMBER,RED,GREEN,INK=0xFFB03A,0xFF5A4A,0x86E58C,0x0C1118 local IRON=0x2A2D30
    local function prompt(parent,cf,name,action,object,reach,hold,act) local p=part(parent,cf,V(1,1,1),0,nil,{alpha=1}) p.Name=name local q=Instance.new("ProximityPrompt") q.Name=name q.ActionText=action q.ObjectText=object q.MaxActivationDistance=reach q.HoldDuration=hold q.RequiresLineOfSight=false q.Style=Enum.ProximityPromptStyle.Custom q.Parent=p q.Triggered:Connect(act) return q,p end
    local function send(...) if net then net:FireServer(...) end end
    -- ---------- the houses join those of MAPLE HILLS: the same table, so module Burglar finds them
    local H=G.hills and G.hills.houses local mine={} for _,h in ipairs(L) do local e={h=h,cf=Stoops.place(X,h),town=true,glass={},lit=false} mine[#mine+1]=e if H then H[h.id]=e end end K.houses=mine
    local LEAF={town_r=0x1F3A30,town_s=0x5A1F24}
    local function build(e) -- what the picture of the row has not: the leaf, the ladder, the hatch, the loft
        local h=e.h local d=h.data.marks local m=Instance.new("Model") m.Name="Stoop_"..h.id local l=d.leaf local f=e.cf*C(l[1],l[2],l[3])*A(0,l[4] or 0,0)*C(2.2,4.4,0) local D={} e.door=D e.hinge=e.cf*C(l[1],l[2],l[3])*A(0,l[4] or 0,0) local function on(p) D[#D+1]={p=p,rel=f:ToObjectSpace(p.CFrame)} return p end
        e.leaf=on(part(m,f,V(4.3,8.7,.3),LEAF[h.kind],M.WoodPlanks)) e.leaf.CanCollide=true e.leaf.Name="Leaf" for _,s in ipairs({-1,1}) do for _,q in ipairs({{-1,1.9},{1,1.9},{-1,-2},{1,-2}}) do on(part(m,f*C(q[1],q[2],s*.17),V(1.5,3,.06),LEAF[h.kind],M.Wood)) end on(part(m,f*C(1.75,-.3,s*.3),V(.34,.34,.3),0xC9A052,M.Metal)) end on(part(m,f*C(0,.2,.2),V(1.1,.34,.06),0xC9A052,M.Metal))
        if h.west then
            local q=d.ladder if q then local t=Instance.new("TrussPart") t.Name="Ladder" t.Size=V(2,50,2) t.Transparency=1 t.Anchored=true t.CanCollide=true t.CFrame=e.cf*C(51.2,25,q[3]) t.Parent=m prompt(m,e.cf*C(52.4,4,q[3]),"StoopLadder","Забраться на крышу","Пожарная лестница",9,.25,function() K.climb(e) end) end
            q=d.hatch if q then e.hatch=prompt(m,e.cf*C(q[1],q[2],q[3]),"StoopHatch","Вскрыть люк","",9,.35,function() local B=G.burglar local st=B and B.state[h.id] if st=="o" then send("down",h.id) elseif B then B.send("pick",h.id,"hatch") end end) end
            q=d.loft if q then e.loft=prompt(m,e.cf*C(q[1],q[2],q[3]),"StoopLoft","Взять письмо","ГОЛУБИНАЯ ПОЧТА",9,.3,function() send("post") end) end
        end
        m.Parent=top e.m=m return true
    end
    -- ---------- the wires and their poles
    local W=Stoops.wires(R) local lines=Instance.new("Folder") lines.Name="Wires"
    for i,w in ipairs(W) do local n=max(3,ceil(w.len/(#w.pts>2 and 12 or 26))) local last for k=0,n do local p=Stoops.point(w,k/n)+V(X,0,0) if last then local l=part(lines,CFrame.lookAt((last+p)/2,p),V(.16,.16,(p-last).Magnitude+.1),IRON,M.Metal) l.Name="Wire" end last=p end
        for j,q in ipairs({{w.a,Stoops.UP},{w.b,Stoops.DOWN}}) do part(lines,C(X+q[1].X,q[1].Y+q[2]/2,q[1].Z),V(.5,q[2]+.5,.5),j==1 and 0xF2A32C or IRON,M.Metal).Name="Pole" end
        local d=Stoops.way(w,0) local s=w.a-d*2.2 prompt(lines,C(X+s.X,s.Y+3.4,s.Z),"StoopWire","Прокатиться",w.to.title,8,.1,function() K.ride(i) end) part(lines,CFrame.lookAt(V(X+s.X,s.Y+.1,s.Z),V(X+s.X,s.Y+.1,s.Z)+d)*C(0,0,-.2),V(3,.12,3),0xF2A32C,M.Metal) end K.wires=W
    -- hanging on a wire
    local riding local function body() local ch=player.Character local r=ch and ch:FindFirstChild("HumanoidRootPart") local h=ch and ch:FindFirstChildOfClass("Humanoid") return ch,r,h end
    function K.ride(i) local w=W[i] local ch,r,h=body() if riding or not w or not r or not h or h.Health<=0 or player:GetAttribute("OnFoot")~=true then return end if (r.Position-V(X+w.a.X,w.a.Y+3,w.a.Z)).Magnitude>14 then return end riding={w=w,u=0,v=12,d=w.len,t=0} K.riding=riding h.PlatformStand=true if G.work then G.work("clack",r,.6) end
        local s=Instance.new("Sound") s.Name="Wind" s.SoundId="rbxasset://sounds/action_falling.mp3" s.Looped=true s.Volume=G.muted and 0 or .35 s.PlaybackSpeed=1.3 s.Parent=r s:Play() riding.s=s return true end
    function K.stop() local q=riding if not q then return end riding=nil K.riding=nil if q.s then q.s:Destroy() end local _,r,h=body() if h then h.PlatformStand=false h:ChangeState(Enum.HumanoidStateType.GettingUp) end if r then r.AssemblyLinearVelocity=Stoops.way(q.w,1)*14 end local cam=workspace.CurrentCamera if cam.CameraType==Enum.CameraType.Custom then cam.FieldOfView=70 end end
    local function glide(dt)
        local q=riding local ch,r,h=body() if not r or not h or h.Health<=0 or player:GetAttribute("Jail") then K.stop() return end q.t+=dt q.v=min(Stoops.RUN,q.v+46*dt) if q.d*(1-q.u)<34 then q.v=max(20,q.v-90*dt) end q.u=min(1,q.u+q.v*dt/q.d) local p=Stoops.point(q.w,q.u)+V(X,0,0) local way=Stoops.way(q.w,q.u)
        local sway=sin(q.t*3.1)*.07 r.CFrame=CFrame.lookAt(p-V(0,4.5,0),p-V(0,4.5,0)+way)*A(-.18,0,sway) r.AssemblyLinearVelocity=way*q.v r.AssemblyAngularVelocity=V(0,0,0)
        for _,n in ipairs({"RightUpperArm","LeftUpperArm"}) do local a=ch:FindFirstChild(n) local m=a and a:FindFirstChildOfClass("Motor6D") if m then m.Transform=A(pi*.96,0,n=="RightUpperArm" and -.14 or .14) end end
        local cam=workspace.CurrentCamera if cam.CameraType==Enum.CameraType.Custom then cam.FieldOfView=70+10*clamp(q.v/Stoops.RUN,0,1) end if q.u>=1 then K.stop() end
    end
    function K.climb(e) -- up the ladder without having to fight with it
        local ch,r,h=body() if K.up or not r or not h or h.Health<=0 then return end K.up={e=e,t=0} h.PlatformStand=true end
    local function rise(dt)
        local q=K.up local ch,r,h=body() if not r or not h or h.Health<=0 then K.up=nil if h then h.PlatformStand=false end return end q.t+=dt local z=q.e.h.data.marks.ladder[3] local y=min(Stoops.TOP+3.4,4+q.t*19) local over=clamp((q.t*19-Stoops.TOP+1)/8,0,1) r.CFrame=q.e.cf*C(52.1-over*7.4,y-.16,z)*A(0,pi/2,0) r.AssemblyLinearVelocity=V(0,0,0)
        for i,n in ipairs({"RightUpperArm","LeftUpperArm"}) do local a=ch:FindFirstChild(n) local m=a and a:FindFirstChildOfClass("Motor6D") if m then m.Transform=A(pi*.7+.5*sin(q.t*9+i*pi),0,0) end end for i,n in ipairs({"RightUpperLeg","LeftUpperLeg"}) do local a=ch:FindFirstChild(n) local m=a and a:FindFirstChildOfClass("Motor6D") if m then m.Transform=A(.6+.5*sin(q.t*9+i*pi+pi),0,0) end end
        if over>=1 then K.up=nil h.PlatformStand=false h:ChangeState(Enum.HumanoidStateType.GettingUp) if not K.hinted then K.hinted=true c.say("КРЫШИ UPPER WEST SIDE","ТРОСЫ, ЛЮКИ В ДОМА И ГОЛУБИНАЯ ПОЧТА",4,AMBER) end end
    end
    -- ---------- the watch
    local men={} K.men=men
    local function guards(now,eye,dt)
        for i=1,#Stoops.WATCH do local x,z,dx,dz=Stoops.guard(i,now) local near=(eye.X-X-x)^2+(eye.Z-z)^2<({190,240,300,360})[G.quality or 2]^2 local g=men[i]
            if near and not g then local f=Instance.new("Model") f.Name="Watch"..i f.Parent=top local ok,a=pcall(c.Peds.actor,f,210+i*3,C(X+x,.16,z),"walk") g={f=f,a=ok and a or nil} men[i]=g
                g.lamp=part(f,C(),V(.3,.3,1),0x1B1E24,M.Metal) local s=Instance.new("SpotLight") s.Color=rgb(0xFFF1D0) s.Range=40 s.Angle=58 s.Brightness=2.4 s.Face=Enum.NormalId.Front s.Shadows=false s.Parent=g.lamp g.vest=part(f,C(),V(1.9,1.5,1.15),0x12161C,M.Fabric) local b=Instance.new("BillboardGui") b.Size=UDim2.fromOffset(92,20) b.StudsOffsetWorldSpace=V(0,4.4,0) b.MaxDistance=120 b.LightInfluence=0 local t=Instance.new("TextLabel") t.Size=UDim2.fromScale(1,1) t.BackgroundColor3=rgb(INK) t.BackgroundTransparency=.25 t.TextColor3=rgb(AMBER) t.Font=Enum.Font.GothamBlack t.TextSize=12 t.Text="ОХРАНА" t.Parent=b local u=Instance.new("UICorner") u.CornerRadius=UDim.new(0,8) u.Parent=t b.Parent=g.vest g.sign=t
            elseif not near and g then g.f:Destroy() men[i]=nil g=nil end
            if g then local to=math.atan2(-dx,-dz) g.yaw=g.yaw or to g.yaw+=(((to-g.yaw+pi)%(2*pi))-pi)*min(1,dt*5) local cf=C(X+x,.16,z)*A(0,g.yaw,0) if g.a and g.a.Parent then g.a:PivotTo(cf*C(0,(g.h or (function() local r=g.a:FindFirstChild("HumanoidRootPart") g.h=r and g.a:GetPivot().Position.Y-.16 or 3 return g.h end)()),0)) end g.vest.CFrame=cf*C(0,3.6,0) g.lamp.CFrame=cf*C(.9,3.1,-1.2)*A(-.16,0,0) local hot=g.hot and now<g.hot g.sign.TextColor3=rgb(hot and RED or AMBER) g.sign.Text=hot and "СТОЯТЬ!" or "ОХРАНА" end
        end
    end
    -- ---------- the post: the clock, the pillar of light over the loft
    local gui=Instance.new("ScreenGui") gui.Name="NYDRoofsUI" gui.ResetOnSpawn=false gui.IgnoreGuiInset=true gui.DisplayOrder=40 gui.Enabled=false gui.Parent=player:WaitForChild("PlayerGui") K.gui=gui
    local label=Instance.new("TextLabel") label.Name="Clock" label.AnchorPoint=Vector2.new(.5,0) label.Position=UDim2.new(.5,0,0,64) label.Size=UDim2.fromOffset(330,38) label.BackgroundColor3=rgb(INK) label.BackgroundTransparency=.2 label.BorderSizePixel=0 label.Font=Enum.Font.GothamBlack label.TextSize=17 label.TextColor3=rgb(0xF4F8FC) label.Text="" label.Parent=gui do local u=Instance.new("UICorner") u.CornerRadius=UDim.new(0,12) u.Parent=label end
    local pillar=part(nil,C(),V(3,220,3),AMBER,M.Neon,{alpha=.55,shape=Enum.PartType.Cylinder}) pillar.Name="Target" pillar.Size=V(220,2.4,2.4)
    local on={} K.on=on
    function on.letter(id,till,row,pay) local h for _,q in ipairs(L) do if q.id==id then h=q end end if not h then return end local m=Stoops.mark(X,h,"loft") K.job={h=h,till=till,row=row,pay=pay,at=m} pillar.CFrame=C(m+V(0,108,0))*A(0,0,pi/2) pillar.Parent=top if row==0 then c.say("ПИСЬМО: "..h.title,"ПО ТРОСАМ БЫСТРЕЕ  •  "..cash(pay),3.5,AMBER) end c.go({kind="mark",icon="✉",name="ГОЛУБЯТНЯ: "..h.title,p=m}) c.chime() end
    function on.paid(sum,row) c.say("ДОСТАВЛЕНО   +"..cash(sum),row>1 and "ПОДРЯД: "..row.."  •  СЛЕДУЮЩЕЕ ДОРОЖЕ" or "СРАЗУ СЛЕДУЮЩЕЕ",2.4,GREEN) c.chime() end function on.king(sum) c.say("КОРОЛЬ КРЫШ   +"..cash(sum),"СЕМЬ ПИСЕМ ПОДРЯД",5,0xFFC24A) c.chime() end
    function on.over(why,row) K.job=nil pillar.Parent=nil c.go(nil) if why=="late" then c.say("НЕ УСПЕЛИ",(row or 0)>0 and "ПОДРЯД БЫЛО: "..row or "ПОПРОБУЙТЕ ПО ТРОСАМ",3,RED) end end
    function on.seen(i,loaded) local g=men[i] if g then g.hot=clock()+5 end c.say("ОХРАНА ВАС ЗАМЕТИЛА",loaded and "С ДОБЫЧЕЙ ЛУЧШЕ НЕ ПОПАДАТЬСЯ ИМ НА ГЛАЗА" or "ЖДИТЕ, ПОКА ОТВЕРНЁТСЯ",3.5,RED) end
    function on.stop() if G.lock and G.lock.close then pcall(G.lock.close) end end function on.moved(how) if G.work then local _,r=body() G.work(how=="up" and "shut" or "open",r,.5) end end
    task.spawn(function() net=c.store:WaitForChild("StoopsNet",120) K.net=net if net then net.OnClientEvent:Connect(function(op,...) if on[op] then on[op](...) end end) end end)
    -- up through the hatch again, from inside
    local out,outAt=prompt(top,C(0,-900,0),"StoopUp","Вылезти на крышу","Люк",8,.3,function() if K.inside then send("up",K.inside.h.id) end end) out.Enabled=false
    function K.pins(t) for _,h in ipairs(L) do if h.west then local m=Stoops.mark(X,h,"loft") if m and h.street==-698 and h.turn==0 and h.x<-2000 then t[#t+1]={key="pigeon",icon="star",color=0xFFC24A,name="PIGEON POST: КРЫШИ",x=m.X,z=m.Z} end end end end
    local frame=0
    function K.tick(dt)
        frame+=1 if riding then glide(dt) end if K.up then rise(dt) end local eye=workspace.CurrentCamera.CFrame.Position local _,r=body() local at=c.street.on and r and r.Position or eye local x,z=at.X-X,at.Z local close=Stoops.near(x,z,420) local now=clock()
        if (lines.Parent~=nil)~=close then lines.Parent=close and top or nil end
        if frame%10==0 then
            if close or K.busy then K.busy=false local best,bd for _,e in ipairs(mine) do local d=sqrt((e.h.x-x)^2+(e.h.z-z)^2) if e.m then if d>310 then e.m:Destroy() e.m=nil e.door=nil e.leaf=nil e.swing=nil e.hatch=nil e.loft=nil else K.busy=true end elseif d<250 and (not bd or d<bd) then best,bd=e,d end end if best then local ok,err=pcall(build,best) if not ok then K.errors+=1 K.last=err warn("[NYD] stoops: "..tostring(err)) end K.busy=true end end
            local B=G.burglar if B then local inside=B.inside and B.inside.e K.inside=inside and inside.town and inside or nil local free=K.inside~=nil and K.inside.h.west if free then local a=c.Rooms.DATA["room_"..K.inside.h.kind].marks.hatch outAt.CFrame=K.inside.cf*C(a[1],a[2],a[3]) end if out.Enabled~=free then out.Enabled=free end
                for _,e in ipairs(mine) do if e.hatch then local st=B.state[e.h.id] local ok=st~="g" and not player:GetAttribute("Carry") if e.hatch.Enabled~=ok then e.hatch.Enabled=ok end e.hatch.ActionText=st=="o" and "Спуститься в дом" or "Вскрыть люк" e.hatch.ObjectText=e.h.title end if e.loft then local ok=K.job==nil if e.loft.Enabled~=ok then e.loft.Enabled=ok end end end end
        end
        if x>1300 and close or next(men) then guards(now,at,dt) end
        local J=K.job if gui.Enabled~=(J~=nil) then gui.Enabled=J~=nil end if J then local left=max(0,J.till-now) label.Text=string.format("✉  %d С     %s     %d М%s",ceil(left),cash(J.pay),floor((J.at-at).Magnitude*.28),J.row>0 and "     ×"..J.row or "") label.TextColor3=rgb(left<7 and RED or 0xF4F8FC) end
    end
    G.stoops=K return K
end
return Stoops
