local G={count=0}
local V,C=Vector3.new,CFrame.new
local M=Enum.Material
local smooth=M.SmoothPlastic
local function col(h)
    if type(h)~="number" then return h end
    return Color3.fromRGB(math.floor(h/65536)%256,math.floor(h/256)%256,h%256)
end
G.color=col
-- R64 Auto quality: a stable 30 FPS is fine; repeated long frames also count.
-- No render objects, timers, arrays or settings writes: the caller owns this one state table.
local function resetAuto(s)
    s.active=false s.grace=3
    s.elapsed,s.frames,s.slow,s.trend,s.streak=0,0,0,0,0
end
function G.autoQualityStep(s,quality,active,dt)
    -- Menus, manual settings and suspended app frames are not gameplay samples.
    if not active or not (dt>0 and dt<=3) then
        if s.active then resetAuto(s) end
        return quality
    end
    if not s.active or s.quality~=quality then
        resetAuto(s) s.active=true s.quality=quality
    end
    s.cooldown=math.max(0,(s.cooldown or 0)-dt)
    if s.grace>0 then s.grace=math.max(0,s.grace-dt) return quality end
    s.elapsed+=dt s.frames+=1
    if dt>.05 then s.slow+=1 end
    -- R93: a phone that crawls is not asked to wait: one short bad window is enough, and the next step may come soon
    if quality>1 and s.elapsed>=3 and s.elapsed<6 and s.frames>=12 and s.frames<s.elapsed*17 and (s.cooldown<=0 or s.hurry) then
        s.elapsed,s.frames,s.slow,s.trend,s.streak=0,0,0,0,0
        s.quality=quality-1 s.cooldown=30 s.hurry=true s.grace=3
        return quality-1
    end
    if s.elapsed<6 then return quality end
    s.hurry=nil
    local fps,slow=s.frames/s.elapsed,s.slow/s.frames
    local direction=(fps<29 or slow>.10) and -1 or (fps>55 and slow<=.01) and 1 or 0
    if direction==0 then s.trend,s.streak=0,0
    elseif direction==s.trend then s.streak+=1
    else s.trend,s.streak=direction,1 end
    s.elapsed,s.frames,s.slow=0,0,0
    -- still too slow on the lowest level: a third of the view goes as well; it comes back with the level
    if quality==1 and direction<0 and s.streak>=2 then G.slim=.68 elseif quality>1 then G.slim=nil end
    if direction~=0 and s.streak>=(direction<0 and 2 or 4) and s.cooldown<=0 then
        s.streak=0
        local q=math.clamp(quality+direction,1,4)
        if q~=quality then
            -- Let the new traffic/visual budget settle; only active driving counts towards cooldown.
            s.quality=q s.cooldown=30 s.grace=3
            return q
        end
    end
    return quality
end
function G.group(parent,name)
    local obj=Instance.new("Model")
    obj.Name=name
    obj.Parent=parent
    return obj
end
-- R72: the real bodies of the city as they are drawn (R.walls is an older list and knows other heights). A helicopter touches
-- these, and somebody who stands on a roof stands on them.
local bodies={} G.bodies=bodies
local function body(p,cf,size)
    local r=(size.X+size.Z)*.5
    if size.X<7 or size.Z<7 or size.Y<1.2 or cf.Position.Y+size.Y*.5<14 or math.abs(cf.UpVector.Y)<.99 then return end
    local q=cf.Position
    for i=math.floor((q.X-r)/160),math.floor((q.X+r)/160) do for j=math.floor((q.Z-r)/160),math.floor((q.Z+r)/160) do
        local k=i*4096+j local b=bodies[k] if not b then b={} bodies[k]=b end b[#b+1]=p
    end end
end
-- every drawn body over the point (within pad studs of its sides): f(part, bottom, top, local x, local z)
function G.bodiesAt(x,z,pad,f)
    local b=bodies[math.floor(x/160)*4096+math.floor(z/160)]
    if not b then return end
    for i=#b,1,-1 do
        local p=b[i]
        if not p.Parent then b[i]=b[#b] b[#b]=nil
        else
            local cf,s=p.CFrame,p.Size
            local l=cf:PointToObjectSpace(V(x,cf.Position.Y,z))
            if math.abs(l.X)<=s.X*.5+pad and math.abs(l.Z)<=s.Z*.5+pad then f(p,cf.Position.Y-s.Y*.5,cf.Position.Y+s.Y*.5,l.X,l.Z) end
        end
    end
end
local WINTER_GROUND={[M.Pavement]=true,[M.Concrete]=true,[M.Cobblestone]=true,[M.Slate]=true,[M.Sand]=true,[M.Ground]=true,[M.Limestone]=true,[M.Brick]=true}
function G.part(parent,cf,size,color,material,shape,trans,reflect)
    if G.breathFor and os.clock()>G.breathTill and coroutine.running()==G.breathFor then coroutine.yield() end
    local solid=G.capture and G.capture.add(cf,size,material,shape,G.batch)
    local p=Instance.new(shape=="W" and "WedgePart" or "Part")
    p.Anchored=true
    p.CanCollide=false
    p.CanTouch=false
    p.CanQuery=false
    -- R49: street furniture (benches, planters, lamp posts, kiosks) stops a pedestrian too, not only a car
    if solid and G.solid and (size.Y<14 or math.max(size.X,size.Z)<3) then p.CanCollide=true end
    p.TopSurface=Enum.SurfaceType.Smooth
    p.BottomSurface=Enum.SurfaceType.Smooth
    if shape and shape~="W" then p.Shape=shape end
    p.Size=size
    p.CFrame=cf
    if G.winter then -- R93: snow lies on the lawns and the hedges (the wheels feel the ground as before: capture took the real one)
        if material==M.Grass then color,material=0xD6DEE6,M.Snow elseif material==M.LeafyGrass then color=col(color):Lerp(Color3.fromRGB(232,239,246),.55)
        elseif size.Y<=1.4 and size.X*size.Z>150 and cf.Position.Y<2.4 and cf.UpVector.Y>.95 and not trans then -- R96: a breath of snow on pavements, squares and lots, salt on the roads: brown earth in December looked poor
            if material==M.Asphalt then color=col(color):Lerp(Color3.fromRGB(150,157,166),.13)
            elseif WINTER_GROUND[material] then color=col(color):Lerp(Color3.fromRGB(222,229,238),.46) end
        end
    end
    p.Color=col(color)
    p.Material=material or smooth
    do -- R96: a strip on a wall, a bin, a step throw no shadow worth its price: 25 thousand pieces of the street went into the shadow map
        local a,b,c=size.X,size.Y,size.Z if a>b then a,b=b,a end if b>c then b,c=c,b end if a>b then a,b=b,a end
        p.CastShadow=not (p.Material==M.Neon or trans or p.Material==M.Asphalt) and (b>=2.6 and b*c>=26 and (a>=1.2 or a==size.Y and size.Y>0 and cf.Position.Y>3 or b*c>320) or b<1.5 and c>=14 and c<34 and p.Material==M.Metal and size.Y==c)
    end
    if trans then p.Transparency=trans end
    if reflect then p.Reflectance=reflect end
    p.Parent=parent
    G.count=G.count+1
    if G.capture and not (trans and trans>.4) and (not shape or shape=="W") then body(p,cf,size) end
    local post=G.postList
    if post and G.postCo==coroutine.running() then
        post[#post+1]=p
        if solid and G.capture.last then G.capture.last.post=post end
    end
    return p
end
-- R81: everything built inside f is one post (pole, arm, lamp, signs): a car that hits it hard knocks it over as one thing
function G.post(f)
    local list,co=G.postList,G.postCo
    G.postList,G.postCo={},coroutine.running()
    f()
    G.postList,G.postCo=list,co
end
function G.root(parent,name)
    local m=G.group(parent,name)
    local p=G.part(m,C(),V(.1,.1,.1),0,nil,nil,1)
    p.Name="Origin"
    m.PrimaryPart=p
    return m
end
function G.line(parent,a,b,w,colr,mat,h,alpha)
    local dir=b-a
    if dir.Magnitude<.001 then return end
    local mid=(a+b)*.5
    local up=math.abs(dir.Unit.Y)>.999 and V(0,0,1) or V(0,1,0)
    return G.part(parent,CFrame.lookAt(mid,b,up),V(w,h or w,dir.Magnitude+.012),colr,mat,nil,alpha)
end
-- Reuse the two right triangles when a panel is re-formed.
function G.tri(parent,a,b,c,color,mat,alpha,refl,thick,pair,frame)
    local ab,ac,bc=b-a,c-a,c-b
    local u,v,w=ab:Dot(ab),ac:Dot(ac),bc:Dot(bc)
    if u>v and u>w then a,c=c,a elseif v>w and v>u then a,b=b,a end
    ab,ac,bc=b-a,c-a,c-b
    local n=ac:Cross(ab)
    if n.Magnitude<.000001 or bc.Magnitude<.00001 then
        if pair then for j=1,2 do if pair[j] then pair[j].Transparency=1 end end end
        return
    end
    local right=n.Unit
    local up=bc:Cross(right).Unit
    local back=bc.Unit
    local height=math.abs(ab:Dot(up))
    local function half(index,cf,len)
        local old=pair and pair[index]
        if len<=.002 or height<.002 then
            if old then old.Transparency=1 end
            return
        end
        local size=V(thick or .025,height,len)
        if frame then cf=frame*cf end
        if old then
            old.Size=size
            old.CFrame=cf
            old.Transparency=alpha or 0
        else
            local p=G.part(parent,cf,size,color,mat,"W",alpha,refl)
            if pair then pair[index]=p end
        end
    end
    half(1,CFrame.fromMatrix((a+b)/2,right,up,back),math.abs(ab:Dot(back)))
    half(2,CFrame.fromMatrix((a+c)/2,-right,up,-back),math.abs(ac:Dot(back)))
end
function G.quad(parent,a,b,c,d,...)
    G.tri(parent,a,b,c,...)
    G.tri(parent,c,d,a,...)
end
function G.sign(part,text,fg,face,res)
    local gui=Instance.new("SurfaceGui")
    gui.Face=face or Enum.NormalId.Front
    gui.SizingMode=Enum.SurfaceGuiSizingMode.FixedSize
    gui.CanvasSize=Vector2.new(res or 650,150)
    gui.LightInfluence=.1
    gui.MaxDistance=650
    gui.ZOffset=.05
    gui.Parent=part
    -- R55: letters drawn 150 pixels high fall apart when the board is 20 pixels high on the screen: from afar they are
    -- drawn small (G.boards, switched by the tick of Midtown)
    if G.boards then G.boards[#G.boards+1]={g=gui,p=part,near=gui.CanvasSize} end
    local label=Instance.new("TextLabel")
    label.Size=UDim2.fromScale(.94,.88)
    label.Position=UDim2.fromScale(.03,.06)
    label.Text=text
    label.BackgroundTransparency=1
    label.Font=Enum.Font.GothamBold
    label.TextColor3=col(fg)
    label.TextScaled=true
    label.Parent=gui
    return label
end
-- Crowns are groups of tapering sprays, sharing wood forks, never physical leaves.
-- One shared mesh for a spray of leaf clusters. It is requested only after
-- the driver's shell has finished staging. A failed allocation leaves forks intact.
G.boards={}
local forest={}
G.requested=true -- R55: the sprays of leaves looked like plates; crowns are round now (G.tree), the leaf meshes are not loaded
function G.prepareLeaves()
    if G.requested or G.quality<3 then return end
    G.requested=true
    task.spawn(function()
        local ok=pcall(function()
            local service=game:GetService("AssetService")
            for species=1,7 do
                local data=require(script.Parent["Tree"..species])
                local group={}
                for k,raw in ipairs(data) do
                    local mesh=service:CreateEditableMesh()
                    if not mesh then return end
                    local lo,hi=V(2,2,2),V(-2,-2,-2)
                    local function vertex(i)
                        local x,y,z=raw[i],raw[i+1],raw[i+2]
                        lo=V(math.min(x,lo.X),math.min(y,lo.Y),math.min(z,lo.Z))
                        hi=V(math.max(x,hi.X),math.max(y,hi.Y),math.max(z,hi.Z))
                        return mesh:AddVertex(V(x,y,z))
                    end
                    for i=1,#raw,9 do
                        local a,b,c=vertex(i),vertex(i+3),vertex(i+6)
                        mesh:AddTriangle(a,b,c)
                        if k>1 then mesh:AddTriangle(c,b,a) end
                    end
                    local part=service:CreateMeshPartAsync(Content.fromObject(mesh))
                    part.Name="Canopy"..species
                    part.Anchored=true part.CanCollide=false part.CanTouch=false part.CanQuery=false
                    part.Material=k==1 and M.Wood or M.LeafyGrass
                    group[k]={mesh=mesh,part=part,center=(lo+hi)*.5,size=hi-lo}
                end
                forest[species]=group
            end
        end)
        if forest[1] then G.leafMesh=forest end
    end)
end
G.sway=setmetatable({},{__mode="k"})
local cultivars={
 {.27,.61,0x54693C,0x758548},{.36,.51,0x395339,0x687D49},
 {.19,.71,0x455E33,0x799458},{.33,.68,0x355B47,0x567957},
 {.31,.52,0x4C623B,0x788749},{.23,.56,0x384E33,0x516844},
 {.39,.59,0x476039,0x758151},{.25,.78,0x455933,0x62743D},
 {.30,.61,0x485F4A,0x778958},{.38,.49,0x50592F,0x899656}}
-- R93: trees with branches and leaves (tools/trees), one mesh each with one picture: lighter than the ten balls before and a real
-- crown. In the New Year weeks the same trees come bare, with snow on the twigs. Until they have arrived the balls stand in.
local TREES={plane={{-.0337,.5699,.0145,1.0093,1.1928,.9047},{-.0103,.5739,.0320,.9724,1.1965,.9994}},linden={{.0250,.5428,.0038,.8305,1.1357,.7426},{.0380,.5332,-.0276,.9647,1.1122,.8706}},
    ash={{.0004,.5409,-.0235,.7867,1.1285,.8779},{.0404,.5560,.0467,.8862,1.1546,.8270}},fir={{.0034,.4767,.0036,.5203,1.0465,.5018},{-.0169,.4691,.0030,.5272,1.0618,.5682}}}
local LEAFY={"plane","linden","ash","linden","plane"}
local shoots local waiting={}
function G.treeKit(winter) -- answers true when all of them are here
    if shoots then return true end
    local shelf=game:GetService("ReplicatedStorage"):FindFirstChild("NYDAssets") if not shelf then return false end
    local t={}
    for k in pairs(TREES) do
        local src=shelf:FindFirstChild("r93_"..k..(winter and "_snow" or "")) if not src then return false end
        t[k]={}
        for _,p in ipairs(src:GetDescendants()) do if p:IsA("MeshPart") then
            local far=p.Name:find("far",1,true) and 2 or 1
            local sa=p:FindFirstChildOfClass("SurfaceAppearance") if not sa and p.TextureID=="" then return false end
            local c=p:Clone() c.Name="Tree" c.Anchored=true c.CanCollide=false c.CanTouch=false c.CanQuery=false c.Material=M.SmoothPlastic c.Color=Color3.new(1,1,1)
            sa=c:FindFirstChildOfClass("SurfaceAppearance") if sa then pcall(function() sa.AlphaMode=Enum.AlphaMode.Transparency end) end
            t[k][far]=c
        end end
        if not t[k][1] or not t[k][2] then return false end
    end
    shoots=t
    -- what stands already is exchanged in place, a dozen a frame; the streets themselves are not built again
    task.spawn(function() local n=0 for _,w in ipairs(waiting) do if w[1].Parent then local m=w[1].Parent w[1]:Destroy() G.shoot(m,w[2],w[3],w[4],w[5]) n+=1 if n%12==0 then task.wait() end end end table.clear(waiting) G.grown=n end)
    return true
end
-- R95: leaves are holes in a picture, and a phone pays for each of them. The city stands with the light meshes; only the trees round
-- the camera are exchanged for the full ones, they alone throw a shadow (the frame log of R93 showed 60 -> 45 frames).
local grove,free,bush={},{},nil
local NEAR={0,8,15,24}
local function dress(p,k,lod,h,t,id) local s=TREES[k][lod] p.Size=V(s[4],s[5],s[6])*h p.CFrame=t*CFrame.Angles(0,id*2.39,0)*C(-s[1]*h,s[2]*h,-s[3]*h) end -- the import turns a model by half a turn
function G.shoot(m,t,h,id,q)
    local k=h<14 and (G.winter and "fir" or "linden") or (id%7==3 or G.winter and id%5==1) and "fir" or LEAFY[1+id%#LEAFY]
    h*=k=="fir" and (h<14 and 1.05 or .98) or h<14 and 1.12 or .92+.08*math.sin(id*7)
    local p=shoots[k][2]:Clone() dress(p,k,2,h,t,id)
    p.CastShadow=false p.Parent=m G.count+=1
    grove[#grove+1]={p=p,k=k,h=h,t=t,id=id,x=t.Position.X,z=t.Position.Z}
    return p
end
local function back(e) if e.near then e.near.CFrame=C(0,-900,0) table.insert(free[e.k],e.near) e.near=nil if e.p.Parent then e.p.Transparency=0 end end end
local woodAt,choice=0,{}
function G.woods(at,now) -- every frame; works five times a second
    if not shoots or now<woodAt then return end woodAt=now+.2
    local most=NEAR[G.quality or 2] or 8
    table.clear(choice)
    for i=#grove,1,-1 do
        local e=grove[i]
        if not e.p.Parent then back(e) grove[i]=grove[#grove] grove[#grove]=nil
        else
            local d=(e.x-at.X)^2+(e.z-at.Z)^2 local r=(34+e.h*2.9)*(e.near and 1.14 or 1)
            if d<r*r and math.abs(e.p.Position.Y-at.Y)<170 then e.d=d/(r*r) choice[#choice+1]=e elseif e.near then back(e) end
        end
    end
    if #choice>most then table.sort(choice,function(a,b) return a.d<b.d end) for i=most+1,#choice do back(choice[i]) end end
    for i=1,math.min(most,#choice) do local e=choice[i]
        if not e.near then
            free[e.k]=free[e.k] or {} local p=table.remove(free[e.k])
            if not p then p=shoots[e.k][1]:Clone() if not bush then bush=Instance.new("Folder") bush.Name="NYDWood" bush.Parent=workspace end p.Parent=bush end
            dress(p,e.k,1,e.h,e.t,e.id) p.CastShadow=e.h>12 e.near=p e.p.Transparency=1
        end
    end
    G.woodNear,G.woodAll=math.min(most,#choice),#grove
end
function G.tree(m,t,h,id,q)
    if shoots then return G.shoot(m,t,h,id,q) end
    do local old=Instance.new("Model") old.Name="Crown" old.Parent=m waiting[#waiting+1]={old,t,h,id,q} m=old end
    local A,s,c=CFrame.Angles,math.sin,math.cos
    local sp=cultivars[1+id%#cultivars]
    local spread=sp[1]*(1+.17*s(19*id))
    local bark=({0x675846,0x443D37,0x63544A,0x776659})[1+id%4]
    local sample=forest[h<14 and 7 or 1+id%6]
    if sample and q>=3 then
        local cf=t*A(0,id*2.39,0)
        for k,g in ipairs(sample) do
            local part=g.part:Clone()
            part.Color=col(k==1 and bark or k==2 and sp[3] or sp[4])
            part.Size=g.size*h
            part.CFrame=cf*C(g.center*h)
            part.Parent=m
            if k>1 and q==4 then G.sway[part]=part.CFrame end
        end
        return
    end
    -- a trunk, a few limbs and a round crown of balls in several tones, the lighter ones on top
    local up=A(0,0,math.pi/2)
    if h<14 then -- shrubs in tubs and planters
        G.part(m,t*C(0,h*.2,0)*up,V(h*.4,h*.07,h*.07),bark,M.Wood,Enum.PartType.Cylinder)
        G.part(m,t*C(0,h*.56,0),V(h*.66,h*.66,h*.66),sp[3],M.LeafyGrass,Enum.PartType.Ball)
        G.part(m,t*C(.1*h*s(id),h*.84,.1*h*c(id)),V(h*.44,h*.44,h*.44),sp[4],M.LeafyGrass,Enum.PartType.Ball)
        return
    end
    local r=h*math.clamp(spread*1.12,.25,.38)
    local lean=C(.03*h*s(id*6),0,.03*h*c(id*3))
    G.part(m,t*lean*C(0,h*.25,0)*A(.03*c(id*3),0,-.03*s(id*6))*up,V(h*.54,h*.052,h*.052),bark,M.Wood,Enum.PartType.Cylinder)
    local n=({3,6,8,10})[q]
    if q>1 then for j=1,q>2 and 3 or 2 do local a=j*2.1+id G.line(m,t*lean*V(0,h*.4,0),t*lean*V(c(a)*r*.6,h*.62,s(a)*r*.6),h*.024,bark,M.Wood) end end
    local low,high=col(sp[3]),col(sp[4])
    local function ball(x,y,z,d,k) G.part(m,t*lean*C(x,y,z)*A(id*.7,id*1.3+k,0),V(d,d,d),low:Lerp(high,math.clamp(k,0,1)),M.LeafyGrass,Enum.PartType.Ball) end
    ball(0,h*.66,0,r*1.62,.2) ball(0,h*.66+r*.62,0,r*1.2,.95)
    for j=1,n-2 do
        local a=j*2.39996+id
        local e=((j*5+id)%7)/6
        ball(c(a)*r*.62,h*(.56+.2*e),s(a)*r*.62,r*(1.02-.2*e)*(1+.12*s(id+j*3)),.15+.75*e)
    end
end
-- Night city: emissive window grids, wet-road light pools and the neon look toggle.
-- Images are Open Cloud uploads listed in assets/manifest.json.
local night={on=false,brightness=1.25,windows={},roads={},lit={},budget=0}
G.night=night
local WINDOWS={132878661592685,74758429085623,97362279243463,98361488792462}
local ROAD_GLOW,NEON_SMEAR=136118336452136,76242093333322
local function holder(parent,cf,size)
    local p=Instance.new("Part")
    p.Name="NightGlass"
    p.Anchored=true p.CanCollide=false p.CanTouch=false p.CanQuery=false p.CastShadow=false
    p.Transparency=1 p.Size=size p.CFrame=cf
    p.Parent=parent
    return p
end
local function surface(p,face,ppu,reach)
    local gui=Instance.new("SurfaceGui")
    gui.Face=face
    gui.LightInfluence=0
    gui.Brightness=night.brightness
    gui.SizingMode=Enum.SurfaceGuiSizingMode.PixelsPerStud
    gui.PixelsPerStud=ppu
    gui.ClipsDescendants=true
    pcall(function() gui.MaxDistance=reach or 1500 end)
    gui.Enabled=night.on
    gui.Parent=p
    return gui
end
-- R55: the city lights up in the evening facade by facade (and goes dark the same way before the morning): every
-- window grid has its own moment between 0 and 1, night.evening(share) walks through them a few at a time.
local moments=setmetatable({},{__mode="k"})
function night.evening(share)
    local list=night.windows
    local n=#list
    if n==0 then return end
    local steps=math.abs(share-(night.share or -1))>.12 and n or math.min(n,36)
    night.share=share
    for _=1,steps do
        night.at=(night.at or 0)%n+1
        local gui=list[night.at]
        local on=(moments[gui] or .5)<share
        if gui.Enabled~=on then gui.Enabled=on end
    end
end
local function image(gui,id,tile,color,alpha)
    local img=Instance.new("ImageLabel")
    img.BackgroundTransparency=1
    img.Size=UDim2.fromScale(1,1)
    img.Image="rbxassetid://"..id
    img.ScaleType=Enum.ScaleType.Tile
    img.TileSize=tile
    img.ImageColor3=color or Color3.new(1,1,1)
    img.ImageTransparency=alpha or 0
    img.Parent=gui
    return img
end
-- A lit window grid in front of a facade: cf is the facade centre (front = -Z, toward the street),
-- spacing is the window bay width, floors are 14 studs tall, matching Midtown elevations.
function G.glaze(parent,cf,w,h,spacing,id,reach)
    if (G.quality or 3)<2 or w<8 or h<8 then return end
    local p=holder(parent,cf,V(w,h,.05))
    local ppu=reach and 1 or (G.quality or 3)>=4 and 3 or 2
    local gui=surface(p,Enum.NormalId.Front,ppu,reach)
    image(gui,WINDOWS[id%#WINDOWS+1],UDim2.fromOffset(spacing*8*ppu,14*8*ppu),Color3.fromRGB(255,222,178))
    moments[gui]=.04+.9*math.random() gui.Enabled=moments[gui]<(night.share or 0)
    night.windows[#night.windows+1]=gui
    return p
end
-- Roads register here; light pools are attached only near the driver (see night.update).
function G.wetRoad(part)
    night.roads[#night.roads+1]=part
end
function night.set(on)
    night.on=on
    for i=#night.windows,1,-1 do
        local gui=night.windows[i]
        if not gui.Parent then table.remove(night.windows,i) end
    end
    if not on then
        for road,p in pairs(night.lit) do p:Destroy() night.lit[road]=nil end
    end
end
local function pool(road)
    local s=road.Size
    local p=holder(road.Parent,road.CFrame*CFrame.new(0,s.Y*.5+.075,0),V(s.X-1,.02,s.Z))
    p.Name="WetLight"
    local gui=surface(p,Enum.NormalId.Top,1)
    gui.Brightness=1.2
    gui.Enabled=true
    image(gui,ROAD_GLOW,UDim2.fromOffset(math.max(20,s.X-1),120),Color3.fromRGB(255,186,116),.3)
    if (G.quality or 3)>=3 then image(gui,NEON_SMEAR,UDim2.fromOffset(170,210),Color3.new(1,1,1),.45) end
    return p
end
-- Keep light pools on the roads around the driver; cheap enough to call every streaming tick.
function night.update(x,z)
    if not night.on or (G.quality or 3)<2 or G.effects==false then
        if next(night.lit) then night.set(night.on) end
        return
    end
    local q=G.quality or 3
    local radius=({0,330,520,720})[q]
    local cap=({0,24,48,80})[q]
    local count=0
    for road,p in pairs(night.lit) do
        if not road.Parent then p:Destroy() night.lit[road]=nil
        else
            local pos=road.CFrame.Position
            if (pos.X-x)^2+(pos.Z-z)^2>(radius+200)^2 then p:Destroy() night.lit[road]=nil else count=count+1 end
        end
    end
    local added=0
    for _,road in ipairs(night.roads) do
        if count>=cap or added>=6 then break end
        if road.Parent and not night.lit[road] then
            local pos=road.CFrame.Position
            local reach=radius+road.Size.Z*.5
            if (pos.X-x)^2+(pos.Z-z)^2<reach*reach then
                night.lit[road]=pool(road) count=count+1 added=added+1
            end
        end
    end
end
-- Imported car bodies: MeshParts from Open Cloud uploads, loaded by the server into ReplicatedStorage.NYDAssets.
-- Part names carry a category letter (P paint, G glass, C chrome, T tyre, K black, L/R/A lamps, M rim, I interior)
-- and the source colour; wheels are prefixed W<corner>. REF is a 0.2-stud octahedron at the car origin.
G.kits={}
local KITS=G.kits
-- Joint lattices of the skinned bodies (assets/skin_info.json): joint J<ix><iy><iz> sits at (x[ix],y[iy],z[iz]).
G.GRIDS={
    civic_skin={x={-3.515,-1.738,0.04,1.817,3.595},y={0,2.461,4.922},z={-7.88,-6.622,-5.364,-4.105,-2.847,-1.589,-0.331,0.927,2.185,3.443,4.701,5.96,7.218}},
    m3_skin={x={-3.618,-1.81,-0.003,1.805,3.613},y={0,2.401,4.802},z={-7.822,-6.447,-5.072,-3.697,-2.322,-0.947,0.428,1.803,3.178,4.553,5.928,7.303,8.678}},
    challenger_skin={x={-3.871,-1.935,0,1.935,3.871},y={0,2.564,5.129},z={-8.752,-7.252,-5.752,-4.252,-2.752,-1.252,0.248,1.748,3.248,4.748,6.248,7.748,9.248}},
    porsche911_skin={x={-3.573,-1.787,-0,1.787,3.573},y={0,2.313,4.626},z={-8.01,-6.661,-5.312,-3.963,-2.614,-1.264,0.085,1.434,2.783,4.133,5.482,6.831,8.18}},
    goblin_skin={x={-4.032,-2.016,-0,2.016,4.032},y={0,2.164,4.329},z={-8.846,-7.438,-6.029,-4.621,-3.213,-1.804,-0.396,1.012,2.421,3.829,5.237,6.646,8.054}},
    taxi_skin={x={-3.623,-1.812,0,1.812,3.623},y={0,3.093,6.185},z={-8.536,-6.977,-5.419,-3.861,-2.302,-0.744,0.814,2.373,3.931,5.489,7.048,8.606,10.164}},
    gourami_skin={x={-3.469,-1.735,0,1.735,3.469},y={0,2.427,4.853},z={-8.414,-6.905,-5.397,-3.889,-2.38,-0.872,0.636,2.145,3.653,5.161,6.67,8.178,9.686}},
    taxi_lod_skin={x={-3.551,0,3.551},y={0,4.949},z={-8.535,-5.418,-2.302,0.815,3.931,7.048,10.164}},
    gourami_lod_skin={x={-3.429,0,3.429},y={0,4.853},z={-8.406,-5.395,-2.384,0.627,3.638,6.649,9.66}},
}

local function hex(n)
    local h=n:match("_(%x%x%x%x%x%x)")
    return h and tonumber(h,16) or 0x808080
end
function G.kit(name)
    if KITS[name]~=nil then return KITS[name] or nil end
    if not game then return nil end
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
    -- The importer turns glTF content to face Roblox's -Z; our files are already in game axes, so undo that half turn.
    local turn=CFrame.Angles(0,math.pi,0)
    local kit={body={},wheels={FR={},FL={},RR={},RL={}},name=name}
    for _,p in ipairs(m:GetDescendants()) do
        if p:IsA("MeshPart") and p~=ref then
            local rel=inv*p.CFrame
            local entry={part=p,cf=turn*CFrame.new(rel.Position*k)*rel.Rotation,size=p.Size*k,color=hex(p.Name)}
            local corner,cat=p.Name:match("W([FR][RL])(%u)_")
            local scat=p.Name:match("^S(%u)%d%d_")
            local panel=p.Name:match("^D(%u%u)%d_")
            if panel then
                entry.cat="P" entry.panel=panel
                table.insert(kit.body,entry)
            elseif scat then
                entry.cat=scat entry.skinned=true
                table.insert(kit.body,entry)
            elseif corner then
                entry.cat=cat
                table.insert(kit.wheels[corner],entry)
            else
                entry.cat=p.Name:match("(%u)%d%d%d%d") or "X"
                table.insert(kit.body,entry)
            end
        end
    end
    if #kit.body<4 or #kit.wheels.FR==0 then KITS[name]=false return nil end
    kit.grid=G.GRIDS[name]
    if kit.grid then
        local skinned=false
        for _,e in ipairs(kit.body) do if e.skinned then skinned=true break end end
        if not skinned then kit.grid=nil end
    end
    print("[NYD] kit",name,"scale",string.format("%.3f",k),"parts",#kit.body,kit.grid and "skinned" or "rigid")
    KITS[name]=kit
    return kit
end
local CAT={
    G={0x0E131A,Enum.Material.Glass,.28,.22},
    J={0xE6EBF2,Enum.Material.Glass,.5,.3},     -- clear front lamp lens
    V={0x8E0E14,Enum.Material.Glass,.18,.22},   -- red rear lamp lens (R49)
    C={nil,Enum.Material.Metal,0,.32},
    T={0x15171A,Enum.Material.SmoothPlastic,0,0},
    K={nil,Enum.Material.SmoothPlastic,0,.04},
    L={0xF2F5FF,Enum.Material.Neon,0,0},
    R={0xB8101A,Enum.Material.Neon,0,0},
    A={0xFF9A30,Enum.Material.SmoothPlastic,0,.1},
    M={nil,Enum.Material.Metal,0,.18},
    I={nil,Enum.Material.SmoothPlastic,0,0},
    X={nil,Enum.Material.SmoothPlastic,0,.05},
}
-- Damage overlays (R44): spider-web cracks for glass, scrapes for paint (transparent, the paint colour shows through)
G.BLOB="rbxassetid://103693958590291" -- soft contact shadow for low quality (assets/contact_blob.png); empty = no shadow plate
G.CRACK_A="rbxassetid://84775564205021"
G.CRACK_B="rbxassetid://72890605710660"
G.SCRATCH="rbxassetid://135974462781810"
-- MeshPart.TextureID does not let the part colour show through transparent texels, so damage goes on as Decals and
-- Textures (they composite over the part's own colour and material) on the face that looks the right way.
local function faceToward(cf,dir)
    local l=cf:VectorToObjectSpace(dir)
    local ax,ay,az=math.abs(l.X),math.abs(l.Y),math.abs(l.Z)
    if ax>=ay and ax>=az then return l.X>0 and Enum.NormalId.Right or Enum.NormalId.Left
    elseif ay>=az then return l.Y>0 and Enum.NormalId.Top or Enum.NormalId.Bottom end
    return l.Z>0 and Enum.NormalId.Back or Enum.NormalId.Front
end
function G.damageOverlay(p,cf,dir,image,tiled)
    if not image or not p or not p.Parent then return end
    local face=faceToward(cf,dir)
    local name=tiled and "Scrapes" or "Cracks"
    for _,d in ipairs(p:GetChildren()) do if d.Name==name and d.Face==face then return d end end
    local d=Instance.new(tiled and "Texture" or "Decal")
    d.Name=name d.Texture=image d.Face=face
    if tiled then d.StudsPerTileU=6 d.StudsPerTileV=6 d.Transparency=.12 end
    d.Parent=p
    return d
end
G.GLASS_DIR={Vector3.new(0,.35,-1),Vector3.new(-1,0,0),Vector3.new(1,0,0),Vector3.new(0,.35,1)}
local TEXSHEEN={C=.28,M=.14,K=.05,X=.05,T=0,I=0,E=.04,U=0}
local function textured(p,e)
    -- parts that carry the source model's atlas (R43): the texture gives the colour, the material only the sheen
    local sheen=TEXSHEEN[e.cat] or (e.sourceLivery and e.cat=="P" and .20)
    if sheen==nil or not p:IsA("MeshPart") then return end
    local ok,tid=pcall(function() return p.TextureID end)
    local sourceAppearance=e.sourceAtlas and p:FindFirstChildOfClass("SurfaceAppearance")
    if (not ok or tid==nil or tid=="") and not sourceAppearance then return end
    -- chrome trim and rims stay metal (Future lighting reflects the sky in them), the rest is satin plastic
    p.Color=Color3.new(1,1,1) p.MaterialVariant=""
    p.Material=(e.cat=="C" or e.cat=="M") and Enum.Material.Metal or Enum.Material.SmoothPlastic
    p.Reflectance=sheen
end
-- R69: tyres, rims, leather, plastic and glass of the imported cars used to share one smooth plastic. The authored colours stay,
-- the surface under them becomes the right one.
function G.sourceFinish(p,e)
    local M=Enum.Material
    local role=string.match(p.Name,"_(%a+)$")
    local cat=e.cat
    if cat=="G" then
        if not e.sourceWindowMap and e.color and e.color%256>(math.floor(e.color/65536)%256)+30 then p.Color=Color3.fromRGB(24,30,34) end -- bright blue panes read as toy glass
        p.Reflectance=math.max(p.Reflectance,.24)
    elseif cat=="T" then p.Material=M.Rubber p.Reflectance=0
    elseif role=="rim" then p.Material=M.Metal p.Reflectance=.17
    elseif role=="rotor" or role=="caliperback" or role=="hubring" then p.Material=M.Metal p.Reflectance=.1
    elseif role=="caliper" then p.Material=M.Metal p.Reflectance=.12
    elseif role=="upholstery" then p.Material=M.Leather p.Reflectance=0
    elseif role=="cabintrim" then p.Material=M.Metal p.Reflectance=.06
    elseif cat=="I" and not e.sourceCabinMap then p.Material=M.Leather p.Reflectance=0
    elseif cat=="K" and role~="aerotrim" then p.Material=M.Plastic p.Reflectance=.03
    elseif cat=="P" then p.Reflectance=math.max(p.Reflectance,.24) end
end
local PANE={G=true,J=true,V=true}
-- R70.1: these parts already carry both walls in the file (a front and a back sheet in the same place). Drawn from both sides
-- they fight each other and the paint gets dark splinters, so they stay one-sided. Measured from the models: tools/cars/see/rule.py
local SHEETS={
 aervelto_v3="HI0 OLC0 OLI0 OLK0 OLP0 OLU0 ORC0 ORI0 ORK0 ORP0 ORU0 QBFC0 QBFK0 QBFL0 QBFP0 QBFU0 QBRK0 QBRP0 QBRR0 QBRU0 QHDK0 QHDP0 QTKK0 QTKP0 SC00 SE54 SI06 SK09 SK10 SP24 SR50 SU31 SX36 WFLK WFLM_010203 WFLM_0d1117 WFLM_161518 WFLM_737f8d WFLM_76401a WFLT WFRK WFRM_010203 WFRM_0d1117 WFRM_161518 WFRM_737f8d WFRM_76401a WFRT WRLK WRLM_010203 WRLM_0d1117 WRLM_161518 WRLM_737f8d WRLM_76401a WRLT WRRK WRRM_010203 WRRM_0d1117 WRRM_161518 WRRM_737f8d WRRM_76401a WRRT",
 asti_v3="HI0 OLI0 OLP0 OLU0 ORI0 ORP0 ORU0 QBFL0 QBFP0 QBFU0 QBRA0 QBRR0 QBRU0 QTKP0 SA27 SE38 SI24 SP04 SR26 SU06 WFLM_9ea0a8 WFLT WFRM_9ea0a8 WFRT WRLM_9ea0a8 WRLT WRRM_9ea0a8 WRRT",
 canyon_v3="HI0 OLI0 OLP0 OLU0 ORI0 ORP0 ORU0 QBFP0 QBFU0 QBRU0 SE34 SI23 SK35 SL32 SU02 SX00 WFLM WFLT WFRM_9ea0a8 WFRT WRLM WRLT WRRM WRRT",
 challenger_v3="HI0 OLE0 OLI0 OLK0 OLX0 ORE0 ORK0 ORX0 QBFK0 QBFL0 QBRK0 QHDK0 QHDX0 QTKK0 QTKX0 SA38 SE03 SI08 SK11 SK12 SR51 SX33 WFLK WFLM_0c0c0c WFLM_550000 WFLM_5d5d5d WFRK WFRM_0c0c0c WFRM_550000 WFRM_5d5d5d WRLK WRLM_0c0c0c WRLM_5d5d5d WRRK WRRM_0c0c0c WRRM_550000 WRRM_5d5d5d",
 civic_v3="HI0 OLK0 OLP0 ORK0 ORP0 QBFC0 QBFK0 QBFP0 QBRC0 QBRK0 QHDC0 QHDK0 QTKC0 QTKK0 SC00 SE50 SK08 SK09 SK10 SX33 WFLK WFLM WFLT WFRK WFRM WFRT WRLK WRLM WRRK WRRM",
 coupe_v3="HI0 OLE0 OLI0 OLK0 OLP0 ORE0 ORI0 ORK0 ORP0 QBFA0 QBFE0 QBFK0 QBFL0 QBFP0 QBFU0 QBRK0 QBRU0 QTKK0 SA36 SE02 SI07 SK10 SL47 SR49 SU32 SX35 WFLK WFLM WFLT WFRK WFRM WFRT WRLK WRLM WRLT WRRK WRRM WRRT",
 e46_v3="HI0 OLI0 OLK0 OLP0 ORC0 ORI0 ORK0 ORP0 QBFK0 QBFL0 QBRK0 QBRP0 QBRR0 QHDK0 QHDP0 QTKK0 QTKP0 SC00 SC47 SE49 SI05 SK08 SK09 SL42 SP23 SP24 SR44 WFLK WFLM_0f0f0f WFLM_727272 WFLM_a19e82 WFLT WFRK WFRM_0f0f0f WFRM_727272 WFRM_a19e82 WFRT WRLK WRLM_727272 WRLM_a19e82 WRLT WRRK WRRM_727272 WRRM_a19e82 WRRT",
 eurovan_t3="OLK0 OLP0 ORK0 QBFA0 QBFK0 QBRK0 QHDK0 SE35 SK00 SK01 SX25 WFLK WFRK WRLK WRRK",
 gclass_t3="OLC0 OLK0 ORC0 ORK0 QBFC0 QBFC139 QBFK0 QBRK0 QBRR0 QHDK0 QTKK0 SC00 SC51 SK05 SK06 SX33 WFLK WFLM_040404 WFLM_cccccc WFRK WFRM_040404 WFRM_cccccc WRLK WRLM_040404 WRLM_cccccc WRRK WRRM_040404 WRRM_cccccc",
 gclass_v3="HI0 OLC0 OLI0 OLK0 OLU0 ORC0 ORE0 ORI0 ORK0 ORU0 QBFC0 QBFC144 QBFK0 QBRK0 QBRR0 QHDK0 QTKK0 SC00 SC56 SE05 SI09 SI10 SK13 SK14 SL50 SR52 SU35 SX39 WFLK WFLM_020202 WFLM_040404 WFLM_cccccc WFLM_ff0000 WFRK WFRM_020202 WFRM_040404 WFRM_cccccc WFRM_ff0000 WRLK WRLM_040404 WRLM_060606 WRLM_cccccc WRLM_ff0000 WRRK WRRM_040404 WRRM_060606 WRRM_cccccc WRRM_ff0000",
 gourami_t3="OLC0 OLK0 ORC0 ORK0 QBFA0 QBFC0 QBFK0 QBFX0 QBRC0 SA33 SC01 SC02 SE47 SP21 SR35 WFLM_3b3b3b WRLM_3b3b3b WRRM_3b3b3b",
 hai_v3="HI0 OLC0 OLE0 OLI0 OLK0 OLU0 ORC0 ORE0 ORI0 ORK0 ORU0 QBFC0 QBFE0 QBFK0 QBFU0 QBRC0 QBRK0 QBRR0 QBRU0 QHDK0 QTKK0 SC00 SC56 SE06 SI11 SI12 SK15 SK16 SR51 SU37 SX42 WFLK WFLM WFRK WFRM WRLK WRLM WRRK WRRM",
 iron_v3="HI0 OLC0 OLP0 OLU0 OLX0 ORC0 ORP0 ORU0 ORX0 QBFC0 QBFC144 QBFP0 QBFU0 QBFX0 QBRC0 QBRP0 QBRU0 QBRX0 QHDP0 QTKC0 QTKP0 QTKX0 SC02 SI12 SI13 SP23 SP24 SU31 SX36 WFLK WFLM_6f7174 WFRK WFRM_6f7174 WRLK WRLM WRRK WRRM",
 kaban_v3="HI0 OLC0 OLI0 OLK0 OLU0 ORC0 ORI0 ORK0 ORU0 QBFA0 QBFC0 QBFK0 QBFL0 QBRC0 QBRR0 QBRU0 QHDK0 QTKC0 QTKK0 SA39 SC00 SC54 SE07 SI09 SI10 SK13 SL49 SR51 SU34 SX38 WFLK WFLM WFRK WFRM WRLK WRLM WRRK WRRM",
 kaveria_v3="HI0 OLC0 OLI0 OLK0 OLP0 OLU0 ORC0 ORI0 ORK0 ORP0 ORU0 QBFK0 QBFL0 QBFP0 QBFU0 QBRC0 QBRK0 QBRU0 QHDK0 QHDP0 QTKK0 QTKP0 SC00 SE04 SI06 SK09 SL47 SP23 SR49 SU30 SU31 SX36 WFLK WFLM_8d9196 WFLT WFRK WFRM_8d9196 WFRT WRLK WRLM_8d9196 WRLT WRRK WRRM_8d9196 WRRT",
 kirir_v3="HI0 OLU0 ORU0 QBFU0 QBRA0 QBRR0 QBRU0 QTKP0 SA27 SE40 SR25 SU18 SX00 WFLM_9ea0a8 WFLT WFRM_9ea0a8 WFRT WRLM_9ea0a8 WRLT WRRM_9ea0a8 WRRT",
 lb85_t3="OLU0 ORU0 QBFU0 QBRP0 QBRU0 SE38 SX22 WFLK WFLT WFRK WFRT WRLK WRLT WRRK WRRT",
 lct_t3="QBFU0 SX20 WFLK WFRK WRLK WRLM WRLT WRRK WRRM WRRT",
 maywald_v3="HI0 OLC0 OLI0 OLK0 OLU0 ORC0 ORI0 ORK0 ORU0 QBFC0 QBFC1 QBFC2 QBFC3 QBFK0 QBFL0 QBFU0 QBRC0 QBRK0 QBRU0 QHDC0 QHDK0 QTKC0 QTKK0 SC00 SC61 SE10 SI14 SI15 SI16 SK19 SL56 SR58 SU40 SX45 SX60 WFLK WFLM_0d0d0d WFLM_1b1c1f WFLM_414141 WFLM_c9ccd0 WFRK WFRM_0d0d0d WFRM_1b1c1f WFRM_414141 WFRM_c9ccd0 WRLK WRLM_1b1c1f WRLM_414141 WRLM_c9ccd0 WRRK WRRM_1b1c1f WRRM_414141 WRRM_c9ccd0",
 phoenix_v3="HI0 OLI0 OLP0 OLU0 ORI0 ORP0 ORU0 QBFA0 QBFL0 QBFU0 QBRA0 QBRU0 QTKP0 SA25 SE39 SI03 SR28 SU01 SX00 WFLM WFLT WFRM WFRT WRLM_9ea0a8 WRLT WRRM_9ea0a8 WRRT",
 porsche911_v3="HI0 OLC0 OLK0 ORC0 ORI0 ORK0 QBFC0 QBFK0 QBFL0 QBRC0 QBRK0 QBRR0 QHDC0 QHDK0 QTKC0 QTKK0 QTKX0 SC00 SI08 SK11 SL44 SR46 SX32 WFLK WFLM WFRK WFRM WRLK WRLM WRRK WRRM",
 regent_v3="HI0 OLC0 OLI0 OLK0 OLP0 OLX0 ORC0 ORI0 ORK0 ORP0 ORX0 QBFC0 QBFK0 QBFL0 QBFX0 QBRC0 QBRK0 QBRP0 QBRR0 QHDC0 QHDK0 QHDX0 QTKC0 SC00 SC52 SE53 SI08 SK11 SL47 SP24 SR49 SX32 WFLK WFLM WFLT WFRK WFRM WFRT WRLK WRLM WRLT WRRK WRRM WRRT",
 rod_v3="HI0 OLI0 OLP0 OLU0 ORI0 ORP0 ORU0 QBFU0 QBRP0 QBRU0 SE34 SI01 SK35 SL32 SP11 SU18 SX23 WFLK WFLM WFRK WFRM WRLK WRLM WRLT WRRK WRRM WRRT",
 saba_v3="HI0 OLI0 OLP0 OLU0 ORP0 ORU0 QBFP0 QBFU0 QBRU0 SA25 SC39 SE37 SI08 SR26 SU02 SU03 SX00 WFLM_9ea0a8 WFLT WFRM_9ea0a8 WFRT WRLM_9ea0a8 WRLT WRRM_9ea0a8 WRRT",
 serafina_v3="HI0 OLI0 OLK0 ORI0 ORK0 QBFC0 QBFK0 QBRC0 QBRK0 QBRR0 QHDC0 QHDK0 QTKC0 QTKK0 SC00 SI06 SK09 SK10 SK11 SR45 SX32 WFLK WFLM_000000 WFLM_040404 WFLM_6c0000 WFLM_9c9c9c WFRK WFRM_000000 WFRM_040404 WFRM_6c0000 WFRM_9c9c9c WRLK WRLM_000000 WRLM_040404 WRLM_6c0000 WRLM_9c9c9c WRRK WRRM_000000 WRRM_040404 WRRM_6c0000 WRRM_9c9c9c",
 sonder_v3="HI0 OLC0 OLI0 OLK0 OLP0 ORC0 ORI0 ORK0 ORP0 QBFC0 QBFK0 QBFL0 QBFP0 QBRC0 QBRK0 QBRP0 QBRR0 QHDC0 QHDK0 QHDP0 QTKC0 QTKK0 QTKP0 SC00 SC53 SE07 SI09 SI10 SK13 SK14 SL48 SP30 SR50 SX35 WFLK WFLM_0d0d0d WFLM_414141 WFLM_8e1512 WFLM_a9adb3 WFLT WFRK WFRM_0d0d0d WFRM_414141 WFRM_8e1512 WFRM_a9adb3 WFRT WRLK WRLM_0d0d0d WRLM_414141 WRLM_8e1512 WRLM_a9adb3 WRLT WRRK WRRM_0d0d0d WRRM_414141 WRRM_8e1512 WRRM_a9adb3 WRRT",
 spectra_v3="OLK0 OLP0 ORK0 ORP0 QBFK0 QBFP0 QBRK0 QHDK0 QTKK0 QTKP0 SK00 SK01 SK02 SP16 SP17 SR37 WFLK WFLM WFRK WFRM WRLK WRLM WRRK WRRM",
 sprinter_t3="OLK0 OLP0 ORK0 ORP0 QBFC127 QBFK0 QBFL0 QBFX126 QBRK0 QBRP0 QBRR0 QHDK0 QHDP0 QTKK0 SC39 SE40 SK00 SK01 SL32 SP15 SR34 SX24 WFLK WFRK WRLK WRRK",
 suprema_v3="OLC0 OLI0 OLK0 ORC0 ORI0 ORK0 QBFK0 QBFL0 QBRC0 QBRK0 QBRR0 QHDK0 QTKK0 SA31 SC00 SC50 SE52 SI04 SK07 SK08 SK09 SL44 SR47 SX30 WFLK WFRK WRLK WRRK",
 torvane_v3="OLC0 OLK0 OLP0 ORC0 ORK0 ORP0 QBFK0 QBFP0 QBRC0 QBRK0 QBRP0 QHDK0 QTKK0 SA30 SC00 SE50 SK04 SK05 SL43 SP21 SP22 SR45 SX29 WFLK WFLM WFRK WFRM WRLK WRLM WRRK WRRM",
 tozzo_v3="OLP0 OLU0 ORU0 QBFU0 QBRU0 SA31 SE37 SI01 SR36 SU03 WFLM_9ea0a8 WFLT WFRM_9ea0a8 WFRT WRLM WRLT WRRM WRRT",
 valor_v3="HI0 OLC0 OLI0 OLK0 OLP0 ORC0 ORI0 ORK0 ORP0 QBFC0 QBFK0 QBFP0 QBRC0 QBRK0 QHDC0 QHDK0 QTKC0 QTKK0 SA36 SC00 SC01 SC50 SE52 SI09 SK12 SK13 SK14 SP28 SR48 SX35 WFLK WFLM_423633 WFLM_5e5e60 WFLM_dadbd6 WFRK WFRM_423633 WFRM_5e5e60 WFRM_dadbd6 WRLK WRLM WRRK WRRM",
 vantor_v3="OLC0 OLK0 ORC0 ORK0 QBFC0 QBFK0 QBFP0 QBRC0 QBRK0 QBRP0 QHDK0 QTKK0 QTKP0 SC00 SC45 SK07 SK08 SL40 SX31 WFLK WFLM_0f0f0f WFLM_111111 WFLM_151515 WFLM_505050 WFLM_e0e0e0 WFRK WFRM_0f0f0f WFRM_111111 WFRM_151515 WFRM_171717 WFRM_e0e0e0 WRLK WRLM_0f0f0f WRLM_111111 WRLM_151515 WRLM_171717 WRLM_e0e0e0 WRRK WRRM_0f0f0f WRRM_111111 WRRM_151515 WRRM_505050 WRRM_e0e0e0",
 wraith_v3="OLK0 OLP0 OLX0 ORK0 ORP0 ORX0 QBFC0 QBFK0 QBFX0 QBRK0 QBRP0 QBRR0 QBRX0 QHDK0 QHDX0 QTKK0 QTKX0 SC47 SE48 SK04 SP18 SR44 SX27 WFLK WFLM WFRK WFRM WRLK WRLM WRRK WRRM",
 zhiga_v3="OLC0 OLK0 ORC0 ORK0 QBFA0 QBFC0 QBFK0 QBFL0 QBRA0 QBRC0 QBRK0 QHDK0 QTKK0 SC00 SE47 SI05 SK08 SK09 SK10 SU48 WFLK WFRK WRLK WRRK"}
G.SHEETS=SHEETS
local function dress(p,e,paint)
    p.Anchored=true p.CanCollide=false p.CanTouch=false p.CanQuery=false
    for _,d in ipairs(p:GetChildren()) do
local restored=e.sourceOpticMap or e.sourceCabinMap or e.sourceWindowMap
if d:IsA("SurfaceAppearance")and not(restored or e.sourceAtlas and(TEXSHEEN[e.cat]~=nil or e.sourceLivery and e.cat=="P"))then d:Destroy()end
    end
    if e.cat=="P" then
        p.Color=paint p.Material=Enum.Material.SmoothPlastic p.Reflectance=.2
        if G.carVariants then p.MaterialVariant="NYDCarPaint" p.Reflectance=.21 end
    else
        local c=CAT[e.cat] or CAT.X
        local col=c[1] or e.color
        if e.cat=="K" or e.cat=="I" then
            local r,g,b=math.floor(col/65536)%256,math.floor(col/256)%256,col%256
            if r+g+b>240 then col=0x1A1D22 end
        end
        p.Color=G.color(col) p.Material=c[2] p.Transparency=c[3] p.Reflectance=c[4]
        if G.carVariants then
            if e.cat=="C" then p.Material=Enum.Material.Metal p.MaterialVariant="NYDChrome" p.Reflectance=.35
            elseif e.cat=="M" then p.Material=Enum.Material.Metal p.MaterialVariant="NYDRim" p.Reflectance=0
            elseif e.cat=="T" then p.Material=Enum.Material.Plastic p.MaterialVariant="NYDRubber" p.Reflectance=0
            elseif e.cat=="K" then p.Material=Enum.Material.Plastic p.MaterialVariant="NYDTrim" p.Reflectance=0
            elseif e.cat=="G" then p.Reflectance=math.max(p.Reflectance,.38) end
        end
    end
    -- Only the visually verified source kit carries glazing metadata. Its real window colour/opacity
    -- must not be overwritten by the dark showroom glass used by the legacy fleet.
    if e.cat=="G" and e.sourceGlass then
p.Color=e.sourceWindowMap and Color3.new(1,1,1)or G.color(e.color)p.MaterialVariant=""
        p.Transparency=e.sourceGlass.transparency p.Reflectance=e.sourceGlass.reflectance
        -- Actual single-sheet source glass needs both faces for the cockpit. Measured
        -- thick dual shells already expose one oppositely wound face on either side;
        -- rendering both layers would stack alpha and darken the driver's view.
if e.sourceWindowMap then
local sa=p:FindFirstChildOfClass("SurfaceAppearance")
if sa then sa.AlphaMode=Enum.AlphaMode.Overlay end
end
        if p:IsA("MeshPart") then p.DoubleSided=e.sourceGlassDouble==true end
    elseif e.sourceGauge then
        -- Actual clear instrument lens, not a window tinted with the car.
        p.Color=Color3.fromRGB(180,185,190) p.MaterialVariant="" p.Transparency=.93 p.Reflectance=.04
        if p:IsA("MeshPart") then p.DoubleSided=true end
    end
    textured(p,e)
    -- Source fixed livery is the actual authored red/carbon/gold texture, not an ordinary paint chip.
if e.sourceCabinMap or e.sourceOpticMap then
p.Color=Color3.new(1,1,1)p.Material=Enum.Material.SmoothPlastic
p.MaterialVariant=""p.Transparency=0 p.LocalTransparencyModifier=0
p.Reflectance=e.sourceOpticMap and .12 or 0
end
    if e.sourceLivery and e.cat=="P" then p:SetAttribute("NYDLiveryColor",G.color(e.sourceLivery)) end
    if e.sourceInsert then
        local sa=p:FindFirstChildOfClass("SurfaceAppearance")
        if sa then sa.AlphaMode=Enum.AlphaMode.Transparency end
        p.Transparency=.02 -- native smooth alpha for the source thin grille, without a new mesh
    end
    -- Certified source RGB surfaces are opaque even when an atlas elsewhere contains alpha.
    -- The importer dropped authored doubleSided on these single-sheet outer body panels.
    if e.sourceKit then p:SetAttribute("NYDSourceKit",true) end
    if e.sourceOpaque then
        p:SetAttribute("NYDSourceOpaque",true)
        p.Transparency=0 p.LocalTransparencyModifier=0
        local sa=p:FindFirstChildOfClass("SurfaceAppearance")
        -- The audited opaque-role UV texels have alpha=1, so stable Overlay preserves the exact
        -- source atlas (including shared masked-grille atlases) without relying on beta Opaque.
        if sa then sa.AlphaMode=Enum.AlphaMode.Overlay end
        -- Authored source opaque body sheets include the real carbon floor, inner bulkhead,
        -- trim and hardware, not just paint. Single-sided culling exposed the road through them.
        -- Closed wheels, steering wheel and actual separate calipers retain imported sidedness.
        if e.kind~="wheel" and e.kind~="helm" and not e.caliperCorner then p.DoubleSided=true end
    end
    if e.sourceKit then G.sourceFinish(p,e) end
    -- R70: the import drops "double sided" from every sheet of every car. Seen from behind (a far door through the window, a rim,
    -- a sill, a torn bonnet) such a sheet was not drawn at all and one looked straight through the car. Only panes stay as they are.
    if p:IsA("MeshPart") and not PANE[e.cat] and not e.oneSided and not e.sourceInsert and not e.sourceLens and not e.sourceGauge
        and not (e.sourceLamp and e.sourceLamp.kind=="lens") then p.DoubleSided=true end
    if e.oneSided and not PANE[e.cat] then p:SetAttribute("OneSided",true) end
    p.CastShadow=e.cat~="G" and e.size.Magnitude>1.2
    p.Size=e.size
end

-- ===== Destruction for imported bodies: torn panels, flying debris, glass, smoke, fire and leaks =====
local Debris=game and game:GetService("Debris")
local function debrisFolder()
    local f=workspace:FindFirstChild("NYDDebris")
    if not f then f=Instance.new("Folder") f.Name="NYDDebris" f.Parent=workspace end
    return f
end
local liveDebris=0
-- Which damage channel tears which panel off, and the threshold it takes.
local TEAR={BF={"front",.5},HD={"front",.72},TK={"rear",.7},BR={"rear",.5},DL={"left",.68},DR={"right",.68}}
local function channel(v,name)
    if name=="front" then return v.front or 0 elseif name=="rear" then return v.rear or 0
    elseif name=="left" then return v.damage[3] or 0 else return v.damage[4] or 0 end
end
-- Debris flies on its own little ballistic solver instead of the physics engine: client-made unanchored parts
-- were freezing in mid-air under streaming. Pieces arc, tumble, bounce, settle flat on the road and fade.
local flying={}
local flyConn
local function flyPose(p,s,cf)
p.CFrame=cf
if s.members then
for _,k in ipairs(s.members)do
if k.part.Parent then k.part.CFrame=cf*k.localCF end
end
end
end
local function halfY(cf,size)
return .5*(math.abs(cf.RightVector.Y)*size.X+math.abs(cf.UpVector.Y)*size.Y+math.abs(cf.LookVector.Y)*size.Z)
end
local function panelSupport(s,rot)
local half=halfY(rot,s.panelSize)
if s.members then for _,k in ipairs(s.members)do
if k.part.Parent then
local cf=rot*k.localCF
half=math.max(half,halfY(cf,k.size)-cf.Y)
end
end end
return half
end
local function panelGround(s,pos)
if not s.surface then return end
if not s.sx or(pos.X-s.sx)^2+(pos.Z-s.sz)^2>.04 then
local h,kind=s.surface(pos.X,pos.Z)
if kind then s.ground=h end
s.sx,s.sz=pos.X,pos.Z
end
end
local function flyStep(dt)
    dt=math.min(dt,.05)
    for p,s in pairs(flying) do
        if not p.Parent or os.clock()>s.die then flying[p]=nil
        else
            s.v=s.v+Vector3.new(0,-150*dt,0)
            local cf=p.CFrame
            local pos=cf.Position+s.v*dt
            local rot=cf.Rotation*CFrame.Angles(s.w.X*dt,s.w.Y*dt,s.w.Z*dt)
local support=s.half
if s.panelSize and pos.Y<=s.ground+s.radius+2 then
panelGround(s,pos)
support=panelSupport(s,rot)
end
if pos.Y-support<=s.ground then
pos=Vector3.new(pos.X,s.ground+support,pos.Z)
                if s.v.Y<-14 then
                    s.v=Vector3.new(s.v.X*.55,-s.v.Y*.3,s.v.Z*.55) s.w=s.w*.55
                else
                    local k=math.max(0,1-dt*5)
                    s.v=Vector3.new(s.v.X*k,0,s.v.Z*k) s.w=s.w*k
                    local _,yaw=(s.lay and rot*s.lay:Inverse() or rot):ToOrientation()
                    rot=rot:Lerp(s.lay and CFrame.Angles(0,yaw,0)*s.lay or CFrame.Angles(0,yaw,0),math.min(1,dt*(s.lay and 5 or 8)))
if s.panelSize then pos=Vector3.new(pos.X,s.ground+panelSupport(s,rot),pos.Z)end
if s.v.Magnitude<.4 then flyPose(p,s,CFrame.new(pos)*rot)flying[p]=nil continue end
                end
            end
flyPose(p,s,CFrame.new(pos)*rot)
        end
    end
    if next(flying)==nil and flyConn then flyConn:Disconnect() flyConn=nil end
end
local function fling(p,frame,velocity,push,life,ground)
    p.Anchored=true p.CanCollide=false p.CanTouch=false p.CanQuery=false
    p.Parent=debrisFolder()
    local pos=p.CFrame.Position
    if not ground then ground=frame.Position.Y-1.5 pcall(function()
        local params=RaycastParams.new()
        params.FilterType=Enum.RaycastFilterType.Include
        local list={}
        for _,name in ipairs({"MidtownPatrol","PatrolGround"}) do local f=workspace:FindFirstChild(name) if f then list[#list+1]=f end end
        for _,c in ipairs(workspace:GetChildren()) do if c.Name=="PatrolGround" or c.Name=="PatrolCover" then list[#list+1]=c end end
        params.FilterDescendantsInstances=list
        local hit=workspace:Raycast(pos+Vector3.new(0,4,0),Vector3.new(0,-80,0),params)
        if hit then ground=hit.Position.Y end
    end) end
    local s=p.Size
    flying[p]={v=velocity+push,w=Vector3.new(math.random()-.5,math.random()-.5,math.random()-.5)*12,
        ground=ground,half=math.min(s.X,s.Y,s.Z)/2,die=os.clock()+life}
    if not flyConn and game then pcall(function() flyConn=game:GetService("RunService").Heartbeat:Connect(flyStep) end) end
    if Debris then Debris:AddItem(p,life) end
end
local function flingPanel(parts,frame,velocity,push,life)
if#parts==0 then return end
local lead=parts[1]
for i=2,#parts do if parts[i].Size.Magnitude>lead.Size.Magnitude then lead=parts[i]end end
local cf=lead.CFrame
fling(lead,frame,velocity,push,life)
local s=flying[lead]
s.panelSize=lead.Size s.radius=lead.Size.Magnitude/2
s.surface=G.debrisSurface
panelGround(s,cf.Position)
if#parts==1 then return end
s.members={}
for _,p in ipairs(parts)do if p~=lead then
local localCF=cf:ToObjectSpace(p.CFrame)
p.Anchored=true p.CanCollide=false p.CanTouch=false p.CanQuery=false
p.Parent=lead.Parent
local size=p.Size
s.members[#s.members+1]={part=p,localCF=localCF,size=size}
s.radius=math.max(s.radius,localCF.Position.Magnitude+size.Magnitude/2)
if Debris then Debris:AddItem(p,life)end
end end
end
-- R96: a door, a bumper, a wing mirror that comes off as one thing. at,size: its box; lay: how it comes to rest
function G.throw(parts,at,size,velocity,push,life,lay,spin)
    if not workspace or #parts==0 then return end
    local lead=Instance.new("Part")
    lead.Name="NYDThrown" lead.Size=size lead.CFrame=at lead.Transparency=1 lead.CastShadow=false lead.Anchored=true lead.CanCollide=false lead.CanTouch=false lead.CanQuery=false
    fling(lead,at,velocity,push,life,at.Position.Y-3)
    local s=flying[lead]
    s.panelSize=Vector3.new(.05,.05,.05) s.radius=size.Magnitude/2 s.surface=G.debrisSurface s.lay=lay s.members={}
    if spin then s.w=spin end
    panelGround(s,at.Position)
    for _,p in ipairs(parts) do
        local k=at:ToObjectSpace(p.CFrame)
        p.Anchored=true p.CanCollide=false p.CanTouch=false p.CanQuery=false p.Parent=lead.Parent
        s.members[#s.members+1]={part=p,localCF=k,size=p.Size}
        if Debris then Debris:AddItem(p,life) end
    end
    return lead
end
-- Torn panels: the skinned shell piece cannot leave its skeleton (it would hang in the air), so it is hidden
-- and replaced by real painted sheet-metal pieces with the panel's size, colour and finish.
local function panelChunks(p,frame,velocity,push,life)
    if not workspace then return end
    if p:GetAttribute("Torn") then
        p:SetAttribute("PanelAlpha",p.Transparency)
        p:SetAttribute("PanelSolid",p.CanCollide)
        p:SetAttribute("PanelQuery",p.CanQuery)
    end
    p.Transparency=1
    p.CanCollide=false p.CanQuery=false
    local s=p.Size
    local dims={s.X,s.Y,s.Z}
    table.sort(dims)
    local thin=math.clamp(dims[1]*.18,.08,.22)
    local pieces=dims[3]>5 and 3 or 2
    for i=1,pieces do
        local c=Instance.new("Part")
        c.Name="PanelPiece"
        c.Size=Vector3.new(math.max(.4,dims[3]/pieces*(1+math.random()*.25)),thin,math.max(.4,dims[2]*(.75+math.random()*.3)))
        c.Color=p:GetAttribute("NYDLiveryColor") or p.Color c.Material=Enum.Material.SmoothPlastic c.Reflectance=.12
        c.TopSurface=Enum.SurfaceType.Smooth c.BottomSurface=Enum.SurfaceType.Smooth
        local off=CFrame.new((i-(pieces+1)/2)*dims[3]/pieces*.8,0,0)
        c.CFrame=p.CFrame*off*CFrame.Angles((math.random()-.5)*.6,(math.random()-.5)*.6,(math.random()-.5)*.6)
        local edge=Instance.new("Part") -- dark underside so the pieces read as stamped steel
        edge.Size=Vector3.new(c.Size.X*.96,.03,c.Size.Z*.96) edge.Color=Color3.fromRGB(40,40,42) edge.Material=Enum.Material.Metal
        edge.CFrame=c.CFrame*CFrame.new(0,-thin/2-.016,0) edge.CanCollide=false edge.Massless=true edge.CanQuery=false
        local w=Instance.new("WeldConstraint") w.Part0=c w.Part1=edge w.Parent=edge
        edge.Parent=c
        fling(c,frame,velocity,push*(.8+math.random()*.45),life)
    end
end
-- Small shards thrown from the impact point: paint, trim and glass in proportion to the hit.
function G.shards(frame,at,normal,velocity,paint,power,glassy)
    if not workspace or G.effects==false then return end
    local q=G.quality or 3
    local count=math.floor(math.clamp((4+power*26)*({.25,.5,1,1.4})[q],2,40))
    if liveDebris>140 then count=math.min(count,4) end
    local spot=frame*at
    local ground=G.debrisSurface and G.debrisSurface(spot.X,spot.Z) or nil
    if ground and (ground<spot.Y-30 or ground>spot.Y+3) then ground=nil end
    for i=1,count do
        local glass=glassy and i%3==0
        local p=Instance.new(i%4==0 and "WedgePart" or "Part")
        p.Size=Vector3.new(.15+math.random()*.5,.05+math.random()*.12,.15+math.random()*.55)
        p.Color=glass and Color3.fromRGB(170,205,220) or (i%3==1 and Color3.fromRGB(28,30,34) or paint)
        p.Material=glass and Enum.Material.Glass or Enum.Material.SmoothPlastic
        p.Transparency=glass and .35 or 0
        p.CastShadow=false
        local spread=Vector3.new(math.random()-.5,math.random()*.8,math.random()-.5)*2.2
        p.CFrame=frame*CFrame.new(at+spread*.4)*CFrame.Angles(math.random()*6,math.random()*6,math.random()*6)
        local dir=(frame:VectorToWorldSpace(normal)+frame:VectorToWorldSpace(spread)*.6).Unit
        liveDebris=liveDebris+1
        task.delay(14,function() liveDebris=liveDebris-1 end)
        fling(p,frame,velocity*.55,dir*(12+math.random()*28)*(.5+power),11+math.random()*5,ground) -- R96: the glass stays on the road longer
    end
end
local function emitter(parent,kind)
    local e=Instance.new("ParticleEmitter")
    e.Name=kind
    if kind=="Smoke" then
        e.Texture="rbxasset://textures/particles/smoke_main.dds"
        e.Color=ColorSequence.new(Color3.fromRGB(200,200,200),Color3.fromRGB(70,70,72))
        e.Size=NumberSequence.new({NumberSequenceKeypoint.new(0,.8),NumberSequenceKeypoint.new(1,5)})
        e.Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,.55),NumberSequenceKeypoint.new(1,1)})
        e.Lifetime=NumberRange.new(1.6,3) e.Speed=NumberRange.new(3,6) e.SpreadAngle=Vector2.new(25,25)
        e.Acceleration=Vector3.new(0,4,0) e.RotSpeed=NumberRange.new(-40,40)
    else
        e.Texture="rbxasset://textures/particles/fire_main.dds"
        e.Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromRGB(255,220,140)),ColorSequenceKeypoint.new(.4,Color3.fromRGB(255,120,30)),ColorSequenceKeypoint.new(1,Color3.fromRGB(120,30,10))})
        e.LightEmission=1
        e.Size=NumberSequence.new({NumberSequenceKeypoint.new(0,1.6),NumberSequenceKeypoint.new(1,.2)})
        e.Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,.1),NumberSequenceKeypoint.new(1,1)})
        e.Lifetime=NumberRange.new(.4,.9) e.Speed=NumberRange.new(4,8) e.SpreadAngle=Vector2.new(20,20)
        e.Acceleration=Vector3.new(0,6,0)
    end
    e.EmissionDirection=Enum.NormalId.Top
    e.Rate=0
    e.Parent=parent
    return e
end
-- Traffic and police wrecks: tear panels off past the same thresholds as the player car, throw shards and glass,
-- and start the engine bay smoking. d = six crush channels (1-2 front, 3 left, 4 right, 5-6 rear).
function G.wreckTraffic(obj,d,velocity,power,at)
    if not obj or not obj.Parent or not workspace then return end
    local frame=obj:GetPivot()
    local ch={front=math.max(d[1],d[2]),rear=math.max(d[5],d[6]),left=d[3],right=d[4]}
    -- R81: nothing is torn off any more: behind a bumper or a bonnet there is no second wall, one looked into an empty box
    local paint,glassy=nil,false
    for _,p in ipairs(obj:GetChildren()) do
        if p:IsA("BasePart") then
            if p:GetAttribute("Panel") then paint=paint or p.Color elseif p:GetAttribute("Glass") then glassy=true end
        end
    end
    local rel=frame:PointToObjectSpace(at)
    local normal=Vector3.new(rel.X,.3,rel.Z)
    G.shards(frame,rel,normal.Magnitude>.1 and normal.Unit or Vector3.yAxis,velocity,paint or Color3.fromRGB(120,120,120),math.clamp(power,0,1),glassy)
    if ch.front>.55 and obj.PrimaryPart and not obj.PrimaryPart:FindFirstChild("WreckSmoke") then
        local a=Instance.new("Attachment") a.Name="WreckSmoke"
        a.Position=obj.PrimaryPart.CFrame:PointToObjectSpace(frame*Vector3.new(0,3,-6))
        a.Parent=obj.PrimaryPart
        local e=emitter(a,"Smoke") e.Rate=ch.front>.8 and 22 or 10
        if ch.front>.9 then local f=emitter(a,"Fire") f.Rate=18 end
    end
end
-- Gunfire on cars: glass shatters, sparks fly, and after enough hits the car goes up in flames.
-- R59: the blast itself is module Boom; here the car loses its panels and glass and turns black.
function G.explodeCar(obj,o)
    if not obj or not obj.Parent or not workspace then return end
    o=o or {}
    local frame=obj:GetPivot()
    if G.boom then G.boom.car(obj,o) end
    pcall(G.wreckTraffic,obj,{1,1,1,1,1,1},Vector3.new(0,26,0),1.2,frame.Position+Vector3.new(0,1.5,0))
    for _,p in ipairs(obj:GetDescendants()) do
        if p:IsA("BasePart") and p.Transparency<1 then
            if p:GetAttribute("Glass") then
                if p:GetAttribute("Alpha0")==nil then p:SetAttribute("Alpha0",p.Transparency) end
                p.Transparency=1
            else
                if p:GetAttribute("Paint0")==nil then p:SetAttribute("Paint0",p.Color) end
                p.Color=p.Color:Lerp(Color3.fromRGB(16,14,13),.86)
            end
        end
    end
    local root=obj.PrimaryPart
    if root and G.boom then
        G.boom.burn(root,root.CFrame:ToObjectSpace(frame*CFrame.new(0,2.6,-3.4)),18)
    end
end
-- which wheel is this part (0 left front, 1 left rear, 2 right front, 3 right rear)?
function G.tyreOf(obj,part)
    local w=G.rolling and G.rolling[obj] if not w then return nil end
    for _,k in ipairs(w.list) do if k.part==part then local h=k.hub.Position return (h.X<0 and 0 or 2)+(h.Z<0 and 0 or 1) end end
end
-- how a car with flat tyres stands: pitch, roll and how much lower
function G.flatPose(flat)
    local n,p,r=0,0,0
    for k in pairs(flat) do n+=1 p+=(k%2==0) and -.013 or .013 r+=k<2 and .021 or -.021 end
    return p,r,-.05*n,n
end
function G.tyreBurst(pos)
    local a=Instance.new("Attachment") a.WorldPosition=pos a.Parent=workspace.Terrain
    local s=Instance.new("Sound") s.SoundId="rbxassetid://138198394322179" s.Volume=1.15 s.RollOffMinDistance=16 s.RollOffMaxDistance=320 s.PlaybackSpeed=.94+math.random()*.12 s.Parent=a s:Play()
    if (G.quality or 1)>=2 then
        local e=Instance.new("ParticleEmitter") e.Texture="rbxasset://textures/particles/smoke_main.dds" e.Rate=0 e.Lifetime=NumberRange.new(.3,.7) e.Speed=NumberRange.new(5,12) e.SpreadAngle=Vector2.new(70,70)
        e.Size=NumberSequence.new(.35,1.5) e.Transparency=NumberSequence.new(.55,1) e.Color=ColorSequence.new(Color3.fromRGB(150,146,140)) e.Parent=a e:Emit(7)
    end
    game:GetService("Debris"):AddItem(a,2.2)
end
-- R98: where a bullet really meets the car. The engine only knows rough hulls (a door with its mirror and window frame is one lump): marks
-- hung in the air beside the doors of players' cars, and their side glass could hardly be hit. Module Shells has the measured outer shape.
-- p,d: a point of the line and its way in the car's own frame; answers the point on the skin and the way out of it, or nil.
local shells,opened=nil,{}
local ABC={} do local s="ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/" for i=1,64 do ABC[s:byte(i)]=i-1 end end
local function shellOf(kit)
    if opened[kit]~=nil then return opened[kit] end
    if not shells then local m=script.Parent:FindFirstChild("Shells") shells=m and require(m) or {} end
    local s=shells[kit] if not s then opened[kit]=false return false end
    local t=table.create(#s) for i=1,#s do t[i]=ABC[s:byte(i)] or 0 end
    opened[kit]=t return t
end
function G.trueHit(kit,meta,p,d)
    local t=shellOf(kit) if not t or not meta or not meta.dims then return nil end
    local NY,NZ,NX=shells.NY,shells.NZ,shells.NX
    local W,H,F,B=meta.dims.width/2,meta.dims.height,meta.dims.front,meta.dims.rear
    local floor,clamp,abs=math.floor,math.clamp,math.abs
    local function side(y,z) -- half width there, 0: nothing
        local v,u=y/H*NY-.5,(z-F)/(B-F)*NZ-.5
        local i,k=clamp(floor(v+.5),0,NY-1),clamp(floor(u+.5),0,NZ-1)
        if t[i*NZ+k+1]==0 then return 0 end
        local i0,k0=clamp(floor(v),0,NY-2),clamp(floor(u),0,NZ-2) local fy,fz=clamp(v-i0,0,1),clamp(u-k0,0,1)
        local sum,w=0,0
        for a=0,1 do for b=0,1 do local q=t[(i0+a)*NZ+k0+b+1] local g=(a==0 and 1-fy or fy)*(b==0 and 1-fz or fz) if q>0 then sum+=q*g w+=g end end end
        return w>.01 and (.35+(sum/w-1)/62*.65)*W or (.35+(t[i*NZ+k+1]-1)/62*.65)*W
    end
    local base=NY*NZ
    local function face(which,x,y) -- the front (0) or rear (1) end of the body there
        local i,k=clamp(floor(abs(x)/W*NX),0,NX-1),clamp(floor(y/H*NY),0,NY-1) local q=t[base+which*NX*NY+i*NY+k+1]
        if q==0 then return nil end return which==0 and F+(q-1)/62*.6*(B-F) or B-(q-1)/62*.6*(B-F)
    end
    local function out(q) -- how far outside the skin
        if q.Y<.05 or q.Y>H then return 9 end
        local s=side(q.Y,q.Z) if s==0 then return 9 end
        local a,b=face(0,q.X,q.Y),face(1,q.X,q.Y) if not a then return 9 end
        return math.max(abs(q.X)-s,a-q.Z,q.Z-b)
    end
    if d.Magnitude<.01 then return nil end d=d.Unit
    -- into the box of the car
    local t0,t1=-60,60
    for _,e in ipairs({{p.X,d.X,-W-.3,W+.3},{p.Y,d.Y,-.2,H+.3},{p.Z,d.Z,F-.3,B+.3}}) do
        if abs(e[2])<1e-5 then if e[1]<e[3] or e[1]>e[4] then return nil end
        else local a,b=(e[3]-e[1])/e[2],(e[4]-e[1])/e[2] if a>b then a,b=b,a end t0,t1=math.max(t0,a),math.min(t1,b) end
    end
    if t0>=t1 then return nil end
    local s=t0
    while s<t1 do
        if out(p+d*s)<=0 then
            local a,b=s-.1,s for _=1,5 do local m=(a+b)/2 if out(p+d*m)<=0 then b=m else a=m end end
            local at=p+d*b local h=.2
            local n=Vector3.new(out(at+Vector3.new(h,0,0))-out(at-Vector3.new(h,0,0)),0,out(at+Vector3.new(0,0,h))-out(at-Vector3.new(0,0,h)))
            local up=(side(math.max(.1,at.Y-.25),at.Z)-side(at.Y+.25,at.Z)) if abs(n.X)>abs(n.Z) and up>0 and up<2 then n=n.Unit+Vector3.new(0,up/.5*.6,0) end
            if n.Magnitude<.01 or n.X~=n.X or n.Magnitude>15 then n=-d end
            if d.Y<-.45 and out(at+Vector3.new(0,.45,0))>0 and out(at-d*.4)>0 then n=(n.Magnitude>.01 and n.Unit*.35 or Vector3.zero)+Vector3.yAxis end -- from above: roof, bonnet, boot
            if n:Dot(d)>0 then n=-d end
            return at,n.Unit
        end
        s+=.1
    end
    return nil
end
-- the pane at a point of the skin, out of the sets of a car: set, is it still there
function G.paneAt(sets,at)
    for _,set in ipairs(sets or {}) do
        if set.kind=="pane" then
            local c=set.cf.Position local p=set.parts and set.parts.whole or set.part local s=p and p.Size
            if s and math.abs(at.Y-c.Y)<s.Y*.49 and math.abs(at.Z-c.Z)<s.Z*.5+.05 and math.abs(at.X-c.X)<s.X*.5+.4 then return set,set.cur~="gone" end
        end
    end
end
local function breakPane(obj,part,pos,state)
    if not (G.paneAway and G.paneAway(obj,part)) then part:SetAttribute("Alpha0",part.Transparency) part.Transparency=1 end
    for _,c in ipairs(part:GetChildren()) do if c.Name=="NYDImpact" then c:Destroy() end end
    local frame=obj:GetPivot()
    G.shards(frame,frame:PointToObjectSpace(pos),Vector3.yAxis,Vector3.zero,Color3.fromRGB(190,220,235),.35,true)
end
-- one hole; glass cracks first: a side window falls out after two bullets, the windscreen (two layers) holds many, armour glass never breaks
local function pierce(obj,part,pos,normal,state,harm)
    local glass=part:GetAttribute("Glass")==true
    if glass and part.Transparency>=1 then return end
    if glass then
        local kit=obj:GetAttribute("Kit") or ""
        local at=obj:GetPivot():PointToObjectSpace(part.Position)
        local hold=kit:sub(1,4)=="r73_" and 1e9 or (math.abs(at.X)<1.2 and 7 or 1.8)*(state.hold or 1)
        local panes=state.panes or {} state.panes=panes
        panes[part]=(panes[part] or 0)+harm
        if panes[part]>=hold then breakPane(obj,part,pos,state) return true end
    elseif part.Transparency>=.95 then return end
    local marks=state.marks or {} state.marks=marks
    if #marks>=((G.quality or 1)<=1 and 8 or 22) then local old=table.remove(marks,1) if old.Parent then old:Destroy() end end
    marks[#marks+1]=G.scar(part,pos,normal,glass,glass and 1 or harm>1.4 and 1.25 or 1)
end
-- Returns: burnt out?, what was hit ("tyre","glass","body"), and where the bullet came out again, if it did.
function G.carShot(obj,part,pos,state,harm,dir,normal)
    if not obj or state.burnt then return false end
    harm=harm or 1
    local corner=G.tyreOf(obj,part)
    if corner then
        state.hp=(state.hp or 16)-harm*.2
        local flat=state.flat or {} state.flat=flat
        if not flat[corner] then flat[corner]=true state.flatAt=os.clock() G.tyreBurst(pos) end
        return false,"tyre"
    end
    -- R98: from the rough hull to the measured skin: the true place, and the pane if there is one
    local rec,kit=G.trafficSkins and G.trafficSkins[obj],obj:GetAttribute("Kit")
    local function precise(at,way,was)
        if not rec or not kit or not way then return end
        local f=obj:GetPivot() local q,n=G.trueHit(kit,rec.meta,f:PointToObjectSpace(at),f:VectorToObjectSpace(way)) if not q then return end
        local set,there=G.paneAt(rec.sets,q) if set and not there then return nil,nil,nil,true end
        if rec.field and G.fieldAt then q+=G.fieldAt(rec.meta,rec.field,q) end
        local p=set and set.parts[set.cur] or was if not set and p:GetAttribute("Glass") then for _,o in ipairs(obj:GetChildren()) do if o:IsA("MeshPart") and o:GetAttribute("Panel")==nil and not o:GetAttribute("Glass") and o.CastShadow then p=o break end end end
        return f*q,f:VectorToWorldSpace(n),p
    end
    local hole=false
    do local a,b,q,through=precise(pos,dir,part) if through then hole=true elseif a then pos,normal,part=a,b,q end end
    local glass=not hole and part:GetAttribute("Glass")==true and part.Transparency<1
    state.hp=(state.hp or 16)-harm*(glass and .4 or 1)
    local out
    if dir and part:IsA("BasePart") then
        if not hole then pierce(obj,part,pos,normal or -dir,state,harm) end
        -- through the cabin and out on the other side: nearly always through glass, through sheet metal only with a rifle
        if math.random()<((glass or hole) and .92 or math.clamp((harm-.75)*.7,0,.8)) then
            local rp=RaycastParams.new() rp.FilterType=Enum.RaycastFilterType.Include rp.FilterDescendantsInstances={obj}
            local far=workspace:Raycast(pos+dir*21,-dir*19.6,rp)
            if far and (far.Position-pos).Magnitude>2.4 and not G.tyreOf(obj,far.Instance) then
                local a,b,q,through=precise(far.Position,-dir,far.Instance)
                if not through then pierce(obj,q or far.Instance,a or far.Position,b or far.Normal,state,harm) end out=a or far.Position
            end
        end
    end
    if state.hp<=8 and not state.leaks and obj.PrimaryPart then
        state.leaks=true
        G.leak(obj:GetPivot(),2.2,"oil")
        local at=Instance.new("Attachment") at.Name="WreckSmoke" at.Position=Vector3.new(0,2.6,-6) at.Parent=obj.PrimaryPart
        local e=emitter(at,"Smoke") e.Rate=(G.quality or 1)>=2 and 9 or 4
    end
    if state.hp<=0 then
        state.burnt=true G.explodeCar(obj)
        if G.wave then task.delay(.3,G.wave,obj:GetPivot().Position+Vector3.new(0,2,0),9,15,true,1) end
        return true,"body",out
    end
    return false,glass and "glass" or "body",out
end
-- R98: the car of another player shows what the server knows about its health: smoke, then fire; whole again after a repair
function G.sickCar(obj,health)
    local root=obj.PrimaryPart if not root then return end
    local at=root:FindFirstChild("Sick")
    if health>=48 then if at then at:Destroy() end return end
    if not at then
        at=Instance.new("Attachment") at.Name="Sick" at.Position=Vector3.new(0,2.7,-5.6) at.Parent=root
        emitter(at,"Smoke").Name="Smoke" emitter(at,"Fire").Name="Fire"
    end
    local k=(G.quality or 1)>=2 and 1 or .5
    at.Smoke.Rate=(health<24 and 24 or 11)*k at.Fire.Rate=health<24 and 18*k or 0
end
-- Pooled traffic bodies come back whole.
function G.mendTraffic(obj)
    if G.boom then G.boom.tossed[obj]=nil end
    if obj:GetAttribute("BlastGround") then obj:SetAttribute("BlastGround",nil) end
    for _,p in ipairs(obj:GetDescendants()) do
        if p.Name=="NYDImpact" then p:Destroy()
        elseif p:IsA("BasePart") then
            if p:GetAttribute("Torn") then
                p.Transparency=p:GetAttribute("PanelAlpha") or 0
                local query=p:GetAttribute("PanelQuery")
                local solid=p:GetAttribute("PanelSolid")
                if query~=nil then p.CanQuery=query end
                if solid~=nil then p.CanCollide=solid end
                for _,key in ipairs({"PanelAlpha","PanelSolid","PanelQuery","Torn"}) do p:SetAttribute(key,nil) end
            end
            local a0=p:GetAttribute("Alpha0") if a0~=nil then p.Transparency=a0 p:SetAttribute("Alpha0",nil) end
            local c0=p:GetAttribute("Paint0") if c0~=nil then p.Color=c0 p:SetAttribute("Paint0",nil) end
        end
    end
    local burn=obj.PrimaryPart and obj.PrimaryPart:FindFirstChild("WreckSmoke")
    if burn then burn:Destroy() end
local rec=G.trafficSkins and G.trafficSkins[obj]
if rec and rec.on~=nil and G.trafficLamps then G.trafficLamps(obj,rec.on,rec.brake)end
end
-- Engine bay effects: smoke grows with front damage, fire takes over near wreck level.
function G.engineBay(rig,front)
    local at=Instance.new("Attachment")
    at.Name="EngineBay"
    at.Position=Vector3.new(0,2.6,front+3.2)
    at.Parent=rig.body.PrimaryPart
    local bay={smoke=emitter(at,"Smoke"),fire=emitter(at,"Fire"),light=Instance.new("PointLight")}
    bay.light.Color=Color3.fromRGB(255,130,40) bay.light.Range=14 bay.light.Brightness=0 bay.light.Parent=at
    return bay
end
function G.bayUpdate(bay,v)
    if not bay then return end
    local f=math.max(v.front or 0,(v.rear or 0)*.4)
    local q=G.quality or 3
    bay.smoke.Rate=f>.32 and (f-.32)*40*(q>=2 and 1 or .4) or 0
    bay.smoke.Color=f>.6 and ColorSequence.new(Color3.fromRGB(90,90,92),Color3.fromRGB(25,25,27)) or ColorSequence.new(Color3.fromRGB(205,205,205),Color3.fromRGB(80,80,82))
    local burning=f>.82
    bay.fire.Rate=burning and 26 or 0
    bay.light.Brightness=burning and (2+math.random()*1.5) or 0
end
-- A spreading puddle under a broken engine once the car stops.
function G.leak(frame,front,kind)
    if not workspace or G.effects==false then return end
    local p=Instance.new("Part")
    p.Name="Leak" p.Shape=Enum.PartType.Cylinder p.Anchored=true p.CanCollide=false p.CanQuery=false p.CanTouch=false p.CastShadow=false
    p.Material=Enum.Material.Glass p.Reflectance=.25 p.Transparency=.25
    p.Color=kind=="coolant" and Color3.fromRGB(38,74,56) or Color3.fromRGB(14,12,10)
    local at=frame*CFrame.new(math.random()-.5,0,front+3.4)
    local ground=G.debrisSurface and G.debrisSurface(at.X,at.Z) or frame.Position.Y
    p.CFrame=CFrame.new(at.X,ground+.035,at.Z)*CFrame.Angles(0,0,math.pi/2)
    p.Size=Vector3.new(.02,.4,.4)
    p.Parent=debrisFolder()
    task.spawn(function()
        for i=1,40 do
            if not p.Parent then return end
            local r=.4+i*.12
            p.Size=Vector3.new(.02,r,r*1.15)
            task.wait(.08)
        end
    end)
    if Debris then Debris:AddItem(p,45) end
end
-- One flat skeleton per car: Bones named like the mesh joints, at their rest positions in car space.
-- Skinned MeshParts in the same Model bind to them by name; moving a Bone bends the shell around it.
local function skeleton(model,grid,scale)
    local root=Instance.new("Part")
    root.Name="Skeleton" root.Size=Vector3.new(.1,.1,.1) root.Transparency=1
    root.Anchored=true root.CanCollide=false root.CanTouch=false root.CanQuery=false root.CastShadow=false
    root.CFrame=model.PrimaryPart.CFrame
    local bones={}
    for ix,x in ipairs(grid.x) do for iy,y in ipairs(grid.y) do for iz,z in ipairs(grid.z) do
        local b=Instance.new("Bone")
        b.Name=string.format("J%02d%02d%02d",ix-1,iy-1,iz-1)
        local rest=Vector3.new(x,y,z)*scale
        b.CFrame=CFrame.new(rest)
        b.Visible=false
        b.Parent=root
        bones[#bones+1]={bone=b,rest=rest}
    end end end
    root.Parent=model
    return bones,root
end
local function stripBones(p)
    for _,d in ipairs(p:GetDescendants()) do if d:IsA("Bone") then d:Destroy() end end
end
G.buildSkeleton=skeleton
-- Continuous crush field for imported bodies (same shape as Dynamics.shape, but the left/right switch is smoothed
-- so adjacent body chunks bend together instead of tearing at the centre line).
function G.dent(v,x,y,z)
    local d=v.damage
    local sin,cos,abs,clamp=math.sin,math.cos,math.abs,math.clamp
    local blend=clamp(.5+x*.154,0,1)
    local forward=z<0
    local i=forward and 1 or 5
    local force=d[i]*(1-blend)+d[i+1]*blend
    local side=clamp(x/1.1,-1,1)
    local sign=forward and 1 or -1
    local t=clamp((abs(z)-2.34)/5.96,0,1.15)
    local middle=(d[3]*(1-blend)+d[4]*blend)*clamp(1-(z/5.86)^2,0,1)*clamp((abs(x)-.54)/2.37,0,1)
    local dent=force*t
    local ripple=sin(abs(z)*4.28+1.93*x+.8*y)
    local crease=sin(t*math.pi)*clamp((y-1.11)/1.4,0,1)
    local dz=sign*force*(t*t*2.35+t*.83+.26*ripple*sin(t*3.1))
    local dy=force*(crease*(.82+.59*force)+.29*t*(ripple-.35))+.18*middle*sin(z*3+y*2)
    local dx=(d[i]-d[i+1])*t*.55+side*dent*(ripple*.184+.15)
    dx=dx-side*middle*(1.17+.28*cos(z*2)+.18*sin(y*5))
    return x+dx,math.max(.105,y+dy*.82),z+dz
end
local function editable(p)
    if not p:IsA("MeshPart") then return nil end
    if (G.quality or 3)<3 or G.editFailed then return nil end
    local ok,result=pcall(function()
        local assets=game:GetService("AssetService")
        local em=assets:CreateEditableMeshAsync(Content.fromUri(p.MeshId))
        local part=assets:CreateMeshPartAsync(Content.fromObject(em))
        return {em=em,part=part}
    end)
    if not ok then G.editFailed=true warn("NYD dents use rigid fallback:",result) return nil end
    return result
end
function G.importSkin(rig,s,color,kit)
    if kit.v3 then return G.importSkin3(rig,s,color,kit) end
    local origin=rig.body.PrimaryPart.CFrame
    local skin={alive=true,fields={},broken={},glass={},inside=false,status=s.utility and "KIT" or "MESH",model=s.series.." / "..kit.name,
        loaded=0,total=#kit.body,pbr=0,hi=0,lod=G.quality<=2 and 1 or 0}
    skin.parts={}
    rig.kitParts={}
    for _,e in ipairs(kit.body) do
        local p=e.part:Clone()
        stripBones(p)
        dress(p,e,color)
        p.CFrame=origin*e.cf
        p.Parent=rig.body
        if e.cat=="G" then table.insert(skin.glass,p) end
        if e.cat=="R" then table.insert(rig.brakes,p) end
        table.insert(skin.parts,{part=p,e=e,cf=e.cf,size=e.size})
        rig.kitParts[p]=true
        skin.loaded=skin.loaded+1
    end
    skin.hi=skin.loaded
    skin.paint=color
    skin.torn={}
    skin.front=-8
    for _,e in ipairs(kit.body) do
        local z=e.cf.Position.Z-e.size.Z*.5
        if z<skin.front then skin.front=z end
    end
    if kit.grid then
        local hasPanels=false
        for _,k in ipairs(skin.parts) do if k.e.panel then hasPanels=true end end
        if hasPanels and workspace then skin.bay=G.engineBay(rig,skin.front) end
    end
    if kit.grid then
        local root
        skin.bones,root=skeleton(rig.body,kit.grid,1)
        rig.kitParts[root]=true
        skin.status="SKIN "..#skin.bones
    end
    function skin:camera(inside)
        self.inside=inside
        for _,g in ipairs(self.glass) do if g.Parent then g.LocalTransparencyModifier=inside and 1 or 0 end end
    end
    -- Crash: bend every vertex through the continuous field where EditableMesh is available,
    -- otherwise slide whole chunks (no rotation, so neighbours stay closer together).
    function skin:apply(v,D)
        self.struck=true
        if self.bones then
            -- Bend the lattice: every joint follows the continuous crush field, the skin follows the joints.
            local moved=0
            for _,b in ipairs(self.bones) do
                local r=b.rest
                local x,y,z=G.dent(v,r.X,r.Y,r.Z)
                local d=Vector3.new(x,y,z)-r
                if d.Magnitude>2.2 then d=d.Unit*2.2 end
                b.bone.Transform=CFrame.new(d)
                if d.Magnitude>.02 then moved=moved+1 end
            end
            local cracks={v.front,v.damage[3],v.damage[4],v.rear}
            local frame=rig.body.PrimaryPart.CFrame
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
                        -- Panels ride the lattice (dent at their centre, a little twist), then tear off past their limit.
                        local x,y,z=G.dent(v,c.X,c.Y,c.Z)
                        local d=Vector3.new(x,y,z)-c
                        if d.Magnitude>1.8 then d=d.Unit*1.8 end
                        local rule=TEAR[k.e.panel]
                        local level=rule and channel(v,rule[1]) or 0
                        if rule and level>rule[2] then
                            k.gone=true
                            local out=(frame:VectorToWorldSpace(Vector3.new(c.X,0,c.Z))).Unit
                            local lift=k.e.panel=="HD" and Vector3.new(0,18,0) or Vector3.new(0,7,0)
                            p.CFrame=frame*CFrame.new(d)*k.cf
                            panelChunks(p,frame,velocity*.6,out*(10+power*22)+lift,20)
                            G.shards(frame,c,Vector3.new(c.X>0 and 1 or c.X<0 and -1 or 0,.3,c.Z<0 and -1 or 1),velocity,self.paint,power,false)
                            table.insert(self.torn,k.e.panel)
                        else
                            local twist=CFrame.Angles(d.Y*.06,d.X*.05,d.Z*.04)
                            p.CFrame=frame*CFrame.new(d)*k.cf*twist
                        end
                    end
                end
            end
            -- Debris burst at the point of contact.
            if v.hit and self.burst~=v.serial then
                self.burst=v.serial
                local h=v.hit
                do
                    local at=h.side and Vector3.new((h.x or 0)<0 and -3.2 or 3.2,2,0) or Vector3.new((h.x or 0)*2.5,1.8,(h.f or 1)>0 and self.front+.5 or -self.front-.5)
                    local normal=h.side and Vector3.new(at.X>0 and 1 or -1,.35,0) or Vector3.new(0,.35,at.Z<0 and -1 or 1)
                    G.shards(frame,at,normal,velocity,self.paint,power,shattered)
                end
            end
            return moved
        end
        local frame=rig.body.PrimaryPart.CFrame
        local cracks={v.front,v.damage[3],v.damage[4],v.rear}
        local moved=0
        local work={}
        for _,k in ipairs(self.parts) do
            local p=k.part
            if p.Parent then
                local c=k.cf.Position
                local to=Vector3.new(G.dent(v,c.X,c.Y,c.Z))
                local shift=to-c
                if k.e.cat=="G" then
                    local zone=c.Z<-2 and 1 or c.Z>3 and 4 or (c.X<0 and 2 or 3)
                    if cracks[zone]>(zone==1 and .7 or .5) then p.Transparency=1 p.CanQuery=false k.broken=true end
                end
                if shift.Magnitude>.02 or k.edit then
                    if shift.Magnitude>.02 then moved=moved+1 end
                    if not k.edit then
                        -- Immediate response on the impact frame; vertex bending refines it a moment later.
                        local m=shift.Magnitude
                        local s=m>1.6 and shift*(1.6/m) or shift
                        p.CFrame=frame*CFrame.new(s)*k.cf
                    end
                    table.insert(work,{k=k,shift=shift})
                end
            end
        end
        local serial=v.serial
        task.spawn(function()
            for _,w in ipairs(work) do
                if not self.alive or v.serial~=serial then return end
                local k=w.k
                if not k.edit and not k.rigid then
                    local made=editable(k.part)
                    if made then
                        local np=made.part
                        np.Name=k.part.Name np.Color=k.part.Color np.Material=k.part.Material
                        np.Transparency=k.part.Transparency np.Reflectance=k.part.Reflectance
                        np.Anchored=true np.CanCollide=false np.CanTouch=false np.CanQuery=false
                        np.Size=k.size np.CFrame=rig.body.PrimaryPart.CFrame*k.cf np.Parent=k.part.Parent
                        rig.kitParts[np]=true
                        for i,b in ipairs(rig.brakes) do if b==k.part then rig.brakes[i]=np end end
                        for i,g2 in ipairs(self.glass) do if g2==k.part then self.glass[i]=np end end
                        k.part:Destroy() k.part=np
                        local em=made.em
                        local ids=em:GetVertices()
                        local lo,hi=Vector3.new(1e9,1e9,1e9),Vector3.new(-1e9,-1e9,-1e9)
                        local rest={}
                        for i,id in ipairs(ids) do local q=em:GetPosition(id) rest[i]=q lo=lo:Min(q) hi=hi:Max(q) end
                        local span=hi-lo
                        k.edit={em=em,ids=ids,rest=rest,center=(lo+hi)/2,
                            scale=Vector3.new(k.size.X/math.max(span.X,1e-3),k.size.Y/math.max(span.Y,1e-3),k.size.Z/math.max(span.Z,1e-3))}
                    else
                        k.rigid=true
                    end
                end
                if k.edit then
                    local ed=k.edit
                    local inv=k.cf:Inverse()
                    for i,id in ipairs(ed.ids) do
                        local q=k.cf*((ed.rest[i]-ed.center)*ed.scale)
                        local x,y,z=G.dent(v,q.X,q.Y,q.Z)
                        local back=inv*Vector3.new(x,y,z)
                        ed.em:SetPosition(id,back/ed.scale+ed.center)
                        if i%600==0 then task.wait() end
                    end
                end
            end
        end)
        return moved
    end
    function skin:release() self.alive=false end
    function skin:polish() self.lod=G.quality<=2 and 1 or 0 end
    return skin
end
-- R55b: the wheels of every car in the street (traffic, police, rivals, other players) roll by the way the car really moved,
-- and the front ones turn into the bend. Nothing has to tell it the speed: it compares the body's place with the frame before.
local rolling=setmetatable({},{__mode="k"}) G.rolling=rolling
function G.wheelsOf(m,parts,calipers)
    local hubs={}
    for _,q in ipairs(parts) do local h=hubs[q.corner] if not h or q.size.Magnitude>h.size.Magnitude then hubs[q.corner]=q end end
    local list={}
    local front,rear=0,0
    for _,q in ipairs(parts) do
        local h=hubs[q.corner]
        local at=CFrame.new(h.cf.Position)
        list[#list+1]={part=q.part,hub=at,rel=at:Inverse()*q.cf,front=q.corner:sub(1,1)=="F"}
        if q==h then if q.corner:sub(1,1)=="F" then front=at.Position.Z else rear=at.Position.Z end end
        q.rad=(h.size.X+h.size.Y+h.size.Z-math.max(h.size.X,h.size.Y,h.size.Z)-math.min(h.size.X,h.size.Y,h.size.Z))/2 -- the middle measure: a tyre is as high as it is long
    end
    -- Calipers ride the same upright as their disc, but never rotate with that disc.
    for _,q in ipairs(calipers or {}) do
        local h=hubs[q.corner]
        if h then
            local at=CFrame.new(h.cf.Position)
            list[#list+1]={part=q.part,hub=at,rel=at:Inverse()*q.cf,front=q.corner:sub(1,1)=="F",fixed=true}
        end
    end
    if #list>0 then rolling[m]={list=list,rad=math.max(parts[1].rad,.6),base=math.max(math.abs(rear-front),4),spin=0,steer=0} end
end
-- R73: the two trucks of one mesh per role (tools/trucks): the cash truck and the tactical truck of the police
local TRUCK={
    Paint={nil,Enum.Material.SmoothPlastic,0,.16},Bumper={0x1B1D21,Enum.Material.Metal,0,.06},Dark={0x121315,Enum.Material.SmoothPlastic,0,0},Gun={0x1A1C1F,Enum.Material.Metal,0,.04},
    Glass={0x0E1620,Enum.Material.Glass,.2,.2},Chrome={0xB9BEC4,Enum.Material.Metal,0,.3},Lamp={0xF2F5FF,Enum.Material.SmoothPlastic,0,.1},Tail={0x8E1016,Enum.Material.SmoothPlastic,0,.1},
    Blink={0xE8862A,Enum.Material.SmoothPlastic,0,.1},Tire={0x15171A,Enum.Material.SmoothPlastic,0,0},Rim={0x9AA0A6,Enum.Material.Metal,0,.14},
}
local trucks=setmetatable({},{__mode="k"}) -- their lamps: G.trafficLamps
G.TRUCKS={cash={id="r73_cash",turn=true,meta={dims={front=-9.9,rear=12,width=8.4,height=8.9},lamps={h={3.2,3.55,-9.35},t={3.4,3.5,11.1}}},half=3.75,long=21.8,extra=5,seat=V(-1.75,5.1,-1.9),board={y=5.6,z=4.2,w=8.4,h=2.5}},swat={id="r73_swat",meta={dims={front=-9.7,rear=10.4,width=12.4,height=10.3},lamps={h={3.6,5.05,-8.8},t={4.9,3.8,10.35}}},half=4.95,long=20,extra=4,seat=V(-1.9,5.2,-2.6),board={y=5.0,z=2.6,w=8.6,h=2.6}}}
function G.truckReady(kind)
    local shelf=game:GetService("ReplicatedStorage"):FindFirstChild("NYDAssets") local src=shelf and shelf:FindFirstChild(G.TRUCKS[kind].id)
    return src~=nil and src:FindFirstChild("REF",true)~=nil and (not src:GetAttribute("Parts") or #src:GetDescendants()>=src:GetAttribute("Parts"))
end
function G.truck(kind,paint,lines) -- lines: what is written on the sides
    local T=G.TRUCKS[kind]
    local shelf=game:GetService("ReplicatedStorage"):FindFirstChild("NYDAssets")
    local src=shelf and shelf:FindFirstChild(T.id)
    local ref=src and src:FindFirstChild("REF",true)
    if not ref then return nil end
    local k=.2/ref.Size.Y
    local m=G.root(nil,"Traffic") m:SetAttribute("Kit",T.id)
    local origin=m.PrimaryPart and m.PrimaryPart.CFrame or CFrame.identity
    local made,lamps={},{}
    trucks[m]={lamps=lamps,meta=T.meta}
    for _,o in ipairs(src:GetDescendants()) do if o:IsA("MeshPart") and o~=ref then
        local role,corner=string.match(o.Name,"^(%a+)_?(%u*)$") local q=TRUCK[role] or TRUCK.Dark
        local p=o:Clone() p.Anchored=true p.CanTouch=false p.CanCollide=role=="Paint" p.CanQuery=true p.DoubleSided=true p.Size=o.Size*k
        p.Color=q[1] and G.color(q[1]) or G.color(paint) p.Material=q[2] p.Transparency=q[3] p.Reflectance=q[4] p.CastShadow=role=="Paint" or role=="Tire"
        if role=="Paint" and G.carVariants then p.MaterialVariant="NYDCarPaint" elseif role=="Tire" and G.carVariants then p.Material=Enum.Material.Plastic p.MaterialVariant="NYDRubber" end
        if role=="Glass" then p:SetAttribute("Glass",true) elseif role=="Lamp" then p:SetAttribute("Lamp","L") elseif role=="Tail" then p:SetAttribute("Lamp","R") end
        local cf=CFrame.new((o.Position-ref.Position)*k)*o.CFrame.Rotation
        if T.turn then cf=CFrame.Angles(0,math.pi,0)*cf corner=({FL="RR",FR="RL",RL="FR",RR="FL"})[corner] or corner end -- R80: this file looks backwards, the truck drove tail first
        p.CFrame=origin*cf p.Parent=m
        if p:GetAttribute("Lamp") then lamps[#lamps+1]=p end
        if corner and corner~="" then made[#made+1]={part=p,cf=cf,size=p.Size,corner=corner} end
    end end
    G.wheelsOf(m,made)
    if lines then for _,s in ipairs({-1,1}) do
        local b=T.board
        local p=Instance.new("Part") p.Name="Board" p.Anchored=true p.CanCollide=false p.CanTouch=false p.CanQuery=false p.CastShadow=false p.Transparency=1 p.Size=V(b.w,b.h,.05)
        p.CFrame=origin*CFrame.new(s*(T.half+.06),b.y,b.z)*CFrame.Angles(0,s*math.pi/2,0) p.Parent=m
        local g=Instance.new("SurfaceGui") g.Face=Enum.NormalId.Back g.SizingMode=Enum.SurfaceGuiSizingMode.PixelsPerStud g.PixelsPerStud=44 g.LightInfluence=1 g.MaxDistance=260 g.Parent=p
        for i,l in ipairs(lines) do
            local t=Instance.new("TextLabel") t.BackgroundTransparency=1 t.Position=UDim2.fromScale(0,l.y) t.Size=UDim2.fromScale(1,l.h) t.Text=l.text t.TextScaled=true t.Font=l.font or Enum.Font.GothamBlack t.TextColor3=l.color or Color3.new(1,1,1) t.Parent=g
        end
    end end
    m:SetAttribute("NYDDriverDims",V(T.half*2,8.6,T.long)) m:SetAttribute("NYDDriverWheel",T.seat) m:SetAttribute("NYDDriverRadius",.72) m:SetAttribute("NYDDriverSeatZ",T.seat.Z+1.7) m:SetAttribute("NYDDriverWheelMeasured",false)
    return m
end
-- a spare street car waits far under the city instead of leaving the world: bringing a whole model back in costs a phone a frame
local DEEP=CFrame.new(0,-380,0)
function G.shelve(m,parent)
    local w=rolling[m] if w then w.deep=true w.last=nil end
    local pr=m.PrimaryPart and m.PrimaryPart:FindFirstChild("Hijack") if pr then pr.Enabled=false end
    m:PivotTo(DEEP)
    local rec=G.trafficSkins and G.trafficSkins[m] if rec and rec.sets then G.tuck(rec.sets,m) end
    if m.Parent~=parent then m.Parent=parent end
end
function G.fetch(m,parent) local w=rolling[m] if w then w.deep=nil w.last=nil end if m.Parent~=parent then m.Parent=parent end end
-- the wheels move with their arches when the body is crushed: f(place of the hub) -> how far; nil puts them back
function G.wheelPush(m,f)
    local w=rolling[m] if not w then return end
    local frame=m:GetPivot()
    for _,q in ipairs(w.list) do
        q.home=q.home or q.hub
        q.hub=f and CFrame.new(q.home.Position+f(q.home.Position)) or q.home
        if q.part.Parent==m then
            local yaw=CFrame.Angles(0,q.front and w.steer or 0,0)
            q.part.CFrame=frame*q.hub*(q.fixed and yaw or yaw*CFrame.Angles(-w.spin,0,0))*q.rel
        end
    end
end
function G.wheelGround(m,cf) local w=rolling[m] if w and (cf or w.ground) then w.ground=cf end end
-- R58: Model:PivotTo touches every part one by one and tells everybody about it; a street of twenty cars cost more than
-- anything else in a frame. A whole car is now moved with one BulkMoveTo from a list of parts and their places in the car. The
-- list is only used while nothing in the car moves by itself (no dents, no open doors): see the callers.
local lists=setmetatable({},{__mode="k"})
local moveParts,moveTo,moveN={},{},0
function G.glideForget(m) lists[m]=nil end
-- one piece of the car takes the place of another (a lit lamp that of the dark one); a or b may be nil
function G.glideSwap(m,a,b,rel)
    local l=lists[m] if not l then return end
    if a then for i,p in ipairs(l.parts) do if p==a then
        if b then l.parts[i]=b else table.remove(l.parts,i) table.remove(l.rel,i) l.cfs=nil end
        return
    end end end
    if b and rel then l.parts[#l.parts+1]=b l.rel[#l.parts]=rel l.cfs=nil end
end
function G.glide(m,cf,now)
    local l=lists[m]
    if not l then
        l={parts={},rel={}}
        local inv=m:GetPivot():Inverse()
        for _,p in ipairs(m:GetDescendants()) do if p:IsA("BasePart") then
            local at=inv*p.CFrame
            if at.Position.Magnitude<44 then l.parts[#l.parts+1]=p l.rel[#l.parts]=at end -- the spare lamps wait below (module Dents)
        end end
        lists[m]=l
    end
    local rel=l.rel
    if now then
        local cfs=l.cfs or {} l.cfs=cfs
        for i=1,#rel do cfs[i]=cf*rel[i] end
        workspace:BulkMoveTo(l.parts,cfs,Enum.BulkMoveMode.FireCFrameChanged)
        return
    end
    -- R96: what is far away or behind the camera is set in its place every second or third frame: nobody sees it, and the street
    -- costs a phone a third less
    local e=G.lodEye
    if e then
        local dx,dz=cf.X-e.x,cf.Z-e.z local d=dx*dx+dz*dz
        local k=d>400^2 and 3 or d>240^2 and 2 or 1 if d>50^2 and dx*e.lx+dz*e.lz<-.2*math.sqrt(d) then k=3 end
        if k>1 then
            l.seed=l.seed or (math.floor(math.abs(cf.X*7+cf.Z*13))%6) if (e.n+l.seed)%k~=0 and l.at and (l.at.X-cf.X)^2+(l.at.Z-cf.Z)^2<20^2 then return end
        end
        l.at=cf.Position
    end
    local n=moveN
    for i,p in ipairs(l.parts) do n+=1 moveParts[n]=p moveTo[n]=cf*rel[i] end
    moveN=n
end
function G.glideDriver(root,cf)
if root and root.Parent then moveN+=1 moveParts[moveN]=root moveTo[moveN]=cf end
end
function G.glideDriverParts(parts,cfs,cf)
local n=moveN
for i,p in ipairs(parts)do if p.Parent then n+=1 moveParts[n]=p moveTo[n]=cf*cfs[i]end end
moveN=n
end
function G.glideAll()
    if moveN==0 then return end
    for i=#moveParts,moveN+1,-1 do moveParts[i]=nil moveTo[i]=nil end
    workspace:BulkMoveTo(moveParts,moveTo,Enum.BulkMoveMode.FireCFrameChanged)
    moveN=0
end
function G.rollWheels(x,z,dt)
    local reach=((G.quality or 2)>=3 and 260 or 150)^2
    local parts,cfs,n={},{},0
    for m,w in pairs(rolling) do
        if w.deep then
        elseif m.Parent and m.PrimaryPart then
            local cf=w.ground or m:GetPivot() -- R57: a hopping car: its body dances over the wheels
            local last=w.last
            w.last=cf
            if last then
                local d=cf.Position-last.Position
                local step=d:Dot(cf.LookVector)
                if d.Magnitude<14 and (math.abs(step)>.002 or w.ground) then
                    w.spin=(w.spin+step/w.rad)%(2*math.pi)
                    local r=last.LookVector:Cross(cf.LookVector).Y -- turned to the left: positive
                    local want=math.abs(step)>.03 and math.clamp(math.atan(r*w.base/step),-.55,.55) or w.steer
                    w.steer+=(want-w.steer)*math.min(1,dt*9)
                    if (cf.X-x)^2+(cf.Z-z)^2<reach then
                        local roll=CFrame.Angles(-w.spin,0,0)
                        local yaw=CFrame.Angles(0,w.steer,0)
                        local turn=yaw*roll
                        for _,q in ipairs(w.list) do
                            local motion=q.fixed and (q.front and yaw or CFrame.identity) or (q.front and turn or roll)
                            if q.part.Parent==m then n+=1 parts[n]=q.part cfs[n]=cf*q.hub*motion*q.rel end
                        end
                    end
                end
            end
        else w.last=nil end
    end
    if n>0 then workspace:BulkMoveTo(parts,cfs,Enum.BulkMoveMode.FireCFrameChanged) end
    return n
end
-- Under a roof there is no sky to reflect: the panes of a parked car took the colour of the lamps and looked like paper.
function G.indoorGlass(m)
    for _,p in ipairs(m:GetDescendants()) do if p:IsA("BasePart") and p:GetAttribute("Glass") and not p:GetAttribute("NYDSourceKit") then
        p.Material=Enum.Material.SmoothPlastic p.MaterialVariant="" p.Reflectance=.05 p.Color=Color3.fromRGB(10,13,17) p.Transparency=.34
    end end
end
-- Traffic body from a light kit: one static model, scaled to the traffic car footprint.
function G.trafficModel(name,paint,scale)
    -- Traffic stays on the rigid light kits: skinned traffic bodies could vanish when their bones were culled.
    local kit=G.kit(name)
    if not kit then return nil end
    local m=G.root(nil,"Traffic")
    m:SetAttribute("Kit",name)
    local color=G.color(paint)
    local function place(e)
        local p=e.part:Clone()
        dress(p,e,color)
        p.Size=e.size*scale
        p.CFrame=CFrame.new(e.cf.Position*scale)*e.cf.Rotation
        p.CastShadow=e.cat=="P" or e.cat=="K" or e.cat=="X"
        stripBones(p)
        if e.panel then p:SetAttribute("Panel",e.panel) end
        if e.cat=="G" then p:SetAttribute("Glass",true) end
        if e.cat=="L" or e.cat=="R" or e.cat=="A" then
            -- Working lamps: headlights glow white, tail lights dim red (brighter when braking, see Traffic).
            p:SetAttribute("Lamp",e.cat)
p:SetAttribute("NYDLowLampColor",G.color(e.color))
G.lamp(p,e.cat,G.lightsOn==true and e.cat~="A",false)
        end
        p.CanQuery=true -- bullets can hit traffic bodies
        p.CanCollide=e.cat~="G" -- people on foot bump into traffic instead of walking through it
        p.Parent=m
        return p
    end
    for _,e in ipairs(kit.body) do place(e) end
    local made={}
    for corner,list in pairs(kit.wheels) do for _,e in ipairs(list) do made[#made+1]={part=place(e),cf=CFrame.new(e.cf.Position*scale)*e.cf.Rotation,size=e.size*scale,corner=corner} end end
    G.wheelsOf(m,made)
    -- A driver behind the wheel (left seat): head, torso and arms reaching for the wheel.
local height=0
for _,e in ipairs(kit.body)do if e.cat=="P"or e.cat=="G"then height=math.max(height,(e.cf.Position.Y+e.size.Y*.5)*scale)end end
height=math.max(3.9,height)
m:SetAttribute("NYDDriverDims",Vector3.new(7*scale,height,16*scale))
m:SetAttribute("NYDDriverWheel",Vector3.new(-1.3,2.7,-1.7)*scale)
m:SetAttribute("NYDDriverRadius",.64*scale)
m:SetAttribute("NYDDriverSeatZ",-.03*scale)
m:SetAttribute("NYDDriverWheelMeasured",false)
    if kit.grid then G.trafficBones=G.trafficBones or setmetatable({},{__mode="k"}) G.trafficBones[m]={bones=(skeleton(m,kit.grid,scale)),scale=scale} end
    return m
end
-- One road wheel from the kit, centred on its hub so the rig can steer and spin it.
function G.kitWheel(kit,s,side,z)
    local corner=(z<0 and "F" or "R")..(side>0 and "R" or "L")
    local m=G.root(nil,z<0 and "Steer" or "Drive")
    local hub=CFrame.new(side*s.track,s.rad,z)
    for _,e in ipairs(kit.wheels[corner]) do
        local p=e.part:Clone()
        dress(p,e,Color3.new(1,1,1))
        if G.mods and G.dressMods then G.dressMods(p,e,G.mods,s.asset) end
        p.CFrame=hub:Inverse()*e.cf
        p.Parent=m
    end
    return m
end
G.V3={
 -- R63: source-measured dimensions and pivots, not rescaled substitute bodies.
 r63_sirocco_v3={grid={x={-4.0175,-2.0088,0,2.0088,4.0175},y={0,1.4289,2.8577,4.2866},z={-8.5538,-7.095,-5.6361,-4.1772,-2.7183,-1.2594,0.1995,1.6584,3.1173,4.5762,6.0351,7.494}},doors={L={x=-3.2771,z=-3.1629,z1=1.6002,y0=0.8111,y1=3.9776},R={x=3.2894,z=-3.1629,z1=1.6002,y0=0.8111,y1=3.9776}},dims={front=-8.5038,rear=7.444,width=7.935,height=4.2366,axle=4.6688,rad=1.2599,track=2.9102},lamps={h={2.2728,2.0853,-6.672},t={2.2967,2.8672,6.515}},steer={c={-1.3307,2.7007,-2.0151},n={-0.0026,0.4216,0.9068},r=0.7549},exhaust={{-2.7,1.32,7.15},{-2.3,1.32,7.15},{2.3,1.32,7.15},{2.7,1.32,7.15}},sourceAtlas=true,glazing={transparency=227/255,reflectance=.12},lampStates={QBRV01_8e0e14={kind="housing",color=0x383838,metal=true},QBRR01_b8101a={kind="emitter",color=0xf90404,metal=true},QBFL01_c4c2c2={kind="emitter",color=0xc4c2c2,metal=true},QBFL02_636d6e={kind="housing",color=0x636d6e,metal=true},QBFJ01_727a80={kind="lens",color=0x727a80,t=211/255},QBRV02_72787e={kind="lens",color=0x72787e,t=206/255}}},
 r63_velaro_v3={grid={x={-4.077,-2.0385,0,2.0385,4.077},y={0,1.4878,2.9756,4.4634},z={-8.7447,-7.2658,-5.787,-4.3081,-2.8292,-1.3503,0.1286,1.6075,3.0864,4.5653,6.0442,7.5231}},doors={L={x=-3.3322,z=-2.8368,z1=1.2447,y0=0.8353,y1=3.3082},R={x=3.3322,z=-2.8368,z1=1.2447,y0=0.8353,y1=3.3082}},dims={front=-8.6947,rear=7.4731,width=8.0541,height=4.4134,axle=4.7262,rad=1.2771,track=2.9445},lamps={h={2.5264,2.3234,-7.0528},t={2.6669,3.119,6.6041}},steer={c={-1.2244,2.8515,-1.9855},n={-0.0002,0.3558,0.9346},r=0.6795},exhaust={{-0.4,1.45,7.44},{0,1.45,7.44},{0.4,1.45,7.44}},sourceAtlas=true,glazing={transparency=.82,reflectance=.12},glazingParts={SG01_808080=true,SG04_808080=true},gaugeGlass={SG05_808080=true},lampStates={QBFJ01_e6ebf2={kind="lens",color=0x808080,t=127/255},SJ01_e6ebf2={kind="lens",color=0x707070,t=89/255},QBRV01_8e0e14={kind="lens",color=0xba0000,t=64/255},QBFL01_f2f5ff={kind="emitter",color=0xa9a9a9},QBRR01_b8101a={kind="emitter",color=0xaa1018}}},
 r64_vxr_v3={grid={x={-3.985534,-1.992766,1e-06,1.992768,3.985535},y={0.0,1.429601,2.859201,4.288802},z={-8.181308,-6.711178,-5.241048,-3.770918,-2.300788,-0.830658,0.639472,2.109602,3.579732,5.049861,6.519991,7.990121}},dims={front=-8.131308,rear=7.940121,width=7.871068,height=4.238802,axle=4.757753,rad=1.195685,track=3.054409},doors={L={x=-3.363322,z=-2.76061,z1=1.433378,y0=0.60965,y1=3.657965,y=1.961537},R={x=3.363323,z=-2.76061,z1=1.433378,y0=0.60965,y1=3.657965,y=1.961537}},steer={c={-1.378696,2.623116,-1.494884},n={-0.03291,0.260495,0.964914},r=0.631813},lamps={h={2.547903,2.143688,-6.605848},t={2.488366,2.630447,6.637893}},sourceAtlas=true,livery=8978432,glazing={transparency=0.662745,reflectance=0.12},sourceLenses=true,sourceEmitters=true,sourceCaliperStock=0x040104,sourceInserts={SK01_ffffff=true,QBFK01_ffffff=true,QBRK01_ffffff=true},doorStatic=true,exhaust={{0,1.126,7.474}}},
 maywald_v3={grid={x={-3.756,-1.869,0.018,1.904,3.791},y={0.000,2.190,4.380,6.570},z={-8.852,-7.179,-5.506,-3.834,-2.161,-0.488,1.185,2.857,4.530,6.203,7.876,9.548}},doors={L={x=-3.667,z=-3.578,z1=0.906,y0=0.811,y1=6.064},R={x=3.741,z=-3.578,z1=0.906,y0=0.811,y1=6.064}},exhaust={{-1.213,1.382,9.164},{1.213,1.382,9.164}},dims={front=-8.8,rear=9.5,width=7.43,height=6.52,axle=5.494,rad=1.474,track=2.888},lamps={h={2.58,3.34,-8.11},t={2.65,4.02,9.03}},steer={c={-1.34,3.9206,-2.26},n={0,0.4067,0.9135},r=0.69}},
 hai_v3={grid={x={-3.715,-1.857,-0.000,1.857,3.715},y={0.000,1.766,3.533,5.299},z={-8.505,-6.856,-5.207,-3.558,-1.910,-0.261,1.388,3.037,4.686,6.335,7.983,9.632}},doors={L={x=-3.342,z=-3.621,z1=0.765,y0=0.668,y1=4.883},R={x=3.341,z=-3.621,z1=0.765,y0=0.668,y1=4.883}},exhaust={{-1.235,1.293,9.28},{1.235,1.293,9.28}},dims={front=-8.32,rear=9.58,width=7.33,height=5.25,axle=5.199,rad=1.214,track=2.941},lamps={h={2.68,2.46,-7.62},t={2.22,3.06,9.20}},steer={c={-1.34,3.2887,-1.1449},n={0,0.3907,0.9205},r=0.65}},
 sonder_v3={grid={x={-3.780,-1.885,0.009,1.904,3.798},y={0.000,1.783,3.566,5.350},z={-8.894,-7.194,-5.494,-3.795,-2.095,-0.395,1.304,3.004,4.704,6.403,8.103,9.803}},doors={L={x=-3.234,z=-3.805,z1=0.752,y0=0.703,y1=4.929},R={x=3.252,z=-3.805,z1=0.752,y0=0.703,y1=4.929}},exhaust={{-1.154,1.103,9.45},{1.154,1.103,9.45}},dims={front=-8.85,rear=9.75,width=7.47,height=5.3,axle=5.468,rad=1.279,track=2.748},lamps={h={2.57,2.54,-7.92},t={2.54,2.92,9.26}},steer={c={-1.34,3.0513,-2.2413},n={0,0.4067,0.9135},r=0.69}},
 kaban_v3={grid={x={-3.778,-1.888,0.002,1.892,3.782},y={0.000,1.771,3.543,5.314},z={-8.627,-6.963,-5.300,-3.636,-1.973,-0.309,1.355,3.018,4.682,6.346,8.009,9.673}},doors={L={x=-3.198,z=-3.887,z1=0.572,y0=0.685,y1=4.892},R={x=3.202,z=-3.887,z1=0.572,y0=0.685,y1=4.892}},exhaust={{-1.145,1.418,9.32},{1.145,1.418,9.32}},dims={front=-8.58,rear=9.62,width=7.46,height=5.26,axle=5.507,rad=1.246,track=2.726},lamps={h={2.21,2.50,-7.73},t={2.36,2.75,9.43}},steer={c={-1.34,3.1878,-1.7292},n={0,0.3907,0.9205},r=0.65}},
 suprema_v3={grid={x={-3.484,-1.742,0.001,1.743,3.486},y={0.000,1.503,3.005,4.508},z={-8.024,-6.579,-5.134,-3.689,-2.244,-0.799,0.647,2.092,3.537,4.982,6.427,7.872}},doors={L={x=-3.194,z=-2.978,z1=1.762,y0=0.624,y1=4.139},R={x=3.185,z=-2.978,z1=1.762,y0=0.624,y1=4.139}},exhaust={{-1.107,0.912,7.452},{1.107,0.912,7.452}},dims={front=-7.98,rear=7.82,width=6.87,height=4.45,axle=4.454,rad=1.135,track=2.636},lamps={h={2.18,2.07,-7.15},t={1.97,2.09,7.31}},steer={c={-1.34,2.6085,-0.6032},n={0,0.3907,0.9205},r=0.65}},
 civic_v3={grid={x={-3.513,-1.736,0.040,1.816,3.593},y={0.000,1.640,3.280,4.920},z={-7.889,-6.516,-5.142,-3.769,-2.396,-1.022,0.351,1.724,3.098,4.471,5.844,7.218}},doors={L={x=-3.043,z=-3.288,z1=1.215,y0=0.607,y1=4.529},R={x=3.072,z=-3.288,z1=1.215,y0=0.607,y1=4.529}},exhaust={{-1.11,1.031,6.87},{1.11,1.031,6.87}},dims={front=-7.84,rear=7.17,width=7.01,height=4.87,axle=4.723,rad=1.104,track=2.643},lamps={h={2.24,2.13,-7.26},t={2.51,2.84,6.69}},steer={c={-1.28,2.7419,-1.6792},n={0,0.4067,0.9135},r=0.64}},
 e46_v3={grid={x={-3.160,-1.580,0.000,1.580,3.160},y={0.000,1.472,2.945,4.417},z={-7.450,-6.050,-4.650,-3.250,-1.850,-0.450,0.950,2.350,3.750,5.150,6.550,7.950}},doors={L={x=-3.053,z=-3.16,z1=1.429,y0=0.597,y1=4.064},R={x=3.053,z=-3.16,z1=1.429,y0=0.597,y1=4.064}},exhaust={{-1.112,0.76,7.6},{1.112,0.76,7.6}},dims={front=-7.4,rear=7.9,width=6.22,height=4.37,axle=4.571,rad=1.085,track=2.648},lamps={h={1.78,1.83,-6.74},t={1.95,2.42,7.53}},steer={c={-1.24,2.5248,-1.375},n={0,0.2419,0.9703},r=0.6}},
 challenger_v3={grid={x={-3.957,-1.977,0.004,1.984,3.964},y={0.000,1.784,3.568,5.352},z={-8.712,-7.076,-5.439,-3.803,-2.166,-0.530,1.106,2.743,4.379,6.016,7.652,9.288}},doors={L={x=-3.399,z=-3.501,z1=1.869,y0=0.744,y1=4.929},R={x=3.407,z=-3.501,z1=1.869,y0=0.744,y1=4.929}},exhaust={{-1.244,0.938,8.94},{1.244,0.938,8.94}},dims={front=-8.66,rear=9.24,width=7.82,height=5.3,axle=5.259,rad=1.352,track=2.962},lamps={h={2.24,2.56,-7.77},t={1.97,2.99,8.89}},steer={c={-1.38,3.2272,-1.7885},n={0,0.4067,0.9135},r=0.67}},
 porsche911_v3={grid={x={-3.576,-1.788,-0.000,1.788,3.576},y={0.000,1.542,3.084,4.626},z={-8.020,-6.547,-5.075,-3.602,-2.130,-0.657,0.816,2.288,3.761,5.233,6.706,8.178}},doors={L={x=-3.134,z=-2.783,z1=2.047,y0=0.669,y1=4.259},R={x=3.135,z=-2.783,z1=2.047,y0=0.669,y1=4.259}},exhaust={{-1.131,0.865,7.84},{1.131,0.865,7.84}},dims={front=-7.96,rear=8.14,width=7.05,height=4.58,axle=4.364,rad=1.216,track=2.692},lamps={h={2.44,2.31,-7.45},t={2.24,2.44,7.49}},steer={c={-1.24,2.6569,-1.6571},n={0,0.3256,0.9455},r=0.63}},
 gclass_v3={grid={x={-3.845,-1.922,0.001,1.924,3.847},y={0.000,2.276,4.551,6.827},z={-8.220,-6.687,-5.153,-3.619,-2.085,-0.551,0.982,2.516,4.050,5.584,7.117,8.651}},doors={L={x=-3.371,z=-2.998,z1=1.101,y0=0.806,y1=6.305},R={x=3.373,z=-2.998,z1=1.101,y0=0.806,y1=6.305}},exhaust={{-3.366,1.175,2.672,-1.5708},{3.368,1.176,2.672,1.5708}},dims={front=-8.17,rear=8.56,width=7.59,height=6.78,axle=4.902,rad=1.465,track=2.723},lamps={h={2.37,3.52,-7.14},t={2.44,2.62,7.52}},steer={c={-1.4,4.0902,-1.6701},n={0,0.4384,0.8988},r=0.665}},
 wraith_v3={grid={x={-3.696,-1.854,-0.012,1.830,3.672},y={0.000,1.874,3.747,5.621},z={-8.698,-6.998,-5.298,-3.598,-1.898,-0.198,1.502,3.202,4.902,6.602,8.302,10.002}},doors={L={x=-3.422,z=-3.695,z1=1.885,y0=0.764,y1=5.18},R={x=3.398,z=-3.695,z1=1.885,y0=0.764,y1=5.18}},exhaust={{-1.176,1.107,9.65},{1.176,1.107,9.65}},dims={front=-8.65,rear=9.95,width=7.27,height=5.57,axle=5.501,rad=1.389,track=2.799},lamps={h={2.14,2.71,-8.12},t={2.46,3.03,9.27}},steer={c={-1.4,3.5509,-1.5663},n={0,0.4226,0.9063},r=0.71}},
taxi_t3={grid={x={-3.735,0.000,3.735},y={0.000,2.830,5.659},z={-8.747,-5.697,-2.647,0.403,3.453,6.503,9.553}},doors={L={x=-3.295,z=-3.464,z1=0.995,y0=0.64,y1=5.217},R={x=3.295,z=-3.464,z1=0.995,y0=0.64,y1=5.217}},exhaust={{-1.171,1.261,9.062},{1.171,1.261,9.062}},dims={front=-8.7,rear=9.5,width=7.37,height=5.61,axle=4.976,rad=1.163,track=2.789},lamps={h={2.47,2.40,-7.85},t={2.15,2.80,8.97}},steer={c={-1.38,3.0381,-1.2135},n={0,0.4067,0.9135},r=0.68},sourceOptics={QBFJ0_4c4747=true,SJ17_4c4747=true,QBRV0_4c4747=true,SV19_4c4747=true},sourceWindows={SG16_4c4747=true,ORG0_4c4747=true,SG14_4c4747=true,SG13_4c4747=true,OLG0_4c4747=true,SG11_4c4747=true},glazing={transparency=.4338803757791304,reflectance=.12},glazingParts={SG16_4c4747=true,ORG0_4c4747=true,SG14_4c4747=true,SG13_4c4747=true,OLG0_4c4747=true,SG11_4c4747=true}},
 corolla_t3={grid={x={-3.795,-0.000,3.795},y={0.000,2.564,5.127},z={-8.139,-5.455,-2.772,-0.089,2.595,5.278,7.961}},doors={L={x=-3.555,z=-3.202,z1=0.718,y0=0.626,y1=4.724},R={x=3.555,z=-3.202,z1=0.718,y0=0.626,y1=4.724}},exhaust={{-1.103,1.161,7.61},{1.103,1.161,7.61}},dims={front=-8.09,rear=7.91,width=7.49,height=5.08,axle=4.681,rad=1.138,track=2.626},lamps={h={2.28,2.57,-7.27},t={2.28,3.01,7.40}},steer={c={-1.34,3.1222,-2.1265},n={0,0.4067,0.9135},r=0.68}},
 sprinter_t3={grid={x={-3.672,-0.000,3.672},y={0.000,3.961,7.922},z={-8.658,-5.561,-2.463,0.634,3.731,6.829,9.926}},doors={L={x=-3.014,z=-4.101,z1=1.044,y0=0.621,y1=7.319},R={x=3.014,z=-4.101,z1=1.044,y0=0.621,y1=7.319}},exhaust={{-1.082,0.878,9.104},{1.082,0.878,9.104}},dims={front=-8.61,rear=9.406,width=7.24,height=7.87,axle=5.57,rad=1.13,track=2.576},lamps={h={2.35,2.93,-8.01},t={2.81,2.42,9.05}},steer={c={-1.45,4.425,-4.2206},n={0,0.5592,0.829},r=0.76}},
 eurovan_t3={grid={x={-4.376,0.007,4.389},y={0.000,4.120,8.241},z={-8.435,-5.501,-2.568,0.365,3.299,6.232,9.165}},doors={L={x=-3.484,z=-3.799,z1=0.488,y0=0.706,y1=7.617},R={x=3.497,z=-3.799,z1=0.488,y0=0.706,y1=7.617}},exhaust={{-1.221,1.505,8.782},{1.221,1.505,8.782}},dims={front=-8.38,rear=9.12,width=8.67,height=8.19,axle=5.467,rad=1.283,track=2.907},lamps={h={2.47,3.26,-7.75},t={2.21,2.74,8.97}},steer={c={-1.55,4.7865,-5.5232},n={0,0.5592,0.829},r=0.76}},
 gourami_t3={grid={x={-3.462,0.000,3.462},y={0.000,2.422,4.843},z={-8.433,-5.416,-2.400,0.617,3.634,6.650,9.667}},doors={L={x=-3.16,z=-3.589,z1=0.821,y0=0.655,y1=4.455},R={x=3.161,z=-3.589,z1=0.821,y0=0.655,y1=4.455}},exhaust={{-1.124,1.135,9.32},{1.124,1.135,9.32}},dims={front=-8.38,rear=9.62,width=6.82,height=4.79,axle=5.137,rad=1.191,track=2.676},lamps={h={2.08,2.39,-8.16},t={2.36,2.74,9.00}},steer={c={-1.34,2.8775,-1.8324},n={0,0.3907,0.9205},r=0.65}},
 gclass_t3={grid={x={-3.844,-0.000,3.843},y={0.000,3.413,6.827},z={-8.220,-5.408,-2.597,0.215,3.027,5.839,8.651}},doors={L={x=-3.371,z=-2.998,z1=1.101,y0=0.806,y1=6.305},R={x=3.373,z=-2.998,z1=1.101,y0=0.806,y1=6.305}},exhaust={{-3.366,1.175,2.672,-1.5708},{3.368,1.176,2.672,1.5708}},dims={front=-8.17,rear=8.56,width=7.59,height=6.78,axle=4.902,rad=1.465,track=2.723},lamps={h={2.35,3.45,-7.22},t={2.44,2.63,7.52}},steer={c={-1.4,4.0904,-1.67},n={0,0.4384,0.8988},r=0.665}},
police_t3={grid={x={-3.680,0.000,3.680},y={0.000,2.813,5.626},z={-8.890,-5.840,-2.790,0.260,3.310,6.360,9.410}},doors={L={x=-3.248,z=-3.411,z1=1.048,y0=0.63,y1=5.189},R={x=3.248,z=-3.411,z1=1.048,y0=0.63,y1=5.189}},exhaust={{-1.154,1.244,8.943},{1.154,1.244,8.943}},dims={front=-8.84,rear=9.36,width=7.26,height=5.58,axle=4.901,rad=1.146,track=2.747},lamps={h={2.43,2.36,-7.75},t={2.11,2.76,8.83}},steer={c={-1.36,3.002,-1.2133},n={0,0.4067,0.9135},r=0.68},sourceOptics={QBFJ0_4c4747=true,SJ16_4c4747=true,QBRV0_4c4747=true,SV18_4c4747=true,ORX1_ffffff=true,OLX1_ffffff=true},sourceWindows={SG25_4c4747=true,ORG0_4c4747=true,SG23_4c4747=true,SG22_4c4747=true,OLG0_4c4747=true,SG20_4c4747=true},glazing={transparency=.4338803757791304,reflectance=.12},glazingParts={SG25_4c4747=true,ORG0_4c4747=true,SG23_4c4747=true,SG22_4c4747=true,OLG0_4c4747=true,SG20_4c4747=true}},
 coupe_v3={grid={x={-3.956,-1.982,-0.008,1.966,3.940},y={0.000,1.562,3.124,4.687},z={-8.280,-6.797,-5.315,-3.833,-2.351,-0.868,0.614,2.096,3.579,5.061,6.543,8.026}},doors={L={x=-3.421,z=-3.357,z1=1.503,y0=0.713,y1=4.315},R={x=3.404,z=-3.357,z1=1.503,y0=0.713,y1=4.315}},exhaust={{-1.205,0.957,7.67},{1.205,0.957,7.67}},dims={front=-8.23,rear=7.97,width=7.8,height=4.64,axle=5.042,rad=1.296,track=2.869},lamps={h={2.54,2.36,-7.30},t={1.61,3.24,7.83}},steer={c={-1.35,2.7703,-0.6505},n={0,0.3746,0.9272},r=0.64}},
 iron_v3={grid={x={-3.855,-1.926,0.002,1.931,3.859},y={0.000,1.540,3.080,4.619},z={-8.384,-6.865,-5.346,-3.828,-2.309,-0.791,0.728,2.247,3.765,5.284,6.802,8.321}},doors={L={x=-3.132,z=-3.367,z1=1.616,y0=0.642,y1=4.25},R={x=3.128,z=-3.367,z1=1.616,y0=0.642,y1=4.25}},exhaust={{-1.158,0.858,7.97},{1.158,0.858,7.97}},dims={front=-8.33,rear=8.27,width=7.6,height=4.57,axle=4.884,rad=1.167,track=2.757},lamps={h={2.12,2.09,-8.18},t={1.87,2.27,8.14}},steer={c={-1.33,2.6347,-1.2437},n={0,0.4067,0.9135},r=0.69}},
 lt80_t3={grid={x={-3.204,-0.003,3.198},y={0.000,2.345,4.691},z={-8.279,-5.396,-2.513,0.371,3.254,6.137,9.021}},doors={L={x=-2.994,z=-3.204,z1=1.01,y0=0.574,y1=4.315},R={x=2.985,z=-3.204,z1=1.01,y0=0.574,y1=4.315}},exhaust={{-1.056,1.246,8.442},{1.056,1.246,8.442}},dims={front=-8.23,rear=8.97,width=6.3,height=4.64,axle=4.56,rad=1.043,track=2.514},lamps={h={2.01,2.28,-7.53},t={2.26,2.30,8.52}},steer={c={-1.24,2.6838,-1.6932},n={0,0.4695,0.8829},r=0.73}},
 sw80_t3={grid={x={-3.206,-0.005,3.196},y={0.000,2.428,4.855},z={-8.279,-5.396,-2.513,0.371,3.254,6.137,9.021}},doors={L={x=-3.018,z=-3.205,z1=1.009,y0=0.573,y1=4.473},R={x=3.008,z=-3.205,z1=1.009,y0=0.573,y1=4.473}},exhaust={{-1.056,1.244,8.441},{1.056,1.244,8.441}},dims={front=-8.23,rear=8.97,width=6.3,height=4.81,axle=4.56,rad=1.042,track=2.514},lamps={h={2.01,2.28,-7.54},t={2.26,2.30,8.52}},steer={c={-1.24,2.6818,-1.6929},n={0,0.4695,0.8829},r=0.73}},
 urban_t3={grid={x={-3.336,-0.000,3.335},y={0.000,2.678,5.356},z={-7.479,-4.962,-2.445,0.071,2.588,5.105,7.621}},doors={L={x=-2.958,z=-3.186,z1=0.489,y0=0.626,y1=4.938},R={x=2.957,z=-3.186,z1=0.489,y0=0.626,y1=4.938}},exhaust={{-1.051,1.204,7.27},{1.051,1.204,7.27}},dims={front=-7.43,rear=7.57,width=6.57,height=5.31,axle=4.667,rad=1.139,track=2.503},lamps={h={1.83,2.73,-7.08},t={2.13,3.37,7.08}},steer={c={-1.16,3.2948,-2.4038},n={0,0.4067,0.9135},r=0.68}},
 lb85_t3={grid={x={-3.737,0.008,3.753},y={0.000,3.338,6.677},z={-8.081,-5.231,-2.381,0.469,3.319,6.169,9.019}},doors={L={x=-3.276,z=-3.442,z1=1.658,y0=0.661,y1=6.166},R={x=3.279,z=-3.442,z1=1.658,y0=0.661,y1=6.166}},exhaust={{-1.131,2.182,8.468},{1.131,2.182,8.468}},dims={front=-8.03,rear=8.97,width=7.39,height=6.63,axle=5.005,rad=1.202,track=2.692},lamps={h={2.03,2.97,-7.31},t={2.61,3.24,8.52}},steer={c={-1.24,3.8324,-2.5729},n={0,0.4695,0.8829},r=0.73}},
 cq89_t3={grid={x={-3.601,0.024,3.649},y={0.000,3.177,6.354},z={-8.357,-5.340,-2.324,0.693,3.710,6.726,9.743}},doors={L={x=-2.88,z=-3.581,z1=1.818,y0=0.657,y1=5.859},R={x=2.913,z=-3.581,z1=1.818,y0=0.657,y1=5.859}},exhaust={{-1.009,1.871,9.187},{1.009,1.871,9.187}},dims={front=-8.31,rear=9.69,width=7.15,height=6.3,axle=5.135,rad=1.195,track=2.403},lamps={h={2.10,2.87,-7.69},t={2.58,2.84,9.30}},steer={c={-1.3,3.7795,-2.2761},n={0,0.4695,0.8829},r=0.73}},
 vantor_v3={grid={x={-3.897,-1.948,0.000,1.948,3.897},y={0.000,2.114,4.229,6.343},z={-8.298,-6.724,-5.151,-3.578,-2.005,-0.432,1.141,2.715,4.288,5.861,7.434,9.007}},doors={L={x=-3.447,z=-3.435,z1=0.779,y0=0.767,y1=5.85},R={x=3.45,z=-3.435,z1=0.779,y0=0.767,y1=5.85}},exhaust={{-1.272,1.437,8.65},{1.272,1.437,8.65}},dims={front=-8.25,rear=8.95,width=7.69,height=6.29,axle=5.249,rad=1.395,track=3.029},lamps={h={2.55,3.20,-7.74},t={2.32,3.17,8.66}},steer={c={-1.42,4.0233,-1.6293},n={0,0.454,0.891},r=0.68}},
 kaveria_v3={grid={x={-3.574,-1.787,-0.000,1.787,3.574},y={0.000,1.563,3.127,4.690},z={-8.265,-6.692,-5.119,-3.546,-1.973,-0.399,1.174,2.747,4.320,5.894,7.467,9.040}},doors={L={x=-3.067,z=-3.488,z1=0.726,y0=0.642,y1=4.315},R={x=3.067,z=-3.488,z1=0.726,y0=0.642,y1=4.315}},exhaust={{-1.123,0.972,8.504},{1.123,0.972,8.504}},dims={front=-8.22,rear=8.99,width=7.05,height=4.64,axle=5.005,rad=1.167,track=2.675},lamps={h={2.35,2.26,-7.39},t={2.27,2.69,8.35}},steer={c={-1.28,2.7261,-1.6786},n={0,0.3907,0.9205},r=0.65}},
 regent_v3={grid={x={-3.825,-1.912,0.000,1.912,3.825},y={0.000,1.771,3.542,5.313},z={-8.943,-7.231,-5.519,-3.807,-2.094,-0.382,1.330,3.042,4.754,6.466,8.178,9.891}},doors={L={x=-3.316,z=-4.014,z1=0.575,y0=0.708,y1=4.892},R={x=3.316,z=-4.014,z1=0.575,y0=0.708,y1=4.892}},exhaust={{-1.205,0.989,9.54},{1.205,0.989,9.54}},dims={front=-8.89,rear=9.84,width=7.55,height=5.26,axle=5.688,rad=1.288,track=2.869},lamps={h={2.38,2.49,-8.00},t={2.41,2.87,9.30}},steer={c={-1.36,3.2954,-1.5055},n={0,0.4067,0.9135},r=0.69}},
 spectra_v3={grid={x={-4.127,-2.063,-0.000,2.063,4.127},y={0.000,1.477,2.954,4.432},z={-9.056,-7.483,-5.910,-4.338,-2.765,-1.192,0.381,1.953,3.526,5.099,6.672,8.244}},doors={L={x=-3.609,z=-3.211,z1=1.949,y0=0.724,y1=4.073},R={x=3.609,z=-3.211,z1=1.949,y0=0.724,y1=4.073}},exhaust={{-1.341,0.637,7.89},{1.341,0.637,7.89}},dims={front=-9.01,rear=8.19,width=8.15,height=4.38,axle=4.922,rad=1.316,track=3.192},lamps={h={2.07,1.91,-8.35},t={2.36,2.82,7.73}},steer={c={-1.36,2.4065,-2.8971},n={0,0.3907,0.9205},r=0.68}},
 aervelto_v3={grid={x={-3.668,-1.835,-0.001,1.832,3.666},y={0.000,1.596,3.191,4.787},z={-8.535,-6.984,-5.434,-3.883,-2.333,-0.782,0.768,2.319,3.870,5.420,6.971,8.521}},doors={L={x=-3.391,z=-3.466,z1=1.622,y0=0.695,y1=4.408},R={x=3.391,z=-3.466,z1=1.622,y0=0.695,y1=4.408}},exhaust={{-1.25,0.569,8.17},{1.25,0.569,8.17}},dims={front=-8.48,rear=8.47,width=7.23,height=4.74,axle=5.109,rad=1.264,track=2.976},lamps={h={2.37,2.17,-8.24},t={2.13,2.60,8.02}},steer={c={-1.3,2.8108,-1.4478},n={0,0.342,0.9397},r=0.64}},
 serafina_v3={grid={x={-4.032,-2.016,-0.000,2.016,4.031},y={0.000,1.500,3.000,4.500},z={-8.218,-6.754,-5.290,-3.827,-2.363,-0.899,0.565,2.029,3.493,4.957,6.421,7.885}},doors={L={x=-3.545,z=-3.351,z1=1.449,y0=0.727,y1=4.129},R={x=3.544,z=-3.351,z1=1.449,y0=0.727,y1=4.129}},exhaust={{-1.373,0.962,7.53},{1.373,0.962,7.53}},dims={front=-8.17,rear=7.83,width=7.97,height=4.44,axle=5.07,rad=1.322,track=3.269},lamps={h={2.74,2.19,-7.37},t={2.28,2.45,7.51}},steer={c={-1.1,2.5427,-2.1271},n={0,0.2924,0.9563},r=0.6}},
 valor_v3={grid={x={-3.295,-1.643,0.009,1.661,3.313},y={0.000,1.458,2.916,4.374},z={-8.023,-6.566,-5.108,-3.651,-2.193,-0.736,0.722,2.180,3.637,5.095,6.552,8.010}},doors={L={x=-3.14,z=-2.72,z1=2.05,y0=0.724,y1=4.018},R={x=3.149,z=-2.72,z1=2.05,y0=0.724,y1=4.018}},exhaust={{-1.102,1.553,7.489},{1.102,1.553,7.489}},dims={front=-7.94,rear=7.96,width=6.51,height=4.32,axle=4.432,rad=1.317,track=2.624},lamps={h={2.52,2.26,-7.12},t={2.07,2.47,7.77}},steer={c={-1.22,2.516,0.1053},n={0,0.3584,0.9336},r=0.66}},
 torvane_v3={grid={x={-3.894,-1.947,0.000,1.947,3.894},y={0.000,1.886,3.772,5.659},z={-8.827,-7.235,-5.643,-4.051,-2.459,-0.867,0.725,2.316,3.908,5.500,7.092,8.684}},doors={L={x=-3.435,z=-3.372,z1=0.891,y0=0.746,y1=5.217},R={x=3.435,z=-3.372,z1=0.891,y0=0.746,y1=5.217}},exhaust={{-1.236,1.881,8.319},{1.236,1.881,8.319}},dims={front=-8.77,rear=8.63,width=7.69,height=5.61,axle=5.136,rad=1.357,track=2.942},lamps={h={2.46,3.03,-7.88},t={2.37,3.49,8.01}},steer={c={-1.4,3.7192,-2.0345},n={0,0.4226,0.9063},r=0.65}},
 saba_v3={grid={x={-3.938,-1.969,-0.000,1.968,3.937},y={0.000,1.591,3.183,4.774},z={-8.517,-7.045,-5.572,-4.099,-2.626,-1.154,0.319,1.792,3.265,4.737,6.210,7.683}},doors={L={x=-3.749,z=-3.295,z1=1.535,y0=0.68,y1=4.39},R={x=3.748,z=-3.295,z1=1.535,y0=0.68,y1=4.39}},exhaust={{-1.178,1.454,7.33},{1.178,1.454,7.33}},dims={front=-8.47,rear=7.63,width=7.77,height=4.72,axle=4.902,rad=1.236,track=2.805},lamps={h={2.34,2.66,-7.51},t={2.50,3.44,6.91}},steer={c={-1.3,2.8037,-2.4431},n={0,0.3256,0.9455},r=0.62}},
 phoenix_v3={grid={x={-3.674,-1.835,0.004,1.843,3.683},y={0.000,1.557,3.113,4.670},z={-7.946,-6.392,-4.837,-3.283,-1.728,-0.173,1.381,2.936,4.490,6.045,7.599,9.154}},doors={L={x=-3.345,z=-3.308,z1=1.792,y0=0.616,y1=4.297},R={x=3.347,z=-3.308,z1=1.792,y0=0.616,y1=4.297}},exhaust={{-1.25,1.335,8.797},{1.25,1.335,8.797}},dims={front=-7.9,rear=9.1,width=7.26,height=4.62,axle=4.764,rad=1.12,track=2.976},lamps={h={2.50,1.86,-7.53},t={2.04,2.37,8.57}},steer={c={-1.34,2.7159,-0.7543},n={0,0.4067,0.9135},r=0.67}},
 asti_v3={grid={x={-3.450,-1.717,0.016,1.748,3.481},y={0.000,1.733,3.466,5.198},z={-7.388,-6.061,-4.733,-3.406,-2.079,-0.752,0.576,1.903,3.230,4.558,5.885,7.212}},doors={L={x=-2.969,z=-3.24,z1=0.312,y0=0.61,y1=4.79},R={x=2.982,z=-3.24,z1=0.312,y0=0.61,y1=4.79}},exhaust={{-1.136,1.042,6.86},{1.136,1.042,6.86}},dims={front=-7.34,rear=7.16,width=6.83,height=5.15,axle=4.682,rad=1.109,track=2.704},lamps={h={2.02,2.34,-7.04},t={2.51,2.53,6.89}},steer={c={-1.34,2.9241,-1.7052},n={0,0.4067,0.9135},r=0.64}},
 tozzo_v3={grid={x={-3.391,-1.695,0.001,1.696,3.392},y={0.000,1.637,3.274,4.910},z={-7.554,-6.108,-4.663,-3.217,-1.772,-0.326,1.119,2.565,4.010,5.456,6.901,8.346}},doors={L={x=-3.039,z=-3.224,z1=0.647,y0=0.597,y1=4.52},R={x=3.041,z=-3.224,z1=0.647,y0=0.597,y1=4.52}},exhaust={{-1.072,0.968,8.0},{1.072,0.968,8.0}},dims={front=-7.5,rear=8.3,width=6.68,height=4.86,axle=4.634,rad=1.085,track=2.553},lamps={h={2.20,2.09,-7.03},t={2.32,2.62,7.82}},steer={c={-1.2,2.7972,-1.5712},n={0,0.3907,0.9205},r=0.65}},
 kirir_v3={grid={x={-3.395,-1.697,0.002,1.700,3.398},y={0.000,1.641,3.282,4.923},z={-8.118,-6.636,-5.154,-3.672,-2.190,-0.709,0.773,2.255,3.737,5.219,6.701,8.182}},doors={L={x=-3.275,z=-3.144,z1=0.825,y0=0.611,y1=4.529},R={x=3.278,z=-3.144,z1=0.825,y0=0.611,y1=4.529}},exhaust={{-1.173,0.999,7.83},{1.173,0.999,7.83}},dims={front=-8.07,rear=8.13,width=6.69,height=4.87,axle=4.588,rad=1.111,track=2.793},lamps={h={1.94,2.10,-7.44},t={2.01,2.31,7.70}},steer={c={-1.2,2.9934,-1.5784},n={0,0.2419,0.9703},r=0.6}},
 rod_v3={grid={x={-3.298,-1.650,-0.001,1.647,3.296},y={0.000,1.882,3.763,5.645},z={-7.427,-6.007,-4.588,-3.169,-1.750,-0.331,1.089,2.508,3.927,5.346,6.766,8.185}},doors={L={x=-3.248,z=-3.818,z1=0.832,y0=0.619,y1=5.199},R={x=3.24,z=-3.818,z1=0.832,y0=0.619,y1=5.199}},exhaust={{-1.138,1.641,7.83},{1.138,1.641,7.83}},dims={front=-7.37,rear=8.13,width=6.49,height=5.59,axle=5.282,rad=1.126,track=2.709},lamps={h={1.35,2.54,-6.24},t={1.45,2.39,7.66}},steer={c={-0.88,3.2591,-0.4384},n={0,0.3584,0.9336},r=0.7}},
 canyon_v3={grid={x={-3.461,-1.729,0.003,1.735,3.467},y={0.000,1.756,3.511,5.267},z={-8.051,-6.496,-4.942,-3.387,-1.833,-0.278,1.276,2.831,4.385,5.940,7.494,9.049}},doors={L={x=-3.032,z=-3.539,z1=1.561,y0=0.668,y1=4.855},R={x=3.037,z=-3.539,z1=1.561,y0=0.668,y1=4.855}},exhaust={{-1.061,1.013,8.405},{1.061,1.013,8.405}},dims={front=-8.0,rear=9.0,width=6.83,height=5.22,axle=5.117,rad=1.214,track=2.526},lamps={h={2.32,2.90,-7.70},t={2.66,2.44,8.62}},steer={c={-1.34,2.9878,-2.9436},n={0,0.4695,0.8829},r=0.73}},
 zhiga_v3={grid={x={-3.502,-1.743,0.017,1.776,3.536},y={0.000,1.800,3.600,5.400},z={-7.114,-5.659,-4.205,-2.751,-1.296,0.158,1.613,3.067,4.522,5.976,7.430,8.885}},doors={L={x=-3.138,z=-3.306,z1=0.59,y0=0.587,y1=4.976},R={x=3.162,z=-3.306,z1=0.59,y0=0.587,y1=4.976}},exhaust={{-1.131,1.115,8.525},{1.131,1.115,8.525}},dims={front=-7.06,rear=8.84,width=6.94,height=5.35,axle=4.693,rad=1.067,track=2.692},lamps={h={1.86,2.39,-6.74},t={2.05,2.48,8.75}},steer={c={-1.34,2.9738,-2.415},n={0,0.4067,0.9135},r=0.75}},
 alamo_t3={grid={x={-3.327,-0.000,3.327},y={0.000,2.398,4.796},z={-8.339,-5.389,-2.439,0.511,3.461,6.411,9.361}},doors={L={x=-3.021,z=-3.596,z1=1.684,y0=0.603,y1=4.418},R={x=3.021,z=-3.596,z1=1.684,y0=0.603,y1=4.418}},exhaust={{-1.112,1.304,8.931},{1.112,1.304,8.931}},dims={front=-8.29,rear=9.31,width=6.55,height=4.75,axle=5.021,rad=1.096,track=2.648},lamps={h={2.20,2.36,-7.51},t={1.63,1.39,9.09}},steer={c={-1.34,2.8065,-1.8871},n={0,0.4695,0.8829},r=0.73}},
 carter_t3={grid={x={-3.650,0.000,3.650},y={0.000,2.474,4.948},z={-8.730,-5.830,-2.930,-0.030,2.870,5.770,8.670}},doors={L={x=-3.226,z=-3.339,z1=0.9,y0=0.632,y1=4.557},R={x=3.226,z=-3.339,z1=0.9,y0=0.632,y1=4.557}},exhaust={{-1.124,1.279,8.32},{1.124,1.279,8.32}},dims={front=-8.68,rear=8.62,width=7.2,height=4.9,axle=4.834,rad=1.15,track=2.676},lamps={h={2.34,2.21,-7.96},t={2.05,2.66,8.22}},steer={c={-1.34,2.8868,-1.9343},n={0,0.3907,0.9205},r=0.68}},
 illinois_t3={grid={x={-3.637,0.000,3.638},y={0.000,2.469,4.937},z={-8.589,-5.622,-2.655,0.311,3.278,6.245,9.211}},doors={L={x=-3.158,z=-3.458,z1=0.878,y0=0.607,y1=4.548},R={x=3.158,z=-3.458,z1=0.878,y0=0.607,y1=4.548}},exhaust={{-1.114,1.294,8.86},{1.114,1.294,8.86}},dims={front=-8.54,rear=9.16,width=7.17,height=4.89,axle=4.892,rad=1.103,track=2.653},lamps={h={2.19,2.26,-7.86},t={2.40,2.33,8.75}},steer={c={-1.34,2.8223,-1.4183},n={0,0.4695,0.8829},r=0.73}},
 murphy_t3={grid={x={-3.562,-0.000,3.562},y={0.000,2.401,4.802},z={-8.404,-5.537,-2.670,0.196,3.063,5.930,8.796}},doors={L={x=-3.043,z=-3.384,z1=0.805,y0=0.586,y1=4.418},R={x=3.042,z=-3.384,z1=0.805,y0=0.586,y1=4.418}},exhaust={{-1.089,1.155,8.45},{1.089,1.155,8.45}},dims={front=-8.35,rear=8.75,width=7.02,height=4.75,axle=4.77,rad=1.066,track=2.592},lamps={h={1.96,2.19,-7.64},t={2.18,2.45,8.21}},steer={c={-1.34,2.8826,-1.6231},n={0,0.4695,0.8829},r=0.73}},
 kiri_t3={grid={x={-3.235,-0.001,3.233},y={0.000,2.527,5.054},z={-7.970,-5.270,-2.570,0.130,2.830,5.530,8.230}},doors={L={x=-2.98,z=-3.216,z1=0.729,y0=0.578,y1=4.65},R={x=2.98,z=-3.216,z1=0.729,y0=0.578,y1=4.65}},exhaust={{-1.072,1.042,7.88},{1.072,1.042,7.88}},dims={front=-7.92,rear=8.18,width=6.37,height=5.0,axle=4.582,rad=1.051,track=2.553},lamps={h={1.92,2.22,-7.42},t={2.01,2.44,7.68}},steer={c={-1.2,3.091,-1.5548},n={0,0.4067,0.9135},r=0.73}},
 sialia_t3={grid={x={-2.856,0.001,2.858},y={0.000,2.536,5.071},z={-7.083,-4.550,-2.017,0.517,3.050,5.583,8.117}},doors={L={x=-2.627,z=-3.096,z1=0.603,y0=0.549,y1=4.669},R={x=2.628,z=-3.096,z1=0.603,y0=0.549,y1=4.669}},exhaust={{-0.934,1.215,7.77},{0.934,1.215,7.77}},dims={front=-7.03,rear=8.07,width=5.61,height=5.02,axle=4.395,rad=0.999,track=2.224},lamps={h={1.58,2.28,-6.63},t={2.25,2.39,7.90}},steer={c={-1.08,2.7861,-1.8191},n={0,0.4695,0.8829},r=0.73}},
 trinity_t3={grid={x={-3.446,0.006,3.458},y={0.000,2.383,4.766},z={-7.626,-4.960,-2.293,0.374,3.040,5.707,8.374}},doors={L={x=-2.914,z=-3.327,z1=0.569,y0=0.598,y1=4.39},R={x=2.926,z=-3.327,z1=0.569,y0=0.598,y1=4.39}},exhaust={{-1.068,1.021,8.02},{1.068,1.021,8.02}},dims={front=-7.58,rear=8.32,width=6.8,height=4.72,axle=4.74,rad=1.087,track=2.543},lamps={h={2.29,2.04,-6.92},t={2.05,2.98,7.69}},steer={c={-1.24,2.7358,-1.4791},n={0,0.3907,0.9205},r=0.65}},
 negot_t3={grid={x={-3.404,0.005,3.414},y={0.000,2.521,5.043},z={-8.563,-5.596,-2.629,0.337,3.304,6.271,9.237}},doors={L={x=-3.168,z=-3.307,z1=1.03,y0=0.609,y1=4.641},R={x=3.171,z=-3.307,z1=1.03,y0=0.609,y1=4.641}},exhaust={{-1.128,1.816,8.573},{1.128,1.816,8.573}},dims={front=-8.51,rear=9.19,width=6.72,height=4.99,axle=4.747,rad=1.108,track=2.686},lamps={h={2.00,2.32,-7.63},t={2.00,2.23,8.43}},steer={c={-1.34,2.8909,-1.5356},n={0,0.4695,0.8829},r=0.73}},
 chapman_t3={grid={x={-3.327,-0.001,3.325},y={0.000,2.225,4.451},z={-9.021,-5.971,-2.921,0.129,3.179,6.229,9.279}},doors={L={x=-3.047,z=-3.493,z1=0.966,y0=0.579,y1=4.092},R={x=3.046,z=-3.493,z1=0.966,y0=0.579,y1=4.092}},exhaust={{-1.06,1.733,8.692},{1.06,1.733,8.692}},dims={front=-8.97,rear=9.23,width=6.55,height=4.4,axle=4.861,rad=1.052,track=2.525},lamps={h={2.11,2.09,-7.36},t={1.77,1.86,8.84}},steer={c={-1.28,2.514,-2.0087},n={0,0.4695,0.8829},r=0.73}},
 ace_t3={grid={x={-3.565,0.001,3.566},y={0.000,2.808,5.615},z={-7.836,-5.353,-2.869,-0.386,2.097,4.581,7.064}},doors={L={x=-3.323,z=-3.14,z1=0.486,y0=0.63,y1=5.18},R={x=3.325,z=-3.14,z1=0.486,y0=0.63,y1=5.18}},exhaust={{-1.139,1.127,6.71},{1.139,1.127,6.71}},dims={front=-7.79,rear=7.01,width=7.03,height=5.57,axle=4.63,rad=1.146,track=2.711},lamps={h={2.04,2.65,-7.38},t={2.20,3.14,6.45}},steer={c={-1.22,3.5864,-2.2381},n={0,0.4067,0.9135},r=0.68}},
 taxi90_t3={grid={x={-3.625,-0.000,3.625},y={0.000,2.635,5.270},z={-8.720,-5.737,-2.753,0.230,3.213,6.197,9.180}},doors={L={x=-3.147,z=-3.458,z1=0.903,y0=0.6,y1=4.855},R={x=3.147,z=-3.458,z1=0.903,y0=0.6,y1=4.855}},exhaust={{-1.107,1.297,8.83},{1.107,1.297,8.83}},dims={front=-8.67,rear=9.13,width=7.15,height=5.22,axle=4.875,rad=1.09,track=2.635},lamps={h={2.19,2.24,-7.84},t={2.39,2.31,8.72}},steer={c={-1.34,2.8019,-1.4129},n={0,0.4067,0.9135},r=0.68}},
 police97_t3={grid={x={-3.595,-0.000,3.595},y={0.000,2.705,5.410},z={-8.521,-5.621,-2.721,0.179,3.079,5.979,8.879}},doors={L={x=-3.072,z=-3.431,z1=0.807,y0=0.586,y1=4.985},R={x=3.072,z=-3.431,z1=0.807,y0=0.586,y1=4.985}},exhaust={{-1.103,1.153,8.53},{1.103,1.153,8.53}},dims={front=-8.47,rear=8.83,width=7.09,height=5.36,axle=4.816,rad=1.065,track=2.626},lamps={h={1.89,2.50,-7.74},t={2.21,2.46,8.27}},steer={c={-1.34,2.9204,-1.6298},n={0,0.3907,0.9205},r=0.68}},
 ambul_t3={grid={x={-4.403,-0.002,4.399},y={0.000,4.215,8.430},z={-8.359,-5.242,-2.125,0.991,4.108,7.225,10.341}},doors={L={x=-4.348,z=-4.122,z1=1.458,y0=0.713,y1=7.793},R={x=4.344,z=-4.122,z1=1.458,y0=0.713,y1=7.793}},exhaust={{-1.288,1.828,9.579},{1.288,1.828,9.579}},dims={front=-8.31,rear=10.29,width=8.7,height=8.38,axle=5.808,rad=1.297,track=3.067},lamps={h={2.45,3.32,-8.12},t={2.87,4.26,9.70}},steer={c={-1.6,4.9232,-5.0607},n={0,0.5592,0.829},r=0.76}},
 travel_t3={grid={x={-4.177,-0.004,4.169},y={0.000,3.724,7.447},z={-8.320,-5.270,-2.220,0.830,3.880,6.930,9.980}},doors={L={x=-4.122,z=-3.906,z1=1.554,y0=0.676,y1=6.882},R={x=4.114,z=-3.906,z1=1.554,y0=0.676,y1=6.882}},exhaust={{-1.26,2.354,9.63},{1.26,2.354,9.63}},dims={front=-8.27,rear=9.93,width=8.25,height=7.4,axle=5.504,rad=1.229,track=3.0},lamps={h={2.32,3.15,-7.70},t={2.65,3.08,9.21}},steer={c={-1.5,4.707,-4.7412},n={0,0.5592,0.829},r=0.76}},
 lct_t3={grid={x={-4.464,0.030,4.524},y={0.000,4.876,9.752},z={-9.912,-6.478,-3.045,0.388,3.822,7.255,10.688}},doors={L={x=-3.685,z=-4.112,z1=2.038,y0=0.666,y1=9.021},R={x=3.71,z=-4.112,z1=2.038,y0=0.666,y1=9.021}},exhaust={{-1.303,1.886,10.292},{1.303,1.886,10.292}},dims={front=-9.86,rear=10.64,width=8.89,height=9.7,axle=5.686,rad=1.211,track=3.102},lamps={h={2.63,2.84,-9.11},t={2.59,2.04,10.19}},steer={c={-1.55,4.6187,-8.4495},n={0,0.5592,0.829},r=0.76}},
 puck_v3={grid={x={-3.392,-1.696,0.000,1.696,3.392},y={0.000,1.715,3.430,5.145},z={-7.514,-6.177,-4.841,-3.504,-2.168,-0.832,0.505,1.841,3.177,4.514,5.850,7.186}},doors={L={x=-3.011,z=-3.057,z1=1.323,y0=0.607,y1=4.743},R={x=3.011,z=-3.057,z1=1.323,y0=0.607,y1=4.743}},exhaust={{-1.066,1.186,6.639},{1.066,1.186,6.639}},dims={front=-7.46,rear=7.14,width=6.68,height=5.1,axle=4.491,rad=1.103,track=2.537},lamps={h={1.75,2.30,-7.13},t={2.39,2.97,6.80}},steer={c={-1.34,2.9403,-1.6832},n={0,0.4067,0.9135},r=0.73}},
 puck_t3={grid={x={-3.392,0.000,3.392},y={0.000,2.573,5.145},z={-7.514,-5.064,-2.614,-0.164,2.286,4.736,7.186}},doors={L={x=-3.011,z=-3.057,z1=1.323,y0=0.607,y1=4.743},R={x=3.011,z=-3.057,z1=1.323,y0=0.607,y1=4.743}},exhaust={{-1.066,1.186,6.639},{1.066,1.186,6.639}},dims={front=-7.46,rear=7.14,width=6.68,height=5.1,axle=4.491,rad=1.103,track=2.537},lamps={h={1.74,2.29,-7.13},t={2.39,2.97,6.80}},steer={c={-1.34,2.9403,-1.6832},n={0,0.4067,0.9135},r=0.73}},
 kasten_v3={grid={x={-3.282,-1.635,0.012,1.659,3.306},y={0.000,1.770,3.540,5.310},z={-8.248,-6.666,-5.084,-3.502,-1.920,-0.339,1.243,2.825,4.407,5.989,7.571,9.152}},doors={L={x=-3.041,z=-3.247,z1=0.992,y0=0.626,y1=4.892},R={x=3.065,z=-3.247,z1=0.992,y0=0.626,y1=4.892}},exhaust={{-1.031,1.618,8.614},{1.031,1.618,8.614}},dims={front=-8.2,rear=9.1,width=6.49,height=5.26,axle=4.726,rad=1.138,track=2.454},lamps={h={2.01,2.46,-7.66},t={1.88,2.40,8.86}},steer={c={-1.34,3.017,-1.7433},n={0,0.4695,0.8829},r=0.73}},
 kasten_t3={grid={x={-3.282,0.012,3.306},y={0.000,2.655,5.310},z={-8.248,-5.348,-2.448,0.452,3.352,6.252,9.152}},doors={L={x=-3.041,z=-3.247,z1=0.992,y0=0.626,y1=4.892},R={x=3.065,z=-3.247,z1=0.992,y0=0.626,y1=4.892}},exhaust={{-1.031,1.597,8.614},{1.031,1.597,8.614}},dims={front=-8.2,rear=9.1,width=6.49,height=5.26,axle=4.726,rad=1.138,track=2.454},lamps={h={2.01,2.46,-7.66},t={1.88,2.39,8.86}},steer={c={-1.34,3.017,-1.7433},n={0,0.4695,0.8829},r=0.73}},
 stamm_v3={grid={x={-3.439,-1.718,0.003,1.724,3.445},y={0.000,1.715,3.430,5.145},z={-7.797,-6.243,-4.688,-3.133,-1.579,-0.024,1.530,3.085,4.639,6.194,7.748,9.303}},doors={L={x=-3.082,z=-3.571,z1=0.595,y0=0.624,y1=4.734},R={x=3.083,z=-3.571,z1=0.595,y0=0.624,y1=4.734}},exhaust={{-1.066,1.254,8.95},{1.066,1.254,8.95}},dims={front=-7.75,rear=9.25,width=6.78,height=5.09,axle=5.046,rad=1.135,track=2.538},lamps={h={1.92,2.28,-7.44},t={2.37,2.29,9.16}},steer={c={-1.34,2.845,-1.9272},n={0,0.4695,0.8829},r=0.73}},
 stamm_t3={grid={x={-3.440,0.003,3.447},y={0.000,2.572,5.145},z={-7.794,-4.945,-2.095,0.754,3.604,6.453,9.303}},doors={L={x=-3.082,z=-3.571,z1=0.595,y0=0.624,y1=4.734},R={x=3.083,z=-3.571,z1=0.595,y0=0.624,y1=4.734}},exhaust={{-1.066,1.235,8.95},{1.066,1.235,8.95}},dims={front=-7.75,rear=9.25,width=6.78,height=5.09,axle=5.046,rad=1.135,track=2.538},lamps={h={1.92,2.28,-7.44},t={2.36,2.29,9.16}},steer={c={-1.34,2.845,-1.9272},n={0,0.4695,0.8829},r=0.73}},
 lord_v3={grid={x={-3.468,-1.733,0.001,1.735,3.469},y={0.000,1.687,3.373,5.060},z={-7.944,-6.399,-4.854,-3.308,-1.763,-0.217,1.328,2.874,4.419,5.965,7.510,9.056}},doors={L={x=-3.133,z=-3.439,z1=1.631,y0=0.626,y1=4.659},R={x=3.135,z=-3.439,z1=1.631,y0=0.626,y1=4.659}},exhaust={{-1.168,1.1,8.71},{1.168,1.1,8.71}},dims={front=-7.89,rear=9.01,width=6.84,height=5.01,axle=4.92,rad=1.139,track=2.781},lamps={h={2.09,2.34,-7.23},t={2.26,2.43,8.82}},steer={c={-1.34,3.0496,-1.5304},n={0,0.3907,0.9205},r=0.68}},
 lord_t3={grid={x={-3.468,0.001,3.469},y={0.000,2.530,5.060},z={-7.944,-5.111,-2.278,0.556,3.389,6.222,9.056}},doors={L={x=-3.133,z=-3.439,z1=1.631,y0=0.626,y1=4.659},R={x=3.135,z=-3.439,z1=1.631,y0=0.626,y1=4.659}},exhaust={{-1.168,1.1,8.71},{1.168,1.1,8.71}},dims={front=-7.89,rear=9.01,width=6.84,height=5.01,axle=4.92,rad=1.139,track=2.781},lamps={h={2.09,2.35,-7.28},t={2.13,2.44,8.81}},steer={c={-1.34,3.0496,-1.5304},n={0,0.3907,0.9205},r=0.68}},
 treff_v3={grid={x={-3.641,-1.820,0.001,1.822,3.643},y={0.000,1.678,3.356,5.033},z={-7.666,-6.184,-4.703,-3.221,-1.739,-0.257,1.225,2.707,4.188,5.670,7.152,8.634}},doors={L={x=-3.048,z=-3.454,z1=0.515,y0=0.654,y1=4.631},R={x=3.053,z=-3.454,z1=0.515,y0=0.654,y1=4.631}},exhaust={{-1.165,1.199,8.28},{1.165,1.199,8.28}},dims={front=-7.62,rear=8.58,width=7.18,height=4.98,axle=5.0,rad=1.189,track=2.775},lamps={h={2.00,2.13,-7.07},t={2.09,2.78,8.19}},steer={c={-1.34,2.9354,-1.1097},n={0,0.3907,0.9205},r=0.65}},
 treff_t3={grid={x={-3.641,0.001,3.643},y={0.000,2.517,5.033},z={-7.666,-4.950,-2.233,0.483,3.200,5.916,8.633}},doors={L={x=-3.047,z=-3.454,z1=0.515,y0=0.654,y1=4.631},R={x=3.051,z=-3.454,z1=0.515,y0=0.654,y1=4.631}},exhaust={{-1.165,1.199,8.28},{1.165,1.199,8.28}},dims={front=-7.62,rear=8.58,width=7.18,height=4.98,axle=5.0,rad=1.189,track=2.775},lamps={h={2.00,2.14,-7.20},t={2.08,2.81,8.19}},steer={c={-1.34,2.9354,-1.1097},n={0,0.3907,0.9205},r=0.65}},
 funfer_v3={grid={x={-3.450,-1.737,-0.025,1.687,3.399},y={0.000,1.728,3.456,5.183},z={-8.057,-6.503,-4.948,-3.394,-1.839,-0.285,1.270,2.825,4.379,5.934,7.488,9.043}},doors={L={x=-3.096,z=-3.513,z1=0.652,y0=0.642,y1=4.771},R={x=3.13,z=-3.513,z1=0.652,y0=0.642,y1=4.771}},exhaust={{-1.131,0.994,8.69},{1.131,0.994,8.69}},dims={front=-8.01,rear=8.99,width=6.75,height=5.13,axle=5.031,rad=1.168,track=2.694},lamps={h={1.80,2.03,-7.54},t={2.14,2.52,8.64}},steer={c={-1.34,2.916,-1.6245},n={0,0.3907,0.9205},r=0.65}},
 funfer_t3={grid={x={-3.447,-0.024,3.399},y={0.000,2.592,5.183},z={-8.057,-5.207,-2.357,0.493,3.343,6.193,9.043}},doors={L={x=-3.096,z=-3.513,z1=0.652,y0=0.642,y1=4.771},R={x=3.13,z=-3.513,z1=0.652,y0=0.642,y1=4.771}},exhaust={{-1.131,0.995,8.69},{1.131,0.995,8.69}},dims={front=-8.01,rear=8.99,width=6.75,height=5.13,axle=5.031,rad=1.168,track=2.694},lamps={h={1.81,1.99,-7.54},t={2.11,2.53,8.64}},steer={c={-1.34,2.916,-1.6245},n={0,0.3907,0.9205},r=0.65}},
 sek_v3={grid={x={-3.623,-1.812,0.000,1.812,3.623},y={0.000,1.695,3.389,5.084},z={-8.415,-6.787,-5.159,-3.531,-1.904,-0.276,1.352,2.980,4.608,6.235,7.863,9.491}},doors={L={x=-3.269,z=-3.514,z1=1.826,y0=0.655,y1=4.678},R={x=3.269,z=-3.514,z1=1.826,y0=0.655,y1=4.678}},exhaust={{-1.111,1.037,9.14},{1.111,1.037,9.14}},dims={front=-8.36,rear=9.44,width=7.15,height=5.03,axle=5.062,rad=1.191,track=2.646},lamps={h={2.39,2.37,-7.23},t={2.12,2.49,9.24}},steer={c={-1.34,3.0139,-1.5825},n={0,0.3907,0.9205},r=0.73}},
 sek_t3={grid={x={-3.623,0.000,3.623},y={0.000,2.542,5.084},z={-8.415,-5.430,-2.446,0.538,3.522,6.507,9.491}},doors={L={x=-3.27,z=-3.514,z1=1.826,y0=0.655,y1=4.678},R={x=3.269,z=-3.514,z1=1.826,y0=0.655,y1=4.678}},exhaust={{-1.111,1.037,9.14},{1.111,1.037,9.14}},dims={front=-8.36,rear=9.44,width=7.15,height=5.03,axle=5.062,rad=1.191,track=2.646},lamps={h={2.30,2.33,-7.24},t={2.10,2.49,9.24}},steer={c={-1.34,3.0139,-1.5825},n={0,0.3907,0.9205},r=0.73}},
 evo30_v3={grid={x={-3.216,-1.619,-0.023,1.573,3.169},y={0.000,1.653,3.305,4.958},z={-7.435,-6.008,-4.581,-3.153,-1.726,-0.299,1.128,2.556,3.983,5.410,6.837,8.265}},doors={L={x=-2.998,z=-3.197,z1=1.483,y0=0.606,y1=4.566},R={x=2.952,z=-3.197,z1=1.483,y0=0.606,y1=4.566}},exhaust={{-1.09,0.877,7.91},{1.09,0.877,7.91}},dims={front=-7.39,rear=8.21,width=6.28,height=4.91,axle=4.63,rad=1.102,track=2.596},lamps={h={1.89,1.94,-6.85},t={1.94,2.32,7.91}},steer={c={-1.34,2.8886,-1.539},n={0,0.3907,0.9205},r=0.65}},
 evo30_t3={grid={x={-3.216,-0.023,3.169},y={0.000,2.479,4.958},z={-7.435,-4.819,-2.202,0.415,3.031,5.648,8.265}},doors={L={x=-2.998,z=-3.197,z1=1.483,y0=0.606,y1=4.566},R={x=2.952,z=-3.197,z1=1.483,y0=0.606,y1=4.566}},exhaust={{-1.09,0.866,7.91},{1.09,0.866,7.91}},dims={front=-7.39,rear=8.21,width=6.28,height=4.91,axle=4.63,rad=1.102,track=2.596},lamps={h={1.89,1.94,-6.85},t={1.85,2.34,7.91}},steer={c={-1.34,2.8886,-1.539},n={0,0.3907,0.9205},r=0.65}},
 bastion_v3={grid={x={-4.357,-2.193,-0.029,2.134,4.298},y={0.000,2.822,5.644,8.465},z={-10.375,-8.511,-6.647,-4.784,-2.920,-1.056,0.807,2.671,4.534,6.398,8.262,10.125}},doors={L={x=-3.759,z=-3.753,z1=1.245,y0=1.099,y1=7.812},R={x=3.7,z=-3.753,z1=1.245,y0=1.099,y1=7.812}},exhaust={{-1.365,2.652,9.78},{1.365,2.652,9.78}},dims={front=-10.32,rear=10.08,width=8.56,height=8.4,axle=6.352,rad=1.999,track=3.25},lamps={h={2.90,5.09,-9.30},t={3.11,3.92,10.01}},steer={c={-1.4,5.9827,-3.1447},n={0,0.4384,0.8988},r=0.76}},
 bastion_t3={grid={x={-4.354,-0.029,4.295},y={0.000,4.233,8.465},z={-10.383,-6.965,-3.547,-0.129,3.289,6.707,10.125}},doors={L={x=-3.759,z=-3.753,z1=1.245,y0=1.099,y1=7.812},R={x=3.7,z=-3.753,z1=1.245,y0=1.099,y1=7.812}},exhaust={{-1.365,2.621,9.78},{1.365,2.621,9.78}},dims={front=-10.32,rear=10.08,width=8.56,height=8.4,axle=6.352,rad=1.999,track=3.25},lamps={h={2.90,5.09,-9.30},t={3.07,3.94,10.01}},steer={c={-1.4,5.9827,-3.1447},n={0,0.4384,0.8988},r=0.76}},
 btr_v3={grid={x={-4.621,-2.311,0.000,2.311,4.621},y={0.000,2.111,4.223,6.334},z={-11.878,-9.787,-7.696,-5.605,-3.514,-1.424,0.667,2.758,4.849,6.940,9.031,11.122}},doors={L={x=-4.38,z=-4.578,z1=2.292,y0=0.984,y1=5.84},R={x=4.38,z=-4.578,z1=2.292,y0=0.984,y1=5.84}},exhaust={},dims={front=-11.83,rear=11.07,width=9.14,height=6.28,axle=6.904,rad=1.789,track=3.761},lamps={h={3.49,4.63,-9.80},t={2.75,4.50,10.98}}},
 btr_t3={grid={x={-4.616,0.000,4.616},y={0.000,3.797,7.595},z={-13.391,-9.308,-5.225,-1.141,2.942,7.025,11.109}},doors={L={x=-4.375,z=-4.573,z1=2.747,y0=0.983,y1=7.012},R={x=4.375,z=-4.573,z1=2.747,y0=0.983,y1=7.012}},exhaust={},dims={front=-11.83,rear=11.07,width=9.14,height=6.28,axle=6.904,rad=1.789,track=3.761},lamps={h={3.49,4.63,-9.79},t={2.75,4.50,10.96}}},
 bolide_v3={grid={x={-3.562,-1.781,-0.000,1.781,3.562},y={0.000,1.331,2.662,3.993},z={-8.597,-7.042,-5.487,-3.933,-2.378,-0.824,0.731,2.285,3.840,5.394,6.949,8.503}},doors={L={x=-3.465,z=-3.341,z1=1.759,y0=0.703,y1=3.655},R={x=3.465,z=-3.341,z1=1.759,y0=0.703,y1=3.655}},exhaust={{-1.196,0.867,8.15},{1.196,0.867,8.15}},dims={front=-8.55,rear=8.45,width=7.02,height=3.93,axle=5.002,rad=1.278,track=2.848},lamps={h={2.86,2.26,-7.12},t={1.58,2.14,7.34}},steer={c={-1.34,1.6393,-2.9888},n={0,0.2924,0.9563},r=0.6}},
 bolide_t3={grid={x={-3.565,-0.000,3.565},y={0.000,2.001,4.002},z={-8.597,-5.746,-2.895,-0.045,2.806,5.656,8.507}},doors={L={x=-3.457,z=-3.341,z1=1.759,y0=0.703,y1=3.655},R={x=3.458,z=-3.341,z1=1.759,y0=0.703,y1=3.655}},exhaust={{-1.196,0.867,8.15},{1.196,0.867,8.15}},dims={front=-8.55,rear=8.45,width=7.02,height=3.93,axle=5.002,rad=1.278,track=2.848},lamps={h={2.86,2.26,-6.88},t={1.66,2.26,7.30}},steer={c={-1.34,1.6393,-2.9888},n={0,0.2924,0.9563},r=0.6}},
 ramp_v3={grid={x={-3.533,-1.767,-0.000,1.767,3.533},y={0.000,1.424,2.848,4.272},z={-9.157,-7.657,-6.157,-4.657,-3.157,-1.657,-0.157,1.343,2.843,4.343,5.843,7.343}},doors={L={x=-3.432,z=-3.881,z1=1.039,y0=0.596,y1=3.925},R={x=3.432,z=-3.881,z1=1.039,y0=0.596,y1=3.925}},exhaust={},dims={front=-9.11,rear=7.29,width=6.97,height=4.22,axle=5.29,rad=1.084,track=2.792},lamps={h={2.51,1.77,-9.11},t={2.00,2.16,7.29}}},
 ramp_t3={grid={x={-3.533,-0.000,3.533},y={0.000,2.136,4.272},z={-9.157,-6.407,-3.657,-0.907,1.843,4.593,7.343}},doors={L={x=-3.432,z=-3.881,z1=1.039,y0=0.596,y1=3.925},R={x=3.432,z=-3.881,z1=1.039,y0=0.596,y1=3.925}},exhaust={},dims={front=-9.11,rear=7.29,width=6.97,height=4.22,axle=5.29,rad=1.084,track=2.792},lamps={h={2.51,1.77,-9.11},t={2.00,2.16,7.29}}},
 agerra_v3={grid={x={-4.137,-2.069,-0.000,2.069,4.137},y={0.000,1.419,2.838,4.256},z={-8.533,-7.051,-5.569,-4.087,-2.606,-1.124,0.358,1.840,3.322,4.804,6.285,7.767}},doors={L={x=-3.559,z=-3.307,z1=1.553,y0=0.689,y1=3.915},R={x=3.559,z=-3.307,z1=1.553,y0=0.689,y1=3.915}},exhaust={{-1.333,0.678,7.42},{1.333,0.678,7.42}},dims={front=-8.48,rear=7.72,width=8.18,height=4.21,axle=4.935,rad=1.252,track=3.175},lamps={h={2.69,2.15,-7.40},t={2.61,2.63,6.94}}},
 agerra_t3={grid={x={-4.127,0.002,4.131},y={0.000,2.128,4.256},z={-8.542,-5.822,-3.102,-0.383,2.337,5.057,7.777}},doors={L={x=-3.57,z=-3.307,z1=1.553,y0=0.689,y1=3.915},R={x=3.568,z=-3.307,z1=1.553,y0=0.689,y1=3.915}},exhaust={{-1.333,0.682,7.42},{1.333,0.682,7.42}},dims={front=-8.48,rear=7.72,width=8.18,height=4.21,axle=4.935,rad=1.252,track=3.175},lamps={h={2.67,2.15,-7.59},t={2.64,2.27,7.42}}},
 skyr_v3={grid={x={-3.431,-1.728,-0.025,1.678,3.382},y={0.000,1.610,3.220,4.830},z={-8.085,-6.585,-5.085,-3.585,-2.085,-0.585,0.915,2.415,3.915,5.415,6.915,8.415}},doors={L={x=-3.156,z=-3.257,z1=1.663,y0=0.628,y1=4.445},R={x=3.106,z=-3.257,z1=1.663,y0=0.628,y1=4.445}},exhaust={{-1.062,1.202,8.06},{1.062,1.202,8.06}},dims={front=-8.04,rear=8.36,width=6.71,height=4.78,axle=4.742,rad=1.142,track=2.528},lamps={h={2.03,2.32,-7.58},t={1.68,2.74,7.95}}},
 skyr_t3={grid={x={-3.429,-0.025,3.380},y={0.000,2.415,4.830},z={-8.085,-5.335,-2.584,0.166,2.917,5.668,8.418}},doors={L={x=-3.155,z=-3.257,z1=1.663,y0=0.628,y1=4.445},R={x=3.107,z=-3.257,z1=1.663,y0=0.628,y1=4.445}},exhaust={{-1.062,1.202,8.06},{1.062,1.202,8.06}},dims={front=-8.04,rear=8.36,width=6.71,height=4.78,axle=4.742,rad=1.142,track=2.528},lamps={h={2.03,2.32,-7.61},t={1.75,2.76,7.96}}},
 flugel_v3={grid={x={-3.240,-1.624,-0.008,1.608,3.224},y={0.000,1.502,3.005,4.507},z={-7.118,-5.645,-4.173,-2.700,-1.227,0.245,1.718,3.191,4.664,6.136,7.609,9.082}},doors={L={x=-3.165,z=-2.733,z1=2.097,y0=0.668,y1=4.148},R={x=3.15,z=-2.733,z1=2.097,y0=0.668,y1=4.148}},exhaust={{-1.043,0.9,8.379},{1.043,0.9,8.379}},dims={front=-7.07,rear=9.03,width=6.36,height=4.46,axle=4.311,rad=1.214,track=2.484},lamps={h={2.27,2.15,-6.70},t={1.79,1.40,8.36}}},
 flugel_t3={grid={x={-3.240,-0.008,3.225},y={0.000,2.253,4.506},z={-7.118,-4.418,-1.717,0.983,3.684,6.385,9.085}},doors={L={x=-3.165,z=-2.733,z1=2.097,y0=0.668,y1=4.148},R={x=3.149,z=-2.733,z1=2.097,y0=0.668,y1=4.148}},exhaust={{-1.043,0.892,8.375},{1.043,0.892,8.375}},dims={front=-7.07,rear=9.03,width=6.36,height=4.46,axle=4.311,rad=1.214,track=2.484},lamps={h={2.27,2.15,-6.70},t={1.84,1.45,8.36}}},
 haul85_v3={grid={x={-3.824,-1.908,0.008,1.924,3.840},y={0.000,2.278,4.555,6.833},z={-8.270,-6.679,-5.088,-3.497,-1.907,-0.316,1.275,2.866,4.457,6.048,7.639,9.230}},doors={L={x=-3.353,z=-3.523,z1=1.697,y0=0.677,y1=6.305},R={x=3.356,z=-3.523,z1=1.697,y0=0.677,y1=6.305}},exhaust={{-1.157,1.945,8.671},{1.157,1.945,8.671}},dims={front=-8.22,rear=9.18,width=7.56,height=6.78,axle=5.123,rad=1.231,track=2.755},lamps={h={2.13,3.04,-7.51},t={2.67,3.41,8.72}}},
 haul85_t3={grid={x={-3.822,0.008,3.839},y={0.000,3.416,6.833},z={-8.270,-5.354,-2.437,0.479,3.396,6.312,9.229}},doors={L={x=-3.351,z=-3.523,z1=1.697,y0=0.677,y1=6.305},R={x=3.354,z=-3.523,z1=1.697,y0=0.677,y1=6.305}},exhaust={{-1.157,1.946,8.672},{1.157,1.946,8.672}},dims={front=-8.22,rear=9.18,width=7.56,height=6.78,axle=5.123,rad=1.231,track=2.755},lamps={h={2.13,3.04,-7.51},t={2.69,3.39,8.72}}},
 bars_v3={grid={x={-4.920,-2.460,0.000,2.460,4.920},y={0.000,2.772,5.545,8.317},z={-9.574,-7.784,-5.993,-4.202,-2.411,-0.620,1.171,2.962,4.753,6.544,8.335,10.126}},doors={L={x=-4.48,z=-3.118,z1=1.684,y0=1.124,y1=7.691},R={x=4.48,z=-3.118,z1=1.684,y0=1.124,y1=7.691}},exhaust={{-0.978,3.057,9.78},{0.978,3.057,9.78}},dims={front=-9.52,rear=10.08,width=9.74,height=8.27,axle=5.774,rad=2.043,track=2.328},lamps={h={3.38,4.32,-8.82},t={3.62,2.23,8.36}}},
 bars_t3={grid={x={-4.920,0.000,4.920},y={0.000,4.159,8.317},z={-9.574,-6.291,-3.008,0.276,3.559,6.842,10.126}},doors={L={x=-4.48,z=-3.118,z1=1.684,y0=1.124,y1=7.691},R={x=4.48,z=-3.118,z1=1.684,y0=1.124,y1=7.691}},exhaust={{-0.978,3.057,9.78},{0.978,3.057,9.78}},dims={front=-9.52,rear=10.08,width=9.74,height=8.27,axle=5.774,rad=2.043,track=2.328},lamps={h={3.38,4.32,-8.84},t={3.62,2.23,8.36}}},
 kyber_v3={grid={x={-3.391,-1.704,-0.017,1.670,3.357},y={0.000,1.921,3.841,5.762},z={-10.202,-8.283,-6.365,-4.447,-2.529,-0.611,1.307,3.226,5.144,7.062,8.980,10.898}},doors={L={x=-3.051,z=-5.416,z1=-0.271,y0=0.802,y1=5.31},R={x=3.017,z=-5.416,z1=-0.271,y0=0.802,y1=5.31}},exhaust={{-1.286,1.673,10.55},{1.286,1.673,10.55}},dims={front=-10.15,rear=10.85,width=6.65,height=5.71,axle=7.313,rad=1.459,track=3.063},lamps={h={2.04,3.18,-10.05},t={1.77,4.17,10.85}}},
 kyber_t3={grid={x={-3.391,-0.017,3.357},y={0.000,2.881,5.762},z={-10.202,-6.685,-3.168,0.348,3.865,7.382,10.898}},doors={L={x=-3.051,z=-5.416,z1=-0.271,y0=0.802,y1=5.31},R={x=3.017,z=-5.416,z1=-0.271,y0=0.802,y1=5.31}},exhaust={{-1.286,1.673,10.55},{1.286,1.673,10.55}},dims={front=-10.15,rear=10.85,width=6.65,height=5.71,axle=7.313,rad=1.459,track=3.063},lamps={h={2.04,3.18,-10.05},t={1.77,4.17,10.85}}},
 carib_v3={grid={x={-3.539,-1.725,0.089,1.904,3.718},y={0.000,1.783,3.567,5.350},z={-8.520,-6.784,-5.047,-3.311,-1.575,0.162,1.898,3.634,5.371,7.107,8.843,10.580}},doors={L={x=-3.362,z=-3.677,z1=2.023,y0=0.731,y1=4.929},R={x=3.54,z=-3.677,z1=2.023,y0=0.731,y1=4.929}},exhaust={{-1.115,1.401,9.888},{1.115,1.401,9.888}},dims={front=-8.47,rear=10.53,width=7.16,height=5.3,axle=5.405,rad=1.329,track=2.655},lamps={h={2.63,2.94,-7.75},t={2.67,2.96,10.43}}},
 carib_t3={grid={x={-3.543,0.089,3.722},y={0.000,2.649,5.298},z={-8.520,-5.336,-2.153,1.030,4.213,7.396,10.580}},doors={L={x=-3.361,z=-3.677,z1=2.023,y0=0.731,y1=4.883},R={x=3.539,z=-3.677,z1=2.023,y0=0.731,y1=4.883}},exhaust={{-1.115,1.402,9.889},{1.115,1.402,9.889}},dims={front=-8.47,rear=10.53,width=7.16,height=5.25,axle=5.405,rad=1.329,track=2.655},lamps={h={2.63,2.94,-7.80},t={2.71,2.95,10.39}}},
}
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
    local h=n:match("^H(%u)%d+_")
    if h then return "helm",h end
    return nil
end
function G.trafficReady()
    local shelf=game and game:GetService("ReplicatedStorage"):FindFirstChild("NYDAssets")
    return shelf~=nil and shelf:GetAttribute("Ready")==true
end
-- R64: only measured source role meshes whose EVERY original UV samples one uniform
-- color swatch (no normal/MR/other source texture). Exact asset identity required. The
-- factory is unchanged; paid color can use a true native color without losing authored detail.
-- See tools/cars/r64_source_flat_colors.json and r64_source_flat_verify.py.
local SOURCE_FLAT={
 r63_sirocco_v3={id=85508825399474,parts={SC01_ffffff_caliper=0xfd1e00,SC03_ffffff_caliper=0xfd1e00,SC04_ffffff_caliper=0xfd1e00,SC05_ffffff_caliper=0xfd1e00,SI02_ffffff_upholstery=0x3d1e01,WFLM_ffffff_rim=0x808387,WFRM_ffffff_rim=0x808387,WRLM_ffffff_rim=0x808387,WRRM_ffffff_rim=0x808387}},
 r63_velaro_v3={id=94910244188112,parts={ORI01_ffffff_upholstery=0x28282b,SC01_ffffff_caliper=0xb4231b,SC03_ffffff_caliper=0xb4231b,SC04_ffffff_caliper=0xb4231b,SC05_ffffff_caliper=0xb4231b,SI03_ffffff_upholstery=0x28282b,WFLM_ffffff_rim=0x878a8c,WFRM_ffffff_rim=0x878a8c,WRLM_ffffff_rim=0x878a8c,WRRM_ffffff_rim=0x878a8c}}
}
-- Read-only ray audit of exact original donor glass: single sheets face out;
-- multiple shells have one front and one reverse face, so never double their alpha.
local SOURCE_SINGLE_GLASS={
police_t3={SG25_4c4747=true,ORG0_4c4747=true,SG23_4c4747=true,SG22_4c4747=true,OLG0_4c4747=true,SG20_4c4747=true},
taxi_t3={SG16_4c4747=true,ORG0_4c4747=true,SG14_4c4747=true,SG13_4c4747=true,OLG0_4c4747=true,SG11_4c4747=true},
    r63_sirocco_v3={QTKG01_0d2058=true},
    r63_velaro_v3={SG04_808080=true},
    r64_vxr_v3={SG01_000000=true,ORG01_000000=true,OLG01_000000=true},
}
-- R65: detailed real rear engine detached from the traffic kit. Fail closed unless the exact
-- authored standalone source asset arrived complete. Coordinates/skin lattice are the existing Sirocco ones.
local SIROCCO_ENGINE_ID=107009182757896 -- approved exact 2df5c4ea reviewed source GLB
local engineNames={"SE11_ffffff_bay","SE12_ffffff_rails","SE13_ffffff_bankl","SE14_ffffff_bankr","SE15_ffffff_ducts","SE16_ffffff_housing","SE17_ffffff_ribs","SE18_ffffff_fittings"}
local engineShelf,engineEntries
local function sourceEngine(kit)
    if kit.name~="r63_sirocco_v3" or SIROCCO_ENGINE_ID<=0 or not game then return nil end
    local shelf=game:GetService("ReplicatedStorage"):FindFirstChild("NYDAssets")
    local m=shelf and shelf:FindFirstChild("r65_sirocco_engine_v1")
    if not m or m:GetAttribute("ImportedAssetId")~=SIROCCO_ENGINE_ID then return nil end
    if engineShelf==m and engineEntries then
        local complete=true for _,e in ipairs(engineEntries) do if not e.part:IsDescendantOf(m) then complete=false break end end
        if complete then return engineEntries end
        engineShelf,engineEntries=nil,nil
    end
    local ref,parts,meshN=nil,{},0
    for _,p in ipairs(m:GetDescendants()) do
        if p:IsA("MeshPart") then
            meshN+=1
            if p.Name=="REF" then if ref then return nil end ref=p
            else if parts[p.Name] then return nil end parts[p.Name]=p end
        end
    end
    -- REF has the same 0.2 stud marker as the original body. Reject incomplete or different source assets.
    if meshN~=#engineNames+1 or not ref or ref.Size.X<=0 or math.abs(ref.Size.X-ref.Size.Y)>ref.Size.X*.02 or math.abs(ref.Size.X-ref.Size.Z)>ref.Size.X*.02 then return nil end
    local k=.2/ref.Size.X local inv=ref.CFrame:Inverse()
    local out={}
    for _,name in ipairs(engineNames) do
        local p=parts[name]
        if not p or p.MeshId=="" then return nil end
        local map=p:FindFirstChildOfClass("SurfaceAppearance")
        if not map and p.TextureID=="" then return nil end
        local rel=inv*p.CFrame local cf=turnY*CFrame.new(rel.Position*k)*rel.Rotation local size=p.Size*k
        -- Authentic authored rear region only; never swap in a wrong/front engine.
        local pt=cf.Position local half=size/2
        if math.abs(pt.X)+half.X>2.2 or pt.Z-half.Z<1.6 or pt.Z+half.Z>7.15 or pt.Y-half.Y<1.85 or pt.Y+half.Y>3.9 then return nil end
        out[#out+1]={part=p,cf=cf,size=size,color=0xffffff,cat="E",kind="shell",sourceAtlas=true,sourceKit=true,sourceOpaque=true,
            sourceEngineRole=name:match("_(%a+)$"),sourceEngineScale=k}
    end
    engineShelf,engineEntries=m,out
    return out
end
-- R65: source topology and alpha audit of the exact approved three donor assets.
-- Update the explicit id if (and only if) the corresponding audited source is reimported.
local SOURCE_OPACITY={
police_t3={[124277218124135]=true,[102330280007088]=true}, 
taxi_t3={[76538950066650]=true,[106885601951009]=true}, 
    r63_sirocco_v3={[85508825399474]=true},
    -- The reimport only moves 50 already-authored hood underside triangles to their own panel.
    r63_velaro_v3={[74296785961426]=true,[94910244188112]=true},
    r64_vxr_v3={[71720379915026]=true},
}
function G.kit3(name)
    if KITS[name]~=nil then return KITS[name] or nil end
    local meta=V3[name]
    if not meta or not game then return nil end
local restoration=meta.sourceOptics~=nil or meta.sourceCabinMaps~=nil or meta.sourceWindows~=nil
    local shelf=game:GetService("ReplicatedStorage"):FindFirstChild("NYDAssets")
    local m=shelf and shelf:FindFirstChild(name)
    if not m then return nil end
    local ref
    for _,p in ipairs(m:GetDescendants()) do
        if p:IsA("BasePart") and p.Name:find("REF",1,true) then ref=p break end
    end
if not ref or ref.Size.X<=0 then if not meta.sourceAtlas and not restoration then KITS[name]=false end return nil end
    local k=.2/ref.Size.X
    local inv=ref.CFrame:Inverse()
    local kit={v3=true,name=name,meta=meta,body={},wheels={FR={},FL={},RR={},RL={}},scale=k,bones=0,boned=0,skinned=0}
    local sourceFlat=SOURCE_FLAT[name]
    local flatParts=sourceFlat and m:GetAttribute("ImportedAssetId")==sourceFlat.id and sourceFlat.parts or nil
    local certified=SOURCE_OPACITY[name]~=nil and SOURCE_OPACITY[name][m:GetAttribute("ImportedAssetId")]==true
local restoredSeen={}
    local meshes=0
    for _,p in ipairs(m:GetDescendants()) do
        if p:IsA("MeshPart") then meshes+=1 end
        if p:IsA("MeshPart") and p~=ref then
            local kind,cat,extra=parse3(p.Name)
            if kind then
                local rel=inv*p.CFrame
                local e={part=p,cf=turnY*CFrame.new(rel.Position*k)*rel.Rotation,size=p.Size*k,color=hex(p.Name),cat=cat,kind=kind,sourceAtlas=meta.sourceAtlas,sourceFlatTone=flatParts and flatParts[p.Name],sourceGlass=cat=="G" and (not meta.glazingParts or meta.glazingParts[p.Name]) and meta.glazing or nil,sourceGauge=cat=="G" and meta.gaugeGlass and meta.gaugeGlass[p.Name] or nil,sourceLamp=meta.lampStates and meta.lampStates[p.Name],sourceLivery=cat=="P" and meta.livery or nil,sourceLens=meta.sourceLenses and (cat=="J" or cat=="V"),sourceEmitter=meta.sourceEmitters and (cat=="L" or cat=="R"),sourceInsert=meta.sourceInserts and meta.sourceInserts[p.Name],sourceCaliper=meta.sourceCaliperStock and p.Name:match("_caliper$") and meta.sourceCaliperStock or nil}
if restoration then
e.sourceOpticMap=certified and meta.sourceOptics~=nil and meta.sourceOptics[p.Name]==true
e.sourceCabinMap=certified and meta.sourceCabinMaps~=nil and meta.sourceCabinMaps[p.Name]==true
e.sourceWindowMap=certified and meta.sourceWindows~=nil and meta.sourceWindows[p.Name]==true
local authored=p:FindFirstChildOfClass("SurfaceAppearance")
e.sourceAtlas=e.sourceOpticMap or e.sourceCabinMap or e.sourceWindowMap or certified and authored~=nil and TEXSHEEN[cat]~=nil
if not e.sourceWindowMap then e.sourceGlass=nil end
if authored and(e.sourceOpticMap or e.sourceCabinMap or e.sourceWindowMap)then restoredSeen[p.Name]=true end
end
                local single=SOURCE_SINGLE_GLASS[name]
                e.sourceGlassDouble=e.sourceGlass~=nil and single~=nil and single[p.Name]==true
                e.sourceKit=certified
e.sourceOpaque=certified and(restoration and(e.sourceOpticMap or e.sourceCabinMap)or not restoration and not(e.sourceInsert or cat=="G"or e.sourceLens
or e.sourceLamp and e.sourceLamp.kind=="lens"or(cat=="J"or cat=="V")and not e.sourceLamp))
                if cat=="P" then kit.painted=true end
                local own=SHEETS[name]
                if own then
                    if type(own)=="string" then local set={} for w in string.gmatch(own,"%S+") do set[w]=true end SHEETS[name]=set own=set end
                    e.oneSided=own[p.Name] or own[string.match(p.Name,"^[^_]+")]
                end
                if kind=="wheel" then table.insert(kit.wheels[extra],e)
                else
                    if kind=="panel" then e.panel=extra elseif kind=="door" then e.side=extra end
                    local n=0
                    for _,d in ipairs(p:GetDescendants()) do if d:IsA("Bone") then n=n+1 end end
                    kit.bones=kit.bones+n kit.skinned=kit.skinned+1
                    if n>0 then kit.boned=kit.boned+1 end
                    -- R96: a piece without any thickness that hangs on bones: the engine keeps parts at least .001 thick and stretches such
                    -- a sheet up to a thousand times across; the side panes of the FORTRESS stood out like wings. Its twin is a thin slab.
                    local flat=(n>0 or p.HasSkinnedMesh) and math.min(p.MeshSize.X,p.MeshSize.Y,p.MeshSize.Z)<.0008
                    if flat then
                        local fix=shelf:FindFirstChild("r96_panes") fix=fix and fix:FindFirstChild(name.."__"..p.Name,true)
                        if fix and fix:IsA("MeshPart") then e.part=fix e.size=fix.Size*k e.rigid=true else e=nil end
                    end
                    if e then table.insert(kit.body,e) end
                end
            end
        end
    end
    -- R70.1: the dark lining is the back wall of the paint sheet, in the very same place. The paint is drawn from both sides now, so
    -- the lining goes: it came through the paint as dark splinters.
    if kit.painted and not certified and not meta.sourceAtlas then for i=#kit.body,1,-1 do if kit.body[i].cat=="N" then table.remove(kit.body,i) end end end
    -- Only enable a *complete* verified four-island source kit; old grouped calipers remain static.
    -- Explicit exporter names correspond to the same corner coding as the imported tyre meshes.
    if meta.sourceAtlas then
        local corners={SC01="FL",SC03="FR",SC04="RL",SC05="RR"}
        local by,n={},0
        for _,e in ipairs(kit.body) do
            local prefix=e.kind=="shell" and e.cat=="C" and e.part.Name:match("^(SC%d%d)_ffffff_caliper$")
            local corner=prefix and corners[prefix]
            if corner and not by[corner] then by[corner]=e n+=1 end
        end
        if n==4 then
            for corner,e in pairs(by) do e.caliperCorner=corner end
            -- Sirocco's gray caliper backings are source hardware, not color-tunable red shells.
            local backs={SC06="FL",SC07="FR",SC08="RL",SC09="RR"}
            local gray,ng={},0
            for _,e in ipairs(kit.body) do
                local prefix=e.kind=="shell" and e.cat=="C" and e.part.Name:match("^(SC%d%d)_ffffff_caliperback$")
                local corner=prefix and backs[prefix]
                if corner and not gray[corner] then gray[corner]=e ng+=1 end
            end
            if ng==4 then for corner,e in pairs(gray) do e.caliperCorner=corner end end
        end
    end
if restoration and certified then
for _,list in ipairs({meta.sourceOptics or{},meta.sourceCabinMaps or{},meta.sourceWindows or{}})do
for part in pairs(list)do if not restoredSeen[part]then return nil end end
end
end
local fullSource=meta.sourceAtlas or restoration and certified
local expected=fullSource and m:GetAttribute("MeshParts")
if#kit.body<4 or#kit.wheels.FR==0 or fullSource and(#kit.wheels.FL==0 or#kit.wheels.RR==0 or#kit.wheels.RL==0 or type(expected)=="number"and meshes<expected)then
if not meta.sourceAtlas and not restoration then KITS[name]=false end return nil
    end
    -- A resized skinned mesh would not line up with its bones: keep such a body rigid instead.
    kit.rigid=false
    kit.badScale=math.abs(k-1)>.03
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
local function partBones(p,e,origin,grid,cell,k,buildSlice)
    local list={}
    -- The part was resized by k from its imported size; Roblox scales the mesh but not its Bones, so move them too.
    if k and math.abs(k-1)>.001 then
        for _,d in ipairs(p:GetDescendants()) do
            if d:IsA("Bone") then d.CFrame=CFrame.new(d.CFrame.Position*k)*d.CFrame.Rotation end
        end
    end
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
        -- The box test is separable along its three axes. Keep the original ordered indices and
        -- the Vector3 arithmetic (including float32 boundary rounding); no joint can be lost.
        local function axes(values,center,extent)
            local indices={} local cv=Vector3.new(center,0,0)
            for i,x in ipairs(values) do if math.abs((Vector3.new(x,0,0)-cv).X)<=extent then indices[#indices+1]=i end end
            return indices
        end
        local xs,ys,zs=axes(grid.x,c.X,half.X),axes(grid.y,c.Y,half.Y),axes(grid.z,c.Z,half.Z)
        local inverse=e.cf:Inverse()
        local slice=buildSlice or G.slice -- optional Estate worker, or existing traffic builder
        for _,ix in ipairs(xs) do for _,iy in ipairs(ys) do for _,iz in ipairs(zs) do
            local r=Vector3.new(grid.x[ix],grid.y[iy],grid.z[iz])
            local b=Instance.new("Bone")
            b.Name=string.format("J%02d%02d%02d",ix-1,iy-1,iz-1)
            b.CFrame=inverse*CFrame.new(r)
            b.Parent=p
            list[#list+1]={bone=b,ix=ix,iy=iy,iz=iz,plain=true}
            -- Even one large mesh can exceed the existing per-part background frame budget.
            if slice and #list%24==0 and slice()==false then return nil,true end
        end end end
    end
    return list
end
local IDENTITY=CFrame.identity
local function bend(list,frame,F)
    for _,b in ipairs(list) do
        local row=F[b.ix] and F[b.ix][b.iy] and F[b.ix][b.iy][b.iz]
        if row and b.plain then
            -- R81: the joints made here stand square to the car, so all joints at one place of the lattice get the same turn: it is
            -- worked out once, and a joint the blow does not reach is not touched (a blow cost up to 50 ms, now a tenth of it)
            local cf=row.cf
            if cf==nil then
                local ang=row.w.Magnitude
                cf=(row.d.Magnitude>.012 or ang>.004) and (ang>1e-4 and CFrame.new(row.d)*CFrame.fromAxisAngle(row.w/ang,ang) or CFrame.new(row.d)) or false
                row.cf=cf
            end
            if cf then b.bone.Transform=cf b.bent=true elseif b.bent then b.bone.Transform=IDENTITY b.bent=nil end
        elseif row and b.bone.Parent then
            local W=b.bone.WorldCFrame
            local dw=frame:VectorToWorldSpace(row.d)
            local ww=frame:VectorToWorldSpace(row.w)
            local ang=ww.Magnitude
            local rot=ang>1e-4 and CFrame.fromAxisAngle(ww/ang,ang) or IDENTITY
            b.bone.Transform=W:Inverse()*(CFrame.new(W.Position+dw)*rot*W.Rotation) b.bent=true
        end
    end
end
local function unbend(list)
    for _,b in ipairs(list) do if b.bent then b.bone.Transform=IDENTITY b.bent=nil end end
end
G.bendBones,G.unbendBones=bend,unbend
-- R80: doors are not bent with the body, they hang on hinges: beside a crushed wing a gap of half a stud opened before and
-- behind them and one looked into the car, where many sheets are drawn from one side only. Now a door goes with its opening: the
-- four corners are taken by the same field, the door follows them, a little shorter or lower if the opening was squeezed.
local function fieldAt(meta,F,p) -- also G.fieldAt
    local g=meta.grid
    local function cell(list,v)
        local n,i=#list,1
        while i<n-1 and v>list[i+1] do i+=1 end
        return i,math.clamp((v-list[i])/(list[i+1]-list[i]),0,1)
    end
    local i,u=cell(g.x,p.X) local j,v=cell(g.y,p.Y) local k,w=cell(g.z,p.Z)
    local d=Vector3.zero
    for a=0,1 do for b=0,1 do for c=0,1 do
        d+=F[i+a][j+b][k+c].d*((a==0 and 1-u or u)*(b==0 and 1-v or v)*(c==0 and 1-w or w))
    end end end
    return d
end
G.fieldAt=fieldAt
function G.doorFit(meta,F,side)
    local h=meta.doors and meta.doors[side]
    if not h or not h.z1 or not h.y1 or #meta.grid.x<2 or #meta.grid.y<2 or #meta.grid.z<2 then return nil end
    local top=h.y0+(h.y1-h.y0)*.62 -- the shoulder line; the window frame goes on from there
    local P={Vector3.new(h.x,h.y0,h.z),Vector3.new(h.x,top,h.z),Vector3.new(h.x,h.y0,h.z1),Vector3.new(h.x,top,h.z1)}
    local Q={} for i,p in ipairs(P) do Q[i]=p+fieldAt(meta,F,p) end
    local along,up=(Q[3]+Q[4]-Q[1]-Q[2])*.5,(Q[2]+Q[4]-Q[1]-Q[3])*.5
    if along.Magnitude<.5 or up.Magnitude<.3 then return nil end
    local Z=along.Unit
    local Y=(up-Z*up:Dot(Z)).Unit
    local from,to=(P[1]+P[2]+P[3]+P[4])*.25,(Q[1]+Q[2]+Q[3]+Q[4])*.25
    local size=Vector3.new(1,1,1) -- R81: the door keeps its size (a new size is a new picture: it blinked)
    return {cf=CFrame.fromMatrix(to,Y:Cross(Z),Y,Z),from=from,size=size,hinge=CFrame.fromMatrix(to,Y:Cross(Z),Y,Z)*CFrame.new((Vector3.new(h.x,0,h.z)-from)*size)}
end
-- a part of the door in its fitted place, and how big it is there
function G.doorPart(fit,cf,size)
    local at=fit.cf*CFrame.new((cf.Position-fit.from)*fit.size)*cf.Rotation
    local k=fit.size
    local function long(v) return Vector3.new(v.X*k.X,v.Y*k.Y,v.Z*k.Z).Magnitude end
    return at,Vector3.new(size.X*long(cf.RightVector),size.Y*long(cf.UpVector),size.Z*long(cf.LookVector))
end
-- Lamps: headlights glow at night (and stay lit glass by day), tail lights dim red, bright when braking.
-- R49: categories L (head lamp unit), J (clear front lens), R (tail lamp unit), V (red rear lens), A (indicator).
-- A lit lamp drops its texture first: Neon shows the texture, and a dark reflector texture "glowed" black.
local function lampSkin(p,keep)
    local tid=p:GetAttribute("LampTex")
    if tid==nil then
        local ok,t=pcall(function() return p.TextureID end)
        tid=ok and t or "" p:SetAttribute("LampTex",tid)
    end
    if tid=="" then return false end
    pcall(function() p.TextureID=keep and tid or "" end)
    return keep
end
function G.lamp(p,cat,on,brake)
    p.MaterialVariant=""
    local Mt=Enum.Material
    -- These source-exact authored groups have separate optical surfaces and luminous surfaces.
    -- A gray reflector housing or transparent lens never becomes a bright opaque plate at night.
if p:GetAttribute("NYDSourceOpticMap")then
p.Material=Mt.SmoothPlastic p.Color=Color3.new(1,1,1)
p.Transparency=0 p.Reflectance=.12
return
end
local lowColor=p:GetAttribute("NYDLowLampColor")
if lowColor then
local red=cat=="R"and lowColor.R>lowColor.G*1.35 and lowColor.R>lowColor.B*1.35
local lit=cat=="L"and on or red and(on or brake)
p.Material=lit and Mt.Neon or Mt.SmoothPlastic
p.Color=lit and(cat=="L"and Color3.fromRGB(255,241,222)or brake and Color3.fromRGB(255,34,38)or Color3.fromRGB(176,12,18))or lowColor
p.Transparency=0 p.Reflectance=lit and 0 or .14
return
end
    local source=p:GetAttribute("NYDOpticalRole")
    if source then
        local day=p:GetAttribute("NYDOpticalColor")
        local lit=source=="emitter" and (on or cat=="R" and brake)
        if lit then
            p.Material=Mt.Neon p.Transparency=0 p.Reflectance=0
            p.Color=cat=="L" and Color3.fromRGB(255,250,238) or brake and Color3.fromRGB(255,34,38) or Color3.fromRGB(176,12,18)
        else
            local lens=source=="lens"
            local metal=p:GetAttribute("NYDOpticalMetal")
            p.Material=lens and Mt.Glass or metal and Mt.Metal or Mt.SmoothPlastic
            p.Color=day p.Transparency=lens and p:GetAttribute("NYDOpticalTransparency") or 0
            p.Reflectance=lens and .12 or metal and .18 or .12
        end
        return
    end
    if p:GetAttribute("NYDSourceLens") then
        p.Material=Mt.Glass p.Color=cat=="J" and Color3.new(0,0,0) or Color3.fromRGB(255,0,0)
        p.Transparency=cat=="J" and 169/255 or 1-247.4/255 p.Reflectance=.12
        return -- the actual fixed lens never becomes a white neon plate
    elseif p:GetAttribute("NYDSourceEmitter") then
        local lit=on or cat=="R" and brake
        p.Material=lit and Mt.Neon or Mt.SmoothPlastic p.Transparency=0 p.Reflectance=lit and 0 or .12
        p.Color=not lit and Color3.fromRGB(5,6,8) or cat=="L" and Color3.fromRGB(175,244,255)
            or brake and Color3.fromRGB(255,34,38) or Color3.fromRGB(176,12,18)
        return
    end
    if cat=="L" or cat=="J" then
local tex=lampSkin(p,cat=="L"or not on)
if on then p.Material=Mt.Neon p.Color=tex and Color3.new(1,1,1)or Color3.fromRGB(255,250,238)p.Transparency=cat=="J"and .16 or 0 p.Reflectance=0
        elseif cat=="J" then p.Material=Mt.Glass p.Color=Color3.fromRGB(228,234,242) p.Transparency=.5 p.Reflectance=.3
        elseif tex then p.Material=Mt.SmoothPlastic p.Color=Color3.new(1,1,1) p.Transparency=0 p.Reflectance=.18
        else p.Material=Mt.Glass p.Color=Color3.fromRGB(236,240,246) p.Transparency=0 p.Reflectance=.4 end
    elseif cat=="R" or cat=="V" then
        local lit=on or brake
local tex=lampSkin(p,cat=="R"or not lit)
        if lit then
            p.Material=Mt.Neon p.Reflectance=0 p.Transparency=(cat=="V" and not brake) and .12 or 0
p.Color=tex and(brake and Color3.new(1,1,1)or Color3.fromRGB(185,185,185))or brake and Color3.fromRGB(255,34,38)or Color3.fromRGB(176,12,18)
        elseif cat=="V" then p.Material=Mt.Glass p.Color=Color3.fromRGB(150,12,18) p.Transparency=.18 p.Reflectance=.22
        elseif tex then p.Material=Mt.SmoothPlastic p.Color=Color3.new(1,1,1) p.Transparency=0 p.Reflectance=.18
        else p.Material=Mt.SmoothPlastic p.Color=Color3.fromRGB(170,16,24) p.Transparency=0 p.Reflectance=.25 end
    elseif cat=="A" then
local tex=lampSkin(p,true)
        p.Material=on and Mt.Neon or Mt.SmoothPlastic
p.Color=tex and Color3.new(1,1,1)or Color3.fromRGB(255,150,40)
    end
end
G.LAMP={L=true,J=true,R=true,V=true,A=true}
-- Glow sprites in front of the lamps (one per corner): this is what reads as "lights on" from down the street.
-- Resolve a server-confirmed impact against this client's actual moving skin.
-- Only exterior parts are queried, for the duration of a synchronous cast.
-- R75: a flat picture on the panel itself, turned with it. Before, it was a round badge that always looked at the camera.
local HOLE={metal="rbxassetid://79151789635611",glass="rbxassetid://113749462923074"}
local function scar(p,point,normal,glass,size)
    local w=(size or 1)*(glass and 1.7+math.random()*.7 or .33+math.random()*.08)
    local q=Instance.new("Part") q.Name="NYDImpact" q.Anchored=true q.CanCollide=false q.CanTouch=false q.CanQuery=false q.CastShadow=false
    q.Transparency=1 q.Size=Vector3.new(w,w,.012)
    local up=math.abs(normal.Y)>.95 and Vector3.xAxis or Vector3.yAxis
    q.CFrame=CFrame.lookAt(point+normal*.022,point+normal,up)*CFrame.Angles(0,0,math.random()*6.28)
    for i=1,glass and 2 or 1 do
        local d=Instance.new("Decal") d.Face=i==1 and Enum.NormalId.Front or Enum.NormalId.Back d.Texture=glass and HOLE.glass or HOLE.metal d.ZIndex=2 d.Parent=q
    end
    q.Parent=p
    return q
end
G.scar=scar
-- R67: a holed tank. Petrol drips along the way, makes a puddle under a standing car, and burns on a car that is nearly finished.
do
    local blots,turn={},0
    local function blot(at,size)
        turn=turn%26+1
        local p=blots[turn]
        if not p or not p.Parent then
            p=Instance.new("Part") p.Name="Petrol" p.Shape=Enum.PartType.Cylinder p.Anchored=true p.CanCollide=false p.CanQuery=false p.CanTouch=false p.CastShadow=false
            p.Material=Enum.Material.Glass p.Color=Color3.fromRGB(20,17,14) p.Transparency=.22 p.Reflectance=.22 p.Parent=debrisFolder() blots[turn]=p
        end
        p.Size=Vector3.new(.03,size,size*1.2) p.CFrame=at*CFrame.new(0,.045,0)*CFrame.Angles(0,math.random()*3,math.pi/2)
        return p
    end
    function G.tank(rig,v,health,dt)
        local t=rig.tankState
        local hits=v.ballistic and v.ballistic.hits or 0
        local open=G.effects~=false and (health<58 or hits>=6)
        if not open then
            if t then rig.tankState=nil rig.tank=nil if t.at then t.at:Destroy() end end
            return
        end
        local root=rig.body and rig.body.PrimaryPart
        if not root then return end
        if not t then t={gone=1e9} rig.tankState=t rig.tank=true end
        local meta=rig.skin and rig.skin.meta
        local rear=meta and meta.dims and meta.dims.rear or 7.5
        if not t.at or t.at.Parent~=root then
            t.at=Instance.new("Attachment") t.at.Name="Tank" t.at.Position=Vector3.new(1.5,.9,rear-2.2) t.at.Parent=root
            local d=Instance.new("ParticleEmitter") d.Texture="rbxasset://textures/particles/sparkles_main.dds" d.EmissionDirection=Enum.NormalId.Bottom
            d.Color=ColorSequence.new(Color3.fromRGB(150,132,84)) d.LightEmission=0 d.LightInfluence=1 d.Size=NumberSequence.new(.2,.12) d.Transparency=NumberSequence.new(.15,.5)
            d.Speed=NumberRange.new(1,2) d.Acceleration=Vector3.new(0,-30,0) d.Lifetime=NumberRange.new(.2,.32) d.Rate=(G.quality or 1)>=2 and 26 or 12 d.Parent=t.at
            t.fire=emitter(t.at,"Fire") t.smoke=emitter(t.at,"Smoke")
            t.light=Instance.new("PointLight") t.light.Color=Color3.fromRGB(255,130,40) t.light.Range=13 t.light.Brightness=0 t.light.Parent=t.at
        end
        local burning=health<26
        if t.burning~=burning then t.burning=burning t.fire.Rate=burning and 24 or 0 t.smoke.Rate=burning and 10 or 0 end
        t.light.Brightness=burning and 2+math.random()*1.4 or 0
        t.gone+=math.abs(v.speed)*dt
        local ground=CFrame.new(v.x,v.y,v.z)*CFrame.Angles(0,-v.yaw,0)*CFrame.Angles(math.atan(v.grade or 0),0,0)*CFrame.new(1.4,0,rear-2)
        if math.abs(v.speed)<2 then
            if not t.pool then t.pool=blot(ground,.5) t.r=.5 end
            if t.r<4.6 then t.r+=dt*.55 t.pool.Size=Vector3.new(.03,t.r,t.r*1.2) end
        else
            t.pool=nil
            if t.gone>(math.abs(v.speed)>90 and 13 or 6.5) then t.gone=0 blot(ground,.45+math.random()*.55) end
        end
    end
end
function G.patrolMark(rig,v,q,dir,kind,wheel)
    local skin=rig.skin
    local body=rig.body
    if not skin or not body or not body.PrimaryPart or not body.Parent then return end
    local frame=body.PrimaryPart.CFrame
    local V=Vector3.new
    local dims=skin.meta and skin.meta.dims
    local side=dims and dims.width*.5 or 3.75
    local depth=dims and math.abs(q.Z<0 and dims.front or dims.rear) or 8
    local h=dims and dims.height or 4.65
    local at=V(side*q.X,h*math.clamp(.43+.47*q.Y,.13,.86),depth*q.Z)
    local ray=frame:VectorToWorldSpace(dir)
    local entries,parts,restore={},{},{}
    local function include(p,k)
        if p and p.Parent and p.Transparency<.99 and not entries[p] then
            parts[#parts+1]=p entries[p]=k
            if not p.CanQuery then restore[#restore+1]=p p.CanQuery=true end
        end
    end
    if kind=="tyre" and rig.wheels[wheel] then
        local r=rig.wheels[wheel]
        at=V(r.side*side,r.model:GetPivot().Position.Y-frame.Position.Y,r.z)
        for _,p in ipairs(r.model:GetDescendants()) do if p:IsA("BasePart") then include(p,true) end end
    else
        for _,k in ipairs(skin.parts or {}) do
            local e=k.e
            if e and not k.gone and not e.sourceGauge and (e.cat=="P" or e.cat=="G" or e.cat=="L" or e.cat=="C" or e.cat=="M") then
                include(k.part,k)
            end
        end
    end
    if #parts==0 then return end
    local params=RaycastParams.new()
    params.FilterType=Enum.RaycastFilterType.Include
    params.FilterDescendantsInstances=parts
    local pos=frame*at
    local hit
    if kind~="tyre" and rig.kit and skin.meta then -- R98: the measured skin instead of the rough hulls
        local q,n=G.trueHit(rig.kit.name,skin.meta,at,dir)
        if q then
            local set,there=G.paneAt(skin.sets,q)
            if set and not there then for _,p in ipairs(restore) do p.CanQuery=false end return end -- through the empty frame
            local part
            for p,k in pairs(entries) do if set and k~=true and k.set==set then part=p break end end
            if not part then for p,k in pairs(entries) do if k~=true and k.e.cat~="G" then local r=k.e.cf:PointToObjectSpace(q) local s=k.e.size/2 if math.abs(r.X)<s.X+.3 and math.abs(r.Y)<s.Y+.3 and math.abs(r.Z)<s.Z+.3 then part=p break end part=part or p end end end
            if part then
                if skin.field and G.fieldAt then q+=G.fieldAt(skin.meta,skin.field,q) end
                hit={Position=frame*q,Normal=frame:VectorToWorldSpace(n),Instance=part}
            end
        end
    end
    if not hit then hit=workspace:Raycast(pos-ray*6,ray*11,params) end
    if not hit then
        local inward=frame.Position+frame.UpVector*(h*.39)-pos
        if inward.Magnitude>.01 then hit=workspace:Raycast(pos-inward.Unit*4,inward.Unit*9,params) end
    end
    for _,p in ipairs(restore) do p.CanQuery=false end
    if not hit then return end
    local p=hit.Instance
    local k=entries[p]
    local glass=k~=true and k.e.cat=="G"
    local loc=frame:PointToObjectSpace(hit.Position)
    local normal=frame:VectorToObjectSpace(hit.Normal)
    local marks=rig.punctures or {} rig.punctures=marks
    if #marks>=((G.quality or 1)<=1 and 7 or 16) then table.remove(marks,1):Destroy() end
    if glass then
        local zone=math.abs(normal.X)>.65 and (loc.X<0 and 2 or 3) or (loc.Z<0 and 1 or 4)
        -- R81: the pane that is cracked or gone is another finished piece (module Dents), the body does not blink under fire
        local set=k.set
        k.shots=(k.shots or 0)+1
        if set and set.zone~=1 and k.shots>=(G.paneHold and G.paneHold() or 2) then
            if skin.dmg then skin.dmg.glass[zone]=2 end
            G.turnTo(set,"gone",body) k.gone=true k.broken=true
            for _,d in ipairs(p:GetChildren()) do if d.Name=="NYDImpact" then d:Destroy() end end
            G.shards(frame,loc,normal,frame.LookVector*v.speed,p.Color,.19,true)
            return
        elseif set and set.zone==1 and k.shots>=(G.paneHold and G.paneHold() or 2) and set.cur=="whole" and G.turnTo(set,"cracked",body) then k.part=set.parts.cracked end
        if skin.dmg then skin.dmg.glass[zone]=math.max(1,skin.dmg.glass[zone] or 0) end
    end
    marks[#marks+1]=scar(p,hit.Position,hit.Normal,glass,glass and .8 or 1.15) G.glideForget(body)
    if G.effects~=false and (G.quality or 1)>=2 then
        local spark=Instance.new("ParticleEmitter")
        spark.Texture="rbxasset://textures/particles/sparkles_main.dds"
        spark.Rate=0 spark.Speed=NumberRange.new(4,11) spark.Lifetime=NumberRange.new(.07,.17)
        spark.SpreadAngle=Vector2.new(160,160) spark.Size=NumberSequence.new(.18,0)
        spark.Color=ColorSequence.new(glass and Color3.fromRGB(175,213,238) or Color3.fromRGB(255,195,103))
        spark.LightEmission=.85 spark.Parent=marks[#marks] spark:Emit(2+G.quality)
        game:GetService("Debris"):AddItem(spark,.34)
    end
end

function G.lampGlow(root,meta)
    local L=meta and meta.lamps
    if not L or not root then return nil end
    local out={head={},tail={}}
    local function sprite(at,color,size,list)
        local a=Instance.new("Attachment") a.Name="LampGlow" a.Position=at a.Parent=root
        local gui=Instance.new("BillboardGui")
        gui.Size=UDim2.fromScale(size,size) gui.LightInfluence=0 gui.MaxDistance=420 gui.Enabled=false gui.Adornee=a gui.StudsOffset=Vector3.new(0,0,.55) -- a little towards the eye: the edge of a wing does not cut it
        local img=Instance.new("ImageLabel")
        img.BackgroundTransparency=1 img.Size=UDim2.fromScale(1,1) img.Image="rbxassetid://112338912329081" img.ImageColor3=color
        img.ImageTransparency=.12 img.Parent=gui gui.Parent=a
        list[#list+1]={gui=gui,img=img,a=a}
    end
    for _,q in ipairs({-1,1}) do
        sprite(Vector3.new(q*L.h[1],L.h[2],L.h[3]-.28),Color3.fromRGB(255,246,226),4.6,out.head)
        sprite(Vector3.new(q*L.t[1],L.t[2],L.t[3]+.22),Color3.fromRGB(255,40,36),2.8,out.tail)
    end
    if G.lampLight then G.lampLight.glow(out,root) end -- module Lamps: its size and strength follow the angle it is seen at
    return out
end
function G.setGlow(glow,on,brake,brokenL,brokenR,brokenTL,brokenTR)
    if not glow then return end
    for i,s in ipairs(glow.head) do s.gui.Enabled=on and not (i==1 and brokenL or i==2 and brokenR) end
for i,s in ipairs(glow.tail)do
s.gui.Enabled=(on or brake and G.lightsOn==true)and not(i==1 and brokenTL or i==2 and brokenTR) 
    end
    glow.braked=brake==true glow.h=nil
end
-- Invisible hull for people on foot: lower body and cabin of a parked car.
function G.hull(frame,meta,parent)
    local d=meta.dims
    local out={}
    for i,s in ipairs({{d.width*.9,d.height*.5,(d.rear-d.front)*.97,d.height*.3},{d.width*.72,d.height*.42,(d.rear-d.front)*.48,d.height*.72}}) do
        local p=Instance.new("Part")
        p.Name="CarHull" p:SetAttribute("OwnCar",true) p.Anchored=true p.CanTouch=false p.Transparency=1 p.CastShadow=false p.Size=Vector3.new(s[1],s[2],s[3])
        p.CFrame=frame*CFrame.new(0,s[4],(d.front+d.rear)/2+(i==2 and .6 or 0)) p.Parent=parent
        out[i]=p
    end
    return out
end
local function dress3(p,e,paint)
    dress(p,e,paint)
    p.Anchored=true p.CanCollide=false p.CanTouch=false p.CanQuery=false
    if e.cat=="I" then p.Reflectance=0 p.CastShadow=false end
    if e.cat=="X" then p.Color=G.color(e.color) end
    if e.cat=="N" then
        -- inner side of painted panels: the same colour in its own shadow
        p.Color=(typeof(paint)=="Color3" and paint or G.color(paint)):Lerp(Color3.new(0,0,0),.45)
        p.Material=Enum.Material.SmoothPlastic p.MaterialVariant="" p.Reflectance=0 p.CastShadow=false
    elseif e.cat=="E" then
        -- engine bay and running gear
        p.Color=G.color(e.color) p.Material=Enum.Material.Metal p.MaterialVariant="" p.Reflectance=.06 p.CastShadow=false
    elseif e.cat=="U" then
        p.Color=G.color(e.color) p.Material=Enum.Material.SmoothPlastic p.MaterialVariant="" p.Reflectance=0 p.CastShadow=false
    end
    textured(p,e)
    -- Only the actual isolated VXR caliper housing uses its tiny neutral source UV crop.
    -- Stock remains source black; paid tint is visible and original backing stays untouched.
    if e.sourceCaliper then
        local a=p:FindFirstChildOfClass("SurfaceAppearance") local color=G.color(e.sourceCaliper)
        if a then a.Color=color else p.Color=color end
    end
    if e.sourceLamp then
        p:SetAttribute("NYDOpticalRole",e.sourceLamp.kind)
        p:SetAttribute("NYDOpticalColor",G.color(e.sourceLamp.color))
        p:SetAttribute("NYDOpticalTransparency",e.sourceLamp.t or 0)
        p:SetAttribute("NYDOpticalMetal",e.sourceLamp.metal==true)
    end
if e.sourceOpticMap then p:SetAttribute("NYDSourceOpticMap",true)end
    if e.sourceLens then p:SetAttribute("NYDSourceLens",true) end
    if e.sourceEmitter then p:SetAttribute("NYDSourceEmitter",true) end
    if G.LAMP[e.cat] then G.lamp(p,e.cat,G.lightsOn==true and e.cat~="A",false) end
end
local STEAM_QUALITY={.45,.65,.85,1}
function G.importSkin3(rig,s,color,kit)
    local origin=rig.body.PrimaryPart.CFrame
    local meta=kit.meta
    local cell=cellSize(meta.grid)
    local body=kit.body
    local detailed=rig.wantSourceEngine and sourceEngine(kit) or nil
    if detailed then
        local replacement,old={},0
        for _,e in ipairs(body) do
            if e.cat=="E" and e.part.Name=="SE01_ffffff" then old+=1
            else replacement[#replacement+1]=e end
        end
        -- The original source has exactly one merged E component. Never double up the motor or remove other hardware.
        if old==1 then
            for _,e in ipairs(detailed) do replacement[#replacement+1]=e end
            body=replacement
        else detailed=nil end
    end
    local skin={alive=true,fields={},broken={},glass={},inside=false,status="SKIN3",model=s.series.." / "..kit.name,
        engineHigh=detailed~=nil,loaded=0,total=#body,pbr=0,hi=0,lod=0,v3=true,meta=meta,dents={},roof=0,torn={},doors={L={},R={}},bones={},
        heads={},tails={},open={L=0,R=0},hang={L=0,R=0}}
    skin.parts={} skin.sets={} skin.inner={} -- R81: lamps and panes with their finished looks; joints of what lies behind the paint
    rig.kitParts={}
    local nb=0
    for _,e in ipairs(body) do
        local p=e.part:Clone()
        dress3(p,e,color)
        if e.sourceEngineRole then
            -- The original palette remains visible; use actual material sheen per isolated real source assembly.
            local metal=e.sourceEngineRole=="rails" or e.sourceEngineRole=="housing" or e.sourceEngineRole=="ribs"
            p.Material=metal and Enum.Material.Metal or Enum.Material.SmoothPlastic
            p.MaterialVariant="" p.Transparency=0 p.CastShadow=false p.Reflectance=metal and .13 or .04
        end
        if G.mods and G.dressMods then G.dressMods(p,e,G.mods,s.asset) end
        p.CFrame=origin*e.cf
        local rigid=kit.rigid or G.softBody==false or e.kind=="helm" or e.kind=="door" or e.caliperCorner~=nil or e.rigid -- R81: doors never had a skeleton in any of the files
        -- A skinned source surface still needs its true named rest lattice in rigid mode.
        -- Retain the renderer's skeleton, not a deformation record. Never expand this to the legacy fleet.
local rest=rigid and p.HasSkinnedMesh
        local list=(not rigid or rest) and partBones(p,e,origin,meta.grid,cell,e.sourceEngineScale or kit.scale) or {}
        if rigid then
            if not rest then for _,d in ipairs(p:GetDescendants()) do if d:IsA("Bone") then d:Destroy() end end end
            list={}
        end
        nb=nb+#list
        p.Parent=rig.body
        local rec={part=p,e=e,cf=e.cf,size=e.size,bones=list}
        if e.caliperCorner then
            skin.calipers=skin.calipers or {}
            local list=skin.calipers[e.caliperCorner] or {} skin.calipers[e.caliperCorner]=list
            list[#list+1]=rec
        end
        if e.cat=="G" and not e.sourceGauge then table.insert(skin.glass,p) end
        if e.cat=="R" or e.cat=="V" then table.insert(rig.brakes,p) table.insert(skin.tails,rec) end
        if e.cat=="L" or e.cat=="J" then table.insert(skin.heads,rec) end
        if e.kind=="door" then table.insert(skin.doors[e.side],rec) end
        if e.kind=="helm" then skin.helm=skin.helm or {} table.insert(skin.helm,rec) end
        table.insert(skin.parts,rec)
        for _,b in ipairs(list) do table.insert(G.INNER and G.INNER[e.cat] and skin.inner or skin.bones,b) end
        rig.kitParts[p]=true
        local set
        if G.lampSet and e.cat~="A" and G.LAMP[e.cat] then set=G.lampSet(p,e,list,rig.body)
        elseif G.paneSet and e.cat=="G" and not e.sourceGauge then set=G.paneSet(p,e,list,rig.body,e.kind~="door") end
        if set then
            set.rec=rec rec.set=set skin.sets[#skin.sets+1]=set
            for _,b in ipairs(set.bones) do skin.bones[#skin.bones+1]=b end
            for _,q in pairs(set.parts) do rig.kitParts[q]=true if set.kind=="pane" and q~=p then table.insert(skin.glass,q) end end
        end
        skin.loaded=skin.loaded+1
    end
    skin.hi=skin.loaded skin.paint=meta.livery and G.color(meta.livery) or color
    skin.front=meta.dims.front
    -- where the real headlamps sit (front-most lamp lens on each side)
    skin.headPos={}
    if meta.lamps then
        local h=meta.lamps.h
        skin.headPos.L=Vector3.new(-h[1],h[2],h[3]) skin.headPos.R=Vector3.new(h[1],h[2],h[3])
    end
    for _,k in ipairs(skin.parts) do
        local c=k.cf.Position
        if not meta.lamps and k.e.cat=="L" and c.Z<0 then
            local side=c.X<0 and "L" or "R"
            local cur=skin.headPos[side]
            local at=Vector3.new(c.X,c.Y,c.Z-k.size.Z/2)
            if not cur or at.Z<cur.Z then skin.headPos[side]=at end
        end
    end
    skin.status=string.format("SKIN3 %d", nb)
    G.skinBones=nb
    -- R44 damage state (read by the damage list in the HUD) and panel extents for hanging/popped panels
    skin.dmg={glass={},airbag=false,steam=0,hangP={},scratched=0}
    skin.panelBox={}
    for _,k in ipairs(skin.parts) do
        local code=k.e.panel
        if code then
            local c,h=k.cf.Position,k.size*.5
            local b=skin.panelBox[code]
            if not b then b={lo=c-h,hi=c+h,list={}} skin.panelBox[code]=b end
            b.lo=Vector3.new(math.min(b.lo.X,c.X-h.X),math.min(b.lo.Y,c.Y-h.Y),math.min(b.lo.Z,c.Z-h.Z))
            b.hi=Vector3.new(math.max(b.hi.X,c.X+h.X),math.max(b.hi.Y,c.Y+h.Y),math.max(b.hi.Z,c.Z+h.Z))
            table.insert(b.list,k)
        end
    end
    function skin:camera(inside)
        self.inside=inside
        if meta.glazing then
            -- Preserve distinct tint from the actual driver's eyes without an opaque road view.
            -- Roblox effective transparency = T + (1-T)*LocalTransparencyModifier.
            -- Outside uses the original paid T.
            for _,k in ipairs(self.parts) do if k.e.cat=="G" and k.part.Parent then
                local p,g=k.part,k.e.sourceGlass
                if inside and g and p.Transparency<1 then
                    local ratio=math.clamp(p.Transparency/g.transparency,0,1)
                    local visible=.64+.26*ratio -- R80: stock .90, the pane has to be seen
                    p.LocalTransparencyModifier=math.clamp((visible-p.Transparency)/(1-p.Transparency),0,1)
                elseif inside and k.e.sourceGauge then p.LocalTransparencyModifier=0
                else p.LocalTransparencyModifier=inside and (g and 0 or 1) or 0 end
            end end
        else
            for _,g in ipairs(self.glass) do if g.Parent then g.LocalTransparencyModifier=inside and 1 or 0 end end
        end
    end
    -- R65: on the stationary garage preview only, the *actual* rear service cover (paint, glass and
    -- trim together) rotates on its measured front edge. This does not touch damage/ownership or tear rules.
    function skin:inspectEngine(open,dt,instant)
        local b=self.panelBox.TK
        if kit.name~="r63_sirocco_v3" or not b or not rig.body.PrimaryPart or self.struck or self.torn.TK then return false end
        local current=self.engineAngle or 0
        local want=open and .90 or 0
        local angle=instant and want or current+(want-current)*math.clamp((dt or 0)*11,0,1)
        if math.abs(angle-want)<.002 then angle=want end
        if angle~=current then
            local frame=rig.body.PrimaryPart.CFrame
            local pivot=CFrame.new(0,b.hi.Y,b.lo.Z)
            local turn=pivot*CFrame.Angles(-angle,0,0)*pivot:Inverse()
            for _,k in ipairs(b.list) do if not k.gone and k.part.Parent==rig.body then k.part.CFrame=frame*turn*k.cf end end
            self.engineAngle=angle
            if G.glideForget then G.glideForget(rig.body) end
        end
        return true
    end
    -- Doors -----------------------------------------------------------------------------------------------------
    function skin:poseDoor(side)
        if meta.doorStatic then return end -- source panels, no unsupported/clipping hinge animation
        local h=meta.doors and meta.doors[side]
        if not h or not rig.body.PrimaryPart then return end
        local a=math.max(self.open[side],self.hang[side])
        local ang=side=="L" and -a or a
        local hinge=CFrame.new(h.x,0,h.z)
        local frame=rig.body.PrimaryPart.CFrame
        if self.torn["D"..side] then frame=frame*CFrame.new(0,-70,0) end -- R96: it lies on the road (its copy); the door itself waits under the car
        local sag=CFrame.Angles(0,0,(side=="L" and 1 or -1)*self.hang[side]*.12)
        local fit=self.fit and self.fit[side]
        if fit then hinge=fit.hinge end
        for _,k in ipairs(self.doors[side]) do
            if k.part.Parent==rig.body and not k.gone then
                local rest=k.cf
                if fit then local size rest,size=G.doorPart(fit,k.cf,k.size) if (k.part.Size-size).Magnitude>.004 then k.part.Size=size end end
                k.part.CFrame=frame*hinge*CFrame.Angles(0,ang,0)*sag*hinge:Inverse()*rest
            end
        end
    end
    -- Swing the driver's door open and shut again (getting in or out).
    function skin:swingDoor(side)
        side=side or "L"
        if meta.doorStatic or not meta.doors or not meta.doors[side] or self.swinging then return end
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
    -- Radiator leak: thin, light-reactive vapor rather than an overbright solid white cloud.
    function skin:steam(v)
        local hitHeat=v.ballistic and math.min(.82,v.ballistic.motor*.16) or 0
        local leak=math.clamp(math.max(v.radiator or 0,hitHeat),0,1)
        if leak<.3 or G.effects==false then
            self.dmg.steam=0
            local e=self.steamFx
            if e and e.Enabled then e.Rate=0 e.Enabled=false e:Clear() end
            return
        end
        self.dmg.steam=leak
        if not self.steamFx then
            local root=rig.body.PrimaryPart
            if not root then return end
            local a=Instance.new("Attachment")
            a.Name="Radiator steam"
            local rear=hitHeat>=.3 and (s.asset=="r63_velaro" or s.asset=="r63_sirocco" or s.name=="ORBIT" or s.name=="VETRA")
            a.Position=Vector3.new(0,meta.dims.rad*1.7,rear and meta.dims.rear-1.6 or meta.dims.front+1.25)
            a.Parent=root
            local e=Instance.new("ParticleEmitter")
            e.Texture="rbxasset://textures/particles/smoke_main.dds"
            e.Color=ColorSequence.new(Color3.fromRGB(199,203,207),Color3.fromRGB(154,159,165))
            e.LightEmission=0 e.LightInfluence=1
            e.Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,.7),NumberSequenceKeypoint.new(.4,.78),NumberSequenceKeypoint.new(1,1)})
            e.Size=NumberSequence.new({NumberSequenceKeypoint.new(0,.55),NumberSequenceKeypoint.new(1,3.2)})
            e.Lifetime=NumberRange.new(.8,1.55)
            e.Speed=NumberRange.new(2,4.2)
            e.SpreadAngle=Vector2.new(22,22)
            e.EmissionDirection=Enum.NormalId.Top
            e.Acceleration=Vector3.new(0,1.8,0)
            e.Drag=1.7
            e.Parent=a
            self.steamFx=e
        end
        local rate=math.floor((3+10*leak)*STEAM_QUALITY[G.quality or 3])
        if self.steamFx.Rate~=rate then self.steamFx.Rate=rate end
        if not self.steamFx.Enabled then self.steamFx.Enabled=true end
    end
    -- Airbags: a hard frontal hit fires the driver's (in the steering wheel) and the passenger's (in the dash).
    function skin:airbags(v,frame)
        local hit=v.hit
        if self.dmg.airbag or not hit or hit.side or (hit.f or 1)<=0 then return end
        if (hit.power or 0)<64 or (v.front or 0)<.3 then return end
        self.dmg.airbag=true
        local root=rig.body
        local wheel=rig.steerCF or CFrame.new(-1.2,meta.dims.height*.55,(meta.doors and meta.doors.L and meta.doors.L.z or -2)+.9)
        local st=meta.steer
        if st then
            -- the real wheel: the bag comes out of its hub towards the driver
            local c,n=Vector3.new(st.c[1],st.c[2],st.c[3]),Vector3.new(st.n[1],st.n[2],st.n[3])
            wheel=CFrame.lookAt(c,c-n)*CFrame.new(0,0,-.08)
        end
        local spots={wheel*CFrame.new(0,0,.55),CFrame.new(-wheel.Position.X,wheel.Position.Y+.2,wheel.Position.Z-.2)}
        for i,cf in ipairs(spots) do
            local bag=Instance.new("Part")
            bag.Name="Airbag" bag.Anchored=true bag.CanCollide=false bag.CanQuery=false bag.CanTouch=false bag.CastShadow=false
            bag.Material=Enum.Material.SmoothPlastic bag.Color=Color3.fromRGB(236,235,231)
            local full=i==1 and Vector3.new(1.35,1.25,.8) or Vector3.new(1.9,1.4,1.05)
            bag.Size=full*.15
            local mesh=Instance.new("SpecialMesh") mesh.MeshType=Enum.MeshType.Sphere mesh.Parent=bag
            bag.CFrame=frame*cf
            bag.Parent=debrisFolder() -- R81: a new piece in the model of the body made the whole body blink
            task.spawn(function() while bag.Parent and root.PrimaryPart and root.Parent do bag.CFrame=root.PrimaryPart.CFrame*cf task.wait() end if bag.Parent then bag:Destroy() end end)
            pcall(function()
                local TS=game:GetService("TweenService")
                local t=TS:Create(bag,TweenInfo.new(.07,Enum.EasingStyle.Quad,Enum.EasingDirection.Out),{Size=full})
                t:Play()
                -- R96: like a real one: full for a moment, limp within a second, out of the way of the eyes after two
                task.delay(.4,function()
                    if bag.Parent then TS:Create(bag,TweenInfo.new(.8,Enum.EasingStyle.Quad,Enum.EasingDirection.Out),{Size=full*Vector3.new(.7,.42,.3)}):Play() end
                end)
                task.delay(i==1 and 2 or 5,function() if bag.Parent then bag:Destroy() end end)
            end)
        end
    end
    -- Crash ------------------------------------------------------------------------------------------------------
    function skin:apply(v,D) return G.ownCrash(self,rig,v,D) end -- R81: module Dents
    function skin:lights(on,brake) G.ownLamps(self,rig,on,brake) end
    function skin:release() self.alive=false end
    function skin:polish() self.lod=0 end
    return skin
end
-- Traffic body from a v3 kit: real size (skinned parts cannot be rescaled), a driver at the wheel, bones ready
-- for dents. G.trafficCrush bends it from the six damage channels; G.trafficReset straightens it again.
G.trafficSkins=G.trafficSkins or setmetatable({},{__mode="k"})
function G.trafficModel3(name,paint,driver,mods,buildSlice)
    if buildSlice and buildSlice()==false then return nil end
    local kit=G.kit3(name)
    if not kit then return nil end
    local m=G.root(nil,"Traffic")
    local asset=name:sub(1,-4)
    m:SetAttribute("Kit",name)
    local color=G.color(paint)
    local origin=m.PrimaryPart and m.PrimaryPart.CFrame or CFrame.identity
    local cell=cellSize(kit.meta.grid)
    local rec={bones={},inner={},meta=kit.meta,dents={},sets={},doors={L={},R={}},paint=kit.meta.livery and G.color(kit.meta.livery) or color}
    local calipers={}
    for _,e in ipairs(kit.body) do
        if buildSlice then
            if buildSlice()==false then m:Destroy() return nil end
        elseif G.slice then G.slice() end -- existing background traffic builder
        local p=e.part:Clone()
        dress3(p,e,color)
        if mods and G.dressMods then G.dressMods(p,e,mods,asset) end
        p.CFrame=origin*e.cf
        local rigid=kit.rigid or G.softBody==false or e.kind=="helm" or e.kind=="door" or e.caliperCorner~=nil or e.rigid -- R81: doors never had a skeleton in any of the files
local rest=rigid and p.HasSkinnedMesh
        local list,canceled
        if not rigid or rest then list,canceled=partBones(p,e,origin,kit.meta.grid,cell,kit.scale,buildSlice) else list={} end
        if canceled then p:Destroy() m:Destroy() return nil end
        if rigid then
            if not rest then for _,d in ipairs(p:GetDescendants()) do if d:IsA("Bone") then d:Destroy() end end end
            list={}
        end
        for _,b in ipairs(list) do table.insert(G.INNER and G.INNER[e.cat] and rec.inner or rec.bones,b) end
        p.CastShadow=e.cat=="P" or e.cat=="K" or e.cat=="X"
        if e.panel then p:SetAttribute("Panel",e.panel) end
        if e.cat=="G" then p:SetAttribute("Glass",true) end
        if G.LAMP[e.cat] and e.cat~="A" then p:SetAttribute("Lamp",e.cat) end
        if e.kind=="door" then table.insert(rec.doors[e.side],{part=p,cf=e.cf,size=e.size}) end
        if e.caliperCorner then calipers[#calipers+1]={part=p,cf=e.cf,corner=e.caliperCorner} end
        p.CanQuery=true
        p.CanCollide=e.cat=="P" or e.cat=="K" or e.cat=="X"
p.Parent=m
        local set
        if G.lampSet and G.LAMP[e.cat] and e.cat~="A" then set=G.lampSet(p,e,list,m)
        elseif G.paneSet and e.cat=="G" and not e.sourceGauge then set=G.paneSet(p,e,list,m) end
        if set then rec.sets[#rec.sets+1]=set for _,b in ipairs(set.bones) do rec.bones[#rec.bones+1]=b end if e.kind=="door" then local l=rec.doors[e.side] l[#l].set=set end end
    end
    local made={}
    for corner,list in pairs(kit.wheels) do
        for _,e in ipairs(list) do
            if buildSlice and buildSlice()==false then m:Destroy() return nil end
            local p=e.part:Clone()
            dress(p,e,Color3.new(1,1,1))
            if mods and G.dressMods then G.dressMods(p,e,mods,asset) end
            p.CFrame=origin*e.cf
            p.CanQuery=true p.CanCollide=false
p.Parent=m
            made[#made+1]={part=p,cf=e.cf,size=e.size or p.Size,corner=corner}
        end
    end
    G.wheelsOf(m,made,calipers)
    if driver~=false then
local d=kit.meta.doors and kit.meta.doors.L local dim=kit.meta.dims local st=kit.meta.steer
local x=d and d.x*.45 or -dim.width*.18
local z=d and d.z+(d.z1-d.z)*.30 or -1.7
local y=d and d.y0+(d.y1-d.y0)*.47 or dim.height*.52
local wheel=st and Vector3.new(st.c[1],st.c[2],st.c[3])or Vector3.new(x,y,z)
local exact=st~=nil
if not exact then for _,e in ipairs(kit.body)do if e.kind=="helm"then wheel=e.cf.Position exact=true break end end end
m:SetAttribute("NYDDriverDims",Vector3.new(dim.width,dim.height,dim.rear-dim.front))
m:SetAttribute("NYDDriverWheel",wheel)
m:SetAttribute("NYDDriverRadius",st and st.r or .64)
m:SetAttribute("NYDDriverSeatZ",kit.meta.driverSeat and kit.meta.driverSeat.z or wheel.Z+math.clamp(dim.height*.31,1.25,1.7))
m:SetAttribute("NYDDriverWheelMeasured",exact)
    end
    if buildSlice and buildSlice()==false then m:Destroy() return nil end
    G.trafficSkins[m]=rec
    return m
end
-- R67: MeshPart.RenderFidelity has no write permission for scripts of a live game (an error every frame); level of detail is left to the engine.
-- Swing a street car's front doors (police getting out, a driver pulled out of the car).
function G.trafficDoor(obj,side,angle)
    local rec=G.trafficSkins[obj]
    local h=rec and rec.meta.doors and rec.meta.doors[side]
    if not h or not obj.PrimaryPart or rec.meta.doorStatic then return end
    local hinge=CFrame.new(h.x,0,h.z)
    local frame=obj:GetPivot()
    if rec.lost and rec.lost[side] then frame=frame*CFrame.new(0,-70,0) end
    local a=side=="L" and -angle or angle
    rec.angle=rec.angle or {} rec.angle[side]=angle
    local fit=rec.fit and rec.fit[side]
    if fit then hinge=fit.hinge end
    for _,k in ipairs(rec.doors[side]) do
        if k.part.Parent==obj and not (k.set and k.set.cur=="gone") then
            local rest=k.cf
            if fit then local size rest,size=G.doorPart(fit,k.cf,k.size) if (k.part.Size-size).Magnitude>.004 then k.part.Size=size end end
            k.part.CFrame=frame*hinge*CFrame.Angles(0,a,0)*hinge:Inverse()*rest
        end
    end
end
function G.trafficLamps(obj,on,brake)
    local rec=G.trafficSkins[obj]
    local truck=not rec and trucks[obj]
    if truck then
        for _,p in ipairs(truck.lamps) do if p.Parent==obj and not p:GetAttribute("Torn") then G.lamp(p,p:GetAttribute("Lamp"),on,brake) end end
        if (G.quality or 2)>=2 then
            truck.glow=truck.glow or G.lampGlow(obj.PrimaryPart,truck.meta) G.setGlow(truck.glow,on,brake)
            if G.lampLight then G.lampLight.street(G,obj,truck,on,truck.meta) end
        end
        return
    end
if not rec then
for _,p in ipairs(obj:GetChildren())do
local cat=p:GetAttribute("Lamp")
if cat and not p:GetAttribute("Torn")then G.lamp(p,cat,on,brake)end
end
return
end
    local hl,hr,tl,tr=G.lampSets(obj,rec,on,brake)
    local front=hl or hr
    if not rec.glow and (G.quality or 2)>=2 then rec.glow=G.lampGlow(obj.PrimaryPart,rec.meta) end
G.setGlow(rec.glow,on,brake,not hl,not hr,not tl,not tr)
if G.lampLight then G.lampLight.street(G,obj,rec,on and front and not rec.over,rec.meta)end
        local beam=rec.beam
if front and on and(G.quality or 2)>=3 and not beam then
            beam=Instance.new("SpotLight") beam.Face=Enum.NormalId.Front beam.Range=56 beam.Angle=62 beam.Brightness=1.7
            beam.Color=Color3.fromRGB(255,240,214) beam.Shadows=false
            local holder=obj.PrimaryPart
            local a=Instance.new("Attachment") a.Name="Beam"
            a.CFrame=holder.CFrame:ToObjectSpace(obj:GetPivot()*CFrame.new(0,rec.meta.dims.height*.32+1.1,rec.meta.dims.front-.6)*CFrame.Angles(-.04,0,0))
            a.Parent=holder beam.Parent=a
            rec.beam=beam
elseif beam then beam.Enabled=front and on and(G.quality or 2)>=3 end
end

return G
