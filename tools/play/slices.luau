
-- R174: a clock for every piece of work between two waits: who keeps the thread busy, and for how long (NYD_TASK=1)
do local stack,list={},{} _G.NYDSLICES=list
local function where() for l=3,7 do local s,n=debug.info(l,"sl") if not s then break end if s~="[C]" and n and n>0 then return s:match("[^%.]+$")..":"..n end end return "?" end
local function open(site) stack[#stack+1]={co=coroutine.running(),site=site,t=os.clock(),child=0} end
local function close(to) local co=coroutine.running() for i=#stack,1,-1 do local e=stack[i] if e.co==co then for k=#stack,i,-1 do stack[k]=nil end local d=os.clock()-e.t local own=d-e.child if stack[i-1] then stack[i-1].child+=d end if own>.006 then list[#list+1]={e.site,to,own*1000,_G.NYDAT} end return end end end
REAL:GetService("RunService").Heartbeat:Connect(function() table.clear(stack) end)
local function run(site,f,...) open(site) f(...) close("end") end
_G.NYDTASK={wait=function(n) local w=where() close(w) local r=task.wait(n) open(w) return r end,
spawn=function(f,...) if type(f)~="function" then return task.spawn(f,...) end return task.spawn(run,where(),f,...) end,defer=function(f,...) if type(f)~="function" then return task.defer(f,...) end return task.defer(run,where(),f,...) end,
delay=function(t,f,...) if type(f)~="function" then return task.delay(t,f,...) end return task.delay(t,run,where(),f,...) end,cancel=task.cancel,synchronize=task.synchronize,desynchronize=task.desynchronize} end
