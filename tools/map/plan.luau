-- R153: writes where the houses and the plain ground of a quarter stand: lune run tools/map/plan.luau Module out.json
local fs=require("@lune/fs") local serde=require("@lune/serde") local luau=require("@lune/luau") local roblox=require("@lune/roblox") local process=require("@lune/process")
local env={CFrame=roblox.CFrame,Vector3=roblox.Vector3,Vector2=roblox.Vector2,Color3=roblox.Color3,Enum=roblox.Enum,math=math,table=table,string=string,ipairs=ipairs,pairs=pairs,tonumber=tonumber,tostring=tostring,type=type,next=next,select=select,unpack=unpack,pcall=pcall,assert=assert,error=error,warn=warn,print=print,os=os,task={wait=function() end},Random={new=function(s) local n=s or 1 return {NextNumber=function(_,a,b) n=(n*16807+11)%2147483647 local k=n/2147483647 return a and a+(b-a)*k or k end,NextInteger=function(_,a,b) n=(n*16807+11)%2147483647 return a+n%(b-a+1) end} end}}
local done={} local function load_(name) if done[name] then return done[name] end local e=setmetatable({},{__index=env}) e.script={Parent={WaitForChild=function(_,n) return n end}} e.require=function(n) return load_(n) end e.game={GetService=function() return setmetatable({},{__index=function() return function() end end}) end} e.workspace={}
    local f=luau.load(fs.readFile("src_r55/"..name..".lua"),{debugName=name,environment=e,injectGlobals=false}) done[name]=f() return done[name] end
local P=load_(process.args[1]) local out={houses={},ground={}}
for _,h in ipairs(P.HOUSES) do local a={h.cf:GetComponents()} out.houses[#out.houses+1]={k=h.kind,m=P.DATA[h.kind].model,cf=a} end
P.deck(function(kind,cf,size) if kind~="House" then out.ground[#out.ground+1]={k=kind,cf={cf:GetComponents()},s={size.X,size.Y,size.Z}} end end)
if P.TREES then out.trees=P.TREES end
fs.writeFile(process.args[2],serde.encode("json",out)) print(#out.houses,"houses",#out.ground,"pieces of ground")
