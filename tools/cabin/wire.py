"""R82: writes what the cabins and the light interiors need into the game: numbers of the uploaded models, steering wheels, CabinData.
usage: wire.py [numbers|data|wheels ...]  (all without arguments); run after the uploads are in assets/manifest.json"""
import sys; sys.path[:0]=['/home/claude/view_cabin']
import json,re,os,bodies,street
from styles import STYLE
G='/home/claude/ai-startup-sit/src_r55/'; MAN=json.load(open('/home/claude/assets-wt/assets/manifest.json')); W=sys.argv[1:] or ['numbers','data','wheels']
FIVE=('hai','kaban','maywald','sonder','suprema'); OWN=[c for c in bodies.OLD if c not in FIVE]; STREET=[c for c in bodies.STREET if c!='gclass']
def num(x): return ('%.4f'%x).rstrip('0').rstrip('.') if isinstance(x,float) else str(x)
def lua(x):
    if x is None: return 'nil'
    if isinstance(x,bool): return 'true' if x else 'false'
    if isinstance(x,(int,float)): return num(x) if num(x)!='-0' else '0'
    if isinstance(x,str): return '"%s"'%x
    if isinstance(x,list): return '{'+','.join(lua(v) for v in x)+'}'
    return '{'+','.join('%s=%s'%(k,lua(v)) for k,v in x.items() if v is not None)+'}'
def id_of(name): r=MAN.get('models/'+name+'.glb'); return int(r['assetId']) if r else None
W=[] if __name__!='__main__' else W
if 'numbers' in W:
    p=G+'Server.lua'; s=open(p).read(); miss=[]
    for c,f in bodies.BODY.items():
        k=os.path.basename(f)[:-4]; i=id_of('r82_'+k)
        if not i: miss.append(k); continue
        n=len(re.findall(r'\{"%s",\d+'%k,s)); assert n==1,(k,n)
        s=re.sub(r'\{"(taxi_t3|police_t3)",(\d+),\d+\}'.replace('taxi_t3|police_t3',k),lambda m:'{"%s",%d,%s}'%(k,i,m[2] if int(m[2])!=i else m[2]),s) if k in('taxi_t3','police_t3') and str(i) not in s else re.sub(r'\{"%s",\d+'%k,'{"%s",%d'%(k,i),s)
    cab=re.search(r'local CABIN_ASSETS=\{.*?(?:\}\}|\},?\n\})\n',s,re.S); old=dict(re.findall(r'\{"(\w+)",(\d+)\}',cab[0]))
    new=dict(old)
    for c in OWN+STREET:
        i=id_of('r82_cab_'+c)
        if i: new['cab_'+c]=str(i)
        else: miss.append('cab_'+c)
    first=['cab_'+c for c in FIVE+tuple(OWN)]; order=[k for k in first if k in new]+[k for k in new if k not in first]
    rows=[]; line='    '
    for k in order:
        e='{"%s",%s},'%(k,new[k])
        if len(line)+len(e)>230: rows.append(line); line='    '
        line+=e
    q=G+'Geometry.lua'; g=open(q).read()
    for k in ('police_t3','taxi_t3'): # their glass and lamps are trusted by number
        i=id_of('r82_'+k); m=re.search(r'^%s=\{((?:\[\d+\]=true,?)+)\}'%k,g,re.M); assert m,k
        if i and str(i) not in m[1]: g=g.replace(m[0],'%s={%s,[%d]=true}'%(k,m[1].rstrip(','),i))
    open(q,'w').write(g)
    rows.append(line); s=s.replace(cab[0],'local CABIN_ASSETS={\n'+'\n'.join(rows)+'\n}\n'); open(p,'w').write(s); print('numbers written, missing:',miss)
if 'wheels' in W:
    p=G+'Geometry.lua'; s=open(p).read(); S=json.load(open('/home/claude/out_body/seats.json')); n=0
    for k,q in S.items():
        m=re.search(r'^ ?%s=\{.*\},?$'%k,s,re.M); assert m,k; l=m[0]; st='steer={c={%s},n={%s},r=%s}'%(','.join(num(float(x)) for x in q['c']),','.join(num(float(x)) for x in q['n']),num(float(q['r'])))
        if 'steer={' in l: l2=re.sub(r'steer=\{c=\{[^}]*\},n=\{[^}]*\},r=[\d.]+\}',st,l)
        else: e=l.rstrip(','); assert e.endswith('}'); l2=e[:-1]+','+st+'}'+(',' if l.endswith(',') else '')
        l2=re.sub(r',sourceCabinMaps=\{[^}]*\}','',l2); l2=re.sub(r',sourceEye=\{[^}]*\}','',l2); l2=re.sub(r',driverSeat=\{[^}]*\}','',l2)
        s=s.replace(l,l2); n+=l!=l2
    open(p,'w').write(s); print('wheels',n)
if 'data' in W:
    p=G+'CabinData.lua'; L=open(p).read().split('\n'); o=[]; cars=[]
    def entry(c):
        m=json.load(open('/home/claude/out_cabin/cab_%s.json'%c)); m.pop('tris',None); m['kit']='cab_'+c
        for a in m['arms']: a.pop('len',None)
        m['faces'].pop('mirror',None); return lua(m)
    for l in L:
        k=re.match(r'^ (\w+)=\{eye',l)
        if k and k[1] in OWN: o.append(' %s=%s,'%(k[1],entry(k[1])))
        elif l.startswith(' -- cars from the street'): o.append(' -- R82: every car from the street has a cabin of its own (tools/cabin/street.py), by the name of its body')
        elif re.match(r'^ (street|cars)=',l) or re.match(r'^  \w+=\{eye',l) or l==' },':
            if l==' },' or cars: continue
            cars=['  %s=%s,'%(c,entry(c)) for c in STREET]; o+=[' cars={']+cars+[' },']
        else: o.append(l)
    open(p,'w').write('\n'.join(o)); print('data',len(o),'lines',os.path.getsize(p))
