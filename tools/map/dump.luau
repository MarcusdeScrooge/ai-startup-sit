local fs,process,rb,serde=require("@lune/fs"),require("@lune/process"),require("@lune/roblox"),require("@lune/serde")
local S="/home/claude/ai-startup-sit/src_r55/"
local E=setmetatable({},{__index=function(_,k) local v=({setmetatable=setmetatable,math=math,table=table,string=string,ipairs=ipairs,pairs=pairs,type=type,tostring=tostring,tonumber=tonumber,Vector2=rb.Vector2,Vector3=rb.Vector3,CFrame=rb.CFrame,Color3=rb.Color3,UDim2=rb.UDim2,Enum=rb.Enum,Instance=rb.Instance,typeof=typeof,assert=assert,pcall=pcall,error=error,select=select,os=os,print=print,next=next,unpack=table.unpack,utf8=utf8,bit32=bit32,
 Random={new=function() return {NextNumber=function() return .5 end,NextInteger=function(_,a) return a end} end},task=task,game={GetService=function() return {} end},workspace={},script={Parent={WaitForChild=function(_,n) return n end}}})[k] return v end})
local L=require("@lune/luau")
local function mod(n) return L.load(fs.readFile(S..n..".lua"),{environment=E,injectGlobals=false,debugName=n})() end
local cache={} rawset(E,'require',function(n) if type(n)~='string' then return {} end if cache[n]==nil then local ok,m=pcall(mod,n) if not ok then print('no',n,(tostring(m):sub(1,160))) end cache[n]=ok and m or {} end return cache[n] end)
local R=E.require("Region") local A=mod("Airport")
local X=R.origin local o={edges={},walls={},greens={},blocks=R.blocks,piers=R.piers,beach=R.beach,deck={},spots={},kerbs=R.kerbs}
for _,e in ipairs(R.edges) do o.edges[#o.edges+1]={x0=e.a.x-X,z0=e.a.z,x1=e.b.x-X,z1=e.b.z,curb=e.curb,w=e.w,k=e.k,zone=e.zone or "",bridge=e.airportApproach or false,airport=e.airport or false} end
for _,b in ipairs(R.walls) do o.walls[#o.walls+1]={b[1],b[2],b[3],b[4],b[5],b[6]} end
for i,g in ipairs(R.greens) do o.greens[i]={g[1],g[2],g[3],g[4],R.greenUse(i)} end
A.deck(R,function(k,cf,s) o.deck[#o.deck+1]={k,cf.X,cf.Z,s.X,s.Z,cf.Y+s.Y/2} end)
o.field={} for _,z in ipairs({"field","plaza","hall","base"}) do pcall(function() A.draw(R,z,function(cf,s,c) local r=cf.RightVector o.field[#o.field+1]={cf.X,cf.Z,s.X,s.Z,cf.Y+s.Y/2,math.atan2(r.Z,r.X),type(c)=="number" and c or 0,z} end) end) end
for _,p in ipairs(R.points) do o.spots[#o.spots+1]={p.p.X-X,p.p.Z,p.name,p.icon} end
o.decks={} o.lap={} o.isle={} for _,p in ipairs(E.require("Luna").LAP) do o.lap[#o.lap+1]={p.x,p.z} end for i=0,71 do o.isle[#o.isle+1]=E.require("Luna").shore(i*math.pi/36) end for _,n in ipairs({"Luna","Coral","Jail"}) do local m=E.require(n) local l={} o.decks[n]=l local ok,e=pcall(function() m.deck(function(k,cf,z) local r=cf.RightVector l[#l+1]={k,cf.X,cf.Z,z.X,z.Z,cf.Y+z.Y/2,math.atan2(r.Z,r.X),cf.UpVector.Y} end) end) print(n,ok,e,#l) end
fs.writeFile("city.json",serde.encode("json",o))
print(#o.edges,#o.walls,#o.greens,#R.blocks,#o.deck,#o.field)
