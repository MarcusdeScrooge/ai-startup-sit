-- R55 (Claude): the phone. Everything of module Career that a player sees: the button next to the money, the five pages, letters and
-- discoveries at the left edge, the line of reputation, the level banner, the goal of a story, the people and the postcards in
-- the city, the chain of good driving. It only shows and asks; module Career on the server counts.
local Phone={}
function Phone.client(c)
    local G,R,ui,player,input,street,Motors,Peds,flow,mix,net=c.G,c.R,c.ui,c.player,c.input,c.street,c.Motors,c.Peds,c.flow,c.mix,c.net
    local store=game:GetService("ReplicatedStorage"):WaitForChild("Apex")
    local Career=require(store:WaitForChild("Career"))
    local Life=require(store:WaitForChild("Life"))
    local Text=game:GetService("TextService")
    local Players=game:GetService("Players")
    local V,C,A=Vector3.new,CFrame.new,CFrame.Angles
    local K={unread=0,patrol={duty=false,count=0,cases={}}}
    local st -- the last state from the server
    local first=Career.first
    local ink,panel,line,paper,dim,amber,mint,blue=0x0C1118,0x161D27,0x2B3645,0xF4F8FC,0x9DB0C2,0xFFAE54,0x7CF0A8,0x4FD2FF
    local bold,heavy,medium=Enum.Font.GothamBold,Enum.Font.GothamBlack,Enum.Font.GothamMedium
    local left,mid,right=Enum.TextXAlignment.Left,Enum.TextXAlignment.Center,Enum.TextXAlignment.Right
    local function rgb(h) return Color3.fromRGB(math.floor(h/65536)%256,math.floor(h/256)%256,h%256) end
    local function spaced(n) return (tostring(math.floor(n)):reverse():gsub("(%d%d%d)","%1 "):reverse():gsub("^ ","")) end
    local function cash(n) return "$"..(tostring(math.floor(n)):reverse():gsub("(%d%d%d)","%1,"):reverse():gsub("^,","")) end
    local function plural(n,one,few,many) local a,b=n%10,n%100 return n.." "..(a==1 and b~=11 and one or a>1 and a<5 and (b<12 or b>14) and few or many) end
    -- ---------- small tools
    local function box(p,x,y,w,h,color,alpha,r,class)
        local f=Instance.new(class or "Frame") f.BorderSizePixel=0 f.Position=UDim2.fromOffset(x,y) f.Size=UDim2.fromOffset(w,h)
        f.BackgroundColor3=rgb(color or ink) f.BackgroundTransparency=alpha or 0
        if r then local u=Instance.new("UICorner") u.CornerRadius=r>=99 and UDim.new(.5,0) or UDim.new(0,r) u.Parent=f end
        f.Parent=p return f
    end
    local function text(p,x,y,w,h,msg,size,color,align,font,class)
        local t=box(p,x,y,w,h,ink,1,nil,class or "TextLabel")
        t.Font=font or bold t.Text=msg t.TextSize=size or 14 t.TextColor3=rgb(color or paper) t.TextXAlignment=align or left t.TextTruncate=Enum.TextTruncate.AtEnd
        return t
    end
    local function para(p,x,y,w,h,msg,size,color,font)
        local t=text(p,x,y,w,h,msg,size,color,left,font or medium) t.TextWrapped=true t.TextYAlignment=Enum.TextYAlignment.Top t.TextTruncate=Enum.TextTruncate.None
        return t
    end
    local function button(p,x,y,w,h,msg,size,bg,fg,fn)
        local b=box(p,x,y,w,h,bg or line,0,11,"TextButton") b.Font=heavy b.Text=msg b.TextSize=size or 13 b.TextColor3=rgb(fg or paper) b.AutoButtonColor=true b.Selectable=false
        b.Activated:Connect(function() fn(b) end)
        return b
    end
    local function high(msg,size,w,font) -- how tall a paragraph becomes
        local ok,s=pcall(function() return Text:GetTextSize(msg,size,font or medium,Vector2.new(w*.95,2000)).Y end)
        local guess=math.ceil(utf8.len(msg)*size*.6/w)*size*1.2
        return math.ceil(ok and s>1 and s or guess)
    end
    local function bar(p,x,y,w,h,k,color) box(p,x,y,w,h,line,0,h/2) if k>0 then box(p,x,y,math.max(h,w*math.min(1,k)),h,color or amber,0,h/2) end end
    -- a face made of a few shapes; s: size in the units of the parent
    local function face(p,x,y,s,who)
        local w=Career.who[who] or Career.who.oscar
        local f=box(p,x,y,s,s,w.color,0,99)
        local function q(ax,ay,aw,ah,color,r) return box(f,ax*s,ay*s,aw*s,ah*s,color,0,(r or 0)>=1 and 99 or (r or 0)*s) end
        if w.mark=="bun" then q(.41,.07,.18,.18,w.hair,1) end
        q(.22,.66,.56,.22,w.coat,.11)
        q(.29,.17,.42,.42,w.hair,1)
        q(.32,.24,.36,.38,w.skin,1)
        if w.mark=="cap" then q(.29,.17,.42,.13,w.coat,.05) q(.25,.28,.5,.045,w.coat,.02)
        elseif w.mark=="shades" then q(.33,.36,.34,.085,0x101317,.03)
        elseif w.mark=="fringe" then q(.31,.22,.38,.1,w.hair,.05)
        elseif w.mark=="glasses" then for _,o in ipairs({.345,.515}) do local g=q(o,.35,.14,.14,w.skin,1) local e=Instance.new("UIStroke") e.Color=rgb(0x22272E) e.Thickness=math.max(1,s*.022) e.Parent=g end
        elseif w.mark=="moustache" then q(.4,.49,.2,.05,w.hair,.025)
        elseif w.mark=="beard" then q(.35,.48,.3,.16,w.hair,.07)
        elseif w.mark=="hat" then q(.33,.07,.34,.18,0xFFFFFF,.07) end
        return f
    end
    local function glyph(p,kind,x,y,s,color) -- icons of the pages, also only shapes
        local f=box(p,x,y,s,s,ink,1)
        local function q(ax,ay,aw,ah,r,k) return box(f,ax*s,ay*s,aw*s,ah*s,k or color,0,(r or 0)*s) end
        if kind=="today" then q(.1,.16,.8,.72,.14) q(.18,.38,.64,.42,.06,panel) q(.28,.06,.1,.2,.05) q(.62,.06,.1,.2,.05) q(.28,.48,.16,.16,.04)
        elseif kind=="stories" then q(.08,.14,.84,.56,.16) local t=q(.24,.56,.24,.24,.02) t.Rotation=45 for i=0,2 do q(.25+i*.2,.37,.1,.1,.05,panel) end
        elseif kind=="album" then q(.06,.1,.64,.6,.1) local t=q(.3,.3,.64,.6,.1) local e=Instance.new("UIStroke") e.Color=rgb(panel) e.Thickness=s*.06 e.Parent=t q(.42,.58,.4,.18,.05,panel)
        elseif kind=="ten" then text(f,0,0,s,s,"10",s*.86,color,mid,heavy)
        elseif kind=="season" then text(f,0,-.04*s,s,s*1.1,"★",s,color,mid,heavy)
        elseif kind=="people" then q(.34,.1,.32,.32,.16) q(.18,.5,.64,.38,.18)
        else for i=0,2 do q(.12+i*.28,.6-i*.24,.2,.3+i*.24,.05) end end
        return f
    end
    -- ---------- screens
    local gui=Instance.new("ScreenGui") gui.Name="NYDPhone" gui.IgnoreGuiInset=true gui.ResetOnSpawn=false gui.DisplayOrder=45 gui.ZIndexBehavior=Enum.ZIndexBehavior.Sibling
    gui.Parent=player:WaitForChild("PlayerGui")
    local low=Instance.new("ScreenGui") low.Name="NYDPhoneLine" low.IgnoreGuiInset=true low.ResetOnSpawn=false low.DisplayOrder=6 low.ZIndexBehavior=Enum.ZIndexBehavior.Sibling low.Parent=gui.Parent
    local W,H,U,tall=1280,720,1,false -- the screen in pixels, the size of small things on it
    -- the button: a small telephone with the number of unread letters
    local call=box(low,0,0,44,44,ink,.45,12,"TextButton") call.Name="Phone" call.Text="" call.Selectable=false call.Visible=false
    local rim=Instance.new("UIStroke") rim.Color=rgb(0xFFFFFF) rim.Transparency=.72 rim.Thickness=1.5 rim.Parent=call
    local body=box(call,14,8,16,28,paper,0,4) box(body,2,4,12,18,ink,0,2) box(body,6,24,4,2,ink,0,1)
    local dot=box(call,28,-5,20,20,0xFF5A45,0,99) local dotText=text(dot,0,0,20,20,"",12,0xFFFFFF,mid,heavy) dot.Visible=false
    -- the line of reputation
    local rep=box(low,0,0,176,20,ink,.3,8) rep.Visible=false
    local repLevel=text(rep,8,0,46,20,"",12,amber,left,heavy) local repBack=box(rep,54,8,70,4,line,0,2) local repFill=box(repBack,0,0,1,4,amber,0,2)
    local repGain=text(rep,128,0,44,20,"",12,mint,right,heavy)
    local repEnd,repSum=0,0
    -- the goal of a story
    local aim=box(low,0,0,300,30,ink,.2,11) aim.Visible=false box(aim,0,7,3,16,amber,0,2)
    local aimText=text(aim,12,0,280,30,"",13,paper,mid)
    -- a letter, a discovery, a finished task: one card at the left edge, one after another; nothing here can be pressed
    local queue,note={},nil
    local function clearNote() if note then note.f:Destroy() note=nil end end
    local function place() -- where the card stands on this screen
        local foot=street.on
        local w=tall and W-24 or math.min(W*.4,350*U)
        local y
        if tall and not foot then y=(G.life and G.life.hot and 590 or 386)*math.min(W/680,H/1160)
        else
            y=call.Position.Y.Offset+call.Size.Y.Offset+8
            if not foot and G.radio and G.radio.state().on then y=math.max(y,(G.chipY or 0)*(ui.scale or 1)+42*(ui.scale or 1)+6) end
            if tall then y+=52 end -- on foot the button ФОТО stands under the money: below it, or beside it
            if not input.TouchEnabled then y=math.max(y,H*.36) end
        end
        return tall and 12 or foot and 132 or 14,y,w
    end
    local function showNote(n)
        local x,y,w=place()
        local size=math.floor(13*U+.5)
        local small=n.kind=="feed"
        local icon=small and 0 or math.floor(38*U)
        local tx=icon+(small and 12 or 20)
        local tw=w-tx-12
        local body_=n.text or ""
        local h2=small and 0 or high(body_,size,tw)
        local h=small and math.floor(30*U) or math.max(icon+16,math.floor(30*U)+h2+8)
        local f=box(low,-w-20,y,w,h,ink,.1,14) f.Name="Note"
        box(f,0,10,3,h-20,n.color or amber,0,2)
        if n.who then face(f,10,8,icon,n.who)
        elseif not small then
            local s=box(f,10,8,icon,icon,n.color or amber,0,12) text(s,0,0,icon,icon,n.mark or "★",math.floor(20*U),ink,mid,heavy)
        end
        if small then text(f,tx,0,tw,h,n.title.."  •  "..body_,math.floor(12*U+.5),paper)
        else
            text(f,tx,6,tw-(n.cash and 76*U or 0),math.floor(20*U),n.title or "",math.floor(12*U+.5),n.color or amber,left,heavy)
            if n.cash then text(f,w-90*U,6,80*U,math.floor(20*U),"+"..cash(n.cash),math.floor(13*U+.5),mint,right,heavy) end
            para(f,tx,math.floor(26*U),tw,h2+4,body_,size,paper,n.font)
        end
        note={f=f,x=x,y=y,w=w,t=0,life=small and 4 or math.clamp(2.6+(utf8.len(body_) or 0)/19,4,11)}
    end
    local function tell(n)
        if n.kind=="feed" and #queue>2 then return end
        queue[#queue+1]=n
        while #queue>12 do table.remove(queue,1) end
    end
    K.tell=tell
    -- the level banner
    local glory,gloryNext=nil,{}
    local function showLevel(n)
        local s=math.min(1.25,(W-24)/420,H/370)
        local f=box(low,(W-420*s)/2,H*(tall and .33 or .3),420,96,ink,1) f.Name="Level"
        local z=Instance.new("UIScale") z.Scale=s z.Parent=f
        local back=box(f,0,8,420,80,ink,.18,16)
        local fade=Instance.new("UIGradient") fade.Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,1),NumberSequenceKeypoint.new(.25,0),NumberSequenceKeypoint.new(.75,0),NumberSequenceKeypoint.new(1,1)}) fade.Parent=back
        local a,b=box(f,210,8,0,2,amber),box(f,210,86,0,2,amber)
        local t1=text(f,0,14,420,30,"УРОВЕНЬ "..n.level,25,amber,mid,heavy)
        local new for _,q in ipairs(Career.titles) do if q[1]>n.from and q[1]<=n.level then new=q[2] end end
        local color for _,q in ipairs(Career.paints) do if q[1]>n.from and q[1]<=n.level then color=q end end
        local t2=text(f,0,43,420,20,new or Career.titleOf(n.level),15,paper,mid,heavy)
        local t3=text(f,0,63,420,18,"+"..cash(n.cash)..(color and "   •   НОВЫЙ ЦВЕТ: "..color[3] or ""),13,mint,mid)
        glory={f=f,a=a,b=b,t=0,x=(W-420*s)/2,list={t1,t2,t3},back=back}
        mix:chime()
    end
    -- ---------- state
    local function current()
        if not st then return end
        if st.run then local m=Career.byId[st.run.id] return m,st.run.step,m and m.steps[st.run.step] end
        if not st.skip and st.step<=#first.steps then return first,st.step,first.steps[st.step] end
    end
    local function open() return st~=nil and (st.step>#first.steps or st.skip==true) end -- the stories of the city are open
    local function count(t,list,key) local n=0 for i,x in ipairs(list) do if t[key and key(x,i) or x[1]] then n+=1 end end return n end
    local function found() return count(st.finds,Career.places) end
    local function posts() return count(st.cards,Career.cards,function(_,i) return "c"..i end) end
    local function owned(id) return string.find(player:GetAttribute("Owned") or "",'"'..id..'"',1,true)~=nil end
    local function wish(id) -- name and price of what one can save for
        for _,f in ipairs(R.flats) do if f.id==id then return f.title,f.price,"ДОМ" end end
        for _,m in ipairs(Motors) do if m.id==id then return (m.title or m.name).." "..(m.series or ""),m.price or 0,"МАШИНА" end end
    end
    local function goalText(step) return Career.fill(step.goal,Motors) end
    -- ---------- the way to the goal: the line, the arrow and the light column of module Life
    local navKey,navSpot,since
    local function inside() return player:GetAttribute("InApartment") or player:GetAttribute("InParking") or player:GetAttribute("InStore") end
    local function guide(force)
        local L=G.life
        if not L then return end
        local m,k,step=current()
        local to=step and Career.at(R,Life,step)
        if step and step.kind=="home" or L.race or L.hot or inside() then to=nil end
        if not to then
            if navSpot and L.nav==navSpot then L.go(nil) end
            navSpot,navKey=nil,nil return
        end
        local key=m.id..k
        if key~=navKey or force then
            if not force and L.nav and L.nav~=navSpot and L.manual then return end -- the player chose another way himself
            navKey=key navSpot={kind="story",icon="◆",name=step.name or m.title,p=to}
            L.go(navSpot,true)
        end
        if step.time and since and navSpot then
            local rest=math.ceil(step.time-(os.clock()-since))
            navSpot.name=(step.name or m.title)..(rest>0 and "  •  "..rest.." с" or "")
        end
        if step.hours and navSpot then navSpot.name=step.name.."  •  сейчас "..string.format("%02d:%02d",math.floor(Career.hour()),math.floor(Career.hour()%1*60)) end
    end
    function K.route(at,name) -- a way from a page of the phone
        local L=G.life
        if L then navKey=nil navSpot=nil L.go({kind="story",icon="◆",name=name,p=at},true) end
        K.close()
    end
    function K.chooseWelcome(mode)
        local now=os.clock()
        if st and st.welcome=="pending" and now>(K.welcomeAt or -1) then K.welcomeAt=now+.8 net:FireServer("welcome",mode) end
    end
    function K.quickWork()
        local L=G.life if not L then return end
        if st and st.welcome=="pending" then K.chooseWelcome("free") end
        if L.job and L.job.phase=="ride" then K.close() return end -- don't replace a paid route
        local at
        if inside() and G.estate then
            local id=player:GetAttribute("InParking") or player:GetAttribute("InApartment")
            for _,g in ipairs(G.estate.gates or {}) do if g.f.id==id then at=g.p break end end
            if not at and G.estate.homeGate then local g=G.estate.homeGate() at=g and g.p end
        end
        local spot=L.jobHint(at)
        if spot then navKey=nil navSpot=nil L.go(spot,true) K.close() end
    end
    function K.refreshPatrol()
        local now=os.clock() if now>(K.patrolAt or -1) then K.patrolAt=now+.65 net:FireServer("patrolList") end
    end
    function K.openShowcase()
        local E=G.estate if E then E.showcaseClear() E.showcaseRefresh() end
    end
    local function releasePatrolRoute()
        local L=G.life local old=K.patrolNav
        if L and old then
            if L.nav==old then
                L.go(K.patrolPrevious,K.patrolManual)
                navKey,navSpot=K.patrolStoryKey,K.patrolStorySpot
            elseif L.jobPrevious==old then
                -- If a legal trip began while this route was selected, let that trip keep
                -- its own navigation and restore the earlier route only when it ends.
                L.jobPrevious,L.jobManual=K.patrolPrevious,K.patrolManual
                navKey,navSpot=K.patrolStoryKey,K.patrolStorySpot
            end
        end
        K.patrolNav,K.patrolPrevious,K.patrolManual,K.patrolStoryKey,K.patrolStorySpot=nil,nil,nil,nil,nil
    end
    -- ===================================================================== the phone itself
    local view,page,sub=nil,"today",{today="earn",stories="letters",album="places",levels="homes",people="gang"}
    local draw
    local function readStories()
        K.unread=0 dot.Visible=false
        clearNote() for i=#queue,1,-1 do if queue[i].kind=="msg" then table.remove(queue,i) end end
    end
    function K.openWish() if view then page="wish" draw() end end
    function K.todayTab(key)
        if view and page=="today" and (key=="earn" or key=="daily" or key=="new") then sub.today=key draw() end
    end
    -- R151: what has come to the city since somebody was here last. Read once, and the mark goes
    function K.unreadNews() return st~=nil and st.welcome~="pending" and Career.level(st.xp or 0)>1 and (tonumber(st.news) or 0)<Career.NEWS end
    local function show(id) return function() K.close() local L=G.life local s=L and L.byId and L.byId[id] local who=id=="plates" and G.plates or id=="list" and G.port or id=="scrap" and G.scrap or id=="spray" and G.spray or id=="museum" and G.museum or id=="finds" and G.hamptons or (id=="caper" or id=="flight") and G.caper if who then local out={} who.pins(out) local q=out[id=="flight" and 2 or 1] s=q and {kind="story",icon="◆",name=q.name or "НОМЕРА",p=Vector3.new(q.x,0,q.z)} end if s then L.go(s,true) tell({kind="feed",title=s.name,text="отмечено на карте"}) end end end
    local function people(key) return function() page="people" sub.people=key draw() end end
    local NEWS={
        {"НАСТОЯЩИЕ БАССЕЙНЫ","У SOLITUDE, CEDAR HOUSE и VILLA AZUR вместо картинки настоящая чаша: плитка, ступени, свет под водой, стеклянный борт с видом на море. Можно плавать",0x35B8CE},
        {"ПЛАВНЕЕ НА ТЕЛЕФОНЕ","Солнце и тени обновляются реже, поэтому телефон меньше подтормаживает. Дороги MAPLE HILLS больше не блестят",0x7CF0A8},
        {"САЛОН ДЖЕТА","Включите автопилот и нажмите «В САЛОН»: джет летит сам, а вы ходите по салону, садитесь в любое кресло и смотрите в окно. У каждого из четырёх джетов свой салон, у больших есть диван, экран и спальня",0xC9A860},
        {"ДРУЗЬЯ НА БОРТУ","Друг подходит к вашему джету и жмёт «Войти в джет». Друзья из Roblox проходят сразу, остальных пускаете вы. Летите вместе на CAYO SOLARA",0x3FA7D6,"НА КАРТУ",show("jetline")},
        {"ОГОНЬ ИЗ СВОИХ ТРУБ","Хлопки и пламя вылетают точно из выхлопа каждой машины: сбоку, по центру, из четырёх труб сразу. У машин без видимой трубы она появилась",0xFF8A3A},
        {"ДВА НОВЫХ АВТО","LAMBERTI TEMPESTA SJ: V12, 352 км/ч, двери вверх, $860,000 в MERIDIAN. DORRIS-DOYCE KOHINOOR: роскошный внедорожник V12, $620,000 в ALDERMONT",0xC9D82A},
        {"HARBOR EXPRESSWAY","Хайвей вокруг всего острова: по четыре полосы в каждую сторону, плотный поток и подвесной мост. Семь въездов и ни одного светофора",0xF0A04E,"НА КАРТУ",show("highway")},
        {"ДОРОГИ БЕЗ БЛЕСКА","Сухой асфальт больше не отражает солнце. На нём следы шин, трещины, заплатки и люки, на FIFTH AVENUE и THIRD AVENUE красные автобусные полосы",0x9AA3AD},
        {"ЧАСЫ ЗАНОВО","Все шестнадцать моделей CORONEX пересобраны: полированный металл, огранённые камни, настоящие ушки и браслет из звеньев. Ваши часы уже новые",0xE0BB74,"НА КАРТУ",show("boutique_time")},
        {"ВОДА В БАССЕЙНАХ","В HORIZON PENTHOUSE, GLASS RIDGE, THE ALDEN HOUSE и DUNE HOUSE теперь можно плавать. В аквариуме плавают живые рыбы, купели на крышах кипят",0x46C4D6},
        {"CAYO SOLARA НА КАРТЕ","Остров появился на большой карте и на радаре: полоса, пляж, бунгало, пирс. Маршрут ведёт к джетам JETLINE, дальше пунктир над морем",0x2C7F92,"НА КАРТУ",show("solara")},
        {"НОВАЯ ЗАГРУЗКА","Кадры города вместо серого экрана, всё важное приходит до входа, а камера спускается с неба прямо к вам",0xE0B26A},
        {"THE ALDEN HOUSE","Особняк из светлого камня на E 72 STREET за $5,200,000: салон с роялем, бассейн в саду за стеной, терраса с купелью на крыше, гараж на четыре машины прямо с улицы",0xDCCFB4,"НА КАРТУ",show("home_alden")},
        {"LARKIN HOUSE","Кирпичный дом музыканта на W 72 STREET за $1,250,000: костёр и гирлянды в саду, крыша с телескопом, гараж на четыре машины. Посмотреть можно до покупки",0xB4623F,"НА КАРТУ",show("home_larkin")},
        {"КРЫШИ UPPER WEST SIDE","Поднимитесь по лестнице сбоку дома. С крыши на крышу ездят по тросам, люк ведёт в дом мимо сигнализации. Голубиная почта: письма на время, подряд платят больше",0xF2A32C,"НА КАРТУ",show("pigeon")},
        {"ДОМА UPPER EAST SIDE","Шесть особняков с дверью, лестницей и восемью вещами: сейф, часы, картина над камином. Вокруг квартала ходит охрана, ждите, пока она отвернётся",0xC9A860,"НА КАРТУ",show("house"..(#R.hills.HOUSES+8))},
        {"CAYO SOLARA","Остров далеко в океане: пальмы, бунгало на пляже и над водой, бар, пирс с водным мотоциклом и свой аэропорт. Там всегда лето. Билет продают в JETLINE",0x2FB7A8,"НА КАРТУ",show("jetline")},
        {"СВОЙ ДЖЕТ","Четыре машины в салоне JETLINE в аэропорту. Летите сами или включите автопилот: он взлетит, долетит и сядет. За чартерный рейс с гостями платят до $9,000",0x3D7BE0,"НА КАРТУ",show("jetline")},
        {"ФУРЫ NIGHT OWL","Пять стоянок по городу. Вскройте замок, зайдите в кузов, вынесите ящики к себе в багажник и уезжайте, пока водитель пьёт кофе. Дороже всего то, что у дальней стены",0xF2A32C,"НА КАРТУ",show("cargo1")},
        {"СУМКИ В БАГАЖНИК","Сумка полная? Положите её в багажник и идите в следующий дом. Влезает восемь: сумки, сейфы, ящики. Всё сразу берёт скупщик",0x7CCBA0},
        {"ДВЕРИ ВВЕРХ","У LAMBERTI, KONNIGSBERG, RIMARK и других гиперкаров двери поднимаются, у SILVER SHADE открываются назад. Встаньте рядом со своей машиной и нажмите «Открыть двери»: увидят все вокруг",0xFF8E62},
        {"ЗАПРАВКИ GASLIGHT","Две станции в центре. Выберите 87, 89 или 93, возьмите пистолет, открутите крышку и держите кнопку. Девяносто третий даёт +7% тяги на пять минут",0xF2A32C,"НА КАРТУ",show("gas83")},
        {"ЧЁРНЫЙ ЛАК","Чёрные машины, крыши и обвесы теперь блестят, а не выглядят матовым картоном",0xB8C4D4},
        {"МАГАЗИН GRAVEN","Готический дом на Пятой сменил имя и всю коллекцию: крылья и клинок из серебра, змея, мотылёк, огонь от подола. Двадцать вещей от $900",0xD3D6DC,"НА КАРТУ",show("boutique_relic")},
        {"НОВОЕ В PALISADE","Джерси 87, свитер с мостом, неоновое худи и велюровый костюм. Шорты тоже есть",0xFF8E62,"НА КАРТУ",show("style")},
        {"ПИДЖАКИ ПЕРЕШИТЫ","У CARDINAL & CROWE рукава, складки и запонки видно издалека. На вешалках и в витринах висит то, что продаётся",0x7CCBA0,"НА КАРТУ",show("boutique_crowe")},
        {"СОЛНЦЕ С ЛУЧАМИ","Зимнее солнце стоит низко над проспектами, вокруг него сияние и лучи. Если смотреть прямо на него, улица темнеет, как в жизни",0xFFC24A},
        {"СУГРОБЫ И СНЕГОВИКИ","Вдоль тротуаров лежат сугробы. Машина пробивает их насквозь, снег летит в стороны. Снеговики тоже долго не стоят",0xBFE3FF},
        {"ШЕСТНАДЦАТЬ НОВЫХ ЧАСОВ","CORONEX обновил всю витрину: хронографы, скелетон, радуга из камней. Стрелки показывают время города, камни блестят. От $9,500 до $600,000",0xE0BB74,"НА КАРТУ",show("boutique_time")},
        {"КОРОБКА ДЛЯ ЧАСОВ","Кнопка «МОИ ЧАСЫ» в телефоне открывает вашу коллекцию. Часы можно рассмотреть, надеть и поднять руку к глазам где угодно",0xE0BB74,"ОТКРЫТЬ",function() K.close() if G.watches then G.watches.open() end end},
        {"DUNE HOUSE","Стеклянный дом у океана в THE HAMPTONS за $3,900,000. Галерея на пять машин с видом на бассейн, ещё одна машина кружится на подиуме в холле. Осмотреть можно бесплатно",0xB08556,"НА КАРТУ",show("home_dunehouse")},
        {"ДОМ НА МАЯКЕ","MONTAUK LIGHT за $2,350,000: лифт в стеклянную комнату с фонарём, хозяин выбирает цвет луча для всего города. Гараж на четыре машины спрятан под дюной",0xFF5A4A,"НА КАРТУ",show("home_montauk")},
        {"THE HAMPTONS","Новый район на океане. Из КУИНСА на север по DUNE ROAD: пятнадцать особняков у дюн, старая деревня с мельницей и маяк, который ночью светит в море",0x7FC4E8,"НА КАРТУ",show("finds")},
        {"ПЛЯЖ С МЕТАЛЛОИСКАТЕЛЕМ","У лавки BEACH FINDS дают металлоискатель бесплатно. Чем чаще сигнал, тем ближе находка. Восемь редких вещей складываются в коллекцию за $150,000",0xFFC24A,"НА КАРТУ",show("finds")},
        {"БОРТ 407","Второе большое дело. Въезжаете на машине в самолёт прямо на взлёте, берёте золото над облаками и прыгаете с парашютом в Центральный парк. Доля от $150,000. Генерал Холт стоит у терминала LIBERTY FIELD",0xFFC24A,"НА КАРТУ",show("flight")},
        {"НОЧЬ В МУЗЕЕ","Первое большое дело, пять частей: фургон, темнота, крыша, золотое солнце и погоня. Доля от $140,000. Блик ждёт вас в саду у музея",0xFFC24A,"НА КАРТУ",show("caper")},
        {"МУЗЕЙ: ЕЩЁ ЧЕТЫРЕ КАРТИНЫ","В тёмных залах за лучами теперь шесть картин и камень. Весь заход стоит $61,000",0xF4ECD8,"НА КАРТУ",show("museum")},
        {"ОСТРОВ-КРЕПОСТЬ","У хозяина SOLITUDE теперь есть своё ПВО. Чужой вертолёт получает предупреждение, а потом ракету. Кто добрался до берега, того охрана вывозит на причал.",0x7CF0A8},
        {"ПУЛЬТ ОХРАНЫ","Стоит у дорожки к дому. С него ставят турели, гарнизон с вышками, забор с прожекторами и радар. Там же выбирают, кого пускать: только себя, друзей или банду.",0x38C8FF},
        {"ОБЛАВА НА ОСТРОВЕ","Вторая установка ПВО бьёт и по вертолёту полиции, а турели стреляют по спецназу. Можно держать оборону.",0xFFC24A},
        {"АВТОСАЛОН MERIDIAN","Новый зал гиперкаров на углу THIRD AVENUE и 34 ST. Внутри шесть машин от $690,000.",0x38C8FF,"НА КАРТУ",show("dealer_meridian")},
        {"TESSLER ROADSTER","1360 сил на электричестве: до сотни быстрее всех машин города, которые продаются за доллары. $780,000.",0xFF5A5A},
        {"ЕЩЁ ТРИ НОВИНКИ","LAMBERTI RIVOLTO с V12, MACLAURIN W-ONE с самым цепким шасси и RIMARK NEVARA R: 430 км/ч без капли бензина.",0xFFC24A},
        {"ГОРОД СРОССЯ С ОСТРОВОМ","Голого бетона по краям больше нет. Вокруг города газоны, деревья и живые изгороди, а за ними сразу начинаются жилые улицы.",0x9BE36C},
        {"INWOOD И CRESCENT STREET","Две новые улицы с домами по обе стороны: одна тянется вдоль всего запада города, другая вдоль востока.",0xFFC24A},
        {"ЗИМА ПО ВСЕМУ ОСТРОВУ","Снег теперь лежит везде, а не только в центре. Берег на юге скруглён.",0x9AD0FF},
        {"ВЕРТОЛЁТЫ МОЖНО СБИТЬ","Полицейский вертолёт падает от очередей из автомата, от половины прочности он дымится. Машины других игроков тоже можно сбить пулями или ракетой.",0xFF7A5C},
        {"ОСТРОВ SOLITUDE","Туда больше никто не приходит из ниоткуда. От двух звёзд прилетает вертолёт, и спецназ спускается по тросу.",0x9BE36C},
        {"ОХРАНА СТАЛА ОПАСНОЙ","Вдвое больше здоровья, стреляют быстрее и больнее. Без брони к инкассаторам и в аэропорт лучше не ходить.",0xFFC24A},
        {"МУЗЕЙ И ЛУЧИ","UPTOWN MUSEUM стоит на Пятой авеню напротив парка, вход свободный. В западных залах горят лучи: пройдите между ними, снимите картины или возьмите камень и отвезите коллекционеру в RIVERDALE без хвоста.",0xFFC24A,"НА КАРТУ",show("museum")},
        {"КВАРТАЛЫ У ПАРКА","По обе стороны Центрального парка новые улицы с высотками и особняками. По ним можно доехать прямо до RIVERDALE и QUEENS.",0x9BE36C},
        {"ГРАФФИТИ В REDWATER","Двенадцать больших стен. Встаньте у стены и рисуйте: работу увидят все, а каждая ваша стена платит раз в минуту. Соберите все двенадцать, и вы король района. На станции можно раскрасить и вагон, пока поезд стоит.",0xFF72B4,"НА КАРТУ",show("spray")},
        {"QUEENS ЗАСТРОЕН","Внутри кварталов шесть новых улиц: ряды кирпичных домов, дворы, гаражи, школа и парк.",0x9BE36C},
        {"QUEENS И ПРЕСС","Рабочий район на востоке острова. На свалке WILLETS POINT угнанную машину можно сдать под пресс: две звезды долой, деньги за металл и детали. Из деталей там же собирают старую машину, и она ваша.",0xFF8E62,"НА КАРТУ",show("scrap")},
        {"ГОНКА ПО ПАРКВЕЮ","Большой круг вокруг аэропорта и по мосту через бухту. Старт на OCEAN DRIVE.",0xF0795A},
        {"СПИСОК ПОКУПАТЕЛЯ","Двенадцать редких машин стоят в гаражах особняков RIVERDALE. Вскройте замок, уйдите от полиции и загоните машину в контейнер под краном в порту REDWATER. Чем целее машина, тем больше денег.",0xFFC24A,"НА КАРТУ",show("list")},
        {"ОДИН БОЛЬШОЙ ОСТРОВ","Все районы теперь соединены землёй: леса, набережная BATTERY PARK, мост через бухту и парквей вокруг аэропорта, по которому можно гонять по кругу.",0x9BE36C},
        {"ЗОЛОТОЙ ЧЕМОДАН","Раз в десять минут стоит где-то в городе. Кто его держит, тому платят $45 в секунду. Отнять просто: держитесь рядом три секунды.",0xFFC24A},
        {"ЗАЕЗД С СОСЕДОМ","Встаньте рядом с машиной другого игрока: появится кнопка. Финиш на другом конце города, дорогу выбираете сами.",0xFFC24A},
        {"ПОДНИМИТЕ ДРУГА","Рядом с другими вас не выводят из строя сразу: 14 секунд любой может помочь встать.",0x9BE36C},
        {"ЗАКАЗЫ НА МАШИНЫ","Горожане ищут машину с нужными улучшениями и платят больше, чем вы вложили.",0xFF8E62,"ОТКРЫТЬ",function() K.close() if G.market then G.market.open("order") end end},
        {"РАЙОН REDWATER","Кирпичный район у воды: поезд над улицей, баскетбол, доки, лоурайдер-пати.",0x7FDDEC,"НА КАРТУ",show("luna")},
        {"НОМЕРА","Российские или американские. Обычные, со своими цифрами или со своими буквами.",0xF1F5FB,"НА КАРТУ",show("plates")},
        {"БРОНЯ, ШИНЫ, КОЛЁСА","В мастерской гаража: броня держит ракету, шины не боятся пуль и шипов, колёса больше.",0xF1F5FB},
        {"КЛЮЧИ ДРУЗЬЯМ","Дайте другу или всей банде ездить на ваших машинах. Машина остаётся вашей.",0x7CF0A8,"ОТКРЫТЬ",people("keys")},
        {"НАГРАДА ЗА ГОЛОВУ","Чем больше у игрока звёзд, тем больше за него платят. Забрать может любой, не только полиция.",0xFF6A4C},
        {"НОВЫЕ МАШИНЫ","PICO и WAGON у UNCLE MO, SPIRIT и IMPERA в BROADWAY AUTO, FALKE GT в APEX MOTORSPORT и TITAN, который давит машины.",0xFFD479,"НА КАРТУ",show("dealer_auto")}}
    K.NEWS=NEWS
    -- These are just shortcuts to the existing pages/map. No job, duty, race or reward is started here.
    function K.openEarning(key)
        if not view then return end
        if key=="trade" then K.close() if G.trade then G.trade.open() end
        elseif key=="cargo" then if G.trade then G.trade.cargo() end K.close()
        elseif key=="frames" then page="album" sub.album="frames" K.pick=nil K.at=nil draw()
        elseif key=="patrol" then page="people" sub.people="patrol" K.pick=nil K.at=nil K.refreshPatrol() draw()
        elseif key=="swat" then page="people" sub.people="swat" K.pick=nil K.at=nil draw()
        elseif key=="crime" or key=="rob" or key=="leisure" then
            local L=G.life if not L then return end
            K.close()
            if not L.isOpen() then L.open() end
            if L.isOpen() and L.filterMap then L.filterMap(key=="crime" and "УГОН" or key=="rob" and "МАГАЗИНЫ" or "АКТИВНОСТИ") end
        end
    end
    local function header(p,w,msg,note_) text(p,0,0,w,24,msg,17,paper,left,heavy) if note_ then text(p,w-260,0,260,24,note_,12,dim,right) end end
    local function tabs(p,w,key,list,height_)
        local n=#list local bw=(w-(n-1)*8)/n
        for i,t in ipairs(list) do local on=sub[key]==t[1] button(p,(i-1)*(bw+8),0,bw,height_ or 36,t[2],12,on and amber or line,on and ink or paper,function() sub[key]=t[1] if G.pay then G.pay.pick(nil) end K.pick=nil K.at=nil if key=="people" and t[1]=="patrol" then K.refreshPatrol() elseif key=="people" and t[1]=="showcase" then K.openShowcase() end draw() end) end
    end
    local function scroll(p,x,y,w,h,tallness)
        local s=box(p,x,y,w,h,ink,1,nil,"ScrollingFrame") s.ScrollBarThickness=4 s.ScrollBarImageColor3=rgb(dim) s.ScrollingDirection=Enum.ScrollingDirection.Y s.CanvasSize=UDim2.fromOffset(0,tallness or 0)
        return s
    end
    local pages={} local season
    local function newsPage(p,y,w,h)
        if K.unreadNews() then st.news=Career.NEWS net:FireServer("news") end
        local list=scroll(p,0,y,w,h-y) list.Name="TodayNews" local cols=w>560 and 2 or 1 local cw=(w-10-(cols-1)*8)/cols local at={} for i=1,cols do at[i]=0 end
        for i,n in ipairs(NEWS) do local col=(i-1)%cols+1 local tall_=high(n[2],12,cw-30)+4 local rh=36+tall_+(n[4] and 42 or 6) local r=box(list,(col-1)*(cw+8),at[col],cw,rh,panel,0,13) r.Name="News_"..i
            text(r,14,8,cw-28,20,n[1],14,n[3],left,heavy) para(r,14,30,cw-28,tall_+4,n[2],12,paper) if n[4] then button(r,14,rh-42,130,34,n[4],12,amber,ink,n[5]).Name="NewsGo_"..i end at[col]+=rh+8 end
        list.CanvasSize=UDim2.fromOffset(0,math.max(table.unpack(at)))
    end
    local function welcome(p,w,h)
        text(p,0,0,w,30,"ДОБРО ПОЖАЛОВАТЬ",21,paper,left,heavy).Name="WelcomeTitle"
        para(p,0,34,w,44,"Нью-Йорк открыт сразу. Выберите, как провести первый день. Это можно изменить в телефоне позже.",14,dim)
        local width=tall and w or (w-12)/2 local height=126 local y=84
        local function choice(x,y_,mode,title,desc,accent)
            local r=box(p,x,y_,width,height,mode=="free" and 0x182A23 or panel,0,16) r.Name="WelcomeChoice_"..mode
            text(r,14,9,width-28,22,title,16,accent,left,heavy)
            para(r,14,35,width-28,39,desc,13,paper)
            button(r,12,78,width-24,44,mode=="free" and "СВОБОДНАЯ ПОЕЗДКА" or "ИСТОРИЯ ОСКАРА",12,mode=="free" and amber or line,mode=="free" and ink or paper,function() K.chooseWelcome(mode) end).Name="Welcome_"..mode
        end
        choice(0,y,"free","ГОРОД ВАШ","Без обязательных заданий. Машина ждёт в вашем паркинге.",mint)
        choice(tall and 0 or width+12,tall and y+height+10 or y,"story","ПЕРВЫЕ СУТКИ","Знакомство с городом, бонусы за дела. Историю можно поставить на паузу.",amber)
        y+=tall and height*2+20 or height+12
        local half=(w-10)/2
        button(p,0,y,half,44,"НА СТАРТ ГОНКИ",12,line,paper,K.quickWork).Name="WelcomeWork"
        button(p,half+10,y,half,44,"ВЫБРАТЬ ЦЕЛЬ",12,line,paper,K.openWish).Name="WelcomeGoal"
        local directions=player:GetAttribute("GuestVisit") and "Вы в гостях: выйдите через дверь. Своя машина ждёт в вашем паркинге. На карте гонки, дела и места города."
            or "Как выехать: в квартире найдите «ЛИФТ • ПАРКИНГ», подойдите к машине и нажмите «Выехать». На карте гонки, дела, магазины и места города."
        para(p,0,y+54,w,h-y-54,directions,13,dim).Name="WelcomeDirections"
    end
    function pages.today(p,w,h)
        if st.welcome=="pending" then welcome(p,w,h) return end
        local n,have,need=Career.level(st.xp)
        local a=box(p,0,0,w,78,panel,0,16)
        local b=box(a,12,12,54,54,amber,0,99) text(b,0,0,54,54,tostring(n),24,ink,mid,heavy)
        local wide=w>560 text(a,80,11,w-92-(wide and 308 or 0),20,player:GetAttribute("Title") or Career.titleOf(n),16,paper,left,heavy)
        local function site(p_,x,y_,ww,hh,label,name_,bg,fg,fn) button(p_,x,y_,ww,hh,label,11,bg,fg,function() K.close() fn() end).Name=name_ end
        local row=wide and a or p local x0,y0,ww,hh=w-308,7,98,28 if not wide then x0,y0,ww,hh=0,86,(w-16)/3,38 end
        site(row,x0,y0,ww,hh,"РЫНОК МАШИН","CarMarket",0xC2281F,0xFFF6DE,function() if G.market then G.market.open("buy") end end) -- R89
        site(row,x0+ww+(wide and 4 or 8),y0,ww,hh,"КОЛЛЕКЦИЯ","Collection",0xFFC94A,0x14171B,function() if G.perks then G.perks.open() end end) -- R91
        site(row,x0+2*(ww+(wide and 4 or 8)),y0,ww,hh,"МОИ ЧАСЫ","Watches",0xE0BB74,0x1A120C,function() if G.watches then G.watches.open() end end) -- R167
        bar(a,80,38,w-96,8,need>0 and have/need or 1)
        text(a,80,50,w-96,18,need>0 and spaced(have).." / "..spaced(need).."   •   за уровень "..(n+1)..": "..cash(Career.gift(n+1)) or "Высший уровень. Дальше только небо.",12,dim)
        local y=wide and 88 or 132
        local g=box(p,0,y,w,62,panel,0,16)
        local name,price,kind if st.goal then name,price,kind=wish(st.goal) end
        if not name and c.Rise then local up=c.Rise.next(R,player) if up then name,price,kind=up.title,up.price,"СЛЕДУЮЩИЙ ДОМ" end end
        if name and price>0 then
            local k=math.clamp((player:GetAttribute("Cash") or 0)/price,0,1)
            text(g,14,8,w-150,16,k>=1 and "МОЖНО ПОКУПАТЬ" or "КОПИМ НА  •  "..kind,11,k>=1 and mint or amber,left,heavy)
            text(g,14,23,w-150,18,name.."   "..cash(price),14,paper)
            bar(g,14,46,w-190,6,k,k>=1 and mint or amber) text(g,w-172,39,44,18,math.floor(k*100).."%",12,dim,right)
        else text(g,14,10,w-150,18,"НА ЧТО КОПИМ?",14,paper,left,heavy) text(g,14,31,w-150,18,"Выберите машину или дом",12,dim) end
        button(g,w-116,10,104,42,name and "ИЗМЕНИТЬ" or "ВЫБРАТЬ",12,amber,ink,K.openWish).Name="GoalSelect"
        y+=72
        -- Today starts with ways to play, not a task list. The original daily tasks remain one tap away.
        local tw=(w-16)/3
        for i,t in ipairs({{"earn","ЧЕМ ЗАНЯТЬСЯ"},{"daily","ЗАДАНИЯ ДНЯ"},{"new",K.unreadNews() and "НОВОЕ  •" or "НОВОЕ"}}) do
            local on=sub.today==t[1]
            button(p,(i-1)*(tw+8),y,tw,44,t[2],12,on and amber or line,on and ink or paper,function() K.todayTab(t[1]) end).Name="TodayTab_"..t[1]
        end
        y+=52
        if sub.today=="new" then newsPage(p,y,w,h) return end
        if sub.today~="daily" then
            local L=G.life local job=L and L.job
            local T=G.trade local line_,about,now_ if T then line_,about,now_=T.line() end
            if line_ then local e=button(p,0,y,w,26,"",12,now_ and 0x3A2C12 or panel,paper,function() if T.caseWay() then K.close() end end) e.Name="CityEvent" text(e,12,0,w-24,26,line_..(w>520 and "  •  "..about or ""),12,now_ and amber or dim,left,now_ and heavy or nil) y+=32 end
            local cols,rows=tall and 2 or 3,tall and 3 or 2 local cw=(w-(cols-1)*10)/cols local rh=math.min(tall and 104 or 86,math.floor((h-y-(rows-1)*8)/rows))
            local cards={
                {"trade","МОЙ БИЗНЕС",T and next(T.own) and "В кассах "..cash(math.floor(T.total())).." и растёт" or "Киоск, кофейня, заправка. Доход, даже пока вас нет.",0xFFD479},
                {"cargo",T and T.sky and "ГРУЗ: ОТМЕНИТЬ" or "ВОЗДУШНЫЙ ГРУЗ",T and T.sky and (T.sky.phase=="pick" and "Забрать: " or "Сдать: ")..T.sky.name or "С крыши на крышу по воздуху.",0x7FDDEC},
                {"crime","ДЕЛА И УГОНЫ","Банк вдвоём, дома на холмах, скупка машин.",amber},
                {"rob","НАЛЁТЫ","Кассы и небольшие банки.",0xFF8E62},
                {"leisure","ГОНКИ И ПРЫЖКИ","Старты и парашют на карте.",paper},
                {"swat","UNIT 9","Стать спецназом и ловить других игроков.",blue},
            }
            for i,t in ipairs(cards) do
                local r=button(p,(i-1)%cols*(cw+10),y+math.floor((i-1)/cols)*(rh+8),cw,rh,"",13,panel,paper,function() K.openEarning(t[1]) end)
                r.Name="TodayEarn_"..t[1]
                text(r,12,7,cw-24,21,t[2],14,t[4],left,heavy)
                para(r,12,31,cw-24,rh-37,t[3],12,dim)
            end
            return
        end
        -- A scrollable daily page preserves every original task, amount, progress and reset time
        -- even on the short landscape phone, without squeezing labels below readability.
        local daily=scroll(p,0,y,w,h-y) daily.Name="TodayDailyTasks"
        local ww=w-10 local yy=0 local each=tall and 80 or 62
        if st.days>0 then
            text(daily,0,0,ww,20,"СЕРИЯ: "..plural(st.days,"ДЕНЬ","ДНЯ","ДНЕЙ"),12,amber,left,heavy)
            yy=24
        end
        for i,t in ipairs(Career.tasks(st.day)) do
            local done=st.paid[i]==1
            local r=box(daily,0,yy,ww,each-6,done and 0x15291F or panel,0,13) r.Name="TodayDaily_"..i
            local long=(utf8.len(t.text) or 0)*7.4>ww-140
            local label=para(r,14,long and 5 or 7,ww-120,long and each-32 or 18,t.text,long and 12 or 13,done and mint or paper,bold) label.TextYAlignment=Enum.TextYAlignment.Center
            text(r,ww-104,6,92,18,done and "ГОТОВО" or cash(t.cash),13,done and mint or 0xFFD98A,right,heavy)
            local now_=math.min(st.prog[i],t.need)
            if not done then bar(r,14,each-18,ww-120,5,now_/t.need) text(r,ww-104,each-26,92,18,spaced(now_).." / "..spaced(t.need),11,dim,right) end
            yy+=each
        end
        local left_=86400-os.time()%86400
        local all=st.paid[1]+st.paid[2]+st.paid[3]==3
        local bottom=tall and 36 or 30
        para(daily,0,yy-2,ww,bottom,(all and "На сегодня всё. " or "Все три: ещё "..cash(Career.ALL.cash+Career.ALL.step*math.min(st.days+1,8))..". ").."Новые через "..math.floor(left_/3600).." ч "..math.floor(left_%3600/60).." мин. Серия вас подождёт.",11,dim).Name="TodayDailyFooter"
        daily.CanvasSize=UDim2.fromOffset(0,yy+bottom+4)
        daily.CanvasPosition=Vector2.new(0,math.min(K.dailyAt or 0,math.max(0,yy+bottom+4-(h-y))))
        daily:GetPropertyChangedSignal("CanvasPosition"):Connect(function() K.dailyAt=daily.CanvasPosition.Y end)
    end
    function pages.wish(p,w,h)
        header(p,w-110,"НА ЧТО КОПИМ") button(p,w-100,-4,100,34,"НАЗАД",12,line,paper,function() page="today" draw() end)
        local list={}
        for _,f in ipairs(R.flats) do if f.price>0 and not owned(f.id) then list[#list+1]={f.id,f.title,f.price,"дом"} end end
        for _,m in ipairs(Motors) do if not m.hidden and not m.street and not m.auctionOnly and (m.price or 0)>0 and not owned(m.id) then list[#list+1]={m.id,(m.title or m.name).." "..(m.series or ""),m.price,m.top.." км/ч"} end end
        table.sort(list,function(a,b) return a[3]<b[3] end)
        local s=scroll(p,0,40,w,h-40,#list*52)
        if #list==0 then para(s,4,10,w-20,60,"Всё, что продаётся в городе, уже ваше.",15,dim) end
        for i,q in ipairs(list) do
            local on=st.goal==q[1]
            local r=button(s,0,(i-1)*52,w-12,46,"",13,on and 0x3A2C18 or panel,paper,function() net:FireServer("goal",q[1]) st.goal=q[1] page="today" draw() end)
            text(r,14,5,w-190,20,q[2],14,paper) text(r,14,24,w-190,17,q[4],12,dim)
            text(r,w-172,5,146,20,cash(q[3]),14,0xFFD98A,right,heavy) text(r,w-172,24,146,17,math.floor(math.min(1,(player:GetAttribute("Cash") or 0)/q[3])*100).."%",12,dim,right)
        end
    end
    function pages.stories(p,w,h)
        tabs(p,w,"stories",{{"letters","ПЕРЕПИСКА"},{"city",open() and "ИСТОРИИ ГОРОДА  "..count(st.side,Career.side,function(x) return x.id end).."/"..#Career.side or "ИСТОРИИ ГОРОДА"}})
        local y=46
        local m,k,step=current()
        if step then
            local r=box(p,0,y,w,74,0x2A2114,0,14)
            face(r,10,14,46,step.say and step.say[#step.say][1] or m.who)
            text(r,68,8,w-250,16,m.title..(#m.steps>1 and "   "..k.." / "..#m.steps or ""),11,amber,left,heavy)
            local g=para(r,68,25,w-(tall and 150 or 262),42,goalText(step)..(st.run and (step.need or 1)>1 and "  ("..(st.run.n or 0).." из "..step.need..")" or ""),13,paper,bold) g.TextYAlignment=Enum.TextYAlignment.Center
            local to=Career.at(R,Life,step) and step.kind~="home"
            if to and not inside() then button(r,w-(tall and 82 or 186),tall and 6 or 16,tall and 74 or 92,tall and 32 or 42,"ПУТЬ",12,amber,ink,function() K.close() guide(true) end) end
            local sure=K.sure==m.id
            button(r,w-(tall and 82 or 88),tall and 40 or 16,tall and 74 or 80,tall and 30 or 42,sure and "ТОЧНО?" or "ПОЗЖЕ",11,sure and 0x8C3A2C or line,paper,function()
                if K.sure~=m.id then K.sure=m.id draw() return end
                K.sure=nil
                if st.run then net:FireServer("drop") st.run=nil else net:FireServer("skip",true) st.skip=true end
                draw()
            end)
            y+=84
        elseif st.skip and st.step<=#first.steps then
            local r=box(p,0,y,w,52,panel,0,14) text(r,14,0,w-170,52,"История «Первые сутки» ждёт",13,dim)
            button(r,w-140,7,130,38,"ПРОДОЛЖИТЬ",12,amber,ink,function() if st.welcome=="pending" then K.chooseWelcome("story") else net:FireServer("skip",false) st.skip=nil draw() end end)
            y+=62
        end
        if sub.stories=="letters" then
            local s=scroll(p,0,y,w,h-y)
            local at=0
            for _,id in ipairs(st.log) do
                local who,msg=Career.line(id)
                if who then
                    msg=Career.fill(msg,Motors)
                    local tw=math.min(w-76,430) local hh=high(msg,14,tw)
                    face(s,0,at+2,40,who)
                    local b=box(s,48,at,tw+24,hh+34,panel,0,14)
                    text(b,12,6,tw,16,Career.who[who].name.."  •  "..Career.who[who].role,11,paper,left,heavy).TextColor3=rgb(Career.who[who].color):Lerp(Color3.new(1,1,1),.35)
                    para(b,12,24,tw,hh+4,msg,14,paper)
                    at+=hh+44
                end
            end
            if at==0 then para(s,4,8,w-20,40,"Писем пока нет.",14,dim) end
            s.CanvasSize=UDim2.fromOffset(0,at) s.CanvasPosition=Vector2.new(0,math.max(0,at-(h-y)))
        else
            local rh=tall and 80 or 68
            local s=scroll(p,0,y,w,h-y,(#Career.side+1)*rh)
            do -- R71: the first scene once more
                local r=box(s,0,#Career.side*rh,w-12,rh-6,panel,0,14) r.Name="ArrivalAgain"
                face(r,10,10,42,"vince")
                text(r,64,8,w-190,18,"ПРИЛЁТ",14,paper,left,heavy)
                para(r,64,27,w-190,rh-34,"ВИНС  •  Как всё началось. Полторы минуты.",11,dim)
                button(r,w-116,10,94,42,"СМОТРЕТЬ",11,amber,ink,function()
                    K.close()
                    task.delay(.15,function() if not (G.story and G.story.play(false)) then ui:message("СЦЕНУ МОЖНО ПОСМОТРЕТЬ ПЕШКОМ, БЕЗ РОЗЫСКА И ЗАКАЗА",3,c.now()) end end)
                end).Name="ArrivalPlay"
            end
            for i,q in ipairs(Career.side) do
                local done,here=st.side[q.id],st.run and st.run.id==q.id
                local free=open()
                local r=box(s,0,(i-1)*rh,w-12,rh-6,done and 0x15291F or panel,0,14)
                if free then face(r,10,10,42,q.who) else box(r,10,10,42,42,line,0,99) text(r,10,10,42,42,"?",18,dim,mid,heavy) end
                text(r,64,8,w-190,18,free and q.title or "ИСТОРИЯ "..i,14,done and mint or paper,left,heavy)
                para(r,64,27,w-190,rh-34,free and Career.who[q.who].name.."  •  "..q.hook or "Откроется после истории «Первые сутки»",11,dim)
                if done then text(r,w-122,0,100,62,"ГОТОВО",12,mint,right,heavy)
                elseif here then text(r,w-122,0,100,62,"ИДЁТ",12,amber,right,heavy)
                elseif free and not st.run then button(r,w-116,10,94,42,"ПОЕХАТЬ",11,amber,ink,function() K.route(Career.stand(R,Life,q.at).Position,Career.who[q.who].name) end) end
            end
        end
    end
    function pages.album(p,w,h)
        local f,q=found(),posts()
        local journal=st.frames or {} local seen,today=journal.seen or {},journal.day==Career.day() and journal.today or {}
        tabs(p,w,"album",{{"places","МЕСТА "..f.."/"..#Career.places},{"cards",(tall and "ОТКР. " or "ОТКРЫТКИ ")..q.."/"..#Career.cards},{"frames","КАДРЫ "..Career.frameCount(seen).."/"..#Career.frames}},44)
        if sub.album=="frames" then
            local pick=K.pick or 1 local item=Career.frames[pick] or Career.frames[1]
            local dh=tall and 184 or 145
            local d=box(p,0,50,w,dh,seen[item.id] and 0x15291F or panel,0,16) d.Name="CityFrameCard"
            text(d,14,9,w-(tall and 132 or 160),22,item.name,14,paper,left,heavy)
            local paid=Career.frameCount(today)
            text(d,14,31,w-(tall and 134 or 152),18,"СЕГОДНЯ  "..cash(paid*Career.FRAME_CASH).." / "..cash(Career.FRAME_MAX*Career.FRAME_CASH),12,mint,left,heavy).Name="CityFrameDaily"
            local status=player:GetAttribute("WalletTemporary") and "КОШЕЛЁК ВРЕМЕННО НЕДОСТУПЕН" or today[item.id] and "БОНУС СЕГОДНЯ УЖЕ ПОЛУЧЕН" or paid>=Career.FRAME_MAX and "КАДР БЕЗ БОНУСА" or "+"..cash(Career.FRAME_CASH).." ЗА КАДР  •  БЕЗ ТАЙМЕРА"
            text(d,14,54,w-28,18,status,12,amber,left,heavy)
            para(d,14,78,w-28,dh-85,item.hint.." Откройте ФОТО и нажмите СНЯТЬ. Здесь останется отметка места. Снимок можно сохранить в галерею Roblox/устройства.",13,dim)
            local go=button(d,w-(tall and 114 or 132),6,tall and 106 or 124,44,"МАРШРУТ",12,amber,ink,function() K.route(Career.framePoint(R,pick),item.name) end) go.Name="CityFrameRoute"
            local top=50+dh+10 local cols=tall and 1 or 2 local cw=(w-12-(cols-1)*8)/cols
            local s=scroll(p,0,top,w,h-top,math.ceil(#Career.frames/cols)*52) s.Name="CityFrameList"
            for i,site in ipairs(Career.frames) do
                local marked=seen[site.id]
                local b=button(s,(i-1)%cols*(cw+8),math.floor((i-1)/cols)*52,cw,46,"",12,i==pick and 0x3A2C18 or marked and 0x1B2A2B or panel,paper,function() K.pick=i K.at=s.CanvasPosition.Y draw() end)
                b.Name="CityFrame_"..site.id
                text(b,12,0,26,46,marked and "✓" or "📷",15,marked and mint or dim,left,heavy)
                text(b,42,3,cw-50,22,site.name,12,paper,left,heavy)
                text(b,42,25,cw-50,17,today[site.id] and "СЕГОДНЯ ✓" or marked and "В АЛЬБОМЕ" or site.foot and "ПЕШКОМ" or "С МАШИНОЙ ИЛИ ПЕШКОМ",10,dim)
            end
            s.CanvasPosition=Vector2.new(0,K.at or 0)
            return
        end
        local isPlace=sub.album=="places"
        local list=isPlace and Career.places or Career.cards
        local pick=K.pick or 1
        local item=list[pick] or list[1]
        local have=isPlace and st.finds[item[1]] or not isPlace and st.cards["c"..pick]
        local dh=tall and 128 or 104
        local d=box(p,0,46,w,dh,have and (isPlace and panel or 0xEFE6D2) or panel,0,16)
        if isPlace then
            text(d,16,10,w-150,20,item[2],15,have and amber or paper,left,heavy)
            para(d,16,tall and 46 or 34,w-(tall and 32 or 160),dh-(tall and 50 or 40),have and item[6] or "Здесь вы ещё не были. Приезжайте, и место появится в альбоме.",13,have and paper or dim)
            button(d,w-(tall and 104 or 128),tall and 8 or 30,tall and 92 or 114,tall and 32 or 44,"МАРШРУТ",12,amber,ink,function() K.route(V(R.origin+item[3],0,item[4]),item[2]) end)
        else
            text(d,16,10,w-32,20,"№ "..pick.."   •   "..item[1],13,have and 0x8A5A34 or paper,left,heavy)
            para(d,16,34,w-32,dh-40,have and item[5] or "Открытка лежит где-то здесь. Искать её нужно пешком.",have and 17 or 13,have and 0x2E2A26 or dim,have and Enum.Font.Garamond or medium)
        end
        local cols=tall and 1 or 2 local cw=(w-12-(cols-1)*8)/cols
        local top=46+dh+10
        local s=scroll(p,0,top,w,h-top,math.ceil(#list/cols)*44)
        for i,x in ipairs(list) do
            local ok=isPlace and st.finds[x[1]] or not isPlace and st.cards["c"..i]
            local b=button(s,(i-1)%cols*(cw+8),math.floor((i-1)/cols)*44,cw,38,"",12,i==pick and 0x3A2C18 or ok and 0x1B2A2B or panel,paper,function() K.pick=i K.at=s.CanvasPosition.Y draw() end)
            text(b,12,0,24,38,ok and "✓" or tostring(i),ok and 15 or 11,ok and mint or dim,left,heavy) text(b,38,0,cw-46,38,isPlace and x[2] or x[1],12,ok and paper or dim)
        end
        s.CanvasPosition=Vector2.new(0,K.at or 0)
    end
    function pages.people(p,w,h)
        tabs(p,w,"people",{{"gang","БАНДА"},{"swat","SWAT"},{"list","ИГРОКИ"},{"keys","КЛЮЧИ"},{"guests","ГОСТИ"},{"showcase","АВТО"}},50)
        p=box(p,0,56,w,h-56,ink,1) h-=56
        if sub.people=="gang" then
            if G.gangs then G.gangs.page(p,w,h,{box=box,text=text,para=para,button=button,scroll=scroll,tall=tall,left=left,mid=mid,heavy=heavy,draw=function() if view and page=="people" and sub.people=="gang" then draw() end end,close=function() K.close() end,
                colors={panel=panel,line=line,ink=ink,paper=paper,dim=dim,mint=mint,amber=amber}}) end
            return
        end
        if sub.people=="swat" then
            if G.swat then G.swat.page(p,w,h,{box=box,text=text,para=para,button=button,scroll=scroll,tall=tall,left=left,mid=mid,heavy=heavy,draw=function() if view and page=="people" and sub.people=="swat" then draw() end end,close=function() K.close() end,
                colors={panel=panel,line=line,ink=ink,paper=paper,dim=dim,mint=mint,amber=amber}}) end
            return
        end
        if sub.people=="keys" then -- R147: who may take my cars, whose cars I may take
            if G.loans then G.loans.page(p,w,h,{box=box,text=text,para=para,button=button,scroll=scroll,tall=tall,left=left,mid=mid,heavy=heavy,draw=function() if view and page=="people" and sub.people=="keys" then draw() end end,close=function() K.close() end,
                colors={panel=panel,line=line,ink=ink,paper=paper,dim=dim,mint=mint,amber=amber}}) end
            return
        end
        if sub.people=="showcase" then
            local E=G.estate local st=E and E.showcaseState or {rows={}} local detail=st.detail
            local card=box(p,0,0,w,112,st.showing and 0x15291F or panel,0,16) card.Name="ShowcaseCard"
            local bw=tall and 124 or 154 local bx=w-bw-10
            text(card,14,9,bx-26,22,st.showing and "ПОКАЗ ОТКРЫТ" or "АВТОПОКАЗ",16,st.showing and mint or paper,left,heavy).Name="ShowcaseTitle"
            text(card,14,33,bx-26,18,st.car or "ЛИЧНАЯ МАШИНА",11,st.showing and mint or dim,left,heavy).Name="ShowcaseModel"
            if st.ready or st.showing then
                button(card,bx,7,bw,48,st.showing and "ЗАКРЫТЬ" or "ПОКАЗАТЬ",12,st.showing and line or amber,st.showing and paper or ink,function()
                    if E then E.showcaseAsk(st.showing and "stop" or "start") end
                end).Name="ShowcaseToggle"
            end
            local desc=st.showing and "Игроки рядом увидят модель и внешние доработки. Показ закроется через 2 минуты или когда вы уйдёте."
                or "Припаркуйте личное авто у дороги, выйдите и оставайтесь рядом. Показ добровольный, на 2 минуты."
            para(card,14,59,w-28,46,desc,13,dim).Name="ShowcaseHint"
            local y=120
            if detail then
                text(p,0,y,w-144,21,detail.car,16,paper,left,heavy).Name="ShowcaseInspectModel"
                text(p,0,y+23,w-144,20,detail.name,12,mint,left,heavy).Name="ShowcaseInspectorOwner"
                button(p,w-128,y,128,48,"НАЗАД",12,line,paper,function() E.showcaseBack() end).Name="ShowcaseBack"
                y+=56
                local mods=detail.mods or {}
                local list=scroll(p,0,y,w,math.max(40,h-y),math.max(60,#mods*54+42)) list.Name="ShowcaseDetails"
                para(list,8,2,w-24,38,"Смотрите машину рядом в городе. На карточке только установленные внешние детали.",12,dim)
                if #mods==0 then para(list,8,44,w-24,40,"Заводская внешность, без установленных доработок.",14,paper) end
                for i,row in ipairs(mods) do
                    local r=box(list,0,42+(i-1)*54,w-12,48,panel,0,10) r.Name="ShowcaseMod_"..i
                    text(r,12,4,w-38,17,row.label,11,dim,left,heavy)
                    text(r,12,22,w-38,21,row.value,14,paper,left,heavy)
                end
                return
            end
            text(p,0,y,w,26,"МАШИНЫ РЯДОМ",14,paper,left,heavy) y+=30
            local rows=st.rows or {}
            local list=scroll(p,0,y,w,math.max(40,h-y),math.max(60,#rows*66)) list.Name="ShowcaseList"
            if #rows==0 then para(list,8,6,w-24,52,st.ready==nil and "Получаем список машин рядом…" or "Пока никто рядом не открыл показ. Подойдите к машине игрока пешком.",13,dim) end
            for i,row in ipairs(rows) do
                local r=box(list,0,(i-1)*66,w-12,60,panel,0,12) r.Name="ShowcaseVehicle_"..row.uid
                local bx=w-142
                text(r,12,7,bx-22,22,row.car,14,paper,left,heavy)
                text(r,12,31,bx-22,20,row.name,12,mint,left,heavy)
                button(r,bx,6,118,48,"ОСМОТРЕТЬ",11,amber,ink,function() E.showcaseAsk("inspect",row.uid) end).Name="ShowcaseInspect_"..row.uid
            end
            return
        end
        if sub.people=="guests" then
            local E=G.estate local state=E and E.guestState or {} local permit=E and E.guestPermit() local visiting=player:GetAttribute("GuestVisit")
            local host=E and E.guestCanInvite() local dh=tall and 148 or 120
            local card=box(p,0,0,w,dh,host and 0x15291F or panel,0,16) card.Name="GuestPhoneCard"
            local bw=tall and 132 or 154 local bx=w-bw-8 local lw=bx-26
            text(card,14,9,lw,22,host and "ВЫ ДОМА" or visiting and "ВЫ В ГОСТЯХ" or permit and "ВИЗИТ ПРИНЯТ" or "ГОСТИ",15,host and mint or paper,left,heavy)
            if host then
                text(card,14,32,lw,20,"ГОСТИ "..(state.active or 0).."  •  ПРИГЛ. "..(state.pending or 0).."/2",12,mint,left,heavy)
                button(card,bx,6,bw,44,"ЗАВЕРШИТЬ",12,line,paper,function() E.guestEndHost() end).Name="GuestEndHost"
            elseif visiting or permit then
                button(card,bx,6,bw,44,visiting and "ВЫЙТИ" or "ОТМЕНИТЬ",12,amber,ink,function() E.guestLeave() if visiting then K.close() end end).Name="GuestLeave"
            end
            local desc=host and "Пригласите игрока пешком в городе. Он сам примет приглашение и войдёт через дверь. Общая квартира, без доступа к вашему паркингу."
                or visiting and "Вы в гостях. Паркинг и покупки недоступны; выход через дверь. Если хозяин уйдёт, вы вернётесь к входу."
                or permit and "До входа нужно добраться самостоятельно. Войдите через дверь квартиры в течение пяти минут."
                or "Войдите в свою квартиру, чтобы пригласить игрока из этого сервера. Приглашение не переносит его автоматически."
            para(card,14,57,w-28,dh-63,type(state.notice)=="string" and state.notice~="" and state.notice or desc,13,dim)
            if host then
                local people={} for _,q in ipairs(Players:GetPlayers()) do if q~=player and q:GetAttribute("OnFoot")==true and not q:GetAttribute("InApartment") and not q:GetAttribute("InParking") and not q:GetAttribute("InStore") and not q:GetAttribute("GuestVisit") and (q:GetAttribute("Wanted") or 0)==0 then people[#people+1]=q end end
                table.sort(people,function(a,b) return a.DisplayName<b.DisplayName end)
                local y=dh+8 text(p,0,y,w,24,"ИГРОКИ ПЕШКОМ В ГОРОДЕ",13,paper,left,heavy) y+=28
                local list=scroll(p,0,y,w,math.max(40,h-y),#people*58) list.Name="GuestPlayerList"
                if #people==0 then para(list,6,6,w-20,48,"Сейчас нет доступных игроков. Загляните позже.",13,dim) end
                for i,q in ipairs(people) do
                    local row=box(list,0,(i-1)*58,w-12,52,panel,0,12)
                    text(row,12,5,w-150,22,q.DisplayName,14,paper,left,heavy)
                    text(row,12,28,w-150,18,q:GetAttribute("Title") or "НОВИЧОК",11,dim)
                    button(row,w-132,4,112,44,"ПРИГЛАСИТЬ",11,amber,ink,function() E.guestInvite(q.UserId) end).Name="GuestInvite_"..q.UserId
                end
            end
            return
        end
        if sub.people=="patrol" then
            local state=K.patrol local dh=tall and 160 or 118
            local d=box(p,0,0,w,dh,state.duty and 0x15291F or panel,0,16) d.Name="PatrolCard"
            -- Derive both label widths from the actual button edge. A fixed 12-unit gutter
            -- stays separate after phone/tablet UIScale (previous formulas overlapped by one unit).
            local dutyWidth=tall and 133 or 164 local dutyX=w-dutyWidth-8
            local labelWidth=dutyX-14-12
            text(d,14,9,labelWidth,22,state.duty and "НА ДЕЖУРСТВЕ" or "СЛУЖБА ГОРОДА",15,state.duty and mint or paper,left,heavy).Name="PatrolTitle"
            text(d,14,32,labelWidth,18,"СЕГОДНЯ  "..cash(state.count*Career.PATROL_CASH).." / "..cash(Career.PATROL_MAX*Career.PATROL_CASH),12,mint,left,heavy).Name="PatrolDaily"
            local duty=button(d,dutyX,6,dutyWidth,44,state.duty and "ЗАВЕРШИТЬ" or "НА ДЕЖУРСТВО",12,state.duty and line or amber,state.duty and paper or ink,function() net:FireServer("patrolDuty",not state.duty) end) duty.Name="PatrolDuty"
            para(d,14,56,w-28,dh-63,K.patrolNotice or "Добровольные сообщения о видимых сигналах города. Подойдите пешком к месту. Без оружия, арестов и обязательных вызовов.",13,dim)
            local y=dh+8
            text(p,0,y,w-110,24,"ПОДТВЕРЖДЕННЫЕ СИГНАЛЫ",13,paper,left,heavy)
            button(p,w-102,y,102,36,"ОБНОВИТЬ",11,line,paper,function() K.refreshPatrol() end).Name="PatrolRefresh"
            y+=42
            local list=scroll(p,0,y,w,math.max(40,h-y),#state.cases*58) list.Name="PatrolCases"
            if #state.cases==0 then
                local msg=not state.duty and "Включите дежурство, если хочется помочь городу." or state.count>=Career.PATROL_MAX and "Сегодня все оплачиваемые вызовы завершены. Можно закончить дежурство без штрафа." or "Сейчас нет активных подтверждённых сигналов. Можно просто ездить по городу."
                para(list,6,6,w-20,72,msg,13,dim)
            end
            for i,case in ipairs(state.cases) do
                local site=Career.patrolSite(R,case.site)
                if site then
                    local selected=case.id==state.selected
                    local r=box(list,0,(i-1)*58,w-12,52,selected and 0x3A2C18 or panel,0,12) r.Name="PatrolCase_"..case.id
                    text(r,12,5,w-142,22,site.name,14,paper,left,heavy)
                    text(r,12,28,w-142,18,selected and "ПЕШКОМ  •  ПЕРЕДАТЬ СИГНАЛ" or "АКТИВНЫЙ СИГНАЛ  •  "..cash(Career.PATROL_CASH),11,dim)
                    button(r,w-122,4,102,44,selected and "ОТМЕНИТЬ" or "МАРШРУТ",12,selected and line or amber,selected and paper or ink,function()
                        if selected then K.patrolRoutePending=nil net:FireServer("patrolSelect",false)
                        elseif G.life and G.life.job and G.life.job.phase=="ride" then K.patrolNotice="СНАЧАЛА ЗАВЕРШИТЕ ТЕКУЩУЮ ПОЕЗДКУ" draw()
                        else K.patrolRoutePending=case.id net:FireServer("patrolSelect",case.id) end
                    end).Name="PatrolSelect_"..case.id
                end
            end
            return
        end
        local pay=G.pay -- R141: money from hand to hand
        if pay and pay.to then pay.page(p,w,h,{box=box,text=text,para=para,button=button,tall=tall,left=left,mid=mid,heavy=heavy,draw=function() if view and page=="people" and sub.people=="list" then draw() end end,colors={panel=panel,line=line,ink=ink,paper=paper,dim=dim,mint=mint,amber=amber}}) return end
        local all={player} for _,q in ipairs(Players:GetPlayers()) do if q~=player then all[#all+1]=q end end
        table.sort(all,function(a,b) if a==player or b==player then return a==player and b~=player end return (a:GetAttribute("Level") or 1)>(b:GetAttribute("Level") or 1) end)
        header(p,w,"СЕЙЧАС В ГОРОДЕ",plural(#all,"человек","человека","человек"))
        local s=scroll(p,0,34,w,h-34,#all*60)
        local tint={0x5B78C9,0x2F9C86,0xE0622E,0x9A62D6,0xC2436B,0x4F8E9E}
        for i,q in ipairs(all) do
            local r=box(s,0,(i-1)*60,w-12,54,q==player and 0x2A2114 or panel,0,14)
            local a=box(r,10,8,38,38,tint[(q.UserId or 0)%#tint+1],0,99) text(a,0,0,38,38,tostring(q:GetAttribute("Level") or 1),15,0xFFFFFF,mid,heavy)
            local give=pay and q~=player and 104 or 0
            if give>0 then button(r,w-118,7,98,40,"ДАТЬ $",13,amber,ink,function() pay.pick(q) draw() end).Name="PayTo_"..q.UserId end
            local half=tall and w-76-give or w*.5-60-give/2
            text(r,60,8,half,19,q.DisplayName,14,paper) text(r,60,28,half,17,q:GetAttribute("Title") or "НОВИЧОК",11,amber,left,heavy)
            if not tall then
                local home=wish(q:GetAttribute("Home") or "studio") local car=wish(q:GetAttribute("LastCar") or "kanzo")
                local x=w*.5-give/2 text(r,x,8,w*.5-26-give/2,19,home or "",12,paper,right) text(r,x,28,w*.5-26-give/2,17,car or "",12,dim,right)
            end
        end
    end
    -- R56: the ladder of homes, the top of the city first
    local Rise=c.Rise
    local function ladder(p,w,h)
        local L=Rise.ladder(R)
        local mine=Rise.rung(R,player)
        local up=L[mine+1]
        local have=player:GetAttribute("Cash") or 0
        local top=box(p,0,44,w,58,panel,0,16)
        text(top,14,7,w-28,18,"ОТ СТУДИИ ДО ПЕНТХАУСА",11,amber,left,heavy) text(top,14,7,w-28,18,"ступень "..mine.." из "..#L,12,dim,right)
        if up then
            text(top,14,24,w-28,18,(have>=up.price and "Можно переезжать: " or "До следующего дома: ")..(have>=up.price and up.title or cash(up.price-have)),14,have>=up.price and mint or paper)
            bar(top,14,46,w-28,6,math.clamp(have/up.price,0,1),have>=up.price and mint or amber)
        else text(top,14,27,w-28,20,"Вы на самом верху. Весь город внизу.",14,mint) end
        local live={} for _,q in ipairs(Players:GetPlayers()) do if q~=player then local id=q:GetAttribute("Home") if id then live[id]=live[id] or {} table.insert(live[id],q.DisplayName) end end end
        local home=player:GetAttribute("Home") or "studio"
        local s=scroll(p,0,110,w,h-110,#L*62)
        for i=#L,1,-1 do
            local f=L[i] local ok=Rise.has(player,f.id) local here=home==f.id
            local r=box(s,0,(#L-i)*62,w-12,56,here and 0x3A2C18 or ok and 0x1B2A2B or i==mine+1 and 0x232C38 or panel,0,14)
            local dotc=box(r,12,12,32,32,ok and mint or i==mine+1 and amber or line,0,99) text(dotc,0,0,32,32,tostring(i),14,(ok or i==mine+1) and ink or dim,mid,heavy)
            local wide=w-(tall and 160 or 190)
            text(r,56,8,wide-56,20,f.title,tall and 13 or 15,(ok or i==mine+1) and paper or dim,left,heavy)
            local names=live[f.id]
            text(r,56,30,wide-56,17,(here and "Вы живёте здесь" or ok and "Ваш дом" or cash(f.price))..(names and "   •   сосед: "..names[1]..(#names>1 and " и ещё "..#names-1 or "") or ""),12,here and amber or ok and mint or dim)
            button(r,w-(tall and 114 or 124),8,tall and 92 or 102,40,ok and f.price>0 and "ВИД" or "ПУТЬ",12,i==mine+1 and amber or line,i==mine+1 and ink or paper,function()
                if ok and f.price>0 and street.on and not inside() then K.close() if G.rise then G.rise.play(f) end return end
                K.route(f.door.Position,f.title)
            end)
        end
        s.CanvasPosition=Vector2.new(0,math.max(0,(#L-mine-2)*62))
    end
    function pages.levels(p,w,h)
        tabs(p,w,"levels",{{"homes","МОИ ДОМА"},{"titles","УРОВЕНЬ И ТИТУЛЫ"}})
        if sub.levels=="homes" and Rise then ladder(p,w,h) return end
        p=box(p,0,46,w,h-46,ink,1) h-=46
        local n=Career.level(st.xp)
        header(p,w,"ВАШ ПУТЬ","уровень "..n.." из "..Career.MAX)
        local s_=st.stats
        local chips={{"Проехали",spaced(s_.km or 0).." км"},{"Побед",spaced(s_.wins or 0).." из "..spaced(s_.races or 0)},{"Цепочка",spaced(s_.chain or 0)},{"Быстрее всего",(s_.radar or 0).." км/ч"}}
        local cw=(w-24)/4
        for i,q in ipairs(chips) do local b=box(p,(i-1)*(cw+8),32,cw,48,panel,0,12) text(b,4,7,cw-8,14,q[1],tall and 10 or 11,dim,mid) text(b,4,23,cw-8,18,q[2],tall and 12 or 14,paper,mid,heavy) end
        text(p,0,90,w,18,"Нажмите на открытый титул, чтобы носить его",12,dim)
        local rows={}
        for _,q in ipairs(Career.titles) do rows[#rows+1]={at=q[1],title=q[2],id=q[1],ok=n>=q[1],on=st.title==tostring(q[1])} end
        for _,q in ipairs(Career.paints) do for _,r in ipairs(rows) do if r.at==q[1] then r.paint=q break end end end
        for _,q in ipairs(Career.paints) do local put for _,r in ipairs(rows) do put=put or r.at==q[1] end if not put then rows[#rows+1]={at=q[1],paint=q,ok=n>=q[1]} end end
        table.sort(rows,function(a,b) return a.at<b.at end)
        for _,q in ipairs(Career.extra) do rows[#rows+1]={title=q[2],how=q[3],id=q[1],ok=st.titles[q[1]]~=nil,on=st.title==q[1]} end
        local s=scroll(p,0,112,w,h-112,#rows*46)
        for i,r in ipairs(rows) do
            local b=button(s,0,(i-1)*46,w-12,40,"",12,r.on and 0x3A2C18 or r.ok and 0x1B2A2B or panel,paper,function()
                if not r.ok or not r.title then return end
                net:FireServer("title",not r.on and r.id or false) st.title=not r.on and tostring(r.id) or nil draw()
            end)
            text(b,12,0,60,40,r.at and "УР. "..r.at or "★",12,r.ok and amber or dim,left,heavy)
            text(b,70,r.how and 4 or 0,w-(r.paint and 260 or r.on and 190 or 90),r.how and 18 or 40,r.title or "",13,r.ok and paper or dim,left,heavy)
            if r.paint then box(b,w-186,11,18,18,r.paint[2],r.ok and 0 or .5,9) text(b,w-160,0,132,40,r.paint[3],11,r.ok and paper or dim) end
            if r.how then text(b,70,21,w-(r.on and 190 or 90),16,r.how,11,dim) end
            if r.on and not r.paint then text(b,w-130,0,102,40,"НОСИТЕ",11,amber,right,heavy) end
        end
    end
    local TABS={{"ten","ДЕСЯТКА"},{"today","СЕГОДНЯ"},{"season","СЕЗОН"},{"stories","ИСТОРИИ"},{"album","АЛЬБОМ"},{"people","ЛЮДИ"},{"levels","ПУТЬ"}}
    season=require(store:WaitForChild("Season")).client({G=G,player=player,Motors=Motors,palette=c.palette,net=function() return store:WaitForChild("SeasonNet",60) end,ui={box=box,text=text,para=para,button=button,scroll=scroll,rgb=rgb},
        tell=function(n) tell(n) end,draw=function() draw() end,open=function() return view~=nil and page=="season" end,close=function() K.close() end,chime=function() mix:chime() end}) K.season=season -- R114
    function pages.season(p,w,h) season.page(p,w,h) end
    function pages.ten(p,w,h) if G.ten then G.ten.page(p,w,h,{box=box,text=text,para=para,button=button,scroll=scroll,close=function() K.close() end}) end end -- R138
    function K.tenDraw() if view and page=="ten" then draw() end end
    function draw()
        if not view then return end
        if view.box then view.box:Destroy() end
        local PW,PH=tall and 400 or 760,tall and 730 or 440
        local s=math.min((W-14)/PW,(H-(tall and 96 or 14))/PH,1.32)
        local b=box(view.root,(W-PW*s)/2,(H-PH*s)/2+(tall and 14 or 0),PW,PH,ink,.02,26) b.Active=true view.box=b
        local z=Instance.new("UIScale") z.Scale=s z.Parent=b
        local e=Instance.new("UIStroke") e.Color=rgb(0x3A4656) e.Thickness=2 e.Parent=b
        -- the top line of a telephone
        view.clock=text(b,22,8,80,18,string.format("%02d:%02d",math.floor(Career.hour()),math.floor(Career.hour()%1*60)),13,paper,left,heavy)
        box(b,PW/2-30,13,60,7,0x232C38,0,4)
        for i=0,3 do box(b,PW-112+i*6,22-(5+i*2.5),4,5+i*2.5,paper,0,1) end
        box(b,PW-82,12,20,10,paper,.55,3) box(b,PW-81,13,14,8,mint,0,2)
        button(b,PW-52,4,44,30,"×",22,line,paper,function() K.close() end)
        local rail=tall and 0 or 138
        local inner=box(b,(tall and 14 or rail+18),40,PW-(tall and 28 or rail+34),PH-(tall and 112 or 52),ink,1)
        for i,t in ipairs(TABS) do
            local on=page==t[1] or page=="wish" and t[1]=="today"
            local q
            local function selectPage()
                page=t[1] K.pick=nil K.at=nil if G.pay then G.pay.pick(nil) end
                if page=="stories" then readStories() end
                if page=="people" and sub.people=="patrol" then K.refreshPatrol() elseif page=="people" and sub.people=="showcase" then K.openShowcase() end draw()
            end
            if tall then q=button(b,8+(i-1)*55,PH-66,52,56,"",11,on and 0x3A2C18 or panel,paper,selectPage) glyph(q,t[1],15,7,22,on and amber or dim) text(q,0,34,52,16,t[2],8,on and paper or dim,mid)
            else q=button(b,12,38+(i-1)*47,rail,42,"",12,on and 0x3A2C18 or panel,paper,selectPage) glyph(q,t[1],12,9,24,on and amber or dim) text(q,46,0,88,42,t[2],12,on and paper or dim) end
            -- Opening the free-earning page no longer silently clears unread correspondence.
            if t[1]=="season" and season.waiting()>0 then local badge=box(q,tall and 37 or rail-18,3,14,14,amber,0,99) badge.Name="SeasonWaiting" text(badge,0,0,14,14,season.waiting()>9 and "+" or tostring(season.waiting()),9,ink,mid,heavy) end
            if t[1]=="stories" and K.unread>0 then
                local badge=box(q,tall and 37 or rail-18,3,14,14,0xFF5A45,0,99) badge.Name="StoriesUnread"
                text(badge,0,0,14,14,K.unread>9 and "+" or tostring(K.unread),9,0xFFFFFF,mid,heavy)
            end
        end
        if not tall then text(b,14,PH-68,rail,16,player.DisplayName or "",12,dim) text(b,14,PH-50,rail,20,cash(player:GetAttribute("Cash") or 0),16,mint,left,heavy) end
        if st then pages[page](inner,inner.Size.X.Offset,inner.Size.Y.Offset) else para(inner,4,10,300,40,"Телефон включается…",14,dim) end
    end
    function K.isOpen() return view~=nil end
    function K.guestRefresh() if view and page=="people" and sub.people=="guests" then draw() end end
    function K.showcaseRefresh()
        if not (view and page=="people" and sub.people=="showcase") then return end
        local old=view.box and (view.box:FindFirstChild("ShowcaseDetails",true) or view.box:FindFirstChild("ShowcaseList",true))
        local name,position=old and old.Name,old and old.CanvasPosition
        draw()
        local fresh=name and view.box:FindFirstChild(name,true)
        if fresh and position then fresh.CanvasPosition=position end
    end
    function K.close() if view then if G.pay then G.pay.pick(nil) G.pay.closed() end if page=="people" and sub.people=="showcase" and G.estate then G.estate.showcaseClear() end view.root:Destroy() view=nil K.sure=nil street.menu=false end end
    function K.open(which)
        local garage,visiting=c.state()
        if view then K.close() return end
        if garage or visiting or player:GetAttribute("InStore") or G.life and G.life.race or street.menu then return end
        if G.life then G.life.close() end
        if G.radio then G.radio.close() end
        local _,_,step=current()
        page=which or (st and st.welcome=="pending" and "today") or G.ten and G.ten.s and "ten" or (step and (step.kind=="goal" and "today" or "stories")) or "today"
        if not which and K.unreadNews() then page="today" sub.today="new" elseif sub.today=="new" then sub.today="earn" end
        if page=="stories" then sub.stories="letters" end
        if page=="people" and sub.people=="patrol" then K.refreshPatrol() elseif page=="people" and sub.people=="showcase" then K.openShowcase() end
        if street.on then street.menu=true street.clearInput() end
        local root=box(gui,0,0,0,0,0x05080C,.35,nil,"TextButton") root.Size=UDim2.fromScale(1,1) root.Text="" root.AutoButtonColor=false root.Activated:Connect(function() K.close() end)
        view={root=root}
        if page=="stories" then readStories() else clearNote() end
        net:FireServer("phone")
        draw()
    end
    call.Activated:Connect(function() K.open() end)
    input.InputBegan:Connect(function(io,used) if not used and io.KeyCode==Enum.KeyCode.T then K.open() end end)
    -- ===================================================================== the chain of good driving
    local ch={pts=0,mult=1,idle=0,near=0,serial=0,names={}}
    local flash_
    local WAIT=4
    local function link(name,pts,step_)
        ch.pts+=pts ch.idle=0
        if step_ then ch.mult=math.min(5,ch.n and ch.mult+1 or 1) ch.n=true end
        if ch.names[#ch.names]~=name then ch.names[#ch.names+1]=name if #ch.names>2 then table.remove(ch.names,1) end end
    end
    local function drop() ch={pts=0,mult=1,idle=0,near=0,serial=ch.serial,names={}} end
    function K.near() link("ВПРИТИРКУ",60,true) ch.near+=1 end
    local function settle() -- counted: returns the points
        local sum=math.floor(ch.pts*ch.mult/10)*10
        if sum>=100 then net:FireServer("chain",sum,ch.near) if sum>=300 then flash_={text="+"..spaced(sum),sub="ЦЕПОЧКА ЗАСЧИТАНА",tint=mint,till=os.clock()+1.7} end else sum=0 end
        drop()
        return sum
    end
    function K.chain(v,dt,contact,off) -- every frame at the wheel; what it returns goes to the driving points
        if ch.car~=v then local s=v.serial drop() ch.car=v ch.serial=s end
        if off then if ch.pts>0 then drop() ch.car=v ch.serial=v.serial end return 0 end
        local car=v
        if v.serial~=ch.serial or contact then
            local bad=ch.pts*ch.mult
            local s=v.serial
            drop() ch.serial=s ch.car=car
            if bad>=300 then flash_={text="ЦЕПОЧКА СОРВАЛАСЬ",sub="Чистая езда соберёт новую",tint=0xFF754B,till=os.clock()+1.5} end
            return 0
        end
        local speed=math.abs(v.speed)
        if v.slide>.35 and speed>40 then
            ch.drift=(ch.drift or 0)+dt link("ЗАНОС",v.slide*speed*dt*1.4,false)
            if ch.drift>1.1 then ch.drift=0 link("ЗАНОС",0,true) end
        else ch.drift=math.max(0,(ch.drift or 0)-dt) end
        if ch.pts>0 and speed>165 then -- speed keeps a chain alive for a while, it does not start one
            ch.fast=(ch.fast or 0)+dt if ch.fast>2 then ch.fast=0 link("СКОРОСТЬ",40,false) end
        end
        if ch.pts<=0 then return 0 end
        ch.idle+=dt
        if ch.idle<WAIT then return 0 end
        local sum=settle() ch.serial=v.serial ch.car=car
        return sum
    end
    function K.line() -- for the panel of points at the top (module Display)
        if ch.pts*ch.mult>=60 then return spaced(ch.pts).."   ×"..ch.mult,table.concat(ch.names,"  •  "),amber,1-ch.idle/WAIT end
        if flash_ and os.clock()<flash_.till then return flash_.text,flash_.sub,flash_.tint end
    end
    -- ===================================================================== people and postcards in the city
    local folder=Instance.new("Folder") folder.Name="NYDPeople" folder.Parent=workspace
    local cast={{who="oscar",at="home"},{who="rita",at="market"},{who="theo",at="start"}}
    for _,m in ipairs(Career.side) do if m.who~="theo" then cast[#cast+1]={who=m.who,at=m.at,story=m} else cast[3].story=m end end
    for i,p in ipairs(cast) do p.cf=Career.stand(R,Life,p.at) p.n=i end
    local function dressed(p) -- name and mark over the head
        local root=p.model.PrimaryPart
        local g=Instance.new("BillboardGui") g.Size=UDim2.fromOffset(190,58) g.StudsOffset=V(0,3.9,0) g.MaxDistance=75 g.LightInfluence=0 g.Adornee=root g.Parent=p.model
        local w=Career.who[p.who]
        for i,t in ipairs({{w.name,16,Color3.new(1,1,1)},{w.role,12,rgb(w.color):Lerp(Color3.new(1,1,1),.45)}}) do
            local l=Instance.new("TextLabel") l.BackgroundTransparency=1 l.Position=UDim2.fromOffset(0,18+(i-1)*20) l.Size=UDim2.fromOffset(190,20) l.Font=bold l.TextSize=t[2] l.TextColor3=t[3] l.TextStrokeTransparency=.4 l.Text=t[1] l.Parent=g
        end
        local far=Instance.new("BillboardGui") far.Size=UDim2.fromOffset(30,30) far.StudsOffset=V(0,6.4,0) far.MaxDistance=260 far.AlwaysOnTop=true far.LightInfluence=0 far.Adornee=root far.Enabled=false far.Parent=p.model
        local m=Instance.new("TextLabel") m.Size=UDim2.fromScale(1,1) m.BackgroundColor3=rgb(amber) m.TextColor3=rgb(ink) m.Font=heavy m.TextSize=20 m.Text="!" m.Parent=far
        local u=Instance.new("UICorner") u.CornerRadius=UDim.new(.5,0) u.Parent=m
        p.far=far
    end
    local function speak(p,msg)
        if p.bubble then p.bubble:Destroy() end
        local g=Instance.new("BillboardGui") g.Size=UDim2.fromOffset(230,58) g.StudsOffset=V(0,7.6,0) g.MaxDistance=60 g.AlwaysOnTop=true g.LightInfluence=0 g.Adornee=p.model.PrimaryPart g.Parent=p.model
        local t=Instance.new("TextLabel") t.Size=UDim2.fromScale(1,1) t.BackgroundColor3=rgb(ink) t.BackgroundTransparency=.12 t.TextColor3=rgb(paper) t.Font=medium t.TextSize=14 t.TextWrapped=true t.Text=msg t.Parent=g
        local u=Instance.new("UICorner") u.CornerRadius=UDim.new(0,14) u.Parent=t local d=Instance.new("UIPadding") d.PaddingLeft=UDim.new(0,10) d.PaddingRight=UDim.new(0,10) d.Parent=t
        p.bubble=g task.delay(5,function() if p.bubble==g then g:Destroy() p.bubble=nil end end)
    end
    local function waiting(p) return p.story and st and open() and not st.run and not st.side[p.story.id] end
    local function crowd(x,z,foot)
        for _,p in ipairs(cast) do
            local d=(p.cf.X-x)^2+(p.cf.Z-z)^2
            local want=d<(p.model and 270 or 230)^2 and not (inside() and foot) and (not p.story or p.who=="theo" or st and open())
            if want and not (p.model and p.model.Parent) then
                local ok,m=pcall(Peds.actor,folder,p.n*5+2,p.cf*C(0,.28,0),p.who=="theo" and "phone" or "talk")
                if ok and m then p.model=m pcall(function() m.PrimaryPart.Anchored=true end) dressed(p) end
            elseif not want and p.model then p.model:Destroy() p.model=nil p.bubble=nil end
            if p.model then
                p.far.Enabled=waiting(p)==true
                if foot and d<10*10 then
                    if not p.met and Career.idle[p.who] and not waiting(p) then p.met=true p.said=(p.said or math.random(0,3))%4+1 speak(p,Career.idle[p.who][p.said]) end
                elseif d>22*22 then p.met=false end
            end
        end
    end
    local cards={}
    local function mail(x,z,foot)
        for i,w in ipairs(Career.cards) do
            local at=V(R.origin+w[2],w[3]+2.6,w[4])
            local d=(at.X-x)^2+(at.Z-z)^2
            local want=st and not st.cards["c"..i] and d<160^2
            if want and not cards[i] then
                local m=Instance.new("Model") m.Name="NYDPostcard"
                local function part(size,cf,color,mat,alpha) local q=Instance.new("Part") q.Anchored=true q.CanCollide=false q.CanQuery=false q.CanTouch=false q.CastShadow=false q.Size=size q.CFrame=C(at)*cf q.Color=rgb(color) q.Material=mat or Enum.Material.SmoothPlastic q.Transparency=alpha or 0 q.Parent=m return q end
                local base=part(V(1.9,1.3,.08),C(),0xF6EBD2) m.PrimaryPart=base
                part(V(.36,.42,.1),C(.66,.34,0),0xC8472E) for k=0,2 do part(V(.8,.05,.1),C(.4,-.05-k*.2,0),0x8A7F6C) end part(V(.04,1,.1),C(-.1,0,0),0xC9BDA2)
                local halo=part(V(3.1,3.1,3.1),C(),0xFFD27A,Enum.Material.Neon,.86) halo.Shape=Enum.PartType.Ball
                local l=Instance.new("PointLight") l.Color=rgb(0xFFD9A0) l.Range=12 l.Brightness=1.3 l.Shadows=false l.Parent=base
                m.Parent=folder cards[i]={m=m,at=at}
            elseif not want and cards[i] then cards[i].m:Destroy() cards[i]=nil end
        end
    end
    local function tags() -- name and level over the cars of the others
        for uid,a in pairs(flow.remote) do
            if a.obj and a.obj.PrimaryPart and not a.obj:FindFirstChild("NYDTag") then
                local q=Players:GetPlayerByUserId(uid)
                if q then
                    local g=Instance.new("BillboardGui") g.Name="NYDTag" g.Size=UDim2.fromOffset(200,36) g.StudsOffset=V(0,6.4,0) g.MaxDistance=170 g.LightInfluence=0 g.Adornee=a.obj.PrimaryPart
                    local t=Instance.new("TextLabel") t.Size=UDim2.fromScale(1,1) t.BackgroundTransparency=1 t.Font=bold t.TextSize=14 t.TextColor3=rgb(paper) t.TextStrokeTransparency=.45 t.Text=q.DisplayName.."\n"..(q:GetAttribute("Title") or "") t.Parent=g
                    g.Parent=a.obj
                end
            end
        end
    end
    function K.offer(x,z,y,v) -- the big button of module Life, also a verified patrol scene
        local selected=K.patrolCase
        if selected and K.patrol.duty and street.on and not view and not inside() and math.abs(y or 0)<10
            and (player:GetAttribute("Wanted") or 0)==0 and not (player.Character and player.Character:FindFirstChildWhichIsA("Tool")) then
            if (selected.point.X-x)^2+(selected.point.Z-z)^2<24^2 then
                return "ПЕРЕДАТЬ СИГНАЛ  •  "..cash(Career.PATROL_CASH),function() net:FireServer("patrolReport",selected.id) end,true
            end
        end
        if not st or not open() or st.run or view then return end
        local foot=street.on
        if inside() or not foot and math.abs(v.speed)>9 or math.abs(y or 0)>14 then return end
        for _,p in ipairs(cast) do
            if waiting(p) and (p.cf.X-x)^2+(p.cf.Z-z)^2<(foot and 13 or 26)^2 then
                return "ПОГОВОРИТЬ  •  "..Career.who[p.who].name,function() if os.clock()>(K.asked or 0) then K.asked=os.clock()+1.5 net:FireServer("take",p.story.id) end end
            end
        end
    end
    -- Only a session number and the server's one-use token leave the device, never an image.
    function K.frameOpen(nonce) net:FireServer("frameOpen",nonce) end
    function K.frameClose(nonce) net:FireServer("frameClose",nonce) end
    function K.frameShutter(nonce,token) net:FireServer("frameShutter",nonce,token) end
    -- ===================================================================== what the server says
    net.OnClientEvent:Connect(function(op,a,b,d,e)
        if op=="state" then
            local before=st
            st=a since=a.since and os.clock()-a.since or nil
            K.state=st
            if st.welcome=="pending" and not K.welcomed then
                K.welcomed=true
                tell({kind="task",title="ДОБРО ПОЖАЛОВАТЬ",text="Город открыт. В телефоне — свободная поездка, история Оскара, гонки и дела.",mark="◆",color=mint})
            end
            if before and view then
                if before.welcome=="pending" and st.welcome~="pending" then
                    if st.welcome=="story" then page="stories" sub.stories="letters" readStories() end
                    draw()
                else local old=K.lastDraw or 0 if os.clock()-old>.9 then K.lastDraw=os.clock() draw() end end
            end
            if not before then guide() if view then draw() end end
            if not K.newsTold and K.unreadNews() then K.newsTold=true tell({kind="news",title="НОВОЕ В ГОРОДЕ",text="Чемодан с деньгами, заезды, номера, броня, район REDWATER. Всё в телефоне.",mark="★",color=amber}) end
        elseif op=="patrolState" then
            if type(a)~="table" then return end
            local previous=K.patrol.selected
            K.patrol=a K.patrolCase=nil
            if b then K.patrolNotice=b elseif previous and not a.selected then K.patrolNotice="СИГНАЛ ЗАКРЫТ" end
            for _,case in ipairs(a.cases or {}) do if case.id==a.selected then
                local site=Career.patrolSite(R,case.site)
                if site then K.patrolCase={id=case.id,point=site.p,name=site.name} end
            end end
            local L=G.life
            if K.patrolNav and (not K.patrolCase or K.patrolCase.id~=K.patrolNav.id) then releasePatrolRoute() end
            if K.patrolRoutePending and K.patrolCase and K.patrolCase.id==K.patrolRoutePending then
                K.patrolRoutePending=nil
                if L and L.job and L.job.phase=="ride" then
                    K.patrolNotice="СНАЧАЛА ЗАВЕРШИТЕ ТЕКУЩУЮ ПОЕЗДКУ" net:FireServer("patrolSelect",false)
                else
                    if L then
                        K.patrolPrevious,K.patrolManual=L.nav,L.manual K.patrolStoryKey,K.patrolStorySpot=navKey,navSpot
                        navKey=nil navSpot=nil K.patrolNav={kind="patrol",icon="◆",name="СИГНАЛ: "..K.patrolCase.name,p=K.patrolCase.point,id=K.patrolCase.id} L.go(K.patrolNav,true)
                    end
                    K.close()
                end
            elseif b then K.patrolRoutePending=nil end
            if view and page=="people" and sub.people=="patrol" then draw()
            elseif b then tell({kind="task",title="СЛУЖБА ГОРОДА",text=b,mark="◆",color=mint}) end
        elseif op=="frameOffer" then
            if G.photo and G.photo.frameOffer then G.photo.frameOffer(a,b,Career.frames[d],e) end
        elseif op=="frameDone" then
            local site=Career.frames[b]
            if not site then return end
            if st then
                st.frames=st.frames or {day=Career.day(),seen={},today={}}
                if st.frames.day~=Career.day() then st.frames.day=Career.day() st.frames.today={} end
                st.frames.seen[site.id]=1 if d>0 then st.frames.today[site.id]=1 end
            end
            if G.photo and G.photo.frameDone then G.photo.frameDone(a,d,e) end
            if d>0 or e then mix:chime() tell({kind="find",title="КАДР ГОРОДА: "..site.name,text="Место отмечено в альбоме; сам снимок в альбом не загружается.",cash=d>0 and d or nil,mark="📷",color=amber}) end
        elseif op=="msg" then
            local who,msg=Career.line(a)
            if not who then return end
            local w=Career.who[who]
            if st and (not view or page~="stories") then K.unread+=1 elseif not st then K.unread+=1 end
            if st then local n=st.log n[#n+1]=a if #n>40 then table.remove(n,1) end end
            if view and page=="stories" then draw() else tell({kind="msg",who=who,title=w.name.."  •  "..w.role,text=Career.fill(msg,Motors),color=w.color}) end
        elseif op=="xp" then
            repSum=(os.clock()<repEnd and repSum or 0)+a repEnd=os.clock()+2.6
            if st then st.xp=b end
            local n,have,need=Career.level(b)
            repLevel.Text="УР. "..n repGain.Text="+"..repSum repFill.Size=UDim2.new(need>0 and math.max(.03,have/need) or 1,0,1,0)
        elseif op=="level" then gloryNext[#gloryNext+1]={level=a,cash=b,from=d}
        elseif op=="find" then local w=Career.places[a] if st then st.finds[w[1]]=1 end mix:chime() tell({kind="find",title="ОТКРЫТО: "..w[2],text=w[6],cash=b,mark="◆",color=amber})
        elseif op=="card" then
            if st then st.cards["c"..a]=1 end mix:chime()
            tell({kind="find",title="ОТКРЫТКА "..d.." ИЗ "..#Career.cards,text=Career.cards[a][5],cash=b,mark="О.",color=0xE8D3A2,font=Enum.Font.Garamond})
        elseif op=="task" then mix:chime() tell({kind="task",title="ЗАДАНИЕ ДНЯ ГОТОВО",text=Career.tasks(st and st.day or Career.day())[a].text,cash=b,mark="✓",color=mint})
        elseif op=="day" then tell({kind="task",title="ВСЕ ТРИ ЗАДАНИЯ",text="Серия: "..plural(a,"день","дня","дней")..". Завтра будут новые.",cash=b,mark="★",color=amber})
        elseif op=="title" then tell({kind="task",title="НОВЫЙ ТИТУЛ",text=(Career.titleName(a) or "")..". Надеть его можно в телефоне, страница «Путь».",mark="★",color=amber})
        elseif op=="step" then if d and d>0 then mix:chime() end if st and a~="first" and e then st.side[a]=1 end
        elseif op=="feed" then tell({kind="feed",title=tostring(a),text=tostring(b),color=blue}) end
    end)
    -- ===================================================================== every frame: only the things that move
    local laid,slow,slower,purse,onFoot
    local function layout()
        local cam=workspace.CurrentCamera local vp=cam and cam.ViewportSize
        if not vp or vp.X<2 then return end
        if laid==vp and purse==G.purse and onFoot==street.on then return end
        onFoot=street.on
        if laid~=vp then K.close() clearNote() if glory then glory.f:Destroy() glory=nil end end
        laid,purse=vp,G.purse
        W,H,tall=vp.X,vp.Y,vp.X/vp.Y<1.17
        U=math.clamp(math.min(W/(tall and 390 or 844),H/(tall and 780 or 400)),1,1.3)
        local p=purse or {x=14,y=150,w=118,h=26}
        call.Position=UDim2.fromOffset(p.x+p.w+6,math.floor(p.y+p.h/2-22))
        if tall and not street.on then rep.Position=UDim2.fromOffset(p.x,math.floor(p.y-178*math.min(W/680,H/1160)-25)) -- upright at the wheel: above the map, the pedals are beside it
        else rep.Position=UDim2.fromOffset(p.x+p.w+58,math.floor(p.y+p.h/2+3)) end
        local aw=math.min(tall and W-150 or 380*U,W-40) local ah=math.floor((tall and 40 or 28)*U)
        aim.Size=UDim2.fromOffset(aw,ah) aimText.Size=UDim2.fromOffset(aw-20,ah) aimText.TextWrapped=tall
        aim.Position=UDim2.fromOffset(tall and W-aw-12 or (W-aw)/2,tall and 32 or (H<600 and 6 or 14))
    end
    function K.shown(i) return season.shown(i) end
    function K.locked(i) if i>18 then return season.locked(i) end local need=Career.paintLevel(i) local n=player:GetAttribute("Level") or 1 return n<need and need or nil end
    function K.guiding() return st==nil or not st.skip and st.step<=#first.steps end
    function K.tick(dt)
        layout()
        local garage,visiting=c.state()
        local now=os.clock()
        local L=G.life
        low.Enabled=not garage and not visiting
        if view and (garage or visiting or L and L.race) then K.close() end
        local busy=view~=nil
        call.Visible=not busy and not (street.on and street.menu)
        local news=K.unread+season.waiting()+(K.unreadNews() and 1 or 0) dot.Visible=news>0 if dot.Visible then dotText.Text=news>9 and "9+" or tostring(news) call.Rotation=now%6<.5 and math.sin(now*40)*5 or 0 else call.Rotation=0 end
        rep.Visible=now<repEnd and not busy
        -- the card at the left edge slides in, stays, slides out
        if note then
            note.t+=dt
            local k=note.t<.3 and note.t/.3 or note.t>note.life and math.max(0,1-(note.t-note.life)/.25) or 1
            k=1-(1-k)^3
            note.f.Position=UDim2.fromOffset(-note.w-20+(note.x+note.w+20)*k,note.y)
            if note.t>note.life+.25 then clearNote() end
        elseif #queue>0 and not glory and not busy and not garage then
            local map=L and L.busy and L.busy()
            local o=tall and street.on and G.arms and G.arms.goal -- upright on foot the lines of module Arms use the same strip
            local said=tall and not street.on and c.now()<(ui.toastUntil or 0) -- upright at the wheel a message of the car stands there
            if not map and not said and not (o and (o.frame.Visible or o.banner.Parent.Visible)) then showNote(table.remove(queue,1)) end
        end
        if glory then
            glory.t+=dt
            local k=1-(1-math.min(1,glory.t/.5))^3 local out=glory.t>3.6 and math.min(1,(glory.t-3.6)/.4) or 0
            for _,b in ipairs({glory.a,glory.b}) do b.Size=UDim2.fromOffset(300*k*(1-out),2) b.Position=UDim2.fromOffset(210-150*k*(1-out),b.Position.Y.Offset) end
            for _,t in ipairs(glory.list) do t.TextTransparency=math.max(1-k,out) end
            glory.back.BackgroundTransparency=.18+.82*math.max(1-k,out)
            if out>=1 then glory.f:Destroy() glory=nil end
        elseif #gloryNext>0 and not note and not busy and not garage then
            local _,_,toast=nil,nil,nil if L and L.busy then _,_,toast=L.busy() end
            if not toast then
                local n=table.remove(gloryNext,1)
                while #gloryNext>0 do local q=table.remove(gloryNext,1) n.level=q.level n.cash+=q.cash end
                showLevel(n)
            end
        end
        for i,p in pairs(cards) do p.m:PivotTo(C(p.at+V(0,.25*math.sin(now*2+i),0))*A(0,now*1.4+i,0)) end
        if street.on and ch.pts>0 then settle() end
        if now<(slow or 0) then return end
        slow=now+.25
        if view and page=="people" and sub.people=="showcase" and G.estate then G.estate.showcaseRefresh() end
        local m,k,step=current()
        local map,chip=false,false if L and L.busy then map,chip=L.busy() end
        guide()
        if L and L.busy then map,chip=L.busy() end
        local arms=G.arms and G.arms.goal and G.arms.goal.frame.Visible
        aim.Visible=step~=nil and (player:GetAttribute("Wanted") or 0)==0 and not busy and not map and not chip and not arms and not (L and L.race) and not (navSpot and L and L.nav==navSpot)
        if aim.Visible then
            local msg=goalText(step)..(st.run and (step.need or 1)>1 and "   "..(st.run.n or 0).." / "..step.need or "")
            aimText.Text=msg aimText.TextSize=tall and 12 or math.clamp(math.floor((aim.Size.X.Offset-24)/math.max(1,utf8.len(msg) or 1)/.6),10,math.floor(13*U))
        end
        if view and view.clock then view.clock.Text=string.format("%02d:%02d",math.floor(Career.hour()),math.floor(Career.hour()%1*60)) end
        if now<(slower or 0) then return end
        slower=now+.5
        local x,z
        if street.on then local _,r=c.character() if not r then return end x,z=r.Position.X,r.Position.Z else local v=K.car if not v then return end x,z=v.x,v.z end
        crowd(x,z,street.on) mail(x,z,street.on) tags()
    end
    local tick_=K.tick
    function K.tick(dt,v) K.car=v tick_(dt) end
    K.test={queue=queue,note=function() return note end,glory=function() return glory end,page=function(p,s) page=p if s then sub[p]=s end K.pick=nil draw() end,view=function() return view end,cast=cast,cards=cards,current=current,
        chain=function() return ch end,aim=aim,rep=rep,call=call,buttons=function() return view and view.box end}
    G.career=K
    net:FireServer("hello")
    return K
end
return Phone
