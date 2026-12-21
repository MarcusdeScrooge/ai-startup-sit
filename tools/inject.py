import sys
if open('/home/claude/ai-startup-sit/.git/HEAD').read().strip()!='ref: refs/heads/main': sys.exit('inject: repo is not on main, refusing to build from another branch')
import sys; sys.path.insert(0,'/home/claude/tools'); import rbx
x=open('/home/claude/ai-startup-sit/ApexImpact.rbxlx',encoding='utf-8').read()
for n in sys.argv[1:]:
    src=open(f'/home/claude/r41/{n}.lua').read(); assert ']]>' not in src,n
    x=rbx.put(x,n,src)
open('/home/claude/build/ApexImpact.rbxlx','w',encoding='utf-8').write(x)
print('injected',len(sys.argv)-1)
