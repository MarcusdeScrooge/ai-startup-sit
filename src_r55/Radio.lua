-- R53: music in the car. Radio stations (tracks that Roblox licenses for every experience) and AUX: any track of the Roblox
-- library by name or by number. Each player hears only his own music.
local Radio={}
Radio.stations={
    {id="phonk",name="PHONK",sub="ночь, дрифт, бас",color=0xE0304A,t={85735197482652,139266399633943,76283967091256,134434412138800,129098116998483,139904111224548}},
    {id="wave",name="RETROWAVE",sub="неон и синтезаторы",color=0xC44BE0,t={140486290054589,136737694222129,138826080188438,70551940079407,133998356068434,131436821410072,85257679149442}},
    {id="hiphop",name="HIP-HOP",sub="биты Нью-Йорка",color=0xE09A2B,t={9043887091,9047105533,9047104571,9047105108,130573920128257,83025688214147,128563409090413,9043888626}},
    {id="house",name="HOUSE",sub="клуб до утра",color=0x2BA8E0,t={122920514853213,125586394550795,91933639695889,128285936198049,137929086677171,1836042433}},
    {id="dnb",name="DRUM & BASS",sub="для погони",color=0x35C46A,t={9044545570,134324160901088,128760779305846,133054925243074,96748526831015}},
    {id="rock",name="ROCK",sub="гитары на полную",color=0xD9582B,t={1842801942,9047437911,1842948977,122427267270008,1839638511}},
    {id="lofi",name="LO-FI",sub="спокойная поездка",color=0x6E8CE0,t={123516194124949,140653696800228,104397245316246,140627598377770,9046863253,137567984065219}},
    {id="jazz",name="JAZZ",sub="вечер на Бродвее",color=0xC9A24A,t={135242814447458,105647451905847,112264709514001,1845341094,140349625136896}},
}
local MAXFAV=30

function Radio.server(c)
    local AssetService=game:GetService("AssetService")
    local rf=Instance.new("RemoteFunction") rf.Name="RadioNet"
    local cache,order,last,global={}, {}, {}, 0
    local function mine(p)
        local pr=c.profile[p]
        if not pr then return end
        pr.life=type(pr.life)=="table" and pr.life or {}
        local m=pr.life.music
        if type(m)~="table" then m={} pr.life.music=m end
        return m
    end
    local function clean(s) return type(s)=="string" and s:gsub("[%c]"," "):sub(1,60) or "" end
    local function search(q)
        local key=q:lower()
        if cache[key] then return cache[key] end
        local wait_=global-os.clock()
        global=math.max(global,os.clock())+.7
        if wait_>4 then return "busy" end
        if wait_>0 then task.wait(wait_) end
        local ok,list=pcall(function()
            local ask=Instance.new("AudioSearchParams")
            ask.SearchKeyword=q
            pcall(function() ask.AudioSubType=Enum.AudioSubType.Music end)
            pcall(function() ask.MinDuration=45 end)
            local out={}
            for _,t in ipairs(AssetService:SearchAudioAsync(ask):GetCurrentPage()) do
                if #out<24 and tonumber(t.Id) then out[#out+1]={tonumber(t.Id),clean(t.Title),clean(t.Artist),math.floor(tonumber(t.Duration) or 0)} end
            end
            return out
        end)
        if not ok then warn("[NYD] music search: "..tostring(list)) return "error" end
        cache[key]=list order[#order+1]=key
        if #order>150 then cache[table.remove(order,1)]=nil end
        return list
    end
    rf.OnServerInvoke=function(p,op,a,b,d)
        if op=="get" then return mine(p) or {}
        elseif op=="search" and type(a)=="string" then
            a=a:gsub("^%s+",""):gsub("%s+$",""):sub(1,50)
            if #a<2 then return {} end
            if os.clock()-(last[p] or 0)<1 then return "busy" end
            last[p]=os.clock()
            return search(a)
        elseif op=="fav" and type(a)=="number" and a==a and a>0 and a<1e16 then
            local m=mine(p)
            if not m then return {} end
            for i,t in ipairs(m) do if t[1]==a then table.remove(m,i) c.touch(p) return m end end
            if #m<MAXFAV then table.insert(m,1,{math.floor(a),clean(b),clean(d)}) c.touch(p) end
            return m
        end
    end
    game:GetService("Players").PlayerRemoving:Connect(function(p) last[p]=nil end)
    rf.Parent=c.store
end

function Radio.client(c)
    local G,ui,player,net=c.G,c.ui,c.player,c.net
    local input=game:GetService("UserInputService")
    local SoundService=game:GetService("SoundService")
    local M={volume=.55,on=false,fav={},results={}}
    local function rgb(h) return Color3.fromRGB(math.floor(h/65536)%256,math.floor(h/256)%256,h%256) end
    local sound=Instance.new("Sound") sound.Name="NYDRadio" sound.Volume=0 sound.Parent=SoundService
    local bass=Instance.new("EqualizerSoundEffect") bass.LowGain=2 bass.MidGain=-1 bass.HighGain=0 bass.Parent=sound
    local list,place,station,now_={},0,nil,nil -- the queue, the number in it, the station, the track {id,title,artist}
    local started,failed=0,0
    local names={}
    local info
    local function title(id)
        if names[id] then return names[id][1],names[id][2] end
        names[id]={"",""}
        task.spawn(function()
            local ok,t=pcall(function() return game:GetService("MarketplaceService"):GetProductInfo(id,Enum.InfoType.Asset) end)
            if ok and t then names[id]={t.Name or "",""} if info then info() end end
        end)
        return "",""
    end
    local function start(t)
        now_=t
        sound:Stop()
        sound.SoundId="rbxassetid://"..string.format("%d",t[1]) sound.TimePosition=0
        started=os.clock() M.on=true
        if t[2]=="" or not t[2] then title(t[1]) end
        sound:Play()
        if info then info() end
    end
    local function step(d)
        if #list==0 then return end
        place=(place-1+(d or 1))%#list+1
        start(list[place])
    end
    function M.tune(s)
        station=s list={}
        for _,id in ipairs(s.t) do list[#list+1]={id} end
        for i=#list,2,-1 do local j=math.random(i) list[i],list[j]=list[j],list[i] end
        failed=0 place=0 step(1)
    end
    function M.play(queue,i) station=nil list=queue failed=0 place=i start(queue[i]) end
    function M.pause() if not now_ then M.tune(Radio.stations[1]) return end M.on=not M.on if M.on then sound:Resume() if not sound.IsPlaying then sound:Play() end else sound:Pause() end if info then info() end end
    function M.next(d) if #list==0 then M.tune(Radio.stations[1]) else step(d) end end
    sound.Ended:Connect(function() if M.on then step(1) end end)
    -- ---------- screen
    local gui=Instance.new("ScreenGui") gui.Name="NYDRadio" gui.IgnoreGuiInset=true gui.ResetOnSpawn=false gui.DisplayOrder=32 gui.Parent=player:WaitForChild("PlayerGui")
    local low=gui:Clone() low.Name="NYDRadioLine" low.DisplayOrder=4 low.Parent=gui.Parent -- the line lies under every menu
    local root=Instance.new("Frame") root.BackgroundTransparency=1 root.Size=UDim2.fromScale(1,1) root.Parent=gui
    local scale=Instance.new("UIScale") scale.Parent=root
    local base=root:Clone() base.Parent=low
    local ink,line,paper,dim=0x0E1319,0x26303C,0xF1F5FB,0x93A4B5
    local function box(p,x,y,w,h,color,alpha,r,class)
        local f=Instance.new(class or "Frame") f.Position=UDim2.fromOffset(x,y) f.Size=UDim2.fromOffset(w,h) f.BackgroundColor3=rgb(color) f.BackgroundTransparency=alpha or 0 f.BorderSizePixel=0
        if r then local q=Instance.new("UICorner") q.CornerRadius=UDim.new(0,r) q.Parent=f end
        f.Parent=p return f
    end
    local function text(p,x,y,w,h,msg,size,color,align,font)
        local t=Instance.new("TextLabel") t.BackgroundTransparency=1 t.Position=UDim2.fromOffset(x,y) t.Size=UDim2.fromOffset(w,h) t.Font=font or Enum.Font.GothamBold t.TextSize=size t.TextColor3=rgb(color or paper)
        t.TextXAlignment=align or Enum.TextXAlignment.Left t.TextTruncate=Enum.TextTruncate.AtEnd t.Text=msg t.Parent=p return t
    end
    local function button(p,x,y,w,h,msg,size,color,tint,fn)
        local b=box(p,x,y,w,h,color,0,11,"TextButton") b.Font=Enum.Font.GothamBold b.TextSize=size b.TextColor3=rgb(tint or paper) b.Text=msg b.TextTruncate=Enum.TextTruncate.AtEnd b.Selectable=false b.Activated:Connect(fn) return b
    end
    -- what is playing: a slim line next to the round map, a tap opens the panel
    local chip=box(base,0,0,214,42,ink,.22,12,"TextButton") chip.Text="" chip.AutoButtonColor=false chip.Visible=false
    local chipBar=box(chip,0,8,3,26,0xE0304A,0,2)
    local chipName=text(chip,12,4,196,18,"",13) local chipSub=text(chip,12,21,196,16,"",11,dim)
    local panel,tab,body=nil,"radio",nil
    local W,H=470,436
    local nowName,nowSub,playBtn,volBars
    local function current()
        if not now_ then return "Музыка выключена","выберите станцию или свой трек" end
        local a,b=now_[2],now_[3]
        if not a or a=="" then a,b=title(now_[1]) end
        return a~="" and a or "Трек "..string.format("%d",now_[1]),(station and station.name or "AUX")..((b and b~="") and "  •  "..b or "")
    end
    function info()
        local a,b=current()
        chipName.Text="♪  "..a chipSub.Text=b chipBar.BackgroundColor3=rgb(station and station.color or 0x4FD2FF)
        if panel then
            nowName.Text=a nowSub.Text=b playBtn.Text=M.on and "❚❚" or "▶"
            for i,q in ipairs(volBars) do q.BackgroundColor3=rgb(i<=math.floor(M.volume*10+.5) and 0x4FD2FF or line) end
        end
    end
    local function starred(id) for _,t in ipairs(M.fav) do if t[1]==id then return true end end return false end
    local draw
    local function rows(at,queue,empty)
        local sc=box(body,0,at,W-32,H-190-at,ink,1,nil,"ScrollingFrame") sc.ScrollBarThickness=4 sc.CanvasSize=UDim2.fromOffset(0,#queue*48) sc.ScrollingDirection=Enum.ScrollingDirection.Y
        if #queue==0 then local t=text(sc,6,14,W-60,90,empty,14,dim) t.TextWrapped=true t.TextYAlignment=Enum.TextYAlignment.Top t.Font=Enum.Font.Gotham end
        for i,t in ipairs(queue) do
            local on=now_ and now_[1]==t[1]
            local r=button(sc,2,(i-1)*48,W-94,43,"",14,on and 0x1E3A4A or line,paper,function() M.play(queue,i) draw() end)
            text(r,12,4,W-124,20,t[2]~="" and t[2] or "Трек "..string.format("%d",t[1]),14)
            text(r,12,22,W-124,17,(t[3] or "")..(t[4] and t[4]>0 and string.format("   %d:%02d",t[4]//60,t[4]%60) or ""),12,dim)
            button(sc,W-86,(i-1)*48,44,43,starred(t[1]) and "★" or "☆",20,line,starred(t[1]) and 0xFFD24A or dim,function()
                task.spawn(function() local ok,m=pcall(function() return net:InvokeServer("fav",t[1],t[2],t[3]) end) if ok and type(m)=="table" then M.fav=m if panel then draw() end end end)
            end)
        end
    end
    local query,state="",""
    local function find(q)
        query=q
        local id=tonumber(q:match("^%s*(%d+)%s*$") or q:match("rbxassetid://(%d+)") or q:match("/(%d%d%d%d%d%d+)"))
        if id and id>1e5 then M.play({{id}},1) state="" draw() return end
        state="ИЩУ…" M.results={} draw()
        task.spawn(function()
            local ok,r=pcall(function() return net:InvokeServer("search",q) end)
            state=(not ok or r=="error") and "Поиск сейчас не отвечает. Попробуйте ещё раз" or r=="busy" and "Слишком часто. Подождите секунду" or (type(r)~="table" or #r==0) and "Ничего не нашлось. Попробуйте на английском" or ""
            M.results=type(r)=="table" and r or {}
            if panel then draw() end
        end)
    end
    function draw()
        if not panel then return end
        if body then body:Destroy() end
        for id,b in pairs(M.tabs) do b.BackgroundColor3=rgb(id==tab and 0x4FD2FF or line) b.TextColor3=rgb(id==tab and ink or paper) end
        body=box(panel,16,104,W-32,H-190,ink,1)
        if tab=="radio" then
            for i,s in ipairs(Radio.stations) do
                local w=(W-32-10)/2
                local on=station==s and M.on
                local b=button(body,(i-1)%2*(w+10),math.floor((i-1)/2)*65,w,58,"",15,on and 0x1E3A4A or line,paper,function() M.tune(s) draw() end)
                box(b,10,12,5,34,s.color,0,3) text(b,26,9,w-34,22,s.name,16,paper,nil,Enum.Font.GothamBlack) text(b,26,30,w-34,18,s.sub,12,dim)
            end
        elseif tab=="aux" then
            local q=box(body,0,0,W-32-104,42,line,0,11,"TextBox") q.Font=Enum.Font.GothamBold q.TextSize=14 q.TextColor3=rgb(paper) q.PlaceholderText="Название, исполнитель или номер (ID)" q.PlaceholderColor3=rgb(dim) q.Text=query q.ClearTextOnFocus=false q.TextXAlignment=Enum.TextXAlignment.Left q.TextTruncate=Enum.TextTruncate.AtEnd
            local pad=Instance.new("UIPadding") pad.PaddingLeft=UDim.new(0,12) pad.PaddingRight=UDim.new(0,8) pad.Parent=q
            q.FocusLost:Connect(function(enter) if enter and #q.Text>1 then find(q.Text) end end)
            button(body,W-32-96,0,96,42,"НАЙТИ",14,0x4FD2FF,ink,function() if #q.Text>1 then find(q.Text) end end)
            rows(50,M.results,state~="" and state or "Здесь вся музыка, которую Roblox разрешает включать в играх: найдите трек по названию или вставьте его номер.\n\nBLUETOOTH: музыку из своего плеера просто включите на телефоне, а радио здесь поставьте на паузу.")
        else rows(0,M.fav,"Отметьте трек звёздочкой, и он останется здесь насовсем.") end
        info()
    end
    function M.isOpen() return panel~=nil end
    function M.close() if panel then panel:Destroy() panel,body=nil,nil end end
    function M.toggle()
        if panel then M.close() return end
        panel=box(root,0,0,W,H,ink,.04,20) panel.Active=true
        text(panel,18,12,200,28,"МУЗЫКА",20,paper,nil,Enum.Font.GothamBlack)
        button(panel,W-54,10,40,34,"×",24,line,paper,M.close)
        M.tabs={}
        for i,t in ipairs({{"radio","РАДИО"},{"aux","AUX / BLUETOOTH"},{"fav","★ МОИ"}}) do M.tabs[t[1]]=button(panel,16+({0,112,284})[i],54,({104,164,154})[i],40,t[2],14,line,paper,function() tab=t[1] draw() end) end
        local y=H-78
        box(panel,16,y-6,W-32,1,0x33404F)
        nowName=text(panel,18,y,190,22,"",15) nowSub=text(panel,18,y+22,190,18,"",12,dim)
        button(panel,212,y+2,38,40,"⏮",15,line,paper,function() M.next(-1) draw() end) playBtn=button(panel,255,y+2,46,40,"▶",16,0x4FD2FF,ink,function() M.pause() end) button(panel,306,y+2,38,40,"⏭",15,line,paper,function() M.next(1) draw() end)
        button(panel,352,y+2,28,40,"–",18,line,paper,function() M.volume=math.max(0,M.volume-.1) info() end) button(panel,W-44,y+2,28,40,"+",18,line,paper,function() M.volume=math.min(1,M.volume+.1) info() end)
        volBars={} for i=1,10 do volBars[i]=box(panel,384+(i-1)*4,y+30-i*2,2.6,4+i*2,line,0,1) end
        M.layout() draw()
        if not M.loaded then M.loaded=true task.spawn(function() local ok,m=pcall(function() return net:InvokeServer("get") end) if ok and type(m)=="table" then M.fav=m if panel then draw() end end end) end
    end
    function M.layout()
        local w,h,f=ui.width,ui.height,ui.scale
        scale.Scale=f root.Size=UDim2.fromOffset(w,h) base.UIScale.Scale=f base.Size=root.Size
        local vert=ui.portrait
        local touch=input.TouchEnabled
        chip.AnchorPoint=Vector2.new(0,touch and 0 or 1)
        chip.Position=UDim2.fromOffset(27,G.chipY or (touch and (vert and h-437 or math.max(93,61/f))+220 or h-250))
        if panel then panel.Position=UDim2.fromOffset((w-W)/2,math.max(20,(h-H)*(vert and .3 or .45))) end
    end
    local lw,lh
    function M.tick(dt)
        if ui.width~=lw or ui.height~=lh or G.chipY~=M.y then lw,lh,M.y=ui.width,ui.height,G.chipY M.layout() end
        local garage,visiting=c.state()
        local inCar=not garage and not visiting and not G.limbo and not player:GetAttribute("OnFoot")
        if panel and not inCar then M.close() end
        chip.Visible=inCar and now_~=nil and M.on and not panel
        -- the radio fades out when the door closes behind you and comes back with you
        local goal=M.on and inCar and M.volume*.9 or 0
        sound.Volume+=(goal-sound.Volume)*math.min(1,dt*4)
        if M.on and now_ then
            if not inCar and sound.IsPlaying and sound.Volume<.02 then sound:Pause()
            elseif inCar and not sound.IsPlaying and sound.IsLoaded and sound.TimePosition<sound.TimeLength-1 and os.clock()-started>1.5 then sound:Resume() end
            if inCar and not sound.IsLoaded and os.clock()-started>9 then
                failed+=1 started=os.clock()
                if failed>=math.max(1,math.min(#list,4)) then M.on=false ui:message(station and "РАДИО НЕ ОТВЕЧАЕТ" or "ЭТОТ ТРЕК ЗАКРЫТ ДЛЯ ИГР ROBLOX",3,c.now()) if panel then draw() end
                else step(1) if panel then draw() end end
            elseif sound.IsLoaded then failed=0 end
        end
    end
    chip.Activated:Connect(function() M.toggle() end)
    M.sound=sound
    M.find=find
    M.state=function() return {title=now_ and now_[1],on=M.on,station=station and station.id,loaded=sound.IsLoaded,playing=sound.IsPlaying,results=#M.results,state=state,fav=#M.fav,tab=tab} end
    M.setTab=function(t) tab=t draw() end
    G.radio=M
    return M
end
return Radio
