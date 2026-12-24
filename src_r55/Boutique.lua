-- R63: walk-in boutiques. All inventory is a server-owned, persistent subset of the wallet.
-- Clothing is classic avatar UV artwork; wristwear is a licensed imported mesh, never a substitute made of parts.
local B={}
local C,V,A=CFrame.new,Vector3.new,CFrame.Angles
local M=Enum.Material
local function rgb(h) return Color3.fromRGB(math.floor(h/65536)%256,math.floor(h/256)%256,h%256) end
-- Only the reviewed Marine replacement is in this queue; OLD rejected watch assets are never loaded.
-- Insert the two actual new model IDs and enable approval only after both are moderated.
B.ASSETS={{"fashion_watch_marine",87686666163449},{"fashion_watch_marine_world",99108649850205}}
B.WATCH_APPROVED={cavalier=true}
-- Stable item IDs retain any wardrobe state. The refused draft textures are not in the catalogue.
-- Only this final five-piece capsule may be uploaded; no previous draft image IDs are accepted.
B.TEXTURES={relic_jacket=128313699630863,relic_knit=132212882548797,relic_ivory=136615313636708,relic_jeans=140524182360922,relic_trouser=111795488327643}
-- Upload is not approval. Release only entries confirmed approved in Creator Hub and actually preloaded.
B.APPROVED={relic_jacket=true,relic_knit=true,relic_ivory=true,relic_jeans=true,relic_trouser=true}
B.loadedTextures={}
B.texturesPending=0
B.WATCH={cavalier={asset="fashion_watch_marine",world="fashion_watch_marine_world",x=1.015398234889674,z=.9539634250910003}} -- reviewed Marine only
B.ITEMS={
    {id="relic_knit",shop="relic",slot="shirt",title="ONYXRITE / Nocturne",desc="Чёрное худи, серебряные кресты и круглый медальон",price=4200},
    {id="relic_jacket",shop="relic",slot="shirt",title="ONYXRITE / Reliquary",desc="Кожаная куртка с серебряной фурнитурой и готической вышивкой",price=6200},
    {id="relic_ivory",shop="relic",slot="shirt",title="ONYXRITE / Ivory Chapel",desc="Кремовый лонгслив с крупным готическим крестом",price=2800},
    {id="relic_jeans",shop="relic",slot="pants",title="ONYXRITE / Cathedral Denim",desc="Графитовый деним с вышитыми крестами и контрастными швами",price=3500},
    {id="relic_trouser",shop="relic",slot="pants",title="ONYXRITE / Night Cargo",desc="Тёмные карго с медальонами и серебряными молниями",price=3900},
    {id="cavalier",shop="time",slot="watch",title="VORSAINE / Marine 01",desc="Стальной дайвер, глубокий циферблат и точная отделка браслета",price=18500},
    {id="vertige",shop="time",slot="watch",title="VORSAINE / Calibre N.04",desc="Открытый механизм, спортивная архитектура",price=48500},
}
B.byID={}
for _,i in ipairs(B.ITEMS) do B.byID[i.id]=i end
-- Independent outfit/position mapping: three tops, two bottoms, no implicit catalogue-index pairing.
B.LOOKS={
    relic_knit={pants="relic_jeans",x=-14,y=6,z=4.7,turn=0},
    relic_jacket={pants="relic_trouser",x=14,y=6,z=4.7,turn=0},
    relic_ivory={pants="relic_jeans",x=17,y=6.7,z=20,turn=math.pi/2},
}
local cached=setmetatable({},{__mode="k"})
local function shelf() return game:GetService("ReplicatedStorage"):FindFirstChild("NYDAssets") end
function B.watchData(id,world)
    local meta=B.WATCH[id] local s=shelf() local model=meta and s and s:FindFirstChild(world and meta.world or meta.asset)
    if not model then return end
    if cached[model] then return cached[model],meta end
    -- Server sets MeshParts before parenting the source; clients can receive descendants over several frames.
    -- Do not cache a partially replicated source or accept a stale/empty asset.
    local expected=model:GetAttribute("MeshParts")
    if type(expected)~="number" or expected<1 then return end
    local actual=0
    for _,p in ipairs(model:GetDescendants()) do if p:IsA("MeshPart") then actual+=1 end end
    if actual<expected then return end
    local ref
    for _,p in ipairs(model:GetDescendants()) do if p:IsA("BasePart") and p.Name:find("REF",1,true) then ref=p break end end
    if not ref or ref.Size.X<=0 then return end
    local out={} local k=.2/ref.Size.X local turn=A(0,math.pi,0)
    for _,p in ipairs(model:GetDescendants()) do
        if p:IsA("MeshPart") and p~=ref and not p.Name:find("REF",1,true) then
            local r=turn*ref.CFrame:ToObjectSpace(p.CFrame)
            out[#out+1]={src=p,cf=C(r.Position*k)*r.Rotation,size=p.Size*k}
        end
    end
    if #out>0 and #out<=64 then cached[model]=out return out,meta end
end
function B.available(i)
    return i.slot=="watch" and B.WATCH_APPROVED[i.id]==true and B.watchData(i.id)~=nil and B.watchData(i.id,true)~=nil or i.slot~="watch" and B.APPROVED[i.id]==true and B.loadedTextures[i.id]==true
end
-- Explicit asset check: the actual ShirtTemplate/PantsTemplate (not just a positive numeric ID).
-- Run only on the four owned texture images, in parallel, outside joining/remote invocations.
local function probeTexture(i)
    local uri="rbxassetid://"..B.TEXTURES[i.id]
    local class=i.slot=="shirt" and "Shirt" or "Pants"
    local item=Instance.new(class) item[class.."Template"]=uri
    local provider=game:GetService("ContentProvider")
    local loaded=false
    local ok=pcall(function()
        provider:PreloadAsync({item},function(_,status) if status==Enum.AssetFetchStatus.Success then loaded=true end end)
        loaded=loaded or provider:GetAssetFetchStatus(uri)==Enum.AssetFetchStatus.Success
    end)
    item:Destroy()
    return ok and loaded
end
function B.checkTextures(refresh)
    for _,i in ipairs(B.ITEMS) do
        if B.APPROVED[i.id] and (B.TEXTURES[i.id] or 0)>0 then
            B.texturesPending+=1
            task.spawn(function()
                for attempt=1,2 do
                    if probeTexture(i) then B.loadedTextures[i.id]=true break end
                    task.wait(.5*attempt)
                end
                B.texturesPending-=1
                if B.loadedTextures[i.id] and refresh then refresh() end
                if not B.loadedTextures[i.id] then warn("[NYD] fashion texture unavailable",i.id) end
            end)
        end
    end
end
function B.state(pr)
    if type(pr.life)~="table" then pr.life={} end
    local old=pr.life.boutique
    if type(old)~="table" then old={} end
    local owned,equipped={},{}
    for _,i in ipairs(B.ITEMS) do
        if type(old.owned)=="table" and old.owned[i.id]==true then owned[i.id]=true end
    end
    for _,i in ipairs(B.ITEMS) do
        if owned[i.id] and type(old.equipped)=="table" and old.equipped[i.slot]==i.id then equipped[i.slot]=i.id end
    end
    local s={owned=owned,equipped=equipped} pr.life.boutique=s return s
end
function B.equipped(pr,slot)
    local id=B.state(pr).equipped[slot]
    return id and B.available(B.byID[id]) and id or nil
end
function B.watch(parent,id,base,width,depth,attach,world)
    local list,meta=B.watchData(id,world or attach~=nil)
    if not list then return end
    local scale=math.clamp(math.max(width/meta.x,depth/meta.z)*1.045,.04,12)
    local group=Instance.new("Model") group.Name="NYDWristwatch"
    group:SetAttribute("BoutiqueItem",id) group:SetAttribute("BoutiqueMeshCount",#list)
    for _,q in ipairs(list) do
        local p=q.src:Clone()
        for _,d in ipairs(p:GetDescendants()) do if not d:IsA("SurfaceAppearance") and not d:IsA("Decal") and not d:IsA("Texture") then d:Destroy() end end
        p.Size=q.size*scale p.CFrame=base*C(q.cf.Position*scale)*q.cf.Rotation
        p.Anchored=not attach p.CanCollide=false p.CanTouch=false p.CanQuery=false p.Massless=true p.CastShadow=false
        if attach then local w=Instance.new("WeldConstraint") w.Part0=attach w.Part1=p w.Parent=p end
        p.Parent=group
    end
    group.WorldPivot=base group.Parent=parent return group
end
local originals=setmetatable({},{__mode="k"})
local function occludes(a,shirt,pants)
    local k=a.AccessoryType.Name
    return shirt and (k=="TShirt" or k=="Shirt" or k=="Jacket" or k=="Sweater" or k=="DressSkirt")
        or pants and (k=="Pants" or k=="Shorts" or k=="DressSkirt")
end
local function layers(character,old,shirt,pants)
    local h=character:FindFirstChildOfClass("Humanoid") if not h then return end
    old.layers=old.layers or {}
    for _,a in ipairs(character:GetChildren()) do
        if a:IsA("Accessory") and occludes(a,shirt,pants) then
            local prior=a.Archivable a.Archivable=true local copy=a:Clone() a.Archivable=prior
            if copy then
                local weld=copy:FindFirstChild("AccessoryWeld",true) if weld then weld:Destroy() end
                old.layers[#old.layers+1]=copy a:Destroy()
            end
        end
    end
    for i=#old.layers,1,-1 do
        local a=old.layers[i]
        if not occludes(a,shirt,pants) then
            local ok=pcall(function() h:AddAccessory(a) end)
            if ok then table.remove(old.layers,i) end
        end
    end
end
local function textile(character,slot,id)
    local class=slot=="shirt" and "Shirt" or "Pants"
    local property=class.."Template"
    local obj=character:FindFirstChildOfClass(class)
    local tex=id and B.TEXTURES[id]
    if not tex or tex<=0 or not B.APPROVED[id] then return end
    if not obj then obj=Instance.new(class) obj.Name="NYD_"..class obj.Parent=character end
    local uri="rbxassetid://"..tex
    if obj[property]~=uri then obj[property]=uri end
    if obj.Color3~=Color3.new(1,1,1) then obj.Color3=Color3.new(1,1,1) end
end
function B.apply(pr,c,p,appearance)
    if not c then return end
    local old=originals[c] or {} originals[c]=old
    local s=B.state(pr)
    local ready=true
    if p and not appearance then local ok,loaded=pcall(function() return p:HasAppearanceLoaded() end) if ok and loaded==false then ready=false end end
    if ready then
    for _,slot in ipairs({"shirt","pants"}) do
        local class=slot=="shirt" and "Shirt" or "Pants" local prop=class.."Template"
        local obj=c:FindFirstChildOfClass(class)
        local id=s.equipped[slot] local tex=id and B.TEXTURES[id]
        if not old[slot] or appearance and obj and obj[prop]~=(tex and "rbxassetid://"..tex) then
            old[slot]={template=obj and obj[prop] or nil,color=obj and obj.Color3 or nil,had=obj~=nil}
        end
        if tex and tex>0 and B.available(B.byID[id]) then textile(c,slot,id)
        elseif old[slot].had then
            if not obj then obj=Instance.new(class) obj.Parent=c end
            local uri,color=old[slot].template or "",old[slot].color or Color3.new(1,1,1)
            if obj[prop]~=uri then obj[prop]=uri end
            if obj.Color3~=color then obj.Color3=color end
        elseif obj and obj.Name=="NYD_"..class then obj:Destroy() end
    end
    layers(c,old,B.equipped(pr,"shirt"),B.equipped(pr,"pants"))
    end
    -- Reuse the exact existing real wrist model for unchanged equipment. Refreshes from
    -- clothing purchases, texture readiness or appearance load must not churn 10–16 MeshParts.
    local previous=c:FindFirstChild("NYDWristwatch")
    local wrist=c:FindFirstChild("LeftLowerArm") or c:FindFirstChild("Left Arm")
    local watch=s.equipped.watch
    if not wrist or not wrist:IsA("BasePart") or not watch or not B.available(B.byID[watch]) then watch=nil end
    local saved=old.watch
    local valid=watch~=nil and saved~=nil and previous~=nil and previous==saved.model
        and previous:IsA("Model") and saved.id==watch and saved.wrist==wrist
        and (saved.size-wrist.Size).Magnitude<.001 and previous:GetAttribute("BoutiqueItem")==watch
    if valid then
        local source=B.watchData(watch,true)
        local expected=source and #source or 0
        local meshIDs={}
        for _,q in ipairs(source or {}) do meshIDs[q.src.MeshId]=(meshIDs[q.src.MeshId] or 0)+1 end
        local count=0
        for _,q in ipairs(previous:GetChildren()) do if q:IsA("MeshPart") then
            local weld=q:FindFirstChildWhichIsA("WeldConstraint")
            if q.Anchored or q.CanCollide or not weld or weld.Part0~=wrist or weld.Part1~=q or not weld.Enabled
                or (meshIDs[q.MeshId] or 0)<1 then valid=false break end
            meshIDs[q.MeshId]-=1 count+=1
        end end
        if expected<1 or count~=expected or previous:GetAttribute("BoutiqueMeshCount")~=expected then valid=false end
    end
    if not valid then
        if previous then previous:Destroy() end
        old.watch=nil
        if watch then
            local model=B.watch(c,watch,wrist.CFrame*C(0,-wrist.Size.Y*.37,0),wrist.Size.X,wrist.Size.Z,wrist)
            if model then old.watch={id=watch,model=model,wrist=wrist,size=wrist.Size} else watch=nil end
        end
    end
    if p and p:GetAttribute("BoutiqueWatch")~=(watch or "") then p:SetAttribute("BoutiqueWatch",watch or "") end
end

-- A small set of architecture pieces; neither merchandise nor mannequins are approximated with primitives.
function B.front(G,parent,s,w,d,color)
    local black=s.boutique=="relic"
    local marble=black and 0x292A30 or 0xE2DFD7
    local steel=black and 0xA9A7A1 or 0xB69B68
    local dark=black and 0x101215 or 0x23302C
    local function b(x,y,z,a,h,l,c,mat,alpha) return G.part(parent,s.frame*C(x,y,z),V(a,h,l),c,mat or M.Marble,nil,alpha) end
    b(0,7.5,(d+35)/2,w,15,d-35,color)
    for _,side in ipairs({-1,1}) do
        b(side*(w+48)/4,7.5,17.5,(w-48)/2,15,35,color)
        b(side*(w+48)/4,7.5,-.35,(w-48)/2,15,.8,marble)
        b(side*23.5,7.5,-.55,1.3,15,1.5,steel,M.Metal)
        b(side*14,5.65,-.08,19,10.6,.18,0xC9D8D6,M.Glass,.66)
        b(side*14,.55,-.25,19,1,.65,marble)
        b(side*5.2,5.5,-.42,.65,11,.75,steel,M.Metal)
        b(side*14,10.95,-.35,18,.38,.9,steel,M.Metal)
        b(side*23.2,6,-1.1,.12,9.3,.16,0xFFF0CA,M.Neon)
    end
    b(0,12.95,-.5,48,3.8,1.4,dark,M.Metal)
    G.sign(b(0,13,-1.25,37,2.7,.16,dark,M.Metal),s.name,black and 0xE4E1D9 or 0xF5E0AC)
    b(0,11.02,-1,48,.13,.8,steel,M.Metal)
    b(0,14.95,-1,48,.13,.8,steel,M.Metal)
end
local function interior(site,parent)
    local noir=site.boutique=="relic" local wall=noir and 0x29282D or 0xD6CEC1
    local floor=noir and 0x454349 or 0xE0D9C9 local brass=noir and 0xBFC0BE or 0xB39768
    local dark=noir and 0x131318 or 0x4B3124
    local model=Instance.new("Model") model.Name="Boutique_"..site.boutique model.Parent=parent
    local function b(x,y,z,w,h,d,col,mat,alpha,solid)
        local p=Instance.new("Part") p.Size=V(w,h,d) p.CFrame=site.frame*C(x,y,z)
        p.Color=rgb(col) p.Material=mat or M.SmoothPlastic p.Anchored=true p.CanTouch=false
        p.CanCollide=solid==true p.CanQuery=p.CanCollide p.Transparency=alpha or 0
        p.CastShadow=not (alpha or mat==M.Neon) p.TopSurface=Enum.SurfaceType.Smooth p.Parent=model return p
    end
    b(0,.1,17.5,47.8,.24,35,floor,M.Marble,nil,true)
    b(0,14.7,17.5,47.9,.55,35,wall)
    b(0,7.5,34.6,47.8,15,.65,dark,noir and M.Slate or M.Wood)
    for _,sgn in ipairs({-1,1}) do
        b(sgn*23.6,7.5,17.5,.6,15,35,wall,M.Marble)
        b(sgn*14,5.4,0,19,10.8,.22,wall,M.Glass,1,true) -- physical glazing, geometry on the city client
        for k=1,5 do b(sgn*23.22,7.5,k*6,.15,13,.32,brass,M.Metal) end
        b(sgn*17,13.8,17.5,.17,.1,30,0xFFEAC3,M.Neon)
        b(sgn*23.1,.4,17.5,.4,.6,34,brass,M.Metal)
        b(sgn*23,14.05,17,.4,.18,33,brass,M.Metal)
        -- window plinths and display galleries; figures/products appear only with actual assets.
        b(sgn*14,1.6,4.7,11,3.1,5,dark,M.Marble,nil,true)
        b(sgn*14,3.2,4.7,11.2,.15,5.2,brass,M.Metal)
        b(sgn*17,2,20,8,3.8,11,dark,noir and M.Slate or M.Wood,nil,true)
        b(sgn*17,4,20,8.2,.18,11.2,brass,M.Metal)
        if not noir then
            b(sgn*17,5.05,14.5,8,2,.14,0xB1D0D3,M.Glass,.7,true)
            b(sgn*17,5.05,25.5,8,2,.14,0xB1D0D3,M.Glass,.7,true)
            for _,side in ipairs({-1,1}) do b(sgn*17+side*4,5.05,20,.14,2,11,0xB1D0D3,M.Glass,.7,true) end
            b(sgn*17,6.1,20,8,.12,11,0xB1D0D3,M.Glass,.7,true)
        end
        local light=Instance.new("PointLight") light.Color=rgb(0xFFF1DA) light.Brightness=1.2 light.Range=24 light.Shadows=false
        light.Parent=b(sgn*10,13,16,.3,.2,.3,0xFFE8B4,M.Neon)
    end
    for _,x in ipairs({-9,9}) do b(x,.24,17.5,.12,.02,35,brass,M.Metal) end
    local sign=b(0,10.3,33.9,27,3,.18,dark)
    local sg=Instance.new("SurfaceGui") sg.Face=Enum.NormalId.Front sg.LightInfluence=.25 sg.MaxDistance=80 sg.Parent=sign
    local label=Instance.new("TextLabel") label.BackgroundTransparency=1 label.Size=UDim2.fromScale(1,1) label.Font=Enum.Font.GothamMedium label.TextColor3=rgb(0xE7D7B5) label.TextScaled=true label.Text=site.name label.Parent=sg
    b(0,2.45,27.5,11,4.8,3.6,dark,M.Wood,nil,true)
    local counter=b(0,4.95,27.5,11.2,.22,3.8,brass,M.Metal)
    local pr=Instance.new("ProximityPrompt") pr.Name="BoutiqueCounter" pr.ActionText="Открыть каталог" pr.ObjectText=site.name pr.MaxActivationDistance=10 pr.RequiresLineOfSight=false pr.HoldDuration=.2 pr.Style=Enum.ProximityPromptStyle.Custom pr.Parent=counter
    return model,pr
end
function B.server(ctx)
    local folder=Instance.new("Folder") folder.Name="NYDBoutiques" folder.Parent=workspace
    local remote=Instance.new("RemoteFunction") remote.Name="BoutiqueNet" remote.Parent=ctx.store
    local open=Instance.new("RemoteEvent") open.Name="BoutiqueOpen" open.Parent=ctx.store
    B.checkTextures(function() for p,pr in pairs(ctx.profile) do if p.Character then ctx.refresh(p) end end end)
    local asked,last,catalogAt=setmetatable({},{__mode="k"}),setmetatable({},{__mode="k"}),setmetatable({},{__mode="k"})
    local function allowed(p,site)
        if not ctx.profile[p] or p:GetAttribute("OnFoot")~=true or (p:GetAttribute("Wanted") or 0)>0 or p:GetAttribute("InApartment") or p:GetAttribute("InStore") then return false end
        local c=p.Character local root=c and c:FindFirstChild("HumanoidRootPart") local h=c and c:FindFirstChildOfClass("Humanoid")
        if not root or root.Anchored or not h or h.Health<=0 then return false end
        local v=site.frame:PointToObjectSpace(root.Position)
        return math.abs(v.X)<=11 and v.Y>=0 and v.Y<=12 and v.Z>=17 and v.Z<=34
    end
    local function siteFor(id) for _,s in ipairs(ctx.R.boutiques) do if s.boutique==id then return s end end end
    local function catalogue(pr,site)
        local state=B.state(pr) local items={} local moreSoon=false
        for _,i in ipairs(B.ITEMS) do if i.shop==site.boutique then
            local available=B.available(i)
            -- A wristwatch never appears here until BOTH reviewed sources are approved and loaded.
            -- Historic ownership/equip metadata remains in the save, but no rejected label leaks.
            if available or i.slot~="watch" and state.owned[i.id] then
                items[#items+1]={id=i.id,slot=i.slot,title=i.title,desc=i.desc,price=i.price,owned=state.owned[i.id]==true,active=state.equipped[i.slot]==i.id,available=available}
            elseif i.slot=="watch" then moreSoon=true end
        end end
        return {items=items,title=site.name,shop=site.boutique,cash=pr.cash,temporary=pr.readOnly==true,moreSoon=moreSoon}
    end
    remote.OnServerInvoke=function(p,op,shop,id)
        if type(shop)~="string" or #shop>16 or type(op)~="string" then return nil end
        local site=siteFor(shop)
        if not site then return nil end
        if op=="close" then asked[p]=nil return true end -- also clears confirmation when leaving the zone
        if not allowed(p,site) then asked[p]=nil return nil end
        local pr=ctx.profile[p]
        if op=="catalog" then
            local now=os.clock() if now-(catalogAt[p] or -10)<.3 then return nil end
            catalogAt[p]=now asked[p]=nil
            return catalogue(pr,site)
        end
        if type(id)~="string" or #id>32 then return nil end
        local item=B.byID[id] if not item or item.shop~=shop then return nil end
        if op~="buy" and op~="equip" and op~="remove" then return nil end
        local now=os.clock() if now-(last[p] or -10)<.2 then return "wait" end last[p]=now
        if pr.readOnly then return "temporary" end
        local s=B.state(pr)
        if op=="remove" then
            if s.equipped[item.slot]~=id then return "not_worn" end
            s.equipped[item.slot]=nil
        elseif not B.available(item) then return "unavailable"
        elseif not s.owned[id] then
            if op~="buy" then return "not_owned" end
            if pr.cash<item.price then return "cash" end
            local a=asked[p] if not a or a.id~=id or now-a.t>9 then asked[p]={id=id,t=now} return "confirm" end
            asked[p]=nil
            if not ctx.spend(p,item.price,"boutique:"..id) then return "cash" end
            s.owned[id]=true s.equipped[item.slot]=id
        else
            s.equipped[item.slot]=id
        end
        ctx.mark(p,pr)
        ctx.refresh(p)
        task.spawn(ctx.save,p)
        return catalogue(pr,site)
    end
    for _,site in ipairs(ctx.R.boutiques) do
        local model,prompt=interior(site,folder)
        prompt.Triggered:Connect(function(p) if allowed(p,site) then asked[p]=nil catalogAt[p]=nil open:FireClient(p,site.boutique) end end)
        task.spawn(function()
            local s=shelf() local t=os.clock()
            while (site.boutique=="time" and (not s or not s:GetAttribute("FashionReady")) or site.boutique=="relic" and B.texturesPending>0) and os.clock()-t<95 do
                task.wait(.5) s=shelf()
            end
            if site.boutique=="time" then for p,pr in pairs(ctx.profile) do if p.Character and B.state(pr).equipped.watch then ctx.refresh(p) end end end
            for k,item in ipairs(B.ITEMS) do
                if item.shop==site.boutique and B.available(item) then
                    if item.slot=="watch" then
                        local sign=k%2==1 and -1 or 1
                        B.watch(model,item.id,site.frame*C(sign*17,4.9,20)*A(-math.pi*.37,0,0),1.1,1.1,nil,true)
                    elseif item.slot=="shirt" then
                        -- Roblox's own avatar rig, never a homemade fashion dummy.
                        local desc=Instance.new("HumanoidDescription")
                        local ok,rig=pcall(function() return game:GetService("Players"):CreateHumanoidModelFromDescriptionAsync(desc,Enum.HumanoidRigType.R15) end)
                        desc:Destroy()
                        if ok and rig and rig:IsA("Model") then
                            textile(rig,"shirt",item.id)
                            local look=B.LOOKS[item.id]
                            local pants=look and B.byID[look.pants]
                            if pants and pants.slot=="pants" and B.available(pants) then textile(rig,"pants",pants.id) end
                            for _,p in ipairs(rig:GetDescendants()) do if p:IsA("BasePart") then p.Anchored=true p.CanCollide=false p.CanTouch=false p.CanQuery=false p.Color=rgb(0xB4B1AD) end end
                            local human=rig:FindFirstChildOfClass("Humanoid") if human then human.DisplayDistanceType=Enum.HumanoidDisplayDistanceType.None end
                            if look then
                                rig.Name="Lookbook_"..item.id
                                rig:PivotTo(site.frame*C(look.x,look.y,look.z)*A(0,look.turn,0)) rig.Parent=model
                            else rig:Destroy() end
                        end
                    end
                end
            end
        end)
    end
end

function B.client(ctx)
    local player,street=ctx.player,ctx.street
    local net=ctx.store:WaitForChild("BoutiqueNet") local open=ctx.store:WaitForChild("BoutiqueOpen")
    local gui,data,selected,busy,notice=nil,nil,1,false,""
    local active
    local PA={base=0x141519,panel=0x24262A,ink=0xF2EDE4,sub=0xA9A49D,accent=0xDFC59A}
    local function close()
        if gui then gui:Destroy() gui=nil street.menu=false street.clearInput() end
        local shop=active active=nil
        if shop then task.spawn(function() pcall(function() net:InvokeServer("close",shop) end) end) end
    end
    local function draw()
        if not gui or not data then return end
        gui:ClearAllChildren()
        local function panel(parent,name,x,y,w,h,color,class)
            local p=Instance.new(class or "Frame") p.Name=name p.BackgroundColor3=rgb(color) p.BorderSizePixel=0
            p.Position=UDim2.fromScale(x,y) p.Size=UDim2.fromScale(w,h) p.Parent=parent return p
        end
        local function label(parent,text,x,y,w,h,color,font,button)
            local p=panel(parent,"Text",x,y,w,h,button and PA.panel or PA.base,button and "TextButton" or "TextLabel")
            p.BackgroundTransparency=button and 0 or 1 p.Font=font or Enum.Font.GothamMedium p.TextColor3=rgb(color)
            p.Text=text p.TextScaled=true p.TextWrapped=true
            local limit=Instance.new("UITextSizeConstraint") limit.MinTextSize=10 limit.MaxTextSize=button and 19 or 27 limit.Parent=p
            return p
        end
        local viewport=ctx.camera().ViewportSize local portrait=viewport.X<viewport.Y*1.10 or viewport.X<500
        local frame=panel(gui,"Boutique",portrait and .02 or .09,.07,portrait and .96 or .82,.86,PA.base)
        label(frame,data.title,.035,.02,.78,.08,PA.ink,Enum.Font.GothamBold)
        local closeButton=label(frame,"×",.89,.025,.08,.07,PA.accent,nil,true)
        closeButton.Name="Close" closeButton.Position=UDim2.new(1,-50,0,8) closeButton.Size=UDim2.fromOffset(42,42)
        closeButton.Activated:Connect(close)
        label(frame,"$"..data.cash,.035,.10,.9,.055,PA.accent)
        if #data.items==0 then
            local coming=panel(frame,"ComingSoon",.035,.20,.93,.69,PA.panel)
            label(coming,"НОВАЯ КОЛЛЕКЦИЯ",.05,.20,.90,.18,PA.accent,Enum.Font.GothamBold)
            label(coming,"Скоро в продаже",.05,.40,.90,.18,PA.ink,Enum.Font.GothamBold)
            label(coming,"Загляните чуть позже.",.05,.63,.90,.14,PA.sub)
            return
        end
        selected=math.clamp(selected,1,#data.items)
        local list=panel(frame,"Catalogue",.035,.18,portrait and .93 or .36,portrait and .28 or .66,PA.panel,"ScrollingFrame")
        list.CanvasSize=UDim2.fromOffset(0,#data.items*48+(data.moreSoon and 46 or 0)) list.ScrollBarThickness=4
        for k,i in ipairs(data.items) do
            local row=Instance.new("TextButton") row.BackgroundColor3=rgb(k==selected and 0x504539 or 0x25272B) row.BorderSizePixel=0
            row.Size=UDim2.new(1,-6,0,44) row.Position=UDim2.fromOffset(0,(k-1)*48)
            row.Text=i.title.."  •  "..(i.active and "Надето" or not i.available and "Недоступно" or i.owned and "В коллекции" or "$"..i.price)
            row.TextColor3=rgb(PA.ink) row.Font=Enum.Font.GothamMedium row.TextSize=portrait and 12 or 14 row.TextWrapped=true row.Parent=list
            row.Activated:Connect(function() selected=k notice="" draw() end)
        end
        if data.moreSoon then
            local hint=Instance.new("TextLabel") hint.Name="MoreSoon" hint.Position=UDim2.fromOffset(0,#data.items*48)
            hint.Size=UDim2.new(1,-6,0,42) hint.BackgroundTransparency=1 hint.TextColor3=rgb(PA.sub)
            hint.Font=Enum.Font.GothamMedium hint.TextSize=12 hint.TextWrapped=true hint.Text="Новые модели коллекции скоро" hint.Parent=list
        end
        local item=data.items[selected] if not item then return end
        local view=panel(frame,"Preview",portrait and .035 or .42,portrait and .48 or .18,portrait and .93 or .545,portrait and .29 or .56,0x202327,"ViewportFrame")
        view.Ambient=rgb(0xD5D0C7) view.LightColor=rgb(0xFFF6E5) view.LightDirection=V(-1,-1,-1)
        local cam=Instance.new("Camera") cam.FieldOfView=35 cam.Parent=view view.CurrentCamera=cam
        local focus,dist,angle=nil,nil,math.pi
        local function rotate(delta) if focus and dist then angle+=delta cam.CFrame=C(focus+V(math.sin(angle)*dist,dist*.09,math.cos(angle)*dist),focus) end end
        local world=Instance.new("WorldModel") world.Parent=view
        if item.available and item.slot=="watch" then
            local model=B.watch(world,item.id,C(),1,1)
            if model then local cf,size=model:GetBoundingBox() local d=math.max(size.X,size.Y,size.Z) focus=cf.Position dist=d*2.15 angle=math.pi-.32 rotate(0) end
        elseif item.available and player.Character then
            local source=player.Character local orig=source.Archivable source.Archivable=true local rig=source:Clone() source.Archivable=orig
            if rig then
                for _,obj in ipairs(rig:GetDescendants()) do
                    if obj:IsA("LuaSourceContainer") or obj:IsA("Tool") or obj.Name=="NYDStyle" then obj:Destroy()
                    elseif obj:IsA("BasePart") then obj.Anchored=true obj.CanCollide=false end
                end
                for _,obj in ipairs(rig:GetChildren()) do if obj:IsA("Accessory") and occludes(obj,item.slot=="shirt",item.slot=="pants") then obj:Destroy() end end
                textile(rig,item.slot,item.id)
                rig:PivotTo(C()) rig.Parent=world
                local cf,size=rig:GetBoundingBox() local d=math.max(size.Y,size.X)
                focus=cf.Position dist=d*1.9 angle=math.pi-.1 rotate(0)
            end
        end
        if not item.available then label(view,"Модель пока недоступна",.05,.35,.9,.3,PA.sub)
        else
            local left=label(view,"‹",.025,.76,.13,.2,PA.accent,nil,true)
            local right=label(view,"›",.845,.76,.13,.2,PA.accent,nil,true)
            left.Name="RotateLeft" left.Position=UDim2.new(0,7,1,-43) left.Size=UDim2.fromOffset(36,36)
            right.Name="RotateRight" right.Position=UDim2.new(1,-43,1,-43) right.Size=UDim2.fromOffset(36,36)
            view.ClipsDescendants=true
            left.Activated:Connect(function() rotate(-.5) end)
            right.Activated:Connect(function() rotate(.5) end)
        end
        local description=label(frame,item.desc,portrait and .035 or .42,portrait and .78 or .75,portrait and .93 or .545,.06,PA.sub) description.Name="Description"
        local action=item.active and "Снять" or not item.available and "Недоступно" or item.owned and "Надеть" or "Купить  $"..item.price
        local btn=label(frame,action,.035,.86,.93,.075,PA.accent,nil,true) btn.Name="Action"
        if not item.available and not item.active then btn.Active=false btn.Selectable=false btn.AutoButtonColor=false btn.TextColor3=rgb(PA.sub) end
        -- Every lower edge is anchored to the real safe-area frame, not an assumed display height.
        -- Reserve a constant 44px action and separate description/status; scales are only used above these.
        btn.Position=UDim2.new(.035,0,1,-66) btn.Size=UDim2.new(.93,0,0,44)
        description.Position=UDim2.new(portrait and .035 or .42,0,1,-99)
        description.Size=UDim2.new(portrait and .93 or .545,0,0,29)
        if portrait then
            view.Size=UDim2.new(.93,0,.52,-104)
        else
            list.Size=UDim2.new(.36,0,.82,-74)
            view.Size=UDim2.new(.545,0,.82,-104)
        end
        btn.Activated:Connect(function()
            if busy or not gui or not item.available and not item.active then return end
            busy=true
            local ok,response=pcall(function() return net:InvokeServer(item.active and "remove" or item.owned and "equip" or "buy",data.shop,item.id) end)
            busy=false
            if not gui then return end
            if ok and type(response)=="table" then data=response notice="Коллекция обновлена"
            else
                notice=({confirm="Нажмите ещё раз для подтверждения",cash="Недостаточно средств",unavailable="Модель недоступна",temporary="Сохранение недоступно",wait="Подождите секунду"})[tostring(response)] or "Операция недоступна"
            end
            draw()
        end)
        local status=label(frame,notice,.035,.94,.93,.048,PA.accent) status.Name="Status"
        status.Position=UDim2.new(.035,0,1,-20) status.Size=UDim2.new(.93,0,0,19)
    end
    local function inShop()
        if not street.on or (player:GetAttribute("Wanted") or 0)>0 then return false end
        local c=player.Character local r=c and c:FindFirstChild("HumanoidRootPart")
        if not r then return false end
        for _,s in ipairs(ctx.R.boutiques) do if s.boutique==active then
            local v=s.frame:PointToObjectSpace(r.Position)
            return math.abs(v.X)<=11 and v.Y>=0 and v.Y<=12 and v.Z>=17 and v.Z<=34
        end end
        return false
    end
    open.OnClientEvent:Connect(function(shop)
        if gui or busy or not street.on or street.menu then return end
        busy=true local ok,response=pcall(function() return net:InvokeServer("catalog",shop) end) busy=false
        if not ok or type(response)~="table" or street.menu then return end
        active=shop if not inShop() then active=nil return end
        street.hidePicker() street.menu=true street.clearInput()
        data=response selected=1 notice=""
        gui=Instance.new("ScreenGui") gui.Name="NYDBoutique" gui.DisplayOrder=121 gui.ResetOnSpawn=false gui.Parent=player:WaitForChild("PlayerGui")
        draw()
        local original=gui
        task.spawn(function()
            local size=ctx.camera().ViewportSize
            while gui==original do
                task.wait(.25)
                if not inShop() then close() break end
                if size~=ctx.camera().ViewportSize then size=ctx.camera().ViewportSize draw() end
            end
        end)
    end)
    ctx.input.InputBegan:Connect(function(key,processed) if not processed and gui and key.KeyCode==Enum.KeyCode.Escape then close() end end)
    ctx.G.boutique={close=close}
end
return B
