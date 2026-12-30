-- R140. THE VOICES of the scenes, and what is heard behind them. Every character has a voice of his own, made from a description
-- (tools/sound/voices.py; Qwen3-TTS, Apache 2.0; nobody real is copied), every line lies in one bank; the places come from field
-- recordings (BigSoundBank, CC0) and a computed jet, night and room. A line is found by its text: whoever changes the text has to have it spoken again.
local Voice={}
--DATA (tools/sound/voices.py)
Voice.BANKS={94625016812003} Voice.PLACES=130290909802551
Voice.T={ -- bank, begin, length
    ["Шесть лет. А сумка всё та же."]={1,0.000,2.595},
    ["Поехали. Город сам себя не покажет."]={1,2.775,2.613},
    ["Видишь башни у парка? Люди там садятся домой на вертолёте."]={1,5.568,3.908},
    ["Начинали они не лучше тебя."]={1,9.656,1.640},
    ["Хочешь честно: купи киоск, и касса капает сама. Медленно, зато спишь спокойно."]={1,11.476,6.272},
    ["Хочешь быстро: Тео гоняет на Таймс-сквер. Взнос маленький, гордость большая."]={1,17.928,6.515},
    ["А хочешь ещё быстрее, у меня есть одно занятие. Полиция его не любит."]={1,24.623,5.053},
    ["Одна звезда, и тебя просто остановят."]={1,29.855,2.083},
    ["Пять, и за тобой приедет броня. Не проверяй."]={1,32.118,3.582},
    ["Квартира моя, живи. Машина тоже моя, катайся."]={1,35.880,4.360},
    ["Поцарапаешь, скажешь, что так и было."]={1,40.420,2.030},
    ["Отдохни. Я напишу."]={1,42.630,2.400},
    ["Видишь башни у парка? В одной живёт Восс. На наши деньги."]={1,45.210,5.158},
    ["Только спать сегодня не ложись."]={1,50.548,1.940},
    ["Ночью у нас работа. Люди уже на крыше."]={1,52.669,3.387},
    ["Не смотри вниз. Пошли!"]={1,56.235,2.484},
    ["Вчера с этой террасы на город смотрел Восс."]={1,58.899,2.826},
    ["Сегодня смотришь ты."]={1,61.905,1.608},
    ["Живи здесь. Это теперь твоя хата."]={1,63.693,3.099},
    ["Места хватит всем. Зови своих, соберём банду."]={1,66.973,5.026},
    ["Внизу гараж. Пустой гараж меня расстраивает."]={1,72.178,4.492},
    ["Восс был мелкой рыбой. Над ним ещё десять человек."]={1,76.850,4.099},
    ["Отдохни. Я позвоню."]={1,81.130,2.240},
    ["Работаем!"]={1,83.550,0.892},
    ["Восс в дальней комнате. Сначала охрана."]={1,84.621,3.190},
    ["Всё. Восс больше никому не должен."]={1,87.991,2.965},
    ["Сумку забирай. Это наше."]={1,91.137,3.211},
    ["Слышишь меня? Под вами квартира Восса."]={1,94.528,2.773},
    ["Три года он забирал нашу долю. Сегодня забираем мы."]={1,97.480,3.663},
    ["Цепляйся к тросу. Дальше просто держись."]={1,101.323,3.939},
    ["Кто вас послал? Винс?!"]={1,105.442,1.813},
    ["Скажи ему, что да."]={1,107.435,1.060},
    ["Копы внизу! Бери его машину, уходим."]={1,108.676,4.392},
    ["TIDE BANK, Шестая авеню. Красивый фасад."]={1,113.248,4.019},
    ["За ним самые тяжёлые двери в городе."]={1,117.447,2.546},
    ["Шестеро охраны. Двое у входа, двое в зале, двое у хранилища."]={1,120.172,5.868},
    ["Один снимает замки на панели, второй плавит дверь."]={1,126.220,3.279},
    ["По очереди: замок, дверь, замок, дверь."]={1,129.679,4.132},
    ["Шесть сумок, каждый унесёт три. Встреча здесь."]={1,133.991,4.458},
    ["Без хвоста. Деньги пополам."]={1,138.629,2.579},
    ["Маски. Время пошло."]={1,141.388,2.028},
    ["ВСЕМ ЛЕЖАТЬ!"]={1,143.596,0.966},
    ["Чисто сработали. Делим поровну."]={1,144.741,3.038},
    ["Вас здесь не было."]={1,147.959,1.208},
    ["Ребята, покажите ему выход."]={1,149.348,1.846},
    ["Машину я и так хотел менять."]={1,151.374,2.204},
    ["Томми продаёт наши тачки и не делится. Съезди, объясни."]={1,153.757,3.994},
    ["Двенадцать магазинов платят мне за тишину. А ты шумишь."]={1,157.931,4.140},
    ["Ладно. Хоть кто-то работает руками."]={1,162.250,2.230},
    ["Лу любит свою машину больше людей. Пригони её к нам."]={1,164.660,4.155},
    ["На Таймс-сквер есть одно правило: первым приезжаю я."]={1,168.995,3.435},
    ["Мне просто светофор не понравился."]={1,172.610,1.823},
    ["Клаксон при всех сказал, что он быстрее тебя."]={1,174.613,3.200},
    ["Я уже позвонил."]={1,177.993,1.519},
    ["Перезвоню им, скажу, что ошибся номером."]={1,179.692,2.779},
    ["Гас сдаёт наших полиции. Пора ему замолчать."]={1,182.651,3.609},
    ["Серьги твоей соседки давно лежат у меня."]={1,186.440,2.717},
    ["Оставлю себе только те, что поменьше."]={1,189.338,2.239},
    ["У Блик полный багажник чужих камней. Пригони его."]={1,191.757,4.130},
    ["Кроме тебя. Ты дальше пирса не пройдёшь."]={1,196.066,3.917},
    ["Море большое. Найду другой пирс."]={1,200.164,4.180},
    ["Риф закрыл нам порт. У охраны автоматы, готовься."]={1,204.523,3.906},
    ["Этот город красив только на скорости. Остальное реклама."]={1,208.609,4.065},
    ["Красиво едешь. Почти как я."]={1,212.854,2.918},
    ["Неон ставит город на «Большой круг». Забери у неё город."]={1,215.952,3.989},
    ["Огонь!"]={1,220.121,0.707},
    ["Отставить. Пусть идёт."]={1,221.008,2.055},
    ["Холт это уже армия. Возьми броню и друзей."]={1,223.243,3.390},
    ["Ты стоишь ровно столько, сколько о тебе знают. Я знаю всё."]={1,226.813,4.947},
    ["Дебет с кредитом сошлись. Не в мою пользу."]={1,231.940,3.190},
    ["У Кросса в машине вся бухгалтерия Короля. Укради её."]={1,235.310,4.546},
    ["Дальше этой двери ещё никто не прошёл."]={1,240.035,2.887},
    ["Окна выходят на парк. Поливай цветы."]={1,243.103,3.342},
    ["Это он. Король. Другого звонка не будет."]={1,246.625,3.608},
    ["Ночью идём к Воссу, через крышу. Без тебя не начнём."]={1,250.413,4.185},
}
Voice.AMB={ -- begin, length, loudness
    jet={0.000,20.000,0.50},
    field={20.500,20.000,0.50},
    front={41.000,20.000,0.50},
    road={61.500,20.000,0.50},
    cabin={82.000,20.000,0.50},
    street={102.500,20.000,0.50},
    block={123.000,20.000,0.50},
    night={143.500,20.000,0.50},
    roof={164.000,20.000,0.50},
    gust={184.500,20.000,0.55},
    dawn={205.000,20.000,0.50},
    hall={225.500,20.000,0.50},
    sea={246.000,20.000,0.50},
    dread={266.500,32.000,0.42},
    warm={299.000,32.000,0.42},
    ride={331.500,32.000,0.36},
}
--END DATA
local min,max=math.min,math.max
function Voice.long(text) local q=Voice.T[text] return q and q[3] or 0 end
-- The shots wait for the words: a line begins when the one before it is over, a shot is not cut in the middle of a sentence
function Voice.fit(list)
    local out={}
    for i,s in ipairs(list) do
        local say=s.say if say and #say>0 then
            local q,t,last=table.clone(s),0,{} for k,l in ipairs(say) do local d=Voice.long(l[2]) local at=max(l[1],t) last[k]={at,l[2]} t=d>0 and at+d+.22 or t end
            q.say=last if t>0 then q.len=max(s.len,t+.35) end out[i]=q
        else out[i]=s end
    end
    return out
end
-- c: parent, muted()
function Voice.client(c)
    local K={duck=1} local where=c.parent or game:GetService("SoundService") local tween=game:GetService("TweenService")
    local folder=Instance.new("Folder") folder.Name="NYDVoice" folder.Parent=where K.folder=folder
    local function cut(s,from,len,loop)
        local function go() pcall(function() s.PlaybackRegionsEnabled=true s.PlaybackRegion=NumberRange.new(from,min(s.TimeLength,from+len)) if loop then s.LoopRegion=NumberRange.new(from,min(s.TimeLength,from+len)) end s.TimePosition=from end) end
        if s.IsLoaded and s.TimeLength>0 then go() return true end return false
    end
    local function make(id,name) local s=Instance.new("Sound") s.Name=name s.SoundId="rbxassetid://"..string.format("%.0f",id) s.Volume=0 s.Parent=folder return s end
    -- one source for each bank of words, there before the first word is said
    local banks={} for i,id in ipairs(Voice.BANKS) do if id>0 then banks[i]=make(id,"Words"..i) end end K.banks=banks
    local now_ local turn=0
    function K.hush() turn+=1 if now_ then now_:Stop() now_=nil end K.till=0 end
    function K.say(text) -- seconds it takes, or nothing
        K.hush() local q=Voice.T[text] local s=q and banks[q[1]] if not s then return end local mine=turn K.said=text
        local function play() if turn~=mine then return end if not cut(s,q[2],q[3]) then return end s.Volume=c.muted() and 0 or (q[4] or 1)*1.15 s:Play() now_=s K.till=os.clock()+q[3] task.delay(q[3]+.05,function() if turn==mine then s:Stop() now_=nil end end) end
        if s.IsLoaded then play() else local t0=os.clock() task.spawn(function() while not s.IsLoaded and os.clock()-t0<1.2 do task.wait(.05) end play() end) end
        return q[3]
    end
    -- the place: one behind the other, never a gap and never a jump
    local slots={}
    local function off(s,sec) tween:Create(s,TweenInfo.new(sec),{Volume=0}):Play() game:GetService("Debris"):AddItem(s,sec+.1) end
    local function lay(slot,name,sec)
        local was=slots[slot] if (was and was.name)==name then return end if was then off(was.s,sec or .8) slots[slot]=nil end local q=name and Voice.AMB[name] if not q or Voice.PLACES<=0 then return end
        local s=make(Voice.PLACES,"Place") s.Looped=true slots[slot]={s=s,v=q[3],name=name}
        local function go() if not s.Parent then return end cut(s,q[1],q[2],true) s:Play() end if s.IsLoaded then go() else s.Loaded:Once(go) end
    end
    function K.amb(name,sec) lay("place",name,sec) end
    function K.score(name,sec) lay("score",name,sec or 2) end -- a low chord under it all
    function K.quiet() K.hush() K.amb(nil,1.4) K.score(nil,1.8) end
    K.slots=slots
    function K.tick(dt)
        local talk=now_~=nil and os.clock()<(K.till or 0) K.duck+=((talk and .5 or 1)-K.duck)*min(1,dt*(talk and 9 or 2.5)) local m=c.muted() and 0 or 1
        for _,q in pairs(slots) do do q.s.Volume+=(q.v*K.duck*m-q.s.Volume)*min(1,dt*3) end end
    end
    game:GetService("RunService").Heartbeat:Connect(function(dt) K.tick(min(dt,.1)) end)
    task.spawn(function() pcall(function() game:GetService("ContentProvider"):PreloadAsync(folder:GetChildren()) end) end)
    return K
end
return Voice
