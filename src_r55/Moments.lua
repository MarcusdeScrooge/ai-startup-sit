-- R55 (Claude, look): small things that make the city breathe. Pigeons that fly up in front of the car, steam from the
-- manholes that thickens at night and at dawn, a siren far away, and one word when the sun stands between the avenues.
-- Everything is pooled, nothing runs on LOW or with the effects switched off.
local Moments={}
local V,C,A=Vector3.new,CFrame.new,CFrame.Angles
local sin,cos,abs,min,max=math.sin,math.cos,math.abs,math.min,math.max
function Moments.new(c)
    local G,R,player,ui=c.G,c.R,c.player,c.ui
    local M={state="none"}
    local birds,nextAt,look={},os.clock()+12,0
    local TONES={0x6E747E,0x565B64,0x8B8F96,0xB9B6AE}
    local function piece(size,color) local p=G.part(workspace,C(0,-95,0),size,color,Enum.Material.SmoothPlastic) p.CanCollide=false p.CanQuery=false p.CanTouch=false p.CastShadow=false return p end
    local function pose(b,flap)
        b.body.CFrame=b.cf
        for i,q in ipairs({-1,1}) do b.wing[i].CFrame=b.cf*C(q*.13,.1,0)*A(0,0,q*flap)*C(q*(flap>1.3 and .1 or .34),0,.05) end
    end
    local function gone() for _,b in ipairs(birds) do b.body.CFrame=C(0,-95,0) for _,w in ipairs(b.wing) do w.CFrame=C(0,-95,0) end end M.state="none" end
    local function settle(x,z,yaw)
        local e,_,along=R.near(x,z)
        if not e or e.k~=4 or e.curb>18.5 then return false end
        local dir=(e.dx*sin(yaw)-e.dz*cos(yaw))>0 and 1 or -1
        local s=along+dir*(62+math.random()*26)
        if s<30 or s>e.len-30 then return false end
        local side=math.random()<.5 and -1 or 1
        local off=side*(e.curb+3.6)
        local px,pz=e.a.x+e.dx*s-e.dz*off,e.a.z+e.dz*s+e.dx*off
        local y=e.a.y+s*(e.grade or 0)
        local n=({0,5,6,8})[G.quality or 2]
        for i=1,n do
            local b=birds[i]
            if not b then
                b={body=piece(V(.3,.3,.72),TONES[1+i%#TONES]),wing={piece(V(.62,.05,.4),TONES[1+(i+1)%#TONES]),piece(V(.62,.05,.4),TONES[1+(i+1)%#TONES])}} birds[i]=b
            end
            local a,r=i*2.4,.7+i*.38
            b.cf=C(px+cos(a)*r,y+.5,pz+sin(a)*r)*A(0,a*1.7,0)
            pose(b,1.45)
        end
        for i=n+1,#birds do birds[i].body.CFrame=C(0,-95,0) end
        M.at,M.y,M.count,M.state=V(px,y,pz),y,n,"sit"
        return true
    end
    local siren,horn
    local hornAt=os.clock()+40
    local sirenAt=os.clock()+70
    -- x, z, yaw, speed of the player; outside: in the open city
    function M.tick(dt,x,z,yaw,speed,outside,driving)
        local now=os.clock()
        local on=outside and G.effects and (G.quality or 2)>=2
        local hour=c.light.day.hour
        if not on then if M.state~="none" then gone() end
        elseif M.state=="none" then
            if now>nextAt then nextAt=now+3 if hour>6.1 and hour<19 and c.light.rain<.05 and abs(speed)<230 and settle(x,z,yaw) then nextAt=now+1e9 end end
        elseif M.state=="sit" then
            local d=math.sqrt((M.at.X-x)^2+(M.at.Z-z)^2)
            if d<(driving and 22+abs(speed)*.2 or 11) then
                M.state="fly" M.t=0 M.flights=(M.flights or 0)+1
                local away=V(M.at.X-x,0,M.at.Z-z) away=away.Magnitude>.1 and away.Unit or V(0,0,1)
                for i=1,M.count do local b=birds[i] b.v=away*(9+i%3*3)+V((math.random()-.5)*15,11+math.random()*6,(math.random()-.5)*15) b.late=math.random()*.3 end
            elseif d>150 then gone() nextAt=now+6 end
        else
            M.t+=dt
            for i=1,M.count do
                local b=birds[i]
                if M.t>b.late then
                    b.v+=V(0,(M.t<.8 and 4 or -1.5),0)*dt
                    local p=b.cf.Position+b.v*dt
                    b.cf=CFrame.lookAt(p,p+V(b.v.X,b.v.Y*.35,b.v.Z))
                    pose(b,sin(M.t*(30+i*2)+i)*.95)
                end
            end
            if M.t>3.4 then gone() nextAt=now+18+math.random()*26 end
        end
        if now<look then return end
        look=now+1
        -- steam: thick at night and at dawn, a trace by day
        local list=G.steams
        if list then
            local k=(hour>19.5 or hour<8) and 1.7 or .45
            for i=#list,1,-1 do local s=list[i] if not s.e.Parent then table.remove(list,i) elseif s.k~=k then s.k=k s.e.Rate=s.rate*k end end
        end
        -- the sun stands exactly over the cross streets before sunset
        if on and driving and not M.told and hour>16.5 and hour<17.7 and c.light.rain<.05 and sin(yaw)<-.96 and abs(speed)<160 and c.calm() then
            M.told=true ui:message("СОЛНЦЕ МЕЖДУ НЕБОСКРЁБАМИ   •   ВРЕМЯ ДЛЯ ФОТО",4.6,c.now())
        end
        -- a tug on the river, heard from the blocks near the water
        if on and now>hornAt and c.calm() then
            hornAt=now+80+math.random()*110
            local edge=min(abs(x-R.origin+2700),abs(x-R.origin-2700))
            if edge<1500 and not c.mix.muted then
                if not horn then
                    horn=Instance.new("Sound") horn.Name="River horn" horn.SoundId="rbxassetid://9120287709" horn.Parent=game:GetService("SoundService") -- Pro Sound Effects
                    local eq=Instance.new("EqualizerSoundEffect") eq.HighGain=-24 eq.MidGain=-6 eq.LowGain=2 eq.Priority=2 eq.Parent=horn
                    local rv=Instance.new("ReverbSoundEffect") rv.DecayTime=5 rv.WetLevel=0 rv.DryLevel=-7 rv.Priority=1 rv.Parent=horn
                end
                horn.Volume=.24*(1-edge/1500) horn.PlaybackSpeed=.8+math.random()*.12 horn:Play()
            end
        end
        -- far away somebody is in a hurry
        if on and now>sirenAt and c.calm() and not c.mix.muted then
            sirenAt=now+100+math.random()*140
            if not siren then
                siren=Instance.new("Sound") siren.Name="Distant siren" siren.SoundId=c.bank siren.Volume=0
                local eq=Instance.new("EqualizerSoundEffect") eq.HighGain=-32 eq.MidGain=-9 eq.LowGain=1 eq.Priority=2 eq.Parent=siren
                local rv=Instance.new("ReverbSoundEffect") rv.DecayTime=4.5 rv.WetLevel=-1 rv.DryLevel=-9 rv.Priority=1 rv.Parent=siren
                siren.Parent=game:GetService("SoundService")
            end
            task.spawn(function()
                local t0=os.clock() repeat task.wait(.1) until siren.IsLoaded or os.clock()-t0>4
                if not siren.IsLoaded then return end
                pcall(function() siren.PlaybackRegionsEnabled=true siren.PlaybackRegion=NumberRange.new(1,9) end)
                siren.PlaybackSpeed=.94 siren.TimePosition=1 siren:Play()
                t0=os.clock()
                repeat local k=(os.clock()-t0)/7.5 siren.Volume=c.mix.muted and 0 or .13*max(0,sin(min(1,k)*math.pi)) task.wait(.05) until k>=1
                siren:Stop()
            end)
        end
    end
    return M
end
return Moments
