-- Same client and map. Substitute the exact R67 pursuit + helicopter from
-- the base commit, drive the same two streets, reverse the order on street 2.
local r68,force68=chase,street.force
local function baseline()
    R67_CHASE_CLIENT()
    R67_HELI()
    return chase,{tick=heliTick,event=function() end}
end
local r67,force67=baseline()
local speed=Vector3.new(0,0,1)
local function arm(version)
    local current=version==68 and r68 or r67
    local flight=version==68 and force68 or force67
    local tick=current.tick
    chase=current street.force=flight
    current.tick=function(dt,car,x,z,foot,_,time)
        tick(dt,car,x,z,foot,5,time)
        if version==68 then
            local at=Vector3.new(x,car.y+2,z)
            if now>=(flight.sample or 0) then
                flight.sample=now+.1
                flight.event("move",{"air",at+Vector3.new(90,180,60),speed,at,false,false})
                flight.event("move",{"tank",at+Vector3.new(0,-2,185),-speed,at,false,false})
            end
        end
    end
    return function()
        current.tick=tick current.clear()
        flight.event("drop","air") flight.event("drop","tank")
        flight.tick(.033,0,0,0)
        street.stars=0
    end
end
player:SetAttribute("Wanted",0)
local oldView=VIEW
VIEW=Vector2.new(844,390)
for _,quality in ipairs({1,2,4}) do
    G.quality=quality flow.quality=quality G.automatic=false
    local ms={[67]=0,[68]=0}
    for i,spot in ipairs({{-635.4,1300},{8,1900}}) do
        for _,rev in ipairs(i==1 and {67,68} or {68,67}) do
            local reset=arm(rev)
            local point={x=R.origin+spot[1],y=0,z=spot[2],yaw=math.pi}
            place(point)
            for k=1,405 do
                v.x=point.x v.z=point.z+k*.7 v.yaw=math.pi v.travel=math.pi v.speed=42
                flow.protect=flow.time+3 frames(1,1/30,5)
                if k%12==0 then task.wait() end
            end
            worst,total,count=0,0,0
            down[Enum.KeyCode.W]=true frames(180,1/30,3) down[Enum.KeyCode.W]=nil
            report("R68 PAIR",quality,rev,spot[1],#street.cops,string.format("%.3f",1000*total/count))
            ms[rev]+=500*total/count
            reset()
        end
    end
    report(string.format("R68 PROFILE q%d R67 %.3f R68 %.3f delta %+.2f%%",quality,ms[67],ms[68],100*(ms[68]/ms[67]-1)))
end
chase=r68 street.force=force68 VIEW=oldView
