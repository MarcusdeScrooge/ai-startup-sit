-- ===== Car bodies v3: one joint lattice per car; every skinned MeshPart carries its own Bones (children of the
-- part, the documented way skinned meshes find their joints). A crash moves the joints through a crush field, so
-- the body itself folds in like plasticine; bumpers, hood and boot lid keep their crumpled shape when they tear
-- off; doors hang on hinges, swing open when someone gets in or out, sag after a side hit and can be torn away.
G.V3=G.V3 or {}
local V3=G.V3
local turnY=CFrame.Angles(0,math.pi,0)
local function parse3(n)
    local cat=n:match("^S(%u)%d+_")
    if cat then return "shell",cat end
    local code,c2=n:match("^Q(%u%u)(%u)%d+_")
    if code then return "panel",c2,code end
    local side,c3=n:match("^O([LR])(%u)%d+_")
    if side then return "door",c3,side end
    local corner,c4=n:match("^W([FR][RL])(%u)_")
    if corner then return "wheel",c4,corner end
    return nil
end
function G.kit3(name)
    if KITS[name]~=nil then return KITS[name] or nil end
    local meta=V3[name]
    if not meta or not game then return nil end
    local shelf=game:GetService("ReplicatedStorage"):FindFirstChild("NYDAssets")
    local m=shelf and shelf:FindFirstChild(name)
    if not m then return nil end
    local ref
    for _,p in ipairs(m:GetDescendants()) do
        if p:IsA("BasePart") and p.Name:find("REF",1,true) then ref=p break end
    end
    if not ref or ref.Size.X<=0 then KITS[name]=false return nil end
    local k=.2/ref.Size.X
    local inv=ref.CFrame:Inverse()
    local kit={v3=true,name=name,meta=meta,body={},wheels={FR={},FL={},RR={},RL={}},scale=k,bones=0,boned=0,skinned=0}
    for _,p in ipairs(m:GetDescendants()) do
        if p:IsA("MeshPart") and p~=ref then
            local kind,cat,extra=parse3(p.Name)
            if kind then
                local rel=inv*p.CFrame
                local e={part=p,cf=turnY*CFrame.new(rel.Position*k)*rel.Rotation,size=p.Size*k,color=hex(p.Name),cat=cat,kind=kind}
                if kind=="wheel" then table.insert(kit.wheels[extra],e)
                else
                    if kind=="panel" then e.panel=extra elseif kind=="door" then e.side=extra end
                    local n=0
                    for _,d in ipairs(p:GetDescendants()) do if d:IsA("Bone") then n=n+1 end end
                    kit.bones=kit.bones+n kit.skinned=kit.skinned+1
                    if n>0 then kit.boned=kit.boned+1 end
                    table.insert(kit.body,e)
                end
            end
        end
    end
    if #kit.body<4 or #kit.wheels.FR==0 then KITS[name]=false return nil end
    -- A resized skinned mesh would not line up with its bones: keep such a body rigid instead.
    kit.rigid=math.abs(k-1)>.03
    kit.grid=meta.grid
    print("[NYD] kit3",name,"scale",string.format("%.3f",k),"parts",#kit.body,"bones",kit.bones,"boned parts",kit.boned.."/"..kit.skinned)
    G.skinReport=string.format("%s %d/%d",name,kit.boned,kit.skinned)
    KITS[name]=kit
    return kit
end
-- Joint lattice helpers -------------------------------------------------------------------------------------------
local function cellSize(grid)
    local function step(a) return #a>1 and math.abs(a[2]-a[1]) or 1 end
    return Vector3.new(step(grid.x),step(grid.y),step(grid.z))
end
-- Bones of one placed skinned part: the imported ones (named J<ix><iy><iz>), pruned to the joints its vertices can
-- use; if the import carried none, they are made here at the lattice positions.
local function partBones(p,e,origin,grid,cell)
    local list={}
    local c=e.cf.Position
    local half=e.size/2+cell*1.02+Vector3.new(.05,.05,.05)
    local function inside(r)
        local d=r-c
        return math.abs(d.X)<=half.X and math.abs(d.Y)<=half.Y and math.abs(d.Z)<=half.Z
    end
    local found=false
    for _,d in ipairs(p:GetDescendants()) do
        if d:IsA("Bone") then
            local a,b,z=d.Name:match("^J(%d%d)(%d%d)(%d%d)")
            if a then
                found=true
                local r=origin:PointToObjectSpace(d.WorldPosition)
                if inside(r) and #d:GetChildren()==0 then
                    list[#list+1]={bone=d,ix=tonumber(a)+1,iy=tonumber(b)+1,iz=tonumber(z)+1}
                else
                    if #d:GetChildren()==0 then d:Destroy() end
                end
            end
        end
    end
    if not found then
        for ix,x in ipairs(grid.x) do for iy,y in ipairs(grid.y) do for iz,z in ipairs(grid.z) do
            local r=Vector3.new(x,y,z)
            if inside(r) then
                local b=Instance.new("Bone")
                b.Name=string.format("J%02d%02d%02d",ix-1,iy-1,iz-1)
                b.CFrame=e.cf:Inverse()*CFrame.new(r)
                b.Parent=p
                list[#list+1]={bone=b,ix=ix,iy=iy,iz=iz}
            end
        end end end
    end
    return list
end
-- Crush field on the lattice: each dent pushes joints along its direction with a soft fall-off sideways and into the
-- car; creases fold the sheet; the roof can sag; the cabin keeps its shape. Returns per-joint {d=move, w=turn}.
function G.crushField(meta,dents,roof)
    local gx,gy,gz=meta.grid.x,meta.grid.y,meta.grid.z
    local W,H=meta.dims.width/2,meta.dims.height
    local exp,sin,clamp,abs,max=math.exp,math.sin,math.clamp,math.abs,math.max
    local Dx,Dy,Dz={},{},{}
    local nx,ny,nz=#gx,#gy,#gz
    local function idx(i,j,k) return ((i-1)*ny+(j-1))*nz+k end
    for i=1,nx do local x=gx[i] for j=1,ny do local y=gy[j] for k=1,nz do local z=gz[k]
        local dx,dy,dz=0,0,0
        for _,t in ipairs(dents) do
            local qx,qy,qz=x-t.p.X,y-t.p.Y,z-t.p.Z
            local along=qx*t.n.X+qy*t.n.Y+qz*t.n.Z
            if along>-1 then
                local lat2=qx*qx+qy*qy+qz*qz-along*along
                local w=exp(-lat2/(t.r*t.r))*exp(-max(along,0)/(t.r*1.6+t.depth))
                if w>.002 then
                    local s=t.depth*w
                    dx=dx+t.n.X*s dy=dy+t.n.Y*s dz=dz+t.n.Z*s
                    dy=dy+sin(along*2.3+x*1.7)*s*.22*clamp((y-.4)/1.5,0,1)
                end
            end
        end
        if roof>0 then
            local top=clamp((y-H*.62)/(H*.38),0,1)
            dy=dy-roof*1.7*top*(1-.25*abs(x)/W)
        end
        local m=math.sqrt(dx*dx+dy*dy+dz*dz)
        local lim=(abs(z)<2.4 and y<H*.7) and 1 or 3.4
        if m>lim then local s=lim/m dx,dy,dz=dx*s,dy*s,dz*s end
        if y+dy<.12 then dy=.12-y end
        local n=idx(i,j,k) Dx[n],Dy[n],Dz[n]=dx,dy,dz
    end end end
    local out={}
    local function grad(D,i,j,k,axis)
        local a,b,h
        if axis==1 then
            local i0,i1=math.max(1,i-1),math.min(nx,i+1) a,b,h=D[idx(i0,j,k)],D[idx(i1,j,k)],gx[i1]-gx[i0]
        elseif axis==2 then
            local j0,j1=math.max(1,j-1),math.min(ny,j+1) a,b,h=D[idx(i,j0,k)],D[idx(i,j1,k)],gy[j1]-gy[j0]
        else
            local k0,k1=math.max(1,k-1),math.min(nz,k+1) a,b,h=D[idx(i,j,k0)],D[idx(i,j,k1)],gz[k1]-gz[k0]
        end
        if math.abs(h)<1e-6 then return 0 end
        return (b-a)/h
    end
    for i=1,nx do out[i]={} for j=1,ny do out[i][j]={} for k=1,nz do
        local n=idx(i,j,k)
        local wx=.5*(grad(Dz,i,j,k,2)-grad(Dy,i,j,k,3))
        local wy=.5*(grad(Dx,i,j,k,3)-grad(Dz,i,j,k,1))
        local wz=.5*(grad(Dy,i,j,k,1)-grad(Dx,i,j,k,2))
        local w=Vector3.new(wx,wy,wz)
        if w.Magnitude>.55 then w=w.Unit*.55 end
        out[i][j][k]={d=Vector3.new(Dx[n],Dy[n],Dz[n]),w=w}
    end end end
    return out
end
-- A hit from the physics (Dynamics v.hit) as a dent: where it landed, which way it pushed, how deep and how wide.
function G.dentFromHit(meta,h)
    local W,H,front,rear=meta.dims.width/2,meta.dims.height,meta.dims.front,meta.dims.rear
    local power=h.power or 40
    local pole=h.kind=="pole"
    local depth=math.clamp((power-8)/42,0,3.2)*(pole and 1.25 or 1)
    local r=pole and 1.5 or math.clamp(2.3+power/70,2.3,4.4)
    local x,f=h.x or 0,h.f or 1
    if h.side then
        local s=x<0 and -1 or 1
        return {p=Vector3.new(s*W,H*.42,f*(rear-front)*.5),n=Vector3.new(-s,0,0),depth=depth*.8,r=r}
    elseif f>0 then
        return {p=Vector3.new(x*W*.85,H*.38,front),n=Vector3.new(-x*.25,0,1).Unit,depth=depth,r=r}
    else
        return {p=Vector3.new(x*W*.85,H*.38,rear),n=Vector3.new(-x*.25,0,-1).Unit,depth=depth,r=r}
    end
end
local function bend(list,frame,F)
    for _,b in ipairs(list) do
        local row=F[b.ix] and F[b.ix][b.iy] and F[b.ix][b.iy][b.iz]
        if row and b.bone.Parent then
            local W=b.bone.WorldCFrame
            local dw=frame:VectorToWorldSpace(row.d)
            local ww=frame:VectorToWorldSpace(row.w)
            local ang=ww.Magnitude
            local rot=ang>1e-4 and CFrame.fromAxisAngle(ww/ang,ang) or CFrame.identity
            b.bone.Transform=W:Inverse()*(CFrame.new(W.Position+dw)*rot*W.Rotation)
        end
    end
end
local function unbend(list)
    for _,b in ipairs(list) do if b.bone.Parent then b.bone.Transform=CFrame.identity end end
end
G.bendBones,G.unbendBones=bend,unbend
-- Lamps: headlights glow at night (and stay lit glass by day), tail lights dim red, bright when braking.
function G.lamp(p,cat,on,brake)
    if cat=="L" then
        if on then p.Material=Enum.Material.Neon p.Color=Color3.fromRGB(255,246,226) p.Transparency=0
        else p.Material=Enum.Material.Glass p.Color=Color3.fromRGB(222,228,236) p.Transparency=.15 end
    elseif cat=="R" then
        if brake then p.Material=Enum.Material.Neon p.Color=Color3.fromRGB(255,34,40)
        elseif on then p.Material=Enum.Material.Neon p.Color=Color3.fromRGB(150,10,14)
        else p.Material=Enum.Material.SmoothPlastic p.Color=Color3.fromRGB(150,16,22) end
        p.Transparency=0
    elseif cat=="A" then
        p.Material=on and Enum.Material.Neon or Enum.Material.SmoothPlastic
        p.Color=Color3.fromRGB(255,150,40)
    end
end
local function dress3(p,e,paint)
    dress(p,e,paint)
    p.Anchored=true p.CanCollide=false p.CanTouch=false p.CanQuery=false
    if e.cat=="I" then p.Color=G.color(0x26282C) p.Material=Enum.Material.SmoothPlastic p.Reflectance=0 p.CastShadow=false end
    if e.cat=="X" then p.Color=G.color(e.color) end
    if e.cat=="L" or e.cat=="R" or e.cat=="A" then G.lamp(p,e.cat,G.night and G.night.on,false) end
end
function G.importSkin3(rig,s,color,kit)
    local origin=rig.body.PrimaryPart.CFrame
    local meta=kit.meta
    local cell=cellSize(meta.grid)
    local skin={alive=true,fields={},broken={},glass={},inside=false,status="SKIN3",model=s.series.." / "..kit.name,
        loaded=0,total=#kit.body,pbr=0,hi=0,lod=0,v3=true,meta=meta,dents={},roof=0,torn={},doors={L={},R={}},bones={},
        heads={},tails={},open={L=0,R=0},hang={L=0,R=0}}
    skin.parts={}
    rig.kitParts={}
    local nb=0
    for _,e in ipairs(kit.body) do
        local p=e.part:Clone()
        dress3(p,e,color)
        p.CFrame=origin*e.cf
        local list=kit.rigid and {} or partBones(p,e,origin,meta.grid,cell)
        if kit.rigid then for _,d in ipairs(p:GetDescendants()) do if d:IsA("Bone") then d:Destroy() end end end
        nb=nb+#list
        p.Parent=rig.body
        local rec={part=p,e=e,cf=e.cf,size=e.size,bones=list}
        if e.cat=="G" then table.insert(skin.glass,p) end
        if e.cat=="R" then table.insert(rig.brakes,p) table.insert(skin.tails,p) end
        if e.cat=="L" then table.insert(skin.heads,p) end
        if e.kind=="door" then table.insert(skin.doors[e.side],rec) end
        table.insert(skin.parts,rec)
        for _,b in ipairs(list) do table.insert(skin.bones,b) end
        rig.kitParts[p]=true
        skin.loaded=skin.loaded+1
    end
    skin.hi=skin.loaded skin.paint=color
    skin.front=meta.dims.front
    skin.status=string.format("SKIN3 %d", nb)
    G.skinBones=nb
    function skin:camera(inside)
        self.inside=inside
        for _,g in ipairs(self.glass) do if g.Parent then g.LocalTransparencyModifier=inside and 1 or 0 end end
    end
    -- Doors -----------------------------------------------------------------------------------------------------
    function skin:poseDoor(side)
        local h=meta.doors and meta.doors[side]
        if not h or not rig.body.PrimaryPart then return end
        local a=math.max(self.open[side],self.hang[side])
        local ang=side=="L" and -a or a
        local hinge=CFrame.new(h.x,0,h.z)
        local frame=rig.body.PrimaryPart.CFrame
        local sag=CFrame.Angles(0,0,(side=="L" and 1 or -1)*self.hang[side]*.12)
        for _,k in ipairs(self.doors[side]) do
            if k.part.Parent==rig.body then
                k.part.CFrame=frame*hinge*CFrame.Angles(0,ang,0)*sag*hinge:Inverse()*k.cf
            end
        end
    end
    -- Swing the driver's door open and shut again (getting in or out).
    function skin:swingDoor(side)
        side=side or "L"
        if not meta.doors or not meta.doors[side] or self.swinging then return end
        self.swinging=true
        task.spawn(function()
            local function go(from,to,t)
                local t0=os.clock()
                while self.alive do
                    local u=math.clamp((os.clock()-t0)/t,0,1)
                    u=u*u*(3-2*u)
                    self.open[side]=from+(to-from)*u
                    self:poseDoor(side)
                    if u>=1 then break end
                    task.wait()
                end
            end
            go(0,1.05,.32) task.wait(.75) go(1.05,0,.38)
            self.swinging=false
        end)
    end
    -- Crash ------------------------------------------------------------------------------------------------------
    function skin:apply(v,D)
        self.struck=true
        local frame=rig.body.PrimaryPart.CFrame
        if v.hit and self.lastHit~=v.serial then
            self.lastHit=v.serial
            local dent=G.dentFromHit(meta,v.hit)
            table.insert(self.dents,dent)
            if #self.dents>10 then
                table.sort(self.dents,function(a,b) return a.depth>b.depth end)
                table.remove(self.dents)
            end
        end
        if v.inverted or v.tumble then self.roof=math.max(self.roof,v.inverted and .85 or .45) end
        local F=G.crushField(meta,self.dents,self.roof)
        if not kit.rigid then bend(self.bones,frame,F) end
        local moved=#self.bones
        local cracks={v.front,v.damage[3],v.damage[4],v.rear}
        local heading=frame.LookVector
        local velocity=heading*(v.speed or 0)
        local power=math.clamp((v.hit and v.hit.force or .4),0,1.5)
        local shattered=false
        for _,k in ipairs(self.parts) do
            local p=k.part
            if p.Parent and not k.gone then
                local c=k.cf.Position
                if k.e.cat=="G" then
                    local zone=c.Z<-2 and 1 or c.Z>3 and 4 or (c.X<0 and 2 or 3)
                    if cracks[zone]>(zone==1 and .7 or .5) and p.Transparency<1 then
                        p.Transparency=1 shattered=true
                        G.shards(frame,c,Vector3.new(0,.4,c.Z<0 and -1 or 1),velocity,self.paint,.6,true)
                    end
                elseif k.e.panel then
                    local rule=TEAR[k.e.panel]
                    if rule and channel(v,rule[1])>rule[2] then
                        k.gone=true
                        local out=frame:VectorToWorldSpace(Vector3.new(c.X,0,c.Z))
                        out=out.Magnitude>.1 and out.Unit or heading
                        local lift=k.e.panel=="HD" and Vector3.new(0,18,0) or Vector3.new(0,7,0)
                        fling(p,frame,velocity*.6,out*(10+power*22)+lift,20)
                        if not self.torn[k.e.panel] then
                            self.torn[k.e.panel]=true
                            G.shards(frame,c,Vector3.new(c.X>0 and 1 or c.X<0 and -1 or 0,.3,c.Z<0 and -1 or 1),velocity,self.paint,power,false)
                        end
                    end
                end
            end
        end
        -- Doors: a side hit springs the door on its hinge; a heavy one tears it away.
        for idx,side in ipairs({"L","R"}) do
            local dmg=v.damage[side=="L" and 3 or 4] or 0
            if #self.doors[side]>0 and not self.torn["D"..side] then
                if dmg>.88 and (v.hit and v.hit.side and (v.hit.power or 0)>95) then
                    self.torn["D"..side]=true
                    local h=meta.doors[side]
                    for _,k in ipairs(self.doors[side]) do
                        k.gone=true
                        if k.e.cat=="P" then
                            fling(k.part,frame,velocity*.5,frame:VectorToWorldSpace(Vector3.new(side=="L" and -1 or 1,.35,.2))*(16+power*20),20)
                        elseif k.e.cat=="G" then
                            G.shards(frame,k.cf.Position,Vector3.new(side=="L" and -1 or 1,.3,0),velocity,self.paint,.5,true)
                            k.part:Destroy()
                        else k.part:Destroy() end
                    end
                elseif dmg>.55 then
                    self.hang[side]=math.max(self.hang[side],math.clamp((dmg-.55)*1.4,.12,.48))
                    self:poseDoor(side)
                end
            end
        end
        if v.hit and self.burst~=v.serial then
            self.burst=v.serial
            local h=v.hit
            local at=h.side and Vector3.new((h.x or 0)<0 and -3.2 or 3.2,2,0) or Vector3.new((h.x or 0)*2.5,1.8,(h.f or 1)>0 and self.front+.5 or -self.front-.5)
            local normal=h.side and Vector3.new(at.X>0 and 1 or -1,.35,0) or Vector3.new(0,.35,at.Z<0 and -1 or 1)
            G.shards(frame,at,normal,velocity,self.paint,power,shattered)
        end
        return moved
    end
    function skin:lights(on,brake)
        for _,p in ipairs(self.heads) do if p.Parent then G.lamp(p,"L",on,false) end end
        for _,p in ipairs(self.tails) do if p.Parent then G.lamp(p,"R",on,brake) end end
    end
    function skin:release() self.alive=false end
    function skin:polish() self.lod=0 end
    return skin
end
-- Traffic body from a v3 kit: real size (skinned parts cannot be rescaled), a driver at the wheel, bones ready
-- for dents. G.trafficCrush bends it from the six damage channels; G.trafficReset straightens it again.
G.trafficSkins=G.trafficSkins or setmetatable({},{__mode="k"})
function G.trafficModel3(name,paint,driver)
    local kit=G.kit3(name)
    if not kit then return nil end
    local m=G.root(nil,"Traffic")
    m:SetAttribute("Kit",name)
    local color=G.color(paint)
    local origin=m.PrimaryPart and m.PrimaryPart.CFrame or CFrame.identity
    local cell=cellSize(kit.meta.grid)
    local rec={bones={},meta=kit.meta,dents={},lamps={},doors={L={},R={}}}
    for _,e in ipairs(kit.body) do
        local p=e.part:Clone()
        dress3(p,e,color)
        p.CFrame=origin*e.cf
        local list=kit.rigid and {} or partBones(p,e,origin,kit.meta.grid,cell)
        for _,b in ipairs(list) do table.insert(rec.bones,b) end
        p.CastShadow=e.cat=="P" or e.cat=="K"
        if e.panel then p:SetAttribute("Panel",e.panel) end
        if e.cat=="G" then p:SetAttribute("Glass",true) end
        if e.cat=="L" or e.cat=="R" or e.cat=="A" then p:SetAttribute("Lamp",e.cat) table.insert(rec.lamps,p) end
        p.CanQuery=true
        p.CanCollide=e.cat=="P" or e.cat=="K"
        p.Parent=m
    end
    for corner,list in pairs(kit.wheels) do
        for _,e in ipairs(list) do
            local p=e.part:Clone()
            dress(p,e,Color3.new(1,1,1))
            p.CFrame=origin*e.cf
            p.CanQuery=true p.CanCollide=false
            p.Parent=m
        end
    end
    if driver~=false then
        local d=kit.meta.doors and kit.meta.doors.L
        local x=d and (d.x*.45) or -1.3
        local z=d and (d.z+(d.z1-d.z)*.62) or .85
        local y=kit.meta.dims.rad*1.2
        local skins={Color3.fromRGB(240,200,165),Color3.fromRGB(198,140,100),Color3.fromRGB(120,82,58),Color3.fromRGB(226,180,140)}
        local shirts={Color3.fromRGB(40,60,110),Color3.fromRGB(150,40,40),Color3.fromRGB(230,230,226),Color3.fromRGB(40,40,44),Color3.fromRGB(70,110,70)}
        local skinC=skins[math.random(#skins)]
        local shirt=shirts[math.random(#shirts)]
        local function body(nm,size,cf,col,shape)
            local b=Instance.new("Part")
            b.Name=nm b.Size=size b.CFrame=origin*cf b.Color=col
            b.Material=Enum.Material.SmoothPlastic b.CanCollide=false b.CanQuery=false b.CanTouch=false b.CastShadow=false
            b.Anchored=true
            if shape then b.Shape=shape end
            b.Parent=m
        end
        body("DriverTorso",Vector3.new(1.5,1.6,.9),CFrame.new(x,y+.95,z),shirt)
        body("DriverHead",Vector3.new(.95,.95,.95),CFrame.new(x,y+2.15,z-.05),skinC,Enum.PartType.Ball)
        body("DriverHair",Vector3.new(1,.45,1),CFrame.new(x,y+2.52,z+.01),Color3.fromRGB(30,24,20))
        for _,ax in ipairs({x-.65,x+.65}) do body("DriverArm",Vector3.new(.38,.38,1.3),CFrame.new(ax,y+1.35,z-.8)*CFrame.Angles(.35,0,0),shirt) end
    end
    G.trafficSkins[m]=rec
    return m
end
function G.trafficCrush(obj,d,hit)
    local rec=G.trafficSkins[obj]
    if not rec then return false end
    if hit then
        table.insert(rec.dents,G.dentFromHit(rec.meta,hit))
        if #rec.dents>6 then table.remove(rec.dents,1) end
    end
    local F=G.crushField(rec.meta,rec.dents,0)
    bend(rec.bones,obj:GetPivot(),F)
    return true
end
function G.trafficReset(obj)
    local rec=G.trafficSkins[obj]
    if not rec then return end
    rec.dents={}
    unbend(rec.bones)
end
function G.trafficLamps(obj,on,brake)
    local rec=G.trafficSkins[obj]
    if not rec then return end
    for _,p in ipairs(rec.lamps) do
        local cat=p:GetAttribute("Lamp")
        if p.Parent then G.lamp(p,cat,on,brake) end
    end
end
