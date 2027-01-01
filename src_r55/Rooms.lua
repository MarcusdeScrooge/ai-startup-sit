-- R86. Rooms and shop fronts whose light is painted into them (tools/rooms: light is computed there, lamp by lamp, and lies in
-- the textures). In the game such a room is lit by one even light, see Skies.lua, so it looks as computed on every device and
-- costs a phone nothing. The server raises the solid boxes at once; the picture comes when its model has arrived.
local Rooms={}
local V,C,A=Vector3.new,CFrame.new,CFrame.Angles
local Pools=require(script.Parent:WaitForChild("Pools")) -- R175
local Data=require(script.Parent:WaitForChild("RoomsData"))
for k,d in pairs(require(script.Parent:WaitForChild("RoomsMore"))) do Data[k]=d end
-- the file keeps a box that is not turned without its nine numbers, one that is turned about the vertical with its angle
for _,d in pairs(Data) do for _,k in ipairs({"solids","glass","neon"}) do for _,q in ipairs(d[k] or {}) do if not q.r then local a=q.y or 0 local c,s=math.cos(a),math.sin(a) q.r={c,0,s,0,1,0,-s,0,c} end end end end
Rooms.DATA=Data
Rooms.ASSETS={} for name,d in pairs(Data) do if (d.asset or 0)>0 then Rooms.ASSETS[#Rooms.ASSETS+1]={name,d.asset} end end
table.sort(Rooms.ASSETS,function(a,b) return a[1]>b[1] end)
local TURN=A(0,math.pi,0) -- the importer turns the content of a file half a turn
local function rgb(h) return Color3.fromHex(h) end
local function frame(e) local r=e.r return CFrame.new(e.p[1],e.p[2],e.p[3],r[1],r[2],r[3],r[4],r[5],r[6],r[7],r[8],r[9]) end
local function part(parent,cf,size,name)
    local p=Instance.new("Part") p.Name=name p.Anchored=true p.CanTouch=false p.CastShadow=false p.TopSurface=Enum.SurfaceType.Smooth p.BottomSurface=Enum.SurfaceType.Smooth
    p.Size=size p.CFrame=cf p.Parent=parent return p
end
function Rooms.mark(name,cf,key) local m=Data[name] and Data[name].marks[key] return m and cf*C(m[1],m[2],m[3])*A(0,m[4] or 0,0) end
-- the meshes of the model, set where the room stands
function Rooms.dress(model,source,cf,rest) -- rest: called between two pieces, so that a big house is not put together in one frame (R119)
    local ref=source:FindFirstChild("REF",true) if not ref or ref.Size.Y<=0 then return 0 end
    local k,n=.2/ref.Size.Y,0
    for _,q in ipairs(source:GetDescendants()) do if q:IsA("MeshPart") and q~=ref and not q.Name:find("REF",1,true) then
        if rest then rest() end local rel=ref.CFrame:ToObjectSpace(q.CFrame) local p=q:Clone()
        p.Size=q.Size*k p.CFrame=cf*TURN*C(rel.Position*k)*rel.Rotation p.Anchored=true p.CanCollide=false p.CanTouch=false p.CanQuery=false p.CastShadow=false
        p.Material=Enum.Material.SmoothPlastic p.Color=Color3.new(1,1,1) p.Reflectance=0 p.Name="Baked" p.Parent=model n+=1
    end end
    if n>0 then Pools.mark(model,source.Name,cf,Data[source.Name]) end
    return n
end
-- R179: a real pool that is set over the painted one of an older house (tools/rooms/pools179.py)
Rooms.KIT={house_isle2={"pool_isle",-6,0,-56.6},house_cedar2={"pool_cedar",-4,0,-43.4},house_azur2={"pool_azur",-8,0,-39}}
-- server: o.parent, o.ready(model) when the picture is there
function Rooms.raise(name,cf,o)
    o=o or {} local d=Data[name] assert(d,"no room "..tostring(name))
    local m=Instance.new("Model") m.Name="Room_"..name m:SetAttribute("Room",name) m.Parent=o.parent or workspace
    local solid={}
    for _,s in ipairs(d.solids) do local p=part(m,cf*frame(s),V(s.s[1],s.s[2],s.s[3]),"Solid") p.Color=Color3.fromRGB(44,42,40) p.Material=Enum.Material.SmoothPlastic solid[#solid+1]=p end
    for _,s in ipairs(d.glass) do local p=part(m,cf*frame(s),V(s.s[1],s.s[2],s.s[3]),"Pane") p.CanCollide=false p.CanQuery=false p.Color=rgb(s.c) p.Material=Enum.Material.Glass p.Transparency=s.a p.Reflectance=.04 end
    for _,s in ipairs(d.neon) do local p=part(m,cf*frame(s),V(s.s[1],s.s[2],s.s[3]),"Strip") p.CanCollide=false p.CanQuery=false p.Color=rgb(s.c) p.Material=Enum.Material.Neon end
    for _,s in ipairs(d.live) do
        local p=part(m,cf*C(s.p[1],s.p[2],s.p[3]),V(.2,.2,.2),"Lamp") p.Transparency=1 p.CanCollide=false p.CanQuery=false
        local l=Instance.new("PointLight") l.Color=rgb(s.c) l.Range=s.r l.Brightness=s.b l.Shadows=false l.Parent=p
        if s.night then l.Enabled=false game:GetService("CollectionService"):AddTag(l,"NYDNight") end
    end
    local k=Rooms.KIT[name] if k then Rooms.raise(k[1],cf*C(k[2],k[3],k[4]),{parent=m,rest=o.rest}) end -- R179
    if (d.asset or 0)>0 then task.spawn(function()
        local shelf=game:GetService("ReplicatedStorage"):WaitForChild("NYDAssets",60) local source=shelf and shelf:WaitForChild(name,900)
        if not source or not m.Parent then return end
        task.wait() local n=Rooms.dress(m,source,cf,o.rest)
        if n>0 then for _,p in ipairs(solid) do p.Transparency=1 end m:SetAttribute("Baked",n) end
        if o.ready then o.ready(m) end
    end) end
    return m
end
return Rooms
