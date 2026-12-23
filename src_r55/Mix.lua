-- Engine and impact audio from recorded CC0 sources (BigSoundBank), see assets/engine_bank.json and fx_bank.json.
-- Engine: five steady loops (idle and four rpm bands) cross-faded by rpm and pitched between bands.
-- Impacts: layered metal/glass crashes in three weights, scrape and tyre loops, and exhaust pops.
local Mixer={}
local ENGINE=71830233465767 -- engine_bank_synth: fully synthetic V8 loops (banks built from recordings never loaded in game)
local FX=93932483925239
local BANDS={ -- start, length, firing frequency (Hz) of each seamless loop inside the engine bank
    {name="idle",at=0,len=1.5,f=48},
    {name="low",at=1.8,len=1.2,f=95},
    {name="mid",at=3.3,len=1.2,f=135},
    {name="high",at=4.8,len=1.2,f=185},
    {name="top",at=6.3,len=1.2,f=232},
}
local CLIPS={crash_heavy={0,2.6},crash_mid={2.9,1.9},crash_light={5.1,1},glass={6.4,1.7},
    scrape_loop={8.4,2.04},tires_loop={10.74,2.04},pop1={13.08,.28},pop2={13.66,.28},pop3={14.24,.28},pop4={14.82,.28}}
-- R58: every kind of engine has its own voice (own synthesis, tools_sound/eng.py): start, length and true crankshaft speed of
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
    maywald={"de8",.9,.72,2,-2,-6,"deep",.1},hai={"de8",1.06,1.1,2,1,2,"deep",1,turbo=.2},
    sovereign={"lux12",1,.62,0,-1,-4,"deep",0},regent={"lux12",.96,.66,1,-1,-3,"deep",0},sonder={"lux12",1.1,1,2,1,4,"deep",.45,turbo=.3},kaban={"lux12",1.05,.82,1,1,1,"deep",.1},
    saba={"v12",.97,1.05,2,0,0,"hard",.8},valor={"v12",.93,.98,1,1,-1,"hard",.4},serafina={"v12",1.05,1.1,0,1,2,"hard",1},spectra={"v12",1,1.08,1,0,2,"hard",.9},
    aervelto={"ev",1,.5,0,0,0,"hard",0},
}
Mixer.VOICE=VOICE
local STREET={{"i4",.95,.7,1,0,-4,"hard",.05},{"i4",.88,.72,2,0,-5,"hard",.05},{"six",.85,.7,1,-1,-5,"hard",.05},{"us8",.95,.8,2,0,-4,"deep",.1}}
function Mixer.voice(s) return VOICE[s.id] or STREET[#tostring(s.name)%#STREET+1] end
function Mixer.create(parent)
    local channels={}
    local function source(name,asset,looped,region,low,mid,high)
        local src=Instance.new("Sound")
        src.Name=name
        src.SoundId=type(asset)=="number" and "rbxassetid://"..string.format("%.0f",asset) or asset
        src.Looped=looped
        src.Volume=0
        if region then
            -- Regions are clamped to the sound length, so they can only be set once the bank has loaded.
            local function cut()
                pcall(function()
                    src.PlaybackRegionsEnabled=true
                    src.PlaybackRegion=NumberRange.new(region[1],region[1]+region[2])
                    if looped then src.LoopRegion=NumberRange.new(region[1],region[1]+region[2]) end
                    src.TimePosition=region[1]
                end)
                if looped then src:Play() end
            end
            if src.IsLoaded then task.defer(cut) else src.Loaded:Once(cut) end
        end
        local eq=Instance.new("EqualizerSoundEffect")
        eq.LowGain,eq.MidGain,eq.HighGain=low or 0,mid or 0,high or 0
        eq.Parent=src
        src.Parent=parent
        if looped and not region then src:Play() end
        local c={src=src,eq=eq,high=high or 0}
        channels[#channels+1]=c
        return c
    end
    local engine={}
    for i,b in ipairs(BANDS) do engine[i]=source("Engine "..b.name,ENGINE,true,{b.at,b.len},i==1 and 3 or 1,0,0) end
    local tire=source("Tyres",FX,true,CLIPS.tires_loop,-4,0,-2)
    local scrape=source("Scrape",FX,true,CLIPS.scrape_loop,0,2,-1)
    local wind=source("Velocity",ENGINE,true,{7.8,4},-8,-2,-4)
    local road=source("Asphalt","rbxasset://sounds/action_falling.ogg",true,nil,2,-6,-12)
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
    local mix={muted=false,master=0,inside=false,pops=0,lastThrottle=0,crackle=0,lastShift=0}
    local function fire(clip,volume,speed)
        if mix.muted then return end
        local list=pool[clip]
        local pick=list[1]
        for _,c in ipairs(list) do if not c.src.IsPlaying then pick=c break end end
        pick.src.Volume=volume
        pick.src.PlaybackSpeed=speed
        if not pick.src.IsLoaded then return end
        pick.src.TimePosition=CLIPS[clip][1]
        pick.src:Play()
    end
    function mix:ready()
        return engine[2].src.IsLoaded or engine[1].src.IsLoaded
    end
    -- R48: real recorded crashes (public Roblox audio, checked to load in this experience) instead of the synthetic
    -- bank that rang like bells: car-crash takes for heavy hits, metal crunches for the body, glass on the hardest.
    local CRASH={7340406573,7340406427,7340406603,7340406550,7340406466,7340406517,7340406496,8125594257}
    local CRUNCH={9116673678,9116673944,9116709512}
    local KNOCK={7842407959,7842407284,9116709512}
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
    function mix:hit(power)
        local r=.94+math.random()*.1
        if power>.58 then
            play(CRASH,math.min(1.4,.85+power*.4),r)
            play(CRUNCH,math.min(1,.45+power*.35),r*.95)
            if power>.95 then play(GLASS,.35+.2*math.min(power,1.5),r) end
        elseif power>.2 then
            play(CRASH,.35+power*.8,r*1.04)
            play(KNOCK,.4+power*.6,r)
        else
            play(KNOCK,.18+power*1.6,r*1.05)
        end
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
        if not s.IsLoaded then return false end
        s.Volume=volume s.PlaybackSpeed=speed s.TimePosition=POPS[name][1] s:Play()
        return true
    end
    -- kind: deep, hard; strength: how loud; tail: a rattle after the first shot
    function mix:pop(n,kind,strength,tail)
        kind=kind or "hard" strength=strength or .7
        local at=0
        for i=1,n do
            task.delay(at,function()
                self.pops+=1
                local v=(self.inside and .55 or 1)*strength*(i==1 and 1 or .55+.4*math.random())
                if not bang(kind..math.random(1,3),.95*v,.88+math.random()*.24) then fire("pop"..math.random(1,4),.5*v,.7+math.random()*.25) end
            end)
            at+=.07+.1*math.random()
        end
        if tail then task.delay(at*.8,function() self.pops+=1 bang("crack"..math.random(1,3),.6*strength*(self.inside and .55 or 1),.9+math.random()*.2) end) end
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
                local c=source("Engine "..kind..i,b.id,true,{r[1],r[2]},0,0,0)
                c.grit=Instance.new("DistortionSoundEffect") c.grit.Priority=3 c.grit.Level=.05 c.grit.Parent=c.src
                local comp=Instance.new("CompressorSoundEffect") comp.Threshold=-14 comp.Ratio=3 comp.Attack=.01 comp.Release=.12 comp.GainMakeup=2 comp.Priority=1 comp.Parent=c.src
                c.rpm=r[3] t[i]=c
            end
            sets[kind]=t
        end
        return t
    end
    local spool,belt
    local function rest(t) for _,c in ipairs(t) do if c.src.Volume~=0 then c.src.Volume=0 end if c.src.IsPlaying then c.src:Pause() end end end
    local function sing(self,s,voice,t,load,inside,dt)
        for k,o in pairs(sets) do if o~=t then rest(o) end end
        local red=s.red or 7000
        -- the needle follows the crankshaft, not the frame
        self.turn=(self.turn or 1)+(math.max(850,self.rev*red)*voice[2]-(self.turn or 1))*math.min(1,dt*22)
        local r=self.turn
        local gain=voice[3]*(s.loud or 1)*(.42+.58*load)*(.72+.28*math.clamp(self.rev,0,1))
        for i,c in ipairs(t) do
            local w=0
            if r<=t[1].rpm then w=i==1 and 1 or 0
            elseif r>=t[#t].rpm then w=i==#t and 1 or 0
            else
                local up=t[i+1] and math.log(r/c.rpm)/math.log(t[i+1].rpm/c.rpm)
                local down=t[i-1] and math.log(r/t[i-1].rpm)/math.log(c.rpm/t[i-1].rpm)
                local x=up and up>=0 and up<1 and 1-up or down and down>=0 and down<1 and down or 0
                x=math.clamp((x-.18)/.64,0,1)
                w=math.sin(x*math.pi/2)
            end
            c.src.Volume=self.master*gain*w*2.4
            if w>.01 then
                if not c.src.IsPlaying and c.src.IsLoaded then c.src:Play() end
                c.src.PlaybackSpeed=math.clamp(r/c.rpm,.5,2.6)
                c.eq.LowGain=voice[4]+1+load*2 c.eq.MidGain=voice[5]+load*2-1
                c.eq.HighGain=math.max(-40,voice[6]+((s.loud or 1)-1)*5-(1-load)*7-(inside and 9 or 0))
                c.grit.Level=(.02+.16*load*math.clamp(self.rev,0,1))*(1+((s.loud or 1)-1)*.8)
            elseif c.src.IsPlaying then c.src:Pause() end
        end
    end
    local function extra(self,voice,load,inside,on) -- turbine and belt compressor, the hum of an electric car
        local a=on and (voice.turbo or 0) or 0
        local b=on and (voice.whine or voice[1]=="ev" and 1.4 or 0) or 0
        if Mixer.POPBANK==0 then return end
        if a>0 and not spool then spool=source("Turbine",Mixer.POPBANK,true,POPS.spool,-12,0,0) end
        if b>0 and not belt then belt=source("Compressor",Mixer.POPBANK,true,POPS.whine,-8,0,-2) end
        self.boost=(self.boost or 0)+((load>.6 and self.rev or 0)-(self.boost or 0))*(load>.6 and .035 or .12)
        if spool then spool.src.Volume=self.master*a*.16*self.boost*(inside and 1.2 or 1) spool.src.PlaybackSpeed=.55+.75*self.boost end
        if belt then belt.src.Volume=self.master*b*(voice[1]=="ev" and .05+.2*load or .17*load)*math.clamp(self.rev*1.2,.05,1) belt.src.PlaybackSpeed=(voice[1]=="ev" and .22 or .45)+1.05*self.rev end
    end
    mix.bang=bang mix.setOf=setOf
    function mix:kind(s) return Mixer.voice(s)[7] end
    function mix:tick(s,v,dt,inside,garage)
        if self.inside~=inside then
            self.inside=inside
            for _,c in ipairs(channels) do c.eq.HighGain=c.high-(inside and 9 or 0) end
        end
        local wanted=(self.muted or v.failed) and 0 or garage and .3*(self.away or 1) or inside and .7 or .9
        self.master=self.master+(wanted-self.master)*math.min(1,dt*7)
        local rpm,drive=v.rpm,v.throttle
        local voice=Mixer.voice(s)
        self.rev=rpm
        local own=voice[1]~="ev" and setOf(voice[1]) or nil
        local ready=voice[1]=="ev" and Mixer.POPBANK~=0 or false
        if own then ready=true for _,c in ipairs(own) do if not c.src.IsLoaded then ready=false end end end
        -- Firing frequency of a V8 from idle (~48 Hz) to redline (~250 Hz), scaled per car.
        local f=(48+rpm*205)*(s.tone or 1)^.35
        local load=drive*(v.shift>0 and .3 or 1)
        local gain=(.55+.45*load)*(s.name=="NORD" and .9 or 1)
        local weights={}
        for i,b in ipairs(BANDS) do weights[i]=0 end
        if f<=BANDS[1].f then weights[1]=1
        else
            for i=1,#BANDS-1 do
                local a,b=BANDS[i],BANDS[i+1]
                if f<=b.f or i==#BANDS-1 then
                    local t=math.clamp((f-a.f)/(b.f-a.f),0,1)
                    weights[i]=math.cos(t*math.pi/2) weights[i+1]=math.sin(t*math.pi/2)
                    break
                end
            end
        end
        if ready and own then sing(self,s,voice,own,load,inside,dt) elseif ready then for _,o in pairs(sets) do rest(o) end end
        extra(self,voice,load,inside,not garage or true)
        for i,c in ipairs(engine) do
            local w=ready and 0 or weights[i]
            -- Louder, fuller engine: the bank is mono and quiet, so it sits well above the effects bus.
            c.src.Volume=self.master*gain*w*(i==1 and 1.7 or 1.45)*(inside and .85 or 1)
            if not c.grit then
                c.grit=Instance.new("DistortionSoundEffect") c.grit.Priority=3 c.grit.Parent=c.src
                local comp=Instance.new("CompressorSoundEffect") comp.Threshold=-16 comp.Ratio=3 comp.Attack=.01 comp.Release=.12 comp.GainMakeup=2 comp.Priority=1 comp.Parent=c.src
            end
            c.grit.Level=.06+.26*load*math.clamp(rpm,0,1)
            c.src.PlaybackSpeed=math.clamp(f/BANDS[i].f,.55,1.9)
            c.eq.HighGain=c.high-(inside and 9 or 0)-(1-load)*6
            c.eq.MidGain=load*3-1
            c.eq.LowGain=(c.low or 0)+2+load*2
        end
        local air=math.clamp(math.abs(v.speed)/245,0,1.35)
        tire.src.Volume=self.master*math.clamp((v.slide-.15)*.4,0,.45)
        tire.src.PlaybackSpeed=.85+air*.25
        local rubbing=(v.scrape or 0)
        scrape.src.Volume=self.master*math.clamp(rubbing*.6,0,.45)
        scrape.src.PlaybackSpeed=.8+air*.4
        road.src.Volume=self.master*(v.surface=="grass" and .22 or v.surface=="dirt" and .26 or .1)*air
        road.src.PlaybackSpeed=.55+air*.95
        wind.src.Volume=self.master*.27*air*air
        wind.src.PlaybackSpeed=.64+air*.48
        -- Overrun crackle: lifting off the throttle at high rpm, and every upshift, pops the exhaust.
        local lifted=self.lastThrottle>.6 and drive<.2 and rpm>.5
        local shifted=v.shift>0 and self.lastShift<=0 and rpm>.45 and drive>.4
        local eager=math.min(1.3,voice[8]*(s.popsK or 1)+(s.popsAdd or 0))
        if not garage and eager>.04 and (lifted or shifted) then
            local hot=math.clamp(eager*(.55+.6*rpm),0,1.2)
            if shifted then if math.random()<.35+.65*eager then self:pop(1,voice[7],.55+.45*hot) end
            else self:pop(math.max(1,math.floor(hot*3+math.random())),voice[7],.6+.4*hot,hot>.6 and math.random()<hot) end
            self.crackle=.25+.6*eager
        end
        if not garage and (voice.turbo or 0)>=.4 and (lifted or shifted) and (self.boost or 0)>.35 then bang("bov",.5*voice.turbo*(inside and .8 or 1),.9+math.random()*.2) end
        if self.crackle>0 then
            self.crackle=self.crackle-dt
            if drive<.15 and rpm>.4 and math.random()<dt*7*eager then self:pop(1,voice[7],.35+.4*math.random()) end
        end
        self.lastThrottle=drive self.lastShift=v.shift
        local tunnel=v.edge and v.edge.k==1 and v.edge.s>12800 and v.edge.s<13290
        reverb.WetLevel=(tunnel or v.edge and v.edge.tunnel) and -7 or -55
    end
    return mix
end
return Mixer
