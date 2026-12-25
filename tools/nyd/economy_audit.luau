-- Read-only developer audit of current authored free-play stops and the server fare formula.
-- Run from the repository root: .tools/lune run tools/nyd/economy_audit.luau
-- No actual player, remote, wallet, session, or telemetry is used.
local fs=require("@lune/fs")
local luau=require("@lune/luau")
local roblox=require("@lune/roblox")
local root="src_r55/"
local server=fs.readFile(root.."Hustle.lua")
-- Keep the isolated copy of the exact offer formula honest if it changes in future revisions.
assert(server:find('d>=630 and d<=2850',1,true),"server legal distance rule changed; update this audit")
assert(server:find('((parcel and 325 or 450)+q.d*(parcel and .48 or .55))/25+.5',1,true),"server fare formula changed; update this audit")
assert(server:find('math.clamp(math.floor(fare*.10/25+.5)*25,75,175)',1,true),"server careful bonus changed; update this audit")
local env={Vector3=roblox.Vector3,Vector2=roblox.Vector2,CFrame=roblox.CFrame,Color3=roblox.Color3,Enum=roblox.Enum}
local function load(name)
    local source=fs.readFile(root..name..".lua")
    if name=="Life" then
        -- Only this unused client Radar import is stubbed for the pure authored spot-list evaluator.
        local edited,count=source:gsub('local Radar=require%(script.Parent:WaitForChild%("Radar"%)%)','local Radar = {}')
        assert(count==1,"Life Radar import changed")
        source=edited
    end
    return luau.load(source,{environment=env})()
end
local R=load("Region")
local L=load("Life")
local stops=L.spots(R)
local function stats(t)
    table.sort(t)
    local sum=0
    for _,v in ipairs(t) do sum+=v end
    local mid=(#t%2==0) and (t[#t/2]+t[#t/2+1])/2 or t[math.ceil(#t/2)]
    return t[1],t[#t],sum/#t,mid
end
for _,kind in ipairs({"taxi","parcel"}) do
    local group={}
    for _,s in ipairs(stops) do if s.kind==kind then group[#group+1]=s end end
    local fares,careful,bonuses,distances={},{},{},{}
    for _,a in ipairs(group) do for _,b in ipairs(group) do
        if a~=b then
            local d=(a.p-b.p).Magnitude
            if d>=630 and d<=2850 then
                local parcel=kind=="parcel"
                local fare=math.floor(((parcel and 325 or 450)+d*(parcel and .48 or .55))/25+.5)*25
                local bonus=parcel and math.clamp(math.floor(fare*.10/25+.5)*25,75,175) or 0
                print(kind,a.id,b.id,string.format("%.3f",d),fare,bonus)
                fares[#fares+1]=fare
                careful[#careful+1]=fare+bonus
                bonuses[#bonuses+1]=bonus
                distances[#distances+1]=d
            end
        end
    end end
    local lo,hi,mean,median=stats(fares)
    local clo,chi,cmean,cmedian=stats(careful)
    local blo,bhi=stats(bonuses)
    local dlo,dhi=stats(distances)
    print("summary",kind,"stops",#group,"directional pairs",#fares,
        "distance",string.format("%.3f",dlo),string.format("%.3f",dhi),
        "base",lo,hi,string.format("mean %.3f median %.3f",mean,median),
        "bonus",blo,bhi,
        "careful",clo,chi,string.format("mean %.3f median %.3f",cmean,cmedian))
end
