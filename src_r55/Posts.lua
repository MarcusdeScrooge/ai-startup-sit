-- R81: lamp posts, signals and poles that a fast car knocks over. The collision world (Region) decides that the bolts shear off and
-- lets the car through; here the whole post, with its arm, lamp and signs, topples over its foot, clangs on the road, lies there
-- for a while, fades away and stands again when nobody is near.
local Posts={}
local V,C=Vector3.new,CFrame.new
local UP=V(0,1,0)
local OFF=Color3.fromRGB(120,118,112)
function Posts.install(G,R,o) -- o: knock(at,power,kind), eye() -> camera CFrame
    local space=R.space
    local list={}
    local function lamps(q,off)
        for _,item in ipairs(G.lampHeads or {}) do
            if q.set[item[1]] then
                item.off=off or nil
                if off then item[1].Material=Enum.Material.SmoothPlastic item[1].Color=OFF end
            end
        end
    end
    -- R126: a light thing tumbles over the pavement and comes to lie on its side
    local function tumble(q)
        local s=1-math.exp(-1.9*q.t)
        q.slip=q.reach*s q.a=q.whole*math.min(1,s*1.12)
        local y=math.max(0,q.hop*q.t-34*q.t*q.t)
        local sn,cs=math.sin(q.a),math.cos(q.a)
        return C(q.foot+q.dir*q.slip+(q.push or V())+V(0,y+math.abs(sn)*q.r-math.min(0,cs*q.tall),0))*CFrame.fromAxisAngle(q.axis,q.a)*C(-q.foot)
    end
    -- a hydrant that was torn off: a fountain for half a minute
    local spouts=0
    local function spout(at)
        if spouts>=2 then return end spouts+=1
        local k=({.35,.6,.85,1})[G.quality or 2] or .6
        local p=Instance.new("Part") p.Name="Spout" p.Anchored=true p.CanCollide=false p.CanTouch=false p.CanQuery=false p.CastShadow=false p.Transparency=1 p.Size=V(.8,.2,.8) p.CFrame=C(at+V(0,.3,0)) p.Parent=workspace
        local function water(rate,speed,life,size0,size1,spread,clear,down)
            local e=Instance.new("ParticleEmitter") e.Texture="rbxasset://textures/particles/smoke_main.dds" e.EmissionDirection=Enum.NormalId.Top e.Rate=rate*k e.Speed=speed e.Lifetime=life e.SpreadAngle=Vector2.new(spread,spread)
            e.Acceleration=V(0,down,0) e.Rotation=NumberRange.new(0,360) e.LightInfluence=1 e.Color=ColorSequence.new(Color3.fromRGB(226,238,246))
            e.Size=NumberSequence.new({NumberSequenceKeypoint.new(0,size0),NumberSequenceKeypoint.new(1,size1)}) e.Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,clear),NumberSequenceKeypoint.new(.7,clear+.2),NumberSequenceKeypoint.new(1,1)}) e.Parent=p return e
        end
        local a,b=water(120,NumberRange.new(44,52),NumberRange.new(1.4,1.7),.7,3.4,4,.3,-58),water(26,NumberRange.new(5,14),NumberRange.new(.8,1.4),1.4,5.5,70,.62,-8)
        task.delay(24,function() a.Enabled=false b.Enabled=false task.wait(2.2) p:Destroy() spouts-=1 end)
    end
    local function place(q)
        if q.light then local f=tumble(q) for _,k in ipairs(q.parts) do if k.p.Parent then k.p.CFrame=f*k.cf end end return end
        local e=1-(1-math.min(1,q.t/.45))^2
        local f=C(q.foot+q.dir*(q.slip*e)+(q.push or V()))*CFrame.fromAxisAngle(q.axis,q.a)*C(-q.foot)
        for _,k in ipairs(q.parts) do if k.p.Parent then k.p.CFrame=f*k.cf end end
    end
    -- how far it can lean before an end touches the ground
    local function limit(q)
        for a=1.56,.9,-.04 do
            local low=1e9
            local f=CFrame.fromAxisAngle(q.axis,a)
            for _,k in ipairs(q.parts) do
                local s=k.p.Size
                if k.cf.Position.Y+s.Y*.5-q.foot.Y<4 then continue end -- the block at the foot may sink a little
                local at=f*(k.cf.Position-q.foot)
                local r=f*k.cf.Rotation
                low=math.min(low,at.Y-.5*(math.abs(r.RightVector.Y)*s.X+math.abs(r.UpVector.Y)*s.Y+math.abs(r.LookVector.Y)*s.Z))
            end
            if low>-.35 then return a end
        end
        return .9
    end
    space.onSnap=function(b,vx,vz)
        local parts={}
        local q={o=b,parts=parts,set={},t=0,a=0,rest=0,still=nil}
        for _,p in ipairs(b.post or {}) do
            if p.Parent then
                if b.tree and G.fell then G.fell(p) end
                parts[#parts+1]={p=p,cf=p.CFrame,solid=p.CanCollide,clear=p.Transparency} q.set[p]=true
                p.CanCollide=false
            end
        end
        if #parts==0 then return end
        local pace=math.sqrt(vx*vx+vz*vz)
        q.dir=pace>.1 and V(vx/pace,0,vz/pace) or V(0,0,-1)
        -- R96: it topples forward and to its own side of the car, never along the roof of the one that hit it
        local car=o.car and o.car()
        if car then
            local s=q.dir.X*(b.z-car.z)-q.dir.Z*(b.x-car.x)
            q.dir=(CFrame.Angles(0,(s>=0 and -1 or 1)*1.05,0)*q.dir).Unit
        end
        q.axis=UP:Cross(q.dir)
        q.foot=V(b.x,b.base,b.z)
        q.w=.7+math.min(1.1,pace*.007) q.slip=math.min(5.5,pace*.036)
        q.top=b.tree and 1.44 or limit(q)
        if b.light then
            local s=b.size q.light=true q.r=math.max(s[1],s[3])*.5 q.tall=s[2] q.hop=7+math.min(16,pace*.13)
            local far=math.min(34,4+pace*.24) local to=space.clip(q.foot+V(0,1.6,0),q.foot+V(0,1.6,0)+q.dir*far) -- not through a wall
            q.reach=math.max(1,(to-q.foot-V(0,1.6,0)).Magnitude-1) q.whole=math.pi*(.5+(s[2]<6 and math.floor(math.min(pace,150)/55) or 0))
        end
        if b.hydrant then spout(q.foot) end
        lamps(q,true)
        list[#list+1]=q
        o.knock(q.foot+V(0,2,0),math.clamp(pace/130,.3,1),nil) if G.tally then G.tally("posts") end
        if G.shards then G.shards(C(q.foot),V(0,1,0),V(0,.6,0),V(vx,0,vz)*.5,Color3.fromRGB(120,122,126),.3,false) end
    end
    local function stand(q)
        for _,k in ipairs(q.parts) do
            local p=k.p
            if p.Parent then
                p.CFrame=k.cf p.CanCollide=k.solid p.Transparency=k.clear if q.o.tree and G.fell then G.fell(p,true) end
                for _,s in ipairs(p:GetChildren()) do if s:IsA("SurfaceGui") then s.Enabled=true end end
            end
        end
        q.o.off=nil lamps(q,false)
    end
    -- a post that lies in the way of the car is shoved aside by its bumper
    local function shove(q,car,dt)
        if q.gone or q.a<.9 then return end
        local tall=q.tall if not tall then tall=0 for _,k in ipairs(q.parts) do tall=math.max(tall,k.cf.Position.Y+k.p.Size.Y*.5-q.foot.Y) end q.tall=tall end
        local foot=q.foot+q.dir*q.slip+(q.push or V())
        local t=math.clamp((car.x-foot.X)*q.dir.X+(car.z-foot.Z)*q.dir.Z,0,tall)
        local dx,dz=foot.X+q.dir.X*t-car.x,foot.Z+q.dir.Z*t-car.z
        local s,c=math.sin(car.yaw),math.cos(car.yaw)
        local side,long=dx*c+dz*s,dx*s-dz*c
        local a,b=4.3-math.abs(side),8.6-math.abs(long)
        if a<=0 or b<=0 then return end
        local way=V(-q.dir.Z,0,q.dir.X) if way.X*dx+way.Z*dz<0 then way=-way end
        q.push=(q.push or V())+way*math.min(a,b,dt*(16+math.abs(car.speed or 0)*.6))
        place(q)
    end
    function G.posts(dt)
        if #list==0 then return end
        local car=o.car and o.car()
        local eye=o.eye()
        for i=#list,1,-1 do
            local q=list[i]
            local alive=false
            for _,k in ipairs(q.parts) do if k.p.Parent then alive=true break end end
            if not alive then table.remove(list,i) continue end -- the block was taken down; it is built anew with a new post
            q.t+=dt
            if car then shove(q,car,dt) end
            local d=q.foot-eye.Position
            local flat=math.sqrt(d.X*d.X+d.Z*d.Z)
            if q.still and (flat>420 or q.gone and flat>150 and d:Dot(eye.LookVector)<0) then stand(q) table.remove(list,i) continue end
            if q.light and not q.still then
                place(q) if q.t>2.6 then q.still=q.t q.a=1.56 end
            elseif not q.still then
                q.w+=(2.9*math.sin(q.a)+.25)*dt
                q.a+=q.w*dt
                if q.a>=q.top then
                    q.a=q.top
                    if q.w>.55 and (q.hits or 0)<2 then
                        q.hits=(q.hits or 0)+1
                        local far=q.foot+q.dir*(q.slip+16)
                        if q.hits==1 then o.knock(far+V(0,1,0),.5,"r") end
                        q.w*=-.2
                    else q.still=q.t end
                end
                place(q)
            elseif not q.gone then
                local k=(q.t-q.still-11)/1.2 -- it lies there for eleven seconds, then it fades
                if k>0 then
                    for _,e in ipairs(q.parts) do
                        if e.p.Parent then e.p.Transparency=e.clear+(1-e.clear)*math.min(1,k) for _,s in ipairs(e.p:GetChildren()) do if s:IsA("SurfaceGui") then s.Enabled=false end end end
                    end
                    if k>=1 then q.gone=true end
                end
            end
        end
    end
    Posts.list=list Posts.stand=stand
    G.postsDown=function() return #list end
    return Posts
end
return Posts
