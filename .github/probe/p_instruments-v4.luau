local c=game:GetService("StarterPlayer").StarterPlayerScripts:FindFirstChild("Client")
assert(c and c:IsA("LocalScript") and not c.Disabled)
local rs=game:GetService("ReplicatedStorage").Apex
local ss=game:GetService("ServerScriptService").Apex
local P=require(ss.Cops)
local D=require(rs.Dynamics)
local H=require(rs.Cabin)
assert(P.vehicleHit and D.patrolState and H.readout)
local v=D.start({x=0,y=0,z=0,yaw=0})
D.patrolState(v,P.vehicleHit(0,Vector3.new(-1,-.4,-.62),false))
assert(v.ballistic.wheel[1])
print("LIVE R66 RC2 OK",game.PlaceId,game.PlaceVersion)
return "R66 RC2 ready"
