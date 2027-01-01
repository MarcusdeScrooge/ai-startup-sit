do local MS=REAL:GetService("MaterialService") for _,n in ipairs({"NYDCarPaint","NYDChrome","NYDRim","NYDRubber","NYDTrim","NYDForged","NYDTwill"}) do if not MS:FindFirstChild(n) then local q=Instance.new("MaterialVariant") q.Name=n q.Parent=MS end end end
do local r=REAL:GetService("ReplicatedStorage"):WaitForChild("Apex") for _,n in ipairs({"Stock","Pools","Kerb","Sun","Drifts","Watches","RoomsMore","Hands","Fuel","Doors","Boot","Cargo","Jets","JetCabin","Solara","Stoops","Bodykit","RedwaterData","Quarter","ParkData","Parkside","Land","LandView","BoroughData","Riverdale","Port","Queens","Scrap","Spray","UptownData","Uptown","Museum","FortData","Fort","CaperData","Crew","Scenes","Flight","Caper","HamptonsData","Hamptons","EdgeData","Edge","Green","Redwater","RedwaterView","Aboard","Fight","Tags","Loan","Party","Ten","Atm","Pay","Cast","Night","Voice","Airport","Copter","Guards","Convoy","Atlas","Heist","Yard","Market","Gang","Perks","Aurora","Winter","Newyear","Season","Garage","Luna","LunaPark","LunaData","Shells","Bodies","Panels","Swat","Jail","Gold","Coral","CoralView","Hills","HillsView","Burglar","Walkin","Start","Trade","Armour","Showroom","Liberty","Story","Force","Life","Hustle","Shine","Estate","Radio","Villa","Guns","Boom","Lamps","Roll","Posts","Dents","Lock","Ride","Boutique","Arms","Skies","Motion","Photo","Opening","Moments","Water","Prompts","Radar","Cabin","CabinData","Chase","Rivals","Career","Phone","Rise","Works","Auction","RoomsData","Rooms"}) do if not r:FindFirstChild(n) then local m=Instance.new("ModuleScript") m.Name=n m.Parent=r end end end
-- ===================================================================== stand-in player
phase="player"
local Players=REAL:GetService("Players")
local bag=Instance.new("Folder") bag.Name="FakePlayer"
local pg=Instance.new("Folder") pg.Name="PlayerGui" pg.Parent=bag
local ps=Instance.new("Folder") ps.Name="PlayerScripts" ps.Parent=bag
local bp=Instance.new("Folder") bp.Name="Backpack" bp.Parent=bag
bag.Parent=workspace
local over={UserId=1234567,Name="Autoplay",DisplayName="Autoplay",CharacterAdded=signal(),CharacterRemoving=signal(),CharacterAppearanceLoaded=signal(),
  CameraMode=Enum.CameraMode.Classic,CameraMaxZoomDistance=26,CameraMinZoomDistance=6,Character=false,Parent=Players}
over.WaitForChild=function(_,n,t) return bag:FindFirstChild(n) or (t and bag:WaitForChild(n,math.min(t,.2))) end
over.IsA=function(_,c) return c=="Player" or c=="Instance" end
over.LoadCharacter=function() end over.Kick=function() end over.GetRankInGroup=function() return 0 end
local me=proxy(bag,over)
do
  local ok,m=pcall(function() return Players:CreateHumanoidModelFromDescriptionAsync(Instance.new("HumanoidDescription"),Enum.HumanoidRigType.R15) end)
  if ok and m then m.Name="Autoplay" m.Parent=workspace over.Character=m m:PivotTo(CFrame.new(-10040,6,1140))
  else print("no character",m) over.Character=nil end
end
local FORWARD,INVOKE
local remotes={}
local function remote(name)
  if not remotes[name] then
    remotes[name]={Name=name,OnClientEvent=signal(),sent={},FireServer=function(self,op,...) FORWARD(name,op,...) self.sent[tostring(op)]=(self.sent[tostring(op)] or 0)+1 if op=="err" then note("CLIENT ERR "..tostring((...))) end end,
      InvokeServer=function(self,op,...) self.sent[tostring(op)]=(self.sent[tostring(op)] or 0)+1 return INVOKE(name,op,...) end,IsA=function(_,c) return c=="RemoteEvent" or c=="RemoteFunction" or c=="Instance" end}
  end
  return remotes[name]
end

-- bridge: what the server sends reaches the client's stand-in and the other way round
local handlers,invokes,prompts={},{},{}
-- Optional extra stand-ins used only by the explicit same-server guest guard; no external players.
local guestTestPlayers,guestTestOutbox={},{}
local function allTestPlayers() local t={me} for _,p in ipairs(guestTestPlayers) do if p.Parent then t[#t+1]=p end end return t end
local function SRV(r) return {Connect=function(_,f) handlers[r.Name]=handlers[r.Name] or {} table.insert(handlers[r.Name],f) return {Disconnect=function() end} end} end
local function FIRE(r,p,...) if p==me then local a=table.pack(...) local m=remote(r.Name) m.got=m.got or {} m.got[tostring(a[1])]=(m.got[tostring(a[1])] or 0)+1 m.last=a task.defer(function() m.OnClientEvent:Fire(table.unpack(a,1,a.n)) end)
  elseif guestTestOutbox[p] then local a=table.pack(...) a.remote=r.Name guestTestOutbox[p][#guestTestOutbox[p]+1]=a end end
local function FIREALL(r,...) FIRE(r,me,...) end
local function TRIG(prompt) return {Connect=function(_,f) prompts[prompt]=f return {Disconnect=function() end} end} end
local function call(name,...)
  local a=table.pack(...)
  for _,f in ipairs(handlers[name] or {}) do task.spawn(function() local ok,e=xpcall(f,function(e) return debug.traceback(tostring(e),2) end,me,table.unpack(a,1,a.n)) if not ok then note("SERVER "..name.." "..e) end end) end
end
FORWARD=function(name,...) call(name,...) end
INVOKE=function(name,...) local f=invokes[name] if f then return f(me,...) end end
local typeof_=typeof
local function typeof(x) if x==me or guestTestOutbox[x] then return "Instance" end return typeof_(x) end
over.GetPropertyChangedSignal=function() return signal() end
local PlayersServer=proxy(Players,{GetPlayers=allTestPlayers,GetPlayerFromCharacter=function(_,c) if c and c==over.Character then return me end for _,p in ipairs(guestTestPlayers) do if c and c==p.Character then return p end end end,
  PlayerAdded=signal(),PlayerRemoving=signal(),GetPlayerByUserId=function(_,id) for _,p in ipairs(guestTestPlayers) do if p.UserId==id and p.Parent then return p end end return me end})
ServerGame=proxy(REAL,{GetService=function(_,n) if n=="DataStoreService" then return DS elseif n=="Players" then return PlayersServer end return REAL:GetService(n) end,BindToClose=function() end})
