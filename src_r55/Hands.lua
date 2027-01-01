-- R169. Two hands for close work before the eyes: they reach for a thing in the world, hold it and let go (a pump, a boot, a crate, the door of a truck).
-- The gloves are those of the first person (kit g59_kit); on the left sleeve sits the watch one wears. Only pictures: no body, nothing solid.
local Hands={}
local C,V,A=CFrame.new,Vector3.new,CFrame.Angles
local min,max,exp,clamp=math.min,math.max,math.exp,math.clamp
-- the shoulder a hand comes from, in the eyes of the one who looks
Hands.FROM={L=V(-.95,-2.7,.3),R=V(1.0,-2.2,.4)}
-- R169: our own sounds of such work, one file (tools/rooms/work_sound.py): where each begins and how long it is
Hands.BANK=136259966525591 -- audio/r169_work.ogg
Hands.CLIP={pump={0,3},key={3.3,.12},lift={3.6,.36},cap={4.2,.95},clack={5.5,.25},open={6,.55},shut={6.8,.6},bolt={7.6,2.7},zip={10.5,.65},bag={11.4,.55},box={12.2,.6},boot={13.1,.75},lid={14.1,.6},find={15,.95}}
function Hands.play(G,name,parent,vol,loop)
    local q=Hands.CLIP[name] if G.muted or not q or Hands.BANK<=0 or not parent then return end
    local s=Instance.new("Sound") s.Name="Work_"..name s.SoundId="rbxassetid://"..string.format("%.0f",Hands.BANK) s.Volume=vol or .5 s.Looped=loop==true s.RollOffMinDistance=8 s.RollOffMaxDistance=110 s.Parent=parent
    local function go() local z=NumberRange.new(q[1],q[1]+q[2]) if loop then s.LoopRegion=z end s.PlaybackRegion=z s.PlaybackRegionsEnabled=true s:Play() end
    if s.IsLoaded then go() else s.Loaded:Once(function() if s.Parent then go() end end) end
    if not loop then game:GetService("Debris"):AddItem(s,q[2]+4) end return s
end
-- c: Guns,Boutique,player,G
function Hands.client(c)
    local K={arms={},scale=1.75} local pi=math.pi
    local host function c.G.work(name,parent,vol,loop) return Hands.play(c.G,name,parent,vol,loop) end
    local function shelf() return game:GetService("ReplicatedStorage"):FindFirstChild("NYDAssets") end
    local function make(side)
        local s=shelf() if not s then return end if not host then host=Instance.new("Folder") host.Name="NYDHands" host.Parent=workspace end
        local list=c.Guns.hand(s,"hand"..side,C(),K.scale) if #list==0 then return end
        local a={side=side,r=c.Guns.spawn(list,host),grip=nil}
        if side=="L" then local id=c.player:GetAttribute("BoutiqueWatch") if id and id~="" and c.Boutique.watchData(id) then
            local cuff=V(-.2,-.1,.41)*K.scale for _,q in ipairs(list) do if q.src.Name:find("cuff",1,true) then cuff=q.cf.Position end end
            local out,axis=V(-1,.1,0).Unit,V(0,0,1) a.at=CFrame.fromMatrix(cuff,axis:Cross(-out).Unit,axis,-out) a.watch=c.Boutique.watch(host,id,a.at,.224*K.scale,.224*K.scale,nil,nil,"cuff")
            if a.watch then a.rel=a.at:ToObjectSpace(a.watch:GetPivot()) end
        end end
        K.arms[side]=a return a
    end
    function K.drop(side) for s,a in pairs(K.arms) do if not side or s==side then c.Guns.drop(a.r) if a.watch then a.watch:Destroy() end K.arms[s]=nil end end if not next(K.arms) and host then host:Destroy() host=nil end end
    -- at: where the palm is (world), eyes: the camera; roll: how the wrist is turned; k 0..1: how far it has come out of the sleeve of the picture
    function K.hold(side,eyes,at,roll,k)
        local a=K.arms[side] or make(side) if not a then return end
        local shoulder=eyes*Hands.FROM[side] k=k or 1 local p=shoulder:Lerp(at,.25+.75*k) if k<1 then p-=eyes.UpVector*(1-k)*.9 end
        local look=p-shoulder if look.Magnitude<.05 then look=eyes.LookVector end
        local cf=CFrame.lookAt(p,p+look,eyes.UpVector)*A(0,0,roll or 0) a.cf=cf c.Guns.put(a.r,cf) if a.watch then a.watch:PivotTo(cf*a.at*a.rel) end
        return cf
    end
    function K.count() local n=0 for _ in pairs(K.arms) do n+=1 end return n end
    c.G.hands=K return K
end
return Hands
