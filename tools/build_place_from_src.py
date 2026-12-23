"""Lead only: put lab/src into the place file, verify it, copy to the repository (no commit). usage: python3 build.py"""
import sys,glob,os,re,subprocess,shutil
sys.path.insert(0,'/home/claude/tools'); import rbx
REPO='/home/claude/ai-startup-sit'; B='/home/claude/build'; S='/home/claude/lab/src'
if open(REPO+'/.git/HEAD').read().strip()!='ref: refs/heads/main': sys.exit('repo is not on main')
x=open(REPO+'/ApexImpact.rbxlx',encoding='utf-8').read(); names=[]
skip={'geom_v3','showroom','v3meta'}
for f in sorted(glob.glob(S+'/*.lua')):
    n=os.path.basename(f)[:-4]
    if n in skip: continue
    src=open(f).read(); assert ']]>' not in src,n
    x=rbx.put(x,n,src) if rbx.get(x,n) is not None else rbx.add(x,n,src); names.append(n)
x=x.replace('<bool name="StreamingEnabled">true</bool>','<bool name="StreamingEnabled">false</bool>')
open(B+'/ApexImpact.rbxlx','w',encoding='utf-8').write(x)
cnt=len([1 for m,n,s in rbx.items(x) if s and len(s.group(2))>0]); print(len(names),'scripts injected; scripts in the place',cnt)
