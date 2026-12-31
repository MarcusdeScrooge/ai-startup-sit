-- R163. THE FILMS of the big jobs (module Caper): how people stand, lean, point and carry; the back room where the jobs are planned; the shots.
-- Shots of one place follow each other in hard cuts (module Story). Every shot says where its camera goes, what is sharp, what one hears at the cut.
local Scenes={}
local V,C,A=Vector3.new,CFrame.new,CFrame.Angles
local min,max,pi,sin,cos,clamp,abs=math.min,math.max,math.pi,math.sin,math.cos,math.clamp,math.abs
local function smooth(k) k=clamp(k,0,1) return k*k*(3-2*k) end Scenes.smooth=smooth
-- +x turns a limb forwards and up, for the trunk and the head it means back and up
Scenes.POSE={
    stand={LeftShoulder={0,0,-.09},RightShoulder={0,0,.09},LeftElbow={.14,0,0},RightElbow={.14,0,0}},
    lean={Waist={-.46,0,0},Neck={.26,0,0},LeftShoulder={.98,0,-.16},RightShoulder={.98,0,.16},LeftElbow={.06,0,0},RightElbow={.06,0,0},LeftHip={.1,0,0},RightHip={-.12,0,0}},
    cross={LeftShoulder={.42,-1.1,0},RightShoulder={.5,1.1,0},LeftElbow={1.5,0,0},RightElbow={1.42,0,0},Waist={.04,0,0},LeftHip={.05,0,-.08},RightHip={-.04,0,.08}},
    point={RightShoulder={1.42,.1,.12},RightElbow={.08,0,0},LeftShoulder={0,0,-.1},LeftElbow={.5,0,0},Waist={0,.12,0}},
    explain={RightShoulder={.72,.2,.2},RightElbow={1.05,0,0},LeftShoulder={.3,-.2,-.14},LeftElbow={.9,0,0}},
    carry={LeftShoulder={.86,-.34,0},RightShoulder={.86,.34,0},LeftElbow={.62,0,0},RightElbow={.62,0,0},Waist={.05,0,0}},
    lift={LeftShoulder={1.5,-.3,0},RightShoulder={1.5,.3,0},LeftElbow={.2,0,0},RightElbow={.2,0,0},Neck={.16,0,0}},
    crouch={LeftHip={1.5,0,0},RightHip={.35,0,0},LeftKnee={-1.75,0,0},RightKnee={-1.7,0,0},Waist={-.34,0,0},Neck={.3,0,0},LeftShoulder={.7,0,-.1},RightShoulder={.7,0,.1},LeftElbow={.5,0,0},RightElbow={.5,0,0},drop=1.25},
    aim={RightShoulder={1.5,-.12,0},LeftShoulder={1.42,.42,0},RightElbow={.08,0,0},LeftElbow={.3,0,0}},
    rope={LeftHip={1.05,0,0},RightHip={.85,0,0},LeftKnee={-.75,0,0},RightKnee={-.55,0,0},LeftShoulder={2.55,0,-.12},RightShoulder={1.2,0,.1},LeftElbow={.35,0,0},RightElbow={.9,0,0},Waist={.1,0,0},Neck={-.35,0,0}},
    spread={Waist={.18,0,0},Neck={.35,0,0},LeftShoulder={.5,0,-1.35},RightShoulder={.5,0,1.35},LeftElbow={.7,0,0},RightElbow={.7,0,0},LeftHip={-.15,0,-.28},RightHip={-.15,0,.28},LeftKnee={-.7,0,0},RightKnee={-.7,0,0}},
    hang={LeftShoulder={2.5,0,-.3},RightShoulder={2.5,0,.3},LeftElbow={.5,0,0},RightElbow={.5,0,0},LeftHip={.25,0,-.06},RightHip={.1,0,.06},LeftKnee={-.35,0,0},RightKnee={-.2,0,0}},
    sit={LeftHip={1.52,0,-.08},RightHip={1.52,0,.08},LeftKnee={-1.45,0,0},RightKnee={-1.45,0,0},LeftShoulder={.5,0,-.05},RightShoulder={.5,0,.05},LeftElbow={.6,0,0},RightElbow={.6,0,0},drop=1.05},
}
local JOINTS={"Root","Waist","Neck","LeftHip","RightHip","LeftKnee","RightKnee","LeftAnkle","RightAnkle","LeftShoulder","RightShoulder","LeftElbow","RightElbow","LeftWrist","RightWrist"}
-- pose of a figure: name, clock, o: talk (he is speaking), from and mix (out of another pose), run (phase of the legs), look (turn of the head)
function Scenes.turns(name,t,o)
    o=o or {} local P,Q=Scenes.POSE[name] or Scenes.POSE.stand,o.from and Scenes.POSE[o.from] local k=smooth(o.mix or 1) local out={}
    for _,j in ipairs(JOINTS) do local a,b=P[j] or {0,0,0},Q and Q[j] or {0,0,0} if not Q then b=a end out[j]={b[1]+(a[1]-b[1])*k,b[2]+(a[2]-b[2])*k,b[3]+(a[3]-b[3])*k} end
    local function add(j,x,y,z) local q=out[j] q[1]+=x q[2]+=y or 0 q[3]+=z or 0 end
    add("Waist",sin(t*1.6)*.02) add("Neck",sin(t*1.6+1)*.015,(o.look or 0)+sin(t*.43)*.05) add("LeftShoulder",sin(t*1.6)*.02) add("RightShoulder",sin(t*1.6+.5)*.02)
    if o.talk then add("Neck",sin(t*6.1)*.05+sin(t*3.7)*.03,sin(t*2.3)*.09) if name~="carry" and name~="lift" and name~="lean" and name~="cross" and name~="point" then add("RightShoulder",.42+sin(t*2.6)*.16,.14,0) add("RightElbow",.72+sin(t*3.9)*.24) else add("Waist",sin(t*2.6)*.025) end end
    if o.run then local w,g=o.run,o.big or .6 add("LeftHip",sin(w)*g) add("RightHip",-sin(w)*g) add("LeftKnee",-max(0,-cos(w))*g*1.7) add("RightKnee",-max(0,cos(w))*g*1.7) if name=="stand" or name=="crouch" then add("LeftShoulder",-sin(w)*g*1.05) add("RightShoulder",sin(w)*g*1.05) add("LeftElbow",g*.9) add("RightElbow",g*.9) end add("Waist",-.16*g,sin(w)*.08) end
    return out,(Q and (Q.drop or 0)*(1-k) or 0)+(P.drop or 0)*(Q and k or 1)
end
-- c: G,R,X,Rooms,DATA,player,light,home(CFrame of the museum)
function Scenes.client(c)
    local G=c.G local pool=G.driverPool local rs=game:GetService("ReplicatedStorage") local K={}
    local function hx(h) return Color3.fromRGB(math.floor(h/65536)%256,math.floor(h/256)%256,h%256) end
    function K.act(f,cf,pose,t,o) -- cf: where his feet are
        if not f then return end local q,drop=Scenes.turns(pose,t,o) local j={} for k,a in pairs(q) do j[k]=A(a[1],a[2],a[3]) end pool:turn(f,j) if f.model.Parent~=K.set then f.model.Parent=K.set end
        local bounce=o and o.run and abs(cos(o.run))*.1*(o.big or .6)/.5 or 0 pool:set(f,cf*C(0,f.lift-drop-bounce,0)) for _,e in ipairs(f.extra or {}) do e[1].CFrame=e[2].CFrame*e[3] end
    end
    local function plain(ch) if not ch then return end local was=ch.Archivable ch.Archivable=true local ok,q=pcall(function() return ch:Clone() end) ch.Archivable=was if not ok or not q then return end
        for _,d in ipairs(q:GetDescendants()) do if d:IsA("Tool") or d:IsA("LuaSourceContainer") or d:IsA("BillboardGui") or d:IsA("Sound") or d:IsA("ForceField") or d:IsA("Light") then d:Destroy() elseif d:IsA("BasePart") then d.LocalTransparencyModifier=0 end end local f=pool:figure(q) q:Destroy() return f end
    local function extra(i) local f=rs:FindFirstChild("MidtownPeople") local l=f and f:GetChildren() or {} local m=l[(i-1)%max(1,#l)+1] return m and pool:figure(m) end
    function K.hero() return plain(c.player.Character) or extra(2) end
    function K.person(id,i) local f=rs:FindFirstChild("NYDCast") local m=f and f:FindFirstChild(id) return m and pool:figure(m) or extra(i or 1) end
    function K.guard() local src=rs:FindFirstChild("R68Officer") if not src then return extra(3) end local m=src:Clone() pcall(c.Force.outfit,m,"body") for _,d in ipairs(m:GetDescendants()) do if d:IsA("BillboardGui") then d:Destroy() end end local f=pool:figure(m) m:Destroy() return f end
    function K.gear(f) -- goggles on the forehead: the job is done in the dark
        local h=f and f.model:FindFirstChild("Head") if not h then return f end f.extra=f.extra or {} local function bit(x,y,z,s,col,mat,shape) local p=Instance.new("Part") p.Size=s p.Color=hx(col) p.Material=mat or Enum.Material.SmoothPlastic p.Anchored=true p.CanCollide=false p.CanQuery=false p.CanTouch=false p.CastShadow=false if shape then p.Shape=shape end p.Parent=f.model f.extra[#f.extra+1]={p,h,C(x,y,z)*(shape and A(0,pi/2,0) or C())} return p end
        local z=-min(h.Size.Z,1.3)/2 bit(0,.2,z-.04,V(1.24,.34,.12),0x16181B) bit(0,.2,z-.22,V(.7,.3,.3),0x1F2226) for _,s in ipairs({-1,1}) do bit(s*.2,.2,z-.46,V(.26,.24,.24),0x121416,nil,Enum.PartType.Cylinder) bit(s*.2,.2,z-.6,V(.04,.18,.18),0x7CFF9A,Enum.Material.Neon,Enum.PartType.Cylinder) end return f
    end
    function K.part(size,col,mat,o) local p=Instance.new("Part") p.Size=size p.Color=hx(col) p.Material=mat or Enum.Material.SmoothPlastic p.Anchored=true p.CanCollide=false p.CanQuery=false p.CanTouch=false p.CastShadow=false for k,x in pairs(o or {}) do p[k]=x end p.Parent=K.set return p end
    function K.lamp(at,col,range,power,class,o) local p=K.part(V(.2,.2,.2),0,nil,{Transparency=1,CFrame=at}) local l=Instance.new(class or "PointLight") l.Color=hx(col) l.Range=range l.Brightness=power for k,x in pairs(o or {}) do l[k]=x end l.Parent=p return l,p end
    function K.model(kind,cf) local shelf=rs:FindFirstChild("NYDAssets") local d=c.DATA[kind] local src=d and shelf and shelf:FindFirstChild(d.model) if not src then return end local m=Instance.new("Model") m.Name=kind if c.Rooms.dress(m,src,C())==0 then m:Destroy() return end m.WorldPivot=C() m:PivotTo(cf) m.Parent=K.set return m end
    function K.eye(f,a,b,l1,l2,fov,fov2) return function(k) return CFrame.lookAt((f*C(a:Lerp(b,k))).Position,(f*C(l1:Lerp(l2,k))).Position),(fov or 52)+((fov2 or fov or 52)-(fov or 52))*k end end
    function K.says(s,t) local line for _,q in ipairs(s.say or {}) do if t>=q[1] then line=q end end if not line then return false end local d=G.voiceLong and G.voiceLong(line[2]) or 0 return t<line[1]+(d>0 and d or 2.6) end
    -- a film: list of shots, people {name=maker}, frame(shot,t,k,figs), begin() (what stands there), light, score, after()
    function K.film(list,people,frame,o)
        local figs,over={},false local function finish(why) if over then return end over=true for _,f in pairs(figs) do pcall(function() f.model:Destroy() end) end c.dusk(o.back) task.defer(o.after,why) end
        if not (G.story and G.story.film) then finish("none") return end local h={amb=o.amb,score=o.score or "heist",after=o.goes~=false}
        h.start=function(set) K.set=set for k,make in pairs(people) do local ok,f=pcall(make) if ok and f then figs[k]=f elseif not ok then warn("[NYD] film: "..tostring(f)) end end if o.light then c.dusk(o.light) end if o.begin then o.begin(figs) end end
        h.frame=function(s,t,k) if s.light~=K.lit then K.lit=s.light if s.light or o.light then c.dusk(s.light or o.light) end end frame(s,t,k,figs) end
        h.hide=function() for _,f in pairs(figs) do f.model.Parent=nil end end h.done=function(why) K.lit=nil finish(why) end if not G.story.film(list,h) then finish("busy") end
    end
    -- ---------------- the back room
    K.DEN={hour=21,stage={Brightness=0,Ambient=Color3.fromRGB(112,110,118),OutdoorAmbient=Color3.fromRGB(112,110,118),EnvironmentDiffuseScale=0,EnvironmentSpecularScale=.2,exp=.12},tint=Color3.new(1,.97,.92),con=.10,sat=-.04}
    function K.den(f)
        K.model("den",f) local function L(x,y,z,...) return K.lamp(f*C(x,y,z)*A(-pi/2,0,0),...) end
        L(0,9.2,1.5,0xFFD6A0,17,5.2,"SpotLight",{Face=Enum.NormalId.Front,Angle=104,Shadows=true}) K.lamp(f*C(0,5.4,1.5),0xFFC98C,15,.55) K.lamp(f*C(-2,9,-11.4),0xFFDCB0,14,1.1) K.lamp(f*C(14,5.6,-9),0x86E6DC,15,1.5) K.lamp(f*C(-3,3,13.4),0x6FA0FF,20,1.3) K.lamp(f*C(13,9,13),0xD05CE0,18,1.2)
        local dust=K.part(V(9,5,7),0,nil,{Transparency=1,CFrame=f*C(0,6.6,1.5)}) local e=Instance.new("ParticleEmitter") e.Texture="rbxasset://textures/particles/sparkles_main.dds" e.Rate=9 e.Lifetime=NumberRange.new(4,7) e.Speed=NumberRange.new(.1,.35) e.SpreadAngle=Vector2.new(180,180) e.Size=NumberSequence.new(.05) e.Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,1),NumberSequenceKeypoint.new(.3,.55),NumberSequenceKeypoint.new(1,1)}) e.LightEmission=.6 e.Color=ColorSequence.new(hx(0xFFE2B8)) e.Parent=dust
    end
    -- the golden sun with its light
    function K.sun(cf) local m=K.model("sun",cf) if not m then return end pcall(m.ScaleTo,m,.75) m:PivotTo(cf) for _,p in ipairs(m:GetChildren()) do if p:IsA("BasePart") then p.Reflectance=.22 p.Material=Enum.Material.Metal end end local b=m:FindFirstChildWhichIsA("BasePart") if b then local l=Instance.new("PointLight") l.Color=hx(0xFFC560) l.Range=13 l.Brightness=1.7 l.Parent=b end return m end
    K.hx=hx K.smoothed=smooth
    -- ================================================================ THE NIGHT IN THE MUSEUM
    local M={} K.museum=M
    local NIGHT={hour=23.6,stage={Ambient=Color3.fromRGB(46,52,74),OutdoorAmbient=Color3.fromRGB(40,47,70),Brightness=.55,exp=.3},tint=Color3.new(.9,.96,1.08),con=.08} M.NIGHT=NIGHT
    local EVE={hour=18.9,con=.05} local HALL={hour=18.9,tint=Color3.new(1,.96,.9),con=.10,exp=-.1}
    function M.plan(after)
        local H=c.home() local D=H*C(0,900,0) local base=H.Position local d=D.Position local eye=K.eye local sun
        local list={
            {id="dusk",at=base,len=6.4,light=EVE,amb="dawn",title="НОЧЬ В МУЗЕЕ",hits={{.5,"boom",.9}},hand=.15,cam=eye(H,V(-120,96,300),V(-52,40,196),V(0,16,40),V(0,22,40),46,42)},
            {id="walk",at=base,len=6.4,light=HALL,amb="hall",who="БЛИК",hits={{0,"whoosh",.7}},dof={at=10,r=4,far=.6},cam=eye(H,V(56,7.6,-41),V(70,7.8,-41.6),V(53,7.6,-31),V(67.6,7.6,-31),44),say={{.6,"Красивое место. Шесть охранников, лазеры, стальные двери."}}},
            {id="gold",at=base,len=4.2,light=HALL,amb="hall",who="БЛИК",dof={at=(H*C(92,11,-36)).Position,r=4,far=.7,near=.55},cam=eye(H,V(82,8.2,-19),V(87,10.4,-26),V(92,10.6,-36),V(92,11,-36),40,34),say={{.4,"Солнце инков. Восемь килограммов золота."}}},
            {id="gold2",at=base,len=3.6,light=HALL,amb="hall",who="БЛИК",hits={{2.6,"fall",.6}},dof={at=(H*C(92,11,-36)).Position,r=3,far=.8,near=.6},cam=eye(H,V(95.6,12.6,-29.4),V(94.4,11.6,-29.8),V(92,11.2,-36),V(92,11,-36),30,24),say={{.3,"Завтра утром его увезут из города."}}},
            {id="top",at=d,len=4.2,who="БЛИК",hits={{0,"boom",.7}},dof={at=6.6,r=4,far=.3},cam=eye(D,V(-4.6,8.7,3.2),V(-2.4,8.9,4.6),V(.4,3.2,.8),V(.5,3.2,1),62,58),say={{.6,"Значит, у нас есть одна ночь."}}},
            {id="big",at=d,len=3.6,who="БИГ",dof={at=(D*C(-3.2,4.6,5.4)).Position,r=2.6,far=.7,near=.4},cam=eye(D,V(-.4,4.3,-3.2),V(-.9,4.5,-2.7),V(-3.2,4.3,5.6),V(-3.1,4.4,5.6),40,36),say={{.3,"И как войдём? Через кассу?"}}},
            {id="blik",at=d,len=3.8,who="БЛИК",dof={at=(D*C(1.7,4.6,-11.4)).Position,r=3,far=.6},cam=eye(D,V(-1.3,5.9,7.2),V(-1.2,5.6,4.6),V(1.2,5.2,-11.6),V(1.,5.6,-12),40,37),say={{.3,"Через крышу. Там стекло."}}},
            {id="kosta",at=d,len=3.4,who="КОСТА",dof={at=(D*C(8,4.6,3)).Position,r=2.6,far=.75,near=.5},cam=eye(D,V(1.2,5.1,-1.6),V(1.8,5.1,-1.1),V(8,4.9,3),V(8,5.,3),37,34),say={{.3,"А лазеры? Я не танцую."}}},
            {id="turn",at=d,len=6.2,who="БЛИК",dof={at=function(k) return 12-6.4*k end,r=3,far=.6,near=.35},cam=eye(D,V(5.6,5.,-2.6),V(4.2,5.2,-3.6),V(.8,5,-11),V(.6,4.9,-6.4),42,38),say={{.4,"Лазерам нужен свет. Угоните фургон электриков и погасите квартал."}}},
            {id="vince",at=d,len=5.2,who="ВИНС",hits={{4.1,"fall",.8}},dof={at=(D*C(-9.4,4.6,6)).Position,r=3,far=.6,near=.5},cam=eye(D,V(-4.8,5,1.9),V(-4.3,5.1,1.1),V(-9.6,4.7,6.2),V(-9.3,4.7,6),43,47),say={{.5,"Только красиво. Музей всё-таки."}}},
        }
        K.film(list,{hero=K.hero,blik=function() return K.person("Blik",4) end,big=function() return K.person("Big",9) end,kosta=function() return K.person("Kosta",5) end,vince=function() return K.person("Vince",7) end},function(s,t,k,f)
            local talk=K.says(s,t) local act=K.act local look=CFrame.lookAt
            if s.id=="walk" then act(f.blik,H*look(V(49+t*2.5,3.4,-31),V(100,3.4,-31)),"stand",t,{run=t*4.6,big=.42,talk=talk,look=.5}) return end if sun and (s.id=="gold" or s.id=="gold2") then return end if s.at~=d then return end
            act(f.hero,D*look(V(.6,0,5.9),V(.4,0,0)),"stand",t+2) act(f.big,D*look(V(-3.2,0,5.7),V(-1.6,0,0)),s.id=="big" and "lean" or "lean",t,{talk=s.id=="big" and talk}) act(f.kosta,D*look(V(8,0,3),V(1,0,0)),"cross",t+1,{talk=s.id=="kosta" and talk})
            if s.id=="blik" then act(f.blik,D*look(V(1.7,0,-11.6),V(-2.6,0,-15)),"point",t,{talk=talk,look=-.5}) elseif s.id=="turn" then local w=smooth((t-1.4)/2.6) act(f.blik,D*look(V(1.7-1.1*w,0,-11.6+5.2*w),V(0,0,3)),w>=1 and "explain" or "stand",t,{run=w>0 and w<1 and t*7 or nil,big=.4,talk=talk}) elseif s.id~="big" then act(f.blik,D*look(V(.6,0,-3.1),V(.4,0,3)),s.id=="top" and "lean" or "stand",t,{talk=s.id=="top" and talk}) end
            local w=s.id=="vince" and smooth(t/2.2) or 0 act(f.vince,D*look(V(-12.4+3*w,0,8.4-2.4*w),V(0,0,1)),"stand",t,{run=w>0 and w<1 and t*6.4 or nil,big=.4,talk=s.id=="vince" and talk})
        end,{light=K.DEN,amb="hall",score="heist",begin=function() K.den(D) sun=K.sun(H*C(92,10.5,-36)) K.model("stand",H*C(92,3.4,-36)) K.part(V(6.2,7.4,6.2),0xCFE6F2,Enum.Material.Glass,{Transparency=.78,CFrame=H*C(92,11,-36)}) K.lamp(H*C(92,22,-30)*A(-pi/2-.25,0,0),0xFFE6BE,26,5,"SpotLight",{Face=Enum.NormalId.Front,Angle=44,Shadows=true}) end,after=after})
    end
    function M.night(after)
        local H=c.home() local b=H.Position local eye=K.eye local panes,ropes,lamps={},{},{} local cut
        local list={
            {id="off",at=b,len=5.2,light=NIGHT,amb="night",who="КОСТА",hits={{1.5,"boom",.6},{2.1,"boom",.7},{2.7,"boom",.9}},hand=.5,cam=eye(H,V(-96,9,150),V(-70,8,132),V(10,24,50),V(4,24,50),50,46),say={{.2,"Смотри. Целый квартал, одним рубильником."}}},
            {id="roof",at=b,len=4.6,amb="roof",who="БЛИК, ПО РАЦИИ",hits={{0,"whoosh",.6}},cam=eye(H,V(-26,52.4,-9),V(26,52.8,-10),V(-34,48.4,-27),V(14,48.6,-27),50),raw=true,say={{.4,"Света нет. Работаем тихо."}}},
            {id="edge",at=b,len=4.6,amb="roof",who="БИГ",dof={at=9,r=5,far=.35},cam=eye(H,V(60,52.4,-13),V(63,53.4,-12),V(73,52,2),V(73,52.4,2),50,46),say={{.3,"Высоко."}}},
            {id="ropes",at=b,len=5.6,amb="hall",who="КОСТА",jolt={{4.6,.5}},hits={{.5,"whoosh",.8},{4.6,"boom",.35}},hand=.6,cam=eye(H,V(58,5,27),V(62,5.4,24),V(72,25,4),V(72,9,5),62,52),say={{.4,"Зато вид какой."}}},
        }
        K.film(list,{function() return K.gear(K.hero()) end,function() return K.gear(K.person("Big",9)) end,function() return K.gear(K.person("Kosta",5)) end},function(s,t,k,f)
            local act,look=K.act,CFrame.lookAt
            if s.id=="off" then for i,p in ipairs(panes) do local on=t<1.5+(i<=6 and 0 or i<=12 and .6 or 1.2) if p.on~=on then p.on=on p[1].Material=on and Enum.Material.Neon or Enum.Material.Glass p[1].Color=on and hx(0xFFDFA6) or hx(0x10151C) if p[2] then p[2].Enabled=on end end end return end
            if s.id=="roof" then for i=1,3 do local z=-46+i*6 local x=-34+t*13-i*7 act(f[i],H*look(V(x,46.4,z*.45-10),V(x+10,46.4,z*.45-9)),"crouch",t+i,{run=t*11+i,big=.7,from="stand",mix=.35}) end return end
            if s.id=="edge" then act(f[3],H*look(V(70.6,50.7,-1.5),V(73,50.7,3)),"crouch",t) act(f[2],H*look(V(77.6,51.4,1.5),V(73,51.4,3)),"stand",t,{talk=K.says(s,t),look=-.2}) act(f[1],H*look(V(74,50.2,-3.4),V(73,50.2,3)),"crouch",t+2) if cut then cut[1].CFrame=H*C(73,52.2,4)*A(0,t*1.8,0)*C(2.6,0,0) cut[2].Transparency=t>3 and 1 or .3 end return end
            for i,x in ipairs({72,64,80}) do local at=.7+i*.35 local z=({5,2,9})[i] local len=clamp((t-.3-i*.12)/.5,0,1)*24 local r=ropes[i] r.Size=V(.13,max(.1,len),.13) r.CFrame=H*C(x,27.2-len/2,z) local u=clamp((t-at)/2.6,0,1) local y=26-(22.6)*(1-(1-u)^2)
                if t<at then f[i].model.Parent=nil elseif u<1 then act(f[i],H*look(V(x,y,z+.7),V(x,y,z-8)),"rope",t*3+i) else act(f[i],H*look(V(x,3.4,z+.7),V(x-(i-1)*6,3.4,z+9)),"crouch",t,{from="stand",mix=(t-at-2.6)*4}) end end
        end,{light=NIGHT,back=NIGHT,score="heist",begin=function()
            for i=1,6 do panes[i]={K.part(V(8.6,18,.3),0xFFDFA6,Enum.Material.Neon,{CFrame=H*C((i<=3 and -1 or 1)*(48+((i-1)%3)*18),19,45.3)})} end
            for i=-3,3 do local p=K.part(V(.5,.5,.5),0xFFE2B0,Enum.Material.Neon,{CFrame=H*C(i*11.6+5.8,31,56)}) local l=Instance.new("PointLight") l.Range=26 l.Brightness=1.6 l.Color=hx(0xFFD79A) l.Parent=p panes[#panes+1]={p,l} end
            for i,x in ipairs({72,64,80}) do ropes[i]=K.part(V(.13,.1,.13),0x1B1D21,Enum.Material.Fabric) end K.part(V(12,.2,12),0x05070B,Enum.Material.SmoothPlastic,{CFrame=H*C(72,27.25,5)}) K.lamp(H*C(72,26.8,5)*A(-pi/2,0,0),0x8FB4FF,30,6,"SpotLight",{Face=Enum.NormalId.Front,Angle=64,Shadows=true})
            local spark=K.part(V(.2,.2,.2),0xFFD27A,Enum.Material.Neon) local e=Instance.new("ParticleEmitter") e.Texture="rbxasset://textures/particles/sparkles_main.dds" e.Rate=90 e.Lifetime=NumberRange.new(.2,.5) e.Speed=NumberRange.new(6,14) e.SpreadAngle=Vector2.new(70,70) e.Size=NumberSequence.new(.16,0) e.LightEmission=1 e.Color=ColorSequence.new(hx(0xFFC25A)) e.Acceleration=V(0,-40,0) e.Parent=spark local l=Instance.new("PointLight") l.Range=12 l.Brightness=2.6 l.Color=hx(0xFFB04A) l.Parent=spark
            local ring=K.part(V(.16,5.2,5.2),0x9FD8FF,Enum.Material.Neon,{Shape=Enum.PartType.Cylinder,Transparency=.3,CFrame=H*C(73,52,4)*A(-.23,0,0)*A(0,0,pi/2)}) cut={spark,ring}
        end,after=after})
    end
    function M.trap(after)
        local H=c.home() local b=H.Position local eye=K.eye local sun,door,red
        local ALARM={hour=23.6,stage={Ambient=Color3.fromRGB(74,56,66),OutdoorAmbient=Color3.fromRGB(60,50,64),Brightness=.5,exp=.3},tint=Color3.new(1.06,.94,.94),con=.12} M.ALARM=ALARM
        local list={
            {id="take",at=b,len=3.3,light=NIGHT,amb="hall",hits={{1.7,"boom",1}},jolt={{1.7,.5}},dof={at=(H*C(92,10,-32.6)).Position,r=3.2,far=.6},cam=eye(H,V(86.4,7.2,-26.4),V(87.6,7.8,-27.4),V(92,10.4,-34),V(92,10,-33),46,40)},
            {id="gate",at=b,len=2.3,light=ALARM,amb="hall",who="НАЧАЛЬНИК ОХРАНЫ",hits={{.42,"boom",.9}},jolt={{.42,1.5}},hand=.8,cam=eye(H,V(-7,7,14),V(-6,7,17),V(0,11,42),V(0,10,42),60)},
            {id="chief",at=b,len=3.9,light=ALARM,amb="hall",who="НАЧАЛЬНИК ОХРАНЫ",hand=1.4,dof={at=(H*C(8.6,7,2)).Position,r=9,far=.45},cam=eye(H,V(17.6,6.2,26),V(17.2,6.4,29),V(8.6,7.8,-4),V(9.4,7.6,2),50,44),say={{.1,"Закрыть все двери! Никого не выпускать!"}}},
            {id="us",at=b,len=3.4,light=ALARM,amb="hall",who="КОСТА",dof={at=8,r=4,far=.6},cam=eye(H,V(88,6.4,-21),V(87.4,6.8,-22),V(91,7,-30),V(91,7.4,-30),44,40),say={{.4,"Вот теперь точно через кассу."}}},
        }
        K.film(list,{hero=function() return K.gear(K.hero()) end,big=function() return K.gear(K.person("Big",9)) end,kosta=function() return K.gear(K.person("Kosta",5)) end,g1=K.guard,g2=K.guard,g3=K.guard,g4=K.guard},function(s,t,k,f)
            local act,look=K.act,CFrame.lookAt if red then red.Brightness=s.id=="take" and t<1.7 and 0 or (t*2.4)%1<.55 and 3.4 or .2 end
            if s.id=="take" then local u=smooth((t-.4)/1.5) act(f.hero,H*look(V(92,3.4,-31.2),V(92,3.4,-36)),"lift",t,{from="stand",mix=t/.5}) if sun then sun:PivotTo(H*C(92,10.5+.7*u,-36+2.4*u)) end
            elseif s.id=="gate" then local u=clamp(t/.42,0,1) if door then door:PivotTo(H*C(0,3.4+8.4+17*(1-u*u),41.6)) end
            elseif s.id=="chief" then for i,n in ipairs({"g1","g2","g3","g4"}) do local x,z=({8.6,12.4,14.6,-10})[i],({-8,-10,-13,-12})[i] local w=t*9 local stop=i==1 and t>1.5 if i==1 then local q=min(t,1.5) act(f[n],H*look(V(x,3.4,z+q*7),V(x+30,3.4,z+70)),stop and "point" or "stand",t,{run=not stop and w or nil,big=.9,talk=K.says(s,t)}) else act(f[n],H*look(V(x,3.4,z+t*11.5),V(x,3.4,z+130)),"aim",t,{run=w+i,big=.95}) end end if door then door:PivotTo(H*C(0,11.8,41.6)) end
            else act(f.hero,H*look(V(92,3.4,-31),V(88,3.4,-20)),"carry",t) if sun then sun:PivotTo(H*C(92,3.4,-31)*look(V(),V(-4,0,11))*C(0,3.1,-1.6)*A(0,pi,0)) end act(f.kosta,H*look(V(88.6,3.4,-29.6),V(88,3.4,-20)),"stand",t,{talk=K.says(s,t),look=-.3}) act(f.big,H*look(V(95.6,3.4,-30),V(88,3.4,-20)),"aim",t+1) end
        end,{light=NIGHT,back=ALARM,score="heist",begin=function() sun=K.sun(H*C(92,10.5,-36)) local l=K.lamp(H*C(92,19,-24),0xFF2A2A,54,0) red=l K.lamp(H*C(92,24,-33)*A(-pi/2,0,0),0xBFD4FF,28,4,"SpotLight",{Face=Enum.NormalId.Front,Angle=40,Shadows=true}) K.lamp(H*C(0,20,20),0xFF3A30,50,1.6)
            door=Instance.new("Model") door.Name="Shutter" for i=0,8 do local p=K.part(V(16.4,1.86,.7),i%2==0 and 0x6C747A or 0x5C646A,Enum.Material.DiamondPlate,{CFrame=C(0,-7.5+i*1.88,0)}) p.Parent=door end local p=K.part(V(16.4,.5,.9),0xE0B020,Enum.Material.Metal,{CFrame=C(0,-8.5,0)}) p.Parent=door door.WorldPivot=C() door.Parent=K.set door:PivotTo(H*C(0,40,41.6)) end,after=after})
    end
    function M.leave(after)
        local H=c.home() local b=(H*C(0,0,-80)).Position local eye=K.eye local car
        local list={
            {id="door",at=b,len=3.,light=NIGHT,amb="night",hits={{.35,"boom",.7}},jolt={{.35,.8}},hand=1.2,cam=eye(H,V(9,4.4,-92),V(7,4.8,-88),V(0,7,-62),V(0,6.6,-66),50)},
            {id="car",at=b,len=4.8,light=NIGHT,amb="night",who="ВИНС",hits={{0,"whoosh",.7}},hand=.8,dof={at=13,r=7,far=.4},cam=eye(H,V(-13,4.2,-88),V(-10,4.6,-90),V(4,4.6,-100),V(3,5,-102),50,44),say={{1.1,"Садитесь. Весь город уже едет сюда."}}},
        }
        K.film(list,{hero=function() return K.gear(K.hero()) end,big=function() return K.gear(K.person("Big",9)) end,kosta=function() return K.gear(K.person("Kosta",5)) end,vince=function() return K.person("Vince",7) end},function(s,t,k,f)
            local act,look=K.act,CFrame.lookAt local at=s.id=="car" and max(0,1-t/1.05) or 1 if car then car:PivotTo(H*C(4,.2,-104)*A(0,pi/2,0)*C(0,0,at*at*46)) end
            for i,n in ipairs({"hero","big","kosta"}) do local u=s.id=="door" and max(0,t-.4-i*.22) or 2.6+min(t,1.2+i*.2) local z=-64-u*11 local x=({0,-3.4,3.4})[i] if s.id=="door" and t<.4+i*.22 then if f[n] then f[n].model.Parent=nil end else act(f[n],H*look(V(x,.3,max(z,-97)),V(x+.4,.3,-140)),n=="hero" and "carry" or "stand",t,{run=z>-97 and t*10.5+i or nil,big=.95}) end end
            if s.id=="car" and t>.9 then act(f.vince,H*look(V(7.6,.3,-108.4),V(0,.3,-92)),"point",t,{talk=K.says(s,t)}) end
        end,{light=NIGHT,score="heist",begin=function() car=G.trafficModel3 and (G.trafficModel3("gourami_v3",0x14171C) or G.trafficModel3("gourami_t3",0x14171C)) if car then car.Parent=K.set car:PivotTo(H*C(4,.2,-150)) end K.lamp(H*C(0,14,-70),0xFFD9A0,34,1.8) K.lamp(H*C(4,10,-96),0x9FC0FF,34,1.4) end,after=after})
    end
    function M.last(sum,after)
        local H=c.home() local D=H*C(0,900,0) local d,b=D.Position,H.Position local eye=K.eye local sun
        local list={
            {id="gold",at=d,len=5.4,who="БЛИК",hits={{0,"boom",.6}},dof={at=(D*C(0,5.9,1.5)).Position,r=3,far=.6,near=.4},cam=eye(D,V(-2.3,4.8,9.4),V(-1.4,5.,6.8),V(.2,5.4,1.5),V(.7,5.4,0),44,40),say={{.8,"Двадцать лет я смотрела на него через стекло."}}},
            {id="big",at=d,len=3.6,who="БИГ",dof={at=(D*C(-4.4,4.8,5.2)).Position,r=3,far=.6,near=.5},cam=eye(D,V(2.6,4.8,-3.4),V(2.2,4.9,-3.),V(-4,4.8,4.6),V(-4,4.9,4.8),38,35),say={{.4,"Тяжёлое. Мне нравится."}}},
            {id="vince",at=d,len=5.8,who="ВИНС",dof={at=(D*C(5.8,4.6,5.2)).Position,r=3.4,far=.55,near=.5},cam=eye(D,V(-1.8,5.2,-2.6),V(-2.6,5.4,-3.6),V(5.4,4.8,5),V(4.6,4.8,4.6),42,46),say={{.5,"Завтра об этом напишут все газеты. А про вас ни слова."}}},
            {id="city",at=b,len=5.6,fade=true,light={hour=6.7,con=.04},amb="dawn",title="ДЕЛО СДЕЛАНО",caption="ВАША ДОЛЯ  "..sum,hits={{.4,"boom",.9}},hand=.12,cam=eye(H,V(-40,30,170),V(-120,92,300),V(0,24,30),V(0,40,0),48,54)},
        }
        K.film(list,{hero=K.hero,blik=function() return K.person("Blik",4) end,big=function() return K.person("Big",9) end,kosta=function() return K.person("Kosta",5) end,vince=function() return K.person("Vince",7) end},function(s,t,k,f)
            if s.at~=d then return end local act,look=K.act,CFrame.lookAt if sun then sun:PivotTo(D*C(0,5.42,1.5)*A(0,-.5+t*.1+(s.id=="big" and 4 or s.id=="vince" and 2.6 or 0),0)*A(-.12,0,0)) end
            act(f.blik,D*look(V(4.6,0,-3.3),V(0,0,1.5)),"lean",t,{talk=s.id=="gold" and K.says(s,t)}) act(f.big,D*look(V(-4.4,0,5.3),V(0,0,1.5)),"cross",t+1,{talk=s.id=="big" and K.says(s,t)}) act(f.kosta,D*look(V(-7.2,0,-.4),V(0,0,1.5)),"stand",t+2) act(f.hero,D*look(V(1.4,0,6.2),V(0,0,1.5)),"stand",t+3) act(f.vince,D*look(V(5.8,0,5.4),V(0,0,1.5)),"stand",t,{talk=s.id=="vince" and K.says(s,t)})
        end,{light=K.DEN,amb="hall",score="warm",goes=false,begin=function() K.den(D) sun=K.sun(D*C(0,5.42,1.5)) K.lamp(D*C(0,6.4,3.6),0xFFC14E,12,1.8) end,after=after})
    end
    return K
end
return Scenes
