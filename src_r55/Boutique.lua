-- R63: walk-in boutiques. All inventory is a server-owned, persistent subset of the wallet.
-- Clothing is classic avatar UV artwork; wristwear is a licensed imported mesh, never a substitute made of parts.
local B={}
local C,V,A=CFrame.new,Vector3.new,CFrame.Angles
local M=Enum.Material
local function rgb(h) return Color3.fromRGB(math.floor(h/65536)%256,math.floor(h/256)%256,h%256) end
-- Reviewed Marine and Meridian replacements only; OLD rejected watch assets are never loaded.
-- Each new macro/world pair stays unavailable until both model IDs are moderated.
B.ASSETS={{"fashion_watch_marine",87686666163449},{"fashion_watch_marine_world",99108649850205},{"fashion_watch_meridian",104899584219549},{"fashion_watch_meridian_world",85385592071178}}
B.WATCH_APPROVED={cavalier=true,vertige=true}
-- Stable item IDs retain any wardrobe state. The refused draft textures are not in the catalogue.
-- Only this final five-piece capsule may be uploaded; no previous draft image IDs are accepted.
B.TEXTURES={relic_jacket=128313699630863,relic_knit=132212882548797,relic_ivory=136615313636708,relic_jeans=140524182360922,relic_trouser=111795488327643}
-- Upload is not approval. Release only entries confirmed approved in Creator Hub and actually preloaded.
B.APPROVED={relic_jacket=true,relic_knit=true,relic_ivory=true,relic_jeans=true,relic_trouser=true}
B.loadedTextures={}
B.texturesPending=0
B.WATCH={
    cavalier={asset="fashion_watch_marine",world="fashion_watch_marine_world",x=1.015398234889674,z=.9539634250910003},
    vertige={asset="fashion_watch_meridian",world="fashion_watch_meridian_world",x=1.4254534294640964,z=.8715694546699524},
} -- stable historic IDs, only reviewed replacement sources
B.ITEMS={
    {id="relic_knit",shop="relic",slot="shirt",title="ONYXRITE / Nocturne",desc="Чёрное худи, серебряные кресты и круглый медальон",price=4200},
    {id="relic_jacket",shop="relic",slot="shirt",title="ONYXRITE / Reliquary",desc="Кожаная куртка с серебряной фурнитурой и готической вышивкой",price=6200},
    {id="relic_ivory",shop="relic",slot="shirt",title="ONYXRITE / Ivory Chapel",desc="Кремовый лонгслив с крупным готическим крестом",price=2800},
    {id="relic_jeans",shop="relic",slot="pants",title="ONYXRITE / Cathedral Denim",desc="Графитовый деним с вышитыми крестами и контрастными швами",price=3500},
    {id="relic_trouser",shop="relic",slot="pants",title="ONYXRITE / Night Cargo",desc="Тёмные карго с медальонами и серебряными молниями",price=3900},
    {id="cavalier",shop="time",slot="watch",title="VORSAINE / Marine 01",desc="Стальной дайвер, глубокий циферблат и точная отделка браслета",price=18500},
    {id="vertige",shop="time",slot="watch",title="VORSAINE / Meridian 24",desc="Хронометр GMT с контрастным безелем и дополнительной стрелкой времени",price=34500},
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

-- R64: two bespoke architecture plans. Geometry is shared by the runtime and honest offline preview.
-- All architectural dimensions are in the same site-local coordinates as the existing walk-in shell.
-- No merchandise is drawn with architecture primitives: real avatars and reviewed watch meshes are placed separately.
local function plan(emit)
    local function b(name,x,y,z,w,h,d,col,mat,opt)
        opt=opt or {}
        emit({name=name,cf=C(x,y,z)*(opt.rot or C()),size=V(w,h,d),color=col,mat=mat or M.SmoothPlastic,
            alpha=opt.alpha,solid=opt.solid==true,shadow=opt.shadow==true,reflect=opt.reflect or 0,
            text=opt.text,textColor=opt.textColor,font=opt.font,light=opt.light})
    end
    return b
end
local PALETTE={
    relic={stone=0x25262D,stoneLight=0x383941,metal=0xB8B8BD,dark=0x121318,wood=0x272327,frame=0x202126,
        floor=0x4C4D53,wall=0x35363E,ceil=0x34343C,cloth=0x25252D,ink=0xF0ECE3,warm=0xFFF1D5,light=0xFFF2DB},
    time={stone=0xDDD8CD,stoneLight=0xF0EBE1,metal=0xB99B66,dark=0x2F2923,wood=0x654734,frame=0x41332B,
        floor=0xE2DAD0,wall=0xD4C9B9,ceil=0xF0E7D7,cloth=0xC9BBA7,ink=0xF7E5BC,warm=0xFFEAC3,light=0xFFEBCB},
}
function B.frontPlan(s,w,d,color,emit)
    local dark=s.boutique=="relic" local P=PALETTE[s.boutique]
    local b=plan(emit)
    -- Same solid shell and 48 x 35 walk-in volume. The central 9-stud entrance remains unobstructed.
    b("ShellRear",0,7.5,(d+35)/2,w,15,d-35,color,M.Concrete,{shadow=true})
    for _,q in ipairs({-1,1}) do
        local t=q<0 and "L" or "R"
        b("ShellSide_"..t,q*(w+48)/4,7.5,17.5,(w-48)/2,15,35,color,M.Concrete,{shadow=true})
        b("StoneFacade_"..t,q*(w+48)/4,7.5,-.35,(w-48)/2,15,.8,P.stone,M.Marble,{shadow=true})
        b("FacadePilaster_"..t,q*23.4,7.5,-.64,1.3,15,1.3,P.stoneLight,M.Marble,{shadow=true})
        b("FacadeSilverVein_"..t,q*23.38,7.5,-1.34,.15,13.8,.15,P.metal,M.Metal,{reflect=.17})
        b("FacadeWindow_"..t,q*14,5.55,-.08,19,10.6,.18,0xC8D1D1,M.Glass,{alpha=.63,reflect=.12})
        b("FacadeSill_"..t,q*14,.58,-.32,19,1.12,.84,P.stone,M.Marble,{shadow=true})
        b("FacadeSillLip_"..t,q*14,1.13,-.48,19.1,.12,.98,P.metal,M.Metal,{reflect=.16})
        b("FacadeWindowPostInner_"..t,q*5.15,5.72,-.44,.50,11.1,.8,P.metal,M.Metal,{reflect=.18})
        b("FacadeWindowPostOuter_"..t,q*22.65,5.7,-.44,.48,11,.8,P.frame,M.Metal)
        b("FacadeHeader_"..t,q*14,10.72,-.4,18.5,.44,.8,P.frame,M.Metal)
        b("FacadeHeaderEdge_"..t,q*14,10.5,-.84,18.6,.09,.13,P.metal,M.Metal)
        -- Slim asymmetrical mullions leave the real merchandise unobstructed in each window.
        b("WindowMullion_"..t,q*19.85,5.63,-.23,.20,9.3,.24,P.metal,M.Metal,{reflect=.12})
        b("FacadeFinial_"..t,q*5.0,9.75,-1.03,.22,1.8,.18,P.warm,M.Neon)
        b("FacadeFinialOuter_"..t,q*22.95,6,-1.18,.11,8.5,.14,P.warm,M.Neon)
        -- Incised side-panel trim, not a copied proprietary relief.
        local sideX=q*(w+48)/4
        local width=(w-48)/2
        if width>8 then
            b("StonePanelRailLow_"..t,sideX,2.1,-.81,width-3,.12,.17,P.metal,M.Metal,{reflect=.1})
            b("StonePanelRailHigh_"..t,sideX,12.85,-.81,width-3,.12,.17,P.metal,M.Metal,{reflect=.1})
            b("StonePanelInset_"..t,sideX,7.48,-.80,width-4,9.8,.11,P.frame,dark and M.Slate or M.Marble)
            for _,r in ipairs({-1,1}) do b("StonePanelEdge_"..t..r,sideX+r*(width-5)/2,7.48,-.9,.12,9.9,.13,P.metal,M.Metal) end
        end
    end
    b("BrandFascia",0,13,-.52,48,3.8,1.45,P.dark,M.Metal,{shadow=true})
    b("BrandFasciaInset",0,13,-1.28,37,2.42,.16,P.dark,M.Metal,{text=s.name,textColor=P.ink,font=dark and Enum.Font.Garamond or Enum.Font.GothamMedium})
    b("BrandUpperRail",0,14.85,-1.34,48,.15,.25,P.metal,M.Metal,{reflect=.17})
    b("BrandLowerRail",0,11.2,-1.36,48,.15,.25,P.metal,M.Metal,{reflect=.17})
    if dark then
        -- Original pointed architectural entry: two restrained lancet profiles, clear passage beneath.
        for _,q in ipairs({-1,1}) do
            local x1,y1=q*4.85,9.65 local x2,y2=0,11.15
            local dx,dy=x2-x1,y2-y1
            local rot=A(0,0,math.atan2(dy,dx))
            b("LancetShoulder"..q,(x1+x2)/2,(y1+y2)/2,-1.02,math.sqrt(dx*dx+dy*dy),.43,.55,P.frame,M.Slate,{rot=rot,shadow=true})
            b("LancetInlay"..q,(x1+x2)/2,(y1+y2)/2,-1.34,math.sqrt(dx*dx+dy*dy),.08,.12,P.metal,M.Metal,{rot=rot,reflect=.2})
            b("LancetJamb"..q,q*4.95,4.76,-.8,.32,9.4,.72,P.frame,M.Slate,{shadow=true})
            b("LancetJambFillet"..q,q*4.90,4.77,-1.18,.08,9.2,.12,P.metal,M.Metal)
        end
    else
        -- Watch salon: restrained linear brushed-bronze portal, no decorative cross.
        b("SalonEntryHead",0,10.72,-.77,9.8,.28,.8,P.metal,M.Metal,{reflect=.17})
        b("SalonEntryLight",0,10.51,-.98,9.3,.10,.14,P.warm,M.Neon)
    end
end
function B.front(G,parent,s,w,d,color)
    B.frontPlan(s,w,d,color,function(q)
        local p=G.part(parent,s.frame*q.cf,q.size,q.color,q.mat,nil,q.alpha,q.reflect)
        p.Name=q.name p.CastShadow=q.shadow
        if q.text then
            local label=G.sign(p,q.text,q.textColor,nil,950)
            label.Font=q.font label.Parent.MaxDistance=420 label.Parent.LightInfluence=.24
        end
    end)
end

B.WATCH_PLACES={
    -- Stable item IDs; actual GLB vertex bounds after runtime scaling/tilt set the heights
    -- (rest on pad at y3.51/4.36 and clear the inner glass lids at y5.425/6.28).
    cavalier={{x=14,y=4.060,z=4.7,tilt=.32,aperture=1.32},{x=17,y=4.800,z=18,tilt=.30,aperture=1.08}},
    vertige={{x=-14,y=4.115,z=4.7,tilt=.32,aperture=1.32},{x=17,y=4.846,z=22,tilt=.30,aperture=1.08}},
}
function B.roomPlan(site,emit)
    local noir=site.boutique=="relic" local P=PALETTE[site.boutique]
    local b=plan(emit)
    b("BoutiqueFloor",0,.1,17.5,47.8,.24,35,P.floor,M.Marble,{solid=true,shadow=true,reflect=.10})
    b("BoutiqueCeiling",0,14.7,17.5,47.9,.55,35,P.ceil,M.SmoothPlastic,{shadow=true})
    b("BoutiqueBackWall",0,7.5,34.6,47.8,15,.65,P.wood,noir and M.Wood or M.Wood,{shadow=true})
    for _,q in ipairs({-1,1}) do
        local s=q<0 and "L" or "R"
        b("BoutiqueSideWall_"..s,q*23.6,7.5,17.5,.6,15,35,P.wall,noir and M.Slate or M.Marble,{shadow=true})
        -- Actual server physical glazing exactly matches the client storefront, while the central entrance stays open.
        b("WindowCollision_"..s,q*14,5.4,0,19,10.8,.22,P.wall,M.Glass,{alpha=1,solid=true})
        b("Skirting_"..s,q*23.08,.49,17.5,.32,.50,34.3,P.metal,M.Metal)
        b("Cornice_"..s,q*23.02,14.04,17.5,.38,.20,34.3,P.metal,M.Metal)
        -- Four real inset architectural bays per wall, with a warm ceiling wash (emissive, not extra lights).
        for k=1,4 do
            local z=4.8+(k-1)*8.25
            b("WalnutWallBay_"..s..k,q*23.16,7.4,z,.15,12.2,7.85,P.wood,M.Wood)
            b("WallBayTrim_"..s..k,q*23.06,7.4,z-4.04,.18,12.4,.12,P.metal,M.Metal,{reflect=.12})
        end
        b("WallBayTrimEnd_"..s,q*23.06,7.4,33.6,.18,12.4,.12,P.metal,M.Metal)
        b("CoveWarmBand_"..s,q*22.9,13.77,17.5,.12,.10,32,P.warm,M.Neon)
        -- Well-lit real window plinths, with a stone cap and subtle luminous toe reveal.
        b("WindowPlinth_"..s,q*14,1.55,4.7,11,3.1,5,P.dark,M.Marble,{solid=true,shadow=true,reflect=.07})
        b("WindowPlinthCap_"..s,q*14,3.18,4.7,11.2,.16,5.2,P.stoneLight,M.Marble,{reflect=.12})
        b("WindowPlinthMetalLip_"..s,q*14,3.27,4.7,11.25,.04,5.24,P.metal,M.Metal,{reflect=.16})
        b("WindowPlinthToe_"..s,q*14,.36,2.17,10.7,.11,.08,P.warm,M.Neon)
    end
    -- A framed carpeted side lounge, with real licensed furniture supplied by Estate after its existing kit loads.
    b("LoungeRug",-16.6,.245,20.2,10.8,.045,12.4,P.cloth,M.Carpet)
    for _,q in ipairs({-1,1}) do
        b("LoungeRugInsetX"..q,-16.6+q*5.1,.274,20.2,.08,.025,11.8,P.metal,M.Metal)
        b("LoungeRugInsetZ"..q,-16.6,.274,20.2+q*5.9,10.25,.025,.08,P.metal,M.Metal)
    end
    -- The right side gallery supports the third real mannequin or actual reviewed timepiece display-copies.
    b("GalleryPlinth",17,1.95,20,8,3.9,11,P.dark,noir and M.Slate or M.Wood,{solid=true,shadow=true})
    b("GalleryCap",17,4.02,20,8.2,.17,11.2,P.stoneLight,M.Marble,{reflect=.09})
    b("GalleryMetalLip",17,4.12,20,8.25,.04,11.25,P.metal,M.Metal,{reflect=.18})
    b("GalleryToe",12.94,.37,20,.08,.095,10.6,P.warm,M.Neon)
    if noir then
        -- Architectural silver trim squares behind the third ivory outfit; no dummy clothing racks.
        b("GalleryInset",22.87,8.8,20,.14,9.1,12.4,P.frame,M.Slate)
        for _,q in ipairs({-1,1}) do b("GalleryInsetRail"..q,22.72,8.8,20+q*6.2,.12,9.2,.14,P.metal,M.Metal,{reflect=.2}) end
        b("GalleryInsetUpper",22.72,13.38,20,.14,.12,12.5,P.metal,M.Metal)
        b("GalleryInsetLight",22.59,13.24,20,.12,.10,11.8,P.warm,M.Neon)
    else
        -- Real glass display cases, never false rendered merchandise.
        local function case(name,x,y,z,w,h,d)
            b(name.."Front",x,y,z-d/2,w,h,.10,0xD4E1E4,M.Glass,{alpha=.77,solid=true,reflect=.14})
            b(name.."Rear",x,y,z+d/2,w,h,.10,0xD4E1E4,M.Glass,{alpha=.77,solid=true,reflect=.14})
            for _,q in ipairs({-1,1}) do
                b(name.."Side"..q,x+q*w/2,y,z,.10,h,d,0xD4E1E4,M.Glass,{alpha=.77,solid=true,reflect=.14})
            end
            b(name.."Lid",x,y+h/2,z,w,.10,d,0xD4E1E4,M.Glass,{alpha=.84,solid=true,reflect=.12})
            for _,q in ipairs({-1,1}) do
                for _,r in ipairs({-1,1}) do b(name.."Corner"..q..r,x+q*w/2,y,z+r*d/2,.095,h,.095,P.metal,M.Metal,{reflect=.20}) end
            end
        end
        -- Both glass windows remain empty until their reviewed actual products are available.
        -- A single glazed interior gallery contains two separate real low-detail display pads.
        case("MarineWindowCase",14,4.35,4.7,7.2,2.25,4.65)
        case("MeridianWindowCase",-14,4.35,4.7,7.2,2.25,4.65)
        case("TimeGalleryCase",17,5.23,20,7.5,2.2,8.4)
        for _,q in ipairs({-1,1}) do
            b("TimeWindowPedestal"..q,q*14,3.41,4.7,4.2,.20,3.0,P.wood,M.Wood)
            b("TimeGalleryPedestal"..q,17,4.25,20+q*2,4.5,.22,3.2,P.wood,M.Wood)
        end
    end
    -- Subtle marble runway inlay: two narrow polished lines, not a pathfinding/physical obstacle.
    for _,q in ipairs({-1,1}) do
        b("RunwayInlay"..q,q*8.6,.235,17.0,.085,.025,30.5,P.metal,M.Metal,{reflect=.12})
    end
    -- Feature wall, a crisp independent wordmark, and an illuminated counter below.
    b("BackFeature",0,9.3,33.95,28,8.8,.35,P.dark,noir and M.Wood or M.Wood)
    for _,q in ipairs({-1,1}) do
        b("BackFeatureFrame"..q,q*14,9.3,33.69,.13,8.9,.14,P.metal,M.Metal,{reflect=.15})
        b("BackFeaturePilaster"..q,q*18.6,8.8,33.82,2.2,11.2,.52,P.stone,M.Marble)
        b("BackFeatureLight"..q,q*17.27,8.7,33.38,.10,9.5,.12,P.warm,M.Neon)
    end
    b("BackFeatureRailHigh",0,13.74,33.72,28,.12,.14,P.metal,M.Metal)
    b("BackFeatureRailLow",0,4.9,33.72,28,.12,.14,P.metal,M.Metal)
    b("BrandInside",0,10.52,33.71,23,2.4,.12,P.dark,M.Wood,{text=site.name,textColor=P.ink,font=noir and Enum.Font.Garamond or Enum.Font.GothamMedium})
    b("BrandSubtitle",0,8.8,33.69,23,.72,.10,P.dark,M.Wood,{text=noir and "NOCTURNE  /  ATELIER" or "TIMEPIECES  /  MANHATTAN",textColor=P.metal,font=Enum.Font.GothamMedium})
    b("CounterBody",0,2.45,27.5,11,4.8,3.6,P.dark,noir and M.Wood or M.Wood,{solid=true,shadow=true})
    b("CounterFrontInset",0,2.68,25.66,9.9,3.75,.15,P.stone,M.Marble)
    b("CounterFrontRail",0,4.61,25.53,10.15,.095,.15,P.metal,M.Metal,{reflect=.16})
    b("CounterToeLight",0,.33,25.51,10.3,.115,.07,P.warm,M.Neon)
    b("BoutiqueCounterTop",0,4.95,27.5,11.2,.22,3.8,P.stoneLight,M.Marble,{reflect=.12})
    -- The only two actual light objects per boutique; both shadowless. The other bands are emissive trim.
    for _,q in ipairs({-1,1}) do
        b("CeilingLightRail"..q,q*10.2,14.36,16.9,.28,.10,27.5,P.warm,M.Neon)
        b("BoutiqueLamp"..q,q*10.2,13.35,16.9,.32,.18,.32,P.warm,M.Neon,{light={color=P.light,range=25,brightness=noir and 1.65 or 1.45}})
    end
end
local function interior(site,parent)
    local model=Instance.new("Model") model.Name="Boutique_"..site.boutique model.Parent=parent
    local counter
    B.roomPlan(site,function(q)
        local p=Instance.new("Part") p.Name=q.name p.Size=q.size p.CFrame=site.frame*q.cf
        p.Color=rgb(q.color) p.Material=q.mat p.Anchored=true p.CanTouch=false
        p.CanCollide=q.solid p.CanQuery=q.solid p.Transparency=q.alpha or 0
        p.CastShadow=q.shadow p.Reflectance=q.reflect p.TopSurface=Enum.SurfaceType.Smooth p.BottomSurface=Enum.SurfaceType.Smooth
        p:SetAttribute("BoutiqueArchitecture",true) p.Parent=model
        if q.text then
            local sg=Instance.new("SurfaceGui") sg.Face=Enum.NormalId.Front sg.LightInfluence=.24 sg.MaxDistance=80 sg.Parent=p
            local text=Instance.new("TextLabel") text.BackgroundTransparency=1 text.Size=UDim2.fromScale(1,1)
            text.Font=q.font text.TextColor3=rgb(q.textColor) text.TextScaled=true text.Text=q.text text.Parent=sg
        end
        if q.light then
            local l=Instance.new("PointLight") l.Color=rgb(q.light.color) l.Brightness=q.light.brightness l.Range=q.light.range l.Shadows=false l.Parent=p
        end
        if q.name=="BoutiqueCounterTop" then counter=p end
    end)
    assert(counter,"boutique counter geometry missing")
    local pr=Instance.new("ProximityPrompt") pr.Name="BoutiqueCounter" pr.ActionText="Открыть каталог" pr.ObjectText=site.name pr.MaxActivationDistance=10 pr.RequiresLineOfSight=false pr.HoldDuration=.2 pr.Style=Enum.ProximityPromptStyle.Custom pr.Parent=counter
    return model,pr
end
function B.server(ctx)
    local folder=Instance.new("Folder") folder.Name="NYDBoutiques" folder.Parent=workspace
    local remote=Instance.new("RemoteFunction") remote.Name="BoutiqueNet" remote.Parent=ctx.store
    local open=Instance.new("RemoteEvent") open.Name="BoutiqueOpen" open.Parent=ctx.store
    B.checkTextures(function() for p,pr in pairs(ctx.profile) do if p.Character then ctx.refresh(p) end end end)
    local asked,last,catalogAt=setmetatable({},{__mode="k"}),setmetatable({},{__mode="k"}),setmetatable({},{__mode="k"})
    local Http=game:GetService("HttpService")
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
    remote.OnServerInvoke=function(p,op,shop,id,token)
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
        if pr.readOnly then asked[p]=nil return "temporary" end
        local s=B.state(pr)
        if op~="buy" or s.owned[id] then asked[p]=nil end
        if op=="remove" then
            if s.equipped[item.slot]~=id then return "not_worn" end
            s.equipped[item.slot]=nil
        elseif not B.available(item) then asked[p]=nil return "unavailable"
        elseif not s.owned[id] then
            if op~="buy" then return "not_owned" end
            if pr.cash<item.price then asked[p]=nil return "cash" end
            local a=asked[p]
            -- An old selection must never turn a new visible Buy tap into an unseen charge.
            -- Only the explicit current second tap can return the exact one-use server challenge.
            if not a or a.id~=id or now-a.t>9 or type(token)~="string" or #token>64 or token~=a.token then
                local t=Http:GenerateGUID(false) asked[p]={id=id,t=now,token=t} return "confirm",t
            end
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
        -- Wait for the existing apartment furniture kit rather than download another copy.
        task.spawn(function()
            local Estate=require(ctx.store:WaitForChild("Estate"))
            local chair=site.boutique=="relic" and "armR" or "lounge"
            for _,z in ipairs({17.5,23.5}) do Estate.boutiqueFurniture(model,chair,site.frame*C(-18,.23,z)*A(0,-math.pi/2,0),V(4,4.5,4)) end
            Estate.boutiqueFurniture(model,"tableW",site.frame*C(-14.65,.23,20.5),V(2.7,2.1,3.4))
        end)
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
                        for _,at in ipairs(B.WATCH_PLACES[item.id] or {}) do
                            B.watch(model,item.id,site.frame*C(at.x,at.y,at.z)*A(at.tilt,0,0),at.aperture,at.aperture,nil,true)
                        end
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
                            for _,p in ipairs(rig:GetDescendants()) do if p:IsA("BasePart") then p.Anchored=true p.CanCollide=false p.CanTouch=false p.CanQuery=false p.CastShadow=false p.Color=rgb(0xB4B1AD) end end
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

-- R64: locally hide subpixel distant WORLD watch meshes, not ownership or avatar state.
-- Streaming is off, and the reviewed world meshes use Precise fidelity. The local/FPS
-- watch and ViewportFrame previews are deliberately never visited by this controller.
B.VISIBILITY={wrist={60,90,145,220},display={180,250,350,500}}
function B.newVisibility(owner,getPlayers,getFolder)
    local hidden,displays,sites,folderConnections={},{},{},{}
    local folder
    local function restore(p,old)
        -- ChildRemoved may mean temporary nil-parent or Destroy; preserve surviving pixels either way.
        pcall(function() if p.LocalTransparencyModifier==1 then p.LocalTransparencyModifier=old end end)
    end
    local function show(group)
        local state=hidden[group] if not state then return end
        hidden[group]=nil state.conn:Disconnect() state.removed:Disconnect()
        for p,old in pairs(state.prior) do
            restore(p,old)
        end
    end
    local function hide(group)
        if hidden[group] then return end -- stable distance never touches the MeshParts again
        local state={prior={}} hidden[group]=state
        local function part(p)
            if hidden[group]~=state or p.Parent~=group then return end
            if p:IsA("MeshPart") and state.prior[p]==nil then
                state.prior[p]=p.LocalTransparencyModifier
                if p.LocalTransparencyModifier~=1 then p.LocalTransparencyModifier=1 end
            end
        end
        state.conn=group.ChildAdded:Connect(part) -- late-replicated children use the same local-only rule
        state.removed=group.ChildRemoved:Connect(function(p)
            if hidden[group]~=state or p.Parent==group then return end
            local old=state.prior[p] state.prior[p]=nil
            if old~=nil then restore(p,old) end
        end)
        for _,p in ipairs(group:GetChildren()) do part(p) end
    end
    local function watchGroup(g)
        return g and g:IsA("Model") and g.Name=="NYDWristwatch" and type(g:GetAttribute("BoutiqueItem"))=="string"
    end
    local function detachSite(site)
        local connections=sites[site] if not connections then return end
        sites[site]=nil for _,c in ipairs(connections) do c:Disconnect() end
        for g in pairs(displays) do if g.Parent==site or not g.Parent then show(g) displays[g]=nil end end
    end
    local function attachSite(site)
        if site.Parent~=folder or not site:IsA("Model") or site.Name~="Boutique_time" or sites[site] then return end
        local function added(g) if sites[site] and g.Parent==site and g:IsA("Model") and g.Name=="NYDWristwatch" then displays[g]=true end end
        sites[site]={site.ChildAdded:Connect(added),site.ChildRemoved:Connect(function(g) if displays[g] and g.Parent~=site then displays[g]=nil show(g) end end)}
        for _,g in ipairs(site:GetChildren()) do added(g) end -- just once for this site, not per tick
    end
    local function setFolder(nextFolder)
        if folder==nextFolder then return end
        for _,c in ipairs(folderConnections) do c:Disconnect() end folderConnections={}
        for s in pairs(sites) do detachSite(s) end
        for g in pairs(displays) do show(g) displays[g]=nil end
        folder=nextFolder
        if folder then
            folderConnections={folder.ChildAdded:Connect(attachSite),folder.ChildRemoved:Connect(function(s) if s.Parent~=folder then detachSite(s) end end)}
            for _,s in ipairs(folder:GetChildren()) do attachSite(s) end
        end
    end
    local function tick(position,quality)
        if not position then return end
        quality=math.clamp(math.floor(tonumber(quality) or 2),1,4)
        setFolder(getFolder())
        local seen={}
        local function update(g,at,limit)
            seen[g]=true local delta=position-at
            -- Two thresholds avoid toggling at the edge as camera/player moves. All nearer models stay exact.
            local threshold=hidden[g] and limit or limit*1.12
            if delta:Dot(delta)>threshold*threshold then hide(g) else show(g) end
        end
        for _,p in ipairs(getPlayers()) do if p~=owner then
            local c=p.Character local root=c and c:FindFirstChild("HumanoidRootPart")
            local g=c and c:FindFirstChild("NYDWristwatch")
            if root and root:IsA("BasePart") and watchGroup(g) then update(g,root.Position,B.VISIBILITY.wrist[quality]) end
        end end
        for g in pairs(displays) do
            if g.Parent and watchGroup(g) then update(g,g:GetPivot().Position,B.VISIBILITY.display[quality]) end
        end
        -- Character reset, unequip or leaving removes stale subscriptions and restores any surviving part.
        for g in pairs(hidden) do if not seen[g] then show(g) end end
    end
    local function stop()
        setFolder(nil)
        for g in pairs(hidden) do show(g) end
    end
    return {tick=tick,stop=stop}
end

-- Frame actual displayed body/mesh bounds, not unrelated oversized accessories.
local TOP={UpperTorso=true,LowerTorso=true,LeftUpperArm=true,RightUpperArm=true,LeftLowerArm=true,RightLowerArm=true,LeftHand=true,RightHand=true,Torso=true,["Left Arm"]=true,["Right Arm"]=true}
local BOTTOM={LowerTorso=true,LeftUpperLeg=true,RightUpperLeg=true,LeftLowerLeg=true,RightLowerLeg=true,LeftFoot=true,RightFoot=true,["Left Leg"]=true,["Right Leg"]=true}
function B.previewPoints(model,slot,full)
    local points={} local select=slot=="shirt" and TOP or BOTTOM
    for _,p in ipairs(model:GetChildren()) do
        local body=p:IsA("BasePart") and (TOP[p.Name] or BOTTOM[p.Name] or p.Name=="Head")
        if slot=="watch" and p:IsA("MeshPart") or slot~="watch" and body and (full or select[p.Name]) then
            for _,x in ipairs({-.5,.5}) do for _,y in ipairs({-.5,.5}) do for _,z in ipairs({-.5,.5}) do
                points[#points+1]=p.CFrame:PointToWorldSpace(V(p.Size.X*x,p.Size.Y*y,p.Size.Z*z))
            end end end
        end
    end
    return points
end
function B.previewCamera(points,angle,aspect)
    if #points==0 then return end
    local lo,hi=points[1],points[1]
    for _,p in ipairs(points) do lo=V(math.min(lo.X,p.X),math.min(lo.Y,p.Y),math.min(lo.Z,p.Z)) hi=V(math.max(hi.X,p.X),math.max(hi.Y,p.Y),math.max(hi.Z,p.Z)) end
    local focus=(lo+hi)*.5
    local direction=V(math.sin(angle),.09,math.cos(angle)).Unit
    local orientation=C(focus+direction,focus).Rotation
    -- Keep corners inside 80% of each frustum half, including each corner's near-side depth.
    local ty=math.tan(math.rad(35/2))*.8 local tx=ty*math.max(.25,aspect)
    local distance=.25
    for _,p in ipairs(points) do
        local q=orientation:VectorToObjectSpace(p-focus)
        distance=math.max(distance,q.Z+math.max(math.abs(q.X)/tx,math.abs(q.Y)/ty,.08))
    end
    return C(focus+direction*distance,focus)
end

function B.client(ctx)
    local player,street=ctx.player,ctx.street
    local net=ctx.store:WaitForChild("BoutiqueNet") local open=ctx.store:WaitForChild("BoutiqueOpen")
    local gui,data,selected,busy,notice=nil,nil,1,false,""
    local active,orbit,modeToggle,actionTap,confirmation
    local selectionEpoch=0
    local function clearConfirmation() confirmation=nil selectionEpoch+=1 end
    local PA={base=0x141519,panel=0x24262A,ink=0xF2EDE4,sub=0xA9A49D,accent=0xDFC59A}
    local function close()
        if gui then gui:Destroy() gui=nil street.menu=false street.clearInput() end
        local shop=active active=nil orbit=nil modeToggle=nil actionTap=nil clearConfirmation()
        if shop then task.spawn(function() pcall(function() net:InvokeServer("close",shop) end) end) end
    end
    local function draw()
        if not gui or not data then return end
        orbit=nil modeToggle=nil actionTap=nil gui:ClearAllChildren()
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
            row.Activated:Connect(function() selected=k clearConfirmation() notice="" draw() end)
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
        local model,full,angle=nil,false,math.pi-.1
        local function rotate(delta)
            if not model then return end angle+=delta
            local size=view.AbsoluteSize
            local ar=size.X>4 and size.Y>4 and size.X/size.Y or ((portrait and .93*.96 or .545*.82)*viewport.X)/math.max(1,(portrait and .52 or .82)*.86*viewport.Y-151)
            local cf=B.previewCamera(B.previewPoints(model,item.slot,full),angle,ar)
            if cf then cam.CFrame=cf end
        end
        local world=Instance.new("WorldModel") world.Parent=view
        if item.available and item.slot=="watch" then
            model=B.watch(world,item.id,C(),1,1) angle=math.pi-.32
        elseif item.available and player.Character then
            local source=player.Character local orig=source.Archivable source.Archivable=true local rig=source:Clone() source.Archivable=orig
            if rig then
                for _,obj in ipairs(rig:GetDescendants()) do
                    if obj:IsA("LuaSourceContainer") or obj:IsA("Tool") or obj.Name=="NYDStyle" then obj:Destroy()
                    elseif obj:IsA("BasePart") then obj.Anchored=true obj.CanCollide=false end
                end
                for _,obj in ipairs(rig:GetChildren()) do if obj:IsA("Accessory") and occludes(obj,item.slot=="shirt",item.slot=="pants") then obj:Destroy() end end
                textile(rig,item.slot,item.id)
                rig:PivotTo(C()) rig.Parent=world model=rig
            end
        end
        if not model then label(view,"Модель пока недоступна",.05,.35,.9,.3,PA.sub)
        else
            local controls=panel(frame,"PreviewControls",portrait and .035 or .42,0,portrait and .93 or .545,0,0x202327)
            controls.Position=UDim2.new(portrait and .035 or .42,0,1,-151) controls.Size=UDim2.new(portrait and .93 or .545,0,0,47)
            local left=label(controls,"‹",.025,.76,.13,.2,PA.accent,nil,true)
            local right=label(controls,"›",.845,.76,.13,.2,PA.accent,nil,true)
            left.Name="RotateLeft" left.Position=UDim2.new(0,7,1,-43) left.Size=UDim2.fromOffset(40,40)
            right.Name="RotateRight" right.Position=UDim2.new(1,-47,1,-43) right.Size=UDim2.fromOffset(40,40)
            view.ClipsDescendants=true
            orbit=rotate
            left.Activated:Connect(function() rotate(-.5) end)
            right.Activated:Connect(function() rotate(.5) end)
            if item.slot~="watch" then
                local mode=label(controls,"ОБРАЗ",.5,.75,.3,.2,PA.accent,nil,true)
                mode.Name="PreviewMode" mode.AnchorPoint=Vector2.new(.5,0) mode.Position=UDim2.new(.5,0,1,-43) mode.Size=UDim2.fromOffset(88,40)
                modeToggle=function() full=not full mode.Text=full and "ДЕТАЛИ" or "ОБРАЗ" rotate(0) end
                mode.Activated:Connect(modeToggle)
            end
        end
        local description=label(frame,item.desc,portrait and .035 or .42,portrait and .78 or .75,portrait and .93 or .545,.06,PA.sub) description.Name="Description"
        local pending=confirmation and confirmation.id==item.id and os.clock()<confirmation.untilAt
        local action=item.active and "Снять" or not item.available and "Недоступно" or item.owned and "Надеть" or (pending and "Подтвердить  $" or "Купить  $")..item.price
        local btn=label(frame,action,.035,.86,.93,.075,PA.accent,nil,true) btn.Name="Action"
        if not item.available and not item.active then btn.Active=false btn.Selectable=false btn.AutoButtonColor=false btn.TextColor3=rgb(PA.sub) end
        -- Every lower edge is anchored to the real safe-area frame, not an assumed display height.
        -- Reserve a constant 44px action and separate description/status; scales are only used above these.
        btn.Position=UDim2.new(.035,0,1,-66) btn.Size=UDim2.new(.93,0,0,44)
        description.Position=UDim2.new(portrait and .035 or .42,0,1,-99)
        description.Size=UDim2.new(portrait and .93 or .545,0,0,29)
        if portrait then
            view.Size=UDim2.new(.93,0,.52,-151)
        else
            list.Size=UDim2.new(.36,0,.82,-74)
            view.Size=UDim2.new(.545,0,.82,-151)
        end
        rotate(0)
        -- AbsoluteSize may settle after the first frame; recalculating only on a real size change.
        local resize=view:GetPropertyChangedSignal("AbsoluteSize"):Connect(function() if view.Parent then rotate(0) end end)
        view.Destroying:Connect(function() resize:Disconnect() end)
        actionTap=function()
            if busy or not gui or not item.available and not item.active then return end
            local current,epoch=gui,selectionEpoch
            local token=confirmation and confirmation.id==item.id and os.clock()<confirmation.untilAt and confirmation.token or nil
            busy=true
            local ok,response,challenge=pcall(function() return net:InvokeServer(item.active and "remove" or item.owned and "equip" or "buy",data.shop,item.id,token) end)
            busy=false
            if gui~=current then return end
            -- Catalogue updates are authoritative even if the player browsed another item while
            -- waiting. Only an unchanged selection may show the reply or arm its confirmation.
            if ok and type(response)=="table" then
                data=response
                if epoch==selectionEpoch then confirmation=nil notice="Коллекция обновлена" end
            elseif epoch==selectionEpoch then
                if ok and response=="confirm" and type(challenge)=="string" and #challenge<=64 then
                    confirmation={id=item.id,token=challenge,untilAt=os.clock()+9}
                    notice="Нажмите ещё раз для подтверждения"
                else
                    if response~="wait" then confirmation=nil end
                    notice=({cash="Недостаточно средств",unavailable="Модель недоступна",temporary="Сохранение недоступно",wait="Подождите секунду"})[tostring(response)] or "Операция недоступна"
                end
            end
            draw()
        end
        btn.Activated:Connect(actionTap)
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
        data=response selected=1 clearConfirmation() notice=""
        gui=Instance.new("ScreenGui") gui.Name="NYDBoutique" gui.DisplayOrder=121 gui.ResetOnSpawn=false gui.Parent=player:WaitForChild("PlayerGui")
        draw()
        local original=gui
        task.spawn(function()
            local size=ctx.camera().ViewportSize
            while gui==original do
                task.wait(.25)
                if not inShop() then close() break end
                if confirmation and os.clock()>=confirmation.untilAt then confirmation=nil notice="" draw() end
                if size~=ctx.camera().ViewportSize then size=ctx.camera().ViewportSize draw() end
            end
        end)
    end)
    ctx.input.InputBegan:Connect(function(key,processed) if not processed and gui and key.KeyCode==Enum.KeyCode.Escape then close() end end)
    local Players=game:GetService("Players")
    local visibility=B.newVisibility(player,function() return Players:GetPlayers() end,function() return workspace:FindFirstChild("NYDBoutiques") end)
    -- Sparse presentation-only tick; no workspace descent or watch scan on RenderStepped.
    task.spawn(function()
        while player.Parent do
            local cam=ctx.camera() if cam then visibility.tick(cam.CFrame.Position,ctx.G.quality) end
            task.wait(.6)
        end
        visibility.stop()
    end)
    ctx.G.boutique={close=close,visibility=visibility,orbit=function(delta) if orbit then orbit(delta) end end,previewMode=function() if modeToggle then modeToggle() end end,act=function() if actionTap then actionTap() end end,select=function(id)
        -- Local catalogue navigation only; no ownership, price or server state is changed.
        if gui and data then for k,i in ipairs(data.items) do if i.id==id then selected=k clearConfirmation() notice="" draw() return true end end end
        return false
    end}
end
return B
