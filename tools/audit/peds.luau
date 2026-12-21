local fs=require("@lune/fs") local luau=require("@lune/luau") local roblox=require("@lune/roblox")
local CF=roblox.CFrame
local function env() local e={CFrame=roblox.CFrame,Vector3=roblox.Vector3,math=math,table=table,ipairs=ipairs,pairs=pairs,string=string,print=print,
  setmetatable=setmetatable,type=type,tostring=tostring,tonumber=tonumber,next=next,select=select,
  Color3=roblox.Color3,Vector2=roblox.Vector2,workspace={FindFirstChild=function() return nil end}} e._G=e return e end
local R=luau.load(fs.readFile("/home/claude/r41/Region.lua"),{debugName="Region",environment=env()})()
local src=fs.readFile("/home/claude/r41/Peds.lua"):gsub("        tracks=kept\n    end\n","        tracks=kept\n    end\n    _G.TRACKS=tracks\n",1)
local e=env() local Peds=luau.load(src,{debugName="Peds",environment=e})()
Peds.crowd({crossings={}},R,nil)
local out,kinds={},{}
for _,t in ipairs(e.TRACKS) do
  local k=t.seat and "seat" or t.chat and "chat" or t.shop and "shop" or "walk" kinds[k]=(kinds[k] or 0)+1
  local s={}
  if k=="walk" then for i=0,8 do s[#s+1]=(t.cf*CF.new(0,0,(i/8-.5)*t.len)).Position end
  elseif k=="shop" then for u=0,12,2 do s[#s+1]=(t.cf*CF.new(t.flank*math.max(0,40-u*5),0,-(t.inset or 14)+math.max(0,u-8)*(t.inset or 14)/4)).Position end
  elseif k=="seat" then for u=0,1,.5 do s[#s+1]=(t.cf*CF.new((1-u)*13,0,-5*(1-u))).Position end
  else s[1]=t.cf.Position end
  for _,p in ipairs(s) do out[#out+1]=string.format("%s %.1f %.1f",k,p.X,p.Z) end
end
for k,v in pairs(kinds) do print(k,v) end
fs.writeFile("/home/claude/audit/peds.txt",table.concat(out,"\n"))
