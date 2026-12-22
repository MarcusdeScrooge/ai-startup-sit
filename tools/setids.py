"""setids.py kit=assetfile ... : reads UPLOADED ids from the last upload run and writes them to Server.lua, manifest.json and Geometry (G.V3)."""
import json,re,subprocess,sys
R='MarcusdeScrooge/ai-startup-sit'
i=subprocess.run(['gh','run','list','--repo',R,'--workflow','upload-assets.yml','--limit','1','--json','databaseId','-q','.[0].databaseId'],capture_output=True,text=True).stdout.strip()
log=subprocess.run(['gh','run','view',i,'--repo',R,'--log'],capture_output=True,text=True).stdout
M={}
for m in re.finditer(r'UPLOADED (\{.*?\})',log):
    d=json.loads(m.group(1)); M[d['file'].split('/')[-1][:-4]]=(d['file'],d['assetId'])
p='/home/claude/r41/Server.lua'; s=open(p).read(); mp='/home/claude/wt/assets/manifest.json'; j=json.load(open(mp))
for a in sys.argv[1:]:
    kit,f=a.split('='); file,aid=M[f]; j[file]={'assetId':aid,'type':'Model'}
    s,c=re.subn(r'(\{"%s",)\d+'%kit,r'\g<1>'+aid,s)
    if not c:
        k=s.index('    -- real weapon meshes (tools/gunprep.py)'); s=s[:k]+'    {"%s",%s},\n'%(kit,aid)+s[k:]
    print(kit,aid,'replaced' if c else 'added')
open(p,'w').write(s); json.dump(j,open(mp,'w'),indent=1)
p='/home/claude/r41/Geometry.lua'; s=open(p).read(); m=open('/home/claude/r41/v3meta.lua').read().rstrip('\n')
i=s.index("G.V3={"); k=s.index("\n}\n",i)+2; s=s[:i]+m+s[k:]; open(p,'w').write(s)
