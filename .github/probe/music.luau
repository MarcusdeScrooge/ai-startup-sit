local A=game:GetService("AssetService")
local function find(opts)
  local p=Instance.new("AudioSearchParams")
  for k,v in pairs(opts) do local ok,e=pcall(function() p[k]=v end) if not ok then print("param",k,e) end end
  local ok,pages=pcall(function() return A:SearchAudioAsync(p) end)
  if not ok then ok,pages=pcall(function() return A:SearchAudio(p) end) end
  if not ok then print("search failed",pages) return {} end
  local ok2,page=pcall(function() return pages:GetCurrentPage() end)
  if not ok2 then print("page failed",page) return {} end
  return page
end
local first=true
for _,q in ipairs({"hip hop","phonk","synthwave","house","lofi","rock","jazz","drum and bass","trap","techno","funk","pop","ambient","disco","русская","chill","night drive","electronic"}) do
  local r=find({SearchKeyword=q,AudioSubType=Enum.AudioSubType.Music,MinDuration=70,MaxDuration=420})
  if first and r[1] then first=false for k,v in pairs(r[1]) do print("field",k,tostring(v)) end end
  print("==",q,#r)
  for i=1,math.min(14,#r) do local t=r[i] print(t.Id,"|",t.Title,"|",t.Artist,"|",t.Duration,"|",t.CreatorName or t.Creator or "") end
  task.wait(.4)
end
