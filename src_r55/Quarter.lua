-- R153. The engine of every quarter that is made of baked houses (first used by REDWATER, now for all that came after it). A quarter is a plan:
-- which house stands where, plain ground, solid boxes. Every house stands twice: a far body of a few triangles that is always there, and the
-- real one that is put in its place near by, one piece after another. At night the lit windows of the far bodies glow.
local Quarter={}
local C,V,A=CFrame.new,Vector3.new,CFrame.Angles
local M=Enum.Material
local pi,min,max,floor,sqrt=math.pi,math.min,math.max,math.floor,math.sqrt
local function rgb(h) return Color3.fromRGB(floor(h/65536)%256,floor(h/256)%256,h%256) end
function Quarter.frame(e) local r=e.r if not r then return C(e.p[1],e.p[2],e.p[3])*A(0,e.y or 0,0) end return CFrame.new(e.p[1],e.p[2],e.p[3],r[1],r[2],r[3],r[4],r[5],r[6],r[7],r[8],r[9]) end
-- a plan: P.HOUSES={ {kind=,x=,z=,turn=,cf=} .. }, P.DATA, P.SIZE={kind={w,d,h}}
function Quarter.plan(P) P.HOUSES={}
    function P.set(kind,x,z,turn,y) local h={kind=kind,x=x,z=z,turn=turn,cf=C(x,y or 0,z)*A(0,turn*pi/2,0)} P.HOUSES[#P.HOUSES+1]=h return h end
    -- a row along a street. turn: 0 looks south (+z), 1 east, 2 north, 3 west; line: where the fronts stand; from a to b with even gaps
    function P.row(turn,line,a,b,list,set_)
        local w=0 for _,k in ipairs(list) do w+=P.SIZE[k][1] end local gap=#list>1 and (b-a-w)/(#list-1) or 0 local at=#list>1 and a or (a+b-w)/2
        for _,k in ipairs(list) do local s=P.SIZE[k] local m=at+s[1]/2 local back=s[2]/2+(set_ or 0) at=at+s[1]+gap
            if turn==0 then P.set(k,m,line-back,0) elseif turn==2 then P.set(k,m,line+back,2) elseif turn==1 then P.set(k,line-back,m,1) else P.set(k,line+back,m,3) end end
    end
    return P
end
-- the solid boxes of all houses: for the server (feet) and for the cars
function Quarter.solids(P,emit) for _,h in ipairs(P.HOUSES) do for _,s in ipairs(P.DATA[h.kind].solids) do emit("House",h.cf*Quarter.frame(s),V(s.s[1],s.s[2],s.s[3])) end end end
function Quarter.server(P,name,X,parent)
    local ground=Instance.new("Folder") ground.Name=name
    P.deck(function(kind,cf,size) local p=Instance.new("Part") p.Name="Q_"..kind p.Size=size p.CFrame=C(X,0,0)*cf p.Anchored=true p.CanTouch=false p.CastShadow=false p.Transparency=1 p.Parent=ground end)
    ground.Parent=parent or workspace return ground
end
-- c: G,R,Park (module LunaPark),Rooms,breathe(),P,name,look={kind={colour,material}},flat={kind=true},reach (times),keep: how far the far bodies are kept (nil: always)
function Quarter.client(c)
    local G,R,P,Data=c.G,c.R,c.P,c.P.DATA local X=R.origin local O=C(X,0,0) local part=c.Park.part
    local K={errors=0,things={}} local top=Instance.new("Folder") top.Name=c.name top.Parent=workspace K.top=top local base=Instance.new("Folder") base.Name=c.name.."Base" base.Parent=top K.base=base
    local store=game:GetService("ReplicatedStorage") local shelf=store:FindFirstChild("NYDAssets") local tags=game:GetService("CollectionService")
    local function night(p,range,power,tone) local l=Instance.new("PointLight") l.Color=rgb(tone or 0xFFD9A0) l.Range=range l.Brightness=power or 1 l.Shadows=false l.Enabled=false l.Parent=p tags:AddTag(l,"NYDNight") return p end K.night=night
    local function qual() return G.quality or 2 end
    P.deck(function(kind,cf,size)
        local w=O*cf local q=c.look[kind] local flat=q~=nil and q[2] and not q.wall R.space.add(w,size,flat and q[2] or M.Concrete,nil,nil,not flat) if not q or q.hidden then return end
        local p=part(base,w,size,q[1],q[2]) p.Name="Q_"..kind
    end)
    local far,ref={},nil
    local function farKit()
        shelf=shelf or store:FindFirstChild("NYDAssets") local m=shelf and shelf:FindFirstChild(Data.far.model) if not m then return false end
        ref=m:FindFirstChild("REF",true) if not ref or ref.Size.Y<=0 then return false end local k=.2/ref.Size.Y local turn=A(0,pi,0)
        for _,p in ipairs(m:GetDescendants()) do if p:IsA("MeshPart") then local s,i=p.Name:match("^([FL])(%d%d)") if s then i=tonumber(i) local rel=ref.CFrame:ToObjectSpace(p.CFrame) far[s..i]={part=p,size=p.Size*k,cf=turn*C(rel.Position*k+V(200*i,0,0))*rel.Rotation} end end end
        return next(far)~=nil
    end
    local function plate(e,cf) local p=e.part:Clone() p.Size=e.size p.CFrame=cf*e.cf p.Anchored=true p.CanCollide=false p.CanTouch=false p.CanQuery=false p.CastShadow=false p.Color=Color3.new(1,1,1) p.Material=M.SmoothPlastic p.Reflectance=0 p.Name="Far" p.Parent=base return p end
    local things=K.things
    for _,h in ipairs(P.HOUSES) do local s=P.SIZE[h.kind] things[#things+1]={kind=h.kind,d=Data[h.kind],cf=O*h.cf,at=(O*h.cf).Position,big=max(s[1],s[2])*.4} end
    local function bodies(t) local e=far["F"..t.d.far] if e then t.f=plate(e,t.cf) end local l=far["L"..t.d.far] if l then t.l=plate(l,t.cf) t.l.Color=rgb(0xD9A25C) t.l.Material=M.Neon t.l.Transparency=K.dark and 0 or 1 t.l.Name="Lit" end end
    local function dress(t)
        local src=shelf and shelf:FindFirstChild(t.d.model) if not src then return false end
        local m=Instance.new("Model") m.Name="Q_"..t.kind local t0=os.clock()
        if c.Rooms.dress(m,src,t.cf,function() if os.clock()-t0>.002 then c.breathe() t0=os.clock() end end)==0 then m:Destroy() return false end
        for _,p in ipairs(m:GetChildren()) do p.CastShadow=qual()>=3 end
        for _,s in ipairs(t.d.neon or {}) do part(m,t.cf*Quarter.frame(s),V(s.s[1],s.s[2],s.s[3]),tonumber(s.c,16),M.Neon) end
        for i,s in ipairs(t.d.live or {}) do if qual()>=2 or i==1 then night(part(m,t.cf*C(s.p[1],s.p[2],s.p[3]),V(.2,.2,.2),0,nil,{alpha=1}),s.r,s.b,tonumber(s.c,16)) end end
        if t.done then t.done(m,t) end m.Parent=top t.m=m return true
    end
    local REACH={150,240,360,500}
    function K.look(ex,ez)
        local reach=REACH[qual()]*(c.reach or 1) local best,bd local moved=0
        for _,t in ipairs(things) do
            local d=sqrt((t.at.X-ex)^2+(t.at.Z-ez)^2)-t.big local shown=t.m~=nil and t.m.Parent~=nil local on=d<reach+(shown and 50 or 0)
            if t.m then
                if shown~=on and moved<3 then moved+=1 t.m.Parent=on and top or nil if t.f then t.f.Transparency=on and 1 or 0 end end
                if not on and d>reach+700 then t.m:Destroy() t.m=nil end
            elseif on and t.f and (not bd or d<bd) then best,bd=t,d end
        end
        if best and not K.dressing then K.dressing=true task.spawn(function() local ok,err=pcall(dress,best) K.dressing=nil if ok then if best.m and best.f then best.f.Transparency=1 end else K.errors+=1 K.last=err warn("[NYD] "..c.name..": "..tostring(err)) end end) end
    end
    -- far: from the edge of the quarter, squared
    function K.edge(at) local L=P.LAND local x,z=at.X-X,at.Z local dx,dz=max(0,L[1]-x,x-L[3]),max(0,L[2]-z,z-L[4]) return dx*dx+dz*dz,x,z end
    local frame=0
    function K.tick(at) -- answers true every twelfth frame, when slow things are due
        frame+=1 if not K.ready then if frame%30==0 and farKit() then K.ready=true for _,t in ipairs(things) do bodies(t) end end return false end
        if frame%12~=(c.beat or 0) then return false end
        local far2=K.edge(at) if far2<900^2 or K.close then K.look(at.X,at.Z) end K.close=far2<900^2
        local hh=G.light and G.light.hour and G.light.hour() or 12 local dark=hh>=18 or hh<6 if dark~=K.dark then K.dark=dark for _,t in ipairs(things) do if t.l then t.l.Transparency=dark and 0 or 1 end end end
        return true
    end
    return K
end
return Quarter
