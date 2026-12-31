-- R78. Showrooms with people in them: cars and helicopters stand still in one row, a seller walks up to the visitor, tells what
-- he is looking at and sells it. The hall itself is built by Estate (cars) and Airport (helicopters); money and ownership stay
-- with the server (Estate ops.dealer, Copter S.buy). Everything here is only on the player's own device.
local Show={}
local V,C,A=Vector3.new,CFrame.new,CFrame.Angles
local pi,sin,cos,abs,min,max,clamp,floor=math.pi,math.sin,math.cos,math.abs,math.min,math.max,math.clamp,math.floor
Show.STEP,Show.TURN,Show.DEPTH=16.6,.4,17 -- studs between two cars, how far each is turned, how deep in the hall the row stands
Show.LANE=2.5 -- in front of the noses: the way of the sellers
Show.HOMES={V(-36,.55,-11.5),V(36,.55,-11.5),V(-10,.55,-28)}
Show.MOST=12 -- R101, R150: so many cars stand in one hall; from the ninth on they stand closer
function Show.step(n) return n>8 and 8*Show.STEP/n or Show.STEP end
function Show.place(k,n,step) return C((k-(n+1)/2)*(step or Show.step(n)),0,Show.DEPTH)*A(0,Show.TURN,0) end
-- where a seller stands beside thing k: at its front corner, on the side away from the panel
function Show.spot(at,half,step) if step and step<12 then return (at*C(-(half.X+1.4),0,-(half.Z+.3))).Position end return (at*C(-(half.X+1.9),0,-(half.Z-1.5))).Position end -- R150: in a close row he stays at the nose
-- the way over the floor, in the hall's own measure: back to the lane, along it, up to the goal
function Show.way(a,b,lane)
    local t={} if (a-b).Magnitude<.2 then return t end
    if abs(a.X-b.X)>1.2 then if abs(a.Z-lane)>.5 then t[#t+1]=V(a.X,a.Y,lane) end t[#t+1]=V(b.X,b.Y,lane) end
    t[#t+1]=b return t
end
Show.WORDS={
    hello={"Добрый день! Проходите, смотрите.","Здравствуйте. Что будем искать сегодня?","Рады видеть. Все машины на ходу."},
    look={"Отличный выбор: %s.","%s. Документы готовы, ключи у меня.","%s. Можно забрать прямо сейчас."},
    mine="Эта уже ваша. Подать ко входу?",cash="Чуть-чуть не хватает. Подождём вас.",sold="Поздравляю! Ключи и документы ваши.",
    stars="С розыском не обслуживаем. Сначала оторвитесь от полиции.",temporary="Покупки сейчас не сохраняются. Зайдите чуть позже.",
    wait="Машина ещё в пути, загружаем. Минуту.",fail="Не получилось оформить. Попробуем ещё раз?",out="Счастливого пути!",
}
-- c: G,R,player,street,freeze,Motors,Estate,net(),run,Atlas
function Show.client(c)
    local G,R,player,street=c.G,c.R,c.player,c.street
    local K={halls={}}
    local U,V2=UDim2.fromOffset,Vector2.new
    local ink,line,paper,dim,amber,green=0x0C1118,0x2B3645,0xF4F8FC,0x9DB0C2,0xFFB03A,0x37B26B
    local function rgb(h) return Color3.fromRGB(floor(h/65536)%256,floor(h/256)%256,h%256) end
    local function money(n) return "$"..tostring(floor(n)):reverse():gsub("(%d%d%d)","%1,"):reverse():gsub("^,","") end
    local function cash() return player:GetAttribute("Cash") or 0 end
    -- ================================================================ the halls
    for _,d in ipairs(R.dealers) do
        local stock=c.Estate.stock(c.Motors,d.class) local n=min(#stock,Show.MOST)
        local h={id=d.id,name=d.name,base=c.Estate.frame(R,d),W=d.open and c.Yard.W or 71,D=46,lane=Show.LANE,homes=d.open and c.Yard.HOMES or Show.HOMES,near=150,items={}} h.step=d.open and c.Yard.step(n) or Show.step(n)
        for k=1,n do local i=stock[k] local m=c.Motors[i]
            h.items[k]={i=i,at=C(0,(d.open and c.Yard.FLOOR or .55)+.1,0)*Show.place(k,n,d.open and c.Yard.step(n)),half=V(3.7,2.3,8.7),maker=m.title or "",name=m.series or m.name,kind=(m.kind:gsub("%s*/%s*","  •  ")),price=m.price,
                bars={{"СКОРОСТЬ",m.top.." км/ч",m.top/380},{"РАЗГОН",string.format("%.1f",clamp((m.accel or 40)/7.6,1,10)).." / 10",(m.accel or 40)/76},{"СЦЕПЛЕНИЕ",string.format("%.1f",clamp((m.grip or 1)*8,1,10)).." / 10",clamp((m.grip or 1)*.8,.1,1)}}}
        end
        function h.mine(k) return c.Motors[h.items[k].i].owned==true end
        function h.buy(k) c.net():FireServer("dealer",d.id,"buy",c.Motors[h.items[k].i].id) end
        function h.take(k) c.net():FireServer("dealer",d.id,"drive",c.Motors[h.items[k].i].id) end
        h.takeText="ВЫЕХАТЬ СЕЙЧАС" h.after="Стоит в вашем паркинге"
        K.halls[#K.halls+1]=h
    end
    function K.add(h) K.halls[#K.halls+1]=h end
    function K.hall(id) for _,h in ipairs(K.halls) do if h.id==id then return h end end end
    -- ================================================================ the sellers
    local folder=Instance.new("Folder") folder.Name="NYDSellers" folder.Parent=workspace
    local function source(i) local f=game:GetService("ReplicatedStorage"):FindFirstChild("NYDSellerCast") return f and f:FindFirstChild("Seller"..i) end
    local POSE={ -- joints: x forward and up, z out to the side
        rest={LeftShoulder={.42,-.42,.06},RightShoulder={.42,.42,-.06},LeftElbow={1.05,0,0},RightElbow={1.05,0,0}},
        talk={LeftShoulder={.35,-.4,.06},RightShoulder={.75,.1,.12},LeftElbow={1,0,0},RightElbow={1.15,0,0}},
        show={LeftShoulder={.4,-.4,.06},RightShoulder={.35,0,1.15},LeftElbow={1,0,0},RightElbow={.2,0,0}},
        wave={LeftShoulder={.1,0,-.08},RightShoulder={2.7,0,.3},LeftElbow={.15,0,0},RightElbow={.35,0,0}},
        walk={LeftShoulder={0,0,-.09},RightShoulder={0,0,.09},LeftElbow={.3,0,0},RightElbow={.3,0,0}},
    }
    local ARMS={"LeftShoulder","RightShoulder","LeftElbow","RightElbow"}
    local function make(h,i)
        local s={hall=h,i=i,home=h.homes[i],at=h.homes[i],yaw=0,step=0,pose="rest",arms={},way={},goal=nil}
        for _,n in ipairs(ARMS) do s.arms[n]=table.clone(POSE.rest[n]) end
        local p=Instance.new("Part") p.Name="Seller" p.Size=V(1,1,1) p.Transparency=1 p.Anchored=true p.CanCollide=false p.CanTouch=false p.CanQuery=false p.Parent=folder s.part=p
        local pr=Instance.new("ProximityPrompt") pr.Name="Talk" pr.Style=Enum.ProximityPromptStyle.Custom pr.ActionText="Поговорить" pr.ObjectText="Продавец  •  "..h.name pr.HoldDuration=0 pr.MaxActivationDistance=10 pr.RequiresLineOfSight=false
        pr.KeyboardKeyCode=Enum.KeyCode.E pr.GamepadKeyCode=Enum.KeyCode.ButtonY pr.Parent=p pr.Triggered:Connect(function() K.open(h,s.serve or h.closest or 1,s) end) s.prompt=pr
        local g=Instance.new("BillboardGui") g.Size=U(270,46) g.StudsOffsetWorldSpace=V(0,4.3,0) g.MaxDistance=46 g.LightInfluence=0 g.Enabled=false g.Parent=p
        local f=Instance.new("TextLabel") f.AnchorPoint=V2(.5,1) f.Position=UDim2.fromScale(.5,1) f.AutomaticSize=Enum.AutomaticSize.X f.Size=U(0,34) f.BackgroundColor3=rgb(ink) f.BackgroundTransparency=.14 f.BorderSizePixel=0 f.Font=Enum.Font.GothamBold f.TextSize=14 f.TextColor3=rgb(paper) f.Parent=g
        local u=Instance.new("UICorner") u.CornerRadius=UDim.new(0,12) u.Parent=f local q=Instance.new("UIPadding") q.PaddingLeft=UDim.new(0,12) q.PaddingRight=UDim.new(0,12) q.Parent=f
        s.bubble,s.words=g,f return s
    end
    local function say(s,text,t) s.words.Text=text s.bubble.Enabled=true s.quiet=os.clock()+(t or 4) end
    local function dress(s) -- a dark suit: a white shirt front, a tie in the colour of the house, a badge
        local torso for _,p in ipairs(s.rec.parts) do if p.Name=="UpperTorso" then torso=p end end if not torso then return end
        s.torso=torso s.cloth={}
        local function piece(x,y,z,w,h,d,color) local p=Instance.new("Part") p.Anchored=true p.CanCollide=false p.CanTouch=false p.CanQuery=false p.CastShadow=false p.Size=V(w,h,d) p.Color=rgb(color) p.Material=Enum.Material.SmoothPlastic p.Parent=s.rec.model s.cloth[#s.cloth+1]={p,C(x,y,z)} end
        local z=-torso.Size.Z/2 local top=torso.Size.Y/2
        piece(0,top-.5,z,.52,.98,.05,0xF4F5F6) piece(0,top-.52,z-.02,.15,.86,.05,s.hall.tie or 0x8C1D2C) piece(.55,top-.55,z,.3,.1,.05,0xD8B45A)
    end
    local function figure(s) -- the body comes when the hall is near and the people of the city are there
        if s.rec or not G.driverPool or os.clock()<(s.tryAt or 0) then return end
        s.tryAt=os.clock()+1.5 local src=source(s.i) if not src then return end
        if s.busy then return end s.busy=true -- R124: put together a little every frame, not all in one (6 ms)
        task.spawn(function() local ok,rec=pcall(G.driverPool.background,function(rest) return G.driverPool:figure(src,rest) end) s.busy=nil if ok and rec and not s.rec then s.rec=rec dress(s) rec.model.Name="Seller"..s.i rec.model.Parent=folder end end)
    end
    local function draw(s,dt,look)
        local go=s.moving and 1 or 0
        local want=POSE[s.moving and "walk" or s.pose] or POSE.rest
        local e=1-math.exp(-dt*9) s.mix=(s.mix or 0)+(go-(s.mix or 0))*e
        for _,n in ipairs(ARMS) do local a,b=s.arms[n],want[n] for j=1,3 do a[j]+=(b[j]-a[j])*e end end
        s.part.CFrame=s.hall.base*C(s.at)*C(0,3.2,0)
        if not s.rec then return end
        local w,m,t=s.step,s.mix,os.clock()+s.i*1.7 local br=sin(t*1.6)*.02
        local function arm(n,extra) local a=s.arms[n] return A(a[1]+(extra or 0)+br,a[2],a[3]) end
        local wave=s.pose=="wave" and not s.moving and sin(t*9)*.2 or 0
        G.driverPool:turn(s.rec,{Root=A(0,0,0),Waist=A(br-.03*m,m*sin(w)*.07+sin(t*.43)*.03*(1-m),0),Neck=A(-.02,(look or 0)+sin(t*.31)*.05,0),
            LeftHip=A(m*sin(w)*.52,0,0),RightHip=A(-m*sin(w)*.52,0,0),LeftKnee=A(-m*max(0,-cos(w))*.75,0,0),RightKnee=A(-m*max(0,cos(w))*.75,0,0),LeftAnkle=A(0,0,0),RightAnkle=A(0,0,0),
            LeftShoulder=arm("LeftShoulder",-m*sin(w)*.45),RightShoulder=arm("RightShoulder",m*sin(w)*.45)*A(0,0,wave),LeftElbow=arm("LeftElbow"),RightElbow=arm("RightElbow"),LeftWrist=A(0,0,0),RightWrist=A(0,0,0)})
        G.driverPool:set(s.rec,s.hall.base*C(s.at)*A(0,s.yaw,0)*C(0,s.rec.lift-m*abs(cos(w))*.09,0))
        for _,q in ipairs(s.cloth or {}) do q[1].CFrame=s.torso.CFrame*q[2] end
    end
    local function toward(s,goal) if s.goal and (s.goal-goal).Magnitude<.3 then return end s.goal=goal s.way=Show.way(s.at,goal,s.hall.lane) end
    local function face(s,p,dt) -- p in the hall's own measure
        local d=p-s.at if abs(d.X)+abs(d.Z)<.1 then return end
        local w=math.atan2(-d.X,-d.Z) local q=(w-s.yaw+pi)%(2*pi)-pi s.yaw+=q*(1-math.exp(-dt*8))
    end
    local function walk(s,dt)
        local left=(s.hall.pace or 9)*dt s.moving=#s.way>0
        while left>0 and #s.way>0 do
            local d=s.way[1]-s.at local l=d.Magnitude
            if l<=left then s.at=s.way[1] table.remove(s.way,1) left-=l s.step+=l*.62 else s.at+=d*(left/l) s.step+=left*.62 face(s,s.way[1],dt) left=0 end
        end
    end
    K.walk=walk
    local function drop(h) for _,s in ipairs(h.crew or {}) do if s.rec then s.rec.model:Destroy() end s.part:Destroy() end h.crew=nil h.met=nil end
    -- one visitor, one seller: he comes when the visitor stops at a car, and goes back when the visitor leaves
    local function serve(h,p,dt,inside)
        local best,bd
        if inside then for k,q in ipairs(h.items) do local d=p-q.at.Position d=V(d.X,0,d.Z).Magnitude-q.half.Z if not bd or d<bd then best,bd=k,d end end end
        h.closest=best if best and bd>7.5 then best=nil end
        if best~=h.eye then h.eye=best h.eyeAt=os.clock() end
        if inside and not h.met then h.met=true
            local s,sd for _,q in ipairs(h.crew) do local d=(q.at-p).Magnitude if not sd or d<sd then s,sd=q,d end end
            if s then s.pose="wave" s.poseTill=os.clock()+2.2 say(s,Show.WORDS.hello[math.random(#Show.WORDS.hello)]) end
        elseif not inside and h.met and os.clock()-(h.left or 0)>20 then h.met=nil end
        if inside then h.left=os.clock() end
        local now_
        for _,s in ipairs(h.crew) do if s.serve then now_=s end end
        if best and os.clock()-h.eyeAt>.55 and (not now_ or now_.serve~=best) then
            local s=now_
            if not s then local sd for _,q in ipairs(h.crew) do local d=(q.at-Show.spot(h.items[best].at,h.items[best].half,h.step)).Magnitude if not sd or d<sd then s,sd=q,d end end end
            if s then s.serve=best s.told=nil toward(s,Show.spot(h.items[best].at,h.items[best].half,h.step)*V(1,0,1)+V(0,s.home.Y,0)) end
        elseif now_ and not K.on and (not inside or not best and os.clock()-(h.eyeAt or 0)>9) then now_.serve=nil now_.told=nil toward(now_,now_.home) end
        for _,s in ipairs(h.crew) do
            walk(s,dt)
            local look=0
            if not s.moving then
                local near=inside and (p-s.at).Magnitude<30
                if K.on and K.on.hall==h and K.on.seller==s and K.eye then face(s,h.base:PointToObjectSpace(K.eye),dt)
                elseif near then face(s,p,dt) else face(s,s.at+V(0,0,-10),dt) end
                if s.serve and not s.told and not K.on then s.told=true local q=h.items[s.serve]
                    s.pose="show" s.poseTill=os.clock()+2.6 say(s,h.mine(s.serve) and (h.mineText or Show.WORDS.mine) or string.format(Show.WORDS.look[math.random(#Show.WORDS.look)],q.name),5) end
            end
            if s.poseTill and os.clock()>s.poseTill then s.poseTill=nil s.pose=s.serve and "talk" or "rest" elseif not s.poseTill and s.pose=="talk" and not s.serve then s.pose="rest" end
            if s.quiet and os.clock()>s.quiet then s.quiet=nil s.bubble.Enabled=false end
            draw(s,dt,look)
        end
    end
    -- ================================================================ the conversation: the camera goes to the car, a card beside it
    local gui=Instance.new("ScreenGui") gui.Name="NYDShowroom" gui.ResetOnSpawn=false gui.IgnoreGuiInset=true gui.DisplayOrder=62 gui.Enabled=false gui.ZIndexBehavior=Enum.ZIndexBehavior.Sibling gui.Parent=player:WaitForChild("PlayerGui")
    local base=Instance.new("Frame") base.BackgroundTransparency=1 base.Size=UDim2.fromScale(1,1) base.Parent=gui
    local scale=Instance.new("UIScale") scale.Parent=base
    local W,H,vert=1000,560,false
    local mid,black=Enum.TextXAlignment.Center,Enum.Font.GothamBlack
    local function box(parent,x,y,w,h,color,alpha,round,class)
        local q=Instance.new(class or "Frame") q.BorderSizePixel=0 q.Position=U(x,y) q.Size=U(w,h) q.BackgroundColor3=rgb(color or ink) q.BackgroundTransparency=alpha or 0
        if round then local u=Instance.new("UICorner") u.CornerRadius=UDim.new(0,round) u.Parent=q end q.Parent=parent return q
    end
    local function text(parent,x,y,w,h,msg,size,color,align,font)
        local t=box(parent,x,y,w,h,ink,1,nil,"TextLabel") t.Font=font or Enum.Font.GothamBold t.Text=msg t.TextSize=size t.TextColor3=rgb(color or paper) t.TextXAlignment=align or Enum.TextXAlignment.Left t.TextTruncate=Enum.TextTruncate.AtEnd return t
    end
    local function button(parent,x,y,w,h,msg,size,bg,fg,act)
        local b=box(parent,x,y,w,h,bg or line,0,12,"TextButton") b.Font=black b.Text=msg b.TextSize=size b.TextColor3=rgb(fg or paper) b.Selectable=false b.Activated:Connect(function() act() end) return b
    end
    local function screen()
        local s=workspace.CurrentCamera.ViewportSize vert=s.X<s.Y
        local k=clamp(vert and s.X/460 or min(s.X/1000,s.Y/500),.55,1.5)
        scale.Scale=k W,H=s.X/k,s.Y/k base.Size=UDim2.fromScale(1/k,1/k) K.size=s
    end
    local function paint_()
        local o=K.on if not o then return end
        screen() base:ClearAllChildren() scale=Instance.new("UIScale") scale.Scale=K.size.X/W scale.Parent=base
        local h=o.hall local q=h.items[o.k] local mine=h.mine(o.k)
        local cw=vert and W-20 or 372 local tones=h.colors and #h.colors or 0
        local ch=394+(tones>0 and 58 or 0) if not vert then ch=min(ch,H-24) end
        local p=box(base,vert and 10 or 20,vert and H-ch-16 or (H-ch)/2,cw,ch,ink,.07,20) p.Name="Card" p.Active=true
        text(p,20,14,cw-90,18,h.name,13,amber,nil,black)
        local x=button(p,cw-52,10,42,42,"",16,line,paper,function() K.close() end) x.Name="Close" c.Atlas.icon(x,"close",20,paper)
        local word=text(p,20,34,cw-84,36,"«"..(o.words or "").."»",13,dim) word.TextWrapped=true word.TextTruncate=Enum.TextTruncate.None word.TextYAlignment=Enum.TextYAlignment.Top word.Name="Words"
        text(p,20,74,cw-40,16,q.maker,13,dim) text(p,20,88,cw-40,32,q.name,26,paper,nil,black).Name="Title"
        local kind=text(p,20,120,cw-40,18,q.kind,12,dim) kind.TextScaled=false
        local y=146
        for i,b in ipairs(q.bars) do
            text(p,20,y,120,16,b[1],11,dim) text(p,cw-140,y,120,16,b[2],12,paper,Enum.TextXAlignment.Right)
            local t=box(p,20,y+17,cw-40,5,line,0,3) box(t,0,0,(cw-40)*clamp(b[3],.04,1),5,amber,0,3) y+=30
        end
        y+=4
        if tones>0 then
            text(p,20,y,cw-40,14,"ЦВЕТ:  "..h.colors[h.tone(o.k)][1],11,dim).Name="Tone"
            local w=(cw-40-7*(tones-1))/tones
            for i,t in ipairs(h.colors) do local b=box(p,20+(i-1)*(w+7),y+18,w,30,t[2],0,8,"TextButton") b.Text="" b.Name="Tone"..i b.AutoButtonColor=false
                local st=Instance.new("UIStroke") st.ApplyStrokeMode=Enum.ApplyStrokeMode.Border st.Thickness=2.5 st.Color=Color3.new(1,1,1) st.Transparency=i==h.tone(o.k) and 0 or .85 st.Parent=b b.Activated:Connect(function() h.paint(o.k,i) o.sure=false paint_() end) end
            y+=58
        end
        local by=ch-112 local can=mine or cash()>=q.price
        text(p,20,by-32,cw-40,26,mine and "УЖЕ ВАША" or money(q.price),mine and 18 or 23,mine and 0x86E58C or paper,nil,black).Name="Price"
        if mine and h.mineWord then p.Price.Text=h.mineWord end
        local label=o.wait and "ОФОРМЛЯЕМ…" or mine and h.takeText or not can and "НЕ ХВАТАЕТ "..money(q.price-cash()) or o.sure and "ПОДТВЕРДИТЬ "..money(q.price) or "КУПИТЬ"
        button(p,20,by,cw-40,48,label,17,o.wait and line or mine and amber or can and (o.sure and 0xE0701E or green) or line,mine and not o.wait and 0x14181F or can and paper or dim,function() K.press() end).Name="Buy"
        button(p,20,by+56,52,42,"‹",24,line,paper,function() K.go(-1) end).Name="Prev" button(p,cw-72,by+56,52,42,"›",24,line,paper,function() K.go(1) end).Name="Next"
        text(p,80,by+56,cw-160,42,o.k.." / "..#h.items,15,dim,mid,black)
    end
    K.redraw=function() if K.on then paint_() end end
    local function view(o,dt) -- three quarters from the front, the car in the free part of the screen
        local cam=workspace.CurrentCamera local s=cam.ViewportSize
        if not K.size or abs(s.X-K.size.X)+abs(s.Y-K.size.Y)>2 then paint_() end
        local q=o.hall.items[o.k] local at=o.hall.base*q.at
        local fov,aspect=44,s.X/max(1,s.Y) local half=math.tan(math.rad(fov/2))
        local freeW,freeH=vert and .94 or max(.35,1-400*(s.X/W)/s.X),vert and max(.35,1-420/H) or .72
        local span=2*(q.half.Z*.72+q.half.X*.62)+3.6 local dist=max(span*1.1/(2*half*aspect*freeW),q.half.Y*2.6/(2*half*freeH))+q.half.Z*.55
        local turn=.5+sin(os.clock()*.22)*.07
        local target=(at*C(-1.6,q.half.Y*.86,0)).Position
        local eye=(at*C(sin(turn)*dist-1.6,q.half.Y*.86+dist*.17,-cos(turn)*dist)).Position
        local cf=CFrame.lookAt(eye,target)*C(vert and 0 or -(1-freeW)*dist*half*aspect,vert and -(1-freeH)*dist*half*.9 or 0,0)
        K.cam=K.cam and K.cam:Lerp(cf,1-math.exp(-dt*5)) or cf K.eye=K.cam.Position
        cam.CameraType=Enum.CameraType.Scriptable cam.FieldOfView=fov cam.CFrame=K.cam
    end
    function K.frame(dt) if K.on then view(K.on,dt) end end
    local function ghost(on) local ch=player.Character for _,d in ipairs(ch and ch:GetDescendants() or {}) do if d:IsA("BasePart") or d:IsA("Decal") then d.LocalTransparencyModifier=on and 1 or 0 end end end
    local function place(o) -- the seller goes to the car that is being shown
        local s=o.seller if not s then return end local q=o.hall.items[o.k]
        s.serve=o.k s.told=true toward(s,Show.spot(q.at,q.half,o.hall.step)*V(1,0,1)+V(0,s.home.Y,0)) s.pose="show" s.poseTill=os.clock()+3.2 s.bubble.Enabled=false s.quiet=nil
    end
    local function greet(o) local q=o.hall.items[o.k] o.words=o.hall.mine(o.k) and (o.hall.mineText or Show.WORDS.mine) or q.line or string.format(Show.WORDS.look[(o.k-1)%#Show.WORDS.look+1],q.name) end
    function K.open(h,k,s)
        if type(h)=="string" then h=K.hall(h) end
        if K.on or not h or not h.items[k] or not street.on or street.menu then return false end
        K.on={hall=h,k=k,seller=s or h.crew and h.crew[1]} K.cam=nil
        c.freeze(true) street.menu=true ghost(true) gui.Enabled=true
        local _,hum=nil,player.Character and player.Character:FindFirstChildOfClass("Humanoid") K.on.health=hum and hum.Health
        K.hidden={} for _,g in ipairs(gui.Parent:GetChildren()) do if g:IsA("ScreenGui") and g~=gui and g.Enabled and g.Name~="TouchGui" then g.Enabled=false K.hidden[#K.hidden+1]=g end end
        if h.select then h.select(k) end
        place(K.on) greet(K.on) paint_() return true
    end
    function K.close()
        local o=K.on if not o then return end
        K.on=nil K.eye=nil gui.Enabled=false ghost(false) for _,g in ipairs(K.hidden or {}) do g.Enabled=true end K.hidden=nil
        workspace.CurrentCamera.FieldOfView=70 c.freeze(false) street.menu=false if o.hall.closed then o.hall.closed() end
    end
    function K.go(d) local o=K.on if not o then return end o.k=(o.k-1+d)%#o.hall.items+1 o.sure=false o.wait=nil if o.hall.select then o.hall.select(o.k) end place(o) greet(o) paint_() end
    function K.press()
        local o=K.on if not o or o.wait then return end local h=o.hall
        if h.mine(o.k) then o.wait=os.clock() h.take(o.k) paint_() return end
        if cash()<h.items[o.k].price then o.words=Show.WORDS.cash paint_() return end
        if not o.sure then o.sure=true paint_() return end
        o.sure=false o.wait=os.clock() h.buy(o.k) paint_()
    end
    function K.result(what,text) -- the answer of the server
        local o=K.on if what=="out" then K.close() return end if not o then return end
        o.wait=nil o.words=text or Show.WORDS[what=="own" and "mine" or what] or Show.WORDS.fail
        if what=="sold" then o.words=o.words.." "..(o.hall.after or "") if c.mix then pcall(function() c.mix:chime() end) end if o.seller then o.seller.pose="wave" o.seller.poseTill=os.clock()+2.4 end end
        paint_()
    end
    player:GetAttributeChangedSignal("Cash"):Connect(function() K.redraw() end) player:GetAttributeChangedSignal("Owned"):Connect(function() K.redraw() end)
    c.run.RenderStepped:Connect(function(dt) if K.on then G.safe("showroom view",view,K.on,min(dt,.1)) end end)
    function K.tick(dt)
        local ch=player.Character local root=ch and ch:FindFirstChild("HumanoidRootPart") local walking=street.on and player:GetAttribute("OnFoot") and root
        local pos=walking and root.Position or c.car and c.car()
        if K.on then local o=K.on for _,g in ipairs(gui.Parent:GetChildren()) do if g:IsA("ScreenGui") and g~=gui and g.Enabled and g.Name~="TouchGui" then g.Enabled=false if not table.find(K.hidden,g) then K.hidden[#K.hidden+1]=g end end end
            local hum=ch and ch:FindFirstChildOfClass("Humanoid")
            if not walking or not hum or hum.Health<=0 or o.health and hum.Health<o.health-1 then K.close() elseif o.wait and os.clock()-o.wait>6 then K.result("fail") end end
        for _,h in ipairs(K.halls) do
            local p=pos and h.base:PointToObjectSpace(pos)
            local d=p and V(p.X,0,p.Z).Magnitude or 1e9 local low=p and abs(p.Y)<60
            if not h.crew then if low and d<h.near then h.crew={} h.made=0 end
            elseif not low or d>h.near+70 then drop(h) end
            if h.crew then
                if h.made<#h.homes then h.made+=1 h.crew[#h.crew+1]=make(h,h.made) end -- R119: one salesman in a frame: three at once cost 10 ms
                for _,s in ipairs(h.crew) do figure(s) end
                serve(h,p,dt,walking and abs(p.X)<h.W and abs(p.Z)<h.D and abs(p.Y)<20 or false)
            end
        end
    end
    return K
end
return Show
