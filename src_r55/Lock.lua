-- R83: the lock of a parked car. A pick that is turned to and fro, a wrench that turns the cylinder. The cylinder gives way only as
-- far as the pick is right; force it and the pick breaks. Quietly done nobody calls the police; with the last pick gone the alarm goes off.
-- Lock.open{level=1..3,title=,done=function(ok)} ; the rules (Lock.new, L.step) know nothing of the screen and are tested without it.
local Lock={PICKS=3}
local min,max,abs,clamp,floor,pi=math.min,math.max,math.abs,math.clamp,math.floor,math.pi
-- w: how exact the pick has to be (degrees, half), soft: how far away the cylinder still moves a little, stages: how many pins, life: seconds under force
Lock.level={
    {w=8,soft=44,stages=1,life=1.4,name="ПРОСТОЙ ЗАМОК"},
    {w=6.5,soft=36,stages=2,life=1.2,name="ХОРОШИЙ ЗАМОК"},
    {w=5,soft=30,stages=3,life=1.0,name="СЛОЖНЫЙ ЗАМОК"},
}
function Lock.new(level,random)
    local q=Lock.level[clamp(floor(level or 1),1,3)]
    local rnd=random or math.random
    local L={q=q,stage=1,pick=0,turn=0,base=0,picks=Lock.PICKS,wear=0,time=0,broken=0}
    local function pin(old) local a repeat a=-78+rnd()*156 until not old or abs(a-old)>30 return a end
    L.goal=pin(0)
    -- how far the cylinder can go with the pick where it is (0..1 of this stage)
    function L.free() return clamp(1-(abs(L.pick-L.goal)-q.w)/q.soft,0,1) end
    -- one frame: want = angle of the pick, force = the wrench is being turned. Returns what happened: "pin","open","break","lost"
    function L.step(dt,want,force)
        if L.over then return end
        L.time+=dt
        local span=90/q.stages
        local rest=(L.stage-1)*span
        if want and not (force and L.turn>rest+2) then L.pick=clamp(want,-90,90) end
        L.strain=false
        if force then
            local stop=rest+span*L.free()
            L.turn=min(stop,L.turn+dt*(L.turn<rest+4 and 150 or 95))
            if L.turn>=rest+span-.01 then
                L.wear=max(0,L.wear-.35)
                if L.stage>=q.stages then L.over="open" L.turn=90 return "open" end
                L.stage+=1 L.goal=pin(L.goal) return "pin"
            elseif L.turn>=stop-.01 then
                L.strain=true L.wear+=dt/q.life
                if L.wear>=1 then
                    L.wear=0 L.picks-=1 L.broken+=1 L.turn=rest
                    if L.picks<=0 then L.over="lost" return "lost" end
                    return "break"
                end
            end
        else
            L.turn=max(rest,L.turn-dt*260) L.wear=max(0,L.wear-dt*.12)
        end
    end
    return L
end
-- which lock a car has: by what the fence pays for it
function Lock.of(value) return value<5200 and 1 or value<9500 and 2 or 3 end

-- ===================================================================== on the screen
-- c: G,player,street,input,run
function Lock.client(c)
    local street,player,input=c.street,c.player,c.input
    local K={}
    local U,V2=UDim2.fromOffset,Vector2.new
    local function rgb(h) return Color3.fromRGB(floor(h/65536)%256,floor(h/256)%256,h%256) end
    local ink,line,paper,dim,amber,green,red=0x0C1118,0x2B3645,0xF4F8FC,0x9DB0C2,0xFFB03A,0x86E58C,0xFF5A4A
    local mid,black=Enum.TextXAlignment.Center,Enum.Font.GothamBlack
    local function box(parent,x,y,w,h,color,alpha,round,class)
        local q=Instance.new(class or "Frame") q.BorderSizePixel=0 q.Position=U(x,y) q.Size=U(w,h) q.BackgroundColor3=rgb(color or ink) q.BackgroundTransparency=alpha or 0
        if round then local u=Instance.new("UICorner") u.CornerRadius=round>=1 and round<2 and UDim.new(.5,0) or UDim.new(0,round) u.Parent=q end q.Parent=parent return q
    end
    local function disc(parent,x,y,r,color,alpha) local q=box(parent,x,y,2*r,2*r,color,alpha,1) q.AnchorPoint=V2(.5,.5) return q end
    local function shade(q,a,b,rot) local g=Instance.new("UIGradient") g.Rotation=rot or 90 g.Color=ColorSequence.new(rgb(a),rgb(b)) g.Parent=q return g end
    local function edge(q,color,t,alpha) local s=Instance.new("UIStroke") s.ApplyStrokeMode=Enum.ApplyStrokeMode.Border s.Color=rgb(color) s.Thickness=t s.Transparency=alpha or 0 s.Parent=q return s end
    local function text(parent,x,y,w,h,msg,size,color,align,font)
        local t=box(parent,x,y,w,h,ink,1,nil,"TextLabel") t.Font=font or Enum.Font.GothamBold t.Text=msg t.TextSize=size t.TextColor3=rgb(color or paper) t.TextXAlignment=align or Enum.TextXAlignment.Left return t
    end
    local function sound(id,vol,speed)
        local s=Instance.new("Sound") s.SoundId=id s.Volume=vol s.PlaybackSpeed=speed or 1 s.Parent=game:GetService("SoundService") s:Play() game:GetService("Debris"):AddItem(s,3)
    end
    local CLICK,PING,SNAP="rbxasset://sounds/clickfast.wav","rbxasset://sounds/electronicpingshort.wav","rbxasset://sounds/snap.mp3"
    local function buzz(power,time) pcall(function() local H=game:GetService("HapticService") H:SetMotor(Enum.UserInputType.Gamepad1,Enum.VibrationMotor.Small,power) task.delay(time,function() pcall(function() H:SetMotor(Enum.UserInputType.Gamepad1,Enum.VibrationMotor.Small,0) end) end) end) end
    function K.close(why)
        local g=K.game if not g then return end
        K.game=nil for _,l in ipairs(g.links) do l:Disconnect() end
        g.gui:Destroy() street.menu=false
        if g.o.done then g.o.done(why or "left") end
    end
    -- o: level, title, done(result) with "open","lost","left"; there() false = the car is out of reach
    function K.open(o)
        if K.game then K.close("left") end
        local L=Lock.new(o.level)
        local g={o=o,L=L,links={},want=0,force=false,keys={},ticked=0} K.game=g
        street.menu=true if street.clearInput then street.clearInput() end
        local gui=Instance.new("ScreenGui") gui.Name="NYDLock" gui.ResetOnSpawn=false gui.IgnoreGuiInset=true gui.DisplayOrder=62 gui.ZIndexBehavior=Enum.ZIndexBehavior.Sibling gui.Parent=player:WaitForChild("PlayerGui") g.gui=gui
        local back=box(gui,0,0,0,0,0x05070A,.13,nil,"TextButton") back.Text="" back.AutoButtonColor=false back.Size=UDim2.fromScale(1,1) back.Active=true back.Modal=true back.Selectable=false
        local base=box(back,0,0,0,0,ink,1) base.AnchorPoint=V2(.5,.5) base.Position=UDim2.fromScale(.5,.5)
        local scale=Instance.new("UIScale") scale.Parent=base
        -- ---------- the plate round the lock
        local lock=box(base,0,0,460,460,ink,1) lock.AnchorPoint=V2(.5,.5) g.lock=lock
        local plate=disc(lock,230,230,196,0xFFFFFF) shade(plate,0x59626E,0x262C35,72) edge(plate,0x0A0D12,5)
        local rim=disc(lock,230,230,182,0xFFFFFF) shade(rim,0x2A313B,0x6B7684,72)
        local face=disc(lock,230,230,172,0xFFFFFF) shade(face,0x4A535F,0x1E242C,72) edge(face,0x0A0D12,2,.3)
        for i=0,3 do local a=pi/4+i*pi/2 local s=disc(lock,230+math.cos(a)*184,230+math.sin(a)*184,0,0x000000) s.Visible=false end
        -- marks where the pick can stand
        g.marks={}
        for i=-9,9 do
            local a=math.rad(i*10) local long=i%3==0
            local m=box(lock,230+math.sin(a)*(long and 156 or 160),230-math.cos(a)*(long and 156 or 160),long and 4 or 3,long and 18 or 10,0xC7D2DE,long and .35 or .6,2) m.AnchorPoint=V2(.5,.5) m.Rotation=i*10 g.marks[#g.marks+1]=m
        end
        -- ---------- the cylinder with the keyway; everything on it turns
        local well=disc(lock,230,230,112,0x080A0E) edge(well,0x7F8B99,2,.55)
        local cyl=box(lock,230,230,208,208,ink,1) cyl.AnchorPoint=V2(.5,.5) g.cyl=cyl
        local brass=disc(cyl,104,104,102,0xFFFFFF) shade(brass,0xD9C08A,0x7A6234,60) edge(brass,0x3E3017,3)
        local inner=disc(cyl,104,104,88,0xFFFFFF) shade(inner,0xB89B62,0xE2CB97,60) edge(inner,0x5D4A26,1.5,.4)
        for i=0,5 do local a=i*pi/3+.26 local s=disc(cyl,104+math.cos(a)*74,104+math.sin(a)*74,4,0x5D4A26,.25) s.ZIndex=2 end
        local slot=box(cyl,104,104,26,118,0x0A0806,0,9) slot.AnchorPoint=V2(.5,.5) edge(slot,0x3E3017,3)
        local notch=box(cyl,104-22,84,20,20,0x0A0806,0,5) notch.AnchorPoint=V2(0,.5)
        local notch2=box(cyl,104+2,122,20,16,0x0A0806,0,5) notch2.AnchorPoint=V2(0,.5)
        -- the wrench sits in the lower end of the keyway and turns with it
        local wrench=box(cyl,104,152,14,150,0xFFFFFF,0,5) wrench.AnchorPoint=V2(.5,0) shade(wrench,0xE7EDF4,0x7D8896,0) edge(wrench,0x1C222A,2,.2)
        local bend=box(cyl,104,296,86,14,0xFFFFFF,0,5) bend.AnchorPoint=V2(0,.5) bend.Position=U(97,298) shade(bend,0xE7EDF4,0x7D8896,90) edge(bend,0x1C222A,2,.2)
        -- ---------- the pick: turns about the middle of the lock
        local arm=box(lock,230,230,40,470,ink,1) arm.AnchorPoint=V2(.5,.5) g.arm=arm arm.ZIndex=5
        local steel=box(arm,20,20,9,214,0xFFFFFF,0,4) steel.AnchorPoint=V2(.5,0) shade(steel,0xF4F8FC,0x8693A3,0) edge(steel,0x141A22,1.5,.1) steel.ZIndex=5
        local tip=disc(arm,20,234,7,0xF4F8FC) edge(tip,0x141A22,1.5,.1) tip.ZIndex=5
        local grip=box(arm,20,-46,26,92,0xFFFFFF,0,9) grip.AnchorPoint=V2(.5,0) shade(grip,0x8A2F2A,0x4C1614,0) edge(grip,0x1A0807,2) grip.ZIndex=5
        for i=0,4 do local r=box(grip,3,18+i*13,20,4,0x2A0C0B,.2,2) r.ZIndex=6 end
        g.grip=grip g.steel=steel
        -- ---------- words, picks left, buttons
        local head=box(base,0,0,460,112,ink,1) g.head=head
        local title=text(head,0,0,460,30,o.title or "МАШИНА",24,paper,mid,black) title.TextTruncate=Enum.TextTruncate.AtEnd
        local kind=text(head,0,31,460,20,L.q.name,15,dim,mid) g.kind=kind
        g.left={} for i=1,Lock.PICKS do
            local p=box(head,230-(Lock.PICKS*46)/2+(i-1)*46+4,62,38,10,0xFFFFFF,0,4) shade(p,0xF4F8FC,0x8693A3,90) local h=box(p,0,0,14,10,0x8A2F2A,0,4) g.left[i]={p=p,h=h}
        end
        g.pins={} for i=1,L.q.stages do local d=disc(head,230-(L.q.stages-1)*13+(i-1)*26,96,7,line) edge(d,dim,1.5,.3) g.pins[i]=d end
        local tell=text(base,0,0,460,22,"",16,amber,mid) g.tell=tell
        local turn=box(base,0,0,210,210,amber,.04,1,"TextButton") turn.Text="ПОВЕРНУТЬ" turn.Font=black turn.TextSize=24 turn.TextColor3=rgb(0x14181F) turn.AutoButtonColor=false turn.Selectable=false turn.Name="Turn" g.turnButton=turn edge(turn,0xFFE0A8,4,.35)
        local quit=box(base,0,0,132,46,line,.1,14,"TextButton") quit.Text="УЙТИ" quit.Font=black quit.TextSize=17 quit.TextColor3=rgb(paper) quit.Name="Leave" quit.Selectable=false quit.Activated:Connect(function() K.close("left") end)
        local hint=text(base,0,0,460,40,"",15,dim,mid) hint.TextWrapped=true g.hint=hint
        function g.place()
            local s=workspace.CurrentCamera.ViewportSize if s.X<2 then return end
            g.size=s local vert=s.X<s.Y*1.05
            local k=vert and min(s.X/560,s.Y/940) or min(s.X/1080,s.Y/640) scale.Scale=k
            base.Size=vert and U(560,940) or U(1080,640)
            local lx,ly=vert and 280 or 540,vert and 410 or 352
            lock.Position=U(lx,ly) head.Position=U(lx-230,vert and 40 or 14) tell.Position=U(lx-230,ly+(vert and 246 or 252))
            turn.Position=vert and U(175,712) or U(830,300) quit.Position=vert and U(414,0) or U(24,24)
            hint.Position=vert and U(50,664) or U(30,500) hint.Size=vert and U(460,40) or U(270,90)
            hint.Text=input.TouchEnabled and "Ведите пальцем вокруг замка: отмычка ищет место. Потом держите «ПОВЕРНУТЬ»." or "Мышь или A и D: отмычка ищет место. Пробел или кнопка: повернуть."
        end
        g.place()
        -- ---------- hands
        local function aim(p)
            local at,sz=lock.AbsolutePosition,lock.AbsoluteSize local x,y=p.X-(at.X+sz.X/2),p.Y-(at.Y+sz.Y/2)
            if x*x+y*y<(sz.X*.06)^2 then return end
            if y>0 then y=-y*.15 end -- below the lock the finger still moves it from side to side
            g.want=clamp(math.deg(math.atan2(x,-y)),-90,90)
        end
        local function link(s,f) g.links[#g.links+1]=s:Connect(f) end
        link(turn.InputBegan,function(io) local t=io.UserInputType if t==Enum.UserInputType.Touch or t==Enum.UserInputType.MouseButton1 then g.hold=io g.force=true end end)
        link(input.InputEnded,function(io)
            if io==g.hold or g.hold and io.UserInputType==Enum.UserInputType.MouseButton1 then g.hold=nil g.force=false end
            if io==g.drag then g.drag=nil end
            g.keys[io.KeyCode]=nil if io.KeyCode==Enum.KeyCode.Space or io.KeyCode==Enum.KeyCode.E or io.KeyCode==Enum.KeyCode.ButtonA or io.KeyCode==Enum.KeyCode.ButtonR2 then g.force=false end
        end)
        link(back.InputBegan,function(io) if io.UserInputType==Enum.UserInputType.Touch and io~=g.hold and not g.drag then g.drag=io aim(io.Position) end end)
        link(input.InputChanged,function(io)
            if io==g.drag then aim(io.Position)
            elseif io.UserInputType==Enum.UserInputType.MouseMovement and not g.force then aim(io.Position)
            elseif io.KeyCode==Enum.KeyCode.Thumbstick1 and not g.force then if abs(io.Position.X)>.25 then g.stick=io.Position.X else g.stick=nil end end
        end)
        link(input.InputBegan,function(io)
            local k=io.KeyCode g.keys[k]=true
            if k==Enum.KeyCode.Space or k==Enum.KeyCode.E or k==Enum.KeyCode.ButtonA or k==Enum.KeyCode.ButtonR2 then g.force=true
            elseif k==Enum.KeyCode.Escape or k==Enum.KeyCode.ButtonB or k==Enum.KeyCode.Q then K.close("left") end
        end)
        K.tick(0)
        return g
    end
    function K.tick(dt)
        local g=K.game if not g then return end
        local L=g.L
        if g.o.there and not g.o.there() then K.close("left") return end
        if workspace.CurrentCamera.ViewportSize~=g.size then g.place() end
        if g.finish then
            g.finish-=dt if g.finish<=0 then K.close(L.over) end
        else
            local side=((g.keys[Enum.KeyCode.D] or g.keys[Enum.KeyCode.Right]) and 1 or 0)-((g.keys[Enum.KeyCode.A] or g.keys[Enum.KeyCode.Left]) and 1 or 0)+(g.stick or 0)
            if side~=0 then g.want=clamp(g.want+side*dt*70,-90,90) end
            local old=L.pick
            local what=L.step(dt,L.pick+clamp(g.want-L.pick,-420*dt,420*dt),g.force)
            -- the pins are heard: the nearer the pick to its place, the lower and louder they click
            g.ticked+=abs(L.pick-old)
            if g.ticked>5 then g.ticked=0 local near=clamp(1-(abs(L.pick-L.goal)-L.q.w)/40,0,1) sound(CLICK,.12+.5*near^3,1.75-.8*near) end
            if what=="pin" then sound(CLICK,.9,.7) sound(PING,.22,1.2) g.force=g.hold~=nil g.say,g.sayTill="ШТИФТ ВСТАЛ, ЕЩЁ "..(L.q.stages-L.stage+1),L.time+1.4
            elseif what=="break" then sound(SNAP,.9,1.25) buzz(1,.2) g.snap=.45 g.force=false g.hold=nil g.say,g.sayTill="ОТМЫЧКА СЛОМАНА  •  ОСТАЛОСЬ "..L.picks,L.time+1.8
            elseif what=="lost" then sound(SNAP,.9,1.1) buzz(1,.4) g.snap=.45 g.finish=.75 g.say,g.sayTill="ОТМЫЧКИ КОНЧИЛИСЬ  •  СИГНАЛИЗАЦИЯ",1e9
            elseif what=="open" then sound(CLICK,1,.55) sound(PING,.4,1.5) g.finish=.6 g.say,g.sayTill="ОТКРЫТО",1e9 end
            if L.strain and L.time>(g.creak or 0) then g.creak=L.time+.09 sound(CLICK,.25+.3*L.wear,.45+.25*L.wear) buzz(.35+.5*L.wear,.08) end
        end
        g.snap=g.snap and g.snap-dt>0 and g.snap-dt or nil
        local shake=L.strain and math.sin(os.clock()*85)*(1.2+3*L.wear) or 0
        local gone=g.snap~=nil or L.over=="lost"
        g.arm.Rotation=L.pick+shake+(gone and 26 or 0)
        g.steel.BackgroundTransparency=gone and .55 or 0
        g.steel.BackgroundColor3=rgb(0xFFFFFF):Lerp(rgb(red),L.strain and clamp(L.wear*1.1,0,1) or L.wear*.55)
        g.cyl.Rotation=L.turn+(L.strain and math.sin(os.clock()*70)*.8 or 0)
        for i,p in ipairs(g.left) do local on=i<=L.picks p.p.BackgroundTransparency=on and 0 or .82 p.h.BackgroundTransparency=on and 0 or .82 end
        for i,p in ipairs(g.pins) do p.BackgroundColor3=rgb((i<L.stage or L.over=="open") and green or i==L.stage and amber or line) end
        g.turnButton.BackgroundTransparency=g.force and 0 or .1 g.turnButton.TextSize=g.force and 22 or 24
        g.tell.Text=L.time<(g.sayTill or 0) and g.say or "" g.hint.Visible=g.tell.Text=="" g.tell.TextColor3=rgb(L.over=="open" and green or (L.over=="lost" or gone) and red or amber)
    end
    c.run.RenderStepped:Connect(function(dt) if K.game then c.G.safe("lock",K.tick,min(dt,.1)) end end)
    return K
end
return Lock
