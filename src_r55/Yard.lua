-- R88. UNCLE MO: the yard with old cheap cars on Sixth Avenue, two minutes from the first flat. The stock stands under a light roof and is
-- sold by the same sellers as in the three showrooms (module Showroom, Estate ops.dealer); this module only builds the place and moves the
-- dancing tube man on the player's own device. Frame: x along the avenue, -z towards the avenue, y=.15 is the top of the slab.
local Yard={}
local V,C,A=Vector3.new,CFrame.new,CFrame.Angles
local M=Enum.Material
local pi,sin,cos,abs,floor=math.pi,math.sin,math.cos,math.abs,math.floor
Yard.STEP,Yard.FLOOR=14.2,.15
function Yard.step(n) return n>8 and 8*Yard.STEP/n or Yard.STEP end -- R150: ten cars in the same yard
Yard.HOMES={V(-40,.15,-11.5),V(40,.15,-11.5),V(-10,.15,-30)}
Yard.W,Yard.D=61,46
Yard.DANCER=C(-52,.15,-88)
local RED,CREAM,TEAL,YELLOW,INK=0xC2281F,0xF3E9D2,0x2C7A78,0xFFC83A,0x23262B
-- everything collidable here also stands in the cars' world: the client adds it from the parts (Estate.client, halls)
function Yard.build(R,Motors,d,Estate,Show,tools,Market)
    local model=Instance.new("Model") model.Name="NYDHall_"..d.id model:SetAttribute("Dealer",d.id) model:SetAttribute("Open",true)
    local T=tools(model) local part,glow=T.part,T.glow local Out=T.outside()
    local base=Estate.frame(R,d)
    local function at(x,y,z) return base*C(x,y,z) end
    local flat={ghost=true,soft=true}
    -- ground: asphalt, white bays, arrows of the two ways through
    part(at(0,.13,-18),123,.08,178,0x3A3D41,M.Asphalt,flat)
    for _,q in ipairs({-1,1}) do
        part(at(q*62,.45,-18),1.2,.9,181,0xB9B2A6,M.Concrete)
        if q<0 or not Market then part(at(q*30,.19,-94),14,.03,.5,0xE9E6DC,nil,flat) part(at(q*30,.19,-78),14,.03,.5,0xE9E6DC,nil,flat)
        part(at(q*30,.19,-86),.6,.03,9,0xE9E6DC,nil,flat) for _,s in ipairs({-1,1}) do part(at(q*30+s*1.3,.19,-86-q*3.2)*A(0,s*q*.75,0),.6,.03,4,0xE9E6DC,nil,flat) end end
    end
    part(at(0,.45,72.4),124,.9,1.2,0xB9B2A6,M.Concrete)
    -- fence: mesh on posts at the sides and behind, a ranch rail with two gates along the avenue
    local function mesh(a,b) -- from point to point
        local l=(b-a).Magnitude local n=math.max(1,floor(l/13+.5)) local mid=CFrame.lookAt((a+b)/2,b)
        for i=0,n do local p=a:Lerp(b,i/n) part(base*C(p.X,4.1,p.Z),.32,7.6,.32,0x8C9094,M.Metal) end
        local f=base*mid
        part(f*C(0,4.2,0),.1,6.6,l,0xA6ACB0,M.DiamondPlate,{alpha=.74,soft=true}) part(f*C(0,7.7,0),.24,.24,l,0x9AA0A4,M.Metal,flat)
    end
    mesh(V(-61.4,0,-62),V(-61.4,0,72)) mesh(V(61.4,0,-62),V(61.4,0,72)) mesh(V(-61.4,0,72),V(61.4,0,72))
    local function rail(x0,x1,z0,z1)
        local l=math.sqrt((x1-x0)^2+(z1-z0)^2) local n=math.max(1,floor(l/8+.5)) local f=CFrame.lookAt(V((x0+x1)/2,0,(z0+z1)/2),V(x1,0,z1))
        for i=0,n do part(at(x0+(x1-x0)*i/n,1.6,z0+(z1-z0)*i/n),.55,3,.55,CREAM,M.Wood) end
        for _,y in ipairs({1.5,2.7}) do part(base*f*C(0,y,0),.22,.5,l,CREAM,M.Wood) end
    end
    rail(-61,-41,-108,-108) rail(-19,19,-108,-108) rail(41,61,-108,-108) rail(-61.2,-61.2,-108,-63) rail(61.2,61.2,-108,-63)
    -- the light roof over the row
    local n=math.min(#Estate.stock(Motors,d.class),Show.MOST)
    for i=-2,2 do
        local x=i*29.2
        part(at(x,6.6,30.5),.9,13,.9,TEAL,M.Metal) part(at(x,12.6,17.5)*A(-.075,0,0),.55,.8,27,TEAL,M.Metal,{ghost=true})
        part(at(x,10.6,26.6)*A(.86,0,0),.4,.4,8,TEAL,M.Metal,{ghost=true}) part(at(x,.7,30.5),1.8,1.1,1.8,0xB9B2A6,M.Concrete)
    end
    part(at(0,13.3,17.5)*A(-.075,0,0),121,.35,30,0xE4DECF,M.CorrodedMetal) part(at(0,13.05,17.5)*A(-.075,0,0),119,.1,29,0xF2ECDD,M.SmoothPlastic,flat)
    part(at(0,14.2,2.4),122,2.2,.7,RED,M.Metal,{ghost=true}) part(at(0,15.5,2.4),122.4,.4,.9,CREAM,M.Metal,flat) part(at(0,12.95,2.4),122.4,.4,.9,CREAM,M.Metal,flat)
    T.sign(part(at(0,14.2,2),70,1.7,.1,RED,nil,{ghost=true,soft=true}),Enum.NormalId.Front,"КРЕПКИЕ  •  НЕДОРОГИЕ  •  НА ХОДУ",0xFFF4D8,Enum.Font.GothamBlack,1.4)
    for i=0,40 do local x=-60+i*3 if abs(x)>37 then T.ball(at(x,14.2,1.9),.5,0xFFE2A0,M.Neon,flat) end end
    for k=1,n do
        local s=Motors[Estate.stock(Motors,d.class)[k]] local spot=Show.place(k,n,Yard.step(n)) local c=at(0,Yard.FLOOR,0)*spot
        for _,q in ipairs({-1,1}) do part(c*C(q*4.6,.05,0),.3,.03,19,0xF1EEE4,nil,flat) end part(c*C(0,.05,9.6),9.5,.03,.3,0xF1EEE4,nil,flat)
        local lamp=part(at(spot.X,12.1,15),1.1,.35,11,0x2B2E33,M.Metal,flat) glow(at(spot.X,11.88,15),.7,.08,10.4,0xFFF1D6) if k%2==0 then T.point(lamp,0xFFEFD2,30,1.15) end
        local p=part(c*C(0,.1,0),.4,.1,.4,0,nil,{alpha=1,ghost=true,soft=true}) p:SetAttribute("Car",Estate.stock(Motors,d.class)[k])
        part(c*C(0,2.4,0),7,4.6,16.6,0,nil,{alpha=1,soft=true}).CanQuery=false
        -- a painted board on two legs with the price
        local b=at((k-(n+1)/2)*Yard.step(n)+5.1,Yard.FLOOR,Show.DEPTH-9)
        for _,q in ipairs({-1,1}) do part(b*C(q*1.3,1.1,.25)*A(.12,0,0),.2,2.2,.2,0x8A6242,M.Wood,{ghost=true}) end
        local w=part(b*C(0,2.2,0)*A(-.2,0,0),3.9,2.2,.18,YELLOW,M.SmoothPlastic,{ghost=true}) T.sign(w,Enum.NormalId.Front,(s.title or s.name).."\n"..(s.series or s.name).."\n"..Estate.money(s.price),INK,Enum.Font.GothamBlack,1.05)
    end
    -- the office: a trailer house with a porch and the big sign on its roof
    local o=at(0,Yard.FLOOR,50)
    part(o*C(0,.9,0),54,1.8,17,0x6E6A62,M.Concrete) part(o*C(0,7,0),52,10.4,15,CREAM,M.WoodPlanks) part(o*C(0,12.6,0),55,.9,18,0x4B4F55,M.Metal) part(o*C(0,2.6,-7.6),52.2,1.6,.2,TEAL,M.WoodPlanks,{ghost=true})
    part(o*C(0,11.6,-7.7),52.2,.9,.3,TEAL,M.WoodPlanks,{ghost=true})
    for _,x in ipairs({-19,-9.5,9.5,19}) do
        part(o*C(x,7.6,-7.55),6.6,4.6,.3,0x3B2F26,M.Wood,{ghost=true}) local g=glow(o*C(x,7.6,-7.74),5.8,3.8,.06,0xFFE0A6) g.Material=M.Glass g.Transparency=.1 g.Color=Color3.fromRGB(150,176,190)
        local w=Out.glow(o*C(x,7.6,-7.79),5.7,3.7,.03,0xFFD890) w.Transparency=.25 part(o*C(x,7.6,-7.84),.2,3.9,.05,CREAM,nil,flat) part(o*C(x,7.6,-7.84),5.9,.2,.05,CREAM,nil,flat)
    end
    part(o*C(0,6,-7.6),4.6,8.4,.3,RED,M.Wood) part(o*C(1.7,5.8,-7.85),.3,.3,.3,0xD8B45A,M.Metal,flat) T.sign(part(o*C(0,8.4,-7.8),2.8,1.2,.06,CREAM,nil,flat),Enum.NormalId.Front,"ОФИС",INK,Enum.Font.GothamBlack,1.1)
    part(o*C(0,1.2,-10.5),14,1.2,5,0x8A6242,M.WoodPlanks) for i=0,1 do part(o*C(0,.6-i*.35,-13.6-i*1.2),7,.6,1.4,0x8A6242,M.WoodPlanks) end
    part(o*C(0,11.2,-10.8)*A(.16,0,0),15,.3,6.4,RED,M.Fabric,{ghost=true}) for _,q in ipairs({-1,1}) do part(o*C(q*6.6,6.4,-12.6),.35,9.4,.35,CREAM,M.Wood) end
    local L=Out.point(part(o*C(0,10.4,-10.5),.8,.3,.8,0xFFF1D6,nil,flat),0xFFE2B0,22,1.4)
    local S=o*C(0,20.2,-4) for _,x in ipairs({-26,-9,9,26}) do part(S*C(x,-3.6,1),.6,7.4,.6,0x3A3D42,M.Metal,{ghost=true}) end
    part(S,66,9.6,1.1,RED,M.Metal,{ghost=true}) part(S*C(0,0,.1),67.6,11,.9,YELLOW,M.Metal,{ghost=true})
    T.sign(part(S*C(0,1.2,-.62),62,6.2,.1,RED,nil,flat),Enum.NormalId.Front,"UNCLE MO",0xFFF6DE,Enum.Font.LuckiestGuy,2) T.sign(part(S*C(0,-3.2,-.62),56,2.1,.1,RED,nil,flat),Enum.NormalId.Front,"USED CARS  •  ДЁШЕВО И НА ХОДУ",YELLOW,Enum.Font.GothamBlack,1.8)
    for i=0,21 do local x=-32.6+i*3.1 for _,y in ipairs({-5.1,5.1}) do T.ball(S*C(x,y,-.45),.55,0xFFE9B0,M.Neon,flat) end end for _,x in ipairs({-33.4,33.4}) do for i=-1,1 do T.ball(S*C(x,i*3,-.45),.55,0xFFE9B0,M.Neon,flat) end end
    Out.face(part(S*C(0,0,-.8),60,7,.05,0,nil,{alpha=1,ghost=true,soft=true}),Enum.NormalId.Front,0xFFC890,40,1.5,120)
    -- R90: the stands of the players' own cars (module Market): bays, boards that the server writes, a screen with the site, the place to drive in
    for k=1,Market and Market.STANDS or 0 do
        local c=at(0,Yard.FLOOR,0)*Market.stand(k)
        for _,q in ipairs({-1,1}) do part(c*C(q*4.5,.05,0),.3,.03,18.4,YELLOW,nil,flat) end part(c*C(0,.05,9.2),9.3,.03,.3,YELLOW,nil,flat)
        local b=c*C(0,0,-11.4) for _,q in ipairs({-1,1}) do part(b*C(q*1.6,1.2,.25)*A(.12,0,0),.2,2.4,.2,0x8A6242,M.Wood,{ghost=true}) end
        local w=part(b*C(0,2.5,0)*A(-.2,0,0),4.8,2.5,.18,CREAM,M.SmoothPlastic,{ghost=true,name="Lot"..k}) T.sign(w,Enum.NormalId.Front,"МЕСТО СВОБОДНО",INK,Enum.Font.GothamBlack,1.05).Name="Text"
        local q=T.prompt(w,"Посмотреть","Машина с рук",{hold=.2}) q.Name="Look" q.MaxActivationDistance=9
    end
    if Market then
        local t=at(-19,Yard.FLOOR,-14) part(t*C(0,1.6,0),2.2,3.2,1.2,INK,M.Metal) local s=part(t*C(0,4.2,0)*A(-.12,0,0),4.6,2.9,.3,0x14171B,M.Metal,{ghost=true,name="Terminal"}) T.sign(s,Enum.NormalId.Front,"UNCLE-MO.CITY\nкупить  •  продать",YELLOW,Enum.Font.GothamBlack,1.7)
        T.prompt(s,"Открыть сайт","Рынок машин с рук",{hold=.2}).Name="Look"
        local x,z=Market.PAD.x,Market.PAD.z part(at(x,.2,z),19,.03,15,0x2F5D3A,nil,flat) for _,q in ipairs({-1,1}) do part(at(x+q*9.6,.21,z),.5,.03,15.4,YELLOW,nil,flat) part(at(x,.21,z+q*7.6),19.6,.03,.5,YELLOW,nil,flat) end
        local g=part(at(x,.215,z),17,.02,9,0x2F5D3A,nil,flat) T.sign(g,Enum.NormalId.Top,"ПРОДАТЬ\nМАШИНУ",0xFFF6DE,Enum.Font.GothamBlack,1.1)
        local p=at(x+11.6,Yard.FLOOR,z) part(p*C(0,3.4,0),.45,6.8,.45,TEAL,M.Metal) local b=part(p*C(0,7.6,0),7,3,.3,RED,M.Metal,{ghost=true}) for _,f in ipairs({Enum.NormalId.Front,Enum.NormalId.Back}) do T.sign(b,f,"ПРОДАЙ СВОЮ\nЗДЕСЬ",0xFFF6DE,Enum.Font.GothamBlack,1.4) end
    end
    -- the pole at the avenue: an arrow full of bulbs that points into the yard
    local P=at(52,Yard.FLOOR,-101)
    for _,q in ipairs({-1,1}) do part(P*C(q*3.2,11,0),.9,22,.9,TEAL,M.Metal) end part(P*C(0,.7,0),10,1.3,3.4,0xB9B2A6,M.Concrete)
    part(P*C(0,20.5,0),17,7.4,1.5,RED,M.Metal,{ghost=true}) part(P*C(0,13.8,0),13,4,1.2,CREAM,M.Metal,{ghost=true})
    for _,f in ipairs({Enum.NormalId.Front,Enum.NormalId.Back}) do local z=f==Enum.NormalId.Front and -1 or 1
        T.sign(part(P*C(0,20.5,z*.8),15.6,6.4,.08,RED,nil,flat),f,"UNCLE\nMO",0xFFF6DE,Enum.Font.LuckiestGuy,2) T.sign(part(P*C(0,13.8,z*.66),12.2,3.4,.08,CREAM,nil,flat),f,"МАШИНЫ\nОТ $9,000",INK,Enum.Font.GothamBlack,1.25)
        for i=0,5 do for _,y in ipairs({17.1,23.9}) do T.ball(P*C(-7.6+i*3.04,y,z*.8),.5,0xFFE9B0,M.Neon,flat) end end
    end
    part(P*C(-10.6,20.5,0)*A(0,0,pi/4),6,6,1.3,YELLOW,M.Metal,{ghost=true}) part(P*C(0,25.2,0)*A(0,0,pi/4),2.6,2.6,.9,YELLOW,M.Neon,flat) part(P*C(0,25.2,0),2.6,2.6,.9,YELLOW,M.Neon,flat)
    -- one car up on a ramp, the best of the yard
    local best=Estate.stock(Motors,d.class) best=best[#best]
    if best then
        local r=at(8,Yard.FLOOR,-86)*A(0,.95,0)
        for _,q in ipairs({-1,1}) do part(r*C(q*2.6,2.2,0)*A(.2,0,0),1.7,.4,18.6,0x5A5F66,M.DiamondPlate) part(r*C(q*2.6,1.9,-7.6),.6,3.9,.6,TEAL,M.Metal) part(r*C(q*2.6,1.1,-2.4),.6,2.2,.6,TEAL,M.Metal) end part(r*C(0,1.4,-7.6),5.4,.4,.4,TEAL,M.Metal)
        local p=part(r*C(0,2.42,0)*A(.2,0,0),.4,.1,.4,0,nil,{alpha=1,ghost=true,soft=true}) p:SetAttribute("Car",best) p:SetAttribute("Out",true)
    end
    -- poles with flags on a line
    local poles={V(-58,17,-104),V(-58,17,-52),V(58,17,-52),V(58,17,-104)}
    for _,p in ipairs(poles) do part(at(p.X,p.Y/2,p.Z),.5,p.Y,.5,0xD9D4C6,M.Metal) T.ball(at(p.X,p.Y+.3,p.Z),1,YELLOW,M.Metal,{ghost=true}) end
    poles[5],poles[6]=V(-30,15.9,2.2),V(30,15.9,2.2) -- the edge of the roof
    local COL={RED,0xF6F2E6,0x2B63A8,YELLOW} local k_=0
    for _,q in ipairs({{1,5},{2,5},{3,6},{4,6},{1,2},{3,4},{1,4}}) do
        local a,b=poles[q[1]]-V(0,.4,0),poles[q[2]]-V(0,.4,0) local len=(b-a).Magnitude local n_=floor(len/4.4) local last=a
        for i=1,n_ do
            local t=i/n_ local p=a:Lerp(b,t)-V(0,sin(t*pi)*len*.05,0)
            part(base*CFrame.lookAt((last+p)/2,p),.09,.09,(p-last).Magnitude,0x2B2E33,nil,flat)
            if i<n_ then k_+=1 part(base*CFrame.lookAt(p,V(b.X,p.Y,b.Z))*C(0,-.95,0),.07,1.7,1.3,COL[k_%4+1],M.Fabric,flat) end
            last=p
        end
    end
    -- light after dark
    for _,q in ipairs({{-59,-34},{59,-34},{-59,-98},{40,-104}}) do
        part(at(q[1],10,q[2]),.55,20,.55,0x3A3D42,M.Metal) local h=part(at(q[1]-(q[1]>0 and 2 or -2),19.8,q[2]),4,.4,1.6,0x2B2E33,M.Metal,{ghost=true})
        local g=Out.glow(at(q[1]-(q[1]>0 and 2.4 or -2.4),19.55,q[2]),2.8,.1,1.2,0xFFF0D0) Out.point(g,0xFFE9C6,44,1.5)
    end
    -- the things a yard is full of
    local function tyres(x,z,n_,yaw) for i=0,n_-1 do T.disc(at(x+(i%2)*.15,Yard.FLOOR+.45+i*.86,z)*A(0,yaw+i,0),.8,2.5,0x17181A,M.SmoothPlastic) end end
    tyres(-57,38,5,0) tyres(-54.2,39,4,1) tyres(-56.6,41.4,3,2) tyres(56.6,36,4,1) tyres(54,37.6,3,0)
    for i,q in ipairs({{-44,41},{-41.4,42},{-42.6,44.6}}) do T.disc(at(q[1],Yard.FLOOR+1.7,q[2]),3.4,2.3,i==2 and 0x2B63A8 or 0xA8352B,M.CorrodedMetal) for _,y in ipairs({1.1,2.3}) do T.disc(at(q[1],Yard.FLOOR+y,q[2]),.16,2.42,INK,M.Metal,flat) end end
    for _,q in ipairs({{42,42,.2},{46.6,43.4,-.3}}) do part(at(q[1],Yard.FLOOR+1.3,q[2])*A(0,q[3],0),3.6,2.6,3.2,0x9A7347,M.WoodPlanks) end part(at(44,Yard.FLOOR+3.8,42.8)*A(0,.5,0),3,2.4,2.8,0x9A7347,M.WoodPlanks)
    T.sign(part(at(0,4.6,71.6),46,4,.1,CREAM,M.WoodPlanks,flat),Enum.NormalId.Front,"СМЕНИЛ КОЛЁСА — СМЕНИЛ ЖИЗНЬ",RED,Enum.Font.GothamBlack,1)
    -- foot of the tube man: the fan; the man himself is drawn by the client
    local f=base*Yard.DANCER T.disc(f*C(0,.8,0),1.6,3.4,INK,M.Metal) T.disc(f*C(0,1.7,0),.2,2.8,0x8C9094,M.DiamondPlate,flat)
    model:SetAttribute("Parts",#model:GetDescendants())
    model.Parent=workspace
    return {model=model}
end
-- ===================================================================== client: the tube man
function Yard.client(c)
    local K={} local G,R=c.G,c.R local d for _,q in ipairs(R.dealers) do if q.id=="yard" then d=q end end if not d then return K end
    local foot=c.Estate.frame(R,d)*Yard.DANCER local home=foot.Position local folder,body,arms,face
    local function piece(kind,x,y,z,color) local p=Instance.new("Part") p.Shape=kind p.Size=V(x,y,z) p.Color=color p.Material=M.Fabric p.Anchored=true p.CanCollide=false p.CanQuery=false p.CanTouch=false p.CastShadow=false p.TopSurface=Enum.SurfaceType.Smooth p.BottomSurface=Enum.SurfaceType.Smooth p.Parent=folder return p end
    local red,yel=Color3.fromRGB(214,48,38),Color3.fromRGB(255,205,64)
    local function make()
        folder=Instance.new("Folder") folder.Name="NYDTubeMan" folder.Parent=workspace body,arms={},{}
        for i=1,9 do body[i]=piece(Enum.PartType.Cylinder,2,2.5-i*.05,2.5-i*.05,i==9 and yel or red) end
        for i=1,6 do arms[i]=piece(Enum.PartType.Cylinder,1.9,1,1,red) end
        for i=1,6 do arms[6+i]=piece(Enum.PartType.Block,.16,1.5,.3,i%2==0 and yel or red) end
        face={piece(Enum.PartType.Ball,.5,.5,.5,Color3.new(.06,.06,.07)),piece(Enum.PartType.Ball,.5,.5,.5,Color3.new(.06,.06,.07)),piece(Enum.PartType.Block,1.1,.22,.2,Color3.new(.06,.06,.07))}
    end
    local function drop() if folder then folder:Destroy() end folder,body,arms,face=nil,nil,nil,nil end
    local function between(p,a,b,extra) local d_=b-a local l=d_.Magnitude if l<.01 then return end p.Size=V(l+(extra or .5),p.Size.Y,p.Size.Z) p.CFrame=CFrame.lookAt((a+b)/2,b)*A(0,pi/2,0) end
    function K.frame(t,eye) -- t: seconds; the man is there only for who is near
        local far=(eye-home).Magnitude
        if far>(folder and 330 or 290) or (G.quality or 2)<=1 and far>150 then if folder then drop() end return end
        if not folder then make() end
        -- a wave runs up the hose, now and then the air fails and he bends over
        local slump=math.max(0,sin(t*.9)*sin(t*.37)-.35)*1.5 local p,tilt,side=foot*V(0,1.7,0),0,0 local pts={p} local frames={}
        for i=1,9 do
            local k=i/9
            tilt+=(sin(t*3.1-i*.75)*.2+slump*.34)*k side+=sin(t*2.3-i*.6+1)*.17*k
            local f=foot.Rotation*A(tilt,0,side) p=p+f.UpVector*1.8 pts[i+1]=p frames[i]=f
        end
        for i=1,9 do between(body[i],pts[i],pts[i+1],.55) end
        for s=1,2 do local q=s==1 and -1 or 1 local a=pts[8]+frames[8].RightVector*q*1 local f=frames[8]
            for j=1,3 do local w=sin(t*5.2+j*.9+s*2)*.8 local b=a+(f.RightVector*q*(1.1+.2*j)+f.UpVector*(w+.9-slump*1.6)+f.LookVector*sin(t*4+j+s)*.7)*.95 between(arms[(s-1)*3+j],a,b,.35) a=b end
        end
        local top,f=pts[10],frames[9] for i=1,6 do arms[6+i].CFrame=C(top)*f*A(sin(t*7+i)*.5,0,(i-3.5)*.32+sin(t*6+i*2)*.25)*C(0,.8,0) end
        local h=C((pts[9]+pts[10])/2)*f face[1].CFrame=h*C(-.45,.35,-1.02) face[2].CFrame=h*C(.45,.35,-1.02) face[3].CFrame=h*C(0,-.3,-1.04)
        K.pts=pts
    end
    K.drop=drop return K
end
return Yard
