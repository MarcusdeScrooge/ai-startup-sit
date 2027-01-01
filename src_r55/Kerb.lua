-- R126. The kerb: street trees in their pits, hydrants, litter baskets, meters, letter boxes, newspaper boxes, signs, bicycles.
-- The avenues had a lamp every 85 studs and nothing else: empty to look at, and at speed nothing flew past. The things are made by
-- tools/street/street.py (one mesh each, one picture for all). Everything here gives way: what is light flies off, a hydrant leaves
-- a fountain, a tree breaks at the foot (Region: snap, Posts: the fall).
local Kerb={}
local C,V,A=CFrame.new,Vector3.new,CFrame.Angles
local pi,abs,floor,min,max=math.pi,math.abs,math.floor,math.min,math.max
Kerb.ASSETS={{"r126_street",120420279550000}}
-- width across the pavement, height, length along it; light: flies off at any speed; o: how far behind the kerb its middle stands
Kerb.THINGS={
    hydrant={1.0,2.7,1.0,o=1.9,hydrant=true},basket={1.9,2.9,1.9,o=2.0,light=true},meter={.9,6,1.1,o=1.9},
    mailbox={1.9,4.4,1.9,o=2.1,light=true},papers={1.4,4.1,2.1,o=2.0,light=true},stand={.4,11,.4,o=1.5,light=true},
    bus={.4,11,.4,o=2.2,light=true},limit={.4,10.5,.4,o=1.5,light=true},rack={1.2,3,2.1,o=2.2,light=true},barrel={2.0,3.4,2.0,o=2.0,light=true}}
local ORDER={{"hydrant",.16},{"basket",.40},{"meter",.54},{"stand",.64},{"limit",.71},{"papers",.80},{"mailbox",.86},{"rack",.93},{"bus",.97}}
function Kerb.pick(r) for _,e in ipairs(ORDER) do if r<e[2] then return e[1] end end end
function Kerb.new(G,R)
    local K={waiting={},count={}}
    local X=R.origin
    -- how much room there is between a point of the pavement and the nearest house
    local bins={}
    for _,b in ipairs(R.walls or {}) do if (b[5] or 0)<8 then
        for i=floor((b[1]-b[3]/2-26)/160),floor((b[1]+b[3]/2+26)/160) do for j=floor((b[2]-b[4]/2-26)/160),floor((b[2]+b[4]/2+26)/160) do
            local k=i*1000+j local l=bins[k] if not l then l={} bins[k]=l end l[#l+1]=b
        end end
    end end
    function K.room(p)
        local x,z=p.X-X,p.Z local best=26
        for _,b in ipairs(bins[floor(x/160)*1000+floor(z/160)] or {}) do
            local dx,dz=max(0,abs(x-b[1])-b[3]/2),max(0,abs(z-b[2])-b[4]/2)
            best=min(best,math.sqrt(dx*dx+dz*dz))
        end
        return best
    end
    -- R129: the way from a door, a gate, a workshop or a showroom to the road stays free. Frames look out along -z; w half the width
    local ways
    function K.ways()
        if ways then return ways end
        local t={} local Estate=require(script.Parent.Estate)
        local function way(f,w) if typeof(f)=="CFrame" then t[#t+1]={f=f.Rotation+f.Position*V(1,0,1),w=w} end end
        for _,f in ipairs(R.flats) do way(f.door,6) local ok,g=pcall(Estate.gate,f) if ok then way(g,11) end end
        for _,s in ipairs(R.stores or {}) do way(s.frame,7) end for _,s in ipairs(R.boutiques or {}) do way(s.frame,7) end
        if R.aurora then way(R.aurora.door,7) end
        for _,s in ipairs(R.extra or {}) do if s.front then way(s.front,12) end end
        for lot in pairs(R.fuel or {}) do local g=R.greens[lot] if g then t[#t+1]={g[1]-34,g[2]-4,g[3]+34,g[4]+30} end end
        for lot in pairs(R.bases or {}) do local g=R.greens[lot] if g then t[#t+1]={g[1],g[2],g[3]+52,g[4]} end end -- R147: the gates of the squad and of the plate office
        for _,d in ipairs(R.dealers or {}) do local g=R.greens[d.lot] if g then t[#t+1]={g[1]-24,g[2]-24,g[3]+24,g[4]+24} end end
        if R.extra then ways=t end return t
    end
    function K.kept(p) -- true: something has to pass here
        for _,q in ipairs(K.ways()) do
            if q.f then local o=q.f:PointToObjectSpace(V(p.X,0,p.Z)) if abs(o.X)<q.w and o.Z<6 and o.Z>-64 then return true end
            else local x=p.X-X if x>q[1] and x<q[3] and p.Z>q[2] and p.Z<q[4] then return true end end
        end
        return false
    end
    -- only where there is pavement: never on a bridge or over the water
    function K.paved(p)
        local x,z=p.X-X,p.Z
        for _,b in ipairs(R.blocks) do if x>b[1]+.5 and x<b[3]-.5 and z>b[2]+.5 and z<b[4]-.5 then return true end end
        return false
    end
    local kit
    local function load()
        if kit then return kit end
        local shelf=game:GetService("ReplicatedStorage"):FindFirstChild("NYDAssets") local m=shelf and shelf:FindFirstChild("r126_street") if not m then return end
        local want=m:GetAttribute("MeshParts") local n,ref=0,nil
        for _,p in ipairs(m:GetDescendants()) do if p:IsA("MeshPart") then n+=1 if p.Name=="REF" then ref=p end end end
        if not ref or type(want)~="number" or n<want then return end
        local k=.2/ref.Size.X local inv=ref.CFrame:Inverse() local turn=A(0,pi,0) local t={}
        for _,p in ipairs(m:GetDescendants()) do if p:IsA("MeshPart") and p~=ref then
            local r=inv*p.CFrame local c=p:Clone()
            c.Anchored=true c.CanCollide=false c.CanTouch=false c.CanQuery=false c.Material=Enum.Material.SmoothPlastic c.Color=Color3.new(1,1,1)
            c.Size=p.Size*k c.CastShadow=false
            t[p.Name]={part=c,cf=turn*C(r.Position*k)*r.Rotation}
        end end
        kit=t K.kit=t return t
    end
    local function stand(m,name,f,post)
        local e=kit[name] if not e then return end
        local p=e.part:Clone() p.Name="Kerb" p.CFrame=f*e.cf
        p.CastShadow=(G.quality or 2)>=3 and (name=="mailbox" or name=="papers" or name=="meter" or name=="basket")
        p.CanCollide=Kerb.THINGS[name]~=nil and post~=nil p.Parent=m G.count+=1 K.count[name]=(K.count[name] or 0)+1
        if post then post[#post+1]=p end
        return p
    end
    -- what stands already when the models arrive is filled in, a few a frame
    function K.tick()
        if kit or not load() then return kit~=nil end
        local list=K.waiting K.waiting={}
        task.spawn(function() for i,w in ipairs(list) do if w[1].Parent then stand(w[1],w[2],w[3],w[4]) end if i%14==0 then task.wait() end end end)
        return true
    end
    function K.put(m,name,f)
        local s=Kerb.THINGS[name] local post
        if s then
            post={}
            if G.capture and G.capture.add(f*C(0,s[2]/2,0),V(s[1],s[2],s[3]),Enum.Material.Metal,nil,G.batch,true) then
                local o=G.capture.last o.post=post o.light=s.light o.hydrant=s.hydrant o.size=s
            end
        end
        if load() then stand(m,name,f,post) else K.waiting[#K.waiting+1]={m,name,f,post} end
    end
    -- a tree in its pit; the crown keeps off the houses
    function K.tree(m,f,id,q)
        while id%7==3 or id%5==1 do id+=1 end -- G.shoot would make these a fir: its low branches hang over the road
        local h=min(19.5,14.4+(K.room(f.Position)-8)*.55+(id%5)*.5)
        local post={}
        if G.capture and G.capture.add(f*C(0,5,0),V(.9,10,.9),Enum.Material.Wood,nil,G.batch,true) then local o=G.capture.last o.post=post o.tree=true end
        G.tree(m,f*C(0,.2,0),h,id,q,post)
        K.count.tree=(K.count.tree or 0)+1
        if q>=2 then K.put(m,"guard",f) end
    end
    -- both kerbs of a stretch of street: t its middle (z along it), h its length, curb from the middle to the kerb
    function K.line(m,t,h,curb,q,clear,noise)
        local STEP=85/6
        for _,side in ipairs({1,-1}) do
            for base=-h/2+42-85,h/2-42+.1,85 do for s=1,5 do
                local z=base+s*STEP
                if abs(z)<h/2 then
                    local tree=s==2 or s==4
                    local at=t*C(side*(curb+2.3),.16,z) local p=at.Position
                    if not K.paved(p) or K.kept(p) then continue end
                    local n=noise(p.X,p.Z,s) local id=floor(n*997)
                    if tree then
                        if (q>1 or s==2) and clear(p,7) and K.room(p)>8 then K.tree(m,at*(side==1 and C() or A(0,pi,0)),id,q) end
                    elseif q>=3 or s==3 or s==5 and q==2 then
                        local name=Kerb.pick(q==1 and n*.8 or n)
                        if name then
                            local o=Kerb.THINGS[name].o
                            local f=t*C(side*(curb+o),.16,z)
                            if clear(f.Position,1.4) and K.room(f.Position)>4.4 then K.put(m,name,f*(side==1 and C() or A(0,pi,0))) end
                        end
                    end
                end
            end end
        end
    end
    return K
end
return Kerb
