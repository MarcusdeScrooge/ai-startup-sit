-- R55 (Claude): what a player lives through in the city. Shared data (levels, titles, people, stories, tasks of the day,
-- places and postcards) and the server part, which alone counts reputation, progress and money. The screen is module Phone.
-- Everything is kept in pr.life.career of the ordinary save (Server.lua writes it once a minute and on leaving).
local Career={MAX=50}
local V,C,A=Vector3.new,CFrame.new,CFrame.Angles
-- ===================================================================== levels
function Career.need(n) return 150+75*(n-1) end -- reputation from level n to n+1
function Career.level(xp)
    local n=1
    while n<Career.MAX and xp>=Career.need(n) do xp-=Career.need(n) n+=1 end
    return n,xp,n<Career.MAX and Career.need(n) or 0
end
function Career.gift(n) return 500+250*n end -- dollars for reaching level n
Career.titles={
    {1,"НОВИЧОК"},{3,"СОСЕД"},{5,"МЕСТНЫЙ"},{8,"СВОЙ ЧЕЛОВЕК"},{11,"ЗНАТОК УЛИЦ"},{14,"НОЧНОЙ ВОДИТЕЛЬ"},{17,"ЛЮБИМЕЦ БРОДВЕЯ"},{21,"ХОЗЯИН ПЕРЕКРЁСТКОВ"},
    {25,"ЗВЕЗДА МЭДИСОН-АВЕНЮ"},{29,"ИМЯ НА АФИШЕ"},{33,"ЧЕЛОВЕК С ПЯТОЙ АВЕНЮ"},{37,"ДУША МИДТАУНА"},{41,"ЛЕГЕНДА ОСТРОВА"},{45,"ХРАНИТЕЛЬ НОЧИ"},{50,"КОРОЛЬ МАНХЭТТЕНА"},
}
Career.extra={ -- titles that no level gives: id, title, how to get it
    {"story","НОВЫЙ АДРЕС","Пройти историю «Первые сутки»"},{"theo","СОПЕРНИК ТЕО","Выиграть у Тео реванш"},{"city","ДРУГ ГОРОДА","Помочь всем восьмерым"},
    {"week","ПОСТОЯННЫЙ ГОСТЬ","Закрыть задания семи дней"},{"guide","ЭКСКУРСОВОД","Открыть все места"},{"post","ПОЧТАЛЬОН","Найти все открытки"},
    {"s1","ХРАНИТЕЛЬ ОГНЕЙ","Сезон «Огни Манхэттена», уровень 10"},{"s2","ЛЕДОКОЛ","Сезон «Лёд Ист-Ривер», уровень 10"},{"s3","САДОВНИК КРЫШ","Сезон «Сады на крышах», уровень 10"}, -- R114
}
Career.paints={{5,0xD99A86,"РОЗОВОЕ ЗОЛОТО"},{10,0x8FE0C0,"МЯТА"},{16,0xB9A5E8,"ЛАВАНДА"},{22,0x9FD8F0,"ЛЁД"},{30,0xFF7B6B,"КОРАЛЛ"},{40,0xB6E03A,"ЛАЙМ"}} -- numbers 13 to 18 of the palette
Career.PAINT0=12
function Career.paintLevel(i) local p=Career.paints[i-Career.PAINT0] return p and p[1] or 1 end
function Career.titleOf(level) local t for _,q in ipairs(Career.titles) do if level>=q[1] then t=q[2] end end return t end
function Career.titleName(id) for _,q in ipairs(Career.extra) do if q[1]==id then return q[2] end end end
-- ===================================================================== people (the avatars are drawn from these colours)
Career.who={
    oscar={name="ОСКАР",role="консьерж",color=0x5B78C9,skin=0xE8B992,hair=0xD9DDE2,coat=0x2B3A63,mark="cap"},
    rita={name="РИТА",role="NIGHT OWL",color=0x2F9C86,skin=0xD79B6E,hair=0x3B2420,coat=0xF2C14E,mark="bun"},
    theo={name="ТЕО",role="гонщик",color=0xE0622E,skin=0x8A5A3C,hair=0x16181C,coat=0xF4F6F8,mark="shades"},
    sal={name="СЭЛ",role="таксист",color=0xE3A81C,skin=0xE3AE86,hair=0x6B6E73,coat=0x3C4A3E,mark="cap"},
    ida={name="ИДА",role="фотограф",color=0x9A62D6,skin=0xF0C7A4,hair=0xB5472E,coat=0x20242C,mark="fringe"},
    ashby={name="МИСТЕР ЭШБИ",role="коллекционер",color=0x7B5A3E,skin=0xEFC8A8,hair=0xF2F2EE,coat=0x4A2F2A,mark="moustache"},
    nora={name="НОРА",role="скрипачка",color=0xC2436B,skin=0xF2CDAE,hair=0x1E1A22,coat=0x5A1E38,mark="bun"},
    agnes={name="АГНЕС",role="ELM BAKES",color=0xD98AA6,skin=0xC98B62,hair=0x5B3A26,coat=0xFFFFFF,mark="hat"},
    walter={name="УОЛТЕР",role="инженер на пенсии",color=0x4F8E9E,skin=0xE5B48E,hair=0xC4C8CC,coat=0x6B705C,mark="glasses"},
    vince={name="ВИНС",role="старый друг",color=0x8A2F2B,skin=0xD9A684,hair=0x2A211C,coat=0x1C1D21,mark="none"},
    harry={name="ГАРРИ",role="рыбак",color=0x3E7FB8,skin=0xD9A27C,hair=0x8A6B4A,coat=0xD8A02E,mark="beard"},
}
-- ===================================================================== stories
-- A step: goal (the line on the screen), kind, where (spot of Life.spots or at={x,z}), r (reach), say (who writes what when the step
-- begins), cash and xp (reward), time (seconds for the bonus), ok / late (the answer, depending on the bonus).
Career.first={id="first",who="oscar",title="ПЕРВЫЕ СУТКИ",xp=300,reward="story",steps={
    {kind="phone",goal="Откройте телефон, он рядом с деньгами",cash=250,xp=30,
        say={{"oscar","Здравствуйте! Это Оскар, консьерж. Ключи на крючке, лифт не скрипит, соседи почти не жалуются. Добро пожаловать в Нью-Йорк."}}},
    {kind="park",goal="Спуститесь на лифте в паркинг",cash=250,xp=30,
        say={{"oscar","В паркинге под домом стоит ваша первая машина. Невысокая, зато честная: обещает ровно столько, сколько может."}}},
    {kind="drive",goal="Подойдите к машине и выезжайте",cash=500,xp=40,
        say={{"oscar","Ворота открываются сами. Прошлый жилец об этом не знал, поэтому ворота у нас новые."}}},
    {kind="go",spot="store1",r=48,stop=true,name="NIGHT OWL",goal="Доехать до NIGHT OWL на Шестой авеню",cash=750,xp=60,
        say={{"rita","Привет! Я Рита, держу магазин NIGHT OWL на Шестой авеню. Оскар говорит, в доме появился человек с машиной. Загляни, есть дело на пять минут."}}},
    {kind="go",spot="race1",r=48,stop=true,name="ТЕО",goal="Доехать к Тео, Таймс-сквер",time=95,bonus=500,cash=1000,xp=80,
        say={{"rita","На Таймс-сквер ждёт Тео, у него всегда есть работа. Успеешь за полторы минуты, будет премия."}},
        ok={"theo","Успел! Премия твоя, Рита не соврала."},
        late={"theo","Не торопился, но приехал. Уже хорошо."}},
    -- R145: a race with Theo stood here; it was long, and nobody could pass it by. Now a car has to be stolen and sold
    {kind="event",event="fence",spot="fence2",name="АВТОРАЗБОР",goal="Угнать любую машину с улицы и сдать в разбор на Мэдисон",gift=0,cash=2500,xp=140,
        say={{"theo","Гонку отменили: полиция перекрыла площадь. Зато есть дело веселее. Садись в любую машину на улице, она станет твоей, и вези на авторазбор на Мэдисон. Если увяжется патруль, сначала оторвись."}},
        ok={"theo","Чисто сработано! Разбор берёт всё, от седана до суперкара. Дороже машина, больше денег."},
        late={"theo","Чисто сработано! Разбор берёт всё, от седана до суперкара. Дороже машина, больше денег."}},
    {kind="card",card=1,at={2962,628},name="ПИРС SUTTON",goal="Пройти пешком до конца пирса SUTTON, найти открытку",cash=1500,xp=80,
        say={{"rita","Теперь выдохни. Съезди на пирс SUTTON, оставь машину и дойди пешком до самого конца. Там лучший вид на Ист-Ривер. И, говорят, кто-то оставляет открытки."}}},
    {kind="go",spot="dealer_yard",r=78,foot=true,name="UNCLE MO",goal="Зайти пешком на площадку старых машин UNCLE MO",cash=1000,xp=80,
        say={{"rita",{dawn="Застать рассвет на пирсе — это надо уметь. Солнце тут встаёт прямо из воды и сразу берётся за работу. Береги открытку, она не последняя.",
                day="Днём с пирса видно всё, даже то, что хотелось забыть дома. Береги открытку, она не последняя.",
                dusk="Солнце садится за спиной, а горят окна на том берегу. Каждый вечер бесплатно. Береги открытку, она не последняя.",
                night="Ночью река чёрная, и город в ней помещается дважды. Береги открытку, она не последняя."}},
            {"theo","Кстати, о мечтах. На Шестой авеню у дядюшки Мо стоят старые машины за небольшие деньги, все на ходу. Смотреть можно бесплатно, я проверял раз сорок."}}},
    {kind="goal",goal="Выбрать в телефоне, на что копить",cash=500,xp=60,
        say={{"theo","Ну что, какая? Отметь её в телефоне, на странице «Сегодня». Проверено: с целью копится быстрее, а лишний кофе покупается реже."}}},
    {kind="home",goal="Вернуться домой: кнопка «ДОМОЙ»",cash=5000,xp=150,
        say={{"oscar","Свет в холле включён, почта разобрана. Возвращайтесь: кнопка «ДОМОЙ» покажет дорогу, а второе нажатие довезёт до двери."}}},
  },
  fin={{"oscar","Вот и первые сутки. Я прикрутил на дверь табличку с вашим именем. Чуть криво, но от души. Дальше город ваш."},
    {"rita","По всему городу живут люди со своими историями. Загляни в телефон: им как раз нужен кто-то с машиной."}}}
Career.side={
    {id="medal",who="sal",title="МЕДАЛЬОН",hook="Таксист потерял самое ценное, что есть у жёлтой машины",at="fuel",xp=200,steps={
        {kind="go",spot="store6",r=48,stop=true,name="STACK HOUSE",goal="Спросить о медальоне в STACK HOUSE",
            say={{"sal","Медальон! Жестянка с капота, без неё такси просто жёлтая машина. Утром я был в STACK HOUSE и в NIGHT OWL. Начни с бургерной: там я говорил громче всего."}}},
        {kind="go",spot="store1",r=48,stop=true,name="NIGHT OWL",goal="Спросить о медальоне в NIGHT OWL",
            say={{"sal","Нашли только мою кепку? Тоже хорошо, я её с весны ищу. Значит, NIGHT OWL."}}},
        {kind="go",spot="store4",r=56,stop=true,name="СЭЛ",goal="Вернуть медальон Сэлу на заправку",cash=3000,
            say={{"rita","Лежал у кассы, я им дверь подпирала. Передай Сэлу: хороший медальон, тяжёлый."}}}},
      fin={{"sal","Сорок лет за рулём, а радуюсь, как в первый день. Правда, первый день я весь простоял в пробке."}}},
    {id="light",who="ida",title="ХОРОШИЙ СВЕТ",hook="Фотограф ловит свет, а свет никого не ждёт",at="coffee",xp=220,steps={
        {kind="go",at={3032,3108},r=26,foot=true,stop=true,hours={{5,8},{17,21}},name="ПИРС MURRAY",goal="Встать на краю пирса MURRAY с 5 до 8 или с 17 до 21 часа",
            say={{"ida","Мне нужен человек в кадре: маленький, спокойный, на краю пирса MURRAY. Свет хорош с пяти до восьми утра и с пяти до девяти вечера. Час здесь длится минуту, ждать недолго."}}},
        {kind="go",spot="store2",r=48,stop=true,name="ИДА",goal="Вернуться к Иде, она у MORROW",cash=3000,
            say={{"ida","Есть! Я снимала издалека, вон с той крыши. У тебя очень задумчивая спина. Приезжай, покажу."}}}},
      fin={{"ida","Смотри: река, свет и маленькая фигура. Назову снимок «Кто-то приехал». Это про тебя."}}},
    {id="memory",who="ashby",title="МАШИНА ПАМЯТИ",hook="Коллекционер ищет машину своей молодости",at="gems",xp=300,steps={
        {kind="go",spot="store3",r=48,stop=true,car="ironvale",name="МИСТЕР ЭШБИ",goal="Приехать к мистеру Эшби на {ironvale}",cash=6000,
            say={{"ashby","Покупать я ничего не буду, мне нужно только посмотреть. {ironvale}. На такой я в шестьдесят девятом опоздал на собственную свадьбу. Покажете?"}}}},
      fin={{"ashby","Тот же голос. Жена сказала тогда: раз опоздал на такой, прощаю. Возьмите, это за бензин и за память."}}},
    {id="violin",who="nora",title="СКРИПКА",hook="До занавеса минута, а скрипка осталась на Пятой авеню",at="stage",xp=220,steps={
        {kind="go",spot="store2",r=48,stop=true,name="MORROW",goal="Забрать скрипку в кофейне MORROW",
            say={{"nora","Беда: я у театра, а скрипка в кофейне MORROW на Пятой авеню. Мы там пили какао. Мы — это я и скрипка."}}},
        {kind="go",at={-1000,1850},r=62,stop=true,time=62,bonus=1500,name="ТЕАТР",goal="Привезти скрипку к театру",cash=2000,
            say={{"nora","Она у тебя? Занавес через минуту! Только не тряси, она обидчивая."}},
            ok={"nora","Успели! Слышишь тишину? Это зал затаил дыхание. Сейчас я её испорчу."},
            late={"nora","Занавес задержали: дирижёр искал очки. Они были на нём. Всё равно спасибо!"}}}},
    {id="cake",who="agnes",title="ТРИ ЯРУСА",hook="Свадебный торт и ни одного лишнего толчка",at="bakery",xp=220,steps={
        {kind="go",at={-490,6},r=64,stop=true,gentle=true,bonus=2000,name="СВАДЬБА",goal="Довезти торт к южному входу в парк и не помять машину",cash=2000,
            say={{"agnes","Торт в три яруса, свадьба в Центральном парке, жених уже нервничает. Вези так, будто на заднем сиденье спит котёнок."}},
            ok={"agnes","Ни трещинки! Невеста плачет, но это правильные слёзы."},
            late={"agnes","Верхний ярус теперь нижний. Невеста говорит, что так даже интереснее. Половину гонорара я отстояла."}}}},
    {id="again",who="theo",title="РЕВАНШ",hook="Тео уверен, что в прошлый раз ему просто не повезло",at="start",xp=350,reward="theo",steps={
        {kind="event",event="race",id="race3",spot="race3",name="БОЛЬШОЙ КРУГ",goal="Проехать с Тео гонку «Большой круг»",cash=4000,
            say={{"theo","Большой круг. Едем столько раз, сколько нужно, пока один из нас не признает очевидное. Я там знаю каждый люк. Два люка знают меня."}}}},
      fin={{"theo","Хорошо, признаю очевидное. Теперь у тебя есть титул, а у меня новая отговорка."}}},
    {id="camera",who="walter",title="ТОЧНОСТЬ",hook="Инженер на пенсии проверяет, не врёт ли его камера",at="radar",xp=220,steps={
        {kind="event",event="radar",id="radar4",speed=200,spot="radar4",name="РАДАР",goal="Проехать радар на Парк-авеню быстрее 200 км/ч",cash=2500,
            say={{"walter","Сорок лет я настраивал дорожные камеры. Эта, на Парк-авеню, была последней. Проверим, не врёт ли? Нужно больше двухсот. Штраф, если что, я выпишу себе."}}}},
      fin={{"walter","Точность до километра. Сорок лет, и ни разу не ошиблась. Совсем как моя жена."}}},
    {id="quiet",who="harry",title="ТИХАЯ ВОДА",hook="Рыбак уверен, что рыба чувствует настроение",at="pier",xp=200,steps={
        {kind="event",event="fish",need=4,spot="fish5",name="РЫБАЛКА",goal="Вытащить из реки четыре улова",cash=2000,
            say={{"harry","Рыба чувствует, кто торопится. Закинь удочку четыре раза и ни о чём не думай. О рыбе тоже: она это замечает."}}}},
      fin={{"harry","Видишь, тишина тоже ловится. Держи, это твоя доля за молчание."}}},
}
for i=#Career.side,1,-1 do local id=Career.side[i].id if id=="quiet" or id=="cake" then table.remove(Career.side,i) end end -- R129: closed with the fishing and the parcels
Career.byId={first=Career.first} for _,m in ipairs(Career.side) do Career.byId[m.id]=m end
Career.react={ -- one answer, once, to something that happens to everybody sooner or later
    vince={"vince","Осмотрелся? Лифт внизу довезёт до паркинга, машина там. Город большой, начни с малого. Появится дело, напишу."},
    car={"theo","Новая машина! Заведи и просто послушай минуту. Я так делаю каждый раз, соседи привыкли."},
    home={"oscar","Вещи уже в пути, а цветок с подоконника я перевёз лично. Он ехал впереди и пристёгнутым."},
    goal={"oscar","Получилось: сначала строчка в телефоне, теперь настоящий ключ. Выбирайте следующую цель, свободные крючки у меня ещё есть."},
    bust={"rita","Слышала сирены и сразу подумала о тебе. Кофе за счёт заведения, совет тоже: сначала тормози, потом спорь."},
    robbery={"oscar","Заходили двое в форме, спрашивали о вас. Я сказал, что вы очень вежливы. Это чистая правда."},
    fade={"theo","Вторая победа за день на той же трассе стоит меньше: организаторы тоже считают деньги. Завтра приз снова полный, а трасс в городе четыре."},
    chain={"theo","Видел, как ты проходишь между машинами. Я закрыл глаза, а ведь я просто стоял на тротуаре."},
    jump={"rita","Мимо моего окна пролетел человек с парашютом. Если это ты, я машу рукой!"},
    level5={"rita","Мне звонят и спрашивают, кто это так ездит. Отвечаю: сосед. И немного важничаю."},
    level10={"theo","Десятый уровень! Меня на заправке спросили, знаком ли я с тобой. Я сделал вид, что это ты со мной знаком."},
    level25={"oscar","О вас говорят в лифте. В нашем доме это выше, чем в газете."},
    level50={"oscar","Мэр просил ключи от города. Я ответил, что они уже у вас."},
    cards5={"rita","Пять открыток! Почерк знакомый, но пока не скажу чей. Ищи дальше."},
    cards20={"oscar","Значит, вы нашли все двадцать. Я писал их много лет назад, по одной в день, и оставлял там, где она бывала. В пятницу место рядом со мной не пустовало. Элис передаёт вам пирог с вишней. И спасибо."},
    places={"ida","Все места города, и ни одного пропущенного. Теперь экскурсии можешь водить ты, а я буду снимать."},
    city={"rita","Весь город спрашивает, кто ты. Я отвечаю: покупатель. Но горжусь."},
    week={"oscar","Семь дней вместе. Я завёл на вас отдельную чашку."},
    day1={"oscar","С возвращением. Всё на месте, даже погода."},
    day2={"rita","Новый день! Кофе свежий, булочки тоже, а дел в телефоне ровно три."},
    day3={"theo","Утро начинается с разгона. Потом можно кофе."},
    day4={"oscar","Лифт просил передать, что скучал. Лифты редко такое говорят."},
}
Career.idle={ -- what the three say when one walks up to them
    oscar={"Доброго дня. Или ночи: здесь легко сбиться.","Посылок нет, но приятный день возможен.","Соседи сверху купили барабан. Держитесь.","Дверь придержу, лифт уговорю."},
    rita={"Кофе свежий, новости вчерашние.","Если ищешь смысл, он на третьей полке, за печеньем.","Ночью город честнее. И очередь короче.","Оскар опять спрашивал, есть ли у тебя ужин."},
    theo={"Я не опаздываю. Я беру разгон.","Слышишь мотор? Вот и я не слышу. Значит, всё хорошо.","Третий поворот здесь злопамятный.","Машину лучше мыть, чем оправдывать."},
}
-- A line of the correspondence by its number: "first:4:1", "first:5:ok", "first:8:1:dusk", "medal:fin:1", "r:home".
function Career.line(id)
    local a,b,d,e=table.unpack(string.split(tostring(id),":"))
    if a=="r" then local r=Career.react[b] return r and r[1],r and r[2] end
    local m=Career.byId[a]
    if not m then return end
    local t
    if b=="fin" then t=m.fin and m.fin[tonumber(d) or 0]
    else
        local s=m.steps[tonumber(b) or 0]
        if s then if d=="ok" or d=="late" then t=s[d] else t=s.say and s.say[tonumber(d) or 0] end end
    end
    if not t then return end
    if type(t[2])=="table" then return t[1],t[2][e] or t[2].day end
    return t[1],t[2]
end
function Career.fill(text,Motors) -- {id} becomes the name the car has today
    return (text:gsub("{([%w_]+)}",function(id) for _,m in ipairs(Motors) do if m.id==id then return (m.title or m.name).." "..(m.series or "") end end return id end))
end
-- ===================================================================== places: name, x, z, reach, one true sentence
Career.places={
    {"times","ТАЙМС-СКВЕР",-1200,1850,95,"До 1904 года площадь называлась Лонгакр. Новое имя ей дала газета, которая сюда переехала."},
    {"subway","ВХОД В МЕТРО",-1345,2009,48,"Метро открылось в 1904 году и почти никогда не закрывается: поезда ходят всю ночь."},
    {"stage","ТЕАТРАЛЬНЫЙ КВАРТАЛ",-960,1850,70,"Бродвейским театр считают не по адресу, а по размеру: в зале должно быть не меньше пятисот мест."},
    {"broadway","БРОДВЕЙ",-1380,3300,85,"Самая старая дорога острова: по этой тропе ходили задолго до первых небоскрёбов."},
    {"sixth","ШЕСТАЯ АВЕНЮ",-640,3350,85,"С 1945 года она официально зовётся авеню Америк, но в городе по-прежнему говорят «Шестая»."},
    {"bryant","БРАЙАНТ-ПАРК",-640,2790,75,"Под лужайкой парка прячутся книги: там подземное хранилище городской библиотеки."},
    {"steam","ПАР ИЗ-ПОД ЗЕМЛИ",170,2600,75,"Пар над люками идёт от городской сети труб. Она греет дома Манхэттена с 1882 года."},
    {"grid","СЕТКА УЛИЦ",490,2600,75,"Прямые улицы придумали в 1811 году. На плане их было 155, хотя город занимал только край острова."},
    {"diamond","АЛМАЗНЫЙ РЯД",170,1450,60,"По соседству квартал, через который проходит большая часть бриллиантов страны."},
    {"cathedral","СОБОР СВЯТОГО ПАТРИКА",170,1290,62,"Когда собор закончили в 1878 году, шпилей у него не было. Их достроили через десять лет."},
    {"rink","РОКФЕЛЛЕР-ПЛАЗА",-205,1100,75,"Каток на площади открыли в 1936 году как временный. Временный он до сих пор."},
    {"fifth","ПЯТАЯ АВЕНЮ",170,720,85,"Отсюда считают дома: к западу от Пятой авеню улицы «западные», к востоку «восточные»."},
    {"rowhouse","РЯД МИЛЛИАРДЕРОВ",490,445,80,"Здесь стоят самые стройные небоскрёбы мира: один из них в 24 раза выше собственной ширины."},
    {"south","ЮЖНЫЙ ВХОД В ПАРК",-490,0,80,"В парке видели больше двухсот видов птиц: для перелётных стай он зелёный остров посреди камня."},
    {"tower","CENTRAL PARK TOWER",-985,0,85,"Прообраз этой башни — самый высокий жилой дом на Земле: 472 метра."},
    {"park","ЦЕНТРАЛЬНЫЙ ПАРК",-130,-1210,130,"Парк полностью рукотворный: пруды вырыли, холмы насыпали, а деревья привезли."},
    {"madison","МЭДИСОН-АВЕНЮ",810,2250,85,"Имя этой авеню стало означать рекламу: в середине XX века здесь работали главные агентства страны."},
    {"parkave","ПАРК-АВЕНЮ",1200,1450,85,"Под авеню идут поезда: её построили над железной дорогой."},
    {"p432","PARK 432",1200,663,80,"В высоких башнях оставляют пустые этажи: ветер проходит насквозь, и дом меньше качается."},
    {"terminal","ВОКЗАЛ ГРАНД-СЕНТРАЛ",1200,2820,80,"Созвездия на потолке главного зала нарисованы зеркально. Заметили это уже после открытия."},
    {"spire","ХРОМОВЫЙ ШПИЛЬ",1840,3024,85,"У прообраза этой башни шпиль тайно собрали внутри и подняли наверх всего за полтора часа."},
    {"third","ТРЕТЬЯ АВЕНЮ",1840,1480,85,"До 1955 года над этой улицей гремела надземная железная дорога."},
    {"empire","ЭМПАЙР-СТЕЙТ",-71,4250,95,"Построен за 410 дней. Молния бьёт в его шпиль больше двадцати раз в год."},
    {"s34","34-Я УЛИЦА",620,4250,85,"Каждый ноябрь сюда приходит парад с надувными великанами. Первые появились в 1927 году."},
    {"tanks","БАКИ НА КРЫШАХ",-2010,3650,85,"Деревянные баки на крышах работают до сих пор: они держат воду для верхних этажей."},
    {"kitchen","АДСКАЯ КУХНЯ",-2010,2250,85,"Так зовут кварталы к западу отсюда. Откуда взялось имя, спорят больше ста лет."},
    {"hudson","НАБЕРЕЖНАЯ ГУДЗОНА",-2768,1600,95,"Местные племена звали Гудзон рекой, которая течёт в обе стороны: прилив поднимается вверх на 240 километров."},
    {"yorkville","ПИРС YORKVILLE",2990,-674,80,"Йорквилл долго говорил по-немецки и по-венгерски: здесь селились пивовары и пекари."},
    {"river","ПИРС SUTTON",2990,628,80,"Ист-Ривер на самом деле не река, а пролив: течение меняет направление несколько раз в день."},
    {"port","ПОРТ НА ПИРСЕ 36",2990,1990,85,"Город вырос из порта: в середине XX века эта гавань была самой загруженной в мире."},
    {"murray","ПИРС MURRAY",2990,3108,80,"По легенде, в 1776 году хозяйка усадьбы на этом холме так долго угощала офицеров чаем, что армия противника успела уйти."},
    {"bellevue","ПИРС BELLEVUE",2990,3945,80,"Часть берега насыпана из обломков английского Бристоля: в войну их привозили кораблями вместо балласта."},
}
-- Twenty postcards of one correspondence: place, x, height, z, what is written on it. On foot only.
Career.cards={
    {"ПИРС SUTTON",3048,0,628,"Э., здесь ветер унёс вашу перчатку, а вы засмеялись. С тех пор ищу повод написать. О."},
    {"ПИРС YORKVILLE",3026,0,-674,"Э., на этом пирсе пекарь кормит чаек вчерашним хлебом. Чайки жалуются, но не улетают. О."},
    {"ПИРС MURRAY",3026,0,3110,"Э., мимо прошёл буксир с названием вашей улицы. Я снял шляпу. О."},
    {"ПИРС BELLEVUE",3047,0,3946,"Э., здесь тише всего. Слышно, как город думает, чем бы пошуметь. О."},
    {"СЕВЕР ПАРКА",-300,0,-1130,"Э., белка украла мой бутерброд и посмотрела так, будто виноват я. О."},
    {"ПОЛЯНА В ПАРКЕ",420,0,-420,"Э., дети запускали змея. Он зацепился за облако, честное слово. О."},
    {"РОКФЕЛЛЕР-ПЛАЗА",-250,0,1066,"Э., я упал на катке три раза. Один раз красиво. О."},
    {"СТУПЕНИ СОБОРА",202,0,1322,"Э., колокола начали ровно в ту минуту, когда я решился вам позвонить. Принял это за совет. У вас было занято. О."},
    {"ВОКЗАЛ ГРАНД-СЕНТРАЛ",1232,0,2850,"Э., стою под часами уже час. Никого не жду, просто здесь все кого-то встречают. О."},
    {"У ВХОДА В МЕТРО",-1328,0,2032,"Э., ехал не в ту сторону сорок минут. Впервые в жизни не расстроился. О."},
    {"ПОДНОЖИЕ ЭМПАЙР-СТЕЙТ",-150,0,4224,"Э., поднялся на самый верх, чтобы придумать первую фразу. Наверху её сдуло ветром. О."},
    {"У ДВЕРЕЙ NIGHT OWL",-656,0,1532,"Э., купил два кофе. Второй выпил сам, но думал о вас. О."},
    {"У КОФЕЙНИ MORROW",194,0,712,"Э., здесь подают какао с двумя ложками. Подозрительно удобно. О."},
    {"У ПЕКАРНИ ELM BAKES",1816,0,2130,"Э., пекарь спросил, кому пирог. Я покраснел, и он добавил вишни. О."},
    {"У ВИТРИНЫ AURELLE",146,0,1398,"Э., смотрел на витрину с кольцами. Случайно. Минут двадцать. О."},
    {"СКВЕР НА ВОСЬМОЙ",-2166,0,3030,"Э., на этой скамейке можно молчать вдвоём, и это не будет неловко. О."},
    {"СКВЕР НА ЛЕКСИНГТОН",1443,0,2075,"Э., шахматист в сквере обыграл меня и сказал: вы думаете о другом. Он прав. О."},
    {"НАБЕРЕЖНАЯ ГУДЗОНА",-2860,0,1700,"Э., солнце садится в Гудзон каждый вечер. Жаль смотреть одному. О."},
    {"ПЛОЩАДКА НАД ПАРКОМ",-978,860,174,"Э., меня пустили на самый верх. Город отсюда размером с ладонь: хватит, чтобы подарить. О."},
    {"У ТЕАТРА",-960,0,1876,"Э., два билета на пятницу, четвёртый ряд. Если не придёте, второе место займёт моя шляпа. О."},
}
-- R64: City Frames are deliberate photo-mode visits, not the existing automatic city
-- discovery, hidden postcards or today's three tasks. Six real ground-level viewpoints.
Career.frames={
    {id="times_frame",name="ОГНИ БРОДВЕЯ",x=-1200,z=1862.5,r=62,hint="Ваш автомобиль на фоне экранов Таймс-сквер. Попробуйте ночной свет."},
    {id="rink_frame",name="РОКФЕЛЛЕР-ПЛАЗА",x=-205,z=1087.5,r=62,hint="Каменные фасады и ступени площади. Поиграйте с перспективой."},
    {id="terminal_frame",name="ГРАНД-СЕНТРАЛ",x=1212.5,z=2820,r=62,hint="Парк-авеню и аркады вокзала. Хороший ракурс для машины."},
    {id="empire_frame",name="ЭМПАЙР-СТЕЙТ",x=-71,z=4237.5,r=62,hint="Шпиль на фоне неба. Широкий объектив поможет вместить город."},
    {id="hudson_frame",name="ЗАКАТ У ГУДЗОНА",x=-2860,z=1700,r=60,foot=true,hint="Пешком к набережной. Попробуйте тёплый свет над рекой."},
    {id="sutton_frame",name="ПИРС SUTTON",x=3030,z=628,r=34,foot=true,hint="Пешком на пирс. Вода, небо и город в одном кадре."},
}
Career.FRAME_CASH=350 Career.FRAME_MAX=3
function Career.frameCount(t)
    local n=0 for _,site in ipairs(Career.frames) do if t and t[site.id] then n+=1 end end return n
end
function Career.framePoint(R,i)
    local s=Career.frames[i] return s and V(R.origin+s.x,0,s.z)
end
function Career.frameAt(R,at,foot)
    if not at or at.Y< -5 or at.Y>12 then return end
    local best,bd
    for i,site in ipairs(Career.frames) do
        if foot or not site.foot then
            local d=(at.X-R.origin-site.x)^2+(at.Z-site.z)^2
            if d<=site.r^2 and (not bd or d<bd) then best,bd=i,d end
        end
    end
    return best
end
function Career.day() return math.floor(os.time()/86400) end
function Career.hour() return ((workspace:GetServerTimeNow()-(workspace:GetAttribute("DayEpoch") or 0))/60)%24 end
function Career.part(h) return h>=5 and h<9 and "dawn" or h>=9 and h<17 and "day" or h>=17 and h<20.5 and "dusk" or "night" end
-- ===================================================================== where things are
local function byId(R,Life) -- the shared list of places of module Life, by id
    if Career.map then return Career.map end
    local t={} for _,s in ipairs(Life.spots(R)) do t[s.id]=s end
    Career.map=t
    return t
end
function Career.at(R,Life,s) -- the point a step leads to
    if s.at then return V(R.origin+s.at[1],0,s.at[2]) end
    local q=s.spot and byId(R,Life)[s.spot]
    return q and V(q.p.X,0,q.p.Z)
end
-- Where the people of the stories stand (a frame that looks at the street).
function Career.stand(R,Life,key)
    local store={fuel=4,coffee=2,gems=3,bakery=8,market=1}
    if store[key] then local s=R.stores[store[key]] return s.frame*C(key=="fuel" and -11 or 8.5,0,-4.5) end
    local map=byId(R,Life)
    if key=="home" then return R.flats[1].door*C(8,0,-5) end
    if key=="stage" then return C(R.origin-1000,0,1872)*A(0,0,0) end
    if key=="start" then local s=map.race1 return C(s.p+V(7,0,-12))*A(0,math.pi/2,0) end
    if key=="radar" then local s=map.radar4 return C(s.p+V(22,0,-26))*A(0,math.pi/2,0) end
    if key=="pier" then local s=map.fish5 return C(s.p+V(-14,0,9))*A(0,math.pi/2,0) end
end
-- ===================================================================== tasks of the day: the same three for everybody
local function km(n) return n.." км" end
local WHEEL={
    {kind="km",need=12,text="Проехать "..km(12),xp=150,cash=1500},
    {kind="near",need=12,text="Разойтись впритирку 12 раз",xp=150,cash=1500},
    {kind="chain",need=2500,text="Собрать цепочку на 2 500 очков",xp=170,cash=1700},
    {kind="radar",need=3,text="Пройти три радара быстрее 150 км/ч",xp=150,cash=1500},
    {kind="drift",need=2,text="Дважды получить звезду за дрифт",xp=170,cash=1700},
}
local DEED={
    {kind="race",need=2,text="Доехать до финиша в двух гонках",xp=180,cash=1800},
    {kind="robbery",need=1,text="Ограбить одну кассу",xp=180,cash=1800},
    {kind="jump",need=1,text="Приземлиться с парашютом в круг",xp=170,cash=1700},
    {kind="fence",need=1,text="Сдать машину скупщику",xp=180,cash=1800},
    {kind="race",need=1,win=true,text="Выиграть одну гонку",xp=200,cash=2000},
}
local TOUR={ -- three places a day
    {"times","terminal","river"},{"broadway","park","port"},{"rink","empire","hudson"},{"cathedral","spire","bellevue"},{"bryant","p432","murray"},{"south","third","s34"},{"stage","madison","tanks"},
}
Career.NEWS=151 -- the last number of the page «НОВОЕ» in the phone (Phone.lua); whoever has not read it is told once
Career.ALL={cash=2500,xp=250,step=250,week=10000}
local placeBy={} for i,p in ipairs(Career.places) do placeBy[p[1]]=i end
Career.placeBy=placeBy
local shelf={}
function Career.tasks(day)
    if shelf[day] then return shelf[day] end
    local a=WHEEL[day%#WHEEL+1]
    local b=DEED[(day*2+math.floor(day/#WHEEL))%#DEED+1]
    local c
    if day%4==3 then c={kind="walk",need=600,text="Пройти пешком 600 метров",xp=130,cash=1300}
    else
        local t=TOUR[day%#TOUR+1]
        local names={} for i,id in ipairs(t) do names[i]=Career.places[placeBy[id]][2] end
        c={kind="visit",need=3,places=t,text="Заехать: "..table.concat(names,"  •  "),xp=170,cash=1700}
    end
    shelf[day]={a,b,c}
    return shelf[day]
end

-- ===================================================================== voluntary public-scene dispatch
Career.PATROL_CASH=300 Career.PATROL_MAX=4
function Career.patrolSite(R,key)
    if key=="bank" then local f=R.bank.frame return {key=key,name="TIDE BANK",frame=f,p=f*V(0,0,-6),bank=true} end
    local n=type(key)=="string" and key:match("^store(%d+)$")
    local site=n and R.stores[tonumber(n)]
    if site then return {key=key,name=site.name,frame=site.frame,p=site.frame*V(0,0,-6)} end
end
-- All trust stays here on the server. The controller accepts a private alarm transition
-- from Teller only; its public interface only selects a fixed site and confirms a report.
-- The injected context also lets the real-engine guard exercise multiple independent subjects.
function Career.patrol(c)
    local P={} local cases,roles,pairsByID,lastEpisode={},{},{},{}
    local caseSequence,pairDay,pairObservers=0,0,0
    local sites={} for i in ipairs(c.R.stores) do local k="store"..i sites[k]=Career.patrolSite(c.R,k) end sites.bank=Career.patrolSite(c.R,"bank")
    local function dayPairs()
        local day=c.day() if day~=pairDay then pairDay=day pairObservers=0 table.clear(pairsByID) end
    end
    local function private(p) return p:GetAttribute("InApartment") or p:GetAttribute("InParking") or p:GetAttribute("Studio") end
    local function root(p)
        if not p or not p.Parent then return end
        local r,h=c.rootOf(p)
        if r and h and h.Health>0 and not h.SeatPart then return r,h end
    end
    local function dutyOK(p,foot)
        local pr=c.profile[p] local r,h=root(p)
        if not pr or pr.readOnly or p:GetAttribute("WalletTemporary") or not r or not h or c.stars(p)>0
            or private(p) or p:GetAttribute("InStore") or (p:GetAttribute("ShopVisit") or 0)~=0 or p:GetAttribute("Getaway") then return end
        if p:GetAttribute("OnFoot")==true then
            if r.Anchored or p.Character:FindFirstChildWhichIsA("Tool") then return end
        elseif foot or p:GetAttribute("NoCar")~=false or not c.ownedCar(p) then return end
        return r
    end
    local function targetRoot(e)
        local p=e.target local site=e.site
        if c.clock()-e.at>90 or p.Character~=e.character or c.stars(p)<=0 or private(p) or p:GetAttribute("OnFoot")~=true then return end
        local r=root(p) if not r or r.Anchored then return end
        local q=site.frame:PointToObjectSpace(r.Position)
        if q.Y< -1 or q.Y>12 or q.Z<0 or q.Z>(site.bank and 78 or 35) or math.abs(q.X)>(site.bank and 34 or 24) then return end
        return r
    end
    local function purge()
        for k,e in pairs(cases) do if not targetRoot(e) then cases[k]=nil end end
    end
    local function used(p,target)
        dayPairs() local row=pairsByID[p.UserId] return row and row[target.UserId] or false
    end
    local function remember(p,target)
        dayPairs() local row=pairsByID[p.UserId]
        if not row then
            -- Bounded per-server/day memory, no friend graph or saved target identities.
            if pairObservers>=512 then return false end
            row={} pairsByID[p.UserId]=row pairObservers+=1
        end
        if row[target.UserId] then return false end row[target.UserId]=true return true
    end
    local function find(id)
        if type(id)~="number" or id~=id or id%1~=0 then return end
        for _,e in pairs(cases) do if e.id==id then return e end end
    end
    local function snapshot(p,msg)
        local role=roles[p]
        if role and not dutyOK(p,false) then roles[p]=nil role=nil end
        local a=c.account(p) local count=a and a.count or 0
        local list={}
        if role and count<Career.PATROL_MAX then
            for _,e in pairs(cases) do
                if e.target~=p and e.target.UserId~=p.UserId and not used(p,e.target) and targetRoot(e) then
                    -- No player name, user ID, live coordinates, wanted rating, or private data.
                    list[#list+1]={id=e.id,site=e.site.key}
                end
            end
            table.sort(list,function(a_,b_) return a_.id<b_.id end)
        end
        local selected=role and role.selected
        if selected then local found=false for _,q in ipairs(list) do if q.id==selected then found=true break end end
            if not found then role.selected=nil selected=nil end
        end
        c.send(p,{duty=role~=nil,count=count,selected=selected,cases=list},msg)
    end
    local function broadcast(except)
        purge() for p in pairs(roles) do if p.Parent then if p~=except then snapshot(p) end else roles[p]=nil end end
    end
    function P.duty(p,on)
        if on==true then
            if not dutyOK(p,false) then snapshot(p,"ДЕЖУРСТВО ДОСТУПНО БЕЗ РОЗЫСКА, С ДОСТУПНЫМ КОШЕЛЬКОМ") return end
            roles[p]=roles[p] or {} snapshot(p,"ВЫ НА ДЕЖУРСТВЕ  •  БЕЗ ОБЯЗАТЕЛЬНЫХ ВЫЗОВОВ")
        elseif on==false then roles[p]=nil snapshot(p,"ДЕЖУРСТВО ЗАВЕРШЕНО") end
    end
    function P.list(p) purge() snapshot(p) end
    -- Existing Career heartbeat calls this only for the selected case; no world scan,
    -- no line-of-sight ray, and no new worker. A stale selection releases its route promptly.
    function P.tick(p)
        local role=roles[p] if not role then return end
        if not dutyOK(p,false) then P.off(p) return end
        if role.selected then
            local e=find(role.selected)
            if not e then snapshot(p,"СИГНАЛ ЗАКРЫТ")
            elseif not targetRoot(e) then cases[e.site.key]=nil broadcast() end
        end
    end
    function P.activeCount() purge() local n=0 for _ in pairs(cases) do n+=1 end return n end
    function P.select(p,id)
        local role=roles[p] if not role or not dutyOK(p,false) then snapshot(p) return end
        if id==false then role.selected=nil snapshot(p,"ВЫЗОВ ОТПУЩЕН  •  БЕЗ ШТРАФА") return end
        purge() local e=find(id) local a=c.account(p)
        if not e or e.target==p or e.target.UserId==p.UserId or used(p,e.target) or not a or a.count>=Career.PATROL_MAX then snapshot(p,"СИГНАЛ УЖЕ НЕДОСТУПЕН") return end
        role.selected=id snapshot(p,"ПОДОЙДИТЕ К МЕСТУ СИГНАЛА ПЕШКОМ")
    end
    function P.record(p,key,episode)
        local site=sites[key]
        if not p or not p.Parent or not site or type(episode)~="number" or episode~=episode or episode<0 or episode>1e12 then return end
        -- Teller's server time is monotonic per public site. Remember the last alarm even
        -- after the case was consumed so a repeated/late trusted event cannot reopen it.
        if lastEpisode[key] and episode<=lastEpisode[key] then return end lastEpisode[key]=episode
        local e={target=p,site=site,episode=episode,at=c.clock(),character=p.Character}
        if not targetRoot(e) then return end
        caseSequence=caseSequence%1e9+1 e.id=caseSequence cases[key]=e broadcast()
    end
    function P.close(p,key,episode)
        local e=cases[key]
        if e and e.target==p and e.episode==episode then cases[key]=nil broadcast() end
    end
    function P.off(p)
        if roles[p] then roles[p]=nil snapshot(p,"ДЕЖУРСТВО ЗАВЕРШЕНО") end
    end
    function P.clearTarget(p)
        local changed=false for k,e in pairs(cases) do if e.target==p then cases[k]=nil changed=true end end
        if changed then broadcast() end
    end
    function P.reset(p) P.off(p) P.clearTarget(p) end
    function P.leave(p) roles[p]=nil P.clearTarget(p) end
    function P.report(p,id)
        local role=roles[p] local observer=dutyOK(p,true)
        if not role or not observer or role.selected~=id then snapshot(p,"ПОДОЙДИТЕ ПЕШКОМ НА ДЕЖУРСТВЕ") return end
        local t=c.clock() if t-(role.last or -99)<1 then return end role.last=t
        purge() local e=find(id) local a=c.account(p)
        if not e or e.target==p or e.target.UserId==p.UserId or used(p,e.target) or not a or a.count>=Career.PATROL_MAX then snapshot(p,"СИГНАЛ УЖЕ НЕДОСТУПЕН") return end
        local target=targetRoot(e)
        if not target or (observer.Position-e.site.p).Magnitude>25 or math.abs(observer.Position.Y-e.site.p.Y)>10
            or (observer.Position-target.Position).Magnitude>48 or not c.visible(p,e.target,observer,target) then
            snapshot(p,"ПОДТВЕРЖДЕНИЕ НУЖНО НА МЕСТЕ ВИДИМОГО СИГНАЛА") return
        end
        if not remember(p,e.target) then snapshot(p,"ЭТОТ СИГНАЛ УЖЕ ПОДТВЕРЖДЕН") return end
        -- Consume globally BEFORE reward/feedback. Never affect an unrelated player, issue
        -- further stars, charge the suspect, or expose any arrest authority to the client.
        cases[e.site.key]=nil role.selected=nil a.count+=1
        local paid=c.add(p,Career.PATROL_CASH,"patrol")~=false
        if paid then
            c.mark(p)
            if c.seen then c.seen(e.target) end -- existing visible-wanted check, once and only this live episode
            snapshot(p,"СИГНАЛ ПЕРЕДАН В ПАТРУЛЬ  •  +$"..Career.PATROL_CASH)
        else a.count-=1 snapshot(p,"КОШЕЛЁК НЕДОСТУПЕН") end
        broadcast(p)
    end
    return P
end

-- ===================================================================== server
local XP={race={250,170,120,60},fence=140,robbery=140,vault=500,fish=22,jump={60,110,180},star=60,pass=15,place=60,card=80,car=200,home=400}
Career.XP=XP
local CASH={place=250,card=400,guide=15000,post=25000,city=10000}
Career.CASH=CASH
local FADE={1,.6,.4}
function Career.server(c)
    local R,Life,Motors,Economy,PRICES=c.R,c.Life,c.Motors,c.Economy,c.PRICES
    local K={}
    local patrol
    local net=Instance.new("RemoteEvent") net.Name="CareerNet" net.Parent=c.store
    local S={} -- what is only known while the player is here
    local flats={} for _,f in ipairs(R.flats) do flats[f.id]=f end
    local cars={} for i,m in ipairs(Motors) do if not m.hidden and not m.street and m.id then cars[m.id]=m end end
    local spotOf=byId(R,Life)
    local first=Career.first
    local function num(x,lo,hi,d) return type(x)=="number" and x==x and math.clamp(x,lo,hi) or d end
    local function tab(x) return type(x)=="table" and x or {} end
    local clean=setmetatable({},{__mode="k"}) -- saves that have been looked through
    local frameSequence=0
    local function frameDay(s,day)
        local f=s.frames
        if type(f)~="table" then s.frames={day=day,seen={},today={}} return true end
        if f.day==day then return false end
        f.day=day f.today={} return true
    end
    local function book(p) -- the player's page of the save; old and damaged ones get their defaults here
        local pr=c.profile[p]
        if not pr then return end
        pr.life=tab(pr.life)
        local s=pr.life.career
        if type(s)=="table" and clean[s] then return s end
        s=tab(s) pr.life.career=s clean[s]=true
        s.xp=math.floor(num(s.xp,0,1e7,0))
        s.step=math.floor(num(s.step,1,#first.steps+1,1))
        s.skip=s.skip==true or nil
        if s.welcome~="pending" and s.welcome~="free" and s.welcome~="story" then s.welcome=nil end
        if s.welcome=="pending" then s.skip=true end -- even ignoring the invitation leaves the whole city open
        s.news=math.floor(num(s.news,0,1e6,0))
        for _,k in ipairs({"log","finds","cards","side","seen","titles","fade","been","stats"}) do s[k]=tab(s[k]) end
        -- Legacy saves need no migration; bound the new journal to its six known keys.
        local old=tab(s.frames) local seen,today=tab(old.seen),tab(old.today) local day=Career.day()
        local frames={day=day,seen={},today={}}
        for _,site in ipairs(Career.frames) do
            if seen[site.id]==1 or seen[site.id]==true then frames.seen[site.id]=1 end
            if old.day==day and (today[site.id]==1 or today[site.id]==true) then frames.today[site.id]=1 end
        end
        s.frames=frames
        local patrol=tab(s.patrol) s.patrol={day=day,count=patrol.day==day and math.floor(num(patrol.count,0,Career.PATROL_MAX,0)) or 0}
        while #s.log>40 do table.remove(s.log,1) end
        for _,k in ipairs({"prog","paid"}) do local t=tab(s[k]) s[k]={num(t[1],0,1e6,0),num(t[2],0,1e6,0),num(t[3],0,1e6,0)} end
        s.day=num(s.day,0,1e6,0) s.days=math.floor(num(s.days,0,1e5,0))
        if s.run~=nil then
            local m=type(s.run)=="table" and Career.byId[s.run.id]
            if not m or m==first or s.side[s.run.id] then s.run=nil
            else s.run={id=s.run.id,step=math.floor(num(s.run.step,1,#m.steps,1)),n=num(s.run.n,0,1e6,0)} end
        end
        if s.goal~=nil and not (type(s.goal)=="string" and ((cars[s.goal] and not cars[s.goal].auctionOnly) or flats[s.goal])) then s.goal=nil end
        if s.title~=nil and type(s.title)~="string" then s.title=nil end
        return s
    end
    K.book=book
    local function level(p) local s=book(p) return s and (Career.level(s.xp)) or 1 end
    K.level=level
    local function mayPaint(p,i) if i>18 then local pr=c.profile[p] local k=pr and type(pr.life)=="table" and pr.life.keep return type(k)=="table" and k["p"..i]~=nil end return level(p)>=Career.paintLevel(i) end -- R114: 19 to 24 come from seasons
    K.mayPaint=mayPaint
    local function hold(p) c.touch(p) local q=S[p] if q then q.ui=true end end
    local function badge(p) -- what the others see of him
        local s=book(p)
        if not s then return end
        local n=Career.level(s.xp)
        local t=s.title and s.titles[s.title] and Career.titleName(s.title)
        if not t and s.title then local k=tonumber(s.title) if k and k<=n then for _,q in ipairs(Career.titles) do if q[1]==k then t=q[2] end end end end
        t=t or Career.titleOf(n)
        if p:GetAttribute("Level")~=n then p:SetAttribute("Level",n) end
        if p:GetAttribute("Title")~=t then p:SetAttribute("Title",t) end
        local tag=S[p] and S[p].tag
        if tag and tag.Parent then tag.Text="УР. "..n.."  •  "..t end
    end
    local function feed(p,text) -- a short line for everybody else
        local q=S[p]
        if not q or os.clock()-(q.fed or -99)<12 then return end
        q.fed=os.clock()
        for _,o in ipairs(c.players()) do if o~=p then net:FireClient(o,"feed",p.DisplayName,text) end end
    end
    local function write(p,s,id) -- one more message in the phone
        table.insert(s.log,id)
        while #s.log>40 do table.remove(s.log,1) end
        net:FireClient(p,"msg",id) hold(p)
    end
    local function react(p,s,key) if not s.seen[key] and Career.react[key] then s.seen[key]=1 write(p,s,"r:"..key) end end
    local function pay(p,cash,why) if cash and cash>0 then Economy.add(p,cash,why or "story") end end
    local function give(p,s,xp,why)
        if xp<=0 then return end
        if why=="task" and c.season then c.season(p,xp*.5) end -- R114
        local a=Career.level(s.xp)
        s.xp=math.min(1e7,s.xp+xp)
        local b=Career.level(s.xp)
        net:FireClient(p,"xp",xp,s.xp,why)
        if b>a then
            local sum=0 for k=a+1,b do sum+=Career.gift(k) end
            pay(p,sum,"level")
            badge(p)
            net:FireClient(p,"level",b,sum,a)
            for _,k in ipairs({5,10,25,50}) do if b>=k and a<k then react(p,s,"level"..k) end end
            if math.floor(b/5)>math.floor(a/5) then feed(p,"УРОВЕНЬ "..b.."  •  "..Career.titleOf(b)) end
        end
        hold(p)
    end
    local function title(p,s,id) if not s.titles[id] then s.titles[id]=1 net:FireClient(p,"title",id) hold(p) end end
    -- ---------- stories
    local function current(s)
        if s.run then local m=Career.byId[s.run.id] return m,s.run.step,m.steps[s.run.step] end
        if not s.skip and s.step<=#first.steps then return first,s.step,first.steps[s.step] end
    end
    K.current=current
    local function dents(p) local d,sum=c.damageAt[p] or 0,0 for _=1,6 do sum+=d%4 d=math.floor(d/4) end return sum end
    local function begin(p,s) -- a new step: its messages, the clock, the car as it is now
        local q=S[p]
        local m,k,step=current(s)
        if q then q.since=os.clock() q.stay=0 q.dents=dents(p) q.hurt=false end
        if not step then return end
        for i,l in ipairs(step.say or {}) do write(p,s,m.id..":"..k..":"..i..(type(l[2])=="table" and ":"..Career.part(Career.hour()) or "")) end
        pay(p,step.gift)
        hold(p)
    end
    local function finish(p,s,good) -- the step is done
        local m,k,step=current(s)
        if not step then return end
        local q=S[p]
        local cash=step.cash or 0
        if good and step.bonus then cash+=step.bonus end
        if good and step.ok then write(p,s,m.id..":"..k..":ok") elseif not good and step.late then write(p,s,m.id..":"..k..":late") end
        pay(p,cash)
        local over=k>=#m.steps
        net:FireClient(p,"step",m.id,k,cash,over)
        if step.xp then give(p,s,step.xp,"story") end
        if not over then
            if s.run then s.run.step=k+1 s.run.n=0 else s.step=k+1 end
            begin(p,s) return
        end
        if m==first then s.step=k+1 else s.side[m.id]=1 s.run=nil end
        for i in ipairs(m.fin or {}) do write(p,s,m.id..":fin:"..i) end
        if m.reward then title(p,s,m.reward) end
        give(p,s,m.xp or 0,"story")
        if m~=first then
            local all=true for _,x in ipairs(Career.side) do all=all and s.side[x.id]~=nil end
            if all and not s.titles.city then title(p,s,"city") pay(p,CASH.city) react(p,s,"city") end
        end
        if q then q.since=nil end
        hold(p)
    end
    local function near(at,x,z,r) return (at.X-x)^2+(at.Z-z)^2<r*r end
    local function out(p) return p:GetAttribute("NoCar")==false and not p:GetAttribute("OnFoot") end
    local function inside(p) return p:GetAttribute("InApartment") or p:GetAttribute("InParking") or p:GetAttribute("InStore") or p:GetAttribute("Studio") end
    local function check(p,s,q,at,foot,pace) -- does the world already look as the step wants it?
        local _,_,step=current(s)
        if not step then return end
        local kind=step.kind
        if kind=="phone" then return q.opened or p:GetAttribute("InParking") or out(p),true
        elseif kind=="park" then return p:GetAttribute("InParking") or out(p),true
        elseif kind=="drive" then return out(p),true
        elseif kind=="goal" then return s.goal~=nil,true
        elseif kind=="card" then return s.cards["c"..step.card]~=nil,true
        elseif kind=="home" then return (p:GetAttribute("InParking") or p:GetAttribute("InApartment")) and true,true
        elseif kind=="go" and at and not inside(p) and at.Y<22 then
            if step.gentle and not foot then local d=dents(p) if d>(q.dents or d) then q.hurt=true end q.dents=d end
            if step.foot and not foot or step.car and (foot or c.driving(p)~=step.car) then return end
            local to=Career.at(R,Life,step)
            if not to or not near(at,to.X,to.Z,step.r) then return end
            if step.stop and pace>(foot and 9 or 26) then return end
            if step.hours then
                local h,ok=Career.hour(),false for _,w in ipairs(step.hours) do ok=ok or h>=w[1] and h<w[2] end
                if not ok then return end
            end
            local good=true
            if step.time then good=q.since~=nil and os.clock()-q.since<=step.time end
            if step.gentle then good=not q.hurt end
            return true,good
        end
    end
    local function matches(step,a,b,d) -- does this event belong to the step or task?
        if step.id and step.id~=a then return false end
        if step.win and b~=1 then return false end
        if step.speed and (type(d)~="number" or d<step.speed) then return false end
        return true
    end
    -- ---------- the day
    local function newDay(p,s)
        local d=Career.day()
        local reset=frameDay(s,d)
        if s.day==d then if reset then hold(p) end return end
        local before=s.day
        s.day=d s.prog={0,0,0} s.paid={0,0,0} s.been={} s.fade={}
        if before>0 and s.step>#first.steps then
            local key="day"..(d%4+1)
            write(p,s,"r:"..key)
        end
        hold(p)
    end
    local function task_(p,s,kind,value,a,b,d,most) -- progress of the three; most=true: the best single result counts
        for i,t in ipairs(Career.tasks(s.day)) do
            if t.kind==kind and s.paid[i]==0 and matches(t,a,b,d) then
                local old=s.prog[i]
                s.prog[i]=math.min(t.need,most and math.max(old,value) or old+value)
                if s.prog[i]~=old then local q=S[p] if q then q.ui=true end end
                if s.prog[i]>=t.need then
                    s.paid[i]=1
                    pay(p,t.cash,"task")
                    net:FireClient(p,"task",i,t.cash)
                    give(p,s,t.xp,"task")
                    if s.paid[1]+s.paid[2]+s.paid[3]==3 then
                        s.days+=1
                        local sum=Career.ALL.cash+Career.ALL.step*math.min(s.days,8)
                        if s.days%7==0 then sum+=Career.ALL.week end
                        pay(p,sum,"task") net:FireClient(p,"day",s.days,sum)
                        give(p,s,Career.ALL.xp,"task")
                        if s.days>=7 then title(p,s,"week") react(p,s,"week") end
                    end
                    hold(p)
                end
            end
        end
    end
    -- ---------- everything that happens to a player comes through here
    local function event(p,kind,a,b,d)
        local s=book(p)
        if not s then return end
        newDay(p,s)
        if kind=="race" then -- a: track, b: place
            give(p,s,math.floor((XP.race[b] or 60)*math.max(.5,FADE[s.fade[a] or 1] or .3)),"race")
            s.stats.races=(s.stats.races or 0)+1
            if b==1 then s.stats.wins=(s.stats.wins or 0)+1 end
        elseif kind=="fence" then give(p,s,XP.fence,"fence")
        elseif kind=="robbery" then give(p,s,XP.robbery,"robbery") react(p,s,"robbery")
        elseif kind=="vault" then -- every bag reports: one heist counts once
            local q=S[p] if not q or os.clock()-(q.vaultAt or -999)<120 then return end
            q.vaultAt=os.clock() give(p,s,XP.vault,"robbery") feed(p,"ХРАНИЛИЩЕ TIDE BANK ВСКРЫТО")
        elseif kind=="radar" or kind=="drift" then -- b: stars, d: speed or points
            local best=s.stats[kind] or 0
            if (d or 0)>best then s.stats[kind]=math.floor(d) end
            local q=S[p]
            if q and os.clock()-(q[kind.."At"] or -99)>12 then q[kind.."At"]=os.clock() give(p,s,XP.pass*math.max(1,b),kind) end
        elseif kind=="star" then give(p,s,XP.star*b,"star") return
        elseif kind=="jump" then give(p,s,math.floor((XP.jump[b] or 60)*math.max(.5,FADE[s.fade[a] or 1] or .3)),"jump") react(p,s,"jump")
        elseif kind=="fish" then give(p,s,XP.fish,"fish")
        elseif kind=="taxi" or kind=="parcel" then give(p,s,kind=="taxi" and 45 or 35,kind) s.stats[kind]=(tonumber(s.stats[kind]) or 0)+1 hold(p)
        elseif kind=="bust" then react(p,s,"bust") return
        elseif kind=="buy" then
            local car,flat=cars[a],flats[a]
            if not car and not flat then return end
            local goal=s.goal==a
            if goal then s.goal=nil end
            if car then react(p,s,"car") else react(p,s,"home") end
            if goal then react(p,s,"goal") end
            feed(p,car and "НОВАЯ МАШИНА: "..(car.title or car.name).." "..(car.series or "") or "НОВЫЙ ДОМ: "..flat.title)
            give(p,s,car and XP.car or XP.home,"buy")
            return
        end
        task_(p,s,kind,1,a,b,d)
        local _,_,step=current(s)
        if step and step.kind=="event" and step.event==kind then
            if matches(step,a,b,d) then
                local n=1
                if s.run then s.run.n=(s.run.n or 0)+1 n=s.run.n end
                if n>=(step.need or 1) then finish(p,s,kind~="race" or b==1) else hold(p) end
            end
        end
    end
    K.fresh=function(p) local s=book(p) return s~=nil and s.welcome=="pending" and not s.seen.arrival and not s.seen.quick and #s.log<=1 end -- R105: really new (module Start)
    K.begun=function(p,done) local s=book(p) if not s then return end s.seen.quick=done and 2 or 1 if done and s.step<4 and not s.run then s.step=4 end hold(p) end
    K.event=function(p,...) local ok,err=pcall(event,p,...) if not ok then warn("[NYD] career: "..tostring(err)) end end
    -- A prize won again on the same day at the same place pays less (the first one is always full).
    function K.fade(p,id,sum)
        local s=book(p)
        if not s or sum<=0 then return sum end
        newDay(p,s)
        local n=(tonumber(s.fade[id]) or 0)+1
        s.fade[id]=n
        if n==2 and string.sub(id,1,4)=="race" then react(p,s,"fade") end
        return math.floor(sum*(FADE[n] or .3)/10+.5)*10
    end
    -- ---------- the pulse: twice a second for every player
    local function tick(p,q,now)
        local s=book(p)
        if not s then return end
        newDay(p,s)
        local foot=p:GetAttribute("OnFoot")==true
        local root=c.rootOf(p)
        local at if foot then at=root and root.Position else at=c.carAt[p] end
        local hidden=inside(p)
        local span=math.max(.05,now-(q.t or now))
        local pace=0
        if at and q.at and q.foot==foot and not hidden then
            local d=((at.X-q.at.X)^2+(at.Z-q.at.Z)^2)^.5
            pace=d/span
            if foot then
                if pace<30 and at.Y<60 then
                    q.walk=(q.walk or 0)+d*.28
                    if q.walk>=10 then local n=math.floor(q.walk) q.walk-=n s.stats.walk=(s.stats.walk or 0)+n task_(p,s,"walk",n) end
                end
            elseif p:GetAttribute("NoCar")==false and pace<430 then
                q.odo+=d q.km=(q.km or 0)+d*.00028
                if q.km>=1 then q.km-=1 s.stats.km=(s.stats.km or 0)+1 give(p,s,10,"km") task_(p,s,"km",1) end
            end
        end
        q.at,q.foot,q.t,q.pace=at,foot,now,pace
        if patrol then patrol.tick(p) end
        if at and not hidden then
            local x,z=at.X-R.origin,at.Z
            if at.Y<30 then
                for i,w in ipairs(Career.places) do
                    if (w[3]-x)^2+(w[4]-z)^2<w[5]^2 then
                        if not s.finds[w[1]] then
                            s.finds[w[1]]=1
                            pay(p,CASH.place,"place") net:FireClient(p,"find",i,CASH.place) give(p,s,XP.place,"place")
                            local n=0 for _,o in ipairs(Career.places) do if s.finds[o[1]] then n+=1 end end
                            if n==#Career.places and not s.titles.guide then title(p,s,"guide") pay(p,CASH.guide) react(p,s,"places") feed(p,"ОТКРЫТЫ ВСЕ МЕСТА ГОРОДА") end
                        end
                        for k,t in ipairs(Career.tasks(s.day)) do
                            if t.kind=="visit" and s.paid[k]==0 and table.find(t.places,w[1]) and not s.been[w[1]] then s.been[w[1]]=1 task_(p,s,"visit",1) end
                        end
                    end
                end
            end
            if foot then
                for i,w in ipairs(Career.cards) do
                    if not s.cards["c"..i] and (w[2]-x)^2+(w[4]-z)^2<7*7 and at.Y>w[3]-3 and at.Y<w[3]+9 then
                        s.cards["c"..i]=1
                        local n=0 for k=1,#Career.cards do if s.cards["c"..k] then n+=1 end end
                        pay(p,CASH.card,"card") net:FireClient(p,"card",i,CASH.card,n) give(p,s,XP.card,"card")
                        if n>=5 then react(p,s,"cards5") end
                        if n==#Career.cards and not s.titles.post then title(p,s,"post") pay(p,CASH.post) react(p,s,"cards20") feed(p,"НАЙДЕНЫ ВСЕ ОТКРЫТКИ") end
                    end
                end
            end
        end
        for _=1,3 do -- somebody who is quicker than the story moves through several steps at once
            local done,good=check(p,s,q,at,foot,pace)
            if not done then break end
            finish(p,s,good)
        end
    end
    local function patrolAccount(p)
        local s=book(p) if not s then return end
        local day=Career.day() local a=s.patrol
        if type(a)~="table" or a.day~=day then a={day=day,count=0} s.patrol=a hold(p) end
        return a
    end
    patrol=Career.patrol({R=R,profile=c.profile,clock=os.clock,day=Career.day,rootOf=c.rootOf,account=patrolAccount,
        stars=function(p) return p:GetAttribute("Wanted") or 0 end,
        ownedCar=function(p) local id=p:GetAttribute("NYDOwnDriving") local m=cars[id] local pr=c.profile[p] return m and pr and ((m.price or 0)==0 or pr.owned and pr.owned[id]==true) end,
        visible=function(p,target,a,b)
            local params=RaycastParams.new() params.FilterType=Enum.RaycastFilterType.Exclude
            params.FilterDescendantsInstances={p.Character,target.Character} params.RespectCanCollide=true
            local from=a.Position+V(0,1,0) local way=b.Position+V(0,1,0)-from
            return way.Magnitude<.1 or not workspace:Raycast(from,way,params)
        end,
        add=Economy.add,mark=function(p) local s=book(p) if s then s.stats.patrol=(tonumber(s.stats.patrol) or 0)+1 hold(p) end end,
        seen=c.patrolSeen,send=function(p,data,msg) net:FireClient(p,"patrolState",data,msg) end})
    K.patrol=patrol -- private server table; client never receives a constructor/state instance.
    local function push(p,q)
        local s=book(p)
        if not s then return end
        q.ui=false q.pushed=os.clock()
        badge(p)
        local t=table.clone(s) for k,x in pairs(t) do if type(x)=="table" then t[k]=table.clone(x) end end
        t.arrival=s.welcome=="pending" and not s.seen.arrival and not s.seen.quick or nil -- somebody new, who has not seen the arrival yet
        t.fade=nil t.seen=nil t.since=q.since and os.clock()-q.since or nil
        net:FireClient(p,"state",t)
    end
    local ops={}
    task.spawn(function()
        while true do
            task.wait(.5)
            for p,q in pairs(S) do
                if not p.Parent then S[p]=nil
                elseif q.hello and not q.ready then -- his device was quicker than his save
                    local s=book(p) if s then pcall(ops.hello,p,s,q) end
                elseif q.ready then
                    local now=os.clock()
                    local ok,err=pcall(tick,p,q,now)
                    if not ok and not q.warned then q.warned=true warn("[NYD] career tick: "..tostring(err)) end
                    if q.ui and now-(q.pushed or 0)>.45 then pcall(push,p,q) end
                end
            end
        end
    end)
    -- ---------- what a player may ask for (every number is checked against what the server saw itself)
    function ops.hello(p,s,q)
        if q.ready then q.ui=true return end
        q.ready=true
        newDay(p,s)
        local _,_,step=current(s)
        if step and #s.log==0 and s.step==1 and not s.run then begin(p,s) else q.since=nil q.dents=dents(p) q.ui=true end
        badge(p)
    end
    function ops.phone(_,_,q) q.opened=true end
    function ops.arrival(p,s) -- he has seen the scene or skipped it: it never starts by itself again
        if s.seen.arrival or s.welcome~="pending" then return end
        s.seen.arrival=1 hold(p)
        task.delay(24,function() local b=p.Parent and S[p] and book(p) if b then react(p,b,"vince") hold(p) end end)
    end
    function ops.patrolDuty(p,_,_,on) patrol.duty(p,on) end
    function ops.patrolList(p) patrol.list(p) end
    function ops.patrolSelect(p,_,_,id) patrol.select(p,id) end
    function ops.patrolReport(p,_,_,id) patrol.report(p,id) end
    -- Explicit shutter/check-in. CaptureService is LOCAL; neither a picture nor a claimed
    -- gallery save is accepted by the server. Rewards attest the verified scene visit only.
    local function frameSubject(p)
        local pr=c.profile[p] local root,h=c.rootOf(p)
        if not pr or pr.readOnly or p:GetAttribute("WalletTemporary") or not root or not h or h.Health<=0
            or (p:GetAttribute("Wanted") or 0)>0 or inside(p) or (p:GetAttribute("ShopVisit") or 0)~=0 then return end
        if p:GetAttribute("OnFoot")==true then
            if h.SeatPart then return end
            return root.Position,true,nil,root
        end
        local id=p:GetAttribute("NYDOwnDriving") local m=cars[id]
        if not m or p:GetAttribute("NoCar")~=false or (p:GetAttribute("CarHealth") or 100)<=0
            or not ((m.price or 0)==0 or pr.owned and pr.owned[id]==true) then return end
        return c.carAt[p],false,id,root
    end
    local function frameNonce(n) return type(n)=="number" and n==n and n>=1 and n<=1e9 and n%1==0 end
    function ops.frameOpen(p,s,q,nonce)
        if not frameNonce(nonce) or not q.ready then return end
        q.frameSession=nil
        local t=os.clock()
        if t-(q.frameAt or -99)<.6 then return end q.frameAt=t
        local at,foot,id,root=frameSubject(p)
        local i=Career.frameAt(R,at,foot)
        if not i then return end -- ordinary photo mode is always free and unchanged
        -- Fresh stationary position before the photo screen stops the normal car relay.
        local stopped=q.at and q.t and t-q.t<1.6 and q.foot==foot and (q.pace or 999)<12 and (q.at-at).Magnitude<8
        if foot then stopped=stopped and root.AssemblyLinearVelocity.Magnitude<8
        else stopped=stopped and c.carStamp and c.carStamp[p] and t-c.carStamp[p]<1.7 end
        if not stopped then net:FireClient(p,"frameOffer",nonce,nil,nil,"ОСТАНОВИТЕСЬ И СНОВА ОТКРОЙТЕ ФОТОРЕЖИМ") return end
        newDay(p,s)
        local f=s.frames local site=Career.frames[i]
        local reward=not f.today[site.id] and Career.frameCount(f.today)<Career.FRAME_MAX and Career.FRAME_CASH or 0
        frameSequence=frameSequence%1e9+1
        q.frameSession={nonce=nonce,token=frameSequence,index=i,at=at,foot=foot,car=id,character=p.Character}
        net:FireClient(p,"frameOffer",nonce,frameSequence,i,reward)
    end
    function ops.frameClose(_,_,q,nonce)
        if q.frameSession and q.frameSession.nonce==nonce then q.frameSession=nil end
    end
    function ops.frameShutter(p,s,q,nonce,token)
        local f=q.frameSession
        if not f or f.nonce~=nonce or f.token~=token then return end
        q.frameSession=nil -- one settlement per explicit session, even with repeated remote calls
        local at,foot,id,root=frameSubject(p)
        if not at or p.Character~=f.character or foot~=f.foot or id~=f.car or (at-f.at).Magnitude>9
            or Career.frameAt(R,at,foot)~=f.index or foot and root.AssemblyLinearVelocity.Magnitude>=8 then return end
        -- carAt may intentionally be stale while PhotoFrame keeps the subject frozen. The
        -- snapshot was fresh when opened; the accepted pose/context must still match now.
        newDay(p,s)
        local j=s.frames local site=Career.frames[f.index]
        local first=not j.seen[site.id] j.seen[site.id]=1
        local paid=0
        if not j.today[site.id] and Career.frameCount(j.today)<Career.FRAME_MAX then
            j.today[site.id]=1
            if Economy.add(p,Career.FRAME_CASH,"frame")~=false then paid=Career.FRAME_CASH else j.today[site.id]=nil end
        end
        if first or paid>0 then hold(p) end
        net:FireClient(p,"frameDone",nonce,f.index,paid,first)
    end
    function ops.chain(p,s,q,pts,near_)
        if type(pts)~="number" or pts~=pts or type(near_)~="number" or near_~=near_ or p:GetAttribute("OnFoot") or p:GetAttribute("NoCar") then return end
        local now=os.clock()
        if now-(q.chainAt or -99)<2.4 then return end
        q.chainAt=now
        local d=q.odo-(q.chainOdo or 0) q.chainOdo=q.odo
        if d<40 then return end
        pts=math.floor(math.clamp(pts,0,math.min(20000,500+d*8)))
        near_=math.floor(math.clamp(near_,0,d/25))
        if pts<100 then return end
        if now-(q.window or -99)>60 then q.window=now q.sum=0 end
        local xp=math.min(math.floor(pts/100),50,150-q.sum)
        if pts>(s.stats.chain or 0) then s.stats.chain=pts end
        if xp>0 then q.sum+=xp give(p,s,xp,"chain") end
        if near_>0 then task_(p,s,"near",near_) end
        task_(p,s,"chain",pts,nil,nil,nil,true)
        if pts>=5000 then react(p,s,"chain") end
    end
    function ops.goal(p,s,_,id)
        if id==false then s.goal=nil hold(p) return end
        local pr=c.profile[p]
        if type(id)~="string" or #id>24 or not ((cars[id] and not cars[id].auctionOnly) or flats[id]) or (PRICES[id] or 0)<=0 or pr.owned[id] then return end
        s.goal=id hold(p)
    end
    function ops.title(p,s,_,id)
        if type(id)=="number" and id==id then
            local n=level(p)
            for _,t in ipairs(Career.titles) do if t[1]==id and id<=n then s.title=tostring(id) end end
        elseif type(id)=="string" and s.titles[id] and Career.titleName(id) then s.title=id
        elseif id==false then s.title=nil end
        badge(p) hold(p)
    end
    function ops.news(p,s) if s.news<Career.NEWS then s.news=Career.NEWS hold(p) end end
    function ops.welcome(p,s,q,mode)
        local pr=c.profile[p]
        if not pr or pr.readOnly or p:GetAttribute("WalletTemporary") or s.welcome~="pending" or s.run or (mode~="free" and mode~="story") then return end
        s.welcome=mode s.skip=mode=="free" or nil q.since=nil
        -- Choosing free play earns nothing. The optional existing story starts normally,
        -- including its ordinary phone action only if the player actually opened it.
        if mode=="story" then begin(p,s) else hold(p) end
        if q.ready then push(p,q) end
    end
    function ops.skip(p,s,q,on)
        if s.step>#first.steps or s.run then return end
        if s.welcome and type(on)~="boolean" then return end -- fresh mode must be an explicit, well-formed choice
        if s.welcome=="pending" then return ops.welcome(p,s,q,on==true and "free" or "story") end
        s.skip=on==true or nil
        q.since=nil
        if not s.skip and s.welcome=="free" then
            -- The fresh player who began freely can opt into the original introduction later.
            s.welcome="story" begin(p,s)
        else hold(p) end
    end
    function ops.take(p,s,q,id)
        local m=type(id)=="string" and Career.byId[id]
        if not m or m==first or s.side[id] or s.run or (s.step<=#first.steps and not s.skip) then return end
        local st=Career.stand(R,Life,m.at)
        if not st or not q.at or inside(p) or not near(q.at,st.Position.X,st.Position.Z,60) then return end
        if s.welcome=="pending" then s.welcome="free" end -- explicitly choosing a city story is free play
        s.run={id=id,step=1,n=0}
        begin(p,s)
    end
    function ops.drop(p,s) if s.run then s.run=nil hold(p) end end
    net.OnServerEvent:Connect(function(p,op,a,b)
        local q=S[p]
        if not q then return end
        local now=os.clock()
        if now-(q.w or -9)>1 then q.w=now q.n=0 end
        q.n+=1
        if q.n>8 or type(op)~="string" or not ops[op] then return end
        local s=book(p)
        if not s then if op=="hello" then q.hello=true end return end
        local ok,err=pcall(ops[op],p,s,q,a,b)
        if not ok then warn("[NYD] career "..op..": "..tostring(err)) end
    end)
    -- the name, the level and the title over the head of whoever walks
    local function dress(p,character)
        pcall(function()
            local head=character:WaitForChild("Head",15)
            if not head or not S[p] then return end
            local old=head:FindFirstChild("NYDTag") if old then old:Destroy() end
            local g=Instance.new("BillboardGui") g.Name="NYDTag" g.Size=UDim2.fromOffset(190,40) g.StudsOffset=V(0,2.3,0) g.MaxDistance=70 g.LightInfluence=0
            local function line(y,h,text,size,color)
                local t=Instance.new("TextLabel") t.BackgroundTransparency=1 t.Position=UDim2.fromOffset(0,y) t.Size=UDim2.new(1,0,0,h) t.Font=Enum.Font.GothamBold t.TextSize=size t.TextColor3=color
                t.TextStrokeTransparency=.45 t.TextTruncate=Enum.TextTruncate.AtEnd t.Text=text t.Parent=g
                return t
            end
            line(0,20,p.DisplayName,16,Color3.fromRGB(245,250,252))
            S[p].tag=line(20,16,"",12,Color3.fromRGB(255,190,104))
            pcall(function() g.PlayerToHideFrom=p end)
            g.Parent=head
            badge(p)
        end)
    end
    function K.join(p)
        if S[p] then return end
        S[p]={odo=0}
        p.CharacterAdded:Connect(function(ch) dress(p,ch) end)
        if p.Character then task.spawn(dress,p,p.Character) end
    end
    function K.leave(p) patrol.leave(p) S[p]=nil end
    function K.odo(p) return S[p] and S[p].odo or 0 end
    K.data=Career
    -- for the tests only: nothing on a player's device can reach these
    function K.give(p,xp) give(p,book(p),xp,"test") end
    function K.pulse(p) tick(p,S[p],os.clock()) end
    function K.poke(p,show) if show then push(p,S[p]) return end for _,t in ipairs(Career.tasks(book(p).day)) do task_(p,book(p),t.kind,t.need,t.id,1,999) end end
    return K
end
return Career
