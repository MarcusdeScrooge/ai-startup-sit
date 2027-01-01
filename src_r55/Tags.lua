-- R147. Number plates. A new car has none: where its plate would be there is a dark holder. In the PLATE OFFICE, the police office on Twelfth Avenue
-- next to UNIT 9, one gets them: drive into the bay (the plate is seen on the car at once) or walk up to a window. An ordinary one costs little,
-- digits of one's own cost more, letters of one's own a lot. Two patterns, the Russian one and that of New York.
-- The plate belongs to the car: it lies among the upgrades (pr.life.mods[id].tag, "ru:А777АА77:3"), goes with it to a buyer and is worth
-- something. A car without plates is looked for longer by the police.
-- Where the plates sit on every body was measured on the models themselves (tools/cars/plates): y, z, how the body leans there, size.
local Tags={}
local V,C,A=Vector3.new,CFrame.new,CFrame.Angles
local floor,max,min,clamp,abs=math.floor,math.max,math.min,math.clamp,math.abs
Tags.COST={500,15000,120000} -- an ordinary one, digits of one's own, letters of one's own
Tags.LOT=5
Tags.SEARCH=1.2 -- without plates the police look so much longer
Tags.KEEP=.4 -- what of its price a plate adds to the worth of the car
Tags.SPOT={
 falke={r={2.22,8.40,-2,1.90,0.44},f={1.18,-7.88,-4,1.90,0.44}},
 nevara={r={1.78,7.74,-12,1.90,0.44},f={1.26,-8.79,11,1.90,0.44}},
 tempesta={r={1.28,8.40,0,1.90,0.44}},
 kohinoor={r={2.90,9.73,8,1.90,0.44},f={2.02,-9.02,5,1.90,0.44}},
 rivolto={r={2.02,7.81,-9,1.90,0.44},f={0.94,-8.86,14,1.90,0.44}},
 roadster={r={2.28,7.85,-5,1.90,0.44},f={1.14,-8.36,13,1.90,0.44}},
 uno={r={1.50,7.60,5,1.90,0.44},f={0.86,-8.36,-2,1.90,0.44}},
 impera={r={2.58,10.40,4,1.90,0.44},f={1.50,-8.50,0,1.90,0.44}},
 pico={r={2.18,5.80,-2,1.90,0.44},f={1.02,-5.93,0,1.90,0.44}},
 spirit={r={2.54,7.54,-1,1.90,0.44},f={1.22,-7.36,0,1.90,0.44}},
 titan={r={6.45,9.43,0,1.90,0.44},f={5.35,-8.98,0,1.90,0.44}},
 wagon71={r={2.74,7.36,1,1.90,0.44},f={2.14,-8.20,2,1.90,0.44}},
 ace={r={2.88,6.61,0,1.16,0.60},f={1.60,-7.59,22,1.16,0.60}},
 aervelto={r={1.94,8.43,11,1.64,0.40},f={1.54,-8.35,-1,1.90,0.44}},
 agerra={r={2.22,7.32,-19,1.90,0.44}},
 alamo={r={2.42,8.75,-7,1.00,0.48},f={1.54,-8.08,14,1.00,0.48}},
 ambul={r={1.72,9.82,10,1.08,0.52},f={1.56,-8.24,15,1.08,0.52}},
 asti={r={2.78,6.90,-9,1.12,0.56},f={1.74,-7.33,-2,1.90,0.44}},
 bars={r={2.94,8.52,2,1.90,0.44},f={2.98,-9.42,0,1.90,0.44}},
 bastion={r={3.38,9.75,-0,1.90,0.44},f={1.98,-9.28,0,1.90,0.44}},
 bolide={r={1.46,7.51,7,1.90,0.44}},
 btr={r={2.50,10.24,19,1.90,0.44},f={3.30,-10.65,28,1.90,0.44}},
 canyon={r={1.58,8.51,-10,1.00,0.48},f={1.35,-7.98,-10,1.20,0.60}},
 carib={r={2.62,9.71,4,1.90,0.44},f={2.30,-7.80,-6,1.90,0.44}},
 carter={r={1.90,8.62,-1,1.90,0.44},f={1.46,-8.67,7,1.90,0.44}},
 cash={r={3.58,10.99,-0,1.90,0.44},f={2.34,-9.82,0,1.90,0.44}},
 challenger={r={1.96,9.12,4,1.48,0.36},f={1.86,-8.65,6,1.90,0.44}},
 chapman={r={1.72,9.08,-32,1.16,0.60},f={1.98,-7.74,4,1.90,0.44}},
 civic={r={1.74,7.16,2,1.90,0.44},f={1.48,-7.83,2,1.40,0.36}},
 corolla={r={2.78,7.72,-12,1.80,0.40},f={1.64,-8.07,-5,1.80,0.36}},
 coupe={r={1.92,7.66,32,1.40,0.36},f={1.46,-7.85,-8,1.90,0.44}},
 cq89={r={2.38,9.37,1,1.90,0.44},f={1.80,-7.93,28,1.00,0.52}},
 e46={r={2.42,7.54,-13,1.00,0.40},f={1.78,-6.96,-6,1.90,0.44}},
 eurovan={r={2.82,8.77,6,1.90,0.44},f={2.54,-8.00,6,1.90,0.44}},
 evo30={r={2.30,7.85,-11,1.90,0.44},f={1.25,-7.29,10,1.90,0.44}},
 flugel={r={1.70,8.50,-16,1.90,0.44},f={1.25,-6.88,-10,1.90,0.44}},
 funfer={r={2.30,8.71,-5,1.90,0.44},f={1.42,-7.95,14,1.90,0.44}},
 gclass={r={2.12,7.48,-0,1.88,0.44},f={2.22,-8.05,28,1.88,0.40}},
 gourami={r={1.70,9.56,7,1.64,0.40},f={1.14,-8.27,28,1.64,0.40}},
 hai={r={2.24,9.44,-3,1.88,0.44},f={1.44,-8.20,27,1.88,0.44}},
 haul85={r={2.90,8.75,-4,1.90,0.44},f={1.50,-7.69,1,1.90,0.44}},
 illinois={r={2.44,8.64,-9,1.00,0.52},f={1.74,-8.52,-3,1.90,0.44}},
 iron={r={2.12,8.25,15,1.24,0.62},f={1.98,-8.14,-1,1.90,0.44}},
 kaban={r={2.84,9.44,-8,1.88,0.44},f={1.64,-8.58,-0,1.88,0.44}},
 kasten={r={2.30,8.78,-2,1.90,0.44},f={2.22,-7.87,-0,1.90,0.44}},
 kaveria={r={1.88,8.43,-32,1.56,0.36},f={1.45,-8.08,-7,1.90,0.44}},
 kiri={r={2.48,7.80,2,1.08,0.52},f={1.64,-7.84,17,1.08,0.52}},
 kirir={r={2.36,7.82,2,1.08,0.52},f={1.02,-7.70,-7,1.90,0.44}},
 kyber={r={2.58,10.56,10,1.90,0.44},f={2.46,-10.04,11,1.90,0.44}},
 lb85={r={3.82,8.57,7,1.90,0.44},f={1.46,-7.50,-2,1.90,0.44}},
 lct={r={3.82,10.49,7,1.90,0.44},f={2.82,-9.17,-1,1.90,0.44}},
 lord={r={2.22,8.91,-8,1.90,0.44},f={1.58,-7.88,-5,1.90,0.44}},
 lt80={r={2.32,8.54,-5,1.00,0.52},f={2.18,-7.71,2,1.90,0.44}},
 maywald={r={2.96,9.40,-25,1.88,0.44},f={1.60,-8.68,28,1.88,0.44}},
 murphy={r={2.20,8.22,1,1.00,0.52},f={1.34,-8.12,28,1.00,0.48}},
 negot={r={2.28,8.41,-13,1.08,0.52},f={1.42,-8.44,15,1.90,0.44}},
 phoenix={r={1.80,8.86,18,1.08,0.52},f={1.98,-7.74,-5,1.90,0.44}},
 police={r={2.55,9.04,-14,1.24,0.62},f={1.58,-8.57,-6,1.90,0.44}},
 police97={r={2.22,8.35,2,1.90,0.44},f={1.54,-8.47,-1,1.90,0.44}},
 porsche911={r={1.76,7.98,-14,1.64,0.36},f={1.54,-7.91,2,1.90,0.44}},
 puck={r={2.46,6.85,0,1.90,0.44},f={1.55,-7.42,10,1.90,0.44}},
 r63_sirocco={r={2.26,7.17,16,1.90,0.44},f={1.20,-8.41,10,1.90,0.44}},
 r63_velaro={r={1.86,7.43,-7,1.90,0.44}},
 r64_vxr={r={2.38,7.14,-9,1.90,0.44}},
 ramp={r={1.66,7.06,15,1.90,0.44}},
 regent={r={2.66,9.57,-1,1.72,0.48},f={1.52,-8.89,1,1.40,0.44}},
 rod={r={1.98,7.72,-32,1.08,0.36},f={1.42,-6.64,-14,1.90,0.44}},
 saba={r={1.76,7.45,18,1.08,0.52},f={1.62,-8.33,-12,1.90,0.44}},
 sek={r={2.30,9.23,2,1.90,0.44},f={1.74,-8.33,7,1.90,0.44}},
 serafina={r={2.18,7.58,5,1.16,0.56}},
 sialia={r={2.14,7.84,14,1.08,0.56},f={1.36,-6.66,28,1.08,0.52}},
 skyr={r={2.62,8.07,-7,1.90,0.44},f={1.30,-7.60,16,1.90,0.44}},
 sonder={r={2.96,9.18,-14,1.88,0.44},f={1.20,-8.61,10,1.90,0.44}},
 spectra={r={1.86,7.90,-11,1.56,0.48}},
 sprinter={r={3.14,9.29,-1,1.90,0.44},f={1.40,-8.58,-8,1.56,0.36}},
 stamm={r={2.06,9.01,14,1.90,0.44},f={1.42,-7.74,10,1.90,0.44}},
 suprema={r={2.42,7.67,15,1.88,0.48},f={1.25,-7.72,10,1.90,0.44}},
 sw80={r={2.32,8.54,-5,1.04,0.52},f={2.18,-7.71,1,1.90,0.44}},
 taxi={r={2.65,9.11,-8,1.16,0.58},f={1.51,-8.67,8,1.16,0.62}},
 taxi90={r={2.38,8.61,-8,1.90,0.44},f={1.25,-8.55,10,1.90,0.44}},
 torvane={r={2.84,8.41,-16,1.64,0.44},f={1.74,-8.75,-9,1.90,0.44}},
 tozzo={r={2.62,7.84,-4,1.08,0.56},f={1.46,-7.49,-3,1.90,0.44}},
 travel={r={1.64,9.30,10,1.08,0.52},f={1.48,-7.81,15,1.08,0.52}},
 treff={r={2.58,8.42,-6,1.90,0.44},f={1.62,-7.61,-1,1.90,0.44}},
 trinity={r={2.82,7.91,-10,1.08,0.56},f={1.34,-7.57,0,1.90,0.44}},
 urban={r={2.76,7.31,-7,1.08,0.52},f={1.60,-7.31,25,1.08,0.52}},
 valor={r={2.10,7.71,15,1.00,0.48},f={1.78,-7.94,3,1.90,0.44}},
 vantor={r={2.52,8.84,-10,1.72,0.44},f={2.82,-8.16,-9,1.90,0.44}},
 wraith={r={2.86,9.69,-16,1.98,0.50},f={1.40,-8.56,10,1.90,0.44}},
 zhiga={r={2.42,8.57,1,1.90,0.44},f={1.42,-7.06,0,1.90,0.44}},}
local function rgb(h) return Color3.fromRGB(floor(h/65536)%256,floor(h/256)%256,h%256) end
local function cash(n) return "$"..tostring(floor(n)):reverse():gsub("(%d%d%d)","%1,"):reverse():gsub("^,","") end
function Tags.frame(R) local g=R.greens[Tags.LOT] return C(R.origin+g[3]-36,.3,(g[2]+g[4])/2)*A(0,math.pi/2,0) end
-- ================================================================================================ the letters
-- the twelve of a Russian plate look alike in both alphabets: whoever types Latin ones gets the right ones
local RU={"А","В","Е","К","М","Н","О","Р","С","Т","У","Х"} local isRU={} for _,q in ipairs(RU) do isRU[q]=true end
local LAT={A="А",B="В",E="Е",K="К",M="М",H="Н",O="О",P="Р",C="С",T="Т",Y="У",X="Х"} local BACK={} for a,b in pairs(LAT) do BACK[b]=a end
local LOW={["а"]="А",["в"]="В",["е"]="Е",["к"]="К",["м"]="М",["н"]="Н",["о"]="О",["р"]="Р",["с"]="С",["т"]="Т",["у"]="У",["х"]="Х"}
local BAD={["ХУЕ"]=true,["ХУУ"]=true,["ХУК"]=true} -- letters of a plate read together
Tags.REGIONS={"77","99","97","177","199","777","78","98","178","50","150","190","23","93","123","16","116","66","96","196","54","154","02","102","61","161","63","163","05","95","39","01","07","09","15","26","82","92"}
local region={} for _,q in ipairs(Tags.REGIONS) do region[q]=true end
local function each(s) local t={} for _,k in utf8.codes(s) do t[#t+1]=utf8.char(k) end return t end
-- "а777аа77", "A777AA 77" -> "А777АА77"; nil and why not
function Tags.ru(s)
    if type(s)~="string" or #s>40 or not utf8.len(s) then return nil,"НЕ ПОНЯТЬ" end
    local t={} for _,q in ipairs(each(s)) do if q:match("^%s$") or q=="-" or q=="." then else q=LOW[q] or LAT[q:upper()] or q if not isRU[q] and not q:match("^%d$") then return nil,"ТОЛЬКО БУКВЫ АВЕКМНОРСТУХ И ЦИФРЫ" end t[#t+1]=q end end
    if #t<8 or #t>9 then return nil,"НУЖНО ТАК: А777АА77" end
    if not isRU[t[1]] or not isRU[t[5]] or not isRU[t[6]] then return nil,"НУЖНО ТАК: А777АА77" end
    local n=t[2]..t[3]..t[4] local r=table.concat(t,"",7) if not n:match("^%d%d%d$") or not r:match("^%d+$") then return nil,"НУЖНО ТАК: А777АА77" end
    if n=="000" then return nil,"000 НЕ ВЫДАЮТ" end if not region[r] then return nil,"РЕГИОНА "..r.." НЕТ" end if BAD[t[1]..t[5]..t[6]] then return nil,"ТАКИЕ БУКВЫ НЕ ВЫДАЮТ" end
    return table.concat(t)
end
function Tags.us(s)
    if type(s)~="string" or #s>30 then return nil,"НЕ ПОНЯТЬ" end s=s:upper():gsub("[%-%.]"," "):gsub("%s+"," "):gsub("^ ",""):gsub(" $","")
    if #s<2 or #s>8 then return nil,"ОТ ДВУХ ДО ВОСЬМИ ЗНАКОВ" end if not s:match("^[A-Z0-9 ]+$") then return nil,"ТОЛЬКО ЛАТИНСКИЕ БУКВЫ И ЦИФРЫ" end return s
end
function Tags.roll(kind,rnd,digits,reg) -- an ordinary one; digits (and the region) may be chosen
    local function pick(t) return t[rnd:NextInteger(1,#t)] end
    if kind=="ru" then local a,b,c repeat a,b,c=pick(RU),pick(RU),pick(RU) until not BAD[a..b..c] return a..(digits or string.format("%03d",rnd:NextInteger(1,999)))..b..c..(reg or pick(Tags.REGIONS)) end
    local w="" for _=1,3 do w..=string.char(rnd:NextInteger(65,90)) end return w.." "..(digits or string.format("%04d",rnd:NextInteger(1,9999)))
end
function Tags.read(tag) if type(tag)~="string" then return end local k,s,n=tag:match("^(%a%a):([^:]+):(%d)$") if k=="ru" or k=="us" then return k,s,tonumber(n) end end
function Tags.valid(tag) local k,s,n=Tags.read(tag) if not k or not Tags.COST[n] then return false end return (k=="ru" and Tags.ru(s) or k=="us" and Tags.us(s))==s end
function Tags.worth(tag) local _,_,n=Tags.read(tag) return n and Tags.COST[n]*Tags.KEEP or 0 end
-- ================================================================================================ how a plate is drawn: on the car and in the window the same
local FACE pcall(function() FACE=Font.new("rbxasset://fonts/families/RobotoCondensed.json",Enum.FontWeight.Bold) end)
function Tags.face(o,kind,text,square) -- o: a frame of the right shape. Everything in shares of it
    local function box(x,y,w,h,color,round) local f=Instance.new("Frame") f.BorderSizePixel=0 f.Position=UDim2.fromScale(x,y) f.Size=UDim2.fromScale(w,h) f.BackgroundColor3=rgb(color) f.Parent=o if round then local u=Instance.new("UICorner") u.CornerRadius=UDim.new(round,0) u.Parent=f end return f end
    local function word(s,x,y,w,h,color,name) local t=Instance.new("TextLabel") t.Name=name or "Word" t.BackgroundTransparency=1 t.Position=UDim2.fromScale(x,y) t.Size=UDim2.fromScale(w,h) t.TextScaled=true if FACE then t.FontFace=FACE else t.Font=Enum.Font.GothamBold end t.Text=s t.TextColor3=rgb(color) t.ZIndex=2 t.Parent=o return t end
    if kind=="ru" then
        local t=each(text) local n,l2,r=t[2]..t[3]..t[4],t[5]..t[6],table.concat(t,"",7) local ink=0x14161A
        box(0,0,1,1,ink,square and .09 or .12) local w=box(square and .018 or .011,square and .03 or .05,square and .964 or .978,square and .94 or .9,0xF5F6F3,square and .08 or .1)
        if square then
            word(t[1],.04,.1,.24,.42,ink) word(n,.27,.03,.7,.5,ink,"Digits") word(l2,.05,.5,.42,.44,ink) box(.5,.52,.012,.45,ink) word(r,.53,.5,.44,.3,ink,"Region") word("RUS",.53,.8,.24,.14,ink)
            box(.79,.815,.13,.04,0xFFFFFF) box(.79,.855,.13,.04,0x2446A8) box(.79,.895,.13,.04,0xC8202C)
        else
            word(t[1],.03,.22,.115,.72,ink) word(n,.135,.02,.36,.96,ink,"Digits") word(l2,.49,.22,.235,.72,ink) box(.745,.05,.009,.9,ink) word(r,.76,.03,.225,.62,ink,"Region") word("RUS",.765,.66,.12,.26,ink)
            box(.895,.7,.068,.065,0xFFFFFF) box(.895,.765,.068,.065,0x2446A8) box(.895,.83,.068,.065,0xC8202C)
        end
    else
        local ink=0x17325F box(0,0,1,1,ink,.07) box(.014,.028,.972,.944,0xF2BC45,.06) local band=box(.014,.028,.972,.2,0x17325F) band.Name="Band"
        word("NEW YORK",.2,.045,.6,.165,0xF8E2A6) word(text,.045,.25,.91,.54,ink,"Digits") word("EMPIRE CITY",.25,.8,.5,.13,ink)
        for _,x in ipairs({.1,.86}) do box(x,.095,.04,.075,0xF2BC45,.5) end
    end
end
Tags.SIZE={ru={1.95,.42},square={1.1,.646},us={1.12,.56}}
-- on a car: frame is that of the body; asset as in Motors. A car of a player without a plate shows the empty holder
function Tags.put(model,frame,asset,tag)
    for _,p in ipairs(model:GetChildren()) do if p.Name=="NYDTag" then p:Destroy() end end
    local spot=Tags.SPOT[asset] if not spot then return 0 end local kind,text=Tags.read(tag) local n=0
    local function part(cf,size,color) local p=Instance.new("Part") p.Name="NYDTag" p.Anchored=true p.CanCollide=false p.CanQuery=false p.CanTouch=false p.CastShadow=false p.Massless=true p.Size=size p.CFrame=cf p.Color=rgb(color) p.Material=Enum.Material.SmoothPlastic p.TopSurface=Enum.SurfaceType.Smooth p.BottomSurface=Enum.SurfaceType.Smooth p.Parent=model n+=1 return p end
    for side,q in pairs(spot) do
        local s=side=="r" and 1 or -1 local a=math.rad(q[3]) local out,up=V(0,-math.sin(a),s*math.cos(a)),V(0,math.cos(a),s*math.sin(a)) local at=V(0,q[1],q[2])
        local face=CFrame.lookAt(at,at+out,up)
        part(frame*face*C(0,0,-.02),V(q[4]+.06,q[5]+.06,.05),0x15171B):SetAttribute("Side",side)
        if kind then
            local square=kind=="ru" and q[4]<1.4 local z=Tags.SIZE[square and "square" or kind] local p=part(frame*face*C(0,0,-.065),V(z[1],z[2],.04),kind=="ru" and 0xF5F6F3 or 0xF2BC45) p:SetAttribute("Side",side) p:SetAttribute("Tag",tag)
            local g=Instance.new("SurfaceGui") g.Face=Enum.NormalId.Front g.SizingMode=Enum.SurfaceGuiSizingMode.PixelsPerStud g.PixelsPerStud=190 g.LightInfluence=.92 g.MaxDistance=95 g.Parent=p Tags.face(g,kind,text,square)
        end
    end
    return n
end
-- ================================================================================================ server
-- c: R,store,players(),life(p),byId(id) -> i,motor,owns(p,id),writable(p),touch(p),share(p),Economy,carAt,rootOf(p),filter(text,uid) -> same text or not,note(p,text),event(p,kind),parent
function Tags.server(c)
    local S={rnd=c.rnd or Random.new()} local Rooms=require(c.store:WaitForChild("Rooms")) local base=Tags.frame(c.R) S.base=base
    local model=Instance.new("Model") model.Name="NYDPlateOffice" S.model=model Rooms.raise("hq_plates",base,{parent=model})
    local function mark(k) return Rooms.mark("hq_plates",base,k) end S.mark=mark
    local p_=Instance.new("Part") p_.Name="PlateDesk" p_.Size=V(1,1,1) p_.CFrame=mark("desk") p_.Transparency=1 p_.Anchored=true p_.CanCollide=false p_.CanTouch=false p_.CanQuery=false p_.Parent=model
    local q_=Instance.new("ProximityPrompt") q_.Name="PlateDesk" q_.ActionText="Получить номера" q_.ObjectText="PLATE OFFICE" q_.HoldDuration=.2 q_.MaxActivationDistance=13 q_.RequiresLineOfSight=false q_.Style=Enum.ProximityPromptStyle.Custom q_.Parent=p_
    local net=Instance.new("RemoteFunction") net.Name="TagNet" local feed=Instance.new("RemoteEvent") feed.Name="TagFeed" feed.Parent=c.store S.net=net
    q_.Triggered:Connect(function(p) feed:FireClient(p,"desk") end)
    model.Parent=c.parent or workspace
    local function shelf(p,id) local l=c.life(p) if not l then return end l.mods=type(l.mods)=="table" and l.mods or {} local q=type(l.mods[id])=="table" and l.mods[id] or {} l.mods[id]=q q.on=type(q.on)=="table" and q.on or {} q.own=type(q.own)=="table" and q.own or {} return q end
    -- may he be served here: in the bay with this car, or on foot at the windows
    function S.here(p,id)
        if p:GetAttribute("OnFoot") then local r=c.rootOf(p) return r~=nil and (r.Position-p_.Position).Magnitude<22 end
        local at=c.carAt[p] return at~=nil and p:GetAttribute("NYDOwnDriving")==id and ((at-mark("bay").Position)*V(1,0,1)).Magnitude<16
    end
    local function used(text,but) for _,o in ipairs(c.players()) do local l=c.life(o) for id,q in pairs(l and type(l.mods)=="table" and l.mods or {}) do if type(q)=="table" and q~=but then local _,s=Tags.read(q.tag) if s==text then return true end end end end return false end
    local clock=setmetatable({},{__mode="k"})
    -- mode 0: take it off; 1: an ordinary one; 2: digits of his own; 3: the whole text
    function S.ask(p,id,kind,mode,text)
        local now=os.clock() if now-(clock[p] or -9)<.7 then return {ok=false,why="СЕКУНДУ…"} end clock[p]=now
        if type(id)~="string" or not c.byId(id) or not c.owns(p,id) then return {ok=false,why="НОМЕРА СТАВЯТ НА СВОЮ МАШИНУ"} end
        if not S.here(p,id) then return {ok=false,why="ПОДЪЕЗЖАЙТЕ В БОКС ИЛИ К ОКНУ"} end if not c.writable(p) then return {ok=false,why="СОХРАНЕНИЕ НЕДОСТУПНО: ПОЗЖЕ"} end
        if c.stars(p)>0 then return {ok=false,why="ВЫ В РОЗЫСКЕ: ЗДЕСЬ ПОЛИЦИЯ"} end
        local q=shelf(p,id) if not q then return {ok=false,why="ПРОФИЛЬ ЗАГРУЖАЕТСЯ"} end
        if mode==0 then q.tag=nil c.touch(p) c.share(p) return {ok=true,tag=nil} end
        if kind~="ru" and kind~="us" or not Tags.COST[mode] then return {ok=false,why="ВЫБЕРИТЕ НОМЕР"} end
        local s,why
        if mode==1 then for _=1,30 do s=Tags.roll(kind,S.rnd) if not used(s,q) then break end end
        elseif mode==2 then
            if type(text)~="string" or #text>12 then return {ok=false,why="ВВЕДИТЕ ЦИФРЫ"} end local d,r=text:match("^%s*(%d+)%s*(%d*)%s*$")
            if kind=="ru" then if not d or #d~=3 or d=="000" or r~="" and not region[r] then return {ok=false,why="ТРИ ЦИФРЫ И РЕГИОН: 777 77"} end elseif not d or #d<1 or #d>4 or r~="" then return {ok=false,why="ОТ ОДНОЙ ДО ЧЕТЫРЁХ ЦИФР"} end
            for _=1,30 do s=Tags.roll(kind,S.rnd,d,kind=="ru" and r~="" and r or nil) if not used(s,q) then break end end
        else
            s,why=(kind=="ru" and Tags.ru or Tags.us)(text) if not s then return {ok=false,why=why} end if used(s,q) then return {ok=false,why="ТАКОЙ НОМЕР УЖЕ ВЫДАН"} end
            local plain=s:gsub("[\208\209][\128-\191]",function(k) return BACK[k] or k end) local ok,same=pcall(S.filter or c.filter,plain,p.UserId) if not ok then return {ok=false,why="ПРОВЕРКА НЕДОСТУПНА: ПОЗЖЕ"} end if same~=true then return {ok=false,why="ТАКОЕ НА НОМЕР НЕЛЬЗЯ"} end
            if not p.Parent then return {ok=false} end
        end
        if not c.Economy.spend(p,Tags.COST[mode],"plates") then return {ok=false,why="НУЖНО "..cash(Tags.COST[mode])} end
        q.tag=kind..":"..s..":"..mode c.touch(p) c.share(p) if c.event then c.event(p,"plate") end return {ok=true,tag=q.tag}
    end
    net.OnServerInvoke=function(p,...) local ok,r=pcall(S.ask,p,...) if not ok then warn("[NYD] plates: "..tostring(r)) return {ok=false,why="НЕ ПОЛУЧИЛОСЬ"} end return r end net.Parent=c.store
    function S.tag(p,id) local l=c.life(p) local q=l and type(l.mods)=="table" and l.mods[id] return type(q)=="table" and Tags.valid(q.tag) and q.tag or nil end
    return S
end
-- ================================================================================================ the device
-- c: G,R,player,street,Motors,store,parent,palette?,garage() -> indices of own cars,car() -> v,rig,spec,freeze(on),say,chime(),cam(),hidden(),kitOf(spec) -> name,sound(id,at)
function Tags.client(c)
    local G,player,street,Motors=c.G,c.player,c.street,c.Motors
    local K={open=false,kind="ru",mode=1,text={},errors=0} local base=Tags.frame(c.R) local Rooms=require(c.store:WaitForChild("Rooms")) local function mark(k) return Rooms.mark("hq_plates",base,k) end K.mark=mark
    K.mode=1 K.kind=player:GetAttribute("TagKind")=="us" and "us" or "ru"
    local function asset(model) local k=model and model:GetAttribute("Kit") return type(k)=="string" and k:gsub("_[vt]3$","") or nil end
    -- ---------- the plates of cars: mods is the table of upgrades, the plate lies in it
    function G.tagCar(model,name,mods,hot) -- hot: the text on a stolen car
        if not model or not model.PrimaryPart then return end local a=name and name:gsub("_[vt]3$","") or asset(model) if not a then return end
        local ok,n=pcall(Tags.put,model,model:GetPivot(),a,hot and "us:"..hot..":1" or mods and mods.tag or nil) if not ok then K.errors+=1 K.last=n return end if G.glideForget then G.glideForget(model) end return n
    end
    function K.mine(id) return G.works and G.works.mine(id) or nil end
    local shownOn,shownAs
    function G.tagOwn(force)
        local v,rig,spec=c.car() if not rig or not rig.body or not rig.body.PrimaryPart or not spec or not spec.asset then return end
        local hot=player:GetAttribute("HotTag") local tag=G.stolen and (type(hot)=="string" and "us:"..hot..":1" or nil) or not G.stolen and (K.try or (K.mine(spec.id) or {}).tag) or nil
        local fell=v.damage and max(v.damage[1] or 0,v.damage[2] or 0)>.72 or false local as=tostring(tag)..tostring(spec.asset)..tostring(fell) if not force and shownOn==rig.body and shownAs==as then return end shownOn,shownAs=rig.body,as
        local ok,n=pcall(Tags.put,rig.body,rig.body.PrimaryPart.CFrame,spec.asset,tag) if not ok then K.errors+=1 K.last=n return end if fell then for _,p in ipairs(rig.body:GetChildren()) do if p.Name=="NYDTag" and p:GetAttribute("Side")=="f" then p:Destroy() end end end if G.glideForget then G.glideForget(rig.body) end rig.stand=nil return n
    end
    for _,n in ipairs({"Mods","HotTag","Stolen"}) do player:GetAttributeChangedSignal(n):Connect(function() task.defer(G.tagOwn) end) end
    -- ---------- the window
    local U=UDim2.fromOffset local INK,CARD,LINE,PAPER,DIM,BLUE,GOLD=0x0E141C,0x18212C,0x2A3644,0xF4F8FB,0x9DB0C2,0x3F8CFF,0xF2BC45
    local gui=Instance.new("ScreenGui") gui.Name="NYDPlates" gui.ResetOnSpawn=false gui.IgnoreGuiInset=true gui.DisplayOrder=30 gui.Enabled=false gui.Parent=player:WaitForChild("PlayerGui")
    local root=Instance.new("Frame") root.Name="Window" root.Size=U(388,344) root.BackgroundColor3=rgb(INK) root.BackgroundTransparency=.04 root.BorderSizePixel=0 root.Active=true root.Parent=gui do local u=Instance.new("UICorner") u.CornerRadius=UDim.new(0,18) u.Parent=root local e=Instance.new("UIStroke") e.Color=rgb(BLUE) e.Thickness=1.6 e.Transparency=.35 e.Parent=root end
    local scale=Instance.new("UIScale") scale.Parent=root
    local function box(name,x,y,w,h,color,round,class,parent) local f=Instance.new(class or "Frame") f.Name=name f.BorderSizePixel=0 f.Position=U(x,y) f.Size=U(w,h) f.BackgroundColor3=rgb(color or CARD) if class=="TextButton" then f.AutoButtonColor=true f.Selectable=false f.Text="" end if round then local u=Instance.new("UICorner") u.CornerRadius=UDim.new(0,round) u.Parent=f end f.Parent=parent or root return f end
    local function word(name,x,y,w,h,s,size,color,align,parent) local t=Instance.new("TextLabel") t.Name=name t.BackgroundTransparency=1 t.Position=U(x,y) t.Size=U(w,h) t.Font=Enum.Font.GothamBold t.Text=s t.TextSize=size t.TextColor3=rgb(color or PAPER) t.TextXAlignment=align or Enum.TextXAlignment.Center t.TextTruncate=Enum.TextTruncate.AtEnd t.Parent=parent or root return t end
    local LEFT=Enum.TextXAlignment.Left
    word("Head",18,12,260,16,"PLATE OFFICE  •  НОМЕР",12,BLUE,LEFT) local carName=word("Car",18,28,284,24,"",18,PAPER,LEFT) carName.Font=Enum.Font.GothamBlack
    local shut=box("Close",342,12,34,34,LINE,10,"TextButton") word("X",0,0,34,34,"✕",16,PAPER,nil,shut)
    local back,forth=box("Prev",270,12,32,34,LINE,10,"TextButton"),box("Next",306,12,32,34,LINE,10,"TextButton") word("P",0,0,32,32,"‹",22,PAPER,nil,back) word("N",0,0,32,32,"›",22,PAPER,nil,forth)
    local stage=box("Stage",14,58,360,92,0x233246,14) local plate=Instance.new("Frame") plate.Name="Plate" plate.BackgroundTransparency=1 plate.AnchorPoint=Vector2.new(.5,.5) plate.Position=UDim2.fromScale(.5,.5) plate.Parent=stage
    local tabs={} for i,q in ipairs({{"ru","РОССИЙСКИЕ"},{"us","АМЕРИКАНСКИЕ"}}) do local b=box("Tab_"..q[1],14+(i-1)*182,158,178,32,LINE,10,"TextButton") tabs[q[1]]={b=b,t=word("T",0,0,178,32,q[2],13,PAPER,nil,b)} b.Activated:Connect(function() K.pick(q[1]) end) end
    local modes={} for i,q in ipairs({"ОБЫЧНЫЙ","СВОИ ЦИФРЫ","СВОИ БУКВЫ"}) do local b=box("Mode"..i,14+(i-1)*122,196,116,44,LINE,10,"TextButton") modes[i]={b=b,a=word("A",0,5,116,18,q,12,PAPER,nil,b),p=word("P",0,23,116,16,cash(Tags.COST[i]),12,GOLD,nil,b)} b.Activated:Connect(function() K.pick(nil,i) end) end
    local field=Instance.new("TextBox") field.Name="Field" field.Position=U(14,247) field.Size=U(360,34) field.BackgroundColor3=rgb(0xF4F6F8) field.BorderSizePixel=0 field.Font=Enum.Font.GothamBlack field.TextSize=17 field.TextColor3=rgb(0x14161A) field.PlaceholderColor3=rgb(0x7A8794) field.ClearTextOnFocus=false field.Text="" field.Parent=root do local u=Instance.new("UICorner") u.CornerRadius=UDim.new(0,10) u.Parent=field end
    local note=word("Note",14,247,360,34,"",12,DIM) note.TextWrapped=true note.TextTruncate=Enum.TextTruncate.None
    local buy=box("Buy",14,290,266,42,BLUE,12,"TextButton") local buyText=word("T",0,0,266,42,"",15,PAPER,nil,buy) buyText.Font=Enum.Font.GothamBlack local off=box("Off",286,290,88,42,LINE,12,"TextButton") word("T",0,0,88,42,"СНЯТЬ",12,DIM,nil,off)
    local cars,at={},1
    local function motor() return Motors[cars[at] or 0] end
    local function sample() -- what the plate would say: the digits typed so far, dots where the office will choose
        local s=K.text[K.kind..K.mode] or "" local tag=motor() and (K.mine(motor().id) or {}).tag local k,now=Tags.read(tag)
        if K.done or s=="" and k==K.kind then return now or "",now~=nil end
        if K.mode==1 then return K.kind=="ru" and "А???АА77" or "ABC ????",false end
        if K.mode==2 then local d,r=s:match("^%s*(%d*)%s*(%d*)") if K.kind=="ru" then return "А"..(d..string.rep("?",3-#d)):sub(1,3).."АА"..(r~="" and r or "77"),#d==3 end return "ABC "..(d=="" and "????" or d:sub(1,4)),#d>0 end
        local v,why=(K.kind=="ru" and Tags.ru or Tags.us)(s) return v or (K.kind=="ru" and "А777АА77" or "NEW YORK"),v~=nil,why
    end
    local drawn
    function K.draw()
        local m=motor() if not m then return end carName.Text=(m.title or m.name).." "..(m.series or "") local many=#cars>1 and not K.bay back.Visible=many forth.Visible=many carName.Size=U(many and 248 or 320,24)
        local text,good,why=sample() local key=K.kind..text if drawn~=key then drawn=key for _,q in ipairs(plate:GetChildren()) do q:Destroy() end plate.Size=K.kind=="ru" and U(316,68) or U(152,76) Tags.face(plate,K.kind,text) end
        for k,q in pairs(tabs) do local on=k==K.kind q.b.BackgroundColor3=rgb(on and PAPER or LINE) q.t.TextColor3=rgb(on and INK or DIM) end
        for i,q in ipairs(modes) do local on=i==K.mode q.b.BackgroundColor3=rgb(on and 0x24508F or LINE) q.a.TextColor3=rgb(on and PAPER or DIM) end
        local typed=K.mode>1 field.Visible=typed note.Visible=not typed or K.why~=nil field.Size=U(typed and K.why and 150 or 360,34) note.Position=U(typed and 172 or 14,247) note.Size=U(typed and 202 or 360,34)
        field.PlaceholderText=K.mode==2 and (K.kind=="ru" and "ЦИФРЫ И РЕГИОН: 777 77" or "ДО ЧЕТЫРЁХ ЦИФР: 2027") or K.kind=="ru" and "НАПРИМЕР: А777АА77" or "ДО ВОСЬМИ ЗНАКОВ: NEW YORK"
        note.Text=K.why or "Буквы и цифры выпадут сами. Без номеров полиция ищет вас дольше на 20 %" note.TextColor3=rgb(K.why and (K.good and 0x7CF0A8 or 0xFF9A7A) or DIM)
        local have=(K.mine(m.id) or {}).tag~=nil off.Visible=have buy.Size=U(have and 266 or 360,42) buyText.Size=U(have and 266 or 360,42) buyText.Text=K.busy and "ВЫБИВАЕМ…" or "ВЫБИТЬ НОМЕР  •  "..cash(Tags.COST[K.mode]) buy.BackgroundColor3=rgb(K.busy and LINE or BLUE)
    end
    function K.pick(kind,mode) K.kind=kind or K.kind K.mode=mode or K.mode K.done=nil K.why=nil field.Text=K.text[K.kind..K.mode] or "" K.draw() end
    field:GetPropertyChangedSignal("Text"):Connect(function() local s=field.Text if #s>24 then field.Text=s:sub(1,24) return end if K.text[K.kind..K.mode]~=s then K.text[K.kind..K.mode]=s K.done=nil K.why=nil K.draw() end end)
    function K.place()
        local vp=c.cam().ViewportSize local tall=vp.X<vp.Y local k=tall and min(1.15,(vp.X-20)/388) or min(1.2,(vp.Y-24)/344) scale.Scale=k
        if tall then root.AnchorPoint=Vector2.new(.5,1) root.Position=UDim2.new(.5,0,1,-26) else root.AnchorPoint=Vector2.new(1,.5) root.Position=UDim2.new(1,-max(14,vp.X*.02),.5,0) end
    end
    function K.send(mode)
        if K.busy or not K.open then return end local m=motor() if not m then return end local text=K.text[K.kind..K.mode] or ""
        if mode~=0 and K.mode>1 and text=="" then K.why,K.good="СНАЧАЛА ВПИШИТЕ НОМЕР",false K.draw() return end
        K.busy=true K.why=nil K.draw()
        task.spawn(function()
            local net=c.store:FindFirstChild("TagNet") local ok,r=pcall(function() return net and net:InvokeServer(m.id,K.kind,mode or K.mode,text) end) K.busy=nil
            if ok and type(r)=="table" then K.good=r.ok==true if r.ok then K.done=true c.chime() if K.bay then c.stamp(mark("press").Position) end K.why=mode==0 and "НОМЕРА СНЯТЫ" or "ГОТОВО: НОМЕР НА МАШИНЕ" else K.why=r.why or "НЕ ПОЛУЧИЛОСЬ" end else K.good=false K.why="НЕТ СВЯЗИ: ЕЩЁ РАЗ" end
            drawn=nil if K.open then K.draw() end
        end)
    end
    buy.Activated:Connect(function() K.send() end) off.Activated:Connect(function() K.send(0) end) shut.Activated:Connect(function() K.close() end)
    back.Activated:Connect(function() at=(at-2)%#cars+1 K.done=nil K.why=nil drawn=nil K.draw() end) forth.Activated:Connect(function() at=at%#cars+1 K.done=nil K.why=nil drawn=nil K.draw() end)
    function K.show(bay) -- bay: he sits in the car that stands there
        if K.open then return end cars={} at=1
        if bay then local _,_,spec=c.car() for i,m in ipairs(Motors) do if m==spec or m.id==spec.id then cars[1]=i break end end else for _,i in ipairs(c.garage()) do local m=Motors[i] if m and Tags.SPOT[m.asset] then cars[#cars+1]=i end end end
        if #cars==0 then c.say(bay and "ЭТОЙ МАШИНЕ НОМЕРА НЕ СТАВЯТ" or "У ВАС ПОКА НЕТ МАШИНЫ",nil,3) return end
        local drives=player:GetAttribute("NYDOwnDriving") if not bay then for k,i in ipairs(cars) do if Motors[i].id==drives then at=k end end end
        K.open=true K.bay=bay==true K.done=nil K.why=nil drawn=nil K.place() gui.Enabled=true field.Text=K.text[K.kind..K.mode] or "" K.draw() c.freeze(true) return true
    end
    function K.close() if not K.open then return end K.open=false gui.Enabled=false pcall(function() field:ReleaseFocus() end) c.freeze(false) K.left=os.clock() end
    workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(function() if K.open then K.place() end end)
    task.spawn(function() local e=c.store:WaitForChild("TagFeed",90) if e then e.OnClientEvent:Connect(function(op) if op=="desk" then K.show(false) end end) end end)
    function K.pins(out) local p=base.Position out[#out+1]={key="plates",icon="police",color=0x3F8CFF,name="PLATE OFFICE  •  НОМЕРА",x=p.X,z=p.Z} end
    -- ---------- three clerks behind the windows
    local clerks={} local folder=Instance.new("Folder") folder.Name="NYDClerks" folder.Parent=c.parent
    local function clerk(i)
        if clerks[i] or K.building or not G.driverPool then return end local f=game:GetService("ReplicatedStorage"):FindFirstChild("MidtownPeople") local l=f and f:GetChildren() or {} if #l==0 then return end K.building=true
        task.spawn(function() local ok,rec=pcall(G.driverPool.background,function(rest) return G.driverPool:figure(l[(i*3-1)%#l+1],rest) end) K.building=nil
            if ok and rec then for _,q in ipairs(rec.model:GetChildren()) do if q:IsA("Shirt") then q.Color3=rgb(0x5A7FC0) elseif q:IsA("Pants") then q.Color3=rgb(0x4A5160) end end rec.model.Name="Clerk"..i rec.model.Parent=folder clerks[i]=rec end end)
    end
    -- ---------- every frame
    function K.tick(dt)
        local t=os.clock() local cam=c.cam() local eye=cam.CFrame.Position local far=((eye-base.Position)*V(1,0,1)).Magnitude
        if far<260 then for i=1,3 do if not clerks[i] then clerk(i) end end
            if t>(K.poseAt or 0) then K.poseAt=t+.05 for i,rec in pairs(clerks) do local w=t*.9+i*2.1 G.driverPool:turn(rec,{Root=A(0,0,0),Waist=A(-.03,math.sin(w*.37)*.05,0),Neck=A(-.08+math.sin(w*.5)*.05,math.sin(w*.31)*.22,0),LeftHip=A(0,0,0),RightHip=A(0,0,0),LeftKnee=A(0,0,0),RightKnee=A(0,0,0),LeftAnkle=A(0,0,0),RightAnkle=A(0,0,0),
                LeftShoulder=A(.62+math.sin(w*1.3)*.04,0,-.12),RightShoulder=A(.66+math.sin(w*1.7)*.05,0,.12),LeftElbow=A(.95,0,0),RightElbow=A(.9,0,0),LeftWrist=A(0,0,0),RightWrist=A(0,0,0)}) G.driverPool:set(rec,mark("clerk"..i)*A(0,math.pi,0)*C(0,rec.lift,0)) if rec.model.Parent~=folder then rec.model.Parent=folder end end end
        elseif next(clerks) then for i,rec in pairs(clerks) do rec.model:Destroy() clerks[i]=nil end end
        local v,rig,spec=c.car() local b=mark("bay") local inside=false if t>(K.ownAt or 0) then K.ownAt=t+.4 G.tagOwn() end
        if not street.on and v and rig and spec and not c.hidden() then local q=b:PointToObjectSpace(V(v.x,b.Position.Y,v.z)) inside=abs(q.X)<5.6 and abs(q.Z)<10
            if inside and abs(v.speed)<1.2 and not K.open and not K.shut and player:GetAttribute("NYDOwnDriving")==spec.id then if (player:GetAttribute("Wanted") or 0)>0 then if t>(K.warnAt or 0) then K.warnAt=t+6 c.say("ВЫ В РОЗЫСКЕ  •  ЗДЕСЬ ПОЛИЦИЯ",nil,3) end else K.still=(K.still or 0)+dt if K.still>.45 then K.still=0 K.shut=true K.show(true) end end else K.still=0 end
            if not inside then K.shut=nil end end
        if K.open then
            if K.bay and (street.on or not inside) or not K.bay and ((not street.on) or far>70) or (player:GetAttribute("Wanted") or 0)>0 then K.close() return end
            if K.bay and v then v.speed=0 v.throttle=0 end
            if K.bay then -- the camera stands behind the car and looks at its plate
                local f=rig.body.PrimaryPart.CFrame local s=Tags.SPOT[spec.asset] local r=s and (s.r or s.f) local z=r and r[2] or 8 local side=z>0 and 1 or -1 local vp=cam.ViewportSize local tall=vp.X<vp.Y local sway=math.sin(t*.5)*.5
                local look=f*V(tall and 0 or 3.1,(r and r[1] or 2)+(tall and -1.4 or 0),z) local at=f*V((tall and 2.2 or 5)+sway,(r and r[1] or 2)+2.1,z+side*(tall and 11 or 9.4)) cam.CFrame=CFrame.lookAt(at,look) cam.Focus=C(look) cam.FieldOfView=tall and 62 or 50
            end
        end
    end
    return K
end
return Tags
