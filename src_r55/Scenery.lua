local World={}
local V,C,A=Vector3.new,CFrame.new,CFrame.Angles
local M=Enum.Material
local neon,steel,cement,stone,grass=M.Neon,M.Metal,M.Concrete,M.Slate,M.Grass
local pi,sin,cos,abs=math.pi,math.sin,math.cos,math.abs
local ink,edge,gold,ice,white,rose=0x233349,0x86929F,0xFFB343,0x5FF0FF,0xFFE9C0,0xFF5257
local function lit(p,color,range,power)
    local l=Instance.new("PointLight")
    l.Color=p.Color
    l.Brightness=power
    l.Range=range
    l.Parent=p
end
function World.build(G,R,folders,progress)
    local random=Random.new(395)
    local function rand(a,b)return random:NextNumber(a,b) end
    local function pick(t)return t[random:NextInteger(1,#t)] end
    local city,coast,alps=folders[1],folders[2],folders[3]
    local blocks={}
    local function cluster(parent,x,z,range)
        local m=G.group(nil,"Detail")
        table.insert(blocks,{model=m,parent=parent,x=x,z=z,d=range*range,active=false})
        return m
    end
    local count=0
    local function yieldStep(n)
        if G.count-count>470 then
            count=G.count
            progress(n)
            task.wait()
        end
    end
    local function block(m,cf,w,h,l,c,mat,refl)
        return G.part(m,cf,V(w,h,l),c,mat,nil,nil,refl)
    end
    local function line(m,a,b,w,c,mat,h)
        return G.line(m,a,b,w,c,mat,h)
    end
    local function panel(m,cf,w,h,text,color,bg)
        local p=block(m,cf,w,h,.49,bg or 0x112A3A)
        G.sign(p,text,color,nil,math.floor(150*w/h))
        block(m,cf*C(0,-h*.5,0),w,.17,.64,color,neon)
    end
    local function pine(m,v,s)
        G.tree(m,C(v),31*s,math.floor(v.X+v.Z),1)
    end
    local function lamp(m,p,q)
        local pole=p*C(q*35,0,0)
        block(m,pole*C(0,10,0),.39,20,.39,ink,steel)
        line(m,pole*V(0,19.5,0),pole*V(-q*6,22,0),.32,edge,steel)
        local bulb=block(m,pole*C(-q*6.32,21.8,0),3.7,.28,1.3,white,neon)
        lit(bulb,white,39,1.15)
    end
    -- Bay and distant skyline. Keep a solid fallback below the animated water.
    for i=-2,2 do
        for j=-2,1 do
            block(coast,C(1040+i*2030,-32,240+j*2030),2031,6,2031,0x27657A,M.SmoothPlastic,.32)
        end
    end
    pcall(function()
        local water=workspace.Terrain
        water.WaterColor=G.color(0x235975)
        water.WaterReflectance=.47
        water.WaterTransparency=.24
        water.WaterWaveSize=.23
        water.WaterWaveSpeed=9
        for i=-1,1 do
            for j=-1,1 do water:FillBlock(C(1536*i,-24,1536*j-340),V(1536,12,1536),M.Water) end
            task.wait()
        end
    end)
    local function peak(x,z,r,h,snow)
        local tip=V(x+rand(-.22,.22)*r,h,z+.19*r)
        local foot,band={},{}
        for j=1,7 do
            local a=j*2*pi/7
            foot[j]=V(x+cos(a)*r,-70,z+sin(a)*r)
            band[j]=foot[j]:Lerp(tip,rand(.61,.86))
        end
        for j=1,7 do
            local k=j%7+1
            local shade=pick({0x465964,0x506671,0x344D56,0x64737D,0x4C6566})
            if snow then
                G.quad(alps,foot[j],foot[k],band[k],band[j],shade,stone,nil,nil,2)
                G.tri(alps,band[j],band[k],tip,0xE2E9EC,M.Snow,nil,nil,2)
            else
                G.tri(alps,foot[j],foot[k],tip,shade,stone,nil,nil,2)
            end
        end
    end
    for j=-3,6 do
        peak(j*910,-4560,rand(790,1210),rand(590,1290),j>0)
        peak(j*950,3940,1100,rand(375,785),false)
        yieldStep(.08)
    end
    for j=-4,3 do
        peak(5690,j*1000,rand(820,1040),rand(850,1380),true)
        peak(-3830,j*1000,1060,rand(362,745),false)
        yieldStep(.12)
    end
    peak(3030,-910,451,1011,true)
    peak(1650,-1570,798,759,false)
    peak(2820,1044,273,531,false)
    -- Harbour city. Four by four driveable blocks separated by five avenues in each direction.
    block(city,C(0,-14.008,960),2004,28,2004,0x394251,M.Asphalt,.1)
    local signs={"MISTRAL","AVENUE 05","HARBOR","AURORA","VELA","ORBIT","SORA","CINEMA","PIER 12"}
    local tones={0x344D66,0x477084,0x23374A,0x375369,0x424F62,0x234156}
    local lampColors={0xFFA959,0x78ECFF,0xFAE0AB,0xFF5863,0xF5F1DD}
    local function tower(m,base,w,d,h,order)
        local facade=pick(tones)
        local sign=pick(lampColors)
        local floorColor=pick({0x84949E,0x546577,0x44576C,0x8B8586})
        local cf=base*C(0,h*.5,0)
        block(city,cf,w,h,d,facade,M.SmoothPlastic,.23)
        block(city,base*C(0,h,0),w+2,3,d+2,ink,cement)
        block(city,base*C(0,h+6,0),w*.61,11,d*.69,floorColor,cement)
        local style=order%4
        if style==1 or style==3 then
            for q=-1,1,2 do
                block(city,cf*C(q*(w*.5-.8),1,0),3.3,h+4,d+1.6,floorColor,steel)
                block(city,cf*C(q*(w*.5+.97),1,d*.46),.41,h+3,.92,sign,neon)
            end
        end
        if style==2 then
            block(city,base*C(0,h+20,0),w*.73,38,d*.72,facade,steel)
            block(city,base*C(0,h+40,0),w*.74,.9,d*.73,ice,neon)
        end
        if h>255 then
            block(city,base*C(0,h+43,0),1.4,87,1.4,edge,steel)
            block(city,base*C(0,h+87,0),2.6,2.4,2.6,rose,neon)
        end
        for j=1,math.floor((h-8)/16) do
            block(m,base*C(0,j*16,0),w+.72,style==1 and 2.26 or 1.16,d+.72,floorColor,cement)
            if (j+order)%3~=0 then
                local side=j%2==0 and 1 or -1
                local p=base*C(w*.17*side,j*16+6,-d*.5-.08)
                block(m,p,w*rand(.10,.51),rand(1.7,3.8),.54,pick({0xA1B3B7,0xEBC992,0x669AAA}),neon)
                block(m,base*C(w*.5+.15,j*16+5,side*d*.218),.56,2,d*.31,0xA39A7B,neon)
            end
        end
        for j=-2,2 do
            block(m,cf*C(w*j/5,0,0),.96,h,d+1.32,ink,steel)
            block(m,cf*C(0,0,d*j/5),w+1.32,h,.83,ink,steel)
        end
        block(m,base*C(0,11,-d*.5),w+6,1.44,12,ink,steel)
        block(m,base*C(0,10.43,-d*.5-5.31),w+6,.31,.83,sign,neon)
        if order%3==1 then panel(m,base*C(0,19,-d*.5-1.11),w*.72,10,pick(signs),sign) end
        if order%4==0 then panel(m,base*C(0,h-11,-d*.5-1.21),w*.81,13,pick(signs),sign) end
    end
    for i=0,3 do for j=0,3 do
        local x,z=i*480-720,j*480+240
        local m=cluster(city,x,z,1250)
        block(city,C(x,-.51,z),408,2.05,408,0x8A8F96,cement)
        block(city,C(x,-17,z),406,33,406,0x38414E,stone)
        local plaza=i==0 and j==2 or i==3 and j==0
        if plaza then
            block(city,C(x,.37,z),382,.79,382,0x4B7B59,grass)
            for k=1,37 do pine(m,V(x+rand(-168,168),0,z+rand(-166,166)),rand(.74,1.71)) end
        else
            local n=0
            for _,a in ipairs({-1,1}) do for _,b in ipairs({-1,1}) do
                local order=i*19+j*4+n
                local h=rand(63,224)+(math.abs(x)<430 and rand(44,194) or 0)
                local width,depth=rand(103,159),rand(97,152)
                local cf=C(x+108*a,0,z+108*b)*A(0,(b==1 and pi or 0)+((n==2 or n==1) and pi*.5 or 0),0)
                tower(m,cf,width,depth,h,order)
                n=n+1
            end end
            for k=1,4 do pine(m,V(x+rand(-13,13),0,z+(k-2.5)*83),1.4) end
        end
        for _,q in ipairs({-1,1}) do
            local signal=C(x+q*194,0,z-194)
            block(m,signal*C(0,6,0),.58,13,.58,ink,steel)
            block(m,signal*C(0,12,0),1.89,5,1.43,ink)
            for k=1,3 do block(m,signal*C(0,9.43+k*1.29,0),1,1,1.56,k==(i%2==1 and 1 or 3) and (k==1 and 0x41FF9B or rose) or 0x222836,k==(i%2==1 and 1 or 3) and neon or steel) end
        end
        yieldStep(.14+(i*4+j)*.016)
    end end
    for j,e in ipairs(R.town) do
        local a=e.a
        local cf=C(a.x,0,a.z)*A(0,-math.atan2(e.dx,-e.dz),0)
        local m=cluster(city,a.x+240*e.dx,a.z+240*e.dz,935)
        for _,q in ipairs({-1,1}) do
            block(m,cf*C(.57*q,.015,-240),.36,.063,408,0xE2A936)
            block(m,cf*C(q*33,.012,-240),.54,.063,399,0xDBDFE4)
            for k=1,10 do block(m,cf*C(q*16,.02,-(20+40*k)),.51,.065,17,0xCCD4D8) end
            for k=1,2 do lamp(m,cf*C(0,0,-(k*148+42*q)),q) end
            for k=1,5 do block(m,cf*C(q*(k*6-3),.038,-41),3.26,.069,8,0xD6DBDF) end
        end
        yieldStep(.40+j*.002)
    end
    -- Protective rails at the quays, interrupted only at actual road exits.
    for _,q in ipairs({-1,1}) do
        for a=-1,1,2 do
            block(city,C(a*516,1,960+q*997),960,2.29,2.3,edge,cement)
            if q==1 then block(city,C(997,1,960+a*516),2.3,2.29,960,edge,cement) end
        end
    end
    block(city,C(-997,1,1015),2,2.26,1958,edge,cement)
    block(city,C(-979,1,-37),39,2.3,2.4,edge,cement)
    for _,q in ipairs({-1,1}) do
        for n=1,10 do
            local x,z=q*997,96+(n-1)*188
            if math.abs(z-960)>67 then
                block(city,C(x,7,z),.94,14,.91,edge,steel)
                block(city,C(x,14,z),1.06,2.6,1.06,gold,neon)
            end
        end
    end
    -- A wheel on the waterfront and a ring of illuminated gondolas.
    local dock=C(-574,92,-97)
    block(city,C(-574,-12,-94),303,23,149,edge,cement)
    for j=1,32 do
        local a,b=j*pi/16,(j+1)*pi/16
        local p,q=dock*V(cos(a)*87,sin(a)*87,0),dock*V(cos(b)*87,sin(b)*87,0)
        line(city,p,q,1.42,ice,neon)
        if j%2==0 then
            line(city,dock.Position,p,.76,edge,steel)
            block(city,C(p),6.5,6.32,6,rose,neon)
        end
    end
    for _,q in ipairs({-1,1}) do line(city,dock*V(q*44,-92,0),dock.Position,4.52,edge,steel) end
    -- Swept highway. Markings, terrain and barriers share the simulation's spline.
    for key,route in ipairs({R.roads[1],R.roads[2]}) do
        local detail
        for j,e in ipairs(route.segs) do
            local a,b=e.a,e.b
            local bridge=key==1 and e.s<2110
            local parent=bridge and coast or alps
            local w=e.w
            local function offset(p,n,y) return V(p.x-p.fz*n,p.y+y,p.z+p.fx*n) end
            local p1,p2=offset(a,0,0),offset(b,0,0)
            local cf=CFrame.lookAt((p1+p2)*.5,p2)
            local bend=math.abs(a.fx*b.fz-b.fx*a.fz)
            local ext=.28+w*bend*1.42
            local len=(p2-p1).Magnitude
            if (j-1)%8==0 or not detail then detail=cluster(parent,a.x,a.z,1330) end
            block(parent,cf*C(0,-1.62,0),w*2+1,3.24,len+ext,0x363E4D,M.Asphalt,.064)
            line(detail,offset(a,0,.065),offset(b,0,.065),.56,0xF8BA51,nil,.066)
            local tunnel=key==1 and j>=244 and j<=253
            for _,q in ipairs({-1,1}) do
                local outside=q*(w-.63)
                local railColor=bridge and 0xB6C7CD or 0x798692
                line(detail,offset(a,q*(w-2.46),.061),offset(b,q*(w-2.46),.061),.46,0xE3E4DF,nil,.079)
                if w>30 then
                    for k=1,math.ceil(len/43) do
                        local v=(k-.5)/math.ceil(len/43)
                        block(detail,cf*C(q*w*.476,.064,len*(v-.5)),.434,.083,math.min(len*.41,17),0xD8DEE8)
                    end
                end
                local ra,rb=offset(a,outside,1.14),offset(b,outside,1.14)
                if j==1 then ra=ra:Lerp(rb,math.min(1,36/e.len)) end
                if j==#route.segs then rb=rb:Lerp(ra,math.min(1,36/e.len)) end
                line(detail,ra,rb,1.04,railColor,steel,2.33)
                if bridge then
                    line(detail,ra+V(0,1.28,0),rb+V(0,1.28,0),.59,ice,neon,.26)
                    lamp(detail,cf,q)
                else
                    block(detail,C(offset(a,outside,2.37)),.554,.627,.849,q>0 and white or rose,neon)
                    if j%6==0 and not tunnel and bend>.09 then
                        local post=C(offset(a,outside,5))*A(0,-math.atan2(e.dx,-e.dz)+(q==1 and pi or 0),0)
                        panel(detail,post,8,4,a.fx*b.fz-b.fx*a.fz>0 and "› › ›" or "‹ ‹ ‹",gold)
                    end
                end
                if tunnel then
                    line(detail,offset(a,q*(w+1.2),11),offset(b,q*(w+1.2),11),4,0x4E5965,cement,26)
                    line(detail,offset(a,q*(w-1.35),5.4),offset(b,q*(w-1.35),5.4),.45,gold,neon,.4)
                end
            end
            if tunnel then
                block(detail,cf*C(0,24,0),2*w+8,4,len+ext+2,0x3D4452,cement)
                local beam=block(detail,cf*C(0,21.94,0),37,.27,1.4,white,neon)
                lit(beam,white,45,2)
            end
            if not bridge then
                local terrain=key==2 and 0x466857 or 0x53604F
                block(parent,cf*C(0,-5,0),2*w+32,8,len+ext+4,terrain,grass)
                local high=math.max(19,a.y+59)
                block(parent,C(cf.Position)*A(0,-math.atan2(e.dx,-e.dz),0)*C(0,-high*.5-6,0),2*w+29,high,len+ext+4,0x47535B,stone)
                if j%2==0 then
                    for _,q in ipairs({-1,1}) do
                        local highSide=(q==1)==(math.floor(e.s/1430)%2==0)
                        local rr=rand(56,99)
                        local ht=highSide and rand(28,114) or rand(7,30)
                        local point=offset(a,q*(w+rr*.74+13),-ht*.73)
                        if j>=4 and j<#route.segs-3 then
                            local yaw=math.atan2(a.fx,-a.fz)
                            local column=math.max(52,a.y+45)
                            block(parent,C(offset(a,q*(w+58),-column*.5-10))*A(0,-yaw,0),114,column,139,0x40534E,stone)
                        end
                        if j>2 and j<#route.segs-3 then
                            G.part(parent,C(point)*A(.21,j,0),V(rr*1.62,ht*2.35,rr*1.62),pick({0x485746,0x435A4A,0x526359,0x566367}),highSide and stone or grass,Enum.PartType.Ball)
                        end
                        if not tunnel and j%4==0 and j>2 then
                            pine(detail,offset(a,q*(w+9),-1.71),rand(.67,1.77))
                            pine(detail,offset(b,q*(w+7),-1.9),rand(.57,1.12))
                        end
                    end
                end
            end
            yieldStep(.49+(key==1 and .365*j/#route.segs or .365+.098*j/#route.segs))
        end
    end
    -- Cable-stayed span. Towers, fan cables, pylons and illuminated crowns.
    for _,z in ipairs({-545,-1565}) do
        for _,q in ipairs({-1,1}) do
            local foot,top=V(q*41,-34,z),V(q*17,184,z)
            line(coast,foot,top,7.53,0xC6CFD0,cement,8.5)
            line(coast,foot+V(0,0,4.41),top+V(0,0,4.41),.76,white,neon)
            block(coast,C(top),7.8,1.78,8.8,rose,neon)
            for _,s in ipairs({-1,1}) do
                for j=1,11 do
                    local p=top:Lerp(foot,j*.0221)
                    local b=V(q*36,1,z+s*(522-j*41))
                    line(coast,p,b,.74,0xCAD3DA,steel)
                    if j%3==1 then line(coast,p+V(0,.61,0),b+V(0,.61,0),.233,ice,neon) end
                end
            end
        end
        block(coast,C(0,83,z),59,8,6,0xB0BEC5,cement)
        block(coast,C(0,147,z),45,4.5,8,edge,steel)
        block(coast,C(0,79,z+3.1),54,.47,.52,ice,neon)
        block(coast,C(0,-6,z),99,11,45,edge,cement)
    end
    for _,z in ipairs({-823,-1883}) do
        for _,q in ipairs({-1,1}) do block(coast,C(q*34.7,15,z),.87,30,.97,ink,steel) end
        block(coast,C(0,29,z),71,1.12,1.54,ink,steel)
        panel(coast,C(16.3,27,z+1)*A(0,pi,0),31,7.59,"↑   COL DE NEIGE    02",white,0x165461)
        panel(coast,C(-16.3,27,z+1)*A(0,pi,0),30,7.59,"↑    NORD     /     M 1",white,0x155063)
    end
    for j=1,8 do
        local ship=C((j%2==0 and -1 or 1)*rand(286,963),-17.5,rand(-1903,-419))*A(0,j,0)
        block(coast,ship,42,12,129,ink,steel)
        block(coast,ship*C(0,9,23),33,9,48,white)
        block(coast,ship*C(0,15,28),30,6,31,edge)
        block(coast,ship*C(0,20,28),26,5,25,ink)
        for k=-2,2 do block(coast,ship*C(k*4.75,20,15),2.86,2.15,1,white,neon) end
        block(coast,ship*C(0,29,25),1.46,16,1.46,edge,steel)
    end
    progress(.99)
    return function(x,z)
        for _,b in ipairs(blocks) do
            local near=(x-b.x)^2+(z-b.z)^2<b.d
            if near~=b.active then
                b.model.Parent=near and b.parent or nil
                b.active=near
            end
        end
    end
end
return World
