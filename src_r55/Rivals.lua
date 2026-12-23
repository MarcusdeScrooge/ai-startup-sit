-- R55: the rivals in a street race. Each has a name, a skill and a temper. They drive by the same rules as the player:
-- a corner allows so much, an engine pulls so much. Their pace leans on how far they are from the player: ahead of him
-- they take it easier and make a mistake now and then, behind him they try a little harder. Nobody jumps, nobody drives
-- faster than his car can, and over the last part of the course nobody helps or hurts anybody.
local Rivals={}
local min,max,abs,clamp,sqrt=math.min,math.max,math.abs,math.clamp,math.sqrt
Rivals.names={"МАРКО","ДЖЕЙД","РИКО","СОНЯ","ТОММИ","ЛЕЙЛА","ВИНС","НИНА"}
-- the car a course is made for, how much the rivals follow the player's own class, and how well they drive
Rivals.level={
    {title="ЛЕГКО",accel=36,top=222,grip=.97,follow=.9,pace=.825},
    {title="НОРМАЛЬНО",accel=42,top=250,grip=1.01,follow=.82,pace=.845},
    {title="ТРУДНО",accel=52,top=296,grip=1.07,follow=.6,pace=.845},
}
-- pull of an engine at a speed: the same shape as in Dynamics (gear changes cost a little)
local function pull(s,v)
    return max(1,s.accel*(1-.57*min(1,v/s.top))*.93-(2.65+v*.017+9.3*(v/s.top)^2))
end
Rivals.pull=pull
-- o: path, total, level (1-3), spec (the player's car), form (-3..3: his last results), at (Life.at), lane (Chase.lane), random
function Rivals.field(o)
    local rnd=o.random or math.random
    local L=Rivals.level[o.level or 2]
    local me=o.spec.base or o.spec -- they race the car, not its tuning
    local F={cars={},s=0,speed=0,lane=0,lost=0}
    local function blend(k,ratio) return (me[k] or L[k])*L.follow+L[k]*(1-L.follow) end
    local base={accel=blend("accel"),top=blend("top"),grip=blend("grip")}
    local form=clamp(o.form or 0,-3,3)
    local who={} for i=1,#Rivals.names do who[i]=i end
    local tempers={{skill=1.01,gap=.1,push=.17},{skill=.94,gap=-.3,push=.15},{skill=.845,gap=-1,push=.15}}
    for i=1,o.count or 3 do
        local t=tempers[(i-1)%3+1]
        F.cars[i]={name=Rivals.names[table.remove(who,1+math.floor(rnd()*#who))],gap=t.gap,push=t.push,
            pace=L.pace*(o.trim or 1)*(t.skill+(rnd()-.5)*.12)*(1+.02*form),spec=base,mood=1,err=0,errAt=6+rnd()*14,prefer=(rnd()-.5)*8,go=.1+rnd()*.45}
    end
    -- the player: where he is on the course, how fast, how far from the middle; called every frame
    function F.player(s,speed,lane,dt)
        F.s,F.lane=s,lane
        F.speed+=(speed-F.speed)*min(1,dt*1.2)
        F.now=speed
    end
    local obs={}
    -- one decision, ten times a second. a: the car on the course (s, lane, velocity); returns the speed it wants
    function F.think(c,a,time,all)
        if time<c.go then return 0 end
        local dt=clamp(time-(c.last or time-.1),0,.4) c.last=time
        local done=a.s/o.total
        -- seconds between him and the player, measured at the speed of the race
        local flow=max(75,F.speed*.5+a.velocity*.5)
        local gap=(a.s-F.s)/flow-c.gap
        local want=1
        if gap>0 then want=1-.2*clamp((gap-.4)/2.4,0,1) else want=1+c.push*clamp((-gap-.2)/1.5,0,1) end
        -- the end of the course is fair: nobody is helped any more, and nobody suddenly finds a new gear either
        if done>.85 then want=min(c.mood,1) end
        c.mood+=clamp(want-c.mood,-.07*dt,.05*dt)
        c.gapNow=gap
        -- a small mistake: braking too late, a wide line; more often when he is ahead and feels safe
        if time>c.errAt then
            c.err=time+.9+rnd()*.7 c.errAt=time+(gap>1 and 9 or 17)+rnd()*14 c.wide=(rnd()<.5 and -1 or 1)*(3+rnd()*3)
        end
        local slip=time<c.err
        local pace=c.pace*c.mood*(slip and .84 or 1)*(time<(c.shaken or 0) and .88 or 1)
        local _,_,_,top=o.at(o.path,a.s+a.velocity*.12)
        local corner=min(top,300)*sqrt(122*c.spec.grip*.95/118)
        -- corners by skill, straights by the engine
        local goal=top<235 and corner*pace or c.spec.top*(.9+.1*pace)*min(1,pace+.1)
        a.pull=pull(c.spec,a.velocity)*clamp(.55+.45*pace/.88,.6,1.06)
        -- the lane: round the others and round the player, never into him
        local n=0
        local function add(s,d,v)
            local ds=s-a.s
            if ds>-26 and ds<150 then n+=1 local q=obs[n] or {} obs[n]=q q.s,q.d,q.v,q.w,q.long=s,d,v,0,0 end
        end
        for _,b in ipairs(all) do if b~=a and b.kind==9 then add(b.s,b.lane,b.velocity) end end
        add(F.s,F.lane,F.now or F.speed)
        local home=slip and c.wide or c.prefer
        if top<150 then home*=.4 end
        local lane,limit=home,goal
        if n>0 then lane,limit=o.lane(obs,n,a.s,a.lane,a.velocity,home,goal,-12.4,12.4,false) end
        a.desired=lane
        if a.s>o.total then return min(goal,90) end
        return min(goal,limit)
    end
    function F.hit(c,time) c.shaken=time+1.6 end
    return F
end
return Rivals
