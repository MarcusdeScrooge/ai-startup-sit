-- R149. REDWATER on the player's device: the picture of the quarter (plan and rules: module Redwater, houses: tools/rooms/redwater.py).
-- Every house stands twice: a far body of fifty triangles that is always there, and the real one that is put in its place near by, one
-- piece after another. At night the lit windows of the far bodies glow. The trains follow the clock of the server.
local View={}
local C,V,A=CFrame.new,Vector3.new,CFrame.Angles
local M,N=Enum.Material,Enum.NormalId
local pi,sin,cos,abs,min,max,floor,clamp,sqrt=math.pi,math.sin,math.cos,math.abs,math.min,math.max,math.floor,math.clamp,math.sqrt
local Red=require(script.Parent:WaitForChild("Redwater")) local Data=Red.DATA View.Red=Red
local function rgb(h) return Color3.fromRGB(floor(h/65536)%256,floor(h/256)%256,h%256) end
local IMG={letters=101937246476973,heron=83432916175589,koi=81204659689904,boombox=96536184073139,court=114035508810827}
local TRAIN=112068960194231
local GREEN,IRON,CONC=0x4D7565,0x24282B,0x9B968C
-- c: G,R,player,street,Park (module LunaPark),Rooms,Peds,store,breathe(),say(a,b,sec,color),chime(),oneShot(id,at,volume,speed,range),foot() -> root of the walker or nil
function View.client(c)
    local G,R,player=c.G,c.R,c.player local X=R.origin local O=C(X,0,0) local part,text,raise=c.Park.part,c.Park.text,c.Park.raise
    local K={zones={},errors=0} local top=Instance.new("Folder") top.Name="NYDRedwater" top.Parent=workspace K.top=top local base=Instance.new("Folder") base.Name="NYDRedwaterBase" base.Parent=top
    local clock=c.now or function() return workspace:GetServerTimeNow() end local shelf=game:GetService("ReplicatedStorage"):FindFirstChild("NYDAssets")
    local tags=game:GetService("CollectionService") local function night(p,range,power,tone) local l=Instance.new("PointLight") l.Color=rgb(tone or 0xFFD9A0) l.Range=range l.Brightness=power or 1 l.Shadows=false l.Enabled=false l.Parent=p tags:AddTag(l,"NYDNight") return p end
    local function pause() c.breathe() end local function qual() return G.quality or 2 end
    local function picture(p,face,id,tone) local d=Instance.new("Decal") d.Face=face d.Texture="rbxassetid://"..string.format("%.0f",id) if tone then d.Color3=rgb(tone) end d.Parent=p return d end
    -- ===== the ground: solid for cars at once, its look too. Every kind of ground has a stuff of its own
    local LOOK={Land={0x7E7A72,M.Concrete},Road={0x3A3C40,M.Asphalt},Walk={0x96928A,M.Concrete},Yard={0x55565A,M.Cobblestone},Plaza={0x8C5D4A,M.Brick},Lawn={0x6B7650,M.Grass},Wood={0x8F6B47,M.WoodPlanks},Dock={0x6D6B67,M.Slate},Rail={0x8D8579,M.Concrete}}
    Red.deck(function(kind,cf,size)
        if kind=="Deck" then return end -- high over the street
        local w=O*cf local q=LOOK[kind] local flat=q~=nil and kind~="Rail" R.space.add(w,size,flat and q[2] or M.Concrete,nil,nil,not flat) if not q then return end
        local p=part(base,w,size,G.winter and kind=="Lawn" and 0xD6DEE6 or q[1],G.winter and kind=="Lawn" and M.Snow or q[2]) p.Name="RW_"..kind
    end)
    -- ===== houses: far bodies out of one file, F01.. with the lit windows L01..
    local far,ref={},nil
    local function farKit()
        shelf=shelf or game:GetService("ReplicatedStorage"):FindFirstChild("NYDAssets") local m=shelf and shelf:FindFirstChild(Data.far.model) if not m then return false end
        ref=m:FindFirstChild("REF",true) if not ref then return false end local k=.2/ref.Size.Y local turn=A(0,pi,0)
        for _,p in ipairs(m:GetDescendants()) do if p:IsA("MeshPart") then local s,i=p.Name:match("^([FL])(%d%d)") if s then i=tonumber(i) local rel=ref.CFrame:ToObjectSpace(p.CFrame) far[s..i]={part=p,size=p.Size*k,cf=turn*C(rel.Position*k+V(200*i,0,0))*rel.Rotation} end end end
        return far.F1~=nil
    end
    local function plate(e,cf,parent) local p=e.part:Clone() p.Size=e.size p.CFrame=cf*e.cf p.Anchored=true p.CanCollide=false p.CanTouch=false p.CanQuery=false p.CastShadow=false p.Color=Color3.new(1,1,1) p.Material=M.SmoothPlastic p.Reflectance=0 p.Name="Far" p.Parent=parent return p end
    local things={} K.things=things
    local function thing(kind,cf,big) things[#things+1]={kind=kind,d=Data[kind],cf=O*cf,at=(O*cf).Position,big=big or 0} return things[#things] end
    for _,h in ipairs(Red.HOUSES) do thing(h.kind,h.cf,max(Red.SIZE[h.kind][1],Red.SIZE[h.kind][2])*.4) end
    for _,x in ipairs(Red.SPANS) do thing("el_span",C(x,0,Red.EL.z),20) end for _,s in ipairs(Red.STATIONS) do thing(s.kind,C(s.x,0,Red.EL.z),50) end
    local function bodies() for i,t in ipairs(things) do if i%6==0 then task.wait() end local e=far["F"..t.d.far] if e then t.f=plate(e,t.cf,base) end local l=far["L"..t.d.far] if l then t.l=plate(l,t.cf,base) t.l.Color=rgb(0xD9A25C) t.l.Material=M.Neon t.l.Transparency=1 t.l.Name="Lit" end end end
    local function dress(t)
        shelf=shelf or game:GetService("ReplicatedStorage"):FindFirstChild("NYDAssets") local src=shelf and shelf:FindFirstChild(t.d.model) if not src then return false end
        local m=Instance.new("Model") m.Name="Red_"..t.kind local t0=os.clock()
        if c.Rooms.dress(m,src,t.cf,function() if os.clock()-t0>.002 then pause() t0=os.clock() end end)==0 then m:Destroy() return false end
        for _,p in ipairs(m:GetChildren()) do p.CastShadow=qual()>=3 end
        for _,s in ipairs(t.d.neon or {}) do part(m,t.cf*Red.frame(s),V(s.s[1],s.s[2],s.s[3]),tonumber(s.c,16),M.Neon) end
        for i,s in ipairs(t.d.live or {}) do if qual()>=2 or i==1 then night(part(m,t.cf*C(s.p[1],s.p[2],s.p[3]),V(.2,.2,.2),0,nil,{alpha=1}),s.r,s.b,tonumber(s.c,16)) end end
        m.Parent=top t.m=m return true
    end
    local REACH={150,240,360,500}
    local function look(ex,ez)
        local reach=REACH[qual()] local best,bd local moved=0
        for _,t in ipairs(things) do
            local d=sqrt((t.at.X-ex)^2+(t.at.Z-ez)^2)-t.big local shown=t.m~=nil and t.m.Parent~=nil local on=d<reach+(shown and 50 or 0)
            if t.m then
                if shown~=on and moved<3 then moved+=1 t.m.Parent=on and top or nil if t.f then t.f.Transparency=on and 1 or 0 end end
                if not on and d>reach+700 then t.m:Destroy() t.m=nil end
            elseif on and t.f and (not bd or d<bd) then best,bd=t,d end
        end
        if best and not K.dressing then K.dressing=true task.spawn(function() local ok,err=pcall(dress,best) K.dressing=nil if ok then if best.m and best.f then best.f.Transparency=1 end else K.errors+=1 K.last=err warn("[NYD] redwater house: "..tostring(err)) end end) end
    end
    K.look=look
    -- ===== near by: what makes a street
    local BUILD={} local WHITE,YELLOW=0xE6E4DA,0xE8B23A
    local ZX,XZ=Red.ROWS,Red.COLS
    local function nearCross(x,far_) for _,q in ipairs(XZ) do if abs(x-q[1])<q[2]+far_ then return true end end return false end
    local function atStation(x) for _,s in ipairs(Red.STATIONS) do if abs(x-s.x)<100 then return true end end return false end
    local function lamp(f,x,z,dir,lit) -- the crook of old New York: dir where the street lies
        local p=O*C(x,.35,z)*A(0,dir,0) part(f,p*C(0,.9,0),V(1.3,1.8,1.3),IRON,M.Metal) part(f,p*C(0,8,0),V(.42,16,.42),IRON,M.Metal) part(f,p*C(0,16.3,1.3),V(.3,.3,3),IRON,M.Metal) part(f,p*C(0,15.7,2.7),V(1.5,.4,1.5),IRON,M.Metal)
        local l=part(f,p*C(0,15.1,2.7),V(1.1,.9,1.1),0xFFE2AE,M.Neon) if lit then night(l,38,1.15) end
    end
    local function bench(f,cf) part(f,cf*C(0,1.6,0),V(7,.3,2),0x7A5638,M.WoodPlanks) part(f,cf*C(0,2.9,-1),V(7,1.3,.25),0x7A5638,M.WoodPlanks) for _,s in ipairs({-1,1}) do part(f,cf*C(s*2.8,.8,0),V(.35,1.6,1.9),IRON,M.Metal) end end
    local function bits(f,cf,i) -- hydrant, letter box, bin, paper boxes, crates
        i=i%5 if i==0 then part(f,cf*C(0,1,0)*A(0,0,pi/2),V(2,1,1),0xB93A2C,nil,{shape=Enum.PartType.Cylinder}) part(f,cf*C(0,2.1,0),V(.9,.6,.9),0xC9CDD0,M.Metal) part(f,cf*C(0,1.3,0),V(1.7,.5,.5),0xC9CDD0,M.Metal)
        elseif i==1 then part(f,cf*C(0,2,0),V(1.8,2.8,1.7),0x23457A) part(f,cf*C(0,3.4,0)*A(0,pi/2,pi/2),V(1.8,1.8,1.7),0x23457A,nil,{shape=Enum.PartType.Cylinder}) part(f,cf*C(0,.4,0),V(1.4,.8,1.3),IRON)
        elseif i==2 then part(f,cf*C(0,1.5,0)*A(0,0,pi/2),V(3,2,2),0x3C4A42,M.DiamondPlate,{shape=Enum.PartType.Cylinder}) part(f,cf*C(.2,3.1,0)*A(.2,.4,0),V(1.5,.5,1.4),0x1D1F22)
        elseif i==3 then for k,q in ipairs({0xC43A2F,0x2F7F8F,0xE0A83A}) do part(f,cf*C((k-2)*1.6,1.6,0),V(1.4,2.4,1.3),q) part(f,cf*C((k-2)*1.6,2.1,.67),V(1.1,.9,.05),0xE8E4D8) part(f,cf*C((k-2)*1.6,.25,0),V(.9,.5,.9),IRON) end
        else for k=0,2 do part(f,cf*C((k%2)*1.5-.7,.6+floor(k/2)*1.2,0)*A(0,k*.3,0),V(1.6,1.1,1.5),({0x9A6A3C,0x3F7A5A,0xB0452F})[k+1],M.WoodPlanks) end end
    end
    local function eastWest(f,row,x0,x1,o) -- markings, lamps, trees, small things of a street along x
        local z,w=ZX[row][1],ZX[row][2] local q=qual() local n=0
        for x=x0,x1,26 do if not nearCross(x,8) then part(f,O*C(x,.075,z),V(11,.05,.45),YELLOW) end end
        for _,k in ipairs(XZ) do if k[1]>x0 and k[1]<x1 then for _,s in ipairs({-1,1}) do for i=-floor(w/4.2),floor(w/4.2) do part(f,O*C(k[1]+s*(k[2]+5),.08,z+i*4),V(6.4,.05,2),WHITE) end end end end pause()
        for x=x0+9,x1,o.step*(q<=2 and 1.4 or 1) do n+=1 for _,s in ipairs({-1,1}) do if not nearCross(x,7) and not (o.skip and o.skip(x,s)) then
            local k=(n+(s>0 and 1 or 0))%3 local zz=z+s*(w+2.6)
            if k==0 and o.lamps then lamp(f,x,zz,s>0 and pi or 0,q>=3 or n%2==0) elseif k==1 and G.tree and o.trees then part(f,O*C(x,.37,zz),V(5,.1,4.4),0x4A3B2C,M.Ground) G.tree(f,O*C(x,.3,zz),19+n%4*2.4,n*7+(s>0 and 3 or 0)) elseif q>=2 then bits(f,O*C(x,.35,zz)*A(0,s>0 and 0 or pi,0),n+(s>0 and 2 or 0)) end
        end end if n%3==0 then pause() end end
    end
    local function northSouth(f,i,z0,z1,o) local x,w=XZ[i][1],XZ[i][2] local q=qual() local n=0
        local function cross(z,far_) for _,r in pairs(ZX) do if abs(z-r[1])<r[2]+far_ then return true end end return false end
        for z=z0,z1,26 do if not cross(z,8) then part(f,O*C(x,.075,z),V(.45,.05,11),YELLOW) end end
        for _,r in pairs(ZX) do for _,s in ipairs({-1,1}) do local at=r[1]+s*(r[2]+5) if at>z0 and at<z1 then for k=-3,3 do part(f,O*C(x+k*3.8,.08,at),V(2,.05,6.4),WHITE) end end end end pause()
        for z=z0+11,z1,o.step*(q<=2 and 1.4 or 1) do n+=1 for _,s in ipairs({-1,1}) do if not cross(z,7) then local k=(n+(s>0 and 1 or 0))%3 local xx=x+s*(w+2.6)
            if k==0 then lamp(f,xx,z,s>0 and -pi/2 or pi/2,q>=3 or n%2==0) elseif k==1 and G.tree then part(f,O*C(xx,.37,z),V(4.4,.1,5),0x4A3B2C,M.Ground) G.tree(f,O*C(xx,.3,z),18+n%4*2.2,n*11+i*3+(s>0 and 5 or 0)) elseif q>=2 then bits(f,O*C(xx,.35,z)*A(0,s>0 and pi/2 or -pi/2,0),n+i) end
        end end if n%3==0 then pause() end end
    end
    local function mural(f,cf,w,h,id) local p=part(f,cf,V(w,h,.12),0xFFFFFF) picture(p,N.Back,id) return p end -- looks along +z of cf
    local function people(f,list) local n=({3,6,10,14})[qual()] for i,q in ipairs(list) do if i<=n then local ok,a=pcall(c.Peds.actor,f,130+q[5]+i,O*C(q[1],.35,q[2])*A(0,q[3]+pi,0),q[4]) if ok and a then K.actors[#K.actors+1]=a end pause() end end end K.actors={}
    local function steam(f,x,z) local p=part(f,O*C(x,.1,z)*A(0,0,pi/2),V(.12,3.4,3.4),0x2A2C2F,M.DiamondPlate,{shape=Enum.PartType.Cylinder}) local h=part(f,O*C(x,.3,z),V(1.4,.2,1.4),0,nil,{alpha=1}) local e=Instance.new("ParticleEmitter") e.Texture="rbxasset://textures/particles/smoke_main.dds" e.Rate=G.effects==false and 0 or 5 e.Lifetime=NumberRange.new(2.2,3.6) e.Speed=NumberRange.new(4,7) e.SpreadAngle=Vector2.new(9,9) e.Size=NumberSequence.new({NumberSequenceKeypoint.new(0,1.6),NumberSequenceKeypoint.new(1,7)}) e.Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,.72),NumberSequenceKeypoint.new(1,1)}) e.Color=ColorSequence.new(rgb(0xDDE2E6)) e.LightInfluence=1 e.Parent=h end
    local function string_(f,a,b,n,sag,lit) for i=0,n do local u=i/n local p=a:Lerp(b,u)-V(0,sag*4*u*(1-u),0) local l=part(f,C(p),V(.55,.55,.55),({0xFFE0A0,0xFFC070,0xFFF0CC})[i%3+1],M.Neon,{shape=Enum.PartType.Ball}) if lit and i==floor(n/2) then night(l,30,1) end end end
    -- the streets by quarters: east (the neck), middle, west
    function BUILD.east(f)
        eastWest(f,"bridge",-3440,-2800,{step=30,lamps=true,trees=true}) eastWest(f,"avenue",-3440,-2800,{step=30,lamps=true,trees=true}) eastWest(f,"vernon",-3440,-3120,{step=34,skip=function(x) return atStation(x) end}) northSouth(f,1,1120,1826,{step=33})
        northSouth(f,2,910,1826,{step=36}) steam(f,-3200,1853) steam(f,-3300,1478) steam(f,-3108,1300) pause()
        -- the diner on the shore, benches on the boards, a lawn with trees
        for i=0,6 do bench(f,O*C(-3380+i*64,.42,1003)*A(0,pi,0)) if i%2==0 then lamp(f,-3350+i*64,1009,pi,true) end end if G.tree then for i=0,9 do G.tree(f,O*C(-3392+i*47+(i%2)*9,.3,1026+(i*23)%20),20+i%3*4,i*5+2) if i%4==3 then pause() end end end
        for i=0,5 do bench(f,O*C(-3370+i*72,.42,1951)) if i%2==1 then lamp(f,-3340+i*72,1944,0,true) end end
        part(f,O*C(-3250,.42,1080),V(70,.1,14),0x4B4D50,M.Asphalt) for i=0,6 do part(f,O*C(-3280+i*10,.5,1080),V(.35,.05,12),WHITE) end
        -- the yard behind the ROYALE: the lowriders meet here
        local w=O*C(-3298,.45,1640) string_(f,(w*C(-52,15,-60)).Position,(w*C(52,15,-60)).Position,14,3,true) string_(f,(w*C(-52,15,-10)).Position,(w*C(52,15,-10)).Position,14,3,true) for _,s in ipairs({-1,1}) do for _,z in ipairs({-60,-10}) do part(f,w*C(s*52,7.5,z),V(.4,15,.4),IRON,M.Metal) end end
        mural(f,O*C(-3298,26,1726.4)*A(0,pi,0),72,36,IMG.letters)
        people(f,{{-3330,1600,1.2,"talk",1},{-3322,1602,-1.6,"idle",2},{-3270,1660,2.4,"phone",3},{-3262,1612,-.6,"talk",4},{-3258,1616,2.4,"idle",5},{-3308,1836,0,"idle",6},{-3296,1834,.3,"phone",7},{-3252,1076,pi,"idle",8},{-3100,1002,pi,"phone",9},{-3180,1950,0,"idle",10}})
    end
    function BUILD.middle(f)
        eastWest(f,"bridge",-4100,-3441,{step=30,lamps=true,trees=true}) eastWest(f,"avenue",-4100,-3441,{step=30,lamps=true,trees=true,skip=function(x,s) return x>-3570 or s>0 and (x>-4000 and x<-3920) end}) eastWest(f,"vernon",-4100,-3441,{step=34,skip=function(x) return atStation(x) end})
        northSouth(f,3,1120,1826,{step=33}) steam(f,-3757,1210) steam(f,-3860,1471) steam(f,-3640,1103) pause()
        -- the ball court under the railway
        local q=Red.COURT local p=part(f,O*C(q.x,.40,q.z),V(q.w,.12,q.d),0xFFFFFF) picture(p,N.Top,IMG.court) shelf=shelf or game:GetService("ReplicatedStorage"):FindFirstChild("NYDAssets") local src=shelf and shelf:FindFirstChild(Data.hoop.model)
        for i,h in ipairs(Red.HOOPS) do if src then local m=Instance.new("Model") m.Name="Hoop" c.Rooms.dress(m,src,O*C(h.x,.4,q.z)*A(0,h.turn*pi/2,0)) m.Parent=f end end pause()
        for _,s in ipairs({-1,1}) do for z=-28,28,14 do part(f,O*C(q.x+s*56,6,q.z+z),V(.3,12,.3),0x7E868A,M.Metal) end for _,y in ipairs({.8,6,11.8}) do part(f,O*C(q.x+s*56,y,q.z),V(.18,.18,56),0x7E868A,M.Metal) end local net=part(f,O*C(q.x+s*56,6,q.z),V(.06,11.4,56),0x9AA2A6,M.DiamondPlate,{alpha=.78}) net.Name="Mesh" end
        local wall=O*C(-3594,6.2,1318) part(f,wall,V(40,12.4,1.4),0x2A7480,M.Concrete,{shadow=true}) for _,s in ipairs({0,pi}) do mural(f,wall*A(0,s,0)*C(0,0,.78),12,12,IMG.koi) part(f,wall*A(0,s,0)*C(0,-1.4,.72),V(40,.35,.06),0xF2EFE6) end
        for i=0,2 do part(f,O*C(-3594,.9+i*1.1,1404+i*2.2),V(60,.4,2.2),0x7E868A,M.Metal) for _,x in ipairs({-28,-9,9,28}) do part(f,O*C(-3594+x,.5+i*.55,1404+i*2.2),V(.3,.8+i*1.1,1.8),IRON,M.Metal) end end pause()
        string_(f,(O*C(-3680,18,1330)).Position,(O*C(-3508,18,1330)).Position,20,5,true) string_(f,(O*C(-3680,18,1424)).Position,(O*C(-3508,18,1424)).Position,20,5,true) for _,x in ipairs({-3680,-3508}) do for _,z in ipairs({1330,1424}) do part(f,O*C(x,9,z),V(.45,18,.45),IRON,M.Metal) end end
        for i,s in ipairs({{-3662,1262},{-3640,1250},{-3540,1250},{-3522,1264}}) do local t=O*C(s[1],.4,s[2]) part(f,t*C(0,2.3,0),V(6,.3,3),0x8A5F3F,M.WoodPlanks) for _,k in ipairs({-1,1}) do part(f,t*C(0,1.4,k*2.6),V(6,.3,1.3),0x8A5F3F,M.WoodPlanks) part(f,t*C(k*2.4,1.1,0),V(.35,2.2,4.6),IRON,M.Metal) end if i%2==1 then local u=O*C(s[1],.4,s[2]) part(f,u*C(0,5.6,0),V(.25,8,.25),IRON,M.Metal) for k=0,7 do part(f,u*C(0,9.4,0)*A(0,k*pi/4,0)*C(0,0,2.2)*A(.3,0,0),V(3.7,.1,4.6),k%2==0 and 0xE0603A or 0xF4ECDC,M.Fabric) end end end pause()
        if G.tree then for i,s in ipairs({{-3680,1210},{-3510,1212},{-3682,1290},{-3506,1296},{-3650,1200},{-3556,1204},{-3512,1712},{-3552,1770},{-3548,1812}}) do G.tree(f,O*C(s[1],.3,s[2]),22+i%3*3,i*9+4) end end pause()
        -- murals on the bare walls, music from a box beside the court
        mural(f,O*C(-3574.4,27,1794)*A(0,pi/2,0),40,30,IMG.boombox) mural(f,O*C(-3574.4,30,1527)*A(0,pi/2,0),36,48,IMG.heron)
        local b=O*C(-3634,2.6,1409)*A(0,pi,0) part(f,b,V(3.4,1.9,1),0x17191D) for _,s in ipairs({-1,1}) do part(f,b*C(s*1.05,-.1,.52)*A(0,pi/2,0),V(.08,1.2,1.2),0xC9CED6,nil,{shape=Enum.PartType.Cylinder}) end part(f,b*C(0,1.2,0),V(3,.2,.3),IRON)
        local snd=Instance.new("Sound") snd.Name="CourtMusic" local list={122920514853213,125586394550795,140486290054589,133998356068434} snd.SoundId="rbxassetid://"..string.format("%d",list[floor(os.time()/300)%#list+1]) snd.Volume=G.muted and 0 or .34 snd.RollOffMode=Enum.RollOffMode.InverseTapered snd.RollOffMinDistance=18 snd.RollOffMaxDistance=210 snd.Looped=true snd.Parent=part(f,b,V(.2,.2,.2),0,nil,{alpha=1}) pcall(function() snd:Play() end) K.music=snd
        people(f,{{-3610,1403,0,"idle",11},{-3604,1403,.2,"talk",12},{-3580,1404,-.2,"phone",13},{-3640,1262,1.4,"talk",14},{-3634,1262,-1.6,"idle",15},{-3585,1290,0,"idle",16},{-3594,1291,0,"phone",17},{-3640,1454,0,"idle",18},{-3532,1812,0,"talk",19},{-3526,1812,pi,"idle",20},{-3830,1833,0,"phone",21},{-3770,1290,pi/2,"idle",22}})
    end
    function BUILD.west(f)
        eastWest(f,"bridge",-4386,-4080,{step=36,lamps=true}) eastWest(f,"avenue",-4386,-4080,{step=36,lamps=true}) northSouth(f,4,1120,1826,{step=36}) steam(f,-4090,1700) steam(f,-4250,1097) pause()
        -- yards of the warehouses: containers, pallets, drums, two lamps on masts
        for k,z in ipairs({1290,1660}) do for i=0,7 do local s=O*C(-4330+(i%4)*46,0,z+(i>3 and 34 or -30))*A(0,(i*37%7-3)*.03,0) local color=({0x3E6B8C,0xB5452F,0x4B7A52,0xC98B2B,0x6A5A8C,0x8C8F94})[(i+k)%6+1] part(f,s*C(0,4.7,0),V(38,8.6,8.4),color,M.CorrodedMetal,{shadow=true}) if i%3==0 then part(f,s*C(3,13.3,.6)*A(0,.05,0),V(38,8.6,8.4),0x8C8F94,M.CorrodedMetal,{shadow=true}) end end
            for i=0,5 do part(f,O*C(-4200+(i%3)*3,1.7,z+floor(i/3)*3)*A(0,0,pi/2),V(2.8,2.2,2.2),i%2==0 and 0x2F5F7F or 0xB04A2C,M.Metal,{shape=Enum.PartType.Cylinder}) end for i=0,3 do part(f,O*C(-4160,.6+i*.7,z),V(6,.5,6),0x9A7448,M.WoodPlanks) end
            part(f,O*C(-4238,13,z),V(.8,26,.8),IRON,M.Metal) night(part(f,O*C(-4238,26,z),V(4,.6,4),0xF2F6FF,M.Neon),60,1.4,0xF2F6FF) pause() end
        mural(f,O*C(-3691.7,17,1919)*A(0,pi/2,0),60,30,IMG.letters) mural(f,O*C(-3921.2,17,1919)*A(0,-pi/2,0),30,30,IMG.koi)
        people(f,{{-4120,1690,-pi/2,"phone",23},{-4236,1836,0,"idle",24},{-4180,1290,.6,"talk",25},{-4176,1293,-2.4,"idle",26}})
    end
    function BUILD.towers(f) -- paths, trees, benches and a playground between the towers
        for _,x in ipairs({-3640,-3830,-4020,-4215}) do part(f,O*C(x,.4,1040),V(10,.12,64),0xA39D90,M.Pavement) end part(f,O*C(-3930,.41,1008),V(700,.12,9),0xA39D90,M.Pavement) pause()
        if G.tree then for i=0,23 do local x=-4340+(i*131)%780 local z=884+(i*67)%178 local ok=true for _,h in ipairs(Red.HOUSES) do if h.kind=="tower" and abs(h.x-x)<52 and abs(h.z-z)<52 then ok=false end end if abs(z-1008)<9 then z+=16 end if ok and (qual()>=3 or i%2==0) then G.tree(f,O*C(x,.3,z),22+i%4*3,i*17+1) end if i%5==4 then pause() end end end
        for i=0,7 do bench(f,O*C(-4260+i*86,.42,1001)) if i%2==0 then lamp(f,-4230+i*86,1014,pi,true) end end for i=0,4 do lamp(f,-4300+i*170,881,0,true) bench(f,O*C(-4260+i*170,.4,871)*A(0,pi,0)) end pause()
        local g=O*C(-3735,.42,960) part(f,g,V(56,.14,52),0xB8633F,M.Rubber or M.Fabric) for _,s in ipairs({-1,1}) do part(f,g*C(-14+s*7,5,-8)*A(0,0,s*.14),V(.5,10.4,.5),0x2F7F8F,M.Metal) end part(f,g*C(-14,10,-8),V(16,.5,.5),0x2F7F8F,M.Metal) for i=-1,1,2 do for _,s in ipairs({-1,1}) do part(f,g*C(-14+i*3.4+s*.9,6.2,-8),V(.08,7.4,.08),0xB9BEC2,M.Metal) end part(f,g*C(-14+i*3.4,2.5,-8),V(2.2,.2,1.1),0xE0A83A) end
        part(f,g*C(12,5.4,2),V(6,.4,6),0xE0A83A) for _,a in ipairs({{-1,-1},{1,-1},{-1,1},{1,1}}) do part(f,g*C(12+a[1]*2.8,4.6,2+a[2]*2.8),V(.4,9.2,.4),0xC43A2F,M.Metal) end part(f,g*C(12,2.9,11)*A(.58,0,0),V(3,.25,10),0xE0603A) part(f,g*C(12,9.6,2),V(7.4,.4,7.4),0x2F7F8F)
        people(f,{{-3700,1004,pi,"idle",27},{-3720,940,.4,"talk",28},{-3716,943,-2.4,"idle",29},{-3905,1006,pi,"phone",30},{-4100,1005,0,"idle",31}})
    end
    function BUILD.docks(f) -- containers between the warehouses and the arena, two cranes over the south shore, a ship that waits for them
        local TONES={0x3E6B8C,0xB5452F,0x4B7A52,0xC98B2B,0x6A5A8C,0x8C8F94} local n=0
        for _,x in ipairs({-4320,-4278,-4236,-4194,-4152,-4110,-4068,-3880,-3838,-3796,-3754}) do for r=0,1 do for h=0,(x*7+r*3)%3 do n+=1 local w=O*C(x+(n%3-1)*.7,4.7+h*8.7,1984+r*12)*A(0,(n%5-2)*.008,0) part(f,w,V(39,8.5,8.4),TONES[n*5%6+1],M.CorrodedMetal,{shadow=h==0}) if h==0 or n%2==0 then for _,k in ipairs({-1,1}) do part(f,w*C(k*19.5,0,0),V(.4,8.6,8.6),0x2B2D30,M.Metal) end end end end if n%4==0 then pause() end end
        for i,x in ipairs({-4180,-3930}) do local g=O*C(x,0,3072) local YEL=i==1 and 0xE0A028 or 0xC8452E
            for _,a in ipairs({-1,1}) do for _,b in ipairs({-1,1}) do part(f,g*C(a*22,34,b*20),V(3,68,3),YEL,M.Metal,{shadow=true}) end part(f,g*C(a*22,30,0),V(2,2,40),YEL,M.Metal) part(f,g*C(a*22,49,0)*A(math.atan(38/40),0,0),V(1.4,1.4,55),YEL,M.Metal) part(f,g*C(a*22,1.4,0),V(4.4,2.8,48),IRON,M.Metal) end
            for _,b in ipairs({-1,1}) do part(f,g*C(0,67,b*20),V(47,3,3),YEL,M.Metal) end for _,a in ipairs({-1,1}) do part(f,g*C(a*8,70,24),V(2.6,4,150),YEL,M.Metal,{shadow=true}) part(f,g*C(a*8,84,46)*A(-.36,0,0),V(.5,.5,84),IRON,M.Metal) end part(f,g*C(0,88,8),V(18,3,3),YEL,M.Metal) for _,a in ipairs({-1,1}) do part(f,g*C(a*8,79,8),V(2,20,2),YEL,M.Metal) end
            part(f,g*C(0,66,6),V(9,8,9),0xE8E4D8,nil,{shadow=true}) part(f,g*C(0,65.6,10.6),V(8,5,.3),0x32454F,M.Glass) for _,a in ipairs({-5,5}) do part(f,g*C(a,52,66),V(.25,34,.25),IRON,M.Metal) end part(f,g*C(0,34.4,66),V(14,1.4,7),YEL,M.Metal) part(f,g*C(0,29.4,66)*A(0,pi/2,0),V(8.4,8.5,39),TONES[i*2],M.CorrodedMetal,{shadow=true}) night(part(f,g*C(0,69.4,40),V(3,.4,3),0xFFF0D0,M.Neon),60,1.6,0xFFF0D0) pause() end
        local s=O*C(-4050,-7,3190) part(f,s*C(0,6,0),V(250,18,44),0x24303C,nil,{shadow=true}) part(f,s*C(0,-1.4,0),V(251,5,44.6),0x8E2F27) for _,k in ipairs({-1,1}) do part(f,s*C(125,6,k*11)*A(0,k*-.0,0),V(16,18,22),0x24303C) end part(f,s*C(140,7,0)*A(0,pi/4,0),V(31,16,31),0x24303C) part(f,s*C(0,15.4,0),V(246,.6,40),0x7A3B30,M.Metal)
        part(f,s*C(-104,30,0),V(26,30,36),0xE9E5DA,nil,{shadow=true}) for h=0,2 do part(f,s*C(-104,22+h*8,0),V(26.4,2.6,36.4),0x2F4552,M.Glass) end part(f,s*C(-104,46.4,0),V(18,3,40),0xE9E5DA) part(f,s*C(-110,54,0),V(7,14,9),0xB5452F) part(f,s*C(-110,57,0),V(7.2,3,9.2),0xF1EDE2) local t=part(f,s*C(20,7,-22.2),V(120,9,.2),0x24303C) text(t,N.Front,"REDWATER STAR",0xE9E5DA,Enum.Font.GothamBlack,{far=900})
        for i=0,4 do for r=0,2 do for h=0,(i*5+r*2)%3+1 do n+=1 part(f,s*C(-66+i*41,20+h*8.6,-13+r*13),V(39,8.4,12),TONES[(n*5+i)%6+1],M.CorrodedMetal,{shadow=true}) end end if i%2==0 then pause() end end
    end
    local RECT={docks={-4400,1965,-3700,3240},east={-3440,985,-2800,1965},middle={-4100,1085,-3441,1965},west={-4400,1085,-4100,1965},towers={-4390,860,-3560,1085}}
    local function zone(name,on)
        local z=K.zones[name]
        if on and not z then local f=Instance.new("Folder") f.Name="NYDRed_"..name K.zones[name]={f=f} f.Parent=top
            task.spawn(function() if c.Park.slice then c.Park.slice() end local ok,err=pcall(BUILD[name],f) if not ok and f.Parent then K.errors+=1 K.last=err warn("[NYD] redwater "..name..": "..tostring(err)) end if K.zones[name] and K.zones[name].f==f then K.zones[name].done=true end end)
        elseif not on and z and z.done then if G.raze then G.raze(z.f) else z.f:Destroy() end K.zones[name]=nil if name=="middle" then K.music=nil end end
    end
    -- ===== the trains
    local trains={} for i=1,2 do trains[i]={x=nil,cars={}} end
    local function train(i,now,ex,ez,dt)
        local T=trains[i] local x,v,st=Red.train(i,now) local z=Red.trackZ(i) local d=sqrt((X+x-ex)^2+(z-ez)^2) if d>1900 then return end
        if not T.cars[1] then
            local e=far["F"..Data.el_car.far] if not e then return end
            for k=1,2 do local body=plate(e,O*C(x,Red.EL.y,z),top) body.Name="Train" T.cars[k]={f=body,e=e} end
            local h=part(top,O*C(x,Red.EL.y+4,z),V(1,1,1),0,nil,{alpha=1}) h.Name="TrainHeart" local s=Instance.new("Sound") s.SoundId="rbxassetid://"..string.format("%.0f",TRAIN) s.Looped=true s.Volume=0 s.RollOffMode=Enum.RollOffMode.InverseTapered s.RollOffMinDistance=30 s.RollOffMaxDistance=420 s.Parent=h T.h,T.s=h,s
            local sp=Instance.new("ParticleEmitter") sp.Texture="rbxasset://textures/particles/sparkles_main.dds" sp.Rate=0 sp.Lifetime=NumberRange.new(.2,.6) sp.Speed=NumberRange.new(10,26) sp.SpreadAngle=Vector2.new(70,70) sp.Acceleration=V(0,-70,0) sp.Size=NumberSequence.new(.4,0) sp.LightEmission=1 sp.Color=ColorSequence.new(rgb(0xBFE0FF),rgb(0xFFB060)) sp.Parent=h T.spark=sp
        end
        local lively=abs(v)>2 local sway=lively and sin(now*9)*.012 or 0
        for k,q in ipairs(T.cars) do
            local cf=O*C(x+(k==1 and -28 or 28),Red.EL.y,z)*A(sway*(k==1 and 1 or -1),0,0)
            local near=d<REACH[qual()]+60 if near and not q.m and not K.dressing then local src=shelf and shelf:FindFirstChild(Data.el_car.model) if src then local m=Instance.new("Model") m.Name="TrainCar" if c.Rooms.dress(m,src,C())>0 then q.m=m q.list,q.frames={},{} for _,p in ipairs(m:GetChildren()) do q.list[#q.list+1]=p q.frames[#q.frames+1]=p.CFrame p.CastShadow=qual()>=3 end m.Parent=top else m:Destroy() end end end
            if q.m then if (q.m.Parent~=nil)~=near then q.m.Parent=near and top or nil end if near then for j,p in ipairs(q.list) do p.CFrame=cf*q.frames[j] end end end
            local t=q.m and near and 1 or 0 if q.f.Transparency~=t then q.f.Transparency=t end if t==0 then q.f.CFrame=cf*q.e.cf end
        end
        T.h.CFrame=O*C(x,Red.EL.y+1,z) local vol=(G.muted or d>420) and 0 or clamp(abs(v)/40,0,1)*.75 if vol>0 and not T.s.IsPlaying then pcall(function() T.s:Play() end) elseif vol==0 and T.s.IsPlaying then T.s:Stop() end if vol>0 then T.s.Volume=vol T.s.PlaybackSpeed=.72+clamp(abs(v)/60,0,1)*.4 end
        if lively and abs(v)>20 and d<360 and G.effects~=false and qual()>=2 and now>(T.next or 0) then T.next=now+.35+math.random()*1.6 T.spark:Emit(math.random(5,14)) end
        T.x=x
    end
    -- the boards of the stations: how long until the next train
    local boards,boardAt={},0 function K.eta(s,now) local best for i=1,2 do for u=0,Red.ROUND,1 do local _,_,st=Red.train(i,now+u) if st==s then best=min(best or 1e9,u) break end end end return best end
    local function signs(now,ex,ez)
        if now<boardAt then return end boardAt=now+1
        for k,s in ipairs(Red.STATIONS) do local d=sqrt((X+s.x-ex)^2+(Red.EL.z-ez)^2)
            if d<330 then if not boards[k] then boards[k]={} for _,key in ipairs({"boarda","boardb"}) do local m=Data[s.kind].marks[key] if m then for _,dx in ipairs({-40,0,40}) do local p=part(top,O*C(s.x+dx,m[2],Red.EL.z+m[3])*A(0,m[4] or 0,0)*C(0,0,.12),V(10.6,3.3,.08),0x16181C) boards[k][#boards[k]+1]=text(p,N.Back,s.name,0xF4F6F8,Enum.Font.GothamBold,{ppu=22,far=180}) end end end end
                local eta=K.eta(k,now) local words=eta<=0 and s.name.."\nПОЕЗД НА ПЛАТФОРМЕ" or s.name.."\nПОЕЗД ЧЕРЕЗ "..string.format("%d:%02d",floor(eta/60),floor(eta%60)) for _,l in ipairs(boards[k]) do if l.Text~=words then l.Text=words end end end
        end
    end
    -- whoever rides sits where his seat is
    local Players=game:GetService("Players") local function riders(now)
        local all={player} for _,p in ipairs(Players:GetPlayers()) do if p~=player then all[#all+1]=p end end
        for _,p in ipairs(all) do local q=p:GetAttribute("El") if q then local i,n=q:match("^(%d):(%d+)$") local ch=p.Character local r=ch and ch:FindFirstChild("HumanoidRootPart") if i and r then local x=Red.train(tonumber(i),now) r.CFrame=O*Red.seat(tonumber(i),x,tonumber(n)) local h=ch:FindFirstChildOfClass("Humanoid") if h and not h.Sit then h.Sit=true end end end end
    end
    -- ===== the screen: getting out of the train, the ball
    local net=c.store:WaitForChild("RedNet",40) K.net=net
    local gui=Instance.new("ScreenGui") gui.Name="NYDRedUi" gui.ResetOnSpawn=false gui.IgnoreGuiInset=true gui.DisplayOrder=44 gui.Enabled=false gui.Parent=player:WaitForChild("PlayerGui") local scale=Instance.new("UIScale") scale.Parent=gui K.gui=gui
    local function box(class,w,h,pos,anchor,color,round,parent) local b=Instance.new(class) b.BorderSizePixel=0 b.BackgroundColor3=rgb(color) b.AnchorPoint=anchor b.Size=UDim2.fromOffset(w,h) b.Position=pos if round then local u=Instance.new("UICorner") u.CornerRadius=UDim.new(0,round) u.Parent=b end if class~="Frame" then b.Font=Enum.Font.GothamBlack b.TextSize=18 b.TextColor3=rgb(0xFFFFFF) b.Text="" end b.Parent=parent or gui return b end
    local MID=Vector2.new(.5,1) local off=box("TextButton",250,52,UDim2.new(.5,0,1,-34),MID,0x2B3A38,14) off.Text="СОЙТИ" local shot=box("TextButton",190,60,UDim2.new(.5,0,1,-30),MID,0xE0603A,18) shot.Text="БРОСОК" shot.TextSize=22
    local bar=box("Frame",330,22,UDim2.new(.5,0,1,-106),MID,0x14171C,11) local good=box("Frame",20,22,UDim2.fromScale(.5,0),Vector2.new(.5,0),0x57C78A,6,bar) local near_=box("Frame",50,22,UDim2.fromScale(.5,0),Vector2.new(.5,0),0x3B6E58,6,bar) near_.ZIndex=1 good.ZIndex=2 local pin=box("Frame",6,32,UDim2.new(0,0,.5,0),Vector2.new(.5,.5),0xFFFFFF,3,bar) pin.ZIndex=3
    local head=box("TextLabel",360,44,UDim2.new(.5,0,0,96),Vector2.new(.5,0),0x14171C,14) head.BackgroundTransparency=.15 K.off,K.shot,K.head,K.pin=off,shot,head,pin
    off.Activated:Connect(function() net:FireServer("out") end)
    local game_ function K.nearest() local r=c.foot() if not r then return nil end local b,bd for i=1,2 do local at=(O*Red.ring(i)).Position local d=(V(at.X,0,at.Z)-V(r.Position.X,0,r.Position.Z)).Magnitude if not bd or d<bd then b,bd=i,d end end return b,bd,r end
    function K.power(t) local u=(t*.78)%2 return u<1 and u or 2-u end
    local function throw() if not game_ or os.clock()-(game_.last or -9)<.8 then return end local i,d=K.nearest() if not i then return end if d>62 then c.say("ПОДОЙДИТЕ БЛИЖЕ К КОЛЬЦУ",nil,1.4) return end game_.last=os.clock() net:FireServer("throw",K.power(os.clock()-game_.t0),i) end K.throw=throw
    shot.Activated:Connect(throw) game:GetService("UserInputService").InputBegan:Connect(function(io,used) if not used and game_ and (io.KeyCode==Enum.KeyCode.E or io.KeyCode==Enum.KeyCode.ButtonX) then throw() end end)
    -- the flight of the ball, seen by everybody near
    local balls={} function K.fly(uid,i,power,hit,pts,row)
        local p=Players:GetPlayerByUserId(uid) or (uid==player.UserId and player) local ch=p and p.Character local r=ch and ch:FindFirstChild("HumanoidRootPart") if not r then return end
        local to=(O*Red.ring(i)).Position local from=r.Position+V(0,3.4,0) local d=(V(to.X,0,to.Z)-V(from.X,0,from.Z)).Magnitude local b=part(top,C(from),V(1.5,1.5,1.5),0xD9702E,M.Fabric,{shape=Enum.PartType.Ball}) b.Name="Ball"
        local flat=V(to.X-from.X,0,to.Z-from.Z) flat=flat.Magnitude>.1 and flat.Unit or V(1,0,0) local e=clamp((power-Red.best(d))*16,-2.6,2.6) balls[#balls+1]={p=b,t=os.clock(),from=from,to=hit and to or to+flat*(e==0 and 1.2 or e)+V(0,.35,0),hit=hit,flat=flat,s=e<0 and -1 or 1,len=.62+d*.011,h=5+d*.11}
        if uid==player.UserId and game_ then game_.n+=1 if hit then game_.sum+=pts c.say("+"..pts,row>=3 and "СЕРИЯ  "..row or nil,1.1,0x57C78A) else c.say("МИМО",nil,.9) end end
    end
    local function flight()
        local t=os.clock() for k=#balls,1,-1 do local b=balls[k] local u=(t-b.t)/b.len
            if u<1 then b.p.CFrame=C(b.from:Lerp(b.to,u)+V(0,b.h*4*u*(1-u),0))*A(-u*9,0,0)
            else if not b.rang then b.rang=true c.oneShot(b.hit and 109316755832781 or 109316755832781,b.to,b.hit and .35 or .6,b.hit and 2.1 or 1.3,120) end local w=t-b.t-b.len local p=b.to+(b.hit and V(0,0,0) or b.flat*(b.s*9*w))+V(0,(b.hit and -3 or 9)*w-34*w*w,0) if p.Y<1.2 then p=V(p.X,1.2+abs(sin(w*9))*max(0,1.6-w),p.Z) end b.p.CFrame=C(p)*A(w*6,0,0) if w>1.7 then b.p:Destroy() table.remove(balls,k) end end
        end
    end
    net.OnClientEvent:Connect(function(op,a,b,d,e,f,g)
        if op=="ball" then game_={t0=os.clock(),till=os.clock()+(a or 30),n=0,sum=0} c.say("30 СЕКУНД","ОСТАНОВИТЕ ПОЛОСУ В ЗЕЛЁНОМ",2.4,0x57C78A)
        elseif op=="fly" then K.fly(a,b,d,e,f,g) elseif op=="party" then c.say(a>1 and "ЛОУРАЙДЕР-ПАРТИ  •  МАШИН: "..a or "ЛОУРАЙДЕР-ПАРТИ",b>0 and "+$"..b..(a>1 and "   •   каждые 10 секунд" or "   •   рядом с друзьями платят больше") or "На сегодня касса пуста, танцуем для души",3,0xB86BFF) if b>0 then c.chime() end elseif op=="score" then c.say("ОЧКИ  "..tostring(a),(f and "ВАШ РЕКОРД" or "РЕКОРД  "..tostring(g)).."   •   +$"..tostring(e),4,0xF2B84B) c.chime() end
    end) K.game=function() return game_ end
    -- ===== every frame
    local frame=0 local L=Red.LAND
    function K.tick(at,dt)
        frame+=1 local x,z=at.X-X,at.Z local now=clock()
        local dx,dz=max(0,L[1]-x,x-L[3]),max(0,L[2]-z,z-L[4]) local far2=dx*dx+dz*dz K.active=far2<700^2
        if not K.ready then if frame%30==0 and not K.raising and farKit() then K.raising=true task.spawn(function() bodies() K.ready=true end) end return end
        if far2<1900^2 then for i=1,2 do train(i,now,at.X,at.Z,dt) end riders(now) end
        if frame%12==0 then
            if far2<900^2 or K.close then look(at.X,at.Z) end K.close=far2<900^2
            for name,r in pairs(RECT) do local a,b=max(0,r[1]-x,x-r[3]),max(0,r[2]-z,z-r[4]) zone(name,a*a+b*b<((K.zones[name] and 330 or 250)*(name=="docks" and 1.7 or 1)*({.8,1,1.2,1.4})[qual()])^2) end
            local hh=G.light and G.light.hour and G.light.hour() or 12 local dark=hh>=18 or hh<6 if dark~=K.dark then K.dark=dark for _,t in ipairs(things) do if t.l then t.l.Transparency=dark and 0 or 1 end end end
            if far2<500^2 then signs(now,at.X,at.Z) end if K.music then local v=G.muted and 0 or .34 if K.music.Volume~=v then K.music.Volume=v end end
        end
        if #balls>0 then flight() end
        if game_ then local left=game_.till-os.clock() local i,d=K.nearest()
            if left<=0 or not i or d>150 then game_=nil net:FireServer("done") else head.Text="ОЧКИ  "..game_.sum.."      "..max(0,math.ceil(left)).." С" local p=Red.best(d) good.Position=UDim2.fromScale(p,0) near_.Position=UDim2.fromScale(p,0) good.Size=UDim2.fromOffset(330*.07,22) near_.Size=UDim2.fromOffset(330*.17,22) pin.Position=UDim2.new(K.power(os.clock()-game_.t0),0,.5,0) end end
        local ride=player:GetAttribute("El") local show=ride~=nil or game_~=nil if gui.Enabled~=show then gui.Enabled=show end
        if show then local s=workspace.CurrentCamera.ViewportSize scale.Scale=clamp(min(s.X/900,s.Y/520),.62,1.25) off.Visible=ride~=nil shot.Visible,bar.Visible=game_~=nil,game_~=nil head.Visible=game_~=nil or ride~=nil if ride and not game_ then local _,_,st,left,nx=Red.train(tonumber(ride:sub(1,1)),now) head.Text=st and "ОТПРАВЛЕНИЕ ЧЕРЕЗ "..math.ceil(left) or Red.STATIONS[nx].name.."  ЧЕРЕЗ "..math.ceil(left).." С" end end
    end
    function K.pins(list) return list end
    return K
end
return View
