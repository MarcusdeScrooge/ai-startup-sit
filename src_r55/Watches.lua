-- R167. What one does with a watch besides buying it: the case of a collector with sixteen cushions (the phone, the shop), the wrist raised before the eyes with the
-- hour of the city on it, stones and polished metal that flash. Everything here only shows; what is owned and worn is decided by module Boutique on the server.
local Watches={}
local C,V,A=CFrame.new,Vector3.new,CFrame.Angles
local pi,sin,cos,rad,tan,exp,clamp,min,max=math.pi,math.sin,math.cos,math.rad,math.tan,math.exp,math.clamp,math.min,math.max
local function rgb(h) return Color3.fromRGB(math.floor(h/65536)%256,math.floor(h/256)%256,h%256) end
Watches.ORDER={"marine_black","cavalier","marine_royal","vertige","gmt_night","marine_gold","gmt_gold","palais","regatta","vivant","bastion","frost","orbita","voltage","spectrum","bastion_ice"}
-- a cushion of the case (tools/fashion/watchcase.py): .98 long, .84 high, .94 deep; twelve o'clock away from the one who looks
function Watches.cushion(i) local k=(i-1)%8 return CFrame.fromMatrix(V(-5.25+1.5*k,.46,i<=8 and -1.15 or 1.15),V(0,0,1),V(-1,0,0),V(0,-1,0)) end
-- a point of the picture of a small window: 0..1 from its left upper corner
function Watches.project(cf,fov,aspect,p) local q=cf:PointToObjectSpace(p) local d=-q.Z if d<.05 then return end local t=2*d*tan(rad(fov/2)) return .5+q.X/(t*aspect),.5-q.Y/t,d end
function Watches.client(c)
    local G,player,street,net=c.G,c.player,c.street,c.net
    local Boutique=c.Boutique local Run=game:GetService("RunService") local Sun=c.Sun
    local K={} local STAR="rbxassetid://"..tostring(Sun and Sun.RAYS or 0)
    local function hour() return G.light and G.light.hour and G.light.hour() or 12 end
    local function seconds() return os.date("*t").sec+os.clock()%1 end
    -- ---------- flashes: stars that come and go on stones and on the edge of polished metal
    local function points(model,n)
        local face,s=Boutique.face(model) if not face then return end
        return function() local a=math.random()*2*pi local r=n>0 and (math.random()<.75 and .41+.05*math.random() or .1+.2*math.random()) or .47 return face*V(cos(a)*r*s,sin(a)*r*s,(r>.38 and .27 or .2)*s) end
    end
    local function sparkle(view,camera,list,scale) -- list: {model,stones}; returns a function to call every frame
        local stars={}
        return function(now)
            local size=view.AbsoluteSize if size.X<4 or size.Y<4 then return end local aspect=size.X/size.Y
            for i,e in ipairs(list) do
                local want=e.gems>0 and math.ceil(e.gems*.6) or 1
                e.stars=e.stars or {}
                for k=1,want do
                    local q=e.stars[k] if not q then q={from=now+math.random()*(e.gems>0 and .7 or 2.5)} e.stars[k]=q end
                    if now>=q.from+(q.life or 0) and q.life then q.life=nil q.from=now+(e.gems>0 and math.random()*.5 or 1.2+math.random()*2) if q.ui then q.ui.Visible=false end
                    elseif now>=q.from then
                        if not q.life then q.life=.25+math.random()*.4 e.at=e.at or points(e.model,e.gems) if not e.at then return end q.p=e.at() q.turn=math.random()*90 q.big=.5+math.random()*.7
                            if not q.ui then local m=Instance.new("ImageLabel") m.Name="Glint" m.BackgroundTransparency=1 m.Image=STAR m.AnchorPoint=Vector2.new(.5,.5) m.ZIndex=3 m.Parent=view q.ui=m stars[#stars+1]=m end end
                        local x,y,d=Watches.project(camera.CFrame,camera.FieldOfView,aspect,q.p) local f=sin(clamp((now-q.from)/q.life,0,1)*pi)
                        if x then local w=scale*size.Y*q.big/(d*.63)*f q.ui.Visible=w>1 q.ui.Position=UDim2.fromScale(x,y) q.ui.Size=UDim2.fromOffset(w,w) q.ui.ImageTransparency=1-.95*f q.ui.Rotation=q.turn+f*18 else q.ui.Visible=false end
                    end
                end
            end
        end
    end
    -- the preview of the shop: running hands, a slow sway, flashes
    function K.stage(view,camera,model)
        local id=model:GetAttribute("BoutiqueItem") local meta=Boutique.WATCH[id] if not meta then return end
        local flash=sparkle(view,camera,{{model=model,gems=meta.gems}},.16)
        local link link=Run.Heartbeat:Connect(function()
            if not view.Parent or not model.Parent then link:Disconnect() return end
            Boutique.setTime(model,hour(),seconds()) flash(os.clock())
        end)
        return link
    end
    -- ---------- the wrist before the eyes
    local look
    K.POSE=A(0,0,0)
    local function drop() if look then look.model:Destroy() if look.r then c.Guns.drop(look.r) end look.host:Destroy() look=nil end end
    function K.looking() return look~=nil end
    function K.look(time_)
        local id=player:GetAttribute("BoutiqueWatch") if not id or id=="" then return false,"none" end
        if look then look.till=min(look.till,os.clock()+.01) return true end
        local shelf=game:GetService("ReplicatedStorage"):FindFirstChild("NYDAssets") if not shelf or not Boutique.watchData(id) then return false,"wait" end
        local character=player.Character local human=character and character:FindFirstChildOfClass("Humanoid") if street.on and human then human:UnequipTools() end
        local host=Instance.new("Folder") host.Name="NYDWristLook" host.Parent=workspace
        local list=c.Guns.hand(shelf,"handL",C(),3) local cuff=V(-.2,-.1,.41) for _,q in ipairs(list) do if q.src.Name:find("cuff",1,true) then cuff=q.cf.Position/3 end end
        local r=#list>0 and c.Guns.spawn(list,host) or nil
        -- the arm of the kit runs along z with the hand at -z; the watch sits on the sleeve: y to the elbow, the face to the back of the hand
        local out=K.OUT or V(-1,.1,0) out=out.Unit local axis=V(0,0,1) local at=CFrame.fromMatrix(cuff*3,axis:Cross(-out).Unit,axis,-out)
        local model=Boutique.watch(host,id,at,.224*3,.224*3,nil,nil,"cuff") if not model then if r then c.Guns.drop(r) end host:Destroy() return false,"wait" end
        local gems=Boutique.WATCH[id].gems local spark
        if gems>0 and (Sun and Sun.RAYS or 0)>0 then
            local p=Instance.new("Part") p.Name="Stones" p.Size=V(.46,.46,.06) p.Transparency=1 p.Anchored=true p.CanCollide=false p.CanQuery=false p.CanTouch=false p.Parent=host
            local e=Instance.new("ParticleEmitter") e.Texture=STAR e.Rate=gems*2.2 e.Lifetime=NumberRange.new(.18,.5) e.Speed=NumberRange.new(0) e.LockedToPart=true e.LightEmission=1 e.Rotation=NumberRange.new(0,360)
            e.Size=NumberSequence.new({NumberSequenceKeypoint.new(0,0),NumberSequenceKeypoint.new(.5,.16,.07),NumberSequenceKeypoint.new(1,0)}) e.Parent=p spark=p
        end
        look={id=id,host=host,r=r,model=model,inv=at:Inverse(),t0=os.clock(),till=os.clock()+(time_ or 4.2),spark=spark,rel=at:ToObjectSpace(model:GetPivot())}
        if c.sound then pcall(c.sound) end
        return true
    end
    -- called when the camera of this frame stands
    function K.frame(camera)
        if not look then return end
        local now=os.clock() local id=player:GetAttribute("BoutiqueWatch")
        if id~=look.id or now>look.till+.3 or street.menu or player:GetAttribute("InJail") then drop() return end
        local up=1-(1-clamp((now-look.t0)/.42,0,1))^3 local down=clamp((now-look.till)/.3,0,1) local k=up*(1-down*down)
        local f=tan(rad(35))/tan(rad(camera.FieldOfView/2)) local t=now-look.t0
        -- where the watch is in the eyes: y to the elbow (left), the face to the eyes, a little tilted so that light runs over the metal
        local pose=CFrame.fromMatrix(V(-.04,-.16,-1.45*f),V(0,-.95,.31),V(-1,0,0),V(0,-.31,-.95))
        local base=camera.CFrame*C(-.5*(1-k),-1.5*(1-k)+sin(t*1.3)*.008,0)*A(-.5*(1-k),0,.35*(1-k))*pose*A(sin(t*1.15)*.07,sin(t*.8)*.10,0)
        local hand=base*look.inv if look.r then c.Guns.put(look.r,hand) end
        look.model:PivotTo(base*look.rel) Boutique.setTime(look.model,hour(),seconds())
        if look.spark then look.spark.CFrame=look.model:GetPivot()*C(0,0,.18) end
    end
    -- ---------- the case
    local gui,data,chosen,pan,eye,models,parts,busy=nil,nil,nil,0,nil,{},{},false
    local function price(n) return "$"..(tostring(math.floor(n)):reverse():gsub("(%d%d%d)","%1,"):reverse():gsub("^,","")) end
    function K.isOpen() return gui~=nil end
    function K.close() if gui then gui:Destroy() gui=nil models={} street.menu=false street.clearInput() end end
    local ask
    local function shut(after) K.close() if after then after() end end
    function K.open()
        if gui or busy or street.menu then return false end
        busy=true local ok,res=pcall(function() return net:InvokeServer("case","time") end) busy=false
        if not ok or type(res)~="table" or gui or street.menu then return false end
        data=res chosen=nil pan=0 eye=nil models={} street.menu=true street.clearInput() if street.hidePicker then street.hidePicker() end
        gui=Instance.new("ScreenGui") gui.Name="NYDWatchCase" gui.DisplayOrder=122 gui.ResetOnSpawn=false gui.IgnoreGuiInset=true gui.Parent=player:WaitForChild("PlayerGui")
        local vp=c.camera().ViewportSize local U=clamp(min(vp.X,vp.Y)/390,.8,1.6)
        local function put(class,parent,name,pos,size,bg) local f=Instance.new(class) f.Name=name f.BorderSizePixel=0 f.Position=pos f.Size=size if bg then f.BackgroundColor3=rgb(bg) else f.BackgroundTransparency=1 end f.Parent=parent return f end
        local function label(parent,name,msg,pos,size,pt,color,font,align) local t=put("TextLabel",parent,name,pos,size) t.Text=msg t.TextSize=pt*U t.TextColor3=rgb(color) t.Font=font or Enum.Font.GothamMedium t.TextXAlignment=align or Enum.TextXAlignment.Left t.TextWrapped=true t.ZIndex=5 return t end
        local function key(parent,name,msg,pos,size,bg,fg,fn) local b=put("TextButton",parent,name,pos,size,bg) b.Text=msg b.TextSize=14*U b.TextColor3=rgb(fg) b.Font=Enum.Font.GothamBlack b.ZIndex=6 b.Selectable=false local r=Instance.new("UICorner") r.CornerRadius=UDim.new(0,11*U) r.Parent=b b.Activated:Connect(fn) return b end
        local back=put("Frame",gui,"Back",UDim2.new(),UDim2.fromScale(1,1),0x0B0808) back.Active=true
        local view=put("ViewportFrame",back,"Case",UDim2.new(),UDim2.fromScale(1,1)) view.Ambient=rgb(0xDCD6CE) view.LightColor=rgb(0x5A5348) view.LightDirection=V(.3,-1,-.5)
        local camera=Instance.new("Camera") camera.FieldOfView=35 camera.Parent=view view.CurrentCamera=camera local world=Instance.new("WorldModel") world.Parent=view
        local shelf=game:GetService("ReplicatedStorage"):FindFirstChild("NYDAssets") local box=shelf and shelf:FindFirstChild("r167_watchcase") if box then c.Rooms.dress(world,box,C()) end
        local flashes={}
        local function stand(i,fine) local id=Watches.ORDER[i] if models[i] then models[i]:Destroy() models[i]=nil end if data.owned[id] then models[i]=Boutique.watch(world,id,Watches.cushion(i),1.2,1.08,nil,not fine) end end
        local flash local function fill() flashes={} for i=1,16 do if models[i] then flashes[#flashes+1]={model=models[i],gems=Boutique.WATCH[Watches.ORDER[i]].gems} end end for _,x in ipairs(view:GetChildren()) do if x.Name=="Glint" then x:Destroy() end end flash=sparkle(view,camera,flashes,.085) end
        local own,worth=0,0 for i,id in ipairs(Watches.ORDER) do if data.owned[id] then own+=1 worth+=Boutique.byID[id].price end stand(i) end fill()
        local left=UDim2.new(0,20*U,0,46*U)
        label(back,"Title","КОЛЛЕКЦИЯ ЧАСОВ",left,UDim2.new(1,-120*U,0,28*U),22,0xF2D9A0,Enum.Font.GothamBlack)
        local sub=label(back,"Sum",own.." из 16   •   "..price(worth),UDim2.new(0,20*U,0,74*U),UDim2.new(1,-120*U,0,20*U),14,0xC9BFB2)
        key(back,"Close","×",UDim2.new(1,-62*U,0,46*U),UDim2.fromOffset(44*U,44*U),0x241A18,0xFFFFFF,K.close).TextSize=26*U
        local foot=put("Frame",back,"Foot",UDim2.new(0,0,1,-128*U),UDim2.new(1,0,0,128*U)) foot.ZIndex=4
        local draw
        local function pick(i) local old=chosen chosen=i if old and old~=i and models[old] then stand(old) end if i and i~=old then stand(i,true) end fill() draw() end
        local function wear() local id=Watches.ORDER[chosen] busy=true local ok_,r=pcall(function() return net:InvokeServer("wear","time",id) end) busy=false if gui and ok_ and type(r)=="table" then data=r draw() end end
        draw=function()
            foot:ClearAllChildren() local W=UDim2.new(1,-40*U,0,44*U)
            if not chosen then
                label(foot,"Hint",own==0 and "Здесь лягут ваши часы. Первые продаются в магазине CORONEX" or "Нажмите на часы, чтобы рассмотреть их. Коробку можно двигать пальцем",UDim2.new(0,20*U,0,18*U),UDim2.new(1,-40*U,0,40*U),14,0xC9BFB2,nil,Enum.TextXAlignment.Center)
                key(foot,"Shop",own==16 and "ВСЯ КОЛЛЕКЦИЯ СОБРАНА" or "МАГАЗИН НА КАРТЕ",UDim2.new(.5,-120*U,0,66*U),UDim2.fromOffset(240*U,44*U),own==16 and 0x3A2A1E or 0xE0BB74,own==16 and 0xF2D9A0 or 0x1A120C,function() if own<16 then shut(c.shop) end end) return
            end
            local i=Boutique.byID[Watches.ORDER[chosen]] local have,on=data.owned[i.id],data.active==i.id
            label(foot,"Name",i.title:match("/ (.+)$") or i.title,UDim2.new(0,20*U,0,0),UDim2.new(1,-40*U,0,24*U),18,0xFFFFFF,Enum.Font.GothamBlack) label(foot,"Price",price(i.price),UDim2.new(0,20*U,0,0),UDim2.new(1,-40*U,0,24*U),17,0xE0BB74,Enum.Font.GothamBlack,Enum.TextXAlignment.Right)
            label(foot,"Text",i.desc,UDim2.new(0,20*U,0,25*U),UDim2.new(1,-40*U,0,34*U),13,0xC9BFB2).TextYAlignment=Enum.TextYAlignment.Top
            key(foot,"All","ВСЕ",UDim2.new(0,20*U,0,66*U),UDim2.fromOffset(64*U,44*U),0x241A18,0xFFFFFF,function() pick(nil) end)
            if not have then key(foot,"Shop","МАГАЗИН НА КАРТЕ",UDim2.new(0,92*U,0,66*U),UDim2.new(1,-112*U,0,44*U),0xE0BB74,0x1A120C,function() shut(c.shop) end)
            else
                key(foot,"Wear",on and "СНЯТЬ" or "НАДЕТЬ",UDim2.new(0,92*U,0,66*U),UDim2.new(.5,-60*U,0,44*U),on and 0x3A2A1E or 0xE0BB74,on and 0xFFFFFF or 0x1A120C,function() if not busy then wear() end end)
                key(foot,"Look","НА РУКЕ",UDim2.new(.5,40*U,0,66*U),UDim2.new(.5,-60*U,0,44*U),0x3A2A1E,0xF2D9A0,function()
                    if busy then return end if data.active~=i.id then wear() end
                    shut(function() task.spawn(function() for _=1,20 do if player:GetAttribute("BoutiqueWatch")==i.id then break end task.wait(.1) end K.look(5) end) end)
                end)
            end
        end
        draw() K.pick=pick
        -- finger or mouse: a short touch chooses, a long way moves the box
        local from,start,moved
        local function begin(o) if o.UserInputType==Enum.UserInputType.MouseButton1 or o.UserInputType==Enum.UserInputType.Touch then from,start,moved=o.Position,pan,false end end
        local function move(o) if from and (o.UserInputType==Enum.UserInputType.MouseMovement or o.UserInputType==Enum.UserInputType.Touch) then local d=o.Position-from if d.Magnitude>10 then moved=true end if moved and not chosen and eye then pan=clamp(start-d.X/max(view.AbsoluteSize.Y,1)*eye.d*.63,-K.room,K.room) end end end
        local function finish(o) if not from then return end local was=from from=nil if moved or o.UserInputType~=Enum.UserInputType.MouseButton1 and o.UserInputType~=Enum.UserInputType.Touch then return end
            local size=view.AbsoluteSize local best,near=nil,62*U
            for i=1,16 do local x,y=Watches.project(camera.CFrame,35,size.X/size.Y,Watches.cushion(i).Position+V(0,.5,0)) if x then local m=(Vector2.new(x*size.X,y*size.Y)-Vector2.new(was.X-view.AbsolutePosition.X,was.Y-view.AbsolutePosition.Y)).Magnitude if m<near then best,near=i,m end end end
            if best then pick(best) elseif chosen then pick(nil) end end
        view.Active=true view.InputBegan:Connect(begin) view.InputChanged:Connect(move) view.InputEnded:Connect(finish)
        local mine=gui K.room=0
        local link link=Run.RenderStepped:Connect(function(dt)
            if gui~=mine then link:Disconnect() return end
            local size=view.AbsoluteSize if size.X<4 or size.Y<4 then return end local aspect=size.X/size.Y
            local at,dir,d
            if chosen then at=Watches.cushion(chosen).Position+V(0,.42,0) local t=os.clock() dir=V(sin(t*.5)*.34,1,.62+.1*sin(t*.37)).Unit d=1.35/(.63*min(1,aspect)) at+=V(0,0,.12*d*.3)
            else local wide=max(5.6,min(14.4,8.4*aspect)) K.room=max(0,7.2-wide/2) pan=clamp(pan,-K.room,K.room) at,dir,d=V(pan,-.1,.35),V(0,.80,.62).Unit,wide/(.63*aspect) end
            local goal={at=at,dir=dir,d=d} if not eye then eye={at=at,dir=dir,d=d*1.25} end
            local k=1-exp(-min(dt,.1)*(chosen and 6 or 7)) eye.at=eye.at:Lerp(goal.at,k) eye.dir=eye.dir:Lerp(goal.dir,k).Unit eye.d+=(goal.d-eye.d)*k
            camera.CFrame=C(eye.at+eye.dir*eye.d,eye.at)
            local h,s=hour(),seconds() if chosen and models[chosen] then Boutique.setTime(models[chosen],h,s) elseif (K.turned or 0)<os.clock() then K.turned=os.clock()+1 for _,m in pairs(models) do Boutique.setTime(m,h,s) end end
            if flash then flash(os.clock()) end
        end)
        return true
    end
    G.watches=K return K
end
return Watches
