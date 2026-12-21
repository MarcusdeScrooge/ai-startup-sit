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
local LOGFN={f=function() end}
local safe = setmetatable({}, {__index=function(_,k) if k=='LOG' then return function(...) LOGFN.f(...) end end if k=='RaycastParams' then return {new=function() return {} end} end if k=='debug' then return debug end local v=({
  setmetatable=setmetatable,getmetatable=getmetatable,math=math,table=table,string=string,ipairs=ipairs,pairs=pairs,type=type,tostring=tostring,tonumber=tonumber,
  select=select,pcall=pcall,error=error,assert=assert,next=next,unpack=table.unpack,print=print,warn=print,rawget=rawget,rawset=rawset,os=os,
  typeof=function(x) return typeof(x) end,
  Vector2=roblox.Vector2,Vector3=roblox.Vector3,CFrame=roblox.CFrame,Color3=roblox.Color3,UDim2=roblox.UDim2,UDim=roblox.UDim,Enum=roblox.Enum,Instance=roblox.Instance,
  BrickColor=roblox.BrickColor,NumberSequence=roblox.NumberSequence,ColorSequence=roblox.ColorSequence,NumberRange=roblox.NumberRange,Random=RandomShim,
  NumberSequenceKeypoint=roblox.NumberSequenceKeypoint,ColorSequenceKeypoint=roblox.ColorSequenceKeypoint,PhysicalProperties=roblox.PhysicalProperties,Font=roblox.Font,
  task={wait=function() end,spawn=function(f,...) f(...) end,defer=function(f,...) f(...) end,delay=function() end},
  game={GetService=function(_,n) if n=="Debris" then return {AddItem=function(_,o) end} end return place:GetService(n) end},workspace=place.Workspace,
  })[k] if v==nil then error("missing global "..tostring(k),2) end return v end})
local mods={}
local function readModule(name) if not mods[name] then mods[name]=luau.load(sources[name],{environment=safe,injectGlobals=false,debugName=name})() end return mods[name] end
safe.require=function(k) return readModule(typeof(k)=="Instance" and k.Name or k) end

sources.Region=sources.Region:gsub("local W={}","local W={} W.bins=bins",1)
local n1,n2
sources.Midtown,n1=sources.Midtown:gsub("    return function%(x,z,initial%)\n        local q=G.quality or 3","    NY.cells=cells NY.infill=infill NY.parcels=parcels NY.infillLots=infillLots NY.heads=heads\n    return function(x,z,initial)\n        local q=G.quality or 3",1)
sources.Midtown,n2=sources.Midtown:gsub("        p.Parent=m\n        return p\n    end\n    %-%- Variety","        p.Parent=m\n        LOG(p,name)\n        return p\n    end\n    -- Variety",1)
print("patched",n1,n2)

sources.Geometry=sources.Geometry:gsub("obj:GetPivot%(%)","obj.PrimaryPart.CFrame")
local G,R=readModule("Geometry"),readModule("Region")
local shelf=roblox.Instance.new("Folder") shelf.Name="NYDAssets" shelf.Parent=place:GetService("ReplicatedStorage")
for name,rows in pairs(serde.decode("json",fs.readFile("/home/claude/kittest/fake.json"))) do local m=roblox.Instance.new("Model") m.Name=name for _,r in ipairs(rows) do local p=roblox.Instance.new("MeshPart") p.Name=r[1] p.Size=roblox.Vector3.new(math.max(r[5],.001),math.max(r[6],.001),math.max(r[7],.001)) p.CFrame=roblox.CFrame.new(r[2],r[3],r[4]) p.Parent=m end m.Parent=shelf end

-- fake Astra kit: unit boxes so that fit() places boxes of the requested size
local ks=roblox.Instance.new("Folder") ks.Name="MidtownKit"
for _,n in ipairs({"Foundry","Palisade","Prism","Bistro","Galerie","Crown","Corner","Escape","Kiosk","Basket","Cistern","Scaffold","Marquee","Awning","Canopy","Bench"}) do
  local p=roblox.Instance.new("Part") p.Name="Astra_"..n p.CFrame=roblox.CFrame.new() p.Size=roblox.Vector3.new(1,1,1) p.Parent=ks end
ks.Parent=place:GetService("ReplicatedStorage")
G.quality=4 G.density=5 G.range=5 G.effects=true
local rows={} local where="base"
local old=G.part
local function log(cf,size,color,mat,shape,trans,line,name)
  local c={cf:GetComponents()}
  local col=color
  rows[#rows+1]=table.concat({string.format("%.3f %.3f %.3f",c[1],c[2],c[3]),string.format("%.4f %.4f %.4f %.4f %.4f %.4f %.4f %.4f %.4f",table.unpack(c,4,12)),
   string.format("%.3f %.3f %.3f",size.X,size.Y,size.Z),string.format("%.3f %.3f %.3f",col.R,col.G,col.B),mat,shape,string.format("%.2f",trans),line,where,name},"\t")
end
G.part=function(parent,cf,size,color,material,shape,trans,reflect)
  local p=old(parent,cf,size,color,material,shape,trans,reflect)
  local line="?"
  for lv=2,7 do
    local s,l=debug.info(lv,"sl")
    if not s then break end
    if s:find("Midtown") or s:find("Venues") then
      if not (s:find("Midtown") and l>=262 and l<=292) then line=(s:find("Venues") and "V" or "M")..l break end
    end
  end
  log(cf,size,p.Color,p.Material.Name,shape=="W" and "Wedge" or shape and shape.Name or "Block",trans or 0,line,"-")
  return p
end
LOGFN.f=function(p,name) log(p.CFrame,p.Size,p.Color,p.Material.Name,"Block",0,"K"..name,name) end
local NY=readModule("Midtown")
local folder=roblox.Instance.new("Folder") folder.Parent=place.Workspace
local captured local rw=R.world R.world=function() local w=rw() captured=w return w end
local show
local ok,err=pcall(function() show=NY.build(G,R,folder,function() end) end)
print("build",ok,err,"base rows",#rows,"cells",#NY.cells)
fs.writeFile("/home/claude/audit/base.tsv",table.concat(rows,"\n"))
pcall(show,R.origin,1000,true) -- makes the kit available
rows=table.clone(rows)
local bad=0
local baseCount=#rows
-- the call above streamed some cells: rebuild from scratch, once per cell
for i,b in ipairs(NY.cells) do
  if b.m then captured.clear(b.batch) b.m:Destroy() b.m=nil end
end
rows={} where="base"
for _,m in pairs(mods) do end
local G2=G
for i,b in ipairs(NY.cells) do
  where="c"..i..":"..b.range
  local m=G.group(nil,"Street")
  b.batch={} G.capture,G.batch=captured,b.batch
  local ok2,e2=pcall(b.build,m,4)
  if not ok2 then bad+=1 if bad<4 then print("cell err",e2) end end
  if b.lots then local ok3,e3=pcall(NY.infill,m,b,4) if not ok3 and bad<4 then print("infill err",e3) end end
  G.capture,G.batch=nil,nil
  m:Destroy()
end
print("cell rows",#rows,"bad",bad)
fs.writeFile("/home/claude/audit/cells.tsv",table.concat(rows,"\n"))

-- collision world: every wall box the car sees
local seen,out={},{}
for _,bucket in pairs(captured.bins) do for o in pairs(bucket) do if not seen[o] then seen[o]=true
  out[#out+1]=string.format("%.2f %.2f %.4f %.4f %.2f %.2f %.2f %.2f %s",o.x,o.z,o.u,o.v,o.a,o.b,o.base,o.top,o.kind or "wall") end end end
fs.writeFile("/home/claude/audit/world.txt",table.concat(out,"\n"))
local e={} for _,ed in ipairs(R.edges) do e[#e+1]=string.format("%.2f %.2f %.2f %.2f %.2f %s %.2f",ed.a.x,ed.a.z,ed.b.x,ed.b.z,ed.w,tostring(ed.k),ed.curb) end
fs.writeFile("/home/claude/audit/edges.txt",table.concat(e,"\n"))
local l={} for i,p in ipairs(NY.parcels) do l[#l+1]="P "..i.." "..table.concat(p," ") end for i,p in ipairs(NY.infillLots) do l[#l+1]="I "..i.." "..table.concat(p," ") end
fs.writeFile("/home/claude/audit/lots.txt",R.origin.."\n"..table.concat(l,"\n"))
