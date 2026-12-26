import re,json,subprocess,os
R='/home/claude/ai-startup-sit';A='/home/claude/assets-wt'
s=open(R+'/src_r55/Server.lua').read()
b=s[s.index('local CAR_ASSETS={'):s.index('if VXR_ASSET_ID>0')]
use=dict((int(i),n) for n,i in re.findall(r'\{"(\w+)",(\d+)',b)); use[71720379915026]='r64_vxr_v3'
sh=lambda *a:subprocess.run(a,cwd=A,capture_output=True)
m=json.loads(sh('git','show','FETCH_HEAD:assets/manifest.json').stdout)
got={}
for f,e in m.items():
    i=e.get('assetId') if isinstance(e,dict) else None
    try:i=int(i)
    except:continue
    if i in use: got[use[i]]=f
print('missing',[n for i,n in use.items() if n not in got])
for n,f in got.items():
    p='assets/upload/'+f
    c=sh('git','log','FETCH_HEAD','--diff-filter=AM','--pretty=%H','-1','--',p).stdout.decode().strip()
    d=sh('git','show',c+':'+p).stdout if c else b''
    if len(d)<1000: print('no file',n,f);continue
    open('/tmp/see/cars/%s.glb'%n,'wb').write(d)
print(len(got))
