-- Offline check of the v3 car bodies: fake shelf from the real node boxes, bones made by the importer (case A)
-- or by the game (case B), player rig crash, door swing, traffic body crush and reset.
local fs = require("@lune/fs")
local roblox = require("@lune/roblox")
local luau = require("@lune/luau")
local serde = require("@lune/serde")
local process = require("@lune/process")
local xml = fs.readFile("/home/claude/build/ApexImpact.rbxlx")
local place = roblox.deserializePlace(xml:sub((assert(xml:find("<roblox ",1,true)))))
local sources = {}
for _,o in ipairs(place:GetDescendants()) do if o:IsA("LuaSourceContainer") then sources[o.Name]=o.Source end end
local CF=roblox.CFrame
local CFrameShim=setmetatable({identity=CF.new(),fromAxisAngle=function(ax,a) return CF.fromAxisAngle and CF.fromAxisAngle(ax,a) or CF.new() end},{__index=CF})
local safe = setmetatable({}, {__index=function(_,k) local v=({
  setmetatable=setmetatable,getmetatable=getmetatable,math=math,table=table,string=string,ipairs=ipairs,pairs=pairs,type=type,tostring=tostring,tonumber=tonumber,
  select=select,pcall=pcall,error=error,assert=assert,next=next,unpack=table.unpack,print=print,warn=print,rawget=rawget,rawset=rawset,os=os,
  typeof=function(x) return typeof(x) end,
  Vector2=roblox.Vector2,Vector3=roblox.Vector3,CFrame=CFrameShim,Color3=roblox.Color3,UDim2=roblox.UDim2,UDim=roblox.UDim,Enum=roblox.Enum,Instance=roblox.Instance,
  BrickColor=roblox.BrickColor,NumberSequence=roblox.NumberSequence,ColorSequence=roblox.ColorSequence,NumberRange=roblox.NumberRange,Random=roblox.Random,
  NumberSequenceKeypoint=roblox.NumberSequenceKeypoint,ColorSequenceKeypoint=roblox.ColorSequenceKeypoint,PhysicalProperties=roblox.PhysicalProperties,Font=roblox.Font,
  task={wait=function() end,spawn=function(f,...) f(...) end,defer=function(f,...) f(...) end,delay=function() end},
  game={GetService=function(_,n) if n=="Debris" then return {AddItem=function(_,o) end} end if n=="RunService" then return {Heartbeat={Connect=function() return {Disconnect=function() end} end}} end return place:GetService(n) end},workspace=place.Workspace,
  })[k] if v==nil then error("missing global "..tostring(k),2) end return v end})
local mods={}
local function readModule(name) if not mods[name] then mods[name]=luau.load(sources[name],{environment=safe,injectGlobals=false,debugName=name})() end return mods[name] end
safe.require=function(k) return readModule(typeof(k)=="Instance" and k.Name or k) end
local SC=process.args[2]=="S" and 3.5 or 1
-- Lune has no engine-derived properties: compute bone world frames from the parent part.
sources.Geometry=sources.Geometry:gsub("d%.WorldPosition","(d.Parent.CFrame*d.CFrame).Position"):gsub("b%.bone%.WorldCFrame","(b.bone.Parent.CFrame*b.bone.CFrame)")
  :gsub("obj:GetPivot%(%)","obj.PrimaryPart.CFrame"):gsub("boom.Parent=workspace","")
local G=readModule("Geometry")
local withBones=process.args[1]=="A"
local shelf=roblox.Instance.new("Folder") shelf.Name="NYDAssets" shelf.Parent=place:GetService("ReplicatedStorage")
local kits=serde.decode("json",fs.readFile("/home/claude/kittest/fake3.json"))
for name,rows in pairs(kits) do
  local m=roblox.Instance.new("Model") m.Name=name
  local meta=G.V3[name]
  for _,r in ipairs(rows) do
    local p=roblox.Instance.new("MeshPart") p.Name=r[1]
    p.Size=roblox.Vector3.new(math.max(r[5],.001),math.max(r[6],.001),math.max(r[7],.001))*SC p.CFrame=CF.new(r[2]*SC,r[3]*SC,r[4]*SC)
    if withBones and meta and (r[1]:match("^[SQO]")) then
      -- importer-style bones: every joint of the lattice as a child of the part, in import space
      for ix,x in ipairs(meta.grid.x) do for iy,y in ipairs(meta.grid.y) do for iz,z in ipairs(meta.grid.z) do
        local b=roblox.Instance.new("Bone") b.Name=string.format("J%02d%02d%02d",ix-1,iy-1,iz-1)
        b.CFrame=p.CFrame:Inverse()*CF.new(-x*SC,y*SC,-z*SC) b.Parent=p
      end end end
    end
    p.Parent=m
  end
  m.Parent=shelf
end
G.quality=4
local Motors=readModule("Motors")
local Cars=readModule("Coachwork")
local D=readModule("Dynamics")
local fails=0
for i,s in ipairs(Motors) do
  local rig=Cars.build(G,s,0x3366AA,readModule("Shell"),readModule("CoachMesh"))
  local skin=rig.skin
  if not (rig.kit and rig.kit.v3) then print("NO V3 KIT",s.name,s.asset) fails+=1 continue end
  local v=D.start({x=0,y=0,z=0,yaw=0})
  v.speed=80
  D.impact(v,120,-.4,1,"wall")
  rig:crush(v,D)
  local moved=0
  for _,b in ipairs(skin.bones) do if b.bone.Transform.Position.Magnitude>.05 then moved+=1 end end
  -- a side hit that springs the left door and a rollover
  local v2=v v2.speed=60 v2.cool=0 D.impact(v2,170,-1,.1,"traffic") v2.inverted=true rig:crush(v2,D)
  local hang=skin.hang.L
  skin:swingDoor("L")
  print(string.format("%-9s kit %-14s parts %3d bones %5d moved %4d torn %s hangL %.2f doorsL %d",s.name,rig.kit.name,#skin.parts,#skin.bones,moved,
    table.concat((function() local t={} for k in pairs(skin.torn) do t[#t+1]=k end table.sort(t) return t end)(),","),hang,#skin.doors.L))
  if #skin.bones==0 or moved==0 then fails+=1 end
  -- R44: a mild frontal knock hangs the bumper, pops the bonnet, cracks the windscreen, leaks the radiator
  local rig2=Cars.build(G,s,0x3366AA,readModule("Shell"),readModule("CoachMesh"))
  local s2=rig2.skin
  local w=D.start({x=0,y=0,z=0,yaw=0}) w.speed=60
  D.impact(w,78,.3,1,"wall") rig2:crush(w,D)
  local dm=s2.dmg
  print(string.format("   mild: front %.2f rad %.2f hangBF %.2f hangHD %.2f glass1 %s airbag %s steam %.2f scratched %d torn %s",w.front or 0,w.radiator or 0,
    dm.hangP.BF or 0,dm.hangP.HD or 0,tostring(dm.glass[1]),tostring(dm.airbag),dm.steam,dm.scratched,
    table.concat((function() local t={} for k in pairs(s2.torn) do t[#t+1]=k end table.sort(t) return t end)(),",")))
end
for _,n in ipairs({"taxi_t3","corolla_t3","sprinter_t3","eurovan_t3","gourami_t3","gclass_t3","police_t3"}) do
  local m=G.trafficModel3(n,0x884422)
  m.Parent=place.Workspace
  local ok=G.trafficCrush(m,{1,.5,0,0,0,0},{power=110,x=.3,f=1,side=false,kind="traffic"})
  local rec=G.trafficSkins[m] local moved=0
  for _,b in ipairs(rec.bones) do if b.bone.Transform.Position.Magnitude>.05 then moved+=1 end end
  G.trafficReset(m)
  local still=0 for _,b in ipairs(rec.bones) do if b.bone.Transform.Position.Magnitude>.001 then still+=1 end end
  G.trafficLamps(m,true,true)
  print(string.format("traffic %-12s parts %3d bones %5d moved %4d after reset %d",n,#m:GetChildren(),#rec.bones,moved,still))
  if moved==0 or still>0 then fails+=1 end
end
print(withBones and "CASE A (imported bones)" or "CASE B (bones made in game)","fails",fails)
