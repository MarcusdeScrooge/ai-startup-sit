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
    local function place(q)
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
        q.top=limit(q)
        lamps(q,true)
        list[#list+1]=q
        o.knock(q.foot+V(0,2,0),math.clamp(pace/130,.3,1),nil)
        if G.shards then G.shards(C(q.foot),V(0,1,0),V(0,.6,0),V(vx,0,vz)*.5,Color3.fromRGB(120,122,126),.3,false) end
    end
    local function stand(q)
        for _,k in ipairs(q.parts) do
            local p=k.p
            if p.Parent then
                p.CFrame=k.cf p.CanCollide=k.solid p.Transparency=k.clear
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
            if not q.still then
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
