import sys
if open('/home/claude/ai-startup-sit/.git/HEAD').read().strip()!='ref: refs/heads/main': sys.exit('inject: repo is not on main, refusing to build from another branch')
import sys; sys.path.insert(0,'/home/claude/tools'); import rbx
x=open('/home/claude/ai-startup-sit/ApexImpact.rbxlx',encoding='utf-8').read()
for n in sys.argv[1:]:
    src=open(f'/home/claude/r41/{n}.lua').read(); assert ']]>' not in src,n
    x=rbx.put(x,n,src) if rbx.get(x,n) is not None else rbx.add(x,n,src)
# R52: the city is drawn on the client, the server only holds the ground, walls, doors and rooms: without streaming
# they are all there when a player steps out of the car (streaming followed the parked avatar, not the car)
x=x.replace('<bool name="StreamingEnabled">true</bool>','<bool name="StreamingEnabled">false</bool>')
open('/home/claude/build/ApexImpact.rbxlx','w',encoding='utf-8').write(x)
print('injected',len(sys.argv)-1)
