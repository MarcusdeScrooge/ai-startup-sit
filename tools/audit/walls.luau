local fs=require("@lune/fs") local luau=require("@lune/luau") local roblox=require("@lune/roblox")
local base={math=math,table=table,ipairs=ipairs,pairs=pairs,string=string,print=print,warn=print,pcall=pcall,setmetatable=setmetatable,type=type,tostring=tostring,tonumber=tonumber,next=next,select=select,assert=assert,error=error,unpack=table.unpack}
for _,v in ipairs({"CFrame","Vector3","Vector2","Color3","UDim2","Enum"}) do base[v]=roblox[v] end
local R=luau.load(fs.readFile("/home/claude/r41/Region.lua"),{debugName="Region",environment=table.clone(base)})()
local NYsrc=fs.readFile("/home/claude/r41/Midtown.lua") local a=NYsrc:find("local parcels={",1,true) local b=NYsrc:find("\n}",a,true)
local parcels=luau.load("return "..NYsrc:sub(a+14,b+1),{debugName="p",environment=table.clone(base)})()
local src=fs.readFile("/home/claude/r41/MidtownService.lua")
src=src:gsub('local store=game[^\n]*\n','',1):gsub('local R=require%(store.Region%)','',1):gsub('local NY=require%(store.Midtown%)','',1)
src=src:sub(1,src:find('task.spawn(function() require(store:WaitForChild("Peds"))',1,true)-1)
local parts={}
local e=table.clone(base) e.R=R e.NY={patrolLots=parcels} e.workspace={} e.Instance={new=function() local p={} parts[#parts+1]=p return p end}
luau.load(src,{debugName="svc",environment=e})()
local covers={} for _,p in ipairs(parts) do if p.Name=="PatrolCover" and p.CFrame then covers[#covers+1]=p end end
local function inside(pt,m) for _,p in ipairs(covers) do local q=p.CFrame:PointToObjectSpace(pt) if math.abs(q.X)<p.Size.X/2+m and math.abs(q.Y)<p.Size.Y/2+m and math.abs(q.Z)<p.Size.Z/2+m then return p end end end
local bad=0
local function test(what,pt,m) local p=inside(pt,m or 1) if p then bad+=1 print("BLOCKED",what,pt,"by",p.CFrame.Position,p.Size) end end
for _,f in ipairs(R.flats) do
  test(f.id.." street door",(f.door*roblox.CFrame.new(0,3.5,-5)).Position,1.4)
  for x=-28,(f.wing and 76 or 28),13 do for z=-17,17,8.5 do test(f.id.." room",(f.base*roblox.CFrame.new(x,5,z)).Position,.5) end end
end
for x=-18,18,9 do for z=-11,11,5.5 do test("gun store",roblox.Vector3.new(-10287+x,44,1164+z),.5) end end
for x=-45,45,15 do for z=-27,27,9 do test("showroom",roblox.Vector3.new(-9522+x,66,1196+z),.5) end end
for _,p in ipairs({{-10287,1122},{-9486,1122},{-9475,1122},{-10256,1122}}) do test("shop door",roblox.Vector3.new(p[1],3.5,p[2]),1.4) end
test("showroom kerb",roblox.Vector3.new(-9486,3,1104),2)
for _,s in ipairs(R.stores) do test(s.name.." door",(s.frame*roblox.CFrame.new(0,3.5,-4)).Position,1) test(s.name.." inside",(s.frame*roblox.CFrame.new(0,3.5,14)).Position,1) end
test("bank inside",(R.bank.frame*roblox.CFrame.new(0,3.5,12)).Position,1) test("bank door",(R.bank.frame*roblox.CFrame.new(0,3.5,-4)).Position,1)
for i,p in ipairs(R.places) do test("place "..p.title,roblox.Vector3.new(p.start.x,3,p.start.z),4) end
-- every drawn building must stop a pedestrian
local open=0
for _,w in ipairs(R.walls) do if w[5]<8 then local x,z=R.origin+w[1],w[2] for _,o in ipairs({{0,-w[4]/2+1},{0,w[4]/2-1},{-w[3]/2+1,0},{w[3]/2-1,0}}) do if not inside(roblox.Vector3.new(x+o[1],3.5,z+o[2]),0) then open+=1 end end end end
print("covers",#covers,"blocked spots",bad,"open building faces",open,"of",#R.walls*4)
