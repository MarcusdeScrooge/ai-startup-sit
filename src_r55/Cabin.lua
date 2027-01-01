-- R55 (Claude): the cabin seen from the driver's seat. Every car on sale has its own interior (tools_cabin/cabgen.py: one GLB per car,
-- asset "cab_<id>", measures in CabinData). It exists only while the cockpit camera is on: then the body keeps its painted skin and
-- bonnet, everything of its own inside is hidden and the cabin rides on the body frame. In all other views the cabin is out of the world.
local Cabin={}
local Data=require(script.Parent:WaitForChild("CabinData"))
local Works=require(script.Parent:WaitForChild("Works"))
local V,C,A=Vector3.new,CFrame.new,CFrame.Angles
local clamp,floor,abs,min,max,pi=math.clamp,math.floor,math.abs,math.min,math.max,math.pi
local M,F=Enum.Material,Enum.Font
local rgb=Color3.fromRGB
local function hex(n) return rgb(floor(n/65536)%256,floor(n/256)%256,n%256) end
local turnY=A(0,pi,0)
-- material, reflectance, transparency for each kind of mesh; the colour comes from the kit's own texture
local LOOK={leather={"Leather",0},soft={"Fabric",0},fabric={"Fabric",0},glove={"Leather",0},dark={"Plastic",0},gloss={"SmoothPlastic",.07},wood={"SmoothPlastic",.06},
    carbon={"SmoothPlastic",.08},metal={"Metal",.12},script={"Metal",.12},screen={"SmoothPlastic",.04},crystal={"Glass",.3,.25},mirror={"SmoothPlastic",.35},light={"Neon",0},star={"Neon",0},paint={"SmoothPlastic",.2},
    -- R80: the windscreen as the driver sees it: a pane, its black border and a sun band that fades out in six steps
    ws={"SmoothPlastic",.1,.90},frit={"SmoothPlastic",0},banda={"SmoothPlastic",.03,.50},bandb={"SmoothPlastic",.03,.60},bandc={"SmoothPlastic",.03,.70},bandd={"SmoothPlastic",.03,.79},bande={"SmoothPlastic",.03,.87},bandf={"SmoothPlastic",.03,.94}}
local SCREEN={ws=true,frit=true,banda=true,bandb=true,bandc=true,bandd=true,bande=true,bandf=true}
Cabin.DROPS,Cabin.RUNS="rbxassetid://98819583736633","rbxassetid://79043995369708" -- R93: rain on the windscreen
Cabin.DUST="rbxassetid://120119847086735" -- faint reflections, dust outside the wipers
-- ================================================================================================ drawing on the faces
local PX=460 -- pixels per stud on an instrument face
local function box(p,x,y,w,h,col,tr,round,rot,name)
    local f=Instance.new("Frame")
    if name then f.Name=name end
    f.AnchorPoint=Vector2.new(.5,.5) f.Position=UDim2.fromOffset(x,y) f.Size=UDim2.fromOffset(w,h)
    f.BackgroundColor3=col f.BackgroundTransparency=tr or 0 f.BorderSizePixel=0
    if rot then f.Rotation=rot end
    if round then local c=Instance.new("UICorner") c.CornerRadius=UDim.new(round>=1 and .5 or 0,round>=1 and 0 or floor(round*min(w,h))) c.Parent=f end
    f.Parent=p
    return f
end
local function ring(p,x,y,r,col,t,tr)
    local f=box(p,x,y,2*r,2*r,col,1,1)
    local s=Instance.new("UIStroke") s.Color=col s.Thickness=t s.Transparency=tr or 0 s.Parent=f
    return f
end
local function text(p,str,x,y,w,h,size,col,font,align)
    local l=Instance.new("TextLabel")
    l.AnchorPoint=Vector2.new(.5,.5) l.Position=UDim2.fromOffset(x,y) l.Size=UDim2.fromOffset(w,h) l.BackgroundTransparency=1 l.BorderSizePixel=0
    l.Text=str l.TextSize=size l.TextColor3=col l.Font=font or F.GothamMedium
    l.TextXAlignment=align or Enum.TextXAlignment.Center l.TextYAlignment=Enum.TextYAlignment.Center
    l.Parent=p
    return l
end
-- write a property only when it changes
local function put(o,k,v) if o[k]~=v then o[k]=v end end
local ICE,DIM,RED,AMBER,GREEN,BLUE=rgb(236,242,248),rgb(140,150,162),rgb(255,64,54),rgb(255,176,52),rgb(92,232,130),rgb(88,170,255)
-- a round instrument; a0..a1 in degrees clockwise from the top. Returns the setter for 0..1
local function dial(p,cx,cy,r,o)
    local a0,a1=o.a0 or -125,o.a1 or 125
    local ink=o.ink or ICE
    if o.face then box(p,cx,cy,2*r,2*r,o.face,o.facet or 0,1) end
    if o.rim then ring(p,cx,cy,r-1.5,o.rim,3) end
    local n,sub=o.n or 8,o.sub or 5
    local rt=r*(o.tick or .90)
    for i=0,n*sub do
        local u=i/(n*sub)
        local major=i%sub==0
        if major or r>46 then
            local a=math.rad(a0+(a1-a0)*u)
            local l=(major and .15 or .08)*r
            local red=o.red and u>=o.red-.001
            box(p,cx+math.sin(a)*(rt-l/2),cy-math.cos(a)*(rt-l/2),major and max(2,r*.026) or max(1.4,r*.013),l,red and RED or ink,major and 0 or .35,nil,math.deg(a))
        end
    end
    if o.label then
        for i=0,n do
            local s=o.label(i)
            if s then local a=math.rad(a0+(a1-a0)*i/n) text(p,s,cx+math.sin(a)*rt*.70,cy-math.cos(a)*rt*.70,r*.5,r*.3,r*(o.num or .17),o.red and i/n>=o.red-.001 and RED or ink,o.font) end
        end
    end
    if o.unit then text(p,o.unit,cx,cy+r*(o.unity or .40),r*1.2,r*.2,r*.115,o.unitink or DIM,o.font) end
    local hand=box(p,cx,cy,2*r,2*r,ink,1,nil,a0,"Needle")
    box(hand,r+1.6,r*.62,max(3.2,r*.051),r*.92,rgb(6,10,14),.56,.5)
    box(hand,r,r*.60,max(2.4,r*(o.nw or .035)),r*.92,o.needle or AMBER,0,.5)
    box(p,cx,cy,r*(o.hub or .22),r*(o.hub or .22),o.cap or rgb(38,40,44),0,1)
    ring(p,cx,cy,r*(o.hub or .22)*.48,rgb(166,173,179),max(1,r*.012),.32)
    local last
    return function(u)
        local d=floor((a0+(a1-a0)*clamp(u,0,1.02))*2+.5)/2
        if d~=last then last=d hand.Rotation=d end
    end
end
-- segments along an arc or a line, lit up to a share
local function segs(p,n,at,w,h,col,red,off)
    local list,last={},0
    for i=1,n do local u=(i-.5)/n local x,y,rot=at(u) list[i]=box(p,x,y,w,h,(red and u>=red) and RED or col,off or .84,nil,rot) end
    return function(u)
        local k=floor(clamp(u,0,1)*n+.5)
        if k==last then return end
        for i=min(k,last)+1,max(k,last) do list[i].BackgroundTransparency=i<=k and 0 or (off or .84) end
        last=k
    end
end
local function arc(cx,cy,r,a0,a1) return function(u) local a=math.rad(a0+(a1-a0)*u) return cx+math.sin(a)*r,cy-math.cos(a)*r,math.deg(a) end end
-- warning lamps: headlights, handbrake, engine, temperature
local function lamps(p,x,y,s,gap)
    local L={}
    local function group(i,draw) local g=box(p,x+(i-1)*gap,y,s,s,ICE,1) draw(g) L[i]=g end
    group(1,function(g) box(g,s*.62,s*.5,s*.42,s*.62,GREEN,0,.45) for k=-1,1 do box(g,s*.18,s*(.5+k*.22),s*.30,s*.09,GREEN,0,nil,-8) end end)
    group(2,function(g) ring(g,s*.5,s*.5,s*.36,RED,s*.09) text(g,"!",s*.5,s*.5,s,s,s*.62,RED,F.GothamBold) end)
    group(3,function(g) box(g,s*.5,s*.56,s*.62,s*.42,AMBER,0,.2) box(g,s*.5,s*.26,s*.34,s*.12,AMBER) box(g,s*.10,s*.56,s*.10,s*.30,AMBER) box(g,s*.90,s*.56,s*.10,s*.34,AMBER) end)
    group(4,function(g) box(g,s*.5,s*.36,s*.13,s*.56,RED,0,.5) box(g,s*.5,s*.70,s*.30,s*.30,RED,0,1) for k=0,2 do box(g,s*.70,s*(.18+k*.15),s*.18,s*.07,RED) end end)
    return function(light,brake,engine,temp)
        put(L[1],"Visible",light) put(L[2],"Visible",brake) put(L[3],"Visible",engine) put(L[4],"Visible",temp)
    end
end
local function scaleOf(spec)
    local top=math.ceil((spec.top+15)/20)*20
    local step=top>240 and 40 or 20
    top=math.ceil(top/step)*step
    local rev=math.ceil(spec.red/1000+.6)
    return top,top/step,step,rev,spec.red/1000/rev
end
-- Each face is a function (parent, w, h, spec, data) that returns set(state)
local FACE={}
local function speedDial(p,x,y,r,spec,o)
    local top,n,step=scaleOf(spec)
    local q=table.clone(o) q.n=n q.sub=step==40 and 4 or 2 q.label=function(i) return (n>9 and i%2==1) and nil or tostring(i*step) end q.unit=o.unit~=false and "КМ/Ч" or nil
    local f=dial(p,x,y,r,q)
    return function(s) f(s.speed/top) end
end
local function revDial(p,x,y,r,spec,o)
    local _,_,_,rev,red=scaleOf(spec)
    local q=table.clone(o) q.n=rev q.sub=5 q.red=red q.label=function(i) return tostring(i) end q.unit=o.unit~=false and "ОБ/МИН x1000" or nil
    local f=dial(p,x,y,r,q)
    return function(s) f(s.rpm*spec.red/1000/rev) end
end
local function smallDial(p,x,y,r,o,key,a,b)
    local q=table.clone(o) q.n=4 q.sub=1 q.a0,q.a1=-60,60 q.num=.24 q.nw=.06 q.label=function(i) return i==0 and a or i==4 and b or nil end q.unit=nil
    local f=dial(p,x,y,r,q)
    return function(s) f(s[key]) end
end
local function all(list) return function(s) for _,f in ipairs(list) do f(s) end end end
-- luxury: two pale faces with black figures, a quiet window between them
local function lux(face,ink,needle,num)
    return function(p,w,h,spec)
        box(p,w/2,h/2,w,h,rgb(20,21,24),0,.18)
        local r=h*.46
        local o={face=face,ink=ink,needle=needle,rim=rgb(196,190,178),cap=rgb(196,190,178),font=num,unitink=ink,hub=.16,nw=.028}
        local x=r+h*.05
        local L={speedDial(p,x,h/2,r,spec,o),revDial(p,w-x,h/2,r,spec,o)}
        local gear=text(p,"N",w/2,h*.36,h*.6,h*.36,h*.34,ICE,num)
        local digits=text(p,"0",w/2,h*.64,h*.8,h*.18,h*.15,ICE,num)
        text(p,"КМ/Ч",w/2,h*.76,h*.8,h*.1,h*.065,DIM)
        local lamp=lamps(p,w/2-h*.21,h*.12,h*.10,h*.14)
        L[#L+1]=function(s) put(gear,"Text",s.gear) put(digits,"Text",s.digits) lamp(s.light,s.brake,s.engine,s.hot) end
        return all(L)
    end
end
FACE.lux=lux(rgb(240,233,216),rgb(38,30,24),rgb(176,40,32),F.Garamond)
FACE.lux2=lux(rgb(28,44,78),rgb(238,240,244),rgb(236,240,246),F.Garamond)
-- a full digital panel: two arcs, the big speed in the middle
function FACE.suv(p,w,h,spec,d)
    box(p,w/2,h/2,w,h,rgb(12,15,20),0,.12)
    local _,_,_,rev,red=scaleOf(spec)
    local r=h*.43
    local x=r+h*.10
    local glow=hex(d.amb or 0xCFE6FF)
    local revs=segs(p,36,arc(x,h*.52,r,-130,130),h*.022,h*.07,glow,red)
    local gear=text(p,"N",x,h*.47,r*1.2,h*.36,h*.36,ICE,F.GothamBold)
    local rpm=text(p,"0",x,h*.70,r*1.4,h*.1,h*.085,DIM)
    local top=scaleOf(spec)
    local sp=segs(p,36,arc(w-x,h*.52,r,-130,130),h*.022,h*.07,glow)
    local fuel=text(p,"",w-x,h*.47,r*1.4,h*.12,h*.12,ICE,F.GothamBold)
    text(p,"ТОПЛИВО",w-x,h*.60,r*1.4,h*.1,h*.07,DIM)
    local digits=text(p,"0",w/2,h*.46,w*.34,h*.42,h*.42,ICE,F.GothamBold)
    text(p,"КМ/Ч",w/2,h*.71,w*.3,h*.12,h*.095,DIM)
    local lamp=lamps(p,w/2-h*.24,h*.13,h*.11,h*.16)
    return function(s)
        revs(s.rpm*spec.red/1000/rev) sp(s.speed/top) put(digits,"Text",s.digits) put(gear,"Text",s.gear) put(rpm,"Text",tostring(floor(s.rpm*spec.red/100)*100)) put(fuel,"Text",tostring(floor(s.fuel*100)).."%")
        lamp(s.light,s.brake,s.engine,s.hot)
    end
end
-- sports digital: a wide rev band over the speed
function FACE.sport(p,w,h,spec,d)
    box(p,w/2,h/2,w,h,rgb(14,15,18),0,.12)
    local _,_,_,rev,red=scaleOf(spec)
    local glow=hex(d.amb or 0xFFFFFF)
    local function at(u) local x=w*(.06+.88*u) local k=(u-.5)*2 return x,h*(.155+.10*k*k),k*7 end
    local revs=segs(p,46,at,w*.013,h*.15,glow,red)
    for i=0,rev do local x,y=at(i/rev) text(p,tostring(i),x,y+h*.155,h*.2,h*.12,h*.10,i/rev>=red-.001 and RED or DIM,F.GothamBold) end
    local digits=text(p,"0",w/2,h*.60,w*.42,h*.44,h*.46,ICE,F.GothamBold)
    text(p,"КМ/Ч",w/2,h*.88,w*.3,h*.12,h*.09,DIM)
    box(p,w*.20,h*.66,h*.40,h*.44,glow,.86,.16)
    local gear=text(p,"N",w*.20,h*.66,h*.5,h*.4,h*.36,ICE,F.GothamBold)
    local fuel=segs(p,8,function(u) return w*(.70+.24*u),h*.60 end,w*.022,h*.07,ICE)
    local temp=segs(p,8,function(u) return w*(.70+.24*u),h*.78 end,w*.022,h*.07,ICE,.8)
    text(p,"ТОПЛИВО",w*.82,h*.50,w*.28,h*.1,h*.07,DIM) text(p,"ТЕМП.",w*.82,h*.69,w*.28,h*.1,h*.07,DIM)
    local lamp=lamps(p,w*.74,h*.91,h*.11,h*.16)
    return function(s)
        revs(s.rpm*spec.red/1000/rev) put(digits,"Text",s.digits) put(gear,"Text",s.gear) fuel(s.fuel) temp(s.temp) lamp(s.light,s.brake,s.engine,s.hot)
    end
end
-- round gauges in their own pods; what sits where depends on the car
local function pods(o,roles,extra)
    return function(p,w,h,spec,d)
        local L={}
        local tubes=d.tubes or {{-.3,0,.25},{.3,0,.25}}
        for i,t in ipairs(tubes) do
            local x,y,r=w/2+t[1]*PX,h/2-t[2]*PX,t[3]*PX*.95
            local role=roles[i]
            if role=="speed" then L[#L+1]=speedDial(p,x,y,r,spec,o)
            elseif role=="revs" then L[#L+1]=revDial(p,x,y,r,spec,o)
            elseif role=="fuel" then L[#L+1]=smallDial(p,x,y,r,o,"fuel","0","1") text(p,"ТОПЛИВО",x,y+r*.52,r*2,r*.3,r*.20,o.unitink or DIM,o.font)
            elseif role=="temp" then L[#L+1]=smallDial(p,x,y,r,o,"temp","C","H") text(p,"ВОДА",x,y+r*.52,r*2,r*.3,r*.20,o.unitink or DIM,o.font)
            elseif role=="oil" then L[#L+1]=smallDial(p,x,y,r,o,"oil","0","8") text(p,"МАСЛО",x,y+r*.52,r*2,r*.3,r*.20,o.unitink or DIM,o.font) end
            if extra==i then
                local g=text(p,"N",x,y+r*.66,r,r*.3,r*.26,ICE,F.GothamBold)
                local n=text(p,"0",x,y-r*.34,r*1.2,r*.3,r*.24,ICE,F.GothamBold)
                L[#L+1]=function(s) put(g,"Text",s.gear) put(n,"Text",s.digits) end
            end
            if role=="speed" or (role=="revs" and extra==i) then
                if not L.lamp then local s=r*.16 L.lamp=lamps(p,x-s*1.95,y+r*.84,s,s*1.3) local f=L.lamp L[#L+1]=function(q) f(q.light,q.brake,q.engine,q.hot) end end
            end
        end
        return all(L)
    end
end
local BLACK=rgb(18,19,22)
FACE.five=pods({face=BLACK,ink=ICE,needle=rgb(236,72,40)},{"oil","speed","revs","temp","fuel"},3)
FACE.muscle=pods({face=rgb(24,26,30),ink=ICE,needle=rgb(255,132,40),font=F.GothamBold},{"fuel","speed","revs","temp"},3)
FACE.classic=pods({face=rgb(22,21,20),ink=rgb(236,226,204),needle=rgb(232,92,36),unitink=rgb(170,160,140),font=F.SourceSansBold},{"fuel","speed","revs","temp"})
FACE.italian=pods({face=rgb(20,20,20),ink=rgb(240,236,224),needle=rgb(250,196,60),unitink=rgb(176,170,156),font=F.SourceSansBold},{"revs","speed"})
FACE.hyper=pods({face=rgb(16,20,19),ink=ICE,needle=rgb(110,232,170)},{"temp","revs","fuel"},2)
-- hot hatch: a bright rev counter and figures beside it
function FACE.hatch(p,w,h,spec)
    box(p,w/2,h/2,w,h,rgb(16,17,20),0,.12)
    local r=h*.47
    local set=revDial(p,w*.5,h*.5,r,spec,{face=rgb(178,34,34),ink=ICE,needle=ICE,unit=false,num=.18})
    local digits=text(p,"0",w*.17,h*.46,w*.30,h*.36,h*.34,ICE,F.GothamBold) text(p,"КМ/Ч",w*.17,h*.70,w*.3,h*.1,h*.085,DIM)
    local gear=text(p,"N",w*.83,h*.40,w*.2,h*.4,h*.38,ICE,F.GothamBold)
    local fuel=segs(p,8,function(u) return w*(.72+.22*u),h*.74 end,w*.020,h*.07,ICE)
    local lamp=lamps(p,w*.07,h*.14,h*.11,h*.16)
    return function(s) set(s) put(digits,"Text",s.digits) put(gear,"Text",s.gear) fuel(s.fuel) lamp(s.light,s.brake,s.engine,s.hot) end
end
-- race car: shift lights, one huge gear, temperatures
function FACE.race(p,w,h,spec)
    box(p,w/2,h/2,w,h,rgb(10,12,14),0,.06)
    local n,list,last=12,{},-1
    for i=1,n do list[i]=box(p,w*(.08+.84*(i-.5)/n),h*.11,h*.105,h*.105,i>9 and BLUE or i>6 and RED or i>3 and AMBER or GREEN,.86,1) end
    local gear=text(p,"N",w*.5,h*.57,w*.3,h*.66,h*.66,rgb(255,214,64),F.GothamBold)
    local digits=text(p,"0",w*.20,h*.42,w*.36,h*.3,h*.28,ICE,F.GothamBold) text(p,"КМ/Ч",w*.20,h*.60,w*.3,h*.1,h*.08,DIM)
    local rpm=text(p,"0",w*.80,h*.42,w*.36,h*.24,h*.20,ICE,F.GothamBold) text(p,"ОБ/МИН",w*.80,h*.60,w*.3,h*.1,h*.08,DIM)
    local water=text(p,"",w*.20,h*.84,w*.36,h*.14,h*.12,GREEN,F.GothamBold)
    local lamp=lamps(p,w*.70,h*.85,h*.12,h*.17)
    return function(s)
        local k=floor(clamp((s.rpm-.45)/.5,0,1)*n+.5)
        if k~=last then for i,b in ipairs(list) do put(b,"BackgroundTransparency",i<=k and 0 or .86) end last=k end
        put(gear,"Text",s.gear) put(digits,"Text",s.digits) put(rpm,"Text",tostring(floor(s.rpm*spec.red/100)*100))
        put(water,"Text","ВОДА "..(78+floor(s.temp*40)).."°") put(water,"TextColor3",s.hot and RED or GREEN) lamp(s.light,s.brake,s.engine,s.hot)
    end
end
-- electric and hybrid: figures on dark glass, power to the right, charge to the left
local function ev(charge)
    return function(p,w,h,spec,d)
        box(p,w/2,h/2,w,h,rgb(10,14,18),0,.14)
        local glow=hex(d.amb or 0x58D8FF)
        local digits=text(p,"0",w*.5,h*.46,w*.4,h*.56,h*.56,ICE,F.GothamMedium) text(p,"КМ/Ч",w*.5,h*.80,w*.3,h*.12,h*.10,DIM)
        local power=segs(p,26,function(u) return w*(.66+.29*u),h*.50 end,w*.0075,h*.20,glow,.9)
        text(p,"МОЩНОСТЬ",w*.805,h*.74,w*.3,h*.12,h*.085,DIM)
        local gear=text(p,"P",w*.11,h*.46,w*.14,h*.4,h*.36,glow,F.GothamBold)
        local fill=box(p,w*.25,h*.50,w*.13,h*.20,DIM,.7,.2) local bar=box(fill,0,h*.10,w*.13,h*.20,glow,0,.2) bar.AnchorPoint=Vector2.new(0,.5)
        text(p,charge,w*.25,h*.74,w*.3,h*.12,h*.085,DIM)
        local lamp=lamps(p,w*.70,h*.22,h*.13,h*.19)
        return function(s)
            put(digits,"Text",s.digits) power(s.power) put(gear,"Text",s.gear) put(bar,"Size",UDim2.fromOffset(floor(w*.13*s.fuel),floor(h*.20))) lamp(s.light,s.brake,s.engine,s.hot)
        end
    end
end
FACE.ev=ev("ЗАРЯД") FACE.ev2=ev("ТОПЛИВО")
Cabin.FACE=FACE
-- the screen in the middle: what plays, the hour, where we are going
-- One source of telemetry for native dashboards and imported cockpit kits.
function Cabin.readout(s,v,spec,night,lock)
    local speed=abs(v.speed or 0)
    local b=v.ballistic
    s.speed=speed s.digits=tostring(floor(speed+.5))
    s.rpm=v.failed and 0 or clamp(v.rpm or 0,0,1.05)
    s.gear=(v.speed or 0)<-.6 and "R" or speed<1 and (spec.electric and "P" or "N") or spec.electric and "D" or tostring(v.gear or 1)
    s.power=clamp(abs(v.throttle or 0)*(.35+.65*min(1,speed/40)),0,1)
    s.fuel=max(.1,1-.9*min(1,((v.distance or 0)-(v.fuelAt or -70000))/170000)) -- R169: see module Fuel
    s.temp=clamp(.46+(v.temp or 0)*.6,0,1)
    s.oil=clamp(.30+.45*s.rpm-(v.engine or 0)*.25,0,1)
    s.light=night==true s.brake=lock==true or speed<.5 or v.brake==true
    s.engine=(v.engine or 0)>.25 or v.failed==true or (b~=nil and b.motor>0)
    s.hot=(v.temp or 0)>.45 or (v.radiator or 0)>.45
    s.warning=v.failed and "STOP" or s.hot and "TEMP" or b and b.count>0 and "TYRE"
        or s.engine and "CHECK" or v.abs and "ABS" or v.tc and "TC" or ""
    s.lost=b and b.loss or 0
    return s
end

-- Existing centre display only. Audio and route information retain priority
-- during normal driving. The service page displays measured chassis state.
local function servicePage(p,w,h,accent)
    local panel=box(p,w*.5,h*.5,w,h,rgb(9,15,21),0,.05,nil,"DriveMonitor")
    panel.Visible=false panel.ZIndex=4
    local u=min(w*.62,h)
    local aqua=rgb(117,222,210)
    local title=text(panel,"DRIVE",w*.23,h*.135,w*.38,h*.19,u*.125,aqua,F.GothamBold,Enum.TextXAlignment.Left)
    local clock=text(panel,"",w*.80,h*.135,w*.32,h*.19,u*.126,ICE,F.GothamBold,Enum.TextXAlignment.Right)
    box(panel,w*.5,h*.26,w*.90,2,accent,.37)
    local num=text(panel,"0",w*.26,h*.54,w*.47,h*.43,u*.38,ICE,F.GothamBold)
    text(panel,"КМ/Ч",w*.26,h*.82,w*.42,h*.15,u*.105,DIM,F.GothamBold)
    local bars={}
    for i,name in ipairs({"ТЯГА","ТЕМП."}) do
        local y=h*(.41+(i-1)*.32)
        text(panel,name,w*.67,y,w*.27,h*.15,u*.098,DIM,F.GothamBold,Enum.TextXAlignment.Left)
        local bg=box(panel,w*.737,y+h*.104,w*.40,h*.052,rgb(44,59,68),0,.28)
        bars[i]=box(bg,0,0,w*.40,h*.052,aqua,0,.28)
        bars[i].AnchorPoint=Vector2.zero
    end
    local gear=text(panel,"N",w*.90,h*.41,w*.14,h*.17,u*.14,ICE,F.GothamBold)
    local flag=text(panel,"",w*.849,h*.73,w*.205,h*.15,u*.104,AMBER,F.GothamBold)
    return function(s)
        local warning=s.warning or ""
        local critical=warning=="TYRE" or warning=="CHECK" or warning=="STOP" or warning=="TEMP"
        local active=critical or not (s.route or s.playing)
        put(panel,"Visible",active)
        if not active then return end
        put(title,"Text",critical and "СЕРВИС" or "DRIVE")
        put(title,"TextColor3",critical and AMBER or aqua)
        put(clock,"Text",s.clock or "")
        put(num,"Text",s.digits) put(gear,"Text",s.gear)
        put(flag,"Text",warning)
        put(bars[1],"Size",UDim2.fromScale(clamp((s.power or 0)*(1-(s.lost or 0)),0,1),1))
        put(bars[2],"Size",UDim2.fromScale(s.temp or 0,1))
        put(bars[2],"BackgroundColor3",s.hot and RED or aqua)
    end
end
function Cabin.screen(p,w,h,d,style)
    local glow=hex(d.amb or 0xE8EDF2)
    if style=="radio" then
        box(p,w/2,h/2,w,h,rgb(30,26,16),0,.1)
        local ink=rgb(255,190,92)
        local clock=text(p,"",w*.86,h*.5,w*.25,h*.7,h*.40,ink,F.SourceSansBold)
        local track=text(p,"",w*.36,h*.5,w*.64,h*.7,h*.38,ink,F.SourceSansBold,Enum.TextXAlignment.Left) track.TextTruncate=Enum.TextTruncate.AtEnd
        return function(s) put(clock,"Text",s.clock) put(track,"Text",s.track) end
    end
    box(p,w/2,h/2,w,h,rgb(16,20,26),0,.06)
    local u=min(h,w*.62)
    box(p,w/2,h*.02+u*.09,w,u*.18,glow,.90)
    local clock=text(p,"",w-u*.30,u*.11,u*.5,u*.16,u*.13,ICE,F.GothamBold)
    text(p,"NYD",u*.24,u*.11,u*.4,u*.16,u*.10,DIM,F.GothamBold)
    local service=servicePage(p,w,h,glow)
    local art=box(p,u*.42,h*.56,u*.52,u*.52,glow,.12,.12)
    local bars={} for i=1,5 do bars[i]=box(art,u*(.06+.08*i),u*.26,u*.045,u*(.12+.06*(i%3)),rgb(16,20,26),0,.5) end
    local x0=u*.80
    local tw=w-x0-u*.10
    local head=text(p,"МУЗЫКА",x0+tw/2,h*.56-u*.19,tw,u*.12,u*.085,glow,F.GothamBold,Enum.TextXAlignment.Left)
    local track=text(p,"",x0+tw/2,h*.56,tw,u*.26,u*.115,ICE,F.GothamBold,Enum.TextXAlignment.Left) track.TextWrapped=true track.TextTruncate=Enum.TextTruncate.AtEnd
    local line=box(p,x0+tw/2,h*.56+u*.22,tw,u*.022,DIM,.6,.5) local run=box(line,0,u*.011,tw,u*.022,glow,0,.5) run.AnchorPoint=Vector2.new(0,.5)
    return function(s)
        service(s)
        if not s.route and not s.playing then return end
        put(clock,"Text",s.clock) put(track,"Text",s.track) put(head,"Text",s.route and "МАРШРУТ" or "МУЗЫКА") put(run,"Size",UDim2.fromOffset(max(2,floor(tw*s.played)),max(2,floor(u*.022))))
        for i,b in ipairs(bars) do put(b,"Size",UDim2.fromOffset(floor(u*.045),floor(u*(s.playing and .10+.24*abs(math.sin(s.beat*1.7+i*1.9)) or .06)))) end
    end
end
-- the clock on the dash of the big saloons
function Cabin.clock(p,w,h,style)
    local dark=style=="lux2"
    local ink=dark and ICE or rgb(40,32,26)
    box(p,w/2,h/2,w,h,dark and rgb(28,44,78) or rgb(240,233,216),0,1)
    for i=0,11 do local a=i*pi/6 box(p,w/2+math.sin(a)*w*.41,h/2-math.cos(a)*w*.41,i%3==0 and 3 or 1.6,w*(i%3==0 and .11 or .07),ink,0,nil,i*30) end
    local function hand(l,t) local f=box(p,w/2,h/2,w,h,ink,1) box(f,w/2,h/2-l*w/2,t,l*w,ink,0,.5) return f end
    local hh,mm=hand(.24,w*.035),hand(.36,w*.022)
    box(p,w/2,h/2,w*.07,w*.07,ink,0,1)
    return function(s) local a,b=string.match(s.clock,"(%d+):(%d+)") if a then put(hh,"Rotation",(tonumber(a)%12)*30+tonumber(b)*.5) put(mm,"Rotation",tonumber(b)*6) end end
end
-- a mirror: sky, houses, road and the cars behind as simple shapes (the engine cannot draw a second picture)
function Cabin.mirror(p,w,h,side)
    local sky=box(p,w/2,h/2,w,h,rgb(170,196,222),0,.24)
    local g=Instance.new("UIGradient") g.Rotation=90 g.Parent=sky
    local hy=h*.47
    local ground=box(p,w/2,(hy+h)/2,w,h-hy,rgb(92,96,102),0)
    local houses={}
    for i=1,9 do
        local q=(i-5)/4
        local bw=w*.12
        if abs(q)>.2 then local bh=h*(.10+.34*abs(q)^1.4)*(1+.25*math.sin(i*2.4)) houses[#houses+1]=box(p,w/2+q*w*.5,hy-bh/2,bw,bh,rgb(126,124,126),0) end
    end
    local vx=w*(side==0 and .5 or side<0 and .30 or .70)
    local lines={}
    for _,q in ipairs({-.30,.30}) do local x1=vx+q*w local dx,dy=x1-vx,h-hy lines[#lines+1]=box(p,vx+dx/2,hy+dy/2,h*.014,math.sqrt(dx*dx+dy*dy),rgb(214,214,206),.35,nil,-math.deg(math.atan2(dx,dy))) end
    local cars={}
    for i=1,3 do
        local f=box(p,0,0,40,24,rgb(60,66,76),0,.22) f.Visible=false
        local glass=box(f,20,7,30,9,rgb(26,32,40),0,.2)
        local a,b=box(f,7,15,6,4,rgb(240,244,250),0,1),box(f,33,15,6,4,rgb(240,244,250),0,1)
        cars[i]={f=f,glass=glass,a=a,b=b}
    end
    local tone=-1
    return function(near,night)
        local t=floor(night*8+.5)
        if t~=tone then
            tone=t local k=t/8
            g.Color=ColorSequence.new(rgb(112,158,214):Lerp(rgb(10,14,34),k),rgb(226,234,240):Lerp(rgb(58,46,74),k))
            sky.BackgroundColor3=Color3.new(1,1,1) ground.BackgroundColor3=rgb(104,108,114):Lerp(rgb(30,30,38),k)
            for i,b in ipairs(houses) do b.BackgroundColor3=rgb(146-i*4,138-i*2,132):Lerp(rgb(34,32,46),k) end
        end
        for i,c in ipairs(cars) do
            local n=near[i]
            local on=n~=nil
            local x,s=0,0
            if on then s=clamp(h*7.5/n.d,h*.10,h*1.1) x=vx+n.x/n.d*w*(side==0 and 1.1 or .9) on=x>s*.3 and x<w-s*.3 end
            put(c.f,"Visible",on)
            if on then
                s=floor(s) x=floor(x)
                put(c.f,"Position",UDim2.fromOffset(x,floor(hy+s*.26))) put(c.f,"Size",UDim2.fromOffset(s,floor(s*.66))) put(c.f,"BackgroundColor3",n.c)
                put(c.glass,"Position",UDim2.fromOffset(floor(s*.5),floor(s*.17))) put(c.glass,"Size",UDim2.fromOffset(floor(s*.74),floor(s*.24)))
                local q=floor(s*(night>.5 and .20 or .13)) 
                for j,b in ipairs({c.a,c.b}) do put(b,"Position",UDim2.fromOffset(floor(s*(j==1 and .17 or .83)),floor(s*.42))) put(b,"Size",UDim2.fromOffset(q,q)) end
            end
        end
    end
end
-- ================================================================================================ the kit
local SOURCE_PANEL={
r63_sirocco={kit="r63_sirocco_v3",anchor="SI01_ffffff",faces={
{name="SiroccoDigital",p={-1.35,2.8625,-2.9508},s={.66,.171},slope={.00086,-.27255},style="sirocco"}}},
r63_velaro={kit="r63_velaro_v3",anchor="SI01_ffffff",faces={
{name="VelaroTach",p={-1.23,2.93,-3.033},s={.37,.37},slope={0,-.1741},style="velaroTach"},
{name="VelaroSpeed",p={-1.6943,2.8253,-2.976},s={.38,.26},slope={0,-.169},style="speed"},
{name="VelaroGear",p={-.7653,2.8253,-2.976},s={.38,.26},slope={0,-.169},style="gear"}}},
taxi={kit="taxi_t3",anchor="SI32_ffffff",eye={-1.51127,4.0,-.2},helm="HI0_ffffff",faces={
{name="CrownSpeed",p={-1.88,3.18,-2.083},s={.32,.26},slope={0,0},style="taxiSpeed"},
{name="CrownTach",p={-1.14,3.18,-2.083},s={.32,.26},slope={0,0},style="taxiTach"}}},
police={kit="police_t3",anchor="SI32_ffffff",eye={-1.488503,3.939745,-.196986},helm="HI0_ffffff",faces={
{name="CrownSpeed",p={-1.85167780,3.13209330,-2.05161961},s={0.31517920,0.25608310},slope={0,0},style="taxiSpeed"},
{name="CrownTach",p={-1.12282590,3.13209330,-2.05161961},s={0.31517920,0.25608310},slope={0,0},style="taxiTach"}}},
r64_vxr={kit="r64_vxr_v3",anchor="SI01_ffffff",faces={
{name="VXRSpeed",p={-1.4,2.91,-2.131},s={.34,.14},slope={.052,.027},style="vxrSpeed"},
{name="VXRRev",p={-1.67,2.81,-2.1028},s={.19,.13},slope={-.2145,.0571},style="vxrRPM"},
{name="VXRGear",p={-1.085,2.81,-2.0708},s={.20,.13},slope={.2638,.04275},style="vxrGear"}}},
}
local sourceFace={}
local function named(o,n)o.Name=n return o end
local function sourceText(p,n,str,x,y,w,h,size,col,font)
return named(text(p,str,x,y,w,h,size,col,font),n)
end
local function numeralRPM(s,spec)return tostring(floor(s.rpm*spec.red/100+.5)*100)end
local DARKFACE=rgb(7,12,16)local BRIGHT=rgb(247,248,255)local COOL=rgb(122,224,235)
function sourceFace.sirocco(p,w,h,spec)
box(p,w*.5,h*.5,w,h,DARKFACE,0,.10)
local _,_,_,rev,red=scaleOf(spec)
local bars=segs(p,25,function(u)return w*(.06+.88*u),h*.13 end,w*.028,h*.15,COOL,red,.87)
local rpm=sourceText(p,"RPM","0",w*.84,h*.41,w*.29,h*.38,h*.32,COOL,F.GothamBold)
local speed=sourceText(p,"Speed","0",w*.25,h*.62,w*.40,h*.65,h*.60,BRIGHT,F.GothamBold)
local gear=sourceText(p,"Gear","N",w*.55,h*.61,w*.25,h*.61,h*.57,BRIGHT,F.GothamBold)
text(p,"KM/H",w*.25,h*.91,w*.35,h*.15,h*.14,DIM,F.GothamBold)
text(p,"RPM",w*.84,h*.65,w*.25,h*.15,h*.13,DIM,F.GothamBold)
local lamp=lamps(p,w*.72,h*.80,h*.14,h*.18)
return function(s)bars(s.rpm*spec.red/1000/rev)put(speed,"Text",s.digits)put(gear,"Text",s.gear)put(rpm,"Text",numeralRPM(s,spec))lamp(s.light,s.brake,s.engine,s.hot)end
end
function sourceFace.velaroTach(p,w,h,spec)
local r=min(w,h)*.47
return revDial(p,w*.5,h*.5,r,spec,{face=rgb(228,184,47),ink=rgb(22,18,14),rim=rgb(52,42,20),needle=rgb(220,36,33),cap=rgb(46,34,24),font=F.GothamBold,num=.22,nw=.055,hub=.19,unit=false,a0=-125,a1=125})
end
function sourceFace.speed(p,w,h)
box(p,w*.5,h*.5,w,h,DARKFACE,0,.06)
local speed=sourceText(p,"Speed","0",w*.5,h*.46,w*.86,h*.68,h*.55,BRIGHT,F.GothamBold)
text(p,"KM/H",w*.5,h*.84,w*.80,h*.20,h*.17,DIM,F.GothamBold)
return function(s)put(speed,"Text",s.digits)end
end
function sourceFace.gear(p,w,h,spec)
box(p,w*.5,h*.5,w,h,DARKFACE,0,.06)
local gear=sourceText(p,"Gear","N",w*.5,h*.34,w*.8,h*.60,h*.53,BRIGHT,F.GothamBold)
local rpm=sourceText(p,"RPM","0",w*.5,h*.75,w*.9,h*.28,h*.26,COOL,F.GothamBold)
local lamp=lamps(p,w*.17,h*.93,h*.09,w*.22)
return function(s)put(gear,"Text",s.gear)put(rpm,"Text",numeralRPM(s,spec))lamp(s.light,s.brake,s.engine,s.hot)end
end
function sourceFace.vxrSpeed(p,w,h)
box(p,w*.5,h*.5,w,h,DARKFACE,0,.08)
text(p,"SPEED  •  KM/H",w*.5,h*.18,w*.95,h*.22,h*.19,COOL,F.GothamBold)
local speed=sourceText(p,"Speed","0",w*.5,h*.65,w*.92,h*.65,h*.58,BRIGHT,F.GothamBold)
return function(s)put(speed,"Text",s.digits)end
end
function sourceFace.vxrRPM(p,w,h,spec)
box(p,w*.5,h*.5,w,h,DARKFACE,0,.08)
local _,_,_,rev,red=scaleOf(spec)
local bar=segs(p,11,function(u)return w*(.08+.84*u),h*.32 end,w*.067,h*.16,COOL,red,.85)
local rpm=sourceText(p,"RPM","0",w*.5,h*.73,w*.94,h*.51,h*.41,BRIGHT,F.GothamBold)
return function(s)bar(s.rpm*spec.red/1000/rev)put(rpm,"Text",numeralRPM(s,spec))end
end
function sourceFace.vxrGear(p,w,h)
box(p,w*.5,h*.5,w,h,DARKFACE,0,.08)
text(p,"GEAR",w*.5,h*.13,w*.8,h*.23,h*.19,COOL,F.GothamBold)
local gear=sourceText(p,"Gear","N",w*.5,h*.63,w*.95,h*.70,h*.61,BRIGHT,F.GothamBold)
return function(s)put(gear,"Text",s.gear)end
end
local function crownDial(p,w,h,spec,tach)
local r=min(w,h)*.47
local o={face=rgb(15,18,22),ink=rgb(235,240,230),rim=rgb(95,99,104),needle=rgb(248,89,55),cap=rgb(38,40,44),num=.164,nw=.044,hub=.18,unit=false,font=F.SourceSansBold,a0=-112,a1=112}
local set=tach and revDial(p,w*.5,h*.5,r,spec,o)or speedDial(p,w*.5,h*.5,r,spec,o)
local digits=sourceText(p,tach and "RPM"or "Speed","0",w*.5,h*.737,r*1.24,h*.19,h*(tach and .16 or .19),BRIGHT,F.GothamBold)
local gear=tach and sourceText(p,"Gear","N",w*.5,h*.881,r*1.15,h*.134,h*.134,COOL,F.GothamBold)or nil
if not tach then text(p,"KM/H",w*.5,h*.875,r*1.4,h*.11,h*.105,DIM,F.GothamBold)end
return function(s)set(s)put(digits,"Text",tach and numeralRPM(s,spec)or s.digits)if gear then put(gear,"Text",s.gear)end end
end
sourceFace.taxiSpeed=function(p,w,h,spec)return crownDial(p,w,h,spec,false)end
sourceFace.taxiTach=function(p,w,h,spec)return crownDial(p,w,h,spec,true)end
-- R70: the cab and the patrol car had a bare dashboard of their own in the driver's view; they borrow a complete cabin like every street car
local SourcePanel={}
function Cabin.sourcePanel(G,rig,spec)
local kit=rig.kit
local d=spec.sourceCabin and SOURCE_PANEL[spec.asset]
if not d or not kit or kit.name~=d.kit or not kit.v3 or not rig.skin or not rig.skin.parts then return nil end
local source,helm=nil,not d.helm
for _,k in ipairs(rig.skin.parts)do
if k.e.sourceKit and k.e.cat=="I"and k.part.Name==d.anchor and k.part:IsA("MeshPart")then source=k.part end
if d.helm and k.e.sourceKit and k.e.kind=="helm"and k.part.Name==d.helm and k.part:IsA("MeshPart")then helm=true end
end
if not source or not helm then return nil end 
return setmetatable({G=G,rig=rig,spec=spec,d=d,source=source,eyeAt=d.eye and V(d.eye[1],d.eye[2],d.eye[3]),inside=false,clock=1,night=0,faces={},state={}},{__index=SourcePanel})
end
local function sourceFrame(f)
local x=V(1,0,f.slope[1]).Unit local y=V(0,1,f.slope[2]).Unit local z=x:Cross(y).Unit y=z:Cross(x).Unit
return CFrame.fromMatrix(V(f.p[1],f.p[2],f.p[3]),x,y,z)
end
function SourcePanel:show(inside)
if inside and not self.source:IsDescendantOf(self.rig.body)then inside=false end
if inside and#self.faces==0 then
local frame=self.rig.body.PrimaryPart.CFrame
for _,f in ipairs(self.d.faces)do
local p=Instance.new("Part")p.Name="SourcePanel_"..f.name p.Anchored=true p.CanCollide=false p.CanTouch=false p.CanQuery=false p.CastShadow=false p.Transparency=1
p.Size=V(f.s[1],f.s[2],.006)local cf=sourceFrame(f)p.CFrame=frame*cf*C(0,0,-.003)p.Parent=self.rig.body
local g=Instance.new("SurfaceGui")g.Name=f.name g.Adornee=p g.Face=Enum.NormalId.Back g.SizingMode=Enum.SurfaceGuiSizingMode.FixedSize
local w,h=max(128,floor(f.s[1]*720)),max(78,floor(f.s[2]*720))
g.CanvasSize=Vector2.new(w,h)g.LightInfluence=0 g.Brightness=1.35 g.AlwaysOnTop=false g.ClipsDescendants=true g.Active=false g.ResetOnSpawn=false g.Parent=p
g.ZIndexBehavior=Enum.ZIndexBehavior.Sibling
local set=sourceFace[f.style](g,w,h,self.spec)
-- These screens sit on the calibrated instrument surfaces, never over the road.
if f.style=="sirocco" or f.style=="speed" or f.style=="vxrGear" or f.style=="taxiSpeed" then
    local wide=f.style=="sirocco"
    local x=wide and w*.53 or w*.5
    local y=wide and h*.87 or (f.style=="vxrGear" and h*.13 or h*.87)
    local label=box(g,x,y,wide and w*.24 or w*.78,h*.215,rgb(45,28,12),0,.15,nil,"WarningPlate")
    local alert=sourceText(label,"Warning","",wide and w*.12 or w*.39,h*.107,wide and w*.23 or w*.75,h*.20,h*.156,AMBER,F.GothamBold)
    label.Visible=false
    local draw=set
    set=function(s)
        draw(s)
        put(label,"Visible",s.warning~="")
        put(alert,"Text",s.warning)
        put(alert,"TextColor3",(s.hot or s.warning=="STOP") and RED or AMBER)
    end
end
if not self.fill and (self.G.quality or 1)>=2 then
    local fill=Instance.new("PointLight")
    fill.Name="InstrumentBounce" fill.Shadows=false fill.Range=3.45 fill.Brightness=.13
    fill.Color=rgb(192,219,239) fill.Parent=p self.fill=fill
end
self.faces[#self.faces+1]={part=p,cf=cf,g=g,set=set,calibration=f}
end
if self.G.glideForget then self.G.glideForget(self.rig.body)end
end
if self.inside~=inside then
self.inside=inside self.clock=1
if self.fill then self.fill.Enabled=inside end
for _,f in ipairs(self.faces)do f.g.Enabled=inside end
end
return inside
end
function SourcePanel:tick(dt,v,night,lock)
if not self.inside then return end
self.clock+=dt
if self.clock<.05 then return end 
self.clock=0
local s=Cabin.readout(self.state,v,self.spec,night,lock)
if self.fill then
    put(self.fill,"Enabled",(self.G.quality or 1)>=2)
    put(self.fill,"Brightness",s.light and .23 or .11)
end
if self.night~=s.light then self.night=s.light for _,f in ipairs(self.faces)do f.g.Brightness=s.light and 1.0 or 1.35 end end
for _,f in ipairs(self.faces)do f.set(s)end
end
local KITS={}
function Cabin.kit(G,name)
    if KITS[name]~=nil then return KITS[name] or nil end
    local shelf=game:GetService("ReplicatedStorage"):FindFirstChild("NYDAssets")
    local m=shelf and shelf:FindFirstChild(name)
    if not m or #m:GetDescendants()<(m:GetAttribute("Parts") or 1) then return nil end -- still on its way: ask again later
    local ref
    for _,p in ipairs(m:GetDescendants()) do if p:IsA("BasePart") and p.Name=="REF" then ref=p break end end
    if not ref or ref.Size.X<=0 then KITS[name]=false return nil end
    local k,inv=.2/ref.Size.X,ref.CFrame:Inverse()
    local kit={parts={},name=name,scale=k}
    for _,p in ipairs(m:GetDescendants()) do
        local group,mat,col=string.match(p.Name,"^([CWLR])_(%a+)_%w+_(%x%x%x%x%x%x)")
        if group and p:IsA("MeshPart") then
            local rel=inv*p.CFrame
            kit.parts[#kit.parts+1]={p=p,group=group,mat=mat,color=tonumber(col,16),size=p.Size*k,cf=turnY*C(rel.Position*k)*rel.Rotation} -- the import turns the whole kit half round
        end
    end
    if #kit.parts<8 then KITS[name]=false return nil end
    KITS[name]=kit
    print("[NYD] cabin",name,"parts",#kit.parts,"scale",string.format("%.3f",k))
    return kit
end
-- ================================================================================================ one cabin on one car
local function frameOf(f) return CFrame.fromMatrix(V(f.p[1],f.p[2],f.p[3]),V(f.x[1],f.x[2],f.x[3]),V(f.y[1],f.y[2],f.y[3]),V(f.z[1],f.z[2],f.z[3])) end
local function vec(t) return V(t[1],t[2],t[3]) end
-- nil where a car has no cabin
function Cabin.new(G,rig,spec,color)
    local d=Data[spec.cabin or spec.id]
    if not d or not d.kit then d=spec.asset and Data.cars[spec.asset] or spec.cabin and Data.cars[spec.cabin] end -- R82: every car from the street has its own, no more borrowed ones
    if not d or not d.kit then return nil end
    local self={G=G,rig=rig,spec=spec,d=d,color=color,mods=G.mods,inside=false,age=0,clock=0,slow=9,night=0,yaw=0,sway=0,nod=0,hidden={}}
    self.eyeAt=vec(d.eye) self.hub=vec(d.hub) self.axis=vec(d.axis).Unit
    return setmetatable(self,{__index=Cabin})
end
function Cabin:ready() return self.model~=nil end
-- R69: the carbon of these cabins was a coarse pattern in the picture, the same in every car. Each car has its own trim now.
local TRIM={
    gelande={M.Metal,0x5C6066,.16},               -- brushed graphite aluminium
    hai={M.SmoothPlastic,0x0B0C0E,.24},           -- piano black
    suprema={M.Metal,0x3A3D42,.10},               -- satin titanium
    torvane={M.SmoothPlastic,0xFFFFFF,.10,"NYDForged"},
    serafina={M.SmoothPlastic,0x9FC4AE,.10,"NYDTwill"},
    braunhof={M.SmoothPlastic,0xFFFFFF,.05,"NYDTwill"},
}
local function trim(G,p,id)
    local t=TRIM[id] or {M.SmoothPlastic,0x15171A,.16}
    if not pcall(function() p.TextureID="" end) then return end
    p.Material=t[1] p.Reflectance=t[3]
    if t[4] and G.carbonVariants then p.MaterialVariant=t[4] p.Color=hex(t[2])
    else p.MaterialVariant="" p.Color=hex(t[4] and 0x17191C or t[2]) end
end
local function plain(p)
    p.Anchored=true p.CanCollide=false p.CanTouch=false p.CanQuery=false p.CastShadow=false
end
function Cabin:build()
    if self.model or self.dead then return self.model~=nil end
    local G,d,spec=self.G,self.d,self.spec
    local kit=Cabin.kit(G,d.kit)
    if not kit then return false end
    local m=Instance.new("Model") m.Name="Cabin"
    local list,cf={},{}
    self.static,self.staticCF,self.turning,self.arms={},{},{},{L={},R={}}
    if self.rig.workshopID or G.workshopCapture then self.workshopRecords={} end
    for _,e in ipairs(kit.parts) do
        local p=e.p:Clone()
        plain(p) p.Size=e.size
        local look=LOOK[e.mat] or LOOK.dark
        p.Material=M[look[1]] p.Reflectance=look[2] p.Transparency=look[3] or 0
        local tex="" pcall(function() tex=p.TextureID end)
        if e.mat=="paint" then pcall(function() p.TextureID="" end) p.Color=self.color
        elseif e.mat=="light" or e.mat=="star" then pcall(function() p.TextureID="" end) p.Color=hex(e.mat=="light" and d.amb or 0xDCE8FF)
        else p.Color=tex~="" and Color3.new(1,1,1) or hex(e.color) end
        -- Never replace an imported diffuse map or a purchased interior finish.
        if tex=="" and (G.quality or 1)>=3 and G.carbonVariants then
            if e.mat=="carbon" and (not self.mods or (self.mods.cabintrim or 1)==1) then
                p.MaterialVariant="NYDTwill" p.Reflectance=.065
            elseif e.mat=="dark" then p.MaterialVariant="NYDTrim" end
        end
        if e.mat=="carbon" then trim(G,p,string.gsub(d.kit,"^cab_","")) end
        if self.workshopRecords then
            local r=Works.captureCabin(p,e) if r then self.workshopRecords[#self.workshopRecords+1]=r end
        end
        Works.cabinDress(p,e,self.mods)
        if e.mat=="light" then self.glow=self.glow or {} table.insert(self.glow,p) elseif e.mat=="star" then self.stars=p end
        if SCREEN[e.mat] then self.shield=self.shield or {} table.insert(self.shield,{p=p,t=p.Transparency}) end
        if e.group=="C" then table.insert(self.static,p) table.insert(self.staticCF,e.cf)
        elseif e.group=="W" then table.insert(self.turning,{p=p,cf=e.cf})
        else table.insert(self.arms[e.group],{p=p,cf=e.cf}) p.Material=M.SmoothPlastic p.MaterialVariant="" p.Reflectance=0 end -- R96: woven patterns became white spots on the sleeves
        p.Parent=m
    end
    -- arms: at rest they lie between the wrist on the rim and the elbow; keep every mesh in the arm's own frame
    self.arm={}
    for _,a in ipairs(d.arms or {}) do
        local w,e=vec(a.wrist),vec(a.elbow)
        local rest=CFrame.lookAt(w,e)
        local q={wrist=w,elbow=e,parts={}}
        for _,k in ipairs(self.arms[a.side]) do table.insert(q.parts,{p=k.p,cf=rest:Inverse()*k.cf}) end
        table.insert(self.arm,q)
    end
    -- faces: thin invisible plates that carry the live pictures
    self.sets={} self.guis={}
    for name,f in pairs(d.faces or {}) do if name~="mirror" then -- R80: no rear-view mirror (it could never show a real picture)
        local p=Instance.new("Part") p.Name="Face_"..name plain(p) p.Transparency=1 p.Size=V(f.w,f.h,.01) p.Parent=m
        table.insert(self.static,p) table.insert(self.staticCF,frameOf(f)*C(0,0,-.005))
        local g=Instance.new("SurfaceGui") g.Name=name g.Face=Enum.NormalId.Back g.SizingMode=Enum.SurfaceGuiSizingMode.FixedSize
        local w,h=floor((f.cw or f.w)*PX),floor((f.ch or f.h)*PX) g.CanvasSize=Vector2.new(w,h) g.LightInfluence=0 g.ClipsDescendants=true g.Active=false g.ResetOnSpawn=false g.Adornee=p
        g.ZIndexBehavior=Enum.ZIndexBehavior.Sibling
        g.Parent=p self.guis[name]=g
        if name=="panel" then self.sets.panel=(FACE[d.dial] or FACE.sport)(g,w,h,spec,d)
        elseif name=="screen" then self.sets.screen=Cabin.screen(g,w,h,d,d.screen)
        elseif name=="clock" then self.sets.clock=Cabin.clock(g,w,h,d.dial)
        elseif string.sub(name,1,6)=="mirror" then self.sets[name]=Cabin.mirror(g,w,h,name=="mirrorL" and -1 or name=="mirrorR" and 1 or 0) end
    end end
    -- cracks of the windscreen on a clear plate just inside of it
    if d.ws then
        local p=Instance.new("Part") p.Name="Cracks" plain(p) p.Transparency=1 p.Size=V(d.ws.w,d.ws.h,.01) p.Parent=m
        table.insert(self.static,p) table.insert(self.staticCF,frameOf(d.ws)*C(0,0,.045)) self.pane=p self.paneCF=frameOf(d.ws)*C(0,0,.045)
        do local x=Instance.new("Decal") x.Name="Dust" x.Texture=Cabin.DUST x.Face=Enum.NormalId.Back x.Transparency=0 x.Parent=p self.dust=x end
    end
    -- two weak lamps without shadows: the day through the windscreen, and the glow of the instruments after dark
    local host=Instance.new("Part") host.Name="Light" plain(host) host.Transparency=1 host.Size=V(.1,.1,.1) host.Parent=m
    table.insert(self.static,host) table.insert(self.staticCF,C(0,self.eyeAt.Y,self.eyeAt.Z))
    local function lamp(at,range) local a=Instance.new("Attachment") a.Position=at a.Parent=host local l=Instance.new("PointLight") l.Shadows=false l.Range=range l.Brightness=0 l.Parent=a return l end
    self.lampA,self.lampB=lamp(V(0,.10,-1.1),8),lamp(V(0,.42,.35),8)
    self.cfs=table.create(#self.static)
    self.model=m
    return true
end
-- which meshes of the body stay in the cockpit view: painted skin, lamps, bonnet and bumpers (the same rule as kept() in tools_cabin/shell.py)
local STAY={P=true,L=true,J=true,A=true,R=true,V=true}
function Cabin:keeps(e)
    if e.kind=="helm" or e.cat=="I" or e.cat=="N" or e.cat=="G" or e.cat=="E" or e.cat=="U" then return false end
    if e.cat=="X" and self.rig.kit and self.rig.kit.v3 and not self.rig.kit.painted then return true end -- R70: a car in its own livery is all "other": without it the bonnet hung in the air
    local code=(e.kind=="panel" and "Q"..tostring(e.panel) or e.kind=="door" and "O" or "S")..e.cat
    for _,k in ipairs(self.d.hide or {}) do if k==code then return false end end
    return STAY[e.cat]==true or e.kind=="panel"
end
-- R80: the windows of the doors and of the back are seen from the inside too: a thin tint on the car's own panes. Glass as a
-- material hides rain, smoke and light behind it, so inside the panes are plain see-through plates.
local TINT={.93,.88,.82,.75}
function Cabin:panes(inside)
    local list=self.rig.skin and self.rig.skin.parts if not list then return end
    if inside then
        self.clear={}
        local want=TINT[self.mods and self.mods.glass or 1] or .93
        local ws=self.d.ws and frameOf(self.d.ws)
        for _,k in ipairs(list) do
            local p=k.part
            if k.e.cat=="G" and not k.e.sourceGauge and not k.gone and p.Parent and p.Transparency<.98 then
                -- the windscreen itself belongs to the cabin model
                local at=ws and self.shield and ws:PointToObjectSpace(k.cf.Position)
                if not (at and abs(at.Z)<.75 and abs(at.X)<1 and abs(at.Y)<1.2) then
                    self.clear[#self.clear+1]={p=p,m=p.Material,v=p.MaterialVariant,r=p.Reflectance}
                    self.hidden[p]=nil
                    p.MaterialVariant="" p.Material=M.SmoothPlastic p.Reflectance=.04
                    local l=clamp(1-(1-want)/max(.02,1-p.Transparency),0,1)
                    self.clear[#self.clear].l=l p.LocalTransparencyModifier=l
                end
            end
        end
    elseif self.clear then
        for _,q in ipairs(self.clear) do if q.p.Parent then q.p.LocalTransparencyModifier=0 q.p.Material=q.m q.p.MaterialVariant=q.v q.p.Reflectance=q.r end end
        self.clear=nil
    end
end
function Cabin:show(inside)
    if self.dead then return false end
    if inside and not self:build() then inside=false end
    if inside==self.inside then
        if inside then for _,q in ipairs(self.clear or {}) do if q.p.Parent then q.p.LocalTransparencyModifier=q.l end end end -- the body has just hidden all its glass again
        return inside
    end
    self.inside=inside
    local skin=self.rig.skin
    if skin and skin.parts then
        if inside then
            for _,k in ipairs(skin.parts) do
                if not self:keeps(k.e) and k.part.Parent then self.hidden[k.part]=true k.part.LocalTransparencyModifier=1 end
            end
        else
            for p in pairs(self.hidden) do if p.Parent then p.LocalTransparencyModifier=0 end end
            table.clear(self.hidden)
        end
        self:panes(inside)
    end
    if self.model then self.model.Parent=inside and self.rig.body.Parent or nil end
    if inside then self.slow=9 self.clock=9 self:pose(self.rig.body.PrimaryPart.CFrame,self.steer or 0) self.yaw,self.sway,self.nod=0,0,0 end
    return inside
end
-- R93: rain seen from the driver's seat. Drops gather on the glass, the wind draws them up, two blades take them away.
function Cabin.stroke(t,cycle) -- t: seconds in the cycle; answers the angle of the blades (0 at rest .. 1 at the end) and how long ago they passed
    local there=.42 if t<there then local k=t/there return .5-.5*math.cos(math.pi*k),cycle-there+t end
    if t<2*there then local k=(t-there)/there return .5+.5*math.cos(math.pi*k),t-there end
    return 0,t-there
end
function Cabin:wet(v)
    local G=self.G local now=os.clock() local dt=min(.1,now-(self.wetAt or now)) self.wetAt=now
    local rain=(G.effects~=false and (G.quality or 2)>=2 and not G.limbo and not G.roofed) and G.light and max(G.light.rain or 0,(G.light.snow or 0)*.5) or 0
    self.water=(self.water or 0)+(rain-(self.water or 0))*min(1,dt*.7)
    local pane=self.pane if not pane then return end
    if self.water<.03 then if self.drops then self.drops:Destroy() self.runs:Destroy() self.drops,self.runs=nil,nil for _,b in ipairs(self.blades) do b.p.Transparency=1 end end return end
    local w,h=pane.Size.X,pane.Size.Y
    if not self.drops then
        local function layer(name,id,size) local x=Instance.new("Texture") x.Name=name x.Texture=id x.Face=Enum.NormalId.Back x.StudsPerTileU=size x.StudsPerTileV=size x.Transparency=1 x.Parent=pane return x end
        self.drops,self.runs=layer("Drops",Cabin.DROPS,1.15),layer("Runs",Cabin.RUNS,1.5)
        if not self.blades then self.blades={} for i=1,2 do local p=Instance.new("Part") p.Name="Wiper" p.Anchored=true p.CanCollide=false p.CanTouch=false p.CanQuery=false p.CastShadow=false p.Color=Color3.fromRGB(14,14,15) p.Material=M.SmoothPlastic p.Size=V(i==1 and min(h*.86,w*.60) or min(h*.80,w*.38),.05,.03) p.Parent=pane.Parent table.insert(self.static,p) self.blades[i]={p=p,at=#self.static} self.staticCF[#self.static]=self.paneCF end end -- they ride with the cabin (Cabin:pose)
        self.wipe=0
    end
    local speed=abs(v.speed or 0) local cycle=self.water>.55 and 1.15 or 1.9 local last=self.wipe
    self.wipe=(self.wipe+dt)%cycle
    local k,ago=Cabin.stroke(self.wipe,cycle)
    if self.wipe<last then self.runs.OffsetStudsU=math.random()*3 self.drops.OffsetStudsU=math.random()*3 self.drops.OffsetStudsV=math.random()*3 end
    local full=clamp(ago/1.25,0,1) local broken=self.cracked and type(self.cracked)=="number" and self.cracked>=2
    self.drops.Transparency=broken and 1 or 1-min(1,self.water*1.1)*(.10+.80*full) self.runs.Transparency=broken and 1 or 1-min(1,self.water)*min(1,.12+speed/90)*full*.8
    self.runs.OffsetStudsV+=dt*(-.10+speed*.012) self.drops.OffsetStudsV+=dt*max(0,speed-70)*.0025
    for i,b in ipairs(self.blades) do
        b.p.Transparency=broken and 1 or 0 local L=b.p.Size.X
        self.staticCF[b.at]=self.paneCF*C((i==1 and -.33 or .10)*w,-h/2-.02,-.10)*A(0,0,math.rad(3+(i==1 and 88 or 92)*k))*C(L/2,0,0)
    end
end
function Cabin:pose(frame,steer)
    self.steer=steer
    if not self.inside then return end
    local cfs=self.cfs
    for i,c in ipairs(self.staticCF) do cfs[i]=frame*c end
    workspace:BulkMoveTo(self.static,cfs,Enum.BulkMoveMode.FireCFrameChanged)
    local P=C(self.hub)
    local turn=P*CFrame.fromAxisAngle(self.axis,-steer*3.17)*P:Inverse()
    local world=frame*turn
    for _,k in ipairs(self.turning) do k.p.CFrame=world*k.cf end
    -- R96: the hands slide along the rim and never cross in front of the eyes: the wheel turns half a circle, they at most fifty degrees
    local swing=-steer*3.17 local grip=P*CFrame.fromAxisAngle(self.axis,.87*math.tanh(swing/.87))*P:Inverse()
    for _,a in ipairs(self.arm) do
        local w=grip*a.wrist
        local f=frame*CFrame.lookAt(w,a.elbow)
        for _,k in ipairs(a.parts) do k.p.CFrame=f*k.cf end
    end
end
-- the driver's eye: looks a little into the corner, leans with the body, trembles at speed (only with the live camera on)
function Cabin:camera(dt,body,v,portrait)
    local live=self.G.shake and 1 or 0
    local e=1-math.exp(-dt*4.2)
    local speed=min(1,abs(v.speed or 0)/60)
    self.yaw+=(clamp((v.steer or 0)*.42,-.17,.17)*(.45+.55*speed)*live-self.yaw)*e
    self.sway+=(clamp((v.roll or 0)*.55,-.05,.05)*live-self.sway)*e
    self.nod+=(clamp((v.pitch or 0)*.6,-.05,.05)*live-self.nod)*e
    local t=os.clock()
    local shake=live*(min(.05,(v.impact or 0)*.05)+.0035*min(1,abs(v.speed or 0)/250)^2)
    local at=self.eyeAt+V(-self.sway+math.sin(t*61)*shake,math.cos(t*73)*shake-abs(self.nod)*.2,-self.nod+(portrait and .16 or 0))
    local cf=body*C(at)*A(0,-self.yaw,0)*A(-math.rad(portrait and 7 or 7),0,0)
    return cf.Position,(cf*C(0,0,-40)).Position,cf.UpVector,portrait and 90 or 71
end
-- numbers for the faces, at most twenty times a second and only in the cockpit view
local near={{},{},{}}
function Cabin:tick(dt,v,inside,night,lock)
    self.age+=dt
    if not self.inside then
        -- the kit came in after the driver had chosen this view
        if inside and self.age>(self.again or 0) then self.again=self.age+1 if Cabin.kit(self.G,self.d.kit) then self.rig:camera(true) end end
        -- fetch the meshes of this car once, a little after the start, while nothing else happens
        if not self.asked and self.age>9 and (self.G.quality or 2)>=2 and abs(v.speed or 0)<30 then
            self.asked=true
            local kit=Cabin.kit(self.G,self.d.kit)
            if kit and not kit.fetched then
                kit.fetched=true
                task.spawn(function() local l={} for i,e in ipairs(kit.parts) do l[i]=e.p end pcall(function() game:GetService("ContentProvider"):PreloadAsync(l) end) end)
            end
        end
        return
    end
    self.night+=((night and 1 or 0)-self.night)*min(1,dt*2)
    self.clock+=dt
    if self.clock<.05 then return end
    self.clock=0
    local G,spec,s=self.G,self.spec,self.state
    if not s then s={gear="N",digits="0",clock="",track="",played=0,beat=0} self.state=s end
    Cabin.readout(s,v,spec,night,lock)
    if self.sets.panel then self.sets.panel(s) end
    self.slow+=.05
    if self.slow>=.45 then
        self.slow=0
        s.clock=G.dayClock and string.match(tostring(G.dayClock()),"%d+:%d+") or ""
        local r=G.radio and G.radio.state and G.radio.state()
        local go=G.life and G.life.nav and G.life.nav.name
        s.playing=r~=nil and r.on==true and r.playing==true
        s.route=go~=nil and not s.playing
        s.track=s.playing and tostring(r.title or "РАДИО") or s.route and tostring(go) or (r and r.on and "ЗАГРУЗКА" or "РАДИО ВЫКЛЮЧЕНО")
        s.beat=s.playing and s.beat+1 or 0
        local snd=G.radio and G.radio.sound
        s.played=s.playing and snd and snd.TimeLength>0 and clamp(snd.TimePosition/snd.TimeLength,0,1) or 0
        if self.sets.clock then self.sets.clock(s) end
        local k=self.night
        if self.lit==nil or abs(self.lit-k)>.04 then
            self.lit=k
            self.lampA.Color=rgb(204,226,255):Lerp(hex(self.d.amb or 0xFFD0A0),k) self.lampA.Brightness=.62-.40*k
            self.lampB.Color=rgb(255,243,228):Lerp(rgb(255,218,180),k) self.lampB.Brightness=.50-.36*k
            for _,g in pairs(self.guis) do g.Brightness=1.15-.30*k end
            for _,p in ipairs(self.glow or {}) do p.Transparency=.35*(1-k) end
            if self.stars then self.stars.Transparency=1-k end
        end
        -- a cracked windscreen shows from the inside as well
        local glass=self.rig.skin and self.rig.skin.dmg and self.rig.skin.dmg.glass[1]
        if self.pane and glass~=self.cracked then
            self.cracked=glass local old=self.pane:FindFirstChild("Cracks") if old then old:Destroy() end
            local gone=type(glass)=="number" and glass>=2 -- the whole pane has fallen out
            for _,q in ipairs(self.shield or {}) do q.p.Transparency=gone and 1 or q.t end
            if self.dust then self.dust.Transparency=gone and 1 or 0 end
            if glass==1 and G.CRACK_A then local x=Instance.new("Decal") x.Name="Cracks" x.Texture=G.CRACK_A x.Face=Enum.NormalId.Back x.Transparency=.15 x.Parent=self.pane end
        end
    end
    if self.sets.screen then self.sets.screen(s) end
    -- the three nearest cars behind, for the mirrors
    self.behind=(self.behind or 0)+1
    if self.behind%2==0 and self.cars then
        local yaw=v.yaw or 0
        local fx,fz=math.sin(yaw),-math.cos(yaw)
        local n=0
        for _,a in ipairs(self.cars) do
            if a.x and a.z then
                local dx,dz=a.x-v.x,a.z-v.z
                local back=-(dx*fx+dz*fz)
                if back>9 and back<260 then
                    local side=dz*fx-dx*fz
                    if abs(side)<back*.6 then
                        n+=1
                        local e=n<=3 and near[n] or nil
                        if not e then for _,q in ipairs(near) do if q.d>back then e=q break end end end
                        if e then e.d,e.x,e.c=back,side,typeof(a.color)=="Color3" and a.color or type(a.color)=="number" and hex(a.color) or rgb(84,90,100) end
                    end
                end
            end
        end
        local view={} for i=1,min(n,3) do view[i]=near[i] end
        table.sort(view,function(p,q) return p.d>q.d end)
        for _,name in ipairs({"mirrorL","mirrorR"}) do local f=self.sets[name] if f then f(view,self.night) end end
    end
end
function Cabin:release()
    if self.dead then return end
    self.dead=true self.inside=false
    if self.model then self.model:Destroy() self.model=nil end
    pcall(self.panes,self,false)
    table.clear(self.hidden)
end
return Cabin
