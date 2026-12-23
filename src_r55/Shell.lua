-- Indexed body surfaces. Both renderers use the same material coordinates
-- and the same permanent displacement field. No external model dependency.
local Shell={}
local V,C=Vector3.new,CFrame.new
local abs,min,max,sqrt,cos,pi=math.abs,math.min,math.max,math.sqrt,math.cos,math.pi
local smooth=Enum.Material.SmoothPlastic
local function mix(a,b,u) return a+(b-a)*u end
local function slope(a,b)
    if a*b<=0 then return 0 end
    return 2*a*b/(a+b)
end
-- Monotone cubic loft: no overshoot at the wheel arches.
function Shell.section(path,z)
    for i=2,#path do
        local a,b=path[i-1],path[i]
        if z<=b[1] then
            local l,r=path[i-2],path[i+1]
            local h=b[1]-a[1]
            local t=math.clamp((z-a[1])/h,0,1)
            local function f(k)
                local m=(b[k]-a[k])/h
                local dl=l and slope((a[k]-l[k])/(a[1]-l[1]),m) or m
                local dr=r and slope(m,(r[k]-b[k])/(r[1]-b[1])) or m
                local tt=t*t
                return mix(a[k],b[k],tt*(3-2*t))+h*t*(1-t)*(dl*(1-t)-dr*t)
            end
            return f(2),f(3),a[4] and f(4) or nil
        end
    end
    local last=path[#path]
    return last[2],last[3],last[4]
end

local function indexed(G,owner,name,paint,reflect,alpha)
    local f={points={},faces={},keys={},base={},normals={},paint=paint,alpha=alpha,reflect=reflect}
    f.group=G.group(owner,name)
    function f:id(p)
        local key=string.format("%.4f/%.4f/%.4f",p.X+.00001,p.Y+.00001,p.Z+.00001)
        local index=self.keys[key]
        if not index then
            index=#self.base+1
            self.base[index]=p
            self.keys[key]=index
            self.normals[index]=V()
        end
        return index
    end
    function f:add(a,b,c,out)
        local n=(b-a):Cross(c-a)
        if n.Magnitude<.00002 then return end
        if n:Dot(out)<0 then b,c=c,b n=-n end
        local i,j,k=self:id(a),self:id(b),self:id(c)
        local normal=n.Unit
        self.normals[i]=self.normals[i]+normal
        self.normals[j]=self.normals[j]+normal
        self.normals[k]=self.normals[k]+normal
        table.insert(self.faces,{i,j,k,pair={}})
    end
    function f:quad(a,b,c,d,out)
        self:add(a,b,c,out)
        self:add(c,d,a,out)
    end
    function f:update(frame,v,D)
        local moved=0
        if self.mesh then
            for i,p in ipairs(self.hi) do
                local q=v and V(D.shape(v,p.X,p.Y,p.Z)) or p
                self.mesh:SetPosition(self.vert[i],q-self.center)
                if (q-p).Magnitude>.01 then moved=moved+1 end
            end
        else
            local dirty={}
            for i,p in ipairs(self.base) do
                local q=v and V(D.shape(v,p.X,p.Y,p.Z)) or p
                if not self.points[i] or (self.points[i]-q).Magnitude>.0003 then
                    self.points[i]=q
                    dirty[i]=true
                    moved=moved+1
                end
            end
            for _,t in ipairs(self.faces) do
                if dirty[t[1]] or dirty[t[2]] or dirty[t[3]] then
                    G.tri(self.group,self.points[t[1]],self.points[t[2]],self.points[t[3]],self.paint,smooth,
                        self.alpha,self.reflect,.013,t.pair,frame)
                end
            end
        end
        return moved
    end
    return f
end

-- Extra smooth path where the experience allows EditableMesh. Split each
-- edge at a cubic midpoint using the endpoint tangent planes.
local function smoothBody(surface,assets,owner,alive)
    local mesh=assets:CreateEditableMesh()
    if not mesh then return false end
    local points,indices,normalIds,done,mid={},{},{},{},{}
    local function add(p)
        local i=#points+1
        points[i]=p
        return i
    end
    local lo,hi=V(99,99,99),V(-99,-99,-99)
    for _,p in ipairs(surface.base) do
        add(p)
        lo=V(min(lo.X,p.X),min(lo.Y,p.Y),min(lo.Z,p.Z))
        hi=V(max(hi.X,p.X),max(hi.Y,p.Y),max(hi.Z,p.Z))
    end
    local center=(lo+hi)*.5
    local function midpoint(a,b)
        local key=min(a,b)*100000+max(a,b)
        if mid[key] then return mid[key] end
        local A,B=points[a],points[b]
        local n,m=surface.normals[a],surface.normals[b]
        local p=(A+B)*.5
        if n.Magnitude>.01 and m.Magnitude>.01 then
            n,m=n.Unit,m.Unit
            local k=B-A
            if n:Dot(m)>.4 then p=p+(m*k:Dot(m)-n*k:Dot(n))*.108 end
        end
        mid[key]=add(p)
        return mid[key]
    end
    for _,t in ipairs(surface.faces) do
        local a,b,c=t[1],t[2],t[3]
        local d,e,f=midpoint(a,b),midpoint(b,c),midpoint(c,a)
        table.insert(done,{a,d,f}) table.insert(done,{d,b,e})
        table.insert(done,{f,e,c}) table.insert(done,{d,e,f})
    end
    for i,p in ipairs(points) do
        indices[i]=mesh:AddVertex(p-center)
        normalIds[i]=mesh:AddNormal()
    end
    for _,tri in ipairs(done) do
        local a,b,c=tri[1],tri[2],tri[3]
        local face=mesh:AddTriangle(indices[a],indices[b],indices[c])
        mesh:SetFaceNormals(face,{normalIds[a],normalIds[b],normalIds[c]})
    end
    local part=assets:CreateMeshPartAsync(Content.fromObject(mesh))
    if not alive() then part:Destroy() mesh:Destroy() return false end
    part.Name="Coachwork"
    part.Anchored=true
    part.CanCollide=false
    part.CanTouch=false
    part.CanQuery=false
    part.Color=surface.paint
    part.Reflectance=surface.reflect
    part.Material=smooth
    part.CFrame=owner.PrimaryPart.CFrame*C(center)
    part.Parent=owner
    surface.mesh,surface.vert,surface.hi,surface.center=mesh,indices,points,center
    surface.group:Destroy()
    surface.faces={} surface.keys={} surface.points={}
    return true
end

function Shell.build(G,rig,s,color)
    local owner=rig.body
    local coat=indexed(G,owner,"Enamel",color,.125)
    local canopy=indexed(G,owner,"Canopy",color,.14)
    local glass={}
    for i=1,4 do glass[i]=indexed(G,owner,"Window"..i,0x102032,.32,.21) end
    local patches={coat,canopy,glass[1],glass[2],glass[3],glass[4]}
    local dark,bright=0x0B131C,0x8E9BA6
    local nord=s.name=="NORD"
    local function line(a,b,w,c,h)
        return G.line(owner,a,b,w,c,nil,h)
    end
    local function hull(z)return Shell.section(s.hull,z) end
    local first,last=s.hull[1][1],s.hull[#s.hull][1]
    local rad=s.rad+(nord and .238 or .141)
    local function top(z,q)
        local w,h,b=hull(z)
        local shoulder=b+.067
        local arch=math.clamp(1-abs(abs(z)-s.axle)/(rad+.43),0,1)
        local offset=arch*.058
        return {V(0,h+.067,z),V(q*w*.476,.79*h+.21*b+.034,z),
            V(q*w*.759,.31*h+.69*b+.035+offset,z),V(q*w*.884,shoulder+offset,z),
            V(q*w*.959,shoulder-.071+offset,z),V(q*w,b-.17+offset,z)}
    end
    local stations={}
    local function append(z) stations[#stations+1]=z end
    local function span(a,b,n)
        for i=0,n-1 do append(mix(a,b,i/n)) end
    end
    local economy=(G.quality or 3)<=2
    local arcs=economy and 7 or 11
    span(first,-s.axle-rad-.079,economy and 2 or 4)
    for _,axle in ipairs({-s.axle,s.axle}) do
        append(axle-rad-.079)
        for i=0,arcs do append(axle-rad*cos(pi*i/arcs)) end
        if axle<0 then span(axle+rad+.079,s.axle-rad-.079,economy and 4 or 6)
        else span(axle+rad+.079,last,economy and 2 or 4) end
    end
    append(last)
    local function hem(z,q)
        local w,_,b=hull(z)
        local dist=abs(abs(z)-s.axle)
        local y=s.belly
        local inside=dist<=rad+.0001
        if inside then y=s.rad+sqrt(max(0,rad*rad-dist*dist)) end
        local arch=dist<=rad+.081
        local flared=w+(arch and .089 or -.189)
        local bottom=V(q*flared,y,z)
        local mid=V(q*(arch and (w+.069) or (w-.016+.066*cos(z*.98))),mix(y,b-.17,.47),z)
        return mid,bottom,arch
    end
    local function strip(a,b,n)
        for i=2,#a do coat:quad(a[i-1],a[i],b[i],b[i-1],n) end
    end
    for _,q in ipairs({-1,1}) do
        local prior,before,lip,pastArch
        local side=V(q,0,0)
        for _,z in ipairs(stations) do
            local row=top(z,q)
            local a,b,arch=hem(z,q)
            if prior then
                strip(prior,row,V(q*.71,1,0))
                coat:quad(prior[6],row[6],a,before,side)
                coat:quad(before,a,b,lip,side)
                if arch and pastArch then
                    line(lip+side*.027,b+side*.027,nord and .213 or .073,nord and dark or color)
                    local inset=V(q*.412,.013,0)
                    G.quad(owner,lip,b,b-inset,lip-inset,dark,smooth)
                else
                    line(lip,b,.151,dark,.124)
                end
            end
            prior,before,lip,pastArch=row,a,b,arch
        end
        -- Wrap the nose and stern into the bumper corners rather than a flat end plate.
        for _,z in ipairs({first,last}) do
            local forward=z<0
            local normal=V(0,0,forward and -1 or 1)
            local a=top(z,q)
            local w,h,b=hull(z)
            local B,H={},{}
            for i,p in ipairs(a) do
                local r=abs(p.X)/w
                local depth= (forward and .034 or .032)*(1-r*r)
                local station=z+normal.Z*depth
                B[i]=V(p.X*(1-.055*r*r),s.belly+.055,station-normal.Z*.09)
                H[i]=V(p.X*(1-.021*r*r),mix(s.belly,p.Y,.61),station)
            end
            strip(a,H,normal)
            strip(H,B,normal)
        end
        -- Glass wraps over a bowed windshield, with a separate dark ceramic surround.
        local old,prev,base
        for index=1,#s.roof-1 do
            local left,right=s.roof[index],s.roof[index+1]
            local n=index==4 and 3 or 2
            for j=(index==1 and 0 or 1),n do
                local z=mix(left[1],right[1],j/n)
                local h,w=Shell.section(s.roof,z)
                local x,_,b=hull(z)
                local height=max(h,b+.025)
                local a=V(q*w,height,z)
                local c=V(q*x*.916,b+.018,z)
                local bow=(index<3 and -1 or index>5 and 1 or 0)*.166
                local mid=V(0,height+.163,z+bow)
                local quarter=V(q*w*.665,height+.111,z+bow*.54)
                if index==1 and j==0 or index==#s.roof-1 and j==n then
                    local _,crown=hull(z+bow)
                    mid=V(0,crown+.069,z+bow)
                    quarter=V(q*w*.665,crown*.80+b*.20+.052,z+bow*.54)
                    a=V(q*w,b+.046,z)
                    line(mid,quarter,.061,dark)
                    line(quarter,a,.061,dark)
                end
                local upper={mid,quarter,a}
                if old then
                    local roof=index>=3 and index<=5
                    local mat=roof and canopy or glass[index<3 and 1 or 4]
                    local normal=V(0,1,roof and 0 or index<3 and -1 or 1)
                    for k=2,3 do mat:quad(old[k-1],old[k],upper[k],upper[k-1],normal) end
                    local b0=prev:Lerp(base,.56)+V(q*.058,0,0)
                    local b1=a:Lerp(c,.56)+V(q*.058,0,0)
                    local target=glass[q<0 and 2 or 3]
                    target:quad(prev,a,b1,b0,side)
                    target:quad(b0,b1,c,base,side)
                    line(prev,a,.108,color)
                    line(base,c,.066,s.name=="LYNX" and bright or dark)
                    if j==n and (index==2 or index==5 or index==6) then
                        line(a,b1,index==5 and .231 or .115,index==6 and color or dark)
                        line(b1,c,index==5 and .231 or .115,index==6 and color or dark)
                    end
                    if j==n and (index==2 or index==5) then
                        line(a,quarter,.112,color)
                        line(quarter,mid,.112,color)
                    end
                end
                old,prev,base=upper,a,c
            end
        end
    end
    local surface={fields=patches,windows=glass,broken={},active=true,inside=false}
    for _,patch in ipairs(patches) do
        patch:update(C())
        patch.keys={}
    end
    function surface:camera(inside)
        if self.inside==inside then return end
        self.inside=inside
        for i,window in ipairs(glass) do
            if not self.broken[i] then
                for _,p in ipairs(window.group:GetChildren()) do p.LocalTransparencyModifier=inside and 1 or 0 end
            end
        end
    end
    function surface:apply(v,D)
        self.struck=true
        local frame=owner.PrimaryPart.CFrame
        local moved=0
        local cracks={v.front,v.damage[3],v.damage[4],v.rear}
        for j,patch in ipairs(patches) do
            local k=j-2
            if cracks[k] and cracks[k]>(k==1 and .71 or .52) and not self.broken[k] then
                self.broken[k]=true
                patch.group:Destroy()
            elseif not self.broken[k] then
                moved=moved+patch:update(frame,v,D)
            end
        end
        return moved
    end
    function surface:polish()
        if Shell.blocked then return end
        local function alive() return self.active and not self.struck and owner.Parent~=nil end
        task.spawn(function()
            local ok=pcall(function()
                local assets=game:GetService("AssetService")
                if not alive() then return end
                if smoothBody(coat,assets,owner,alive) and alive() then smoothBody(canopy,assets,owner,alive) end
            end)
            if not ok then Shell.blocked=true end
        end)
    end
    function surface:release()
        self.active=false
        for _,patch in ipairs(patches) do
            if patch.mesh then patch.mesh:Destroy() end
        end
    end
    return surface
end
return Shell
