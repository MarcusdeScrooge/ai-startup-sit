import re,json,sys
S='/home/claude/ai-startup-sit/src_r55/'; rd=lambda n:open(S+n,encoding='utf8').read()
L=[]; seen={}
def add(who,text,fx=None,read=None):
    k=(who,text)
    if text in seen: assert seen[text]==who,(text,who,seen[text]); return
    seen[text]=who; L.append(dict(who=who,text=text,fx=fx,read=read or text))
st=rd('Story.lua'); a=st.index('Story.shots={'); b=st.index('-- Where the car is',a)
for t in re.findall(r'\{[\d.]+,"([^"]+)"\}',st[a:b]): add('vince',t)
n=rd('Night.lua')
i=n.index('function K.baseShots'); 
for m in re.finditer(r'who="([^"]+)".*?say=\{(.*?)\}\}\}?',n):
    for t in re.findall(r'\{[\d.]+,"([^"]+)"',m[2]+'}'): add({'ВИНС':'vince','БИГ':'big'}[m[1]],t)
for w,t in re.findall(r'K\.talk\("([^"]+)","([^"]+)"',n): add({'ВИНС':'vince','БИГ':'big','ВОСС':'voss'}[w],t,'radio' if w=='ВИНС' else None)
h=rd('Heist.lua'); a=h.index('function FILM.brief'); b=h.index('K.FILM=FILM',a)
for m in re.finditer(r'say=\{(.*?)\}\}',h[a:b]):
    for t in re.findall(r'\{[\d.]+,"([^"]+)"',m[1]+'}'): add('mask' if t.startswith('ВСЕМ') else 'shadow',t,'radio' if t.startswith('Маски') else None)
T=rd('Ten.lua'); ids={10:'tommy',9:'lu',8:'klaxon',7:'gus',6:'blik',5:'reef',4:'neon',3:'holt',2:'cross',1:'king'}
for blk in re.finditer(r'\{no=(\d+),(.*?)last="([^"]+)"\}',T,re.S):
    no=int(blk[1]); d=blk[2]; kind=re.search(r'kind="(\w+)"',d)[1]; say=re.search(r'say=\{"([^"]+)","([^"]+)"\}',d)
    add(ids[no],say[2 if kind=='hit' else 1]); add(ids[no],blk[3]); add('vince',re.search(r'call="([^"]+)"',d)[1],'phone')
add('vince',re.search(r'night and "([^"]+)"',T)[1],'phone')
R={'TIDE BANK':'Тайд банк','SKYLINE':'Скайлайн','ВСЕМ ЛЕЖАТЬ!':'Всем лежать!'}
for q in L:
    for x,y in R.items(): q['read']=q['read'].replace(x,y)
    q['read']=q['read'].replace('«','').replace('»','')
for k,q in enumerate(L): q['id']='%s_%03d'%(q['who'],k)
V={
'vince':['A man in his late fifties, low raspy baritone, a tired but warm voice with dry humour, an old New York garage owner, calm unhurried delivery, close to the microphone.','Знаешь, этот город никогда никого не ждал. Но если держаться своих людей, в нём можно прожить хорошую жизнь.',(75,150)],
'big':['A big strong man of about thirty five, very deep chesty bass voice, confident and lively, street tone, friendly.','Слушай сюда, брат. Мы зашли, мы взяли своё, и мы ушли. Всё остальное меня вообще не волнует.',(70,140)],
'voss':['A wealthy businessman of fifty, sharp cold tenor voice, arrogant, now frightened and angry, speaks fast.','Вы хоть понимаете, в чей дом вы вошли? Завтра об этом пожалеет каждый из вас, каждый!',(100,220)],
'shadow':['A mysterious man of forty, low quiet almost whispering voice, cold, precise and slow, noir film narrator.','Никто не видел моего лица. И вам лучше не спрашивать почему. Просто слушайте и делайте своё дело.',(65,140)],
'mask':['A robber in a mask, a powerful rough male voice shouting an order very loudly, aggressive.','Никому не двигаться! Руки на виду, всем лежать, быстро, быстро!',(100,330)],
'tommy':['A sly man of thirty, slightly nasal quick tenor voice, cheeky street hustler, mocking.','Да ладно тебе, начальник, какие ещё машины? Я просто мимо проходил, честное слово, вот те крест.',(100,220)],
'lu':['A woman of fifty, low smoky contralto voice, ironic, imposing and lazy, a queen of the underworld.','Милый мой, я продавала этот район ещё до того, как ты научился ходить. Не смеши меня.',(130,250)],
'klaxon':['A cocky young man of twenty three, bright loud energetic voice, street racer, laughing at everybody.','Эй, ты вообще водить умеешь? Смотри на мои задние фонари, больше ты ничего не увидишь!',(110,260)],
'gus':['A heavy man of forty five, hoarse gravelly low voice, threatening, slow.','Я знаю каждого полицейского в этом городе по имени. И каждый из них мне должен. Подумай об этом.',(65,150)],
'blik':['An elegant woman of forty, cold crystal clear mezzo voice, refined, condescending, slow.','Настоящий камень всегда холодный. Подделка сразу становится тёплой. С людьми точно так же.',(150,280)],
'reef':['An old sea captain of sixty, very rough deep gravelly voice, blunt and loud.','Сорок лет я хожу по этой воде. И каждый, кто мне мешал, сейчас лежит на дне и молчит.',(65,160)],
'neon':['A woman of twenty seven, cool confident slightly husky voice, calm seductive irony, queen of night races.','Ночью этот город принадлежит тем, кто не нажимает на тормоз. А ты нажимаешь. Я слышала.',(150,290)],
'holt':['A retired general of sixty, strong commanding hard baritone voice, military, short orders.','Построиться! Я тридцать лет командовал людьми, которые не задают вопросов. Вам до них далеко.',(80,190)],
'cross':['An accountant of fifty, dry precise soft emotionless voice, polite and dangerous, slow articulation.','Цифры не умеют врать. Люди умеют, и у этого всегда есть точная цена. Я её обычно знаю.',(85,170)],
'king':['A powerful man of sixty five, extremely deep slow majestic bass voice, calm absolute authority, ruler of the city.','Этот город стоит на моих плечах. Уберите плечи, и посмотрим, сколько простоят ваши дома.',(55,130)]}
json.dump({'voices':{k:{'instruct':v[0],'ref':v[1],'f0':v[2]} for k,v in V.items()},'lines':L},open('/home/claude/nydassets/assets/voice/lines.json','w'),ensure_ascii=False,indent=1)
from collections import Counter
print(len(L),Counter(q['who'] for q in L),sum(len(q['text']) for q in L))
for q in L: print(q['id'],q['fx'] or '-',q['read'])
