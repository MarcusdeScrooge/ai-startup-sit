-- Engine and impact audio from recorded CC0 sources (BigSoundBank), see assets/engine_bank.json and fx_bank.json.
-- Engine: five steady loops (idle and four rpm bands) cross-faded by rpm and pitched between bands.
-- Impacts: layered metal/glass crashes in three weights, scrape and tyre loops, and exhaust pops.
local Mixer={}
local ENGINE=71830233465767 -- engine_bank_synth: fully synthetic V8 loops (banks built from recordings never loaded in game)
local FX=93932483925239
local AIR=81096570520600 -- R122: tools/sound/air.py: wind 0-6, tyres 6.5-12.5, four cars passing from 13 every 1.6 s
local BANDS={ -- start, length, firing frequency (Hz) of each seamless loop inside the engine bank
    {name="idle",at=0,len=1.5,f=48},
    {name="low",at=1.8,len=1.2,f=95},
    {name="mid",at=3.3,len=1.2,f=135},
    {name="high",at=4.8,len=1.2,f=185},
    {name="top",at=6.3,len=1.2,f=232},
}
local CLIPS={crash_heavy={0,2.6},crash_mid={2.9,1.9},crash_light={5.1,1},glass={6.4,1.7},
    scrape_loop={8.4,2.04},tires_loop={10.74,2.04},pop1={13.08,.28},pop2={13.66,.28},pop3={14.24,.28},pop4={14.82,.28}}
-- R58: pre-existing imported sample banks (tools/sound/eng.json): start, length and crankshaft speed of
-- five loops. A car has the loops of its engine, its own pitch, tone, exhaust and habits.
local BANK={us8={id=82756313378754,{0.12,1.63771,806},{2.0977,1.67741,1860},{4.1151,1.70322,3100},{6.1583,1.69354,4464},{8.1919,1.691,5890}},de8={id=138042907194021,{0.12,1.76472,884},{2.2247,1.70587,2040},{4.2706,1.69413,3400},{6.3047,1.69118,4896},{8.3359,1.70898,6460}},race8={id=88944425700616,{0.12,1.57599,1066},{2.036,1.60975,2460},{3.9857,1.60975,4100},{5.9355,1.60569,5904},{7.8812,1.60206,7790}},six={id=97637021380727,{0.12,1.70041,988},{2.1604,1.68422,2280},{4.1846,1.70526,3800},{6.2299,1.71052,5472},{8.2804,1.69528,7220}},i6={id=117064124560474,{0.12,1.70041,988},{2.1604,1.68422,2280},{4.1846,1.70526,3800},{6.2299,1.71052,5472},{8.2804,1.69528,7220}},i4={id=117289576670604,{0.12,1.73077,1040},{2.1908,1.7,2400},{4.2308,1.71,4000},{6.2808,1.70834,5760},{8.3291,1.70526,7600}},v12={id=78601633196685,{0.12,1.64834,1092},{2.1083,1.71429,2520},{4.1626,1.71429,4200},{6.2169,1.70635,6048},{8.2633,1.69925,7980}},lux12={id=82331557033501,{0.12,1.69231,780},{2.1523,1.72413,1740},{4.2164,1.69655,2900},{6.253,1.6954,4176},{8.2884,1.69873,5510}}}
local POPS={deep1={0,0.62},deep2={0.71,0.62},deep3={1.42,0.62},hard1={2.13,0.62},hard2={2.84,0.62},hard3={3.55,0.62},crack1={4.26,0.75},crack2={5.1,0.75},crack3={5.94,0.75},bov={6.78,0.55},spool={7.52,1},whine={8.81,1}}
Mixer.BANK=BANK Mixer.POPBANK=106300204668653
-- bank, pitch, volume, bass, middle, treble, pops (kind, how eager 0..1), turbo, belt compressor
local VOICE={
    kanzo={"i4",1,.8,0,0,0,"hard",.15},zhiga={"i4",.86,.8,1,2,-4,"hard",.1},asti={"i4",.94,.95,2,0,1,"hard",.8,turbo=1},kiri={"i4",1.04,1,0,1,3,"hard",1,turbo=.8},
    braunhof={"race8",1,1,0,1,2,"hard",.7},rampart={"us8",1.02,1.1,3,0,0,"deep",.8,whine=1},ironvale={"us8",.98,1.05,3,1,-1,"deep",.6},phoenix={"us8",.93,1.05,4,0,-1,"deep",.55},
    rod={"us8",1.05,1.12,2,2,1,"deep",.75},canyon={"us8",.88,.9,4,-1,-3,"deep",.2},
    zuffen={"six",1,1,1,0,1,"hard",.75,turbo=.4},miravo={"six",.95,.95,1,-1,0,"hard",.55,turbo=.6},tozzo={"i6",1,.95,0,1,1,"hard",.35},suprema={"i6",.95,1.02,2,0,0,"hard",.9,turbo=1},
    gelande={"de8",.94,1.05,3,0,0,"deep",.8,turbo=.2},kaveria={"de8",1.03,1,1,0,1,"deep",.6,turbo=.3},vantor={"de8",.95,.92,2,-1,-2,"deep",.4,turbo=.3},torvane={"de8",1,1.06,2,1,1,"deep",.85,turbo=.3},
    maywald={"de8",.9,.72,2,-2,-6,"deep",.1,turbo=.22},hai={"de8",1.06,1.1,2,1,2,"deep",1,turbo=.2},
    sovereign={"lux12",1,.62,0,-1,-4,"deep",0},regent={"lux12",.96,.66,1,-1,-3,"deep",0,turbo=.23},sonder={"lux12",1.1,1,2,1,4,"deep",.45,turbo=.3},kaban={"lux12",1.05,.82,1,1,1,"deep",.1},
    saba={"v12",.97,1.05,2,0,0,"hard",.8},valor={"v12",.93,.98,1,1,-1,"hard",.4},serafina={"v12",1.05,1.1,0,1,2,"hard",1},spectra={"v12",1,1.08,1,0,2,"hard",.9},
    aervelto={"ev",1,.5,0,0,0,"hard",0},
    -- R65: actual vehicle engine families, with the existing audio banks only. SIROCCO
    -- is a pitch-corrected approximation (12-cylinder sample, 10/12 speed), not a V10 recording.
    r63_sirocco={"v12",1,1.04,0,1.2,2.4,"hard",.50,cyl=10,loopRatio=10/12,popSpeed=1.08},
    r63_velaro={"race8",1,1.06,-1.2,2,4,"hard",.38,cyl=8,loopRatio=1,popSpeed=1.13,openRoof=true},
    r64_vxr={"de8",1,1.03,2.5,-1,-1.5,"deep",.24,turbo=1.15,cyl=8,loopRatio=1,popSpeed=.84},
}
-- Auction finish is the same open-top car and has the same engine, not another voice.
VOICE.r64_velaro_notte=VOICE.r63_velaro
-- R88: the old cars of the yard
VOICE.puck={"i4",.93,.85,1,0,-1,"hard",.2} VOICE.kasten={"i4",.8,.78,2,1,-4,"hard",.08} VOICE.stamm={"i4",.76,.76,2,1,-5,"hard",.05} VOICE.lord={"i6",.9,.82,1,0,-3,"hard",.1}
VOICE.treff={"i6",.98,.92,1,1,0,"hard",.25} VOICE.funfer={"i6",.93,.94,2,1,0,"hard",.3} VOICE.sek={"us8",.92,.88,3,0,-4,"deep",.15} VOICE.evo30={"i4",1.02,1,0,2,2,"hard",.6}
-- R101
VOICE.spirit={"i6",1.12,1.02,0,2,3,"hard",1.1,turbo=1} VOICE.impera={"us8",.80,.9,5,-1,-4,"deep",.22} VOICE.wagon71={"i4",.70,.82,2,1,-2,"hard",.10} VOICE.pico={"i4",1.02,.8,0,2,1,"hard",.22} VOICE.falke={"race8",.84,1.08,3,1,0,"deep",.9,turbo=.5} VOICE.titan={"us8",.74,1.2,6,-1,-5,"deep",.8} -- R150
VOICE.roadster={"ev",1.12,.55,0,0,1,"hard",0} VOICE.nevara={"ev",.90,.62,2,0,0,"hard",0} VOICE.rivolto={"v12",1.08,1.12,1,1,3,"hard",1} VOICE.tempesta={"v12",1.04,1.18,1,1,3,"hard",1} VOICE.kohinoor=VOICE.regent VOICE.uno={"race8",1.05,1.08,1,1,2,"deep",.9,turbo=.9} -- R161
VOICE.haul85={"i4",.78,.86,3,1,-3,"hard",.12} VOICE.carib={"us8",.84,.86,4,-1,-4,"deep",.18} VOICE.skyr={"i6",1.02,1.04,1,1,1,"hard",.95,turbo=1} VOICE.flugel={"i6",.86,.92,2,2,-1,"hard",.35}
VOICE.bars={"de8",.76,1,4,-1,-6,"deep",.08,turbo=.6} VOICE.kyber={"ev",.82,.55,2,0,0,"hard",0} VOICE.agerra={"race8",.96,1.12,2,1,2,"deep",1,turbo=.7}
VOICE.street_swat={"de8",.72,1,4,-1,-6,"deep",.1,turbo=.6} VOICE.street_bastion=VOICE.street_swat VOICE.street_btr={"de8",.6,1.1,5,-1,-8,"deep",.05,turbo=.8} -- R89
VOICE.street_gpolice=VOICE.gelande VOICE.street_garmy=VOICE.gelande -- R83
VOICE.street_police={"us8",.96,.9,2,0,-2,"deep",.2} VOICE.street_police97={"us8",.99,.92,2,1,-1,"deep",.2}
VOICE.unit9_cruiser=VOICE.street_police97 VOICE.unit9_pursuit=VOICE.street_police VOICE.unit9_gelande=VOICE.street_gpolice VOICE.unit9_bastion=VOICE.street_swat VOICE.unit9_zero=VOICE.r91_bolide or VOICE.bolide -- R104
Mixer.VOICE=VOICE
local STREET={{"i4",.95,.7,1,0,-4,"hard",.05},{"i4",.88,.72,2,0,-5,"hard",.05},{"six",.85,.7,1,-1,-5,"hard",.05},{"us8",.95,.8,2,0,-4,"deep",.1}}
function Mixer.voice(s)
    local voice=VOICE[s.id]
    -- These eight cars received a street_ prefix in R53; keep their documented motor,
    -- but do not guess the cylinder count of anonymous traffic designs (e.g. another KIRI sedan).
    if not voice and s.street and s.kind~="МАШИНА С УЛИЦЫ" and s.id and string.sub(s.id,1,7)=="street_" then
        voice=VOICE[string.sub(s.id,8)]
    end
    return voice or STREET[#tostring(s.name)%#STREET+1]
end
local function cabinHigh(voice,inside)
    return inside and (voice.openRoof and 2.5 or 9) or 0
end
local function clampEQ(v) return math.clamp(v,-80,10) end
-- This is only the pitch target for already-authorized samples, not an oscillator.
-- Combustion frequency of a four-stroke engine: RPM * cylinders / 120.
local function fallbackFrequency(s,voice,rpm)
    if voice.cyl then return math.max(850,rpm*(s.red or 7000))*voice.cyl/120 end
    return (48+rpm*205)*(s.tone or 1)^.35 -- keep the legacy fallback for undocumented engines
end
-- Find the two adjacent native RPM loops; equal-power interpolation, including exact knots.
-- Source RPM selection is independent of the V10 pitch correction to the V12 recording.
function Mixer.bandBlend(rows,r)
    local lo,hi,blend=1,1,0
    if r>=rows[#rows][3] then lo=#rows hi=lo
    elseif r>rows[1][3] then
        for i=1,#rows-1 do
            if r<=rows[i+1][3] then
                lo,hi=i,i+1
                blend=math.clamp(math.log(r/rows[i][3])/math.log(rows[i+1][3]/rows[i][3]),0,1)
                break
            end
        end
    end
    return lo,hi,blend
end
Mixer.fallbackFrequency=fallbackFrequency
function Mixer.create(parent)
    local channels={}
    local function source(name,asset,looped,region,low,mid,high,deferred)
        local src=Instance.new("Sound")
        src.Name=name
        src.SoundId=type(asset)=="number" and "rbxassetid://"..string.format("%.0f",asset) or asset
        src.Looped=looped
        src.Volume=0
        local eq=Instance.new("EqualizerSoundEffect")
        eq.LowGain,eq.MidGain,eq.HighGain=low or 0,mid or 0,high or 0
        eq.Parent=src
        local c={src=src,eq=eq,low=low or 0,mid=mid or 0,high=high or 0,region=region,regionReady=not region}
        channels[#channels+1]=c
        local function cut()
            if c.regionReady or c.regionBad or not src.Parent or not src.IsLoaded then return end
            -- Do not let a late load start an inactive engine or play a wrong/whole bank.
            if src.TimeLength<region[1]+region[2]-.03 then c.regionBad=true return end
            c.regionReady=pcall(function()
                src.PlaybackRegionsEnabled=true
                local finish=math.min(src.TimeLength,region[1]+region[2])
                src.PlaybackRegion=NumberRange.new(region[1],finish)
                if looped then src.LoopRegion=NumberRange.new(region[1],finish) end
                src.TimePosition=region[1]
            end)
            if c.regionReady and looped and not deferred then src:Play() c.started=true end
        end
        c.prepare=region and cut or nil
        src.Parent=parent
        if region then
            if src.IsLoaded then cut() else src.Loaded:Once(cut) end
        elseif looped and not deferred then src:Play() c.started=true end
        return c
    end
    local function loaded(c)
        if c.src.IsLoaded and not c.regionReady and c.prepare then c.prepare() end
        return c.regionReady and c.src.IsLoaded
    end
    -- Explicitly start downloading the selected bank; do not make silent unplayed loops
    -- wait for the game's later global audio preload. Asset fetching is off the render path.
    local function warm(t)
        local pending={}
        for _,c in ipairs(t) do if not c.src.IsLoaded then pending[#pending+1]=c.src end end
        if #pending>0 then task.spawn(function()
            pcall(function() game:GetService("ContentProvider"):PreloadAsync(pending) end)
            for _,c in ipairs(t) do if c.src.Parent and c.src.IsLoaded and c.prepare then c.prepare() end end
        end) end
    end
    local function pause(c)
        if c.src.Volume~=0 then c.src.Volume=0 end
        if c.src.IsPlaying then c.src:Pause() end
    end
    local function loopVolume(c,volume)
        if volume<=.002 then pause(c) return end
        c.src.Volume=volume
        if loaded(c) and not c.src.IsPlaying then
            if c.started then c.src:Resume()
            else
                if c.region then c.src.TimePosition=c.region[1] end
                c.src:Play() c.started=true
            end
        end
    end
    local engine={}
    for i,b in ipairs(BANDS) do engine[i]=source("Engine "..b.name,ENGINE,true,{b.at,b.len},i==1 and 3 or 1,0,0,true) end
    warm(engine)
    local tire=source("Tyres",FX,true,CLIPS.tires_loop,-4,0,-2)
    local scrape=source("Scrape","rbxassetid://81303521669751",true,{34.655,2.4},0,0,0) -- R80: the last piece of the crash bank
    local wind=source("Velocity",ENGINE,true,{7.8,4},-8,-2,-4)
    local road=source("Asphalt","rbxasset://sounds/action_falling.ogg",true,nil,2,-6,-12)
    -- R122: speed is heard: wind that grows and rises, the roar of the tyres on asphalt. Until the bank is there the two old loops play.
    local gale=source("Wind",AIR,true,{0,6},0,0,0,true)
    local tread=source("Tread",AIR,true,{6.5,6},0,0,0,true)
    warm({gale,tread})
    -- cars that go by: a few sounds with a place in the world, taken in turn
    local passers,passAt,passN,lane={},0,0,setmetatable({},{__mode="k"})
    local function passer()
        passN+=1 local i=(passN-1)%4+1 local p=passers[i]
        if not p then
            local h=Instance.new("Part") h.Name="PassingCar" h.Anchored=true h.CanCollide=false h.CanQuery=false h.CanTouch=false h.CastShadow=false h.Transparency=1 h.Size=Vector3.new(.2,.2,.2) h.Parent=workspace
            local s=Instance.new("Sound") s.Name="Passing" s.SoundId="rbxassetid://"..string.format("%.0f",AIR) s.RollOffMode=Enum.RollOffMode.InverseTapered s.RollOffMinDistance=16 s.RollOffMaxDistance=130
            s.PlaybackRegionsEnabled=true s.PlaybackRegion=NumberRange.new(13+1.6*(i-1),14.4+1.6*(i-1)) s.Parent=h
            p={h=h,s=s} passers[i]=p
        end
        return p
    end
    local pool={}
    local function shot(clip,count,low,mid,high)
        pool[clip]={}
        for i=1,count do pool[clip][i]=source(clip..i,FX,false,CLIPS[clip],low,mid,high) end
    end
    -- R48: crash clips of the synthetic bank are no longer used (recorded takes below)
    for k=1,4 do shot("pop"..k,2,4,1,-2) end
    local reverb=Instance.new("ReverbSoundEffect")
    reverb.DecayTime=1.1 reverb.Density=.75 reverb.WetLevel=-50
    reverb.Parent=engine[3].src
    local mix={muted=false,master=0,inside=false,pops=0,lastThrottle=0,crackle=0,lastShift=0,epoch=0,audioEpoch=0,engineOn=true}
    local function fire(clip,volume,speed)
        if mix.muted then return end
        local list=pool[clip]
        local pick=list[1]
        for _,c in ipairs(list) do if not c.src.IsPlaying then pick=c break end end
        if not loaded(pick) then return end
        -- A saturated one-shot slot is explicitly restarted, never Play() on a
        -- still-playing source (native Played may otherwise not fire/replay).
        if pick.src.IsPlaying then pick.src:Stop() end
        pick.src.Volume=volume
        pick.src.PlaybackSpeed=speed
        pick.src.TimePosition=CLIPS[clip][1]
        pick.src:Play()
    end
    function mix:ready()
        return self.audioReady==true
    end
    -- R48: real recorded crashes (public Roblox audio, checked to load in this experience) instead of the synthetic
    -- bank that rang like bells: car-crash takes for heavy hits, metal crunches for the body, glass on the hardest.
    local CRASH={7340406573,7340406427,7340406603,7340406550,7340406466,7340406517,7340406496,8125594257}
    local CRUNCH={9116673678,9116673944,9116709512}
    local KNOCK={9116709512,9116673944} -- R137: without the two "bullet metal impact", they ring when played slowly
    local GLASS={118987440163311,74769245504800,91763489012023}
    local takes={}
    local function take(id)
        local list=takes[id]
        if not list then
            list={}
            for i=1,2 do
                local s=Instance.new("Sound")
                s.Name="Impact "..id s.SoundId="rbxassetid://"..string.format("%.0f",id) s.Volume=0
                local eq=Instance.new("EqualizerSoundEffect") eq.HighGain=0 eq.Parent=s
                s.Parent=parent list[i]={src=s,eq=eq,high=0} channels[#channels+1]=list[i]
            end
            takes[id]=list
        end
        return list
    end
    for _,group in ipairs({CRASH,CRUNCH,KNOCK,GLASS}) do for _,id in ipairs(group) do take(id) end end
    local function play(group,volume,speed)
        if mix.muted then return end
        local list=take(group[math.random(1,#group)])
        local pick=list[1]
        for _,c in ipairs(list) do if not c.src.IsPlaying then pick=c break end end
        pick.src.Volume=volume pick.src.PlaybackSpeed=speed pick.src.TimePosition=0
        if pick.src.IsLoaded then pick.src:Play() end
    end
    mix.play=play
    -- R80: the crashes. One bank of our own: twenty-four takes mixed from recordings (sheet steel, doors, crushed cans, broken panes,
    -- a grinding gate) with a deep thump under them. By the force of the blow light, middle or heavy ones, glass and falling
    -- pieces on top of them, and never the same take twice running. The older single recordings stay as a reserve while it loads.
    -- R137, the owner: "bells ring in a crash". They were in our own bank: rolling over and falling pieces had clean tones, the scrape was made
    -- of nothing else. tools/sound/crash_bank.py takes them out and tells how (old bank: 90697422186291).
    local CRASHES="rbxassetid://81303521669751"
    local TAKES={l={{.1,.666},{.986,.291},{1.497,.366},{2.084,.577}},m={{2.881,1.024},{4.125,1.175},{5.519,1.162},{6.901,1.114},{8.235,1.108}},
        h={{9.563,2.203},{11.986,2.332},{14.539,1.9},{16.658,2.077},{18.956,2.163}},r={{21.338,1.344},{22.903,1.269},{24.392,1.506}},
        g={{26.118,.919},{27.257,1.036},{28.513,1.041}},d={{29.774,1.334},{31.328,1.273},{32.821,1.614}},s={{34.655,2.4}}}
    mix.TAKES=TAKES mix.log={}
    local near,far,recent={},{},{}
    local function voices(list,n,where)
        for i=#list+1,n do
            local s=Instance.new("Sound") s.Name="Crash "..i s.SoundId=CRASHES s.Volume=0 s.RollOffMode=Enum.RollOffMode.InverseTapered s.RollOffMinDistance=26 s.RollOffMaxDistance=520
            local holder
            if where then
                holder=Instance.new("Part") holder.Name="NYDCrashSound" holder.Anchored=true holder.CanCollide=false holder.CanQuery=false holder.CanTouch=false holder.CastShadow=false holder.Transparency=1 holder.Size=Vector3.new(.2,.2,.2)
                holder.CFrame=CFrame.new(0,-300,0) holder.Parent=workspace s.Parent=holder
            else s.Parent=parent end
            list[i]={s=s,holder=holder,till=0}
        end
    end
    voices(near,8) voices(far,5,true)
    -- which take: anyone but the last two of its kind
    local function choose(kind)
        local list,was=TAKES[kind],recent[kind] or {}
        local pick=1
        for _=1,8 do pick=math.random(1,#list) if pick~=was[1] and (#list<4 or pick~=was[2]) then break end end
        recent[kind]={pick,was[1]}
        return list[pick],pick
    end
    -- kind, loudness, speed; at: a place in the world, nil = the driver's own car
    local function crash(kind,volume,speed,at)
        if mix.muted then return false end
        local pool_=at and far or near
        local t=os.clock()
        local v=pool_[1] for _,q in ipairs(pool_) do if q.till<v.till then v=q end end
        if not v.s.IsLoaded and not mix.testing then return false end
        local clip,pick=choose(kind)
        mix.log[#mix.log+1]=kind..pick if #mix.log>(mix.testing and 400 or 40) then table.remove(mix.log,1) end
        if v.s.IsPlaying then v.s:Stop() end
        if v.holder then v.holder.CFrame=CFrame.new(at) end
        v.s.PlaybackRegion=NumberRange.new(clip[1],clip[1]+clip[2]) v.s.PlaybackRegionsEnabled=true
        v.s.PlaybackSpeed=speed v.s.Volume=volume v.s.TimePosition=clip[1] v.s:Play()
        v.till=t+clip[2]/speed
        return true
    end
    mix.crash=crash
    local function later(t,f) task.delay(t,function() if not mix.muted then f() end end) end
    function mix:patrolStrike(kind)
        if self.muted then return end
        if not crash("l",self.master*.5,1.1+math.random()*.2) then play(KNOCK,self.master*.39,1.12+math.random()*.11) end
        if kind=="glass" and not crash("g",self.master*.6,1.05+math.random()*.1) then play(GLASS,self.master*.32,1.09) end
    end
    -- power 0..1.4; hit: what was hit (Dynamics.impact), it colours the sound
    function mix:hit(power,hit)
        local r=.93+math.random()*.13
        local kind=hit and hit.kind
        if kind=="pole" then r*=1.07 elseif kind=="object" then r*=.95 end
        local ok
        if kind=="roll" then ok=crash("r",math.clamp(.45+power*.8,.4,1.25),r) if power>.45 then later(.05,function() crash("m",.5,r*.9) end) end
        elseif power>.55 then
            ok=crash("h",math.min(1.5,.95+power*.45),r)
            if ok then
                later(.02+math.random()*.03,function() crash("m",.55,r*.86) end) -- the body gives way behind the bumper
                if power>.7 or hit and hit.side then later(.05+math.random()*.05,function() crash("g",.4+.3*math.min(power,1.2),.95+math.random()*.12) end) end
                later(.55+math.random()*.3,function() crash("d",.4+.25*math.min(power,1.2),.9+math.random()*.2) end)
            end
        elseif power>.2 then
            ok=crash("m",.55+power*.95,r)
            if ok and hit and hit.side and power>.36 then later(.05,function() crash("g",.4,1+math.random()*.1) end) end
            if ok and power>.38 then later(.4+math.random()*.25,function() crash("d",.3,.95+math.random()*.2) end) end
        else ok=crash("l",.3+power*2,r*1.03) end
        if ok then return end
        if power>.58 then play(CRASH,math.min(1.4,.85+power*.4),r) play(CRUNCH,math.min(1,.45+power*.35),r*.95) if power>.95 then play(GLASS,.35+.2*math.min(power,1.5),r) end
        elseif power>.2 then play(CRASH,.35+power*.8,r*1.04) play(KNOCK,.4+power*.6,r)
        else play(KNOCK,.18+power*1.6,r*1.05) end
    end
    -- somebody else's crash: heard from where it happens
    function mix:knock(at,power,kind)
        local r=.92+math.random()*.16
        if power<.1 then return end
        crash(kind or power>.62 and "h" or power>.22 and "m" or "l",math.clamp(.5+power*1.1,.4,1.6),r,at)
        if power>.62 and kind~="r" then later(.06,function() crash("g",.8,r*1.04,at) end) end
    end
    -- A short two-note chime: a job accepted or paid.
    function mix:chime()
        if self.muted then return end
        for i=0,1 do task.delay(i*.13,function()
            local c=Instance.new("Sound") c.SoundId="rbxasset://sounds/electronicpingshort.wav" c.Volume=.5 c.PlaybackSpeed=1+.33*i
            c.Parent=game:GetService("SoundService") c:Play() game:GetService("Debris"):AddItem(c,3)
        end) end
    end
    -- ---------- R58: shots from the exhaust: each one is heard, and the flame comes with it (mix.pops counts them)
    local shots={}
    -- Only the exhaust pools. Impacts, chimes, tyre/road/air loops remain separate.
    local function stopShots()
        for _,list in pairs(shots) do for _,c in ipairs(list) do
            c.src.Volume=0 if c.src.IsPlaying then c.src:Stop() end
        end end
        for _,list in pairs(pool) do for _,c in ipairs(list) do
            c.src.Volume=0 if c.src.IsPlaying then c.src:Stop() end
        end end
    end
    local function clipOf(name)
        local list=shots[name]
        if not list then
            list={at=0}
            for i=1,(name=="bov" and 1 or 2) do list[i]=source("Exhaust "..name..i,Mixer.POPBANK,false,POPS[name],0,0,0) end
            shots[name]=list
        end
        return list
    end
    local function bang(name,volume,speed)
        if mix.muted then return false end
        local list=clipOf(name)
        list.at=list.at%#list+1
        local s=list[list.at].src
        if not loaded(list[list.at]) then return false end
        if s.IsPlaying then s:Stop() end
        s.Volume=volume s.PlaybackSpeed=speed s.TimePosition=POPS[name][1] s:Play()
        return true
    end
    -- kind: deep, hard; strength: how loud; tail: a rattle after the first shot
    function mix:pop(n,kind,strength,tail)
        kind=kind or "hard" strength=strength or .7
        local at=0 local epoch=self.epoch local pitch=self.currentVoice and self.currentVoice.popSpeed or 1
        local aEpoch=self.audioEpoch local audible=not self.muted
        local function canPlay() return audible and self.audioEpoch==aEpoch and not self.muted end
        local function valid() return self.epoch==epoch and self.engineOn end
        for i=1,n do
            task.delay(at,function()
                if not valid() then return end
                self.pops+=1
                local v=(self.cabinShot or 1)*strength*(i==1 and 1 or .55+.4*math.random())
                if canPlay() and not bang(kind..math.random(1,3),.95*v,pitch*(.88+math.random()*.24)) then
                    fire("pop"..math.random(1,4),.5*v,pitch*(.7+math.random()*.25))
                end
            end)
            at+=.07+.1*math.random()
        end
        if tail then task.delay(at*.8,function()
            if not valid() then return end
            self.pops+=1
            if canPlay() then bang("crack"..math.random(1,3),.6*strength*(self.cabinShot or 1),pitch*(.9+math.random()*.2)) end
        end) end
    end
    -- the loops of one kind of engine, made when a car with it is driven for the first time
    local sets={}
    local function setOf(kind)
        local b=BANK[kind]
        if not b then return nil end
        local t=sets[kind]
        if not t then
            t={}
            for i,r in ipairs(b) do
                local c=source("Engine "..kind..i,b.id,true,{r[1],r[2]},0,0,0,true)
                c.grit=Instance.new("DistortionSoundEffect") c.grit.Priority=3 c.grit.Level=.05 c.grit.Parent=c.src
                local comp=Instance.new("CompressorSoundEffect") comp.Threshold=-14 comp.Ratio=3 comp.Attack=.01 comp.Release=.12 comp.GainMakeup=2 comp.Priority=1 comp.Parent=c.src
                c.rpm=r[3] t[i]=c
            end
            sets[kind]=t warm(t)
        end
        return t
    end
    local spool,belt,activeSet,bovWarmed
    local function rest(t) if t then for _,c in ipairs(t) do pause(c) end end end
    local function singer(self,s,voice,t,load,inside,dt)
        local red=s.red or 7000
        local target=math.max(850,self.rev*red)*voice[2]
        self.turn=(self.turn or target)+(target-(self.turn or target))*math.min(1,dt*22)
        local r=self.turn
        local lo,hi,blend=Mixer.bandBlend(BANK[voice[1]],r)
        local gain=voice[3]*(s.loud or 1)*(.42+.58*load)*(.72+.28*math.clamp(self.rev,0,1))
        local mask=cabinHigh(voice,inside)
        for i,c in ipairs(t) do
            local w=i==lo and math.cos(blend*math.pi/2) or i==hi and math.sin(blend*math.pi/2) or 0
            if w>0 then
                c.src.PlaybackSpeed=math.clamp((r/c.rpm)*(voice.loopRatio or 1),.5,2.6)
                c.eq.LowGain=clampEQ(voice[4]+1+load*2) c.eq.MidGain=clampEQ(voice[5]+load*2-1)
                c.eq.HighGain=clampEQ(voice[6]+((s.loud or 1)-1)*5-(1-load)*7-mask)
                c.grit.Level=math.clamp((.02+.16*load*math.clamp(self.rev,0,1))*(1+((s.loud or 1)-1)*.8),0,1)
            end
            loopVolume(c,self.master*gain*w*2.4)
        end
    end
    local function extra(self,voice,load,inside,on,dt)
        local a=on and (voice.turbo or 0) or 0
        local b=on and (voice.whine or voice[1]=="ev" and 1.4 or 0) or 0
        if Mixer.POPBANK==0 then return end
        if a>0 and not spool then spool=source("Turbine",Mixer.POPBANK,true,POPS.spool,-12,0,0,true) warm({spool}) end
        -- The pressure valve is a single lazy channel; fetch its existing clip with
        -- the turbo so the first genuine high-pressure release does not wait on I/O.
        if a>=.4 and not bovWarmed then bovWarmed=true warm(clipOf("bov")) end
        if b>0 and not belt then belt=source("Compressor",Mixer.POPBANK,true,POPS.whine,-8,0,-2,true) warm({belt}) end
        -- Preserve the 60 Hz response at other frame rates while avoiding stale boost
        -- from the last vehicle. Inactive/muted/failed motors cannot play boost.
        local target=a>0 and load>.6 and math.clamp(self.rev,0,1) or 0
        self.boost=(self.boost or 0)+(target-(self.boost or 0))*(1-math.exp(-math.max(0,dt)*(target>0 and 2.14 or 7.67)))
        if spool then
            spool.src.PlaybackSpeed=.55+.75*self.boost
            spool.eq.HighGain=clampEQ(-cabinHigh(voice,inside)*.4)
            loopVolume(spool,self.master*a*.16*self.boost*(inside and 1.2 or 1))
        end
        if belt then
            belt.src.PlaybackSpeed=(voice[1]=="ev" and .22 or .45)+1.05*self.rev
            loopVolume(belt,self.master*b*(voice[1]=="ev" and .05+.2*load or .17*load)*math.clamp(self.rev*1.2,.05,1))
        end
    end
    mix.bang=bang mix.setOf=setOf
    -- R122: a car of the street that has just gone past: heard where it is, louder the faster the two passed one another
    function mix:traffic(cars,v,dt)
        passAt=math.max(0,passAt-dt)
        if self.muted or not cars or not loaded(gale) then return end
        local fx,fz=math.sin(v.yaw),-math.cos(v.yaw)
        for _,a in ipairs(cars) do
            local dx,dz=a.x-v.x,a.z-v.z
            local ahead=dx*fx+dz*fz
            local was=lane[a]
            if ahead>-60 and ahead<60 and math.abs((a.y or 0)-(v.y or 0))<9 then
                lane[a]=ahead
                if was and passAt==0 and (was>0)~=(ahead>0) and math.abs(was-ahead)<40 then
                    local side=math.abs(-dx*fz+dz*fx)
                    local rel=math.abs(v.speed-(a.velocity or 0)*(math.sin(a.yaw or 0)*fx-math.cos(a.yaw or 0)*fz))
                    if side<30 and rel>45 and a.obj then
                        local p=passer() passAt=.16
                        p.h.CFrame=CFrame.new(a.x,(a.y or 0)+2,a.z)
                        p.s.Volume=math.clamp((rel-30)/170,.12,1)*(self.inside and .6 or 1.15)*math.min(1,self.master/.7)
                        p.s.PlaybackSpeed=.82+math.min(.42,rel/600)+math.random()*.1
                        p.s.TimePosition=p.s.PlaybackRegion.Min p.s:Play() self.passed=(self.passed or 0)+1
                    end
                end
            elseif was then lane[a]=nil end
        end
    end
    function mix:kind(s) return Mixer.voice(s)[7] end
    function mix:tick(s,v,dt,inside,garage)
        local rpm,drive=v.rpm,v.throttle
        local voice=Mixer.voice(s)
        local changed=self.currentID~=s.id or self.currentState~=v
        local failed=v.failed==true
        if changed or (failed and self.engineOn) then
            self.epoch+=1 self.crackle=0 self.lastThrottle=drive self.lastShift=v.shift
            self.releaseGrace=0 self.ventArmed=false self.ventCooldown=0
            stopShots()
        end
        if changed then self.turn=nil self.boost=0 end
        self.currentID=s.id self.currentState=v self.currentVoice=voice self.engineOn=not failed
        -- Muting stops existing exhaust clips immediately and invalidates their scheduled audio,
        -- including a quick mute/unmute within a crackle. Visual exhaust events remain physical.
        if self.muted and not self.lastMuted then
            self.audioEpoch+=1
            stopShots()
        end
        self.lastMuted=self.muted
        local mask=cabinHigh(voice,inside)
        if self.inside~=inside or changed then
            self.inside=inside
            for _,c in ipairs(channels) do c.eq.HighGain=clampEQ(c.high-mask) end
        end
        self.cabinShot=inside and (voice.openRoof and .87 or .55) or 1
        local wanted=(self.muted or v.failed) and 0 or garage and .3*(self.away or 1) or inside and (voice.openRoof and .84 or .7) or .9
        self.master=self.master+(wanted-self.master)*math.min(1,dt*7)
        self.rev=rpm
        local own=voice[1]~="ev" and setOf(voice[1]) or nil
        local ready=voice[1]=="ev" and Mixer.POPBANK~=0 or false
        if own then ready=true for _,c in ipairs(own) do if not loaded(c) then ready=false break end end end
        local chosen=ready and own or nil
        -- The old branch only silenced old sets after the replacement bank loaded.
        -- On every bank switch remove old Sound volumes, even if the new bank is absent.
        if activeSet~=chosen then rest(activeSet) activeSet=chosen end
        self.mode=chosen and voice[1] or ready and "ev" or "fallback"
        self.audioReady=ready and own~=nil or self.mode=="fallback" and (loaded(engine[1]) or loaded(engine[2])) or false
        local f=fallbackFrequency(s,voice,rpm)
        local load=drive*(v.shift>0 and .3 or 1)
        local gain=(.55+.45*load)*(s.name=="NORD" and .9 or 1)
        if voice.cyl then gain=gain*voice[3]*(s.loud or 1) end
        local low,high,blend=1,1,0
        if f>=BANDS[#BANDS].f then low=#BANDS high=low
        elseif f>BANDS[1].f then
            for i=1,#BANDS-1 do
                if f<=BANDS[i+1].f then
                    low,high=i,i+1 blend=math.clamp((f-BANDS[i].f)/(BANDS[i+1].f-BANDS[i].f),0,1) break
                end
            end
        end
        if chosen then singer(self,s,voice,chosen,load,inside,dt) end
        local boostBefore=self.boost or 0
        extra(self,voice,load,inside,self.engineOn and not self.muted,dt)
        if self.mode=="ev" then self.audioReady=belt~=nil and loaded(belt) end
        for i,c in ipairs(engine) do
            local w=not ready and (i==low and math.cos(blend*math.pi/2) or i==high and math.sin(blend*math.pi/2) or 0) or 0
            local cab=inside and (voice.openRoof and .96 or .85) or 1
            if not c.grit then
                c.grit=Instance.new("DistortionSoundEffect") c.grit.Priority=3 c.grit.Parent=c.src
                local comp=Instance.new("CompressorSoundEffect") comp.Threshold=-16 comp.Ratio=3 comp.Attack=.01 comp.Release=.12 comp.GainMakeup=2 comp.Priority=1 comp.Parent=c.src
            end
            if w>0 then
                c.grit.Level=math.clamp((.06+.26*load*math.clamp(rpm,0,1))*(voice.cyl and (1+((s.loud or 1)-1)*.5) or 1),0,1)
                c.src.PlaybackSpeed=math.clamp(f/BANDS[i].f,.55,voice.cyl and 3.2 or 1.9)
                c.eq.HighGain=clampEQ(c.high+(voice.cyl and voice[6]+((s.loud or 1)-1)*5 or 0)-mask-(1-load)*6)
                c.eq.MidGain=clampEQ(load*3-1+(voice.cyl and voice[5] or 0))
                c.eq.LowGain=clampEQ(2+load*2+(voice.cyl and c.low+voice[4] or 0))
            end
            loopVolume(c,self.master*gain*w*(i==1 and 1.7 or 1.45)*cab)
        end
        local air=math.clamp(math.abs(v.speed)/245,0,1.35)
        tire.src.Volume=self.master*math.clamp((v.slide-.15)*.4,0,.45)
        tire.src.PlaybackSpeed=.85+air*.25
        local puncture=v.ballistic and v.ballistic.count>0 and not v.airborne
        local pulse=puncture and math.min(1,air*5)*(.13+.064*math.sin(v.spin or 0)) or 0
        local rubbing=math.max(v.scrape or 0,pulse,v.dragging or 0)
        scrape.src.Volume=self.master*math.clamp(rubbing*.6,0,.45)
        scrape.src.PlaybackSpeed=.8+air*.4
        local loose=v.surface=="grass" or v.surface=="dirt"
        local new=loaded(gale) and loaded(tread) and not garage
        road.src.Volume=self.master*(v.surface=="grass" and .22 or v.surface=="dirt" and .26 or new and 0 or .1)*air
        road.src.PlaybackSpeed=.55+air*.95
        wind.src.Volume=new and 0 or self.master*.27*air*air
        wind.src.PlaybackSpeed=.64+air*.48
        do -- R122
            local a=math.min(1.15,air) local open=inside and voice.openRoof
            local g=new and .68*math.clamp((a-.14)/.86,0,1.15)^1.5*(open and .95 or inside and .5 or 1) or 0
            local t=new and not v.airborne and .46*math.min(1,a*1.25)^1.1*(inside and .8 or 1)*(loose and .2 or 1) or 0
            loopVolume(gale,self.master*g) loopVolume(tread,self.master*t)
            if g>0 then gale.src.PlaybackSpeed=.78+.5*a gale.eq.HighGain=clampEQ(-9*(1-math.min(1,a))-(inside and not open and 14 or 0)) end
            if t>0 then tread.src.PlaybackSpeed=.62+.55*a tread.eq.HighGain=clampEQ(-7*(1-math.min(1,a))-(inside and not open and 11 or 0)+(self.wet and 5 or 0)) tread.eq.LowGain=inside and 3 or 0 end
        end
        -- Dynamics smooths throttle across fixed physics steps. A single-frame >.6
        -- to <.2 test never triggers under normal input. Arm on real load; consume
        -- once on release within half a second, not on small repeated pedal changes.
        -- Pressure vents earlier than exhaust crackle; use pressure before this
        -- frame's decay, never a remembered high boost from several seconds ago.
        local lifted,vent=false,false
        local turbo=(voice.turbo or 0)>=.4
        self.ventCooldown=math.max(0,(self.ventCooldown or 0)-math.max(0,dt))
        if garage or not self.engineOn then self.releaseGrace=0 self.ventArmed=false
        elseif drive>.6 then
            self.releaseGrace=.5
            if turbo and load>.6 and self.ventCooldown==0 and math.max(boostBefore,self.boost or 0)>.35 then self.ventArmed=true end
        else
            local grace=self.releaseGrace or 0
            if drive<.2 and grace>0 then
                lifted=not changed and rpm>.5 self.releaseGrace=0
            else self.releaseGrace=math.max(0,grace-math.max(0,dt)) end
            if drive<.52 and self.ventArmed then
                vent=not changed and boostBefore>.35 self.ventArmed=false
            end
        end
        local shifted=not changed and self.engineOn and v.shift>0 and self.lastShift<=0 and rpm>.45 and drive>.4
        local eager=math.min(1.3,voice[8]*(s.popsK or 1)+(s.popsAdd or 0))
        if not garage and eager>.04 and (lifted or shifted) then
            local hot=math.clamp(eager*(.55+.6*rpm),0,1.2)
            if shifted then if math.random()<.35+.65*eager then self:pop(1,voice[7],.55+.45*hot) end
            else self:pop(math.max(1,math.floor(hot*3+math.random())),voice[7],.6+.4*hot,hot>.6 and math.random()<hot) end
            self.crackle=.25+.6*eager
        end
        if not garage and turbo and (vent or shifted and boostBefore>.35) then
            -- A clutch shift can vent this same pressure before the pedal reaches
            -- the release threshold. Do not restart the valve clip twice within it.
            self.ventArmed=false
            if self.ventCooldown==0 then
                bang("bov",.5*voice.turbo*(inside and .8 or 1),.9+math.random()*.2)
                self.ventCooldown=.18
            end
        end
        if not garage and self.engineOn and self.crackle>0 then
            self.crackle=self.crackle-dt
            if drive<.15 and rpm>.4 and math.random()<dt*7*eager then self:pop(1,voice[7],.35+.4*math.random()) end
        end
        if garage then self.crackle=0 end
        self.lastThrottle=drive self.lastShift=v.shift
        local tunnel=v.edge and v.edge.k==1 and v.edge.s>12800 and v.edge.s<13290
        reverb.WetLevel=(tunnel or v.edge and v.edge.tunnel) and -7 or -55
    end
    return mix
end
return Mixer
