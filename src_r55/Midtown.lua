-- Midtown loop. The roadway and long-distance silhouettes are always resident.
-- Smaller streetscape cells are built ahead, then evicted behind the driver.
local NY={}
local V,C,A=Vector3.new,CFrame.new,CFrame.Angles
local pi,sin,cos,abs=math.pi,math.sin,math.cos,math.abs
local M=Enum.Material
local stone,steel,glow,grass=M.Concrete,M.Metal,M.Neon,M.Grass
local charcoal,brass,white,amber=0x202835,0xBB905C,0xF5EFE1,0xFFC17A
-- R64: restrained avenue finish. Reuse the existing authored RGBA bay atlas; let the
-- real native glass substrate read through its daytime window pixels, not more emissive layers.
-- R125: six painted facades (tools/eye/facades.py) in place of one flat picture for the whole city: 1 brick with stone sills, 2 limestone, 3 glass,
-- 4 bands of windows, 5 loft, 6 post-war grid. The panes sit where the lit windows of the night are.
NY.FACADES={"134032196720694","140373718594720","107190912868467","123346765891786","125437472763310","120324071776049"}
function NY.facadeOf(material,v,x,z) -- which one a wall wears: the same wall always the same
    local n=math.sin(x*12.9898+z*78.233)*43758.5453 n-=math.floor(n)
    if material==Enum.Material.Glass then return 3 end
    if material==Enum.Material.Brick then return n<.6 and 1 or 5 end
    return ({2,6,4,1,2,6})[1+math.floor(n*5.999)]
end
NY.FACADE_FINISH={glassMin=.14,glassVariation=.12,arcadeTransparency=.14,corniceY=16.8,corniceZ=-.35,corniceHeight=3.6,corniceDepth=1.2}
function NY.facadeTextureTransparency(variation,glass)
    if glass then return NY.FACADE_FINISH.glassMin+variation*NY.FACADE_FINISH.glassVariation end
    return .04+variation*.14
end
function NY.boutiqueCornice(site,w)
    local f=NY.FACADE_FINISH
    return {name="BoutiquePodium_"..site.lot,cf=C(0,f.corniceY,f.corniceZ),size=V(w,f.corniceHeight,f.corniceDepth),
        color=site.boutique=="relic" and 0x383941 or 0xD4C9B9,mat=M.Marble,reflect=.08}
end
-- One import shared by all clients. Use only our named geometry; no scripts,
-- constraints or other asset descendants are inserted into the running game.
local kitNames={"Galerie","Bistro","Escape","Crown","Corner","Cistern","Scaffold","Kiosk","Basket","Foundry","Palisade","Prism"}
function NY.loadCityKit()
    local replicated=game:GetService("ReplicatedStorage")
    if replicated:FindFirstChild("MidtownKit") then return end
    local source
    for attempt=1,3 do
        local ok,model=pcall(function()
            return game:GetService("InsertService"):LoadAsset(74015482508865)
        end)
        if ok and model then source=model break end
        if attempt<3 then task.wait(attempt*2) end
    end
    if not source then warn("Midtown: import unavailable, retaining tiled elevations") return end
    local pieces,byName={},{}
    for _,p in ipairs(source:GetDescendants()) do
        if p:IsA("MeshPart") then
            table.insert(pieces,p)
            for _,key in ipairs(kitNames) do
                if string.find(p.Name,key,1,true) then byName[key]=p break end
            end
        end
    end
    -- Export nodes were laid out on the X axis, 38 m apart. Some importers rename nodes.
    table.sort(pieces,function(a,b) return a.CFrame.Position.X<b.CFrame.Position.X end)
    local ordered=#pieces==#kitNames
    for i=2,#pieces do
        if pieces[i].CFrame.Position.X-pieces[i-1].CFrame.Position.X<1 then ordered=false end
    end
    local ok,paint=pcall(function()
        return game:GetService("AssetService"):CreateSurfaceAppearanceAsync({
            ColorMap=Content.fromUri("rbxassetid://131627701447453"),
            RoughnessMap=Content.fromUri("rbxassetid://111702830634824")
        })
    end)
    local shelf=Instance.new("Folder")
    shelf.Name="MidtownKit"
    local total=0
    for i,key in ipairs(kitNames) do
        local p=byName[key] or (ordered and pieces[i])
        if p then
            local part=p:Clone()
            for _,item in ipairs(part:GetChildren()) do
                if not item:IsA("SurfaceAppearance") or (ok and paint) then item:Destroy() end
            end
            if ok and paint then paint:Clone().Parent=part end
            part.Name="Astra_"..key
            part.Anchored=true part.CanCollide=false part.CanQuery=false part.CanTouch=false
            part.Color=Color3.new(1,1,1)
            part.CFrame=part.CFrame.Rotation
            part.Parent=shelf
            total+=1
        end
    end
    source:Destroy()
    shelf:SetAttribute("Modules",total)
    shelf:SetAttribute("Atlas",ok and paint~=nil)
    shelf.Parent=replicated
    if total~=#kitNames then warn("Midtown: incomplete kit",total) end
end

local parcels={
    -- Fronts moved up to the sidewalk (15 studs from the kerb): Manhattan blocks meet the pavement.
    {-1982,763,1,142,104,90,1},
    {-1982,1213,1,112,94,104,1},
    {-1982,1357,1,112,94,160,1},
    {-1982,1508,1,126,104,132,1},
    {-1982,1622,1,84,94,104,1},
    {-1982,1973,1,132,104,118,1},
    {-1982,2111,1,132,116,104,1},
    {-1982,2238,1,112,104,132,1},
    {-1982,2356,1,106,104,90,1},
    {-1982,2723,1,132,116,104,1},
    {-1982,2864,1,132,116,90,1},
    {-1982,2998,1,126,116,146,1},
    {-1982,3141,1,112,76,118,1},
    {-1982,3263,1,84,76,146,1},
    {-1410,2713,-1,112,116,132,1},
    {-1410,2846,-1,142,104,160,1},
    {-1410,2997,-1,142,94,146,1},
    {-1410,3155,-1,126,116,146,1},
    {-1410,3265,-1,84,104,216,3},
    {-1350,2728,1,142,104,202,2},
    {-1350,2874,1,132,116,90,1},
    {-1350,3038,1,132,94,132,1},
    {-1350,3202,1,132,94,216,3},
    {-668,1213,-1,112,104,230,2},
    {-668,1359,-1,132,94,202,3},
    {-668,1505,-1,142,104,118,1},
    {-612,1213,1,112,94,202,2},
    {-612,1367,1,132,94,216,2},
    {-612,1502,1,126,104,146,1},
    {-612,1624,1,106,94,132,1},
    {-668,1978,-1,142,94,286,3},
    {-668,2126,-1,142,104,160,3},
    {-668,2262,-1,112,104,188,2},
    {-668,2384,-1,84,94,160,2},
    {-612,1973,1,132,116,230,2},
    {-612,2126,1,126,104,104,1},
    {-612,2250,1,112,104,104,1},
    {-612,2364,1,106,104,104,1},
    {-668,2713,-1,112,94,174,2},
    {-668,2831,-1,112,116,202,3},
    {-668,2963,-1,142,104,160,3},
    {-668,3111,-1,106,94,216,2},
    {-612,2713,1,112,104,146,1},
    {-612,2857,1,112,104,132,3},
    {-612,3016,1,142,94,230,2},
    {198,678,1,112,94,146,1},
    {198,814,1,112,104,174,2},
    {198,950,1,112,76,146,1},
    {142,1228,-1,142,104,174,3},
    {142,1371,-1,132,104,188,2},
    {142,1508,-1,132,104,258,3},
    {198,1520,1,126,104,90,1},
    {198,1655,1,126,76,160,1},
    {142,1970,-1,126,116,146,2},
    {142,2136,-1,142,94,160,3},
    {142,2282,-1,132,104,188,2},
    {198,1970,1,126,104,160,2},
    {198,2128,1,142,104,230,2},
    {198,2276,1,142,94,146,3},
    {198,2416,1,126,94,104,1},
    {142,2713,-1,112,116,174,2},
    {142,2840,-1,132,94,146,2},
    {142,2982,-1,142,116,160,2},
    {142,3114,-1,112,116,230,3},
    {198,2728,1,142,116,146,3},
    {198,2871,1,126,104,202,3},
    {198,3009,1,132,104,230,2},
    {782,568,-1,132,76,132,3},
    {782,732,-1,132,116,90,1},
    {782,859,-1,112,116,160,2},
    {838,688,1,112,94,202,3},
    {838,813,1,126,94,146,1},
    {838,974,1,132,76,216,2},
    {782,1213,-1,112,94,188,3},
    {782,1372,-1,142,116,230,2},
    {782,1530,-1,126,116,132,1},
    {838,1223,1,132,104,146,2},
    {838,1545,1,142,104,174,2},
    {838,1706,1,132,116,118,1},
    {782,1963,-1,112,116,146,2},
    {782,2107,-1,112,104,202,2},
    {782,2234,-1,132,94,90,1},
    {782,2377,-1,106,116,174,3},
    {838,1978,1,142,116,146,1},
    {838,2111,1,106,94,230,2},
    {838,2409,1,142,94,132,2},
    {782,2720,-1,126,94,160,2},
    {782,2848,-1,112,104,132,1},
    {782,2965,-1,112,116,244,3},
    {782,3116,-1,126,76,244,2},
    {782,3253,-1,84,76,160,3},
    {838,2728,1,142,94,188,2},
    {838,3117,1,112,94,244,3},
    {1172,558,-1,112,76,202,3},
    {1172,689,-1,132,76,146,1},
    {1172,816,-1,112,94,286,3},
    {1228,698,1,132,76,118,1},
    {1228,859,1,126,116,160,1},
    {1228,980,1,106,94,188,2},
    {1172,1223,-1,132,116,146,3},
    {1172,1540,-1,132,94,272,3},
    {1228,1220,1,126,94,118,1},
    {1228,1386,1,142,104,216,2},
    {1228,1529,1,126,104,132,1},
    {1228,1682,1,132,104,202,2},
    {1172,1963,-1,112,104,202,2},
    {1172,2088,-1,126,104,90,1},
    {1172,2378,-1,84,94,90,1},
    {1228,1973,1,132,104,230,2},
    {1228,2119,1,142,94,146,2},
    {1228,2267,1,142,104,132,3},
    {1228,2406,1,126,76,272,3},
    {1172,2728,-1,142,104,188,3},
    {1172,2846,-1,84,116,174,2},
    {1172,3123,-1,126,76,174,3},
    {1172,3247,-1,112,76,244,2},
    {1228,3083,1,112,94,272,3},
    {1812,693,-1,142,116,146,1},
    {1812,835,-1,132,116,216,3},
    {1868,573,1,142,76,132,3},
    {1868,709,1,112,104,160,2},
    {1868,855,1,132,94,118,3},
    {1812,1213,-1,112,116,160,1},
    {1812,1340,-1,132,94,132,1},
    {1812,1482,-1,142,116,272,3},
    {1812,1619,-1,84,104,160,1},
    {1868,1228,1,142,104,216,2},
    {1868,1402,1,142,116,146,2},
    {1868,1571,1,132,94,174,2},
    {1812,1973,-1,132,94,174,2},
    {1812,2100,-1,112,116,146,1},
    {1812,2228,-1,132,104,90,1},
    {1812,2359,-1,112,94,146,2},
    {1868,1970,1,126,116,216,3},
    {1868,2128,1,142,104,118,3},
    {1868,2286,1,126,94,188,2},
    {1812,2713,-1,112,76,174,2},
    {1812,2857,-1,112,76,132,2},
    {1812,3139,-1,84,104,230,2},
    {1868,2723,1,132,94,230,2},
    {1868,2858,1,126,76,202,2},
    {1868,3008,1,126,104,132,2},
    {1868,3166,1,126,76,244,3},
    {-1037,1129,0,126,116,146,3},
    {-887,1129,0,126,104,132,2},
    {-427,1129,0,106,104,188,2},
    {-122,1129,0,132,104,272,3},
    {593,1129,0,106,94,216,3},
    {1412,1129,0,84,94,160,1},
    {-867,1879,0,106,116,146,1},
    {-418,1879,0,84,94,244,3},
    {-128,1879,0,112,116,202,3},
    {582,1879,0,84,104,174,3},
    {1422,1879,0,84,94,90,1},
    {-1608,2629,0,84,94,118,1},
    {-1158,2629,0,84,94,216,2},
    {-864,2629,0,106,76,174,2},
    {-417,2629,0,106,104,160,3},
    {-136,2629,0,112,94,244,3},
    {593,2629,0,106,104,146,3},
}

NY.patrolLots=parcels
function NY.roofs(Reg)
        local start=Reg.places and Reg.places[1] and Reg.places[1].start or {x=-10500,z=460}
        local list={}
        for i,lot in ipairs(NY.patrolLots) do
            local x,z,angle,w,d,h=table.unpack(lot)
            if i~=Reg.bank.lot and not (Reg.byLot and Reg.byLot[i]) and i~=144 and i~=145 and i~=146 and i~=147 and h<=220 then
                local wx=Reg.origin+x
                list[#list+1]={i=i,dist=math.min((wx-start.x)^2+(z-start.z)^2,(x-930)^2+(z-1120)^2,(x+320)^2+(z-2760)^2,(x-940)^2+(z-2700)^2),t=CFrame.new(wx,0,z)*CFrame.Angles(0,angle*math.pi/2,0),w=w,d=d,h=h}
            end
        end
        table.sort(list,function(a,b)
            if a.dist==b.dist then return a.i<b.i end
            return a.dist<b.dist
        end)
        local picked={}
        for i=1,math.min(28,#list) do picked[list[i].i]=true end
        return list,picked

end
function NY.build(G,R,folder,progress)
    local space=R.world()
    G.capture=space
    local X=R.origin
    G.crossings={}
    local seed=Random.new(572)
    local cells,lights,signals,roads={},{},{},{}
    local heads={} -- every street lamp head for the nearest directional light pool
    G.lampHeads=heads
    local streetStats={}
    G.streetLightingStats=streetStats
    -- MaterialVariant maps are not writable in a running game. The existing uploaded wet asphalt
    -- maps are assembled into the place by build_place.py; on old/test places use native Asphalt.
    local wetVariant=""
    local mat=game:GetService("MaterialService"):FindFirstChild("NYDWetAsphalt")
    if mat and mat:IsA("MaterialVariant") and mat.BaseMaterial==M.Asphalt then wetVariant=mat.Name end
    -- R55: what shines in the street shines after dark. Neon parts and lamp heads are made dull while it is day; at dusk the
    -- tick walks through them a few hundred at a time.
    local burning=G.lightsOn==true
    local strips,turn={},nil
    local OFF=Color3.fromRGB(176,174,166)
    local function dusk(p,night,day) -- night: colour of the light, day: colour of the thing itself
        -- R58: a warm evening instead of coloured neon: every lit strip, sign and window leans towards lamp light
        do
            local h,s,v=night:ToHSV()
            local warm=h>.04 and h<.17 and 1 or 0
            if s>.18 and warm==0 then night=night:Lerp(Color3.fromRGB(255,214,165),.72) elseif s>.62 then night=Color3.fromHSV(h,.55,v) end
        end
        local e={p,night,day}
        strips[#strips+1]=e
        p.Material=burning and glow or M.SmoothPlastic p.Color=burning and night or day
        return p
    end
    local function head(p,h) heads[#heads+1]={p,p.CFrame.Position,nil,h} local e=strips[#strips] if e and e[1]==p then e[3]=OFF p.Color=burning and e[2] or OFF else dusk(p,p.Color,OFF) end return p end
    local function offRoad(pos,margin,skip)
        local x,z=pos.X,pos.Z
        for _,e in ipairs(R.cells[math.floor(x/160)*1000+math.floor(z/160)] or {}) do
            if e~=skip then
                local u,v=x-e.a.x,z-e.a.z
                local s=math.clamp(u*e.dx+v*e.dz,0,e.len)
                if (u-s*e.dx)^2+(v-s*e.dz)^2<(e.curb+margin)^2 then return false end
            end
        end
        return true
    end
    local function rand(a,b)return seed:NextNumber(a,b) end
    -- R123: why the day looked like candy: 46 % of all walls were blue with a saturation of .26 to .61, under a blue sky and in blue
    -- shade; the evening is orange and takes that away. Big walls keep their tone, but as glass and steel have it: grey first, blue second.
    local quiet={}
    local function calm(c)
        local q=quiet[c] if q then return q end
        local h,s,v=(typeof(c)=="Color3" and c or G.color(c)):ToHSV()
        if h>.47 and h<.70 and s>.12 then s,h,v=.12+(s-.12)*.3,h+(.585-h)*.5,math.min(1,v*1.03)
        elseif s>.30 then s=.30+(s-.30)*.55 else quiet[c]=c return c end
        q=Color3.fromHSV(h,s,v) quiet[c]=q return q
    end
    local function P(m,t,w,h,d,c,mat,r)
        if (h>6 and math.max(w,d)>10 or h>30) and mat~=glow and c then c=calm(c) end -- R128: the ribs of the towers too, they stood there turquoise
        local p=G.part(m,t,V(w,h,d),c,mat,nil,nil,r)
        if mat==glow then local on=p.Color dusk(p,on,on:Lerp(OFF,.55)) end
        return p
    end
    -- A tower box standing on cf (y=0 at cf). If a flat lives in it, its storey stays open towards the panorama and the
    -- box is built as a lower part, an upper part and a solid back and sides around the flat.
    local function storeys(key,cf,w,h,d,paint,mat,refl)
        local f=R.flatBy[key]
        local foot=cf.Position.Y
        if not f or f.y<foot+4 or f.y>foot+h-20 then return P(folder,cf*C(0,h/2,0),w,h,d,paint,mat,refl) end
        local y0,y1=f.y-foot-1.1,f.y-foot+(f.tall or 15)+1.2
        local low=P(folder,cf*C(0,y0/2,0),w,y0,d,paint,mat,refl)
        local top=P(folder,cf*C(0,(y1+h)/2,0),w,h-y1,d,paint,mat,refl)
        local side=(f.bw-f.wide)/2
        local deep=f.bd-42.6
        if deep>1 then P(folder,f.mid*C(0,(y1+y0)/2-f.y+foot,f.bd/2-deep/2),f.bw,y1-y0,deep,paint,mat,refl) end
        if side>1 then for _,q in ipairs({-1,1}) do
            P(folder,f.mid*C(q*(f.bw-side)/2,(y1+y0)/2-f.y+foot,-f.bd/2+21.3),side,y1-y0,42.6,paint,mat,refl)
        end end
        return low,top
    end
    -- lit night windows for y0..y1 of a facade, leaving an open storey free
    local function glazed(front,w,y0,y1,spacing,id,reach,band)
        if not G.glaze then return end
        local spans=band and {{y0,band[1]-1},{band[2]+1,y1}} or {{y0,y1}}
        for _,s in ipairs(spans) do
            local rows=math.floor((s[2]-s[1])/14)
            if rows>0 then G.glaze(folder,front*C(0,s[1]+rows*7,0),w,rows*14,spacing,id,reach) end
        end
    end
    local function openBand(key,foot)
        local f=R.flatBy[key]
        return f and {f.y-foot-1.1,f.y-foot+(f.tall or 15)+1.2}
    end
    local function panel(m,t,w,h,txt,bg,fg)
        local p=P(m,t,w,h,.26,bg or 0x132A31,steel)
        local label=G.sign(p,txt,fg or white,nil,math.floor(150*w/h))
        label.Font=({Enum.Font.GothamBold,Enum.Font.Garamond,Enum.Font.SourceSansBold,Enum.Font.Code})[1+#txt%4]
        return p
    end
    local function cell(cf,range,fn)
        local pos=cf.Position
        cells[#cells+1]={x=pos.X,z=pos.Z,range=range,build=fn}
    end
    local replicated=game:GetService("ReplicatedStorage")
    local kit
    local function fit(m,name,cf,w,h,d)
        if not kit or (G.quality or 1)<3 then return end
        local src=kit:FindFirstChild("Astra_"..name)
        if not src then return end
        local p=src:Clone()
        local rot=src.CFrame.Rotation
        local size=rot:VectorToObjectSpace(V(w,h,d))
        p.Size=V(abs(size.X),abs(size.Y),abs(size.Z))
        p.CFrame=cf*rot
        p.CastShadow=name~="Prism" and name~="Foundry" and name~="Palisade"
        p.Parent=m
        return p
    end
    -- Variety: every building mass gets its own paint drift, window rhythm, tint and roof.
    -- Values come from a position hash, so the city is identical for all players and between visits.
    local function noise(x,z,k) local n=sin(x*12.9898+z*78.233+k*37.719)*43758.5453 return n-math.floor(n) end
    local tints={Color3.fromRGB(255,255,255),Color3.fromRGB(255,238,214),Color3.fromRGB(214,228,255),
        Color3.fromRGB(196,198,204),Color3.fromRGB(255,224,196),Color3.fromRGB(228,255,240)}
    local function bit(parent,cf,size,color,mat,shape)
        local b=Instance.new("Part")
        b.Anchored=true b.CanCollide=false b.CanQuery=false b.CanTouch=false
        b.TopSurface=Enum.SurfaceType.Smooth b.BottomSurface=Enum.SurfaceType.Smooth
        if shape then b.Shape=shape end
        b.Size=size b.CFrame=cf b.Color=color b.Material=mat or stone
        b.CastShadow=(G.quality or 2)>=3
        b.Parent=parent
        return b
    end
    local function rooftop(p,r1,r2,r3)
        local q=G.quality or 2
        local s=p.Size
        if q<2 or s.X<22 or s.Z<22 or s.Y<34 or s.Y>420 then return end
        local parent=p
        local top=p.CFrame*C((r2-.5)*s.X*.42,s.Y/2,(r3-.5)*s.Z*.42)
        local kind=math.floor(noise(r1*97,r2*89,7)*10)
        if kind>=6 then return end -- plain roof on four buildings in ten
        kind=({0,0,3,4,5,6})[kind+1]
        local cyl=Enum.PartType.Cylinder
        local up=A(0,0,pi/2)
        if kind==0 then
            -- Manhattan water tower: steel legs, platform, timber tank with hoops and a conical cap.
            local wood=Color3.fromRGB(104+math.floor(r2*44),72+math.floor(r3*26),52)
            local iron=Color3.fromRGB(38,38,42)
            local r=3.6+r3*1.6
            for _,c in ipairs({{-1,-1},{1,-1},{-1,1},{1,1}}) do bit(parent,top*C(c[1]*r*.62,4.2,c[2]*r*.62),V(.55,8.4,.55),iron,steel) end
            bit(parent,top*C(0,8.6,0),V(r*2.1,.45,r*2.1),iron,steel)
            local tank=6.5+r2*3
            bit(parent,top*C(0,8.8+tank/2,0)*up,V(tank,r*2,r*2),wood,M.WoodPlanks,cyl)
            if q>=3 then
                for _,y in ipairs({.22,.55,.85}) do bit(parent,top*C(0,8.8+tank*y,0)*up,V(.25,r*2+.18,r*2+.18),iron,steel,cyl) end
            end
            bit(parent,top*C(0,9.4+tank,0)*up,V(1.1,r*2+.3,r*2+.3),iron,steel,cyl)
            bit(parent,top*C(0,10.4+tank,0)*up,V(1,r*1.35,r*1.35),iron,steel,cyl)
            bit(parent,top*C(0,11.2+tank,0)*up,V(.8,r*.7,r*.7),iron,steel,cyl)
        elseif kind==3 then
            -- Plant room with a louvre band and condenser boxes.
            local box=bit(parent,top*C(0,4,0),V(s.X*.32,8,s.Z*.28),p.Color:Lerp(Color3.new(.6,.6,.6),.4),stone)
            bit(parent,box.CFrame*C(0,1.5,-box.Size.Z/2-.05),V(box.Size.X*.8,2.2,.1),Color3.fromRGB(58,62,66),steel)
            for i=-1,1 do bit(parent,top*C(i*5,1.6,s.Z*.22),V(3.6,3.2,3.6),Color3.fromRGB(176,178,180),steel) end
        elseif kind==4 then
            -- Setback penthouse with a dark glass band.
            local w,d=s.X*(.4+r2*.2),s.Z*(.4+r3*.2)
            bit(parent,top*C(0,6,0),V(w,12,d),p.Color,p.Material)
            bit(parent,top*C(0,7,-d/2-.05),V(w*.9,4,.1),Color3.fromRGB(40,52,64),M.Glass)
            bit(parent,top*C(0,12.4,0),V(w+1.2,.8,d+1.2),p.Color:Lerp(Color3.new(1,1,1),.25),stone)
        elseif kind==5 and s.Y>110 then
            -- Broadcast mast with a red aircraft light.
            bit(parent,top*C(0,2,0),V(6,4,6),Color3.fromRGB(90,92,96),steel)
            bit(parent,top*C(0,4+16,0),V(.7,32,.7),Color3.fromRGB(70,72,76),steel)
            bit(parent,top*C(0,36.5,0),V(1,1,1),Color3.fromRGB(255,40,30),M.Neon,Enum.PartType.Ball)
        else
            -- Roof garden: planters and small trees on a terrace.
            for i=1,3 do
                local x,z=(noise(i,r1,5)-.5)*s.X*.5,(noise(i,r2,6)-.5)*s.Z*.5
                bit(parent,top*C(x,.9,z),V(5,1.8,5),Color3.fromRGB(120,112,104),stone)
                if q>=3 then bit(parent,top*C(x,4.2,z),V(4.2,4.2,4.2),Color3.fromRGB(64+math.floor(r3*30),96,58),grass,Enum.PartType.Ball) end
            end
        end
    end
    local function windows(p,faces,plain,avenueGlass)
        local pos=p.CFrame.Position
        local r1,r2,r3,r4=noise(pos.X,pos.Z,1),noise(pos.X,pos.Z,2),noise(pos.X,pos.Z,3),noise(pos.X,pos.Z,4)
        pcall(function()
            local h,s,v=p.Color:ToHSV()
            p.Color=Color3.fromHSV((h+(r1-.5)*.06)%1,math.clamp(s*(.75+r2*.5),0,1),math.clamp(v*(.82+r3*.34),0,1))
        end)
        local u=({92,104,118,132,150})[1+math.floor(r1*5)]
        local vv=({98,112,126})[1+math.floor(r2*3)]
        local tint=tints[1+math.floor(r3*#tints)]
        for _,face in ipairs(faces) do
            do
                local tile=Instance.new("Texture")
                tile.Texture="rbxassetid://"..NY.FACADES[NY.facadeOf(p.Material,r4,pos.X,pos.Z)]
                tile.Face=face
                tile.StudsPerTileU=u tile.StudsPerTileV=vv
                tile.OffsetStudsU=math.floor(r4*u) tile.OffsetStudsV=math.floor(r1*vv*.5)
                tile.Color3=tint
                local glass=avenueGlass==true and p.Material==M.Glass
                if glass then tile.Name="NYDAvenueGlass" end
                tile.Transparency=NY.facadeTextureTransparency(r2,glass)
                tile.Parent=p
            end
        end
        -- Roofs go on after the generator has finished shaping the block, so they always sit on the final top.
        if not plain and task and task.defer then task.defer(function() if p.Parent then pcall(rooftop,p,r1,r2,r3) end end) end
    end
    local N=Enum.NormalId
    local returns={N.Right,N.Left,N.Back}
    local skins={"Foundry","Palisade","Prism"}
    local function dress(m,t,w,h,id,q,depth)
        if q<3 or not kit then return false end
        local store=noise(id,h,12)<.45 and "Bistro" or "Galerie"
        local rich=fit(m,store,t*C(0,7.36,-depth-2.85),w*.56,14.4,6)
        fit(m,"Crown",t*C(0,20,-depth-1.6),w,3.8,4.6)
        if q==4 then
            fit(m,"Corner",t*C(w*.47,10,-depth),5,20,5)
            if id%3==1 and h>80 then fit(m,"Escape",t*C(-w*.26,49,-depth-4),26,48,7) end
        end
        return rich~=nil
    end
    local function detail(m,t,j)
        if j%5==1 then fit(m,"Kiosk",t*C(5,5.55,0)*A(0,pi/2,0),11,11,8)
        else fit(m,"Basket",t*C(0,1.83,-5),3.1,3.66,3.1) end
        if j%3==1 then
            local s=P(m,t*C(-9,.036,10),3.2,.06,4.5,0x3B3B40,steel)
            if G.effects then
                local steam=Instance.new("ParticleEmitter")
                steam.Texture="rbxasset://textures/particles/smoke_main.dds"
                steam.Rate=G.quality==4 and 4 or 2
                steam.Lifetime=NumberRange.new(1.5,2.4)
                steam.Speed=NumberRange.new(2.5,4.1)
                steam.Acceleration=V(1.1,1.7,.34)
                steam.Size=NumberSequence.new(1.65,7)
                steam.RotSpeed=NumberRange.new(-16,21)
                steam.Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,1),NumberSequenceKeypoint.new(.24,.79),NumberSequenceKeypoint.new(1,1)})
                steam.LightInfluence=.55 steam.Parent=s
                G.steams=G.steams or {} G.steams[#G.steams+1]={e=steam,rate=steam.Rate}
            end
        end
    end
    local pools=setmetatable({},{__mode="k"})
    local function puddle(m,t)
        local p=G.part(m,t*A(0,.14,0),V(3.9,.04,13.2),0x52667A,M.SmoothPlastic,Enum.PartType.Ball,.35,.37)
        pools[p]=true
        p.Transparency=((G.quality or 2)>=2 and G.wet) and .35 or 1
    end
    local function updatePools(wet)
        for p in pairs(pools) do
            if p.Parent then p.Transparency=wet and .35 or 1 else pools[p]=nil end
        end
    end
    local function grove(m,t,id,q)
        if q>=3 and (G.quality or 1)>=3 and type(G.leafMesh)=="table" and G.leafMesh[7] then
            for i=-1,1,2 do
                local h=22+(id*9+i*7)%18
                G.tree(m,t*C(i*29,0,-18-8*cos(id+i)),h,math.abs(5*id+i),q)
            end
            if q==4 and id%2==0 then G.tree(m,t*C(13,0,-9),10,math.abs(id),3) end
        end
    end
    -- Street lamps now illuminate the actual road, facades and cars. A faint air shaft is only
    -- visible in mist/rain instead of a bright billboard cone in clear weather.
    local SHAFT,HALO="rbxassetid://131751732554179","rbxassetid://112338912329081"
    local function cone(item,show,haze)
        local c=item[3]
        if c==nil then
            local host=item[1]
            if not host or not host:IsA("BasePart") then item[3]=false return end
            -- city parts are not queryable, so the lamp height is known from where it was built
            local top=host.CFrame.Position
            local drop=(item[4] or 20)-.15
            if drop<5 then item[3]=false return end
            local col=Color3.fromRGB(255,214,160)
            local a0=Instance.new("Attachment") a0.Name="ConeTop" a0.Parent=host a0.WorldPosition=top-Vector3.new(0,.35,0)
            local a1=Instance.new("Attachment") a1.Name="ConeFoot" a1.Parent=host a1.WorldPosition=Vector3.new(top.X,top.Y-drop+.2,top.Z)
            local beam=Instance.new("Beam")
            beam.Attachment0=a0 beam.Attachment1=a1 beam.Texture=SHAFT beam.TextureMode=Enum.TextureMode.Stretch
            beam.FaceCamera=true beam.LightEmission=1 beam.LightInfluence=0 beam.Segments=1 beam.Brightness=.54
            beam.Width0=1.1 beam.Width1=math.clamp(drop*.62,7,17) beam.Color=ColorSequence.new(col)
            beam.Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,.80),NumberSequenceKeypoint.new(.55,.92),NumberSequenceKeypoint.new(1,1)})
            beam.Enabled=false beam.Parent=host
            local gui=Instance.new("BillboardGui")
            gui.Size=UDim2.fromScale(3.2,3.2) gui.LightInfluence=0 gui.MaxDistance=240 gui.Adornee=host gui.Enabled=false
            local img=Instance.new("ImageLabel")
            img.BackgroundTransparency=1 img.Size=UDim2.fromScale(1,1) img.Image=HALO img.ImageColor3=col img.ImageTransparency=.52
            img.Parent=gui gui.Parent=host
            c={beam,gui} item[3]=c
        end
        if not c then return end
        local shaft=show and haze
        if c[1].Enabled~=shaft then c[1].Enabled=shaft end
        if c[2].Enabled~=show then c[2].Enabled=show end
    end
    -- The cheapest way to select nearby lights is a small, bounded insertion list. Prefer last
    -- frame's light on an almost-equal distance (hysteresis), not whichever cell was built last.
    local function nearest(items,cap,reach,x,z)
        local chosen,scores,wanted={},{},{}
        for i=#items,1,-1 do
            local item=items[i]
            if not item[1].Parent then
                items[i]=items[#items] items[#items]=nil
            elseif cap>0 and not item.off then
                local p=item[2]
                local d=(p.X-x)^2+(p.Z-z)^2
                local score=d*(item.chosen and .86 or 1)
                if d<reach and (#chosen<cap or score<scores[#scores]) then
                    local j=#chosen+1
                    while j>1 and scores[j-1]>score do j-=1 end
                    table.insert(chosen,j,item) table.insert(scores,j,score)
                    if #chosen>cap then chosen[#chosen]=nil scores[#scores]=nil end
                end
            end
        end
        for _,item in ipairs(chosen) do wanted[item]=true end
        for _,item in ipairs(items) do item.chosen=wanted[item]==true end
        return chosen,wanted
    end
    -- A bounded pool keeps the real lights alive across detail-cell creation and destruction.
    -- No geometry visible to the player is manufactured; these are invisible, non-colliding anchors.
    local streetPool={}
    local function illuminate(chosen,count,q)
        local n=math.min(count,#chosen)
        local wanted={}
        for i=1,n do wanted[chosen[i]]=true end
        for _,slot in ipairs(streetPool) do
            if slot.item and not wanted[slot.item] then
                slot.item.slot=nil slot.item=nil slot.light.Enabled=false
            end
        end
        local shadows=0
        for i=1,n do
            local item=chosen[i]
            local slot=item.slot
            if not slot then
                for _,p in ipairs(streetPool) do if not p.item then slot=p break end end
                if not slot then
                    local host=Instance.new("Part")
                    host.Name="NYDStreetLightAnchor" host.Size=V(.1,.1,.1) host.Transparency=1
                    host.Anchored=true host.CanCollide=false host.CanTouch=false host.CanQuery=false host.CastShadow=false
                    host.CFrame=C(item[2]-V(0,.35,0)) host.Parent=folder
                    local bulb=Instance.new("SpotLight")
                    bulb.Name="NYDStreetLight" bulb.Face=Enum.NormalId.Bottom
                    bulb.Range=48 bulb.Angle=106 bulb.Brightness=1.55 bulb.Color=Color3.fromRGB(255,221,176)
                    bulb.Shadows=false bulb.Enabled=false bulb.Parent=host
                    slot={host=host,light=bulb} streetPool[#streetPool+1]=slot
                end
                slot.item=item item.slot=slot
                slot.host.CFrame=C(item[2]-V(0,.35,0))
            end
            local shadow=q==4 and i<=2
            if slot.light.Shadows~=shadow then slot.light.Shadows=shadow end
            if not slot.light.Enabled then slot.light.Enabled=true end
            if shadow then shadows+=1 end
        end
        return n,shadows
    end
    local function lamp(p,r,b)
        local l=Instance.new("PointLight")
        l.Brightness=b l.Range=r l.Color=p.Color l.Enabled=false l.Parent=p
        lights[#lights+1]={l,p.Position}
    end
    local function ground(x,z,w,d,y,c,mat)
        return P(folder,C(X+x,y-3,z),w,6,d,c,mat)
    end
    local edge=R.bounds
    -- Solid island, continuous sea walls and decorative riverbank outside the rails.
    for i=-1,1 do
        for j=0,3 do
            local z=edge.north+761.25+j*1522.5
            ground(i*1960,z,1960,1522.5,-.4,0x64666A,stone)
            if i~=0 then
                -- R55: the river is real water (server, module Water); here only its dark bed and the foot of the quay wall
                ground(i*3800,z,1720,1522.5,-13.4,0x436977,M.SmoothPlastic)
                P(folder,C(X+i*2938,-9.6,z),4,9,1522.5,0x565A58,stone)
                ground(i*2890,z,100,1522.5,-.05,0x98958D,stone)
                if i==1 then continue end
                local rail=C(X+i*2936,0,z)
                -- R97: a gap of 68 studs where 42nd Street leaves for LUNA SHORE
                for _,q in ipairs({{math.max(1962,z-761.5),z+761.5}}) do if q[2]<=q[1] then continue end -- R149: open where REDWATER begins
                    local r=C(X+i*2936,0,(q[1]+q[2])/2) P(folder,r*C(0,1.3,0),5,3.8,q[2]-q[1],0x656665,stone) P(folder,r*C(0,4.35,0),1.35,.47,q[2]-q[1],charcoal,steel)
                end
                for k=-7,7 do
                    local f=rail*C(-i*9,0,100*k)
                    if z+100*k<1975 then continue end -- R154: north of REDWATER the land goes on
                    G.post(function()
                    P(folder,f*C(0,8,0),.55,16,.55,charcoal,steel)
                    head(P(folder,f*C(0,16,0),2.5,2.1,2.5,0xFFDEAA,glow),16)
                    end)
                    P(folder,f*C(i*9,2,0),3,5.1,3,0x918D84,stone)
                end
            end
        end
        for _,z in ipairs({edge.north+4,edge.south-4}) do
            if z>0 and i~=0 then -- R107: to the north the land goes on, R154: and to the south too: a low wall is left only at the two corners, where the water begins
                local f=C(X+i*2822,0,z) P(folder,f*C(0,1.7,0),236,4.4,6,0x787571,M.Cobblestone) P(folder,f*C(0,4.35,0),236,.48,1.4,charcoal,steel) for k=-1,1 do P(folder,f*C(k*100,2,0),5,5,7,0xB6ACA1,stone) end
            end
        end
    end
    -- R174: the two rows of grey towers in the sea (the "far bank") are gone: from a jet one saw that they stand in the water
    ground(0,-1447,1970,235,-.14,0x51673E,grass)
    -- R49: raised pavement over every block, from kerb to kerb (R.blocks), with a pale kerb stone along the streets.
    -- R149: the same slabs lay everywhere. Now every block between two avenues and two streets has a stuff of its own; pieces of one block share it.
    local STUFF={{0x8E8B84,M.Concrete},{0x85827B,M.Pavement},{0x6F6E72,M.Granite},{0xA89E8C,M.Limestone},{0x7F5D4E,M.Brick},{0x76726B,M.Cobblestone},{0x646A6F,M.Slate},{0x9A958A,M.Concrete}}
    local AV,ST={-2760,-2010,-1380,-640,170,810,1200,1840,2750},{44,445,1100,1850,2600,3360,4250}
    local function stuff(x,z)
        local a,s=0,0 for i,v in ipairs(AV) do if x>v then a=i end end for i,v in ipairs(ST) do if z>v then s=i end end
        if a==0 or a>=#AV then return STUFF[2] end if x<-2790+200 and x<-2600 then return STUFF[1] end
        if a==3 or a==2 and s>=3 and s<=5 then return STUFF[3] end -- Broadway and the squares: dark granite
        if a==4 or a==5 then return s%2==0 and STUFF[4] or STUFF[1] end -- the avenues of the shops: pale limestone, smooth concrete
        return STUFF[({7,2,5,8,6,1})[(a*2+s*3)%6+1]]
    end
    for i,b in ipairs(R.blocks) do
        local w,d=b[3]-b[1],b[4]-b[2] local q=stuff((b[1]+b[3])/2,(b[2]+b[4])/2)
        P(folder,C(X+(b[1]+b[3])/2,-.14,(b[2]+b[4])/2),w,.6,d,q[1],q[2]).CastShadow=false
    end
    for _,k in ipairs(R.kerbs) do
        local w,d=math.max(k[3]-k[1],1),math.max(k[4]-k[2],1)
        P(folder,C(X+(k[1]+k[3])/2,.02,(k[2]+k[4])/2),w,.62,d,0xAAA59B,stone).CastShadow=false
    end
    -- East River Greenway. Only nearby quays receive fittings and boats.
    local launches={}
    local function harbor()
        local iron,wood,teal=0x30414B,0x9E7150,0x195761
        local function beacon(m,f)
            G.post(function()
            P(m,f*C(0,7.5,0),.48,15,.48,iron,steel)
            P(m,f*C(0,1.3,0),1.06,2.6,1.06,iron,steel)
            P(m,f*C(0,15,0),2.6,.4,2.6,iron,steel)
            local bulb=head(P(m,f*C(0,13.89,0),1.56,1.91,1.56,0xFFDEAA,glow),13.89)
            lamp(bulb,30,1.26)
            end)
        end
        local function seat(m,f,q)
            for _,i in ipairs({1,-1}) do
                P(m,f*C(4*i,1,0),.43,2,2.43,iron,steel)
                P(m,f*C(4*i,2.66,1.05)*A(.14,0,0),.32,2.8,.33,iron,steel)
            end
            for j=0,(q>=3 and 2 or 0) do
                local s=q>=3 and .76 or 2.45
                P(m,f*C(0,1.89,(j-1)*.84*(q>=3 and 1 or 0)),10.7,.32,s,wood,M.WoodPlanks)
                P(m,f*C(0,(q>=3 and 2.38+j*.72 or 3.1),.85+.08*j)*A(.14,0,0),10.7,s*.82,.23,wood,M.WoodPlanks)
            end
        end
        R.quay(function(kind,x,z,w,d)
            local t=C(x,0,z)
            if kind=="Deck" then
                P(folder,t*C(0,-.55,0),w,1.12,d,0xAF8F72,M.WoodPlanks).Name="RiverPier"
                return
            end
            local sea=kind=="SeaWall"
            if d>w then t=t*A(0,pi/2,0) w,d=d,w end
            P(folder,t*C(0,sea and -1.96 or -.65,0),w,sea and 5.84 or 2.5,d,sea and 0x8B8B81 or iron,sea and stone or steel)
            -- Top rail and cables use one car contact volume matching the server.
            space.add(t*C(0,1.94,0),V(w,4,d),steel)
            for _,y in ipairs({1.59,2.55,3.8}) do
                local width=y>3 and .47 or .14
                P(folder,t*C(0,y,0),w,width,width,y>3 and iron or 0x7B8787,steel,.14)
            end
            local count=math.ceil(w/17)
            for j=0,count do P(folder,t*C((j/count-.5)*w,1.9,0),.46,4,.46,iron,steel) end
        end)
        -- Paving bands and lane inlays run north-south across the whole esplanade.
        for j=0,3 do
            local t=C(X+2858,0,edge.north+761.25+j*1522.5)
            P(folder,t*C(0,-.21,0),24,.39,1522.5,0x657876,M.Asphalt)
            for _,side in ipairs({-1,1}) do
                P(folder,t*C(side*11.7,.001,0),.46,.035,1522.5,0xD4D4BE)
                P(folder,t*C(51+side*7,-.02,0),1,.1,1522.5,0xC4BCA8,M.Cobblestone)
            end
        end
        for j=0,45 do
            local z=-1490+j*130
            local t=C(X+2927,0,z)
            local open=abs(z-2600)>52 and not R.gap(z,14)
            for _,row in ipairs(R.piers) do if abs(z-row[1])<36 then open=false end end
            if R.beach and z>R.beach[2]-10 and z<R.beach[4]+10 then open=false end
            if open then beacon(folder,t) end
            cell(t,445,function(m,q)
                for k=-2,2 do P(m,t*C(-69,.02,k*26),.34,.04,9,0xCCC494) end
                if open and j%2==0 then
                    seat(m,t*C(-11,0,9)*A(0,-pi/2,0),q)
                    if q>1 then G.tree(m,t*C(-7,0,-12),21+j%11,162+j,q) end
                end
                if q>=3 then
                    for k=-3,3 do
                        P(m,t*C(-22,-.042,k*18.57),67,.024,.135,0x666B69,stone)
                        local f=t*C(9,0,k*18.57)
                        for s=-2,2 do
                            local clear=abs(f.Position.Z+s*3.1-2600)>40 and not R.gap(f.Position.Z+s*3.1,1) and not (R.beach and f.Position.Z+s*3.1>R.beach[2]-1 and f.Position.Z+s*3.1<R.beach[4]+1)
                            for _,row in ipairs(R.piers) do
                                if abs(f.Position.Z+s*3.1-row[1])<row[3]*.5 then clear=false break end
                            end
                            if clear then P(m,f*C(0,2.31,s*3.1),.16,2.81,.16,iron,steel) end
                        end
                    end
                end
            end)
        end
        local function launch(m,cf,id,q,moored)
            -- A chine, tumblehome and a tapering bow. Watercraft cannot enter the street index.
            local old=G.capture G.capture=nil
            local hull=G.group(m,"East River Launch")
            local paint=({0x813D2F,0x1B485C,0xE2DFD1,0x286967,0x303C55})[id%5+1]
            local function panel4(a,b,c,d,shade,mat)
                G.quad(hull,cf*a,cf*b,cf*c,cf*d,shade,mat,nil,.09,.08)
            end
            local prev
            for _,v in ipairs({{15,4.7,2.9},{-4,5.6,3},{-11,4.1,3.6},{-18,.12,4.4}}) do
                local z,w,y=table.unpack(v)
                local cur={V(-w,y,z),V(-w*.74,-.56,z),V(w*.74,-.56,z),V(w,y,z)}
                if prev then
                    for _,s in ipairs({1,3}) do
                        panel4(prev[s],cur[s],cur[s+1],prev[s+1],paint,steel)
                        local k=s==1 and 1 or 4
                        G.line(hull,cf*prev[k],cf*cur[k],.37,white,steel)
                    end
                    panel4(prev[1],cur[1],cur[4],prev[4],0xD2BEA2,M.WoodPlanks)
                else panel4(cur[1],cur[2],cur[3],cur[4],paint,steel) end
                prev=cur
            end
            P(hull,cf*C(0,4,.6),8.6,2.35,12.6,white,steel)
            P(hull,cf*C(0,6,0)*A(-.22,0,0),7.88,2.37,8.9,0x233F52,M.Glass,.18)
            P(hull,cf*C(0,7.32,.82),9,.35,10.36,white,steel)
            if q>=2 then
                P(hull,cf*C(0,9,2),.2,4.47,.2,iron,steel)
                P(hull,cf*C(0,9.3,2),3.7,.51,.77,white,steel)
                for _,s in ipairs({-1,1}) do
                    P(hull,cf*C(s*3.95,6,.71),.21,2.55,.47,white,steel)
                    P(hull,cf*C(s*4.38,7.5,1),.3,.28,.48,s==1 and 0x89E8A6 or 0xFF6350,glow)
                    P(hull,cf*C(2.23*s,1.41,15.6),2.34,3.2,2.59,iron,steel)
                    if not moored then
                        G.line(hull,cf*V(s*3,.16,14),cf*V(s*11,.12,42),1.8,0xBDDFEB,M.SmoothPlastic,.08,.53)
                    end
                end
            end
            G.capture=old
            local parts={}
            for _,p in ipairs(hull:GetChildren()) do table.insert(parts,{p,cf:ToObjectSpace(p.CFrame)}) end
            launches[hull]={base=cf,parts=parts,moored=moored,id=id}
        end
        for i,row in ipairs(R.piers) do
            local z,length,w,name=table.unpack(row)
            local start=C(X+2936,0,z)
            for _,s in ipairs({-1,1}) do
                beacon(folder,start*C(4,0,s*(w/2-2)))
                for k=1,5 do P(folder,start*C(k*length/5,-3,s*w*.5),2.6,8.2,2.6,0x594636,M.Wood) end
            end
            local board=start*C(3.55,9,-w/2+2)*A(0,pi/2,0)
            panel(folder,board,19,3.38,"PIER  "..(i+8).."   /   "..name,teal)
            cell(start*C(length*.5,0,0),862,function(m,q)
                for _,s in ipairs({-1,1}) do
                    seat(m,start*C(length-11,0,s*w*.23)*A(0,-pi/2,0),q)
                    if q>=2 then
                        beacon(m,start*C(length-4,0,s*(w*.5-2)))
                        for k=1,4 do P(m,start*C(length*.2*k,.045,s*(w*.5-3)),length*.16,.04,.74,brass,steel) end
                    end
                end
                if q>1 then
                    local canopy=start*C(length*.41,0,0)
                    for _,s in ipairs({-1,1}) do
                        for _,k in ipairs({-1,1}) do P(m,canopy*C(s*15,6,k*13),.71,12,.71,iron,steel) end
                        P(m,canopy*C(0,12,s*13),35,.9,1,iron,steel)
                    end
                    for k=-8,8 do P(m,canopy*C(2*k,12.8,0)*A(0,0,.26),1.06,.53,30,wood,M.Wood) end
                end
                launch(m,start*C(length*.6,-6,w/2+8),i,q,true)
                if q>=2 then launch(m,start*C(length+104,-6,0)*A(0,i%2*pi,0),i+2,q,false) end
            end)
        end
    end
    harbor()
    local nextWave=0
    local function waves(x,z,q)
        local now=os.clock()
        if now<nextWave then return end
        nextWave=now+(q>2 and .13 or .33)
        for hull,b in pairs(launches) do
            local pos=b.base.Position
            if not hull.Parent then launches[hull]=nil
            elseif (pos.X-x)^2+(pos.Z-z)^2<590^2 then
                local phase=now*1.4+b.id
                local a=now*.028+b.id*1.2
                local xoff=b.moored and 0 or 57*math.cos(a)
                local shift=b.moored and 0 or 424*math.sin(a)
                local turn=b.moored and 0 or math.atan2(57*math.sin(a),424*math.cos(a))
                local cf=b.base*C(xoff,.15*sin(phase),-shift)*A(.012*cos(phase),turn,.017*sin(phase))
                for _,p in ipairs(b.parts) do p[1].CFrame=cf*p[2] end
            end
        end
    end
    -- Timber lookouts and planted seating pockets on both river walks.
    for _,side in ipairs({-1,1}) do
        for i=0,21 do
            local z=-1290+i*260
            if side==1 and (i==17 or i==20) then z+=79 end if side==-1 and i==9 then z-=30 end if side==-1 and i==12 then z-=100 end -- R97, R149: the ways to REDWATER
            local f=C(X+side*2896,0,z)*A(0,-side*pi/2,0)
            P(folder,f*C(0,.15,9),72,.57,19,0x94816B,M.WoodPlanks)
            P(folder,f*C(0,1.15,10),49,2.3,9,0xBEB7A4,stone)
            P(folder,f*C(0,2.35,10),46,.4,7,0x586F42,grass)
            cell(f,570,function(m,q)
                G.tree(m,f*C(10,2.42,10),27+i%8,i+201,q)
                if q>1 then G.tree(m,f*C(-14,2.42,10),21+i%10,i+265,q) end
                for _,j in ipairs({-1,1}) do
                    local t=f*C(j*29,0,0)
                    P(m,t*C(0,1,1),10,1.93,2.6,0x62584C,M.WoodPlanks)
                    P(m,t*C(0,2.8,2),10,2,.4,0x78604A,M.Wood)
                    if q>=3 then
                        for k=0,5 do P(m,t*C(0,1.5,-37+2.6*k),.13,2.1,.13,charcoal,steel) end
                    end
                end
            end)
        end
    end
    ground(-95,-611,2680,1144,-.14,0x58683B,grass)

    local function oval(t,w,h,d,c,mat)
        return G.part(folder,t,V(w,h,d),c,mat,Enum.PartType.Ball,nil,.08)
    end
    for _,l in ipairs({{772,-490,374,269},{538,-627,296,286}}) do -- the same ponds as Water.lakes
        space.add(C(X+l[1],.11,l[2]),V(l[3]*2,1.1,l[4]*2),M.SmoothPlastic,Enum.PartType.Ball) -- cars stop at the shore
        for _,q in ipairs({{0,1},{-.42,.78},{.42,.78}}) do local d=l[4]*2*q[2]-16 G.part(folder,C(X+l[1]+q[1]*l[3],-.17,l[2])*A(0,0,pi/2),V(.12,d,d),0x1B3E46,M.SmoothPlastic,Enum.PartType.Cylinder) end
    end
    local arch=C(X+745,0,-304)*A(0,-.45,0)
    for i=-9,9 do
        local y=24-(i/9)^2*21
        local f=arch*C(i*10,y,0)*A(0,0,-i*.052)
        P(folder,f,10.6,6,24,0x807970,M.Cobblestone)
        for _,side in ipairs({-1,1}) do P(folder,f*C(0,4,side*11),10.5,4,2,0x968B77,M.Cobblestone) end
    end
    local function tree(t,h,id)
        if h>=28 then
            local width=math.max(1.2,h*.048)
            space.add(t*C(0,5,0),V(width,10,width),M.Wood)
        end
        cell(t,825,function(m,q)
            if h>=28 or id%4~=0 or (G.density or 2)>1 then
                G.tree(m,t,h,id,q)
            end
        end)
    end
    local past
    for i=0,64 do
        local v=V(X-1380+i*40,.017,-158-46*sin(i*.27))
        if past then G.line(folder,past,v,15,0xAE9C80,M.Sand,.17) end
        past=v
        if i%4==0 then
            local f=C(v)*A(0,.28*cos(i*.27),0)*C(0,0,12)
            cell(f,570,function(m,q)
                for k=1,5 do P(m,f*C(0,1.52,k*.4),8,.23,.33,0x825741,M.Wood) end
                for k=1,3 do P(m,f*C(0,1.8+k*.49,2.1),8,.37,.31,0x80563D,M.Wood) end
                for _,d in ipairs({-3,3}) do P(m,f*C(d,.82,1),.43,1.6,2,charcoal,steel) end
                P(m,f*C(-6,6,0),.38,12,.38,charcoal,steel)
                P(m,f*C(-6,12,0),1.45,2,1.45,0xEBD9A9,glow)
                P(m,f*C(-6,13,0),2,.35,2,charcoal,steel)
                if q>=2 then
                    for k=1,4 do P(m,f*C(k*3,1,-29)*A(.27,k,.19),6,4,8,0x797771,M.Slate) end
                    G.tree(m,f*C(2,0,8),8,i+3,G.leafMesh and q>=3 and 3 or 1)
                end
            end)
        end
    end
    for i=1,151 do
        local x,z=rand(-1390,1170),rand(-1090,-82)
        if i<=41 then x=-1390+i*62 z=-rand(75,117) end
        if z> -212 and (abs(x+1140)<16 or abs(x-570)<16) then x=x+32 end
        if ((x-660)/467)^2+((z+545)/385)^2>1 then
            local t=C(X+x,0,z)
            if i%4==0 and z< -210 and x> -1220 then oval(t,168,rand(7,14),148,0x536742,grass) end
            tree(t,rand(31,81),i)
        end
    end
    for i=-14,11 do
        local t=C(X+i*95,0,-53)
        if i%6~=0 then
            P(folder,t*C(0,1.52,0),94.5,3.35,3.4,0x776F65,M.Cobblestone)
            P(folder,t*C(0,3.24,0),95,.61,4.1,0x9B978E,stone)
            P(folder,t*C(0,6.6,0),95,.36,.38,charcoal,steel)
            cell(t,440,function(m,q)
                grove(m,t,i,q)
                for j=-11,11 do P(m,t*C(j*4,5,0),.24,3.57,.23,charcoal,steel) end
                for _,d in ipairs({-44,44}) do
                    P(m,t*C(d,4.36,0),3.7,8.94,3.66,0x928879,stone)
                    P(m,t*C(d,8.77,0),4.4,.74,4.1,0xACA594,stone)
                end
            end)
        end
    end
    progress(.13) task.wait()
    local shops={"HALDEN HOTEL","C A S S I A","FIFTH & CO.","ORIEL CINEMA","B E L L O","ACORN COFFEE","PARK EDITION","Nº  8","VETRA MOTORS","SOUTH HOUSE","THE MADRIGAL","CAMBER OFFICES","WREN PHARMACY","TARTINE","IVY DENTAL","VIA NORD","BRASS & INK","KOTO SUSHI","WEST GARAGE","LINDEN BOOKS","ARCHIVE NY","VESTA  GRILL","ÉCHELLE","PAPER HILL","B R I O","ROOK OPTICS","TERRACE","ASTER HOTEL","RIVER REED","BASILICO","ROSE & FINCH"}
    local facades={0x846F62,0xACA294,0x546577,0x787777,0x9E7964,0x454954,0x9D9483}
    -- Facades are associated with the closest existing road/architecture
    -- streaming cell. No new cell or collision is created for ornament.

    local Venues=require(replicated.Apex.Venues)
    local _,accessible=NY.roofs(R)
    local function terrace(t,id,w,h,d,style,color)
        if accessible[id] then return h,0 end
        local k=math.floor(noise(id,h,68)*7)
        if k==0 or h<98 or id>=144 and id<=147 or R.flatBy["lot"..id] then return h,0 end
        local floors=math.floor(h/14)
        local podium=h-14*math.min(floors-5,k==1 and 2 or k==2 and 3 or math.floor(floors*.48))
        local flip=id%2==0 and 1 or -1
        local function tower(x,z,bottom,top,width,depth,clad)
            local cf=t*C(x,bottom,z)
            local skin=clad==1 and M.Brick or clad==3 and M.SmoothPlastic or stone
            local paint=clad==style and color or clad==3 and 0x516878 or 0xAB9D89
            local body=P(folder,cf*C(0,(top-bottom)*.5,0),width,top-bottom,depth,paint,skin,clad==3 and .19 or .02)
            body.Name="Setback"
            windows(body,{N.Front,N.Back,N.Left,N.Right},true)
            P(folder,cf*C(0,top-bottom,0),width+1.86,clad==2 and 2.92 or 1.24,depth+1.86,clad==3 and charcoal or 0xBEAF99,steel)
            if G.glaze and top-bottom>=28 then G.glaze(folder,cf*C(0,(top-bottom)*.5,-depth/2-.15),width,top-bottom,14,id,1220) end
        end
        if k==1 then
            tower(0,d*.54,podium,h,w*.85,d*.76,style)
        elseif k==2 then
            tower(w*.14*flip,d*.52,podium,h,w*.64,d*.88,style)
            tower(-w*.32*flip,d*.58,podium,h-19,w*.24,d*.69,style)
        elseif k==3 then
            tower(0,d*.54,podium,h-9,w*.81,d*.74,style)
            tower(0,d*.56,h-9,h+25,w*.58,d*.52,2)
            P(folder,t*C(0,h+27,d*.56),w*.48,5,d*.45,brass,steel)
        elseif k==4 then
            tower(0,d*.57,podium,h,w*.9,d*.67,style)
            tower(w*.19*flip,d*.52,h,h+42,w*.39,d*.5,3)
        elseif k==5 then
            tower(w*.16*flip,d*.52,podium,h+14,w*.57,d*.83,style)
        else
            tower(0,d*.5,podium,h+28,w*.65,d*.74,3)
            for _,side in ipairs({-1,1}) do
                P(folder,t*C(side*w*.309,(podium+h+34)*.5,d*.13),1.9,h+34-podium,3.8,0xCCD4D3,steel)
            end
        end
        return podium,k
    end
    -- R55: ground floors one can look into: a stone base, warm rooms behind the glass with goods in front of them, a door
    -- every third bay. t: middle of the facade at the ground, z: its front plane, n bays of width bw. Thin and without collision.
    local rooms={{0xCBAA78,0xD99B55},{0xB4895F,0xC07F43},{0xD9C9A6,0xD6AE6C},{0xA3B3AB,0xA9A07C},{0xC79F92,0xC98660},{0xAEBAC6,0xB5A98A}}
    local wares={0x6D3B33,0x2F5A54,0xE8DFCB,0x39465C,0xB98B45,0x7C6A8E,0x4B6B45,0xC9745A}
    local function shopfront(m,t,n,bw,id,q,z,high,taken) -- taken: width in the middle that an imported front hides
        local old=G.capture G.capture=nil
        local top=high or 13.6
        P(m,t*C(0,.75,z-.2),n*bw-.6,1.5,.5,0x6F675C,stone)
        P(m,t*C(0,top-1.1,z-.16),n*bw-.6,.5,.4,0x2B2D31,steel)
        for i=1,n do
            local x=(i-(n+1)/2)*bw
            if taken and abs(x)+bw/2<taken/2 then continue end
            local f=t*C(x,0,z)
            local k=(id*5+i*3)%6+1
            local door=(i+id)%3==0
            if door then
                P(m,f*C(0,4.6,-.24),math.min(5.4,bw-2.6),9.2,.34,({0x5A3E2A,0x23303A,0x3A4A3E})[id%3+1],steel)
                local g=P(m,f*C(0,5.4,-.46),math.min(3.9,bw-4),6,.12,0xC9B48C,M.SmoothPlastic) dusk(g,G.color(rooms[k][2]),G.color(0x8C9AA0))
            else
                local g=P(m,f*C(0,(top-1.4+1.5)/2,-.1),bw-2.4,top-2.9,.16,rooms[k][1],M.SmoothPlastic,.06) dusk(g,G.color(rooms[k][2]),G.color(rooms[k][1]):Lerp(Color3.new(.36,.42,.47),.42))
                P(m,f*C(((id+i)%3-1)*bw*.12,2.6+(id+i)%2*.6,-.3),bw*(.34+.08*((i+id)%3)),2.4+(id*i)%3*.9,.3,wares[(id*3+i)%8+1],M.SmoothPlastic)
            end
        end
        G.capture=old
    end
    -- Street-level relief independent of remote kit availability. No new car blockers.
    local function sidewalk(t,w,h,id,style,brand)
        local accent=({0x5C2D3D,0x1C4E4C,0x272D36,0x903B27,0x344256,0x5B4339})[1+(id*3+style)%6]
        local mode=(id*7+style)%5
        cell(t,396,function(m,q)
            if q==1 then return end
            local old=G.capture G.capture=nil
            local side=id%2==1 and -1 or 1
            local pillar=style==3 and 0x52636D or style==1 and 0x633830 or 0xC6B191
            if mode==0 then
                -- Theater marquee, fascia with a double brass reveal.
                local f=t*C(0,13.07,-4.6)
                P(m,f,w*.52,2.52,8.6,accent,steel)
                for _,j in ipairs({-1,1}) do P(m,f*C(0,1.34*j,0),w*.53,.23,9,brass,steel) end
                panel(m,f*C(0,0,-4.45),w*.5,2.48,brand,accent,white)
                if q>2 then for k=-4,4 do P(m,f*C(k*w*.051,-1.42,-3.9),.64,.32,.64,0xFFE2B1,glow) end end
            elseif mode==1 or mode==4 then
                for _,j in ipairs({-1,1}) do
                    local f=t*C(j*w*.281,13,-3.4)
                    P(m,f*A(-.36,0,0),w*.32,.3,7,accent,M.Fabric)
                    P(m,f*C(0,-1.68,-3.2),w*.32,1.1,.37,accent,M.Fabric)
                    if mode==1 and q>=3 then
                        for k=-3,3 do P(m,f*A(-.36,0,0)*C(k*w*.044,.17,0),w*.016,.08,7,0xF5E7C4,M.Fabric) end
                    end
                end
            elseif mode==2 then
                local f=t*C(0,13.6,-4.9)
                P(m,f,w*.34,.57,9.2,0x709299,M.Glass,.28)
                for _,s in ipairs({-1,1}) do
                    G.line(m,f*V(s*w*.14,0,-4),f*V(s*w*.14,6,6),.26,brass,steel)
                    P(m,f*C(s*w*.165,.7,0),.3,.5,9.2,brass,steel)
                end
            end
            local bays=math.max(3,math.floor(w/19))
            shopfront(m,t,bays,(w-2)/bays,id,q,-1.05)
            if mode==3 or mode==4 then
                local blade=t*C(-side*w*.394,23.5,-6.4)
                local text=string.match(brand,"^%S+") or brand
                if #text<3 then text=brand end
                P(m,blade*C(0,2.82,1.2),.44,.47,10,brass,steel)
                local sign=panel(m,blade*A(0,pi/2,0),10.53,5.43,text,accent,white)
                G.sign(sign,text,white,N.Back,384)
            end
            if style==1 and h>57 then
                local align=t*C(w*.24,0,-3.4)
                if not fit(m,"Escape",align*C(0,43,0),25,45,6) then
                    for j=0,2 do
                        local f=align*C(0,22+j*14,0)
                        P(m,f,23,.4,5.2,charcoal,steel)
                        P(m,f*C(0,3,-2.5),23,.22,.21,charcoal,steel)
                        for k=-2,2 do P(m,f*C(k*5.64,1.5,-2.5),.2,3,.2,charcoal,steel) end
                        if j<2 then
                            local s=j==0 and 1 or -1
                            for _,a in ipairs({.4,2.32}) do G.line(m,f*V(-s*8,0,a),f*V(s*8,14,a),.45,charcoal,steel) end
                            for k=-4,4 do P(m,f*C(k*1.6*s,7+k*1.4,1.38),1.09,.24,2.2,charcoal,steel) end
                        end
                    end
                end
            elseif style==2 then
                for _,s in ipairs({-1,1}) do
                    P(m,t*C(s*w*.453,h*.5+9,-2.58),3.7,h-14,4,pillar,stone)
                    P(m,t*C(s*w*.453,20,-2.58),5,1.57,5,0xD6C8AE,stone)
                end
            elseif q>2 then
                for j=-2,2 do P(m,t*C(j*w*.19,h*.5+12,-3.27),.7,h-18,2,0x93ADB2,steel,.19) end
            end
            G.capture=old
        end)
    end
    local function avenues()
        local hosts={}
        for _,b in ipairs(cells) do
            if (b.range==690 or b.range==870 or b.range==980 or b.range==727)
                and b.x>X-2350 and b.x<X+2200 and b.z>50 and b.z<3700 then
                hosts[#hosts+1]=b
            end
        end
        for id,row in ipairs(parcels) do
            local x,z,angle,w,d,h,style=table.unpack(row)
            local t=C(X+x,0,z)*A(0,angle*pi/2,0)
            local palettes={{0x955E4E,0x8A4B3C,0xA0695A,0x7A4A3E,0xB27A62,0x6E3F36},{0xC0B19D,0xD1C6B4,0xAFA28E,0xC9B79A,0xB8B0A4,0xDCCFB8},{0x607786,0x50677A,0x6F8492,0x4A5866,0x7C8C96,0x5C6E70}}
            local pal=palettes[style]
            local pick=1+math.floor(noise(x,z,9)*#pal)
            if pick==(NY.lastPick or 0) then pick=pick%#pal+1 end
            NY.lastPick=pick
            local shell=pal[pick]
            local color=noise(x,z,10)<.22 and facades[1+math.floor(noise(x,z,11)*#facades)] or shell
            local shape
            h,shape=terrace(t,id,w,h,d,style,color)
            local site=R.byLot[id]
            local bank=id==R.bank.lot
            local start=bank and 18 or site and 15 or 0
            local clad=style==1 and M.Brick or style==2 and stone or M.Glass
            local home=R.flatBy["lot"..id]
            local core,upper
            if home then core,upper=storeys("lot"..id,t*C(0,0,d/2),w,h,d,color,clad,style==3 and .12 or .02)
            else core=P(folder,t*C(0,(h+start)/2,d/2),w,h-start,d,color,clad,style==3 and .12 or .02) end
            core.Name="Avenue_"..id
            windows(core,{N.Front,N.Back,N.Left,N.Right},shape~=0 or upper~=nil,style==3)
            if upper then windows(upper,{N.Front,N.Back,N.Left,N.Right},nil,style==3) end
            if bank then
                assert((t.Position-R.bank.frame.Position).Magnitude<.1,"TIDE BANK lot moved")
                space.add(t*C(0,4,.5),V(w,8,1),stone)
            elseif site then
                assert((site.frame.Position-t.Position).Magnitude<.1,"Shop parcel moved")
                if site.boutique then require(script.Parent.Boutique).front(G,folder,site,w,d,color) else Venues.front(G,folder,site,w,d,color) end
            else
            local arcade=P(folder,t*C(0,8,-.47),w-.3,16,1.12,style==1 and 0x7A6155 or 0x5A6B75,M.Glass,.11)
            local panes=Instance.new("Texture")
            arcade.Name="AvenueArcade_"..id
            panes.Name="NYDArcadeGlaze" panes.Face=N.Front panes.Texture="rbxassetid://78487523748071"
            panes.StudsPerTileU=w*1.14 panes.StudsPerTileV=128
            panes.Transparency=NY.FACADE_FINISH.arcadeTransparency
            panes.Parent=arcade
            end
            P(folder,t*C(0,h,d*.5),w+1.54,2,d+1.7,style==3 and 0x363E48 or 0xAE9F8E,steel)
            -- Custom boutiques already have a complete signed ground-floor fascia in Boutique.front.
            -- Replace the duplicate generic protruding sign with a matching architectural cornice (same one Part).
            if site and site.boutique then
                local q=NY.boutiqueCornice(site,w)
                P(folder,t*q.cf,q.size.X,q.size.Y,q.size.Z,q.color,q.mat,q.reflect).Name=q.name
            else
            -- Cap the podium; a genuine overhang and a sill still read on mobile.
            local fasciaColors={0x442A26,0x283532,0x172636,0x2E2A3A,0x3A2F22,0x1E3A34,0x4A1F24,0x222428}
            local fascia=P(folder,t*C(0,16.9,-1.7),w,4.7,4,fasciaColors[1+math.floor(noise(x,z,14)*#fasciaColors)],steel)
            local doorName=({[144]="NYD LOFTS",[145]="LIBERTY ARMS",[146]="NYD STUDIO",[147]="SKYLINE PENTHOUSE"})[id] or home and home.title
            local label=G.sign(fascia,doorName or bank and "T I D E   /   M I D T O W N" or site and site.name or shops[(id*7+style)%#shops+1],style==3 and white or amber,nil,math.floor(w*28))
            label.Font=style==2 and Enum.Font.Garamond or Enum.Font.GothamBold
            label.Size=UDim2.fromScale(.58,.78) label.Position=UDim2.fromScale(.21,.11)
            label.Parent.CanvasSize=Vector2.new(900,48) G.boards[#G.boards].near=Vector2.new(1500,80) G.boards[#G.boards].far=Vector2.new(600,32)
            label.Parent.MaxDistance=420
            if doorName then
                cell(t,445,function(m,q)
                    if q<2 then return end
                    if not home then fit(m,skins[style],t*C(0,10+h*.5,-1.7),w,h-20,3.3) end
                    for _,side in ipairs({-1,1}) do
                        if id==145 and side==1 then continue end
                        local bay=t*C(side*w*.311,0,-1.73)
                        if not fit(m,"Galerie",bay*C(0,7.36,0),w*.318,14.4,4) then
                            P(m,bay*C(0,7,0),w*.313,13.4,1,0x354858,M.Glass,.16)
                            for b=-1,1 do P(m,bay*C(b*w*.133,7,-.66),.41,13.5,.51,brass,steel) end
                        end
                    end
                end)
            elseif not bank and not site then sidewalk(t,w,h,id,style,label.Text) end
            end
            if not accessible[id] and shape==0 and id%3==0 then P(folder,t*C(w*.09,h+6,d*.48),w*.69,13,d*.61,color,steel) end
            if G.glaze then
                glazed(t*C(0,0,-.08),w-.5,20,h,15,id+11,2200,home and openBand("lot"..id,0))
                for _,side in ipairs({-1,1}) do
                    local corner=t*C(side*w/2,10+h*.5,d/2)*A(0,-side*pi/2,0)
                    local road,gap=R.near(corner.Position.X,corner.Position.Z)
                    if road and gap<109 and math.abs(corner.LookVector.X*road.dx+corner.LookVector.Z*road.dz)<.1 then
                        G.glaze(folder,corner*C(0,0,-.08),d-.3,h-20,15,id+side,1450)
                    end
                end
            end
            local best,dist
            for _,b in ipairs(hosts) do
                local score=(b.x-X-x)^2+(b.z-z)^2+11000*(b.lots and #b.lots or 0)^2
                if not dist or score<dist then best=b dist=score end
            end
            local lot={t=t,w=w,h=h,d=d,id=id,style=style,shape=shape}
            if best and not site and not bank and not home and (id<144 or id>147) then
                best.lots=best.lots or {}
                table.insert(best.lots,lot)
            end
        end
        -- Off-street public parking with open approaches, no invisible fences.
        for _,s in ipairs({{-1008,2206},{-270,2090},{520,1565}}) do
            local p=C(X+s[1],0,s[2])
            p=p*C(0,.2,0)
            P(folder,p*C(0,-.34,0),166,.76,134,0x4A4D50,M.Asphalt,.06)
            for _,side in ipairs({-1,1}) do
                for j=-5,5 do P(folder,p*C(14*j,.081,side*46),.28,.034,29,0xD4C9AD) end
                G.post(function()
                P(folder,p*C(76*side,5,side*57),.47,10,.47,charcoal,steel)
                panel(folder,p*C(76*side,10,side*57)*A(0,side*pi/2,0),6,6,"P",0x184971)
                end)
            end
        end
    end
    local function infill(m,b,q)
        -- Spend at most half the base parts, round-robin across adjoining
        -- parcels. Interior relief never displaces a collision surface.
        local count=#m:GetChildren()
        local reserve=b.range==690 and 0 or 4
        local remaining=math.floor((count-reserve)*.5)-reserve
        local function place(...)
            if remaining>0 and fit(m,...) then remaining-=1 end
        end
        if not kit or q<3 then return end
        local lots=b.lots
        if q>=3 and kit and b.range==690 and remaining>=1+#lots*2 then
            local l=lots[1]
            place("Basket",l.t*C(-l.w*.26,1.95,-8.2),2.4,3.2,2.4)
            if type(G.leafMesh)=="table" and G.leafMesh[1+l.id%6] and remaining>=3+#lots*2 then
                G.tree(m,l.t*C(l.w*.3,.16,-7.6),17+l.id%5,l.id,q)
                remaining-=3
            end
        end
        for stage=1,(q==4 and 10 or 6) do
            for _,l in ipairs(b.lots) do
                if remaining<=0 then return end
                local t,w,h,d,id,k=l.t,l.w,l.h,l.d,l.id,l.style
                if stage==1 then
                    place(k==1 and "Bistro" or "Galerie",t*C(0,7.44,-1.5),w*.63,14.18,2.9)
                elseif stage==2 then
                    place(skins[k],t*C(0,10+h*.5,-1.7),w,h-20,3.3)
                elseif stage==3 then
                    if id%9==4 then place("Scaffold",t*C(0,10,-4.6),w*.96,20,8)
                    else place("Crown",t*C(0,20,-1.2),w+1,3.5,3.4) end
                elseif stage==4 or stage==5 then
                    local side=stage==4 and -1 or 1
                    place("Galerie",t*C(side*w*.404,7.45,-3.3),w*.178,14.17,4.63)
                elseif stage==6 then
                    if k==1 then place("Crown",t*C(0,h-2,-1),w+2,4,5)
                    else place("Corner",t*C(-w*.472,10,-1),6,20,5) end
                elseif stage==7 then
                    if not accessible[id] and l.shape==0 and id%3==1 then place("Cistern",t*C(w*.18,h+16,d*.46),21,32,21)
                    elseif k~=1 then place("Crown",t*C(0,h-2,-1),w+2,4,5) end
                elseif stage==8 or stage==9 then
                    local side=stage==8 and -1 or 1
                    place(skins[k],t*C(side*(w*.5+.9),10+h*.5,d*.5)*A(0,-side*pi/2,0),d,h-20,1.7)
                else
                    place("Corner",t*C(w*.47,10,-1),5,20,5)
                end
            end
        end
    end
    local elevation
    local function frontage(t,w,h,id)
        elevation(t*C(0,0,w*.92)*A(0,pi,0),w,h,id+4)
        local c=facades[id%#facades+1]
        local panes=({0x374555,0x2F4257,0x414653,0x586471})[id%4+1]
        windows(P(folder,t*C(0,h/2,w*.46),w,h,w*.92,c,id%4==1 and M.Brick or stone),returns)
        windows(P(folder,t*C(0,h*.54,-.26),w*.918,h*.83,1.2,panes,M.Glass,.13),{N.Front},true,true)
        if G.glaze then G.glaze(folder,t*C(0,h*.54,-.9),w*.918,math.floor(h*.83/14)*14,w*.111,id) end
        P(folder,t*C(0,h+.84,w*.43),w+2,2.1,w*.89,0xADA399,stone)
        if id%3~=2 then P(folder,t*C(-9,h+9,w*.51),w*.44,18,w*.53,c,stone) end
        for j=-2,2 do P(folder,t*C(j*w*.222,h*.54,-1.03),id%2==0 and 1.73 or 4,h*.84,1.67,c,steel) end
        local floors=math.floor((h-24)/14)
        for k=1,floors,2 do
            P(folder,t*C(0,22+k*14,-1.24),w,2.8,2.71,c,stone)
            if (k+id)%3~=0 then
                P(folder,t*C(((k*7+id)%4-1.5)*w*.222,14.4+k*14,-1),w*.18,8,.35,(k+id)%4==1 and 0xC79968 or 0x8B8072,M.SmoothPlastic)
            end
        end
        cell(t,727,function(m,q)
            if q>=3 and kit then
                for _,j in ipairs({-1,1}) do
                    fit(m,noise(id,j,13)<.45 and "Bistro" or "Galerie",t*C(j*w*.292,7.1,-6.42),w*.373,13.8,5.1)
                end
                fit(m,"Crown",t*C(0,h,-1.62),w+1,4,5)
                if q==4 and id%3==2 then fit(m,"Cistern",t*C(0,h+17,w*.57),21,32,21) end
            end
            P(m,t*C(0,10,-1.95),w*.972,18,1.92,0x725947,M.Glass,.15)
            for i=-3,3 do
                local f=t*C(i*w*.142,9,-3.18)
                P(m,f,w*.118,14,.32,i%3==0 and 0x976D4B or 0xB88756,M.SmoothPlastic)
                P(m,f*C(0,0,-.24),w*.12,14,.16,0x455462,M.Glass,.20).Transparency=.58
                P(m,f*C(0,-5,-.4),w*.101,1.3,1.4,0x584837,steel)
                P(m,f*C(0,5.9,-.51),w*.109,.27,.64,0xFFD4A0,glow)
            end
            for _,side in ipairs({-1,1}) do
                windows(P(m,t*C(side*w*.502,h*.43,w*.46),.51,h*.76,w*.84,panes,M.Glass,.11),{side>0 and N.Right or N.Left},true,true) -- R119: this sheet hid the windows of the side wall behind it
                for k=1,7 do P(m,t*C(side*w*.505,h*.1*k,w*.46),.87,2.94,w*.87,c,stone) end
                P(m,t*C(side*w*.47,12,-3),4.3,25,5.4,c,stone)
            end
            P(m,t*C(0,19,-4),w*.98,.82,8.4,brass,steel)
            P(m,t*C(0,17.1,-7.67),w*.97,.31,.36,amber,glow)
            panel(m,t*C(0,22,-2.62),w*.65,5.75,shops[id%#shops+1],charcoal,0xFFE2AD)
            for j=-3,3 do
                local x=w*j*.142
                P(m,t*C(x,9,-3),.67,17,1.2,brass,steel)
                if j~=0 then P(m,t*C(x+2,10,-3),.29,12,.31,id%2==0 and amber or white,glow) end
            end
            for k=1,math.min(11,floors) do
                if k%2==0 then P(m,t*C(0,22+14*k,-1.31),w*.98,1.7,2.61,c,steel) end
                for j=-1,1 do
                    local x=(((id*k+7*j)%12)-5.5)*w*.071
                    P(m,t*C(x,14.8+k*14,-1.19),w*.057,8.3,.52,(k*j+id)%3==0 and 0xF6CE9F or 0x756955,M.SmoothPlastic)
                end
            end
            if q>=2 then
                for floor=1,3 do
                    local f=t*C(0,22+floor*14,-2.62)
                    P(m,f,w+1,.78,3,c,stone)
                    if id%4==1 or id%4==2 then
                        local b=f*C(-w*.24,0,-2.4)
                        P(m,b,32,.46,6,charcoal,steel)
                        P(m,b*C(0,3,-2.8),32,.23,.24,charcoal,steel)
                        for j=-4,4 do P(m,b*C(j*4,1.5,-2.8),.15,3,.14,charcoal,steel) end
                        if id%4==1 then
                            for j=1,10 do P(m,b*C(9-j*1.6,j*1.4,-1.7),1.6,.24,2.3,charcoal,steel) end
                        end
                    else
                        for j=-3,3 do P(m,f*C(j*w*.14,-6,0),1.4,12,2.8,c,stone) end
                    end
                end
            end
            if q>=3 then
                -- Projecting ironwork and paired cut-stone entrance surrounds
                local finish=id%3==0 and brass or id%3==1 and 0x254338 or 0xD5C9B4
                for _,d in ipairs({-1,1}) do
                    local jamb=t*C(d*8,0,-5.22)
                    P(m,jamb*C(0,7.5,0),1.2,15,2.4,finish,steel,.14)
                    P(m,jamb*C(0,1.3,0),2.6,2.6,3.8,c,stone)
                    P(m,jamb*C(0,14.4,0),2.4,1.23,3.3,finish,steel)
                    P(m,t*C(d*3.48,6.1,-4.55),6.69,11.8,.51,0x243343,steel,.27)
                    P(m,t*C(d*.77,5.6,-4.94),.22,4,.45,brass,steel)
                    local banner=t*C(d*w*.43,0,-5.9)
                    if id%4~=1 then
                        P(m,banner*C(0,34,0),.42,.51,9.2,finish,steel)
                        local swatch=({0x732F32,0xB07941,0x215455,0x354A65})[1+id%4]
                        local flag=banner*C(0,25,-2)*A(0,d*.12,0)
                        P(m,flag,.28,17,5.1,swatch,M.Fabric)
                        P(m,flag*C(0,-7.71,0),.31,.45,5.18,brass,steel)
                        for k=1,3 do
                            P(m,flag*C(0,3.95-k*1.12,0),.33,.79,3-k*.41,0xE4D9BD,M.Fabric)
                        end
                    end
                end
                P(m,t*C(0,12.5,-5),15,.64,1.66,finish,steel)
            end
            if q==4 then
                for j=-3,3 do
                    if j~=0 then
                        local bay=t*C(j*w*.142,0,-4.06)
                        P(m,bay*C(0,2.3,0),9,3.72,1.65,0xC5B197,stone)
                        local mode=(id+j)%3
                        if mode==0 then
                            for k=-2,2 do
                                P(m,bay*C(k*1.49,5.4,0),1.31,2.3+.49*sin(j+k),1,facades[(k+j)%7+1],M.Fabric)
                            end
                        elseif mode==1 then
                            for k=-1,1 do
                                P(m,bay*C(k*3.12,5.64,0),2.91,2.83,1.1,k==0 and 0x914932 or 0xDBC490,M.Wood)
                                P(m,bay*C(k*3.12,7.92,0),2.25,1.68,1,0x364856,M.Fabric)
                            end
                        else
                            for k=-1,1 do
                                local y=10.4-abs(k)*1.47
                                P(m,bay*C(k*2.9,(y+15)/2,0),.09,15-y,.09,charcoal,steel)
                                G.part(m,bay*C(k*2.9,y,0),V(1.6,1.72,1.6),0xF5C787,glow,Enum.PartType.Ball)
                            end
                        end
                    end
                end
            end
            -- Three shopfront families. Recessed entries, lit hotel marquees, canvas awnings.
            if id%3==0 then
                local roof=t*C(0,15,-9)
                P(m,roof,w*.49,1.82,14,0x263531,steel)
                P(m,roof*C(0,-.55,-7.11),w*.49,.22,.21,amber,glow)
                for _,d in ipairs({1,-1}) do
                    P(m,roof*C(d*w*.21,-7.6,-5),.67,15,.71,brass,steel)
                    P(m,roof*C(d*w*.23,-13,-4.9),4,3.8,4,0x706B63,stone)
                    G.tree(m,roof*C(d*w*.23,-11.55,-4.9),6,id+d,math.min(3,q))
                end
            elseif id%3==1 then
                for i=-2,2 do
                    local x=i*w*.19
                    local tilt=t*C(x,13,-6.14)*A(-.48,0,0)
                    local tint=id%2==1 and 0x191B23 or 0x252631
                    P(m,tilt,.175*w,.47,8,tint)
                    P(m,tilt*C(0,-.76,-3.93),.175*w,1.5,.25,tint)
                    P(m,tilt*C(0,-1.34,-4.08),.175*w,.16,.12,white)
                end
            else
                for j=-2,2 do
                    local x=j*w*.194
                    P(m,t*C(x,10,-3.4),.178*w,12,.76,id%2==0 and 0x6B5546 or 0x515968,steel,.14)
                    P(m,t*C(x,4.7,-3.9),.164*w,.32,.27,amber,glow)
                end
                panel(m,t*C(w*.38,24,-8)*A(0,-pi/2,0),10,23,shops[id%#shops+1],0x18263A,amber)
            end
            if id%4==1 and q>1 then
                for j=1,5 do
                    local f=t*C(w*.28,24+14*j,-4.75)
                    P(m,f,19,.74,7.8,charcoal,steel)
                    for k=1,3 do P(m,f*C(0,k*1.25,-3.9),19,.22,.21,charcoal,steel) end
                    G.line(m,f*V(-8,0,-1),f*V(8,14,-1),.85,charcoal,steel)
                    G.line(m,f*V(-8,4,-1),f*V(8,18,-1),.29,charcoal,steel)
                end
            end
        end)
    end
    -- Active windows are attached to each elevation, including the returns.
    elevation=function(t,w,h,id,band)
        cell(t,870,function(m,q)
            local detailed=abs(t.Position.X-X)<2070 and t.Position.Z<3550 and t.Position.Z>0 and dress(m,t,w,h,id,q,3.54)
            local stoneTint=facades[id%#facades+1]
            local unit=math.floor(w/18)
            local spacing=w/unit
            local function trim(x,y,z,dx,dy,dz,c,mat)
                if band and y+dy/2>band[1] and y-dy/2<band[2] then
                    local below,above=band[1]-(y-dy/2),(y+dy/2)-band[2]
                    local kept
                    if below>.5 then kept=P(m,t*C(x,band[1]-below/2,z),dx,below,dz,c,mat) end
                    if above>.5 then kept=P(m,t*C(x,band[2]+above/2,z),dx,above,dz,c,mat) end
                    return kept or P(m,t*C(x,band[1]-.2,z),dx,.2,dz,c,mat)
                end
                return P(m,t*C(x,y,z),dx,dy,dz,c,mat)
            end
            trim(0,10,-1,w-.5,20,2,0x354A59,M.Glass).Reflectance=.12
            trim(0,21,-2,w+2,1.1,5,stoneTint,stone)
            trim(0,16,-5,w*.45,1.05,10,charcoal,steel)
            panel(m,t*C(0,18,-5),w*.45,4,shops[id%#shops+1],0x293037,white)
            for k=1,unit do
                local x=(k-.5)*spacing-w/2
                trim(x,10,-2,1.4,19,3,stoneTint,stone)
                if q>=2 then
                    local g=trim(x+spacing*.43,5,-2,spacing*.66,7,.6,0x9A8A70,M.SmoothPlastic) dusk(g,G.color(rooms[(id+k)%6+1][2]),G.color(rooms[(id+k)%6+1][1]):Lerp(Color3.new(.36,.42,.47),.4))
                    trim(x+spacing*.43,13,-2,spacing*.66,.27,.68,0xE2B985,glow)
                end
            end
            local rows=math.min(math.floor((h-24)/14),q*4)
            local top=28+rows*14
            if G.glaze and rows>0 then G.glaze(m,t*C(0,21+7*rows,-1.21),w*.94,14*rows,spacing,id) end
            if h>top+6 then
                trim(0,(top+h)*.5,-.7,w*.91,h-top,1.5,0x425563,M.SmoothPlastic).Reflectance=.16 -- R118: panes give back the sky
                if G.glaze then G.glaze(m,t*C(0,(top+h)*.5,-1.48),w*.9,math.floor((h-top)/14)*14,spacing,id+7) end
                for j=1,unit-1 do trim(j*spacing-w*.5,(top+h)*.5,-1.48,2,h-top,1,stoneTint,steel) end
                for j=top+10,h-2,28 do trim(0,j,-1.62,w,2.1,1.2,stoneTint,stone) end
            end
            for j=1,rows do
                local y=14*j+14
                trim(0,y,-.55,w*.94,9,1.25,0x344653,M.Glass).Reflectance=.14
                if q>1 then
                    trim(((id*3+j*11)%unit+.5)*spacing-w*.5,y,-1.34,spacing*.71,8,.35,j%3==1 and 0xBD9566 or 0x6B7E85,M.SmoothPlastic)
                    trim(0,y-5.3,-1,w,1.14,2.7,stoneTint,stone)
                end
                if q>=3 and id%3==1 and j%2==0 and not (detailed and q==4 and j<5) then
                    local x=w*.29
                    trim(x,y-5,-4,28,.58,7,charcoal,steel)
                    for k=1,3 do trim(x,y-5+k*1.1,-7,28,.21,.23,charcoal,steel) end
                    G.line(m,t*V(x-11,y-5,-5),t*V(x+11,y+23,-5),.69,charcoal,steel)
                end
            end
            for k=1,unit-1 do trim(k*spacing-w/2,19+7*rows,-1.45,1.16,14*rows,2,stoneTint,steel) end
            if q==4 then
                for _,x in ipairs({-w*.41,w*.41}) do
                    trim(x,2,-5,9,4,6,0x777677,stone)
                    G.tree(m,t*C(x,3,-5),8,id,G.leafMesh and 3 or 2)
                    trim(x,34,-2,6,3,3,0xA3A29C,steel)
                    for k=1,4 do trim(x,32.9+k*.46,-3.6,5,.17,.23,charcoal,steel) end
                end
            end
        end)
    end
    local id=0
    for _,z in ipairs({0,445,3370}) do
        for _,q in ipairs({1,-1}) do
            if z~=0 or q==1 then
                for j=-15,15 do
                    local x=j*133+66
                    local gap=abs(x+1380)>121 and abs(x+2010)>132 and abs(x-1200)>122 and abs(x-1840)>120 and (abs(x+640)>91 and abs(x-170)>91 and abs(x-810)>91 and abs(x+1510)>123 and (z~=0 or x<1150))
                    if gap and not (z==0 and (x==66 or x==-67)) and not (z==445 and q==-1 and (x==-998 or x==-333)) and not (z==445 and q==1 and x==1396) and (z~=445 or x> -1240) and not (z==445 and q==-1 and x>200 and x<430) then
                        id=id+1
                        frontage(C(X+x,0,z+q*(z==3370 and 69 or 59))*A(0,q==1 and 0 or pi,0),rand(119,132),rand(108,251),id)
                    end
                end
            end
        end
    end
    progress(.29) task.wait()
    local function tower(x,z,w,d,h,k,key,foot)
        local cf=C(X+x,foot or 0,z)
        local band=key and openBand(key,foot or 0)
        local tint=({0x455973,0x647B8B,0x4C5662,0x344656,0x596172})[k%5+1]
        for side=0,3 do
            local span=side%2==0 and w or d
            local depth=side%2==0 and d or w
            elevation(cf*A(0,side*pi/2,0)*C(0,0,-depth/2),span,h,math.floor(x+z)+side,side==0 and band or nil)
        end
        local cladding,upper=storeys(key,cf,w,h,d,tint,M.Glass,.14)
        local plain=z>=3600 or abs(x)>=2100 -- R119: towers at the edge of the city have windows too, only their roofs stay simple
        windows(cladding,{N.Front,N.Back,N.Left,N.Right},plain or upper~=nil)
        if upper then windows(upper,{N.Front,N.Back,N.Left,N.Right},plain) end
        if G.glaze then
            -- Skyline windows stay resident so distant towers are lit before their facades stream in.
            for side=0,3 do
                local span=side%2==0 and w or d
                local depth=side%2==0 and d or w
                local rows=math.floor((h-30)/14)
                glazed(cf*A(0,side*pi/2,0)*C(0,0,-depth/2-.04),span*.96,28,28+rows*14,span/math.max(3,math.floor(span/17)),k*4+side,6000,side==0 and band or nil)
            end
        end
        P(folder,cf*C(0,h-.6,0),w+1,1.7,d+1,0xBCBAB6,steel)
        for j=1,math.floor(h/55) do P(folder,cf*C(0,j*54,0),w+.8,3,d+.9,0x818082,steel) end
        for _,q in ipairs({-1,1}) do
            P(folder,cf*C(q*w*.466,h/2,0),w*.062,h+.32,d+1,0xA29B8B,steel)
        end
    end
    local function deco(x,z,w,h,steps,key)
        local cf=C(X+x,0,z)
        for k=1,steps do
            local span=w*(1-(k-1)*.68/steps)
            local ht=h*(1-(k-1)*.54/steps)/steps
            local f=cf*C(0,ht*.5,0)
            local foot=cf.Position.Y
            local band=key and openBand(key,foot)
            if band and (band[1]<4 or band[2]>ht-4) then band=nil end
            storeys(band and key,cf,span,ht,span*.81,0xB4A58C,stone)
            if G.glaze and ht>40 then
                for side=0,3 do
                    local face=side%2==0 and span or span*.81
                    local depth=side%2==0 and span*.81 or span
                    local rows=math.floor((ht-10)/14)
                    glazed(cf*A(0,side*pi/2,0)*C(0,0,-depth/2-.04),face*.9,(ht-rows*14)/2,(ht+rows*14)/2,face*.106,k*5+side+math.floor(x),6000,side==0 and band or nil)
                end
            end
            for i=-4,4 do
                if band then
                    P(folder,cf*C(span*i*.106,(3+band[1])/2,0),span*.062,band[1]-3,span*.819,0x495663,steel,.17)
                    P(folder,cf*C(span*i*.106,(ht-3+band[2])/2,0),span*.062,ht-3-band[2],span*.819,0x495663,steel,.17)
                else P(folder,f*C(span*i*.106,0,0),span*.062,ht-6,span*.819,0x495663,steel,.17) end
            end
            P(folder,cf*C(0,ht,0),span+4,3.8,span*.83,0xD5C9AE,stone)
            cf=cf*C(0,ht,0)
        end
        return cf
    end
    local chrys=C(X+1640,0,3024)
    deco(1640,3024,156,790,5,"chrysler")
    for k=1,8 do
        local r=(88-k*9)*.56 -- the crown sits on the shaft instead of overhanging it
        local t=chrys*C(0,581+29*k,0)
        P(folder,t,r*2,36,r*2,0xB6BCC2,steel,.26)
        for j=0,3 do
            local f=t*A(0,j*pi/2,0)*C(0,0,-r-1)
            for _,side in ipairs({-1,1}) do G.line(folder,f*V(0,15,0),f*V(side*r,-14,0),3,0x424F5A,steel) end
        end
    end
    P(folder,chrys*C(0,873,0),4,121,4,white,steel)
    for j=1,3 do
        local cf=C(X-2370,0,3620+j*148)
        local h=393+j*127
        local key=j==3 and "hudson" or nil
        do local a,b=storeys(key,cf,146,h,118,0x597789,M.Glass,.23) for _,p in ipairs({a,b}) do windows(p,{N.Front,N.Back,N.Left,N.Right},true) end end
        G.part(folder,cf*C(0,h+42,0)*A(0,j%2*pi,0),V(146,84,118),0x7191A2,steel,"W")
        elevation(cf*C(0,0,-59),146,h,j,key and openBand(key,0))
    end
    -- A deep masonry return on each side of the limestone towers.
    local function ribs(cf,w,d,h,k)
        for q=0,3 do
            local span=q%2==0 and w or d
            local f=cf*A(0,q*pi/2,0)*C(0,0,-(q%2==0 and d or w)/2)
            local n=math.max(3,math.floor(span/15))
            local step=span/n
            local base=k==1 and 23 or 4
            local high=h-base-5
            if high>3 then
                P(folder,f*C(0,base+high/2,-.77),span-3,high,1.74,0x293D4C,steel,.24)
                if G.glaze then G.glaze(folder,f*C(0,base+high/2,-1.68),span-3,math.floor(high/14)*14,step,k+q) end
                for j=0,n do
                    local x=(j-n*.5)*step
                    P(folder,f*C(x,base+high/2,-1.91),step*.33,high+6,3.9,0xCCBDA3,stone)
                end
                for row=1,math.floor(high/14) do
                    P(folder,f*C(0,base+row*14,-1.71),span,3.44,.72,0x5B6060,steel)
                end
                if k==1 then
                    cell(f,840,function(m,lod)
                        P(m,f*C(0,11,-1.6),span,22,3.49,0x273742,steel,.23)
                        for j=0,n-1 do
                            local x=(j+.5-n*.5)*step
                            local t=f*C(x,0,0)
                            P(m,t*C(-step/2,11,-3.82),3.3,22,4,0xD2C6B2,stone)
                            P(m,t*C(0,18,-3.6),step-3,4,1.35,0xB58E56,steel)
                            P(m,t*C(0,14,-5.2),step-2,.36,4.4,0xF7CD88,glow)
                            P(m,t*C(0,7,-3.51),.35,14,.89,brass,steel)
                            if lod>1 then
                                for y=29,math.min(129,h-4),14 do
                                    P(m,t*C(0,y,-1.75),.56,10,.8,0xA49372,steel)
                                    if (j*13+y+q)%5==0 then P(m,t*C(0,y,-1.68),step*.61,9.5,.2,0xBA9369,steel) end
                                end
                            end
                        end
                        P(m,f*C(0,15,-9),span*.45,1.36,15,0x3C4A4C,steel)
                        for j=-3,3 do P(m,f*C(j*span*.057,14.26,-9),.58,.24,14,0xFDDCA3,glow) end
                    end)
                end
            end
        end
    end
    local function rock(x,z,w,d,h)
        local y=0
        for i,ratio in ipairs({.12,.13,.54,.13,.08}) do
            local height=h*ratio
            local f=C(X+x,y,z)
            P(folder,f*C(0,height/2,0),w,height,d,0xBAAF9D,stone)
            ribs(f,w,d,height,i)
            P(folder,f*C(0,height,0),w+6,3.5,d+6,0xDED1B8,stone)
            y=y+height
            w=w*(i==1 and .81 or .91)
            d=d*(i==1 and .71 or .92)
        end
    end
    rock(-205,842,308,179,868)
    for _,x in ipairs({-472,56}) do rock(x,850,124,153,261) end
    -- East corner of Fifth. A stack of fitted travel cases.
    local address=C(X+298,0,326)
    local function trunk(t,w,d,h,id)
        local leather=({0x593526,0x73503B,0x42302F,0x805C46})[id%4+1]
        P(folder,t*C(0,h/2,0),w,h,d,leather,M.Fabric)
        for _,y in ipairs({1,h*.72,h-1}) do P(folder,t*C(0,y,0),w+2.6,2.16,d+2.6,brass,steel,.29) end
        for j=0,3 do
            local span=j%2==0 and w or d
            local f=t*A(0,j*pi/2,0)*C(0,0,-(j%2==0 and d or w)/2)
            for _,side in ipairs({-1,1}) do
                local x=side*span*.325
                P(folder,f*C(x,h*.5,-1.4),6,h,3,0x30201A,M.Fabric)
                P(folder,f*C(x,h*.66,-3),8,9,1.52,0xD1A46C,steel,.2)
                P(folder,f*C(x,h*.66,-4),4,5,1,0x392B23,steel)
                for _,y in ipairs({4.5,h-4.5}) do P(folder,f*C(side*(span*.5-4),y,-1.7),11,10,3.2,brass,steel,.26) end
                P(folder,f*C(side*11,h*.44,-4),4,6,7,brass,steel)
            end
            P(folder,f*C(0,h*.44,-8),24,3.6,3.8,0x352420,steel)
            cell(f,660,function(m,q)
                if q>=2 then
                    for x=-3,3 do
                        for row=1,3 do
                            local at=f*C(x*span*.087,h*(row*.22+.06),-.32)*A(0,0,.7854)
                            P(m,at,4.1,4.1,.56,0xA98055,steel)
                            if q>=3 then P(m,at*C(0,0,-.33),2.56,2.56,.22,leather,steel) end
                        end
                    end
                end
            end)
        end
    end
    P(folder,address*C(0,14,0),152,28,119,0x283848,steel,.27)
    for i=0,4 do
        trunk(address*C(0,28+51*i,0)*A(0,.058*sin(i*4),0),159-i*3,123-i*3,51,i)
    end
    for j=0,3 do
        local face=address*A(0,j*pi/2,0)*C(0,0,j%2==0 and -60 or -76)
        panel(folder,face*C(0,22,-2.4),91,9,"M A L L E    •    A U R E N",0x261C1B,0xF4C990)
        for k=-3,3 do
            local t=face*C(k*16.6,0,0)
            P(folder,t*C(-8.1,10,-1.7),1.1,20,3.7,brass,steel)
            P(folder,t*C(0,3,-3),11,5,4,0xBBA788,stone)
            P(folder,t*C(0,7,-3),6,3.9,2.8,0x815339,M.Fabric)
            P(folder,t*C(0,9.6,-3),2.5,1.37,.6,brass,steel)
            P(folder,t*C(0,17,-2),13,.53,4,0xFFE0A5,glow)
        end
    end
    local plaza=C(X-205,0,1005)
    P(folder,plaza,377,.62,106,0xBDB4A1,stone)
    P(folder,plaza*C(0,.39,0),138,.3,62,0x64838C,M.Glass,.22)
    for j=-4,4 do
        if j==0 and G.winter then continue end -- R93: the big tree stands here (module Winter)
        local f=plaza*C(j*37,0,-36)
        G.post(function()
        P(folder,f*C(0,18,0),.74,36,.74,brass,steel)
        P(folder,f*C(6,31,0),12,8,.25,({0xA65945,0x566C8C,0xD3AF63})[j%3+1],M.Fabric)
        end)
    end
    panel(folder,plaza*C(0,18,-61)*A(0,pi,0),130,9,"ROCKEFELLER   PLAZA",charcoal,0xFFDEA0)
    -- Bronze rings, fan of water, linden alleys and fluted limestone on the plaza
    cell(plaza,930,function(m,q)
        local fountain=plaza*C(0,7,-24)
        for k=0,23 do
            local a=k*pi/12
            local arc=fountain*C(15*cos(a),10+15*sin(a),0)*A(0,0,a)
            P(m,arc,.94,4.14,1.3,0xC89549,steel,.24)
            if k%2==0 then P(m,arc*C(-1.35,0,0),2.6,.37,.45,brass,steel) end
        end
        for j=-4,4 do
            local x=j*4
            local last=plaza*V(x,1,-17)
            for k=1,6 do
                local t=k/6
                local a=plaza*V(x*(1+t*.48),1+4*(8-.19*x*x/6)*t*(1-t),-17+24*t)
                G.line(m,last,a,.36,0xBADDE0,M.SmoothPlastic)
                last=a
            end
        end
        for _,d in ipairs({-1,1}) do
            for j=0,3 do
                local path=plaza*C(d*(91+25*j),0,23-j*2)
                P(m,path*C(0,1.35,0),14,2.7,14,0xA7977F,stone)
                G.tree(m,path*C(0,2.7,0),29+j*2,j+4*d,q)
                P(m,path*C(0,2,9),16,1.4,3.8,0x94684A,M.Wood)
                for _,b in ipairs({1,-1}) do P(m,path*C(b*6,1,9),1,2,3,charcoal,steel) end
            end
            for j=1,6 do
                local pilaster=plaza*C(d*(34+j*14),0,-62)
                P(m,pilaster*C(0,19,0),5.4,38,7.2,0xCABFA8,stone)
                P(m,pilaster*C(0,38,0),8,3,9,0xAD8453,steel)
                if q>=3 then for k=-1,1 do P(m,pilaster*C(k*1.25,18,3.7),.57,34,.5,brass,steel) end end
            end
        end
    end)
    -- Gilded, airborne fire bearer, facing the steps of the rink
    local hero=plaza*C(0,16,-21)
    local gold=0xEFB559
    local function volume(x,y,z,w,h,d,a)
        G.part(folder,hero*C(x,y,z)*A(0,0,a or 0),V(w,h,d),gold,steel,Enum.PartType.Ball,nil,.3)
    end
    local function joint(a,b,r)
        G.part(folder,hero*CFrame.lookAt((a+b)*.5,b),V(r,r,(a-b).Magnitude+r*.43),gold,steel,Enum.PartType.Ball,nil,.28)
    end
    volume(-1,0,0,8.4,4.3,4.2,-.29)
    volume(-4,1,0,5,5.9,4.2,-.4)
    volume(-6.6,3.3,1,3.24,4.2,3.5,.6)
    volume(-7.93,3.36,2.27,1,.8,1.1)
    for i=0,6 do volume(-7.7+i*.58,5+.46*sin(i*.66),.5,1.04,2.15,2.91,-.61) end
    for _,path in ipairs({
        {{-4,1,1},{-8,0,2},{-12,3,3},{-14,3.6,3}},
        {{-3,2,-1},{1,6,0},{4,10,1},{6,10.6,2}},
        {{2,-1,1},{7,-6,2},{12,-5,3},{14,-6,3}},
        {{2,-1,-1},{7,1,-2},{11,4,-2},{13,4,-1}}
    }) do
        for j=1,3 do
            local a,b=path[j],path[j+1]
            joint(V(a[1],a[2],a[3]),V(b[1],b[2],b[3]),(path[1][1]>0 and 1.32 or 1)*({2.27,1.58,1.15})[j])
        end
    end
    for j=-2,2 do volume(6+j*.67,13+cos(j),2,1.16,5.4-abs(j),1.25,-j*.24) end
    for j=-4,4 do
        local t=plaza*C(j*14,0,45)
        for k=1,3 do P(folder,t*C(0,.18*k,k*3),14,.35*k,3,0xC7B69E,stone) end
    end
    for _,side in ipairs({-1,1}) do
        for k=0,5 do
            local t=plaza*C(side*(83+k*18),0,-22)
            P(folder,t*C(0,1.85,0),16,3.7,12,0x968775,stone)
            for j=-1,1 do G.tree(folder,t*C(j*4,3.6,0),6,j+k+9,1) end
        end
    end
    local top=deco(-71,4010,221,1110,7,"empire")
    for i=1,5 do P(folder,top*C(0,22+i*34,0),64-i*12,56,64-i*12,i<4 and 0xC8C5B7 or white,steel) end
    local terminal=C(X+1460,0,2820)*A(0,pi/2,0)
    windows(P(folder,terminal*C(0,54,0),278,107,222,0xB2A289,stone),returns,true)
    for i=-1,1 do
        local t=terminal*C(i*74,0,-115)
        P(folder,t*C(0,52,0),56,65,6,0x4B6570,steel,.18)
        for k=-3,3 do P(folder,t*C(k*7,52,-4),1.25,66,2,brass,steel) end
        for _,k in ipairs({-1,1}) do P(folder,t*C(k*33,44,-7),8,88,10,0xD2C6AC,stone) end
        for k=-6,6 do
            local a=k*.24
            P(folder,t*C(30*sin(a),76+21*cos(a),-5)*A(0,0,-a),9,5,7,0xD1BE9C,stone)
        end
    end
    panel(folder,terminal*C(0,13,-128),170,11,"GRAND CENTRAL TERMINAL",0x3B4D45,amber)
    G.part(folder,terminal*C(0,114,-118)*A(0,pi/2,0),V(6,27,27),0xF5DFB2,steel,Enum.PartType.Cylinder)
    G.line(folder,terminal*V(0,114,-122),terminal*V(0,124,-122),1,charcoal)
    G.line(folder,terminal*V(0,114,-122),terminal*V(7,110,-122),1,charcoal)
    local signs={}
    local campaigns={"KITE   /   01","MICA  RADIO","LUMEN STAGE","DUSK  CLUB","NORTHLINE","ZEPHYR","MOON  MARKET","GLASS  ROOM","AFTER  FIVE","TERRA   NYC","THE  RIVET","SILK  STUDIO"}
    local function billboard(board,key)
        local gui=board.Parent
        gui.LightInfluence=0 gui.Brightness=1.28 gui.MaxDistance=970 gui.ClipsDescendants=true
        local art=Instance.new("ImageLabel")
        art.BackgroundTransparency=1 art.Size=UDim2.fromScale(1.15,1.14)
        art.Position=UDim2.fromScale(-.075,-.07)
        art.Image="rbxassetid://100563827279267"
        art.ImageRectSize=Vector2.new(508,252)
        art.ImageRectOffset=Vector2.new(2+key%2*512,2+math.floor(key/2)%2*256)
        art.Parent=gui
        board.ZIndex=2 board.Text=campaigns[key%#campaigns+1]
        board.Size=UDim2.fromScale(.8,.56) board.Position=UDim2.fromScale(.06,.25)
        board.TextStrokeTransparency=.63 board.TextXAlignment=Enum.TextXAlignment.Left
        board.Font=key%2==0 and Enum.Font.Garamond or Enum.Font.GothamBold
        signs[#signs+1]={label=board,index=key,art=art}
    end
    local function broadway(q)
        local now=os.clock()
        for i,b in ipairs(signs) do
            local frame=b.index+math.floor((now+i%4)/6)
            if frame~=b.last then
                b.last=frame
                b.label.Text=campaigns[frame%#campaigns+1]
                b.art.ImageRectOffset=Vector2.new(2+frame%2*512,2+math.floor(frame/2)%2*256)
            end
            if q>=3 and G.effects then
                b.art.Position=UDim2.fromScale(-.075+.065*sin(now*.83+i),-.07+.056*cos(now*.42+i))
            end
        end
    end
    for _,sgn in ipairs({-1,1}) do
        for k=-3,3 do
            local z=1850+k*134
            if k~=0 then
                local t=C(X-1380+sgn*69,0,z)*A(0,sgn*pi/2,0)
                tower(-1380+sgn*149,z,148,127,241+13*k,13+k)
                cell(t,625,function(m,q)
                    local f=t*C(0,10,-10)
                    if q>=3 and G.quality>=3 then
                        local halo=P(m,t*C(0,14.4,-12),108,.56,7.8,0xFFD8A0,glow)
                        if G.effects then lamp(halo,35,.76) end
                        if k%2==1 then fit(m,"Kiosk",t*C(19,5.7,-26)*A(0,.22,0),10,10.8,7.6) else fit(m,"Basket",t*C(19,2,-26),3,3.6,3) end
                    end
                    P(m,f,84,1.92,12,0x25212C,steel)
                    P(m,f*C(0,-1,-5.7),83,.45,.72,0xFFDEA6,glow)
                    panel(m,f*C(0,2,-5.54),62,3.8,shops[(k*sgn+16)%#shops+1],charcoal,amber)
                    for d=-2,2 do
                        P(m,f*C(19*d,-5,-3),1.75,10,1.84,brass,steel)
                        if q>=3 then
                            P(m,f*C(19*d,-1.16,-2),5,.18,4,0xF5DFB0,glow)
                        end
                    end
                    if q>1 then
                        for d=-1,1 do
                            local b=t*C(d*39,0,-21)
                            P(m,b*C(0,2,0),5,4,7,0x675E61,stone)
                            G.tree(m,b*C(0,4,0),13,d+k,q)
                        end
                    end
                end)
                local variant=(k*sgn+3)%4
                local decks=({{44,56,47},{72,62},{51,43,76},{87,70}})[variant+1]
                local bottom=16
                local curb=t*C(0,0,-18)
                P(folder,curb*C(0,-.12,0),132,.67,33,0x888684,stone)
                P(folder,curb*C(0,.1,-16.3),132,.48,.9,0xB7ABA0,stone)
                for j,height in ipairs(decks) do
                    local width=j==1 and 117 or 113-7*((j+variant)%3)
                    local ad=t*C((j%2==0 and 1 or -1)*(117-width)*.45,bottom+height/2,-6.8-(j+variant)%3)
                    bottom+=height+2
                    local key=7*k+3*j+sgn
                    local bg=({0x662D40,0x1B4548,0x874731,0x213650,0x443650})[key%5+1]
                    local mode=(k*sgn+j)%3
                    local col=({0xE59B69,0x98DADD,0xE6C16D})[mode+1]
                    local full=height>=60 or mode==0
                    P(folder,ad*C(0,0,1.7),width+2,height+1,4.2,0x22232D,steel,.14)
                    local span=full and width-1 or width-34
                    local board=G.sign(P(folder,ad*C(full and 0 or 16,0,-.72),span,height-1,.38,bg,steel),"",white,nil,math.floor(150*span/height))
                    billboard(board,key)
                    if abs(k)==1 and full and j<3 then G.fame=G.fame or {} G.fame[#G.fame+1]=board.Parent end -- R56: the residents' wall of fame (module Rise)
                    if not full then
                        local pivot=ad*C(16-width/2,0,-1.03)
                        if mode==1 then
                            for bar=-2,2 do
                                P(folder,pivot*C(5*bar,0,0)*A(0,0,-.21),3.7,31-abs(bar)*8,.45,col,glow)
                            end
                        else
                            for bar=-1,1 do P(folder,pivot*C(0,8*bar,0)*A(0,0,.4),21,5.2,.72,col,glow) end
                        end
                    end
                    for _,endX in ipairs({-1,1}) do P(folder,ad*C(endX*width/2,0,-1),.76,height,1.2,col,glow) end
                    P(folder,ad*C(0,-height*.5,-1),width,.69,1.2,j%2==1 and amber or white,glow)
                end
                -- Two illuminated theatre blades read along the street, edge-on to the walls.
                if abs(k)==2 then
                    local blade=t*C(k*23,48,-18)
                    local sign=P(folder,blade,3.8,66,14,sgn==1 and 0x632534 or 0x173E45,steel)
                    for _,side in ipairs({N.Left,N.Right}) do
                        local letters=G.sign(sign,k>0 and "R\nI\nV\nE\nT" or "O\nR\nI\nE\nL",0xFFE0A8,side,80)
                        letters.Parent.LightInfluence=0 letters.Parent.Brightness=1.6
                        letters.Parent.CanvasSize=Vector2.new(100,480) G.boards[#G.boards].near=Vector2.new(100,480)
                    end
                    for _,zEdge in ipairs({-7,7}) do P(folder,blade*C(0,0,zEdge),4,66,.64,amber,glow) end
                    P(folder,blade*C(0,0,10),2,64,6,0x242B3B,steel)
                end
            end
        end
    end
    -- Three distinct building footprints replace generic plots.
    local function cathedral(t)
        local ivory=0xC2B9A7
        P(folder,t*C(0,39,0),172,78,134,ivory,stone)
        for side=0,3 do
            local width=side%2==0 and 172 or 134
            local face=t*A(0,side*pi/2,0)*C(0,0,side%2==0 and -67 or -86)
            for i=-3,3 do
                local b=face*C(i*width/7,0,0)
                P(folder,b*C(0,37,-1),width/11,54,3,0x354253,M.Glass,.15)
                for _,d in ipairs({-1,1}) do
                    P(folder,b*C(d*width/14,38,-3),3,76,8,ivory,stone)
                    P(folder,b*C(d*width/39,68,-3)*A(0,0,d*.57),1.6,18,3,ivory,stone)
                end
            end
        end
        for _,d in ipairs({-1,1}) do
            local base=t*C(61*d,0,-59)
            P(folder,base*C(0,59,0),37,118,36,ivory,stone)
            for j=0,3 do
                local b=base*A(0,j*pi/2,0)
                for _,k in ipairs({-1,1}) do
                    P(folder,b*C(8*k,84,-18),9,49,1.3,0x464745,steel)
                    P(folder,b*C(17*k,79,-18),3,112,4,0xDDD3BB,stone)
                end
                for l=0,1 do
                    local scale=1-l*.52
                    P(folder,b*C(0,145+48*l,-13*scale)*A(.21,0,0),28*scale,57,4,0x657871,steel)
                end
            end
            P(folder,base*C(0,221,0),1.7,23,1.7,brass,steel)
            P(folder,base*C(0,225,0),10,1.7,1.7,brass,steel)
        end
        local rose=t*C(0,56,-73)
        for j=0,23 do
            local b=rose*A(0,0,j*pi/12)
            P(folder,b*C(0,19,0),5.2,2,2,ivory,stone)
            P(folder,b*C(0,10,0),.89,17,1.5,brass,steel)
        end
        for j=-1,1 do
            local door=t*C(j*24,0,-74)
            P(folder,door*C(0,11,0),17,22,3,0x594238,M.Wood)
            for i=0,12 do
                local b=door*C(0,22,0)*A(0,0,(i-6)*pi/12)
                P(folder,b*C(0,9,-2),2.65,3,5,ivory,stone)
            end
        end
    end
    local function hotel(t)
        local zinc=0x50746B
        for i=-1,1 do
            local w=i==0 and 106 or 57
            local h=i==0 and 142 or 174
            local f=t*C(i*81,0,i==0 and 15 or 0)
            P(folder,f*C(0,h/2,0),w,h,108,0xCABCAC,stone)
            for j=0,3 do
                local b=f*A(0,j*pi/2,0)
                elevation(b*C(0,0,j%2==0 and -54 or -w/2),j%2==0 and w or 108,h,i+9+j)
            end
            for j=0,7 do P(folder,f*C(0,h+2+j*4,0),w+7-j*4,4.2,112-j*6,zinc,steel) end
            for j=-1,1 do P(folder,f*C(j*w*.29,h+13,-45),9,13,9,0xE2D9CA,stone) end
        end
        panel(folder,t*C(0,25,-49),71,7,"T H E   P L A Z A",0x273431,0xEACC92)
        P(folder,t*C(0,19,-54),59,2,30,0x364939,steel)
    end
    cathedral(C(X+372,0,1302)*A(0,pi/2,0))

    hotel(C(X+3,0,132))
    for row,z in ipairs({1390,2260,2980,3760}) do
        for col,x in ipairs({-2360,-1710,-1000,-228,489,1008,1550,2110}) do
            if not ((z==1390 and x==489) or (z==2980 and x==1550) or (z==3760 and x==-1000)
                or (z==2260 and (x==-1710 or x==-1000)) or (z==3760 and x==-2360)) then
                local h=rand(161,530)
                if col%3==0 and z<4900 then deco(x,z,173,h,3) else tower(x,z,170,154,h,col+row) end
            end
        end
    end
    for _,z in ipairs({1100,1850,2600,4250}) do
        for i=-14,(z==4250 and 13 or 17) do
            local x=i*131
            local clear=(z~=1100 or x< -1080 or x>240)
            for _,axis in ipairs({-2010,-1380,-640,170,810,1200,1840}) do
                if abs(axis-x)<116 then clear=false end
            end
            if z==4250 and (abs(x+990)<184 or abs(x+71)<204) then clear=false end
            if z==1850 and (x==-1572 or x==-1179) then clear=false end -- these stood inside the Broadway blocks
            if clear then
                local t=C(X+x,0,z-66)*A(0,pi,0)
                local h=rand(112,234)
                local n=i+z+127
                cell(t,980,function(m,q)
                    local wall=facades[n%#facades+1]
                    local shell=P(m,t*C(0,h/2,49),127,h,98,wall,n%3==1 and M.Brick or stone)
                    local rich
                    windows(shell,returns,z>2600) -- R119: the last row before the river stood without a single window: grey boxes at the end of every avenue
                    if z<=2600 and abs(x)<2100 then rich=dress(m,t,127,h,n,q,4.35) end
                    P(m,t*C(0,10,-1),116,17,2,0x5A6B70,steel,.12)
                    for k=1,math.floor((h-24)/14) do
                        P(m,t*C(0,17+k*14,-.83),115,9,2,0x455462,M.Glass,.14)
                    end
                    for j=-3,3 do P(m,t*C(j*17,h*.49,-2),3,h*.98,4,wall,stone) end
                    local name=shops[n%#shops+1]
                    panel(m,t*C(0,21,-4.5),99,7,name,charcoal,amber)
                    if q>=2 then
                        P(m,t*C(0,17,-7)*A(-.23,0,0),119,.78,11,n%2==0 and 0x202B35 or 0x733632)
                        shopfront(m,t,6,17,n,q,-2.02,nil,rich and 71)
                    end
                    if q==4 then for k=1,3 do
                        local f=t*C(8,26+14*k,-5)
                        P(m,f,51,.74,8,charcoal,steel)
                        G.line(m,f*V(-9,0,-2),f*V(9,14,-2),.67,charcoal,steel)
                        for j=1,3 do P(m,f*C(0,j*1.1,-4),51,.24,.21,charcoal,steel) end
                    end end
                end)
            end
        end
    end
    for i=1,120 do seed:NextNumber() end -- R158: the lone towers beside the park made room for real streets (module Uptown); what comes after them keeps its numbers
    -- Central Park Tower, cantilever and crown
    tower(-985,253,133,126,1090,3,"parktower")
    storeys(nil,C(X-1015,1090,245),89,100,101,0x647B8B,M.Glass,.14)
    for j=-3,3 do P(folder,C(X-1015+j*11,1134,245),1.4,112,104,white,steel) end
    -- 111 West 57th, stepped eastern profile with terra cotta ribs
    for i=0,9 do
        local t=C(X-338-i*2.6,i*111+55.5,243)
        P(folder,t,91-i*5.2,111,85,0x648292,M.Glass,.19)
        for j=-3,3 do P(folder,t*C(j*(12-i*.68),0,0),1.69,111,86.2,0xB99E7D,steel) end
    end
    -- 432 Park, square limestone grid and open mechanical bands
    local park=C(X+1420,0,663)
    storeys("park432",park,98,1046,98,0x344D62,M.Glass,.11)
    local open432=openBand("park432",0)
    for i=0,6 do for _,q in ipairs({-1,1}) do
        P(folder,park*C(i*16-48,523,q*49),3.7,1046,3.8,0xC0B9A8,stone)
        P(folder,park*C(q*49,523,i*16-48),3.8,1046,3.7,0xC0B9A8,stone)
    end end
    for i=1,65 do if i%11~=0 then
        if i*16+1.9>open432[1] and i*16-1.9<open432[2] then
            for q=0,3 do P(folder,park*A(0,q*pi/2,0)*C(0,i*16,-49.6),101,3.8,1.9,0xC0B9A8,stone) end
        else P(folder,park*C(0,i*16,0),101,3.8,101,0xC0B9A8,stone) end
    end end
    progress(.47) task.wait()
    for i=-9,16 do
        local x=128*i+35
        if abs(x+640)>48 and abs(x-170)>48 and abs(x-810)>48 and abs(x-1840)>48 and abs(x-1200)>48 then
            for _,side in ipairs({-1,1}) do tree(C(X+x,0,445+side*44),28+6*cos(i),i*side+111) end
        end
    end
    local asphalt=0x434549 -- R125: measured in tools/eye against the owner's examples
    -- was 0x55575B -- R118: the new surface is darker by itself than the engine's; R119: neutral and darker, the lines stand out
    local loop=R.roads[3]
    -- R176: roads were a smooth grey plate that mirrored the sun. Now the asphalt is dull, and on it lies what years leave behind: oil in the middle of the lanes, seams and cracks
    -- closed with tar, patches, covers, tyre marks, a red lane for buses (tools/mat/road.py). Every picture is as wide as the part it lies on.
    local WEAR={lane17={70880749374382,62},lanebus={87970426846308,124},lane31={79170160502345,66},ring38={129507954352167,70},ring32={89544065457287,70},ring23={109137325268908,70},a={112637114356472,112},b={139120166649499,118},w={128488701286680,130}}
    local function wear(part,lanes,marks,k)
        for z,name in ipairs({lanes,marks}) do if z==1 or (G.quality or 3)>=2 then local e=WEAR[name]
            local t=Instance.new("Texture") t.Name="NYDWear" t.Face=Enum.NormalId.Top t.Texture="rbxassetid://"..string.format("%.0f",e[1]) t.StudsPerTileU=part.Size.X t.StudsPerTileV=e[2] t.OffsetStudsV=(k or 0)*37%e[2] t.ZIndex=z t.Parent=part end end
        return part
    end
    for _,x in ipairs({-640,170,810}) do
        local f=C(X+x,0,222.5)
        roads[#roads+1]=P(folder,f*C(0,-.64,0),48,1.24,445,asphalt,M.Asphalt) wear(roads[#roads],"lane17",x<0 and "a" or "b",x)
        if G.wetRoad then G.wetRoad(roads[#roads]) end
        P(folder,f*C(0,.016,0),.44,.05,378,0xF5C265)
        for _,z in ipairs({-168,168}) do
            for i=-4,4 do P(folder,f*C(i*3.9,.058,z>0 and 183.5 or -183.5),2,.052,9,white) end
            local t=f*C(20,0,z>0 and 178 or -178)
            local phase=(#G.crossings*3)%24
            G.crossings[#G.crossings+1]={x=X+x,z=z>0 and 445 or 0,phase=phase}
            for _,direction in ipairs({-1,1}) do
                local t=C(X+x+direction*20,0,(z>0 and 445 or 0)+direction*34.6)*A(0,direction*pi/2,0)
                G.post(function()
                P(folder,t*C(0,10,0),.5,20,.5,charcoal,steel)
                P(folder,t*C(0,19,0),2.35,5.9,2,0xCF882E,steel)
                local row={phase=phase} signals[#signals+1]=row
                for k=1,3 do row[k]=G.part(folder,t*C(0,22.2-1.6*k,0)*A(0,pi/2,0),V(2.2,1.11,1.11),charcoal,steel,Enum.PartType.Cylinder) end
                end)
            end
            G.post(function()
            P(folder,t*C(0,12,0),.56,24,.56,charcoal,steel)
            P(folder,t*C(-11,23,0),22,.54,.56,charcoal,steel)
            for _,a in ipairs({0,pi}) do
                panel(folder,t*C(0,17,0)*A(0,a,0),16,2.85,z>0 and "W 57 St" or "Central Park S",0x14614A)
            end
            for _,j in ipairs({-7,-19}) do
                P(folder,t*C(j,20,0),2.11,5.72,1.47,0xCA8329,steel)
                local signal={phase=phase+12} signals[#signals+1]=signal
                for k=1,3 do signal[k]=G.part(folder,t*C(j,23.1-1.6*k,0)*A(0,pi/2,0),V(1.7,1.15,1.15),k==3 and 0x54F8AB or charcoal,k==3 and glow or steel,Enum.PartType.Cylinder) end
            end
            end)
        end
    end
    for _,x in ipairs({-640,170,810}) do
        for _,d in ipairs({-1,1}) do
            for i=-6,6 do P(folder,C(X+x+d*23.5,.099,445+i*4.71),9,.048,2.32,0xDDD9CF) end
        end
    end
    for i,x in ipairs({-2010,-1380,-640,170,810,1200,1840}) do
        for j,z in ipairs({1100,1850,2600}) do
            local wide=x==-1380 and 31 or 17.5 -- the avenue's kerb; the streets are 17.5
            G.crossings[#G.crossings+1]={x=X+x,z=z,phase=((i+j)*3)%24}
            for k=0,3 do
                local span,away=k%2==0 and wide or 17.5,k%2==0 and 17.5 or wide
                -- local +Z looks down one arm of the junction: zebra across it, signal post on its right corner
                local arm=C(X+x,0,z)*A(0,k*pi/2,0)
                if x==-1380 and z==1100 and k==2 then continue end -- Broadway starts here
                local n=math.floor(span/3.9)
                for stripe=-n,n do P(folder,arm*C(stripe*3.9*(span-1.6)/(n*3.9),.064,away+6),2.1,.04,8,0xD9D4C9) end
                local t=arm*C(span+2,0,away+2)
                G.post(function()
                P(folder,t*C(0,10,0),.55,20,.55,0x444953,steel)
                P(folder,t*C(-9,20,0),18,.44,.47,0x535A5C,steel)
                local f=t*C(-17,16.9,0)
                P(folder,f,2.52,6.42,1.34,0xB17938,steel)
                local row={phase=((i+j)*3+12*((k+1)%2))%24}
                for n=1,3 do row[n]=P(folder,f*C(0,(2-n)*1.96,-.76),1.37,1.41,.4,charcoal,steel) end
                signals[#signals+1]=row
                end)
            end
        end
    end
    local function street(t,j,w)
        cell(t,550,function(m,q)
            local f=t*C(w+5,0,0)
            if q>=3 and G.quality>=3 and w~=38 then
                detail(m,f*C(0,0,7),j)
                if j%2==0 then puddle(m,f*C(-8,.069,-22)) end
            end
            G.post(function()
            P(m,f*C(0,13,0),.48,26,.48,0x42404A,steel)
            G.line(m,f*V(0,23,0),f*V(-5,27,0),.48,charcoal,steel)
            P(m,f*C(-6,27,0),4.3,.52,1.38,charcoal,steel)
            head(P(m,f*C(-6,26.67,0),3.7,.26,1.23,0xFFE0AF,glow),26.67)
            end)
            if j%3==0 then
                local b=f*C(5,0,-13)
                P(m,b*C(0,13,0),10,.62,22,charcoal,steel)
                P(m,b*C(4.4,6.6,0),.35,12.9,22,0x618295,M.Glass,.15).Transparency=.45
                P(m,b*C(1,2.3,1),2.9,.45,16,brass,steel)
                panel(m,b*C(0,6.4,-10),8,12,({"BUS","EAST","LOCAL","NYC","WEST"})[j%5+1],0x15527A)
                P(m,b*C(0,12.45,0),1,.19,20,white,glow)
            else
                NY.kerb.put(m,"hydrant",f*C(-1,.2,16)) -- R126
            end
            if q>=3 and w~=38 then
                -- Scored curb, drains and staggered asphalt seams. Keep the junction clear.
                local bed=t*C(w-1,.048,0)
                for k=-3,3 do
                    P(m,bed*C(1.47,.24,k*10),.94,.5,9.87,k%3==0 and 0xA09A8E or 0xB5AEA2,stone)
                end
                if j%3~=2 then
                    local patch=t*C(w*.67,.028,-19+j%6)*A(0,.026*sin(j),0)
                    P(m,patch,6.36,.026,10.8,0x56595D,M.Asphalt,.035)
                    P(m,patch*C(3.21,.006,0),.11,.02,11.3,0x414348,M.Asphalt)
                    local last=patch*V(-3.16,.012,-5.25)
                    for k=1,7 do
                        local nextPt=patch*V(-3.45+.19*cos(k+j),.016,-5.25+k*1.68)
                        G.line(m,last,nextPt,.078,0x3D4146,M.Asphalt,.029)
                        last=nextPt
                    end
                end
                if q==4 then
                    -- Paired warm bollards and curbside planters distinguish the avenue.
                    local base=f*C(2,0,28)
                    P(m,base*C(0,1.34,0),4.4,2.68,11.8,0x564E49,stone)
                    P(m,base*C(0,2.62,0),4.6,.48,12.1,0x948677,stone)
                    for k=-1,1 do G.tree(m,base*C(0,2.81,k*3.7),5.2+.65*cos(j+k),j+k,G.leafMesh and 3 or 1) end
                    for _,d in ipairs({-1,1}) do
                        local post=base*C(-3,0,d*7)
                        P(m,post*C(0,1.94,0),.62,3.76,.62,charcoal,steel)
                        P(m,post*C(0,3.42,0),.66,.47,.66,0xF4CC8D,glow)
                    end
                end
            end
            if q>1 then
                G.part(m,t*C(5,.047,12)*A(0,0,pi/2),V(.064,3.8,3.8),charcoal,steel,Enum.PartType.Cylinder)
                for i=-3,3 do P(m,t*C(w-2,.055,12+i*.48),2.63,.085,.23,charcoal,steel) end
            end
        end)
    end
    for j,e in ipairs(loop.segs) do
        local a,b,w=e.a,e.b,e.w
        local first,last=V(a.x,0,a.z),V(b.x,0,b.z)
        local cf=CFrame.lookAt((first+last)/2,last)
        local h=e.len
        local function off(p,n,y)return V(p.x-p.fz*n,p.y+y,p.z+p.fx*n) end
        local function stripe(n,y,size,c,ht,mat)
            return G.line(folder,off(a,n,y),off(b,n,y),size,c,mat,ht)
        end
        local join=(abs(a.x-X+1510)<60 and abs(a.z)<130) or (a.post==24 and abs(a.x-X+1510)<160)
        local crossing=false
        for _,other in ipairs(R.links) do
            local x,z=cf.Position.X-other.a.x,cf.Position.Z-other.a.z
            local t=math.clamp(x*other.dx+z*other.dz,0,other.len)
            if (x-t*other.dx)^2+(z-t*other.dz)^2<(other.w+h*.5+12)^2 then crossing=true break end
        end
        if a.post<=3 or (a.post>=24 and a.post<=27) then
            for _,x in ipairs({-640,170,810}) do if abs(cf.Position.X-X-x)<h*.5+28 then crossing=true end end
        end
        roads[#roads+1]=P(folder,cf*C(0,-1.05,0),2*w+1,2.1,h+1+1.47*w*abs(a.fx*b.fz-b.fx*a.fz),asphalt,M.Asphalt) wear(roads[#roads],w==38 and "ring38" or w==23 and "ring23" or "ring32","w",j)
        if G.wetRoad then G.wetRoad(roads[#roads]) end
        if w==38 and a.x>X+2500 and (abs(a.z-1100)<155 or abs(a.z-1850)<155 or abs(a.z-2600)<155) then crossing=true end
        if not join then
            stripe(-.49,.053,.36,0xF1BB60,.052)
            stripe(.49,.053,.36,0xF1BB60,.052)
        end
        for _,q in ipairs({1,-1}) do
            local t=cf*A(0,q==1 and 0 or pi,0)
            if w==38 and a.x>X+2500 and (abs(a.z-1100)<155 or abs(a.z-1850)<155 or abs(a.z-2600)<155) then crossing=true end
        if not join then
                stripe(q*(w-1.88),.044,.43,0xD5D4C9,.063)
                if w>24 then for f=-1,1 do P(folder,t*C(w*.48,.055,h*f/3),.41,.054,h*.133,0xDBDBD4) end end
                if not crossing then
                    if w==38 then
                        stripe(q*(w+.41),1.53,1.54,0x919497,3.15,stone)
                        stripe(q*w,2.84,.42,white,.24)
                    else stripe(q*(w+6.4),-.01,11.4,0xA7A298,.64,stone) stripe(q*(w+.4),-.01,.9,0xC4BDB0,.86,stone) end
                end
            end
            if not join and not crossing then
                if w~=38 or j%3==0 then street(t,j,w) end
            end
        end
        if j%3==0 then
            cell(cf,425,function(m,q)
                P(m,cf*C(-7,.024,0),7,.03,14,0x55595C,M.Asphalt)
                P(m,cf*C(0,.026,-16),w*2,.031,.18,0x252731)
                if q>=2 then for k=1,2 do
                    P(m,cf*C(10+k*6,.036,17)*A(0,.02,0),.74,.026,38,0x272B33,M.Asphalt).Transparency=.51
                end end
            end)
        end
        if j%34==0 then progress(.47+.43*j/#loop.segs) task.wait() end
    end
    NY.kerb=require(script.Parent.Kerb).new(G,R) G.kerb=NY.kerb if G.winter then G.drifts=require(script.Parent:WaitForChild("Drifts")).new(G,R) end
    for i,link in ipairs(R.links) do
        if link.airport then continue end
        local e=link
        if link.airportApproach then e=table.clone(link) e.b={x=X+2750,z=2600} e.len=5510 end -- beyond the shore module Airport draws
        local a,b=V(e.a.x,0,e.a.z),V(e.b.x,0,e.b.z)
        local cf=CFrame.lookAt((a+b)*.5,b)
        local w=e.w
        local spans=math.ceil(e.len/390)
        local h=e.len/spans
        for k=1,spans do
            local t=cf*C(0,0,(k-.5-spans*.5)*h)
            roads[#roads+1]=P(folder,t*C(0,-1.05-i*.001,0),2*w+.8,2.1,h+.25,asphalt,M.Asphalt) wear(roads[#roads],e.curb>30 and "lane31" or (e.zone=="FIFTH AVENUE" or e.zone=="THIRD AVENUE") and "lanebus" or "lane17",e.curb>30 and "w" or (i+k)%2==0 and "a" or "b",i*3+k)
            if G.wetRoad then G.wetRoad(roads[#roads]) end
            local curb=e.curb
            local lane=curb>30 and 15 or 8.9
            cell(t,330,function(m,q)
                -- a street lamp every ~85 studs, 1.9 studs behind the kerb on both sides (never at a junction)
                for _,side in ipairs({1,-1}) do
                    for along=-h/2+42,h/2-42,85 do
                        local pole=t*C(side*(curb+1.9),0,along)
                        if offRoad(pole.Position,1.2) and not R.mouth(pole.Position) then
                            G.post(function()
                            P(m,pole*C(0,13,0),.55,26,.55,0x50545A,steel)
                            P(m,pole*C(0,.8,0),1.3,1.6,1.3,0x50545A,steel)
                            P(m,pole*C(-side*4,26,0),9,.35,.51,charcoal,steel)
                            head(P(m,pole*C(-side*7,25.7,0),3,.25,.86,0xFFE5AD,glow),25.7)
                            if G.winter and q>=2 and math.floor(along/85+.5)%2==0 then -- R93: a snowflake of light on every other post
                                P(m,pole*C(side*1.1,18,0),2,.14,.14,charcoal,steel)
                                for k=0,2 do P(m,pole*C(side*2.3,18,0)*A(0,0,k*pi/3),.17,4,.14,0xCFE8FF,glow) end
                            end
                            end)
                        end
                    end
                end
            end)
            -- double yellow centre line, white kerb lines and lane dashes; none of them inside a junction
            local n=math.max(1,math.floor(h/13))
            local open={}
            for j=1,n do
                local at=t*C(0,0,(j-.5-n/2)*h/n)
                open[j]=offRoad(at.Position,7,e)
            end
            local j=1
            while j<=n do
                if not open[j] then j+=1 continue end
                local from=j
                while j<=n and open[j] do j+=1 end
                local mid,len=((from+j-1)/2-.5-n/2)*h/n,(j-from)*h/n
                for _,side in ipairs({-1,1}) do
                    P(folder,t*C(side*.38,.034,mid),.3,.041,len,0xD8A640)
                    P(folder,t*C(side*(curb-1),.03,mid),.36,.035,len,0xCBC7B8)
                end
            end
            -- R126: trees, hydrants, baskets, signs along both kerbs (module Kerb)
            cell(t,380,function(m,q) NY.kerb.line(m,t,h,curb,q,function(p,far) return offRoad(p,far,e) end,noise) if G.drifts then G.drifts.line(m,t,h,curb,q,function(p,far) return offRoad(p,far,e) end,noise) end end) -- R167: snow
            cell(t,520,function(m,q)
                for j=1,n do if open[j] and j%2==0 then for _,side in ipairs({1,-1}) do
                    P(m,t*C(side*lane,.036,(j-.5-n/2)*h/n),.38,.032,8,0xD5D4CA)
                end end end
            end)
            cell(t,690,function(m,q)
                for _,side in ipairs({1,-1}) do
                    local pole=t*C(side*(w+6),0,-h*.23)
                    if offRoad(pole.Position,0,e) then
                        if side==1 and e.dx>.99 and e.a.z<8500 and (e.a.z~=2600 or pole.Position.X-X<1090) then
                            local cx=pole.Position.X-X
                            local fit=true
                            for _,axis in ipairs({-2010,-1380,-640,170,810,1200,1840,2370,4350,5270}) do
                                if abs(cx-axis)<130 then fit=false end
                            end
                            for _,lot in ipairs(parcels) do
                                local x,z,r,w,d=table.unpack(lot)
                                local angle=r*pi/2
                                local px,pz=x+math.sin(angle)*d/2,z+math.cos(angle)*d/2
                                if r%2~=0 then w,d=d,w end
                                if abs(cx-px)<w/2+86 and abs(pole.Position.Z+74-pz)<d/2+51 then fit=false break end
                            end
                            if fit and cx<2450 and e.a.z~=4250 and not (e.a.z==1100 and (cx> -1080 and cx< -640 or cx>250 and cx<560)) then
                                local f=pole*A(0,pi/2,0)*C(0,0,31)
                                local mat=e.a.z>4500 and M.Brick or stone
                                local tint=facades[(k+i)%#facades+1]
                                P(m,f*C(0,44,43),161,88,86,tint,mat)
                                for j=1,5 do P(m,f*C(0,j*15,-1),151,10,3,0x3E535B,M.Glass,.11) end
                                for j=-4,4 do P(m,f*C(j*17,44,-2),3,88,4,tint,mat) end
                                P(m,f*C(0,23,-4),167,1,11,brass,steel)
                                panel(m,f*C(0,26,-4),84,6,shops[(k*7+i)%#shops+1],charcoal,amber)
                            end
                        end
                    end
                end
                if q>=2 then
                    P(m,t*C(-9,.031,0),8,.035,26,0x3C3F43,M.Asphalt)
                    G.part(m,t*C(6,.042,-56)*A(0,0,pi/2),V(.065,3.8,3.8),0x42454A,steel,Enum.PartType.Cylinder)
                end
            end)
        end
        if i%7==0 then task.wait() end
    end
    avenues()
    -- R176: the painted arrows before the big crossings and the white grid that keeps them free
    local function bar(m,cf,x,z,len,turn) P(m,cf*C(x,.036,z)*A(0,turn or 0,0),.42,.03,len,0xCFCDC4) end
    local function arrow(m,cf,right) -- its nose looks to -Z
        bar(m,cf,0,1,8.4) for _,s in ipairs({-1,1}) do bar(m,cf,s*.82,-2.5,2.5,s*.72) end
        if right then bar(m,cf,1.5,1.2,3,pi/2) for _,s in ipairs({-1,1}) do bar(m,cf,2.3,1.2+s*.72,2,s*.9+pi/2) end end
    end
    for _,x in ipairs({-2010,-640,170,810,1200,1840}) do for _,z in ipairs({1100,1850,2600}) do
        cell(C(X+x,0,z),470,function(m,q)
            if x>-2000 and z>1100 then local grid=P(m,C(X+x,.012,z),33,.03,33,0xFFFFFF) grid.Transparency=1 local d=Instance.new("Decal") d.Face=Enum.NormalId.Top d.Texture="rbxassetid://"..string.format("%.0f",138500461269689) d.Transparency=.12 d.Parent=grid end
            if q>=2 then for k=0,3 do local cf=C(X+x,0,z)*A(0,k*pi/2,0) for _,far in ipairs({47,108}) do arrow(m,cf*C(4.6,0,far),false) arrow(m,cf*C(13,0,far),true) end end end
        end)
    end end
    local infillLots={
        {-2210,1580,150,145,228},
        {2580,1510,150,145,102},
        {-2220,870,120,110,116},
        {-1050,3660,150,110,172},
        {2380,2930,210,175,256},
        {500,780,150,110,130},
        {-2200,680,120,145,74},
        {2480,4020,120,110,214},
        {-1280,170,120,175,116},
        {2320,3140,120,110,130},
        {-930,3910,120,145,144},
        {-2280,2040,150,145,270},
        {2520,880,150,175,270},
        {-2480,2440,180,110,228},
        {-1160,3880,150,145,116},
        {-1760,3960,120,145,158},
        {-1730,2240,150,175,186},
        {-1500,770,210,145,88},
        {-2580,710,120,110,144},
        {2500,2390,180,145,270},
        {2410,2740,180,110,256},
        {2460,2210,180,145,214},
        {2360,3580,210,145,228},
        {-270,1580,120,110,102},
        {320,3970,120,110,242},
        {-1280,830,120,110,88},
        {2590,3760,210,145,102},
        {2130,2760,150,110,242},
        {2080,3980,120,145,88},
        {2420,2030,210,145,256},
        {-2440,1660,180,110,144},
        {2340,1460,150,110,284},
        {-2280,2780,180,110,144},
        {1680,3950,120,145,200},
        {2200,780,210,175,186},
        {-1390,580,150,110,130},
        {-2600,930,210,110,284},
        {1010,3980,120,110,88},
        {-2350,3540,180,175,144},
        {-810,3670,120,110,214},
        {1490,1580,180,110,186},
        {-990,1560,120,110,158},
        {-2270,2420,120,110,214},
        {1370,3950,150,110,200},
        {-450,3840,210,110,200},
        {-2540,3650,120,110,74},
        {2540,1680,180,110,158},
        {-2170,3990,150,110,116},
        {-1800,280,120,110,88},
        {-1220,3670,120,110,158},
        {-2550,3850,120,175,186},
        {2300,3850,150,175,144},
        {-1740,840,120,110,228},
        {-2570,2120,150,175,144},
        {-470,3690,180,110,284},
        {-2160,1260,120,110,186},
        {-2370,640,120,175,130},
        {-1720,590,180,110,74},
        {10,3750,120,110,144},
        {-360,3980,210,110,116},
        {1370,160,120,145,158},
        {-2550,1370,120,175,228},
        {2130,1570,210,110,144},
        {2300,4020,150,110,256},
        {-2350,3150,210,110,228},
        {2360,1290,180,110,228},
        {2180,2040,150,175,130},
        {610,3920,210,110,186},
    }
    local palette={0x8B6153,0x89979A,0x837C71,0x9E9386,0x617A85}
    for i,lot in ipairs(infillLots) do
        local x,z,w,d,h=table.unpack(lot)
        local cf=C(X+x,0,z)
        local tint=palette[1+i%#palette]
        local function story(y,height,width,depth)
            local p=P(folder,cf*C(0,y+height/2,0),width,height,depth,tint,i%5==0 and M.Brick or stone)
            windows(p,{N.Front,N.Back,N.Left,N.Right})
            P(folder,cf*C(0,y+height-.4,0),width+1.6,1.58,depth+1.6,charcoal,steel)
        end
        local base=h>144 and math.floor(h*.55) or h
        story(0,base,w,d)
        if base<h then story(base,h-base,w-22,d-26) end
        P(folder,cf*C(0,h+4,0),w*.28,8,d*.4,0x767878,steel)
        local side=x>2100 and 1 or x< -2100 and -1 or (i%2)*2
        local span=abs(side)==1 and d or w
        local front=cf*A(0,side*pi/2,0)*C(0,0,-(abs(side)==1 and w or d)/2)
        P(folder,front*C(0,7,-.35),span-4,14,.91,0x5C6C72,M.Glass,.11)
        P(folder,front*C(0,15,-.5),span+1,1.3,3.8,0xBBB19D,stone)
        cell(front,480,function(m,q)
            if q>=3 then
                fit(m,i%3==0 and "Bistro" or "Galerie",front*C(0,7.36,-2.85),span*.72,14.4,6)
                if i%3==0 then fit(m,"Cistern",cf*C(19,h+12,0),14,24,14) end
            end
            for j=-4,4 do P(m,front*C(j*span*.11,7,-.84),1.2,14,1.2,tint,stone) end
            if q>1 then shopfront(m,front,8,span*.11,i,q,-.84) end
        end)
    end

    -- R49: the empty middles of the blocks become lawns with trees and benches, car parks and ball courts (R.greens).
    local function bench(m,t)
        for _,x in ipairs({-2.6,2.6}) do P(m,t*C(x,.95,0),.3,1.9,1.7,charcoal,steel) end
        P(m,t*C(0,1.75,0),6.6,.26,1.7,0x8A6242,M.WoodPlanks)
        P(m,t*C(0,2.95,.85)*A(.16,0,0),6.6,1.5,.22,0x8A6242,M.WoodPlanks)
    end
    for i,g in ipairs(R.greens) do
        local w,d=g[3]-g[1],g[4]-g[2]
        local mid=C(X+(g[1]+g[3])/2,.16,(g[2]+g[4])/2)
        local use=R.greenUse(i)
        if use=="park" then
            P(folder,mid*C(0,-.1,0),w,.5,d,0x55703F,grass).CastShadow=false
            for _,q in ipairs({-1,1}) do
                P(folder,mid*C(0,.12,q*(d/2+.4)),w+1.6,.7,.8,0xB9B2A6,stone)
                P(folder,mid*C(q*(w/2+.4),.12,0),.8,.7,d,0xB9B2A6,stone)
            end
            -- two gravel walks and a round bed with a tree in the middle
            P(folder,mid*C(0,-.06,0),w,.5,7,0xB7A88C,M.Pebble).CastShadow=false
            P(folder,mid*C(0,-.055,0),7,.5,d,0xB7A88C,M.Pebble).CastShadow=false
            G.part(folder,mid*C(0,.2,0)*A(0,0,pi/2),V(1,20,20),0xB9B2A6,stone,Enum.PartType.Cylinder)
            G.part(folder,mid*C(0,.3,0)*A(0,0,pi/2),V(1,18,18),0x4A6636,grass,Enum.PartType.Cylinder)
            tree(mid*C(0,.6,0),30,i*7+3)
            for k,c in ipairs({{-1,-1},{1,-1},{-1,1},{1,1}}) do
                tree(mid*C(c[1]*w*.32,.1,c[2]*d*.32),24+(i*5+k*3)%8,i*11+k)
            end
            cell(mid,430,function(m,q)
                for k=0,3 do
                    local f=mid*A(0,k*pi/2,0)
                    bench(m,f*C(8,.1,-15)*A(0,pi/2,0)) bench(m,f*C(-8,.1,-15)*A(0,-pi/2,0))
                end
                if q>=3 then
                    for k=1,8 do
                        local a=k*pi/4
                        G.part(m,mid*C(6.6*cos(a),1.2,6.6*sin(a)),V(2.6,1.7,2.6),({0xB5485A,0xD9A441,0xE8E2D4,0x7A5AA6})[k%4+1],M.LeafyGrass,Enum.PartType.Ball)
                    end
                end
            end)
        elseif use=="home" then -- R92: a lawn; house, hedge and paths are one model (module Estate)
            P(folder,mid*C(0,-.1,0),w,.5,d,0x55703F,grass).CastShadow=false
            for _,q in ipairs({-1,1}) do P(folder,mid*C(0,.12,q*(d/2+.4)),w+1.6,.7,.8,0xB9B2A6,stone) P(folder,mid*C(q*(w/2+.4),.12,0),.8,.7,d,0xB9B2A6,stone) end
            local f=R.flatBy[R.plots[i]] for k,c in ipairs({{-52,-64},{-20,-66},{22,-66},{52,-64},{-53,-30},{53,-32},{-53,16}}) do local q=f.base*C(c[1],-.9,c[2]) local l=mid:PointToObjectSpace(q.Position) if math.abs(l.X)<w/2-3 and math.abs(l.Z)<d/2-3 then tree(C(q.X,.3,q.Z),22+(i*5+k*7)%9,i*13+k) end end
        elseif use=="fuel" or use=="cargo" then -- R169: laid by modules Fuel and Cargo
        elseif use=="dealer" or use=="base" then -- the dealership itself is built by module Estate: here only its square
            P(folder,mid*C(0,-.15,0),w,.6,d,0x8C8A86,M.Slate).CastShadow=false
        elseif use=="parking" then
            P(folder,mid*C(0,-.15,0),w,.6,d,0x4A4D50,M.Asphalt).CastShadow=false
            local long=w>=d
            local L,Wd=long and w or d,long and d or w
            local f=long and mid or mid*A(0,pi/2,0)
            cell(mid,430,function(m,q)
                for _,row in ipairs({-1,1}) do
                    for k=0,math.floor((L-12)/12) do
                        P(m,f*C(-L/2+6+k*12,.165,row*(Wd/2-10)),.32,.03,18,0xD9D3C4)
                    end
                end
                for _,c in ipairs({{-1,-1},{1,1}}) do
                    local pole=f*C(c[1]*(L/2-3),0,c[2]*(Wd/2-1.5))
                    G.post(function()
                    P(m,pole*C(0,10,0),.5,20,.5,0x50545A,steel)
                    head(P(m,pole*C(0,20,-c[2]*2),1,.3,4.4,0xFFEACD,glow),20)
                    end)
                end
                panel(m,f*C(-L/2+3,8,Wd/2-1),5,5,"P",0x184971)
            end)
        else
            -- street ball court: painted asphalt, lines, two hoops and a mesh fence with open corners
            local long=w>=d
            local L,Wd=math.min((long and w or d)-8,94),math.min((long and d or w)-8,56)
            local f=long and mid or mid*A(0,pi/2,0)
            P(folder,f*C(0,-.15,0),L+6,.6,Wd+6,0x3E6B72,M.Asphalt).CastShadow=false
            cell(mid,430,function(m,q)
                P(m,f*C(0,.165,0),L-6,.03,Wd-6,0xB3603C,M.Asphalt)
                for _,k in ipairs({-1,1}) do
                    P(m,f*C(0,.2,k*(Wd/2-3)),L-6,.03,.4,white) P(m,f*C(k*(L/2-3),.2,0),.4,.03,Wd-6,white)
                    P(m,f*C(k*(L/2-12),.2,0),17.6,.03,16,0x3E6B72,M.Asphalt)
                    local hoop=f*C(k*(L/2-4),0,0)*A(0,k*pi/2,0)
                    P(m,hoop*C(0,6,1.6),.7,12,.7,charcoal,steel) P(m,hoop*C(0,11.8,.6),.5,.5,2.4,charcoal,steel)
                    P(m,hoop*C(0,12,-.6),6,3.8,.25,white,M.SmoothPlastic)
                    G.part(m,hoop*C(0,10.6,-1.9)*A(0,0,pi/2),V(.16,1.9,1.9),0xE2622A,steel,Enum.PartType.Cylinder)
                    for _,x in ipairs({-1,1}) do
                        P(m,f*C(x*L*.27,5,k*(Wd/2+1)),L*.4,9.6,.12,0x9AA0A4,M.DiamondPlate).Transparency=.72
                        for p=-1,1 do P(m,f*C(x*L*.27+p*L*.2,5,k*(Wd/2+1)),.3,10,.3,charcoal,steel) end
                    end
                end
                P(m,f*C(0,.2,0),.4,.03,Wd-6,white)
                bench(m,f*C(0,0,Wd/2-1.4))
            end)
        end
    end
    -- Open courtyard and side parking on the west side of the avenue
    local lot=C(X-863,.18,874)
    P(folder,lot*C(0,-.37,0),267,.84,398,0x4A4D50,M.Asphalt,.06)
    for j=-5,5 do
        P(folder,lot*C(13*j,.11,58),.29,.042,26,0xDFDBBF)
        P(folder,lot*C(13*j,.11,-58),.29,.042,26,0xDFDBBF)
    end
    for side=-1,1,2 do
        P(folder,lot*C(side*88,.18,155),.45,.06,73,0xE6BF79)
        P(folder,lot*C(side*109,1.54,-17),19,3,282,0x827D73,stone)
        for j=-3,3 do tree(lot*C(side*109,3,-18+j*34),27+j,21+j+side) end
    end
    -- Corner brasserie. Banquettes, round marble tables and cantilevered parasols.
    local cafe=C(X-404,0,962)
    cell(cafe,565,function(m,q)
        for j=-2,2 do
            local t=cafe*C(0,0,14*j)
            G.part(m,t*C(0,3.1,0)*A(0,0,pi/2),V(.34,6,6),0xD1BFA1,stone,Enum.PartType.Cylinder)
            P(m,t*C(0,1.51,0),.48,3,.48,brass,steel)
            for _,d in ipairs({-1,1}) do
                local chair=t*C(d*4.24,0,0)
                P(m,chair*C(0,1.73,0),2.98,.35,3.3,0x885032,M.Wood)
                P(m,chair*C(d*1.36,3.17,0),.29,2.86,3.3,0x70432A,M.Wood)
                for k=-1,1,2 do P(m,chair*C(0,.88,k*1.35),2.5,1.77,.17,0x453532,steel) end
                if q>1 then
                    G.part(m,t*C(d*1.7,3.76,0)*A(0,0,pi/2),V(.99,1,1),white,stone,Enum.PartType.Cylinder)
                end
            end
            if j%2==0 then
                P(m,t*C(0,5,0),.29,10,.29,brass,steel)
                for i=0,7 do
                    P(m,t*A(0,i*pi/4,0)*C(0,9.8,3.03)*A(.27,0,0),4.94,.29,6.65,i%2==1 and 0x81382C or 0xE6CDA4,M.Fabric)
                end
            end
        end
    end)
    local station=C(X-1328,.16,2009)*A(0,pi/2,0)
    cell(station,527,function(m,q)
        P(m,station*C(0,.28,0),12,.32,32,charcoal,steel)
        for j=-1,1,2 do
            local edge=station*C(j*6,0,0)
            for k=-7,7 do P(m,edge*C(0,2,k*2),.31,4,.34,0x17483C,steel) end
            P(m,edge*C(0,4,0),.64,.64,32,0x15362D,steel)
            P(m,edge*C(0,6,-15),.68,12,.68,0x17483C,steel)
            G.part(m,edge*C(0,12,-15),V(2.6,2.6,2.6),0x62BB80,glow,Enum.PartType.Ball)
        end
        panel(m,station*C(0,9,-15),11.7,3.8,"Subway",0x152023,white)
        for j=0,12 do P(m,station*C(0,.52-j*.014,-13+j*2),11,.18,1.8,0x4D5256,stone) end
    end)

    -- Discrete street anchors keep the sidewalk activity local to populated blocks.
    G.capture=nil
    progress(.94)
    -- R52: blocks are built and removed a little every frame (G.pump, about 2 ms) instead of up to twelve in one frame.
    local queue,trash,revisions={},{},{}
    local revisionQ,revisionLevel,revisionSpray,revisionRange
    local freshNext=false
    local function needsRevision(b,q,level,spray)
        return b.q~=q or b.level~=level or b.spray~=spray
    end
    -- Cell centres are fixed after build. Gather exact candidates near either the car
    -- or its look-ahead, plus all raised cells (including distant/old-quality cells).
    -- Restore declaration order before the original refresh/unload/queue logic so
    -- the capped kit refresh and equal-distance queue retain their old ordering.
    local CELL=256
    local bins,active,selected,selectedSet={},{},{},{}
    local maxRange=0
    for i,b in ipairs(cells) do
        b.streamOrder=i
        maxRange=math.max(maxRange,b.range)
        local ix,iz=math.floor(b.x/CELL),math.floor(b.z/CELL)
        local col=bins[ix] if not col then col={} bins[ix]=col end
        local bin=col[iz] if not bin then bin={} col[iz]=bin end
        bin[#bin+1]=b
    end
    -- R148: every house outline (R.walls) belongs to the block that builds the house; it is solid for a car until that is done
    if space.outline then for _,w in ipairs(R.walls or {}) do if w[6]-w[5]>8 then
        local far=math.max(w[3],w[4])/2+36 local x,z,best,near=X+w[1],w[2],nil,far^2
        for ix=math.floor((x-far)/CELL),math.floor((x+far)/CELL) do for iz=math.floor((z-far)/CELL),math.floor((z+far)/CELL) do for _,b in ipairs(bins[ix] and bins[ix][iz] or {}) do
            local d=(b.x-x)^2+(b.z-z)^2 if d<near then best,near=b,d end
        end end end
        if best then space.outline(w,best) end
    end end end
    local function gather(x0,z0,x1,z1,x,z,ax,az,range,skipX0,skipZ0,skipX1,skipZ1)
        for ix=x0,x1 do
            local col=bins[ix]
            if col then for iz=z0,z1 do
                if not skipX0 or ix<skipX0 or ix>skipX1 or iz<skipZ0 or iz>skipZ1 then
                    local bin=col[iz]
                    if bin then for _,b in ipairs(bin) do
                        local dist=math.min((x-b.x)^2+(z-b.z)^2,(ax-b.x)^2+(az-b.z)^2)
                        if b.m or dist<(b.range*range)^2 then selected[#selected+1]=b selectedSet[b]=true end
                    end end
                end
            end end
        end
    end
    local function nearbyCells(x,z,ax,az,range)
        table.clear(selected) table.clear(selectedSet)
        local reach=maxRange*range
        local x0,z0=math.floor((x-reach)/CELL),math.floor((z-reach)/CELL)
        local x1,z1=math.floor((x+reach)/CELL),math.floor((z+reach)/CELL)
        gather(x0,z0,x1,z1,x,z,ax,az,range)
        if ax~=x or az~=z then
            gather(math.floor((ax-reach)/CELL),math.floor((az-reach)/CELL),math.floor((ax+reach)/CELL),math.floor((az+reach)/CELL),x,z,ax,az,range,x0,z0,x1,z1)
        end
        for b in pairs(active) do if not selectedSet[b] then selected[#selected+1]=b end end
        table.sort(selected,function(a,b)return a.streamOrder<b.streamOrder end)
        return selected
    end
    local function raise(b)
        -- A normally unloaded distant model may still wait in trash. On a quick return,
        -- remove exactly that old model before creating any new collision/visible geometry.
        -- Its queued trash record becomes an inert tombstone, not a second Destroy call.
        if b.retired then b.retired:Destroy() b.retired=nil end
        local q=G.quality or 3
        local level=math.clamp(q+(G.density or 3)-3,1,q<3 and 2 or 4)
        local m=G.group(nil,"Street")
        b.batch={}
        G.capture,G.batch=space,b.batch
        G.solid=true
        b.build(m,level)
        if b.lots and q>=3 then infill(m,b,math.min(q,level)) end
        G.solid=false
        b.kit=kit~=nil
        G.capture,G.batch=nil,nil
        b.level=level b.q=q b.spray=G.leafMesh~=nil m.Parent=folder b.m=m active[b]=true
    end
    -- Quality/density/leaf changes can invalidate nearly the entire city at once. Keep the
    -- existing model AND its collision batch until its one budgeted retirement/rebuild starts.
    -- Never construct a replacement alongside the old batch: Region's capture inserts immediately.
    -- Dropped collision entries are no longer in Region; do not retain their
    -- bucket/object references in every inactive static cell until its next visit.
    local function drop(b,deferred)
        space.clear(b.batch) b.batch=nil
        if deferred then b.retired=b.m trash[#trash+1]={b,b.m} else b.m:Destroy() end
        b.m=nil active[b]=nil b.revisionAt=nil
    end
    -- R58: a block is built in pieces: one house front took 3 ms on a fast machine and 15 on a phone, in one frame, at full
    -- speed. The builder now stops between two parts when its time in this frame is over (G.breath, called by G.part).
    local job
    local function work(till)
        G.capture,G.batch,G.solid=job.capture,job.batch,job.solid
        G.breathFor,G.breathTill=job.co,till
        local ok,why=coroutine.resume(job.co)
        G.breathFor=nil
        job.capture,job.batch,job.solid=G.capture,G.batch,G.solid
        G.capture,G.batch,G.solid=nil,nil,false
        if not ok then warn("[NYD] block:",why) end
        if not ok or coroutine.status(job.co)=="dead" then job=nil end
    end
    local function finish() while job do work(math.huge) end end
    function G.cityLeft() return #queue+#revisions+(job and 1 or 0) end -- R71: a scene waits until the place is built
    function G.pump()
        local t=os.clock()
        local time=#queue+#revisions>10 and .0026 or .0018
        local revised=false
        while os.clock()-t<time do
            if job then work(t+time) continue end
            -- At most ONE old model cleared/destroyed per presentation pump, even if it is tiny.
            -- A quality change between district scans invalidates the old revision plan.
            -- A running revision can take several frames. If normal nearby/look-ahead work
            -- appeared meanwhile, start at least one such cell before another revision, including
            -- retire-only cells. This avoids starving a moving player's freshly entered street.
            if not revised and (not freshNext or #queue==0) and #revisions>0 and revisionQ==(G.quality or 3) and
                revisionLevel==math.clamp(revisionQ+(G.density or 3)-3,1,revisionQ<3 and 2 or 4) and
                revisionSpray==(G.leafMesh~=nil) and revisionRange==(G.range or 3) then
                local old=table.remove(revisions)
                if old.m and needsRevision(old,revisionQ,revisionLevel,revisionSpray) then
                    drop(old,false) revised=true freshNext=true
                    if not old.revisionRetire then job={co=coroutine.create(function() raise(old) end),solid=false} end
                    continue
                end
            end
            local b=table.remove(queue)
            if b then
                if not b.m then freshNext=false job={co=coroutine.create(function() raise(b) end),solid=false} end
            else
                local old=table.remove(trash)
                if not old then return end
                local cell,model=old[1],old[2]
                if cell.retired==model then cell.retired=nil model:Destroy() end
            end
        end
    end
    return function(x,z,initial,ax,az)
        local q=G.quality or 3
        ax,az=ax or x,az or z

        waves(x,z,q) NY.kerb.tick()
        local shelf=q>=3 and not kit and replicated:FindFirstChild("MidtownKit")
        if shelf and not kit and #shelf:GetChildren()>=math.max(1,shelf:GetAttribute("Modules") or #kitNames) then kit=shelf end
        if q>=3 and not G.requested and G.prepareLeaves then
            if not NY.treeWait then NY.treeWait=os.clock() end
            if os.clock()-NY.treeWait>12 then G.prepareLeaves() end
        end
        if q>1 and abs(x-X+1380)<690 and abs(z-1850)<940 then
            broadway(q)
        end
        local phase=math.floor(os.clock())%24
        for i,row in ipairs(signals) do
            local stage=(phase+row.phase)%24
            local lit=stage<10 and 3 or stage<12 and 2 or 1
            if row.lit~=lit then
                row.lit=lit
                for j=1,3 do
                    row[j].Color=G.color(j==lit and ({0xFF5234,0xFFBC42,0x57DE99})[j] or charcoal)
                    row[j].Material=j==lit and glow or steel
                end
            end
        end
        local wet=G.wet==true
        local variant=wet and q>=2 and wetVariant or ""
        local state=wet and (q>=2 and ("wet:"..variant) or "wet-low") or "dry"
        if roads.wet~=state then
            updatePools(wet and q>=2)
            roads.wet=state
            for _,part in ipairs(roads) do
                -- Retain the native asphalt base even without PBR; no mirror-plastic road or
                -- changed physical material. The authored colour map is already dark asphalt.
                part.Material=M.Asphalt
                part.MaterialVariant=variant
                part.Reflectance=0 -- R176: dry roads do not shine
                part.Color=G.color(variant~="" and 0xFFFFFF or wet and 0x3B3D40 or asphalt)
            end
        end
        streetStats.wet=wet streetStats.variant=variant streetStats.road=roads[1]
        if G.night then G.night.update(x,z) end
        local level=math.clamp(q+(G.density or 3)-3,1,q<3 and 2 or 4)
        local range=({.55,.72,.95,1.19})[q]*(.25+.25*(G.range or 3))*(G.slim or 1)
        local candidates,newRevisions={},{}
        local spray=G.leafMesh~=nil
        -- An explicit new location/initial build still gets its full original synchronous setup.
        -- Complete any interrupted builder first so its result is evaluated in this scan.
        if initial then finish() end
        local stamp=os.clock()
        local moving=(ax-x)^2+(az-z)^2>64
        local eye=moving and G.eye and G.eye()
        local view=eye and eye.CFrame
        local refresh=initial and 80 or 3
        -- LOW/MEDIUM benefit from the narrower index; on HIGH/ULTRA the broad
        -- query/sort costs more than the original linear walk. Keep that path exact.
        local relevant=q<=2 and nearbyCells(x,z,ax,az,range) or cells
        for _,b in ipairs(relevant) do
            local dist=math.min((x-b.x)^2+(z-b.z)^2,(ax-b.x)^2+(az-b.z)^2)
            local radius=b.range*range
            local stale=b.m and needsRevision(b,q,level,spray)
            if stale and not initial then
                -- On a downgrade, shed out-of-range old detail first; never drop all near detail
                -- merely because its quality changed. Near in-view cells are lower priority while
                -- moving, but an overdue revision becomes urgent even if the player keeps driving.
                b.revisionAt=b.revisionAt or stamp
                b.revisionRetire=dist>=radius^2
                local close=(x-b.x)^2+(z-b.z)^2<180^2
                local ahead=view and (b.x-view.Position.X)*view.LookVector.X+(b.z-view.Position.Z)*view.LookVector.Z>0
                b.revisionPriority=b.revisionRetire and 3 or stamp-b.revisionAt>=2 and 2 or moving and close and ahead and 0 or 1
                b.revisionDistance=dist
                newRevisions[#newRevisions+1]=b
            else
                b.revisionAt=nil
                if b.m and kit and not b.kit and q>=3 and dist<radius^2 and refresh>0 and
                    (b.lots or b.range==870 or b.range==727 or b.range==980 or b.range==550 or b.range==625) then
                    drop(b,false)
                    refresh-=1
                end
                if stale and b.m then drop(b,false) end
                if dist<radius^2 and not b.m then
                    b.distance=dist candidates[#candidates+1]=b
                elseif b.m and dist>(radius+160)^2 then drop(b,not initial) end
            end
        end
        if initial then
            table.sort(candidates,function(a,b)return a.distance<b.distance end)
            for i=1,math.min(130,#candidates) do if not candidates[i].m then raise(candidates[i]) end end
            queue={} revisions={} freshNext=false
        else
            -- nearest last: the pump takes from the end
            -- R119: at speed the blocks ahead go first, what lies behind the car waits
            if moving then
                local dx,dz=ax-x,az-z
                for _,b in ipairs(candidates) do if (b.x-x)*dx+(b.z-z)*dz<0 then b.distance*=3 end end
            end
            table.sort(candidates,function(a,b)return a.distance>b.distance end)
            -- Retire distant cells first; then oldest urgent/ordinary cells, while keeping
            -- close visible scenery lowest priority. Equal-rank order is deterministic.
            table.sort(newRevisions,function(a,b)
                if a.revisionPriority~=b.revisionPriority then return a.revisionPriority<b.revisionPriority end
                if a.revisionAt~=b.revisionAt and a.revisionPriority==2 then return a.revisionAt>b.revisionAt end
                if a.revisionDistance~=b.revisionDistance then
                    if a.revisionPriority==3 then return a.revisionDistance<b.revisionDistance end
                    return a.revisionDistance>b.revisionDistance
                end
                return a.streamOrder>b.streamOrder
            end)
            queue=candidates revisions=newRevisions
            revisionQ,revisionLevel,revisionSpray,revisionRange=q,level,spray,G.range or 3
        end
        if q>=3 and G.effects then
            for part,cf in pairs(G.sway) do
                if not part.Parent then G.sway[part]=nil
                elseif (cf.Position.X-x)^2+(cf.Position.Z-z)^2<230^2 then
                    part.CFrame=cf*A(0,0,.026*sin(os.clock()*1.7+cf.Position.X*.12))
                end
            end
        end
        local lit=G.lightsOn==true
        if lit~=burning then burning=lit turn=1 end
        if turn then -- dusk or dawn: a few hundred parts a time
            local last=math.min(#strips,turn+(initial and 1e6 or 500))
            for i=turn,last do local e=strips[i] if e[1].Parent then e[1].Material=burning and glow or M.SmoothPlastic e[1].Color=burning and e[2] or e[3] end end
            turn=last<#strips and last+1 or nil
        elseif #strips>0 then -- forget what has been taken down
            for _=1,60 do
                NY.sweep=(NY.sweep or 0)%#strips+1
                if not strips[NY.sweep][1].Parent then strips[NY.sweep]=strips[#strips] strips[#strips]=nil end
                if #strips==0 then break end
            end
        end
        local boards=G.boards
        for _=1,math.min(#boards,40) do
            NY.board=(NY.board or 0)%#boards+1
            local b=boards[NY.board]
            if not b.g.Parent then boards[NY.board]=boards[#boards] boards[#boards]=nil if #boards==0 then break end
            else
                local p=b.p.CFrame.Position
                local d=(p.X-x)^2+(p.Z-z)^2
                local far=b.isFar and d>120^2 or d>150^2
                if far~=(b.isFar or false) then b.isFar=far b.g.CanvasSize=far and (b.far or b.near*.32) or b.near end
            end
        end
        local enabled=lit and G.effects~=false
        local streetCap=enabled and ({2,4,6,9})[q] or 0
        local haloCap=enabled and ({2,4,8,12})[q] or 0
        local reach=(G.mode==8 and 190 or 140)^2
        local chosen,visible=nearest(heads,haloCap,reach,x,z)
        local active,shadows=illuminate(chosen,streetCap,q)
        -- Other local lights (shops, hotel signs etc.) share the old quality-dependent budget,
        -- rather than adding all street lights on top of it. LOW gets just two non-shadow lamps.
        local pointCap=enabled and math.max(0,(q-1)*(G.mode==8 and 9 or 5)-streetCap) or 0
        local points,pointSet=nearest(lights,pointCap,(G.mode==8 and 170 or 130)^2,x,z)
        for _,item in ipairs(lights) do
            local show=pointSet[item]==true
            if item[1].Enabled~=show then item[1].Enabled=show end
        end
        local weather=G.light
        local haze=q>=3 and weather~=nil and math.max(weather.rain or 0,weather.mist or 0)>.35
        for _,item in ipairs(heads) do
            local show=visible[item]==true
            if show or item[3] then cone(item,show,haze==true) end
        end
        streetStats.street=active streetStats.shadows=shadows streetStats.points=#points
        streetStats.halos=#chosen streetStats.shafts=haze and #chosen or 0 streetStats.pool=#streetPool
    end
end
return NY
