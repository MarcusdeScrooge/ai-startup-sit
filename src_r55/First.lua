-- R174: stands in ReplicatedFirst as a LocalScript (.github/build-place.luau): the first thing that runs on a device, before the city has come.
-- The loading screen of the game itself (module Opening, a copy of it lies beside) instead of the grey one of the engine; the game takes it over (Client, G.opening).
local first=game:GetService("ReplicatedFirst") local player=game:GetService("Players").LocalPlayer
local ok,O=pcall(function() return require(script.Parent:WaitForChild("Opening",20)).new({},player) end)
if ok then
    first:RemoveDefaultLoadingScreen() shared.NYDOpening=O O.span(.22) O.say("ЕДЕМ В НЬЮ-ЙОРК") O.t0=os.clock()
    while not game:IsLoaded() do O.early(1-math.exp(-(os.clock()-O.t0)/7)) task.wait(.1) end
    O.came=os.clock()-O.t0
    task.wait(100) if not O.done then O.progress(1) end -- whatever happened, nobody sits in front of pictures for ever
else warn("[NYD] first: "..tostring(O)) end
