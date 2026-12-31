-- R71 (Claude, kollega): "ПРИЛЁТ", the arrival. A plane over the river, the landing, Vince at the terminal, the bridge, the city
-- from the car, the first home. Only the player himself sees it; the city goes on around the camera (G.photoFrame). It plays once
-- for somebody new (the server says so) and again whenever he asks for it in the phone. Any error ends it and gives the game back.
local Story={}
local V,C,A=Vector3.new,CFrame.new,CFrame.Angles
local clamp,sin,cos,pi,min,max=math.clamp,math.sin,math.cos,math.pi,math.min,math.max
local function smooth(k) k=clamp(k,0,1) return k*k*(3-2*k) end
local function mixv(a,b,k) return a:Lerp(b,smooth(k)) end
Story.HOUR=6.62 -- on the screen of the player only
Story.PLACE={home=V(-427,0,1127.4),curb=V(5600,0,2540)}
-- A drive: from, to (x,z), speed; the camera sits in the frame of the car (nose to -Z): eye a..b, look c..d
Story.shots={
    {id="river",amb="jet",len=9,at={3300,1500},title=2.2},
    {id="landing",amb="field",len=8.5,at={6050,1900},island=true,caption="LIBERTY FIELD   06:40"},
    {id="curb",amb="front",len=13,at={5600,2560},island=true,say={{5.2,"Шесть лет. А сумка всё та же."},{9,"Поехали. Город сам себя не покажет."}}},
    {id="bridge",amb="road",len=8,at={4150,2600},from={4420,2593.5},to={3780,2593.5},eye={V(9,6.4,27),V(6.5,5,20)},look={V(-2,5,-60),V(-3,6,-60)},say={{1.2,"Видишь башни у парка? Люди там садятся домой на вертолёте."}}},
    {id="cabin",amb="cabin",len=7,at={3400,2600},from={3700,2593.5},to={3170,2593.5},inside=true,say={{.8,"Начинали они не лучше тебя."}}},
    {id="dealer",amb="street",len=8,at={-1380,1250},from={-1392,960},to={-1392,1440},eye={V(9.5,3.2,-15),V(10.5,3.6,-9)},look={V(-9,4.6,9),V(-13,5,4)},mirror=true,say={{.6,"Хочешь честно: купи киоск, и касса капает сама. Медленно, зато спишь спокойно."}}},
    {id="times",amb="street",len=8,at={-1380,1850},from={-1392,1560},to={-1392,2040},eye={V(5.5,3,19),V(4,3.4,16)},look={V(-5,13,-46),V(3,15,-46)},say={{.6,"Хочешь быстро: Тео гоняет на Таймс-сквер. Взнос маленький, гордость большая."}}},
    {id="store",amb="street",len=8,at={-640,1540},from={-629.5,1880},to={-629.5,1400},eye={V(9,2.8,-12),V(9.5,3.2,-4)},look={V(-10,4.6,3),V(-12,4.8,-1)},say={{.6,"А хочешь ещё быстрее, у меня есть одно занятие. Полиция его не любит."}}},
    {id="towers",amb="street",len=8.6,at={-620,40},from={-250,-6.5},to={-760,-6.5},eye={V(5,2.4,17),V(3.2,2.2,15)},look={V(-12,22,-60),V(-26,38,-60)},say={{.5,"Одна звезда, и тебя просто остановят."},{4.4,"Пять, и за тобой приедет броня. Не проверяй."}}},
    {id="home",amb="block",len=13.5,at={-440,1105},from={-560,1110.4},to={-436,1110.4},stop=true,say={{3.6,"Квартира моя, живи. Машина тоже моя, катайся."},{7,"Поцарапаешь, скажешь, что так и было."},{10.4,"Отдохни. Я напишу."}}},
}
Story.last=#Story.shots
-- R139: for somebody new half of it: the advice of Vince about shops and races told him a list and no reason. He arrives, and there is work the same night.
Story.quick={} for _,s in ipairs(Story.shots) do
    if s.id=="river" or s.id=="curb" then Story.quick[#Story.quick+1]=s
    elseif s.id=="bridge" then local q=table.clone(s) q.say={{1,"Видишь башни у парка? В одной живёт Восс. На наши деньги."}} Story.quick[#Story.quick+1]=q
    elseif s.id=="home" then local q=table.clone(s) q.say={{3.6,"Квартира моя, живи. Машина тоже моя, катайся."},{7.2,"Только спать сегодня не ложись."},{10,"Ночью у нас работа. Люди уже на крыше."}} Story.quick[#Story.quick+1]=q end
end
-- Where the car is after t seconds of its shot (R: the map). stop: it rolls up to the kerb.
function Story.car(R,s,t)
    if not s.from then return end
    local a,b=V(R.origin+s.from[1],0,s.from[2]),V(R.origin+s.to[1],0,s.to[2])
    local k,speed
    local far=(b-a).Magnitude
    if s.stop then
        local T=3.6 local q=clamp(t/T,0,1) k=1-(1-q)^2 speed=far*2*(1-q)/T
    else k=t/s.len speed=far/s.len end
    local p=a:Lerp(b,k)
    local y,slope=R.viaduct(p.X)
    local d=(b-a).Unit
    local dir=V(d.X,slope*(d.X>0 and 1 or d.X<0 and -1 or 0)*(math.abs(d.X)>.5 and 1 or 0),d.Z).Unit
    return CFrame.lookAt(V(p.X,y,p.Z),V(p.X,y,p.Z)+dir),speed
end
-- The plane over the East River, southwards: the city stands on its right
function Story.plane(R,t) return C(R.origin+3500,372-t*5,300+t*165)*A(0,pi,0)*A(-.02,0,sin(t*.5)*.035-.03) end
function Story.camera(R,s,t,car,clock) -- camera frame and field of view of a shot
    local k=t/s.len
    if s.id=="river" then
        local p=Story.plane(R,t)
        local at=(p*C(mixv(V(-78,30,74),V(-58,20,46),k))).Position
        return CFrame.lookAt(at,(p*C(mixv(V(40,-26,-60),V(64,-34,-84),k))).Position),62
    elseif s.id=="landing" then
        local at=V(R.origin+6080,5.2,1812)
        local jet=clock and clock.Position or V(R.origin+6460,8,1755)
        return CFrame.lookAt(at,jet+V(0,7,0)),clamp(20+42*(1-clamp((jet-at).Magnitude/900,0,1)),24,64)
    elseif s.id=="curb" then
        local o=V(R.origin,0,0)
        if t<4.6 then return CFrame.lookAt(o+mixv(V(5565.5,5.3,2560.5),V(5567.5,5.1,2559),t/4.6),o+V(5590,4.6,2542)),52 end
        if t<8.6 then return CFrame.lookAt(o+mixv(V(5592.2,4.9,2554.6),V(5590.8,4.9,2553.6),(t-4.6)/4),o+V(5584.3,4.1,2549.4)),44 end
        return CFrame.lookAt(o+mixv(V(5566,3.4,2546),V(5568,3.8,2544.5),(t-8.6)/4.4),o+V(5585,4.6,2553)),52
    elseif s.id=="home" and t>=4.2 then
        local o=V(R.origin,0,0)
        return CFrame.lookAt(o+mixv(V(-422.4,5,1113.6),V(-423.6,4.8,1115),(t-4.2)/9),o+V(-431.4,4.3,1121.9)),44
    elseif s.id=="home" then
        return CFrame.lookAt(V(R.origin-414,3.6,1119),(car*C(0,2.6,0)).Position),46
    elseif s.inside then
        return car*C(.05,4.05,4.3)*A(-.03,0,0)*A(0,sin(t*.4)*.03,0),66
    end
    local eye,look=mixv(s.eye[1],s.eye[2],k),mixv(s.look[1],s.look[2],k)
    return CFrame.lookAt((car*C(eye)).Position,(car*C(look)).Position),58
end
-- ================================================================================================ on the device
function Story.client(c)
    local G,R,player,street,flow,light=c.G,c.R,c.player,c.street,c.flow,c.light
    local K={playing=false,shots=Story.shots}
    local X=R.origin
    local pool=G.driverPool
    local gui=Instance.new("ScreenGui") gui.Name="NYDStory" gui.ResetOnSpawn=false gui.IgnoreGuiInset=true pcall(function() gui.ScreenInsets=Enum.ScreenInsets.None end) gui.DisplayOrder=250 gui.Enabled=false gui.ZIndexBehavior=Enum.ZIndexBehavior.Sibling
    local paper,amber=Color3.fromRGB(245,250,252),Color3.fromRGB(254,172,69)
    local function band(top) local b=Instance.new("Frame") b.BorderSizePixel=0 b.BackgroundColor3=Color3.new() b.AnchorPoint=Vector2.new(0,top and 0 or 1) b.Position=UDim2.fromScale(0,top and 0 or 1) b.Size=UDim2.fromScale(1,.1) b.ZIndex=2 b.Parent=gui return b end
    band(true) band(false)
    local function label(name,y,h,size,font,color,z)
        local t=Instance.new("TextLabel") t.Name=name t.BackgroundTransparency=1 t.AnchorPoint=Vector2.new(.5,.5) t.Position=UDim2.fromScale(.5,y) t.Size=UDim2.fromScale(.86,h) t.Font=font t.TextScaled=true t.TextWrapped=true t.TextColor3=color
        t.TextStrokeColor3=Color3.new() t.TextStrokeTransparency=.35 t.Text="" t.ZIndex=z or 3 t.Parent=gui
        local m=Instance.new("UITextSizeConstraint") m.MaxTextSize=size m.MinTextSize=12 m.Parent=t
        return t
    end
    local title=label("Title",.42,.16,74,Enum.Font.GothamBlack,paper) title.TextTransparency=1
    local caption=label("Caption",.86,.05,22,Enum.Font.GothamBold,amber)
    local who=label("Who",.765,.036,17,Enum.Font.GothamBlack,amber)
    local words=label("Words",.832,.09,27,Enum.Font.GothamBold,paper)
    local black=Instance.new("Frame") black.Name="Black" black.BorderSizePixel=0 black.BackgroundColor3=Color3.new() black.Size=UDim2.fromScale(1,1) black.ZIndex=4 black.Parent=gui
    local skip=Instance.new("TextButton") skip.Name="Skip" skip.AnchorPoint=Vector2.new(1,0) skip.Position=UDim2.new(1,-22,0,46) skip.Size=UDim2.fromOffset(150,46) skip.BackgroundColor3=Color3.fromRGB(16,22,29) skip.BackgroundTransparency=.25 skip.BorderSizePixel=0
    skip.Text="ПРОПУСТИТЬ" skip.TextSize=15 skip.Font=Enum.Font.GothamBold skip.TextColor3=paper skip.ZIndex=6 skip.Parent=gui
    do local u=Instance.new("UICorner") u.CornerRadius=UDim.new(0,14) u.Parent=skip end
    gui.Parent=player:WaitForChild("PlayerGui")
    local run
    -- ---------- the people of the scene: plain figures posed by hand
    local function cast(o) -- Vince comes from the server's wardrobe; the hero is the player's own figure
        o.set=Instance.new("Folder") o.set.Name="NYDStory" o.set.Parent=workspace
        local shelf=game:GetService("ReplicatedStorage"):FindFirstChild("NYDCast")
        local v=shelf and shelf:FindFirstChild("Vince")
        o.vince=v and pool:figure(v)
        local ch=player.Character
        if ch then
            local was=ch.Archivable ch.Archivable=true
            local ok,copy=pcall(function() return ch:Clone() end) ch.Archivable=was
            if ok and copy then
                for _,d in ipairs(copy:GetDescendants()) do
                    if d:IsA("Tool") or d:IsA("LuaSourceContainer") or d:IsA("BillboardGui") or d:IsA("Sound") or d:IsA("ForceField") then d:Destroy() elseif d:IsA("BasePart") then d.LocalTransparencyModifier=0 end
                end
                o.hero=pool:figure(copy) copy:Destroy()
            end
        end
        if not o.hero and v then -- an avatar of another build (R6): somebody ordinary stands in for him
            local people=game:GetService("ReplicatedStorage"):FindFirstChild("MidtownPeople")
            local any=people and people:GetChildren()[2] o.hero=any and pool:figure(any)
        end
        if o.hero then
            local hand=o.hero.model:FindFirstChild("LeftHand")
            local bag=Instance.new("Part") bag.Name="Bag" bag.Size=V(.75,1.15,2) bag.Color=Color3.fromRGB(74,58,44) bag.Material=Enum.Material.Fabric bag.Anchored=true bag.CanCollide=false bag.CanQuery=false bag.CanTouch=false
            local m=Instance.new("SpecialMesh") m.MeshType=Enum.MeshType.Sphere m.Scale=V(1,1,1) m.Parent=bag bag.Parent=o.set o.bag,o.hand=bag,hand
        end
        for _,f in ipairs({o.vince,o.hero}) do if f then f.model.Parent=nil end end
    end
    local function lift(f) return f.lift end
    -- pose: "stand", "walk" (n: phase), "wave", "shake" (n: point both hands meet at)
    local function stand(o,f,cf,pose,n,t)
        if not f then return end
        if f.model.Parent~=o.set then f.model.Parent=o.set end
        local w=pose=="walk" and n or 0
        local go=pose=="walk" and 1 or 0
        local breathe=sin(t*1.6)*.02
        local bounce=go*math.abs(cos(w))*.09
        pool:turn(f,{Root=A(0,0,0),Waist=A(breathe-.03*go,go*sin(w)*.07,0),Neck=A(-.02,0,0),
            LeftHip=A(go*sin(w)*.52,0,0),RightHip=A(-go*sin(w)*.52,0,0),
            LeftKnee=A(-go*max(0,-cos(w))*.75,0,0),RightKnee=A(-go*max(0,cos(w))*.75,0,0),LeftAnkle=A(0,0,0),RightAnkle=A(0,0,0),
            LeftShoulder=A(-go*sin(w)*(f==o.hero and .12 or .45)+breathe,0,-.09),RightShoulder=A(pose=="wave" and 2.75 or go*sin(w)*.45+breathe,0,pose=="wave" and .25+sin(t*9)*.16 or .09),
            LeftElbow=A(.12+.16*go,0,0),RightElbow=A(pose=="wave" and .25 or .12+.16*go,0,0),LeftWrist=A(0,0,0),RightWrist=A(0,0,0)})
        local at=cf*C(0,lift(f)-bounce,0)
        if pose=="shake" then pool:reach(f,"Right",at:PointToObjectSpace(n)) end
        pool:set(f,at)
        if f==o.hero and o.bag and o.hand then o.bag.CFrame=C(o.hand.Position)*cf.Rotation*C(0,-.72,0) o.bag.Parent=o.set end
    end
    local function away(f) if f and f.model.Parent then f.model.Parent=nil end end
    local function hideAll(o) away(o.vince) away(o.hero) if o.bag then o.bag.Parent=nil end if o.car then o.car.Parent=nil end if o.keys then o.keys.Parent=nil end end
    local function drive(o,cf) -- the car with both of them in it
        if not o.car then return end
        if o.car.Parent~=o.set then o.car.Parent=o.set end
        o.car:PivotTo(cf)
        for _,f in ipairs({o.vince,o.hero}) do if f then
            if o.seated~=true then pool:sit(f,o.car,f==o.hero) end
            if f.model.Parent~=o.set then f.model.Parent=o.set end
            pool:set(f,cf*f.at)
        end end
        o.seated=true
        if o.bag then o.bag.Parent=nil end
    end
    -- ---------- before a shot: the place it needs
    local function prepare(o,s)
        if o.film then if o.film.hide then o.film.hide() end K.at=s.at K.car=nil return end
        hideAll(o) o.seated=nil
        K.at=V(X+s.at[1],0,s.at[2])
        if s.id=="river" and not o.jet and G.airport.jet then o.jet=G.airport.jet(o.set,Story.plane(R,0),0x166480) end
        if s.id~="river" and o.jet then for _,p in ipairs(o.set:GetChildren()) do if p:IsA("MeshPart") then p:Destroy() end end o.jet=nil end
        if s.id=="landing" and G.airport.setClock then G.airport.setClock(185.2) end
        if s.from or s.id=="curb" then
            if not o.car then o.car=G.trafficModel3(c.kanzo.asset.."_v3",c.kanzo.paint) end
        end
    end
    -- R163: a film of several shots at one place is cut hard, as in the cinema: no black between them. fade=true asks for the black
    local function near(a,b) return a~=nil and b~=nil and not b.fade and (a.at-b.at).Magnitude<260 end
    local lens={"FocusDistance","InFocusRadius","FarIntensity","NearIntensity"}
    local function focus(s,cam,k) local b=light.blur if not b or (G.quality or 2)<2 then return end local d=s and s.dof if not K.lens then K.lens={on=b.Enabled} for _,n in ipairs(lens) do K.lens[n]=b[n] end end
        if not d then for _,n in ipairs(lens) do b[n]=K.lens[n] end return end b.Enabled=true local at=d.at if type(at)=="function" then at=at(k) end b.FocusDistance=typeof(at)=="Vector3" and (at-cam.Position).Magnitude or at or 12 b.InFocusRadius=d.r or 5 b.FarIntensity=d.far or .55 b.NearIntensity=d.near or .3 end
    local function ready(o,s,waited)
        if o.film then return waited>(s.wait or .45) and (waited>6 or not (G.cityLeft and G.cityLeft()>0)) end
        if waited<.7 then return false end
        if waited>9 then return true end
        if G.cityLeft and G.cityLeft()>0 then return false end
        if s.island then local z=G.airport.zones or {} if not z.field or not z.plaza or not z.green then return false end end
        if (s.from or s.id=="curb") and not o.car then o.car=G.trafficModel3(c.kanzo.asset.."_v3",c.kanzo.paint) return o.car~=nil or waited>4 end
        return true
    end
    local function clear(cf,ahead,side) -- nobody else on our piece of the lane, nor where the camera goes
        local l,r=min(-7.5,(side or 0)-6),max(7.5,(side or 0)+6)
        for _,a in ipairs(flow.cars) do if a.x and a.obj and a.kind~=9 then
            local q=cf:PointToObjectSpace(V(a.x,cf.Position.Y,a.z))
            if q.X>l and q.X<r and q.Z>-ahead and q.Z<34 then flow:take(a) end
        end end
    end
    -- ---------- one frame of a shot
    -- R140: what is heard: the place of the shot, and the line that has just begun
    local function hear(o,s,line)
        local v=G.voice if not v then return end if o.place~=s then o.place=s v.amb(s.amb or o.film and o.film.amb or "street",.6) v.score(o.film and o.film.score or not o.film and "ride" or nil) end
        if line and o.spoken~=line then o.spoken=line v.say(line[2]) end
    end
    local function act(o,s,t,dt)
        if o.film then -- R77: a scene of another module: its own camera, its own people
            local k=clamp(t/s.len,0,1) o.film.frame(s,t,k)
            local cam=workspace.CurrentCamera cam.CameraType=Enum.CameraType.Scriptable
            local at,fov=s.cam(s.raw and k or smooth(k),t)
            local h=s.hand or .35 if h>0 then local w=o.all at=at*A((sin(w*1.13)+.6*sin(w*2.71+1))*.0045*h,(sin(w*.93+2)+.6*sin(w*2.17))*.0055*h,sin(w*.71+4)*.003*h) end -- held by hand, not by a crane
            if s.jolt then for _,q in ipairs(s.jolt) do local u=t-q[1] if u>=0 and u<.9 then local e=(q[2] or 1)*(1-u/.9)^2 at=at*C(sin(u*71)*.16*e,sin(u*83+1)*.2*e,0)*A(sin(u*67)*.012*e,0,sin(u*59)*.016*e) end end end
            if s.hits then o.hit=o.hit or {} for i,q in ipairs(s.hits) do local id=s.id..i if t>=q[1] and not o.hit[id] and not o.wait then o.hit[id]=true if G.voice and G.voice.hit then G.voice.hit(q[2],q[3],q[4]) end end end end
            focus(s,at,k) cam.CFrame=at cam.Focus=at*C(0,0,-30) cam.FieldOfView=fov or 56
            local line for _,q in ipairs(s.say or {}) do if t>=q[1] then line=q end end if not o.wait then hear(o,s,line) end
            who.Text=line and s.who or "" words.Text=line and line[2] or "" title.Text=s.title or "" title.TextTransparency=s.title and 1-min(smooth((t-.7)/.7),smooth((s.len-.3-t)/.6)) or 1 title.TextStrokeTransparency=.6+.4*title.TextTransparency caption.Text=s.caption and t>1.2 and s.caption or ""
            black.BackgroundTransparency=min(o.cut and 1 or clamp(t/.35,0,1),near(s,o.list[o.i+1]) and 1 or clamp((s.len-t)/.3,0,1))
            return
        end
        local cf,speed=Story.car(R,s,t)
        local jet
        if s.id=="river" then if o.jet then o.jet(Story.plane(R,t)) end
        elseif s.id=="landing" then
            jet=G.airport.flying and G.airport.flying()
            if jet and not o.smoke and jet.Position.Y<.6 then
                o.smoke=true
                local p=Instance.new("Part") p.Anchored=true p.CanCollide=false p.CanQuery=false p.CanTouch=false p.Transparency=1 p.Size=V(4,.4,16) p.CFrame=C(jet.Position.X,.5,jet.Position.Z) p.Parent=o.set
                local e=Instance.new("ParticleEmitter") e.Enabled=false e.Texture="rbxasset://textures/particles/smoke_main.dds" e.Color=ColorSequence.new(Color3.fromRGB(214,216,220)) e.Size=NumberSequence.new(4,17) e.Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,.45),NumberSequenceKeypoint.new(1,1)}) e.Lifetime=NumberRange.new(1.4,2.4) e.Speed=NumberRange.new(4,11) e.SpreadAngle=Vector2.new(70,70) e.Parent=p e:Emit(46)
            end
        elseif s.id=="curb" then
            local base=V(X,.14,0)
            if o.car then o.car.Parent=o.set o.car:PivotTo(C(X+5586,.12,2562)*A(0,pi/2,0)) end
            local vAt,hAt=base+V(5583.4,0,2550.7),base+V(5585.4,0,2548.2)
            local face=CFrame.lookAt(vAt,V(hAt.X,vAt.Y,hAt.Z))
            local from=base+V(5601,0,2524)
            local walk=5 -- seconds on foot
            if t<walk then
                local p=from:Lerp(hAt,t/walk) local d=(hAt-from)
                stand(o,o.hero,CFrame.lookAt(p,p+d),"walk",t*7.4,t)
                stand(o,o.vince,CFrame.lookAt(vAt,V(p.X,vAt.Y,p.Z)),t>1 and t<3.6 and "wave" or "stand",nil,t)
            else
                local meet=(vAt+hAt)*.5+V(0,2.75+(t>5.5 and t<7.4 and sin(t*11)*.12 or 0),0)
                local shake=t<8
                stand(o,o.hero,CFrame.lookAt(hAt,V(vAt.X,hAt.Y,vAt.Z)),shake and "shake" or "stand",meet,t)
                stand(o,o.vince,face,shake and "shake" or "stand",meet,t+.7)
            end
        elseif s.id=="home" and t>=4.2 then
            if o.car then o.car.Parent=o.set o.car:PivotTo((Story.car(R,s,99))) end
            local base=V(X,.34,0) local v0,h0=base+V(-434,0,1121.6),base+V(-428.8,0,1122.2)
            o.seated=nil
            local throw=t>5.2 and t<6.3
            stand(o,o.vince,CFrame.lookAt(v0,V(h0.X,v0.Y,h0.Z)),t>4.9 and t<5.6 and "shake" or "stand",v0+V(1.7,3.4,1),t)
            stand(o,o.hero,CFrame.lookAt(h0,V(v0.X,h0.Y,v0.Z)),t>5.6 and t<7 and "shake" or "stand",h0+V(-1.6,3,-.8),t)
            if not o.keys then o.keys=Instance.new("Part") o.keys.Name="Keys" o.keys.Size=V(.16,.34,.08) o.keys.Color=Color3.fromRGB(230,190,96) o.keys.Material=Enum.Material.Metal o.keys.Anchored=true o.keys.CanCollide=false o.keys.CanQuery=false o.keys.CanTouch=false end
            if throw then local k=clamp((t-5.2)/.75,0,1) o.keys.Parent=o.set o.keys.CFrame=C((v0+V(1.7,3.4,1)):Lerp(h0+V(-1.6,3,-.8),k)+V(0,sin(k*pi)*1.5,0))*A(t*13,t*7,0) else o.keys.Parent=nil end
        elseif cf then drive(o,cf) clear(cf,s.stop and 60 or 90,s.eye and s.eye[1].X) end
        local cam=workspace.CurrentCamera
        cam.CameraType=Enum.CameraType.Scriptable
        local at,fov=Story.camera(R,s,t,cf,jet)
        cam.CFrame=at cam.Focus=at*C(0,0,-30) cam.FieldOfView=fov
        K.car=cf and {x=cf.Position.X,y=cf.Position.Y,z=cf.Position.Z,speed=speed or 0,yaw=0} or nil
        local line for _,q in ipairs(s.say or {}) do if t>=q[1] then line=q end end if not o.wait then hear(o,s,line) end
        if line and t>line[1]+max(2.6,#line[2]*.034) and line~=s.say[#s.say] then line=nil end
        who.Text=line and "ВИНС" or "" words.Text=line and line[2] or ""
        caption.Text=s.caption and t>1 and t<6 and s.caption or ""
        title.Text=s.title and "NEW YORK: NO RULES" or "" title.TextTransparency=s.title and 1-min(smooth((t-s.title)/1.4),smooth((s.len-.6-t)/1)) or 1 title.TextStrokeTransparency=.6+.4*title.TextTransparency
        black.BackgroundTransparency=min(clamp(t/.55,0,1),clamp((s.len-t)/.4,0,1))
    end
    local hidden={}
    local function stop(why)
        local o=run
        if not o then return end
        run=nil K.playing=false K.at=nil K.car=nil if G.voice then if o.film and o.film.after then G.voice.hush() else G.voice.quiet() end end
        pcall(function() if o.sky and light.filter==o.sky then light.filter=o.sky0 light.apply(true) end end)
        if K.lens and light.blur then for _,n in ipairs(lens) do light.blur[n]=K.lens[n] end light.blur.Enabled=K.lens.on K.lens=nil end
        if o.film then pcall(o.film.done,why) end
        pcall(function() for _,f in ipairs({o.vince,o.hero}) do if f then f.model:Destroy() end end if o.car then o.car:Destroy() end if o.keys then o.keys:Destroy() end if o.set then o.set:Destroy() end end)
        gui.Enabled=false
        for _,g in ipairs(hidden) do if g.Parent then g.Enabled=true end end table.clear(hidden)
        workspace.CurrentCamera.FieldOfView=70
        c.freeze(false) street.menu=false
        if o.first then pcall(function() c.done() end) end
        K.over=why or "end"
    end
    K.stop=stop
    function K.can()
        if run or not street.on or street.menu or G.opening or G.photo and G.photo.active or G.rise and G.rise.playing or G.copter and G.copter.flying then return false end
        if player:GetAttribute("InParking") or player:GetAttribute("InStore") or (player:GetAttribute("Wanted") or 0)>0 or G.life and (G.life.race or G.life.job) then return false end
        local ch=player.Character local h=ch and ch:FindFirstChildOfClass("Humanoid")
        return h~=nil and h.Health>0 and ch:FindFirstChild("HumanoidRootPart")~=nil and (G.trafficReady==nil or G.trafficReady())
    end
    function K.play(first,quick)
        if not K.can() then return false end
        local o={i=1,t=0,wait=0,all=0,first=first,list=c.fit(quick and Story.quick or Story.shots)}
        run=o K.playing=true K.over=nil
        local ok,err=pcall(function()
            c.freeze(true) street.menu=true
            for _,g in ipairs(player.PlayerGui:GetChildren()) do if g:IsA("ScreenGui") and g~=gui and g.Enabled then g.Enabled=false hidden[#hidden+1]=g end end
            gui.Enabled=true black.BackgroundTransparency=0 who.Text="" words.Text="" caption.Text="" title.Text=""
            o.sky0=light.filter o.sky={hour=Story.HOUR} light.filter=o.sky light.apply(true)
            cast(o) prepare(o,o.list[1])
        end)
        if not ok then warn("[NYD] story: "..tostring(err)) stop("error") return false end
        return true
    end
    -- list: shots with at (where the city has to be), len, cam(k), say, who, caption; o: start(folder), frame(shot,t,k), hide(), done(why)
    function K.film(list,film)
        local ch=player.Character local h=ch and ch:FindFirstChildOfClass("Humanoid")
        if run or not street.on or not h or h.Health<=0 or G.opening or G.rise and G.rise.playing or G.photo and G.photo.active then pcall(film.done,"busy") return false end
        local o={i=1,t=0,wait=0,all=0,film=film,list=c.fit(list)}
        run=o K.playing=true K.over=nil
        local ok,err=pcall(function()
            c.freeze(true) street.menu=true
            for _,g in ipairs(player.PlayerGui:GetChildren()) do if g:IsA("ScreenGui") and g~=gui and g.Enabled then g.Enabled=false hidden[#hidden+1]=g end end
            gui.Enabled=true black.BackgroundTransparency=0 who.Text="" words.Text="" caption.Text="" title.Text=""
            o.set=Instance.new("Folder") o.set.Name="NYDStory" o.set.Parent=workspace film.start(o.set) prepare(o,o.list[1])
        end)
        if not ok then warn("[NYD] scene: "..tostring(err)) stop("error") return false end
        return true
    end
    function K.pose(set,f,cf,pose,n,t) stand({set=set},f,cf,pose,n,t) end -- R138: somebody who waits in the street, outside of any film
    function K.stand(f,cf,pose,n,t) if run then stand(run,f,cf,pose,n,t) end end
    function K.skip() -- to the last shot; there: to the end
        local o=run if not o then return end local list=o.list or Story.shots
        if o.film then stop("skip") return end
        if o.i>=#list then stop("skip") return end
        o.i=#list o.t=0 o.wait=0 black.BackgroundTransparency=0 who.Text="" words.Text="" caption.Text="" title.Text=""
        local ok=pcall(prepare,o,list[o.i]) if not ok then stop("error") end
    end
    skip.Activated:Connect(function() K.skip() end)
    function K.frame(dt)
        local o=run if not o then return end
        o.all+=dt
        if not street.on or o.all>260 then stop("late") return end
        for _,g in ipairs(player.PlayerGui:GetChildren()) do if g:IsA("ScreenGui") and g~=gui and g.Enabled then g.Enabled=false hidden[#hidden+1]=g end end -- R138: what woke up during the film
        local list=o.list or Story.shots local last=#list
        local s=list[o.i]
        local ok,err=pcall(function()
            if o.wait then
                black.BackgroundTransparency=0 o.wait+=dt
                if o.wait>.05 then act(o,s,0,dt) black.BackgroundTransparency=0 who.Text="" words.Text="" end
                if ready(o,s,o.wait) then o.wait=nil o.t=0 if s.id=="landing" and G.airport.setClock then G.airport.setClock(185.2) end o.smoke=nil end
                return
            end
            o.t+=dt
            if o.t>=s.len then
                if o.i>=last then stop("end") return end
                if o.film and near(s,list[o.i+1]) then o.i+=1 o.t=0 o.cut=true prepare(o,list[o.i]) act(o,list[o.i],0,dt) return end o.cut=nil
                o.i+=1 o.wait=0 black.BackgroundTransparency=0 who.Text="" words.Text="" caption.Text="" title.Text=""
                prepare(o,list[o.i])
                return
            end
            act(o,s,o.t,dt)
        end)
        if not ok then warn("[NYD] story: "..tostring(err)) stop("error") end
    end
    function K.tick() -- every ordinary frame: is somebody new here
        local st=G.career and G.career.state
        if st and st.arrival and not K.shown and player:GetAttribute("StartFilm")==nil and player:GetAttribute("Start")==nil and K.can() then K.shown=true K.play(true) end
    end
    player.CharacterRemoving:Connect(function() if run then stop("gone") end end)
    K.now=function() return run end
    return K
end
return Story
