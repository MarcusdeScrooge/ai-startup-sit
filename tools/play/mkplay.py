import sys
D='/home/claude/play/'; R='/home/claude/r41/'
import re as re0
rd=lambda p:re0.sub(r'(?m)^[ \t]*--(?!\[).*$','',re0.sub(r'(?m)^[ \t]+','',open(p).read()))  # the engine takes scripts up to 1 MB
MODS=['Motors','Region','Dynamics','Geometry','Coachwork','CoachMesh','Peds','Venues','Midtown','Shell','Wreck','Scenery','Traffic','Mix','Display','Cops','Teller','Life','Hustle','Shine','Villa','Estate','Radio']
def modules():
    o='local MODS={}\n'
    for m in MODS:
        import os
        if not os.path.exists(R+m+'.lua'): continue
        o+=f'MODS.{m}=function(game,script,require) return (function()\n{bridge(rd(R+m+".lua")).replace("workspace.CurrentCamera","_G.NYDCAM()") if m in ("Cops","Teller","Peds","Hustle","Estate","Radio","Villa") else rd(R+m+".lua").replace("workspace.CurrentCamera","_G.NYDCAM()") if m in ("Life","Shine") else rd(R+m+".lua")}\nend)() end\n'
    o+='''local function requirer(g)
  local cache={}
  local function req(m)
    local n=m.Name
    if not MODS[n] then return require(m) end
    if cache[n]==nil then cache[n]=MODS[n](g,m,req) end
    return cache[n]
  end
  return req
end
'''
    return o
import re
def bridge(t):
    t=re.sub(r'([\w\.]+)\.OnServerEvent:Connect\(',r'SRV(\1):Connect(',t)
    t=re.sub(r'([\w\.]+)\.OnServerInvoke=',r'invokes[\1.Name]=',t)
    t=re.sub(r'([\w\.]+):FireClient\(',r'FIRE(\1,',t)
    t=re.sub(r'([\w\.]+):FireAllClients\(',r'FIREALL(\1,',t)
    return re.sub(r'([\w\.\[\]]+)\.Triggered:Connect\(',r'TRIG(\1):Connect(',t)
srv=bridge(rd(R+'Server.lua')); mid=bridge(rd(R+'MidtownService.lua')); cli=rd(R+'Client.lua').replace('workspace.CurrentCamera','CAM()'); test=rd(D+'test.luau')
TB='function(e) return debug.traceback(tostring(e),2) end'
def scope(game,script,body,ok,err):
    # game/script are plain upvalues, so the script keeps all of its own 200 local registers
    return f'local {ok},{err}\ndo local game,script,require={game},{script},requirer({game})\n{ok},{err}=xpcall(function()\n{body}\nend,{TB}) end\n'
part=sys.argv[2] if len(sys.argv)>2 else ''
out='local PART='+('{'+','.join(x+'=true' for x in part.split(','))+'}' if part else 'nil')+'\n'+rd(D+'prelude.luau')+rd(D+'player.luau')+modules()+'phase="server"\n'
out+=scope('ServerGame','REAL:GetService("ServerScriptService").Apex.Server',srv+'\nHOOK({giveWeapon=giveWeapon,profile=profile,WEAPONS=WEAPONS})','serverOK','serverErr')
out+='print("SERVER",serverOK,serverErr and tostring(serverErr):sub(1,500),string.format("%.1fs",os.clock()-T0))\nphase="midtownservice"\n'
out+=scope('ServerGame','REAL:GetService("ServerScriptService").Apex.MidtownService',mid,'mOK','mErr')
out+='print("MIDTOWN SERVICE",mOK,mErr and tostring(mErr):sub(1,400))\n'
out+='local waited=0 repeat task.wait(.5) waited+=.5 local s=REAL:GetService("ReplicatedStorage"):FindFirstChild("NYDAssets") until (s and s:GetAttribute("Ready")) or waited>60\nprint("assets after",waited)\n'
out+=rd(D+'mid.luau')
out+=scope('ClientGame','REAL:GetService("StarterPlayer").StarterPlayerScripts.Client',cli+'\n'+test,'clientOK','clientErr')
out+='print("CLIENT",clientOK,clientErr and tostring(clientErr):sub(1,900))\n'
out+='''print("== distinct errors",#order)
for i,k in ipairs(order) do if i<=45 then print(string.format("ERR x%d [%s] %s",errors[k].n,errors[k].phase,k)) end end
local parts=0 for _,d in ipairs(workspace:GetDescendants()) do if d:IsA("BasePart") then parts+=1 end end
print("workspace parts",parts,string.format("total %.0fs",os.clock()-T0))
return _G.DUMP or "ok"
'''
open(sys.argv[1],'w').write(out); print(len(out))
