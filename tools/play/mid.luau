local realRoot=REAL:GetService("ReplicatedStorage"):WaitForChild("Apex")
local function pick(_,n) local r=realRoot:FindFirstChild(n) if not r or r:IsA("RemoteEvent") or r:IsA("RemoteFunction") or r:IsA("UnreliableRemoteEvent") then return remote(n) end return r end
local rootMock=proxy(realRoot,{WaitForChild=pick,FindFirstChild=pick})
local RSMock=proxy(REAL:GetService("ReplicatedStorage"),{WaitForChild=function(_,n,t) if n=="Apex" then return rootMock end return REAL:GetService("ReplicatedStorage"):WaitForChild(n,t or 30) end,
  FindFirstChild=function(_,n) if n=="Apex" then return rootMock end return REAL:GetService("ReplicatedStorage"):FindFirstChild(n) end})
local keys={}
local Input={InputBegan=signal(),InputEnded=signal(),InputChanged=signal(),WindowFocusReleased=signal(),WindowFocused=signal(),TouchStarted=signal(),TouchMoved=signal(),TouchEnded=signal(),TouchPinch=signal(),
  TouchEnabled=true,KeyboardEnabled=true,GamepadEnabled=false,MouseEnabled=true,MouseBehavior=Enum.MouseBehavior.Default,MouseIconEnabled=true,LastInputTypeChanged=signal(),
  IsKeyDown=function(_,k) return keys[k]==true end,GetMouseLocation=function() return Vector2.new(400,300) end,GetFocusedTextBox=function() return nil end,GetLastInputType=function() return Enum.UserInputType.Touch end}
local bound
local Run=proxy(REAL:GetService("RunService"),{BindToRenderStep=function(_,_,_,f) bound=f end,UnbindFromRenderStep=function() end,RenderStepped=signal(),PreRender=signal(),PreSimulation=signal(),IsClient=function() return true end,IsServer=function() return false end,IsStudio=function() return false end})
local quiet=setmetatable({},{__index=function() return function() end end})
local PlayersMock=proxy(Players,{LocalPlayer=me,GetPlayers=function() if PART and (PART.ride84 or PART.people146) then return allTestPlayers() end return guestTestPlayers end,GetPlayerByUserId=function(_,id)
  if not PART or PART.showcase64 or PART.ride84 or PART.people146 then for _,p in ipairs(guestTestPlayers) do if p.UserId==id and p.Parent then return p end end end
  return Players:GetPlayerByUserId(id)
end})
local ClientGame=proxy(REAL,{GetService=function(_,n)
  if n=="Players" then return PlayersMock elseif n=="UserInputService" then return Input elseif n=="RunService" then return Run elseif n=="ReplicatedStorage" then return RSMock
  elseif n=="GuiService" then return setmetatable({GetGuiInset=function() return Vector2.new(0,_G.NYDINSET or 0),Vector2.zero end,MenuOpened=signal()},{__index=function() return function() end end})
  elseif n=="StarterGui" or n=="ContextActionService" or n=="ContentProvider" or n=="HapticService" then return quiet
  elseif n=="ScriptContext" then return {Error=signal()} end
  return REAL:GetService(n) end})
if not workspace.CurrentCamera then local c=Instance.new("Camera") c.Parent=workspace pcall(function() workspace.CurrentCamera=c end) end
-- the headless camera reports a 1x1 screen: for the first moment the client sees that (as phones do), then a phone-sized one
local VIEW=Vector2.new(1,1)
local camCache,camReal
local function CAM()
  local c=workspace.CurrentCamera
  if c~=camReal then camReal=c camCache=setmetatable({},{__index=function(_,k) if k=="ViewportSize" then return VIEW end local v=c[k] if type(v)=="function" then return function(_,...) return v(c,...) end end return v end,
    __newindex=function(_,k,v) c[k]=v end}) end
  return camCache
end
print(string.format("player ready %.1fs camera %s viewport %s",os.clock()-T0,tostring(workspace.CurrentCamera),workspace.CurrentCamera and tostring(workspace.CurrentCamera.ViewportSize) or "-"))
phase="client"
_G.NYDCAM=CAM
