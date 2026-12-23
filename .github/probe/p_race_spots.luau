local PART={race=true,spots=true}

local REAL=game
local T0=os.clock()
local errors,order={},{}
local phase="boot"
local function note(msg)
msg=tostring(msg):sub(1,420)
local key=msg:gsub("%d+%.%d+","#")
if not errors[key]then errors[key]={n=0,phase=phase}order[#order+1]=key if#order<=40 then print("!! ["..phase.."] "..msg)end end
errors[key].n+=1
end
REAL:GetService("ScriptContext").Error:Connect(function(m,tr)note(m.." || "..tostring(tr):sub(1,220))end)
REAL:GetService("LogService").MessageOut:Connect(function(m,t)if t==Enum.MessageType.MessageWarning then note("WARN "..m)end end)
local function signal()
local s={list={}}
function s:Connect(f)local c={f=f}table.insert(s.list,c)function c:Disconnect()local i=table.find(s.list,c)if i then table.remove(s.list,i)end end c.Connected=true return c end
function s:Once(f)local c c=s:Connect(function(...)c:Disconnect()f(...)end)return c end
function s:Wait()task.wait()end
function s:Fire(...)for _,c in ipairs(table.clone(s.list))do local ok,e=xpcall(c.f,function(e)return debug.traceback(tostring(e),2)end,...)if not ok then note("SIGNAL "..e)end end end
return s
end
local function proxy(real,over)
return setmetatable({},{__index=function(_,k)
local o=over[k]if o~=nil then return o end
local v=real[k]
if type(v)=="function"then return function(_,...)return v(real,...)end end
return v
end,__newindex=function(_,k,v)if over[k]~=nil then over[k]=v else real[k]=v end end})
end
local store={}
local function dataStore(name)
store[name]=store[name]or{}
local d=store[name]
return{GetAsync=function(_,k)return d[k]end,SetAsync=function(_,k,v)d[k]=v end,RemoveAsync=function(_,k)d[k]=nil end,
IncrementAsync=function(_,k,n)d[k]=(d[k]or 0)+(n or 1)return d[k]end,
UpdateAsync=function(_,k,f)local v=f(d[k])if v~=nil then d[k]=v end return v end}
end
local DS={GetDataStore=function(_,n)return dataStore(n)end,GetOrderedDataStore=function(_,n)return dataStore(n)end,GetGlobalDataStore=function()return dataStore("g")end}
local ServerGame=proxy(REAL,{GetService=function(_,n)if n=="DataStoreService"then return DS end return REAL:GetService(n)end,BindToClose=function()end})
local H={}
local BIND,BRIDGED={},{}
local function BRIDGE(name)local b=BRIDGED[name]if not b then b={Event=signal(),Invoke=function(_,...)local t0=os.clock()while not BIND[name]and os.clock()-t0<20 do task.wait(.05)end return BIND[name](...)end}BRIDGED[name]=b end return b end
local function HOOK(t)for k,v in pairs(t)do H[k]=v end end
do local r=REAL:GetService("ReplicatedStorage"):WaitForChild("Apex")for _,n in ipairs({"Life","Hustle","Shine","Estate","Radio","Villa","Arms","Career","Phone"})do if not r:FindFirstChild(n)then local m=Instance.new("ModuleScript")m.Name=n m.Parent=r end end end
phase="player"
local Players=REAL:GetService("Players")
local bag=Instance.new("Folder")bag.Name="FakePlayer"
local pg=Instance.new("Folder")pg.Name="PlayerGui"pg.Parent=bag
local ps=Instance.new("Folder")ps.Name="PlayerScripts"ps.Parent=bag
local bp=Instance.new("Folder")bp.Name="Backpack"bp.Parent=bag
bag.Parent=workspace
local over={UserId=1234567,Name="Autoplay",DisplayName="Autoplay",CharacterAdded=signal(),CharacterRemoving=signal(),
CameraMode=Enum.CameraMode.Classic,CameraMaxZoomDistance=26,CameraMinZoomDistance=6,Character=false,Parent=Players}
over.WaitForChild=function(_,n,t)return bag:FindFirstChild(n)or(t and bag:WaitForChild(n,math.min(t,.2)))end
over.IsA=function(_,c)return c=="Player"or c=="Instance"end
over.LoadCharacter=function()end over.Kick=function()end over.GetRankInGroup=function()return 0 end
local me=proxy(bag,over)
do
local ok,m=pcall(function()return Players:CreateHumanoidModelFromDescriptionAsync(Instance.new("HumanoidDescription"),Enum.HumanoidRigType.R15)end)
if ok and m then m.Name="Autoplay"m.Parent=workspace over.Character=m m:PivotTo(CFrame.new(-10040,6,1140))
else print("no character",m)over.Character=nil end
end
local FORWARD,INVOKE
local remotes={}
local function remote(name)
if not remotes[name]then
remotes[name]={Name=name,OnClientEvent=signal(),sent={},FireServer=function(self,op,...)FORWARD(name,op,...)self.sent[tostring(op)]=(self.sent[tostring(op)]or 0)+1 if op=="err"then note("CLIENT ERR "..tostring((...)))end end,
InvokeServer=function(self,op,...)self.sent[tostring(op)]=(self.sent[tostring(op)]or 0)+1 return INVOKE(name,op,...)end,IsA=function(_,c)return c=="RemoteEvent"or c=="RemoteFunction"or c=="Instance"end}
end
return remotes[name]
end
local handlers,invokes,prompts={},{},{}
local function SRV(r)return{Connect=function(_,f)handlers[r.Name]=handlers[r.Name]or{}table.insert(handlers[r.Name],f)return{Disconnect=function()end}end}end
local function FIRE(r,p,...)if p==me then local a=table.pack(...)local m=remote(r.Name)m.got=m.got or{}m.got[tostring(a[1])]=(m.got[tostring(a[1])]or 0)+1 m.last=a task.defer(function()m.OnClientEvent:Fire(table.unpack(a,1,a.n))end)end end
local function FIREALL(r,...)FIRE(r,me,...)end
local function TRIG(prompt)return{Connect=function(_,f)prompts[prompt]=f return{Disconnect=function()end}end}end
local function call(name,...)
local a=table.pack(...)
for _,f in ipairs(handlers[name]or{})do task.spawn(function()local ok,e=xpcall(f,function(e)return debug.traceback(tostring(e),2)end,me,table.unpack(a,1,a.n))if not ok then note("SERVER "..name.." "..e)end end)end
end
FORWARD=function(name,...)call(name,...)end
INVOKE=function(name,...)local f=invokes[name]if f then return f(me,...)end end
local typeof_=typeof
local function typeof(x)if x==me then return "Instance"end return typeof_(x)end
over.GetPropertyChangedSignal=function()return signal()end
local PlayersServer=proxy(Players,{GetPlayers=function()return{me}end,GetPlayerFromCharacter=function(_,c)return c~=nil and c==over.Character and me or nil end,
PlayerAdded=signal(),PlayerRemoving=signal(),GetPlayerByUserId=function()return me end})
ServerGame=proxy(REAL,{GetService=function(_,n)if n=="DataStoreService"then return DS elseif n=="Players"then return PlayersServer end return REAL:GetService(n)end,BindToClose=function()end})
local MODS={}
MODS.Motors=function(game,script,require) return (function()

local M={
{name="VETRA",title="VOLARYN",series="COAST 16",kind="1.6 I4 VVT   /   FWD   /   5 MT",color=5,asset="civic",id="kanzo",price=0,top=218,accel=35,grip=.97,slide=1.08,
red=8400,tone=1.25,gears={58,92,128,166,212},rim=1.01,rad=1.10,track=2.64,axle=4.72,
belly=.50,accent=0xFFBB32,
hull={{-8.36,2.61,1.56,1.63},{-7.77,3.32,1.91,2.06},{-6.42,3.69,2.28,2.55},{-4.62,3.73,2.54,2.98},{-3.10,3.55,2.78,2.86},{-1.6,3.47,2.83,2.75},{1.45,3.49,2.9,2.78},{3.47,3.79,3.06,3.12},{4.62,3.84,3.16,3.19},{6.77,3.74,2.97,3.01},{7.78,3.48,2.88,2.89},{8.01,3.14,2.79,2.77}},
roof={{-3.85,2.59,2.98},{-2.85,3.14,2.81},{-.74,4.14,2.39},{.04,4.28,2.32},{1.59,4.26,2.29},{2.25,4.12,2.33},{4.34,3.43,2.63},{5.11,3.09,2.65}},
eye=3.55,seat=.91,spokes=5},
{name="ORBIT",title="TARVELL",series="CIRRUS GTR",kind="4.0 V8   /   RWD   /   6 SEQ",color=2,asset="e46",id="braunhof",price=45000,top=288,accel=47,grip=1.05,slide=1.02,
red=8300,tone=1.02,gears={72,118,165,210,252,288},rim=.95,rad=1.077,track=2.648,axle=4.571,
belly=.48,accent=0xEB3843,
hull={{-8.35,2.97,2.37,2.25},{-7.93,3.27,2.55,2.46},{-6.6,3.40,2.75,2.78},{-4.74,3.57,2.93,3.02},{-2.92,3.39,3,2.89},{-1.75,3.29,3.07,2.88},{1.68,3.29,3.11,2.93},{3.66,3.53,3.15,3.07},{4.74,3.58,3.15,3.15},{6.54,3.41,3.11,3.08},{7.96,3.31,3.01,2.96},{8.28,3.04,2.9,2.81}},
roof={{-2.79,2.95,2.99},{-2.14,3.58,2.77},{-.47,4.74,2.44},{.18,4.9,2.41},{2.56,4.86,2.39},{3.14,4.72,2.42},{5.12,3.49,2.74},{5.65,3.11,2.79}},
eye=3.63,seat=.29,spokes=6},
{name="LYNX",title="DUSKETT",series="FURY 62",kind="6.2 V8 SC   /   RWD   /   8 AT",color=4,asset="challenger",id="rampart",price=65000,top=305,accel=53,grip=.96,slide=1.3,
red=6300,tone=.70,gears={66,108,150,186,224,258,286,305},rim=1.03,rad=1.343,track=2.962,axle=5.257,
belly=.58,accent=0xD6EA49,
hull={{-8.88,2.41,2.09,2.02},{-8.52,3.08,2.29,2.28},{-7.23,3.54,2.72,2.69},{-4.98,3.65,3.03,3.09},{-3.12,3.50,3.18,3.04},{-1.5,3.4,3.2,2.95},{2.14,3.39,3.16,2.95},{3.66,3.69,3.19,3.22},{4.98,3.77,3.23,3.28},{6.66,3.61,3.04,3.16},{7.73,3.4,2.95,2.96},{8.08,2.97,2.87,2.79}},
roof={{-2.54,3.10,2.94},{-1.82,3.69,2.81},{-.06,4.67,2.39},{.80,4.83,2.35},{2.07,4.82,2.33},{2.88,4.62,2.43},{5.09,3.58,2.84},{6.26,3.04,2.84}},
eye=4.03,seat=1.71,spokes=9},
{name="NORD",title="AUREVIK",series="VÉLOCE 30",kind="3.0 F6 BITURBO   /   RWD   /   7 DCT",color=6,asset="porsche911",id="zuffen",price=140000,top=322,accel=60,grip=1.12,slide=.96,
red=7500,tone=1.08,gears={78,128,176,218,262,296,322},rim=1.02,rad=1.22,track=2.69,axle=4.36,
belly=.45,accent=0xFF7836,
hull={{-7.87,3.05,3.46,3.4},{-7.42,3.42,3.76,3.66},{-6.51,3.51,3.86,3.85},{-4.86,3.65,3.94,3.92},{-3.28,3.53,4.01,3.94},{-2.15,3.46,4,3.84},{1.94,3.46,4,3.84},{3.37,3.56,4,3.92},{4.86,3.67,4.03,3.94},{6.67,3.52,3.97,3.87},{7.76,3.41,3.9,3.77},{8.06,3.14,3.81,3.71}},
roof={{-3.12,3.86,3.18},{-2.70,4.6,3.07},{-1.53,6.19,2.93},{-1.1,6.33,2.91},{6.77,6.34,2.92},{7.15,6.23,2.94},{7.74,4.52,3.06},{7.83,3.76,3.11}},
eye=3.45,seat=1.36,spokes=10}
}
local function like(i,t)
local base=M[i]
for k,v in pairs(base)do if t[k]==nil then t[k]=v end end
t.like=base.name
return t
end
table.insert(M,like(3,{name="GELANDE",title="VALKERN",series="GELÄNDE 63",kind="4.0 V8 BITURBO   /   AWD   /   9 AT",color=7,asset="gclass",id="gelande",price=175000,
top=240,accel=44,grip=.98,slide=.95,red=6500,tone=.82,gears={44,78,110,140,168,194,214,230,240},rim=1.0,rad=1.465,track=2.723,axle=4.902,belly=.9,eye=4.6,seat=.9,spokes=5,accent=0xC8CDD2}))
table.insert(M,like(3,{name="SOVEREIGN",title="ALDERMONT",series="SILVER SHADE",kind="6.75 V12   /   RWD   /   8 AT",color=7,asset="wraith",id="sovereign",price=320000,
top=292,accel=50,grip=1.02,slide=1.0,red=5600,tone=.66,gears={58,96,134,170,204,236,266,292},rim=1.0,rad=1.389,track=2.799,axle=5.501,belly=.62,eye=4.0,seat=1.0,spokes=7,accent=0xE6E9EE}))
table.insert(M,like(2,{name="COUPE",title="MIRAVO",series="GT 38",kind="3.8 V6 BITURBO   /   RWD   /   8 DCT",color=5,asset="coupe",id="miravo",price=95000,
top=306,accel=55,grip=1.09,slide=1.0,red=7600,tone=.98,gears={62,98,136,174,210,246,280,306},rim=1.0,rad=1.296,track=2.869,axle=5.042,belly=.45,eye=3.7,seat=.4,spokes=5,accent=0xE8542C}))
table.insert(M,like(3,{name="IRON",title="IRONVALE",series="GT 1969",kind="7.0 V8   /   RWD   /   4 MT",color=3,asset="iron",id="ironvale",price=38000,
top=238,accel=46,grip=.9,slide=1.34,red=6200,tone=.76,gears={74,128,184,238},rim=1.0,rad=1.166,track=2.7,axle=4.884,belly=.55,eye=3.55,seat=.6,spokes=5,accent=0xC87A3C}))
table.insert(M,like(4,{name="SABA",title="SABA",series="V12 ’95",kind="6.0 V12   /   AWD   /   6 MT",color=4,asset="saba",id="saba",price=260000,mass=1580,
top=328,accel=59,grip=1.13,slide=0.97,red=8200,tone=1.12,gears={66,112,164,216,272,328},rim=1.0,rad=1.236,track=2.805,axle=4.902,belly=.5,eye=3.0,seat=0.2,spokes=5,accent=0xE8B21A}))
table.insert(M,like(3,{name="PHOENIX",title="PHOENIX",series="455 HO",kind="7.5 V8   /   RWD   /   4 MT",color=5,asset="phoenix",id="phoenix",price=56000,mass=1720,
top=262,accel=49,grip=0.93,slide=1.36,red=5800,tone=0.72,gears={52,89,131,173,217,262},rim=1.0,rad=1.12,track=2.976,axle=4.764,belly=.5,eye=3.5,seat=1.0,spokes=5,accent=0xD41F42}))
table.insert(M,like(2,{name="ASTI",title="ASTI",series="STRADALE HF",kind="2.0 I4 TURBO   /   AWD   /   5 MT",color=5,asset="asti",id="asti",price=42000,mass=1300,
top=236,accel=47,grip=1.07,slide=1.06,red=7200,tone=1.2,gears={47,80,118,156,196,236},rim=1.0,rad=1.109,track=2.704,axle=4.682,belly=.5,eye=3.9,seat=0.5,spokes=8,accent=0xE8D9C6}))
table.insert(M,like(2,{name="TOZZO",title="TOZZO",series="ALTEA 98",kind="3.0 I6   /   RWD   /   6 MT",color=6,asset="tozzo",id="tozzo",price=34000,mass=1420,
top=248,accel=43,grip=1.02,slide=1.22,red=7800,tone=1.06,gears={50,84,124,164,206,248},rim=1.0,rad=1.085,track=2.553,axle=4.634,belly=.5,eye=3.7,seat=0.6,spokes=6,accent=0xD9E2D0}))
table.insert(M,like(2,{name="KIRI",title="KIRI",series="RACEMOD",kind="2.2 I4 TURBO   /   FWD   /   6 SEQ",color=2,asset="kirir",id="kiri",price=52000,mass=1240,
top=272,accel=50,grip=1.1,slide=1.02,red=8600,tone=1.28,gears={54,92,136,180,226,272},rim=1.0,rad=1.111,track=2.793,axle=4.588,belly=.5,eye=3.6,seat=0.6,spokes=8,accent=0x2358C4}))
table.insert(M,like(3,{name="ROD",title="NORWELL",series="HOT ROD 33",kind="5.7 V8   /   RWD   /   3 AT",color=4,asset="rod",id="rod",price=72000,mass=1250,
top=228,accel=56,grip=0.88,slide=1.42,red=6000,tone=0.74,gears={46,78,114,150,189,228},rim=1.0,rad=1.132,track=2.708,axle=5.276,belly=.5,eye=4.1,seat=1.3,spokes=5,accent=0xE09A12}))
table.insert(M,like(3,{name="CANYON",title="CANYON",series="CUSTOM 75",kind="7.4 V8   /   RWD   /   3 AT",color=3,asset="canyon",id="canyon",price=29000,mass=1980,
top=214,accel=38,grip=0.86,slide=1.35,red=5400,tone=0.68,gears={43,73,107,141,178,214},rim=1.0,rad=1.214,track=2.526,axle=5.117,belly=.5,eye=4.1,seat=0.8,spokes=5,accent=0x8FD4C4}))
table.insert(M,like(1,{name="ZHIGA",title="ЖИГАРЬ",series="2107 GT",kind="1.7 I4   /   RWD   /   5 MT",color=7,asset="zhiga",id="zhiga",price=7000,mass=1060,
top=196,accel=34,grip=0.9,slide=1.4,red=6800,tone=1.22,gears={39,67,98,129,163,196},rim=1.0,rad=1.067,track=2.704,axle=4.693,belly=.5,eye=4.0,seat=0.7,spokes=5,accent=0xB8322A}))
table.insert(M,like(2,{name="KAVERIA",title="KAVERIA",series="GRAN COUPÉ",kind="4.4 V8 BITURBO   /   AWD   /   8 AT",color=2,asset="kaveria",id="kaveria",price=110000,mass=1880,class=1,
top=305,accel=55,grip=1.08,slide=1.02,red=7000,tone=.88,gears={54,90,130,172,214,250,280,305},rad=1.166,track=2.675,axle=5.005,belly=.42,eye=3.6,seat=.6,spokes=5,accent=0x4F8BD8}))
table.insert(M,like(3,{name="VANTOR",title="VANTOR",series="SPORT V8",kind="4.4 V8 BITURBO   /   AWD   /   8 AT",color=11,asset="vantor",id="vantor",price=160000,mass=2430,class=3,
top=264,accel=46,grip=1.0,slide=.94,red=6600,tone=.8,gears={46,80,116,150,186,216,242,264},rad=1.392,track=3.028,axle=5.249,belly=.85,eye=4.65,seat=.5,spokes=5,accent=0xC8D2C4}))
table.insert(M,like(4,{name="AERVELTO",title="AERVELTO",series="GT8 E",kind="920 Л.С. ЭЛЕКТРО   /   AWD   /   2 СТУПЕНИ",color=6,asset="aervelto",id="aervelto",price=210000,mass=2080,class=2,
top=314,accel=67,grip=1.14,slide=.94,red=9000,tone=1.5,gears={150,314},rad=1.259,track=2.964,axle=5.091,belly=.42,eye=3.45,seat=.5,spokes=5,accent=0x38C8FF,electric=true}))
table.insert(M,like(3,{name="TORVANE",title="TORVANE",series="S-650",kind="4.0 V8 BITURBO   /   AWD   /   8 AT",color=4,asset="torvane",id="torvane",price=260000,mass=2190,class=3,
top=305,accel=57,grip=1.06,slide=.98,red=6900,tone=.9,gears={52,88,128,168,208,244,276,305},rad=1.357,track=2.942,axle=5.136,belly=.7,eye=4.1,seat=.3,spokes=5,accent=0xE8A60C}))
table.insert(M,like(4,{name="VALOR",title="VALOR",series="PROIETTILE",kind="4.7 V12   /   RWD   /   5 MT",color=5,asset="valor",id="valor",price=290000,mass=1240,class=2,
top=288,accel=54,grip=1.0,slide=1.26,red=7800,tone=1.1,gears={72,120,172,230,288},rad=1.317,track=2.624,axle=4.432,belly=.42,eye=3.15,seat=1.2,spokes=8,accent=0xB31B1B}))
table.insert(M,like(3,{name="REGENT",title="ALDERMONT",series="REGENT",kind="6.6 V12 BITURBO   /   RWD   /   8 AT",color=9,asset="regent",id="regent",price=380000,mass=2560,class=3,
top=268,accel=50,grip=1.02,slide=.98,red=5600,tone=.62,gears={48,82,118,154,188,218,246,268},rad=1.283,track=2.863,axle=5.678,belly=.55,eye=4.05,seat=.8,spokes=7,accent=0xE6E9EE}))
table.insert(M,like(4,{name="SERAFINA",title="SERAFINA",series="6C",kind="6.0 V12   /   RWD   /   7 SEQ",color=11,asset="serafina",id="serafina",price=450000,mass=1390,class=2,
top=338,accel=71,grip=1.24,slide=.98,red=8900,tone=1.16,gears={82,134,186,232,274,308,338},rad=1.322,track=3.269,axle=5.07,belly=.36,eye=3.2,seat=.2,spokes=5,accent=0x1F9A5A}))
table.insert(M,like(3,{name="SPECTRA",title="ARIVELLE",series="SPECTRA GT",kind="7.0 V12 ГИБРИД   /   AWD   /   9 AT",color=10,asset="spectra",id="spectra",price=520000,mass=2240,class=3,
top=320,accel=64,grip=1.12,slide=.98,red=6400,tone=.7,gears={50,84,120,158,196,232,266,296,320},rad=1.335,track=2.898,axle=5.552,belly=.5,eye=3.75,seat=1.7,spokes=6,accent=0xC9A25A}))
local class={ironvale=1,braunhof=1,rampart=1,miravo=1,zuffen=2,gelande=3,sovereign=3}
for _,m in ipairs(M)do m.class=m.class or class[m.id]end
for _,m in ipairs(M)do
local pay=({saba=16500,phoenix=6200,asti=5200,tozzo=4300,kiri=5800,rod=8400,canyon=3900,zhiga=1500})[m.id]
if pay then m.street,m.steal,m.hidden,m.fence=true,true,true,pay m.id="street_"..m.id m.kind=m.kind end
end
for k,m in pairs({VETRA=1160,ORBIT=1290,LYNX=1940,NORD=1520,GELANDE=2490,SOVEREIGN=2440,COUPE=1560,IRON=1680})do for _,s in ipairs(M)do if s.name==k then s.mass=m end end end
local street={
{"CAB","CROWN","CAB 46",0xF2B30C,"taxi",2.791,4.979,1.164,210,30},
{"SEDAN","MERIDIAN","LUMEN 1.8",0x9AA3AB,"corolla",2.63,4.681,1.138,200,28},
{"VAN","CORVANT","CARGO 3.5",0xDDE1E4,"sprinter",2.561,5.574,1.13,165,22},
{"BOX","HOLDT","DELIVERY 2.4",0xB79A64,"eurovan",2.939,5.467,1.283,150,20},
{"SALOON","GOURAMI","EXECUTIVE",0x2A2F38,"gourami",2.682,5.148,1.194,250,38},
{"PATROL","CROWN","INTERCEPTOR",0x101214,"police",2.747,4.901,1.146,240,40},
{"LT80","FAIRHEAVEN","LT 80",0x5E1A22,"lt80",2.513,4.56,1.043,185,26},
{"SW80","FAIRHEAVEN","WAGON 84",0x2F4A45,"sw80",2.513,4.56,1.042,178,24},
{"URBAN","URBAN","TEN 2.0",0xC8641C,"urban",2.503,4.667,1.139,195,29},
{"LB85","LIGHTBODY","4X4 85",0x22303C,"lb85",2.692,5.005,1.203,170,27},
{"CQ89","CONQUER","PICKUP 89",0xC9C4B4,"cq89",2.403,5.135,1.195,176,26},
{"CAB90","CROWN","CAB 90",0xF2B30C,"taxi90",2.635,4.875,1.09,205,29,2400,1750},
{"ALAMO","EL ALAMO","PICKUP 78",0x20242C,"alamo",2.648,5.021,1.096,206,33,4600,1700},
{"CARTER","CARTER","STS 98",0x3A3F48,"carter",2.676,4.834,1.15,232,35,5200,1780},
{"ILLINOIS","ILLINOIS","LX 90",0x6E7A84,"illinois",2.653,4.892,1.103,208,30,2800,1720},
{"MURPHY","MURPHY","SEDAN 92",0x53616E,"murphy",2.592,4.77,1.066,204,30,2700,1500},
{"KIRIS","KIRI","SEDAN 94",0x1F5F6E,"kiri",2.553,4.582,1.051,206,31,2900,1250},
{"SIALIA","SIALIA","WAGON 68",0xB5302C,"sialia",2.224,4.395,0.999,172,26,6400,1080},
{"TRINITY","TRINITY","V-SPORT 03",0xAEB9C2,"trinity",2.543,4.74,1.087,252,40,7200,1650},
{"NEGOT","NEGOTIATOR","ROYAL 80",0x1E5A3C,"negot",2.686,4.747,1.108,188,27,3400,1700},
{"CHAPMAN","CHAPMAN","EIGHT 73",0x7A3A2C,"chapman",2.525,4.861,1.052,196,30,4200,1900},
{"ACE","ACE","CITY 11",0xE8B62A,"ace",2.711,4.63,1.146,186,28,3100,1120},
{"AMBUL","SHVAN","AMBULANCE",0xF4F4F0,"ambul",3.067,5.808,1.297,188,28,8800,2600},
{"TRAVEL","SHVAN","TRAVELLER 92",0xA82C30,"travel",3.0,5.504,1.229,182,26,3900,2300},
{"LCT","LCT 3000","BOX TRUCK",0xECECE8,"lct",3.075,5.686,1.215,150,20,5600,3900},
{"POLICE","MURPHY","INTERCEPTOR",0x101214,"police97",2.626,4.816,1.065,262,45,9500,1750},
}
for _,c in ipairs(street)do
local top=c[9]
local gears={}
for j,f in ipairs({.2,.36,.52,.68,.84,1})do gears[j]=math.floor(top*f)end
table.insert(M,like(2,{name=c[1],title=c[2],series=c[3],mass=c[12]or({VAN=2600,BOX=2300,LB85=1900,CQ89=1850,SW80=1650})[c[1]]or 1600,kind="МАШИНА С УЛИЦЫ",
street=true,steal=true,fence=c[11]or({CAB=2300,SEDAN=2600,VAN=3800,BOX=3600,SALOON=6200,PATROL=8800,LT80=3300,SW80=3900,URBAN=3500,LB85=4900,CQ89=4100})[c[1]],color=1,paint=c[4],asset=c[5],id="street_"..c[5],price=9000,hidden=true,
top=top,accel=c[10],grip=.95,slide=1.05,red=6000,tone=.9,gears=gears,rad=c[8],track=c[6],axle=c[7],belly=.6,eye=4.1,seat=.9}))
end
for _,m in ipairs(M)do if m.street then m.price=0 end end
for _,m in ipairs(M)do if not m.street and(m.price or 0)>=20000 and(m.price or 0)<110000 then m.steal=true end end 
return M

end)() end
MODS.Region=function(game,script,require) return (function()

local R={roads={},cells={},edges={},routes={},town={},names={"ПАРК-АВЕНЮ","КРОССТАУН","БРОДВЕЙ","КОЛЬЦО МИДТАУНА","ПЯТАЯ АВЕНЮ"}}
local sin,cos,sqrt,clamp=math.sin,math.cos,math.sqrt,math.clamp
local sidearms={pistol=true,makarov=true,m1911=true,prism=true,snub=true}
function R.holdUp(tool,bank)
if not tool or not tool:IsA("Tool")then return false end
local kind=tool:GetAttribute("Kind")
if not sidearms[kind]and not(bank and kind and kind~="grenade"and not tool:GetAttribute("Melee")and not tool:GetAttribute("Taser")and tool:GetAttribute("Damage"))then
return false
end
return(tool:GetAttribute("Rounds")or 0)>0 and not tool:GetAttribute("LoadingUntil")
end
function R.damagePlayer(player,h,damage,from) 
if not h or h.Health<=0 or not(damage>0)then return end
if h.Parent and h.Parent:FindFirstChildOfClass("ForceField")then return end
player:SetAttribute("HurtFrom",from)player:SetAttribute("HurtN",(player:GetAttribute("HurtN")or 0)%1e6+1)
local armor=player:GetAttribute("Armor")or 0
local absorbed=math.min(armor,damage)
if absorbed>0 then player:SetAttribute("Armor",armor-absorbed)end
if damage>absorbed then h:TakeDamage(damage-absorbed)end
end
local function cell(x,z)return math.floor(x/160)*1000+math.floor(z/160)end
local function segment(a,b,kind,width,s)
local x,z=b.x-a.x,b.z-a.z
local len=sqrt(x*x+z*z)
local e={a=a,b=b,dx=x/len,dz=z/len,len=len,grade=(b.y-a.y)/len,s=s,w=width,k=kind}
R.edges[#R.edges+1]=e
for i=math.floor((math.min(a.x,b.x)-78)/160),math.floor((math.max(a.x,b.x)+78)/160)do
for j=math.floor((math.min(a.z,b.z)-78)/160),math.floor((math.max(a.z,b.z)+78)/160)do
local n=i*1000+j
R.cells[n]=R.cells[n]or{}
table.insert(R.cells[n],e)
end
end
return e
end
function R.near(x,z)
local best,min,along,nx,nz=nil,1e15,0,0,0
for _,e in ipairs(R.cells[cell(x,z)]or{})do
local u,v=x-e.a.x,z-e.a.z
local t=clamp(u*e.dx+v*e.dz,0,e.len)
local ox,oz=u-t*e.dx,v-t*e.dz
local d=ox*ox+oz*oz
if d<min then min,best,along,nx,nz=d,e,t,ox,oz end
end
if not best then return nil end
return best,sqrt(min),along,nx,nz
end
local function addRoute(control,kind,step)
local points,edges={},{}
local function knot(i)
local p=control[i]
if p then return p end
if kind==3 then return i<1 and control[#control-1]or control[2]end
local u,v
if i<1 then u,v=control[1],control[2]else u,v=control[#control],control[#control-1]end
return{u[1]*2-v[1],u[2]*2-v[2],u[3]*2-v[3]}
end
for i=1,#control-1 do
local a,b,c,d=knot(i-1),knot(i),knot(i+1),knot(i+2)
local count=math.ceil(sqrt((c[1]-b[1])^2+(c[2]-b[2])^2)/(i<=2 and kind==1 and 120 or step))
for j=0,count-1 do
local t=j/count
local function f(k)
return b[k]+.5*t*(c[k]-a[k]+t*(2*a[k]-5*b[k]+4*c[k]-d[k]+t*(3*(b[k]-c[k])+d[k]-a[k])))
end
points[#points+1]={x=f(1),z=f(2),y=f(3),post=i}
end
end
local tail=control[#control]
points[#points+1]={x=tail[1],z=tail[2],y=tail[3],post=#control}
local dist=0
for i,p in ipairs(points)do
p.s=dist
local a,b=points[math.max(1,i-1)],points[math.min(#points,i+1)]
local len=sqrt((b.x-a.x)^2+(b.z-a.z)^2)
p.fx,p.fz=(b.x-a.x)/len,(b.z-a.z)/len
if i<#points then
local width=kind==1 and(36-11*clamp((dist-2800)/900,0,1))or 29
local e=segment(p,points[i+1],kind,width,dist)
edges[i]=e
dist=dist+e.len
end
end
local route={nodes=points,segs=edges,len=dist}
R.roads[kind]=route
return route
end
function R.sample(route,s,offset)
s=clamp(s,0,route.len)
local low,hi=1,#route.segs
while low<hi do
local i=math.floor((low+hi+1)/2)
if route.segs[i].s<=s then low=i else hi=i-1 end
end
local e=route.segs[low]
local t=(s-e.s)/e.len
local dx=e.a.fx*(1-t)+e.b.fx*t
local dz=e.a.fz*(1-t)+e.b.fz*t
return e.a.x+e.dx*(s-e.s)-dz*offset,e.a.y+(s-e.s)*e.grade,e.a.z+e.dz*(s-e.s)+dx*offset,math.atan2(dx,-dz),e.grade,e
end
local function pin(x,y,z,yaw)return{x=x,y=y,z=z,yaw=yaw}end
R.origin=-9400
local ny={
{-1180,445},{-350,445},{680,445},{1620,445},{2210,445},{2520,510},{2710,760},
{2730,1350},{2770,2090},{2780,2870},{2600,3220},{2200,3370},{1300,3370},{0,3370},
{-1350,3370},{-2320,3370},{-2630,3190},{-2770,2810},{-2770,2120},{-2770,1350},
{-2770,710},{-2650,290},{-2360,64},{-1960,0},{-1300,0},{-500,0},{390,0},{980,0},
{1260,-105},{1310,-440},{1310,-1000},{1190,-1270},{900,-1390},{400,-1350},
{-130,-1200},{-640,-1290},{-1170,-1290},{-1450,-1120},{-1510,-780},{-1510,-340},
{-1510,0},{-1450,300},{-1180,445}}
for _,p in ipairs(ny)do p[1]=p[1]+R.origin p[3]=0 end
local loop=addRoute(ny,3,96)
local function newYork()
local c={start=pin(R.sample(loop,78,10)),gates={},target=155}
for st=320,loop.len-200,275 do table.insert(c.gates,pin(R.sample(loop,st,0)))end
table.insert(c.gates,pin(R.sample(loop,loop.len-45,0)))
R.routes[4]=c c.loop=true
for _,e in ipairs(loop.segs)do
local k=e.a.post
e.w=(k>=6 and k<=22)and 38 or(k>=31 and k<=37)and 23 or 32
e.zone=k<=5 and "BILLIONAIRES’ ROW"or k<=11 and "FDR DRIVE"or k<=16 and "MIDTOWN  •  42 ST"
or k<=23 and "WEST SIDE HWY"or k<=28 and "CENTRAL PARK S"
or k<=30 and "FIFTH AVENUE"or k<=37 and "CENTRAL PARK"or "CENTRAL PARK W"
end
end
newYork()
for _,x in ipairs({-640,170,810})do
local e=segment({x=x+R.origin,y=0,z=0},{x=x+R.origin,y=0,z=445},4,24,0)
e.zone="MIDTOWN"e.cross=true
end
R.links={}
local function road(x,z,u,w,name,width,bridge)
local e=segment({x=R.origin+x,z=z,y=0},{x=R.origin+u,z=w,y=0},4,width or 27,0)
e.zone=name e.bridge=bridge
R.links[#R.links+1]=e
end
for _,a in ipairs({{-2010,"WEST SIDE"},{-640,"SIXTH AVENUE"},{170,"FIFTH AVENUE"},{810,"MADISON AVENUE"},{1200,"PARK AVENUE"},{1840,"THIRD AVENUE"}})do
road(a[1],a[1]==-2010 and 0 or 445,a[1],4250,a[2])
end
for _,a in ipairs({{1100,"ROCKEFELLER PLAZA"},{1850,"TIMES SQUARE"},{2600,"MIDTOWN"},{4250,"34 ST   •   EMPIRE STATE"}})do
road(a[1]==4250 and -2010 or -2760,a[1],a[1]==4250 and 1840 or 2750,a[1],a[2],28)
end
road(-1380,1100,-1380,2600,"BROADWAY",31)
road(-1380,2600,-1380,4250,"BROADWAY",27)
for _,e in ipairs(R.edges)do e.curb=e.k==4 and(e.w>=31 and 31 or 17.5)or e.w end
R.blocks={{-2790,-1500,-1558,-44},{-2790,-44,-2590,156},{-2790,156,-2710,308},{-2790,308,-2758,428},{-2790,428,-2774,484},{-2790,484,-2782,516},{-2790,2972,-2782,4500},{-2782,3004,-2774,4500},{-2774,428,-2766,452},{-2774,3028,-2766,4500},{-2766,3052,-2758,4500},{-2758,308,-2734,364},{-2758,364,-2750,404},{-2758,3068,-2750,4500},{-2750,364,-2742,380},{-2750,3092,-2742,4500},{-2742,3108,-2734,4500},{-2734,308,-2726,340},{-2734,788,-2027.5,1068},{-2734,2396,-2027.5,2582.5},{-2734,2617.5,-2027.5,2740},{-2734,3124,-2726,4500},{-2726,308,-2718,324},{-2726,700,-2027.5,788},{-2726,1068,-2027.5,1082.5},{-2726,1117.5,-2027.5,1832.5},{-2726,1867.5,-2027.5,2396},{-2726,2740,-2027.5,2812},{-2726,3140,-2718,4500},{-2718,644,-2027.5,700},{-2718,2812,-2027.5,2868},{-2718,3148,-2710,4500},{-2710,156,-2662,236},{-2710,236,-2686,268},{-2710,268,-2702,292},{-2710,596,-2027.5,644},{-2710,2868,-2027.5,2908},{-2710,3164,-2702,4500},{-2702,268,-2694,276},{-2702,548,-2027.5,596},{-2702,2908,-2027.5,2940},{-2702,3172,-2694,4500},{-2694,516,-2027.5,548},{-2694,2940,-2027.5,2972},{-2694,3188,-2686,4500},{-2686,236,-2678,252},{-2686,484,-2027.5,516},{-2686,2972,-2027.5,2996},{-2686,3196,-2678,4500},{-2678,236,-2670,244},{-2678,460,-2027.5,484},{-2678,2996,-2027.5,3012},{-2678,3212,-2670,4500},{-2670,436,-2027.5,460},{-2670,3012,-2027.5,3036},{-2670,3220,-2662,4500},{-2662,156,-2630,196},{-2662,196,-2646,212},{-2662,212,-2654,220},{-2662,412.1,-2027.5,436},{-2662,3036,-2027.5,3052},{-2662,3228,-2654,4500},{-2654,396,-2027.5,412.1},{-2654,3052,-2027.5,3068},{-2654,3244,-2646,4500},{-2646,196,-2638,204},{-2646,372,-2027.5,396},{-2646,3068,-2027.5,3084},{-2646,3252,-2638,4500},{-2638,356,-2027.5,372},{-2638,3084,-2027.5,3100},{-2638,3260,-2630,4500},{-2630,156,-2606,172},{-2630,172,-2622,180},{-2630,348,-2027.5,356},{-2630,3100,-2027.5,3116},{-2630,3268,-2622,4500},{-2622,332,-2027.5,348},{-2622,3116,-2027.5,3124},{-2622,3284,-2614,4500},{-2614,316,-2027.5,332},{-2614,3124,-2027.5,3140},{-2614,3292,-2606,4500},{-2606,156,-2598,164},{-2606,308,-2027.5,316},{-2606,3140,-2027.5,3148},{-2606,3300,-2598,4500},{-2598,292,-2027.5,308},{-2598,3148,-2027.5,3156},{-2598,3308,-2590,4500},{-2590,-44,-2350,20},{-2590,20,-2478,76},{-2590,76,-2542,116},{-2590,116,-2574,140},{-2590,140,-2582,148},{-2590,284,-2027.5,292},{-2590,3156,-2027.5,3172},{-2590,3316,-2582,4500},{-2582,276,-2027.5,284},{-2582,3172,-2027.5,3180},{-2582,3324,-2574,4500},{-2574,116,-2566,132},{-2574,268,-2027.5,276},{-2574,3180,-2027.5,3188},{-2574,3332,-2558,4500},{-2566,116,-2558,124},{-2566,252,-2027.5,268},{-2566,3188,-2027.5,3196},{-2558,244,-2027.5,252},{-2558,3196,-2027.5,3212},{-2558,3348,-2534,4500},{-2550,236,-2027.5,244},{-2550,3212,-2027.5,3220},{-2542,76,-2518,100},{-2542,100,-2534,108},{-2542,228,-2027.5,236},{-2542,3220,-2027.5,3228},{-2534,3228,-2027.5,3236},{-2534,3356,-2518,4500},{-2526,220,-2027.5,228},{-2526,3236,-2027.5,3244},{-2518,76,-2494,84},{-2518,84,-2510,92},{-2518,212,-2027.5,220},{-2518,3244,-2027.5,3252},{-2518,3364,-2502,4500},{-2510,204,-2027.5,212},{-2510,3252,-2027.5,3260},{-2502,196,-2027.5,204},{-2502,3260,-2027.5,3268},{-2502,3372,-2486,4500},{-2494,188,-2027.5,196},{-2486,3268,-2027.5,3276},{-2486,3380,-2470,4500},{-2478,20,-2422,44},{-2478,44,-2454,60},{-2478,60,-2470,68},{-2478,180,-2027.5,188},{-2470,172,-2027.5,180},{-2470,3276,-2027.5,3284},{-2470,3388,-2438,4500},{-2454,44,-2438,52},{-2454,164,-2027.5,172},{-2454,3284,-2027.5,3292},{-2446,156,-2027.5,164},{-2438,3292,-2027.5,3300},{-2438,3396,-2398,4500},{-2430,148,-2027.5,156},{-2422,20,-2382,28},{-2422,28,-2398,32.9},{-2414,140,-2027.5,148},{-2406,3300,-2027.5,3308},{-2398,132,-2027.5,140},{-2398,3402.9,-2366,4500},{-2382,124,-2027.5,132},{-2366,116,-2027.5,124},{-2366,3308,-2027.5,3316},{-2366,3412,-2326,4500},{-2350,-44,-2166,-20},{-2350,-20,-2262,-4},{-2350,-4,-2326,12},{-2350,108,-2027.5,116},{-2334,100,-2027.5,108},{-2334,3316,-2027.5,3324},{-2326,-4,-2302,4},{-2326,92,-2027.5,100},{-2326,3420,-2238,4500},{-2302,84,-2027.5,92},{-2286,76,-2027.5,84},{-2278,3324,-2027.5,3332},{-2262,-20,-2230,-12},{-2246,68,-2027.5,76},{-2238,3428,-2027.5,4500},{-2214,60,-2027.5,68},{-2214,3332,-2027.5,3337.1},{-2166,-44,-2014,-32.9},{-2166,-32.9,-2086,-28},{-2158,52,-2027.5,60},{-2078,44,-2027.5,52},{-2027.5,4267.5,2786,4500},{-1992.5,44,-1550,1082.5},{-1992.5,1117.5,-1411,1832.5},{-1992.5,1867.5,-1411,2582.5},{-1992.5,2617.5,-1406,3332},{-1992.5,3332,-1814,3337.1},{-1992.5,3428,-1397.5,4232.5},{-1886,32.9,-1582,44},{-1774,3420,-1397.5,3428},{-1702,3332,-1678,3337.1},{-1614,3412,-1397.5,3420},{-1558,-1500,-1438,-1180},{-1558,-1180,-1526,-1012},{-1558,-1012,-1550,-644},{-1558,-588,-1550,-92},{-1558,-76,-1550,-44},{-1550,-1012,-1542,-852},{-1550,60,-1542,1082.5},{-1542,-1012,-1534,-964},{-1542,156,-1534,1082.5},{-1534,204,-1526,1082.5},{-1526,-1180,-1502,-1092},{-1526,-1092,-1518,-1052},{-1526,236,-1518,1082.5},{-1518,-1092,-1510,-1076},{-1518,260,-1510,1082.5},{-1510,276,-1502,1082.5},{-1502,-1180,-1462,-1156},{-1502,-1156,-1486,-1132},{-1502,-1132,-1494,-1116},{-1502,292,-1494,1082.5},{-1494,308,-1486,1082.5},{-1486,-1156,-1478,-1148},{-1486,324,-1478,1082.5},{-1478,-692,-1438,-580},{-1478,-140,-1438,-76},{-1478,340,-1470,1082.5},{-1470,-844,-1438,-692},{-1470,-580,-1438,-140},{-1470,-76,-1438,-44},{-1470,44,-657.5,52},{-1470,348,-1462,1082.5},{-1462,-1180,-1454,-1164},{-1462,-956,-1438,-844},{-1462,52,-657.5,148},{-1462,356,-1454,1082.5},{-1454,-1180,-1446,-1172},{-1454,-1004,-1438,-956},{-1454,148,-657.5,188},{-1454,364,-1446,1082.5},{-1446,-1036,-1438,-1004},{-1446,188,-657.5,220},{-1446,380,-1438,1082.5},{-1438,220,-657.5,236},{-1438,388,-1422,1082.5},{-1430,236,-657.5,252},{-1422,32.9,-657.5,44},{-1422,252,-657.5,268},{-1422,404,-1406,1082.5},{-1411,268,-657.5,284},{-1406,284,-657.5,292},{-1406,412.1,-1397.5,1068},{-1406,2628,-1397.5,3332},{-1397.5,292,-657.5,308},{-1397.5,420,-1390,1068},{-1390,308,-657.5,316},{-1390,428,-1374,1068},{-1382,316,-657.5,324},{-1374,324,-657.5,332},{-1374,436,-1358,1068},{-1362.5,332,-657.5,340},{-1362.5,2628,-657.5,3324},{-1362.5,3412,-657.5,4232.5},{-1358,340,-657.5,348},{-1358,444,-1334,1076},{-1349,348,-657.5,356},{-1349,1076,-657.5,1082.5},{-1349,1117.5,-657.5,1832.5},{-1349,1867.5,-657.5,2582.5},{-1349,2617.5,-657.5,2628},{-1334,356,-657.5,364},{-1334,452,-1318,1076},{-1318,460,-1294,1076},{-1310,364,-657.5,372},{-1294,372,-657.5,380},{-1294,468,-1254,1076},{-1278,380,-657.5,388},{-1254,477.9,-1206,1076},{-1238,388,-657.5,396},{-1206,484,-1150,1076},{-1198,396,-657.5,404},{-1150,492,-657.5,1076},{-1142,404,-657.5,412.1},{-902,412.1,-734,420},{-718,484,-657.5,492},{-622.5,32.9,152.5,412.1},{-622.5,484,152.5,1082.5},{-622.5,1117.5,152.5,1832.5},{-622.5,1867.5,152.5,2582.5},{-622.5,2617.5,152.5,3324},{-622.5,3412,152.5,4232.5},{-438,477.9,152.5,484},{187.5,32.9,474,412.1},{187.5,477.9,792.5,1082.5},{187.5,1117.5,792.5,1832.5},{187.5,1867.5,792.5,2582.5},{187.5,2617.5,792.5,3324},{187.5,3412,792.5,4232.5},{474,44,792.5,412.1},{827.5,44,2786,404},{827.5,404,1698,412.1},{827.5,477.9,1182.5,1082.5},{827.5,1117.5,1182.5,1832.5},{827.5,1867.5,1182.5,2582.5},{827.5,2617.5,1182.5,3324},{827.5,3412,1182.5,4232.5},{978,32.9,1002,44},{1010,32.9,2786,44},{1042,28,2786,32.9},{1098,20,2786,28},{1130,12,2786,20},{1162,4,2786,12},{1182.5,-4,2786,4},{1202,-12,2786,-4},{1217.5,-20,2786,-12},{1217.5,477.9,1698,1082.5},{1217.5,1117.5,1822.5,1832.5},{1217.5,1867.5,1822.5,2582.5},{1217.5,2617.5,1822.5,3324},{1217.5,3412,1570,4232.5},{1234,-28,2786,-20},{1290,-1500,2786,-1180},{1290,-84,2786,-28},{1298,-1180,2786,-1164},{1298,-100,2786,-84},{1306,-1164,2786,-1140},{1306,-116,2786,-100},{1314,-1140,2786,-1116},{1314,-132,2786,-116},{1322,-1116,2786,-1084},{1322,-148,2786,-132},{1330,-1084,2786,-1044},{1330,-188,2786,-148},{1330,3324,1822.5,3332},{1338,-1044,2786,-1028},{1338,-236,2786,-188},{1346,-1028,2786,-1004},{1346,-436,2786,-236},{1354,-1004,2786,-908},{1354,-620,2786,-436},{1362,-908,2786,-620},{1570,3420,1746,4232.5},{1642,3332,1698,3337.1},{1698,484,1822.5,1082.5},{1746,3428,1822.5,4232.5},{1794,3332,1822.5,3337.1},{1857.5,484,2250,1082.5},{1857.5,1117.5,2682,1832.5},{1857.5,1867.5,2714,2582.5},{1857.5,2617.5,2562,3196},{1857.5,3196,2322,3308},{1857.5,3308,2154,3332},{1857.5,3332,2066,3337.1},{1857.5,3428,2786,4267.5},{1890,477.9,2146,484},{2090,3420,2786,3428},{2154,3308,2218,3324},{2202,3412,2786,3420},{2218,3308,2274,3316},{2250,492,2338,1082.5},{2258,404,2786,412.1},{2266,3402.9,2786,3412},{2314,3396,2786,3402.9},{2322,3196,2450,3268},{2322,3268,2386,3292},{2322,3292,2354,3300},{2338,500,2394,1082.5},{2346,412.1,2786,420},{2354,3388,2786,3396},{2386,3268,2410,3284},{2386,3380,2786,3388},{2394,508,2418,1082.5},{2410,420,2786,428},{2410,3268,2426,3276},{2418,516,2450,1082.5},{2418,3372,2786,3380},{2434,428,2786,436},{2442,3364,2786,3372},{2450,524,2466,1082.5},{2450,3196,2506,3236},{2450,3236,2466,3260},{2458,3356,2786,3364},{2466,436,2786,444},{2466,532,2482,1082.5},{2466,3236,2490,3244},{2466,3244,2474,3252},{2482,540,2490,1082.5},{2482,3348,2786,3356},{2490,444,2786,452},{2490,548,2498,1082.5},{2498,556,2506,1082.5},{2506,452,2786,460},{2506,564,2522,1082.5},{2506,3196,2530,3220},{2506,3220,2514,3228},{2506,3337.1,2786,3348},{2514,3332,2786,3337.1},{2522,460,2786,468},{2522,572,2530,1082.5},{2530,580,2546,1082.5},{2530,3196,2538,3212},{2530,3324,2786,3332},{2538,3196,2546,3204},{2538,3316,2786,3324},{2546,588,2554,1082.5},{2554,468,2786,477.9},{2554,596,2562,1082.5},{2554,3308,2786,3316},{2562,477.9,2786,484},{2562,604,2570,1082.5},{2562,2617.5,2698,3020},{2562,3020,2642,3116},{2562,3116,2602,3156},{2562,3156,2578,3180},{2562,3180,2570,3188},{2570,484,2786,492},{2570,612,2578,1082.5},{2570,3300,2786,3308},{2578,620,2586,1082.5},{2578,3156,2586,3172},{2578,3292,2786,3300},{2586,492,2786,500},{2586,628,2594,1082.5},{2586,3156,2594,3164},{2586,3284,2786,3292},{2594,500,2786,508},{2594,636,2602,1082.5},{2602,644,2610,1082.5},{2602,3116,2618,3140},{2602,3140,2610,3148},{2602,3276,2786,3284},{2610,508,2786,516},{2610,660,2618,1082.5},{2610,3268,2786,3276},{2618,516,2786,524},{2618,668,2626,1082.5},{2618,3116,2626,3132},{2618,3260,2786,3268},{2626,524,2786,532},{2626,684,2634,1082.5},{2626,3116,2634,3124},{2634,532,2786,540},{2634,700,2642,1082.5},{2634,3252,2786,3260},{2642,540,2786,548},{2642,724,2650,1082.5},{2642,3020,2666,3084},{2642,3084,2650,3100},{2642,3244,2786,3252},{2650,548,2786,556},{2650,740,2658,1082.5},{2650,3084,2658,3092},{2650,3236,2786,3244},{2658,556,2786,564},{2658,764,2666,1082.5},{2658,3228,2786,3236},{2666,564,2786,572},{2666,804,2674,1082.5},{2666,3020,2682,3052},{2666,3052,2674,3068},{2666,3220,2786,3228},{2674,572,2786,588},{2674,860,2682,1082.5},{2674,3212,2786,3220},{2682,588,2786,596},{2682,1388,2690,1832.5},{2682,3020,2690,3036},{2682,3204,2786,3212},{2690,596,2786,612},{2690,1540,2698,1832.5},{2690,3196,2786,3204},{2698,612,2786,620},{2698,1668,2706,1832.5},{2698,2617.5,2738,2860},{2698,2860,2722,2940},{2698,2940,2714,2972},{2698,2972,2706,2996},{2698,3188,2786,3196},{2706,620,2786,636},{2706,1804,2714,1832.5},{2706,3172,2786,3188},{2714,636,2786,644},{2714,1948,2722,2582.5},{2714,3164,2786,3172},{2722,644,2786,668},{2722,2140,2730,2582.5},{2722,2860,2730,2900},{2722,3156,2786,3164},{2730,668,2786,692},{2730,2316,2738,2582.5},{2730,3148,2786,3156},{2738,692,2786,708},{2738,2484,2746,2582.5},{2738,2617.5,2746,2788},{2738,3132,2786,3148},{2746,708,2786,732},{2746,3116,2786,3132},{2754,732,2786,764},{2754,3100,2786,3116},{2762,764,2786,812},{2762,3084,2786,3100},{2770,812,2786,924},{2770,1132,2786,1276},{2770,3076,2786,3084},{2778,924,2786,1132},{2778,1276,2786,1460},{2778,3052,2786,3076}}
R.kerbs={{-2027.5,44,-2027.5,1082.5},{-2027.5,1117.5,-2027.5,1832.5},{-2027.5,1867.5,-2027.5,2582.5},{-2027.5,2617.5,-2027.5,3337.1},{-2027.5,3428,-2027.5,4267.5},{-1992.5,44,-1992.5,1082.5},{-1992.5,1117.5,-1992.5,1832.5},{-1992.5,1867.5,-1992.5,2582.5},{-1992.5,2617.5,-1992.5,3337.1},{-1992.5,3428,-1992.5,4232.5},{-1411,1117.5,-1411,1832.5},{-1411,1867.5,-1411,2582.5},{-1406,1068,-1406,1082.5},{-1406,2617.5,-1406,2628},{-1397.5,2628,-1397.5,3332},{-1397.5,3412,-1397.5,4232.5},{-1362.5,2628,-1362.5,3324},{-1362.5,3412,-1362.5,4232.5},{-1358,1068,-1358,1076},{-1349,1076,-1349,1082.5},{-1349,1117.5,-1349,1832.5},{-1349,1867.5,-1349,2582.5},{-1349,2617.5,-1349,2628},{-657.5,32.9,-657.5,412.1},{-657.5,484,-657.5,1082.5},{-657.5,1117.5,-657.5,1832.5},{-657.5,1867.5,-657.5,2582.5},{-657.5,2617.5,-657.5,3324},{-657.5,3412,-657.5,4232.5},{-622.5,32.9,-622.5,412.1},{-622.5,484,-622.5,1082.5},{-622.5,1117.5,-622.5,1832.5},{-622.5,1867.5,-622.5,2582.5},{-622.5,2617.5,-622.5,3324},{-622.5,3412,-622.5,4232.5},{152.5,32.9,152.5,412.1},{152.5,477.9,152.5,1082.5},{152.5,1117.5,152.5,1832.5},{152.5,1867.5,152.5,2582.5},{152.5,2617.5,152.5,3324},{152.5,3412,152.5,4232.5},{187.5,32.9,187.5,412.1},{187.5,477.9,187.5,1082.5},{187.5,1117.5,187.5,1832.5},{187.5,1867.5,187.5,2582.5},{187.5,2617.5,187.5,3324},{187.5,3412,187.5,4232.5},{792.5,44,792.5,412.1},{792.5,477.9,792.5,1082.5},{792.5,1117.5,792.5,1832.5},{792.5,1867.5,792.5,2582.5},{792.5,2617.5,792.5,3324},{792.5,3412,792.5,4232.5},{827.5,44,827.5,412.1},{827.5,477.9,827.5,1082.5},{827.5,1117.5,827.5,1832.5},{827.5,1867.5,827.5,2582.5},{827.5,2617.5,827.5,3324},{827.5,3412,827.5,4232.5},{1182.5,477.9,1182.5,1082.5},{1182.5,1117.5,1182.5,1832.5},{1182.5,1867.5,1182.5,2582.5},{1182.5,2617.5,1182.5,3324},{1182.5,3412,1182.5,4232.5},{1217.5,477.9,1217.5,1082.5},{1217.5,1117.5,1217.5,1832.5},{1217.5,1867.5,1217.5,2582.5},{1217.5,2617.5,1217.5,3324},{1217.5,3412,1217.5,4232.5},{1822.5,484,1822.5,1082.5},{1822.5,1117.5,1822.5,1832.5},{1822.5,1867.5,1822.5,2582.5},{1822.5,2617.5,1822.5,3337.1},{1822.5,3428,1822.5,4232.5},{1857.5,484,1857.5,1082.5},{1857.5,1117.5,1857.5,1832.5},{1857.5,1867.5,1857.5,2582.5},{1857.5,2617.5,1857.5,3337.1},{1857.5,3428,1857.5,4267.5},{-1406,1068,-1358,1068},{-1358,1076,-1349,1076},{-2726,1082.5,-2027.5,1082.5},{-1992.5,1082.5,-1406,1082.5},{-1349,1082.5,-657.5,1082.5},{-622.5,1082.5,152.5,1082.5},{187.5,1082.5,792.5,1082.5},{827.5,1082.5,1182.5,1082.5},{1217.5,1082.5,1822.5,1082.5},{1857.5,1082.5,2682,1082.5},{-2726,1117.5,-2027.5,1117.5},{-1992.5,1117.5,-1411,1117.5},{-1349,1117.5,-657.5,1117.5},{-622.5,1117.5,152.5,1117.5},{187.5,1117.5,792.5,1117.5},{827.5,1117.5,1182.5,1117.5},{1217.5,1117.5,1822.5,1117.5},{1857.5,1117.5,2682,1117.5},{-2726,1832.5,-2027.5,1832.5},{-1992.5,1832.5,-1411,1832.5},{-1349,1832.5,-657.5,1832.5},{-622.5,1832.5,152.5,1832.5},{187.5,1832.5,792.5,1832.5},{827.5,1832.5,1182.5,1832.5},{1217.5,1832.5,1822.5,1832.5},{1857.5,1832.5,2714,1832.5},{-2726,1867.5,-2027.5,1867.5},{-1992.5,1867.5,-1411,1867.5},{-1349,1867.5,-657.5,1867.5},{-622.5,1867.5,152.5,1867.5},{187.5,1867.5,792.5,1867.5},{827.5,1867.5,1182.5,1867.5},{1217.5,1867.5,1822.5,1867.5},{1857.5,1867.5,2714,1867.5},{-2734,2582.5,-2027.5,2582.5},{-1992.5,2582.5,-1411,2582.5},{-1349,2582.5,-657.5,2582.5},{-622.5,2582.5,152.5,2582.5},{187.5,2582.5,792.5,2582.5},{827.5,2582.5,1182.5,2582.5},{1217.5,2582.5,1822.5,2582.5},{1857.5,2582.5,2746,2582.5},{-2734,2617.5,-2027.5,2617.5},{-1992.5,2617.5,-1406,2617.5},{-1349,2617.5,-657.5,2617.5},{-622.5,2617.5,152.5,2617.5},{187.5,2617.5,792.5,2617.5},{827.5,2617.5,1182.5,2617.5},{1217.5,2617.5,1822.5,2617.5},{1857.5,2617.5,2746,2617.5},{-1406,2628,-1397.5,2628},{-1362.5,2628,-1349,2628},{-1992.5,4232.5,-1397.5,4232.5},{-1362.5,4232.5,-657.5,4232.5},{-622.5,4232.5,152.5,4232.5},{187.5,4232.5,792.5,4232.5},{827.5,4232.5,1182.5,4232.5},{1217.5,4232.5,1822.5,4232.5},{-2027.5,4267.5,1857.5,4267.5}}
R.walls={{-985,253,133,126,0,983.9},{1550,3760,170,154,0,499.8},{-2360,2260,170,154,0,491.9},{489,2980,170,154,0,466.6},{-2360,2980,170,154,0,462},{-228,3760,170,154,0,461.6},{489,3760,170,154,0,458.7},{2110,1390,170,154,0,457.3},{2110,2260,170,154,0,433.4},{-2370,3916,146,118,0,647},{-2370,4064,146,118,0,638.9},{1550,1390,170,154,0,413.1},{-228,2980,170,154,0,408.8},{2029,-1041,154.5,159,0,431.1},{-228,1390,170,154,0,399.1},{1929.3,-474.1,138.2,159,0,464.8},{-2129.8,-557.3,130,157,0,480.7},{489,2260,170,154,0,362.8},{2183.9,-825.7,154.8,159,0,382.7},{-1935,-231.7,130,157,0,455.7},{1951.2,-1018.1,143.1,159,0,408.1},{2110,2980,170,154,0,352.6},{-228,2260,170,154,0,343.6},{-1884.6,-346.5,130,157,0,439.4},{-2370,3768,146,118,0,520},{2110,3760,170,154,0,340.5},{1420,663,98,98,0,912.9},{-1946.2,-545.2,130,157,0,429.5},{2198.6,-890.2,128.9,159,0,415.7},{1930.9,-461.3,156.3,159,0,331.4},{-1710,1390,170,154,0,313.3},{2164.7,-740.5,160.8,159,0,311.4},{2107.5,-460,140.1,159,0,346.8},{2063.7,-574.7,130.5,159,0,372.2},{1890.3,-1149.5,159.5,159,0,266.2},{1460,2820,222,278,0,107.5},{1857.4,-485.9,145.7,159,0,281},{2061.7,-452.8,127.2,159,0,321.1},{-1860.7,-637,130,157,0,317.4},{2144.3,-507.1,152.2,159,0,264.9},{-2019.4,-359.9,130,157,0,313.9},{1550,2260,170,154,0,242.1},{-71,4010,221,179,0,158.6},{-2113.9,-1195.8,130,157,0,299.9},{-2130.6,-745.3,130,157,0,296.8},{2139.6,-649.2,135,159,0,280.1},{-1785.9,-1040.4,130,157,0,292.4},{-1710,2980,170,154,0,223.2},{-205,842,308,179,0,104.2},{2001.8,-333.8,140.1,159,0,255.6},{-1866,-765.4,130,157,0,277.1},{1985.1,-883.8,125.6,159,0,282.8},{-2064.9,-1202.5,130,157,0,265.4},{-2360,1390,170,154,0,206},{-2119.1,-1225.1,130,157,0,263.8},{-2205,-559.8,130,157,0,259.9},{-1529,2252,148,127,0,280},{-1231,2252,148,127,0,280},{-1830.9,-504.9,130,157,0,254.3},{2124,-944,119.8,159,0,270.3},{2380,2930,210,175,0,140},{-2224.6,-816.2,130,157,0,246},{-1529,2118,148,127,0,267},{-1231,2118,148,127,0,267},{-1529,1984,148,127,0,254},{-1231,1984,148,127,0,254},{-1710,3760,170,154,0,176.3},{-2350,3540,180,175,0,144},{-1808.6,-353.9,130,157,0,217.8},{-1529,1716,148,127,0,228},{-1231,1716,148,127,0,228},{2420,2030,210,145,0,140},{1008,2260,173,140.1,0,168.2},{-1529,1582,148,127,0,215},{-1231,1582,148,127,0,215},{2057.2,-551.9,130.1,159,0,188.5},{-1796,119.4,131.4,120.9,0,245.6},{2520,880,150,175,0,148},{2500,2390,180,145,0,148},{-1131,3498.6,129.6,119.2,0,247.3},{-715,1978,94,142,0,286},{2360,3580,210,145,0,125},{1008,3760,173,140.1,0,156.8},{-1529,1448,148,127,0,202},{-1231,1448,148,127,0,202},{1754,1482,116,142,0,230},{2300,3850,150,175,0,144},{-2570,2120,150,175,0,144},{2200,780,210,175,0,102},{-333,3242.7,126.8,116.6,0,248.2},{-998,118.1,128.4,118.1,0,241.5},{-200,562.4,127,116.8,0,246.4},{-2600,930,210,110,0,156},{465,3241.8,128.7,118.4,0,235.9},{66,328,126.1,116,0,245},{1529,564.1,130.6,120.2,0,227.5},{-1000,1390,173,140.1,0,146.9},{-998,3495.7,123.4,113.5,0,248.8},{-466,119,130.3,119.9,0,222.7},{-333,119,130.5,120.1,0,221.5},{598,116.9,125.8,115.7,0,238.2},{-466,561.8,125.6,115.6,0,238.2},{-998,561.5,125.1,115.1,0,239.3},{2180,2040,150,175,0,130},{250,2128,104,142,0,230},{-998,3240.7,131.1,120.6,0,213.4},{66,560.4,122.6,112.8,0,243.4},{-732,115.7,123.3,113.4,0,238.5},{2130,1570,210,110,0,144},{1662,3242.5,127.1,117,0,223.4},{-865,3494.9,121.6,111.9,0,242.7},{1008,2980,173,140.1,0,135.3},{1529,3499.3,131.2,120.7,0,207},{1662,3497.9,128.1,117.8,0,216.8},{-122,1181,132,104,0,234.9},{-2280,2040,150,145,0,148},{-466,330.4,120.9,111.3,0,239},{1529,3244.8,122.1,112.3,0,233.7},{598,3244.4,123.1,113.2,0,229.3},{1280,1386,104,142,0,216},{-200,327,128.3,118.1,0,210.5},{-865,329,124,114,0,224.9},{2061,326.7,128.8,118.5,0,207.4},{1926,1970,116,126,0,216},{-333,3495,121.7,112,0,231.5},{332,3496.7,125.4,115.4,0,217.4},{1662,560.1,122,112.3,0,228.3},{66,3499.1,130.7,120.3,0,198.5},{1640,3024,156,126.4,0,158},{2590,3760,210,145,0,102},{-1663,3246.2,119.1,109.6,0,237.2},{-470,3690,180,110,0,156},{2460,2210,180,145,0,117},{-865,119.6,131.7,121.1,0,189.8},{-732,3494,119.6,110.1,0,229.1},{465,117.2,126.6,116.5,0,204},{90,1508,104,132,0,216},{1529,330.1,121.6,111.9,0,214.7},{-2350,3150,210,110,0,125},{524,1735,127,98,0,231.1},{1662,331,119.6,110,0,218.5},{1441,2485,127,98,0,229.6},{-2440,1660,180,110,0,144},{-2280,2780,180,110,0,144},{2227,1735,127,98,0,227.3},{997,326.7,129,118.7,0,184.1},{-1131,560.2,122.2,112.5,0,202.4},{1120,2728,104,142,0,188},{2410,2740,180,110,0,140},{-333,559,119.6,110,0,210},{332,3242.1,128,117.8,0,182.2},{-2370,640,120,175,0,130},{-1834,985,127,98,0,219.3},{1572,1735,127,98,0,219},{2096,2485,127,98,0,218.5},{-200,3494.4,120.4,110.8,0,203.9},{-2210,1580,150,145,0,125},{-466,3243.6,124.8,114.8,0,187.1},{-1500,770,210,145,0,88},{-360,3980,210,110,0,116},{-1730,2240,150,175,0,102},{-1834,2485,127,98,0,215},{332,117.9,128.1,117.9,0,176.4},{-200,3244.7,122.4,112.6,0,191.9},{250,2871,104,126,0,202},{-2550,1370,120,175,0,125},{-726,2831,116,112,0,202},{-1048,1735,127,98,0,210},{1266,2406,76,126,0,272},{-1703,985,127,98,0,208.1},{2096,985,127,98,0,208},{2340,1460,150,110,0,156},{890,1545,104,142,0,174},{885,3117,94,112,0,244},{1703,4135,127,98,0,204.3},{-450,3840,210,110,0,110},{465,3495.5,122.8,113,0,183},{-393,1735,127,98,0,203.2},{66,3241.4,129.6,119.2,0,163.5},{-1160,3880,150,145,0,116},{885,2728,94,142,0,188},{-930,3910,120,145,0,144},{1441,1735,127,98,0,201.2},{2061,559.1,119.8,110.3,0,189.2},{997,3496.9,125.8,115.8,0,170.4},{-2480,2440,180,110,0,125},{2360,1290,180,110,0,125},{1396,3498.5,129.3,119,0,160.7},{393,985,127,98,0,197.8},{84,3114,116,112,0,188},{-1280,170,120,175,0,116},{2227,2485,127,98,0,195.2},{1048,4135,127,98,0,195.1},{997,559.2,120.1,110.5,0,182.8},{997,117.5,127.2,117,0,162.5},{-67,562,126.2,116.1,0,162.9},{1441,4135,127,98,0,191.3},{524,2485,127,98,0,190.9},{90,1371,104,132,15,188},{-720,2963,104,142,0,160},{610,3920,210,110,0,102},{1286,859,116,126,0,160},{-524,2485,127,98,0,187.7},{-200,118.6,129.5,119.1,0,150.9},{2300,4020,150,110,0,140},{1572,2485,127,98,0,185.4},{885,2111,94,106,0,230},{655,2485,127,98,0,182.8},{655,1735,127,98,0,182.2},{84,2713,116,112,0,174},{-732,563.7,129.7,119.3,0,145.8},{-865,564.4,131.4,120.9,0,142},{-786,4135,127,98,0,180.5},{1048,2485,127,98,0,179.7},{1114,1223,116,132,0,146},{598,327.7,126.8,116.6,0,151.1},{1048,1735,127,98,0,179.4},{1915,2286,94,126,0,188},{2580,1510,150,145,0,102},{-865,3246.1,119.2,109.7,0,168.8},{0,1735,127,98,0,177.2},{2130,2760,150,110,0,133},{-786,2485,127,98,0,176},{1703,2485,127,98,0,175.6},{1572,4135,127,98,0,175.3},{724,1372,116,142,0,132},{876,974,76,132,0,216},{-67,328.1,125.9,115.9,0,148.1},{-1303,3202,94,132,0,174},{593,1176,106,94,0,216},{-1572,2485,127,98,0,172.5},{500,780,150,110,0,130},{-1390,580,150,110,0,130},{-2550,3850,120,175,0,102},{724,2377,116,106,0,174},{-1703,1735,127,98,0,170.4},{-1703,4135,127,98,0,170.3},{250,1970,104,126,0,160},{724,859,116,112,0,160},{1134,3247,76,112,0,244},{655,4135,127,98,0,165.7},{-1572,4135,127,98,0,165.2},{-1703,2485,127,98,0,164.6},{332,562,126.1,116,0,139.5},{-1572,985,127,98,0,163.9},{-1834,1735,127,98,0,162.6},{-554,1973,116,132,0,132},{1490,1580,180,110,0,102},{1396,3243.2,125.5,115.5,0,139.2},{598,3496,123.9,114,0,142.5},{-393,2485,127,98,0,161.7},{890,1223,104,132,0,146},{1965,985,127,98,0,159.3},{735,1213,94,112,0,188},{1965,2485,127,98,0,158.6},{-1179,4135,127,98,0,158},{1703,985,127,98,0,157.3},{-393,4135,127,98,0,156.9},{90,1228,104,142,0,132},{245,2276,94,142,0,146},{744,3116,76,126,0,202},{1906,2858,76,126,0,202},{1680,3950,120,145,0,110},{-2170,3990,150,110,0,116},{1703,1735,127,98,0,153.7},{-732,328.5,125,115,0,132.9},{-1048,2485,127,98,0,153.5},{-131,1735,127,98,0,153.2},{-2580,710,120,110,0,144},{10,3750,120,110,0,144},{-262,1735,127,98,0,152.5},{735,2720,94,126,0,160},{524,4135,127,98,0,151.9},{-1663,118,128.2,117.9,0,124.9},{655,985,127,98,0,151.6},{1275,980,94,106,0,188},{1396,328.1,125.8,115.8,0,128.4},{-466,3495.1,121.9,112.1,0,136.9},{1920,709,104,112,0,160},{0,2485,127,98,0,149.5},{-1179,2485,127,98,0,148.7},{393,1735,127,98,0,148.6},{-1796,3243.4,125.2,115.1,0,127.3},{-715,2713,94,112,0,174},{885,688,94,112,0,174},{1370,3950,150,110,0,110},{250,3009,104,132,0,132},{1280,1973,104,132,0,132},{1125,1540,94,132,0,146},{1915,1571,94,132,0,146},{1754,835,116,132,0,118},{997,3241.8,128.7,118.4,0,118.3},{-67,3242.7,126.8,116.6,0,121.9},{372,1302,134,172,0,78},{-732,3241.7,129,118.7,0,115.4},{-1131,330.5,120.7,111,0,131.7},{-417,2681,106,104,0,160},{2061,3241.8,128.6,118.3,0,115.9},{-565,3016,94,142,0,132},{885,2409,94,142,0,132},{-524,4135,127,98,0,141.5},{465,328.8,124.3,114.3,0,124},{320,3970,120,110,0,133},{1441,985,127,98,0,140.5},{-67,3495.1,122,112.2,0,127.7},{-1462,2846,104,142,0,118},{-1298,2728,104,142,0,118},{-720,2126,104,142,0,118},{1920,1228,104,142,0,118},{1572,985,127,98,0,140},{-131,2485,127,98,0,139},{-887,1181,126,104,0,132},{885,813,94,126,0,146},{393,4135,127,98,0,138.8},{-1468,3155,116,126,0,118},{2227,985,127,98,0,138.2},{465,559.2,119.9,110.3,0,129.8},{2320,3140,120,110,0,130},{2096,1735,127,98,0,137.8},{724,2965,116,112,0,132},{2540,1680,180,110,0,86},{-560,2713,104,112,0,146},{250,814,104,112,0,146},{-1179,985,127,98,0,136.5},{-1000,2980,173,140.1,0,70},{1114,2846,116,84,0,174},{1125,816,94,112,0,160},{-1131,115.3,122.5,112.7,0,120.7},{-1131,3244.9,121.9,112.1,0,121.7},{-1740,840,120,110,0,125},{1915,2723,94,132,0,132},{3,147,106,108,0,142},{598,561.5,124.9,114.9,0,112.1},{593,2681,106,104,0,146},{-917,1735,127,98,0,128.7},{-418,1926,84,94,0,202},{-1796,3497.1,126.3,116.2,0,108.5},{2061,3495.6,123,113.2,0,113.9},{-1663,3496.3,124.5,114.6,0,110.1},{-1834,4135,127,98,0,125.6},{-917,2485,127,98,0,125.1},{-1050,3660,150,110,0,94},{2480,4020,120,110,0,117},{-810,3670,120,110,0,117},{-2270,2420,120,110,0,117},{-560,2857,104,112,0,132},{730,2848,104,112,0,132},{1275,3083,94,112,0,146},{-128,1937,112,116,0,118},{-2220,870,120,110,0,116},{2080,3980,120,145,0,88},{84,1970,116,126,0,104},{1008,1390,173,140.1,0,62.5},{1965,1735,127,98,0,121.3},{-1760,3960,120,145,0,86},{1370,160,120,145,0,86},{524,985,127,98,0,120.1},{1048,985,127,98,0,119.4},{-524,1735,127,98,0,119.4},{84,2982,116,142,0,90},{256,2728,116,142,0,90},{896,1978,116,142,0,90},{1754,693,116,142,0,90},{1926,1402,116,142,0,90},{393,2485,127,98,0,119.1},{-262,2485,127,98,0,118.6},{-1720,590,180,110,0,74},{-715,1359,94,132,0,118},{-565,1367,94,132,0,118},{1915,855,94,132,0,118},{-786,1735,127,98,0,116.2},{90,2282,104,132,0,104},{1280,1682,104,132,15,118},{1275,1220,94,126,0,118},{-136,2676,112,94,0,132},{-1037,1187,126,116,0,94.9},{-1924,2864,116,132,0,90},{-1292,2874,116,132,0,90},{724,732,116,132,0,90},{730,2107,104,112,0,118},{1120,1963,104,112,0,118},{1134,558,76,112,0,160},{-270,1580,120,110,0,102},{-2160,1260,120,110,0,102},{-1930,763,104,142,0,90},{-720,1213,104,112,18,132},{-1924,2998,116,126,0,90},{1765,1973,94,132,0,104},{-427,1181,106,104,0,116.9},{-2200,680,120,145,0,74},{1906,3166,76,126,0,132},{-565,1213,94,112,0,118},{1760,2228,104,132,0,90},{1548.8,1208,161,86,0,88},{-287.8,1208,161,86,0,88},{-1757.2,1208,161,86,0,88},{-2491.8,1208,161,86,0,88},{446.8,1958,161,86,0,88},{-287.8,1958,161,86,0,88},{-1022.5,1958,161,86,0,88},{-1757.2,1958,161,86,0,88},{-2491.8,1958,161,86,0,88},{446.8,2708,161,86,0,88},{-1022.5,2708,161,86,0,88},{-1757.2,2708,161,86,0,88},{-2491.8,2708,161,86,0,88},{-720,2262,104,112,0,104},{-1457,2997,94,142,0,90},{95,2136,94,142,0,90},{1275,2119,94,142,0,90},{-560,1502,104,126,0,90},{250,1520,104,126,0,90},{1280,1529,104,126,0,90},{1120,2088,104,126,0,90},{-715,3111,94,106,0,118},{1754,1213,116,112,0,90},{-1924,2111,116,132,0,76},{-1924,2723,116,132,0,76},{896,1706,116,132,0,76},{-1280,830,120,110,0,88},{1010,3980,120,110,0,88},{-1800,280,120,110,0,88},{1760,3139,104,84,0,132},{582,1931,84,104,0,132},{-990,1560,120,110,0,86},{-1220,3670,120,110,0,86},{1280,2267,104,142,0,76},{1920,2128,104,142,0,76},{95,2840,94,132,0,90},{735,2234,94,132,0,90},{724,1530,116,126,0,76},{-867,1937,106,116,0,90},{-78,132,57,108,0,174},{84,132,57,108,0,174},{-1930,1973,104,132,0,76},{-1462,3265,104,84,0,118},{744,3253,76,84,0,160},{236,950,76,112,0,118},{-1930,1508,104,126,0,76},{-560,2126,104,126,0,76},{1134,3123,76,126,0,104},{1920,3008,104,126,0,76},{-1930,2356,104,106,0,90},{-2540,3650,120,110,0,74},{724,1963,116,112,15,90},{1754,2100,116,112,15,90},{1765,2359,94,112,0,90},{-1303,3038,94,132,0,76},{1765,1340,94,132,0,76},{245,678,94,112,15,104},{-715,2384,94,84,0,118},{-1158,2676,84,94,0,118},{1134,689,76,132,0,90},{1266,698,76,132,0,90},{-720,1505,104,142,15,76},{245,2416,94,126,0,76},{-1930,2238,104,112,0,76},{-560,2250,104,112,0,76},{1774,2713,76,112,0,104},{236,1655,76,126,0,90},{-338,243,91,85,0,111},{-560,2364,104,106,0,76},{-864,2667,106,76,0,104},{1906,573,76,142,0,76},{-1935,1213,94,112,0,76},{-1468,2713,116,112,15,76},{-1935,1357,94,112,15,90},{1760,1619,104,84,0,90},{-1944,3141,76,112,0,90},{1774,2857,76,112,0,90},{744,568,76,132,0,76},{-565,1624,94,106,0,76},{1125,2378,94,84,0,90},{1412,1176,84,94,0,90},{1422,1926,84,94,0,90},{-1935,1622,94,84,0,76},{-1608,2676,84,94,0,76},{-472,850,124,153,0,31.3},{56,850,124,153,0,31.3},{-1944,3263,76,84,0,90},{298,326,152,119,0,28},{313,1363,36,37,0,118},{313,1241,36,37,0,118},{-737.5,1505,69,142,0,15},{72.5,1371,69,132,0,15},{1297.5,1682,69,132,0,15},{-1485.5,2713,81,112,0,15},{706.5,1963,81,112,0,15},{1736.5,2100,81,112,0,15},{-1917.5,1357,59,112,0,15},{262.5,678,59,112,0,15},{-685.5,1457.5,35,47,0,15},{-685.5,1552.5,35,47,0,15},{124.5,1326,35,42,0,15},{124.5,1416,35,42,0,15},{1245.5,1727,35,42,0,15},{1245.5,1637,35,42,0,15},{-1964.5,1397,35,32,0,15},{-1964.5,1317,35,32,0,15},{-1427.5,2673,35,32,0,15},{-1427.5,2753,35,32,0,15},{215.5,718,35,32,0,15},{215.5,638,35,32,0,15},{764.5,1923,35,32,0,15},{764.5,2003,35,32,0,15},{1794.5,2060,35,32,0,15},{1794.5,2140,35,32,0,15}}
R.greens={{-2552,4136,-2370,4318},{-2480,744,-2298,926},{-2280,3640,-2098,3822},{-2256,2128,-2074,2310},{-2256,2848,-2074,3030},{-1680,3856,-1498,4038},{-1608,3568,-1426,3750},{-1320,1144,-1138,1326},{-1200,632,-1018,814},{-192,1480,-10,1662},{456,1240,638,1422},{1248,3576,1430,3758},{1352,1984,1534,2166},{1360,728,1542,910},{1880,4271.5,2062,4453.5},{1888,4064,2070,4246},{2288,4088,2470,4270},{-2234,3056,-2058,3238},{-858,3736,-682,3918},{214,3568,390,3750},{590,3568,766,3750},{2088,4288,2270,4464},{2320,600,2502,776},{-2256,1328,-2074,1496},{-2144,4296,-1962,4464},{-1936,4296,-1754,4464},{-1728,4296,-1546,4464},{-1520,4296,-1338,4464},{-1312,4296,-1130,4464},{-1104,4296,-922,4464},{-896,4296,-714,4464},{-488,4296,-306,4464},{-280,4296,-98,4464},{-72,4296,110,4464},{344,4296,526,4464},{552,4296,734,4464},{760,4296,942,4464},{968,4296,1150,4464},{1384,4296,1566,4464},{1592,4296,1774,4464},{-490,1264,-330,1446},{-490,2168,-330,2350},{-168,2008,14,2168},{2134,512,2302,680},{-344,2736,-162,2888},{-130,1248,22,1430},{-130,2192,22,2374},{1646,3568,1798,3750},{1992,1144,2174,1296},{2206,2144,2358,2326},{-2336,1664,-2154,1808},{-1242,2952,-1098,3134},{-490,1472,-346,1654},{-130,2736,14,2918},{1462,3856,1606,4038},{2248,1528,2430,1672},{-2194,1896,-2058,2078},{-2194,2336,-2058,2518},{-1618,481.9,-1482,663.9},{-1144,2288,-962,2424},{1582,2648,1718,2830},{-1962,3768,-1834,3950},{-1216,2768,-1034,2896},{-1008,2768,-826,2896},{-914,1472,-786,1654},{-914,2208,-786,2390},{-592,632,-410,760},{2302,880,2430,1056},{-2552,4344,-2370,4464},{-2272,936,-2090,1056},{-1848,2016,-1666,2136},{328,2768,510,2888},{1246,4016,1366,4198},{1558,1896,1678,2078},{1886,3768,2006,3950},{2398,3032,2550,3176},{-490,2744,-362,2912},{-2178,2648,-2058,2824},{214,3776,390,3896},{518,2016,654,2168},{-2552,1480,-2370,1592},{-898,2920,-786,3102},{-592,944,-410,1056},{1566,640,1678,822},{-2554,2768,-2386,2888},{-314,4048,-194,4208},{-2480,952,-2298,1056},{-1336,3968,-1154,4072},{-1144,2016,-962,2120},{-128,3576,54,3680}}
R.dealers={
{id="auto",lot=8,name="BROADWAY AUTO",tag="ПЕРВАЯ СЕРЬЁЗНАЯ МАШИНА",desc="Автосалон: машины до $110,000. Вход пешком",class=1,tier=1},
{id="apex",lot=12,name="APEX MOTORSPORT",tag="СПОРТКАРЫ И СУПЕРКАРЫ",desc="Автосалон: спорткары и суперкары. Вход пешком",class=2,tier=2},
{id="house",lot=20,name="ALDERMONT HOUSE",tag="ЛЮКС И БОЛЬШИЕ ВНЕДОРОЖНИКИ",desc="Автосалон: люкс и большие внедорожники. Вход пешком",class=3,tier=3},
}
function R.greenUse(i)
local g=R.greens[i]
for _,d in ipairs(R.dealers)do if d.lot==i then return "dealer"end end
local w,d=g[3]-g[1],g[4]-g[2]
if i%3==2 and math.max(w,d)>=70 then return "parking"end
if i%6==4 and math.min(w,d)>=66 then return "court"end
return "park"
end
local function sprint(id,x,z,dx,dz,length,target)
local yaw=math.atan2(dx,-dz)
local c={start=pin(R.origin+x,0,z,yaw),gates={},target=target}
for i=1,math.ceil(length/295)do
local d=math.min(i*295,length)
table.insert(c.gates,pin(R.origin+x+d*dx,0,z+d*dz,yaw))
end
R.routes[id]=c
end
sprint(1,1210,4100,0,-1,3530,30)
sprint(2,-2550,1860,1,0,5150,42)
sprint(3,-1370,4050,0,-1,2840,26)
sprint(5,160,90,0,1,4020,34)
R.bench=pin(R.origin+1210,0,3160,0)
R.testOffset=Vector3.new(R.origin+1200,0,3285)
function R.testWall(v,D)
local o=R.testOffset
v.x-=o.X v.z-=o.Z
D.barrier(v)
v.x+=o.X v.z+=o.Z
end
R.bounds={west=-2940,east=2940,north=-1570,south=4520}
R.piers={{-674,102,38,"YORKVILLE"},{628,124,44,"SUTTON"},{1990,152,52,"MIDTOWN"},{3108,110,40,"MURRAY"},{3945,131,46,"BELLEVUE"}}
R.beach={2936,1135,3336,1465}
function R.quay(emit)
local last=R.bounds.north
local function shoreline(z)
emit("SeaWall",R.origin+2936,(last+z)*.5,2.3,z-last)
end
for _,row in ipairs(R.piers)do
local z,length,w=table.unpack(row)
if R.beach and last<R.beach[2]and z>R.beach[2]then shoreline(R.beach[2])last=R.beach[4]end
shoreline(z-w*.5)
last=z+w*.5
emit("Deck",R.origin+2936+length*.5,z,length,w)
emit("Rail",R.origin+2936+length,z,1.3,w)
for _,sign in ipairs({-1,1})do
emit("Rail",R.origin+2936+length*.5,z+sign*w*.5,length,1.3)
end
end
shoreline(R.bounds.south)
end
R.places={}
local function pinNY(title,borough,desc,x,z,b)
local p=x and pin(R.origin+x,0,z,math.rad(b))or R.routes[4].start
table.insert(R.places,{title=title,borough=borough,desc=desc,start=p})
end
pinNY("Billionaires’ Row","MANHATTAN","Башни над 57-й улицей")
pinNY("Central Park South","MANHATTAN","Пруд и аллеи вдоль южной ограды",-490,10,90)
pinNY("Rockefeller Center","MANHATTAN","Ступенчатые башни у площади",-440,1110,90)
pinNY("Times Square","MANHATTAN","Световые экраны на Бродвее",-1370,2250,0)
pinNY("Grand Central","MANHATTAN","Вокзал и аркады Парк-авеню",1210,2970,0)
pinNY("Empire State","MANHATTAN","Шпиль над Пятой авеню",-360,4260,90)
pinNY("Fifth Avenue","MIDTOWN","Бутики и кафе на Пятой",160,684,180)
pinNY("Hudson Esplanade","MIDTOWN","Западная набережная",-2760,1510,0)
pinNY("East River","MIDTOWN","Променад и катера у пирса 11",2760,2010,180)
pinNY("Bryant District","MIDTOWN","Шестая авеню",-650,2790,180)
R.bank={lot=24,frame=CFrame.new(R.origin+-668,0,1213)*CFrame.Angles(0,-math.pi/2,0)}
R.stores={}
R.byLot={}
local function store(lot,x,z,side,street,name,label,tint,kind)
local t=CFrame.new(R.origin+x,0,z)*CFrame.Angles(0,side*math.pi/2,0)
local id=#R.stores+1
local site={id=id,lot=lot,frame=t,name=name,label=label,tint=tint,kind=kind}
R.stores[id]=site R.byLot[lot]=site
pinNY(name,"МИДТАУН   /   ЗАВЕДЕНИЯ",label.."   •   вход с улицы",street+side*12,z+side*25,side==1 and 0 or 180)
R.places[#R.places].store=id
end
store(26,-668,1505,-1,-640,"NIGHT OWL","Маркет 24/7",0x238076,"market")
store(46,198,678,1,170,"MORROW","Кофейня",0x995033,"coffee")
store(50,142,1371,-1,170,"AURELLE","Ювелирный",0x314866,"gems")
store(3,-1982,1357,1,-2010,"QUAY FUEL","Заправка",0xB34D29,"fuel")
store(80,782,1963,-1,810,"SAGE RX","Аптека",0x17796B,"pharmacy")
store(15,-1410,2713,-1,-1380,"STACK HOUSE","Бургерная",0xBD492F,"burger")
store(105,1228,1682,1,1200,"PARK PANTRY","Продукты",0x385836,"market")
store(131,1812,2100,-1,1840,"ELM BAKES","Пекарня",0x85546B,"bakery")
R.places[11].desc="Маркет 24/7   •   TIDE BANK в 82 м к северу"
R.flats={}
R.flatBy={}
local function flat(key,id,title,price,x,z,turn,bw,bd,y,door,o)
local mid=CFrame.new(R.origin+x,y,z)*CFrame.Angles(0,turn*math.pi/2,0)
local wide=o and o.wing and 113.5 or 66
local shift=o and o.wing and -24 or 0
local f={key=key,id=id,title=title,price=price,bw=bw,bd=bd,y=y,wide=wide,mid=mid,
base=mid*CFrame.new(shift,0,-bd/2+21.4),door=door,wing=o and o.wing,look=o and o.look,gate=o and o.gate} 
R.flats[#R.flats+1]=f R.flatBy[key]=f
end
local function at(x,z,turn)return CFrame.new(R.origin+x,0,z)*CFrame.Angles(0,turn*math.pi/2,0)end
flat("lot146","studio","NYD STUDIO",0,-427,1181,0,106,104,118,at(-427,1127.4,0),{look="concrete"})
flat("lot144","loft","NYD LOFTS",25000,-1037,1187,0,126,116,96,at(-1037,1127.4,0))
flat("lot147","penthouse","SKYLINE PENTHOUSE",150000,-122,1181,0,132,104,236,at(-122,1127.4,0),{wing=true,look="dark"})
flat("hudson","hudson","HUDSON RIVER TOWER",280000,-2370,4064,0,146,118,640,at(-2370,4003.4,0),{wing=true,gate=at(-2295.4,4064,3),look="oak"})
flat("park432","park432","PARK 432",350000,1420,663,0,98,98,914,at(1420,611.6,0),{look="white"})
flat("chrysler","chrysler","CHROME SPIRE",420000,1640,3024,0,92.36,74.8,450,at(1640,2960,0),{gate=at(1719.6,3024,3),look="dark"})
flat("empire","empire","EMPIRE RESIDENCE",600000,-71,4010,0,135,109,596,at(-71,3918.8,0),{wing=true,gate=at(41.6,4010,3),look="oak"})
flat("parktower","parktower","CENTRAL PARK TOWER",900000,-985,253,0,133,126,985,at(-985,188.2,0),{wing=true,gate=at(-985,317.6,2),look="white"})
R.hollows={{-10287-23,38,1164-15,-10287+23,55,1164+15}}
for _,f in ipairs(R.flats)do
local half=f.mid.LookVector
local cx,cz=f.mid.Position.X,f.mid.Position.Z
local w,d=f.bw/2,f.bd/2
if math.abs(half.X)>.5 then w,d=d,w end
R.hollows[#R.hollows+1]={cx-w-2,f.y-1.6,cz-d-2,cx+w+2,f.y+16.6,cz+d+2}
end
R.points={}
local function poi(lot,position,glyph,tint,name)
table.insert(R.points,{lot=lot,p=position,icon=glyph,color=tint,name=name})
end
do
local x,z=3062,1273 
local base=at(x,z,1)
R.flats[#R.flats+1]={key="beach",id="beach",title="BEACH HOUSE",price=1500000,house=true,base=base,mid=at(x+36,z+27,1),
door=at(2949.5,1290,1),gate=at(x-2.8,z-11.6,1),land={R.origin+R.beach[1],R.beach[2],R.origin+R.beach[3],R.beach[4]},
desc="Дом на берегу за своим забором: бассейн, пляж, гараж под домом. Калитка на набережной"}
R.flatBy.beach=R.flats[#R.flats]
end
for _,f in ipairs(R.flats)do poi(0,f.door.Position,"Д",0x71DAEF,f.title)end
poi(145,Vector3.new(R.origin-887,0,1127.4),"О",0xFF956F,"LIBERTY ARMS")
poi(145,Vector3.new(-10256,0,1126),"Т",0xC6A7FE,"ORVELLE • Одежда")
poi(R.bank.lot,R.bank.frame.Position,"Б",0xFFD476,"TIDE BANK")
for _,d in ipairs(R.dealers)do local g=R.greens[d.lot]poi(0,Vector3.new(R.origin+g[1]+14,0,(g[2]+g[4])/2),"А",0xFFD696,d.name)end
for _,site in ipairs(R.stores)do poi(site.lot,site.frame.Position,"$",0x79DDA9,site.name)end
function R.zone(e,t)
if e.zone then return e.zone end
return "MIDTOWN"
end
function R.world()
local bins={}
local W={}
local function bin(x,z)return math.floor(x/80)*10000+math.floor(z/80)end
local abs,max,min=math.abs,math.max,math.min
local M=Enum.Material
function W.add(cf,size,material,shape,owner)
local p=cf.Position
local a,b=size.X*.5,size.Z*.5
local top,base=p.Y+size.Y*.5,p.Y-size.Y*.5
local ball=shape==Enum.PartType.Ball
local floor,wall
if material==M.Asphalt and size.Y>=.5 or material==M.Asphalt and top<=.2 and min(a,b)>10 then floor="asphalt"
elseif material==M.Grass and a>4 and b>4 and(ball or top<=1)then floor="grass"
elseif material==M.Sand and top<1 then floor="dirt"
elseif material==M.SmoothPlastic and(top< -3 or ball and a>90 and b>90)then floor="water"
elseif top<=1.15 and top>=-2 and min(a,b)>1.4 and(size.Y>.23 or min(a,b)>20)then floor="paving"
elseif top>1.15 and base<12 and size.Y>1.1 and not ball and not shape and(max(a,b)>3 or size.Y>6)then wall=true end
if not(floor or wall)then return false end
if wall and R.near then
local e=R.near(p.X,p.Z)
if e then
local ox,oz=p.X-e.a.x,p.Z-e.a.z
local side=math.abs(ox*e.dz-oz*e.dx)
local along=ox*e.dx+oz*e.dz
if along>0 and along<e.len and side<e.curb-1 and math.max(a,b)<30 then return false end
end
end
local right,up=cf.RightVector,cf.UpVector
if abs(up.Y)<.63 then return end
local len=math.sqrt(right.X^2+right.Z^2)
local u,v=right.X/len,right.Z/len
local dx,dz=abs(u)*a+abs(v)*b+11,abs(v)*a+abs(u)*b+11
local o={x=p.X,z=p.Z,u=u,v=v,a=a,b=b,base=base,top=top,kind=floor,ball=ball,wood=material==M.Wood,
gx=-up.X/up.Y,gz=-up.Z/up.Y}
for i=math.floor((p.X-dx)/80),math.floor((p.X+dx)/80)do
for j=math.floor((p.Z-dz)/80),math.floor((p.Z+dz)/80)do
local key=i*10000+j
local bucket=bins[key]or{}
bins[key]=bucket
bucket[o]=true
if owner then table.insert(owner,{bucket,o})end
end
end
return wall==true
end
function W.clear(list)
for _,entry in ipairs(list)do entry[1][entry[2]]=nil end
end
local empty={}
local function localXY(o,x,z)
x,z=x-o.x,z-o.z
return x*o.u+z*o.v,z*o.u-x*o.v
end
function W.sample(x,z)
local height,kind=-1e5,nil
for o in pairs(bins[bin(x,z)]or empty)do
if o.kind then
local a,b=localXY(o,x,z)
if abs(a)<=o.a and abs(b)<=o.b then
local h=o.top+(x-o.x)*o.gx+(z-o.z)*o.gz
if o.ball then
local k=1-(a/o.a)^2-(b/o.b)^2
h=k>0 and(o.top+o.base+(o.top-o.base)*math.sqrt(k))*.5 or -1e6
end
if h>height then height,kind=h,o.kind end
end
end
end
return height,kind
end
function W.clip(a,b)
for i=1,32 do
local point=a:Lerp(b,i/32)
for o in pairs(bins[bin(point.X,point.Z)]or empty)do
if o.ball and o.kind=="grass"and o.top>point.Y then
local height=W.sample(point.X,point.Z)
if height>point.Y-.38 then return a:Lerp(b,math.max(.08,(i-2)/32))end
end
if not o.kind and o.top>point.Y-.3 and o.base<point.Y+.3 then
local x,z=localXY(o,point.X,point.Z)
if abs(x)<o.a+.5 and abs(z)<o.b+.5 then return a:Lerp(b,math.max(.08,(i-2)/32))end
end
end
end
return b
end
function W.resolve(v,D,h,x0,z0,s)
local sn,cs=sin(v.yaw),cos(v.yaw)
local push,wx,wz,at,hit=0,0,0,0,nil
for o in pairs(bins[bin(v.x,v.z)]or empty)do
if not o.kind and o.top>v.y+.94 and o.base<v.y+3.65 then
local x,z=localXY(o,v.x,v.z)
if abs(x)<o.a+10 and abs(z)<o.b+10 then
for j=-1,1 do
local t=j*(s.axle-.09-(j>0 and v.front or v.rear)*.75)
local a=x+(sn*o.u-cs*o.v)*t
local b=z-(cs*o.u+sn*o.v)*t
local dx,dz=a-clamp(a,-o.a,o.a),b-clamp(b,-o.b,o.b)
local l=sqrt(dx*dx+dz*dz)
if l>.00001 then
if 3.55-l>push then
push,wx,wz,at,hit=3.55-l,(dx*o.u-dz*o.v)/l,(dx*o.v+dz*o.u)/l,j,o
end
elseif min(o.a,o.b)>1.5 then
local ex,ez=o.a-abs(a),o.b-abs(b)
local nx,nz=ex<=ez and(a<0 and -1 or 1)or 0,ex<=ez and 0 or(b<0 and -1 or 1)
local depth=min(3.55+min(ex,ez),6)
if depth>push then
push,wx,wz,at,hit=depth,nx*o.u-nz*o.v,nx*o.v+nz*o.u,j,o
end
end
end
end
end
end
if hit then
v.x,v.z=v.x+wx*push,v.z+wz*push
local vx,vz=sin(v.travel)*v.speed,-cos(v.travel)*v.speed
local normal=-(vx*wx+vz*wz)
if normal>0 then
local side=-(wx*cs+wz*sn)
local nose=wz*cs-wx*sn
local patch=abs(nose)>.58 and nose or at*.53
local narrow=hit.a<2 and hit.b<2
local center=(hit.x-v.x)*cs+(hit.z-v.z)*sn
local half=abs(hit.u*cs+hit.v*sn)*hit.a+abs(hit.u*sn-hit.v*cs)*hit.b
local span=3.55
local left,right=clamp(center-half,-span,span),clamp(center+half,-span,span)
local coverage=clamp((right-left)/(2*span),0,1)
if narrow then
side=clamp(center/3.7,-1,1)
elseif abs(nose)>.58 and coverage<.995 then
side=clamp((left+right)/(2*span)*1.5+side*.24,-1,1)
end
if v.obstacle~=hit or normal>(v.contactPeak or 0)*1.45 then
local power=normal+.038*abs(v.speed)
if narrow then power=power*(hit.wood and .91 or 1)
elseif abs(nose)>.58 then power=power*(.66+.34*coverage)end
if D.impact(v,power,side,patch,narrow and "pole"or "object")then
v.hit.coverage=coverage
v.hit.tree=hit.wood and narrow
end
v.contactPeak=normal
end
v.obstacle=hit v.separate=.24
vx,vz=vx+normal*wx*1.0,vz+normal*wz*1.0
local along=math.sqrt(vx*vx+vz*vz)
if along>.01 then
local keep=math.max(0,1-normal*.6/along)
vx,vz=vx*keep,vz*keep
end
local sign=v.speed<0 and -1 or 1
v.speed=sign*sqrt(vx*vx+vz*vz)
if abs(v.speed)>.05 then v.travel=math.atan2(vx*sign,-vz*sign)end
end
end
v.separate=(v.separate or 0)-h
if v.separate<=0 then v.obstacle=nil end
local y,kind=W.sample(v.x,v.z)
if not kind or kind=="water"then
v.x,v.z=x0,z0
v.speed=0
return 0
end
v.surface=kind
local heights=v.contacts or{}
v.contacts=heights
v.patch=v.patch or{}
local sum=0
for i=1,4 do
local side=i<=2 and -s.track or s.track
local long=i%2==1 and s.axle or -s.axle
local height,k=W.sample(v.x+side*cs+long*sn,v.z+side*sn-long*cs)
v.patch[i]=k or kind
heights[i]=k and k~="water"and clamp(height,y-2,y+2)or y
sum=sum+heights[i]
end
local target=sum*.25
for i=1,4 do
if v.corners[i]>=.92 then heights[i]=heights[i]-.91 target=target-.192 end
end
if v.y-target>2.6 or v.airborne then
v.airborne=true
v.dy=(v.dy or 0)-h*126
v.y=v.y+v.dy*h
if v.y<=target then
v.airborne=false
if v.dy< -34 then
D.impact(v,-v.dy*.84,v.roll>0 and .72 or -.72,v.pitch>.04 and -1 or 1,"landing")
end
v.dy=0 v.y=target
end
return 0
end
v.dy=clamp((v.dy or 0)+((target-v.y)*345-(v.dy or 0)*32)*h,-70,70)
v.y=max(target-.25,v.y+v.dy*h)
v.camber=clamp((heights[3]+heights[4]-heights[1]-heights[2])/(4*s.track),-.32,.32)
return clamp((heights[1]+heights[3]-heights[2]-heights[4])/(4*s.axle),-.55,.55)
end
R.space=W
return W
end
return R

end)() end
MODS.Dynamics=function(game,script,require) return (function()

local D={}
local clamp,sin,cos,abs,min,max=math.clamp,math.sin,math.cos,math.abs,math.min,math.max
local function mix(a,b,h)return a+(b-a)*clamp(h,0,1)end
local function turn(a)return math.atan2(sin(a),cos(a))end
D.turn=turn
local V=Vector3.new
local function cage(spec)
local c={nodes={},links={},sleep=true}
local function join(i,j)
local a,b=c.nodes[i],c.nodes[j]
local l=(a.rest-b.rest).Magnitude
local stiff=a.cell and b.cell
table.insert(c.links,{a=a,b=b,length=l,rest=l,k=stiff and .63 or .24,damp=.17,yield=stiff and .12 or .047,limit=stiff and .16 or .45,breakAt=stiff and .64 or .46})
end
for i,z in ipairs({-8,-4.8,-2.36,0,2.36,4.8,8})do
for j=1,4 do
local top=j>2
local cell=i>=3 and i<=5
local p=V((j%2==1 and -1 or 1)*(cell and top and 2.26 or 2.91),top and(cell and 4 or 2.38)or .76,z)
local n=#c.nodes+1
c.nodes[n]={rest=p,p=p,velocity=V(),cell=cell,mass=cell and 65 or 32,cap=cell and .67 or 2.03,damage=0,zone=(i<3 and 0 or i>5 and 4 or 2)+(j%2==1 and 1 or 2)}
for k=1,j-1 do join(n,n-k)end
if i>1 then join(n,n-4)join(n,n-4+(j%2==1 and 1 or -1))join(n,n-4+(top and -2 or 2))end
end
end
if spec then
local width,axle=spec.track/3.09,spec.axle/4.62
local mid=spec.name=="VETRA"or spec.name=="ORBIT"
local hard=spec.name=="ORBIT"and 1.24 or spec.name=="NORD"and 1.1 or 1
for i,a in ipairs(c.nodes)do
local r=a.rest
local motor=(mid and r.Z>4 or not mid and r.Z< -4)and math.abs(r.Z)<6
a.rest=V(r.X*width,r.Y*(a.cell and spec.eye/3.64 or spec.rad/1.32),r.Z*axle)
a.p=a.rest
a.mass=a.mass+(motor and 19 or 0)
a.cap=a.cap*(motor and .79 or a.cell and 1/hard or 1.12)
end
for _,b in ipairs(c.links)do
b.length=(b.a.rest-b.b.rest).Magnitude b.rest=b.length
b.k=b.k*hard
end
end
return c
end
local function solve(v,power,x,f,object)
local c=v.frame or cage(v.design)
v.frame=c c.sleep=false
local h=1/180
local side=abs(f)<.59
local at=V(x*3,1.58,-f*8)
local dir=V(-x*(side and 1 or .29),.105,f).Unit
for _,a in ipairs(c.nodes)do
local r=(a.rest-at).Magnitude
local weight=math.exp(-r*r/(object=="pole"and 7 or side and 13 or 27))
a.velocity=dir*(min(power,250)*weight*33/a.mass)
end
for step=1,16 do
for _,a in ipairs(c.nodes)do a.old=a.p a.p=a.p+a.velocity*h end
for _,b in ipairs(c.links)do
if not b.broken then
local a,d=b.a,b.b
local u=d.p-a.p
local l=max(.00001,u.Magnitude)
local strain=(l-b.rest)/b.length
if abs(strain)>b.yield then
b.rest=clamp(b.rest+strain*b.length*.21,b.length*(1-b.limit),b.length*(1+b.limit))
end
b.broken=abs(l/b.length-1)>b.breakAt
local shift=u*((l-b.rest)*b.k/l/(a.mass+d.mass))
a.p=a.p+shift*d.mass d.p=d.p-shift*a.mass
end
end
for _,a in ipairs(c.nodes)do
local offset=a.p-a.rest
local len=offset.Magnitude
if len>a.cap then a.p=a.rest+offset.Unit*a.cap end
a.damage=max(a.damage,min(1,len/a.cap))
a.velocity=(a.p-a.old)*((1-c.links[1].damp)/h)
end
end
for _,a in ipairs(c.nodes)do
a.velocity=V()
a.p=a.rest+(a.p-a.rest)*(.63+.37*a.damage)
end
c.sleep=true
end
function D.offset(c,p)
if not c then return V()end
local z=p.Z
local row=0
while row<5 and z>c.nodes[row*4+5].rest.Z do row=row+1 end
local dz=c.nodes[row*4+1].rest.Z
local t=clamp((z-dz)/(c.nodes[row*4+5].rest.Z-dz),0,1)
local x=clamp(.5+p.X*.17,0,1)
local y=clamp((p.Y-.8)*.46,0,1)
local out=V()
for j=0,7 do
local a=c.nodes[row*4+1+j]
out=out+(a.p-a.rest)*((j<4 and 1-t or t)*(j%2==0 and 1-x or x)*(j%4<2 and 1-y or y))
end
return out
end
D.cage=cage
function D.start(point)
return{x=point.x,y=point.y,z=point.z,yaw=point.yaw,travel=point.yaw,speed=0,grade=0,
pitch=0,roll=0,bob=0,rack=0,spin=0,rpm=.115,gear=1,shift=0,rev=0,brake=false,
slide=0,impact=0,cool=0,front=0,rear=0,distance=0,throttle=0,steer=0,
suspension={0,0,0,0},damping={0,0,0,0},damage={0,0,0,0,0,0},corners={0,0,0,0},serial=0,worst=0,heat=0,
toe=0,drag=0,shake=0,twist=0,limp=0,rollRate=0}
end
function D.impact(v,power,x,f,object)
if power<5 or(v.cool>0 and power<(v.hit and v.hit.power or 0)*1.3)then return false end
x,f=clamp(x,-1,1),clamp(f,-1,1)
solve(v,power,x,f,object)
if object=="pole"and f>.6 then
local depth=clamp((power-13)/152,0,1)
v.notches=v.notches or{}
local slot=math.floor(x*3+.5)
v.notches[slot]=math.min(1,(v.notches[slot]or 0)+depth)
end
local d=v.damage
local energy=clamp((power-4)/104,.045,1.12)
local lateral=abs(f)<.59
local lr=x<0 and 1 or 2
local function crush(i,n)
d[i]=clamp(d[i]+energy*n*(1-.37*d[i]),0,1)
end
local pole=object=="pole"and f>.6
if pole then
local bias=clamp(abs(x),0,1)
v.center=clamp((v.center or 0)+energy*(1-.72*bias),0,1)
crush(lr,.48+.53*bias)
crush(3-lr,.38*(1-bias))
crush(2+lr,.065+.2*bias)
elseif lateral then
crush(2+lr,1)
crush(lr,.20+max(f,0)*1.1)
crush(4+lr,.20+max(-f,0)*1.1)
else
local row=f>0 and 0 or 4
crush(row+lr,1)
crush(row+3-lr,max(.046,1-abs(x)*1.16))
crush(2+lr,.115+.34*abs(x))
crush(5-lr,.078*(1-abs(x)))
end
v.peaks=v.peaks or{0,0,0,0,0,0}
local row=lateral and 2 or f>0 and 0 or 4
v.peaks[row+lr]=max(v.peaks[row+lr],power)
if not lateral then v.peaks[row+3-lr]=max(v.peaks[row+3-lr],power*(1-abs(x)))end
v.front=max(d[1],d[2],v.center or 0)
v.rear=max(d[5],d[6])
v.worst=max(v.front,v.rear,d[3],d[4])
v.heat=max(v.front*.98,v.rear*.71)
v.radiator=clamp(max((d[1]+d[2])*.48,v.center or 0),0,1)
v.brakeLoss=.27*(d[1]+d[2])*.5+.09*(d[3]+d[4])
v.jam={d[3]>.49,d[4]>.49}
v.engine=math.max(v.front*(v.mid and .34 or .79),v.rear*(v.mid and .85 or .45),math.min(1,(v.engine or 0)+energy*energy*(lateral and .14 or .55)))
v.serial=v.serial+1
v.impact=clamp(power/105,.09,1)
v.cool=.215
if lateral and power>119 and object~="bench"and not v.tumble and not v.inverted then
v.tumble={angle=0,omega=clamp((power-91)*.136,3.8,13),dir=x<0 and 1 or -1}
end
v.hit={incident=v.speed,heading=v.travel,id=v.serial,power=power,x=x,f=f,side=lateral,kind=object,force=v.impact,
zone=lateral and 2+lr or(f>0 and 0 or 4)+lr}
local c=v.corners
local sideBias=(x<0 and -1 or 1)
for i=1,4 do
local side=i<=2 and 1 or 2
local front=i%2==1
local localDamage=d[side+(front and 0 or 4)]
local field=.78*localDamage+.35*d[2+side]
if lateral and side==lr then
local axleWeight=clamp(.19+(front and f or -f)*1.86,0,1)
field=field+axleWeight*(pole and abs(x)or 1)*energy*(.31+(power>=120 and .28 or 0))
elseif not lateral and(f>0)==front then
local axleWeight=clamp(1-abs(x)*(side==lr and 0 or 1.65),0,1)
field=field+axleWeight*(pole and abs(x)or 1)*energy*(abs(x)*.27+(power>=120 and .24 or 0))
end
c[i]=max(c[i],clamp(field,0,1))
end
v.limp=0
for i=1,4 do if c[i]>=.92 then v.limp=v.limp+1 end end
v.failed=v.failed or v.engine>=.995 or v.limp>=2 or(power>=195 and object~="traffic"and not lateral)
v.toe=(c[3]-c[1])*.125+(c[4]-c[2])*.044
v.drag=(c[1]^2+c[2]^2+c[3]^2+c[4]^2)*2.12+v.limp*4.8
v.bob=.197*v.impact
v.rollRate=-sideBias*v.impact*(lateral and 2.71 or 1.22)
v.twist=(x*(f>0 and 1 or -1)+(lateral and .61 or 0))*v.impact*1.17
return true
end
function D.shape(v,x,y,z)
local d=v.damage
local blend=clamp(.5+x*.154,0,1)
local forward=z<0
local i=forward and 1 or 5
local force=d[i]*(1-blend)+d[i+1]*blend
local side=x<0 and -1 or 1
local sign=forward and 1 or -1
local t=clamp((abs(z)-2.34)/5.96,0,1.15)
local middle=d[side<0 and 3 or 4]*clamp(1-(z/5.86)^2,0,1)*clamp((abs(x)-.54)/2.37,0,1)
local dent=force*t
local ripple=sin(abs(z)*4.28+1.93*x+.8*y)
local crease=sin(t*math.pi)*clamp((y-1.11)/1.4,0,1)
local dz=sign*force*(t*t*2.35+t*.83+.26*ripple*sin(t*3.1))
local dy=force*(crease*(.82+.59*force)+.29*t*(ripple-.35))+.18*middle*sin(z*3+y*2)
local dx=(d[i]-d[i+1])*t*.55+side*dent*(ripple*.184+.15)
dx=dx-side*middle*(1.17+.28*cos(z*2)+.18*sin(y*5))
return x+dx,max(.105,y+dy*.82),z+dz
end
D.loads={20,50,90,150,220,100,250,300,350}
D.patches={
{"ЛОБОВОЙ",0,1,-.52},
{"ЛЕВЫЙ УГОЛ",-.84,.92,-.81},
{"ПРАВЫЙ УГОЛ",.84,.92,.81},
{"ЛЕВЫЙ БОК",-1,0,-1.58},
{"ПРАВЫЙ БОК",1,0,1.58},
{"СЗАДИ",0,-1,2.65},
{"СТОЛБ",-.19,1,-.35},
{"СКОЛЬЖЕНИЕ",-1,.18,-1.14}
}
function D.loadTest(v,kind,level)
local point,speed=D.patches[kind],D.loads[level]
if not point or not speed or abs(v.speed)>.5 or v.cool>0 then return false end
local load=kind==8 and speed*.16+4 or speed
if not D.impact(v,load,point[2],point[3],kind==7 and "pole"or "bench")then return false end
v.hit.nominal=speed
v.hit.view=point[4]
v.crashComplete=true
v.speed=0
v.twist=0
return true
end
D.wallZ=-493
function D.barrier(v)
if v.crashComplete or v.z>D.wallZ+8.54 then return false end
local speed=max(0,v.speed*cos(v.travel))
if speed<5 then v.z=D.wallZ+8.55 v.speed=0 return false end
local side=clamp((10-v.x)/13-sin(v.yaw)*.4,-1,1)
v.cool=0
D.impact(v,speed,side,1,"barrier")
v.crashComplete=true
v.z=D.wallZ+8.55
v.speed=-min(12,speed*.081)
v.pitch=-.11*v.impact
return true
end
function D.step(R,s,v,gas,steering,lock,h)
v.design=s v.mid=s.name=="VETRA"or s.name=="ORBIT"
v.temp=clamp((v.temp or 0)+h*((v.radiator or 0)*math.abs(gas)*.047-.009),0,1)
if v.temp>=1 then v.failed=true end
if v.crashComplete or v.failed then
gas=0 steering=0 lock=true
end
if v.tumble then
local t=v.tumble
if t.stop then
t.angle=mix(t.angle,t.stop,h*10)
else
t.omega=t.omega-h*(2.3+1.6*abs(sin(t.angle*2)))
t.angle=t.angle+t.omega*h
if t.omega<=0 then t.stop=math.floor(t.angle/math.pi+.5)*math.pi end
end
if t.angle>=math.pi*2 or t.stop and abs(t.stop-t.angle)<.012 then
if t.angle>math.pi*.5 and t.angle<math.pi*1.5 then
v.inverted=true v.failed=true
end
v.tumble=nil
v.roofDamage=max(v.roofDamage or 0,clamp(t.angle/math.pi,0,1))
end
gas=0 lock=true
end
local speed=abs(v.speed)
local sign=v.speed<0 and -1 or 1
v.cool=max(0,v.cool-h)
v.impact=max(0,v.impact-h*2.65)
v.rack=mix(v.rack,steering,h*(steering==0 and 11.6 or 7.7))
local slipping=lock and speed>19
local rack=clamp(v.rack+v.toe*min(1,speed/28),-1,1)
local grip=s.grip*(v.surface=="grass"and .56 or v.surface=="dirt"and .71 or v.surface=="paving"and .9 or 1)*max(.52,1-.085*v.limp-.15*v.worst)
if v.patch then
local sum,front,rear=0,0,0
local transfer=clamp(v.pitch*1.88,-.24,.24)
for i=1,4 do
local mu=({grass=.56,dirt=.71,paving=.90})[v.patch[i]]or 1
local forward=i%2==1
local load=clamp(1+(forward and -transfer or transfer)+(i<=2 and -1 or 1)*v.roll*1.16+v.suspension[i]*1.3,.32,1.63)
local traction=mu*load*(v.corners[i]>=.92 and .06 or 1-.52*v.corners[i]^2)
if forward then front=front+traction else rear=rear+traction end
sum=sum+traction
end
grip=s.grip*max(.16,sum*.25)
rack=rack*clamp(1+.108*(front-rear),.72,1.14)
end
local maxTurn=min(speed*.067,2.01,122*grip/max(1,speed))
local rate=rack*maxTurn*sign*(slipping and 1.53*s.slide or 1)
v.steer=rack*min(.595,math.atan2(s.axle*2*maxTurn,max(1,speed))+.068)
v.yaw=turn(v.yaw+(rate+v.twist)*h)
v.twist=v.twist*math.exp(-h*4.28)
local diff=turn(v.yaw-v.travel)
local flex=slipping and .91 or .56
v.travel=turn(v.yaw-clamp(diff,-flex,flex)*math.exp(-h*(slipping and 2.26 or 10.7*grip)))
local slip=abs(turn(v.yaw-v.travel))
v.slide=clamp((slip-.124)*3.95+((lock and .62)or 0),0,1)*clamp(speed/36,0,1)
local prev=v.speed
local braking=v.speed*gas<-.64
v.brake=braking or lock
v.shift=max(0,v.shift-h)
if v.speed>0 and v.shift==0 then
local g=v.gear
if g<#s.gears and speed>s.gears[g]*.965 then v.gear=g+1
elseif g>1 and speed<s.gears[g-1]*.735 then v.gear=g-1 end
if v.gear~=g then v.shift=.145 end
elseif v.speed<=0 then v.gear=1 end
local torque=(1-.57*clamp(speed/s.top,0,1))*(1-.52*(v.engine or 0)-.26*v.temp)*(1-.095*v.limp)
local push=s.accel*torque*(v.shift>0 and .24 or 1)
if gas<0 then push=31 end
v.abs=braking and speed>18 and math.abs(gas)>.91 and not lock
v.tc=not braking and gas>.91 and speed<29 and s.accel>=44 and not lock
if v.tc then push=push*(s.name=="ORBIT"and .97 or .85)end
local force=gas*push
if braking then force=gas*(v.abs and 88 or 91)*(1-(v.brakeLoss or 0))*grip end 
local drag=2.65+(v.surface=="grass"and 12 or v.surface=="dirt"and 7 or 0)*min(1,speed/20)+v.drag*min(1,speed/36)+speed*.017+9.3*(speed/s.top)^2+speed*slip*.37+(lock and 43 or 0)
local pull=force-clamp(v.grade,-.21,.21)*34
if abs(gas)<.025 and speed<.6 then pull=0 end
v.speed=v.speed+pull*h
if abs(v.speed)<=h*drag or(braking and prev*v.speed<0)then v.speed=0
else v.speed=v.speed-(v.speed<0 and -1 or 1)*h*drag end
v.speed=clamp(v.speed,-48,s.top)
v.throttle=mix(v.throttle,braking and 0 or abs(gas),h*9)
local rpm=max(.107,abs(v.speed)/(v.speed<0 and 53 or s.gears[v.gear]))
v.rpm=mix(v.rpm,clamp(rpm+.097*v.throttle,.11,1),h*13)
local dx,dz=sin(v.travel),-cos(v.travel)
local x0,z0=v.x,v.z
v.x,v.z=v.x+dx*v.speed*h,v.z+dz*v.speed*h
local slope=0
if R.space then slope=R.space.resolve(v,D,h,x0,z0,s)end
local e,gap,t=R.near(v.x,v.z)
if e and gap>e.w then e=nil end
if not R.space and e then
slope=e.grade*(e.dx*sin(v.yaw)-e.dz*cos(v.yaw))
v.y=e.a.y+e.grade*t
end
local accel=clamp((v.speed-prev)/h,-110,90)
v.grade=mix(v.grade,slope,h*17)
v.pitchVel=(v.pitchVel or 0)+((clamp(accel*.00066,-.054,.036)-v.pitch)*88-(v.pitchVel or 0)*11)*h
v.pitch=v.pitch+v.pitchVel*h
v.rollRate=v.rollRate*math.exp(-h*9.5)
v.rollVel=(v.rollVel or 0)+((clamp(rate*prev*.00076,-.098,.098)+(v.camber or 0)-v.roll)*76-(v.rollVel or 0)*10.5)*h
v.roll=v.roll+(v.rollVel+v.rollRate)*h
v.distance=v.distance+speed*h
v.bob=mix(v.bob,(.021*math.sin(v.distance*.151)+.013*math.sin(v.distance*.047+1.3))*min(1,speed/90),h*10.2)
for i=1,4 do
local rear=i%2==0
local phase=v.distance+(rear and -s.axle or s.axle)
local bump=sin(phase*.15+i%3)*.016+sin(phase*.49)*.012
local ride=(v.contacts and clamp(v.contacts[i]-v.y,-.16,.16)or 0)+bump*min(1,speed/90)+v.roll*(i<3 and 1 or -1)*.92+v.pitch*(rear and 1 or -1)*1.12
local a=(ride-v.suspension[i])*184-v.damping[i]*21
v.damping[i]=v.damping[i]+a*h
v.suspension[i]=clamp(v.suspension[i]+v.damping[i]*h,-.13,.13)
end
v.spin=(v.spin+v.speed*h/s.rad)%(math.pi*2)
v.edge,v.at=e,t
return true
end
function D.separate(v,a)
if abs(a.y-v.y)>5 then return false end
local ox,oz=a.x-v.x,a.z-v.z
local u,w=sin(v.yaw),cos(v.yaw)
local x,z=ox*w+oz*u,ox*u-oz*w
local sa=abs(sin(v.yaw-a.yaw))
local width,length=6.83+sa*(3.8+(a.extra or 0)),15.44-sa*3.95+(1-sa)*(a.extra or 0)
local px,pz=width-abs(x),length-abs(z)
if px<=0 or pz<=0 then return false end
local along=a.velocity*cos(v.yaw-a.yaw)
if px/width<pz/length then
local s=(x>0 and 1 or -1)*(px+.06)
v.x,v.z=v.x-s*w,v.z-s*u
else
local s=(z>0 and 1 or -1)*(pz+.06)
v.x,v.z=v.x-s*u,v.z+s*w
if z>0 and v.speed>along then v.speed=along*.92 end
if z<0 and v.speed<along then v.speed=along end
end
return true
end
function D.contact(v,a,dx,dz)
local ox,oz=a.x-v.x,a.z-v.z
if abs(a.y-v.y)>5 then return false end
local u,w=sin(v.yaw),cos(v.yaw)
local x,z=ox*w+oz*u,ox*u-oz*w
local sx,sz=(dx or 0)*w+(dz or 0)*u,(dx or 0)*u-(dz or 0)*w
local sa=abs(sin(v.yaw-a.yaw))
local width,length=6.83+sa*(3.8+(a.extra or 0)),15.44-sa*3.95+(1-sa)*(a.extra or 0)
local first,last,side=0,1,false
local function slab(p,d,k,edge)
if abs(d)<.00001 then return abs(p)<=k end
local a0,b0=(p-k)/d,(p+k)/d
local entry=min(a0,b0)
first=max(first,entry)
if max(a0,b0)<last then last=max(a0,b0)side=edge end
return first<=last
end
if not slab(x,sx,width,true)or not slab(z,sz,length,false)then return false end
x,z=x-sx*last,z-sz*last
local dv=v.speed*cos(v.travel-v.yaw)-(v.twist or 0)*x-a.velocity*cos(v.yaw-a.yaw)
local lat=v.speed*sin(v.travel-v.yaw)+(v.twist or 0)*z-a.velocity*sin(a.yaw-v.yaw)
if last==1 then side=abs(x)/width>abs(z)/length and abs(lat)>abs(dv)*.42 end
local closing=side and lat*x>0 or not side and dv*z>0
if not closing then return false end
local power=side and abs(lat)*.9+abs(dv)*.16 or abs(dv)*.81+abs(lat)*.18
local mass=a.mass or 1550
power=power*2*mass/(mass+(v.mass or 1550))
local lever=side and z/length or x/width
power=power/(1+.24*lever*lever)
local hit=D.impact(v,power,side and(x<0 and -1 or 1)or x/width,
side and clamp(z/length,-.56,.56)or(z>0 and 1 or -1),"traffic")
if hit then
v.speed=clamp(v.speed-dv*(side and .23 or .59)*2*mass/(mass+(v.mass or 1550)),-38,max(41,abs(v.speed)))
v.travel=turn(v.yaw+(x<0 and .14 or -.14)*v.impact*(side and 1.6 or 1))
D.separate(v,a)
return true
end
return false
end
return D

end)() end
MODS.Geometry=function(game,script,require) return (function()
local G={count=0}
local V,C=Vector3.new,CFrame.new
local M=Enum.Material
local smooth=M.SmoothPlastic
local function col(h)
if type(h)~="number"then return h end
return Color3.fromRGB(math.floor(h/65536)%256,math.floor(h/256)%256,h%256)
end
G.color=col
function G.group(parent,name)
local obj=Instance.new("Model")
obj.Name=name
obj.Parent=parent
return obj
end
function G.part(parent,cf,size,color,material,shape,trans,reflect)
local solid=G.capture and G.capture.add(cf,size,material,shape,G.batch)
local p=Instance.new(shape=="W"and "WedgePart"or "Part")
p.Anchored=true
p.CanCollide=false
p.CanTouch=false
p.CanQuery=false
if solid and G.solid and(size.Y<14 or math.max(size.X,size.Z)<3)then p.CanCollide=true end
p.TopSurface=Enum.SurfaceType.Smooth
p.BottomSurface=Enum.SurfaceType.Smooth
if shape and shape~="W"then p.Shape=shape end
p.Size=size
p.CFrame=cf
p.Color=col(color)
p.Material=material or smooth
p.CastShadow=not(p.Material==M.Neon or trans or size.X*size.Y*size.Z<.14)
if trans then p.Transparency=trans end
if reflect then p.Reflectance=reflect end
p.Parent=parent
G.count=G.count+1
return p
end
function G.root(parent,name)
local m=G.group(parent,name)
local p=G.part(m,C(),V(.1,.1,.1),0,nil,nil,1)
p.Name="Origin"
m.PrimaryPart=p
return m
end
function G.line(parent,a,b,w,colr,mat,h,alpha)
local dir=b-a
if dir.Magnitude<.001 then return end
local mid=(a+b)*.5
local up=math.abs(dir.Unit.Y)>.999 and V(0,0,1)or V(0,1,0)
return G.part(parent,CFrame.lookAt(mid,b,up),V(w,h or w,dir.Magnitude+.012),colr,mat,nil,alpha)
end
function G.tri(parent,a,b,c,color,mat,alpha,refl,thick,pair,frame)
local ab,ac,bc=b-a,c-a,c-b
local u,v,w=ab:Dot(ab),ac:Dot(ac),bc:Dot(bc)
if u>v and u>w then a,c=c,a elseif v>w and v>u then a,b=b,a end
ab,ac,bc=b-a,c-a,c-b
local n=ac:Cross(ab)
if n.Magnitude<.000001 or bc.Magnitude<.00001 then
if pair then for j=1,2 do if pair[j]then pair[j].Transparency=1 end end end
return
end
local right=n.Unit
local up=bc:Cross(right).Unit
local back=bc.Unit
local height=math.abs(ab:Dot(up))
local function half(index,cf,len)
local old=pair and pair[index]
if len<=.002 or height<.002 then
if old then old.Transparency=1 end
return
end
local size=V(thick or .025,height,len)
if frame then cf=frame*cf end
if old then
old.Size=size
old.CFrame=cf
old.Transparency=alpha or 0
else
local p=G.part(parent,cf,size,color,mat,"W",alpha,refl)
if pair then pair[index]=p end
end
end
half(1,CFrame.fromMatrix((a+b)/2,right,up,back),math.abs(ab:Dot(back)))
half(2,CFrame.fromMatrix((a+c)/2,-right,up,-back),math.abs(ac:Dot(back)))
end
function G.quad(parent,a,b,c,d,...)
G.tri(parent,a,b,c,...)
G.tri(parent,c,d,a,...)
end
function G.sign(part,text,fg,face,res)
local gui=Instance.new("SurfaceGui")
gui.Face=face or Enum.NormalId.Front
gui.SizingMode=Enum.SurfaceGuiSizingMode.FixedSize
gui.CanvasSize=Vector2.new(res or 650,150)
gui.LightInfluence=.1
gui.MaxDistance=650
gui.Parent=part
local label=Instance.new("TextLabel")
label.Size=UDim2.fromScale(.94,.88)
label.Position=UDim2.fromScale(.03,.06)
label.Text=text
label.BackgroundTransparency=1
label.Font=Enum.Font.GothamBold
label.TextColor3=col(fg)
label.TextScaled=true
label.Parent=gui
return label
end
local forest={}
function G.prepareLeaves()
if G.requested or G.quality<3 then return end
G.requested=true
task.spawn(function()
local ok=pcall(function()
local service=game:GetService("AssetService")
for species=1,7 do
local data=require(script.Parent["Tree"..species])
local group={}
for k,raw in ipairs(data)do
local mesh=service:CreateEditableMesh()
if not mesh then return end
local lo,hi=V(2,2,2),V(-2,-2,-2)
local function vertex(i)
local x,y,z=raw[i],raw[i+1],raw[i+2]
lo=V(math.min(x,lo.X),math.min(y,lo.Y),math.min(z,lo.Z))
hi=V(math.max(x,hi.X),math.max(y,hi.Y),math.max(z,hi.Z))
return mesh:AddVertex(V(x,y,z))
end
for i=1,#raw,9 do
local a,b,c=vertex(i),vertex(i+3),vertex(i+6)
mesh:AddTriangle(a,b,c)
if k>1 then mesh:AddTriangle(c,b,a)end
end
local part=service:CreateMeshPartAsync(Content.fromObject(mesh))
part.Name="Canopy"..species
part.Anchored=true part.CanCollide=false part.CanTouch=false part.CanQuery=false
part.Material=k==1 and M.Wood or M.LeafyGrass
group[k]={mesh=mesh,part=part,center=(lo+hi)*.5,size=hi-lo}
end
forest[species]=group
end
end)
if forest[1]then G.leafMesh=forest end
end)
end
G.sway=setmetatable({},{__mode="k"})
local cultivars={
{.27,.61,0x54693C,0x758548},{.36,.51,0x395339,0x687D49},
{.19,.71,0x455E33,0x799458},{.33,.68,0x355B47,0x567957},
{.31,.52,0x4C623B,0x788749},{.23,.56,0x384E33,0x516844},
{.39,.59,0x476039,0x758151},{.25,.78,0x455933,0x62743D},
{.30,.61,0x485F4A,0x778958},{.38,.49,0x50592F,0x899656}}
function G.tree(m,t,h,id,q)
local A,s,c=CFrame.Angles,math.sin,math.cos
local sp=cultivars[1+id%#cultivars]
local spread=sp[1]*(1+.17*s(19*id))
local bark=({0x675846,0x443D37,0x63544A,0x776659})[1+id%4]
local sample=forest[h<14 and 7 or 1+id%6]
if sample and q>=3 then
local cf=t*A(0,id*2.39,0)
for k,g in ipairs(sample)do
local part=g.part:Clone()
part.Color=col(k==1 and bark or k==2 and sp[3]or sp[4])
part.Size=g.size*h
part.CFrame=cf*C(g.center*h)
part.Parent=m
if k>1 and q==4 then G.sway[part]=part.CFrame end
end
return
end
local bend=V(.053*s(id*6),.32,.041*c(id*3))
local function limb(a,b,r)
G.line(m,t*(a*h),t*(b*h),h*r,bark,M.Wood,r*h*.86)
end
limb(V(),bend,.052)
limb(bend,V(-bend.X,.73,bend.Z),.034)
local n=({3,5,7,10})[q]
for j=1,n do
local phase=j*2.39996+id
local height=((j*7+id)%11)/10
local r=spread*(1-.82*height)
local endp=V(c(phase)*r,.47+height*sp[2]*.74,s(phase)*r)
local fork=bend:Lerp(endp,.46)-V(0,.026,0)
if q>1 then limb(bend,fork,.025)limb(fork,endp,.016)else limb(bend,endp,.02)end
local width=spread*h*(q==1 and 1.48 or 1.08)
local node=t*C(endp*h)*A(.21*s(phase),phase,.28*c(id+j))
for k=1,(q==1 and 2 or 3)do
local pivot=node*A(.16*k,k*2.094,.12*k)
G.part(m,pivot*C(0,h*(.041*k-.09),-.11*width),V(width*(1-k*.092),h*(.106+.014*k),width*.91),
k==3 and sp[4]or sp[3],M.LeafyGrass,"W")
end
if q>=3 then
local twig=endp+V(.117*s(phase),.124,-.117*c(phase))
limb(fork,twig,.009)
for k=1,q do
G.part(m,t*C(twig*h)*A(.44,k*2+phase,.37)*C(0,.008*h*k,-.071*h),V(.091*h,.054*h,.134*h),sp[4],M.LeafyGrass,"W")
end
end
end
end
local night={on=false,brightness=1.7,windows={},roads={},lit={},budget=0}
G.night=night
local WINDOWS={132878661592685,74758429085623,97362279243463,98361488792462}
local ROAD_GLOW,NEON_SMEAR=136118336452136,76242093333322
local function holder(parent,cf,size)
local p=Instance.new("Part")
p.Name="NightGlass"
p.Anchored=true p.CanCollide=false p.CanTouch=false p.CanQuery=false p.CastShadow=false
p.Transparency=1 p.Size=size p.CFrame=cf
p.Parent=parent
return p
end
local function surface(p,face,ppu,reach)
local gui=Instance.new("SurfaceGui")
gui.Face=face
gui.LightInfluence=0
gui.Brightness=night.brightness
gui.SizingMode=Enum.SurfaceGuiSizingMode.PixelsPerStud
gui.PixelsPerStud=ppu
gui.ClipsDescendants=true
pcall(function()gui.MaxDistance=reach or 1500 end)
gui.Enabled=night.on
gui.Parent=p
return gui
end
local function image(gui,id,tile,color,alpha)
local img=Instance.new("ImageLabel")
img.BackgroundTransparency=1
img.Size=UDim2.fromScale(1,1)
img.Image="rbxassetid://"..id
img.ScaleType=Enum.ScaleType.Tile
img.TileSize=tile
img.ImageColor3=color or Color3.new(1,1,1)
img.ImageTransparency=alpha or 0
img.Parent=gui
return img
end
function G.glaze(parent,cf,w,h,spacing,id,reach)
if(G.quality or 3)<2 or w<8 or h<8 then return end
local p=holder(parent,cf,V(w,h,.05))
local ppu=reach and 1 or(G.quality or 3)>=4 and 3 or 2
local gui=surface(p,Enum.NormalId.Front,ppu,reach)
image(gui,WINDOWS[id%#WINDOWS+1],UDim2.fromOffset(spacing*8*ppu,14*8*ppu))
night.windows[#night.windows+1]=gui
return p
end
function G.wetRoad(part)
night.roads[#night.roads+1]=part
end
function night.set(on)
night.on=on
for i=#night.windows,1,-1 do
local gui=night.windows[i]
if gui.Parent then gui.Enabled=on else table.remove(night.windows,i)end
end
if not on then
for road,p in pairs(night.lit)do p:Destroy()night.lit[road]=nil end
end
end
local function pool(road)
local s=road.Size
local p=holder(road.Parent,road.CFrame*CFrame.new(0,s.Y*.5+.075,0),V(s.X-1,.02,s.Z))
p.Name="WetLight"
local gui=surface(p,Enum.NormalId.Top,1)
gui.Brightness=1.2
gui.Enabled=true
image(gui,ROAD_GLOW,UDim2.fromOffset(math.max(20,s.X-1),120),Color3.fromRGB(255,186,116),.3)
if(G.quality or 3)>=3 then image(gui,NEON_SMEAR,UDim2.fromOffset(170,210),Color3.new(1,1,1),.45)end
return p
end
function night.update(x,z)
if not night.on or(G.quality or 3)<2 or G.effects==false then
if next(night.lit)then night.set(night.on)end
return
end
local q=G.quality or 3
local radius=({0,330,520,720})[q]
local cap=({0,24,48,80})[q]
local count=0
for road,p in pairs(night.lit)do
if not road.Parent then p:Destroy()night.lit[road]=nil
else
local pos=road.CFrame.Position
if(pos.X-x)^2+(pos.Z-z)^2>(radius+200)^2 then p:Destroy()night.lit[road]=nil else count=count+1 end
end
end
local added=0
for _,road in ipairs(night.roads)do
if count>=cap or added>=6 then break end
if road.Parent and not night.lit[road]then
local pos=road.CFrame.Position
local reach=radius+road.Size.Z*.5
if(pos.X-x)^2+(pos.Z-z)^2<reach*reach then
night.lit[road]=pool(road)count=count+1 added=added+1
end
end
end
end
G.kits={}
local KITS=G.kits
G.GRIDS={
civic_skin={x={-3.515,-1.738,0.04,1.817,3.595},y={0,2.461,4.922},z={-7.88,-6.622,-5.364,-4.105,-2.847,-1.589,-0.331,0.927,2.185,3.443,4.701,5.96,7.218}},
m3_skin={x={-3.618,-1.81,-0.003,1.805,3.613},y={0,2.401,4.802},z={-7.822,-6.447,-5.072,-3.697,-2.322,-0.947,0.428,1.803,3.178,4.553,5.928,7.303,8.678}},
challenger_skin={x={-3.871,-1.935,0,1.935,3.871},y={0,2.564,5.129},z={-8.752,-7.252,-5.752,-4.252,-2.752,-1.252,0.248,1.748,3.248,4.748,6.248,7.748,9.248}},
porsche911_skin={x={-3.573,-1.787,-0,1.787,3.573},y={0,2.313,4.626},z={-8.01,-6.661,-5.312,-3.963,-2.614,-1.264,0.085,1.434,2.783,4.133,5.482,6.831,8.18}},
goblin_skin={x={-4.032,-2.016,-0,2.016,4.032},y={0,2.164,4.329},z={-8.846,-7.438,-6.029,-4.621,-3.213,-1.804,-0.396,1.012,2.421,3.829,5.237,6.646,8.054}},
taxi_skin={x={-3.623,-1.812,0,1.812,3.623},y={0,3.093,6.185},z={-8.536,-6.977,-5.419,-3.861,-2.302,-0.744,0.814,2.373,3.931,5.489,7.048,8.606,10.164}},
gourami_skin={x={-3.469,-1.735,0,1.735,3.469},y={0,2.427,4.853},z={-8.414,-6.905,-5.397,-3.889,-2.38,-0.872,0.636,2.145,3.653,5.161,6.67,8.178,9.686}},
taxi_lod_skin={x={-3.551,0,3.551},y={0,4.949},z={-8.535,-5.418,-2.302,0.815,3.931,7.048,10.164}},
gourami_lod_skin={x={-3.429,0,3.429},y={0,4.853},z={-8.406,-5.395,-2.384,0.627,3.638,6.649,9.66}},
}
local function hex(n)
local h=n:match("_(%x%x%x%x%x%x)")
return h and tonumber(h,16)or 0x808080
end
function G.kit(name)
if KITS[name]~=nil then return KITS[name]or nil end
if not game then return nil end
local shelf=game:GetService("ReplicatedStorage"):FindFirstChild("NYDAssets")
local m=shelf and shelf:FindFirstChild(name)
if not m then return nil end
local ref
for _,p in ipairs(m:GetDescendants())do
if p:IsA("BasePart")and p.Name:find("REF",1,true)then ref=p break end
end
if not ref or ref.Size.X<=0 then KITS[name]=false return nil end
local k=.2/ref.Size.X
local inv=ref.CFrame:Inverse()
local turn=CFrame.Angles(0,math.pi,0)
local kit={body={},wheels={FR={},FL={},RR={},RL={}},name=name}
for _,p in ipairs(m:GetDescendants())do
if p:IsA("MeshPart")and p~=ref then
local rel=inv*p.CFrame
local entry={part=p,cf=turn*CFrame.new(rel.Position*k)*rel.Rotation,size=p.Size*k,color=hex(p.Name)}
local corner,cat=p.Name:match("W([FR][RL])(%u)_")
local scat=p.Name:match("^S(%u)%d%d_")
local panel=p.Name:match("^D(%u%u)%d_")
if panel then
entry.cat="P"entry.panel=panel
table.insert(kit.body,entry)
elseif scat then
entry.cat=scat entry.skinned=true
table.insert(kit.body,entry)
elseif corner then
entry.cat=cat
table.insert(kit.wheels[corner],entry)
else
entry.cat=p.Name:match("(%u)%d%d%d%d")or "X"
table.insert(kit.body,entry)
end
end
end
if#kit.body<4 or#kit.wheels.FR==0 then KITS[name]=false return nil end
kit.grid=G.GRIDS[name]
if kit.grid then
local skinned=false
for _,e in ipairs(kit.body)do if e.skinned then skinned=true break end end
if not skinned then kit.grid=nil end
end
print("[NYD] kit",name,"scale",string.format("%.3f",k),"parts",#kit.body,kit.grid and "skinned"or "rigid")
KITS[name]=kit
return kit
end
local CAT={
G={0x0E131A,Enum.Material.Glass,.28,.22},
J={0xE6EBF2,Enum.Material.Glass,.5,.3}, 
V={0x8E0E14,Enum.Material.Glass,.18,.22}, 
C={nil,Enum.Material.Metal,0,.32},
T={0x15171A,Enum.Material.SmoothPlastic,0,0},
K={nil,Enum.Material.SmoothPlastic,0,.04},
L={0xF2F5FF,Enum.Material.Neon,0,0},
R={0xB8101A,Enum.Material.Neon,0,0},
A={0xFF9A30,Enum.Material.SmoothPlastic,0,.1},
M={nil,Enum.Material.Metal,0,.18},
I={nil,Enum.Material.SmoothPlastic,0,0},
X={nil,Enum.Material.SmoothPlastic,0,.05},
}
G.CRACK_A="rbxassetid://84775564205021"
G.CRACK_B="rbxassetid://72890605710660"
G.SCRATCH="rbxassetid://135974462781810"
local function faceToward(cf,dir)
local l=cf:VectorToObjectSpace(dir)
local ax,ay,az=math.abs(l.X),math.abs(l.Y),math.abs(l.Z)
if ax>=ay and ax>=az then return l.X>0 and Enum.NormalId.Right or Enum.NormalId.Left
elseif ay>=az then return l.Y>0 and Enum.NormalId.Top or Enum.NormalId.Bottom end
return l.Z>0 and Enum.NormalId.Back or Enum.NormalId.Front
end
function G.damageOverlay(p,cf,dir,image,tiled)
if not image or not p or not p.Parent then return end
local face=faceToward(cf,dir)
local name=tiled and "Scrapes"or "Cracks"
for _,d in ipairs(p:GetChildren())do if d.Name==name and d.Face==face then return d end end
local d=Instance.new(tiled and "Texture"or "Decal")
d.Name=name d.Texture=image d.Face=face
if tiled then d.StudsPerTileU=6 d.StudsPerTileV=6 d.Transparency=.12 end
d.Parent=p
return d
end
G.GLASS_DIR={Vector3.new(0,.35,-1),Vector3.new(-1,0,0),Vector3.new(1,0,0),Vector3.new(0,.35,1)}
local TEXSHEEN={C=.28,M=.14,K=.05,X=.05,T=0,I=0,E=.04,U=0}
local function textured(p,e)
if TEXSHEEN[e.cat]==nil or not p:IsA("MeshPart")then return end
local ok,tid=pcall(function()return p.TextureID end)
if not ok or tid==nil or tid==""then return end
p.Color=Color3.new(1,1,1)p.MaterialVariant=""
p.Material=(e.cat=="C"or e.cat=="M")and Enum.Material.Metal or Enum.Material.SmoothPlastic
p.Reflectance=TEXSHEEN[e.cat]
end
local function dress(p,e,paint)
p.Anchored=true p.CanCollide=false p.CanTouch=false p.CanQuery=false
for _,d in ipairs(p:GetChildren())do if d:IsA("SurfaceAppearance")then d:Destroy()end end
if e.cat=="P"then
p.Color=paint p.Material=Enum.Material.SmoothPlastic p.Reflectance=.2
if G.carVariants then p.MaterialVariant="NYDCarPaint"p.Reflectance=.21 end
else
local c=CAT[e.cat]or CAT.X
local col=c[1]or e.color
if e.cat=="K"or e.cat=="I"then
local r,g,b=math.floor(col/65536)%256,math.floor(col/256)%256,col%256
if r+g+b>240 then col=0x1A1D22 end
end
p.Color=G.color(col)p.Material=c[2]p.Transparency=c[3]p.Reflectance=c[4]
if G.carVariants then
if e.cat=="C"then p.Material=Enum.Material.Metal p.MaterialVariant="NYDChrome"p.Reflectance=.35
elseif e.cat=="M"then p.Material=Enum.Material.Metal p.MaterialVariant="NYDRim"p.Reflectance=0
elseif e.cat=="T"then p.Material=Enum.Material.Plastic p.MaterialVariant="NYDRubber"p.Reflectance=0
elseif e.cat=="K"then p.Material=Enum.Material.Plastic p.MaterialVariant="NYDTrim"p.Reflectance=0
elseif e.cat=="G"then p.Reflectance=math.max(p.Reflectance,.38)end
end
end
textured(p,e)
p.CastShadow=e.cat~="G"and e.size.Magnitude>1.2
p.Size=e.size
end
local Debris=game and game:GetService("Debris")
local function debrisFolder()
local f=workspace:FindFirstChild("NYDDebris")
if not f then f=Instance.new("Folder")f.Name="NYDDebris"f.Parent=workspace end
return f
end
local liveDebris=0
local TEAR={BF={"front",.5},HD={"front",.72},TK={"rear",.7},BR={"rear",.5},DL={"left",.68},DR={"right",.68}}
local function channel(v,name)
if name=="front"then return v.front or 0 elseif name=="rear"then return v.rear or 0
elseif name=="left"then return v.damage[3]or 0 else return v.damage[4]or 0 end
end
local flying={}
local flyConn
local function flyStep(dt)
dt=math.min(dt,.05)
local params
for p,s in pairs(flying)do
if not p.Parent or os.clock()>s.die then flying[p]=nil
else
s.v=s.v+Vector3.new(0,-150*dt,0)
local cf=p.CFrame
local pos=cf.Position+s.v*dt
local rot=cf.Rotation*CFrame.Angles(s.w.X*dt,s.w.Y*dt,s.w.Z*dt)
if pos.Y-s.half<=s.ground then
pos=Vector3.new(pos.X,s.ground+s.half,pos.Z)
if s.v.Y<-14 then
s.v=Vector3.new(s.v.X*.55,-s.v.Y*.3,s.v.Z*.55)s.w=s.w*.55
else
local k=math.max(0,1-dt*5)
s.v=Vector3.new(s.v.X*k,0,s.v.Z*k)s.w=s.w*k
local _,yaw=rot:ToOrientation()
rot=rot:Lerp(CFrame.Angles(0,yaw,0),math.min(1,dt*8))
if s.v.Magnitude<.4 then p.CFrame=CFrame.new(pos)*rot flying[p]=nil continue end
end
end
p.CFrame=CFrame.new(pos)*rot
end
end
if next(flying)==nil and flyConn then flyConn:Disconnect()flyConn=nil end
end
local function fling(p,frame,velocity,push,life)
p.Anchored=true p.CanCollide=false p.CanTouch=false p.CanQuery=false
p.Parent=debrisFolder()
local pos=p.CFrame.Position
local ground=frame.Position.Y-1.5
pcall(function()
local params=RaycastParams.new()
params.FilterType=Enum.RaycastFilterType.Include
local list={}
for _,name in ipairs({"MidtownPatrol","PatrolGround"})do local f=workspace:FindFirstChild(name)if f then list[#list+1]=f end end
for _,c in ipairs(workspace:GetChildren())do if c.Name=="PatrolGround"or c.Name=="PatrolCover"then list[#list+1]=c end end
params.FilterDescendantsInstances=list
local hit=workspace:Raycast(pos+Vector3.new(0,4,0),Vector3.new(0,-80,0),params)
if hit then ground=hit.Position.Y end
end)
local s=p.Size
flying[p]={v=velocity+push,w=Vector3.new(math.random()-.5,math.random()-.5,math.random()-.5)*12,
ground=ground,half=math.min(s.X,s.Y,s.Z)/2,die=os.clock()+life}
if not flyConn and game then pcall(function()flyConn=game:GetService("RunService").Heartbeat:Connect(flyStep)end)end
if Debris then Debris:AddItem(p,life)end
end
local function panelChunks(p,frame,velocity,push,life)
if not workspace then return end
if p:GetAttribute("Torn")then
p:SetAttribute("PanelAlpha",p.Transparency)
p:SetAttribute("PanelSolid",p.CanCollide)
p:SetAttribute("PanelQuery",p.CanQuery)
end
p.Transparency=1
p.CanCollide=false p.CanQuery=false
local s=p.Size
local dims={s.X,s.Y,s.Z}
table.sort(dims)
local thin=math.clamp(dims[1]*.18,.08,.22)
local pieces=dims[3]>5 and 3 or 2
for i=1,pieces do
local c=Instance.new("Part")
c.Name="PanelPiece"
c.Size=Vector3.new(math.max(.4,dims[3]/pieces*(1+math.random()*.25)),thin,math.max(.4,dims[2]*(.75+math.random()*.3)))
c.Color=p.Color c.Material=Enum.Material.SmoothPlastic c.Reflectance=.12
c.TopSurface=Enum.SurfaceType.Smooth c.BottomSurface=Enum.SurfaceType.Smooth
local off=CFrame.new((i-(pieces+1)/2)*dims[3]/pieces*.8,0,0)
c.CFrame=p.CFrame*off*CFrame.Angles((math.random()-.5)*.6,(math.random()-.5)*.6,(math.random()-.5)*.6)
local edge=Instance.new("Part") 
edge.Size=Vector3.new(c.Size.X*.96,.03,c.Size.Z*.96)edge.Color=Color3.fromRGB(40,40,42)edge.Material=Enum.Material.Metal
edge.CFrame=c.CFrame*CFrame.new(0,-thin/2-.016,0)edge.CanCollide=false edge.Massless=true edge.CanQuery=false
local w=Instance.new("WeldConstraint")w.Part0=c w.Part1=edge w.Parent=edge
edge.Parent=c
fling(c,frame,velocity,push*(.8+math.random()*.45),life)
end
end
function G.shards(frame,at,normal,velocity,paint,power,glassy)
if not workspace or G.effects==false then return end
local q=G.quality or 3
local count=math.floor(math.clamp((4+power*26)*({.25,.5,1,1.4})[q],2,40))
if liveDebris>140 then count=math.min(count,4)end
for i=1,count do
local glass=glassy and i%3==0
local p=Instance.new(i%4==0 and "WedgePart"or "Part")
p.Size=Vector3.new(.15+math.random()*.5,.05+math.random()*.12,.15+math.random()*.55)
p.Color=glass and Color3.fromRGB(170,205,220)or(i%3==1 and Color3.fromRGB(28,30,34)or paint)
p.Material=glass and Enum.Material.Glass or Enum.Material.SmoothPlastic
p.Transparency=glass and .35 or 0
p.CastShadow=false
local spread=Vector3.new(math.random()-.5,math.random()*.8,math.random()-.5)*2.2
p.CFrame=frame*CFrame.new(at+spread*.4)*CFrame.Angles(math.random()*6,math.random()*6,math.random()*6)
local dir=(frame:VectorToWorldSpace(normal)+frame:VectorToWorldSpace(spread)*.6).Unit
liveDebris=liveDebris+1
task.delay(7,function()liveDebris=liveDebris-1 end)
fling(p,frame,velocity*.55,dir*(12+math.random()*28)*(.5+power),6+math.random()*3)
end
end
local function emitter(parent,kind)
local e=Instance.new("ParticleEmitter")
e.Name=kind
if kind=="Smoke"then
e.Texture="rbxasset://textures/particles/smoke_main.dds"
e.Color=ColorSequence.new(Color3.fromRGB(200,200,200),Color3.fromRGB(70,70,72))
e.Size=NumberSequence.new({NumberSequenceKeypoint.new(0,.8),NumberSequenceKeypoint.new(1,5)})
e.Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,.55),NumberSequenceKeypoint.new(1,1)})
e.Lifetime=NumberRange.new(1.6,3)e.Speed=NumberRange.new(3,6)e.SpreadAngle=Vector2.new(25,25)
e.Acceleration=Vector3.new(0,4,0)e.RotSpeed=NumberRange.new(-40,40)
else
e.Texture="rbxasset://textures/particles/fire_main.dds"
e.Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromRGB(255,220,140)),ColorSequenceKeypoint.new(.4,Color3.fromRGB(255,120,30)),ColorSequenceKeypoint.new(1,Color3.fromRGB(120,30,10))})
e.LightEmission=1
e.Size=NumberSequence.new({NumberSequenceKeypoint.new(0,1.6),NumberSequenceKeypoint.new(1,.2)})
e.Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,.1),NumberSequenceKeypoint.new(1,1)})
e.Lifetime=NumberRange.new(.4,.9)e.Speed=NumberRange.new(4,8)e.SpreadAngle=Vector2.new(20,20)
e.Acceleration=Vector3.new(0,6,0)
end
e.EmissionDirection=Enum.NormalId.Top
e.Rate=0
e.Parent=parent
return e
end
function G.wreckTraffic(obj,d,velocity,power,at)
if not obj or not obj.Parent or not workspace then return end
local frame=obj:GetPivot()
local ch={front=math.max(d[1],d[2]),rear=math.max(d[5],d[6]),left=d[3],right=d[4]}
local paint,glassy=nil,false
for _,p in ipairs(obj:GetChildren())do
if p:IsA("BasePart")then
local panel=p:GetAttribute("Panel")
if panel then
paint=paint or p.Color
local rule=TEAR[panel]
if rule and ch[rule[1]]>=rule[2]*.8 and not p:GetAttribute("Torn")then
p:SetAttribute("Torn",true)
local out=p.CFrame.Position-frame.Position
out=Vector3.new(out.X,0,out.Z)
local push=(out.Magnitude>.1 and out.Unit or frame.LookVector)*(10+power*24)+Vector3.new(0,panel=="HD"and 17 or 7,0)
if p:IsA("MeshPart")and obj:GetAttribute("Kit")then
local alpha=p.Transparency
p:SetAttribute("PanelAlpha",alpha)p:SetAttribute("PanelSolid",p.CanCollide)p:SetAttribute("PanelQuery",p.CanQuery)
local c=p:Clone()
for _,b in ipairs(c:GetDescendants())do if b:IsA("Bone")then b:Destroy()end end
p.Transparency=1 p.CanCollide=false p.CanQuery=false
fling(c,frame,velocity,push,12)
else
panelChunks(p,frame,velocity,push,12)
end
end
elseif p:GetAttribute("Glass")then glassy=true end
end
end
local rel=frame:PointToObjectSpace(at)
local normal=Vector3.new(rel.X,.3,rel.Z)
G.shards(frame,rel,normal.Magnitude>.1 and normal.Unit or Vector3.yAxis,velocity,paint or Color3.fromRGB(120,120,120),math.clamp(power,0,1),glassy)
if ch.front>.55 and obj.PrimaryPart and not obj.PrimaryPart:FindFirstChild("WreckSmoke")then
local a=Instance.new("Attachment")a.Name="WreckSmoke"
a.Position=obj.PrimaryPart.CFrame:PointToObjectSpace(frame*Vector3.new(0,3,-6))
a.Parent=obj.PrimaryPart
local e=emitter(a,"Smoke")e.Rate=ch.front>.8 and 22 or 10
if ch.front>.9 then local f=emitter(a,"Fire")f.Rate=18 end
end
end
function G.explodeCar(obj)
if not obj or not obj.Parent or not workspace then return end
local frame=obj:GetPivot()
local boom=Instance.new("Explosion")
boom.BlastPressure=0 boom.BlastRadius=8 boom.DestroyJointRadiusPercent=0 boom.ExplosionType=Enum.ExplosionType.NoCraters
boom.Position=frame.Position+Vector3.new(0,2.5,0)
boom.Parent=workspace
G.wreckTraffic(obj,{1,1,1,1,1,1},Vector3.new(0,22,0),1.2,frame.Position+Vector3.new(0,1.5,0))
for _,p in ipairs(obj:GetDescendants())do
if p:IsA("BasePart")and p.Transparency<1 then
if p:GetAttribute("Glass")then
if p:GetAttribute("Alpha0")==nil then p:SetAttribute("Alpha0",p.Transparency)end
p.Transparency=1
else
if p:GetAttribute("Paint0")==nil then p:SetAttribute("Paint0",p.Color)end
p.Color=p.Color:Lerp(Color3.fromRGB(18,16,14),.78)
end
end
end
local root=obj.PrimaryPart
if root then
local a=root:FindFirstChild("WreckSmoke")or Instance.new("Attachment")
a.Name="WreckSmoke"a.Parent=root
if not a:FindFirstChild("Fire")then local f=emitter(a,"Fire")f.Name="Fire"f.Rate=34 end
local light=Instance.new("PointLight")light.Name="Burn"light.Color=Color3.fromRGB(255,140,60)light.Range=26 light.Brightness=3 light.Parent=a
end
end
function G.carShot(obj,part,pos,state)
if not obj or state.burnt then return false end
state.hp=(state.hp or 16)-1
if part:GetAttribute("Glass")and part.Transparency<1 then
part:SetAttribute("Alpha0",part.Transparency)
part.Transparency=1
local frame=obj:GetPivot()
G.shards(frame,frame:PointToObjectSpace(pos),Vector3.yAxis,Vector3.zero,Color3.fromRGB(190,220,235),.35,true)
end
if state.hp<=0 then state.burnt=true G.explodeCar(obj)return true end
return false
end
function G.mendTraffic(obj)
for _,p in ipairs(obj:GetDescendants())do
if p:IsA("BasePart")then
if p:GetAttribute("Torn")then
p.Transparency=p:GetAttribute("PanelAlpha")or 0
local query=p:GetAttribute("PanelQuery")
local solid=p:GetAttribute("PanelSolid")
if query~=nil then p.CanQuery=query end
if solid~=nil then p.CanCollide=solid end
for _,key in ipairs({"PanelAlpha","PanelSolid","PanelQuery","Torn"})do p:SetAttribute(key,nil)end
end
local a0=p:GetAttribute("Alpha0")if a0~=nil then p.Transparency=a0 p:SetAttribute("Alpha0",nil)end
local c0=p:GetAttribute("Paint0")if c0~=nil then p.Color=c0 p:SetAttribute("Paint0",nil)end
end
end
local burn=obj.PrimaryPart and obj.PrimaryPart:FindFirstChild("WreckSmoke")
if burn then burn:Destroy()end
end
function G.engineBay(rig,front)
local at=Instance.new("Attachment")
at.Name="EngineBay"
at.Position=Vector3.new(0,2.6,front+3.2)
at.Parent=rig.body.PrimaryPart
local bay={smoke=emitter(at,"Smoke"),fire=emitter(at,"Fire"),light=Instance.new("PointLight")}
bay.light.Color=Color3.fromRGB(255,130,40)bay.light.Range=14 bay.light.Brightness=0 bay.light.Parent=at
return bay
end
function G.bayUpdate(bay,v)
if not bay then return end
local f=math.max(v.front or 0,(v.rear or 0)*.4)
local q=G.quality or 3
bay.smoke.Rate=f>.32 and(f-.32)*40*(q>=2 and 1 or .4)or 0
bay.smoke.Color=f>.6 and ColorSequence.new(Color3.fromRGB(90,90,92),Color3.fromRGB(25,25,27))or ColorSequence.new(Color3.fromRGB(205,205,205),Color3.fromRGB(80,80,82))
local burning=f>.82
bay.fire.Rate=burning and 26 or 0
bay.light.Brightness=burning and(2+math.random()*1.5)or 0
end
function G.leak(frame,front,kind)
if not workspace or G.effects==false then return end
local p=Instance.new("Part")
p.Name="Leak"p.Shape=Enum.PartType.Cylinder p.Anchored=true p.CanCollide=false p.CanQuery=false p.CanTouch=false p.CastShadow=false
p.Material=Enum.Material.Glass p.Reflectance=.25 p.Transparency=.25
p.Color=kind=="coolant"and Color3.fromRGB(60,200,120)or Color3.fromRGB(14,12,10)
local at=frame*CFrame.new(math.random()-.5,0,front+3.4)
local ground=at.Position.Y-(frame.Position.Y-frame.Position.Y)
p.CFrame=CFrame.new(at.X,frame.Position.Y+.04,at.Z)*CFrame.Angles(0,0,math.pi/2)
p.Size=Vector3.new(.02,.4,.4)
p.Parent=debrisFolder()
task.spawn(function()
for i=1,40 do
if not p.Parent then return end
local r=.4+i*.12
p.Size=Vector3.new(.02,r,r*1.15)
task.wait(.08)
end
end)
if Debris then Debris:AddItem(p,45)end
end
local function skeleton(model,grid,scale)
local root=Instance.new("Part")
root.Name="Skeleton"root.Size=Vector3.new(.1,.1,.1)root.Transparency=1
root.Anchored=true root.CanCollide=false root.CanTouch=false root.CanQuery=false root.CastShadow=false
root.CFrame=model.PrimaryPart.CFrame
local bones={}
for ix,x in ipairs(grid.x)do for iy,y in ipairs(grid.y)do for iz,z in ipairs(grid.z)do
local b=Instance.new("Bone")
b.Name=string.format("J%02d%02d%02d",ix-1,iy-1,iz-1)
local rest=Vector3.new(x,y,z)*scale
b.CFrame=CFrame.new(rest)
b.Visible=false
b.Parent=root
bones[#bones+1]={bone=b,rest=rest}
end end end
root.Parent=model
return bones,root
end
local function stripBones(p)
for _,d in ipairs(p:GetDescendants())do if d:IsA("Bone")then d:Destroy()end end
end
G.buildSkeleton=skeleton
function G.dent(v,x,y,z)
local d=v.damage
local sin,cos,abs,clamp=math.sin,math.cos,math.abs,math.clamp
local blend=clamp(.5+x*.154,0,1)
local forward=z<0
local i=forward and 1 or 5
local force=d[i]*(1-blend)+d[i+1]*blend
local side=clamp(x/1.1,-1,1)
local sign=forward and 1 or -1
local t=clamp((abs(z)-2.34)/5.96,0,1.15)
local middle=(d[3]*(1-blend)+d[4]*blend)*clamp(1-(z/5.86)^2,0,1)*clamp((abs(x)-.54)/2.37,0,1)
local dent=force*t
local ripple=sin(abs(z)*4.28+1.93*x+.8*y)
local crease=sin(t*math.pi)*clamp((y-1.11)/1.4,0,1)
local dz=sign*force*(t*t*2.35+t*.83+.26*ripple*sin(t*3.1))
local dy=force*(crease*(.82+.59*force)+.29*t*(ripple-.35))+.18*middle*sin(z*3+y*2)
local dx=(d[i]-d[i+1])*t*.55+side*dent*(ripple*.184+.15)
dx=dx-side*middle*(1.17+.28*cos(z*2)+.18*sin(y*5))
return x+dx,math.max(.105,y+dy*.82),z+dz
end
local function editable(p)
if not p:IsA("MeshPart")then return nil end
if(G.quality or 3)<3 or G.editFailed then return nil end
local ok,result=pcall(function()
local assets=game:GetService("AssetService")
local em=assets:CreateEditableMeshAsync(Content.fromUri(p.MeshId))
local part=assets:CreateMeshPartAsync(Content.fromObject(em))
return{em=em,part=part}
end)
if not ok then G.editFailed=true warn("NYD dents use rigid fallback:",result)return nil end
return result
end
function G.importSkin(rig,s,color,kit)
if kit.v3 then return G.importSkin3(rig,s,color,kit)end
local origin=rig.body.PrimaryPart.CFrame
local skin={alive=true,fields={},broken={},glass={},inside=false,status=s.utility and "KIT"or "MESH",model=s.series.." / "..kit.name,
loaded=0,total=#kit.body,pbr=0,hi=0,lod=G.quality<=2 and 1 or 0}
skin.parts={}
rig.kitParts={}
for _,e in ipairs(kit.body)do
local p=e.part:Clone()
stripBones(p)
dress(p,e,color)
p.CFrame=origin*e.cf
p.Parent=rig.body
if e.cat=="G"then table.insert(skin.glass,p)end
if e.cat=="R"then table.insert(rig.brakes,p)end
table.insert(skin.parts,{part=p,e=e,cf=e.cf,size=e.size})
rig.kitParts[p]=true
skin.loaded=skin.loaded+1
end
skin.hi=skin.loaded
skin.paint=color
skin.torn={}
skin.front=-8
for _,e in ipairs(kit.body)do
local z=e.cf.Position.Z-e.size.Z*.5
if z<skin.front then skin.front=z end
end
if kit.grid then
local hasPanels=false
for _,k in ipairs(skin.parts)do if k.e.panel then hasPanels=true end end
if hasPanels and workspace then skin.bay=G.engineBay(rig,skin.front)end
end
if kit.grid then
local root
skin.bones,root=skeleton(rig.body,kit.grid,1)
rig.kitParts[root]=true
skin.status="SKIN "..#skin.bones
end
function skin:camera(inside)
self.inside=inside
for _,g in ipairs(self.glass)do if g.Parent then g.LocalTransparencyModifier=inside and 1 or 0 end end
end
function skin:apply(v,D)
self.struck=true
if self.bones then
local moved=0
for _,b in ipairs(self.bones)do
local r=b.rest
local x,y,z=G.dent(v,r.X,r.Y,r.Z)
local d=Vector3.new(x,y,z)-r
if d.Magnitude>2.2 then d=d.Unit*2.2 end
b.bone.Transform=CFrame.new(d)
if d.Magnitude>.02 then moved=moved+1 end
end
local cracks={v.front,v.damage[3],v.damage[4],v.rear}
local frame=rig.body.PrimaryPart.CFrame
local heading=frame.LookVector
local velocity=heading*(v.speed or 0)
local power=math.clamp((v.hit and v.hit.force or .4),0,1.5)
local shattered=false
for _,k in ipairs(self.parts)do
local p=k.part
if p.Parent and not k.gone then
local c=k.cf.Position
if k.e.cat=="G"then
local zone=c.Z<-2 and 1 or c.Z>3 and 4 or(c.X<0 and 2 or 3)
if cracks[zone]>(zone==1 and .7 or .5)and p.Transparency<1 then
p.Transparency=1 shattered=true
G.shards(frame,c,Vector3.new(0,.4,c.Z<0 and -1 or 1),velocity,self.paint,.6,true)
end
elseif k.e.panel then
local x,y,z=G.dent(v,c.X,c.Y,c.Z)
local d=Vector3.new(x,y,z)-c
if d.Magnitude>1.8 then d=d.Unit*1.8 end
local rule=TEAR[k.e.panel]
local level=rule and channel(v,rule[1])or 0
if rule and level>rule[2]then
k.gone=true
local out=(frame:VectorToWorldSpace(Vector3.new(c.X,0,c.Z))).Unit
local lift=k.e.panel=="HD"and Vector3.new(0,18,0)or Vector3.new(0,7,0)
p.CFrame=frame*CFrame.new(d)*k.cf
panelChunks(p,frame,velocity*.6,out*(10+power*22)+lift,20)
G.shards(frame,c,Vector3.new(c.X>0 and 1 or c.X<0 and -1 or 0,.3,c.Z<0 and -1 or 1),velocity,self.paint,power,false)
table.insert(self.torn,k.e.panel)
else
local twist=CFrame.Angles(d.Y*.06,d.X*.05,d.Z*.04)
p.CFrame=frame*CFrame.new(d)*k.cf*twist
end
end
end
end
if v.hit and self.burst~=v.serial then
self.burst=v.serial
local h=v.hit
do
local at=h.side and Vector3.new((h.x or 0)<0 and -3.2 or 3.2,2,0)or Vector3.new((h.x or 0)*2.5,1.8,(h.f or 1)>0 and self.front+.5 or -self.front-.5)
local normal=h.side and Vector3.new(at.X>0 and 1 or -1,.35,0)or Vector3.new(0,.35,at.Z<0 and -1 or 1)
G.shards(frame,at,normal,velocity,self.paint,power,shattered)
end
end
return moved
end
local frame=rig.body.PrimaryPart.CFrame
local cracks={v.front,v.damage[3],v.damage[4],v.rear}
local moved=0
local work={}
for _,k in ipairs(self.parts)do
local p=k.part
if p.Parent then
local c=k.cf.Position
local to=Vector3.new(G.dent(v,c.X,c.Y,c.Z))
local shift=to-c
if k.e.cat=="G"then
local zone=c.Z<-2 and 1 or c.Z>3 and 4 or(c.X<0 and 2 or 3)
if cracks[zone]>(zone==1 and .7 or .5)then p.Transparency=1 p.CanQuery=false k.broken=true end
end
if shift.Magnitude>.02 or k.edit then
if shift.Magnitude>.02 then moved=moved+1 end
if not k.edit then
local m=shift.Magnitude
local s=m>1.6 and shift*(1.6/m)or shift
p.CFrame=frame*CFrame.new(s)*k.cf
end
table.insert(work,{k=k,shift=shift})
end
end
end
local serial=v.serial
task.spawn(function()
for _,w in ipairs(work)do
if not self.alive or v.serial~=serial then return end
local k=w.k
if not k.edit and not k.rigid then
local made=editable(k.part)
if made then
local np=made.part
np.Name=k.part.Name np.Color=k.part.Color np.Material=k.part.Material
np.Transparency=k.part.Transparency np.Reflectance=k.part.Reflectance
np.Anchored=true np.CanCollide=false np.CanTouch=false np.CanQuery=false
np.Size=k.size np.CFrame=rig.body.PrimaryPart.CFrame*k.cf np.Parent=k.part.Parent
rig.kitParts[np]=true
for i,b in ipairs(rig.brakes)do if b==k.part then rig.brakes[i]=np end end
for i,g2 in ipairs(self.glass)do if g2==k.part then self.glass[i]=np end end
k.part:Destroy()k.part=np
local em=made.em
local ids=em:GetVertices()
local lo,hi=Vector3.new(1e9,1e9,1e9),Vector3.new(-1e9,-1e9,-1e9)
local rest={}
for i,id in ipairs(ids)do local q=em:GetPosition(id)rest[i]=q lo=lo:Min(q)hi=hi:Max(q)end
local span=hi-lo
k.edit={em=em,ids=ids,rest=rest,center=(lo+hi)/2,
scale=Vector3.new(k.size.X/math.max(span.X,1e-3),k.size.Y/math.max(span.Y,1e-3),k.size.Z/math.max(span.Z,1e-3))}
else
k.rigid=true
end
end
if k.edit then
local ed=k.edit
local inv=k.cf:Inverse()
for i,id in ipairs(ed.ids)do
local q=k.cf*((ed.rest[i]-ed.center)*ed.scale)
local x,y,z=G.dent(v,q.X,q.Y,q.Z)
local back=inv*Vector3.new(x,y,z)
ed.em:SetPosition(id,back/ed.scale+ed.center)
if i%600==0 then task.wait()end
end
end
end
end)
return moved
end
function skin:release()self.alive=false end
function skin:polish()self.lod=G.quality<=2 and 1 or 0 end
return skin
end
function G.trafficModel(name,paint,scale)
local kit=G.kit(name)
if not kit then return nil end
local m=G.root(nil,"Traffic")
m:SetAttribute("Kit",name)
local color=G.color(paint)
local function place(e)
local p=e.part:Clone()
dress(p,e,color)
p.Size=e.size*scale
p.CFrame=CFrame.new(e.cf.Position*scale)*e.cf.Rotation
p.CastShadow=e.cat=="P"or e.cat=="K"or e.cat=="X"
stripBones(p)
if e.panel then p:SetAttribute("Panel",e.panel)end
if e.cat=="G"then p:SetAttribute("Glass",true)end
if e.cat=="L"or e.cat=="R"or e.cat=="A"then
p:SetAttribute("Lamp",e.cat)
p.Material=Enum.Material.Neon
p.Color=e.cat=="L"and Color3.fromRGB(255,244,224)or e.cat=="R"and Color3.fromRGB(120,8,8)or Color3.fromRGB(255,150,30)
end
p.CanQuery=true 
p.CanCollide=e.cat~="G" 
p.Parent=m
end
for _,e in ipairs(kit.body)do place(e)end
for _,list in pairs(kit.wheels)do for _,e in ipairs(list)do place(e)end end
do
local skins={Color3.fromRGB(240,200,165),Color3.fromRGB(198,140,100),Color3.fromRGB(120,82,58),Color3.fromRGB(226,180,140)}
local shirts={Color3.fromRGB(40,60,110),Color3.fromRGB(150,40,40),Color3.fromRGB(230,230,226),Color3.fromRGB(40,40,44),Color3.fromRGB(70,110,70)}
local skin=skins[math.random(#skins)]
local shirt=shirts[math.random(#shirts)]
local function body(name,size,cf,color,shape)
local b=Instance.new("Part")
b.Name=name b.Size=size*scale b.CFrame=CFrame.new(cf.Position*scale)*cf.Rotation b.Color=color
b.Material=Enum.Material.SmoothPlastic b.CanCollide=false b.CanQuery=false b.CanTouch=false b.CastShadow=false
b.Anchored=true
if shape then b.Shape=shape end
b.Parent=m
return b
end
body("DriverTorso",Vector3.new(1.5,1.6,.9),CFrame.new(-1.3,2.15,.85),shirt)
body("DriverHead",Vector3.new(.95,.95,.95),CFrame.new(-1.3,3.35,.8),skin,Enum.PartType.Ball)
body("DriverHair",Vector3.new(1,.45,1),CFrame.new(-1.3,3.72,.86),Color3.fromRGB(30,24,20))
for _,x in ipairs({-1.95,-.65})do body("DriverArm",Vector3.new(.38,.38,1.3),CFrame.new(x,2.55,.05)*CFrame.Angles(.35,0,0),shirt)end
end
if kit.grid then G.trafficBones=G.trafficBones or setmetatable({},{__mode="k"})G.trafficBones[m]={bones=(skeleton(m,kit.grid,scale)),scale=scale}end
return m
end
function G.kitWheel(kit,s,side,z)
local corner=(z<0 and "F"or "R")..(side>0 and "R"or "L")
local m=G.root(nil,z<0 and "Steer"or "Drive")
local hub=CFrame.new(side*s.track,s.rad,z)
for _,e in ipairs(kit.wheels[corner])do
local p=e.part:Clone()
dress(p,e,Color3.new(1,1,1))
p.CFrame=hub:Inverse()*e.cf
p.Parent=m
end
return m
end
G.V3={
civic_v3={grid={x={-3.513,-1.737,0.040,1.817,3.594},y={0.000,1.640,3.279,4.919},z={-7.885,-6.513,-5.140,-3.767,-2.394,-1.022,0.351,1.724,3.097,4.469,5.842,7.215}},doors={L={x=-3.041,z=-3.287,z1=1.213,y0=0.607,y1=4.529},R={x=3.07,z=-3.287,z1=1.213,y0=0.607,y1=4.529}},exhaust={{-1.11,1.031,6.86},{1.11,1.031,6.86}},dims={front=-7.84,rear=7.16,width=7.01,height=4.87,axle=4.721,rad=1.103,track=2.642},lamps={h={2.26,2.14,-7.24},t={2.51,2.87,6.68}}},
e46_v3={grid={x={-3.160,-1.580,0.000,1.580,3.160},y={0.000,1.472,2.945,4.417},z={-7.450,-6.050,-4.650,-3.250,-1.850,-0.450,0.950,2.350,3.750,5.150,6.550,7.950}},doors={L={x=-3.053,z=-3.171,z1=1.419,y0=0.592,y1=4.064},R={x=3.053,z=-3.171,z1=1.419,y0=0.592,y1=4.064}},exhaust={{-1.112,0.76,7.6},{1.112,0.76,7.6}},dims={front=-7.4,rear=7.9,width=6.27,height=4.37,axle=4.571,rad=1.077,track=2.648},lamps={h={1.73,1.83,-6.75},t={1.94,2.41,7.54}},steer={c={-1.314,2.569,-0.846},n={-0.0012,0.125,0.9922},r=0.539}},
challenger_v3={grid={x={-3.954,-1.974,0.006,1.985,3.965},y={0.000,1.784,3.569,5.353},z={-8.712,-7.075,-5.439,-3.802,-2.166,-0.530,1.107,2.743,4.379,6.016,7.652,9.288}},doors={L={x=-3.398,z=-3.511,z1=1.859,y0=0.739,y1=4.929},R={x=3.406,z=-3.511,z1=1.859,y0=0.739,y1=4.929}},exhaust={{-1.244,0.926,8.94},{1.244,0.926,8.94}},dims={front=-8.66,rear=9.24,width=7.82,height=5.3,axle=5.257,rad=1.343,track=2.962},lamps={h={2.29,2.57,-7.80},t={1.96,2.96,8.92}},steer={c={-1.355,3.388,-1.076},n={0.0102,0.3324,0.9431},r=0.683}},
porsche911_v3={grid={x={-3.575,-1.787,-0.000,1.787,3.575},y={0.000,1.542,3.084,4.626},z={-8.015,-6.542,-5.069,-3.597,-2.124,-0.651,0.822,2.294,3.767,5.240,6.712,8.185}},doors={L={x=-3.134,z=-2.783,z1=2.047,y0=0.669,y1=4.259},R={x=3.134,z=-2.783,z1=2.047,y0=0.669,y1=4.259}},exhaust={{-1.131,0.872,7.84},{1.131,0.872,7.84}},dims={front=-7.96,rear=8.14,width=7.05,height=4.58,axle=4.364,rad=1.216,track=2.692},lamps={h={2.43,2.32,-7.48},t={2.25,2.47,7.51}},steer={c={-1.189,2.734,-1.217},n={-0.0341,0.1566,0.9871},r=0.674}},
gclass_v3={grid={x={-3.833,-1.916,0.001,1.919,3.836},y={0.000,2.269,4.537,6.806},z={-8.106,-6.588,-5.069,-3.551,-2.033,-0.515,1.003,2.521,4.040,5.558,7.076,8.594}},doors={L={x=-3.363,z=-2.99,z1=1.077,y0=0.804,y1=6.287},R={x=3.365,z=-2.99,z1=1.077,y0=0.804,y1=6.287}},exhaust={{-3.358,1.108,2.619,-1.5708},{3.361,1.09,2.616,1.5708}},dims={front=-8.06,rear=8.54,width=7.57,height=6.76,axle=4.891,rad=1.462,track=2.717},lamps={h={2.41,3.60,-7.08},t={2.46,2.63,7.51}},steer={c={-1.433,4.398,-1.084},n={-0.0053,0.2844,0.9587},r=0.695}},
wraith_v3={grid={x={-3.696,-1.854,-0.012,1.830,3.672},y={0.000,1.874,3.747,5.621},z={-8.698,-6.998,-5.298,-3.598,-1.898,-0.198,1.502,3.202,4.902,6.602,8.302,10.002}},doors={L={x=-3.422,z=-3.695,z1=1.885,y0=0.764,y1=5.18},R={x=3.398,z=-3.695,z1=1.885,y0=0.764,y1=5.18}},exhaust={{-1.176,1.086,9.65},{1.176,1.086,9.65}},dims={front=-8.65,rear=9.95,width=7.27,height=5.57,axle=5.501,rad=1.389,track=2.799},lamps={h={2.14,2.71,-8.10},t={2.46,3.04,9.27}}},
taxi_t3={grid={x={-3.735,0.000,3.735},y={0.000,2.830,5.659},z={-8.747,-5.697,-2.647,0.403,3.453,6.503,9.553}},doors={L={x=-3.295,z=-3.464,z1=0.995,y0=0.64,y1=5.217},R={x=3.295,z=-3.464,z1=0.995,y0=0.64,y1=5.217}},exhaust={{-1.171,1.261,9.062},{1.171,1.261,9.062}},dims={front=-8.7,rear=9.5,width=7.37,height=5.61,axle=4.976,rad=1.163,track=2.789},lamps={h={2.47,2.40,-7.85},t={2.15,2.80,8.97}}},
corolla_t3={grid={x={-3.795,-0.000,3.795},y={0.000,2.564,5.127},z={-8.139,-5.455,-2.772,-0.089,2.595,5.278,7.961}},doors={L={x=-3.555,z=-3.202,z1=0.718,y0=0.626,y1=4.724},R={x=3.555,z=-3.202,z1=0.718,y0=0.626,y1=4.724}},exhaust={{-1.103,1.161,7.61},{1.103,1.161,7.61}},dims={front=-8.09,rear=7.91,width=7.49,height=5.08,axle=4.681,rad=1.138,track=2.626},lamps={h={2.28,2.57,-7.27},t={2.28,3.01,7.40}}},
sprinter_t3={grid={x={-3.672,-0.000,3.672},y={0.000,3.961,7.921},z={-8.658,-5.142,-1.625,1.892,5.408,8.925,12.442}},doors={L={x=-3.014,z=-4.101,z1=1.044,y0=0.621,y1=7.319},R={x=3.014,z=-4.101,z1=1.044,y0=0.621,y1=7.319}},exhaust={{-1.075,0.829,9.135},{1.075,0.829,9.135}},dims={front=-8.61,rear=9.439,width=7.24,height=7.87,axle=5.57,rad=1.13,track=2.56},lamps={h={2.35,2.93,-8.00},t={2.81,2.53,9.07}}},
eurovan_t3={grid={x={-4.376,0.007,4.389},y={0.000,4.120,8.241},z={-8.435,-5.501,-2.568,0.365,3.299,6.232,9.165}},doors={L={x=-3.484,z=-3.799,z1=0.488,y0=0.706,y1=7.617},R={x=3.497,z=-3.799,z1=0.488,y0=0.706,y1=7.617}},exhaust={{-1.234,1.49,8.774},{1.234,1.49,8.774}},dims={front=-8.38,rear=9.12,width=8.67,height=8.19,axle=5.467,rad=1.283,track=2.939},lamps={h={2.47,3.26,-7.75},t={2.21,2.74,8.97}}},
gourami_t3={grid={x={-3.462,0.000,3.462},y={0.000,2.422,4.843},z={-8.433,-5.416,-2.400,0.617,3.634,6.650,9.667}},doors={L={x=-3.16,z=-3.589,z1=0.821,y0=0.655,y1=4.455},R={x=3.161,z=-3.589,z1=0.821,y0=0.655,y1=4.455}},exhaust={{-1.124,1.135,9.32},{1.124,1.135,9.32}},dims={front=-8.38,rear=9.62,width=6.82,height=4.79,axle=5.137,rad=1.191,track=2.676},lamps={h={2.08,2.39,-8.16},t={2.36,2.74,9.00}}},
gclass_t3={grid={x={-3.833,0.001,3.836},y={0.000,3.403,6.806},z={-8.106,-5.322,-2.539,0.244,3.028,5.811,8.594}},doors={L={x=-3.363,z=-2.99,z1=1.077,y0=0.804,y1=6.287},R={x=3.365,z=-2.99,z1=1.077,y0=0.804,y1=6.287}},exhaust={{-3.358,1.108,2.619,-1.5708},{3.361,1.09,2.616,1.5708}},dims={front=-8.06,rear=8.54,width=7.57,height=6.76,axle=4.891,rad=1.462,track=2.717},lamps={h={2.38,3.55,-7.13},t={2.44,2.63,7.51}}},
police_t3={grid={x={-3.680,0.000,3.680},y={0.000,2.813,5.626},z={-8.890,-5.840,-2.790,0.260,3.310,6.360,9.410}},doors={L={x=-3.248,z=-3.411,z1=1.048,y0=0.63,y1=5.189},R={x=3.248,z=-3.411,z1=1.048,y0=0.63,y1=5.189}},exhaust={{-1.154,1.244,8.943},{1.154,1.244,8.943}},dims={front=-8.84,rear=9.36,width=7.26,height=5.58,axle=4.901,rad=1.146,track=2.747},lamps={h={2.43,2.36,-7.75},t={2.11,2.76,8.83}}},
coupe_v3={grid={x={-3.957,-1.983,-0.008,1.966,3.941},y={0.000,1.562,3.124,4.687},z={-8.280,-6.798,-5.316,-3.834,-2.353,-0.871,0.611,2.093,3.575,5.057,6.538,8.020}},doors={L={x=-3.422,z=-3.357,z1=1.503,y0=0.713,y1=4.315},R={x=3.405,z=-3.357,z1=1.503,y0=0.713,y1=4.315}},exhaust={{-1.205,0.952,7.67},{1.205,0.952,7.67}},dims={front=-8.23,rear=7.97,width=7.8,height=4.64,axle=5.042,rad=1.296,track=2.869},lamps={h={2.52,2.36,-7.34},t={1.74,3.20,7.80}},steer={c={-1.511,2.839,-0.127},n={0.0002,0.3881,0.9216},r=0.818}},
iron_v3={grid={x={-3.852,-1.926,0.000,1.926,3.852},y={0.000,1.540,3.080,4.620},z={-8.382,-6.864,-5.346,-3.827,-2.309,-0.791,0.727,2.245,3.764,5.282,6.800,8.318}},doors={L={x=-3.132,z=-3.368,z1=1.612,y0=0.641,y1=4.25},R={x=3.132,z=-3.368,z1=1.612,y0=0.641,y1=4.25}},exhaust={{-1.158,0.861,7.97},{1.158,0.861,7.97}},dims={front=-8.33,rear=8.27,width=7.6,height=4.57,axle=4.884,rad=1.166,track=2.757},lamps={h={2.22,2.08,-8.16},t={1.86,2.28,8.13}},steer={c={-1.392,2.713,-0.426},n={0.0001,0.393,0.9195},r=0.655}},
lt80_t3={grid={x={-3.204,-0.003,3.198},y={0.000,2.345,4.691},z={-8.279,-5.396,-2.513,0.371,3.254,6.137,9.021}},doors={L={x=-2.994,z=-3.204,z1=1.01,y0=0.574,y1=4.315},R={x=2.985,z=-3.204,z1=1.01,y0=0.574,y1=4.315}},exhaust={{-1.056,1.246,8.442},{1.056,1.246,8.442}},dims={front=-8.23,rear=8.97,width=6.3,height=4.64,axle=4.56,rad=1.043,track=2.514},lamps={h={2.01,2.28,-7.53},t={2.26,2.30,8.52}}},
sw80_t3={grid={x={-3.206,-0.005,3.196},y={0.000,2.428,4.855},z={-8.279,-5.396,-2.513,0.371,3.254,6.137,9.021}},doors={L={x=-3.018,z=-3.205,z1=1.009,y0=0.573,y1=4.473},R={x=3.008,z=-3.205,z1=1.009,y0=0.573,y1=4.473}},exhaust={{-1.056,1.244,8.441},{1.056,1.244,8.441}},dims={front=-8.23,rear=8.97,width=6.3,height=4.81,axle=4.56,rad=1.042,track=2.514},lamps={h={2.01,2.28,-7.54},t={2.26,2.30,8.52}}},
urban_t3={grid={x={-3.336,-0.000,3.335},y={0.000,2.678,5.356},z={-7.479,-4.962,-2.445,0.071,2.588,5.105,7.621}},doors={L={x=-2.958,z=-3.186,z1=0.489,y0=0.626,y1=4.938},R={x=2.957,z=-3.186,z1=0.489,y0=0.626,y1=4.938}},exhaust={{-1.051,1.204,7.27},{1.051,1.204,7.27}},dims={front=-7.43,rear=7.57,width=6.57,height=5.31,axle=4.667,rad=1.139,track=2.503},lamps={h={1.83,2.73,-7.08},t={2.13,3.37,7.08}}},
lb85_t3={grid={x={-3.737,0.008,3.753},y={0.000,3.338,6.677},z={-8.081,-5.231,-2.381,0.469,3.319,6.169,9.019}},doors={L={x=-3.276,z=-3.441,z1=1.659,y0=0.662,y1=6.166},R={x=3.279,z=-3.441,z1=1.659,y0=0.662,y1=6.166}},exhaust={{-1.131,2.182,8.429},{1.131,2.182,8.429}},dims={front=-8.03,rear=8.97,width=7.39,height=6.63,axle=5.005,rad=1.203,track=2.692},lamps={h={2.03,2.97,-7.31},t={2.61,3.24,8.52}}},
cq89_t3={grid={x={-3.601,0.024,3.649},y={0.000,3.177,6.354},z={-8.357,-5.340,-2.324,0.693,3.710,6.726,9.743}},doors={L={x=-2.88,z=-3.581,z1=1.818,y0=0.657,y1=5.859},R={x=2.913,z=-3.581,z1=1.818,y0=0.657,y1=5.859}},exhaust={{-1.009,1.871,9.187},{1.009,1.871,9.187}},dims={front=-8.31,rear=9.69,width=7.15,height=6.3,axle=5.135,rad=1.195,track=2.403},lamps={h={2.10,2.87,-7.69},t={2.58,2.84,9.30}}},
vantor_v3={grid={x={-3.897,-1.948,0.000,1.948,3.897},y={0.000,2.114,4.227,6.341},z={-8.299,-6.726,-5.153,-3.580,-2.008,-0.435,1.138,2.711,4.283,5.856,7.429,9.001}},doors={L={x=-3.448,z=-3.439,z1=0.775,y0=0.766,y1=5.85},R={x=3.448,z=-3.439,z1=0.775,y0=0.766,y1=5.85}},exhaust={{-1.272,1.558,8.65},{1.272,1.558,8.65}},dims={front=-8.25,rear=8.95,width=7.69,height=6.29,axle=5.249,rad=1.392,track=3.028},lamps={h={2.55,3.21,-7.79},t={2.30,3.18,8.65}}},
kaveria_v3={grid={x={-3.573,-1.786,-0.000,1.786,3.573},y={0.000,1.563,3.127,4.690},z={-8.241,-6.672,-5.103,-3.534,-1.965,-0.396,1.173,2.742,4.311,5.880,7.449,9.019}},doors={L={x=-3.067,z=-3.489,z1=0.725,y0=0.641,y1=4.315},R={x=3.067,z=-3.489,z1=0.725,y0=0.641,y1=4.315}},exhaust={{-1.123,1.001,8.577},{1.123,1.001,8.577}},dims={front=-8.22,rear=8.98,width=7.05,height=4.64,axle=5.005,rad=1.166,track=2.675},lamps={h={2.38,2.25,-7.37},t={2.29,2.74,8.32}},steer={c={-1.355,2.87,-1.245},n={-0.0016,0.3563,0.9344},r=0.681}},
regent_v3={grid={x={-3.818,-1.909,0.000,1.909,3.818},y={0.000,1.768,3.536,5.304},z={-8.927,-7.218,-5.509,-3.800,-2.091,-0.382,1.327,3.037,4.746,6.455,8.164,9.873}},doors={L={x=-3.311,z=-4.01,z1=0.571,y0=0.706,y1=4.883},R={x=3.311,z=-4.01,z1=0.571,y0=0.706,y1=4.883}},exhaust={{-1.202,0.987,9.52},{1.202,0.987,9.52}},dims={front=-8.88,rear=9.82,width=7.54,height=5.25,axle=5.678,rad=1.283,track=2.863},lamps={h={2.45,2.50,-8.07},t={2.43,2.88,9.28}}},
spectra_v3={grid={x={-4.294,-2.147,0.000,2.147,4.294},y={0.000,1.770,3.540,5.311},z={-9.110,-7.410,-5.710,-4.010,-2.310,-0.610,1.090,2.790,4.490,6.190,7.890,9.590}},doors={L={x=-3.471,z=-3.816,z1=1.764,y0=0.734,y1=4.892},R={x=3.468,z=-3.816,z1=1.764,y0=0.734,y1=4.892}},exhaust={{-1.217,1.17,9.24},{1.217,1.17,9.24}},dims={front=-9.06,rear=9.54,width=8.49,height=5.26,axle=5.552,rad=1.335,track=2.898},lamps={h={2.69,2.74,-8.58},t={2.34,2.52,9.39}}},
aervelto_v3={grid={x={-3.653,-1.827,0.000,1.827,3.653},y={0.000,1.591,3.181,4.772},z={-8.495,-6.950,-5.406,-3.862,-2.317,-0.773,0.771,2.316,3.860,5.405,6.949,8.493}},doors={L={x=-3.379,z=-3.454,z1=1.616,y0=0.692,y1=4.39},R={x=3.379,z=-3.454,z1=1.616,y0=0.692,y1=4.39}},exhaust={{-1.245,0.567,8.14},{1.245,0.567,8.14}},dims={front=-8.46,rear=8.44,width=7.21,height=4.72,axle=5.091,rad=1.259,track=2.964},lamps={h={1.89,2.11,-8.32},t={2.11,2.55,8.06}}},
serafina_v3={grid={x={-4.036,-2.018,-0.000,2.018,4.035},y={0.000,1.496,2.992,4.487},z={-8.216,-6.752,-5.289,-3.825,-2.361,-0.898,0.566,2.030,3.493,4.957,6.420,7.884}},doors={L={x=-3.544,z=-3.351,z1=1.449,y0=0.727,y1=4.129},R={x=3.544,z=-3.351,z1=1.449,y0=0.727,y1=4.129}},exhaust={{-1.373,0.865,7.53},{1.373,0.865,7.53}},dims={front=-8.17,rear=7.83,width=7.97,height=4.44,axle=5.07,rad=1.322,track=3.269},lamps={h={2.78,2.18,-7.23},t={2.20,2.49,7.56}},steer={c={-1.299,2.756,-1.824},n={-0.0041,0.2936,0.9559},r=0.645}},
valor_v3={grid={x={-3.285,-1.637,0.010,1.658,3.306},y={0.000,1.458,2.916,4.374},z={-7.993,-6.539,-5.084,-3.630,-2.175,-0.721,0.734,2.189,3.643,5.098,6.552,8.007}},doors={L={x=-3.139,z=-2.72,z1=2.05,y0=0.724,y1=4.018},R={x=3.147,z=-2.72,z1=2.05,y0=0.724,y1=4.018}},exhaust={{-1.102,1.553,7.494},{1.102,1.553,7.494}},dims={front=-7.94,rear=7.96,width=6.51,height=4.32,axle=4.432,rad=1.317,track=2.624},lamps={h={2.47,2.19,-7.65},t={1.96,2.27,7.77}}},
torvane_v3={grid={x={-3.895,-1.947,0.000,1.947,3.895},y={0.000,1.886,3.772,5.657},z={-8.819,-7.228,-5.637,-4.047,-2.456,-0.865,0.726,2.317,3.908,5.499,7.090,8.681}},doors={L={x=-3.435,z=-3.372,z1=0.891,y0=0.746,y1=5.217},R={x=3.435,z=-3.372,z1=0.891,y0=0.746,y1=5.217}},exhaust={{-1.236,1.875,8.324},{1.236,1.875,8.324}},dims={front=-8.77,rear=8.63,width=7.69,height=5.61,axle=5.136,rad=1.357,track=2.942},lamps={h={2.47,3.04,-7.93},t={2.35,3.47,7.98}}},
saba_v3={grid={x={-3.938,-1.969,-0.000,1.968,3.937},y={0.000,1.591,3.183,4.774},z={-8.517,-7.045,-5.572,-4.099,-2.626,-1.154,0.319,1.792,3.265,4.737,6.210,7.683}},doors={L={x=-3.749,z=-3.295,z1=1.535,y0=0.68,y1=4.39},R={x=3.748,z=-3.295,z1=1.535,y0=0.68,y1=4.39}},exhaust={{-1.178,1.454,7.33},{1.178,1.454,7.33}},dims={front=-8.47,rear=7.63,width=7.77,height=4.72,axle=4.902,rad=1.236,track=2.805},lamps={h={2.34,2.66,-7.51},t={2.50,3.44,6.91}},steer={c={-1.335,2.792,-2.764},n={-0.002,0.344,0.939},r=0.637}},
phoenix_v3={grid={x={-3.674,-1.835,0.004,1.843,3.683},y={0.000,1.557,3.113,4.670},z={-7.946,-6.392,-4.837,-3.283,-1.728,-0.173,1.381,2.936,4.490,6.045,7.599,9.154}},doors={L={x=-3.345,z=-3.308,z1=1.792,y0=0.616,y1=4.297},R={x=3.347,z=-3.308,z1=1.792,y0=0.616,y1=4.297}},exhaust={{-1.25,1.335,8.797},{1.25,1.335,8.797}},dims={front=-7.9,rear=9.1,width=7.26,height=4.62,axle=4.764,rad=1.12,track=2.976},lamps={h={2.50,1.86,-7.53},t={2.04,2.37,8.57}},steer={c={-1.286,2.74,0.247},n={0.0046,0.5199,0.8542},r=0.565}},
asti_v3={grid={x={-3.450,-1.717,0.016,1.748,3.481},y={0.000,1.733,3.466,5.198},z={-7.388,-6.061,-4.733,-3.406,-2.079,-0.752,0.576,1.903,3.230,4.558,5.885,7.212}},doors={L={x=-2.969,z=-3.24,z1=0.312,y0=0.61,y1=4.79},R={x=2.982,z=-3.24,z1=0.312,y0=0.61,y1=4.79}},exhaust={{-1.136,1.042,6.86},{1.136,1.042,6.86}},dims={front=-7.34,rear=7.16,width=6.83,height=5.15,axle=4.682,rad=1.109,track=2.704},lamps={h={2.02,2.34,-7.04},t={2.51,2.53,6.89}},steer={c={-1.303,2.859,-1.329},n={0.0017,0.3582,0.9336},r=0.534}},
tozzo_v3={grid={x={-3.391,-1.695,0.001,1.696,3.392},y={0.000,1.637,3.274,4.910},z={-7.554,-6.108,-4.663,-3.217,-1.772,-0.326,1.119,2.565,4.010,5.456,6.901,8.346}},doors={L={x=-3.039,z=-3.224,z1=0.647,y0=0.597,y1=4.52},R={x=3.041,z=-3.224,z1=0.647,y0=0.597,y1=4.52}},exhaust={{-1.072,0.968,8.0},{1.072,0.968,8.0}},dims={front=-7.5,rear=8.3,width=6.68,height=4.86,axle=4.634,rad=1.085,track=2.553},lamps={h={2.20,2.09,-7.03},t={2.32,2.62,7.82}}},
kirir_v3={grid={x={-3.395,-1.697,0.002,1.700,3.398},y={0.000,1.641,3.282,4.923},z={-8.118,-6.636,-5.154,-3.672,-2.190,-0.709,0.773,2.255,3.737,5.219,6.701,8.182}},doors={L={x=-3.275,z=-3.144,z1=0.825,y0=0.611,y1=4.529},R={x=3.278,z=-3.144,z1=0.825,y0=0.611,y1=4.529}},exhaust={{-1.173,0.999,7.83},{1.173,0.999,7.83}},dims={front=-8.07,rear=8.13,width=6.69,height=4.87,axle=4.588,rad=1.111,track=2.793},lamps={h={1.94,2.10,-7.44},t={2.01,2.31,7.70}},steer={c={-1.165,2.774,-1.077},n={0.0005,0.3626,0.9319},r=0.636}},
rod_v3={grid={x={-3.298,-1.650,-0.001,1.647,3.296},y={0.000,1.882,3.763,5.645},z={-7.415,-5.997,-4.579,-3.161,-1.743,-0.324,1.094,2.512,3.930,5.348,6.767,8.185}},doors={L={x=-3.248,z=-3.804,z1=0.846,y0=0.623,y1=5.199},R={x=3.24,z=-3.804,z1=0.846,y0=0.623,y1=5.199}},exhaust={{-1.137,1.64,7.83},{1.137,1.64,7.83}},dims={front=-7.37,rear=8.13,width=6.49,height=5.59,axle=5.276,rad=1.132,track=2.708},lamps={h={1.34,2.53,-6.24},t={1.46,2.37,7.66}},steer={c={-0.86,3.398,-0.345},n={-0.0063,0.5154,0.8569},r=0.589}},
canyon_v3={grid={x={-3.461,-1.729,0.003,1.735,3.467},y={0.000,1.756,3.511,5.267},z={-8.051,-6.496,-4.942,-3.387,-1.833,-0.278,1.276,2.831,4.385,5.940,7.494,9.049}},doors={L={x=-3.032,z=-3.539,z1=1.561,y0=0.668,y1=4.855},R={x=3.037,z=-3.539,z1=1.561,y0=0.668,y1=4.855}},exhaust={{-1.061,1.013,8.405},{1.061,1.013,8.405}},dims={front=-8.0,rear=9.0,width=6.83,height=5.22,axle=5.117,rad=1.214,track=2.526},lamps={h={2.32,2.90,-7.70},t={2.66,2.44,8.62}},steer={c={-1.119,3.112,-1.579},n={-0.0071,0.4847,0.8746},r=0.542}},
zhiga_v3={grid={x={-3.502,-1.743,0.017,1.776,3.536},y={0.000,1.800,3.600,5.400},z={-7.114,-5.659,-4.205,-2.750,-1.296,0.159,1.614,3.068,4.523,5.977,7.432,8.886}},doors={L={x=-3.131,z=-3.306,z1=0.59,y0=0.587,y1=4.976},R={x=3.155,z=-3.306,z1=0.59,y0=0.587,y1=4.976}},exhaust={{-1.136,1.046,8.524},{1.136,1.046,8.524}},dims={front=-7.06,rear=8.84,width=6.94,height=5.35,axle=4.693,rad=1.067,track=2.704},lamps={h={1.88,2.41,-6.74},t={2.06,2.49,8.76}}},
alamo_t3={grid={x={-3.327,-0.000,3.327},y={0.000,2.398,4.796},z={-8.339,-5.389,-2.439,0.511,3.461,6.411,9.361}},doors={L={x=-3.021,z=-3.596,z1=1.684,y0=0.603,y1=4.418},R={x=3.021,z=-3.596,z1=1.684,y0=0.603,y1=4.418}},exhaust={{-1.112,1.304,8.931},{1.112,1.304,8.931}},dims={front=-8.29,rear=9.31,width=6.55,height=4.75,axle=5.021,rad=1.096,track=2.648},lamps={h={2.20,2.36,-7.51},t={1.63,1.39,9.09}}},
carter_t3={grid={x={-3.650,0.000,3.650},y={0.000,2.474,4.948},z={-8.730,-5.830,-2.930,-0.030,2.870,5.770,8.670}},doors={L={x=-3.226,z=-3.339,z1=0.9,y0=0.632,y1=4.557},R={x=3.226,z=-3.339,z1=0.9,y0=0.632,y1=4.557}},exhaust={{-1.124,1.279,8.32},{1.124,1.279,8.32}},dims={front=-8.68,rear=8.62,width=7.2,height=4.9,axle=4.834,rad=1.15,track=2.676},lamps={h={2.34,2.21,-7.96},t={2.05,2.66,8.22}}},
illinois_t3={grid={x={-3.637,0.000,3.638},y={0.000,2.469,4.937},z={-8.589,-5.622,-2.655,0.311,3.278,6.245,9.211}},doors={L={x=-3.158,z=-3.458,z1=0.878,y0=0.607,y1=4.548},R={x=3.158,z=-3.458,z1=0.878,y0=0.607,y1=4.548}},exhaust={{-1.114,1.294,8.86},{1.114,1.294,8.86}},dims={front=-8.54,rear=9.16,width=7.17,height=4.89,axle=4.892,rad=1.103,track=2.653},lamps={h={2.19,2.26,-7.86},t={2.40,2.33,8.75}}},
murphy_t3={grid={x={-3.562,-0.000,3.562},y={0.000,2.401,4.802},z={-8.404,-5.537,-2.670,0.196,3.063,5.930,8.796}},doors={L={x=-3.043,z=-3.384,z1=0.805,y0=0.586,y1=4.418},R={x=3.042,z=-3.384,z1=0.805,y0=0.586,y1=4.418}},exhaust={{-1.089,1.155,8.45},{1.089,1.155,8.45}},dims={front=-8.35,rear=8.75,width=7.02,height=4.75,axle=4.77,rad=1.066,track=2.592},lamps={h={1.96,2.19,-7.64},t={2.18,2.45,8.21}}},
kiri_t3={grid={x={-3.235,-0.001,3.233},y={0.000,2.527,5.054},z={-7.970,-5.270,-2.570,0.130,2.830,5.530,8.230}},doors={L={x=-2.98,z=-3.216,z1=0.729,y0=0.578,y1=4.65},R={x=2.98,z=-3.216,z1=0.729,y0=0.578,y1=4.65}},exhaust={{-1.072,1.042,7.88},{1.072,1.042,7.88}},dims={front=-7.92,rear=8.18,width=6.37,height=5.0,axle=4.582,rad=1.051,track=2.553},lamps={h={1.92,2.22,-7.42},t={2.01,2.44,7.68}}},
sialia_t3={grid={x={-2.856,0.001,2.858},y={0.000,2.536,5.071},z={-7.083,-4.550,-2.017,0.517,3.050,5.583,8.117}},doors={L={x=-2.627,z=-3.096,z1=0.603,y0=0.549,y1=4.669},R={x=2.628,z=-3.096,z1=0.603,y0=0.549,y1=4.669}},exhaust={{-0.934,1.215,7.77},{0.934,1.215,7.77}},dims={front=-7.03,rear=8.07,width=5.61,height=5.02,axle=4.395,rad=0.999,track=2.224},lamps={h={1.58,2.28,-6.63},t={2.25,2.39,7.90}}},
trinity_t3={grid={x={-3.446,0.006,3.458},y={0.000,2.383,4.766},z={-7.626,-4.960,-2.293,0.374,3.040,5.707,8.374}},doors={L={x=-2.914,z=-3.327,z1=0.569,y0=0.598,y1=4.39},R={x=2.926,z=-3.327,z1=0.569,y0=0.598,y1=4.39}},exhaust={{-1.068,1.021,8.02},{1.068,1.021,8.02}},dims={front=-7.58,rear=8.32,width=6.8,height=4.72,axle=4.74,rad=1.087,track=2.543},lamps={h={2.29,2.04,-6.92},t={2.05,2.98,7.69}}},
negot_t3={grid={x={-3.404,0.005,3.414},y={0.000,2.521,5.043},z={-8.563,-5.596,-2.629,0.337,3.304,6.271,9.237}},doors={L={x=-3.168,z=-3.307,z1=1.03,y0=0.609,y1=4.641},R={x=3.171,z=-3.307,z1=1.03,y0=0.609,y1=4.641}},exhaust={{-1.128,1.816,8.573},{1.128,1.816,8.573}},dims={front=-8.51,rear=9.19,width=6.72,height=4.99,axle=4.747,rad=1.108,track=2.686},lamps={h={2.00,2.32,-7.63},t={2.00,2.23,8.43}}},
chapman_t3={grid={x={-3.327,-0.001,3.325},y={0.000,2.225,4.451},z={-9.021,-5.971,-2.921,0.129,3.179,6.229,9.279}},doors={L={x=-3.047,z=-3.493,z1=0.966,y0=0.579,y1=4.092},R={x=3.046,z=-3.493,z1=0.966,y0=0.579,y1=4.092}},exhaust={{-1.06,1.733,8.692},{1.06,1.733,8.692}},dims={front=-8.97,rear=9.23,width=6.55,height=4.4,axle=4.861,rad=1.052,track=2.525},lamps={h={2.11,2.09,-7.36},t={1.77,1.86,8.84}}},
ace_t3={grid={x={-3.565,0.001,3.566},y={0.000,2.808,5.615},z={-7.836,-5.353,-2.869,-0.386,2.097,4.581,7.064}},doors={L={x=-3.323,z=-3.14,z1=0.486,y0=0.63,y1=5.18},R={x=3.325,z=-3.14,z1=0.486,y0=0.63,y1=5.18}},exhaust={{-1.139,1.127,6.71},{1.139,1.127,6.71}},dims={front=-7.79,rear=7.01,width=7.03,height=5.57,axle=4.63,rad=1.146,track=2.711},lamps={h={2.04,2.65,-7.38},t={2.20,3.14,6.45}}},
taxi90_t3={grid={x={-3.625,-0.000,3.625},y={0.000,2.635,5.270},z={-8.720,-5.737,-2.753,0.230,3.213,6.197,9.180}},doors={L={x=-3.147,z=-3.458,z1=0.903,y0=0.6,y1=4.855},R={x=3.147,z=-3.458,z1=0.903,y0=0.6,y1=4.855}},exhaust={{-1.107,1.297,8.83},{1.107,1.297,8.83}},dims={front=-8.67,rear=9.13,width=7.15,height=5.22,axle=4.875,rad=1.09,track=2.635},lamps={h={2.19,2.24,-7.84},t={2.39,2.31,8.72}}},
police97_t3={grid={x={-3.595,-0.000,3.595},y={0.000,2.705,5.410},z={-8.521,-5.621,-2.721,0.179,3.079,5.979,8.879}},doors={L={x=-3.072,z=-3.431,z1=0.807,y0=0.586,y1=4.985},R={x=3.072,z=-3.431,z1=0.807,y0=0.586,y1=4.985}},exhaust={{-1.103,1.153,8.53},{1.103,1.153,8.53}},dims={front=-8.47,rear=8.83,width=7.09,height=5.36,axle=4.816,rad=1.065,track=2.626},lamps={h={1.89,2.50,-7.74},t={2.21,2.46,8.27}}},
ambul_t3={grid={x={-4.403,-0.002,4.399},y={0.000,4.215,8.430},z={-8.359,-5.242,-2.125,0.991,4.108,7.225,10.341}},doors={L={x=-4.348,z=-4.122,z1=1.458,y0=0.713,y1=7.793},R={x=4.344,z=-4.122,z1=1.458,y0=0.713,y1=7.793}},exhaust={{-1.288,1.828,9.579},{1.288,1.828,9.579}},dims={front=-8.31,rear=10.29,width=8.7,height=8.38,axle=5.808,rad=1.297,track=3.067},lamps={h={2.45,3.32,-8.12},t={2.87,4.26,9.70}}},
travel_t3={grid={x={-4.177,-0.004,4.169},y={0.000,3.724,7.447},z={-8.320,-5.270,-2.220,0.830,3.880,6.930,9.980}},doors={L={x=-4.122,z=-3.906,z1=1.554,y0=0.676,y1=6.882},R={x=4.114,z=-3.906,z1=1.554,y0=0.676,y1=6.882}},exhaust={{-1.26,2.354,9.63},{1.26,2.354,9.63}},dims={front=-8.27,rear=9.93,width=8.25,height=7.4,axle=5.504,rad=1.229,track=3.0},lamps={h={2.32,3.15,-7.70},t={2.65,3.08,9.21}}},
lct_t3={grid={x={-4.464,0.030,4.524},y={0.000,4.876,9.752},z={-9.912,-6.478,-3.045,0.388,3.822,7.255,10.688}},doors={L={x=-3.685,z=-4.106,z1=2.043,y0=0.668,y1=9.021},R={x=3.71,z=-4.106,z1=2.043,y0=0.668,y1=9.021}},exhaust={{-1.292,1.886,10.292},{1.292,1.886,10.292}},dims={front=-9.86,rear=10.64,width=8.89,height=9.7,axle=5.686,rad=1.215,track=3.075},lamps={h={2.68,2.96,-9.11},t={2.59,2.04,10.19}}},
}
G.V3=G.V3 or{}
local V3=G.V3
local turnY=CFrame.Angles(0,math.pi,0)
local function parse3(n)
local cat=n:match("^S(%u)%d+_")
if cat then return "shell",cat end
local code,c2=n:match("^Q(%u%u)(%u)%d+_")
if code then return "panel",c2,code end
local side,c3=n:match("^O([LR])(%u)%d+_")
if side then return "door",c3,side end
local corner,c4=n:match("^W([FR][RL])(%u)_")
if corner then return "wheel",c4,corner end
local h=n:match("^H(%u)%d+_")
if h then return "helm",h end
return nil
end
function G.trafficReady()
local shelf=game and game:GetService("ReplicatedStorage"):FindFirstChild("NYDAssets")
return shelf~=nil and shelf:GetAttribute("Ready")==true
end
function G.kit3(name)
if KITS[name]~=nil then return KITS[name]or nil end
local meta=V3[name]
if not meta or not game then return nil end
local shelf=game:GetService("ReplicatedStorage"):FindFirstChild("NYDAssets")
local m=shelf and shelf:FindFirstChild(name)
if not m then return nil end
local ref
for _,p in ipairs(m:GetDescendants())do
if p:IsA("BasePart")and p.Name:find("REF",1,true)then ref=p break end
end
if not ref or ref.Size.X<=0 then KITS[name]=false return nil end
local k=.2/ref.Size.X
local inv=ref.CFrame:Inverse()
local kit={v3=true,name=name,meta=meta,body={},wheels={FR={},FL={},RR={},RL={}},scale=k,bones=0,boned=0,skinned=0}
for _,p in ipairs(m:GetDescendants())do
if p:IsA("MeshPart")and p~=ref then
local kind,cat,extra=parse3(p.Name)
if kind then
local rel=inv*p.CFrame
local e={part=p,cf=turnY*CFrame.new(rel.Position*k)*rel.Rotation,size=p.Size*k,color=hex(p.Name),cat=cat,kind=kind}
if kind=="wheel"then table.insert(kit.wheels[extra],e)
else
if kind=="panel"then e.panel=extra elseif kind=="door"then e.side=extra end
local n=0
for _,d in ipairs(p:GetDescendants())do if d:IsA("Bone")then n=n+1 end end
kit.bones=kit.bones+n kit.skinned=kit.skinned+1
if n>0 then kit.boned=kit.boned+1 end
table.insert(kit.body,e)
end
end
end
end
if#kit.body<4 or#kit.wheels.FR==0 then KITS[name]=false return nil end
kit.rigid=false
kit.badScale=math.abs(k-1)>.03
kit.grid=meta.grid
print("[NYD] kit3",name,"scale",string.format("%.3f",k),"parts",#kit.body,"bones",kit.bones,"boned parts",kit.boned.."/"..kit.skinned)
G.skinReport=string.format("%s %d/%d",name,kit.boned,kit.skinned)
KITS[name]=kit
return kit
end
local function cellSize(grid)
local function step(a)return#a>1 and math.abs(a[2]-a[1])or 1 end
return Vector3.new(step(grid.x),step(grid.y),step(grid.z))
end
local function partBones(p,e,origin,grid,cell,k)
local list={}
if k and math.abs(k-1)>.001 then
for _,d in ipairs(p:GetDescendants())do
if d:IsA("Bone")then d.CFrame=CFrame.new(d.CFrame.Position*k)*d.CFrame.Rotation end
end
end
local c=e.cf.Position
local half=e.size/2+cell*1.02+Vector3.new(.05,.05,.05)
local function inside(r)
local d=r-c
return math.abs(d.X)<=half.X and math.abs(d.Y)<=half.Y and math.abs(d.Z)<=half.Z
end
local found=false
for _,d in ipairs(p:GetDescendants())do
if d:IsA("Bone")then
local a,b,z=d.Name:match("^J(%d%d)(%d%d)(%d%d)")
if a then
found=true
local r=origin:PointToObjectSpace(d.WorldPosition)
if inside(r)and#d:GetChildren()==0 then
list[#list+1]={bone=d,ix=tonumber(a)+1,iy=tonumber(b)+1,iz=tonumber(z)+1}
else
if#d:GetChildren()==0 then d:Destroy()end
end
end
end
end
if not found then
for ix,x in ipairs(grid.x)do for iy,y in ipairs(grid.y)do for iz,z in ipairs(grid.z)do
local r=Vector3.new(x,y,z)
if inside(r)then
local b=Instance.new("Bone")
b.Name=string.format("J%02d%02d%02d",ix-1,iy-1,iz-1)
b.CFrame=e.cf:Inverse()*CFrame.new(r)
b.Parent=p
list[#list+1]={bone=b,ix=ix,iy=iy,iz=iz}
end
end end end
end
return list
end
function G.crushField(meta,dents,roof)
local gx,gy,gz=meta.grid.x,meta.grid.y,meta.grid.z
local W,H=meta.dims.width/2,meta.dims.height
local exp,sin,clamp,abs,max=math.exp,math.sin,math.clamp,math.abs,math.max
local Dx,Dy,Dz={},{},{}
local nx,ny,nz=#gx,#gy,#gz
local function idx(i,j,k)return((i-1)*ny+(j-1))*nz+k end
for i=1,nx do local x=gx[i]for j=1,ny do local y=gy[j]for k=1,nz do local z=gz[k]
local dx,dy,dz=0,0,0
for _,t in ipairs(dents)do
local qx,qy,qz=x-t.p.X,y-t.p.Y,z-t.p.Z
local along=qx*t.n.X+qy*t.n.Y+qz*t.n.Z
if along>-1 then
local lat2=qx*qx+qy*qy+qz*qz-along*along
local w=exp(-lat2/(t.r*t.r))*exp(-max(along,0)/(t.r*.9+t.depth*.5))
if w>.002 then
local s=t.depth*w
dx=dx+t.n.X*s dy=dy+t.n.Y*s dz=dz+t.n.Z*s
dy=dy+sin(along*2.3+x*1.7)*s*.2*clamp((y-.4)/1.5,0,1)
dx=dx+sin(along*1.9+z*1.3)*s*.07
end
end
end
if roof>0 then
local top=clamp((y-H*.62)/(H*.38),0,1)
dy=dy-roof*1.7*top*(1-.25*abs(x)/W)
end
local m=math.sqrt(dx*dx+dy*dy+dz*dz)
local lim=(abs(z)<2.4 and y<H*.7)and 1.15 or 4
if m>lim then local s=lim/m dx,dy,dz=dx*s,dy*s,dz*s end
if y+dy<.12 then dy=.12-y end
local n=idx(i,j,k)Dx[n],Dy[n],Dz[n]=dx,dy,dz
end end end
local out={}
local function grad(D,i,j,k,axis)
local a,b,h
if axis==1 then
local i0,i1=math.max(1,i-1),math.min(nx,i+1)a,b,h=D[idx(i0,j,k)],D[idx(i1,j,k)],gx[i1]-gx[i0]
elseif axis==2 then
local j0,j1=math.max(1,j-1),math.min(ny,j+1)a,b,h=D[idx(i,j0,k)],D[idx(i,j1,k)],gy[j1]-gy[j0]
else
local k0,k1=math.max(1,k-1),math.min(nz,k+1)a,b,h=D[idx(i,j,k0)],D[idx(i,j,k1)],gz[k1]-gz[k0]
end
if math.abs(h)<1e-6 then return 0 end
return(b-a)/h
end
for i=1,nx do out[i]={}for j=1,ny do out[i][j]={}for k=1,nz do
local n=idx(i,j,k)
local wx=.5*(grad(Dz,i,j,k,2)-grad(Dy,i,j,k,3))
local wy=.5*(grad(Dx,i,j,k,3)-grad(Dz,i,j,k,1))
local wz=.5*(grad(Dy,i,j,k,1)-grad(Dx,i,j,k,2))
local w=Vector3.new(wx,wy,wz)
if w.Magnitude>.55 then w=w.Unit*.55 end
out[i][j][k]={d=Vector3.new(Dx[n],Dy[n],Dz[n]),w=w}
end end end
return out
end
function G.dentFromHit(meta,h)
local W,H,front,rear=meta.dims.width/2,meta.dims.height,meta.dims.front,meta.dims.rear
local power=h.power or 40
local pole=h.kind=="pole"
local depth=math.clamp((power-6)/34,0,3.2)*(pole and 1.25 or 1)
local r=pole and 1.5 or math.clamp(2.3+power/70,2.3,4.4)
local x,f=h.x or 0,h.f or 1
if#meta.grid.x>3 then
depth=math.min(depth*1.45,4.2)r=pole and 2.1 or r*1.42
else depth=math.min(depth*1.2,3.8)r=r*1.35 end
if h.side then
local s=x<0 and -1 or 1
return{p=Vector3.new(s*W,H*.42,f*(rear-front)*.5),n=Vector3.new(-s,0,0),depth=depth*.8,r=r}
elseif f>0 then
return{p=Vector3.new(x*W*.85,H*.38,front),n=Vector3.new(-x*.25,0,1).Unit,depth=depth,r=r}
else
return{p=Vector3.new(x*W*.85,H*.38,rear),n=Vector3.new(-x*.25,0,-1).Unit,depth=depth,r=r}
end
end
local function bend(list,frame,F)
for _,b in ipairs(list)do
local row=F[b.ix]and F[b.ix][b.iy]and F[b.ix][b.iy][b.iz]
if row and b.bone.Parent then
local W=b.bone.WorldCFrame
local dw=frame:VectorToWorldSpace(row.d)
local ww=frame:VectorToWorldSpace(row.w)
local ang=ww.Magnitude
local rot=ang>1e-4 and CFrame.fromAxisAngle(ww/ang,ang)or CFrame.identity
b.bone.Transform=W:Inverse()*(CFrame.new(W.Position+dw)*rot*W.Rotation)
end
end
end
local function unbend(list)
for _,b in ipairs(list)do if b.bone.Parent then b.bone.Transform=CFrame.identity end end
end
G.bendBones,G.unbendBones=bend,unbend
local function lampSkin(p,keep)
local tid=p:GetAttribute("LampTex")
if tid==nil then
local ok,t=pcall(function()return p.TextureID end)
tid=ok and t or ""p:SetAttribute("LampTex",tid)
end
if tid==""then return false end
pcall(function()p.TextureID=keep and tid or ""end)
return keep
end
function G.lamp(p,cat,on,brake)
p.MaterialVariant=""
local Mt=Enum.Material
if cat=="L"or cat=="J"then
local tex=lampSkin(p,not on)
if on then p.Material=Mt.Neon p.Color=Color3.fromRGB(255,250,238)p.Transparency=cat=="J"and .16 or 0 p.Reflectance=0
elseif cat=="J"then p.Material=Mt.Glass p.Color=Color3.fromRGB(228,234,242)p.Transparency=.5 p.Reflectance=.3
elseif tex then p.Material=Mt.SmoothPlastic p.Color=Color3.new(1,1,1)p.Transparency=0 p.Reflectance=.18
else p.Material=Mt.Glass p.Color=Color3.fromRGB(236,240,246)p.Transparency=0 p.Reflectance=.4 end
elseif cat=="R"or cat=="V"then
local lit=on or brake
local tex=lampSkin(p,not lit)
if lit then
p.Material=Mt.Neon p.Reflectance=0 p.Transparency=(cat=="V"and not brake)and .12 or 0
p.Color=brake and Color3.fromRGB(255,34,38)or Color3.fromRGB(176,12,18)
elseif cat=="V"then p.Material=Mt.Glass p.Color=Color3.fromRGB(150,12,18)p.Transparency=.18 p.Reflectance=.22
elseif tex then p.Material=Mt.SmoothPlastic p.Color=Color3.new(1,1,1)p.Transparency=0 p.Reflectance=.18
else p.Material=Mt.SmoothPlastic p.Color=Color3.fromRGB(170,16,24)p.Transparency=0 p.Reflectance=.25 end
elseif cat=="A"then
local tex=lampSkin(p,not on)
p.Material=on and Mt.Neon or Mt.SmoothPlastic
p.Color=(tex and not on)and Color3.new(1,1,1)or Color3.fromRGB(255,150,40)
end
end
G.LAMP={L=true,J=true,R=true,V=true,A=true}
function G.lampGlow(root,meta)
local L=meta and meta.lamps
if not L or not root then return nil end
local out={head={},tail={}}
local function sprite(at,color,size,list)
local a=Instance.new("Attachment")a.Name="LampGlow"a.Position=at a.Parent=root
local gui=Instance.new("BillboardGui")
gui.Size=UDim2.fromScale(size,size)gui.LightInfluence=0 gui.MaxDistance=420 gui.Enabled=false gui.Adornee=a
local img=Instance.new("ImageLabel")
img.BackgroundTransparency=1 img.Size=UDim2.fromScale(1,1)img.Image="rbxassetid://112338912329081"img.ImageColor3=color
img.ImageTransparency=.12 img.Parent=gui gui.Parent=a
list[#list+1]={gui=gui,img=img,a=a}
end
for _,q in ipairs({-1,1})do
sprite(Vector3.new(q*L.h[1],L.h[2],L.h[3]-.28),Color3.fromRGB(255,246,226),4.6,out.head)
sprite(Vector3.new(q*L.t[1],L.t[2],L.t[3]+.22),Color3.fromRGB(255,40,36),2.8,out.tail)
end
return out
end
function G.setGlow(glow,on,brake,brokenL,brokenR)
if not glow then return end
for i,s in ipairs(glow.head)do s.gui.Enabled=on and not(i==1 and brokenL or i==2 and brokenR)end
for _,s in ipairs(glow.tail)do
s.gui.Enabled=on or brake
s.gui.Size=UDim2.fromScale(brake and 4 or 2.4,brake and 4 or 2.4)s.img.ImageTransparency=brake and .05 or .35
end
end
function G.hull(frame,meta,parent)
local d=meta.dims
local out={}
for i,s in ipairs({{d.width*.9,d.height*.5,(d.rear-d.front)*.97,d.height*.3},{d.width*.72,d.height*.42,(d.rear-d.front)*.48,d.height*.72}})do
local p=Instance.new("Part")
p.Name="CarHull"p.Anchored=true p.CanTouch=false p.Transparency=1 p.CastShadow=false p.Size=Vector3.new(s[1],s[2],s[3])
p.CFrame=frame*CFrame.new(0,s[4],(d.front+d.rear)/2+(i==2 and .6 or 0))p.Parent=parent
out[i]=p
end
return out
end
local function dress3(p,e,paint)
dress(p,e,paint)
p.Anchored=true p.CanCollide=false p.CanTouch=false p.CanQuery=false
if e.cat=="I"then p.Reflectance=0 p.CastShadow=false end
if e.cat=="X"then p.Color=G.color(e.color)end
if e.cat=="N"then
p.Color=(typeof(paint)=="Color3"and paint or G.color(paint)):Lerp(Color3.new(0,0,0),.45)
p.Material=Enum.Material.SmoothPlastic p.MaterialVariant=""p.Reflectance=0 p.CastShadow=false
elseif e.cat=="E"then
p.Color=G.color(e.color)p.Material=Enum.Material.Metal p.MaterialVariant=""p.Reflectance=.06 p.CastShadow=false
elseif e.cat=="U"then
p.Color=G.color(e.color)p.Material=Enum.Material.SmoothPlastic p.MaterialVariant=""p.Reflectance=0 p.CastShadow=false
end
textured(p,e)
if G.LAMP[e.cat]then G.lamp(p,e.cat,G.lightsOn==true and e.cat~="A",false)end
end
function G.importSkin3(rig,s,color,kit)
local origin=rig.body.PrimaryPart.CFrame
local meta=kit.meta
local cell=cellSize(meta.grid)
local skin={alive=true,fields={},broken={},glass={},inside=false,status="SKIN3",model=s.series.." / "..kit.name,
loaded=0,total=#kit.body,pbr=0,hi=0,lod=0,v3=true,meta=meta,dents={},roof=0,torn={},doors={L={},R={}},bones={},
heads={},tails={},open={L=0,R=0},hang={L=0,R=0}}
skin.parts={}
rig.kitParts={}
local nb=0
for _,e in ipairs(kit.body)do
local p=e.part:Clone()
dress3(p,e,color)
p.CFrame=origin*e.cf
local rigid=kit.rigid or G.softBody==false or e.kind=="helm"
local list=rigid and{}or partBones(p,e,origin,meta.grid,cell,kit.scale)
if rigid then for _,d in ipairs(p:GetDescendants())do if d:IsA("Bone")then d:Destroy()end end end
nb=nb+#list
p.Parent=rig.body
local rec={part=p,e=e,cf=e.cf,size=e.size,bones=list}
if e.cat=="G"then table.insert(skin.glass,p)end
if e.cat=="R"or e.cat=="V"then table.insert(rig.brakes,p)table.insert(skin.tails,rec)end
if e.cat=="L"or e.cat=="J"then table.insert(skin.heads,rec)end
if e.kind=="door"then table.insert(skin.doors[e.side],rec)end
if e.kind=="helm"then skin.helm=skin.helm or{}table.insert(skin.helm,rec)end
table.insert(skin.parts,rec)
for _,b in ipairs(list)do table.insert(skin.bones,b)end
rig.kitParts[p]=true
skin.loaded=skin.loaded+1
end
skin.hi=skin.loaded skin.paint=color
skin.front=meta.dims.front
skin.headPos={}
if meta.lamps then
local h=meta.lamps.h
skin.headPos.L=Vector3.new(-h[1],h[2],h[3])skin.headPos.R=Vector3.new(h[1],h[2],h[3])
end
for _,k in ipairs(skin.parts)do
local c=k.cf.Position
if not meta.lamps and k.e.cat=="L"and c.Z<0 then
local side=c.X<0 and "L"or "R"
local cur=skin.headPos[side]
local at=Vector3.new(c.X,c.Y,c.Z-k.size.Z/2)
if not cur or at.Z<cur.Z then skin.headPos[side]=at end
end
end
skin.status=string.format("SKIN3 %d",nb)
G.skinBones=nb
skin.dmg={glass={},airbag=false,steam=0,hangP={},scratched=0}
skin.panelBox={}
for _,k in ipairs(skin.parts)do
local code=k.e.panel
if code then
local c,h=k.cf.Position,k.size*.5
local b=skin.panelBox[code]
if not b then b={lo=c-h,hi=c+h,list={}}skin.panelBox[code]=b end
b.lo=Vector3.new(math.min(b.lo.X,c.X-h.X),math.min(b.lo.Y,c.Y-h.Y),math.min(b.lo.Z,c.Z-h.Z))
b.hi=Vector3.new(math.max(b.hi.X,c.X+h.X),math.max(b.hi.Y,c.Y+h.Y),math.max(b.hi.Z,c.Z+h.Z))
table.insert(b.list,k)
end
end
function skin:camera(inside)
self.inside=inside
for _,g in ipairs(self.glass)do if g.Parent then g.LocalTransparencyModifier=inside and 1 or 0 end end
end
function skin:poseDoor(side)
local h=meta.doors and meta.doors[side]
if not h or not rig.body.PrimaryPart then return end
local a=math.max(self.open[side],self.hang[side])
local ang=side=="L"and -a or a
local hinge=CFrame.new(h.x,0,h.z)
local frame=rig.body.PrimaryPart.CFrame
local sag=CFrame.Angles(0,0,(side=="L"and 1 or -1)*self.hang[side]*.12)
for _,k in ipairs(self.doors[side])do
if k.part.Parent==rig.body then
k.part.CFrame=frame*hinge*CFrame.Angles(0,ang,0)*sag*hinge:Inverse()*k.cf
end
end
end
function skin:swingDoor(side)
side=side or "L"
if not meta.doors or not meta.doors[side]or self.swinging then return end
self.swinging=true
task.spawn(function()
local function go(from,to,t)
local t0=os.clock()
while self.alive do
local u=math.clamp((os.clock()-t0)/t,0,1)
u=u*u*(3-2*u)
self.open[side]=from+(to-from)*u
self:poseDoor(side)
if u>=1 then break end
task.wait()
end
end
go(0,1.05,.32)task.wait(.75)go(1.05,0,.38)
self.swinging=false
end)
end
function skin:hangPanels(v,frame)
local hit=v.hit
local function pose(code,amount,rot)
local b=self.panelBox[code]
if not b or self.torn[code]then return end
amount=math.max(amount,self.dmg.hangP[code]or 0)
if amount<=.01 then return end
self.dmg.hangP[code]=amount
local pivot,turn
if code=="HD"then pivot=Vector3.new(0,b.hi.Y,b.hi.Z)turn=CFrame.Angles(amount*.62,0,0)
elseif code=="TK"then pivot=Vector3.new(0,b.hi.Y,b.lo.Z)turn=CFrame.Angles(-amount*.55,0,0)
else
self.dmg.hangSide=self.dmg.hangSide or{}
local left=self.dmg.hangSide[code]
if left==nil then left=(hit and hit.x or 0)<0 self.dmg.hangSide[code]=left end
local ex=left and b.hi.X or b.lo.X
pivot=Vector3.new(ex,(b.lo.Y+b.hi.Y)/2,code=="BF"and b.lo.Z or b.hi.Z)
turn=CFrame.new(0,0,(code=="BF"and -1 or 1)*amount*.22)*CFrame.Angles(0,(left and -1 or 1)*amount*.05,(left and 1 or -1)*amount*.17)
end
local P=CFrame.new(pivot)
for _,k in ipairs(b.list)do
if not k.gone and k.part.Parent then k.part.CFrame=frame*P*turn*P:Inverse()*k.cf end
end
end
local f,r=v.front or 0,v.rear or 0
pose("HD",math.clamp((f-.3)/.3,0,1))
pose("BF",math.clamp((f-.16)/.24,0,1))
pose("TK",math.clamp((r-.3)/.3,0,1))
pose("BR",math.clamp((r-.16)/.24,0,1))
end
function skin:scars(v,frame)
local hit=v.hit
if not hit or not G.SCRATCH or(hit.power or 0)<22 or self.scarSerial==v.serial then return end
self.scarSerial=v.serial
local d=self.lastDent
if not d then return end
for _,k in ipairs(self.parts)do
if k.e.cat=="P"and k.e.kind~="shell"and not k.scarred and k.part.Parent and not k.gone then
local c,h=k.cf.Position,k.size*.5
local q=Vector3.new(math.clamp(d.p.X,c.X-h.X,c.X+h.X),math.clamp(d.p.Y,c.Y-h.Y,c.Y+h.Y),math.clamp(d.p.Z,c.Z-h.Z,c.Z+h.Z))
if(q-d.p).Magnitude<d.r*.8 then
k.scarred=true self.dmg.scratched=self.dmg.scratched+1
G.damageOverlay(k.part,k.cf,-d.n,G.SCRATCH,true)
end
end
end
end
function skin:steam(v)
local leak=v.radiator or 0
if leak<.3 or G.effects==false then return end
self.dmg.steam=leak
if not self.steamFx then
local root=rig.body.PrimaryPart
if not root then return end
local a=Instance.new("Attachment")
a.Name="Radiator steam"
a.Position=Vector3.new(0,meta.dims.rad*1.7,meta.dims.front+1.25)
a.Parent=root
local e=Instance.new("ParticleEmitter")
e.Texture="rbxasset://textures/particles/smoke_main.dds"
e.Color=ColorSequence.new(Color3.fromRGB(236,240,244))
e.LightEmission=.15
e.Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,.55),NumberSequenceKeypoint.new(.4,.62),NumberSequenceKeypoint.new(1,1)})
e.Size=NumberSequence.new({NumberSequenceKeypoint.new(0,.8),NumberSequenceKeypoint.new(1,5.5)})
e.Lifetime=NumberRange.new(1.1,2.3)
e.Speed=NumberRange.new(3,7)
e.SpreadAngle=Vector2.new(28,28)
e.EmissionDirection=Enum.NormalId.Top
e.Acceleration=Vector3.new(0,2.5,0)
e.Drag=1.2
e.Parent=a
self.steamFx=e
end
self.steamFx.Rate=math.floor((6+18*leak)*math.clamp((G.quality or 3)/3,.4,1.3))
end
function skin:airbags(v,frame)
local hit=v.hit
if self.dmg.airbag or not hit or hit.side or(hit.f or 1)<=0 then return end
if(hit.power or 0)<64 or(v.front or 0)<.3 then return end
self.dmg.airbag=true
local root=rig.body
local wheel=rig.steerCF or CFrame.new(-1.2,meta.dims.height*.55,(meta.doors and meta.doors.L and meta.doors.L.z or -2)+.9)
local st=meta.steer
if st then
local c,n=Vector3.new(st.c[1],st.c[2],st.c[3]),Vector3.new(st.n[1],st.n[2],st.n[3])
wheel=CFrame.lookAt(c,c-n)*CFrame.new(0,0,-.08)
end
local spots={wheel*CFrame.new(0,0,.55),CFrame.new(-wheel.Position.X,wheel.Position.Y+.2,wheel.Position.Z-.2)}
for i,cf in ipairs(spots)do
local bag=Instance.new("Part")
bag.Name="Airbag"bag.Anchored=true bag.CanCollide=false bag.CanQuery=false bag.CanTouch=false bag.CastShadow=false
bag.Material=Enum.Material.Fabric bag.Color=Color3.fromRGB(238,236,230)
local full=i==1 and Vector3.new(1.7,1.5,1.05)or Vector3.new(2.2,1.6,1.3)
bag.Size=full*.15
local mesh=Instance.new("SpecialMesh")mesh.MeshType=Enum.MeshType.Sphere mesh.Parent=bag
bag.CFrame=frame*cf
bag.Parent=root
pcall(function()
local TS=game:GetService("TweenService")
local t=TS:Create(bag,TweenInfo.new(.07,Enum.EasingStyle.Quad,Enum.EasingDirection.Out),{Size=full})
t:Play()
task.delay(2.6,function()
if bag.Parent then TS:Create(bag,TweenInfo.new(1.4),{Size=full*Vector3.new(.85,.6,.45)}):Play()end
end)
task.delay(7,function()if bag.Parent then bag:Destroy()end end)
end)
end
end
function skin:apply(v,D)
self.struck=true
local frame=rig.body.PrimaryPart.CFrame
if v.hit and self.lastHit~=v.serial then
self.lastHit=v.serial
local dent=G.dentFromHit(meta,v.hit)
self.lastDent=dent
table.insert(self.dents,dent)
if#self.dents>10 then
table.sort(self.dents,function(a,b)return a.depth>b.depth end)
table.remove(self.dents)
end
end
if v.inverted or v.tumble then self.roof=math.max(self.roof,v.inverted and .85 or .45)end
local F=G.crushField(meta,self.dents,self.roof)
if#self.bones>0 then bend(self.bones,frame,F)end
local moved=#self.bones
local cracks={v.front,v.damage[3],v.damage[4],v.rear}
local heading=frame.LookVector
local velocity=heading*(v.speed or 0)
local power=math.clamp((v.hit and v.hit.force or .4),0,1.5)
local shattered=false
self:hangPanels(v,frame)
self:scars(v,frame)
for _,k in ipairs(self.parts)do
local p=k.part
if p.Parent and not k.gone then
local c=k.cf.Position
if k.e.cat=="G"then
local mid=math.abs(c.X)<meta.dims.width*.14
local zone=(mid and c.Z<-.4)and 1 or(mid and c.Z>.4)and 4 or(c.X<0 and 2 or 3)
local limit=zone==1 and .7 or .5
if cracks[zone]>limit and p.Transparency<1 then
p.Transparency=1 shattered=true
self.dmg.glass[zone]=2
G.shards(frame,c,Vector3.new(0,.4,c.Z<0 and -1 or 1),velocity,self.paint,.6,true)
elseif cracks[zone]>limit*.42 and not k.cracked and p.Transparency<1 then
k.cracked=true
self.dmg.glass[zone]=math.max(self.dmg.glass[zone]or 0,1)
G.damageOverlay(p,k.cf,G.GLASS_DIR[zone],(zone==1 or zone==4)and G.CRACK_A or G.CRACK_B,false)
end
elseif k.e.panel then
local rule=TEAR[k.e.panel]
if rule and channel(v,rule[1])>rule[2]then
k.gone=true
local out=frame:VectorToWorldSpace(Vector3.new(c.X,0,c.Z))
out=out.Magnitude>.1 and out.Unit or heading
local lift=k.e.panel=="HD"and Vector3.new(0,18,0)or Vector3.new(0,7,0)
fling(p,frame,velocity*.6,out*(10+power*22)+lift,20)
if not self.torn[k.e.panel]then
self.torn[k.e.panel]=true
G.shards(frame,c,Vector3.new(c.X>0 and 1 or c.X<0 and -1 or 0,.3,c.Z<0 and -1 or 1),velocity,self.paint,power,false)
end
end
end
end
end
for idx,side in ipairs({"L","R"})do
local dmg=v.damage[side=="L"and 3 or 4]or 0
if#self.doors[side]>0 and not self.torn["D"..side]then
if dmg>.88 and(v.hit and v.hit.side and(v.hit.power or 0)>95)then
self.torn["D"..side]=true
local h=meta.doors[side]
for _,k in ipairs(self.doors[side])do
k.gone=true
if k.e.cat=="P"then
fling(k.part,frame,velocity*.5,frame:VectorToWorldSpace(Vector3.new(side=="L"and -1 or 1,.35,.2))*(16+power*20),20)
elseif k.e.cat=="G"then
G.shards(frame,k.cf.Position,Vector3.new(side=="L"and -1 or 1,.3,0),velocity,self.paint,.5,true)
k.part:Destroy()
else k.part:Destroy()end
end
elseif dmg>.55 then
self.hang[side]=math.max(self.hang[side],math.clamp((dmg-.55)*1.4,.12,.48))
self:poseDoor(side)
end
end
end
self:steam(v)
self:airbags(v,frame)
if v.hit and self.burst~=v.serial then
self.burst=v.serial
local h=v.hit
local at=h.side and Vector3.new((h.x or 0)<0 and -3.2 or 3.2,2,0)or Vector3.new((h.x or 0)*2.5,1.8,(h.f or 1)>0 and self.front+.5 or -self.front-.5)
local normal=h.side and Vector3.new(at.X>0 and 1 or -1,.35,0)or Vector3.new(0,.35,at.Z<0 and -1 or 1)
G.shards(frame,at,normal,velocity,self.paint,power,shattered)
end
return moved
end
function skin:lights(on,brake)
for _,k in ipairs(self.heads)do if k.part.Parent and not k.gone then G.lamp(k.part,k.e.cat,on,false)end end
for _,k in ipairs(self.tails)do if k.part.Parent and not k.gone then G.lamp(k.part,k.e.cat,on,brake)end end
end
function skin:release()self.alive=false end
function skin:polish()self.lod=0 end
return skin
end
G.trafficSkins=G.trafficSkins or setmetatable({},{__mode="k"})
function G.trafficModel3(name,paint,driver)
local kit=G.kit3(name)
if not kit then return nil end
local m=G.root(nil,"Traffic")
m:SetAttribute("Kit",name)
local color=G.color(paint)
local origin=m.PrimaryPart and m.PrimaryPart.CFrame or CFrame.identity
local cell=cellSize(kit.meta.grid)
local rec={bones={},meta=kit.meta,dents={},lamps={},doors={L={},R={}},glass={}}
for _,e in ipairs(kit.body)do
if G.slice then G.slice()end 
local p=e.part:Clone()
dress3(p,e,color)
p.CFrame=origin*e.cf
local rigid=kit.rigid or G.softBody==false or e.kind=="helm"
local list=rigid and{}or partBones(p,e,origin,kit.meta.grid,cell,kit.scale)
if rigid then for _,d in ipairs(p:GetDescendants())do if d:IsA("Bone")then d:Destroy()end end end
for _,b in ipairs(list)do table.insert(rec.bones,b)end
p.CastShadow=e.cat=="P"or e.cat=="K"or e.cat=="X"
if e.panel then p:SetAttribute("Panel",e.panel)end
if e.cat=="G"then p:SetAttribute("Glass",true)end
if G.LAMP[e.cat]and e.cat~="A"then p:SetAttribute("Lamp",e.cat)table.insert(rec.lamps,p)end
if e.kind=="door"then table.insert(rec.doors[e.side],{part=p,cf=e.cf})end
if e.cat=="G"then table.insert(rec.glass,{part=p,cf=e.cf,t=p.Transparency})end
p.CanQuery=true
p.CanCollide=e.cat=="P"or e.cat=="K"or e.cat=="X"
p.Parent=m
end
for corner,list in pairs(kit.wheels)do
for _,e in ipairs(list)do
local p=e.part:Clone()
dress(p,e,Color3.new(1,1,1))
p.CFrame=origin*e.cf
p.CanQuery=true p.CanCollide=false
p.Parent=m
end
end
if driver~=false then
local d=kit.meta.doors and kit.meta.doors.L
local x=d and(d.x*.45)or -1.3
local z=d and(d.z+(d.z1-d.z)*.62)or .85
local y=kit.meta.dims.rad*1.2
local skins={Color3.fromRGB(240,200,165),Color3.fromRGB(198,140,100),Color3.fromRGB(120,82,58),Color3.fromRGB(226,180,140)}
local shirts={Color3.fromRGB(40,60,110),Color3.fromRGB(150,40,40),Color3.fromRGB(230,230,226),Color3.fromRGB(40,40,44),Color3.fromRGB(70,110,70)}
local skinC=skins[math.random(#skins)]
local shirt=shirts[math.random(#shirts)]
local function body(nm,size,cf,col,shape)
local b=Instance.new("Part")
b.Name=nm b.Size=size b.CFrame=origin*cf b.Color=col
b.Material=Enum.Material.SmoothPlastic b.CanCollide=false b.CanQuery=false b.CanTouch=false b.CastShadow=false
b.Anchored=true
if shape then b.Shape=shape end
b.Parent=m
end
body("DriverTorso",Vector3.new(1.5,1.6,.9),CFrame.new(x,y+.95,z),shirt)
body("DriverHead",Vector3.new(.95,.95,.95),CFrame.new(x,y+2.15,z-.05),skinC,Enum.PartType.Ball)
body("DriverHair",Vector3.new(1,.45,1),CFrame.new(x,y+2.52,z+.01),Color3.fromRGB(30,24,20))
for _,ax in ipairs({x-.65,x+.65})do body("DriverArm",Vector3.new(.38,.38,1.3),CFrame.new(ax,y+1.35,z-.8)*CFrame.Angles(.35,0,0),shirt)end
end
G.trafficSkins[m]=rec
return m
end
function G.trafficCrush(obj,d,hit)
local rec=G.trafficSkins[obj]
if not rec then return false end
if hit then
table.insert(rec.dents,G.dentFromHit(rec.meta,hit))
if#rec.dents>6 then table.remove(rec.dents,1)end
end
local F=G.crushField(rec.meta,rec.dents,0)
bend(rec.bones,obj:GetPivot(),F)
if d then
local zones={math.max(d[1]or 0,d[2]or 0),d[3]or 0,d[4]or 0,math.max(d[5]or 0,d[6]or 0)}
for _,g in ipairs(rec.glass)do
local c=g.cf.Position
local mid=math.abs(c.X)<rec.meta.dims.width*.14
local zone=(mid and c.Z<-.4)and 1 or(mid and c.Z>.4)and 4 or(c.X<0 and 2 or 3)
local a=zones[zone]
if a>.62 and g.part.Transparency<1 then g.part.Transparency=1
elseif a>.28 and not g.cracked then g.cracked=true G.damageOverlay(g.part,g.cf,G.GLASS_DIR[zone],(zone==1 or zone==4)and G.CRACK_A or G.CRACK_B,false)end
end
end
return true
end
function G.trafficDoor(obj,side,angle)
local rec=G.trafficSkins[obj]
local h=rec and rec.meta.doors and rec.meta.doors[side]
if not h or not obj.PrimaryPart then return end
local hinge=CFrame.new(h.x,0,h.z)
local frame=obj:GetPivot()
local a=side=="L"and -angle or angle
for _,k in ipairs(rec.doors[side])do
if k.part.Parent==obj then k.part.CFrame=frame*hinge*CFrame.Angles(0,a,0)*hinge:Inverse()*k.cf end
end
end
function G.trafficReset(obj)
local rec=G.trafficSkins[obj]
if not rec then return end
rec.dents={}
unbend(rec.bones)
for _,g in ipairs(rec.glass or{})do
g.cracked=false g.part.Transparency=g.t
for _,d in ipairs(g.part:GetChildren())do if d.Name=="Cracks"then d:Destroy()end end
end
end
function G.trafficLamps(obj,on,brake)
local rec=G.trafficSkins[obj]
if not rec then return end
local front
for _,p in ipairs(rec.lamps)do
local cat=p:GetAttribute("Lamp")
if p.Parent then
G.lamp(p,cat,on,brake)
if(cat=="L"or cat=="J")and(not front or p.Size.Magnitude>front.Size.Magnitude)then front=p end
end
end
if not rec.glow and(G.quality or 2)>=2 then rec.glow=G.lampGlow(obj.PrimaryPart,rec.meta)end
G.setGlow(rec.glow,on,brake)
if front then
local beam=rec.beam
if on and(G.quality or 2)>=3 and not beam then
beam=Instance.new("SpotLight")beam.Face=Enum.NormalId.Back beam.Range=46 beam.Angle=74 beam.Brightness=2
beam.Color=Color3.fromRGB(255,240,214)beam.Shadows=false
local holder=obj.PrimaryPart or front
local a=Instance.new("Attachment")a.Name="Beam"
a.CFrame=holder.CFrame:ToObjectSpace(obj:GetPivot()*CFrame.new(0,rec.meta.dims.height*.32,rec.meta.dims.front-.2))
a.Parent=holder beam.Parent=a
rec.beam=beam
elseif beam then beam.Enabled=on end
end
end
return G

end)() end
MODS.Coachwork=function(game,script,require) return (function()

local Cars={}
local V,C,A=Vector3.new,CFrame.new,CFrame.Angles
local abs,sin,cos,pi=math.abs,math.sin,math.cos,math.pi
local M=Enum.Material
local metal,glow,poly=M.Metal,M.Neon,M.SmoothPlastic
local cyl,ball=Enum.PartType.Cylinder,Enum.PartType.Ball
local dark,carbon,trim,steel,rubber,white,red=0x090D14,0x191E26,0x333C48,0x979FA8,0x13161D,0xDEFAFF,0xFF1734
local function wheel(G,s,side,front)
local m=G.root(nil,front and "Steer"or "Drive")
local r,k=s.rad,s.rim
local w=s.name=="NORD"and 1.16 or(front and 1.02 or 1.18)
local bf=w*.5
local function disk(x,radius,thick,c,mat,y,z)
return G.part(m,C(side*x,y or 0,z or 0),V(thick,2*radius,2*radius),c,mat,cyl)
end
disk(0,r,w-.209,rubber)
disk(0,r-.012,w-.118,rubber)
disk(0,r-.031,w-.057,rubber)
disk(0,r-.052,w,rubber)
disk(bf-.01,r-.13,.055,0x22262A)
disk(bf+.017,r-.15,.025,rubber)
disk(bf+.026,k+.078,.028,0x292C32)
disk(bf+.031,k+.063,.027,rubber)
disk(bf+.037,k+.014,.049,steel,metal)
disk(bf+.049,k-.039,.026,carbon,metal)
disk(bf+.068,k*.78,.024,0x686D73,metal)
disk(bf+.089,k*.47,.019,trim,metal)
for j=1,14 do
local ang=j*2*pi/14
disk(bf+.082,.026,.014,dark,poly,k*.67*sin(ang),k*.67*cos(ang))
end
G.part(m,C(side*(bf+.103),.03,k*.62),V(.038,.63,.24),s.name=="VETRA"and 0xD91F18 or s.accent,metal)
local spokes=G.rims==2 and 7 or G.rims==3 and 12 or s.spokes
for j=1,spokes do
local ang=2*pi*j/spokes
local f=C(side*(bf+.15),0,0)*A(ang,0,0)
local hue=s.name=="LYNX"and 0xC0C7CA or 0x515966
if s.name=="NORD"then hue=0x99805F end
if G.rims==2 then hue=0xAB824B elseif G.rims==3 then hue=0xCAD3DA end
for _,q in ipairs({-1,1})do
G.part(m,f*A(.135*q,0,0)*C(0,.58*k,0),V(.079,.79*k,.079),hue,metal)
end
G.part(m,f*C(0,k*.29,0),V(.08,k*.30,.139),hue,metal)
G.part(m,f*A(.143,0,0)*C(0,.708*k,0),V(.089,.492*k,.021),0xAFBAC1,metal)
disk(bf+.216,.04,.055,steel,metal,.194*sin(ang),.194*cos(ang))
end
disk(bf+.155,.277,.097,trim,metal)
disk(bf+.222,.128,.045,dark)
disk(bf+.247,.068,.025,s.accent)
if s.name=="NORD"then
for i=1,24 do
G.part(m,A(i*pi/12,0,0)*C(0,r-.025,0),V(w+.03,.105,.23),rubber)
end
else
for j=-1,1 do disk(j*.22,r+.003,.033,dark)end
if(G.quality or 3)>=3 then
for j=1,24 do G.part(m,A(j*pi/12,0,0)*C(0,r-.007,0)*A(0,.18,0),V(w*.72,.024,.044),0x0C1016)end
end
end
return m
end
function Cars.build(G,s,paint,Shell,CoachMesh)
local body=G.root(nil,s.name)
local id=s.name
local nord,orbit,vetra,lynx=id=="NORD",id=="ORBIT",id=="VETRA",id=="LYNX"
local rig={body=body,wheels={},glass={},brakes={},lamps={},details={},smoke={},parts={},shed={},gone={},amount=0}
local color=G.color(paint)
local shade=color:Lerp(G.color(carbon),.34)
local hi=color:Lerp(G.color(0xFFFFFF),.14)
local section=Shell.section
local holder=body
local function assembly(key,origin,limit,zone)
if not key then holder=body return end
local state=rig.parts[key]
if not state then
state={model=G.root(body,key),limit=limit,zone=zone,origin=origin}
rig.parts[key]=state
end
holder=state.model
end
local function box(cf,size,c,mat,shape,tr,ref)
return G.part(holder,cf,size,c,mat,shape,tr,ref)
end
local function l(a,b,w,c,mat,h)
return G.line(holder,a,b,w,c,mat,h)
end
local function face(a,b,c,d,co,mat,r)
G.quad(holder,a,b,c,d,co,mat or poly,nil,r or .09)
end
local function stop(p)rig.brakes[#rig.brakes+1]=p return p end
local profile=s.hull
local f,t=profile[1][1],profile[#profile][1]
local sill=s.belly
local function hull(z)return section(profile,z)end
local kit=s.asset and G.kit and((G.kit3 and(G.kit3(s.asset.."_v3")or G.kit3(s.asset.."_t3")))or G.kit(s.asset.."_skin")or G.kit(s.asset))
local imported=CoachMesh or kit
rig.kit=kit
rig.skin=kit and G.importSkin(rig,s,color,kit)or CoachMesh and CoachMesh(G,rig,s,color,assembly)or Shell.build(G,rig,s,color)
for _,q in ipairs({-1,1})do
for _,z in ipairs({-s.axle,s.axle})do
local r=kit and G.kitWheel(kit,s,q,z)or wheel(G,s,q,z<0)
table.insert(rig.wheels,{model=r,side=q,z=z})
if not kit then
box(C(q*(s.track-.58),s.rad,z),V(.23,2*s.rad+.16,2*s.rad+.16),dark,poly,cyl)
box(C(q*(s.track-.386),s.rad,z),V(.23,1.34,1.34),trim,metal,cyl)
box(C(q*(s.track-.211),s.rad,z),V(.21,.59,.59),steel,metal,cyl)
for i=0,4 do
local angle=2*math.pi*i/5
box(C(q*(s.track-.08),s.rad+.19*cos(angle),z+.19*sin(angle)),V(.145,.08,.08),carbon,metal,cyl)
end
end
end
end
for i=-4,4 do box(C(0,sill,i*1.65),V(3.93,.127,1.692),dark)end
box(C(0,(sill+1.6)/2,0),V(3.84,1.66-sill,5.75),carbon)
for _,z in ipairs({-s.axle,s.axle})do
box(C(0,s.rad,z),V(5,.41,.41),trim,metal,cyl)
end
for _,q in ipairs({-1,1})do
if not imported then
local x=q*(nord and 3.53 or orbit and 3.32 or 3.49)
local zh=s.seat+1.12
local y0=nord and 3.24 or 2.43
local low=sill+.25
l(V(x,y0+.11,zh+.45),V(x,low+.09,zh),.035,carbon)
l(V(x,low,zh),V(x,low,-2.16),.042,carbon)
box(C(x+q*.029,y0-.12,zh-.17),V(.11,.097,.57),lynx and steel or carbon,metal)
box(C(x,sill+.04,0),V(.32,.23,5.89),carbon)
box(C(x+q*.13,sill+.098,0),V(.078,.06,5.81),hi)
local zm=vetra and -2.13 or nord and -2.28 or -1.7
local ym=nord and 4.47 or 3.25
assembly(q<0 and "PortMirror"or "StarboardMirror",V(x*1.16,ym,zm),.32,q<0 and 3 or 4)
l(V(x*.89,ym-.29,zm),V(x*1.14,ym,zm),.13,carbon)
box(C(x*1.16,ym+.05,zm)*A(0,q*.18,0),V(.85,.419,.51),color,poly,ball,nil,.145)
box(C(x*1.16,ym+.054,zm+.167),V(.624,.302,.129),trim,metal,ball,nil,.4)
box(C(x*1.16,ym+.041,zm-.229),V(.54,.048,.041),0xFFAD44,glow)
assembly()
local old,lower
for j=0,8 do
local z=-2.79+.688*j
local w,_,b=hull(z)
local p=V(q*(w+.014),b-.194,z)
local k=V(q*(w+.019),b-.223,z)
if old then
l(old,p,.028,hi)
l(lower,k,.017,shade)
end
old,lower=p,k
end
if vetra then
local a,b,c,d=V(q*3.53,.81,.74),V(q*3.82,1.04,2.81),V(q*3.74,2.41,2.83),V(q*3.55,2.31,1.39)
face(a,b,c,d,dark)
l(a,d,.108,shade)
l(d,c,.083,hi)
for i=1,4 do l(a:Lerp(d,i/5),b:Lerp(c,i/5),.059,trim)end
elseif lynx or orbit then
for i=1,3 do l(V(x+q*.055,1.3,-2.87+i*.24),V(x+q*.042,2.14,-2.47+i*.24),.108,carbon)end
else
box(C(x*1.056,.78,0),V(.68,.16,5.82),trim,metal)
box(C(x,3.16,3.03),V(.14,.11,.52),carbon)
l(V(x,1.34,.27),V(x,3.92,.27),.052,carbon)
l(V(x*.9,3.86,.27),V(q*2.934,6.34,.27),.204,carbon)
l(V(x*.9,3.86,3.92),V(q*2.934,6.34,3.92),.204,carbon)
end
end
end
local sy=s.eye-1.6
local dashZ=s.seat-2.27
box(C(0,s.eye-.95,dashZ),V(5.54,.55,.88),dark)
box(C(0,s.eye-.8,dashZ+.45),V(5.16,.038,.053),s.accent,glow)
box(C(-1.22,s.eye-.72,dashZ+.48),V(1.71,.56,.11),carbon)
rig.dash=G.sign(box(C(-1.22,s.eye-.713,dashZ+.543),V(1.49,.403,.055),dark),"000   N",white,Enum.NormalId.Back,485)
box(C(0,sy+.15,s.seat),V(.77,.55,2.8),carbon)
for _,q in ipairs({-1,1})do
box(C(q*1.23,sy+.52,s.seat+.58)*A(-.18,0,0),V(1.69,1.87,.39),carbon)
box(C(q*1.23,sy+1.53,s.seat+.71),V(.92,.66,.36),dark)
for _,r in ipairs({-1,1})do
box(C(q*1.23+r*.68,sy+.52,s.seat+.39)*A(-.18,0,0),V(.165,1.52,.29),shade)
end
end
for _,q in ipairs({-1,1})do
local ventX=q*2.345
box(C(ventX,s.eye-.89,dashZ+.453),V(.622,.27,.078),trim,metal)
for j=1,3 do box(C(ventX,s.eye-1.026+j*.066,dashZ+.504),V(.544,.027,.049),dark)end
box(C(q*2.831,sy+.84,s.seat+.17),V(.183,.88,2.733),carbon)
box(C(q*2.716,sy+1.12,s.seat+.17),V(.026,.028,2.513),s.accent)
box(C(q*2.689,sy+.93,s.seat-.33),V(.118,.089,.415),steel,metal)
end
box(C(.154,s.eye-.735,dashZ+.52)*A(-.134,0,0),V(.973,.515,.12),dark)
G.sign(box(C(.154,s.eye-.726,dashZ+.602),V(.86,.382,.036),0x142232),"NY   /   "..s.series,0x9DEADB,Enum.NormalId.Back,396)
for i=-1,1 do box(C(.16+i*.33,s.eye-1.162,dashZ+.546)*A(0,pi*.5,0),V(.19,.178,.178),steel,metal,cyl)end
local steering=G.root(nil,"Steering")
rig.steer=steering
rig.steerCF=C(-1.22,s.eye-.739,s.seat-1.16)*A(-.29,0,0)
for j=1,36 do
local a,b=j*pi/18,(j+1)*pi/18
G.line(steering,V(.62*sin(a),.62*cos(a),0),V(.62*sin(b),.62*cos(b),0),.105,(j==35 or j==36)and s.accent or dark)
end
for j=1,3 do
G.part(steering,A(0,0,({0,pi,-pi*.5})[j])*C(.31,0,0),V(.57,.093,.069),trim,metal)
end
G.part(steering,C(),V(.43,.378,.21),carbon,poly,ball)
if imported then
local core=G.group(body,"Tub")
rig.core={}
local function corePart(x,y,z,w,h,d,c,mat,angle)
local cf=C(x,y,z)*(angle or C())
local part=G.part(core,cf,V(w,h,d),c,mat or metal)
if z< -4 then table.insert(rig.core,{obj=part,cf=cf})end
return part
end
if(G.quality or 3)>=3 then
local motorZ=(vetra or orbit)and 4.77 or -4.92
corePart(0,1.34,motorZ,2.38,1.27,2.98,trim)
for _,side in ipairs({-1,1})do
corePart(side*.83,2.03,motorZ,.81,.41,2.63,s.accent,metal,A(0,0,-side*.37))
for i=1,(vetra and 5 or lynx and 4 or 3)do
local z=motorZ-1.42+i*.48
G.line(core,V(side*1.03,1.89,z),V(side*1.6,.96,z+.24),.186,steel,metal)
end
end
for j=1,3 do corePart(-2.01+.41*j,sy-.2,dashZ+.54,.31,.52,.11,steel,metal,A(.28,0,0))end
corePart(0,s.eye+.22,-1.13,1.02,.29,.12,trim)
corePart(0,s.eye+.22,-1.055,.94,.228,.045,0xADBCCA,metal)
end
corePart(0,.465,0,4.91,.132,12.41,carbon)
for section=-4,4 do
local x=section*.466
corePart(x,1.31,-6.96,.47,1.31,.27,0x15191D)
for j=0,8 do corePart(x,.762+j*.137,-7.112,.463,.042,.039,j%3==0 and 0x798187 or 0x464E55)end
corePart(x-.199,1.31,-7.139,.035,1.19,.041,trim)
corePart(x,.761,-7.24,.479,.18,.27,trim)
corePart(x,1.92,-7.2,.476,.12,.19,steel)
end
for _,q in ipairs({-1,1})do
for n=0,6 do
local z=-3.51-n*.573
corePart(q*1.96,.97,z,.31,.32,.605,steel)
corePart(q*1.96,.97,z-.232,.34,.35,.061,trim)
end
corePart(q*2.03,1.32,-7.13,.14,1.37,.19,steel)
corePart(q*2.51,1.31,-6.47,.72,1.24,1.27,carbon)
corePart(q*1.38,1.37,-5.55,.59,.63,1.82,trim)
corePart(q*1.19,1.57,-5.63,.37,.31,1.74,0x818991)
G.line(core,V(q*1.97,1.96,-6.9),V(q*2.65,2.38,-4.63),.14,steel,metal)
G.line(core,V(q*1.96,1.43,-4.62),V(q*3.06,1.01,-4.62),.135,trim,metal)
corePart(q*1.23,1.54,.8,1.81,.38,1.93,carbon,poly)
for i=-1,1 do corePart(q*1.23+i*.32,1.752,.87,.265,.071,1.6,trim,poly)end
corePart(q*2.67,1.54,0,.19,1.73,5.43,carbon)
if(G.quality or 3)>=3 then
for i=0,8 do corePart(q*2.21,1.45,-4.62,.45,.048,.45,steel,metal,A(i*.65,0,0)).CFrame=C(q*2.24,1.1+i*.092,-4.61)*A(0,i*.51,0)end
end
end
for i=-3,3 do corePart(i*.49,.372,1.1,.084,.093,9.54,trim)end
corePart(0,1.04,6.51,4.86,1.25,1.61,carbon)
for j=-4,4 do corePart(j*.46,1.95,6.29,.19,.32,1.45,trim)end
for _,q in ipairs({-1,1})do
assembly(q<0 and "PortMirror"or "StarboardMirror")
box(C(q*4.04,3.29,-2.13)*A(0,q*.18,0),V(.85,.397,.51),carbon,poly,ball,nil,.17)
box(C(q*4.04,3.29,-1.96),V(.64,.281,.12),trim,metal,ball,nil,.41)
assembly(q<0 and "HeadlampL"or "HeadlampR")
local l=Instance.new("SpotLight")
l.Angle=71 l.Range=78 l.Brightness=2.8 l.Face=Enum.NormalId.Front l.Shadows=(G.quality or 2)>=3
l.Parent=box(C(q*2.2,1.96,-8.53)*A(-.13,-.08*q,0),V(.1,.1,.1),dark,nil,nil,1)
table.insert(rig.lamps,l)
end
assembly("RearApron")
G.sign(box(C(0,1.427+(nord and .32 or orbit and .14 or lynx and .22 or 0),8.22*s.axle/4.62),V(1.427,.473,.093),0xF4F3EC),s.series,0x13141B,Enum.NormalId.Back,413)
assembly()
else
for _,z in ipairs({f,t})do
local w,h=hull(z)
local d=z<0 and -1 or 1
local mid=V(0,sill+.416,z)
for i=-4,4 do
box(C(i*w*.19,sill+.54,z-d*.38),V(w*.193,.68,.39),carbon,metal)
box(C(i*w*.18,sill+.51,z-d*.122),V(w*.183,.281,.11),steel,metal)
end
for j=-2,2 do
box(C(j*w*.342,sill+.503,z-d*.042),V(.156,.322,.082),trim,metal)
end
assembly(d<0 and "Splitter"or "Diffuser",mid,.355,d<0 and 7 or 8)
local prev
for i=-7,7 do
local u=i/7
local p=V(w*1.01*u,sill+.012+.063*u^4,z+d*(.263-.537*u^4))
if prev then
l(prev,p,.215,carbon,poly,.204)
local a,b=prev+V(0,.153,0),p+V(0,.153,0)
l(a,b,.178,color,poly,.104)
l(a+V(0,.069,0),b+V(0,.069,0),.02,hi)
end
prev=p
end
assembly()
end
assembly("FrontApron",V(0,sill+.75,f),.48,7)
local grilleH=nord and 1.55 or lynx and 1.08 or orbit and .77 or .591
local grilleY=nord and 2.53 or lynx and 1.39 or orbit and 1.24 or 1.016
local grilleW=lynx and 4.12 or nord and 3.85 or orbit and 3.17 or 2.52
box(C(0,grilleY,f-.047),V(grilleW,grilleH,.111),dark)
for i=-6,6 do
box(C(i*grilleW/14,grilleY,f-.112),V(nord and .11 or .036,grilleH*.86,.043),trim,metal)
end
for i=1,3 do box(C(0,grilleY+grilleH*(i/4-.5),f-.117),V(grilleW,.028,.025),trim)end
if orbit then
box(C(0,2.04,f-.05),V(2.44,.45,.124),dark)
box(C(0,1.22,f-.117),V(2.55,.59,.076),steel,metal)
for j=1,6 do box(C(0,.939+j*.078,f-.167),V(2.46,.027,.035),trim)end
end
assembly()
for _,q in ipairs({-1,1})do
local function round(x,y,z,r,depth,co,mat)
return box(C(q*x,y,z)*A(0,pi*.5,0),V(depth,r*2,r*2),co,mat,cyl)
end
assembly(q<0 and "HeadlampL"or "HeadlampR",V(q*2.49,grilleY+.66,f+.39),.46,q<0 and 1 or 2)
if nord then
round(2.42,2.72,f-.14,.54,.24,carbon)
round(2.42,2.72,f-.264,.42,.045,white,glow)
round(2.42,2.72,f-.302,.325,.061,trim)
round(2.42,2.72,f-.345,.214,.042,white,glow)
box(C(q*2.13,1.58,f-.24),V(1.45,.29,.47),carbon)
box(C(q*2.14,1.57,f-.49),V(.92,.14,.064),white,glow)
elseif orbit then
box(C(q*2.12,2.051,f-.081),V(1.76,.49,.18),carbon)
for j=0,1 do
round(1.64+.53*j,2.07,f-.178,.197,.07,steel,metal)
round(1.64+.53*j,2.07,f-.223,.129,.05,white,glow)
end
box(C(q*2.79,2.039,f-.203),V(.27,.387,.076),0xFFA531,glow)
box(C(q*2.39,1.24,f-.092),V(.86,.61,.163),dark)
else
local a,b,c,d
if vetra then
a,b,c,d=V(q*1.65,1.65,-8.41),V(q*2.75,1.777,-8.26),V(q*3.42,2.449,-6.82),V(q*2.97,2.34,-6.98)
else
a,b,c,d=V(q*1.74,2.113,-8.93),V(q*2.666,2.16,-8.78),V(q*3.39,2.62,-7.54),V(q*2.74,2.58,-7.59)
end
local lift=V(0,.122,-.056)
a,b,c,d=a+lift,b+lift,c+lift,d+lift
face(a,b,c,d,dark,poly,.2)
l(c,d,.052,trim,metal)
l(b:Lerp(c,.61)+V(q*.014,0,0),c,.039,0xF79031,glow)
l(a,b,.085,white,glow)
l(b,c,.079,white,glow)
for j=1,3 do
local mix=j*.20
l(a:Lerp(d,mix)+V(0,.035,0),b:Lerp(c,mix)+V(0,.035,0),.085,white,glow)
end
local x=vetra and 1.949 or 2.783
box(C(q*x,grilleY+.05,f+(vetra and -.069 or .39))*A(0,-q*.23,0),V(1.03,grilleH+.09,.145),dark)
for j=-1,1 do
box(C(q*x,grilleY+.05+j*.153,f+(vetra and -.163 or .296))*A(0,-q*.23,0),V(.91,.047,.125),trim,metal)
end
end
local light=Instance.new("SpotLight")
light.Angle=76
light.Range=78
light.Brightness=2.8
light.Shadows=(G.quality or 2)>=3
light.Face=Enum.NormalId.Front
light.Color=G.color(0xD5EDFF)
light.Parent=box(C(q*2,grilleY+.68,f-.27)*A(-.127,-.088*q,0),V(.12,.12,.12),dark,nil,nil,1)
table.insert(rig.lamps,light)
assembly()
for j=2,4 do
local a,b=profile[j],profile[j+1]
local function point(p)
return V(q*(p[2]*.49),p[3]*.75+p[4]*.25+.048,p[1])
end
l(point(a),point(b),.045,shade)
end
if not nord then
for j=1,5 do
local z=-5.93+j*.217
local w,h,b=hull(z)
box(C(q*(vetra and 1.17 or 1.79),h*.69+b*.31+.067,z)*A(-.119,q*.139,0),V(.721,.068,.112),carbon)
end
end
assembly(q<0 and "TailL"or "TailR",V(q*2.33,2.22,t),.49,q<0 and 5 or 6)
if orbit then
for j=1,2 do
local x=1.48+(j-1)*.988
round(x,2.22,t+.069,.49,.144,dark)
stop(round(x,2.22,t+.158,.397,.065,red,glow))
round(x,2.22,t+.206,.27,.054,0x6E1120)
round(x,2.22,t+.247,.143,.029,0xFF704B,glow)
end
elseif nord then
box(C(q*2.739,2.765,t+.098),V(.634,1.66,.196),dark)
for j=1,4 do stop(box(C(q*2.74,1.98+j*.292,t+.216),V(.49,.189,.067),j==2 and white or red,glow))end
else
local y=vetra and 2.331 or 2.478
local a,b,c=V(q*.076,y,t+.098),V(q*2.64,y+.082,t+.098),V(q*3.516,y+.266,t-.37)
l(a,b,.19,dark,poly,.476)
l(b,c,.185,dark,poly,.476)
stop(l(a+V(0,.045,.112),b+V(0,.045,.112),.104,red,glow))
stop(l(b+V(0,.045,.112),c+V(0,.045,.112),.106,red,glow))
for j=1,8 do
local p=b:Lerp(a,j*.081)+V(0,-.045,.111)
stop(l(p,p+V(q*(lynx and -.05 or .173),-.175,0),.07,red,glow))
end
box(C(q*2.049,1.67,t+.073),V(1.817,.536,.139),dark)
for j=-1,1 do box(C(q*2.049,1.67+j*.136,t+.143),V(1.725,.038,.052),trim)end
end
assembly()
assembly("RearApron",V(0,sill+.7,t),.45,8)
local pipes=(vetra or lynx)and 2 or 1
for j=1,pipes do
local x=(vetra and 1.821 or 2.05)+(j-1)*.568
local y=sill+.411
round(x,y,t+.095,.292,.438,steel,metal)
round(x,y,t+.328,.222,.037,dark)
end
box(C(q*2.59,sill+.132,t+.162),V(.542,.078,.093),red,glow)
assembly("Diffuser")
for i=1,4 do box(C(q*i*.387,sill+.018,t-.44)*A(.17,0,0),V(.086,.435,1.457),carbon)end
end
assembly()
box(C(0,grilleY+.061,f-.18)*A(0,0,pi/4),V(.244,.244,.079),steel,metal)
if nord then
assembly("Carrier",V(.36,3.414,t+.5),.64,8)
local function spare(r,z,w,c,mat)
box(C(.36,3.414,t+z)*A(0,pi/2,0),V(w,r*2,r*2),c,mat,cyl)
end
spare(1.38,.56,1.11,rubber)
spare(.95,1.127,.059,trim,metal)
spare(.79,1.165,.046,dark)
for j=1,28 do
local cf=C(.36,3.414,t+.56)*A(0,0,2*pi*j/28)
box(cf*C(0,1.36,0),V(.174,.132,1.135),carbon)
end
for j=1,6 do
local cf=C(.36,3.414,t+1.238)*A(0,0,j*pi/3)
box(cf*C(0,.492,0),V(.202,.863,.097),0x99805F,metal)
box(cf*C(0,.207,.074),V(.076,.076,.065),steel,metal,ball)
end
spare(.164,1.29,.129,dark)
box(C(-1.926,3.19,t+.124),V(.765,.135,.232),steel,metal)
end
assembly("RearApron")
if vetra then
box(C(0,1.58,t+.07),V(2.44,.81,.12),carbon)
box(C(0,1.963,t+.137),V(2.19,.041,.092),steel,metal)
for _,q in ipairs({1,-1})do
box(C(q*.68,1.892,t+.143),V(.31,.035,.071),white,glow)
end
end
local plate=box(C(nord and -1.279 or 0,1.56+(nord and .185 or 0),t+.138),V(1.993,.516,.166),0xE2E5E1)
G.sign(plate,"NY   •   "..s.series,0x121B27,Enum.NormalId.Back,532)
assembly()
stop(box(C(0,profile[#profile][3]-.081,t+.068),V(1.9,.063,.071),red,glow))
if orbit or vetra then
assembly("Aerofoil",V(0,3.63,t-.43),.39,8)
for _,q in ipairs({-1,1})do
local ht=orbit and 4.02 or 3.293
l(V(q*2.06,2.976,6.99),V(q*2.06,ht,7.655),.156,carbon,poly,.217)
box(C(q*3.414,ht+.091,7.697)*A(-.139,0,0),V(.09,orbit and .577 or .262,1.01),orbit and color or carbon)
box(C(q*1.723,ht,7.721)*A(-.143,0,0),V(3.464,.122,.787),carbon)
box(C(q*1.723,ht+.077,8.084),V(3.473,.049,.097),color)
end
elseif nord then
for _,q in ipairs({-1,1})do
box(C(q*2.47,6.583,2.87),V(.167,.207,6.81),carbon)
for j=1,4 do box(C(q*2.47,6.482,j*2-2.1),V(.324,.302,.307),trim)end
end
for j=1,4 do box(C(0,6.69,j*1.72-1.95),V(5.23,.134,.137),trim)end
box(C(0,6.629,-.624),V(4.88,.41,.338),dark)
for j=-7,7 do box(C(j*.298,6.65,-.821),V(.23,.222,.067),white,glow)end
for j=1,3 do box(C(0,6.906,1.14+j*1.058),V(4.26,.479,.913),carbon)end
else
box(C(0,3.012,7.692)*A(-.18,0,0),V(6.492,.137,.461),color)
end
assembly()
if vetra then
for j=1,6 do
box(C(0,3.21-(j-1)*.036,5.184+(j-1)*.349)*A(.14,0,0),V(3.079,.089,.242),carbon)
end
end
end
if kit then
for _,state in pairs(rig.parts)do
for _,p in ipairs(state.model:GetDescendants())do
if p:IsA("BasePart")and p~=state.model.PrimaryPart then
if p:FindFirstChildWhichIsA("Light")then p.Transparency=1 else p:Destroy()end
end
end
end
rig.parts={}
if kit.v3 and rig.skin and rig.skin.headPos then
for _,l in ipairs(rig.lamps)do
local holder=l.Parent
if holder and holder:IsA("BasePart")then
local side=body.PrimaryPart.CFrame:PointToObjectSpace(holder.CFrame.Position).X<0 and "L"or "R"
local at=rig.skin.headPos[side]or Vector3.new((side=="L"and -1 or 1)*kit.meta.dims.width*.33,kit.meta.dims.height*.4,kit.meta.dims.front+.4)
holder.CFrame=body.PrimaryPart.CFrame*CFrame.new(at+Vector3.new(0,0,-.35))*CFrame.Angles(-.1,0,0)
l.Shadows=false l.Range=90 l.Brightness=3.2 l.Angle=70
end
end
end
local keep={}
for _,p in ipairs(rig.brakes)do
if p:IsA("MeshPart")or(rig.kitParts and rig.kitParts[p])then table.insert(keep,p)else p:Destroy()end
end
rig.brakes=keep
local cabin=kit.v3==true
for _,e in ipairs(kit.body)do if e.cat=="I"then cabin=true break end end
for _,p in ipairs(body:GetDescendants())do
if p:IsA("BasePart")and not p:IsA("MeshPart")and not(rig.kitParts and rig.kitParts[p])and p~=body.PrimaryPart and p~=rig.dash and not p:FindFirstChildWhichIsA("Light")then
local at=p.CFrame.Position
if cabin or at.Y<s.belly+.6 or math.abs(at.X)>2.6 then
p.Transparency=1 p.CastShadow=false
for _,g in ipairs(p:GetChildren())do if g:IsA("SurfaceGui")then g.Enabled=false end end
end
end
end
local ownWheel=false
for _,e in ipairs(kit.body)do if e.kind=="helm"then ownWheel=true break end end
if cabin and ownWheel and rig.steer then
for _,p in ipairs(rig.steer:GetDescendants())do if p:IsA("BasePart")then p.Transparency=1 p.CastShadow=false end end
end
local st=kit.meta and kit.meta.steer
if st and rig.skin and rig.skin.helm then
local c,n=V(st.c[1],st.c[2],st.c[3]),V(st.n[1],st.n[2],st.n[3]).Unit
local up=(V(0,1,0)-n*n.Y).Unit
local right=up:Cross(n).Unit
rig.helm={c=c,n=n,parts=rig.skin.helm,hands={}}
for _,q in ipairs({-1,1})do
local a=q*.98
local grip=c+(up*math.cos(a)+right*math.sin(a))*st.r
local elbow=grip+n*1.35-up*.62+right*q*.42
local hand=Instance.new("Part")
hand.Name="Glove"hand.Anchored=true hand.CanCollide=false hand.CanQuery=false hand.CanTouch=false hand.CastShadow=false
hand.Size=V(.34,.3,.4)hand.Material=Enum.Material.Fabric hand.Color=G.color(0x26272B)hand.Transparency=1
local mesh=Instance.new("SpecialMesh")mesh.MeshType=Enum.MeshType.Sphere mesh.Parent=hand
hand.Parent=body
local arm=Instance.new("Part")
arm.Name="Sleeve"arm.Anchored=true arm.CanCollide=false arm.CanQuery=false arm.CanTouch=false arm.CastShadow=false
arm.Shape=Enum.PartType.Cylinder arm.Size=V((elbow-grip).Magnitude,.3,.3)arm.Material=Enum.Material.Fabric
arm.Color=G.color(0x1E2633)arm.Transparency=1 arm.Parent=body
table.insert(rig.helm.hands,{hand=hand,arm=arm,grip=grip,elbow=elbow})
end
end
end
local shadow=G.root(nil,"Contact")
rig.shadow=shadow
for i=1,3 do
G.part(shadow,C(0,.042+i*.008,0),V(5.27+i*.822,.022,13.43+i*1.188),0x030713,poly,nil,.71+i*.043)
end
local function remember(group,name)
for _,p in ipairs(group:GetChildren())do
if p:IsA("BasePart")and p~=group.PrimaryPart and not(rig.kitParts and rig.kitParts[p])then
table.insert(rig.details,{part=p,cf=p.CFrame,size=p.Size,key=name})
end
end
end
remember(body,"Fixed")
for name,p in pairs(rig.parts)do remember(p.model,name)end
function rig:place(parent)
self.body.Parent=parent
self.shadow.Parent=parent
self.steer.Parent=parent
for _,r in ipairs(self.wheels)do r.model.Parent=parent end
end
function rig:pose(cf,pitch,roll,steer,spin,bob)
local v=self.state
local frame=cf*C(0,bob,0)*A(pitch,0,roll)
if v then
local c=v.corners
local drop=v.limp>0 and .185*math.min(2,v.limp)or 0
local sag=(c[2]+c[4]-c[1]-c[3])*.028
local lean=(c[1]+c[2]-c[3]-c[4])*.049
frame=frame*C(0,-drop,0)*A(sag,0,lean)
end
self.body:PivotTo(frame)
self.shadow:PivotTo(cf)
self.steer:PivotTo(frame*self.steerCF*A(0,0,-steer*3.17))
local h=self.helm
if h then
local P=C(h.c)
local turn=P*CFrame.fromAxisAngle(h.n,-steer*3.17)*P:Inverse()
for _,k in ipairs(h.parts)do if k.part.Parent then k.part.CFrame=frame*turn*k.cf end end
if self.cabinView then
for _,g in ipairs(h.hands)do
local grip=frame*(turn*g.grip)
local elbow=frame*g.elbow
g.hand.CFrame=CFrame.lookAt(grip,elbow)
g.arm.CFrame=CFrame.lookAt((grip+elbow)/2,elbow)*A(0,pi/2,0)
end
end
end
for i,r in ipairs(self.wheels)do
if not self.gone[i]then
local d=v and v.corners[i]or 0
local bent=d*d
local toe=r.side*bent*.464+(r.z<0 and -steer or 0)
local z=r.z+(r.z<0 and 1 or -1)*bent*.774
local shimmy=bent*.094*sin(spin)
r.model:PivotTo(cf*C((s.track-bent*.315)*r.side,s.rad+(self.ride and self.ride[i]or 0),z)*A(0,toe,r.side*bent*.48+shimmy)*A(-spin,0,0))
end
end
return frame
end
function rig:camera(inside)
self.skin:camera(inside)
self.cabinView=inside
if self.helm then
for _,g in ipairs(self.helm.hands)do g.hand.Transparency=inside and 0 or 1 g.arm.Transparency=inside and 0 or 1 end
end
end
function rig:crush(v,D,release)
if self.serial==v.serial then return end
self.serial,self.state=v.serial,v
local frame=self.body.PrimaryPart.CFrame
local function shaped(p)return V(D.shape(v,p.X,p.Y,p.Z))end
local function throw(model,center,kind,key)
model.Parent=nil
if release then release(model,center,kind,key)end
end
for _,k in ipairs(self.core or{})do
local p=k.cf.Position
local side=math.clamp(.5+p.X*.227,0,1)
local a=v.damage[1]*(1-side)+v.damage[2]*side
local extent=math.clamp((a-.43)*1.8,0,1)
local severe=v.peaks and math.max(v.peaks[1],v.peaks[2])>180
local dz=math.clamp((-p.Z-3.55)/3.68,0,1)
local fold=math.sin(p.X*2.4+p.Z*3.8)
local centre=(v.center or 0)*math.exp(-.7*p.X^2)
local amount=math.max(extent,centre)
local span=amount*dz
local localShift=D.offset(v.frame,p)*.31
local squeeze=span*((severe and 1.18 or .83)+.32*fold)+centre*dz*.58
local sag=span*(.26*math.sin(p.X*2.76)-.16+.09*math.sin(p.Y*4.4))
local buckle=span*(.14*math.cos(-p.Z*5.2+p.X)+.12*math.sin(p.Y*4))
k.obj.CFrame=frame*C(localShift+V(buckle,sag,squeeze))*k.cf*A(-span*.24,span*.44*math.cos(p.X*2.4+p.Z*3.8),span*.31*fold)
end
self.moved=self.skin:apply(v,D)
for name,part in pairs(self.parts)do
local n=part.zone
local crush=n==7 and v.front or n==8 and v.rear or v.damage[n]
if name=="NoseCore"then crush=math.max(v.center or 0,math.min(v.damage[1],v.damage[2])*.63+crush*.37)end
local tab=name=="NoseL"or name=="NoseR"
local peak=n==7 and math.min(v.peaks[1],v.peaks[2])or n==8 and math.min(v.peaks[5],v.peaks[6])or v.peaks[n]
local mounts={Hood=234,Deck=220,FrontL=206,FrontR=206,RearL=214,RearR=214,DoorL=192,DoorR=192}
local threshold=mounts[name]or(tab and 181 or 0)
local torn=threshold==0 or peak>threshold or(v.serial>1 and crush>.97 and peak>threshold*.62 and v.hit.power>68)
if not self.shed[name]and torn and crush>=part.limit then
self.shed[name]=true
self.amount=self.amount+1
throw(part.model,part.origin,"panel",name)
end
end
for i,w in ipairs(self.wheels)do
if not self.gone[i]and v.corners[i]>=.92 then
self.gone[i]=true
self.amount=self.amount+1
throw(w.model,V(),"wheel",i)
end
end
for i,lamp in ipairs(self.lamps)do
if v.damage[i]>.25 and lamp.Parent then lamp.Enabled=false end
end
for _,d in ipairs(self.details)do
if not self.shed[d.key]then
local p=d.cf.Position
local to=shaped(p)
local r=math.clamp((to-p).Magnitude,0,2.6)
if r>.0004 then
local factor=math.sin(p.Z*3.19+p.X*1.63)*r
local sx,sy,sz=d.size.X,d.size.Y,d.size.Z
if sz>1.17 and math.abs(p.Z)>2 then
local offset=d.cf.LookVector*sz*.5
local length=(shaped(p+offset)-shaped(p-offset)).Magnitude
d.part.Size=V(sx,sy,math.clamp(length,sz*.32,sz*1.22))
end
d.part.CFrame=frame*C(to-p)*d.cf*A(factor*.173,-factor*.103,factor*.158)
end
end
end
end
return rig
end
return Cars

end)() end
MODS.CoachMesh=function(game,script,require) return (function()

local V,C,A=Vector3.new,CFrame.new,CFrame.Angles
local M=Enum.Material
local cache={}
local function tables(level,prefix)
local keyName=prefix..level
if cache[keyName]then return cache[keyName]end
local groups={}
for k=0,2 do
for _,raw in ipairs(require(script.Parent[prefix..level..k]))do
local name,material,coords,indices=raw[1],raw[2],raw[3],raw[4]
local key=name
if name=="MirrorStay"then key=coords[1]<0 and "PortMirror"or "StarboardMirror"end
if name=="Daylight"or name=="LampMask"then key=coords[1]<0 and "HeadlampL"or "HeadlampR"end
if name=="Fin"or name=="Pipe"then key="Diffuser"end
if name=="WingStand"then key="Wing"end
if name=="PlateSeat"or name=="Bridge"then key="RearApron"end
if name=="ReflectorL"then key="HeadlampL"elseif name=="ReflectorR"then key="HeadlampR"end
if name=="Grille"then key="Splitter"elseif name=="GrateL"then key="NoseL"elseif name=="GrateR"then key="NoseR"end
if key=="Splitter"then key="NoseCore"end
if key=="FrontApron"then key=coords[1]<0 and "NoseL"or "NoseR"end
local id=key.."_"..material
local g=groups[id]or{key=key,mat=material,base={},faces={},fold={},id=id}
groups[id]=g
local offset=#g.base
for i=1,#coords,3 do g.base[#g.base+1]=V(coords[i],coords[i+1],coords[i+2])end
if raw[5]then
for i=1,#coords,3 do g.fold[offset+(i+2)/3]=V(raw[5][i],raw[5][i+1],raw[5][i+2])end
end
if level==1 then
local projector=(name=="HeadlampL"or name=="HeadlampR")and prefix=="Orbit"
local thin=(name=="Bridge"or name=="Grille"or name=="GrateL"or name=="GrateR"or name=="Fin"or name=="WingStand"or name=="ReflectorL"or name=="ReflectorR")
local led=(name=="TailL"or name=="TailR")and prefix=="Cage"
if name=="Pipe"or projector or((thin or led)and#coords==24)then
g.trim=g.trim or{}
g.skip=g.skip or{}
table.insert(g.trim,{first=offset+1,last=#g.base,kind=name=="Pipe"and "pipe"or projector and "lens"or "blade"})
for j=1,#indices,3 do g.skip[#g.faces+j]=true end
end
end
for i=1,#indices do g.faces[#g.faces+1]=indices[i]+offset end
end
end
cache[keyName]=groups
return groups
end
local tiles={}
local function grain(weave,x,y)
local checker=(math.floor(x/4)+math.floor(y/4))%2
local thread=checker==0 and x%4 or y%4
local speckle=(x*71+y*137+x*y*9)%23
local grey=weave and(117+thread*26+checker*21)or(244+speckle%12)
local rough=weave and 86+thread*9 or 47+speckle
local metal=weave and 34 or 152+speckle
local tilt=weave and(thread*7-11)or(speckle%5-2)
return grey,rough,metal,128+(checker==0 and tilt or 0),128+(checker==1 and tilt or 0)
end
local function material(service,weave)
local key=weave and 2 or 1
if tiles[key]~=nil then return tiles[key]end
tiles[key]=false
local images={}
local ok,result=pcall(function()
local maps={}
local size=Vector2.new(64,64)
for k,name in ipairs({"ColorMap","RoughnessMap","MetalnessMap","NormalMap"})do
local img=assert(service:CreateEditableImage({Size=size}))
images[k]=img
local bytes=buffer.create(16384)
for i=0,4095 do
local c,r,m,nx,ny=grain(weave,i%64,math.floor(i/64))
local a=k==1 and c or k==2 and r or k==3 and m or nx
buffer.writeu8(bytes,4*i,a)
buffer.writeu8(bytes,4*i+1,k==4 and ny or a)
buffer.writeu8(bytes,4*i+2,k==4 and 254 or a)
buffer.writeu8(bytes,4*i+3,255)
end
img:WritePixelsBuffer(Vector2.new(0,0),size,bytes)
maps[name]=Content.fromObject(img)
end
return service:CreateSurfaceAppearanceAsync(maps)
end)
if ok and result then
tiles[key]={surface=result,images=images}
else
for _,img in ipairs(images)do img:Destroy()end
end
return tiles[key]
end
local retryAt=0
return function(G,rig,s,color,assembly)
local body=rig.body
local prefix=({VETRA="Cage",ORBIT="Orbit",LYNX="Lynx",NORD="Nord"})[s.name]or({VETRA="Cage",ORBIT="Orbit",LYNX="Lynx",NORD="Nord"})[s.like or ""]
local skin={alive=true,fields={},broken={},inside=false}
local palette={Paint=color,Glass=0x111823,Lens=0x360916,Basalt=0x11141A,Diode=0xEE1126,Xenon=0xE9F6FF,Inox=0xB7BAC3}
local function props(g)
local m=g.mat
return palette[m],(m=="Diode"or m=="Xenon")and M.Neon or(m=="Inox"or m=="Paint")and M.Metal or M.SmoothPlastic,
m=="Glass"and .18 or nil,m=="Paint"and .116 or m=="Glass"and .31 or m=="Inox"and .28 or .036
end
for _,q in ipairs({-1,1})do
assembly(q<0 and "HeadlampL"or "HeadlampR",V(2.4*q,2,-8),.79,q<0 and 1 or 2)
assembly(q<0 and "TailL"or "TailR",V(2.32*q,2.4,8),.46,q<0 and 5 or 6)
assembly(q<0 and "PortMirror"or "StarboardMirror",V(4*q,3.2,-2.13),.32,q<0 and 3 or 4)
end
assembly("Hood",V(0,2.38,-5.7),.97,7)
assembly("Deck",V(0,3,5.3),.97,8)
for _,q in ipairs({-1,1})do
local suffix=q<0 and "L"or "R"
assembly("Front"..suffix,V(q*3,2,-4.7),.98,q<0 and 1 or 2)
assembly("Rear"..suffix,V(q*3,2,4.7),.98,q<0 and 5 or 6)
assembly("Door"..suffix,V(q*3,1.8,0),.97,q<0 and 3 or 4)
end
assembly("NoseL",V(-2.31,1.2,-7.93),.745,1)
assembly("NoseR",V(2.31,1.2,-7.93),.955,2)
assembly("NoseCore",V(0,1.2,-8.13),.66,7)
assembly("Wing",V(0,3.36,7.63),.4,8)
assembly("RearApron",V(0,2.1,8),.51,8)
assembly("Diffuser",V(0,.87,8),.42,8)
assembly()
local function trim(f,points,frame,col,mat,r)
f.trim=f.trim or{}
for index,t in ipairs(f.g.trim)do
local p=points[t.first]
local x0,x1,y0,y1,z0,z1=p.X,p.X,p.Y,p.Y,p.Z,p.Z
for j=t.first+1,t.last do
local a=points[j]
x0,x1=math.min(x0,a.X),math.max(x1,a.X)
y0,y1=math.min(y0,a.Y),math.max(y1,a.Y)
z0,z1=math.min(z0,a.Z),math.max(z1,a.Z)
end
local center=V(x0+x1,y0+y1,z0+z1)*.5
local dia=math.max(x1-x0,y1-y0)
local function fit(i,cf,size,tint,shape)
local key=index*2+i
local obj=f.trim[key]
if obj then obj.CFrame=frame*cf obj.Size=size
else f.trim[key]=G.part(f.group,frame*cf,size,tint,mat,shape,nil,r)end
end
if t.kind=="pipe"then
fit(0,C(center)*A(0,math.pi/2,0),V(z1-z0,dia,dia),col,Enum.PartType.Cylinder)
fit(1,C(center.X,center.Y,z1+.004)*A(0,math.pi/2,0),V(.019,dia*.81,dia*.81),0x090B0F,Enum.PartType.Cylinder)
elseif t.kind=="lens"then
local d=f.g.mat=="Xenon"and -.048 or f.g.mat=="Inox"and -.023 or 0
fit(0,C(center.X,center.Y,z0+d)*A(0,math.pi/2,0),V(.046,dia,dia),col,Enum.PartType.Cylinder)
else
local b,c,d=points[t.first+1],points[t.first+2],points[t.first+3]
local u=(b-p+c-d)*.5
local v=(d-p+c-b)*.5
local long,short=u,v
if v.Magnitude>u.Magnitude then long,short=v,u end
local angle=math.atan2(long.Y,long.X)
local width=math.abs(short.Y*math.cos(angle)-short.X*math.sin(angle))
fit(0,C(center)*A(0,0,angle),V(math.max(.012,long.Magnitude),math.max(.012,width),math.max(.012,z1-z0)),col)
end
end
end
local function update(f,v,D)
local g=f.g
local frame=body.PrimaryPart.CFrame
local moved=0
local points={}
for i,p in ipairs(g.base)do
local z=p
if v then
local x,y,w=p.X,p.Y,p.Z
local k=g.key
local lr=x<0 and 1 or 2
local d=v.damage
local blend=math.clamp(.5+x*.185,0,1)
local endZone=w<0 and 1 or 5
local energy=d[endZone]*(1-blend)+d[endZone+1]*blend
local extreme=(v.peaks and v.peaks[endZone+lr-1]or 0)>180
if k=="Canopy"and(v.tumble or v.roofDamage)then
local side=v.hit and v.hit.x or 0
z=p+V(-.14*side,-.66*math.exp(-((x-side*1.6)^2+w*w)*.32),.08)
elseif k:sub(1,8)=="Headlamp"or k=="TailL"or k=="TailR"then
local left=k:sub(-1)=="L"
local force=d[(w<0 and 1 or 5)+(left and 0 or 1)]
z=p+V((left and 1 or -1)*.063,-.16,w<0 and .37 or -.28)*force
elseif k:sub(1,4)=="Nose"then
local a=k=="NoseCore"and energy or d[lr]
local t=math.clamp(a*(.43+.64*a),0,1)*.94
z=p+V((x>0 and 1 or -1)*.064*math.sin(y*3),-.34+.25*math.sin(3*x),.44+.13*math.cos(3*x))*t
if k~="NoseCore"then
local span=math.clamp((3.46-math.abs(x))/2.1,0,1)
local ripple=math.sin(x*4.36+y*1.73)
z=z+V(.14*ripple,(y-1.42)*-.51+.23*ripple+.13*span,(2.3-y)*.32+.94*span+.12*ripple)*t*t
end
elseif g.fold[i]then
local a=energy
if k=="Hood"and v.center then
a=math.max(a,v.center*math.exp(-.37*x*x))
end
if k:sub(1,4)=="Door"then a=d[lr+2]*.74
elseif k:sub(1,4)=="Nose"and k~="NoseCore"then a=d[lr]
elseif k=="Cowl"then a=0 end
local t=math.clamp(a*(.43+.64*a),0,1)*(extreme and 1.07 or .94)
z=p+g.fold[i]*t
if k:sub(1,4)=="Door"and v.peaks and v.peaks[lr+2]>180 then
local hinge=math.clamp((w+2.56)/5,0,1)
z=z+V((lr==1 and -1 or 1)*hinge*.56,-hinge*.32,.085*hinge)
end
if k=="Hood"then
local lead=math.clamp((-w-4)/3.54,0,1)
local fan=math.sin((w+4.18)*5.97+.39*math.sin(x*2.7))
local band=math.sin(lead*math.pi)
z=z+V(.036*x*band,band*(.26*fan+.16*math.cos(x*3.1))+(extreme and .29 or 0)*lead,.31*band*fan)*t
end
elseif k=="Liner"then z=p+V(0,-.09,.12)*energy
elseif k=="Intake"or k=="DoorKnife"or k=="Sill"then
local a=d[lr+2]*math.clamp(1-(w/3.14)^2,0,1)
z=p+V((lr==1 and 1 or -1)*.74,.023,.08)*a
elseif g.mat~="Glass"then
z=p:Lerp(V(D.shape(v,x,y,w)),.23)
end
end
if v and v.frame and g.mat=="Paint"then
local delta=D.offset(v.frame,p)
z=z+delta*.22
if v.notches and p.Z< -4 and p.Y<3.8 then
local push=0
for slot,depth in pairs(v.notches)do
local dx=p.X-slot
push=math.max(push,depth*math.exp(-dx*dx*.84))
end
local nose=math.clamp((-p.Z-4)/3.45,0,1)
z=z+V(0,.24*math.sin((p.Z+4)*3.4),.81)*nose*push
end
local step=z-p
if step.Magnitude>2.42 then z=p+step.Unit*2.42 end
end
if(p-z).Magnitude>.005 then moved=moved+1 end
points[i]=z
end
if v and g.mat=="Paint"then
local function limit(a,b)
local d=points[b]-points[a]
local maxLen=(g.base[b]-g.base[a]).Magnitude*1.29+.004
if d.Magnitude>maxLen then
local correction=d.Unit*((d.Magnitude-maxLen)*.5)
points[a]=points[a]+correction points[b]=points[b]-correction
end
end
for pass=1,5 do
for j=1,#g.faces,3 do
local a,b,c=g.faces[j],g.faces[j+1],g.faces[j+2]
limit(a,b)limit(b,c)limit(c,a)
end
for i,z in ipairs(points)do
local step=z-g.base[i]
if step.Magnitude>2.42 then points[i]=g.base[i]+step.Unit*2.42 end
end
end
end
if f.mesh then
for i,z in ipairs(points)do f.mesh:SetPosition(f.ids[i],z-f.center)end
end
if not f.mesh then
local col,mat,alpha,r=props(g)
if g.trim then trim(f,points,frame,col,mat,r)end
for i=1,#g.faces,3 do
if not(g.skip and g.skip[i])then
local pair=f.pairs[i]or{}
f.pairs[i]=pair
G.tri(f.group,points[g.faces[i]],points[g.faces[i+1]],points[g.faces[i+2]],col,mat,alpha,r,.014,pair,frame)
end
end
end
return moved
end
local function brakes()
rig.brakes={}
for _,f in pairs(skin.fields)do
if f.g.mat=="Diode"then
for _,p in ipairs(f.group:GetChildren())do table.insert(rig.brakes,p)end
end
end
rig.braking=nil
end
for id,g in pairs(tables(1,prefix))do
local owner=rig.parts[g.key]and rig.parts[g.key].model or body
local f={group=G.group(owner,s.series.."_"..id),g=g,pairs={},window=tonumber(g.key:match("Window(%d)"))}
skin.fields[id]=f
update(f)
end
brakes()
function skin:camera(inside)
self.inside=inside
for _,f in pairs(self.fields)do
if f.g.mat=="Glass"and not f.lost then
for _,part in ipairs(f.group:GetChildren())do part.LocalTransparencyModifier=inside and 1 or 0 end
end
end
end
function skin:apply(v,D)
self.struck=true
if self.status=="ЗАГРУЗКА"then self.status="ПРЕРВАНО ДТП"end
local moved=0
local cracks={v.front,v.damage[3],v.damage[4],v.rear}
for _,f in pairs(self.fields)do
if not f.lost and not rig.shed[f.g.key]then
if f.window and cracks[f.window]>(f.window==1 and .71 or .52)then
self.broken[f.window]=true f.lost=true f.group:Destroy()
else moved=moved+update(f,v,D)end
end
end
local hit=v.hit
if hit and(self.marks or 0)<6 then
local q=hit.x<0 and -1 or 1
local frame=body.PrimaryPart.CFrame
self.marks=(self.marks or 0)+1
if hit.side then
for n=1,3 do
local prev
for j=-9,9 do
local z=j*.219
local a=v.damage[q<0 and 3 or 4]
local x=3.506-.214*math.exp(-((z-1.42)/1.21)^2)-.49*a*a*(1-(z/3.14)^2)
local p=frame*V(q*x,1.45+n*.128+j*.009+.018*math.sin(j),z)
if prev then G.line(body,prev,p,.026,n==1 and 0x9E988A or 0x432D23)end
prev=p
end
end
elseif v.front<.28 and hit.f>.5 then
for j=1,3 do
local x=math.clamp(hit.x*2.7,-2.3,2.3)
G.line(body,frame*V(x-.36,1.26+j*.046,-8.419),frame*V(x+.33,1.19+j*.046,-8.415),.018,0x765244)
end
elseif v.front>.285 and not self.broken[1]and not self.split then
self.split=true
for i=1,6 do
local a=i*1.047
local t=math.sin(a)*.39
G.line(body,frame*V(q*1.13,3.66,-2.14),frame*V(q*1.13+math.cos(a)*.48,3.66+.48*t,-2.14+t),.017,0xB2BFC2)
end
end
end
return moved
end
function skin:release()
self.alive=false
for _,f in pairs(self.fields)do if f.mesh then f.mesh:Destroy()end end
end
function skin:polish()
local requested=G.quality
self.lod=requested<=2 and 1 or 0
self.status="ЗАГРУЗКА"
self.model=s.series.." / "..prefix
self.hi=0 self.failures=0
self.pbr=0
self.total=0 self.loaded=0
for _ in pairs(self.fields)do self.total=self.total+1 end
local function fullPanels()
if requested<3 or not self.alive or self.struck then return end
local data=tables(0,prefix)
for id,f in pairs(self.fields)do
if not self.alive or self.struck then return end
local g=data[id]
if not f.mesh and g and(g.mat=="Paint"or g.mat=="Glass")and#g.faces>#f.g.faces then
local old=f.group
f.group=G.group(old.Parent,old.Name)
f.g,f.pairs,f.trim=g,{},nil
self.hi=self.hi+1
update(f)
old:Destroy()
task.wait()
end
end
if self.alive then self:camera(self.inside)end
end
if os.clock()<retryAt then self.status="РЕЗЕРВ"task.spawn(fullPanels)return end
task.spawn(function()
local order={}
for id in pairs(self.fields)do table.insert(order,id)end
local function priority(id)
local m=self.fields[id].g.mat
if id=="Hood_Paint"then return 0 end
return m=="Paint"and 1 or m=="Glass"and 2 or 3
end
table.sort(order,function(a,b)
local x,y=priority(a),priority(b)
return x<y or x==y and a<b
end)
local data=tables(self.lod,prefix)
for _,id in ipairs(order)do
if not self.alive or self.struck then return end
local f,g=self.fields[id],data[id]
local mesh,part
local ok,err=pcall(function()
local service=game:GetService("AssetService")
mesh=assert(service:CreateEditableMesh(),"EditableMesh budget")
local lo,hi=V(20,20,20),V(-20,-20,-20)
for _,p in ipairs(g.base)do
lo=V(math.min(lo.X,p.X),math.min(lo.Y,p.Y),math.min(lo.Z,p.Z))
hi=V(math.max(hi.X,p.X),math.max(hi.Y,p.Y),math.max(hi.Z,p.Z))
end
local center=(lo+hi)*.5
local ids,normals={},{}
for i,p in ipairs(g.base)do ids[i]=mesh:AddVertex(p-center)normals[i]=mesh:AddNormal()end
local coat=requested>=3 and(g.mat=="Paint"or g.mat=="Basalt")and material(service,g.mat=="Basalt")
local uv={}
if coat then
for i,p in ipairs(g.base)do
uv[i]=mesh:AddUV(Vector2.new((p.X+.53*p.Y)*.84,(p.Z-.49*p.Y)*.84))
end
end
local sheet=not g.fold[1]
for i=1,#g.faces,3 do
local a,b,c=g.faces[i],g.faces[i+1],g.faces[i+2]
local face=mesh:AddTriangle(ids[a],ids[b],ids[c])
mesh:SetFaceNormals(face,{normals[a],normals[b],normals[c]})
if coat then mesh:SetFaceUVs(face,{uv[a],uv[b],uv[c]})end
if sheet then mesh:AddTriangle(ids[c],ids[b],ids[a])end
end
part=service:CreateMeshPartAsync(Content.fromObject(mesh))
if not self.alive or self.struck then part:Destroy()mesh:Destroy()return end
part.Name="Blender_"..id
pcall(function()part.DoubleSided=true end)
part.Anchored=true part.CanCollide=false part.CanTouch=false part.CanQuery=false
local col,mat,alpha,r=props(g)
part.Material=mat part.Color=G.color(col)part.Transparency=alpha or 0 part.Reflectance=r
if coat then
pcall(function()
local sa=coat.surface:Clone()
sa.Color=G.color(col)
sa.Parent=part
part.Color=G.color(0xFFFFFF)
part.Reflectance=0
self.pbr=self.pbr+1
end)
end
part.CFrame=body.PrimaryPart.CFrame*C(center)
if g.mat=="Glass"and self.inside then part.LocalTransparencyModifier=1 end
local old={}for _,p in ipairs(f.group:GetChildren())do old[#old+1]=p end
part.Parent=f.group
self.loaded=self.loaded+1
if self.lod==0 then self.hi=self.hi+1 end
f.mesh,f.g,f.center,f.ids,f.pairs,f.trim=mesh,g,center,ids,nil,nil
for _,p in ipairs(old)do p:Destroy()end
if g.mat=="Diode"then brakes()end
end)
if not ok then
if part then part:Destroy()end
if mesh then mesh:Destroy()end
self.status=self.loaded>0 and "СМЕШАННЫЙ"or "РЕЗЕРВ"
warn(s.series.." uses indexed fallback",id,err)
self.failures=self.failures+1
if not mesh or self.failures>=3 then
if not mesh then retryAt=os.clock()+30 end
fullPanels()
return
end
end
end
if self.loaded==self.total then self.status="MESH"else fullPanels()end
if G.prepareLeaves then G.prepareLeaves()end
end)
end
return skin
end

end)() end
MODS.Peds=function(game,script,require) return (function()

local Peds={}
local V,C,A=Vector3.new,CFrame.new,CFrame.Angles
local actors=setmetatable({},{__mode="k"})
local function bank()
return game:GetService("ReplicatedStorage"):FindFirstChild("MidtownPeople")
end
function Peds.prepare()
if bank()then return end
local templates=Instance.new("Folder")
templates.Name="MidtownPeople"
templates.Parent=game:GetService("ReplicatedStorage")
local rng=Random.new()
local skin={0xEAB98D,0xC58D68,0x89543E,0xEACAA8,0xA3684A,0x754533}
local shirts={0x314251,0x775D4D,0x375850,0x8B4143,0xBDC5BC,0x515C78,0xC69B68}
local accessories={}
for _,kind in ipairs({"Hat","HairAccessory","Shirt","Pants","FaceAccessory"})do
task.spawn(function()
pcall(function()
local p=CatalogSearchParams.new()
p.CreatorName="Roblox"p.MaxPrice=0 p.IncludeOffSale=false
p.AssetTypes={Enum.AvatarAssetType[kind]}
local list=game:GetService("AvatarEditorService"):SearchCatalogAsync(p):GetCurrentPage()
local ids={}
for _,item in ipairs(list)do
if item.Price==0 and item.CreatorName=="Roblox"and item.Id then table.insert(ids,item.Id)end
end
if#ids>0 then accessories[kind]=ids end
end)
end)
end
local function pick(key,default)
local a=accessories[key]or default
if a then return a[rng:NextInteger(1,#a)]end
end
local function rgb(c)return Color3.fromRGB(math.floor(c/65536),math.floor(c/256)%256,c%256)end
local players=game:GetService("Players")
for i=1,10 do
local d=Instance.new("HumanoidDescription")
local face=rgb(pick("",skin))
d.HeadColor=face d.LeftArmColor=face d.RightArmColor=face
d.TorsoColor=rgb(shirts[1+i%#shirts])
d.LeftLegColor=rgb(i%2==0 and 0x304353 or 0x322F36)d.RightLegColor=d.LeftLegColor
d.HeightScale=rng:NextNumber(.96,1.05)d.WidthScale=rng:NextNumber(.88,1)
if i%4==0 and accessories.Hat then d.HatAccessory=tostring(pick("Hat"))
else d.HairAccessory=tostring(pick("HairAccessory",{63690008,48474294,376526888,62241601}))end
if i%3==0 and accessories.FaceAccessory then d.FaceAccessory=tostring(pick("FaceAccessory"))end
d.Shirt=pick("Shirt",{382538503,398633812,144076358})
d.Pants=pick("Pants",{398633584,382537569})
local function create()
return players:CreateHumanoidModelFromDescriptionAsync(d,Enum.HumanoidRigType.R15)
end
local ok,model=pcall(create)
if not ok then
d.HatAccessory=""d.HairAccessory=""d.FaceAccessory=""d.Shirt=0 d.Pants=0
ok,model=pcall(create)
end
d:Destroy()
if ok and model and model:FindFirstChild("HumanoidRootPart")then
local root=model.HumanoidRootPart
model.PrimaryPart=root
local h=model:FindFirstChildOfClass("Humanoid")
h.DisplayDistanceType=Enum.HumanoidDisplayDistanceType.None
h.BreakJointsOnDeath=false h.RequiresNeck=false h.EvaluateStateMachine=false h.AutoRotate=false
for _,p in ipairs(model:GetDescendants())do
if p:IsA("BasePart")then
p.Anchored=p==root p.CanCollide=false p.CanTouch=false p.CanQuery=true
p.Massless=p~=root p.CastShadow=i%2==0
elseif p:IsA("LuaSourceContainer")then p:Destroy()end
end
model:SetAttribute("Lift",math.max(2.65,h.HipHeight+root.Size.Y*.5))
model.Name="Walker"..i model.Parent=templates
else warn("Midtown: R15 template unavailable",i)end
task.wait(.36)
end
end
local anims={talk=507766666,duck=507766666,walk=507777826,idle=507766666,sit=2506281703,run=507767714,phone=507777826,paper=507766666,stroll=507777826}
local rates={walk=.36,phone=.3,stroll=.3,run=.78,idle=1,paper=.6,sit=1}
local function prop(model,kind)
local hand=model:FindFirstChild("RightHand")
if not hand then return end
local p=Instance.new("Part")
p.Name="Prop"p.CanCollide=false p.CanQuery=false p.CanTouch=false p.Massless=true p.CastShadow=false
if kind=="phone"then
p.Size=Vector3.new(.32,.62,.06)p.Color=Color3.fromRGB(20,22,26)p.Material=Enum.Material.Glass
p.CFrame=hand.CFrame*C(0,-.25,-.12)*A(-.4,0,0)
local screen=Instance.new("Part")screen.Size=Vector3.new(.26,.5,.02)screen.Material=Enum.Material.Neon
screen.Color=Color3.fromRGB(150,200,255)screen.CanCollide=false screen.CanQuery=false screen.Massless=true
screen.CFrame=p.CFrame*C(0,0,-.035)screen.Parent=p
local w=Instance.new("WeldConstraint")w.Part0=p w.Part1=screen w.Parent=screen
else
p.Size=Vector3.new(1.7,1.15,.04)p.Color=Color3.fromRGB(226,222,210)p.Material=Enum.Material.SmoothPlastic
p.CFrame=hand.CFrame*C(-.75,-.1,-.45)*A(-.25,0,0)
end
local w=Instance.new("WeldConstraint")w.Part0=hand w.Part1=p w.Parent=p
p.Parent=model
return p
end
function Peds.pose(model,action)
local a=actors[model]
if not a or a.down or action==a.current then return end
if a.current and a.tracks[a.current]then a.tracks[a.current]:Stop(.16)end
a.current=action
for _,joint in ipairs(a.arms)do
joint[1].C0=joint[2]*(action=="talk"and joint[3]==1 and A(.9,-.26,.42)or
action=="duck"and A(2.58,0,-joint[3]*.27)or
action=="hands"and A(math.rad(150),0,joint[3]*.28)or
action=="cash"and A(1.42,0,joint[3]*.19)or
action=="phone"and joint[3]==1 and A(1.75,.15,.55)or
action=="paper"and A(1.25,0,joint[3]*-.32)or C())
end
if(action=="phone"or action=="paper")and not a.prop then a.prop=prop(model,action)end
if a.prop and action~="phone"and action~="paper"then a.prop:Destroy()a.prop=nil end
if not anims[action]then return end
if not a.tracks[action]then
local clip=Instance.new("Animation")
clip.AnimationId="rbxassetid://"..anims[action]
local ok,track=pcall(function()return a.animator:LoadAnimation(clip)end)
clip:Destroy()
if not ok then return end
track.Looped=true a.tracks[action]=track
end
a.tracks[action]:Play(.18,1,rates[action]or 1)
end
function Peds.actor(parent,id,cf,action)
local shelf=bank()
if not shelf then return end
local options=shelf:GetChildren()
if#options==0 then return end
local model=options[1+(id-1)%#options]:Clone()
local h=model:FindFirstChildOfClass("Humanoid")
local root=model:FindFirstChild("HumanoidRootPart")
if not h or not root or not model:GetAttribute("Lift")then model:Destroy()return end
model.PrimaryPart=root
local anim=h:FindFirstChildOfClass("Animator")or Instance.new("Animator",h)
local a={animator=anim,arms={},tracks={}}
for _,part in ipairs(model:GetDescendants())do
if part:IsA("Motor6D")and(part.Name=="LeftShoulder"or part.Name=="RightShoulder")then
table.insert(a.arms,{part,part.C0,part.Name=="LeftShoulder"and -1 or 1})
end
end
local neck=model:FindFirstChild("Neck",true)
if neck and neck:IsA("Motor6D")then a.neck=neck a.neutral=neck.C0 end
actors[model]=a
model:SetAttribute("Pedestrian",true)
model:PivotTo(cf*C(0,model:GetAttribute("Lift"),0))
model.Parent=parent
Peds.pose(model,action)
return model
end
local fallen=0
function Peds.hit(model,impulse)
local a=actors[model]
if not a or a.down or not model.Parent then return false end
a.down=true
if fallen>=5 then model:Destroy()return true end
fallen+=1
local root=model.PrimaryPart
local floor=Instance.new("Part")
floor.Name="RagdollFloor"floor.Anchored=true floor.Transparency=1
floor.CanQuery=false floor.CanTouch=false floor.Size=V(124,.35,124)
floor.CFrame=C(root.Position-V(0,model:GetAttribute("Lift")+.2,0))
floor.Parent=model
task.delay(4,function()
fallen-=1 actors[model]=nil model:Destroy()
end)
for _,track in pairs(a.tracks)do track:Stop(0)end
for _,j in ipairs(model:GetDescendants())do
if j:IsA("Motor6D")and j.Part0 and j.Part1 and j.Part0~=root and j.Part1~=root then
local u,v=Instance.new("Attachment"),Instance.new("Attachment")
u.CFrame=j.C0 v.CFrame=j.C1 u.Parent=j.Part0 v.Parent=j.Part1
local joint=Instance.new("BallSocketConstraint")
joint.Attachment0=u joint.Attachment1=v joint.LimitsEnabled=true joint.UpperAngle=49
joint.TwistLimitsEnabled=true joint.TwistLowerAngle=-27 joint.TwistUpperAngle=27
joint.Parent=j.Part0
local no=Instance.new("NoCollisionConstraint")
no.Part0=j.Part0 no.Part1=j.Part1 no.Parent=j.Part0
j.Enabled=false
end
end
local velocity=typeof(impulse)=="Vector3"and impulse or V(0,5,0)
if velocity.Magnitude>50 then velocity=velocity.Unit*50 end
for _,p in ipairs(model:GetChildren())do
if p:IsA("BasePart")and p~=floor then
p.Anchored=false p.Massless=false p.CanCollide=p~=root
p.AssemblyLinearVelocity=velocity
end
end
return true
end
local panic={}
function Peds.panic(id,center,expires)
panic[id]={point=center,untilTime=expires}
end
local doors={}
function Peds.door(id,t)
return(doors[id]or 0)>t
end
function Peds.route(track,time,signalClock)
local i=track.id
local yaw=math.pi
if track.seat then
local phase=(time+i*4)%30
local u=math.clamp(math.min(phase,30-phase)/3,0,1)
if u==1 then return track.cf*C(0,-.64,0),"sit"end
return track.cf*C((1-u)*13,0,-5*(1-u))*A(0,phase<15 and 1.94 or -1.2,0),"walk"
elseif track.chat then
local wave=math.sin(time*.91+i*.3)
return track.cf*A(0,.09*wave,0),wave*track.chat>.26 and "talk"or "idle"
elseif track.shop then
local phase=(time+i*2.7)%32
local u=math.min(phase,32-phase)
local side=track.flank
if u>12 then return track.cf,"idle",true end
local x=side*math.max(0,40-u*5)
local z=-(track.inset or 14)+math.max(0,u-8)*((track.inset or 14)+6)/4
local angle=u<8 and side*yaw/2 or yaw
if phase>16 then angle+=yaw end
return track.cf*C(x,0,z)*A(0,angle,0),"walk",false,u>9
elseif track.phase then
local phase=signalClock+track.phase
local u=math.clamp((phase%24-12)/11,0,1)
local way=math.floor(phase/24)%2==0 and 1 or -1
return track.cf*C(0,0,(.5-u)*way*66)*A(0,way==1 and 0 or yaw,0),u>0 and u<1 and "walk"or "idle"
end
local k=i%23
local action=k==0 and "run"or k%8==1 and "phone"or k==3 and "paper"or k==4 and "idle"or k%6==5 and "stroll"or "walk"
local speed=action=="run"and 10 or(action=="idle"or action=="paper")and 0 or 4+(i%9)*.25
local u=(time*speed/track.len+i*.618)%2
return track.cf*C(0,0,(math.abs(1-u)-.5)*track.len)*A(0,u>1 and yaw or 0,0),action
end
function Peds.crowd(G,R,parent)
local X=R.origin
local tracks={}
local function path(t,length,phase,seat)
local track={cf=t,len=length,phase=phase,seat=seat,id=#tracks+1}
table.insert(tracks,track)
return track
end
for _,z in ipairs({0,445,1100,1850,2600,3370,4250})do
for j=-11,11 do
local x=j*176
if(z>0 or math.abs(x)<1190)and(z~=445 or x> -1150)then
for _,side in ipairs({-1,1})do
local center=z+side*(z==3370 and 30 or 24)
local free=true
for _,axis in ipairs({-2010,-1380,-640,170,810,1200,1840})do
if math.abs(x-axis)<113 then free=false end
end
if free then path(C(X+x,.32,center)*A(0,math.pi/2,0),124)end
end
end
end
end
for _,x in ipairs({-2010,-1380,-640,170,810,1200,1840})do
for _,z in ipairs({768,1260,1490,1680,2020,2250,2440,2770,3005,3200,3550,3760,4050})do
if x~=-1380 or z>1100 then
for _,side in ipairs({-1,1})do path(C(X+x+side*(x==-1380 and 24 or 21),.36,z),157)end
end
end
end
for i=0,64,4 do
path(C(X-1380+i*40,.08,-158-46*math.sin(i*.27))*A(0,.28*math.cos(i*.27),0)*C(0,0,13),0,nil,true)
end
for z=-1410,4390,145 do
path(C(X+2908,.02,z),138)
if z%2==0 then path(C(X+2842,.02,z),127)end
end
for _,pier in ipairs(R.piers)do
path(C(X+2937+pier[2]*.42,.02,pier[1])*A(0,-math.pi/2,0),pier[2]*.96)
end
for _,signal in ipairs(G.crossings)do path(C(signal.x+37,.12,signal.z),82,signal.phase)end
for _,shop in ipairs(R.stores)do
for _,sign in ipairs({1,-1})do
local track=path(shop.frame*C(0,.33,0),60)
track.shop=shop.id track.flank=sign
end
end
for _,corner in ipairs({{-1037,1147},{-430,1146},{-1418,2150},{-1342,1960},{210,721},{-681,1292},{121,133},{270,40},{-470,-51},{-690,2820},{-591,1468},{1880,1950}})do
local t=C(X+corner[1],.32,corner[2])
for _,sign in ipairs({-1,1})do
local track=path(t*C(0,0,sign*2.6)*A(0,sign==1 and 0 or math.pi,0),0)
track.chat=sign track.center=t.Position
end
end
for i,g in ipairs(R.greens or{})do
if R.greenUse(i)=="park"then
local w,d=g[3]-g[1],g[4]-g[2]
local mid=C(X+(g[1]+g[3])/2,.4,(g[2]+g[4])/2)
path(mid*C(0,0,2)*A(0,math.pi/2,0),w-6)
end
end
do
local bins={}
for _,b in ipairs(R.walls or{})do
if b[5]<8 then
for i=math.floor((b[1]-b[3]/2)/160),math.floor((b[1]+b[3]/2)/160)do
for j=math.floor((b[2]-b[4]/2)/160),math.floor((b[2]+b[4]/2)/160)do
local k=i*1000+j
bins[k]=bins[k]or{}table.insert(bins[k],b)
end
end
end
end
local function clear(pos,margin)
local x,z=pos.X,pos.Z
for _,e in ipairs(R.cells[math.floor(x/160)*1000+math.floor(z/160)]or{})do
local u,v=x-e.a.x,z-e.a.z
local s=math.clamp(u*e.dx+v*e.dz,0,e.len)
local ox,oz=u-s*e.dx,v-s*e.dz
if ox*ox+oz*oz<(e.curb+margin)^2 then return false end
end
x-=X
for _,b in ipairs(bins[math.floor(x/160)*1000+math.floor(z/160)]or{})do
if math.abs(x-b[1])<b[3]/2+1.4 and math.abs(z-b[2])<b[4]/2+1.4 then return false end
end
return true
end
Peds.clear=clear
local kept={}
for _,t in ipairs(tracks)do
local ok=true
if t.phase then
ok=false
elseif t.shop then
t.inset=5.6
ok=clear((t.cf*C(0,0,-5.6)).Position,.6)
elseif t.seat then
for u=0,1,.25 do if not clear((t.cf*C((1-u)*13,0,-5*(1-u))).Position,1.2)then ok=false break end end
elseif t.chat then
ok=clear(t.cf.Position,3)
elseif(t.len or 0)>0 then
local p=t.cf.Position
local e,d,along,nx,nz=R.near(p.X,p.Z)
if e and d>.5 and d<e.curb+24 then
local side=Vector3.new(nx,0,nz)/d
local base=Vector3.new(e.a.x+e.dx*along,p.Y,e.a.z+e.dz*along)+side*(e.curb+5)
t.cf=CFrame.lookAt(base,base+Vector3.new(e.dx,0,e.dz))
end
local n=24
local best,bestFrom,run,from=0,0,0,0
for i=0,n do
if clear((t.cf*C(0,0,(i/n-.5)*t.len)).Position,1.6)then
if run==0 then from=i end
run+=1
if run>best then best,bestFrom=run,from end
else run=0 end
end
local span=(best-1)/n*t.len
if best>=2 and span>=26 then
local mid=((bestFrom+(best-1)/2)/n-.5)*t.len
t.cf=t.cf*C(0,0,mid)t.len=span
else ok=false end
end
if ok then kept[#kept+1]=t t.id=#kept end
end
tracks=kept
end
local live,clock,refresh={},0,0
local spare={}
local function rest(t)
local m=t.model t.model=nil
if not m then return end
local a=actors[m]
if a and not a.down and m.Parent and#spare<10 then
m:PivotTo(C(X,-420,0))spare[#spare+1]=m
else actors[m]=nil m:Destroy()end
end
local sirens={}
local scene=workspace:FindFirstChild("ApexWorld")
return function(v,dt,driving)
clock+=dt
local q=G.quality or 2
local fast=driving and math.clamp((math.abs(v.speed)-110)/120,0,1)or 0
local budget=math.floor(({5,11,21,32})[q]*math.clamp(tonumber(G.pedestrians)or 1,0,1)*(1-.45*fast)+.5)
if clock>=refresh then
refresh=clock+.38
table.clear(sirens)
if scene then
for _,obj in ipairs(scene:GetChildren())do
if obj.Name=="PoliceCar"and obj:IsA("Model")then
local sound=obj:FindFirstChildWhichIsA("Sound",true)
if sound and sound.Playing and sound.Looped then table.insert(sirens,obj:GetPivot().Position)end
end
end
end
local near={}
for i,t in ipairs(tracks)do
local p=t.center or t.cf.Position
local d=(p.X-v.x)^2+(p.Z-v.z)^2
if d<(150+q*63)^2 and(t.ready or 0)<clock then
t.weight=d*(t.model and .78 or 1)*(t.seat and .53 or t.shop and .42 or t.chat and .75 or 1)
t.id=i near[#near+1]=t
end
end
table.sort(near,function(a,b)return a.weight<b.weight end)
local nextLive={}
for i=1,math.min(#near,budget)do nextLive[near[i]]=true end
for t in pairs(live)do
if not nextLive[t]and t.model then rest(t)t.flee=nil end
end
live=nextLive
end
local signalClock=os.clock()
for key,event in pairs(panic)do
if workspace:GetServerTimeNow()>event.untilTime then panic[key]=nil end
end
local new=0
for t in pairs(live)do
local cf,action,hidden,entering=Peds.route(t,clock,signalClock)
if entering and not t.flee then doors[t.shop]=signalClock+.6 end
if hidden and not t.flee then
rest(t)
continue
end
if t.flee then
local d=clock-t.flee
if d>=3 then
t.flee=nil t.ready=clock+5
rest(t)
continue
elseif t.jump then
local u=math.min(d/.58,1)
if d<=.58 or not t.escape2 then
cf=t.escape*C(0,2.1*math.sin(math.pi*u),-u*4)
else
cf=t.escape2*C(0,0,-(d-.58)*9)
end
action="run"
elseif d<.44 then
cf=t.escape*C(0,-.9,0)*A(-.57,0,0)
action="duck"
else
cf=t.escape*C(0,0,-(d-.44)*14)
action="run"
end
end
if not t.model and(t.ready or 0)<clock and new<(fast>0 and 1 or 2)then
local m=table.remove(spare)
if m and m.Parent and actors[m]then t.model=m
else new+=1 t.model=Peds.actor(parent,t.id,cf,action)end
end
if t.model then
local actor=actors[t.model]
if not actor or actor.down then t.model=nil t.ready=clock+10 t.flee=nil
else
local p=cf.Position
if not t.flee then
for _,event in pairs(panic)do
local delta=p-event.point
if delta.Magnitude<108 then
local away=V(delta.X,0,delta.Z)
local axis=t.shop and t.cf.RightVector or t.cf.LookVector
axis=V(axis.X,0,axis.Z)
axis=axis.Magnitude>.1 and axis.Unit or V(1,0,0)
local dir=(away:Dot(axis)>=0)and axis or -axis
t.escape=CFrame.lookAt(p,p+dir)
t.jump=false
t.flee=clock
break
end
end
end
local rel=V(p.X-v.x,0,p.Z-v.z)
if driving and math.abs(v.speed)>7 and rel.Magnitude<54 then
local dir=V(math.sin(v.yaw),0,-math.cos(v.yaw))*math.sign(v.speed)
local along=dir:Dot(rel)
local side=rel-dir*along
if math.abs(along)<8.6 and side.Magnitude<4.2 then
Peds.hit(t.model,dir*math.min(39,math.abs(v.speed)*.43)+V(0,10,0))
t.model=nil t.ready=clock+10 t.flee=nil
elseif along>0 and along<math.clamp(math.abs(v.speed)*.72,13,48)and side.Magnitude<8.5 and not t.flee and not t.seat then
t.jump=true
t.flee=clock t.escape=CFrame.lookAt(p,p+(side.Magnitude>.2 and side or V(-dir.Z,0,dir.X)))
local axis=t.shop and t.cf.RightVector or t.cf.LookVector
axis=V(axis.X,0,axis.Z)
axis=axis.Magnitude>.1 and axis.Unit or V(1,0,0)
local landed=t.escape*C(0,0,-4)
t.escape2=CFrame.lookAt(landed.Position,landed.Position+((dir:Dot(axis)>=0)and axis or -axis))
end
end
if t.model then
if actor.neck then
local yaw=0
if not t.flee then
for _,source in ipairs(sirens)do
local rel=cf:PointToObjectSpace(source)
if rel.Magnitude<88 then yaw=math.clamp(math.atan2(-rel.X,-rel.Z),-.92,.92)break end
end
end
actor.look=(actor.look or 0)+(yaw-(actor.look or 0))*math.min(1,dt*6)
if yaw~=0 or math.abs(actor.look)>.002 then actor.neck.C0=actor.neutral*A(0,actor.look,0)end
end
Peds.pose(t.model,action)
t.model:PivotTo(cf*C(0,t.model:GetAttribute("Lift"),0))
end
end
end
end
end
end
return Peds

end)() end
MODS.Venues=function(game,script,require) return (function()
local Venues={}
local V,C,A=Vector3.new,CFrame.new,CFrame.Angles
local M=Enum.Material
local chalk,ink,gold=0xE9E0CE,0x1D2831,0xD4A66B
local function lettering(G,p,name,color)
local text=G.sign(p,name,color or chalk,nil,math.floor(142*p.Size.X/p.Size.Y))
text.Parent.LightInfluence=.26 text.Parent.MaxDistance=280
return text
end
function Venues.front(G,parent,s,w,d,color)
local function b(x,y,z,a,h,l,c,mat,alpha)
return G.part(parent,s.frame*C(x,y,z),V(a,h,l),c,mat or M.Concrete,nil,alpha)
end
b(0,7.5,(d+35)/2,w,15,d-35,color)
for _,side in ipairs({-1,1})do
b(side*(w+48)/4,7.5,17.5,(w-48)/2,15,35,color)
b(side*23.6,7.5,17.5,.8,15,35,ink,M.Metal)
b(side*14,5.6,0,20,10.8,.4,0x6B8890,M.Glass,.62)
b(side*14,1.1,-.28,20,2,.75,s.tint,M.Metal)
for k=0,3 do b(side*(4+k*6.5),6,-.36,.34,12,.54,ink,M.Metal)end
b(side*3.93,6,-.37,.11,11,.16,0xFFE2A6,M.Neon)
b(side*(w+48)/4,7,-.11,(w-54)/2,10,.37,0x385263,M.Glass,.13)
end
b(0,12.8,-1.7,51,3.8,4.7,s.tint,M.Metal)
b(0,10.85,-3.87,49,.16,.41,0xFFD8A4,M.Neon)
lettering(G,b(0,12.8,-4.13,39,3.4,.18,s.tint,M.Metal),s.label.."    /    OPEN")
for _,side in ipairs({-1,1})do
local center=side*(w+48)/4
local width=(w-48)*.5
b(center,2,-.33,width,3,.8,color,M.Marble)
b(center,12.6,-.65,width,1.5,1.7,ink,M.Metal)
for k=0,4 do
b(side*(24+k*width/4),7.4,-.54,k%2==0 and 1.15 or .39,14,1.03,k%2==0 and color or gold,M.Metal)
end
b(side*24,7,-.9,2,14,2,color,M.Marble)
b(side*24,2.4,-1.34,2.5,4.7,2.4,ink,M.Metal)
b(side*24,11.67,-1.85,2.4,.28,2.3,gold,M.Metal)
b(side*18,1.5,-2.16,8,2.8,3.8,ink,M.Concrete)
b(side*18,3.38,-2.13,7.35,1.2,3.2,0x526847,M.Grass)
b(side*9.5,7.24,-.41,7.1,3.83,.23,ink,M.Metal)
lettering(G,b(side*9.5,7.24,-.6,6.6,3.39,.17,s.tint,M.Metal),side==-1 and s.name or "OPEN")
end
b(0,14.73,-3.96,51.25,.25,.58,gold,M.Metal)
for _,side in ipairs({-1,1})do
for i=0,3 do b(side*(20.2+i*1.14),12.78,-4.13,.37,2.4,.28,gold,M.Metal)end
b(side*4.25,5.51,-.69,.55,10.8,.74,ink,M.Metal)
b(side*4.25,5.58,-1.13,.18,9.78,.13,0xFFDC97,M.Neon)
b(side*22.87,8.5,-1.4,.73,3.8,.87,0xFFE2A4,M.Neon)
b(side*22.87,10.43,-1.4,1.04,.26,1.14,ink,M.Metal)
b(side*22.87,6.53,-1.4,1.04,.26,1.14,ink,M.Metal)
end
local blade=b(25.7,12,-4.58,1.05,6.9,7.2,s.tint,M.Metal)
for _,face in ipairs({Enum.NormalId.Left,Enum.NormalId.Right})do
G.sign(blade,s.name:sub(1,1),chalk,face,150)
end
if s.kind=="fuel"then
b(0,14.4,-4.9,48,.75,8.6,s.tint,M.Metal)
for side=-1,1,2 do
b(side*16,7,-8,1.2,14,1.2,ink,M.Metal)
b(side*16,3,-5.6,4,6,2,s.tint,M.Metal)
lettering(G,b(side*16,4,-6.7,3,1.3,.24,ink,M.Metal),"95   98")
b(side*16,13.9,-5.6,9,.23,1,0xFFF1C8,M.Neon)
end
end
end
local function interior(G,Peds,folder,s)
local m=G.group(folder,"Open_"..s.name)
local function b(x,y,z,w,h,d,c,mat,alpha)
return G.part(m,s.frame*C(x,y,z),V(w,h,d),c,mat or M.SmoothPlastic,nil,alpha)
end
local gem=s.kind=="gems"
local food=s.kind=="burger"or s.kind=="coffee"or s.kind=="bakery"
local cool=s.kind=="pharmacy"
local trim=gem and gold or food and 0x996543 or s.tint
local floor=gem and 0x736D68 or cool and 0xCBD9DA or 0xB9AA98
b(0,.15,17.5,47,.39,35,floor,food and M.WoodPlanks or M.Marble)
b(0,14.7,17,47,.5,35,gem and ink or chalk)
b(0,7.5,34.4,47,14,.62,s.tint,M.Concrete)
for i=-6,6 do b(i*3.45,7.5,33.95,.36,13,.44,trim,M.Wood)end
lettering(G,b(0,10,33.25,28,4,.86,ink),s.name,gold)
local goods=gem and{gold,0xBBD8F4,0xD9C6D9}or cool and{chalk,0x83BAB1,0x629FB5}or
food and{0xCA884C,0xF2CB8D,0x966040}or{0xCF5443,0xDDB747,0x91AC6C,0x5886A3}
for _,side in ipairs({-1,1})do
local px=side*31
if G.quality>=2 then
b(px,.51,-8.4,6.4,1.48,5.7,ink,M.Concrete)
G.tree(m,s.frame*C(px,1.2,-8.4),20+s.id%4,40+s.id+side,G.quality)
b(px,10.5,-1.55,11.8,.61,3.18,trim,M.Metal)
b(px,10.08,-2.16,10.72,.16,1.12,0xFFEDC4,M.Neon)
b(px,4.14,-1.21,11.57,1.4,2.31,ink,M.Marble)
for i=-2,2 do
local h=1.84+.47*((i+s.id)%3)
b(px+1.91*i,4.76+h/2,-1.12,1.64,h,1.46,goods[(s.id+i)%#goods+1],gem and M.Metal or M.SmoothPlastic)
end
b(px,7.44,-2.64,11.8,5.73,.19,0x7994A5,M.Glass,.82)
end
if food then
for i=1,5 do
G.part(m,s.frame*C(side*(5+i*3.23),10.02,-1.5)*A(-.28,0,0),V(3.2,.34,4.3),i%2==1 and chalk or s.tint,M.Fabric)
end
elseif cool then
b(side*17,7.31,-.61,4,1.26,.62,0xBEFFDE,M.Neon)
b(side*17,7.31,-.61,1.26,4,.65,0xBEFFDE,M.Neon)
end
local x=side*20
b(x,4.5,16,5.8,8.5,24,ink,M.Metal)
for tier=1,3 do
local y=.6+tier*2.15
b(x-side*2.8,y-1.42,16,2.4,.22,23,trim,M.Wood)
b(x-side*3.9,y-.94,16,.07,.07,21,0xFFE3B9,M.Neon)
local n=G.quality>=3 and 10 or 5
for j=1,n do
local z=5+(j-.5)*22/n
local tint=goods[(j+tier+s.id)%#goods+1]
b(x-side*3.33,y-.66,z,1.1,1.29,17/n,tint,gem and M.Metal or M.SmoothPlastic)
if G.quality>=3 then b(x-side*3.91,y-.64,z,.08,.28,14/n,chalk)end
end
end
if not food then
for j=1,3 do
b(x-side*4.04,4.44,8*j, .12,7.8,7.5,0x77B7CA,M.Glass,.77)
b(x-side*4.17,4.5,8*j-3.15,.22,2.43,.22,gold,M.Metal)
end
else
for j=1,2 do
local px,pz=side*12,6+9*j
b(px,1.68,pz,.62,3,.62,ink,M.Metal)
b(px,3.14,pz,5,.31,4,trim,M.Wood)
b(px,3.9,pz,.79,1.19,.79,chalk)
b(px,1.18,pz-3,3,1.82,2,s.tint,M.Fabric)
end
local menu=b(13*side,6,33,12,4,.25,ink)
lettering(G,menu,side==1 and "HOUSE SPECIAL   8"or "TODAY   /   06–22")
end
local light=b(side*10,14.19,16,1,.17,26,0xFFF2D4,M.Neon)
if G.quality>=2 or side==1 then
local l=Instance.new("PointLight")l.Range=31 l.Brightness=1.45
l.Color=G.color(cool and 0xEAF5FF or 0xFFE2BB)l.Parent=light
end
end
b(0,2.03,24,21,3.6,4,s.tint,gem and M.Glass or M.Wood)
b(0,3.96,24,21.5,.33,4.5,trim,M.Marble)
b(0,3.49,21.94,20.8,.13,.2,0xFFDEAB,M.Neon)
if gem then
for _,side in ipairs({-1,1})do
b(6*side,4.89,24,6,1.54,3,0xB2CCDC,M.Glass,.74)
for i=-1,1 do
G.part(m,s.frame*C(6*side+i*1.65,4.65,24)*A(.14,.66,.68),V(.7,.82,.71),goods[i+2],M.Metal)
end
end
end
b(0,.89,21.94,21,1,.29,ink,M.Metal)
b(0,3.93,24,21.55,.14,4.64,gold,M.Metal)
b(0,1.91,21.75,5.7,1.82,.22,ink)
lettering(G,b(0,1.92,21.57,5.3,1.59,.18,ink),s.name,gold)
for _,side in ipairs({-1,1})do
local x=side*9.25
b(x,4.2,31.7,6.2,6.83,1.67,ink,M.Metal)
for k=1,3 do
b(x,1.7*k,30.73,6.1,.21,1.8,gold,M.Metal)
for n=-1,1 do
b(x+n*1.63,1.7*k+.66,30.63,1.32,1.18,1.13,goods[(s.id+n+k)%#goods+1])
end
end
if G.quality>=3 then
for k=1,9 do b(side*(2.5+.84*k),2.39,21.91,.24,1.91,.25,trim,M.Wood)end
end
local lightX=side*6.82
b(lightX,12.7,21,.11,4,.11,ink,M.Metal)
b(lightX,10.75,21,2.31,.86,1.72,gold,M.Metal)
b(lightX,10.26,21,2,.16,1.37,0xFFEAC1,M.Neon)
if not gem then
local x0=side*7.1
b(x0,4.47,23.5,4,.61,2.51,ink,M.Metal)
for j=1,4 do
local x1=x0-2.36+j*.94
b(x1,5.25,23.5,.75,.98,1.1,goods[(j+s.id)%#goods+1])
b(x1,5.79,23.5,.79,.16,1.14,chalk)
end
end
end
b(-2.95,4.46,23.5,3.3,.63,2.3,ink,M.Metal)
b(-2.95,5.27,23.2,2.73,1.14,.36,ink)
local screen=lettering(G,b(-2.95,5.27,22.98,2.38,.83,.11,ink),"OPEN",0x95DEB4)
local notes={}
for i=1,4 do
local p=b(2.94,4.15+i*.14,23.5,1.35,.15,.86,0x7EA37C)
p.Transparency=1 notes[i]=p
end
local doors={}
for _,side in ipairs({-1,1})do
local pane=b(2*side,5.6,-.08,4,10.6,.24,0x51707C,M.Glass,.58)
local trimPart=b(side*.18,5.5,-.32,.19,10.76,.25,gold,M.Metal)
doors[#doors+1]={pane,trimPart,side}
end
local alarm=Instance.new("Sound")
alarm.SoundId="rbxasset://sounds/electronicpingshort.wav"alarm.Volume=.55
alarm.RollOffMaxDistance=68 alarm.PlaybackSpeed=1.34 alarm.Looped=true alarm.Parent=screen.Parent.Parent
local customers={}
local slide=0
local shop={model=m,quality=G.quality}
function shop.draw(point,dt,elapsed,waitTime,panic)
if elapsed>=0 and not alarm.IsPlaying then alarm:Play()elseif elapsed<0 then alarm:Stop()end
local t=workspace:GetServerTimeNow()
for i=1,(G.quality<3 and 1 or 2)do
local sign=i==1 and -1 or 1
local a=customers[i]
if not a and not panic then
local start=V(8*sign,.38,10+i*3)
local actor=Peds.actor(m,s.id+i,s.frame*C(start)*A(0,-sign*math.pi/2,0),"idle")
if actor then customers[i]={m=actor,start=start}end
elseif a and a.m.Parent and(a.since or panic)then
if not a.since then a.since=t Peds.pose(a.m,"run")end
local d=math.max(0,(t-a.since-(i-1)*.27)*17)
local pos=d<12 and a.start:Lerp(V(sign*1.25,.38,6),d/12)or V(sign*1.25,.38,18-d)
if d>=38 then a.m:Destroy()customers[i]=nil
else
local dir=d<12 and V(-sign,0,-1)or V(0,0,-1)
a.m:PivotTo(s.frame*CFrame.lookAt(pos,pos+dir)*C(0,a.m:GetAttribute("Lift"),0))
end
elseif a and not a.m.Parent then customers[i]=nil end
end
for i,p in ipairs(notes)do p.Transparency=elapsed>.4+i*1.1 and 0 or 1 end
local msg=waitTime>0 and string.format("%d:%02d",math.floor(waitTime/60),waitTime%60)or elapsed>=0 and "ALARM"or "OPEN"
if screen.Text~=msg then screen.Text=msg end
local open=panic or(Peds.door and Peds.door(s.id,os.clock()))or math.abs(point.Z)<11 and math.abs(point.X)<8
slide=math.clamp(slide+(open and 1 or -1)*dt*3,0,1)
for _,a in ipairs(doors)do
a[1].CFrame=s.frame*C(a[3]*(2+slide*4),5.6,-.08)
a[2].CFrame=s.frame*C(a[3]*(.18+slide*4),5.5,-.32)
end
end
return shop
end
function Venues.connect(G,R,player,folder,store,ui)
local Peds=require(store:WaitForChild("Peds"))
local user=game:GetService("UserInputService")
local remote
local gui=Instance.new("ScreenGui")
gui.Name="MidtownShops"gui.ResetOnSpawn=false gui.DisplayOrder=26 gui.Parent=player:WaitForChild("PlayerGui")
local function caption(class,y,w,h)
local b=Instance.new(class)
b.AnchorPoint=Vector2.new(.5,0)b.Size=UDim2.fromOffset(w,h)b.Position=UDim2.new(.5,0,0,y)
b.BackgroundColor3=G.color(0x162331)b.BackgroundTransparency=.11 b.BorderSizePixel=0
b.TextColor3=G.color(0xFFF4E4)b.Font=Enum.Font.GothamBold b.TextSize=14 b.Text=""
b.Visible=false b.Parent=gui
Instance.new("UICorner",b).CornerRadius=UDim.new(0,9)
return b
end
local info=caption("TextLabel",83,272,32)
local gauge=Instance.new("Frame")
gauge.AnchorPoint=Vector2.new(0,1)gauge.Position=UDim2.fromScale(0,1)
gauge.BorderSizePixel=0 gauge.BackgroundColor3=G.color(0xFFB05D)gauge.Parent=info
local loaded,registers={},nil
local notice,expiry="",0
local function show(text,seconds)notice=text expiry=os.clock()+seconds end
task.spawn(function()
remote=store:WaitForChild("ShopVisit")
remote.OnClientEvent:Connect(function(event,amount)
end)
registers=workspace:WaitForChild("MidtownRegisters")
for _,s in ipairs(R.stores)do
local counter=registers:WaitForChild("Till"..s.id)
counter:WaitForChild("Robbery").Enabled=false
end
end)
local elapsed,viewAt=0,0
return function(v,dt,driving)
local external=player:GetAttribute("OnFoot")==true
elapsed+=dt
if elapsed<.045 then return false end
dt=elapsed elapsed=0
local root=player.Character and player.Character:FindFirstChild("HumanoidRootPart")
local eye=external and root and root.Position or V(v.x,v.y,v.z)
local t=workspace:GetServerTimeNow()
if(external or(player:GetAttribute("Wanted")or 0)>0)and t>viewAt then
local view=store:FindFirstChild("PatrolView")
if view and workspace.CurrentCamera then view:FireServer(workspace.CurrentCamera.CFrame.LookVector)end
viewAt=t+.25
end
local gun=player.Character and player.Character:FindFirstChildWhichIsA("Tool")
local pistol=R.holdUp(gun,true)
local status,amount=nil,0
for i,s in ipairs(R.stores)do
local rel=s.frame:PointToObjectSpace(eye)
local shop=loaded[i]
local till=registers and registers:FindFirstChild("Till"..i)
local prompt=till and till:FindFirstChild("Robbery")
local open=rel.Magnitude<=120 and(driving or external)
if shop and(not open or(shop.quality~=G.quality))then shop.model:Destroy()loaded[i]=nil shop=nil end
if open and not shop then shop=interior(G,Peds,folder,s)loaded[i]=shop end
local started=till and till:GetAttribute("Started")or 0
local actor=till and till:GetAttribute("Robber")or 0
local delayTime=math.max(0,math.ceil((till and till:GetAttribute("NextOpen")or 0)-t))
local untilTime=till and till:GetAttribute("PanicUntil")or 0
if untilTime>t and rel.Magnitude<235 then Peds.panic(i,s.frame.Position,untilTime)end
local staffed=till and till:GetAttribute("Staff")==true
local allowed=pistol and staffed==true and open and(external)and delayTime==0 and(actor==0 or actor==player.UserId)
if prompt and prompt.Enabled~=allowed then prompt.Enabled=allowed end
if open then
local timer=started>0 and t-started or -1
shop.draw(rel,dt,timer,delayTime,untilTime>t)
if not external and math.abs(rel.X)<52 and rel.Z<=0 and rel.Z> -80 and math.abs(v.speed)<4 then
status=user.TouchEnabled and "Выйди из машины и войди в магазин"or "H   •   Выйти и пройти к кассе"
end
if external and rel.Magnitude<40 then
if delayTime>0 then status=string.format("Касса закрыта   •   %d:%02d",math.floor(delayTime/60),delayTime%60)
elseif not staffed then status="Касса без обслуживания"
elseif not pistol and rel.Z>5 then status="Нужно заряженное оружие"
elseif actor~=0 and actor~=player.UserId then status="Касса занята"end 
end
end
end
local bank=workspace:FindFirstChild("TideBank")
local rel=R.bank.frame:PointToObjectSpace(eye)
if bank and rel.Magnitude<108 and(external or driving)then
local untilTime=bank:GetAttribute("PanicUntil")or 0
if untilTime>t then Peds.panic(0,R.bank.frame.Position,untilTime)end
local left=math.ceil((bank:GetAttribute("NextOpen")or 0)-t)
if math.abs(rel.X)<36 and rel.Z>0 and rel.Z<81 and external then
if left>0 then status=string.format("TIDE   •   %02d:%02d",math.floor(left/60),left%60)
elseif(bank:GetAttribute("Stage")or 0)>0 then status=bank:GetAttribute("User")~=player.UserId and "Идёт ограбление"or nil
else status=R.holdUp(gun,true)and "TIDE   •   Панель справа от сейфа"or "TIDE   •   Достань заряженное оружие"end
end
end
if os.clock()<expiry and amount==0 then status=notice end
info.Visible=(driving or external)and status~=nil and not(external and G.arms and G.arms.goal.frame.Visible) 
info.Text=status or ""
local screen_=workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize info.Position=UDim2.new(.5,0,0,screen_ and(screen_.Y>screen_.X*1.15 and 178 or screen_.Y>600 and 112)or 83) 
gauge.Size=UDim2.new(amount,0,0,3)
return false
end
end
return Venues

end)() end
MODS.Midtown=function(game,script,require) return (function()

local NY={}
local V,C,A=Vector3.new,CFrame.new,CFrame.Angles
local pi,sin,cos,abs=math.pi,math.sin,math.cos,math.abs
local M=Enum.Material
local stone,steel,glow,grass=M.Concrete,M.Metal,M.Neon,M.Grass
local charcoal,brass,white,amber=0x202835,0xBB905C,0xF5EFE1,0xFFC17A
local kitNames={"Galerie","Bistro","Escape","Crown","Corner","Cistern","Scaffold","Kiosk","Basket","Foundry","Palisade","Prism"}
function NY.loadCityKit()
local replicated=game:GetService("ReplicatedStorage")
if replicated:FindFirstChild("MidtownKit")then return end
local source
for attempt=1,3 do
local ok,model=pcall(function()
return game:GetService("InsertService"):LoadAsset(74015482508865)
end)
if ok and model then source=model break end
if attempt<3 then task.wait(attempt*2)end
end
if not source then warn("Midtown: import unavailable, retaining tiled elevations")return end
local pieces,byName={},{}
for _,p in ipairs(source:GetDescendants())do
if p:IsA("MeshPart")then
table.insert(pieces,p)
for _,key in ipairs(kitNames)do
if string.find(p.Name,key,1,true)then byName[key]=p break end
end
end
end
table.sort(pieces,function(a,b)return a.CFrame.Position.X<b.CFrame.Position.X end)
local ordered=#pieces==#kitNames
for i=2,#pieces do
if pieces[i].CFrame.Position.X-pieces[i-1].CFrame.Position.X<1 then ordered=false end
end
local ok,paint=pcall(function()
return game:GetService("AssetService"):CreateSurfaceAppearanceAsync({
ColorMap=Content.fromUri("rbxassetid://131627701447453"),
RoughnessMap=Content.fromUri("rbxassetid://111702830634824")
})
end)
local shelf=Instance.new("Folder")
shelf.Name="MidtownKit"
local total=0
for i,key in ipairs(kitNames)do
local p=byName[key]or(ordered and pieces[i])
if p then
local part=p:Clone()
for _,item in ipairs(part:GetChildren())do
if not item:IsA("SurfaceAppearance")or(ok and paint)then item:Destroy()end
end
if ok and paint then paint:Clone().Parent=part end
part.Name="Astra_"..key
part.Anchored=true part.CanCollide=false part.CanQuery=false part.CanTouch=false
part.Color=Color3.new(1,1,1)
part.CFrame=part.CFrame.Rotation
part.Parent=shelf
total+=1
end
end
source:Destroy()
shelf:SetAttribute("Modules",total)
shelf:SetAttribute("Atlas",ok and paint~=nil)
shelf.Parent=replicated
if total~=#kitNames then warn("Midtown: incomplete kit",total)end
end
local parcels={
{-1982,763,1,142,104,90,1},
{-1982,1213,1,112,94,104,1},
{-1982,1357,1,112,94,160,1},
{-1982,1508,1,126,104,132,1},
{-1982,1622,1,84,94,104,1},
{-1982,1973,1,132,104,118,1},
{-1982,2111,1,132,116,104,1},
{-1982,2238,1,112,104,132,1},
{-1982,2356,1,106,104,90,1},
{-1982,2723,1,132,116,104,1},
{-1982,2864,1,132,116,90,1},
{-1982,2998,1,126,116,146,1},
{-1982,3141,1,112,76,118,1},
{-1982,3263,1,84,76,146,1},
{-1410,2713,-1,112,116,132,1},
{-1410,2846,-1,142,104,160,1},
{-1410,2997,-1,142,94,146,1},
{-1410,3155,-1,126,116,146,1},
{-1410,3265,-1,84,104,216,3},
{-1350,2728,1,142,104,202,2},
{-1350,2874,1,132,116,90,1},
{-1350,3038,1,132,94,132,1},
{-1350,3202,1,132,94,216,3},
{-668,1213,-1,112,104,230,2},
{-668,1359,-1,132,94,202,3},
{-668,1505,-1,142,104,118,1},
{-612,1213,1,112,94,202,2},
{-612,1367,1,132,94,216,2},
{-612,1502,1,126,104,146,1},
{-612,1624,1,106,94,132,1},
{-668,1978,-1,142,94,286,3},
{-668,2126,-1,142,104,160,3},
{-668,2262,-1,112,104,188,2},
{-668,2384,-1,84,94,160,2},
{-612,1973,1,132,116,230,2},
{-612,2126,1,126,104,104,1},
{-612,2250,1,112,104,104,1},
{-612,2364,1,106,104,104,1},
{-668,2713,-1,112,94,174,2},
{-668,2831,-1,112,116,202,3},
{-668,2963,-1,142,104,160,3},
{-668,3111,-1,106,94,216,2},
{-612,2713,1,112,104,146,1},
{-612,2857,1,112,104,132,3},
{-612,3016,1,142,94,230,2},
{198,678,1,112,94,146,1},
{198,814,1,112,104,174,2},
{198,950,1,112,76,146,1},
{142,1228,-1,142,104,174,3},
{142,1371,-1,132,104,188,2},
{142,1508,-1,132,104,258,3},
{198,1520,1,126,104,90,1},
{198,1655,1,126,76,160,1},
{142,1970,-1,126,116,146,2},
{142,2136,-1,142,94,160,3},
{142,2282,-1,132,104,188,2},
{198,1970,1,126,104,160,2},
{198,2128,1,142,104,230,2},
{198,2276,1,142,94,146,3},
{198,2416,1,126,94,104,1},
{142,2713,-1,112,116,174,2},
{142,2840,-1,132,94,146,2},
{142,2982,-1,142,116,160,2},
{142,3114,-1,112,116,230,3},
{198,2728,1,142,116,146,3},
{198,2871,1,126,104,202,3},
{198,3009,1,132,104,230,2},
{782,568,-1,132,76,132,3},
{782,732,-1,132,116,90,1},
{782,859,-1,112,116,160,2},
{838,688,1,112,94,202,3},
{838,813,1,126,94,146,1},
{838,974,1,132,76,216,2},
{782,1213,-1,112,94,188,3},
{782,1372,-1,142,116,230,2},
{782,1530,-1,126,116,132,1},
{838,1223,1,132,104,146,2},
{838,1545,1,142,104,174,2},
{838,1706,1,132,116,118,1},
{782,1963,-1,112,116,146,2},
{782,2107,-1,112,104,202,2},
{782,2234,-1,132,94,90,1},
{782,2377,-1,106,116,174,3},
{838,1978,1,142,116,146,1},
{838,2111,1,106,94,230,2},
{838,2409,1,142,94,132,2},
{782,2720,-1,126,94,160,2},
{782,2848,-1,112,104,132,1},
{782,2965,-1,112,116,244,3},
{782,3116,-1,126,76,244,2},
{782,3253,-1,84,76,160,3},
{838,2728,1,142,94,188,2},
{838,3117,1,112,94,244,3},
{1172,558,-1,112,76,202,3},
{1172,689,-1,132,76,146,1},
{1172,816,-1,112,94,286,3},
{1228,698,1,132,76,118,1},
{1228,859,1,126,116,160,1},
{1228,980,1,106,94,188,2},
{1172,1223,-1,132,116,146,3},
{1172,1540,-1,132,94,272,3},
{1228,1220,1,126,94,118,1},
{1228,1386,1,142,104,216,2},
{1228,1529,1,126,104,132,1},
{1228,1682,1,132,104,202,2},
{1172,1963,-1,112,104,202,2},
{1172,2088,-1,126,104,90,1},
{1172,2378,-1,84,94,90,1},
{1228,1973,1,132,104,230,2},
{1228,2119,1,142,94,146,2},
{1228,2267,1,142,104,132,3},
{1228,2406,1,126,76,272,3},
{1172,2728,-1,142,104,188,3},
{1172,2846,-1,84,116,174,2},
{1172,3123,-1,126,76,174,3},
{1172,3247,-1,112,76,244,2},
{1228,3083,1,112,94,272,3},
{1812,693,-1,142,116,146,1},
{1812,835,-1,132,116,216,3},
{1868,573,1,142,76,132,3},
{1868,709,1,112,104,160,2},
{1868,855,1,132,94,118,3},
{1812,1213,-1,112,116,160,1},
{1812,1340,-1,132,94,132,1},
{1812,1482,-1,142,116,272,3},
{1812,1619,-1,84,104,160,1},
{1868,1228,1,142,104,216,2},
{1868,1402,1,142,116,146,2},
{1868,1571,1,132,94,174,2},
{1812,1973,-1,132,94,174,2},
{1812,2100,-1,112,116,146,1},
{1812,2228,-1,132,104,90,1},
{1812,2359,-1,112,94,146,2},
{1868,1970,1,126,116,216,3},
{1868,2128,1,142,104,118,3},
{1868,2286,1,126,94,188,2},
{1812,2713,-1,112,76,174,2},
{1812,2857,-1,112,76,132,2},
{1812,3139,-1,84,104,230,2},
{1868,2723,1,132,94,230,2},
{1868,2858,1,126,76,202,2},
{1868,3008,1,126,104,132,2},
{1868,3166,1,126,76,244,3},
{-1037,1129,0,126,116,146,3},
{-887,1129,0,126,104,132,2},
{-427,1129,0,106,104,188,2},
{-122,1129,0,132,104,272,3},
{593,1129,0,106,94,216,3},
{1412,1129,0,84,94,160,1},
{-867,1879,0,106,116,146,1},
{-418,1879,0,84,94,244,3},
{-128,1879,0,112,116,202,3},
{582,1879,0,84,104,174,3},
{1422,1879,0,84,94,90,1},
{-1608,2629,0,84,94,118,1},
{-1158,2629,0,84,94,216,2},
{-864,2629,0,106,76,174,2},
{-417,2629,0,106,104,160,3},
{-136,2629,0,112,94,244,3},
{593,2629,0,106,104,146,3},
}
NY.patrolLots=parcels
function NY.roofs(Reg)
local start=Reg.places and Reg.places[1]and Reg.places[1].start or{x=-10500,z=460}
local list={}
for i,lot in ipairs(NY.patrolLots)do
local x,z,angle,w,d,h=table.unpack(lot)
if i~=Reg.bank.lot and not(Reg.byLot and Reg.byLot[i])and i~=144 and i~=145 and i~=146 and i~=147 and h<=220 then
local wx=Reg.origin+x
list[#list+1]={i=i,dist=math.min((wx-start.x)^2+(z-start.z)^2,(x-930)^2+(z-1120)^2,(x+320)^2+(z-2760)^2,(x-940)^2+(z-2700)^2),t=CFrame.new(wx,0,z)*CFrame.Angles(0,angle*math.pi/2,0),w=w,d=d,h=h}
end
end
table.sort(list,function(a,b)
if a.dist==b.dist then return a.i<b.i end
return a.dist<b.dist
end)
local picked={}
for i=1,math.min(28,#list)do picked[list[i].i]=true end
return list,picked
end
function NY.build(G,R,folder,progress)
local space=R.world()
G.capture=space
local X=R.origin
G.crossings={}
local seed=Random.new(572)
local cells,lights,signals,roads={},{},{},{}
local heads={} 
G.lampHeads=heads
local function head(p,h)heads[#heads+1]={p,p.CFrame.Position,nil,h}return p end
local function offRoad(pos,margin,skip)
local x,z=pos.X,pos.Z
for _,e in ipairs(R.cells[math.floor(x/160)*1000+math.floor(z/160)]or{})do
if e~=skip then
local u,v=x-e.a.x,z-e.a.z
local s=math.clamp(u*e.dx+v*e.dz,0,e.len)
if(u-s*e.dx)^2+(v-s*e.dz)^2<(e.curb+margin)^2 then return false end
end
end
return true
end
local function rand(a,b)return seed:NextNumber(a,b)end
local function P(m,t,w,h,d,c,mat,r)
return G.part(m,t,V(w,h,d),c,mat,nil,nil,r)
end
local function storeys(key,cf,w,h,d,paint,mat,refl)
local f=R.flatBy[key]
local foot=cf.Position.Y
if not f or f.y<foot+4 or f.y>foot+h-20 then return P(folder,cf*C(0,h/2,0),w,h,d,paint,mat,refl)end
local y0,y1=f.y-foot-1.1,f.y-foot+16.2
local low=P(folder,cf*C(0,y0/2,0),w,y0,d,paint,mat,refl)
local top=P(folder,cf*C(0,(y1+h)/2,0),w,h-y1,d,paint,mat,refl)
local side=(f.bw-f.wide)/2
local deep=f.bd-42.6
if deep>1 then P(folder,f.mid*C(0,(y1+y0)/2-f.y+foot,f.bd/2-deep/2),f.bw,y1-y0,deep,paint,mat,refl)end
if side>1 then for _,q in ipairs({-1,1})do
P(folder,f.mid*C(q*(f.bw-side)/2,(y1+y0)/2-f.y+foot,-f.bd/2+21.3),side,y1-y0,42.6,paint,mat,refl)
end end
return low,top
end
local function glazed(front,w,y0,y1,spacing,id,reach,band)
if not G.glaze then return end
local spans=band and{{y0,band[1]-1},{band[2]+1,y1}}or{{y0,y1}}
for _,s in ipairs(spans)do
local rows=math.floor((s[2]-s[1])/14)
if rows>0 then G.glaze(folder,front*C(0,s[1]+rows*7,0),w,rows*14,spacing,id,reach)end
end
end
local function openBand(key,foot)
local f=R.flatBy[key]
return f and{f.y-foot-1.1,f.y-foot+16.2}
end
local function panel(m,t,w,h,txt,bg,fg)
local p=P(m,t,w,h,.26,bg or 0x132A31,steel)
local label=G.sign(p,txt,fg or white,nil,math.floor(150*w/h))
label.Font=({Enum.Font.GothamBold,Enum.Font.Garamond,Enum.Font.SourceSansBold,Enum.Font.Code})[1+#txt%4]
return p
end
local function cell(cf,range,fn)
local pos=cf.Position
cells[#cells+1]={x=pos.X,z=pos.Z,range=range,build=fn}
end
local replicated=game:GetService("ReplicatedStorage")
local kit
local function fit(m,name,cf,w,h,d)
if not kit or(G.quality or 1)<3 then return end
local src=kit:FindFirstChild("Astra_"..name)
if not src then return end
local p=src:Clone()
local rot=src.CFrame.Rotation
local size=rot:VectorToObjectSpace(V(w,h,d))
p.Size=V(abs(size.X),abs(size.Y),abs(size.Z))
p.CFrame=cf*rot
p.CastShadow=name~="Prism"and name~="Foundry"and name~="Palisade"
p.Parent=m
return p
end
local function noise(x,z,k)local n=sin(x*12.9898+z*78.233+k*37.719)*43758.5453 return n-math.floor(n)end
local tints={Color3.fromRGB(255,255,255),Color3.fromRGB(255,238,214),Color3.fromRGB(214,228,255),
Color3.fromRGB(196,198,204),Color3.fromRGB(255,224,196),Color3.fromRGB(228,255,240)}
local function bit(parent,cf,size,color,mat,shape)
local b=Instance.new("Part")
b.Anchored=true b.CanCollide=false b.CanQuery=false b.CanTouch=false
b.TopSurface=Enum.SurfaceType.Smooth b.BottomSurface=Enum.SurfaceType.Smooth
if shape then b.Shape=shape end
b.Size=size b.CFrame=cf b.Color=color b.Material=mat or stone
b.CastShadow=(G.quality or 2)>=3
b.Parent=parent
return b
end
local function rooftop(p,r1,r2,r3)
local q=G.quality or 2
local s=p.Size
if q<2 or s.X<22 or s.Z<22 or s.Y<34 or s.Y>420 then return end
local parent=p
local top=p.CFrame*C((r2-.5)*s.X*.42,s.Y/2,(r3-.5)*s.Z*.42)
local kind=math.floor(noise(r1*97,r2*89,7)*10)
if kind>=6 then return end 
kind=({0,0,3,4,5,6})[kind+1]
local cyl=Enum.PartType.Cylinder
local up=A(0,0,pi/2)
if kind==0 then
local wood=Color3.fromRGB(104+math.floor(r2*44),72+math.floor(r3*26),52)
local iron=Color3.fromRGB(38,38,42)
local r=3.6+r3*1.6
for _,c in ipairs({{-1,-1},{1,-1},{-1,1},{1,1}})do bit(parent,top*C(c[1]*r*.62,4.2,c[2]*r*.62),V(.55,8.4,.55),iron,steel)end
bit(parent,top*C(0,8.6,0),V(r*2.1,.45,r*2.1),iron,steel)
local tank=6.5+r2*3
bit(parent,top*C(0,8.8+tank/2,0)*up,V(tank,r*2,r*2),wood,M.WoodPlanks,cyl)
if q>=3 then
for _,y in ipairs({.22,.55,.85})do bit(parent,top*C(0,8.8+tank*y,0)*up,V(.25,r*2+.18,r*2+.18),iron,steel,cyl)end
end
bit(parent,top*C(0,9.4+tank,0)*up,V(1.1,r*2+.3,r*2+.3),iron,steel,cyl)
bit(parent,top*C(0,10.4+tank,0)*up,V(1,r*1.35,r*1.35),iron,steel,cyl)
bit(parent,top*C(0,11.2+tank,0)*up,V(.8,r*.7,r*.7),iron,steel,cyl)
elseif kind==3 then
local box=bit(parent,top*C(0,4,0),V(s.X*.32,8,s.Z*.28),p.Color:Lerp(Color3.new(.6,.6,.6),.4),stone)
bit(parent,box.CFrame*C(0,1.5,-box.Size.Z/2-.05),V(box.Size.X*.8,2.2,.1),Color3.fromRGB(58,62,66),steel)
for i=-1,1 do bit(parent,top*C(i*5,1.6,s.Z*.22),V(3.6,3.2,3.6),Color3.fromRGB(176,178,180),steel)end
elseif kind==4 then
local w,d=s.X*(.4+r2*.2),s.Z*(.4+r3*.2)
bit(parent,top*C(0,6,0),V(w,12,d),p.Color,p.Material)
bit(parent,top*C(0,7,-d/2-.05),V(w*.9,4,.1),Color3.fromRGB(40,52,64),M.Glass)
bit(parent,top*C(0,12.4,0),V(w+1.2,.8,d+1.2),p.Color:Lerp(Color3.new(1,1,1),.25),stone)
elseif kind==5 and s.Y>110 then
bit(parent,top*C(0,2,0),V(6,4,6),Color3.fromRGB(90,92,96),steel)
bit(parent,top*C(0,4+16,0),V(.7,32,.7),Color3.fromRGB(70,72,76),steel)
bit(parent,top*C(0,36.5,0),V(1,1,1),Color3.fromRGB(255,40,30),M.Neon,Enum.PartType.Ball)
else
for i=1,3 do
local x,z=(noise(i,r1,5)-.5)*s.X*.5,(noise(i,r2,6)-.5)*s.Z*.5
bit(parent,top*C(x,.9,z),V(5,1.8,5),Color3.fromRGB(120,112,104),stone)
if q>=3 then bit(parent,top*C(x,4.2,z),V(4.2,4.2,4.2),Color3.fromRGB(64+math.floor(r3*30),96,58),grass,Enum.PartType.Ball)end
end
end
end
local function windows(p,faces,plain)
local pos=p.CFrame.Position
local r1,r2,r3,r4=noise(pos.X,pos.Z,1),noise(pos.X,pos.Z,2),noise(pos.X,pos.Z,3),noise(pos.X,pos.Z,4)
pcall(function()
local h,s,v=p.Color:ToHSV()
p.Color=Color3.fromHSV((h+(r1-.5)*.06)%1,math.clamp(s*(.75+r2*.5),0,1),math.clamp(v*(.82+r3*.34),0,1))
end)
local u=({92,104,118,132,150})[1+math.floor(r1*5)]
local vv=({98,112,126})[1+math.floor(r2*3)]
local tint=tints[1+math.floor(r3*#tints)]
for _,face in ipairs(faces)do
do
local tile=Instance.new("Texture")
tile.Texture="rbxassetid://78487523748071"
tile.Face=face
tile.StudsPerTileU=u tile.StudsPerTileV=vv
tile.OffsetStudsU=math.floor(r4*u)tile.OffsetStudsV=math.floor(r1*vv*.5)
tile.Color3=tint
tile.Transparency=.04+r2*.14
tile.Parent=p
end
end
if not plain and task and task.defer then task.defer(function()if p.Parent then pcall(rooftop,p,r1,r2,r3)end end)end
end
local N=Enum.NormalId
local returns={N.Right,N.Left,N.Back}
local skins={"Foundry","Palisade","Prism"}
local function dress(m,t,w,h,id,q,depth)
if q<3 or not kit then return false end
local store=noise(id,h,12)<.45 and "Bistro"or "Galerie"
local rich=fit(m,store,t*C(0,7.36,-depth-2.85),w*.56,14.4,6)
fit(m,"Crown",t*C(0,20,-depth-1.6),w,3.8,4.6)
if q==4 then
fit(m,"Corner",t*C(w*.47,10,-depth),5,20,5)
if id%3==1 and h>80 then fit(m,"Escape",t*C(-w*.26,49,-depth-4),26,48,7)end
end
return rich~=nil
end
local function detail(m,t,j)
if j%5==1 then fit(m,"Kiosk",t*C(5,5.55,0)*A(0,pi/2,0),11,11,8)
else fit(m,"Basket",t*C(0,1.83,-5),3.1,3.66,3.1)end
if j%3==1 then
local s=P(m,t*C(-9,.036,10),3.2,.06,4.5,0x3B3B40,steel)
if G.effects then
local steam=Instance.new("ParticleEmitter")
steam.Texture="rbxasset://textures/particles/smoke_main.dds"
steam.Rate=G.quality==4 and 4 or 2
steam.Lifetime=NumberRange.new(1.5,2.4)
steam.Speed=NumberRange.new(2.5,4.1)
steam.Acceleration=V(1.1,1.7,.34)
steam.Size=NumberSequence.new(1.65,7)
steam.RotSpeed=NumberRange.new(-16,21)
steam.Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,1),NumberSequenceKeypoint.new(.24,.79),NumberSequenceKeypoint.new(1,1)})
steam.LightInfluence=.55 steam.Parent=s
end
end
end
local pools=setmetatable({},{__mode="k"})
local function puddle(m,t)
local p=G.part(m,t*A(0,.14,0),V(3.9,.04,13.2),0x52667A,M.SmoothPlastic,Enum.PartType.Ball,.35,.37)
pools[p]=true
p.Transparency=(G.mode==6 or G.mode==8)and .35 or 1
end
local function updatePools(wet)
for p in pairs(pools)do
if p.Parent then p.Transparency=wet and .35 or 1 else pools[p]=nil end
end
end
local function grove(m,t,id,q)
if q>=3 and(G.quality or 1)>=3 and type(G.leafMesh)=="table"and G.leafMesh[7]then
for i=-1,1,2 do
local h=22+(id*9+i*7)%18
G.tree(m,t*C(i*29,0,-18-8*cos(id+i)),h,math.abs(5*id+i),q)
end
if q==4 and id%2==0 then G.tree(m,t*C(13,0,-9),10,math.abs(id),3)end
end
end
local SHAFT,HALO="rbxassetid://131751732554179","rbxassetid://112338912329081"
local function cone(item,show)
local c=item[3]
if c==nil then
local host=item[1]
if not host or not host:IsA("BasePart")then item[3]=false return end
local top=host.CFrame.Position
local drop=(item[4]or 20)-.15
if drop<5 then item[3]=false return end
local col=Color3.fromRGB(255,214,160)
local a0=Instance.new("Attachment")a0.Name="ConeTop"a0.Parent=host a0.WorldPosition=top-Vector3.new(0,.35,0)
local a1=Instance.new("Attachment")a1.Name="ConeFoot"a1.Parent=host a1.WorldPosition=Vector3.new(top.X,top.Y-drop+.2,top.Z)
local beam=Instance.new("Beam")
beam.Attachment0=a0 beam.Attachment1=a1 beam.Texture=SHAFT beam.TextureMode=Enum.TextureMode.Stretch
beam.FaceCamera=true beam.LightEmission=1 beam.LightInfluence=0 beam.Segments=1 beam.Brightness=1.6
beam.Width0=1.1 beam.Width1=math.clamp(drop*.62,7,17)beam.Color=ColorSequence.new(col)
beam.Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,.42),NumberSequenceKeypoint.new(.55,.74),NumberSequenceKeypoint.new(1,.93)})
beam.Enabled=false beam.Parent=host
local gui=Instance.new("BillboardGui")
gui.Size=UDim2.fromScale(7,7)gui.LightInfluence=0 gui.MaxDistance=300 gui.Adornee=host gui.Enabled=false
local img=Instance.new("ImageLabel")
img.BackgroundTransparency=1 img.Size=UDim2.fromScale(1,1)img.Image=HALO img.ImageColor3=col img.ImageTransparency=.18
img.Parent=gui gui.Parent=host
c={beam,gui}item[3]=c
end
if not c then return end
c[1].Enabled=show c[2].Enabled=show
end
local function lamp(p,r,b)
local l=Instance.new("PointLight")
l.Brightness=b l.Range=r l.Color=p.Color l.Enabled=false l.Parent=p
lights[#lights+1]={l,p.Position}
end
local function ground(x,z,w,d,y,c,mat)
return P(folder,C(X+x,y-3,z),w,6,d,c,mat)
end
local edge=R.bounds
for i=-1,1 do
for j=0,3 do
local z=edge.north+761.25+j*1522.5
ground(i*1960,z,1960,1522.5,-.4,0x64666A,stone)
if i~=0 then
ground(i*3800,z,1720,1522.5,-6,0x355766,M.SmoothPlastic).Reflectance=.24
ground(i*2890,z,100,1522.5,-.05,0x98958D,stone)
if i==1 then continue end
local rail=C(X+i*2936,0,z)
P(folder,rail*C(0,1.3,0),5,3.8,1523,0x656665,stone)
P(folder,rail*C(0,4.35,0),1.35,.47,1523,charcoal,steel)
for k=-7,7 do
local f=rail*C(-i*9,0,100*k)
P(folder,f*C(0,8,0),.55,16,.55,charcoal,steel)
head(P(folder,f*C(0,16,0),2.5,2.1,2.5,0xFFDEAA,glow),16)
P(folder,f*C(i*9,2,0),3,5.1,3,0x918D84,stone)
end
end
end
for _,z in ipairs({edge.north+4,edge.south-4})do
local f=C(X+i*1960,0,z)
P(folder,f*C(0,1.7,0),1960,4.4,6,0x787571,M.Cobblestone)
P(folder,f*C(0,4.35,0),1960,.48,1.4,charcoal,steel)
for k=-8,8 do P(folder,f*C(k*121,2,0),5,5,7,0xB6ACA1,stone)end
end
end
for _,side in ipairs({-1,1})do
for i=0,29 do
local f=C(X+side*(4360+130*sin(i*8)),0,-1460+202*i)
local h=90+(i*137+side*41)%327
local skyline=P(folder,f*C(0,h/2-9,0),164,h,161,0x647783,stone)
windows(skyline,{side==1 and N.Left or N.Right,N.Front,N.Back})
if i%3==0 then P(folder,f*C(0,h,0),100,70,102,0x758790,steel)end
end
for n=1,13 do
local f=C(X+side*(3030+n*116),-5.86,1500+1550*sin(n*14))
P(folder,f,1.5,.15,390+11*n,0x658692,M.SmoothPlastic,.3)
end
end
ground(0,-1447,1970,235,-.14,0x51673E,grass)
for i,b in ipairs(R.blocks)do
local w,d=b[3]-b[1],b[4]-b[2]
P(folder,C(X+(b[1]+b[3])/2,-.14,(b[2]+b[4])/2),w,.6,d,0xA39E94,M.Pavement).CastShadow=false
end
for _,k in ipairs(R.kerbs)do
local w,d=math.max(k[3]-k[1],1),math.max(k[4]-k[2],1)
P(folder,C(X+(k[1]+k[3])/2,.02,(k[2]+k[4])/2),w,.62,d,0xC6C0B4,stone).CastShadow=false
end
local launches={}
local function harbor()
local iron,wood,teal=0x30414B,0x9E7150,0x195761
local function beacon(m,f)
P(m,f*C(0,7.5,0),.48,15,.48,iron,steel)
P(m,f*C(0,1.3,0),1.06,2.6,1.06,iron,steel)
P(m,f*C(0,15,0),2.6,.4,2.6,iron,steel)
local bulb=head(P(m,f*C(0,13.89,0),1.56,1.91,1.56,0xFFDEAA,glow),13.89)
lamp(bulb,30,1.26)
end
local function seat(m,f,q)
for _,i in ipairs({1,-1})do
P(m,f*C(4*i,1,0),.43,2,2.43,iron,steel)
P(m,f*C(4*i,2.66,1.05)*A(.14,0,0),.32,2.8,.33,iron,steel)
end
for j=0,(q>=3 and 2 or 0)do
local s=q>=3 and .76 or 2.45
P(m,f*C(0,1.89,(j-1)*.84*(q>=3 and 1 or 0)),10.7,.32,s,wood,M.WoodPlanks)
P(m,f*C(0,(q>=3 and 2.38+j*.72 or 3.1),.85+.08*j)*A(.14,0,0),10.7,s*.82,.23,wood,M.WoodPlanks)
end
end
R.quay(function(kind,x,z,w,d)
local t=C(x,0,z)
if kind=="Deck"then
P(folder,t*C(0,-.55,0),w,1.12,d,0xAF8F72,M.WoodPlanks).Name="RiverPier"
return
end
local sea=kind=="SeaWall"
if d>w then t=t*A(0,pi/2,0)w,d=d,w end
P(folder,t*C(0,sea and -1.96 or -.65,0),w,sea and 5.84 or 2.5,d,sea and 0x8B8B81 or iron,sea and stone or steel)
space.add(t*C(0,1.94,0),V(w,4,d),steel)
for _,y in ipairs({1.59,2.55,3.8})do
local width=y>3 and .47 or .14
P(folder,t*C(0,y,0),w,width,width,y>3 and iron or 0x7B8787,steel,.14)
end
local count=math.ceil(w/17)
for j=0,count do P(folder,t*C((j/count-.5)*w,1.9,0),.46,4,.46,iron,steel)end
end)
for j=0,3 do
local t=C(X+2858,0,edge.north+761.25+j*1522.5)
P(folder,t*C(0,-.21,0),24,.39,1522.5,0x657876,M.Asphalt)
for _,side in ipairs({-1,1})do
P(folder,t*C(side*11.7,.001,0),.46,.035,1522.5,0xD4D4BE)
P(folder,t*C(51+side*7,-.02,0),1,.1,1522.5,0xC4BCA8,M.Cobblestone)
end
end
for j=0,45 do
local z=-1490+j*130
local t=C(X+2927,0,z)
local open=true
for _,row in ipairs(R.piers)do if abs(z-row[1])<36 then open=false end end
if R.beach and z>R.beach[2]-10 and z<R.beach[4]+10 then open=false end
if open then beacon(folder,t)end
cell(t,445,function(m,q)
for k=-2,2 do P(m,t*C(-69,.02,k*26),.34,.04,9,0xCCC494)end
if open and j%2==0 then
seat(m,t*C(-11,0,9)*A(0,-pi/2,0),q)
if q>1 then G.tree(m,t*C(-7,0,-12),21+j%11,162+j,q)end
end
if q>=3 then
for k=-3,3 do
P(m,t*C(-22,-.042,k*18.57),67,.024,.135,0x666B69,stone)
local f=t*C(9,0,k*18.57)
for s=-2,2 do
local clear=not(R.beach and f.Position.Z+s*3.1>R.beach[2]-1 and f.Position.Z+s*3.1<R.beach[4]+1)
for _,row in ipairs(R.piers)do
if abs(f.Position.Z+s*3.1-row[1])<row[3]*.5 then clear=false break end
end
if clear then P(m,f*C(0,2.31,s*3.1),.16,2.81,.16,iron,steel)end
end
end
end
end)
end
local function launch(m,cf,id,q,moored)
local old=G.capture G.capture=nil
local hull=G.group(m,"East River Launch")
local paint=({0x813D2F,0x1B485C,0xE2DFD1,0x286967,0x303C55})[id%5+1]
local function panel4(a,b,c,d,shade,mat)
G.quad(hull,cf*a,cf*b,cf*c,cf*d,shade,mat,nil,.09,.08)
end
local prev
for _,v in ipairs({{15,4.7,2.9},{-4,5.6,3},{-11,4.1,3.6},{-18,.12,4.4}})do
local z,w,y=table.unpack(v)
local cur={V(-w,y,z),V(-w*.74,-.56,z),V(w*.74,-.56,z),V(w,y,z)}
if prev then
for _,s in ipairs({1,3})do
panel4(prev[s],cur[s],cur[s+1],prev[s+1],paint,steel)
local k=s==1 and 1 or 4
G.line(hull,cf*prev[k],cf*cur[k],.37,white,steel)
end
panel4(prev[1],cur[1],cur[4],prev[4],0xD2BEA2,M.WoodPlanks)
else panel4(cur[1],cur[2],cur[3],cur[4],paint,steel)end
prev=cur
end
P(hull,cf*C(0,4,.6),8.6,2.35,12.6,white,steel)
P(hull,cf*C(0,6,0)*A(-.22,0,0),7.88,2.37,8.9,0x233F52,M.Glass,.18)
P(hull,cf*C(0,7.32,.82),9,.35,10.36,white,steel)
if q>=2 then
P(hull,cf*C(0,9,2),.2,4.47,.2,iron,steel)
P(hull,cf*C(0,9.3,2),3.7,.51,.77,white,steel)
for _,s in ipairs({-1,1})do
P(hull,cf*C(s*3.95,6,.71),.21,2.55,.47,white,steel)
P(hull,cf*C(s*4.38,7.5,1),.3,.28,.48,s==1 and 0x89E8A6 or 0xFF6350,glow)
P(hull,cf*C(2.23*s,1.41,15.6),2.34,3.2,2.59,iron,steel)
if not moored then
G.line(hull,cf*V(s*3,.16,14),cf*V(s*11,.12,42),1.8,0xBDDFEB,M.SmoothPlastic,.08,.53)
end
end
end
G.capture=old
local parts={}
for _,p in ipairs(hull:GetChildren())do table.insert(parts,{p,cf:ToObjectSpace(p.CFrame)})end
launches[hull]={base=cf,parts=parts,moored=moored,id=id}
end
for i,row in ipairs(R.piers)do
local z,length,w,name=table.unpack(row)
local start=C(X+2936,0,z)
for _,s in ipairs({-1,1})do
beacon(folder,start*C(4,0,s*(w/2-2)))
for k=1,5 do P(folder,start*C(k*length/5,-3,s*w*.5),2.6,8.2,2.6,0x594636,M.Wood)end
end
local board=start*C(3.55,9,-w/2+2)*A(0,pi/2,0)
panel(folder,board,19,3.38,"PIER  "..(i+8).."   /   "..name,teal)
cell(start*C(length*.5,0,0),862,function(m,q)
for _,s in ipairs({-1,1})do
seat(m,start*C(length-11,0,s*w*.23)*A(0,-pi/2,0),q)
if q>=2 then
beacon(m,start*C(length-4,0,s*(w*.5-2)))
for k=1,4 do P(m,start*C(length*.2*k,.045,s*(w*.5-3)),length*.16,.04,.74,brass,steel)end
end
end
if q>1 then
local canopy=start*C(length*.41,0,0)
for _,s in ipairs({-1,1})do
for _,k in ipairs({-1,1})do P(m,canopy*C(s*15,6,k*13),.71,12,.71,iron,steel)end
P(m,canopy*C(0,12,s*13),35,.9,1,iron,steel)
end
for k=-8,8 do P(m,canopy*C(2*k,12.8,0)*A(0,0,.26),1.06,.53,30,wood,M.Wood)end
end
launch(m,start*C(length*.6,-6,w/2+8),i,q,true)
if q>=2 then launch(m,start*C(length+104,-6,0)*A(0,i%2*pi,0),i+2,q,false)end
end)
end
end
harbor()
local nextWave=0
local function waves(x,z,q)
local now=os.clock()
if now<nextWave then return end
nextWave=now+(q>2 and .13 or .33)
for hull,b in pairs(launches)do
local pos=b.base.Position
if not hull.Parent then launches[hull]=nil
elseif(pos.X-x)^2+(pos.Z-z)^2<590^2 then
local phase=now*1.4+b.id
local a=now*.028+b.id*1.2
local xoff=b.moored and 0 or 57*math.cos(a)
local shift=b.moored and 0 or 424*math.sin(a)
local turn=b.moored and 0 or math.atan2(57*math.sin(a),424*math.cos(a))
local cf=b.base*C(xoff,.15*sin(phase),-shift)*A(.012*cos(phase),turn,.017*sin(phase))
for _,p in ipairs(b.parts)do p[1].CFrame=cf*p[2]end
end
end
end
for _,side in ipairs({-1,1})do
for i=0,21 do
local z=-1290+i*260
if side==1 and(i==17 or i==20)then z+=79 end
local f=C(X+side*2896,0,z)*A(0,-side*pi/2,0)
P(folder,f*C(0,.15,9),72,.57,19,0x94816B,M.WoodPlanks)
P(folder,f*C(0,1.15,10),49,2.3,9,0xBEB7A4,stone)
P(folder,f*C(0,2.35,10),46,.4,7,0x586F42,grass)
cell(f,570,function(m,q)
G.tree(m,f*C(10,2.42,10),27+i%8,i+201,q)
if q>1 then G.tree(m,f*C(-14,2.42,10),21+i%10,i+265,q)end
for _,j in ipairs({-1,1})do
local t=f*C(j*29,0,0)
P(m,t*C(0,1,1),10,1.93,2.6,0x62584C,M.WoodPlanks)
P(m,t*C(0,2.8,2),10,2,.4,0x78604A,M.Wood)
if q>=3 then
for k=0,5 do P(m,t*C(0,1.5,-37+2.6*k),.13,2.1,.13,charcoal,steel)end
end
end
end)
end
end
ground(-95,-611,2680,1144,-.14,0x58683B,grass)
local function oval(t,w,h,d,c,mat)
return G.part(folder,t,V(w,h,d),c,mat,Enum.PartType.Ball,nil,.08)
end
oval(C(X+772,.11,-490),748,1.1,538,0x476878,M.SmoothPlastic)
oval(C(X+538,.11,-627),592,1.1,573,0x476878,M.SmoothPlastic)
local arch=C(X+745,0,-304)*A(0,-.45,0)
for i=-9,9 do
local y=24-(i/9)^2*21
local f=arch*C(i*10,y,0)*A(0,0,-i*.052)
P(folder,f,10.6,6,24,0x807970,M.Cobblestone)
for _,side in ipairs({-1,1})do P(folder,f*C(0,4,side*11),10.5,4,2,0x968B77,M.Cobblestone)end
end
local function tree(t,h,id)
if h>=28 then
local width=math.max(1.2,h*.048)
space.add(t*C(0,5,0),V(width,10,width),M.Wood)
end
cell(t,825,function(m,q)
if h>=28 or id%4~=0 or(G.density or 2)>1 then
G.tree(m,t,h,id,q)
end
end)
end
local past
for i=0,64 do
local v=V(X-1380+i*40,.017,-158-46*sin(i*.27))
if past then G.line(folder,past,v,15,0xAE9C80,M.Sand,.17)end
past=v
if i%4==0 then
local f=C(v)*A(0,.28*cos(i*.27),0)*C(0,0,12)
cell(f,570,function(m,q)
for k=1,5 do P(m,f*C(0,1.52,k*.4),8,.23,.33,0x825741,M.Wood)end
for k=1,3 do P(m,f*C(0,1.8+k*.49,2.1),8,.37,.31,0x80563D,M.Wood)end
for _,d in ipairs({-3,3})do P(m,f*C(d,.82,1),.43,1.6,2,charcoal,steel)end
P(m,f*C(-6,6,0),.38,12,.38,charcoal,steel)
P(m,f*C(-6,12,0),1.45,2,1.45,0xEBD9A9,glow)
P(m,f*C(-6,13,0),2,.35,2,charcoal,steel)
if q>=2 then
for k=1,4 do P(m,f*C(k*3,1,-29)*A(.27,k,.19),6,4,8,0x797771,M.Slate)end
G.tree(m,f*C(2,0,8),8,i+3,G.leafMesh and q>=3 and 3 or 1)
end
end)
end
end
for i=1,151 do
local x,z=rand(-1390,1170),rand(-1090,-82)
if i<=41 then x=-1390+i*62 z=-rand(75,117)end
if z> -212 and(abs(x+1140)<16 or abs(x-570)<16)then x=x+32 end
if((x-660)/467)^2+((z+545)/385)^2>1 then
local t=C(X+x,0,z)
if i%4==0 and z< -210 and x> -1220 then oval(t,168,rand(7,14),148,0x536742,grass)end
tree(t,rand(31,81),i)
end
end
for i=-14,11 do
local t=C(X+i*95,0,-53)
if i%6~=0 then
P(folder,t*C(0,1.52,0),94.5,3.35,3.4,0x776F65,M.Cobblestone)
P(folder,t*C(0,3.24,0),95,.61,4.1,0x9B978E,stone)
P(folder,t*C(0,6.6,0),95,.36,.38,charcoal,steel)
cell(t,440,function(m,q)
grove(m,t,i,q)
for j=-11,11 do P(m,t*C(j*4,5,0),.24,3.57,.23,charcoal,steel)end
for _,d in ipairs({-44,44})do
P(m,t*C(d,4.36,0),3.7,8.94,3.66,0x928879,stone)
P(m,t*C(d,8.77,0),4.4,.74,4.1,0xACA594,stone)
end
end)
end
end
progress(.13)task.wait()
local shops={"HALDEN HOTEL","C A S S I A","FIFTH & CO.","ORIEL CINEMA","B E L L O","ACORN COFFEE","PARK EDITION","Nº  8","VETRA MOTORS","SOUTH HOUSE","THE MADRIGAL","CAMBER OFFICES","WREN PHARMACY","TARTINE","IVY DENTAL","VIA NORD","BRASS & INK","KOTO SUSHI","WEST GARAGE","LINDEN BOOKS","ARCHIVE NY","VESTA  GRILL","ÉCHELLE","PAPER HILL","B R I O","ROOK OPTICS","TERRACE","ASTER HOTEL","RIVER REED","BASILICO","ROSE & FINCH"}
local facades={0x846F62,0xACA294,0x546577,0x787777,0x9E7964,0x454954,0x9D9483}
local Venues=require(replicated.Apex.Venues)
local _,accessible=NY.roofs(R)
local function terrace(t,id,w,h,d,style,color)
if accessible[id]then return h,0 end
local k=math.floor(noise(id,h,68)*7)
if k==0 or h<98 or id>=144 and id<=147 then return h,0 end
local floors=math.floor(h/14)
local podium=h-14*math.min(floors-5,k==1 and 2 or k==2 and 3 or math.floor(floors*.48))
local flip=id%2==0 and 1 or -1
local function tower(x,z,bottom,top,width,depth,clad)
local cf=t*C(x,bottom,z)
local skin=clad==1 and M.Brick or clad==3 and M.SmoothPlastic or stone
local paint=clad==style and color or clad==3 and 0x516878 or 0xAB9D89
local body=P(folder,cf*C(0,(top-bottom)*.5,0),width,top-bottom,depth,paint,skin,clad==3 and .19 or .02)
body.Name="Setback"
windows(body,{N.Front,N.Back,N.Left,N.Right},true)
P(folder,cf*C(0,top-bottom,0),width+1.86,clad==2 and 2.92 or 1.24,depth+1.86,clad==3 and charcoal or 0xBEAF99,steel)
if G.glaze and top-bottom>=28 then G.glaze(folder,cf*C(0,(top-bottom)*.5,-depth/2-.15),width,top-bottom,14,id,1220)end
end
if k==1 then
tower(0,d*.54,podium,h,w*.85,d*.76,style)
elseif k==2 then
tower(w*.14*flip,d*.52,podium,h,w*.64,d*.88,style)
tower(-w*.32*flip,d*.58,podium,h-19,w*.24,d*.69,style)
elseif k==3 then
tower(0,d*.54,podium,h-9,w*.81,d*.74,style)
tower(0,d*.56,h-9,h+25,w*.58,d*.52,2)
P(folder,t*C(0,h+27,d*.56),w*.48,5,d*.45,brass,steel)
elseif k==4 then
tower(0,d*.57,podium,h,w*.9,d*.67,style)
tower(w*.19*flip,d*.52,h,h+42,w*.39,d*.5,3)
elseif k==5 then
tower(w*.16*flip,d*.52,podium,h+14,w*.57,d*.83,style)
else
tower(0,d*.5,podium,h+28,w*.65,d*.74,3)
for _,side in ipairs({-1,1})do
P(folder,t*C(side*w*.309,(podium+h+34)*.5,d*.13),1.9,h+34-podium,3.8,0xCCD4D3,steel)
end
end
return podium,k
end
local function sidewalk(t,w,h,id,style,brand)
local accent=({0x5C2D3D,0x1C4E4C,0x272D36,0x903B27,0x344256,0x5B4339})[1+(id*3+style)%6]
local mode=(id*7+style)%5
cell(t,396,function(m,q)
if q==1 then return end
local old=G.capture G.capture=nil
local side=id%2==1 and -1 or 1
local pillar=style==3 and 0x52636D or style==1 and 0x633830 or 0xC6B191
if mode==0 then
local f=t*C(0,13.07,-4.6)
P(m,f,w*.52,2.52,8.6,accent,steel)
for _,j in ipairs({-1,1})do P(m,f*C(0,1.34*j,0),w*.53,.23,9,brass,steel)end
panel(m,f*C(0,0,-4.45),w*.5,2.48,brand,accent,white)
if q>2 then for k=-4,4 do P(m,f*C(k*w*.051,-1.42,-3.9),.64,.32,.64,0xFFE2B1,glow)end end
elseif mode==1 or mode==4 then
for _,j in ipairs({-1,1})do
local f=t*C(j*w*.281,13,-3.4)
P(m,f*A(-.36,0,0),w*.32,.3,7,accent,M.Fabric)
P(m,f*C(0,-1.68,-3.2),w*.32,1.1,.37,accent,M.Fabric)
if mode==1 and q>=3 then
for k=-3,3 do P(m,f*A(-.36,0,0)*C(k*w*.044,.17,0),w*.016,.08,7,0xF5E7C4,M.Fabric)end
end
end
elseif mode==2 then
local f=t*C(0,13.6,-4.9)
P(m,f,w*.34,.57,9.2,0x709299,M.Glass,.28)
for _,s in ipairs({-1,1})do
G.line(m,f*V(s*w*.14,0,-4),f*V(s*w*.14,6,6),.26,brass,steel)
P(m,f*C(s*w*.165,.7,0),.3,.5,9.2,brass,steel)
end
end
local bay=t*C(side*w*.374,0,-1.75)
if q>=3 then
P(m,bay*C(0,1.06,0),w*.156,2,.97,accent,steel)
for j=-1,1 do
local y=2.2+math.abs(sin(id+j))*2.7
P(m,bay*C(j*w*.048,2+y*.5,0),w*.03,y,1,mode<2 and 0xC9AB84 or pillar,steel)
P(m,bay*C(j*w*.048,2+y+.53,0)*A(0,.35*j,.16*j),1.56,1.05,1.17,j==0 and brass or white,steel,.14)
end
G.part(m,bay*C(0,6,-.87),V(w*.16,11.58,.15),0x6E98A5,M.Glass,nil,.77,.13)
P(m,bay*C(0,11.4,0),w*.148,.2,.3,0xFFDEA7,glow)
end
if mode==3 or mode==4 then
local blade=t*C(-side*w*.394,23.5,-6.4)
local text=string.match(brand,"^%S+")or brand
if#text<3 then text=brand end
P(m,blade*C(0,2.82,1.2),.44,.47,10,brass,steel)
local sign=panel(m,blade*A(0,pi/2,0),10.53,5.43,text,accent,white)
G.sign(sign,text,white,N.Back,384)
end
if style==1 and h>57 then
local align=t*C(w*.24,0,-3.4)
if not fit(m,"Escape",align*C(0,43,0),25,45,6)then
for j=0,2 do
local f=align*C(0,22+j*14,0)
P(m,f,23,.4,5.2,charcoal,steel)
P(m,f*C(0,3,-2.5),23,.22,.21,charcoal,steel)
for k=-2,2 do P(m,f*C(k*5.64,1.5,-2.5),.2,3,.2,charcoal,steel)end
if j<2 then
local s=j==0 and 1 or -1
for _,a in ipairs({.4,2.32})do G.line(m,f*V(-s*8,0,a),f*V(s*8,14,a),.45,charcoal,steel)end
for k=-4,4 do P(m,f*C(k*1.6*s,7+k*1.4,1.38),1.09,.24,2.2,charcoal,steel)end
end
end
end
elseif style==2 then
for _,s in ipairs({-1,1})do
P(m,t*C(s*w*.453,h*.5+9,-2.58),3.7,h-14,4,pillar,stone)
P(m,t*C(s*w*.453,20,-2.58),5,1.57,5,0xD6C8AE,stone)
end
elseif q>2 then
for j=-2,2 do P(m,t*C(j*w*.19,h*.5+12,-3.27),.7,h-18,2,0x93ADB2,steel,.19)end
end
G.capture=old
end)
end
local function avenues()
local hosts={}
for _,b in ipairs(cells)do
if(b.range==690 or b.range==870 or b.range==980 or b.range==727)
and b.x>X-2350 and b.x<X+2200 and b.z>50 and b.z<3700 then
hosts[#hosts+1]=b
end
end
for id,row in ipairs(parcels)do
local x,z,angle,w,d,h,style=table.unpack(row)
local t=C(X+x,0,z)*A(0,angle*pi/2,0)
local palettes={{0x955E4E,0x8A4B3C,0xA0695A,0x7A4A3E,0xB27A62,0x6E3F36},{0xC0B19D,0xD1C6B4,0xAFA28E,0xC9B79A,0xB8B0A4,0xDCCFB8},{0x607786,0x50677A,0x6F8492,0x4A5866,0x7C8C96,0x5C6E70}}
local pal=palettes[style]
local pick=1+math.floor(noise(x,z,9)*#pal)
if pick==(NY.lastPick or 0)then pick=pick%#pal+1 end
NY.lastPick=pick
local shell=pal[pick]
local color=noise(x,z,10)<.22 and facades[1+math.floor(noise(x,z,11)*#facades)]or shell
local shape
h,shape=terrace(t,id,w,h,d,style,color)
local site=R.byLot[id]
local bank=id==R.bank.lot
local start=bank and 18 or site and 15 or 0
local clad=style==1 and M.Brick or style==2 and stone or M.Glass
local home=R.flatBy["lot"..id]
local core,upper
if home then core,upper=storeys("lot"..id,t*C(0,0,d/2),w,h,d,color,clad,style==3 and .12 or .02)
else core=P(folder,t*C(0,(h+start)/2,d/2),w,h-start,d,color,clad,style==3 and .12 or .02)end
core.Name="Avenue_"..id
windows(core,{N.Front,N.Back,N.Left,N.Right},shape~=0 or upper~=nil)
if upper then windows(upper,{N.Front,N.Back,N.Left,N.Right})end
if bank then
assert((t.Position-R.bank.frame.Position).Magnitude<.1,"TIDE BANK lot moved")
space.add(t*C(0,4,.5),V(w,8,1),stone)
elseif site then
assert((site.frame.Position-t.Position).Magnitude<.1,"Shop parcel moved")
Venues.front(G,folder,site,w,d,color)
else
local arcade=P(folder,t*C(0,8,-.47),w-.3,16,1.12,style==1 and 0x705349 or 0x384B58,M.Glass,.11)
local panes=Instance.new("Texture")
panes.Face=N.Front panes.Texture="rbxassetid://78487523748071"
panes.StudsPerTileU=w*1.14 panes.StudsPerTileV=128
panes.Parent=arcade
end
P(folder,t*C(0,h,d*.5),w+1.54,2,d+1.7,style==3 and 0x363E48 or 0xAE9F8E,steel)
local fasciaColors={0x442A26,0x283532,0x172636,0x2E2A3A,0x3A2F22,0x1E3A34,0x4A1F24,0x222428}
local fascia=P(folder,t*C(0,16.9,-1.7),w,4.7,4,fasciaColors[1+math.floor(noise(x,z,14)*#fasciaColors)],steel)
local doorName=({[144]="NYD LOFTS",[145]="LIBERTY ARMS",[146]="NYD STUDIO",[147]="SKYLINE PENTHOUSE"})[id]
local label=G.sign(fascia,doorName or bank and "T I D E   /   M I D T O W N"or site and site.name or shops[(id*7+style)%#shops+1],style==3 and white or amber,nil,math.floor(w*28))
label.Font=style==2 and Enum.Font.Garamond or Enum.Font.GothamBold
label.Size=UDim2.fromScale(.58,.78)label.Position=UDim2.fromScale(.21,.11)
label.Parent.CanvasSize=Vector2.new(900,48)
label.Parent.MaxDistance=420
if doorName then
cell(t,445,function(m,q)
if q<2 then return end
if not home then fit(m,skins[style],t*C(0,10+h*.5,-1.7),w,h-20,3.3)end
for _,side in ipairs({-1,1})do
if id==145 and side==1 then continue end
local bay=t*C(side*w*.311,0,-1.73)
if not fit(m,"Galerie",bay*C(0,7.36,0),w*.318,14.4,4)then
P(m,bay*C(0,7,0),w*.313,13.4,1,0x354858,M.Glass,.16)
for b=-1,1 do P(m,bay*C(b*w*.133,7,-.66),.41,13.5,.51,brass,steel)end
end
end
end)
elseif not bank and not site then sidewalk(t,w,h,id,style,label.Text)end
if not accessible[id]and shape==0 and id%3==0 then P(folder,t*C(w*.09,h+6,d*.48),w*.69,13,d*.61,color,steel)end
if G.glaze then
glazed(t*C(0,0,-.08),w-.5,20,h,15,id+11,2200,home and openBand("lot"..id,0))
for _,side in ipairs({-1,1})do
local corner=t*C(side*w/2,10+h*.5,d/2)*A(0,-side*pi/2,0)
local road,gap=R.near(corner.Position.X,corner.Position.Z)
if road and gap<109 and math.abs(corner.LookVector.X*road.dx+corner.LookVector.Z*road.dz)<.1 then
G.glaze(folder,corner*C(0,0,-.08),d-.3,h-20,15,id+side,1450)
end
end
end
local best,dist
for _,b in ipairs(hosts)do
local score=(b.x-X-x)^2+(b.z-z)^2+11000*(b.lots and#b.lots or 0)^2
if not dist or score<dist then best=b dist=score end
end
local lot={t=t,w=w,h=h,d=d,id=id,style=style,shape=shape}
if best and not site and not bank and(id<144 or id>147)then
best.lots=best.lots or{}
table.insert(best.lots,lot)
end
end
for _,s in ipairs({{-1008,2206},{-270,2090},{520,1565}})do
local p=C(X+s[1],0,s[2])
p=p*C(0,.2,0)
P(folder,p*C(0,-.34,0),166,.76,134,0x4A4D50,M.Asphalt,.06)
for _,side in ipairs({-1,1})do
for j=-5,5 do P(folder,p*C(14*j,.081,side*46),.28,.034,29,0xD4C9AD)end
P(folder,p*C(76*side,5,side*57),.47,10,.47,charcoal,steel)
panel(folder,p*C(76*side,10,side*57)*A(0,side*pi/2,0),6,6,"P",0x184971)
end
end
end
local function infill(m,b,q)
local count=#m:GetChildren()
local reserve=b.range==690 and 0 or 4
local remaining=math.floor((count-reserve)*.5)-reserve
local function place(...)
if remaining>0 and fit(m,...)then remaining-=1 end
end
if not kit or q<3 then return end
local lots=b.lots
if q>=3 and kit and b.range==690 and remaining>=1+#lots*2 then
local l=lots[1]
place("Basket",l.t*C(-l.w*.26,1.95,-8.2),2.4,3.2,2.4)
if type(G.leafMesh)=="table"and G.leafMesh[1+l.id%6]and remaining>=3+#lots*2 then
G.tree(m,l.t*C(l.w*.3,.16,-7.6),17+l.id%5,l.id,q)
remaining-=3
end
end
for stage=1,(q==4 and 10 or 6)do
for _,l in ipairs(b.lots)do
if remaining<=0 then return end
local t,w,h,d,id,k=l.t,l.w,l.h,l.d,l.id,l.style
if stage==1 then
place(k==1 and "Bistro"or "Galerie",t*C(0,7.44,-1.5),w*.63,14.18,2.9)
elseif stage==2 then
place(skins[k],t*C(0,10+h*.5,-1.7),w,h-20,3.3)
elseif stage==3 then
if id%9==4 then place("Scaffold",t*C(0,10,-4.6),w*.96,20,8)
else place("Crown",t*C(0,20,-1.2),w+1,3.5,3.4)end
elseif stage==4 or stage==5 then
local side=stage==4 and -1 or 1
place("Galerie",t*C(side*w*.404,7.45,-3.3),w*.178,14.17,4.63)
elseif stage==6 then
if k==1 then place("Crown",t*C(0,h-2,-1),w+2,4,5)
else place("Corner",t*C(-w*.472,10,-1),6,20,5)end
elseif stage==7 then
if not accessible[id]and l.shape==0 and id%3==1 then place("Cistern",t*C(w*.18,h+16,d*.46),21,32,21)
elseif k~=1 then place("Crown",t*C(0,h-2,-1),w+2,4,5)end
elseif stage==8 or stage==9 then
local side=stage==8 and -1 or 1
place(skins[k],t*C(side*(w*.5+.9),10+h*.5,d*.5)*A(0,-side*pi/2,0),d,h-20,1.7)
else
place("Corner",t*C(w*.47,10,-1),5,20,5)
end
end
end
end
local elevation
local function frontage(t,w,h,id)
elevation(t*C(0,0,w*.92)*A(0,pi,0),w,h,id+4)
local c=facades[id%#facades+1]
local panes=({0x374555,0x2F4257,0x414653,0x586471})[id%4+1]
windows(P(folder,t*C(0,h/2,w*.46),w,h,w*.92,c,id%4==1 and M.Brick or stone),returns)
P(folder,t*C(0,h*.54,-.26),w*.918,h*.83,1.2,panes,M.Glass,.13)
if G.glaze then G.glaze(folder,t*C(0,h*.54,-.9),w*.918,math.floor(h*.83/14)*14,w*.111,id)end
P(folder,t*C(0,h+.84,w*.43),w+2,2.1,w*.89,0xADA399,stone)
if id%3~=2 then P(folder,t*C(-9,h+9,w*.51),w*.44,18,w*.53,c,stone)end
for j=-2,2 do P(folder,t*C(j*w*.222,h*.54,-1.03),id%2==0 and 1.73 or 4,h*.84,1.67,c,steel)end
local floors=math.floor((h-24)/14)
for k=1,floors,2 do
P(folder,t*C(0,22+k*14,-1.24),w,2.8,2.71,c,stone)
if(k+id)%3~=0 then
P(folder,t*C(((k*7+id)%4-1.5)*w*.222,14.4+k*14,-1),w*.18,8,.35,(k+id)%4==1 and 0xC79968 or 0x8B8072,M.SmoothPlastic)
end
end
cell(t,727,function(m,q)
if q>=3 and kit then
for _,j in ipairs({-1,1})do
fit(m,noise(id,j,13)<.45 and "Bistro"or "Galerie",t*C(j*w*.292,7.1,-6.42),w*.373,13.8,5.1)
end
fit(m,"Crown",t*C(0,h,-1.62),w+1,4,5)
if q==4 and id%3==2 then fit(m,"Cistern",t*C(0,h+17,w*.57),21,32,21)end
end
P(m,t*C(0,10,-1.95),w*.972,18,1.92,0x725947,M.Glass,.15)
for i=-3,3 do
local f=t*C(i*w*.142,9,-3.18)
P(m,f,w*.118,14,.32,i%3==0 and 0x976D4B or 0xB88756,M.SmoothPlastic)
P(m,f*C(0,0,-.24),w*.12,14,.16,0x455462,M.Glass,.20).Transparency=.58
P(m,f*C(0,-5,-.4),w*.101,1.3,1.4,0x584837,steel)
P(m,f*C(0,5.9,-.51),w*.109,.27,.64,0xFFD4A0,glow)
end
for _,side in ipairs({-1,1})do
P(m,t*C(side*w*.502,h*.43,w*.46),.51,h*.76,w*.84,panes,M.Glass,.11)
for k=1,7 do P(m,t*C(side*w*.505,h*.1*k,w*.46),.87,2.94,w*.87,c,stone)end
P(m,t*C(side*w*.47,12,-3),4.3,25,5.4,c,stone)
end
P(m,t*C(0,19,-4),w*.98,.82,8.4,brass,steel)
P(m,t*C(0,17.1,-7.67),w*.97,.31,.36,amber,glow)
panel(m,t*C(0,22,-2.62),w*.65,5.75,shops[id%#shops+1],charcoal,0xFFE2AD)
for j=-3,3 do
local x=w*j*.142
P(m,t*C(x,9,-3),.67,17,1.2,brass,steel)
if j~=0 then P(m,t*C(x+2,10,-3),.29,12,.31,id%2==0 and amber or white,glow)end
end
for k=1,math.min(11,floors)do
if k%2==0 then P(m,t*C(0,22+14*k,-1.31),w*.98,1.7,2.61,c,steel)end
for j=-1,1 do
local x=(((id*k+7*j)%12)-5.5)*w*.071
P(m,t*C(x,14.8+k*14,-1.19),w*.057,8.3,.52,(k*j+id)%3==0 and 0xF6CE9F or 0x756955,M.SmoothPlastic)
end
end
if q>=2 then
for floor=1,3 do
local f=t*C(0,22+floor*14,-2.62)
P(m,f,w+1,.78,3,c,stone)
if id%4==1 or id%4==2 then
local b=f*C(-w*.24,0,-2.4)
P(m,b,32,.46,6,charcoal,steel)
P(m,b*C(0,3,-2.8),32,.23,.24,charcoal,steel)
for j=-4,4 do P(m,b*C(j*4,1.5,-2.8),.15,3,.14,charcoal,steel)end
if id%4==1 then
for j=1,10 do P(m,b*C(9-j*1.6,j*1.4,-1.7),1.6,.24,2.3,charcoal,steel)end
end
else
for j=-3,3 do P(m,f*C(j*w*.14,-6,0),1.4,12,2.8,c,stone)end
end
end
end
if q>=3 then
local finish=id%3==0 and brass or id%3==1 and 0x254338 or 0xD5C9B4
for _,d in ipairs({-1,1})do
local jamb=t*C(d*8,0,-5.22)
P(m,jamb*C(0,7.5,0),1.2,15,2.4,finish,steel,.14)
P(m,jamb*C(0,1.3,0),2.6,2.6,3.8,c,stone)
P(m,jamb*C(0,14.4,0),2.4,1.23,3.3,finish,steel)
P(m,t*C(d*3.48,6.1,-4.55),6.69,11.8,.51,0x243343,steel,.27)
P(m,t*C(d*.77,5.6,-4.94),.22,4,.45,brass,steel)
local banner=t*C(d*w*.43,0,-5.9)
if id%4~=1 then
P(m,banner*C(0,34,0),.42,.51,9.2,finish,steel)
local swatch=({0x732F32,0xB07941,0x215455,0x354A65})[1+id%4]
local flag=banner*C(0,25,-2)*A(0,d*.12,0)
P(m,flag,.28,17,5.1,swatch,M.Fabric)
P(m,flag*C(0,-7.71,0),.31,.45,5.18,brass,steel)
for k=1,3 do
P(m,flag*C(0,3.95-k*1.12,0),.33,.79,3-k*.41,0xE4D9BD,M.Fabric)
end
end
end
P(m,t*C(0,12.5,-5),15,.64,1.66,finish,steel)
end
if q==4 then
for j=-3,3 do
if j~=0 then
local bay=t*C(j*w*.142,0,-4.06)
P(m,bay*C(0,2.3,0),9,3.72,1.65,0xC5B197,stone)
local mode=(id+j)%3
if mode==0 then
for k=-2,2 do
P(m,bay*C(k*1.49,5.4,0),1.31,2.3+.49*sin(j+k),1,facades[(k+j)%7+1],M.Fabric)
end
elseif mode==1 then
for k=-1,1 do
P(m,bay*C(k*3.12,5.64,0),2.91,2.83,1.1,k==0 and 0x914932 or 0xDBC490,M.Wood)
P(m,bay*C(k*3.12,7.92,0),2.25,1.68,1,0x364856,M.Fabric)
end
else
for k=-1,1 do
local y=10.4-abs(k)*1.47
P(m,bay*C(k*2.9,(y+15)/2,0),.09,15-y,.09,charcoal,steel)
G.part(m,bay*C(k*2.9,y,0),V(1.6,1.72,1.6),0xF5C787,glow,Enum.PartType.Ball)
end
end
end
end
end
if id%3==0 then
local roof=t*C(0,15,-9)
P(m,roof,w*.49,1.82,14,0x263531,steel)
P(m,roof*C(0,-.55,-7.11),w*.49,.22,.21,amber,glow)
for _,d in ipairs({1,-1})do
P(m,roof*C(d*w*.21,-7.6,-5),.67,15,.71,brass,steel)
P(m,roof*C(d*w*.23,-13,-4.9),4,3.8,4,0x706B63,stone)
G.tree(m,roof*C(d*w*.23,-11.55,-4.9),6,id+d,math.min(3,q))
end
elseif id%3==1 then
for i=-2,2 do
local x=i*w*.19
local tilt=t*C(x,13,-6.14)*A(-.48,0,0)
local tint=id%2==1 and 0x191B23 or 0x252631
P(m,tilt,.175*w,.47,8,tint)
P(m,tilt*C(0,-.76,-3.93),.175*w,1.5,.25,tint)
P(m,tilt*C(0,-1.34,-4.08),.175*w,.16,.12,white)
end
else
for j=-2,2 do
local x=j*w*.194
P(m,t*C(x,10,-3.4),.178*w,12,.76,id%2==0 and 0x6B5546 or 0x515968,steel,.14)
P(m,t*C(x,4.7,-3.9),.164*w,.32,.27,amber,glow)
end
panel(m,t*C(w*.38,24,-8)*A(0,-pi/2,0),10,23,shops[id%#shops+1],0x18263A,amber)
end
if id%4==1 and q>1 then
for j=1,5 do
local f=t*C(w*.28,24+14*j,-4.75)
P(m,f,19,.74,7.8,charcoal,steel)
for k=1,3 do P(m,f*C(0,k*1.25,-3.9),19,.22,.21,charcoal,steel)end
G.line(m,f*V(-8,0,-1),f*V(8,14,-1),.85,charcoal,steel)
G.line(m,f*V(-8,4,-1),f*V(8,18,-1),.29,charcoal,steel)
end
end
end)
end
elevation=function(t,w,h,id,band)
cell(t,870,function(m,q)
local detailed=abs(t.Position.X-X)<2070 and t.Position.Z<3550 and t.Position.Z>0 and dress(m,t,w,h,id,q,3.54)
local stoneTint=facades[id%#facades+1]
local unit=math.floor(w/18)
local spacing=w/unit
local function trim(x,y,z,dx,dy,dz,c,mat)
if band and y+dy/2>band[1]and y-dy/2<band[2]then
local below,above=band[1]-(y-dy/2),(y+dy/2)-band[2]
local kept
if below>.5 then kept=P(m,t*C(x,band[1]-below/2,z),dx,below,dz,c,mat)end
if above>.5 then kept=P(m,t*C(x,band[2]+above/2,z),dx,above,dz,c,mat)end
return kept or P(m,t*C(x,band[1]-.2,z),dx,.2,dz,c,mat)
end
return P(m,t*C(x,y,z),dx,dy,dz,c,mat)
end
trim(0,10,-1,w-.5,20,2,0x354A59,M.Glass).Reflectance=.12
trim(0,21,-2,w+2,1.1,5,stoneTint,stone)
trim(0,16,-5,w*.45,1.05,10,charcoal,steel)
panel(m,t*C(0,18,-5),w*.45,4,shops[id%#shops+1],0x293037,white)
for k=1,unit do
local x=(k-.5)*spacing-w/2
trim(x,10,-2,1.4,19,3,stoneTint,stone)
if q>=2 then
trim(x+spacing*.43,5,-2,spacing*.66,7,.6,id%3==0 and 0x855B47 or 0x536675,steel)
trim(x+spacing*.43,13,-2,spacing*.66,.27,.68,0xE2B985,glow)
end
end
local rows=math.min(math.floor((h-24)/14),q*4)
local top=28+rows*14
if G.glaze and rows>0 then G.glaze(m,t*C(0,21+7*rows,-1.21),w*.94,14*rows,spacing,id)end
if h>top+6 then
trim(0,(top+h)*.5,-.7,w*.91,h-top,1.5,0x425563,M.SmoothPlastic)
if G.glaze then G.glaze(m,t*C(0,(top+h)*.5,-1.48),w*.9,math.floor((h-top)/14)*14,spacing,id+7)end
for j=1,unit-1 do trim(j*spacing-w*.5,(top+h)*.5,-1.48,2,h-top,1,stoneTint,steel)end
for j=top+10,h-2,28 do trim(0,j,-1.62,w,2.1,1.2,stoneTint,stone)end
end
for j=1,rows do
local y=14*j+14
trim(0,y,-.55,w*.94,9,1.25,0x344653,M.Glass).Reflectance=.14
if q>1 then
trim(((id*3+j*11)%unit+.5)*spacing-w*.5,y,-1.34,spacing*.71,8,.35,j%3==1 and 0xBD9566 or 0x6B7E85,M.SmoothPlastic)
trim(0,y-5.3,-1,w,1.14,2.7,stoneTint,stone)
end
if q>=3 and id%3==1 and j%2==0 and not(detailed and q==4 and j<5)then
local x=w*.29
trim(x,y-5,-4,28,.58,7,charcoal,steel)
for k=1,3 do trim(x,y-5+k*1.1,-7,28,.21,.23,charcoal,steel)end
G.line(m,t*V(x-11,y-5,-5),t*V(x+11,y+23,-5),.69,charcoal,steel)
end
end
for k=1,unit-1 do trim(k*spacing-w/2,19+7*rows,-1.45,1.16,14*rows,2,stoneTint,steel)end
if q==4 then
for _,x in ipairs({-w*.41,w*.41})do
trim(x,2,-5,9,4,6,0x777677,stone)
G.tree(m,t*C(x,3,-5),8,id,G.leafMesh and 3 or 2)
trim(x,34,-2,6,3,3,0xA3A29C,steel)
for k=1,4 do trim(x,32.9+k*.46,-3.6,5,.17,.23,charcoal,steel)end
end
end
end)
end
local id=0
for _,z in ipairs({0,445,3370})do
for _,q in ipairs({1,-1})do
if z~=0 or q==1 then
for j=-15,15 do
local x=j*133+66
local gap=abs(x+1380)>121 and abs(x+2010)>132 and abs(x-1200)>122 and abs(x-1840)>120 and(abs(x+640)>91 and abs(x-170)>91 and abs(x-810)>91 and abs(x+1510)>123 and(z~=0 or x<1150))
if gap and not(z==0 and(x==66 or x==-67))and not(z==445 and q==-1 and(x==-998 or x==-333))and not(z==445 and q==1 and x==1396)and(z~=445 or x> -1240)and not(z==445 and q==-1 and x>200 and x<430)then
id=id+1
frontage(C(X+x,0,z+q*(z==3370 and 69 or 59))*A(0,q==1 and 0 or pi,0),rand(119,132),rand(108,251),id)
end
end
end
end
end
progress(.29)task.wait()
local function tower(x,z,w,d,h,k,key,foot)
local cf=C(X+x,foot or 0,z)
local band=key and openBand(key,foot or 0)
local tint=({0x455973,0x647B8B,0x4C5662,0x344656,0x596172})[k%5+1]
for side=0,3 do
local span=side%2==0 and w or d
local depth=side%2==0 and d or w
elevation(cf*A(0,side*pi/2,0)*C(0,0,-depth/2),span,h,math.floor(x+z)+side,side==0 and band or nil)
end
local cladding,upper=storeys(key,cf,w,h,d,tint,M.Glass,.14)
if z<3600 and abs(x)<2100 then
windows(cladding,{N.Front,N.Back,N.Left,N.Right},upper~=nil)
if upper then windows(upper,{N.Front,N.Back,N.Left,N.Right})end
end
if G.glaze then
for side=0,3 do
local span=side%2==0 and w or d
local depth=side%2==0 and d or w
local rows=math.floor((h-30)/14)
glazed(cf*A(0,side*pi/2,0)*C(0,0,-depth/2-.04),span*.96,28,28+rows*14,span/math.max(3,math.floor(span/17)),k*4+side,6000,side==0 and band or nil)
end
end
P(folder,cf*C(0,h-.6,0),w+1,1.7,d+1,0xBCBAB6,steel)
for j=1,math.floor(h/55)do P(folder,cf*C(0,j*54,0),w+.8,3,d+.9,0x818082,steel)end
for _,q in ipairs({-1,1})do
P(folder,cf*C(q*w*.466,h/2,0),w*.062,h+.32,d+1,0xA29B8B,steel)
end
end
local function deco(x,z,w,h,steps,key)
local cf=C(X+x,0,z)
for k=1,steps do
local span=w*(1-(k-1)*.68/steps)
local ht=h*(1-(k-1)*.54/steps)/steps
local f=cf*C(0,ht*.5,0)
local foot=cf.Position.Y
local band=key and openBand(key,foot)
if band and(band[1]<4 or band[2]>ht-4)then band=nil end
storeys(band and key,cf,span,ht,span*.81,0xB4A58C,stone)
if G.glaze and ht>40 then
for side=0,3 do
local face=side%2==0 and span or span*.81
local depth=side%2==0 and span*.81 or span
local rows=math.floor((ht-10)/14)
glazed(cf*A(0,side*pi/2,0)*C(0,0,-depth/2-.04),face*.9,(ht-rows*14)/2,(ht+rows*14)/2,face*.106,k*5+side+math.floor(x),6000,side==0 and band or nil)
end
end
for i=-4,4 do
if band then
P(folder,cf*C(span*i*.106,(3+band[1])/2,0),span*.062,band[1]-3,span*.819,0x495663,steel,.17)
P(folder,cf*C(span*i*.106,(ht-3+band[2])/2,0),span*.062,ht-3-band[2],span*.819,0x495663,steel,.17)
else P(folder,f*C(span*i*.106,0,0),span*.062,ht-6,span*.819,0x495663,steel,.17)end
end
P(folder,cf*C(0,ht,0),span+4,3.8,span*.83,0xD5C9AE,stone)
cf=cf*C(0,ht,0)
end
return cf
end
local chrys=C(X+1640,0,3024)
deco(1640,3024,156,790,5,"chrysler")
for k=1,8 do
local r=(88-k*9)*.56 
local t=chrys*C(0,581+29*k,0)
P(folder,t,r*2,36,r*2,0xB6BCC2,steel,.26)
for j=0,3 do
local f=t*A(0,j*pi/2,0)*C(0,0,-r-1)
for _,side in ipairs({-1,1})do G.line(folder,f*V(0,15,0),f*V(side*r,-14,0),3,0x424F5A,steel)end
end
end
P(folder,chrys*C(0,873,0),4,121,4,white,steel)
for j=1,3 do
local cf=C(X-2370,0,3620+j*148)
local h=393+j*127
local key=j==3 and "hudson"or nil
storeys(key,cf,146,h,118,0x597789,M.Glass,.23)
G.part(folder,cf*C(0,h+42,0)*A(0,j%2*pi,0),V(146,84,118),0x7191A2,steel,"W")
elevation(cf*C(0,0,-59),146,h,j,key and openBand(key,0))
end
local function ribs(cf,w,d,h,k)
for q=0,3 do
local span=q%2==0 and w or d
local f=cf*A(0,q*pi/2,0)*C(0,0,-(q%2==0 and d or w)/2)
local n=math.max(3,math.floor(span/15))
local step=span/n
local base=k==1 and 23 or 4
local high=h-base-5
if high>3 then
P(folder,f*C(0,base+high/2,-.77),span-3,high,1.74,0x293D4C,steel,.24)
if G.glaze then G.glaze(folder,f*C(0,base+high/2,-1.68),span-3,math.floor(high/14)*14,step,k+q)end
for j=0,n do
local x=(j-n*.5)*step
P(folder,f*C(x,base+high/2,-1.91),step*.33,high+6,3.9,0xCCBDA3,stone)
end
for row=1,math.floor(high/14)do
P(folder,f*C(0,base+row*14,-1.71),span,3.44,.72,0x5B6060,steel)
end
if k==1 then
cell(f,840,function(m,lod)
P(m,f*C(0,11,-1.6),span,22,3.49,0x273742,steel,.23)
for j=0,n-1 do
local x=(j+.5-n*.5)*step
local t=f*C(x,0,0)
P(m,t*C(-step/2,11,-3.82),3.3,22,4,0xD2C6B2,stone)
P(m,t*C(0,18,-3.6),step-3,4,1.35,0xB58E56,steel)
P(m,t*C(0,14,-5.2),step-2,.36,4.4,0xF7CD88,glow)
P(m,t*C(0,7,-3.51),.35,14,.89,brass,steel)
if lod>1 then
for y=29,math.min(129,h-4),14 do
P(m,t*C(0,y,-1.75),.56,10,.8,0xA49372,steel)
if(j*13+y+q)%5==0 then P(m,t*C(0,y,-1.68),step*.61,9.5,.2,0xBA9369,steel)end
end
end
end
P(m,f*C(0,15,-9),span*.45,1.36,15,0x3C4A4C,steel)
for j=-3,3 do P(m,f*C(j*span*.057,14.26,-9),.58,.24,14,0xFDDCA3,glow)end
end)
end
end
end
end
local function rock(x,z,w,d,h)
local y=0
for i,ratio in ipairs({.12,.13,.54,.13,.08})do
local height=h*ratio
local f=C(X+x,y,z)
P(folder,f*C(0,height/2,0),w,height,d,0xBAAF9D,stone)
ribs(f,w,d,height,i)
P(folder,f*C(0,height,0),w+6,3.5,d+6,0xDED1B8,stone)
y=y+height
w=w*(i==1 and .81 or .91)
d=d*(i==1 and .71 or .92)
end
end
rock(-205,842,308,179,868)
for _,x in ipairs({-472,56})do rock(x,850,124,153,261)end
local address=C(X+298,0,326)
local function trunk(t,w,d,h,id)
local leather=({0x593526,0x73503B,0x42302F,0x805C46})[id%4+1]
P(folder,t*C(0,h/2,0),w,h,d,leather,M.Fabric)
for _,y in ipairs({1,h*.72,h-1})do P(folder,t*C(0,y,0),w+2.6,2.16,d+2.6,brass,steel,.29)end
for j=0,3 do
local span=j%2==0 and w or d
local f=t*A(0,j*pi/2,0)*C(0,0,-(j%2==0 and d or w)/2)
for _,side in ipairs({-1,1})do
local x=side*span*.325
P(folder,f*C(x,h*.5,-1.4),6,h,3,0x30201A,M.Fabric)
P(folder,f*C(x,h*.66,-3),8,9,1.52,0xD1A46C,steel,.2)
P(folder,f*C(x,h*.66,-4),4,5,1,0x392B23,steel)
for _,y in ipairs({4.5,h-4.5})do P(folder,f*C(side*(span*.5-4),y,-1.7),11,10,3.2,brass,steel,.26)end
P(folder,f*C(side*11,h*.44,-4),4,6,7,brass,steel)
end
P(folder,f*C(0,h*.44,-8),24,3.6,3.8,0x352420,steel)
cell(f,660,function(m,q)
if q>=2 then
for x=-3,3 do
for row=1,3 do
local at=f*C(x*span*.087,h*(row*.22+.06),-.32)*A(0,0,.7854)
P(m,at,4.1,4.1,.56,0xA98055,steel)
if q>=3 then P(m,at*C(0,0,-.33),2.56,2.56,.22,leather,steel)end
end
end
end
end)
end
end
P(folder,address*C(0,14,0),152,28,119,0x283848,steel,.27)
for i=0,4 do
trunk(address*C(0,28+51*i,0)*A(0,.058*sin(i*4),0),159-i*3,123-i*3,51,i)
end
for j=0,3 do
local face=address*A(0,j*pi/2,0)*C(0,0,j%2==0 and -60 or -76)
panel(folder,face*C(0,22,-2.4),91,9,"M A L L E    •    A U R E N",0x261C1B,0xF4C990)
for k=-3,3 do
local t=face*C(k*16.6,0,0)
P(folder,t*C(-8.1,10,-1.7),1.1,20,3.7,brass,steel)
P(folder,t*C(0,3,-3),11,5,4,0xBBA788,stone)
P(folder,t*C(0,7,-3),6,3.9,2.8,0x815339,M.Fabric)
P(folder,t*C(0,9.6,-3),2.5,1.37,.6,brass,steel)
P(folder,t*C(0,17,-2),13,.53,4,0xFFE0A5,glow)
end
end
local plaza=C(X-205,0,1005)
P(folder,plaza,377,.62,106,0xBDB4A1,stone)
P(folder,plaza*C(0,.39,0),138,.3,62,0x64838C,M.Glass,.22)
for j=-4,4 do
local f=plaza*C(j*37,0,-36)
P(folder,f*C(0,18,0),.74,36,.74,brass,steel)
P(folder,f*C(6,31,0),12,8,.25,({0xA65945,0x566C8C,0xD3AF63})[j%3+1],M.Fabric)
end
panel(folder,plaza*C(0,18,-61)*A(0,pi,0),130,9,"ROCKEFELLER   PLAZA",charcoal,0xFFDEA0)
cell(plaza,930,function(m,q)
local fountain=plaza*C(0,7,-24)
for k=0,23 do
local a=k*pi/12
local arc=fountain*C(15*cos(a),10+15*sin(a),0)*A(0,0,a)
P(m,arc,.94,4.14,1.3,0xC89549,steel,.24)
if k%2==0 then P(m,arc*C(-1.35,0,0),2.6,.37,.45,brass,steel)end
end
for j=-4,4 do
local x=j*4
local last=plaza*V(x,1,-17)
for k=1,6 do
local t=k/6
local a=plaza*V(x*(1+t*.48),1+4*(8-.19*x*x/6)*t*(1-t),-17+24*t)
G.line(m,last,a,.36,0xBADDE0,M.SmoothPlastic)
last=a
end
end
for _,d in ipairs({-1,1})do
for j=0,3 do
local path=plaza*C(d*(91+25*j),0,23-j*2)
P(m,path*C(0,1.35,0),14,2.7,14,0xA7977F,stone)
G.tree(m,path*C(0,2.7,0),29+j*2,j+4*d,q)
P(m,path*C(0,2,9),16,1.4,3.8,0x94684A,M.Wood)
for _,b in ipairs({1,-1})do P(m,path*C(b*6,1,9),1,2,3,charcoal,steel)end
end
for j=1,6 do
local pilaster=plaza*C(d*(34+j*14),0,-62)
P(m,pilaster*C(0,19,0),5.4,38,7.2,0xCABFA8,stone)
P(m,pilaster*C(0,38,0),8,3,9,0xAD8453,steel)
if q>=3 then for k=-1,1 do P(m,pilaster*C(k*1.25,18,3.7),.57,34,.5,brass,steel)end end
end
end
end)
local hero=plaza*C(0,16,-21)
local gold=0xEFB559
local function volume(x,y,z,w,h,d,a)
G.part(folder,hero*C(x,y,z)*A(0,0,a or 0),V(w,h,d),gold,steel,Enum.PartType.Ball,nil,.3)
end
local function joint(a,b,r)
G.part(folder,hero*CFrame.lookAt((a+b)*.5,b),V(r,r,(a-b).Magnitude+r*.43),gold,steel,Enum.PartType.Ball,nil,.28)
end
volume(-1,0,0,8.4,4.3,4.2,-.29)
volume(-4,1,0,5,5.9,4.2,-.4)
volume(-6.6,3.3,1,3.24,4.2,3.5,.6)
volume(-7.93,3.36,2.27,1,.8,1.1)
for i=0,6 do volume(-7.7+i*.58,5+.46*sin(i*.66),.5,1.04,2.15,2.91,-.61)end
for _,path in ipairs({
{{-4,1,1},{-8,0,2},{-12,3,3},{-14,3.6,3}},
{{-3,2,-1},{1,6,0},{4,10,1},{6,10.6,2}},
{{2,-1,1},{7,-6,2},{12,-5,3},{14,-6,3}},
{{2,-1,-1},{7,1,-2},{11,4,-2},{13,4,-1}}
})do
for j=1,3 do
local a,b=path[j],path[j+1]
joint(V(a[1],a[2],a[3]),V(b[1],b[2],b[3]),(path[1][1]>0 and 1.32 or 1)*({2.27,1.58,1.15})[j])
end
end
for j=-2,2 do volume(6+j*.67,13+cos(j),2,1.16,5.4-abs(j),1.25,-j*.24)end
for j=-4,4 do
local t=plaza*C(j*14,0,45)
for k=1,3 do P(folder,t*C(0,.18*k,k*3),14,.35*k,3,0xC7B69E,stone)end
end
for _,side in ipairs({-1,1})do
for k=0,5 do
local t=plaza*C(side*(83+k*18),0,-22)
P(folder,t*C(0,1.85,0),16,3.7,12,0x968775,stone)
for j=-1,1 do G.tree(folder,t*C(j*4,3.6,0),6,j+k+9,1)end
end
end
local top=deco(-71,4010,221,1110,7,"empire")
for i=1,5 do P(folder,top*C(0,22+i*34,0),64-i*12,56,64-i*12,i<4 and 0xC8C5B7 or white,steel)end
local terminal=C(X+1460,0,2820)*A(0,pi/2,0)
P(folder,terminal*C(0,54,0),278,107,222,0xB2A289,stone)
for i=-1,1 do
local t=terminal*C(i*74,0,-115)
P(folder,t*C(0,52,0),56,65,6,0x4B6570,steel,.18)
for k=-3,3 do P(folder,t*C(k*7,52,-4),1.25,66,2,brass,steel)end
for _,k in ipairs({-1,1})do P(folder,t*C(k*33,44,-7),8,88,10,0xD2C6AC,stone)end
for k=-6,6 do
local a=k*.24
P(folder,t*C(30*sin(a),76+21*cos(a),-5)*A(0,0,-a),9,5,7,0xD1BE9C,stone)
end
end
panel(folder,terminal*C(0,13,-128),170,11,"GRAND CENTRAL TERMINAL",0x3B4D45,amber)
G.part(folder,terminal*C(0,114,-118)*A(0,pi/2,0),V(6,27,27),0xF5DFB2,steel,Enum.PartType.Cylinder)
G.line(folder,terminal*V(0,114,-122),terminal*V(0,124,-122),1,charcoal)
G.line(folder,terminal*V(0,114,-122),terminal*V(7,110,-122),1,charcoal)
local signs={}
local campaigns={"KITE   /   01","MICA  RADIO","LUMEN STAGE","DUSK  CLUB","NORTHLINE","ZEPHYR","MOON  MARKET","GLASS  ROOM","AFTER  FIVE","TERRA   NYC","THE  RIVET","SILK  STUDIO"}
local function billboard(board,key)
local gui=board.Parent
gui.LightInfluence=0 gui.Brightness=1.28 gui.MaxDistance=970 gui.ClipsDescendants=true
local art=Instance.new("ImageLabel")
art.BackgroundTransparency=1 art.Size=UDim2.fromScale(1.15,1.14)
art.Position=UDim2.fromScale(-.075,-.07)
art.Image="rbxassetid://100563827279267"
art.ImageRectSize=Vector2.new(508,252)
art.ImageRectOffset=Vector2.new(2+key%2*512,2+math.floor(key/2)%2*256)
art.Parent=gui
board.ZIndex=2 board.Text=campaigns[key%#campaigns+1]
board.Size=UDim2.fromScale(.8,.56)board.Position=UDim2.fromScale(.06,.25)
board.TextStrokeTransparency=.63 board.TextXAlignment=Enum.TextXAlignment.Left
board.Font=key%2==0 and Enum.Font.Garamond or Enum.Font.GothamBold
signs[#signs+1]={label=board,index=key,art=art}
end
local function broadway(q)
local now=os.clock()
for i,b in ipairs(signs)do
local frame=b.index+math.floor((now+i%4)/6)
if frame~=b.last then
b.last=frame
b.label.Text=campaigns[frame%#campaigns+1]
b.art.ImageRectOffset=Vector2.new(2+frame%2*512,2+math.floor(frame/2)%2*256)
end
if q>=3 and G.effects then
b.art.Position=UDim2.fromScale(-.075+.065*sin(now*.83+i),-.07+.056*cos(now*.42+i))
end
end
end
for _,sgn in ipairs({-1,1})do
for k=-3,3 do
local z=1850+k*134
if k~=0 then
local t=C(X-1380+sgn*69,0,z)*A(0,sgn*pi/2,0)
tower(-1380+sgn*149,z,148,127,241+13*k,13+k)
cell(t,625,function(m,q)
local f=t*C(0,10,-10)
if q>=3 and G.quality>=3 then
local halo=P(m,t*C(0,14.4,-12),108,.56,7.8,0xFFD8A0,glow)
if G.effects then lamp(halo,35,.76)end
if k%2==1 then fit(m,"Kiosk",t*C(19,5.7,-26)*A(0,.22,0),10,10.8,7.6)else fit(m,"Basket",t*C(19,2,-26),3,3.6,3)end
end
P(m,f,84,1.92,12,0x25212C,steel)
P(m,f*C(0,-1,-5.7),83,.45,.72,0xFFDEA6,glow)
panel(m,f*C(0,2,-5.54),62,3.8,shops[(k*sgn+16)%#shops+1],charcoal,amber)
for d=-2,2 do
P(m,f*C(19*d,-5,-3),1.75,10,1.84,brass,steel)
if q>=3 then
P(m,f*C(19*d,-1.16,-2),5,.18,4,0xF5DFB0,glow)
end
end
if q>1 then
for d=-1,1 do
local b=t*C(d*39,0,-21)
P(m,b*C(0,2,0),5,4,7,0x675E61,stone)
G.tree(m,b*C(0,4,0),13,d+k,q)
end
end
end)
local variant=(k*sgn+3)%4
local decks=({{44,56,47},{72,62},{51,43,76},{87,70}})[variant+1]
local bottom=16
local curb=t*C(0,0,-18)
P(folder,curb*C(0,-.12,0),132,.67,33,0x888684,stone)
P(folder,curb*C(0,.1,-16.3),132,.48,.9,0xB7ABA0,stone)
for j,height in ipairs(decks)do
local width=j==1 and 117 or 113-7*((j+variant)%3)
local ad=t*C((j%2==0 and 1 or -1)*(117-width)*.45,bottom+height/2,-6.8-(j+variant)%3)
bottom+=height+2
local key=7*k+3*j+sgn
local bg=({0x662D40,0x1B4548,0x874731,0x213650,0x443650})[key%5+1]
local mode=(k*sgn+j)%3
local col=({0xE59B69,0x98DADD,0xE6C16D})[mode+1]
local full=height>=60 or mode==0
P(folder,ad*C(0,0,1.7),width+2,height+1,4.2,0x22232D,steel,.14)
local span=full and width-1 or width-34
local board=G.sign(P(folder,ad*C(full and 0 or 16,0,-.72),span,height-1,.38,bg,steel),"",white,nil,math.floor(150*span/height))
billboard(board,key)
if not full then
local pivot=ad*C(16-width/2,0,-1.03)
if mode==1 then
for bar=-2,2 do
P(folder,pivot*C(5*bar,0,0)*A(0,0,-.21),3.7,31-abs(bar)*8,.45,col,glow)
end
else
for bar=-1,1 do P(folder,pivot*C(0,8*bar,0)*A(0,0,.4),21,5.2,.72,col,glow)end
end
end
for _,endX in ipairs({-1,1})do P(folder,ad*C(endX*width/2,0,-1),.76,height,1.2,col,glow)end
P(folder,ad*C(0,-height*.5,-1),width,.69,1.2,j%2==1 and amber or white,glow)
end
if abs(k)==2 then
local blade=t*C(k*23,48,-18)
local sign=P(folder,blade,3.8,66,14,sgn==1 and 0x632534 or 0x173E45,steel)
for _,side in ipairs({N.Left,N.Right})do
local letters=G.sign(sign,k>0 and "R\nI\nV\nE\nT"or "O\nR\nI\nE\nL",0xFFE0A8,side,80)
letters.Parent.LightInfluence=0 letters.Parent.Brightness=1.6
letters.Parent.CanvasSize=Vector2.new(100,480)
end
for _,zEdge in ipairs({-7,7})do P(folder,blade*C(0,0,zEdge),4,66,.64,amber,glow)end
P(folder,blade*C(0,0,10),2,64,6,0x242B3B,steel)
end
end
end
end
local function cathedral(t)
local ivory=0xC2B9A7
P(folder,t*C(0,39,0),172,78,134,ivory,stone)
for side=0,3 do
local width=side%2==0 and 172 or 134
local face=t*A(0,side*pi/2,0)*C(0,0,side%2==0 and -67 or -86)
for i=-3,3 do
local b=face*C(i*width/7,0,0)
P(folder,b*C(0,37,-1),width/11,54,3,0x354253,M.Glass,.15)
for _,d in ipairs({-1,1})do
P(folder,b*C(d*width/14,38,-3),3,76,8,ivory,stone)
P(folder,b*C(d*width/39,68,-3)*A(0,0,d*.57),1.6,18,3,ivory,stone)
end
end
end
for _,d in ipairs({-1,1})do
local base=t*C(61*d,0,-59)
P(folder,base*C(0,59,0),37,118,36,ivory,stone)
for j=0,3 do
local b=base*A(0,j*pi/2,0)
for _,k in ipairs({-1,1})do
P(folder,b*C(8*k,84,-18),9,49,1.3,0x464745,steel)
P(folder,b*C(17*k,79,-18),3,112,4,0xDDD3BB,stone)
end
for l=0,1 do
local scale=1-l*.52
P(folder,b*C(0,145+48*l,-13*scale)*A(.21,0,0),28*scale,57,4,0x657871,steel)
end
end
P(folder,base*C(0,221,0),1.7,23,1.7,brass,steel)
P(folder,base*C(0,225,0),10,1.7,1.7,brass,steel)
end
local rose=t*C(0,56,-73)
for j=0,23 do
local b=rose*A(0,0,j*pi/12)
P(folder,b*C(0,19,0),5.2,2,2,ivory,stone)
P(folder,b*C(0,10,0),.89,17,1.5,brass,steel)
end
for j=-1,1 do
local door=t*C(j*24,0,-74)
P(folder,door*C(0,11,0),17,22,3,0x594238,M.Wood)
for i=0,12 do
local b=door*C(0,22,0)*A(0,0,(i-6)*pi/12)
P(folder,b*C(0,9,-2),2.65,3,5,ivory,stone)
end
end
end
local function hotel(t)
local zinc=0x50746B
for i=-1,1 do
local w=i==0 and 106 or 57
local h=i==0 and 142 or 174
local f=t*C(i*81,0,i==0 and 15 or 0)
P(folder,f*C(0,h/2,0),w,h,108,0xCABCAC,stone)
for j=0,3 do
local b=f*A(0,j*pi/2,0)
elevation(b*C(0,0,j%2==0 and -54 or -w/2),j%2==0 and w or 108,h,i+9+j)
end
for j=0,7 do P(folder,f*C(0,h+2+j*4,0),w+7-j*4,4.2,112-j*6,zinc,steel)end
for j=-1,1 do P(folder,f*C(j*w*.29,h+13,-45),9,13,9,0xE2D9CA,stone)end
end
panel(folder,t*C(0,25,-49),71,7,"T H E   P L A Z A",0x273431,0xEACC92)
P(folder,t*C(0,19,-54),59,2,30,0x364939,steel)
end
cathedral(C(X+372,0,1302)*A(0,pi/2,0))
hotel(C(X+3,0,132))
for row,z in ipairs({1390,2260,2980,3760})do
for col,x in ipairs({-2360,-1710,-1000,-228,489,1008,1550,2110})do
if not((z==1390 and x==489)or(z==2980 and x==1550)or(z==3760 and x==-1000)
or(z==2260 and(x==-1710 or x==-1000))or(z==3760 and x==-2360))then
local h=rand(161,530)
if col%3==0 and z<4900 then deco(x,z,173,h,3)else tower(x,z,170,154,h,col+row)end
end
end
end
for _,z in ipairs({1100,1850,2600,4250})do
for i=-14,(z==4250 and 13 or 17)do
local x=i*131
local clear=(z~=1100 or x< -1080 or x>240)
for _,axis in ipairs({-2010,-1380,-640,170,810,1200,1840})do
if abs(axis-x)<116 then clear=false end
end
if z==4250 and(abs(x+990)<184 or abs(x+71)<204)then clear=false end
if z==1850 and(x==-1572 or x==-1179)then clear=false end 
if clear then
local t=C(X+x,0,z-66)*A(0,pi,0)
local h=rand(112,234)
local n=i+z+127
cell(t,980,function(m,q)
local wall=facades[n%#facades+1]
local shell=P(m,t*C(0,h/2,49),127,h,98,wall,n%3==1 and M.Brick or stone)
if z<=2600 and abs(x)<2100 then
windows(shell,returns)
dress(m,t,127,h,n,q,4.35)
end
P(m,t*C(0,10,-1),116,17,2,0x43575D,steel,.17)
for k=1,math.floor((h-24)/14)do
P(m,t*C(0,17+k*14,-.83),115,9,2,0x455462,M.Glass,.14)
end
for j=-3,3 do P(m,t*C(j*17,h*.49,-2),3,h*.98,4,wall,stone)end
local name=shops[n%#shops+1]
panel(m,t*C(0,21,-4),99,7,name,charcoal,amber)
if q>=2 then
P(m,t*C(0,17,-7)*A(-.23,0,0),119,.78,11,n%2==0 and 0x202B35 or 0x733632)
for j=-3,3 do
P(m,t*C(j*17,9,-3),.38,15,1,brass,steel)
if q>=3 then P(m,t*C(j*17,4,-3),12,2,3,0xC19B73,stone)end
end
end
if q==4 then for k=1,3 do
local f=t*C(8,26+14*k,-5)
P(m,f,51,.74,8,charcoal,steel)
G.line(m,f*V(-9,0,-2),f*V(9,14,-2),.67,charcoal,steel)
for j=1,3 do P(m,f*C(0,j*1.1,-4),51,.24,.21,charcoal,steel)end
end end
end)
end
end
end
for i=1,18 do tower(rand(1640,2260),rand(-1260,-130),rand(119,163),159,rand(148,477),i)end
for i=1,16 do tower(rand(-2280,-1770),rand(-1280,-142),130,157,rand(199,498),i)end
tower(-985,253,133,126,1090,3,"parktower")
storeys(nil,C(X-1015,1090,245),89,100,101,0x647B8B,M.Glass,.14)
for j=-3,3 do P(folder,C(X-1015+j*11,1134,245),1.4,112,104,white,steel)end
for i=0,9 do
local t=C(X-338-i*2.6,i*111+55.5,243)
P(folder,t,91-i*5.2,111,85,0x648292,M.Glass,.19)
for j=-3,3 do P(folder,t*C(j*(12-i*.68),0,0),1.69,111,86.2,0xB99E7D,steel)end
end
local park=C(X+1420,0,663)
storeys("park432",park,98,1046,98,0x344D62,M.Glass,.11)
local open432=openBand("park432",0)
for i=0,6 do for _,q in ipairs({-1,1})do
P(folder,park*C(i*16-48,523,q*49),3.7,1046,3.8,0xC0B9A8,stone)
P(folder,park*C(q*49,523,i*16-48),3.8,1046,3.7,0xC0B9A8,stone)
end end
for i=1,65 do if i%11~=0 then
if i*16+1.9>open432[1]and i*16-1.9<open432[2]then
for q=0,3 do P(folder,park*A(0,q*pi/2,0)*C(0,i*16,-49.6),101,3.8,1.9,0xC0B9A8,stone)end
else P(folder,park*C(0,i*16,0),101,3.8,101,0xC0B9A8,stone)end
end end
progress(.47)task.wait()
for i=-9,16 do
local x=128*i+35
if abs(x+640)>48 and abs(x-170)>48 and abs(x-810)>48 and abs(x-1840)>48 and abs(x-1200)>48 then
for _,side in ipairs({-1,1})do tree(C(X+x,0,445+side*44),28+6*cos(i),i*side+111)end
end
end
local asphalt=0x45484C
local loop=R.roads[3]
for _,x in ipairs({-640,170,810})do
local f=C(X+x,0,222.5)
P(folder,f*C(0,-.64,0),48,1.24,445,asphalt,M.Asphalt,.066)
P(folder,f*C(0,.016,0),.44,.05,378,0xF5C265)
for _,z in ipairs({-168,168})do
for i=-4,4 do P(folder,f*C(i*3.9,.058,z>0 and 183.5 or -183.5),2,.052,9,white)end
local t=f*C(20,0,z>0 and 178 or -178)
local phase=(#G.crossings*3)%24
G.crossings[#G.crossings+1]={x=X+x,z=z>0 and 445 or 0,phase=phase}
for _,direction in ipairs({-1,1})do
local t=C(X+x+direction*20,0,(z>0 and 445 or 0)+direction*34.6)*A(0,direction*pi/2,0)
P(folder,t*C(0,10,0),.5,20,.5,charcoal,steel)
P(folder,t*C(0,19,0),2.35,5.9,2,0xCF882E,steel)
local row={phase=phase}signals[#signals+1]=row
for k=1,3 do row[k]=G.part(folder,t*C(0,22.2-1.6*k,0)*A(0,pi/2,0),V(2.2,1.11,1.11),charcoal,steel,Enum.PartType.Cylinder)end
end
P(folder,t*C(0,12,0),.56,24,.56,charcoal,steel)
P(folder,t*C(-11,23,0),22,.54,.56,charcoal,steel)
for _,a in ipairs({0,pi})do
panel(folder,t*C(0,17,0)*A(0,a,0),16,2.85,z>0 and "W 57 St"or "Central Park S",0x14614A)
end
for _,j in ipairs({-7,-19})do
P(folder,t*C(j,20,0),2.11,5.72,1.47,0xCA8329,steel)
local signal={phase=phase+12}signals[#signals+1]=signal
for k=1,3 do signal[k]=G.part(folder,t*C(j,23.1-1.6*k,0)*A(0,pi/2,0),V(1.7,1.15,1.15),k==3 and 0x54F8AB or charcoal,k==3 and glow or steel,Enum.PartType.Cylinder)end
end
end
end
for _,x in ipairs({-640,170,810})do
for _,d in ipairs({-1,1})do
for i=-6,6 do P(folder,C(X+x+d*23.5,.099,445+i*4.71),9,.048,2.32,0xDDD9CF)end
end
end
for i,x in ipairs({-2010,-1380,-640,170,810,1200,1840})do
for j,z in ipairs({1100,1850,2600})do
local wide=x==-1380 and 31 or 17.5 
G.crossings[#G.crossings+1]={x=X+x,z=z,phase=((i+j)*3)%24}
for k=0,3 do
local span,away=k%2==0 and wide or 17.5,k%2==0 and 17.5 or wide
local arm=C(X+x,0,z)*A(0,k*pi/2,0)
if x==-1380 and z==1100 and k==2 then continue end 
local n=math.floor(span/3.9)
for stripe=-n,n do P(folder,arm*C(stripe*3.9*(span-1.6)/(n*3.9),.064,away+6),2.1,.04,8,0xD9D4C9)end
local t=arm*C(span+2,0,away+2)
P(folder,t*C(0,10,0),.55,20,.55,0x444953,steel)
P(folder,t*C(-9,20,0),18,.44,.47,0x535A5C,steel)
local f=t*C(-17,16.9,0)
P(folder,f,2.52,6.42,1.34,0xB17938,steel)
local row={phase=((i+j)*3+12*((k+1)%2))%24}
for n=1,3 do row[n]=P(folder,f*C(0,(2-n)*1.96,-.76),1.37,1.41,.4,charcoal,steel)end
signals[#signals+1]=row
end
end
end
local function street(t,j,w)
cell(t,550,function(m,q)
local f=t*C(w+5,0,0)
if q>=3 and G.quality>=3 and w~=38 then
detail(m,f*C(0,0,7),j)
if j%2==0 then puddle(m,f*C(-8,.069,-22))end
end
P(m,f*C(0,13,0),.48,26,.48,0x42404A,steel)
G.line(m,f*V(0,23,0),f*V(-5,27,0),.48,charcoal,steel)
P(m,f*C(-6,27,0),4.3,.52,1.38,charcoal,steel)
head(P(m,f*C(-6,26.67,0),3.7,.26,1.23,0xFFE0AF,glow),26.67)
if j%3==0 then
local b=f*C(5,0,-13)
P(m,b*C(0,13,0),10,.62,22,charcoal,steel)
P(m,b*C(4.4,6.6,0),.35,12.9,22,0x618295,M.Glass,.15).Transparency=.45
P(m,b*C(1,2.3,1),2.9,.45,16,brass,steel)
panel(m,b*C(0,6.4,-10),8,12,({"BUS","EAST","LOCAL","NYC","WEST"})[j%5+1],0x15527A)
P(m,b*C(0,12.45,0),1,.19,20,white,glow)
else
local h=f*C(-1,1.7,16)
G.part(m,h*A(0,0,pi/2),V(3,1.5,1.5),0xAF3927,steel,Enum.PartType.Cylinder)
G.part(m,h*C(0,1.51,0),V(1.66,1.1,1.66),0xAC3928,steel,Enum.PartType.Ball)
P(m,h*C(0,.42,0),2.42,.84,.86,0x80362C,steel)
end
if q>=3 and w~=38 then
local bed=t*C(w-1,.048,0)
for k=-3,3 do
P(m,bed*C(1.47,.24,k*10),.94,.5,9.87,k%3==0 and 0xA09A8E or 0xB5AEA2,stone)
end
if j%3~=2 then
local patch=t*C(w*.67,.028,-19+j%6)*A(0,.026*sin(j),0)
P(m,patch,6.36,.026,10.8,0x56595D,M.Asphalt,.035)
P(m,patch*C(3.21,.006,0),.11,.02,11.3,0x414348,M.Asphalt)
local last=patch*V(-3.16,.012,-5.25)
for k=1,7 do
local nextPt=patch*V(-3.45+.19*cos(k+j),.016,-5.25+k*1.68)
G.line(m,last,nextPt,.078,0x3D4146,M.Asphalt,.029)
last=nextPt
end
end
if q==4 then
local base=f*C(2,0,28)
P(m,base*C(0,1.34,0),4.4,2.68,11.8,0x564E49,stone)
P(m,base*C(0,2.62,0),4.6,.48,12.1,0x948677,stone)
for k=-1,1 do G.tree(m,base*C(0,2.81,k*3.7),5.2+.65*cos(j+k),j+k,G.leafMesh and 3 or 1)end
for _,d in ipairs({-1,1})do
local post=base*C(-3,0,d*7)
P(m,post*C(0,1.94,0),.62,3.76,.62,charcoal,steel)
P(m,post*C(0,3.42,0),.66,.47,.66,0xF4CC8D,glow)
end
end
end
if q>=3 and j%2==0 then
local bulb=Instance.new("PointLight")
bulb.Color=G.color(0xFFD8AC)bulb.Range=37 bulb.Brightness=.76
local anchor=P(m,f*C(-6,26.42,0),.13,.14,.13,white,glow)
bulb.Enabled=false bulb.Parent=anchor
lights[#lights+1]={bulb,anchor.Position}
end
if q>1 then
G.part(m,t*C(5,.047,12)*A(0,0,pi/2),V(.064,3.8,3.8),charcoal,steel,Enum.PartType.Cylinder)
for i=-3,3 do P(m,t*C(w-2,.055,12+i*.48),2.63,.085,.23,charcoal,steel)end
end
end)
end
for j,e in ipairs(loop.segs)do
local a,b,w=e.a,e.b,e.w
local first,last=V(a.x,0,a.z),V(b.x,0,b.z)
local cf=CFrame.lookAt((first+last)/2,last)
local h=e.len
local function off(p,n,y)return V(p.x-p.fz*n,p.y+y,p.z+p.fx*n)end
local function stripe(n,y,size,c,ht,mat)
return G.line(folder,off(a,n,y),off(b,n,y),size,c,mat,ht)
end
local join=(abs(a.x-X+1510)<60 and abs(a.z)<130)or(a.post==24 and abs(a.x-X+1510)<160)
local crossing=false
for _,other in ipairs(R.links)do
local x,z=cf.Position.X-other.a.x,cf.Position.Z-other.a.z
local t=math.clamp(x*other.dx+z*other.dz,0,other.len)
if(x-t*other.dx)^2+(z-t*other.dz)^2<(other.w+h*.5+12)^2 then crossing=true break end
end
if a.post<=3 or(a.post>=24 and a.post<=27)then
for _,x in ipairs({-640,170,810})do if abs(cf.Position.X-X-x)<h*.5+28 then crossing=true end end
end
roads[#roads+1]=P(folder,cf*C(0,-1.05,0),2*w+1,2.1,h+1+1.47*w*abs(a.fx*b.fz-b.fx*a.fz),asphalt,M.Asphalt,.129)
if G.wetRoad then G.wetRoad(roads[#roads])end
if w==38 and a.x>X+2500 and(abs(a.z-1100)<155 or abs(a.z-1850)<155 or abs(a.z-2600)<155)then crossing=true end
if not join then
stripe(-.49,.053,.36,0xF1BB60,.052)
stripe(.49,.053,.36,0xF1BB60,.052)
end
for _,q in ipairs({1,-1})do
local t=cf*A(0,q==1 and 0 or pi,0)
if w==38 and a.x>X+2500 and(abs(a.z-1100)<155 or abs(a.z-1850)<155 or abs(a.z-2600)<155)then crossing=true end
if not join then
stripe(q*(w-1.88),.044,.43,0xD5D4C9,.063)
if w>24 then for f=-1,1 do P(folder,t*C(w*.48,.055,h*f/3),.41,.054,h*.133,0xDBDBD4)end end
if not crossing then
if w==38 then
stripe(q*(w+.41),1.53,1.54,0x919497,3.15,stone)
stripe(q*w,2.84,.42,white,.24)
else stripe(q*(w+6.4),-.01,11.4,0xA7A298,.64,stone)stripe(q*(w+.4),-.01,.9,0xC4BDB0,.86,stone)end
end
end
if not join and not crossing then
if w~=38 or j%3==0 then street(t,j,w)end
end
end
if j%3==0 then
cell(cf,425,function(m,q)
P(m,cf*C(-7,.024,0),7,.03,14,0x55595C,M.Asphalt)
P(m,cf*C(0,.026,-16),w*2,.031,.18,0x252731)
if q>=2 then for k=1,2 do
P(m,cf*C(10+k*6,.036,17)*A(0,.02,0),.74,.026,38,0x272B33,M.Asphalt).Transparency=.51
end end
end)
end
if j%34==0 then progress(.47+.43*j/#loop.segs)task.wait()end
end
for i,e in ipairs(R.links)do
local a,b=V(e.a.x,0,e.a.z),V(e.b.x,0,e.b.z)
local cf=CFrame.lookAt((a+b)*.5,b)
local w=e.w
local spans=math.ceil(e.len/390)
local h=e.len/spans
for k=1,spans do
local t=cf*C(0,0,(k-.5-spans*.5)*h)
roads[#roads+1]=P(folder,t*C(0,-1.05-i*.001,0),2*w+.8,2.1,h+.25,asphalt,M.Asphalt,.05)
if G.wetRoad then G.wetRoad(roads[#roads])end
local curb=e.curb
local lane=curb>30 and 15 or 8.9
cell(t,330,function(m,q)
for _,side in ipairs({1,-1})do
for along=-h/2+42,h/2-42,85 do
local pole=t*C(side*(curb+1.9),0,along)
if offRoad(pole.Position,1.2)then
P(m,pole*C(0,13,0),.55,26,.55,0x50545A,steel)
P(m,pole*C(0,.8,0),1.3,1.6,1.3,0x50545A,steel)
P(m,pole*C(-side*4,26,0),9,.35,.51,charcoal,steel)
head(P(m,pole*C(-side*7,25.7,0),3,.25,.86,0xFFE5AD,glow),25.7)
end
end
end
end)
local n=math.max(1,math.floor(h/13))
local open={}
for j=1,n do
local at=t*C(0,0,(j-.5-n/2)*h/n)
open[j]=offRoad(at.Position,7,e)
end
local j=1
while j<=n do
if not open[j]then j+=1 continue end
local from=j
while j<=n and open[j]do j+=1 end
local mid,len=((from+j-1)/2-.5-n/2)*h/n,(j-from)*h/n
for _,side in ipairs({-1,1})do
P(folder,t*C(side*.38,.034,mid),.3,.041,len,0xD8A640)
P(folder,t*C(side*(curb-1),.03,mid),.36,.035,len,0xCBC7B8)
end
end
cell(t,520,function(m,q)
for j=1,n do if open[j]and j%2==0 then for _,side in ipairs({1,-1})do
P(m,t*C(side*lane,.036,(j-.5-n/2)*h/n),.38,.032,8,0xD5D4CA)
end end end
end)
cell(t,690,function(m,q)
for _,side in ipairs({1,-1})do
local pole=t*C(side*(w+6),0,-h*.23)
if offRoad(pole.Position,0,e)then
if side==1 and e.dx>.99 and e.a.z<8500 and(e.a.z~=2600 or pole.Position.X-X<1090)then
local cx=pole.Position.X-X
local fit=true
for _,axis in ipairs({-2010,-1380,-640,170,810,1200,1840,2370,4350,5270})do
if abs(cx-axis)<130 then fit=false end
end
for _,lot in ipairs(parcels)do
local x,z,r,w,d=table.unpack(lot)
local angle=r*pi/2
local px,pz=x+math.sin(angle)*d/2,z+math.cos(angle)*d/2
if r%2~=0 then w,d=d,w end
if abs(cx-px)<w/2+86 and abs(pole.Position.Z+74-pz)<d/2+51 then fit=false break end
end
if fit and cx<2450 and e.a.z~=4250 and not(e.a.z==1100 and(cx> -1080 and cx< -640 or cx>250 and cx<560))then
local f=pole*A(0,pi/2,0)*C(0,0,31)
local mat=e.a.z>4500 and M.Brick or stone
local tint=facades[(k+i)%#facades+1]
P(m,f*C(0,44,43),161,88,86,tint,mat)
for j=1,5 do P(m,f*C(0,j*15,-1),151,10,3,0x3E535B,M.Glass,.11)end
for j=-4,4 do P(m,f*C(j*17,44,-2),3,88,4,tint,mat)end
P(m,f*C(0,23,-4),167,1,11,brass,steel)
panel(m,f*C(0,26,-4),84,6,shops[(k*7+i)%#shops+1],charcoal,amber)
end
end
end
end
if q>=2 then
P(m,t*C(-9,.031,0),8,.035,26,0x3C3F43,M.Asphalt)
G.part(m,t*C(6,.042,-56)*A(0,0,pi/2),V(.065,3.8,3.8),0x42454A,steel,Enum.PartType.Cylinder)
end
end)
end
if i%7==0 then task.wait()end
end
avenues()
local infillLots={
{-2210,1580,150,145,228},
{2580,1510,150,145,102},
{-2220,870,120,110,116},
{-1050,3660,150,110,172},
{2380,2930,210,175,256},
{500,780,150,110,130},
{-2200,680,120,145,74},
{2480,4020,120,110,214},
{-1280,170,120,175,116},
{2320,3140,120,110,130},
{-930,3910,120,145,144},
{-2280,2040,150,145,270},
{2520,880,150,175,270},
{-2480,2440,180,110,228},
{-1160,3880,150,145,116},
{-1760,3960,120,145,158},
{-1730,2240,150,175,186},
{-1500,770,210,145,88},
{-2580,710,120,110,144},
{2500,2390,180,145,270},
{2410,2740,180,110,256},
{2460,2210,180,145,214},
{2360,3580,210,145,228},
{-270,1580,120,110,102},
{320,3970,120,110,242},
{-1280,830,120,110,88},
{2590,3760,210,145,102},
{2130,2760,150,110,242},
{2080,3980,120,145,88},
{2420,2030,210,145,256},
{-2440,1660,180,110,144},
{2340,1460,150,110,284},
{-2280,2780,180,110,144},
{1680,3950,120,145,200},
{2200,780,210,175,186},
{-1390,580,150,110,130},
{-2600,930,210,110,284},
{1010,3980,120,110,88},
{-2350,3540,180,175,144},
{-810,3670,120,110,214},
{1490,1580,180,110,186},
{-990,1560,120,110,158},
{-2270,2420,120,110,214},
{1370,3950,150,110,200},
{-450,3840,210,110,200},
{-2540,3650,120,110,74},
{2540,1680,180,110,158},
{-2170,3990,150,110,116},
{-1800,280,120,110,88},
{-1220,3670,120,110,158},
{-2550,3850,120,175,186},
{2300,3850,150,175,144},
{-1740,840,120,110,228},
{-2570,2120,150,175,144},
{-470,3690,180,110,284},
{-2160,1260,120,110,186},
{-2370,640,120,175,130},
{-1720,590,180,110,74},
{10,3750,120,110,144},
{-360,3980,210,110,116},
{1370,160,120,145,158},
{-2550,1370,120,175,228},
{2130,1570,210,110,144},
{2300,4020,150,110,256},
{-2350,3150,210,110,228},
{2360,1290,180,110,228},
{2180,2040,150,175,130},
{610,3920,210,110,186},
}
local palette={0x8B6153,0x89979A,0x837C71,0x9E9386,0x617A85}
for i,lot in ipairs(infillLots)do
local x,z,w,d,h=table.unpack(lot)
local cf=C(X+x,0,z)
local tint=palette[1+i%#palette]
local function story(y,height,width,depth)
local p=P(folder,cf*C(0,y+height/2,0),width,height,depth,tint,i%5==0 and M.Brick or stone)
windows(p,{N.Front,N.Back,N.Left,N.Right})
P(folder,cf*C(0,y+height-.4,0),width+1.6,1.58,depth+1.6,charcoal,steel)
end
local base=h>144 and math.floor(h*.55)or h
story(0,base,w,d)
if base<h then story(base,h-base,w-22,d-26)end
P(folder,cf*C(0,h+4,0),w*.28,8,d*.4,0x767878,steel)
local side=x>2100 and 1 or x< -2100 and -1 or(i%2)*2
local span=abs(side)==1 and d or w
local front=cf*A(0,side*pi/2,0)*C(0,0,-(abs(side)==1 and w or d)/2)
P(folder,front*C(0,7,-.35),span-4,14,.91,0x384E58,M.Glass,.11)
P(folder,front*C(0,15,-.5),span+1,1.3,3.8,0xBBB19D,stone)
cell(front,480,function(m,q)
if q>=3 then
fit(m,i%3==0 and "Bistro"or "Galerie",front*C(0,7.36,-2.85),span*.72,14.4,6)
if i%3==0 then fit(m,"Cistern",cf*C(19,h+12,0),14,24,14)end
end
for j=-4,4 do P(m,front*C(j*span*.11,7,-.84),1.2,14,1.2,tint,stone)end
end)
end
local function bench(m,t)
for _,x in ipairs({-2.6,2.6})do P(m,t*C(x,.95,0),.3,1.9,1.7,charcoal,steel)end
P(m,t*C(0,1.75,0),6.6,.26,1.7,0x8A6242,M.WoodPlanks)
P(m,t*C(0,2.95,.85)*A(.16,0,0),6.6,1.5,.22,0x8A6242,M.WoodPlanks)
end
for i,g in ipairs(R.greens)do
local w,d=g[3]-g[1],g[4]-g[2]
local mid=C(X+(g[1]+g[3])/2,.16,(g[2]+g[4])/2)
local use=R.greenUse(i)
if use=="park"then
P(folder,mid*C(0,-.1,0),w,.5,d,0x55703F,grass).CastShadow=false
for _,q in ipairs({-1,1})do
P(folder,mid*C(0,.12,q*(d/2+.4)),w+1.6,.7,.8,0xB9B2A6,stone)
P(folder,mid*C(q*(w/2+.4),.12,0),.8,.7,d,0xB9B2A6,stone)
end
P(folder,mid*C(0,-.06,0),w,.5,7,0xB7A88C,M.Pebble).CastShadow=false
P(folder,mid*C(0,-.055,0),7,.5,d,0xB7A88C,M.Pebble).CastShadow=false
G.part(folder,mid*C(0,.2,0)*A(0,0,pi/2),V(1,20,20),0xB9B2A6,stone,Enum.PartType.Cylinder)
G.part(folder,mid*C(0,.3,0)*A(0,0,pi/2),V(1,18,18),0x4A6636,grass,Enum.PartType.Cylinder)
tree(mid*C(0,.6,0),30,i*7+3)
for k,c in ipairs({{-1,-1},{1,-1},{-1,1},{1,1}})do
tree(mid*C(c[1]*w*.32,.1,c[2]*d*.32),24+(i*5+k*3)%8,i*11+k)
end
cell(mid,430,function(m,q)
for k=0,3 do
local f=mid*A(0,k*pi/2,0)
bench(m,f*C(8,.1,-15)*A(0,pi/2,0))bench(m,f*C(-8,.1,-15)*A(0,-pi/2,0))
end
if q>=3 then
for k=1,8 do
local a=k*pi/4
G.part(m,mid*C(6.6*cos(a),1.2,6.6*sin(a)),V(2.6,1.7,2.6),({0xB5485A,0xD9A441,0xE8E2D4,0x7A5AA6})[k%4+1],M.LeafyGrass,Enum.PartType.Ball)
end
end
end)
elseif use=="dealer"then 
P(folder,mid*C(0,-.15,0),w,.6,d,0x8C8A86,M.Slate).CastShadow=false
elseif use=="parking"then
P(folder,mid*C(0,-.15,0),w,.6,d,0x4A4D50,M.Asphalt).CastShadow=false
local long=w>=d
local L,Wd=long and w or d,long and d or w
local f=long and mid or mid*A(0,pi/2,0)
cell(mid,430,function(m,q)
for _,row in ipairs({-1,1})do
for k=0,math.floor((L-12)/12)do
P(m,f*C(-L/2+6+k*12,.165,row*(Wd/2-10)),.32,.03,18,0xD9D3C4)
end
end
for _,c in ipairs({{-1,-1},{1,1}})do
local pole=f*C(c[1]*(L/2-3),0,c[2]*(Wd/2-1.5))
P(m,pole*C(0,10,0),.5,20,.5,0x50545A,steel)
head(P(m,pole*C(0,20,-c[2]*2),1,.3,4.4,0xFFEACD,glow),20)
end
panel(m,f*C(-L/2+3,8,Wd/2-1),5,5,"P",0x184971)
end)
else
local long=w>=d
local L,Wd=math.min((long and w or d)-8,94),math.min((long and d or w)-8,56)
local f=long and mid or mid*A(0,pi/2,0)
P(folder,f*C(0,-.15,0),L+6,.6,Wd+6,0x3E6B72,M.Asphalt).CastShadow=false
cell(mid,430,function(m,q)
P(m,f*C(0,.165,0),L-6,.03,Wd-6,0xB3603C,M.Asphalt)
for _,k in ipairs({-1,1})do
P(m,f*C(0,.2,k*(Wd/2-3)),L-6,.03,.4,white)P(m,f*C(k*(L/2-3),.2,0),.4,.03,Wd-6,white)
P(m,f*C(k*(L/2-12),.2,0),17.6,.03,16,0x3E6B72,M.Asphalt)
local hoop=f*C(k*(L/2-4),0,0)*A(0,k*pi/2,0)
P(m,hoop*C(0,6,1.6),.7,12,.7,charcoal,steel)P(m,hoop*C(0,11.8,.6),.5,.5,2.4,charcoal,steel)
P(m,hoop*C(0,12,-.6),6,3.8,.25,white,M.SmoothPlastic)
G.part(m,hoop*C(0,10.6,-1.9)*A(0,0,pi/2),V(.16,1.9,1.9),0xE2622A,steel,Enum.PartType.Cylinder)
for _,x in ipairs({-1,1})do
P(m,f*C(x*L*.27,5,k*(Wd/2+1)),L*.4,9.6,.12,0x9AA0A4,M.DiamondPlate).Transparency=.72
for p=-1,1 do P(m,f*C(x*L*.27+p*L*.2,5,k*(Wd/2+1)),.3,10,.3,charcoal,steel)end
end
end
P(m,f*C(0,.2,0),.4,.03,Wd-6,white)
bench(m,f*C(0,0,Wd/2-1.4))
end)
end
end
local lot=C(X-863,.18,874)
P(folder,lot*C(0,-.37,0),267,.84,398,0x4A4D50,M.Asphalt,.06)
for j=-5,5 do
P(folder,lot*C(13*j,.11,58),.29,.042,26,0xDFDBBF)
P(folder,lot*C(13*j,.11,-58),.29,.042,26,0xDFDBBF)
end
for side=-1,1,2 do
P(folder,lot*C(side*88,.18,155),.45,.06,73,0xE6BF79)
P(folder,lot*C(side*109,1.54,-17),19,3,282,0x827D73,stone)
for j=-3,3 do tree(lot*C(side*109,3,-18+j*34),27+j,21+j+side)end
end
local cafe=C(X-404,0,962)
cell(cafe,565,function(m,q)
for j=-2,2 do
local t=cafe*C(0,0,14*j)
G.part(m,t*C(0,3.1,0)*A(0,0,pi/2),V(.34,6,6),0xD1BFA1,stone,Enum.PartType.Cylinder)
P(m,t*C(0,1.51,0),.48,3,.48,brass,steel)
for _,d in ipairs({-1,1})do
local chair=t*C(d*4.24,0,0)
P(m,chair*C(0,1.73,0),2.98,.35,3.3,0x885032,M.Wood)
P(m,chair*C(d*1.36,3.17,0),.29,2.86,3.3,0x70432A,M.Wood)
for k=-1,1,2 do P(m,chair*C(0,.88,k*1.35),2.5,1.77,.17,0x453532,steel)end
if q>1 then
G.part(m,t*C(d*1.7,3.76,0)*A(0,0,pi/2),V(.99,1,1),white,stone,Enum.PartType.Cylinder)
end
end
if j%2==0 then
P(m,t*C(0,5,0),.29,10,.29,brass,steel)
for i=0,7 do
P(m,t*A(0,i*pi/4,0)*C(0,9.8,3.03)*A(.27,0,0),4.94,.29,6.65,i%2==1 and 0x81382C or 0xE6CDA4,M.Fabric)
end
end
end
end)
local station=C(X-1328,.16,2009)*A(0,pi/2,0)
cell(station,527,function(m,q)
P(m,station*C(0,.28,0),12,.32,32,charcoal,steel)
for j=-1,1,2 do
local edge=station*C(j*6,0,0)
for k=-7,7 do P(m,edge*C(0,2,k*2),.31,4,.34,0x17483C,steel)end
P(m,edge*C(0,4,0),.64,.64,32,0x15362D,steel)
P(m,edge*C(0,6,-15),.68,12,.68,0x17483C,steel)
G.part(m,edge*C(0,12,-15),V(2.6,2.6,2.6),0x62BB80,glow,Enum.PartType.Ball)
end
panel(m,station*C(0,9,-15),11.7,3.8,"Subway",0x152023,white)
for j=0,12 do P(m,station*C(0,.52-j*.014,-13+j*2),11,.18,1.8,0x4D5256,stone)end
end)
G.capture=nil
progress(.94)
local queue,trash={},{}
local function raise(b)
local q=G.quality or 3
local level=math.clamp(q+(G.density or 3)-3,1,q<3 and 2 or 4)
local m=G.group(nil,"Street")
b.batch={}
G.capture,G.batch=space,b.batch
G.solid=true
b.build(m,level)
if b.lots and q>=3 then infill(m,b,math.min(q,level))end
G.solid=false
b.kit=kit~=nil
G.capture,G.batch=nil,nil
b.level=level b.q=q b.spray=G.leafMesh~=nil m.Parent=folder b.m=m
end
function G.pump()
local t=os.clock()
while os.clock()-t<.0018 do
local b=table.remove(queue)
if b then if not b.m then raise(b)end
else
local old=table.remove(trash)
if not old then return end
old:Destroy()
end
end
end
return function(x,z,initial,ax,az)
local q=G.quality or 3
ax,az=ax or x,az or z
waves(x,z,q)
local shelf=q>=3 and not kit and replicated:FindFirstChild("MidtownKit")
if shelf and not kit and#shelf:GetChildren()>=math.max(1,shelf:GetAttribute("Modules")or#kitNames)then kit=shelf end
if q>=3 and not G.requested and G.prepareLeaves then
if not NY.treeWait then NY.treeWait=os.clock()end
if os.clock()-NY.treeWait>12 then G.prepareLeaves()end
end
if q>1 and abs(x-X+1380)<690 and abs(z-1850)<940 then
broadway(q)
end
local phase=math.floor(os.clock())%24
for i,row in ipairs(signals)do
local stage=(phase+row.phase)%24
local lit=stage<10 and 3 or stage<12 and 2 or 1
if row.lit~=lit then
row.lit=lit
for j=1,3 do
row[j].Color=G.color(j==lit and({0xFF5234,0xFFBC42,0x57DE99})[j]or charcoal)
row[j].Material=j==lit and glow or steel
end
end
end
local neon=G.mode==8
local wet=(G.mode==6 or neon)and q>=2
local state=wet and(neon and "neon"or "rain")or "dry"
if roads.wet~=state then
updatePools(wet)
roads.wet=state
local variant=neon and G.wetVariant or ""
for _,part in ipairs(roads)do
part.Material=(wet and variant=="")and M.SmoothPlastic or M.Asphalt
part.MaterialVariant=wet and variant or ""
part.Reflectance=wet and(variant~=""and .06 or .25)or .054
part.Color=G.color(wet and(neon and 0x3A3F47 or 0x484F56)or asphalt)
end
end
if G.night then G.night.update(x,z)end
local level=math.clamp(q+(G.density or 3)-3,1,q<3 and 2 or 4)
local range=({.55,.72,.95,1.19})[q]*(.25+.25*(G.range or 3))
local candidates={}
local refresh=initial and 80 or 3
for _,b in ipairs(cells)do
local dist=math.min((x-b.x)^2+(z-b.z)^2,(ax-b.x)^2+(az-b.z)^2)
local radius=b.range*range
if b.m and kit and not b.kit and q>=3 and dist<radius^2 and refresh>0 and
(b.lots or b.range==870 or b.range==727 or b.range==980 or b.range==550 or b.range==625)then
space.clear(b.batch)b.m:Destroy()b.m=nil
refresh-=1
end
if b.m and(b.q~=q or b.level~=level or b.spray~=(G.leafMesh~=nil))then space.clear(b.batch)b.m:Destroy()b.m=nil end
if dist<radius^2 and not b.m then
b.distance=dist candidates[#candidates+1]=b
elseif b.m and dist>(radius+160)^2 then
space.clear(b.batch)
if initial then b.m:Destroy()else trash[#trash+1]=b.m end
b.m=nil
end
end
if initial then
table.sort(candidates,function(a,b)return a.distance<b.distance end)
for i=1,math.min(130,#candidates)do raise(candidates[i])end
queue={}
else
table.sort(candidates,function(a,b)return a.distance>b.distance end)
queue=candidates
end
if q>=3 and G.effects then
for part,cf in pairs(G.sway)do
if not part.Parent then G.sway[part]=nil
elseif(cf.Position.X-x)^2+(cf.Position.Z-z)^2<230^2 then
part.CFrame=cf*A(0,0,.026*sin(os.clock()*1.7+cf.Position.X*.12))
end
end
end
local active=0
local lit=G.lightsOn==true
for i=#lights,1,-1 do
local item=lights[i]
if not item[1].Parent then table.remove(lights,i)else
local p=item[2]
local show=lit and G.effects~=false and active<(q-1)*(G.mode==8 and 9 or 5)and(p.X-x)^2+(p.Z-z)^2<(G.mode==8 and 170 or 130)^2
if show then active=active+1 end
item[1].Enabled=show
end
end
local cap=lit and G.effects~=false and({6,10,16,24})[q]or 0
local reach=(G.mode==8 and 190 or 140)^2
local shown=0
for i=#heads,1,-1 do
local item=heads[i]
if not item[1].Parent then
if item[3]then item[3][1]:Destroy()item[3][2]:Destroy()end
table.remove(heads,i)
else
local p=item[2]
local show=shown<cap and(p.X-x)^2+(p.Z-z)^2<reach
if show then shown+=1 end
if show or item[3]then cone(item,show)end
end
end
end
end
return NY

end)() end
MODS.Shell=function(game,script,require) return (function()

local Shell={}
local V,C=Vector3.new,CFrame.new
local abs,min,max,sqrt,cos,pi=math.abs,math.min,math.max,math.sqrt,math.cos,math.pi
local smooth=Enum.Material.SmoothPlastic
local function mix(a,b,u)return a+(b-a)*u end
local function slope(a,b)
if a*b<=0 then return 0 end
return 2*a*b/(a+b)
end
function Shell.section(path,z)
for i=2,#path do
local a,b=path[i-1],path[i]
if z<=b[1]then
local l,r=path[i-2],path[i+1]
local h=b[1]-a[1]
local t=math.clamp((z-a[1])/h,0,1)
local function f(k)
local m=(b[k]-a[k])/h
local dl=l and slope((a[k]-l[k])/(a[1]-l[1]),m)or m
local dr=r and slope(m,(r[k]-b[k])/(r[1]-b[1]))or m
local tt=t*t
return mix(a[k],b[k],tt*(3-2*t))+h*t*(1-t)*(dl*(1-t)-dr*t)
end
return f(2),f(3),a[4]and f(4)or nil
end
end
local last=path[#path]
return last[2],last[3],last[4]
end
local function indexed(G,owner,name,paint,reflect,alpha)
local f={points={},faces={},keys={},base={},normals={},paint=paint,alpha=alpha,reflect=reflect}
f.group=G.group(owner,name)
function f:id(p)
local key=string.format("%.4f/%.4f/%.4f",p.X+.00001,p.Y+.00001,p.Z+.00001)
local index=self.keys[key]
if not index then
index=#self.base+1
self.base[index]=p
self.keys[key]=index
self.normals[index]=V()
end
return index
end
function f:add(a,b,c,out)
local n=(b-a):Cross(c-a)
if n.Magnitude<.00002 then return end
if n:Dot(out)<0 then b,c=c,b n=-n end
local i,j,k=self:id(a),self:id(b),self:id(c)
local normal=n.Unit
self.normals[i]=self.normals[i]+normal
self.normals[j]=self.normals[j]+normal
self.normals[k]=self.normals[k]+normal
table.insert(self.faces,{i,j,k,pair={}})
end
function f:quad(a,b,c,d,out)
self:add(a,b,c,out)
self:add(c,d,a,out)
end
function f:update(frame,v,D)
local moved=0
if self.mesh then
for i,p in ipairs(self.hi)do
local q=v and V(D.shape(v,p.X,p.Y,p.Z))or p
self.mesh:SetPosition(self.vert[i],q-self.center)
if(q-p).Magnitude>.01 then moved=moved+1 end
end
else
local dirty={}
for i,p in ipairs(self.base)do
local q=v and V(D.shape(v,p.X,p.Y,p.Z))or p
if not self.points[i]or(self.points[i]-q).Magnitude>.0003 then
self.points[i]=q
dirty[i]=true
moved=moved+1
end
end
for _,t in ipairs(self.faces)do
if dirty[t[1]]or dirty[t[2]]or dirty[t[3]]then
G.tri(self.group,self.points[t[1]],self.points[t[2]],self.points[t[3]],self.paint,smooth,
self.alpha,self.reflect,.013,t.pair,frame)
end
end
end
return moved
end
return f
end
local function smoothBody(surface,assets,owner,alive)
local mesh=assets:CreateEditableMesh()
if not mesh then return false end
local points,indices,normalIds,done,mid={},{},{},{},{}
local function add(p)
local i=#points+1
points[i]=p
return i
end
local lo,hi=V(99,99,99),V(-99,-99,-99)
for _,p in ipairs(surface.base)do
add(p)
lo=V(min(lo.X,p.X),min(lo.Y,p.Y),min(lo.Z,p.Z))
hi=V(max(hi.X,p.X),max(hi.Y,p.Y),max(hi.Z,p.Z))
end
local center=(lo+hi)*.5
local function midpoint(a,b)
local key=min(a,b)*100000+max(a,b)
if mid[key]then return mid[key]end
local A,B=points[a],points[b]
local n,m=surface.normals[a],surface.normals[b]
local p=(A+B)*.5
if n.Magnitude>.01 and m.Magnitude>.01 then
n,m=n.Unit,m.Unit
local k=B-A
if n:Dot(m)>.4 then p=p+(m*k:Dot(m)-n*k:Dot(n))*.108 end
end
mid[key]=add(p)
return mid[key]
end
for _,t in ipairs(surface.faces)do
local a,b,c=t[1],t[2],t[3]
local d,e,f=midpoint(a,b),midpoint(b,c),midpoint(c,a)
table.insert(done,{a,d,f})table.insert(done,{d,b,e})
table.insert(done,{f,e,c})table.insert(done,{d,e,f})
end
for i,p in ipairs(points)do
indices[i]=mesh:AddVertex(p-center)
normalIds[i]=mesh:AddNormal()
end
for _,tri in ipairs(done)do
local a,b,c=tri[1],tri[2],tri[3]
local face=mesh:AddTriangle(indices[a],indices[b],indices[c])
mesh:SetFaceNormals(face,{normalIds[a],normalIds[b],normalIds[c]})
end
local part=assets:CreateMeshPartAsync(Content.fromObject(mesh))
if not alive()then part:Destroy()mesh:Destroy()return false end
part.Name="Coachwork"
part.Anchored=true
part.CanCollide=false
part.CanTouch=false
part.CanQuery=false
part.Color=surface.paint
part.Reflectance=surface.reflect
part.Material=smooth
part.CFrame=owner.PrimaryPart.CFrame*C(center)
part.Parent=owner
surface.mesh,surface.vert,surface.hi,surface.center=mesh,indices,points,center
surface.group:Destroy()
surface.faces={}surface.keys={}surface.points={}
return true
end
function Shell.build(G,rig,s,color)
local owner=rig.body
local coat=indexed(G,owner,"Enamel",color,.125)
local canopy=indexed(G,owner,"Canopy",color,.14)
local glass={}
for i=1,4 do glass[i]=indexed(G,owner,"Window"..i,0x102032,.32,.21)end
local patches={coat,canopy,glass[1],glass[2],glass[3],glass[4]}
local dark,bright=0x0B131C,0x8E9BA6
local nord=s.name=="NORD"
local function line(a,b,w,c,h)
return G.line(owner,a,b,w,c,nil,h)
end
local function hull(z)return Shell.section(s.hull,z)end
local first,last=s.hull[1][1],s.hull[#s.hull][1]
local rad=s.rad+(nord and .238 or .141)
local function top(z,q)
local w,h,b=hull(z)
local shoulder=b+.067
local arch=math.clamp(1-abs(abs(z)-s.axle)/(rad+.43),0,1)
local offset=arch*.058
return{V(0,h+.067,z),V(q*w*.476,.79*h+.21*b+.034,z),
V(q*w*.759,.31*h+.69*b+.035+offset,z),V(q*w*.884,shoulder+offset,z),
V(q*w*.959,shoulder-.071+offset,z),V(q*w,b-.17+offset,z)}
end
local stations={}
local function append(z)stations[#stations+1]=z end
local function span(a,b,n)
for i=0,n-1 do append(mix(a,b,i/n))end
end
local economy=(G.quality or 3)<=2
local arcs=economy and 7 or 11
span(first,-s.axle-rad-.079,economy and 2 or 4)
for _,axle in ipairs({-s.axle,s.axle})do
append(axle-rad-.079)
for i=0,arcs do append(axle-rad*cos(pi*i/arcs))end
if axle<0 then span(axle+rad+.079,s.axle-rad-.079,economy and 4 or 6)
else span(axle+rad+.079,last,economy and 2 or 4)end
end
append(last)
local function hem(z,q)
local w,_,b=hull(z)
local dist=abs(abs(z)-s.axle)
local y=s.belly
local inside=dist<=rad+.0001
if inside then y=s.rad+sqrt(max(0,rad*rad-dist*dist))end
local arch=dist<=rad+.081
local flared=w+(arch and .089 or -.189)
local bottom=V(q*flared,y,z)
local mid=V(q*(arch and(w+.069)or(w-.016+.066*cos(z*.98))),mix(y,b-.17,.47),z)
return mid,bottom,arch
end
local function strip(a,b,n)
for i=2,#a do coat:quad(a[i-1],a[i],b[i],b[i-1],n)end
end
for _,q in ipairs({-1,1})do
local prior,before,lip,pastArch
local side=V(q,0,0)
for _,z in ipairs(stations)do
local row=top(z,q)
local a,b,arch=hem(z,q)
if prior then
strip(prior,row,V(q*.71,1,0))
coat:quad(prior[6],row[6],a,before,side)
coat:quad(before,a,b,lip,side)
if arch and pastArch then
line(lip+side*.027,b+side*.027,nord and .213 or .073,nord and dark or color)
local inset=V(q*.412,.013,0)
G.quad(owner,lip,b,b-inset,lip-inset,dark,smooth)
else
line(lip,b,.151,dark,.124)
end
end
prior,before,lip,pastArch=row,a,b,arch
end
for _,z in ipairs({first,last})do
local forward=z<0
local normal=V(0,0,forward and -1 or 1)
local a=top(z,q)
local w,h,b=hull(z)
local B,H={},{}
for i,p in ipairs(a)do
local r=abs(p.X)/w
local depth=(forward and .034 or .032)*(1-r*r)
local station=z+normal.Z*depth
B[i]=V(p.X*(1-.055*r*r),s.belly+.055,station-normal.Z*.09)
H[i]=V(p.X*(1-.021*r*r),mix(s.belly,p.Y,.61),station)
end
strip(a,H,normal)
strip(H,B,normal)
end
local old,prev,base
for index=1,#s.roof-1 do
local left,right=s.roof[index],s.roof[index+1]
local n=index==4 and 3 or 2
for j=(index==1 and 0 or 1),n do
local z=mix(left[1],right[1],j/n)
local h,w=Shell.section(s.roof,z)
local x,_,b=hull(z)
local height=max(h,b+.025)
local a=V(q*w,height,z)
local c=V(q*x*.916,b+.018,z)
local bow=(index<3 and -1 or index>5 and 1 or 0)*.166
local mid=V(0,height+.163,z+bow)
local quarter=V(q*w*.665,height+.111,z+bow*.54)
if index==1 and j==0 or index==#s.roof-1 and j==n then
local _,crown=hull(z+bow)
mid=V(0,crown+.069,z+bow)
quarter=V(q*w*.665,crown*.80+b*.20+.052,z+bow*.54)
a=V(q*w,b+.046,z)
line(mid,quarter,.061,dark)
line(quarter,a,.061,dark)
end
local upper={mid,quarter,a}
if old then
local roof=index>=3 and index<=5
local mat=roof and canopy or glass[index<3 and 1 or 4]
local normal=V(0,1,roof and 0 or index<3 and -1 or 1)
for k=2,3 do mat:quad(old[k-1],old[k],upper[k],upper[k-1],normal)end
local b0=prev:Lerp(base,.56)+V(q*.058,0,0)
local b1=a:Lerp(c,.56)+V(q*.058,0,0)
local target=glass[q<0 and 2 or 3]
target:quad(prev,a,b1,b0,side)
target:quad(b0,b1,c,base,side)
line(prev,a,.108,color)
line(base,c,.066,s.name=="LYNX"and bright or dark)
if j==n and(index==2 or index==5 or index==6)then
line(a,b1,index==5 and .231 or .115,index==6 and color or dark)
line(b1,c,index==5 and .231 or .115,index==6 and color or dark)
end
if j==n and(index==2 or index==5)then
line(a,quarter,.112,color)
line(quarter,mid,.112,color)
end
end
old,prev,base=upper,a,c
end
end
end
local surface={fields=patches,windows=glass,broken={},active=true,inside=false}
for _,patch in ipairs(patches)do
patch:update(C())
patch.keys={}
end
function surface:camera(inside)
if self.inside==inside then return end
self.inside=inside
for i,window in ipairs(glass)do
if not self.broken[i]then
for _,p in ipairs(window.group:GetChildren())do p.LocalTransparencyModifier=inside and 1 or 0 end
end
end
end
function surface:apply(v,D)
self.struck=true
local frame=owner.PrimaryPart.CFrame
local moved=0
local cracks={v.front,v.damage[3],v.damage[4],v.rear}
for j,patch in ipairs(patches)do
local k=j-2
if cracks[k]and cracks[k]>(k==1 and .71 or .52)and not self.broken[k]then
self.broken[k]=true
patch.group:Destroy()
elseif not self.broken[k]then
moved=moved+patch:update(frame,v,D)
end
end
return moved
end
function surface:polish()
if Shell.blocked then return end
local function alive()return self.active and not self.struck and owner.Parent~=nil end
task.spawn(function()
local ok=pcall(function()
local assets=game:GetService("AssetService")
if not alive()then return end
if smoothBody(coat,assets,owner,alive)and alive()then smoothBody(canopy,assets,owner,alive)end
end)
if not ok then Shell.blocked=true end
end)
end
function surface:release()
self.active=false
for _,patch in ipairs(patches)do
if patch.mesh then patch.mesh:Destroy()end
end
end
return surface
end
return Shell

end)() end
MODS.Wreck=function(game,script,require) return (function()
local FX={}
local C,A,V=CFrame.new,CFrame.Angles,Vector3.new
function FX.new(G,R,parent)
local f={pieces={},folder=G.group(parent,"Debris")}
local rng=Random.new(118)
local function rand(a,b)return rng:NextNumber(a,b)end
function f:clear()
self.pieces={}
self.folder:ClearAllChildren()
end
function f:test(D)
local wall=G.group(self.folder,"Barrier")
for j=-6,6 do
local t=C(j*5.5,2.4,D.wallZ-1.6)
G.part(wall,t,V(5.47,4.8,3.2),0xCFD2CC,Enum.Material.Concrete)
G.part(wall,t*C(0,0,1.63),V(5.48,2.6,.12),0xFFB32A)
G.part(wall,t*C(0,0,1.72)*A(0,0,-.52),V(2.36,3.08,.12),0x17202C)
end
for j=1,3 do
for _,q in ipairs({-1,1})do
local p=G.part(self.folder,C(q*31,3,D.wallZ+j*100),V(7,4,.36),0x141E27)
G.sign(p,tostring(j*28).." м",0xFFDB99,Enum.NormalId.Back,240)
end
end
end
function f:strike(rig,v,D)
local hit=v.hit
local frame=rig.body.PrimaryPart.CFrame
if v.crashComplete then
local w=self.folder:FindFirstChild("Barrier")
if w then w:Destroy()end
end
local function fling(m,center,kind)
if#self.pieces>=10+G.quality*6 then m:Destroy()return end
m.Parent=self.folder
local p=m.PrimaryPart.CFrame*C(center)
local small=kind=="spark"or kind=="glass"
local r=small and 1 or .59
local speed=frame:VectorToWorldSpace(V(rand(-26,26),rand(7,31),rand(-34,16))*r*(hit.force+.33))
local heading=hit.heading or v.yaw
local carry=math.clamp(hit.incident or 0,-44,168)*(kind=="wheel"and .68 or small and .08 or .31)
speed=speed+V(math.sin(heading)*carry,0,-math.cos(heading)*carry)
table.insert(self.pieces,{rolling=kind=="wheel",m=m,t=p,center=C(-center),vel=speed,spin=rand(5,13),life=small and rand(.18,.83)or 8,
age=0,floor=kind=="wheel"and 1.07 or small and .05 or .36})
end
rig:crush(v,D,fling)
local contact=V(D.shape(v,hit.x*3.48,1.36,-hit.f*7.9))
for j=1,math.floor((G.effects==false and 0 or 6+G.quality*4)*hit.force)do
local m=G.root(nil,"Flake")
local spark=j%3~=2
local scale=spark and V(.052,.049,rand(.48,1.7))or V(.12,.21,.34)
local cf=frame*C(contact)*A(rand(-2,2),rand(-2,2),0)
m.PrimaryPart.CFrame=cf
G.part(m,cf,scale,spark and 0xFFB741 or 0xB4D3D7,spark and Enum.Material.Neon or Enum.Material.Metal,"W")
fling(m,V(),spark and "spark"or "glass")
end
if not rig.skin.fields.Hood_Paint and hit.side and(rig.scuffs or 0)<6 then
rig.scuffs=(rig.scuffs or 0)+1
for k=1,3 do
local prev
for j=-6,6 do
local z=j*.46
local p=V(D.shape(v,(hit.x<0 and -1 or 1)*3.58,1.3+.19*k+j*.024+rand(-.03,.03),z))
if prev then G.line(rig.body,frame*prev,frame*p,.032,k==2 and 0xB9AA95 or 0x362F30,Enum.Material.Metal)end
prev=p
end
end
end
if not rig.plume then
local a=Instance.new("Attachment")
a.Parent=rig.body.PrimaryPart
local e=Instance.new("ParticleEmitter")
e.Texture="rbxasset://textures/particles/smoke_main.dds"
e.Size=NumberSequence.new(1.13,3.12)
e.Transparency=NumberSequence.new(.61,1)
e.Lifetime=NumberRange.new(1,2.2)
e.Color=ColorSequence.new(G.color(0x788087))
e.Speed=NumberRange.new(3,8)
e.Rate=0 e.Parent=a rig.plume=e
end
rig.plume.Parent.Position=contact
rig.plume:Emit(math.ceil(8*hit.force))
if v.heat>.55 then
rig.plume.Parent.Position=V(0,1.97,v.front>v.rear and -6.79 or 5.2)
rig.plume.Rate=G.effects==false and 0 or math.floor(2+G.quality*2*v.heat)
end
end
function f:tick(dt)
for i=#self.pieces,1,-1 do
local p=self.pieces[i]
p.age=p.age+dt
if p.age>p.life then
p.m:Destroy()table.remove(self.pieces,i)
elseif p.age<(p.rolling and 7 or 3.6)then
p.vel=p.vel-V(0,64*dt,0)
local t=p.t+p.vel*dt
local a=t.Position
local e,_,along=R.near(a.X,a.Z)
local floor=R.space and R.space.sample(a.X,a.Z)+p.floor or e and e.a.y+e.grade*along+p.floor or -60
if a.Y<floor then
t=t+V(0,floor-a.Y,0)
local slide=math.exp(-dt*(p.rolling and .65 or 11))
p.vel=V(p.vel.X*slide,math.abs(p.vel.Y)*(p.rolling and .42 or .25),p.vel.Z*slide)
p.spin=p.rolling and -p.vel.Magnitude/1.26 or p.spin*.53
end
p.t=t*A(dt*p.spin,(p.rolling and .008 or .44)*dt*p.spin,0)
p.m:PivotTo(p.t*p.center)
end
end
end
return f
end
return FX

end)() end
MODS.Scenery=function(game,script,require) return (function()
local World={}
local V,C,A=Vector3.new,CFrame.new,CFrame.Angles
local M=Enum.Material
local neon,steel,cement,stone,grass=M.Neon,M.Metal,M.Concrete,M.Slate,M.Grass
local pi,sin,cos,abs=math.pi,math.sin,math.cos,math.abs
local ink,edge,gold,ice,white,rose=0x233349,0x86929F,0xFFB343,0x5FF0FF,0xFFE9C0,0xFF5257
local function lit(p,color,range,power)
local l=Instance.new("PointLight")
l.Color=p.Color
l.Brightness=power
l.Range=range
l.Parent=p
end
function World.build(G,R,folders,progress)
local random=Random.new(395)
local function rand(a,b)return random:NextNumber(a,b)end
local function pick(t)return t[random:NextInteger(1,#t)]end
local city,coast,alps=folders[1],folders[2],folders[3]
local blocks={}
local function cluster(parent,x,z,range)
local m=G.group(nil,"Detail")
table.insert(blocks,{model=m,parent=parent,x=x,z=z,d=range*range,active=false})
return m
end
local count=0
local function yieldStep(n)
if G.count-count>470 then
count=G.count
progress(n)
task.wait()
end
end
local function block(m,cf,w,h,l,c,mat,refl)
return G.part(m,cf,V(w,h,l),c,mat,nil,nil,refl)
end
local function line(m,a,b,w,c,mat,h)
return G.line(m,a,b,w,c,mat,h)
end
local function panel(m,cf,w,h,text,color,bg)
local p=block(m,cf,w,h,.49,bg or 0x112A3A)
G.sign(p,text,color,nil,math.floor(150*w/h))
block(m,cf*C(0,-h*.5,0),w,.17,.64,color,neon)
end
local function pine(m,v,s)
G.tree(m,C(v),31*s,math.floor(v.X+v.Z),1)
end
local function lamp(m,p,q)
local pole=p*C(q*35,0,0)
block(m,pole*C(0,10,0),.39,20,.39,ink,steel)
line(m,pole*V(0,19.5,0),pole*V(-q*6,22,0),.32,edge,steel)
local bulb=block(m,pole*C(-q*6.32,21.8,0),3.7,.28,1.3,white,neon)
lit(bulb,white,39,1.15)
end
for i=-2,2 do
for j=-2,1 do
block(coast,C(1040+i*2030,-32,240+j*2030),2031,6,2031,0x27657A,M.SmoothPlastic,.32)
end
end
pcall(function()
local water=workspace.Terrain
water.WaterColor=G.color(0x235975)
water.WaterReflectance=.47
water.WaterTransparency=.24
water.WaterWaveSize=.23
water.WaterWaveSpeed=9
for i=-1,1 do
for j=-1,1 do water:FillBlock(C(1536*i,-24,1536*j-340),V(1536,12,1536),M.Water)end
task.wait()
end
end)
local function peak(x,z,r,h,snow)
local tip=V(x+rand(-.22,.22)*r,h,z+.19*r)
local foot,band={},{}
for j=1,7 do
local a=j*2*pi/7
foot[j]=V(x+cos(a)*r,-70,z+sin(a)*r)
band[j]=foot[j]:Lerp(tip,rand(.61,.86))
end
for j=1,7 do
local k=j%7+1
local shade=pick({0x465964,0x506671,0x344D56,0x64737D,0x4C6566})
if snow then
G.quad(alps,foot[j],foot[k],band[k],band[j],shade,stone,nil,nil,2)
G.tri(alps,band[j],band[k],tip,0xE2E9EC,M.Snow,nil,nil,2)
else
G.tri(alps,foot[j],foot[k],tip,shade,stone,nil,nil,2)
end
end
end
for j=-3,6 do
peak(j*910,-4560,rand(790,1210),rand(590,1290),j>0)
peak(j*950,3940,1100,rand(375,785),false)
yieldStep(.08)
end
for j=-4,3 do
peak(5690,j*1000,rand(820,1040),rand(850,1380),true)
peak(-3830,j*1000,1060,rand(362,745),false)
yieldStep(.12)
end
peak(3030,-910,451,1011,true)
peak(1650,-1570,798,759,false)
peak(2820,1044,273,531,false)
block(city,C(0,-14.008,960),2004,28,2004,0x394251,M.Asphalt,.1)
local signs={"MISTRAL","AVENUE 05","HARBOR","AURORA","VELA","ORBIT","SORA","CINEMA","PIER 12"}
local tones={0x344D66,0x477084,0x23374A,0x375369,0x424F62,0x234156}
local lampColors={0xFFA959,0x78ECFF,0xFAE0AB,0xFF5863,0xF5F1DD}
local function tower(m,base,w,d,h,order)
local facade=pick(tones)
local sign=pick(lampColors)
local floorColor=pick({0x84949E,0x546577,0x44576C,0x8B8586})
local cf=base*C(0,h*.5,0)
block(city,cf,w,h,d,facade,M.SmoothPlastic,.23)
block(city,base*C(0,h,0),w+2,3,d+2,ink,cement)
block(city,base*C(0,h+6,0),w*.61,11,d*.69,floorColor,cement)
local style=order%4
if style==1 or style==3 then
for q=-1,1,2 do
block(city,cf*C(q*(w*.5-.8),1,0),3.3,h+4,d+1.6,floorColor,steel)
block(city,cf*C(q*(w*.5+.97),1,d*.46),.41,h+3,.92,sign,neon)
end
end
if style==2 then
block(city,base*C(0,h+20,0),w*.73,38,d*.72,facade,steel)
block(city,base*C(0,h+40,0),w*.74,.9,d*.73,ice,neon)
end
if h>255 then
block(city,base*C(0,h+43,0),1.4,87,1.4,edge,steel)
block(city,base*C(0,h+87,0),2.6,2.4,2.6,rose,neon)
end
for j=1,math.floor((h-8)/16)do
block(m,base*C(0,j*16,0),w+.72,style==1 and 2.26 or 1.16,d+.72,floorColor,cement)
if(j+order)%3~=0 then
local side=j%2==0 and 1 or -1
local p=base*C(w*.17*side,j*16+6,-d*.5-.08)
block(m,p,w*rand(.10,.51),rand(1.7,3.8),.54,pick({0xA1B3B7,0xEBC992,0x669AAA}),neon)
block(m,base*C(w*.5+.15,j*16+5,side*d*.218),.56,2,d*.31,0xA39A7B,neon)
end
end
for j=-2,2 do
block(m,cf*C(w*j/5,0,0),.96,h,d+1.32,ink,steel)
block(m,cf*C(0,0,d*j/5),w+1.32,h,.83,ink,steel)
end
block(m,base*C(0,11,-d*.5),w+6,1.44,12,ink,steel)
block(m,base*C(0,10.43,-d*.5-5.31),w+6,.31,.83,sign,neon)
if order%3==1 then panel(m,base*C(0,19,-d*.5-1.11),w*.72,10,pick(signs),sign)end
if order%4==0 then panel(m,base*C(0,h-11,-d*.5-1.21),w*.81,13,pick(signs),sign)end
end
for i=0,3 do for j=0,3 do
local x,z=i*480-720,j*480+240
local m=cluster(city,x,z,1250)
block(city,C(x,-.51,z),408,2.05,408,0x8A8F96,cement)
block(city,C(x,-17,z),406,33,406,0x38414E,stone)
local plaza=i==0 and j==2 or i==3 and j==0
if plaza then
block(city,C(x,.37,z),382,.79,382,0x4B7B59,grass)
for k=1,37 do pine(m,V(x+rand(-168,168),0,z+rand(-166,166)),rand(.74,1.71))end
else
local n=0
for _,a in ipairs({-1,1})do for _,b in ipairs({-1,1})do
local order=i*19+j*4+n
local h=rand(63,224)+(math.abs(x)<430 and rand(44,194)or 0)
local width,depth=rand(103,159),rand(97,152)
local cf=C(x+108*a,0,z+108*b)*A(0,(b==1 and pi or 0)+((n==2 or n==1)and pi*.5 or 0),0)
tower(m,cf,width,depth,h,order)
n=n+1
end end
for k=1,4 do pine(m,V(x+rand(-13,13),0,z+(k-2.5)*83),1.4)end
end
for _,q in ipairs({-1,1})do
local signal=C(x+q*194,0,z-194)
block(m,signal*C(0,6,0),.58,13,.58,ink,steel)
block(m,signal*C(0,12,0),1.89,5,1.43,ink)
for k=1,3 do block(m,signal*C(0,9.43+k*1.29,0),1,1,1.56,k==(i%2==1 and 1 or 3)and(k==1 and 0x41FF9B or rose)or 0x222836,k==(i%2==1 and 1 or 3)and neon or steel)end
end
yieldStep(.14+(i*4+j)*.016)
end end
for j,e in ipairs(R.town)do
local a=e.a
local cf=C(a.x,0,a.z)*A(0,-math.atan2(e.dx,-e.dz),0)
local m=cluster(city,a.x+240*e.dx,a.z+240*e.dz,935)
for _,q in ipairs({-1,1})do
block(m,cf*C(.57*q,.015,-240),.36,.063,408,0xE2A936)
block(m,cf*C(q*33,.012,-240),.54,.063,399,0xDBDFE4)
for k=1,10 do block(m,cf*C(q*16,.02,-(20+40*k)),.51,.065,17,0xCCD4D8)end
for k=1,2 do lamp(m,cf*C(0,0,-(k*148+42*q)),q)end
for k=1,5 do block(m,cf*C(q*(k*6-3),.038,-41),3.26,.069,8,0xD6DBDF)end
end
yieldStep(.40+j*.002)
end
for _,q in ipairs({-1,1})do
for a=-1,1,2 do
block(city,C(a*516,1,960+q*997),960,2.29,2.3,edge,cement)
if q==1 then block(city,C(997,1,960+a*516),2.3,2.29,960,edge,cement)end
end
end
block(city,C(-997,1,1015),2,2.26,1958,edge,cement)
block(city,C(-979,1,-37),39,2.3,2.4,edge,cement)
for _,q in ipairs({-1,1})do
for n=1,10 do
local x,z=q*997,96+(n-1)*188
if math.abs(z-960)>67 then
block(city,C(x,7,z),.94,14,.91,edge,steel)
block(city,C(x,14,z),1.06,2.6,1.06,gold,neon)
end
end
end
local dock=C(-574,92,-97)
block(city,C(-574,-12,-94),303,23,149,edge,cement)
for j=1,32 do
local a,b=j*pi/16,(j+1)*pi/16
local p,q=dock*V(cos(a)*87,sin(a)*87,0),dock*V(cos(b)*87,sin(b)*87,0)
line(city,p,q,1.42,ice,neon)
if j%2==0 then
line(city,dock.Position,p,.76,edge,steel)
block(city,C(p),6.5,6.32,6,rose,neon)
end
end
for _,q in ipairs({-1,1})do line(city,dock*V(q*44,-92,0),dock.Position,4.52,edge,steel)end
for key,route in ipairs({R.roads[1],R.roads[2]})do
local detail
for j,e in ipairs(route.segs)do
local a,b=e.a,e.b
local bridge=key==1 and e.s<2110
local parent=bridge and coast or alps
local w=e.w
local function offset(p,n,y)return V(p.x-p.fz*n,p.y+y,p.z+p.fx*n)end
local p1,p2=offset(a,0,0),offset(b,0,0)
local cf=CFrame.lookAt((p1+p2)*.5,p2)
local bend=math.abs(a.fx*b.fz-b.fx*a.fz)
local ext=.28+w*bend*1.42
local len=(p2-p1).Magnitude
if(j-1)%8==0 or not detail then detail=cluster(parent,a.x,a.z,1330)end
block(parent,cf*C(0,-1.62,0),w*2+1,3.24,len+ext,0x363E4D,M.Asphalt,.064)
line(detail,offset(a,0,.065),offset(b,0,.065),.56,0xF8BA51,nil,.066)
local tunnel=key==1 and j>=244 and j<=253
for _,q in ipairs({-1,1})do
local outside=q*(w-.63)
local railColor=bridge and 0xB6C7CD or 0x798692
line(detail,offset(a,q*(w-2.46),.061),offset(b,q*(w-2.46),.061),.46,0xE3E4DF,nil,.079)
if w>30 then
for k=1,math.ceil(len/43)do
local v=(k-.5)/math.ceil(len/43)
block(detail,cf*C(q*w*.476,.064,len*(v-.5)),.434,.083,math.min(len*.41,17),0xD8DEE8)
end
end
local ra,rb=offset(a,outside,1.14),offset(b,outside,1.14)
if j==1 then ra=ra:Lerp(rb,math.min(1,36/e.len))end
if j==#route.segs then rb=rb:Lerp(ra,math.min(1,36/e.len))end
line(detail,ra,rb,1.04,railColor,steel,2.33)
if bridge then
line(detail,ra+V(0,1.28,0),rb+V(0,1.28,0),.59,ice,neon,.26)
lamp(detail,cf,q)
else
block(detail,C(offset(a,outside,2.37)),.554,.627,.849,q>0 and white or rose,neon)
if j%6==0 and not tunnel and bend>.09 then
local post=C(offset(a,outside,5))*A(0,-math.atan2(e.dx,-e.dz)+(q==1 and pi or 0),0)
panel(detail,post,8,4,a.fx*b.fz-b.fx*a.fz>0 and "› › ›"or "‹ ‹ ‹",gold)
end
end
if tunnel then
line(detail,offset(a,q*(w+1.2),11),offset(b,q*(w+1.2),11),4,0x4E5965,cement,26)
line(detail,offset(a,q*(w-1.35),5.4),offset(b,q*(w-1.35),5.4),.45,gold,neon,.4)
end
end
if tunnel then
block(detail,cf*C(0,24,0),2*w+8,4,len+ext+2,0x3D4452,cement)
local beam=block(detail,cf*C(0,21.94,0),37,.27,1.4,white,neon)
lit(beam,white,45,2)
end
if not bridge then
local terrain=key==2 and 0x466857 or 0x53604F
block(parent,cf*C(0,-5,0),2*w+32,8,len+ext+4,terrain,grass)
local high=math.max(19,a.y+59)
block(parent,C(cf.Position)*A(0,-math.atan2(e.dx,-e.dz),0)*C(0,-high*.5-6,0),2*w+29,high,len+ext+4,0x47535B,stone)
if j%2==0 then
for _,q in ipairs({-1,1})do
local highSide=(q==1)==(math.floor(e.s/1430)%2==0)
local rr=rand(56,99)
local ht=highSide and rand(28,114)or rand(7,30)
local point=offset(a,q*(w+rr*.74+13),-ht*.73)
if j>=4 and j<#route.segs-3 then
local yaw=math.atan2(a.fx,-a.fz)
local column=math.max(52,a.y+45)
block(parent,C(offset(a,q*(w+58),-column*.5-10))*A(0,-yaw,0),114,column,139,0x40534E,stone)
end
if j>2 and j<#route.segs-3 then
G.part(parent,C(point)*A(.21,j,0),V(rr*1.62,ht*2.35,rr*1.62),pick({0x485746,0x435A4A,0x526359,0x566367}),highSide and stone or grass,Enum.PartType.Ball)
end
if not tunnel and j%4==0 and j>2 then
pine(detail,offset(a,q*(w+9),-1.71),rand(.67,1.77))
pine(detail,offset(b,q*(w+7),-1.9),rand(.57,1.12))
end
end
end
end
yieldStep(.49+(key==1 and .365*j/#route.segs or .365+.098*j/#route.segs))
end
end
for _,z in ipairs({-545,-1565})do
for _,q in ipairs({-1,1})do
local foot,top=V(q*41,-34,z),V(q*17,184,z)
line(coast,foot,top,7.53,0xC6CFD0,cement,8.5)
line(coast,foot+V(0,0,4.41),top+V(0,0,4.41),.76,white,neon)
block(coast,C(top),7.8,1.78,8.8,rose,neon)
for _,s in ipairs({-1,1})do
for j=1,11 do
local p=top:Lerp(foot,j*.0221)
local b=V(q*36,1,z+s*(522-j*41))
line(coast,p,b,.74,0xCAD3DA,steel)
if j%3==1 then line(coast,p+V(0,.61,0),b+V(0,.61,0),.233,ice,neon)end
end
end
end
block(coast,C(0,83,z),59,8,6,0xB0BEC5,cement)
block(coast,C(0,147,z),45,4.5,8,edge,steel)
block(coast,C(0,79,z+3.1),54,.47,.52,ice,neon)
block(coast,C(0,-6,z),99,11,45,edge,cement)
end
for _,z in ipairs({-823,-1883})do
for _,q in ipairs({-1,1})do block(coast,C(q*34.7,15,z),.87,30,.97,ink,steel)end
block(coast,C(0,29,z),71,1.12,1.54,ink,steel)
panel(coast,C(16.3,27,z+1)*A(0,pi,0),31,7.59,"↑   COL DE NEIGE    02",white,0x165461)
panel(coast,C(-16.3,27,z+1)*A(0,pi,0),30,7.59,"↑    NORD     /     M 1",white,0x155063)
end
for j=1,8 do
local ship=C((j%2==0 and -1 or 1)*rand(286,963),-17.5,rand(-1903,-419))*A(0,j,0)
block(coast,ship,42,12,129,ink,steel)
block(coast,ship*C(0,9,23),33,9,48,white)
block(coast,ship*C(0,15,28),30,6,31,edge)
block(coast,ship*C(0,20,28),26,5,25,ink)
for k=-2,2 do block(coast,ship*C(k*4.75,20,15),2.86,2.15,1,white,neon)end
block(coast,ship*C(0,29,25),1.46,16,1.46,edge,steel)
end
progress(.99)
return function(x,z)
for _,b in ipairs(blocks)do
local near=(x-b.x)^2+(z-b.z)^2<b.d
if near~=b.active then
b.model.Parent=near and b.parent or nil
b.active=near
end
end
end
end
return World

end)() end
MODS.Traffic=function(game,script,require) return (function()
local Flow={}
local C,A,V=CFrame.new,CFrame.Angles,Vector3.new
local M=Enum.Material
local pi=math.pi
local colors={0xE8D9C6,0x346085,0xB04036,0x718493,0xFFB520,0x273A45,0xCED5DC,0x303443,0x8B7463,0x7A1F2B,0x1F4B3A,0x9FB7C9,0x15171B,0xF2F3F1,0x5B6B4E}
local STREET={[0]="corolla_t3","gourami_t3","taxi_t3","gclass_t3","sprinter_t3","corolla_t3","eurovan_t3","gourami_t3",[10]="lt80_t3",[11]="sw80_t3",[12]="urban_t3",[13]="lb85_t3",[14]="cq89_t3",
[15]="taxi90_t3",[16]="alamo_t3",[17]="carter_t3",[18]="illinois_t3",[19]="murphy_t3",[20]="kiri_t3",[21]="sialia_t3",[22]="trinity_t3",[23]="negot_t3",[24]="chapman_t3",[25]="ace_t3",
[26]="ambul_t3",[27]="travel_t3",[28]="lct_t3"}
local STYLES={0,17,2,20,12,28,23,15,4,22,10,16,19,2,25,11,27,3,18,14,15,21,1,13,24,26,5,2,6,17}
local LIGHT={0,2,12,17,15,22,20,10,25} 
local LIVERY={[26]=0xF4F4F0,[28]=0xEDEDE8}
local LONG={[26]=1.6,[27]=1.4,[28]=2.6}
local FANCY={"civic_v3","e46_v3","challenger_v3","porsche911_v3","wraith_v3","gclass_v3","coupe_v3","iron_v3","saba_v3","phoenix_v3","asti_v3","tozzo_v3","kirir_v3","rod_v3","canyon_v3","zhiga_v3"}
local function model(G,id,paint)
local taxi=paint==0xFFB520
if G.trafficModel3 and id~=8 and id~=9 and(G.quality or 2)>=2 then
local name=STREET[id]or "corolla_t3"
if(G.quality or 2)<=2 and not table.find(LIGHT,id)then name=STREET[LIGHT[id%#LIGHT+1]]end
if LIVERY[id]then paint=LIVERY[id]end
if taxi and name~="taxi90_t3"then name="taxi_t3"elseif not taxi and(name=="taxi_t3"or name=="taxi90_t3")then name="corolla_t3"end
if not taxi and(G.quality or 2)>=3 and math.random()<.12 then name=FANCY[math.random(#FANCY)]end
local m=G.trafficModel3(name,taxi and 0xF2B30C or paint)or G.trafficModel3(taxi and "taxi_t3"or "corolla_t3",taxi and 0xF2B30C or paint)
if m then return m end
end
if G.trafficModel and((G.quality or 2)>=3 and id~=8 and id~=9 or id~=4 and id~=6 and id~=8 and id~=9)then
if(G.quality or 2)>=3 then
if taxi then
local cab=G.trafficModel("taxi",0xF2B30C,.96)
if cab then return cab end
else
local names={"civic_skin","gourami","m3_skin","challenger_skin","goblin","porsche911_skin","gourami","civic_skin","m3_skin"}
local name=names[id%#names+1]
local kitModel=G.trafficModel(name,paint,(name=="gourami"or name=="goblin")and .96 or 1)
if kitModel then return kitModel end
end
end
local kitModel=G.trafficModel(taxi and "taxi_lod"or "gourami_lod",taxi and 0xF2B30C or paint,.84)
if kitModel then return kitModel end
end
local car=G.root(nil,"Traffic")
local van=not taxi and(id==4 or id==6)
local sport=not taxi and not van and id%2==1
local len=van and 8.04 or sport and 7.07 or 7.56
local h=van and 5.55 or sport and 4.12 or 4.62
local belt=van and 2.98 or sport and 2.39 or 2.63
local function p(x,y,z,w,v,d,color,material,spin,shape)
return G.part(car,C(x,y,z)*(spin or C()),V(w,v,d),color,material,shape,nil,material and 0 or .082)
end
local black,grey,glass=0x11151B,0x444854,0x182331
local function band(a,b,c,d,co,ref)
G.quad(car,a,b,c,d,co,M.SmoothPlastic,nil,ref or .084,.028)
end
if id==8 or id==9 then
local bus=id==8
local endZ=bus and 17.4 or 12.2
local roof=bus and 10.1 or 9.2
local tint=bus and 0xECEDEA or paint
local function sidepaint(x,y,z,w,v,d,c,mat)return p(x,y,z,w,v,d,c,mat)end
local section={{-endZ,3.54,roof-1.11},{-endZ+.88,3.99,roof-.41},{-endZ+2.01,4.14,roof},{endZ-1.14,4.14,roof},{endZ,3.71,roof-.39}}
local prev
for j,k in ipairs(section)do
local row={}
for _,side in ipairs({1,-1})do
local z,w,y=k[1],k[2]*side,k[3]
local pts={V(w*.91,.94,z),V(w,2.1,z),V(w,3.84,z),V(w*.985,y-1.36,z),V(w*.89,y,z)}
for i=1,5 do row[side==1 and i or 11-i]=pts[i]end
end
if prev then
for i=1,9 do
local col=(i==3 or i==7)and(bus or j<=3)and glass or tint
band(prev[i],prev[i+1],row[i+1],row[i],col)
end
end
if j==1 or j==5 then
for i=1,4 do band(row[i],row[11-i],row[10-i],row[i+1],i==3 and glass or tint)end
end
prev=row
end
for _,q in ipairs({-1,1})do
p(q*4.12,3,0,.15,.91,endZ*2-2.7,bus and 0x14568A or 0x2F454D)
for _,z in ipairs({-endZ+4.4,endZ-5.3})do
for j,rad in ipairs({1.59,1.14,.59})do
p(q*(3.74+j*.11),1.59,z,1.06-j*.17,rad*2,rad*2,j==1 and black or j==2 and 0xA7A9A3 or grey,M.Metal,nil,Enum.PartType.Cylinder)
end
end
if bus then
for i=-3,3 do p(4.09*q,6.2,4.24*i,.17,4.82,.31,tint)end
for _,z in ipairs({-12,5})do
p(q*4.14,3.96,z,.17,6.71,3.9,glass)
p(q*4.25,4,z,.15,6.7,.11,grey)
end
else
p(q*4.18,6.12,1,.25,4.68,19,tint)
for k=-3,3 do p(q*4.31,6.11,1+k*2.35,.14,4.41,.11,grey)end
end
p(q*2.64,2.45,-endZ-.04,1.24,.62,.32,0xFDF7DE,M.Neon)
p(q*2.88,2.55,endZ+.04,.52,1.14,.29,0xC73426,M.Neon)
end
p(0,roof+.24,3,5.81,.67,8.2,grey,M.Metal)
p(0,1.08,-endZ,7.63,.69,.49,grey)
local board=p(0,roof-1.65,-endZ-.07,6.71,1,.22,black)
G.sign(board,bus and "CROSSTOWN"or "NORTHLINE",0xFFCA65)
return car
end
local stations={{-len,2.77,belt-.63},{-len+.91,3.21,belt-.22},{-4.1,3.32,belt-.06},{.64,3.24,belt},{4.66,3.34,belt+.12},{len-.72,3.21,belt+.04},{len,2.91,belt-.19}}
local old
for j,k in ipairs(stations)do
local z,w,y=k[1],k[2],k[3]
local row={}
for _,q in ipairs({1,-1})do
local a=V(q*(w-.24),.64,z)
local b=V(q*w,y-.31,z)
local c=V(q*(w-.31),y,z)
row[q]={a,b,c}
if old then
band(old[q][1],old[q][2],b,a,paint)
band(old[q][2],old[q][3],c,b,paint)
end
end
if old then band(old[-1][3],old[1][3],row[1][3],row[-1][3],paint,.136)end
if j==1 or j==#stations then
band(row[-1][1],row[-1][3],row[1][3],row[1][1],paint)
p(0,.71,z,2*w-.33,.34,.2,black)
end
old=row
end
local front=van and -2.91 or -2.04
local rear=van and 5.99 or sport and 1.65 or 2.89
local r=van and 2.69 or 2.36
local back=van and 6.96 or 5.52
band(V(-3,belt-.1,-4.41),V(3,belt-.1,-4.41),V(r,h,front),V(-r,h,front),glass,.27)
band(V(-3,belt+.08,back),V(3,belt+.08,back),V(r,h,rear),V(-r,h,rear),glass,.26)
p(0,h,(front+rear)/2,r*2,.141,rear-front+.1,paint)
for _,q in ipairs({-1,1})do
local a,b,c,d=V(3*q,belt-.1,-4.41),V(r*q,h,front),V(r*q,h,rear),V(3*q,belt+.08,back)
band(a,b,c,d,glass,.17)
G.line(car,a,b,.149,paint)
G.line(car,b,c,.139,paint)
G.line(car,c,d,van and .44 or .26,paint)
G.line(car,a:Lerp(d,.51),b:Lerp(c,.5),.17,black)
G.line(car,a,d,.082,grey,M.Metal)
p(q*3.23,belt+.24,-2.76,.76,.32,.49,black,nil,nil,Enum.PartType.Ball)
p(q*2.08,belt-.93,-len-.093,1.26,.232,.22,0xFFEDCF,M.Neon)
p(q*2.17,belt-.57,len+.08,1.34,.32,.19,0xFA212A,M.Neon)
p(q*1.94,.72,len+.09,.27,.25,.25,grey,M.Metal,A(0,pi/2,0),Enum.PartType.Cylinder)
for _,sgn in ipairs({1,-1})do
local z=sgn*4.52
p(q*2.97,1.13,z,.92,2.27,2.27,black,nil,nil,Enum.PartType.Cylinder)
p(q*3.45,1.13,z,.09,1.63,1.63,grey,M.Metal,nil,Enum.PartType.Cylinder)
if G.quality>=2 then
for k=0,4 do p(q*3.523,1.13,z,.081,.11,1.43,0x9D9EA2,M.Metal,A(k*pi/5,0,0))end
for k=-3,3 do
local a=k*.432
p(q*3.25,1.13+1.24*math.cos(a),z+1.24*math.sin(a),.21,.13,.56,paint,nil,A(a,0,0))
end
end
p(q*3.51,1.13,z,.08,.54,.54,0x989DA2,M.Metal,nil,Enum.PartType.Cylinder)
end
end
p(0,1.26,-len-.072,2.61,.62,.18,black)
p(0,1.44,len+.071,1.62,.49,.18,0xE7E1D2)
if G.quality>=3 then
for i=-2,2 do p(0,1.26+i*.104,-len-.18,2.4,.03,.063,grey,M.Metal)end
for _,q in ipairs({1,-1})do
p(q*3.25,1.97,-.45,.12,.08,.51,grey,M.Metal)
p(q*3.19,.67,0,.19,.22,6.51,black)
if van then p(q*2.17,h+.21,1,.15,.25,7,grey,M.Metal)end
if sport then p(q*1.76,belt+.43,len-.54,.23,.7,.44,black)end
end
if sport then p(0,belt+.8,len-.54,5.75,.13,.69,black)end
end
if taxi then
local sign=p(0,h+.5,.52,3.03,.86,1.13,0xF5DEA9,M.Neon)
G.sign(sign,"TAXI",0x181B20,Enum.NormalId.Back,500)
for _,q in ipairs({1,-1})do p(3.21*q,1.71,0,.11,1.21,1.21,black,nil,nil,Enum.PartType.Cylinder)end
end
return car
end
function Flow.new(G,R,parent,net,userId)
local flow={quality=G.quality,time=0,cars={},pool={},remote={},enabled=true,send=0}
flow.lineAt=G.lineAt
local parked={}
local function parking(v)
local range=(150+G.quality*50)^2
local made=0
for i,p in ipairs(parked)do
local dist=(v.x-p.x)^2+(v.z-p.z)^2
if dist<range and not p.car and made<1 then
local n,most=0,nil
for style,bin in pairs(flow.pool)do
n+=#bin
if#bin>0 and style~=8 and style~=9 and style~=2 and(not most or#bin>#flow.pool[most])then most=style end
end
if most and n>4 then
made+=1
p.car=table.remove(flow.pool[most])
p.car:PivotTo(C(p.x,p.y or .08,p.z)*A(0,-p.yaw,0))
p.car.Parent=parent
end
elseif p.car and dist>range*1.3 then
p.car.Parent=nil
local key=p.car:GetAttribute("TrafficStyle")or 0
local bin=flow.pool[key]or{}flow.pool[key]=bin bin[#bin+1]=p.car
p.car=nil
end
end
end
if R.space then
for _,j in ipairs({-5,-3,-2,1,2,4})do
local x,z=R.origin-863+(j+.5)*13,874+(j%2==1 and 58 or -58)
local yaw=j%2*pi
parked[#parked+1]={x=x,z=z,yaw=yaw}
R.space.add(C(x,2,z)*A(0,yaw,0),V(6.4,4,15),M.Metal)
end
end
for i,g in ipairs(R.greens or{})do
if R.greenUse(i)=="parking"then
local w,d=g[3]-g[1],g[4]-g[2]
local long=w>=d
local L,Wd=long and w or d,long and d or w
for k=0,math.floor((L-12)/12)-1 do
for _,row in ipairs({-1,1})do
if(k*5+row+i*3)%4==0 then
local a,b=-L/2+12+k*12,row*(Wd/2-10)
local x,z=(g[1]+g[3])/2+(long and a or b),(g[2]+g[4])/2+(long and b or a)
local yaw=(long and(row>0 and pi or 0)or(row>0 and -pi/2 or pi/2))
parked[#parked+1]={x=R.origin+x,z=z,yaw=yaw,y=.2}
if R.space then R.space.add(C(R.origin+x,2,z)*A(0,-yaw,0),V(6.4,4,15),M.Metal)end
end
end
end
end
end
local seed=Random.new(94)
local function add(kind,s,sign,offset,speed,street)
local id=#flow.cars+1
local style=(kind==6 or kind==7)and(id%17==1 and 8 or id%23==3 and 9)or STYLES[id%#STYLES+1]
local extra=style==8 and 9.7 or style==9 and 4.5 or LONG[style]or 0
speed=speed*(extra>0 and .73 or 1)
table.insert(flow.cars,{id=id,style=style,cruise=speed,extra=extra,desired=offset,nextShift=0,blink=0,mass=style==8 and 9800 or style==9 and 4100 or id%4==0 and 1920 or 1470,kind=kind,s=s,sign=sign,lane=offset,velocity=speed,street=street,cool=0,near=0})
end
for _,q in ipairs({1,-1})do
local ny=R.roads[3]
for j=1,61 do add(6,(j-.43)*ny.len/61,q,19,53+j%4*5)end
end
for i,e in ipairs(R.links)do
if e.len>300 then
local n=math.max(1,math.floor(e.len/300))
for k=1,n do
local q=(k+i)%2==0 and 1 or -1
local lanes=e.curb>30 and{8,22}or{4.6,13}
add(7,(k-.36)*e.len/n,q,lanes[1+(k+i)%2],39+i%6*3,e)
flow.cars[#flow.cars].lanes=lanes
end
end
end
local function position(a)
local k,q=a.kind,a.sign
if k==9 then
local x,z,yaw=flow.lineAt(a.path,a.s)
a.x,a.z,a.yaw=x+math.cos(yaw)*a.lane,z+math.sin(yaw)*a.lane,yaw
a.y,a.grade=0,0
return
end
if k==7 then
local e=a.street
local t=a.s%e.len
a.x=e.a.x+e.dx*t-e.dz*q*a.lane
a.z=e.a.z+e.dz*t+e.dx*q*a.lane
a.y,a.grade,a.yaw=0,0,math.atan2(e.dx*q,-e.dz*q)
elseif k<=3 or k==6 then
local r=R.roads[k==6 and 3 or k==2 and 2 or 1]
local n=k==3 and 3055 or r.len
local x,y,z,yaw,grade=R.sample(r,a.s%n,q*a.lane)
a.x,a.y,a.z,a.yaw,a.grade=x,y,z,yaw+(q<0 and pi or 0),q*grade
else
local t=(a.s%1920)
if k==4 then
a.x,a.z,a.yaw=-960+480*a.street+q*a.lane,1920-t,q<0 and pi or 0
else
a.x,a.z,a.yaw=t-960,480*a.street+q*a.lane,q*pi*.5
end
a.y,a.grade=0,0
end
end
local function solid(obj,on)
if(obj:GetAttribute("Solid")==true)==on then return end
obj:SetAttribute("Solid",on)
for _,p in ipairs(obj:GetDescendants())do
if p:IsA("BasePart")then
local body=p.Transparency<.5 and not string.find(p.Name,"Driver")
p.CanQuery=on and(body or p:GetAttribute("Glass")==true)
p.CanCollide=on and body and not p:GetAttribute("Glass")
end
end
end
local dents={}
local function crumple(a,v,D)
local obj=a.obj
if not obj then return end
local rec=dents[obj]
local pivot=obj:GetPivot()
if not rec then
rec={dmg={0,0,0,0,0,0},rest={}}
for _,p in ipairs(obj:GetDescendants())do
if p:IsA("BasePart")and p~=obj.PrimaryPart then rec.rest[p]=pivot:Inverse()*p.CFrame end
end
dents[obj]=rec
end
local u,w=math.sin(a.yaw),math.cos(a.yaw)
local ox,oz=v.x-a.x,v.z-a.z
local x,z=ox*w+oz*u,ox*u-oz*w
local amount=math.clamp((a.struck.power or .5)*1.25,.15,1)
local d=rec.dmg
local function add(i,k)d[i]=math.min(1,math.max(d[i],amount*k))end
if math.abs(z)>math.abs(x)*1.7 then
local i=z>0 and 1 or 5
local bias=math.clamp(.5+x/6,0,1)
add(i,1-bias*.6)add(i+1,.4+bias*.6)
else add(x<0 and 3 or 4,1)end
if G.trafficCrush and G.trafficCrush(obj,d,{power=math.clamp((a.struck.power or .5),0,1.4)*120,x=math.clamp(x/3.4,-1,1),
f=math.abs(z)>math.abs(x)*1.7 and(z>0 and -1 or 1)or math.clamp(-z/8,-.56,.56),side=math.abs(z)<=math.abs(x)*1.7,kind="traffic"})then
rec.dented=true
G.wreckTraffic(obj,d,Vector3.new(math.sin(a.yaw),0,-math.cos(a.yaw))*a.velocity*.5,amount,Vector3.new((v.x+a.x)/2,a.y+2.2,(v.z+a.z)/2))
return
end
local skin=G.trafficBones and G.trafficBones[obj]
if skin then
for _,b in ipairs(skin.bones)do
local r=b.rest/skin.scale
local to=Vector3.new(D.shape({damage=d},r.X,r.Y,r.Z))
local s=(to-r)*skin.scale
if s.Magnitude>2 then s=s.Unit*2 end
b.bone.Transform=CFrame.new(s)
end
rec.dented=true
G.wreckTraffic(obj,d,Vector3.new(math.sin(a.yaw),0,-math.cos(a.yaw))*a.velocity*.5,amount,Vector3.new((v.x+a.x)/2,a.y+2.2,(v.z+a.z)/2))
return
end
for p,cf in pairs(rec.rest)do
if p.Parent then
local c=cf.Position
local to=Vector3.new(D.shape({damage=d},c.X,c.Y,c.Z))
local s=to-c
if s.Magnitude>1.8 then s=s.Unit*1.8 end
p.CFrame=pivot*CFrame.new(s)*cf
end
end
rec.dented=true
G.wreckTraffic(obj,d,Vector3.new(math.sin(a.yaw),0,-math.cos(a.yaw))*a.velocity*.5,amount,Vector3.new((v.x+a.x)/2,a.y+2.2,(v.z+a.z)/2))
end
local function detach(a)
if a.kind==9 then return end
local damaged=a.guns~=nil or a.obj and dents[a.obj]~=nil
a.hits=nil a.struck=nil a.spin=nil a.lastVel=nil a.wreckUntil=nil
a.wreck=nil a.spinYaw=nil a.spinRate=nil a.slideOff=nil a.slideVel=nil a.guns=nil a.brakeLit=nil a.placed=nil
if a.obj and dents[a.obj]and dents[a.obj].dented then
local rec=dents[a.obj]
local skin=G.trafficBones and G.trafficBones[a.obj]
if skin then for _,b in ipairs(skin.bones)do b.bone.Transform=CFrame.new()end end
if G.trafficReset then G.trafficReset(a.obj)end
local pivot=a.obj:GetPivot()
for p,cf in pairs(rec.rest)do if p.Parent then p.CFrame=pivot*cf end end
dents[a.obj]=nil
end
if a.obj then
if damaged then G.mendTraffic(a.obj)end
a.obj.Parent=nil
if a.solid then solid(a.solid,false)a.solid=nil end
local key=a.obj:GetAttribute("TrafficStyle")or a.style
local bin=flow.pool[key]or{}flow.pool[key]=bin bin[#bin+1]=a.obj
a.obj=nil
end
end
local generated=0
local quality=G.quality
local want={}
local function make(style,id)
generated=generated+1
local paint=style==8 and 0xF1F1E9 or style==9 and 0xA6B4BE or LIVERY[style]or colors[(style==2 or style==15)and 5 or id%4==0 and#colors-id%7 or id%#colors+1]
local obj=model(G,style,paint)
obj:SetAttribute("TrafficStyle",style)
obj:SetAttribute("Solid",true)solid(obj,false)
obj:SetAttribute("TrafficPaint",paint)
local meta=G.V3 and G.V3[obj:GetAttribute("Kit")or ""]
for _,sign in ipairs({-1,1})do
local at=meta and C(sign*meta.dims.width*.4,meta.dims.height*.36,meta.dims.rear-.25)or C(sign*2.59,1.93,7.61+(style==8 and 9.7 or style==9 and 4.5 or 0))
local led=G.part(obj,at,V(.42,.14,.12),0xFF9F37,M.Neon,nil,1)
led.Name=sign==1 and "Right"or "Left"
end
return obj
end
task.spawn(function()
local me=coroutine.running()
local t=os.clock()
G.slice=function()if coroutine.running()==me and os.clock()-t>.002 then task.wait()t=os.clock()end end
local serial=0
while true do
task.wait(.1)t=os.clock()
if G.kit3 and G.trafficReady and G.trafficReady()and generated<12+G.quality*6 and quality==G.quality then
serial+=1
local style=table.remove(want,1)or STYLES[serial%#STYLES+1]
local q=quality
local ok,obj=pcall(make,style,serial*4+style)
if ok and obj then
if q~=quality or q~=G.quality then obj:Destroy()generated=math.max(0,generated-1)
else local bin=flow.pool[style]or{}flow.pool[style]=bin bin[#bin+1]=obj end
elseif not flow.warned then flow.warned=true warn("[NYD] street car builder:",obj)end
end
end
end)
local function show(a,urgent)
if a.obj then return true end
if not urgent and flow.spent>=2 then return false end 
flow.spent+=1
local obj=flow.pool[a.style]and table.remove(flow.pool[a.style])
if not obj then
if#want<6 then want[#want+1]=a.style end
for _,list in pairs(flow.pool)do if#list>0 then obj=table.remove(list)break end end
end
if not obj and urgent then obj=make(a.style,a.id)end
if not obj then return false end
a.obj=obj
obj.Parent=parent
if obj.PrimaryPart and not obj.PrimaryPart:FindFirstChild("Hijack")then
local pr=Instance.new("ProximityPrompt")
pr.Name="Hijack"pr.ActionText="Угнать"pr.ObjectText="Машина"pr.HoldDuration=.5
pr.MaxActivationDistance=11 pr.RequiresLineOfSight=false pr.Enabled=false
pr.Triggered:Connect(function()
for _,b in ipairs(flow.cars)do
if b.obj==obj and not b.wreck and math.abs(b.velocity)<30 and flow.onHijack then flow.onHijack(b,obj)return end
end
end)
pr.Parent=obj.PrimaryPart
end
return true
end
local function plan(flow,v)
local near={}
for _,a in ipairs(flow.cars)do
if a.x and(v.x-a.x)^2+(v.z-a.z)^2<800^2 then
near[#near+1]=a
else a.goal=a.think and a.think(a)or a.cruise end
end
for _,a in ipairs(near)do
if a.kind==9 then a.goal=a.think(a)continue end
local dx,dz=math.sin(a.yaw),-math.cos(a.yaw)
local target=a.cruise
local follow=150
local free=true
local other
if a.lanes then other=math.abs(a.lane-a.lanes[1])<math.abs(a.lane-a.lanes[2])and a.lanes[2]or a.lanes[1]
else other=a.lane>14 and 8 or 20 end
if a.kind==6 or a.kind==7 then
local stop=150
for _,cross in ipairs(G.crossings or{})do
local x,z=cross.x-a.x,cross.z-a.z
local along=x*dx+z*dz
if along>23 and along<137 and math.abs(x*dz-z*dx)<28 then
local phase=(os.clock()+cross.phase+(math.abs(dx)>.7 and 0 or 12))%24
if phase>=10 then stop=math.min(stop,along-36-(a.extra or 0))end
end
end
if stop<150 then target=math.min(target,math.sqrt(math.max(0,stop)*62))end
end
for _,b in ipairs(near)do
if a~=b then
local x,z=b.x-a.x,b.z-a.z
local along=x*dx+z*dz
local lateral=z*dx-x*dz
if math.abs(along)<48 and math.abs(lateral-(other-a.lane))<8 then free=false end
if b.wreck and along>0 and along<70 and math.abs(lateral)<7 then a.blocked=flow.time end
if along>0 and along<129 and math.abs(lateral)<7 and(math.cos(a.yaw-b.yaw)>.86 or b.wreck)then
local room=along-19-a.extra-b.extra
if room<follow then
follow=room
target=math.min(target,math.max(0,b.velocity+(room-a.velocity*.45)*.77))
end
end
end
end
if not flow.preview then
local x,z=v.x-a.x,v.z-a.z
local gap=x*dx+z*dz
if math.abs(x*dz-z*dx)<6.7 and gap>15 and gap<85 and math.cos(v.yaw-a.yaw)>.64 then
target=math.min(target,math.max(0,v.speed+.6*(gap-27-a.extra)))
end
end
local aroundWreck=a.blocked and flow.time-a.blocked<.5
if follow<54 and free and flow.time>a.nextShift and(aroundWreck or a.kind==6 and a.extra==0 and a.z>690 and a.z<3100)then
a.desired=other a.nextShift=flow.time+7 a.blink=flow.time+2.2
end
a.goal=target
end
end
function flow:shot(part,pos)
for _,a in ipairs(self.cars)do
if a.obj and part:IsDescendantOf(a.obj)then
a.cool=math.max(a.cool,self.time+1.2)
a.guns=a.guns or{}
local boom=G.carShot(a.obj,part,pos,a.guns)
if boom then a.wreck=true a.wreckUntil=self.time+40 end
return true,boom
end
end
return false
end
function flow:grid(path,kit,slot,color,think)
self.closed=true
local a={id=#self.cars+1,style=0,cruise=0,extra=0,desired=slot[2],nextShift=1e9,blink=0,mass=1500,kind=9,s=slot[1],sign=1,lane=slot[2],
velocity=0,cool=0,near=0,path=path,think=think,push=48,racer=true}
local obj=(G.trafficModel3 and G.trafficModel3(kit,color))or model(G,1,color)
obj:SetAttribute("TrafficStyle",0)obj:SetAttribute("TrafficPaint",color)obj:SetAttribute("Solid",true)
solid(obj,false)
for _,sign in ipairs({-1,1})do
local led=G.part(obj,C(sign*2.5,1.9,7.6),V(.42,.14,.12),0xFF9F37,M.Neon,nil,1)
led.Name=sign==1 and "Right"or "Left"
end
obj.Parent=parent
a.obj=obj a.body=obj
position(a)
table.insert(self.cars,a)
return a
end
function flow:ungrid()
self.closed=false
for i=#self.cars,1,-1 do
local a=self.cars[i]
if a.kind==9 then
a.obj=nil dents[a.body]=nil a.body:Destroy()table.remove(self.cars,i)
end
end
end
function flow:take(a)
detach(a)
a.hidden=self.time+45
end
function flow:update(v,dt,garage,D,index,paint)
if quality~=G.quality then
for _,a in ipairs(self.cars)do detach(a)end
for _,p in ipairs(parked)do if p.car then p.car:Destroy()p.car=nil end end
for _,bin in pairs(self.pool)do for _,obj in ipairs(bin)do obj:Destroy()end end
self.pool={}generated=0 quality=G.quality
end
self.preview=garage
self.time=self.time+dt
if self.time>(self.planAt or 0)then
self.planAt=self.time+.1
parking(v)
plan(self,v)
end
local closePass,contact=0,false
local px,pz=self.px or v.x,self.pz or v.z
self.px,self.pz=v.x,v.z
self.spent=0
self.turn=0 self.beat=((self.beat or 0)+1)%2
for _,a in ipairs(self.cars)do
local ax,az=a.x,a.z
local wasFar=ax and(ax-v.x)^2+(az-v.z)^2>990^2 and not a.obj
local skid=math.clamp((a.cool-self.time)/1.48,0,1)
local target=(skid>.01 or a.wreck)and 0 or a.goal or a.cruise
if a.push then a.velocity+=math.clamp(target-a.velocity,-88*dt,a.push*(1-.62*math.min(1,a.velocity/330))*dt)
else a.velocity=a.velocity+math.clamp(target-a.velocity,-42*dt,12*dt)end
if self.time>a.blink-1.64 then a.lane=a.lane+math.clamp(a.desired-a.lane,-8*dt,8*dt)end
a.s=a.s+a.velocity*dt*a.sign*(1-skid*.35)
if not wasFar or self.time>=(a.refresh or 0)then
position(a)
a.refresh=self.time+.28
if a.spinRate or a.slideVel then
a.spinYaw=(a.spinYaw or 0)+(a.spinRate or 0)*dt
a.spinRate=(a.spinRate or 0)*math.max(0,1-dt*2.4)
a.slideOff=(a.slideOff or 0)+(a.slideVel or 0)*dt
a.slideVel=(a.slideVel or 0)*math.max(0,1-dt*2.8)
if not a.wreck then
a.spinYaw=a.spinYaw*math.max(0,1-dt*.6)
a.slideOff=a.slideOff*math.max(0,1-dt*.45)
end
a.x=a.x+math.cos(a.yaw)*a.slideOff
a.z=a.z+math.sin(a.yaw)*a.slideOff
a.yaw=a.yaw+a.spinYaw
end
end
local dist=(a.x-v.x)^2+(a.z-v.z)^2
if a.hidden and self.time<a.hidden or self.closed and a.kind~=9 then dist=1e12 end 
local seen=(215+G.quality*109)*(.7+.15*(G.range or 3))
if a.obj then
local near=self.footMode==true and dist<170^2
if near~=(a.solid==a.obj)then a.solid=near and a.obj or nil solid(a.obj,near)end
end
if a.obj and a.obj.PrimaryPart then
local pr=a.obj.PrimaryPart:FindFirstChild("Hijack")
if pr then pr.Enabled=self.footMode==true and dist<30^2 and math.abs(a.velocity)<30 and not a.wreck end
end
if a.kind==9 then dist=math.min(dist,(seen-1)^2)if a.wreck and self.time>(a.wreckUntil or 0)-19 then a.wreck=nil end end
if a.wreck and self.time>(a.wreckUntil or 0)and dist>220^2 then detach(a)end
if self.test or(not self.enabled)or dist>seen*seen or garage and dist<140^2 or self.time<(self.protect or 0)and dist<29^2 then
detach(a)
elseif show(a,dist<82^2)then
if not garage and not self.footMode and dist<64^2 and self.time>(self.protect or 0)then
local dx,dz=a.x-(ax or a.x)-v.x+px,a.z-(az or a.z)-v.z+pz
local before=v.speed
if a.cool<self.time and dx*dx+dz*dz<64^2 and D.contact(v,a,dx,dz)then
a.cool=self.time+1.48
a.spin=v.hit.x<0 and -1 or 1
local push=before*math.cos(v.yaw-a.yaw)
if not v.hit.side and push>0 then a.velocity=math.max(a.velocity,push*.55)end
a.hits=(a.hits or 0)+1
a.struck={x=v.hit.x,f=v.hit.f or 1,power=v.hit.force or .5,side=v.hit.side}
crumple(a,v,D)
local power=math.clamp(v.hit.force or .5,0,1.4)
a.spinRate=(a.spinRate or 0)+a.spin*(v.hit.side and .5 or 1)*(.5+power*2.6)
a.slideVel=(a.slideVel or 0)+(v.hit.side and -a.spin or a.spin*.35)*(3+power*15)
if power>.3 or a.hits>=2 then a.wreck=true a.wreckUntil=self.time+20 end
contact=true
elseif a.cool>=self.time and dist<40^2 and D.separate(v,a)then
contact=true
elseif dist<12.5^2 and v.speed>94 and a.near<self.time and a.cool<self.time-.4 then
a.near=self.time+2
closePass=1
end
end
local flash=self.time<a.blink and math.floor(self.time*3.8)%2==1
a.obj.Right.Transparency=flash and a.desired>a.lane and 0 or 1
a.obj.Left.Transparency=flash and a.desired<a.lane and 0 or 1
local braking=a.velocity<(a.lastVel or a.velocity)-.05 or a.velocity<3
a.lastVel=a.velocity
local lit=G.lightsOn or(G.night and G.night.on)or false
local lampState=(braking and 1 or 0)+(lit and 2 or 0)
if lampState~=a.brakeLit then
a.brakeLit=lampState
if G.trafficLamps and a.obj:GetAttribute("Kit")then G.trafficLamps(a.obj,lit,braking)
else
for _,p in ipairs(a.obj:GetChildren())do
if p:GetAttribute("Lamp")=="R"then p.Color=braking and Color3.fromRGB(255,30,26)or Color3.fromRGB(120,8,8)end
end
end
end
local rock=(a.spin or 0)*math.sin(skid*pi)*.05
self.turn=((self.turn or 0)+1)%1048576
local fresh=a.placed~=a.obj
if fresh or dist<(G.quality>=3 and 300 or 190)^2 or(self.turn+(self.beat or 0))%2==0 then
local px,py,pz,pw=a.x,a.y,a.z,a.yaw+rock
if fresh or math.abs(px-a.px)+math.abs(pz-a.pz)+math.abs(py-a.py)+math.abs(pw-a.pw)>.002 then
a.placed,a.px,a.py,a.pz,a.pw=a.obj,px,py,pz,pw
a.obj:PivotTo(C(a.x,a.y+.055,a.z)*A(0,-a.yaw,0)*A(math.atan(a.grade),0,rock))
end
end
end
end
if not self.test and not garage and self.time>self.send then
self.send=self.time+.115
local damage=0
for i=1,6 do damage=damage*4+math.floor(v.damage[i]*3+.5)end
local car=self.realCar or v
net:FireServer(car.x,car.y,car.z,car.yaw,car.grade,index,paint,damage)
end
for uid,a in pairs(self.remote)do
if self.time-a.stamp>1.8 or self.test or garage or(a.x-v.x)^2+(a.z-v.z)^2>760^2 then
if a.obj then a.obj:Destroy()end
self.remote[uid]=nil
else
local ahead=math.clamp(self.time-a.stamp,0,.3)
local goal=C(a.x+(a.vx or 0)*ahead,a.y+(a.vy or 0)*ahead+.055,a.z+(a.vz or 0)*ahead)*A(0,-a.yaw-(a.vw or 0)*ahead,0)*A(math.atan(a.grade),0,0)
if not a.obj then
local M3=G.motors and G.motors[a.kind]
a.obj=(G.trafficModel3 and M3 and M3.asset and(G.trafficModel3(M3.asset.."_v3",a.color)or G.trafficModel3(M3.asset.."_t3",a.color)))or model(G,a.kind,a.color)
if a.damage>0 then
local d=a.damage
local zones={}
for j=6,1,-1 do zones[j]=d%4/3 d=math.floor(d/4)end
for _,p in ipairs(a.obj:GetChildren())do
if p:IsA("BasePart")and p~=a.obj.PrimaryPart then
local pt=p.Position
local adj=V(D.shape({damage=zones},pt.X,pt.Y,pt.Z))-pt
p.CFrame=p.CFrame+adj
if p.Size.Z>10 then p.Size=V(p.Size.X,p.Size.Y,p.Size.Z-2*(zones[1]+zones[6]))end
end
end
end
a.obj.Parent=parent
a.last=goal
end
a.last=a.last and a.last:Lerp(goal,math.min(1,dt*13))or goal
a.obj:PivotTo(a.last)
end
end
return closePass,contact
end
function flow:profile(w)show=w("t.show",show)detach=w("t.detach",detach)plan=w("t.plan",plan)parking=w("t.park",parking)position=w("t.pos",position)end
net.OnClientEvent:Connect(function(uid,x,y,z,yaw,grade,kind,color,damage)
if uid==userId then return end
local a=flow.remote[uid]or{}
if a.obj and(kind~=a.kind or color~=a.color or damage~=a.damage)then a.obj:Destroy()a.obj=nil end
local gap=a.stamp and flow.time-a.stamp or 0
if gap>.04 and gap<.6 and(x-a.x)^2+(z-a.z)^2<120^2 then
a.vx,a.vy,a.vz,a.vw=(x-a.x)/gap,(y-a.y)/gap,(z-a.z)/gap,((yaw-a.yaw+math.pi)%(2*math.pi)-math.pi)/gap
elseif gap>=.04 or not a.stamp then a.vx,a.vy,a.vz,a.vw=0,0,0,0 a.last=nil end
a.x,a.y,a.z,a.yaw,a.grade,a.stamp,a.kind,a.color=x,y,z,yaw,grade,flow.time,kind,color
a.damage=damage or 0
flow.remote[uid]=a
end)
return flow
end
return Flow

end)() end
MODS.Mix=function(game,script,require) return (function()

local Mixer={}
local ENGINE=71830233465767 
local FX=93932483925239
local BANDS={ 
{name="idle",at=0,len=1.5,f=48},
{name="low",at=1.8,len=1.2,f=95},
{name="mid",at=3.3,len=1.2,f=135},
{name="high",at=4.8,len=1.2,f=185},
{name="top",at=6.3,len=1.2,f=232},
}
local CLIPS={crash_heavy={0,2.6},crash_mid={2.9,1.9},crash_light={5.1,1},glass={6.4,1.7},
scrape_loop={8.4,2.04},tires_loop={10.74,2.04},pop1={13.08,.28},pop2={13.66,.28},pop3={14.24,.28},pop4={14.82,.28}}
function Mixer.create(parent)
local channels={}
local function source(name,asset,looped,region,low,mid,high)
local src=Instance.new("Sound")
src.Name=name
src.SoundId=type(asset)=="number"and "rbxassetid://"..string.format("%.0f",asset)or asset
src.Looped=looped
src.Volume=0
if region then
local function cut()
pcall(function()
src.PlaybackRegionsEnabled=true
src.PlaybackRegion=NumberRange.new(region[1],region[1]+region[2])
if looped then src.LoopRegion=NumberRange.new(region[1],region[1]+region[2])end
src.TimePosition=region[1]
end)
if looped then src:Play()end
end
if src.IsLoaded then task.defer(cut)else src.Loaded:Once(cut)end
end
local eq=Instance.new("EqualizerSoundEffect")
eq.LowGain,eq.MidGain,eq.HighGain=low or 0,mid or 0,high or 0
eq.Parent=src
src.Parent=parent
if looped and not region then src:Play()end
local c={src=src,eq=eq,high=high or 0}
channels[#channels+1]=c
return c
end
local engine={}
for i,b in ipairs(BANDS)do engine[i]=source("Engine "..b.name,ENGINE,true,{b.at,b.len},i==1 and 3 or 1,0,0)end
local tire=source("Tyres",FX,true,CLIPS.tires_loop,-4,0,-2)
local scrape=source("Scrape",FX,true,CLIPS.scrape_loop,0,2,-1)
local wind=source("Velocity",ENGINE,true,{7.8,4},-8,-2,-4)
local road=source("Asphalt","rbxasset://sounds/action_falling.ogg",true,nil,2,-6,-12)
local pool={}
local function shot(clip,count,low,mid,high)
pool[clip]={}
for i=1,count do pool[clip][i]=source(clip..i,FX,false,CLIPS[clip],low,mid,high)end
end
for k=1,4 do shot("pop"..k,2,4,1,-2)end
local reverb=Instance.new("ReverbSoundEffect")
reverb.DecayTime=1.1 reverb.Density=.75 reverb.WetLevel=-50
reverb.Parent=engine[3].src
local mix={muted=false,master=0,inside=false,pops=0,lastThrottle=0,crackle=0,lastShift=0}
local function fire(clip,volume,speed)
if mix.muted then return end
local list=pool[clip]
local pick=list[1]
for _,c in ipairs(list)do if not c.src.IsPlaying then pick=c break end end
pick.src.Volume=volume
pick.src.PlaybackSpeed=speed
if not pick.src.IsLoaded then return end
pick.src.TimePosition=CLIPS[clip][1]
pick.src:Play()
end
function mix:ready()
return engine[2].src.IsLoaded or engine[1].src.IsLoaded
end
local CRASH={7340406573,7340406427,7340406603,7340406550,7340406466,7340406517,7340406496,8125594257}
local CRUNCH={9116673678,9116673944,9116709512}
local KNOCK={7842407959,7842407284,9116709512}
local GLASS={118987440163311,74769245504800,91763489012023}
local takes={}
local function take(id)
local list=takes[id]
if not list then
list={}
for i=1,2 do
local s=Instance.new("Sound")
s.Name="Impact "..id s.SoundId="rbxassetid://"..string.format("%.0f",id)s.Volume=0
local eq=Instance.new("EqualizerSoundEffect")eq.HighGain=0 eq.Parent=s
s.Parent=parent list[i]={src=s,eq=eq,high=0}channels[#channels+1]=list[i]
end
takes[id]=list
end
return list
end
for _,group in ipairs({CRASH,CRUNCH,KNOCK,GLASS})do for _,id in ipairs(group)do take(id)end end
local function play(group,volume,speed)
if mix.muted then return end
local list=take(group[math.random(1,#group)])
local pick=list[1]
for _,c in ipairs(list)do if not c.src.IsPlaying then pick=c break end end
pick.src.Volume=volume pick.src.PlaybackSpeed=speed pick.src.TimePosition=0
if pick.src.IsLoaded then pick.src:Play()end
end
mix.play=play
function mix:hit(power)
local r=.94+math.random()*.1
if power>.58 then
play(CRASH,math.min(1.4,.85+power*.4),r)
play(CRUNCH,math.min(1,.45+power*.35),r*.95)
if power>.95 then play(GLASS,.35+.2*math.min(power,1.5),r)end
elseif power>.2 then
play(CRASH,.35+power*.8,r*1.04)
play(KNOCK,.4+power*.6,r)
else
play(KNOCK,.18+power*1.6,r*1.05)
end
end
function mix:chime()
if self.muted then return end
for i=0,1 do task.delay(i*.13,function()
local c=Instance.new("Sound")c.SoundId="rbxasset://sounds/electronicpingshort.wav"c.Volume=.5 c.PlaybackSpeed=1+.33*i
c.Parent=game:GetService("SoundService")c:Play()game:GetService("Debris"):AddItem(c,3)
end)end
end
function mix:pop(n)
for i=1,n do
task.delay((i-1)*(.05+math.random()*.07),function()
fire("pop"..math.random(1,4),.22+math.random()*.18,.7+math.random()*.25)
end)
end
self.pops=self.pops+n
end
function mix:tick(s,v,dt,inside,garage)
if self.inside~=inside then
self.inside=inside
for _,c in ipairs(channels)do c.eq.HighGain=c.high-(inside and 9 or 0)end
end
local wanted=(self.muted or v.failed)and 0 or garage and .3*(self.away or 1)or inside and .7 or .9
self.master=self.master+(wanted-self.master)*math.min(1,dt*7)
local rpm,drive=v.rpm,v.throttle
local f=(48+rpm*205)*(s.tone or 1)^.35
local load=drive*(v.shift>0 and .3 or 1)
local gain=(.55+.45*load)*(s.name=="NORD"and .9 or 1)
local weights={}
for i,b in ipairs(BANDS)do weights[i]=0 end
if f<=BANDS[1].f then weights[1]=1
else
for i=1,#BANDS-1 do
local a,b=BANDS[i],BANDS[i+1]
if f<=b.f or i==#BANDS-1 then
local t=math.clamp((f-a.f)/(b.f-a.f),0,1)
weights[i]=math.cos(t*math.pi/2)weights[i+1]=math.sin(t*math.pi/2)
break
end
end
end
for i,c in ipairs(engine)do
local w=weights[i]
c.src.Volume=self.master*gain*w*(i==1 and 1.7 or 1.45)*(inside and .85 or 1)
if not c.grit then
c.grit=Instance.new("DistortionSoundEffect")c.grit.Priority=3 c.grit.Parent=c.src
local comp=Instance.new("CompressorSoundEffect")comp.Threshold=-16 comp.Ratio=3 comp.Attack=.01 comp.Release=.12 comp.GainMakeup=2 comp.Priority=1 comp.Parent=c.src
end
c.grit.Level=.06+.26*load*math.clamp(rpm,0,1)
c.src.PlaybackSpeed=math.clamp(f/BANDS[i].f,.55,1.9)
c.eq.HighGain=c.high-(inside and 9 or 0)-(1-load)*6
c.eq.MidGain=load*3-1
c.eq.LowGain=(c.low or 0)+2+load*2
end
local air=math.clamp(math.abs(v.speed)/245,0,1.35)
tire.src.Volume=self.master*math.clamp((v.slide-.15)*.4,0,.45)
tire.src.PlaybackSpeed=.85+air*.25
local rubbing=(v.scrape or 0)
scrape.src.Volume=self.master*math.clamp(rubbing*.6,0,.45)
scrape.src.PlaybackSpeed=.8+air*.4
road.src.Volume=self.master*(v.surface=="grass"and .22 or v.surface=="dirt"and .26 or .1)*air
road.src.PlaybackSpeed=.55+air*.95
wind.src.Volume=self.master*.2*air*air
wind.src.PlaybackSpeed=.64+air*.48
local lifted=self.lastThrottle>.6 and drive<.2 and rpm>.5
local shifted=v.shift>0 and self.lastShift<=0 and rpm>.45 and drive>.4
if not garage and(lifted or shifted)then self:pop(shifted and 1 or math.random(2,4))self.crackle=.45 end
if self.crackle>0 then
self.crackle=self.crackle-dt
if drive<.15 and rpm>.4 and math.random()<dt*9 then self:pop(1)end
end
self.lastThrottle=drive self.lastShift=v.shift
local tunnel=v.edge and v.edge.k==1 and v.edge.s>12800 and v.edge.s<13290
reverb.WetLevel=(tunnel or v.edge and v.edge.tunnel)and -7 or -55
end
return mix
end
return Mixer

end)() end
MODS.Display=function(game,script,require) return (function()
local UI={}
local dark,navy,glass=0x090D13,0x181E27,0x2A313C
local fg,sub,ice,amber=0xF5FAFC,0xABBDCD,0xFFAE54,0xFF754B
local FONT=Enum.Font
local bold,heavy=FONT.GothamBold,FONT.GothamBlack
local U,xy=UDim2.fromOffset,Vector2.new
local function clock(t)
return string.format("%02d:%02d.%02d",math.floor(t/60),math.floor(t)%60,math.floor(t*100)%100)
end
UI.clock=clock
function UI.create(G,player,input,R,palette,action)
local color=G.color
local gui=Instance.new("ScreenGui")
gui.Name="NewYorkDrive"
gui.IgnoreGuiInset=true
gui.ResetOnSpawn=false
gui.DisplayOrder=20
gui.ZIndexBehavior=Enum.ZIndexBehavior.Sibling
gui.Parent=player:WaitForChild("PlayerGui")
local function radius(frame,r)
local arc=Instance.new("UICorner")
arc.CornerRadius=UDim.new(0,r)
arc.Parent=frame
end
local function base(t,p,x,y,w,h,c,alpha,r)
local o=Instance.new(t)
o.BorderSizePixel=0
o.Position=U(x,y)
o.Size=U(w,h)
o.BackgroundColor3=color(c or dark)
o.BackgroundTransparency=alpha or 0
if r then radius(o,r)end
o.Parent=p
return o
end
local function frame(p,...)return base("Frame",p,...)end
local function set(o,txt,size,c,align,font)
o.Font=font or bold
o.Text=txt
o.TextSize=size
o.TextColor3=color(c or fg)
o.TextXAlignment=align or Enum.TextXAlignment.Left
return o
end
local center=Enum.TextXAlignment.Center
local right=Enum.TextXAlignment.Right
local function label(p,x,y,w,h,txt,size,c,align,font)
return set(base("TextLabel",p,x,y,w,h,dark,1),txt,size,c,align,font)
end
local startButton
local function btn(p,x,y,w,h,text,key,sz,bg,fg0)
local o=set(base("TextButton",p,x,y,w,h,bg or navy,.065,11),text,sz or 17,fg0 or fg,center)
o.Name=key
o.Selectable=false
o.Activated:Connect(function()action(key)end)
return o
end
local root=frame(gui,0,0,1280,720,dark,1)
local scale=Instance.new("UIScale")
scale.Parent=root
local garage=frame(root,0,0,1280,720,dark,1)
local shade=frame(garage,0,0,713,720,dark)
local fade=Instance.new("UIGradient")
fade.Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,.01),NumberSequenceKeypoint.new(.47,.1),NumberSequenceKeypoint.new(1,1)})
fade.Parent=shade
local menu=frame(garage,48,90,402,567,dark,1)
local function brand(parent,x,y)
for i=0,2 do
local sl=frame(parent,x+6+i*10,y+6,6,19,i==2 and fg or ice)
sl.Rotation=22
end
label(parent,x+50,y,264,31,"N E W   Y O R K     D R I V E",17,fg,nil,heavy)
end
brand(menu,0,0)
local number=label(menu,0,60,324,20,"",15,ice)
local title=label(menu,-2,79,329,72,"",44,fg,nil,heavy)
local engine=label(menu,1,147,351,25,"",17,sub)
local stats={}
for i,desc in ipairs({"СКОРОСТЬ","РАЗГОН","СЦЕПЛЕНИЕ"})do
local y=185+i*26
label(menu,1,y-14,142,24,desc,13,sub)
frame(menu,133,y-5,181,5,glass,0,3)
local bar=frame(menu,133,y-5,181,5,ice,0,3)
stats[i]={fill=bar,value=label(menu,313,y-15,84,24,"",14,fg,right)}
end
local paints,chips={},{}
for i,c in ipairs(palette)do
local px=(i-1)%9*44
local ring=frame(menu,px,302+math.floor((i-1)/9)*50,40,40,fg,1,20)
local chip=btn(ring,3,3,34,34,"","paint"..i,14,c)
chip.BackgroundTransparency=0
chip:FindFirstChildOfClass("UICorner").CornerRadius=UDim.new(0,17)
paints[i]=ring
chip.TextSize=12 chips[i]=chip
end
label(menu,1,276,250,20,"ЦВЕТ КУЗОВА",13,sub)
label(menu,1,408,250,20,"ДИСКИ И ВИД",13,sub)
local rimBtn=btn(menu,0,434,127,43,"","rims",14,glass)
local stage=btn(menu,135,434,127,43,"","bay",14,glass)
btn(menu,270,434,127,43,"МАСШТАБ","zoom",14,glass)
startButton=btn(menu,0,494,397,56,"ВЫЕХАТЬ    →","start",21,ice,dark)
btn(menu,0,558,226,46,"В ПАРКИНГ","park",16,glass)
btn(menu,236,558,161,46,"КРАШ-ТЕСТ","test",15,glass)
local options=frame(garage,0,0,375,43,dark,1)
local time=btn(options,0,0,116,43,"УТРО","clock",14)
time.AutoButtonColor=false
local traffic=btn(options,123,0,128,43,"ТРАФИК  +","traffic",14)
local sound=btn(options,258,0,116,43,"ЗВУК  +","audio",14)
local quality=btn(options,0,51,182,40,"","quality",14)
local sense=btn(options,191,51,182,40,"","sense",14)
sense.Visible=input.TouchEnabled
local tune=btn(options,0,98,182,36,"НАСТРОЙКИ","tune",13)
local auto=btn(options,191,98,182,36,"АВТО","auto",13)
local extra=frame(options,0,141,374,173,dark,1)
local switches={}
for i,k in ipairs({"effects","shake","distance","density","range","stats","soft"})do
switches[k]=btn(extra,(i-1)%2*191,math.floor((i-1)/2)*43,182,37,"",k,13)
end
btn(extra,191,129,182,37,"АВТОРЫ","credits",13)
local compare=btn(menu,246,52,149,29,"СРАВНИТЬ","compare",12)
local against=label(menu,0,172,397,19,"",12,ice)
local soundDot=frame(sound,9,18,7,7,amber,0,4)
local note=label(garage,0,0,666,25,"",15,fg,right)
note.TextStrokeTransparency=.48
local best=label(garage,0,0,575,34,"",18,ice,right)
best.TextStrokeTransparency=.53
local hud=frame(root,0,0,1280,720,dark,1)
hud.Visible=false
local controls=frame(hud,0,0,370,45,dark,1)
btn(controls,0,0,113,45,"КАМЕРА","view",15)
btn(controls,121,0,118,45,"РЕМОНТ","reset",15)
btn(controls,247,0,122,45,"ДОМОЙ","garage",15)
btn(controls,246,53,123,39,"♪  МУЗЫКА","music",14,ice,dark)
local lampBtn=btn(controls,121,53,118,39,"ФАРЫ","lamps",14,glass)
btn(controls,0,53,113,39,"КАРТА","map",14,ice,dark)
local map=frame(hud,0,0,200,200,dark,.37,25)
local mapScale=Instance.new("UIScale")mapScale.Scale=.86 mapScale.Parent=map
local zoneName=label(map,0,7,200,23,"",13,ice,center)
local mapClock=label(map,0,154,200,22,"",14,ice,center)
mapClock.ZIndex=5
local playerIcon=label(map,83,93,34,33,"▲",23,fg,center)
playerIcon.ZIndex=4
local target=label(map,83,93,34,33,"◆",21,amber,center)
target.ZIndex=3
local lines={}
for i=1,112 do
local o=frame(map,0,0,1,4,0x87A0AD,.19)
o.AnchorPoint=xy(.5,.5)
o.Visible=false
lines[i]=o
end
local counter=frame(hud,0,0,206,206,dark,.32,106)
local revs={}
for i=0,64 do
local deg= -124+248*i/64
local a=math.rad(deg)
local tick=i%8==0
local len=tick and 16 or 9
local b=frame(counter,103+math.sin(a)*91,103-math.cos(a)*91,tick and 3.2 or 2,len,i>=55 and 0xFF5639 or fg,0,1)
b.AnchorPoint=xy(.5,.5)
b.Rotation=deg
revs[i+1]=b
if tick then
label(counter,92+math.sin(a)*72,93-math.cos(a)*72,22,20,tostring(i/8),13,i>=55 and amber or sub,center)
end
end
local needle=frame(counter,103,103,4,22,0xFF813A,0,2)
needle.AnchorPoint=xy(.5,.5)
local speed=label(counter,28,66,150,62,"000",52,fg,center,heavy)
label(counter,48,124,110,16,"К М / Ч",12,sub,center)
local gear=label(counter,87,145,32,31,"N",26,ice,center,heavy)
local tach=label(counter,29,177,148,18,"",12,sub,center)
local car=frame(counter,-67,50,53,102,dark,.32,21)
local panels,wheels={},{}
for i=1,6 do
panels[i]=frame(car,11+(i-1)%2*16,9+math.floor((i-1)/2)*29,14,26,sub,0,5)
end
for i=1,4 do wheels[i]=frame(car,i<3 and 3 or 44,i%2==1 and 18 or 64,6,19,fg,0,3)end
frame(car,14,32,25,11,navy,.1,3)
frame(car,14,60,25,9,navy,.1,3)
local damage=label(counter,-88,154,96,23,"",13,fg,center)
damage.TextStrokeTransparency=.43
local assist=label(counter,-82,28,85,19,"",13,ice,center)
assist.TextStrokeTransparency=.48
local head=frame(hud,0,0,324,61,dark,.46,13)
local event=label(head,4,2,316,28,"",18,ice,center)
local goal=label(head,4,29,316,25,"",15,fg,center)
local fuse=frame(head,12,57,300,3,ice,0,2)fuse.Visible=false 
local bench=frame(head,0,0,324,61,dark,1)
bench.Visible=false
local patch=btn(bench,0,0,137,61,"","patch",14)
local power=btn(bench,141,0,92,61,"","power",14)
btn(bench,237,0,87,61,"УДАР","load",15,ice,dark)
local banner=frame(hud,0,0,378,50,dark,.33,15)
local toast=label(banner,3,0,372,50,"",18,fg,center)
banner.Visible=false
local performance=label(hud,0,0,420,61,"",13,fg,center)
performance.TextStrokeTransparency=.18
performance.Visible=false
local hint=label(hud,0,0,700,25,"",15,fg,center)
hint.TextStrokeTransparency=.43
local left=frame(hud,0,0,237,112,dark,1)
local pedals=frame(hud,0,0,265,215,dark,1)
local touch=input.TouchEnabled
left.Visible=touch
pedals.Visible=touch
local active={}
local function hold(p,x,y,w,h,key,txt,c,ink,size)
local b=set(base("TextButton",p,x,y,w,h,c,.24,29),txt,size,ink,center)
b.Name=key
b.AutoButtonColor=false
b.Selectable=false
b.InputBegan:Connect(function(io)
local typ=io.UserInputType
if typ==Enum.UserInputType.Touch or typ==Enum.UserInputType.MouseButton1 then
active[io]={key,b,size}
b.BackgroundTransparency=.01
b.TextSize=size+2
end
end)
b.InputEnded:Connect(function(io)
if active[io]then b.BackgroundTransparency=.24 b.TextSize=size active[io]=nil end
end)
end
hold(left,0,0,108,109,"left","‹",glass,fg,55)
hold(left,117,0,108,109,"right","›",glass,fg,55)
hold(pedals,20,112,107,100,"brake","ТОРМОЗ",0x6B3844,fg,17)
hold(pedals,136,68,124,144,"gas","ГАЗ",ice,dark,24)
hold(pedals,0,29,127,73,"lock","РУЧНИК",glass,fg,17)
local function clear(io)
if active[io]then
local b=active[io][2]
b.BackgroundTransparency=.24
b.TextSize=active[io][3]
active[io]=nil
end
end
input.InputEnded:Connect(clear)
input.WindowFocusReleased:Connect(function()table.clear(active)end)
local overlay=frame(root,0,0,1280,720,dark,0)
local logo=frame(overlay,0,0,302,100,dark,1)
brand(logo,26,4)
frame(logo,0,63,302,4,glass)
local loadbar=frame(logo,0,63,1,4,ice)
local status=label(logo,0,83,302,22,"ПОДГОТОВКА ТРАССЫ",14,sub,center)
local ui={toastUntil=0,scale=1,touch=touch,gui=gui,portrait=false,width=1280,height=720,w=1280,h=720}
ui.clock=time
ui.mapClock=mapClock
local creditPanel
function ui:credits()
if creditPanel then creditPanel:Destroy()creditPanel=nil return end
local w,h=math.min(660,self.width-40),math.min(560,self.height-60)
creditPanel=frame(root,(self.width-w)/2,(self.height-h)/2,w,h,dark,.04,18)
creditPanel.ZIndex=60 creditPanel.Active=true
label(creditPanel,24,14,w-160,34,"АВТОРЫ МОДЕЛЕЙ И ЗВУКОВ",20,ice,nil,heavy).ZIndex=61
btn(creditPanel,w-134,14,112,36,"ЗАКРЫТЬ","credits",14).ZIndex=61
local list=base("ScrollingFrame",creditPanel,24,62,w-48,h-80,dark,1)
list.ZIndex=61 list.ScrollBarThickness=5 list.AutomaticCanvasSize=Enum.AutomaticSize.Y list.CanvasSize=UDim2.new()
local body=label(list,0,0,w-60,20,table.concat({
"Модели взяты с Sketchfab по лицензии Creative Commons Attribution 4.0 (CC BY 4.0) и переделаны для игры: упрощены, разрезаны на детали, знаки марок сняты, добавлены свои названия и номера. Авторы моделей не связаны с игрой и не одобряли её.",
"",
"МАШИНЫ",
"tiedtke  •  movartD  •  BlackSnow02  •  chiwei2333  •  ehabjundi5  •  armoredwave  •  haoliu95  •  Max-7215  •  evan.hiltz  •  Fishboe  •  mmcworks  •  TimBorozdin  •  DanielZhabotinsky  •  tiunov.se  •  kaleemullah550  •  fiendishfarlander76  •  kurojishi  •  arifxten3d  •  SeedOfLilith  •  maxhordin  •  yudhamfr  •  kirikom9000",
"",
"МЕБЕЛЬ И ИНТЕРЬЕРЫ",
"dylanheyes  •  5th-Dimension  •  undereality  •  klava88  •  snowvy  •  farhad.Guli  •  3dhdscan  •  Nathanson  •  AllQuad  •  CGlads  •  sundowndesign  •  boglarka4",
"",
"ГОРОД",
"DanielZhabotinsky — дома центра и таунхаусы",
"",
"СНАРЯЖЕНИЕ",
"TastyTony  •  dsamuta  •  MoxAlehin  •  Rotuma  •  kommanderkarl  •  haoliu95  •  FJH  •  WillyG99  •  ForevereQ  •  R4fsan_  •  evan4129",
"",
"ЗВУКИ",
"BigSoundBank (CC0), библиотека звуков Roblox",
"",
"Все марки, модели и номера машин в игре вымышлены.",
},"\n"),15,fg)
body.ZIndex=61 body.TextWrapped=true body.AutomaticSize=Enum.AutomaticSize.Y body.TextYAlignment=Enum.TextYAlignment.Top
body.Font=Enum.Font.Gotham
end
function ui:lamps(on)
lampBtn.Text=on and "ФАРЫ  ●"or "ФАРЫ  ○"
lampBtn.TextColor3=on and color(0xFFE9B0)or color(0xF1F5FB)
end
function ui:layout(w,h)
if self.laid and self.w==w and self.h==h or w<2 or h<2 then return end
self.w,self.h,self.laid=w,h,true
local vert=w/h<1.17
local factor=math.min(w/(vert and 680 or 1240),h/(vert and 1160 or 736))
local W,H=w/factor,h/factor
self.portrait,self.width,self.height,self.scale=vert,W,H,factor
scale.Scale=factor
root.Size=U(W,H)
overlay.Size,garage.Size,hud.Size=U(W,H),U(W,H),U(W,H)
logo.Position=U((W-302)/2,H*.5-50)
if vert then
shade.Size=U(W,757)
shade.Position=U(0,H-757)
fade.Rotation=-90
menu.Position=U(W/2-198,H-622)
else
shade.Size=U(727,H)
shade.Position=U(0,0)
fade.Rotation=0
menu.Position=U(math.max(38,W*.043),(H-604)*.5)
end
options.Position=U(W-402,math.max(61/factor,vert and 118 or 77))
note.Position=U(W-699,H-46)
note.Visible=not vert
best.Position=U(W-602,vert and 219 or H-90)
controls.Position=U(W-394,math.max(61/factor,vert and 109 or 77))
head.Position=U((W-324)*.5,vert and 217 or 71)
banner.Position=U((W-378)/2,vert and 290 or 147)
map.Position=U(27,touch and(vert and H-437 or math.max(93,61/factor))or H-200)
counter.Position=U(W-243,touch and H-451 or H-238)
performance.Position=U((W-420)*.5,vert and 193 or 44)
hint.Position=U((W-700)*.5,H-43)
hint.Visible=not touch and not vert
left.Position=U(33,H-155)
pedals.Position=U(W-302,H-254)
end
local samples,elapsed,slowest=0,0,0
function ui:sample(dt,skin)
if not performance.Visible then return end
samples=samples+1 elapsed=elapsed+dt slowest=math.max(dt,slowest)
if elapsed>=1 then
performance.Text=string.format("%.0f FPS    %.1f МС    ПИК %.1f МС",samples/elapsed,elapsed*1000/samples,slowest*1000)
if skin and skin.status then
local level=({"LOW","MEDIUM","HIGH","ULTRA"})[G.quality]
performance.Text=performance.Text..string.format("\nNYD 2 • R40   %s / v%s   %s%s\n%s • %s   %d/%d деталей   PBR %d   LOD0 %d",tostring(game.PlaceId),tostring(game.PlaceVersion),G.automatic and "AUTO "or "",level,skin.model,skin.status,skin.loaded,skin.total,skin.pbr,skin.hi)
end
samples,elapsed,slowest=0,0,0
end
end
function ui:meter()performance.Visible=not performance.Visible end
zoneName.InputBegan:Connect(function(io)
if io.UserInputType==Enum.UserInputType.Touch then ui:meter()end
end)
function ui:audioStatus(mix)
soundDot.BackgroundColor3=color(mix.muted and sub or mix:ready()and ice or amber)
end
function ui:progress(f)
overlay.Visible=f<1
loadbar.Size=U(302*f,4)
status.Text=f<.36 and "ПОДГОТОВКА ГОРОДА"or f<.89 and "ЗАГРУЗКА МАРШРУТА"or "ПРОГРЕВ ДВИГАТЕЛЯ"
if f>=1 then overlay.Visible=false end
end
function ui:key(key)
for _,info in pairs(active)do if info[1]==key then return true end end
return false
end
function ui:visit(activeVisit)gui.Enabled=not activeVisit table.clear(active)end
function ui:showMenu(show)
if creditPanel then creditPanel:Destroy()creditPanel=nil end
garage.Visible,hud.Visible=show,not show
banner.Visible=false
table.clear(active)
end
function ui:select(s,id,paint,route,timed,sky,flow,mix,record)
stage.Text=G.studio and "НА УЛИЦУ"or "В СТУДИЮ"
rimBtn.Text=({"ЗАВОДСКИЕ","БРОНЗА","СЕРЕБРО"})[G.rims or 1]
compare.Text=G.compare and "СБРОСИТЬ"or "СРАВНИТЬ"
against.Text=G.compare and string.format("К %s     %+d км/ч     %+.1f с до 100     %+d%% сцепл.",G.compare.series,s.top-G.compare.top,106/(s.accel-6)-106/(G.compare.accel-6),math.floor((s.grip-G.compare.grip)*80))or ""
title.Text=(s.title or s.name).." "..s.series
title.TextSize=#title.Text>9 and 37 or 43
engine.Text=s.owned==false and string.format("%s     •     $%s",s.kind,tostring(s.price):reverse():gsub("(%d%d%d)","%1,"):reverse():gsub("^,",""))or s.kind
if startButton then startButton.Text=s.owned==false and string.format("КУПИТЬ  $%s",tostring(s.price):reverse():gsub("(%d%d%d)","%1,"):reverse():gsub("^,",""))or "ВЫЕХАТЬ    →"end
number.Text="СТУДИЯ   /   ТЮНИНГ"
local vals={s.top/330,s.accel/55,s.grip/1.2}
local names={s.top.." км/ч",string.format("%.1f с",106/(s.accel-6)),math.floor(s.grip*80).."%"}
for i,v in ipairs(stats)do v.fill.Size=U(181*vals[i],5)v.value.Text=names[i]end
for i,o in ipairs(paints)do o.BackgroundTransparency=i==paint and 0 or 1 local need=G.career and G.career.locked(i)chips[i].Text=need and tostring(need)or ""chips[i].TextColor3=color(dark)chips[i].BackgroundTransparency=need and .62 or 0 end
quality.Text="ГРАФИКА   "..({"LOW","MEDIUM","HIGH","ULTRA"})[G.quality]
sense.Text="РУЛЬ   "..({"64%","85%","100%"})[flow.sense or 2]
if G.dayClock then time.Text=G.dayClock()end
auto.Text=G.automatic and "АВТО   ✓"or "АВТО"
extra.Visible=G.tune or false
switches.effects.Text=G.effects and "ЭФФЕКТЫ  +"or "ЭФФЕКТЫ  –"
switches.shake.Text=G.shake and "ТРЯСКА  +"or "ТРЯСКА  –"
switches.distance.Text=({"КАМЕРА   СПОРТ","КАМЕРА   СТАНДАРТ","КАМЕРА   ОБЗОР"})[G.distance]
switches.density.Text="ДЕТАЛИЗАЦИЯ    "..G.density.." / 5"
switches.range.Text="ПРОРИСОВКА    "..G.range.." / 5"
switches.stats.Text="ДИАГНОСТИКА / FPS"
switches.soft.Text=G.softBody==false and "КУЗОВ   ЖЁСТКИЙ"or "КУЗОВ   МЯГКИЙ"
traffic.Text=flow.enabled and "ТРАФИК  +"or "ТРАФИК  –"
sound.Text=mix.muted and "ЗВУК  –"or "ЗВУК  +"
note.Text=touch and "ВЕДИТЕ ПАЛЬЦЕМ, ЧТОБЫ ОСМОТРЕТЬ МАШИНУ"or "МЫШЬ   ОСМОТР      ENTER   ВЫЕХАТЬ      K   КРАШ-ТЕСТ"
if input.GamepadEnabled then note.Text="ПРАВЫЙ СТИК  ОСМОТР      A  ВЫЕХАТЬ      Y  КРАШ-ТЕСТ"end
best.Text=timed and(record and "ЛУЧШЕЕ    "..clock(record)or "ЦЕЛЬ    "..clock(R.routes[route].target))or ""
end
function ui:message(text,seconds,now)
toast.Text=text
banner.Visible=true
self.toastUntil=now+seconds
end
local cashPins={}
local pins={}
for _,poi in ipairs(R.points)do pins[#pins+1]=poi end
for _,s in ipairs(R.extra or{})do
if s.kind~="home"and s.kind~="store"and s.kind~="arms"and s.kind~="style"and s.kind~="dealer"and s.kind~="bank"then
pins[#pins+1]={p=s.p,icon=s.icon,color=0x10161E,name=s.name,emoji=true}
end
end
for i,poi in ipairs(pins)do
local point=frame(playerIcon.Parent,0,0,18,18,poi.color,0,poi.icon=="$"and 9 or 5)
point.Visible=false
point.ZIndex=2
label(point,0,0,18,18,poi.icon,14,dark,center,heavy)
cashPins[i]=point
end
local tapMap=base("TextButton",playerIcon.Parent,0,30,200,140,dark,1)tapMap.Text=""tapMap.ZIndex=6 tapMap.Selectable=false
tapMap.Activated:Connect(function()if G.openMap then G.openMap()end end)
local here=label(playerIcon.Parent,4,178,192,17,"",12,fg,center)
here.ZIndex=5
here.TextStrokeTransparency=.3
local function radar(v)
local closest,near=42^2,nil
for i,poi in ipairs(pins)do
local dx,dz=poi.p.X-v.x,poi.p.Z-v.z
local d=dx*dx+dz*dz
local pin=cashPins[i]
pin.Visible=math.abs(dx)<425 and math.abs(dz)<330
if pin.Visible then
pin.Position=U(91+dx*.176+(poi.icon=="Т"and 8 or poi.icon=="О"and -7 or 0),101+dz*.176)
if d<closest then closest=d near=poi end
end
end
here.Text=near and near.name or "НАЖМИТЕ — БОЛЬШАЯ КАРТА"
here.TextColor3=color(near and(near.emoji and ice or near.color)or fg)
here.TextSize=near and 13 or 10
local n=0
for _,e in ipairs(R.edges)do
local dx,dz=e.b.x-e.a.x,e.b.z-e.a.z
local ox,oz=e.a.x-v.x,e.a.z-v.z
if math.abs(ox)<420+e.len and math.abs(oz)<420+e.len then
local lower,upper=0,1
local function cut(p,q)
if math.abs(q)<.00001 then if math.abs(p)>415 then upper=-1 end return end
local a,b=(-415-p)/q,(415-p)/q
lower,upper=math.max(lower,math.min(a,b)),math.min(upper,math.max(a,b))
end
cut(ox,dx)cut(oz,dz)
if upper>lower and n<#lines then
n=n+1
local line=lines[n]
local mid=(lower+upper)*.5
line.Visible=true
line.Position=U(100+(ox+dx*mid)*.176,110+(oz+dz*mid)*.176)
line.Size=U((upper-lower)*e.len*.176+2,5)
line.Rotation=math.deg(math.atan2(dz,dx))
end
end
end
for i=n+1,#lines do lines[i].Visible=false end
end
local pedestrian=Instance.new("ScreenGui")
pedestrian.Name="NYDWalkingMap"
pedestrian.DisplayOrder=3 pedestrian.ResetOnSpawn=false pedestrian.Enabled=false
pedestrian.ZIndexBehavior=Enum.ZIndexBehavior.Sibling
pedestrian.Parent=gui.Parent
local oldVisit=ui.visit
local session=0
local saved
function ui:visit(hidden)
oldVisit(self,hidden)
session+=1
local token=session
if saved then
map.Parent=hud map.Position=saved mapScale.Scale=.86
pedestrian.Enabled=false saved=nil self.nextMap=nil
end
if not hidden or not player:GetAttribute("OnFoot")then return end
saved=map.Position
map.Parent=pedestrian map.Position=U(12,9)
mapScale.Scale=touch and .63 or .89
target.Visible=false
task.spawn(function()
while token==session and pedestrian.Parent and player:GetAttribute("OnFoot")do
local ch=player.Character
local p=ch and ch:FindFirstChild("HumanoidRootPart")
pedestrian.Enabled=p~=nil and p.Position.Y<100
if pedestrian.Enabled then
local look=p.CFrame.LookVector
playerIcon.Rotation=math.deg(math.atan2(look.X,-look.Z))
zoneName.Text="МИДТАУН"
radar({x=p.Position.X,z=p.Position.Z})
end
task.wait(.095)
end
end)
end
function ui:update(v,s,trial,score,now,dt)
local vel=math.floor(math.abs(v.speed)+.5)
speed.Text=string.format("%03d",vel)
gear.Text=v.speed<-.6 and "R"or vel<1 and "N"or tostring(v.gear)
tach.Text=string.format("%d RPM",math.floor(v.rpm*s.red/50)*50)
local function tint(x)return color(x>.75 and 0xFF482D or x>.32 and 0xFFA42B or x>.012 and 0xFFDA89 or 0xABD4CB)end
for i,b in ipairs(panels)do b.BackgroundColor3=tint(v.damage[i])end
for i,b in ipairs(wheels)do
b.BackgroundColor3=tint(v.corners[i])
b.BackgroundTransparency=v.corners[i]>.919 and .8 or 0
end
damage.Text=v.failed and "ОТКАЗ"or string.format("ДВС  %d%%",math.floor(100*(1-(v.engine or 0))))
damage.TextColor3=tint(v.failed and 1 or v.engine or 0)
assist.Text=v.abs and "ABS"or v.tc and "TC"or ""
local rpm=math.clamp(v.rpm*s.red/8500,0,1)
local deg=-124+248*rpm
needle.Rotation=deg
needle.Position=U(103+math.sin(math.rad(deg))*90,103-math.cos(math.rad(deg))*90)
for i,b in ipairs(revs)do b.BackgroundTransparency=i<=rpm*64+1 and 0 or i>55 and .31 or .63 end
if now>self.toastUntil then banner.Visible=false end
local gate=trial.active and trial.gates[trial.next]or nil
local dist=gate and math.sqrt((gate.x-v.x)^2+(gate.z-v.z)^2)or 0
local shown
bench.Visible=trial.bench==true and math.abs(v.speed)<=.5
event.Visible=not bench.Visible
goal.Visible=not bench.Visible
if bench.Visible then
patch.Text=trial.patchName
power.Text=trial.loadSpeed.." КМ/Ч"
end
if trial.bench then
event.Text=v.crashComplete and "ОСМОТР ПОВРЕЖДЕНИЙ"or "КРАШ-ТЕСТ"
goal.Text=v.crashComplete and "РЕМОНТ   /   ПОВТОРИТЬ"or "ДЕРЖИТЕ ГАЗ  •  ПРЯМО"
elseif gate then
event.Text=clock(trial.elapsed).."      "..trial.next.." / "..#trial.gates event.TextColor3=color(ice)
local bearing=math.atan2((gate.tx or gate.x)-v.x,v.z-(gate.tz or gate.z))-v.yaw
local angle=math.atan2(math.sin(bearing),math.cos(bearing))
local arrow=math.abs(angle)>2.24 and "РАЗВОРОТ"or angle<-.38 and "←  ВЛЕВО"or angle>.38 and "ВПРАВО  →"or "↑  ПРЯМО"
goal.Text=arrow.."     "..math.floor(dist*.28).." М"
else
local big,small,tint,left_ if G.career then big,small,tint,left_=G.career.line()end
event.Text=big or string.format("%06d   ОЧКОВ",math.floor(score))event.TextColor3=color(tint or ice)
goal.Text=small or string.format("%.2f КМ     /     %s",v.distance*.00028,s.series)
shown=left_
end
fuse.Visible=shown~=nil if shown then fuse.Size=U(300*shown,3)end
hint.Text=input.GamepadEnabled and "RT  ГАЗ    LT  ТОРМОЗ    X  РУЧНИК    Y  КАМЕРА    B  ДОМОЙ"or "WASD    /    ПРОБЕЛ   РУЧНИК     C   КАМЕРА     V   ОСМОТР     R   РЕМОНТ     G   ДОМОЙ     J   МУЗЫКА"
if v.edge then zoneName.Text=R.zone(v.edge,v.at)else zoneName.Text=v.surface=="grass"and "ГАЗОН"or v.surface=="dirt"and "ГРУНТ"or "СВОБОДНАЯ ЕЗДА"end
playerIcon.Rotation=math.deg(v.yaw)
if not gate and G.life and G.life.nav then
gate={x=G.life.nav.p.X,z=G.life.nav.p.Z}dist=math.sqrt((gate.x-v.x)^2+(gate.z-v.z)^2)
end
target.Visible=gate~=nil
if gate then
local f=math.min(.176,66/math.max(1,dist))
target.Position=U(83+(gate.x-v.x)*f,93+(gate.z-v.z)*f)
end
if self.nextMap and now<self.nextMap then return end
self.nextMap=now+.08
radar(v)
end
return ui
end
return UI

end)() end
MODS.Cops=function(game,script,require) return (function()

local Cops={}
local V,C=Vector3.new,CFrame.new
function Cops.count(stars)return math.clamp(stars*2,0,6)end
Cops.DAMAGE={6,9}
function Cops.chance(distance,speed,crouch)return math.clamp((.5-distance*.0048)*(1-.55*math.min(speed or 0,22)/22)*(crouch and .8 or 1),.05,.46)end
function Cops.trigger(a,s,t,hot,stars)
if a.aims~=hot then a.aims=hot if not a.arm then a.m:SetAttribute("Aim",hot or nil)end end
if not hot then if t-(a.seen or 0)>2.5 then a.aimAt=nil end return false end
a.seen=t
if not a.aimAt then a.aimAt=t+1.15+math.random()*.5 a.sure=0 a.burst=0 end
if t<a.aimAt or t<a.fire then return false end
if(a.burst or 0)==0 then
local busy=0 for _,o in ipairs(s)do if o~=a and(o.turn or 0)>t then busy+=1 end end
if busy>=math.max(1,stars-1)then return false end
a.turn=t+1.1
end
a.burst=(a.burst or 0)+1 a.sure=(a.sure or 0)+1
a.fire=t+(a.burst==1 and .26 or 1.9+math.random()*.9)
if a.burst>=2 then a.burst=0 end
return true
end
function Cops.contact(a,t,stars,onFoot,visible,distance,stopped)
if a.foot~=onFoot then a.foot=onFoot a.since=nil end
if stars~=1 or not visible or(not onFoot and not stopped)or distance>(onFoot and 6 or 11)then
a.since=nil return false
end
a.since=a.since or t
return t-a.since>=(onFoot and 2 or 3)
end
function Cops.dispatch(s,stamp,t)
if stamp and stamp>(s.stamp or 0)then
s.stamp=stamp s.arrived=true
return 2
end
if not s.arrived and t-s.start>=40 and t>=(s.nextFoot or 0)then
s.nextFoot=t+2
return 1
end
return 0
end
local function part(parent,name,size,cf,color)
local p=Instance.new("Part")
p.Name=name p.Size=size p.CFrame=cf p.Color=color p.Massless=true
p.CanCollide=false p.CanTouch=false p.CanQuery=false p.Parent=parent
return p
end
local function mount(model,limb,offset,size,color)
local p=part(model,"Uniform",size,limb.CFrame*offset,color)
local w=Instance.new("WeldConstraint")
w.Part0=limb w.Part1=p w.Parent=p
return p
end
local function officer(players)
local d=Instance.new("HumanoidDescription")
local navy=Color3.fromRGB(28,48,81)
local dark=Color3.fromRGB(23,29,44)
d.HeadColor=Color3.fromRGB(191,139,99)
d.LeftArmColor=navy d.RightArmColor=navy d.TorsoColor=navy
d.LeftLegColor=dark d.RightLegColor=dark
local m=players:CreateHumanoidModelFromDescriptionAsync(d,Enum.HumanoidRigType.R15)
d:Destroy()
m.Name="Midtown Patrol"m:SetAttribute("Police",true)
local h=m.Humanoid h.DisplayDistanceType=Enum.HumanoidDisplayDistanceType.None
h.WalkSpeed=10 h.BreakJointsOnDeath=false
m.PrimaryPart=m.HumanoidRootPart
mount(m,m.Head,C(0,.54,0),V(1.31,.37,1.24),navy)
mount(m,m.Head,C(0,.4,-.64),V(1.24,.08,.56),dark)
mount(m,m.UpperTorso,C(.46,.22,-.54),V(.23,.29,.085),Color3.fromRGB(248,191,73))
mount(m,m.LowerTorso,C(),V(2.14,.28,1.13),dark)
local tag=mount(m,m.UpperTorso,C(0,.19,.53),V(1.64,.53,.08),dark)
local gui=Instance.new("SurfaceGui",tag)gui.Face=Enum.NormalId.Back gui.MaxDistance=85
local label=Instance.new("TextLabel",gui)
label.Text="POLICE"label.TextScaled=true label.Font=Enum.Font.GothamBold
label.BackgroundTransparency=1 label.Size=UDim2.fromScale(1,1)label.TextColor3=Color3.new(1,1,1)
local pistol=mount(m,m.RightHand,C(0,-.2,-.39),V(.24,.28,1.15),dark)
pistol.Name="Sidearm"pistol.Transparency=1
return m
end
function Cops.start(store)
local R=require(store:WaitForChild("Region"))
local players=game:GetService("Players")
local storage=game:GetService("ServerStorage")
local pathfinding=game:GetService("PathfindingService")
local debris=game:GetService("Debris")
local group=Instance.new("Folder",workspace)group.Name="MidtownPatrol"
local squads,camera={},{}
local function clearCars(s)
for _,vehicle in ipairs(s.cars)do vehicle:Destroy()end
end
local function vehicle(s,cf)
local box=part(group,"PatrolVehicle",V(7.5,4.6,16),cf,Color3.new())
box.Transparency=1 box.Anchored=true box.CanQuery=true
table.insert(s.cars,box)
return box
end
local view=Instance.new("RemoteEvent")view.Name="PatrolView"
SRV(view):Connect(function(p,look)
if typeof(look)=="Vector3"and look.Magnitude<1.01 and look.Magnitude>.98 then
camera[p]={at=os.clock(),look=look}
end
end)
view.Parent=store
local wanted=BRIDGE("NYD_Wanted")
local function signal(op,p)
local ok,err=pcall(wanted.Invoke,wanted,op,p)
if not ok then warn("Patrol",err)end
end
local function cleanup(p)
for _,a in ipairs(squads[p]or{})do if a.h.Health>0 then a.m:Destroy()end end
if squads[p]then clearCars(squads[p])end
squads[p]=nil camera[p]=nil
if p.Parent then p:SetAttribute("PatrolAt",nil)end
end
players.PlayerRemoving:Connect(cleanup)
local prototype
repeat
local ok,obj=pcall(officer,players)
if ok then prototype=obj else warn("R15 patrol",obj)task.wait(7)end
until prototype
local function spawnAt(p,target,root)
local sample=camera[p]
local aim=sample and os.clock()-sample.at<2 and sample.look or root.CFrame.LookVector
local base=math.atan2(-aim.Z,-aim.X)
local filter=RaycastParams.new()
filter.FilterDescendantsInstances={group,p.Character}
filter.RespectCanCollide=true
for i=1,14 do
local angle=base+(math.random()-.5)*2.34
local point=target+V(math.cos(angle),0,math.sin(angle))*math.random(62,117)
local hit=workspace:Raycast(point+V(0,14,0),V(0,-26,0),filter)
if hit and hit.Normal.Y>.82 and math.abs(hit.Position.Y-target.Y)<7 then
local at=hit.Position+V(0,3.3,0)
if#workspace:GetPartBoundsInBox(C(at),V(3,5,3))==0 then return at end
end
end
end
local function deploy(p,s,at,t,slot)
local m=prototype:Clone()
m:SetAttribute("Target",p.UserId)
m:PivotTo(C(at))m.Parent=group
local h,r=m.Humanoid,m.PrimaryPart
r:SetNetworkOwner(nil)
local a={m=m,h=h,r=r,fire=t+1.2+math.random(),repath=0,slot=slot,arm=m:FindFirstChild("RightShoulder",true)}
if a.arm and not a.arm:IsA("Motor6D")then a.arm=nil end 
if a.arm then a.rest=a.arm.C0 end
local last=h.Health
h.HealthChanged:Connect(function(hp)
if hp<last and hp>0 then
a.flinch=os.clock()+.33
local push=m:GetAttribute("LastHit")
if typeof(push)=="Vector3"then r:ApplyImpulse(push*r.AssemblyMass*5)end
end
last=hp
end)
table.insert(s,a)
h.Died:Connect(function()
debris:AddItem(m,12)
pcall(function()
for _,j in ipairs(m:GetDescendants())do
if j:IsA("Motor6D")and j.Part0 and j.Part1 then
local a0=Instance.new("Attachment")a0.CFrame=j.C0 a0.Parent=j.Part0
local a1=Instance.new("Attachment")a1.CFrame=j.C1 a1.Parent=j.Part1
local b=Instance.new("BallSocketConstraint")b.Attachment0=a0 b.Attachment1=a1
b.LimitsEnabled=true b.UpperAngle=55 b.TwistLimitsEnabled=true b.TwistLowerAngle=-40 b.TwistUpperAngle=40 b.Parent=j.Part0
j.Enabled=false
end
end
local root=m:FindFirstChild("HumanoidRootPart")
if root then root.CanCollide=false end
for _,p in ipairs(m:GetDescendants())do if p:IsA("BasePart")and p~=root then p.CanCollide=true end end
local push=m:GetAttribute("LastHit")
local torso=m:FindFirstChild("UpperTorso")
if torso and typeof(push)=="Vector3"then torso:ApplyImpulse(push*torso.AssemblyMass*28)end
h:ChangeState(Enum.HumanoidStateType.Physics)
end)
end)
local anim=h:FindFirstChildOfClass("Animator")or Instance.new("Animator",h)
local tracks,current={}
for i,id in ipairs({507777826,507767714})do
local clip=Instance.new("Animation")
clip.AnimationId="rbxassetid://"..id
local ok,track=pcall(anim.LoadAnimation,anim,clip)
if ok then track.Looped=true tracks[i]=track end
clip:Destroy()
end
h.Running:Connect(function(speed)
local nextTrack=speed>1 and tracks[speed>12 and 2 or 1]or nil
if nextTrack~=current then
if current then current:Stop(.15)end
current=nextTrack
if current then current:Play(.14)end
end
if current then current:AdjustSpeed(math.clamp(speed/(speed>12 and 16 or 10),.5,1.3))end
end)
end
local function pursue(a,target,t,filter,s)
local origin=a.r.Position
local delta=target-origin
local flat=V(delta.X,0,delta.Z)
if flat.Magnitude<1.6 then a.h:MoveTo(origin)return end
if not a.lastPos or(origin-a.lastPos).Magnitude>2 then a.lastPos=origin a.stuckT=t end
if t-(a.stuckT or t)>3 and flat.Magnitude>8 then
a.route=nil a.goal=nil
a.h:MoveTo(target)
if t-a.stuckT>6 then a.stuckT=t a.lastPos=nil end
return
end
local obstacle=workspace:Blockcast(C(origin),V(3,3.8,3),flat,filter)
if obstacle and obstacle.Instance.Name=="PatrolVehicle"then
local car=obstacle.Instance.CFrame
local p=car:PointToObjectSpace(origin)
local dest=car:PointToObjectSpace(target)
local x,z=p.X>=0 and 6.7 or -6.7,p.Z>=0 and 11 or -11
if math.abs(p.X)<6 and math.abs(p.Z)>9 then x=dest.X>=0 and 6.7 or -6.7 end
if math.abs(p.X)>=6 and math.abs(p.Z)<10 then z=dest.Z>=0 and 11 or -11 end
a.h:MoveTo(car*V(x,1,z))
return
end
if not obstacle then a.goal=nil a.route=nil a.h:MoveTo(target)return end
if not a.busy and t>=a.repath and t>=s.pathAt then
s.pathAt=t+.15 a.repath=t+1.12 a.busy=true
task.spawn(function()
local path=pathfinding:CreatePath({AgentRadius=1.85,AgentHeight=5,AgentCanJump=false,WaypointSpacing=5})
local ok=pcall(path.ComputeAsync,path,origin,target)
if ok and path.Status==Enum.PathStatus.Success then a.route=path:GetWaypoints()a.goal=2 end
path:Destroy()a.busy=false
end)
end
local node=a.route and a.route[a.goal]
if node and(node.Position-origin).Magnitude<3.8 then a.goal+=1 node=a.route[a.goal]end
a.h:MoveTo(node and node.Position or origin)
end
local function shot(a,from,to)
local mid=(from+to)/2
if(from-to).Magnitude<.1 then return end
local beam=part(group,"Tracer",V(.046,.046,(from-to).Magnitude),CFrame.lookAt(mid,to),Color3.fromRGB(255,215,137))
beam.Anchored=true beam.Material=Enum.Material.Neon
debris:AddItem(beam,.085)
local s=Instance.new("Sound",a.r)
s.SoundId="rbxassetid://131047803039358"s.Volume=1.5 s.PlaybackSpeed=.97+math.random()*.06 s.RollOffMaxDistance=650 s.RollOffMinDistance=16
s:Play()debris:AddItem(s,4)
end
local function flank(a,target,t,s,filter)
local p=a.r.Position
local axis=V(target.X-p.X,0,target.Z-p.Z)
if axis.Magnitude<.1 then return p end
local side=axis.Unit:Cross(V(0,1,0))*(a.slot%2==0 and 1 or -1)
if t>=(a.change or 0)then
a.change=t+3.1+math.random()*1.7
a.hide=t+1.35 a.corner=nil
local score=48
for _,wall in ipairs(workspace:GetPartBoundsInBox(C(p),V(78,9,78)))do
if wall.Name=="PatrolCover"or wall.Name=="PatrolVehicle"then
for _,sx in ipairs({1,-1})do for _,sz in ipairs({1,-1})do
local vertex=wall.CFrame*V(sx*(wall.Size.X/2+2.6),0,sz*(wall.Size.Z/2+2.6))
local v=V(vertex.X,p.Y,vertex.Z)
local cost=(v-p).Magnitude+math.max(0,-(v-p):Dot(side))
if cost<score and(target-v).Magnitude<74 then
local blocked=workspace:Raycast(v,target-v,filter)
if blocked and blocked.Instance==wall then score=cost a.corner=v end
end
end end
end
end
end
if a.corner and t<a.hide then return a.corner end
local angle=(a.slot-1)*2.39996
local offset=V(math.sin(angle),0,math.cos(angle))*(6+a.slot%5)
return target-axis.Unit*21+offset+side*4
end
local function tick(p,t)
local stars=p:GetAttribute("Wanted")or 0
local foot=p:GetAttribute("OnFoot")==true
local char=p.Character
local root=char and char:FindFirstChild("HumanoidRootPart")
local human=char and char:FindFirstChildOfClass("Humanoid")
local car=p:GetAttribute("CarPos")
local target=foot and root and root.Position or car
if stars<1 or not root or not human or human.Health<=0 or typeof(target)~="Vector3"then
if squads[p]then cleanup(p)end
return
end
local s=squads[p]or{start=t,seen=0,cars={},pathAt=0}
squads[p]=s
if p:GetAttribute("InApartment")or p:GetAttribute("InStore")or target.Y>100 then
if next(s.cars)or#s>0 then cleanup(p)end
return
end
if typeof(car)=="Vector3"then
if not s.park then s.park=vehicle(s,C(car+V(0,2,0)))end
local drift=car-(s.last or car)
if drift.Magnitude>.55 or not s.still then
s.still=t s.last=car
if drift.Magnitude>.55 then s.yaw=math.atan2(-drift.X,-drift.Z)end
end
s.park.CFrame=C(car+V(0,2,0))*CFrame.Angles(0,s.yaw or 0,0)
end
local count=Cops.count(stars)
local saw=false
for i=#s,1,-1 do
local a=s[i]
local dist=(a.r.Position-target).Magnitude
if not a.m.Parent or a.h.Health<=0 or dist>204 or i>count or a.r.Position.Y< -30 then
if a.h.Health>0 then a.m:Destroy()end
table.remove(s,i)
continue
end
local filter=RaycastParams.new()
filter.FilterDescendantsInstances={a.m}
if(a.m:GetAttribute("Tased")or 0)>t then
a.since=nil a.burst=0 a.fire=t+.65
a.m.Sidearm.Transparency=1
continue
end
local from=a.m.Head.Position
local delta=target-from
local ray=workspace:Raycast(from,delta,filter)
local visible=dist<135 and(not ray or ray.Instance:IsDescendantOf(char)or(not foot and ray.Instance==s.park))
saw=saw or visible
local armed=stars>=2
local hurt=a.h.Health<55
local flinch=t<(a.flinch or 0)
a.h.WalkSpeed=flinch and 3 or(dist>28 and 16 or 10)*(hurt and(.58+.15*math.sin(9*t))or 1)
a.m.Sidearm.Transparency=armed and 0 or 1
if a.arm and not pcall(function()a.arm.C0=a.rest*CFrame.Angles(flinch and -.58 or armed and visible and 1.51 or 0,0,0)end)then a.arm=nil end
if not armed and visible and dist<42 and not a.called then
a.called=true
local bubble=Instance.new("BillboardGui",a.m.Head)
bubble.Size=UDim2.fromOffset(115,28)bubble.StudsOffset=V(0,2,0)
local text=Instance.new("TextLabel",bubble)
text.Size=UDim2.fromScale(1,1)text.BackgroundColor3=Color3.fromRGB(31,43,61)
text.BackgroundTransparency=.15 text.Text="Стоять!"text.TextSize=19 text.Font=Enum.Font.GothamBold
text.TextColor3=Color3.new(1,1,1)debris:AddItem(bubble,2)
end
if Cops.contact(a,t,stars,foot,visible,dist,s.still and t-s.still>.6)then
cleanup(p)signal("bust",p)return
end
local goal=target
if not foot and s.park then
local rel=s.park.CFrame:PointToObjectSpace(a.r.Position)
goal=s.park.CFrame*V(rel.X>0 and 6.8 or -6.8,1,math.clamp(rel.Z,-6,6))
end
if armed and visible and dist<57 then goal=flank(a,target,t,s,filter)end
if not armed and a.since then goal=a.r.Position end
pursue(a,goal,t,filter,s)
if Cops.trigger(a,s,t,armed and visible and not flinch and(foot or stars>=3)and dist<94,stars)then
local muzzle=a.m.RightHand.Position
local aim=target
if not foot and s.park then
aim=s.park.CFrame*V(a.slot%2==0 and 3 or -3,-1,((a.burst or 0)==1 and 5 or -5))
end
local accurate=a.sure>2 and math.random()<Cops.chance(dist,foot and root.AssemblyLinearVelocity.Magnitude or 0,foot and p:GetAttribute("Crouch"))
if not accurate then aim+=V(math.random(-5,5),4.8,0)end
local direction=aim-muzzle
if direction.Magnitude<.1 then continue end
local result=workspace:Raycast(muzzle,direction+direction.Unit*2,filter)
shot(a,muzzle,result and result.Position or aim)
if accurate and result then
if foot and result.Instance:IsDescendantOf(char)then R.damagePlayer(p,human,math.random(Cops.DAMAGE[1],Cops.DAMAGE[2]),muzzle)
elseif not foot and result.Instance==s.park then
local health=math.max(0,(p:GetAttribute("CarHealth")or 100)-4)
p:SetAttribute("CarHealth",health)
if health==0 then cleanup(p)pcall(wanted.Invoke,wanted,"bust",p,"wasted")return end
end
end
end
end
if saw and t>=s.seen then s.seen=t+.8 signal("seen",p)end
local arrived=p:GetAttribute("PatrolAt")
local stamp=p:GetAttribute("PatrolTime")
if not stamp or typeof(arrived)~="Vector3"or workspace:GetServerTimeNow()-stamp>6 or(arrived-target).Magnitude>170 then stamp=nil end
local n=Cops.dispatch(s,stamp,t)
if n==2 then
local vector=V(target.X-arrived.X,0,target.Z-arrived.Z)
local cf=C(arrived+V(0,2,0))*CFrame.Angles(0,math.atan2(-vector.X,-vector.Z),0)
vehicle(s,cf)
if#s.cars>5 then table.remove(s.cars,2):Destroy()end
while#s>count-2 do table.remove(s,1).m:Destroy()end
for _,side in ipairs({1,-1})do
local pos=cf*V(side*6.4,1.4,0)
for _,shift in ipairs({0,5,-5,10,-10})do
local candidate=cf*V(side*6.4,1.4,shift)
if#workspace:GetPartBoundsInBox(C(candidate),V(3,5,3))==0 then pos=candidate break end
end
deploy(p,s,pos,t,#s+1)
end
elseif n==1 and#s<count then
local at=spawnAt(p,target,root)
if at then deploy(p,s,at,t,#s+1)end
end
end
while group.Parent do
for _,p in ipairs(players:GetPlayers())do
local ok,err=pcall(tick,p,os.clock())
if not ok then warn("Midtown patrol",err)end
end
task.wait(.15)
end
end
return Cops

end)() end
MODS.Teller=function(game,script,require) return (function()

local Teller={}
local C,V=CFrame.new,Vector3.new
local cooldown=300
Teller.FEAR,Teller.CASH,Teller.PATIENCE,Teller.BONUS=2.2,5.5,4,.25
function Teller.step(job,dt,on)
if on then job.idle=0 else job.idle=(job.idle or 0)+dt end
job.pause=job.idle>.45
if job.stage==1 then
job.fear=math.clamp(job.fear+(job.pause and -dt*.35 or on and dt/Teller.FEAR or 0),0,1)
if job.fear>=1 then job.stage=2 return "alarm"end
if job.idle>Teller.PATIENCE then return "lost"end
else
if on then job.time=(job.time or 0)+dt end
job.bag=math.floor(job.total*math.min(1,math.floor((job.time or 0)/.5)*.5/Teller.CASH))
if(job.time or 0)>=Teller.CASH then job.bag=job.total return "done"end
if job.idle>Teller.PATIENCE then return "lost"end
end
end
function Teller.start(store)
local players=game:GetService("Players")
local R=require(store:WaitForChild("Region"))
local wallet=BRIDGE("NYD_Economy")
local Economy={add=function(player,amount,reason)
return wallet:Invoke("add",player,amount,reason)
end}
local storage=game:GetService("ServerStorage")
local wanted=BRIDGE("NYD_Wanted")
local shot=BRIDGE("NYD_Shot")
local limits={market={300,620},coffee={200,390},burger={285,480},gems={1100,1500},
pharmacy={575,870},fuel={650,980},bakery={215,430}}
local staff,alerted={},{}
local jobs,busy,openAt,away={},{},{},{} 
local remote=Instance.new("RemoteEvent")
remote.Name="ShopVisit"
local counters,firstStar={},{}
local function now()return workspace:GetServerTimeNow()end
local function free(p) 
local job=jobs[p]
if not job then return end
jobs[p]=nil busy[job.id]=nil
local counter=counters[job.id]
for k,v in pairs({Started=0,Robber=0,Stage=0,Fear=0,Bag=0,Pause=false})do counter:SetAttribute(k,v)end
return job
end
local function activeRoot(p)
local c=p.Character
local h=c and c:FindFirstChildOfClass("Humanoid")
local root=c and c:FindFirstChild("HumanoidRootPart")
if root and h and h.Health>0 and not h.SeatPart and not root.Anchored then return root end
end
local function gunOf(p)return p.Character and p.Character:FindFirstChildWhichIsA("Tool")end
local function inside(id,root)
local q=R.stores[id].frame:PointToObjectSpace(root.Position)
return math.abs(q.X)<23 and q.Z>0 and q.Z<23 and q.Y>-1 and q.Y<9
end
local function threat(p,id,root)
if not R.holdUp(gunOf(p),true)then return false end
local at=R.stores[id].frame*V(0,3,27)-root.Position local flat=V(at.X,0,at.Z)
if flat.Magnitude<.5 then return true end
local look=root.CFrame.LookVector
return V(look.X,0,look.Z).Unit:Dot(flat.Unit)>.72
end
local function begin(p,id)
if type(id)~="number"or not R.stores[id]or jobs[p]or busy[id]or(openAt[id]or 0)>now()then return end
local root,employee=activeRoot(p),staff[id]
if not root or p:GetAttribute("OnFoot")~=true or type(p:GetAttribute("Cash"))~="number"or not employee or employee.Health<=0 or not inside(id,root)or not R.holdUp(gunOf(p),true)then return end
local range=limits[R.stores[id].kind]
local job={id=id,stage=1,fear=0,bag=0,total=math.random(range[1],range[2]),start=now()}
jobs[p]=job busy[id]=p
local counter=counters[id]
counter:SetAttribute("Total",job.total)counter:SetAttribute("Robber",p.UserId)counter:SetAttribute("Stage",1)counter:SetAttribute("PanicUntil",now()+14)
return job
end
function Teller.hide(front,side)
side=side or(math.random()<.5 and 280 or -280)
local _,d=R.near(front.X,front.Z+side)
return front+V(0,0,(d or 0)<18 and -side or side) 
end
local function escape(p,sum,spot)
away[p]={sum=(away[p]and away[p].sum or 0)+sum,spot=spot,t=now()}p:SetAttribute("Getaway",1)
end
Teller.escape=escape
local function pay(p,job,part)
openAt[job.id]=now()+cooldown counters[job.id]:SetAttribute("NextOpen",openAt[job.id])
if job.bag<=0 then return end
local ok,paid=pcall(Economy.add,p,job.bag,"robbery")
if not ok or type(paid)~="number"then warn("Cash register credit failed",job.id)return end
if not p.Parent then return end
wanted:Invoke("add",p,1,"robbery")
local spot=Teller.hide(R.stores[job.id].frame*V(0,0,-6))
escape(p,job.bag,spot)
FIRE(remote,p,"paid",job.bag,spot,part and "part"or "all")
end
SRV(remote):Connect(function(p,op,id)if op=="threat"then begin(p,id)end end)
local function tick(p,dt)
local job=jobs[p]
if job then
local root,employee=activeRoot(p),staff[job.id]
local counter=counters[job.id]
if not root or p:GetAttribute("OnFoot")~=true then free(p) 
elseif not employee or employee.Health<=0 then free(p)pay(p,job,true)FIRE(remote,p,"say","КАССИР БОЛЬШЕ НЕ ПОМОЖЕТ")
elseif not inside(job.id,root)then free(p)if job.stage==2 then pay(p,job,true)end
else
local what=Teller.step(job,dt,threat(p,job.id,root))
if what=="alarm"then
counter:SetAttribute("Started",now())
if(p:GetAttribute("Wanted")or 0)<1 then wanted:Invoke("add",p,1,"alarm")else wanted:Invoke("seen",p)end
end
if what=="done"then free(p)pay(p,job)
elseif what=="lost"then
free(p)
if job.stage==2 then pay(p,job,true)else openAt[job.id]=now()+8 counter:SetAttribute("NextOpen",openAt[job.id])FIRE(remote,p,"say","КАССИР ПРИШЁЛ В СЕБЯ","ПОПРОБУЙТЕ ЕЩЁ РАЗ")end
else
counter:SetAttribute("Stage",job.stage)counter:SetAttribute("Fear",math.floor(job.fear*20)/20)counter:SetAttribute("Bag",job.bag)counter:SetAttribute("Pause",job.pause)
counter:SetAttribute("PanicUntil",now()+6)
end
end
end
local run=away[p]
if run then
local root=activeRoot(p)
local at=p:GetAttribute("OnFoot")and root and root.Position or p:GetAttribute("CarPos")
if not p:GetAttribute("Getaway")then away[p]=nil FIRE(remote,p,"over") 
elseif now()-run.t>300 then away[p]=nil p:SetAttribute("Getaway",nil)FIRE(remote,p,"over","СЛЕД ОСТЫЛ")
else
local calm=(p:GetAttribute("Wanted")or 0)==0
if not calm then
local here=typeof(at)=="Vector3"and V(at.X-run.spot.X,0,at.Z-run.spot.Z).Magnitude<14
local near=false
if here and not p:GetAttribute("Lost")then
local patrol=workspace:FindFirstChild("MidtownPatrol")
for _,m in ipairs(patrol and patrol:GetChildren()or{})do
local h,r=m:FindFirstChildOfClass("Humanoid"),m:FindFirstChild("HumanoidRootPart")
if h and r and h.Health>0 and(r.Position-at).Magnitude<45 then near=true break end
end
end
run.hid=here and(near and 0 or(run.hid or 0)+dt)or 0
p:SetAttribute("Getaway",here and near and .5 or 1+math.min(.99,math.floor(run.hid/2.5*20)/20))
if run.hid>=2.5 then wanted:Invoke("clear",p)calm=true end
end
if calm and now()-run.t>1 then
away[p]=nil p:SetAttribute("Getaway",nil)
local bonus=math.floor(run.sum*Teller.BONUS)
pcall(Economy.add,p,bonus,"getaway")FIRE(remote,p,"clean",run.sum,bonus)
end
end
end
end
Teller.tick=tick
local group=Instance.new("Model")
group.Name="MidtownRegisters"
group.ModelStreamingMode=Enum.ModelStreamingMode.Persistent
for id,site in ipairs(R.stores)do
local function guide(x,y,z,w,h,d)
local p=Instance.new("Part")
p.Name="ShopBoundary"p.Anchored=true p.Transparency=1 p.CastShadow=false
p.CanTouch=false p.Size=V(w,h,d)p.CFrame=site.frame*C(x,y,z)
p.Parent=group return p
end
guide(0,-.17,7,48,1,58)
guide(0,6,35,48,12,1)
for _,sign in ipairs({-1,1})do
guide(sign*23.5,6,7,1,12,58)
guide(sign*14,6,0,20,12,.8)
guide(sign*19,3,16,6,6,25)
if site.kind=="coffee"or site.kind=="burger"or site.kind=="bakery"then
for _,z in ipairs({15,24})do guide(sign*12,1.7,z-.7,5.2,3.15,5.4)end
elseif site.kind=="fuel"then guide(sign*16,3,-15,4,6,3)end
end
guide(0,2,24,21,3.7,4)
local counter=guide(0,4.4,22,1,1,1)
counter.Name="Till"..id counter.CanCollide=false counter.CanQuery=false
for _,k in ipairs({"Started","Robber","NextOpen","Stage","Fear","Bag","Total"})do counter:SetAttribute(k,0)end
counters[id]=counter
task.spawn(function()
local bank=game:GetService("ReplicatedStorage"):WaitForChild("MidtownPeople")
while true do
local pool=bank:GetChildren()
if#pool==0 then task.wait(1)continue end
local model=pool[1+(id+1)%#pool]:Clone()
model.Name="Clerk_"..id
model:SetAttribute("Cashier",id)
local h=model:FindFirstChildOfClass("Humanoid")
local root=model.PrimaryPart
game:GetService("CollectionService"):AddTag(model,"NYDActor") 
model:PivotTo(site.frame*C(0,.37+model:GetAttribute("Lift"),27))
model.Parent=workspace
staff[id]=h
counter:SetAttribute("Staff",true)
local idle=Instance.new("Animation")idle.AnimationId="rbxassetid://507766666"
local anim=h:FindFirstChildOfClass("Animator")or Instance.new("Animator",h)
local ok,track=pcall(anim.LoadAnimation,anim,idle)
if ok then track.Looped=true track:Play()end
local last
while h.Health>0 and model.Parent do
local t=now()
local job=busy[id]and jobs[busy[id]]
local stage=job and(job.pause and 1 or job.stage)or(counter:GetAttribute("PanicUntil")or 0)>t and 1 or 0
if stage~=last then
model:SetAttribute("Hands",stage)
last=stage
end
task.wait(.15)
end
staff[id]=nil counter:SetAttribute("Staff",false)
if model.Parent then
root.CFrame=root.CFrame*C(0,-2.14,0)*CFrame.Angles(1.47,0,0)
task.wait(8)model:Destroy()
end
task.wait(35)
end
end)
local prompt=Instance.new("ProximityPrompt")
prompt.Name="Robbery"prompt.ObjectText=site.name prompt.ActionText="Ограбить"
prompt.MaxActivationDistance=8 prompt.HoldDuration=.15 prompt.RequiresLineOfSight=false
prompt.KeyboardKeyCode=Enum.KeyCode.E prompt.GamepadKeyCode=Enum.KeyCode.ButtonY
prompt.Enabled=true prompt.Parent=counter
TRIG(prompt):Connect(function(p)begin(p,id)end)
end
local function watch(p)
local before=p:GetAttribute("Wanted")or 0
p:GetAttributeChangedSignal("Wanted"):Connect(function()
local value=p:GetAttribute("Wanted")or 0
if value==1 and before==0 then firstStar[p]=now()end
before=value
end)
end
players.PlayerAdded:Connect(watch)
for _,p in ipairs(players:GetPlayers())do watch(p)end
shot.Event:Connect(function(p,origin)
local root=activeRoot(p)
if not root or typeof(origin)~="Vector3"or(origin-root.Position).Magnitude>14 then return end
for id,site in ipairs(R.stores)do
local q=site.frame:PointToObjectSpace(root.Position)
if math.abs(q.X)<24 and q.Z>0 and q.Z<35 and q.Y>0 and q.Y<14 then
local t=now()
counters[id]:SetAttribute("PanicUntil",t+6)
if jobs[p]and jobs[p].stage==1 then jobs[p].fear=1 end 
if not jobs[p]and t>=(alerted[p]or 0)then
alerted[p]=t+6
if(p:GetAttribute("Wanted")or 0)~=1 or t-(firstStar[p]or 0)>.35 then
wanted:Invoke("add",p,1,"shop_shot")
end
end
break
end
end
end)
group.Parent=workspace
remote.Parent=store
task.spawn(Teller.bank,store,R,wallet,wanted,shot,remote)
players.PlayerRemoving:Connect(function(p)free(p)away[p]=nil alerted[p]=nil firstStar[p]=nil end)
task.spawn(function()
local last=os.clock()
while remote.Parent do
task.wait(.1)
local t=os.clock()local dt=math.min(t-last,.3)last=t
for _,p in ipairs(players:GetPlayers())do
local ok,err=pcall(tick,p,dt)
if not ok then warn("[NYD] robbery: "..tostring(err))free(p)end
end
end
end)
end
Teller.DRILL,Teller.LEAVE=14,8
function Teller.vault()
local state={closed=0}
function state.begin(p,t)
if state.job or t<state.closed then return end
state.job={p=p,t=t,part=0,out=0,stage=1,left=3,taken={}}
return state.job
end
function state.cancel(job)if state.job==job then state.job=nil end end
function state.work(job,dt,near) 
if near then job.out=0 job.part=math.min(1,job.part+dt/Teller.DRILL)else job.out+=dt end
if job.part>=1 then job.stage=2 return "open"end
if job.out>Teller.LEAVE then return "lost"end
end
return state
end
function Teller.bank(store,R,wallet,wanted,shots,remote)
local f=R.bank.frame
local bank=Instance.new("Model")
bank.Name="TideBank"
bank.ModelStreamingMode=Enum.ModelStreamingMode.Atomic
local M=Enum.Material
local dark,cream,brass,cyan,white=0x142932,0xC9BDA9,0xC99857,0x159A95,0xFFEDD3
local function color(n)return Color3.fromRGB(math.floor(n/65536),math.floor(n/256)%256,n%256)end
local function b(x,y,z,w,h,d,c,mat,ghost,rot)
local p=Instance.new("Part")
p.Size=V(w,h,d)p.CFrame=f*C(x,y,z)*(rot or C())
p.Anchored=true p.Color=color(c)p.Material=mat or M.Metal
p.CanTouch=false p.CanCollide=not ghost p.CanQuery=not ghost
p.Parent=bank
return p
end
local function sign(p,name,tint)
local g=Instance.new("SurfaceGui",p)
g.LightInfluence=.1 g.MaxDistance=325
g.CanvasSize=Vector2.new(900,170)
local t=Instance.new("TextLabel",g)
t.BackgroundTransparency=1 t.Size=UDim2.fromScale(1,1)t.Font=Enum.Font.GothamBold
t.TextColor3=color(tint)t.TextScaled=true t.Text=name
return t
end
b(0,0,52,112,.54,104,cream,M.Marble)
b(0,18,52,112,1,104,dark)
b(0,9,92,112,18,24,cream,M.Concrete)
for _,side in ipairs({-1,1})do
b(45*side,9,40,22,18,80,cream,M.Marble)
b(20*side,8,0,28,16,.6,0x496975,M.Glass).Transparency=.45
for j=0,3 do b((6+j*9)*side,8,-.4,.68,16,1.2,brass)end
for j=0,1 do
local x=(37+j*14)*side
b(x,8.5,-1.7,3,17,3,cream,M.Marble)
b(x,8.5,-3.3,.51,16,.29,brass)
end
b(side*20,7.5,59,28,16,2,0x515C61,M.DiamondPlate)
for k=1,5 do
b(side*9,17.33,10*k,14,.18,.65,white,M.Neon,true)
b(side*24,9,10*k,2.1,17,2.1,cream,M.Marble)
end
for j=0,2 do
local z=17+j*11
b(side*18,2,z,4,4,10.8,dark)
b(side*18,4,z,4.6,.4,10.8,brass)
b(side*18,7.4,z, .36,6.4,10.3,0x5D96A5,M.Glass).Transparency=.65
b(side*19,5,z,1.3,1.4,2.5,dark)
b(side*16,4,z-5.3,.4,8,.4,brass)
end
for k=1,3 do
local x=side*18
local z=17+(k-1)*11
sign(b(x,10.8,z,1.3,1.8,9,dark,nil,true,CFrame.Angles(0,side*math.pi/2,0)),"TELLER   0"..(k+(side==1 and 3 or 0)),cream)
b(side*22.6,2.4,z,6,4.7,.3,dark)
local t=b(side*20,16,17*k,3,.3,3,white,M.Neon,true)
local l=Instance.new("PointLight",t)l.Range=31 l.Brightness=1.1 l.Color=color(white)
end
for j=0,4 do b(side*11,2+j*2.9,77,18,2.65,4,0x71777A,M.DiamondPlate)end
end
b(0,.29,29,14,.08,58,0x165555,M.Fabric,true)
b(0,13,-2,34,4,4,dark)
sign(b(0,13,-4.1,26,3.8,.24,dark),"T I D E    B A N K",white)
b(0,10.84,-2,34,.18,4,cyan,M.Neon,true)
sign(b(0,14,57,28,3,.8,dark),"PRIVATE   /   VAULT",brass)
local door=Instance.new("Model",bank)
local function slab(p)p.Parent=door return p end
slab(b(0,6.1,59,12,12,1.6,0x364146))
for j=1,3 do
local d=12-j*1.8
slab(b(0,6,58-j*.42,.62,d,d,j==2 and brass or 0x859198,M.Metal,false,CFrame.Angles(0,math.pi/2,0))).Shape=Enum.PartType.Cylinder
end
for j=0,3 do slab(b(0,6,56.2,.36,5,.44,dark,M.Metal,true,CFrame.Angles(0,0,j*.7854)))end
local shut=door:GetPivot()
local panel=b(7.7,4.7,56.7,2.8,3.5,1.6,dark)
local lamp=b(7.7,5.55,55.8,2.3,.45,.2,cyan,M.Neon,true)
for i=-1,1 do for j=1,3 do b(7.7+i*.57,5-j*.45,55.8,.35,.29,.2,white,M.Metal,true)end end
local pad=Instance.new("ProximityPrompt",panel)
pad.ActionText="Взломать хранилище"pad.ObjectText="TIDE BANK"pad.HoldDuration=.3
pad.MaxActivationDistance=8 pad.RequiresLineOfSight=false pad.GamepadKeyCode=Enum.KeyCode.ButtonY
local clock=sign(b(8,9,57,7,2,.61,dark),"LOCKED",white)
local alarm=Instance.new("Sound",panel)
alarm.SoundId="rbxasset://sounds/electronicpingshort.wav"alarm.Volume=.76 alarm.Looped=true alarm.RollOffMaxDistance=135
local bags={}
for i=-1,1 do
local bag=b(i*3.5,1.5,64,3,2.83,2.5,0x756748,M.Fabric,true)
bag.Shape=Enum.PartType.Ball
local tie=b(i*3.5,2.87,64,1,.48,1,brass,M.Fabric,true)
sign(bag,"$",white)
table.insert(bags,{bag,tie})
end
bank.Parent=workspace
local state=Teller.vault()
local function now()return workspace:GetServerTimeNow()end
local function root(p)
if not p.Parent then return end
local c=p.Character
local h=c and c:FindFirstChildOfClass("Humanoid")
if p:GetAttribute("OnFoot")and h and h.Health>0 and not h.SeatPart then return c:FindFirstChild("HumanoidRootPart")end
end
local function valid(p)
local r=root(p)
if not r or r.Anchored or(r.Position-panel.Position).Magnitude>8.6 then return false end
local q=f:PointToObjectSpace(r.Position)
local gun=p.Character:FindFirstChildWhichIsA("Tool")
return q.Z<57 and q.Y>0 and q.Y<10 and R.holdUp(gun,true)and p:GetAttribute("Cash")~=nil
end
local citizens={}
local guard,threat,panic,nextShot=nil,nil,0,0
local warned,warned0=0,nil
local function alert(p)
threat=p panic=now()+14
bank:SetAttribute("PanicUntil",panic)
if not alarm.IsPlaying then alarm:Play()end
end
shots.Event:Connect(function(p)
local r=root(p)
if not r then return end
local q=f:PointToObjectSpace(r.Position)
if math.abs(q.X)<34 and q.Y>0 and q.Y<17 and q.Z>0 and q.Z<80 then alert(p)end
end)
local function reset()for k,v in pairs({StartTime=0,User=0,Stage=0,Part=0,Left=0,Pause=false})do bank:SetAttribute(k,v)end end
TRIG(pad):Connect(function(p)
local t=now()
if valid(p)and state.begin(p,t)then
bank:SetAttribute("StartTime",t)bank:SetAttribute("User",p.UserId)bank:SetAttribute("Stage",1)bank:SetAttribute("Part",0)
alert(p)pcall(wanted.Invoke,wanted,"add",p,2,"tide_alarm")
end
end)
task.spawn(function()
local pool=game:GetService("ReplicatedStorage"):WaitForChild("MidtownPeople")
repeat task.wait(.5)until#pool:GetChildren()>0
local function actor(x,z,angle,id)
local models=pool:GetChildren()
local m=models[1+id%#models]:Clone()
local cf=f*C(x,m:GetAttribute("Lift")+.28,z)*CFrame.Angles(0,angle,0)
m:PivotTo(cf)m.Parent=workspace
return m,cf
end
for i=1,4 do
local m,cf=actor(i%2==0 and 11 or -11,10+i*7,i%2==0 and -1.57 or 1.57,i)
table.insert(citizens,{m,cf})
end
for _,side in ipairs({-1,1})do actor(side*21,28,side*1.57,0)end
while bank.Parent do
guard=actor(-12,48,0,4)
guard.Name="Tide Security"
local badge=Instance.new("BillboardGui",guard.Head)
badge.Size=UDim2.fromOffset(85,18)badge.StudsOffset=V(0,1.6,0)badge.MaxDistance=47
local tag=Instance.new("TextLabel",badge)tag.Size=UDim2.fromScale(1,1)
tag.Text="ОХРАНА"tag.TextColor3=color(cream)tag.BackgroundColor3=color(dark)
guard:SetAttribute("Guard",true)guard:SetAttribute("Aim",true)game:GetService("CollectionService"):AddTag(guard,"NYDActor")
local gun=Instance.new("Part")
gun.Size=V(.25,.33,1.26)gun.Color=color(dark)gun.CanCollide=false gun.CanQuery=false gun.Massless=true
gun.CFrame=guard.RightHand.CFrame*C(0,-.12,-.41)gun.Parent=guard
local weld=Instance.new("WeldConstraint",gun)weld.Part0=guard.RightHand weld.Part1=gun
repeat task.wait(.4)until guard.Humanoid.Health<=0
guard:PivotTo(guard:GetPivot()*C(0,-2.1,0)*CFrame.Angles(1.56,0,0))
task.wait(9)guard:Destroy()guard=nil
task.wait(90)
end
end)
local down,step=false,0
while bank.Parent do
task.wait(.12)
local t=now()
local job=state.job
if job then
local r=root(job.p)
local q=r and f:PointToObjectSpace(r.Position)
if not r then state.cancel(job)reset()if job.stage==2 then state.closed=t+900 end 
elseif job.stage==1 then
local near=(r.Position-panel.Position).Magnitude<24 and q.Z>30
local what=state.work(job,.12,near)
bank:SetAttribute("Part",math.floor(job.part*50)/50)bank:SetAttribute("Pause",not near)panic=math.max(panic,t+8)
if what=="lost"then state.cancel(job)reset()FIRE(remote,job.p,"say","ВЗЛОМ СОРВАН")
elseif what=="open"then
state.closed=t+900 bank:SetAttribute("NextOpen",state.closed)job.sum=math.random(15000,30000)job.limit=t+60 job.got=0
bank:SetAttribute("Stage",2)bank:SetAttribute("Left",3)pad.Enabled=false
pcall(wanted.Invoke,wanted,"add",job.p,2,"tide_vault")
end
else
for i=1,3 do
if not job.taken[i]and t-(state.closed-900)>1.2 and V(q.X-(i-2)*3.5,0,q.Z-64).Magnitude<2.9 then
job.taken[i]=true job.left-=1
local sum=i==3 and job.sum-2*math.floor(job.sum/3)or math.floor(job.sum/3)
local ok,balance=pcall(wallet.Invoke,wallet,"add",job.p,sum,"tide_vault")
if ok and type(balance)=="number"then job.got+=sum FIRE(remote,job.p,"bag",sum,3-job.left)else warn("Vault credit unavailable")end
bank:SetAttribute("Left",job.left)
end
end
if job.left<=0 or t>job.limit or(q.Z<-8 and job.got>0)then
if job.got>0 then local spot=Teller.hide(f*V(0,0,-6))Teller.escape(job.p,job.got,spot)FIRE(remote,job.p,"paid",job.got,spot,"all")end
bags.taken=job.taken state.cancel(job)reset()
end
end
end
local hot=t<panic
if down~=hot then
down=hot
if not hot then alarm:Stop()end
for _,a in ipairs(citizens)do
a[1]:PivotTo(hot and a[2]*C(0,-2.1,0)*CFrame.Angles(-1.56,0,0)or a[2])
end
end
if hot and threat and t>=nextShot and guard and guard.Humanoid.Health>0 and(guard:GetAttribute("Tased")or 0)<=os.clock()then
nextShot=t+1.8
local r=root(threat)
if r and(r.Position-guard.Head.Position).Magnitude<68 then
local delta=r.Position-guard.Head.Position
local flat=V(delta.X,0,delta.Z)
local at=guard:GetPivot().Position
if flat.Magnitude>.1 then guard:PivotTo(CFrame.lookAt(at,at+flat))end
local filter=RaycastParams.new()filter.FilterDescendantsInstances={guard}
local hit=workspace:Raycast(guard.Head.Position,delta+delta.Unit*2,filter)
if hit and hit.Instance:IsDescendantOf(threat.Character)then
local snd=Instance.new("Sound",guard.RightHand)
snd.SoundId="rbxassetid://126947639420129"snd.PlaybackRegionsEnabled=true
snd.PlaybackRegion=NumberRange.new(0,.7)snd.RollOffMaxDistance=90 snd:Play()
game:GetService("Debris"):AddItem(snd,1)
warned=(t-(warned0 or -99)>6)and 0 or warned warned0=t warned+=1
if warned>2 and math.random()<.42-.012*math.min(r.AssemblyLinearVelocity.Magnitude,20)then R.damagePlayer(threat,threat.Character.Humanoid,math.random(6,9),guard.Head.Position)end
end
end
end
local left=math.ceil(state.closed-t)
local occupied=false
if step>0 then
for _,p in ipairs(game:GetService("Players"):GetPlayers())do
local r=root(p)
if r then
local q=f:PointToObjectSpace(r.Position)
if q.Z>=55 and q.Z<81 and math.abs(q.X)<34 and q.Y>0 and q.Y<18 then occupied=true break end
end
end
end
local nextStep=math.clamp(step+((left>880 or occupied or state.job and state.job.stage==2)and .1 or -.1),0,1)
if nextStep~=step then
step=nextStep
door:PivotTo(shut+f.RightVector*(-12.5*step))
end
for i,pair in ipairs(bags)do
local gone=state.job and state.job.taken[i]or not state.job and bags.taken and bags.taken[i]
local alpha=gone and left>0 and 1 or 0
pair[1].Transparency=alpha pair[2].Transparency=alpha
pair[1].SurfaceGui.Enabled=alpha==0
end
pad.Enabled=left<=0 and not state.job
clock.Text=left>0 and string.format("%02d:%02d",math.floor(left/60),left%60)or state.job and "ALARM"or "LOCKED"
lamp.Color=color(hot and math.floor(t*4)%2==0 and 0xEF4E34 or cyan)
end
end
return Teller

end)() end
MODS.Life=function(game,script,require) return (function()

local Life={PLATES=400,ENTRY=500,SPEED={150,210,265},DRIFT={900,2400,5200}}
local V,C,A=Vector3.new,CFrame.new,CFrame.Angles
local pi=math.pi
Life.tracks={
{name="ТАЙМС-СКВЕР",laps=2,nodes={{-640,1850},{-640,2600},{170,2600},{170,1850}},cars={"asti_v3","tozzo_v3","zhiga_v3"},skill=.9},
{name="ИСТ-САЙД",laps=2,nodes={{1840,1100},{1840,1850},{810,1850},{810,1100}},cars={"kirir_v3","phoenix_v3","tozzo_v3"},skill=.95},
{name="БОЛЬШОЙ КРУГ",laps=1,nodes={{-2010,4250},{-2010,1100},{1840,1100},{1840,4250}},cars={"saba_v3","coupe_v3","porsche911_v3"},skill=1.04},
{name="БРОДВЕЙ",laps=1,nodes={{-1380,1100},{-1380,4250},{-640,4250},{-640,1100}},cars={"kirir_v3","iron_v3","coupe_v3"},skill=.99},
}
for _,t in ipairs(Life.tracks)do
local n,sum=#t.nodes,0
for i,a in ipairs(t.nodes)do local b=t.nodes[i%n+1]sum+=math.abs(a[1]-b[1])+math.abs(a[2]-b[2])end
t.length=sum-n*(2-pi/2)*42
end
function Life.path(R,t)
if t.path then return t.path end
local n,r=#t.nodes,42
local pts={}
local function put(x,z)local l=pts[#pts]if not l or(l.x-x)^2+(l.z-z)^2>1 then pts[#pts+1]={x=R.origin+x,z=z}end end
local a,b=t.nodes[1],t.nodes[2]
put((a[1]+b[1])/2,(a[2]+b[2])/2)
for k=1,n do
local p,q,w=t.nodes[k],t.nodes[k%n+1],t.nodes[(k+1)%n+1]
local ux,uz=q[1]-p[1],q[2]-p[2]local ul=math.sqrt(ux*ux+uz*uz)ux,uz=ux/ul,uz/ul
local vx,vz=w[1]-q[1],w[2]-q[2]local vl=math.sqrt(vx*vx+vz*vz)vx,vz=vx/vl,vz/vl
for i=0,10 do
local g=i/10*pi/2
put(q[1]-ux*r*(1-math.sin(g))+vx*r*(1-math.cos(g)),q[2]-uz*r*(1-math.sin(g))+vz*r*(1-math.cos(g)))
end
end
pts[#pts+1]={x=pts[1].x,z=pts[1].z}
local out,len={},0
local seg={}
for i=1,#pts-1 do local d=math.sqrt((pts[i+1].x-pts[i].x)^2+(pts[i+1].z-pts[i].z)^2)seg[i]={s=len,d=d}len+=d end
local count=math.floor(len/12)local step=len/count
local j=1
for i=0,count-1 do
local s=i*step
while j<#seg and seg[j].s+seg[j].d<=s do j+=1 end
local f=(s-seg[j].s)/seg[j].d
out[i+1]={x=pts[j].x+(pts[j+1].x-pts[j].x)*f,z=pts[j].z+(pts[j+1].z-pts[j].z)*f}
end
for i,p in ipairs(out)do
local q=out[i%count+1]
p.yaw=math.atan2(q.x-p.x,-(q.z-p.z))
end
for i,p in ipairs(out)do
local q=out[(i+1)%count+1]
local bend=math.abs((q.yaw-p.yaw+pi)%(2*pi)-pi)/(step*2)
p.top=bend>.002 and math.min(300,math.sqrt(118/bend))or 300
end
for _=1,2 do for i=count,1,-1 do local q=out[i%count+1]out[i].top=math.min(out[i].top,math.sqrt(q.top^2+2*62*step))end end
t.path={pts=out,len=len,step=step,count=count}
return t.path
end
function Life.at(path,s)
s=s%path.len
local k=s/path.step
local i=math.floor(k)%path.count
local p,q=path.pts[i+1],path.pts[(i+1)%path.count+1]
local f=k-math.floor(k)
local turn=(q.yaw-p.yaw+pi)%(2*pi)-pi
return p.x+(q.x-p.x)*f,p.z+(q.z-p.z)*f,p.yaw+turn*f,p.top+(q.top-p.top)*f
end
function Life.value(m)
if m.fence then return m.fence end
if(m.price or 0)<=0 then return 2600 end
return math.clamp(math.floor(m.price*.11/100+.5)*100,3000,26000)
end
local KIND={ 
home={"🏠",0x7CF0A8,"ДОМА"},dealer={"🚗",0xFFD696,"ГОРОД"},arms={"🔫",0xFF956F,"ГОРОД"},style={"👕",0xC6A7FE,"ГОРОД"},bank={"🏦",0xFFD476,"ГОРОД"},store={"🛒",0x79DDA9,"МАГАЗИНЫ"},
shop={"🔧",0x6FD0FF,"УГОН"},fence={"⚓",0xFF7D6B,"УГОН"},race={"🏁",0xFFFFFF,"АКТИВНОСТИ"},radar={"📷",0xFFE46B,"АКТИВНОСТИ"},drift={"🌀",0xD59BFF,"АКТИВНОСТИ"},
jump={"🪂",0x7FE3FF,"АКТИВНОСТИ"},fish={"🎣",0x8FD0FF,"АКТИВНОСТИ"},
}
Life.KIND=KIND
function Life.spots(R)
if Life.list then return Life.list end
local list={}
local X=R.origin
local function add(id,kind,name,desc,p,more)
local s=more or{}
s.id,s.kind,s.name,s.desc,s.p=id,kind,name,desc,p
s.icon,s.color,s.group=KIND[kind][1],KIND[kind][2],KIND[kind][3]
list[#list+1]=s
end
for _,f in ipairs(R.flats)do
add("home_"..f.id,"home",f.title,f.desc or "Квартира с видом и подземным паркингом. Пешком — в парадную, на машине — к воротам P рядом",f.door*V(0,0,-6),{flat=f,price=f.price})
end
for _,poi in ipairs(R.points)do
if poi.icon=="О"then add("arms","arms","LIBERTY ARMS","Оружие и броня. Вход пешком",poi.p+V(0,0,-6))
elseif poi.icon=="Т"then add("style","style","ORVELLE","Одежда. Вход пешком",poi.p+V(0,0,-6))
elseif poi.icon=="Б"then add("bank","bank","TIDE BANK","Банк. Хранилище можно ограбить",poi.p)end
end
for _,d in ipairs(R.dealers)do local g=R.greens[d.lot]add("dealer_"..d.id,"dealer",d.name,d.desc,V(X+g[1]+34,0,(g[2]+g[4])/2),{dealer=d})end
for _,site in ipairs(R.stores)do add("store"..site.id,"store",site.name,site.label..". Касса, перекус",site.frame*V(0,0,-6))end
local function wall(x,z,turn)return C(X+x,0,z)*A(0,turn*pi/2,0)end
for i,w in ipairs({{-1983.2,1510,1,"VINNY’S GARAGE"},{1813.2,2250,-1,"ROCCO & SONS"},{-1351.2,2870,1,"DOUBLE L MOTORS"}})do
local f=wall(w[1],w[2],w[3])
add("shop"..i,"shop",w[4],"Мастерская: новые номера за $"..Life.PLATES.." на угнанную машину. Заезжайте на машине",(f*C(0,0,-6)).Position,{front=f})
end
add("fence1","fence","ПОРТ • ПИРС 36","Скупка угнанных машин. Без розыска и лучше с новыми номерами",V(X+3010,0,1990),{pier=true})
local yard=wall(836.8,1572,1)
add("fence2","fence","АВТОРАЗБОР МЭДИСОН","Скупка угнанных машин. Без розыска и лучше с новыми номерами",(yard*C(0,0,-6)).Position,{front=yard})
for i,t in ipairs(Life.tracks)do
local path=Life.path(R,t)
local x,z,yaw=Life.at(path,18)
add("race"..i,"race","ГОНКА: "..t.name,string.format("%s, трое соперников, %.1f км. Взнос $%d",t.laps>1 and t.laps.." круга"or "1 круг",t.length*t.laps*.00028,Life.ENTRY),
V(x+math.cos(yaw)*20.8,0,z+math.sin(yaw)*20.8),{track=i,yaw=yaw})
end
for i,r in ipairs({{-640,3300,"ШЕСТАЯ АВЕНЮ"},{170,900,"ПЯТАЯ АВЕНЮ"},{810,2350,"МЭДИСОН"},{1200,3700,"ПАРК-АВЕНЮ"},{1840,3500,"ТРЕТЬЯ АВЕНЮ"},{-2010,2350,"ВЕСТ-САЙД"},{-1380,3650,"БРОДВЕЙ"},{600,4250,"34-я УЛИЦА",true}})do
add("radar"..i,"radar","РАДАР: "..r[3],"Пролетите мимо камеры как можно быстрее: "..table.concat(Life.SPEED," / ").." км/ч",V(X+r[1],0,r[2]),{cross=r[4]})
end
for i,r in ipairs({{170,1850,"ПЯТАЯ И 42-я"},{-1380,2600,"БРОДВЕЙ"},{1200,1100,"ПАРК-АВЕНЮ"},{-2010,2600,"ВЕСТ-САЙД"}})do
add("drift"..i,"drift","ДРИФТ: "..r[3],"Ручник и занос на перекрёстке: "..table.concat(Life.DRIFT," / ").." очков за один занос",V(X+r[1],0,r[2]),{radius=125})
end
for i,j in ipairs({
{"CENTRAL PARK TOWER",C(X-952,0,188.2),C(X-985,860,166),V(X-985,0,-560),"Высота 240 м. Цель — круг в Центральном парке"},
{"EMPIRE STATE",C(X-38,0,3918.8),C(X-71,520,3896),V(X+19,0,4380),"Высота 145 м. Цель — двор за 34-й улицей"},
})do
add("jump"..i,"jump","ПРЫЖОК: "..j[1],j[5],j[2]*V(0,0,-6),{door=j[2],platform=j[3],target=j[4]})
end
for i,r in ipairs(R.piers)do
if i==2 or i==5 then
local x=X+2936+r[2]-7
add("fish"..i,"fish","РЫБАЛКА: ПИРС "..r[4],"Забросьте удочку и ждите поклёвки. Улов продаётся сразу",V(x,0,r[1]),{rail=X+2936+r[2]})
end
end
Life.list=list
return list
end
function Life.client(c)
local G,R,ui,player,input,street,Motors,flow,mix=c.G,c.R,c.ui,c.player,c.input,c.street,c.Motors,c.flow,c.mix
local net=c.net
local spots=Life.spots(R)
local byId={}for _,s in ipairs(spots)do byId[s.id]=s end
local L={nav=nil,hot=nil,saved={radar={},drift={},race={},jump={}}}
local function rgb(h)return G.color(h)end
local function cash(n)return "$"..tostring(math.floor(n)):reverse():gsub("(%d%d%d)","%1,"):reverse():gsub("^,","")end
local function owned(id)
local s=player:GetAttribute("Owned")or ""
return string.find(s,'"'..id..'"',1,true)~=nil
end
local function tell(text,sec)L.say(text,sec or 3)end
local gui=Instance.new("ScreenGui")
gui.Name="NYDLife"gui.IgnoreGuiInset=true gui.ResetOnSpawn=false gui.DisplayOrder=40 gui.ZIndexBehavior=Enum.ZIndexBehavior.Sibling
gui.Parent=player:WaitForChild("PlayerGui")
local base=Instance.new("Frame")base.BackgroundTransparency=1 base.Size=UDim2.fromScale(1,1)base.Parent=gui
local scale=Instance.new("UIScale")scale.Parent=base
local W,H=1280,720
local ink,panel,line,paper,dim=0x0C1118,0x18202B,0x2B3645,0xF4F8FC,0x9DB0C2
local function box(parent,x,y,w,h,color,alpha,round,class)
local f=Instance.new(class or "Frame")
f.BorderSizePixel=0 f.Position=UDim2.fromOffset(x,y)f.Size=UDim2.fromOffset(w,h)
f.BackgroundColor3=rgb(color or ink)f.BackgroundTransparency=alpha or 0
if round then local u=Instance.new("UICorner")u.CornerRadius=UDim.new(0,round)u.Parent=f end
f.Parent=parent
return f
end
local function text(parent,x,y,w,h,msg,size,color,align,font,class)
local t=box(parent,x,y,w,h,ink,1,nil,class or "TextLabel")
t.Font=font or Enum.Font.GothamBold t.Text=msg t.TextSize=size or 15 t.TextColor3=rgb(color or paper)
t.TextXAlignment=align or Enum.TextXAlignment.Left t.TextTruncate=Enum.TextTruncate.AtEnd
return t
end
local mid=Enum.TextXAlignment.Center
local function button(parent,x,y,w,h,msg,size,bg,fg,act)
local b=text(parent,x,y,w,h,msg,size,fg or paper,mid,Enum.Font.GothamBlack,"TextButton")
b.BackgroundColor3=rgb(bg or panel)b.BackgroundTransparency=.04 b.AutoButtonColor=true b.Selectable=false
local u=Instance.new("UICorner")u.CornerRadius=UDim.new(0,12)u.Parent=b
b.Activated:Connect(function()act(b)end)
return b
end
local chip=box(base,0,12,360,44,ink,.2,14)
local chipText=text(chip,14,0,300,44,"",16,paper)
local chipOff=button(chip,322,6,32,32,"✕",14,line,dim,function()L.go(nil)end)
chip.Visible=false
local act=button(base,0,0,430,62,"",19,0xFFB03A,0x14181F,function()if L.action then L.action()end end)
local act2=button(base,0,0,430,44,"",15,panel,paper,function()if L.action2 then L.action2()end end)
act.Visible=false act2.Visible=false
local count=text(base,0,0,600,120,"",92,paper,mid,Enum.Font.GothamBlack)count.TextStrokeTransparency=.4 count.Visible=false
local hotBox=box(base,0,0,248,128,0x1A1013,.1,14)
local edge=box(hotBox,0,10,5,108,0xFF5247,0,3)
text(hotBox,16,7,190,20,"МАШИНА В УГОНЕ",14,0xFF7D6B,nil,Enum.Font.GothamBlack)
button(hotBox,212,7,28,24,"?",14,line,paper,function()L.rules()end)
local hotName=text(hotBox,16,28,226,20,"",14,paper)
local hotSteps={}for i=1,3 do hotSteps[i]=text(hotBox,16,29+i*19,226,18,"",13,dim)end
local hotPay=text(hotBox,16,106,226,18,"",13,0xFFD98A,nil,Enum.Font.GothamBlack)
hotBox.Visible=false
local toast=box(base,0,0,560,58,ink,.12,16)toast.Visible=false
local toastText=text(toast,10,0,540,58,"",19,paper,mid,Enum.Font.GothamBlack)toastText.TextWrapped=true
local toastEnd=0
function L.say(msg,sec)toastText.Text=msg toast.Visible=true toastEnd=os.clock()+(sec or 3)end
local K=.2
local map
local function place(x,z)return(x-R.origin+3100)*K,(z+1650)*K end
local function open()return map~=nil end
local function trace(x,z,tx,tz) 
local pts={{x,z}}
for _=1,8 do
if(tx-x)^2+(tz-z)^2<130^2 then break end
local nx,nz=street.waypoint(x,z,tx,tz)
if(nx-x)^2+(nz-z)^2<20^2 then break end
x,z=nx,nz pts[#pts+1]={x,z}
end
pts[#pts+1]={tx,tz}
return pts
end
local function where()
if player:GetAttribute("OnFoot")then
local _,r=c.character()if r then return r.Position.X,r.Position.Z,math.atan2(r.CFrame.LookVector.X,-r.CFrame.LookVector.Z),r.Position.Y end
end
local v=c.state()
return v.x,v.z,v.yaw,v.y
end
local function starsOf(s)
local t=L.saved[s.kind]
if not t then return ""end
local n=t[s.id]or 0
return string.rep("★",n)..string.rep("☆",3-n)
end
function L.close()if map then for _,x in ipairs(map.links)do x:Disconnect()end map.root:Destroy()map=nil street.menu=false end end
function L.open()
if map then L.close()return end
local _,_,_,garage,visiting=c.state()
if garage or visiting or player:GetAttribute("InStore")then return end
local vert=W<H
map={links={},icons={}}
if street.on then street.menu=true street.clearInput()end
local m=box(base,0,0,W,H,0x05080C,.18)m.Active=true map.root=m m.ZIndex=5
local pad=14
local listW=vert and W-2*pad or 318
local viewW=vert and W-2*pad or W-listW-3*pad
local viewH=vert and math.floor(H*.52)or H-2*pad
local view=box(m,pad,pad,viewW,viewH,0x14324A,0,18)view.ClipsDescendants=true view.Active=true
local sheet=box(view,0,0,6400*K,6300*K,0x14324A,0)
local z=Instance.new("UIScale")z.Parent=sheet
local function rect(x0,z0,x1,z1,color,alpha,parent)
local a,b=place(R.origin+x0,z0)
return box(parent or sheet,a,b,(x1-x0)*K,(z1-z0)*K,color,alpha)
end
rect(-2940,-1570,2936,4520,0x202935)
rect(-1500,-1360,1290,-34,0x27513F)
for _,p in ipairs(R.piers)do rect(2936,p[1]-p[3]/2,2936+p[2],p[1]+p[3]/2,0x3A4552)end
if R.beach then local b=R.beach rect(b[1],b[2],b[1]+290,b[4],0x35624A)rect(b[1]+284,b[2],b[3],b[4],0xC9B27C)end
local function road(e,w,color)
local x,y=place(e.a.x,e.a.z)local u,v=place(e.b.x,e.b.z)
local len=math.sqrt((u-x)^2+(v-y)^2)
local f=box(sheet,(x+u)/2,(y+v)/2,len+w*.6,w,color)f.AnchorPoint=Vector2.new(.5,.5)
f.Rotation=math.deg(math.atan2(v-y,u-x))
end
if G.quality>=2 then
for _,b in ipairs(R.walls)do if b[5]<4 and b[3]>30 and b[4]>30 then rect(b[1]-b[3]/2,b[2]-b[4]/2,b[1]+b[3]/2,b[2]+b[4]/2,b[6]>300 and 0x4A5C70 or b[6]>130 and 0x3C4B5C or 0x323F4E)end end
end
for i,g in ipairs(R.greens)do local use=R.greenUse(i)if use=="dealer"then rect(g[1],g[2],g[3],g[4],0x6B5630)elseif use~="parking"then rect(g[1],g[2],g[3],g[4],0x2C5C45)end end
for _,e in ipairs(R.edges)do road(e,e.k==4 and 7.5 or 8.5,0x8394A5)end
local wayLines={}
local function route()
for _,f in ipairs(wayLines)do f:Destroy()end table.clear(wayLines)
if not L.nav then return end
local x,zz=where()
local pts=trace(x,zz,L.nav.p.X,L.nav.p.Z)
for i=1,#pts-1 do
local x0,y0=place(pts[i][1],pts[i][2])local x1,y1=place(pts[i+1][1],pts[i+1][2])
local len=math.sqrt((x1-x0)^2+(y1-y0)^2)
local f=box(sheet,(x0+x1)/2,(y0+y1)/2,len+5,5,0xFFB03A,0,3)f.AnchorPoint=Vector2.new(.5,.5)f.ZIndex=3
f.Rotation=math.deg(math.atan2(y1-y0,x1-x0))wayLines[#wayLines+1]=f
end
end
local fit=math.min(viewW/(6400*K),viewH/(6300*K))
local zoom,ox,oy=math.max(fit,vert and .75 or .95),0,0
local you
local function apply()
zoom=math.clamp(zoom,fit,2.6)
local w,h=6400*K*zoom,6300*K*zoom
ox=w<=viewW and(viewW-w)/2 or math.clamp(ox,viewW-w,0)
oy=h<=viewH and(viewH-h)/2 or math.clamp(oy,viewH-h,0)
z.Scale=zoom sheet.Position=UDim2.fromOffset(ox,oy)
for _,i in ipairs(map.icons)do i.scale.Scale=1/zoom end
if you then you.scale.Scale=1/zoom end
end
local function focus(x,zz)local a,b=place(x,zz)ox,oy=viewW/2-a*zoom,viewH/2-b*zoom apply()end
local card=box(view,pad,viewH-112,math.min(viewW-2*pad,470),98,ink,.06,16)card.ZIndex=9 card.Visible=false card.Active=true
local cardName=text(card,16,8,330,24,"",17,paper,nil,Enum.Font.GothamBlack)
local cardInfo=text(card,16,32,card.Size.X.Offset-150,56,"",13,dim)cardInfo.TextWrapped=true cardInfo.TextYAlignment=Enum.TextYAlignment.Top cardInfo.TextTruncate=Enum.TextTruncate.None
local chosen
local cardGo=button(card,card.Size.X.Offset-128,26,114,46,"МАРШРУТ",14,0xFFB03A,0x14181F,function()
if L.nav==chosen then L.go(nil)else L.go(chosen,true)end
L.pick(chosen)
end)
function L.pick(s)
chosen=s
card.Visible=s~=nil
if not s then return end
local x,zz=where()
local d=math.sqrt((s.p.X-x)^2+(s.p.Z-zz)^2)*.28
cardName.Text=s.icon.."  "..s.name
local extra=""
if s.kind=="home"then extra=owned(s.flat.id)and "ВАША. "or s.price>0 and "Цена "..cash(s.price)..". "or "Бесплатно. "
elseif L.saved[s.kind]then extra=starsOf(s).."  "end
cardInfo.Text=string.format("%s%s  •  %d м",extra,s.desc,d)
cardGo.Text=L.nav==s and "УБРАТЬ"or "МАРШРУТ"
route()
end
for _,s in ipairs(spots)do
local x,y=place(s.p.X,s.p.Z)
local b=box(sheet,x,y,30,30,0x0E141C,.05,15,"TextButton")b.AnchorPoint=Vector2.new(.5,.5)b.ZIndex=4
b.Text=s.icon b.TextSize=16 b.Font=Enum.Font.GothamBold b.TextColor3=rgb(paper)b.Selectable=false
local st=Instance.new("UIStroke")st.Color=rgb(s.kind=="home"and owned(s.flat.id)and 0xFFD24A or s.color)st.Thickness=2 st.ApplyStrokeMode=Enum.ApplyStrokeMode.Border st.Parent=b
local sc=Instance.new("UIScale")sc.Parent=b
map.icons[#map.icons+1]={b=b,scale=sc,s=s}
b.Activated:Connect(function()if not map or map.moved then return end L.pick(s)end)
end
do
local b=box(sheet,0,0,34,34,ink,1)b.AnchorPoint=Vector2.new(.5,.5)b.ZIndex=6
local t=text(b,0,0,34,34,"▲",30,0x4FD2FF,mid,Enum.Font.GothamBlack)t.TextStrokeTransparency=.2 t.ZIndex=6
local sc=Instance.new("UIScale")sc.Parent=b
you={b=b,t=t,scale=sc}
end
local lx,ly=vert and pad or viewW+2*pad,vert and viewH+2*pad or pad
local side=box(m,lx,ly,listW,H-ly-pad,ink,.05,18)
text(side,14,12,162,28,"КАРТА ГОРОДА",18,paper,nil,Enum.Font.GothamBlack)
button(side,listW-104,10,92,36,"ЗАКРЫТЬ",13,line,paper,function()L.close()end)
button(side,listW-148,10,38,36,"⚙",18,line,paper,function()L.close()if G.estate then G.estate.settings()end end)
local top=54
local wanted=L.orders()
if#wanted>0 then
local o=box(side,12,top,listW-24,58,0x2A1B12,0,12)
text(o,12,5,listW-50,20,"СКУПЩИК ИЩЕТ  •  +60% К ЦЕНЕ",12,0xFFB66B,nil,Enum.Font.GothamBlack)
local names={}for _,i in ipairs(wanted)do names[#names+1]=(Motors[i].title or "").." "..(Motors[i].series or "")end
local t=text(o,12,24,listW-48,32,table.concat(names,"  •  "),12,paper)t.TextWrapped=true t.TextYAlignment=Enum.TextYAlignment.Top t.TextTruncate=Enum.TextTruncate.None
top+=66
end
local list=box(side,8,top,listW-16,H-ly-pad-top-10,ink,1,nil,"ScrollingFrame")
list.ScrollBarThickness=4 list.ScrollingDirection=Enum.ScrollingDirection.Y
local x0,z0=where()
local y=0
for _,group in ipairs({"ДОМА","УГОН","АКТИВНОСТИ","ГОРОД","МАГАЗИНЫ"})do
text(list,12,y,200,26,group,12,0xFFB03A,nil,Enum.Font.GothamBlack)y+=26
local rows={}for _,s in ipairs(spots)do if s.group==group then rows[#rows+1]=s end end
for _,s in ipairs(rows)do
local r=button(list,4,y,listW-34,40,"",14,panel,paper,function()focus(s.p.X,s.p.Z)L.pick(s)end)
text(r,10,0,26,40,s.icon,16,s.color,mid)
text(r,42,3,listW-118,20,s.name,13,paper)
local note=s.kind=="home"and(owned(s.flat.id)and "ваша"or s.price>0 and cash(s.price)or "бесплатно")or L.saved[s.kind]and starsOf(s)or s.group=="УГОН"and(s.kind=="shop"and "смена номеров"or "скупка")or ""
text(r,42,20,listW-118,16,note,12,s.kind=="home"and owned(s.flat.id)and 0xFFD24A or dim)
text(r,listW-92,0,50,40,math.floor(math.sqrt((s.p.X-x0)^2+(s.p.Z-z0)^2)*.28).." м",12,dim,Enum.TextXAlignment.Right)
y+=44
end
y+=6
end
list.CanvasSize=UDim2.fromOffset(0,y+8)
local function zoomBy(k)
local cx,cy=(viewW/2-ox)/zoom,(viewH/2-oy)/zoom
zoom=math.clamp(zoom*k,fit,2.6)ox,oy=viewW/2-cx*zoom,viewH/2-cy*zoom apply()
end
for i,b in ipairs({{"+",function()zoomBy(1.35)end},{"–",function()zoomBy(1/1.35)end},{"◎",function()local x,zz=where()focus(x,zz)end}})do
local q=button(view,viewW-58,14+(i-1)*52,44,44,b[1],22,ink,paper,b[2])q.ZIndex=9
end
local drag,from,start
map.links[#map.links+1]=view.InputBegan:Connect(function(io)
if io.UserInputType==Enum.UserInputType.Touch or io.UserInputType==Enum.UserInputType.MouseButton1 then
if drag and io.UserInputType==Enum.UserInputType.Touch then return end
drag=io from=Vector2.new(io.Position.X,io.Position.Y)start=Vector2.new(ox,oy)map.moved=false
end
end)
map.links[#map.links+1]=input.InputChanged:Connect(function(io)
if not drag then return end
if io==drag or drag.UserInputType==Enum.UserInputType.MouseButton1 and io.UserInputType==Enum.UserInputType.MouseMovement then
local d=(Vector2.new(io.Position.X,io.Position.Y)-from)/scale.Scale
if d.Magnitude>9 then map.moved=true end
ox,oy=start.X+d.X,start.Y+d.Y apply()
end
end)
map.links[#map.links+1]=input.InputEnded:Connect(function(io)if io==drag then drag=nil local mm=map task.delay(.08,function()mm.moved=false end)end end)
map.links[#map.links+1]=view.InputChanged:Connect(function(io)if io.UserInputType==Enum.UserInputType.MouseWheel then zoomBy(io.Position.Z>0 and 1.18 or 1/1.18)end end)
local pinch
map.links[#map.links+1]=input.TouchPinch:Connect(function(_,k,_,state)
if state==Enum.UserInputState.Begin then pinch=zoom elseif pinch then drag=nil zoomBy(pinch*k/zoom)end
if state==Enum.UserInputState.End then pinch=nil end
end)
function map.tick()
local x,zz,yaw=where()
local a,b=place(x,zz)
you.b.Position=UDim2.fromOffset(a,b)you.t.Rotation=math.deg(yaw)
end
map.tick()apply()local x,zz=where()focus(x,zz)route()
if L.nav then L.pick(L.nav)end
end
function L.orders()
local out={}
for n in string.gmatch(workspace:GetAttribute("NYDOrders")or "","%d+")do local i=tonumber(n)if Motors[i]then out[#out+1]=i end end
return out
end
local beacon=Instance.new("Folder")beacon.Name="NYDWay"
local function tube(size,trans,color)
local p=Instance.new("Part")p.Shape=Enum.PartType.Cylinder p.Size=size p.Material=Enum.Material.Neon p.Color=rgb(color)
p.Transparency=trans p.Anchored=true p.CanCollide=false p.CanQuery=false p.CanTouch=false p.CastShadow=false p.Parent=beacon
return p
end
local ring,column=tube(V(.16,22,22),.5,0xFFB03A),tube(V(150,2.4,2.4),.7,0xFFB03A)
function L.go(s,manual)
L.nav=s L.manual=s and manual or nil
beacon.Parent=s and workspace or nil
if s then
local col=rgb(s.kind=="home"and 0x7CF0A8 or s.kind=="fence"and 0xFF7D6B or s.kind=="shop"and 0x6FD0FF or 0xFFB03A)
ring.Color=col column.Color=col
ring.CFrame=C(s.p+V(0,.2,0))*A(0,0,pi/2)column.CFrame=C(s.p+V(0,75,0))*A(0,0,pi/2)
else chip.Visible=false end
end
local function nearest(kind)
local x,z=where()local best,bd
for _,s in ipairs(spots)do if s.kind==kind then local d=(s.p.X-x)^2+(s.p.Z-z)^2 if not bd or d<bd then best,bd=s,d end end end
return best
end
function L.rules()
if L.sheet then L.sheet:Destroy()L.sheet=nil return end
local w,h=math.min(560,W-30),386
local f=box(base,(W-w)/2,(H-h)/2,w,h,ink,.03,20)f.Active=true f.ZIndex=8 L.sheet=f
text(f,26,18,w-60,30,"ЭТА МАШИНА В УГОНЕ",23,0xFF7D6B,nil,Enum.Font.GothamBlack)
local lines={
"1.  Хозяин уже звонит в полицию: сначала оторвитесь от погони.",
"2.  Пока номера старые, патрули могут узнать машину.",
"3.  В мастерской 🔧 поставят новые номера за $"..Life.PLATES..".",
"4.  Сдайте машину скупщику ⚓. С розыском он не примет, со старыми номерами даст половину.",
"5.  Мятая машина стоит дешевле. Одинаковые машины подряд — тоже.",
"6.  Заказ скупщика (он на карте) дороже на 60%.",
"7.  Оставить её себе нельзя: свои машины покупают в автосалонах и ставят в паркинг дома.",
}
local t=text(f,26,58,w-52,250,table.concat(lines,"\n"),15,paper,nil,Enum.Font.GothamMedium)
t.TextWrapped=true t.TextYAlignment=Enum.TextYAlignment.Top t.LineHeight=1.22 t.TextTruncate=Enum.TextTruncate.None
button(f,26,h-66,w-52,48,"ПОНЯТНО",17,0xFFB03A,0x14181F,function()L.rules()end)
end
local function hotPanel()
local h=L.hot
local v,spec,index,garage=c.state()
hotBox.Visible=h~=nil and not garage and not L.race and not open()
if not h then return end
if W>H then hotBox.Position=UDim2.fromOffset(street.on and math.max(204,146/scale.Scale)or 204,92)end
local m=Motors[h.i]
local star=player:GetAttribute("Wanted")or 0
hotName.Text=(m.title or m.name).." "..(m.series or "").."   •   "..h.plate
local step=star>0 and 1 or not h.clean and 2 or 3
for i,s in ipairs({star>0 and "ОТОРВИТЕСЬ ОТ ПОЛИЦИИ"or "ПОГОНИ НЕТ",h.clean and "НОМЕРА НОВЫЕ"or "СМЕНИТЕ НОМЕРА  🔧","СДАЙТЕ СКУПЩИКУ  ⚓"})do
local done=i==1 and star==0 or i==2 and h.clean
hotSteps[i].Text=(done and "✓  "or i==step and "►  "or "     ")..s
hotSteps[i].TextColor3=rgb(done and 0x7CF0A8 or i==step and paper or dim)
end
hotPay.Text="ДАДУТ СЕЙЧАС  "..cash(h.price)..(h.order and "   ЗАКАЗ!"or "")
if not L.manual and not L.race then
local want=star==0 and(h.clean and nearest("fence")or nearest("shop"))or nil
if want~=L.nav then L.go(want)end
end
end
local function raceEnd(quiet)
local r=L.race
if not r then return end
L.race=nil G.hold=nil count.Visible=false
flow:ungrid()
if not quiet then flow.protect=flow.time+1.2 end
end
local function raceBegin(id)
local s=byId[id]
local t=Life.tracks[s.track]
local path=Life.path(R,t)
local gates={}
local total=path.len*t.laps+30
local n=math.max(6,math.floor(total/235))
for i=1,n do local x,z,yaw=Life.at(path,total*i/n)gates[i]={x=x,y=0,z=z,yaw=yaw}end
local x,z,yaw=Life.at(path,0)
local start={x=x-math.cos(yaw)*12,y=0,z=z-math.sin(yaw)*12,yaw=yaw}
c.begin(start,gates)
L.go(nil)
local rivals={}
local r={id=id,t=t,path=path,total=total,rivals=rivals,s=0,last=0,go=false,finished=0,at=os.clock()}
L.race=r
for i,kit in ipairs(t.cars)do
local skill=t.skill*({1.02,.97,.93})[i]
rivals[i]=flow:grid(path,kit,({{27,-5},{15,5},{27,13}})[i],({0xD41F42,0xDBE4E6,0x1265E0})[i],function(a)
if not r.go or a.done then return 0 end
local _,_,_,top=Life.at(path,a.s+a.velocity*.12)
local gap=math.clamp((r.s-a.s)/1500,-.13,.12)
return math.min(top*(.9+.1*skill),300*skill)*(1+gap)*(a.s>r.total and 0 or 1)
end)
rivals[i].push=46+8*skill
end
G.hold=true
task.spawn(function()
task.wait(1.1)
for k=3,1,-1 do
if L.race~=r then return end
count.Text=tostring(k)count.Visible=true mix:chime()task.wait(.85)
end
if L.race~=r then return end
count.Text="ПОЕХАЛИ!"r.go=true r.at=os.clock()G.hold=nil task.wait(.8)count.Visible=false
end)
end
local function raceTick()
local r=L.race
if not r then return end
local v,_,_,garage,_,trial=c.state()
if garage or not trial.race then raceEnd(true)return end
local path=r.path
local best,bd=r.last,1e18
for k=-6,22 do
local i=(r.last+k)%path.count
local p=path.pts[i+1]
local d=(p.x-v.x)^2+(p.z-v.z)^2
if d<bd then best,bd=r.last+k,d end
end
r.last=best r.s=math.max(r.s,best*path.step)
local place=1
for _,a in ipairs(r.rivals)do
if a.s>=r.total and not a.done then a.done=true r.finished+=1 end
if a.done or a.s>r.s then place+=1 end
end
r.place=place
if trial.done then
local at=r.finished+1
net:FireServer("finish",r.id,at,os.clock()-r.at)
L.say(({"ПЕРВОЕ МЕСТО!","ВТОРОЕ МЕСТО","ТРЕТЬЕ МЕСТО","ЧЕТВЁРТОЕ МЕСТО"})[at],4)
raceEnd()c.over()
end
end
local chute
local function pack()
if not chute then return end
chute.model:Destroy()chute=nil
local _,r,h=c.character()
if h then h.AutoRotate=true end
end
local function unfold()
local _,r,h=c.character()
if not r or not h or chute then return end
local m=Instance.new("Model")m.Name="NYDChute"
local cells={}
for i=-4,4 do
local p=Instance.new("Part")
p.Anchored=true p.CanCollide=false p.CanQuery=false p.CanTouch=false p.Size=V(2.9,.3,9)p.Material=Enum.Material.Fabric
p.Color=rgb(i%2==0 and 0xFF7A2E or 0xF6F2E8)p.Parent=m
cells[#cells+1]={p=p,cf=A(0,0,-i*.2)*C(0,13.5,0)}
end
local root0=Instance.new("Attachment")root0.Position=V(0,1.2,.3)root0.Parent=r
for _,k in ipairs({1,3,5,7,9})do for _,z in ipairs({-4,4})do
local a=Instance.new("Attachment")a.Position=V(0,-.15,z)a.Parent=cells[k].p
local b=Instance.new("Beam")b.Attachment0=root0 b.Attachment1=a b.Width0=.05 b.Width1=.05 b.FaceCamera=true b.Segments=1
b.Color=ColorSequence.new(Color3.fromRGB(230,230,225))b.LightInfluence=1 b.Transparency=NumberSequence.new(.2)b.Parent=cells[k].p
end end
m.Parent=workspace
local look=r.CFrame.LookVector
chute={model=m,cells=cells,yaw=math.atan2(look.X,-look.Z),bank=0,root0=root0,speed=r.AssemblyLinearVelocity.Y,t=0}
h.AutoRotate=false
tell("ДЖОЙСТИК ВЛЕВО-ВПРАВО — ПОВОРОТ,  НАЗАД — ТОРМОЗ",4)
end
local function chuteTick(dt)
local _,r,h=c.character()
if not street.on or not r or not h then pack()return end
local ray=RaycastParams.new()ray.RespectCanCollide=true ray.FilterDescendantsInstances={player.Character,chute and chute.model}
local hit=workspace:Raycast(r.Position,V(0,-900,0),ray)
local high=hit and hit.Distance or 900
local fall=-r.AssemblyLinearVelocity.Y
if not chute then
L.canOpen=fall>42 and high>55
if fall>60 and high<78 and high>30 then unfold()end
return
end
L.canOpen=false
chute.t+=dt
local cam=_G.NYDCAM().CFrame.LookVector
local flat=V(cam.X,0,cam.Z)flat=flat.Magnitude>.05 and flat.Unit or V(0,0,-1)
local mv=h.MoveDirection
local fwd=V(math.sin(chute.yaw),0,-math.cos(chute.yaw))
local side=mv.Magnitude>.1 and(fwd.X*mv.Z-fwd.Z*mv.X)or 0
local pull=mv.Magnitude>.1 and fwd:Dot(mv)or 0
chute.bank+=(math.clamp(side,-1,1)-chute.bank)*math.min(1,dt*3)
chute.yaw+=chute.bank*dt*1.25
fwd=V(math.sin(chute.yaw),0,-math.cos(chute.yaw))
local go,down=36+math.max(0,pull)*10+math.min(0,pull)*20,21+math.max(0,pull)*9+math.min(0,pull)*6
chute.speed+=(-down-chute.speed)*math.min(1,dt*2.4)
r.AssemblyLinearVelocity=fwd*go*math.min(1,chute.t*1.2)+V(0,chute.speed,0)
r.CFrame=C(r.Position)*A(0,-chute.yaw,0)*A(-.12,0,-chute.bank*.25)
local base0=C(r.Position+V(0,1,0))*A(0,-chute.yaw,0)*A(-.1,0,-chute.bank*.42)
for i,x in ipairs(chute.cells)do x.p.CFrame=base0*x.cf*A(.04*math.sin(os.clock()*5+i),0,0)end
if high<4.6 or h.FloorMaterial~=Enum.Material.Air then
pack()
r.AssemblyLinearVelocity=fwd*8
if L.jump then local id=L.jump L.jump=nil task.delay(.4,function()net:FireServer("landed",id)end)end
end
end
local rod
local function reel(quiet)if rod then rod.model:Destroy()rod=nil if not quiet then net:FireServer("reel")end end end
local function cast(s)
local _,r=c.character()
if not r or rod then return end
local m=Instance.new("Model")m.Name="NYDRod"
local function p(size,color,shape)
local q=Instance.new("Part")q.Anchored=true q.CanCollide=false q.CanQuery=false q.CanTouch=false q.Size=size q.Color=rgb(color)q.CastShadow=false
if shape then q.Shape=shape end q.Material=Enum.Material.SmoothPlastic q.Parent=m return q
end
local pole,grip,bob=p(V(.1,.1,8),0x2C2018),p(V(.22,.22,1.6),0x8A5A34),p(V(.8,.8,.8),0xFF4436,Enum.PartType.Ball)
local a,b=Instance.new("Attachment"),Instance.new("Attachment")a.Position=V(0,0,-4)a.Parent=pole b.Parent=bob
local wire=Instance.new("Beam")wire.Attachment0=a wire.Attachment1=b wire.Width0=.05 wire.Width1=.05 wire.FaceCamera=true wire.CurveSize0=0 wire.CurveSize1=0
wire.Color=ColorSequence.new(Color3.new(1,1,1))wire.Transparency=NumberSequence.new(.25)wire.Parent=pole
m.Parent=workspace
rod={model=m,pole=pole,grip=grip,bob=bob,s=s,at=r.Position,t=os.clock(),water=V(s.rail+24,-3.4,s.p.Z+math.random(-8,8))}
net:FireServer("cast",s.id)
tell("ЖДИТЕ ПОКЛЁВКИ…",2)
end
local function rodTick()
if not rod then return end
local _,r=c.character()
if not street.on or not r or(r.Position-rod.at).Magnitude>9 then reel()return end
local t=os.clock()-rod.t
local swing=t<.5 and math.sin(t/.5*pi)*1.1 or 0
local hand=C(r.Position)*CFrame.lookAt(V(),V(1,0,0)).Rotation*C(.9,.3,-1.2)
rod.grip.CFrame=hand*A(.5+swing,0,0)rod.pole.CFrame=hand*A(.5+swing,0,0)*C(0,0,-3.6)
local tip=rod.pole.CFrame*V(0,0,-4)
local k=math.clamp((t-.3)/.7,0,1)
local dip=rod.bite and -1.1+.5*math.sin(os.clock()*22)or .18*math.sin(os.clock()*2.2)
rod.bob.CFrame=C(tip:Lerp(rod.water,k)+V(0,k<1 and math.sin(k*pi)*9 or dip,0))
end
local radarLast={}
local slide={pts=0,idle=0}
local function cameras(v,x,z)
for _,s in ipairs(spots)do
if s.kind=="radar"then
local a,b=x-s.p.X,z-s.p.Z
local along,off=s.cross and a or b,s.cross and b or a
local old=radarLast[s.id]
radarLast[s.id]=math.abs(off)<26 and math.abs(along)<200 and along or nil
if old and radarLast[s.id]and old*along<0 and math.abs(v.speed)>70 then
local speed=math.abs(v.speed)
if s.flash then s.flash.Transparency=0 task.delay(.12,function()s.flash.Transparency=1 end)end
local n=0 for i=1,3 do if speed>=Life.SPEED[i]then n=i end end
L.say(string.format("📷  %d КМ/Ч    %s",speed,string.rep("★",n)..string.rep("☆",3-n)),2.4)
if n>0 then net:FireServer("radar",s.id,speed)end 
end
end
end
end
local function drifting(v,x,z,dt)
local zone
for _,s in ipairs(spots)do if s.kind=="drift"and(s.p.X-x)^2+(s.p.Z-z)^2<s.radius^2 then zone=s break end end
if zone and v.slide>.3 and math.abs(v.speed)>36 then
slide.zone=zone slide.pts+=v.slide*math.abs(v.speed)*dt*6.5 slide.idle=0
elseif slide.pts>0 then
slide.idle+=dt
if slide.idle>1.1 or not zone then
local pts,s=math.floor(slide.pts),slide.zone
slide.pts=0 slide.idle=0
if pts>=250 then
local n=0 for i=1,3 do if pts>=Life.DRIFT[i]then n=i end end
L.say(string.format("🌀  %d ОЧКОВ    %s",pts,string.rep("★",n)..string.rep("☆",3-n)),2.6)
if n>0 then net:FireServer("drift",s.id,pts)end
end
end
end
return zone
end
local scene=Instance.new("Model")scene.Name="NYDPlaces"
local M=Enum.Material
local function part(cf,size,color,mat,shape,alpha)local p=G.part(scene,cf,size,color,mat or M.Metal,shape,alpha)return p end
local function board(p,face,msg,color,bright)
local g=Instance.new("SurfaceGui")g.Face=face or Enum.NormalId.Front g.LightInfluence=0 g.Brightness=bright or 2 g.SizingMode=Enum.SurfaceGuiSizingMode.PixelsPerStud g.PixelsPerStud=32
local t=Instance.new("TextLabel")t.Size=UDim2.fromScale(1,1)t.BackgroundTransparency=1 t.TextScaled=true t.Font=Enum.Font.GothamBlack t.Text=msg t.TextColor3=rgb(color)t.Parent=g
g.Parent=p
end
local flat=A(0,0,pi/2)
local function pad(p,r,color)
part(C(p+V(0,.16,0))*flat,V(.1,r*2,r*2),color,M.Neon,Enum.PartType.Cylinder,.82)
for i=0,11 do local g=i/12*pi*2 part(C(p+V(math.cos(g)*r,.2,math.sin(g)*r))*A(0,-g,0),V(.5,.12,r*.32),color,M.Neon,nil,.15)end
end
local function tag(at,s,range)
local q=part(C(at),V(.2,.2,.2),0xFFFFFF,M.SmoothPlastic,nil,1)
local bb=Instance.new("BillboardGui")bb.Size=UDim2.fromOffset(212,40)bb.MaxDistance=range or 340 bb.AlwaysOnTop=true bb.LightInfluence=0
local t=Instance.new("TextLabel")t.Size=UDim2.fromScale(1,1)t.BackgroundColor3=rgb(ink)t.BackgroundTransparency=.25 t.TextColor3=rgb(s.color)t.Font=Enum.Font.GothamBlack t.TextScaled=true
t.Text=s.icon.." "..s.name t.Parent=bb
local u=Instance.new("UICorner")u.CornerRadius=UDim.new(0,10)u.Parent=t
local pd=Instance.new("UIPadding")pd.PaddingLeft=UDim.new(0,10)pd.PaddingRight=UDim.new(0,10)pd.PaddingTop=UDim.new(0,7)pd.PaddingBottom=UDim.new(0,7)pd.Parent=t
bb.Parent=q
end
local function lamp(p,color,range,bright)local l=Instance.new("PointLight")l.Color=rgb(color)l.Range=range l.Brightness=bright l.Shadows=false l.Parent=p end
local function tyres(cf,n)for i=1,n do part(cf*C(0,i*.95-.45,0)*flat,V(.92,2.9,2.9),0x16181B,M.Rubber,Enum.PartType.Cylinder)end end
local function garageFront(s,trade)
local f=s.front
part(f*C(0,7,.4),V(30,14,.8),trade and 0x4A3B34 or 0x39424C,M.Brick)
part(f*C(0,14.4,-.5),V(31,.9,2.2),0x20262D,M.Metal)
part(f*C(-4,5.4,-.15),V(17,10.8,.5),0x0B0D10,M.SmoothPlastic)
for i=0,4 do part(f*C(-4,10.4-i*1.05,-.5),V(17,.98,.3),i%2==0 and 0x8D98A3 or 0x7C8791,M.Metal)end 
for _,x in ipairs({-12.9,4.9})do part(f*C(x,5.6,-.6),V(.8,11.2,.9),0xFFB238,M.Metal)end
local inside=part(f*C(-4,4.9,-.42),V(15,.3,.2),0xFFE9C4,M.Neon)
lamp(inside,0xFFDFAE,24,1.6)
part(f*C(9.8,4.4,-.4),V(5,8.8,.4),0x2B343D,M.Metal)
local sg=part(f*C(0,17,-.7),V(28,4,.6),0x10151B,M.Metal)
board(sg,nil,s.name,trade and 0xFFB59E or 0x9FE2FF)
local sub=part(f*C(0,13,-.8),V(24,1.7,.3),0x10151B,M.Metal)
board(sub,nil,trade and "ПОКУПАЕМ МАШИНЫ  •  БЕЗ ВОПРОСОВ"or "НОМЕРА  •  ДОКУМЕНТЫ  •  КРУГЛОСУТОЧНО",0xFFD98A)
lamp(sg,trade and 0xFF9A7A or 0x8FD8FF,30,1.4)
tyres(f*C(13.4,0,-2.2),4)tyres(f*C(11.2,0,-2.6),2)
part(f*C(-14.6,1.6,-2),V(2.2,3.2,1.6),0xB22A24,M.Metal) 
for i=0,2 do part(f*C(-14.6,.8+i,-2.85),V(1.9,.08,.1),0xE4E8EC,M.Metal)end
pad(s.p,9,s.color)tag(s.p+V(0,21,0),s)
end
local function port(s)
local at=C(s.p)
local cols={0xB5482F,0x2F6E8F,0x4C7A4A,0xC79A3A,0x7A3E5C}
local function container(cf,color)
part(cf*C(0,4.3,0),V(20,8.4,8),color,M.CorrodedMetal)
for i=-4,4 do for _,z in ipairs({-4.05,4.05})do part(cf*C(i*2.2,4.3,z),V(.5,8,.12),color,M.Metal)end end
part(cf*C(-10.05,4.3,0),V(.12,8,7.6),0xC9CED3,M.Metal)
end
for i=-2,1 do
container(at*C(i*22+6,0,-20.5),cols[(i+3)%5+1])
container(at*C(i*22+2,0,20.5),cols[(i+5)%5+1])
if i%2==0 then container(at*C(i*22+5,8.5,-20.5),cols[(i+4)%5+1])end
for _,z in ipairs({-20.5,20.5})do if R.space then R.space.add(at*C(i*22+4,4.3,z),V(20,8.4,8),M.Metal)end end
end
local ship=C(R.origin+2936+152+26,-4,1990)
part(ship*C(0,5,0),V(40,14,150),0x23303D,M.Metal)part(ship*C(0,12.4,0),V(41,.9,151),0x8C2F28,M.Metal)
part(ship*C(0,20,56),V(30,16,20),0xE9ECEE,M.SmoothPlastic)part(ship*C(0,24,45.8),V(27,3,.4),0x1B2A38,M.Glass)part(ship*C(0,33,58),V(9,12,9),0xB5482F,M.Metal)
for i=0,3 do container(ship*C(-8,12.6,-52+i*22)*A(0,pi/2,0),cols[i%5+1])container(ship*C(9,12.6,-52+i*22)*A(0,pi/2,0),cols[(i+2)%5+1])end
local head=part(at*C(-62,16,0),V(2,3.4,30),0x10151B,M.Metal)board(head,Enum.NormalId.Left,"PIER 36  •  ПОРТ",0xFFB59E)
for _,z in ipairs({-15,15})do part(at*C(-62,8,z),V(1.4,16,1.4),0x39424C,M.Metal)end
for _,q in ipairs({{-30,-16},{34,16}})do
part(at*C(q[1],11,q[2]),V(.8,22,.8),0x39424C,M.Metal)
local l=part(at*C(q[1],22,q[2]),V(4,1.2,1.4),0xFFF1D4,M.Neon)lamp(l,0xFFEBC8,46,2)
end
pad(s.p,10,s.color)tag(s.p+V(0,14,0),s)
end
local function build()
for _,s in ipairs(spots)do
if s.kind=="shop"then garageFront(s,false)
elseif s.kind=="fence"then if s.pier then port(s)else garageFront(s,true)end
elseif s.kind=="race"then
local f=C(s.p)*A(0,-s.yaw,0)
pad(s.p,8,0xFFFFFF)
for i=0,5 do part(f*C(8.4+i%2*.9,1.6+math.floor(i/2)*.9+5,-2),V(.9,.9,.1),i%4<2 and 0x15181C or 0xF4F4F4,M.SmoothPlastic)end
part(f*C(8,4.6,-2),V(.25,9.2,.25),0xC9CED3,M.Metal)
tag(s.p+V(0,11,0),s)
elseif s.kind=="radar"then
local side=s.cross and V(0,0,20.5)or V(20.5,0,0)
local face=s.cross and C(s.p+side)or C(s.p+side)*A(0,pi/2,0)
part(face*C(0,6.5,0),V(.7,13,.7),0x4A5560,M.Metal)
part(face*C(0,13,2),V(.5,.5,4.6),0x4A5560,M.Metal)
for _,x in ipairs({-1.3,1.3})do part(face*C(x,12.6,4),V(1.5,1.6,2),0xF2F4F6,M.SmoothPlastic)part(face*C(x*1.62,12.6,4),V(.2,1,1),0x10151B,M.Glass)end
for i=0,3 do part(face*C(0,1+i*1.2,0),V(.8,.6,.8),i%2==0 and 0xFFC73A or 0x15181C,M.SmoothPlastic)end
s.flash=part(face*C(0,12.6,4),V(5,2.6,3),0xFFFFFF,M.Neon,Enum.PartType.Ball,1)
tag(s.p+side+V(0,16,0),s,260)
elseif s.kind=="drift"then
for i,o in ipairs({{31,31},{-31,31},{31,-31},{-31,-31}})do
local q=C(s.p+V(o[1],0,o[2]))*A(0,math.atan2(o[1],o[2]),0)
part(q*C(0,4,0),V(.4,8,.4),0x4A5560,M.Metal)
local b=part(q*C(0,8.4,0),V(6,3,.3),0x2A1840,M.Metal)board(b,Enum.NormalId.Front,"🌀 ДРИФТ",0xE4C2FF)
end
tag(s.p+V(0,26,0),s,300)
elseif s.kind=="jump"then
for _,r in ipairs({{46,.9,0x7FE3FF},{20,.8,0xFFB03A},{9,.55,0xFF5247}})do
part(C(s.target+V(0,.3+(46-r[1])*.004,0))*flat,V(.12,r[1]*2,r[1]*2),r[3],M.Neon,Enum.PartType.Cylinder,r[2])
end
tag(s.p+V(0,15,0),s)
elseif s.kind=="fish"then
local f=C(s.p)
part(f*C(3,1.5,-7),V(5,.4,2),0x7A5A3C,M.Wood)for _,x in ipairs({1,5})do part(f*C(x,.7,-7),V(.3,1.4,1.8),0x39424C,M.Metal)end
part(f*C(4.6,.9,6)*A(0,0,pi/2),V(1.7,1.8,1.8),0x5C86A8,M.Metal,Enum.PartType.Cylinder)
pad(s.p,6,s.color)tag(s.p+V(0,9,0),s)
end
task.wait()
end
for _,s in ipairs(spots)do
if s.kind=="home"then
part(C(s.p+V(0,26,0))*flat,V(52,1.5,1.5),0x7CF0A8,M.Neon,Enum.PartType.Cylinder,.62)
end
end
scene.Parent=workspace
end
task.spawn(build)
local laidW,laidH
local function layout()
local cam=_G.NYDCAM() local vp=cam and cam.ViewportSize
if not vp or vp.X<2 or laidW==vp.X and laidH==vp.Y then return end
laidW,laidH=vp.X,vp.Y
local vert=vp.X/vp.Y<1.17
local f=math.min(vp.X/(vert and 680 or 1240),vp.Y/(vert and 1160 or 736))
scale.Scale=f W,H=vp.X/f,vp.Y/f base.Size=UDim2.fromOffset(W,H)
chip.Position=UDim2.fromOffset(vert and W-372 or(W-360)/2,vert and 58 or 14)
act.Position=UDim2.fromOffset((W-430)/2,H-(vert and 594 or 176))act2.Position=UDim2.fromOffset((W-430)/2,H-(vert and 524 or 106))
count.Position=UDim2.fromOffset((W-600)/2,H*.3)
toast.Position=UDim2.fromOffset((W-560)/2,vert and 600 or 232)
hotBox.Position=UDim2.fromOffset(vert and 27 or 204,vert and 452 or 92)
L.close()
end
local slow,hotAt=0,0
local function arrow(bearing)
local g=math.atan2(math.sin(bearing),math.cos(bearing))
return math.abs(g)>2.3 and "↓"or g<-1.1 and "←"or g<-.35 and "↖"or g>1.1 and "→"or g>.35 and "↗"or "↑"
end
function L.tick(dt)
layout()
local now=os.clock()
if toast.Visible and now>toastEnd then toast.Visible=false end
local v,spec,index,garage,visiting,trial=c.state()
gui.Enabled=not garage
if garage then if L.race then raceEnd(true)end if map then L.close()end return end
local x,z,yaw,y=where()
local foot=street.on
raceTick()
if map then map.tick()end
if foot then chuteTick(dt)rodTick()elseif chute then pack()elseif rod then reel()end
if not foot and not L.race and not trial.active and not trial.bench then cameras(v,x,z)L.zone=drifting(v,x,z,dt)else L.zone=nil end
if L.nav then
column.Transparency=.68+.1*math.sin(now*3)ring.Transparency=.45+.12*math.sin(now*3)
end
if now<slow then return end
slow=now+.09
if now>hotAt then hotAt=now+.3 hotPanel()end
local r=L.race
if r then
chip.Visible=true chipOff.Visible=false
local lap=math.clamp(math.floor(r.s/r.path.len)+1,1,r.t.laps)
chipText.Text=string.format("🏁  МЕСТО  %d / 4      КРУГ  %d / %d      %d%%",r.place or 4,lap,r.t.laps,math.clamp(r.s/r.total*100,0,100))
elseif slide.pts>30 then
chip.Visible=true chipOff.Visible=false
chipText.Text=string.format("🌀  ЗАНОС   %d",slide.pts)
elseif L.nav and L.nav.kind~="hide"then 
local s=L.nav
local d=math.sqrt((s.p.X-x)^2+(s.p.Z-z)^2)
chip.Visible=true chipOff.Visible=true
local tx,tz=s.p.X,s.p.Z
if d>150 then tx,tz=street.waypoint(x,z,s.p.X,s.p.Z)end
local head=yaw
if foot then local lk=_G.NYDCAM().CFrame.LookVector head=math.atan2(lk.X,-lk.Z)end
chipText.Text=string.format("%s  %d м    %s %s",d<26 and "●"or arrow(math.atan2(tx-x,-(tz-z))-head),d*.28,s.icon,s.name)
if d<(foot and 9 or 15)and L.manual then L.go(nil)end
else chip.Visible=false end
L.action,L.action2=nil,nil
local label,label2
if L.canOpen then label="🪂  РАСКРЫТЬ ПАРАШЮТ"L.action=unfold
elseif rod then
label=rod.bite and "ТЯНИ!!!"or "🎣  ЖДЁМ ПОКЛЁВКУ…"L.action=function()if rod and rod.bite then net:FireServer("hook")else tell("РАНО",1)end end
elseif not open()and not r and not visiting and not chute then
local s
for _,q in ipairs(spots)do
local dx,dz=q.p.X-x,q.p.Z-z
if(q.kind=="shop"or q.kind=="fence"or q.kind=="race"or q.kind=="fish")and dx*dx+dz*dz<(q.kind=="fish"and 12 or 17)^2 and math.abs(y or 0)<14 then s=q break end
end
if s and s.kind=="fish"then
if foot then label="🎣  ЗАБРОСИТЬ УДОЧКУ"L.action=function()cast(s)end else label="ВЫЙДИТЕ ИЗ МАШИНЫ, ЧТОБЫ РЫБАЧИТЬ"end
elseif s and not foot and math.abs(v.speed)<9 then
local h=L.hot
if s.kind=="race"then
label="🏁  УЧАСТВОВАТЬ  •  "..cash(Life.ENTRY)L.action=function()net:FireServer("race",s.id)end
elseif s.kind=="shop"then
if not h then label="СЮДА ПРИВОЗЯТ УГНАННЫЕ МАШИНЫ"
elseif not h.clean then label="🔧  НОВЫЕ НОМЕРА  •  "..cash(Life.PLATES)L.action=function()net:FireServer("plates",s.id)end
else label="НОМЕРА УЖЕ ЧИСТЫЕ  •  ВЕЗИТЕ СКУПЩИКУ"end
else
if not h then label="СКУПЩИК: ПРИВОЗИ МАШИНУ — ПОГОВОРИМ"
else label="⚓  СДАТЬ МАШИНУ  •  "..cash(h.price)L.action=function()net:FireServer("sell",s.id)end end
end
end
end
if not label and G.estate and not open()and not r and not visiting then
local text,fn=G.estate.offer(x,z)
if text then label=text L.action=fn end
end
if not label and G.career and not open()and not r and not visiting then 
local text,fn=G.career.offer(x,z,y,v)
if text then label=text L.action=fn end
end
act.Visible=label~=nil act2.Visible=label2~=nil
if label then act.Text=label act.BackgroundColor3=rgb(rod and rod.bite and 0xFF4436 or L.action and 0xFFB03A or 0x2B3645)act.TextColor3=rgb(L.action and 0x14181F or paper)end
if label2 then act2.Text=label2 end
end
net.OnClientEvent:Connect(function(op,a,b,d,e)
if op=="say"then L.say(a..(b and "   +"..cash(b)or ""),3.4)if b then mix:chime()end
elseif op=="saved"then if type(a)=="table"then for k,t in pairs(a)do if type(t)=="table"then L.saved[k]=t end end end
elseif op=="hot"then
local first=a and not L.hot
L.hot=a hotPanel()
if first and not L.taught then L.taught=true task.delay(1.2,function()if L.hot and not L.sheet then L.rules()end end)end
if not a and L.nav and not L.manual then L.go(nil)end
elseif op=="plates"then
G.hold=true L.say("МЕНЯЕМ НОМЕРА…",2.2)
task.delay(2.2,function()G.hold=nil mix:chime()L.say("НОВЫЙ НОМЕР  "..tostring(a).."  •  ПАТРУЛИ БОЛЬШЕ НЕ УЗНАЮТ",3.6)end)
elseif op=="sold"then mix:chime()L.say("МАШИНА ПРОДАНА   +"..cash(a),4)c.home(false)
elseif op=="race"then raceBegin(a)
elseif op=="raced"then if b and b>0 then mix:chime()L.say(({"ПЕРВОЕ МЕСТО!","ВТОРОЕ МЕСТО","ТРЕТЬЕ МЕСТО","ФИНИШ"})[a].."   +"..cash(b),4.5)end
elseif op=="star"then mix:chime()L.say((a=="radar"and "📷"or "🌀").."  "..string.rep("★",d)..string.rep("☆",3-d).."   +"..cash(e),3.6)
elseif op=="jump"then L.jump=a L.say("РАЗБЕГАЙТЕСЬ И ПРЫГАЙТЕ  •  ЦЕЛЬ — ЦВЕТНОЙ КРУГ ВНИЗУ",5)
elseif op=="bite"then if rod then rod.bite=true mix:chime()end
elseif op=="catch"then
reel(true)
if a then mix:chime()L.say("🎣  "..a..(b and "  "..b or "").."   +"..cash(d),3.4)else L.say(b,2.4)end
end
end)
G.openMap=L.open
function L.biting()return rod~=nil and rod.bite==true end
function L.busy()return map~=nil,chip.Visible,toast.Visible end
net:FireServer("hello")
G.life=L
return L
end
return Life

end)() end
MODS.Hustle=function(game,script,require) return (function()

local Hustle={}
local RACE_PRIZE={{4000,1500,600},{5500,2000,800},{9000,3500,1500},{7000,2500,1000}}
local FISH={ 
{"СТАРЫЙ БОТИНОК",9,2,6,0,0},{"БЫЧОК",20,20,45,1,4},{"КАМБАЛА",18,35,75,4,14},{"СКУМБРИЯ",16,45,85,3,9},
{"ПОЛОСАТЫЙ ОКУНЬ",14,80,160,20,120},{"ЛУФАРЬ",10,90,180,20,70},{"УГОРЬ",6,120,220,10,40},{"НОМЕР ОТ УГНАННОЙ МАШИНЫ",4,130,260,0,0},
{"АТЛАНТИЧЕСКИЙ ОСЁТР",2.2,500,1000,300,900},{"ЧЕМОДАН С ДЕНЬГАМИ",.8,1500,3000,0,0},
}
function Hustle.start(c)
local Players=game:GetService("Players")
local R,Life,Motors,Economy=c.R,c.Life,c.Motors,c.Economy
local spots=Life.spots(R)
local career=c.career or{event=function()end,fade=function(_,_,sum)return sum end} 
local byId={}for _,s in ipairs(spots)do byId[s.id]=s end
local net=Instance.new("RemoteEvent")net.Name="LifeNet"net.Parent=c.store
local hot,racing,fishing,jump,busy={},{},{},{},{}
local sold={} 
local rnd=Random.new()
local function say(p,text,cash)FIRE(net,p,"say",text,cash)end
local function where(p)
if p:GetAttribute("OnFoot")then local r=c.rootOf(p)return r and r.Position end
return c.carAt[p]
end
local function near(p,s,reach)
local at=where(p)
return at~=nil and s~=nil and(at.X-s.p.X)^2+(at.Z-s.p.Z)^2<(reach or 40)^2
end
local function saved(p)
local pr=c.profile[p]
if not pr then return end
pr.life=type(pr.life)=="table"and pr.life or{}
for _,k in ipairs({"radar","drift","race","jump"})do pr.life[k]=type(pr.life[k])=="table"and pr.life[k]or{}end
return pr.life
end
local function keep(p)c.touch(p)FIRE(net,p,"saved",saved(p))end
local orders={}
local function deal()
local list={}for i,m in ipairs(Motors)do if m.steal then list[#list+1]=i end end
orders={}
for _=1,3 do if#list>0 then orders[#orders+1]=table.remove(list,rnd:NextInteger(1,#list))end end
workspace:SetAttribute("NYDOrders",table.concat(orders,","))
end
deal()
local function condition(p)
local d,sum=c.damageAt[p]or 0,0
for _=1,6 do sum+=(d%4)/3 d=math.floor(d/4)end
return 1-.55*math.clamp(sum/6*1.7,0,1)
end
local function price(p)
local h=hot[p]
if not h then return 0 end
local k=Life.value(Motors[h.i])*condition(p)*(h.clean and 1 or .5)*.82^(sold[h.i]or 0)
if table.find(orders,h.i)then k*=1.6 end
return math.floor(k/50+.5)*50
end
local function push(p)
local h=hot[p]
if not h then FIRE(net,p,"hot",nil)return end
FIRE(net,p,"hot",{i=h.i,plate=h.plate,clean=h.clean,price=price(p),order=table.find(orders,h.i)~=nil})
end
function Hustle.stolen(p,i)
local m=type(i)=="number"and Motors[i]
if not m then return end
hot[p]={i=i,t=os.clock(),at=c.carAt[p],from=c.carAt[p],far=0,quiet=os.clock(),plate=string.format("%s%s%s %04d",
string.char(rnd:NextInteger(65,90)),string.char(rnd:NextInteger(65,90)),string.char(rnd:NextInteger(65,90)),rnd:NextInteger(0,9999))}
c.setStars(p,math.max(c.stars(p),Life.value(m)>7000 and 2 or 1))
push(p)
end
function Hustle.isHot(p)return hot[p]~=nil end
function Hustle.model(p)local h=hot[p]return h and Motors[h.i]and Motors[h.i].id end
function Hustle.drop(p)if hot[p]then hot[p]=nil push(p)end end
local ops={}
function ops.ditch(p)Hustle.drop(p)end
function ops.plates(p,id)
local h,s=hot[p],byId[id]
if not h or h.clean or not s or s.kind~="shop"or not near(p,s)then return end
if c.stars(p)>0 then say(p,"МАСТЕР НЕ ОТКРОЕТ, ПОКА ВАС ИЩЕТ ПОЛИЦИЯ")return end
if not Economy.spend(p,Life.PLATES,"plates")then say(p,"НУЖНО $"..Life.PLATES)return end
h.clean=true
h.plate=string.format("%s%s%s %04d",string.char(rnd:NextInteger(65,90)),string.char(rnd:NextInteger(65,90)),string.char(rnd:NextInteger(65,90)),rnd:NextInteger(0,9999))
FIRE(net,p,"plates",h.plate)push(p)
end
function ops.sell(p,id)
local h,s=hot[p],byId[id]
if not h or not s or s.kind~="fence"or not near(p,s)or busy[p]then return end
if c.stars(p)>0 then say(p,"С ХВОСТОМ НЕ ПРИНИМАЮТ  •  СНАЧАЛА ОТОРВИТЕСЬ")return end
if os.clock()-h.t<20 or h.far<500 then say(p,"СКУПЩИК: СЛИШКОМ БЛИЗКО К МЕСТУ УГОНА, ПОКАТАЙТЕСЬ")return end
local sum=price(p)
busy[p]=true
sold[h.i]=(sold[h.i]or 0)+1
task.delay(600,function()sold[h.i]=math.max(0,(sold[h.i]or 1)-1)end)
Economy.add(p,sum,"fence")career.event(p,"fence",h.i,sum)
hot[p]=nil
FIRE(net,p,"sold",sum,h.i)push(p)
task.delay(2,function()busy[p]=nil end)
local index=table.find(orders,h.i)
if index then task.delay(1,deal)end
end
task.spawn(function()
while true do
task.wait(1)
for p,h in pairs(hot)do
if not p.Parent then hot[p]=nil
else
local at=c.carAt[p]
if at and h.at then
local step=(at-h.at).Magnitude
if step<420 then h.far+=step end
end
h.at=at or h.at
if c.stars(p)>0 then h.quiet=os.clock()end
if not h.clean and not p:GetAttribute("OnFoot")and c.stars(p)==0 and os.clock()-h.quiet>38 and rnd:NextNumber()<.05 then
c.setStars(p,1)say(p,"ПАТРУЛЬ УЗНАЛ НОМЕРА УГНАННОЙ МАШИНЫ")
end
if os.clock()-(h.pushed or 0)>4 then h.pushed=os.clock()push(p)end
end
end
end
end)
task.spawn(function()while true do task.wait(540)deal()end end)
function ops.race(p,id)
local s=byId[id]
if not s or s.kind~="race"or not near(p,s,60)or p:GetAttribute("OnFoot")then return end
if c.stars(p)>0 then say(p,"СНАЧАЛА ОТОРВИТЕСЬ ОТ ПОЛИЦИИ")return end
if racing[p]and os.clock()-racing[p].t<8 then return end
if not Economy.spend(p,Life.ENTRY,"race")then say(p,"ВЗНОС $"..Life.ENTRY)return end
racing[p]={id=id,t=os.clock()}
FIRE(net,p,"race",id)
end
function ops.finish(p,id,place,time)
local run,s=racing[p],byId[id]
if not run or run.id~=id or not s or type(place)~="number"or place~=place or type(time)~="number"then return end
racing[p]=nil
place=math.clamp(math.floor(place),1,4)
local track=Life.tracks[s.track]
if os.clock()-run.t<track.length*track.laps/330 then return end
local pay=(RACE_PRIZE[s.track]or RACE_PRIZE[1])[place]or 0
pay=career.fade(p,id,pay)
if pay>0 then Economy.add(p,pay,"race")end
local life=saved(p)
if life then
local old=life.race[id]
local stars=place<=3 and 4-place or 0
if stars>(old or 0)then life.race[id]=stars end
keep(p)
end
FIRE(net,p,"raced",place,pay)
career.event(p,"race",id,place)
end
local function stars3(p,kind,id,value,steps,pays)
local life=saved(p)
if not life then return end
local n=0 for i=1,3 do if value>=steps[i]then n=i end end
local old=life[kind][id]or 0
if n>0 then career.event(p,kind,id,n,value)end
if n>old then
local sum=0 for i=old+1,n do sum+=pays[i]end
life[kind][id]=n
Economy.add(p,sum,kind)keep(p)
FIRE(net,p,"star",kind,id,n,sum)career.event(p,"star",id,n-old)
end
end
function ops.radar(p,id,speed)
local s=byId[id]
if not s or s.kind~="radar"or type(speed)~="number"or speed~=speed or speed>345 or not near(p,s,170)or p:GetAttribute("OnFoot")then return end
stars3(p,"radar",id,speed,Life.SPEED,{500,1200,2500})
end
function ops.drift(p,id,points)
local s=byId[id]
if not s or s.kind~="drift"or type(points)~="number"or points~=points or points>20000 or not near(p,s,320)or p:GetAttribute("OnFoot")then return end
stars3(p,"drift",id,points,Life.DRIFT,{600,1400,3000})
end
function Hustle.jumped(p,id)jump[p]={id=id,t=os.clock()}end
function ops.landed(p,id)
local j,s=jump[p],byId[id]
local r=c.rootOf(p)
if not j or j.id~=id or not s or not r or os.clock()-j.t<6 then return end
jump[p]=nil
local d=((r.Position.X-s.target.X)^2+(r.Position.Z-s.target.Z)^2)^.5
local n=d<9 and 3 or d<20 and 2 or d<46 and 1 or 0
if n==0 then say(p,"МИМО ЦЕЛИ  •  "..math.floor(d*.28).." М")return end
local pay=({700,1600,3000})[n]
local life=saved(p)
if life and life.jumpAt and os.time()-life.jumpAt<90 then pay=math.floor(pay*.3)end
pay=career.fade(p,id,pay)
if life then life.jumpAt=os.time()life.jump[id]=math.max(life.jump[id]or 0,n)end
Economy.add(p,pay,"jump")keep(p)
say(p,({"В КРУГЕ!","ПОЧТИ В ЦЕНТР!","ТОЧНО В ЦЕНТР!"})[n],pay)
career.event(p,"jump",id,n)
end
function ops.cast(p,id)
local s=byId[id]
if not s or s.kind~="fish"or not near(p,s,46)or not p:GetAttribute("OnFoot")then return end
local f=fishing[p]
if f and os.clock()<f.free then return end
local now=os.clock()
f={id=id,bite=now+rnd:NextNumber(3,8),free=now+2}
fishing[p]=f
task.delay(f.bite-now,function()if fishing[p]==f and p.Parent then f.on=os.clock()FIRE(net,p,"bite")end end)
end
function ops.hook(p)
local f=fishing[p]
fishing[p]=nil
if not f then return end
if not f.on then FIRE(net,p,"catch",nil,"РАНО! НАДО ЖДАТЬ ПОКЛЁВКИ")return end
if os.clock()-f.on>1.9 then FIRE(net,p,"catch",nil,"СОРВАЛАСЬ!")return end
local total=0 for _,x in ipairs(FISH)do total+=x[2]end
local roll=rnd:NextNumber()*total
for _,x in ipairs(FISH)do
roll-=x[2]
if roll<=0 then
local k=rnd:NextNumber()
local pay=math.floor(x[3]+(x[4]-x[3])*k)
Economy.add(p,pay,"fishing")career.event(p,"fish",x[1])
FIRE(net,p,"catch",x[1],x[6]>0 and string.format("%.1f КГ",(x[5]+(x[6]-x[5])*k)/10)or nil,pay)
return
end
end
end
function ops.reel(p)fishing[p]=nil end
function ops.hello(p)FIRE(net,p,"saved",saved(p)or{})push(p)end
local calls={}
SRV(net):Connect(function(p,op,a,b,d)
local w=calls[p]
local t=os.clock()
if not w or t-w.t>1 then w={t=t,n=0}calls[p]=w end
w.n+=1
if w.n>12 or type(op)~="string"or not c.profile[p]then return end
if ops[op]then ops[op](p,a,b,d)end
end)
local function gone(p)for _,t in ipairs({hot,racing,fishing,jump,busy,calls})do t[p]=nil end end
Players.PlayerRemoving:Connect(gone)
local model=Instance.new("Model")model.Name="NYDLifeSolid"model.Parent=workspace
local M=Enum.Material
local function part(cf,size,color,mat,ghost)
local q=Instance.new("Part")
q.Anchored=true q.CanTouch=false q.TopSurface=Enum.SurfaceType.Smooth q.BottomSurface=Enum.SurfaceType.Smooth
q.Size=size q.CFrame=cf q.Color=Color3.fromHex(color)q.Material=mat or M.Metal
if ghost then q.CanCollide=false q.CanQuery=false end
q.Parent=model
return q
end
local function text(q,face,msg,color)
local g=Instance.new("SurfaceGui")g.Face=face g.LightInfluence=0 g.Brightness=2 g.SizingMode=Enum.SurfaceGuiSizingMode.PixelsPerStud g.PixelsPerStud=40
local t=Instance.new("TextLabel")t.Size=UDim2.fromScale(1,1)t.BackgroundTransparency=1 t.TextScaled=true t.Font=Enum.Font.GothamBlack
t.Text=msg t.TextColor3=Color3.fromHex(color)t.Parent=g g.Parent=q
end
local function prompt(q,action,object,hold)
local pr=Instance.new("ProximityPrompt")pr.ActionText=action pr.ObjectText=object pr.HoldDuration=hold or .3
pr.MaxActivationDistance=10 pr.RequiresLineOfSight=false pr.Parent=q
return pr
end
for _,s in ipairs(spots)do
if s.kind=="jump"then
local d=s.door
part(d*CFrame.new(0,5.2,.1),Vector3.new(8.6,10.6,.5),"1c222b")
local door=part(d*CFrame.new(0,4.8,-.25),Vector3.new(6.4,9.4,.3),"9fb4c4",M.DiamondPlate)
text(part(d*CFrame.new(0,11.4,-.4),Vector3.new(13,2,.4),"12161d",M.Metal,true),Enum.NormalId.Front,"ПРЫЖОК С ПАРАШЮТОМ","7fe3ff")
local top=s.platform
part(top*CFrame.new(0,-.5,0),Vector3.new(26,1,22),"6b737d",M.DiamondPlate)
for _,x in ipairs({-13,13})do part(top*CFrame.new(x,2,0),Vector3.new(.4,4,22),"ffb238")end
part(top*CFrame.new(0,2,11),Vector3.new(26,4,.4),"ffb238")
part(top*CFrame.new(0,-.4,-15),Vector3.new(7,.8,9),"ff7a2e",M.DiamondPlate)
for _,x in ipairs({-12,12})do
local lamp=part(top*CFrame.new(x,4.6,-9),Vector3.new(1.2,1.2,1.2),"fff2d0",M.Neon,true)
local l=Instance.new("PointLight")l.Range=26 l.Brightness=1.6 l.Color=Color3.fromRGB(255,236,200)l.Parent=lamp
end
local back=part(top*CFrame.new(-9,4,10.4),Vector3.new(6,8,.4),"9fb4c4",M.DiamondPlate)
text(part(top*CFrame.new(3,6,10.5),Vector3.new(16,3,.3),"12161d",M.Metal,true),Enum.NormalId.Front,"ПРЫГАЙТЕ С ОРАНЖЕВОЙ ДОСКИ","ffd08a")
local up=prompt(door,"Подняться наверх",s.name)
TRIG(up):Connect(function(p)
local r=c.rootOf(p)
if not p:GetAttribute("OnFoot")or not r or(r.Position-door.Position).Magnitude>16 then return end
if c.stars(p)>0 then say(p,"СНАЧАЛА ОТОРВИТЕСЬ ОТ ПОЛИЦИИ")return end
r.AssemblyLinearVelocity=Vector3.zero
r.CFrame=top*CFrame.new(0,3.5,6)
Hustle.jumped(p,s.id)
FIRE(net,p,"jump",s.id)
end)
local down=prompt(back,"Спуститься",s.name)
TRIG(down):Connect(function(p)
local r=c.rootOf(p)
if not r or(r.Position-back.Position).Magnitude>16 then return end
r.AssemblyLinearVelocity=Vector3.zero r.CFrame=d*CFrame.new(0,3.5,-5)
end)
end
end
return Hustle
end
return Hustle

end)() end
MODS.Shine=function(game,script,require) return (function()

local Shine={STAR="rbxassetid://121925432740336",STREAK="rbxassetid://72552044961639"}
local V,C=Vector3.new,CFrame.new
local clamp,max,min=math.clamp,math.max,math.min
local SPOTS={
{.24,.60,-.66,V(.16,.96,-.22),34,2.3},{-.24,.60,-.66,V(-.16,.96,-.22),34,2.3},{0,.80,-.27,V(0,.66,-.75),70,2.7},
{.26,.985,.08,V(.2,.98,0),38,2.2},{-.26,.985,.08,V(-.2,.98,0),38,2.2},{0,.82,.5,V(0,.6,.8),70,2.3},
{.26,.66,.82,V(.12,.97,.2),34,1.9},{-.26,.66,.82,V(-.12,.97,.2),34,1.9},
{.94,.56,-.55,V(.84,.52,-.12),26,1.7},{-.94,.56,-.55,V(-.84,.52,-.12),26,1.7},{.94,.57,.5,V(.84,.52,.12),26,1.7},{-.94,.57,.5,V(-.84,.52,.12),26,1.7},
}
local FAR={{0,.80,-.27,V(0,.66,-.75),44,2.6},{0,.82,.5,V(0,.6,.8),44,2.4},{0,.985,.08,V(0,1,0),40,2.2}}
function Shine.new(G,R)
local lighting=game:GetService("Lighting")
local host=Instance.new("Part")
host.Name="NYDShine"host.Anchored=true host.CanCollide=false host.CanQuery=false host.CanTouch=false host.Transparency=1 host.Size=V(1,1,1)
host.CFrame=C(R.origin,-60,1500)host.Parent=workspace
local function beam(texture)
local a,b=Instance.new("Attachment"),Instance.new("Attachment")a.Parent=host b.Parent=host
local q=Instance.new("Beam")
q.Attachment0=a q.Attachment1=b q.Texture=texture q.TextureMode=Enum.TextureMode.Stretch q.TextureLength=1 q.TextureSpeed=0
q.LightEmission=1 q.LightInfluence=0 q.FaceCamera=true q.Segments=1 q.CurveSize0=0 q.CurveSize1=0 q.ZOffset=.7 q.Enabled=false q.Parent=host
return{q=q,a=a,b=b,k=0}
end
local stars,streaks,far={},{},{}
for i=1,#SPOTS do stars[i]=beam(Shine.STAR)end
for i=1,2 do streaks[i]=beam(Shine.STREAK)end
for i=1,20 do far[i]=beam(Shine.STAR)end
local lit,checkAt,sunAt,lampsAt,near=0,0,0,0,{}
local shade=setmetatable({},{__mode="k"})
local walls=RaycastParams.new()walls.FilterType=Enum.RaycastFilterType.Include walls.FilterDescendantsInstances={}
local function free(pos,dir)return workspace:Raycast(pos,dir*1100,walls)==nil end
local function draw(s,power,pos,right,size,color,dt)
s.k+=(power-s.k)*min(1,dt*(power>s.k and 22 or 9)) 
if s.k<.03 then if s.on then s.on=false s.q.Enabled=false end return end
local r=size*(.55+.75*min(1.4,s.k))
s.a.WorldPosition=pos-right*r s.b.WorldPosition=pos+right*r
s.q.Width0=r*2 s.q.Width1=r*2
s.q.Brightness=1+3.2*s.k
s.q.Transparency=NumberSequence.new(clamp(1-s.k*1.1,0,1))
if s.color~=color then s.color=color s.q.Color=ColorSequence.new(color)end
if not s.on then s.on=true s.q.Enabled=true end
end
local self={}
function self.tick(dt,cf,dims,cars,on)
local cam=_G.NYDCAM()
local eye,right=cam.CFrame.Position,cam.CFrame.RightVector
local now=os.clock()
if now>checkAt then
checkAt=now+.16
if not self.ready or now>self.ready then
self.ready=now+20
local list={}for _,p in ipairs(workspace:GetChildren())do if p.Name=="PatrolCover"then list[#list+1]=p end end
walls.FilterDescendantsInstances=list
end
local sun=lighting:GetSunDirection()
self.sun=sun
self.day=clamp((sun.Y-.015)*9,0,1)
self.gain=1.25-.6*clamp((sun.Y-.35)*1.6,0,1) 
self.color=Color3.new(1,.66,.36):Lerp(Color3.new(1,.96,.88),clamp(sun.Y*2.2,0,1))
self.free=on and cf and self.day>0 and free(cf.Position+V(0,6,0),sun)or false
table.clear(near)
if self.day<.35 and cf and G.lampHeads and G.lightsOn then
local p=cf.Position
for _,h in ipairs(G.lampHeads)do
local q=h[2]
local d=(q.X-p.X)^2+(q.Z-p.Z)^2
if d<110^2 then
if#near<4 then near[#near+1]={q,d}else
local w=1 for i=2,4 do if near[i][2]>near[w][2]then w=i end end
if d<near[w][2]then near[w]={q,d}end
end
end
end
end
end
lit+=((self.free and 1 or 0)-lit)*min(1,dt*5)
local sun,day=self.sun,self.day
local show=on and cf~=nil and dims~=nil and(G.quality or 2)>=2 and G.effects~=false
for i,s in ipairs(SPOTS)do
local b=stars[i]
if not show then draw(b,0,V(),right,1,self.color,dt)continue end
local z=s[3]<0 and -dims.front*s[3]or dims.rear*s[3]
local at=V(s[1]*dims.width*.5,s[2]*dims.height,z)
local n=cf:VectorToWorldSpace(s[4])
local pos=cf*at
local view=(eye-pos).Unit
local best,power,color,half=0,0,self.color,nil
if day>0 and lit>.02 then
local h=(sun+view).Unit
power=max(0,n:Dot(h))^(s[5]*.58)*lit*day*self.gain
best,half=power,h
end
for _,l in ipairs(near)do
local to=l[1]-pos
local d=to.Magnitude
local h=(to/d+view).Unit
local p=max(0,n:Dot(h))^(s[5]*.7)*900/(900+d*d)*.95
if p>best then best,power,color,half=p,p,Color3.new(1,.84,.6),h end
end
if n:Dot(view)<.04 then best=0 end
if half and best>.02 then
local l=cf:VectorToObjectSpace(half)-s[4]
pos=cf*(at+V(clamp(l.X*1.6,-.9,.9),0,clamp(l.Z*3.4,-2.2,2.2)))
end
draw(b,best,pos,right,s[6],color,dt)
end
for i,q in ipairs({-1,1})do
local s=streaks[i]
local k=0
if show then
local n=cf:VectorToWorldSpace(V(q*.93,.36,0))
local mid=cf*V(q*dims.width*.47,dims.height*.55,(dims.front+dims.rear)*.5)
local view=(eye-mid).Unit
if n:Dot(view)>.1 then
if day>0 then k=max(0,n:Dot((sun+view).Unit))^9*lit*day*.75 end
for _,l in ipairs(near)do
local to=l[1]-mid local d=to.Magnitude
k=max(k,max(0,n:Dot((to/d+view).Unit))^7*700/(700+d*d)*.7)
end
s.a.WorldPosition=cf*V(q*dims.width*.476,dims.height*.555,dims.front*.74)
s.b.WorldPosition=cf*V(q*dims.width*.476,dims.height*.565,dims.rear*.8)
end
end
s.k+=(k-s.k)*min(1,dt*10)
local vis=s.k>.03
if vis~=s.on then s.on=vis s.q.Enabled=vis end
if vis then
s.q.Width0=.34 s.q.Width1=.34 s.q.Brightness=1+1.6*s.k s.q.Transparency=NumberSequence.new(clamp(1-s.k*.95,.15,1))
s.q.Color=ColorSequence.new(day>.2 and self.color or Color3.new(1,.86,.64))
end
end
local used=0
if on and day>.1 and(G.quality or 2)>=3 and G.effects~=false then
local budget=2
for _,a in ipairs(cars)do
if used>=18 then break end
if a.obj and a.obj.PrimaryPart and a.x then
local dx,dz=a.x-eye.X,a.z-eye.Z
local d2=dx*dx+dz*dz
if d2<300^2 and d2>20^2 then
local key=shade[a]
if(not key or now>key.t)and budget>0 then
budget-=1 key={t=now+.5+math.random()*.4,free=free(V(a.x,a.y+6,a.z),sun)}shade[a]=key
end
if key and key.free then
local meta=G.V3 and G.V3[a.kit or ""]
if a.kitOf~=a.obj then a.kitOf=a.obj a.kit=a.obj:GetAttribute("Kit")or ""end
meta=G.V3 and G.V3[a.kit]
if meta then
local dm=meta.dims
local f=a.obj.PrimaryPart.CFrame
for _,s in ipairs(FAR)do
local z=s[3]<0 and -dm.front*s[3]or dm.rear*s[3]
local pos=f*V(s[1],s[2]*dm.height,z)
local n=f:VectorToWorldSpace(s[4])
local view=(eye-pos).Unit
local p=n:Dot(view)>0 and max(0,n:Dot((sun+view).Unit))^s[5]*day or 0
if p>.04 and used<18 then
used+=1
local b=far[used]b.k=p
draw(b,p,pos,right,s[6]*(1+math.sqrt(d2)*.006),self.color,dt)
end
end
end
end
end
end
end
end
for i=used+1,#far do local b=far[i]if b.on then b.on=false b.k=0 b.q.Enabled=false end end
end
return self
end
return Shine

end)() end
MODS.Villa=function(game,script,require) return (function()

local Villa={}
local V,C,A=Vector3.new,CFrame.new,CFrame.Angles
local pi=math.pi
local M=Enum.Material
local S=4 
Villa.S=S
Villa.FLOOR=.6
Villa.UP=13.2 
Villa.zones={{-20.24,-16,-.86,-2.85,0},{-5.09,-6.23,6.65,.71,0},{-12.74,-18.55,6.65,-5.15,1}}
function Villa.inside(f,pos)
local p=f.base:PointToObjectSpace(pos)
local x,y,h=p.X/S,-p.Z/S,p.Y
if h<-3 or h>27 then return false end
local storey=h>12.4 and 1 or 0
for _,z in ipairs(Villa.zones)do if z[5]==storey and x>z[1]and x<z[3]and y>z[2]and y<z[4]then return true end end
return false
end
Villa.spots={{x=1.05*S,y=.62,z=2.75*S,a=0},{x=4.75*S,y=.62,z=2.75*S,a=0}}
local WHITE,STONE,DARK,OAK,BRONZE,SAND=0xF4F2ED,0xCFC4B0,0x1E2125,0xA97C50,0x3A2F26,0xE8D3A2
function Villa.build(K,f)
local model=Instance.new("Model")model.Name="NYDApartment_"..f.id
local T=K.tools(model)
local put,seat=K.put,K.seat
local part,glow=T.part,T.glow
local base=f.base*C(0,Villa.FLOOR,0)
local UP=Villa.UP
local function at(x,h,y,r)return base*C(x*S,h,-y*S)*A(0,r or 0,0)end
local N,SO,W,E=0,pi,pi/2,-pi/2
local function drive(p)p:SetAttribute("Drive",true)return p end 
local function slab(x0,y0,x1,y1,h,t,color,mat,o)return part(at((x0+x1)/2,h-t/2,(y0+y1)/2),(x1-x0)*S,t,(y1-y0)*S,color,mat,o)end
local function pane(cx,cy,h0,h1,len,alongX,kind)
local r=alongX and 0 or pi/2
local c=at(cx,(h0+h1)/2,cy,r)
local w,h=len*S,h1-h0
for _,q in ipairs({-1,1})do part(c*C(q*(w/2-.12),0,0),.24,h,.7,DARK,M.Metal,{soft=true})part(c*C(0,q*(h/2-.12),0),w,.24,.7,DARK,M.Metal,{soft=true,ghost=q<0 and kind~="win"})end
local function glass(x,ww,z)part(c*C(x,0,z or 0),ww,h-.3,.16,0xBFE3EA,M.Glass,{alpha=.74,refl=.06,soft=true})end
if kind=="win"then
local n=math.max(1,math.floor(len/1.6+.5))
glass(0,w-.4)
for i=1,n-1 do part(c*C(-w/2+i*w/n,0,0),.2,h,.5,DARK,M.Metal,{ghost=true,soft=true})end
elseif kind=="slide"then 
local g=math.min(7,w*.42)
for _,q in ipairs({-1,1})do glass(q*(w/4+g/4),(w-g)/2,q*.16)part(c*C(q*g/2,0,q*.16),.22,h,.4,DARK,M.Metal,{ghost=true,soft=true})end
elseif kind=="door"then
local leaf=part(c*C(-w/2+.2,-.15,-w/2+.3)*A(0,pi/2,0),w-.6,h-.4,.22,0x6B4A32,M.Wood,{ghost=true})part(leaf.CFrame*C(w/2-1,0,0),.2,.5,.6,0xC9A66A,M.Metal,{ghost=true,soft=true})
end
end
local function wall(x0,y0,x1,y1,h0,h,t,color,mat,holes,o)
local alongX=math.abs(x1-x0)>math.abs(y1-y0)
local a,b=alongX and math.min(x0,x1)or math.min(y0,y1),alongX and math.max(x0,x1)or math.max(y0,y1)
a-=t/2 b+=t/2
local fix=alongX and y0 or x0
local function seg(p,q,lo,hi)
if q-p<.02 or hi-lo<.05 then return end
local m,l=(p+q)/2,(q-p)*S
local s=part(at(alongX and m or fix,h0+(lo+hi)/2,alongX and fix or m),alongX and l or t*S,hi-lo,alongX and t*S or l,color,mat)
if o and o.drive then drive(s)end
end
local c=a
table.sort(holes or{},function(p,q)return p[1]<q[1]end)
for _,q in ipairs(holes or{})do
local lo,hi=(q[3]or 0)*S,(q[4]or 2.85)*S
seg(c,q[1],0,h)seg(q[1],q[2],0,lo)seg(q[1],q[2],hi,h)
if q[5]~="hole"then pane(alongX and(q[1]+q[2])/2 or fix,alongX and fix or(q[1]+q[2])/2,h0+lo,h0+hi,q[2]-q[1],alongX,q[5]or "win")end
c=q[2]
end
seg(c,b,0,h)
end
local H=12
local ex,it=.3,.22
local d1=function(p,w)return{p-(w or 1.15)/2,p+(w or 1.15)/2,0,2.3,"door"}end
local open=function(a,b)return{a,b,0,2.6,"hole"}end
slab(-20.39,-16.15,-.71,-2.7,0,.6,0xD8D2C6,M.Marble,{refl=.05})slab(-5.24,-6.38,6.8,.86,0,.6,0x8E9296,M.Concrete,{refl=.06})
local brick={STONE,M.Limestone}
local d={drive=true}
wall(-20.24,-16,-.86,-16,0,H,ex,brick[1],brick[2],{{-19.7,-13.2,0,2.85},{-11.5,-9.65,0,2.6,"slide"},{-7.7,-1.6,0,2.85}},d)
wall(-20.24,-16,-20.24,-2.85,0,H,ex,brick[1],brick[2],{{-15.4,-10.6,0,2.85},{-9.2,-8.4,1.6,2.4},{-6.8,-3.8,0,2.85}},d)
wall(-20.24,-2.85,-5.09,-2.85,0,H,ex,brick[1],brick[2],{{-18.2,-15.18,0,2.85},{-12.37,-9.35,0,2.85},{-7.4,-6.1,0,2.5,"slide"}},d)
wall(-5.09,-2.85,-.86,-2.85,0,H,ex,WHITE,M.Plaster,{d1(-3)})
wall(-.86,-16,-.86,-6.23,0,H,ex,brick[1],brick[2],{{-15,-10.8,0,2.75,"slide"}},d)
wall(-.86,-6.23,-.86,.71,0,H,ex,WHITE,M.Plaster,{d1(-4.6,1.3)})
wall(-.86,-6.23,6.65,-6.23,0,H,ex,brick[1],brick[2],nil,d)
wall(6.65,-6.23,6.65,.71,0,H,ex,brick[1],brick[2],{{-5.48,-4.26,0,2.75},{-3.36,-2.14,0,2.75},{-1.24,-.02,0,2.75}},d)
wall(-5.09,.71,6.65,.71,0,H,ex,brick[1],brick[2],{{-4.25,-3.63,0,2.75},{-3.35,-2.73,0,2.75},{-2.45,-1.83,0,2.75},{.25,5.55,0,2.65,"hole"}},d)
wall(-5.09,-2.85,-5.09,.71,0,H,ex,brick[1],brick[2],nil,d)
wall(-12.61,-16,-12.61,-10.85,0,H,it,WHITE,M.Plaster)
wall(-8.45,-16,-8.45,-10.85,0,H,it,WHITE,M.Plaster)wall(-8.45,-9.75,-8.45,-2.85,0,H,it,WHITE,M.Plaster)
wall(-20.24,-9.85,-17.15,-9.85,0,H,it,WHITE,M.Plaster)wall(-17.15,-9.85,-17.15,-7.63,0,H,it,WHITE,M.Plaster,{d1(-8.7)})
wall(-20.24,-7.63,-8.45,-7.63,0,H,it,WHITE,M.Plaster,{{-16.7,-14.6,0,2.6,"hole"},d1(-10.4)})wall(-12.99,-7.63,-12.99,-2.85,0,H,it,WHITE,M.Plaster)
wall(-8.45,-5.99,-5.05,-5.99,0,H,it,WHITE,M.Plaster,{d1(-6.75,1.3)})wall(-5.05,-5.99,-5.05,-2.85,0,H,it,WHITE,M.Plaster)
wall(-5.11,-7.65,-.86,-7.65,0,H,it,WHITE,M.Plaster)wall(-5.11,-9.85,-.86,-9.85,0,H,it,WHITE,M.Plaster)
for _,q in ipairs({{-20.09,-15.85,-12.74,-9.98},{-13.11,-7.52,-8.58,-3},{-20.09,-7.52,-13.11,-3}})do slab(q[1],q[2],q[3],q[4],.06,.1,OAK,M.WoodPlanks,{ghost=true,soft=true})end
local st={-4.94,-9.78,-1.01,-7.73} 
for _,q in ipairs({{-12.89,-18.7,6.8,st[2]},{-12.89,st[4],6.8,-5},{-12.89,st[2],st[1],st[4]},{st[3],st[2],6.8,st[4]}})do
slab(q[1],q[2],q[3],q[4],UP,.6,OAK,M.WoodPlanks)slab(q[1],q[2],q[3],q[4],UP-.6,.6,WHITE,M.Plaster,{soft=true})
end
slab(-20.1,-15.86,-12.89,-2.99,12.04,.1,WHITE,M.Plaster,{ghost=true,soft=true})slab(-12.89,-5,-5.2,-2.99,12.04,.1,WHITE,M.Plaster,{ghost=true,soft=true})slab(-4.95,-5,6.5,.56,12.04,.1,WHITE,M.Plaster,{ghost=true,soft=true})
for _,q in ipairs({{-12.89,-18.7,6.8,-16.15},{-.71,-16.15,6.8,-6.38}})do slab(q[1],q[2],q[3],q[4],UP-1.2,.2,0x9A6E46,M.WoodPlanks,{ghost=true})end
slab(-20.39,-16.15,-12.89,-2.7,UP,1.2,0x9A7552,M.WoodPlanks)slab(-12.89,-5,-5.24,-2.7,UP,1.2,0xB8B2A8,M.Concrete)slab(-5.24,-5,6.8,.86,UP,1.2,0xB8B2A8,M.Concrete)
for _,q in ipairs({{-12.89,-2.8,-5.24,-2.8},{-5.24,.76,6.8,.76}})do slab(q[1]-.08,q[2]-.1,q[3]+.08,q[4]+.14,UP+1.2,2.6,DARK,M.Metal,{soft=true})end
slab(6.7,-5,6.86,.9,UP+1.2,2.6,DARK,M.Metal,{soft=true})slab(-5.3,-2.8,-5.14,.9,UP+1.2,2.6,DARK,M.Metal,{soft=true})
local u=UP
wall(-12.74,-18.55,6.65,-18.55,u,H,ex,WHITE,M.Plaster,{{-12.2,-9.18},{-7.32,-1.5},{-.41,2.61},{4.1,6.5}})
wall(-12.74,-18.55,-12.74,-5.15,u,H,ex,WHITE,M.Plaster,{{-18.31,-15.29},{-12.79,-12.17},{-11.87,-11.25},{-10.95,-10.33},{-9.02,-6,0,2.6,"slide"}})
wall(-12.74,-5.15,6.65,-5.15,u,H,ex,WHITE,M.Plaster,{{-7.56,-1.74},{.28,3.3},{4.1,6.5}})
wall(6.65,-18.55,6.65,-5.15,u,H,ex,WHITE,M.Plaster,{{-18.4,-15.9},{-11.61,-10.99},{-10.69,-10.07},{-7.7,-5.3}})
wall(-8.45,-18.55,-8.45,-5.15,u,H,it,WHITE,M.Plaster,{d1(-16.2),d1(-11.4),d1(-8.6)})
wall(-12.74,-13.04,-8.45,-13.04,u,H,it,WHITE,M.Plaster)wall(-12.74,-9.85,-8.45,-9.85,u,H,it,WHITE,M.Plaster)wall(-10.25,-13.04,-10.25,-9.85,u,H,it,WHITE,M.Plaster,{d1(-11.4)})
wall(-.86,-18.55,-.86,-5.15,u,H,it,WHITE,M.Plaster,{d1(-15.9),d1(-5.95,1.1)})
wall(-.86,-13,6.65,-13,u,H,it,WHITE,M.Plaster)wall(-.86,-9.85,6.65,-9.85,u,H,it,WHITE,M.Plaster,{d1(1.3),d1(4.6)})wall(3.43,-13,3.43,-9.85,u,H,it,WHITE,M.Plaster)
wall(1.98,-15,1.98,-13,u,H,it,WHITE,M.Plaster)wall(1.98,-15,6.65,-15,u,H,it,WHITE,M.Plaster,{d1(2.75,1.1)})
wall(-5.11,-7.65,-.86,-7.65,u,H,it,WHITE,M.Plaster)wall(-5.11,-9.85,-.86,-9.85,u,H,it,WHITE,M.Plaster)
slab(-12.95,-18.76,6.86,-4.94,u+H+1.2,1.2,WHITE,M.Plaster)slab(-13.05,-18.86,6.96,-4.84,u+H+2.2,1,DARK,M.Metal)glow(at(-3.04,u+H+.9,-4.86),19.9*S,.16,.16,0xFFE2B4)glow(at(-3.04,u+H+.9,-18.84),19.9*S,.16,.16,0xFFE2B4)
glow(at(-3.04,u-.5,-18.78),19.6*S,.14,.14,0xFFE2B4)glow(at(6.88,u-.5,-11.8),.14,.14,13.6*S,0xFFE2B4)
for x=-12.6,-8,.34 do part(at(x,u+H/2,-4.93),.3,H,.5,0x9A6E46,M.Wood,{ghost=true,soft=true})end
local rise=UP/22
for i=1,11 do
local x=-5.11+(i-.5)*3/11
part(at(x,i*rise-.16,-8.23),3/11*S+.12,.32,1*S,OAK,M.Wood)glow(at(x-3/22,i*rise-.4,-8.23),.06,.08,3.4,0xFFE2B4)
part(at(-2.11-(i-.5)*3/11,(11+i)*rise-.16,-9.28),3/11*S+.12,.32,1*S,OAK,M.Wood)
end
slab(-2.11,-9.78,-1.01,-7.73,11*rise,.5,OAK,M.Wood)
part(at(-3.6,UP*.5,-8.75)*A(0,0,0),3*S,UP*.9,.16,0xBFE3EA,M.Glass,{alpha=.78,soft=true})
part(at(-4.9,u+1.9,-8.2),.16,3.6,1*S,0xBFE3EA,M.Glass,{alpha=.7,soft=true})part(at(-4.9,u+3.75,-8.2),.3,.2,1*S,DARK,M.Metal,{ghost=true})
for _,q in ipairs({{6.3,-18.2},{6.3,-12.3},{2.8,-18.2},{-12.4,-18.2}})do T.disc(at(q[1],UP/2-.6,q[2]),UP-1.2,1.5,WHITE,M.SmoothPlastic)end
local function lamp(x,h,y,range,bright,big)
local r=big or 1.2
local g=T.disc(at(x,h-.1,y),.12,r,0xFFF0D8,M.Neon,{ghost=true,soft=true})T.point(g,0xFFDDB0,range or 26,bright or 1.1)
end
for _,q in ipairs({{-16.6,-13},{-10.5,-13.4},{-4.6,-12.8},{-13,-8.8},{-10.8,-5.2},{-16.6,-5.2},{-3,-5.2},{-18.7,-8.75}})do lamp(q[1],H-.02,q[2])end
for _,q in ipairs({{-4.7,-15},{-4.7,-6.4},{2.9,-7.5},{1.3,-11.4},{5,-11.4},{4.3,-14},{2.9,-16.8},{-10.6,-16},{-10.6,-7.4},{-11.4,-11.4}})do lamp(q[1],u+H-.02,q[2])end
local lift
do
local c=at(-4.93,0,-4.4,E)
part(c*C(0,5.2,0),7.6,10.4,.3,DARK,M.Metal)
for _,q in ipairs({-1,1})do local p=part(c*C(q*1.5,4.6,-.24),2.9,9.2,.2,0xC9D0D6,M.Metal,{refl=.25})lift=lift or p end
glow(c*C(0,9.7,-.24),6,.16,.16,0x4FE0E8)
local tag=part(c*C(0,10.4,-.2),7,.9,.12,0x101317,M.Metal,{ghost=true})T.sign(tag,Enum.NormalId.Front,"ЛИФТ  •  ГАРАЖ ПОД ДОМОМ",0xFFFFFF)
end
local down=T.prompt(lift,"Спуститься в гараж под домом","Ваши машины",{key=Enum.KeyCode.E,dist=9})
do
local g=at(2.9,0,-2.75)
slab(-.71,-6.08,6.5,.86,.08,.12,0x2A2E33,M.SmoothPlastic,{ghost=true,soft=true,refl=.18})
for _,s in ipairs(Villa.spots)do
local c=f.base*C(s.x,Villa.FLOOR+.1,s.z)
part(c*C(0,.02,0),11.6,.1,22,0x15181C,M.SmoothPlastic,{ghost=true,soft=true,refl=.2})
for _,q in ipairs({-1,1})do glow(c*C(q*5.9,.08,0),.16,.1,22,0x4FE0E8)glow(c*C(0,.08,q*11),11.9,.1,.16,0x4FE0E8)end
for i=0,5 do local a=i*pi/3 glow(c*C(math.sin(a)*4.2,H-.35,math.cos(a)*6)*A(0,a,0),4.4,.14,.24,i%2==0 and 0xF4FBFF or 0x4FE0E8)end
local k=part(c*C(0,H-.4,0),.4,.2,.4,0xFFFFFF,M.Neon,{ghost=true,soft=true})T.point(k,0xEAF6FF,28,1.6)
end
part(at(2.9,H-1.1,.6),5.3*S,1.7,.4,DARK,M.Metal,{ghost=true})for i=0,3 do part(at(2.9,H-.75,-.2-i*.62),5.3*S,.18,2.3,0x2B3036,M.Metal,{ghost=true,soft=true})end
for _,x in ipairs({.2,5.6})do glow(at(x,5.3,.9),.16,10.6,.16,0x4FE0E8)end glow(at(2.9,10.75,.9),5.4*S,.16,.16,0x4FE0E8)
local n=part(at(2.9,8.6,-6.03,N),20,2.6,.14,0x14171B,M.Metal,{ghost=true})T.sign(n,Enum.NormalId.Front,"BEACH GARAGE",0x4FE0E8,Enum.Font.Michroma,2.4)T.face(n,Enum.NormalId.Front,0x4FE0E8,13,1)
for i=0,4 do part(at(.3+i*1.3,1.9,-5.75),4.9,3.8,2,i==2 and 0x4A9CA6 or 0x2B3036,M.Metal)for k=0,2 do part(at(.3+i*1.3,.9+k*1.2,-5.49),4.2,.12,.1,0xC9D0D6,M.Metal,{ghost=true,soft=true})end end
part(at(2.9,3.95,-5.72),6.6*S,.3,2.4,0xA97C50,M.WoodPlanks)
for i=0,3 do T.disc(at(-.3,1+i*1.15,-.05),1.1,2.9,0x17181A,M.SmoothPlastic)end
end
local stop=drive(part(at(2.9,5.3,.8),5.3*S,10.6,.6,0xFFFFFF,nil,{alpha=1,ghost=true,soft=true}))stop:SetAttribute("CarOnly",true)
model.Parent=workspace
local X0,Z0=f.base.Position.X,f.base.Position.Z
local L=f.land 
local x0,z0,x1,z1=L[1],L[2],L[3],L[4]
local zc,zw=(z0+z1)/2,z1-z0
local function g(x,y,z,r)return C(x,y,z)*A(0,r or 0,0)end 
local yard=x0+290 
drive(part(g((x0+yard)/2,-3.1,zc),yard-x0,6,zw,0x8B8B81,M.Concrete))
drive(part(g((x0+yard)/2,-.06,zc),yard-x0-1,.14,zw-2,0x5D8A45,M.Grass,{soft=true}))
local fx0=x0+14
local gz=f.gate.Position.Z 
local house=f.gate.Position.X
drive(part(g((x0+house)/2,-.05,gz),house-x0,.26,27,0xB9B4AA,M.Slate,{soft=true}))
for i=0,5 do part(g(x0+16+i*16,.09,gz),.5,.06,25,0x8D887E,M.Concrete,{ghost=true,soft=true})end
for _,q in ipairs({-1,1})do for i=0,6 do local b=g(x0+14+i*13,.3,gz+q*14.4)T.disc(b,.5,1,DARK,M.Metal,{ghost=true})glow(b*C(0,.3,0),.7,.1,.7,0xFFE2B4)end end
local porch=at(-6.9,0,-.9)
slab(-8.56,-2.7,-5.24,.86,0,.6,0xD8D2C6,M.Marble)
part(g((house-26+porch.Position.X)/2-4,-.02,porch.Position.Z),porch.Position.X-house+38,.24,9,0xD8D2C6,M.Marble,{soft=true})part(g(house-32,-.02,(gz+porch.Position.Z)/2),9,.24,math.abs(porch.Position.Z-gz)+8,0xD8D2C6,M.Marble,{soft=true})
part(g((fx0+house-28)/2,-.02,f.door.Position.Z),house-28-fx0,.24,6,0xD8D2C6,M.Marble,{soft=true}) 
slab(-8.9,-2.7,-5.24,1.3,10.8,.7,DARK,M.Metal)for _,x in ipairs({-8.7,-5.5})do part(at(x,5.05,1.1),.6,10.1,.6,BRONZE,M.Metal)end
local lampP=glow(at(-7.1,10.05,-.8),9,.1,6,0xFFE9C8,{alpha=.2})T.face(lampP,Enum.NormalId.Bottom,0xFFE2B4,18,1.8)
T.bush(at(-8.6,0,.4),.9,0x2B2F34)T.bush(at(-5.6,0,.4),.9,0x2B2F34)
local gw=26 
local wz=f.door.Position.Z
local fx=fx0
local function post(z,x,big)
local s=big and 3.4 or 2.2
local h=big and 14 or 11
drive(part(g(x or fx,h/2,z),s,h,s,STONE,M.Limestone))part(g(x or fx,h+.25,z),s+.6,.5,s+.6,DARK,M.Metal,{ghost=true})
local b=glow(g(x or fx,h+1.1,z),1.1,1.2,1.1,0xFFE6C0)part(g(x or fx,h+1.85,z),1.5,.25,1.5,DARK,M.Metal,{ghost=true})if big then T.point(b,0xFFD9A0,30,1.4)end
end
local function bay(a,b) 
local m,w=(a+b)/2,b-a
drive(part(g(fx,1.4,m),1.5,2.8,w,STONE,M.Limestone))
part(g(fx,6.3,m),.4,7,w,BRONZE,M.Metal,{refl=.04})
for k=0,4 do part(g(fx-.35,3.6+k*1.4,m),.3,.5,w,0x5C4A38,M.Metal,{ghost=true,soft=true})end
glow(g(fx-.85,2.75,m),.12,.12,w-1,0xFFD9A0)part(g(fx,10,m),.9,.4,w,DARK,M.Metal,{ghost=true})
part(g(fx+3.4,3.6,m),3.2,7.2,w-1,0x3F6B38,M.LeafyGrass,{soft=true})
end
local function run(a,b)local n=math.max(1,math.floor((b-a)/22+.5))for i=0,n-1 do local p,q=a+(b-a)*i/n,a+(b-a)*(i+1)/n bay(p+1,q-1)if i>0 then post(p)end end end
local ga,gb=gz-gw/2,gz+gw/2
local wa,wb=wz-4.5,wz+4.5
run(z0+1,ga)run(gb,wa)run(wb,z1-1)
post(z0+1)post(z1-1)post(ga,nil,true)post(gb,nil,true)post(wa,nil,true)post(wb,nil,true)
drive(part(g(fx,15.6,gz),2.4,1.4,gw+6,DARK,M.Metal))local sign=part(g(fx-1.4,17.6,gz)*A(0,pi/2,0),24,2.8,.3,0x14171B,M.Metal,{ghost=true})T.sign(sign,Enum.NormalId.Front,f.title,0xFFE2B4,Enum.Font.Michroma,2.6)
glow(g(fx-1.3,14.8,gz),.16,.16,gw+4,0xFFE2B4)
local gate=Instance.new("Model")gate.Name="Gate"gate.Parent=model
local G=K.tools(gate)
G.part(g(fx+.6,1,gz),.5,.8,gw-1,DARK,M.Metal,{ghost=true})G.part(g(fx+.6,11,gz),.5,.8,gw-1,DARK,M.Metal,{ghost=true})
for i=0,16 do G.part(g(fx+.6,6,gz-gw/2+1.2+i*(gw-2.4)/16),.36,9.4,.7,i%4==0 and 0xC9A66A or BRONZE,M.Metal,{ghost=true})end
G.glow(g(fx+.2,6,gz),.1,.2,gw-2,0xFFE2B4)
local block=part(g(fx+.6,7,gz),1.6,14,gw,0xFFFFFF,nil,{alpha=1,soft=true})block.Name="GateBlock"
local wd=part(g(fx-.5,5,wz),.4,9.6,7,BRONZE,M.Metal)glow(g(fx-.75,5,wz),.1,9,.3,0xFFE2B4)part(g(fx-.8,4.8,wz-2.4),.3,2.6,.3,0xC9A66A,M.Metal,{ghost=true,refl=.2})
part(g(fx,11.4,wz),1.8,3.2,9,STONE,M.Limestone)local plate=part(g(fx-1,11.4,wz)*A(0,pi/2,0),7.6,2,.2,0x14171B,M.Metal,{ghost=true})T.sign(plate,Enum.NormalId.Front,"ВХОД",0xFFE2B4)
local inner=part(g(fx+.6,5,wz),.4,9.6,7,BRONZE,M.Metal)
local ring=T.disc(g(fx-6,.2,wz),.12,5,0x5AFF96,M.Neon,{alpha=.4,ghost=true,soft=true})T.board(ring,"🏠  "..f.title.."  •  "..K.money(f.price),0x78FFAA,{w=230,h=50,y=6,far=300})
local leave=T.prompt(inner,"Выйти на набережную",f.title,{key=Enum.KeyCode.E,dist=9})
for _,q in ipairs({{z0+1,1},{z1-1,-1}})do
for i=0,12 do local x=fx+14+i*26 local low=x>yard and(x-yard)*.055 or 0 drive(part(g(x,4.2-low,q[1]),26,9,1.2,WHITE,M.Plaster))part(g(x,8.9-low,q[1]),26,.4,1.8,DARK,M.Metal,{ghost=true,soft=true})if x<yard-10 then part(g(x,3.4,q[1]+q[2]*2.6),25,6.8,3,0x3F6B38,M.LeafyGrass,{soft=true})end end
part(g((yard+x1)/2,10,q[1]),x1-yard,34,1,0xFFFFFF,nil,{alpha=1,soft=true})
end
part(g(x1-8,8,zc),1,40,zw,0xFFFFFF,nil,{alpha=1,soft=true})
local function palm(x,z,h,k)
local lean=.05+(k%4)*.025
local c=g(x,0,z,k*1.7)
local top
for i=0,4 do local s=c*A(0,0,lean*i*.7)*C(0,h*(i+.5)/5,0)T.disc(s,h/5+.5,1.7-i*.17,i%2==0 and 0x8B6B48 or 0x7D5E3E,M.Wood,{ghost=i>1,soft=i>1})top=s end
top=top*C(0,h/10,0)
for i=0,8 do
local a=top*A(0,i*2*pi/9+k,0)
local p=a*A(.28,0,0)part(p*C(0,.5,-3.2),1.7,.14,6.6,i%2==0 and 0x4C8A3E or 0x3F7A36,M.LeafyGrass,{ghost=true})
local q=p*C(0,.5,-6.3)*A(-.62,0,0)part(q*C(0,0,-2.7),1.2,.12,5.8,i%2==0 and 0x5A9A48 or 0x4C8A3E,M.LeafyGrass,{ghost=true})
local r=q*C(0,0,-5.4)*A(-.5,0,0)part(r*C(0,0,-1.6),.6,.1,3.6,0x6AA852,M.LeafyGrass,{ghost=true,soft=true})
end
for i=0,2 do T.ball(top*A(0,i*2.1,0)*C(0,-.4,-.9),1,0x6B4A2A,M.Wood,{ghost=true,soft=true})end
end
local pk=0
for _,q in ipairs({{42,gz-24},{74,gz-26},{42,gz+44},{78,gz+58},{52,z1-22},{100,z1-20},{58,z0+30},{64,z0+74},{104,z0+88},{240,z0+20},{170,z1-24},{170,z1-88},{250,z0+92},{252,z1-28}})do pk+=1 palm(x0+q[1],q[2],20+pk*3%9,pk)end
local fo=g(x0+62,0,z1-58)
T.disc(fo*C(0,.9,0),1.8,22,0xE3DDD0,M.Marble)T.disc(fo*C(0,1.7,0),.4,20,0x3FC4DC,M.Glass,{alpha=.25,ghost=true})T.disc(fo*C(0,2.4,0),1.2,8,0xE3DDD0,M.Marble)T.disc(fo*C(0,4,0),3,1.6,0xE3DDD0,M.Marble)
local jet=T.disc(fo*C(0,5.4,0),.5,5,0xE3DDD0,M.Marble)local e=Instance.new("ParticleEmitter")e.Texture="rbxasset://textures/particles/smoke_main.dds"e.Color=ColorSequence.new(Color3.fromRGB(215,240,250))e.Rate=36 e.Lifetime=NumberRange.new(.7,1)e.Speed=NumberRange.new(9,12)e.SpreadAngle=Vector2.new(16,16)e.Acceleration=V(0,-26,0)e.EmissionDirection=Enum.NormalId.Right
e.Size=NumberSequence.new(.5,.9)e.Transparency=NumberSequence.new(.4,1)e.Parent=jet
local fl=T.disc(fo*C(0,1.95,0),.1,16,0x7FE9F5,M.Neon,{alpha=.75,ghost=true,soft=true})T.point(fl,0x8FEFFF,20,1)
do
local t=g(x0+176,0,z0+52)
part(t*C(0,.1,0),104,.12,56,0x2F6F8F,M.SmoothPlastic,{soft=true})part(t*C(0,.17,0),78,.06,36,0x2B5B9C,M.SmoothPlastic,{ghost=true,soft=true})
for _,q in ipairs({{0,18,78,.5},{0,-18,78,.5},{39,0,.5,36},{-39,0,.5,36},{0,13.5,78,.4},{0,-13.5,78,.4},{21,0,.4,27},{-21,0,.4,27},{0,0,42,.4}})do part(t*C(q[1],.22,q[2]),q[3],.05,q[4],0xF7F7F4,M.SmoothPlastic,{ghost=true,soft=true})end
part(t*C(0,1.9,0),.12,3.4,40,0x20262B,M.Fabric,{alpha=.45,soft=true})part(t*C(0,3.6,0),.16,.3,40,0xF7F7F4,M.Fabric,{ghost=true,soft=true})for _,q in ipairs({-1,1})do T.disc(t*C(0,2,q*20),4,.4,DARK,M.Metal)end
for _,q in ipairs({-1,1})do part(t*C(q*52,5.5,0),.12,11,56,0x9AA4A8,M.DiamondPlate,{alpha=.8,soft=true})for i=-1,1 do part(t*C(q*52,6,i*28),.4,12,.4,DARK,M.Metal)end end
for _,q in ipairs({{-1,-1},{1,1}})do local l=t*C(q[1]*30,0,q[2]*27)part(l*C(0,9,0),.5,18,.5,DARK,M.Metal)local b=glow(l*C(0,18,-q[2]*1.4),2.6,.4,1.8,0xF4FBFF)T.point(b,0xEAF6FF,46,1.3)end
local h=g(x0+214,0,z1-56)
T.disc(h*C(0,.16,0),.24,50,0x3A4046,M.Concrete)T.disc(h*C(0,.26,0),.1,44,0xF0B84A,M.SmoothPlastic,{ghost=true,soft=true})T.disc(h*C(0,.3,0),.1,41.6,0x3A4046,M.Concrete,{ghost=true,soft=true})
for _,q in ipairs({{-5.5,0,2.4,16},{5.5,0,2.4,16},{0,0,11,2.4}})do part(h*C(q[1],.38,q[2]),q[3],.06,q[4],0xF7F7F4,M.SmoothPlastic,{ghost=true,soft=true})end
for i=0,7 do glow(h*A(0,i*pi/4,0)*C(0,.5,24),.7,.4,.7,0x6BFF9E)end
local b=h*C(0,3.4,0)*A(0,2.5,0)
T.part(b,7.4,7,13,0x14181D,M.SmoothPlastic,{shape=Enum.PartType.Ball,refl=.12})T.part(b*C(0,.5,-3.2),6.6,5.6,8,0x7FB8C8,M.Glass,{shape=Enum.PartType.Ball,alpha=.35,refl=.15})part(b*C(0,.9,9.4)*A(.05,0,0),1.5,1.6,13,0x14181D,M.SmoothPlastic)part(b*C(0,3.1,15.4)*A(-.4,0,0),.4,5,2.2,0xC9A66A,M.Metal)part(b*C(0,.9,14.4),5.4,.25,1.6,0x14181D,M.Metal)
part(b*C(0,4,.4),1,1.8,1.6,DARK,M.Metal,{ghost=true})for i=0,3 do part(b*C(0,4.9,.4)*A(0,.4+i*pi/2,0)*C(0,0,-9.4),.9,.1,18.4,0x23272C,M.Metal,{ghost=true})end part(b*C(.7,3.2,15.6)*A(.5,0,0),.12,4.8,.4,0x23272C,M.Metal,{ghost=true})
for _,q in ipairs({-1,1})do part(b*C(q*2.9,-3,0),.4,.4,12,0xC9D0D6,M.Metal)for _,z in ipairs({-3,3})do part(b*C(q*2.7,-2,z)*A(0,0,q*.25),.3,2.4,.3,0xC9D0D6,M.Metal,{ghost=true})end end
local k=g(x0+128,0,z1-40)
T.disc(k*C(0,.3,0),.6,18,0xD8D2C6,M.Marble)for i=0,5 do T.disc(k*A(0,i*pi/3,0)*C(0,5,-8),9.4,.8,WHITE,M.SmoothPlastic)end T.disc(k*C(0,9.9,0),.8,19,WHITE,M.SmoothPlastic)for i=0,5 do local r=k*C(0,11.2,0)*A(0,i*pi/3,0)part(r*C(0,.4,-4.6)*A(-.35,0,0),8,.3,10,0x8A6244,M.Wood,{ghost=true})end
T.sofa(k*C(0,.6,5),9,0xE9E3D6,M.Fabric)seat(T,k*C(-1.6,2.3,4.9))seat(T,k*C(1.6,2.3,4.9))T.disc(k*C(0,1.5,0),.3,4,0xA97C50,M.Wood)local kl=glow(k*C(0,9.3,0),1.4,.3,1.4,0xFFE2B4)T.point(kl,0xFFD9A0,24,1.2)
local function bed_(x,z,w,d_,c1,c2)part(g(x,.18,z),w,.3,d_,0x5A4534,M.Ground,{soft=true})local n=math.floor(math.max(w,d_)/2.4)for i=0,n-1 do local o=(i+.5)/n-.5 T.ball(g(x+(w>d_ and o*w or 0),.8,z+(w>d_ and 0 or o*d_)),1.7+(i%3)*.35,i%2==0 and c1 or c2,M.LeafyGrass,{ghost=true,soft=true})end end
bed_(x0+66,gz-16.6,76,2.4,0x8E72C4,0x5F8A4A)bed_(x0+56,gz+16.6,56,2.4,0x8E72C4,0x5F8A4A)bed_(house-3,at(-12,0,0).Position.Z,2.6,at(-18,0,0).Position.Z-at(-9.6,0,0).Position.Z,0xE8DCC0,0x6F9A52)bed_(house+30,at(8,0,0).Position.Z,56,2.6,0xF2F0EA,0x6F9A52)
for i,q in ipairs({{26,z0+22},{150,z1-22},{24,z1-24},{92,z0+92},{112,z1-84}})do
local c=g(x0+q[1],0,q[2],i)T.disc(c*C(0,5,0),10,1.7,0x5E4A38,M.Wood)for j=0,4 do local a=j*1.26 T.ball(c*C(math.sin(a)*4.4,12+j%2*2.4,math.cos(a)*4.4),9.5,j%2==0 and 0x4C7A3C or 0x5D8C48,M.LeafyGrass,{ghost=true})end T.ball(c*C(0,16,0),10,0x66964F,M.LeafyGrass,{ghost=true})
end
for _,q in ipairs({{house-26,porch.Position.Z+9},{house-26,porch.Position.Z-9},{fx0+26,f.door.Position.Z+7},{fx0+52,f.door.Position.Z+7}})do local l=g(q[1],0,q[2])part(l*C(0,2,0),.4,4,.4,DARK,M.Metal,{ghost=true})local b_=glow(l*C(0,4.1,0),.8,.6,.8,0xFFE2B4)T.point(b_,0xFFD9A0,20,1.1)end
end
local dx0=at(0,0,-16.15).Position.X 
local deckZ0,deckZ1=at(6.8,0,0).Position.Z,at(-20.39,0,0).Position.Z
slab(-.71,-18.7,6.8,-6.38,-.02,.6,0xB98F63,M.WoodPlanks)
part(g((dx0+yard-6)/2,.22,(deckZ0+deckZ1)/2),yard-6-dx0,.76,deckZ1-deckZ0+8,0xB98F63,M.WoodPlanks)
local pcx,pcz=dx0+44,(deckZ0+deckZ1)/2-6
local pw,pl=26,64
for _,q in ipairs({-1,1})do part(g(pcx+q*(pw/2+.7),.95,pcz),1.4,.9,pl+2.8,q>0 and 0xBFE3EA or 0xF1EEE7,q>0 and M.Glass or M.Marble,{alpha=q>0 and .45 or 0})part(g(pcx,.95,pcz+q*(pl/2+.7)),pw+2.8,.9,1.4,0xF1EEE7,M.Marble)end
local water=part(g(pcx,.9,pcz),pw,.7,pl,0x2FC6DE,M.Glass,{alpha=.18,ghost=true,soft=true})T.face(water,Enum.NormalId.Top,0x58E4F5,24,2)glow(g(pcx,.62,pcz),pw,.06,pl,0x1FA5C0,{alpha=.4})
for i=0,3 do part(g(pcx-pw/2+1.4,1.05,pcz-pl/2+6+i*2.2),2.6,.12,.5,0xF1EEE7,M.Marble,{ghost=true,soft=true})end
local function lounger(c,color)
part(c*C(0,1,0),2.8,.5,6.2,0xF7F4EC,M.Fabric)part(c*C(0,2,2.7)*A(-.75,0,0),2.8,.45,3,0xF7F4EC,M.Fabric)part(c*C(0,.45,.3),2.9,.5,7,0x7A5638,M.Wood)part(c*C(0,1.35,1.4),2.8,.2,1.4,color,M.Fabric,{ghost=true,soft=true})
seat(T,c*C(0,1.5,.4))
end
local function umbrella(c,color,r)
T.disc(c*C(0,5,0),10,.3,0xE9E3D6,M.Wood,{ghost=true})for i=0,7 do local w=c*C(0,9.2,0)*A(0,i*pi/4,0)part(w*C(0,.35,-r/2)*A(-.24,0,0),r*.8,.16,r+.2,i%2==0 and color or 0xF7F4EC,M.Fabric,{ghost=true})end
end
for i=0,3 do lounger(g(dx0+22,.6,pcz-24+i*15,-pi/2),i%2==0 and 0x4FA7B5 or 0xE39A5C)end
umbrella(g(dx0+20,.6,pcz-16),0x2C6E7C,6)umbrella(g(dx0+20,.6,pcz+14),0x2C6E7C,6)
local sh=at(3.1,0,-11)
T.sofa(at(1.1,0,-9.4,E),9,0xE9E3D6,M.Fabric)T.sofa(at(3.4,0,-7.4,SO),12,0xE9E3D6,M.Fabric)T.disc(at(3.3,.9,-9.6),.3,5,0xA97C50,M.Wood)T.disc(at(3.3,.45,-9.6),.9,1.4,DARK,M.Metal)
for _,z in ipairs({-8.9,-9.9})do seat(T,at(1.35,1.75,z,E))end
part(at(3.4,2.9,-14.6),16,.4,5,0x9A6E46,M.WoodPlanks)for _,q in ipairs({-1,1})do part(at(3.4+q*1.6,1.4,-14.6),.5,2.8,4,DARK,M.Metal)for i=0,3 do local c=at(1.9+i*1,0,-14.6+q*1.05,q>0 and SO or N)part(c*C(0,1.7,0),2.6,.4,2.4,0xE9E3D6,M.Fabric)part(c*C(0,3,1.1),2.6,2.4,.35,0x7A5638,M.Wood)seat(T,c*C(0,2,0))end end
part(at(-.35,2.1,-8.6),2.6,4.2,12,0x2B2F34,M.Slate)part(at(-.35,4.3,-8.6),3.2,.3,12.6,0xE3DDD0,M.Marble)part(at(-.35,5,-7.8),2.4,1.4,4,0x17181A,M.Metal)
for i=0,4 do local s=T.ball(at(.2+i*1.5,UP-2.6,-11),1.1,0xFFE9C8,M.Neon,{ghost=true,soft=true})part(s.CFrame*C(0,.9,0),.06,1.4,.06,DARK,M.Metal,{ghost=true,soft=true})if i%2==0 then T.point(s,0xFFD9A0,26,1.3)end end
local fb=g(dx0+58,.6,deckZ1-14)
T.disc(fb*C(0,.7,0),1.4,6,0x2A2C30,M.Slate)T.disc(fb*C(0,1.42,0),.12,4.4,0xFF8A2A,M.Neon,{ghost=true,soft=true})
local fire=part(fb*C(0,1.7,0),2.4,.4,2.4,0xFFFFFF,nil,{alpha=1,ghost=true,soft=true})
local fe=Instance.new("ParticleEmitter")fe.Texture="rbxasset://textures/particles/fire_main.dds"fe.LightEmission=1 fe.Rate=26 fe.Lifetime=NumberRange.new(.5,.9)fe.Speed=NumberRange.new(2,4)fe.Size=NumberSequence.new({NumberSequenceKeypoint.new(0,1.6),NumberSequenceKeypoint.new(1,.2)})
fe.Color=ColorSequence.new(Color3.fromRGB(255,195,106),Color3.fromRGB(255,90,30))fe.Transparency=NumberSequence.new(.35,1)fe.Parent=fire T.point(fire,0xFF9A4A,26,1.8)
for i=0,2 do local q=fb*A(0,i*pi/2,0)*C(0,0,8)T.sofa(q,8,0xE9E3D6,M.Fabric)seat(T,q*C(0,1.75,-.2))end
local len=x1-yard+6
local drop=9.4
local ang=math.atan(drop/len)
local sand=part(g((yard-6+x1)/2,-drop/2-2.2,zc)*A(0,0,-ang),len/math.cos(ang),5,zw-2,SAND,M.Sand)sand.Name="Beach"
local function onSand(x)return -(x-(yard-6))/len*drop+.35 end
for i=0,5 do local z=zc-22+i*2 part(g(yard-6+i*.9,.2-i*.35,deckZ0+10),2.2,.35,10,0xB98F63,M.WoodPlanks)end
for i=1,9 do local x=yard+8+(i*37)%70 T.part(g(x,onSand(x)-.7,z0+18+(i*83)%(zw-36),i),16+i%4*5,2.2,11+i%3*4,SAND,M.Sand,{shape=Enum.PartType.Ball,soft=true,ghost=true})end
local shore=yard-6+len*(6/drop) 
glow(g(shore-1,-5.7,zc),1.4,.1,zw-3,0xF6FCFF,{alpha=.35})glow(g(shore+5,-5.85,zc),.8,.08,zw-3,0xF6FCFF,{alpha=.55})
part(g((shore+x1)/2+20,-5.95,zc),x1-shore+44,.1,zw,0x49C9D6,M.Glass,{alpha=.45,ghost=true,soft=true})
for i=0,3 do local x=yard+34 local c=g(x,onSand(x)-.2,zc-40+i*24,-pi/2)lounger(c,({0xE8705A,0x4FA7B5,0xF0B84A,0x7C6BD0})[i+1])if i%2==0 then umbrella(g(x-1,onSand(x)-.2,zc-28+i*24),i==0 and 0xE8705A or 0xF0B84A,6.4)end end
local vb=g(yard+30,0,z1-52)
for _,q in ipairs({-1,1})do T.disc(vb*C(q*17,2.4,0),11,.5,0xF7F4EC,M.Metal)end part(vb*C(0,5.6,0),34,3,.1,0xF7F4EC,M.Fabric,{alpha=.45,soft=true})T.ball(vb*C(6,-1,7),1.6,0xF0B84A,M.SmoothPlastic,{ghost=true})
for i=0,3 do T.part(g(yard-9,4.1,z1-86-i*3.4)*A(0,pi/2,.08),2.3,8.4,.35,({0xE8705A,0x3FA9BC,0xF0B84A,0xF7F4EC})[i+1],M.SmoothPlastic,{shape=Enum.PartType.Ball})end part(g(yard-9.6,2.6,z1-91),.4,.5,14,0x7A5638,M.Wood)
for i=0,5 do local x=yard+12 local z=zc-70+i*28 local c=g(x,onSand(x),z)T.disc(c*C(0,2.6,0),6,.3,0x6B4A2A,M.Wood,{ghost=true})local b=T.ball(c*C(0,5.9,0),.8,0xFFA040,M.Neon,{ghost=true,soft=true})if i%2==0 then T.point(b,0xFF9A4A,22,1.3)end end
local jz=z0+40
part(g((yard+x1)/2-6,-.2,jz),x1-yard+4,.6,9,0x9A7552,M.WoodPlanks)for i=0,4 do for _,q in ipairs({-1,1})do T.disc(g(yard+12+i*24,-2.6,jz+q*4),8,1,0x5B4030,M.Wood)end end
do
local b=g(x1-34,-4.7,jz+13,-pi/2)
part(b*C(0,.6,2),7.6,2.6,15,0xF7F6F2,M.SmoothPlastic,{refl=.1})part(b*C(0,.6,-9),7.6,2.6,7,0xF7F6F2,M.SmoothPlastic,{class="WedgePart",refl=.1})part(b*C(0,1.95,2.6),6.2,.3,12,0xA97C50,M.WoodPlanks,{ghost=true})part(b*C(0,-.4,1),7.7,.7,17,0x173B4A,M.SmoothPlastic,{ghost=true})
part(b*C(0,3.3,-3.6)*A(.5,0,0),6.6,2.4,.16,0x9FD4E0,M.Glass,{alpha=.45})for _,x in ipairs({-1.6,1.6})do part(b*C(x,2.6,1),2.2,.8,2.2,0xE9E3D6,M.Leather)part(b*C(x,3.7,2),2.2,2,.5,0xE9E3D6,M.Leather)end part(b*C(0,2.6,7),6,1.6,2.4,0xE9E3D6,M.Leather)part(b*C(0,1.6,10.4),1.8,3.6,1.8,0x23272C,M.Metal)
end
local function rail(xa,ya,xb,yb)local ax=xa~=xb local c=at((xa+xb)/2,u,(ya+yb)/2,ax and 0 or pi/2)local w=(ax and math.abs(xb-xa)or math.abs(yb-ya))*S part(c*C(0,1.9,0),w,3.6,.16,0xBFE3EA,M.Glass,{alpha=.7,soft=true})part(c*C(0,3.8,0),w,.2,.35,DARK,M.Metal,{ghost=true})glow(c*C(0,.1,0),w,.12,.2,0xFFE2B4)end
rail(-20.3,-16.05,-12.9,-16.05)rail(-20.3,-16.05,-20.3,-2.8)rail(-20.3,-2.8,-12.9,-2.8)
T.disc(at(-18.4,u+1.2,-13.9),2.4,10,0x7A5638,M.Wood)T.disc(at(-18.4,u+2.45,-13.9),.12,8.6,0x4FE0E8,M.Neon,{alpha=.35,ghost=true,soft=true})T.disc(at(-18.4,u+2.4,-13.9),.3,8.8,0x2FC6DE,M.Glass,{alpha=.3,ghost=true})
T.sofa(at(-17.6,u,-6,SO),11,0xE9E3D6,M.Fabric)T.sofa(at(-19.4,u,-8,E),8,0xE9E3D6,M.Fabric)T.disc(at(-17.4,u+.8,-7.8),.3,4.4,0xA97C50,M.Wood)seat(T,at(-17.6,u+1.75,-6.1,SO))seat(T,at(-19.3,u+1.75,-8,E))
for _,x in ipairs({-20,-14.6})do for _,y in ipairs({-9.6,-4})do part(at(x,u+5.4,y),.5,10.8,.5,WHITE,M.Metal,{ghost=true})end end for i=0,8 do part(at(-17.3,u+10.9,-9.6+i*.7),5.9*S,.6,.3,0x9A6E46,M.Wood,{ghost=true})end
T.bush(at(-13.6,u,-14.9),1.1,0x2B2F34)T.bush(at(-13.6,u,-3.8),1.1,0x2B2F34)
local function furnish()
local function rug(x,y,w,d,h,color)part(at(x,h+.1,y),w,.1,d,color,M.Carpet,{ghost=true,soft=true})end
local function art(x,h,y,r,k)put(T,k or "art2",at(x,h,y,r),k=="art1"and 1.5 or 1.1,{free=true})end
local function basin(x,h,y,r,w)local c=at(x,h,y,r)part(c*C(0,1.5,0),w,2.4,2.2,OAK,M.Wood)part(c*C(0,2.9,0),w+.2,.4,2.4,0xF4F2ED,M.Marble)T.disc(c*C(0,3.4,-.1),.7,1.9,0xFFFFFF,M.SmoothPlastic,{refl=.1})part(c*C(0,3.8,.9),.2,1.2,.2,DARK,M.Metal,{ghost=true})local m=part(c*C(0,6.6,1.1),w,4.4,.12,0xDCE8EE,M.Glass,{refl=.6,ghost=true})glow(m.CFrame*C(0,2.3,0),w,.12,.14,0xFFF1DC)end
local function wc(x,h,y,r)local c=at(x,h,y,r)part(c*C(0,1,-.4),1.5,1.4,2.2,0xFFFFFF,M.SmoothPlastic)T.disc(c*C(0,1.75,-.5),.2,1.9,0xFFFFFF,M.SmoothPlastic)part(c*C(0,2.5,.9),1.9,3.6,.7,0xFFFFFF,M.SmoothPlastic)end
local function shower(x,h,y,r,w,dp)local c=at(x,h,y,r)part(c*C(0,.12,0),w,.24,dp,0xD8D2C6,M.Slate)part(c*C(w/2,4.6,0),.14,9,dp,0xBFE3EA,M.Glass,{alpha=.7,soft=true})part(c*C(0,8.8,dp/2-1.6),1.8,.14,1.8,DARK,M.Metal,{ghost=true})part(c*C(0,6,dp/2-.2),.16,5.6,.16,DARK,M.Metal,{ghost=true})end
local function tub(x,h,y,r)local c=at(x,h,y,r)part(c*C(0,1.2,0),8,2.4,4,0xFFFFFF,M.SmoothPlastic,{refl=.06})part(c*C(0,2.38,0),7.2,.1,3.2,0x6FD6E6,M.Glass,{alpha=.2,ghost=true})part(c*C(3.4,3.4,0),.2,2,.2,DARK,M.Metal,{ghost=true})end
local function shelf(x,h,y,r,w)local c=at(x,h,y,r)part(c*C(0,4.6,.5),w,9.2,.2,0x3B2C20,M.Wood)for k=0,4 do part(c*C(0,.3+k*2.2,0),w,.2,1.2,0x6B4A32,M.Wood)if k<4 then glow(c*C(0,2.3+k*2.2,.35),w-.4,.08,.08,0xFFD9A0)for i=0,math.floor(w/1.5)-1 do part(c*C(-w/2+1+i*1.5,1.25+k*2.2,0),.9+(i*7+k)%3*.2,1.5+(i+k)%2*.3,.9,({0xE9E3D6,0x2C6E7C,0xC9A66A,0x7A3A2C,0x1E2125})[(i*3+k)%5+1],M.SmoothPlastic,{ghost=true,soft=true})end end end end
local function bed(x,h,y,r,k)put(T,"bed",at(x,h,y,r),k or 1.05)for _,q in ipairs({-1,1})do local c=at(x,h,y,r)*C(q*5.6,0,3.8)put(T,"night",c,.95)local l=glow(c*C(0,2.6,0),.3,.3,.3,0xFFD9A8)T.point(l,0xFFCF98,11,.8)end end
local GF=.06
local function cove(x0_,y0_,x1_,y1_,top)
local cx,cy,w,d_=(x0_+x1_)/2,(y0_+y1_)/2,(x1_-x0_)*S,(y1_-y0_)*S
for _,q in ipairs({-1,1})do
part(at(cx,top-.35,cy+q*(d_/2-1.1)/S),w,.7,2.2,WHITE,M.Plaster,{ghost=true,soft=true})part(at(cx+q*(w/2-1.1)/S,top-.35,cy),2.2,.7,d_-4.4,WHITE,M.Plaster,{ghost=true,soft=true})
glow(at(cx,top-.14,cy+q*(d_/2-2.4)/S),w-4.4,.16,.3,0xFFE2B4)glow(at(cx+q*(w/2-2.4)/S,top-.14,cy),.3,.16,d_-4.4,0xFFE2B4)
end
end
local function slats(x,h,y,r,w,hh,color)local c=at(x,h,y,r)part(c*C(0,hh/2,.12),w,hh,.12,0x2B2420,M.Wood,{ghost=true,soft=true})for i=0,math.floor(w/.9)do part(c*C(-w/2+i*.9,hh/2,-.05),.45,hh,.3,color or 0xA97C50,M.Wood,{ghost=true,soft=true})end glow(c*C(0,hh+.1,.1),w,.14,.2,0xFFE2B4)glow(c*C(0,.12,0),w,.14,.2,0xFFE2B4)end
local function curtain(x,h,y,r,color)local c=at(x,h,y,r)for i=0,4 do T.disc(c*C(i*.55,5.6,(i%2)*.26),11.2,.62,color,M.Fabric,{ghost=true})end end
local function halo(x,h,y,r)local c=at(x,h,y)for i=0,11 do local a=i*pi/6 glow(c*C(math.sin(a)*r,0,math.cos(a)*r)*A(0,a,0),r*.54,.2,.24,0xFFF0D8)end for i=0,2 do part(c*A(0,i*2.09,0)*C(0,1.4,-r),.05,2.8,.05,DARK,M.Metal,{ghost=true,soft=true})end local k=part(c,.4,.2,.4,0xFFF0D8,M.Neon,{ghost=true,soft=true})T.point(k,0xFFDDB0,30,1.1)end
cove(-20.05,-15.8,-12.75,-10,12)cove(-12.5,-15.8,-8.6,-10.9,12)cove(-8.3,-15.8,-1.05,-10,12)cove(-20.05,-7.45,-13.15,-3.05,12)cove(-12.85,-7.45,-8.6,-3.05,12)
cove(-8.3,-18.35,-1,-10,UP+12)cove(-.7,-9.7,6.45,-5.35,UP+12)cove(-.7,-18.35,6.45,-15.15,UP+12)cove(-12.55,-18.35,-8.6,-13.2,UP+12)cove(-12.55,-9.7,-8.6,-5.35,UP+12)
slats(-12.76,GF,-13.3,W,20,10.8,0x7A5638)slats(-1.02,UP,-13.9,W,14,11,0xA97C50)slats(-8.6,0,-13.6,W,11,10.8,0xA97C50)slats(-13.13,0,-5.2,W,16,10.8,0x2F4A50)
halo(-4.7,UP+8.6,-14.4,4.4)halo(-16.6,8.7,-13,3.6)
for _,q in ipairs({{-19.95,-15.7,SO,0},{-13.1,-15.7,SO,0},{-8.1,-15.7,SO,0},{-1.9,-15.7,SO,0}})do curtain(q[1]+(q[1]<-19 and .3 or 0),q[4],q[2],0,0xE6DFD1)end
for _,q in ipairs({{-8.1,-18.2},{-1.55,-18.2},{-.6,-18.2},{2.7,-18.2},{-12.45,-18.2},{-9.15,-18.2}})do curtain(q[1],UP,q[2],0,0xD8D2C6)end
for _,q in ipairs({{-.55,-5.55},{3.4,-5.55}})do curtain(q[1],UP,q[2],0,0xBFD3D6)end
rug(-16.4,-13.2,17,17,GF,0xE6DFD1)
put(T,"tv",at(-13.05,1.2,-13.2,W),1.05,{top=6})part(at(-12.95,.6,-13.2),2.2,1.2,15,0x2A2320,M.Wood)
put(T,"sofaL",at(-17.2,GF,-13,E),1.2,{free=true})part(at(-17.9,1.2,-13),4,2.4,12,0xFFFFFF,nil,{alpha=1,soft=true})for _,y in ipairs({-12.4,-13.4})do seat(T,at(-17.7,1.8,y,E))end
put(T,"coffee",at(-15.2,GF,-13.1,W),1.1)put(T,"lounge",at(-14.6,GF,-11.1,pi*.75),1.1)put(T,"lounge",at(-16,GF,-10.9,pi),1.1)
do local c=at(-18.7,0,-10.12,SO)part(c*C(0,6,0),11.4,12,1,0x2B2F34,M.Slate)part(c*C(0,2.6,-.45),8.6,2.4,.3,0x0E0F11,M.Metal,{ghost=true})local fr=glow(c*C(0,1.7,-.7),7.6,.3,.2,0xFF8A2A)T.point(fr,0xFF9A4A,20,1.5)local q=fe:Clone()q.Rate=18 q.Size=NumberSequence.new(.9,.1)q.Parent=fr end
put(T,"tree1",at(-13.1,GF,-15.3),1.05)put(T,"tree2",at(-19.6,GF,-15.3),1.1)
put(T,"dining",at(-14.8,0,-9.05,W),1.05)put(T,"pendant",at(-14.8,8.6,-9.05,W),1,{free=true})
rug(-10.55,-13.2,8,13,0,0x2C6E7C)put(T,"board",at(-8.75,0,-12.2,W),1.05)put(T,"sphere",at(-12.1,0,-14.9),.8)put(T,"tree2",at(-8.95,0,-15.4),.95)art(-12.45,5,-12.6,E,"art1")T.chandelier(at(-10.5,H-4.4,-13.2),2.6,2)
do
local c=at(-3,0,-11.55,SO)
put(T,"kitchen",c,1.02,{free=true})for _,q in ipairs({{0,1.7,4.7,14,3.4,2.8},{5,4.3,4.7,4,8.6,2.8},{-3.8,1.5,-4.7,6.6,3,2.4}})do part(c*C(q[1],q[2],q[3]),q[4],q[5],q[6],0xFFFFFF,nil,{alpha=1,soft=true})end
for i=-1,1 do put(T,"stool",c*C(-3.8+i*2.3,0,-7.3)*A(0,pi,0),1,{free=true})end
local s=glow(c*C(0,5.4,5.6),12,.12,.2,0xFFF1DC)T.face(s,Enum.NormalId.Bottom,0xFFE9C8,8,1.2)
end
put(T,"dining",at(-6.4,0,-13.4),1.05)put(T,"pendant",at(-6.4,8.6,-13.4),1,{free=true})put(T,"tree1",at(-8.0,0,-15.5),1)
basin(-18.9,0,-8.05,SO,5)wc(-19.75,0,-9.25,E)shower(-18.3,0,-9.27,SO,4.4,3.6)
do
local c=at(-16.4,0,-5.3)
part(c*C(0,2.9,0),12,.8,6.4,0x3B2516,M.Wood)part(c*C(0,3.36,0),11,.12,5.4,0x1E7A5A,M.Fabric,{ghost=true})for _,x in ipairs({-5,5})do for _,z in ipairs({-2.4,2.4})do part(c*C(x,1.2,z),.9,2.5,.9,0x3B2516,M.Wood)end end
for i=0,9 do T.ball(c*C(2+(i%4)*.55,3.65,-1+(i*.61)%2),.46,({0xF0B84A,0x2C5FC0,0xC0392B,0x6B3FA0,0xE67E22,0x1E8449,0x7B241C,0x17181A})[i%8+1],M.SmoothPlastic,{ghost=true,soft=true})end T.ball(c*C(-3.4,3.65,.4),.46,0xFFFFFF,M.SmoothPlastic,{ghost=true,soft=true})
local lp=part(c*C(0,8.4,0),9,.5,2.2,0x1E7A5A,M.Metal,{ghost=true})T.face(lp,Enum.NormalId.Bottom,0xFFE9C8,12,2.2)
local n=part(at(-13.2,8,-5.2,W),12,3,.15,0x14171B,M.Metal,{ghost=true})T.sign(n,Enum.NormalId.Front,"BEACH CLUB",0xFF6FB0,Enum.Font.PermanentMarker,2.6)T.face(n,Enum.NormalId.Front,0xFF6FB0,14,1.2)
part(at(-13.9,2,-4.2),3,4,8,0x2B2F34,M.Slate)part(at(-13.9,4.15,-4.2),3.6,.3,8.6,0xA97C50,M.WoodPlanks)for i=0,2 do put(T,"stool",at(-14.9,0,-3.7-i*.62,E),1.1,{free=true})end
put(T,"sofaC",at(-19.4,0,-6.9+1.2,E),1.1)
end
bed(-10.2,GF,-5.2,W)rug(-10.8,-5.2,12,14,GF,0xD9CDB8)art(-12.85,5,-5.2,E)put(T,"tree2",at(-12.4,GF,-7),.9)
put(T,"board",at(-8.1,0,-4.4,E),.8)art(-1.05,5,-6.6,W)rug(-3,-6.8,14,4,0,0x2C6E7C)
for i=0,4 do T.part(at(-4.5+i*.72,4.8,.35)*A(.06,0,0),2.2,8.6,.34,({0xE8705A,0x3FA9BC,0xF0B84A,0xF7F4EC,0x7C6BD0})[i+1],M.SmoothPlastic,{shape=Enum.PartType.Ball})end
T.disc(at(-1.6,3.2,-2.1),6.4,3,0xE3E6E8,M.Metal)part(at(-3.9,2,-2.3),6,4,2.4,0xF4F2ED,M.SmoothPlastic)
local u0=UP
art(-1.15,u0+6.4,-16.9,W,"art2")
rug(-4.7,-14.6,22,17,u0,0xE6DFD1)put(T,"sofaD",at(-4.4,u0,-13.1,SO),.78,{free=true})part(at(-4.6,u0+1.4,-12.2),17,2.8,4,0xFFFFFF,nil,{alpha=1,soft=true})for _,x in ipairs({-5.4,-4.4,-3.4})do seat(T,at(x,u0+1.9,-12.6,SO))end
put(T,"coffee",at(-4.6,u0,-15.4),1.2)put(T,"piano",at(-7.1,u0,-16.9,pi*1.25),1.1)seat(T,at(-6.3,u0+1.4,-16.2,pi*1.25))put(T,"tree1",at(-1.4,u0,-17.8),1.1)
shelf(-3.05,u0,-10.1,SO,15)put(T,"sculpt",at(-7.8,u0,-5.9),.75)put(T,"lounge",at(-5.6,u0,-6.1,N),1.1)put(T,"lounge",at(-4,u0,-6.1,N),1.1)
rug(1.6,-7.9,15,15,u0,0xD9CDB8)bed(.85,u0,-8.3,E,1.05)part(at(-.66,u0+5.2,-8.3),.4,9,11,0x9A6E46,M.Wood)art(-.55,u0+6,-8.3,E,"art1")
put(T,"lounge",at(5.4,u0,-6.3,pi*1.8),1.15)put(T,"lounge",at(4.2,u0,-6,N),1.15)put(T,"tv",at(6.2,u0+1.2,-8.7,W),.8,{top=5})put(T,"tree2",at(6.1,u0,-5.7),1.1)
for _,y in ipairs({-12.6,-10.25})do local c=at(1.2,u0,y,y<-11.5 and N or SO)if y<-11.5 then part(c*C(0,9,0),15,.3,2.2,0x6B4A32,M.Wood)part(c*C(0,.4,0),15,.8,2.2,0x6B4A32,M.Wood)glow(c*C(0,8.75,.6),14,.1,.1,0xFFE2B4)for i=0,16 do part(c*C(-7+i*.86,6-(i%3)*.4,0),.5,4.4+(i%3)*.8,1.7,({0x1E2125,0xF4F2ED,0x2C6E7C,0xC9A66A,0x7A3A2C,0x8D99A6})[i%6+1],M.Fabric,{ghost=true,soft=true})end end end
part(at(1.2,u0+1.7,-11.3),7,3.4,3,0xF4F2ED,M.Marble)
tub(5.95,u0,-11.1,W)basin(4.5,u0,-12.6,N,7)wc(3.88,u0,-11.2,E)shower(5.95,u0,-12.43,N,3.8,3.4)
basin(4.7,u0,-13.42,SO,5)wc(6.15,u0,-14.2,W)shower(2.65,u0,-13.6,SO,4,3.6)
basin(-11.4,u0,-10.27,SO,5)wc(-12.25,u0,-11.6,E)shower(-10.9,u0,-12.45,SO,4,3.4)
rug(3.6,-16.8,14,12,u0,0xBFD3D6)bed(4.95,u0,-16.45,SO,1)shelf(1.4,u0,-13.35,SO,8)put(T,"lounge",at(.2,u0,-17.6,pi*.75),1.1)art(4.95,u0+5.8,-15.12,SO)
rug(-10.6,-15.4,14,15,u0,0xD8C7B2)bed(-10.65,u0,-14.5,SO,1)put(T,"lounge",at(-11.9,u0,-17.6,N),1.05)art(-10.65,u0+5.8,-13.16,SO)
do local c=at(-10.6,u0,-7.6,N)part(c*C(0,2.9,0),10,.3,4.4,0x6B4A32,M.WoodPlanks)for _,x in ipairs({-4.4,4.4})do part(c*C(x,1.4,0),.4,2.8,4,DARK,M.Metal)end part(c*C(0,4.4,.4),4.4,2.6,.2,DARK,M.Metal)glow(c*C(0,4.4,.52),4.1,2.3,.04,0x7FD9E6)local q=c*C(0,0,3.6)part(q*C(0,1.9,0),2.8,.5,2.8,0x7A5638,M.Leather)part(q*C(0,3.6,1.3),2.8,3.4,.5,0x7A5638,M.Leather)T.disc(q*C(0,.9,0),1.8,.4,DARK,M.Metal)seat(T,q*C(0,2.2,0))end
shelf(-10.6,u0,-5.45,SO,13)rug(-10.6,-7.4,13,12,u0,0x2C6E7C)
for i=0,3 do part(at(-9.85+i*.36,u0+5,-12.75),1.2,5,1,({0xF4F2ED,0x8D99A6,0xE8D3A2,0x2C6E7C})[i+1],M.Fabric,{ghost=true,soft=true})end
end
return{model=model,door=wd,down=down,leave=leave,gate=gate,block=block,house=true,furnish=furnish,
inside=at(-10.6,3.6,-9.4,W),byLift=at(-3.7,3.6,-4.4,W),porch=C(fx+16,3.6,wz)*A(0,-pi/2,0)}
end
return Villa

end)() end
MODS.Estate=function(game,script,require) return (function()

local Estate={}
local V,C,A=Vector3.new,CFrame.new,CFrame.Angles
local pi=math.pi
local M=Enum.Material
local Villa=require(script.Parent:WaitForChild("Villa"))
Estate.Villa=Villa
local function hex(h)return typeof(h)=="Color3"and h or Color3.fromRGB(math.floor(h/65536)%256,math.floor(h/256)%256,h%256)end
Estate.hex=hex
Estate.tier={studio=1,loft=2,penthouse=3,hudson=4,park432=4,chrysler=5,empire=5,parktower=6,beach=7}
Estate.STOW={x=-13800,y=0,z=14000,yaw=0} 
local W,D=156,76 
Estate.size={W=W,D=D}
function Estate.gate(f)return f.gate or f.door*C(-27,0,0)end
function Estate.room(f)local p=f.mid.Position return C(p.X,-48,p.Z)*f.mid.Rotation end
function Estate.curb(R,gate)
local g=(gate*C(0,0,-12)).Position
local e,_,t=R.near(g.X,g.Z)
local cx,cz=e and e.a.x+e.dx*t or 0,e and e.a.z+e.dz*t or 0
if not e or math.abs(cx-g.X)+math.abs(cz-g.Z)>45 then 
local look=gate.LookVector
local p=gate.Position+look*14
return V(p.X,0,p.Z),math.atan2(look.X,-look.Z)
end
local side=(g.X-cx)*-e.dz+(g.Z-cz)*e.dx
local dir=side>=0 and 1 or -1
local o=((e.curb or e.w)-5.4)*dir
return V(cx-e.dz*o,0,cz+e.dx*o),math.atan2(e.dx*dir,-e.dz*dir)
end
function Estate.bay(k)
local col=math.floor((k-1)/2)
local far=k%2==0
return C(-41+col*14.4,0,far and -25 or 25)*A(0,far and pi or 0,0)
end
Estate.HALL={W=142,D=92,H=20}
function Estate.frame(R,d)
local g=R.greens[d.lot]
return C(R.origin+(g[1]+g[3])/2,.16,(g[2]+g[4])/2)*A(0,pi/2,0)*C(0,0,18) 
end
function Estate.dealerCurb(R,d)return Estate.curb(R,Estate.frame(R,d)*C(0,0,-112))end
Estate.stands={{-19,-20},{19,-20},{-52,-20},{52,-20},{-19,17},{19,17},{-52,17},{52,17}}
function Estate.stock(Motors,class)
local list={}
for i,s in ipairs(Motors)do if not s.hidden and s.class==class and(s.price or 0)>0 then list[#list+1]=i end end
table.sort(list,function(a,b)return Motors[a].price<Motors[b].price end)
return list
end
function Estate.money(n)return n and n>0 and "$"..tostring(math.floor(n)):reverse():gsub("(%d%d%d)","%1,"):reverse():gsub("^,","")or "БЕСПЛАТНО"end
local money=Estate.money
local up=A(0,0,pi/2)
local function tools(model)
local T={model=model}
function T.part(cf,x,y,z,color,mat,o)
local p=Instance.new(o and o.class or "Part")
p.Anchored=true p.CanTouch=false p.TopSurface=Enum.SurfaceType.Smooth p.BottomSurface=Enum.SurfaceType.Smooth
p.Size=V(x,y,z)p.CFrame=cf p.Color=hex(color)p.Material=mat or M.SmoothPlastic
if o then
if o.shape then p.Shape=o.shape end
if o.alpha then p.Transparency=o.alpha end
if o.ghost then p.CanCollide=false p.CanQuery=false end
if o.refl then p.Reflectance=o.refl end
if o.soft then p.CastShadow=false end
if o.name then p.Name=o.name end
end
p.Parent=o and o.parent or model
return p
end
local function with(o,k,v)local n=o and table.clone(o)or{}n[k]=v return n end
function T.disc(cf,h,d,color,mat,o)return T.part(cf*up,h,d,d,color,mat,with(o,"shape",Enum.PartType.Cylinder))end
function T.ball(cf,d,color,mat,o)return T.part(cf,d,d,d,color,mat,with(o,"shape",Enum.PartType.Ball))end
function T.glow(cf,x,y,z,color,o)local n=o and table.clone(o)or{}n.ghost=true n.soft=true return T.part(cf,x,y,z,color,M.Neon,n)end
function T.point(p,color,range,bright)local l=Instance.new("PointLight")l.Color=hex(color)l.Range=range l.Brightness=bright l.Shadows=false l.Parent=p return l end
function T.face(p,face,color,range,bright,angle)local l=Instance.new("SurfaceLight")l.Face=face l.Color=hex(color)l.Range=range l.Brightness=bright l.Angle=angle or 120 l.Shadows=false l.Parent=p return l end
function T.sign(p,face,text,color,font,bright)
local g=Instance.new("SurfaceGui")g.Face=face g.LightInfluence=0 g.Brightness=bright or 1.7
g.SizingMode=Enum.SurfaceGuiSizingMode.PixelsPerStud g.PixelsPerStud=36
local t=Instance.new("TextLabel")t.Size=UDim2.fromScale(1,1)t.BackgroundTransparency=1 t.TextScaled=true
t.Font=font or Enum.Font.GothamBlack t.Text=text t.TextColor3=hex(color)t.Parent=g
g.Parent=p
return t
end
function T.prompt(p,action,object,o)
local pr=Instance.new("ProximityPrompt")pr.ActionText=action pr.ObjectText=object or ""pr.HoldDuration=o and o.hold or .25
pr.MaxActivationDistance=o and o.dist or 9 pr.RequiresLineOfSight=false
if o and o.key then pr.KeyboardKeyCode=o.key end
if o and o.offset then pr.UIOffset=o.offset end
pr.Parent=p
return pr
end
function T.board(p,text,color,o) 
local bb=Instance.new("BillboardGui")bb.Size=UDim2.fromOffset(o and o.w or 220,o and o.h or 46)bb.StudsOffset=V(0,o and o.y or 6,0)
bb.MaxDistance=o and o.far or 240 bb.AlwaysOnTop=true bb.LightInfluence=0
local t=Instance.new("TextLabel")t.Size=UDim2.fromScale(1,1)t.BackgroundColor3=hex(0x0E1614)t.BackgroundTransparency=.2
t.TextColor3=hex(color)t.Font=Enum.Font.GothamBlack t.TextScaled=true t.Text=text t.Parent=bb
local c=Instance.new("UICorner")c.CornerRadius=UDim.new(0,12)c.Parent=t
local pad=Instance.new("UIPadding")pad.PaddingLeft=UDim.new(0,10)pad.PaddingRight=UDim.new(0,10)pad.PaddingTop=UDim.new(0,8)pad.PaddingBottom=UDim.new(0,8)pad.Parent=t
bb.Parent=p
return t
end
local GOLD=0xD6A84A
function T.chandelier(cf,r,rows,metal)
metal=metal or GOLD
T.part(cf*C(0,1.6,0),.12,3.2,.12,metal,M.Metal,{ghost=true})
T.disc(cf*C(0,3.1,0),.25,1.6,metal,M.Metal,{ghost=true})
T.ball(cf,.9,metal,M.Metal,{ghost=true})
for k=1,rows or 2 do
local rr,y=r*(1-(k-1)*.36),(k-1)*1.1-.5
local n=k==1 and 12 or 8
for i=1,n do
local a=i/n*2*pi
local q=cf*A(0,a,0)
T.part(q*C(0,y,-rr/2)*A(.12,0,0),.08,.08,rr,metal,M.Metal,{ghost=true,soft=true})
T.part(q*C(0,y+.35,-rr),.16,.5,.16,0xFFF6E4,M.SmoothPlastic,{ghost=true,soft=true})
T.ball(q*C(0,y+.75,-rr),.36,0xFFE2B0,M.Neon,{ghost=true,soft=true})
T.ball(q*C(0,y-.45,-rr),.3,0xE8F4FF,M.Glass,{ghost=true,soft=true,alpha=.25,refl=.3})
T.ball(q*C(0,y-.5,-rr*.62),.24,0xE8F4FF,M.Glass,{ghost=true,soft=true,alpha=.25,refl=.3})
end
end
local core=T.ball(cf*C(0,-.9,0),.7,0xFFE9C4,M.Neon,{ghost=true,soft=true})
T.point(core,0xFFDDAA,r*6+14,1.5)
return core
end
function T.column(cf,h,d,shaft,mat,metal)
T.part(cf*C(0,.4,0),d*1.5,.8,d*1.5,metal or shaft,metal and M.Metal or mat)
T.disc(cf*C(0,h/2,0),h-1.6,d,shaft,mat,{refl=.04})
T.disc(cf*C(0,1,0),.4,d*1.22,metal or shaft,metal and M.Metal or mat,{ghost=true})
T.disc(cf*C(0,h-1,0),.5,d*1.25,metal or shaft,metal and M.Metal or mat,{ghost=true})
T.part(cf*C(0,h-.4,0),d*1.5,.8,d*1.5,metal or shaft,metal and M.Metal or mat,{ghost=true})
end
function T.bush(cf,s,pot) 
T.part(cf*C(0,1.1*s,0),2.3*s,2.2*s,2.3*s,pot or 0x22262C,M.Concrete)
T.disc(cf*C(0,2.7*s,0),1.4*s,.35*s,0x5B4030,M.Wood,{ghost=true})
T.ball(cf*C(0,4.3*s,0),3*s,0x3F6B38,M.LeafyGrass,{ghost=true})
T.ball(cf*C(0,6.3*s,0),2*s,0x4B7A41,M.LeafyGrass,{ghost=true})
end
function T.sofa(cf,w,color,mat)
T.part(cf*C(0,.9,0),w,1.5,3.6,color,mat or M.Fabric)
T.part(cf*C(0,2.4,1.5),w,2.6,1,color,mat or M.Fabric)
for _,x in ipairs({-1,1})do T.part(cf*C(x*(w/2-.4),1.8,0),.9,1.6,3.6,color,mat or M.Fabric)end
T.part(cf*C(0,.15,0),w-1,.3,2.8,0x1A1A1C,M.Metal)
end
return T
end
Estate.tools=tools
local PARK={
{floor={0x5E6064,M.Concrete,0},wall={0x9A9994,M.Concrete},ceil={0x7C7D7E,M.Concrete},accent=0xFFC428,light=0xE6EEFF,rise=0,H=14,name="ПАРКИНГ"},
{floor={0x3F454C,M.SmoothPlastic,.12},wall={0x8A4634,M.Brick},ceil={0x2C2E32,M.Metal},accent=0xFF7A32,light=0xFFF0DC,rise=.15,H=14,name="LOFT GARAGE"},
{floor={0x22262D,M.SmoothPlastic,.18},wall={0x2D323A,M.Slate},ceil={0x1A1C21,M.SmoothPlastic},accent=0x38C8FF,light=0xE4F2FF,rise=.45,H=15,name="SKYLINE GARAGE"},
{floor={0xE4DFD6,M.Marble,.1},wall={0xC9B79A,M.Limestone},ceil={0xF2EEE8,M.SmoothPlastic},accent=0xFFD9A0,light=0xFFF3DF,rise=.5,H=16,name="PRIVATE COLLECTION"},
{floor={0x15151A,M.Marble,.16},wall={0x1E1C20,M.Marble},ceil={0x141316,M.SmoothPlastic},accent=0xE2B04A,light=0xFFE6BE,rise=.6,H=18,name="GRAND GARAGE"},
{floor={0xF1EDE4,M.Marble,.14},wall={0x121216,M.Marble},ceil={0x17151A,M.SmoothPlastic},accent=0xFFC95A,light=0xFFEBC8,rise=.7,H=20,name="THE GOLD COLLECTION"},
{floor={0xDDE1E4,M.SmoothPlastic,.16},wall={0xEEF1F2,M.Concrete},ceil={0x20262C,M.SmoothPlastic},accent=0x4FE0E8,light=0xF2FAFF,rise=.45,H=17,name="OCEAN GARAGE"},
}
Estate.PARK=PARK
local GOLD=0xD9A93F
local function buildParking(f,tier)
local S=PARK[tier]
local H=S.H
local ocean=tier==7
if ocean then tier=3 end 
local model=Instance.new("Model")model.Name="NYDParking_"..f.id
local T=tools(model)
local part,glow=T.part,T.glow
local base=Estate.room(f)
local function at(x,y,z)return base*C(x,y,z)end
local L=W/2
part(at(0,-.5,0),W,1,D,S.floor[1],S.floor[2],{refl=S.floor[3],name="Floor"})
part(at(0,H+.5,0),W+2,1,D+2,S.ceil[1],S.ceil[2])
for _,q in ipairs({-1,1})do
part(at(0,H/2,q*(D/2+.5)),W+2,H,1,S.wall[1],S.wall[2])
part(at(q*(L+.5),H/2,0),1,H,D,S.wall[1],S.wall[2])
end
local gold=tier>=5 and GOLD or nil
local gate=at(L-.4,0,0)*A(0,pi/2,0)
part(gate*C(0,5.6,0),19,11.2,.5,tier>=4 and 0x201D1A or 0x33373D,M.Metal)
for k=0,8 do part(gate*C(0,.9+k*1.12,-.35),16.4,.9,.2,tier>=5 and 0x8D7440 or 0x5B626B,M.Metal,{ghost=true})end
local out=part(gate*C(0,12.1,-.4),14,1.5,.3,0x0E1210,M.Metal,{ghost=true})
T.sign(out,Enum.NormalId.Front,"ВЫЕЗД  В  ГОРОД",0x6BFF9E)
glow(gate*C(0,11.15,-.45),16.6,.16,.16,0x44FF88)
for k=0,3 do
local arrow=part(at(L-14-k*9,.02,0),3.2,.05,.7,tier>=4 and(gold or 0xC9A66A)or 0xF2F2EE,M.SmoothPlastic,{ghost=true,soft=true})
for _,q in ipairs({-1,1})do part(arrow.CFrame*C(1.2,0,q*.7)*A(0,q*pi/4,0),2.2,.05,.6,arrow.Color,M.SmoothPlastic,{ghost=true,soft=true})end
end
local lift=at(-L+.4,0,0)*A(0,-pi/2,0)
part(lift*C(0,5.6,0),11,11.2,.6,tier>=5 and 0x2A2420 or tier>=3 and 0x23272E or 0x6E737A,tier>=5 and M.Marble or M.Metal)
local doors
for _,q in ipairs({-1,1})do
local d=part(lift*C(q*1.9,4.5,-.4),3.7,9,.25,tier>=5 and 0xE0B455 or 0xC3C9CF,M.Metal,{refl=.2})
doors=doors or d
end
part(lift*C(0,4.5,-.55),.1,9,.1,0x30343A,M.Metal,{ghost=true})
glow(lift*C(0,9.4,-.45),8,.18,.2,S.accent)
local tag=part(lift*C(0,10.3,-.4),7,1.1,.2,0x101317,M.Metal,{ghost=true})
T.sign(tag,Enum.NormalId.Front,"ЛИФТ",0xFFFFFF)
local call=part(lift*C(4.6,4,-.4),.7,1.4,.2,0x15181C,M.Metal,{ghost=true})glow(call.CFrame*C(0,.2,-.12),.35,.35,.06,S.accent)
local toFlat=T.prompt(doors,ocean and "Подняться в дом"or "Подняться в квартиру",f.title,{key=Enum.KeyCode.E,dist=10})
local toStreet=T.prompt(call,"Выйти пешком на улицу","Лифт  •  1 этаж",{key=Enum.KeyCode.F,dist=10,offset=Vector2.new(0,76)})
local name=part(at(-L+.2,H-2.1,0)*A(0,-pi/2,0),34,2.2,.2,S.wall[1],S.wall[2],{ghost=true,alpha=1})
T.sign(name,Enum.NormalId.Front,S.name,S.accent,tier>=4 and Enum.Font.Bodoni or Enum.Font.GothamBlack,2)
for k=1,16 do
local b=base*Estate.bay(k)
local n=string.format("%02d",k)
if tier==1 then
for _,q in ipairs({-1,1})do part(b*C(q*6.6,.02,0),.35,.05,21,0xF2F2EE,M.SmoothPlastic,{ghost=true,soft=true})end
part(b*C(0,.02,10.4),13,.05,.35,0xF2F2EE,M.SmoothPlastic,{ghost=true,soft=true})
part(b*C(0,.35,8.8),7.4,.6,.7,0xE8B820,M.Concrete)
elseif tier==2 then
part(b*C(0,.07,0),12.6,.15,21,0x2B2F35,M.SmoothPlastic,{refl=.1,soft=true})
for _,q in ipairs({-1,1})do glow(b*C(q*6.35,.1,0),.14,.12,21,S.accent)end
elseif tier==3 then
part(b*C(0,.24,0),12,.45,20,0x15181D,M.SmoothPlastic,{refl=.2})
glow(b*C(0,.08,0),12.4,.12,20.4,S.accent)
elseif tier==4 then
part(b*C(0,.27,0),12,.5,20,0xFAF8F4,M.Marble,{refl=.12})
glow(b*C(0,.08,0),12.5,.12,20.5,0xFFE2B4)
else
part(b*C(0,.32,0),12,S.rise-.02,20,tier==5 and 0x0D0D10 or 0x18161A,M.Marble,{refl=.2})
for _,q in ipairs({-1,1})do
part(b*C(q*6.05,.32,0),.18,S.rise+.04,20.3,GOLD,M.Metal,{refl=.25,ghost=true})
part(b*C(0,.32,q*10.05),12.3,S.rise+.04,.18,GOLD,M.Metal,{refl=.25,ghost=true})
end
glow(b*C(0,.05,0),12.9,.08,20.9,S.accent)
end
local plate=part(b*C(0,tier>=3 and 8.6 or 6.6,12.75),tier>=3 and 3 or 2.6,2,.2,tier==1 and 0xE8B820 or 0x14171B,M.Metal,{ghost=true})
T.sign(plate,Enum.NormalId.Front,n,tier==1 and 0x202020 or S.accent)
local y=H-(tier>=4 and 1.2 or .4)
if tier==1 then
part(b*C(0,y,0),1.4,.5,9,0xB9BDC2,M.Metal,{ghost=true})
local tube=glow(b*C(0,y-.3,0),.9,.16,8.6,S.light)
if k%4<2 then T.face(tube,Enum.NormalId.Bottom,S.light,24,1.7)end
elseif tier==2 then
for j=0,5 do 
local a=j*pi/3
glow(b*C(math.sin(a)*3.1,y,math.cos(a)*3.1-1)*A(0,a,0),3.5,.16,.22,j%2==0 and S.light or 0xFFD9B0)
end
local core=part(b*C(0,y,-1),.4,.2,.4,0xFFFFFF,M.Neon,{ghost=true,soft=true})
if k%4<2 then T.point(core,S.light,28,({1.6,1.6,1.9,1.25,1.9,1.6})[tier])end
else
for _,q in ipairs({-1,1})do glow(b*C(q*4.4,y,0),.22,.16,18,S.light)end
for _,q in ipairs({-1,1})do glow(b*C(0,y,q*9),9,.16,.22,S.light)end
local core=part(b*C(0,y,0),.4,.2,.4,0xFFFFFF,M.Neon,{ghost=true,soft=true})
if k%4<2 then T.point(core,S.light,30,({1.6,1.6,1.9,1.25,1.9,1.6})[tier])end
end
end
for c=0,8,2 do
for _,q in ipairs({-1,1})do
local x=-48.2+c*14.4
if x<L-6 then
local cf=at(x,0,q*13.4)
if tier<=2 then
part(cf*C(0,H/2,0),2,H,2,tier==1 and 0xA9A8A2 or 0x33363B,tier==1 and M.Concrete or M.Metal)
for j=0,3 do part(cf*C(0,.6+j*1.1,0),2.08,.56,2.08,j%2==0 and 0x1C1C1C or(tier==1 and 0xE8B820 or S.accent),M.SmoothPlastic,{ghost=true})end
elseif tier==3 then
part(cf*C(0,H/2,0),1.6,H,1.6,0x15181D,M.Metal)glow(cf*C(0,H/2,-q*.86),.18,H-2,.1,S.accent)
elseif tier==4 then T.column(cf,H,1.9,0xF4F0EA,M.Marble,0xBFA173)
else T.column(cf,H,2.2,tier==5 and 0x101014 or 0xF4F1EA,M.Marble,GOLD)end
end
end
end
if tier==1 then
for _,q in ipairs({-1,1})do
part(at(0,H-1.1,q*16),W-4,.7,.7,0xB23A2C,M.Metal,{ghost=true})part(at(0,H-1.5,q*18),W-4,.45,.45,0x8A9098,M.Metal,{ghost=true})
end
for x=-60,60,20 do part(at(x,H-.6,0),1.6,1.2,D,0x86878A,M.Concrete,{ghost=true})end
local rack=at(-L+4,0,28)*A(0,-pi/2,0)
part(rack*C(0,3.4,-.2),9,.3,2,0x3A6EA5,M.Metal)part(rack*C(0,6,-.2),9,.3,2,0x3A6EA5,M.Metal)part(rack*C(0,.9,-.2),9,.3,2,0x3A6EA5,M.Metal)
for i=-1,1 do for y=0,1 do T.disc(rack*C(i*2.9,4.5+y*2.6,-.2)*A(pi/2,0,0),1,2.4,0x17181A,M.Rubber or M.SmoothPlastic,{ghost=true})end end
for i=0,2 do T.disc(at(-L+4,.5+i,-30),.96,2.9,0x17181A,M.SmoothPlastic)end
part(at(-L+3.4,1.8,-22),3,3.6,5,0xC23A2E,M.Metal)for i=0,3 do part(at(-L+4.95,.7+i*.8,-22),.1,.6,4.4,0x8E2A22,M.Metal,{ghost=true})end
T.disc(at(-L+3,1.6,20),3.2,2.2,0x2E6B8C,M.Metal)
elseif tier==2 then
for x=-60,60,20 do part(at(x,H-.7,0),1,1.4,D,0x1E2024,M.Metal,{ghost=true})end
local neon=part(at(-L+.35,6.5,-24)*A(0,-pi/2,0),16,4,.2,0x15171B,M.Metal,{ghost=true})
T.sign(neon,Enum.NormalId.Front,"ALL NIGHT",0xFF5E3A,Enum.Font.PermanentMarker,2.4)T.face(neon,Enum.NormalId.Front,0xFF5E3A,14,1.2)
T.sofa(at(-L+9,0,24)*A(0,pi,0),9,0x5A3A28,M.Leather)
part(at(-L+9,.9,19.2),5,.25,2.6,0x6B4A32,M.WoodPlanks)part(at(-L+9,.4,19.2),4,.7,.3,0x202226,M.Metal)
part(at(-L+3,1.8,-22),3,3.6,9,0x23262B,M.Metal)part(at(-L+3,3.7,-22),3.3,.25,9.4,0x8A6242,M.WoodPlanks)
T.disc(at(-L+4,1.6,31),3.2,2.2,0xC4562E,M.Metal)T.disc(at(-L+6.6,1.6,33),3.2,2.2,0x2F3A44,M.Metal)
else
for _,q in ipairs({-1,1})do
glow(at(0,H-.9,q*(D/2-.35)),W-3,.22,.22,S.accent)
glow(at(0,.35,q*(D/2-.25)),W-3,.16,.16,S.accent)
for x=-L+6,L-6,tier==4 and 3 or 14 do
if tier==4 then part(at(x,H/2-.5,q*(D/2-.2)),.7,H-2.4,.35,0x8B6242,M.Wood,{ghost=true})
elseif tier==3 then part(at(x,H/2,q*(D/2-.2)),.3,H-2,.3,0x3E4650,M.Metal,{ghost=true})
else
part(at(x,H/2,q*(D/2-.15)),.35,H-1.6,.3,GOLD,M.Metal,{ghost=true,refl=.2})
if tier==6 then for j=-1,1 do part(at(x+7,H/2+j*4.4,q*(D/2-.12)),9,.18,.2,GOLD,M.Metal,{ghost=true,refl=.2})end end
end
end
end
local rug=part(at(-L+12,.05,26),16,.1,14,tier==3 and 0x3B4450 or tier==4 and 0xCDBfA6 or 0x4A1220,M.Carpet,{soft=true,ghost=true})
local seat=tier==3 and 0x55606C or tier==4 and 0xEDE6DA or tier==5 and 0x0F4A3C or 0xF4EFE6
T.sofa(at(-L+12,0,31)*A(0,0,0),11,seat,tier>=5 and M.Fabric or M.Leather)
T.sofa(at(-L+5.4,0,25)*A(0,-pi/2,0),7,seat,tier>=5 and M.Fabric or M.Leather)
T.disc(at(-L+12.5,.9,25),.25,4.6,tier>=4 and 0xF4F1EA or 0x1A1D22,M.Marble,{refl=.1})T.disc(at(-L+12.5,.4,25),.8,1.2,gold or 0x7C838B,M.Metal)
T.bush(at(-L+20,0,33.5),1,tier>=5 and 0x1A181C or 0x3A3F46)T.bush(at(-L+3.4,0,34),1,tier>=5 and 0x1A181C or 0x3A3F46)
part(at(-L+4.5,2,-26),3,4,15,tier==4 and 0x8B6242 or 0x17181C,tier==4 and M.Wood or M.Marble)part(at(-L+4.5,4.1,-26),3.6,.3,15.6,tier>=5 and 0xF1EDE4 or 0x26292E,M.Marble,{refl=.12})
glow(at(-L+6.1,.5,-26),.1,.16,15,S.accent)
part(at(-L+.9,6.4,-26),1.2,7,14,0x201A16,M.Wood)
for r=0,2 do
glow(at(-L+1.55,3.6+r*2.2,-26),.1,.1,13.4,S.accent)
for i=0,9 do T.part(at(-L+1.7,4.45+r*2.2,-31.8+i*1.3)*up,1.3,.44,.44,({0x7A2E22,0x2F6B45,0xC79A3C,0xDDE6EE,0x3A2A5A})[(i*3+r)%5+1],M.Glass,{ghost=true,soft=true,shape=Enum.PartType.Cylinder})end
end
for i=-1,1 do T.disc(at(-L+8.6,1.3,-26+i*4.4),2.6,.3,0x7C838B,M.Metal,{ghost=true})T.disc(at(-L+8.6,2.75,-26+i*4.4),.4,1.9,seat,M.Leather)end
if tier>=5 then
for _,x in ipairs({-46,-9,28,60})do T.chandelier(at(x,H-4.4,0),tier==6 and 4.4 or 3.4,tier==6 and 3 or 2)end
part(at(0,.03,0),W-4,.06,9,tier==5 and 0x3E0E16 or 0x6B1020,M.Carpet,{ghost=true,soft=true})
for _,q in ipairs({-1,1})do part(at(0,.05,q*4.7),W-4,.08,.35,GOLD,M.Metal,{ghost=true,soft=true,refl=.2})end
end
if tier==6 then
for x=-L+9,L-9,12 do part(at(x,H-.3,0),.5,.6,D,GOLD,M.Metal,{ghost=true,refl=.2})end
for _,z in ipairs({-24,-12,12,24})do part(at(0,H-.3,z),W,.6,.5,GOLD,M.Metal,{ghost=true,refl=.2})end
for _,q in ipairs({-1,1})do
part(at(-L+.3,H/2,q*13),.4,H-1,10,GOLD,M.Foil,{ghost=true,refl=.15})part(at(L-.3,H/2,q*17),.4,H-1,12,GOLD,M.Foil,{ghost=true,refl=.15})
T.column(at(-L+3,0,q*8),H,2.4,0xF4F1EA,M.Marble,GOLD)
end
end
end
if ocean then
local w=part(at(4,H-.35,0),118,.5,12,0x39C9DE,M.Glass,{alpha=.35,ghost=true,soft=true})glow(at(4,H-.1,0),118,.1,12,0x2BB7D0,{alpha=.25})
for x=-50,54,13 do part(at(x,H-.7,0),.4,.5,12.6,0x15181C,M.Metal,{ghost=true})local s=part(at(x+6.5,H-.7,0),.4,.2,.4,0x7FF0FA,M.Neon,{ghost=true,soft=true})if x%2==0 then T.point(s,0x7FEFFA,24,1.2)end end
for _,q in ipairs({-1,1})do
local c=at(L-.2,0,q*24)*A(0,pi/2,0)
part(c*C(0,1,-1.6),26,2,3.6,0x15181C,M.Metal)part(c*C(0,H-1.6,-1.6),26,3,3.6,0x15181C,M.Metal)
part(c*C(0,H/2,-.1),26,H-4,.2,0x0E6F8C,M.SmoothPlastic,{ghost=true})local g=part(c*C(0,H/2,-1.7),25.6,H-4.2,3,0x3FCBE0,M.Glass,{alpha=.55,soft=true})T.face(g,Enum.NormalId.Front,0x5FE6F5,22,1.8)
part(c*C(0,2.3,-1.6),25,.7,2.6,0xE8D3A2,M.Sand,{ghost=true})
for i=0,7 do T.ball(c*C(-11+i*3.2,2.9+(i%3)*.4,-1.4),1.4+(i*7%5)*.3,({0xE8705A,0xF0B84A,0xB85FC0,0xFF8FA8})[i%4+1],M.Pebble,{ghost=true,soft=true})end
for i=0,10 do local f_=c*C(-11+(i*5.3)%22,4+(i*3.7)%(H-8),-1.2-(i%3)*.5)T.part(f_,1.5,.9,.3,({0xFFA531,0x3E7BFF,0xFFE04A,0xFF5E7A,0xF4F4F4})[i%5+1],M.SmoothPlastic,{shape=Enum.PartType.Ball,ghost=true,soft=true})part(f_*C(i%2==0 and .85 or -.85,0,0)*A(0,0,pi/4),.5,.5,.12,({0xFFA531,0x3E7BFF,0xFFE04A,0xFF5E7A,0xF4F4F4})[i%5+1],M.SmoothPlastic,{ghost=true,soft=true})end
for i=0,1 do local b=part(c*C(-6+i*12,2.7,-1.4),.6,.2,.6,0xFFFFFF,nil,{alpha=1,ghost=true,soft=true})local e=Instance.new("ParticleEmitter")e.Texture="rbxasset://textures/particles/sparkles_main.dds"e.Rate=7 e.Lifetime=NumberRange.new(1.8,2.3)e.Speed=NumberRange.new(3.5,4.5)e.SpreadAngle=Vector2.new(3,3)e.Size=NumberSequence.new(.22,.4)e.Transparency=NumberSequence.new(.3)e.Color=ColorSequence.new(Color3.fromRGB(215,250,255))e.Parent=b end
end
end
model:SetAttribute("Flat",f.id)
model.Parent=workspace
return{model=model,toFlat=toFlat,toStreet=toStreet,lift=lift,base=base}
end
local PORTAL={
{w=13,h=12.5,frame={0x3B3F45,M.Metal},trim=0x9AA2AA,door={0x2A2E33,0xFFE2B8},cloth=0x1F4A40,text=0xFFE2AE},
{w=15,h=13,frame={0x7A3F2F,M.Brick},trim=0x1C1E22,door={0x1C1E22,0xFFD6A0},cloth=0x23262C,text=0xFFA35A},
{w=18,h=14.5,frame={0x24282F,M.Slate},trim=0x58CCF6,door={0x15181D,0xCFEFFF},cloth=0x15181D,text=0xD8F3FF},
{w=22,h=16,frame={0xD8C6A6,M.Limestone},trim=0xBF9A5E,door={0x5A3F28,0xFFE6BE},cloth=0x4A3626,text=0xFFE9C0},
{w=24,h=18,frame={0x16161A,M.Marble},trim=GOLD,door={0x1A1712,0xFFDFA6},cloth=0x111114,text=0xFFCF6E},
{w=26,h=21,frame={0xF1ECE2,M.Marble},trim=GOLD,door={0x17130E,0xFFE8B8},cloth=0x0F0E11,text=0xFFD470},
}
local function buildPortal(f,tier,price)
local S=PORTAL[tier]
local model=Instance.new("Model")model.Name="NYDPortal_"..f.id
local T=tools(model)
local part,glow=T.part,T.glow
local cf=f.door
local function at(x,y,z)return cf*C(x,y,z)end
local w,h=S.w,S.h
local grand=tier>=4
part(at(0,h/2,0),w,h,.7,S.frame[1],S.frame[2])
local door
part(at(0,5.6,-.42),10.2,11.2,.3,S.door[1],M.Metal)
glow(at(0,5.2,-.56),8.6,9.8,.08,S.door[2],{alpha=.28})
for _,q in ipairs({-1,1})do
local d=part(at(q*2.25,5.1,-.72),4.2,9.8,.22,0xBFD8E6,M.Glass,{alpha=.55,refl=.15})door=door or d
for _,x in ipairs({-2,2})do part(at(q*2.25+x,5.1,-.76),.32,10,.34,S.trim,M.Metal,{ghost=true})end
for _,y in ipairs({.35,9.9})do part(at(q*2.25,y,-.76),4.3,.36,.34,S.trim,M.Metal,{ghost=true})end
part(at(q*.62,5,-1.05),.16,3.4,.16,S.trim,M.Metal,{ghost=true,refl=.2})
end
local cw,cd=math.min(w,grand and 18 or 13),grand and 7.4 or 6
local cy=grand and 13 or 11.8
local roof=part(at(0,cy,-cd/2-.3),cw,.8,cd,S.cloth,grand and M.Metal or M.Fabric)
for _,q in ipairs({-1,1})do part(at(q*(cw/2+.05),cy,-cd/2-.3),.16,1,cd+.2,S.trim,M.Metal,{ghost=true})end
part(at(0,cy-.45,-cd-.32),cw+.2,.16,.2,S.trim,M.Metal,{ghost=true})glow(at(0,cy-.52,-cd/2-.3),cw-1.4,.1,cd-1.4,S.door[2],{alpha=.15})
local front=part(at(0,cy+.95,-cd-.35),cw,1.5,.25,S.cloth,M.Metal,{ghost=true})
T.sign(front,Enum.NormalId.Front,f.title,S.text,grand and Enum.Font.Bodoni or Enum.Font.GothamBlack,2)
T.face(roof,Enum.NormalId.Bottom,0xFFE2B8,20,grand and 2.4 or 1.7)
for _,q in ipairs({-1,1})do
local x=q*(w/2-1.3)
part(at(x,8,-.7),.8,2.4,.7,S.trim,M.Metal,{ghost=true})local l=glow(at(x,8,-1.05),.5,1.9,.3,0xFFDFA8)
T.point(l,0xFFD9A0,13,1)
if tier>=2 then T.bush(at(q*(w/2-1.6),0,-3.4),tier>=4 and .95 or .8,grand and 0x1A1A1E or 0x3A3F46)end
end
if tier>=3 then
local red=tier==3 and 0x1D2A38 or tier==4 and 0x3A2A1E or 0x7A1020
part(at(0,.12,-4.6),6.2,.1,8.6,red,M.Carpet,{ghost=true,soft=true})
for _,q in ipairs({-1,1})do part(at(q*3.2,.13,-4.6),.22,.12,8.6,S.trim,M.Metal,{ghost=true,soft=true})end
end
if grand then
for _,q in ipairs({-1,1})do
for i=0,2 do
local p=at(q*4.3,0,-2.6-i*2.7)
T.disc(p*C(0,.12,0),.2,1.2,S.trim,M.Metal,{ghost=true})T.disc(p*C(0,1.7,0),3.2,.2,S.trim,M.Metal,{ghost=true})T.ball(p*C(0,3.4,0),.46,S.trim,M.Metal,{ghost=true})
if i<2 then part(p*C(0,2.8,-1.35),.18,.18,2.5,0x8A1525,M.Fabric,{ghost=true})end
end
T.column(at(q*7.2,0,-1.5),h-1,1.7,tier==5 and 0x101014 or 0xF6F2EA,M.Marble,S.trim)
end
part(at(0,h+.5,-.5),w+1.6,1.2,2,S.trim,M.Metal,{ghost=true,refl=.12})
part(at(0,h+1.6,-.2),w-3,1.2,1.4,S.frame[1],S.frame[2],{ghost=true})
glow(at(0,h-.4,-1.2),w-1,.18,.2,0xFFDC9E)
local crest=part(at(0,h-2.1,-.55),9,2.4,.25,tier==6 and 0x17130E or S.frame[1],M.Marble,{ghost=true,alpha=tier==4 and 1 or 0})
T.sign(crest,Enum.NormalId.Front,"N Y D",S.text,Enum.Font.Bodoni,2)
end
if tier>=5 then 
for i=1,4 do for _,q in ipairs({-1,1})do
local y=h+7-i*1.5
part(at(q*(i*2.6),y/2+h/2+1.4,-.1),.5,y-h+6,.7,S.trim,M.Metal,{ghost=true,refl=.15})
end end
part(at(0,h+6,-.1),.9,9,.9,S.trim,M.Metal,{ghost=true,refl=.15})T.ball(at(0,h+11,-.1),1.7,0xFFE2A6,M.Neon,{ghost=true})
local wash=glow(at(0,h+1.4,-1),w-4,.14,.14,0xFFD890)T.face(wash,Enum.NormalId.Top,0xFFCF80,20,2)
end
local ring=T.disc(at(0,.24,-6.2),.12,5,0x5AFF96,M.Neon,{alpha=.4,ghost=true,soft=true})
T.board(ring,"🏠  "..f.title..(price>0 and "  •  "..money(price)or ""),0x78FFAA,{w=230,h=50,y=6})
local g=Estate.gate(f)
part(g*C(0,6.4,0),18,12.8,.6,S.frame[1],S.frame[2])
part(g*C(0,5.4,-.36),15,10.8,.2,0x14171A,M.Metal)
for k=0,8 do part(g*C(0,.8+k*1.12,-.5),14.2,.9,.16,tier>=5 and 0x8D7440 or 0x59616A,M.Metal,{ghost=true})end
for _,q in ipairs({-1,1})do
for k=0,4 do part(g*C(q*7.5,1+k*2,-.55),.7,1,.24,k%2==0 and 0xFFC428 or 0x181818,M.SmoothPlastic,{ghost=true})end
local lamp=glow(g*C(q*7.5,11.7,-.7),.7,.5,.4,0x6BFF9E)
if q==1 then T.point(lamp,0x6BFF9E,12,.7)end
end
local head=part(g*C(0,12.2,-.5),14,1.7,.3,0x0F1418,M.Metal,{ghost=true})
T.sign(head,Enum.NormalId.Front,"P   ПАРКИНГ ЖИТЕЛЕЙ",0xFFFFFF)
part(g*C(0,.2,-5.4),14,.1,9.6,0x2C2F33,M.Asphalt,{ghost=true,soft=true})
for k=-2,2 do part(g*C(k*3,.27,-5.4)*A(0,.5,0),.7,.06,8,0xFFC428,M.SmoothPlastic,{ghost=true,soft=true})end
model.Parent=workspace
return{door=door,gate=g}
end
local KIT_ASSET=136420176257518
local PIECES={"sofaL","tableW","art1","bed","night","lounge","art2","stool","kitchen","dining","pendant","board","coffee","tv","sofaD","sofaC","armR","tree1","tree2","piano","sculpt","sphere","desk"}
local kit
local function loadKit()
if kit~=nil then return kit end
local model
for try=1,4 do
local ok,res=pcall(function()return game:GetService("InsertService"):LoadAsset(KIT_ASSET)end)
if ok and res then model=res break end
task.wait(try*1.5)
end
kit=false
if not model then warn("[NYD] furniture kit did not load")return kit end
local ref
for _,d in ipairs(model:GetDescendants())do if d:IsA("BasePart")and d.Name=="REF"then ref=d break end end
if not ref then warn("[NYD] furniture kit: no reference")return kit end
local k=1/ref.Size.X
local out={}
for i,name in ipairs(PIECES)do out[name]={at=40*i,parts={}}end
for _,d in ipairs(model:GetDescendants())do
local name,_,color=string.match(d.Name,"^F_(%w+)_(%d+)_?(%x*)")
if name and d:IsA("MeshPart")and out[name]then
local rel=ref.CFrame:ToObjectSpace(d.CFrame)
local e={p=d,size=d.Size*k,cf=C(-out[name].at,0,0)*A(0,pi,0)*C(rel.Position*k)*rel.Rotation} 
d.Anchored=true d.CanCollide=false d.CanQuery=false d.CanTouch=false
if color and#color==6 then d.Color=hex(tonumber(color,16))end
local parts=out[name].parts parts[#parts+1]=e
end
end
for name,piece in pairs(out)do
local lo,hi=V(1e6,1e6,1e6),V(-1e6,-1e6,-1e6)
for _,e in ipairs(piece.parts)do
local r=e.cf.Rotation
local h=V(math.abs(r.RightVector.X)*e.size.X+math.abs(r.UpVector.X)*e.size.Y+math.abs(r.LookVector.X)*e.size.Z,
math.abs(r.RightVector.Y)*e.size.X+math.abs(r.UpVector.Y)*e.size.Y+math.abs(r.LookVector.Y)*e.size.Z,
math.abs(r.RightVector.Z)*e.size.X+math.abs(r.UpVector.Z)*e.size.Y+math.abs(r.LookVector.Z)*e.size.Z)/2
local p=e.cf.Position
lo=V(math.min(lo.X,p.X-h.X),math.min(lo.Y,p.Y-h.Y),math.min(lo.Z,p.Z-h.Z))
hi=V(math.max(hi.X,p.X+h.X),math.max(hi.Y,p.Y+h.Y),math.max(hi.Z,p.Z+h.Z))
end
piece.lo,piece.hi=lo,hi
end
kit=out
return kit
end
local function put(T,name,cf,scale,o)
local piece=kit and kit[name]
if not piece or#piece.parts==0 then return false end
scale=scale or 1
for _,e in ipairs(piece.parts)do
local p=e.p:Clone()
p.Size=e.size*scale p.CFrame=cf*C(e.cf.Position*scale)*e.cf.Rotation
p.CastShadow=not(o and o.soft)
p.Parent=T.model
end
if not(o and o.free)then
local lo,hi=piece.lo*scale,piece.hi*scale
local s=hi-lo
local q=T.part(cf*C((lo+hi)/2*V(1,0,1)+V(0,math.min(s.Y,o and o.top or 9)/2,0)),s.X*.94,math.min(s.Y,o and o.top or 9),s.Z*.94,0xFFFFFF,nil,{alpha=1,soft=true})
q.CanQuery=false
end
return true
end
local function seat(T,cf)local s=T.part(cf,3.4,.3,3,0xFFFFFF,nil,{class="Seat",alpha=1,soft=true})s.CanCollide=false return s end
local HOME={
{floor={0x9C7A56,M.WoodPlanks,0},wall={0xE8E2D7,M.Plaster},accent={0x9A4F3B,M.Brick},ceil=0xF4F1EC,trim={0x2A2C30,M.Metal},cove=0xFFE2B8,cloth=0x7C8893,rug=0x46525E,mark=0xF1B04A},
{floor={0x7A5A42,M.WoodPlanks,.02},wall={0x9A7663,M.Brick},accent={0x8C8B88,M.Concrete},ceil=0x5A5C60,trim={0x1C1E22,M.Metal},cove=0xFFC98A,cloth=0x4B3A32,rug=0x5F5A54,mark=0xFF8A45},
{floor={0x4E3B30,M.WoodPlanks,.06},wall={0x626A77,M.Plaster},accent={0x5A3E2C,M.Wood},ceil=0x34383F,trim={0x58CCF6,M.Neon},cove=0x9FDCFF,cloth=0x2A2F37,rug=0x56606C,mark=0x58CCF6},
{floor={0xEAE5DC,M.Marble,.1},wall={0xF2EDE4,M.Plaster},accent={0x9B7350,M.Wood},ceil=0xFBF8F3,trim={0xBF9A5E,M.Metal},cove=0xFFE8C6,cloth=0xE6DCCB,rug=0xC9BBA2,mark=0xBF9A5E},
{floor={0x232328,M.Marble,.14},wall={0x41444C,M.Marble},accent={0x1A5545,M.Marble},ceil=0x454142,trim={GOLD,M.Metal},cove=0xFFD79A,cloth=0x123F33,rug=0x3A1220,mark=GOLD},
{floor={0xF5F1E9,M.Marble,.14},wall={0xF4EFE6,M.Marble},accent={0x17150F,M.Marble},ceil=0xFFFDF8,trim={GOLD,M.Metal},cove=0xFFE3B0,cloth=0xF0E7D6,rug=0xE7DCC6,mark=GOLD},
}
local CAR_SPOTS={} 
CAR_SPOTS.hudson={{x=46,z=-4},{x=67,z=-4}}
CAR_SPOTS.empire={{x=45,z=-7},{x=67,z=-7},{x=56,z=10.2,d=17}}
CAR_SPOTS.parktower={{x=45,z=-7},{x=58,z=9.4,d=18},{x=66,z=-9.4,d=18}}
CAR_SPOTS.park432={{x=21,z=-4}}
CAR_SPOTS.chrysler={{x=21,z=-4}}
Estate.TERRACE=30
local function buildFlat(f,tier)
local S=HOME[tier]
local rich=tier>=4
local model=Instance.new("Model")model.Name="NYDApartment_"..f.id
local T=tools(model)
local part,glow=T.part,T.glow
local base=f.base
local W0,Dp,H=64,40,15
local function at(x,y,z)return base*C(x,y,z)end
local x1=f.wing and 80 or 32
local mid,wide=(x1-32)/2,x1+32
part(at(mid,-.5,0),wide,1,Dp,S.floor[1],S.floor[2],{refl=S.floor[3]})
part(at(mid,H+.5,0),wide,1,Dp,S.ceil,M.Plaster,{soft=true})
part(at(mid,H/2,Dp/2+.5),wide,H,1,S.wall[1],S.wall[2])
part(at(-32.5,H/2,0),1,H,Dp,S.accent[1],S.accent[2])
part(at(x1+.5,H/2,0),1,H,Dp,S.wall[1],S.wall[2])
local function cove(xa,xb)
local m,w=(xa+xb)/2,xb-xa
for _,q in ipairs({-1,1})do
part(at(m,H-.55,q*(Dp/2-1.7)),w,1.1,3.4,S.ceil,M.Plaster,{ghost=true,soft=true})glow(at(m,H-.25,q*(Dp/2-3.7)),w-7,.18,.5,S.cove)
end
for _,x in ipairs({xa+1.7,xb-1.7})do part(at(x,H-.55,0),3.4,1.1,Dp-6.8,S.ceil,M.Plaster,{ghost=true,soft=true})end
glow(at(xa+3.7,H-.25,0),.5,.18,Dp-7,S.cove)glow(at(xb-3.7,H-.25,0),.5,.18,Dp-7,S.cove)
end
cove(-32,32)if f.wing then cove(32,80)end
for _,q in ipairs({{mid,.35,Dp/2-.1,wide,.7,.2},{-31.9,.35,0,.2,.7,Dp},{x1-.1,.35,0,.2,.7,Dp}})do part(at(q[1],q[2],q[3]),q[4],q[5],q[6],tier==3 and 0x15171B or S.trim[1],M.Metal,{ghost=true,soft=true})end
if tier==1 then for i=0,1 do part(at(-31.7,12.6,-11+i*16),.5,.3,9,0x2A2C30,M.Metal,{ghost=true})end
elseif tier<=4 then for z=-18.5,18.5,tier==2 and 6 or 1.5 do part(at(-31.8,H/2,z),.35,H-1.4,tier==2 and .4 or .7,tier==2 and 0x1C1E22 or S.accent[1],tier==2 and M.Metal or M.Wood,{ghost=true})end
else
for z=-18,18,6 do part(at(-31.85,H/2,z),.25,H-1.2,.3,GOLD,M.Metal,{ghost=true,refl=.2})end
for _,y in ipairs({1.2,H-1.6})do part(at(-31.85,y,0),.25,.3,37,GOLD,M.Metal,{ghost=true,refl=.2})end
end
if tier==2 then for z=-14,14,7 do part(at(0,H-1,z),W0,1.1,.9,0x26282C,M.Metal,{ghost=true,soft=true})end end
if tier>=3 then
for x=-30,x1-2,tier>=5 and 8 or 4 do part(at(x,H/2,Dp/2-.12),tier>=5 and .3 or .16,H-1.6,.2,S.trim[1],tier==3 and M.Metal or S.trim[2],{ghost=true,soft=true})end
end
local gz=-Dp/2-.4
local gate=tier>=3 and -3 or nil
local function pane(xa,xb)if xb-xa>.5 then part(at((xa+xb)/2,H/2,gz),xb-xa,H-2.4,.25,0xBED6E6,M.Glass,{alpha=.8,soft=true})end end
if gate then pane(-32,gate-6)pane(gate+6,x1)part(at(gate,H-2,gz),12,1.8,.25,0xBED6E6,M.Glass,{alpha=.8,soft=true})else pane(-32,x1)end
for _,y in ipairs({.3,H-.6})do
if y<1 and gate then
part(at((gate-6-32)/2,y,gz),gate-6+32,.6,1,0x24262B,M.Metal)part(at((gate+6+x1)/2,y,gz),x1-gate-6,.6,1,0x24262B,M.Metal)
else part(at(mid,y,gz),wide,y<1 and .6 or 1.2,1,0x24262B,M.Metal)end
end
for x=-32,x1,8 do if not gate or math.abs(x-gate)>6.2 then part(at(x,H/2,gz),.4,H,.6,rich and S.trim[1]or 0x1E2024,M.Metal)end end
if gate then for _,q in ipairs({-6,6})do part(at(gate+q,H/2,gz),.6,H,.8,rich and S.trim[1]or 0x1E2024,M.Metal)end end
for _,x in ipairs(f.wing and{-31,31.4,79}or{-31,31})do
for i=0,4 do T.disc(at(x+(x<0 and 1 or -1)*i*.62,H/2-.4,gz+1.3+(i%2)*.3),H-1.4,.8,S.cloth,M.Fabric,{ghost=true})end
end
part(at(-4,5.3,19.95),7.6,10.6,.4,rich and S.trim[1]or 0x24262B,M.Metal)
local door=part(at(-4,5,19.7),6.4,10,.3,tier>=5 and 0x17130E or 0x5A3E2A,M.Wood)
part(at(-1.6,4.8,19.45),.2,1.5,.2,GOLD,M.Metal,{ghost=true})
if rich then for _,x in ipairs({-5.6,-2.4})do part(at(x,5,19.5),2.2,7.6,.1,S.trim[1],M.Metal,{ghost=true,alpha=.55})end end
local lx=4.6
part(at(lx,5.4,19.95),7.4,10.8,.5,tier>=5 and 0x17150F or 0x6E747C,tier>=5 and M.Marble or M.Metal)
local lift
for _,q in ipairs({-1,1})do local d=part(at(lx+q*1.45,4.6,19.62),2.8,9.2,.2,tier>=5 and 0xE0B455 or 0xC6CCD2,M.Metal,{refl=.2})lift=lift or d end
glow(at(lx,9.6,19.6),6,.16,.16,S.mark)
local tag=part(at(lx,10.2,19.55),6.4,.9,.12,0x101317,M.Metal,{ghost=true})T.sign(tag,Enum.NormalId.Front,"ЛИФТ  •  ПАРКИНГ",0xFFFFFF)
local down=T.prompt(lift,"Спуститься в паркинг","Ваши машины",{key=Enum.KeyCode.E,dist=9})
local leave=T.prompt(door,"Выйти на улицу",f.title,{key=Enum.KeyCode.E,dist=8})
local spots=tier>=5 and{}or{{-18,-3},{0,2},{17,9},{22,-11},{-22,13}}
for _,c in ipairs(spots)do local d=T.disc(at(c[1],H-.06,c[2]),.1,1.3,0xFFF0DA,M.Neon,{ghost=true,soft=true})T.point(d,0xFFDDB4,28,({1,1.6,2.1,.95,2.4,.9})[tier])end
if tier>=5 then T.chandelier(at(-14,H-4.2,-2),tier==6 and 5 or 3.8,tier==6 and 3 or 2)T.chandelier(at(18,H-3.6,2),3,2)end
model.Parent=workspace
local function furnish()
local function rug(x,z,w,d)part(at(x,.05,z),w,.1,d,S.rug,M.Carpet,{ghost=true,soft=true})if tier>=4 then for _,q in ipairs({-1,1})do part(at(x,.07,z+q*(d/2-.5)),w-1,.09,.25,S.trim[1],M.Metal,{ghost=true,soft=true})part(at(x+q*(w/2-.5),.07,z),.25,.09,d-1,S.trim[1],M.Metal,{ghost=true,soft=true})end end end
local toTV,toRoom=A(0,pi/2,0),A(0,-pi/2,0) 
put(T,"tv",at(-30.4,1.4,-3)*toRoom,1,{top=6})part(at(-30.6,.7,-3),2.6,1.4,14,tier>=5 and 0x17150F or 0x2A2320,tier>=5 and M.Marble or M.Wood)
rug(-18,-3,17,19)
if tier==1 or tier==4 then
put(T,"sofaL",at(-12.5,0,-1.5)*toTV,1.12,{free=true})
part(at(-9,1.2,-1.5),4,2.4,12,0xFFFFFF,nil,{alpha=1,soft=true})part(at(-15,1.2,4.6),8,2.4,3.4,0xFFFFFF,nil,{alpha=1,soft=true})
for _,z in ipairs({-5,-1.5})do seat(T,at(-9.6,1.7,z)*toTV)end
if not put(T,"tableW",at(-19.4,0,-4),1.3)then T.disc(at(-19.4,.9,-4),.3,4.6,0x2A2320,M.Wood)end
if tier==4 then put(T,"lounge",at(-22,0,8)*A(0,-.5,0),1.15)put(T,"lounge",at(-17,0,9)*A(0,.3,0),1.15)end
elseif tier==2 or tier==3 then
put(T,"sofaD",at(-9.4,0,-1.5)*toTV,.86,{free=true})
part(at(-7,1.4,-2),4,2.8,18,0xFFFFFF,nil,{alpha=1,soft=true})
for _,z in ipairs({-5,-1,3})do seat(T,at(-8.4,1.8,z)*toTV)end
put(T,"coffee",at(-19,0,-3)*toTV,1.1)
else
put(T,"sofaC",at(-9.6,0,-3)*toTV,1.25)put(T,"sofaC",at(-18,0,7.4),1.2)
put(T,"armR",at(-22.6,0,-11.4)*A(0,pi-.4,0),1.25)put(T,"armR",at(-15,0,-12.4)*A(0,pi+.3,0),1.25)
for _,z in ipairs({-5,-1})do seat(T,at(-10.2,2.4,z)*toTV)end
T.disc(at(-18,1.1,-3),.3,5,tier==6 and 0xF7F3EC or 0x101013,M.Marble,{refl=.15})T.disc(at(-18,.55,-3),1,1.6,GOLD,M.Metal,{refl=.2})T.disc(at(-18,1.05,-3),.12,5.3,GOLD,M.Metal,{ghost=true,refl=.2})
put(T,"sphere",at(-18,1.3,-3),.3,{free=true})
end
put(T,"board",at(-22,0,18.4),1.15)put(T,tier>=5 and "art1"or "art2",at(-22,6,19.7),tier>=5 and 1.5 or 1.1,{free=true})
if tier>=3 then local lamp=glow(at(-22,11.4,19.3),6,.16,.3,0xFFE8C4)T.face(lamp,Enum.NormalId.Bottom,0xFFE0B0,9,1.4)end
put(T,"tree1",at(-29,0,17),1.05)put(T,"tree2",at(-29,0,-17),1.15)put(T,"tree2",at(12.4,0,17.6),.95)
local cars=CAR_SPOTS[f.id]
if tier==6 then put(T,"piano",at(12.6,0,-11.4)*A(0,2.5,0),1.2)seat(T,at(9.4,1.4,-8.4)*A(0,2.5,0))
elseif not(cars and not f.wing)then
put(T,"dining",at(tier>=3 and 13 or 1.5,0,-11.4)*A(0,tier>=3 and pi/2 or 0,0),1)put(T,"pendant",at(tier>=3 and 13 or 1.5,11.6,-11.4)*A(0,tier>=3 and pi/2 or 0,0),1,{free=true})
end
if tier<=4 and not(cars and not f.wing)then
if put(T,"kitchen",at(23.4,0,13.3),1.02,{free=true})then
part(at(23.4,1.7,18),14,3.4,2.8,0xFFFFFF,nil,{alpha=1,soft=true})part(at(28.4,4.3,18),4,8.6,2.8,0xFFFFFF,nil,{alpha=1,soft=true})part(at(19.6,1.5,8.6),6.6,3,2.4,0xFFFFFF,nil,{alpha=1,soft=true})
for i=-1,1 do put(T,"stool",at(19.6+i*2.3,0,6)*A(0,pi,0),1,{free=true})end
end
local s=glow(at(23.4,5.4,18.9),12,.12,.2,0xFFF1DC)T.face(s,Enum.NormalId.Bottom,0xFFE9C8,8,1.2)
else
part(at(22,2,14),17,4,3,0x121216,M.Marble,{refl=.12})part(at(22,4.15,14),17.6,.35,3.6,tier==6 and 0xF7F3EC or 0x2A1A12,M.Marble,{refl=.15})glow(at(22,.4,12.4),16.6,.18,.12,0xFFC870)
for i=-3,3 do part(at(22+i*2.6,2.1,12.42),.18,3.4,.12,GOLD,M.Metal,{ghost=true,refl=.2})end
part(at(22,7,19.4),17,8.4,1,0x14110E,M.Wood)
for r=0,2 do glow(at(22,3.7+r*2.6,18.75),16,.12,.12,0xFFC870)for i=0,13 do T.disc(at(14.3+i*1.18,4.6+r*2.6,18.7),1.5,.46,({0x7A2E22,0x2F6B45,0xC79A3C,0xDDE6EE,0x3A2A5A})[(i*3+r)%5+1],M.Glass,{ghost=true,soft=true})end end
for i=-2,2 do put(T,"stool",at(22+i*3,0,10.6)*A(0,pi,0),1.15,{free=true})end
end
if not(cars and not f.wing)then
local bx,bz=26,tier>=3 and -4 or -11
if tier<3 then part(at(9.4,4,-12.4),.6,8,14,S.wall[1],S.wall[2])else part(at(20.4,4.6,-6),.2,9.2,17,tier==3 and 0x8FB8CC or 0xE6D6B8,M.Glass,{alpha=.72,soft=true})for z=-14,2,4 do part(at(20.4,4.6,z),.3,9.2,.25,S.trim[1],M.Metal,{ghost=true})end end
rug(bx-1,bz,10,13)
put(T,"bed",at(bx,0,bz)*toTV,1.05)put(T,"night",at(29.6,0,bz-6),1)put(T,"night",at(29.6,0,bz+6),1)
for _,q in ipairs({-6,6})do local g=glow(at(29.6,2.7,bz+q),.3,.3,.3,0xFFD9A8)T.point(g,0xFFCF98,12,.9)end
part(at(31.7,5.4,bz),.5,9.4,12,S.accent[1],tier<=2 and M.Fabric or S.accent[2])glow(at(31.35,10.3,bz),.16,.16,12,S.cove)
put(T,"art2",at(31.4,6.2,bz)*toTV,.9,{free=true})
end
if tier>=4 then 
for _,q in ipairs({{-29.4,9.5,"sculpt",.62},{8.6,17.8,"sphere",.7}})do
part(at(q[1],1.6,q[2]),2.4,3.2,2.4,tier==4 and 0xFFFFFF or 0x111114,M.Marble)put(T,q[3],at(q[1],3.2,q[2]),q[4],{free=true})
local g=glow(at(q[1],H-.2,q[2]),1,.1,1,0xFFF2DC)T.face(g,Enum.NormalId.Bottom,0xFFE9C8,15,1.6,40)
end
end
if tier>=5 then for _,x in ipairs({-31,31})do if x<0 or not f.wing then T.column(at(x+(x<0 and 1.5 or -1.5),0,-17.6),H,2,tier==6 and 0xFFFFFF or 0x121216,M.Marble,GOLD)end end end
if cars then
local w=f.wing
local cx=w and 56 or 21
part(at(cx,.04,w and 0 or -3),w and 46.5 or 21,.08,w and 38 or 30,0x0D0D10,M.Marble,{ghost=true,soft=true,refl=.22})
if w then
for _,q in ipairs({-1,1})do glow(at(33,H/2,q*13.4),.3,H-1.4,.3,S.mark)end glow(at(33,H-1.3,0),.3,.3,26.6,S.mark)
for _,q in ipairs({-1,1})do part(at(32.6,H/2,q*16.9),1.2,H,6.4,S.accent[1],S.accent[2])end
for i=0,5 do part(at(79.6,H/2,-15+i*6),.4,H-2,.3,S.trim[1],M.Metal,{ghost=true})end
local name=part(at(79.4,10.6,0)*toTV,26,2.6,.2,0x0D0D10,M.Marble,{ghost=true})T.sign(name,Enum.NormalId.Front,"PRIVATE COLLECTION",S.mark,Enum.Font.Bodoni,2.2)
put(T,"lounge",at(74,0,15)*A(0,.6,0),1.15)put(T,"lounge",at(69,0,16.4)*A(0,.1,0),1.15)T.disc(at(71.6,.9,13.4),.25,2.4,0x17171A,M.Marble)
put(T,"tree1",at(77,0,-17),1.15)
end
for _,s in ipairs(cars)do
T.disc(at(s.x,.3,s.z),.6,s.d or 19.5,tier==6 and 0xF7F3EC or 0x18181C,M.Marble,{refl=.18})T.disc(at(s.x,.1,s.z),.22,(s.d or 19.5)+.9,S.mark,M.Neon,{ghost=true,soft=true})
T.disc(at(s.x,.62,s.z),.06,(s.d or 19.5)-1,tier>=5 and GOLD or 0x9AA2AA,M.Metal,{ghost=true,soft=true,alpha=.75})
for i=0,5 do local a=i*pi/3 glow(at(s.x+math.sin(a)*7,H-.25,s.z+math.cos(a)*7)*A(0,a,0),7.2,.18,.26,0xFFF4E2)end
local g=part(at(s.x,H-.3,s.z),.4,.2,.4,0xFFFFFF,M.Neon,{ghost=true,soft=true})T.point(g,0xFFF1DC,26,1.5)
end
elseif f.wing then
part(at(56,.03,0),47,.06,39.6,0xDCDAD6,M.Marble,{ghost=true,soft=true})
local water=part(at(60,.2,-4),26,.3,15,0x28AADC,M.Glass,{alpha=.25,ghost=true,soft=true})T.face(water,Enum.NormalId.Top,0x50C8FF,18,1.6)
for _,z in ipairs({-12,4})do part(at(60,.35,z),28,.7,1,0xEBEBE8,M.Marble)end for _,x in ipairs({46.5,73.5})do part(at(x,.35,-4),1,.7,15,0xEBEBE8,M.Marble)end
for i=-1,1 do part(at(40,.9,-4+i*5.4),5.4,.6,2.4,0xF5F5F0,M.Fabric)part(at(37.6,1.7,-4+i*5.4)*A(0,0,.6),2,.5,2.4,0xF5F5F0,M.Fabric)end
part(at(64,2,14),18,4,3,0x17181C,M.Marble,{refl=.1})part(at(64,4.15,14),18.6,.3,3.6,0x2B2E34,M.Marble)glow(at(64,.4,12.4),17,.16,.12,S.mark)
part(at(64,7,19.3),17,7.4,1,0x1A1614,M.Wood)for r=0,1 do glow(at(64,4.4+r*2.9,18.7),16,.12,.12,S.mark)for i=0,12 do T.disc(at(56.6+i*1.2,5.3+r*2.9,18.6),1.5,.46,({0x7A2E22,0x2F6B45,0xC79A3C,0xDDE6EE})[(i*3+r)%4+1],M.Glass,{ghost=true,soft=true})end end
for i=-2,2 do put(T,"stool",at(64+i*3,0,10.8)*A(0,pi,0),1.1,{free=true})end
for _,x in ipairs({44,60,74})do local g=T.disc(at(x,H-.06,2),.1,1.4,0xD8F0FF,M.Neon,{ghost=true,soft=true})T.point(g,0xCFEAFF,28,1)end
end
if gate then
local TD=Estate.TERRACE
local z0=-21.6
local zc=z0-TD/2
local deck=tier==3 and{0x6A4C38,M.WoodPlanks}or tier==4 and{0xD9CDB8,M.Limestone}or tier==5 and{0x232327,M.Slate}or{0xEDE7DC,M.Marble}
part(at(mid,-.6,zc),wide,1.2,TD,deck[1],deck[2])part(at(mid,-1.9,zc+3),wide-4,1.6,TD-8,0x4A4D52,M.Concrete)
for x=-28,x1-4,14 do part(at(x,-7.6,z0-5)*A(.62,0,0),1.2,1.2,14,0x3A3D42,M.Metal,{ghost=true})end 
local function rail(cf,w)
part(cf*C(0,1.9,0),w,3.4,.22,0xBFE0EE,M.Glass,{alpha=.72,soft=true})part(cf*C(0,3.75,0),w,.25,.4,S.trim[1]==0x58CCF6 and 0xB8C0C8 or S.trim[1],M.Metal,{ghost=true})glow(cf*C(0,.15,.25),w,.14,.14,S.mark)
part(cf*C(0,11,0),w,15,.4,0xFFFFFF,nil,{alpha=1,soft=true})
end
rail(at(mid,0,z0-TD+.3),wide)rail(at(-31.8,0,zc)*A(0,pi/2,0),TD)rail(at(x1-.2,0,zc)*A(0,-pi/2,0),TD)
local px,pw=f.wing and 42 or 18,f.wing and 46 or 22
local pz=z0-TD+9.4
part(at(px,.35,pz+6.2),pw+2,.7,1,deck[1],deck[2])for _,q in ipairs({-1,1})do part(at(px+q*(pw/2+.5),.35,pz),1,.7,13.4,deck[1],deck[2])end part(at(px,.35,pz-6.2),pw+2,.7,1,0xBFE0EE,M.Glass,{alpha=.5})
local water=part(at(px,.38,pz),pw,.5,11.6,0x2FB4E4,M.Glass,{alpha=.22,ghost=true,soft=true})T.face(water,Enum.NormalId.Top,0x4CC6FF,20,2.2)glow(at(px,.06,pz),pw,.08,11.6,0x1F8FC4,{alpha=.35})
for i=0,f.wing and 4 or 1 do local x=px-pw/2+4+i*8.6 part(at(x,.9,pz+10),2.6,.6,6,0xF7F4EC,M.Fabric)part(at(x,1.9,pz+12.4)*A(-.7,0,0),2.6,.5,2.6,0xF7F4EC,M.Fabric)part(at(x,.35,pz+10.4),2.8,.5,7,0x5B4030,M.Wood)end
local fx,fz=-20,z0-TD+13
T.disc(at(fx,.7,fz),1.4,5.6,0x2A2C30,M.Slate)T.disc(at(fx,1.42,fz),.12,4.2,0xFF8A2A,M.Neon,{ghost=true,soft=true})
local fire=part(at(fx,1.7,fz),2.4,.4,2.4,0xFFFFFF,nil,{alpha=1,ghost=true,soft=true})
local e=Instance.new("ParticleEmitter")e.Texture="rbxasset://textures/particles/fire_main.dds"e.LightEmission=1 e.Rate=26 e.Lifetime=NumberRange.new(.5,.9)e.Speed=NumberRange.new(2,4)e.Size=NumberSequence.new({NumberSequenceKeypoint.new(0,1.6),NumberSequenceKeypoint.new(1,.2)})
e.Color=ColorSequence.new(hex(0xFFC36A),hex(0xFF5A1E))e.Transparency=NumberSequence.new(.35,1)e.Parent=fire T.point(fire,0xFF9A4A,24,1.8)
for i=0,3 do local a=i*pi/2+pi/4 local q=at(fx,0,fz)*A(0,a,0)*C(0,0,7.4)T.sofa(q,7,tier>=5 and 0xEFE7D8 or 0x59626C,M.Fabric)seat(T,q*C(0,1.75,-.2))end
for _,q in ipairs({{-29.5,z0-3},{-29.5,z0-TD+3},{x1-2.5,z0-3},{gate-8,z0-2.4},{gate+8,z0-2.4}})do if not put(T,"tree2",at(q[1],0,q[2]),1.35)then T.bush(at(q[1],0,q[2]),1.2)end end
for i=0,math.floor(wide/7)do
local x=-30+i*7
if x<x1-2 then T.ball(at(x,10.4-math.abs((i%4)-2)*.5,z0-TD/2),.45,0xFFE2B0,M.Neon,{ghost=true,soft=true})if i%3==1 then local g=T.ball(at(x,10,z0-TD/2),.1,0xFFE2B0,M.Neon,{ghost=true,soft=true})T.point(g,0xFFD9A0,20,.8)end end
end
for _,x in ipairs({-30.5,mid,x1-1.5})do part(at(x,5.4,z0-TD/2),.3,10.8,.3,0x33363B,M.Metal,{ghost=true})end part(at(mid,10.9,z0-TD/2),wide-2,.06,.06,0x1A1A1C,M.Metal,{ghost=true,soft=true})
local sign=part(at(gate,12.7,gz-.3),11,1.1,.12,0x101317,M.Metal,{ghost=true})T.sign(sign,Enum.NormalId.Back,"ТЕРРАСА",0xFFFFFF)
end
end
return{model=model,door=door,leave=leave,down=down,inside=at(-1,3.5,12),byLift=at(lx,3.5,14),furnish=furnish}
end
Estate.CAR_SPOTS=CAR_SPOTS
local HALLS={
{floor={0x8D9094,M.Concrete,.04},wall={0x8F4E3A,M.Brick},ceil=0x2C2F33,frame={0x2B2E33,M.Metal},mark=0xFFC02E,light=0xFFF4E2,ground={0x6F7276,M.Concrete},text=0xFFC02E,font=Enum.Font.GothamBlack},
{floor={0x17191D,M.SmoothPlastic,.2},wall={0x1B1D22,M.Slate},ceil=0x101114,frame={0x0E0F12,M.Metal},mark=0xFF3A2E,light=0xEAF2FF,ground={0x3A3D42,M.Slate},text=0xFFFFFF,font=Enum.Font.Michroma},
{floor={0xF3EEE5,M.Marble,.14},wall={0xEDE5D6,M.Marble},ceil=0xFBF7EF,frame={GOLD,M.Metal},mark=0xFFCB66,light=0xFFF0D6,ground={0xD8CFBF,M.Limestone},text=0xFFD98A,font=Enum.Font.Bodoni},
}
local function buildHall(R,Motors,d)
local S=HALLS[d.tier]
local model=Instance.new("Model")model.Name="NYDHall_"..d.id model:SetAttribute("Dealer",d.id)
local T=tools(model)
local part,glow=T.part,T.glow
local W1,D1,H=Estate.HALL.W,Estate.HALL.D,Estate.HALL.H
local base=Estate.frame(R,d)
local function at(x,y,z)return base*C(x,y,z)end
local lux,black=d.tier==3,d.tier==2
part(at(0,.3,0),W1,.5,D1,S.floor[1],S.floor[2],{refl=S.floor[3]})
part(at(0,H+1,-4),W1+6,2,D1+14,S.ceil,black and M.Metal or M.SmoothPlastic)
part(at(0,H/2,D1/2+.5),W1,H,1,S.wall[1],S.wall[2])
for _,q in ipairs({-1,1})do
part(at(q*(W1/2+.5),H/2,D1/4),1,H,D1/2,S.wall[1],S.wall[2])
part(at(q*(W1/2+.4),H/2,-D1/4),.35,H-.6,D1/2,0xB9D4E4,M.Glass,{alpha=.7,refl=.08})
for i=0,4 do part(at(q*(W1/2+.4),H/2,-i*11.5),.7,H,.7,S.frame[1],S.frame[2])end
local w=W1/2-8
part(at(q*(8+w/2),H/2,-D1/2),w,H-.6,.35,0xB9D4E4,M.Glass,{alpha=.72,refl=.08})
for i=0,5 do part(at(q*(8+i*w/5),H/2,-D1/2),.8,H,.9,S.frame[1],S.frame[2],lux and{refl=.15}or nil)end
part(at(q*(8+w/2),.6,-D1/2),w,.8,.9,S.frame[1],S.frame[2])
end
part(at(0,H-2,-D1/2),16,4,.35,0xB9D4E4,M.Glass,{alpha=.6})part(at(0,H-4,-D1/2),16,.5,.9,S.frame[1],S.frame[2])
local stop=part(at(0,6,-D1/2),15,11,.6,0xFFFFFF,nil,{alpha=1,ghost=true,soft=true})stop:SetAttribute("CarOnly",true) 
glow(at(0,H+.1,-D1/2-10.4),W1+4,.25,.25,S.mark)glow(at(0,H+2.1,-D1/2-10.6),W1+4,.25,.25,S.mark)
local board=part(at(0,H+6,-D1/2-6),86,8,1,black and 0x0B0C0E or lux and 0x17130E or 0x23262B,M.Metal)T.sign(board,Enum.NormalId.Front,d.name,S.text,S.font,2.6)T.face(board,Enum.NormalId.Front,S.mark,26,1.4)
for _,x in ipairs({-30,30})do part(at(x,H+3,-D1/2-5),1,4,1,0x2B2E33,M.Metal)end
for _,q in ipairs({-1,1})do for i=0,2 do local x=q*(22+i*22)if lux then T.column(at(x,.5,-D1/2-9),H-.6,2.6,0xF6F1E7,M.Marble,GOLD)else part(at(x,H/2,-D1/2-9),1.6,H,1.6,S.frame[1],S.frame[2])if black then glow(at(x,H/2,-D1/2-9.9),.25,H-2,.12,S.mark)end end end end
local totem=at(-74,0,-98)
part(totem*C(0,13,0),9,26,2.4,black and 0x0E0F12 or lux and 0x17130E or 0x23262B,lux and M.Marble or M.Metal)
for _,face in ipairs({Enum.NormalId.Front,Enum.NormalId.Back,Enum.NormalId.Left,Enum.NormalId.Right})do if face==Enum.NormalId.Front or face==Enum.NormalId.Back then T.sign(part(totem*C(0,19,face==Enum.NormalId.Front and -1.3 or 1.3),8,7,.1,0x101216,M.Metal,{ghost=true}),face,string.gsub(d.name," ","\n"),S.text,S.font,2.4)end end
glow(totem*C(-4.6,13,0),.25,25,2.6,S.mark)glow(totem*C(4.6,13,0),.25,25,2.6,S.mark)
local sub=part(totem*C(0,8.5,-1.3),8,4,.1,0x101216,M.Metal,{ghost=true})T.sign(sub,Enum.NormalId.Front,"АВТО\nСАЛОН",0xFFFFFF,Enum.Font.GothamBold)
local ring=T.disc(at(0,.6,-D1/2-6),.12,8,S.mark,M.Neon,{alpha=.45,ghost=true,soft=true})T.board(ring,"🚗  "..d.name,S.text,{w=260,h=52,y=9,far=420})
part(at(0,.12,-78),12,.12,60,lux and 0x6B1020 or black and 0x1A1C20 or 0x4C5055,M.Carpet,{ghost=true,soft=true})for _,q in ipairs({-1,1})do(lux and part or glow)(at(q*6.2,.14,-78),.3,.14,60,S.mark,lux and M.Metal or nil,{ghost=true,soft=true})end
for i=0,3 do for _,q in ipairs({-1,1})do if not put(T,"tree2",at(q*11,.1,-56-i*14),1.25)then T.bush(at(q*11,0,-56-i*14),1.1)end end end
local stock=Estate.stock(Motors,d.class)
for i,x in ipairs({-42,42})do
T.disc(at(x,.6,-80),1.2,22,lux and 0xF3EEE5 or 0x1B1D21,M.Marble,{refl=.1})T.disc(at(x,.3,-80),.4,23,S.mark,M.Neon,{ghost=true,soft=true})
local m=stock[#stock-(i-1)]if m then local p=part(at(x,1.2,-80),.4,.1,.4,0,nil,{alpha=1,ghost=true,soft=true})p:SetAttribute("Car",m)p:SetAttribute("Out",true)end
end
for _,q in ipairs({-1,1})do for i=0,1 do local l=at(q*(64+i*0),0,-60-i*36)part(l*C(0,8,0),.6,16,.6,S.frame[1],S.frame[2])local g=glow(l*C(0,16,0),3,.5,1.4,S.light)T.point(g,S.light,34,1.2)end end
for i=-2,2 do glow(at(i*26,H-.4,0),.5,.2,D1-10,S.light)end
if lux then for _,q in ipairs({{-36,0},{0,-2},{36,0}})do T.chandelier(at(q[1],H-4.4,q[2]),4.6,3)end
elseif black then for i=0,5 do for j=0,2 do local c=at(-60+i*24,H-.8,-30+j*28)for k=0,5 do local a=k*pi/3 glow(c*C(math.sin(a)*5,0,math.cos(a)*5)*A(0,a,0),5.6,.16,.24,k%3==0 and S.mark or S.light)end end end
else for i=-3,3 do part(at(i*20,H-1.2,0),1,1.6,D1,0x1F2125,M.Metal,{ghost=true})end end
for _,q in ipairs({{-48,-20},{0,-24},{48,-20},{-48,22},{0,20},{48,22}})do local g=part(at(q[1],H-1,q[2]),.4,.2,.4,0xFFFFFF,M.Neon,{ghost=true,soft=true})T.point(g,S.light,46,1.35)end
local wall=part(at(0,12.6,D1/2-.3),64,5,.3,black and 0x0B0C0E or lux and 0x17130E or 0x23262B,M.Metal,{ghost=true})T.sign(wall,Enum.NormalId.Front,d.tag,S.text,S.font,2)
if lux or black then for x=-66,66,12 do part(at(x,H/2,D1/2-.15),.35,H-1,.3,S.frame[1],S.frame[2],{ghost=true})if black then glow(at(x+1,H/2,D1/2-.2),.16,H-2,.12,S.mark)end end end
if not put(T,"desk",at(0,.55,D1/2-7),1.1)then part(at(0,2.2,D1/2-7),18,3.4,3,S.frame[1],S.frame[2])end
for _,q in ipairs({-1,1})do if not put(T,lux and "sofaC"or "sofaD",at(q*(lux and 20 or 25),.55,D1/2-5.4),lux and 1.2 or .62)then T.sofa(at(q*22,.55,D1/2-4),9,0x3A3F46,M.Leather)end put(T,"tree1",at(q*12.6,.55,D1/2-3.6),1.1)end
local boards={}
for k,pos in ipairs(Estate.stands)do
local m=stock[k]
if not m then break end
local s=Motors[m]
local c=at(pos[1],.55,pos[2])
local r=22
T.disc(c*C(0,.35,0),.7,r,lux and 0xFFFFFF or black and 0x0D0E11 or 0x33363B,lux and M.Marble or M.SmoothPlastic,{refl=.16})T.disc(c*C(0,.12,0),.24,r+1.2,S.mark,M.Neon,{ghost=true,soft=true})
if lux then T.disc(c*C(0,.72,0),.06,r-1.4,GOLD,M.Metal,{ghost=true,soft=true,alpha=.7})end
local p=part(c*C(0,.7,0),.4,.1,.4,0,nil,{alpha=1,ghost=true,soft=true})p:SetAttribute("Car",m)
local front=c*C(pos[1]<0 and 9.8 or -9.8,0,-9)
part(front*C(0,1.3,0),.5,2.6,.5,S.frame[1],S.frame[2])
local b=part(front*C(0,3.1,0)*A(-.3,0,0),6.4,2.9,.25,0x0F1115,M.Metal)glow(front*C(0,1.72,-.36),6.4,.12,.12,S.mark)
T.sign(b,Enum.NormalId.Front,(s.title or s.name).." "..(s.series or "").."\n"..money(s.price).."\n"..s.kind,0xFFFFFF,Enum.Font.GothamBold)
local pr=T.prompt(b,"Купить  •  "..money(s.price),(s.title or s.name).." "..(s.series or ""),{dist=11,hold=.35})
boards[#boards+1]={part=b,prompt=pr,car=m}
end
model:SetAttribute("Parts",#model:GetDescendants())
model.Parent=workspace
return{model=model,boards=boards}
end
function Estate.server(c)
local R,Motors,Economy,PRICES,profile=c.R,c.Motors,c.Economy,c.PRICES,c.profile
local Http=game:GetService("HttpService")
local net=Instance.new("RemoteEvent")net.Name="EstateNet"net.Parent=c.store
local E={}
local flats,ready,busy={},{},{}
local function note(p,text)FIRE(c.foot,p,"note",text)end
local function owns(p,id)local pr=profile[p]return(PRICES[id]or 0)==0 or pr~=nil and pr.owned[id]==true end
local function life(p)local pr=profile[p]if not pr then return end pr.life=type(pr.life)=="table"and pr.life or{}return pr.life end
local function byId(id)for i,m in ipairs(Motors)do if m.id==id then return i,m end end end
local function share(p) 
local l=life(p)
if l then
p:SetAttribute("Paints",Http:JSONEncode(type(l.paint)=="table"and l.paint or{}))
p:SetAttribute("Home",l.home and owns(p,l.home)and flats[l.home]and l.home or "studio")p:SetAttribute("LastCar",l.car or "kanzo")
end
end
local function hold(p,cf) 
local root,h=c.rootOf(p)
if not root or not h or h.Health<=0 then return false end
root.Anchored=true root.CFrame=cf root.AssemblyLinearVelocity=Vector3.zero h.WalkSpeed=16
task.delay(6,function()if root.Parent and root.Anchored and p:GetAttribute("OnFoot")then root.Anchored=false end end)
return true
end
local function walk(p,cf) 
local root=c.rootOf(p)
if not root then return end
root.AssemblyLinearVelocity=Vector3.zero root.Anchored=true root.CFrame=cf
task.delay(.35,function()if root.Parent and p:GetAttribute("OnFoot")then root.Anchored=false end end)
end
local function bayside(id)return flats[id].park.base*C(-W/2+7,3.4,0)*A(0,-pi/2,0)end 
local function enter(p,id,where)
local f=flats[id]
if not f then return end
p:SetAttribute("NoCar",true)p:SetAttribute("InStore",false)
p:SetAttribute("InApartment",id)p:SetAttribute("InParking",where=="park"and id or false)
local cf=where=="park"and bayside(id)or f.room.inside
if p:GetAttribute("OnFoot")then walk(p,cf)
elseif hold(p,cf)then p:SetAttribute("OnFoot",true)end
end
E.enter=enter
function E.arrive(p)
if not ready[p]or not profile[p]then return end
share(p)
local id=p:GetAttribute("Home")or "studio"
for _=1,3 do
enter(p,id,"room")
task.wait(.7)
local root=c.rootOf(p)
if not p.Parent or root and root.Position.Y>-100 then break end
p:SetAttribute("OnFoot",false) 
end
end
local function away(p)p:SetAttribute("InApartment",false)p:SetAttribute("InParking",false)p:SetAttribute("InStore",false)p:SetAttribute("Studio",false)end
local function dispatch(p,i,pos,yaw)
local l=life(p)
if l then l.car=Motors[i].id c.touch(p)share(p)end
if c.hustle()then c.hustle().drop(p)end
away(p)p:SetAttribute("NoCar",false)p:SetAttribute("CarHealth",100)
c.place(p,pos,yaw)c.toCar(p)
FIRE(c.foot,p,"takecar",i,pos,yaw)
end
local ops={}
function ops.ready(p)
if ready[p]then return end
ready[p]=true
local t0=os.clock()
while p.Parent and(not profile[p]or not c.rootOf(p))and os.clock()-t0<25 do task.wait(.1)end
if p.Parent then E.arrive(p)end
end
function ops.drive(p,id)
local f=flats[p:GetAttribute("InParking")or ""]or flats[p:GetAttribute("InApartment")or ""]
local i,m=byId(id)
if not f or not(p:GetAttribute("InParking")or f.data.house)or not i or m.hidden or not owns(p,id)then return end
if not owns(p,f.id)then note(p,"ПАРКИНГ ТОЛЬКО ДЛЯ ЖИТЕЛЕЙ  •  КУПИТЕ КВАРТИРУ")return end
dispatch(p,i,f.curb,f.yaw)
end
function ops.tune(p,id)
local f=flats[p:GetAttribute("InParking")or ""]or flats[p:GetAttribute("InApartment")or ""]
local i,m=byId(id)
if not f or not(p:GetAttribute("InParking")or f.data.house)or not i or m.hidden or not owns(p,id)then return end
p:SetAttribute("Studio",f.id)
c.toCar(p)
FIRE(net,p,"studio",i)
end
function ops.back(p) 
local id=p:GetAttribute("Studio")
if type(id)~="string"or not flats[id]then return end
p:SetAttribute("Studio",false)enter(p,id,"park")
end
function ops.out(p,id) 
local f=flats[p:GetAttribute("Studio")or ""]
local i,m=byId(id)
if f and i and not m.hidden and owns(p,id)and owns(p,f.id)then dispatch(p,i,f.curb,f.yaw)end
end
function ops.look(p,id,paint,rims)
local i,m=byId(id)
local l=life(p)
if not l or not i or m.hidden or not owns(p,id)or type(paint)~="number"or type(rims)~="number"then return end
l.paint=type(l.paint)=="table"and l.paint or{}
paint=math.clamp(math.floor(paint),1,18)if paint>12 and not(c.career and c.career.mayPaint(p,paint))then paint=m.color or 1 end 
l.paint[id]={paint,math.clamp(math.floor(rims),1,3)}c.touch(p)share(p)
end
local function garage(p,id)
if p:GetAttribute("OnFoot")or p:GetAttribute("NoCar")then return end
if c.stars(p)>0 then note(p,"СНАЧАЛА ОТОРВИТЕСЬ ОТ ПОЛИЦИИ")return end
if c.hustle()and c.hustle().isHot(p)then note(p,"УГНАННУЮ МАШИНУ В ПАРКИНГ НЕ ПУСТЯТ  •  СДАЙТЕ ЕЁ СКУПЩИКУ")return end
enter(p,id,"park")
end
function ops.park(p,id)
local f=flats[id]
local at=c.carAt[p]
if f and at and owns(p,id)and(V(at.X,0,at.Z)-f.curb).Magnitude<40 then garage(p,id)end
end
function ops.home(p)garage(p,p:GetAttribute("Home")or "studio")end
SRV(net):Connect(function(p,op,a,b,d)
local fn=type(op)=="string"and ops[op]
if not fn then return end
if op=="look"then pcall(fn,p,a,b,d)return end
if busy[p]then return end
busy[p]=true
local ok,err=pcall(fn,p,a,b,d)
if not ok then warn("[NYD] estate "..op..": "..tostring(err))end
task.delay(.4,function()busy[p]=nil end)
end)
game:GetService("Players").PlayerRemoving:Connect(function(p)ready[p]=nil busy[p]=nil end)
task.spawn(function()
local list={}for _,f in ipairs(R.flats)do if f.house then list[#list+1]=f end end
while#list>0 do
task.wait(.35)
for _,p in ipairs(c.players())do
local root=c.rootOf(p)
if root and p:GetAttribute("OnFoot")and not p:GetAttribute("InParking")then
for _,f in ipairs(list)do
local now=p:GetAttribute("InApartment")
local is=Villa.inside(f,root.Position)
if is and not now then p:SetAttribute("InApartment",f.id)elseif not is and now==f.id then p:SetAttribute("InApartment",false)end
end
end
end
end
end)
for _,f in ipairs(R.flats)do
local tier=Estate.tier[f.id]or 1
PRICES[f.id]=f.price
local ok,err=pcall(function()
local rec={id=f.id,data=f,tier=tier}
rec.park=buildParking(f,tier)
if f.house then rec.room=Villa.build({tools=tools,put=put,seat=seat,money=money},f)rec.portal={door=rec.room.door,gate=f.gate}
else rec.room=buildFlat(f,tier)rec.portal=buildPortal(f,tier,f.price)end
rec.curb,rec.yaw=Estate.curb(R,rec.portal.gate)
flats[f.id]=rec
local title=f.title..(f.price>0 and "  •  "..money(f.price)or "")
local outside=c.prompt(rec.portal.door,"Войти",title,Enum.KeyCode.E)
local function near(p)local root=c.rootOf(p)return p:GetAttribute("OnFoot")and root and(root.Position-rec.portal.door.Position).Magnitude<15 end
TRIG(outside):Connect(function(p)
if not near(p)or not profile[p]then return end
if c.stars(p)>0 then note(p,"СНАЧАЛА ОТОРВИТЕСЬ ОТ ПОЛИЦИИ")return end
if owns(p,f.id)then life(p).home=f.id c.touch(p)share(p)
else note(p,"ПРОСМОТР  •  "..f.title.."  •  КУПИТЬ "..money(f.price).." — КНОПКА У "..(f.house and "КАЛИТКИ"or "ДВЕРИ НА УЛИЦЕ"))end
if f.house then walk(p,rec.room.porch)return end
p:SetAttribute("InApartment",f.id)p:SetAttribute("InParking",false)walk(p,rec.room.inside)
end)
if f.price>0 then
local buy=c.prompt(rec.portal.door,"Купить",title,Enum.KeyCode.F,1,Vector2.new(0,76))
TRIG(buy):Connect(function(p)
local pr=profile[p]
if not near(p)or not pr then return end
if pr.owned[f.id]then note(p,f.title.."  •  УЖЕ ВАША")return end
if not Economy.sure(p,f.id)then note(p,title.."  •  НАЖМИТЕ ЕЩЁ РАЗ, ЧТОБЫ КУПИТЬ")return end
local res=Economy.buy(p,f.id)
if res=="cash"then note(p,f.title.." СТОИТ "..money(f.price).."  •  НЕ ХВАТАЕТ ДЕНЕГ")
elseif res==true then life(p).home=f.id c.touch(p)share(p)note(p,f.title.."  •  КУПЛЕНО  •  ТЕПЕРЬ ВЫ ЖИВЁТЕ ЗДЕСЬ")end
end)
end
TRIG(rec.room.leave):Connect(function(p)if p:GetAttribute("InApartment")==f.id or f.house and p:GetAttribute("OnFoot")then away(p)walk(p,f.door*C(0,3.6,-7))end end)
TRIG(rec.room.down):Connect(function(p)if p:GetAttribute("InApartment")==f.id then p:SetAttribute("InParking",f.id)walk(p,bayside(f.id))end end)
TRIG(rec.park.toFlat):Connect(function(p)if p:GetAttribute("InParking")==f.id then p:SetAttribute("InParking",false)walk(p,rec.room.byLift)end end)
TRIG(rec.park.toStreet):Connect(function(p)if p:GetAttribute("InParking")==f.id then away(p)walk(p,f.door*C(0,3.6,-7))end end)
end)
if not ok then warn("[NYD] house "..f.id..": "..tostring(err))end
end
task.spawn(function()
loadKit()
for _,f in ipairs(R.flats)do
local rec=flats[f.id]
if rec then local ok,err=pcall(rec.room.furnish)if not ok then warn("[NYD] furniture "..f.id..": "..tostring(err))end rec.room.model:SetAttribute("Furnished",true)task.wait()end
end
for _,d in ipairs(R.dealers)do
local ok,err=pcall(function()
local hall=buildHall(R,Motors,d)
local curb,yaw=Estate.dealerCurb(R,d)
for _,b in ipairs(hall.boards)do
local m=Motors[b.car]
local name=(m.title or m.name).." "..(m.series or "")
TRIG(b.prompt):Connect(function(p)
local root=c.rootOf(p)
local pr=profile[p]
if not pr or not root or not p:GetAttribute("OnFoot")or(root.Position-b.part.Position).Magnitude>16 then return end
if c.stars(p)>0 then note(p,"С РОЗЫСКОМ НЕ ОБСЛУЖИВАЕМ  •  ОТОРВИТЕСЬ ОТ ПОЛИЦИИ")return end
if owns(p,m.id)then dispatch(p,b.car,curb,yaw)return end
if not Economy.sure(p,m.id)then note(p,name.."  •  "..money(m.price).."  •  НАЖМИТЕ ЕЩЁ РАЗ, ЧТОБЫ КУПИТЬ")return end
local res=Economy.buy(p,m.id)
if res==true then note(p,"КУПЛЕНО: "..name.."  •  СТОИТ В ВАШЕМ ПАРКИНГЕ  •  ЕЩЁ РАЗ — ВЫЕХАТЬ СЕЙЧАС")
elseif res=="cash"then note(p,name.." СТОИТ "..money(m.price).."  •  НЕ ХВАТАЕТ ДЕНЕГ")else note(p,"ПОКУПКА НЕ УДАЛАСЬ")end
end)
end
end)
if not ok then warn("[NYD] dealer "..d.id..": "..tostring(err))end
task.wait()
end
print("[NYD] homes and dealers are open")
end)
E.flats=flats
return E
end
function Estate.client(c)
local G,R,ui,player,input,street,Motors,flow=c.G,c.R,c.ui,c.player,c.input,c.street,c.Motors,c.flow
local palette=c.palette
local net=c.net
local Http=game:GetService("HttpService")
local E={}
local function read(name)local ok,t=pcall(function()return Http:JSONDecode(player:GetAttribute(name)or "{}")end)return ok and type(t)=="table"and t or{}end
function E.look(id)local t=read("Paints")[id]local _,m for _,q in ipairs(Motors)do if q.id==id then m=q break end end return t and t[1]or m and m.color or 1,t and t[2]or 1 end
local gates={}
for _,f in ipairs(R.flats)do local gate=Estate.gate(f)local p,yaw=Estate.curb(R,gate)gates[#gates+1]={f=f,p=p,yaw=yaw}end
E.gates=gates
local function owned(id)local s=player:GetAttribute("Owned")or ""return string.find(s,'"'..id..'"',1,true)~=nil end
local gui=Instance.new("ScreenGui")gui.Name="NYDEstate"gui.IgnoreGuiInset=true gui.ResetOnSpawn=false gui.DisplayOrder=90
gui.Parent=player:WaitForChild("PlayerGui")
local veil=Instance.new("Frame")veil.Size=UDim2.fromScale(1,1)veil.BackgroundColor3=Color3.fromRGB(6,8,11)veil.BorderSizePixel=0 veil.BackgroundTransparency=1 veil.Parent=gui
local veilText=Instance.new("TextLabel")veilText.AnchorPoint=Vector2.new(.5,.5)veilText.Position=UDim2.fromScale(.5,.5)veilText.Size=UDim2.new(.9,0,0,40)veilText.BackgroundTransparency=1
veilText.Font=Enum.Font.GothamBold veilText.TextSize=20 veilText.TextColor3=Color3.fromRGB(225,232,240)veilText.TextTransparency=1 veilText.Text=""veilText.Parent=veil
local veilTo,veilNow=0,0
function E.veil(on,text)veilTo=on and 1 or 0 if on then veilNow=1 veilText.Text=text or ""veil.BackgroundTransparency=0 veilText.TextTransparency=0 end end
function E.offer(x,z)
if player:GetAttribute("OnFoot")or G.limbo then return end
for _,g in ipairs(gates)do
if(g.p.X-x)^2+(g.p.Z-z)^2<(g.f.house and 17 or 26)^2 then
if owned(g.f.id)or g.f.price==0 then return "🅿  В ПАРКИНГ  •  "..g.f.title,function()E.veil(true,"ПАРКИНГ")task.delay(4,function()E.veil(false)end)net:FireServer("park",g.f.id)end end
return "🅿  ПАРКИНГ ТОЛЬКО ДЛЯ ЖИТЕЛЕЙ "..g.f.title
end
end
end
function E.homeGate()local id=player:GetAttribute("Home")or "studio"for _,g in ipairs(gates)do if g.f.id==id then return g end end return gates[1]end
local pressed=0
function E.home()
if(player:GetAttribute("Wanted")or 0)>0 then ui:message("СНАЧАЛА ОТОРВИТЕСЬ ОТ ПОЛИЦИИ",2.4,c.now())return end
if G.life and(G.life.race or G.life.hot)then ui:message(G.life.race and "СНАЧАЛА ЗАКОНЧИТЕ ГОНКУ"or "УГНАННУЮ МАШИНУ В ПАРКИНГ НЕ ПУСТЯТ",2.4,c.now())return end
local g=E.homeGate()
if os.clock()-pressed<5 then pressed=0 E.veil(true,g.f.title)task.delay(5,function()E.veil(false)end)net:FireServer("home")return end
pressed=os.clock()
if G.life then G.life.go({kind="home",icon="🏠",name=g.f.title,p=g.p},true)end
ui:message("МАРШРУТ ДОМОЙ  •  ЕЩЁ РАЗ — СРАЗУ ДОМОЙ",3,c.now())
end
local shown={} 
local function drop(key)local s=shown[key]if s then if s.m then s.m:Destroy()end if s.holder then s.holder:Destroy()end shown[key]=nil end end
E.shown=shown
local function show(key,i,cf,spin,paint)
local s=shown[key]
if s and s.i==i and s.paint==paint then return s end
drop(key)
if not G.trafficModel3 then return end
local m=G.trafficModel3(Motors[i].asset.."_v3",palette[paint]or 0xDDDDDD,false)
if not m then return end
s={m=m,i=i,cf=cf,spin=spin,a=0,paint=paint}shown[key]=s
m:PivotTo(cf)m.Parent=workspace
return s
end
function E.garage() 
local list={}
for i,m in ipairs(Motors)do if not m.hidden and not m.street and(m.owned or(m.price or 0)==0)then list[#list+1]=i end end
table.sort(list,function(a,b)return(Motors[a].price or 0)>(Motors[b].price or 0)end)
return list
end
local function prompts(s,cf,i)
local h=Instance.new("Part")h.Name="NYDMyCar"h.Anchored=true h.CanCollide=false h.CanTouch=false h.CanQuery=false h.Transparency=1 h.Size=V(1,1,1)h.CFrame=cf*C(0,3,-10.4)h.Parent=workspace
local m=Motors[i]
local name=(m.title or m.name).." "..(m.series or "")
local function pr(action,key,off,fn)
local q=Instance.new("ProximityPrompt")q.ActionText=action q.ObjectText=name q.HoldDuration=.2 q.MaxActivationDistance=9 q.RequiresLineOfSight=false q.KeyboardKeyCode=key q.UIOffset=off q.Exclusivity=Enum.ProximityPromptExclusivity.OneGlobally q.Parent=h
TRIG(q):Connect(fn)
end
pr("Выехать",Enum.KeyCode.E,Vector2.new(0,-38),function()E.veil(true,name)task.delay(5,function()E.veil(false)end)net:FireServer("drive",m.id)end)
pr("Тюнинг",Enum.KeyCode.F,Vector2.new(0,38),function()E.veil(true,"СТУДИЯ")task.delay(4,function()E.veil(false)end)net:FireServer("tune",m.id)end)
local d=Instance.new("Part")d.Anchored=true d.CanCollide=true d.CanQuery=false d.CanTouch=false d.Transparency=1 d.Size=V(7,4.4,17)d.CFrame=cf*C(0,2.2,0)d.Parent=h
local bb=Instance.new("BillboardGui")bb.Size=UDim2.fromOffset(200,40)bb.StudsOffset=V(0,5.2,0)bb.MaxDistance=46 bb.LightInfluence=0 bb.Parent=h
local t=Instance.new("TextLabel")t.Size=UDim2.fromScale(1,1)t.BackgroundTransparency=1 t.Font=Enum.Font.GothamBlack t.TextSize=17 t.TextColor3=Color3.new(1,1,1)t.TextStrokeTransparency=.5 t.Text=name.."\n"..m.top.." км/ч"t.Parent=bb
s.holder=h
end
local villa={slide=0} 
local big={} 
local halls={}
task.spawn(function()
for _,d in ipairs(R.dealers)do
local model=workspace:WaitForChild("NYDHall_"..d.id,90)
if model then
local t0=os.clock()
while#model:GetDescendants()<(model:GetAttribute("Parts")or 1)and os.clock()-t0<20 do task.wait(.2)end
local hall={model=model,at=model:GetPivot().Position,cars={}}
hall.at=Estate.frame(R,d).Position
for _,p in ipairs(model:GetDescendants())do
if p:IsA("BasePart")then
local car=p:GetAttribute("Car")
if car then hall.cars[#hall.cars+1]={i=car,cf=C(p.Position+V(0,.06,0)),key=d.id..#hall.cars}end
if R.space and(p.CanCollide or p:GetAttribute("CarOnly"))then
if p:IsA("Part")and p.Shape==Enum.PartType.Cylinder then
if p.Size.X<1.4 and p.Size.X>.5 and p.Size.Y>15 then R.space.add(C(p.Position),V(p.Size.Y*.74,p.Size.X+1.2,p.Size.Y*.74),M.Concrete)end
else R.space.add(p.CFrame,p.Size,M.Concrete)end
end
end
end
halls[#halls+1]=hall
big[#big+1]={m=model,kind="hall",id=d.id,at=hall.at,on=true}
end
end
end)
E.halls=halls
local function wanted()
local want={}
local _,root=c.character()
local pos=street.on and root and root.Position or V(c.car().x,0,c.car().z)
local room=player:GetAttribute("InApartment")
local park=player:GetAttribute("InParking")
local budget=({5,8,12,18})[G.quality]or 12
if park and street.on then
for _,f in ipairs(R.flats)do
if f.id==park then
local tier=Estate.tier[f.id]or 1
local list=E.garage()
local all={}
for k,i in ipairs(list)do if k<=16 then local cf=Estate.room(f)*Estate.bay(k)*C(0,Estate.PARK[tier].rise+.02,0)all[#all+1]={key="bay"..k,i=i,cf=cf,mine=true,d=(cf.Position-pos).Magnitude}end end
table.sort(all,function(a,b)return a.d<b.d end)
for k,w in ipairs(all)do if k<=budget then want[w.key]=w end end
end
end
elseif room and street.on then
for _,f in ipairs(R.flats)do
local spots=f.id==room and Estate.CAR_SPOTS[f.id]
if spots and not f.house then
local list=E.garage()
for k,s in ipairs(spots)do local i=list[(k-1)%math.max(1,#list)+1]if i and(k<=#list)then want["sky"..k]={i=i,cf=f.base*C(s.x,.64,s.z)*A(0,.6+k,0),spin=true,mine=true}end end
end
end
else
for _,h in ipairs(halls)do
local d=V(h.at.X-pos.X,0,h.at.Z-pos.Z).Magnitude
if d<(G.quality<=2 and 170 or 300)then for k,s in ipairs(h.cars)do if k<=budget then want[s.key]={i=s.i,cf=s.cf,spin=d<95 and street.on}end end end
end
end
if villa.at and not park and(villa.at-pos).Magnitude<(G.quality<=2 and 230 or 420)then
local mine=owned("beach")
local list=mine and E.garage()or villa.demo
if not list then list={}for _,id in ipairs({"spectra","serafina"})do for i,m in ipairs(Motors)do if m.id==id then list[#list+1]=i end end end villa.demo=list end
for k,s in ipairs(Villa.spots)do if list[k]then want[(mine and "villa"or "guest")..k]={i=list[k],cf=villa.f.base*C(s.x,s.y+.1,s.z)*A(0,s.a,0),mine=mine}end end
end
return want
end
local function sight(only)
local _,root=c.character()
local pos=street.on and root and root.Position or V(c.car().x,c.car().y or 0,c.car().z)
local room,park=player:GetAttribute("InApartment"),player:GetAttribute("InParking")
local far=G.quality<=2 and 620 or 1000
for _,b in ipairs(big)do
local must=b.kind=="park"and park==b.id or b.kind=="room"and room==b.id
local want=E.keep or must or b.kind~="park"and(b.at-pos).Magnitude<far+(b.far or 0)+(b.on and 60 or 0)
if want~=b.on and(must or not only)then b.on=want b.m.Parent=want and workspace or nil end
end
end
E.sight=sight
local function gateState()
if not villa.block then return end
local mine=owned("beach")
if villa.mine==mine then return end
villa.mine=mine
villa.block.CanCollide=not mine
if R.space then if mine then R.space.clear(villa.list or{})villa.list=nil else villa.list={}R.space.add(villa.block.CFrame,villa.block.Size,M.Concrete,nil,villa.list)end end
end
task.spawn(function()
local f for _,q in ipairs(R.flats)do if q.house then f=q end end
local model=f and workspace:WaitForChild("NYDApartment_"..f.id,90)
if not model then return end
local t0=os.clock()
while not model:GetAttribute("Furnished")and os.clock()-t0<60 do task.wait(.5)end
task.wait(.5)
for _,p in ipairs(model:GetDescendants())do if p:IsA("BasePart")and p:GetAttribute("Drive")and R.space then R.space.add(p.CFrame,p.Size,p.Material==M.Grass and M.Grass or M.Concrete)end end
local gate=model:FindFirstChild("Gate")
villa.parts={}if gate then for _,p in ipairs(gate:GetChildren())do if p:IsA("BasePart")then villa.parts[#villa.parts+1]={p,p.CFrame}end end end
villa.f=f villa.at=f.mid.Position villa.block=model:FindFirstChild("GateBlock",true)villa.gate=villa.block and villa.block.Position
gateState()
end)
E.villa=villa
task.spawn(function()
for _,f in ipairs(R.flats)do
local room=workspace:WaitForChild("NYDApartment_"..f.id,60)
local t0=os.clock()
while room and not room:GetAttribute("Furnished")and os.clock()-t0<40 do task.wait(.5)end
task.wait(1)
if room then big[#big+1]={m=room,kind="room",id=f.id,at=(f.house and f.mid or f.base).Position,far=f.house and 500 or 0,on=true}end
local park=workspace:WaitForChild("NYDParking_"..f.id,20)
if park then big[#big+1]={m=park,kind="park",id=f.id,at=Estate.room(f).Position,on=true}end
end
end)
local nextLook,refresh=0,true
for _,name in ipairs({"InParking","InApartment","Owned","Paints"})do player:GetAttributeChangedSignal(name):Connect(function()sight(true)refresh=true end)end
function E.tick(dt)
if veilNow~=veilTo then
veilNow=veilTo>veilNow and 1 or math.max(0,veilNow-dt*2.6)
veil.BackgroundTransparency=1-veilNow veilText.TextTransparency=1-veilNow
end
local now=os.clock()
if refresh or now>nextLook then
refresh=false nextLook=now+.5
gateState()
if G.placeCash then G.placeCash()end
sight()
local want=wanted()
for key,s in pairs(shown)do if not want[key]then drop(key)end end
local made=0
for key,w in pairs(want)do
if shown[key]then shown[key].spin=w.spin end
if not shown[key]or shown[key].i~=w.i or w.mine and shown[key].paint~=(E.look(Motors[w.i].id))then
if made<2 then
made+=1
local paint=w.mine and(E.look(Motors[w.i].id))or Motors[w.i].color or 1
local s=show(key,w.i,w.cf,w.spin,paint)
if s and(string.sub(key,1,3)=="bay"or string.sub(key,1,5)=="villa")then prompts(s,w.cf,w.i)end
else refresh=true end
end
end
end
if villa.parts then 
local _,root=c.character()
local pos=street.on and root and root.Position or V(c.car().x,0,c.car().z)
local near=villa.mine and(V(pos.X,0,pos.Z)-V(villa.gate.X,0,villa.gate.Z)).Magnitude<62
local goal=near and 1 or 0
if villa.slide~=goal then
villa.slide=goal>villa.slide and math.min(1,villa.slide+dt*.9)or math.max(0,villa.slide-dt*.6)
local k=villa.slide*villa.slide*(3-2*villa.slide)
for _,q in ipairs(villa.parts)do q[1].CFrame=q[2]+V(0,0,-25.4*k)end
end
end
for key,s in pairs(shown)do
if s.spin and(G.quality>=2)then s.a+=dt*.22 s.m:PivotTo(s.cf*A(0,s.a,0))end
end
end
net.OnClientEvent:Connect(function(op,a)if op=="studio"then c.studio(a)end end)
local lastRoom=player:GetAttribute("InApartment")
player:GetAttributeChangedSignal("InApartment"):Connect(function()
local room=player:GetAttribute("InApartment")
local through=(room=="beach"or not room)and(lastRoom=="beach"or not lastRoom) 
lastRoom=room
if street.on and not through then E.veil(true,"")E.veil(false)end
end)
player:GetAttributeChangedSignal("InParking"):Connect(function()if street.on then E.veil(true,"")E.veil(false)end end)
function E.settings()
if E.panel then E.panel:Destroy()E.panel=nil street.menu=false return end
if street.on then street.menu=true street.clearInput()end
local cam=_G.NYDCAM().ViewportSize
local rows=c.options()local tall=76+math.ceil(#rows/2)*54
local f=math.clamp(math.min(cam.X/450,cam.Y/(tall+20)),.5,1.25)
local root=Instance.new("TextButton")root.Text=""root.AutoButtonColor=false root.Size=UDim2.fromScale(1,1)root.BackgroundColor3=Color3.new()root.BackgroundTransparency=.45 root.Parent=gui E.panel=root
local box=Instance.new("Frame")box.AnchorPoint=Vector2.new(.5,.5)box.Position=UDim2.fromScale(.5,.5)box.Size=UDim2.fromOffset(430,tall)box.BackgroundColor3=Color3.fromRGB(14,19,26)box.BorderSizePixel=0 box.Active=true box.Parent=root
local u=Instance.new("UICorner")u.CornerRadius=UDim.new(0,18)u.Parent=box local sc=Instance.new("UIScale")sc.Scale=f sc.Parent=box
local function text(x,y,w,h,msg,size,color)local t=Instance.new("TextLabel")t.BackgroundTransparency=1 t.Position=UDim2.fromOffset(x,y)t.Size=UDim2.fromOffset(w,h)t.Font=Enum.Font.GothamBlack t.TextSize=size t.TextColor3=color or Color3.new(1,1,1)t.TextXAlignment=Enum.TextXAlignment.Left t.Text=msg t.Parent=box return t end
text(22,14,300,34,"НАСТРОЙКИ",21)
local function btn(x,y,w,h,msg,fn)local b=Instance.new("TextButton")b.Position=UDim2.fromOffset(x,y)b.Size=UDim2.fromOffset(w,h)b.BackgroundColor3=Color3.fromRGB(34,44,57)b.BorderSizePixel=0 b.Font=Enum.Font.GothamBold b.TextSize=13 b.TextColor3=Color3.fromRGB(232,240,248)b.Text=msg b.Parent=box local r=Instance.new("UICorner")r.CornerRadius=UDim.new(0,11)r.Parent=b b.Activated:Connect(function()fn(b)end)return b end
btn(376,14,38,34,"✕",E.settings)
for k,o in ipairs(rows)do
local b=btn(22+(k-1)%2*197,62+math.floor((k-1)/2)*54,189,46,o.text(),function(b)o.act()b.Text=o.text()end)
end
root.Activated:Connect(E.settings)
end
G.estate=E
return E
end
return Estate

end)() end
MODS.Radio=function(game,script,require) return (function()

local Radio={}
Radio.stations={
{id="phonk",name="PHONK",sub="ночь, дрифт, бас",color=0xE0304A,t={85735197482652,139266399633943,76283967091256,134434412138800,129098116998483,139904111224548}},
{id="wave",name="RETROWAVE",sub="неон и синтезаторы",color=0xC44BE0,t={140486290054589,136737694222129,138826080188438,70551940079407,133998356068434,131436821410072,85257679149442}},
{id="hiphop",name="HIP-HOP",sub="биты Нью-Йорка",color=0xE09A2B,t={9043887091,9047105533,9047104571,9047105108,130573920128257,83025688214147,128563409090413,9043888626}},
{id="house",name="HOUSE",sub="клуб до утра",color=0x2BA8E0,t={122920514853213,125586394550795,91933639695889,128285936198049,137929086677171,1836042433}},
{id="dnb",name="DRUM & BASS",sub="для погони",color=0x35C46A,t={9044545570,134324160901088,128760779305846,133054925243074,96748526831015}},
{id="rock",name="ROCK",sub="гитары на полную",color=0xD9582B,t={1842801942,9047437911,1842948977,122427267270008,1839638511}},
{id="lofi",name="LO-FI",sub="спокойная поездка",color=0x6E8CE0,t={123516194124949,140653696800228,104397245316246,140627598377770,9046863253,137567984065219}},
{id="jazz",name="JAZZ",sub="вечер на Бродвее",color=0xC9A24A,t={135242814447458,105647451905847,112264709514001,1845341094,140349625136896}},
}
local MAXFAV=30
function Radio.server(c)
local AssetService=game:GetService("AssetService")
local rf=Instance.new("RemoteFunction")rf.Name="RadioNet"
local cache,order,last,global={},{},{},0
local function mine(p)
local pr=c.profile[p]
if not pr then return end
pr.life=type(pr.life)=="table"and pr.life or{}
local m=pr.life.music
if type(m)~="table"then m={}pr.life.music=m end
return m
end
local function clean(s)return type(s)=="string"and s:gsub("[%c]"," "):sub(1,60)or ""end
local function search(q)
local key=q:lower()
if cache[key]then return cache[key]end
local wait_=global-os.clock()
global=math.max(global,os.clock())+.7
if wait_>4 then return "busy"end
if wait_>0 then task.wait(wait_)end
local ok,list=pcall(function()
local ask=Instance.new("AudioSearchParams")
ask.SearchKeyword=q
pcall(function()ask.AudioSubType=Enum.AudioSubType.Music end)
pcall(function()ask.MinDuration=45 end)
local out={}
for _,t in ipairs(AssetService:SearchAudioAsync(ask):GetCurrentPage())do
if#out<24 and tonumber(t.Id)then out[#out+1]={tonumber(t.Id),clean(t.Title),clean(t.Artist),math.floor(tonumber(t.Duration)or 0)}end
end
return out
end)
if not ok then warn("[NYD] music search: "..tostring(list))return "error"end
cache[key]=list order[#order+1]=key
if#order>150 then cache[table.remove(order,1)]=nil end
return list
end
invokes[rf.Name]=function(p,op,a,b,d)
if op=="get"then return mine(p)or{}
elseif op=="search"and type(a)=="string"then
a=a:gsub("^%s+",""):gsub("%s+$",""):sub(1,50)
if#a<2 then return{}end
if os.clock()-(last[p]or 0)<1 then return "busy"end
last[p]=os.clock()
return search(a)
elseif op=="fav"and type(a)=="number"and a==a and a>0 and a<1e16 then
local m=mine(p)
if not m then return{}end
for i,t in ipairs(m)do if t[1]==a then table.remove(m,i)c.touch(p)return m end end
if#m<MAXFAV then table.insert(m,1,{math.floor(a),clean(b),clean(d)})c.touch(p)end
return m
end
end
game:GetService("Players").PlayerRemoving:Connect(function(p)last[p]=nil end)
rf.Parent=c.store
end
function Radio.client(c)
local G,ui,player,net=c.G,c.ui,c.player,c.net
local input=game:GetService("UserInputService")
local SoundService=game:GetService("SoundService")
local M={volume=.55,on=false,fav={},results={}}
local function rgb(h)return Color3.fromRGB(math.floor(h/65536)%256,math.floor(h/256)%256,h%256)end
local sound=Instance.new("Sound")sound.Name="NYDRadio"sound.Volume=0 sound.Parent=SoundService
local bass=Instance.new("EqualizerSoundEffect")bass.LowGain=2 bass.MidGain=-1 bass.HighGain=0 bass.Parent=sound
local list,place,station,now_={},0,nil,nil 
local started,failed=0,0
local names={}
local info
local function title(id)
if names[id]then return names[id][1],names[id][2]end
names[id]={"",""}
task.spawn(function()
local ok,t=pcall(function()return game:GetService("MarketplaceService"):GetProductInfo(id,Enum.InfoType.Asset)end)
if ok and t then names[id]={t.Name or "",""}if info then info()end end
end)
return "",""
end
local function start(t)
now_=t
sound:Stop()
sound.SoundId="rbxassetid://"..string.format("%d",t[1])sound.TimePosition=0
started=os.clock()M.on=true
if t[2]==""or not t[2]then title(t[1])end
sound:Play()
if info then info()end
end
local function step(d)
if#list==0 then return end
place=(place-1+(d or 1))%#list+1
start(list[place])
end
function M.tune(s)
station=s list={}
for _,id in ipairs(s.t)do list[#list+1]={id}end
for i=#list,2,-1 do local j=math.random(i)list[i],list[j]=list[j],list[i]end
failed=0 place=0 step(1)
end
function M.play(queue,i)station=nil list=queue failed=0 place=i start(queue[i])end
function M.pause()if not now_ then M.tune(Radio.stations[1])return end M.on=not M.on if M.on then sound:Resume()if not sound.IsPlaying then sound:Play()end else sound:Pause()end if info then info()end end
function M.next(d)if#list==0 then M.tune(Radio.stations[1])else step(d)end end
sound.Ended:Connect(function()if M.on then step(1)end end)
local gui=Instance.new("ScreenGui")gui.Name="NYDRadio"gui.IgnoreGuiInset=true gui.ResetOnSpawn=false gui.DisplayOrder=32 gui.Parent=player:WaitForChild("PlayerGui")
local low=gui:Clone()low.Name="NYDRadioLine"low.DisplayOrder=4 low.Parent=gui.Parent 
local root=Instance.new("Frame")root.BackgroundTransparency=1 root.Size=UDim2.fromScale(1,1)root.Parent=gui
local scale=Instance.new("UIScale")scale.Parent=root
local base=root:Clone()base.Parent=low
local ink,line,paper,dim=0x0E1319,0x26303C,0xF1F5FB,0x93A4B5
local function box(p,x,y,w,h,color,alpha,r,class)
local f=Instance.new(class or "Frame")f.Position=UDim2.fromOffset(x,y)f.Size=UDim2.fromOffset(w,h)f.BackgroundColor3=rgb(color)f.BackgroundTransparency=alpha or 0 f.BorderSizePixel=0
if r then local q=Instance.new("UICorner")q.CornerRadius=UDim.new(0,r)q.Parent=f end
f.Parent=p return f
end
local function text(p,x,y,w,h,msg,size,color,align,font)
local t=Instance.new("TextLabel")t.BackgroundTransparency=1 t.Position=UDim2.fromOffset(x,y)t.Size=UDim2.fromOffset(w,h)t.Font=font or Enum.Font.GothamBold t.TextSize=size t.TextColor3=rgb(color or paper)
t.TextXAlignment=align or Enum.TextXAlignment.Left t.TextTruncate=Enum.TextTruncate.AtEnd t.Text=msg t.Parent=p return t
end
local function button(p,x,y,w,h,msg,size,color,tint,fn)
local b=box(p,x,y,w,h,color,0,11,"TextButton")b.Font=Enum.Font.GothamBold b.TextSize=size b.TextColor3=rgb(tint or paper)b.Text=msg b.TextTruncate=Enum.TextTruncate.AtEnd b.Selectable=false b.Activated:Connect(fn)return b
end
local chip=box(base,0,0,214,42,ink,.22,12,"TextButton")chip.Text=""chip.AutoButtonColor=false chip.Visible=false
local chipBar=box(chip,0,8,3,26,0xE0304A,0,2)
local chipName=text(chip,12,4,196,18,"",13)local chipSub=text(chip,12,21,196,16,"",11,dim)
local panel,tab,body=nil,"radio",nil
local W,H=470,436
local nowName,nowSub,playBtn,volBars
local function current()
if not now_ then return "Музыка выключена","выберите станцию или свой трек"end
local a,b=now_[2],now_[3]
if not a or a==""then a,b=title(now_[1])end
return a~=""and a or "Трек "..string.format("%d",now_[1]),(station and station.name or "AUX")..((b and b~="")and "  •  "..b or "")
end
function info()
local a,b=current()
chipName.Text="♪  "..a chipSub.Text=b chipBar.BackgroundColor3=rgb(station and station.color or 0x4FD2FF)
if panel then
nowName.Text=a nowSub.Text=b playBtn.Text=M.on and "❚❚"or "▶"
for i,q in ipairs(volBars)do q.BackgroundColor3=rgb(i<=math.floor(M.volume*10+.5)and 0x4FD2FF or line)end
end
end
local function starred(id)for _,t in ipairs(M.fav)do if t[1]==id then return true end end return false end
local draw
local function rows(at,queue,empty)
local sc=box(body,0,at,W-32,H-190-at,ink,1,nil,"ScrollingFrame")sc.ScrollBarThickness=4 sc.CanvasSize=UDim2.fromOffset(0,#queue*48)sc.ScrollingDirection=Enum.ScrollingDirection.Y
if#queue==0 then local t=text(sc,6,14,W-60,90,empty,14,dim)t.TextWrapped=true t.TextYAlignment=Enum.TextYAlignment.Top t.Font=Enum.Font.Gotham end
for i,t in ipairs(queue)do
local on=now_ and now_[1]==t[1]
local r=button(sc,2,(i-1)*48,W-94,43,"",14,on and 0x1E3A4A or line,paper,function()M.play(queue,i)draw()end)
text(r,12,4,W-124,20,t[2]~=""and t[2]or "Трек "..string.format("%d",t[1]),14)
text(r,12,22,W-124,17,(t[3]or "")..(t[4]and t[4]>0 and string.format("   %d:%02d",t[4]//60,t[4]%60)or ""),12,dim)
button(sc,W-86,(i-1)*48,44,43,starred(t[1])and "★"or "☆",20,line,starred(t[1])and 0xFFD24A or dim,function()
task.spawn(function()local ok,m=pcall(function()return net:InvokeServer("fav",t[1],t[2],t[3])end)if ok and type(m)=="table"then M.fav=m if panel then draw()end end end)
end)
end
end
local query,state="",""
local function find(q)
query=q
local id=tonumber(q:match("^%s*(%d+)%s*$")or q:match("rbxassetid://(%d+)")or q:match("/(%d%d%d%d%d%d+)"))
if id and id>1e5 then M.play({{id}},1)state=""draw()return end
state="ИЩУ…"M.results={}draw()
task.spawn(function()
local ok,r=pcall(function()return net:InvokeServer("search",q)end)
state=(not ok or r=="error")and "Поиск сейчас не отвечает. Попробуйте ещё раз"or r=="busy"and "Слишком часто. Подождите секунду"or(type(r)~="table"or#r==0)and "Ничего не нашлось. Попробуйте на английском"or ""
M.results=type(r)=="table"and r or{}
if panel then draw()end
end)
end
function draw()
if not panel then return end
if body then body:Destroy()end
for id,b in pairs(M.tabs)do b.BackgroundColor3=rgb(id==tab and 0x4FD2FF or line)b.TextColor3=rgb(id==tab and ink or paper)end
body=box(panel,16,104,W-32,H-190,ink,1)
if tab=="radio"then
for i,s in ipairs(Radio.stations)do
local w=(W-32-10)/2
local on=station==s and M.on
local b=button(body,(i-1)%2*(w+10),math.floor((i-1)/2)*65,w,58,"",15,on and 0x1E3A4A or line,paper,function()M.tune(s)draw()end)
box(b,10,12,5,34,s.color,0,3)text(b,26,9,w-34,22,s.name,16,paper,nil,Enum.Font.GothamBlack)text(b,26,30,w-34,18,s.sub,12,dim)
end
elseif tab=="aux"then
local q=box(body,0,0,W-32-104,42,line,0,11,"TextBox")q.Font=Enum.Font.GothamBold q.TextSize=14 q.TextColor3=rgb(paper)q.PlaceholderText="Название, исполнитель или номер (ID)"q.PlaceholderColor3=rgb(dim)q.Text=query q.ClearTextOnFocus=false q.TextXAlignment=Enum.TextXAlignment.Left q.TextTruncate=Enum.TextTruncate.AtEnd
local pad=Instance.new("UIPadding")pad.PaddingLeft=UDim.new(0,12)pad.PaddingRight=UDim.new(0,8)pad.Parent=q
q.FocusLost:Connect(function(enter)if enter and#q.Text>1 then find(q.Text)end end)
button(body,W-32-96,0,96,42,"НАЙТИ",14,0x4FD2FF,ink,function()if#q.Text>1 then find(q.Text)end end)
rows(50,M.results,state~=""and state or "Здесь вся музыка, которую Roblox разрешает включать в играх: найдите трек по названию или вставьте его номер.\n\nBLUETOOTH: музыку из своего плеера просто включите на телефоне, а радио здесь поставьте на паузу.")
else rows(0,M.fav,"Отметьте трек звёздочкой, и он останется здесь насовсем.")end
info()
end
function M.close()if panel then panel:Destroy()panel,body=nil,nil end end
function M.toggle()
if panel then M.close()return end
panel=box(root,0,0,W,H,ink,.04,20)panel.Active=true
text(panel,18,12,200,28,"МУЗЫКА",20,paper,nil,Enum.Font.GothamBlack)
button(panel,W-54,10,40,34,"✕",16,line,paper,M.close)
M.tabs={}
for i,t in ipairs({{"radio","РАДИО"},{"aux","AUX / BLUETOOTH"},{"fav","★ МОИ"}})do M.tabs[t[1]]=button(panel,16+({0,112,284})[i],54,({104,164,154})[i],40,t[2],14,line,paper,function()tab=t[1]draw()end)end
local y=H-78
box(panel,16,y-6,W-32,1,0x33404F)
nowName=text(panel,18,y,190,22,"",15)nowSub=text(panel,18,y+22,190,18,"",12,dim)
button(panel,212,y+2,38,40,"⏮",15,line,paper,function()M.next(-1)draw()end)playBtn=button(panel,255,y+2,46,40,"▶",16,0x4FD2FF,ink,function()M.pause()end)button(panel,306,y+2,38,40,"⏭",15,line,paper,function()M.next(1)draw()end)
button(panel,352,y+2,28,40,"–",18,line,paper,function()M.volume=math.max(0,M.volume-.1)info()end)button(panel,W-44,y+2,28,40,"+",18,line,paper,function()M.volume=math.min(1,M.volume+.1)info()end)
volBars={}for i=1,10 do volBars[i]=box(panel,384+(i-1)*4,y+30-i*2,2.6,4+i*2,line,0,1)end
M.layout()draw()
if not M.loaded then M.loaded=true task.spawn(function()local ok,m=pcall(function()return net:InvokeServer("get")end)if ok and type(m)=="table"then M.fav=m if panel then draw()end end end)end
end
function M.layout()
local w,h,f=ui.width,ui.height,ui.scale
scale.Scale=f root.Size=UDim2.fromOffset(w,h)base.UIScale.Scale=f base.Size=root.Size
local vert=ui.portrait
local touch=input.TouchEnabled
chip.AnchorPoint=Vector2.new(0,touch and 0 or 1)
chip.Position=UDim2.fromOffset(27,G.chipY or(touch and(vert and h-437 or math.max(93,61/f))+220 or h-250))
if panel then panel.Position=UDim2.fromOffset((w-W)/2,math.max(20,(h-H)*(vert and .3 or .45)))end
end
local lw,lh
function M.tick(dt)
if ui.width~=lw or ui.height~=lh or G.chipY~=M.y then lw,lh,M.y=ui.width,ui.height,G.chipY M.layout()end
local garage,visiting=c.state()
local inCar=not garage and not visiting and not G.limbo and not player:GetAttribute("OnFoot")
if panel and not inCar then M.close()end
chip.Visible=inCar and now_~=nil and M.on and not panel
local goal=M.on and inCar and M.volume*.9 or 0
sound.Volume+=(goal-sound.Volume)*math.min(1,dt*4)
if M.on and now_ then
if not inCar and sound.IsPlaying and sound.Volume<.02 then sound:Pause()
elseif inCar and not sound.IsPlaying and sound.IsLoaded and sound.TimePosition<sound.TimeLength-1 and os.clock()-started>1.5 then sound:Resume()end
if inCar and not sound.IsLoaded and os.clock()-started>9 then
failed+=1 started=os.clock()
if failed>=math.max(1,math.min(#list,4))then M.on=false ui:message(station and "РАДИО НЕ ОТВЕЧАЕТ"or "ЭТОТ ТРЕК ЗАКРЫТ ДЛЯ ИГР ROBLOX",3,c.now())if panel then draw()end
else step(1)if panel then draw()end end
elseif sound.IsLoaded then failed=0 end
end
end
chip.Activated:Connect(function()M.toggle()end)
M.sound=sound
M.find=find
M.state=function()return{title=now_ and now_[1],on=M.on,station=station and station.id,loaded=sound.IsLoaded,playing=sound.IsPlaying,results=#M.results,state=state,fav=#M.fav,tab=tab}end
M.setTab=function(t)tab=t draw()end
G.radio=M
return M
end
return Radio

end)() end
MODS.Arms=function(game,script,require) return (function()

local Arms={}
local V3,V2,CF,CA=Vector3.new,Vector2.new,CFrame.new,CFrame.Angles
local clamp,floor,abs,min,max,sin,cos,exp,pi=math.clamp,math.floor,math.abs,math.min,math.max,math.sin,math.cos,math.exp,math.pi
Arms.ORDER={"pistol","makarov","m1911","prism","snub","taser","smg","thompson","shotgun","saiga","rifle","ak","tigr","polar","belt","grenade","tube","six","rocket","baton","chainsaw"}
Arms.SLOT={pistol=1,makarov=1,m1911=1,prism=1,snub=1,taser=1,smg=2,thompson=2,rifle=2,ak=2,shotgun=3,saiga=3,tigr=4,polar=4,belt=4,grenade=5,tube=5,six=5,rocket=5,baton=6,chainsaw=6}
Arms.WALK,Arms.RUN,Arms.SPRINT,Arms.AIM,Arms.CROUCH=16,15,23,9,8
function Arms.cone(spread,pellets,ads,speed,crouch,bloom,hip)
if hip and not ads then spread=hip end 
if(pellets or 1)>1 then return spread*(ads and .8 or 1)*(1+.12*min((speed or 0)/16,1.4))end
local move=min((speed or 0)/16,1.5)*max(spread,.006)*(ads and .3 or .9)
return(spread*(ads and .45 or 1.15)*(1+(bloom or 0)*(ads and .7 or 1.3))+move)*(crouch and .75 or 1)
end
function Arms.bloom(b,dt,shots)return clamp((b or 0)*exp(-(dt or 0)*5.5)+(shots or 0)*.15,0,1)end
Arms.FADE={shotgun={24,.3},saiga={22,.3},smg={70,.62},thompson={70,.62},pistol={80,.6},makarov={70,.6},m1911={85,.62},prism={95,.62},snub={90,.65},rifle={160,.74},ak={150,.74},belt={170,.76},tigr={500,.9},polar={700,.92}}
function Arms.fade(kind,range,d)
local f=Arms.FADE[kind]
if not f or d<=f[1]then return 1 end
return 1-(1-f[2])*clamp((d-f[1])/max(1,(range or 300)-f[1]),0,1)
end
function Arms.recoil(kick,n)return kick*(n<=3 and 1 or n<=8 and .72 or .42),kick*.55*sin(n*.85+.6)*(n>2 and 1 or .3)end
function Arms.client(c)
local G,R,ui,player,input,street,flow=c.G,c.R,c.ui,c.player,c.input,c.street,c.flow
local run,Peds,ny,scene,remote=c.run,c.Peds,c.ny,c.scene,c.remote
local character,camera=c.character,c.camera
local Players=game:GetService("Players")
local tweens=game:GetService("TweenService")
local Debris=game:GetService("Debris")
local gate=workspace
local A={mode=input.TouchEnabled and "touch"or "mouse",touches={},rect={},fx={}}
local set={look=3,aim=3,assist=1,left=1}
A.set=set
local STEP={.55,.78,1,1.3,1.7}
local P={dark=0x090D13,panel=0x141A22,glass=0x2A313C,fg=0xF5FAFC,sub=0xABBDCD,amber=0xFEAC45,red=0xFF4E3E,green=0x86E58C,blue=0x62A8FF}
local function rgb(n)return G.color(n)end
local function clockS()return workspace:GetServerTimeNow()end
local S={ads=0,pr=0,yr=0,burst=0,bloom=0,want=0,raise=0,sprint=false,crouch=false,block=0,run=0,kick=0,hurt=0,shown=nil,shownAt=0,marker=0,fovKick=0,speed=0}
A.state=S
street.pitch,street.yaw,street.ads=street.pitch or 0,street.yaw or 0,0
local function put(o,k,v)if o[k]~=v then o[k]=v end end
local function money(n)return "$"..tostring(floor(n)):reverse():gsub("(%d%d%d)","%1 "):reverse():gsub("^ ","")end
local function frame(parent,x,y,w,h,color,alpha,round,class)
local f=Instance.new(class or "Frame")
f.BorderSizePixel=0 f.Position=UDim2.fromOffset(x,y)f.Size=UDim2.fromOffset(w,h)
f.BackgroundColor3=rgb(color or P.dark)f.BackgroundTransparency=alpha or 0
if round then local u=Instance.new("UICorner")u.CornerRadius=round>=999 and UDim.new(.5,0)or UDim.new(0,round)u.Parent=f end
f.Parent=parent
return f
end
local function mid(f)f.AnchorPoint=V2(.5,.5)return f end
local function edge(f,color,thick,alpha)
local s=Instance.new("UIStroke")s.Color=rgb(color)s.Thickness=thick or 1.5 s.Transparency=alpha or .7 s.ApplyStrokeMode=Enum.ApplyStrokeMode.Border s.Parent=f
return s
end
local function text(parent,x,y,w,h,msg,size,color,align,heavy)
local t=frame(parent,x,y,w,h,P.dark,1,nil,"TextLabel")
t.Font=heavy and Enum.Font.GothamBlack or Enum.Font.GothamBold t.Text=msg t.TextSize=size t.TextColor3=rgb(color or P.fg)
t.TextXAlignment=align or Enum.TextXAlignment.Left
return t
end
local LEFT,MID,RIGHT=Enum.TextXAlignment.Left,Enum.TextXAlignment.Center,Enum.TextXAlignment.Right
local function pool(n,make)
local p={i=0,list={}}
function p.take()p.i=p.i%n+1 local o=p.list[p.i]if not o then o=make()p.list[p.i]=o end return o end
return p
end
function A.arsenal()
local list={}
for _,holder in ipairs({player.Character or false,player:FindFirstChild("Backpack")or false})do
if holder then for _,t in ipairs(holder:GetChildren())do if t:IsA("Tool")and t:GetAttribute("Kind")then list[t:GetAttribute("Kind")]=t end end end
end
return list
end
function A.held()
local ch=player.Character
local t=ch and ch:FindFirstChildWhichIsA("Tool")
return t and t:GetAttribute("Kind")and t or nil
end
local function closed()return not street.on or street.menu or player:GetAttribute("InStore")or player:GetAttribute("InApartment")end
A.closed=closed
function A.equip(kind) 
if closed()then return end
local _,_,h=character()
if not h or h.Health<=0 then return end
local now=A.held()local was=now and now:GetAttribute("Kind")
if was==kind then return end
if was then A.last=was end
h:UnequipTools()
local t=kind and A.arsenal()[kind]
if t then h:EquipTool(t)S.raise=os.clock()+.22 end
street.aiming=false S.burst=0 S.shown=nil S.want=0
end
function A.step(d) 
local held,list=A.held(),A.arsenal()
local own={}local at=0
for _,k in ipairs(Arms.ORDER)do if list[k]then own[#own+1]=k if held and held:GetAttribute("Kind")==k then at=#own end end end
if#own==0 then return end
if at==0 then A.equip(A.last and list[A.last]and A.last or own[1])return end
A.equip(own[(at-1+d)%#own+1])
end
function A.quick() 
local held,list=A.held(),A.arsenal()
if held and A.last and list[A.last]and A.last~=held:GetAttribute("Kind")then A.equip(A.last)else A.step(1)end
end
function A.slot(n)
local held,list=A.held(),A.arsenal()
local own,at={},0
for _,k in ipairs(Arms.ORDER)do if list[k]and Arms.SLOT[k]==n then own[#own+1]=k if held and held:GetAttribute("Kind")==k then at=#own end end end
if#own>0 then A.equip(own[at%#own+1])end
end
local SHOT={pistol=131047803039358,m1911=3102797479,makarov=800000246,prism=83215352673769,smg=98923718149875,thompson=109578422982479,shotgun=115097223835358,
saiga=113543931016554,rifle=9113180776,ak=1069677239,tigr=98063753863205,polar=628756229,belt=104304755498180,taser=9114277338,snub=120771468205926,
tube=124807383431117,six=86519281078679,rocket=2853035419,grenade=132176641904643}
local BOOM={134825578212679,139210252225248,97393808540165,81147616496078,140615626179933}
local STRIKE={concrete={85805517776968,91269662967532,78578946566141,131554175554758},glass={93748663519982,116374735080767},metal={7842407959,7842407284},
flesh={133794731281686,117224450347034},wood={100725736694571,131036980739699}}
local CLICK,MAGOUT,MAGIN,BOLT,CASING,TILL=9116321026,9113104176,9113104337,9116357355,{9113105142,9113105344},9113728049
local voices={}
local function oneShot(id,at,volume,speed,far)
local v=voices[id]
if not v then v={i=0}voices[id]=v end
v.i=v.i%4+1
local s=v[v.i]
if not s then
local h=Instance.new("Attachment")h.Name="NYDVoice"h.Parent=workspace.Terrain
s=Instance.new("Sound")s.SoundId=type(id)=="string"and id or "rbxassetid://"..string.format("%.0f",id)s.RollOffMinDistance=14 s.Parent=h
v[v.i]=s
end
s.Parent.WorldPosition=at s.Volume=volume s.PlaybackSpeed=speed or 1 s.RollOffMaxDistance=far or 700
if s.IsLoaded then s.TimePosition=0 s:Play()else s.Loaded:Once(function()s:Play()end)end
end
street.oneShot=oneShot
local function own(id,volume,speed)local _,r=character()if r then oneShot(id,r.Position,volume,speed,120)end end
local bag=Instance.new("Folder")bag.Name="NYDFx"bag.Parent=workspace
local FAR=CF(0,-400,0)
local function ghost(size,color,mat,shape)
local p=Instance.new("Part")p.Anchored=true p.CanCollide=false p.CanQuery=false p.CanTouch=false p.CastShadow=false
p.Size=size p.Color=color p.Material=mat or Enum.Material.Neon if shape then p.Shape=shape end p.CFrame=FAR p.Parent=bag
return p
end
local streaks=pool(24,function()return{p=ghost(V3(.07,.07,5),rgb(0xFFD696))}end)
local flashes=pool(5,function()
local p=ghost(V3(.5,.5,.5),rgb(0xFFD08A),nil,Enum.PartType.Ball)
local l=Instance.new("PointLight")l.Color=rgb(0xFFBE6E)l.Range=15 l.Brightness=0 l.Shadows=false l.Parent=p
return{p=p,l=l,t=0}
end)
local shells=pool(12,function()return{p=ghost(V3(.16,.07,.07),rgb(0xD2A04C),Enum.Material.Metal,Enum.PartType.Cylinder),t=0,v=V3()}end)
local holes=pool(24,function()return{p=ghost(V3(.04,.22,.22),rgb(0x161618),Enum.Material.SmoothPlastic,Enum.PartType.Cylinder),t=0}end)
local puffs=pool(8,function()
local a=ghost(V3(.2,.2,.2),Color3.new())a.Transparency=1
local e=Instance.new("ParticleEmitter")e.Texture="rbxasset://textures/particles/sparkles_main.dds"
e.Color=ColorSequence.new(Color3.fromRGB(255,220,160),Color3.fromRGB(150,150,150))e.Size=NumberSequence.new(.35,0)e.Lifetime=NumberRange.new(.15,.4)
e.Speed=NumberRange.new(10,26)e.SpreadAngle=V2(70,70)e.LightEmission=.8 e.Rate=0 e.Parent=a
local d=e:Clone()d.Texture="rbxasset://textures/particles/smoke_main.dds"d.LightEmission=0 d.Color=ColorSequence.new(Color3.fromRGB(170,165,155))
d.Size=NumberSequence.new(.6,2.2)d.Lifetime=NumberRange.new(.6,1.1)d.Speed=NumberRange.new(2,5)d.Transparency=NumberSequence.new(.4,1)d.Parent=a
return{p=a,e=e,d=d}
end)
local function impact(pos,normal,part)
local o=puffs.take()o.p.CFrame=CF(pos)o.e:Emit(G.quality>1 and 14 or 6)o.d:Emit(G.quality>1 and 6 or 2)
if normal and part and part.Anchored and not part:FindFirstAncestorOfClass("Model")then
local h=holes.take()h.t=os.clock()+14 h.p.CFrame=CFrame.lookAt(pos+normal*.015,pos+normal*2)*CA(0,pi/2,0)
end
end
local live={} 
local function strike(hit,pos,normal,part)
if not hit then return end
impact(pos,normal,part)
local m=part and part:IsA("BasePart")and part.Material
local flesh=part and part.Parent and(part.Parent:FindFirstChildOfClass("Humanoid")or(part.Parent.Parent and part.Parent.Parent:FindFirstChildOfClass("Humanoid")))
local kind=flesh and "flesh"or m==Enum.Material.Glass and "glass"or(m==Enum.Material.Metal or m==Enum.Material.DiamondPlate or m==Enum.Material.CorrodedMetal or part and part:IsA("MeshPart"))and "metal"
or(m==Enum.Material.Wood or m==Enum.Material.WoodPlanks)and "wood"or "concrete"
local list=STRIKE[kind]
oneShot(list[math.random(#list)],pos,.75,.95+math.random()*.1,260)
end
local function streak(from,to,done)
local d=to-from local len=d.Magnitude
if len<.3 then if done then done()end return end
local o=streaks.take()
if o.done then o.done()end
o.p.Size=V3(.07,.07,min(5,len))o.p.Transparency=.15
o.from,o.dir,o.len,o.at,o.done=from,d.Unit,len,0,done
live[o]=true
end
local function report(kind,at,quiet)oneShot(SHOT[kind or "pistol"]or SHOT.pistol,at,quiet and .35 or 1.6,.96+math.random()*.08,(kind=="tigr"or kind=="polar")and 1400 or 800)end
local function muzzleFlash(at,big)
local f=flashes.take()local s=(big and .85 or .5)*(.8+math.random()*.5)
f.p.Size=V3(s,s,s)f.p.CFrame=CF(at)f.p.Transparency=.1 f.l.Brightness=big and 7 or 4.5 f.t=os.clock()+.045
end
local function fxTick(dt)
local now=os.clock()
for o in pairs(live)do
o.at+=dt*1100
if o.at>=o.len then live[o]=nil o.p.CFrame=FAR local d=o.done o.done=nil if d then d()end
else local at=o.from+o.dir*o.at o.p.CFrame=CFrame.lookAt(at,at+o.dir)end
end
for _,f in ipairs(flashes.list)do if f.t>0 and now>f.t then f.t=0 f.p.CFrame=FAR f.l.Brightness=0 end end
for _,s in ipairs(shells.list)do
if s.t>0 then
if now>s.t then s.t=0 s.p.CFrame=FAR
elseif s.v then
s.v-=V3(0,90*dt,0)local at=s.p.Position+s.v*dt
if at.Y<=s.floor then at=V3(at.X,s.floor,at.Z)if s.hop then s.v=nil else s.hop=true s.v=V3(s.v.X*.4,8,s.v.Z*.4)end end
s.p.CFrame=CF(at)*CA(now*21,now*13,0)
end
end
end
if now>(A.holeAt or 0)then A.holeAt=now+1 for _,h in ipairs(holes.list)do if h.t>0 and now>h.t then h.t=0 h.p.CFrame=FAR end end end
end
local gui=Instance.new("ScreenGui")gui.Name="NYDArms"gui.ResetOnSpawn=false gui.IgnoreGuiInset=true gui.DisplayOrder=6 gui.ZIndexBehavior=Enum.ZIndexBehavior.Sibling
local base=frame(gui,0,0,0,0,P.dark,1)base.Size=UDim2.fromScale(1,1)
local vig=frame(base,0,0,0,0,P.dark,1)vig.Size=UDim2.fromScale(1,1)
local edges={}
for i,e in ipairs({{0,0,.16,1,0},{.84,0,.16,1,180},{0,0,1,.24,90},{0,.76,1,.24,270}})do
local f=frame(vig,0,0,0,0,0xC81E14,0)f.Position=UDim2.fromScale(e[1],e[2])f.Size=UDim2.fromScale(e[3],e[4])
local g=Instance.new("UIGradient")g.Rotation=e[5]g.Transparency=NumberSequence.new(0,1)g.Parent=f edges[i]=f
end
vig.Visible=false
local cross=mid(frame(base,0,0,2,2,P.dark,1))cross.Position=UDim2.fromScale(.5,.5)
local bars={}for i=1,4 do bars[i]=mid(frame(cross,0,0,i<3 and 2 or 9,i<3 and 9 or 2,P.fg,0))edge(bars[i],0x000000,1,.6)end
local dot=mid(frame(cross,1,1,3,3,P.fg,0,999))edge(dot,0x000000,1,.6)
local wide=mid(frame(cross,1,1,40,40,P.dark,1,999))local wideEdge=edge(wide,P.fg,1.5,.35)wide.Visible=false
local mark=mid(frame(base,0,0,40,40,P.dark,1))mark.Position=UDim2.fromScale(.5,.5)mark.Visible=false
local ticks={}for i=1,4 do local a=pi/4+i*pi/2 ticks[i]=mid(frame(mark,20+cos(a)*13,20+sin(a)*13,11,2.5,P.fg,0))ticks[i].Rotation=math.deg(a)edge(ticks[i],0x000000,1,.55)end
local function ring(parent,r,thick,color)
local o=mid(frame(parent,0,0,r*2+thick*2,r*2+thick*2,P.dark,1))o.Position=UDim2.fromScale(.5,.5)
local track=mid(frame(o,0,0,r*2,r*2,P.dark,1,999))track.Position=UDim2.fromScale(.5,.5)edge(track,0x000000,thick,.6)
local half={}
for i=1,2 do
local clip=frame(o,0,0,0,0,P.dark,1)clip.ClipsDescendants=true clip.Size=UDim2.fromScale(.5,1)clip.Position=UDim2.fromScale(i==1 and .5 or 0,0)
local k=mid(frame(clip,0,0,r*2,r*2,P.dark,1,999))k.Position=UDim2.fromScale(i==1 and 0 or 1,.5)
local s=edge(k,color,thick,0)local g=Instance.new("UIGradient")g.Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0),NumberSequenceKeypoint.new(.5,0),NumberSequenceKeypoint.new(.501,1),NumberSequenceKeypoint.new(1,1)})g.Parent=s
half[i]=g
end
return o,function(v)half[1].Rotation=min(v,.5)*360 half[2].Rotation=180+max(v-.5,0)*360 end
end
local load_,loadSet=ring(base,27,4,P.amber)load_.Visible=false
local arcs=pool(4,function()
local f=mid(frame(base,0,0,190,190,P.dark,1,999))f.Position=UDim2.fromScale(.5,.5)
local s=edge(f,P.red,7,0)local g=Instance.new("UIGradient")g.Rotation=90
g.Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,.05),NumberSequenceKeypoint.new(.09,.25),NumberSequenceKeypoint.new(.15,1),NumberSequenceKeypoint.new(1,1)})g.Parent=s
f.Visible=false
return{f=f,t=0}
end)
local vital=frame(base,0,0,176,34,P.dark,.38,9)vital.AnchorPoint=V2(.5,1)
local hpText=text(vital,9,0,34,34,"100",16,P.fg,LEFT,true)
local function meter(x,y,w,h,color,parts)
local back=frame(vital,x,y,w,h,P.glass,.25,2)back.ClipsDescendants=true
local trail=frame(back,0,0,0,0,P.fg,.35)trail.Size=UDim2.fromScale(1,1)
local fill=frame(back,0,0,0,0,color,0)fill.Size=UDim2.fromScale(1,1)
for i=1,parts-1 do local cut=frame(back,0,0,2,h,P.dark,.1)cut.Position=UDim2.new(i/parts,-1,0,0)cut.ZIndex=3 end
return{back=back,fill=fill,trail=trail,now=1,late=1,color=color}
end
local armorBar,healthBar=meter(46,9,120,5,P.blue,4),meter(46,17,120,9,P.green,4)
local card=frame(base,0,0,190,54,P.dark,.38,11,"TextButton")card.Text=""card.AutoButtonColor=false card.Selectable=false card.AnchorPoint=V2(1,1)
local cardEdge=edge(card,P.fg,1.5,.82)
local shelf=frame(card,8,5,84,29,P.dark,1)
local nameText=text(card,10,35,110,14,"",11,P.sub,LEFT)nameText.TextTruncate=Enum.TextTruncate.AtEnd
local magText=text(card,92,3,58,34,"",29,P.fg,RIGHT,true)
local stockText=text(card,153,14,32,18,"",14,P.sub,LEFT)
local modeText=text(card,110,35,72,14,"",11,P.amber,RIGHT)
local function pad(name,d,color,alpha)
local b=mid(frame(base,0,0,d,d,color or P.dark,alpha or .45,999,"TextButton"))b.Name=name b.Text=""b.AutoButtonColor=false b.Selectable=false
local s=Instance.new("UIScale")s.Parent=b
local e=edge(b,P.fg,2,.55)b.Visible=false
return{b=b,s=s,e=e,d=d,alpha=alpha or .45,color=color or P.dark}
end
local pads={fire=pad("Fire",84,0xC9502C,.28),left=pad("FireLeft",54,0xC9502C,.38),aim=pad("Aim",62),crouch=pad("Crouch",52),reload=pad("Reload",50)}
A.pads=pads
local function bar(b,x,y,w,h,rot,color,round)local f=mid(frame(b,0,0,w,h,color or P.fg,0,round))f.Position=UDim2.new(.5,x,.5,y)f.Rotation=rot or 0 return f end
for _,k in ipairs({"fire","left"})do 
local b,q=pads[k].b,k=="fire"and 1 or .66
for i=-1,1 do bar(b,i*13*q,-5*q,8*q,17*q,0,P.fg,999)bar(b,i*13*q,1*q,8*q,12*q,0,P.fg)bar(b,i*13*q,12*q,10*q,5*q,0,P.fg)end
end
do local b=pads.aim.b local o=bar(b,0,0,24,24,0,P.dark,999)o.BackgroundTransparency=1 edge(o,P.fg,2.5,0)for i=0,3 do local a=i*pi/2 bar(b,cos(a)*14,sin(a)*14,9,2.5,i*90)end bar(b,0,0,4,4,0,P.fg,999)end
local crouchIcon=frame(pads.crouch.b,0,0,0,0,P.dark,1)crouchIcon.Size=UDim2.fromScale(1,1)
for i=0,1 do for q=-1,1,2 do bar(crouchIcon,q*5.4,-4+i*9,15,3.2,q*-35)end end
do local b=pads.reload.b local o=bar(b,0,0,22,22,0,P.dark,999)o.BackgroundTransparency=1 local s=edge(o,P.fg,3,0)local g=Instance.new("UIGradient")g.Rotation=45
g.Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0),NumberSequenceKeypoint.new(.8,0),NumberSequenceKeypoint.new(.801,1),NumberSequenceKeypoint.new(1,1)})g.Parent=s bar(b,11,2,8,8,45)end
local starRow=frame(base,0,0,142,30,P.dark,1)starRow.AnchorPoint=V2(1,0)starRow.Visible=false
local stars={}for i=1,5 do local t=text(starRow,(i-1)*28,0,30,28,"★",27,P.amber,MID,true)local s=Instance.new("UIStroke")s.Color=rgb(0x1A0F06)s.Thickness=2 s.Transparency=.35 s.Parent=t stars[i]=t end
local fadeBar=frame(starRow,4,31,134,3,P.glass,.3,2)local fadeFill=frame(fadeBar,0,0,0,0,P.amber,0,2)fadeFill.Size=UDim2.fromScale(1,1)fadeBar.Visible=false
local goal=frame(base,0,0,300,42,P.dark,.32,11)goal.AnchorPoint=V2(.5,0)goal.Visible=false edge(goal,P.amber,1.5,.7)
local goalArrow=mid(text(goal,21,21,26,26,"▲",17,P.amber,MID,true))
local goalText=text(goal,40,4,190,20,"",14,P.fg,LEFT,true)goalText.TextTruncate=Enum.TextTruncate.AtEnd
local goalSub=text(goal,40,22,190,15,"",11,P.sub,LEFT)goalSub.TextTruncate=Enum.TextTruncate.AtEnd
local goalFar=text(goal,228,0,62,42,"",15,P.amber,RIGHT,true)
local goalBar=frame(goal,0,39,300,3,P.amber,0,2)
local banner=frame(base,0,0,330,58,P.dark,.22,13)banner.AnchorPoint=V2(.5,0)banner.Visible=false
local bannerTitle=text(banner,14,7,302,22,"",17,P.fg,MID,true)local bannerSub=text(banner,14,30,302,20,"",15,P.amber,MID,true)
bannerTitle.TextTruncate=Enum.TextTruncate.AtEnd
A.goal={frame=goal,title=goalText,sub=goalSub,far=goalFar,banner=bannerTitle,bannerSub=bannerSub}
function A.say(title,sub,sec,color)
bannerTitle.Text=title or ""bannerSub.Text=sub or ""bannerSub.TextColor3=rgb(color or P.amber)banner.Visible=true
local n=max(utf8.len(title or "")or 0,(utf8.len(sub or "")or 0)*.9)local room=min((A.w or 800)-24,620)local size=clamp(floor((room-28)/max(1,n)/.68),11,17)
local w=clamp(n*size*.68+36,190,room)bannerTitle.TextSize=size bannerSub.TextSize=min(15,size)
bannerTitle.Size=UDim2.fromOffset(w-20,22)bannerSub.Size=UDim2.fromOffset(w-20,20)bannerTitle.Position=UDim2.fromOffset(10,sub and 6 or 7)bannerSub.Position=UDim2.fromOffset(10,28)
banner.Size=UDim2.fromOffset(w,sub and 54 or 36)A.sayEnd=os.clock()+(sec or 3)
end
local scope
local function scopeOn(on)
if on and not scope then
scope=frame(base,0,0,0,0,P.dark,1)scope.Size=UDim2.fromScale(1,1)scope.ZIndex=0
scope.Visible=false A.scope={}
for i=1,4 do A.scope[i]=frame(scope,0,0,0,0,0x000000,0)end
local eye=mid(frame(scope,0,0,10,10,P.dark,1,999))eye.Position=UDim2.fromScale(.5,.5)A.scopeEye=eye A.scopeEdge=edge(eye,0x000000,10,0)
local thin=mid(frame(scope,0,0,10,10,P.dark,1,999))thin.Position=UDim2.fromScale(.5,.5)edge(thin,0x000000,3,.35)A.scopeThin=thin
A.scopeX=mid(frame(scope,0,0,10,1.5,0x000000,.1))A.scopeY=mid(frame(scope,0,0,1.5,10,0x000000,.1))A.scopeX.Position=UDim2.fromScale(.5,.5)A.scopeY.Position=UDim2.fromScale(.5,.5)
A.scopeMil={}for i=1,8 do A.scopeMil[i]=mid(frame(scope,0,0,i<5 and 1.5 or 7,i<5 and 7 or 1.5,0x000000,.1))end
A.laid=nil A.layout()
end
if scope then put(scope,"Visible",on)end
end
function A.layout()
local w,h=gui.AbsoluteSize.X,gui.AbsoluteSize.Y
if w<2 or A.view then local v=A.view and A.view()or camera().ViewportSize w,h=v.X,v.Y end 
if w<2 or h<2 then return end
local touch=A.mode=="touch"
local key=w.."x"..h..tostring(touch)..tostring(set.left)
if A.laid==key then return end
A.laid,A.w,A.h=key,w,h
local tall=h>w*1.15
local s=clamp(min(h/(tall and 760 or 390),w/(tall and 390 or 760)),.8,1.3)
if not touch then s=clamp(h/720,.85,1.3)end
A.scaleNow=s
local lift=touch and not tall and h>600 and 46 or 0
A.rect={}
local function at(name,fromRight,fromBottom)
local p=pads[name]local x,y=w-fromRight*s,h-(fromBottom*s+lift)
p.b.Position=UDim2.fromOffset(floor(x+.5),floor(y+.5))p.b.Size=UDim2.fromOffset(p.d*s,p.d*s)A.rect[name]={x=x,y=y,r=p.d*s/2+5}
for _,k in ipairs(p.b:GetChildren())do if k:IsA("GuiObject")and not k:FindFirstChildOfClass("UIScale")then local z=Instance.new("UIScale")z.Parent=k end end
for _,k in ipairs(p.b:GetChildren())do local z=k:IsA("GuiObject")and k:FindFirstChildOfClass("UIScale")if z then z.Scale=k==crouchIcon and 1 or s if k~=crouchIcon then local q=k:GetAttribute("At")if not q then q=V2(k.Position.X.Offset,k.Position.Y.Offset)k:SetAttribute("At",q)end k.Position=UDim2.new(.5,q.X*s,.5,q.Y*s)end end end
end
at("fire",112,106)at("aim",42,152)at("crouch",196,46)at("reload",196,112)
A.jump={x=w-44*s,y=h-(60*s+lift),d=62*s}A.jumpDone=nil
local inset=0 pcall(function()inset=game:GetService("GuiService"):GetGuiInset().Y end)if type(inset)~="number"then inset=0 end
A.inset=inset
do local p=pads.left local d=p.d*s local x,y
if h>600 then x,y=74*s,h-335*s else x,y=184,inset+100 end
p.b.Position=UDim2.fromOffset(x,y)p.b.Size=UDim2.fromOffset(d,d)p.wanted=set.left==1 and not tall
for _,k in ipairs(p.b:GetChildren())do if k:IsA("GuiObject")then local q=k:GetAttribute("At")or V2(k.Position.X.Offset,k.Position.Y.Offset)k:SetAttribute("At",q)k.Position=UDim2.new(.5,q.X*s,.5,q.Y*s)end end
A.rect.left={x=x,y=y,r=d/2+4}end
local cs=A.cardScale if not cs then cs=Instance.new("UIScale")cs.Parent=card A.cardScale=cs A.vitalScale=Instance.new("UIScale")A.vitalScale.Parent=vital end
cs.Scale=s A.vitalScale.Scale=s
local cx,cy
if not touch then cx,cy=w-18*s,h-16*s vital.Position=UDim2.fromOffset(w/2,h-16*s)
elseif tall then cx,cy=w-10,h-(196*s)vital.Position=UDim2.fromOffset(12+88*s,cy-10*s)
else cx,cy=w-232*s,h-6-lift*.4 vital.Position=UDim2.fromOffset(cx-190*s-12*s-88*s,h-6-lift*.4-10*s)end
card.Position=UDim2.fromOffset(floor(cx),floor(cy))A.rect.card={x=cx-95*s,y=cy-27*s,w=190*s,h=54*s}
starRow.Position=UDim2.fromOffset(w-12,touch and h<600 and 8 or 12)
local top=(tall and inset+182 or h<600 and 38 or 60)
goal.Position=UDim2.fromOffset(w/2,top)banner.Position=UDim2.fromOffset(w/2,top+46)
cross.Position=UDim2.fromScale(.5,.5)
if scope then
local d=min(w,h)*.9
A.scopeEye.Size=UDim2.fromOffset(d,d)A.scopeEdge.Thickness=math.ceil(d*.22)+4 A.scopeThin.Size=UDim2.fromOffset(d-4,d-4)
local sx,sy=(w-d)/2,(h-d)/2
for i,q in ipairs({{0,0,sx,h},{w-sx,0,sx,h},{0,0,w,sy},{0,h-sy,w,sy}})do local f=A.scope[i]f.Position=UDim2.fromOffset(q[1],q[2])f.Size=UDim2.fromOffset(q[3],q[4])end
A.scopeX.Size=UDim2.fromOffset(d,1.5)A.scopeY.Size=UDim2.fromOffset(1.5,d)
for i,f in ipairs(A.scopeMil)do local k=((i-1)%4)local o=(k<2 and k-2 or k-1)*d*.09 f.Position=UDim2.new(.5,i<5 and o or 0,.5,i<5 and 0 or o)end
end
end
gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()A.layout()end)
local function jumpSkin()
local b=player:FindFirstChild("PlayerGui")b=b and b:FindFirstChild("TouchGui")b=b and b:FindFirstChild("TouchControlFrame")b=b and b:FindFirstChild("JumpButton")
if not b or not A.jump then return end
local j=A.jump
if not b:FindFirstChild("NYDSkin")then
b.ImageTransparency=1
local f=frame(b,0,0,0,0,P.dark,.45,999)f.Name="NYDSkin"f.Size=UDim2.fromScale(1,1)edge(f,P.fg,2,.55)
for i=0,1 do for q=-1,1,2 do bar(f,q*5.4,-4+i*9,15,3.2,q*35)end end
end
local o=b.Parent.AbsolutePosition-gui.AbsolutePosition
b.AnchorPoint=V2(0,0)b.Size=UDim2.fromOffset(j.d,j.d)b.Position=UDim2.fromOffset(j.x-j.d/2-o.X,j.y-j.d/2-o.Y)
end
local icons=setmetatable({},{__mode="k"})
local function icon(t)
local v=icons[t]
if v then return v end
v=Instance.new("ViewportFrame")v.BackgroundTransparency=1 v.Size=UDim2.fromScale(1,1)v.Ambient=Color3.fromRGB(176,182,190)v.LightColor=Color3.new(1,1,1)v.LightDirection=V3(-1,-1.4,-.4)v.Name="Icon"
local h=t:FindFirstChild("Handle")
if not h then return v end
local lo,hi=V3(1e3,1e3,1e3),V3(-1e3,-1e3,-1e3)
for _,p in ipairs(t:GetDescendants())do
if p:IsA("BasePart")and p.Transparency<.9 then
local q=p:Clone()q:ClearAllChildren()
pcall(function()if q:IsA("MeshPart")then q.TextureID=""end end)
for _,m in ipairs(p:GetChildren())do if m:IsA("SpecialMesh")then local n=m:Clone()n.TextureId=""n.Parent=q end end
q.Anchored=true q.Color=Color3.fromRGB(238,242,247)q.Material=Enum.Material.SmoothPlastic q.Transparency=0 q.Reflectance=0
local cf=h.CFrame:ToObjectSpace(p.CFrame)q.CFrame=cf q.Parent=v
local e=q.Size/2 local x,y,z=cf.XVector,cf.YVector,cf.ZVector
local ext=V3(abs(x.X)*e.X+abs(y.X)*e.Y+abs(z.X)*e.Z,abs(x.Y)*e.X+abs(y.Y)*e.Y+abs(z.Y)*e.Z,abs(x.Z)*e.X+abs(y.Z)*e.Y+abs(z.Z)*e.Z)
lo=lo:Min(cf.Position-ext)hi=hi:Max(cf.Position+ext)
end
end
if hi.X<lo.X then return v end
local c0=(lo+hi)/2 local z,y=hi.Z-lo.Z,hi.Y-lo.Y
local cam=Instance.new("Camera")cam.FieldOfView=10
local dist=max(y,z*29/84)*.5/math.tan(math.rad(5))*1.04+(hi.X-lo.X)
cam.CFrame=CFrame.lookAt(c0+V3(dist,0,0),c0)cam.Parent=v v.CurrentCamera=cam
icons[t]=v
return v
end
A.icon=icon
function A.closeStrip()if A.strip then A.strip.f:Destroy()A.strip=nil street.mouseFire=false end end
street.hidePicker=A.closeStrip
function A.openStrip()
if A.strip then A.closeStrip()return end
if closed()then return end
A.layout()
local own_={false}local list=A.arsenal()
for _,k in ipairs(Arms.ORDER)do if list[k]then own_[#own_+1]=k end end
local s=A.scaleNow local w,h=A.w,A.h
local tw,th,gap=104*s,54*s,6*s
local cols=clamp(floor((w-24*s)/(tw+gap)),2,min(7,#own_))local rows=math.ceil(#own_/cols)
local room=h-(h<600 and 52 or 120)while rows*(th+gap)>room and cols<floor((w-16)/(tw*.8+gap))do cols+=1 rows=math.ceil(#own_/cols)tw=min(tw,(w-16)/cols-gap)end
if rows*(th+gap)>room then th=room/rows-gap end
local W,H=cols*(tw+gap)+gap,rows*(th+gap)+gap
local f=frame(base,(w-W)/2,clamp((h-H)/2-10*s,h<600 and 40 or 60,1e4),W,H,P.dark,.2,14)f.ZIndex=20 f.Active=true edge(f,P.fg,1.5,.85)f.Name="Strip"
local x0,y0=f.Position.X.Offset,f.Position.Y.Offset
local held=A.held()local now=held and held:GetAttribute("Kind")or false
local tiles={}
for i,k in ipairs(own_)do
local x,y=gap+((i-1)%cols)*(tw+gap),gap+floor((i-1)/cols)*(th+gap)
local t=k and list[k]
local b=frame(f,x,y,tw,th,k==now and 0x4A3823 or P.panel,.1,9,"TextButton")b.Text=""b.AutoButtonColor=false b.ZIndex=21 local e=edge(b,k==now and P.amber or P.fg,1.5,k==now and .2 or .85)
local n=text(b,7*s,th-17*s,tw-12*s,14*s,k and t:GetAttribute("Title")or "УБРАТЬ ОРУЖИЕ",max(8,floor(9.5*s)),k==now and P.amber or P.sub)n.TextTruncate=Enum.TextTruncate.AtEnd n.ZIndex=22
if t then
local v=icon(t):Clone()v.Size=UDim2.fromOffset(tw*.6,th-20*s)v.Position=UDim2.fromOffset(6*s,4*s)v.ZIndex=22 v.Parent=b
if not t:GetAttribute("Melee")then local a=text(b,0,4*s,tw-7*s,16*s,tostring((t:GetAttribute("Rounds")or 0)+(t:GetAttribute("Stock")or 0)),max(9,floor(13*s)),(t:GetAttribute("Rounds")or 0)+(t:GetAttribute("Stock")or 0)>0 and P.fg or P.red,RIGHT,true)a.ZIndex=22 end
end
tiles[i]={kind=k,x=x0+x,y=y0+y,w=tw,h=th,b=b,e=e,on=k==now}
b.Activated:Connect(function()if A.mode~="touch"then A.equip(k or nil)A.closeStrip()end end)
end
A.strip={f=f,tiles=tiles}street.firing=false street.mouseFire=false street.aiming=false
end
local function tileAt(p)
if not A.strip then return end
for _,t in ipairs(A.strip.tiles)do if p.X>=t.x and p.X<=t.x+t.w and p.Y>=t.y and p.Y<=t.y+t.h then return t end end
end
local function magOf(t)
local n=t:GetAttribute("Rounds")or 0
if S.shown and os.clock()-S.shownAt<.4 then return min(n,S.shown)end
S.shown=nil
return n
end
function A.reload()
local t=A.held()
if not t or closed()or t:GetAttribute("Melee")or t:GetAttribute("LoadingUntil")then return end
if(t:GetAttribute("Stock")or 0)<=0 then if os.clock()>(A.dryAt or 0)then A.dryAt=os.clock()+1.4 A.say("НЕТ ПАТРОНОВ",nil,1.3)end return end
if(t:GetAttribute("Rounds")or 0)>=(t:GetAttribute("Mag")or 0)then return end
if os.clock()<(street.reloadAt or 0)then return end
street.reloadAt=os.clock()+.33 remote:FireServer("reload",nil,nil,nil,t)
end
local function aimRay(range)
local ch,hrp=character()
local view=camera().CFrame
local look=view.LookVector
local from=view.Position+look*max(0,(hrp.Position-view.Position):Dot(look)+.4)
local q=A.aimParams if not q then q=RaycastParams.new()q.FilterType=Enum.RaycastFilterType.Exclude A.aimParams=q end
if A.aimFor~=ch then A.aimFor=ch q.FilterDescendantsInstances={ch,ny,bag}end
local hit=workspace:Raycast(from,look*range,q)
return hit and hit.Position or from+look*range,hit,from,look
end
A.aimRay=aimRay
local function humanOf(part)
local m=part and part:FindFirstAncestorOfClass("Model")
local h=m and m:FindFirstChildOfClass("Humanoid")
if not h and m and m.Parent and m.Parent:IsA("Model")then m=m.Parent h=m:FindFirstChildOfClass("Humanoid")end
return h and m,h
end
local MELEE={}
function A.meleeTarget(range)
local _,hrp=character()
if not hrp then return end
local look=camera().CFrame.LookVector look=V3(look.X,0,look.Z).Unit
local best,bd
for _,m in ipairs(A.enemies or MELEE)do
local r=m:FindFirstChild("HumanoidRootPart")local h=m:FindFirstChildOfClass("Humanoid")
if r and h and h.Health>0 then
local d=r.Position-hrp.Position local flat=V3(d.X,0,d.Z)
if flat.Magnitude<range and abs(d.Y)<6 and flat.Magnitude>.1 and look:Dot(flat.Unit)>.5 and(not bd or flat.Magnitude<bd)then best,bd=r,flat.Magnitude end
end
end
return best,bd
end
function A.fire()
if closed()or A.strip then return false end
local t=A.held()
if not t or clockS()<(t:GetAttribute("LockUntil")or 0)then return false end
local ch,hrp,hum=character()
if not hrp or not hum or hum.Health<=0 then return false end
local now=os.clock()
if t:GetAttribute("LoadingUntil")and not t:GetAttribute("Shells")then return false end
if now-street.shotAt<(t:GetAttribute("Rate")or .2)then return false end
if S.sprint then S.sprint=false S.noSprint=now+.5 S.raise=max(S.raise,now+.13)end
if now<S.raise and street.shotAt~=0 then return false end
local kind=t:GetAttribute("Kind")
if t:GetAttribute("Melee")then
street.shotAt=now street.swing=now
if kind~="chainsaw"then oneShot(132176641904643,hrp.Position,.9,.95+math.random()*.1,180)
elseif now>(street.sawAt or 0)then street.sawAt=now+.85 oneShot(133850299035625,hrp.Position,1.2,1,220)end
local range=t:GetAttribute("Range")or 6
local r,d=A.meleeTarget(range+5)
local look=camera().CFrame.LookVector
if r then
look=(r.Position-hrp.Position).Unit
if d>3.6 and kind~="chainsaw"and not hrp.Anchored then hrp.AssemblyLinearVelocity=V3(look.X,0,look.Z).Unit*min(38,(d-3)*9)+V3(0,hrp.AssemblyLinearVelocity.Y,0)end
end
remote:FireServer("fire",hrp.Position,look,false,t)
return true
end
if magOf(t)<=0 then
if now>(A.clickAt or 0)then A.clickAt=now+.3 own(CLICK,.7,1.2)end
A.reload()return false
end
street.shotAt=now
local arc=t:GetAttribute("Arc")
local muzzle=t:FindFirstChild("Muzzle",true)
local origin=muzzle and muzzle.WorldPosition or hrp.Position+V3(0,1.5,0)
local range=t:GetAttribute("Range")or 420
local target,hit=aimRay(range)
local eye=hrp.Position+V3(0,1.45,0)if workspace:Raycast(eye,origin-eye,A.aimParams)then origin=eye end
local dir=target-origin
if dir.Magnitude<2.5 or dir.Unit:Dot(camera().CFrame.LookVector)<.2 then dir=camera().CFrame.LookVector end
dir=dir.Unit
local m,h=nil,nil if hit then m,h=humanOf(hit.Instance)end
local root_=m and m:FindFirstChild("HumanoidRootPart")
if h and h.Health>0 and root_ and not Players:GetPlayerFromCharacter(m)then remote:FireServer("fire",origin,dir,S.ads>.6,t,root_,hit.Position-root_.Position,S.crouch)
else remote:FireServer("fire",origin,dir,S.ads>.6,t,nil,nil,S.crouch)end
S.shown=max(0,magOf(t)-1)S.shownAt=now
if kind~="taser"and not arc then
report(kind,origin,t:GetAttribute("Suppressed"))
if S.scoped then else streak(origin,target)end
local n=t:GetAttribute("Pellets")or 1
if n>1 and G.quality>1 then for i=1,4 do local k=t:GetAttribute("Spread")or .05 streak(origin,origin+(dir+V3(math.random()-.5,math.random()-.5,math.random()-.5)*k*2)*min(60,range))end end
end
if kind~="grenade"and not t:GetAttribute("Suppressed")and not S.scoped then muzzleFlash(origin,arc or(t:GetAttribute("Pellets")or 1)>1 or range>800)end
if G.effects and G.quality>1 and not arc and kind~="taser"and kind~="snub"and not S.scoped then
local s=shells.take()local right=camera().CFrame.RightVector
s.t=now+1.3 s.hop=nil s.floor=hrp.Position.Y-(hum.HipHeight+hrp.Size.Y/2)+.05 s.v=right*(7+math.random()*4)+V3(0,9+math.random()*4,0)s.p.CFrame=CF((t:FindFirstChild("Handle")or hrp).Position+right*.2)
if math.random()<.35 then oneShot(CASING[math.random(2)],hrp.Position-V3(0,2.5,0),.16,1.1,40)end
end
if now-(S.lastShot or 0)>(t:GetAttribute("Rate")or .2)*2+.12 then S.burst=0 end
S.burst+=1 S.lastShot=now
local up,side=Arms.recoil((t:GetAttribute("Kick")or .018)*(S.crouch and .8 or 1)*(1-.2*S.ads),S.burst)
local cap=(t:GetAttribute("Auto")and .085 or .13)
S.pr=min(cap,S.pr+up)S.yr=clamp(S.yr+side,-cap*.5,cap*.5)S.kick=min(1,S.kick+.7)S.bloom=Arms.bloom(S.bloom,0,1)
if G.shake then S.fovKick=min(3,S.fovKick+(t:GetAttribute("Kick")or .018)*45)end
return true
end
street.fire=A.fire
function A.hitMark(kind) 
kind=kind==true and 1 or tonumber(kind)or 0
if kind<=0 then return end
if S.markKind and os.clock()<S.marker and kind<S.markKind then return end
S.markKind=kind S.marker=os.clock()+(kind>=3 and .42 or .2)S.markFrom=os.clock()S.marks=(S.marks or 0)+1
street.hitFlash=S.marker
local id="rbxasset://sounds/clickfast.wav"
if kind==2 or kind==4 then own("rbxasset://sounds/electronicpingshort.wav",.5,2.1)end
own(id,kind>=3 and .9 or .5,kind>=3 and .75 or 1.35)
end
function street.confirm(origin,hitPos,hit,extra,quiet,params,kind,mine)
local delta=hitPos-origin
if delta.Magnitude<.01 then return end
local d=delta.Unit
local own_=workspace:Raycast(origin,delta+d*.025,params)
local q=A.crowdParams if not q then q=RaycastParams.new()q.FilterType=Enum.RaycastFilterType.Include q.FilterDescendantsInstances={ny}A.crowdParams=q end
local ped=workspace:Raycast(origin,own_ and own_.Position-origin or delta,q)
local pm,ph if ped then pm,ph=humanOf(ped.Instance)end
if pm and ph then own_=ped else ped=nil end
local at,normal,part=own_ and own_.Position or hitPos,own_ and own_.Normal,own_ and own_.Instance
if mine then if not extra or math.random()<.35 then strike(hit or own_~=nil,at,normal,part)end
else if not extra then report(kind,origin,quiet)end streak(origin,at,function()strike((hit or own_~=nil)and not extra,at,normal,part)end)end
if ped then
local ok,done=pcall(Peds.hit,pm,d*38+V3(0,9,0))
if ok and done then A.hitMark(ped.Instance.Name=="Head"and 4 or 3)end
return
end
if own_ and own_.Instance then
local handled,boom=flow:shot(own_.Instance,own_.Position)
if not handled then
for _,cop in ipairs(street.cops)do
if cop.model and own_.Instance:IsDescendantOf(cop.model)then
cop.guns=cop.guns or{hp=20}
boom=G.carShot(cop.model,own_.Instance,own_.Position,cop.guns)
if boom then cop.dead=true cop.parked=true if cop.siren then cop.siren:Stop()end end
break
end
end
end
if boom then oneShot(138533090376585,own_.Position,2.2,.9,1400)end
end
end
local function blast(uid,origin,radius)
if(camera().CFrame.Position-origin).Magnitude>380 then return end
local flash=ghost(Vector3.one,Color3.fromRGB(255,176,77),nil,Enum.PartType.Ball)flash.Position=origin flash.Transparency=.2
tweens:Create(flash,TweenInfo.new(.33),{Size=Vector3.one*radius,Transparency=1}):Play()Debris:AddItem(flash,.5)
if G.quality>1 then impact(origin)end
if uid==player.UserId then
local params=RaycastParams.new()params.FilterType=Enum.RaycastFilterType.Exclude params.FilterDescendantsInstances={player.Character,ny,bag}
for _,a in ipairs(flow.cars)do
if not a.obj or a.wreck then continue end
local delta=a.obj:GetPivot().Position+V3(0,1.8,0)-origin
if delta.Magnitude>radius+4 then continue end
local wall=workspace:Raycast(origin,delta,params)
if wall and not wall.Instance:IsDescendantOf(a.obj)then continue end
a.guns=a.guns or{}a.guns.hp=(a.guns.hp or 16)-floor(21*max(0,1-max(0,delta.Magnitude-4)/radius))
local target=wall and wall.Instance or a.obj.PrimaryPart
if target then flow:shot(target,origin)end
end
end
if G.shake then S.fovKick=min(5,S.fovKick+5*clamp(1-(camera().CFrame.Position-origin).Magnitude/90,0,1))end
oneShot(radius>=18 and 138533090376585 or BOOM[math.random(#BOOM)],origin,2.4,.94+math.random()*.1,1400)
pcall(Peds.panic,"blast",origin,clockS()+9)
end
if remote then remote.OnClientEvent:Connect(function(op,uid,origin,hitPos,hit,struck)
if op=="blast"then blast(uid,origin,hitPos)
elseif op=="mark"then A.hitMark(uid)
elseif op=="catalog"then if G.openCatalog then G.openCatalog()end
elseif op=="melee"and type(uid)=="number"and typeof(origin)=="Vector3"then
impact(origin+V3(0,1.5,0))oneShot(109316755832781,origin,1,.92+math.random()*.12,160)
if uid==player.UserId then A.hitMark(hitPos==true and 3 or 1)if G.shake then S.fovKick=2 end end
elseif op=="taser"and typeof(origin)=="Vector3"and typeof(hitPos)=="Vector3"then
oneShot(SHOT.taser,origin,1.2,1,200)
for k=-1,1,2 do 
local d=hitPos-origin
local w=ghost(V3(.03,.03,max(.1,d.Magnitude)),Color3.fromRGB(120,190,255))w.CFrame=CFrame.lookAt(origin+d/2,hitPos)*CF(k*.06,0,0)Debris:AddItem(w,.8)
end
if struck and uid==player.UserId then A.hitMark(1)end
elseif op=="volley"and typeof(origin)=="Vector3"and type(hitPos)=="table"then
local mine=uid==player.UserId
local dist=(camera().CFrame.Position-origin).Magnitude
if not mine and dist>700 then return end
local params if mine then params=RaycastParams.new()params.FilterDescendantsInstances=player.Character and{player.Character,ny,bag}or{ny,bag}end
local best=0
for i,entry in ipairs(hitPos)do
if mine then street.confirm(origin,entry[1],entry[2],i>1,hit,params,struck,true)best=max(best,entry[3]==true and 1 or tonumber(entry[3])or 0)
elseif i==1 or(G.quality>=3 and dist<170)then
if i==1 then report(struck,origin,hit)if dist<260 then muzzleFlash(origin,false)end end
streak(origin,entry[1],function()if i==1 or math.random()<.3 then strike(entry[2],entry[1])end end)
end
end
A.hitMark(best)
pcall(Peds.panic,mine and "me"or "shot"..tostring(uid),origin,clockS()+8)
end
end)end
local lastHurt
player:GetAttributeChangedSignal("HurtN"):Connect(function()
local n=player:GetAttribute("HurtN")
if n==lastHurt then return end lastHurt=n
S.hurt=min(1,S.hurt+.55)
if G.shake then S.fovKick=min(3,S.fovKick+1.2)end
local from=player:GetAttribute("HurtFrom")
if typeof(from)=="Vector3"and street.on then
local a
for _,o in ipairs(arcs.list)do if o.t>os.clock()and(o.from-from).Magnitude<9 then a=o end end
a=a or arcs.take()a.from=from a.t=os.clock()+1.5 A.arc=a
end
end)
local function clearTouches()table.clear(A.touches)street.firing=false end
function street.clearInput()
clearTouches()street.aiming=false street.mouseFire=false S.want=0 S.sprint=false S.padX,S.padY=0,0
end
input.WindowFocusReleased:Connect(street.clearInput)
pcall(function()game:GetService("GuiService").MenuOpened:Connect(street.clearInput)end)
local function turn(dx,dy) 
if dy<0 and S.pr>0 then local k=min(S.pr,-dy)S.pr-=k dy+=k end
if dx*S.yr<0 then local k=min(abs(S.yr),abs(dx))S.yr-=k*math.sign(S.yr)dx-=k*math.sign(dx)end
street.yaw=(street.yaw+dx)%(2*pi)street.pitch=clamp(street.pitch+dy,-1.25,1.2)
end
local function gain() 
return S.ads>.5 and(S.scoped and .3 or .56)*STEP[set.aim]or STEP[set.look]
end
local function localPos(io)local o=gui.AbsolutePosition return V2(io.Position.X-o.X,io.Position.Y-o.Y)end
local function role(p)
local function on(k)local r=A.rect[k]if not r then return end if r.r then return(p.X-r.x)^2+(p.Y-r.y)^2<=r.r^2 end return abs(p.X-r.x)<=r.w/2+3 and abs(p.Y-r.y)<=r.h/2+3 end
if card.Visible and on("card")then return "card"end
for _,k in ipairs({"fire","aim","reload","crouch","left"})do if pads[k].b.Visible and on(k)then return k end end
end
local function firing()for _,t in pairs(A.touches)do if t.fire then return true end end return false end
function A.setMode(m)if A.mode~=m then A.mode=m A.layout()end end
function A.crouch(on)
if on==nil then on=not S.crouch end
if on and closed()then return end
if S.crouch==on then return end
S.crouch=on if on then S.sprint=false end
if remote then remote:FireServer("stance",on)end
end
input.TouchStarted:Connect(function(io,processed)
A.setMode("touch")
if A.touches[io]or closed()then return end
local p=localPos(io)
if A.strip then local t=tileAt(p)if t then A.equip(t.kind or nil)end A.closeStrip()A.touches[io]={kind="done"}return end
local k=role(p)
local t={kind=k or "look",last=p,start=p,t=os.clock(),n=0}
if k=="fire"or k=="left"then t.fire=true A.touches[io]=t street.firing=true S.want=os.clock()+.25 S.tap=true A.pull()return end
if k=="aim"then street.aiming=not street.aiming
elseif k=="reload"then A.reload()
elseif k=="crouch"then A.crouch()
elseif k=="card"then t.hold=os.clock()+.32
elseif p.X<(A.w or 800)*.4 then t.kind="move" 
elseif processed or not A.held()then return end
A.touches[io]=t
end)
input.TouchMoved:Connect(function(io)
local t=A.touches[io]
if not t or not t.last then return end
local p=localPos(io)local d=p-t.last t.last=p
if t.kind=="card"then
if A.strip then local q=tileAt(p)for _,o in ipairs(A.strip.tiles)do o.e.Transparency=(o==q or o.on and not q)and .1 or .85 o.e.Color=rgb((o==q or o.on)and P.amber or P.fg)end end
return
end
if t.kind=="move"or t.kind=="done"or not A.held()then return end
t.n+=d.Magnitude
if t.kind~="look"and t.n<4 then return end 
local k=.0058*gain()*(.72+.28*min(1,d.Magnitude/7))*(A.slow or 1)
turn(-d.X*k,-d.Y*k*.85)
end)
local function lift(io)
local t=A.touches[io]
if not t then return end
A.touches[io]=nil street.firing=firing()
if t.kind=="card"and not closed()then
local p=localPos(io)local d=p-t.start
if A.strip then local q=tileAt(p)if q then A.equip(q.kind or nil)A.closeStrip()end
elseif abs(d.X)>26 and abs(d.X)>abs(d.Y)then A.step(d.X<0 and 1 or -1)
elseif d.Y>22 then A.equip(nil)
elseif d.Magnitude<18 then if A.held()then A.reload()else A.step(1)end end
end
end
input.TouchEnded:Connect(lift)
input.InputEnded:Connect(function(io)if io.UserInputType==Enum.UserInputType.Touch then lift(io)end end)
input.InputChanged:Connect(function(io)
if not street.on then return end
if io.UserInputType==Enum.UserInputType.MouseMovement then
if street.scripted and not A.strip and A.mode=="mouse"then local k=.0036*gain()turn(-io.Delta.X*k,-io.Delta.Y*k)end
elseif io.UserInputType==Enum.UserInputType.MouseWheel then if street.scripted and not closed()then A.step(io.Position.Z>0 and -1 or 1)end
elseif io.KeyCode==Enum.KeyCode.Thumbstick2 then S.padX,S.padY=io.Position.X,io.Position.Y if abs(S.padX)+abs(S.padY)>.2 then A.setMode("pad")end end
end)
local K=Enum.KeyCode
local NUMBER={[K.One]=1,[K.Two]=2,[K.Three]=3,[K.Four]=4,[K.Five]=5,[K.Six]=6}
input.InputBegan:Connect(function(io,processed)
local ty=io.UserInputType
if ty==Enum.UserInputType.Gamepad1 then A.setMode("pad")
elseif ty==Enum.UserInputType.MouseButton1 or ty==Enum.UserInputType.MouseButton2 or(ty==Enum.UserInputType.Keyboard and A.mode~="touch")then A.setMode("mouse")end
if processed or closed()then return end
local k=io.KeyCode
if A.strip then if k==K.B or k==K.Escape or k==K.DPadUp then A.closeStrip()elseif NUMBER[k]then A.closeStrip()A.slot(NUMBER[k])end return end
if ty==Enum.UserInputType.MouseButton1 or k==K.ButtonR2 then street.mouseFire=true S.want=os.clock()+.25 A.pull()
elseif ty==Enum.UserInputType.MouseButton2 or k==K.ButtonL2 then street.aiming=true
elseif k==K.R or k==K.ButtonX then A.reload()
elseif k==K.Q then A.quick()
elseif k==K.B or k==K.DPadUp then A.openStrip()
elseif k==K.ButtonR1 or k==K.DPadRight then A.step(1)
elseif k==K.ButtonL1 or k==K.DPadLeft then A.step(-1)
elseif k==K.LeftControl or k==K.C or k==K.ButtonB then A.crouch()
elseif k==K.LeftShift or k==K.ButtonL3 then S.sprintKey=true
elseif k==K.X then A.equip(nil)
elseif NUMBER[k]then A.slot(NUMBER[k])end
end)
input.InputEnded:Connect(function(io)
if io.UserInputType==Enum.UserInputType.MouseButton2 or io.KeyCode==K.ButtonL2 then street.aiming=false end
if io.UserInputType==Enum.UserInputType.MouseButton1 or io.KeyCode==K.ButtonR2 then street.mouseFire=false end
if io.KeyCode==K.LeftShift then S.sprintKey=false end
end)
pcall(function()player.DevEnableMouseLock=false end) 
card.Activated:Connect(function()if A.mode~="touch"and not A.held()then A.step(1)end end)
function A.pull()
local held=street.firing or street.mouseFire
if not held and os.clock()>S.want then return end
local t=A.held()
if not t then return end
local tap=os.clock()<=S.want
if not tap and not(t:GetAttribute("Auto")or t:GetAttribute("Shells"))and os.clock()-street.shotAt<(t:GetAttribute("Rate")or .2)*1.2+.05 then return end
if A.fire()then S.want=0 end
end
local function lookUp() 
local list={}
for _,m in ipairs((gate:FindFirstChild("MidtownPatrol")or bag):GetChildren())do if m:IsA("Model")and m:FindFirstChildOfClass("Humanoid")then list[#list+1]=m end end
for _,m in ipairs(game:GetService("CollectionService"):GetTagged("NYDActor"))do if m.Parent and m:IsDescendantOf(workspace)then list[#list+1]=m end end
A.enemies=list
local _,hrp=character()
local out={}
if not hrp then A.targets=out return end
local eye=camera().CFrame.Position
local q=RaycastParams.new()q.FilterDescendantsInstances={player.Character,ny,bag}
local function try(m,weight)
local r,h=m:FindFirstChild("HumanoidRootPart"),m:FindFirstChildOfClass("Humanoid")
if not r or not h or h.Health<=0 then return end
local d=r.Position-hrp.Position
if d.Magnitude>170 then return end
local hit=workspace:Raycast(eye,r.Position+V3(0,.6,0)-eye,q)
if hit and not hit.Instance:IsDescendantOf(m)then return end
out[#out+1]={r=r,m=m,w=weight}
end
for _,m in ipairs(list)do try(m,1)end
for _,p in ipairs(Players:GetPlayers())do if p~=player and p.Character then try(p.Character,.4)end end 
A.targets=out
end
A.lookUp=lookUp
function A.assist(dt)
A.slow=1 S.target=nil
if A.mode=="mouse"or set.assist==0 or not A.targets then return end
local view=camera().CFrame
local best,bw,by,bp=nil,0,0,0
for _,t in ipairs(A.targets)do
if t.r.Parent then
local p=view:PointToObjectSpace(t.r.Position+V3(0,.7,0))
if p.Z<-3 then
local ay,ap=math.atan2(-p.X,-p.Z),math.atan2(p.Y,-p.Z)
local size=math.atan2(1.9,-p.Z)+.02
local e=math.sqrt(ay*ay+(ap*.7)^2)
local w=clamp(1-(e-size*.5)/(size*1.6),0,1)*t.w
if w>bw then best,bw,by,bp=t,w,ay,ap end
end
end
end
if not best then S.pull0=nil return end
S.target=best.m
A.slow=1-.42*bw
if street.aiming or street.firing or street.mouseFire then
local size=math.atan2(1.9,(best.r.Position-view.Position).Magnitude)
local function ease(a,free)if abs(a)<=free then return 0 end return clamp((abs(a)-free)*3.2,0,.25)*math.sign(a)end
street.yaw+=ease(by,size*.3)*bw*dt street.pitch=clamp(street.pitch+ease(bp,size*.6)*bw*dt,-1.25,1.2)
end
end
function street.release()
if street.ik then for _,a in pairs(street.ik)do a:Destroy()end end
street.ik=nil street.lastTool=nil S.ads=0 street.ads=0
end
local function build(hum,hrp,t)
street.release()street.lastTool=t street.ik={}
local ch=hum.Parent
local function chain(side,parent,kind)
local hand,upper=ch:FindFirstChild(side.."Hand"),ch:FindFirstChild(side.."UpperArm")
if not hand or not upper or not parent then return end
local goal_=Instance.new("Attachment")goal_.Name="NYDHold"goal_.Parent=parent
local pole=Instance.new("Attachment")pole.Name="NYDElbow"pole.Position=V3(side=="Right"and 2.4 or -2.4,-1.6,.6)pole.Parent=hrp
local ik=Instance.new("IKControl")ik.Name="NYD"..side ik.Type=kind ik.ChainRoot=upper ik.EndEffector=hand ik.Target=goal_ ik.Pole=pole
ik.SmoothTime=.05 ik.Weight=0 ik.Priority=side=="Right"and 2 or 1 ik.Parent=hum
street.ik[side]=ik street.ik[side.."Goal"]=goal_ street.ik[side.."Pole"]=pole
end
chain("Right",hrp,Enum.IKControlType.Transform)
if not t:GetAttribute("Melee")and t:GetAttribute("Kind")~="grenade"then chain("Left",t:FindFirstChild("Handle"),Enum.IKControlType.Position)end
end
function street.pose(hum,hrp,t,dt)
if t~=street.lastTool or not street.ik then build(hum,hrp,t)end
local melee,long,grenade=t:GetAttribute("Melee"),t:GetAttribute("Long"),t:GetAttribute("Kind")=="grenade"
local loading=t:GetAttribute("LoadingUntil")
local aim=street.aiming and not melee and not grenade and not S.sprint and not(loading and not t:GetAttribute("Shells"))
S.ads+=((aim and 1 or 0)-S.ads)*(1-exp(-dt*(t:GetAttribute("Scope")and 11 or 15)))if abs(S.ads-(aim and 1 or 0))<.004 then S.ads=aim and 1 or 0 end
street.ads=S.ads
S.run+=((S.sprint and 1 or 0)-S.run)*(1-exp(-dt*12))
local a,g=S.ads,street.ik.RightGoal
if g then
local lift=CA(street.pitch+S.pr*.6+S.kick*.05,0,0)
local x,y,z=.72-.29*a,(long and .3 or .55)+(long and .83 or .58)*a,-(long and 1.08 or 1.4)-(long and .07 or .3)*a+S.kick*.12
local low=max(S.run,S.block*(1-a*.3))
local tilt=CA(-.75*S.run+1.05*S.block*(1-S.run),.5*S.run,0)
local pos=V3(x,y,0)+lift*V3(0,0,z*(1-.38*low))+V3(-.1*S.run,-.42*S.run,0)
if loading then local k=sin(clamp(S.loadPart or 0,0,1)*pi)pos+=V3(-.05,-.16*k,.1*k)tilt*=CA(.22*k,0,-.35*k)end
if melee then
local k=street.swing and clamp((os.clock()-street.swing)/.3,0,1)or 1
local w=k<1 and(k<.3 and k/.3 or 1-(k-.3)/.7)or 0
local saw=t:GetAttribute("Kind")=="chainsaw"
pos=saw and V3(.7,-.1+sin(os.clock()*40)*.03,-1.15-.35*w)or V3(.95-1.0*(k<1 and k or 0),.2+1.25*w*(1-k),-1-.5*(k<1 and k or 0))tilt=CA(saw and 0 or .5*w-.5*(k<1 and k or 0),0,0)lift=saw and lift or CF()
elseif grenade then local k=os.clock()-street.shotAt pos=V3(.95,.7,-.5)+(k<.3 and V3(0,.7*sin(k/.3*pi),-1.2*k/.3)or V3())end
g.CFrame=CF(pos)*lift*tilt*CA(pi/2,0,0)
street.ik.Right.Weight=.96
end
local l=street.ik.LeftGoal
if l then
local rest=long and V3(-.07,.15,-1)or V3(-.15,-.04,-.08)
local k=loading and sin(clamp(S.loadPart or 0,0,1)*pi)or 0
l.Position=rest+V3(-.1,-.75,.45)*min(1,k*1.4)
street.ik.Left.Weight=(long and .95 or max(a,k>0 and .8 or .55))*(1-(long and 0 or .9)*S.run)
end
return a
end
local LEGS={{"LeftUpperLeg","LeftHip",1.05},{"RightUpperLeg","RightHip",1.05},{"LeftLowerLeg","LeftKnee",-1.87},{"RightLowerLeg","RightKnee",-1.87},{"LeftFoot","LeftAnkle",.82},{"RightFoot","RightAnkle",.82}}
local posed=setmetatable({},{__mode="k"})
local function jointOf(m,part,name)local p=m:FindFirstChild(part)local j=p and p:FindFirstChild(name)return j and(j:IsA("Motor6D")or j:IsA("AnimationConstraint"))and j or nil end
local function bend(m,key,list,target,dt)
local o=posed[m]if not o then o={}posed[m]=o end
local q=o[key]
if not q then if target==0 then return end q={k=0}for i,e in ipairs(list)do q[i]={j=jointOf(m,e[1],e[2]),a=e[3],roll=e[4]or 0}end o[key]=q end
q.k+=(target-q.k)*(1-exp(-dt*12))if abs(q.k-target)<.01 then q.k=target end
if q.k==0 and target==0 then o[key]=nil end
for _,e in ipairs(q)do local j=e.j if j and j.Parent then
local now=j.Transform local from=e.wrote==now and e.from or now 
e.from=from e.wrote=CA(e.a*q.k,0,e.roll*q.k)*from j.Transform=e.wrote e.wrote=j.Transform
end end
end
local UP={{"LeftUpperArm","LeftShoulder",2.67,-.28},{"RightUpperArm","RightShoulder",2.67,.28}}
local CASH={{"LeftUpperArm","LeftShoulder",1.35,-.15},{"RightUpperArm","RightShoulder",1.35,.15}}
local POINT={{"RightUpperArm","RightShoulder",1.52,0}}
function A.gestures(dt)
local ch=player.Character
if ch then bend(ch,"legs",LEGS,S.crouch and street.on and 1 or 0,dt)end
for _,p in ipairs(Players:GetPlayers())do if p~=player and p.Character then bend(p.Character,"legs",LEGS,p:GetAttribute("Crouch")and 1 or 0,dt)end end
for _,m in ipairs(A.enemies or MELEE)do
if m.Parent then
local h=m:GetAttribute("Hands")or 0
bend(m,"up",UP,h==1 and 1 or 0,dt)bend(m,"cash",CASH,h==2 and 1 or 0,dt)bend(m,"point",POINT,m:GetAttribute("Aim")and 1 or 0,dt)
end
end
end
pcall(function()run.PreSimulation:Connect(function(dt)A.gestures(min(dt,.1))end)end)
local job={}
A.job=job
local sign 
local function board(till)
if sign and sign.till==till then return sign end
if sign then sign.g:Destroy()sign=nil end
if not till then return end
local g=Instance.new("BillboardGui")g.Name="NYDTill"g.Size=UDim2.fromOffset(168,48)g.StudsOffset=V3(0,3.9,0)g.AlwaysOnTop=true g.MaxDistance=90 g.Adornee=till g.LightInfluence=0
local f=frame(g,0,0,168,48,P.dark,.25,9)
local a=text(f,10,5,100,18,"",12,P.fg,LEFT,true)local b=text(f,88,5,70,18,"",15,P.amber,RIGHT,true)
local back=frame(f,10,29,148,9,P.glass,.2,3)back.ClipsDescendants=true local fill=frame(back,0,0,0,0,P.amber,0)fill.Size=UDim2.fromScale(0,1)
g.Parent=player:FindFirstChild("PlayerGui")
sign={g=g,till=till,a=a,b=b,fill=fill}A.sign=sign
return sign
end
local function pointAt(p) 
local v=camera().CFrame local d=p-v.Position local look=v.LookVector
return math.deg(math.atan2(d.X,-d.Z)-math.atan2(look.X,-look.Z))
end
local function line(title,sub,far,at,part,color)
if not title then put(goal,"Visible",false)return end
put(goal,"Visible",true)put(goalText,"Text",title)put(goalSub,"Text",sub or "")put(goalFar,"Text",far or "")put(goalArrow,"Visible",at~=nil)
put(goalText,"TextColor3",rgb(color or P.fg))if at then goalArrow.Rotation=pointAt(at)end
put(goalBar,"Visible",part~=nil)if part then goalBar.Size=UDim2.fromOffset(300*clamp(part,0,1),3)end
local x=at and 40 or 14 local wide_=(far and 226 or 288)-x if goalText.Position.X.Offset~=x or goalText.Size.X.Offset~=wide_ then for _,t in ipairs({goalText,goalSub})do t.Position=UDim2.fromOffset(x,t.Position.Y.Offset)t.Size=UDim2.fromOffset(wide_,t.Size.Y.Offset)end end
end
local function metres(d)return tostring(floor(d*.28+.5)).." м"end
local tills,shopNet
task.spawn(function()tills=workspace:WaitForChild("MidtownRegisters",60)end)
task.spawn(function()
shopNet=c.root:WaitForChild("ShopVisit",60)A.shopNet=shopNet
if not shopNet then return end
shopNet.OnClientEvent:Connect(function(op,a,b,d)
if op=="paid"then
A.say(d=="part"and "КАССА ЗАКРЫТА"or "ДЕНЬГИ ВАШИ","+"..money(a),3.4,P.green)own(TILL,.8,1)
if typeof(b)=="Vector3"then job.sum=a job.spot=b job.out=job.door job.t=os.clock()if G.life then pcall(G.life.go,{kind="hide",icon="●",name="УКРЫТИЕ",p=b},true)end end
elseif op=="bag"then own(TILL,.8,1.05)A.say("МЕШОК "..tostring(b).." ИЗ 3","+"..money(a),1.8,P.green)
elseif op=="clean"then
A.say("ОГРАБЛЕНИЕ УДАЛОСЬ",money(a).."   •   БОНУС "..money(b),5,P.green)own(TILL,1,.9)
job.sum=nil job.spot=nil if G.life and G.life.nav and G.life.nav.kind=="hide"then G.life.go(nil)end
elseif op=="over"then
if job.spot and G.life and G.life.nav and G.life.nav.kind=="hide"then G.life.go(nil)end
job.sum=nil job.spot=nil if a then A.say(a,nil,2.6)end
elseif op=="say"then A.say(a,b,2.6)end
end)
end)
function A.robTick()
local now,t=os.clock(),clockS()
local _,hrp=character()
local mine,here
local pos=hrp and hrp.Position
if tills and pos and street.on then
for i,s in ipairs(R.stores)do
local q=s.frame:PointToObjectSpace(pos)
if abs(q.X)<23 and q.Z>-1 and q.Z<24 and q.Y>-1 and q.Y<10 then
here=i local till=tills:FindFirstChild("Till"..i)
if till then
job.door=(s.frame*CF(0,3,-3)).Position
local who,stage=till:GetAttribute("Robber")or 0,till:GetAttribute("Stage")or 0
if who==player.UserId and stage>0 then
mine=till
local b=board(till)local pause=till:GetAttribute("Pause")==true
local fear,got,all=till:GetAttribute("Fear")or 0,till:GetAttribute("Bag")or 0,max(1,till:GetAttribute("Total")or 1)
put(b.a,"Text",pause and "ЦЕЛЬТЕСЬ"or stage==1 and "СТРАХ"or "В МЕШКЕ")put(b.b,"Text",stage==2 and money(got)or floor(fear*100).."%")
put(b.a,"TextColor3",rgb(pause and P.red or P.fg))b.fill.Size=UDim2.fromScale(stage==1 and fear or got/all,1)
line(pause and "ДЕРЖИТЕ КАССИРА НА ПРИЦЕЛЕ"or stage==1 and "КАССИР ИСПУГАН"or "КАССИР СОБИРАЕТ ДЕНЬГИ",pause and "ИНАЧЕ ОН ЗАКРОЕТ КАССУ"or stage==1 and "НЕ ОПУСКАЙТЕ ОРУЖИЕ"or "ТРЕВОГА: ПОЛИЦИЯ ЕДЕТ",stage==2 and money(got)or nil,nil,stage==1 and fear or got/all,pause and P.red or P.fg)
elseif shopNet and stage==0 and not job.sum then
local clerk=workspace:FindFirstChild("Clerk_"..i)local head=clerk and clerk:FindFirstChild("Head")
local held=A.held()
local ready=till:GetAttribute("Staff")==true and(till:GetAttribute("NextOpen")or 0)<=t
if head and held and ready and street.scripted and not closed()and R.holdUp(held,true)then
local v=camera().CFrame local d=head.Position-V3(0,1,0)-v.Position
if d.Magnitude<34 and v.LookVector:Dot(d.Unit)>.988 then
job.since=job.since or now
if now-job.since>.3 and now>(job.ask or 0)then job.ask=now+.5 shopNet:FireServer("threat",i)end
else job.since=nil end
line("НАВЕДИТЕ ОРУЖИЕ НА КАССИРА","ОГРАБЛЕНИЕ НАЧНЁТСЯ САМО")
mine=false
end
end
end
break
end
end
end
if not mine and sign then board(nil)end
if mine==nil then
local bank=workspace:FindFirstChild("TideBank")
local q=bank and pos and street.on and R.bank.frame:PointToObjectSpace(pos)
if q and bank:GetAttribute("User")==player.UserId and abs(q.X)<40 and q.Z>-6 and q.Z<90 then
local stage,part=bank:GetAttribute("Stage")or 0,bank:GetAttribute("Part")or 0
job.door=(R.bank.frame*CF(0,3,-6)).Position
if stage==1 then mine=true line(bank:GetAttribute("Pause")and "ВЕРНИТЕСЬ К ПАНЕЛИ"or "ВЗЛОМ ХРАНИЛИЩА",bank:GetAttribute("Pause")and "ВЗЛОМ ОСТАНОВЛЕН"or "МОЖНО ОТСТРЕЛИВАТЬСЯ, НЕ УХОДИТЕ ДАЛЕКО",floor(part*100).."%",bank:GetAttribute("Pause")and(R.bank.frame*CF(7.7,4.7,56)).Position or nil,part,bank:GetAttribute("Pause")and P.red or P.fg)
elseif stage==2 then mine=true line("ЗАБЕРИТЕ ДЕНЬГИ","ПОДОЙДИТЕ К МЕШКАМ, ОСТАЛОСЬ:",tostring(bank:GetAttribute("Left")or 0),(R.bank.frame*CF(0,3,64)).Position)end
end
end
if mine==nil and job.sum and job.spot then
if player:GetAttribute("Getaway")==nil and now-job.t>1.5 then job.sum=nil job.spot=nil
else
local at=street.on and pos or c.car()local inside=street.on and here~=nil
if not inside then local q=street.on and pos and R.bank.frame:PointToObjectSpace(pos)if q and abs(q.X)<40 and q.Z>0 and q.Z<90 then inside=true end end
if at then
if inside and job.door then line("К ВЫХОДУ","ПОЛИЦИЯ УЖЕ ЕДЕТ",metres((job.door-at).Magnitude),job.door)
else
local d=(V3(job.spot.X,at.Y,job.spot.Z)-at).Magnitude local hid=player:GetAttribute("Getaway")or 1 
if d<14 then line(hid>=1 and "ПРЯЧЕТЕСЬ"or "ПОЛИЦИЯ РЯДОМ",hid>=1 and "НЕ ВЫХОДИТЕ ИЗ УКРЫТИЯ"or "СНАЧАЛА ОТОРВИТЕСЬ ОТ НЕЁ",nil,nil,max(0,hid-1),hid<1 and P.red or P.fg)
else line("В УКРЫТИЕ",player:GetAttribute("Lost")and "ВАС ПОТЕРЯЛИ ИЗ ВИДУ"or "ОТОРВИТЕСЬ ОТ ПОЛИЦИИ",metres(d),job.spot)end
end
mine=true
end
end
end
if mine==nil then line(nil)end
end
local function starsTick(now)
local n=clamp(player:GetAttribute("Wanted")or 0,0,5)
put(starRow,"Visible",n>0)
if n==0 then return end
local lost=player:GetAttribute("Lost")
local dim=lost and now%.7<.32
for i,t in ipairs(stars)do put(t,"TextTransparency",i>n and .78 or dim and .72 or 0)put(t,"TextColor3",i>n and rgb(P.sub)or rgb(P.amber))end
put(fadeBar,"Visible",type(lost)=="number")
if type(lost)=="number"then fadeFill.Size=UDim2.fromScale(clamp((lost-clockS())/(10+n*4),0,1),1)end
end
local function press(p,on,color)put(p.s,"Scale",on and .93 or 1)put(p.b,"BackgroundTransparency",on and .08 or p.alpha)p.e.Color=rgb(color or P.fg)p.e.Transparency=color and .1 or .55 end
function A.hudTick(dt,outside,held)
local now=os.clock()
local touch=A.mode=="touch"
local _,hrp,hum=character()
put(vital,"Visible",hum~=nil and street.on)put(card,"Visible",outside)
if hum then
local hp,ar=clamp(hum.Health/max(1,min(100,hum.MaxHealth)),0,1),clamp((player:GetAttribute("Armor")or 0)/100,0,1)
put(hpText,"Text",tostring(math.ceil(hp*100)))
for i,b in ipairs({healthBar,armorBar})do
local v=i==1 and hp or ar
if v~=b.now then b.now=v b.fill.Size=UDim2.fromScale(v,1)b.wait=now+.35 end
if b.late<v then b.late=v b.trail.Size=UDim2.fromScale(v,1)elseif b.late>v and now>(b.wait or 0)then b.late=max(v,b.late-dt*.9)b.trail.Size=UDim2.fromScale(b.late,1)end
end
local low=hp<=.3 and hp>0
healthBar.fill.BackgroundColor3=rgb(low and P.red or hp<.55 and P.amber or P.green)put(hpText,"TextColor3",rgb(low and P.red or P.fg))put(armorBar.back,"Visible",ar>0)
S.hurt=max(0,S.hurt-dt*1.5)
local k=max(S.hurt*.75,low and street.on and .32+.14*sin(now*5)or 0)
put(vig,"Visible",k>.02)if k>.02 then for _,f in ipairs(edges)do f.BackgroundTransparency=1-k end end
end
if card.Visible then
if A.cardFor~=(held or false)then
A.cardFor=held or false
if A.cardIcon then A.cardIcon.Parent=nil A.cardIcon=nil end
local show_=held or A.arsenal()[A.last or "pistol"]
if show_ then A.cardIcon=icon(show_)A.cardIcon.Parent=shelf A.cardIcon.ImageTransparency=held and 0 or .6 end
nameText.Text=held and(held:GetAttribute("Title")or "")or "ДОСТАТЬ ОРУЖИЕ"nameText.Size=UDim2.fromOffset(held and 112 or 170,14)
end
if held then
local melee=held:GetAttribute("Melee")
local n,stock=melee and 0 or magOf(held),held:GetAttribute("Stock")or 0
put(magText,"Text",melee and ""or tostring(n))put(stockText,"Text",melee and ""or tostring(stock))
put(magText,"TextColor3",rgb(n==0 and P.red or n<=max(1,(held:GetAttribute("Mag")or 0)*.25)and P.amber or P.fg))
local hot=(held:GetAttribute("LockUntil")or 0)>clockS()
put(modeText,"Text",hot and "ПЕРЕГРЕВ"or melee and "БЛИЖНИЙ"or n==0 and stock==0 and "НЕТ ПАТРОНОВ"or held:GetAttribute("LoadingUntil")and "ЗАРЯДКА"or held:GetAttribute("Auto")and "АВТО"or "ОДИНОЧН.")
put(modeText,"TextColor3",rgb((hot or n==0 and stock==0 and not melee)and P.red or P.amber))
else put(magText,"Text","")put(stockText,"Text","")put(modeText,"Text","")end
end
local armed=held~=nil and touch and not A.strip
put(pads.fire.b,"Visible",armed)put(pads.aim.b,"Visible",armed and not held:GetAttribute("Melee")and held:GetAttribute("Kind")~="grenade")put(pads.reload.b,"Visible",armed and not held:GetAttribute("Melee"))
put(pads.left.b,"Visible",armed and pads.left.wanted==true and not(G.life and G.life.hot))put(pads.crouch.b,"Visible",touch and outside and not A.strip)
if armed then
local f,l=false,false for _,t in pairs(A.touches)do if t.kind=="fire"then f=true elseif t.kind=="left"then l=true end end
press(pads.fire,f)press(pads.left,l)press(pads.aim,street.aiming,street.aiming and P.amber or nil)
press(pads.reload,held:GetAttribute("LoadingUntil")~=nil,held:GetAttribute("LoadingUntil")and P.amber or nil)
end
if pads.crouch.b.Visible then press(pads.crouch,S.crouch,S.crouch and P.amber or nil)put(crouchIcon,"Rotation",S.crouch and 180 or 0)end
local sighted=held~=nil and street.on and not S.scoped
put(cross,"Visible",sighted)
if sighted then
local pellets=held:GetAttribute("Pellets")or 1
local melee=held:GetAttribute("Melee")
local cone=melee and .01 or Arms.cone(held:GetAttribute("Spread")or .004,pellets,S.ads>.6,S.speed,S.crouch,S.bloom,held:GetAttribute("Hip"))
local px=cone/math.tan(math.rad(camera().FieldOfView/2))*(A.h or 400)/2
S.gap=S.gap and S.gap+(px-S.gap)*min(1,dt*16)or px
local g_=floor(3+S.gap+4.5+.5)
for i,b in ipairs(bars)do put(b,"Visible",not melee)b.Position=UDim2.fromOffset(1+(i==3 and -g_ or i==4 and g_ or 0),1+(i==1 and -g_ or i==2 and g_ or 0))end
put(wide,"Visible",pellets>1)if pellets>1 then local d=floor(S.gap*2)wide.Size=UDim2.fromOffset(d,d)for _,b in ipairs(bars)do b.Visible=false end end
local col=rgb(S.enemy and P.red or P.fg)
if S.col~=col then S.col=col for _,b in ipairs(bars)do b.BackgroundColor3=col end dot.BackgroundColor3=col wideEdge.Color=col end
end
local on=now<S.marker and street.on put(mark,"Visible",on)
if on then
local kill=S.markKind>=3 local k=clamp((now-S.markFrom)/.09,0,1)local r=(kill and 17 or 12)+(1-k)*(kill and 9 or 5)
for i,t in ipairs(ticks)do local a=pi/4+i*pi/2 t.Position=UDim2.fromOffset(20+cos(a)*r,20+sin(a)*r)t.Size=UDim2.fromOffset(kill and 14 or 10,kill and 4 or 2.5)t.BackgroundColor3=rgb(kill and P.red or S.markKind==2 and P.amber or P.fg)end
end
local till=held and held:GetAttribute("LoadingUntil")
if till then
local len=held:GetAttribute("Reload")or 1 local v=clamp(1-(till-clockS())/len,0,1)
if S.loadFor~=till then S.loadFor=till if not held:GetAttribute("Shells")then own(MAGOUT,.7,1)S.loadMid=true else own(MAGIN,.7,1.1)S.loadMid=false end end
if S.loadMid and v>.72 then S.loadMid=false own(held:GetAttribute("Long")and BOLT or MAGIN,.8,1)end
S.loadPart=v put(load_,"Visible",street.on)loadSet(v)
else S.loadPart=nil S.loadFor=nil put(load_,"Visible",false)end
for _,o in ipairs(arcs.list)do
local left=o.t-now put(o.f,"Visible",left>0 and street.on)
if left>0 then o.f.Rotation=pointAt(o.from)o.f.UIStroke.Transparency=left<.5 and 1-left/.5 or 0 end
end
if banner.Visible and now>(A.sayEnd or 0)then banner.Visible=false end
end
function A.tick(dt,outside)
local now=os.clock()
fxTick(dt)A.layout()
if now>(A.slowAt or 0)then A.slowAt=now+.1 if street.on or job.sum then A.robTick()elseif goal.Visible then line(nil)end if street.on then A.manyAt=(A.manyAt or 0)+1 if A.manyAt%2==0 then lookUp()end if not A.jumpDone and A.mode=="touch"then pcall(jumpSkin)if A.manyAt%20==0 then A.jumpDone=true end end end end
starsTick(now)
local ch,hrp,hum=character()
local held=outside and A.held()or nil
A.hudTick(dt,outside,held)
if not street.on or not hum or not hrp then if S.crouch then S.crouch=false end if A.strip then A.closeStrip()end return end
if A.strip and not outside then A.closeStrip()end
for io,t in pairs(A.touches)do
local e=io.UserInputState
if e==Enum.UserInputState.End or e==Enum.UserInputState.Cancel then A.touches[io]=nil street.firing=firing()
elseif t.hold and now>t.hold and t.kind=="card"and not A.strip and(t.last-t.start).Magnitude<14 then t.hold=nil A.openStrip()end
end
local cam=camera()
local moving=hum.MoveDirection.Magnitude>.35
local velocity=hrp.AssemblyLinearVelocity S.speed=V3(velocity.X,0,velocity.Z).Magnitude
local far=S.sprintKey or false
if A.mode=="touch"then for _,t in pairs(A.touches)do if t.kind=="move"then local d=t.last-t.start if d.Magnitude>58*(A.scaleNow or 1)and d.Y<-.4*d.Magnitude then far=true end end end end
if A.mode=="pad"and not moving then S.sprintKey=false end
S.sprint=outside and moving and far and not street.aiming and not street.firing and not street.mouseFire and now>(S.noSprint or 0)or false
if S.sprint and S.crouch then A.crouch(false)end
if S.crouch and(hum.Jump or not outside)then A.crouch(false)end
local want=S.crouch and Arms.CROUCH or S.sprint and Arms.SPRINT or held and(S.ads>.5 and Arms.AIM or Arms.RUN)or Arms.WALK
if abs(hum.WalkSpeed-want)>.05 then hum.WalkSpeed=want end
if not S.hip or S.hipFor~=hum then S.hip=hum.HipHeight S.hipFor=hum end
local hip=S.hip-(S.crouch and .365*S.hip or 0)
if S.hip>0 and abs(hum.HipHeight-hip)>.01 then hum.HipHeight+=(hip-hum.HipHeight)*min(1,dt*13)end
S.kick*=exp(-dt*14)S.fovKick*=exp(-dt*9)S.bloom=Arms.bloom(S.bloom,dt,0)
if now-(S.lastShot or 0)>.09 then local k=exp(-dt*6.5)S.pr*=k S.yr*=k end
if held then
if not street.scripted then
street.scripted=true
local rx,ry=cam.CFrame:ToOrientation()
street.pitch,street.yaw=clamp(rx,-.6,.6),ry S.pr,S.yr=0,0
cam.CameraType=Enum.CameraType.Scriptable
end
hum.AutoRotate=false
if A.mode~="touch"then local b=A.strip and Enum.MouseBehavior.Default or Enum.MouseBehavior.LockCenter if input.MouseBehavior~=b then input.MouseBehavior=b end if input.MouseIconEnabled~=(A.strip~=nil)then input.MouseIconEnabled=A.strip~=nil end end
if A.mode=="pad"then
local x,y=S.padX or 0,S.padY or 0 local m=min(1,V2(x,y).Magnitude)
if m>.14 then local k=((m-.14)/.86)^1.9/m*(A.slow or 1)*gain()*dt turn(-x*k*3.6,y*k*2.3)end
end
A.assist(dt)
local ads=street.pose(hum,hrp,held,dt)
local glass=held:GetAttribute("Scope")and(held:GetAttribute("Kind")=="tigr"or held:GetAttribute("Kind")=="polar")and ads>.72
if glass~=(S.scoped or false)then
S.scoped=glass or false scopeOn(S.scoped)
end
if glass or S.hid then S.hid=glass for _,p in ipairs(ch:GetDescendants())do if p:IsA("BasePart")then p.LocalTransparencyModifier=glass and 1 or 0 end end end
local rot=CFrame.fromOrientation(clamp(street.pitch+S.pr,-1.3,1.25),street.yaw+S.yr,0)
local narrow=clamp((A.w or 800)/(A.h or 400),.5,1)
local head=hrp.Position+V3(0,1.95,0)
local offset=rot*V3((1.95-.6*ads)*narrow,.45-.15*ads,(7.4-3.7*ads)*(1.25-.25*narrow))
if glass then offset=rot*V3(.05,-.1,-.4)end
local q=A.camParams if not q then q=RaycastParams.new()q.FilterType=Enum.RaycastFilterType.Exclude A.camParams=q end
if A.camFor~=ch or now>(A.camAt or 0)then A.camFor=ch A.camAt=now+1 q.FilterDescendantsInstances={ch,ny,bag,scene:FindFirstChild("PoliceCar")or ch,workspace:FindFirstChild("MidtownPatrol")or ch}end
local wall=not glass and workspace:Raycast(head,offset,q)
local eye=wall and head+offset.Unit*max(.06,wall.Distance-.48)or head+offset
local jolt=G.shake and S.fovKick or 0
cam.CFrame=CF(eye)*rot*CF(0,0,jolt*.03)*CA(0,0,S.yr*.35+(jolt>.05 and sin(now*61)*jolt*.0016 or 0))
local zoom=held:GetAttribute("Scope")and(glass and(held:GetAttribute("Kind")=="polar"and 13 or 17)or 40)or 50
local fov=70+(S.sprint and 6 or 0)+(zoom-70)*ads
cam.FieldOfView=(glass and S.wasGlass~=glass)and zoom or cam.FieldOfView+(fov-cam.FieldOfView)*min(1,dt*13)S.wasGlass=glass
if jolt>.05 and not glass then cam.FieldOfView=min(90,cam.FieldOfView+jolt*dt*18)end
hrp.CFrame=CF(hrp.Position)*CA(0,street.yaw,0)
if now>(A.nearAt or 0)then
A.nearAt=now+.08
local n=workspace:Raycast(hrp.Position+V3(0,.6,0),rot.LookVector*(held:GetAttribute("Long")and 3.6 or 2.4),q)A.near=n~=nil and not n.Instance:FindFirstAncestorOfClass("Model")
local _,hit=aimRay(held:GetAttribute("Range")or 300)local m,h=nil,nil if hit then m,h=humanOf(hit.Instance)end
S.enemy=h~=nil and h.Health>0 and(m:GetAttribute("Police")or m:GetAttribute("Guard")or m:GetAttribute("Cashier"))and true or false
end
S.block+=((A.near and S.ads<.5 and 1 or 0)-S.block)*min(1,dt*11)
A.pull()
else
if street.lastTool then street.release()end
if S.scoped or S.hid then S.scoped=false S.hid=false scopeOn(false)for _,p in ipairs(ch:GetDescendants())do if p:IsA("BasePart")then p.LocalTransparencyModifier=0 end end end
if street.scripted then
street.scripted=false
cam.CameraType=Enum.CameraType.Custom cam.CameraSubject=hum
end
hum.AutoRotate=true S.target=nil A.slow=1 S.want=0
if A.mode~="touch"and input.MouseBehavior~=Enum.MouseBehavior.Default then input.MouseBehavior=Enum.MouseBehavior.Default end
if not input.MouseIconEnabled then input.MouseIconEnabled=true end
cam.FieldOfView=cam.FieldOfView+(70+(S.sprint and 5 or 0)-cam.FieldOfView)*min(1,dt*8)
street.aiming=false for io,t in pairs(A.touches)do if t.kind~="move"and t.kind~="card"and t.kind~="done"then A.touches[io]=nil end end street.firing=false
end
end
function A.leave() 
A.closeStrip()street.clearInput()street.release()street.scripted=false S.crouch=false S.scoped=false scopeOn(false)S.hid=false
if S.hipFor and S.hipFor.Parent then S.hipFor.HipHeight=S.hip end S.hip=nil
local ch=player.Character if ch then for _,p in ipairs(ch:GetDescendants())do if p:IsA("BasePart")then p.LocalTransparencyModifier=0 end end end
if remote then remote:FireServer("stance",false)end
vig.Visible=false S.hurt=0 input.MouseIconEnabled=true
end
function A.reset()street.clearInput()street.release()S.crouch=false S.hip=nil S.shown=nil S.scoped=false S.hid=false scopeOn(false)A.jumpDone=nil A.cardFor=nil S.hurt=0 if remote then remote:FireServer("stance",false)end end
local function saveSet()
if A.saving then return end A.saving=true
task.delay(1.2,function()A.saving=nil if remote then remote:FireServer("prefs",set.look*1000+set.aim*100+set.assist*10+set.left)end end)
end
local function readSet()
local n=player:GetAttribute("ArmsPrefs")
if type(n)~="number"or A.saving then return end
set.look,set.aim,set.assist,set.left=clamp(floor(n/1000),1,5),clamp(floor(n/100)%10,1,5),floor(n/10)%10>0 and 1 or 0,n%10>0 and 1 or 0 A.laid=nil
end
player:GetAttributeChangedSignal("ArmsPrefs"):Connect(readSet)readSet()
function A.options()
return{
{text=function()return "ОБЗОР ПЕШКОМ   "..set.look.." / 5"end,act=function()set.look=set.look%5+1 saveSet()end},
{text=function()return "ОБЗОР В ПРИЦЕЛЕ   "..set.aim.." / 5"end,act=function()set.aim=set.aim%5+1 saveSet()end},
{text=function()return "ПОМОЩЬ ПРИЦЕЛА   "..(set.assist==1 and "ВКЛ"or "ВЫКЛ")end,act=function()set.assist=1-set.assist saveSet()end},
{text=function()return "ОГОНЬ СЛЕВА   "..(set.left==1 and "ВКЛ"or "ВЫКЛ")end,act=function()set.left=1-set.left A.laid=nil saveSet()end},
}
end
pcall(function()game:GetService("StarterGui"):SetCoreGuiEnabled(Enum.CoreGuiType.Health,false)end)
gui.Parent=player:WaitForChild("PlayerGui")
A.gui=gui A.layout()
player:GetAttributeChangedSignal("OnFoot"):Connect(A.closeStrip)
player:GetAttributeChangedSignal("InStore"):Connect(A.closeStrip)
return A
end
return Arms

end)() end
MODS.Career=function(game,script,require) return (function()

local Career={MAX=50}
local V,C,A=Vector3.new,CFrame.new,CFrame.Angles
function Career.need(n)return 150+75*(n-1)end 
function Career.level(xp)
local n=1
while n<Career.MAX and xp>=Career.need(n)do xp-=Career.need(n)n+=1 end
return n,xp,n<Career.MAX and Career.need(n)or 0
end
function Career.gift(n)return 500+250*n end 
Career.titles={
{1,"НОВИЧОК"},{3,"СОСЕД"},{5,"МЕСТНЫЙ"},{8,"СВОЙ ЧЕЛОВЕК"},{11,"ЗНАТОК УЛИЦ"},{14,"НОЧНОЙ ВОДИТЕЛЬ"},{17,"ЛЮБИМЕЦ БРОДВЕЯ"},{21,"ХОЗЯИН ПЕРЕКРЁСТКОВ"},
{25,"ЗВЕЗДА МЭДИСОН-АВЕНЮ"},{29,"ИМЯ НА АФИШЕ"},{33,"ЧЕЛОВЕК С ПЯТОЙ АВЕНЮ"},{37,"ДУША МИДТАУНА"},{41,"ЛЕГЕНДА ОСТРОВА"},{45,"ХРАНИТЕЛЬ НОЧИ"},{50,"КОРОЛЬ МАНХЭТТЕНА"},
}
Career.extra={ 
{"story","НОВЫЙ АДРЕС","Пройти историю «Первые сутки»"},{"theo","СОПЕРНИК ТЕО","Выиграть у Тео реванш"},{"city","ДРУГ ГОРОДА","Помочь всем восьмерым"},
{"week","ПОСТОЯННЫЙ ГОСТЬ","Закрыть задания семи дней"},{"guide","ЭКСКУРСОВОД","Открыть все места"},{"post","ПОЧТАЛЬОН","Найти все открытки"},
}
Career.paints={{5,0xD99A86,"РОЗОВОЕ ЗОЛОТО"},{10,0x8FE0C0,"МЯТА"},{16,0xB9A5E8,"ЛАВАНДА"},{22,0x9FD8F0,"ЛЁД"},{30,0xFF7B6B,"КОРАЛЛ"},{40,0xB6E03A,"ЛАЙМ"}} 
Career.PAINT0=12
function Career.paintLevel(i)local p=Career.paints[i-Career.PAINT0]return p and p[1]or 1 end
function Career.titleOf(level)local t for _,q in ipairs(Career.titles)do if level>=q[1]then t=q[2]end end return t end
function Career.titleName(id)for _,q in ipairs(Career.extra)do if q[1]==id then return q[2]end end end
Career.who={
oscar={name="ОСКАР",role="консьерж",color=0x5B78C9,skin=0xE8B992,hair=0xD9DDE2,coat=0x2B3A63,mark="cap"},
rita={name="РИТА",role="NIGHT OWL",color=0x2F9C86,skin=0xD79B6E,hair=0x3B2420,coat=0xF2C14E,mark="bun"},
theo={name="ТЕО",role="гонщик",color=0xE0622E,skin=0x8A5A3C,hair=0x16181C,coat=0xF4F6F8,mark="shades"},
sal={name="СЭЛ",role="таксист",color=0xE3A81C,skin=0xE3AE86,hair=0x6B6E73,coat=0x3C4A3E,mark="cap"},
ida={name="ИДА",role="фотограф",color=0x9A62D6,skin=0xF0C7A4,hair=0xB5472E,coat=0x20242C,mark="fringe"},
ashby={name="МИСТЕР ЭШБИ",role="коллекционер",color=0x7B5A3E,skin=0xEFC8A8,hair=0xF2F2EE,coat=0x4A2F2A,mark="moustache"},
nora={name="НОРА",role="скрипачка",color=0xC2436B,skin=0xF2CDAE,hair=0x1E1A22,coat=0x5A1E38,mark="bun"},
agnes={name="АГНЕС",role="ELM BAKES",color=0xD98AA6,skin=0xC98B62,hair=0x5B3A26,coat=0xFFFFFF,mark="hat"},
walter={name="УОЛТЕР",role="инженер на пенсии",color=0x4F8E9E,skin=0xE5B48E,hair=0xC4C8CC,coat=0x6B705C,mark="glasses"},
harry={name="ГАРРИ",role="рыбак",color=0x3E7FB8,skin=0xD9A27C,hair=0x8A6B4A,coat=0xD8A02E,mark="beard"},
}
Career.first={id="first",who="oscar",title="ПЕРВЫЕ СУТКИ",xp=300,reward="story",steps={
{kind="phone",goal="Откройте телефон, он рядом с деньгами",cash=250,xp=30,
say={{"oscar","Здравствуйте! Это Оскар, консьерж. Ключи на крючке, лифт не скрипит, соседи почти не жалуются. Добро пожаловать в Нью-Йорк."}}},
{kind="park",goal="Спуститесь на лифте в паркинг",cash=250,xp=30,
say={{"oscar","В паркинге под домом стоит ваша первая машина. Невысокая, зато честная: обещает ровно столько, сколько может."}}},
{kind="drive",goal="Подойдите к машине и выезжайте",cash=500,xp=40,
say={{"oscar","Ворота открываются сами. Прошлый жилец об этом не знал, поэтому ворота у нас новые."}}},
{kind="go",spot="store1",r=48,stop=true,name="NIGHT OWL",goal="Доехать до NIGHT OWL на Шестой авеню",cash=750,xp=60,
say={{"rita","Привет! Я Рита, держу магазин NIGHT OWL на Шестой авеню. Оскар говорит, в доме появился человек с машиной. Загляни, есть дело на пять минут."}}},
{kind="go",spot="race1",r=48,stop=true,name="ТЕО",goal="Отвезти булочки Тео на Таймс-сквер",time=70,bonus=500,cash=1000,xp=80,
say={{"rita","Держи коробку: булочки с корицей, шесть штук. Их ждёт Тео у стартовой линии на Таймс-сквер. Успеешь, пока тёплые, — будет премия."}},
ok={"theo","Ещё тёплые! Премию Рита уже отправила. А я теперь должен тебе гонку."},
late={"theo","Остыли, но булочка остаётся булочкой. Спасибо! Теперь я должен тебе гонку."}},
{kind="event",event="race",spot="race1",name="СТАРТ ГОНКИ",goal="Встать на старт и проехать гонку с Тео",gift=500,cash=2000,xp=120,
say={{"theo","Булочек было шесть, осталось четыре, и я готов. Взнос за тебя уже у организаторов. Правило одно: кто проиграл, тот хвалит машину победителя."}},
ok={"theo","Признаю: машина у тебя чудесная. Только моей не говори, что я это написал."},
late={"theo","Отличный заезд! Скажу честно: на третьем повороте я испугался. Реванш всегда в силе."}},
{kind="card",card=1,at={2962,628},name="ПИРС SUTTON",goal="Пройти пешком до конца пирса SUTTON, найти открытку",cash=1500,xp=80,
say={{"rita","Теперь выдохни. Съезди на пирс SUTTON, оставь машину и дойди пешком до самого конца. Там лучший вид на Ист-Ривер. И, говорят, кто-то оставляет открытки."}}},
{kind="go",spot="dealer_auto",r=78,foot=true,name="BROADWAY AUTO",goal="Зайти пешком в автосалон BROADWAY AUTO",cash=1000,xp=80,
say={{"rita",{dawn="Застать рассвет на пирсе — это надо уметь. Солнце тут встаёт прямо из воды и сразу берётся за работу. Береги открытку, она не последняя.",
day="Днём с пирса видно всё, даже то, что хотелось забыть дома. Береги открытку, она не последняя.",
dusk="Солнце садится за спиной, а горят окна на том берегу. Каждый вечер бесплатно. Береги открытку, она не последняя.",
night="Ночью река чёрная, и город в ней помещается дважды. Береги открытку, она не последняя."}},
{"theo","Кстати, о мечтах. В салоне BROADWAY AUTO новые машины. Смотреть можно бесплатно, я проверял раз сорок."}}},
{kind="goal",goal="Выбрать в телефоне, на что копить",cash=500,xp=60,
say={{"theo","Ну что, какая? Отметь её в телефоне, на странице «Сегодня». Проверено: с целью копится быстрее, а лишний кофе покупается реже."}}},
{kind="home",goal="Вернуться домой: кнопка «ДОМОЙ»",cash=5000,xp=150,
say={{"oscar","Свет в холле включён, почта разобрана. Возвращайтесь: кнопка «ДОМОЙ» покажет дорогу, а второе нажатие довезёт до двери."}}},
},
fin={{"oscar","Вот и первые сутки. Я прикрутил на дверь табличку с вашим именем. Чуть криво, но от души. Дальше город ваш."},
{"rita","По всему городу живут люди со своими историями. Загляни в телефон: им как раз нужен кто-то с машиной."}}}
Career.side={
{id="medal",who="sal",title="МЕДАЛЬОН",hook="Таксист потерял самое ценное, что есть у жёлтой машины",at="fuel",xp=200,steps={
{kind="go",spot="store6",r=48,stop=true,name="STACK HOUSE",goal="Спросить о медальоне в STACK HOUSE",
say={{"sal","Медальон! Жестянка с капота, без неё такси просто жёлтая машина. Утром я был в STACK HOUSE и в NIGHT OWL. Начни с бургерной: там я говорил громче всего."}}},
{kind="go",spot="store1",r=48,stop=true,name="NIGHT OWL",goal="Спросить о медальоне в NIGHT OWL",
say={{"sal","Нашли только мою кепку? Тоже хорошо, я её с весны ищу. Значит, NIGHT OWL."}}},
{kind="go",spot="store4",r=56,stop=true,name="СЭЛ",goal="Вернуть медальон Сэлу на заправку",cash=3000,
say={{"rita","Лежал у кассы, я им дверь подпирала. Передай Сэлу: хороший медальон, тяжёлый."}}}},
fin={{"sal","Сорок лет за рулём, а радуюсь, как в первый день. Правда, первый день я весь простоял в пробке."}}},
{id="light",who="ida",title="ХОРОШИЙ СВЕТ",hook="Фотограф ловит свет, а свет никого не ждёт",at="coffee",xp=220,steps={
{kind="go",at={3032,3108},r=26,foot=true,stop=true,hours={{5,8},{17,21}},name="ПИРС MURRAY",goal="Встать на краю пирса MURRAY с 5 до 8 или с 17 до 21 часа",
say={{"ida","Мне нужен человек в кадре: маленький, спокойный, на краю пирса MURRAY. Свет хорош с пяти до восьми утра и с пяти до девяти вечера. Час здесь длится минуту, ждать недолго."}}},
{kind="go",spot="store2",r=48,stop=true,name="ИДА",goal="Вернуться к Иде, она у MORROW",cash=3000,
say={{"ida","Есть! Я снимала издалека, вон с той крыши. У тебя очень задумчивая спина. Приезжай, покажу."}}}},
fin={{"ida","Смотри: река, свет и маленькая фигура. Назову снимок «Кто-то приехал». Это про тебя."}}},
{id="memory",who="ashby",title="МАШИНА ПАМЯТИ",hook="Коллекционер ищет машину своей молодости",at="gems",xp=300,steps={
{kind="go",spot="store3",r=48,stop=true,car="ironvale",name="МИСТЕР ЭШБИ",goal="Приехать к мистеру Эшби на {ironvale}",cash=6000,
say={{"ashby","Покупать я ничего не буду, мне нужно только посмотреть. {ironvale}. На такой я в шестьдесят девятом опоздал на собственную свадьбу. Покажете?"}}}},
fin={{"ashby","Тот же голос. Жена сказала тогда: раз опоздал на такой, прощаю. Возьмите, это за бензин и за память."}}},
{id="violin",who="nora",title="СКРИПКА",hook="До занавеса минута, а скрипка осталась на Пятой авеню",at="stage",xp=220,steps={
{kind="go",spot="store2",r=48,stop=true,name="MORROW",goal="Забрать скрипку в кофейне MORROW",
say={{"nora","Беда: я у театра, а скрипка в кофейне MORROW на Пятой авеню. Мы там пили какао. Мы — это я и скрипка."}}},
{kind="go",at={-1000,1850},r=62,stop=true,time=62,bonus=1500,name="ТЕАТР",goal="Привезти скрипку к театру",cash=2000,
say={{"nora","Она у тебя? Занавес через минуту! Только не тряси, она обидчивая."}},
ok={"nora","Успели! Слышишь тишину? Это зал затаил дыхание. Сейчас я её испорчу."},
late={"nora","Занавес задержали: дирижёр искал очки. Они были на нём. Всё равно спасибо!"}}}},
{id="cake",who="agnes",title="ТРИ ЯРУСА",hook="Свадебный торт и ни одного лишнего толчка",at="bakery",xp=220,steps={
{kind="go",at={-490,6},r=64,stop=true,gentle=true,bonus=2000,name="СВАДЬБА",goal="Довезти торт к южному входу в парк и не помять машину",cash=2000,
say={{"agnes","Торт в три яруса, свадьба в Центральном парке, жених уже нервничает. Вези так, будто на заднем сиденье спит котёнок."}},
ok={"agnes","Ни трещинки! Невеста плачет, но это правильные слёзы."},
late={"agnes","Верхний ярус теперь нижний. Невеста говорит, что так даже интереснее. Половину гонорара я отстояла."}}}},
{id="again",who="theo",title="РЕВАНШ",hook="Тео уверен, что в прошлый раз ему просто не повезло",at="start",xp=350,reward="theo",steps={
{kind="event",event="race",id="race3",win=true,spot="race3",name="БОЛЬШОЙ КРУГ",goal="Выиграть гонку «Большой круг»",cash=4000,
say={{"theo","Большой круг. Едем столько раз, сколько нужно, пока один из нас не признает очевидное. Я там знаю каждый люк. Два люка знают меня."}}}},
fin={{"theo","Хорошо, признаю очевидное. Теперь у тебя есть титул, а у меня новая отговорка."}}},
{id="camera",who="walter",title="ТОЧНОСТЬ",hook="Инженер на пенсии проверяет, не врёт ли его камера",at="radar",xp=220,steps={
{kind="event",event="radar",id="radar4",speed=200,spot="radar4",name="РАДАР",goal="Проехать радар на Парк-авеню быстрее 200 км/ч",cash=2500,
say={{"walter","Сорок лет я настраивал дорожные камеры. Эта, на Парк-авеню, была последней. Проверим, не врёт ли? Нужно больше двухсот. Штраф, если что, я выпишу себе."}}}},
fin={{"walter","Точность до километра. Сорок лет, и ни разу не ошиблась. Совсем как моя жена."}}},
{id="quiet",who="harry",title="ТИХАЯ ВОДА",hook="Рыбак уверен, что рыба чувствует настроение",at="pier",xp=200,steps={
{kind="event",event="fish",need=4,spot="fish5",name="РЫБАЛКА",goal="Вытащить из реки четыре улова",cash=2000,
say={{"harry","Рыба чувствует, кто торопится. Закинь удочку четыре раза и ни о чём не думай. О рыбе тоже: она это замечает."}}}},
fin={{"harry","Видишь, тишина тоже ловится. Держи, это твоя доля за молчание."}}},
}
Career.byId={first=Career.first}for _,m in ipairs(Career.side)do Career.byId[m.id]=m end
Career.react={ 
car={"theo","Новая машина! Заведи и просто послушай минуту. Я так делаю каждый раз, соседи привыкли."},
home={"oscar","Вещи уже в пути, а цветок с подоконника я перевёз лично. Он ехал впереди и пристёгнутым."},
goal={"oscar","Получилось: сначала строчка в телефоне, теперь настоящий ключ. Выбирайте следующую цель, свободные крючки у меня ещё есть."},
bust={"rita","Слышала сирены и сразу подумала о тебе. Кофе за счёт заведения, совет тоже: сначала тормози, потом спорь."},
robbery={"oscar","Заходили двое в форме, спрашивали о вас. Я сказал, что вы очень вежливы. Это чистая правда."},
fade={"theo","Вторая победа за день на той же трассе стоит меньше: организаторы тоже считают деньги. Завтра приз снова полный, а трасс в городе четыре."},
chain={"theo","Видел, как ты проходишь между машинами. Я закрыл глаза, а ведь я просто стоял на тротуаре."},
jump={"rita","Мимо моего окна пролетел человек с парашютом. Если это ты, я машу рукой!"},
level5={"rita","Мне звонят и спрашивают, кто это так ездит. Отвечаю: сосед. И немного важничаю."},
level10={"theo","Десятый уровень! Меня на заправке спросили, знаком ли я с тобой. Я сделал вид, что это ты со мной знаком."},
level25={"oscar","О вас говорят в лифте. В нашем доме это выше, чем в газете."},
level50={"oscar","Мэр просил ключи от города. Я ответил, что они уже у вас."},
cards5={"rita","Пять открыток! Почерк знакомый, но пока не скажу чей. Ищи дальше."},
cards20={"oscar","Значит, вы нашли все двадцать. Я писал их много лет назад, по одной в день, и оставлял там, где она бывала. В пятницу место рядом со мной не пустовало. Элис передаёт вам пирог с вишней. И спасибо."},
places={"ida","Все места города, и ни одного пропущенного. Теперь экскурсии можешь водить ты, а я буду снимать."},
city={"rita","Весь город спрашивает, кто ты. Я отвечаю: покупатель. Но горжусь."},
week={"oscar","Семь дней вместе. Я завёл на вас отдельную чашку."},
day1={"oscar","С возвращением. Всё на месте, даже погода."},
day2={"rita","Новый день! Кофе свежий, булочки тоже, а дел в телефоне ровно три."},
day3={"theo","Утро начинается с разгона. Потом можно кофе."},
day4={"oscar","Лифт просил передать, что скучал. Лифты редко такое говорят."},
}
Career.idle={ 
oscar={"Доброго дня. Или ночи: здесь легко сбиться.","Посылок нет, но приятный день возможен.","Соседи сверху купили барабан. Держитесь.","Дверь придержу, лифт уговорю."},
rita={"Кофе свежий, новости вчерашние.","Если ищешь смысл, он на третьей полке, за печеньем.","Ночью город честнее. И очередь короче.","Оскар опять спрашивал, есть ли у тебя ужин."},
theo={"Я не опаздываю. Я беру разгон.","Слышишь мотор? Вот и я не слышу. Значит, всё хорошо.","Третий поворот здесь злопамятный.","Машину лучше мыть, чем оправдывать."},
}
function Career.line(id)
local a,b,d,e=table.unpack(string.split(tostring(id),":"))
if a=="r"then local r=Career.react[b]return r and r[1],r and r[2]end
local m=Career.byId[a]
if not m then return end
local t
if b=="fin"then t=m.fin and m.fin[tonumber(d)or 0]
else
local s=m.steps[tonumber(b)or 0]
if s then if d=="ok"or d=="late"then t=s[d]else t=s.say and s.say[tonumber(d)or 0]end end
end
if not t then return end
if type(t[2])=="table"then return t[1],t[2][e]or t[2].day end
return t[1],t[2]
end
function Career.fill(text,Motors) 
return(text:gsub("{([%w_]+)}",function(id)for _,m in ipairs(Motors)do if m.id==id then return(m.title or m.name).." "..(m.series or "")end end return id end))
end
Career.places={
{"times","ТАЙМС-СКВЕР",-1200,1850,95,"До 1904 года площадь называлась Лонгакр. Новое имя ей дала газета, которая сюда переехала."},
{"subway","ВХОД В МЕТРО",-1345,2009,48,"Метро открылось в 1904 году и почти никогда не закрывается: поезда ходят всю ночь."},
{"stage","ТЕАТРАЛЬНЫЙ КВАРТАЛ",-960,1850,70,"Бродвейским театр считают не по адресу, а по размеру: в зале должно быть не меньше пятисот мест."},
{"broadway","БРОДВЕЙ",-1380,3300,85,"Самая старая дорога острова: по этой тропе ходили задолго до первых небоскрёбов."},
{"sixth","ШЕСТАЯ АВЕНЮ",-640,3350,85,"С 1945 года она официально зовётся авеню Америк, но в городе по-прежнему говорят «Шестая»."},
{"bryant","БРАЙАНТ-ПАРК",-640,2790,75,"Под лужайкой парка прячутся книги: там подземное хранилище городской библиотеки."},
{"steam","ПАР ИЗ-ПОД ЗЕМЛИ",170,2600,75,"Пар над люками идёт от городской сети труб. Она греет дома Манхэттена с 1882 года."},
{"grid","СЕТКА УЛИЦ",490,2600,75,"Прямые улицы придумали в 1811 году. На плане их было 155, хотя город занимал только край острова."},
{"diamond","АЛМАЗНЫЙ РЯД",170,1450,60,"По соседству квартал, через который проходит большая часть бриллиантов страны."},
{"cathedral","СОБОР СВЯТОГО ПАТРИКА",170,1290,62,"Когда собор закончили в 1878 году, шпилей у него не было. Их достроили через десять лет."},
{"rink","РОКФЕЛЛЕР-ПЛАЗА",-205,1100,75,"Каток на площади открыли в 1936 году как временный. Временный он до сих пор."},
{"fifth","ПЯТАЯ АВЕНЮ",170,720,85,"Отсюда считают дома: к западу от Пятой авеню улицы «западные», к востоку «восточные»."},
{"rowhouse","РЯД МИЛЛИАРДЕРОВ",490,445,80,"Здесь стоят самые стройные небоскрёбы мира: один из них в 24 раза выше собственной ширины."},
{"south","ЮЖНЫЙ ВХОД В ПАРК",-490,0,80,"В парке видели больше двухсот видов птиц: для перелётных стай он зелёный остров посреди камня."},
{"tower","CENTRAL PARK TOWER",-985,0,85,"Прообраз этой башни — самый высокий жилой дом на Земле: 472 метра."},
{"park","ЦЕНТРАЛЬНЫЙ ПАРК",-130,-1210,130,"Парк полностью рукотворный: пруды вырыли, холмы насыпали, а деревья привезли."},
{"madison","МЭДИСОН-АВЕНЮ",810,2250,85,"Имя этой авеню стало означать рекламу: в середине XX века здесь работали главные агентства страны."},
{"parkave","ПАРК-АВЕНЮ",1200,1450,85,"Под авеню идут поезда: её построили над железной дорогой."},
{"p432","PARK 432",1200,663,80,"В высоких башнях оставляют пустые этажи: ветер проходит насквозь, и дом меньше качается."},
{"terminal","ВОКЗАЛ ГРАНД-СЕНТРАЛ",1200,2820,80,"Созвездия на потолке главного зала нарисованы зеркально. Заметили это уже после открытия."},
{"spire","ХРОМОВЫЙ ШПИЛЬ",1840,3024,85,"У прообраза этой башни шпиль тайно собрали внутри и подняли наверх всего за полтора часа."},
{"third","ТРЕТЬЯ АВЕНЮ",1840,1480,85,"До 1955 года над этой улицей гремела надземная железная дорога."},
{"empire","ЭМПАЙР-СТЕЙТ",-71,4250,95,"Построен за 410 дней. Молния бьёт в его шпиль больше двадцати раз в год."},
{"s34","34-Я УЛИЦА",620,4250,85,"Каждый ноябрь сюда приходит парад с надувными великанами. Первые появились в 1927 году."},
{"tanks","БАКИ НА КРЫШАХ",-2010,3650,85,"Деревянные баки на крышах работают до сих пор: они держат воду для верхних этажей."},
{"kitchen","АДСКАЯ КУХНЯ",-2010,2250,85,"Так зовут кварталы к западу отсюда. Откуда взялось имя, спорят больше ста лет."},
{"hudson","НАБЕРЕЖНАЯ ГУДЗОНА",-2768,1600,95,"Местные племена звали Гудзон рекой, которая течёт в обе стороны: прилив поднимается вверх на 240 километров."},
{"yorkville","ПИРС YORKVILLE",2990,-674,80,"Йорквилл долго говорил по-немецки и по-венгерски: здесь селились пивовары и пекари."},
{"river","ПИРС SUTTON",2990,628,80,"Ист-Ривер на самом деле не река, а пролив: течение меняет направление несколько раз в день."},
{"port","ПОРТ НА ПИРСЕ 36",2990,1990,85,"Город вырос из порта: в середине XX века эта гавань была самой загруженной в мире."},
{"murray","ПИРС MURRAY",2990,3108,80,"По легенде, в 1776 году хозяйка усадьбы на этом холме так долго угощала офицеров чаем, что армия противника успела уйти."},
{"bellevue","ПИРС BELLEVUE",2990,3945,80,"Часть берега насыпана из обломков английского Бристоля: в войну их привозили кораблями вместо балласта."},
}
Career.cards={
{"ПИРС SUTTON",3048,0,628,"Э., здесь ветер унёс вашу перчатку, а вы засмеялись. С тех пор ищу повод написать. О."},
{"ПИРС YORKVILLE",3026,0,-674,"Э., на этом пирсе пекарь кормит чаек вчерашним хлебом. Чайки жалуются, но не улетают. О."},
{"ПИРС MURRAY",3026,0,3110,"Э., мимо прошёл буксир с названием вашей улицы. Я снял шляпу. О."},
{"ПИРС BELLEVUE",3047,0,3946,"Э., здесь тише всего. Слышно, как город думает, чем бы пошуметь. О."},
{"СЕВЕР ПАРКА",-300,0,-1130,"Э., белка украла мой бутерброд и посмотрела так, будто виноват я. О."},
{"ПОЛЯНА В ПАРКЕ",420,0,-420,"Э., дети запускали змея. Он зацепился за облако, честное слово. О."},
{"РОКФЕЛЛЕР-ПЛАЗА",-60,.6,1036,"Э., я упал на катке три раза. Один раз красиво. О."},
{"СТУПЕНИ СОБОРА",202,0,1322,"Э., колокола начали ровно в ту минуту, когда я решился вам позвонить. Принял это за совет. У вас было занято. О."},
{"ВОКЗАЛ ГРАНД-СЕНТРАЛ",1232,0,2850,"Э., стою под часами уже час. Никого не жду, просто здесь все кого-то встречают. О."},
{"У ВХОДА В МЕТРО",-1328,0,2032,"Э., ехал не в ту сторону сорок минут. Впервые в жизни не расстроился. О."},
{"ПОДНОЖИЕ ЭМПАЙР-СТЕЙТ",-150,0,4224,"Э., поднялся на самый верх, чтобы придумать первую фразу. Наверху её сдуло ветром. О."},
{"У ДВЕРЕЙ NIGHT OWL",-656,0,1532,"Э., купил два кофе. Второй выпил сам, но думал о вас. О."},
{"У КОФЕЙНИ MORROW",194,0,712,"Э., здесь подают какао с двумя ложками. Подозрительно удобно. О."},
{"У ПЕКАРНИ ELM BAKES",1816,0,2130,"Э., пекарь спросил, кому пирог. Я покраснел, и он добавил вишни. О."},
{"У ВИТРИНЫ AURELLE",146,0,1398,"Э., смотрел на витрину с кольцами. Случайно. Минут двадцать. О."},
{"СКВЕР НА ВОСЬМОЙ",-2166,0,3030,"Э., на этой скамейке можно молчать вдвоём, и это не будет неловко. О."},
{"СКВЕР НА ЛЕКСИНГТОН",1443,0,2075,"Э., шахматист в сквере обыграл меня и сказал: вы думаете о другом. Он прав. О."},
{"НАБЕРЕЖНАЯ ГУДЗОНА",-2860,0,1700,"Э., солнце садится в Гудзон каждый вечер. Жаль смотреть одному. О."},
{"ПЛОЩАДКА НАД ПАРКОМ",-978,860,174,"Э., меня пустили на самый верх. Город отсюда размером с ладонь: хватит, чтобы подарить. О."},
{"У ТЕАТРА",-960,0,1876,"Э., два билета на пятницу, четвёртый ряд. Если не придёте, второе место займёт моя шляпа. О."},
}
function Career.day()return math.floor(os.time()/86400)end
function Career.hour()return((workspace:GetServerTimeNow()-(workspace:GetAttribute("DayEpoch")or 0))/60)%24 end
function Career.part(h)return h>=5 and h<9 and "dawn"or h>=9 and h<17 and "day"or h>=17 and h<20.5 and "dusk"or "night"end
local function byId(R,Life) 
if Career.map then return Career.map end
local t={}for _,s in ipairs(Life.spots(R))do t[s.id]=s end
Career.map=t
return t
end
function Career.at(R,Life,s) 
if s.at then return V(R.origin+s.at[1],0,s.at[2])end
local q=s.spot and byId(R,Life)[s.spot]
return q and V(q.p.X,0,q.p.Z)
end
function Career.stand(R,Life,key)
local store={fuel=4,coffee=2,gems=3,bakery=8,market=1}
if store[key]then local s=R.stores[store[key]]return s.frame*C(key=="fuel"and -11 or 8.5,0,-4.5)end
local map=byId(R,Life)
if key=="home"then return R.flats[1].door*C(8,0,-5)end
if key=="stage"then return C(R.origin-1000,0,1872)*A(0,0,0)end
if key=="start"then local s=map.race1 return C(s.p+V(7,0,-12))*A(0,math.pi/2,0)end
if key=="radar"then local s=map.radar4 return C(s.p+V(22,0,-26))*A(0,math.pi/2,0)end
if key=="pier"then local s=map.fish5 return C(s.p+V(-14,0,9))*A(0,math.pi/2,0)end
end
local function km(n)return n.." км"end
local WHEEL={
{kind="km",need=12,text="Проехать "..km(12),xp=150,cash=1500},
{kind="near",need=12,text="Разойтись впритирку 12 раз",xp=150,cash=1500},
{kind="chain",need=2500,text="Собрать цепочку на 2 500 очков",xp=170,cash=1700},
{kind="radar",need=3,text="Пройти три радара быстрее 150 км/ч",xp=150,cash=1500},
{kind="drift",need=2,text="Дважды получить звезду за дрифт",xp=170,cash=1700},
}
local DEED={
{kind="race",need=2,text="Доехать до финиша в двух гонках",xp=180,cash=1800},
{kind="fish",need=5,text="Вытащить из реки пять уловов",xp=150,cash=1500},
{kind="jump",need=1,text="Приземлиться с парашютом в круг",xp=170,cash=1700},
{kind="fence",need=1,text="Сдать машину скупщику",xp=180,cash=1800},
{kind="race",need=1,win=true,text="Выиграть одну гонку",xp=200,cash=2000},
}
local TOUR={ 
{"times","terminal","river"},{"broadway","park","port"},{"rink","empire","hudson"},{"cathedral","spire","bellevue"},{"bryant","p432","murray"},{"south","third","s34"},{"stage","madison","tanks"},
}
Career.ALL={cash=2500,xp=250,step=250,week=10000}
local placeBy={}for i,p in ipairs(Career.places)do placeBy[p[1]]=i end
Career.placeBy=placeBy
local shelf={}
function Career.tasks(day)
if shelf[day]then return shelf[day]end
local a=WHEEL[day%#WHEEL+1]
local b=DEED[(day*2+math.floor(day/#WHEEL))%#DEED+1]
local c
if day%4==3 then c={kind="walk",need=600,text="Пройти пешком 600 метров",xp=130,cash=1300}
else
local t=TOUR[day%#TOUR+1]
local names={}for i,id in ipairs(t)do names[i]=Career.places[placeBy[id]][2]end
c={kind="visit",need=3,places=t,text="Заехать: "..table.concat(names,"  •  "),xp=170,cash=1700}
end
shelf[day]={a,b,c}
return shelf[day]
end
local XP={race={250,170,120,60},fence=140,robbery=140,vault=500,fish=22,jump={60,110,180},star=60,pass=15,place=60,card=80,car=200,home=400}
Career.XP=XP
local CASH={place=250,card=400,guide=15000,post=25000,city=10000}
Career.CASH=CASH
local FADE={1,.6,.4}
function Career.server(c)
local R,Life,Motors,Economy,PRICES=c.R,c.Life,c.Motors,c.Economy,c.PRICES
local K={}
local net=Instance.new("RemoteEvent")net.Name="CareerNet"net.Parent=c.store
local S={} 
local flats={}for _,f in ipairs(R.flats)do flats[f.id]=f end
local cars={}for i,m in ipairs(Motors)do if not m.hidden and not m.street and m.id then cars[m.id]=m end end
local spotOf=byId(R,Life)
local first=Career.first
local function num(x,lo,hi,d)return type(x)=="number"and x==x and math.clamp(x,lo,hi)or d end
local function tab(x)return type(x)=="table"and x or{}end
local clean=setmetatable({},{__mode="k"}) 
local function book(p) 
local pr=c.profile[p]
if not pr then return end
pr.life=tab(pr.life)
local s=pr.life.career
if type(s)=="table"and clean[s]then return s end
s=tab(s)pr.life.career=s clean[s]=true
s.xp=math.floor(num(s.xp,0,1e7,0))
s.step=math.floor(num(s.step,1,#first.steps+1,1))
s.skip=s.skip==true or nil
for _,k in ipairs({"log","finds","cards","side","seen","titles","fade","been","stats"})do s[k]=tab(s[k])end
while#s.log>40 do table.remove(s.log,1)end
for _,k in ipairs({"prog","paid"})do local t=tab(s[k])s[k]={num(t[1],0,1e6,0),num(t[2],0,1e6,0),num(t[3],0,1e6,0)}end
s.day=num(s.day,0,1e6,0)s.days=math.floor(num(s.days,0,1e5,0))
if s.run~=nil then
local m=type(s.run)=="table"and Career.byId[s.run.id]
if not m or m==first or s.side[s.run.id]then s.run=nil
else s.run={id=s.run.id,step=math.floor(num(s.run.step,1,#m.steps,1)),n=num(s.run.n,0,1e6,0)}end
end
if s.goal~=nil and not(type(s.goal)=="string"and(cars[s.goal]or flats[s.goal]))then s.goal=nil end
if s.title~=nil and type(s.title)~="string"then s.title=nil end
return s
end
K.book=book
local function level(p)local s=book(p)return s and(Career.level(s.xp))or 1 end
K.level=level
local function mayPaint(p,i)return level(p)>=Career.paintLevel(i)end
K.mayPaint=mayPaint
local function hold(p)c.touch(p)local q=S[p]if q then q.ui=true end end
local function badge(p) 
local s=book(p)
if not s then return end
local n=Career.level(s.xp)
local t=s.title and s.titles[s.title]and Career.titleName(s.title)
if not t and s.title then local k=tonumber(s.title)if k and k<=n then for _,q in ipairs(Career.titles)do if q[1]==k then t=q[2]end end end end
t=t or Career.titleOf(n)
if p:GetAttribute("Level")~=n then p:SetAttribute("Level",n)end
if p:GetAttribute("Title")~=t then p:SetAttribute("Title",t)end
local tag=S[p]and S[p].tag
if tag and tag.Parent then tag.Text="УР. "..n.."  •  "..t end
end
local function feed(p,text) 
local q=S[p]
if not q or os.clock()-(q.fed or -99)<12 then return end
q.fed=os.clock()
for _,o in ipairs(c.players())do if o~=p then FIRE(net,o,"feed",p.DisplayName,text)end end
end
local function write(p,s,id) 
table.insert(s.log,id)
while#s.log>40 do table.remove(s.log,1)end
FIRE(net,p,"msg",id)hold(p)
end
local function react(p,s,key)if not s.seen[key]and Career.react[key]then s.seen[key]=1 write(p,s,"r:"..key)end end
local function pay(p,cash,why)if cash and cash>0 then Economy.add(p,cash,why or "story")end end
local function give(p,s,xp,why)
if xp<=0 then return end
local a=Career.level(s.xp)
s.xp=math.min(1e7,s.xp+xp)
local b=Career.level(s.xp)
FIRE(net,p,"xp",xp,s.xp,why)
if b>a then
local sum=0 for k=a+1,b do sum+=Career.gift(k)end
pay(p,sum,"level")
badge(p)
FIRE(net,p,"level",b,sum,a)
for _,k in ipairs({5,10,25,50})do if b>=k and a<k then react(p,s,"level"..k)end end
if math.floor(b/5)>math.floor(a/5)then feed(p,"УРОВЕНЬ "..b.."  •  "..Career.titleOf(b))end
end
hold(p)
end
local function title(p,s,id)if not s.titles[id]then s.titles[id]=1 FIRE(net,p,"title",id)hold(p)end end
local function current(s)
if s.run then local m=Career.byId[s.run.id]return m,s.run.step,m.steps[s.run.step]end
if not s.skip and s.step<=#first.steps then return first,s.step,first.steps[s.step]end
end
K.current=current
local function dents(p)local d,sum=c.damageAt[p]or 0,0 for _=1,6 do sum+=d%4 d=math.floor(d/4)end return sum end
local function begin(p,s) 
local q=S[p]
local m,k,step=current(s)
if q then q.since=os.clock()q.stay=0 q.dents=dents(p)q.hurt=false end
if not step then return end
for i,l in ipairs(step.say or{})do write(p,s,m.id..":"..k..":"..i..(type(l[2])=="table"and ":"..Career.part(Career.hour())or ""))end
pay(p,step.gift)
hold(p)
end
local function finish(p,s,good) 
local m,k,step=current(s)
if not step then return end
local q=S[p]
local cash=step.cash or 0
if good and step.bonus then cash+=step.bonus end
if good and step.ok then write(p,s,m.id..":"..k..":ok")elseif not good and step.late then write(p,s,m.id..":"..k..":late")end
pay(p,cash)
local over=k>=#m.steps
FIRE(net,p,"step",m.id,k,cash,over)
if step.xp then give(p,s,step.xp,"story")end
if not over then
if s.run then s.run.step=k+1 s.run.n=0 else s.step=k+1 end
begin(p,s)return
end
if m==first then s.step=k+1 else s.side[m.id]=1 s.run=nil end
for i in ipairs(m.fin or{})do write(p,s,m.id..":fin:"..i)end
if m.reward then title(p,s,m.reward)end
give(p,s,m.xp or 0,"story")
if m~=first then
local all=true for _,x in ipairs(Career.side)do all=all and s.side[x.id]~=nil end
if all and not s.titles.city then title(p,s,"city")pay(p,CASH.city)react(p,s,"city")end
end
if q then q.since=nil end
hold(p)
end
local function near(at,x,z,r)return(at.X-x)^2+(at.Z-z)^2<r*r end
local function out(p)return p:GetAttribute("NoCar")==false and not p:GetAttribute("OnFoot")end
local function inside(p)return p:GetAttribute("InApartment")or p:GetAttribute("InParking")or p:GetAttribute("InStore")or p:GetAttribute("Studio")end
local function check(p,s,q,at,foot,pace) 
local _,_,step=current(s)
if not step then return end
local kind=step.kind
if kind=="phone"then return q.opened or p:GetAttribute("InParking")or out(p),true
elseif kind=="park"then return p:GetAttribute("InParking")or out(p),true
elseif kind=="drive"then return out(p),true
elseif kind=="goal"then return s.goal~=nil,true
elseif kind=="card"then return s.cards["c"..step.card]~=nil,true
elseif kind=="home"then return(p:GetAttribute("InParking")or p:GetAttribute("InApartment"))and true,true
elseif kind=="go"and at and not inside(p)and at.Y<22 then
if step.gentle and not foot then local d=dents(p)if d>(q.dents or d)then q.hurt=true end q.dents=d end
if step.foot and not foot or step.car and(foot or c.driving(p)~=step.car)then return end
local to=Career.at(R,Life,step)
if not to or not near(at,to.X,to.Z,step.r)then return end
if step.stop and pace>(foot and 9 or 26)then return end
if step.hours then
local h,ok=Career.hour(),false for _,w in ipairs(step.hours)do ok=ok or h>=w[1]and h<w[2]end
if not ok then return end
end
local good=true
if step.time then good=q.since~=nil and os.clock()-q.since<=step.time end
if step.gentle then good=not q.hurt end
return true,good
end
end
local function matches(step,a,b,d) 
if step.id and step.id~=a then return false end
if step.win and b~=1 then return false end
if step.speed and(type(d)~="number"or d<step.speed)then return false end
return true
end
local function newDay(p,s)
local d=Career.day()
if s.day==d then return end
local before=s.day
s.day=d s.prog={0,0,0}s.paid={0,0,0}s.been={}s.fade={}
if before>0 and s.step>#first.steps then
local key="day"..(d%4+1)
write(p,s,"r:"..key)
end
hold(p)
end
local function task_(p,s,kind,value,a,b,d,most) 
for i,t in ipairs(Career.tasks(s.day))do
if t.kind==kind and s.paid[i]==0 and matches(t,a,b,d)then
local old=s.prog[i]
s.prog[i]=math.min(t.need,most and math.max(old,value)or old+value)
if s.prog[i]~=old then local q=S[p]if q then q.ui=true end end
if s.prog[i]>=t.need then
s.paid[i]=1
pay(p,t.cash,"task")
FIRE(net,p,"task",i,t.cash)
give(p,s,t.xp,"task")
if s.paid[1]+s.paid[2]+s.paid[3]==3 then
s.days+=1
local sum=Career.ALL.cash+Career.ALL.step*math.min(s.days,8)
if s.days%7==0 then sum+=Career.ALL.week end
pay(p,sum,"task")FIRE(net,p,"day",s.days,sum)
give(p,s,Career.ALL.xp,"task")
if s.days>=7 then title(p,s,"week")react(p,s,"week")end
end
hold(p)
end
end
end
end
local function event(p,kind,a,b,d)
local s=book(p)
if not s then return end
newDay(p,s)
if kind=="race"then 
give(p,s,math.floor((XP.race[b]or 60)*math.max(.5,FADE[s.fade[a]or 1]or .3)),"race")
s.stats.races=(s.stats.races or 0)+1
if b==1 then s.stats.wins=(s.stats.wins or 0)+1 end
elseif kind=="fence"then give(p,s,XP.fence,"fence")
elseif kind=="robbery"then give(p,s,XP.robbery,"robbery")react(p,s,"robbery")
elseif kind=="vault"then 
local q=S[p]if not q or os.clock()-(q.vaultAt or -999)<120 then return end
q.vaultAt=os.clock()give(p,s,XP.vault,"robbery")feed(p,"ХРАНИЛИЩЕ TIDE BANK ВСКРЫТО")
elseif kind=="radar"or kind=="drift"then 
local best=s.stats[kind]or 0
if(d or 0)>best then s.stats[kind]=math.floor(d)end
local q=S[p]
if q and os.clock()-(q[kind.."At"]or -99)>12 then q[kind.."At"]=os.clock()give(p,s,XP.pass*math.max(1,b),kind)end
elseif kind=="star"then give(p,s,XP.star*b,"star")return
elseif kind=="jump"then give(p,s,math.floor((XP.jump[b]or 60)*math.max(.5,FADE[s.fade[a]or 1]or .3)),"jump")react(p,s,"jump")
elseif kind=="fish"then give(p,s,XP.fish,"fish")
elseif kind=="bust"then react(p,s,"bust")return
elseif kind=="buy"then
local car,flat=cars[a],flats[a]
if not car and not flat then return end
local goal=s.goal==a
if goal then s.goal=nil end
if car then react(p,s,"car")else react(p,s,"home")end
if goal then react(p,s,"goal")end
feed(p,car and "НОВАЯ МАШИНА: "..(car.title or car.name).." "..(car.series or "")or "НОВЫЙ ДОМ: "..flat.title)
give(p,s,car and XP.car or XP.home,"buy")
return
end
task_(p,s,kind,1,a,b,d)
local _,_,step=current(s)
if step and step.kind=="event"and step.event==kind then
if matches(step,a,b,d)then
local n=1
if s.run then s.run.n=(s.run.n or 0)+1 n=s.run.n end
if n>=(step.need or 1)then finish(p,s,kind~="race"or b==1)else hold(p)end
end
end
end
K.event=function(p,...)local ok,err=pcall(event,p,...)if not ok then warn("[NYD] career: "..tostring(err))end end
function K.fade(p,id,sum)
local s=book(p)
if not s or sum<=0 then return sum end
newDay(p,s)
local n=(tonumber(s.fade[id])or 0)+1
s.fade[id]=n
if n==2 and string.sub(id,1,4)=="race"then react(p,s,"fade")end
return math.floor(sum*(FADE[n]or .3)/10+.5)*10
end
local function tick(p,q,now)
local s=book(p)
if not s then return end
newDay(p,s)
local foot=p:GetAttribute("OnFoot")==true
local root=c.rootOf(p)
local at if foot then at=root and root.Position else at=c.carAt[p]end
local hidden=inside(p)
local span=math.max(.05,now-(q.t or now))
local pace=0
if at and q.at and q.foot==foot and not hidden then
local d=((at.X-q.at.X)^2+(at.Z-q.at.Z)^2)^.5
pace=d/span
if foot then
if pace<30 and at.Y<60 then
q.walk=(q.walk or 0)+d*.28
if q.walk>=10 then local n=math.floor(q.walk)q.walk-=n s.stats.walk=(s.stats.walk or 0)+n task_(p,s,"walk",n)end
end
elseif p:GetAttribute("NoCar")==false and pace<430 then
q.odo+=d q.km=(q.km or 0)+d*.00028
if q.km>=1 then q.km-=1 s.stats.km=(s.stats.km or 0)+1 give(p,s,10,"km")task_(p,s,"km",1)end
end
end
q.at,q.foot,q.t=at,foot,now
if at and not hidden then
local x,z=at.X-R.origin,at.Z
if at.Y<30 then
for i,w in ipairs(Career.places)do
if(w[3]-x)^2+(w[4]-z)^2<w[5]^2 then
if not s.finds[w[1]]then
s.finds[w[1]]=1
pay(p,CASH.place,"place")FIRE(net,p,"find",i,CASH.place)give(p,s,XP.place,"place")
local n=0 for _,o in ipairs(Career.places)do if s.finds[o[1]]then n+=1 end end
if n==#Career.places and not s.titles.guide then title(p,s,"guide")pay(p,CASH.guide)react(p,s,"places")feed(p,"ОТКРЫТЫ ВСЕ МЕСТА ГОРОДА")end
end
for k,t in ipairs(Career.tasks(s.day))do
if t.kind=="visit"and s.paid[k]==0 and table.find(t.places,w[1])and not s.been[w[1]]then s.been[w[1]]=1 task_(p,s,"visit",1)end
end
end
end
end
if foot then
for i,w in ipairs(Career.cards)do
if not s.cards["c"..i]and(w[2]-x)^2+(w[4]-z)^2<7*7 and at.Y>w[3]-3 and at.Y<w[3]+9 then
s.cards["c"..i]=1
local n=0 for k=1,#Career.cards do if s.cards["c"..k]then n+=1 end end
pay(p,CASH.card,"card")FIRE(net,p,"card",i,CASH.card,n)give(p,s,XP.card,"card")
if n>=5 then react(p,s,"cards5")end
if n==#Career.cards and not s.titles.post then title(p,s,"post")pay(p,CASH.post)react(p,s,"cards20")feed(p,"НАЙДЕНЫ ВСЕ ОТКРЫТКИ")end
end
end
end
end
for _=1,3 do 
local done,good=check(p,s,q,at,foot,pace)
if not done then break end
finish(p,s,good)
end
end
local function push(p,q)
local s=book(p)
if not s then return end
q.ui=false q.pushed=os.clock()
badge(p)
local t=table.clone(s)for k,x in pairs(t)do if type(x)=="table"then t[k]=table.clone(x)end end
t.fade=nil t.seen=nil t.since=q.since and os.clock()-q.since or nil
FIRE(net,p,"state",t)
end
task.spawn(function()
while true do
task.wait(.5)
for p,q in pairs(S)do
if not p.Parent then S[p]=nil
elseif q.ready then
local now=os.clock()
local ok,err=pcall(tick,p,q,now)
if not ok and not q.warned then q.warned=true warn("[NYD] career tick: "..tostring(err))end
if q.ui and now-(q.pushed or 0)>.45 then pcall(push,p,q)end
end
end
end
end)
local ops={}
function ops.hello(p,s,q)
if q.ready then q.ui=true return end
q.ready=true
newDay(p,s)
local _,_,step=current(s)
if step and#s.log==0 and s.step==1 and not s.run then begin(p,s)else q.since=nil q.dents=dents(p)q.ui=true end
badge(p)
end
function ops.phone(_,_,q)q.opened=true end
function ops.chain(p,s,q,pts,near_)
if type(pts)~="number"or pts~=pts or type(near_)~="number"or near_~=near_ or p:GetAttribute("OnFoot")or p:GetAttribute("NoCar")then return end
local now=os.clock()
if now-(q.chainAt or -99)<2.4 then return end
q.chainAt=now
local d=q.odo-(q.chainOdo or 0)q.chainOdo=q.odo
if d<40 then return end
pts=math.floor(math.clamp(pts,0,math.min(20000,500+d*8)))
near_=math.floor(math.clamp(near_,0,d/25))
if pts<100 then return end
if now-(q.window or -99)>60 then q.window=now q.sum=0 end
local xp=math.min(math.floor(pts/100),50,150-q.sum)
if pts>(s.stats.chain or 0)then s.stats.chain=pts end
if xp>0 then q.sum+=xp give(p,s,xp,"chain")end
if near_>0 then task_(p,s,"near",near_)end
task_(p,s,"chain",pts,nil,nil,nil,true)
if pts>=5000 then react(p,s,"chain")end
end
function ops.goal(p,s,_,id)
if id==false then s.goal=nil hold(p)return end
local pr=c.profile[p]
if type(id)~="string"or#id>24 or not(cars[id]or flats[id])or(PRICES[id]or 0)<=0 or pr.owned[id]then return end
s.goal=id hold(p)
end
function ops.title(p,s,_,id)
if type(id)=="number"and id==id then
local n=level(p)
for _,t in ipairs(Career.titles)do if t[1]==id and id<=n then s.title=tostring(id)end end
elseif type(id)=="string"and s.titles[id]and Career.titleName(id)then s.title=id
elseif id==false then s.title=nil end
badge(p)hold(p)
end
function ops.skip(p,s,q,on)
if s.step>#first.steps or s.run then return end
s.skip=on==true or nil
q.since=nil
hold(p)
end
function ops.take(p,s,q,id)
local m=type(id)=="string"and Career.byId[id]
if not m or m==first or s.side[id]or s.run or(s.step<=#first.steps and not s.skip)then return end
local st=Career.stand(R,Life,m.at)
if not st or not q.at or inside(p)or not near(q.at,st.Position.X,st.Position.Z,60)then return end
s.run={id=id,step=1,n=0}
begin(p,s)
end
function ops.drop(p,s)if s.run then s.run=nil hold(p)end end
SRV(net):Connect(function(p,op,a,b)
local q=S[p]
if not q then return end
local now=os.clock()
if now-(q.w or -9)>1 then q.w=now q.n=0 end
q.n+=1
if q.n>8 or type(op)~="string"or not ops[op]then return end
local s=book(p)
if not s then return end
local ok,err=pcall(ops[op],p,s,q,a,b)
if not ok then warn("[NYD] career "..op..": "..tostring(err))end
end)
local function dress(p,character)
pcall(function()
local head=character:WaitForChild("Head",15)
if not head or not S[p]then return end
local old=head:FindFirstChild("NYDTag")if old then old:Destroy()end
local g=Instance.new("BillboardGui")g.Name="NYDTag"g.Size=UDim2.fromOffset(190,40)g.StudsOffset=V(0,2.3,0)g.MaxDistance=70 g.LightInfluence=0
local function line(y,h,text,size,color)
local t=Instance.new("TextLabel")t.BackgroundTransparency=1 t.Position=UDim2.fromOffset(0,y)t.Size=UDim2.new(1,0,0,h)t.Font=Enum.Font.GothamBold t.TextSize=size t.TextColor3=color
t.TextStrokeTransparency=.45 t.TextTruncate=Enum.TextTruncate.AtEnd t.Text=text t.Parent=g
return t
end
line(0,20,p.DisplayName,16,Color3.fromRGB(245,250,252))
S[p].tag=line(20,16,"",12,Color3.fromRGB(255,190,104))
pcall(function()g.PlayerToHideFrom=p end)
g.Parent=head
badge(p)
end)
end
function K.join(p)
if S[p]then return end
S[p]={odo=0}
p.CharacterAdded:Connect(function(ch)dress(p,ch)end)
if p.Character then task.spawn(dress,p,p.Character)end
end
function K.leave(p)S[p]=nil end
function K.odo(p)return S[p]and S[p].odo or 0 end
K.data=Career
function K.give(p,xp)give(p,book(p),xp,"test")end
function K.pulse(p)tick(p,S[p],os.clock())end
function K.poke(p,show)if show then push(p,S[p])return end for _,t in ipairs(Career.tasks(book(p).day))do task_(p,book(p),t.kind,t.need,t.id,1,999)end end
return K
end
return Career

end)() end
MODS.Phone=function(game,script,require) return (function()

local Phone={}
function Phone.client(c)
local G,R,ui,player,input,street,Motors,Peds,flow,mix,net=c.G,c.R,c.ui,c.player,c.input,c.street,c.Motors,c.Peds,c.flow,c.mix,c.net
local store=game:GetService("ReplicatedStorage"):WaitForChild("Apex")
local Career=require(store:WaitForChild("Career"))
local Life=require(store:WaitForChild("Life"))
local Text=game:GetService("TextService")
local Players=game:GetService("Players")
local V,C,A=Vector3.new,CFrame.new,CFrame.Angles
local K={unread=0}
local st 
local first=Career.first
local ink,panel,line,paper,dim,amber,mint,blue=0x0C1118,0x161D27,0x2B3645,0xF4F8FC,0x9DB0C2,0xFFAE54,0x7CF0A8,0x4FD2FF
local bold,heavy,medium=Enum.Font.GothamBold,Enum.Font.GothamBlack,Enum.Font.GothamMedium
local left,mid,right=Enum.TextXAlignment.Left,Enum.TextXAlignment.Center,Enum.TextXAlignment.Right
local function rgb(h)return Color3.fromRGB(math.floor(h/65536)%256,math.floor(h/256)%256,h%256)end
local function spaced(n)return(tostring(math.floor(n)):reverse():gsub("(%d%d%d)","%1 "):reverse():gsub("^ ",""))end
local function cash(n)return "$"..(tostring(math.floor(n)):reverse():gsub("(%d%d%d)","%1,"):reverse():gsub("^,",""))end
local function plural(n,one,few,many)local a,b=n%10,n%100 return n.." "..(a==1 and b~=11 and one or a>1 and a<5 and(b<12 or b>14)and few or many)end
local function box(p,x,y,w,h,color,alpha,r,class)
local f=Instance.new(class or "Frame")f.BorderSizePixel=0 f.Position=UDim2.fromOffset(x,y)f.Size=UDim2.fromOffset(w,h)
f.BackgroundColor3=rgb(color or ink)f.BackgroundTransparency=alpha or 0
if r then local u=Instance.new("UICorner")u.CornerRadius=r>=99 and UDim.new(.5,0)or UDim.new(0,r)u.Parent=f end
f.Parent=p return f
end
local function text(p,x,y,w,h,msg,size,color,align,font,class)
local t=box(p,x,y,w,h,ink,1,nil,class or "TextLabel")
t.Font=font or bold t.Text=msg t.TextSize=size or 14 t.TextColor3=rgb(color or paper)t.TextXAlignment=align or left t.TextTruncate=Enum.TextTruncate.AtEnd
return t
end
local function para(p,x,y,w,h,msg,size,color,font)
local t=text(p,x,y,w,h,msg,size,color,left,font or medium)t.TextWrapped=true t.TextYAlignment=Enum.TextYAlignment.Top t.TextTruncate=Enum.TextTruncate.None
return t
end
local function button(p,x,y,w,h,msg,size,bg,fg,fn)
local b=box(p,x,y,w,h,bg or line,0,11,"TextButton")b.Font=heavy b.Text=msg b.TextSize=size or 13 b.TextColor3=rgb(fg or paper)b.AutoButtonColor=true b.Selectable=false
b.Activated:Connect(function()fn(b)end)
return b
end
local function high(msg,size,w,font) 
local ok,s=pcall(function()return Text:GetTextSize(msg,size,font or medium,Vector2.new(w*.95,2000)).Y end)
local guess=math.ceil(utf8.len(msg)*size*.6/w)*size*1.2
return math.ceil(ok and s>1 and s or guess)
end
local function bar(p,x,y,w,h,k,color)box(p,x,y,w,h,line,0,h/2)if k>0 then box(p,x,y,math.max(h,w*math.min(1,k)),h,color or amber,0,h/2)end end
local function face(p,x,y,s,who)
local w=Career.who[who]or Career.who.oscar
local f=box(p,x,y,s,s,w.color,0,99)
local function q(ax,ay,aw,ah,color,r)return box(f,ax*s,ay*s,aw*s,ah*s,color,0,(r or 0)>=1 and 99 or(r or 0)*s)end
if w.mark=="bun"then q(.41,.07,.18,.18,w.hair,1)end
q(.22,.66,.56,.22,w.coat,.11)
q(.29,.17,.42,.42,w.hair,1)
q(.32,.24,.36,.38,w.skin,1)
if w.mark=="cap"then q(.29,.17,.42,.13,w.coat,.05)q(.25,.28,.5,.045,w.coat,.02)
elseif w.mark=="shades"then q(.33,.36,.34,.085,0x101317,.03)
elseif w.mark=="fringe"then q(.31,.22,.38,.1,w.hair,.05)
elseif w.mark=="glasses"then for _,o in ipairs({.345,.515})do local g=q(o,.35,.14,.14,w.skin,1)local e=Instance.new("UIStroke")e.Color=rgb(0x22272E)e.Thickness=math.max(1,s*.022)e.Parent=g end
elseif w.mark=="moustache"then q(.4,.49,.2,.05,w.hair,.025)
elseif w.mark=="beard"then q(.35,.48,.3,.16,w.hair,.07)
elseif w.mark=="hat"then q(.33,.07,.34,.18,0xFFFFFF,.07)end
return f
end
local function glyph(p,kind,x,y,s,color) 
local f=box(p,x,y,s,s,ink,1)
local function q(ax,ay,aw,ah,r,k)return box(f,ax*s,ay*s,aw*s,ah*s,k or color,0,(r or 0)*s)end
if kind=="today"then q(.1,.16,.8,.72,.14)q(.18,.38,.64,.42,.06,panel)q(.28,.06,.1,.2,.05)q(.62,.06,.1,.2,.05)q(.28,.48,.16,.16,.04)
elseif kind=="stories"then q(.08,.14,.84,.56,.16)local t=q(.24,.56,.24,.24,.02)t.Rotation=45 for i=0,2 do q(.25+i*.2,.37,.1,.1,.05,panel)end
elseif kind=="album"then q(.06,.1,.64,.6,.1)local t=q(.3,.3,.64,.6,.1)local e=Instance.new("UIStroke")e.Color=rgb(panel)e.Thickness=s*.06 e.Parent=t q(.42,.58,.4,.18,.05,panel)
elseif kind=="people"then q(.34,.1,.32,.32,.16)q(.18,.5,.64,.38,.18)
else for i=0,2 do q(.12+i*.28,.6-i*.24,.2,.3+i*.24,.05)end end
return f
end
local gui=Instance.new("ScreenGui")gui.Name="NYDPhone"gui.IgnoreGuiInset=true gui.ResetOnSpawn=false gui.DisplayOrder=45 gui.ZIndexBehavior=Enum.ZIndexBehavior.Sibling
gui.Parent=player:WaitForChild("PlayerGui")
local low=Instance.new("ScreenGui")low.Name="NYDPhoneLine"low.IgnoreGuiInset=true low.ResetOnSpawn=false low.DisplayOrder=6 low.ZIndexBehavior=Enum.ZIndexBehavior.Sibling low.Parent=gui.Parent
local W,H,U,tall=1280,720,1,false 
local call=box(low,0,0,44,44,ink,.25,12,"TextButton")call.Name="Phone"call.Text=""call.Selectable=false call.Visible=false
local rim=Instance.new("UIStroke")rim.Color=rgb(0xFFFFFF)rim.Transparency=.72 rim.Thickness=1.5 rim.Parent=call
local body=box(call,14,8,16,28,paper,0,4)box(body,2,4,12,18,ink,0,2)box(body,6,24,4,2,ink,0,1)
local dot=box(call,28,-5,20,20,0xFF5A45,0,99)local dotText=text(dot,0,0,20,20,"",12,0xFFFFFF,mid,heavy)dot.Visible=false
local rep=box(low,0,0,176,20,ink,.3,8)rep.Visible=false
local repLevel=text(rep,8,0,46,20,"",12,amber,left,heavy)local repBack=box(rep,54,8,70,4,line,0,2)local repFill=box(repBack,0,0,1,4,amber,0,2)
local repGain=text(rep,128,0,44,20,"",12,mint,right,heavy)
local repEnd,repSum=0,0
local aim=box(low,0,0,300,30,ink,.2,11)aim.Visible=false box(aim,0,7,3,16,amber,0,2)
local aimText=text(aim,12,0,280,30,"",13,paper,mid)
local queue,note={},nil
local function clearNote()if note then note.f:Destroy()note=nil end end
local function place() 
local foot=street.on
local w=tall and W-24 or math.min(W*.4,350*U)
local y
if tall and not foot then y=(G.life and G.life.hot and 590 or 342)*math.min(W/680,H/1160)
else
y=call.Position.Y.Offset+call.Size.Y.Offset+8
if not foot and G.radio and G.radio.state().on then y=math.max(y,(G.chipY or 0)*(ui.scale or 1)+42*(ui.scale or 1)+6)end
if not input.TouchEnabled then y=math.max(60,H*.36)end
end
return tall and 12 or 14,y,w
end
local function showNote(n)
local x,y,w=place()
local size=math.floor(13*U+.5)
local small=n.kind=="feed"
local icon=small and 0 or math.floor(38*U)
local tx=icon+(small and 12 or 20)
local tw=w-tx-12
local body_=n.text or ""
local h2=small and 0 or high(body_,size,tw)
local h=small and math.floor(30*U)or math.max(icon+16,math.floor(30*U)+h2+8)
local f=box(low,-w-20,y,w,h,ink,.1,14)f.Name="Note"
box(f,0,10,3,h-20,n.color or amber,0,2)
if n.who then face(f,10,8,icon,n.who)
elseif not small then
local s=box(f,10,8,icon,icon,n.color or amber,0,12)text(s,0,0,icon,icon,n.mark or "★",math.floor(20*U),ink,mid,heavy)
end
if small then text(f,tx,0,tw,h,n.title.."  •  "..body_,math.floor(12*U+.5),paper)
else
text(f,tx,6,tw-(n.cash and 76*U or 0),math.floor(20*U),n.title or "",math.floor(12*U+.5),n.color or amber,left,heavy)
if n.cash then text(f,w-90*U,6,80*U,math.floor(20*U),"+"..cash(n.cash),math.floor(13*U+.5),mint,right,heavy)end
para(f,tx,math.floor(26*U),tw,h2+4,body_,size,paper,n.font)
end
note={f=f,x=x,y=y,w=w,t=0,life=small and 4 or math.clamp(2.6+(utf8.len(body_)or 0)/19,4,11)}
end
local function tell(n)
if n.kind=="feed"and#queue>2 then return end
queue[#queue+1]=n
while#queue>12 do table.remove(queue,1)end
end
K.tell=tell
local glory,gloryNext=nil,{}
local function showLevel(n)
local s=math.min(1.25,(W-24)/420,H/370)
local f=box(low,(W-420*s)/2,H*(tall and .33 or .3),420,96,ink,1)f.Name="Level"
local z=Instance.new("UIScale")z.Scale=s z.Parent=f
local back=box(f,0,8,420,80,ink,.18,16)
local fade=Instance.new("UIGradient")fade.Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,1),NumberSequenceKeypoint.new(.25,0),NumberSequenceKeypoint.new(.75,0),NumberSequenceKeypoint.new(1,1)})fade.Parent=back
local a,b=box(f,210,8,0,2,amber),box(f,210,86,0,2,amber)
local t1=text(f,0,14,420,30,"УРОВЕНЬ "..n.level,25,amber,mid,heavy)
local new for _,q in ipairs(Career.titles)do if q[1]>n.from and q[1]<=n.level then new=q[2]end end
local color for _,q in ipairs(Career.paints)do if q[1]>n.from and q[1]<=n.level then color=q end end
local t2=text(f,0,43,420,20,new or Career.titleOf(n.level),15,paper,mid,heavy)
local t3=text(f,0,63,420,18,"+"..cash(n.cash)..(color and "   •   НОВЫЙ ЦВЕТ: "..color[3]or ""),13,mint,mid)
glory={f=f,a=a,b=b,t=0,x=(W-420*s)/2,list={t1,t2,t3},back=back}
mix:chime()
end
local function current()
if not st then return end
if st.run then local m=Career.byId[st.run.id]return m,st.run.step,m and m.steps[st.run.step]end
if not st.skip and st.step<=#first.steps then return first,st.step,first.steps[st.step]end
end
local function open()return st~=nil and(st.step>#first.steps or st.skip==true)end 
local function count(t,list,key)local n=0 for i,x in ipairs(list)do if t[key and key(x,i)or x[1]]then n+=1 end end return n end
local function found()return count(st.finds,Career.places)end
local function posts()return count(st.cards,Career.cards,function(_,i)return "c"..i end)end
local function owned(id)return string.find(player:GetAttribute("Owned")or "",'"'..id..'"',1,true)~=nil end
local function wish(id) 
for _,f in ipairs(R.flats)do if f.id==id then return f.title,f.price,"ДОМ"end end
for _,m in ipairs(Motors)do if m.id==id then return(m.title or m.name).." "..(m.series or ""),m.price or 0,"МАШИНА"end end
end
local function goalText(step)return Career.fill(step.goal,Motors)end
local navKey,navSpot,since
local function inside()return player:GetAttribute("InApartment")or player:GetAttribute("InParking")or player:GetAttribute("InStore")end
local function guide(force)
local L=G.life
if not L then return end
local m,k,step=current()
local to=step and Career.at(R,Life,step)
if step and step.kind=="home"or L.race or L.hot or inside()then to=nil end
if not to then
if navSpot and L.nav==navSpot then L.go(nil)end
navSpot,navKey=nil,nil return
end
local key=m.id..k
if key~=navKey or force then
if not force and L.nav and L.nav~=navSpot and L.manual then return end 
navKey=key navSpot={kind="story",icon="◆",name=step.name or m.title,p=to}
L.go(navSpot,true)
end
if step.time and since and navSpot then
local rest=math.ceil(step.time-(os.clock()-since))
navSpot.name=(step.name or m.title)..(rest>0 and "  •  "..rest.." с"or "")
end
if step.hours and navSpot then navSpot.name=step.name.."  •  сейчас "..string.format("%02d:%02d",math.floor(Career.hour()),math.floor(Career.hour()%1*60))end
end
function K.route(at,name) 
local L=G.life
if L then navKey=nil navSpot=nil L.go({kind="story",icon="◆",name=name,p=at},true)end
K.close()
end
local view,page,sub=nil,"today",{stories="letters",album="places"}
local draw
local function header(p,w,msg,note_)text(p,0,0,w,24,msg,17,paper,left,heavy)if note_ then text(p,w-260,0,260,24,note_,12,dim,right)end end
local function tabs(p,w,key,list)
local n=#list local bw=(w-(n-1)*8)/n
for i,t in ipairs(list)do local on=sub[key]==t[1]button(p,(i-1)*(bw+8),0,bw,36,t[2],12,on and amber or line,on and ink or paper,function()sub[key]=t[1]K.pick=nil draw()end)end
end
local function scroll(p,x,y,w,h,tallness)
local s=box(p,x,y,w,h,ink,1,nil,"ScrollingFrame")s.ScrollBarThickness=4 s.ScrollBarImageColor3=rgb(dim)s.ScrollingDirection=Enum.ScrollingDirection.Y s.CanvasSize=UDim2.fromOffset(0,tallness or 0)
return s
end
local pages={}
function pages.today(p,w,h)
local n,have,need=Career.level(st.xp)
local a=box(p,0,0,w,78,panel,0,16)
local b=box(a,12,12,54,54,amber,0,99)text(b,0,0,54,54,tostring(n),24,ink,mid,heavy)
text(a,80,11,w-92,20,player:GetAttribute("Title")or Career.titleOf(n),16,paper,left,heavy)
bar(a,80,38,w-96,8,need>0 and have/need or 1)
text(a,80,50,w-96,18,need>0 and spaced(have).." / "..spaced(need).."   •   за уровень "..(n+1)..": "..cash(Career.gift(n+1))or "Высший уровень. Дальше только небо.",12,dim)
local y=88
local g=box(p,0,y,w,62,panel,0,16)
local name,price,kind if st.goal then name,price,kind=wish(st.goal)end
if name and price>0 then
local k=math.clamp((player:GetAttribute("Cash")or 0)/price,0,1)
text(g,14,8,w-150,16,k>=1 and "МОЖНО ПОКУПАТЬ"or "КОПИМ НА  •  "..kind,11,k>=1 and mint or amber,left,heavy)
text(g,14,23,w-150,18,name.."   "..cash(price),14,paper)
bar(g,14,46,w-190,6,k,k>=1 and mint or amber)text(g,w-172,39,44,18,math.floor(k*100).."%",12,dim,right)
else text(g,14,10,w-150,18,"НА ЧТО КОПИМ?",14,paper,left,heavy)text(g,14,31,w-150,18,"Выберите машину или дом",12,dim)end
button(g,w-116,10,104,42,name and "ИЗМЕНИТЬ"or "ВЫБРАТЬ",12,amber,ink,function()page="wish"draw()end)
y+=72
text(p,0,y,w*.6,20,"ЗАДАНИЯ ДНЯ",14,paper,left,heavy)
text(p,w*.4,y,w*.6,20,st.days>0 and "СЕРИЯ: "..plural(st.days,"ДЕНЬ","ДНЯ","ДНЕЙ")or "",12,amber,right,heavy)
y+=24
local each=math.min(tall and 80 or 62,(h-y-22)/3)
for i,t in ipairs(Career.tasks(st.day))do
local done=st.paid[i]==1
local r=box(p,0,y,w,each-6,done and 0x15291F or panel,0,13)
local long=(utf8.len(t.text)or 0)*7.4>w-140
local label=para(r,14,long and 5 or 7,w-120,long and each-32 or 18,t.text,long and 12 or 13,done and mint or paper,bold)label.TextYAlignment=Enum.TextYAlignment.Center
text(r,w-104,6,92,18,done and "ГОТОВО"or cash(t.cash),13,done and mint or 0xFFD98A,right,heavy)
local now_=math.min(st.prog[i],t.need)
if not done then bar(r,14,each-18,w-120,5,now_/t.need)text(r,w-104,each-26,92,18,spaced(now_).." / "..spaced(t.need),11,dim,right)end
y+=each
end
local left_=86400-os.time()%86400
local all=st.paid[1]+st.paid[2]+st.paid[3]==3
para(p,0,y-2,w,tall and 36 or 20,(all and "На сегодня всё. "or "Все три: ещё "..cash(Career.ALL.cash+Career.ALL.step*math.min(st.days+1,8))..". ").."Новые через "..math.floor(left_/3600).." ч "..math.floor(left_%3600/60).." мин. Серия вас подождёт.",11,dim)
end
function pages.wish(p,w,h)
header(p,w-110,"НА ЧТО КОПИМ")button(p,w-100,-4,100,34,"НАЗАД",12,line,paper,function()page="today"draw()end)
local list={}
for _,f in ipairs(R.flats)do if f.price>0 and not owned(f.id)then list[#list+1]={f.id,f.title,f.price,"дом"}end end
for _,m in ipairs(Motors)do if not m.hidden and not m.street and(m.price or 0)>0 and not owned(m.id)then list[#list+1]={m.id,(m.title or m.name).." "..(m.series or ""),m.price,m.top.." км/ч"}end end
table.sort(list,function(a,b)return a[3]<b[3]end)
local s=scroll(p,0,40,w,h-40,#list*52)
if#list==0 then para(s,4,10,w-20,60,"Всё, что продаётся в городе, уже ваше.",15,dim)end
for i,q in ipairs(list)do
local on=st.goal==q[1]
local r=button(s,0,(i-1)*52,w-12,46,"",13,on and 0x3A2C18 or panel,paper,function()net:FireServer("goal",q[1])st.goal=q[1]page="today"draw()end)
text(r,14,5,w-190,20,q[2],14,paper)text(r,14,24,w-190,17,q[4],12,dim)
text(r,w-172,5,146,20,cash(q[3]),14,0xFFD98A,right,heavy)text(r,w-172,24,146,17,math.floor(math.min(1,(player:GetAttribute("Cash")or 0)/q[3])*100).."%",12,dim,right)
end
end
function pages.stories(p,w,h)
tabs(p,w,"stories",{{"letters","ПЕРЕПИСКА"},{"city",open()and "ИСТОРИИ ГОРОДА  "..count(st.side,Career.side,function(x)return x.id end).."/"..#Career.side or "ИСТОРИИ ГОРОДА"}})
local y=46
local m,k,step=current()
if step then
local r=box(p,0,y,w,74,0x2A2114,0,14)
face(r,10,14,46,step.say and step.say[#step.say][1]or m.who)
text(r,68,8,w-250,16,m.title..(#m.steps>1 and "   "..k.." / "..#m.steps or ""),11,amber,left,heavy)
local g=para(r,68,25,w-(tall and 150 or 262),42,goalText(step)..(st.run and(step.need or 1)>1 and "  ("..(st.run.n or 0).." из "..step.need..")"or ""),13,paper,bold)g.TextYAlignment=Enum.TextYAlignment.Center
local to=Career.at(R,Life,step)and step.kind~="home"
if to and not inside()then button(r,w-(tall and 82 or 186),tall and 6 or 16,tall and 74 or 92,tall and 32 or 42,"ПУТЬ",12,amber,ink,function()K.close()guide(true)end)end
local sure=K.sure==m.id
button(r,w-(tall and 82 or 88),tall and 40 or 16,tall and 74 or 80,tall and 30 or 42,sure and "ТОЧНО?"or "ПОЗЖЕ",11,sure and 0x8C3A2C or line,paper,function()
if K.sure~=m.id then K.sure=m.id draw()return end
K.sure=nil
if st.run then net:FireServer("drop")st.run=nil else net:FireServer("skip",true)st.skip=true end
draw()
end)
y+=84
elseif st.skip and st.step<=#first.steps then
local r=box(p,0,y,w,52,panel,0,14)text(r,14,0,w-170,52,"История «Первые сутки» ждёт",13,dim)
button(r,w-140,7,130,38,"ПРОДОЛЖИТЬ",12,amber,ink,function()net:FireServer("skip",false)st.skip=nil draw()end)
y+=62
end
if sub.stories=="letters"then
local s=scroll(p,0,y,w,h-y)
local at=0
for _,id in ipairs(st.log)do
local who,msg=Career.line(id)
if who then
msg=Career.fill(msg,Motors)
local tw=math.min(w-76,430)local hh=high(msg,14,tw)
face(s,0,at+2,40,who)
local b=box(s,48,at,tw+24,hh+34,panel,0,14)
text(b,12,6,tw,16,Career.who[who].name.."  •  "..Career.who[who].role,11,paper,left,heavy).TextColor3=rgb(Career.who[who].color):Lerp(Color3.new(1,1,1),.35)
para(b,12,24,tw,hh+4,msg,14,paper)
at+=hh+44
end
end
if at==0 then para(s,4,8,w-20,40,"Писем пока нет.",14,dim)end
s.CanvasSize=UDim2.fromOffset(0,at)s.CanvasPosition=Vector2.new(0,math.max(0,at-(h-y)))
else
local rh=tall and 80 or 68
local s=scroll(p,0,y,w,h-y,#Career.side*rh)
for i,q in ipairs(Career.side)do
local done,here=st.side[q.id],st.run and st.run.id==q.id
local free=open()
local r=box(s,0,(i-1)*rh,w-12,rh-6,done and 0x15291F or panel,0,14)
if free then face(r,10,10,42,q.who)else box(r,10,10,42,42,line,0,99)text(r,10,10,42,42,"?",18,dim,mid,heavy)end
text(r,64,8,w-190,18,free and q.title or "ИСТОРИЯ "..i,14,done and mint or paper,left,heavy)
para(r,64,27,w-190,rh-34,free and Career.who[q.who].name.."  •  "..q.hook or "Откроется после истории «Первые сутки»",11,dim)
if done then text(r,w-122,0,100,62,"ГОТОВО",12,mint,right,heavy)
elseif here then text(r,w-122,0,100,62,"ИДЁТ",12,amber,right,heavy)
elseif free and not st.run then button(r,w-116,10,94,42,"ПОЕХАТЬ",11,amber,ink,function()K.route(Career.stand(R,Life,q.at).Position,Career.who[q.who].name)end)end
end
end
end
function pages.album(p,w,h)
local f,q=found(),posts()
tabs(p,w,"album",{{"places","МЕСТА  "..f.." / "..#Career.places},{"cards","ОТКРЫТКИ  "..q.." / "..#Career.cards}})
local isPlace=sub.album=="places"
local list=isPlace and Career.places or Career.cards
local pick=K.pick or 1
local item=list[pick]or list[1]
local have=isPlace and st.finds[item[1]]or not isPlace and st.cards["c"..pick]
local dh=tall and 128 or 104
local d=box(p,0,46,w,dh,have and(isPlace and panel or 0xEFE6D2)or panel,0,16)
if isPlace then
text(d,16,10,w-150,20,item[2],15,have and amber or paper,left,heavy)
para(d,16,tall and 46 or 34,w-(tall and 32 or 160),dh-(tall and 50 or 40),have and item[6]or "Здесь вы ещё не были. Приезжайте, и место появится в альбоме.",13,have and paper or dim)
button(d,w-(tall and 104 or 128),tall and 8 or 30,tall and 92 or 114,tall and 32 or 44,"МАРШРУТ",12,amber,ink,function()K.route(V(R.origin+item[3],0,item[4]),item[2])end)
else
text(d,16,10,w-32,20,"№ "..pick.."   •   "..item[1],13,have and 0x8A5A34 or paper,left,heavy)
para(d,16,34,w-32,dh-40,have and item[5]or "Открытка лежит где-то здесь. Искать её нужно пешком.",have and 17 or 13,have and 0x2E2A26 or dim,have and Enum.Font.Garamond or medium)
end
local cols=tall and 1 or 2 local cw=(w-12-(cols-1)*8)/cols
local top=46+dh+10
local s=scroll(p,0,top,w,h-top,math.ceil(#list/cols)*44)
for i,x in ipairs(list)do
local ok=isPlace and st.finds[x[1]]or not isPlace and st.cards["c"..i]
local b=button(s,(i-1)%cols*(cw+8),math.floor((i-1)/cols)*44,cw,38,"",12,i==pick and 0x3A2C18 or ok and 0x1B2A2B or panel,paper,function()K.pick=i K.at=s.CanvasPosition.Y draw()end)
text(b,12,0,24,38,ok and "✓"or tostring(i),ok and 15 or 11,ok and mint or dim,left,heavy)text(b,38,0,cw-46,38,isPlace and x[2]or x[1],12,ok and paper or dim)
end
s.CanvasPosition=Vector2.new(0,K.at or 0)
end
function pages.people(p,w,h)
local all={player}for _,q in ipairs(Players:GetPlayers())do if q~=player then all[#all+1]=q end end
table.sort(all,function(a,b)if a==player or b==player then return a==player and b~=player end return(a:GetAttribute("Level")or 1)>(b:GetAttribute("Level")or 1)end)
header(p,w,"СЕЙЧАС В ГОРОДЕ",plural(#all,"человек","человека","человек"))
local s=scroll(p,0,34,w,h-34,#all*60)
local tint={0x5B78C9,0x2F9C86,0xE0622E,0x9A62D6,0xC2436B,0x4F8E9E}
for i,q in ipairs(all)do
local r=box(s,0,(i-1)*60,w-12,54,q==player and 0x2A2114 or panel,0,14)
local a=box(r,10,8,38,38,tint[(q.UserId or 0)%#tint+1],0,99)text(a,0,0,38,38,tostring(q:GetAttribute("Level")or 1),15,0xFFFFFF,mid,heavy)
local half=tall and w-76 or w*.5-60
text(r,60,8,half,19,q.DisplayName,14,paper)text(r,60,28,half,17,q:GetAttribute("Title")or "НОВИЧОК",11,amber,left,heavy)
if not tall then
local home=wish(q:GetAttribute("Home")or "studio")local car=wish(q:GetAttribute("LastCar")or "kanzo")
text(r,w*.5,8,w*.5-26,19,home or "",12,paper,right)text(r,w*.5,28,w*.5-26,17,car or "",12,dim,right)
end
end
end
function pages.levels(p,w,h)
local n=Career.level(st.xp)
header(p,w,"ВАШ ПУТЬ","уровень "..n.." из "..Career.MAX)
local s_=st.stats
local chips={{"Проехали",spaced(s_.km or 0).." км"},{"Побед",spaced(s_.wins or 0).." из "..spaced(s_.races or 0)},{"Цепочка",spaced(s_.chain or 0)},{"Быстрее всего",(s_.radar or 0).." км/ч"}}
local cw=(w-24)/4
for i,q in ipairs(chips)do local b=box(p,(i-1)*(cw+8),32,cw,48,panel,0,12)text(b,4,7,cw-8,14,q[1],tall and 10 or 11,dim,mid)text(b,4,23,cw-8,18,q[2],tall and 12 or 14,paper,mid,heavy)end
text(p,0,90,w,18,"Нажмите на открытый титул, чтобы носить его",12,dim)
local rows={}
for _,q in ipairs(Career.titles)do rows[#rows+1]={at=q[1],title=q[2],id=q[1],ok=n>=q[1],on=st.title==tostring(q[1])}end
for _,q in ipairs(Career.paints)do for _,r in ipairs(rows)do if r.at==q[1]then r.paint=q break end end end
for _,q in ipairs(Career.paints)do local put for _,r in ipairs(rows)do put=put or r.at==q[1]end if not put then rows[#rows+1]={at=q[1],paint=q,ok=n>=q[1]}end end
table.sort(rows,function(a,b)return a.at<b.at end)
for _,q in ipairs(Career.extra)do rows[#rows+1]={title=q[2],how=q[3],id=q[1],ok=st.titles[q[1]]~=nil,on=st.title==q[1]}end
local s=scroll(p,0,112,w,h-112,#rows*46)
for i,r in ipairs(rows)do
local b=button(s,0,(i-1)*46,w-12,40,"",12,r.on and 0x3A2C18 or r.ok and 0x1B2A2B or panel,paper,function()
if not r.ok or not r.title then return end
net:FireServer("title",not r.on and r.id or false)st.title=not r.on and tostring(r.id)or nil draw()
end)
text(b,12,0,60,40,r.at and "УР. "..r.at or "★",12,r.ok and amber or dim,left,heavy)
text(b,70,r.how and 4 or 0,w-(r.paint and 260 or r.on and 190 or 90),r.how and 18 or 40,r.title or "",13,r.ok and paper or dim,left,heavy)
if r.paint then box(b,w-186,11,18,18,r.paint[2],r.ok and 0 or .5,9)text(b,w-160,0,132,40,r.paint[3],11,r.ok and paper or dim)end
if r.how then text(b,70,21,w-(r.on and 190 or 90),16,r.how,11,dim)end
if r.on and not r.paint then text(b,w-130,0,102,40,"НОСИТЕ",11,amber,right,heavy)end
end
end
local TABS={{"today","СЕГОДНЯ"},{"stories","ИСТОРИИ"},{"album","АЛЬБОМ"},{"people","ЛЮДИ"},{"levels","ПУТЬ"}}
function draw()
if not view then return end
if view.box then view.box:Destroy()end
local PW,PH=tall and 400 or 760,tall and 730 or 440
local s=math.min((W-14)/PW,(H-(tall and 96 or 14))/PH,1.32)
local b=box(view.root,(W-PW*s)/2,(H-PH*s)/2+(tall and 14 or 0),PW,PH,ink,.02,26)b.Active=true view.box=b
local z=Instance.new("UIScale")z.Scale=s z.Parent=b
local e=Instance.new("UIStroke")e.Color=rgb(0x3A4656)e.Thickness=2 e.Parent=b
view.clock=text(b,22,8,80,18,string.format("%02d:%02d",math.floor(Career.hour()),math.floor(Career.hour()%1*60)),13,paper,left,heavy)
box(b,PW/2-30,13,60,7,0x232C38,0,4)
for i=0,3 do box(b,PW-112+i*6,22-(5+i*2.5),4,5+i*2.5,paper,0,1)end
box(b,PW-82,12,20,10,paper,.55,3)box(b,PW-81,13,14,8,mint,0,2)
button(b,PW-52,4,44,30,"✕",14,line,paper,function()K.close()end)
local rail=tall and 0 or 138
local inner=box(b,(tall and 14 or rail+18),40,PW-(tall and 28 or rail+34),PH-(tall and 112 or 52),ink,1)
for i,t in ipairs(TABS)do
local on=page==t[1]or page=="wish"and t[1]=="today"
local q
if tall then q=button(b,10+(i-1)*76.4,PH-66,72,56,"",11,on and 0x3A2C18 or panel,paper,function()page=t[1]K.pick=nil K.at=nil draw()end)glyph(q,t[1],25,7,22,on and amber or dim)text(q,0,34,72,16,t[2],10,on and paper or dim,mid)
else q=button(b,12,40+(i-1)*56,rail,48,"",12,on and 0x3A2C18 or panel,paper,function()page=t[1]K.pick=nil K.at=nil draw()end)glyph(q,t[1],12,12,24,on and amber or dim)text(q,46,0,88,48,t[2],12,on and paper or dim)end
end
if not tall then text(b,14,PH-68,rail,16,player.DisplayName or "",12,dim)text(b,14,PH-50,rail,20,cash(player:GetAttribute("Cash")or 0),16,mint,left,heavy)end
if st then pages[page](inner,inner.Size.X.Offset,inner.Size.Y.Offset)else para(inner,4,10,300,40,"Телефон включается…",14,dim)end
end
function K.close()if view then view.root:Destroy()view=nil K.sure=nil street.menu=false end end
function K.open(which)
local garage,visiting=c.state()
if view then K.close()return end
if garage or visiting or player:GetAttribute("InStore")or G.life and G.life.race or street.menu then return end
if G.life then G.life.close()end
if G.radio then G.radio.close()end
local _,_,step=current()
page=which or(step and(step.kind=="goal"and "today"or "stories"))or(K.unread>0 and "stories")or "today"
if page=="stories"then sub.stories="letters"end
if street.on then street.menu=true street.clearInput()end
local root=box(gui,0,0,0,0,0x05080C,.35,nil,"TextButton")root.Size=UDim2.fromScale(1,1)root.Text=""root.AutoButtonColor=false root.Activated:Connect(function()K.close()end)
view={root=root}
K.unread=0 dot.Visible=false
clearNote()for i=#queue,1,-1 do if queue[i].kind=="msg"then table.remove(queue,i)end end
net:FireServer("phone")
draw()
end
call.Activated:Connect(function()K.open()end)
input.InputBegan:Connect(function(io,used)if not used and io.KeyCode==Enum.KeyCode.T then K.open()end end)
local ch={pts=0,mult=1,idle=0,near=0,serial=0,names={}}
local flash_
local WAIT=4
local function link(name,pts,step_)
ch.pts+=pts ch.idle=0
if step_ then ch.mult=math.min(5,ch.n and ch.mult+1 or 1)ch.n=true end
if ch.names[#ch.names]~=name then ch.names[#ch.names+1]=name if#ch.names>2 then table.remove(ch.names,1)end end
end
local function drop()ch={pts=0,mult=1,idle=0,near=0,serial=ch.serial,names={}}end
function K.near()link("ВПРИТИРКУ",60,true)ch.near+=1 end
local function settle() 
local sum=math.floor(ch.pts*ch.mult/10)*10
if sum>=100 then net:FireServer("chain",sum,ch.near)if sum>=300 then flash_={text="+"..spaced(sum),sub="ЦЕПОЧКА ЗАСЧИТАНА",tint=mint,till=os.clock()+1.7}end else sum=0 end
drop()
return sum
end
function K.chain(v,dt,contact,off) 
if ch.car~=v then local s=v.serial drop()ch.car=v ch.serial=s end
if off then if ch.pts>0 then drop()ch.car=v ch.serial=v.serial end return 0 end
local car=v
if v.serial~=ch.serial or contact then
local bad=ch.pts*ch.mult
local s=v.serial
drop()ch.serial=s ch.car=car
if bad>=300 then flash_={text="ЦЕПОЧКА СОРВАЛАСЬ",sub="Чистая езда соберёт новую",tint=0xFF754B,till=os.clock()+1.5}end
return 0
end
local speed=math.abs(v.speed)
if v.slide>.35 and speed>40 then
ch.drift=(ch.drift or 0)+dt link("ЗАНОС",v.slide*speed*dt*1.4,false)
if ch.drift>1.1 then ch.drift=0 link("ЗАНОС",0,true)end
else ch.drift=math.max(0,(ch.drift or 0)-dt)end
if ch.pts>0 and speed>165 then 
ch.fast=(ch.fast or 0)+dt if ch.fast>2 then ch.fast=0 link("СКОРОСТЬ",40,false)end
end
if ch.pts<=0 then return 0 end
ch.idle+=dt
if ch.idle<WAIT then return 0 end
local sum=settle()ch.serial=v.serial ch.car=car
return sum
end
function K.line() 
if ch.pts*ch.mult>=60 then return spaced(ch.pts).."   ×"..ch.mult,table.concat(ch.names,"  •  "),amber,1-ch.idle/WAIT end
if flash_ and os.clock()<flash_.till then return flash_.text,flash_.sub,flash_.tint end
end
local folder=Instance.new("Folder")folder.Name="NYDPeople"folder.Parent=workspace
local cast={{who="oscar",at="home"},{who="rita",at="market"},{who="theo",at="start"}}
for _,m in ipairs(Career.side)do if m.who~="theo"then cast[#cast+1]={who=m.who,at=m.at,story=m}else cast[3].story=m end end
for i,p in ipairs(cast)do p.cf=Career.stand(R,Life,p.at)p.n=i end
local function dressed(p) 
local root=p.model.PrimaryPart
local g=Instance.new("BillboardGui")g.Size=UDim2.fromOffset(190,58)g.StudsOffset=V(0,3.9,0)g.MaxDistance=75 g.LightInfluence=0 g.Adornee=root g.Parent=p.model
local w=Career.who[p.who]
for i,t in ipairs({{w.name,16,Color3.new(1,1,1)},{w.role,12,rgb(w.color):Lerp(Color3.new(1,1,1),.45)}})do
local l=Instance.new("TextLabel")l.BackgroundTransparency=1 l.Position=UDim2.fromOffset(0,18+(i-1)*20)l.Size=UDim2.fromOffset(190,20)l.Font=bold l.TextSize=t[2]l.TextColor3=t[3]l.TextStrokeTransparency=.4 l.Text=t[1]l.Parent=g
end
local far=Instance.new("BillboardGui")far.Size=UDim2.fromOffset(30,30)far.StudsOffset=V(0,6.4,0)far.MaxDistance=260 far.AlwaysOnTop=true far.LightInfluence=0 far.Adornee=root far.Enabled=false far.Parent=p.model
local m=Instance.new("TextLabel")m.Size=UDim2.fromScale(1,1)m.BackgroundColor3=rgb(amber)m.TextColor3=rgb(ink)m.Font=heavy m.TextSize=20 m.Text="!"m.Parent=far
local u=Instance.new("UICorner")u.CornerRadius=UDim.new(.5,0)u.Parent=m
p.far=far
end
local function speak(p,msg)
if p.bubble then p.bubble:Destroy()end
local g=Instance.new("BillboardGui")g.Size=UDim2.fromOffset(230,58)g.StudsOffset=V(0,7.6,0)g.MaxDistance=60 g.AlwaysOnTop=true g.LightInfluence=0 g.Adornee=p.model.PrimaryPart g.Parent=p.model
local t=Instance.new("TextLabel")t.Size=UDim2.fromScale(1,1)t.BackgroundColor3=rgb(ink)t.BackgroundTransparency=.12 t.TextColor3=rgb(paper)t.Font=medium t.TextSize=14 t.TextWrapped=true t.Text=msg t.Parent=g
local u=Instance.new("UICorner")u.CornerRadius=UDim.new(0,14)u.Parent=t local d=Instance.new("UIPadding")d.PaddingLeft=UDim.new(0,10)d.PaddingRight=UDim.new(0,10)d.Parent=t
p.bubble=g task.delay(5,function()if p.bubble==g then g:Destroy()p.bubble=nil end end)
end
local function waiting(p)return p.story and st and open()and not st.run and not st.side[p.story.id]end
local function crowd(x,z,foot)
for _,p in ipairs(cast)do
local d=(p.cf.X-x)^2+(p.cf.Z-z)^2
local want=d<(p.model and 270 or 230)^2 and not(inside()and foot)and(not p.story or p.who=="theo"or st and open())
if want and not(p.model and p.model.Parent)then
local ok,m=pcall(Peds.actor,folder,p.n*5+2,p.cf*C(0,.28,0),p.who=="theo"and "phone"or "talk")
if ok and m then p.model=m pcall(function()m.PrimaryPart.Anchored=true end)dressed(p)end
elseif not want and p.model then p.model:Destroy()p.model=nil p.bubble=nil end
if p.model then
p.far.Enabled=waiting(p)==true
if foot and d<10*10 then
if not p.met and Career.idle[p.who]and not waiting(p)then p.met=true p.said=(p.said or math.random(0,3))%4+1 speak(p,Career.idle[p.who][p.said])end
elseif d>22*22 then p.met=false end
end
end
end
local cards={}
local function mail(x,z,foot)
for i,w in ipairs(Career.cards)do
local at=V(R.origin+w[2],w[3]+2.6,w[4])
local d=(at.X-x)^2+(at.Z-z)^2
local want=st and not st.cards["c"..i]and d<160^2
if want and not cards[i]then
local m=Instance.new("Model")m.Name="NYDPostcard"
local function part(size,cf,color,mat,alpha)local q=Instance.new("Part")q.Anchored=true q.CanCollide=false q.CanQuery=false q.CanTouch=false q.CastShadow=false q.Size=size q.CFrame=C(at)*cf q.Color=rgb(color)q.Material=mat or Enum.Material.SmoothPlastic q.Transparency=alpha or 0 q.Parent=m return q end
local base=part(V(1.9,1.3,.08),C(),0xF6EBD2)m.PrimaryPart=base
part(V(.36,.42,.1),C(.66,.34,0),0xC8472E)for k=0,2 do part(V(.8,.05,.1),C(.4,-.05-k*.2,0),0x8A7F6C)end part(V(.04,1,.1),C(-.1,0,0),0xC9BDA2)
local halo=part(V(3.1,3.1,3.1),C(),0xFFD27A,Enum.Material.Neon,.86)halo.Shape=Enum.PartType.Ball
local l=Instance.new("PointLight")l.Color=rgb(0xFFD9A0)l.Range=12 l.Brightness=1.3 l.Shadows=false l.Parent=base
m.Parent=folder cards[i]={m=m,at=at}
elseif not want and cards[i]then cards[i].m:Destroy()cards[i]=nil end
end
end
local function tags() 
for uid,a in pairs(flow.remote)do
if a.obj and a.obj.PrimaryPart and not a.obj:FindFirstChild("NYDTag")then
local q=Players:GetPlayerByUserId(uid)
if q then
local g=Instance.new("BillboardGui")g.Name="NYDTag"g.Size=UDim2.fromOffset(200,36)g.StudsOffset=V(0,6.4,0)g.MaxDistance=170 g.LightInfluence=0 g.Adornee=a.obj.PrimaryPart
local t=Instance.new("TextLabel")t.Size=UDim2.fromScale(1,1)t.BackgroundTransparency=1 t.Font=bold t.TextSize=14 t.TextColor3=rgb(paper)t.TextStrokeTransparency=.45 t.Text=q.DisplayName.."\n"..(q:GetAttribute("Title")or "")t.Parent=g
g.Parent=a.obj
end
end
end
end
function K.offer(x,z,y,v) 
if not st or not open()or st.run or view then return end
local foot=street.on
if inside()or not foot and math.abs(v.speed)>9 or math.abs(y or 0)>14 then return end
for _,p in ipairs(cast)do
if waiting(p)and(p.cf.X-x)^2+(p.cf.Z-z)^2<(foot and 13 or 26)^2 then
return "ПОГОВОРИТЬ  •  "..Career.who[p.who].name,function()if os.clock()>(K.asked or 0)then K.asked=os.clock()+1.5 net:FireServer("take",p.story.id)end end
end
end
end
net.OnClientEvent:Connect(function(op,a,b,d,e)
if op=="state"then
local before=st
st=a since=a.since and os.clock()-a.since or nil
K.state=st
if before and view then local old=K.lastDraw or 0 if os.clock()-old>.9 then K.lastDraw=os.clock()draw()end end
if not before then guide()if view then draw()end end
elseif op=="msg"then
local who,msg=Career.line(a)
if not who then return end
local w=Career.who[who]
if st and(not view or page~="stories")then K.unread+=1 elseif not st then K.unread+=1 end
if st then local n=st.log n[#n+1]=a if#n>40 then table.remove(n,1)end end
if view and page=="stories"then draw()else tell({kind="msg",who=who,title=w.name.."  •  "..w.role,text=Career.fill(msg,Motors),color=w.color})end
elseif op=="xp"then
repSum=(os.clock()<repEnd and repSum or 0)+a repEnd=os.clock()+2.6
if st then st.xp=b end
local n,have,need=Career.level(b)
repLevel.Text="УР. "..n repGain.Text="+"..repSum repFill.Size=UDim2.new(need>0 and math.max(.03,have/need)or 1,0,1,0)
elseif op=="level"then gloryNext[#gloryNext+1]={level=a,cash=b,from=d}
elseif op=="find"then local w=Career.places[a]if st then st.finds[w[1]]=1 end mix:chime()tell({kind="find",title="ОТКРЫТО: "..w[2],text=w[6],cash=b,mark="◆",color=amber})
elseif op=="card"then
if st then st.cards["c"..a]=1 end mix:chime()
tell({kind="find",title="ОТКРЫТКА "..d.." ИЗ "..#Career.cards,text=Career.cards[a][5],cash=b,mark="О.",color=0xE8D3A2,font=Enum.Font.Garamond})
elseif op=="task"then mix:chime()tell({kind="task",title="ЗАДАНИЕ ДНЯ ГОТОВО",text=Career.tasks(st and st.day or Career.day())[a].text,cash=b,mark="✓",color=mint})
elseif op=="day"then tell({kind="task",title="ВСЕ ТРИ ЗАДАНИЯ",text="Серия: "..plural(a,"день","дня","дней")..". Завтра будут новые.",cash=b,mark="★",color=amber})
elseif op=="title"then tell({kind="task",title="НОВЫЙ ТИТУЛ",text=(Career.titleName(a)or "")..". Надеть его можно в телефоне, страница «Путь».",mark="★",color=amber})
elseif op=="step"then if d and d>0 then mix:chime()end if st and a~="first"and e then st.side[a]=1 end
elseif op=="feed"then tell({kind="feed",title=tostring(a),text=tostring(b),color=blue})end
end)
local laid,slow,slower,purse,onFoot
local function layout()
local cam=_G.NYDCAM() local vp=cam and cam.ViewportSize
if not vp or vp.X<2 then return end
if laid==vp and purse==G.purse and onFoot==street.on then return end
onFoot=street.on
if laid~=vp then K.close()clearNote()if glory then glory.f:Destroy()glory=nil end end
laid,purse=vp,G.purse
W,H,tall=vp.X,vp.Y,vp.X/vp.Y<1.17
U=math.clamp(math.min(W/(tall and 390 or 844),H/(tall and 780 or 400)),1,1.3)
local p=purse or{x=14,y=150,w=118,h=26}
call.Position=UDim2.fromOffset(p.x+p.w+6,math.floor(p.y+p.h/2-22))
if tall and not street.on then rep.Position=UDim2.fromOffset(p.x,math.floor(p.y-178*math.min(W/680,H/1160)-25)) 
else rep.Position=UDim2.fromOffset(p.x+p.w+58,math.floor(p.y+p.h/2+3))end
local aw=math.min(tall and W-150 or 380*U,W-40)local ah=math.floor((tall and 40 or 28)*U)
aim.Size=UDim2.fromOffset(aw,ah)aimText.Size=UDim2.fromOffset(aw-20,ah)aimText.TextWrapped=tall
aim.Position=UDim2.fromOffset(tall and W-aw-12 or(W-aw)/2,tall and 32 or(H<600 and 6 or 14))
end
function K.locked(i)local need=Career.paintLevel(i)local n=player:GetAttribute("Level")or 1 return n<need and need or nil end
function K.guiding()return st==nil or not st.skip and st.step<=#first.steps end
function K.tick(dt)
layout()
local garage,visiting=c.state()
local now=os.clock()
local L=G.life
low.Enabled=not garage and not visiting
if view and(garage or visiting or L and L.race)then K.close()end
local busy=view~=nil
call.Visible=not busy and not(street.on and street.menu)
dot.Visible=K.unread>0 if dot.Visible then dotText.Text=K.unread>9 and "9+"or tostring(K.unread)call.Rotation=now%6<.5 and math.sin(now*40)*5 or 0 else call.Rotation=0 end
rep.Visible=now<repEnd and not busy
if note then
note.t+=dt
local k=note.t<.3 and note.t/.3 or note.t>note.life and math.max(0,1-(note.t-note.life)/.25)or 1
k=1-(1-k)^3
note.f.Position=UDim2.fromOffset(-note.w-20+(note.x+note.w+20)*k,note.y)
if note.t>note.life+.25 then clearNote()end
elseif#queue>0 and not glory and not busy and not garage then
local map=L and L.busy and L.busy()
local o=tall and street.on and G.arms and G.arms.goal 
if not map and not(o and(o.frame.Visible or o.banner.Parent.Visible))then showNote(table.remove(queue,1))end
end
if glory then
glory.t+=dt
local k=1-(1-math.min(1,glory.t/.5))^3 local out=glory.t>3.6 and math.min(1,(glory.t-3.6)/.4)or 0
for _,b in ipairs({glory.a,glory.b})do b.Size=UDim2.fromOffset(300*k*(1-out),2)b.Position=UDim2.fromOffset(210-150*k*(1-out),b.Position.Y.Offset)end
for _,t in ipairs(glory.list)do t.TextTransparency=math.max(1-k,out)end
glory.back.BackgroundTransparency=.18+.82*math.max(1-k,out)
if out>=1 then glory.f:Destroy()glory=nil end
elseif#gloryNext>0 and not note and not busy and not garage then
local _,_,toast=nil,nil,nil if L and L.busy then _,_,toast=L.busy()end
if not toast then
local n=table.remove(gloryNext,1)
while#gloryNext>0 do local q=table.remove(gloryNext,1)n.level=q.level n.cash+=q.cash end
showLevel(n)
end
end
for i,p in pairs(cards)do p.m:PivotTo(C(p.at+V(0,.25*math.sin(now*2+i),0))*A(0,now*1.4+i,0))end
if street.on and ch.pts>0 then settle()end
if now<(slow or 0)then return end
slow=now+.25
local m,k,step=current()
local map,chip=false,false if L and L.busy then map,chip=L.busy()end
guide()
if L and L.busy then map,chip=L.busy()end
local arms=G.arms and G.arms.goal and G.arms.goal.frame.Visible
aim.Visible=step~=nil and not busy and not map and not chip and not arms and not(L and L.race)and not(navSpot and L and L.nav==navSpot)
if aim.Visible then
local msg=goalText(step)..(st.run and(step.need or 1)>1 and "   "..(st.run.n or 0).." / "..step.need or "")
aimText.Text=msg aimText.TextSize=tall and 12 or math.clamp(math.floor((aim.Size.X.Offset-24)/math.max(1,utf8.len(msg)or 1)/.6),10,math.floor(13*U))
end
if view and view.clock then view.clock.Text=string.format("%02d:%02d",math.floor(Career.hour()),math.floor(Career.hour()%1*60))end
if now<(slower or 0)then return end
slower=now+.5
local x,z
if street.on then local _,r=c.character()if not r then return end x,z=r.Position.X,r.Position.Z else local v=K.car if not v then return end x,z=v.x,v.z end
crowd(x,z,street.on)mail(x,z,street.on)tags()
end
local tick_=K.tick
function K.tick(dt,v)K.car=v tick_(dt)end
K.test={queue=queue,note=function()return note end,glory=function()return glory end,page=function(p,s)page=p if s then sub[p]=s end K.pick=nil draw()end,view=function()return view end,cast=cast,cards=cards,current=current,
chain=function()return ch end,aim=aim,rep=rep,call=call,buttons=function()return view and view.box end}
G.career=K
net:FireServer("hello")
return K
end
return Phone

end)() end
local function requirer(g)
  local cache={}
  local function req(m)
    local n=m.Name
    if not MODS[n] then return require(m) end
    if cache[n]==nil then cache[n]=MODS[n](g,m,req) end
    return cache[n]
  end
  return req
end
phase="server"
local serverOK,serverErr
do local game,script,require=ServerGame,REAL:GetService("ServerScriptService").Apex.Server,requirer(ServerGame)
serverOK,serverErr=xpcall(function()

local Players=game:GetService("Players")
local store=game:GetService("ReplicatedStorage"):WaitForChild("Apex")
local net=store:WaitForChild("Drivers")
local R=require(store:WaitForChild("Region"))
local exhibit=workspace:FindFirstChild("Exhibit")
if exhibit then exhibit:Destroy()end
workspace:SetAttribute("DayEpoch",workspace:GetServerTimeNow()-6.4*60)
local last={}
local carAt,carStamp,carBearing,damageAt={},{},{},{}
local db,changed,pending
changed,pending={},{}
pcall(function()db=game:GetService("DataStoreService"):GetDataStore("NYDVideo_1")end)
local function validPrefs(n)
return type(n)=="number"and n%1==0 and n>=0 and n<500000 and string.match(string.format("%06d",n),"^[0-4][01][01][1-3][1-5][1-5]$")~=nil
end
local function flush(p)
local n=changed[p]
if db and n then
local ok=pcall(function()db:SetAsync(tostring(p.UserId),n)end)
if ok and changed[p]==n then changed[p]=nil end
end
end
local function park(character)
local root=character:WaitForChild("HumanoidRootPart",15)
if not root then return end
root.Anchored=true
root.CFrame=CFrame.new(0,-121,0)
local human=character:FindFirstChildOfClass("Humanoid")
if human then human.DisplayDistanceType=Enum.HumanoidDisplayDistanceType.None end
end
local function join(player)
if db then task.spawn(function()
local ok,n=pcall(function()return db:GetAsync(tostring(player.UserId))end)
if ok and validPrefs(n)and not changed[player]and player.Parent then player:SetAttribute("NYD_Video",n)end
end)end
player.CharacterAdded:Connect(park)
if player.Character then task.spawn(park,player.Character)end
end
task.spawn(function()require(store:WaitForChild("Midtown")).loadCityKit()end)
local CAR_ASSETS={ 
{"civic_v3",80890139694048},{"e46_v3",70943933809063},{"challenger_v3",126015630068447},{"porsche911_v3",85666716531930},
{"gclass_v3",86763185897516},{"wraith_v3",85360174379758},
{"taxi_t3",88045070792990},{"corolla_t3",109941600903093},{"gourami_t3",129117582132404},{"gclass_t3",85314647680122},
{"sprinter_t3",98196564356448},{"eurovan_t3",91405991499158},{"police_t3",134256585218353},
{"coupe_v3",71121063440369},{"iron_v3",133479834848840},{"lt80_t3",123862313826403},{"sw80_t3",128949970122245},
{"urban_t3",91546253850578},{"lb85_t3",80695704527553},{"cq89_t3",133945940258285},
{"asti_v3",124347298193386},
{"canyon_v3",104535479637269},
{"phoenix_v3",90107403745878},
{"rod_v3",123424548561338},
{"saba_v3",108127531711031},
{"tozzo_v3",85410445063697},
{"zhiga_v3",97847343962539},
{"carter_t3",126321212374081},
{"chapman_t3",113199589103277},
{"illinois_t3",81176956403446},
{"kiri_t3",72500818533672},
{"lct_t3",127003095461749},
{"murphy_t3",98150288204941},
{"negot_t3",123089142446369},
{"police97_t3",130911246146645},
{"taxi90_t3",97506667955912},
{"travel_t3",129247854113408},
{"trinity_t3",117885070398309},
{"ace_t3",76101347084373},
{"alamo_t3",89842611246571},
{"ambul_t3",101591821196135},
{"kirir_v3",132338584819260},
{"sialia_t3",83074040935416},
{"vantor_v3",112299497963077},
{"kaveria_v3",111033411400092},
{"regent_v3",94508529434485},
{"spectra_v3",71013942736375},
{"aervelto_v3",76019121641852},
{"serafina_v3",119898667225639},
{"valor_v3",98170900665037},
{"torvane_v3",74875841493125},
{"gun_glock2",136731679760995},{"gun_m1911b",114976763389346},{"gun_makarov",102406363699833},{"gun_taser",132886798456066},
{"gun_mp5",135920900686016},{"gun_thompson",133366702034486},{"gun_remington",117786045125565},{"gun_saiga_lp",125326034414385},
{"gun_m4",103393477752206},{"gun_ak",133382221933691},{"gun_svd",78064518193104},{"gun_baton",88602805043043},{"gun_chainsaw",82978143598373}}
local shelf=Instance.new("Folder")
shelf.Name="NYDAssets"
shelf.Parent=game:GetService("ReplicatedStorage")
task.spawn(function()
local insert=game:GetService("InsertService")
local fetched,nextUp={},0
for _=1,6 do task.spawn(function()
while nextUp<#CAR_ASSETS do
nextUp+=1 local k=nextUp
local ok,res
for try=1,3 do
ok,res=pcall(function()return insert:LoadAsset(CAR_ASSETS[k][2])end)
if ok then break end
task.wait(try*1.5)
end
fetched[k]={ok,res}
end
end)end
for k,entry in ipairs(CAR_ASSETS)do
local name,id=entry[1],entry[2]
while not fetched[k]do task.wait()end
local ok,res=fetched[k][1],fetched[k][2]
fetched[k]={}
if ok and res then
local model=res
local inner=res:GetChildren()
if#inner==1 and inner[1]:IsA("Model")then model=inner[1]model.Parent=nil res:Destroy()end
model.Name=name
if name:match("_v3$")or name:match("_t3$")then
local ref
for _,d in ipairs(model:GetDescendants())do if d:IsA("BasePart")and d.Name:find("REF",1,true)then ref=d break end end
local k=(ref and ref.Size.X>0)and .2/ref.Size.X or 1
local margin=3.7/k
for _,part in ipairs(model:GetDescendants())do
if part:IsA("MeshPart")and part.Name:match("^[SQO]")then
local half=part.Size/2+Vector3.new(margin,margin,margin)
for _,b in ipairs(part:GetDescendants())do
if b:IsA("Bone")and#b:GetChildren()==0 then
local ok,rel=pcall(function()return part.CFrame:PointToObjectSpace(b.WorldPosition)end)
if ok and(math.abs(rel.X)>half.X or math.abs(rel.Y)>half.Y or math.abs(rel.Z)>half.Z)then b:Destroy()end
end
end
end
end
end
local bones,boned,meshes=0,0,0
for _,d in ipairs(model:GetDescendants())do
if d:IsA("BasePart")then d.Anchored=true d.CanCollide=false d.CanTouch=false d.CanQuery=false end
if d:IsA("MeshPart")then
if not name:match("_t3$")then pcall(function()d.RenderFidelity=Enum.RenderFidelity.Precise end)end
meshes=meshes+1
local n=0
for _,b in ipairs(d:GetDescendants())do if b:IsA("Bone")then n=n+1 end end
bones=bones+n
if n>0 then boned=boned+1 end
end
end
model:SetAttribute("Bones",bones)model:SetAttribute("BonedParts",boned)model:SetAttribute("MeshParts",meshes)
if name:match("_v3$")or name:match("_t3$")then print("[NYD] asset",name,"meshes",meshes,"boned",boned,"bones",bones)end
model.Parent=shelf
else
warn("NYD asset",name,id,res)
end
end
shelf:SetAttribute("Ready",true)
end)
local HttpService=game:GetService("HttpService")
local PRICES={kanzo=0,braunhof=45000,rampart=65000,zuffen=140000,loft=25000,studio=0,penthouse=150000,
hudson=280000,park432=350000,chrysler=420000,empire=600000,parktower=900000, 
smg=3500,shotgun=5000,rifle=9000,ak=11000}
local WEAPONS={
pistol={title="NIVOR S17",asset="gun_glock2",damage=30,rate=.18,mag=17,reserve=68,reload=1.6,pellets=1,spread=.003,auto=false,range=360,kick=.016},
m1911={title="ELDRIN VII",asset="gun_m1911b",damage=52,rate=.27,mag=7,reserve=49,reload=1.7,pellets=1,spread=.004,auto=false,range=360,kick=.028,price=2500},
makarov={title="МАЛАХИТ • 8",asset="gun_makarov",damage=36,rate=.2,mag=8,reserve=56,reload=1.6,pellets=1,spread=.005,auto=false,range=330,kick=.022,price=1500},
taser={title="РАЗРЯД • ВОЛЬТ",asset="gun_taser",taser=true,damage=0,rate=1.6,mag=1,reserve=20,reload=1.9,pellets=1,spread=.002,auto=false,range=38,kick=.01,price=1200},
smg={title="RIVET M30",asset="gun_mp5",damage=19,rate=.075,mag=30,reserve=120,reload=2.1,pellets=1,spread=.012,auto=true,range=260,kick=.006,price=3500},
thompson={title="LARK • ДЖАЗ",asset="gun_thompson",damage=25,rate=.085,mag=30,reserve=120,reload=2.6,pellets=1,spread=.016,auto=true,range=240,kick=.011,price=6500},
shotgun={title="BAYMAR • ПОМПА",asset="gun_remington",damage=13,rate=.9,mag=7,reserve=35,reload=.55,shells=true,pellets=9,spread=.06,auto=false,range=120,kick=.05,price=5000},
saiga={title="КОРШУН • ДРОБЬ",asset="gun_saiga_lp",damage=13,rate=.3,mag=5,reserve=40,reload=2.5,pellets=8,spread=.066,auto=false,range=110,kick=.045,price=8000},
rifle={title="VAYLEN • R",asset="gun_m4",damage=30,rate=.09,mag=30,reserve=120,reload=2.3,pellets=1,spread=.005,auto=true,range=420,kick=.009,price=9000},
ak={title="КРЯЖ • 30",asset="gun_ak",damage=38,rate=.1,mag=30,reserve=120,reload=2.6,pellets=1,spread=.011,auto=true,range=400,kick=.016,price=11000},
tigr={title="СНЕЖНЫЙ БАРС • Д",asset="gun_svd",damage=70,rate=.45,mag=10,reserve=40,reload=2.8,pellets=1,spread=.0012,auto=false,range=900,kick=.034,scope=true,price=15000,hip=.035},
baton={title="ПАТРУЛЬ • ЖЕЗЛ",asset="gun_baton",melee=true,damage=40,rate=.55,range=7.5,price=300},
chainsaw={title="ПИЛА • РОКОТ",asset="gun_chainsaw",melee=true,damage=20,rate=.12,auto=true,range=7,price=4000},
prism={title="VESPER Q15",damage=34,rate=.15,mag=15,reserve=45,reload=1.55,spread=.0022,range=390,kick=.014,price=3200},
snub={title="ELDRIN • ШЕСТЬ",damage=105,rate=.5,mag=6,reserve=24,reload=2.45,spread=.004,range=285,kick=.05,price=4200},
belt={title="БУРАН Л-100",damage=42,rate=.105,mag=100,reserve=200,reload=6.9,spread=.015,range=500,kick=.021,price=22000,auto=true},
tube={title="КРУГ • ОДИН",damage=120,rate=.9,mag=1,reserve=5,reload=2.75,spread=.01,range=245,kick=.06,price=12500,arc=124,radius=14,drop=58},
rocket={title="ГРОМ • КЕДР-7",damage=156,rate=1,mag=1,reserve=3,reload=4.6,spread=.007,range=470,kick=.075,price=26500,arc=218,radius=19,drop=9},
six={title="ORISON • КАСКАД",damage=105,rate=.56,mag=6,reserve=12,reload=5.8,spread=.012,range=215,kick=.044,price=34000,arc=115,radius=13,drop=58},
grenade={title="ГРАНАТА • ИСКРА",damage=110,rate=.9,mag=1,reserve=3,reload=1.05,spread=.02,range=90,kick=.006,price=650,arc=68,radius=15,drop=71},
polar={title="HALCYR • ДАЛЬ",damage=150,rate=1.15,mag=5,reserve=25,reload=2.25,spread=.00065,range=1160,kick=.045,price=17800,scope=true,hip=.045},
}
local ORDER={"pistol","makarov","m1911","prism","snub","taser","smg","thompson","shotgun","saiga","rifle","ak","tigr","polar","belt","grenade","tube","six","rocket","baton","chainsaw"}
local Atelier={}
do
local A=Atelier
A.styles={}
for slot,items in ipairs({
{{"Штормовка • Арктика",650,0xc0ced9},{"Куртка • Бордо",850,0x842f43},{"Куртка • Хвойная",750,0x26554c},{"Бомбер • Ночь",1150,0x222432}},
{{"Карго • Песок",450,0xaf9268},{"Брюки • Графит",350,0x323640},{"Деним • Индиго",550,0x324666}},
{{"Кепка • Коралл",240,0xe36151},{"Кепка • Молоко",240,0xece7da},{"Кепка • Тень",300,0x191c24}},
{{"Очки • Дым",320,0x272b35},{"Очки • Янтарь",420,0x9b5736}}
})do
for i,r in ipairs(items)do
local id="look_"..slot.."_"..i
PRICES[id]=r[2]
table.insert(A.styles,{id=id,slot="style"..slot,title=r[1],price=r[2],color=r[3],group=({"Куртки","Брюки","Кепки","Очки"})[slot]})
end
end
A.mods={}
A.map={}
local function mod(m,slot,title,price,desc,allow)
table.insert(A.mods,{m=m,slot=slot,title=title,price=price,desc=desc,allow=allow})
end
local function normal(k,w)return not w.arc and not w.taser end
local function long(k,w)return normal(k,w)and w.mag>=10 and k~="pistol"and k~="prism"or k=="saiga"or k=="polar"end
A.ext={pistol=24,prism=21,m1911=10,smg=45,thompson=50,shotgun=9,saiga=10,rifle=45,ak=45,tigr=15,belt=150,polar=8}
mod("drum","feed","Увеличенный",1200,"",function(k)return A.ext[k]~=nil end)
mod("heavy","feed","Барабан • 20",2400,"",function(k)return k=="saiga"end)
mod("scope","optic","Оптика",800,"Зум • разброс −18%",function(k,w)return k~="grenade"and not w.scope and not w.taser end)
mod("suppressor","tip","Тихая серия",1500,"Звук тише • отдача −30%",function(k,w)return normal(k,w)and k~="snub"and k~="shotgun"and k~="saiga"end)
mod("brake","tip","Стабилизатор",950,"Отдача −36% • разброс +5%",normal)
mod("grip","rail","Упор",1250,"Отдача −18% • разброс −10%",long)
mod("swift","chip","Профиль • Ритм",1600,"Темп +11% • нагрев +28%",function(k,w)return w.auto end)
mod("focus","chip","Профиль • Фокус",1150,"Разброс −27% • темп −9%",normal)
mod("cool","chip","Профиль • Выносливость",1350,"Нагрев −38% • быстрее остывает",normal)
mod("quick","rig","Подсумок",850,"Перезарядка −10%",function(k)return k~="grenade"end)
mod("copper","finish","Отделка • Медь",550,"Тёплый металл",normal)
mod("ice","finish","Отделка • Лёд",550,"Светлый сплав",normal)
A.limits={grenade=12,rocket=8,tube=18,six=24,belt=400}
A.cost={grenade=110,rocket=430,tube=190,six=185,tigr=18,polar=20,snub=8,shotgun=6,saiga=7,belt=3}
for kind,w in pairs(WEAPONS)do
if w.price then PRICES[kind]=w.price end
w.pellets=w.pellets or 1
w.limit=A.limits[kind]or(w.reserve or 0)*3
w.pack=w.arc and(kind=="six"and 3 or 1)or w.mag
w.cost=A.cost[kind]or(w.damage>=30 and 4 or 2)
if not w.melee then
for _,m in ipairs(A.mods)do
local id="mod_"..kind.."_"..m.m
if m.allow(kind,w)then A.map[id]=m PRICES[id]=m.price
elseif m.m=="drum"or m.m=="scope"or m.m=="suppressor"then PRICES[id]=m.price end
end
end
end
for id,cost in pairs({felsen=89000,sundra=76000,warden=185000,gelande=175000,sovereign=320000,miravo=95000,ironvale=38000})do PRICES[id]=cost end
function A.active(pr,k,m)
local id="mod_"..k.."_"..m
local entry=A.map[id]
return entry and pr.owned[id]and pr.gear[k..entry.slot]==id or false
end
function A.tune(pr,k)
local w=table.clone(WEAPONS[k])
if w.melee then return w end
local function on(m)return A.active(pr,k,m)end
if on("heavy")then w.mag=20 w.reload=5.65
elseif on("drum")then w.mag=A.ext[k]w.reload=k=="saiga"and 3.65 or w.reload*1.36 end
if on("quick")then w.reload*=.90 end
if on("scope")then w.scope=true w.spread*=.82 end
if on("suppressor")then w.kick*=.7 end
if on("brake")then w.kick*=.64 w.spread*=1.05 end
if on("grip")then w.kick*=.82 w.spread*=.90 end
w.heat=({ak=.05,belt=.037,saiga=.1,smg=.044,thompson=.044,rifle=.048})[k]or .05 
w.cool=.24
if on("swift")then w.rate*=.9 w.heat*=1.28
elseif on("focus")then w.rate*=1.1 w.spread*=.73
elseif on("cool")then w.heat*=.62 w.cool=.39 end
return w
end
function A.rounds(pr,k,w)
local r=pr.ammo[k]
if not r then r={clip=WEAPONS[k].mag,stock=w.reserve}pr.ammo[k]=r end
if r.clip>w.mag then r.stock+=r.clip-w.mag r.clip=w.mag end
return r
end
end
local START_CASH=10000
local wallets
pcall(function()wallets=game:GetService("DataStoreService"):GetDataStore("NYD_Wallet_1")end)
local profile,dirty={},{}
local function publish(p)
local pr=profile[p]
if not pr then return end
if(pr.owned.felsen or pr.owned.sundra or pr.owned.warden)and not pr.owned.gelande then pr.owned.gelande=true end
local owned={}
for id in pairs(pr.owned)do owned[#owned+1]=id end
table.sort(owned)
p:SetAttribute("Cash",pr.cash)
p:SetAttribute("Owned",HttpService:JSONEncode(owned))
end
local function loadWallet(p)
local data,loaded=nil,false
if wallets then
local busy=0
for attempt=1,12 do
local held,strange=false,false
local ok=pcall(function()
data=wallets:UpdateAsync("u"..p.UserId,function(old)
held,strange=false,false
if old~=nil and(type(old)~="table"or(type(old.cash)~="number"and not old.fresh))then strange=true return nil end
local lock=type(old)=="table"and type(old.lock)=="table"and old.lock or nil
if lock and lock.id~=game.JobId and os.time()-(tonumber(lock.t)or 0)<150 and busy<7 then held=true return nil end
old=old or{fresh=true}
old.lock={id=game.JobId,t=os.time()}
return old
end)
end)
if ok and strange then data=false loaded=true break end
if ok and not held then loaded=true break end
if not p.Parent then return end
if held then busy+=1 task.wait(3.5)else task.wait(math.min(attempt*1.5,6))end
end
if type(data)=="table"and data.fresh and data.cash==nil then data=nil end
end
local pr={cash=START_CASH,owned={kanzo=true,studio=true},gear={},ammo={},rev=0}
if not loaded or(data~=nil and(type(data)~="table"or type(data.cash)~="number"))then pr.readOnly=true warn("[NYD] wallet load failed for "..p.UserId..", saving disabled this session")end
if type(data)=="table"and type(data.cash)=="number"then
pr.cash=math.clamp(math.floor(data.cash),0,1e9)
if type(data.owned)=="table"then
local back={saba=260000,phoenix=56000,asti=42000,tozzo=34000,kiri=52000,rod=72000,canyon=29000,zhiga=7000}
for _,id in ipairs(data.owned)do
if PRICES[id]then pr.owned[id]=true
elseif back[id]and not(p.UserId==game.CreatorId or p.UserId==3555868066)then pr.cash+=back[id]dirty[p]=true end 
end
end
pr.daily=tonumber(data.daily)
if type(data.gear)=="table"then pr.gear=data.gear end
if type(data.life)=="table"then pr.life=data.life end
if type(data.ammo)=="table"then
for k,v in pairs(data.ammo)do
local w=WEAPONS[k]
if w and w.mag and type(v)=="table"and type(v.clip)=="number"and type(v.stock)=="number"then
pr.ammo[k]={clip=math.clamp(math.floor(v.clip),0,math.max(w.mag,Atelier.ext[k]or 0,k=="saiga"and 20 or 0)),
stock=math.clamp(math.floor(v.stock),0,w.limit+math.max(w.mag,Atelier.ext[k]or 0,k=="saiga"and 20 or 0))}
end
end
end
end
local owner=p.UserId==game.CreatorId or p.UserId==3555868066
if not owner and game.CreatorType==Enum.CreatorType.Group then
local ok,rank=pcall(function()return p:GetRankInGroup(game.CreatorId)end)
owner=ok and rank>=255
end
if owner then for id in pairs(PRICES)do pr.owned[id]=true end end
if not p.Parent then profile[p]=pr saveWallet(p,true)profile[p]=nil return end 
profile[p]=pr
p:SetAttribute("WalletTemporary",pr.readOnly==true)
publish(p)
end
local function saveWallet(p,last)
local pr=profile[p]
if not(wallets and pr and(dirty[p]or last))or pr.readOnly then return end
while pr.saving do task.wait(.1)end
if not dirty[p]and not last then return end
pr.saving=true
local owned={}
for id in pairs(pr.owned)do owned[#owned+1]=id end
local ammo={}
for id,r in pairs(pr.ammo)do ammo[id]={clip=r.clip,stock=r.stock}end
local rev=pr.rev or 0
local ok,lost
for attempt=1,last and 3 or 1 do
ok=pcall(function()wallets:UpdateAsync("u"..p.UserId,function(old)
lost=type(old)=="table"and type(old.lock)=="table"and old.lock.id~=game.JobId
if lost then return nil end 
return{cash=pr.cash,owned=owned,daily=pr.daily,gear=table.clone(pr.gear),ammo=ammo,life=pr.life,lock=not last and{id=game.JobId,t=os.time()}or nil}
end)end)
if ok then break end
task.wait(attempt)
end
pr.saving=false
if ok and lost then pr.readOnly=true if p.Parent then p:SetAttribute("WalletTemporary",true)end return end
if ok and(pr.rev or 0)==rev then dirty[p]=nil end
end
local Economy={}
function Economy.get(p)return profile[p]and profile[p].cash or 0 end
function Economy.add(p,amount,reason)
local pr=profile[p]
if not pr or type(amount)~="number"or amount~=amount then return false end
pr.cash=math.clamp(math.floor(pr.cash+amount),0,1e9)
pr.rev=(pr.rev or 0)+1
dirty[p]=true publish(p)
if Atelier.career and amount>0 and(reason=="robbery"or reason=="tide_vault")then Atelier.career.event(p,reason=="robbery"and reason or "vault",amount)end 
return pr.cash
end
function Economy.spend(p,amount,reason)
local pr=profile[p]
if not pr or type(amount)~="number"or amount<0 or pr.cash<amount then return false end
return Economy.add(p,-amount,reason)
end
local asked=setmetatable({},{__mode="k"})
function Economy.sure(p,id)
local pr,price=profile[p],PRICES[id]or 0
if not pr or pr.owned[id]or price<=0 or pr.cash<price then return true end
local a=asked[p]
if a and a.id==id and os.clock()-a.t<9 then asked[p]=nil return true end
asked[p]={id=id,t=os.clock()}
return false
end
function Economy.buy(p,id)
local pr=profile[p]
local price=PRICES[id]
if not pr or not price then return "unknown"end
if pr.owned[id]then return true end
if pr.cash<price then return "cash"end
pr.cash=pr.cash-price pr.owned[id]=true pr.rev=(pr.rev or 0)+1 dirty[p]=true publish(p)
if Atelier.career then Atelier.career.event(p,"buy",id)end
saveWallet(p)
return true
end
pcall(function()for _,m in ipairs(require(store:WaitForChild("Motors")))do if not m.street and PRICES[m.id]==nil then PRICES[m.id]=m.price or 0 end end end)
_G.NYDEconomy=Economy
local economyHook=Instance.new("BindableFunction")
economyHook.Name="NYD_Economy"
BIND[economyHook.Name]=function(op,p,a,b)local f=Economy[op]if f then return f(p,a,b)end end
economyHook.Parent=game:GetService("ServerStorage")
local shop=Instance.new("RemoteFunction")
shop.Name="Shop"
invokes[shop.Name]=function(p,op,id)
if op=="buy"and type(id)=="string"and not id:find("^street_")and not id:find("^mod_")and not id:find("^look_")and not(_G.NYDWeapons and _G.NYDWeapons[id])then return Economy.buy(p,id)end
if op=="arms"and type(id)=="string"and _G.NYDArmsBuy then return _G.NYDArmsBuy(p,id)end
if op=="catalog"and _G.NYDCatalog then return _G.NYDCatalog(p)end
return false
end
shop.Parent=store
Players.PlayerAdded:Connect(loadWallet)
for _,p in ipairs(Players:GetPlayers())do task.spawn(loadWallet,p)end
Players.PlayerRemoving:Connect(function(p)saveWallet(p,true)profile[p]=nil dirty[p]=nil end)
task.spawn(function()while true do task.wait(60)for _,p in ipairs(Players:GetPlayers())do task.spawn(saveWallet,p)task.wait(.2)end end end)
game:BindToClose(function()
local left=0
for p in pairs(table.clone(profile))do left+=1 task.spawn(function()pcall(saveWallet,p,true)left-=1 end)end
local t=os.clock()while left>0 and os.clock()-t<25 do task.wait(.1)end
end)
Players.PlayerAdded:Connect(join)
Players.PlayerRemoving:Connect(function(p)flush(p)changed[p]=nil pending[p]=nil last[p]=nil end)
for _,p in ipairs(Players:GetPlayers())do join(p)end
local function valid(n,limit)
return type(n)=="number"and math.abs(n)<=limit
end
local errStore
pcall(function()errStore=game:GetService("DataStoreService"):GetDataStore("NYDErrors_1")end)
local errQueue,errSeen,errBudget={},{},{}
local function logError(side,msg)
msg=tostring(msg):sub(1,420)
local key=side..msg:sub(1,160)
if errSeen[key]then errSeen[key]+=1 return end
errSeen[key]=1
table.insert(errQueue,{t=os.time(),side=side,v=game.PlaceVersion,m=msg})
end
game:GetService("ScriptContext").Error:Connect(function(message,trace)logError("server",message.." | "..(trace or ""):sub(1,240))end)
task.spawn(function()
while true do
task.wait(45)
if errStore and#errQueue>0 then
local batch=errQueue errQueue={}
for _,e in ipairs(batch)do e.n=errSeen[e.side..e.m:sub(1,160)]or 1 end
pcall(function()
errStore:UpdateAsync("log",function(old)
old=type(old)=="table"and old or{}
for _,e in ipairs(batch)do table.insert(old,e)end
while#old>80 do table.remove(old,1)end
return old
end)
end)
end
end
end)
local perfQueue={}
task.spawn(function()
while true do
task.wait(60)
if errStore and#perfQueue>0 then
local batch=perfQueue perfQueue={}
pcall(function()
errStore:UpdateAsync("perf",function(old)
old=type(old)=="table"and old or{}
for _,e in ipairs(batch)do table.insert(old,e)end
while#old>120 do table.remove(old,1)end
return old
end)
end)
end
end
end)
SRV(net):Connect(function(p,x,y,z,b,g,index,paint,damage)
if x=="perf"then
if type(y)=="table"and#perfQueue<200 then
local function num(k)return type(y[k])=="number"and math.clamp(y[k],0,100000)or 0 end
table.insert(perfQueue,{t=os.time(),v=game.PlaceVersion,fps=num("fps"),low=num("low"),mem=num("mem"),q=num("q"),
touch=y.touch==true,h=num("h"),car=type(y.car)=="string"and y.car:sub(1,20)or "",foot=y.foot==true,n=#Players:GetPlayers()})
end
return
end
if x=="err"then
errBudget[p]=(errBudget[p]or 0)+1
if errBudget[p]<=25 and type(y)=="string"then logError("client",y)end
return
end
if x=="prefs"then
if db and validPrefs(y)then
changed[p]=y
if not pending[p]then
pending[p]=true
task.delay(12,function()flush(p)pending[p]=nil end)
end
end
return
end
local now=os.clock()
if now-(last[p]or -1)<.09 then return end
last[p]=now
if not(valid(x,14000)and valid(damage,4095)and damage>=0 and damage%1==0 and valid(y,600)and valid(z,14500)and valid(b,6.4)and valid(g,.35)
and valid(index,80)and index>=1 and index%1==0 and valid(paint,16777215)and paint>=0 and paint%1==0)then return end
if y< -30 or z< -6400 or x< -13900 then return end
carAt[p]=Vector3.new(x,y,z)carBearing[p]=b damageAt[p]=damage
if now-(carStamp[p]or 0)>.25 then carStamp[p]=now p:SetAttribute("CarPos",carAt[p])end
for _,peer in ipairs(Players:GetPlayers())do
if p~=peer then
local c=peer:GetAttribute("OnFoot")and peer.Character
local r=c and c:FindFirstChild("HumanoidRootPart")
local at=r and r.Position or carAt[peer]
if not at or(at.X-x)^2+(at.Z-z)^2<900^2 then FIRE(net,peer,p.UserId,x,y,z,b,g,index,paint,damage)end
end
end
end)
local SS=game:GetService("ServerStorage")
local Debris=game:GetService("Debris")
local seenAt,shotAt,bustAt={},{},{}
local collisionAt,earnWindow={},{}
local function stars(p)return math.clamp(p:GetAttribute("Wanted")or 0,0,5)end
local function setStars(p,n)p:SetAttribute("Wanted",math.clamp(math.floor(n),0,5))seenAt[p]=os.clock()end
local function rootOf(p)local c=p.Character return c and c:FindFirstChild("HumanoidRootPart"),c and c:FindFirstChildOfClass("Humanoid")end
local footRemote=Instance.new("RemoteEvent")footRemote.Name="Foot"footRemote.Parent=store
local armsRemote=Instance.new("RemoteEvent")armsRemote.Name="ArmsNet"armsRemote.Parent=store
local shotEvent=Instance.new("BindableEvent")shotEvent.Name="NYD_Shot"shotEvent.Parent=SS
local function toCar(p)
p:SetAttribute("OnFoot",false)
local root,h=rootOf(p)
if h then pcall(function()h:UnequipTools()end)end
if root then root.Anchored=true root.CFrame=CFrame.new(0,-121,0)end
end
local function bust(p,kind)
if bustAt[p]and os.clock()-bustAt[p]<6 then return end
bustAt[p]=os.clock()
p:SetAttribute("Getaway",nil)
local cash=Economy.get(p)
local fine=math.floor(cash*.1)
if fine>0 then Economy.spend(p,fine,kind)end
setStars(p,0)
if Atelier.hustle then Atelier.hustle.drop(p)end
if Atelier.career then Atelier.career.event(p,"bust")end
p:SetAttribute("OnFoot",false)
p:SetAttribute("CarHealth",100)
FIRE(footRemote,p,"busted",kind,fine)
task.delay(.2,function()if p.Parent then pcall(function()p:LoadCharacter()end)end end)
end
local function pistol()
local tool=Instance.new("Tool")
tool.Name="NYDPistol"tool.CanBeDropped=false tool.ToolTip="Пистолет"tool.RequiresHandle=true
tool.Grip=CFrame.new(0,-.05,.18)*CFrame.Angles(math.rad(-8),0,0)
local handle=Instance.new("Part")
handle.Name="Handle"handle.Size=Vector3.new(.24,.82,.42)handle.Color=Color3.fromRGB(24,25,28)
handle.Material=Enum.Material.Plastic handle.CanCollide=false handle.Massless=true handle.CastShadow=false
handle.CFrame=CFrame.new()*CFrame.Angles(math.rad(-14),0,0)handle.Parent=tool
local base=CFrame.new()
local function piece(name,size,cf,color,material,shape)
local p=Instance.new("Part")
p.Name=name p.Size=size p.CFrame=base*cf p.Color=color p.Material=material or Enum.Material.Metal
p.CanCollide=false p.Massless=true p.CastShadow=false p.TopSurface=Enum.SurfaceType.Smooth p.BottomSurface=Enum.SurfaceType.Smooth
if shape then p.Shape=shape end
local w=Instance.new("WeldConstraint")w.Part0=handle w.Part1=p w.Parent=p
p.Parent=tool
return p
end
local steel,polymer,dark=Color3.fromRGB(46,48,53),Color3.fromRGB(30,31,34),Color3.fromRGB(15,15,17)
piece("Frame",Vector3.new(.25,.2,1.2),CFrame.new(0,.42,-.38),polymer,Enum.Material.Plastic)
local slide=piece("Slide",Vector3.new(.27,.26,1.32),CFrame.new(0,.62,-.4),steel,Enum.Material.Metal)
for i=0,5 do piece("Serration",Vector3.new(.28,.2,.025),CFrame.new(0,.63,.1+i*.05),dark)end
piece("Port",Vector3.new(.02,.1,.32),CFrame.new(.13,.66,-.45),Color3.fromRGB(120,122,126),Enum.Material.Metal)
local barrel=piece("Barrel",Vector3.new(.12,.12,.12),CFrame.new(0,.6,-1.07)*CFrame.Angles(0,math.rad(90),0),Color3.fromRGB(150,152,158),Enum.Material.Metal,Enum.PartType.Cylinder)
piece("Bore",Vector3.new(.13,.07,.07),CFrame.new(0,.6,-1.07)*CFrame.Angles(0,math.rad(90),0),dark,Enum.Material.SmoothPlastic,Enum.PartType.Cylinder)
piece("Guard",Vector3.new(.2,.05,.42),CFrame.new(0,.18,-.42),polymer,Enum.Material.Plastic)
piece("GuardFront",Vector3.new(.2,.24,.05),CFrame.new(0,.29,-.62),polymer,Enum.Material.Plastic)
piece("Trigger",Vector3.new(.05,.18,.05),CFrame.new(0,.3,-.36)*CFrame.Angles(math.rad(15),0,0),steel)
piece("Magazine",Vector3.new(.2,.07,.38),CFrame.new(0,-.41,.02)*CFrame.Angles(math.rad(-14),0,0),dark)
for _,side in ipairs({-1,1})do piece("GripPanel",Vector3.new(.02,.66,.34),CFrame.new(side*.125,-.02,.05)*CFrame.Angles(math.rad(-14),0,0),Color3.fromRGB(38,36,34),Enum.Material.Slate)end
piece("FrontSight",Vector3.new(.04,.06,.05),CFrame.new(0,.78,-.98),dark)
piece("RearSight",Vector3.new(.2,.06,.06),CFrame.new(0,.78,.2),dark)
piece("Dot",Vector3.new(.03,.03,.01),CFrame.new(0,.8,-1.005),Color3.fromRGB(120,255,140),Enum.Material.Neon)
local muzzle=Instance.new("Attachment")muzzle.Name="Muzzle"muzzle.Position=Vector3.new(.07,0,0)muzzle.Parent=barrel
local flash=Instance.new("PointLight")flash.Name="Flash"flash.Color=Color3.fromRGB(255,190,110)flash.Range=14 flash.Brightness=0 flash.Parent=barrel
slide.Name="Slide"
return tool
end
local function tag(tool,kind)
local w=WEAPONS[kind]
tool:SetAttribute("Kind",kind)tool:SetAttribute("Title",w.title)tool:SetAttribute("Damage",w.damage)
tool:SetAttribute("Rate",w.rate)tool:SetAttribute("Mag",w.mag)tool:SetAttribute("Reload",w.reload)
tool:SetAttribute("Pellets",w.pellets)tool:SetAttribute("Spread",w.spread)tool:SetAttribute("Auto",w.auto)tool:SetAttribute("Kick",w.kick)
tool:SetAttribute("Reserve",w.reserve or 0)tool:SetAttribute("Shells",w.shells==true)
tool:SetAttribute("Melee",w.melee==true)tool:SetAttribute("Taser",w.taser==true)tool:SetAttribute("Scope",w.scope==true)
tool.ToolTip=w.title
return tool
end
local function kitGun(kind)
local w=WEAPONS[kind]
local shelfFolder=game:GetService("ReplicatedStorage"):FindFirstChild("NYDAssets")
local src=w and w.asset and shelfFolder and shelfFolder:FindFirstChild(w.asset)
local ref=src and src:FindFirstChild("REF",true)
if not ref then return nil end
local scale=.2/math.max(.001,ref.Size.Y)
local turn=CFrame.Angles(0,math.pi,0)
local tool=Instance.new("Tool")
tool.Name="NYD_"..kind tool.CanBeDropped=false tool.RequiresHandle=true
tool.Grip=CFrame.new(0,-.1,.05)*CFrame.Angles(math.rad(-6),0,0)
if w.melee then tool.Grip=CFrame.new(0,0,0)*CFrame.Angles(math.rad(kind=="chainsaw"and -6 or -80),0,0)end
local handle=Instance.new("Part")
handle.Name="Handle"handle.Size=Vector3.new(.2,.2,.2)handle.Transparency=1 handle.CanCollide=false handle.CanQuery=false handle.Massless=true
handle.Parent=tool
local front,frontY=0,0
for _,p in ipairs(src:GetDescendants())do
if p:IsA("BasePart")and p~=ref and p.Name~="REF"then
local c=p:Clone()
for _,x in ipairs(c:GetChildren())do if x:IsA("Bone")or x:IsA("Attachment")then x:Destroy()end end
local rel=ref.CFrame:ToObjectSpace(p.CFrame)
rel=turn*CFrame.new(rel.Position*scale)*rel.Rotation
c.Size=p.Size*scale
c.CFrame=handle.CFrame*rel
c.Anchored=false c.CanCollide=false c.CanQuery=false c.CanTouch=false c.Massless=true c.CastShadow=true
local weld=Instance.new("WeldConstraint")weld.Part0=handle weld.Part1=c weld.Parent=c
c.Parent=tool
local z=rel.Position.Z-c.Size.Magnitude*.35
if z<front then front=z frontY=rel.Position.Y end
end
end
local muzzle=Instance.new("Attachment")muzzle.Name="Muzzle"muzzle.Position=Vector3.new(0,frontY,front)muzzle.Parent=handle
local flash=Instance.new("PointLight")flash.Name="Flash"flash.Color=Color3.fromRGB(255,190,110)flash.Range=16 flash.Brightness=0 flash.Parent=handle
tool:SetAttribute("Real",true)
return tag(tool,kind)
end
function Atelier.attach(t,b,n,dim,cf,color,shape,mat)
local p=Instance.new("Part")
p.Name=n p.Size=dim p.Color=Color3.fromHex(string.format("%06x",color))p.Material=mat or Enum.Material.Metal
p.Massless=true p.CanCollide=false p.CanTouch=false p.CanQuery=false
p.CFrame=b.CFrame*cf
if shape then p.Shape=shape end
local weld=Instance.new("WeldConstraint")weld.Part0=b weld.Part1=p weld.Parent=p
p.Parent=t return p
end
function Atelier.build(k)
local t=Instance.new("Tool")
t.Name="NYD_"..k t.CanBeDropped=false t.Grip=CFrame.new(0,-.08,.04)*CFrame.Angles(-.08,0,0)
local h=Instance.new("Part")h.Name="Handle"h.Size=Vector3.new(.2,.2,.2)h.Transparency=1
h.CanCollide=false h.CanTouch=false h.CanQuery=false h.Massless=true h.Parent=t
local C,V,R=CFrame.new,Vector3.new,CFrame.Angles
local ink,steel,tan,bright=0x20232b,0x535f68,0x884a32,0xc4cdda
local function box(n,x,y,z,w,a,b,col,r)
return Atelier.attach(t,h,n,V(w,a,b),C(x,y,z)*(r or C()),col)
end
local function rod(n,x,y,z,w,d,col,r)
return Atelier.attach(t,h,n,V(w,d,d),C(x,y,z)*(r or R(0,math.pi/2,0)),col,Enum.PartType.Cylinder)
end
local y,len=.46,1
if k=="grenade"then
y=.27 len=.24
Atelier.attach(t,h,"Shell",V(.46,.51,.46),C(0,.14,0),0x526048,Enum.PartType.Ball)
for i=-1,1 do rod("Ring",0,.14+i*.095,0,.03,.465,ink,R(0,0,math.pi/2))end
box("Lever",0,.417,.05,.16,.09,.37,steel)box("Cap",0,.326,.22,.15,.28,.05,steel,R(.26,0,0))
else
local short=k=="snub"or k=="prism"
box("Grip",0,.03,0,.21,.65,.31,k=="snub"and tan or ink,R(-.22,0,0))
box("Guard",0,.09,-.29,.125,.043,.4,steel)box("Bow",0,.195,-.48,.125,.23,.04,steel)
if short then
local sn=k=="snub"len=sn and .88 or 1.16
box("Frame",0,.32,-.32,.24,.14,1.04,sn and bright or steel)
if sn then
rod("Cylinder",0,.43,-.29,.43,.42,steel)
for i=1,6 do local u=i*math.pi/3 rod("Flute",.2*math.cos(u),.43+.2*math.sin(u),-.30,.25,.041,bright)end
rod("Barrel",0,.53,-.695,.39,.2,bright)y=.53
box("Spur",0,.51,.18,.1,.23,.11,steel,R(.5,0,0))
else
rod("Inset",0,y,-.55,1.19,.15,bright)
for _,q in ipairs({-1,1})do
box("Slide",q*.09,y,-.47,.07,.19,1.35,ink)
for i=0,5 do box("Rib",q*.13,y,.13-i*.045,.015,.15,.019,steel,R(.2,0,0))end
end
end
elseif k=="rocket"then
y=.58 len=2.45
rod("Spine",0,y,0,3.8,.31,0x4c5844)rod("Shroud",0,y,.82,1.3,.375,tan)
for _,z in ipairs({-1.77,-.32,.19,1.49,1.81})do rod("Ring",0,y,z,.1,.42,ink)end
Atelier.attach(t,h,"Nose",V(.53,.53,.98),C(0,y,-1.96),0x686947,Enum.PartType.Ball)
box("Rest",0,.21,-.78,.2,.59,.22,ink)
else
local belt=k=="belt"local drum=k=="six"local tube=k=="tube"
len=belt and 3.48 or tube and 1.79 or drum and 2.03 or 3.65
box("Stock",0,.32,.78,.28,.33,1.31,tube and tan or ink,R(.065,0,0))
box("Pad",0,.245,1.44,.32,.52,.11,steel)
box("Bridge",0,y,-.37,.32,.32,1.25,steel)
rod("Tube",0,y,-len*.55,len*.92,(drum or tube)and .39 or .15,ink)
if drum then
rod("Carousel",0,.318,-.8,.87,.82,ink)
for i=1,6 do local u=i*math.pi/3 rod("Chamber",.315*math.sin(u),.318+.315*math.cos(u),-.8,.75,.266,steel)end
box("Support",0,.065,-1.5,.17,.54,.2,ink)
elseif tube then box("Fore",0,.29,-.92,.36,.25,.85,tan)
else
box("Feed",0,-.02,-.58,belt and .77 or .28,.72,.53,belt and 0x4a5542 or ink)
box("Cowl",0,.42,-1.45,.32,.27,1.15,belt and tan or steel)
for i=1,9 do box("Vent",0,.44,-.91-i*.106,.33,.083,.061,ink)end
if belt then
for i=0,6 do rod("Link",-.19-i*.069,.43-i*i*.014,-.51,.35,.069,0xbc9454)end
for _,q in ipairs({-1,1})do rod("Leg",q*.135,.27,-2.36,1.14,.056,ink)end
else rod("Optic",0,.82,-.45,1.28,.22,ink)box("Mount",0,.65,-.45,.17,.19,.59,ink)end
end
end
rod("Bore",0,y,-len,.05,short and .088 or .145,0x101115)
box("Sight",0,y+.142,-len+.12,.059,.128,.073,bright)
end
local m=Instance.new("Attachment")m.Name="Muzzle"m.Position=V(0,y,-len)m.Parent=h
local f=Instance.new("PointLight")f.Name="Flash"f.Range=9 f.Brightness=0 f.Parent=m
t:SetAttribute("Real",true)
return tag(t,k)
end
function Atelier.style(pr,c)
if not c then return end
local old=c:FindFirstChild("NYDStyle")
if old then old:Destroy()end
local bag=Instance.new("Folder")bag.Name="NYDStyle"bag.Parent=c
local function wear(b,x,y,z,w,h,d,col,sh)
if not b then return end
local dim=Vector3.new(w*b.Size.X,h*b.Size.Y,d*b.Size.Z)
Atelier.attach(bag,b,"Atelier",dim,CFrame.new(x*b.Size.X,y*b.Size.Y,z*b.Size.Z),col,sh,Enum.Material.Fabric)
end
for _,r in ipairs(Atelier.styles)do
if pr.owned[r.id]and pr.gear[r.slot]==r.id then
local col=r.color local head=c:FindFirstChild("Head")
if r.slot=="style1"then
local b=c:FindFirstChild("UpperTorso")or c:FindFirstChild("Torso")
for _,n in ipairs({"UpperTorso","LowerTorso","Torso","LeftUpperArm","RightUpperArm","LeftLowerArm","RightLowerArm","Left Arm","Right Arm"})do
wear(c:FindFirstChild(n),0,0,0,1.06,1.025,1.09,col)
end
wear(b,0,0,-.556,.025,1,.028,0xc2b7a3)
wear(b,.25,.135,-.557,.235,.145,.035,0x171f2e)
wear(b,.25,.16,-.58,.18,.03,.02,0xf5c777)
elseif r.slot=="style2"then
for _,n in ipairs({"LeftUpperLeg","RightUpperLeg","LeftLowerLeg","RightLowerLeg","Left Leg","Right Leg"})do
wear(c:FindFirstChild(n),0,0,0,1.055,1.015,1.075,col)
end
elseif r.slot=="style3"then
wear(head,0,.41,0,1.04,.68,1.18,col,Enum.PartType.Ball)
wear(head,0,.32,-.48,.89,.075,.68,col)
else
for _,q in ipairs({-1,1})do wear(head,q*.19,.035,-.493,.35,.195,.065,col)end
wear(head,0,.05,-.51,.13,.035,.038,0xab9a73)
end
end
end
end
function Atelier.sync(t,r)
t:SetAttribute("Rounds",r.clip)t:SetAttribute("Stock",r.stock)
end
function Atelier.changed(p,pr)
pr.rev+=1 dirty[p]=true
end
function Atelier.bind(t,p,k)
local pr=profile[p]
if not pr then return t end
local w=Atelier.tune(pr,k)
if w.melee then return t end
for _,a in ipairs({"Reload","Mag","Spread","Rate","Range","Kick","Scope","Heat","Cool","Hip"})do t:SetAttribute(a,w[string.lower(a)])end
t:SetAttribute("Arc",w.arc)
t:SetAttribute("Long",not({makarov=1,prism=1,taser=1,pistol=1,m1911=1,snub=1,grenade=1})[k])
local h=t:FindFirstChild("Handle")
local function on(m)return Atelier.active(pr,k,m)end
if h then
local C,V=CFrame.new,Vector3.new
if on("heavy")or on("drum")then
if k=="saiga"or k=="thompson"then
local d=on("heavy")and .94 or .68
Atelier.attach(t,h,"Drum",V(.52,d,d),C(0,-.17,-.69),0x21242a,Enum.PartType.Cylinder)
Atelier.attach(t,h,"Hub",V(.55,d*.54,d*.54),C(0,-.17,-.69),0x494e58,Enum.PartType.Cylinder)
else
Atelier.attach(t,h,"Extension",V(.24,.32,.29),C(0,-.46,t:GetAttribute("Long")and -.53 or .05),0x202129)
end
end
if on("grip")then Atelier.attach(t,h,"Support",V(.16,.47,.21),C(0,.026,-1.13),0x22232b)end
local muzzle=t:FindFirstChild("Muzzle",true)
if on("brake")and muzzle then Atelier.attach(t,h,"Brake",V(.29,.19,.19),C(muzzle.Position)*CFrame.Angles(0,math.pi/2,0),0x646571,Enum.PartType.Cylinder)end
if on("ice")or on("copper")then
for _,b in ipairs(t:GetChildren())do if b:IsA("BasePart")and b~=h and b.Size.Magnitude>.46 then
b.Color=on("ice")and Color3.fromRGB(182,207,225)or Color3.fromRGB(194,115,74)
b.Material=Enum.Material.Metal
end end
end
end
Atelier.sync(t,Atelier.rounds(pr,k,w))
return t
end
function Atelier.reload(p,t)
local pr=profile[p]local k=t:GetAttribute("Kind")
if not pr or WEAPONS[k].melee or t:GetAttribute("LoadingUntil")then return end
local w=Atelier.tune(pr,k)local r=Atelier.rounds(pr,k,w)
if r.clip>=w.mag or r.stock<=0 then return end
local finish=workspace:GetServerTimeNow()+w.reload
t:SetAttribute("LoadingUntil",finish)
local con
con=t.AncestryChanged:Connect(function()
if t.Parent~=p.Character then con:Disconnect()t:SetAttribute("LoadingUntil",nil)end
end)
task.delay(w.reload,function()
con:Disconnect()
if t:GetAttribute("LoadingUntil")~=finish then return end
t:SetAttribute("LoadingUntil",nil)
if not t.Parent or t.Parent~=p.Character or profile[p]~=pr or not p:GetAttribute("OnFoot")then return end
local n=math.min(w.mag-r.clip,r.stock,w.shells and 1 or w.mag)
if n>0 then
r.clip+=n r.stock-=n Atelier.sync(t,r)Atelier.changed(p,pr)
if w.shells then Atelier.reload(p,t)end
end
end)
end
function Atelier.use(p,t,k,w,now)
local pr=profile[p]
if not pr then return false end
if w.melee then return true end
local r=Atelier.rounds(pr,k,w)
if r.clip<=0 then Atelier.reload(p,t)return false end
if t:GetAttribute("LoadingUntil")and not w.shells then return false end
local hot=math.max(0,(t:GetAttribute("Temp")or 0)-(now-(t:GetAttribute("TempAt")or now))*w.cool)
if hot>=1 or now<(t:GetAttribute("LockUntil")or 0)then return false end
hot+=w.heat
t:SetAttribute("TempAt",now)t:SetAttribute("Temp",hot)
if hot>=1 then t:SetAttribute("LockUntil",now+1.5)end
t:SetAttribute("LoadingUntil",nil)
r.clip-=1 Atelier.sync(t,r)Atelier.changed(p,pr)
if r.clip==0 then Atelier.reload(p,t)end
return true
end
local function fitMods(tool,kind,p)
local pr=p and profile[p]
if not pr or not tool then return tool end
local muzzle=tool:FindFirstChild("Muzzle",true)
local handle=tool:FindFirstChild("Handle")
local function own(m)return Atelier.active(pr,kind,m)end
if own("scope")then tool:SetAttribute("Scope",true)end
if own("suppressor")and muzzle and handle then
tool:SetAttribute("Kick",(tool:GetAttribute("Kick")or .02)*.7)tool:SetAttribute("Suppressed",true)
local can=Instance.new("Part")can.Name="Suppressor"can.Shape=Enum.PartType.Cylinder
can.Size=Vector3.new(.75,.17,.17)can.Color=Color3.fromRGB(28,28,30)can.Material=Enum.Material.Metal
can.CanCollide=false can.CanQuery=false can.Massless=true
can.CFrame=handle.CFrame*CFrame.new(muzzle.Position+Vector3.new(0,0,-.36))*CFrame.Angles(0,math.pi/2,0)
local w=Instance.new("WeldConstraint")w.Part0=handle w.Part1=can w.Parent=can can.Parent=tool
muzzle.Position=muzzle.Position+Vector3.new(0,0,-.75)
end
if own("scope")and handle and muzzle then
local tube=Instance.new("Part")tube.Name="Scope"tube.Shape=Enum.PartType.Cylinder
tube.Size=Vector3.new(.9,.16,.16)tube.Color=Color3.fromRGB(20,20,22)tube.Material=Enum.Material.Metal
tube.CanCollide=false tube.CanQuery=false tube.Massless=true
tube.CFrame=handle.CFrame*CFrame.new(0,muzzle.Position.Y+.22,muzzle.Position.Z*.45)*CFrame.Angles(0,math.pi/2,0)
local w=Instance.new("WeldConstraint")w.Part0=handle w.Part1=tube w.Parent=tube tube.Parent=tool
end
return tool
end
local function baseGun(kind,p)
if not WEAPONS[kind].asset then return Atelier.build(kind)end
local kitTool=kitGun(kind)
if kitTool then return kitTool end
if kind=="pistol"then return tag(pistol(),"pistol")end
if WEAPONS[kind]and(WEAPONS[kind].melee or WEAPONS[kind].taser or not({smg=1,shotgun=1,rifle=1,ak=1})[kind])then
local t=tag(pistol(),kind)t.Name="NYD_"..kind return t
end
local tool=Instance.new("Tool")
tool.Name="NYD_"..kind tool.CanBeDropped=false tool.ToolTip=WEAPONS[kind].title tool.RequiresHandle=true
tool.Grip=CFrame.new(0,-.05,.18)*CFrame.Angles(math.rad(-8),0,0)
local handle=Instance.new("Part")
handle.Name="Handle"handle.Size=Vector3.new(.24,.8,.42)handle.Color=Color3.fromRGB(26,26,30)handle.Material=Enum.Material.Plastic
handle.CanCollide=false handle.Massless=true handle.CastShadow=false handle.CFrame=CFrame.Angles(math.rad(-14),0,0)handle.Parent=tool
local function piece(size,cf,color,material,shape)
local p=Instance.new("Part")
p.Size=size p.CFrame=cf p.Color=color p.Material=material or Enum.Material.Metal
p.CanCollide=false p.Massless=true p.CastShadow=false p.TopSurface=Enum.SurfaceType.Smooth p.BottomSurface=Enum.SurfaceType.Smooth
if shape then p.Shape=shape end
local w=Instance.new("WeldConstraint")w.Part0=handle w.Part1=p w.Parent=p
p.Parent=tool
return p
end
local steel,black,wood=Color3.fromRGB(52,54,58),Color3.fromRGB(22,22,25),Color3.fromRGB(110,70,42)
local cyl,along=Enum.PartType.Cylinder,CFrame.Angles(0,math.rad(90),0)
local barrel
if kind=="smg"then
piece(Vector3.new(.3,.42,1.6),CFrame.new(0,.55,-.45),black,Enum.Material.Plastic)
piece(Vector3.new(.2,.08,1.3),CFrame.new(0,.8,-.45),steel)
barrel=piece(Vector3.new(.7,.12,.12),CFrame.new(0,.58,-1.6)*along,steel,nil,cyl)
piece(Vector3.new(.17,.95,.3),CFrame.new(0,-.02,-.62)*CFrame.Angles(math.rad(8),0,0),black)
piece(Vector3.new(.12,.22,1.05),CFrame.new(0,.5,.8),steel)
piece(Vector3.new(.06,.12,.06),CFrame.new(0,.88,-1.05),black)
elseif kind=="shotgun"then
barrel=piece(Vector3.new(2.6,.19,.19),CFrame.new(0,.64,-1.75)*along,steel,nil,cyl)
piece(Vector3.new(2,.16,.16),CFrame.new(0,.44,-1.45)*along,black,nil,cyl)
piece(Vector3.new(.28,.26,.75),CFrame.new(0,.44,-1.25),wood,Enum.Material.Wood)
piece(Vector3.new(.3,.42,1.05),CFrame.new(0,.6,-.12),black)
piece(Vector3.new(.26,.52,1.5),CFrame.new(0,.36,.98)*CFrame.Angles(math.rad(-7),0,0),wood,Enum.Material.Wood)
piece(Vector3.new(.05,.05,.05),CFrame.new(0,.76,-3),Color3.fromRGB(230,230,220))
elseif kind=="ak"then
local wood2=Color3.fromRGB(120,64,34)
piece(Vector3.new(.3,.42,1.6),CFrame.new(0,.58,-.45),Color3.fromRGB(44,44,46))
piece(Vector3.new(.32,.36,1.2),CFrame.new(0,.56,-1.85),wood2,Enum.Material.Wood)
piece(Vector3.new(.2,.18,1.1),CFrame.new(0,.82,-1.85),Color3.fromRGB(44,44,46))
barrel=piece(Vector3.new(1,.1,.1),CFrame.new(0,.64,-3)*along,steel,nil,cyl)
piece(Vector3.new(.16,.16,.3),CFrame.new(0,.64,-3.55)*along,black,nil,cyl)
for i=0,2 do piece(Vector3.new(.2,.42,.36),CFrame.new(0,-.08-i*.34,-.7-i*.12)*CFrame.Angles(math.rad(14+i*9),0,0),Color3.fromRGB(150,70,30))end
piece(Vector3.new(.26,.6,1.35),CFrame.new(0,.42,1.02)*CFrame.Angles(math.rad(-6),0,0),wood2,Enum.Material.Wood)
piece(Vector3.new(.06,.16,.06),CFrame.new(0,.86,-2.6),black)
piece(Vector3.new(.14,.12,.2),CFrame.new(0,.84,-.95),black)
else
piece(Vector3.new(.28,.46,1.5),CFrame.new(0,.58,-.4),black)
piece(Vector3.new(.32,.34,1.4),CFrame.new(0,.6,-1.85),Color3.fromRGB(70,64,52),Enum.Material.Plastic)
barrel=piece(Vector3.new(.95,.1,.1),CFrame.new(0,.62,-3)*along,steel,nil,cyl)
piece(Vector3.new(.2,1,.38),CFrame.new(0,-.05,-.75)*CFrame.Angles(math.rad(16),0,0),black)
piece(Vector3.new(.24,.55,1.3),CFrame.new(0,.48,1.02),Color3.fromRGB(70,64,52),Enum.Material.Plastic)
piece(Vector3.new(1.05,.22,.22),CFrame.new(0,1.02,-.5)*along,black,nil,cyl)
piece(Vector3.new(.04,.18,.18),CFrame.new(0,1.02,-1.03)*along,Color3.fromRGB(90,160,255),Enum.Material.Glass,cyl)
piece(Vector3.new(.12,.18,.12),CFrame.new(0,.86,-.5),black)
end
local muzzle=Instance.new("Attachment")muzzle.Name="Muzzle"muzzle.Position=Vector3.new(barrel.Size.X/2+.02,0,0)muzzle.Parent=barrel
local flash=Instance.new("PointLight")flash.Name="Flash"flash.Color=Color3.fromRGB(255,190,110)flash.Range=16 flash.Brightness=0 flash.Parent=barrel
return tag(tool,kind)
end
local function gun(kind,p)
local t=baseGun(kind,p)
if not p then return t end
return Atelier.bind(fitMods(t,kind,p),p,kind)
end
local function giveWeapon(p,kind)
local backpack=p:FindFirstChild("Backpack")
local c=p.Character
if not backpack then return end
for _,t in ipairs(backpack:GetChildren())do if t:GetAttribute("Kind")==kind then return end end
if c then for _,t in ipairs(c:GetChildren())do if t:IsA("Tool")and t:GetAttribute("Kind")==kind then return end end end
gun(kind,p).Parent=backpack
end
local function arm(p,character)
if p.Character~=character then return end
p:SetAttribute("InStore",false)
p:SetAttribute("InApartment",false)p:SetAttribute("InParking",false)p:SetAttribute("Studio",false)p:SetAttribute("NoCar",true)
p:SetAttribute("Armor",0)
local backpack=p:WaitForChild("Backpack",10)
while p.Parent and p.Character==character and not profile[p]do task.wait(.1)end
if not p.Parent or p.Character~=character then return end
Atelier.style(profile[p],character)
if backpack then
for _,kind in ipairs(ORDER)do
local pr=profile[p]
if kind=="pistol"or(pr and pr.owned[kind])then giveWeapon(p,kind)end
end
end
local h=character:WaitForChild("Humanoid",10)
if h then
h.BreakJointsOnDeath=false
h.Died:Connect(function()if p:GetAttribute("OnFoot")then bust(p,"wasted")end end)
end
if Atelier.estate then task.spawn(function()task.wait(.25)if p.Character==character then Atelier.estate.arrive(p)end end)end
end
local function hooked(p)
p:SetAttribute("Wanted",p:GetAttribute("Wanted")or 0)
p:SetAttribute("OnFoot",false)
p:SetAttribute("NoCar",true) 
p:SetAttribute("CarHealth",100)
p.CharacterAdded:Connect(function(c)p:SetAttribute("OnFoot",false)arm(p,c)end)
if p.Character then task.spawn(arm,p,p.Character)end
p:GetAttributeChangedSignal("Wanted"):Connect(function()seenAt[p]=os.clock()end)
end
Players.PlayerAdded:Connect(hooked)
for _,p in ipairs(Players:GetPlayers())do task.spawn(hooked,p)end
Players.PlayerRemoving:Connect(function(p)carAt[p]=nil carBearing[p]=nil carStamp[p]=nil seenAt[p]=nil shotAt[p]=nil bustAt[p]=nil collisionAt[p]=nil earnWindow[p]=nil end)
local Wanted={}
function Wanted.add(p,n,reason)if typeof(p)=="Instance"and p:IsA("Player")then setStars(p,stars(p)+(tonumber(n)or 1))return stars(p)end end
function Wanted.get(p)return stars(p)end
function Wanted.clear(p)setStars(p,0)return 0 end
function Wanted.seen(p)if stars(p)>0 then seenAt[p]=os.clock()if p:GetAttribute("Lost")then p:SetAttribute("Lost",nil)end end return stars(p)end
function Wanted.bust(p,kind)bust(p,kind or "busted")return true end
_G.NYDWanted=Wanted
local wantedHook=Instance.new("BindableFunction")
wantedHook.Name="NYD_Wanted"
BIND[wantedHook.Name]=function(op,p,a,b)local f=Wanted[op]if f then return f(p,a,b)end end
wantedHook.Parent=SS
task.spawn(function()
while true do
task.wait(1)
for _,p in ipairs(Players:GetPlayers())do
local n=stars(p)
local idle=os.clock()-(seenAt[p]or 0)
local lost=n>0 and idle>3 and workspace:GetServerTimeNow()+10+n*4-idle or nil
if(lost==nil)~=(p:GetAttribute("Lost")==nil)then p:SetAttribute("Lost",lost)end
if n>0 and idle>10+n*4 then setStars(p,n-1)p:SetAttribute("Lost",nil)end
end
end
end)
Atelier.safe=setmetatable({},{__mode="k"})
task.spawn(function()
while true do
task.wait(.5)
for _,p in ipairs(Players:GetPlayers())do
local root,h=rootOf(p)
if root and h and p:GetAttribute("OnFoot")and not root.Anchored and h.Health>0 then
local pos=root.Position
if pos.Y<(p:GetAttribute("InParking")and -75 or -12)then
if p:GetAttribute("InParking")then p:SetAttribute("InParking",false)p:SetAttribute("InApartment",false)end
root.AssemblyLinearVelocity=Vector3.zero
root.CFrame=(Atelier.safe[p]or CFrame.new(R.origin-640+24,4,1300))+Vector3.new(0,1,0)
elseif pos.Y>1 and pos.Y<40 and h.FloorMaterial~=Enum.Material.Air then Atelier.safe[p]=CFrame.new(pos)*root.CFrame.Rotation end
end
end
end
end)
do
local ok,err=pcall(function()
local K=require(store:WaitForChild("Career")).server({R=R,Life=require(store:WaitForChild("Life")),Motors=require(store:WaitForChild("Motors")),Economy=Economy,PRICES=PRICES,
profile=profile,carAt=carAt,damageAt=damageAt,rootOf=rootOf,store=store,players=function()return Players:GetPlayers()end,
driving=function(p)return Atelier.hustle and Atelier.hustle.model(p)or profile[p]and type(profile[p].life)=="table"and profile[p].life.car or "kanzo"end,
touch=function(p)local pr=profile[p]if pr then pr.rev=(pr.rev or 0)+1 dirty[p]=true end end})
Atelier.career=K
Players.PlayerAdded:Connect(K.join)for _,p in ipairs(Players:GetPlayers())do K.join(p)end
Players.PlayerRemoving:Connect(K.leave)
end)
if not ok then warn("[NYD] career: "..tostring(err))end
end
task.spawn(function()
local ok,err=pcall(function()
Atelier.hustle=require(store:WaitForChild("Hustle")).start({R=R,Life=require(store:WaitForChild("Life")),Motors=require(store:WaitForChild("Motors")),
Economy=Economy,stars=stars,setStars=setStars,profile=profile,carAt=carAt,damageAt=damageAt,rootOf=rootOf,store=store,publish=publish,career=Atelier.career,
touch=function(p)local pr=profile[p]if pr then pr.rev=(pr.rev or 0)+1 dirty[p]=true end end})
end)
if not ok then warn("[NYD] city life: "..tostring(err))end
end)
local Cops={}
function Atelier.exitPoint(car,yaw,clear)
local frame=CFrame.new(car)*CFrame.Angles(0,-yaw,0)
for _,offset in ipairs({Vector3.new(-6.8,0,0),Vector3.new(6.8,0,0),Vector3.new(0,0,11.8)})do
local pos=frame*offset
local floor=clear(pos)
if floor then return CFrame.new(pos.X,floor+3.45,pos.Z)*frame.Rotation end
end
end
SRV(footRemote):Connect(function(p,op,arg,car0)
local root,h=rootOf(p)
if op=="exit"then
if not profile[p]then FIRE(footRemote,p,"note","ЗАГРУЖАЕМ ПРОФИЛЬ")return end
if p:GetAttribute("InStore")or p:GetAttribute("InApartment")then return end
local car=carAt[p]
if p:GetAttribute("NoCar")or p:GetAttribute("Studio")then return end
if p:GetAttribute("OnFoot")or not car or not root or not h or h.Health<=0 or(p:GetAttribute("ShopVisit")or 0)~=0 then return end
local ray=RaycastParams.new()ray.FilterDescendantsInstances={p.Character}ray.RespectCanCollide=true
local near=OverlapParams.new()near.FilterDescendantsInstances={p.Character}near.RespectCanCollide=true near.MaxParts=1
local spot=Atelier.exitPoint(car,carBearing[p]or 0,function(pos)
local ground=workspace:Raycast(pos+Vector3.new(0,3,0),Vector3.new(0,-8,0),ray)
if not ground or ground.Normal.Y<.7 or math.abs(ground.Position.Y-car.Y)>2 then return end
local cf=CFrame.new(ground.Position+Vector3.new(0,3.15,0))
if#workspace:GetPartBoundsInBox(cf,Vector3.new(3,5.6,3),near)==0 then return ground.Position.Y end
end)
if not spot then
FIRE(footRemote,p,"note","НЕТ МЕСТА ДЛЯ ВЫХОДА  •  ПЕРЕСТАВЬТЕ МАШИНУ")
return
end
root.Anchored=true
root.CFrame=spot
h.WalkSpeed=16
Atelier.safe[p]=spot
p:SetAttribute("OnFoot",true)
task.delay(6,function()if root.Parent and root.Anchored and p:GetAttribute("OnFoot")then root.Anchored=false end end)
elseif op=="landed"then
if p:GetAttribute("OnFoot")and root and root.Anchored then root.Anchored=false root.AssemblyLinearVelocity=Vector3.zero end
elseif op=="enter"then
if p:GetAttribute("InStore")or p:GetAttribute("InApartment")then return end
local car=carAt[p]
if not p:GetAttribute("OnFoot")or not root or not car or p:GetAttribute("NoCar")then return end
if(root.Position-car).Magnitude>22 then return end
toCar(p)
elseif op=="seen"then Wanted.seen(p)
elseif op=="repair"and not p:GetAttribute("OnFoot")then p:SetAttribute("CarHealth",100)
elseif op=="hijack"and typeof(arg)=="Vector3"then
if p:GetAttribute("InStore")or p:GetAttribute("InApartment")or not p:GetAttribute("OnFoot")or not root or(root.Position-arg).Magnitude>20 then return end
carAt[p]=arg carStamp[p]=os.clock()p:SetAttribute("CarPos",arg)p:SetAttribute("NoCar",false)
toCar(p)
if Atelier.hustle then if type(car0)=="number"then Atelier.hustle.stolen(p,car0)else Atelier.hustle.drop(p)end end
elseif op=="hitbycar"and type(arg)=="number"and arg==arg then
if not p:GetAttribute("OnFoot")or not h or os.clock()-(collisionAt[p]or 0)<1 then return end
collisionAt[p]=os.clock()
R.damagePlayer(p,h,math.floor(math.clamp(arg*.5,8,70)+.5))
elseif op=="earn"and type(arg)=="number"and arg==arg then
local w=earnWindow[p]
local t=os.clock()
local odo=Atelier.career and Atelier.career.odo(p)or 1e9
if not w or t-w.t0>60 then w={t0=t,sum=0,odo=w and w.odo2 or 0}earnWindow[p]=w end
local dollars=math.floor(math.clamp(arg,0,4000)/10)
dollars=math.min(dollars,900-w.sum,math.floor((odo-w.odo)/5)-w.sum)w.odo2=odo
if dollars>0 then w.sum+=dollars Economy.add(p,dollars,"driving")end
elseif op=="deploy"and typeof(arg)=="Vector3"then Cops.deploy(p,arg)
elseif op=="runover"and typeof(arg)=="Instance"then Cops.runover(p,arg)
end
end)
function Atelier.launch(p,c,w,origin,dir,params)
local pos=origin local v=dir*w.arc
if w.arc==68 then v+=Vector3.new(0,20,0)end
local time=0 local dist=0
local orb=Instance.new("Part")orb.Name="NYDArc"orb.Shape=Enum.PartType.Ball
orb.Size=Vector3.new(.36,.36,.36)orb.Color=Color3.fromRGB(254,182,89)orb.Material=Enum.Material.Neon
orb.CanCollide=false orb.CanTouch=false orb.CanQuery=false orb.Anchored=true orb.Position=pos orb.Parent=workspace
game:GetService("Debris"):AddItem(orb,5)
do
local holder=Instance.new("Part")holder.Anchored=true holder.CanCollide=false holder.CanQuery=false holder.CanTouch=false
holder.Transparency=1 holder.Size=Vector3.new(.2,.2,.2)holder.Position=origin holder.Parent=workspace
local s=Instance.new("Sound")
s.SoundId="rbxassetid://"..(w.arc==218 and "2853035419"or w.arc==68 and "132176641904643"or w.arc==115 and "86519281078679"or "124807383431117")
s.Volume=w.arc==68 and .8 or 1.6 s.RollOffMinDistance=16 s.RollOffMaxDistance=900 s.Parent=holder s:Play()
game:GetService("Debris"):AddItem(holder,4)
end
if stars(p)==0 then Wanted.add(p,1,"shots")end
BRIDGE("NYD_Shot").Event:Fire(p,origin,nil,origin+dir*6)
task.spawn(function()
while time<3 and dist<w.range do
local dt=math.min(.1,task.wait(.033))
local d=(v-Vector3.new(0,.5*w.drop*dt,0))*dt
if d.Magnitude>w.range-dist then d=d.Unit*(w.range-dist)end
time+=dt v-=Vector3.new(0,w.drop*dt,0)dist+=d.Magnitude
local hit=workspace:Raycast(pos,d,params)
pos=hit and hit.Position or pos+d orb.Position=pos
if hit then pos+=hit.Normal*.16 break end
if dist>=w.range-.001 then break end
end
orb:Destroy()
if not p.Parent or p.Character~=c then return end
local seen={}
for _,b in ipairs(workspace:GetPartBoundsInRadius(pos,w.radius))do
local m=b:FindFirstAncestorOfClass("Model")
local h=m and m:FindFirstChildOfClass("Humanoid")
local r=h and m:FindFirstChild("HumanoidRootPart")
if r and h.Health>0 and not seen[m]and not Players:GetPlayerFromCharacter(m)then
seen[m]=true
local diff=r.Position-pos
local block=workspace:Raycast(pos,diff,params)
if(not block or block.Instance:IsDescendantOf(m))and diff.Magnitude<w.radius then
m:SetAttribute("LastHit",diff/math.max(diff.Magnitude,.1))
h:TakeDamage(w.damage*(1-(diff.Magnitude/w.radius)^2))FIRE(armsRemote,p,"mark",h.Health<=0 and 3 or 1)
if h.Health<=0 and m:GetAttribute("Police")then Wanted.add(p,1,"cop")end
end
end
end
FIREALL(armsRemote,"blast",p.UserId,pos,w.radius)
end)
end
Atelier.bloom,Atelier.asked=setmetatable({},{__mode="k"}),setmetatable({},{__mode="k"})
Atelier.shoot=require(store:WaitForChild("Arms"))
task.spawn(function() 
while true do task.wait(1.5)for _,p in ipairs(Players:GetPlayers())do local pr=profile[p]if pr and not pr.armsSent then pr.armsSent=true local n=type(pr.life)=="table"and pr.life.arms if type(n)=="number"then p:SetAttribute("ArmsPrefs",n)end end end end
end)
SRV(armsRemote):Connect(function(p,op,origin,direction,ads,requestTool,target,offset)
if op=="prefs"or op=="stance"then
local a=Atelier.asked[p]or{}Atelier.asked[p]=a
if os.clock()-(a[op]or -9)<(op=="prefs"and .9 or .12)then if op=="prefs"or origin==true then return end end
a[op]=os.clock()
if op=="stance"then p:SetAttribute("Crouch",origin==true and p:GetAttribute("OnFoot")==true and true or nil)
elseif type(origin)=="number"and origin%1==0 and origin>=1100 and origin<=5511 then
local pr=profile[p]if not pr then return end
pr.life=type(pr.life)=="table"and pr.life or{}pr.life.arms=origin pr.rev=(pr.rev or 0)+1 dirty[p]=true p:SetAttribute("ArmsPrefs",origin)
end
return
end
if op~="fire"and op~="reload"then return end
local c=p.Character
local root,h=rootOf(p)
local tool=c and c:FindFirstChildWhichIsA("Tool")
local k=tool and tool:GetAttribute("Kind")
if not(root and h and WEAPONS[k]and profile[p]and h.Health>0 and p:GetAttribute("OnFoot"))then return end
if tool~=requestTool or not(k=="pistol"or profile[p].owned[k])then return end
if op=="reload"then
if p:GetAttribute("InStore")then return end
local pr=profile[p]
if(pr.lastRequest or -9)+.2<os.clock()then pr.lastRequest=os.clock()Atelier.reload(p,tool)end
return
end
if p:GetAttribute("InStore")or p:GetAttribute("InApartment")or typeof(origin)~="Vector3"or typeof(direction)~="Vector3"then return end
if not((origin-root.Position).Magnitude<=10 and direction.Magnitude>=.5 and direction.Magnitude<2)then return end
local now=workspace:GetServerTimeNow()
if now<(shotAt[p]or 0)-math.min(.11,WEAPONS[k].rate*.8)then return end
local spec=Atelier.tune(profile[p],k)
if not Atelier.use(p,tool,k,spec,now)then return end
local gap=now-(shotAt[p]or 0)shotAt[p]=math.max(now,shotAt[p]or 0)+spec.rate
if spec.melee then
local look=Vector3.new(direction.X,0,direction.Z)
look=look.Magnitude>.01 and look.Unit or root.CFrame.LookVector
local checked,ray={},RaycastParams.new()ray.FilterDescendantsInstances={c}
for _,piece in ipairs(workspace:GetPartBoundsInRadius(root.Position,spec.range+2))do
local model=piece:FindFirstAncestorOfClass("Model")
local m=model and model:FindFirstChildOfClass("Humanoid")
if not m or checked[m]then continue end
checked[m]=true
if m:IsA("Humanoid")and m.Health>0 and m.Parent~=c and not Players:GetPlayerFromCharacter(m.Parent)then
local r=m.Parent:FindFirstChild("HumanoidRootPart")
if r then
local d=r.Position-root.Position
local wall=workspace:Raycast(root.Position,d,ray) 
if d.Magnitude<spec.range and d.Magnitude>.1 and look:Dot(Vector3.new(d.X,0,d.Z).Unit)>.45 and(not wall or wall.Instance:IsDescendantOf(m.Parent))then
m.Parent:SetAttribute("LastHit",look*.8)
m:TakeDamage(spec.damage)
if spec.damage>=25 then m:ChangeState(Enum.HumanoidStateType.FallingDown)end
if m.Health<=0 and m.Parent:GetAttribute("Police")then Wanted.add(p,1,"cop")end
FIREALL(armsRemote,"melee",p.UserId,r.Position,m.Health<=0)
end
end
end
end
return
end
local params=RaycastParams.new()
params.FilterType=Enum.RaycastFilterType.Exclude
params.FilterDescendantsInstances={c}
local base=direction.Unit
local eye=root.Position+Vector3.new(0,1.45,0)
local occluded=workspace:Raycast(eye,origin-eye,params)
if occluded then origin=eye end
if spec.arc then Atelier.launch(p,c,spec,origin,base,params)return end
if typeof(target)=="Instance"and target:IsA("BasePart")and target.Name=="HumanoidRootPart"and typeof(offset)=="Vector3"and offset.Magnitude<4.5 and target:IsDescendantOf(workspace)then
local m=target.Parent local th=m and m:FindFirstChildOfClass("Humanoid")
local want=target.Position+offset-origin local along=want:Dot(base)
if th and th.Health>0 and not Players:GetPlayerFromCharacter(m)and along>0 and want.Magnitude<=spec.range
and(want-base*along).Magnitude<=1.2+math.min(target.AssemblyLinearVelocity.Magnitude,24)*.3 then base=want.Unit end
end
local bloom=Atelier.shoot.bloom(Atelier.bloom[p],math.max(0,gap+spec.rate),0)Atelier.bloom[p]=Atelier.shoot.bloom(bloom,0,1)
local vel=root.AssemblyLinearVelocity
spec.spread=Atelier.shoot.cone(spec.spread,spec.pellets,ads==true,Vector3.new(vel.X,0,vel.Z).Magnitude,p:GetAttribute("Crouch")==true,bloom,spec.hip)
local rng=Random.new()
local batch={}
for i=1,spec.pellets do
local dir=base
if spec.spread>0 then
dir=(base+Vector3.new(rng:NextNumber(-1,1),rng:NextNumber(-1,1),rng:NextNumber(-1,1))*spec.spread).Unit
end
local result=workspace:Raycast(origin,dir*spec.range,params)
local hitPos=result and result.Position or origin+dir*spec.range
local part=result and result.Instance
local struck=false
if part then
local model=part:FindFirstAncestorOfClass("Model")
local victim=model and model:FindFirstChildOfClass("Humanoid")
if victim and victim.Health>0 and not Players:GetPlayerFromCharacter(model)and spec.taser then
struck=1
victim.PlatformStand=true
local expires=os.clock()+4
model:SetAttribute("Tased",expires)
task.delay(4,function()
if victim.Parent and model:GetAttribute("Tased")==expires then
victim.PlatformStand=false model:SetAttribute("Tased",nil)
end
end)
if model:GetAttribute("Police")and stars(p)<2 then Wanted.add(p,1,"taser")end
elseif victim and victim.Health>0 and not Players:GetPlayerFromCharacter(model)then
local head=part.Name=="Head"
model:SetAttribute("LastHit",dir*(spec.pellets>1 and .7 or 1))
victim:TakeDamage(spec.damage*(head and 2.6 or 1)*Atelier.shoot.fade(k,spec.range,(hitPos-origin).Magnitude))
struck=victim.Health<=0 and(head and 4 or 3)or head and 2 or 1
if victim.Health<=0 and(model:GetAttribute("Police")or model.Parent and model.Parent.Name=="MidtownPatrol")then Wanted.add(p,1,"cop")end
end
end
batch[i]={hitPos,part~=nil,struck}
if i==1 then
if stars(p)==0 then Wanted.add(p,1,"shots")end
BRIDGE("NYD_Shot").Event:Fire(p,origin,part,hitPos)
end
end
if spec.taser then
local first=batch[1]
FIREALL(armsRemote,"taser",p.UserId,origin,first[1],first[2],first[3])
else
FIREALL(armsRemote,"volley",p.UserId,origin,batch,tool:GetAttribute("Suppressed")==true,tool:GetAttribute("Kind"))
end
end)
function Cops.deploy(p,at)
if stars(p)<1 then return end
local target=p:GetAttribute("OnFoot")and(rootOf(p))and rootOf(p).Position or carAt[p]
if not target or(at-target).Magnitude>170 then return end
p:SetAttribute("PatrolAt",at)
p:SetAttribute("PatrolTime",workspace:GetServerTimeNow())
end
function Cops.runover(p,model)
local car=carAt[p]
local patrol=workspace:FindFirstChild("MidtownPatrol")
if not car or not patrol or not model:IsDescendantOf(patrol)or p:GetAttribute("OnFoot")then return end
local h=model:FindFirstChildOfClass("Humanoid")
local root=model:FindFirstChild("HumanoidRootPart")
if h and root and h.Health>0 and(root.Position-car).Magnitude<18 then
h:TakeDamage(100)
Wanted.add(p,1,"runover")
end
end
do
local ok,err=pcall(function()
Atelier.estate=require(store:WaitForChild("Estate")).server({R=R,Motors=require(store:WaitForChild("Motors")),Economy=Economy,PRICES=PRICES,profile=profile,
store=store,foot=footRemote,stars=stars,rootOf=rootOf,toCar=toCar,carAt=carAt,players=function()return Players:GetPlayers()end,
hustle=function()return Atelier.hustle end,career=Atelier.career,
touch=function(p)local pr=profile[p]if pr then pr.rev=(pr.rev or 0)+1 dirty[p]=true end end,
place=function(p,pos,yaw)carAt[p]=pos carBearing[p]=yaw carStamp[p]=os.clock()p:SetAttribute("CarPos",pos)end,
prompt=function(part,action,object,key,hold,offset)
local pr=Instance.new("ProximityPrompt")pr.ActionText=action pr.ObjectText=object or ""pr.HoldDuration=hold or .3 pr.MaxActivationDistance=10
pr.RequiresLineOfSight=false pr.KeyboardKeyCode=key if offset then pr.UIOffset=offset end pr.Parent=part
return pr
end})
end)
if not ok then warn("[NYD] estate: "..tostring(err))end
ok,err=pcall(function()require(store:WaitForChild("Radio")).server({store=store,profile=profile,touch=function(p)local pr=profile[p]if pr then pr.rev=(pr.rev or 0)+1 dirty[p]=true end end})end)
if not ok then warn("[NYD] radio: "..tostring(err))end
end
local function daily(p)
local pr=profile[p]
if not pr then return end
local today=math.floor(os.time()/86400)
if pr.daily~=today then
pr.daily=today
Economy.add(p,2500,"daily")
task.delay(4,function()if p.Parent then FIRE(footRemote,p,"note","ЕЖЕДНЕВНЫЙ БОНУС  +$2,500")end end)
end
end
Players.PlayerAdded:Connect(function(p)task.delay(3,daily,p)end)
for _,p in ipairs(Players:GetPlayers())do task.delay(3,daily,p)end
task.spawn(function()
while true do
task.wait(300)
for _,p in ipairs(Players:GetPlayers())do
if profile[p]then
Economy.add(p,500,"paycheck")
FIRE(footRemote,p,"note","ЗАРПЛАТА ЗА 5 МИНУТ В ГОРОДЕ  +$500")
end
end
end
end)
do
local M=Enum.Material
local model=Instance.new("Model")model.Name="NYDGunStore"model.Parent=workspace
local doorCF=CFrame.new(-10287,0,1127.4)
local base=CFrame.new(-10287,40,1164) 
local function rgb(r,g,b)return Color3.fromRGB(r,g,b)end
local function part(cf,size,color,mat,o)
local p=Instance.new(o and o.class or "Part")
p.Anchored=true p.CanTouch=false p.TopSurface=Enum.SurfaceType.Smooth p.BottomSurface=Enum.SurfaceType.Smooth
p.Size=size p.CFrame=cf p.Color=color p.Material=mat or M.SmoothPlastic
if o then
if o.shape then p.Shape=o.shape end
if o.alpha then p.Transparency=o.alpha end
if o.ghost then p.CanCollide=false p.CanQuery=false end
end
p.Parent=model
return p
end
local function at(x,y,z)return base*CFrame.new(x,y,z)end
local function sign(p,face,text,color)
local g=Instance.new("SurfaceGui")g.Face=face g.LightInfluence=0 g.Brightness=1.8
local t=Instance.new("TextLabel")t.Size=UDim2.fromScale(1,1)t.BackgroundTransparency=1 t.TextScaled=true
t.Font=Enum.Font.GothamBlack t.Text=text t.TextColor3=color t.Parent=g
g.Parent=p
end
local function prompt(p,action,object)
local pr=Instance.new("ProximityPrompt")pr.ActionText=action pr.ObjectText=object pr.HoldDuration=.3
pr.MaxActivationDistance=7 pr.RequiresLineOfSight=false pr.Parent=p
return pr
end
local function note(p,text)FIRE(footRemote,p,"note",text)end
local function move(p,cf)local root=rootOf(p)if root and not root.Anchored then root.AssemblyLinearVelocity=Vector3.zero root.CFrame=cf end end
do
local front=CFrame.new(-10256,0,1126)
local function stage(x,y,z,w,h,d,c,mat,ghost)
return part(front*CFrame.new(x,y,z),Vector3.new(w,h,d),c,mat,{ghost=ghost})
end
local ink=rgb(24,28,40)local gold=rgb(244,194,111)
stage(0,5,.65,19,10,.4,ink,M.Slate)
stage(0,10.6,-1.7,20,.32,5,ink,M.Metal)
sign(stage(0,9,.2,18,2,.4,ink,M.Metal),Enum.NormalId.Front,"O R V E L L E   /   О Д Е Ж Д А",gold)
local kiosk=stage(0,3.8,0,4.6,7.6,.6,rgb(53,61,73),M.Glass)
sign(stage(0,4,-.37,4,1.3,.1,ink,M.Metal),Enum.NormalId.Front,"ПРИМЕРКА",gold)
for _,q in ipairs({-1,1})do
stage(q*5.8,1,-.38,6.1,2,2,rgb(184,173,149),M.Marble)
stage(q*5.8,7.7,-.6,6,.1,.25,gold,M.Neon,true)
for i=-1,1 do
local x=q*5.8+i*1.93
local col=Color3.fromHex(string.format("%06x",Atelier.styles[i+2+(q==1 and 1 or 0)].color))
stage(x,4.85,-.54,1.25,2.1,.69,col,M.Fabric,true)
for _,j in ipairs({-1,1})do
stage(x+j*.78,4.92,-.54,.32,1.8,.51,col,M.Fabric,true)
stage(x+j*.33,3,-.54,.58,1.9,.61,ink,M.Fabric,true)
end
stage(x,6.39,-.54,.87,1,.85,gold,M.SmoothPlastic,true)
end
end
prompt(kiosk,"Купить или переодеться","ORVELLE • Ателье").Triggered:Connect(function(p)
local r,h=rootOf(p)
if r and h and h.Health>0 and p:GetAttribute("OnFoot")and(r.Position-kiosk.Position).Magnitude<=10 then
h:UnequipTools()FIRE(armsRemote,p,"catalog")
end
end)
end
part(doorCF*CFrame.new(0,5.2,0),Vector3.new(7.6,10.4,.6),rgb(28,28,30),M.Metal)
local door=part(doorCF*CFrame.new(0,5,-.35),Vector3.new(6,10,.3),rgb(60,62,66),M.DiamondPlate)
local neon=part(doorCF*CFrame.new(0,12.3,-.7),Vector3.new(14,2,.3),rgb(20,10,10),M.Metal,{ghost=true})
sign(neon,Enum.NormalId.Front,"LIBERTY ARMS",rgb(255,70,60))
local glow=Instance.new("PointLight")glow.Color=rgb(255,60,50)glow.Range=18 glow.Brightness=1.4 glow.Parent=neon
for _,x in ipairs({-8,8})do
part(doorCF*CFrame.new(x,5,-.4),Vector3.new(5,6,.2),rgb(150,180,200),M.Glass,{alpha=.5,ghost=true})
for k=-2,2 do part(doorCF*CFrame.new(x+k,5,-.6),Vector3.new(.15,6.2,.15),rgb(30,30,32),M.Metal,{ghost=true})end
end
local ring=part(doorCF*CFrame.new(0,.08,-6)*CFrame.Angles(0,0,math.pi/2),Vector3.new(.15,6,6),rgb(255,80,70),M.Neon,{shape=Enum.PartType.Cylinder,alpha=.35,ghost=true})
local bb=Instance.new("BillboardGui")bb.Size=UDim2.fromOffset(230,52)bb.StudsOffset=Vector3.new(0,6,0)bb.MaxDistance=260 bb.AlwaysOnTop=true
local bt=Instance.new("TextLabel")bt.Size=UDim2.fromScale(1,1)bt.BackgroundColor3=rgb(26,12,12)bt.BackgroundTransparency=.2
bt.TextColor3=rgb(255,120,100)bt.Font=Enum.Font.GothamBlack bt.TextScaled=true bt.Text="🔫  ОРУЖЕЙНЫЙ МАГАЗИН"bt.Parent=bb
local corner=Instance.new("UICorner")corner.CornerRadius=UDim.new(0,12)corner.Parent=bt
bb.Parent=ring
local enter=prompt(door,"Войти","LIBERTY ARMS  •  оружие и броня")
local W,D,H=40,26,13
part(at(0,-.5,0),Vector3.new(W,1,D),rgb(120,118,112),M.Concrete)
part(at(0,H+.5,0),Vector3.new(W,1,D),rgb(60,60,62),M.Metal)
part(at(0,H/2,D/2+.5),Vector3.new(W,H,1),rgb(120,64,50),M.Brick)
part(at(0,H/2,-D/2-.5),Vector3.new(W,H,1),rgb(120,64,50),M.Brick)
part(at(-W/2-.5,H/2,0),Vector3.new(1,H,D),rgb(110,60,48),M.Brick)
part(at(W/2+.5,H/2,0),Vector3.new(1,H,D),rgb(110,60,48),M.Brick)
part(at(0,7,-D/2+.2),Vector3.new(W-6,9,.3),rgb(214,196,160),M.Wood) 
for _,x in ipairs({-12,0,12})do
local strip=part(at(x,H-.15,0),Vector3.new(1,.25,D-4),rgb(235,245,255),M.Neon,{ghost=true})
local l=Instance.new("SurfaceLight")l.Face=Enum.NormalId.Bottom l.Range=18 l.Brightness=1.6 l.Color=rgb(235,245,255)l.Parent=strip
end
part(at(0,1.8,-5),Vector3.new(W-8,3.6,3),rgb(36,36,40),M.Metal)
part(at(0,3.75,-5),Vector3.new(W-7.6,.3,3.4),rgb(170,200,220),M.Glass,{alpha=.4})
part(at(14,2.2,4),Vector3.new(6,.3,6),rgb(40,40,44),M.Metal)
task.spawn(function()
local ok,clerk=pcall(function()
local d=Instance.new("HumanoidDescription")
d.HeadColor=rgb(214,170,130)d.TorsoColor=rgb(60,70,50)d.LeftArmColor=rgb(60,70,50)d.RightArmColor=rgb(60,70,50)
d.LeftLegColor=rgb(40,40,44)d.RightLegColor=rgb(40,40,44)
return Players:CreateHumanoidModelFromDescriptionAsync(d,Enum.HumanoidRigType.R15)
end)
if ok and clerk then
clerk.Name="Продавец"
clerk:PivotTo(at(0,3.1,-9)*CFrame.Angles(0,math.pi,0))
local h=clerk:FindFirstChildOfClass("Humanoid")
h.DisplayName="Продавец"h.MaxHealth=math.huge h.Health=math.huge
clerk.HumanoidRootPart.Anchored=true
clerk.Parent=model
end
end)
local rows={{"pistol","m1911","makarov","prism","snub","taser","grenade","baton","chainsaw"},{"smg","thompson","shotgun","saiga","rifle","ak","tigr"},{"polar","belt","tube","rocket","six"}}
local function waitShelf()
local f=game:GetService("ReplicatedStorage"):WaitForChild("NYDAssets",60)
local t0=os.clock()
while f and not f:GetAttribute("Ready")and os.clock()-t0<90 do task.wait(1)end
end
task.spawn(function()
waitShelf()
for r,list in ipairs(rows)do
for i,kind in ipairs(list)do
local show=gun(kind)
local m=Instance.new("Model")m.Name="Rack_"..kind
for _,p in ipairs(show:GetChildren())do
if p:IsA("BasePart")then p.Anchored=true p.CanCollide=false p.Parent=m end
end
m.PrimaryPart=m:FindFirstChild("Handle")
m.Parent=model
local x=(i-(#list+1)/2)*(r==1 and 3.65 or r==3 and 6.3 or 4.7)
if m.PrimaryPart then m:PivotTo(at(x,r==1 and 10.85 or r==3 and 5.26 or 8.25,-D/2+.9)*CFrame.Angles(0,math.pi/2,0))end
show:Destroy()
end
end
for _,p in ipairs(Players:GetPlayers())do
for _,holder in ipairs({p:FindFirstChild("Backpack"),p.Character})do
if holder then for _,t in ipairs(holder:GetChildren())do
if t:IsA("Tool")and t:GetAttribute("Kind")and not t:GetAttribute("Real")then
local kind=t:GetAttribute("Kind")
if WEAPONS[kind]then
local replacement=gun(kind,p)
if replacement:GetAttribute("Real")and p:FindFirstChild("Backpack")then
local human=p.Character and p.Character:FindFirstChildOfClass("Humanoid")
local held=holder==p.Character
t:Destroy()replacement.Parent=p.Backpack
if held and human and human.Health>0 then human:EquipTool(replacement)end
else replacement:Destroy()end
end
end
end end
end
end
end)
local terminal=part(at(0,4.6,-4.2),Vector3.new(2.4,1.4,.25),rgb(20,22,26),M.Metal)
local screen=Instance.new("SurfaceGui")screen.Face=Enum.NormalId.Front screen.LightInfluence=0 screen.Brightness=1.6
local st=Instance.new("TextLabel")st.Size=UDim2.fromScale(1,1)st.BackgroundColor3=rgb(30,60,40)st.TextScaled=true st.Font=Enum.Font.GothamBold
st.TextColor3=rgb(160,255,180)st.Text="КАТАЛОГ\nОРУЖИЯ"st.Parent=screen screen.Parent=terminal
local cat=prompt(terminal,"Открыть каталог","LIBERTY ARMS")
cat.MaxActivationDistance=8
TRIG(cat):Connect(function(p)if p:GetAttribute("InStore")then FIRE(armsRemote,p,"catalog")end end)
local inner=part(at(0,5,D/2-.15),Vector3.new(6,10,.3),rgb(60,62,66),M.DiamondPlate)
local leave=prompt(inner,"Выйти на улицу","LIBERTY ARMS")
TRIG(enter):Connect(function(p)
if not p:GetAttribute("OnFoot")then return end
local root=rootOf(p)
if not root or(root.Position-door.Position).Magnitude>14 then return end
if stars(p)>0 then note(p,"С РОЗЫСКОМ НЕ ОБСЛУЖИВАЕМ  •  ОТОРВИТЕСЬ ОТ ПОЛИЦИИ")return end
local human=p.Character and p.Character:FindFirstChildOfClass("Humanoid")
if human then human:UnequipTools()end
p:SetAttribute("InStore",true)
move(p,at(0,3.5,D/2-4)*CFrame.Angles(0,0,0))
end)
TRIG(leave):Connect(function(p)
if not p:GetAttribute("InStore")then return end
p:SetAttribute("InStore",false)
move(p,doorCF*CFrame.new(0,3.5,-5))
end)
end
do
local ok,NY=pcall(function()return require(game:GetService("ReplicatedStorage"):WaitForChild("Apex"):WaitForChild("Midtown"))end)
local okR,Reg=pcall(function()return require(game:GetService("ReplicatedStorage"):WaitForChild("Apex"):WaitForChild("Region"))end)
if ok and okR and NY and NY.patrolLots then
local roofs=Instance.new("Folder")roofs.Name="NYDRoofs"roofs.Parent=workspace
local list=NY.roofs(Reg)
local function make(L)
L.h+=1.17
local door=Instance.new("Part")
door.Anchored=true door.Size=Vector3.new(4.6,8,.3)door.Color=Color3.fromRGB(60,64,70)door.Material=Enum.Material.DiamondPlate
door.CFrame=L.t*CFrame.new(L.w/2-7,4,-6.2)door.Parent=roofs
local recess=Instance.new("Part")
recess.Size=Vector3.new(5.3,8.35,6.1)recess.Material=Enum.Material.Concrete
recess.Color=Color3.fromRGB(90,95,101)recess.Anchored=true
recess.CFrame=door.CFrame*CFrame.new(0,.14,3.2)recess.Parent=roofs
local sign=Instance.new("SurfaceGui")sign.Face=Enum.NormalId.Front sign.LightInfluence=0
local t=Instance.new("TextLabel")t.Size=UDim2.new(1,0,.22,0)t.BackgroundColor3=Color3.fromRGB(30,120,70)t.TextScaled=true
t.Font=Enum.Font.GothamBold t.TextColor3=Color3.new(1,1,1)t.Text="НА КРЫШУ"t.Parent=sign sign.Parent=door
local up=Instance.new("ProximityPrompt")up.ActionText="Подняться на крышу"up.ObjectText="Служебная лестница"
up.HoldDuration=.4 up.MaxActivationDistance=8 up.RequiresLineOfSight=false up.Parent=door
local slab=Instance.new("Part")
slab.Name="RoofDeck"slab.Size=Vector3.new(L.w,.35,L.d)
slab.Material=Enum.Material.Concrete slab.Color=Color3.fromRGB(105,107,115)
slab.Anchored=true slab.CFrame=L.t*CFrame.new(0,L.h-.14,L.d/2)slab.Parent=roofs
local hut=Instance.new("Part")
hut.Anchored=true hut.Size=Vector3.new(7,8,6)hut.Color=Color3.fromRGB(150,146,138)hut.Material=Enum.Material.Concrete
hut.CFrame=L.t*CFrame.new(L.w/2-9,L.h+4,8)hut.Parent=roofs
local exit=Instance.new("Part")
exit.Anchored=true exit.Size=Vector3.new(3.4,6.4,.2)exit.Color=Color3.fromRGB(60,64,70)exit.Material=Enum.Material.DiamondPlate
exit.CFrame=hut.CFrame*CFrame.new(0,-.8,-3.1)exit.Parent=roofs
local down=Instance.new("ProximityPrompt")down.ActionText="Спуститься"down.ObjectText="Служебная лестница"
down.HoldDuration=.3 down.MaxActivationDistance=8 down.RequiresLineOfSight=false down.Parent=exit
for _,e in ipairs({{0,L.d,L.w,.6},{0,0,L.w,.6},{-L.w/2,L.d/2,.6,L.d},{L.w/2,L.d/2,.6,L.d}})do
local wall=Instance.new("Part")wall.Anchored=true wall.Size=Vector3.new(e[3],2.2,e[4])
wall.Color=Color3.fromRGB(120,116,110)wall.Material=Enum.Material.Concrete
wall.CFrame=L.t*CFrame.new(0,L.h+1.1,e[2])wall.Parent=roofs
end
TRIG(up):Connect(function(p)
local root=rootOf(p)
if not p:GetAttribute("OnFoot")or not root or(root.Position-door.Position).Magnitude>12 then return end
root.AssemblyLinearVelocity=Vector3.zero
root.CFrame=hut.CFrame*CFrame.new(0,0,-6.5)*CFrame.Angles(0,math.pi,0)
end)
TRIG(down):Connect(function(p)
local root=rootOf(p)
if not root or(root.Position-exit.Position).Magnitude>12 then return end
root.AssemblyLinearVelocity=Vector3.zero
root.CFrame=door.CFrame*CFrame.new(0,0,-3.6)*CFrame.Angles(0,math.pi,0)
end)
end
for k=1,math.min(28,#list)do pcall(make,list[k])end
end
end
_G.NYDWeapons=WEAPONS
do
local A=Atelier
local aid={{id="vest",title="Лёгкая защита • 50",price=280,armor=50},{id="armor",title="Бронежилет • 100",price=500,armor=100},{id="medkit",title="Аптечка",price=150}}
local function location(p)
local r,h=rootOf(p)
if not r or not h or h.Health<=0 or not p:GetAttribute("OnFoot")then return end
if p:GetAttribute("InStore")and(r.Position-Vector3.new(-10287,44,1159.8)).Magnitude<=13 then return "arms",h end
if(r.Position-Vector3.new(-10256,4,1126)).Magnitude<=11 then return "look",h end
end
local function pack(pr,k,w,full)
local r=A.rounds(pr,k,w)
local n=math.min(math.max(0,w.limit-r.stock),full and w.limit or w.pack)
return n,n*w.cost
end
local function owns(pr,k)return k=="pistol"or pr.owned[k]==true end
function _G.NYDCatalog(p)
local pr=profile[p]local mode=location(p)
if not mode or not pr then return end
local out={mode=mode,cash=pr.cash,items={},temporary=pr.readOnly,armor=p:GetAttribute("Armor")or 0}
if mode=="look"then
for _,s in ipairs(A.styles)do
local item=table.clone(s)
item.owned=pr.owned[s.id]==true item.active=pr.gear[s.slot]==s.id
table.insert(out.items,item)
end
return out
end
for _,a in ipairs(aid)do
table.insert(out.items,{id=a.id,title=a.title,price=a.price,group="Снаряжение",supply=true,armor=a.armor})
end
for _,k in ipairs(ORDER)do
local w=A.tune(pr,k)
local e={id=k,title=w.title,price=w.price or 0,owned=owns(pr,k),mods={},damage=w.damage,mag=w.mag,rate=w.rate,reload=w.reload,
range=w.range,kick=w.kick,spread=w.spread,pellets=w.pellets,shells=w.shells,group=w.arc and "Спецсерия"or w.melee and "Ближний бой"or w.auto and "Автоматическое"or "Оружие"}
table.insert(out.items,e)
if w.melee or not e.owned then continue end
local r=A.rounds(pr,k,w)
e.clip=r.clip e.stock=r.stock e.limit=w.limit
for _,full in ipairs({false,true})do
local n,price=pack(pr,k,w,full)
if n>0 and(not full or n>w.pack)then
table.insert(e.mods,{id=(full and "fill_"or "pack_")..k,title=(full and "До полного запаса"or "Упаковка").."  +"..n,price=price,desc="Запас "..r.stock.." / "..w.limit})
end
end
for _,m in ipairs(A.mods)do
local id="mod_"..k.."_"..m.m
if A.map[id]then
local title,desc=m.title,m.desc
if m.slot=="feed"then
title=(k=="saiga"and "Барабан"or "Магазин").." • "..(m.m=="heavy"and 20 or A.ext[k])
local preview={gear=table.clone(pr.gear),owned=table.clone(pr.owned)}
preview.owned[id]=true preview.gear[k..m.slot]=id
desc=string.format("Перезарядка %.2f с",A.tune(preview,k).reload)
end
table.insert(e.mods,{id=id,title=title,price=m.price,desc=desc,owned=pr.owned[id]==true,active=A.active(pr,k,m.m)})
end
end
end
return out
end
local function buy(p,pr,id)
if pr.owned[id]then return true end
if not Economy.spend(p,PRICES[id],id)then return false end
pr.owned[id]=true publish(p)return true
end
local function toolFor(p,k)
for _,holder in ipairs({p.Character,p:FindFirstChild("Backpack")})do
for _,t in ipairs(holder:GetChildren())do if t:IsA("Tool")and t:GetAttribute("Kind")==k then return t end end
end
end
function _G.NYDArmsBuy(p,id)
local mode,h=location(p)local pr=profile[p]
if not mode or not pr or#id>48 then return "away"end
if os.clock()<(pr.debounce or 0)then return "wait"end
pr.debounce=os.clock()+.18
if mode=="look"then
for _,s in ipairs(A.styles)do
if s.id==id then
if not buy(p,pr,id)then return "cash"end
if pr.gear[s.slot]==id then pr.gear[s.slot]=nil else pr.gear[s.slot]=id end
A.changed(p,pr)A.style(pr,p.Character)return true
end
end
return "error"
end
for _,a in ipairs(aid)do
if id==a.id then
local current=p:GetAttribute("Armor")or 0
if(a.armor and current>=a.armor)or(not a.armor and h.Health>=100)then return "full"end
if not Economy.spend(p,a.price,id)then return "cash"end
if a.armor then p:SetAttribute("Armor",a.armor)
else h.Health=100 end
return true
end
end
local op,k=id:match("^(%a+)_(%w+)$")
if(op=="pack"or op=="fill")and WEAPONS[k]and not WEAPONS[k].melee and owns(pr,k)then
local w=A.tune(pr,k)local n,cost=pack(pr,k,w,op=="fill")
if n<1 then return "full"end
if not Economy.spend(p,cost,id)then return "cash"end
local r=A.rounds(pr,k,w)r.stock+=n
local t=toolFor(p,k)if t then A.sync(t,r)end
return true
end
if A.map[id]then
local kind=id:match("^mod_(%w+)_")
if not owns(pr,kind)then return "gun"end
if not buy(p,pr,id)then return "cash"end
local slot=kind..A.map[id].slot
if pr.gear[slot]==id then pr.gear[slot]=nil else pr.gear[slot]=id end
A.changed(p,pr)
local t=toolFor(p,kind)
if t then t:Destroy()end
A.rounds(pr,kind,A.tune(pr,kind))
giveWeapon(p,kind)
return true
elseif WEAPONS[id]then
if not owns(pr,id)and not buy(p,pr,id)then return "cash"end
giveWeapon(p,id)return true
end
return "error"
end
end

HOOK({giveWeapon=giveWeapon,profile=profile,WEAPONS=WEAPONS,loadWallet=loadWallet,saveWallet=saveWallet,dirty=dirty,job=game.JobId,career=Atelier.career})
end,function(e) return debug.traceback(tostring(e),2) end) end
print("SERVER",serverOK,serverErr and tostring(serverErr):sub(1,500),string.format("%.1fs",os.clock()-T0))
phase="midtownservice"
local mOK,mErr
do local game,script,require=ServerGame,REAL:GetService("ServerScriptService").Apex.MidtownService,requirer(ServerGame)
mOK,mErr=xpcall(function()

local store=game:GetService("ReplicatedStorage"):WaitForChild("Apex")
for i=-1,1 do for j=0,3 do
local floor=Instance.new("Part")
floor.Name="PatrolGround"floor.Anchored=true floor.Transparency=1 floor.CanTouch=false
floor.Size=Vector3.new(1960,1,1522.5)
floor.Position=Vector3.new(-9400+i*1960,-.55,-808.75+j*1522.5)
floor.Parent=workspace
end end
local R=require(store.Region)
R.quay(function(kind,x,z,w,d)
local deck=kind=="Deck"
local hit=Instance.new("Part")
hit.Name=deck and "PatrolGround"or "PatrolCover"
hit.Transparency=1 hit.Anchored=true hit.CanTouch=false
hit.Size=Vector3.new(w,deck and 1 or 4,d)
hit.Position=Vector3.new(x,deck and -.49 or 1.94,z)
hit.Parent=workspace
end)
local function cover(cf,w,h,d)
local p=Instance.new("Part")
p.Name="PatrolCover"p.Size=Vector3.new(w,h,d)
p.Transparency=1 p.Anchored=true p.CanTouch=false p.CastShadow=false
p.CFrame=cf*CFrame.new(0,h/2,0)
p.Parent=workspace
end
local walls=0
for _,b in ipairs(R.walls)do
local x,z,w,d,y0,y1=R.origin+b[1],b[2],b[3],b[4],b[5],b[6]
local pieces={{y0,y1}}
for _,o in ipairs(R.hollows)do
if x-w/2<o[4]and x+w/2>o[1]and z-d/2<o[6]and z+d/2>o[3]then
local cut={}
for _,p in ipairs(pieces)do
if p[2]<=o[2]or p[1]>=o[5]then cut[#cut+1]=p
else
if o[2]-p[1]>2 then cut[#cut+1]={p[1],o[2]}end
if p[2]-o[5]>2 then cut[#cut+1]={o[5],p[2]}end
end
end
pieces=cut
end
end
for _,p in ipairs(pieces)do
cover(CFrame.new(x,p[1],z),w,p[2]-p[1],d)walls+=1
end
end
local NY=require(store.Midtown)
for i,lot in ipairs(NY.patrolLots)do
if R.byLot[i]and i~=R.bank.lot then
local x,z,angle,w,d,h=table.unpack(lot)
local f=CFrame.new(R.origin+x,0,z)*CFrame.Angles(0,angle*math.pi/2,0)
cover(f*CFrame.new(0,0,35+(d-35)/2),w,h,d-35)
for _,side in ipairs({1,-1})do cover(f*CFrame.new(side*(w+48)/4,0,17.5),(w-48)/2,20,35)end
end
end
print("[NYD] building walls",walls)
task.spawn(function()require(store:WaitForChild("Peds")).prepare()end)
task.spawn(function()require(script.Parent:WaitForChild("Cops")).start(store)end)
require(script.Parent:WaitForChild("Teller")).start(store)

end,function(e) return debug.traceback(tostring(e),2) end) end
print("MIDTOWN SERVICE",mOK,mErr and tostring(mErr):sub(1,400))
local waited=0 repeat task.wait(.5) waited+=.5 local s=REAL:GetService("ReplicatedStorage"):FindFirstChild("NYDAssets") until (s and s:GetAttribute("Ready")) or waited>60
print("assets after",waited)
local realRoot=REAL:GetService("ReplicatedStorage"):WaitForChild("Apex")
local function pick(_,n)local r=realRoot:FindFirstChild(n)if not r or r:IsA("RemoteEvent")or r:IsA("RemoteFunction")or r:IsA("UnreliableRemoteEvent")then return remote(n)end return r end
local rootMock=proxy(realRoot,{WaitForChild=pick,FindFirstChild=pick})
local RSMock=proxy(REAL:GetService("ReplicatedStorage"),{WaitForChild=function(_,n,t)if n=="Apex"then return rootMock end return REAL:GetService("ReplicatedStorage"):WaitForChild(n,t or 30)end,
FindFirstChild=function(_,n)if n=="Apex"then return rootMock end return REAL:GetService("ReplicatedStorage"):FindFirstChild(n)end})
local keys={}
local Input={InputBegan=signal(),InputEnded=signal(),InputChanged=signal(),WindowFocusReleased=signal(),WindowFocused=signal(),TouchStarted=signal(),TouchMoved=signal(),TouchEnded=signal(),TouchPinch=signal(),
TouchEnabled=true,KeyboardEnabled=true,GamepadEnabled=false,MouseEnabled=true,MouseBehavior=Enum.MouseBehavior.Default,MouseIconEnabled=true,LastInputTypeChanged=signal(),
IsKeyDown=function(_,k)return keys[k]==true end,GetMouseLocation=function()return Vector2.new(400,300)end,GetFocusedTextBox=function()return nil end,GetLastInputType=function()return Enum.UserInputType.Touch end}
local bound
local Run=proxy(REAL:GetService("RunService"),{BindToRenderStep=function(_,_,_,f)bound=f end,UnbindFromRenderStep=function()end,RenderStepped=signal(),PreRender=signal(),PreSimulation=signal(),IsClient=function()return true end,IsServer=function()return false end,IsStudio=function()return false end})
local quiet=setmetatable({},{__index=function()return function()end end})
local PlayersMock=proxy(Players,{LocalPlayer=me,GetPlayers=function()return{}end})
local ClientGame=proxy(REAL,{GetService=function(_,n)
if n=="Players"then return PlayersMock elseif n=="UserInputService"then return Input elseif n=="RunService"then return Run elseif n=="ReplicatedStorage"then return RSMock
elseif n=="GuiService"then return setmetatable({GetGuiInset=function()return Vector2.new(0,_G.NYDINSET or 0),Vector2.zero end,MenuOpened=signal()},{__index=function()return function()end end})
elseif n=="StarterGui"or n=="ContextActionService"or n=="ContentProvider"or n=="HapticService"then return quiet
elseif n=="ScriptContext"then return{Error=signal()}end
return REAL:GetService(n)end})
if not workspace.CurrentCamera then local c=Instance.new("Camera")c.Parent=workspace pcall(function()workspace.CurrentCamera=c end)end
local VIEW=Vector2.new(1,1)
local camCache,camReal
local function CAM()
local c=workspace.CurrentCamera
if c~=camReal then camReal=c camCache=setmetatable({},{__index=function(_,k)if k=="ViewportSize"then return VIEW end local v=c[k]if type(v)=="function"then return function(_,...)return v(c,...)end end return v end,
__newindex=function(_,k,v)c[k]=v end})end
return camCache
end
print(string.format("player ready %.1fs camera %s viewport %s",os.clock()-T0,tostring(workspace.CurrentCamera),workspace.CurrentCamera and tostring(workspace.CurrentCamera.ViewportSize)or "-"))
phase="client"
_G.NYDCAM=CAM
local clientOK,clientErr
do local game,script,require=ClientGame,REAL:GetService("StarterPlayer").StarterPlayerScripts.Client,requirer(ClientGame)
clientOK,clientErr=xpcall(function()

local Players=game:GetService("Players")
local player=Players.LocalPlayer
local input=game:GetService("UserInputService")
local run=game:GetService("RunService")
local lighting=game:GetService("Lighting")
local root=game:GetService("ReplicatedStorage"):WaitForChild("Apex")
local function module(name)return require(root:WaitForChild(name))end
local G=module("Geometry")
local Shell=module("Shell")
G.auto=input.TouchEnabled and 2 or 3
G.quality=G.auto
G.effects,G.shake,G.distance,G.density,G.range=true,true,2,3,3
G.automatic=true
local channel=root:WaitForChild("Drivers")
do
local sent,count={},0
game:GetService("ScriptContext").Error:Connect(function(message,trace)
local key=tostring(message):sub(1,160)
if sent[key]or count>=20 then return end
sent[key]=true count+=1
pcall(function()channel:FireServer("err",tostring(message):sub(1,300).." | "..tostring(trace or ""):sub(1,200))end)
end)
end
local function save()
local code=(G.automatic and 0 or G.quality)*100000+(G.effects and 10000 or 0)+(G.shake and 1000 or 0)+G.distance*100+G.density*10+G.range
channel:FireServer("prefs",code)
G.changed=true
end
local function readSettings()
if G.changed then return end
local n=player:GetAttribute("NYD_Video")
if type(n)~="number"then return end
local function digit(power)return math.floor(n/power)%10 end
G.effects,G.shake=digit(10000)==1,digit(1000)==1
G.distance,G.density,G.range=digit(100),digit(10),digit(1)
G.automatic=digit(100000)==0
G.quality=G.automatic and G.auto or digit(100000)
end
pcall(readSettings)
local R=module("Region")
local D=module("Dynamics")
local Motors=module("Motors")
G.motors=Motors
G.garageCount=0 for _,m in ipairs(Motors)do if not m.hidden then G.garageCount+=1 end end
local Cars=module("Coachwork")
local UI=module("Display")
R.extra=module("Life").spots(R)G.lineAt=module("Life").at
local V,C,A=Vector3.new,CFrame.new,CFrame.Angles
local pi,sin,cos,abs,min,max=math.pi,math.sin,math.cos,math.abs,math.min,math.max
local clamp=math.clamp
local palette={0xEF590E,0x1265E0,0x097565,0xF2B30C,0xD41F42,0xDBE4E6,0x343B4B,0x9E59D9,0x0E1014,0x5E1226,0x123A2A,0xC39A45} 
for _,q in ipairs(module("Career").paints)do palette[#palette+1]=q[2]end 
local camera=CAM()
while not camera do task.wait()camera=CAM() end
local function takeCamera()
camera=CAM() or camera
camera.CameraType=Enum.CameraType.Scriptable
end
takeCamera()
local ready=false
local command
local ui=UI.create(G,player,input,R,palette,function(k)if ready then command(k)end end)
ui:layout(camera.ViewportSize.X,camera.ViewportSize.Y)
ui:progress(.02)
task.spawn(function()
local mod=player:WaitForChild("PlayerScripts"):WaitForChild("PlayerModule",12)
if mod and(player:GetAttribute("ShopVisit")or 0)==0 and not player:GetAttribute("OnFoot")then pcall(function()require(mod):GetControls():Disable()end)end
end)
pcall(function()
game:GetService("StarterGui"):SetCoreGuiEnabled(Enum.CoreGuiType.PlayerList,false)
game:GetService("StarterGui"):SetCoreGuiEnabled(Enum.CoreGuiType.Backpack,false)
end)
task.wait()
local function effect(class)
local f=Instance.new(class)
f.Parent=lighting
return f
end
local air=effect("Atmosphere")
local grade=effect("ColorCorrectionEffect")
local glow=effect("BloomEffect")
local rays=effect("SunRaysEffect")
local blur=effect("DepthOfFieldEffect")
glow.Intensity=.084
glow.Threshold=1.28
glow.Size=27
rays.Spread=.86
grade.Contrast=.039
grade.Saturation=.039
blur.FarIntensity=.245
blur.NearIntensity=.047
blur.InFocusRadius=16
blur.FocusDistance=28
local clouds
pcall(function()
clouds=Instance.new("Clouds")
clouds.Color=G.color(0xF5F1EC)
clouds.Parent=workspace.Terrain
end)
local exposures={.092,.043,.19,.102,.069,.17}
local shafts={.062,.026,.008,.057,0,0}
exposures[7]=.12 shafts[7]=.018
exposures[8]=.32 shafts[8]=0
pcall(function()
local service=game:GetService("MaterialService")
local wet=service:FindFirstChild("NYDWetAsphalt")or Instance.new("MaterialVariant")
wet.Name="NYDWetAsphalt"
wet.BaseMaterial=Enum.Material.Asphalt
wet.ColorMap="rbxassetid://100415570896626"
wet.NormalMap="rbxassetid://115040780840020"
wet.RoughnessMap="rbxassetid://77744021674985"
wet.StudsPerTile=26
wet.Parent=service
G.wetVariant="NYDWetAsphalt"
end)
pcall(function()
local service=game:GetService("MaterialService")
local function variant(name,base,metal,rough,normal,tile,color)
local m=service:FindFirstChild(name)or Instance.new("MaterialVariant")
m.Name=name m.BaseMaterial=base
m.ColorMap="rbxassetid://"..(color or "101301020284410")
m.MetalnessMap="rbxassetid://"..metal
m.RoughnessMap="rbxassetid://"..rough
if normal then m.NormalMap="rbxassetid://"..normal end
m.StudsPerTile=tile or 6
m.Parent=service
end
variant("NYDCarPaint",Enum.Material.SmoothPlastic,"132543563656133","108296575424769",nil,9,"128020600085051")
variant("NYDChrome",Enum.Material.Metal,"107173142512235","108399650201479",nil,4,"128020600085051")
variant("NYDRim",Enum.Material.Metal,"138400475564825","111640676580498",nil,3)
variant("NYDRubber",Enum.Material.Plastic,"103262397903255","107423412335670","108826833970268",1.5)
variant("NYDTrim",Enum.Material.Plastic,"103262397903255","127134730127991",nil,3)
G.carVariants=true
end)
local daylight={glow=.14,threshold=1.15,size=28,contrast=.11,saturation=.16}
local function neon()
local c=G.color
lighting.GlobalShadows=true
lighting.ShadowSoftness=.2
lighting.GeographicLatitude=35
lighting.ClockTime=20.85
lighting.Brightness=.75
lighting.Ambient=c(0x2B2542)
lighting.OutdoorAmbient=c(0x3D4170)
lighting.ExposureCompensation=exposures[8]
lighting.EnvironmentDiffuseScale=.55
lighting.EnvironmentSpecularScale=1
lighting.ColorShift_Top=c(0x5B6FB8)
lighting.ColorShift_Bottom=c(0x3A1F4A)
grade.TintColor=c(0xE9E0FF)
grade.Contrast=.16
grade.Saturation=.22
grade.Brightness=.02
air.Color=c(0x6B5BA6)
air.Decay=c(0x2A2352)
air.Density=.34*(1.21-.07*(G.range or 3))
air.Glare=0
air.Haze=1.7
air.Offset=.04
rays.Intensity=0
glow.Intensity=.55
glow.Threshold=.9
glow.Size=30
if clouds then clouds.Cover=.5 clouds.Density=.55 clouds.Color=c(0x4A4470)end
end
local function sky(mode)
local c=G.color
G.mode=mode
G.lightsOn=mode==8 or mode==3 or mode==6 or mode==7
if G.night then G.night.set(mode==8)end
if mode==8 then neon()return end
glow.Intensity=daylight.glow glow.Threshold=daylight.threshold glow.Size=daylight.size
grade.Contrast=daylight.contrast grade.Saturation=daylight.saturation grade.Brightness=0
lighting.ColorShift_Bottom=c(0x000000)
if clouds then clouds.Color=c(0xF5F1EC)end
local dusk=mode==7
if dusk then mode=1 end
lighting.GlobalShadows=true
lighting.ShadowSoftness=.37
lighting.GeographicLatitude=35
lighting.ClockTime=({17.62,13.4,21.2,7.23,11,18.48})[mode]
if dusk then lighting.ClockTime=18.23 grade.TintColor=c(0xD5DFFB)end
lighting.Brightness=({2.72,3.05,1.49,2.4,1.66,1.42})[mode]
lighting.Ambient=c(({0x63687B,0x758191,0x555C73,0x727582,0x818994,0x515875})[mode])
lighting.OutdoorAmbient=c(({0x9E9DA1,0xB1BDCA,0x8791A9,0xA8A9AE,0xB2B7C0,0x828CA2})[mode])
lighting.ExposureCompensation=exposures[mode]
lighting.EnvironmentDiffuseScale=.76
lighting.EnvironmentSpecularScale=1
lighting.ColorShift_Top=c(({0xE49F71,0xFDECD5,0x36416B,0xF9D0A8,0xB7C4D0,0x817987})[mode])
grade.TintColor=c(({0xFFEEDC,0xFBFDFF,0xCBD9FF,0xFFF2E4,0xEDF3FD,0xC6D9EF})[mode])
air.Color=c(({0xF0C1AB,0xD1E6FF,0x7787C2,0xF5DDCB,0xC7D0DB,0x919CAF})[mode])
air.Decay=c(({0x676E91,0x8AA4C8,0x43518A,0x9898AA,0x91969C,0x555F71})[mode])
air.Density=({.225,.199,.26,.24,.28,.31})[mode]
if dusk then grade.TintColor=c(0xDBDDFB)air.Color=c(0xBEB0CE)lighting.Brightness=1.81 end
air.Glare=shafts[mode]*5
air.Haze=mode==6 and 1.48 or .82
air.Offset=.09
rays.Intensity=shafts[mode]
if clouds then clouds.Cover=({.28,.19,.32,.38,.9,.95})[mode]clouds.Density=mode>4 and .89 or .44 end
end
local function capture(mode,hour)
sky(mode)
local t={hour=hour,mode=mode,clock=hour}
for _,k in ipairs({"Brightness","Ambient","OutdoorAmbient","ColorShift_Top","ColorShift_Bottom","EnvironmentDiffuseScale","ShadowSoftness"})do t[k]=lighting[k]end
t.exposure=lighting.ExposureCompensation
t.gTint,t.gCon,t.gSat,t.gBri=grade.TintColor,grade.Contrast,grade.Saturation,grade.Brightness
t.aCol,t.aDec,t.aDen,t.aGla,t.aHaz,t.aOff=air.Color,air.Decay,air.Density,air.Glare,air.Haze,air.Offset
t.bInt,t.bThr,t.bSize=glow.Intensity,glow.Threshold,glow.Size
t.rays=rays.Intensity
if clouds then t.cCov,t.cDen,t.cCol=clouds.Cover,clouds.Density,clouds.Color end
return t
end
local KEYS={}
do
local function key(mode,hour,tweak)
local t=capture(mode,hour)
if tweak then tweak(t)end
KEYS[#KEYS+1]=t
end
local c=G.color
key(8,0)
key(8,4.6)
key(3,5.55,function(t)t.ColorShift_Top=c(0x6A5C8E)t.aCol=c(0x8E86C2)t.exposure=.22 end) 
key(4,6.55,function(t)t.rays=.11 t.aGla=.55 t.bInt=.24 t.bThr=1.02 t.ColorShift_Top=c(0xFFB48A)end) 
key(4,8.3,function(t)t.rays=.07 t.bInt=.18 end)
key(2,12.6)
key(2,15.4,function(t)t.rays=.035 end)
key(1,17.35,function(t)t.rays=.12 t.aGla=.62 t.bInt=.26 t.bThr=1 end) 
key(7,18.35,function(t)t.bInt=.3 t.rays=.05 end) 
key(3,19.25,function(t)t.ColorShift_Top=c(0x4C4F8F)t.bInt=.42 t.bThr=.95 end) 
key(8,20.2)
key(8,24)
local black=Color3.new()
for _,t in ipairs(KEYS)do
local h=t.hour
local sun=h>=6.3 and h<=17.6
if sun then
t.OutdoorAmbient=t.OutdoorAmbient:Lerp(c(0x4E5F86),.34)
t.Ambient=t.Ambient:Lerp(c(0x2B3348),.36)
t.Brightness*=1.2 t.exposure+=.03
t.gCon+=.055 t.gSat+=.09 t.bInt=t.bInt*1.4+.06 t.bThr=math.min(t.bThr,1.06)t.bSize=34
elseif h>17.6 and h<20 or h>5 and h<6.3 then
t.Ambient=t.Ambient:Lerp(c(0x2A2446),.3)t.gSat+=.11 t.gCon+=.06 t.bInt=t.bInt*1.3+.05
else t.gSat+=.06 t.gCon+=.03 t.bInt*=1.15 end
if h==17.35 then
t.ColorShift_Top=c(0xFF9A4E)t.gTint=c(0xFFE8D2)t.aCol=c(0xFFB98C)t.aDec=c(0x7A5C86)t.aHaz=1.25 t.rays=.19 t.aGla=.9 t.OutdoorAmbient=c(0x7D7597)
elseif h==18.35 then t.ColorShift_Top=c(0xD07A72)t.gTint=c(0xF1DCF2)t.aCol=c(0xE39C9C)t.aDec=c(0x5A4A86)t.aHaz=1.35 t.rays=.08
elseif h==6.55 then t.ColorShift_Top=c(0xFFA873)t.gTint=c(0xFFEDDD)t.aCol=c(0xFFCBA6)t.aHaz=1.3 t.rays=.17 t.aGla=.8
elseif h==12.6 or h==15.4 then t.ColorShift_Top=c(0xFFE9C6)t.gTint=c(0xFFFCF6)t.rays=math.max(t.rays,.045)end
t.gSat+=.05
if h==12.6 or h==15.4 then t.aCol=c(0xBCDCFF)t.aDec=c(0x7FA2D6)t.gSat+=.03
elseif h==8.3 then t.aCol=c(0xFFDCC4)t.cCol=c(0xFFF0E2)
elseif h==6.55 then t.cCol=c(0xFFC9A8)t.aDec=c(0x9A86B4)
elseif h==17.35 then t.cCol=c(0xFFCB9C)t.cCov=.42
elseif h==18.35 then t.cCol=c(0xF09A9E)t.cCov=.46 t.aDen*=.94
elseif h==19.25 then t.aCol=c(0x8E7BD0)t.cCol=c(0x8A78B8)
elseif h>=20 or h<5 then t.gTint=c(0xEAE2FF)t.aCol=c(0x6A58B4)t.ColorShift_Top=c(0x5F73C4)end
end
end
local adaptation=0
local day={hour=7,exposure=KEYS[1].exposure,rays=0,mode=0,lights=nil,neon=nil}
local function epoch()
local e=workspace:GetAttribute("DayEpoch")
if type(e)~="number"then
e=day.localEpoch or workspace:GetServerTimeNow()-6.4*60
day.localEpoch=e
end
return e
end
local function mixv(a,b,f)
if typeof(a)=="Color3"then return a:Lerp(b,f)end
return a+(b-a)*f
end
local function applyDay(force)
local hour=((workspace:GetServerTimeNow()-epoch())/60)%24
day.hour=hour
local a,b=KEYS[1],KEYS[2]
for i=1,#KEYS-1 do
if hour>=KEYS[i].hour and hour<KEYS[i+1].hour then a,b=KEYS[i],KEYS[i+1]break end
end
local f=(hour-a.hour)/math.max(.001,b.hour-a.hour)
f=f*f*(3-2*f)
local function v(k)return mixv(a[k],b[k],f)end
lighting.ClockTime=hour
for _,k in ipairs({"Brightness","Ambient","OutdoorAmbient","ColorShift_Top","ColorShift_Bottom","EnvironmentDiffuseScale","ShadowSoftness"})do lighting[k]=v(k)end
day.exposure=v("exposure")day.rays=v("rays")
lighting.ExposureCompensation=day.exposure+.33*adaptation
grade.TintColor=v("gTint")grade.Contrast=v("gCon")grade.Saturation=v("gSat")grade.Brightness=v("gBri")
air.Color=v("aCol")air.Decay=v("aDec")air.Density=v("aDen")air.Glare=v("aGla")air.Haze=v("aHaz")air.Offset=v("aOff")
glow.Intensity=v("bInt")glow.Threshold=v("bThr")glow.Size=v("bSize")
rays.Intensity=day.rays*(1-adaptation)
if clouds and a.cCov then clouds.Cover=v("cCov")clouds.Density=v("cDen")clouds.Color=v("cCol")end
local lamps=hour>=18.55 or hour<6.15
local neon=hour>=19.55 or hour<5.35
local mode=neon and 8 or(hour>=18.2 and 7)or(hour<6.15 and 3)or(hour<10 and 4)or(hour<16.6 and 2)or 1
if force or lamps~=day.lights then day.lights=lamps G.lightsOn=lamps end
if force or neon~=day.neon then day.neon=neon if G.night then G.night.set(neon)end end
if force or mode~=day.mode then day.mode=mode G.mode=mode end
end
G.dayClock=function()
local h=day.hour
local name=(h>=5.35 and h<10.5)and "УТРО"or(h>=10.5 and h<16.6)and "ДЕНЬ"or(h>=16.6 and h<20.2)and "ВЕЧЕР"or "НОЧЬ"
return string.format("%s  %02d:%02d",name,math.floor(h),math.floor(h%1*60))
end
applyDay(true)
task.spawn(function()
local tick=0
while true do
task.wait(.1)
local ok,err=pcall(applyDay)
if not ok then warn("day cycle: "..tostring(err))task.wait(5)end
tick=tick+1
if tick%10==0 then
pcall(function()
local text=G.dayClock()
if ui.clock then ui.clock.Text=text end
if ui.mapClock then ui.mapClock.Text=string.format("%02d:%02d",math.floor(day.hour),math.floor(day.hour%1*60))end
end)
end
end
end)
local skyId=8
local mix=module("Mix").create(game:GetService("SoundService"))
local scene=workspace:WaitForChild("ApexWorld")
local ny=G.group(scene,"Manhattan")
local venueModule=module("Venues")
local district=module("Midtown").build(G,R,ny,function(f)ui:progress(f)end)
local function show(x,z,initial,ax,az)
ny.Parent=scene
district(x,z,initial,ax,az)
end
local crowds=module("Peds").crowd(G,R,ny)
local shops=venueModule.connect(G,R,player,ny,root,ui)
local visiting=false
local vehicles=G.group(workspace,"Cars")
local effects=module("Wreck").new(G,R,vehicles)
local flow=module("Traffic").new(G,R,vehicles,root:WaitForChild("Drivers"),player.UserId)
local headlamps
local garage,index,route,timed,paint=true,1,4,false,1
local spec,rig,car
local now,score,nextDetail,accum=0,0,0,0
local trial={active=false}
local best={}
local v=D.start(R.routes[route].start)
local cameraMode,camYaw,camPitch=1,0,0
local orbit,orbitHold,drag,dragX=-.79,0,nil,0
local stick,rt,lt=0,0,0
local down={}
local zoom,elevation,dragY=25,6.1,0
local function prefs()
glow.Enabled=G.effects and G.quality>1
rays.Enabled=G.effects and G.quality>1
lighting.GlobalShadows=G.quality>1
blur.Enabled=G.effects and garage and G.quality>=3
end
local button=Enum.KeyCode
local keyboard={
[button.B]="skeleton",[button.P]="stats",[button.V]="inspect",[button.C]="view",[button.G]="garage",[button.R]="reset",[button.L]="lamps",[button.N]="audio",[button.M]="map",[button.J]="music",[button.ButtonL1]="music",
[button.ButtonY]="view",[button.ButtonB]="garage",[button.ButtonR1]="reset"
}
local inMenu={
[button.B]="skeleton",
[button.K]="test",[button.ButtonY]="test",[button.Right]="next",[button.D]="next",[button.DPadRight]="next",
[button.Left]="prev",[button.A]="prev",[button.DPadLeft]="prev",
[button.Return]="start",[button.ButtonA]="start",[button.Space]="start",
[button.M]="audio",[button.ButtonB]="park",
[button.ButtonR1]="color",[button.F]="traffic"
}
local gate=G.root(workspace,"Checkpoint")
local finishBars={}
for _,q in ipairs({-1,1})do
for j=0,3 do
local strip=G.part(gate,C(q*20.8,1.22+j*2.85,0),V(.701,2.73,.735),j%2==0 and 0xFEAC45 or 0xFCEDC8,Enum.Material.Neon)
table.insert(finishBars,strip)
end
G.part(gate,C(q*20.8,11.3,0),V(1.3,1,1.3),0xFFF7E7,Enum.Material.Neon,Enum.PartType.Ball)
G.part(gate,C(q*2.1,14,0)*A(0,0,.54*q),V(5.2,.68,.728),0xFFBB65,Enum.Material.Neon)
end
G.part(gate,C(0,.108,0),V(42,.056,1.032),0xF4B569,Enum.Material.Neon,nil,.33)
local function mark()
local p=trial.active and trial.gates[trial.next]or nil
if not p then gate.Parent=nil return end
gate.Parent=workspace
local e=R.near(p.x,p.z)
gate:PivotTo(C(p.x,p.y,p.z)*A(0,-p.yaw,0)*A(math.atan(e and e.grade or 0),0,0))
for j,bar in ipairs(finishBars)do
bar.Color=G.color(trial.next==#trial.gates and(j%2==1 and 0x1B2631 or 0xFFFFFF)or(j%2==1 and 0xFF9A2E or 0xFFE2A4))
end
end
local function refresh()
ui:select(spec,index,paint,route,timed,skyId,flow,mix,best[route])
end
local function setMode()
if rig then rig:camera(cameraMode==3 and not garage)end
camYaw=v.yaw
camPitch=math.atan(v.grade)
prefs()
end
local function place(point)
v=D.start(point)
local e,_,along=R.near(v.x,v.z)
if e then
v.edge,v.at=e,along
v.grade=e.grade*(e.dx*sin(v.yaw)-e.dz*cos(v.yaw))
end
show(v.x,v.z,true)
nextDetail=now+.25
setMode()
accum=0
end
local function spawn()
effects:clear()
if car then rig.skin:release()car:Destroy()end
spec=Motors[index]
car=G.group(nil,"Driver")
rig=Cars.build(G,spec,palette[paint],Shell,module("CoachMesh"))
rig:place(car)
rig.cones={}
if G.quality>=2 then
for _,l in ipairs(rig.lamps or{})do
local holder=l.Parent
if l:IsA("SpotLight")and l.Face==Enum.NormalId.Front and holder and holder:IsA("BasePart")then
local a0=Instance.new("Attachment")a0.Position=Vector3.new(0,0,-.25)a0.Parent=holder
local a1=Instance.new("Attachment")a1.Position=Vector3.new(0,-.6,-26)a1.Parent=holder
local beam=Instance.new("Beam")
beam.Attachment0=a0 beam.Attachment1=a1 beam.Texture="rbxassetid://131751732554179"
beam.TextureMode=Enum.TextureMode.Stretch beam.FaceCamera=true beam.LightEmission=1 beam.LightInfluence=0
beam.Segments=1 beam.Brightness=1.3 beam.Width0=.8 beam.Width1=10 beam.Color=ColorSequence.new(Color3.fromRGB(235,242,255))
beam.Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,.55),NumberSequenceKeypoint.new(.4,.8),NumberSequenceKeypoint.new(1,1)})
beam.Enabled=false beam.Parent=holder
rig.cones[#rig.cones+1]=beam
end
end
end
do
local holder=car:FindFirstChildWhichIsA("BasePart",true)
if holder then
local pr=Instance.new("ProximityPrompt")
pr.Name="EnterCar"pr.ActionText="Сесть"pr.ObjectText="Ваша машина"pr.HoldDuration=.25
pr.MaxActivationDistance=12 pr.RequiresLineOfSight=false pr.Enabled=false
pr.Triggered:Connect(function()if G.onEnterCar then G.onEnterCar()end end)
pr.Parent=holder
G.enterPrompt=pr
end
end
for _,q in ipairs({-1,1})do
local at=Instance.new("Attachment")
at.Position=V(q*spec.track,.26,spec.axle)
at.Parent=rig.body.PrimaryPart
local smoke=Instance.new("ParticleEmitter")
smoke.Name="Tyre haze"
smoke.Texture="rbxasset://textures/particles/smoke_main.dds"
smoke.Color=ColorSequence.new(G.color(0xB6C2CB))
smoke.Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,.6),NumberSequenceKeypoint.new(1,1)})
smoke.Lifetime=NumberRange.new(.45,.88)
smoke.Size=NumberSequence.new(1.05,4.35)
smoke.Rate=0
smoke.Speed=NumberRange.new(2,5)
smoke.SpreadAngle=Vector2.new(45,45)
smoke.Parent=at
table.insert(rig.smoke,smoke)
local a,b=Instance.new("Attachment"),Instance.new("Attachment")
a.Position,b.Position=V(q*spec.track-.38,.106,spec.axle),V(q*spec.track+.38,.106,spec.axle)
a.Parent,b.Parent=rig.body.PrimaryPart,rig.body.PrimaryPart
local trace=Instance.new("Trail")
trace.Attachment0,trace.Attachment1=a,b
trace.Lifetime=2.8
trace.MinLength=.63
trace.Color=ColorSequence.new(G.color(0x0C1118))
trace.Transparency=NumberSequence.new(.35,1)
trace.Enabled=false
trace.Parent=at
rig.traces=rig.traces or{}
table.insert(rig.traces,trace)
end
rig.flash=Instance.new("SpotLight")
rig.flash.Angle=88 rig.flash.Face=Enum.NormalId.Back
rig.flash.Color=G.color(0xFF2C1E)
rig.flash.Brightness=0
rig.flash.Range=8
local rear=Instance.new("Attachment")
rear.Position=V(0,2,7.92)
rear.Parent=rig.body.PrimaryPart
rig.flash.Parent=rear
rig.flames={}
local rearZ=7.9
local tips=rig.kit and rig.kit.meta and rig.kit.meta.exhaust
if tips and#tips>0 then rearZ=nil end
if rig.kit and rearZ then
rearZ=-1e9
for _,e in ipairs(rig.kit.body)do
local p=e.cf.Position
if p.Y<2.4 then rearZ=math.max(rearZ,p.Z+e.size.Z*.5)end
end
end
for i,q in ipairs({-1,1})do
local at=Instance.new("Attachment")
local tip=tips and tips[i]
at.Position=tip and V(tip[1],tip[2],tip[3]+.05)or V(q*1.05,spec.belly+.55,rearZ-.05)
if tip and tip[4]then at.CFrame=CFrame.new(V(tip[1],tip[2],tip[3]))*A(0,tip[4],0)end
at.Parent=rig.body.PrimaryPart
local fire=Instance.new("ParticleEmitter")
fire.Name="Exhaust flame"
fire.Texture="rbxasset://textures/particles/fire_main.dds"
fire.Color=ColorSequence.new({ColorSequenceKeypoint.new(0,G.color(0x9FC8FF)),ColorSequenceKeypoint.new(.25,G.color(0xFFB347)),ColorSequenceKeypoint.new(1,G.color(0xFF4A12))})
fire.LightEmission=1
fire.Size=NumberSequence.new({NumberSequenceKeypoint.new(0,.5),NumberSequenceKeypoint.new(.25,1.05),NumberSequenceKeypoint.new(1,.15)})
fire.Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0),NumberSequenceKeypoint.new(.6,.3),NumberSequenceKeypoint.new(1,1)})
fire.Lifetime=NumberRange.new(.1,.2)
fire.Speed=NumberRange.new(10,17)
fire.Brightness=3
fire.ZOffset=.5
fire.SpreadAngle=Vector2.new(9,9)
fire.EmissionDirection=Enum.NormalId.Back
fire.Rate=0
fire.Parent=at
local glow=Instance.new("PointLight")
glow.Color=G.color(0xFF8A2A)glow.Range=10 glow.Brightness=0 glow.Parent=at
table.insert(rig.flames,{fire=fire,glow=glow})
end
rig.seenPops=mix.pops
rig:pose(C(v.x,v.y,v.z)*A(0,-v.yaw,0),0,0,0,0,0)
car.Parent=vehicles
rig.skin:polish()
setMode()
refresh()
end
local http=game:GetService("HttpService")
local wallet=Instance.new("ScreenGui")
wallet.Name="NYDWallet"wallet.ResetOnSpawn=false wallet.IgnoreGuiInset=false
local cashLabel=Instance.new("TextLabel")
cashLabel.AnchorPoint=Vector2.new(0,0)cashLabel.Position=UDim2.new(0,24,0,244)cashLabel.Size=UDim2.fromOffset(156,32)
cashLabel.BackgroundColor3=Color3.fromRGB(18,24,32)cashLabel.BackgroundTransparency=.25
cashLabel.TextColor3=Color3.fromRGB(120,235,140)cashLabel.Font=Enum.Font.GothamBold cashLabel.TextSize=20 cashLabel.Text="$0"
local corner=Instance.new("UICorner")corner.CornerRadius=UDim.new(0,10)corner.Parent=cashLabel
cashLabel.Parent=wallet
wallet.Parent=player:WaitForChild("PlayerGui")
local damageUi
do
local gui=Instance.new("ScreenGui")
gui.Name="NYDDamage"gui.ResetOnSpawn=false gui.IgnoreGuiInset=false gui.Enabled=false gui.DisplayOrder=5
local holder=Instance.new("Frame")
holder.BackgroundTransparency=1 holder.Position=UDim2.new(0,24,0,314)holder.Size=UDim2.fromOffset(304,170)holder.Parent=gui
local uiScale=Instance.new("UIScale")uiScale.Parent=holder
local car=Instance.new("Frame")
car.Name="Outline"car.BackgroundTransparency=1 car.Size=UDim2.fromOffset(58,112)car.Parent=holder
local zones={}
local function zone(name,x,y,w,h,round)
local f=Instance.new("Frame")
f.Name=name f.Position=UDim2.fromOffset(x,y)f.Size=UDim2.fromOffset(w,h)
f.BackgroundColor3=Color3.fromRGB(70,78,88)f.BackgroundTransparency=.25 f.BorderSizePixel=0
local st=Instance.new("UIStroke")st.Color=Color3.fromRGB(200,210,222)st.Thickness=1 st.Transparency=.35 st.Parent=f
if round then local c=Instance.new("UICorner")c.CornerRadius=UDim.new(0,round)c.Parent=f end
f.Parent=car zones[name]=f
return f
end
zone("BF",8,0,42,8,3)zone("HD",10,10,38,22,2)zone("WS",12,33,34,6,2)zone("DL",6,40,10,34,2)zone("DR",42,40,10,34,2)
zone("ROOF",17,40,24,34,2)zone("TK",10,76,38,24,2)zone("BR",8,102,42,8,3)
zone("W1",0,14,6,14,2)zone("W3",52,14,6,14,2)zone("W2",0,80,6,14,2)zone("W4",52,80,6,14,2)
local list=Instance.new("Frame")
list.Name="List"list.BackgroundTransparency=1 list.Position=UDim2.fromOffset(66,0)list.Size=UDim2.fromOffset(238,170)list.Parent=holder
local lay=Instance.new("UIListLayout")lay.Padding=UDim.new(0,2)lay.SortOrder=Enum.SortOrder.LayoutOrder lay.Parent=list
local rows={}
for i=1,8 do
local r=Instance.new("Frame")
r.Name="Row"..i r.LayoutOrder=i r.Size=UDim2.fromOffset(236,19)r.BackgroundColor3=Color3.fromRGB(16,20,27)r.BackgroundTransparency=.18 r.BorderSizePixel=0 r.Visible=false
local bar=Instance.new("Frame")bar.Name="Bar"bar.Size=UDim2.fromOffset(3,19)bar.BorderSizePixel=0 bar.Parent=r
local a=Instance.new("TextLabel")
a.Name="Part"a.BackgroundTransparency=1 a.Position=UDim2.fromOffset(9,0)a.Size=UDim2.fromOffset(150,19)
a.Font=Enum.Font.GothamMedium a.TextSize=13 a.TextXAlignment=Enum.TextXAlignment.Left a.TextColor3=Color3.fromRGB(236,240,245)a.Parent=r
local b=Instance.new("TextLabel")
b.Name="State"b.BackgroundTransparency=1 b.Position=UDim2.fromOffset(130,0)b.Size=UDim2.fromOffset(100,19)
b.Font=Enum.Font.GothamBold b.TextSize=12 b.TextXAlignment=Enum.TextXAlignment.Right b.Parent=r
r.Parent=list rows[i]={frame=r,bar=bar,a=a,b=b}
end
gui.Parent=player:WaitForChild("PlayerGui")
local SEV={Color3.fromRGB(255,206,84),Color3.fromRGB(255,140,40),Color3.fromRGB(255,62,62)}
local OK=Color3.fromRGB(70,78,88)
local nextAt,maxRows,small,lastSig,shownAt=0,8,false,"",0
local function layout()
local cam=CAM()
local vp=cam and cam.ViewportSize or Vector2.new(1280,720)
local s=math.min(vp.X/1280,vp.Y/720)
small=vp.Y<600
if small then
holder.AnchorPoint=Vector2.new(.5,0)holder.Position=UDim2.new(.5,0,0,54)
uiScale.Scale=math.clamp(vp.Y/560,.6,1)car.Visible=false list.Position=UDim2.fromOffset(33,0)maxRows=4
else
holder.AnchorPoint=Vector2.new(0,0)holder.Position=UDim2.new(0,24,0,314)
uiScale.Scale=math.clamp(vp.Y/720,.7,1.25)car.Visible=true list.Position=UDim2.fromOffset(66,0)
maxRows=math.clamp(math.floor((524*s-314-8)/(21*uiScale.Scale)),0,8)
end
end
damageUi=function(v,skin,now)
if v==nil then gui.Enabled=false nextAt=0 return end
if now<nextAt then return end
nextAt=now+.2
layout()
local d=skin and skin.dmg
if not d or not v then gui.Enabled=false return end
local out,zoneSev={},{}
local function add(name,state,sev,z)table.insert(out,{name,state,sev,#out})if z then zoneSev[z]=math.max(zoneSev[z]or 0,sev)end end
local torn=skin.torn or{}
local front,rear=v.front or 0,v.rear or 0
local function panel(code,name,amount,openWord)
if torn[code]then add(name,"оторван",3,code)
elseif(d.hangP[code]or 0)>.05 then add(name,openWord,2,code)
elseif amount>.12 then add(name,"помят",1,code)end
end
panel("BF","Передний бампер",front,"висит")
panel("HD","Капот",front*.85,"открыт")
local g=d.glass
if(g[1]or 0)>0 then add("Лобовое стекло",g[1]>=2 and "разбито"or "треснуло",g[1]>=2 and 3 or 2,"WS")end
if(v.radiator or 0)>.3 then add("Радиатор","утечка",v.radiator>.7 and 3 or 2,"HD")end
if(v.engine or 0)>=.995 then add("Двигатель","отказ",3,"HD")elseif(v.engine or 0)>.45 then add("Двигатель","повреждён",2,"HD")end
if d.airbag then add("Подушки безопасности","сработали",2,"ROOF")end
for i,side in ipairs({"L","R"})do
local name=side=="L"and "Левая дверь"or "Правая дверь"
local dmg=v.damage and v.damage[side=="L"and 3 or 4]or 0
if torn["D"..side]then add(name,"оторвана",3,"D"..side)
elseif skin.hang and(skin.hang[side]or 0)>.05 then add(name,"не закрывается",2,"D"..side)
elseif v.jam and v.jam[i]then add(name,"заклинило",2,"D"..side)
elseif dmg>.15 then add(name,"помята",1,"D"..side)end
end
if math.max(g[2]or 0,g[3]or 0)>0 then local k=math.max(g[2]or 0,g[3]or 0)add("Боковое стекло",k>=2 and "разбито"or "треснуло",k>=2 and 3 or 2,"ROOF")end
if(g[4]or 0)>0 then add("Заднее стекло",g[4]>=2 and "разбито"or "треснуло",g[4]>=2 and 3 or 2,"TK")end
panel("TK","Багажник",rear*.85,"открыт")
panel("BR","Задний бампер",rear,"висит")
local wheel={"Переднее левое","Заднее левое","Переднее правое","Заднее правое"}
for i=1,4 do
local c=v.corners and v.corners[i]or 0
if c>=.92 then add(wheel[i].." колесо","оторвано",3,"W"..i)
elseif c>.6 then add(wheel[i].." колесо","пружина сломана",3,"W"..i)
elseif c>.35 then add(wheel[i].." колесо","подвеска",2,"W"..i)end
end
table.sort(out,function(a,b)if a[3]~=b[3]then return a[3]>b[3]end return a[4]<b[4]end)
local sig={}for _,e in ipairs(out)do sig[#sig+1]=e[1]..e[2]end sig=table.concat(sig,"|")
if sig~=lastSig then lastSig=sig shownAt=now end
gui.Enabled=#out>0 and maxRows>0 and(not small or now-shownAt<7)
for i,r in ipairs(rows)do
local e=i<=maxRows and out[i]or nil
r.frame.Visible=e~=nil
if e then r.a.Text=e[1]r.b.Text=e[2]r.b.TextColor3=SEV[e[3]]r.bar.BackgroundColor3=SEV[e[3]]end
end
for name,f in pairs(zones)do
local k=zoneSev[name]
f.BackgroundColor3=k and SEV[k]or OK
f.BackgroundTransparency=k and .1 or .45
end
end
end
local function money(n)return "$"..tostring(math.floor(n)):reverse():gsub("(%d%d%d)","%1,"):reverse():gsub("^,","")end
function G.refreshOwned()
local owned={}
pcall(function()owned=http:JSONDecode(player:GetAttribute("Owned")or "[]")end)
local set={}
for _,id in ipairs(owned)do set[id]=true end
G.garageCount=0
for _,s in ipairs(Motors)do
if s.street then s.owned=false s.hidden=true 
else s.owned=not s.hidden and((s.price or 0)==0 or set[s.id]==true)end
if not s.hidden then G.garageCount+=1 end
end
cashLabel.Text=money(player:GetAttribute("Cash")or 0)..(player:GetAttribute("WalletTemporary")and " • ВРЕМ."or "")
if garage and spec then ui:select(spec,index,paint,route,timed,skyId,flow,mix,best[route])end
end
player:GetAttributeChangedSignal("WalletTemporary"):Connect(G.refreshOwned)
player:GetAttributeChangedSignal("Cash"):Connect(G.refreshOwned)
player:GetAttributeChangedSignal("Owned"):Connect(G.refreshOwned)
task.defer(G.refreshOwned)
task.spawn(function()
local shelf=game:GetService("ReplicatedStorage"):WaitForChild("NYDAssets",60)
if not shelf then return end
if not shelf:GetAttribute("Ready")then shelf:GetAttributeChangedSignal("Ready"):Wait()end
task.wait()
if rig and spec and spec.asset and not rig.kit and((G.kit3 and(G.kit3(spec.asset.."_v3")or G.kit3(spec.asset.."_t3")))or G.kit(spec.asset.."_skin")or G.kit(spec.asset))then spawn()end
end)
local bay=G.root(nil,"NYD Atelier")
local studioFrame=C(0,1420,0)
local function studioPart(cf,size,col,material,shape,reflect)
return G.part(bay,cf,size,col,material,shape,nil,reflect)
end
local steel,neon=Enum.Material.Metal,Enum.Material.Neon
local function disc(r,h,y,c,mat,refl)
return studioPart(C(0,y,0)*A(0,0,pi/2),V(h,2*r,2*r),c,mat,Enum.PartType.Cylinder,refl)
end
disc(76,.55,-.77,0x353B44,Enum.Material.Concrete)
disc(14.8,.17,-.41,0xB4C3D0,steel,.22)
disc(14.6,.18,-.265,0xF5C78C,neon)
disc(14.51,.19,-.102,0x424B58,Enum.Material.SmoothPlastic,.23)
disc(73,.48,32,0x161B25,steel)
for j=0,47 do
local f=A(0,2*pi*j/48,0)
studioPart(f*C(0,15,-67),V(8.96,34,1),j%3==0 and 0x333C4A or 0x272F3C,steel,nil,.11)
studioPart(f*C(0,.15,-66),V(8.79,.16,.3),0xE5C295,neon)
studioPart(f*C(0,26,-66),V(8.79,.27,.25),0xA3C6E4,neon)
studioPart(f*C(0,19,-15),V(2.07,.2,1.63),0xEBECED,neon)
if j%6==0 then
local sign=studioPart(f*C(0,10,-65)*A(0,pi,0),V(25,4,.34),0x222C38,steel)
G.sign(sign,"N Y D   /   0 2",0xE6EBF0)
elseif j%3==1 then
studioPart(f*C(0,12,-65),V(.68,22,.95),0xC4D5E3,neon)
end
end
local lamps={}
for _,side in ipairs({1,-1})do
for _,endZ in ipairs({1,-1})do
local f=C(side*9,13,endZ*8)*A(0,side*.37,side*.49)
local tile=studioPart(f,V(4,.25,12),side==1 and 0xE0EEFF or 0xFFE7CB,neon)
local lamp=Instance.new("SurfaceLight")
lamp.Face=Enum.NormalId.Bottom lamp.Range=33 lamp.Angle=97 lamp.Color=tile.Color
lamp.Brightness=1.38 lamp.Parent=tile
lamps[#lamps+1]=lamp
end
end
bay:PivotTo(studioFrame)
G.studio=true
G.rims=1
local function atelier(visible)
G.studio=visible
bay.Parent=visible and workspace or nil
if rig then rig.stand=nil end
for k,l in ipairs(lamps)do l.Enabled=G.quality>=3 or k%2==1 end
end
flow.dest=1
local function startPoint()
if not timed then return R.places[flow.dest].start end
return R.routes[route].start
end
function G.stow()
G.limbo=true
trial={active=false,gates={},next=1,elapsed=0}mark()
v=D.start({x=-13800,y=0,z=14000,yaw=0})
if rig then
local cf=C(v.x,v.y,v.z)
rig.bodyCF=rig:pose(cf,0,0,0,0,0)rig.stand=v
if rig.shadow then rig.shadow:PivotTo(cf)end
for _,l in ipairs(rig.lamps or{})do l.Enabled=false end rig.lampState=nil
end
end
function G.leaveStudio()
if not garage then return end
garage=false atelier(false)flow.test=false ui:showMenu(false)drag=nil
end
local function toGarage()
G.limbo=false
if damageUi then damageUi(nil)end
if G.leaveStolen then G.leaveStolen()end
garage=true
flow.test=false
drag=nil
cameraMode=1
trial.active=false
mark()
ui:showMenu(true)
place(startPoint())
atelier(true)
orbit=-.79
orbitHold=now+1.7
spawn()
end
local function testRig()
local first=#effects.folder:GetChildren()
effects:test(D)
for i,p in ipairs(effects.folder:GetChildren())do
if i>first then
if p:IsA("Model")then p:PivotTo(C(R.testOffset)*p:GetPivot())
elseif p:IsA("BasePart")then p.CFrame=C(R.testOffset)*p.CFrame end
end
end
end
local function launch(bench)
atelier(false)
garage=false
flow.test=bench==true
flow.protect=flow.time+1.4
ui:showMenu(false)
score=0
local r=R.routes[route]
place(bench and R.bench or startPoint())
trial={bench=bench,next=1,active=timed and not bench,elapsed=0,gates=r.gates,target=r.target,started=false}
mark()
if bench then
trial.patch,trial.power=1,3
trial.patchName,trial.loadSpeed=D.patches[1][1],D.loads[3]
testRig()
end
ui:message(bench and "ГАЗ — СТЕНА   •   УДАР — СТЕНД"or timed and "ГАЗ   •   СТАРТ ТАЙМЕРА"or R.places[flow.dest].title,2.22,now)
if not bench and not timed and not G.tipped then
G.tipped=true
task.spawn(function()
for _,tip in ipairs({{5,"КНОПКА «КАРТА»   •   ВСЁ, ЧТО ЕСТЬ В ГОРОДЕ"},{24,"СТОП И «ВЫЙТИ»   •   ГОРОД ПЕШКОМ"},{26,"РАЗБИЛИ?   •   КНОПКА «РЕМОНТ»"}})do
task.wait(tip[1])
if garage or trial.active or trial.bench then return end
ui:message(tip[2],4,now)
end
end)
end
drag=nil
end
local function recover()
local fr=root:FindFirstChild("Foot")if fr then fr:FireServer("repair")end
local point
if cameraMode==4 then cameraMode=1 end
if trial.bench then
point=R.bench
elseif trial.active then
point=trial.gates[trial.next-1]or trial.start or R.routes[route].start
trial.elapsed=trial.elapsed+4
else
local e,_,t=R.near(v.x,v.z)
if not v.edge then point={x=v.x,y=v.y,z=v.z,yaw=v.yaw}
elseif e then
local yaw=math.atan2(e.dx,-e.dz)
if cos(yaw-v.yaw)<0 then yaw=D.turn(yaw+pi)end
point={x=e.a.x+t*e.dx+cos(yaw)*8,y=e.a.y+t*e.grade,z=e.a.z+t*e.dz+sin(yaw)*8,yaw=yaw}
end
end
local distance=v.distance
place(point or startPoint())
v.distance=distance
flow.protect=flow.time+1.4
spawn()
if trial.bench then testRig()end
for _,trace in ipairs(rig.traces)do trace:Clear()end
ui:message(trial.active and "РЕМОНТ   +4 С"or "МАШИНА ВОССТАНОВЛЕНА",1.56,now)
end
command=function(key)
if visiting or player:GetAttribute("OnFoot")or G.purchase then return end
if not garage and trial.bench and(key=="load"or key=="patch"or key=="power")then
if key=="patch"then trial.patch=trial.patch%#D.patches+1
elseif key=="power"then trial.power=trial.power%#D.loads+1
elseif v.cool<=0 then
v.design=spec v.mid=spec.name=="VETRA"or spec.name=="ORBIT"
D.loadTest(v,trial.patch,trial.power)
end
trial.patchName,trial.loadSpeed=D.patches[trial.patch][1],D.loads[trial.power]
return
end
if key=="skeleton"then G.wireView=not G.wireView
elseif key=="audio"then mix.muted=not mix.muted
elseif garage then
if key=="bay"then atelier(not G.studio)
elseif key=="rims"then G.rims=G.rims%3+1 spawn()
elseif key=="compare"then G.compare=G.compare and nil or spec
if G.pinned then G.compare=nil end
G.pinned=not G.pinned
elseif key=="zoom"then G.preview=G.preview==.8 and 1 or .8
elseif key=="start"then
if spec.owned==false then
G.purchase=true
local shop=root:FindFirstChild("Shop")
local ok,result=pcall(function()return shop and shop:InvokeServer("buy",spec.id)end)
G.purchase=false
if ok and result==true then
ui:message("КУПЛЕНО: "..(spec.title or spec.name).." "..spec.series,3,now)
G.refreshOwned()
else
ui:message(ok and result=="cash"and "НЕДОСТАТОЧНО ДЕНЕГ"or "ПОКУПКА НЕ УДАЛАСЬ",3,now)
end
return
end
G.homeIndex=index
if G.estateNet then G.saveLook()G.estate.veil(true,(spec.title or spec.name).." "..spec.series)G.estateNet:FireServer("out",spec.id)else launch(false)end
return
elseif key=="park"then
if G.estateNet then G.saveLook()G.estate.veil(true,"ПАРКИНГ")G.estateNet:FireServer("back")end
return
elseif key=="test"then launch(true)return
elseif key=="quality"or key=="auto"then
G.automatic=key=="auto"
G.quality=G.automatic and G.auto or G.quality%4+1
flow.quality=G.quality save()spawn()prefs()atelier(G.studio)
elseif key=="effects"or key=="shake"then G[key]=not G[key]save()prefs()
elseif key=="soft"then G.softBody=G.softBody==false and true or false spawn()prefs()
elseif key=="range"or key=="density"then G[key]=G[key]%5+1 save()
elseif key=="distance"then G[key]=G[key]%3+1 save()
elseif key=="tune"then G.tune=not G.tune
elseif key=="stats"then ui:meter()
elseif key=="credits"then ui:credits()return
elseif key=="sense"then flow.sense=(flow.sense or 2)%3+1
elseif(key=="prev"or key=="next")and G.estateNet then return 
elseif key=="prev"or key=="next"then
local step=key=="next"and 1 or -1
repeat index=(index-1+step)%#Motors+1 until not Motors[index].hidden
paint=Motors[index].color
spawn()
elseif key:sub(1,5)=="paint"or key=="color"then
local want=tonumber(key:sub(6))or(paint%12+1)
if G.career and G.career.locked(want)then ui:message("ЭТОТ ЦВЕТ ОТКРОЕТСЯ НА УРОВНЕ "..G.career.locked(want),2.4,now)return end
paint=want
spawn()
elseif key=="traffic"then flow.enabled=not flow.enabled end
elseif key=="stats"then ui:meter()
elseif key=="garage"then if trial.bench or not G.estate then toGarage()else G.estate.home()end
elseif key=="music"then if G.radio then G.radio.toggle()end
elseif key=="settings"then if G.estate then G.estate.settings()end
elseif key=="map"then if G.openMap then G.openMap()end
elseif key=="lamps"then
G.lampChoice=not headlamps()
ui:message(G.lampChoice and "ФАРЫ ВКЛЮЧЕНЫ"or "ФАРЫ ВЫКЛЮЧЕНЫ",1.1,now)
elseif key=="view"or key=="inspect"then
cameraMode=key=="inspect"and(cameraMode==4 and 1 or 4)or cameraMode%5+1
orbit,zoom,elevation=-.8,25,6.1
setMode()
ui:message(({"ПОГОНЯ","ПАНОРАМА","САЛОН","ОСМОТР   /   ВРАЩАЙТЕ","КАПОТ"})[cameraMode],1.09,now)
elseif key=="reset"then recover()end
refresh()
end
input.InputBegan:Connect(function(io,processed)
if processed or not ready or player:GetAttribute("OnFoot")then return end
local k=io.KeyCode
down[k]=true
local key=(garage and inMenu or keyboard)[k]
if key then command(key)end
if(garage or cameraMode==4)and(io.UserInputType==Enum.UserInputType.MouseButton1 or io.UserInputType==Enum.UserInputType.Touch)then
drag=io dragX=io.Position.X dragY=io.Position.Y
end
end)
input.InputChanged:Connect(function(io)
if player:GetAttribute("OnFoot")then return end
if io.KeyCode==button.Thumbstick1 then stick=abs(io.Position.X)>.13 and io.Position.X or 0 end
if io.KeyCode==button.ButtonR2 then rt=io.Position.Z end
if io.KeyCode==button.ButtonL2 then lt=io.Position.Z end
if garage and io.UserInputType==Enum.UserInputType.MouseWheel then G.preview=clamp((G.preview or 1)-io.Position.Z*.045,.77,1.4)end
if cameraMode==4 and io.UserInputType==Enum.UserInputType.MouseWheel then zoom=clamp(zoom-io.Position.Z*2,16,50)end
if drag and(garage or cameraMode==4)and(drag==io or io.UserInputType==Enum.UserInputType.MouseMovement)then
orbit=orbit+(io.Position.X-dragX)*.006/ui.scale
elevation=clamp(elevation+(io.Position.Y-dragY)*.032/ui.scale,1.3,18)
dragY=io.Position.Y
dragX=io.Position.X
orbitHold=now+3.8
end
end)
input.InputEnded:Connect(function(io)
down[io.KeyCode]=nil
if io.KeyCode==button.ButtonR2 then rt=0 end
if io.KeyCode==button.ButtonL2 then lt=0 end
if io==drag then drag=nil end
end)
input.WindowFocusReleased:Connect(function()
table.clear(down)
stick,rt,lt,drag=0,0,0,nil
end)
local function inputs()
local gas=(down[button.W]or down[button.Up]or ui:key("gas"))and 1 or rt
local brake=(down[button.S]or down[button.Down]or ui:key("brake"))and 1 or lt
local turn=stick+((down[button.D]or down[button.Right]or ui:key("right"))and 1 or 0)
-((down[button.A]or down[button.Left]or ui:key("left"))and 1 or 0)
if ui:key("left")or ui:key("right")then turn=turn*({.64,.85,1})[flow.sense or 2]end
return clamp(gas-brake,-1,1),clamp(turn,-1,1),down[button.Space]or down[button.ButtonX]or ui:key("lock")
end
local function progressTrial(dt,gas)
if not trial.active then return end
if math.abs(gas)>.04 or abs(v.speed)>1 then trial.started=true end
if trial.started then trial.elapsed=trial.elapsed+dt end
local p=trial.gates[trial.next]
if not p then return end
if(p.x-v.x)^2+(p.z-v.z)^2<41^2 and abs(p.y-v.y)<15 then
trial.next=trial.next+1
score=score+150
if trial.next>#trial.gates then
trial.active=false
if trial.race then trial.done=true mark()return end
local record=not best[route]or trial.elapsed<best[route]
if record then best[route]=trial.elapsed end
local rank=trial.elapsed<=trial.target and "ЗОЛОТО"or trial.elapsed<=1.24*trial.target and "СЕРЕБРО"or "ФИНИШ"
ui:message(rank.."    "..UI.clock(trial.elapsed)..(record and "   ★"or ""),6.4,now)
score=score+1000
end
mark()
end
end
local function view(dt,cf,body)
local pos,target,fov,up
if garage then
if not G.tune and not drag and now>orbitHold then orbit=orbit+dt*.115 end
local radius=(ui.portrait and 40 or 28.5)*(G.preview or 1)
local dx,dz=sin(orbit)*radius,-cos(orbit)*radius
pos=cf*V(dx,clamp(spec.eye+elevation-3,1.52,13),dz)
target=cf*V(0,2.21,0)
local direction=CFrame.lookAt(pos,target)
if ui.portrait then
target=target-V(0,6.65,0)
fov=56
else
target=target-direction.RightVector*(radius*.182*ui.w/ui.h)
fov=34.5
end
elseif cameraMode==4 then
local r=ui.portrait and zoom*1.48 or zoom
pos=cf*V(sin(orbit)*r,elevation,-cos(orbit)*r)
target=cf*V(0,2.1,0)
fov=ui.portrait and 55 or 36
elseif cameraMode==5 then
pos=body*V(0,spec.eye+.14,-3.19)
target=body*V(0,spec.eye-2,-63)
fov=71+8*min(1,abs(v.speed)/245)
elseif cameraMode==3 then
local eye=body*C(-1.22,spec.eye,spec.seat)
local st=rig and rig.kit and rig.kit.meta and rig.kit.meta.steer
if st then
local n=V(st.n[1],st.n[2],st.n[3]).Unit
local upw=(V(0,1,0)-n*n.Y).Unit
eye=body*C(V(st.c[1],st.c[2],st.c[3])+n*1.7+upw*(st.r+.45))
end
pos=eye.Position
target=eye*V(0,-.96,-47)
up=eye.UpVector
fov=ui.portrait and 88 or 76
else
local m=G.cam
if not m or m.serial~=v.serial or now-m.at>.3 then m={push=0,rate=0,yaw=v.yaw,speed=v.speed,serial=v.serial}G.cam=m end
m.at=now
local live=G.shake and 1 or 0
local acc=clamp((v.speed-m.speed)/math.max(dt,.001)/46,-1.5,1)m.speed=v.speed
m.push+=(acc-m.push)*(1-math.exp(-dt*(acc>m.push and 2.6 or 3.8)))
m.rate+=(clamp(D.turn(v.yaw-m.yaw)/math.max(dt,.001),-1.6,1.6)*min(1,abs(v.speed)/60)-m.rate)*(1-math.exp(-dt*4.5))m.yaw=v.yaw
local wanted=v.yaw+D.turn(v.travel-v.yaw)*.25
camYaw=D.turn(camYaw+D.turn(wanted-camYaw)*(1-math.exp(-dt*(10-3.4*live*min(1,abs(v.speed)/160)))))
camPitch=camPitch+(math.atan(v.grade)-camPitch)*min(1,dt*11)
local frame=C(v.x,v.y,v.z)*A(0,-camYaw,0)*A(camPitch,0,0)
local velocity=math.min(1,abs(v.speed)/245)
local far=cameraMode==2
local aspect=clamp(ui.w/ui.h,.42,2.8)
fov=far and 62+6*velocity^2 or clamp(53+13*velocity^2+max(0,1.14-aspect)*45,52,88)
local width=({.299,.25,.216})[G.distance]
local range=far and 33.2 or 7.72+7.34/(2*aspect*math.tan(math.rad(fov*.5))*width)
range=math.max(15.4,range+v.pitch*6+live*(m.push>0 and m.push*2.5 or m.push*1.7))
fov=fov+live*(m.push>0 and m.push*3.6*(.4+velocity)or m.push*1.6)
local height=(far and 12.7 or 5.84)+((spec.name=="GELANDE"or spec.name=="VAN"or spec.name=="BOX")and 1.65 or 0)+(spec.name=="NORD"and .47 or 0)
local float=live*velocity
local d_=v.distance
pos=frame*V(-v.roll*6.5-live*m.rate*.9+float*(sin(d_*.021)*.10+sin(d_*.057)*.035),height+.3*velocity+v.pitch*4.4+float*(sin(d_*.034+.7)*.075+sin(d_*.093)*.028),range)
target=frame*V(live*m.rate*3.4,1.08-live*m.push*.5,-31)
up=frame*V(v.roll*.2+live*m.rate*.03,1,0)-frame.Position
local shake=G.shake and(v.impact*.34+velocity^3*.022)or 0
pos=pos+V(sin(now*72)*shake,cos(now*84)*shake,0)
end
if not(garage and G.studio)and cameraMode~=3 and cameraMode~=5 and R.space then
pos=R.space.clip(cf*V(0,3.8,0),pos)
end
camera.CFrame=CFrame.lookAt(pos,target,up or V(0,1,0))
camera.Focus=C(target)
camera.FieldOfView=camera.FieldOfView+(fov-camera.FieldOfView)*min(1,dt*13)
end
local lastHit,hadAudio=0,false
local rain={}
local function rainfall()
local n=(not(garage and G.studio)and G.effects and G.mode==6 and adaptation<.36)and({0,28,65,112})[G.quality]or 0
for i=#rain,n+1,-1 do rain[i]:Destroy()rain[i]=nil end
for i=1,n do
local p=rain[i]
if not p then
p=G.part(workspace,C(),V(.038,1.26,.038),0xD7E5F0,Enum.Material.SmoothPlastic,nil,.52)
rain[i]=p
end
p.CFrame=camera.CFrame*C(24*sin(i*7.7+now*.15),((i*19.314-now*63)%32)-14,-5-(i*7.41)%33)*A(.16,0,.13)
end
end
local rush={air={}}
function rush.tick(cf)
local vel=abs(v.speed)
local on=G.effects and not garage and not G.limbo and not player:GetAttribute("OnFoot")and cameraMode<=2 or false
local n=on and vel>165 and({0,8,13,18})[G.quality]or 0
for i=#rush.air,n+1,-1 do rush.air[i]:Destroy()rush.air[i]=nil end
local k=clamp((vel-165)/110,0,1)
for i=1,n do
local p=rush.air[i]
if not p then
p=G.part(workspace,C(),V(.05,.05,7),0xDCE8F4,Enum.Material.SmoothPlastic,nil,.9)p.CastShadow=false p.CanCollide=false p.CanQuery=false p.CanTouch=false
rush.air[i]=p
end
local a=i*2.399
local turn_=(v.distance*.012+i*.317)%1
local r=8.5+(i*3.7)%7
p.CFrame=camera.CFrame*C(sin(a)*r*1.35,cos(a)*r*.62,-64+turn_*66)
p.Transparency=1-.17*k*min(1,turn_*4)
end
local lit=on and G.lightsOn and vel>70 and G.quality>=2 and cf~=nil
if lit and not rush.trails then
rush.trails={}
for q=-1,1,2 do
local h=G.part(workspace,C(),V(.1,.1,.1),0xFF2A1C,Enum.Material.SmoothPlastic,nil,1)h.CanCollide=false h.CanQuery=false h.CanTouch=false h.CastShadow=false
local a,b=Instance.new("Attachment"),Instance.new("Attachment")a.Position=V(-.5,0,0)b.Position=V(.5,0,0)a.Parent=h b.Parent=h
local t=Instance.new("Trail")t.Attachment0=a t.Attachment1=b t.FaceCamera=false t.LightEmission=1 t.LightInfluence=0 t.Lifetime=.2 t.MinLength=.05
t.Color=ColorSequence.new(G.color(0xFF3322),G.color(0xB0102A))t.Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,.62),NumberSequenceKeypoint.new(1,1)})t.WidthScale=NumberSequence.new(1,.35)t.Parent=h
rush.trails[#rush.trails+1]={h=h,t=t,q=q}
end
end
if rush.trails then
local dims=rig and rig.skin and rig.skin.meta and rig.skin.meta.dims
for _,t in ipairs(rush.trails)do
t.t.Enabled=lit and dims~=nil or false
if lit and dims then t.h.CFrame=cf*C(t.q*dims.width*.36,dims.height*.55,dims.rear*.99)end
end
end
end
local footRemote=root:WaitForChild("Foot",30)
local armsRemote=root:WaitForChild("ArmsNet",30)
local StreetBank="rbxassetid://126947639420129"
local Peds=module("Peds")
local street={on=false,cops={},stars=0,seenAt=0,shotAt=0,spawnAt=0,reloadUntil=0,aiming=false,hitFlash=0}
local controlsRef
task.spawn(function()
local pm=player:WaitForChild("PlayerScripts"):WaitForChild("PlayerModule",15)
if pm then pcall(function()controlsRef=require(pm):GetControls()end)end
end)
local hud=Instance.new("ScreenGui")
hud.Name="NYDStreet"hud.ResetOnSpawn=false hud.IgnoreGuiInset=false hud.DisplayOrder=5
local function chip(text,x,y,w,h,color,parent)
local b=Instance.new("TextButton")
b.AnchorPoint=Vector2.new(1,1)b.Position=UDim2.new(1,x,1,y)b.Size=UDim2.fromOffset(w,h)
b.BackgroundColor3=color b.BackgroundTransparency=.12 b.TextColor3=Color3.new(1,1,1)
b.Font=Enum.Font.GothamBlack b.TextSize=17 b.Text=text b.AutoButtonColor=true b.Visible=false
local c=Instance.new("UICorner")c.CornerRadius=UDim.new(0,14)c.Parent=b
b.Parent=parent or hud
return b
end
local function polish(b,round,accent)
local s=Instance.new("UIStroke")s.Color=accent or Color3.fromRGB(255,255,255)s.Transparency=.55 s.Thickness=2
s.ApplyStrokeMode=Enum.ApplyStrokeMode.Border s.Parent=b
local g=Instance.new("UIGradient")g.Rotation=90
g.Color=ColorSequence.new(Color3.fromRGB(255,255,255),Color3.fromRGB(170,170,180))g.Parent=b
if round then b:FindFirstChildOfClass("UICorner").CornerRadius=UDim.new(.5,0)end
return b
end
local exitButton=polish(chip("ВЫЙТИ   H",-18,0,150,46,Color3.fromRGB(24,30,40)))
exitButton.AnchorPoint=Vector2.new(1,0)exitButton.Position=UDim2.new(1,-18,0,168)
local carLabel=Instance.new("TextLabel")
carLabel.AnchorPoint=Vector2.new(1,0)carLabel.Position=UDim2.new(1,-16,0,104)carLabel.Size=UDim2.fromOffset(190,22)
carLabel.BackgroundTransparency=1 carLabel.Font=Enum.Font.GothamBold carLabel.TextSize=16 carLabel.TextColor3=Color3.fromRGB(255,140,110)
carLabel.TextStrokeTransparency=.4 carLabel.TextXAlignment=Enum.TextXAlignment.Right carLabel.Text=""carLabel.Parent=hud
local soundLabel=Instance.new("TextLabel")
soundLabel.Position=UDim2.new(0,12,1,-30)soundLabel.Size=UDim2.fromOffset(420,20)soundLabel.BackgroundTransparency=1
soundLabel.Font=Enum.Font.Gotham soundLabel.TextSize=13 soundLabel.TextColor3=Color3.fromRGB(255,170,120)
soundLabel.TextXAlignment=Enum.TextXAlignment.Left soundLabel.TextStrokeTransparency=.5 soundLabel.Text=""soundLabel.Parent=hud
local versionTag=soundLabel:Clone()versionTag.Position=UDim2.new(0,8,1,-24)versionTag.TextSize=11 versionTag.TextColor3=Color3.fromRGB(160,170,180)
versionTag.Text="NYD R54"versionTag.Parent=hud
hud.Parent=player:WaitForChild("PlayerGui")
local function sound(start,length,volume,parent,looped)
local s=Instance.new("Sound")
s.SoundId=StreetBank s.Volume=volume s.Looped=looped==true
s.RollOffMaxDistance=900 s.RollOffMinDistance=25
s.Parent=parent or workspace
local function region()
if looped then s.LoopRegion=NumberRange.new(start,start+length)s.PlaybackRegion=NumberRange.new(start,start+length)
else s.PlaybackRegion=NumberRange.new(start,start+length)end
s.PlaybackRegionsEnabled=true
end
if s.IsLoaded then region()s:Play()else s.Loaded:Once(function()region()s:Play()end)end
return s
end
local function character()
local c=player.Character
return c,c and c:FindFirstChild("HumanoidRootPart"),c and c:FindFirstChildOfClass("Humanoid")
end
local arms=module("Arms").client({G=G,R=R,ui=ui,player=player,input=input,run=run,street=street,flow=flow,Peds=Peds,ny=ny,scene=scene,root=root,remote=armsRemote,
character=character,camera=function()return camera end,car=function()return Vector3.new(v.x,v.y,v.z)end})
G.arms=arms
do 
local say=ui.message
function ui:message(text,seconds,t)if street.on then arms.say(text,nil,seconds)else say(self,text,seconds,t)end end
end
function G.placeExit()
local on=street.on
local vp=camera.ViewportSize
if vp.X<2 then return end
local vert=vp.X/vp.Y<1.17
local f=math.min(vp.X/(vert and 680 or 1240),vp.Y/(vert and 1160 or 736))
local inset=0 pcall(function()inset=game:GetService("GuiService"):GetGuiInset().Y end)
if type(inset)~="number"then inset=0 end
local small=f<.82
exitButton.Size=small and UDim2.fromOffset(math.floor(122*math.max(f/.6,.8)),36)or UDim2.fromOffset(150,46)
exitButton.TextSize=small and 13 or 16
exitButton.AnchorPoint=Vector2.new(1,0)
local y=(vert and 288 or math.max(61/f,77)+97)*f-inset
exitButton.Position=on and UDim2.new(1,-12,0,52-inset)or 
UDim2.new(1,-math.floor(22*f),0,math.floor(y))
end
function G.placeCash()
local vp=camera.ViewportSize
if vp.X<2 then return end
wallet.Enabled=not garage
local vert=vp.X/vp.Y<1.17
local f=math.min(vp.X/(vert and 680 or 1240),vp.Y/(vert and 1160 or 736))
local touch=input.TouchEnabled
local small=f<.82
local w,h=small and 118 or 156,small and 26 or 32
local H=vp.Y/f
local x,y=27*f,0
local inset=0
if not wallet.IgnoreGuiInset then pcall(function()inset=game:GetService("GuiService"):GetGuiInset().Y end)end
if type(inset)~="number"then inset=0 end
if street.on then x,y=12,9+200*(touch and .63 or .89)+8+inset 
elseif touch then y=((vert and H-437 or math.max(93,61/f))+178)*f
else y=(H-200-8)*f-h end
G.chipY=(touch and y+h+5 or y-5)/f
cashLabel.Size=UDim2.fromOffset(w,h)cashLabel.TextSize=small and 16 or 20
cashLabel.Position=UDim2.fromOffset(math.floor(x),math.floor(y-inset))
G.purse={x=math.floor(x),y=math.floor(y),w=w,h=h,H=H*f} 
if G.cashPop then G.cashPop.Position=UDim2.fromOffset(math.floor(x)+w+60,math.floor(y-inset)+h/2-26)end
end
CAM():GetPropertyChangedSignal("ViewportSize"):Connect(function()pcall(G.placeExit)pcall(G.placeCash)end)
local function setFoot(on)
if street.on==on then return end
street.on=on
if on and player:GetAttribute("NoCar")and G.stow then if G.leaveStudio then G.leaveStudio()end G.stow()end
if rig and rig.skin and rig.skin.swingDoor then rig.skin:swingDoor("L")end
if on and damageUi then damageUi(nil)end
G.placeExit()G.placeCash()
stick,rt,lt,drag=0,0,0,nil table.clear(down)
street.clearInput()
local _,_,h=character()
if on then
if h then camera.CameraSubject=h end
camera.CameraType=Enum.CameraType.Custom
player.CameraMode=Enum.CameraMode.Classic
player.CameraMaxZoomDistance=26 player.CameraMinZoomDistance=6
if controlsRef then controlsRef:Enable()end
if not controlsRef then task.spawn(function()local t0=os.clock()repeat task.wait(.2)until controlsRef or os.clock()-t0>15 if controlsRef and street.on then controlsRef:Enable()end end)end
table.clear(down)drag=nil
task.spawn(function()
local t0=os.clock()
repeat
local _,hrp=character()
local ray=RaycastParams.new()ray.RespectCanCollide=true ray.FilterDescendantsInstances={player.Character}
if hrp and hrp.Position.Y>-60 and workspace:Raycast(hrp.Position,Vector3.new(0,-9,0),ray)then break end
task.wait(.05)
until os.clock()-t0>5 or not street.on
if street.on then footRemote:FireServer("landed")end
end)
ui:visit(true)
if not player:GetAttribute("InApartment")then ui:message(arms.mode=="touch"and "ДЕРЖИТЕ КАРТОЧКУ ОРУЖИЯ — ВЕСЬ АРСЕНАЛ"or "H — В МАШИНУ   •   Q — СМЕНА   •   B — АРСЕНАЛ",2.8,now)end
else
if h then pcall(function()h:UnequipTools()end)h.AutoRotate=true h.CameraOffset=Vector3.zero end
input.MouseBehavior=Enum.MouseBehavior.Default
camera.FieldOfView=70
arms.leave()
if controlsRef then controlsRef:Disable()end
camera.CameraType=Enum.CameraType.Scriptable
ui:visit(false)
table.clear(down)flow.protect=flow.time+1.2 setMode()
end
end
local function footAction()
if street.on then footRemote:FireServer("enter")
elseif not garage and not visiting and not trial.active and not trial.bench and math.abs(v.speed)<4 then footRemote:FireServer("exit")end
end
exitButton.Activated:Connect(footAction)
input.InputBegan:Connect(function(io,processed)
if processed or not ready or street.menu or player:GetAttribute("InStore")or player:GetAttribute("InApartment")then return end
if io.KeyCode==Enum.KeyCode.H or io.KeyCode==Enum.KeyCode.DPadDown then footAction()end
end)
if footRemote then
footRemote.OnClientEvent:Connect(function(op,kind,fine,turn)
if op=="note"then
ui:message(tostring(kind),3.2,now)
return
end
if op=="takecar"then
local i,at=tonumber(kind),fine
if i and Motors[i]and typeof(at)=="Vector3"then
index=i paint=Motors[i].color or 1 G.homeIndex=i
if G.estate then paint,G.rims=G.estate.look(Motors[i].id)end
if G.leaveStudio then G.leaveStudio()end
G.limbo=false
spawn()
place({x=at.X,y=0,z=at.Z,yaw=type(turn)=="number"and turn or math.pi/2})
trial={active=false,gates={},next=1,elapsed=0}
flow.protect=flow.time+3
if type(turn)~="number"then task.delay(.4,function()footRemote:FireServer("hijack",at)end)end
if G.estate then G.estate.veil(false)end
ui:message("ВАША "..(Motors[i].title or Motors[i].name).." "..(Motors[i].series or "").."  •  ХОРОШЕЙ ДОРОГИ",3.2,now)
end
return
end
if op=="busted"then
setFoot(false)
for _,cop in ipairs(street.cops)do if cop.model then cop.model:Destroy()end if cop.siren then cop.siren:Destroy()end end
table.clear(street.cops)
if G.estate then G.estate.veil(true,(kind=="wasted"and "ВЫ ПОГИБЛИ"or "ВАС ПОЙМАЛИ").."   •   ШТРАФ $"..tostring(fine or 0))task.delay(9,function()G.estate.veil(false)end)
else G.homeCar()spawn()launch(false)end
ui:message((kind=="wasted"and "ВЫ ПОГИБЛИ"or "ВАС ПОЙМАЛИ").."   •   ШТРАФ $"..tostring(fine or 0),4,now)
end
end)
end
player:GetAttributeChangedSignal("OnFoot"):Connect(function()setFoot(player:GetAttribute("OnFoot")==true)end)
player.CharacterAdded:Connect(function()
arms.reset()
end)
local grid={xs={},zs={}}
for _,e in ipairs(R.links)do
if math.abs(e.dx)<.01 then grid.xs[#grid.xs+1]={x=e.a.x,z0=math.min(e.a.z,e.b.z),z1=math.max(e.a.z,e.b.z)}
elseif math.abs(e.dz)<.01 then grid.zs[#grid.zs+1]={z=e.a.z,x0=math.min(e.a.x,e.b.x),x1=math.max(e.a.x,e.b.x)}end
end
local function waypoint(px,pz,tx,tz)
local e=R.near(px,pz)
if not e then return tx,tz end
if math.abs(e.dx)<.2 then 
local best,bz=nil,1e9
for _,s in ipairs(grid.zs)do
if e.a.x>=s.x0-5 and e.a.x<=s.x1+5 and math.abs(s.z-tz)<bz then best,bz=s,math.abs(s.z-tz)end
end
if best and math.abs(pz-best.z)>30 then return e.a.x,best.z end
return tx,best and best.z or tz
else
local best,bx=nil,1e9
for _,s in ipairs(grid.xs)do
if e.a.z>=s.z0-5 and e.a.z<=s.z1+5 and math.abs(s.x-tx)<bx then best,bx=s,math.abs(s.x-tx)end
end
if best and math.abs(px-best.x)>30 then return best.x,e.a.z end
return best and best.x or tx,tz
end
end
street.waypoint=waypoint
local copSpec=setmetatable({top=300,accel=50,grip=1.08},{__index=Motors[3]})
local function spawnCop(tx,tz)
local best,bd=nil,0
for _=1,12 do
local s=grid.xs[math.random(#grid.xs)]
local z=math.clamp(tz+(math.random()<.5 and -1 or 1)*math.random(240,420),s.z0+20,s.z1-20)
local d=(s.x-tx)^2+(z-tz)^2
if d>180^2 and d<600^2 and(not best or math.abs(d-330^2)<bd)then best,bd={x=s.x,z=z},math.abs(d-330^2)end
end
if not best then return end
local yaw=math.atan2(tx-best.x,-(tz-best.z))
local cv=D.start({x=best.x,y=0,z=best.z,yaw=yaw})
local m=(G.trafficModel3 and(G.trafficModel3("police97_t3",0xFFFFFF)or G.trafficModel3("police_t3",0x0F1113)))or(G.trafficModel and(G.trafficModel("challenger_skin",0x0E1014,1)or G.trafficModel("gourami_lod",0x15181F,.92)))
if not m then return end
local meta=G.V3 and G.V3[m:GetAttribute("Kit")or ""]
if meta then
for _,p in ipairs(m:GetChildren())do
if p:IsA("BasePart")and p.Name:match("^SX")and(m:GetPivot():PointToObjectSpace(p.Position).Y>meta.dims.height*.84)then p:Destroy()end
end
end
for _,p in ipairs(m:GetChildren())do
local panel=p:IsA("BasePart")and p:GetAttribute("Panel")
if(panel=="DL"or panel=="DR")and m:GetAttribute("Kit")=="police_t3"then p.Color=Color3.fromRGB(236,238,240)end
end
local box,size=m:GetBoundingBox()
local base=m:GetPivot()
local rel=base:ToObjectSpace(box)
local lights={}
local roof=base*rel*CFrame.new(0,size.Y/2+.05,.6)
local housing=Instance.new("Part")
housing.Anchored=true housing.CanCollide=false housing.CanQuery=false housing.Material=Enum.Material.Metal
housing.Color=Color3.fromRGB(18,18,20)housing.Size=Vector3.new(math.min(5.4,size.X*.72),.32,1.1)housing.CFrame=roof
housing.Parent=m
local w=housing.Size.X
for i=1,4 do
local col=i<=2 and Color3.fromRGB(255,36,36)or Color3.fromRGB(40,90,255)
local p=Instance.new("Part")
p.Anchored=true p.CanCollide=false p.CanQuery=false p.CastShadow=false p.Material=Enum.Material.Neon
p.Size=Vector3.new(w/4-.12,.36,1)p.Color=col p.Name="Lens"..i
p.CFrame=roof*CFrame.new((i-2.5)*w/4,.06,0)
local l=Instance.new("PointLight")l.Color=col l.Range=24 l.Brightness=0 l.Parent=p
p.Parent=m lights[i]={part=p,light=l,red=i<=2}
end
local take=Instance.new("Part")
take.Anchored=true take.CanCollide=false take.CanQuery=false take.Material=Enum.Material.Neon take.Color=Color3.fromRGB(255,255,240)
take.Size=Vector3.new(.5,.2,.08)take.CFrame=roof*CFrame.new(0,.02,-.56)take.Parent=m
m.Name="PoliceCar"m.Parent=scene
local siren=sound(1,8,.9,m.PrimaryPart or m:FindFirstChildWhichIsA("BasePart"),true)
table.insert(street.cops,{v=cv,model=m,lights=lights,siren=siren,stuck=0,back=0,serial=0,offset=m:GetPivot():Inverse()})
end
function street.visibleFrom(from,observer)
local target=Vector3.new(v.x,v.y+2.6,v.z)
if street.on then
local _,r=character()
if not r then return false end
target=r.Position+Vector3.new(0,1.3,0)
end
local omit={vehicles,observer,ny}
if player.Character then table.insert(omit,player.Character)end
local patrol=workspace:FindFirstChild("MidtownPatrol")
if patrol then table.insert(omit,patrol)end
local params=RaycastParams.new()params.FilterDescendantsInstances=omit
return workspace:Raycast(from,target-from,params)==nil
end
local function copsTick(dt,tx,tz,footOn)
local n=math.clamp(player:GetAttribute("Wanted")or 0,0,5)
if n~=street.stars then
if street.stars==0 and n>0 then street.spawnAt=now+7 end
street.stars=n
end
local want=n==0 and 0 or math.min(n,4) 
local chasing,parked=0,0
for i=#street.cops,1,-1 do
local cop=street.cops[i]
local d2=(cop.v.x-tx)^2+(cop.v.z-tz)^2
if n==0 or d2>(cop.parked and 520 or 900)^2 or cop.lost or
(cop.parked and parked>=4)or(not cop.parked and chasing>=want)then
if cop.siren then cop.siren:Destroy()end
cop.model:Destroy()table.remove(street.cops,i)
elseif cop.parked then parked+=1
else chasing+=1 end
end
if chasing<want and now>street.spawnAt then street.spawnAt=now+4 spawnCop(tx,tz)end
local near=false
local check=now>=(street.scanAt or 0)and now-street.seenAt>2
if check then street.scanAt=now+.5 end
for _,cop in ipairs(street.cops)do
if cop.dead then
for _,l in ipairs(cop.lights)do l.part.Transparency=.8 l.light.Brightness=0 end
continue
end
local cv=cop.v
local dx,dz=tx-cv.x,tz-cv.z
local dist=math.sqrt(dx*dx+dz*dz)
local gx,gz=tx,tz
if dist>150 then gx,gz=waypoint(cv.x,cv.z,tx,tz)end
local turn=D.turn(math.atan2(gx-cv.x,-(gz-cv.z))-cv.yaw)
local target=math.max(40,170-math.min(120,math.abs(turn)*300))
if dist<70 and not footOn then target=math.max(target,math.abs(v.speed)+25)end
local slow=footOn or math.abs(v.speed)<25
if cop.parked or(dist<45 and slow)then
target=0
if not cop.parked and math.abs(cv.speed)<5 then
cop.parked=true
footRemote:FireServer("deploy",Vector3.new(cv.x,cv.y,cv.z))
if G.trafficDoor and cop.model then
task.spawn(function()
for i=1,10 do
if not cop.model or not cop.model.Parent then return end
G.trafficDoor(cop.model,"L",i*.1)G.trafficDoor(cop.model,"R",i*.1)
task.wait(.03)
end
end)
end
end
end
local gas=math.clamp((target-cv.speed)/8,-1,1)
local steer=math.clamp(turn*4.2,-1,1)
if cop.back>0 then cop.back-=dt gas=-1 steer=-steer
elseif math.abs(cv.speed)<3 and gas>.3 then cop.stuck+=dt if cop.stuck>1.4 then cop.back=1.1 cop.stuck=0 end
else cop.stuck=0 end
local steps=math.max(1,math.floor(dt*90+.5))
for _=1,steps do
if not D.step(R,copSpec,cv,gas,steer,false,dt/steps)then cop.lost=true break end
end
if not footOn and v.cool<=0 and dist<26 then
local a={x=cv.x,y=cv.y,z=cv.z,yaw=cv.yaw,velocity=cv.speed,cool=0}
local closing=math.abs(cv.speed-v.speed*math.cos(v.yaw-cv.yaw))
if D.contact(v,a,0,0)then
local u,w=math.sin(cv.yaw),math.cos(cv.yaw)
local ox,oz=v.x-cv.x,v.z-cv.z
local lx,lf=ox*w+oz*u,-(ox*u-oz*w)
D.impact(cv,math.max(20,closing),math.clamp(lx/4,-1,1),math.clamp(lf/8,-1,1),"car")
cv.speed=cv.speed*.35
end
end
if cv.serial~=cop.serial then
cop.serial=cv.serial
local d={cv.front or 0,cv.front or 0,cv.damage[3]or 0,cv.damage[4]or 0,cv.rear or 0,cv.rear or 0}
local fwd=Vector3.new(math.sin(cv.yaw),0,-math.cos(cv.yaw))
pcall(G.wreckTraffic,cop.model,d,fwd*cv.speed*.4,math.clamp((cv.hit and cv.hit.force or .5),.2,1),Vector3.new(cv.x,cv.y+2,cv.z)+fwd*(cv.hit and cv.hit.f or 1)*7)
end
local beat=math.floor(now*10)%8
local redOn=beat==0 or beat==2
local blueOn=beat==4 or beat==6
for _,l in ipairs(cop.lights)do
local on=(l.red and redOn)or(not l.red and blueOn)
l.part.Transparency=on and 0 or .72 l.light.Brightness=on and 3.4 or 0
end
cop.model:PivotTo(C(cv.x,cv.y+.055,cv.z)*A(0,-cv.yaw,0)*A(math.atan(cv.grade),0,0))
if check and not near and not cop.parked and dist<240 then
near=street.visibleFrom(Vector3.new(cv.x,cv.y+3.7,cv.z),cop.model)
end
end
if near then street.seenAt=now footRemote:FireServer("seen")end
end
local cashPop=Instance.new("TextLabel")
cashPop.AnchorPoint=Vector2.new(0,0)cashPop.Position=UDim2.new(0,30,0,280)cashPop.Size=UDim2.fromOffset(190,26)cashPop.TextXAlignment=Enum.TextXAlignment.Left
cashPop.BackgroundTransparency=1 cashPop.Font=Enum.Font.GothamBlack cashPop.TextSize=20 cashPop.TextColor3=Color3.fromRGB(120,255,150)
cashPop.TextStrokeTransparency=.4 cashPop.Text=""cashPop.TextTransparency=1 cashPop.Parent=hud G.cashPop=cashPop G.placeCash()
local lastCash=player:GetAttribute("Cash")
player:GetAttributeChangedSignal("Cash"):Connect(function()
local cash=player:GetAttribute("Cash")or 0
if lastCash and cash>lastCash then
cashPop.Text="+$"..tostring(math.floor(cash-lastCash))
cashPop.TextTransparency=0
game:GetService("TweenService"):Create(cashPop,TweenInfo.new(1.6,Enum.EasingStyle.Quad,Enum.EasingDirection.In),{TextTransparency=1}):Play()
end
lastCash=cash
end)
local heli
local function heliTick(dt,tx,tz,n)
if n<4 or garage then
if heli then heli.model:Destroy()heli=nil end
return
end
if not heli then
local m=Instance.new("Model")m.Name="PoliceHeli"
local function hp(size,cf,color,mat,shape)
local p=Instance.new("Part")p.Anchored=true p.CanCollide=false p.CanQuery=false p.CanTouch=false
p.Size=size p.CFrame=cf p.Color=color p.Material=mat or Enum.Material.SmoothPlastic
if shape then p.Shape=shape end p.Parent=m return p
end
local body=hp(Vector3.new(6,5,12),CFrame.new(),Color3.fromRGB(20,24,40),Enum.Material.Metal)
hp(Vector3.new(5.6,3,4),CFrame.new(0,.6,-5.4),Color3.fromRGB(60,90,120),Enum.Material.Glass)
hp(Vector3.new(6.05,1,9),CFrame.new(0,-.4,.5),Color3.fromRGB(235,238,240))
hp(Vector3.new(1.2,1.2,12),CFrame.new(0,1,11),Color3.fromRGB(20,24,40),Enum.Material.Metal)
hp(Vector3.new(.3,4,2.4),CFrame.new(.7,2,16.4),Color3.fromRGB(20,24,40),Enum.Material.Metal)
for _,x in ipairs({-2.6,2.6})do hp(Vector3.new(.3,.3,10),CFrame.new(x,-3.4,0),Color3.fromRGB(40,40,44),Enum.Material.Metal)end
local rotor=hp(Vector3.new(30,.2,1.2),CFrame.new(0,3.2,0),Color3.fromRGB(30,30,32),Enum.Material.Metal)
local rotor2=hp(Vector3.new(1.2,.2,30),CFrame.new(0,3.2,0),Color3.fromRGB(30,30,32),Enum.Material.Metal)
local tail=hp(Vector3.new(.2,5,.6),CFrame.new(1,2,16.6),Color3.fromRGB(30,30,32),Enum.Material.Metal)
local lampPart=hp(Vector3.new(1,1,1),CFrame.new(0,-2.8,-4),Color3.fromRGB(255,255,230),Enum.Material.Neon,Enum.PartType.Ball)
local spot=Instance.new("SpotLight")spot.Face=Enum.NormalId.Front spot.Angle=28 spot.Range=180 spot.Brightness=6 spot.Color=Color3.fromRGB(255,250,225)spot.Parent=lampPart
local beacon=hp(Vector3.new(.6,.6,.6),CFrame.new(0,-2.4,6),Color3.fromRGB(255,40,40),Enum.Material.Neon,Enum.PartType.Ball)
m.PrimaryPart=body
m.Parent=scene
local rel={}
for _,p in ipairs(m:GetChildren())do rel[p]=p.CFrame end
heli={model=m,rel=rel,rotor=rotor,rotor2=rotor2,tail=tail,lamp=lampPart,beacon=beacon,angle=math.random()*6.28,spin=0,x=tx+120,z=tz}
end
heli.angle+=dt*.35
heli.spin+=dt*28
local height=v.y
if street.on then local _,r=character()if r then height=r.Position.Y end end
local gx,gz=tx+math.cos(heli.angle)*75,tz+math.sin(heli.angle)*75
heli.x+=(gx-heli.x)*math.min(1,dt*.8)heli.z+=(gz-heli.z)*math.min(1,dt*.8)
local frame=CFrame.lookAt(Vector3.new(heli.x,height+115,heli.z),Vector3.new(tx,height+115,tz))*CFrame.Angles(-.12,0,0)
for p,r in pairs(heli.rel)do
if p==heli.rotor or p==heli.rotor2 then p.CFrame=frame*r*CFrame.Angles(0,heli.spin,0)
elseif p==heli.tail then p.CFrame=frame*r*CFrame.Angles(heli.spin*1.6,0,0)
elseif p==heli.lamp then p.CFrame=CFrame.lookAt((frame*r).Position,Vector3.new(tx,height,tz))
else p.CFrame=frame*r end
end
heli.beacon.Transparency=math.floor(now*2)%2==0 and 0 or .8
street.heliSeen=(street.heliSeen or 0)+dt
if street.heliSeen>2 then
street.heliSeen=0
if street.visibleFrom(frame.Position,heli.model)then footRemote:FireServer("seen")end
end
end
G.onEnterCar=function()if street.on and footRemote then footRemote:FireServer("enter")end end
local hijackMap={}
for i,s in ipairs(Motors)do if s.asset then hijackMap[s.asset.."_t3"]=i hijackMap[s.asset.."_v3"]=i end end
flow.onHijack=function(a,obj)
if not street.on then return end
local _,hrp=character()
if street.menu or not hrp or(hrp.Position-Vector3.new(a.x,a.y,a.z)).Magnitude>16 then return end
local kind=obj:GetAttribute("Kit")or ""
local pick=hijackMap[kind]or hijackMap[kind:gsub("_lod$","")]or((a.id or 1)%4+1)
local at={x=a.x,y=a.y,z=a.z,yaw=a.yaw}
index=pick
local nearest=math.huge
local actual=G.color(obj:GetAttribute("TrafficPaint")or palette[Motors[pick].color])
for i,hex in ipairs(palette)do
if i>12 then break end
local col=G.color(hex)
local d=(col.R-actual.R)^2+(col.G-actual.G)^2+(col.B-actual.B)^2
if d<nearest then nearest=d paint=i end
end
flow:take(a)
G.limbo=false
spawn()
place(at)
flow.protect=flow.time+1.5
footRemote:FireServer("hijack",Vector3.new(at.x,at.y,at.z),pick)
ui:message("УГНАНО  •  "..((Motors[pick].title or Motors[pick].name).." "..Motors[pick].series),2.6,now)
end
local runAt=0
local function runOver(hrp,x,z,yaw,speed,y)
if y and math.abs(hrp.Position.Y-(y+3))>7 then return end 
local lx=(hrp.Position.X-x)*math.cos(yaw)+(hrp.Position.Z-z)*math.sin(yaw)
local lz=-(hrp.Position.X-x)*math.sin(yaw)+(hrp.Position.Z-z)*math.cos(yaw)
if math.abs(lx)<3.8 and math.abs(lz)<8.6 and math.abs(speed)>12 and now>runAt then
runAt=now+1.2
local fwd=Vector3.new(math.sin(yaw),0,-math.cos(yaw))*(speed>0 and 1 or -1)
hrp.AssemblyLinearVelocity=fwd*math.min(90,math.abs(speed)*.7)+Vector3.new(0,28,0)
local _,_,h=character()
if h then h:ChangeState(Enum.HumanoidStateType.FallingDown)end
footRemote:FireServer("hitbycar",math.abs(speed))
end
end
local shopRemote=root:WaitForChild("Shop",30)
do
local screen,draw,sel,scrollY,busy,notice,detailsY,link,currentData
local ink=Color3.fromRGB(17,22,32)
local panel=Color3.fromRGB(34,42,55)
local stone=Color3.fromRGB(168,185,201)
local paper=Color3.fromRGB(241,245,251)
local mint=Color3.fromRGB(115,236,198)
local gold=Color3.fromRGB(255,199,116)
local rose=Color3.fromRGB(248,126,133)
local function close()
currentData=nil
if link then link:Disconnect()link=nil end
if screen then screen:Destroy()screen=nil end
street.menu=false street.mouseFire=false street.firing=false
end
local function rect(parent,typeName,x,y,w,h,bg)
local f=Instance.new(typeName)f.Size=UDim2.fromOffset(w,h)f.Position=UDim2.fromOffset(x,y)
f.BackgroundColor3=bg or ink f.BackgroundTransparency=bg and 0 or 1 f.BorderSizePixel=0
if bg then local r=Instance.new("UICorner")r.CornerRadius=UDim.new(0,9)r.Parent=f end
f.Parent=parent return f
end
local function label(f,x,y,w,h,msg,col,size)
local t=rect(f,"TextLabel",x,y,w,h)
t.Text=msg t.TextColor3=col or paper t.Font=Enum.Font.GothamBold t.TextSize=size or 15
t.TextXAlignment=Enum.TextXAlignment.Left t.TextTruncate=Enum.TextTruncate.AtEnd
return t
end
local function list(f,x,y,w,h,canvas)
local sc=rect(f,"ScrollingFrame",x,y,w,h)
sc.CanvasSize=UDim2.fromOffset(0,canvas)sc.ScrollBarThickness=4 sc.ScrollBarImageColor3=stone
sc.ScrollingDirection=Enum.ScrollingDirection.Y sc.Active=true return sc
end
local function request(id)
if busy or not screen then return end
busy=true
local ok,res=pcall(function()return shopRemote:InvokeServer("arms",id)end)
notice=ok and(res==true and "Готово"or({cash="Не хватает денег",away="Подойдите к кассе",full="Уже максимум",wait="Повторите через мгновение"})[res])or "Нет ответа"
local got,new=pcall(function()return shopRemote:InvokeServer("catalog")end)
busy=false
if screen then
if got and new and currentData and currentData.mode==new.mode then draw(new)else close()end
end
end
draw=function(data)
currentData=data
local style=data.mode=="look"
local portrait=camera.ViewportSize.X<camera.ViewportSize.Y
local w,h=portrait and 412 or 754,portrait and 675 or 435
screen:ClearAllChildren()
local frame=rect(screen,"Frame",0,0,w,h,ink)
frame.AnchorPoint=Vector2.new(.5,.5)frame.Position=UDim2.fromScale(.5,.5)frame.Active=true
local scale=Instance.new("UIScale")scale.Parent=frame
local function resize()
if not screen or not scale.Parent then return end
scale.Scale=math.max(.1,math.min(1.23,(screen.AbsoluteSize.X-14)/w,(screen.AbsoluteSize.Y-14)/h))
end
resize()
if link then link:Disconnect()end
link=screen:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
if not screen or not frame.Parent then return end
if(camera.ViewportSize.X<camera.ViewportSize.Y)~=portrait then draw(data)else resize()end
end)
label(frame,18,8,w-200,32,style and "ORVELLE   /   СТИЛЬ"or "LIBERTY   /   АРСЕНАЛ",mint,18)
label(frame,w-172,10,120,28,"$ "..data.cash,paper,17)
local x=rect(frame,"TextButton",w-43,6,36,35,panel)x.Text="×"x.TextColor3=paper x.TextSize=23 x.Activated:Connect(close)
local lw=portrait and w-32 or 305
local left=list(frame,14,54,lw,portrait and 202 or 351,#data.items*59)
local dx=portrait and 14 or 336 local dy=portrait and 271 or 54 local dw=w-dx-14
local item=data.items[sel]or data.items[1]
local function price(a)
if a.active then return "Снять",mint end
if a.owned then return "Установить",paper end
return "$"..a.price,a.price>data.cash and rose or gold
end
for i,a in ipairs(data.items)do
local row=rect(left,"TextButton",0,(i-1)*59,lw-10,54,a==item and Color3.fromRGB(42,72,76)or panel)
row.Text=""
local cost,col=price(a)
label(row,12,4,lw-33,24,a.title,paper,15)
label(row,12,27,lw-136,21,a.group,stone,13)
local state=label(row,lw-140,27,118,21,a.active and "Надето"or a.owned and "Куплено"or cost,col,14)
state.TextXAlignment=Enum.TextXAlignment.Right
row.Activated:Connect(function()
if busy then return end
sel=i scrollY=left.CanvasPosition.Y detailsY=0 notice=nil draw(data)
end)
end
left.CanvasPosition=Vector2.new(0,scrollY)
label(frame,dx,dy,dw,26,item.title,paper,19)
local stats=item.mag and string.format("%d × %d  •  %d патр.  •  %.2f с%s  •  %d м",item.damage,item.pellets,item.mag,item.reload,item.shells and "/шт"or "",math.floor(item.range*.28))or ""
if item.supply then
stats=item.armor and("Защита "..math.floor(data.armor).." → "..item.armor.."   •   без лечения")or "Здоровье до 100   •   броня сохраняется"
if item.armor and data.armor>=item.armor then stats="Уже надета такая же или более прочная броня"end
end
if style then stats=item.group.."   /   Сохраняется в гардеробе"end
label(frame,dx,dy+27,dw,24,stats,stone,14)
local a=item.mag and string.format("Темп %d/мин  •  Разброс %.2f  •  Отдача %.1f",60/item.rate,item.spread*1000,item.kick*1000)or ""
if item.clip then
a=string.format("%d + %d   •   %d/мин   •   разброс %.2f   •   отдача %.1f",item.clip,item.stock,60/item.rate,item.spread*1000,item.kick*1000)
end
label(frame,dx,dy+50,dw,21,a,mint,13)
local entries=item.mods or{}
if style or not item.owned then entries={item}end
local right=list(frame,dx,dy+80,dw,h-dy-114,#entries*62+2)
if#entries==0 then label(right,0,2,dw,42,"Куплено  •  дополнительных модулей нет",stone,14)end
for j,b in ipairs(entries)do
local row=rect(right,"TextButton",0,(j-1)*62,dw-9,56,panel)row.Text=""
local cost,col=price(b)
if style and b.owned and not b.active then cost="Надеть"end
local title=b==item and(style and "Примерочная"or "Купить")or b.title
label(row,11,4,dw-150,24,title,paper,15)
local sub=b.desc or(b.active and "Уже надето"or b.owned and "Из гардероба"or "Сразу после оплаты")
label(row,11,28,dw-138,22,sub,stone,13)
local status=label(row,dw-141,7,118,41,cost,col,15)
status.TextXAlignment=Enum.TextXAlignment.Right
if b.color then rect(row,"Frame",dw-182,11,32,32,Color3.fromHex(string.format("%06x",b.color)))end
row.Activated:Connect(function()
scrollY=left.CanvasPosition.Y detailsY=right.CanvasPosition.Y
if not b.owned and b.price>(player:GetAttribute("Cash")or data.cash)then
data.cash=player:GetAttribute("Cash")or data.cash
notice="Не хватает $"..(b.price-data.cash)draw(data)return
end
request(b.id)
end)
end
right.CanvasPosition=Vector2.new(0,detailsY)
label(frame,15,h-30,w-30,26,data.temporary and "Временная сессия • сохранения отключены"or notice or(style and "Выберите вещь, затем купите или снимите её"or "Выбор слева   /   Модули одного типа заменяют друг друга"),gold,13)
end
function G.openCatalog()
street.hidePicker()
if screen then close()return end
if busy then return end
busy=true
local ok,data=pcall(function()return shopRemote:InvokeServer("catalog")end)
busy=false
if not ok or not data or not street.on then return end
if data.mode=="look"and player:GetAttribute("InStore")then return end
sel=data.mode=="arms"and 4 or 1 scrollY=0 detailsY=0 notice=nil
street.menu=true street.clearInput()
screen=Instance.new("ScreenGui")screen.Name="NYDAtelier"screen.ResetOnSpawn=false screen.DisplayOrder=120
screen.Parent=player:WaitForChild("PlayerGui")
local token=screen
draw(data)
task.spawn(function()
while token==screen do
local data=currentData
local _,r=character()
if not r or not street.on or(data.mode=="arms"and not player:GetAttribute("InStore"))or
(data.mode=="look"and(r.Position-Vector3.new(-10256,4,1126)).Magnitude>11)then close()break end
local cash=player:GetAttribute("Cash")
if not busy and cash and data.cash~=cash then
data.cash=cash
local current=screen:FindFirstChildOfClass("Frame")
if current then
local scrolls={}
for _,child in ipairs(current:GetChildren())do if child:IsA("ScrollingFrame")then table.insert(scrolls,child.CanvasPosition.Y)end end
scrollY=scrolls[1]or 0 detailsY=scrolls[2]or 0
end
draw(data)
end
task.wait(.25)
end
end)
end
end
local function streetTick(dt)
if score<(street.lastScore or 0)then street.lastScore=score end
street.bank=(street.bank or 0)+(score-(street.lastScore or 0))
street.lastScore=score
if now>(street.payAt or 0)and street.bank>=60 and footRemote then
street.payAt=now+2.5
local points=math.min(4000,math.floor(street.bank/10)*10)
footRemote:FireServer("earn",points)
street.bank-=points
end
local onFoot=street.on
local outside=onFoot and not street.menu and not player:GetAttribute("InStore")and not player:GetAttribute("InApartment")
local touch=input.TouchEnabled
exitButton.Visible=ready and not garage and not G.limbo and not visiting and not onFoot and math.abs(v.speed)<4 and not trial.active and not trial.bench
if G.enterPrompt then G.enterPrompt.Enabled=outside and not G.limbo end
if onFoot then
local _,hrpRun=character()
if hrpRun then
exitButton.Visible=outside and(hrpRun.Position-Vector3.new(v.x,v.y,v.z)).Magnitude<=16
for _,a in ipairs(flow.cars)do
if a.obj and not(a.hidden and flow.time<a.hidden)and(a.x-hrpRun.Position.X)^2+(a.z-hrpRun.Position.Z)^2<14^2 then runOver(hrpRun,a.x,a.z,a.yaw,a.velocity,a.y)end
end
for _,cop in ipairs(street.cops)do
if not cop.dead and(cop.v.x-hrpRun.Position.X)^2+(cop.v.z-hrpRun.Position.Z)^2<14^2 then runOver(hrpRun,cop.v.x,cop.v.z,cop.v.yaw,cop.v.speed,cop.v.y)end
end
end
end
exitButton.Text=onFoot and(touch and "В МАШИНУ"or "В МАШИНУ   H")or(touch and "ВЫЙТИ"or "ВЫЙТИ   H")
arms.tick(dt,outside)
local health=player:GetAttribute("CarHealth")or 100
carLabel.Text=(health<100 and not onFoot)and("МАШИНА  "..math.floor(health).."%")or ""
if not onFoot and math.abs(v.speed)>20 then
local folder=workspace:FindFirstChild("MidtownPatrol")
if folder and now>(street.runAt or 0)then
for _,m in ipairs(folder:GetChildren())do
local r=m:FindFirstChild("HumanoidRootPart")
if r and(r.Position-Vector3.new(v.x,r.Position.Y,v.z)).Magnitude<7 then street.runAt=now+.3 footRemote:FireServer("runover",m)end
end
end
end
if now>(street.audioCheck or 12)and not street.audioDone then
street.audioCheck=now+5
if not street.audioPreload then
street.audioPreload=true
task.spawn(function()
local list={}
for _,sv in ipairs(game:GetService("SoundService"):GetChildren())do if sv:IsA("Sound")then list[#list+1]=sv end end
pcall(function()game:GetService("ContentProvider"):PreloadAsync(list)end)
street.audioReady=true
end)
end
if street.audioReady then
local missing={}
for _,sv in ipairs(game:GetService("SoundService"):GetChildren())do
if sv:IsA("Sound")and string.find(sv.SoundId,"rbxassetid")and not sv.IsLoaded then missing[#missing+1]=sv.Name end
end
soundLabel.Text=#missing>0 and("ЗВУК НЕ ЗАГРУЗИЛСЯ: "..table.concat(missing,", "):sub(1,80))or ""
if#missing==0 then street.audioDone=true end
end
end
local tx,tz=v.x,v.z
if onFoot then local _,hrp=character()if hrp then tx,tz=hrp.Position.X,hrp.Position.Z end end
if not garage then copsTick(dt,tx,tz,onFoot)end
heliTick(dt,tx,tz,street.stars or 0)
end
G.lampChoice=nil
function headlamps()
if G.lampChoice~=nil then return G.lampChoice end
return G.lightsOn==true
end
local carHull
local function hullTick(on)
if on and rig and rig.skin and rig.skin.meta and rig.body and rig.body.PrimaryPart then
if not carHull or carHull.rig~=rig or carHull.parts[1].Parent==nil then
if carHull then for _,p in ipairs(carHull.parts)do p:Destroy()end end
carHull={rig=rig,parts=G.hull(rig.body.PrimaryPart.CFrame,rig.skin.meta,workspace)}
end
elseif carHull then
for _,p in ipairs(carHull.parts)do p:Destroy()end
carHull=nil
end
end
local function render(delta)
if not ready then return end
if G.estate then G.estate.tick(math.min(delta,.1))end
if G.radio then G.radio.tick(math.min(delta,.1))end
if G.career then G.career.tick(math.min(delta,.1),v)end
if G.limbo and not street.on and not garage then now=now+math.min(.102,delta)return end
if G.life then G.life.tick(math.min(delta,.1))end
local wasVisiting=visiting
visiting=shops(v,math.min(delta,.12),not garage and not trial.active and not trial.bench)
local walker=v
if street.on then
local _,hrp=character()
if hrp then walker=setmetatable({x=hrp.Position.X,z=hrp.Position.Z,speed=0},{__index=v})end
end
if not(garage and G.studio)then crowds(walker,math.min(delta,.12),not(garage or visiting or trial.bench))end
streetTick(math.min(delta,.06))
hullTick(street.on and not garage and not G.limbo)
if street.on then
local _,hrp=character()
now=now+math.min(.102,delta)
v.speed=0
local walker=v
if hrp then walker=setmetatable({x=hrp.Position.X,z=hrp.Position.Z,speed=0},{__index=v})end
flow.footMode=true flow.realCar=v
flow:update(walker,math.min(delta,.06),false,D,index,palette[paint])
flow.footMode=false flow.realCar=nil
if G.pump then G.pump()end
if G.shine and rig and rig.skin then G.shine.tick(math.min(delta,.06),rig.bodyCF,rig.skin.meta and rig.skin.meta.dims,flow.cars,true)end
if hrp and os.clock()>=(G.shopTick or 0)then
G.shopTick=os.clock()+.18
show(hrp.Position.X,hrp.Position.Z,false)
end
mix.away=(G.limbo or not hrp)and 0 or math.clamp(1-(hrp.Position-V(v.x,v.y,v.z)).Magnitude/70,0,1)
pcall(mix.tick,mix,spec,v,delta,cameraMode==3,true)
mix.away=nil
return
end
if visiting then
v.speed=0
if G.shine then G.shine.tick(math.min(delta,.06),nil,nil,flow.cars,false)end
if not wasVisiting then table.clear(down)drag=nil if damageUi then damageUi(nil)end end
flow.protect=flow.time+.2
flow:update(v,math.min(delta,.06),false,D,index,palette[paint])
if os.clock()>=(G.shopTick or 0)then
G.shopTick=os.clock()+.18
show(v.x,v.z,false)
end
pcall(mix.tick,mix,spec,v,delta,cameraMode==3,true)
return
elseif wasVisiting then
table.clear(down)flow.protect=flow.time+1.6 setMode()
end
ui:sample(delta,rig.skin)
if G.automatic and not garage then
G.elapsed=(G.elapsed or 0)+delta
G.frames=(G.frames or 0)+1
if G.elapsed>6 then
local fps=G.frames/G.elapsed
local direction=fps<26 and -1 or fps>55 and 1 or 0
G.streak=direction==G.trend and(G.streak or 0)+1 or 1
G.trend=direction
if direction~=0 and G.streak>=(direction<0 and 2 or 4)and now>(G.switchAfter or 0)then
local q=math.clamp(G.quality+direction,1,4)
if q~=G.quality then
G.quality=q flow.quality=q G.switchAfter=now+30
end
G.streak=0
end
G.elapsed,G.frames=0,0
prefs()
end
end
if G.automatic and rig.skin.lod and rig.skin.lod~=(G.quality<=2 and 1 or 0)and v.serial==0 and math.abs(v.speed)<1 and not garage then spawn()end
local dt=min(.102,delta)
G.pace=(G.pace and math.abs(dt-G.pace)<G.pace*.3)and G.pace+(dt-G.pace)*.08 or dt
dt=G.pace
now=now+dt
if camera~=CAM() or camera.CameraType~=Enum.CameraType.Scriptable then takeCamera()end
ui:layout(camera.ViewportSize.X,camera.ViewportSize.Y)
local gas,turn,lock=inputs()
if G.hold then gas,turn,lock=0,0,true end
v.mass=spec.mass or 1550
if cameraMode==4 and not v.crashComplete and math.abs(gas)>.06 then cameraMode=1 setMode()end
if cameraMode==4 then gas,turn,lock=0,0,true end
if not garage then
local slow=G.slowUntil and os.clock()<G.slowUntil
local span=slow and dt*.32 or dt
local steps=math.max(1,math.floor(span*120+.5))
for _=1,steps do
if not D.step(R,spec,v,gas,turn,lock,span/steps)then recover()break end
if trial.bench then R.testWall(v,D)end
end
progressTrial(dt,gas)
score=score+v.slide*abs(v.speed)*dt*.59
if now>=nextDetail then local lead=math.clamp(v.speed,0,330)*.7 show(v.x,v.z,false,v.x+sin(v.travel)*lead,v.z-cos(v.travel)*lead)nextDetail=now+.117 end
end
if G.pump then G.pump()end
if garage and not G.studio and now>=nextDetail then show(v.x,v.z)nextDetail=now+.16 end
local near,contact=0,false
if not(garage and G.studio)then near,contact=flow:update(v,dt,garage,D,index,palette[paint])end
if not garage then
if v.serial>0 and rig.serial~=v.serial then
mix:hit(v.hit.force)
if v.hit.force>.62 and not trial.active and G.shake and os.clock()>(G.slowNext or 0)then
G.slowUntil=os.clock()+.35+.35*math.min(v.hit.force,1)G.slowNext=os.clock()+6
end
rig:pose(C(v.x,v.y+.027,v.z)*A(0,-v.yaw,0),v.pitch,v.roll,v.steer,v.spin,v.bob)
effects:strike(rig,v,D)
if v.crashComplete then
cameraMode=4 orbit=v.hit.view or -.81 elevation=6.9 zoom=25 setMode()
ui:message("УДАР   "..math.floor(v.hit.nominal or v.hit.power).." КМ/Ч   •   ОСМОТР",2.4,now)
elseif v.failed then ui:message("ОТКАЗ   /   НУЖЕН РЕМОНТ",3,now)
elseif v.hit.force>.36 then ui:message("УДАР   •   ОСМОТР   V",1.56,now)end
elseif near>0 and not contact then
if G.career and not trial.active then G.career.near()else
score=score+85
ui:message("ВПРИТИРКУ    +85",.72,now)end
end
if G.career then score=score+G.career.chain(v,dt,contact,trial.active or trial.bench)end 
ui:update(v,spec,trial,score,now,dt)
if damageUi then damageUi(v,rig.skin,now)end
end
effects:tick(dt)
local interior=v.edge and v.edge.tunnel
adaptation=adaptation+((interior and 1 or 0)-adaptation)*(1-math.exp(-dt*5.2))
lighting.ExposureCompensation=day.exposure+.33*adaptation
rays.Intensity=day.rays*(1-adaptation)
rig.ride=v.suspension
local cf=C(v.x,v.y+.027,v.z)*A(0,-v.yaw,0)*A(math.atan(v.grade),0,0)
local roadFrame=cf
if v.tumble or v.inverted then
local angle=v.inverted and pi or v.tumble.angle*v.tumble.dir
local height=spec.eye*.57
local lift=math.abs(sin(angle))*spec.track+math.abs(cos(angle))*height
cf=cf*C(0,lift,0)*A(0,0,angle)*C(0,-height,0)
end
if garage and G.studio then cf=studioFrame end
local body=rig.bodyCF
if not garage or not body or rig.stand~=v then
body=rig:pose(cf,v.pitch,v.roll,v.steer,v.spin,v.bob)
rush.tick(body)
if v.tumble or v.inverted then rig.shadow:PivotTo(roadFrame)end
rig.stand,rig.bodyCF=v,body
end
if rig.skin and rig.skin.lights then
local lit=headlamps()
local bl,br=(v.damage and v.damage[1]or 0)>.62,(v.damage and v.damage[2]or 0)>.62
local state=(lit and 1 or 0)+(v.brake and 2 or 0)+(bl and 4 or 0)+(br and 8 or 0)
if rig.lampState~=state then
rig.lampState=state rig.skin:lights(lit,v.brake)
if rig.glow==nil and G.quality>=2 then rig.glow=G.lampGlow(rig.body.PrimaryPart,rig.skin.meta)or false end
if rig.glow then G.setGlow(rig.glow,lit,v.brake,bl,br)end
for i,l in ipairs(rig.lamps or{})do
local broken=(i==1 and bl)or(i==2 and br)
l.Enabled=lit and not broken
if rig.cones and rig.cones[i]then rig.cones[i].Enabled=lit and not broken end
end
ui:lamps(lit)
end
end
if rig.braking~=v.brake then
rig.braking=v.brake
if rig.skin and rig.skin.lights then
else
for _,p in ipairs(rig.brakes)do if p.Parent then p.Color=G.color(v.brake and 0xFF2936 or 0xEB0B1E)end end
end
rig.flash.Brightness=v.brake and 1.12 or 0
end
if cameraMode==3 then rig.dash.Text=string.format("%03d    %s",math.floor(abs(v.speed)),v.speed<0 and "R"or tostring(v.gear))end
for i,emitter in ipairs(rig.smoke)do
emitter.Rate=(G.effects and not rig.gone[i*2]and G.quality>1)and v.slide*23 or 0
rig.traces[i].Enabled=not rig.gone[i*2]and(v.slide>.41 or v.abs)
end
if G.debugModel and(G.frameId~=v.frame or G.serial~=v.serial or not G.wireView)then
G.debugModel:Destroy()G.debugModel=nil
end
if G.wireView then
if not G.debugModel then
local m=G.root(workspace,"Structure")
G.debugModel=m G.frameId=v.frame G.serial=v.serial
local cage=v.frame or D.cage(spec)
for _,beam in ipairs(cage.links)do
G.line(m,beam.a.p,beam.b.p,.067,beam.broken and 0xFA3932 or 0x48CFE3,Enum.Material.Neon)
end
for _,node in ipairs(cage.nodes)do G.part(m,C(node.p),V(.23,.23,.23),node.damage>.3 and 0xFA3528 or 0xFFC458,Enum.Material.Neon,Enum.PartType.Ball)end
end
G.debugModel:PivotTo(cf*C(0,6,0))
end
view(dt,cf,body)
if G.shine and rig.skin then G.shine.tick(dt,body or cf,rig.skin.meta and rig.skin.meta.dims,flow.cars,not(garage and G.studio)and cameraMode~=3)end
rainfall()
v.scrape=math.max((v.scrape or 0)-dt*1.6,contact and math.clamp(math.abs(v.speed)/110,0,.8)or 0)
if rig and rig.skin and rig.skin.bay then
G.bayUpdate(rig.skin.bay,v)
if not rig.leaked and not garage and math.abs(v.speed)<2 and(v.front or 0)>.45 then
rig.leaked=true
G.leak(rig.body.PrimaryPart.CFrame,rig.skin.front,(v.front or 0)>.7 and "oil"or "coolant")
end
end
local mixed,why=pcall(mix.tick,mix,spec,v,dt,cameraMode==3,garage)
if not mixed and not G.mixWarned then G.mixWarned=true warn("[NYD] audio tick failed:",why)end
if rig and rig.flames then
if mix.pops~=rig.seenPops then
rig.seenPops=mix.pops
if G.effects~=false then
for _,f in ipairs(rig.flames)do f.fire:Emit(9)f.glow.Brightness=8 end
rig.flameUntil=now+.08
end
elseif rig.flameUntil and now>rig.flameUntil then
for _,f in ipairs(rig.flames)do f.glow.Brightness=0 end
rig.flameUntil=nil
end
end
if garage then ui:audioStatus(mix)end
if not hadAudio and mix:ready()then
hadAudio=true
print("[NYD] Engine audio loaded")
end
end
pcall(function()
local function sync()
if not garage or G.changed then return end
local q=G.quality
readSettings()
flow.quality=G.quality
if ready and q~=G.quality then spawn()end
if ready then refresh()prefs()end
end
player:GetAttributeChangedSignal("NYD_Video"):Connect(sync)
sync()
end)
pcall(function()G.shine=module("Shine").new(G,R)end)
function G.homeCar()
index=G.homeIndex or 1
if Motors[index].hidden or not Motors[index].owned then index=1 end
paint=Motors[index].color or 1
if G.estate then paint,G.rims=G.estate.look(Motors[index].id)end
end
function G.leaveStolen()
if G.life and G.life.hot then G.lifeNet:FireServer("ditch")end
if Motors[index].hidden then G.homeCar()end
end
G.placeExit()
task.spawn(function()
local remote=root:WaitForChild("LifeNet",40)
if not remote then warn("[NYD] city life: no connection")return end
G.lifeNet=remote
module("Life").client({G=G,R=R,ui=ui,player=player,input=input,street=street,Motors=Motors,flow=flow,mix=mix,net=remote,character=character,
state=function()return v,spec,index,garage,visiting,trial end,
begin=function(start,gates)
place(start)
trial={active=true,race=true,next=1,elapsed=0,gates=gates,start=start,target=1e9,started=false}
mark()
end,
over=function()trial={active=false,gates={},next=1,elapsed=0}mark()end,
home=function()
local at={x=v.x,y=v.y,z=v.z,yaw=v.yaw}
G.homeCar()spawn()place(at)flow.protect=flow.time+2
end})
end)
task.spawn(function()
local remote=root:WaitForChild("CareerNet",40)
if not remote then warn("[NYD] career: no connection")return end
local ok,err=pcall(function()
module("Phone").client({G=G,R=R,ui=ui,player=player,input=input,street=street,Motors=Motors,Peds=Peds,flow=flow,mix=mix,net=remote,character=character,palette=palette,
now=function()return now end,state=function()return garage,visiting end})
end)
if not ok then warn("[NYD] phone: "..tostring(err))end
end)
garage=false
ui:showMenu(false)
do local d=R.flats[1].door.Position place({x=d.X,y=0,z=d.Z-24,yaw=math.pi/2})end
spawn()
ready=true
G.stow()
render(1/12)
run:BindToRenderStep("NewYorkDrive",Enum.RenderPriority.Camera.Value+2,render)
function G.saveLook()if G.estateNet and spec and not spec.hidden then G.estateNet:FireServer("look",spec.id,paint,G.rims or 1)end end
player:GetAttributeChangedSignal("NoCar"):Connect(function()if player:GetAttribute("NoCar")and not garage then G.stow()end end)
task.spawn(function()
local remote=root:WaitForChild("EstateNet",40)
local ok,err=pcall(function()
if not remote then error("no connection")end
module("Estate").client({G=G,R=R,ui=ui,player=player,input=input,street=street,Motors=Motors,flow=flow,net=remote,palette=palette,character=character,
car=function()return v end,now=function()return now end,
studio=function(i)index=i paint,G.rims=G.estate.look(Motors[i].id)toGarage()refresh()end,
options=function()
local function flip(name,on,off,get,act)return{text=function()return name.."   "..(get()and on or off)end,act=act}end
local list={
{text=function()return "ГРАФИКА   "..({"LOW","MEDIUM","HIGH","ULTRA"})[G.quality]..(G.automatic and "  (АВТО)"or "")end,act=function()G.automatic=false G.quality=G.quality%4+1 flow.quality=G.quality save()spawn()if G.limbo then G.stow()end prefs()end},
flip("АВТОГРАФИКА","ВКЛ","ВЫКЛ",function()return G.automatic end,function()G.automatic=not G.automatic save()end),
flip("ЭФФЕКТЫ","ВКЛ","ВЫКЛ",function()return G.effects end,function()G.effects=not G.effects save()prefs()end),
flip("ЖИВАЯ КАМЕРА","ВКЛ","ВЫКЛ",function()return G.shake end,function()G.shake=not G.shake save()end),
flip("ЗВУК","ВКЛ","ВЫКЛ",function()return not mix.muted end,function()mix.muted=not mix.muted end),
flip("ТРАФИК","ВКЛ","ВЫКЛ",function()return flow.enabled end,function()flow.enabled=not flow.enabled end),
{text=function()return({"КАМЕРА   СПОРТ","КАМЕРА   СТАНДАРТ","КАМЕРА   ОБЗОР"})[G.distance]end,act=function()G.distance=G.distance%3+1 save()end},
{text=function()return "РУЛЬ   "..({"64%","85%","100%"})[flow.sense or 2]end,act=function()flow.sense=(flow.sense or 2)%3+1 end},
{text=function()return "ПРОРИСОВКА   "..G.range.." / 5"end,act=function()G.range=G.range%5+1 save()end},
{text=function()return "ДЕТАЛИЗАЦИЯ   "..G.density.." / 5"end,act=function()G.density=G.density%5+1 save()end},
flip("КУЗОВ","МЯГКИЙ","ЖЁСТКИЙ",function()return G.softBody~=false end,function()G.softBody=G.softBody==false save()spawn()if G.limbo then G.stow()end end),
{text=function()return "FPS НА ЭКРАНЕ"end,act=function()ui:meter()end},
}
for _,o in ipairs(arms.options())do list[#list+1]=o end
return list
end})
G.estateNet=remote
remote:FireServer("ready")
end)
task.spawn(function()
local rn=root:WaitForChild("RadioNet",40)
if rn then module("Radio").client({G=G,ui=ui,player=player,net=rn,now=function()return now end,state=function()return garage,visiting end})end
end)
if not ok then warn("[NYD] homes: "..tostring(err))end
local t0=os.clock()
repeat task.wait(.1)until street.on or os.clock()-t0>(ok and 22 or 1)
if not street.on and G.limbo then toGarage()end 
ui:progress(1)
if street.on and not(G.career and G.career.guiding())then
for _,tip in ipairs({{1,"ДОБРО ПОЖАЛОВАТЬ ДОМОЙ"},{5,"ЛИФТ ВНИЗ   •   ТАМ ВАШ ПАРКИНГ С МАШИНАМИ"},{40,"КАРТА ГОРОДА — НАЖМИТЕ НА КРУГЛЫЙ РАДАР"}})do
task.wait(tip[1])
if street.on then ui:message(tip[2],4.5,now)end
end
end
end)
task.spawn(function()
local frames={}
local conn=run.RenderStepped:Connect(function(dt)frames[#frames+1]=dt end)
while true do
task.wait(60)
local n=#frames
if n>30 then
local sum=0 for _,d in ipairs(frames)do sum+=d end
table.sort(frames)
local slow=frames[math.max(1,math.floor(n*.95))]
local mem=0 pcall(function()mem=game:GetService("Stats"):GetTotalMemoryUsageMb()end)
local cam=CAM()
pcall(function()
channel:FireServer("perf",{fps=math.floor(n/sum+.5),low=math.floor(1/math.max(slow,1e-3)+.5),mem=math.floor(mem),
q=G.quality,touch=input.TouchEnabled,h=cam and math.floor(cam.ViewportSize.Y)or 0,car=spec and spec.asset or "",
foot=player:GetAttribute("OnFoot")==true})
end)
end
frames={}
end
end)
task.spawn(function()
local ok,NY=pcall(module,"Midtown")
local lots=ok and NY and NY.patrolLots or{}
local folder=G.group(workspace,"NYDBeacons")
local lamps={}
for _,lot in ipairs(lots)do
local x,z,angle,w,d,h=table.unpack(lot)
if h and d and h>=150 then
local b=Instance.new("Part")b.Name="Beacon"b.Shape=Enum.PartType.Ball b.Size=Vector3.new(1.6,1.6,1.6)
b.Material=Enum.Material.Neon b.Color=Color3.fromRGB(255,36,28)b.Anchored=true b.CanCollide=false b.CanQuery=false b.CanTouch=false b.CastShadow=false
b.CFrame=CFrame.new(R.origin+x,0,z)*CFrame.Angles(0,angle*math.pi/2,0)*CFrame.new(0,h+1.6,d/2)
b.Transparency=1 b.Parent=folder
lamps[#lamps+1]={p=b,phase=((x*7+z*3)%100)/100}
end
end
while folder.Parent do
local on=G.night and G.night.on
local t=os.clock()
for _,l in ipairs(lamps)do
local lit=on and((t*.6+l.phase)%1)<.4
l.p.Transparency=lit and 0 or 1
end
task.wait(.15)
end
end)
print("[NYD] Ready",#R.edges,"road segments",#Motors,"cars")


do
local function report(...)print("[PLAY]",...)end
local function guard(name,f)if PART and not PART[name]then return end phase=name local ok,e=xpcall(f,function(e)return debug.traceback(tostring(e),2)end)if not ok then note("FAIL "..name.." "..e)report(name,"FAILED",tostring(e):sub(1,300))end end
local worst,total,count=0,0,0
local function frames(n,dt,wait_)
for k=1,n do
local t=os.clock()render(dt or 1/30)local d=os.clock()-t
total+=d count+=1 if d>worst then worst=d end
if k%(wait_ or 15)==0 then task.wait()end
end
end
local function wait_(s)for _=1,math.ceil(s*10)do frames(2)task.wait(.1)end end
local function near(p)local c=player.Character c:PivotTo(CFrame.new(p+Vector3.new(0,3,0)))end
local function press(action,text,far) 
local best_,d_=nil,1e9 local r=player.Character.HumanoidRootPart.Position
for q,f in pairs(prompts)do if q.Parent and q:IsDescendantOf(workspace)and q.ActionText:find(action,1,true)and(not text or q.ObjectText:find(text,1,true))then
local p=q.Parent local at=p:IsA("Attachment")and p.WorldPosition or p.Position local d=(at-r).Magnitude if d<d_ then best_,d_={q,f,at},d end end end
if not best_ or d_>(far or 1e9)then return nil,d_ end
return function()near(best_[3])task.wait(.05)task.spawn(best_[2],me)end,d_,best_[1]
end
local function status(name)local ch=player.Character local p=ch and ch.HumanoidRootPart.Position
report(name,"| foot",street.on,"limbo",G.limbo,"garage",garage,"room",player:GetAttribute("InApartment"),"park",player:GetAttribute("InParking"),"nocar",player:GetAttribute("NoCar"),"at",p and string.format("%d %d %d",p.X-R.origin,p.Y,p.Z),"car",index,string.format("%d %d",v.x-R.origin,v.z))end
local function shown_()local n,l=0,{}if G.estate then for k,s in pairs(G.estate.shown)do n+=1 l[#l+1]=k..":"..Motors[s.i].id end end table.sort(l)return n,table.concat(l," ")end
if PART and PART.dump then guard("dump",function()
local t0=os.clock()while not workspace:FindFirstChild("NYDHall_house")and os.clock()-t0<40 do wait_(.5)end wait_(1)
local o={}local E_=module("Estate")
local function n(x)return(string.format("%.3f",x):gsub("%.?0+$",""))end
local function cf(c)local t={c:GetComponents()}for i=1,12 do t[i]=n(t[i])end return table.concat(t," ")end
while not G.estate do wait_(.2)end G.estate.keep=true wait_(11)G.estate.sight()wait_(.5)local list_={}for _,f in ipairs(R.flats)do for _,k in ipairs({"NYDApartment_","NYDParking_","NYDPortal_"})do list_[#list_+1]=k..f.id end end
for _,d in ipairs(R.dealers)do list_[#list_+1]="NYDHall_"..d.id end
for _,nm in ipairs(list_)do local m=workspace:FindFirstChild(nm)if m then
o[#o+1]="M "..nm
for _,p in ipairs(m:GetDescendants())do
if p:IsA("BasePart")then
local kind=p:IsA("MeshPart")and "m:"..p.Parent.Name..":"..p.Name or p:IsA("WedgePart")and "w"or p:IsA("Part")and(p.Shape==Enum.PartType.Cylinder and "c"or p.Shape==Enum.PartType.Ball and "b")or "p"
o[#o+1]=table.concat({"P",(kind:gsub(" ","_")),cf(p.CFrame),n(p.Size.X),n(p.Size.Y),n(p.Size.Z),p.Color:ToHex(),p.Material.Name,n(p.Transparency),n(p.Reflectance),p:GetAttribute("Car")and Motors[p:GetAttribute("Car")].id or "-"}," ")
elseif p:IsA("Light")then local q=p.Parent local at=q:IsA("Attachment")and q.WorldPosition or q.Position
o[#o+1]=table.concat({"L",n(at.X),n(at.Y),n(at.Z),p.Color:ToHex(),n(p.Range),n(p.Brightness)}," ")end
end end end
for _,f in ipairs(R.flats)do
o[#o+1]="F "..f.id.." "..cf(f.base).." "..cf(E_.room(f)).." "..cf(f.door)
for k=1,16 do o[#o+1]="B "..f.id.." "..cf(E_.room(f)*E_.bay(k)*CFrame.new(0,E_.PARK[E_.tier[f.id]].rise+.02,0))end
if f.house then for k,q in ipairs(E_.Villa.spots)do o[#o+1]="S "..f.id.." "..cf(f.base*CFrame.new(q.x,q.y+.1,q.z)*CFrame.Angles(0,q.a,0))end end
for k,q in ipairs(E_.CAR_SPOTS[f.id]or{})do o[#o+1]="S "..f.id.." "..cf(f.base*CFrame.new(q.x,.64,q.z)*CFrame.Angles(0,.6+k,0))end
end
for _,d in ipairs(R.dealers)do o[#o+1]="D "..d.id.." "..cf(E_.frame(R,d))end
_G.DUMP=table.concat(o,"\n")report("dump",#_G.DUMP,"chars",#o,"lines")
end)end
local function soulKit()
local t0=os.clock()while not(G.career and G.career.state and G.life and G.estate and H.career)and os.clock()-t0<40 do wait_(.5)end
local K,S=G.career,H.career local Q={K=K,S=S,Car=S.data}
function Q.book()return S.book(me)end
function Q.cash()return H.profile[me].cash end
function Q.foot(p)player:SetAttribute("InApartment",false)player:SetAttribute("InParking",false)player:SetAttribute("NoCar",false)player:SetAttribute("OnFoot",true)G.limbo=false wait_(.2)player.Character.HumanoidRootPart.Anchored=false near(p)player.Character.HumanoidRootPart.Anchored=true end
function Q.car(p)player:SetAttribute("InApartment",false)player:SetAttribute("InParking",false)player:SetAttribute("NoCar",false)player:SetAttribute("OnFoot",false)G.limbo=false wait_(.2)place({x=p.X,y=0,z=p.Z,yaw=0})v.speed=0 flow.protect=flow.time+30 end
function Q.till(f,s)local t=os.clock()while not f()and os.clock()-t<(s or 6)do wait_(.25)end return f()end
function Q.race(id,place_,len)player:SetAttribute("Wanted",0)G.lifeNet:FireServer("race",id)local t=os.clock()while os.clock()-t<len/330+1.5 do v.speed=0 wait_(.5)end G.lifeNet:FireServer("finish",id,place_,60)wait_(.5)trial={active=false,gates={},next=1,elapsed=0}wait_(.5)end
function Q.log()local n=#Q.book().log return Q.book().log[n]end
return Q
end
if not PART or not(PART.home or PART.halls or PART.dump or PART.music or PART.villa or PART.careerA or PART.careerB or PART.careerC or PART.careerui or PART.save)then 
wait_(1)player:SetAttribute("InApartment",false)player:SetAttribute("InParking",false)player:SetAttribute("NoCar",false)player:SetAttribute("OnFoot",false)G.limbo=false wait_(.3)launch(false)frames(3)
end
index=1 Motors[1].owned=true spawn()
guard("start",function()launch(false)frames(30)report("in the city at",math.floor(v.x-R.origin),math.floor(v.z))end)
report(string.format("start: avg %.1f ms worst %.0f ms",total/math.max(count,1)*1000,worst*1000))worst,total,count=0,0,0
guard("cameras",function()for i=1,6 do command("view")frames(8)end command("inspect")frames(8)command("inspect")frames(4)cameraMode=1 setMode()end)
report(string.format("frame time avg %.1f ms worst %.0f ms over %d frames",total/math.max(count,1)*1000,worst*1000,count))worst,total,count=0,0,0
local AR=G.arms
AR.view=function()return VIEW end
local function onFoot(at)
index=1 spawn()place({x=R.origin-640+13,y=0,z=1500,yaw=math.pi})player:SetAttribute("Wanted",0)player:SetAttribute("InApartment",false)player:SetAttribute("NoCar",false)
local ch=player.Character ch.HumanoidRootPart.Anchored=false ch:PivotTo(CFrame.new(at))player:SetAttribute("OnFoot",true)street.menu=false frames(6)return ch
end
local function hold_(k)local ch=player.Character H.profile[me].owned[k]=true
for _,t in ipairs(ch:GetChildren())do if t:IsA("Tool")then t.Parent=bp end end
local tool for _,t in ipairs(bp:GetChildren())do if t:GetAttribute("Kind")==k then tool=t end end
if not tool then H.giveWeapon(me,k)for _,t in ipairs(bp:GetChildren())do if t:GetAttribute("Kind")==k then tool=t end end end
if tool then tool.Parent=ch end frames(2)AR.state.raise=0 return tool end
local function look(at)local e=player.Character.HumanoidRootPart.Position+Vector3.new(0,1.95,0)for _=1,14 do local c=camera.CFrame local d=(at-c.Position).Unit street.yaw=math.atan2(-d.X,-d.Z)street.pitch=math.asin(d.Y)AR.state.pr=0 AR.state.yr=0 frames(1)end end
local function dummy(at,police)local m=player.Character:Clone()for _,t in ipairs(m:GetDescendants())do if t:IsA("Tool")or t:IsA("IKControl")then t:Destroy()end end m.Name="TestTarget"m:SetAttribute("Police",police)m.HumanoidRootPart.Anchored=true m:PivotTo(CFrame.new(at))m.Parent=workspace:FindFirstChild("MidtownPatrol")or workspace return m end
local function live_(s)local t=os.clock()while os.clock()-t<s do frames(1,1/60)task.wait()end end
local function finger(x,y,processed)local o={Position=Vector3.new(x,y,0),UserInputType=Enum.UserInputType.Touch,UserInputState=Enum.UserInputState.Begin,KeyCode=Enum.KeyCode.Unknown}Input.TouchStarted:Fire(o,processed==true)return o end
local function slide(o,x,y)o.Position=Vector3.new(x,y,0)o.UserInputState=Enum.UserInputState.Change Input.TouchMoved:Fire(o)end
local function up(o,silent)o.UserInputState=Enum.UserInputState.End if not silent then Input.TouchEnded:Fire(o)Input.InputEnded:Fire(o)end end
guard("race",function()
local L=G.life if not L then report("no city life")return end
H.profile[me].cash=20000
for id=1,4 do
index=1 for i,m in ipairs(Motors)do if m.name=="COUPE"then index=i end end spawn()
local s for _,q in ipairs(R.extra)do if q.id=="race"..id then s=q end end
place({x=s.p.X,y=0,z=s.p.Z,yaw=s.yaw})v.speed=0 player:SetAttribute("Wanted",0)wait_(1.6)
report("at",s.name,"action",L.action~=nil)if L.action then L.action()end wait_(1)
local r=L.race if not r then report("race not started")break end
wait_(1)local t0=os.clock()while not r.go and os.clock()-t0<9 do wait_(.2)end
report("go",r.go,"rivals at",math.floor(r.rivals[1].s),math.floor(r.rivals[2].s),math.floor(r.rivals[3].s),"gates",#trial.gates)
local T0_=os.clock()local pos=0 local n=0 local sp=40 local top=0
while L.race==r and n<4200 do
n+=1 local x,z,yaw,lim=module("Life").at(r.path,pos)sp=math.min(sp+1.2,lim*(id==1 and 1.04 or .8))pos+=sp/30
v.x,v.z,v.yaw,v.travel,v.speed=x,z,yaw,yaw,sp v.slide=0 v.y=0 render(1/30)if v.serial>0 then v.serial=0 v.front=0 v.crashComplete=false v.failed=false rig.serial=0 cameraMode=1 end
top=math.max(top,r.rivals[1].velocity)
if n%30==0 then task.wait()end
if n==600 and id<=2 then for q=1,40 do task.wait(.5)end end
if n%600==0 then report("  place",r.place,"player",math.floor(r.s),"rivals",math.floor(r.rivals[1].s),math.floor(r.rivals[2].s),math.floor(r.rivals[3].s),"of",math.floor(r.total))end
end
report("finished after",string.format("%.0f s of driving",n/30),"race over",L.race==nil,"place",r.place,"fastest rival",math.floor(top),"rivals left in traffic",(function()local k=0 for _,a in ipairs(flow.cars)do if a.kind==9 then k+=1 end end return k end)())
wait_(1)report("cash",player:GetAttribute("Cash"))
end
end)
guard("spots",function()
local L=G.life if not L then report("no city life")return end
index=1 spawn()player:SetAttribute("Wanted",0)
local cash0=player:GetAttribute("Cash")
for _,s in ipairs(R.extra)do
if s.kind=="radar"then
local a,b=s.cross and 1 or 0,s.cross and 0 or 1
place({x=s.p.X-a*90,y=0,z=s.p.Z-b*90,yaw=s.cross and math.pi/2 or math.pi})flow.protect=flow.time+9 wait_(.4)flow.protect=flow.time+9
for q=1,24 do v.speed=250 v.yaw=s.cross and math.pi/2 or math.pi v.travel=v.yaw v.x=s.p.X+a*(-90+q*8)v.z=s.p.Z+b*(-90+q*8)flow.protect=flow.time+9 frames(1)end wait_(.6)
elseif s.kind=="drift"then
place({x=s.p.X,y=0,z=s.p.Z,yaw=0})flow.protect=flow.time+30 wait_(.4)
for q=1,150 do v.x,v.z=s.p.X,s.p.Z v.speed=90 v.slide=.9 flow.protect=flow.time+9 G.life.tick(1/30)if q%20==0 then task.wait()end end
v.slide=0 v.speed=0 wait_(2)
end
end
wait_(1)
local n1,n2=0,0 for _,k in pairs(L.saved.radar)do n1+=k end for _,k in pairs(L.saved.drift)do n2+=k end
report("radar stars",n1,"drift stars",n2,"cash",cash0,"->",player:GetAttribute("Cash"))
local s for _,q in ipairs(R.extra)do if q.kind=="fish"then s=q break end end
place({x=s.p.X-30,y=0,z=s.p.Z,yaw=0})v.speed=0 wait_(1)footAction()wait_(1)near(s.p+Vector3.new(0,1,0))wait_(.6)
report("at the pier on foot",street.on,"action",L.action~=nil)
for k=1,3 do
if L.action then L.action()end
local got=me and H and nil
local t=os.clock()while os.clock()-t<11 do wait_(.2)if string.find(pg.NYDLife:FindFirstChildWhichIsA("Frame"):FindFirstChildWhichIsA("TextButton",true).Text or "","x")then end if L.biting and L.biting()then break end end
local before=player:GetAttribute("Cash")if L.action then L.action()end wait_(.8)report("fish",k,"cash",before,"->",player:GetAttribute("Cash"))
wait_(1.6)
end
for id=1,2 do
local j for _,q in ipairs(R.extra)do if q.id=="jump"..id then j=q end end
near(j.door.Position+Vector3.new(0,1,0))wait_(.3)
for prompt,f in pairs(prompts)do if prompt.ActionText=="Подняться наверх"and prompt.ObjectText==j.name then f(me)end end wait_(.5)
local c=player.Character local hrp=c.HumanoidRootPart
report(j.name,"on the platform y",math.floor(hrp.Position.Y),"jump",L.jump)
wait_(6.5)hrp.CFrame=j.platform*CFrame.new(0,-20,-40)hrp.AssemblyLinearVelocity=Vector3.new(0,-90,0)wait_(.2)
report("can open",L.canOpen)if L.action then L.action()end
frames(10)report("chute",workspace:FindFirstChild("NYDChute")~=nil,"fall speed",math.floor(hrp.AssemblyLinearVelocity.Y))
hrp.CFrame=CFrame.new(j.target+Vector3.new(5,3,3))hrp.AssemblyLinearVelocity=Vector3.zero wait_(1)
local cash1=player:GetAttribute("Cash")report("landed: chute gone",workspace:FindFirstChild("NYDChute")==nil,"cash",cash1)
wait_(8.5)
end
end)
guard("timed",function()toGarage()frames(4)command("test")frames(20)command("load")frames(20)command("garage")frames(5)end)
report(string.format("done %.0fs, last part avg %.1f ms worst %.0f ms",os.clock()-T0,total/math.max(count,1)*1000,worst*1000))
end

end,function(e) return debug.traceback(tostring(e),2) end) end
print("CLIENT",clientOK,clientErr and tostring(clientErr):sub(1,900))
print("== distinct errors",#order)
for i,k in ipairs(order) do if i<=45 then print(string.format("ERR x%d [%s] %s",errors[k].n,errors[k].phase,k)) end end
local parts=0 for _,d in ipairs(workspace:GetDescendants()) do if d:IsA("BasePart") then parts+=1 end end
print("workspace parts",parts,string.format("total %.0fs",os.clock()-T0))
return _G.DUMP or "ok"
