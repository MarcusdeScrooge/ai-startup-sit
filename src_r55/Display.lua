local UI={}
local Radar=require(script.Parent:WaitForChild("Radar"))
local Atlas=require(script.Parent:WaitForChild("Atlas"))
local dark,navy,glass=0x090D13,0x181E27,0x2A313C
local fg,sub,ice,amber=0xF5FAFC,0xABBDCD,0xFFAE54,0xFF754B
local FONT=Enum.Font
local bold,heavy=FONT.GothamBold,FONT.GothamBlack
local U,xy=UDim2.fromOffset,Vector2.new
local function clock(t)
    return string.format("%02d:%02d.%02d",math.floor(t/60),math.floor(t)%60,math.floor(t*100)%100)
end
UI.clock=clock
function UI.create(G,player,input,R,palette,action)
    local color=G.color
    local gui=Instance.new("ScreenGui")
    gui.Name="NewYorkDrive"
    gui.IgnoreGuiInset=true
    gui.ResetOnSpawn=false
    gui.DisplayOrder=20
    gui.ZIndexBehavior=Enum.ZIndexBehavior.Sibling
    gui.Parent=player:WaitForChild("PlayerGui")
    local function radius(frame,r)
        local arc=Instance.new("UICorner")
        arc.CornerRadius=UDim.new(0,r)
        arc.Parent=frame
    end
    local function base(t,p,x,y,w,h,c,alpha,r)
        local o=Instance.new(t)
        o.BorderSizePixel=0
        o.Position=U(x,y)
        o.Size=U(w,h)
        o.BackgroundColor3=color(c or dark)
        o.BackgroundTransparency=alpha or 0
        if r then radius(o,r) end
        o.Parent=p
        return o
    end
    local function frame(p,...)return base("Frame",p,...)end
    local function set(o,txt,size,c,align,font)
        o.Font=font or bold
        o.Text=txt
        o.TextSize=size
        o.TextColor3=color(c or fg)
        o.TextXAlignment=align or Enum.TextXAlignment.Left
        return o
    end
    local center=Enum.TextXAlignment.Center
    local right=Enum.TextXAlignment.Right
    local function label(p,x,y,w,h,txt,size,c,align,font)
        return set(base("TextLabel",p,x,y,w,h,dark,1),txt,size,c,align,font)
    end
    local startButton
    local function btn(p,x,y,w,h,text,key,sz,bg,fg0)
        local o=set(base("TextButton",p,x,y,w,h,bg or navy,.065,11),text,sz or 17,fg0 or fg,center)
        o.Name=key
        o.Selectable=false
        o.Activated:Connect(function()action(key) end)
        return o
    end
    local root=frame(gui,0,0,1280,720,dark,1)
    local scale=Instance.new("UIScale")
    scale.Parent=root
    local garage=frame(root,0,0,1280,720,dark,1)
    local shade=frame(garage,0,0,713,720,dark)
    local fade=Instance.new("UIGradient")
    fade.Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,.01),NumberSequenceKeypoint.new(.47,.1),NumberSequenceKeypoint.new(1,1)})
    fade.Parent=shade
    local menu=frame(garage,48,90,402,567,dark,1)
    local function brand(parent,x,y)
        for i=0,2 do
            local sl=frame(parent,x+6+i*10,y+6,6,19,i==2 and fg or ice)
            sl.Rotation=22
        end
        label(parent,x+50,y,264,31,"N E W   Y O R K     D R I V E",17,fg,nil,heavy)
    end
    brand(menu,0,0)
    local number=label(menu,0,60,324,20,"",15,ice)
    local title=label(menu,-2,79,329,72,"",44,fg,nil,heavy)
    local engine=label(menu,1,147,351,25,"",17,sub)
    -- R53: this menu is the tuning studio of ONE car; the car itself is chosen in the car park
    local stats={}
    for i,desc in ipairs({"СКОРОСТЬ","РАЗГОН","СЦЕПЛЕНИЕ"}) do
        local y=185+i*26
        label(menu,1,y-14,142,24,desc,13,sub)
        frame(menu,133,y-5,181,5,glass,0,3)
        local bar=frame(menu,133,y-5,181,5,ice,0,3) bar.Name="StatFill"..i
        local value=label(menu,313,y-15,84,24,"",14,fg,right) value.Name="StatValue"..i
        stats[i]={fill=bar,value=value}
    end
    local paints,chips={},{}
    for i,c in ipairs(palette) do
        local px=(i-1)%9*44
        local ring=frame(menu,px,302+math.floor((i-1)/9)*50,40,40,fg,1,20)
        local chip=btn(ring,3,3,34,34,"","paint"..i,14,c)
        chip.BackgroundTransparency=0
        chip:FindFirstChildOfClass("UICorner").CornerRadius=UDim.new(0,17)
        paints[i]=ring
        chip.TextSize=12 chips[i]=chip
    end
    local colorHeading=label(menu,1,276,250,20,"ЦВЕТ КУЗОВА",13,sub)
    local factoryLivery=label(menu,1,302,397,42,"ЗАВОДСКАЯ ЛИВРЕЯ  •  КАРБОН / ЗОЛОТО",15,ice)
    factoryLivery.Visible=false
    local tuningLabel=label(menu,1,408,397,20,"КАРБОН, ДИСКИ, ТОНИРОВКА, ПОСАДКА",13,sub)
    local rimBtn=btn(menu,0,434,262,43,"МАСТЕРСКАЯ   ›","works",15,ice,dark)
    local stage=btn(menu,236,558,161,46,"","bay",14,glass)
    btn(menu,270,434,127,43,"МАСШТАБ","zoom",14,glass)
    startButton=btn(menu,0,494,397,56,"ВЫЕХАТЬ    →","start",21,ice,dark)
    btn(menu,0,558,110,46,"В ПАРКИНГ","park",13,glass)
    btn(menu,118,558,110,46,"КРАШ-ТЕСТ","test",13,glass)
    local options=frame(garage,0,0,375,43,dark,1)
    local time=btn(options,0,0,116,43,"УТРО","clock",14)
    time.AutoButtonColor=false
    local traffic=btn(options,123,0,128,43,"ТРАФИК  +","traffic",14)
    local sound=btn(options,258,0,116,43,"ЗВУК  +","audio",14)
    local quality=btn(options,0,51,182,40,"","quality",14)
    local sense=btn(options,191,51,182,40,"","sense",14)
    sense.Visible=input.TouchEnabled
    local tune=btn(options,0,98,182,36,"НАСТРОЙКИ","tune",13)
    local auto=btn(options,191,98,182,36,"АВТО","auto",13)
    local extra=frame(options,0,141,374,173,dark,1)
    local switches={}
    for i,k in ipairs({"effects","shake","distance","density","range","stats","soft"}) do
        switches[k]=btn(extra,(i-1)%2*191,math.floor((i-1)/2)*43,182,37,"",k,13)
    end
    -- R50: authors of the licensed models (CC BY 4.0 asks for the credit to be shown)
    btn(extra,191,129,182,37,"АВТОРЫ","credits",13)
    local inspectEntry=btn(options,0,323,374,76,"ОСМОТР  •  БЕЗ МЕНЮ","studioinspect",18,glass)
    inspectEntry.Visible=false
    local inspectBar=frame(garage,0,0,700,76,dark,.15,12) inspectBar.Name="StudioInspectBar" inspectBar.Visible=false
    local inspectCabin=btn(inspectBar,0,0,150,76,"САЛОН","inspectcabin",17,glass)
    local inspectRear=btn(inspectBar,0,0,150,76,"МОТОР","inspectrear",17,glass)
    local inspectLamps=btn(inspectBar,0,0,150,76,"ФАРЫ","inspectlamps",17,glass)
    local inspectBack=btn(inspectBar,0,0,150,76,"НАЗАД","inspectback",17,ice,dark)
    local compare=btn(menu,246,52,149,29,"СРАВНИТЬ","compare",12)
    local against=label(menu,0,172,397,19,"",12,ice)
    local soundDot=frame(sound,9,18,7,7,amber,0,4)
    local note=label(garage,0,0,666,25,"",15,fg,right)
    note.TextStrokeTransparency=.48
    local best=label(garage,0,0,575,34,"",18,ice,right)
    best.TextStrokeTransparency=.53
    local hud=frame(root,0,0,1280,720,dark,1)
    hud.Visible=false
    -- R122: the road first. Thin glass with a white rim; while the car rolls only КАРТА, КАМЕРА and "•••" stay, the other four
    -- come when it stands or for some seconds after "•••". КАМЕРА keeps its place, nothing appears under a finger that drives.
    local function rim(o,t) local k=Instance.new("UIStroke") k.ApplyStrokeMode=Enum.ApplyStrokeMode.Border k.Color=Color3.new(1,1,1) k.Transparency=t or .62 k.Thickness=1.2 k.Parent=o return k end
    local controls=frame(hud,0,0,370,45,dark,1)
    local function thin(text,key) local b=btn(controls,0,0,90,38,text,key,13,dark) b.BackgroundTransparency=.58 rim(b) return b end
    local viewBtn,mapBtn=thin("КАМЕРА","view"),thin("КАРТА","map")
    local moreBtn=thin("•••","more")
    local fixBtn,homeBtn,lampBtn,musicBtn=thin("РЕМОНТ","reset"),thin("ДОМОЙ","garage"),thin("ФАРЫ","lamps"),thin("МУЗЫКА","music")
    local hopBtn=thin("ПОДВЕСКА","hop") hopBtn.Visible=false -- R57: only in a car that can do it
    local rowOne,rowTwo={viewBtn,mapBtn,moreBtn,hopBtn},{musicBtn,lampBtn,homeBtn,fixBtn}
    local duty={} for i=1,3 do duty[i]=btn(hud,0,0,156,56,"","duty"..i,15,glass) duty[i].Visible=false duty[i].Name="Duty"..i end -- R104: spikes, pulse, orders of the squad
    local map=frame(hud,0,0,200,200,dark,.37,25)
    local mapScale=Instance.new("UIScale") mapScale.Scale=.86 mapScale.Parent=map
    local zoneName=label(map,0,7,200,23,"",13,ice,center) zoneName.ZIndex=5
    local mapClock=label(map,0,160,200,17,"",13,ice,center)
    mapClock.ZIndex=5
    local radarMap
    local counter=frame(hud,0,0,206,206,dark,.66,106) rim(counter,.7)
    local counterScale=Instance.new("UIScale") counterScale.Parent=counter
    local revs={}
    for i=0,64 do
        local deg= -124+248*i/64
        local a=math.rad(deg)
        local tick=i%8==0
        local len=tick and 13 or 7
        local b=frame(counter,103+math.sin(a)*91,103-math.cos(a)*91,tick and 2.4 or 1.5,len,i>=55 and 0xFF5639 or fg,0,1)
        b.AnchorPoint=xy(.5,.5)
        b.Rotation=deg
        revs[i+1]=b
    end
    local needle=frame(counter,103,103,4,22,0xFF813A,0,2)
    needle.AnchorPoint=xy(.5,.5)
    local speed=label(counter,18,52,170,70,"0",64,fg,center,heavy)
    label(counter,48,118,110,18,"КМ/Ч",15,sub,center)
    local gear=label(counter,83,142,40,36,"N",31,ice,center,heavy)
    local car=frame(counter,-67,50,53,102,dark,.6,21) car.Visible=false
    local panels,wheels={},{}
    for i=1,6 do
        panels[i]=frame(car,11+(i-1)%2*16,9+math.floor((i-1)/2)*29,14,26,sub,0,5)
    end
    for i=1,4 do wheels[i]=frame(car,i<3 and 3 or 44,i%2==1 and 18 or 64,6,19,fg,0,3) end
    frame(car,14,32,25,11,navy,.1,3)
    frame(car,14,60,25,9,navy,.1,3)
    local damage=label(counter,-92,154,100,23,"",16,fg,center)
    damage.TextStrokeTransparency=.43
    local assist=label(counter,-82,28,85,19,"",13,ice,center)
    assist.TextStrokeTransparency=.48
    local head=frame(hud,0,0,324,61,dark,.62,13)
    local event=label(head,4,2,316,28,"",18,ice,center)
    local goal=label(head,4,29,316,25,"",15,fg,center)
    local fuse=frame(head,12,57,300,3,ice,0,2) fuse.Visible=false -- R55: time left before the chain is counted
    local bench=frame(head,0,0,324,61,dark,1)
    bench.Visible=false
    local patch=btn(bench,0,0,137,61,"","patch",14)
    local power=btn(bench,141,0,92,61,"","power",14)
    btn(bench,237,0,87,61,"УДАР","load",15,ice,dark)
    local banner=frame(hud,0,0,378,50,dark,.33,15)
    local toast=label(banner,3,0,372,50,"",18,fg,center)
    banner.Visible=false
    local performance=label(hud,0,0,420,61,"",13,fg,center)
    performance.TextStrokeTransparency=.18
    performance.Visible=false
    local hint=label(hud,0,0,700,25,"",15,fg,center)
    hint.TextStrokeTransparency=.43
    local left=frame(hud,0,0,230,108,dark,1)
    local pedals=frame(hud,0,0,265,224,dark,1)
    local leftScale,pedalScale=Instance.new("UIScale"),Instance.new("UIScale") leftScale.Parent=left pedalScale.Parent=pedals
    local touch=input.TouchEnabled
    left.Visible=touch
    pedals.Visible=touch
    local active={}
    local REST,PRESS=.68,.45
    local function free(b,size) b.BackgroundColor3=color(dark) b.BackgroundTransparency=REST b.TextSize=size end
    local function hold(p,x,y,d,key,txt,size)
        local b=set(base("TextButton",p,x,y,d,d,dark,REST,d/2),txt,size,fg,center)
        b.Name=key
        b.AutoButtonColor=false
        b.Selectable=false
        rim(b,.45).Thickness=1.6
        b.InputBegan:Connect(function(io)
            local typ=io.UserInputType
            if typ==Enum.UserInputType.Touch or typ==Enum.UserInputType.MouseButton1 then
                active[io]={key,b,size}
                b.BackgroundColor3=Color3.new(1,1,1) b.BackgroundTransparency=PRESS
                b.TextSize=size+2
            end
        end)
        b.InputEnded:Connect(function(io)
            if active[io] then free(b,size) active[io]=nil end
        end)
    end
    hold(left,0,0,108,"left","‹",55)
    hold(left,122,0,108,"right","›",55)
    hold(pedals,20,124,100,"brake","ТОРМОЗ",16)
    hold(pedals,137,96,128,"gas","ГАЗ",24)
    hold(pedals,34,28,80,"lock","РУЧНИК",14)
    local function clear(io)
        if active[io] then
            free(active[io][2],active[io][3])
            active[io]=nil
        end
    end
    input.InputEnded:Connect(clear)
    input.WindowFocusReleased:Connect(function() for _,a in pairs(active) do free(a[2],a[3]) end table.clear(active)end)
    local overlay=frame(root,0,0,1280,720,dark,0)
    local logo=frame(overlay,0,0,302,100,dark,1)
    brand(logo,26,4)
    frame(logo,0,63,302,4,glass)
    local loadbar=frame(logo,0,63,1,4,ice)
    local status=label(logo,0,83,302,22,"ПОДГОТОВКА ТРАССЫ",14,sub,center)
    local ui={toastUntil=0,scale=1,touch=touch,gui=gui,portrait=false,width=1280,height=720,w=1280,h=720}
    function ui:hopButton(on,mode,text) if hopBtn.Visible~=on then hopBtn.Visible=on ui.hopOn=on ui.rowLeft=(on and hopBtn or moreBtn).Position.X.Offset if ui.onHop then ui.onHop() end end local t=text or mode==1 and "ПРЫГАЕТ" or mode==2 and "ТАНЦУЕТ" or "ПОДВЕСКА" if hopBtn.Text~=t then hopBtn.Text=t end end
    local moreLeft,still_,spread=0,0,nil
    local function fold(open,still)
        if moreBtn.Visible==still then moreBtn.Visible=not still end
        if spread~=open then spread=open ui.spread=open for _,b in ipairs(rowTwo) do b.Visible=open end end
    end
    moreBtn.Activated:Connect(function() moreLeft=spread and 0 or 6 end)
    for _,b in ipairs(rowTwo) do b.Activated:Connect(function() if moreLeft>0 then moreLeft=3 end end) end
    function ui:lean(on) controls.Visible=not on ui.leanOn=on end -- R105: somebody new sees the wheel, the pedals and the way, nothing else
    function ui:plate(on) if head.Visible~=on then head.Visible=on end end -- the score steps aside for a line of the chase
    function ui:dutyRow(on,words) if ui.dutyOn~=on then ui.dutyOn=on for _,b in ipairs(duty) do b.Visible=on end end if on then for i,b in ipairs(duty) do if b.Text~=words[i] then b.Text=words[i] end end end end
    ui.menuFrame=menu
    ui.clock=time
    ui.mapClock=mapClock
    local creditPanel
    function ui:credits()
        if creditPanel then creditPanel:Destroy() creditPanel=nil return end
        local w,h=math.min(660,self.width-40),math.min(560,self.height-60)
        creditPanel=frame(root,(self.width-w)/2,(self.height-h)/2,w,h,dark,.04,18)
        creditPanel.ZIndex=60 creditPanel.Active=true
        label(creditPanel,24,14,w-160,34,"АВТОРЫ МОДЕЛЕЙ И ЗВУКОВ",20,ice,nil,heavy).ZIndex=61
        btn(creditPanel,w-134,14,112,36,"ЗАКРЫТЬ","credits",14).ZIndex=61
        local list=base("ScrollingFrame",creditPanel,24,62,w-48,h-80,dark,1)
        list.ZIndex=61 list.ScrollBarThickness=5 list.AutomaticCanvasSize=Enum.AutomaticSize.Y list.CanvasSize=UDim2.new()
        local body=label(list,0,0,w-60,20,table.concat({
            "Модели взяты из открытых источников по лицензиям Creative Commons Attribution 4.0 (CC BY 4.0) и CC0 и переделаны для игры: упрощены, разрезаны на детали, знаки марок сняты, добавлены свои названия и номера. Авторы моделей не связаны с игрой и не одобряли её.",
            "",
            "МАШИНЫ",
            "tiedtke  •  movartD  •  BlackSnow02  •  chiwei2333  •  ehabjundi5  •  armoredwave  •  haoliu95  •  Max-7215  •  evan.hiltz  •  Fishboe  •  mmcworks  •  TimBorozdin  •  DanielZhabotinsky  •  tiunov.se  •  kaleemullah550  •  fiendishfarlander76  •  kurojishi  •  ollitei  •  SeedOfLilith  •  maxhordin  •  yudhamfr  •  kirikom9000  •  ZapupaNekra  •  lbrtwlk  •  jkazulyblanco  •  vicent091036  •  zhe_kan  •  SDC PERFORMANCE  •  pranav27  •  MAX HORDIN  •  jkazulyblanco  •  vicent091036  •  teofels  •  robinmikart  •  San.Dro  •  ngon_3d  •  myedsu  •  turbopurr  •  Ivan_Mudriakov  •  tamminen  •  SLBofficial  •  mitya-petrov  •  efforya  •  aeroux  •  kuwalol93  •  MirzaArrafiERV_45  •  Lopo3D  •  GRIP420  •  irs1182  •  Crimexix  •  Lexyc16  •  haraldina  •  Lambo_SC04  •  demuriagt  •  3dblender_1  •  ALIEEEN  •  huzaifainnovator  •  RongstadJ  •  Number1FanGuy98  •  Batuhan13  •  ivan-wsk  •  carvalhoyan  •  aleksandr.yatsenco",
            "",
            "МЕБЕЛЬ И ИНТЕРЬЕРЫ",
            "fertator99  •  artem.velet  •  dylanheyes  •  5th-Dimension  •  undereality  •  klava88  •  snowvy  •  farhad.Guli  •  3dhdscan  •  Nathanson  •  AllQuad  •  CGlads  •  sundowndesign  •  boglarka4  •  choppar  •  AndreiVNK  •  artsandmaterials  •  eireni",
            "",
            "ГОРОД",
            "DanielZhabotinsky — дома центра и таунхаусы",
            "",
            "СНАРЯЖЕНИЕ",
            "TastyTony  •  dsamuta  •  MoxAlehin  •  Rotuma  •  kommanderkarl  •  haoliu95  •  FJH  •  WillyG99  •  ForevereQ  •  R4fsan_  •  evan4129  •  javadbayat  •  DU1701  •  HYQQM  •  erhanmatur  •  OakKlein  •  pedrobelthori  •  valterjherson1  •  GoldbergR  •  naprimerjenya  •  makivic  •  RedRogueXIII  •  notcplkerry  •  dorbekdaw  •  maxsamodelok06  •  mikesaz  •  txyrm70  •  HenR1  •  thisisruslan",
            "",
            "ОДЕЖДА И ЧАСЫ",
            "Víctor Hernández, pistolgripmedia, Jerovdl, Teliri, shimtimultimedia, oluwaphemi, Muntasir-Tusher, thesidekick, berkgedik (CC BY 4.0), ambientCG (CC0). Детали оптимизированы для игры; отдельная лицензия брендов не заявлена.",
            "",
            "ЗВУКИ",
            "BigSoundBank (CC0), библиотека звуков Roblox",
            "",
            "Все марки, модели и номера машин в игре вымышлены.",
        },"\n"),15,fg)
        body.ZIndex=61 body.TextWrapped=true body.AutomaticSize=Enum.AutomaticSize.Y body.TextYAlignment=Enum.TextYAlignment.Top
        body.Font=Enum.Font.Gotham
    end
    function ui:lamps(on)
        lampBtn.Text=on and "ФАРЫ ●" or "ФАРЫ ○"
        lampBtn.TextColor3=on and color(0xFFE9B0) or color(0xF1F5FB)
    end
    function ui:inspectionLayout()
        local f=self.scale or 1 local W,H=self.width,self.height
        local h=math.max(76,math.ceil(44/f))
        inspectEntry.Size=U(374,h) inspectEntry.TextSize=math.max(18,math.ceil(13/f))
        local shown={} for _,b in ipairs({inspectCabin,inspectRear,inspectLamps,inspectBack}) do if b.Visible then shown[#shown+1]=b end end
        local w=math.min(W-24,760) local n=math.max(1,#shown) local gap=8 local each=(w-(n+1)*gap)/n
        inspectBar.Size=U(w,h+2*gap) inspectBar.Position=U((W-w)*.5,H-h-3*gap)
        for i,b in ipairs(shown) do b.Size=U(each,h) b.Position=U(gap+(i-1)*(each+gap),gap) b.TextSize=math.max(16,math.ceil(11/f)) end
    end
    function ui:inspection(active,state)
        state=state or {}
        menu.Visible=not active options.Visible=not active shade.Visible=not active inspectBar.Visible=active
        note.Visible=not active and not self.portrait best.Visible=not active
        inspectCabin.Visible=state.canCabin==true inspectRear.Visible=state.canRear==true inspectLamps.Visible=state.canLamps==true
        inspectCabin.Text=state.cabin and "КУЗОВ" or "САЛОН" inspectRear.Text=state.rear and "ЗАКРЫТЬ" or "МОТОР"
        inspectLamps.Text=state.lamps and "ФАРЫ ●" or "ФАРЫ ○"
        self:inspectionLayout()
    end
    function ui:layout(w,h)
        local available=self.inspectEligible==true and G.studio==true and not (G.works and G.works.open) and not G.inspectPanels
        if inspectEntry.Visible~=available then inspectEntry.Visible=available end
        -- R50: the screen can report 1x1 for the first moments on a phone; until it is known the 1280x720 defaults above
        -- are used (without them the first picture failed and the whole game stayed on the loading screen).
        if self.laid and self.w==w and self.h==h or w<2 or h<2 then return end
        self.w,self.h,self.laid=w,h,true
        local vert=w/h<1.17
        local factor=math.min(w/(vert and 680 or 1240),h/(vert and 1160 or 736))
        local W,H=w/factor,h/factor
        self.portrait,self.width,self.height,self.scale=vert,W,H,factor
        scale.Scale=factor
        root.Size=U(W,H)
        overlay.Size,garage.Size,hud.Size=U(W,H),U(W,H),U(W,H)
        logo.Position=U((W-302)/2,H*.5-50)
        if vert then
            shade.Size=U(W,757)
            shade.Position=U(0,H-757)
            fade.Rotation=-90
            menu.Position=U(W/2-198,H-622)
        else
            shade.Size=U(727,H)
            shade.Position=U(0,0)
            fade.Rotation=0
            menu.Position=U(math.max(38,W*.043),(H-604)*.5)
        end
        options.Position=U(W-402,math.max(61/factor,vert and 118 or 77))
        self:inspectionLayout()
        note.Position=U(W-699,H-46)
        note.Visible=not vert and not G.inspectPanels
        best.Position=U(W-602,vert and 219 or H-90)
        -- R122: a finger needs 36 pixels whatever the screen is; the words never fall below 11 pixels
        local bh,ts=math.max(38,(w<640 and 31 or 36)/factor),math.clamp((w<640 and 10 or 11.5)/factor,13,27)
        local top=math.max(61/factor,vert and 109 or 77)
        controls.Position,controls.Size=U(0,top),U(W,bh*2+8)
        for row,list in ipairs({rowOne,rowTwo}) do
            local x=W-30
            for _,b in ipairs(list) do
                local w=b==moreBtn and bh*1.15 or b==hopBtn and ts*7 or b==lampBtn and ts*5.2 or ts*5.5
                w=math.max(bh*1.15,math.floor(w)) x-=w
                b.Size=U(w,bh) b.Position=U(x,(row-1)*(bh+8)) b.TextSize=ts x-=8
            end
            if row==1 then self.rowLeft=(hopBtn.Visible and hopBtn or moreBtn).Position.X.Offset end
        end
        self.below=top+bh*2+16 self.rowTop=top self.rowTall=bh
        local px=math.clamp(128*factor,76,106)
        local k=math.min(1.22,px/(128*factor))
        self.pedal=k leftScale.Scale=k pedalScale.Scale=k
        left.Position=U(33,H-30-108*k)
        pedals.Position=U(W-30-265*k,H-26-224*k)
        local dial=math.clamp(160*factor,92,touch and 150 or 176)/(206*factor)
        counterScale.Scale=dial
        local cx,cy
        if not touch then cx,cy=W-30-206*dial,H-26-206*dial
        elseif vert then cx,cy=W-30-206*dial,H-26-224*k-14-206*dial
        else cx,cy=W-30-265*k-2-206*dial,H-26-206*dial end
        counter.Position=U(cx,cy)
        self.schematic=h>=600 -- the drawing of the damage (Client, damageUi) stands on these screens; the small one here is for low phones
        for i,b in ipairs(duty) do b.Position=vert and U(W-394+(i-1)*126,H-562) or U(math.min(W/2-246,cx-502)+(i-1)*166,H-(touch and 82 or 112)) b.Size=vert and U(120,50) or U(156,56) end -- under the thumbs, between steering and pedals
        head.Position=U((W-324)*.5,vert and self.below+4 or 71)
        if self.fitMessage then self:fitMessage() end
        map.Position=U(27,touch and (vert and H-437 or math.max(93,61/factor)) or H-200)
        performance.Position=U((W-420)*.5,vert and 193 or 44)
        hint.Position=U((W-700)*.5,H-43)
        hint.Visible=not touch and not vert
        if self.onLayout then self.onLayout() end
    end
    function ui:cameraAvailable()
        return gui.Enabled and hud.Visible and not garage.Visible and not overlay.Visible and not creditPanel
    end
    function ui:cameraFree(pos)
        if not self:cameraAvailable() then return false end
        -- Scaled HUD hit boxes also protect controls during the first layout and in the test player.
        local x,y=pos.X/self.scale,pos.Y/self.scale
        local function inside(f,parent,h,k)
            k=k or 1
            if not f.Visible or parent and not parent.Visible then return false end
            local px=f.Position.X.Offset+(parent and parent.Position.X.Offset or 0)
            local py=f.Position.Y.Offset+(parent and parent.Position.Y.Offset or 0)
            return x>=px and x<px+f.Size.X.Offset*k and y>=py and y<py+(h or f.Size.Y.Offset)*k
        end
        for _,list in ipairs({rowOne,rowTwo}) do for _,b in ipairs(list) do if inside(b,controls) then return false end end end
        if inside(left,nil,nil,self.pedal) or inside(pedals,nil,nil,self.pedal) or inside(duty[1]) or inside(duty[2]) or inside(duty[3]) or inside(map) or inside(bench,head) then return false end
        -- Includes buttons belonging to the other HUD modules (phone, exit, prompts, etc.).
        local ok,hits=pcall(function() return gui.Parent:GetGuiObjectsAtPosition(pos.X,pos.Y) end)
        if ok and type(hits)=="table" then
            for _,g in ipairs(hits) do
                if g:IsA("GuiButton") or g:IsA("TextBox") or g:IsA("ScrollingFrame") or g.Active then return false end
            end
        end
        return true
    end
    local samples,elapsed,slowest=0,0,0
    function ui:sample(dt,skin)
        if not performance.Visible then return end
        samples=samples+1 elapsed=elapsed+dt slowest=math.max(dt,slowest)
        if elapsed>=1 then
            performance.Text=string.format("%.0f FPS    %.1f МС    ПИК %.1f МС",samples/elapsed,elapsed*1000/samples,slowest*1000)
            if skin and skin.status then
                local level=({"LOW","MEDIUM","HIGH","ULTRA"})[G.quality]
                performance.Text=performance.Text..string.format("\nNYD 2 • R40   %s / v%s   %s%s\n%s • %s   %d/%d деталей   PBR %d   LOD0 %d",tostring(game.PlaceId),tostring(game.PlaceVersion),G.automatic and "AUTO " or "",level,skin.model,skin.status,skin.loaded,skin.total,skin.pbr,skin.hi)
            end
            samples,elapsed,slowest=0,0,0
        end
    end
    function ui:meter() performance.Visible=not performance.Visible end
    zoneName.InputBegan:Connect(function(io)
        if io.UserInputType==Enum.UserInputType.Touch then ui:meter() end
    end)
    function ui:audioStatus(mix)
        soundDot.BackgroundColor3=color(mix.muted and sub or mix:ready() and ice or amber)
    end
    function ui:progress(f)
        if G.opening then overlay.Visible=false G.opening.progress(f) return end -- R55: the skyline (module Opening)
        overlay.Visible=f<1
        loadbar.Size=U(302*f,4)
        status.Text=f<.36 and "ПОДГОТОВКА ГОРОДА" or f<.89 and "ЗАГРУЗКА МАРШРУТА" or "ПРОГРЕВ ДВИГАТЕЛЯ"
        if f>=1 then overlay.Visible=false end
    end
    function ui:key(key)
        for _,info in pairs(active) do if info[1]==key then return true end end
        return false
    end
    function ui:visit(activeVisit) gui.Enabled=not activeVisit table.clear(active) end
    function ui:showMenu(show)
        if creditPanel then creditPanel:Destroy() creditPanel=nil end
        garage.Visible,hud.Visible=show,not show
        if not show then self:inspection(false) end
        banner.Visible=false
        table.clear(active)
    end
    function ui:select(s,id,paint,route,timed,sky,flow,mix,record)
        stage.Text=G.studio and "НА УЛИЦУ" or "В СТУДИЮ"
        inspectEntry.Visible=self.inspectEligible==true and G.studio==true and not (G.works and G.works.open) and not G.inspectPanels
        rimBtn.Text=s.asset and "МАСТЕРСКАЯ   ›" or ""
        compare.Text=G.compare and "СБРОСИТЬ" or "СРАВНИТЬ"
        against.Text=G.compare and string.format("К %s     %+d км/ч     %+.1f с до 100     %+d%% сцепл.",G.compare.series,s.top-G.compare.top,106/(s.accel-6)-106/(G.compare.accel-6),math.floor((s.grip-G.compare.grip)*80)) or ""
        title.Text=(s.title or s.name).." "..s.series
        title.TextSize=#title.Text>9 and 37 or 43
        engine.Text=s.owned==false and string.format("%s     •     $%s",s.kind,tostring(s.price):reverse():gsub("(%d%d%d)","%1,"):reverse():gsub("^,","")) or s.kind
        if startButton then startButton.Text=s.owned==false and string.format("КУПИТЬ  $%s",tostring(s.price):reverse():gsub("(%d%d%d)","%1,"):reverse():gsub("^,","")) or "ВЫЕХАТЬ    →" end
        number.Text="СТУДИЯ   /   ТЮНИНГ"
        local vals={s.top/330,s.accel/55,s.grip/1.2}
        local names={s.top.." км/ч",string.format("%.1f с",106/(s.accel-6)),math.floor(s.grip*80).."%"}
        for i,v in ipairs(stats) do v.fill.Size=U(181*math.clamp(vals[i],0,1),5) v.value.Text=names[i] end
        local showPaint=not (G.works and G.works.open)
        factoryLivery.Visible=showPaint and s.fixedLivery==true
        colorHeading.Text=s.fixedLivery and "ОРИГИНАЛЬНЫЙ КУЗОВ" or "ЦВЕТ КУЗОВА"
        tuningLabel.Text=s.fixedLivery and "ДИСКИ, САЛОН, ТОНИРОВКА, ПОСАДКА" or "КАРБОН, ДИСКИ, ТОНИРОВКА, ПОСАДКА"
        do local see={} for i in ipairs(paints) do if not (G.career and G.career.shown) or G.career.shown(i) then see[#see+1]=i end end -- R114: with the colours of the seasons two rows become closer
            local per=math.max(9,math.ceil(#see/2)) local gap=397/per local d=math.min(40,math.floor(gap-3)) if per~=paints.per or #see~=paints.n then paints.per,paints.n=per,#see for k,i in ipairs(see) do local o=paints[i] o.Position=U((k-1)%per*gap,302+math.floor((k-1)/per)*50) o.Size=U(d,d) chips[i].Size=U(d-6,d-6) end end paints.see={} for _,i in ipairs(see) do paints.see[i]=true end end
        for i,o in ipairs(paints) do o.Visible=showPaint and not s.fixedLivery and paints.see[i]==true o.BackgroundTransparency=i==paint and 0 or 1 local need=G.career and G.career.locked(i) chips[i].Text=need and tostring(need) or "" chips[i].TextColor3=color(dark) chips[i].BackgroundTransparency=need and .62 or 0 end
        quality.Text="ГРАФИКА   "..({"LOW","MEDIUM","HIGH","ULTRA"})[G.quality]
        sense.Text="РУЛЬ   "..({"64%","85%","100%"})[flow.sense or 2]
        if G.dayClock then time.Text=G.dayClock() end
        auto.Text=G.automatic and "АВТО   ✓" or "АВТО"
        extra.Visible=G.moreSettings~=false
        switches.effects.Text=G.effects and "ЭФФЕКТЫ  +" or "ЭФФЕКТЫ  –"
        switches.shake.Text=({[0]="КАМЕРА СПОКОЙНО",[1]="КАМЕРА ОБЫЧНО",[2]="КАМЕРА ЯРКО"})[G.motion or 1]
        switches.distance.Text=({"КАМЕРА   СПОРТ","КАМЕРА   СТАНДАРТ","КАМЕРА   ОБЗОР"})[G.distance]
        switches.density.Text="ДЕТАЛИЗАЦИЯ    "..G.density.." / 5"
        switches.range.Text="ПРОРИСОВКА    "..G.range.." / 5"
        switches.stats.Text="ДИАГНОСТИКА / FPS"
        switches.soft.Text=G.softBody==false and "КУЗОВ   ЖЁСТКИЙ" or "КУЗОВ   МЯГКИЙ"
        traffic.Text=flow.enabled and "ТРАФИК  +" or "ТРАФИК  –"
        sound.Text=mix.muted and "ЗВУК  –" or "ЗВУК  +"
        note.Text=touch and "ВЕДИТЕ ПАЛЬЦЕМ, ЧТОБЫ ОСМОТРЕТЬ МАШИНУ" or "МЫШЬ   ОСМОТР      ENTER   ВЫЕХАТЬ      K   КРАШ-ТЕСТ"
        if input.GamepadEnabled then note.Text="ПРАВЫЙ СТИК  ОСМОТР      A  ВЫЕХАТЬ      Y  КРАШ-ТЕСТ" end
        best.Text=timed and (record and "ЛУЧШЕЕ    "..clock(record) or "ЦЕЛЬ    "..clock(R.routes[route].target)) or ""
    end
    -- R80: the strip is as wide as its words; what is too long for one line gets a second one instead of running out of it
    local words=game:GetService("TextService")
    function ui:fitMessage()
        local W=self.width or 1280
        local room=math.min(W-(self.portrait and 40 or 780),640) -- between the small map and the buttons
        local size=words:GetTextSize(toast.Text,18,toast.Font,Vector2.new(room-40,400))
        local w,h=math.clamp(math.ceil(size.X)+44,220,room),math.max(50,math.ceil(size.Y)+26)
        banner.Size=U(w,h) toast.Size=U(w-36,h) toast.Position=U(18,0)
        self.toastY=self.portrait and (self.below or 223)+71 or 147
        banner.Position=U((W-w)/2,math.max(self.toastY,self.toastLow or 0))
    end
    toast.TextWrapped=true
    function ui:message(text,seconds,now)
        toast.Text=text
        self:fitMessage()
        banner.Visible=true
        self.toastUntil=now+seconds
    end
    local pins={} ui.pins=pins
    for _,q in ipairs(R.extra or {}) do if not Atlas.QUIET[q.kind] then pins[#pins+1]={p=q.p,kind=q.kind,shop=q.shop,name=q.name} end end
    if R.hills then for _,h in ipairs(R.hills.HOUSES) do pins[#pins+1]={p=(CFrame.new(R.origin+h.x,0,h.z)*CFrame.Angles(0,h.yaw,0)*CFrame.new(0,0,18)).Position,kind="burgle",house=h.id} end for _,h in ipairs(require(script.Parent:WaitForChild("Stoops")).list(R)) do pins[#pins+1]={p=(CFrame.new(R.origin+h.x,0,h.z)*CFrame.Angles(0,h.yaw,0)*CFrame.new(5.4,0,22)).Position,kind="burgle",house=h.id} end end -- R115, R172
    do local g=R.greens[5] pins[#pins+1]={p=Vector3.new(R.origin+g[3]-36,0,(g[2]+g[4])/2),kind="police",name="PLATE OFFICE  •  НОМЕРА"} end -- R147
    radarMap=Radar.new(G,R,map,pins)
    ui.radar=radarMap
    local tapMap=base("TextButton",map,0,30,200,170,dark,1) tapMap.Text="" tapMap.ZIndex=6 tapMap.Selectable=false
    tapMap.Activated:Connect(function() if G.openMap then G.openMap() end end)
    local here=label(map,4,176,192,15,"",11,fg,center)
    here.ZIndex=5
    local function radar(x,z,speed,aim,dt)
        local home=G.estate and G.estate.homeGate and G.estate.homeGate()
        local near=radarMap.update(x,z,speed,not aim and G.life and G.life.nav and G.life.nav.p or nil,aim,home and home.p,dt)
        local text=near and near.name or "НАЖМИТЕ — БОЛЬШАЯ КАРТА"
        if here.Text~=text then here.Text=text here.TextColor3=color(near and (near.emoji and ice or near.color) or fg) here.TextSize=near and 12 or 10 end
    end
    -- The driving HUD is disabled on foot. Move just the existing radar to a
    -- safe corner, keeping exactly one set of markers and pooled road strips.
    local pedestrian=Instance.new("ScreenGui")
    pedestrian.Name="NYDWalkingMap"
    pedestrian.DisplayOrder=3 pedestrian.ResetOnSpawn=false pedestrian.Enabled=false
    pedestrian.ZIndexBehavior=Enum.ZIndexBehavior.Sibling
    pedestrian.Parent=gui.Parent
    local oldVisit=ui.visit
    local session=0
    local saved
    function ui:visit(hidden)
        oldVisit(self,hidden)
        session+=1
        local token=session
        if saved then
            map.Parent=hud map.Position=saved mapScale.Scale=.86
            pedestrian.Enabled=false saved=nil self.nextMap=nil
        end
        if not hidden or not player:GetAttribute("OnFoot") then return end
        saved=map.Position
        map.Parent=pedestrian map.Position=U(12,9)
        mapScale.Scale=touch and .63 or .89
        task.spawn(function()
            while token==session and pedestrian.Parent and player:GetAttribute("OnFoot") do
                local ch=player.Character
                local p=ch and ch:FindFirstChild("HumanoidRootPart")
                local air=player:GetAttribute("Flying")~=nil
                pedestrian.Enabled=p~=nil and (p.Position.Y<100 or air or player:GetAttribute("Aboard")~=nil) and not (G.story and G.story.playing) and not (G.rise and G.rise.playing) and not (G.showroom and G.showroom.on)
                if pedestrian.Enabled then
                    local look=p.CFrame.LookVector
                    local eye=workspace.CurrentCamera.CFrame.LookVector
                    radarMap.turn(math.atan2(look.X,-look.Z),math.atan2(eye.X,-eye.Z))
                    local y=p.Position.Y zoneName.Text=(air or player:GetAttribute("Aboard")~=nil) and y>(p.Position.X-R.origin>14000 and 24 or 34) and "В ВОЗДУХЕ" or Atlas.where(p.Position.X-R.origin,p.Position.Z)
                    radar(p.Position.X,p.Position.Z,nil,nil,.05)
                end
                task.wait(.05)
            end
        end)
    end
    function ui:update(v,s,trial,score,now,dt)
        local vel=math.floor(math.abs(v.speed)+.5)
        speed.Text=tostring(vel)
        gear.Text=v.speed<-.6 and "R" or vel<1 and "N" or tostring(v.gear)
        local function tint(x) return color(x>.75 and 0xFF482D or x>.32 and 0xFFA42B or x>.012 and 0xFFDA89 or 0xABD4CB) end
        for i,b in ipairs(panels) do b.BackgroundColor3=tint(v.damage[i]) end
        for i,b in ipairs(wheels) do
            b.BackgroundColor3=tint(v.corners[i])
            b.BackgroundTransparency=v.corners[i]>.919 and .8 or 0
        end
        local hurt=v.failed or (v.engine or 0)>.02
        damage.Text=v.failed and "ОТКАЗ" or hurt and string.format("ДВС  %d%%",math.floor(100*(1-(v.engine or 0)))) or ""
        if not self.schematic then for i=1,6 do if v.damage[i]>.012 then hurt=true end end for i=1,4 do if v.corners[i]>.012 then hurt=true end end end
        local sketch=hurt and not self.schematic if car.Visible~=sketch then car.Visible=sketch end
        still_=vel<2 and still_+(dt or .03) or 0 moreLeft=math.max(0,moreLeft-(dt or .03)) fold(still_>.4 or moreLeft>0,still_>.4)
        damage.TextColor3=tint(v.failed and 1 or v.engine or 0)
        assist.Text=v.abs and "ABS" or v.tc and "TC" or ""
        local rpm=math.clamp(v.rpm*s.red/8500,0,1)
        local deg=-124+248*rpm
        needle.Rotation=deg
        needle.Position=U(103+math.sin(math.rad(deg))*90,103-math.cos(math.rad(deg))*90)
        for i,b in ipairs(revs) do b.BackgroundTransparency=i<=rpm*64+1 and 0 or i>55 and .31 or .63 end
        if now>self.toastUntil then banner.Visible=false end
        if banner.Visible then -- R122: three modules write in the middle of the screen: the lines stand under one another
            local low,goalLine,shopLine=0,G.arms and G.arms.goal and G.arms.goal.frame,G.shopLine
            local news=G.arms and G.arms.goal and G.arms.goal.banner and G.arms.goal.banner.Parent
            for _,line in ipairs({goalLine or false,news or false}) do if line and line.Visible then low=math.max(low,line.Position.Y.Offset+line.Size.Y.Offset+6) end end
            if shopLine and shopLine.Visible then local inset=game:GetService("GuiService"):GetGuiInset().Y low=math.max(low,(type(inset)=="number" and inset or 58)+shopLine.Position.Y.Offset+shopLine.Size.Y.Offset+6) end
            low=low/self.scale
            if self.toastLow~=low then self.toastLow=low banner.Position=U(banner.Position.X.Offset,math.max(self.toastY or 147,low)) end
        end
        local gate=trial.active and trial.gates[trial.next] or nil
        local dist=gate and math.sqrt((gate.x-v.x)^2+(gate.z-v.z)^2) or 0
        local shown,bigLine
        bench.Visible=trial.bench==true and math.abs(v.speed)<=.5
        event.Visible=not bench.Visible
        goal.Visible=not bench.Visible
        if bench.Visible then
            patch.Text=trial.patchName
            power.Text=trial.loadSpeed.." КМ/Ч"
        end
        if trial.bench then
            event.Text=v.crashComplete and "ОСМОТР ПОВРЕЖДЕНИЙ" or "КРАШ-ТЕСТ"
            goal.Text=v.crashComplete and "РЕМОНТ   /   ПОВТОРИТЬ" or "ДЕРЖИТЕ ГАЗ  •  ПРЯМО"
        elseif gate then
            event.Text=clock(trial.elapsed).."      "..trial.next.." / "..#trial.gates event.TextColor3=color(ice)
            local bearing=math.atan2((gate.tx or gate.x)-v.x,v.z-(gate.tz or gate.z))-v.yaw
            local angle=math.atan2(math.sin(bearing),math.cos(bearing))
            local arrow=math.abs(angle)>2.24 and "РАЗВОРОТ" or angle<-.38 and "←  ВЛЕВО" or angle>.38 and "ВПРАВО  →" or "↑  ПРЯМО"
            goal.Text=arrow.."     "..math.floor(dist*.28).." М"
        else
            local big,small,tint,left_ if G.career then big,small,tint,left_=G.career.line() end bigLine=big
            event.Text=big or string.format("%06d   ОЧКОВ",math.floor(score)) event.TextColor3=color(tint or ice)
            goal.Text=small or string.format("%.2f КМ     /     %s",v.distance*.00028,s.series)
            shown=left_
        end
        -- R122: points and kilometres are no news on a quiet road: the plate comes with a job, a race, or points being made
        if score~=self.scoreWas then self.scoreAt=self.scoreWas and now or self.scoreAt self.scoreWas=score end
        local news=trial.bench or gate or not G.guideOn and (bigLine or now-(self.scoreAt or -9)<4) -- R136: not over the line of the chase
        if self.news~=(news and true or false) then self.news=news and true or false head.BackgroundTransparency=news and .62 or 1 end
        if not news then event.Visible=false goal.Visible=false end
        fuse.Visible=shown~=nil if shown then fuse.Size=U(300*shown,3) end
        hint.Text=input.GamepadEnabled and "RT  ГАЗ    LT  ТОРМОЗ    X  РУЧНИК    Y  КАМЕРА    B  ДОМОЙ" or "WASD    /    ПРОБЕЛ   РУЧНИК     C   КАМЕРА     V   ОСМОТР     R   РЕМОНТ     G   ДОМОЙ     J   МУЗЫКА"
        if v.edge then zoneName.Text=R.zone(v.edge,v.at) else zoneName.Text=v.surface=="grass" and "ГАЗОН" or v.surface=="dirt" and "ГРУНТ" or "СВОБОДНАЯ ЕЗДА" end
        radarMap.turn(v.yaw)
        -- the sheet of the city moves 20 times a second
        if self.nextMap and now<self.nextMap then return end
        self.nextMap=now+.05
        radar(v.x,v.z,v.speed,gate and Vector3.new(gate.x,0,gate.z) or nil,.05)
    end
    return ui
end
return UI
