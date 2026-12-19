local fs = require("@lune/fs")
local roblox = require("@lune/roblox")
local luau = require("@lune/luau")
local serde = require("@lune/serde")
local xml = fs.readFile("/home/claude/ai-startup-sit/ApexImpact.rbxlx")
local place = roblox.deserializePlace(xml:sub((assert(xml:find("<roblox ",1,true)))))
local sources = {}
for _,o in ipairs(place:GetDescendants()) do if o:IsA("LuaSourceContainer") then sources[o.Name]=o.Source:gsub("{l,p%.Position}","{l,p.CFrame.Position}"):gsub("{bulb,anchor%.Position}","{bulb,anchor.CFrame.Position}") end end
-- Random shim (Park-Miller) if missing
local RandomShim = roblox.Random
if not RandomShim then
  RandomShim = {new=function(seed) local s=(seed or 1)%2147483647 if s<=0 then s=s+2147483646 end
    local o={} function o:NextNumber(a,b) s=(s*16807)%2147483647 local r=s/2147483647 a=a or 0 b=b or 1 return a+(b-a)*r end
    function o:NextInteger(a,b) return math.floor(self:NextNumber(a,b+1)) end return o end}
end
local safe = setmetatable({}, {__index=function(_,k) local v=({
  setmetatable=setmetatable,getmetatable=getmetatable,math=math,table=table,string=string,ipairs=ipairs,pairs=pairs,type=type,tostring=tostring,tonumber=tonumber,
  select=select,pcall=pcall,error=error,assert=assert,next=next,unpack=table.unpack,print=print,warn=print,rawget=rawget,rawset=rawset,os=os,
  typeof=function(x) return typeof(x) end,
  Vector2=roblox.Vector2,Vector3=roblox.Vector3,CFrame=roblox.CFrame,Color3=roblox.Color3,UDim2=roblox.UDim2,UDim=roblox.UDim,Enum=roblox.Enum,Instance=roblox.Instance,
  BrickColor=roblox.BrickColor,NumberSequence=roblox.NumberSequence,ColorSequence=roblox.ColorSequence,NumberRange=roblox.NumberRange,Random=RandomShim,
  NumberSequenceKeypoint=roblox.NumberSequenceKeypoint,ColorSequenceKeypoint=roblox.ColorSequenceKeypoint,PhysicalProperties=roblox.PhysicalProperties,Font=roblox.Font,
  task={wait=function() end,spawn=function(f,...) f(...) end,defer=function(f,...) f(...) end,delay=function() end},
  game={GetService=function(_,n) return place:GetService(n) end},workspace=place.Workspace,
  })[k] if v==nil then error("missing global "..tostring(k),2) end return v end})
local mods={}
local function readModule(name) if not mods[name] then mods[name]=luau.load(sources[name],{environment=safe,injectGlobals=false,debugName=name})() end return mods[name] end
safe.require=function(k) return readModule(typeof(k)=="Instance" and k.Name or k) end
sources.Midtown=sources.Midtown:gsub("parade%(x,z%) harbor%(%)","",1)
local G,R=readModule("Geometry"),readModule("Region")
local NY=readModule("Midtown")
local folder=roblox.Instance.new("Folder") folder.Parent=place.Workspace
G.quality=4 G.density=2 G.range=60 G.effects=true
local ok,step=pcall(NY.build,G,R,folder,function() end)
print("build",ok)
for i=1,40 do local ok2,e2=pcall(step,R.origin,0,true) if not ok2 then print("step err",e2) break end end
local out={}
local function dump(root,tag)
 for _,p in ipairs(root:GetDescendants()) do if p:IsA("BasePart") then
  local cf=p.CFrame local x,y,z,r00,r01,r02,r10,r11,r12,r20,r21,r22=cf:GetComponents()
  local shape = p:IsA("Part") and p.Shape.Name or p.ClassName
  table.insert(out,{tag,p.ClassName,shape,x,y,z,r00,r01,r02,r10,r11,r12,r20,r21,r22,p.Size.X,p.Size.Y,p.Size.Z,p.Color.R,p.Color.G,p.Color.B,p.Material.Name,p.Transparency})
 end end
end
dump(folder,"city")
print("parts",#out)
fs.writeFile("/home/claude/lunework/city.json",serde.encode("json",out))
return {G=G,R=R,NY=NY}
