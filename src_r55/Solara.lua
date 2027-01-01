-- R171. CAYO SOLARA: an island far out in the ocean, two minutes by helicopter, under a minute by jet. It is always summer there: palms, a strip with a small terminal,
-- six huts on the beach and four over the water, a bar for juice, loungers, a pier with a jet ski. The ground is a formula (as in module Land): the server pours it as
-- terrain once; everything that stands on it is put together on the device of the one who comes near.
local Solara={}
local C,V,A=CFrame.new,Vector3.new,CFrame.Angles
local M=Enum.Material
local pi,sin,cos,abs,min,max,floor,ceil,clamp,sqrt,exp=math.pi,math.sin,math.cos,math.abs,math.min,math.max,math.floor,math.ceil,math.clamp,math.sqrt,math.exp
Solara.AT=V(25000,0,1700) -- its middle, from the zero point of the city
Solara.SEA=-6 Solara.TOP=-.3 Solara.BANK=84 Solara.SWELL=1.93
Solara.BOX={-1560,-800,1560,800} -- what the server pours
Solara.WATER={-2048,-1536,2048,1536}
Solara.STRIP={-1000,1000,-250,55}
-- how far a place lies inside the shore (minus: at sea); x, z from the middle of the island
function Solara.depth(x,z)
    local q=(abs(x)/1260)^2.7+(abs(z)/480)^2.7 if q<1e-6 then return 400 end local r=q^(1/2.7) local l=sqrt(x*x+z*z) local d=(1/r-1)*l if z>0 then local b=sqrt((x+790)^2+((z-470)*1.15)^2)-215 d=min(d,b+6) end
    return d+11*sin(x*.0131+1.4*sin(z*.0097+1))+7*sin(z*.0213+1.2*sin(x*.0171))
end
local function soft(u) u=clamp(u,0,1) return u*u*(3-2*u) end
function Solara.hill(x,z) -- the green mountain in the east, no nearer to the strip than one wing
    local a=124*exp(-((x-820)^2/(2*135^2)+(z-175)^2/(2*92^2))) local b=70*exp(-((x-1000)^2/(2*80^2)+(z-90)^2/(2*70^2))) local c=46*exp(-((x-610)^2/(2*70^2)+(z-210)^2/(2*60^2)))
    local h=max(a,b,c)+.35*(a+b+c-max(a,b,c)) h*=soft((z+95)/95) if h<2.5 then return 0 end return (h-2.5)*(1+.10*sin(x*.05+z*.03)+.07*sin(z*.09-x*.04))
end
function Solara.soil(x,z)
    local d=Solara.depth(x,z) if d>=Solara.BANK then return Solara.TOP+Solara.hill(x,z)*soft((d-Solara.BANK)/60),d end if d>=0 then local t=d/Solara.BANK return Solara.SEA+(Solara.TOP-Solara.SEA)*(t*(1.5-.5*t)),d end return max(-26,Solara.SEA+d*.105),d
end
-- what stands where. Huts: x, z, the way their terrace looks (yaw), over the water
Solara.HUTS={{-520,318,0},{-430,326,0},{-340,330,0},{-250,332,0},{-160,332,0},{-70,332,0},{301,520,pi/2,true},{359,520,-pi/2,true},{301,600,pi/2,true},{359,600,-pi/2,true}}
Solara.PIER={330,330,668,12} -- x, from z, to z, how wide
Solara.BAR={118,262} Solara.TERMINAL={40,-48}
Solara.SETS={{-480,392,.1},{-385,398,-.1},{-295,400,.15},{-205,402,0},{-115,402,-.12},{-20,400,.1},{60,352,.3},{150,360,-.2},{205,338,.1},{232,385,-.15}}
Solara.STAGE={344,4.6,655,364,661,pi/2} -- as in Copter.stages: where one stands, where the jet ski waits, its nose
function Solara.ground(x,z) return (Solara.soil(x,z)) end
-- R174: where no grass may grow (its blades stood through the runway, the floors and the path): under the strip and the apron stone, under houses and paths bare earth
function Solara.paved(x,z)
    if abs(z-Solara.STRIP[3])<66 and abs(x)<1014 or abs(x-60)<230 and z>-206 and z<-74 then return M.Asphalt end
    local t,b=Solara.TERMINAL,Solara.BAR if abs(x-t[1])<50 and abs(z-t[2])<34 or abs(x-40)<11 and z>-30 and z<330 or abs(x-185)<152 and abs(z-326)<10 or (x-b[1])^2+(z-b[2])^2<24^2 then return M.Ground end
    for _,h in ipairs(Solara.HUTS) do if not h[4] and abs(x-h[1])<22 and abs(z-h[2]-4)<22 then return M.Ground end end
end
-- the palms: always the same ones. x, z, height, kind, turn
function Solara.palms()
    if Solara.PALMS then return Solara.PALMS end local t={} local function busy(x,z)
        if z<-180 and abs(x)<1060 or abs(x-60)<250 and z<-20 and z>-215 or abs(x-40)<16 and z<330 or abs(x-Solara.PIER[1])<12 and z>300 then return true end
        for _,h in ipairs(Solara.HUTS) do if (x-h[1])^2+((z-h[2]-6))^2<23^2 then return true end end if (x-Solara.BAR[1])^2+(z-Solara.BAR[2])^2<21^2 then return true end for _,s in ipairs(Solara.SETS) do if (x-s[1])^2+(z-s[2])^2<9^2 then return true end end return false end
    local rnd=Random.new(171) local function put(x,z,h,k) if busy(x,z) then return end for _,q in ipairs(t) do if (q[1]-x)^2+(q[2]-z)^2<13^2 then return end end t[#t+1]={x,z,h,k or rnd:NextInteger(1,2),rnd:NextNumber(0,2*pi)} end
    for x=-1180,1180,26 do for _,s in ipairs({1,-1}) do local z=s*480 for _=1,60 do if Solara.depth(x,z)>rnd:NextNumber(66,120) then break end z-=s*9 end if s>0 or abs(x)>1030 then put(x+rnd:NextNumber(-9,9),z+rnd:NextNumber(-8,8),rnd:NextNumber(25,37)) end end end
    for _=1,420 do local x,z=rnd:NextNumber(-1150,1150),rnd:NextNumber(-150,330) if Solara.depth(x,z)>90 and (abs(x-60)>60 or z>0) then put(x,z,rnd:NextNumber(20,34)) end if #t>=190 then break end end
    for _,h in ipairs(Solara.HUTS) do if not h[4] then put(h[1]+25,h[2]+rnd:NextNumber(-10,16),rnd:NextNumber(24,31)) end end Solara.PALMS=t return t
end
-- ===================================================================== the server: the ground
function Solara.pour(X,breathe)
    local T=workspace.Terrain local Water,Air=M.Water,M.Air local ox,oz=X+Solara.AT.X,Solara.AT.Z local W,B=Solara.WATER,Solara.BOX
    for x=W[1],W[3]-1,1024 do for z=W[2],W[4]-1,1024 do T:FillBlock(C(ox+x+512,-10,oz+z+512),V(1024,8,1024),Water) breathe() end end
    local function noise(x,z) return .5+.3*sin(x*.031+1.7*sin(z*.023))+.2*sin(z*.047+1.3*sin(x*.039+1)) end
    local SIZE,LOW=120,-32 for bx=B[1],B[3]-1,SIZE do for bz=B[2],B[4]-1,SIZE do
        local n=SIZE/4 local lo,hi,any=1e9,-1e9,false local H,D={},{} for i=1,n do local r,q={},{} H[i],D[i]=r,q for k=1,n do local h,d=Solara.soil(bx+i*4-2,bz+k*4-2) h-=Solara.SWELL r[k],q[k]=h,d if d>-150 then any=true end if h<lo then lo=h end if h>hi then hi=h end end end
        if any then
            local base=max(LOW,floor(lo/4)*4-8) local top=max(ceil(hi/4)*4,-4) local ny=(top-base)/4 local mat,occ={},{}
            for i=1,n do local m1,o1={},{} for y=1,ny do m1[y],o1[y]=table.create(n,Air),table.create(n,0) end mat[i],occ[i]=m1,o1 local x=bx+i*4-2
                for k=1,n do local h,d=H[i][k],D[i][k] local z=bz+k*4-2 local steep=i>1 and k>1 and max(abs(h-H[i-1][k]),abs(h-H[i][k-1])) or 0 local w=noise(x,z) local skin=Solara.paved(x,z) or steep>4.6 and M.Rock or d<118+w*40 and M.Sand or h>1 and steep>3.2 and w>.55 and M.Rock or M.Grass
                    local full=(h-base)/4 for y=1,min(ny,ceil(full)) do local o=full-y+1 m1[y][k]=skin o1[y][k]=o>1 and 1 or max(o,.004) end
                    if h<-6-Solara.SWELL then for y=max(1,ceil(full)+1),ny do local foot=base+(y-1)*4 if foot<-6 then m1[y][k]=Water o1[y][k]=min(1,(-6-foot)/4) end end end end end
            T:WriteVoxels(Region3.new(V(ox+bx,base,oz+bz),V(ox+bx+SIZE,top,oz+bz+SIZE)),4,mat,occ) end breathe() end end
end
-- c: R,store,rootOf(p),spend(p,sum,why),note(p,text)
function Solara.server(c)
    local X=c.R.origin local S={} local net=Instance.new("RemoteEvent") net.Name="SolaraNet" net.Parent=c.store S.net=net local last=setmetatable({},{__mode="k"})
    if not c.still then local clock=os.clock() task.spawn(function() task.wait(6) Solara.pour(X,function() if os.clock()-clock>.005 then task.wait() clock=os.clock() end end) workspace:SetAttribute("NYDSolara",true) end) end
    local function near(p,x,z,d) local r,h=c.rootOf(p) return p:GetAttribute("OnFoot")==true and r and h and h.Health>0 and ((r.Position-V(X+Solara.AT.X+x,0,Solara.AT.Z+z))*V(1,0,1)).Magnitude<d and h end
    function S.coco(p) local h=near(p,Solara.BAR[1],Solara.BAR[2],22) if not h then return end if not c.spend(p,40,"coco") then c.note(p,"НЕ ХВАТАЕТ ДЕНЕГ") return end h.Health=h.MaxHealth p:SetAttribute("Coco",workspace:GetServerTimeNow()+120) net:FireClient(p,"coco") return true end
    function S.rest(p) for _,q in ipairs(Solara.HUTS) do local h=near(p,q[1],q[2],24) if h then h.Health=h.MaxHealth net:FireClient(p,"rest") return true end end end
    net.OnServerEvent:Connect(function(p,op) local t=os.clock() if t-(last[p] or 0)<.4 then return end last[p]=t if op=="coco" then S.coco(p) elseif op=="rest" then S.rest(p) end end) return S
end
-- ===================================================================== on the device
-- the wide sea between the city and the island: big plates, the colour of the water
function Solara.sea(top,X,part,color)
    -- R174: all round the city, to the horizon (from a jet one saw the sky under the edge of the water), and a little under the rim of the real water, where a bright line stood
    local Land=require(script.Parent:WaitForChild("Land")) local L,A_=Land.OCEAN,Solara.AT local W=Solara.WATER local holes={{L[1]+14,L[2]+14,L[3]-14,L[4]-14},{A_.X+W[1]+460,A_.Z+W[2]+380,A_.X+W[3]-460,A_.Z+W[4]-380}}
    local n=0 local function plate(x0,z0,x1,z1,y,name) for x=x0,x1-1,2040 do for z=z0,z1-1,2040 do for _,r in ipairs(Land.minus({{x,z,min(x+2040,x1),min(z+2040,z1)}},holes)) do local w,d=r[3]-r[1],r[4]-r[2] if w>.5 and d>.5 then local p=part(top,C(X+(r[1]+r[3])/2,y,(r[2]+r[4])/2),V(w,2,d),color,M.SmoothPlastic) p.Reflectance=.12 p.Name=name n+=1 end end end end end
    plate(-22600,-18400,36560,18320,-7.7,"Sea") return n
end
-- c: G,R,player,street,store,Rooms,Park,say(a,b,sec,color),chime(),jets() -> module Jets' table
function Solara.client(c)
    local G,R,player,street=c.G,c.R,c.player,c.street local X=R.origin local O=C(X+Solara.AT.X,0,Solara.AT.Z) local part,text=c.Park.part,c.Park.text local K={errors=0} local net local tags=game:GetService("CollectionService")
    local function rgb(h) return Color3.fromRGB(floor(h/65536)%256,floor(h/256)%256,h%256) end local top=Instance.new("Folder") top.Name="NYDSolara" top.Parent=workspace K.top=top
    K.plates=Solara.sea(top,X,part,0x2A5F72) for _,p in ipairs(top:GetChildren()) do p.CanCollide=false p.CanQuery=false p.CastShadow=false end
    local function shelf() return game:GetService("ReplicatedStorage"):FindFirstChild("NYDAssets") end
    local function baked(host,name,cf) local s=shelf() local src=s and s:FindFirstChild(name) if not src then return end local m=Instance.new("Model") m.Name=name if c.Rooms.dress(m,src,cf)==0 then m:Destroy() return end m.Parent=host return m end
    local function raise(host,name,cf) -- picture, solid boxes, lamps for the night
        local m=baked(host,name,cf) if not m then return end local d=c.Rooms.DATA[name] for _,q in ipairs(d.solids) do local p=part(m,cf*(q.r and CFrame.new(q.p[1],q.p[2],q.p[3],table.unpack(q.r)) or C(q.p[1],q.p[2],q.p[3])),V(q.s[1],q.s[2],q.s[3]),0x222222,nil,{alpha=1}) p.CanCollide=true p.CanQuery=true p.Name="Solid" end
        for _,l in ipairs(d.live or {}) do local p=part(m,cf*C(l.p[1],l.p[2],l.p[3]),V(.2,.2,.2),0,nil,{alpha=1}) local q=Instance.new("PointLight") q.Color=rgb(tonumber(l.c,16)) q.Range=l.r q.Brightness=l.b q.Shadows=false q.Enabled=not l.night q.Parent=p if l.night then tags:AddTag(q,"NYDNight") end end return m
    end
    local function desk(name,action,object,cf,op,hold) local p=part(top,cf,V(1,1,1),0,nil,{alpha=1}) p.Name=name local q=Instance.new("ProximityPrompt") q.Name=name q.ActionText=action q.ObjectText=object q.MaxActivationDistance=11 q.HoldDuration=hold or .25 q.RequiresLineOfSight=false q.Style=Enum.ProximityPromptStyle.Custom q.Parent=p q.Triggered:Connect(function() if type(op)=="function" then op() elseif net then net:FireServer(op) end end) return q end
    -- ---------- the strip and its apron: plates on the level ground, always there (a jet rolls on them before the rest is built)
    local function slab(x,z,w,d,y,color,mat,o) local p=part(top,O*C(x,y-.5,z),V(w,1,d),color,mat,o) p.CanCollide=true p.CanQuery=true return p end
    local S=Solara.STRIP slab((S[1]+S[2])/2,S[3],S[2]-S[1],S[4]*2,.25,0x53565A,M.Asphalt) slab(60,-140,440,112,.2,0x8F9296,M.Concrete) for _,x in ipairs({-60,180}) do slab(x,-192,46,18,.22,0x53565A,M.Asphalt) end
    local function mark(x,z,w,d,color,y) part(top,O*C(x,(y or .25)+.02,z),V(w,.04,d),color,M.SmoothPlastic) end
    for x=S[1]+130,S[2]-130,56 do mark(x,S[3],28,1.6,0xF0F1EE) end for _,s in ipairs({-1,1}) do mark(0,S[3]+s*(S[4]-3),S[2]-S[1],.9,0xF0F1EE) for k=0,7 do mark(s*(S[2]-40),S[3]+(k-3.5)*11,44,5,0xF0F1EE) end mark(s*(S[2]-300),S[3]-17,40,9,0xF0F1EE) mark(s*(S[2]-300),S[3]+17,40,9,0xF0F1EE) end
    for _,w in ipairs({-70,70,210}) do mark(w,-124,.7,92,0xF2C14A,.2) mark(w,-176,18,.7,0xF2C14A,.2) end
    for x=S[1],S[2],80 do for _,s in ipairs({-1,1}) do local p=part(top,O*C(x,.5,S[3]+s*(S[4]+2)),V(.7,.8,.7),0xFFF3D0,M.Neon) p.Name="StripLamp" end end
    -- ---------- the rest, a piece a frame
    local steps={} local built=false
    local function plan()
        local host=Instance.new("Folder") host.Name="Island" K.host=host local t=Solara.TERMINAL
        steps[#steps+1]=function() return raise(host,"solara_terminal",O*C(t[1],-.1,t[2])*A(0,pi,0)) end steps[#steps+1]=function() return raise(host,"solara_bar",O*C(Solara.BAR[1],-.25,Solara.BAR[2])) end
        for i,h in ipairs(Solara.HUTS) do steps[#steps+1]=function() local cf=O*C(h[1],h[4] and .95 or -.3,h[2])*A(0,h[3],0) local m=raise(host,"solara_hut",cf) if not m then return end if h[4] then for _,x in ipairs({-11.5,4}) do for _,z in ipairs({-9,8}) do part(m,cf*C(x,-12,z)*A(0,0,pi/2),V(20,.9,.9),0x6E5238,M.Wood,{shape=Enum.PartType.Cylinder}) end end end K.beds=K.beds or {} K.beds[i]=desk("SolaraBed"..i,"Отдохнуть","Бунгало "..i,cf*C(4.6,4.6,-2),"rest",.6) return true end end
        for _,s in ipairs(Solara.SETS) do steps[#steps+1]=function() return raise(host,"solara_set",O*C(s[1],Solara.ground(s[1],s[2])-.02,s[2])*A(0,s[3],0)) end end
        steps[#steps+1]=function() -- planks: the path to the beach, the pier
            local function plank(x,z,w,d,y,q) local p=part(host,O*C(x,y-.2,z),V(w,.4,d),0xB98F62,M.WoodPlanks) p.CanCollide=true p.CanQuery=true return p end plank(40,152,12,338,.02) plank(185,326,290,10,.02) local P=Solara.PIER plank(P[1],(P[2]+P[3])/2,P[4],P[3]-P[2],1.1) plank(P[1],P[3]-8,42,20,1.1) for i=0,3 do plank(P[1],P[2]-1-i*1.4,P[4],1.5,.85-i*.26) end
            for z=P[2]+24,P[3],34 do for _,s in ipairs({-1,1}) do part(host,O*C(P[1]+s*(P[4]/2-.3),-10,z)*A(0,0,pi/2),V(25,1,1),0x6E5238,M.Wood,{shape=Enum.PartType.Cylinder}) local l=part(host,O*C(P[1]+s*(P[4]/2-.3),3.1,z),V(.5,.5,.5),0xFFE2B0,M.Neon) if s>0 then local q=Instance.new("PointLight") q.Color=rgb(0xFFDDA8) q.Range=17 q.Brightness=.9 q.Shadows=false q.Enabled=false q.Parent=l tags:AddTag(q,"NYDNight") end end end
            for z=20,300,40 do for _,s in ipairs({-1,1}) do part(host,O*C(40+s*7.4,1.2,z),V(.3,3,.3),0x6E5238,M.Wood) local l=part(host,O*C(40+s*7.4,2.9,z),V(.5,.6,.5),0xFFE2B0,M.Neon) if s>0 then local q=Instance.new("PointLight") q.Color=rgb(0xFFDDA8) q.Range=18 q.Brightness=.9 q.Shadows=false q.Enabled=false q.Parent=l tags:AddTag(q,"NYDNight") end end end return true end
        local palms=Solara.palms() local most=({90,130,170,190})[G.quality or 2] or 130 for a=1,min(#palms,most),12 do steps[#steps+1]=function()
            local s=shelf() local src=s and s:FindFirstChild("r171_palm") if not src then return end if not K.leaf then K.leaf={} for _,p in ipairs(src:GetDescendants()) do if p:IsA("MeshPart") then local i=p.Name:find("palm_a",1,true) and 1 or p.Name:find("palm_b",1,true) and 2 if i then local q=p:Clone() q.Name="Palm" q.Anchored=true q.CanCollide=false q.CanTouch=false q.CanQuery=false q.CastShadow=(G.quality or 2)>=3 q.Material=M.SmoothPlastic q.Color=Color3.new(1,1,1) q.DoubleSided=true local sa=q:FindFirstChildOfClass("SurfaceAppearance") if sa then pcall(function() sa.AlphaMode=Enum.AlphaMode.Transparency end) end K.leaf[i]=q end end end end
            if not (K.leaf[1] and K.leaf[2]) then return end for i=a,min(#palms,most,a+11) do local q=palms[i] local b=Solara.LEAF[q[4]] local h=q[3] local p=K.leaf[q[4]]:Clone() p.Size=V(b[2][1],b[2][2],b[2][3])*h local y=Solara.ground(q[1],q[2])-.4 p.CFrame=O*C(q[1],y,q[2])*A(0,q[5],0)*A(0,pi,0)*C(b[1][1]*h,b[1][2]*h,b[1][3]*h) p.Parent=host local st=part(host,O*C(q[1],y+5,q[2]),V(1.5,11,1.5),0,nil,{alpha=1}) st.CanCollide=true st.Name="Solid" K.count=(K.count or 0)+1 end return true end end
        steps[#steps+1]=function() -- woods on the mountain: the trees of the hills, in summer
            local h=G.hills if not (h and h.leaves and h.leaves()) then return K.tries and K.tries>200 end local rnd=Random.new(5) local n=({40,70,110,150})[G.quality or 2] or 70 for _=1,n*3 do local x,z=rnd:NextNumber(480,1130),rnd:NextNumber(10,330) local y=Solara.ground(x,z) if y>6 and Solara.depth(x,z)>70 then h.grow(host,"linden",Solara.AT.X+x,y-1,Solara.AT.Z+z,rnd:NextNumber(14,24),rnd:NextNumber(0,6)) n-=1 if n<=0 then break end end end return true end
        steps[#steps+1]=function() local T=O*C(t[1],0,t[2])*A(0,pi,0) local function at(x) return T*C(x,4,-6) end desk("SolaraTicket","Улететь в Нью-Йорк","Бесплатно",at(8),function() c.fly("jetticket") end,.5) desk("SolaraCharter","Взять чартерный рейс","Гости летят в Нью-Йорк",at(20),function() c.fly("jetcharter") end) desk("SolaraCall","Подать свой джет","Перрон CAYO SOLARA",at(44),function() c.fly("jetcall") end) desk("SolaraCoco","Кокосовая вода за $40","COCO BAR",O*C(Solara.BAR[1],4,Solara.BAR[2]+8.6),"coco") return true end
    end
    local function coloured(on) -- the soil and the water of the tropics: only on this device, only while one is there
        if K.tropic==on then return end K.tropic=on G.tropic=on or nil local T=workspace.Terrain
        pcall(function() if on then K.was={T:GetMaterialColor(M.Grass),T:GetMaterialColor(M.Sand),T.WaterColor,T.WaterTransparency,T:GetMaterialColor(M.Rock)} T:SetMaterialColor(M.Grass,Color3.fromRGB(88,138,58)) T:SetMaterialColor(M.Sand,Color3.fromRGB(236,218,178)) T:SetMaterialColor(M.Rock,Color3.fromRGB(104,100,92)) T.WaterColor=Color3.fromRGB(24,148,166) T.WaterTransparency=.62
            elseif K.was then T:SetMaterialColor(M.Grass,K.was[1]) T:SetMaterialColor(M.Sand,K.was[2]) T.WaterColor=K.was[3] T.WaterTransparency=K.was[4] T:SetMaterialColor(M.Rock,K.was[5]) end end)
    end K.coloured=coloured
    local frame=0
    function K.tick(dt)
        frame+=1 local cam=workspace.CurrentCamera.CFrame.Position local d=max(abs(cam.X-O.X)-1300,abs(cam.Z-O.Z)-500,0)
        if frame%15==0 then coloured(d<1700) if d<5200 and not built then built=true plan() end if K.host then local want=d<6500 and top or nil if K.host.Parent~=want then K.host.Parent=want end end end
        if #steps>0 and d<5200 and frame%2==0 then K.tries=(K.tries or 0)+1 local ok,done=pcall(steps[1]) if not ok then K.errors+=1 K.last=done table.remove(steps,1) warn("[NYD] solara: "..tostring(done)) elseif done then table.remove(steps,1) elseif K.tries>900 then table.remove(steps,1) else steps[#steps+1]=table.remove(steps,1) end end K.left=#steps
    end
    local on={} function on.coco() c.chime() c.say("КОКОСОВАЯ ВОДА","ЗДОРОВЬЕ ПОЛНОЕ",2.5,0x9BE36C) end function on.rest() c.chime() c.say("ВЫ ОТДОХНУЛИ","ЗДОРОВЬЕ ПОЛНОЕ",2.5,0x9BE36C) end
    task.spawn(function() net=c.store:WaitForChild("SolaraNet",60) K.net=net if net then net.OnClientEvent:Connect(function(op) if on[op] then on[op]() end end) end end)
    G.solara=K return K
end
Solara.LEAF={{{.1038,.4754,0},{.6568,.9586,.6961}},{{.3110,.4165,.0465},{.7256,.8654,.7009}}} -- tools/trees/palm.py prints them: middle and size of the two palms, one stud high
return Solara
