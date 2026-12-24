"""Extract and inject Luau sources in ApexImpact.rbxlx without touching anything else."""
import re,html,sys,os
PAT=re.compile(r'(<Item class="(?:ModuleScript|Script|LocalScript)" referent="[^"]*">\s*<Properties>)(.*?)(</Properties>)',re.S)
def items(x):
    for m in PAT.finditer(x):
        props=m.group(2)
        name=re.search(r'<string name="Name">([^<]*)</string>',props).group(1)
        s=re.search(r'(<ProtectedString name="Source">)(.*?)(</ProtectedString>)',props,re.S)
        yield m,name,s
def get(x,name):
    for m,n,s in items(x):
        if n==name:
            v=s.group(2)
            return v[9:-3] if v.startswith('<![CDATA[') else html.unescape(v)
def put(x,name,src):
    for m,n,s in items(x):
        if n==name:
            v=s.group(2)
            if v.startswith('<![CDATA['):
                assert ']]>' not in src
                new='<![CDATA['+src+']]>'
            else:
                new=html.escape(src,quote=False)
            a=m.start(2)+s.start(2); b=m.start(2)+s.end(2)
            return x[:a]+new+x[b:]
    raise KeyError(name)
def add(x,name,src,sibling='Motors'):
    """a new ModuleScript next to an existing one"""
    assert ']]>' not in src
    for m,n,s in items(x):
        if n==sibling:
            item='<Item class="ModuleScript" referent="NYD_%s">\n        <Properties>\n          <string name="Name">%s</string>\n          <ProtectedString name="Source"><![CDATA[%s]]></ProtectedString>\n        </Properties>\n      </Item>\n      '%(name,name,src)
            return x[:m.start()]+item+x[m.start():]
    raise KeyError(sibling)
if __name__=='__main__':
    cmd,f=sys.argv[1],sys.argv[2]
    x=open(f,encoding='utf-8').read()
    if cmd=='check':
        y=x
        for m,n,s in list(items(x)): y=put(y,n,get(y,n))
        print('roundtrip identical:',y==x)
