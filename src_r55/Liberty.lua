-- R79. LIBERTY FIELD as a real airport: the checkpoint at the end of the bridge with barriers and armed people, the closed
-- airfield with a sliding gate, and everything that makes the terminal look like one. module Airport calls deck and draw;
-- positions are relative to R.origin, north is -Z.
local L={}
local V,C,A=Vector3.new,CFrame.new,CFrame.Angles
local M=Enum.Material
local pi,sin,cos,abs,min,max,clamp,floor=math.pi,math.sin,math.cos,math.abs,math.min,math.max,math.clamp,math.floor
local white,ink,amber,ice,steel,glass,wood,red=0xF1F4F5,0x132839,0xFFBD49,0x9DEDF9,0x51677A,0x5395A4,0xAF7043,0xD5382C
L.POST=V(4470,0,2600) -- the checkpoint: the island's only road runs through it
L.GATE={x=5200,z=2390,w=42} -- the way onto the airfield
-- id, where the arm turns, which way it reaches, from which side cars come (+1: from the city)
L.BOOMS={{id="in",x=4460,z=2619.6,reach=-18.4,from=-1},{id="out",x=4480,z=2580.4,reach=18.4,from=1}}
function L.roof(dx) return 36.4+12*cos(clamp(dx/540,-.5,.5)*pi)^2 end -- height of the terminal's roof, dx from its middle
local GATES={{5350,2190},{5600,2190},{5850,2190}} -- planes with their noses to the terminal
L.STANDS=GATES
-- ================================================================================================ what is solid
function L.deck(emit)
    local function slab(x,y,z,w,h,d,kind) emit(kind,C(x,y,z),V(w,h,d)) end
    -- the checkpoint: two booths, pillars, fences that leave no way round
    for _,s in ipairs({-1,1}) do
        slab(4470,4.2,2600+s*25.4,11,8.4,8,"Hidden")
        for _,x in ipairs({4452,4488}) do slab(x,10,2600+s*33.4,2.6,20,2.6,"Pillar") end
        slab(4386,4,2600+s*32.6,168,8,.8,"Fence")
        slab(4470,1.3,2600+s*20.4,38,2.6,1,"Hidden")
    end
    slab(4470,4,2479,.8,8,176,"Fence") slab(4470,4,3167,.8,8,1066,"Fence")
    -- the airfield: the fence is whole now, one gate in it
    local g=L.GATE
    slab((4302+g.x-g.w/2-3)/2,5,g.z,g.x-g.w/2-3-4302,10,1,"Fence") slab((g.x+g.w/2+3+5390)/2,5,g.z,5390-g.x-g.w/2-3,10,1,"Fence") slab(6354,5,g.z,1088,10,1,"Fence")
    for _,s in ipairs({-1,1}) do slab(g.x+s*(g.w/2+1.5),6,g.z,3,12,3,"Pillar") end slab(g.x+g.w/2+11,4.2,g.z+11,10,8.4,9,"Hidden")
    -- the wave of the terminal's roof and the columns in front of it
    for i=-13,13 do
        local x=i*20 local a,b=L.roof(x-10),L.roof(x+10) local w=math.sqrt(400+(b-a)^2)
        emit("Roof",C(5600+x,(a+b)/2,2473)*A(0,0,math.atan2(b-a,20)),V(w+.2,2,202))
    end
    for _,dx in ipairs({-200,-120,-40,40,120,200}) do slab(5600+dx,3,2543,2.2,6,2.2,"Pillar") end
    -- the planes and the bridges to them: for people and helicopters, a car passes below the wings
    for _,g in ipairs(GATES) do local x,z=g[1],g[2]
        slab(x,18.5,z-6,17,21,168,"High") slab(x,17.4,z-8,152,5,30,"High") slab(x,41,z-80,2.4,24,30,"High")
        for _,s in ipairs({-1,1}) do slab(x+s*34,10.4,z-13,11,11,26,"Hidden") end slab(x,4,z+56,6,8,8,"Hidden") slab(x+30,2.4,z+76,16,4.8,4,"Hidden") slab(x,1.6,z+96,9,3.2,14,"Hidden")
        slab(x+33,17.4,z+134,10,10.4,130,"High") slab(x+20,17.4,z+66,24,10.6,12,"High")
    end
    -- roofs over the car park
    for row=1,2 do for i=0,5 do slab(5426+i*69.6,6.2,2690+row*80+21,1.1,12.4,1.1,"Pillar") end end
end
-- ================================================================================================ what is seen
local function tools(put)
    local T={}
    function T.box(x,y,z,w,h,d,c,mat,tag,ay) put(C(x,y,z)*A(0,ay or 0,0),V(w,h,d),c,mat or M.SmoothPlastic,tag) end
    function T.at(cf,w,h,d,c,mat,tag) put(cf,V(w,h,d),c,mat or M.SmoothPlastic,tag) end
    function T.line(a,b,w,c,mat,h) put(CFrame.lookAt((a+b)*.5,b),V(w,h or w,(a-b).Magnitude),c,mat or M.Metal) end
    function T.text(cf,w,h,t,color) put(cf,V(w,h,.2),ink,M.SmoothPlastic,{text=t,color=color or white,clear=true}) end
    return T
end
function L.checkpoint(put)
    local T=tools(put) local box,at,line,text=T.box,T.at,T.line,T.text
    -- the roof over the road
    box(4470,21,2600,46,1.6,76,white,M.Metal) box(4470,19.9,2600,43,.6,73,0xDDE3E6,M.Metal) box(4470,22.2,2600,40,1,70,steel,M.Metal)
    for _,s in ipairs({-1,1}) do
        box(4470+s*23.2,21,2600,.3,.5,76,s<0 and ice or amber,M.Neon) box(4470,21,2600+s*38.2,46,.5,.3,ice,M.Neon)
        for i=-2,2 do box(4470+s*11,19.5,2600+i*14,14,.16,1,0xFFF3D8,M.Neon,i%2==0 and {light=34} or nil) end
    end
    for _,s in ipairs({-1,1}) do -- s=-1: seen when one comes from the bridge
        local f=C(4470+s*23.6,25.6,2600)*A(0,s*pi/2,0)
        at(f*C(0,0,-.5),74,7.4,.6,ink,M.Metal) at(f*C(0,3.9,-.5),74,.35,.9,ice,M.Neon)
        text(f*C(0,1.2,0),66,4.2,s<0 and "L I B E R T Y   F I E L D" or "Н Ь Ю - Й О Р К") text(f*C(0,-2.1,0),66,2,s<0 and "КОНТРОЛЬ   •   СНИЗЬТЕ СКОРОСТЬ" or "СЧАСТЛИВОГО ПУТИ",amber)
    end
    for _,s in ipairs({-1,1}) do
        local z=2600+s*25.4
        -- the booth
        box(4470,1.4,z,11,2.8,8,ink,M.Metal) box(4470,4.9,z,10.6,4.2,7.6,0x86B9C6,M.Glass,{shell="Window",free=true}) box(4470,7.8,z,12,1.6,9,white,M.Metal) box(4470,8.7,z,12.2,.3,9.2,ice,M.Neon)
        for _,a in ipairs({-1,1}) do for _,b in ipairs({-1,1}) do box(4470+a*5.2,4.9,z+b*3.7,.4,4.2,.4,steel,M.Metal) end end
        box(4470,3,z-s*1,5,.4,2.4,0xD8DDE0) box(4471.4,3.9,z-s*1.2,1.5,1.2,.2,0x101418) text(C(4470,7.8,z-s*4.6)*A(0,s>0 and pi or 0,0),9,1.2,s>0 and "ВЪЕЗД" or "ВЫЕЗД",s>0 and 0x86E58C or white)
        -- the kerb of the lane, painted, and posts that hold a car
        for i=0,9 do box(4452.8+i*3.8,1.3,2600+s*20.4,3.8,2.6,1,i%2==0 and red or white,M.Concrete) end
        for i=0,3 do box(4424+i*5,1.6,2600+s*27,1.3,3.2,1.3,amber,M.Metal) box(4424+i*5,2.7,2600+s*27,1.35,.5,1.35,ink) end
        -- concrete blocks before the post, sand bags at the guards
        for i=0,2 do at(C(4496+i*9,1.2,2600+s*28)*A(0,s*.25,0),8,2.4,2,0xC9CDCF,M.Concrete) end
        for j=0,2 do for i=0,3-j do at(C(4446.4+(j%2)*.3,.55+j*.95,2600+s*(25.4+(i-1.5+j*.5)*2.5))*A(0,(i+j)%2*.12,0),1.9,1,2.5,0xA8946C,M.Fabric) end end
        -- cameras and flood lights
        box(4452,17,2600+s*31,.5,.5,3,ink,M.Metal) box(4451.4,16.4,2600+s*29.4,1.6,.8,.8,0xE9ECEE,M.Metal)
    end
    for _,x in ipairs({4438,4502}) do for i=-7,7 do box(x,.12,2600+i*3.9,2.2,.24,3.9,i%2==0 and amber or 0x17191D,M.SmoothPlastic) end end
    box(4470,.1,2600,64,.06,.7,amber) box(4446,.11,2609,1.4,.06,16.6,white) box(4494,.11,2591,1.4,.06,16.6,white)
    -- the fences: posts and barbed wire
    local function wire(a,b) local n=max(1,floor((b-a).Magnitude/16)) for i=0,n do local p=a:Lerp(b,i/n) box(p.X,4.4,p.Z,.5,8.8,.5,steel,M.Metal) end line(a+V(0,8.8,0),b+V(0,8.8,0),.14,0xB9C3C9) line(a+V(0,9.4,0),b+V(0,9.4,0),.14,0xB9C3C9) line(a+V(0,.3,0),b+V(0,.3,0),.5,0x7C878E,M.Concrete) end
    for _,s in ipairs({-1,1}) do wire(V(4304,0,2600+s*32.6),V(4452,0,2600+s*32.6)) end wire(V(4470,0,2566),V(4470,0,2391)) wire(V(4470,0,2634),V(4470,0,3698))
    -- the gate of the airfield
    local g=L.GATE
    box(g.x,.02,2480,30,.1,180,0x39464F,M.Asphalt) for i=0,6 do box(g.x,.1,2412+i*22,.5,.05,11,amber) end box(g.x,.02,2350,30,.1,80,0x39464F,M.Asphalt)
    for _,s in ipairs({-1,1}) do box(g.x+s*(g.w/2+1.5),12.6,g.z,3.6,1.2,3.6,ink,M.Metal) box(g.x+s*(g.w/2+1.5),13.8,g.z,1.2,1.2,1.2,amber,M.Neon) end
    local z=g.z+11 local x=g.x+g.w/2+11
    box(x,1.4,z,10,2.8,9,ink,M.Metal) box(x,4.9,z,9.6,4.2,8.6,0x86B9C6,M.Glass,{shell="Window",free=true}) box(x,7.8,z,11,1.6,10,white,M.Metal) box(x,8.7,z,11.2,.3,10.2,ice,M.Neon)
    text(C(x,7.8,z+5.1),9,1.2,"ОХРАНА",amber) at(C(g.x-g.w/2-14,7,g.z+1.4),20,6,.4,ink,M.Metal) text(C(g.x-g.w/2-14,8,g.z+1.7),18,2.4,"ЛЁТНОЕ ПОЛЕ",white) text(C(g.x-g.w/2-14,5.6,g.z+1.7),18,1.5,"ТОЛЬКО ДЛЯ ПИЛОТОВ",amber)
    wire(V(4304,0,g.z),V(g.x-g.w/2-3,0,g.z)) wire(V(g.x+g.w/2+3,0,g.z),V(5388,0,g.z)) wire(V(5812,0,g.z),V(6896,0,g.z))
end
function L.terminal(put) -- the outside of the terminal, with the plaza
    local T=tools(put) local box,at,line,text=T.box,T.at,T.line,T.text
    for i=-13,13 do -- under the roof: wood, a light edge, glass between the wall and the roof
        local x=i*20 local a,b=L.roof(x-10),L.roof(x+10) local tilt=math.atan2(b-a,20) local cf=C(5600+x,(a+b)/2,0)*A(0,0,tilt) local w=20/cos(tilt)+.2
        at(cf*C(0,-1.3,2473),w,.6,198,i%2==0 and 0xB57A4A or 0xA66C3F,M.Wood) at(cf*C(0,-.2,2574.2),w,.9,.4,ice,M.Neon) at(cf*C(0,1.3,2473),w*.9,.7,150,0xDCE2E5,M.Metal)
        if abs(x)<=200 then local h=(a+b)/2-33.4 for _,z in ipairs({2510.6,2390}) do box(5600+x,32+h/2,z,19.4,h,.4,glass,M.Glass,{shell="Window",free=true}) box(5600+x-10,32+h/2,z,.6,h,.8,ink,M.Metal) end end
        if i%3==0 and abs(x)<=200 then at(cf*C(0,-1.8,2542),1.6,.3,40,0xFFEFD0,M.Neon,{light=40}) end
    end
    for _,dx in ipairs({-200,-120,-40,40,120,200}) do -- columns like a V
        box(5600+dx,.6,2543,4.4,1.2,4.4,0xC9CED1,M.Concrete)
        for _,s in ipairs({-1,1}) do line(V(5600+dx,1,2543),V(5600+dx+s*17,L.roof(dx+s*17)-1.6,2546),1.9,white) line(V(5600+dx,1,2543),V(5600+dx+s*9,L.roof(dx+s*9)-1.6,2516),1.5,white) end
    end
    for _,s in ipairs({-1,1}) do box(5600+s*210,34.6,2450,.4,5.2,120,glass,M.Glass,{shell="Window",free=true}) box(5600+s*210,32,2450,1.4,.8,121,ink,M.Metal) box(5600,32,2450+s*60,420,.8,1.2,ink,M.Metal) end
    local top=L.roof(0)
    for _,s in ipairs({-1,1}) do for j=0,2 do box(5600+s*(18+j*28),top+3,2566,.8,6,.8,steel,M.Metal) end end box(5600,top+1.9,2566,170,.7,1.4,steel,M.Metal)
    text(C(5600,top+9,2566.4),176,15,"LIBERTY  FIELD",white) box(5600,top+1.2,2567.4,168,.35,.35,ice,M.Neon)
    text(C(5600,17,2511.4),44,5,"ВЫЛЕТ   •   ПРИЛЁТ",amber)
    -- jet bridges to the noses of the planes
    for _,g in ipairs(GATES) do
        local x,z=g[1],g[2] local a,b=V(x+36,17.4,2389),V(x+30,17.4,z+68) local d=(b-a).Magnitude local f=CFrame.lookAt((a+b)/2,b)
        box(x+36,17.4,2386,13,12,10,white,M.Metal) at(f,9.4,1,d,steel,M.Metal) at(f*C(0,0,0)*C(0,-4.6,0),9.4,1,d,0xCBD2D6,M.Metal) at(f*C(0,4.9,0),10,1,d,white,M.Metal)
        for _,s in ipairs({-1,1}) do at(f*C(s*4.6,.2,0),.3,8.4,d,0x8FC3CF,M.Glass,{shell="Window",free=true}) for k=0,8 do at(f*C(s*4.7,.2,-d/2+k*d/8),.4,8.6,.6,k%4==0 and amber or steel,M.Metal) end end
        local cab=V(x+20,17.4,z+66) at(C(cab),24,10.6,12,white,M.Metal) at(C(x+9.4,17.2,z+66),3.4,11,12.6,0x1B2026,M.Fabric) at(C(x+22,18.4,z+72.1),14,4,.2,0x1E2A33,M.Glass)
        for _,s in ipairs({-1,1}) do line(V(x+30+s*3.6,12.6,z+76),V(x+30+s*5,2.2,z+76),1.4,steel) end box(x+30,1.5,z+76,14,1.4,4,0x23282E,M.Metal) for _,s in ipairs({-1,1}) do box(x+30+s*7.4,1.7,z+76,1.6,3.4,3.4,0x15171A) end
        text(C(x+22,18,z+72.4),10,3,"B"..(g[1]==5350 and 1 or g[1]==5600 and 2 or 3),amber)
        box(x,.14,z+82,2,.06,30,amber) box(x,.15,z+97,16,.06,1.4,red)
    end
    -- flags, planters
    for _,s in ipairs({-1,1}) do for k=0,4 do local x=5600+s*(48+k*24) local c=({0x1D5FA8,0xD9B23A,0x2F8F5B,0xB6332C,0xEDF1F3})[(k+(s>0 and 2 or 0))%5+1]
        box(x,15,2633,.5,30,.5,0xE4E9EC,M.Metal) box(x+4.6,26.4,2633,8.6,5.4,.14,c,M.Fabric) box(x+4.6,26.4,2633,8.7,1.4,.18,white,M.Fabric) box(x,.8,2633,2.6,1.6,2.6,0x9AA2A7,M.Concrete) end end
    -- roofs over the parked cars: solar panels, light under them
    for row=1,2 do local z=2690+row*80
        for i=0,5 do local x=5426+i*69.6 line(V(x,12,z+21),V(x,14.6,z-18),1,white) end
        at(C(5600,14,z+1)*A(.066,0,0),366,.5,44,white,M.Metal) for i=0,14 do at(C(5429+i*24.4,14.5,z+1)*A(.066,0,0),23,.3,41,0x1C2F4A,M.Glass) end
        at(C(5600,13.4,z+1)*A(.066,0,0),350,.16,.8,0xFFF0D2,M.Neon) for i=0,3 do box(5465+i*90,13,z+1,3,.2,1,0xFFF0D2,M.Neon,{light=36}) end
    end
    -- in the park: three paper planes rising out of a pool
    local c=V(5600,0,3090)
    for k=0,15 do local a=k*pi/8 at(C(c)*A(0,a,0)*C(0,.9,-31),12.8,1.8,3,0xD3D7D9,M.Concrete) end
    for k=0,3 do at(C(c+V(0,.5,0))*A(0,k*pi/4,0),58,.5,24.6,0x3E8FA8,M.Glass) end
    for k=0,2 do local f=CFrame.lookAt(c+V(-13+k*12,13+k*9,6-k*7),c+V(18+k*12,29+k*12,-10-k*8)) line(c+V(-13+k*12,0,6-k*7),f.Position,1.1,steel)
        for _,s in ipairs({-1,1}) do at(f*A(0,0,s*.3)*C(s*4,0,2)*A(0,s*.42,0),7,.35,20,white,M.Metal) at(f*C(s*.5,-1.6,3)*A(0,0,s*.12),.3,3.4,15,ice,M.Metal) end end
    for k=0,5 do local a=k*pi/3 at(C(c)*A(0,a,0)*C(0,1.4,-24),1,.4,1,0xCFF4FF,M.Neon,k%2==0 and {light=26} or nil) end
    -- banners along the road in
    for x=4580,5180,120 do for _,s in ipairs({-1,1}) do local z=s<0 and 2566 or 2636 box(x+1.9,13,z,3.2,7,.16,x%240==20 and 0x1D5FA8 or 0x12806E,M.Fabric) box(x+1.9,16.7,z,3.6,.24,.3,steel,M.Metal) end end
end
function L.field(put) -- life at the planes: carts, tugs, a tanker, signs of the taxiways, a wind sock, the tower
    local T=tools(put) local box,at,line,text=T.box,T.at,T.line,T.text
    local function wheels(f,l,w) for _,a in ipairs({-1,1}) do for _,b in ipairs({-1,1}) do at(f*C(a*w,.9,b*l),.8,1.8,1.8,0x15171A) end end end
    local function train(x,z,yaw,n)
        local f=C(x,0,z)*A(0,yaw,0) at(f*C(0,2,0),5,2,8,amber,M.Metal) at(f*C(0,3.8,1.6),4.6,1.6,3.4,ink) at(f*C(0,6.4,1.6),5,.3,4,white,M.Metal) for _,s in ipairs({-1,1}) do at(f*C(s*2.2,5.2,1.6),.2,2.4,3.6,0x9FC6CF,M.Glass) end wheels(f,2.6,2.3)
        for k=1,n do local g=f*C(0,0,k*11) at(g*C(0,1.7,0),6,.5,9,steel,M.Metal) at(g*C(0,1.4,-5.4),.4,.4,2.4,ink) wheels(g,3,2.6) for j=0,2 do at(g*C((j-1)*1.8,3,(j%2)*2.4-1.2),1.7,2.2,3.6,({0x7A2F2A,0x24415E,0x3C3F45})[(j+k)%3+1],M.Fabric) at(g*C((1-j)*1.7,3+(j==1 and 2 or 0),2.2-(j%2)*1.6),1.6,2,3.2,({0x9B7B45,0x2B2D31,0x51708A})[(j+k)%3+1],M.Fabric) end at(g*C(0,6.8,0),6.2,.25,9.2,0xDDE3E6,M.Metal) for _,s in ipairs({-1,1}) do at(g*C(s*2.9,4.4,4.2),.25,4.8,.25,steel) at(g*C(s*2.9,4.4,-4.2),.25,4.8,.25,steel) end end
    end
    train(5412,2262,.5,3) train(5668,2232,-2.4,2) train(5790,2330,1.57,3)
    for _,g in ipairs(GATES) do local x,z=g[1],g[2] -- the tug at the nose wheel, cones round the wings
        local f=C(x,0,z+96) at(f*C(0,1.7,0),9,2.2,14,white,M.Metal) at(f*C(0,2.2,0),9.2,.6,14.2,red) at(f*C(-1.8,4,2.6),4,2.4,5,0x1E2A33,M.Glass) at(f*C(-1.8,5.4,2.6),4.4,.3,5.4,white,M.Metal) at(f*C(-1.8,5.9,2.6),.8,.6,.8,amber,M.Neon) wheels(f,4.4,4.6) at(f*C(0,1.3,-13),.6,.5,14,amber,M.Metal)
        for _,s in ipairs({-1,1}) do for k=0,2 do box(x+s*(84-k*18),1,z-24+k*20,1,2,1,0xF0641E) box(x+s*(84-k*18),1.2,z-24+k*20,1.1,.5,1.1,white) end end
    end
    do local f=C(5486,0,2196)*A(0,.1,0) -- the tanker
        at(f*C(0,1.9,0),8.4,1.2,30,0x2A2F35,M.Metal) at(f*C(0,5.2,-11.6),8.4,6.2,6.4,white,M.Metal) at(f*C(0,6.6,-14.9),7.6,2.6,.2,0x1E2A33,M.Glass) at(f*C(0,6.4,3.6),7,7,21,0xE4E8EA,M.Metal,{tankz=true}) at(f*C(0,6.4,3.6),7.14,1.1,21.2,0xC23127) wheels(f,-11,3.8) wheels(f,8,3.8) wheels(f,12,3.8) end
    for _,q in ipairs({{4620,2006,"A1"},{5550,2006,"B"},{6530,2006,"C2"},{5120,1938,"A"},{6100,1938,"C"}}) do box(q[1],2,q[2],8,3.4,.7,0x101214,M.Metal) text(C(q[1],2,q[2]+.45),7.6,3,q[3],amber) for _,s in ipairs({-1,1}) do box(q[1]+s*3,.3,q[2],.5,.6,.5,steel) end end
    for x=4620,6580,80 do box(x,.4,1944,.7,.8,.7,0x3B7BFF,M.Neon) box(x,.4,2002,.7,.8,.7,0x3B7BFF,M.Neon) end
    for _,x in ipairs({4760,6440}) do box(x,9,1662,.5,18,.5,white,M.Metal) for k=0,3 do box(x+1.6+k*2.5,17-k*.25,1662,2.5,2.6-k*.4,2.6-k*.4,k%2==0 and 0xF0641E or white,M.Fabric) end end
    for i=0,3 do box(4900+i*7,.9,1672,3,1.4,2,i<2 and 0xFFF6E8 or 0xFF4A33,M.Neon) end
    -- the tower: fins, light rings, a gallery, a dish
    for _,a in ipairs({-1,1}) do for _,b in ipairs({-1,1}) do box(6340+a*20,46,2230+b*20,3,92,3,white,M.Metal) end end
    for y=18,82,16 do box(6340,y,2230,39.4,.7,39.4,y%32==18 and ice or 0xC6D0D5,y%32==18 and M.Neon or M.Metal) end
    box(6340,87.5,2230,92,1.4,92,0xDDE2E4,M.Metal) for _,s in ipairs({-1,1}) do box(6340+s*45.6,90,2230,.3,4,92,steel,M.Metal) box(6340,90,2230+s*45.6,92,4,.3,steel,M.Metal) end
    box(6340,115,2230,60,4,60,0xCBD2D6,M.Metal) line(V(6326,117,2230),V(6326,126,2230),1.6,steel) at(C(6326,128,2230)*A(.35,.6,0),18,9,1,0xE6EBED,M.Metal) at(C(6326,128,2230)*A(.35,.6,0)*C(0,0,-3),.6,.6,6,red,M.Metal)
    -- round lights at the hangars
    for _,x in ipairs({4800,5040}) do for j=-3,3 do box(x+j*26,37,2344.8,8,.5,.8,0xFFF0D2,M.Neon,j%3==0 and {light=44} or nil) end for _,s in ipairs({-1,1}) do for j=0,3 do box(x+s*98.6,20,2140+j*58,.8,40,3,white,M.Metal) end end end
end
function L.hall(put) -- inside: check-in, the control, kiosks. Local to the middle of the hall (5600,2450)
    local T=tools(put)
    local function p(x,y,z,w,h,d,c,mat,tag) put(C(5600+x,y,2450+z),V(w,h,d),c,mat or M.SmoothPlastic,tag) end
    local function text(x,y,z,w,h,t,c) T.text(C(5600+x,y,2450+z),w,h,t,c) end
    -- the control: five frames, two belts with their tunnels, a line on the floor
    p(-4,.2,-37,92,.06,1,amber) for i=0,4 do local x=-26+i*13 for _,s in ipairs({-1,1}) do p(x+s*2.3,4.2,-43,.7,8.4,2,0xD7DCDF,M.Metal) p(x+s*2.3,4.4,-41.95,.2,6.4,.1,0x57E08A,M.Neon) end p(x,8.8,-43,5.3,1,2,ink,M.Metal) p(x,8.8,-41.9,1.6,.5,.1,0x57E08A,M.Neon) end
    for _,x in ipairs({-19.5,19.5}) do p(x,1.6,-46,4,3,16,steel,M.Metal) p(x,3.2,-46,3.6,.3,16,0x1A1D21) p(x,5,-47,5,3.6,6,0xE3E7E9,M.Metal) p(x,5.6,-43.9,3.4,1.4,.1,0x2C6FB5,M.Neon) p(x-.6,3.8,-40.6,2.4,1,2,0x8B3F2B,M.Fabric) end
    text(-4,12.4,-42,60,2.4,"КОНТРОЛЬ БЕЗОПАСНОСТИ",amber)
    -- check-in along the north wall, west of the control
    for i=0,6 do local x=-190+i*20 p(x,2.1,-46,12,4.2,3.4,i%2==0 and 0x1D5FA8 or 0x12806E,M.Metal) p(x,4.4,-46,13,.3,4.4,white,M.Marble) p(x+2,5.4,-46.6,2.4,1.7,.2,0x101418) p(x,9.4,-53,12,3.4,.4,ink,M.Metal) text(x,9.4,-52.6,11,2.6,"СТОЙКА "..(i+1),i%2==0 and ice or white) p(x+7.8,1,-44,2.4,.5,8,0x1A1D21) end
    p(-130,.2,-36,142,.05,.6,ice,M.Neon)
    -- rope lines, plants, a kiosk of newspapers, screens on the columns
    for r=0,2 do for i=0,5 do p(-190+i*17,1.8,-30+r*5,.35,3.6,.35,0xC9A85A,M.Metal) p(-190+i*17,.15,-30+r*5,1.3,.3,1.3,0x2B2E33,M.Metal) if i<5 then p(-181.5+i*17,3,-30+r*5,17,.22,.14,0x8C1D2C,M.Fabric) end end end
    for _,q in ipairs({{-196,48},{-60,50},{60,50},{196,48},{98,-48}}) do p(q[1],1.5,q[2],5,3,5,white,M.Marble) for k=0,4 do put(C(5600+q[1],6.6,2450+q[2])*A(.4*cos(k*1.26),k*1.26,.4*sin(k*1.26)),V(3,7,3),k%2==0 and 0x2F6B45 or 0x3C7D50,M.Grass) end end
    p(150,3,40,26,6,10,0x7A2F2A,M.Wood) p(150,6.4,40,28,.6,12,white,M.Marble) p(150,13,40,30,1.2,14,ink,M.Metal) for _,a in ipairs({-1,1}) do for _,b in ipairs({-1,1}) do p(150+a*13.5,9.6,40+b*5.5,.6,6.4,.6,ink,M.Metal) end end text(150,13,47.2,24,1.8,"ПРЕССА   •   СУВЕНИРЫ",amber) for i=0,7 do p(140+i*2.8,7.4,43,2,1.4,1.6,({0xE3C04A,0x3C7DB5,0xC5533F,0xE9ECEE})[i%4+1]) end
    -- a glider under the ceiling
    local f=C(5600+40,23,2450+12)*A(.06,.9,.12) put(f,V(2.2,2,26),white,M.Metal) put(f*C(0,.6,-3),V(52,.5,4.4),red,M.Metal) put(f*C(0,.6,-3),V(30,.6,4.6),white,M.Metal) put(f*C(0,.4,11.4),V(14,.4,3),red,M.Metal) put(f*C(0,3,11.8),V(.4,5,3.4),red,M.Metal) put(f*C(0,1.1,-7),V(1.8,1.3,5),0x1E2A33,M.Glass)
end
-- ================================================================================================ the server
-- c: R,store,players,Guards,stars(p)
function L.server(c)
    local X=c.R.origin local Guards=c.Guards
    local function post(x,z,tx,tz,gun) return {cf=CFrame.lookAt(V(X+x,3.1,z),V(X+tx,3.1,tz)),gun=gun} end
    local S={}
    S.road=Guards.group({id="road",at=V(X+4470,3,2600),reach=26,hear=110,cap=4,stars=2,near=430,warn=13,barrels=3,sight=190,respawn=240,tag="ОХРАНА",posts={
        post(4450,2621.6,4380,2609,"rifle"),post(4450,2578.4,4380,2591,"rifle"),post(4490,2629,4600,2609,"rifle"),post(4490,2571,4600,2591,"rifle"),post(4478,2632,4400,2625,"shotgun")}})
    S.hall=Guards.group({id="hall",at=V(X+5600,3,2520),reach=20,hear=80,cap=4,stars=2,near=330,warn=13,barrels=3,sight=120,respawn=240,tag="ОХРАНА",posts={
        post(5583,2517,5570,2600,"rifle"),post(5617,2517,5630,2600,"rifle"),post(5571,2411,5571,2500,"pistol"),post(5625,2411,5625,2500,"pistol")}})
    S.field=Guards.group({id="field",at=V(X+L.GATE.x,3,L.GATE.z),reach=22,hear=90,cap=4,stars=2,near=360,warn=13,barrels=2,sight=170,respawn=240,tag="ОХРАНА",posts={
        post(L.GATE.x+25.6,L.GATE.z+5,L.GATE.x+20,2600,"rifle"),post(L.GATE.x-24,L.GATE.z+5,L.GATE.x-20,2600,"rifle")}})
    -- people walk through the gate only when their own device has opened it (own body, own device): a real wall for everybody else
    local p=Instance.new("Part") p.Name="LibertyGate" p.Size=V(L.GATE.w,10,1) p.CFrame=C(X+L.GATE.x,5,L.GATE.z) p.Transparency=1 p.Anchored=true p.CanTouch=false p.Material=M.Metal p.Parent=workspace
    local remote=Instance.new("RemoteEvent") remote.Name="LibertyNet" remote.Parent=c.store
    local last=setmetatable({},{__mode="k"})
    function S.ram(p,id) -- somebody broke through: believed only where he can have done it
        local g=id=="gate" and S.field or (id=="in" or id=="out") and S.road if not g then return end
        local at=Guards.place(p) if not at or (at-g.at).Magnitude>130 or os.clock()-(last[p] or -9)<3 then return end
        last[p]=os.clock() Guards.alarm(g,p,45) return true
    end
    remote.OnServerEvent:Connect(function(p,op,id) if op=="ram" and type(id)=="string" then S.ram(p,id) end end)
    task.spawn(function() -- a wanted man at the post is recognised
        while remote.Parent do task.wait(1)
            for _,q in ipairs(c.players:GetPlayers()) do if (q:GetAttribute("Wanted") or 0)>=2 then local at=Guards.place(q) if at then
                if (at-S.road.at).Magnitude<95 then Guards.alarm(S.road,q,12) elseif (at-S.hall.at).Magnitude<60 then Guards.alarm(S.hall,q,12) end end end end
        end
    end)
    return S
end
-- ================================================================================================ the device
-- c: G,R,player,street,parent,car()->v,cars()->list,store,say(text)
function L.client(c)
    local G,R,player=c.G,c.R,c.player
    local X=R.origin
    local K={arms={},now=0} -- now: own clock, it runs with the frames
    local remote task.spawn(function() remote=c.store:WaitForChild("LibertyNet",60) end)
    local folder
    local function part(cf,x,y,z,h,mat) local p=Instance.new("Part") p.Anchored=true p.CanCollide=false p.CanTouch=false p.CanQuery=false p.Size=V(x,y,z) p.CFrame=cf p.Color=Color3.fromRGB(floor(h/65536)%256,floor(h/256)%256,h%256) p.Material=mat or M.Metal p.Parent=folder return p end
    local function sound(id,at,vol,speed) local p=part(C(at),.2,.2,.2,0) p.Transparency=1 local s=Instance.new("Sound") s.SoundId=id s.Volume=vol s.PlaybackSpeed=speed or 1 s.RollOffMaxDistance=260 s.RollOffMinDistance=20 s.Parent=p s:Play() game:GetService("Debris"):AddItem(p,3) end
    local function wall(b,on) if on and not b.list then b.list={} R.space.add(b.cf,b.size,M.Metal,nil,b.list,"gate") elseif not on and b.list then R.space.clear(b.list) b.list=nil end end
    local function build()
        folder=Instance.new("Folder") folder.Name="LibertyGates"
        for _,q in ipairs(L.BOOMS) do
            local b={q=q,k=0,want=0,at=V(X+q.x,3.7,q.z),parts={},cf=C(X+q.x,2.6,q.z+q.reach/2),size=V(.8,4,abs(q.reach))}
            part(C(X+q.x,2.1,q.z),2,4.2,2,0xE8ECEE) part(C(X+q.x,4.3,q.z),2.2,.3,2.2,0x23282E) b.lamp=part(C(X+q.x,4.8,q.z),.8,.8,.8,0xFF4A33,M.Neon)
            local n=8 local l=abs(q.reach)/n for i=1,n do b.parts[i]={part(C(),.45,.6,l,i%2==1 and 0xD5382C or 0xF4F6F7,M.SmoothPlastic),C(0,0,(i-.5)*l*(q.reach>0 and 1 or -1))} end
            b.parts[n+1]={part(C(),.5,1.3,2.6,0x23282E),C(0,0,-1.6*(q.reach>0 and 1 or -1))}
            K.arms[#K.arms+1]=b
        end
        local g=L.GATE local s={gate=true,k=0,want=0,at=V(X+g.x,5,g.z),parts={},cf=C(X+g.x,5,g.z),size=V(g.w,10,1),q={id="gate"}}
        for i=0,10 do s.parts[#s.parts+1]={part(C(),.5,9.4,.5,0x39424A),C(-g.w/2+i*g.w/10,0,0)} end
        for _,y in ipairs({-4.6,0,4.6}) do s.parts[#s.parts+1]={part(C(),g.w,.6,.7,0x39424A),C(0,y,0)} end
        for i=0,4 do s.parts[#s.parts+1]={part(C()*A(0,0,0),g.w/5-.3,1.1,.8,i%2==0 and 0xFFBD49 or 0x17191D,M.SmoothPlastic),C(-g.w/2+(i+.5)*g.w/5,2.3,0)} end
        s.lamp=part(C(X+g.x+g.w/2+1.5,15,g.z),1.2,1,1.2,0xFFBD49,M.Neon) K.gate=s K.arms[#K.arms+1]=s
        folder.Parent=c.parent
    end
    local function pose(b)
        if b.gate then local at=b.cf*C(-b.k*(L.GATE.w-2),0,0) for _,p in ipairs(b.parts) do p[1].CFrame=at*p[2] end
        else local side=b.q.reach>0 and 1 or -1 local at=C(b.at)*A(-side*b.k*1.42,0,0) for _,p in ipairs(b.parts) do p[1].CFrame=at*p[2] end end
    end
    local function drop() if not folder then return end for _,b in ipairs(K.arms) do wall(b,false) end folder:Destroy() folder=nil K.arms={} K.gate=nil K.bits=nil end
    local function smash(b) -- the pieces fly in the direction of the car
        b.broken=K.now+45 b.want=1 wall(b,false) K.bits=K.bits or {}
        local v=c.car() local dir=V(sin(v.yaw),0,-cos(v.yaw))*max(12,abs(v.speed)*.5)*(v.speed<0 and -1 or 1)
        for i,p in ipairs(b.parts) do K.bits[#K.bits+1]={p=p[1],cf=p[1].CFrame,v=dir*(.6+math.random()*.6)+V((math.random()-.5)*14,9+math.random()*13,(math.random()-.5)*14),w=V(math.random()*7,math.random()*7,math.random()*7),t=0} end
        if c.mix then pcall(function() c.mix:hit(.8) end) end
        if remote then remote:FireServer("ram",b.q.id) end if c.say then c.say("ТРЕВОГА В АЭРОПОРТУ") end
    end
    K.smash=smash
    local told=0
    local function deny(text) if os.clock()>told then told=os.clock()+7 if c.say then c.say(text) end end end
    function K.pilot() return (player:GetAttribute("Copters") or "")~="" end
    function K.tick(x,z,dt) -- x relative to the island
        K.now+=dt
        local near=x>3900 and x<5900 and z>1700 and z<3300
        if near and not folder then build() for _,b in ipairs(K.arms) do pose(b) wall(b,true) end elseif not near and folder then drop() end
        if not folder then return end
        local v=c.car() local driving=not player:GetAttribute("OnFoot") and not player:GetAttribute("Flying")
        local stars=player:GetAttribute("Wanted") or 0
        local vx,vz=v.x-X,v.z local speed=abs(v.speed or 0) local mx,mz=sin(v.travel or v.yaw)*(v.speed or 0),-cos(v.travel or v.yaw)*(v.speed or 0)
        if not driving then vx,vz,speed,mx,mz=x,z,0,0,0 end
        for _,b in ipairs(K.arms) do
            local open,mine=false,false
            if b.broken then if K.now>b.broken then b.broken=nil b.k=0 b.want=0 for i=#(K.bits or {}),1,-1 do table.remove(K.bits,i) end pose(b) wall(b,true) end continue end
            if b.gate then
                local d=math.sqrt((vx-L.GATE.x)^2+(vz-L.GATE.z)^2) mine=d<(driving and max(46,speed*1.3) or 24)
                local inside=vz<L.GATE.z-1
                if mine then if inside or stars==0 and K.pilot() then open=true elseif d<40 then deny(stars>0 and "ВОРОТА ЗАКРЫТЫ. ВЫ В РОЗЫСКЕ" or "НА ПОЛЕ ТОЛЬКО ПИЛОТЫ. ВЕРТОЛЁТ МОЖНО КУПИТЬ В SKYLINE HELI") end end
            else
                local q=b.q local along=(vx-q.x)*-q.from local lane=abs(vz-(q.z+q.reach/2))<13 -- along<0: before the arm
                along=q.from<0 and vx-q.x or q.x-vx
                mine=lane and driving and along<9 and along>-max(48,speed*1.5)
                if mine then if stars<2 then open=true elseif along<0 and along>-40 then deny("ШЛАГБАУМ ЗАКРЫТ. ВЫ В РОЗЫСКЕ") end end
                if not open and not (mine and stars>=2) then for _,a in ipairs(c.cars()) do if a.x and a.obj and abs(a.z-(q.z+q.reach/2))<11 then local s=q.from<0 and a.x-X-q.x or q.x-(a.x-X) if s<10 and s>-46 then open=true break end end end end
            end
            -- through it, not before it: only a fast car breaks it
            if driving and b.list and b.k<.5 and speed>34 then
                local px,pz=b.at.X-X,b.cf.Position.Z local dt_=.1
                local hitX=not b.gate and abs(vz-pz)<abs(b.q.reach)/2+2 and (px-vx)*mx>0 and abs(px-vx)<9+abs(mx)*dt_
                local hitZ=b.gate and abs(vx-L.GATE.x)<L.GATE.w/2+1 and (L.GATE.z-vz)*mz>0 and abs(L.GATE.z-vz)<9+abs(mz)*dt_
                if hitX or hitZ then smash(b) continue end
            end
            if open then b.hold=K.now+(b.gate and 3 or 1.6) end
            local want=(open or (b.hold or 0)>K.now and not (mine and not open)) and 1 or 0
            if want~=b.want then b.want=want sound("rbxasset://sounds/electronicpingshort.wav",b.at,.5,want==1 and 1.2 or .9) end
            local rate=b.gate and .75 or 1.7 local was=b.k
            b.k=want>b.k and min(1,b.k+dt*rate) or max(0,b.k-dt*rate*.8)
            if b.k~=was then pose(b) wall(b,b.k<.55) end
            local color=b.k>.55 and Color3.fromRGB(87,224,138) or b.gate and Color3.fromRGB(255,189,73) or Color3.fromRGB(255,74,51) if b.color~=color then b.color=color b.lamp.Color=color end
            if b.gate then local w=c.gateWall and c.gateWall() if w and w.CanCollide~=(b.k<.4) then w.CanCollide=b.k<.4 end end
        end
        for i=#(K.bits or {}),1,-1 do local q=K.bits[i] q.t+=dt q.v-=V(0,42*dt,0) local p=q.cf.Position+q.v*dt if p.Y<.4 then p=V(p.X,.4,p.Z) q.v=V(q.v.X*.6,abs(q.v.Y)*.25,q.v.Z*.6) q.w*=.6 end q.cf=C(p)*q.cf.Rotation*A(q.w.X*dt,q.w.Y*dt,q.w.Z*dt) q.p.CFrame=q.cf if q.t>9 then q.p.CFrame=C(0,-200,0) table.remove(K.bits,i) end end
    end
    return K
end
return L
