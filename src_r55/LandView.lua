-- R154. THE ISLAND on the player's device (the plan, the shores and the ground: module Land). The roads are one file of meshes (tools/land/mesh.py),
-- the woods stand far away as squares of crowns, one mesh each, and near by as real trees at the very same places. Lamps, street trees, signs,
-- the promenade of BATTERY PARK come and go square by square round the player.
local View={}
local Land=require(script.Parent:WaitForChild("Land"))
local C,V,A=CFrame.new,Vector3.new,CFrame.Angles
local M,N=Enum.Material,Enum.NormalId
local pi,sin,cos,abs,min,max,floor,ceil,sqrt=math.pi,math.sin,math.cos,math.abs,math.min,math.max,math.floor,math.ceil,math.sqrt
local function rgb(h) return Color3.fromRGB(floor(h/65536)%256,floor(h/256)%256,h%256) end
local CELL=240
View.CELL=CELL
-- the trees of a square of wood, three kinds of squares: x, z from its middle, height, 1: a fir (written by tools/land/mesh.py)
local PLAN={{{20,16,20.7,0},{-52,44,25.6,0},{35,42,33.9,1},{77,33,26.8,0},{-57,-51,24,0},{14,102,25.8,0},{110,-24,22.1,0},{78,-38,30.5,0},{-55,103,35.6,1},{-26,-106,22.4,0},{-25,-50,24.7,0},{-110,116,27.4,1},{77,-14,20.5,0},{16,-56,20.9,0},{112,-70,27.6,1},{100,58,20.6,0},{-85,98,29.7,0},{-111,93,26.1,0},{20,-15,28,1},{-111,-34,30.5,0},{104,10,33.7,1},{-93,37,20.1,0},{-96,-76,25.6,0},{15,-92,32.4,1},{-26,30,20.1,0},{-40,68,20.9,0},{64,62,24.7,0},{60,-51,23.1,0},{114,39,33.6,1},{-5,-35,22.8,0},{36,-29,26.3,1},{110,-109,27.9,0},{110,91,29.1,0},{0,49,35.5,1},{-80,-12,21,0},{46,5,30.1,0},{45,107,22.7,0},{-111,19,30.4,0},{18,62,30.1,1},{-114,-91,25.5,0},{-58,3,27.9,0},{80,95,27.1,0},{-10,-10,24.9,0},{-67,-71,30.5,0},{68,-87,30.3,0},{-83,-53,27,0},{91,-88,35.7,1},{-72,60,24.4,1}},{{-53,93,22.2,0},{15,-86,28.9,0},{96,-28,29,1},{-46,-114,30.5,1},{-24,109,28.7,0},{-18,18,23.1,0},{79,-12,24.5,0},{-81,46,20.3,0},{85,72,28.7,0},{-53,-17,23.1,0},{-15,-65,22.7,0},{-83,-105,28.6,0},{33,58,35.9,1},{45,-78,23.5,0},{-62,-86,28,0},{-76,-60,21.5,0},{48,-13,26.7,0},{16,97,29.7,1},{-111,-43,24.1,0},{17,-110,25.3,1},{113,113,22.4,0},{111,82,21.7,0},{99,1,27.7,0},{-42,72,37.1,1},{102,26,22.5,0},{-81,78,23,0},{85,-90,23.7,0},{0,-1,27.2,1},{107,-86,25.5,0},{-12,-35,28.7,0},{-47,19,37.3,1},{45,78,26.1,1},{-19,-103,28.8,1},{28,-52,32.4,1},{-32,-2,26,0},{-78,-11,25.2,0},{-15,77,28.4,1},{-114,-71,25.4,0},{109,56,29.7,0},{-105,19,25.9,1},{56,12,29.3,1},{94,-51,27.7,0},{55,-49,26.7,0},{8,25,37.2,1},{87,-114,21.3,0},{-36,-74,25.1,0},{26,4,27.7,0},{-4,57,30,0}},{{39,-46,25,0},{91,-21,30.7,1},{-50,87,23,0},{-95,-60,34,1},{1,79,25.7,0},{-38,-49,20.8,0},{-114,64,29.2,0},{115,-101,24.4,0},{-52,-19,28.6,0},{107,50,25.4,0},{32,31,20.8,0},{47,-19,28.9,0},{-86,63,28.6,0},{-6,-39,29.1,0},{3,-1,26.4,0},{-32,59,23.2,0},{73,-65,22,0},{-75,86,21.3,0},{59,0,26.4,1},{64,107,21.8,0},{29,54,21,0},{106,-44,31.3,1},{-57,109,29,0},{-60,-63,30.3,0},{80,44,25.8,0},{32,94,20.2,0},{-72,41,24.9,0},{7,26,25.5,0},{75,-102,22.4,0},{-101,-98,21.7,0},{-113,-44,23.3,0},{-50,18,23.7,0},{-109,25,25.2,0},{-23,108,23.1,0},{-36,-116,24.8,1},{-88,-28,25.4,0},{59,58,23,0},{98,16,22.9,0},{19,-69,22.8,0},{-10,-91,25.2,0},{-27,81,28.4,1},{-75,-98,24.8,1},{47,-114,22.4,0},{24,-114,30.6,0},{-67,-36,26,0},{28,-92,26.7,0},{-66,0,32.7,1},{101,72,20.8,0}}}
-- green signs over the parkway: way, how far along it, what they say
local SIGNS={{1,420,"BELT PARKWAY","LIBERTY FIELD  •  БАТТЕРИ"},{1,2900,"BELT PARKWAY","САУТ-ШОР  •  АСТОРИЯ"},{1,5600,"BELT PARKWAY","МОСТ ЧЕРЕЗ БУХТУ  •  МАНХЭТТЕН"},{1,8000,"BAY BRIDGE","CORAL BAY  •  МАНХЭТТЕН"},{2,300,"RIVER ROAD","СЕВЕРНЫЙ БЕРЕГ"},{4,190,"DUNE ROAD","THE HAMPTONS  •  МАЯК"}}
local WOOD_FAR={1500,2600,5200,1e5}
local NEAR={230,330,470,620}
local MOST={16,26,38,48}
function View.wild(i,j) -- how a square is grown: 2 wood, 1 meadow with single trees, 0 bare; kind of square, quarter turns
    local x,z=(i+.5)*CELL,(j+.5)*CELL local w=.5+.3*sin(i*.9+1.7*sin(j*.7))+.2*sin(j*1.3+i*.4)
    return (z>4480 or x>3300 and x<4300 and z>1700 or z>800 and x>5500) and 1 or w>.34 and 2 or 1,(i*5+j*11)%3+1,(i*7+j*3)%4
end
-- c: G,R,Park,breathe(),free(x,z): may something grow there (module of the districts)
function View.client(c)
    local G,R=c.G,c.R local X=R.origin local O=C(X,0,0) local part,text=c.Park.part,c.Park.text
    local K={cells={},far={}} local top=Instance.new("Folder") top.Name="NYDLandView" top.Parent=workspace K.top=top local woods=Instance.new("Folder") woods.Name="Woods" woods.Parent=top
    local tags=game:GetService("CollectionService") local store=game:GetService("ReplicatedStorage")
    local function night(p,range,power,tone) local l=Instance.new("PointLight") l.Color=rgb(tone or 0xFFE0B0) l.Range=range l.Brightness=power or 1 l.Shadows=false l.Enabled=false l.Parent=p tags:AddTag(l,"NYDNight") return p end
    local function qual() return G.quality or 2 end
    -- ===== the dark bed of the sea, and what a car stands on or meets
    local L=Land.OCEAN for x=L[1],L[3]-1,1800 do for z=L[2],L[4]-1,1920 do part(top,O*C(x+900,-19.6,z+960),V(1800,4,1920),0x436977) end end
    Land.deck(function(kind,cf,size)
        local wall=kind=="Rail" or kind=="Fort" if kind~="Walk" then R.space.add(O*cf,size,wall and M.Concrete or M.Asphalt,nil,nil,wall) end
        if kind=="Hump" then part(top,O*cf,size,0x9A958A,M.Concrete) elseif kind=="Fort" then part(top,O*cf,size,0x8E6450,M.Brick) part(top,O*cf*C(0,size.Y/2+.4,0),V(size.X+.6,.8,6),0xA89E8C,M.Limestone) part(top,O*cf*C(0,2,2.6),V(5,4.6,.3),0x2A2320) end
    end)
    -- ===== the roads
    local shelf local squares={}
    local function roads()
        shelf=shelf or store:FindFirstChild("NYDAssets") local src=shelf and shelf:FindFirstChild("land_mesh") local ref=src and src:FindFirstChild("REF",true) if not ref or ref.Size.Y<=0 then return false end
        local k=4/ref.Size.Y local turn=A(0,pi,0) local n=0
        for _,q in ipairs(src:GetDescendants()) do if q:IsA("MeshPart") and not q.Name:find("REF",1,true) then
            local rel=ref.CFrame:ToObjectSpace(q.CFrame) local p=q:Clone() p.Size=q.Size*k local cf=turn*C(rel.Position*k)*rel.Rotation
            p.Anchored=true p.CanCollide=false p.CanTouch=false p.CanQuery=false p.CastShadow=false p.Material=M.SmoothPlastic p.Color=Color3.new(1,1,1)
            local g=q.Name:match("^grove(%d)") if g then p.Name="LandWood" squares[tonumber(g)]={part=p,cf=cf} else p.CFrame=O*cf p.Name="LandRoad" p.Parent=top n+=1 end end end
        K.roads=n return n>0
    end
    -- R176: HARBOR EXPRESSWAY (tools/highway/mesh.py): the deck in pieces of a thousand studs, the towers and cables of the bridge; lamps, beads on the cables and the red beacons shine after dark
    local glowing={} local function highway()
        local src=shelf and shelf:FindFirstChild("highway_mesh") local ref=src and src:FindFirstChild("REF",true) if not ref or ref.Size.Y<=0 then return false end
        local k=4/ref.Size.Y local turn=A(0,pi,0) local n=0 local f=Instance.new("Folder") f.Name="Highway"
        for _,q in ipairs(src:GetDescendants()) do if q:IsA("MeshPart") and not q.Name:find("REF",1,true) then
            local rel=ref.CFrame:ToObjectSpace(q.CFrame) local p=q:Clone() p.Size=q.Size*k p.CFrame=O*turn*C(rel.Position*k)*rel.Rotation p.Anchored=true p.CanCollide=false p.CanTouch=false p.CanQuery=false p.CastShadow=false p.Color=Color3.new(1,1,1) p.Material=M.SmoothPlastic
            local glow=q.Name:find("^lamp") and 0xFFE3B4 or q.Name:find("^red") and 0xFF3A26 if glow then p.Name="HighwayGlow" glowing[#glowing+1]={p,glow} p.Color=rgb(0xB9BCBE) else p.Name="HighwayRoad" p.CastShadow=qual()>=4 and q.Name:find("^road")~=nil end
            p.Parent=f n+=1 end end
        f.Parent=top K.highway=n return n>0
    end
    local function dusk() local on=G.lightsOn==true if K.dusk==on then return end K.dusk=on for _,e in ipairs(glowing) do e[1].Material=on and M.Neon or M.SmoothPlastic e[1].Color=rgb(on and e[2] or 0xB9BCBE) end end
    -- ===== squares of green: which of them are whole woods is found out once, a few at a time
    local function key(i,j) return i*1000+j end
    local function bare(x,z,m) -- nothing grows there
        if Land.own(x,z) or c.free and not c.free(x,z) then return true end local d=Land.road(x,z) if d and d<m then return true end
        local f,q=Land.FORT,Land.PLAZA if (x-f.x)^2+(z-f.z)^2<(f.r+14)^2 or (x-q.x)^2+(z-q.z)^2<(q.r+10)^2 then return true end
        return Land.depth(x,z)<22
    end K.bare=bare
    local function whole(i,j) for a=0,4 do for b=0,4 do local x,z=(i+a/4)*CELL,(j+b/4)*CELL if Land.depth(x,z)<34 or bare(x,z,16) then return false end end end return true end
    local function forests()
        for i=floor(-4800/CELL),floor(7300/CELL) do for j=floor(-4500/CELL),floor(5200/CELL) do
            local x,z=(i+.5)*CELL,(j+.5)*CELL if Land.depth(x,z)>0 and not Land.own(x,z) then local kind,sort,turn=View.wild(i,j) if kind==2 and whole(i,j) then K.far[key(i,j)]={i=i,j=j,x=x,z=z,sort=sort,turn=turn} end end
        end c.breathe() end K.mapped=true
    end
    local function show(e,on) -- the far square
        if on and not e.p then local s=squares[e.sort] if not s then return end e.p=s.part:Clone() e.p.CFrame=C(X+e.x,Land.TOP-.2,e.z)*A(0,e.turn*pi/2,0)*s.cf e.p.Parent=woods elseif e.p and (e.p.Parent~=nil)~=on then e.p.Parent=on and woods or nil end
    end
    local function drive(x,z) for _,f in ipairs(R.flats) do if f.park then local p=f.base:PointToObjectSpace(V(X+x,f.base.Position.Y,z)) if p.Z>20 and p.Z<60 and (math.abs(p.X+16)<14 or math.abs(p.X-8.6)<7) then return true end end end return false end -- R173: no tree and no lamp before the garage and the door of a home
    local solid={} local function stem(f,x,y,z) local l=solid[f] or {} solid[f]=l R.space.add(C(X+x,y+7,z),V(1.7,15,1.7),M.Wood,nil,l,true) end
    local function fell(f) if solid[f] then R.space.clear(solid[f]) solid[f]=nil end f:Destroy() end
    -- ===== what stands along the roads: found once, then sorted by squares
    local posts={} local function post(x,z,o) local k=key(floor(x/CELL),floor(z/CELL)) local t=posts[k] if not t then t={} posts[k]=t end o.x,o.z=x,z t[#t+1]=o end
    local function near_(x,z,but) for _,e in ipairs(R.edges) do if e.zone~=but then local u,v=X+x-e.a.x,z-e.a.z local t=u*e.dx+v*e.dz if t>-30 and t<e.len+30 and abs(u*e.dz-v*e.dx)<e.curb+7 then return true end end end return false end -- on another street
    local function plan()
        for _,q in ipairs(Land.STREETS) do local along=q[1]~=q[3] local a,b=along and q[1] or q[2],along and q[3] or q[4] if a>b then a,b=b,a end local line=along and q[2] or q[1] local n=0
            for u=a+24,b-20,48 do n+=1 for _,s in ipairs({-1,1}) do local lamp=n%2==0 and (floor(n/2)%2==0)==(s==1) local off=lamp and Land.HALF+1.6 or Land.HALF+12.6
                local x,z=along and u or line+s*off,along and line+s*off or u if not near_(x,z,q[5]) and not drive(x,z) then post(x,z,{lamp=lamp,s=s,along=along,n=n,city=x>-2936 and x<2936 and z>-1572}) end end end c.breathe() end
        for w,way in ipairs(Land.PATHS) do local P=way.path local n=0 if way.deck then continue end for i=5,#P-3,10 do n+=1 local p=P[i] local s=n%2==0 and 1 or -1 local off=p.y>.8 and way.half+.5 or way.half+3 local x,z=p.x-p.fz*s*off,p.z+p.fx*s*off
            if not near_(x,z,way.name) then post(x,z,{lamp=true,way=true,s=s,n=n,y=p.y,fx=p.fx,fz=p.fz}) end
            if w==3 then local q=P[i+4] local o=way.half+15 local bx,bz=q.x-q.fz*o,q.z+q.fx*o if q.z>4600 then post(bx,bz,{bench=true,fx=q.fx,fz=q.fz}) end end end c.breathe() end
        for _,q in ipairs(SIGNS) do local way=Land.PATHS[q[1]] local P=way.path local p=P[min(#P,max(1,floor(q[2]/way.len*#P)))] post(p.x,p.z,{sign=q,fx=p.fx,fz=p.fz,y=p.y,half=way.half}) end
        do -- R176: the light of the highway's lamps (the lamps themselves are in its mesh), green boards over it before every junction, and where its roads leave the city
            local way=Land.HIGHWAY local gaps=floor(way.len/132+.5) for i=0,gaps-1 do local s=i*way.len/gaps local free=true for _,e in ipairs(Land.EXITS) do if abs(s-e.s)<Land.GAP+3 then free=false end end if free then local x,z,y,fx,fz=Land.along(way,s) post(x,z,{beam=true,y=y,fx=fx,fz=fz,n=i}) end end
            for i,e in ipairs(Land.EXITS) do for _,dir in ipairs({1,-1}) do local after=Land.EXITS[(i-1+dir)%#Land.EXITS+1] for _,far in ipairs({760,150}) do local x,z,y,fx,fz=Land.along(way,(e.s-dir*far)%way.len) post(x,z,{board=e,after=after,far=far,y=y,fx=fx*dir,fz=fz*dir}) end end
                local w=e.way local x,z,y,fx,fz=Land.along(w,26) post(x,z,{entry=e,y=y,fx=fx,fz=fz,half=w.half}) end
        end
        K.planned=true
    end
    local STEEL,DARK=0x7D858C,0x3A3F46
    local function stand(f,o,q)
        local G_=G.hills
        if o.lamp then
            local cf=o.way and O*CFrame.lookAt(V(o.x,o.y,o.z),V(o.x+o.fx,o.y,o.z+o.fz)) or O*C(o.x,0,o.z)*A(0,o.along and -pi/2 or 0,0) -- its -Z runs along the road
            local s=o.way and o.s or o.s -- the arm reaches over the road
            local tall=o.way and 26 or 21 part(f,cf*C(0,tall/2,0),V(.5,tall,.5),o.way and STEEL or DARK,M.Metal) part(f,cf*C(-s*4,tall,0),V(8.4,.34,.4),o.way and STEEL or DARK,M.Metal)
            local l=part(f,cf*C(-s*7.4,tall-.2,0),V(2.6,.3,1),0xFFE9C4,M.Neon) if q>=3 or o.n%2==0 then night(l,54,1.25) end
        elseif o.beam then
            local cf=O*CFrame.lookAt(V(o.x,o.y,o.z),V(o.x+o.fx,o.y,o.z+o.fz)) for _,s in ipairs({-1,1}) do local l=part(f,cf*C(s*9.6,32,0),V(.2,.2,.2),0xFFE3B4) l.Transparency=1 if q>=3 or o.n%2==0 then night(l,60,1.5) end end
        elseif o.board then -- across the half of the highway that leads to the junction
            local cf=O*CFrame.lookAt(V(o.x,o.y,o.z),V(o.x+o.fx,o.y,o.z+o.fz)) local e=o.board local H_=Land.HIGHWAY.half
            for _,x in ipairs({H_+1.6,0}) do part(f,cf*C(x,14,0),V(1.1,28,1.1),STEEL,M.Metal) end for _,y in ipairs({27.4,24.6}) do part(f,cf*C(H_/2+.8,y,0),V(H_+2.6,.7,.7),STEEL,M.Metal) end
            local shore=(o.fx*select(4,Land.along(Land.HIGHWAY,e.s))+o.fz*select(5,Land.along(Land.HIGHWAY,e.s)))>0 -- the junction lies on the right only for one of the two directions
            local function plate(x,w,h,words,tone) local b=part(f,cf*C(x,26,.9),V(w,h,.35),tone,M.Metal) text(b,N.Back,words,0xF4F7F5,Enum.Font.GothamBold) return b end
            plate(H_*.74,22,9.4,"ВЫЕЗД "..e.n.."   "..(shore and "→" or "←").."\n"..e.name..(o.far>400 and "\n760 м" or "\n"..e.sub),0x1E6B45)
            plate(H_*.27,20,7.4,"↑   HARBOR EXPRESSWAY\n"..o.after.name,0x1E6B45)
        elseif o.entry then
            local cf=O*CFrame.lookAt(V(o.x,o.y,o.z),V(o.x+o.fx,o.y,o.z+o.fz)) local x=o.half+4.6 for _,s in ipairs({-1,1}) do part(f,cf*C(x+s*6,7,0),V(.5,14,.5),STEEL,M.Metal) end
            local b=part(f,cf*C(x,12.6,.4),V(15,6.4,.3),0x1F4E9A,M.Metal) text(b,N.Back,"HARBOR EXPRESSWAY\nВОКРУГ ВСЕГО ОСТРОВА",0xF4F7F5,Enum.Font.GothamBold) R.space.add(cf*C(x-6,5,0),V(1.2,10,1.2),M.Metal,nil,(function() local l=solid[f] or {} solid[f]=l return l end)(),true)
        elseif o.bench then
            local cf=O*CFrame.lookAt(V(o.x,Land.TOP+.25,o.z),V(o.x+o.fx,Land.TOP+.25,o.z+o.fz))*A(0,-pi/2,0) -- it looks at the sea
            part(f,cf*C(0,1.7,0),V(9,.35,2.2),0x7A5A3C,M.WoodPlanks) part(f,cf*C(0,3,1),V(9,1.6,.3),0x7A5A3C,M.WoodPlanks) for _,s in ipairs({-1,1}) do part(f,cf*C(s*3.6,.8,0),V(.4,1.7,2),DARK,M.Metal) end
        elseif o.sign then
            local cf=O*CFrame.lookAt(V(o.x,o.y,o.z),V(o.x+o.fx,o.y,o.z+o.fz)) for _,s in ipairs({-1,1}) do part(f,cf*C(s*(o.half+3.4),12,0),V(1,24,1),STEEL,M.Metal) R.space.add(cf*C(s*(o.half+3.4),6,0),V(1.4,12,1.4),M.Metal,nil,(function() local l=solid[f] or {} solid[f]=l return l end)(),true) end
            part(f,cf*C(0,23.4,0),V(o.half*2+8,1,1),STEEL,M.Metal) for _,s in ipairs({-1,1}) do local b=part(f,cf*C(s*8.6,20.4,s*.5)*A(0,s==1 and pi or 0,0),V(15.4,6.6,.4),0x1E6B45,M.Metal) text(b,N.Front,o.sign[3].."\n"..o.sign[4],0xF4F7F5,Enum.Font.GothamBold) end
        elseif G_ and G_.grow then G_.grow(f,o.n%9==0 and "fir" or "linden",o.x,o.city and .1 or Land.TOP-.2,o.z,19+(o.n*7%5)*2.4,o.n*.7+o.s) stem(f,o.x,0,o.z) end
    end
    local function battery(f) -- the place with the flags, the paths, the planks at the harbour
        local q,w=Land.PLAZA,Land.FORT local paving,stone=0x9A948A,0xB6B0A4
        local disc=part(f,O*C(q.x,Land.TOP+.1,q.z)*A(0,0,pi/2),V(.5,q.r*2,q.r*2),paving,M.Pavement,{shape=Enum.PartType.Cylinder}) disc.Name="Plaza" part(f,O*C(q.x,Land.TOP+.2,q.z)*A(0,0,pi/2),V(.5,64,64),0x7F5D4E,M.Brick,{shape=Enum.PartType.Cylinder})
        for i=0,7 do local a=i*pi/4+pi/8 local cf=O*C(q.x+cos(a)*44,Land.TOP,q.z+sin(a)*44) part(f,cf*C(0,17,0),V(.6,34,.6),0xD9DDE0,M.Metal) part(f,cf*C(0,34.3,0),V(1.2,1.2,1.2),0xC9A24A,M.Metal,{shape=Enum.PartType.Ball}) part(f,cf*C(4.4,29.6,0),V(8,5.4,.12),({0x27406E,0xB23A3A,0xE9ECEF})[i%3+1],M.Fabric) end
        part(f,O*C(q.x,1.4,q.z)*A(0,0,pi/2),V(3.4,18,18),stone,M.Granite,{shape=Enum.PartType.Cylinder}) part(f,O*C(q.x,9,q.z),V(5,13,5),stone,M.Granite) local ball=part(f,O*C(q.x,19.6,q.z),V(9,9,9),0xB08B4A,M.Metal,{shape=Enum.PartType.Ball,shadow=true}) ball.Reflectance=.18
        for _,l in ipairs({{q.x,4520,q.x,q.z-q.r+2,16},{q.x,q.z+q.r-2,q.x,4920,16},{w.x+w.r+2,w.z,q.x-q.r+2,q.z,14},{w.x,4520,w.x,w.z-w.r-2,14},{-1620,4520,-1620,4822,12},{1100,4520,1100,4884,12},{q.x+q.r-2,q.z,1100,q.z,12}}) do local dx,dz=l[3]-l[1],l[4]-l[2] part(f,O*C((l[1]+l[3])/2,Land.TOP-.04,(l[2]+l[4])/2),V(max(abs(dx),l[5]),.5,max(abs(dz),l[5])),paving,M.Pavement) end
        part(f,O*C(w.x,Land.TOP,w.z)*A(0,0,pi/2),V(.5,w.r*2,w.r*2),0x8A8272,M.Cobblestone,{shape=Enum.PartType.Cylinder})
        local P=Land.PATHS[3].path local o=Land.PATHS[3].half+15 for i=1,#P-4,4 do local a,b=P[i],P[i+4] if a.z>4600 and b.z>4600 and abs((a.x+b.x)/2-170)>50 then -- R176: open where the road to the highway crosses
             local u,v=V(X+a.x-a.fz*o,Land.TOP,a.z+a.fx*o),V(X+b.x-b.fz*o,Land.TOP,b.z+b.fx*o) part(f,CFrame.lookAt((u+v)/2,v)*C(0,-.02+i%8*.004,0),V(15,.5,(v-u).Magnitude+.8),0x8F6B4A,M.WoodPlanks) end end
    end
    -- ===== a square near the player
    local function build(i,j)
        local f=Instance.new("Folder") f.Name="LandSquare" local q=qual() local t0=os.clock() local function rest() if os.clock()-t0>.002 then c.breathe() t0=os.clock() end end
        for _,o in ipairs(posts[key(i,j)] or {}) do stand(f,o,q) rest() end
        local x0,z0=(i+.5)*CELL,(j+.5)*CELL local kind,sort,turn=View.wild(i,j) local a=turn*pi/2 local cs,sn=floor(cos(a)+.5),floor(sin(a)+.5) local G_=G.hills
        if Land.depth(x0,z0)>-160 and G_ and G_.grow then local wood=K.far[key(i,j)]~=nil local n=0 for k,p in ipairs(PLAN[sort]) do if n<MOST[q] and (kind==2 or k%5==0) then
            local x,z=x0+p[1]*cs+p[2]*sn,z0-p[1]*sn+p[2]*cs if wood or not bare(x,z,13) then local y=Land.soil(x,z) if y>-2.2 then n+=1 G_.grow(f,p[4]==1 and "fir" or "linden",x,y-.4,z,p[3],k*1.9) stem(f,x,y,z) end end rest() end end end
        return f
    end
    local frame=0
    function K.tick(eye)
        frame+=1 local x,z=eye.X-X,eye.Z
        if not K.roads and frame%30==0 then roads() elseif K.roads and not K.highway and frame%30==15 then highway() end if frame%60==7 then dusk() end
        if not K.mapping then K.mapping=true task.spawn(function() local ok,e=pcall(function() plan() forests() end) if not ok then warn("[NYD] land: "..tostring(e)) end end) end
        if not K.planned then return end
        if frame%12==9 then local q=qual() local r=NEAR[q] local a,b,n=floor(x/CELL),floor(z/CELL),ceil(r/CELL)
            if eye.Y>260 then r=0 end -- from the air the far squares do
            for k,e in pairs(K.cells) do local d=sqrt(max(0,e.i*CELL-x,x-(e.i+1)*CELL)^2+max(0,e.j*CELL-z,z-(e.j+1)*CELL)^2) if d>r+130 then if e.f then fell(e.f) end K.cells[k]=nil local w=K.far[k] if w then w.near=nil end end end
            if not K.laying and r>0 and G.hills and G.hills.leaves and G.hills.leaves() then local best,bd for i=a-n,a+n do for j=b-n,b+n do local k=key(i,j) if not K.cells[k] and (posts[k] or Land.depth((i+.5)*CELL,(j+.5)*CELL)>-160) then local d=sqrt(max(0,i*CELL-x,x-(i+1)*CELL)^2+max(0,j*CELL-z,z-(j+1)*CELL)^2) if d<r and (not bd or d<bd) then best,bd={i=i,j=j},d end end end end
                if best then K.laying=true local k=key(best.i,best.j) K.cells[k]=best task.spawn(function() local ok,f=pcall(build,best.i,best.j) K.laying=nil if not ok then K.err=f warn("[NYD] land square: "..tostring(f)) return end
                    if K.cells[k]==best then best.f=f f.Parent=top if K.far[k] then K.far[k].near=true show(K.far[k],false) end else fell(f) end end) end end
        elseif frame%12==4 and K.roads then -- the far squares, a part of them each time
            local r=WOOD_FAR[qual()] K.round=((K.round or 0)+1)%8 local n=0 for _,e in pairs(K.far) do n+=1 if n%8==K.round then show(e,not e.near and (e.x-x)^2+(e.z-z)^2<r*r) end end
        elseif frame%12==1 then local on=z>3300 and abs(x)<3400 if on and not K.park then K.park=Instance.new("Folder") K.park.Name="Battery" battery(K.park) K.park.Parent=top elseif K.park and (K.park.Parent~=nil)~=on then K.park.Parent=on and top or nil end
        elseif frame%12==7 and G.hills and not G.hills.near and G.hills.close then G.hills.close(x,z) end
    end
    return K
end
return View
