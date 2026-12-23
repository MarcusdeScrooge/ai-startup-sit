-- Indexed Blender surfaces, already transformed to chassis coordinates by exporter.
local V,C,A=Vector3.new,CFrame.new,CFrame.Angles
local M=Enum.Material
local cache={}
local function tables(level,prefix)
    local keyName=prefix..level
    if cache[keyName] then return cache[keyName] end
    local groups={}
    for k=0,2 do
        for _,raw in ipairs(require(script.Parent[prefix..level..k])) do
            local name,material,coords,indices=raw[1],raw[2],raw[3],raw[4]
            local key=name
            if name=="MirrorStay" then key=coords[1]<0 and "PortMirror" or "StarboardMirror" end
            if name=="Daylight" or name=="LampMask" then key=coords[1]<0 and "HeadlampL" or "HeadlampR" end
            if name=="Fin" or name=="Pipe" then key="Diffuser" end
            if name=="WingStand" then key="Wing" end
            if name=="PlateSeat" or name=="Bridge" then key="RearApron" end
            if name=="ReflectorL" then key="HeadlampL" elseif name=="ReflectorR" then key="HeadlampR" end
            if name=="Grille" then key="Splitter" elseif name=="GrateL" then key="NoseL" elseif name=="GrateR" then key="NoseR" end
            if key=="Splitter" then key="NoseCore" end
            if key=="FrontApron" then key=coords[1]<0 and "NoseL" or "NoseR" end
            local id=key.."_"..material
            local g=groups[id] or {key=key,mat=material,base={},faces={},fold={},id=id}
            groups[id]=g
            local offset=#g.base
            for i=1,#coords,3 do g.base[#g.base+1]=V(coords[i],coords[i+1],coords[i+2]) end
            if raw[5] then
                for i=1,#coords,3 do g.fold[offset+(i+2)/3]=V(raw[5][i],raw[5][i+1],raw[5][i+2]) end
            end
            -- Only replace small trim on the temporary / no-mesh skin.
            -- Preserve original vertices, faces and folds for all editable surfaces.
            if level==1 then
                local projector=(name=="HeadlampL" or name=="HeadlampR") and prefix=="Orbit"
                local thin=(name=="Bridge" or name=="Grille" or name=="GrateL" or name=="GrateR" or name=="Fin" or name=="WingStand" or name=="ReflectorL" or name=="ReflectorR")
                local led=(name=="TailL" or name=="TailR") and prefix=="Cage"
                if name=="Pipe" or projector or ((thin or led) and #coords==24) then
                    g.trim=g.trim or {}
                    g.skip=g.skip or {}
                    table.insert(g.trim,{first=offset+1,last=#g.base,kind=name=="Pipe" and "pipe" or projector and "lens" or "blade"})
                    for j=1,#indices,3 do g.skip[#g.faces+j]=true end
                end
            end
            for i=1,#indices do g.faces[#g.faces+1]=indices[i]+offset end
        end
    end
    cache[keyName]=groups
    return groups
end
-- Tileable coated metal and twill weave, shared across all vehicle skins.
local tiles={}
local function grain(weave,x,y)
    local checker=(math.floor(x/4)+math.floor(y/4))%2
    local thread=checker==0 and x%4 or y%4
    local speckle=(x*71+y*137+x*y*9)%23
    local grey=weave and (117+thread*26+checker*21) or (244+speckle%12)
    local rough=weave and 86+thread*9 or 47+speckle
    local metal=weave and 34 or 152+speckle
    local tilt=weave and (thread*7-11) or (speckle%5-2)
    return grey,rough,metal,128+(checker==0 and tilt or 0),128+(checker==1 and tilt or 0)
end
local function material(service,weave)
    local key=weave and 2 or 1
    if tiles[key]~=nil then return tiles[key] end
    tiles[key]=false
    local images={}
    local ok,result=pcall(function()
        local maps={}
        local size=Vector2.new(64,64)
        for k,name in ipairs({"ColorMap","RoughnessMap","MetalnessMap","NormalMap"}) do
            local img=assert(service:CreateEditableImage({Size=size}))
            images[k]=img
            local bytes=buffer.create(16384)
            for i=0,4095 do
                local c,r,m,nx,ny=grain(weave,i%64,math.floor(i/64))
                local a=k==1 and c or k==2 and r or k==3 and m or nx
                buffer.writeu8(bytes,4*i,a)
                buffer.writeu8(bytes,4*i+1,k==4 and ny or a)
                buffer.writeu8(bytes,4*i+2,k==4 and 254 or a)
                buffer.writeu8(bytes,4*i+3,255)
            end
            img:WritePixelsBuffer(Vector2.new(0,0),size,bytes)
            maps[name]=Content.fromObject(img)
        end
        return service:CreateSurfaceAppearanceAsync(maps)
    end)
    if ok and result then
        tiles[key]={surface=result,images=images}
    else
        for _,img in ipairs(images) do img:Destroy() end
    end
    return tiles[key]
end
local retryAt=0
return function(G,rig,s,color,assembly)
    local body=rig.body
    local prefix=({VETRA="Cage",ORBIT="Orbit",LYNX="Lynx",NORD="Nord"})[s.name] or ({VETRA="Cage",ORBIT="Orbit",LYNX="Lynx",NORD="Nord"})[s.like or ""]
    local skin={alive=true,fields={},broken={},inside=false}
    local palette={Paint=color,Glass=0x111823,Lens=0x360916,Basalt=0x11141A,Diode=0xEE1126,Xenon=0xE9F6FF,Inox=0xB7BAC3}
    local function props(g)
        local m=g.mat
        return palette[m],(m=="Diode" or m=="Xenon") and M.Neon or (m=="Inox" or m=="Paint") and M.Metal or M.SmoothPlastic,
            m=="Glass" and .18 or nil,m=="Paint" and .116 or m=="Glass" and .31 or m=="Inox" and .28 or .036
    end
    for _,q in ipairs({-1,1}) do
        assembly(q<0 and "HeadlampL" or "HeadlampR",V(2.4*q,2,-8),.79,q<0 and 1 or 2)
        assembly(q<0 and "TailL" or "TailR",V(2.32*q,2.4,8),.46,q<0 and 5 or 6)
        assembly(q<0 and "PortMirror" or "StarboardMirror",V(4*q,3.2,-2.13),.32,q<0 and 3 or 4)
    end
    assembly("Hood",V(0,2.38,-5.7),.97,7)
    assembly("Deck",V(0,3,5.3),.97,8)
    for _,q in ipairs({-1,1}) do
        local suffix=q<0 and "L" or "R"
        assembly("Front"..suffix,V(q*3,2,-4.7),.98,q<0 and 1 or 2)
        assembly("Rear"..suffix,V(q*3,2,4.7),.98,q<0 and 5 or 6)
        assembly("Door"..suffix,V(q*3,1.8,0),.97,q<0 and 3 or 4)
    end
    assembly("NoseL",V(-2.31,1.2,-7.93),.745,1)
    assembly("NoseR",V(2.31,1.2,-7.93),.955,2)
    assembly("NoseCore",V(0,1.2,-8.13),.66,7)
    assembly("Wing",V(0,3.36,7.63),.4,8)
    assembly("RearApron",V(0,2.1,8),.51,8)
    assembly("Diffuser",V(0,.87,8),.42,8)
    assembly()
    local function trim(f,points,frame,col,mat,r)
        f.trim=f.trim or {}
        for index,t in ipairs(f.g.trim) do
            local p=points[t.first]
            local x0,x1,y0,y1,z0,z1=p.X,p.X,p.Y,p.Y,p.Z,p.Z
            for j=t.first+1,t.last do
                local a=points[j]
                x0,x1=math.min(x0,a.X),math.max(x1,a.X)
                y0,y1=math.min(y0,a.Y),math.max(y1,a.Y)
                z0,z1=math.min(z0,a.Z),math.max(z1,a.Z)
            end
            local center=V(x0+x1,y0+y1,z0+z1)*.5
            local dia=math.max(x1-x0,y1-y0)
            local function fit(i,cf,size,tint,shape)
                local key=index*2+i
                local obj=f.trim[key]
                if obj then obj.CFrame=frame*cf obj.Size=size
                else f.trim[key]=G.part(f.group,frame*cf,size,tint,mat,shape,nil,r) end
            end
            if t.kind=="pipe" then
                fit(0,C(center)*A(0,math.pi/2,0),V(z1-z0,dia,dia),col,Enum.PartType.Cylinder)
                fit(1,C(center.X,center.Y,z1+.004)*A(0,math.pi/2,0),V(.019,dia*.81,dia*.81),0x090B0F,Enum.PartType.Cylinder)
            elseif t.kind=="lens" then
                local d=f.g.mat=="Xenon" and -.048 or f.g.mat=="Inox" and -.023 or 0
                fit(0,C(center.X,center.Y,z0+d)*A(0,math.pi/2,0),V(.046,dia,dia),col,Enum.PartType.Cylinder)
            else
                local b,c,d=points[t.first+1],points[t.first+2],points[t.first+3]
                local u=(b-p+c-d)*.5
                local v=(d-p+c-b)*.5
                local long,short=u,v
                if v.Magnitude>u.Magnitude then long,short=v,u end
                local angle=math.atan2(long.Y,long.X)
                local width=math.abs(short.Y*math.cos(angle)-short.X*math.sin(angle))
                fit(0,C(center)*A(0,0,angle),V(math.max(.012,long.Magnitude),math.max(.012,width),math.max(.012,z1-z0)),col)
            end
        end
    end
    local function update(f,v,D)
        local g=f.g
        local frame=body.PrimaryPart.CFrame
        local moved=0
        local points={}
        for i,p in ipairs(g.base) do
            local z=p
            if v then
                local x,y,w=p.X,p.Y,p.Z
                local k=g.key
                local lr=x<0 and 1 or 2
                local d=v.damage
                local blend=math.clamp(.5+x*.185,0,1)
                local endZone=w<0 and 1 or 5
                local energy=d[endZone]*(1-blend)+d[endZone+1]*blend
                local extreme=(v.peaks and v.peaks[endZone+lr-1] or 0)>180
                if k=="Canopy" and (v.tumble or v.roofDamage) then
                    local side=v.hit and v.hit.x or 0
                    z=p+V(-.14*side,-.66*math.exp(-((x-side*1.6)^2+w*w)*.32),.08)
                elseif k:sub(1,8)=="Headlamp" or k=="TailL" or k=="TailR" then
                    local left=k:sub(-1)=="L"
                    local force=d[(w<0 and 1 or 5)+(left and 0 or 1)]
                    z=p+V((left and 1 or -1)*.063,-.16,w<0 and .37 or -.28)*force
                elseif k:sub(1,4)=="Nose" then
                    local a=k=="NoseCore" and energy or d[lr]
                    local t=math.clamp(a*(.43+.64*a),0,1)*.94
                    z=p+V((x>0 and 1 or -1)*.064*math.sin(y*3),-.34+.25*math.sin(3*x),.44+.13*math.cos(3*x))*t
                    if k~="NoseCore" then
                        local span=math.clamp((3.46-math.abs(x))/2.1,0,1)
                        local ripple=math.sin(x*4.36+y*1.73)
                        z=z+V(.14*ripple,(y-1.42)*-.51+.23*ripple+.13*span,(2.3-y)*.32+.94*span+.12*ripple)*t*t
                    end
                elseif g.fold[i] then
                    local a=energy
                    if k=="Hood" and v.center then
                        a=math.max(a,v.center*math.exp(-.37*x*x))
                    end
                    if k:sub(1,4)=="Door" then a=d[lr+2]*.74
                    elseif k:sub(1,4)=="Nose" and k~="NoseCore" then a=d[lr]
                    elseif k=="Cowl" then a=0 end
                    local t=math.clamp(a*(.43+.64*a),0,1)*(extreme and 1.07 or .94)
                    z=p+g.fold[i]*t
                    if k:sub(1,4)=="Door" and v.peaks and v.peaks[lr+2]>180 then
                        local hinge=math.clamp((w+2.56)/5,0,1)
                        z=z+V((lr==1 and -1 or 1)*hinge*.56,-hinge*.32,.085*hinge)
                    end
                    if k=="Hood" then
                        local lead=math.clamp((-w-4)/3.54,0,1)
                        local fan=math.sin((w+4.18)*5.97+.39*math.sin(x*2.7))
                        local band=math.sin(lead*math.pi)
                        z=z+V(.036*x*band,band*(.26*fan+.16*math.cos(x*3.1))+(extreme and .29 or 0)*lead,.31*band*fan)*t
                    end
                elseif k=="Liner" then z=p+V(0,-.09,.12)*energy
                elseif k=="Intake" or k=="DoorKnife" or k=="Sill" then
                    local a=d[lr+2]*math.clamp(1-(w/3.14)^2,0,1)
                    z=p+V((lr==1 and 1 or -1)*.74,.023,.08)*a
                elseif g.mat~="Glass" then
                    z=p:Lerp(V(D.shape(v,x,y,w)),.23)
                end
            end
            if v and v.frame and g.mat=="Paint" then
                local delta=D.offset(v.frame,p)
                z=z+delta*.22
                if v.notches and p.Z< -4 and p.Y<3.8 then
                    local push=0
                    for slot,depth in pairs(v.notches) do
                        local dx=p.X-slot
                        push=math.max(push,depth*math.exp(-dx*dx*.84))
                    end
                    local nose=math.clamp((-p.Z-4)/3.45,0,1)
                    z=z+V(0,.24*math.sin((p.Z+4)*3.4),.81)*nose*push
                end
                local step=z-p
                if step.Magnitude>2.42 then z=p+step.Unit*2.42 end
            end
            if (p-z).Magnitude>.005 then moved=moved+1 end
            points[i]=z
        end
        -- Limit strain at narrow folds, independent of model detail.
        if v and g.mat=="Paint" then
            local function limit(a,b)
                local d=points[b]-points[a]
                local maxLen=(g.base[b]-g.base[a]).Magnitude*1.29+.004
                if d.Magnitude>maxLen then
                    local correction=d.Unit*((d.Magnitude-maxLen)*.5)
                    points[a]=points[a]+correction points[b]=points[b]-correction
                end
            end
            for pass=1,5 do
                for j=1,#g.faces,3 do
                    local a,b,c=g.faces[j],g.faces[j+1],g.faces[j+2]
                    limit(a,b) limit(b,c) limit(c,a)
                end
                -- Project back onto each vertex travel sphere after neighbour corrections.
                for i,z in ipairs(points) do
                    local step=z-g.base[i]
                    if step.Magnitude>2.42 then points[i]=g.base[i]+step.Unit*2.42 end
                end
            end
        end
        if f.mesh then
            for i,z in ipairs(points) do f.mesh:SetPosition(f.ids[i],z-f.center) end
        end
        if not f.mesh then
            local col,mat,alpha,r=props(g)
            if g.trim then trim(f,points,frame,col,mat,r) end
            for i=1,#g.faces,3 do
                if not (g.skip and g.skip[i]) then
                local pair=f.pairs[i] or {}
                f.pairs[i]=pair
                G.tri(f.group,points[g.faces[i]],points[g.faces[i+1]],points[g.faces[i+2]],col,mat,alpha,r,.014,pair,frame)
                end
            end
        end
        return moved
    end
    local function brakes()
        rig.brakes={}
        for _,f in pairs(skin.fields) do
            if f.g.mat=="Diode" then
                for _,p in ipairs(f.group:GetChildren()) do table.insert(rig.brakes,p) end
            end
        end
        rig.braking=nil
    end
    for id,g in pairs(tables(1,prefix)) do
        local owner=rig.parts[g.key] and rig.parts[g.key].model or body
        local f={group=G.group(owner,s.series.."_"..id),g=g,pairs={},window=tonumber(g.key:match("Window(%d)"))}
        skin.fields[id]=f
        update(f)
    end
    brakes()
    function skin:camera(inside)
        self.inside=inside
        for _,f in pairs(self.fields) do
            if f.g.mat=="Glass" and not f.lost then
                for _,part in ipairs(f.group:GetChildren()) do part.LocalTransparencyModifier=inside and 1 or 0 end
            end
        end
    end
    function skin:apply(v,D)
        self.struck=true
        if self.status=="ЗАГРУЗКА" then self.status="ПРЕРВАНО ДТП" end
        local moved=0
        local cracks={v.front,v.damage[3],v.damage[4],v.rear}
        for _,f in pairs(self.fields) do
            if not f.lost and not rig.shed[f.g.key] then
                if f.window and cracks[f.window]>(f.window==1 and .71 or .52) then
                    self.broken[f.window]=true f.lost=true f.group:Destroy()
                else moved=moved+update(f,v,D) end
            end
        end
        local hit=v.hit
        if hit and (self.marks or 0)<6 then
            local q=hit.x<0 and -1 or 1
            local frame=body.PrimaryPart.CFrame
            self.marks=(self.marks or 0)+1
            if hit.side then
                for n=1,3 do
                    local prev
                    for j=-9,9 do
                        local z=j*.219
                        local a=v.damage[q<0 and 3 or 4]
                        local x=3.506-.214*math.exp(-((z-1.42)/1.21)^2)-.49*a*a*(1-(z/3.14)^2)
                        local p=frame*V(q*x,1.45+n*.128+j*.009+.018*math.sin(j),z)
                        if prev then G.line(body,prev,p,.026,n==1 and 0x9E988A or 0x432D23) end
                        prev=p
                    end
                end
            elseif v.front<.28 and hit.f>.5 then
                for j=1,3 do
                    local x=math.clamp(hit.x*2.7,-2.3,2.3)
                    G.line(body,frame*V(x-.36,1.26+j*.046,-8.419),frame*V(x+.33,1.19+j*.046,-8.415),.018,0x765244)
                end
            elseif v.front>.285 and not self.broken[1] and not self.split then
                self.split=true
                for i=1,6 do
                    local a=i*1.047
                    local t=math.sin(a)*.39
                    G.line(body,frame*V(q*1.13,3.66,-2.14),frame*V(q*1.13+math.cos(a)*.48,3.66+.48*t,-2.14+t),.017,0xB2BFC2)
                end
            end
        end
        return moved
    end
    function skin:release()
        self.alive=false
        for _,f in pairs(self.fields) do if f.mesh then f.mesh:Destroy() end end
    end
    function skin:polish()
        local requested=G.quality
        self.lod=requested<=2 and 1 or 0
        self.status="ЗАГРУЗКА"
        self.model=s.series.." / "..prefix
        self.hi=0 self.failures=0
        self.pbr=0
        self.total=0 self.loaded=0
        for _ in pairs(self.fields) do self.total=self.total+1 end
        local function fullPanels()
            if requested<3 or not self.alive or self.struck then return end
            local data=tables(0,prefix)
            for id,f in pairs(self.fields) do
                if not self.alive or self.struck then return end
                local g=data[id]
                if not f.mesh and g and (g.mat=="Paint" or g.mat=="Glass") and #g.faces>#f.g.faces then
                    local old=f.group
                    f.group=G.group(old.Parent,old.Name)
                    f.g,f.pairs,f.trim=g,{},nil
                    self.hi=self.hi+1
                    update(f)
                    old:Destroy()
                    task.wait()
                end
            end
            if self.alive then self:camera(self.inside) end
        end
        if os.clock()<retryAt then self.status="РЕЗЕРВ" task.spawn(fullPanels) return end
        task.spawn(function()
            local order={}
            for id in pairs(self.fields) do table.insert(order,id) end
            local function priority(id)
                local m=self.fields[id].g.mat
                if id=="Hood_Paint" then return 0 end
                return m=="Paint" and 1 or m=="Glass" and 2 or 3
            end
            table.sort(order,function(a,b)
                local x,y=priority(a),priority(b)
                return x<y or x==y and a<b
            end)
            local data=tables(self.lod,prefix)
            for _,id in ipairs(order) do
                if not self.alive or self.struck then return end
                local f,g=self.fields[id],data[id]
                local mesh,part
                local ok,err=pcall(function()
                    local service=game:GetService("AssetService")
                    mesh=assert(service:CreateEditableMesh(),"EditableMesh budget")
                    local lo,hi=V(20,20,20),V(-20,-20,-20)
                    for _,p in ipairs(g.base) do
                        lo=V(math.min(lo.X,p.X),math.min(lo.Y,p.Y),math.min(lo.Z,p.Z))
                        hi=V(math.max(hi.X,p.X),math.max(hi.Y,p.Y),math.max(hi.Z,p.Z))
                    end
                    local center=(lo+hi)*.5
                    local ids,normals={},{}
                    for i,p in ipairs(g.base) do ids[i]=mesh:AddVertex(p-center) normals[i]=mesh:AddNormal() end
                    local coat=requested>=3 and (g.mat=="Paint" or g.mat=="Basalt") and material(service,g.mat=="Basalt")
                    local uv={}
                    if coat then
                        for i,p in ipairs(g.base) do
                            uv[i]=mesh:AddUV(Vector2.new((p.X+.53*p.Y)*.84,(p.Z-.49*p.Y)*.84))
                        end
                    end
                    local sheet=not g.fold[1]
                    for i=1,#g.faces,3 do
                        local a,b,c=g.faces[i],g.faces[i+1],g.faces[i+2]
                        local face=mesh:AddTriangle(ids[a],ids[b],ids[c])
                        mesh:SetFaceNormals(face,{normals[a],normals[b],normals[c]})
                        if coat then mesh:SetFaceUVs(face,{uv[a],uv[b],uv[c]}) end
                        if sheet then mesh:AddTriangle(ids[c],ids[b],ids[a]) end
                    end
                    part=service:CreateMeshPartAsync(Content.fromObject(mesh))
                    if not self.alive or self.struck then part:Destroy() mesh:Destroy() return end
                    part.Name="Blender_"..id
                    pcall(function() part.DoubleSided=true end)
                    part.Anchored=true part.CanCollide=false part.CanTouch=false part.CanQuery=false
                    local col,mat,alpha,r=props(g)
                    part.Material=mat part.Color=G.color(col) part.Transparency=alpha or 0 part.Reflectance=r
                    if coat then
                        pcall(function()
                            local sa=coat.surface:Clone()
                            sa.Color=G.color(col)
                            sa.Parent=part
                            part.Color=G.color(0xFFFFFF)
                            part.Reflectance=0
                            self.pbr=self.pbr+1
                        end)
                    end
                    part.CFrame=body.PrimaryPart.CFrame*C(center)
                    if g.mat=="Glass" and self.inside then part.LocalTransparencyModifier=1 end
                    local old={} for _,p in ipairs(f.group:GetChildren()) do old[#old+1]=p end
                    part.Parent=f.group
                    self.loaded=self.loaded+1
                    if self.lod==0 then self.hi=self.hi+1 end
                    f.mesh,f.g,f.center,f.ids,f.pairs,f.trim=mesh,g,center,ids,nil,nil
                    for _,p in ipairs(old) do p:Destroy() end
                    if g.mat=="Diode" then brakes() end
                end)
                if not ok then
                    if part then part:Destroy() end
                    if mesh then mesh:Destroy() end
                    self.status=self.loaded>0 and "СМЕШАННЫЙ" or "РЕЗЕРВ"
                    warn(s.series.." uses indexed fallback",id,err)
                    self.failures=self.failures+1
                    -- A malformed or failed trim group must not cancel the rest of the car.
                    if not mesh or self.failures>=3 then
                        if not mesh then retryAt=os.clock()+30 end
                        fullPanels()
                        return
                    end
                end
            end
            if self.loaded==self.total then self.status="MESH" else fullPanels() end
            if G.prepareLeaves then G.prepareLeaves() end
        end)
    end
    return skin
end
