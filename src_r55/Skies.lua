-- R55 (Claude, look): light, air, clouds and weather of the city. One shared clock per server: a game hour is a real minute.
-- Shade is neutral to slightly cool and keeps its detail, the sun is warm, white paint stays under the shoulder of the
-- film curve, bloom starts only above lamps and glints, distance is painted by the air. The colours were tuned against the
-- owner's screenshots (sun: Brightness*white + ColorShift_Top; shade: OutdoorAmbient + EnvironmentDiffuseScale*sky).
local Skies={}
-- h: hour, lat: the sun's track (23.5 = straight along the cross streets, 70 = low in the south), bri/sun: sunlight,
-- amb/out/eds: shade, exp/tint/con/sat: film, air/dec/den/glare/haze/off: atmosphere, cov/cden/ccol: clouds
-- R124: it is winter in New York: from half past eight to three the sun stands 20 to 29 degrees high in the south, straight down the avenues.
-- Long shadows, warm light on one side of the street, a glow on the damp road; the shade stays neutral. (Before: 45 degrees and white.)
Skies.LOOKS={
{h=0,    lat=52, bri=1.35, amb=0x4C4F62,out=0x7D88AC,eds=.62,sun=0xA9B6DC,soft=.3, exp=.74, tint=0xFFF6EA,con=.03,sat=.1, air=0x4A4C5C,dec=0x1E2230,den=.29,glare=0,  haze=1.2,off=.10, bloom=.34,thr=1.18,size=28,rays=0,   cov=.38,cden=.42,ccol=0x4A4C5A},
{h=4.4,  lat=48, bri=1.35, amb=0x4C4F62,out=0x7D88AC,eds=.62,sun=0xA9B6DC,soft=.3, exp=.74, tint=0xFFF6EA,con=.03,sat=.1, air=0x4A4C5C,dec=0x1E2230,den=.29,glare=0,  haze=1.2,off=.10, bloom=.34,thr=1.18,size=28,rays=0,   cov=.38,cden=.42,ccol=0x4A4C5A},
{h=5.45, lat=34, bri=1.2, amb=0x55597A,out=0x858FB4,eds=.55,sun=0x8E8AB0,soft=.45,exp=.66, tint=0xF8F3FA,con=.04,sat=.11, air=0xA99CBC,dec=0x5C6690,den=.330,glare=0,  haze=1.70,off=.12, bloom=.44,thr=1.10,size=28,rays=.02, cov=.45,cden=.40,ccol=0xD8A8AE},
{h=6.5,  lat=26, bri=1.15,amb=0x55525A,out=0x8890A8,eds=.38,sun=0xFFC080,soft=.30,exp=.8, tint=0xFFF5E6,con=.055,sat=.15, air=0xF0C8A6,dec=0x8E8CA8,den=.325,glare=.95,haze=1.9,off=.10, bloom=.40,thr=1.45,size=30,rays=.17, cov=.42,cden=.36,ccol=0xFFD9BA},
{h=8.3,  lat=90, bri=1.95,amb=0x5C5B60,out=0x9AA3B4,eds=.33,sun=0xFFD09A,soft=.24,exp=.55, tint=0xFFF7EA,con=.06,sat=.15, air=0xE4DAD0,dec=0x86A0C8,den=.300,glare=.85,haze=1.62,off=.12, bloom=.36,thr=1.66,size=30,rays=.17, cov=.42,cden=.30,ccol=0xFFEBD6},
{h=12.4, lat=92, bri=2.5, amb=0x605F62,out=0xA0A8B8,eds=.34,sun=0xFFDDB0,soft=.20,exp=.50, tint=0xFFF9EE,con=.06,sat=.16, air=0xD8DADC,dec=0x7FA0CC,den=.280,glare=.70,haze=1.38,off=.14, bloom=.33,thr=1.78,size=28,rays=.14, cov=.43,cden=.30,ccol=0xFFF6EA},
{h=15.0, lat=90, bri=2.2, amb=0x5E5C5E,out=0x9CA4B4,eds=.33,sun=0xFFD29C,soft=.22,exp=.52, tint=0xFFF7E8,con=.06,sat=.17, air=0xE2DAD0,dec=0x849FC8,den=.292,glare=.85,haze=1.55,off=.12, bloom=.36,thr=1.66,size=30,rays=.17, cov=.43,cden=.30,ccol=0xFFEFDA},
{h=16.8, lat=27, bri=1.2,amb=0x565258,out=0x868CA6,eds=.36,sun=0xFFC07C,soft=.28,exp=.8, tint=0xFFF1D0,con=.055,sat=.17, air=0xF2CDA8,dec=0x8790B4,den=.315,glare=1.0,haze=1.85,off=.10, bloom=.42,thr=1.40,size=32,rays=.19, cov=.42,cden=.36,ccol=0xFFDCB0},
{h=17.75,lat=23.5,bri=1.15,amb=0x5A5872,out=0x8A8FB6,eds=.42,sun=0xFFB27A,soft=.36,exp=.88,tint=0xFFEFD0,con=.04,sat=.16, air=0xE8B09C,dec=0x6C73A8,den=.315,glare=1.0,haze=1.7,off=.08, bloom=.48,thr=1.25,size=34,rays=.20, cov=.46,cden=.36,ccol=0xFFBE90},
{h=18.4, lat=26, bri=1.2, amb=0x565A7E,out=0x8B94BE,eds=.52,sun=0xC8A2B4,soft=.45,exp=.8, tint=0xFBF0F4,con=.035,sat=.15, air=0xB79AB8,dec=0x585F96,den=.305,glare=.2, haze=1.5,off=.10, bloom=.50,thr=1.12,size=32,rays=.04, cov=.50,cden=.38,ccol=0xE0949C},
{h=19.2, lat=34, bri=1.3, amb=0x505572,out=0x838EB6,eds=.58,sun=0x98A4D2,soft=.45,exp=.76, tint=0xFFF5EC,con=.03,sat=.10, air=0x858AAE,dec=0x3E456A,den=.295,glare=0,  haze=1.3,off=.11, bloom=.42,thr=1.05,size=30,rays=0,   cov=.44,cden=.40,ccol=0x8F8898},
{h=20.3, lat=46, bri=1.35, amb=0x4C4F62,out=0x7D88AC,eds=.62,sun=0xA9B6DC,soft=.3, exp=.74, tint=0xFFF6EA,con=.03,sat=.1, air=0x4A4C5C,dec=0x1E2230,den=.29,glare=0,  haze=1.2,off=.10, bloom=.34,thr=1.18,size=28,rays=0,   cov=.38,cden=.42,ccol=0x4A4C5A},
{h=24,   lat=52, bri=1.35, amb=0x4C4F62,out=0x7D88AC,eds=.62,sun=0xA9B6DC,soft=.3, exp=.74, tint=0xFFF6EA,con=.03,sat=.1, air=0x4A4C5C,dec=0x1E2230,den=.29,glare=0,  haze=1.2,off=.10, bloom=.34,thr=1.18,size=28,rays=0,   cov=.38,cden=.42,ccol=0x4A4C5A},
}
-- Sky pictures (uploads; the four sides are one picture, so the box has no seams). Without them only the floor of the
-- default box is replaced: its deep blue shone back from the lower half of every dark car.
Skies.FACES={side=111556363990302,up=118833473062060,down=128773665493636}
local NUM={"bri","eds","soft","exp","con","sat","den","glare","haze","off","bloom","thr","size","rays","cov","cden","lat"}
local COL={"amb","out","sun","tint","air","dec","ccol"}
local clamp,max,min=math.clamp,math.max,math.min
local function smooth(a,b,x) local t=clamp((x-a)/(b-a),0,1) return t*t*(3-2*t) end
local function chance(day,k) local n=math.sin(day*12.9898+k*78.233)*43758.5453 return n-math.floor(n) end
-- the weather of a day: morning mist on some days, one short rain on about every third
function Skies.weather(day,h)
    local mist,over,rain,wet=0,0,0,0
    if day==0 or chance(day,1)<.4 then mist=smooth(4.9,5.9,h)*(1-smooth(7.4,9.2,h))*(day==0 and .75 or .6+.4*chance(day,4)) end
    if day>0 and chance(day,2)<.34 then
        local a=11+9*chance(day,3) local b=a+1.7+.8*chance(day,5)
        over=smooth(a-.9,a-.1,h)*(1-smooth(b-.1,b+1,h))
        rain=smooth(a,a+.35,h)*(1-smooth(b-.4,b,h))
        wet=(h>a+.15 and h<b+1.1) and 1 or 0
    end
    -- R124: on some days (R167: one in five, it was every second) the sky is closed from morning to evening: heavy grey clouds, no shadows, streets damp and full of reflections
    if day>0 and chance(day,6)<.2 then local g=.8*smooth(5.6,7.6,h)*(1-smooth(17.2,19,h)) over=max(over,g) if g>.3 or h>17 and h<22 then wet=1 end end
    return mist,over,rain,wet
end
function Skies.at(h)
    local L=Skies.LOOKS
    local a,b=L[1],L[2]
    for i=1,#L-1 do if h>=L[i].h and h<L[i+1].h then a,b=L[i],L[i+1] break end end
    local f=(h-a.h)/max(.001,b.h-a.h)
    f=f*f*(3-2*f)
    local t={}
    for _,k in ipairs(NUM) do t[k]=a[k]+(b[k]-a[k])*f end
    for _,k in ipairs(COL) do t[k]=a[k]:Lerp(b[k],f) end
    return t
end
local function grey(c,k,cool) -- the same light without its colour
    local l=(c.R*.2126+c.G*.7152+c.B*.0722)*k
    return Color3.new(clamp(l*(1-cool),0,1),clamp(l,0,1),clamp(l*(1+cool),0,1))
end
Skies.NOON={exp=.43,sat=.085,con=.115,eds=.28,den=.10,haze=.42,lift=.012,spec=.82}
function Skies.noon(h) return smooth(6.6,8.4,h)*(1-smooth(15.3,17.3,h)) end
function Skies.new(G,player)
    local lighting=game:GetService("Lighting")
    for _,t in ipairs(Skies.LOOKS) do for _,k in ipairs(COL) do if type(t[k])=="number" then t[k]=G.color(t[k]) end end end
    local function effect(class) local f=Instance.new(class) f.Parent=lighting return f end
    local air,grade,glow,rays,blur=effect("Atmosphere"),effect("ColorCorrectionEffect"),effect("BloomEffect"),effect("SunRaysEffect"),effect("DepthOfFieldEffect")
    rays.Spread=.78
    blur.FarIntensity=.245 blur.NearIntensity=.047 blur.InFocusRadius=16 blur.FocusDistance=28
    local clouds
    pcall(function() clouds=Instance.new("Clouds") clouds.Parent=workspace.Terrain end)
    pcall(function()
        local box=lighting:FindFirstChildOfClass("Sky")
        if not box then return end
        local F=Skies.FACES
        local function id(n) return "rbxassetid://"..string.format("%.0f",n) end
        if F.side then for _,k in ipairs({"SkyboxFt","SkyboxBk","SkyboxLf","SkyboxRt"}) do box[k]=id(F.side) end end
        if F.up then box.SkyboxUp=id(F.up) end
        if F.down then box.SkyboxDn=id(F.down) end
        box.SunAngularSize=17 box.MoonAngularSize=13 box.StarCount=4500
    end)
    lighting.GlobalShadows=true
    local outdoorSpecular=Skies.FACES.side and 1 or .72 -- less of the default sky's deep blue in the paint
    lighting.EnvironmentSpecularScale=outdoorSpecular
    lighting.ColorShift_Bottom=Color3.new()
    local S={air=air,grade=grade,glow=glow,rays=rays,blur=blur,clouds=clouds,filter=nil,rain=0,over=0,mist=0}
    local day={hour=7,exposure=0,rays=0,mode=0,lights=nil,neon=nil,number=0}
    S.day=day
    local adapted=0
    local function epoch()
        local e=workspace:GetAttribute("DayEpoch")
        if type(e)~="number" then
            e=day.localEpoch or workspace:GetServerTimeNow()-6.4*60
            day.localEpoch=e
        end
        return e
    end
    function S.adapt(k) -- the eye in a tunnel
        adapted=k
        if S.presentation or S.roomOn or S.viewOn then return end
        local g=S.glare or 0 -- R167: who looks into the sun sees the street darker and its edges on fire
        lighting.ExposureCompensation=day.exposure+.33*k-.15*g
        rays.Intensity=(day.rays+.05*g)*(1-k) if day.bloom then glow.Intensity=day.bloom*(1+.35*g) end
    end
    S.again=function() S.adapt(adapted) end
    -- Stable indoor product lighting. The actual city clock/weather and lamp schedule
    -- continue to update; only this client's presentation camera sees the neutral profile.
    local function studioLook()
        lighting.ClockTime=12.4 lighting.GeographicLatitude=70
        lighting.Brightness=.78 lighting.Ambient=Color3.fromRGB(28,30,33)
        lighting.OutdoorAmbient=Color3.fromRGB(30,31,33)
        lighting.ColorShift_Top=Color3.new() lighting.EnvironmentDiffuseScale=.88
        lighting.EnvironmentSpecularScale=1 lighting.ShadowSoftness=.36
        lighting.ExposureCompensation=.04
        grade.TintColor=Color3.new(1,1,1) grade.Contrast=.025 grade.Saturation=.015 grade.Brightness=0
        air.Density=0 air.Haze=0 air.Glare=0 air.Offset=0
        air.Color=Color3.fromRGB(230,232,235) air.Decay=Color3.fromRGB(170,173,176)
        glow.Intensity=0 glow.Threshold=2.2 glow.Size=24 rays.Intensity=0
        if clouds then clouds.Cover=0 clouds.Density=0 end
    end
    -- R86. A room of module Rooms carries its light in the textures: one even light shows them as they were computed; the few
    -- real lamps of the room only give people and weapons their shape.
    local function roomLook()
        S.blurWas=blur.Enabled blur.Enabled=false
        lighting.ClockTime=12.4 lighting.GeographicLatitude=70 lighting.Brightness=0
        lighting.Ambient=Color3.fromRGB(226,226,228) lighting.OutdoorAmbient=Color3.fromRGB(226,226,228)
        lighting.ColorShift_Top=Color3.new() lighting.EnvironmentDiffuseScale=0 lighting.EnvironmentSpecularScale=.35 lighting.ShadowSoftness=.4
        lighting.ExposureCompensation=0
        grade.TintColor=Color3.new(1,1,1) grade.Contrast=0 grade.Saturation=0 grade.Brightness=0
        air.Density=0 air.Haze=0 air.Glare=0 air.Offset=0
        glow.Intensity=.35 glow.Threshold=1.5 glow.Size=20 rays.Intensity=0
        if clouds then clouds.Cover=0 clouds.Density=0 end
    end
    if player then for _,k in ipairs({"InStore","InApartment","InParking"}) do player:GetAttributeChangedSignal(k):Connect(function() S.apply(true) end) end end
    function S.setStudio(on)
        on=on==true
        if S.presentation==on then return end
        S.presentation=on S.studioApplied=nil
        S.apply(true)
    end
    function S.apply(force)
        local hours=(workspace:GetServerTimeNow()-epoch())/60
        local hour=hours%24
        day.number=math.floor(hours/24)
        day.hour=hour -- the clock of the game; the photo mode may show another hour on this screen
        local F=S.filter
        local h=F and F.hour or hour
        local mist,over,rain,wet=Skies.weather(S.weatherDay or day.number,h)
        if F and F.rain then mist,over,rain,wet=0,1,F.rain,1 elseif F and F.hour then mist,over,rain,wet=0,0,0,0 end
        -- R93: in the New Year weeks it snows instead: a light snow on most hours, thick where a rain would have been
        S.snow=0 if G.winter then S.snow=math.max(rain,(F and F.hour and not F.rain) and 0 or clamp(.20+.40*math.sin((S.weatherDay or day.number)*1.7+h*.55),0,.6)*(1-.45*Skies.noon(h)*(1-over))) rain=0 end
        S.mist,S.over,S.rain=mist,over,rain
        G.wet=wet>0 or nil
        local t=Skies.at(h)
        if over>0 then
            t.bri*=1-.62*over t.sun=t.sun:Lerp(grey(t.sun,.45,.03),over) t.soft+=(.75-t.soft)*over
            t.out=t.out:Lerp(grey(t.out,1.04,.035),over) t.exp+=.14*over t.sat-=.03*over t.con+=.005*over
            t.air=t.air:Lerp(grey(t.air,.80,.03),over) t.dec=t.dec:Lerp(grey(t.dec,.80,.05),over)
            t.den+=.05*over t.haze+=.7*over t.glare*=1-over t.rays*=1-over
            t.cov+=(.88-t.cov)*over t.cden+=(.72-t.cden)*over t.ccol=t.ccol:Lerp(grey(t.ccol,.66,.03),over)
        end
        if mist>0 then t.den+=.075*mist t.haze+=.9*mist t.off-=.05*mist t.bri*=1-.12*mist t.air=t.air:Lerp(Color3.new(.97,.9,.82),.3*mist) t.rays+=.03*mist end
        -- More of the daylight comes from the actual environment; less flat ambient fill and
        -- a restrained grade preserve material detail in shade and avoid saturated plastic colours.
        local daylight=smooth(5.6,8.0,h)*(1-smooth(17.0,19.3,h))
        t.eds=clamp(t.eds+.14*daylight*(1-.5*over),0,1)
        t.out=t.out:Lerp(Color3.new(),.075*daylight)
        -- R118: clear air and clean colours. The evening used to drown in brown mist: far houses are seen again, the glow stays at the horizon
        do local low=1-daylight t.den*=.84-.10*low*(1-over) t.haze*=.72-.17*low*(1-over) t.off+=.05 end
        t.sat=t.sat*1.3+.02 t.con+=.022
        -- R119: the day the owner called cloying: two and a half times too much light burnt the grass to lime and the sand to white, the blue
        -- sky painted every shade. Measured on his video against his own examples: the day has now the exposure of the evening he likes,
        -- hardly any added colour, more contrast, shade without blue and a thin haze at the horizon. Evening and night stay as they were.
        do local k=Skies.noon(h)*(1-.75*over) t.sat-=.13*over*daylight t.con+=.05*over*daylight if k>0 then local N=Skies.NOON
            t.exp-=N.exp*k t.sat+=(N.sat-t.sat)*k t.con+=N.con*k t.eds*=1-N.eds*k t.den*=1+N.den*k t.haze*=1+N.haze*k t.lift=N.lift*k
            t.out=t.out:Lerp(grey(t.out,1.1,.012),k*.8) t.amb=t.amb:Lerp(grey(t.amb,1,.01),k*.7) t.sun=t.sun:Lerp(Color3.new(1,.88,.70),k*.45)
            t.air=t.air:Lerp(grey(t.air,1,.015),k*.3) t.dec=t.dec:Lerp(Color3.new(.47,.60,.80),k*.45) t.tint=t.tint:Lerp(Color3.new(1,.99,.965),k*.4) end end
        -- These are decorative, not the underlying lighting/weather. The lowest quality still
        -- sees all roads and the same weather, with cheaper bloom and sun glare on phones.
        local quality=clamp(G.quality or 2,1,4)
        t.bloom*=({.2,.5,.66,.76})[quality] t.thr+=.12
        t.rays*=({.4,.85,1,1})[quality] t.glare*=.95
        do local up=workspace.CurrentCamera and smooth(70,230,workspace.CurrentCamera.CFrame.Position.Y) or 0 if up>0 then t.den*=1-.42*up t.haze*=1-.35*up end end -- R107: from the hills one sees the whole city
        if F then
            t.exp+=F.exp or 0 t.con+=F.con or 0 t.sat+=F.sat or 0
            if F.tint then t.tint=Color3.new(t.tint.R*F.tint.R,t.tint.G*F.tint.G,t.tint.B*F.tint.B) end
        end
        day.exposure=t.exp day.rays=t.rays
        local room=not S.presentation and player and player:GetAttribute("InStore") and player:GetAttribute("Room") or nil
        -- R92: a painted room with the living city behind its glass: the city keeps its hour, only what lies under a roof is lit evenly
        local home=player and player:GetAttribute("InApartment") local view=not S.presentation and (room and S.views and S.views[room] or home and not player:GetAttribute("InParking") and not player:GetAttribute("InStore") and S.views and S.views[home]) or nil
        if not view and not S.presentation and not room and player and S.views then local park=player:GetAttribute("InParking") view=park and S.views["park:"..tostring(park)] or nil end -- R106: a painted garage
        if not view and not S.presentation and not room and (G.inHouse or G.inJet) then view=true end -- R108: in a house of the suburb
        if view then room=nil end
        -- R179: ten times a second the sun moved by a hair, and with every hair the device drew all shadows and the whole light of the sky anew (owner's phone: forty halts a minute).
        -- Now the light takes a step every two seconds on a phone, twice a second on a strong device; what changes at once (a door, a film, a filter) still changes at once.
        local look=(S.presentation and "p" or room and "r"..tostring(room) or view and "v" or "o")..(F and tostring(F) or "") local now_=os.clock() local wait_=({2,2,1,.5})[quality] or 1
        if not force and look==S.lookWas and now_-(S.lookAt or 0)<wait_ then S.held=(S.held or 0)+1 if not S.presentation and not room then S.adapt(adapted) end
        else S.lookWas,S.lookAt=look,now_ S.steps=(S.steps or 0)+1
        if S.presentation then
            if not S.studioApplied then studioLook() S.studioApplied=true end
        elseif room then -- R86
            if S.roomOn~=room then S.roomOn=room roomLook() end
        else
            if S.roomOn then S.roomOn=nil blur.Enabled=S.blurWas~=false end
            lighting.ClockTime=h
            lighting.GeographicLatitude=t.lat
            lighting.Brightness=t.bri lighting.Ambient=t.amb lighting.OutdoorAmbient=t.out lighting.ColorShift_Top=t.sun
            lighting.EnvironmentDiffuseScale=t.eds lighting.EnvironmentSpecularScale=outdoorSpecular*(1-(1-Skies.NOON.spec)*Skies.noon(h)) lighting.ShadowSoftness=t.soft
            S.adapt(adapted)
            grade.TintColor=t.tint grade.Contrast=t.con grade.Saturation=max(-1,t.sat) grade.Brightness=(F and F.bri or 0)+.016+.016*(1-daylight)+(t.lift or 0) -- R96: black keeps a trace of light, a phone in the sun shows it as black anyway
            air.Color=t.air air.Decay=t.dec air.Density=t.den air.Glare=t.glare air.Haze=t.haze air.Offset=max(0,t.off)
            day.bloom=t.bloom glow.Intensity=t.bloom glow.Threshold=t.thr glow.Size=t.size
            if clouds then clouds.Cover=t.cov clouds.Density=t.cden clouds.Color=t.ccol end
            S.viewOn=view and true or nil
            if view then
                lighting.Ambient=Color3.fromRGB(222,222,224) lighting.OutdoorAmbient=Color3.new(max(t.out.R*1.2,.42),max(t.out.G*1.2,.42),max(t.out.B*1.2,.44)) lighting.EnvironmentDiffuseScale=0 lighting.EnvironmentSpecularScale=.35
                lighting.Brightness=t.bri*.6 lighting.ColorShift_Top=Color3.new() lighting.ExposureCompensation=0
                grade.TintColor=Color3.new(1,1,1) grade.Contrast=0 grade.Saturation=0 grade.Brightness=0 glow.Intensity=min(t.bloom,.35) glow.Threshold=1.5
            end
        end
        if F and F.stage and not room then local q=F.stage -- R163: the light of a scene: what the film sets by hand
            for k,x in pairs(q) do if k~="exp" then lighting[k]=x end end if q.exp then lighting.ExposureCompensation=q.exp end end
        end
        -- R58: no neon night any more: lamps, warm windows and head lamps make the evening; streets shine only after rain.
        local lamps=h>=17.72 or h<6.15
        local mode=(h>=19.55 or h<5.35) and 8 or (h>=17.6 and 7) or (h<6.15 and 3) or (h<10 and 4) or (h<16.6 and 2) or 1
        if force or lamps~=day.lights then day.lights=lamps G.lightsOn=lamps end
        if G.night then
            if force then G.night.set(false) end
            -- windows come on one by one through the evening and go out one by one before the morning
            if G.night.evening then G.night.evening(h>12 and smooth(17.0,19.0,h) or 1-smooth(4.4,6.6,h)) end
        end
        if force or mode~=day.mode then day.mode=mode G.mode=mode end
    end
    -- rain: one emitter over the camera, drops fall through the world and pass by while the car moves
    local host,drops,rings,ground,flakes,sky
    local sun=require(script.Parent:WaitForChild("Sun")).new(S,G) S.sun=sun
    S.FLAKE="rbxassetid://112322268855262"
    function S.hour() return day.hour end
    S.RING="rbxassetid://80530253580792" -- R93: drops that hit the road leave rings
    -- R174: is there a roof over the camera (it snowed in the hall of the jets): something solid above, or one of the halls whose roof is only a picture
    function S.sheltered(camera) if G.inJet then return true end local now=os.clock() if now<(S.roofAt_ or 0) then return S.roof_ end S.roofAt_=now+.25 local p=camera.CFrame.Position S.roof_=false
        for _,r in ipairs(G.roofs or {}) do if p.X>r[1] and p.X<r[3] and p.Z>r[2] and p.Z<r[4] and p.Y>r[5]-4 and p.Y<r[6] then S.roof_=true return true end end
        local rp=S.roofRay if not rp then rp=RaycastParams.new() rp.RespectCanCollide=true S.roofRay=rp end local hit=workspace:Raycast(p,Vector3.new(0,110,0),rp) if hit and hit.Instance:IsA("BasePart") and (hit.Instance.Size.X>7 and hit.Instance.Size.Z>7) then S.roof_=true end return S.roof_ end
    function S.rainTick(camera,covered,floor_)
        covered=covered or ((S.rain or 0)>.02 or (S.snow or 0)>.02) and S.sheltered(camera)
        sun.step(camera,covered) local at_=os.clock() local step_=math.clamp(at_-(S.seen or at_),.001,.1) S.seen=at_ if G.scene then G.scene(camera,step_) end if G.fuel then G.fuel.frame(camera,step_) end if G.watches then G.watches.frame(camera) end
        -- its sound: outside full, under a roof far away
        local loud=S.rain>.02 and not G.muted and S.rain*(covered and .07 or .3) or 0
        if loud>0 and not S.sound then
            S.sound=Instance.new("Sound") S.sound.Name="Rain" S.sound.SoundId="rbxassetid://9112853286" S.sound.Looped=true S.sound.Volume=0 S.sound.Parent=game:GetService("SoundService") -- Pro Sound Effects
        end
        if S.sound then
            S.sound.Volume+=(loud-S.sound.Volume)*.04
            if loud>0 and not S.sound.IsPlaying then S.sound:Play() elseif loud<=0 and S.sound.IsPlaying and S.sound.Volume<.004 then S.sound:Stop() end
        end
        local n=(S.rain>.02 and not covered and G.effects and not G.tropic) and ({0,90,170,260})[G.quality or 2]*S.rain or 0
        local snow=((S.snow or 0)>.02 and not covered and G.effects and not G.tropic) and ({30,90,170,270})[G.quality or 2]*S.snow or 0
        if snow>0 and not flakes then
            sky=Instance.new("Part") sky.Name="NYDSnow" sky.Anchored=true sky.CanCollide=false sky.CanQuery=false sky.CanTouch=false sky.CastShadow=false sky.Transparency=1 sky.Size=Vector3.new(96,1,96) sky.Parent=workspace
            flakes=Instance.new("ParticleEmitter") flakes.Texture=S.FLAKE flakes.EmissionDirection=Enum.NormalId.Bottom flakes.Speed=NumberRange.new(8,12) flakes.Lifetime=NumberRange.new(3,4) flakes.SpreadAngle=Vector2.new(16,16)
            flakes.Size=NumberSequence.new({NumberSequenceKeypoint.new(0,.13,.05),NumberSequenceKeypoint.new(1,.13,.05)}) flakes.Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,.6),NumberSequenceKeypoint.new(.15,.08),NumberSequenceKeypoint.new(.9,.1),NumberSequenceKeypoint.new(1,1)})
            flakes.Acceleration=Vector3.new(1.3,0,.8) flakes.LightInfluence=1 flakes.LightEmission=.12 flakes.Color=ColorSequence.new(Color3.fromRGB(248,251,255)) flakes.Parent=sky
        end
        if flakes then flakes.Rate=snow local cf=camera.CFrame local lead=(G.wetcab or 0)>0 and 58 or 26 sky.CFrame=CFrame.new(cf.Position+Vector3.new(cf.LookVector.X,0,cf.LookVector.Z)*lead+Vector3.new(0,24,0)) end
        if n<=0 and not host then return end
        if not host then
            host=Instance.new("Part") host.Name="NYDRain" host.Anchored=true host.CanCollide=false host.CanQuery=false host.CanTouch=false host.CastShadow=false
            host.Transparency=1 host.Size=Vector3.new(64,1,64) host.Parent=workspace
            drops=Instance.new("ParticleEmitter")
            drops.Texture="rbxasset://textures/particles/smoke_main.dds" drops.Orientation=Enum.ParticleOrientation.VelocityParallel
            drops.EmissionDirection=Enum.NormalId.Bottom drops.Speed=NumberRange.new(66,78) drops.Lifetime=NumberRange.new(.5,.6) drops.SpreadAngle=Vector2.new(3,3)
            drops.Size=NumberSequence.new(.55) drops.Squash=NumberSequence.new(2.4) drops.Transparency=NumberSequence.new(.55)
            drops.Color=ColorSequence.new(Color3.fromRGB(214,226,238)) drops.LightInfluence=1 drops.LightEmission=.1 drops.Rate=0 drops.Parent=host
        end
        local cf=camera.CFrame
        local ahead=Vector3.new(cf.LookVector.X,0,cf.LookVector.Z)
        host.CFrame=CFrame.new(cf.Position+ahead*((G.wetcab or 0)>0 and 41 or 24)+Vector3.new(0,22,0))
        drops.Rate=n
        -- rings on the ground round the player: a flat sheet of water a hand above the road
        if n>0 and floor_ and (G.quality or 2)>=2 then
            if not ground then
                ground=Instance.new("Part") ground.Name="NYDRings" ground.Anchored=true ground.CanCollide=false ground.CanQuery=false ground.CanTouch=false ground.CastShadow=false ground.Transparency=1 ground.Size=Vector3.new(58,.05,58) ground.Parent=workspace
                rings=Instance.new("ParticleEmitter") rings.Texture=S.RING rings.Orientation=Enum.ParticleOrientation.VelocityPerpendicular rings.EmissionDirection=Enum.NormalId.Top rings.Speed=NumberRange.new(.02,.03) rings.Lifetime=NumberRange.new(.28,.42)
                rings.Size=NumberSequence.new({NumberSequenceKeypoint.new(0,.12),NumberSequenceKeypoint.new(1,1.15)}) rings.Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,.45),NumberSequenceKeypoint.new(1,1)}) rings.LightInfluence=1 rings.LightEmission=.15 rings.Color=ColorSequence.new(Color3.fromRGB(226,236,246)) rings.Parent=ground
            end
            ground.CFrame=CFrame.new(cf.Position.X+ahead.X*26,floor_+.09,cf.Position.Z+ahead.Z*26) rings.Rate=({0,90,170,260})[G.quality or 2]*S.rain
        elseif rings then rings.Rate=0 end
    end
    function S.clock()
        local h=day.hour
        local name=(h>=5.35 and h<10.5) and "УТРО" or (h>=10.5 and h<16.6) and "ДЕНЬ" or (h>=16.6 and h<20.2) and "ВЕЧЕР" or "НОЧЬ"
        return string.format("%s  %02d:%02d",name,math.floor(h),math.floor(h%1*60))
    end
    return S
end
return Skies
