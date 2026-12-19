local fs = require("@lune/fs")
local roblox = require("@lune/roblox")
local luau = require("@lune/luau")
local serde = require("@lune/serde")
local xml = fs.readFile("/home/claude/build/ApexImpact.rbxlx")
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
local shelf=roblox.Instance.new("Folder") shelf.Name="NYDAssets" shelf.Parent=place:GetService("ReplicatedStorage")
for name,rows in pairs(serde.decode("json",fs.readFile("tools/out.json"))) do local m=roblox.Instance.new("Model") m.Name=name for _,r in ipairs(rows) do local p=roblox.Instance.new("MeshPart") p.Name=r[1] p.Size=roblox.Vector3.new(math.max(r[5],.001),math.max(r[6],.001),math.max(r[7],.001)) p.CFrame=roblox.CFrame.new(r[2],r[3],r[4]) p.Parent=m end m.Parent=shelf end
G.quality=4
local Cars,Shell,CoachMesh,Motors=readModule("Coachwork"),readModule("Shell"),readModule("CoachMesh"),readModule("Motors")
local res={}
for idx,spec in ipairs(Motors) do if spec.asset then
  local rig=Cars.build(G,spec,0xF2B30C,Shell,CoachMesh)
  local D=readModule("Dynamics")
  local v=D.start(R.routes[1].start)
  local before={} for _,p in ipairs(rig.body:GetDescendants()) do if p:IsA("MeshPart") then before[p]=p.CFrame.Position end end
  assert(D.impact(v,150,0,1,"bench"))
  rig:crush(v,D)
  local moved,maxd=0,0 for p,pos in pairs(before) do local d=(p.CFrame.Position-pos).Magnitude if d>.05 then moved+=1 end if d>maxd then maxd=d end end
  print(spec.name,"crash moved",moved,"of",#rig.details,"max",maxd,"shed",rig.amount)
  local parts={}
  local function dumpm(m,tag,off) for _,p in ipairs(m:GetDescendants()) do if p:IsA("BasePart") then
    local x,y,z,a,b,c,d,e,f,g,h,i=((off or roblox.CFrame.new())*p.CFrame):GetComponents()
    table.insert(parts,{tag,p.ClassName,p.Name,x,y,z,a,b,c,d,e,f,g,h,i,p.Size.X,p.Size.Y,p.Size.Z,p.Color.R,p.Color.G,p.Color.B,p.Material.Name,p.Transparency}) end end end
  dumpm(rig.body,"body") for _,w in ipairs(rig.wheels) do dumpm(w.model,"wheel",roblox.CFrame.new(w.side*spec.track,spec.rad,w.z)) end
  res[spec.name]={kit=rig.kit and rig.kit.name or false,parts=parts,brakes=#rig.brakes,status=rig.skin.status}
  print(spec.name,"kit",rig.kit and rig.kit.name,"parts",#parts,"brakes",#rig.brakes,rig.skin.status) end
end
fs.writeFile("/home/claude/kittest/rigs_crash.json",serde.encode("json",res))
