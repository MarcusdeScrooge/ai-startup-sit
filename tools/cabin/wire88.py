"""R88: numbers of the eight old cars (bodies, light bodies of the street, cabins), their steering wheels and CabinData. usage: wire88.py [prefix car,car [car without a cabin,..]]"""
import sys; sys.path[:0]=['/home/claude/view_cabin']
import json,re,bodies
PRE=sys.argv[1] if len(sys.argv)>2 else 'r88'; CAB=tuple(sys.argv[2].split(',')) if len(sys.argv)>2 else bodies.R88; BARE=tuple(sys.argv[3].split(',')) if len(sys.argv)>3 else ()
sys.argv=['wire.py','none']; import wire
G=wire.G; MAN=json.load(open('/home/claude/assets-wt/assets/manifest.json')); num=wire.num
def i_(n): return int((MAN.get('models/%sb_%s.glb'%(PRE,n)) or MAN['models/%s_%s.glb'%(PRE,n)])['assetId']) # a second try (r177b) wins
p=G+'Stock.lua'; s=open(p).read(); row='    -- R88: old cheap cars of the yard UNCLE MO, whole and light bodies\n' if PRE=='r88' else '    -- %s: whole and light bodies\n'%PRE.upper()
for c in CAB+BARE:
    for e in ('_v3','_t3'):
        k=c+e
        if '{"%s",'%k in s: s=re.sub(r'\{"%s",\d+'%k,'{"%s",%d'%(k,i_(k)),s)
        else: row+=('    ' if e=='_v3' else '')+'{"%s",%d},'%(k,i_(k))+('\n' if e=='_t3' else '')
if row.count('\n')>1: s=s.replace('    -- baton and chain saw (tools/gunprep.py)',row+'    -- baton and chain saw (tools/gunprep.py)',1)
cab=''
for c in CAB:
    k='cab_'+c
    if '{"%s",'%k in s: s=re.sub(r'\{"%s",\d+'%k,'{"%s",%d'%(k,i_(k)),s)
    else: cab+='{"%s",%d},'%(k,i_(k))
if cab: s=s.replace('{"cab_zhiga",',cab+'\n    {"cab_zhiga",',1)
open(p,'w').write(s)
S=json.load(open('/home/claude/out_body/seats.json')); p=G+'Bodies.lua'; s=open(p).read(); n=0
for c in CAB:
    q=S[c+'_v3']; st='steer={c={%s},n={%s},r=%s}'%(','.join(num(float(x)) for x in q['c']),','.join(num(float(x)) for x in q['n']),num(float(q['r'])))
    for e in ('_v3','_t3'):
        l=re.search(r'^ ?%s=\{.*\},?$'%(c+e),s,re.M)[0]; l2=re.sub(r',steer=\{c=\{[^}]*\},n=\{[^}]*\},r=[\d.]+\}','',l).rstrip(','); s=s.replace(l,l2[:-1]+','+st+'},'); n+=1
open(p,'w').write(s)
p=G+'CabinData.lua'; L=open(p).read().split('\n')
L=[l for l in L if not re.match(r'^ (%s)=\{eye'%'|'.join(CAB),l)]; at=[i for i,l in enumerate(L) if re.match(r'^ \w+=\{eye',l)][-1]+1
def entry(c):
    m=json.load(open('/home/claude/out_cabin/cab_%s.json'%c)); m.pop('tris',None); m['kit']='cab_'+c
    for a in m['arms']: a.pop('len',None)
    m['faces'].pop('mirror',None); return wire.lua(m)
L[at:at]=[' %s=%s,'%(c,entry(c)) for c in CAB]; open(p,'w').write('\n'.join(L)); print('wheels',n,'cabins',len(CAB))
