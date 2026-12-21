-- R49 runtime check on the live version: city, flats space, traffic with parked cars, pedestrians against real geometry
local RS=game:GetService("ReplicatedStorage")
local root=RS:WaitForChild("Apex")
local shelf=Instance.new("Folder") shelf.Name="NYDAssets" shelf.Parent=RS
local G=require(root.Geometry)
G.quality=3 G.auto=3 G.effects=true G.shake=true G.distance=2 G.density=3 G.range=3
local R=require(root.Region)
print("blocks",#R.blocks,"kerbs",#R.kerbs,"walls",#R.walls,"greens",#R.greens,"flats",#R.flats)
local folder=Instance.new("Model") folder.Name="ProbeCity" folder.Parent=workspace
local district local t0=os.clock()
local ok,err=pcall(function() district=require(root.Midtown).build(G,R,folder,function() end) end)
print("build",ok,err,string.format("%.2fs",os.clock()-t0))
G.lightsOn=true G.mode=8
local worst,bad=0,0
for gx=-2500,2500,500 do for gz=100,4300,420 do
  local t=os.clock() local ok2,e2=pcall(district,R.origin+gx,gz,true) worst=math.max(worst,os.clock()-t)
  if not ok2 then bad+=1 if bad<4 then print("district error",e2) end end
end task.wait() end
print("streamed the whole map, errors",bad,string.format("worst step %.0f ms",worst*1000))
local solid,cones=0,0
for _,d in ipairs(folder:GetDescendants()) do if d:IsA("BasePart") and d.CanCollide then solid+=1 elseif d:IsA("Beam") and d.Enabled then cones+=1 end end
print("solid props near player",solid,"cones",cones)
-- traffic object with parked cars
local ok3,e3=pcall(function()
  local flow=require(root.Traffic).new(G,R,folder,Instance.new("RemoteEvent"),1)
  local lanes={} for _,a in ipairs(flow.cars) do if a.street then local k=string.format("%.0f/%.1f",a.lane,a.street.curb) lanes[k]=(lanes[k] or 0)+1
    assert(math.abs(a.lane)+3.3<a.street.curb,"traffic lane on the pavement") end end
  for k,n in pairs(lanes) do print("lane/kerb",k,n) end
  G.lightsOn=true
  local D=require(root.Dynamics)
  local v=D.start({x=R.origin-640,y=0,z=1500,yaw=0})
  local seen,parkedSeen=0,0
  for i=1,40 do flow:update(v,.05,false,D,1,0x3366AA) end
  for _,a in ipairs(flow.cars) do if a.obj then seen+=1 end end
  local v2=D.start({x=R.origin+(R.greens[2][1]+R.greens[2][3])/2,y=0,z=(R.greens[2][2]+R.greens[2][4])/2,yaw=0})
  for i=1,60 do flow:update(v2,.05,false,D,1,0x3366AA) end
  print("traffic cars drawn",seen,"objects in scene",#folder:GetChildren())
end)
print("traffic",ok3,e3)
local Peds=require(root.Peds)
local ok4,crowd=pcall(Peds.crowd,G,R,folder)
print("crowd",ok4,ok4 and "" or crowd)
if ok4 then for _,p in ipairs({{-620,1500},{190,2100},{0,470}}) do local v={x=R.origin+p[1],z=p[2],y=0,speed=0,yaw=0}
  for i=1,4 do local ok5,e5=pcall(crowd,v,.4,false) if not ok5 then print("crowd tick",e5) break end end end end
folder:Destroy()
return "ok"
-- v61
