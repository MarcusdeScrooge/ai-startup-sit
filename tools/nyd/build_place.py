"""Puts src_r55/*.lua into ApexImpact.rbxlx (no commit, no publishing). usage: python3 tools/nyd/build_place.py, then tools/nyd/check.sh"""
import sys,glob,os,re,subprocess,shutil
H=os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0,H); import rbx
REPO=os.path.dirname(os.path.dirname(H)); B=REPO; S=REPO+'/src_r55'
x=open(REPO+'/ApexImpact.rbxlx',encoding='utf-8').read(); names=[]
skip={'geom_v3','showroom','v3meta'}
for f in sorted(glob.glob(S+'/*.lua')):
    n=os.path.basename(f)[:-4]
    if n in skip: continue
    src=open(f).read(); assert ']]>' not in src,n
    x=rbx.put(x,n,src) if rbx.get(x,n) is not None else rbx.add(x,n,src); names.append(n)
x=x.replace('<bool name="StreamingEnabled">true</bool>','<bool name="StreamingEnabled">false</bool>')
# R57: the game's own materials (maps of a MaterialVariant cannot be written while the game runs)
def terrain(x): # R124: blades of grass on the hills: the switch exists only in the place file
    i=x.index('class="Workspace"'); j=x.index('</Properties>',i)+len('</Properties>'); x=re.sub(r'\s*<Item class="Terrain"[^>]*>.*?</Item>','',x,flags=re.S) if 'class="Terrain"' in x else x
    i=x.index('class="Workspace"'); j=x.index('</Properties>',i)+len('</Properties>')
    return x[:j]+'\n<Item class="Terrain" referent="NYDTERRAIN"><Properties><string name="Name">Terrain</string><bool name="Anchored">true</bool><bool name="Decoration">true</bool><float name="GrassLength">0.42</float></Properties></Item>'+x[j:]
def variants(x):
    x=re.sub(r'\n?<Item class="MaterialService".*?<!--nyd-materials--></Item>','',x,flags=re.S); W='101301020284410'
    rows=[('NYDCarPaint',272,'128020600085051','132543563656133','108296575424769',None,9),('NYDChrome',1088,'128020600085051','107173142512235','108399650201479',None,4),('NYDRim',1088,W,'138400475564825','111640676580498',None,3),
          ('NYDRubber',256,W,'103262397903255','107423412335670','108826833970268',1.5),('NYDTrim',256,W,'103262397903255','127134730127991',None,3),
          ('NYDForged',272,'78788706059130','132543563656133','108296575424769',None,2.3),('NYDTwill',272,'86080358433627','132543563656133','108296575424769',None,1.15),
          ('NYDWetAsphalt',1376,'100415570896626',None,'77744021674985','115040780840020',12)]
    # R118: the surfaces of the whole city, computed by tools/mat/mat.py; each one stands for the engine's own material of that kind
    city=[
          ('NYDAsphalt',1376,'74960253046209','109599159012749','128239477435210',14,1,'AsphaltName'),
          ('NYDSlabs',836,'123424131046575','106160093704568','129143888996601',11.4,0,'PavementName'),
          ('NYDConcrete',816,'90047612522147','120759534110510','132690188223297',13,1,'ConcreteName'),
          ('NYDBrick',848,'115122874627800','74399487039737','72450308217301',6.5,0,'BrickName'),
          ('NYDAshlar',820,'111282058232353','131271254870472','112595318514716',11,0,'LimestoneName'),
          ('NYDGranite',832,'81266670149508','82205943457113','70529278948981',7,1,'GraniteName'),
          ('NYDSetts',880,'78773515031203','112832921220324','90110847410045',7.5,0,'CobblestoneName'),
          ('NYDPlaster',2310,'113702173686865','80660247854313','79968897223564',10,1,'PlasterName'),
          ('NYDPlanks',528,'108447021231194','117802439283747','90999021256928',6,0,'WoodPlanksName'),
          ('NYDWood',512,'134320784998491','122494297854879','86977906788146',5,0,'WoodName'),
          # R124: grass stays the engine's own: on terrain ours came out as a smooth shining skin
          ('NYDSlate',800,'129848336042497','98844239079607','74250666955323',13,0,'SlateName'),
          ('NYDTiles',2306,'118588005912677','103502011460255','139402144934153',4.8,0,'CeramicTilesName')]
    o='\n<Item class="MaterialService" referent="NYDMATSERVICE"><Properties><string name="Name">MaterialService</string>'+''.join(f'<string name="{q[7]}">{q[0]}</string>' for q in city)+'</Properties>'
    for n,base,c,nm,r,t,organic,_ in city:
        o+=f'<Item class="MaterialVariant" referent="NYDMAT{n}"><Properties><string name="Name">{n}</string><token name="BaseMaterial">{base}</token><token name="MaterialPattern">{organic}</token>'+''.join(f'<Content name="{k}"><url>rbxassetid://{v}</url></Content>' for k,v in (('ColorMap',c),('NormalMap',nm),('RoughnessMap',r)))+f'<float name="StudsPerTile">{t}</float></Properties></Item>'
    for n,base,c,m,r,nm,t in rows:
        o+=f'<Item class="MaterialVariant" referent="NYDMAT{n}"><Properties><string name="Name">{n}</string><token name="BaseMaterial">{base}</token>'+''.join(f'<Content name="{k}"><url>rbxassetid://{v}</url></Content>' for k,v in (('ColorMap',c),('MetalnessMap',m),('NormalMap',nm),('RoughnessMap',r)) if v)+f'<float name="StudsPerTile">{t}</float></Properties></Item>'
    k=x.rindex('</roblox>'); return x[:k]+o+'<!--nyd-materials--></Item>\n'+x[k:]
x=variants(x)
x=terrain(x)
open(B+'/ApexImpact.rbxlx','w',encoding='utf-8').write(x)
cnt=len([1 for m,n,s in rbx.items(x) if s and len(s.group(2))>0]); print(len(names),'scripts injected; scripts in the place',cnt)
