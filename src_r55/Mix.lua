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
    function mix:pop(n)
        for i=1,n do
            task.delay((i-1)*(.05+math.random()*.07),function()
                fire("pop"..math.random(1,4),.22+math.random()*.18,.7+math.random()*.25)
            end)
        end
        self.pops=self.pops+n
    end
    function mix:tick(s,v,dt,inside,garage)
        if self.inside~=inside then
            self.inside=inside
            for _,c in ipairs(channels) do c.eq.HighGain=c.high-(inside and 9 or 0) end
        end
        local wanted=(self.muted or v.failed) and 0 or garage and .3*(self.away or 1) or inside and .7 or .9
        self.master=self.master+(wanted-self.master)*math.min(1,dt*7)
        local rpm,drive=v.rpm,v.throttle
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
        for i,c in ipairs(engine) do
            local w=weights[i]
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
        if not garage and (lifted or shifted) then self:pop(shifted and 1 or math.random(2,4)) self.crackle=.45 end
        if self.crackle>0 then
            self.crackle=self.crackle-dt
            if drive<.15 and rpm>.4 and math.random()<dt*9 then self:pop(1) end
        end
        self.lastThrottle=drive self.lastShift=v.shift
        local tunnel=v.edge and v.edge.k==1 and v.edge.s>12800 and v.edge.s<13290
        reverb.WetLevel=(tunnel or v.edge and v.edge.tunnel) and -7 or -55
    end
    return mix
end
return Mixer
