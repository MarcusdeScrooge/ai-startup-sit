-- Build the player's car only. Wheels have independent steering and spin pivots.
local Cars={}
local V,C,A=Vector3.new,CFrame.new,CFrame.Angles
local Cabin=require(script.Parent:WaitForChild("Cabin")) -- R55: the interior for the cockpit camera
local abs,sin,cos,pi=math.abs,math.sin,math.cos,math.pi
local M=Enum.Material
local metal,glow,poly=M.Metal,M.Neon,M.SmoothPlastic
local cyl,ball=Enum.PartType.Cylinder,Enum.PartType.Ball
local dark,carbon,trim,steel,rubber,white,red=0x090D14,0x191E26,0x333C48,0x979FA8,0x13161D,0xDEFAFF,0xFF1734
local function wheel(G,s,side,front)
    local m=G.root(nil,front and "Steer" or "Drive")
    local r,k=s.rad,s.rim
    local w=s.name=="NORD" and 1.16 or (front and 1.02 or 1.18)
    local bf=w*.5
    local function disk(x,radius,thick,c,mat,y,z)
        return G.part(m,C(side*x,y or 0,z or 0),V(thick,2*radius,2*radius),c,mat,cyl)
    end
    disk(0,r,w-.209,rubber)
    disk(0,r-.012,w-.118,rubber)
    disk(0,r-.031,w-.057,rubber)
    disk(0,r-.052,w,rubber)
    disk(bf-.01,r-.13,.055,0x22262A)
    disk(bf+.017,r-.15,.025,rubber)
    disk(bf+.026,k+.078,.028,0x292C32)
    disk(bf+.031,k+.063,.027,rubber)
    disk(bf+.037,k+.014,.049,steel,metal)
    disk(bf+.049,k-.039,.026,carbon,metal)
    disk(bf+.068,k*.78,.024,0x686D73,metal)
    disk(bf+.089,k*.47,.019,trim,metal)
    for j=1,14 do
        local ang=j*2*pi/14
        disk(bf+.082,.026,.014,dark,poly,k*.67*sin(ang),k*.67*cos(ang))
    end
    G.part(m,C(side*(bf+.103),.03,k*.62),V(.038,.63,.24),s.name=="VETRA" and 0xD91F18 or s.accent,metal)
    local spokes=G.rims==2 and 7 or G.rims==3 and 12 or s.spokes
    for j=1,spokes do
        local ang=2*pi*j/spokes
        local f=C(side*(bf+.15),0,0)*A(ang,0,0)
        local hue=s.name=="LYNX" and 0xC0C7CA or 0x515966
        if s.name=="NORD" then hue=0x99805F end
        if G.rims==2 then hue=0xAB824B elseif G.rims==3 then hue=0xCAD3DA end
        for _,q in ipairs({-1,1}) do
            G.part(m,f*A(.135*q,0,0)*C(0,.58*k,0),V(.079,.79*k,.079),hue,metal)
        end
        G.part(m,f*C(0,k*.29,0),V(.08,k*.30,.139),hue,metal)
        G.part(m,f*A(.143,0,0)*C(0,.708*k,0),V(.089,.492*k,.021),0xAFBAC1,metal)
        disk(bf+.216,.04,.055,steel,metal,.194*sin(ang),.194*cos(ang))
    end
    disk(bf+.155,.277,.097,trim,metal)
    disk(bf+.222,.128,.045,dark)
    disk(bf+.247,.068,.025,s.accent)
    if s.name=="NORD" then
        for i=1,24 do
            G.part(m,A(i*pi/12,0,0)*C(0,r-.025,0),V(w+.03,.105,.23),rubber)
        end
    else
        for j=-1,1 do disk(j*.22,r+.003,.033,dark) end
        if (G.quality or 3)>=3 then
            for j=1,24 do G.part(m,A(j*pi/12,0,0)*C(0,r-.007,0)*A(0,.18,0),V(w*.72,.024,.044),0x0C1016) end
        end
    end
    return m
end
function Cars.build(G,s,paint,Shell,CoachMesh,showroom)
    local body=G.root(nil,s.name)
    local id=s.name
    local nord,orbit,vetra,lynx=id=="NORD",id=="ORBIT",id=="VETRA",id=="LYNX"
    local rig={body=body,wheels={},glass={},brakes={},lamps={},details={},smoke={},parts={},shed={},gone={},amount=0,
        wantSourceEngine=showroom==true or (G.quality or 3)>=3}
    local color=G.color(paint)
    local shade=color:Lerp(G.color(carbon),.34)
    local hi=color:Lerp(G.color(0xFFFFFF),.14)
    local section=Shell.section
    local holder=body
    local function assembly(key,origin,limit,zone)
        if not key then holder=body return end
        local state=rig.parts[key]
        if not state then
            state={model=G.root(body,key),limit=limit,zone=zone,origin=origin}
            rig.parts[key]=state
        end
        holder=state.model
    end
    local function box(cf,size,c,mat,shape,tr,ref)
        return G.part(holder,cf,size,c,mat,shape,tr,ref)
    end
    local function l(a,b,w,c,mat,h)
        return G.line(holder,a,b,w,c,mat,h)
    end
    local function face(a,b,c,d,co,mat,r)
        G.quad(holder,a,b,c,d,co,mat or poly,nil,r or .09)
    end
    local function stop(p) rig.brakes[#rig.brakes+1]=p return p end
    local profile=s.hull
    local f,t=profile[1][1],profile[#profile][1]
    local sill=s.belly
    local function hull(z) return section(profile,z) end
    local kit=s.asset and G.kit and ((G.kit3 and (G.kit3(s.asset.."_v3") or G.kit3(s.asset.."_t3"))) or G.kit(s.asset.."_skin") or G.kit(s.asset))
    local imported=CoachMesh or kit
    rig.kit=kit
    rig.skin=kit and G.importSkin(rig,s,color,kit) or CoachMesh and CoachMesh(G,rig,s,color,assembly) or Shell.build(G,rig,s,color)
    for _,q in ipairs({-1,1}) do
        for _,z in ipairs({-s.axle,s.axle}) do
            local r=kit and G.kitWheel(kit,s,q,z) or wheel(G,s,q,z<0)
            local corner=(z<0 and "F" or "R")..(q>0 and "R" or "L")
            local hardware=rig.skin.calipers and rig.skin.calipers[corner]
            local calipers
            if hardware then
                local inv=C(q*s.track,s.rad,z):Inverse()
                calipers={}
                for _,k in ipairs(hardware) do calipers[#calipers+1]={part=k.part,rec=k,rel=inv*k.cf} end
            end
            local twin=kit and z>0 and kit.meta and kit.meta.twin or nil -- R101: a third axle rolls with the last one
            table.insert(rig.wheels,{model=r,side=q,z=z,calipers=calipers,twin=twin and G.kitWheel(kit,s,q,z),step=twin})
            if not kit then
            box(C(q*(s.track-.58),s.rad,z),V(.23,2*s.rad+.16,2*s.rad+.16),dark,poly,cyl)
            box(C(q*(s.track-.386),s.rad,z),V(.23,1.34,1.34),trim,metal,cyl)
            box(C(q*(s.track-.211),s.rad,z),V(.21,.59,.59),steel,metal,cyl)
            for i=0,4 do
                local angle=2*math.pi*i/5
                box(C(q*(s.track-.08),s.rad+.19*cos(angle),z+.19*sin(angle)),V(.145,.08,.08),carbon,metal,cyl)
            end
            end
        end
    end
    for i=-4,4 do box(C(0,sill,i*1.65),V(3.93,.127,1.692),dark) end
    box(C(0,(sill+1.6)/2,0),V(3.84,1.66-sill,5.75),carbon)
    for _,z in ipairs({-s.axle,s.axle}) do
        box(C(0,s.rad,z),V(5,.41,.41),trim,metal,cyl)
    end
    for _,q in ipairs({-1,1}) do
        if not imported then
        -- Door shut lines, sill insert, side intakes and mirrors.
        local x=q*(nord and 3.53 or orbit and 3.32 or 3.49)
        local zh=s.seat+1.12
        local y0=nord and 3.24 or 2.43
        local low=sill+.25
        l(V(x,y0+.11,zh+.45),V(x,low+.09,zh),.035,carbon)
        l(V(x,low,zh),V(x,low,-2.16),.042,carbon)
        box(C(x+q*.029,y0-.12,zh-.17),V(.11,.097,.57),lynx and steel or carbon,metal)
        box(C(x,sill+.04,0),V(.32,.23,5.89),carbon)
        box(C(x+q*.13,sill+.098,0),V(.078,.06,5.81),hi)
        local zm=vetra and -2.13 or nord and -2.28 or -1.7
        local ym=nord and 4.47 or 3.25
        assembly(q<0 and "PortMirror" or "StarboardMirror",V(x*1.16,ym,zm),.32,q<0 and 3 or 4)
        l(V(x*.89,ym-.29,zm),V(x*1.14,ym,zm),.13,carbon)
        box(C(x*1.16,ym+.05,zm)*A(0,q*.18,0),V(.85,.419,.51),color,poly,ball,nil,.145)
        box(C(x*1.16,ym+.054,zm+.167),V(.624,.302,.129),trim,metal,ball,nil,.4)
        box(C(x*1.16,ym+.041,zm-.229),V(.54,.048,.041),0xFFAD44,glow)
        assembly()
        -- A continuous shoulder crease and door reveal follow the shell, not a flat box.
        local old,lower
        for j=0,8 do
            local z=-2.79+.688*j
            local w,_,b=hull(z)
            local p=V(q*(w+.014),b-.194,z)
            local k=V(q*(w+.019),b-.223,z)
            if old then
                l(old,p,.028,hi)
                l(lower,k,.017,shade)
            end
            old,lower=p,k
        end
        if vetra then
            local a,b,c,d=V(q*3.53,.81,.74),V(q*3.82,1.04,2.81),V(q*3.74,2.41,2.83),V(q*3.55,2.31,1.39)
            face(a,b,c,d,dark)
            l(a,d,.108,shade)
            l(d,c,.083,hi)
            for i=1,4 do l(a:Lerp(d,i/5),b:Lerp(c,i/5),.059,trim) end
        elseif lynx or orbit then
            for i=1,3 do l(V(x+q*.055,1.3,-2.87+i*.24),V(x+q*.042,2.14,-2.47+i*.24),.108,carbon) end
        else
            box(C(x*1.056,.78,0),V(.68,.16,5.82),trim,metal)
            box(C(x,3.16,3.03),V(.14,.11,.52),carbon)
            l(V(x,1.34,.27),V(x,3.92,.27),.052,carbon)
            l(V(x*.9,3.86,.27),V(q*2.934,6.34,.27),.204,carbon)
            l(V(x*.9,3.86,3.92),V(q*2.934,6.34,3.92),.204,carbon)
        end
    end
    end
    -- Interior including seats, contrast bolsters, console, instrument binnacle and wheel: only for the procedural body.
    -- R55: an imported body never gets this stand-in (its wheel stood next to the real one).
    local sy=s.eye-1.6
    local dashZ=s.seat-2.27
    rig.steerCF=C(-1.22,s.eye-.739,s.seat-1.16)*A(-.29,0,0)
    if not kit then
    box(C(0,s.eye-.95,dashZ),V(5.54,.55,.88),dark)
    box(C(0,s.eye-.8,dashZ+.45),V(5.16,.038,.053),s.accent,glow)
    box(C(-1.22,s.eye-.72,dashZ+.48),V(1.71,.56,.11),carbon)
    rig.dash=G.sign(box(C(-1.22,s.eye-.713,dashZ+.543),V(1.49,.403,.055),dark),"000   N",white,Enum.NormalId.Back,485)
    box(C(0,sy+.15,s.seat),V(.77,.55,2.8),carbon)
    for _,q in ipairs({-1,1}) do
        box(C(q*1.23,sy+.52,s.seat+.58)*A(-.18,0,0),V(1.69,1.87,.39),carbon)
        box(C(q*1.23,sy+1.53,s.seat+.71),V(.92,.66,.36),dark)
        for _,r in ipairs({-1,1}) do
            box(C(q*1.23+r*.68,sy+.52,s.seat+.39)*A(-.18,0,0),V(.165,1.52,.29),shade)
        end
    end
    for _,q in ipairs({-1,1}) do
        local ventX=q*2.345
        box(C(ventX,s.eye-.89,dashZ+.453),V(.622,.27,.078),trim,metal)
        for j=1,3 do box(C(ventX,s.eye-1.026+j*.066,dashZ+.504),V(.544,.027,.049),dark) end
        box(C(q*2.831,sy+.84,s.seat+.17),V(.183,.88,2.733),carbon)
        box(C(q*2.716,sy+1.12,s.seat+.17),V(.026,.028,2.513),s.accent)
        box(C(q*2.689,sy+.93,s.seat-.33),V(.118,.089,.415),steel,metal)
    end
    box(C(.154,s.eye-.735,dashZ+.52)*A(-.134,0,0),V(.973,.515,.12),dark)
    G.sign(box(C(.154,s.eye-.726,dashZ+.602),V(.86,.382,.036),0x142232),"NY   /   "..s.series,0x9DEADB,Enum.NormalId.Back,396)
    for i=-1,1 do box(C(.16+i*.33,s.eye-1.162,dashZ+.546)*A(0,pi*.5,0),V(.19,.178,.178),steel,metal,cyl) end
    local steering=G.root(nil,"Steering")
    rig.steer=steering
    for j=1,36 do
        local a,b=j*pi/18,(j+1)*pi/18
        G.line(steering,V(.62*sin(a),.62*cos(a),0),V(.62*sin(b),.62*cos(b),0),.105,(j==35 or j==36) and s.accent or dark)
    end
    for j=1,3 do
        G.part(steering,A(0,0,({0,pi,-pi*.5})[j])*C(.31,0,0),V(.57,.093,.069),trim,metal)
    end
    G.part(steering,C(),V(.43,.378,.21),carbon,poly,ball)
    end
    if imported then
        -- Core is independent of painted panels and never inherits their fold.
        local core=G.group(body,"Tub")
        rig.core={}
        local function corePart(x,y,z,w,h,d,c,mat,angle)
            local cf=C(x,y,z)*(angle or C())
            local part=G.part(core,cf,V(w,h,d),c,mat or metal)
            if z< -4 then table.insert(rig.core,{obj=part,cf=cf}) end
            return part
        end
        if (G.quality or 3)>=3 then
            local motorZ=(vetra or orbit) and 4.77 or -4.92
            corePart(0,1.34,motorZ,2.38,1.27,2.98,trim)
            for _,side in ipairs({-1,1}) do
                corePart(side*.83,2.03,motorZ,.81,.41,2.63,s.accent,metal,A(0,0,-side*.37))
                for i=1,(vetra and 5 or lynx and 4 or 3) do
                    local z=motorZ-1.42+i*.48
                    G.line(core,V(side*1.03,1.89,z),V(side*1.6,.96,z+.24),.186,steel,metal)
                end
            end
            for j=1,3 do corePart(-2.01+.41*j,sy-.2,dashZ+.54,.31,.52,.11,steel,metal,A(.28,0,0)) end
            corePart(0,s.eye+.22,-1.13,1.02,.29,.12,trim)
            corePart(0,s.eye+.22,-1.055,.94,.228,.045,0xADBCCA,metal)
        end
        corePart(0,.465,0,4.91,.132,12.41,carbon)
        -- Finned cooling pack and reinforcement crush in successive bays.
        for section=-4,4 do
            local x=section*.466
            corePart(x,1.31,-6.96,.47,1.31,.27,0x15191D)
            for j=0,8 do corePart(x,.762+j*.137,-7.112,.463,.042,.039,j%3==0 and 0x798187 or 0x464E55) end
            corePart(x-.199,1.31,-7.139,.035,1.19,.041,trim)
            corePart(x,.761,-7.24,.479,.18,.27,trim)
            corePart(x,1.92,-7.2,.476,.12,.19,steel)
        end
        for _,q in ipairs({-1,1}) do
            for n=0,6 do
                local z=-3.51-n*.573
                corePart(q*1.96,.97,z,.31,.32,.605,steel)
                corePart(q*1.96,.97,z-.232,.34,.35,.061,trim)
            end
            corePart(q*2.03,1.32,-7.13,.14,1.37,.19,steel)
            corePart(q*2.51,1.31,-6.47,.72,1.24,1.27,carbon)
            corePart(q*1.38,1.37,-5.55,.59,.63,1.82,trim)
            corePart(q*1.19,1.57,-5.63,.37,.31,1.74,0x818991)
            G.line(core,V(q*1.97,1.96,-6.9),V(q*2.65,2.38,-4.63),.14,steel,metal)
            G.line(core,V(q*1.96,1.43,-4.62),V(q*3.06,1.01,-4.62),.135,trim,metal)
            corePart(q*1.23,1.54,.8,1.81,.38,1.93,carbon,poly)
            for i=-1,1 do corePart(q*1.23+i*.32,1.752,.87,.265,.071,1.6,trim,poly) end
            corePart(q*2.67,1.54,0,.19,1.73,5.43,carbon)
            if (G.quality or 3)>=3 then
                for i=0,8 do corePart(q*2.21,1.45,-4.62,.45,.048,.45,steel,metal,A(i*.65,0,0)).CFrame=C(q*2.24,1.1+i*.092,-4.61)*A(0,i*.51,0) end
            end
        end
        for i=-3,3 do corePart(i*.49,.372,1.1,.084,.093,9.54,trim) end
        corePart(0,1.04,6.51,4.86,1.25,1.61,carbon)
        for j=-4,4 do corePart(j*.46,1.95,6.29,.19,.32,1.45,trim) end
        for _,q in ipairs({-1,1}) do
            assembly(q<0 and "PortMirror" or "StarboardMirror")
            box(C(q*4.04,3.29,-2.13)*A(0,q*.18,0),V(.85,.397,.51),carbon,poly,ball,nil,.17)
            box(C(q*4.04,3.29,-1.96),V(.64,.281,.12),trim,metal,ball,nil,.41)
            assembly(q<0 and "HeadlampL" or "HeadlampR")
            local l=Instance.new("SpotLight")
            l.Angle=71 l.Range=78 l.Brightness=2.8 l.Face=Enum.NormalId.Front l.Shadows=(G.quality or 2)>=3
            l.Parent=box(C(q*2.2,1.96,-8.53)*A(-.13,-.08*q,0),V(.1,.1,.1),dark,nil,nil,1)
            table.insert(rig.lamps,l)
        end
        assembly("RearApron")
        G.sign(box(C(0,1.427+(nord and .32 or orbit and .14 or lynx and .22 or 0),8.22*s.axle/4.62),V(1.427,.473,.093),0xF4F3EC),s.series,0x13141B,Enum.NormalId.Back,413)
        assembly()
    else
    -- Nose, lamps and grille.
    -- Impact absorbers are visible when the bumper cover tears free.
    for _,z in ipairs({f,t}) do
        local w,h=hull(z)
        local d=z<0 and -1 or 1
        local mid=V(0,sill+.416,z)
        for i=-4,4 do
            box(C(i*w*.19,sill+.54,z-d*.38),V(w*.193,.68,.39),carbon,metal)
            box(C(i*w*.18,sill+.51,z-d*.122),V(w*.183,.281,.11),steel,metal)
        end
        for j=-2,2 do
            box(C(j*w*.342,sill+.503,z-d*.042),V(.156,.322,.082),trim,metal)
        end
        assembly(d<0 and "Splitter" or "Diffuser",mid,.355,d<0 and 7 or 8)
        local prev
        for i=-7,7 do
            local u=i/7
            local p=V(w*1.01*u,sill+.012+.063*u^4,z+d*(.263-.537*u^4))
            if prev then
                l(prev,p,.215,carbon,poly,.204)
                local a,b=prev+V(0,.153,0),p+V(0,.153,0)
                l(a,b,.178,color,poly,.104)
                l(a+V(0,.069,0),b+V(0,.069,0),.02,hi)
            end
            prev=p
        end
        assembly()
    end
    assembly("FrontApron",V(0,sill+.75,f),.48,7)
    local grilleH=nord and 1.55 or lynx and 1.08 or orbit and .77 or .591
    local grilleY=nord and 2.53 or lynx and 1.39 or orbit and 1.24 or 1.016
    local grilleW=lynx and 4.12 or nord and 3.85 or orbit and 3.17 or 2.52
    box(C(0,grilleY,f-.047),V(grilleW,grilleH,.111),dark)
    for i=-6,6 do
        box(C(i*grilleW/14,grilleY,f-.112),V(nord and .11 or .036,grilleH*.86,.043),trim,metal)
    end
    for i=1,3 do box(C(0,grilleY+grilleH*(i/4-.5),f-.117),V(grilleW,.028,.025),trim) end
    if orbit then
        box(C(0,2.04,f-.05),V(2.44,.45,.124),dark)
        box(C(0,1.22,f-.117),V(2.55,.59,.076),steel,metal)
        for j=1,6 do box(C(0,.939+j*.078,f-.167),V(2.46,.027,.035),trim) end
    end
    assembly()
    for _,q in ipairs({-1,1}) do
        local function round(x,y,z,r,depth,co,mat)
            return box(C(q*x,y,z)*A(0,pi*.5,0),V(depth,r*2,r*2),co,mat,cyl)
        end
        assembly(q<0 and "HeadlampL" or "HeadlampR",V(q*2.49,grilleY+.66,f+.39),.46,q<0 and 1 or 2)
        if nord then
            round(2.42,2.72,f-.14,.54,.24,carbon)
            round(2.42,2.72,f-.264,.42,.045,white,glow)
            round(2.42,2.72,f-.302,.325,.061,trim)
            round(2.42,2.72,f-.345,.214,.042,white,glow)
            box(C(q*2.13,1.58,f-.24),V(1.45,.29,.47),carbon)
            box(C(q*2.14,1.57,f-.49),V(.92,.14,.064),white,glow)
        elseif orbit then
            box(C(q*2.12,2.051,f-.081),V(1.76,.49,.18),carbon)
            for j=0,1 do
                round(1.64+.53*j,2.07,f-.178,.197,.07,steel,metal)
                round(1.64+.53*j,2.07,f-.223,.129,.05,white,glow)
            end
            box(C(q*2.79,2.039,f-.203),V(.27,.387,.076),0xFFA531,glow)
            box(C(q*2.39,1.24,f-.092),V(.86,.61,.163),dark)
        else
            local a,b,c,d
            if vetra then
                a,b,c,d=V(q*1.65,1.65,-8.41),V(q*2.75,1.777,-8.26),V(q*3.42,2.449,-6.82),V(q*2.97,2.34,-6.98)
            else
                a,b,c,d=V(q*1.74,2.113,-8.93),V(q*2.666,2.16,-8.78),V(q*3.39,2.62,-7.54),V(q*2.74,2.58,-7.59)
            end
            local lift=V(0,.122,-.056)
            a,b,c,d=a+lift,b+lift,c+lift,d+lift
            face(a,b,c,d,dark,poly,.2)
            l(c,d,.052,trim,metal)
            l(b:Lerp(c,.61)+V(q*.014,0,0),c,.039,0xF79031,glow)
            l(a,b,.085,white,glow)
            l(b,c,.079,white,glow)
            for j=1,3 do
                local mix=j*.20
                l(a:Lerp(d,mix)+V(0,.035,0),b:Lerp(c,mix)+V(0,.035,0),.085,white,glow)
            end
            local x=vetra and 1.949 or 2.783
            box(C(q*x,grilleY+.05,f+(vetra and -.069 or .39))*A(0,-q*.23,0),V(1.03,grilleH+.09,.145),dark)
            for j=-1,1 do
                box(C(q*x,grilleY+.05+j*.153,f+(vetra and -.163 or .296))*A(0,-q*.23,0),V(.91,.047,.125),trim,metal)
            end
        end
        local light=Instance.new("SpotLight")
        light.Angle=76
        light.Range=78
        light.Brightness=2.8
        light.Shadows=(G.quality or 2)>=3
        light.Face=Enum.NormalId.Front
        light.Color=G.color(0xD5EDFF)
        light.Parent=box(C(q*2,grilleY+.68,f-.27)*A(-.127,-.088*q,0),V(.12,.12,.12),dark,nil,nil,1)
        table.insert(rig.lamps,light)
        assembly()
        -- Hood relief and recessed louvres.
        for j=2,4 do
            local a,b=profile[j],profile[j+1]
            local function point(p)
                return V(q*(p[2]*.49),p[3]*.75+p[4]*.25+.048,p[1])
            end
            l(point(a),point(b),.045,shade)
        end
        if not nord then
            for j=1,5 do
                local z=-5.93+j*.217
                local w,h,b=hull(z)
                box(C(q*(vetra and 1.17 or 1.79),h*.69+b*.31+.067,z)*A(-.119,q*.139,0),V(.721,.068,.112),carbon)
            end
        end
        -- Rear signature, brake segments and indicator lenses.
        -- Sculpted satin-black tail panel and lensed LED light clusters.
        assembly(q<0 and "TailL" or "TailR",V(q*2.33,2.22,t),.49,q<0 and 5 or 6)
        if orbit then
            for j=1,2 do
                local x=1.48+(j-1)*.988
                round(x,2.22,t+.069,.49,.144,dark)
                stop(round(x,2.22,t+.158,.397,.065,red,glow))
                round(x,2.22,t+.206,.27,.054,0x6E1120)
                round(x,2.22,t+.247,.143,.029,0xFF704B,glow)
            end
        elseif nord then
            box(C(q*2.739,2.765,t+.098),V(.634,1.66,.196),dark)
            for j=1,4 do stop(box(C(q*2.74,1.98+j*.292,t+.216),V(.49,.189,.067),j==2 and white or red,glow)) end
        else
            local y=vetra and 2.331 or 2.478
            local a,b,c=V(q*.076,y,t+.098),V(q*2.64,y+.082,t+.098),V(q*3.516,y+.266,t-.37)
            l(a,b,.19,dark,poly,.476)
            l(b,c,.185,dark,poly,.476)
            stop(l(a+V(0,.045,.112),b+V(0,.045,.112),.104,red,glow))
            stop(l(b+V(0,.045,.112),c+V(0,.045,.112),.106,red,glow))
            for j=1,8 do
                local p=b:Lerp(a,j*.081)+V(0,-.045,.111)
                stop(l(p,p+V(q*(lynx and -.05 or .173),-.175,0),.07,red,glow))
            end
            box(C(q*2.049,1.67,t+.073),V(1.817,.536,.139),dark)
            for j=-1,1 do box(C(q*2.049,1.67+j*.136,t+.143),V(1.725,.038,.052),trim) end
        end
        assembly()
        assembly("RearApron",V(0,sill+.7,t),.45,8)
        local pipes=(vetra or lynx) and 2 or 1
        for j=1,pipes do
            local x=(vetra and 1.821 or 2.05)+(j-1)*.568
            local y=sill+.411
            round(x,y,t+.095,.292,.438,steel,metal)
            round(x,y,t+.328,.222,.037,dark)
        end
        box(C(q*2.59,sill+.132,t+.162),V(.542,.078,.093),red,glow)
        assembly("Diffuser")
        for i=1,4 do box(C(q*i*.387,sill+.018,t-.44)*A(.17,0,0),V(.086,.435,1.457),carbon) end
    end
    assembly()
    box(C(0,grilleY+.061,f-.18)*A(0,0,pi/4),V(.244,.244,.079),steel,metal)
    if nord then
        assembly("Carrier",V(.36,3.414,t+.5),.64,8)
        local function spare(r,z,w,c,mat)
            box(C(.36,3.414,t+z)*A(0,pi/2,0),V(w,r*2,r*2),c,mat,cyl)
        end
        spare(1.38,.56,1.11,rubber)
        spare(.95,1.127,.059,trim,metal)
        spare(.79,1.165,.046,dark)
        for j=1,28 do
            local cf=C(.36,3.414,t+.56)*A(0,0,2*pi*j/28)
            box(cf*C(0,1.36,0),V(.174,.132,1.135),carbon)
        end
        for j=1,6 do
            local cf=C(.36,3.414,t+1.238)*A(0,0,j*pi/3)
            box(cf*C(0,.492,0),V(.202,.863,.097),0x99805F,metal)
            box(cf*C(0,.207,.074),V(.076,.076,.065),steel,metal,ball)
        end
        spare(.164,1.29,.129,dark)
        box(C(-1.926,3.19,t+.124),V(.765,.135,.232),steel,metal)
    end
    assembly("RearApron")
    if vetra then
        box(C(0,1.58,t+.07),V(2.44,.81,.12),carbon)
        box(C(0,1.963,t+.137),V(2.19,.041,.092),steel,metal)
        for _,q in ipairs({1,-1}) do
            box(C(q*.68,1.892,t+.143),V(.31,.035,.071),white,glow)
        end
    end
    local plate=box(C(nord and -1.279 or 0,1.56+(nord and .185 or 0),t+.138),V(1.993,.516,.166),0xE2E5E1)
    G.sign(plate,"NY   •   "..s.series,0x121B27,Enum.NormalId.Back,532)
    assembly()
    stop(box(C(0,profile[#profile][3]-.081,t+.068),V(1.9,.063,.071),red,glow))
    if orbit or vetra then
        assembly("Aerofoil",V(0,3.63,t-.43),.39,8)
        for _,q in ipairs({-1,1}) do
            local ht=orbit and 4.02 or 3.293
            l(V(q*2.06,2.976,6.99),V(q*2.06,ht,7.655),.156,carbon,poly,.217)
            box(C(q*3.414,ht+.091,7.697)*A(-.139,0,0),V(.09,orbit and .577 or .262,1.01),orbit and color or carbon)
            box(C(q*1.723,ht,7.721)*A(-.143,0,0),V(3.464,.122,.787),carbon)
            box(C(q*1.723,ht+.077,8.084),V(3.473,.049,.097),color)
        end
    elseif nord then
        for _,q in ipairs({-1,1}) do
            box(C(q*2.47,6.583,2.87),V(.167,.207,6.81),carbon)
            for j=1,4 do box(C(q*2.47,6.482,j*2-2.1),V(.324,.302,.307),trim) end
        end
        for j=1,4 do box(C(0,6.69,j*1.72-1.95),V(5.23,.134,.137),trim) end
        box(C(0,6.629,-.624),V(4.88,.41,.338),dark)
        for j=-7,7 do box(C(j*.298,6.65,-.821),V(.23,.222,.067),white,glow) end
        for j=1,3 do box(C(0,6.906,1.14+j*1.058),V(4.26,.479,.913),carbon) end
    else
        box(C(0,3.012,7.692)*A(-.18,0,0),V(6.492,.137,.461),color)
    end
    assembly()
    if vetra then
        for j=1,6 do
            box(C(0,3.21-(j-1)*.036,5.184+(j-1)*.349)*A(.14,0,0),V(3.079,.089,.242),carbon)
        end
    end
    end
    if kit then
        -- Imported bodies bring their own mirrors, grilles, plates and wings; keep only the procedural lights.
        for _,state in pairs(rig.parts) do
            for _,p in ipairs(state.model:GetDescendants()) do
                if p:IsA("BasePart") and p~=state.model.PrimaryPart then
                    if p:FindFirstChildWhichIsA("Light") then p.Transparency=1 else p:Destroy() end
                end
            end
        end
        rig.parts={}
        -- Beams come out of the real headlamps (and are not blocked by the body around them).
        if kit.v3 and rig.skin and rig.skin.headPos then
            for _,l in ipairs(rig.lamps) do
                local holder=l.Parent
                if holder and holder:IsA("BasePart") then
                    local side=body.PrimaryPart.CFrame:PointToObjectSpace(holder.CFrame.Position).X<0 and "L" or "R"
                    local at=rig.skin.headPos[side] or Vector3.new((side=="L" and -1 or 1)*kit.meta.dims.width*.33,kit.meta.dims.height*.4,kit.meta.dims.front+.4)
                    G.lampLight.aim(G,holder,body.PrimaryPart,at,kit.meta.dims.front) -- module Lamps
                end
            end
        end
        local keep={}
        for _,p in ipairs(rig.brakes) do
            if p:IsA("MeshPart") or (rig.kitParts and rig.kitParts[p]) then table.insert(keep,p) else p:Destroy() end
        end
        rig.brakes=keep
        -- Chassis and cabin stand-ins: hidden where the imported body has its own interior or where they would show below the sills.
        -- every v3 body brings its own cabin (a real interior or a dark tinted shell): the boxy stand-in would show
        -- through the glass or clash with the real seats, so it goes; its wheel stays only where the body has none
        local cabin=kit.v3==true
        for _,e in ipairs(kit.body) do if e.cat=="I" then cabin=true break end end
        for _,p in ipairs(body:GetDescendants()) do
            if p:IsA("BasePart") and not p:IsA("MeshPart") and not (rig.kitParts and rig.kitParts[p]) and p~=body.PrimaryPart and p~=rig.dash and not p:FindFirstChildWhichIsA("Light") then
                local at=p.CFrame.Position
                if cabin or at.Y<s.belly+.6 or math.abs(at.X)>2.6 then
                    p.Transparency=1 p.CastShadow=false
                    -- their signs (dash read-out, model badge) would float inside the real cabin
                    for _,g in ipairs(p:GetChildren()) do if g:IsA("SurfaceGui") then g.Enabled=false end end
                end
            end
        end
rig.sourcePanel=Cabin.sourcePanel(G,rig,s)
if not rig.sourcePanel then rig.cabin=Cabin.new(G,rig,s,color)end
        if rig.cabin then
            -- the airbag comes out of the wheel the driver sees
            local c=rig.cabin
            rig.steerCF=CFrame.lookAt(c.hub,c.hub-c.axis)
            body.Destroying:Connect(function() c:release() end)
        end
        -- R45: the real steering wheel turns about its own column, gloved hands on the rim (seen from the cockpit)
        local st=kit.meta and kit.meta.steer
        if st and rig.skin and rig.skin.helm then
            local c,n=V(st.c[1],st.c[2],st.c[3]),V(st.n[1],st.n[2],st.n[3]).Unit
            local up=(V(0,1,0)-n*n.Y).Unit
            local right=up:Cross(n).Unit
            rig.helm={c=c,n=n,parts=rig.skin.helm,hands={}}
            for _,q in ipairs({-1,1}) do
                local a=q*.98
                local grip=c+(up*math.cos(a)+right*math.sin(a))*st.r
                local elbow=grip+n*1.35-up*.62+right*q*.42
                local hand=Instance.new("Part")
                hand.Name="Glove" hand.Anchored=true hand.CanCollide=false hand.CanQuery=false hand.CanTouch=false hand.CastShadow=false
                hand.Size=V(.34,.3,.4) hand.Material=Enum.Material.Fabric hand.Color=G.color(0x26272B) hand.Transparency=1
                local mesh=Instance.new("SpecialMesh") mesh.MeshType=Enum.MeshType.Sphere mesh.Parent=hand
                hand.Parent=body
                local arm=Instance.new("Part")
                arm.Name="Sleeve" arm.Anchored=true arm.CanCollide=false arm.CanQuery=false arm.CanTouch=false arm.CastShadow=false
                arm.Shape=Enum.PartType.Cylinder arm.Size=V((elbow-grip).Magnitude,.3,.3) arm.Material=Enum.Material.Fabric
                arm.Color=G.color(0x1E2633) arm.Transparency=1 arm.Parent=body
                table.insert(rig.helm.hands,{hand=hand,arm=arm,grip=grip,elbow=elbow})
            end
        end
    end
    -- Contact shadows stay on the road even during body roll.
    local shadow=G.root(nil,"Contact")
    rig.shadow=shadow
    -- R55: real shadows do this work from medium quality on. On low quality one soft picture (G.BLOB, a black square whose
    -- alpha fades to the edge) lies under the car; without the picture nothing is drawn, never stepped plates.
    local blob
    if G.BLOB and G.BLOB~="" then
        local d=kit and kit.meta and kit.meta.dims
        local w,len,mid=d and d.width*1.16 or 7.6,d and (d.rear-d.front)*1.1 or 17.6,d and (d.rear+d.front)/2 or 0
        local p=G.part(shadow,C(0,.05,mid),V(w,.02,len),0x000000,poly,nil,1)
        p.CastShadow=false
        blob=Instance.new("Decal") blob.Name="Blob" blob.Face=Enum.NormalId.Top blob.Texture=G.BLOB blob.Transparency=1 blob.Parent=p
    end
    local function shade()
        if not blob then return end
        local on=(G.quality or 2)<=1
        if on~=rig.blobOn then rig.blobOn=on blob.Transparency=on and .3 or 1 end
    end
    shade()
    -- Snapshot local poses for mechanical components outside the curved skin.
    local function remember(group,name)
        for _,p in ipairs(group:GetChildren()) do
            if p:IsA("BasePart") and p~=group.PrimaryPart and not (rig.kitParts and rig.kitParts[p]) and not (kit and p.Transparency>=1) then
                table.insert(rig.details,{part=p,cf=p.CFrame,size=p.Size,key=name})
            end
        end
    end
    remember(body,"Fixed")
    for name,p in pairs(rig.parts) do remember(p.model,name) end
    function rig:place(parent)
        self.body.Parent=parent
        self.shadow.Parent=parent
        if self.steer then self.steer.Parent=parent end
        for _,r in ipairs(self.wheels) do r.model.Parent=parent if r.twin then r.twin.Parent=parent end end
    end
    function rig:pose(cf,pitch,roll,steer,spin,bob)
        local v=self.state
        local air=self.air -- R57: active suspension: height, pitch, roll of the body, the wheels off the ground
        local frame=cf*C(0,bob+(self.low or 0)+(air and air[1] or 0),0)*A(pitch+(air and air[2] or 0),0,roll+(air and air[3] or 0))
        local up=(air and air[4] or 0)+(self.grow or 0) -- R148: bigger wheels stand higher
        local flat=self.ballistic
        if flat and flat.count>0 then
            local lean=flat.bias*.75
            local nose=(flat.wheel[1] and 1 or 0)+(flat.wheel[3] and 1 or 0)
            frame=frame*C(0,-.055*flat.count,0)*A(.009*(flat.count-2*nose),0,lean)
        end
        local lost=self.lost
        if lost then frame=frame*C(0,-lost[1],0)*A(lost[2],0,lost[3]) end
        if v then
            local c=v.corners
            local drop=v.limp>0 and .185*math.min(2,v.limp) or 0
            local sag=(c[2]+c[4]-c[1]-c[3])*.028
            local lean=(c[1]+c[2]-c[3]-c[4])*.049
            frame=frame*C(0,-drop,0)*A(sag,0,lean)
        end
        -- whole and rolling: moved in one go; dented, or standing with a door open: part by part
        if self.fast and G.glide then G.glide(self.body,frame,true) else if G.glideForget then G.glideForget(self.body) end self.body:PivotTo(frame) end
        self.shadow:PivotTo(cf)
        shade()
        if self.steer then self.steer:PivotTo(frame*self.steerCF*A(0,0,-steer*3.17)) end
        if self.cabin then self.cabin:pose(frame,steer) end
        local h=self.helm
        if h then
            local P=C(h.c)
            local turn=P*CFrame.fromAxisAngle(h.n,-steer*3.17)*P:Inverse()
            for _,k in ipairs(h.parts) do if k.part.Parent then k.part.CFrame=frame*turn*k.cf end end
            if self.cabinView then
                for _,g in ipairs(h.hands) do
                    local grip=frame*(turn*g.grip)
                    local elbow=frame*g.elbow
                    g.hand.CFrame=CFrame.lookAt(grip,elbow)
                    g.arm.CFrame=CFrame.lookAt((grip+elbow)/2,elbow)*A(0,pi/2,0)
                end
            end
        end
        for i,r in ipairs(self.wheels) do
            if r.twin then r.twin:PivotTo(cf*C(s.track*r.side,s.rad+up+(self.ride and self.ride[i] or 0),r.z+r.step)*A(-spin,0,0)) end
            if not self.gone[i] then
                local d=v and v.corners[i] or 0
                local bent=d*d
                local toe=r.side*bent*.464+(r.z<0 and -steer or 0)
                local push=r.push -- R69: the arch moved with the crushed body, the hub goes with it
                local z=r.z+(push and push.Z or (r.z<0 and 1 or -1)*bent*.774)
                local punctured=flat and flat.wheel[i]
                local shimmy=bent*.094*sin(spin)+(punctured and .046*sin(spin*1.04) or 0)
                local upright=cf*C(push and s.track*r.side+push.X or (s.track-bent*.315)*r.side,s.rad+up-(punctured and .2 or 0)+(self.ride and self.ride[i] or 0),z)*A(0,toe,r.side*bent*.48+shimmy)
                r.model:PivotTo(upright*A(-spin,0,0))
                -- Same steering, camber and suspension as its wheel, without the rotor's rolling rotation.
                if r.calipers then for _,k in ipairs(r.calipers) do
                    if k.part.Parent then k.part.CFrame=upright*k.rel end
                end end
            end
        end
        return frame
    end
    function rig:camera(inside)
        self.skin:camera(inside)
        local own=self.cabin~=nil and self.cabin:show(inside)==true
        local bare=inside and not own -- the kit is not there (yet): the body's own interior, as before
        self.cabinView=bare
if self.sourcePanel then self.sourcePanel:show(bare)end
        if self.helm then
            for _,g in ipairs(self.helm.hands) do g.hand.Transparency=bare and 0 or 1 g.arm.Transparency=bare and 0 or 1 end
        end
    end
    function rig:crush(v,D,release)
        if self.serial==v.serial then return end
        self.serial,self.state=v.serial,v
        local frame=self.body.PrimaryPart.CFrame
        -- R81: wheels and fittings go where the sheet metal went (module Dents)
        local function shaped(p) local f=self.skin.field if f then return p+G.fieldAt(self.skin.meta,f,p) end return V(D.shape(v,p.X,p.Y,p.Z)) end
        local function throw(model,center,kind,key)
            model.Parent=nil
            if release then release(model,center,kind,key) end
        end
        for _,k in ipairs(self.core or {}) do
            local p=k.cf.Position
            local side=math.clamp(.5+p.X*.227,0,1)
            local a=v.damage[1]*(1-side)+v.damage[2]*side
            local extent=math.clamp((a-.43)*1.8,0,1)
            local severe=v.peaks and math.max(v.peaks[1],v.peaks[2])>180
            local dz=math.clamp((-p.Z-3.55)/3.68,0,1)
            local fold=math.sin(p.X*2.4+p.Z*3.8)
            local centre=(v.center or 0)*math.exp(-.7*p.X^2)
            local amount=math.max(extent,centre)
            local span=amount*dz
            local localShift=D.offset(v.frame,p)*.31
            local squeeze=span*((severe and 1.18 or .83)+.32*fold)+centre*dz*.58
            local sag=span*(.26*math.sin(p.X*2.76)-.16+.09*math.sin(p.Y*4.4))
            local buckle=span*(.14*math.cos(-p.Z*5.2+p.X)+.12*math.sin(p.Y*4))
            k.obj.CFrame=frame*C(localShift+V(buckle,sag,squeeze))*k.cf*A(-span*.24,span*.44*math.cos(p.X*2.4+p.Z*3.8),span*.31*fold)
        end
        self.moved=self.skin:apply(v,D)
        for name,part in pairs(self.parts) do
            local n=part.zone
            local crush=n==7 and v.front or n==8 and v.rear or v.damage[n]
            if name=="NoseCore" then crush=math.max(v.center or 0,math.min(v.damage[1],v.damage[2])*.63+crush*.37) end
            -- Outer tabs can hang on while the central carrier tears away.
            local tab=name=="NoseL" or name=="NoseR"
            local peak=n==7 and math.min(v.peaks[1],v.peaks[2]) or n==8 and math.min(v.peaks[5],v.peaks[6]) or v.peaks[n]
            local mounts={Hood=234,Deck=220,FrontL=206,FrontR=206,RearL=214,RearR=214,DoorL=192,DoorR=192}
            local threshold=mounts[name] or (tab and 181 or 0)
            local torn=threshold==0 or peak>threshold or (v.serial>1 and crush>.97 and peak>threshold*.62 and v.hit.power>68)
            if not self.shed[name] and torn and crush>=part.limit then
                self.shed[name]=true
                self.amount=self.amount+1
                throw(part.model,part.origin,"panel",name)
            end
        end
        for _,w in ipairs(self.wheels) do
            local hub=V(w.side*s.track,s.rad,w.z)
            local d=shaped(hub)-hub
            w.push=V(math.clamp(d.X*.8,-1.5,1.5),0,math.clamp(d.Z,-1.6,1.6))
        end
        for i,w in ipairs(self.wheels) do
            if not self.gone[i] and v.corners[i]>=.92 then
                self.gone[i]=true
                self.amount=self.amount+1
                -- With no modeled suspension upright behind a torn wheel, do not leave a floating caliper.
                if w.calipers then for _,k in ipairs(w.calipers) do
                    if k.part.Parent then k.part.CFrame=k.part.CFrame-V(0,70,0) k.part.CanQuery=false end
                end end
                throw(w.model,V(),"wheel",i)
            end
        end
        local low,nose,side=0,0,0
        for i,w in ipairs(self.wheels) do if self.gone[i] then
            low+=.36 nose+=(w.z<0 and -1 or 1)*.033 side+=w.side*-.058
        end end
        self.lost=low>0 and {math.min(low,.8),math.clamp(nose,-.066,.066),math.clamp(side,-.116,.116)} or nil
        for i,lamp in ipairs(self.lamps) do
            if v.damage[i]>.25 and lamp.Parent then lamp.Enabled=false end
        end
        for _,d in ipairs(self.details) do
            if not self.shed[d.key] then
                local p=d.cf.Position
                local to=shaped(p)
                local r=math.clamp((to-p).Magnitude,0,2.6)
                if r>.0004 then
                    local factor=math.sin(p.Z*3.19+p.X*1.63)*r
                    local sx,sy,sz=d.size.X,d.size.Y,d.size.Z
                    if sz>1.17 and math.abs(p.Z)>2 then
                        local offset=d.cf.LookVector*sz*.5
                        local length=(shaped(p+offset)-shaped(p-offset)).Magnitude
                        d.part.Size=V(sx,sy,math.clamp(length,sz*.32,sz*1.22))
                    end
                    d.part.CFrame=frame*C(to-p)*d.cf*A(factor*.173,-factor*.103,factor*.158)
                end
            end
        end
    end
    return rig
end
return Cars
