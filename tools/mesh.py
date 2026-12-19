import json,re,sys
def load(prefix,level,src='/home/claude/src'):
    parts=[]
    for k in range(3):
        s=open(f'{src}/{prefix}{level}{k}.lua').read()
        s=s.strip()[len('return'):].strip()
        s=s.replace('{','[').replace('}',']')
        s=re.sub(r',\s*\]',']',s)
        for raw in json.loads(s):
            parts.append(raw)
    return parts
if __name__=='__main__':
    for p in ['Cage','Orbit','Lynx','Nord']:
        for lv in (0,1):
            ps=load(p,lv)
            tris=sum(len(r[3])//3 for r in ps); verts=sum(len(r[2])//3 for r in ps)
            mats=sorted(set(r[1] for r in ps))
            print(p,lv,'parts',len(ps),'verts',verts,'tris',tris,mats)
