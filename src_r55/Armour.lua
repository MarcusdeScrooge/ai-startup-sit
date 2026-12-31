-- R89. What one can take from the special squad and the army: the armoured car (kit "bastion") and the carrier with eight wheels
-- (kit "btr"). The turret of the own carrier follows the look of the camera; its gun is fired by the server like every other rocket
-- (Server: Atelier.launch), the device only sends the point it aims at.
local Armour={}
local V,C,A=Vector3.new,CFrame.new,CFrame.Angles
local pi,abs,min,max,clamp=math.pi,math.abs,math.min,math.max,math.clamp
-- the shell: heavy, nearly flat, slow to load
Armour.GUN={title="ПУШКА БТР",damage=210,arc=640,drop=11,radius=15,range=620,zero=0,rest=2.2}
Armour.REACH=520
Armour.PIVOT=V(0,6.52,-3.06) -- of the turret in the car's own frame (the file of R68 stands .46 further back)
Armour.TRUNNION=V(0,6.52,-4.05)
Armour.MUZZLE=9.4 -- from the trunnion to the end of the barrel
Armour.LOW,Armour.HIGH=-.16,.55
-- the boards on the sides: what is written, where (frame: the car, nose to -Z)
local BOARD={swat={text="S.W.A.T.",color=Color3.fromRGB(236,240,244)},army={text="АРМИЯ",color=Color3.fromRGB(226,226,204)},cash={text="IRONSIDE",color=Color3.fromRGB(240,226,188),at={4.29,5.7,4.4},size={1.5,7.6}}}
function Armour.boards(model,frame,kind)
    local b=BOARD[kind] if not b then return end
    for _,q in ipairs({-1,1}) do
        local p=Instance.new("Part") p.Name="Board" p.Size=b.size and V(.04,b.size[1],b.size[2]) or V(.04,1.05,4.1) p.Transparency=1 p.Anchored=true p.CanCollide=false p.CanQuery=false p.CanTouch=false p.CastShadow=false
        p.CFrame=b.at and frame*C(q*b.at[1],b.at[2],b.at[3]) or frame*C(q*3.8,5.05,7.1) p.Parent=model
        local g=Instance.new("SurfaceGui") g.Face=q<0 and Enum.NormalId.Left or Enum.NormalId.Right g.LightInfluence=.9 g.SizingMode=Enum.SurfaceGuiSizingMode.PixelsPerStud g.PixelsPerStud=40 g.Parent=p
        local t=Instance.new("TextLabel") t.Size=UDim2.fromScale(1,1) t.BackgroundTransparency=1 t.Font=Enum.Font.GothamBlack t.TextScaled=true t.Text=b.text t.TextColor3=b.color t.Parent=g
    end
end
-- how much of a blow reaches the crew: 1 for ordinary cars
function Armour.share(m) return m and m.armour or 1 end
-- turn and lift of the gun towards a point given in the car's frame
function Armour.angles(p)
    local d=p-Armour.TRUNNION*V(1,1,0)-V(0,0,Armour.PIVOT.Z)
    return math.atan2(-d.X,-d.Z),clamp(math.atan2(d.Y,max(1,math.sqrt(d.X*d.X+d.Z*d.Z))),Armour.LOW,Armour.HIGH)
end
-- ===================================================================== server
-- c: rootOf,carAt,motor(p) -> entry of Motors of the car the player drives, launch(p,c,k,w,origin,dir,params), stars
function Armour.server(c)
    local S={} local last=setmetatable({},{__mode="k"})
    function S.fire(p,aim)
        if typeof(aim)~="Vector3" or aim~=aim or p:GetAttribute("OnFoot") or p:GetAttribute("InParking") or p:GetAttribute("InApartment") then return false end
        local m,at=c.motor(p),c.carAt[p]
        if not m or not m.cannon or not at then return false end
        local t=os.clock() if t-(last[p] or -9)<Armour.GUN.rest-.15 then return false end
        local from=at+V(0,Armour.TRUNNION.Y,0) local d=aim-from
        if d.Magnitude<4 or d.Magnitude>Armour.REACH*2 then return false end
        local flat=V(d.X,0,d.Z) if flat.Magnitude<.5 then return false end
        local lift=clamp(math.atan2(d.Y,flat.Magnitude),Armour.LOW-.06,Armour.HIGH+.06)
        local dir=(flat.Unit*math.cos(lift)+V(0,math.sin(lift),0)).Unit
        last[p]=t
        local params=RaycastParams.new() params.FilterDescendantsInstances={p.Character} params.RespectCanCollide=true
        local wall=workspace:Raycast(from,dir*Armour.MUZZLE,params) -- the barrel in a wall: the shell goes off right there
        c.launch(p,nil,"rocket",Armour.GUN,wall and wall.Position-dir*.6 or from+dir*Armour.MUZZLE,dir,params)
        return true
    end
    game:GetService("Players").PlayerRemoving:Connect(function(p) last[p]=nil end)
    return S
end
-- ===================================================================== client
-- c: G,street,camera,player,foot (remote),sound,car() -> v,rig,spec, garage(), say(text,t)
function Armour.client(c)
    local K={yaw=0,pitch=0,at=-9,recoil=0,parts={}} local G,street=c.G,c.street
    local store=game:GetService("ReplicatedStorage")
    local ring,dot
    local function mark()
        if ring then return end
        local g=Instance.new("ScreenGui") g.Name="NYDCannon" g.ResetOnSpawn=false g.IgnoreGuiInset=true g.DisplayOrder=4 g.Parent=c.player:WaitForChild("PlayerGui")
        ring=Instance.new("Frame") ring.AnchorPoint=Vector2.new(.5,.5) ring.Size=UDim2.fromOffset(38,38) ring.BackgroundTransparency=1 ring.Parent=g
        local u=Instance.new("UICorner") u.CornerRadius=UDim.new(1,0) u.Parent=ring local s=Instance.new("UIStroke") s.Name="Edge" s.Thickness=2.5 s.Color=Color3.fromRGB(255,214,120) s.Parent=ring
        dot=Instance.new("Frame") dot.AnchorPoint=Vector2.new(.5,.5) dot.Position=UDim2.fromScale(.5,.5) dot.Size=UDim2.fromOffset(5,5) dot.BackgroundColor3=Color3.fromRGB(255,214,120) dot.BorderSizePixel=0 dot.Parent=ring local r=u:Clone() r.Parent=dot
        K.gui=g
    end
    local function strip() for _,q in ipairs(K.parts) do q.p:Destroy() end table.clear(K.parts) K.on=nil if K.gui then K.gui:Destroy() K.gui=nil ring=nil end end
    local function build(rig,spec)
        local shelf=store:FindFirstChild("NYDAssets") local src=shelf and shelf:FindFirstChild("r68_tank") local ref=src and src:FindFirstChild("REF",true) if not ref then return end
        strip() local k=.2/ref.Size.Y local paint=G.color(spec.paint)
        for _,o in ipairs(src:GetDescendants()) do if o:IsA("MeshPart") and (o.Name=="Turret" or o.Name=="Gun" or o.Name=="Sight") then
            local p=o:Clone() p.Size=o.Size*k p.Color=o.Name=="Turret" and paint or Color3.fromRGB(48,51,42) p.Material=Enum.Material.Metal p.Reflectance=.02
            p.Anchored=true p.CanCollide=false p.CanTouch=false p.CanQuery=false p.DoubleSided=true p.Parent=rig.body
            K.parts[#K.parts+1]={p=p,cf=C((o.Position-ref.Position)*k+V(0,0,-.46))*o.CFrame.Rotation,gun=o.Name=="Gun"}
        end end
        K.on=rig.body if G.glideForget then G.glideForget(rig.body) end
        return #K.parts>0
    end
    -- where the look ends: a police vehicle close to the line of sight wins, then whatever stands in the way, then the open distance
    function K.look(v,body)
        local cam=c.camera.CFrame local look=cam.LookVector
        local flat=V(look.X,0,look.Z) flat=flat.Magnitude>.05 and flat.Unit or body.LookVector
        local lift=clamp(math.asin(clamp(look.Y,-1,1))+.17,Armour.LOW,Armour.HIGH) local dir=(flat+V(0,math.tan(lift),0)).Unit
        local from=body*Armour.TRUNNION local best,bk
        local function try(p,wide) local d=p-from local l=d.Magnitude if l<12 or l>330 then return end local a=math.acos(clamp(V(d.X,0,d.Z).Unit:Dot(flat),-1,1)) if a<(wide or .16) and (not bk or a*l^.5<bk) then best,bk=p,a*l^.5 end end
        for _,k in ipairs(street.cops or {}) do if not k.dead and k.v then try(V(k.v.x,(k.v.y or 0)+2.4,k.v.z)+(k.v.speed and V(math.sin(k.v.yaw),0,-math.cos(k.v.yaw))*(k.v.speed*.28*((V(k.v.x,0,k.v.z)-V(from.X,0,from.Z)).Magnitude/640)) or V(0,0,0))) end end
        local f=street.force for _,n in ipairs({"tank","tank2","air"}) do local u=f and f[n] if u and not u.down and u.frame then try(u.frame.Position+V(0,n=="air" and 0 or 4,0),n=="air" and .3) end end
        if best then return best,true end
        local ray=RaycastParams.new() ray.FilterDescendantsInstances={K.on,c.player.Character,street.vehicles} ray.RespectCanCollide=false
        local hit=workspace:Raycast(from+dir*Armour.MUZZLE,dir*Armour.REACH,ray)
        return hit and hit.Position or from+dir*Armour.REACH,false
    end
    function K.ready() return os.clock()-K.at>=Armour.GUN.rest end
    function K.fire()
        if not K.on or not K.aim or not K.ready() then return false end
        K.at=os.clock() K.recoil=1 c.foot:FireServer("cannon",K.aim)
        return true
    end
    function K.tick(dt)
        local v,rig,spec=c.car() local live=spec and spec.cannon and rig and rig.body and rig.body.PrimaryPart and not c.garage() and not c.player:GetAttribute("OnFoot")
        if not live then if K.on then strip() end return end
        if K.on~=rig.body and not build(rig,spec) then return end
        local body=rig.body.PrimaryPart.CFrame
        local aim,locked=K.look(v,body) K.aim,K.locked=aim,locked
        local yaw,pitch=Armour.angles(body:PointToObjectSpace(aim))
        local d=(yaw-K.yaw+pi)%(2*pi)-pi K.yaw+=clamp(d,-dt*2.6,dt*2.6) K.pitch+=(pitch-K.pitch)*(1-math.exp(-dt*7)) K.recoil*=math.exp(-dt*5)
        local tur=C(Armour.PIVOT)*A(0,K.yaw,0)*C(-Armour.PIVOT) local gun=tur*C(Armour.TRUNNION)*A(K.pitch,0,0)*C(-Armour.TRUNNION)*C(0,0,K.recoil*1.3)
        for _,q in ipairs(K.parts) do q.p.CFrame=body*(q.gun and gun or tur)*q.cf end
        mark() local s,seen=c.camera:WorldToViewportPoint(aim) ring.Visible=seen and s.Z>0 ring.Position=UDim2.fromOffset(s.X,s.Y)
        local ok=K.ready() local col=locked and Color3.fromRGB(255,86,64) or Color3.fromRGB(255,214,120) ring.Edge.Color=col dot.BackgroundColor3=col ring.Edge.Transparency=ok and 0 or .6 dot.Visible=ok
    end
    K.strip=strip
    return K
end
return Armour
