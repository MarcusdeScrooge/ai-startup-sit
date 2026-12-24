-- Read-only aggregated anonymous live performance telemetry, no player IDs or raw error data.
local ok,ds=pcall(function() return game:GetService("DataStoreService"):GetDataStore("NYDErrors_1") end)
if not ok then print("PERF_DATASTORE_UNAVAILABLE") return "no" end
local good,perf=pcall(function() return ds:GetAsync("perf") end)
if not good or type(perf)~="table" then print("PERF_EMPTY_OR_UNAVAILABLE") return "no" end
local groups={}
for _,e in ipairs(perf) do
 if type(e)=="table" and type(e.fps)=="number" and type(e.low)=="number" and type(e.mem)=="number" then
  local name=string.format("v%s %s Q%s",tostring(e.v),e.touch and "touch" or "desktop",tostring(e.q))
  local g=groups[name] or {fps={},low={},mem={}} groups[name]=g
  table.insert(g.fps,e.fps) table.insert(g.low,e.low) table.insert(g.mem,e.mem)
 end
end
local function median(a) table.sort(a) if #a==0 then return 0 end return a[math.ceil(#a/2)] end
local keys={} for k in pairs(groups) do table.insert(keys,k) end table.sort(keys)
for _,k in ipairs(keys) do local g=groups[k] print(string.format("PERF %s samples %d median_fps %.0f median_low %.0f median_mem_MB %.0f",k,#g.fps,median(g.fps),median(g.low),median(g.mem))) end
print("PERF_TOTAL_ROWS",#perf)
return "ok"
