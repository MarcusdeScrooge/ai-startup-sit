-- NYD autoplay (R50): runs the REAL Server and Client scripts of the game inside a headless Roblox server with a stand-in
-- player, then drives, crashes, walks and shoots. DataStores are replaced by in-memory stubs: live saves are never touched.
local REAL=game
local T0=os.clock()
local errors,order={},{}
local phase="boot"
local function note(msg)
  msg=tostring(msg):sub(1,420)
  local key=msg:gsub("%d+%.%d+","#")
  if not errors[key] then errors[key]={n=0,phase=phase} order[#order+1]=key if #order<=40 then print("!! ["..phase.."] "..msg) end end
  errors[key].n+=1
end
REAL:GetService("ScriptContext").Error:Connect(function(m,tr) note(m.." || "..tostring(tr):sub(1,220)) end)
REAL:GetService("LogService").MessageOut:Connect(function(m,t) if t==Enum.MessageType.MessageWarning then note("WARN "..m) end end)
local function signal()
  local s={list={}}
  function s:Connect(f) local c={f=f} table.insert(s.list,c) function c:Disconnect() local i=table.find(s.list,c) if i then table.remove(s.list,i) end end c.Connected=true return c end
  function s:Once(f) local c c=s:Connect(function(...) c:Disconnect() f(...) end) return c end
  function s:Wait() task.wait() end
  function s:Fire(...) for _,c in ipairs(table.clone(s.list)) do local ok,e=xpcall(c.f,function(e) return debug.traceback(tostring(e),2) end,...) if not ok then note("SIGNAL "..e) end end end
  return s
end
local function proxy(real,over)
  return setmetatable({},{__index=function(_,k)
    local o=over[k] if o~=nil then return o end
    local v=real[k]
    if type(v)=="function" then return function(_,...) return v(real,...) end end
    return v
  end,__newindex=function(_,k,v) if over[k]~=nil then over[k]=v else real[k]=v end end})
end
local store,updateHooks={},{}
local function dataStore(name)
  store[name]=store[name] or {}
  local d=store[name]
  return {GetAsync=function(_,k) return d[k] end,SetAsync=function(_,k,v) d[k]=v end,RemoveAsync=function(_,k) d[k]=nil end,
    IncrementAsync=function(_,k,n) d[k]=(d[k] or 0)+(n or 1) return d[k] end,
    UpdateAsync=function(_,k,f)
      local hook=updateHooks[name..":"..k]
      if hook then return hook(d,k,f) end
      local v=f(d[k]) if v~=nil then d[k]=v end return v
    end}
end
local DS={GetDataStore=function(_,n) return dataStore(n) end,GetOrderedDataStore=function(_,n) return dataStore(n) end,GetGlobalDataStore=function() return dataStore("g") end}
local ServerGame=proxy(REAL,{GetService=function(_,n) if n=="DataStoreService" then return DS end return REAL:GetService(n) end,BindToClose=function() end})
local H={}
local BIND,BRIDGED={},{}
local function BRIDGE(name) local b=BRIDGED[name] if not b then b={Event=signal(),Invoke=function(_,...) local t0=os.clock() while not BIND[name] and os.clock()-t0<20 do task.wait(.05) end return BIND[name](...) end} BRIDGED[name]=b end return b end
local function HOOK(t) for k,v in pairs(t) do H[k]=v end end
