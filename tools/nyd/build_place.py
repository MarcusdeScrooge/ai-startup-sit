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
def variants(x):
    x=re.sub(r'\n?<Item class="MaterialService".*?<!--nyd-materials--></Item>','',x,flags=re.S); W='101301020284410'
    rows=[('NYDCarPaint',272,'128020600085051','132543563656133','108296575424769',None,9),('NYDChrome',1088,'128020600085051','107173142512235','108399650201479',None,4),('NYDRim',1088,W,'138400475564825','111640676580498',None,3),
          ('NYDRubber',256,W,'103262397903255','107423412335670','108826833970268',1.5),('NYDTrim',256,W,'103262397903255','127134730127991',None,3),
          ('NYDForged',272,'78788706059130','132543563656133','108296575424769',None,2.3),('NYDTwill',272,'86080358433627','132543563656133','108296575424769',None,1.15),
          ('NYDWetAsphalt',1376,'100415570896626',None,'77744021674985','115040780840020',12)]
    o='\n<Item class="MaterialService" referent="NYDMATSERVICE"><Properties><string name="Name">MaterialService</string></Properties>'
    for n,base,c,m,r,nm,t in rows:
        o+=f'<Item class="MaterialVariant" referent="NYDMAT{n}"><Properties><string name="Name">{n}</string><token name="BaseMaterial">{base}</token>'+''.join(f'<Content name="{k}"><url>rbxassetid://{v}</url></Content>' for k,v in (('ColorMap',c),('MetalnessMap',m),('NormalMap',nm),('RoughnessMap',r)) if v)+f'<float name="StudsPerTile">{t}</float></Properties></Item>'
    k=x.rindex('</roblox>'); return x[:k]+o+'<!--nyd-materials--></Item>\n'+x[k:]
x=variants(x)
open(B+'/ApexImpact.rbxlx','w',encoding='utf-8').write(x)
cnt=len([1 for m,n,s in rbx.items(x) if s and len(s.group(2))>0]); print(len(names),'scripts injected; scripts in the place',cnt)
