-- R144: the people of the story in clothes of their own: Vince, his friends and the ten on the list. Suits are pictures drawn by
-- tools/fashion/suits.py (the same ones hang in CARDINAL & CROWE), hats, caps and the coat over the shoulders are meshes of
-- tools/fashion/castkit.py. The server builds the figures once and lays them on a shelf; every device takes its copies from there.
local Cast={}
local C,V=CFrame.new,Vector3.new
local function rgb(h) return Color3.fromRGB(math.floor(h/65536)%256,math.floor(h/256)%256,h%256) end
Cast.KIT={"r144_cast",92011283767005}
Cast.SUITS={ -- jacket, trousers
    graphite={92858878502841,77291850622930},midnight={133101502908913,82172147266042},check={74440022524001,111446146635517},chester={131592769408333,126348842450144},
    tux={113460606116253,119252431653735},ivory={78806249874769,119252431653735},marine={136637743362343,90136355822088},don={85362572213475,139349182587028},
    velvet={108455582965452,119252431653735},violet={101011312720982,96255507166850},neon={97088266225954,114003681496183},general={117326059508850,138303645436501},royal={74667364139750,95752971388896},
    rider={86727358786661,74875885529885}, -- the leather of STERLING SAINTS
}
-- Roblox's own bodies: smooth shoulders and legs that every classic suit fits, and a head with a real face
local MAN={Head=71693744825093,Torso=86500008,LeftArm=86500054,RightArm=86500036,LeftLeg=86500064,RightLeg=86500078}
local LADY={Head=15093243863,Torso=86499666,LeftArm=86499716,RightArm=86499698,LeftLeg=86499753,RightLeg=86499793}
local SHORT,SLICK,BEARD,BOB,LONG="2490665888","65941340","12795989885","2492675286","3814481268"
-- hair={id,colour or nil for its own}, hat/cap/coat/fur/glasses/chain: pieces, w and h: how broad and how tall
Cast.LIST={
    {id="Vince",suit="midnight",skin=0xD9A684,hair={{SHORT,0x241C18}},w=.96,h=.97},
    {id="Big",suit="don",skin=0x6E4530,hair={{BEARD,0x17120F}},glasses={0x0B0C0E,0x15171C},w=1.16,h=1.02,chain=0xE2B65A},
    {id="Kosta",suit="check",skin=0xD2A07A,hair={{SHORT,0x3A2A20},{BEARD,0x3A2A20}},w=.98,h=.95},
    {id="Voss",suit="velvet",skin=0xE2B99A,hair={{SLICK,0xA9ACB2}},w=1,h=.99,coat={0x17181C,0x6A1230}},
    {id="Tommy",suit="check",skin=0xE0AE88,hat={0x4A3222,0xD8A23C},w=.9,h=.92},
    {id="Lou",lady=true,suit="velvet",skin=0xEBC3A2,hair={{BOB,0x1B1516}},hat={0x5A1028,0x17171B},coat={0x17171B,0x6A1230},fur=0x2A2326,w=.95,h=.97,chain=0xE2B65A},
    {id="Klaxon",suit="rider",skin=0xC98F66,hair={{SHORT,0xC8401E}},glasses={0xE0622E,0x15171C},w=.94,h=.95},
    {id="Gus",suit="graphite",skin=0xD9A27C,hair={{BEARD,0x6A4632}},cap={0x2A2F2A,0x17181A,0x0C0D10,0xB9BCC2},w=1.18,h=.98},
    {id="Blik",lady=true,suit="violet",skin=0xF0CDB0,hair={{LONG,0x2A1B3D}},glasses={0x4A2A72,0xE2B65A},w=.94,h=1,chain=0xE2B65A},
    {id="Rif",suit="marine",skin=0xB97F5C,hair={{BEARD,0xB9BCC2}},cap={0xF1EFE8,0x16181F,0x0C0D10,0xD8B25A},w=1.06,h=1},
    {id="Neon",lady=true,suit="neon",skin=0xD9B79C,hair={{BOB,0x37D8D2}},glasses={0x0E3A3C,0x37D8D2},w=.92,h=1},
    {id="Holt",suit="general",skin=0xD6A483,cap={0x3D4630,0x23281B,0x0C0D10,0xD8B25A},glasses={0x16181A,0xB9BCC2},w=1.12,h=1.03,coat={0x333B28,0x8A2430}},
    {id="Cross",suit="chester",skin=0xE8C3A4,hair={{SHORT,0xC4C8CC}},glasses={0xAFC6D2,0xE2B65A},w=.92,h=.98,chain=nil},
    {id="King",suit="royal",skin=0xD9A684,hair={{SLICK,0xF1EFE8}},glasses={0x0B0C0E,0xE2B65A},coat={0xECE6D6,0xB08A3C},fur=0xF6F2E8,chain=0xF0CF7A,w=1.08,h=1.04},
}
Cast.byId={} for _,q in ipairs(Cast.LIST) do Cast.byId[q.id]=q end
-- a suit on a body: shirt and trousers of the picture. Nothing happens while the suit has no picture.
function Cast.dress(m,suit)
    local s=Cast.SUITS[suit] if not s or not s[1] or s[1]<=0 then return false end
    for _,o in ipairs(m:GetChildren()) do if o:IsA("ShirtGraphic") then o:Destroy() end end
    for i,class in ipairs({"Shirt","Pants"}) do if (s[i] or 0)>0 then
        local o=m:FindFirstChildOfClass(class) if not o then o=Instance.new(class) o.Parent=m end
        o[class.."Template"]="rbxassetid://"..s[i] o.Color3=Color3.new(1,1,1)
    end end
    return true
end
function Cast.kit()
    local s=game:GetService("ReplicatedStorage"):FindFirstChild("NYDAssets") local src=s and s:FindFirstChild(Cast.KIT[1]) local ref=src and src:FindFirstChild("REF",true)
    return ref and ref.Size.X>0 and src or nil,ref
end
-- meshes of a kit for a box: at (its middle), size, tones by the first letter of the name of a mesh
function Cast.pieces(parent,src,ref,base,at,size,tones,anchored)
    local k,turn,n=.2/ref.Size.X,CFrame.Angles(0,math.pi,0),0
    for _,q in ipairs(src:GetDescendants()) do if q:IsA("MeshPart") and q~=ref then
        local t=tones[q.Name:sub(1,1)]
        if t then
            local r=turn*ref.CFrame:ToObjectSpace(q.CFrame) local p=q:Clone() p:ClearAllChildren()
            p.Size=q.Size*k*size p.CFrame=at*C(r.Position*k*size)*r.Rotation p.Name="Atelier" p.Color=rgb(type(t)=="table" and t[1] or t) p.Material=type(t)=="table" and t[2] or Enum.Material.Fabric p.TextureID=""
            p.CanCollide=false p.CanTouch=false p.CanQuery=false p.Massless=true p.CastShadow=false p.Anchored=anchored==true
            if not anchored then local w=Instance.new("WeldConstraint") w.Part0=base w.Part1=p w.Parent=p end
            p.Parent=parent n+=1
        end
    end end
    return n
end
local Metal,Smooth=Enum.Material.Metal,Enum.Material.SmoothPlastic
-- the boxes of a head: a head of Roblox carries its neck and ears in its size, so they are measured from the crown and the face
function Cast.head(h,lady)
    local top=h:FindFirstChild("HatAttachment") local y=top and top.Position.Y or h.Size.Y*.5 local u=h.Size
    if lady then return h.CFrame*C(0,y-.52*u.Y,0),V(u.X*1.12,u.Y*1.0,u.Z*1.06),h.CFrame*C(0,y-.67*u.Y,0),V(u.X*.86,u.Y*1.0,u.Z*.90) end
    return h.CFrame*C(0,y-.46*u.Y,.01),V(u.X*1.0,u.Y*.78,u.Z*.95),h.CFrame*C(0,y-.53*u.Y,0),V(u.X*.93,u.Y*.88,u.Z*1.0)
end
-- what he wears besides the suit; needs the kits of the shelf, so it comes when they have arrived
function Cast.adorn(m,q,B,light) -- light: without the coat, for somebody who fights
    local h,u=m:FindFirstChild("Head"),m:FindFirstChild("UpperTorso") if not h or not u then return 0 end local n=0
    local hatAt,hatSize,eyeAt,eyeSize=Cast.head(h,q.lady) local src,ref=Cast.kit()
    if src then
        if q.hat then n+=Cast.pieces(m,src,ref,h,hatAt,hatSize,{H=q.hat[1],J=q.hat[2]}) end
        if q.cap then n+=Cast.pieces(m,src,ref,h,hatAt,hatSize,{Q=q.cap[1],R=q.cap[2],Z={q.cap[3],Smooth},E={q.cap[4],Metal}}) end
        if q.coat and not light then n+=Cast.pieces(m,src,ref,u,u.CFrame,u.Size,{G=q.coat[1],U=q.coat[2],Y=q.fur}) end
    end
    local wear,wref=B.wearSource()
    if wear then
        if q.glasses then n+=Cast.pieces(m,wear,wref,h,eyeAt,eyeSize,{F={q.glasses[2],q.glasses[2]~=0x15171C and Metal or Smooth},L={q.glasses[1],Smooth}}) end
        if q.chain then n+=Cast.pieces(m,wear,wref,u,u.CFrame,u.Size*1.03,{N={q.chain,Metal}}) end
    end
    return n
end
function Cast.build(q)
    local players=game:GetService("Players") local d=Instance.new("HumanoidDescription") local skin=rgb(q.skin)
    d.HeadColor=skin d.LeftArmColor=skin d.RightArmColor=skin d.TorsoColor=rgb(0x1B1D22) d.LeftLegColor=d.TorsoColor d.RightLegColor=d.TorsoColor
    d.BodyTypeScale=.65 d.ProportionScale=0 d.HeightScale=q.h or 1 d.WidthScale=q.w or 1 d.DepthScale=1
    for k,v in pairs(q.lady and LADY or MAN) do d[k]=v end
    local list={} for _,x in ipairs(q.hair or {}) do list[#list+1]=x[1] end d.HairAccessory=table.concat(list,",")
    local function make() return players:CreateHumanoidModelFromDescriptionAsync(d,Enum.HumanoidRigType.R15) end
    local ok,m=pcall(make)
    if not ok then d.HairAccessory="" ok,m=pcall(make) end
    if not ok then for k in pairs(MAN) do d[k]=0 end ok,m=pcall(make) end -- a plain body in the same suit
    d:Destroy()
    if not ok or not m or not m:FindFirstChild("HumanoidRootPart") then return nil end
    for _,p in ipairs(m:GetDescendants()) do
        if p:IsA("BasePart") then p.Anchored=p.Name=="HumanoidRootPart" p.CanCollide=false p.CanTouch=false
        elseif p:IsA("LuaSourceContainer") then p:Destroy() end
    end
    for _,a in ipairs(m:GetChildren()) do if a:IsA("Accessory") then
        local handle=a:FindFirstChild("Handle") local face=a.Name:find("Facial",1,true)~=nil local tone for _,x in ipairs(q.hair or {}) do if face==(x[1]==BEARD) then tone=x[2] end end
        if handle and handle:IsA("MeshPart") and tone then handle.TextureID="" for _,x in ipairs(handle:GetChildren()) do if x:IsA("SurfaceAppearance") or x:IsA("BaseWrap") then x:Destroy() end end handle.Color=rgb(tone) handle.Material=Enum.Material.Fabric end
    end end
    for _,n in ipairs({"UpperTorso","LowerTorso","LeftUpperArm","LeftLowerArm","RightUpperArm","RightLowerArm","LeftUpperLeg","LeftLowerLeg","RightUpperLeg","RightLowerLeg"}) do local p=m:FindFirstChild(n) if p and p:IsA("MeshPart") then p.TextureID="" end end
    m.PrimaryPart=m.HumanoidRootPart m.Name=q.id Cast.dress(m,q.suit) return m
end
-- server
function Cast.prepare(B)
    local rs=game:GetService("ReplicatedStorage") if rs:FindFirstChild("NYDCast") then return end
    local shelf=Instance.new("Folder") shelf.Name="NYDCast" shelf.Parent=rs
    task.spawn(function()
        for _,q in ipairs(Cast.LIST) do
            local m=Cast.build(q)
            if m then
                m.Parent=shelf
                if q.hat or q.cap or q.coat or q.glasses or q.chain then task.spawn(function()
                    local t=os.clock() while (not Cast.kit() or not B.wearSource()) and os.clock()-t<240 do task.wait(1) end
                    if m.Parent then -- a figure on a shelf keeps the places of its last moment in the world
                        m:PivotTo(C(0,2600,0)) m.Parent=workspace task.wait(.1) local ok,n=pcall(Cast.adorn,m,q,B) m.Parent=shelf m:SetAttribute("Adorned",ok and n or 0) if not ok then warn("[NYD] cast: "..q.id.." "..tostring(n)) end
                    end
                end) end
            else warn("[NYD] cast: no figure for "..q.id) end
            task.wait(.2)
        end
        shelf:SetAttribute("Ready",true)
    end)
end
-- any device: the figure of the story, nil while it is not there
function Cast.find(id) local s=game:GetService("ReplicatedStorage"):FindFirstChild("NYDCast") return s and s:FindFirstChild(id) end
return Cast
